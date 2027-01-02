import asyncio
import time
import zlib

import pytest

from corsixth_mp import builds, machine, pacing, server as srv
from corsixth_mp.builds import BuildCheck
from corsixth_mp.protocol import decode, encode


class Client:
    """Minimal test client that answers pings like the game does."""

    def __init__(self, reader, writer):
        self.reader, self.writer = reader, writer
        self.inbox: list[str] = []

    @classmethod
    async def connect(cls, port, name="p", build="b1"):
        r, w = await asyncio.open_connection("127.0.0.1", port)
        c = cls(r, w)
        c.send(encode("HELLO", proto=1, name=name, build=build))
        await c.expect("WELCOME")
        return c

    def send(self, line):
        self.writer.write(line.encode() + b"\n")

    async def line(self, timeout=3.0):
        while True:
            raw = await asyncio.wait_for(self.reader.readline(), timeout)
            if not raw:
                raise ConnectionError("closed")
            text = raw.decode().rstrip("\n")
            if text.startswith("PING "):
                self.send(encode("PONG", id=decode(text)[1]["id"]))
                continue
            return text

    async def expect(self, verb, timeout=3.0, **match):
        """Next message with this verb (and matching fields); others are kept."""
        while True:
            text = await self.line(timeout)
            if text.startswith(verb + " ") or text == verb:
                if verb in ("C", "S"):
                    return text
                fields = decode(text)[1]
                if all(fields.get(k) == str(v) for k, v in match.items()):
                    return fields
            self.inbox.append(text)
            if verb == "START" and text.startswith("ERROR code=not_ready"):
                # Another player's READY goes over their own connection, and the
                # START overtook it (seen on macOS): ask again.
                await asyncio.sleep(0.05)
                self.send(encode("START"))

    async def close(self):
        self.writer.close()


@pytest.fixture
def run():
    def _run(coro_fn):
        async def main():
            server = srv.Server()
            port = await server.start("127.0.0.1", 0)
            try:
                await coro_fn(server, port)
            finally:
                await server.close()
        asyncio.run(main())
    return _run


async def two_players_in_room(port, password="pw", **room):
    a = await Client.connect(port, "Alice")
    b = await Client.connect(port, "Bob")
    a.send(encode("CREATE", room="r1", password=password, max=2, mode="shared", level=1, **room))
    joined = await a.expect("JOINED")
    assert joined["peer"] == "1" and joined["owner"] == "1"
    b.send(encode("JOIN", room="r1", password=password))
    joined = await b.expect("JOINED")
    assert joined["peer"] == "2" and joined["owner"] == "0"
    return a, b


async def start(a, b):
    b.send(encode("READY", ready=1))
    a.send(encode("START"))
    sa, sb = await a.expect("START"), await b.expect("START")
    return sa, sb


def test_hello_required(run):
    async def body(server, port):
        r, w = await asyncio.open_connection("127.0.0.1", port)
        w.write(b"LIST\n")
        fields = decode((await r.readline()).decode())[1]
        assert fields["code"] == "expected_hello"
        w.close()
    run(body)


def test_protocol_version_checked(run):
    async def body(server, port):
        r, w = await asyncio.open_connection("127.0.0.1", port)
        w.write(encode("HELLO", proto=99, name="x", build="b").encode() + b"\n")
        fields = decode((await r.readline()).decode())[1]
        assert fields["code"] == "protocol"
        w.close()
    run(body)


def test_room_list_password_and_build_check(run):
    async def body(server, port):
        a = await Client.connect(port, "Alice")
        a.send(encode("CREATE", room="Ward 7", password="secret", max=2, mode="coop", level=3))
        await a.expect("JOINED")
        c = await Client.connect(port, "Carol", build="other")
        c.send(encode("LIST"))
        room = await c.expect("ROOM")
        assert room["room"] == "Ward 7" and room["locked"] == "1" and room["build_ok"] == "0"
        assert room["mode"] == "coop" and room["level"] == "3"
        await c.expect("ROOMS_END", count=1)
        c.send(encode("JOIN", room="Ward 7", password="secret"))
        assert (await c.expect("ERROR"))["code"] == "build_mismatch"
        b = await Client.connect(port, "Bob")
        b.send(encode("JOIN", room="Ward 7", password="wrong"))
        assert (await b.expect("ERROR"))["code"] == "bad_password"
        b.send(encode("JOIN", room="Ward 7", password="secret"))
        assert (await b.expect("JOINED"))["peer"] == "2"
        d = await Client.connect(port, "Dave")
        d.send(encode("JOIN", room="Ward 7", password="secret"))
        assert (await d.expect("ERROR"))["code"] == "room_full"
    run(body)


def test_lobby_reports_players_ping_and_pacing(run):
    async def body(server, port):
        a, b = await two_players_in_room(port)
        # Pings are answered by the clients; the owner's pinger refreshes the lobby.
        lobby = await a.expect("LOBBY", timeout=4, count=2)
        assert lobby["count"] == "2"
        assert int(lobby["delay"]) >= 2
        assert lobby["speed"] in pacing.SPEED_NAMES
        players = [decode(m)[1] for m in a.inbox if m.startswith("PLAYER ")]
        assert {p["name"] for p in players} >= {"Alice", "Bob"}
    run(body)


def test_start_needs_ready_and_owner(run):
    async def body(server, port):
        a, b = await two_players_in_room(port)
        b.send(encode("START"))
        assert (await b.expect("ERROR"))["code"] == "not_owner"
        a.send(encode("START"))
        assert (await a.expect("ERROR"))["code"] == "not_ready"
        sa, sb = await start(a, b)
        assert sa["seed"] == sb["seed"] and sa["delay"] == sb["delay"]
        assert sa["peer"] == "1" and sb["peer"] == "2" and sa["peers"] == "1,2"
        assert sa["grant_wage_increase"] == "1" and sa["level"] == "1"
        # Nobody can join a running game.
        c = await Client.connect(port, "Carol")
        c.send(encode("JOIN", room="r1", password="pw"))
        assert (await c.expect("ERROR"))["code"] == "running"
    run(body)


def test_start_with_a_seat_empty(run):
    # A co-op room for 4 in which only 3 turned up: the owner starts anyway,
    # and the game is for the 3 present (the map follows the peers).
    async def body(server, port):
        a = await Client.connect(port, "Alice")
        b = await Client.connect(port, "Bob")
        c = await Client.connect(port, "Carol")
        a.send(encode("CREATE", room="four", password="", max=4, mode="coop", level=6))
        await a.expect("JOINED")
        for x in (b, c):
            x.send(encode("JOIN", room="four", password=""))
            await x.expect("JOINED")
            x.send(encode("READY", ready=1))
        a.send(encode("START"))
        starts = [await x.expect("START") for x in (a, b, c)]
        assert all(st["peers"] == "1,2,3" for st in starts)
        assert len({st["seed"] for st in starts}) == 1
    run(body)


def test_relay_and_fingerprint_check(run):
    async def body(server, port):
        a, b = await two_players_in_room(port)
        await start(a, b)
        a.send("C kind=hire peer=1 seq=1 step=3")
        assert await b.expect("C") == "C kind=hire peer=1 seq=1 step=3"
        a.send("S 1 1 fp-one")
        b.send("S 2 1 fp-one")
        assert await b.expect("S") == "S 1 1 fp-one"
        assert await a.expect("S") == "S 2 1 fp-one"
        # Someone else's peer number is refused and not relayed.
        b.send("C kind=hire peer=1 seq=9 step=4")
        assert (await b.expect("ERROR"))["code"] == "bad_command"
        a.send("S 1 2 fp-a")
        b.send("S 2 2 fp-b")
        assert (await a.expect("DESYNC"))["step"] == "2"
        assert (await b.expect("DESYNC"))["step"] == "2"
    run(body)


def test_game_starts_at_start_speed(run):
    # Argus: Slower, not Normal, for a start (both players get the same).
    async def body(server, port):
        a, b = await two_players_in_room(port)
        sa, sb = await start(a, b)
        assert sa["speed"] == sb["speed"] == srv.START_SPEED == "Slower"
    run(body)


def test_speed_is_shared_and_capped(run):
    async def body(server, port):
        a, b = await two_players_in_room(port)
        sa, _ = await start(a, b)
        b.send(encode("SPEED", speed="Pause"))
        assert (await a.expect("SPEED"))["speed"] == "Pause"
        assert (await b.expect("SPEED"))["peer"] == "2"
        room = server.rooms["r1"]
        room.pace = pacing.Pacing(delay=2, max_speed="Normal", one_way_ms=10)
        a.send(encode("SPEED", speed="And then some more"))
        assert (await a.expect("ERROR"))["code"] == "too_fast"
        a.send(encode("SPEED", speed="Slower"))
        assert (await b.expect("SPEED"))["speed"] == "Slower"
    run(body)


def test_owner_speed_control(run):
    async def body(server, port):
        a, b = await two_players_in_room(port, speed_control="owner")
        await start(a, b)
        b.send(encode("SPEED", speed="Pause"))
        assert (await b.expect("ERROR"))["code"] == "not_owner"
    run(body)


def test_leaving_during_game(run):
    async def body(server, port):
        a, b = await two_players_in_room(port)
        await start(a, b)
        b.send("S 2 5 x")
        await a.expect("S")
        await b.close()
        left = await a.expect("LEFT")
        assert left["peer"] == "2" and left["step"] == "5"
        # A pending report of the leaver no longer blocks the comparison.
        a.send("S 1 6 y")
        await asyncio.sleep(0.1)
        assert server.rooms["r1"].fingerprints == {}
    run(body)


def test_players_list_during_a_game(run, monkeypatch):
    # Every ping interval each player gets the room's players: name,
    # connected or left, ping over the last seconds, quiet time, last step.
    monkeypatch.setattr(srv, "PING_INTERVAL_GAME", 0.05)

    async def body(server, port):
        a, b = await two_players_in_room(port)
        await start(a, b)
        b.send("S 2 7 x")
        await a.expect("S")
        # Both answer pings while reading; a list with both pings comes soon.
        for _ in range(40):
            await b.expect("PLAYERS")
            p = await a.expect("PLAYERS")
            if int(p["rtt1"]) >= 0 and int(p["rtt2"]) >= 0:
                break
        assert p["n"] == "2"
        assert (p["peer1"], p["name1"], p["state1"]) == ("1", "Alice", "on")
        assert (p["peer2"], p["name2"], p["state2"], p["step2"]) == ("2", "Bob", "on", "7")
        assert int(p["rtt1"]) >= 0 and int(p["rtt2"]) >= 0 and int(p["quiet2"]) < 2
        await b.close()
        await a.expect("LEFT")
        p = await a.expect("PLAYERS")
        assert (p["name2"], p["state2"], p["rtt2"], p["step2"]) == ("Bob", "left", "-1", "7")
    run(body)


def test_owner_handover_in_lobby(run):
    async def body(server, port):
        a, b = await two_players_in_room(port)
        await a.close()
        await b.expect("OWNER")
        assert server.rooms["r1"].owner.name == "Bob"
        await b.close()
        await asyncio.sleep(0.1)
        assert "r1" not in server.rooms
    run(body)


def test_owner_removes_a_player_from_the_lobby(run):
    async def body(server, port):
        a, b = await two_players_in_room(port)
        b.send(encode("KICK", peer=1))  # not the owner
        assert (await b.expect("ERROR"))["code"] == "not_owner"
        a.send(encode("KICK", peer=2))
        kicked = await b.expect("KICKED")
        assert kicked["room"] == "r1" and kicked["by"] == "Alice"
        await a.expect("CHAT", text="Bob was removed by Alice")
        assert [p.name for p in server.rooms["r1"].players.values()] == ["Alice"]
        # Not back in that room for a while.
        b.send(encode("JOIN", room="r1", password="pw"))
        assert (await b.expect("ERROR"))["code"] == "kicked"
        server.rooms["r1"].kicked["bob"] = 0.0
        b.send(encode("JOIN", room="r1", password="pw"))
        await b.expect("JOINED")
        await a.close()
        await b.close()
    run(body)


def test_owner_turns_auctions_off(run):
    async def body(server, port):
        a, b = await two_players_in_room(port)
        b.send(encode("OPTION", auctions=0))  # not the owner
        assert (await b.expect("ERROR"))["code"] == "not_owner"
        a.send(encode("OPTION", auctions=0))
        assert (await b.expect("LOBBY", auctions=0))["room"] == "r1"
        a.send(encode("OPTION", tricks=0, sharing=0, helpers=0))
        lobby = await b.expect("LOBBY", tricks=0)
        assert lobby["sharing"] == "0" and lobby["auctions"] == "0" and lobby["helpers"] == "0"
        a.send(encode("OPTION", sharing=1))
        lobby = await b.expect("LOBBY", tricks=0)
        assert "sharing" not in lobby
        a.send(encode("OPTION", auctions=2, tricks=5))  # every plot; 5 is no value
        lobby = await b.expect("LOBBY", auctions=2)
        assert lobby["tricks"] == "0"
        _, sb = await start(a, b)
        assert sb["auctions"] == "2" and sb["tricks"] == "0" and "sharing" not in sb
        assert "rats" not in sb  # the rat attack is off by default
        assert "slowstart" not in sb  # and so is the slow start
        assert "pregnancy" not in sb  # and pregnancy
        await a.close()
        await b.close()
    run(body)


def test_owner_allows_the_rat_attack(run):
    async def body(server, port):
        a, b = await two_players_in_room(port)
        a.send(encode("OPTION", rats=1))
        assert (await b.expect("LOBBY", rats=1))["room"] == "r1"
        a.send(encode("OPTION", rats=0))  # back to the default: not listed
        lobby = await b.expect("LOBBY")
        while "rats" in lobby:
            lobby = await b.expect("LOBBY")
        a.send(encode("OPTION", rats=1))
        await b.expect("LOBBY", rats=1)
        _, sb = await start(a, b)
        assert sb["rats"] == "1"
        await a.close()
        await b.close()
    run(body)


def test_owner_allows_pregnancy(run):
    async def body(server, port):
        a, b = await two_players_in_room(port)
        a.send(encode("OPTION", pregnancy=1))
        assert (await b.expect("LOBBY", pregnancy=1))["room"] == "r1"
        _, sb = await start(a, b)
        assert sb["pregnancy"] == "1"
        await a.close()
        await b.close()
    run(body)


def test_slow_start_starts_at_slowest(run):
    async def body(server, port):
        a, b = await two_players_in_room(port)
        a.send(encode("OPTION", slowstart=1))
        assert (await b.expect("LOBBY", slowstart=1))["room"] == "r1"
        _, sb = await start(a, b)
        assert sb["slowstart"] == "1" and sb["speed"] == "Slowest"
        await a.close()
        await b.close()
    run(body)


def test_patients_and_staff_lists_are_always_sent(run):
    async def body(server, port):
        a, b = await two_players_in_room(port)
        # (By default: twice a single player hospital's patients, a list of
        # its own for every hospital; sent even so, Jan, 2026-12-04.)
        lobby = await b.expect("LOBBY")
        assert lobby["patients"] == "2" and lobby["staff"] == "1"
        a.send(encode("OPTION", patients=4, staff=2))
        await b.expect("LOBBY", patients=4, staff=2)
        a.send(encode("OPTION", patients=3))  # no such value
        a.send(encode("OPTION", patients=2))
        lobby = await b.expect("LOBBY", patients=2)
        assert lobby["staff"] == "2"
        _, sb = await start(a, b)
        assert sb["patients"] == "2" and sb["staff"] == "2"
        await a.close()
        await b.close()
    run(body)


def test_a_finished_game_is_recorded_for_the_daily_report(run, tmp_path, monkeypatch):
    monkeypatch.setenv("CORSIXTH_MP_STATS_DIR", str(tmp_path))

    async def body(server, port):
        a, b = await two_players_in_room(port)
        await start(a, b)
        await a.close()
        await b.close()
        await asyncio.sleep(0.2)
    run(body)
    lines = (tmp_path / "games.jsonl").read_text().splitlines()
    assert len(lines) == 1
    game = __import__("json").loads(lines[0])
    assert game["room"] == "r1" and game["humans"] == ["Alice", "Bob"] and game["bots"] == []
    assert game["ended"] >= game["started"]


def test_cosmetic_show_is_relayed_with_sender(run):
    async def body(server, port):
        a, b = await two_players_in_room(port)
        await start(a, b)
        a.send(encode("SHOW", kind="blueprint", room="gp", x=10, y=12, w=4, h=5, peer=9))
        show = await b.expect("SHOW")
        assert show == {"kind": "blueprint", "room": "gp", "x": "10", "y": "12", "w": "4",
                        "h": "5", "peer": "1"}
    run(body)


def test_health_check_answers_without_hello(run, monkeypatch):
    # A value the machine cannot give (here: no load average) is left out.
    monkeypatch.setattr(machine, "load", lambda: {"cpu": None, "mem": 45, "disk": 11})

    async def body(server, port):
        r, w = await asyncio.open_connection("127.0.0.1", port)
        w.write(b"HEALTH\n")
        verb, fields = decode((await r.readline()).decode())
        assert verb == "OK" and fields["rooms"] == "0"
        assert fields["mem"] == "45" and fields["disk"] == "11" and "cpu" not in fields
        w.close()
        assert server.players == {}
    run(body)


async def _http(port, request: bytes) -> bytes:
    r, w = await asyncio.open_connection("127.0.0.1", port)
    w.write(request)
    answer = await asyncio.wait_for(r.read(), 5)
    w.close()
    return answer


def test_web_health_check_on_the_game_port(run, monkeypatch):
    monkeypatch.setenv("CORSIXTH_MP_RELEASE", "mp-test-0123abcd")
    monkeypatch.setattr(machine, "load", lambda: {"cpu": 12, "mem": 45, "disk": 11})

    async def body(server, port):
        answer = await _http(port, b"GET /health HTTP/1.1\r\nHost: eu2.openth.org\r\n"
                                   b"User-Agent: Uptime-Kuma\r\nAccept: */*\r\n\r\n")
        head, text = answer.split(b"\r\n\r\n", 1)
        assert head.startswith(b"HTTP/1.1 200 OK\r\n")
        assert b"Content-Length: %d\r\n" % len(text) in head
        # The machine's load comes last: monitors look for "OK players".
        assert text == b"OK players=0 release=mp-test-0123abcd rooms=0 cpu=12 mem=45 disk=11\n"
        # A query string is ignored; HEAD gets the head alone.
        assert (await _http(port, b"GET /health?x=1 HTTP/1.0\r\n\r\n")).startswith(b"HTTP/1.1 200 OK")
        head_only = await _http(port, b"HEAD /health HTTP/1.1\r\nHost: x\r\n\r\n")
        assert head_only.startswith(b"HTTP/1.1 200 OK") and head_only.endswith(b"\r\n\r\n")
        # Any other page is not there, and none of it made a player.
        assert (await _http(port, b"GET / HTTP/1.1\r\n\r\n")).startswith(b"HTTP/1.1 404 Not Found")
        assert server.players == {}
    run(body)


def test_connections_per_address_are_limited():
    async def main():
        server = srv.Server(max_per_address=2)
        server.own_addresses = ()  # (the test connects from this machine)
        port = await server.start("127.0.0.1", 0)
        try:
            a = await Client.connect(port, "a")
            b = await Client.connect(port, "b")
            r, w = await asyncio.open_connection("127.0.0.1", port)
            fields = decode((await r.readline()).decode())[1]
            assert fields["code"] == "busy"
            w.close()
            await a.close()
            await asyncio.sleep(0.1)
            c = await Client.connect(port, "c")  # a slot is free again
            await b.close()
            await c.close()
        finally:
            await server.close()
    asyncio.run(main())


def run_with_referee(body):
    """Like `run`, with a referee configured whose start only records the token."""
    started = []

    async def fake_start(config, port, room, token):
        started.append((port, room, token))
        return None

    async def main():
        orig = srv.start_referee
        srv.start_referee = fake_start
        server = srv.Server(referee=srv.RefereeConfig(binary="x", source="", data=""))
        port = await server.start("127.0.0.1", 0)
        try:
            await body(server, port, started)
        finally:
            srv.start_referee = orig
            await server.close()
    asyncio.run(main())


async def connect_referee(port, room, token, build="b1"):
    r, w = await asyncio.open_connection("127.0.0.1", port)
    c = Client(r, w)
    c.send(encode("HELLO", proto=1, name="x", build=build, role="referee", room=room, token=token))
    return c


def test_referee_follows_and_checks_the_players():
    async def body(server, port, started):
        a, b = await two_players_in_room(port)
        sa, _ = await start(a, b)
        for _ in range(50):
            if started:
                break
            await asyncio.sleep(0.01)
        assert started and started[0][:2] == (port, "r1")
        token = started[0][2]
        # What happened before the referee came is replayed to it.
        a.send("C kind=early peer=1 seq=1 step=2")
        assert await b.expect("C") == "C kind=early peer=1 seq=1 step=2"
        # A wrong token is refused.
        bad = await connect_referee(port, "r1", "nope")
        assert (await bad.expect("ERROR"))["code"] == "not_referee"
        ref = await connect_referee(port, "r1", token)
        await ref.expect("WELCOME")
        st = await ref.expect("START")
        assert st["peer"] == "0" and st["seed"] == sa["seed"] and st["peers"] == "1,2"
        assert await ref.expect("C") == "C kind=early peer=1 seq=1 step=2"
        # Player commands reach the referee; the referee's lines reach nobody.
        a.send("C kind=hire peer=1 seq=1 step=3")
        assert await ref.expect("C") == "C kind=hire peer=1 seq=1 step=3"
        ref.send("C kind=hire peer=0 seq=1 step=3")
        ref.send("S 0 1 fp-one")
        a.send("S 1 1 fp-one")
        b.send("S 2 1 fp-one")
        assert await a.expect("S") == "S 2 1 fp-one"
        # The players agree with each other but not with the referee: a
        # quorum, so only the referee is repaired, from the host's game; the
        # players carry on without holding.
        a.send("S 1 2 fp-two")
        b.send("S 2 2 fp-two")
        ref.send("S 0 2 fp-other")
        save = await a.expect("SAVE")
        assert save["why"] == "referee" and save["step"] == "2"
        assert not any(x.startswith("C ") and "peer=0" in x for x in a.inbox + b.inbox)
        room = server.rooms["r1"]
        assert room.verified_step == 1
        # Meanwhile the players are still compared, and the referee's word
        # (wrong until it loads) is not.
        a.send("C kind=fire peer=1 seq=2 step=4")
        a.send("S 1 3 fp-three")
        b.send("S 2 3 fp-three")
        ref.send("S 0 3 fp-wrong")
        while await b.expect("S") != "S 1 3 fp-three":
            pass
        a.send(encode("SAVEDATA", d="QUJD"))
        a.send(encode("SAVED", step=2, parts=1))
        assert (await ref.expect("LOAD")) == {"step": "2", "parts": "1", "peers": "1,2", "bots": "", "standins": "", "hard": "", "easy": ""}
        assert (await ref.expect("SAVEDATA"))["d"] == "QUJD"
        assert (await ref.expect("LOADEND"))["step"] == "2"
        # The commands after the save, where the players have got to, go on.
        assert await ref.expect("C") == "C kind=hire peer=1 seq=1 step=3"
        assert await ref.expect("C") == "C kind=fire peer=1 seq=2 step=4"
        assert await ref.expect("S") == "S 1 3 fp-three"
        assert await ref.expect("S") == "S 2 3 fp-three"
        assert (await ref.expect("RESUME"))["step"] == "2"
        assert room.recovery is None and room.recoveries == 1
        # Nobody else loaded anything.
        assert not any(x.startswith(("HOLD", "LOAD")) for x in a.inbox + b.inbox)
        # The referee runs step 3 again and now agrees.
        ref.send("S 0 3 fp-three")
        for _ in range(50):
            if room.verified_step == 3:
                break
            await asyncio.sleep(0.01)
        assert room.verified_step == 3
    run_with_referee(body)


def test_referee_repair_falls_back_for_an_older_game(monkeypatch):
    monkeypatch.setattr(srv, "REFEREE_REPAIR_TIMEOUT", 0.2)

    async def body(server, port, started):
        a, b = await two_players_in_room(port)
        await start(a, b)
        for _ in range(50):
            if started:
                break
            await asyncio.sleep(0.01)
        ref = await connect_referee(port, "r1", started[0][2])
        await ref.expect("START")
        a.send("S 1 2 fp-two")
        b.send("S 2 2 fp-two")
        ref.send("S 0 2 fp-other")
        assert (await a.expect("SAVE"))["why"] == "referee"
        # (An older game does not send its save: everybody is repaired.)
        assert (await a.expect("HOLD"))["step"] == "2"
        assert (await b.expect("HOLD"))["step"] == "2"
    run_with_referee(body)


async def three_players_started(port):
    a = await Client.connect(port, "Alice")
    b = await Client.connect(port, "Bob")
    a.send(encode("CREATE", room="r1", password="pw", max=3, mode="shared", level=1))
    await a.expect("JOINED")
    b.send(encode("JOIN", room="r1", password="pw"))
    await b.expect("JOINED")
    c = await Client.connect(port, "Cid")
    c.send(encode("JOIN", room="r1", password="pw"))
    assert (await c.expect("JOINED"))["peer"] == "3"
    b.send(encode("READY", ready=1))
    c.send(encode("READY", ready=1))
    a.send(encode("START"))
    for x in (a, b, c):
        await x.expect("START")
    return a, b, c


def test_quorum_repairs_only_the_game_that_differs():
    async def body(server, port, started):
        a, b, c = await three_players_started(port)
        for _ in range(50):
            if started:
                break
            await asyncio.sleep(0.01)
        ref = await connect_referee(port, "r1", started[0][2])
        await ref.expect("START")
        a.send("C kind=hire peer=1 seq=1 step=5")
        # Ann and Bob agree, Cid does not; the referee's word comes last.
        a.send("S 1 3 fp-good")
        b.send("S 2 3 fp-good")
        c.send("S 3 3 fp-bad")
        await asyncio.sleep(0.05)
        room = server.rooms["r1"]
        assert room.recovery is not None and room.recovery.waiting_referee
        # Ann and Bob hear at once that Cid is repaired: their games go on
        # (no "out of sync" notice of their own).
        for x in (a, b):
            assert await x.expect("REPAIRING") == {"step": "3", "peers": "3"}
        assert not any(x.startswith("REPAIRING") for x in c.inbox)
        ref.send("S 0 3 fp-good")
        # Only Cid holds; the others carry on.
        assert (await c.expect("HOLD"))["step"] == "3"
        a.send("S 1 4 fp-on")
        b.send("S 2 4 fp-on")
        c.send(encode("HELD", step=3))
        # (The referee carries on after saving: why=quorum.)
        assert (await ref.expect("SAVE")) == {"step": "3", "why": "quorum"}
        ref.send(encode("SAVEDATA", d="QUJD"))
        ref.send(encode("SAVED", step=3, parts=1))
        assert (await c.expect("LOAD")) == {"step": "3", "parts": "1", "peers": "1,2,3", "bots": "", "standins": "", "hard": "", "easy": ""}
        assert (await c.expect("SAVEDATA"))["d"] == "QUJD"
        assert (await c.expect("LOADEND"))["step"] == "3"
        assert await c.expect("C") == "C kind=hire peer=1 seq=1 step=5"
        # Where the others are (they wait for Cid to catch up).
        assert await c.expect("S") == "S 1 4 fp-on"
        assert await c.expect("S") == "S 2 4 fp-on"
        assert (await c.expect("RESUME"))["step"] == "3"
        # ...and when Cid has the referee's game (they compare again).
        for x in (a, b):
            assert await x.expect("REPAIRED") == {"step": "3", "peers": "3"}
        assert not any(x.startswith(("HOLD", "LOAD")) for x in a.inbox + b.inbox + ref.inbox)
        assert not any(x.startswith("REPAIRED") for x in c.inbox + ref.inbox)
        assert room.recovery is None and room.recoveries == 1
        # Cid runs step 4 again (not compared twice), then all go on together.
        c.send("S 3 4 fp-on")
        for x in (a, b, c):
            x.send(f"S {x is a and 1 or x is b and 2 or 3} 5 fp-five")
        ref.send("S 0 5 fp-five")
        for _ in range(50):
            if room.verified_step == 5:
                break
            await asyncio.sleep(0.01)
        assert room.verified_step == 5 and room.desync_step is None
        # Cid differs again soon after: this time everybody loads the
        # referee's game (Bot Bertie on MOUNT EVEREST, 2026-11-15: 145
        # repairs of his game alone, each differing again).
        a.send("S 1 6 fp-six")
        b.send("S 2 6 fp-six")
        c.send("S 3 6 fp-odd")
        for x in (a, b, c):
            assert (await x.expect("HOLD"))["step"] == "6"
        assert room.quorum_repaired == {}
    run_with_referee(body)


def test_no_quorum_repairs_everybody():
    async def body(server, port, started):
        a, b, c = await three_players_started(port)
        for _ in range(50):
            if started:
                break
            await asyncio.sleep(0.01)
        ref = await connect_referee(port, "r1", started[0][2])
        await ref.expect("START")
        # Three different games: nobody is right.
        a.send("S 1 3 fp-a")
        b.send("S 2 3 fp-b")
        c.send("S 3 3 fp-c")
        for x in (a, b, c):
            assert (await x.expect("HOLD"))["step"] == "3"
    run_with_referee(body)


def test_quorum_against_the_referee_repairs_everybody():
    async def body(server, port, started):
        a, b, c = await three_players_started(port)
        for _ in range(50):
            if started:
                break
            await asyncio.sleep(0.01)
        ref = await connect_referee(port, "r1", started[0][2])
        await ref.expect("START")
        ref.send("S 0 3 fp-ref")  # (the referee first this time)
        await asyncio.sleep(0.05)
        a.send("S 1 3 fp-good")
        b.send("S 2 3 fp-good")
        c.send("S 3 3 fp-bad")
        for x in (a, b, c):
            assert (await x.expect("HOLD"))["step"] == "3"
    run_with_referee(body)


def test_referee_with_another_build_is_refused():
    async def body(server, port, started):
        a, b = await two_players_in_room(port)
        await start(a, b)
        for _ in range(50):
            if started:
                break
            await asyncio.sleep(0.01)
        ref = await connect_referee(port, "r1", started[0][2], build="other")
        assert (await ref.expect("ERROR"))["code"] == "build_mismatch"
        assert server.rooms["r1"].referee is None
    run_with_referee(body)


def test_desync_repair_from_the_referee_save():
    async def body(server, port, started):
        a, b = await two_players_in_room(port)
        await start(a, b)
        for _ in range(50):
            if started:
                break
            await asyncio.sleep(0.01)
        ref = await connect_referee(port, "r1", started[0][2])
        await ref.expect("START")
        a.send("C kind=hire peer=1 seq=1 step=2")
        a.send("S 1 3 fp-a")
        b.send("S 2 3 fp-b")
        assert (await a.expect("HOLD"))["step"] == "3"
        assert (await b.expect("HOLD"))["step"] == "3"
        # Sent before stopping: still logged, so replayed after the load.
        b.send("C kind=hire peer=2 seq=1 step=5")
        a.send(encode("HELD", step=4))
        b.send(encode("HELD", step=3))
        # The referee runs to the step every player has run, then saves.
        assert (await ref.expect("SAVE"))["step"] == "3"
        ref.send(encode("SAVEDATA", d="QUJD=="))
        ref.send(encode("SAVEDATA", d="REVG"))
        ref.send(encode("SAVED", step=3, parts=2))
        for c in (a, b, ref):
            assert (await c.expect("LOAD")) == {"step": "3", "parts": "2", "peers": "1,2", "bots": "", "standins": "", "hard": "", "easy": ""}
            assert (await c.expect("SAVEDATA"))["d"] == "QUJD=="
            assert (await c.expect("SAVEDATA"))["d"] == "REVG"
            assert (await c.expect("LOADEND"))["step"] == "3"
            assert await c.expect("C") == "C kind=hire peer=2 seq=1 step=5"
            assert (await c.expect("RESUME"))["step"] == "3"
        room = server.rooms["r1"]
        assert room.recovery is None and room.recoveries == 1 and room.desync_step is None
        # The games go on from step 3 and are compared again.
        a.send("S 1 4 fp-ok")
        b.send("S 2 4 fp-ok")
        ref.send("S 0 4 fp-ok")
        assert await b.expect("S") == "S 1 4 fp-ok"
        for _ in range(50):
            if room.verified_step == 4:
                break
            await asyncio.sleep(0.01)
        assert room.verified_step == 4
    run_with_referee(body)


def test_desync_without_referee_answer_ends_the_game(monkeypatch):
    monkeypatch.setattr(srv, "RECOVERY_TIMEOUT", 0.2)

    async def body(server, port, started):
        a, b = await two_players_in_room(port)
        await start(a, b)
        for _ in range(50):
            if started:
                break
            await asyncio.sleep(0.01)
        ref = await connect_referee(port, "r1", started[0][2])
        await ref.expect("START")
        a.send("S 1 1 fp-a")
        b.send("S 2 1 fp-b")
        await a.expect("HOLD")
        a.send(encode("HELD", step=1))
        b.send(encode("HELD", step=1))
        await ref.expect("SAVE")
        # The referee never answers: after the timeout the game is over.
        assert (await a.expect("DESYNC"))["step"] == "1"
        assert (await b.expect("DESYNC"))["step"] == "1"
    run_with_referee(body)


def test_rejoin_a_running_game_under_the_same_name():
    async def body(server, port, started):
        a, b = await two_players_in_room(port)
        await start(a, b)
        for _ in range(50):
            if started:
                break
            await asyncio.sleep(0.01)
        ref = await connect_referee(port, "r1", started[0][2])
        await ref.expect("START")
        b.send("S 2 6 fp")
        await b.close()
        assert (await a.expect("LEFT"))["peer"] == "2"
        # Somebody else gets the list of places; a person's is not theirs.
        eve = await Client.connect(port, "Eve")
        eve.send(encode("JOIN", room="r1", password="pw"))
        seats = await eve.expect("SEATS")
        assert seats["n"] == "2" and (seats["name1"], seats["state1"]) == ("Alice", "on")
        assert (seats["name2"], seats["state2"]) == ("Bob", "left")
        eve.send(encode("JOIN", room="r1", password="pw", seat=1))
        assert (await eve.expect("ERROR"))["code"] == "seat_taken"
        await eve.close()
        # The same name gets their place at once, and the start without a
        # level to load.
        back = await Client.connect(port, "bob")
        back.send(encode("JOIN", room="r1", password="pw"))
        assert (await back.expect("JOINED"))["peer"] == "2"
        st = await back.expect("START")
        assert st["resume"] == "1" and st["peer"] == "2" and st["active"] == "1,2"
        assert (await a.expect("HOLD")) is not None
        a.send(encode("HELD", step=7))
        assert (await ref.expect("SAVE"))["step"] == "7"
        ref.send(encode("SAVEDATA", d="eA=="))
        ref.send(encode("SAVED", step=7, parts=1))
        for c in (a, back, ref):
            assert (await c.expect("LOAD")) == {"step": "7", "parts": "1", "peers": "1,2", "bots": "", "standins": "", "hard": "", "easy": ""}
            assert (await c.expect("SAVEDATA"))["d"] == "eA=="
            await c.expect("LOADEND")
            assert (await c.expect("RESUME"))["step"] == "7"
        assert sorted(server.rooms["r1"].players) == [1, 2]
    run_with_referee(body)


def test_diagnostics_after_a_desync_go_to_the_log(run, caplog):
    async def body(server, port):
        a, b = await two_players_in_room(port)
        await start(a, b)
        with caplog.at_level("WARNING", logger="corsixth_mp"):
            a.send(encode("DIAG", step=7, part=1, text="date 1-01-01T07; 12:Doctor@3,4"))
            a.send(encode("PING", id=1))
            await a.expect("PONG")
        assert any("12:Doctor@3,4" in r.getMessage() and "'Alice'" in r.getMessage()
                   for r in caplog.records)
        # Each desync has its own budget: a long report does not cut the next short.
        big = "x" * 60_000  # (a line is at most 64 KiB)
        for step in (20, 30):
            for part in range(1, 5):
                a.send(encode("DIAG", step=step, part=part, text=big))
            a.send(encode("DIAG", step=step, part=5, text="end of step %d" % step))
        a.send(encode("PING", id=3))
        await a.expect("PONG")
        for step in (20, 30):
            assert any("end of step %d" % step in r.getMessage() for r in caplog.records)
        # Nothing is relayed to the other player.
        b.send(encode("PING", id=2))
        await b.expect("PONG")
        assert not any(x.startswith("DIAG") for x in b.inbox)
    run(body)


def test_continue_a_saved_game(run):
    async def body(server, port):
        tom = await Client.connect(port, "Tom")
        sara = await Client.connect(port, "Sara")
        tom.send(encode("CREATE", room="again", password="", max=2, mode="coop", level=3,
                        step=300, date="1-02-10T05", seats="SARA,TOM", **{"continue": 1}))
        joined = await tom.expect("JOINED")
        assert joined["continue"] == "1" and joined["date"] == "1-02-10T05"
        sara.send(encode("LIST"))
        room = await sara.expect("ROOM")
        assert room["continue"] == "1"
        sara.send(encode("JOIN", room="again", password=""))
        await sara.expect("JOINED")
        sara.send(encode("READY", ready=1))
        tom.send(encode("START"))
        st_t, st_s = await tom.expect("START"), await sara.expect("START")
        # Each gets the hospital with their name back (Tom hosts this time).
        assert st_t["resume"] == "1" and st_t["seats"] == "1:2,2:1" and st_s["seats"] == "1:2,2:1"
        # The host sends the save; everybody loads it.
        sara.send(encode("SAVEDATA", d="bm9wZQ=="))  # not the host: ignored
        tom.send(encode("SAVEDATA", d="eHl6"))
        tom.send(encode("SAVED", step=300, parts=1))
        for c in (tom, sara):
            assert (await c.expect("LOAD")) == {"step": "300", "parts": "1", "peers": "1,2", "bots": "", "standins": "", "hard": "", "easy": ""}
            assert (await c.expect("SAVEDATA"))["d"] == "eHl6"
            await c.expect("LOADEND")
            assert (await c.expect("RESUME"))["step"] == "300"
    run(body)


def test_private_chat_reaches_only_the_addressee(run):
    async def body(server, port):
        a, b = await two_players_in_room(port)
        c = await Client.connect(port, "Cleo")
        server.rooms["r1"].max_players = 3
        c.send(encode("JOIN", room="r1", password="pw"))
        await c.expect("JOINED")
        a.send(encode("CHAT", text="psst", to=2))
        got = await b.expect("CHAT", text="psst")
        assert got["to"] == "2" and got["name"] == "Alice"
        assert (await a.expect("CHAT", text="psst"))["to"] == "2"  # the sender's copy
        a.send(encode("CHAT", text="hello all"))
        assert (await c.expect("CHAT", text="hello all")).get("to") is None
        assert not any("psst" in line for line in c.inbox)
        # A team line: the listed team mates and the sender, nobody else (the
        # sender and unknown peers are dropped from the list).
        a.send(encode("CHAT", text="team only", to="3,1,9", team=1))
        got = await c.expect("CHAT", text="team only")
        assert got["to"] == "3" and got["team"] == "1" and got["name"] == "Alice"
        assert (await a.expect("CHAT", text="team only"))["team"] == "1"  # the sender's copy
        a.send(encode("CHAT", text="after"))
        await b.expect("CHAT", text="after")
        assert not any("team only" in line for line in b.inbox)
        # A private line to several (a bot's note to a hospital's players)
        # reaches only those; one to somebody who has left reaches nobody
        # (it went to everybody before).
        a.send(encode("CHAT", text="to two", to="2,3"))
        assert (await b.expect("CHAT", text="to two"))["to"] == "2"
        assert (await c.expect("CHAT", text="to two"))["to"] == "3"
        a.send(encode("CHAT", text="to the gone", to="9"))
        a.send(encode("CHAT", text="last"))
        await b.expect("CHAT", text="last")
        await c.expect("CHAT", text="last")
        assert not any("to the gone" in line for line in b.inbox + c.inbox)
    run(body)


def test_banter_mark_goes_along(run):
    async def body(server, port):
        a, b = await two_players_in_room(port)
        # Small talk keeps its mark (everybody, private, team); other lines
        # get none, whatever else they send.
        a.send(encode("CHAT", text="hi all", banter=1))
        assert (await b.expect("CHAT", text="hi all"))["banter"] == "1"
        a.send(encode("CHAT", text="psst", to=2, banter=1))
        assert (await b.expect("CHAT", text="psst"))["banter"] == "1"
        a.send(encode("CHAT", text="mates", to="2", team=1, banter=1))
        assert (await b.expect("CHAT", text="mates"))["banter"] == "1"
        a.send(encode("CHAT", text="plain", banter="yes"))
        assert "banter" not in await b.expect("CHAT", text="plain")
    run(body)


def test_a_bots_answer_names_whom_it_answers(run):
    async def body(server, port):
        a, b = await two_players_in_room(port)
        # A person cannot mark a line as an answer to somebody.
        a.send(encode("CHAT", text="not an answer", re=2))
        assert "re" not in await b.expect("CHAT", text="not an answer")
        # A bot can (each game shows the answer to its player even with
        # BOT CHAT off), but only to a player of the room.
        alice = server.rooms["r1"].players[1]
        alice.is_bot = True
        a.send(encode("CHAT", text="Of course, Bob!", re=2))
        assert (await b.expect("CHAT", text="Of course, Bob!"))["re"] == "2"
        a.send(encode("CHAT", text="psst", to=2, re=2))
        assert (await b.expect("CHAT", text="psst"))["re"] == "2"
        a.send(encode("CHAT", text="nobody", re=9))
        assert "re" not in await b.expect("CHAT", text="nobody")
    run(body)


def test_bot_line_place_and_values_go_along(run):
    async def body(server, port):
        a, b = await two_players_in_room(port)
        # A bot's line: its place in bot_chat and its values reach the others
        # (each game shows it in its own language); nonsense is left out.
        a.send(encode("CHAT", text="Nice rats, Ann.", line="lines.tricked.rats.4", v_name="Ann",
                      v_room="@room:gp|GP", line2="lines.gift_spent.1", w_spent="@spent:loan:$5,000|x",
                      v_bad_KEY="x", other="y"))
        got = await b.expect("CHAT", text="Nice rats, Ann.")
        assert got["line"] == "lines.tricked.rats.4" and got["v_name"] == "Ann"
        assert got["v_room"] == "@room:gp|GP" and got["line2"] == "lines.gift_spent.1"
        assert got["w_spent"] == "@spent:loan:$5,000|x"
        assert "v_bad_KEY" not in got and "other" not in got
        # Values without a valid line go nowhere.
        a.send(encode("CHAT", text="plain", line="../etc", v_name="Ann"))
        got = await b.expect("CHAT", text="plain")
        assert "line" not in got and "v_name" not in got
    run(body)


def test_chat_line_fields_are_checked():
    fields = srv._chat_line_fields({"line": "lines.greet.friendly.3", "v_name": "x" * 400,
                                    **{f"v_{chr(97 + i)}": "1" for i in range(20)}})
    assert fields["line"] == "lines.greet.friendly.3"
    assert sum(1 for k in fields if k.startswith("v_")) == 12
    assert all(len(v) <= 300 for v in fields.values())
    assert srv._chat_line_fields({"v_name": "Ann"}) == {}
    assert srv._chat_line_fields({"line": "lines"}) == {}


def test_bot_note_language_is_its_team_mates():
    room = srv.Room.__new__(srv.Room)
    room.players = {}
    bot = srv.Player(writer=None, pid=1, name="Bot Agnes", is_bot=True, team=1, lang="en")
    ann = srv.Player(writer=None, pid=2, name="Ann", team=1, lang="cs")
    bob = srv.Player(writer=None, pid=3, name="Bob", team=2, lang="de")
    for peer, p in enumerate((bot, ann, bob), 1):
        p.peer, p.room = peer, room
        room.players[peer] = p
    s = srv.Server.__new__(srv.Server)
    assert s._note_language(bot) == "Czech"
    carl = srv.Player(writer=None, pid=4, name="Carl", team=1, lang="de", peer=4, room=room)
    room.players[4] = carl
    assert s._note_language(bot) is None  # two languages on its team: English
    carl.lang = "cs"
    assert s._note_language(bot) == "Czech"
    ann.lang = carl.lang = "en"
    assert s._note_language(bot) is None


def test_competitive_room_and_continued_seats(run):
    async def body(server, port):
        a = await Client.connect(port, "Ann")
        a.send(encode("CREATE", room="race", password="", max=3, mode="competitive", level=2))
        assert (await a.expect("JOINED"))["mode"] == "competitive"
        b = await Client.connect(port, "Ben")
        b.send(encode("LIST"))
        assert (await b.expect("ROOM"))["mode"] == "competitive"
        # A continued competitive game seats every player at their hospital.
        tom = await Client.connect(port, "Tom")
        sara = await Client.connect(port, "Sara")
        tom.send(encode("CREATE", room="again", password="", max=2, mode="competitive", level=3,
                        step=300, date="1-02-10T05", seats="SARA,TOM", **{"continue": 1}))
        await tom.expect("JOINED")
        sara.send(encode("JOIN", room="again", password=""))
        await sara.expect("JOINED")
        sara.send(encode("READY", ready=1))
        tom.send(encode("START"))
        st = await tom.expect("START")
        assert st["mode"] == "competitive" and st["seats"] == "1:2,2:1"
        # Unknown modes are still refused.
        x = await Client.connect(port, "Xena")
        x.send(encode("CREATE", room="odd", password="", max=2, mode="battle", level=1))
        assert (await x.expect("ERROR"))["code"] == "bad_room"
    run(body)


def test_derive_mode():
    assert srv.derive_mode([(1, 1), (1, 1)]) == "shared"
    assert srv.derive_mode([(1, 1), (2, 1), (2, 1)]) == "coop"
    assert srv.derive_mode([(1, 1), (2, 2), (3, 3)]) == "competitive"
    assert srv.derive_mode([(1, 1), (2, 1), (3, 2)]) == "teams"
    assert srv.derive_mode([(1, 1), (1, 1), (2, 2)]) == "teamshared"
    assert srv.derive_mode([(1, 1), (1, 1), (2, 2), (3, 3)]) == "mixed"


def test_colours_and_teams(run):
    async def body(server, port):
        a = await Client.connect(port, "Ann")
        a.send(encode("CREATE", room="free", password="", max=4, level=2))
        joined = await a.expect("JOINED")
        assert joined["free"] == "1" and joined["mode"] == "coop"
        me = await a.expect("PLAYER")
        assert (me["colour"], me["team"]) == ("1", "1")
        b = await Client.connect(port, "Ben")
        b.send(encode("JOIN", room="free", password=""))
        await b.expect("JOINED")
        # A newcomer gets the next colour and the team after the player above
        # (Argus and Jan, 2026-11-21: not everybody on team 1): a race.
        ben = await b.expect("PLAYER", peer="2")
        assert (ben["colour"], ben["team"]) == ("2", "2")
        assert (await b.expect("LOBBY"))["mode"] == "competitive"
        # Ben joins Ann's team: co-op; back on his own: a race again.
        b.send(encode("SEAT", team=1))
        await b.expect("PLAYER", peer="2", team="1")
        assert (await b.expect("LOBBY"))["mode"] == "coop"
        b.send(encode("SEAT", team=2))
        await b.expect("PLAYER", peer="2", team="2")
        assert (await b.expect("LOBBY"))["mode"] == "competitive"
        c = await Client.connect(port, "Cleo")
        c.send(encode("JOIN", room="free", password=""))
        await c.expect("JOINED")
        cleo = await c.expect("PLAYER", peer="3")
        assert (cleo["colour"], cleo["team"]) == ("3", "3")
        assert (await c.expect("LOBBY"))["mode"] == "competitive"
        # Ben's colour brings his team: Cleo shares his hospital.
        c.send(encode("SEAT", colour=2))
        await c.expect("PLAYER", peer="3", colour="2", team="2")
        assert (await c.expect("LOBBY"))["mode"] == "teamshared"
        # A new team for one who shares a hospital takes them to a colour of
        # their own; it moves nobody else (the players of 3 December 2026
        # kept changing each other's).
        b.send(encode("SEAT", team=3))
        await b.expect("PLAYER", peer="2", colour="3", team="3")
        assert (await b.expect("LOBBY"))["mode"] == "competitive"
        # Nobody changes another person, the owner neither (only bots); colours
        # and teams are 1 to 8.
        a.send(encode("SEAT", team=3, peer=3))
        assert (await a.expect("ERROR"))["code"] == "not_owner"
        b.send(encode("SEAT", colour=4, peer=3))
        assert (await b.expect("ERROR"))["code"] == "not_owner"
        b.send(encode("SEAT", team=9))
        assert (await b.expect("ERROR"))["code"] == "bad_seat"
        # Cleo shares Ben's hospital again: his team.
        c.send(encode("SEAT", colour=3))
        await c.expect("PLAYER", peer="3", colour="3", team="3")
        assert (await c.expect("LOBBY"))["mode"] == "teamshared"
        # One colour for all: one shared hospital.
        a.send(encode("SEAT", colour=3))
        await a.expect("PLAYER", peer="1", colour="3", team="3")
        assert (await a.expect("LOBBY"))["mode"] == "shared"
        a.send(encode("SEAT", colour=1))
        a.send(encode("SEAT", team=1))
        await a.expect("PLAYER", peer="1", colour="1", team="1")
        b.send(encode("READY", ready=1))
        c.send(encode("READY", ready=1))
        a.send(encode("START"))
        st = await a.expect("START")
        assert st["mode"] == "teamshared" and st["colours"] == "1:1,2:3,3:3" and st["teams"] == "1:1,2:3,3:3"
        # A preset seats newcomers as that mode would (the scripted tests).
        d = await Client.connect(port, "Dan")
        d.send(encode("CREATE", room="race", password="", max=2, mode="competitive", level=1))
        assert (await d.expect("JOINED"))["mode"] == "competitive"
        e = await Client.connect(port, "Eve")
        e.send(encode("JOIN", room="race", password=""))
        eve = await e.expect("PLAYER", peer="2")
        assert (eve["colour"], eve["team"]) == ("2", "2")
        # A room asked for as co-op keeps newcomers on the owner's team.
        f = await Client.connect(port, "Fay")
        f.send(encode("CREATE", room="together", password="", max=2, mode="coop", level=1))
        assert (await f.expect("JOINED"))["mode"] == "coop"
        g = await Client.connect(port, "Gus")
        g.send(encode("JOIN", room="together", password=""))
        gus = await g.expect("PLAYER", peer="2")
        assert (gus["colour"], gus["team"]) == ("2", "1")
    run(body)


def test_eight_places_and_the_levels_hospitals(run):
    """A new room has as many places as the level has hospitals (4 unless the
    client says more, up to 8); newcomers get a colour each."""
    async def body(server, port):
        for room, hospitals, places in (("four", None, 4), ("eight", 8, 8)):
            fields = dict(room=room, password="", max=9, level=8)
            if hospitals:
                fields["hospitals"] = hospitals
            names = [n + room[0].upper() for n in ("Ann", "Ben", "Cleo", "Dan", "Eve", "Fay", "Gus", "Hal", "Ida")]
            clients = [await Client.connect(port, names[0])]
            clients[0].send(encode("CREATE", **fields))
            joined = await clients[0].expect("JOINED")
            assert joined["max"] == str(places)
            colours = [(await clients[0].expect("PLAYER"))["colour"]]
            for i in range(1, places):
                c = await Client.connect(port, names[i])
                c.send(encode("JOIN", room=room, password=""))
                await c.expect("JOINED")
                colours.append((await c.expect("PLAYER", peer=str(i + 1)))["colour"])
                clients.append(c)
            assert colours == [str(i) for i in range(1, places + 1)]
            extra = await Client.connect(port, names[places])
            extra.send(encode("JOIN", room=room, password=""))
            assert (await extra.expect("ERROR"))["code"] == "room_full"
            for c in clients:
                await c.close()
        # Colour 8 is a colour (the room for 8 is still there).
        dan = await Client.connect(port, "Dan")
        dan.send(encode("CREATE", room="pick", password="", max=3, level=8, hospitals=8))
        await dan.expect("JOINED")
        dan.send(encode("SEAT", colour=8))
        await dan.expect("PLAYER", peer="1", colour="8")
    run(body)


def test_other_theme_hospital_edition_gets_the_referees_game():
    """With a referee, a player whose level files are of another edition is let
    in; their game starts from the referee's (START resume=1), the others
    hold at step 0 until it is there."""
    referees = []

    async def fake_referee(config, port, room, token):
        referees.append(token)
        return None

    async def main():
        orig = srv.start_referee
        srv.start_referee = fake_referee
        server = srv.Server(referee=srv.RefereeConfig(binary="x", source="", data=""),
                            data_check=builds.DataCheck(data="899c66d0"))
        port = await server.start("127.0.0.1", 0)
        try:
            ann = await Client.connect(port, "Ann")
            r, w = await asyncio.open_connection("127.0.0.1", port)
            frank = Client(r, w)
            frank.send(encode("HELLO", proto=1, name="Frank", build="b1", data="b9023dec"))
            await frank.expect("WELCOME")
            ann.send(encode("CREATE", room="cd", password="", max=2, mode="coop", level=1))
            await ann.expect("JOINED")
            frank.send(encode("JOIN", room="cd", password=""))
            await frank.expect("JOINED")
            frank.send(encode("READY", ready=1))
            await ann.expect("PLAYER", peer="2", ready="1")
            ann.send(encode("START"))
            assert "resume" not in await ann.expect("START")
            assert (await frank.expect("START"))["resume"] == "1"
            hold = await ann.expect("HOLD")
            assert hold["step"] == "0" and hold["why"] == "rejoin"
            ann.send(encode("HELD", step=0))
            # The referee comes and is asked for its game at step 0.
            for _ in range(100):
                if referees:
                    break
                await asyncio.sleep(0.01)
            r, w = await asyncio.open_connection("127.0.0.1", port)
            ref = Client(r, w)
            ref.send(encode("HELLO", proto=1, name="referee", build="b1", role="referee", room="cd",
                            token=referees[0]))
            await ref.expect("WELCOME")
            assert (await ref.expect("SAVE"))["step"] == "0"
            assert not any(line.startswith("HOLD") for line in frank.inbox)
        finally:
            srv.start_referee = orig
            await server.close()
    asyncio.run(main())

    # Without a referee, another edition is still turned away.
    async def no_referee():
        server = srv.Server(data_check=builds.DataCheck(data="899c66d0"))
        port = await server.start("127.0.0.1", 0)
        try:
            r, w = await asyncio.open_connection("127.0.0.1", port)
            w.write(encode("HELLO", proto=1, name="Frank", build="b1", data="b9023dec").encode() + b"\n")
            assert decode((await r.readline()).decode())[1]["code"] == "data_mismatch"
        finally:
            await server.close()
    asyncio.run(no_referee())


def run_with_bots(body, with_referees=False):
    """A server that can run bots (and the referee); starting either only
    records what would have been started (with_referees: the body gets the
    referees' tokens too). Each bot a game of its own (the shared bot game:
    run_with_shared_bots)."""
    bots, referees = [], []

    async def fake_bot(config, port, room, token, name, mode, stand_in=False, level="normal"):
        bots.append({"room": room, "token": token, "name": name, "mode": mode,
                     "stand_in": stand_in, "level": level})
        return None

    async def fake_referee(config, port, room, token):
        referees.append(token)
        return None

    async def main():
        orig = srv.start_bot, srv.start_referee
        srv.start_bot, srv.start_referee = fake_bot, fake_referee
        server = srv.Server(referee=srv.RefereeConfig(binary="x", source="", data=""), shared_bots=False)
        port = await server.start("127.0.0.1", 0)
        try:
            await (body(server, port, bots, referees) if with_referees else body(server, port, bots))
        finally:
            srv.start_bot, srv.start_referee = orig
            await server.close()
    asyncio.run(main())


class FakeProc:
    def __init__(self) -> None:
        self.returncode = None
        self.pid = 4242
        self.terminated = 0

    def terminate(self) -> None:
        self.terminated += 1
        self.returncode = -15


def run_with_shared_bots(body, workdir):
    """A server whose rooms' bots share one game (bot_host.lua): the body
    gets the started games ({room, control, proc}) and the bots started alone."""
    hosts, alone = [], []

    async def fake_host(config, port, room, token, control, mode):
        proc = FakeProc()
        hosts.append({"room": room, "control": control, "mode": mode, "proc": proc})
        return proc

    async def fake_bot(config, port, room, token, name, mode, stand_in=False, level="normal"):
        alone.append({"room": room, "token": token, "name": name, "stand_in": stand_in})
        return None

    async def fake_referee(config, port, room, token):
        return None

    async def main():
        orig = srv.start_bot, srv.start_bot_host, srv.start_referee
        srv.start_bot, srv.start_bot_host, srv.start_referee = fake_bot, fake_host, fake_referee
        # (The referee's scripts must have the shared game.)
        source = workdir / "source"
        (source / "scripts" / "multiplayer").mkdir(parents=True)
        (source / "scripts" / "multiplayer" / "bot_host.lua").write_text("-- test\n")
        server = srv.Server(referee=srv.RefereeConfig(binary="x", source=str(source), data="",
                                                      workdir=str(workdir / "work")))
        assert server.shared_bots
        port = await server.start("127.0.0.1", 0)
        try:
            await body(server, port, hosts, alone)
        finally:
            srv.start_bot, srv.start_bot_host, srv.start_referee = orig
            await server.close()
    asyncio.run(main())


async def shared_bot_lines(control, n):
    """The bots the server added to a shared game: {name, token, level}."""
    for _ in range(100):
        try:
            with open(control, encoding="utf-8") as f:
                lines = [decode(line.rstrip("\n")) for line in f if line.strip()]
        except FileNotFoundError:
            lines = []
        if len(lines) >= n:
            assert all(verb == "ADD" for verb, _ in lines)
            return [fields for _, fields in lines]
        await asyncio.sleep(0.01)
    raise AssertionError(f"{len(lines)} bots in {control}, expected {n}")


def test_a_rooms_bots_share_one_game(tmp_path):
    async def body(server, port, hosts, alone):
        ann = await Client.connect(port, "Ann")
        ann.send(encode("CREATE", room="solo", password="", max=4, mode="competitive", level=1))
        await ann.expect("JOINED")
        for _ in range(3):
            ann.send(encode("BOT", add=1))
        await ann.expect("LOBBY", starting=3)
        # One game for the three, which gets every bot as a line.
        assert len(hosts) == 1 and not alone
        assert hosts[0]["room"] == "solo" and hosts[0]["mode"] == "competitive"
        added = await shared_bot_lines(hosts[0]["control"], 3)
        assert [a["name"] for a in added] == ["Bot Agnes", "Bot Bertie", "Bot Clive"]
        assert {a["level"] for a in added} == {"normal"}
        # Each bot joins on a connection of its own, with its token.
        conns = []
        for a in added:
            c = await connect_bot(port, {"room": "solo", "token": a["token"]})
            await c.expect("JOINED")
            conns.append(c)
        player = await ann.expect("PLAYER", name="Bot Bertie")
        # Taking one away closes only its connection: the game goes on for
        # the others.
        ann.send(encode("BOT", remove=player["peer"]))
        with pytest.raises(ConnectionError):
            await conns[1].expect("NEVER")
        assert hosts[0]["proc"].terminated == 0
        # A bot added later goes into the same game.
        ann.send(encode("BOT", add=1))
        added = await shared_bot_lines(hosts[0]["control"], 4)
        assert added[3]["name"] == "Bot Bertie" and len(hosts) == 1
        # The room closes: the game ends with it.
        await ann.close()
        for _ in range(100):
            if "solo" not in server.rooms:
                break
            await asyncio.sleep(0.01)
        assert "solo" not in server.rooms
        assert hosts[0]["proc"].terminated == 1
    run_with_shared_bots(body, tmp_path)


def test_bots_run_alone_without_the_shared_game_script():
    # (A referee set up from before bot_host.lua: one game per bot.)
    server = srv.Server(referee=srv.RefereeConfig(binary="x", source="/nowhere", data=""))
    assert not server.shared_bots


def test_a_new_shared_game_once_the_last_one_ended(tmp_path):
    async def body(server, port, hosts, alone):
        ann = await Client.connect(port, "Ann")
        ann.send(encode("CREATE", room="solo", password="", max=4, mode="coop", level=1))
        await ann.expect("JOINED")
        ann.send(encode("BOT", add=1))
        await shared_bot_lines((await started_hosts(hosts, 1))[0]["control"], 1)
        hosts[0]["proc"].returncode = 0  # (it ended: its bots had gone)
        ann.send(encode("BOT", add=1))
        await started_hosts(hosts, 2)
        added = await shared_bot_lines(hosts[1]["control"], 1)
        assert hosts[1]["control"] != hosts[0]["control"] and added[0]["name"] == "Bot Bertie"
    run_with_shared_bots(body, tmp_path)


async def started_hosts(hosts, n):
    for _ in range(100):
        if len(hosts) >= n:
            return hosts
        await asyncio.sleep(0.01)
    raise AssertionError(f"{len(hosts)} shared bot games started, expected {n}")


async def started_bots(bots, n):
    for _ in range(100):
        if len(bots) >= n:
            return bots
        await asyncio.sleep(0.01)
    raise AssertionError(f"{len(bots)} bots started, expected {n}")


async def connect_bot(port, bot, build="b1"):
    r, w = await asyncio.open_connection("127.0.0.1", port)
    c = Client(r, w)
    c.send(encode("HELLO", proto=1, name="whatever", build=build, role="bot", room=bot["room"],
                  token=bot["token"]))
    return c


def test_bots_join_on_the_owners_request_and_play():
    async def body(server, port, bots):
        ann = await Client.connect(port, "Ann")
        ann.send(encode("CREATE", room="solo", password="", max=4, mode="competitive", level=1))
        assert (await ann.expect("JOINED"))["bots"] == "1"
        ann.send(encode("BOT", add=1))
        ann.send(encode("BOT", add=1))
        await started_bots(bots, 2)
        assert [b["name"] for b in bots] == ["Bot Agnes", "Bot Bertie"]
        assert bots[0]["mode"] == "competitive"
        # Places taken by starting bots count: one more person fits, no more.
        lobby = await ann.expect("LOBBY", starting=2)
        assert lobby["count"] == "1"
        # Nobody else adds bots, and the game waits for the starting ones.
        ben = await Client.connect(port, "Ben")
        ben.send(encode("JOIN", room="solo", password=""))
        await ben.expect("JOINED")
        ben.send(encode("BOT", add=1))
        assert (await ben.expect("ERROR"))["code"] == "not_owner"
        ben.send(encode("LEAVE"))
        ann.send(encode("START"))
        assert "Bot Agnes" in (await ann.expect("ERROR", code="not_ready"))["text"]
        # A wrong token is refused; the right one joins, ready at once.
        wrong = await connect_bot(port, dict(bots[0], token="nope"))
        assert (await wrong.expect("ERROR"))["code"] == "not_bot"
        agnes = await connect_bot(port, bots[0])
        await agnes.expect("WELCOME")
        assert (await agnes.expect("JOINED"))["peer"] == "2"
        bertie = await connect_bot(port, bots[1])
        await bertie.expect("JOINED")
        player = await ann.expect("PLAYER", name="Bot Bertie")
        assert player["bot"] == "1" and player["ready"] == "1"
        # The owner takes one away again.
        ann.send(encode("BOT", remove=player["peer"]))
        with pytest.raises(ConnectionError):
            await bertie.expect("NEVER")
        await ann.expect("CHAT", text="Bot Bertie left")
        # Start: the bot plays like anybody else.
        ann.send(encode("START"))
        st = await ann.expect("START")
        assert st["names"] == "Ann,Bot Agnes" and (await agnes.expect("START"))["peer"] == "2"
        agnes.send("C kind=build peer=2 seq=1 step=5")
        assert await ann.expect("C") == "C kind=build peer=2 seq=1 step=5"
        # The last person leaves: the bots go too and the room closes.
        await ann.close()
        with pytest.raises(ConnectionError):
            await agnes.expect("NEVER")
        for _ in range(100):
            if "solo" not in server.rooms:
                break
            await asyncio.sleep(0.01)
        assert "solo" not in server.rooms
    run_with_bots(body)


def test_bots_keep_to_the_room_size_and_take_free_saved_hospitals():
    async def body(server, port, bots):
        tom = await Client.connect(port, "Tom")
        tom.send(encode("CREATE", room="again", password="", max=2, mode="coop", level=3,
                        step=300, date="1-02-10T05", seats="SARA,TOM", **{"continue": 1}))
        await tom.expect("JOINED")
        tom.send(encode("BOT", add=1))
        tom.send(encode("BOT", add=1))
        assert (await tom.expect("ERROR"))["code"] == "room_full"
        # And the server runs only so many bots in all.
        server.max_bots = 1
        ann = await Client.connect(port, "Ann")
        ann.send(encode("CREATE", room="other", password="", max=2, mode="coop", level=1))
        await ann.expect("JOINED")
        ann.send(encode("BOT", add=1))
        assert (await ann.expect("ERROR"))["code"] == "too_many_bots"
        await started_bots(bots, 1)
        # The bot plays the saved hospital nobody took.
        assert bots[0]["name"] == "SARA"
        sara = await connect_bot(port, bots[0])
        await sara.expect("JOINED")
        tom.send(encode("START"))
        assert (await tom.expect("START"))["seats"] == "1:2,2:1"
    run_with_bots(body)


def test_bot_of_another_build_or_on_a_plain_server(run):
    async def plain(server, port):
        ann = await Client.connect(port, "Ann")
        ann.send(encode("CREATE", room="r", password="", max=2, mode="coop", level=1))
        assert "bots" not in await ann.expect("JOINED")
        ann.send(encode("BOT", add=1))
        assert (await ann.expect("ERROR"))["code"] == "no_bots"
    run(plain)

    async def other(server, port, bots):
        ann = await Client.connect(port, "Ann")
        ann.send(encode("CREATE", room="r", password="", max=2, mode="coop", level=1))
        await ann.expect("JOINED")
        ann.send(encode("BOT", add=1))
        await started_bots(bots, 1)
        bot = await connect_bot(port, bots[0], build="b2")
        assert (await bot.expect("ERROR"))["code"] == "build_mismatch"
        assert "another build" in (await ann.expect("CHAT", name="server"))["text"]
        assert not server.rooms["r"].bots_pending
    run_with_bots(other)


def test_other_builds_are_turned_away_with_the_release():
    check = BuildCheck(checksum="210d8203", release="mp-test-6d85201a",
                       url="https://github.com/openth-org/openth/releases/tag/mp-test-6d85201a")

    async def main():
        server = srv.Server(build_check=check)
        port = await server.start("127.0.0.1", 0)
        try:
            r, w = await asyncio.open_connection("127.0.0.1", port)
            w.write(encode("HELLO", proto=1, name="Leo",
                           build="v0.70.1-dev269-sv269-lua5.5-mp1-english-0e1f2a3b").encode() + b"\n")
            fields = decode((await r.readline()).decode())[1]
            assert fields["code"] == "build_mismatch" and fields["need"] == "210d8203"
            assert fields["release"] == "mp-test-6d85201a" and fields["url"] == check.url
            assert "mp-test-6d85201a" in fields["text"] and len(fields["text"]) <= 52
            assert await r.readline() == b""  # and the server hangs up
            assert not server.players
            # The same release in another language may play.
            c = await Client.connect(port, "Lea", build="v0.70.1-dev269-sv269-lua5.5-mp1-german-210d8203")
            await c.close()
            # Referees and bots are checked against their room, as before.
            r, w = await asyncio.open_connection("127.0.0.1", port)
            w.write(encode("HELLO", proto=1, name="x", build="b-0e1f2a3b", role="referee", room="r",
                           token="t").encode() + b"\n")
            assert decode((await r.readline()).decode())[1]["code"] == "not_referee"
            w.close()
        finally:
            await server.close()
    asyncio.run(main())


def test_build_check_settings(tmp_path):
    (tmp_path / "CorsixTH" / "Lua" / "dialogs").mkdir(parents=True)
    (tmp_path / "CorsixTH" / "Lua" / "app.lua").write_bytes(b"return 1\r\n")
    (tmp_path / "CorsixTH" / "Lua" / "dialogs" / "a.lua").write_bytes(b"return 2\n")
    (tmp_path / "CorsixTH" / "Lua" / "notes.txt").write_bytes(b"not code")
    referee = srv.RefereeConfig(binary="corsix-th", source=str(tmp_path), data="")
    # As MultiplayerLobby.buildId: paths sorted, CR removed, joined with NUL.
    expected = "%08x" % zlib.crc32(b"app.lua\0return 1\n\0dialogs/a.lua\0return 2\n")
    assert builds.lua_checksum(tmp_path / "CorsixTH" / "Lua") == expected

    check = BuildCheck.from_env({"CORSIXTH_MP_RELEASE": "mp-test-6d85201a"}, referee)
    assert check.checksum == expected and check.release == "mp-test-6d85201a"
    assert check.url == "https://github.com/openth-org/openth/releases/tag/mp-test-6d85201a"
    assert check.accepts(f"v0.70.1-sv269-lua5.5-mp1-english-{expected}")
    assert not check.accepts("v0.70.1-sv269-lua5.5-mp1-english-00000000")
    assert not check.accepts(expected + "x")
    assert BuildCheck.from_env({}, None) is None  # no referee, nothing to compare with
    assert BuildCheck.from_env({"CORSIXTH_MP_BUILD": "any"}, referee) is None
    forced = BuildCheck.from_env({"CORSIXTH_MP_BUILD": "210D8203"}, None)
    assert forced.checksum == "210d8203" and forced.url == ""
    assert "210d8203" in forced.refusal()["text"] and "url" not in forced.refusal()
    with pytest.raises(ValueError):
        BuildCheck.from_env({"CORSIXTH_MP_BUILD": "latest"}, referee)


def test_theme_hospital_data_check(tmp_path):
    levels = tmp_path / "Levels"
    levels.mkdir()
    (levels / "NET00.SAM").write_bytes(b"net\r\n")
    (levels / "level.l20").write_bytes(b"map")
    (levels / "NET2.DAT").write_bytes(b"names, not counted")
    # As MultiplayerLobby.dataId: upper-case names in order, raw content, NUL between.
    expected = "%08x" % zlib.crc32(b"LEVEL.L20\0map\0NET00.SAM\0net\r\n")
    assert builds.data_id(tmp_path) == expected
    assert builds.data_id(tmp_path / "missing") == ""
    referee = srv.RefereeConfig(binary="corsix-th", source="", data=str(tmp_path))
    check = builds.DataCheck.from_env({}, referee)
    assert check.data == expected
    assert check.accepts(expected) and check.accepts(expected.upper())
    assert check.accepts("")  # an older game sends none
    assert not check.accepts("00000000")
    assert builds.DataCheck.from_env({"CORSIXTH_MP_DATA": "any"}, referee) is None
    assert builds.DataCheck.from_env({}, None) is None

    async def main():
        server = srv.Server(data_check=check)
        port = await server.start("127.0.0.1", 0)
        try:
            r, w = await asyncio.open_connection("127.0.0.1", port)
            w.write(encode("HELLO", proto=1, name="Argus", build="b1", data="0e1f2a3b").encode() + b"\n")
            fields = decode((await r.readline()).decode())[1]
            assert fields["code"] == "data_mismatch" and fields["need"] == expected
            assert len(fields["text"]) <= 52
            assert await r.readline() == b""
            r, w = await asyncio.open_connection("127.0.0.1", port)
            w.write(encode("HELLO", proto=1, name="Jan", build="b1", data=expected).encode() + b"\n")
            assert decode((await r.readline()).decode())[0] == "WELCOME"
            w.close()
            c = await Client.connect(port, "Old game")  # no data field
            await c.close()
        finally:
            await server.close()
    asyncio.run(main())


def test_team_hospitals_room_and_bots():
    async def body(server, port, bots):
        ann = await Client.connect(port, "Ann")
        ann.send(encode("CREATE", room="pair", password="", max=3, mode="teamshared", level=2))
        assert (await ann.expect("JOINED"))["mode"] == "teamshared"
        assert (await ann.expect("PLAYER"))["team"] == "1"
        # (The preset "teamshared":) a bot joins the smaller team, the next
        # person the other one, each with a colour of their own.
        ann.send(encode("BOT", add=1))
        await started_bots(bots, 1)
        assert bots[0]["mode"] == "teamshared"
        agnes = await connect_bot(port, bots[0])
        await agnes.expect("JOINED")
        await ann.expect("PLAYER", name="Bot Agnes", colour="2", team="2")
        ben = await Client.connect(port, "Ben")
        ben.send(encode("JOIN", room="pair", password=""))
        await ben.expect("JOINED")
        await ann.expect("PLAYER", name="Ben", colour="3", team="1")
        ben.send(encode("READY", ready=1))
        # A bot may share its hospital with a person.
        ben.send(encode("SEAT", colour=2))
        await ann.expect("PLAYER", name="Ben", colour="2", team="2")
        # The owner moves the bot (not Ben): to team 1, which takes it out of
        # Ben's hospital to a colour of its own, and back again.
        ann.send(encode("SEAT", peer=2, team=1))
        await ann.expect("PLAYER", name="Bot Agnes", colour="3", team="1")
        ann.send(encode("SEAT", peer=3, team=1))
        assert (await ann.expect("ERROR"))["code"] == "not_owner"
        ann.send(encode("SEAT", peer=2, colour=2))
        await ann.expect("PLAYER", name="Bot Agnes", colour="2", team="2")
        ann.send(encode("START"))
        st = await ann.expect("START")
        assert st["mode"] == "teamshared" and st["teams"] == "1:1,2:2,3:2" and st["colours"] == "1:1,2:2,3:2"
    run_with_bots(body)


def test_swap_places_with_a_bot():
    async def body(server, port, bots):
        # Alone with bots Jan was always hospital 1 (TRIAGE's front): the
        # hospitals go in colour order, and a bot's colour shared its
        # hospital. SEAT swap=<bot> trades places (Jan, 2026-12-19).
        jan = await Client.connect(port, "Jan")
        jan.send(encode("CREATE", room="swap", password="", max=4, mode="coop", level=12))
        await jan.expect("JOINED")
        await jan.expect("PLAYER", name="Jan", colour="1", team="1")
        for _ in range(2):
            jan.send(encode("BOT", add=1))
        await started_bots(bots, 2)
        agnes = await connect_bot(port, bots[0])
        await agnes.expect("JOINED")
        await jan.expect("PLAYER", peer=2, colour="2", team="1")
        bertie = await connect_bot(port, bots[1])
        await bertie.expect("JOINED")
        await jan.expect("PLAYER", peer=3, colour="3", team="1")
        jan.send(encode("SEAT", swap=3))
        await jan.expect("PLAYER", name="Jan", colour="3", team="1")
        await jan.expect("PLAYER", peer=3, colour="1", team="1")
        # Never by a bot, nor with a person, nor a place a person shares.
        ben = await Client.connect(port, "Ben")
        ben.send(encode("JOIN", room="swap", password=""))
        await ben.expect("JOINED")
        await jan.expect("PLAYER", name="Ben", colour="4", team="1")
        agnes.send(encode("SEAT", swap=4))
        assert (await agnes.expect("ERROR"))["code"] == "not_person"
        ben.send(encode("SEAT", swap=1))
        assert (await ben.expect("ERROR"))["code"] == "not_bot"
        ben.send(encode("SEAT", colour=2))
        await jan.expect("PLAYER", name="Ben", colour="2", team="1")
        jan.send(encode("SEAT", swap=2))
        assert (await jan.expect("ERROR"))["code"] == "seat_taken"
        ben.send(encode("READY", ready=1))
        jan.send(encode("START"))
        st = await jan.expect("START")
        assert st["colours"] == "1:3,2:2,3:1,4:2" and st["mode"] == "coop"
    run_with_bots(body)


def test_team_hospitals_continued_seats():
    async def body(server, port, bots):
        # A saved game of team hospitals names each hospital after its
        # players: the room has a place per name and everybody sits in their
        # team's hospital.
        ann = await Client.connect(port, "Ann")
        ann.send(encode("CREATE", room="again", password="", max=2, mode="teamshared", level=2,
                        step=300, date="1-02-10T05", seats="ANN + BEN,CAT", seat_colours="3,1",
                        seat_teams="1,2", **{"continue": 1}))
        joined = await ann.expect("JOINED")
        assert joined["max"] == "3" and "free" not in joined
        cat = await Client.connect(port, "Cat")
        cat.send(encode("JOIN", room="again", password=""))
        await cat.expect("JOINED")
        # Everybody shows their saved hospital's colour and team, fixed.
        await cat.expect("PLAYER", name="Cat", colour="1", team="2")
        cat.send(encode("SEAT", colour=3))
        assert (await cat.expect("ERROR"))["code"] == "locked"
        ben = await Client.connect(port, "Ben")
        ben.send(encode("JOIN", room="again", password=""))
        await ben.expect("JOINED")
        dan = await Client.connect(port, "Dan")
        dan.send(encode("JOIN", room="again", password=""))
        assert (await dan.expect("ERROR"))["code"] == "room_full"
        for c in (cat, ben):
            c.send(encode("READY", ready=1))
        ann.send(encode("START"))
        st = await ann.expect("START")
        assert st["mode"] == "teamshared" and st["seats"] == "1:1,2:2,3:1"
    run_with_bots(body)


def test_a_person_picks_a_saved_hospital(run):
    async def body(server, port):
        # Zed continues a race saved by Ann and Cat (Argus, 2026-12-05: a
        # save loaded under another name put him in a hospital he could not
        # change): he gets the first, sees both, and picks Cat's.
        zed = await Client.connect(port, "Zed")
        zed.send(encode("CREATE", room="again", password="", max=2, mode="competitive", level=2,
                        step=300, date="1-02-10T05", seats="ANN,CAT", seat_colours="3,5",
                        seat_teams="1,2", **{"continue": 1}))
        await zed.expect("JOINED")
        lobby = await zed.expect("LOBBY")
        assert (lobby["hn"], lobby["h1"], lobby["hc1"], lobby["h2"], lobby["hc2"]) == ("2", "ANN", "3", "CAT", "5")
        assert (await zed.expect("PLAYER", name="Zed"))["seat"] == "1"
        zed.send(encode("SEAT", hospital=2))
        me = await zed.expect("PLAYER", name="Zed", seat="2")
        assert (me["colour"], me["team"]) == ("5", "2")
        # Cat comes back: her hospital is Zed's now, so she gets the other.
        cat = await Client.connect(port, "Cat")
        cat.send(encode("JOIN", room="again", password=""))
        await cat.expect("JOINED")
        await cat.expect("PLAYER", name="Cat", seat="1")
        cat.send(encode("SEAT", hospital=2))
        assert (await cat.expect("ERROR"))["code"] == "taken"
        cat.send(encode("SEAT", hospital=3))
        assert (await cat.expect("ERROR"))["code"] == "bad_seat"
        # Colours and teams stay those of the saved hospitals.
        cat.send(encode("SEAT", colour=2))
        assert (await cat.expect("ERROR"))["code"] == "locked"
        cat.send(encode("READY", ready=1))
        zed.send(encode("START"))
        st = await zed.expect("START")
        assert st["seats"] == "1:2,2:1"
    run(body)


def test_team_seats_without_a_saved_name():
    # Somebody whose name is not saved joins the hospital with fewer players.
    room = srv.Room(name="r", salt=b"", password_hash=None, build="b", max_players=4,
                    mode="teamshared", level=1, difficulty="full", speed_control="any",
                    owner=None, seat_names=["ANN + BEN", "CAT"])
    for peer, name in ((1, "Ann"), (2, "Zed"), (3, "Ben")):
        room.players[peer] = srv.Player(pid=peer, writer=None, name=name)
    assert srv.Server._seats(room) == {1: 1, 2: 2, 3: 1}


def test_team_hospitals_continued_with_a_bot():
    async def body(server, port, bots):
        # A bot takes a saved player's place (their name) and sits in that
        # player's team hospital, next to the team mate who came back.
        ann = await Client.connect(port, "Ann")
        ann.send(encode("CREATE", room="again", password="", max=2, mode="teamshared", level=2,
                        step=300, date="1-02-10T05", seats="ANN + BEN,CAT", **{"continue": 1}))
        await ann.expect("JOINED")
        ann.send(encode("BOT", add=1))
        await started_bots(bots, 1)
        assert bots[0]["name"] == "BEN"
        bot = await connect_bot(port, bots[0])
        await bot.expect("JOINED")
        cat = await Client.connect(port, "Cat")
        cat.send(encode("JOIN", room="again", password=""))
        await cat.expect("JOINED")
        cat.send(encode("READY", ready=1))
        await ann.expect("PLAYER", name="Cat", ready="1")
        ann.send(encode("START"))
        st = await ann.expect("START")
        assert st["seats"] == "1:1,2:1,3:2"
    run_with_bots(body)


async def race_with_bots(server, port, bots, referees, n_bots=2):
    """Ann starts a race with bots (all joined) and the referee connects."""
    ann = await Client.connect(port, "Ann")
    ann.send(encode("CREATE", room="race", password="", max=n_bots + 1, mode="competitive", level=1))
    await ann.expect("JOINED")
    for _ in range(n_bots):
        ann.send(encode("BOT", add=1))
    await started_bots(bots, n_bots)
    conns = []
    for bot in bots[:n_bots]:
        c = await connect_bot(port, bot)
        await c.expect("JOINED")
        conns.append(c)
    ann.send(encode("START"))
    st = await ann.expect("START")
    assert st["bots"] == ",".join(str(p) for p in range(2, n_bots + 2))
    for c in conns:
        await c.expect("START")
    for _ in range(100):
        if referees:
            break
        await asyncio.sleep(0.01)
    ref = await connect_referee(port, "race", referees[0])
    await ref.expect("START")
    return ann, conns, ref


async def load_for(clients, ref, step, **fields):
    """The referee sends its game (one part); everybody gets the LOAD."""
    assert (await ref.expect("SAVE"))["step"] == str(step)
    ref.send(encode("SAVEDATA", d="eA=="))
    ref.send(encode("SAVED", step=step, parts=1))
    loads = []
    for c in list(clients) + [ref]:
        load = await c.expect("LOAD")
        await c.expect("RESUME")
        loads.append(load)
    for load in loads:
        for k, v in fields.items():
            assert load[k] == v, (k, load)
    return loads


def test_join_a_running_game_in_a_bots_place():
    async def body(server, port, bots, referees):
        ann, (agnes, bertie), ref = await race_with_bots(server, port, bots, referees)
        # The room list shows the places a newcomer may take.
        carl = await Client.connect(port, "Carl")
        carl.send(encode("LIST"))
        room = await carl.expect("ROOM")
        assert room["state"] == "running" and room["places"] == "2"
        # Joining: the list of places, then the one chosen.
        carl.send(encode("JOIN", room="race", password=""))
        seats = await carl.expect("SEATS")
        assert [seats[f"state{i}"] for i in (1, 2, 3)] == ["on", "bot", "bot"]
        assert seats["name2"] == "Bot Agnes"
        carl.send(encode("JOIN", room="race", password="", seat=2))
        assert (await carl.expect("JOINED"))["peer"] == "2"
        st = await carl.expect("START")
        # (Bot Agnes's hospital is a person's now: no hidden bonus.)
        assert st["resume"] == "1" and st["peer"] == "2" and st["bots"] == "3"
        with pytest.raises(ConnectionError):
            await agnes.expect("NEVER")
        left = await ann.expect("LEFT")
        assert left["peer"] == "2" and left["replaced"] == "1"
        await ann.expect("CHAT", text="Carl takes over Bot Agnes's place")
        # (Said aloud in the others' games, and by the adviser: Jan.)
        arrived = await ann.expect("ARRIVED")
        assert arrived["name"] == "Carl" and "back" not in arrived
        await ann.expect("HOLD")
        ann.send(encode("HELD", step=9))
        await bertie.expect("HOLD")
        bertie.send(encode("HELD", step=9))
        await load_for([ann, carl, bertie], ref, 9, peers="1,2,3", bots="3", standins="")
        assert server.rooms["race"].bot_seats == {3}
    run_with_bots(body, with_referees=True)


def test_a_bot_plays_for_a_player_who_left_until_they_come_back(monkeypatch):
    monkeypatch.setattr(srv, "STAND_IN_DELAY", 0.05)
    # (Carl played the place long enough to keep it: BOT_RETURN_WITHIN.)
    monkeypatch.setattr(srv, "BOT_RETURN_WITHIN", 0.0)

    async def body(server, port, bots, referees):
        ann, (agnes, _), ref = await race_with_bots(server, port, bots, referees, n_bots=2)
        carl = await Client.connect(port, "Carl")
        carl.send(encode("JOIN", room="race", password="", seat=3))
        await carl.expect("START")
        await ann.expect("HOLD")
        ann.send(encode("HELD", step=4))
        await agnes.expect("HOLD")
        agnes.send(encode("HELD", step=4))
        await load_for([ann, agnes, carl], ref, 4, bots="2")
        # Carl's connection drops: a bot plays his place under his name.
        await carl.close()
        await ann.expect("LEFT", peer=3)
        await started_bots(bots, 3)
        assert bots[2]["name"] == "Carl" and bots[2]["stand_in"] is True
        standin = await connect_bot(port, bots[2])
        joined = await standin.expect("JOINED")
        assert joined["peer"] == "3" and joined["standin"] == "1"
        await standin.expect("START")
        await ann.expect("HOLD")
        ann.send(encode("HELD", step=20))
        await agnes.expect("HOLD")
        agnes.send(encode("HELD", step=20))
        await load_for([ann, agnes, standin], ref, 20, standins="3", bots="2")
        players = await ann.expect("PLAYERS", standin3=1)
        assert players["name3"] == "Carl" and players["bot3"] == "1"
        # Carl is back: his place at once (no list), the bot goes.
        back = await Client.connect(port, "carl")
        back.send(encode("JOIN", room="race", password=""))
        assert (await back.expect("JOINED"))["peer"] == "3"
        with pytest.raises(ConnectionError):
            await standin.expect("NEVER")
        await ann.expect("CHAT", text="carl is back")
        assert (await ann.expect("ARRIVED"))["back"] == "1"
        await ann.expect("HOLD")
        ann.send(encode("HELD", step=30))
        await agnes.expect("HOLD")
        agnes.send(encode("HELD", step=30))
        await load_for([ann, agnes, back], ref, 30, standins="")
    run_with_bots(body, with_referees=True)


def test_a_newcomer_who_soon_leaves_gives_the_place_back_to_its_bot(monkeypatch):
    """eu2, 2026-12-19: a newcomer took a bot's place for half a minute; the
    bot that came back played under the newcomer's name."""
    monkeypatch.setattr(srv, "STAND_IN_DELAY", 0.05)

    async def body(server, port, bots, referees):
        ann, (agnes, _), ref = await race_with_bots(server, port, bots, referees, n_bots=2)
        carl = await Client.connect(port, "Carl")
        carl.send(encode("JOIN", room="race", password="", seat=3))
        await carl.expect("START")
        await ann.expect("HOLD")
        ann.send(encode("HELD", step=4))
        await agnes.expect("HOLD")
        agnes.send(encode("HELD", step=4))
        await load_for([ann, agnes, carl], ref, 4, bots="2")
        await carl.close()
        await ann.expect("LEFT", peer=3)
        await started_bots(bots, 3)
        assert bots[2]["name"] == "Bot Bertie" and bots[2]["stand_in"] is False
        bertie = await connect_bot(port, bots[2])
        joined = await bertie.expect("JOINED")
        assert joined["peer"] == "3" and "standin" not in joined
        await bertie.expect("START")
        await ann.expect("HOLD")
        ann.send(encode("HELD", step=20))
        await agnes.expect("HOLD")
        agnes.send(encode("HELD", step=20))
        # (A bot's hospital again: the hidden bonus, no stand-in.)
        await load_for([ann, agnes, bertie], ref, 20, standins="", bots="2,3")
        assert server.rooms["race"].bot_seats == {2, 3}
    run_with_bots(body, with_referees=True)


def test_an_assistants_place_is_nobody_elses(monkeypatch):
    """eu2, 2026-12-19: a stranger took the place of Jan's assistant, in
    Jan's hospital."""
    async def body(server, port, bots, referees):
        ann = await Client.connect(port, "Ann")
        ann.send(encode("CREATE", room="duo", password="", max=2, mode="coop", level=2, hospitals=2))
        await ann.expect("JOINED")
        ann.send(encode("BOT", assist=1))
        await started_bots(bots, 1)
        helper = await connect_bot(port, bots[0])
        assert (await helper.expect("JOINED"))["peer"] == "2"
        ann.send(encode("START"))
        assert (await ann.expect("START"))["assists"] == "2"
        for _ in range(100):
            if referees:
                break
            await asyncio.sleep(0.01)
        ref = await connect_referee(port, "duo", referees[0])
        await ref.expect("START")
        carl = await Client.connect(port, "Carl")
        carl.send(encode("LIST"))
        assert (await carl.expect("ROOM"))["places"] == "0"
        carl.send(encode("JOIN", room="duo", password="", seat=2))
        assert (await carl.expect("ERROR"))["code"] == "no_seat"
        carl.send(encode("JOIN", room="duo", password=""))
        assert (await carl.expect("ERROR"))["code"] == "room_full"
        assert server.rooms["duo"].players[2] is not None and len(bots) == 1
    run_with_bots(body, with_referees=True)


def test_an_empty_game_waits_and_the_bots_come_back(monkeypatch):
    monkeypatch.setattr(srv, "STAND_IN_DELAY", 30.0)

    async def body(server, port, bots, referees):
        ann, (agnes, bertie), ref = await race_with_bots(server, port, bots, referees)
        # The last person's connection drops (no QUIT): the bots stop, the
        # referee holds the game (DROP_WAIT).
        await ann.close()
        for c in (agnes, bertie):
            with pytest.raises(ConnectionError):
                await c.expect("NEVER")
        assert (await ref.expect("HOLD"))["why"] == "empty"
        for _ in range(100):
            if not server.rooms["race"].players:
                break
            await asyncio.sleep(0.01)
        assert "race" in server.rooms and not server.rooms["race"].players
        # Somebody comes: a place, and the bots come back to the others.
        dan = await Client.connect(port, "Dan")
        dan.send(encode("JOIN", room="race", password=""))
        seats = await dan.expect("SEATS")
        assert [seats[f"state{i}"] for i in (1, 2, 3)] == ["left", "left", "left"]
        dan.send(encode("JOIN", room="race", password="", seat=1))
        joined = await dan.expect("JOINED")
        assert joined["peer"] == "1" and joined["owner"] == "1"
        await dan.expect("START")
        await started_bots(bots, 4)
        assert [(b["name"], b["stand_in"]) for b in bots[2:]] == [("Bot Agnes", False),
                                                                ("Bot Bertie", False)]
        agnes2 = await connect_bot(port, bots[2])
        await agnes2.expect("JOINED", peer=2)
        bertie2 = await connect_bot(port, bots[3])
        await bertie2.expect("JOINED", peer=3)
        # One load for all three, from where the referee holds the game.
        await load_for([dan, agnes2, bertie2], ref, 0, peers="1,2,3", bots="2,3")
    run_with_bots(body, with_referees=True)


def test_an_empty_game_closes_when_nobody_comes_back(monkeypatch):
    monkeypatch.setattr(srv, "DROP_WAIT", 0.2)

    async def body(server, port, bots, referees):
        ann, conns, ref = await race_with_bots(server, port, bots, referees, n_bots=1)
        await ann.close()
        assert (await ref.expect("HOLD"))["why"] == "empty"
        for _ in range(100):
            if "race" not in server.rooms:
                break
            await asyncio.sleep(0.02)
        assert "race" not in server.rooms
    run_with_bots(body, with_referees=True)


def test_bot_levels_easy_and_hard():
    async def body(server, port, bots, referees):
        ann = await Client.connect(port, "Ann")
        ann.send(encode("CREATE", room="lv", password="", max=3, mode="competitive", level=1))
        await ann.expect("JOINED")
        # A bot is a normal one unless the owner says otherwise.
        ann.send(encode("BOT", add=1, level="hard"))
        ann.send(encode("BOT", add=1))
        await started_bots(bots, 2)
        assert [b["level"] for b in bots] == ["hard", "normal"]
        agnes, bertie = await connect_bot(port, bots[0]), await connect_bot(port, bots[1])
        assert (await agnes.expect("JOINED"))["peer"] == "2"
        assert (await bertie.expect("JOINED"))["peer"] == "3"
        # The owner makes Bot Bertie an easy one; the room shows the levels.
        ann.send(encode("BOT", peer=3, level="easy"))
        await ann.expect("PLAYER", name="Bot Bertie", level="easy")
        # Nobody else changes a bot.
        ben = await Client.connect(port, "Ben")
        ben.send(encode("BOT", peer=3, level="hard"))
        assert (await ben.expect("ERROR"))["code"] == "not_owner"
        ann.send(encode("START"))
        st = await ann.expect("START")
        assert st["bots"] == "2,3" and st["hard"] == "2" and st["easy"] == "3"
        # An easy bot gets no advice (the server has none here anyway).
        await bertie.expect("START")
        bertie.send(encode("ASK", id="q1", kind="plan", text="x", menu="a"))
        assert (await bertie.expect("ANSWER"))["error"] == "off"
        # A person who takes the hard bot's place: no level any more.
        for _ in range(100):
            if referees:
                break
            await asyncio.sleep(0.01)
        ref = await connect_referee(port, "lv", referees[0])
        await ref.expect("START")
        # The lists of the running game say the bots' levels.
        players = await ann.expect("PLAYERS")
        assert (players["name2"], players.get("level2")) == ("Bot Agnes", "hard")
        assert (players["name3"], players.get("level3")) == ("Bot Bertie", "easy")
        dan = await Client.connect(port, "Dan")
        dan.send(encode("JOIN", room="lv", password=""))
        seats = await dan.expect("SEATS")
        assert [(seats[f"state{i}"], seats.get(f"level{i}")) for i in (1, 2, 3)] ==             [("on", None), ("bot", "hard"), ("bot", "easy")]
        await dan.close()
        carl = await Client.connect(port, "Carl")
        carl.send(encode("JOIN", room="lv", password="", seat=2))
        st = await carl.expect("START")
        assert st["bots"] == "3" and "hard" not in st and st["easy"] == "3"
        await ann.expect("HOLD")
        ann.send(encode("HELD", step=5))
        await bertie.expect("HOLD")
        bertie.send(encode("HELD", step=5))
        await load_for([ann, carl, bertie], ref, 5, bots="3", hard="", easy="3")
    run_with_bots(body, with_referees=True)


def test_an_empty_game_closes_at_once_by_default():
    async def body(server, port, bots, referees):
        ann, conns, ref = await race_with_bots(server, port, bots, referees, n_bots=1)
        # The last person leaves the game (QUIT, as the game says goodbye).
        ann.send(encode("QUIT"))
        await ann.close()
        for _ in range(100):
            if "race" not in server.rooms:
                break
            await asyncio.sleep(0.02)
        assert "race" not in server.rooms
    run_with_bots(body, with_referees=True)


def test_a_silent_connection_is_closed(run, monkeypatch):
    # (Jan, 2026-11-12: a connection through a proxy died without closing.)
    monkeypatch.setattr(srv, "SILENT_DROP", 0.5)
    monkeypatch.setattr(srv, "PING_INTERVAL_LOBBY", 0.1)

    async def body(server, port):
        a, b = await two_players_in_room(port)
        # Alice answers no PING any more (her game is gone, the connection
        # not): she leaves, Bob owns the room.
        await b.expect("CHAT", text="Alice left")
        await b.expect("OWNER")
        assert [p.name for p in server.rooms["r1"].players.values()] == ["Bob"]
        while await asyncio.wait_for(a.reader.readline(), 3):
            pass  # (the PINGs she never read, then the end)
    run(body)


def test_a_player_in_another_app_is_waited_for(run, monkeypatch):
    # (Jan, 2026-12-22: Android paused his game while he attached a
    # screenshot; the server closed his connection after 20 s of silence.)
    monkeypatch.setattr(srv, "SILENT_DROP", 0.5)
    monkeypatch.setattr(srv, "AWAY_DROP", 60.0)
    monkeypatch.setattr(srv, "PING_INTERVAL_LOBBY", 0.1)

    async def body(server, port):
        a, b = await two_players_in_room(port)
        a.send(encode("AWAY", on=1))
        # Three times SILENT_DROP with no PONG from Alice (Bob answers his).
        deadline = time.monotonic() + 1.5
        while time.monotonic() < deadline:
            try:
                await b.line(timeout=0.2)
            except asyncio.TimeoutError:
                pass
        assert sorted(p.name for p in server.rooms["r1"].players.values()) == ["Alice", "Bob"]
        # Back: the usual limit again.
        a.send(encode("AWAY", on=0))
        await b.expect("CHAT", text="Alice left")
    run(body)


def test_welcome_says_the_server_takes_away(run):
    async def body(server, port):
        r, w = await asyncio.open_connection("127.0.0.1", port)
        w.write(encode("HELLO", proto=1, name="Ann", build="b1").encode() + b"\n")
        line = (await asyncio.wait_for(r.readline(), 3)).decode().strip()
        verb, f = decode(line)
        assert verb == "WELCOME" and f.get("away") == "1"
        w.close()
    run(body)


def test_a_returning_name_takes_its_silent_place_in_the_room(run, monkeypatch):
    monkeypatch.setattr(srv, "RECLAIM_SILENT", 0.2)
    monkeypatch.setattr(srv, "SILENT_DROP", 60.0)

    async def body(server, port):
        a = await Client.connect(port, "Alice")
        b = await Client.connect(port, "Bob")
        a.send(encode("CREATE", room="r1", password="", max=3, mode="competitive", level=1))
        await a.expect("JOINED")
        b.send(encode("JOIN", room="r1", password=""))
        await b.expect("JOINED")
        colour = server.rooms["r1"].players[1].colour
        # Alice's connection goes silent; she connects again and joins:
        # her own place, colour and the room at once.
        await asyncio.sleep(0.4)
        a2 = await Client.connect(port, "alice")
        a2.send(encode("JOIN", room="r1", password=""))
        joined = await a2.expect("JOINED")
        assert joined["peer"] == "1" and joined["owner"] == "1"
        await b.expect("CHAT", text="alice is back")
        room = server.rooms["r1"]
        assert room.owner.name == "alice" and room.players[1].colour == colour
        assert sorted(room.players) == [1, 2]
        while await asyncio.wait_for(a.reader.readline(), 3):
            pass
        # A name whose connection is alive is somebody else: a new place.
        # (Bob answers the PINGs, once a second: alive within 5 s.)
        monkeypatch.setattr(srv, "RECLAIM_SILENT", 5.0)
        b2 = await Client.connect(port, "Bob")
        b2.send(encode("JOIN", room="r1", password=""))
        assert (await b2.expect("JOINED"))["peer"] == "3"
    run(body)


def test_a_returning_name_takes_its_silent_place_in_a_running_game(monkeypatch):
    monkeypatch.setattr(srv, "RECLAIM_SILENT", 0.2)
    monkeypatch.setattr(srv, "SILENT_DROP", 60.0)

    async def body(server, port, bots, referees):
        ann, (agnes, bertie), ref = await race_with_bots(server, port, bots, referees)
        # Ann's connection goes silent (the server still counts her in); she
        # connects again: her place at once, as a bot's is taken; the bots
        # play on.
        await asyncio.sleep(0.4)
        ann2 = await Client.connect(port, "Ann")
        ann2.send(encode("JOIN", room="race", password=""))
        joined = await ann2.expect("JOINED")
        assert joined["peer"] == "1" and joined["owner"] == "1"
        await ann2.expect("START")
        await agnes.expect("CHAT", text="Ann is back")
        await agnes.expect("HOLD")
        agnes.send(encode("HELD", step=9))
        await bertie.expect("HOLD")
        bertie.send(encode("HELD", step=9))
        await load_for([ann2, agnes, bertie], ref, 9, peers="1,2,3", bots="2,3")
        assert len(bots) == 2 and server.rooms["race"].owner is server.rooms["race"].players[1]
        while await asyncio.wait_for(ann.reader.readline(), 3):
            pass
    run_with_bots(body, with_referees=True)


def test_assistants_help_in_a_hospital_and_take_no_place(monkeypatch):
    """Argus, 2026-11-15: a bot that helps a person in their own hospital
    should not take one of the map's places."""
    async def body(server, port, bots):
        ann = await Client.connect(port, "Ann")
        ann.send(encode("CREATE", room="help", password="", max=2, mode="coop", level=2, hospitals=2))
        await ann.expect("JOINED")
        ben = await Client.connect(port, "Ben")
        ben.send(encode("JOIN", room="help", password=""))
        await ben.expect("JOINED")
        # Both places taken; Ann's assistant still comes, to her hospital.
        ann.send(encode("BOT", assist=1))
        await started_bots(bots, 1)
        lobby = await ann.expect("LOBBY", assistants=1)
        assert lobby["open"] == "0" and lobby["starting"] == "1" and lobby["assisted"] == "1"
        agnes = await connect_bot(port, bots[0])
        assert (await agnes.expect("JOINED"))["peer"] == "3"
        me = await ann.expect("PLAYER", name="Ann")
        helper = await ann.expect("PLAYER", name="Bot Agnes")
        assert (helper["assists"], helper["colour"], helper["team"]) == ("1", me["colour"], me["team"])
        # Ben (not the owner) adds his own, not one for Ann, and one only.
        ben.send(encode("BOT", assist=1))
        assert (await ben.expect("ERROR"))["code"] == "not_owner"
        ben.send(encode("BOT", assist=2))
        ben.send(encode("BOT", assist=2))
        assert (await ben.expect("ERROR"))["code"] == "has_assistant"
        await started_bots(bots, 2)
        bertie = await connect_bot(port, bots[1])
        await bertie.expect("JOINED")
        # A person still finds the room full.
        carl = await Client.connect(port, "Carl")
        carl.send(encode("JOIN", room="help", password=""))
        assert (await carl.expect("ERROR"))["code"] == "room_full"
        # The assistant follows its person to another hospital; nobody moves
        # it by itself.
        ann.send(encode("SEAT", colour=5))
        await ben.expect("PLAYER", name="Bot Agnes", colour="5")
        ann.send(encode("SEAT", peer=3, colour=1))
        assert (await ann.expect("ERROR"))["code"] == "assistant"
        # Ben sends his away, adds it again, and it leaves with him.
        ben.send(encode("BOT", remove=4))
        with pytest.raises(ConnectionError):
            await bertie.expect("NEVER")
        await ann.expect("CHAT", text="Bot Bertie left")
        ben.send(encode("BOT", assist=2))
        await started_bots(bots, 3)
        bertie = await connect_bot(port, bots[2])
        await bertie.expect("JOINED")
        await ann.expect("PLAYER", name="Bot Bertie", assists="2")
        await ben.close()
        with pytest.raises(ConnectionError):
            await bertie.expect("NEVER")
        # The game: Ann and her assistant in one hospital.
        ann.send(encode("START"))
        st = await ann.expect("START")
        assert st["colours"] == "1:5,3:5" and st["bots"] == "3"
    run_with_bots(body)


def test_an_assistant_leaves_a_race_of_everyone_alone_as_it_is(monkeypatch):
    """2026-12-01: an assistant has its person's colour and team, and counted
    as a place of its own, so a race of everyone alone with an assistant
    became a race of teams (no trading with rivals in the game)."""
    async def body(server, port, bots):
        ann = await Client.connect(port, "Ann")
        ann.send(encode("CREATE", room="race", password="", max=2, mode="competitive", level=2, hospitals=2))
        await ann.expect("JOINED")
        ben = await Client.connect(port, "Ben")
        ben.send(encode("JOIN", room="race", password=""))
        await ben.expect("JOINED")
        await ann.expect("LOBBY", mode="competitive")
        ben.send(encode("READY", ready=1))
        ann.send(encode("BOT", assist=1))
        await started_bots(bots, 1)
        agnes = await connect_bot(port, bots[0])
        await agnes.expect("JOINED")
        await ann.expect("PLAYER", name="Bot Agnes", assists="1")
        await ann.expect("LOBBY", mode="competitive")
        assert server.rooms["race"].current_mode() == "competitive"
        ann.send(encode("START"))
        st = await ann.expect("START")
        assert st["mode"] == "competitive"
    run_with_bots(body)


def test_an_assistant_in_a_saved_game():
    """Argus, 2026-11-28: a saved game, loaded, could not have an assistant.
    It takes no place, and plays its person's saved hospital."""
    async def body(server, port, bots):
        tom = await Client.connect(port, "Tom")
        tom.send(encode("CREATE", room="again", password="", max=2, mode="coop", level=3,
                        step=300, date="1-02-10T05", seats="SARA,TOM", **{"continue": 1}))
        await tom.expect("JOINED")
        tom.send(encode("BOT", assist=1))
        await started_bots(bots, 1)
        # (Not named after a saved player: Sara is still to come.)
        assert bots[0]["name"] not in ("SARA", "TOM")
        helper = await connect_bot(port, bots[0])
        assert (await helper.expect("JOINED"))["peer"] == "2"
        sara = await Client.connect(port, "Sara")
        sara.send(encode("JOIN", room="again", password=""))
        await sara.expect("JOINED")
        sara.send(encode("READY", ready=1))
        await tom.expect("PLAYER", name="Sara", ready="1")
        tom.send(encode("START"))
        st = await tom.expect("START")
        # (Tom's saved hospital is the second; Sara's the first.)
        assert st["seats"] == "1:2,2:2,3:1" and st["bots"] == "2"
    run_with_bots(body)


def test_assistants_keep_to_the_games_players(monkeypatch):
    """No more players than a game can have (MAX_PEERS), assistants too."""
    monkeypatch.setattr(srv, "MAX_PLACES", 3)
    monkeypatch.setattr(srv, "MAX_PEERS", 3)

    async def body(server, port, bots):
        ann = await Client.connect(port, "Ann")
        ann.send(encode("CREATE", room="tight", password="", max=3, mode="coop", level=2, hospitals=3))
        await ann.expect("JOINED")
        ann.send(encode("BOT", assist=1))
        ben = await Client.connect(port, "Ben")
        ben.send(encode("JOIN", room="tight", password=""))
        await ben.expect("JOINED")
        lobby = await ann.expect("LOBBY", count=2)
        assert lobby["open"] == "0"  # (three in all, with Ann's assistant)
        ben.send(encode("BOT", assist=2))
        assert (await ben.expect("ERROR"))["code"] == "room_full"
        carl = await Client.connect(port, "Carl")
        carl.send(encode("JOIN", room="tight", password=""))
        assert (await carl.expect("ERROR"))["code"] == "room_full"
    run_with_bots(body)


def test_no_stand_in_while_the_persons_assistant_plays_on(monkeypatch):
    monkeypatch.setattr(srv, "STAND_IN_DELAY", 0.05)

    async def body(server, port, bots, referees):
        ann = await Client.connect(port, "Ann")
        ann.send(encode("CREATE", room="duo", password="", max=2, mode="coop", level=2, hospitals=2))
        await ann.expect("JOINED")
        ben = await Client.connect(port, "Ben")
        ben.send(encode("JOIN", room="duo", password=""))
        await ben.expect("JOINED")
        ben.send(encode("READY", ready=1))
        ben.send(encode("BOT", assist=2))
        await started_bots(bots, 1)
        helper = await connect_bot(port, bots[0])
        await helper.expect("JOINED")
        ann.send(encode("START"))
        await ann.expect("START")
        for _ in range(100):
            if referees:
                break
            await asyncio.sleep(0.01)
        ref = await connect_referee(port, "duo", referees[0])
        await ref.expect("START")
        # Ben goes: his assistant plays on in his hospital, no stand-in.
        await ben.close()
        await ann.expect("LEFT", peer=2)
        await asyncio.sleep(0.3)
        assert len(bots) == 1 and 3 in server.rooms["duo"].players
    run_with_bots(body, with_referees=True)


def test_bots_fit_the_machine_and_waiting_rooms_count(tmp_path):
    async def body(server, port, hosts, alone):
        # One core, a tenth of it busy: bots may take it to 85 %. A room with
        # bots counts 0.15 core and each bot 0.06 more (Server._bots_fit).
        server.capacity = lambda: {"cores": 1, "busy": 0.1, "free_mb": 8000}
        people = []
        for name, room in (("Ann", "a"), ("Bob", "b"), ("Cid", "c")):
            person = await Client.connect(port, name)
            person.send(encode("CREATE", room=room, password="", max=4, mode="coop", level=1))
            await person.expect("JOINED")
            people.append(person)
        ann, bob, cid = people
        # Rooms whose bots do not play yet count as they will: two rooms of
        # three fit (0.1 + 2 x 0.33), the third room's first bot does not.
        for person in (ann, bob):
            for _ in range(3):
                person.send(encode("BOT", add=1))
            await person.expect("LOBBY", starting=3)
        cid.send(encode("BOT", add=1))
        error = await cid.expect("ERROR")
        assert error["code"] == "too_many_bots" and "too busy" in error["text"]
        # Once those games have played a while, the load shows them as they
        # are (here lighter than at the highest speed): the third room's bot fits.
        for name in ("a", "b"):
            server.rooms[name].state, server.rooms[name].started_at = "running", time.time() - 120
        server.capacity = lambda: {"cores": 1, "busy": 0.4, "free_mb": 8000}
        cid.send(encode("BOT", add=1))
        await cid.expect("LOBBY", starting=1)
        # (A game started less than a minute ago still counts as to come.)
        server.rooms["a"].started_at = time.time() - 10
        cid.send(encode("BOT", add=1))
        assert "too busy" in (await cid.expect("ERROR"))["text"]
        for person in people:
            await person.close()
    run_with_shared_bots(body, tmp_path)


def test_bots_leave_memory_free(tmp_path):
    async def body(server, port, hosts, alone):
        # 800 MB free and 400 kept free: a room with bots counts 250 MB and
        # each bot 15 MB more.
        server.capacity = lambda: {"cores": 8, "busy": 0.0, "free_mb": 800}
        ann = await Client.connect(port, "Ann")
        ann.send(encode("CREATE", room="a", password="", max=4, mode="coop", level=1))
        await ann.expect("JOINED")
        for _ in range(3):
            ann.send(encode("BOT", add=1))
        await ann.expect("LOBBY", starting=3)
        bob = await Client.connect(port, "Bob")
        bob.send(encode("CREATE", room="b", password="", max=4, mode="coop", level=1))
        await bob.expect("JOINED")
        bob.send(encode("BOT", add=1))
        error = await bob.expect("ERROR")
        assert error["code"] == "too_many_bots" and "memory" in error["text"]
        # Bots on the server at most, before anything else.
        server.capacity = lambda: {"cores": 8, "busy": 0.0, "free_mb": 64000}
        server.max_bots = 3
        bob.send(encode("BOT", add=1))
        assert (await bob.expect("ERROR"))["text"] == "This server runs as many bots as it can"
        await ann.close()
        await bob.close()
    run_with_shared_bots(body, tmp_path)


def test_a_bot_gives_its_place_to_a_person_who_joins():
    async def body(server, port, bots):
        ann = await Client.connect(port, "Ann")
        ann.send(encode("CREATE", room="full", password="", max=3, mode="coop", level=1))
        await ann.expect("JOINED")
        ann.send(encode("BOT", add=1))
        ann.send(encode("BOT", add=1))
        await started_bots(bots, 2)
        agnes, bertie = await connect_bot(port, bots[0]), await connect_bot(port, bots[1])
        await agnes.expect("JOINED")
        await bertie.expect("JOINED")
        # The room is full: a person who joins takes the place of the bot
        # that joined last, which leaves.
        ben = await Client.connect(port, "Ben")
        ben.send(encode("JOIN", room="full", password=""))
        assert (await ben.expect("JOINED"))["peer"] == "3"
        await ann.expect("CHAT", text="Bot Bertie gives its place to Ben")
        with pytest.raises(ConnectionError):
            await bertie.expect("NEVER")
        assert sorted(p.name for p in server.rooms["full"].players.values()) == ["Ann", "Ben", "Bot Agnes"]
        # The next person gets Bot Agnes's place; then the room is full of people.
        cid = await Client.connect(port, "Cid")
        cid.send(encode("JOIN", room="full", password=""))
        await cid.expect("JOINED")
        await ann.expect("CHAT", text="Bot Agnes gives its place to Cid")
        dan = await Client.connect(port, "Dan")
        dan.send(encode("JOIN", room="full", password=""))
        assert (await dan.expect("ERROR"))["code"] == "room_full"
        for c in (ann, ben, cid, dan):
            await c.close()
    run_with_bots(body)


def test_an_assistant_comes_on_top_of_eight_places(tmp_path):
    async def body(server, port, hosts, alone):
        # Alone against seven bots (Jan, 2026-11-28), with an assistant too:
        # it plays her hospital and takes no place, so the room of eight
        # still has room for it.
        ann = await Client.connect(port, "Ann")
        ann.send(encode("CREATE", room="eight", password="", max=8, hospitals=8, mode="teams", level=8))
        joined = await ann.expect("JOINED")
        assert joined["max"] == "8"
        for _ in range(7):
            ann.send(encode("BOT", add=1))
        await ann.expect("LOBBY", starting=7)
        ann.send(encode("BOT", assist=joined["peer"]))
        lobby = await ann.expect("LOBBY", assistants=1)
        assert lobby["open"] == "0" and lobby["starting"] == "8"
        added = await shared_bot_lines(hosts[0]["control"], 8)
        assert added[7]["name"] == "Bot Hector"
        # The places stay eight: no ninth bot of its own.
        ann.send(encode("BOT", add=1))
        assert (await ann.expect("ERROR"))["code"] == "room_full"
        await ann.close()
    run_with_shared_bots(body, tmp_path)
