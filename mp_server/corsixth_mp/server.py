"""OpenTH multiplayer relay and lobby (CorsixTH with network multiplayer).

The server never simulates the game. It
  * keeps password-protected rooms and checks that everyone runs the same
    game build,
  * measures each player's round-trip time and recommends the lockstep delay
    and the fastest game speed (pacing.py),
  * starts the game with one seed, level and set of gameplay settings for
    everybody, and gives each player a peer number,
  * relays the game's lockstep lines ("C ..." commands and "S ..." step
    reports) to the other players of the room,
  * compares the step fingerprints of all players and announces a desync,
  * shares speed and pause changes, and tells the others when someone leaves.

Protocol: docs/multiplayer/protocol.md. One TCP connection per player, one
message per line (protocol.py).
"""

from __future__ import annotations

import argparse
import asyncio
import base64
import hashlib
import hmac
import logging
import os
import pathlib
import random
import re
import secrets
import signal
import time
from dataclasses import dataclass, field
from typing import Callable

from . import machine, pacing, stats
from .advisor import Advisor
from .builds import BuildCheck, DataCheck
from .packs import ServedPack
from .referee import RefereeConfig, bots_workdir, start_bot, start_bot_host, start_referee
from .protocol import (MAX_LINE_BYTES, PROTOCOL_VERSION, ProtocolError, command_peer, command_step,
                       decode, encode, is_game_line, parse_step_report)

log = logging.getLogger("corsixth_mp")

SERVER_VERSION = "0.1"
# Game packs (packs.py): bytes of a pack per PACKDATA line (48000 characters
# of base64, like the save data), packs sent at once, and how long one may take.
PACK_CHUNK = 36000
MAX_PACK_SENDS = 8
PACK_SEND_TIMEOUT = 600.0
# After sending a pack: how long the game may take to read it and close.
PACK_LINGER = 60.0
MAX_NAME = 32
MAX_ROOMS = 64
# A new room is "free": every player picks a colour (the hospital they play
# in: the same colour, the same hospital) and a team (who they win with: the
# same team wins together, different teams race). What that makes is worked
# out from the colours and teams (derive_mode); a saved game keeps its own.
MODES = ("free", "shared", "coop", "competitive", "teams", "teamshared", "mixed")
# Modes with several hospitals.
HOSPITAL_EACH = ("coop", "competitive", "teams", "teamshared", "mixed")
# A room has places for 2 to MAX_PLACES players (people and bots). Up to
# MAX_PLACES colours, so as many hospitals: how many a level's map has room
# for, the room's `hospitals` (4 on most levels, 8 on a few); more players
# than that share hospitals.
MAX_PLACES = 8
# Players a game may have: every place, and beside it an assistant for each
# person (Jan, 2026-11-28: alone against seven bots, with an assistant). An
# assistant plays its person's hospital, so it takes no place (no colour, no
# hospital of its own), but it is a player of the game (its own moves). Eight
# until then, assistants included.
MAX_PEERS = 2 * MAX_PLACES
COLOURS = tuple(range(1, MAX_PLACES + 1))
TEAMS = tuple(range(1, MAX_PLACES + 1))
# How a hospital name lists the players who share it ("ANN + BEN").
TEAM_NAME_JOIN = " + "
SPEED_CONTROL = ("any", "owner")
DIFFICULTIES = ("easy", "full", "hard")
PING_INTERVAL_LOBBY = 1.0
PING_INTERVAL_GAME = 2.0  # also how often players get the PLAYERS list
RTT_WINDOW = 10.0  # seconds of pings averaged for the PLAYERS list
HELLO_TIMEOUT = 15.0
# A web health check on the game port (GET /health, for Uptime Kuma and the
# like): at most this many header lines are read before the answer.
HTTP_MAX_HEADERS = 64
# A public server should not let one address (or everybody) open unlimited
# connections. Defaults; see the CORSIXTH_MP_MAX_* environment variables.
MAX_CONNECTIONS = 256
MAX_PER_ADDRESS = 8
# Commands kept per room for a referee that joins late (bytes; later the
# referee's saves let the server forget older ones).
MAX_COMMAND_LOG = 16 * 1024 * 1024
# Game state a player may send for the log after each desync (DIAG), and in
# all. (One budget for the whole game cut the fourth desync's report short.)
MAX_DIAG_BYTES = 256 * 1024
MAX_DIAG_TOTAL = 8 * 1024 * 1024
# Desync recovery: the referee's save (base64, in SAVEDATA lines) may be this
# big, and everybody must have loaded it within the timeout.
MAX_SAVE_BYTES = 64 * 1024 * 1024
RECOVERY_TIMEOUT = 60.0
# A repair of only the games that differ (a quorum agrees): how long to wait
# for the referee's word on the step, and for a player's save when only the
# referee differs (an older game cannot send one: then a full repair).
QUORUM_WAIT = 10.0
REFEREE_REPAIR_TIMEOUT = 20.0
# A game repaired alone that differs again within this many steps: everybody
# loads the referee's game this time. (2026-11-15, the map session's MOUNT
# EVEREST match: Bot Bertie's game, repaired alone, differed again within 50
# steps 145 times; something a loaded game does not get back from the save
# made it go its own way. Once all games have loaded the same save, they go
# on alike.)
QUORUM_AGAIN_STEPS = 1000
# Computer players (bots): the room owner adds them in the lobby; each is a
# headless game this server starts (like the referee) that joins the room as
# a player. Names given in this order; a bot that has not joined within the
# timeout is given up.
BOT_NAMES = ("Bot Agnes", "Bot Bertie", "Bot Clive", "Bot Dora", "Bot Edna", "Bot Fergus",
             "Bot Gwen", "Bot Hector")
BOT_START_TIMEOUT = 60.0
# A bot's level (the room owner picks it: Jan, 2026-11-12; 2026-11-14 the
# players asked for bots that do not cheat): easy (the simpler play, no
# language model), normal (the experts' play, nothing extra; the model only
# for what people say to it), hard (as normal, with the model's weekly plans
# and hidden money and other help in the game: World.MP_BOT_LEVEL_BONUS;
# plans only for hard bots since 2026-12-10, Jan: they were the cost). A new
# bot is a normal one unless the owner says otherwise.
BOT_LEVELS = ("easy", "normal", "hard")
BOT_DEFAULT_LEVEL = "normal"
# A running game's places (Jan, 2026-11-12): somebody may join it and take
# the place of a bot, or of a player who left; a player who leaves gets a bot
# that plays their hospital under their name until somebody takes the place
# (after this many seconds: a dropped connection usually comes back first).
STAND_IN_DELAY = float(os.environ.get("CORSIXTH_MP_STAND_IN_DELAY", "20"))
# Somebody who took a bot's place and leaves within this many seconds gives it
# back to that bot, under the bot's own name (a newcomer who looked in for
# half a minute left their name on Jan's game, eu2 2026-12-19).
BOT_RETURN_WITHIN = float(os.environ.get("CORSIXTH_MP_BOT_RETURN_WITHIN", "300"))
# Nobody plays any more: the bots stop and the room closes (Jan, 2026-11-12:
# empty rooms stayed in the list). CORSIXTH_MP_EMPTY_WAIT > 0: the referee
# holds the game that many seconds for somebody to come back first.
EMPTY_WAIT = float(os.environ.get("CORSIXTH_MP_EMPTY_WAIT", "0"))
# ... unless the last person lost the connection (it closed without QUIT or
# LEAVE, or went silent): then the game waits this long for them (Jan,
# 2026-11-12: his connection dropped, and his game with the bots was gone).
DROP_WAIT = float(os.environ.get("CORSIXTH_MP_DROP_WAIT", "300"))
# A person's connection that answers no PING (every 1-2 s) for this long is
# closed, as if it had dropped (Jan, 2026-11-12: a connection through a proxy
# died without closing; his old self stayed in the room as its owner, and
# he could not take his place back). 0: never.
SILENT_DROP = float(os.environ.get("CORSIXTH_MP_SILENT_DROP", "20"))
# ... unless the player said they are briefly in another app (AWAY on=1: a
# phone's game is paused by Android while another app is in front; Jan,
# 2026-12-22, his room was gone after he attached a screenshot): then it
# waits this long for them. The game waits for them meanwhile.
AWAY_DROP = float(os.environ.get("CORSIXTH_MP_AWAY_DROP", "180"))
# Somebody joins a room under the name of a person in it whose connection
# has been silent this long: it is them, back; they get that place at once.
RECLAIM_SILENT = 5.0
# CORSIXTH_MP_KEEP_PLACES=0: neither (a room closes once nobody plays, as
# before; the older test scripts expect that).
KEEP_PLACES = os.environ.get("CORSIXTH_MP_KEEP_PLACES", "1") != "0"
# CORSIXTH_MP_OWNER_SEATS=1: the room owner may change anybody's colour and
# team, people's too, as before 4 December 2026 (the scripted tests seat
# every player from the host's game).
OWNER_SEATS_ALL = os.environ.get("CORSIXTH_MP_OWNER_SEATS", "0") == "1"
# The speed a game starts at (pacing.start_speed: Slower unless set; the test
# scripts' servers start at Normal).
START_SPEED = os.environ.get("CORSIXTH_MP_START_SPEED", pacing.DEFAULT_START_SPEED)
# The game options the room owner may set (OPTION <name>=<value>): land
# auctions (1 plots near other hospitals, 2 every plot, 0 off), dirty tricks
# (in a race; 1 on, unlocked month by month in the first year, 2 on from the
# start: no button, for the test rooms, 0 off), research sharing (1 on,
# 0 off), allied bots building (1 on, 0 off) and the rat attack among the
# dirty tricks (0 off, 1 on; off by default: Jan, 2026-11-08), how many
# patients come (2: twice a single player hospital's, the default since
# 4 December 2026 (Jan); 1 as many; 4 four times, as before:
# World:_prepareSpawnDates) and the staff to hire (1: every hospital a list
# of its own with the same people, 2: one list for all: World:staffPool)
# and the slow start (0 off, 1 on: five minutes at Slowest, five at Slower,
# then Normal, MultiplayerSession.SLOW_START; Jan, 2026-12-21), and
# pregnancy (0 off, 1 on: expectant mothers and the Nursery).
# The first value is the default; any other is sent as <name>=<value> in
# LOBBY and START, and those of ALWAYS_SENT always are (a game of another
# default, or a test server's: CORSIXTH_MP_PATIENTS, still plays the same).
_PATIENTS = os.environ.get("CORSIXTH_MP_PATIENTS", "2")
GAME_OPTIONS = {"auctions": ("1", "2", "0"), "tricks": ("1", "0", "2"), "sharing": ("1", "0"),
                "helpers": ("1", "0"), "rats": ("0", "1"),
                "patients": (_PATIENTS,) + tuple(v for v in ("2", "1", "4") if v != _PATIENTS),
                "staff": ("1", "2"), "slowstart": ("0", "1"),
                "pregnancy": ("0", "1")}
ALWAYS_SENT = ("patients", "staff")


def option_fields(options: dict[str, str]) -> dict[str, str]:
    """A room's game options for LOBBY and START: those not as by default,
    and those of ALWAYS_SENT in any case."""
    fields = {name: GAME_OPTIONS[name][0] for name in ALWAYS_SENT}
    fields.update(options)
    return dict(sorted(fields.items()))
# A player the room owner removed (KICK) may not come back to that room for
# this many seconds.
KICK_BLOCK_SECONDS = 300.0
# Bots on this server at most, all rooms together (CORSIXTH_MP_MAX_BOTS). The
# bots of a room share one game (BotHost), so what limits them is how busy the
# machine is (Server._bots_fit); this is a ceiling above that, three rooms of
# eight. (Seven until 2026-11-28, when each bot was a whole game.)
MAX_BOTS = 24
# Does one more bot fit (Jan, 2026-11-28: "a check of the server's actual CPU
# and memory usage")? The cores busy now (the one-minute load average) and
# what rooms whose bots have not started playing yet will take, plus the new
# bot, must stay under BOT_CPU_MAX percent of the cores
# (CORSIXTH_MP_BOT_CPU_MAX), and the free memory less what those rooms and
# the new bot will take must stay above BOT_MEM_SPARE_MB
# (CORSIXTH_MP_BOT_MEM_SPARE_MB). What a room with bots takes at the highest
# speed, measured on the dev VM (2026-11-28; six bots in one shared game:
# about 0.35 core and 160 MB, the room's referee 0.12 core and 140 MB): the
# room BOT_ROOM_CORES and BOT_ROOM_MB, and each bot BOT_CORES and BOT_MB
# more. A bot for a running game's place is a game of its own: it counts as
# a room. Games that started less than BOT_LOAD_LAG seconds ago still count
# as to come: the one-minute load does not show them yet.
BOT_CPU_MAX = 85
BOT_MEM_SPARE_MB = 400
BOT_ROOM_CORES, BOT_CORES = 0.15, 0.06
BOT_ROOM_MB, BOT_MB = 250, 15
BOT_LOAD_LAG = 60.0


def _machine_capacity() -> dict:
    """How busy this machine is (machine.capacity): looked up when a Server
    is made, so tests can give another."""
    return machine.capacity()
# A bot asks the language model (advisor.py) at most this often (seconds).
ASK_INTERVAL = {"plan": 20.0, "chat": 3.0, "rescue": 30.0}
# Gameplay settings every peer must use (lesson 4 in the handover README).
DEFAULT_SETTINGS = {"grant_wage_increase": 1, "free_build_mode": 0}


_LANG_RE = re.compile(r"^[a-z]{2}(_[a-z]{2})?$")
# The game languages a bot's note can be written in (the model is told the
# name): those whose multiplayer screens are complete.
NOTE_LANGUAGES = {"cs": "Czech", "da": "Danish", "de": "German", "es": "Spanish", "fr": "French",
                  "hu": "Hungarian", "it": "Italian", "ru": "Russian", "uk": "Ukrainian"}
_CHAT_LINE_RE = re.compile(r"^[a-z_]+(\.[a-z0-9_]+){1,4}$")
_CHAT_VALUE_RE = re.compile(r"^[vw]_[a-z]{1,16}$")


def _chat_line_fields(f: dict[str, str]) -> dict[str, str]:
    """The fields of a bot's chat line that name it in bot_chat (line,
    line2: "lines.tricked.rats.2") and its values (v_<name>, w_<name>): at
    most 12 values of 300 characters; anything else is left out."""
    out: dict[str, str] = {}
    for key in ("line", "line2"):
        value = f.get(key, "")
        if value and len(value) <= 80 and _CHAT_LINE_RE.match(value):
            out[key] = value
    if "line" not in out:
        return {}
    values = sorted(k for k in f if _CHAT_VALUE_RE.match(k))[:12]
    for k in values:
        out[k] = f[k][:300]
    return out


def _team_players(seat_names: list[str]) -> list[str]:
    """The players' names in saved hospital names ("ANN + BEN": both)."""
    return [n.strip() for seat in seat_names for n in seat.split(TEAM_NAME_JOIN) if n.strip()]


def derive_mode(seats: list[tuple[int, int]]) -> str:
    """What a free room's (colour, team) pairs make: one colour is one shared
    hospital; one team with several colours is co-op; otherwise a race:
    competitive (everyone alone), teams (two teams, a hospital each),
    teamshared (two teams, a hospital each team), or anything else, mixed."""
    colours = {c for c, _ in seats}
    teams = {t for _, t in seats}
    if len(colours) <= 1:
        return "shared"
    if len(teams) == 1:
        return "coop"
    if len(colours) == len(seats) and len(teams) == len(seats):
        return "competitive"
    if len(teams) == 2 and len(colours) == len(seats):
        return "teams"
    if len(teams) == 2 and len(colours) == 2:
        return "teamshared"
    return "mixed"


def _assists(entry: list) -> int:
    """The place of the person a starting bot assists (0: none)."""
    return entry[5] if len(entry) > 5 else 0


def _hash_password(password: str, salt: bytes) -> bytes:
    return hashlib.pbkdf2_hmac("sha256", password.encode("utf-8"), salt, 50_000)


@dataclass(eq=False)
class Player:
    pid: int
    writer: asyncio.StreamWriter
    name: str = ""
    build: str = ""
    room: "Room | None" = None
    peer: int = 0
    ready: bool = False
    rtt_samples: list[float] = field(default_factory=list)
    rtt_recent: list[tuple[float, float]] = field(default_factory=list)  # (time, ms)
    last_heard: float = field(default_factory=time.monotonic)
    # In another app for a while (AWAY on=1): silence allowed up to AWAY_DROP.
    away: bool = False
    pings: dict[int, float] = field(default_factory=dict)
    next_ping_id: int = 1
    last_step: int = 0
    closed: bool = False
    # QUIT or LEAVE: they left on purpose (else the connection was lost);
    # gone: they have left the server (_disconnect ran).
    said_goodbye: bool = False
    gone: bool = False
    is_referee: bool = False
    is_bot: bool = False
    bot_proc: object = None
    # A bot that plays a person's place while they are away (its name is
    # theirs), and a bot whose place somebody took (it leaves quietly).
    stand_in: bool = False
    replaced: bool = False
    bot_level: str = "normal"
    # A bot that helps a person in their hospital (their place, peer): it
    # takes none of the room's places (Argus, 2026-11-15).
    assistant_of: int = 0
    last_ask: dict[str, float] = field(default_factory=dict)
    colour: int = 0  # the hospital's colour (1-8), a free room
    team: int = 0  # the team (1-8), a free room
    # A continued game: the saved hospital (1-based) this person picked
    # (SEAT hospital=<n>; Argus, 2026-12-05), and the one they get now
    # (Server._seats), shown in the room. 0: none.
    chosen_seat: int = 0
    saved_seat: int = 0
    # Theme Hospital data of another edition (its identity; "" = the server's):
    # this player's game never loads a level, it gets the referee's game.
    other_data: str = ""
    lang: str = ""  # the game's language code (HELLO lang=, "cs"); bots' notes in it
    diag_bytes: int = 0
    diag_total: int = 0
    diag_step: str = ""

    @property
    def rtt(self) -> float:
        return pacing.effective_rtt(self.rtt_samples)

    def recent_rtt(self, now: float) -> float | None:
        """Average round trip of the pings answered in the last RTT_WINDOW
        seconds (None: none answered)."""
        recent = [ms for t, ms in self.rtt_recent if now - t <= RTT_WINDOW]
        return sum(recent) / len(recent) if recent else None

    def send(self, line: str) -> None:
        if self.closed:
            return
        try:
            self.writer.write(line.encode("utf-8") + b"\n")
        except (ConnectionError, RuntimeError):
            self.closed = True


@dataclass
class Recovery:
    """A desync being repaired: everybody holds, the referee saves its game,
    everybody (the referee too) loads that save and the commands after it."""
    step: int                      # where the desync was found
    # player -> step it stopped at (None: rejoining, it has no game yet)
    held: dict[int, int | None] = field(default_factory=dict)
    asked: bool = False            # SAVE sent to the referee
    saver: "Player | None" = None  # who sends the save (the referee, or the host of a continued game)
    start: bool = False            # the start of a game for players with another edition's files
    parts: list[str] = field(default_factory=list)
    size: int = 0
    # A quorum repair: only these players load the referee's game, the
    # others carry on (None: everybody holds and loads).
    only: set[int] | None = None
    quorum_fp: str | None = None   # what the quorum agreed on at `step`
    waiting_referee: bool = False  # the referee has not reported `step` yet
    referee_only: bool = False     # every player agrees: only the referee loads a player's game


@dataclass
class BotHost:
    """One game for the bots of a room that has not started yet
    (scripts/multiplayer/bot_host.lua): the server adds each bot as a line
    of its control file, and each bot connects on its own connection."""
    token: str
    control: pathlib.Path
    proc: object = None

    def add(self, token: str, name: str, level: str) -> None:
        with open(self.control, "a", encoding="utf-8") as f:
            f.write(encode("ADD", token=token, name=name, level=level) + "\n")

    def ended(self) -> bool:
        return self.proc is not None and getattr(self.proc, "returncode", None) is not None


class SharedBotProc:
    """A bot's process when it plays in its room's shared game (BotHost):
    the game goes on for the other bots, so taking one away only closes its
    connection (Server._stop_bot); one that never joined is refused when it
    tries and the game drops it."""

    def __init__(self, host: BotHost) -> None:
        self.host = host

    @property
    def returncode(self) -> int | None:
        proc = self.host.proc
        return getattr(proc, "returncode", None) if proc is not None else None

    def terminate(self) -> None:
        pass


@dataclass(eq=False)
class Room:
    name: str
    salt: bytes
    password_hash: bytes | None
    build: str
    max_players: int
    mode: str
    level: int
    difficulty: str
    speed_control: str
    owner: Player
    # A free room's first seats for newcomers, as a mode ("teamshared": the
    # smaller team's hospital); anybody may change them after.
    preset: str = "coop"
    # A free room a person made without asking for a mode: each newcomer takes
    # the team after the player above (seat_newcomer).
    spread_teams: bool = False
    # How many hospitals the level's map has room for (the client knows the
    # maps): newcomers get colours up to this many.
    hospitals: int = 4
    players: dict[int, Player] = field(default_factory=dict)
    state: str = "lobby"  # lobby | running
    seed: int = 0
    pace: pacing.Pacing | None = None
    speed: str = START_SPEED
    fingerprints: dict[int, dict[int, str]] = field(default_factory=dict)
    desync_step: int | None = None
    left: dict[int, int] = field(default_factory=dict)  # peer -> last step
    left_names: dict[int, str] = field(default_factory=dict)  # peer -> name, for rejoining
    start_fields: dict[str, object] = field(default_factory=dict)  # START for everybody
    # A room continuing a saved game: the step it was saved at, its date, and
    # its hospitals' names (co-op: players get the hospital with their name).
    continue_step: int | None = None
    continue_date: str = ""
    seat_names: list[str] = field(default_factory=list)
    # Each saved hospital's colour and team (shown in the room; fixed).
    seat_colours: list[int] = field(default_factory=list)
    seat_teams: list[int] = field(default_factory=list)
    # The last shared save everybody loaded: (step, base64 parts), for a
    # referee that connects after it.
    base_save: tuple[int, list[str]] | None = None
    # Headless referee (peer 0): connection, process, its token, and the
    # fingerprints waiting to be checked against it (step -> fingerprint).
    referee: Player | None = None
    referee_proc: object = None
    referee_token: str = ""
    agreed: dict[int, str] = field(default_factory=dict)      # players agreed, referee not yet
    referee_fps: dict[int, str] = field(default_factory=dict)  # referee reported, players not yet
    verified_step: int = 0  # last step the referee confirmed
    compare_from: int = 0   # steps before this are not compared (run again after a quorum repair)
    # Everything a peer joining late needs (the referee): every command and
    # LEFT so far, and each player's latest step report.
    command_log: list[str] = field(default_factory=list)
    command_log_bytes: int = 0
    left_log: list[str] = field(default_factory=list)
    last_report: dict[int, str] = field(default_factory=dict)
    recovery: "Recovery | None" = None  # desync repair in progress
    recoveries: int = 0
    quorum_repaired: dict[int, int] = field(default_factory=dict)  # place -> step it was repaired alone
    # Bots started but not joined yet: token -> [name, process or None, the
    # running game's place it takes (None: a new place in the lobby),
    # stand-in, level, the place of the person it assists (0: none)].
    bots_pending: dict[str, list] = field(default_factory=dict)
    # The one game its bots play in, for the bots added before the game
    # started (Server.shared_bots); None: none yet.
    bot_host: BotHost | None = None
    # A running game's places: those the room's own bots play (a person who
    # takes one over makes it theirs), places waiting for the shared game
    # (taken while a repair ran, or while an empty room's bots start), the
    # bots being started for an empty room somebody came back to, and since
    # when nobody plays (EMPTY_WAIT; when the game was last played).
    bot_seats: set[int] = field(default_factory=set)
    bot_levels: dict[int, str] = field(default_factory=dict)  # place -> easy/hard (else normal)
    # The room's own bot of a place a newcomer took (name, level, when): when
    # the newcomer leaves soon (BOT_RETURN_WITHIN), that bot plays it again
    # under its own name, not a stand-in under theirs (Jan, 2026-12-20).
    seat_bots: dict[int, tuple[str, str, float]] = field(default_factory=dict)
    rejoin_queue: list[int] = field(default_factory=list)
    reviving: set[str] = field(default_factory=set)
    empty_since: float | None = None
    ended_at: float | None = None
    # Players the owner removed: name (lower case) -> time they may return.
    kicked: dict[str, float] = field(default_factory=dict)
    # The owner's game options that are not the default (OPTION,
    # GAME_OPTIONS): name -> value, sent in LOBBY and START.
    options: dict[str, str] = field(default_factory=dict)
    # For the daily report (stats.py): when the game started (Unix time) and
    # everybody who played in it.
    started_at: float | None = None
    humans_seen: list[str] = field(default_factory=list)
    bots_seen: list[str] = field(default_factory=list)

    def humans(self) -> list[Player]:
        return [p for p in self.players.values() if not p.is_bot]

    def is_full(self) -> bool:
        """No place left: the room's places are taken (assistants take none),
        or the game has as many players as it can (MAX_PEERS)."""
        places = sum(1 for p in self.players.values() if not p.assistant_of) + \
            sum(1 for e in self.bots_pending.values() if not _assists(e))
        return places >= self.max_players or self.total() >= MAX_PEERS

    def total(self) -> int:
        """Everybody in the room and the bots starting for it."""
        return len(self.players) + len(self.bots_pending)

    def assistants(self) -> int:
        """Assistant bots in the room and starting for it."""
        return sum(1 for p in self.players.values() if p.assistant_of) + \
            sum(1 for e in self.bots_pending.values() if _assists(e))

    def assisted(self) -> list[int]:
        """The places of the people who have an assistant (or one starting)."""
        return sorted({p.assistant_of for p in self.players.values() if p.assistant_of} |
                      {_assists(e) for e in self.bots_pending.values() if _assists(e)})

    def open_places(self) -> int:
        """How many more people (or bots of their own) may join."""
        places = sum(1 for p in self.players.values() if not p.assistant_of) + \
            sum(1 for e in self.bots_pending.values() if not _assists(e))
        return max(0, min(self.max_players - places, MAX_PEERS - self.total()))

    def check_password(self, password: str) -> bool:
        if self.password_hash is None:
            return True
        return hmac.compare_digest(self.password_hash, _hash_password(password, self.salt))

    def broadcast(self, line: str, exclude: Player | None = None,
                  referee: bool = False) -> None:
        for p in self.players.values():
            if p is not exclude:
                p.send(line)
        if referee and self.referee is not None and self.referee is not exclude:
            self.referee.send(line)

    def free_peer(self) -> int | None:
        # (Assistants take numbers too: up to the game's most players.)
        for n in range(1, MAX_PEERS + 1):
            if n not in self.players and n not in self.left:
                return n
        return None

    def current_pacing(self) -> pacing.Pacing:
        return pacing.recommend([p.rtt for p in self.players.values()])

    def current_mode(self) -> str:
        """The mode: a saved game's own, or what a free room's colours and
        teams make now (with one player: the preset, what it starts as).
        Assistants do not count: each has its person's colour and team, so
        a race of everyone alone with an assistant read as a race of teams
        and nobody could trade with a rival (2026-12-01)."""
        if self.mode != "free":
            return self.mode
        seats = [(p.colour, p.team) for p in self.players.values() if not p.assistant_of]
        if len(seats) < 2:
            return self.preset
        return derive_mode(seats)

    def seat_newcomer(self, player: Player) -> None:
        """A free room: a new player (or bot) gets the first colour nobody has,
        on the team after the player above's in a room a person made
        (spread_teams), else on the owner's team (co-op); with another preset
        as that mode would (one colour for "shared", their own team in
        "competitive", the smaller of teams 1 and 2 in "teams" and
        "teamshared"; the team's players then pick one colour)."""
        if self.mode != "free":
            return
        others = [p for p in self.players.values() if p is not player]
        used = {p.colour for p in others}
        # (All the hospitals taken: the newcomer shares the one with the
        # fewest players, the first of those.)
        usable = COLOURS[:self.hospitals]
        player.colour = next((c for c in usable if c not in used), None) or             min(usable, key=lambda c: sum(1 for p in others if p.colour == c))
        player.team = self.owner.team if self.owner is not player and self.owner.team else 1
        if self.spread_teams and others:
            # (Not everybody on team 1: each newcomer takes the team after the
            # player above, so everybody starts on a team of their own;
            # Argus and Jan, 2026-11-21. A click on the team changes it.)
            peer = getattr(player, "peer", 0) or 0
            before = [p for p in others if (getattr(p, "peer", 0) or 0) < peer]
            above = max(before, key=lambda p: p.peer) if before else others[-1]
            player.team = (above.team or 0) % len(TEAMS) + 1
        if self.preset == "shared":
            player.colour = player.team = 1
        elif self.preset == "competitive":
            player.team = player.colour
        elif self.preset in ("teams", "teamshared"):
            sizes = {t: sum(1 for p in others if p.team == t) for t in (1, 2)}
            player.team = min((1, 2), key=lambda t: sizes[t])
        mates = [p for p in others if p.colour == player.colour]
        if mates:
            player.team = mates[0].team

    def show_saved_seats(self) -> None:
        """A continued game: each player shows the colour and team of the
        saved hospital they get (Server._seats)."""
        if self.mode == "free" or not self.seat_colours:
            return
        for peer, index in Server._seats(self).items():
            pl = self.players[peer]
            pl.saved_seat = index
            pl.colour = self.seat_colours[index - 1] if index <= len(self.seat_colours) else 0
            pl.team = self.seat_teams[index - 1] if index <= len(self.seat_teams) else 0

    def saved_seat_fields(self) -> dict[str, object]:
        """A continued game's hospitals for LOBBY (hn=<count>, h<i>=<name>,
        hc<i>=<colour>, ht<i>=<team>), so that each person can pick theirs."""
        if self.mode == "free" or not self.seat_names:
            return {}
        fields: dict[str, object] = {"hn": len(self.seat_names)}
        for i, name in enumerate(self.seat_names, 1):
            fields[f"h{i}"] = name
            if i <= len(self.seat_colours):
                fields[f"hc{i}"] = self.seat_colours[i - 1]
            if i <= len(self.seat_teams):
                fields[f"ht{i}"] = self.seat_teams[i - 1]
        return fields


def silent_limit(player: "Player") -> float:
    """How long a person's connection may stay silent before it is closed (0:
    for ever): longer while they said they are in another app (AWAY)."""
    if SILENT_DROP <= 0:
        return 0.0
    return max(SILENT_DROP, AWAY_DROP) if player.away else SILENT_DROP


class Server:
    def __init__(self, motd: str = "", max_connections: int = MAX_CONNECTIONS,
                 max_per_address: int = MAX_PER_ADDRESS,
                 referee: RefereeConfig | None = None, max_bots: int = MAX_BOTS,
                 build_check: BuildCheck | None = None,
                 data_check: DataCheck | None = None, advisor: Advisor | None = None,
                 packs_dir: str | None = None, shared_bots: bool = True,
                 bot_cpu_max: int = BOT_CPU_MAX, bot_mem_spare_mb: int = BOT_MEM_SPARE_MB,
                 capacity: Callable[[], dict] | None = None) -> None:
        self.referee_config = referee
        # The bots of a room added before its game starts play in one game
        # (BotHost: one copy of the game for all of them, not one each), if
        # the referee's scripts have it (a setup from before it: one each).
        self.shared_bots = shared_bots and referee is not None and \
            (pathlib.Path(referee.source) / "scripts" / "multiplayer" / "bot_host.lua").is_file()
        # Signed game packs players of other builds may download (packs.py;
        # None: none), the ones read so far, and how many are being sent.
        self.packs_dir = packs_dir
        self._packs: dict[str, ServedPack | None] = {}
        self.pack_sends = 0
        # Advice for the bots from a language model (advisor.py; None: off).
        self.advisor = advisor
        # Only this game build may connect (None: any; builds.py).
        self.build_check = build_check
        # Only players with the referee's Theme Hospital level files (builds.py).
        self.data_check = data_check
        self.max_bots = max_bots
        # How busy the machine may get with bots (Server._bots_fit), and where
        # it reads how busy it is (machine.capacity; tests give their own).
        self.bot_cpu_max, self.bot_mem_spare_mb = bot_cpu_max, bot_mem_spare_mb
        self.capacity = capacity or _machine_capacity
        self.port = 0
        self.max_connections = max_connections
        self.max_per_address = max_per_address
        self.connections_by_address: dict[str, int] = {}
        # Addresses without the limit per address: this machine's.
        self.own_addresses: tuple[str, ...] = ("127.0.0.1", "::1")
        self.rooms: dict[str, Room] = {}
        self.players: dict[int, Player] = {}
        self.next_pid = 1
        self.motd = motd
        self._server: asyncio.base_events.Server | None = None
        self._writers: set[asyncio.StreamWriter] = set()

    # ---------------------------------------------------------------- network

    async def start(self, host: str, port: int) -> int:
        self._server = await asyncio.start_server(self._handle, host, port, limit=MAX_LINE_BYTES)
        sock = self._server.sockets[0]
        bound = sock.getsockname()[1]
        self.port = bound
        log.info("listening on %s:%d", host, bound)
        return bound

    async def serve_forever(self) -> None:
        assert self._server
        async with self._server:
            await self._server.serve_forever()

    async def close(self) -> None:
        if self._server:
            self._server.close()
        # Since Python 3.12 wait_closed() also waits for open connections.
        for writer in list(self._writers):
            writer.close()
        if self._server:
            await asyncio.wait_for(self._server.wait_closed(), 5)

    async def _handle(self, reader: asyncio.StreamReader, writer: asyncio.StreamWriter) -> None:
        peername = writer.get_extra_info("peername")
        address = str(peername[0]) if peername else "?"
        total = sum(self.connections_by_address.values())
        # (The server's own referees and bots connect from this machine: a room
        # of eight bots and the referees of other rooms are more than one
        # address may have.)
        own = address in self.own_addresses
        if (total >= self.max_connections or
                (not own and self.connections_by_address.get(address, 0) >= self.max_per_address)):
            log.warning("refusing connection from %s: too many connections", address)
            writer.write(encode("ERROR", code="busy", text="Too many connections").encode() + b"\n")
            await self._close_writer(writer)
            return
        self.connections_by_address[address] = self.connections_by_address.get(address, 0) + 1
        try:
            await self._serve_connection(reader, writer, peername)
        finally:
            left = self.connections_by_address.get(address, 1) - 1
            if left > 0:
                self.connections_by_address[address] = left
            else:
                self.connections_by_address.pop(address, None)

    @staticmethod
    async def _close_writer(writer: asyncio.StreamWriter) -> None:
        try:
            await writer.drain()
            writer.close()
        except (ConnectionError, RuntimeError):
            pass

    def _health_line(self, **extra: object) -> str:
        """"OK players=N rooms=N cpu=N mem=N disk=N": the machine's percents
        (machine.py; one that cannot be read here is left out) come last, so
        the line still starts "OK players=" for monitors that look for it."""
        line = encode("OK", rooms=len(self.rooms), players=len(self.players), **extra)
        load = machine.load()
        return " ".join([line] + [f"{k}={load[k]}" for k in ("cpu", "mem", "disk") if load.get(k) is not None])

    async def _answer_http(self, first: bytes, reader: asyncio.StreamReader,
                           writer: asyncio.StreamWriter) -> None:
        """GET /health: 200 and the HEALTH line plus release=... (from
        CORSIXTH_MP_RELEASE, if set); any other page: 404."""
        parts = first.decode("latin-1").split()
        method = parts[0]
        path = parts[1].split("?", 1)[0] if len(parts) > 1 else ""
        # The request's header lines are read first: a connection closed with
        # them unread is reset, and the answer may be lost on the way.
        try:
            for _ in range(HTTP_MAX_HEADERS):
                line = await asyncio.wait_for(reader.readline(), HELLO_TIMEOUT)
                if line.strip() == b"":
                    break
        except (asyncio.TimeoutError, ConnectionError, ValueError):
            await self._close_writer(writer)
            return
        if path == "/health":
            status = "200 OK"
            body = self._health_line(release=os.environ.get("CORSIXTH_MP_RELEASE") or None)
        else:
            status, body = "404 Not Found", "Not found"
        data = (body + "\n").encode()
        head = (f"HTTP/1.1 {status}\r\nContent-Type: text/plain; charset=utf-8\r\n"
                f"Content-Length: {len(data)}\r\nCache-Control: no-store\r\nConnection: close\r\n\r\n")
        writer.write(head.encode() + (b"" if method == "HEAD" else data))
        await self._close_writer(writer)

    async def _serve_connection(self, reader: asyncio.StreamReader, writer: asyncio.StreamWriter,
                                peername: object) -> None:
        try:
            first = await asyncio.wait_for(reader.readline(), HELLO_TIMEOUT)
        except (asyncio.TimeoutError, ConnectionError, ValueError):
            await self._close_writer(writer)
            return
        if first.strip() == b"HEALTH":
            # Health check (container HEALTHCHECK, the website); answered quietly.
            writer.write(self._health_line().encode() + b"\n")
            await self._close_writer(writer)
            return
        if first.startswith((b"GET ", b"HEAD ")):
            # The same check asked as a web page (monitoring such as Uptime
            # Kuma cannot send HEALTH); answered quietly too.
            await self._answer_http(first, reader, writer)
            return
        if first.startswith(b"PACK "):
            # A player of another build downloads this server's (mp_pack.lua).
            try:
                await asyncio.wait_for(self._send_pack(first.decode("utf-8", "replace"), writer),
                                       PACK_SEND_TIMEOUT)
                # The game closes the connection itself after PACKEND. Closed
                # here first, a game that still had lines to read gave up as
                # "connection lost" (it reads ten a frame and then looks
                # whether the connection is closed: a 3.5 MB pack stopped at
                # 2.1 MB, eu2, 2026-11-19).
                await asyncio.wait_for(reader.read(), PACK_LINGER)
            except (asyncio.TimeoutError, ConnectionError) as exc:
                log.info("pack download from %s stopped: %s", peername, exc.__class__.__name__)
            await self._close_writer(writer)
            return
        player = Player(pid=self.next_pid, writer=writer)
        self._writers.add(writer)
        self.next_pid += 1
        sock = writer.get_extra_info("socket")
        if sock is not None:
            import socket as _socket
            sock.setsockopt(_socket.IPPROTO_TCP, _socket.TCP_NODELAY, 1)
        log.info("connection %d from %s", player.pid, peername)
        pinger = asyncio.create_task(self._pinger(player))
        try:
            if not first or not self._hello(player, first.decode("utf-8", "replace")):
                return
            self.players[player.pid] = player
            while not player.closed:
                raw = await reader.readline()
                if not raw:
                    break
                player.last_heard = time.monotonic()
                if not raw.endswith(b"\n"):
                    break  # over-long line or connection cut mid-line
                self._dispatch(player, raw.decode("utf-8", "replace").rstrip("\r\n"))
                await writer.drain()
        except (asyncio.TimeoutError, ConnectionError, asyncio.LimitOverrunError, ValueError) as exc:
            log.info("connection %d: %s", player.pid, exc.__class__.__name__)
        finally:
            pinger.cancel()
            self._writers.discard(writer)
            self._disconnect(player)
            player.closed = True
            try:
                writer.close()
            except RuntimeError:
                pass

    async def _pinger(self, player: Player) -> None:
        try:
            while True:
                running = player.room is not None and player.room.state == "running"
                await asyncio.sleep(PING_INTERVAL_GAME if running else PING_INTERVAL_LOBBY)
                if not player.name:
                    continue
                limit = silent_limit(player)
                if limit > 0 and not player.is_bot and not player.is_referee and \
                        time.monotonic() - player.last_heard > limit:
                    self._close_silent(player, f"nothing heard for {limit:g} s")
                    return
                pid = player.next_ping_id
                player.next_ping_id += 1
                player.pings[pid] = time.monotonic()
                player.send(encode("PING", id=pid))
                room = player.room
                if room and room.state == "lobby" and room.owner is player:
                    self._send_lobby(room)  # refresh everyone's ping, once per room
                if room and room.state == "running" and not player.is_referee:
                    player.send(self._players_line(room))
        except asyncio.CancelledError:
            pass

    def pack(self, build: str) -> ServedPack | None:
        """The signed pack of a build this server hands out, if it has one."""
        if not self.packs_dir or not re.fullmatch(r"[0-9a-f]{8}", build or ""):
            return None
        if build not in self._packs:
            try:
                self._packs[build] = ServedPack.load(self.packs_dir, build)
            except (OSError, ValueError, KeyError) as exc:
                log.warning("pack of build %s unusable: %s", build, exc)
                self._packs[build] = None
        return self._packs[build]

    async def _send_pack(self, line: str, writer: asyncio.StreamWriter) -> None:
        """PACK build=<checksum> [from=<byte>]: PACKINFO, PACKDATA lines of
        base64 and PACKEND; or ERROR."""
        try:
            _, f = decode(line)
        except ProtocolError:
            f = {}
        pack = self.pack(f.get("build", ""))
        if pack is None:
            writer.write(encode("ERROR", code="no_pack",
                                text="This server has no download of that version").encode() + b"\n")
            return
        if self.pack_sends >= MAX_PACK_SENDS:
            writer.write(encode("ERROR", code="busy", text="Too many downloads, try again soon")
                         .encode() + b"\n")
            return
        start_text = f.get("from", "0")
        start = int(start_text) if start_text.isdigit() else 0
        start = min(start - start % PACK_CHUNK, len(pack.blob))
        self.pack_sends += 1
        log.info("sending the pack of build %s (%d bytes, from %d)", pack.build, len(pack.blob), start)
        try:
            writer.write(encode("PACKINFO", build=pack.build, size=len(pack.blob), sig=pack.signature,
                                release=pack.release, **{"from": start}).encode() + b"\n")
            for at in range(start, len(pack.blob), PACK_CHUNK):
                data = base64.b64encode(pack.blob[at:at + PACK_CHUNK]).decode("ascii")
                writer.write(encode("PACKDATA", d=data).encode() + b"\n")
                await writer.drain()
            writer.write(encode("PACKEND", size=len(pack.blob)).encode() + b"\n")
        finally:
            self.pack_sends -= 1

    # --------------------------------------------------------------- messages

    def _error(self, player: Player, code: str, text: str) -> None:
        player.send(encode("ERROR", code=code, text=text))

    def _hello(self, player: Player, line: str) -> bool:
        try:
            verb, f = decode(line)
        except ProtocolError:
            verb, f = "", {}
        if verb != "HELLO":
            self._error(player, "expected_hello", "Send HELLO first")
            return False
        if f.get("proto") != str(PROTOCOL_VERSION):
            self._error(player, "protocol", f"Server speaks protocol {PROTOCOL_VERSION}")
            return False
        if f.get("role") == "referee":
            return self._referee_hello(player, f)
        if f.get("role") == "bot":
            return self._bot_hello(player, f)
        name = f.get("name", "").strip()[:MAX_NAME] or f"Player {player.pid}"
        player.name = name
        player.build = f.get("build", "")
        lang = f.get("lang", "")
        player.lang = lang if _LANG_RE.match(lang) else ""
        if self.build_check is not None and not self.build_check.accepts(player.build):
            log.info("player %d (%r) refused: build %s, this server needs %s", player.pid, name,
                     player.build, self.build_check.checksum)
            refusal = self.build_check.refusal()
            pack = self.pack(self.build_check.checksum)
            if pack is not None:
                # (Games that can download it offer that instead of the web page.)
                refusal["pack"] = str(len(pack.blob))
                refusal["pack_api"] = str(pack.api)
                refusal["pack_engine"] = str(pack.engine)
            player.send(encode("ERROR", **refusal))
            return False
        if self.data_check is not None and not self.data_check.accepts(f.get("data", "")):
            if self.referee_config is None:
                log.info("player %d (%r) refused: Theme Hospital data %s, this server's %s", player.pid,
                         name, f.get("data", ""), self.data_check.data)
                player.send(encode("ERROR", **self.data_check.refusal()))
                return False
            # Another edition (other maps and level settings): this player's
            # game is never built from their own level files; it starts from
            # the referee's game, like a player rejoining (_on_start).
            player.other_data = f.get("data", "")
            log.info("player %d (%r) has Theme Hospital data %s (this server's %s): gets the "
                     "referee's game", player.pid, name, player.other_data, self.data_check.data)
        # (away=1: this server takes AWAY; an older one would answer it with
        # an error.)
        player.send(encode("WELCOME", proto=PROTOCOL_VERSION, id=player.pid,
                           server=SERVER_VERSION, motd=self.motd or None, away=1))
        log.info("player %d is %r, build %s", player.pid, name, player.build)
        return True

    def _check_own_build(self, who: str, build: str) -> None:
        if self.build_check is not None and not self.build_check.accepts(build):
            log.warning("%s runs build %s, but players must have %s (CORSIXTH_MP_BUILD?)", who,
                        build, self.build_check.checksum)

    def _referee_hello(self, player: Player, f: dict[str, str]) -> bool:
        """The room's headless referee connects (started by this server)."""
        room = self.rooms.get(f.get("room", ""))
        if (room is None or room.state != "running" or not room.referee_token or
                not hmac.compare_digest(room.referee_token, f.get("token", ""))):
            self._error(player, "not_referee", "Unknown room or token")
            return False
        player.name, player.build, player.is_referee = "referee", f.get("build", ""), True
        self._check_own_build("referee", player.build)
        if player.build != room.build:
            log.warning("room %r: referee build %s differs from the room's %s; no referee",
                        room.name, player.build, room.build)
            self._error(player, "build_mismatch", "The referee runs another build")
            return False
        player.room, player.peer = room, 0
        room.referee = player
        player.send(encode("WELCOME", proto=PROTOCOL_VERSION, id=player.pid, server=SERVER_VERSION))
        player.send(encode("START", peer=0, **room.start_fields))
        # Catch up: the game started before the referee was there. If
        # everybody loaded a shared save since, the referee loads it too.
        if room.base_save is not None and room.recovery is None:
            step, parts = room.base_save
            player.send(encode("LOAD", step=step, parts=len(parts),
                               peers=",".join(str(p) for p in sorted(room.players)),
                               **self._load_fields(room)))
            for part in parts:
                player.send(encode("SAVEDATA", d=part))
            player.send(encode("LOADEND", step=step))
        for line in room.command_log:
            player.send(line)
        if room.base_save is not None and room.recovery is None:
            player.send(encode("RESUME", step=room.base_save[0]))
        for peer in sorted(room.players):
            if peer in room.last_report:
                player.send(room.last_report[peer])
        for line in room.left_log:
            player.send(line)
        log.info("room %r: referee connected (%d commands to catch up)", room.name,
                 len(room.command_log))
        self._recovery_progress(room)
        return True

    def _dispatch(self, player: Player, line: str) -> None:
        if is_game_line(line):
            self._game_line(player, line)
            return
        try:
            verb, f = decode(line)
        except ProtocolError as exc:
            self._error(player, "bad_message", str(exc))
            return
        handler = getattr(self, "_on_" + verb.lower(), None)
        if handler is None:
            self._error(player, "unknown_verb", verb)
            return
        handler(player, f)

    def _players_line(self, room: Room) -> str:
        """PLAYERS: everybody who played in this running room, for the
        in-game player list: peer, name, average round trip over the last
        RTT_WINDOW seconds (-1: none), on (connected) or left, seconds since
        the server last heard from them, the last step they reported, and
        bot=1 for a bot (standin=1: one playing for the person named; level:
        an easy or hard one, none for a normal one)."""
        now = time.monotonic()
        seats: dict[int, tuple[str, str, int, int, int, Player | None]] = {}
        for peer, name in room.left_names.items():
            seats[peer] = (name, "left", -1, 0, room.left.get(peer, 0), None)
        for peer, pl in room.players.items():
            if pl.is_referee:
                continue
            rtt = pl.recent_rtt(now)
            seats[peer] = (pl.name, "on", -1 if rtt is None else round(rtt),
                           int(now - pl.last_heard), pl.last_step, pl)
        fields: dict[str, object] = {"n": len(seats)}
        for i, peer in enumerate(sorted(seats), start=1):
            name, state, rtt, quiet, step, pl = seats[peer]
            fields.update({f"peer{i}": peer, f"name{i}": name, f"state{i}": state,
                           f"rtt{i}": rtt, f"quiet{i}": quiet, f"step{i}": step,
                           f"bot{i}": 1 if pl is not None and pl.is_bot else None,
                           f"standin{i}": 1 if pl is not None and pl.stand_in else None,
                           f"level{i}": self._shown_level(pl)})
        return encode("PLAYERS", **fields)

    @staticmethod
    def _shown_level(pl: "Player | None") -> str | None:
        """A room's own bot's level for the lists (easy, hard; None for a
        normal one, a person or a bot playing for one)."""
        if pl is None or not pl.is_bot or pl.stand_in or pl.bot_level == "normal":
            return None
        return pl.bot_level

    def _on_pong(self, player: Player, f: dict[str, str]) -> None:
        sent = player.pings.pop(int(f.get("id", "0") or 0), None)
        if sent is not None:
            now = time.monotonic()
            player.rtt_samples.append((now - sent) * 1000)
            del player.rtt_samples[:-20]
            player.rtt_recent.append((now, (now - sent) * 1000))
            player.rtt_recent = [(t, ms) for t, ms in player.rtt_recent if now - t <= RTT_WINDOW]

    def _on_away(self, player: Player, f: dict[str, str]) -> None:
        """AWAY on=1: the player's app is briefly behind another one (a phone);
        on=0: back. Their silence is allowed for AWAY_DROP meanwhile."""
        away = f.get("on") == "1"
        if away != player.away:
            log.info("player %d (%r) %s", player.pid, player.name,
                     "is in another app for a while" if away else "is back")
        player.away = away

    def _on_ping(self, player: Player, f: dict[str, str]) -> None:
        player.send(encode("PONG", id=f.get("id")))

    def _on_list(self, player: Player, f: dict[str, str]) -> None:
        for room in sorted(self.rooms.values(), key=lambda r: r.name.lower()):
            player.send(encode("ROOM", room=room.name,
                               players=sum(1 for p in room.players.values() if not p.assistant_of),
                               max=room.max_players, mode=room.current_mode(), level=room.level,
                               locked=room.password_hash is not None, state=room.state,
                               build_ok=room.build == player.build,
                               places=len(self._free_seats(room)) if room.state == "running" else None,
                               **{"continue": 1 if room.continue_step is not None else None}))
        player.send(encode("ROOMS_END", count=len(self.rooms)))

    def _on_create(self, player: Player, f: dict[str, str]) -> None:
        if player.room:
            self._error(player, "in_room", "Leave your room first")
            return
        name = f.get("room", "").strip()[:MAX_NAME]
        if not name:
            self._error(player, "bad_room", "Room name missing")
            return
        if name in self.rooms:
            self._error(player, "room_exists", "A room with this name exists")
            return
        if len(self.rooms) >= MAX_ROOMS:
            self._error(player, "server_full", "Too many rooms")
            return
        try:
            max_players = min(MAX_PLACES, max(2, int(f.get("max", "2"))))
            level = min(12, max(1, int(f.get("level", "1"))))
            hospitals = min(MAX_PLACES, max(1, int(f.get("hospitals", "4"))))
        except ValueError:
            self._error(player, "bad_room", "max and level must be numbers")
            return
        mode = f.get("mode", "free")
        difficulty = f.get("difficulty", "full")
        speed_control = f.get("speed_control", "any")
        if mode not in MODES or difficulty not in DIFFICULTIES or speed_control not in SPEED_CONTROL:
            self._error(player, "bad_room", "Unknown mode, difficulty or speed control")
            return
        continue_step = None
        seat_names: list[str] = []
        seat_colours: list[int] = []
        seat_teams: list[int] = []
        if f.get("continue") == "1":
            try:
                continue_step = max(0, int(f.get("step", "0")))
            except ValueError:
                self._error(player, "bad_room", "step must be a number")
                return
            seat_names = [n.strip()[:MAX_NAME * 4] for n in f.get("seats", "").split(",") if n.strip()][:MAX_PLACES]
            if mode in HOSPITAL_EACH and seat_names:
                # (A shared hospital is saved under all its players' names.)
                max_players = min(MAX_PLACES, max(2, len(_team_players(seat_names))))
            seat_colours = [int(c) for c in f.get("seat_colours", "").split(",") if c.isdigit()][:MAX_PLACES]
            seat_teams = [int(t) for t in f.get("seat_teams", "").split(",") if t.isdigit()][:MAX_PLACES]
        password = f.get("password", "")
        salt = secrets.token_bytes(16)
        preset = "coop"
        if continue_step is None:
            preset, mode = (mode if mode != "free" else "coop"), "free"
            # A new game has as many places as the level has hospitals.
            # (Tests: CORSIXTH_MP_TEST_EXTRA_PLACES more, players who share
            # a hospital: a watcher beside four bots on a level for four.)
            extra = int(os.environ.get("CORSIXTH_MP_TEST_EXTRA_PLACES", "0") or 0)
            max_players = min(max_players, max(2, hospitals + extra), MAX_PLACES)
        room = Room(name=name, salt=salt,
                    password_hash=_hash_password(password, salt) if password else None,
                    build=player.build, max_players=max_players, mode=mode, preset=preset, level=level,
                    difficulty=difficulty, speed_control=speed_control, owner=player, hospitals=hospitals,
                    continue_step=continue_step, continue_date=f.get("date", "")[:20],
                    seat_names=seat_names, seat_colours=seat_colours, seat_teams=seat_teams)
        # (No mode asked for: a person's new room. The scripted tests ask for
        # one, "coop" keeping everybody on one team.)
        room.spread_teams = continue_step is None and f.get("mode", "free") == "free"
        self.rooms[name] = room
        log.info("room %r created by %r (%s, level %d, %d players)", name, player.name, mode,
                 level, max_players)
        self._add_to_room(player, room)

    def _on_join(self, player: Player, f: dict[str, str]) -> None:
        if player.room:
            self._error(player, "in_room", "Leave your room first")
            return
        room = self.rooms.get(f.get("room", ""))
        if room is None:
            self._error(player, "no_room", "No such room")
        elif not room.check_password(f.get("password", "")):
            self._error(player, "bad_password", "Wrong password")
        elif room.build != player.build:
            self._error(player, "build_mismatch",
                        f"The room runs build {room.build}; you run {player.build}")
        elif room.kicked.get(player.name.lower(), 0.0) > time.monotonic():
            self._error(player, "kicked", "The room's owner removed you from this room a moment ago")
        else:
            # A person in the room under this name whose connection went
            # silent (it died without closing): the newcomer is them, back.
            old = self._silent_namesake(room, player)
            if room.state != "lobby":
                if old is not None and room.referee is not None and room.referee_token:
                    # (Their place at once, as a bot's is taken: the game and
                    # its bots go on.)
                    self._take_seat(player, room, old.peer)
                    self._close_silent(old, f"silent; {player.name!r} is back in room {room.name!r}")
                    return
                self._join_running(player, room, f.get("seat", ""))
            elif old is not None:
                self._add_to_room(player, room, place=old)
            elif room.is_full():
                # People come first (Jan, 2026-11-28): a bot gives its place
                # to a person who joins a full room.
                bot = self._bot_giving_place(room)
                if bot is None:
                    self._error(player, "room_full", "The room is full")
                    return
                log.info("room %r: %r gives its place to %r", room.name, bot.name, player.name)
                self._leave_room(bot, said=f"{bot.name} gives its place to {player.name}")
                self._stop_bot(bot)
                self._add_to_room(player, room)
            else:
                self._add_to_room(player, room)

    @staticmethod
    def _bot_giving_place(room: Room) -> Player | None:
        """The bot of a full room in the lobby that makes way for a person
        who joins: the last that joined (the highest place) of the bots that
        play a hospital of their own; not an assistant (it belongs to its
        person), not one still starting, and none in a continued game (its
        bots play the saved hospitals)."""
        if room.mode != "free":
            return None
        bots = [p for p in room.players.values() if p.is_bot and not p.assistant_of]
        return max(bots, key=lambda p: p.peer, default=None)

    @staticmethod
    def _silent_namesake(room: Room, player: Player) -> Player | None:
        now = time.monotonic()
        for p in room.players.values():
            if p is not player and not p.is_bot and not p.is_referee and \
                    p.name.lower() == player.name.lower() and now - p.last_heard >= RECLAIM_SILENT:
                return p
        return None

    # ----------------------------------------------- a running game's places

    @staticmethod
    def _start_peers(room: Room) -> list[int]:
        return [int(p) for p in str(room.start_fields.get("peers", "")).split(",") if p.isdigit()]

    @staticmethod
    def _assistant_peers(room: Room) -> set[int]:
        """The places of a running game's assistants (START's assists)."""
        return {int(p) for p in str(room.start_fields.get("assists", "")).split(",") if p.isdigit()}

    def _seat_states(self, room: Room) -> list[dict[str, object]]:
        """Each place of a running game (the peers it started with): who has
        it (state on: a person, bot: the room's own bot, standin: a bot for
        the person named, left: nobody), its colour and team, and a bot's
        level (easy, hard; none for a normal one). Not an assistant's: it
        plays its person's hospital, so nobody else may take it (a stranger
        took Jan's assistant's on eu2, 2026-12-19)."""
        def pairs(key: str) -> dict[int, int]:
            out = {}
            for part in str(room.start_fields.get(key, "")).split(","):
                a, _, b = part.partition(":")
                if a.isdigit() and b.isdigit():
                    out[int(a)] = int(b)
            return out
        colours, teams, saved = pairs("colours"), pairs("teams"), pairs("seats")
        pending = {e[2]: e for e in room.bots_pending.values() if e[2] is not None}
        out = []
        assistants = self._assistant_peers(room)
        for peer in self._start_peers(room):
            if peer in assistants:
                continue
            pl = room.players.get(peer)
            level = None
            if pl is not None:
                state = "standin" if pl.stand_in else "bot" if pl.is_bot else "on"
                name, level = pl.name, self._shown_level(pl)
            elif peer in pending:
                state, name = ("standin" if pending[peer][3] else "bot"), pending[peer][0]
                if state == "bot" and pending[peer][4] != "normal":
                    level = pending[peer][4]
            else:
                state, name = "left", room.left_names.get(peer, f"Player {peer}")
            colour, team = colours.get(peer), teams.get(peer)
            index = saved.get(peer)
            if index is not None and colour is None:
                colour = room.seat_colours[index - 1] if index <= len(room.seat_colours) else None
                team = room.seat_teams[index - 1] if index <= len(room.seat_teams) else None
            out.append({"peer": peer, "name": name, "state": state, "colour": colour,
                        "team": team, "level": level})
        return out

    def _free_seats(self, room: Room) -> list[int]:
        """The places of a running game somebody may take (not a person's
        who plays); none without a referee (it gives them the game)."""
        if room.referee is None or not room.referee_token:
            return []
        return [s["peer"] for s in self._seat_states(room) if s["state"] != "on"]  # type: ignore[misc]

    def _join_running(self, player: Player, room: Room, seat: str) -> None:
        """Somebody joins a running game: back in their own place (the name a
        bot plays for, or of a player who left), in the place they chose
        (seat=<peer>: a bot's, or nobody's), or they get the list of places
        (SEATS) to choose from. Everybody then loads the referee's game."""
        if room.referee is None or not room.referee_token:
            self._error(player, "running", "The game has already started")
            return
        states = {int(s["peer"]): s for s in self._seat_states(room)}  # type: ignore[call-overload]
        mine = next((p for p, s in sorted(states.items()) if s["state"] in ("left", "standin")
                     and str(s["name"]).lower() == player.name.lower()), None)
        if mine is None and seat:
            if not seat.isdigit() or int(seat) not in states:
                self._error(player, "no_seat", "No such place")
                return
            if states[int(seat)]["state"] == "on":
                self._error(player, "seat_taken", "Somebody plays that place")
                return
            mine = int(seat)
        if mine is None:
            free = [s for s in states.values() if s["state"] != "on"]
            if not free:
                self._error(player, "room_full", "Every place is played by somebody")
                return
            fields: dict[str, object] = {"room": room.name, "n": len(states)}
            for i, s in enumerate(states.values(), start=1):
                fields.update({f"peer{i}": s["peer"], f"name{i}": s["name"],
                               f"state{i}": s["state"], f"colour{i}": s["colour"],
                               f"team{i}": s["team"], f"level{i}": s["level"]})
            player.send(encode("SEATS", **fields))
            return
        self._take_seat(player, room, mine)

    def _take_seat(self, player: Player, room: Room, peer: int) -> None:
        """`player` (a person, or a bot this server started for the place)
        takes place `peer` of a running game: a bot playing it leaves, and
        the newcomer gets the game's start and then the referee's game."""
        occupant = room.players.get(peer)
        if not player.is_bot and occupant is not None and occupant.is_bot and \
                not occupant.stand_in and peer in room.bot_seats:
            room.seat_bots[peer] = (occupant.name, room.bot_levels.get(peer, "normal"), time.time())
        elif player.is_bot and peer in room.bot_seats:
            room.seat_bots.pop(peer, None)  # (its own bot is back)
        if occupant is not None:
            occupant.replaced = True
            self._leave_room(occupant)
            self._stop_bot(occupant)
        for token, entry in list(room.bots_pending.items()):
            if entry[2] == peer and not (player.is_bot and entry[0] == player.name):
                self._cancel_pending(room, token)
        before = room.left_names.pop(peer, None) or (occupant.name if occupant else "")
        room.left.pop(peer, None)
        nobody = not room.humans()
        if not player.is_bot and peer in room.bot_seats:
            room.bot_seats.discard(peer)  # a person's place from now on
            room.bot_levels.pop(peer, None)
            self._set_bots_field(room)
        player.room, player.peer, player.ready = room, peer, True
        room.players[peer] = player
        if not player.is_bot:
            room.empty_since = room.ended_at = None
            if player.name not in room.humans_seen:
                room.humans_seen.append(player.name)
            if nobody or room.owner not in room.players.values():
                room.owner = player
        if player.is_bot:
            log.info("room %r: bot %r takes place %d", room.name, player.name, peer)
        elif before.lower() == player.name.lower():
            log.info("room %r: %r rejoins as player %d", room.name, player.name, peer)
        else:
            log.info("room %r: %r takes place %d (was %r)", room.name, player.name, peer, before)
        player.send(encode("JOINED", room=room.name, peer=peer, owner=room.owner is player,
                           mode=room.mode, level=room.level, difficulty=room.difficulty,
                           max=room.max_players, standin=1 if player.stand_in else None))
        # The start as it was (hospital order, names), with today's players
        # and speed; the game itself comes with the shared save.
        fields = dict(room.start_fields, speed=room.speed, resume=1,
                      active=",".join(str(p) for p in sorted(room.players)))
        player.send(encode("START", peer=peer, **fields))
        if not player.is_bot:
            back = before.lower() == player.name.lower()
            text = (f"{player.name} is back" if back
                    else f"{player.name} takes over {before}'s place" if before
                    else f"{player.name} joined")
            room.broadcast(encode("CHAT", peer=0, name="server", text=text), exclude=player)
            # The others' games say it aloud and the adviser tells it (Jan,
            # 2026-11-12: as when a player leaves).
            room.broadcast(encode("ARRIVED", peer=peer, name=player.name, back=1 if back else None),
                           exclude=player)
        room.broadcast(self._players_line(room))
        if nobody and not player.is_bot:
            self._revive_bots(room)
        room.rejoin_queue.append(peer)
        self._maybe_start_rejoins(room)

    def _set_bots_field(self, room: Room) -> None:
        """START's bots (the places the room's own bots play) and their
        levels (hard=, easy=: the places of such bots)."""
        for key, peers in (("bots", sorted(room.bot_seats)),
                           ("hard", self._level_seats(room, "hard")),
                           ("easy", self._level_seats(room, "easy"))):
            if peers:
                room.start_fields[key] = ",".join(str(p) for p in peers)
            else:
                room.start_fields.pop(key, None)

    @staticmethod
    def _level_seats(room: Room, level: str) -> list[int]:
        return sorted(p for p in room.bot_seats if room.bot_levels.get(p) == level)

    def _load_fields(self, room: Room) -> dict[str, object]:
        """For LOAD: the places the room's own bots play (their hospitals get
        the hidden bonus) and those a bot plays for a person who left (their
        hospital counts as away), so every game marks the same."""
        return {"bots": ",".join(str(p) for p in sorted(room.bot_seats)),
                "standins": ",".join(str(p) for p, pl in sorted(room.players.items())
                                     if pl.stand_in),
                "hard": ",".join(str(p) for p in self._level_seats(room, "hard")),
                "easy": ",".join(str(p) for p in self._level_seats(room, "easy"))}

    def _spawn_seat_bot(self, room: Room, peer: int, name: str, stand_in: bool) -> str | None:
        """Start a bot for a running game's place (its own bot, or a stand-in
        under the name of the person who left). None: this server cannot."""
        if self.referee_config is None or room.referee is None or room.name not in self.rooms:
            return None
        if any(e[2] == peer for e in room.bots_pending.values()) or peer in room.players:
            return None
        # (A game of its own: it counts as a room.)
        why = self._bots_fit(room, new_game=True)
        if why:
            log.info("room %r: no bot for place %d (%s)", room.name, peer, why)
            return None
        token = secrets.token_hex(16)
        level = "normal" if stand_in else room.bot_levels.get(peer, "normal")
        room.bots_pending[token] = [name, None, peer, stand_in, level, 0]
        log.info("room %r: a bot for place %d (%r%s)", room.name, peer, name,
                 ", for the player who left" if stand_in else "")
        loop = asyncio.get_running_loop()
        loop.create_task(self._spawn_bot(room, token, name, stand_in, level))
        loop.call_later(BOT_START_TIMEOUT, self._bot_timeout, room, token)
        return token

    def _cancel_pending(self, room: Room, token: str) -> None:
        entry = room.bots_pending.pop(token, None)
        room.reviving.discard(token)
        if entry is not None and entry[1] is not None and getattr(entry[1], "returncode", 0) is None:
            try:
                entry[1].terminate()
            except ProcessLookupError:
                pass

    def _stand_in_due(self, room: Room, peer: int, name: str) -> None:
        """A while after a person left: a bot plays their place, if nobody
        took it and somebody still plays."""
        if room.name not in self.rooms or room.state != "running" or peer in room.players:
            return
        if room.left_names.get(peer) != name or not room.humans():
            return
        helper = next((p for p in room.players.values() if p.assistant_of == peer), None)
        if helper is not None:
            # (Their assistant plays on in their hospital; the place waits
            # for them or a newcomer.)
            log.info("room %r: no stand-in for place %d (%r): %r plays on", room.name, peer, name,
                     helper.name)
            return
        self._spawn_place_bot(room, peer, name)

    def _spawn_place_bot(self, room: Room, peer: int, name: str) -> str | None:
        """A bot for a place nobody plays: the room's own bot that played it
        before a newcomer took it and soon left (its name and level again),
        else a stand-in under the name of the person who left (or the room's
        own bot)."""
        own = room.seat_bots.pop(peer, None)
        if own is not None and time.time() - own[2] < BOT_RETURN_WITHIN:
            room.bot_seats.add(peer)
            if own[1] != "normal":
                room.bot_levels[peer] = own[1]
            self._set_bots_field(room)
            token = self._spawn_seat_bot(room, peer, own[0], stand_in=False)
            if token is None:
                room.bot_seats.discard(peer)
                room.bot_levels.pop(peer, None)
                self._set_bots_field(room)
            return token
        return self._spawn_seat_bot(room, peer, name, stand_in=peer not in room.bot_seats)

    def _revive_bots(self, room: Room) -> None:
        """Somebody came back to a running game nobody played: the bots come
        back to the other places (the room's own bots, and a stand-in for each
        person who left); the newcomer's game waits for them (one load)."""
        for peer in self._start_peers(room):
            if peer in room.players:
                continue
            name = room.left_names.get(peer, f"Player {peer}")
            token = self._spawn_place_bot(room, peer, name)
            if token is not None:
                room.reviving.add(token)

    def _maybe_start_rejoins(self, room: Room) -> None:
        """Give the places taken (rejoin_queue) the referee's game: with a
        repair that has not asked for its save yet, else in a repair of their
        own; after the bots of a revived room have joined."""
        if not room.rejoin_queue or room.reviving or room.name not in self.rooms:
            return
        rec = room.recovery
        if rec is not None:
            if rec.only is None and not rec.referee_only and not rec.asked:
                for p in room.rejoin_queue:
                    rec.held[p] = None
                room.rejoin_queue = []
                self._recovery_progress(room)
            return
        newcomers, room.rejoin_queue = list(room.rejoin_queue), []
        step = max([p.last_step for p in room.players.values()] + [0])
        self._start_recovery(room, step, rejoining=newcomers)

    def _room_emptied(self, room: Room, wait: float) -> None:
        """Nobody plays a running game any more: the referee holds it (alone
        it would run on), and the room waits `wait` seconds for somebody."""
        room.empty_since = time.monotonic()
        room.ended_at = time.time()
        room.recovery = None
        room.rejoin_queue = []
        assert room.referee is not None
        room.referee.send(encode("HOLD", step=room.verified_step, why="empty"))
        log.info("room %r: nobody plays; the game waits %d s for somebody to take a place",
                 room.name, wait)
        asyncio.get_running_loop().call_later(wait, self._empty_timeout, room,
                                              room.empty_since)

    def _empty_timeout(self, room: Room, since: float) -> None:
        if room.empty_since == since and self.rooms.get(room.name) is room and not room.humans():
            log.info("room %r: nobody came back", room.name)
            self._stop_bots(room)
            self._close_room(room)

    def _close_room(self, room: Room) -> None:
        self.rooms.pop(room.name, None)
        self._stop_referee(room)
        host, room.bot_host = room.bot_host, None
        if host is not None and host.proc is not None and not host.ended():
            try:
                host.proc.terminate()
            except ProcessLookupError:
                pass
        self._record_game(room)
        if room.referee_token:
            log.info("room %r: referee confirmed steps through %d", room.name, room.verified_step)
        log.info("room %r closed", room.name)

    def _add_to_room(self, player: Player, room: Room, ready: bool = False,
                     place: Player | None = None, helps: Player | None = None) -> None:
        """`player` joins a room waiting in the lobby; place: a person in it
        whose connection went silent, under the same name: their place (peer,
        colour, team and the room if it was theirs) is the newcomer's, and
        the old connection is closed."""
        if place is None:
            peer = room.free_peer()
            assert peer is not None
        else:
            peer = place.peer
            room.players.pop(peer, None)
            place.room = None
            player.colour, player.team = place.colour, place.team
            if room.owner is place:
                room.owner = player
        player.room, player.peer, player.ready = room, peer, ready
        room.players[peer] = player
        if helps is not None:
            # An assistant: its person's hospital and team.
            player.colour, player.team = helps.colour, helps.team
        elif place is None:
            room.seat_newcomer(player)
        player.send(encode("JOINED", room=room.name, peer=peer, owner=room.owner is player,
                           mode=room.current_mode(), free=1 if room.mode == "free" else None,
                           level=room.level, difficulty=room.difficulty,
                           max=room.max_players,
                           date=room.continue_date if room.continue_step is not None else None,
                           bots=1 if self.referee_config is not None else None,
                           **{"continue": 1 if room.continue_step is not None else None}))
        room.broadcast(encode("CHAT", peer=0, name="server",
                              text=f"{player.name} {'joined' if place is None else 'is back'}"),
                       exclude=player)
        self._send_lobby(room)
        if place is not None:
            self._close_silent(place, f"silent; {player.name!r} is back in room {room.name!r}")

    def _on_leave(self, player: Player, f: dict[str, str]) -> None:
        self._leave_room(player)

    def _on_kick(self, player: Player, f: dict[str, str]) -> None:
        """The room owner removes a player (peer=<n>) while the room waits in
        the lobby: they are told (KICKED), back in the room list, and may not
        join this room again for KICK_BLOCK_SECONDS. (Bots: BOT remove=.)"""
        room = player.room
        if room is None or room.owner is not player:
            self._error(player, "not_owner", "Only the room owner removes players")
            return
        if room.state != "lobby":
            return
        peer = f.get("peer", "")
        target = room.players.get(int(peer)) if peer.isdigit() else None
        if target is None or target is player or target.is_bot or target.is_referee:
            self._error(player, "no_player", "No such player")
            return
        log.info("room %r: %r removes %r", room.name, player.name, target.name)
        room.kicked[target.name.lower()] = time.monotonic() + KICK_BLOCK_SECONDS
        target.send(encode("KICKED", room=room.name, by=player.name))
        self._leave_room(target)
        room.broadcast(encode("CHAT", peer=0, name="server",
                              text=f"{target.name} was removed by {player.name}"))

    def _on_ready(self, player: Player, f: dict[str, str]) -> None:
        if player.room and player.room.state == "lobby":
            player.ready = f.get("ready", "1") == "1"
            self._send_lobby(player.room)

    def _on_seat(self, player: Player, f: dict[str, str]) -> None:
        """A free room in the lobby: a player picks their own colour
        (colour=1-8) and/or team (team=1-8); the owner also the bots'
        (peer=<peer>), nobody another person's (the players of 3 December
        2026 kept changing each other's). A hospital never holds rivals: a
        colour somebody has brings their team, and a new team for somebody
        who shares a hospital takes them to a colour of their own (it moves
        nobody else)."""
        room = player.room
        if room is None or room.state != "lobby":
            return
        if room.mode != "free":
            if f.get("hospital", "").isdigit() and not player.is_bot:
                self._choose_saved_seat(player, room, int(f["hospital"]))
                return
            self._error(player, "locked", "A saved game keeps its colours and teams")
            return
        if f.get("swap"):
            self._swap_places(player, room, f["swap"])
            return
        who = player
        if f.get("peer"):
            who = room.players.get(int(f["peer"])) if f["peer"].isdigit() else None
            if who is None or (who is not player and (room.owner is not player or
                                                     not (who.is_bot or OWNER_SEATS_ALL))):
                self._error(player, "not_owner",
                            "You change only your own colour and team (the room owner also the bots')")
                return
        if who.assistant_of:
            self._error(player, "assistant", "An assistant stays in its player's hospital")
            return
        colour = int(f["colour"]) if f.get("colour", "").isdigit() else None
        team = int(f["team"]) if f.get("team", "").isdigit() else None
        if (colour is not None and colour not in COLOURS) or (team is not None and team not in TEAMS) or \
                (colour is None and team is None):
            self._error(player, "bad_seat", "colour and team must be 1 to %d" % MAX_PLACES)
            return
        if colour is not None and colour != who.colour:
            who.colour = colour
            mates = [p for p in room.players.values() if p is not who and p.colour == colour]
            if mates:
                who.team = mates[0].team
        if team is not None and team != who.team:
            mates = [p for p in room.players.values()
                     if p is not who and p.colour == who.colour and p.assistant_of != who.peer]
            if mates:
                taken = {p.colour for p in room.players.values()}
                free = [c for c in COLOURS if c not in taken]
                if not free:
                    self._error(player, "no_colour", "Every colour is taken: pick another hospital's colour")
                    return
                who.colour = free[0]
            who.team = team
        for p in room.players.values():
            if p.assistant_of == who.peer:
                p.colour, p.team = who.colour, who.team
        log.info("room %r: %r has colour %d, team %d (%s)", room.name, who.name, who.colour,
                 who.team, room.current_mode())
        self._send_lobby(room)

    def _swap_places(self, player: Player, room: Room, swap: str) -> None:
        """SEAT swap=<peer>: a person takes a bot's place, its colour (the
        hospital: the hospitals go in colour order) and its team, and the
        bots there take the person's (with their assistant, should they have
        one). Jan, 2026-12-19: alone with bots he was always hospital 1,
        TRIAGE's front; a colour of a bot's shared its hospital instead. Never
        a place a person plays (the players of 3 December 2026 kept changing
        each other's)."""
        if player.is_bot or player.assistant_of:
            self._error(player, "not_person", "Only a person swaps places")
            return
        target = room.players.get(int(swap)) if swap.isdigit() else None
        if target is None or not target.is_bot or target.assistant_of:
            self._error(player, "not_bot", "That player is not a bot")
            return
        if target.colour == player.colour:
            return  # (their hospital already)
        theirs = [p for p in room.players.values() if p.colour == target.colour and not p.assistant_of]
        if any(not p.is_bot for p in theirs):
            self._error(player, "seat_taken", "Somebody plays that place")
            return
        mine = [player] + [p for p in room.players.values() if p.assistant_of == player.peer]
        colour, team = player.colour, player.team
        for p in mine:
            p.colour, p.team = target.colour, target.team
        for p in theirs:
            p.colour, p.team = colour, team
        log.info("room %r: %r takes the place of %r: colour %d, team %d (%s)", room.name, player.name,
                 target.name, player.colour, player.team, room.current_mode())
        self._send_lobby(room)

    def _choose_saved_seat(self, player: Player, room: Room, index: int) -> None:
        """A continued game: a person picks the saved hospital they play
        (SEAT hospital=<n>), one that no other person fills already (as many
        people as its name lists, at least one); a bot there moves on (Argus,
        2026-12-05: a save loaded under another name put him in a hospital
        he could not change)."""
        if not 1 <= index <= len(room.seat_names):
            self._error(player, "bad_seat", "No such hospital in this saved game")
            return
        before = player.chosen_seat
        player.chosen_seat = 0
        seats = self._seats(room)
        room_for = max(1, len([n for n in room.seat_names[index - 1].split(TEAM_NAME_JOIN) if n.strip()]))
        people = [p for p, i in seats.items() if i == index and p != player.peer
                  and not room.players[p].is_bot and not room.players[p].assistant_of]
        if len(people) >= room_for:
            player.chosen_seat = before
            self._error(player, "taken", "Another player has that hospital")
            return
        player.chosen_seat = index
        log.info("room %r: %r picks saved hospital %d (%s)", room.name, player.name, index,
                 room.seat_names[index - 1])
        self._send_lobby(room)

    def _on_chat(self, player: Player, f: dict[str, str]) -> None:
        room = player.room
        if not room:
            return
        text = f.get("text", "")[:200]
        to = f.get("to", "")
        # A bot's small talk (greetings, taunts) is marked, so that each
        # player's game can hide it (MULTIPLAYER > BOT CHAT).
        extra = {"banter": 1} if f.get("banter") == "1" else {}
        # A bot's line goes with its place in bot_chat (line, line2) and its
        # values (v_*, w_*), so that each game shows it in its own language;
        # the text stays English for older games and for other bots.
        extra.update(_chat_line_fields(f))
        # A bot's answer names the player it answers (re=<peer>): that
        # player's game shows it even with its BOT CHAT off (Jan, eu2
        # 2026-12-13: he never saw Agnes's answers). Only from bots.
        re_peer = f.get("re", "")
        if player.is_bot and re_peer.isdigit() and int(re_peer) in room.players:
            extra["re"] = int(re_peer)
        if f.get("team") == "1":
            # A team line (a race of teams; in co-op the allies): the sender's
            # team mates, as the sender's game knows them (to=<peer>,<peer>...),
            # and back to the sender.
            peers = sorted({int(p) for p in to.split(",") if p.isdigit()} & set(room.players)
                           - {player.peer})
            if not peers:
                return
            line = encode("CHAT", peer=player.peer, name=player.name, text=text,
                          to=",".join(map(str, peers)), team=1, **extra)
            for p in peers:
                room.players[p].send(line)
            player.send(line)
            return
        if to:
            # A private line: only those players (a bot may name several,
            # "3,5"), and the sender sees it sent. Nobody of them here any
            # more: dropped (it went to everybody: Jan got Bot Clive's
            # research note meant for matroftt after he left, eu2).
            peers = sorted({int(p) for p in to.split(",") if p.isdigit()} & set(room.players))
            if not peers:
                return
            for p in peers:
                line = encode("CHAT", peer=player.peer, name=player.name, text=text, to=p, **extra)
                room.players[p].send(line)
                if p != player.peer:
                    player.send(line)
            return
        room.broadcast(encode("CHAT", peer=player.peer, name=player.name, text=text, **extra))

    # ------------------------------------------------------------------ bots

    @staticmethod
    def _room_bots(room: Room) -> int:
        return len(room.bots_pending) + sum(1 for p in room.players.values() if p.is_bot)

    def _in_shared_game(self, room: Room) -> bool:
        """Would a new bot of this room join its bots' shared game (one is
        running or starting), rather than start a game?"""
        return self.shared_bots and room.state == "lobby" and self._room_bots(room) > 0

    def _bots_fit(self, room: Room, new_game: bool) -> str | None:
        """None if this server can run one more bot for `room`, else why not
        (the player sees it). `new_game`: the bot needs a game of its own (the
        room's first, or a bot for a running game's place) rather than a turn in
        the room's shared game. See MAX_BOTS and BOT_CPU_MAX."""
        if sum(self._room_bots(r) for r in self.rooms.values()) >= self.max_bots:
            return "This server runs as many bots as it can"
        now = time.time()
        cores_due, mb_due = BOT_CORES, float(BOT_MB)
        if new_game:
            cores_due, mb_due = cores_due + BOT_ROOM_CORES, mb_due + BOT_ROOM_MB
        for r in self.rooms.values():
            n = self._room_bots(r)
            if not n:
                continue
            # (Not playing yet, or so lately that the load does not show it.)
            if r.state == "lobby" or (r.started_at or 0) > now - BOT_LOAD_LAG:
                cores_due += BOT_ROOM_CORES + BOT_CORES * n
            if r.state == "lobby":
                mb_due += BOT_ROOM_MB + BOT_MB * n
        cap = self.capacity()
        cores, busy, free = cap.get("cores") or 1, cap.get("busy"), cap.get("free_mb")
        if busy is not None and busy + cores_due > cores * self.bot_cpu_max / 100:
            log.info("room %r: no more bots: %.2f cores busy and %.2f to come, of %d (at most %d%%)",
                     room.name, busy, cores_due, cores, self.bot_cpu_max)
            return "This server is too busy for more bots right now"
        if free is not None and free - mb_due < self.bot_mem_spare_mb:
            log.info("room %r: no more bots: %d MB free and %d MB to come (%d MB kept free)",
                     room.name, free, mb_due, self.bot_mem_spare_mb)
            return "This server has no memory to spare for more bots right now"
        return None

    def _bot_name(self, room: Room, assistant: bool = False) -> str:
        """A name for a new bot: in a continued game the first saved
        hospital nobody has taken (the bot plays it), else the next free one
        of BOT_NAMES. An assistant never takes a saved player's name: it
        plays its person's hospital, and the player of that name may still
        come (a saved game continued, 2026-11-29)."""
        taken = {p.name.lower() for p in room.players.values()}
        taken |= {entry[0].lower() for entry in room.bots_pending.values()}
        saved = _team_players(room.seat_names)
        taken |= {name.lower() for name in saved} if assistant else set()
        for name in ([] if assistant else list(saved)) + list(BOT_NAMES):
            if name.lower() not in taken:
                return name
        n = 1
        while f"bot {n}" in taken:
            n += 1
        return f"Bot {n}"

    def _on_bot(self, player: Player, f: dict[str, str]) -> None:
        """The room owner adds a bot (add=1) or takes one away (remove=<peer>)
        while the room waits in the lobby; anybody adds an assistant to their
        own hospital (assist=<their peer>; the owner to anybody's) or takes
        theirs away."""
        room = player.room
        if room is not None and room.state == "lobby" and (f.get("assist") or f.get("remove")):
            if self._assistant_request(player, room, f):
                return
        if room is None or room.owner is not player:
            self._error(player, "not_owner", "Only the room owner adds bots")
            return
        if room.state != "lobby":
            return
        if f.get("level") and f.get("peer"):
            # A bot's level (BOT_LEVELS).
            bot = room.players.get(int(f["peer"])) if f["peer"].isdigit() else None
            if bot is None or not bot.is_bot or f["level"] not in BOT_LEVELS:
                self._error(player, "not_bot", "That player is not a bot")
                return
            bot.bot_level = f["level"]
            log.info("room %r: %r is a%s %s bot", room.name, bot.name,
                     "n" if bot.bot_level == "easy" else "", bot.bot_level)
            self._send_lobby(room)
            return
        if f.get("remove"):
            bot = room.players.get(int(f["remove"])) if f["remove"].isdigit() else None
            if bot is None or not bot.is_bot:
                self._error(player, "not_bot", "That player is not a bot")
                return
            log.info("room %r: %r takes %r away", room.name, player.name, bot.name)
            self._stop_bot(bot)
            return
        if self.referee_config is None:
            self._error(player, "no_bots", "This server cannot run bots")
            return
        if room.is_full():
            self._error(player, "room_full", "The room is full")
            return
        why = self._bots_fit(room, new_game=not self._in_shared_game(room))
        if why:
            self._error(player, "too_many_bots", why)
            return
        name = self._bot_name(room)
        token = secrets.token_hex(16)
        level = f.get("level") if f.get("level") in BOT_LEVELS else BOT_DEFAULT_LEVEL
        room.bots_pending[token] = [name, None, None, False, level, 0]
        log.info("room %r: %r adds %r", room.name, player.name, name)
        loop = asyncio.get_running_loop()
        loop.create_task(self._spawn_bot(room, token, name, False, level))
        loop.call_later(BOT_START_TIMEOUT, self._bot_timeout, room, token)
        self._send_lobby(room)

    def _assistant_request(self, player: Player, room: Room, f: dict[str, str]) -> bool:
        """BOT assist=<peer>: an assistant bot for that person's hospital (a
        person for their own, the owner for anybody's), one each, in a new
        game; BOT remove=<peer> of an assistant by the person it helps. True
        if handled here."""
        if f.get("remove"):
            bot = room.players.get(int(f["remove"])) if f["remove"].isdigit() else None
            if bot is None or not bot.is_bot or not bot.assistant_of or room.owner is player:
                return False  # (the owner's way: _on_bot)
            if bot.assistant_of != player.peer:
                self._error(player, "not_owner", "Only the room owner takes other players' bots away")
                return True
            log.info("room %r: %r sends their assistant %r away", room.name, player.name, bot.name)
            self._stop_bot(bot)
            return True
        target = room.players.get(int(f["assist"])) if f["assist"].isdigit() else None
        if target is None or target.is_bot or target.is_referee:
            self._error(player, "not_person", "An assistant helps a person")
            return True
        if target is not player and room.owner is not player:
            self._error(player, "not_owner", "Only the room owner adds assistants for others")
            return True
        # (A saved game too: an assistant takes no place, it plays its
        # person's saved hospital. Argus, 2026-11-28.)
        if self.referee_config is None:
            self._error(player, "no_bots", "This server cannot run bots")
            return True
        if any(p.assistant_of == target.peer for p in room.players.values()) or \
                any(_assists(e) == target.peer for e in room.bots_pending.values()):
            self._error(player, "has_assistant", f"{target.name} has an assistant already")
            return True
        if room.total() >= MAX_PEERS:
            self._error(player, "room_full", "The game has as many players as it can")
            return True
        why = self._bots_fit(room, new_game=not self._in_shared_game(room))
        if why:
            self._error(player, "too_many_bots", why)
            return True
        name = self._bot_name(room, assistant=True)
        token = secrets.token_hex(16)
        room.bots_pending[token] = [name, None, None, False, BOT_DEFAULT_LEVEL, target.peer]
        log.info("room %r: %r adds %r to help %r", room.name, player.name, name, target.name)
        loop = asyncio.get_running_loop()
        loop.create_task(self._spawn_bot(room, token, name, False, BOT_DEFAULT_LEVEL))
        loop.call_later(BOT_START_TIMEOUT, self._bot_timeout, room, token)
        self._send_lobby(room)
        return True

    async def _spawn_bot(self, room: Room, token: str, name: str, stand_in: bool = False,
                         level: str = "normal") -> None:
        if self.shared_bots and not stand_in and room.state == "lobby":
            await self._spawn_shared_bot(room, token, name, level)
            return
        try:
            proc = await start_bot(self.referee_config, self.port, room.name, token, name,
                                   room.current_mode(), stand_in=stand_in, level=level)
        except OSError as exc:
            log.warning("room %r: cannot start %r: %s", room.name, name, exc)
            if token in room.bots_pending:
                self._bot_failed(room, token)
            return
        entry = room.bots_pending.get(token)
        if entry is not None:
            entry[1] = proc
            return
        # Taken away, or the room closed, while it started; or it has joined
        # already (its connection keeps the process).
        bot = next((p for p in room.players.values() if p.is_bot and p.name == name), None)
        if bot is not None and bot.bot_proc is None:
            bot.bot_proc = proc
        elif proc is not None and getattr(proc, "returncode", 0) is None:
            proc.terminate()

    async def _spawn_shared_bot(self, room: Room, token: str, name: str, level: str) -> None:
        """A bot for a room in the lobby: into the room's shared bot game
        (bot_host.lua), started with its first bot."""
        assert self.referee_config is not None
        host = room.bot_host
        if host is not None and not host.ended():
            host.add(token, name, level)
        else:
            host_token = secrets.token_hex(16)
            work = bots_workdir(self.referee_config, room.name, host_token)
            host = room.bot_host = BotHost(token=host_token, control=work / "bots.txt")
            try:
                work.mkdir(parents=True, exist_ok=True)
                host.add(token, name, level)
                host.proc = await start_bot_host(self.referee_config, self.port, room.name, host_token,
                                                 str(host.control), room.current_mode())
            except OSError as exc:
                log.warning("room %r: cannot start the bots' game: %s", room.name, exc)
                if room.bot_host is host:
                    room.bot_host = None
                for t, entry in list(room.bots_pending.items()):
                    if t == token or isinstance(entry[1], SharedBotProc) and entry[1].host is host:
                        self._bot_failed(room, t)
                return
            log.info("room %r: one game for its bots (pid %s)", room.name,
                     getattr(host.proc, "pid", "?"))
        proc = SharedBotProc(host)
        entry = room.bots_pending.get(token)
        if entry is not None:
            entry[1] = proc
            return
        bot = next((p for p in room.players.values() if p.is_bot and p.name == name), None)
        if bot is not None and bot.bot_proc is None:
            bot.bot_proc = proc

    def _bot_timeout(self, room: Room, token: str) -> None:
        if token in room.bots_pending:
            self._bot_failed(room, token)

    def _bot_failed(self, room: Room, token: str) -> None:
        name, proc, peer = room.bots_pending.pop(token)[:3]
        room.reviving.discard(token)
        if proc is not None and getattr(proc, "returncode", 0) is None:
            try:
                proc.terminate()
            except ProcessLookupError:
                pass
        log.warning("room %r: %r did not join", room.name, name)
        if peer is None:
            room.broadcast(encode("CHAT", peer=0, name="server", text=f"{name} could not start"))
        self._send_lobby(room)
        self._maybe_start_rejoins(room)

    def _bot_hello(self, player: Player, f: dict[str, str]) -> bool:
        """A bot this server started joins its room."""
        room = self.rooms.get(f.get("room", ""))
        token = f.get("token", "")
        entry = room.bots_pending.get(token) if room is not None else None
        if room is None or entry is None or \
                room.state != ("lobby" if entry[2] is None else "running"):
            self._error(player, "not_bot", "Unknown room or token")
            return False
        name, proc, peer, stand_in, level = room.bots_pending.pop(token)[:5]
        assists = _assists(entry)
        room.reviving.discard(token)
        player.name, player.build, player.is_bot, player.bot_proc = name, f.get("build", ""), True, proc
        player.stand_in, player.bot_level = stand_in, level
        person = room.players.get(assists) if assists else None
        if assists and (person is None or person.is_bot):
            # (Its person left while it started.)
            self._error(player, "not_bot", "The player it would help has left")
            self._send_lobby(room)
            return False
        player.assistant_of = assists
        self._check_own_build(name, player.build)
        if player.build != room.build:
            log.warning("room %r: %r runs build %s, the room %s", room.name, name, player.build,
                        room.build)
            self._error(player, "build_mismatch", "The bot runs another build")
            room.broadcast(encode("CHAT", peer=0, name="server",
                                  text=f"{name} could not join: this server's bots run another build"))
            self._send_lobby(room)
            return False
        player.send(encode("WELCOME", proto=PROTOCOL_VERSION, id=player.pid, server=SERVER_VERSION))
        log.info("player %d is %r (a bot), build %s", player.pid, name, player.build)
        if peer is not None:
            # A place of a running game (somebody took it meanwhile: no).
            if peer in room.players or room.empty_since is not None:
                self._error(player, "seat_taken", "Somebody plays that place")
                self._maybe_start_rejoins(room)
                return False
            self._take_seat(player, room, peer)
            return True
        self._add_to_room(player, room, ready=True, helps=person)
        return True

    def _on_ask(self, player: Player, f: dict[str, str]) -> None:
        """A bot asks for advice (advisor.py): kind=plan or kind=rescue (a failing
        hospital; text = its hospital's report, menu = its projects, comma-separated) or kind=chat (text =
        its hospital in brief, lines = the chat so far, newline-separated,
        rival=1 in a race; a team mate's bot adds menu, and may get a wish).
        The answer comes back as ANSWER id=... with actions
        ("action:weight,..."), price, note, or text (and wish); or error=..."""
        if not player.is_bot:
            self._error(player, "not_bot", "Only bots ask for advice")
            return
        qid, kind = f.get("id", ""), f.get("kind", "")
        # (An easy bot plays without the language model.)
        if self.advisor is None or not self.advisor.enabled or player.bot_level == "easy":
            player.send(encode("ANSWER", id=qid, error="off"))
            return
        now = time.monotonic()
        if kind not in ASK_INTERVAL or now - player.last_ask.get(kind, -1e9) < ASK_INTERVAL[kind]:
            player.send(encode("ANSWER", id=qid, error="busy"))
            return
        player.last_ask[kind] = now
        asyncio.get_running_loop().create_task(self._answer(player, qid, kind, f))

    def _note_language(self, bot: Player) -> str | None:
        """The language a bot's note to its team is written in: that of the
        people on its team (in its hospital, or its allies), when they all
        play in one language the notes can be written in; else English."""
        room = bot.room
        if not room:
            return None
        langs = {p.lang for p in room.players.values()
                 if not p.is_bot and not p.is_referee and p.team == bot.team and p.team}
        if len(langs) != 1:
            return None
        return NOTE_LANGUAGES.get(langs.pop())

    async def _answer(self, player: Player, qid: str, kind: str, f: dict[str, str]) -> None:
        advisor = self.advisor
        assert advisor is not None
        try:
            if kind in ("plan", "rescue"):
                menu = [m for m in f.get("menu", "").split(",") if m]
                ask = advisor.rescue if kind == "rescue" else advisor.plan
                plan = await ask(f.get("text", ""), menu, language=self._note_language(player))
                if plan is None:
                    player.send(encode("ANSWER", id=qid, error="none"))
                    return
                actions = ",".join(f"{a}:{w}" for a, w in plan["actions"])
                player.send(encode("ANSWER", id=qid, actions=actions, note=plan["note"] or None))
            elif f.get("menu") and f.get("rival") != "1":
                # A team mate's bot: it may also do what it was asked (wish).
                lines = [line for line in f.get("lines", "").split("\n") if line]
                menu = [m for m in f.get("menu", "").split(",") if m]
                answer = await advisor.team_chat(player.name, f.get("text", ""), lines, menu)
                if answer is None:
                    player.send(encode("ANSWER", id=qid, error="none"))
                    return
                player.send(encode("ANSWER", id=qid, text=answer["text"],
                                   wish=",".join(answer["wishes"]) or None,
                                   leave=",".join(answer["leave"]) or None,
                                   give=answer["give"], plot=answer["plot"]))
            else:
                lines = [line for line in f.get("lines", "").split("\n") if line]
                text = await advisor.chat(player.name, f.get("rival") == "1", f.get("text", ""), lines)
                if text is None:
                    player.send(encode("ANSWER", id=qid, error="none"))
                    return
                player.send(encode("ANSWER", id=qid, text=text))
        except Exception:  # noqa: BLE001 (a failed answer must not stop the server)
            log.exception("advice for %r failed", player.name)
            player.send(encode("ANSWER", id=qid, error="failed"))

    def _send_lobby(self, room: Room) -> None:
        if room.state != "lobby":
            return
        p = room.current_pacing()
        room.show_saved_seats()
        for peer, pl in sorted(room.players.items()):
            room.broadcast(encode("PLAYER", peer=peer, name=pl.name, ready=pl.ready,
                                  rtt=round(pl.rtt), owner=room.owner is pl,
                                  bot=1 if pl.is_bot else None, colour=pl.colour or None,
                                  level=pl.bot_level if pl.is_bot and pl.bot_level != "normal" else None,
                                  team=pl.team or None, assists=pl.assistant_of or None,
                                  seat=pl.saved_seat or None))
        room.broadcast(encode("LOBBY", room=room.name, count=len(room.players),
                              starting=len(room.bots_pending) or None,
                              assistants=room.assistants() or None, open=room.open_places(),
                              assisted=",".join(str(p) for p in room.assisted()) or None,
                              max=room.max_players, mode=room.current_mode(),
                              free=1 if room.mode == "free" else None, level=room.level,
                              delay=p.delay, speed=p.max_speed, one_way=p.one_way_ms,
                              latency=p.command_latency_ms.get(pacing.TARGET_SPEED),
                              **option_fields(room.options), **room.saved_seat_fields()))

    def _on_option(self, player: Player, f: dict[str, str]) -> None:
        """The room owner sets game options in the lobby: <name>=<value>
        (GAME_OPTIONS)."""
        room = player.room
        if room is None or room.owner is not player:
            self._error(player, "not_owner", "Only the room owner sets the options")
            return
        if room.state != "lobby":
            return
        for name, values in GAME_OPTIONS.items():
            if f.get(name) in values:
                if f[name] == values[0]:
                    room.options.pop(name, None)
                else:
                    room.options[name] = f[name]
                log.info("room %r: %s=%s", room.name, name, f[name])
        self._send_lobby(room)

    def _on_start(self, player: Player, f: dict[str, str]) -> None:
        room = player.room
        if room is None or room.owner is not player:
            self._error(player, "not_owner", "Only the room owner can start")
            return
        if room.state != "lobby":
            return
        if len(room.players) + len(room.bots_pending) < 2:
            self._error(player, "not_enough", "Wait for another player")
            return
        not_ready = [p.name for p in room.players.values() if not p.ready and p is not player]
        not_ready += [entry[0] for entry in room.bots_pending.values()]
        if not_ready:
            self._error(player, "not_ready", "Not ready: " + ", ".join(not_ready))
            return
        free = room.mode == "free"
        room.mode = room.current_mode()
        room.state = "running"
        room.pace = room.current_pacing()
        room.speed = pacing.start_speed(room.pace.max_speed, START_SPEED)
        if room.options.get("slowstart") == "1":
            # (The game itself keeps the slow start and changes the speed:
            # the players' set_speed commands are what the room hears.)
            room.speed = pacing.SPEED_NAMES[0]
        room.seed = random.SystemRandom().randrange(1, 2**31 - 1)
        peers = ",".join(str(n) for n in sorted(room.players))
        log.info("room %r starts: seed %d, delay %d, max speed %s, peers %s", room.name,
                 room.seed, room.pace.delay, room.pace.max_speed, peers)
        room.started_at = time.time()
        room.humans_seen = [p.name for _, p in sorted(room.players.items()) if not p.is_bot]
        room.bots_seen = [p.name for _, p in sorted(room.players.items()) if p.is_bot]
        room.start_fields = dict(peers=peers, seed=room.seed, level=room.level,
                                 difficulty=room.difficulty, mode=room.mode,
                                 delay=room.pace.delay, max_speed=room.pace.max_speed,
                                 speed=room.speed, speed_control=room.speed_control,
                                 names=",".join(room.players[n].name.replace(",", " ")
                                                for n in sorted(room.players)),
                                 **DEFAULT_SETTINGS)
        # The bots (computer players): a hospital only they play gets a hidden
        # monthly bonus (World:onEndMonth); every peer, the referee too, needs
        # to know which.
        room.bot_seats = {n for n, p in room.players.items() if p.is_bot}
        room.bot_levels = {n: p.bot_level for n, p in room.players.items()
                           if p.is_bot and p.bot_level != "normal"}
        self._set_bots_field(room)
        # Assistants: their person's hospital is named after the person only
        # (MultiplayerLobby:_onSTART; "JANBA", not "JANBA + BOT DORA", which
        # did not fit the Players window. Jan, 2026-11-28).
        assists = sorted(n for n, p in room.players.items() if p.assistant_of)
        if assists:
            room.start_fields["assists"] = ",".join(str(n) for n in assists)
        for name, value in option_fields(room.options).items():
            room.start_fields[name] = value
        if free:
            # Every peer works out the hospitals and teams from these
            # (MultiplayerLobby:_beginGame).
            room.start_fields["colours"] = ",".join(
                f"{n}:{room.players[n].colour}" for n in sorted(room.players))
            room.start_fields["teams"] = ",".join(
                f"{n}:{room.players[n].team}" for n in sorted(room.players))
        if room.continue_step is not None:
            # A saved game: nobody loads the level; the host sends the save,
            # and everybody loads it like after a desync repair.
            room.start_fields["resume"] = 1
            if room.mode in HOSPITAL_EACH:
                room.start_fields["seats"] = ",".join(
                    f"{p}:{i}" for p, i in sorted(self._seats(room).items()))
        # Players with another edition's level files (Player.other_data) load
        # no level: everybody holds at the start until the referee's game is
        # there, and all load it (a saved game is loaded by everybody anyway).
        fresh = [] if room.continue_step is not None or self.referee_config is None else \
            [peer for peer, pl in sorted(room.players.items()) if pl.other_data]
        for peer, pl in room.players.items():
            pl.last_step = room.continue_step or 0
            fields = dict(room.start_fields, resume=1) if peer in fresh else room.start_fields
            pl.send(encode("START", peer=peer, **fields))
        room.broadcast(self._players_line(room))  # the player list from the start
        if fresh:
            log.info("room %r: player(s) %s start from the referee's game (other Theme Hospital "
                     "data)", room.name, ",".join(map(str, fresh)))
            self._start_recovery(room, 0, rejoining=fresh)
            room.recovery.start = True
        if room.continue_step is not None:
            rec = room.recovery = Recovery(step=room.continue_step, asked=True, saver=room.owner)
            rec.held = {p: None for p in room.players}
            asyncio.get_running_loop().call_later(RECOVERY_TIMEOUT, self._recovery_timeout,
                                                  room, rec)
        if self.referee_config is not None:
            room.referee_token = secrets.token_hex(16)
            asyncio.get_running_loop().create_task(self._spawn_referee(room))

    @staticmethod
    def _seats(room: Room) -> dict[int, int]:
        """A saved game with several hospitals: peer -> hospital (1-based).
        A person who picked a hospital sits there (Room.chosen_seat; Argus,
        2026-12-05); then a player sits in the hospital whose name lists
        theirs ("ANN + BEN") while it has room for them (as many as its name
        lists); anybody else gets the hospital with the fewest players; an
        assistant its person's."""
        teams = [[n.strip().upper() for n in seat.split(TEAM_NAME_JOIN)] for seat in room.seat_names]
        seats: dict[int, int] = {}
        helpers = {peer for peer, p in room.players.items() if getattr(p, "assistant_of", 0)}
        for peer in sorted(room.players):
            chosen = getattr(room.players[peer], "chosen_seat", 0)
            if peer not in helpers and 1 <= chosen <= len(teams):
                seats[peer] = chosen
        for peer in sorted(room.players):
            if peer in helpers or peer in seats:
                continue
            name = room.players[peer].name.upper()
            for i, members in enumerate(teams, 1):
                if name in members and sum(1 for s in seats.values() if s == i) < max(1, len(members)):
                    seats[peer] = i
                    break
        count = max(len(teams), 2)
        for peer in sorted(room.players):
            if peer not in seats and peer not in helpers:
                sizes = {i: sum(1 for s in seats.values() if s == i) for i in range(1, count + 1)}
                seats[peer] = min(sizes, key=lambda i: (sizes[i], i))
        for peer in sorted(helpers):
            person = room.players[peer].assistant_of
            seats[peer] = seats.get(person) or min(seats.values(), default=1)
        return seats

    async def _spawn_referee(self, room: Room) -> None:
        try:
            room.referee_proc = await start_referee(self.referee_config, self.port,
                                                    room.name, room.referee_token)
        except OSError as exc:
            log.warning("room %r: cannot start the referee: %s", room.name, exc)
            room.referee_token = ""
            if room.recovery is not None:
                self._recovery_failed(room)

    def _on_speed(self, player: Player, f: dict[str, str]) -> None:
        room = player.room
        if room is None or room.state != "running" or room.pace is None:
            return
        speed = f.get("speed", "")
        if speed != "Pause" and speed not in pacing.SPEED_NAMES:
            self._error(player, "bad_speed", f"Unknown speed {speed}")
            return
        if speed != "Pause" and pacing.speed_rank(speed) > pacing.speed_rank(room.pace.max_speed):
            self._error(player, "too_fast", f"The connection allows up to {room.pace.max_speed}")
            return
        if room.speed_control == "owner" and room.owner is not player:
            self._error(player, "not_owner", "Only the room owner changes the speed")
            return
        room.speed = speed
        room.broadcast(encode("SPEED", peer=player.peer, speed=speed, name=player.name))

    def _on_show(self, player: Player, f: dict[str, str]) -> None:
        """Cosmetic information for the other players (e.g. a room outline
        being drawn). Not part of the lockstep; relayed as it is."""
        room = player.room
        if room is None or room.state != "running":
            return
        fields = {k: v for k, v in f.items() if k != "peer"}
        room.broadcast(encode("SHOW", peer=player.peer, **fields), exclude=player)

    def _on_diag(self, player: Player, f: dict[str, str]) -> None:
        """A player's game state after a desync, for comparing the games in
        this log. Limited per player."""
        room = player.room
        text = f.get("text", "")
        step = f.get("step", "?")
        if step != player.diag_step:  # another desync
            player.diag_step, player.diag_bytes = step, 0
        player.diag_bytes += len(text)
        player.diag_total += len(text)
        if room is None or player.diag_bytes > MAX_DIAG_BYTES or player.diag_total > MAX_DIAG_TOTAL:
            return
        log.warning("room %r: state of %r (player %d) at step %s, part %s: %s", room.name,
                    player.name, player.peer, f.get("step", "?"), f.get("part", "?"), text)

    def _game_line(self, player: Player, line: str) -> None:
        room = player.room
        if room is None or room.state != "running":
            return
        if player.is_referee:
            # The referee only reports; its lines never reach the players.
            report = parse_step_report(line) if line.startswith("S ") else None
            if report is not None and report[0] == 0:
                self._referee_fingerprint(room, report[1], report[2])
            return
        if line.startswith("S "):
            report = parse_step_report(line)
            if report is None or report[0] != player.peer:
                self._error(player, "bad_report", "Step report for another peer")
                return
            _, step, fp = report
            player.last_step = step
            room.last_report[player.peer] = line
            self._record_fingerprint(room, player.peer, step, fp)
        elif command_peer(line) != player.peer:
            self._error(player, "bad_command", "Command for another peer")
            return
        elif room.referee_token:
            room.command_log_bytes += len(line)
            if room.command_log_bytes > MAX_COMMAND_LOG:
                log.warning("room %r: command log full; no more referee", room.name)
                room.referee_token = ""
                room.command_log.clear()
            else:
                room.command_log.append(line)
        if line.startswith("C ") and "kind=set_speed" in line:
            self._note_speed(room, line)
        room.broadcast(line, exclude=player, referee=True)

    @staticmethod
    def _note_speed(room: Room, line: str) -> None:
        """The players change speed with a set_speed command (every game
        switches at the same step); the room remembers it for rejoining."""
        try:
            _, f = decode(line)
        except ProtocolError:
            return
        speed = f.get("speed", "")
        if speed == "Pause" or speed in pacing.SPEED_NAMES:
            room.speed = speed

    def _record_fingerprint(self, room: Room, peer: int, step: int, fp: str) -> None:
        rec = room.recovery
        if room.desync_step is not None or (rec is not None and not rec.referee_only):
            return
        if step < room.compare_from:
            return  # (a step run again after a quorum repair: compared before)
        fps = room.fingerprints.setdefault(step, {})
        fps[peer] = fp
        active = set(room.players)
        if active <= set(fps):
            values = {fps[p] for p in active}
            del room.fingerprints[step]
            if len(values) > 1:
                log.warning("room %r: desync at step %d: %s", room.name, step,
                            {p: fps[p] for p in sorted(active)})
                if rec is not None:
                    # (Repairing the referee meanwhile: the players come first.)
                    room.recovery = None
                quorum = self._quorum(fps, active) if room.referee_token else None
                if quorum is not None and any(
                        0 <= step - room.quorum_repaired.get(p, -QUORUM_AGAIN_STEPS - 1) <= QUORUM_AGAIN_STEPS
                        for p in quorum[1]):
                    log.warning("room %r: %s repaired alone lately and differs again at step %d: "
                                "repairing everybody", room.name,
                                ", ".join(room.players[p].name for p in quorum[1] if p in room.players), step)
                    quorum = None
                if quorum is not None:
                    self._quorum_repair(room, step, *quorum)
                else:
                    self._desync(room, step)
            elif room.referee_token:
                # All players agree; the referee checks them too.
                self._check_with_referee(room, step, values.pop(), None)

    @staticmethod
    def _quorum(fps: dict[int, str], active: set[int]) -> tuple[str, list[int]] | None:
        """The fingerprint most players agree on and the players that differ,
        if at least two players and more than half of them agree."""
        counts: dict[str, int] = {}
        for p in sorted(active):
            counts[fps[p]] = counts.get(fps[p], 0) + 1
        best = max(counts.values())
        winners = [v for v, n in counts.items() if n == best]
        if best < 2 or best * 2 <= len(active) or len(winners) != 1:
            return None
        return winners[0], sorted(p for p in active if fps[p] != winners[0])
    def _referee_fingerprint(self, room: Room, step: int, fp: str) -> None:
        rec = room.recovery
        if rec is not None and rec.waiting_referee:
            if step == rec.step:
                # The quorum's word against the referee's.
                if fp == rec.quorum_fp:
                    self._start_partial(room, rec)
                else:
                    log.warning("room %r: the referee differs from the quorum at step %d too",
                                room.name, step)
                    room.recovery = None
                    self._desync(room, rec.step)
            return
        if room.desync_step is not None:
            return
        if rec is not None and (rec.only is None or rec.waiting_referee):
            return  # (repairing the referee or everybody: what it says until then is wrong)
        # (A quorum repair of players: the referee is right, its word is
        # kept for the steps the players report once repaired.)
        self._check_with_referee(room, step, None, fp)

    def _check_with_referee(self, room: Room, step: int, players_fp: str | None,
                            referee_fp: str | None) -> None:
        """Compare the players' agreed fingerprint for `step` with the
        referee's, whichever arrives second."""
        if players_fp is not None:
            referee_fp = room.referee_fps.pop(step, None)
            if referee_fp is None:
                room.agreed[step] = players_fp
                # A referee that never comes must not make this grow forever.
                while len(room.agreed) > 20000:
                    room.agreed.pop(min(room.agreed))
                return
        else:
            players_fp = room.agreed.pop(step, None)
            if players_fp is None:
                room.referee_fps[step] = referee_fp
                while len(room.referee_fps) > 20000:
                    room.referee_fps.pop(min(room.referee_fps))
                return
        if players_fp == referee_fp:
            room.verified_step = max(room.verified_step, step)
            return
        log.warning("room %r: the players differ from the referee at step %d: players %s, "
                    "referee %s", room.name, step, players_fp, referee_fp)
        if len(room.players) >= 2 and room.recovery is None:
            # Every player agrees (a quorum): only the referee is wrong.
            self._repair_referee(room, step)
            return
        self._desync(room, step)

    # ------------------------------------------------------------ recovery

    def _desync(self, room: Room, step: int) -> None:
        """The games differ at `step`: repair them from the referee's game if
        there is one, otherwise tell everybody it is over."""
        if room.recovery is not None:
            return
        # A referee still starting counts: it catches up, then saves.
        if room.referee_token:
            log.info("room %r: repairing the desync at step %d from the referee's game",
                     room.name, step)
            self._start_recovery(room, step)
            return
        room.desync_step = step
        room.broadcast(encode("DESYNC", step=step))

    def _start_recovery(self, room: Room, step: int, rejoining: int | list[int] | None = None) -> None:
        """Hold everybody and give them the referee's game; `rejoining`: the
        player(s) who have no game yet (they get it without holding)."""
        rec = room.recovery = Recovery(step=step)
        room.quorum_repaired.clear()  # (everybody loads the same game)
        newcomers = [] if rejoining is None else \
            [rejoining] if isinstance(rejoining, int) else list(rejoining)
        for peer in newcomers:
            rec.held[peer] = None
        # (why: the games tell their players about a repaired desync, not
        # about a player rejoining.)
        why = "desync" if rejoining is None else "rejoin"
        for peer, p in room.players.items():
            if peer not in newcomers:
                p.send(encode("HOLD", step=step, why=why))
        asyncio.get_running_loop().call_later(RECOVERY_TIMEOUT, self._recovery_timeout,
                                              room, rec)
        self._recovery_progress(room)

    # A quorum repair: when most players agree, only the others load the
    # referee's game (if the referee agrees with the quorum) and everybody
    # else carries on; when every player agrees and only the referee differs,
    # only the referee loads a player's game. Anything unusual falls back to
    # the full repair above.

    def _quorum_repair(self, room: Room, step: int, fp: str, dissenters: list[int]) -> None:
        names = ", ".join(room.players[p].name for p in dissenters if p in room.players)
        log.warning("room %r: a quorum agrees at step %d; repairing only %s", room.name, step, names)
        rec = room.recovery = Recovery(step=step, only=set(dissenters), quorum_fp=fp)
        for p in dissenters:
            room.quorum_repaired[p] = step
        # The others go on: their games noticed the difference too, and
        # would tell their players that the games are out of sync.
        self._tell_others(room, rec.only, encode("REPAIRING", step=step,
                                                 peers=",".join(str(p) for p in dissenters)))
        referee_fp = room.referee_fps.pop(step, None)
        if referee_fp is None:
            # (The referee follows the players: its word on this step comes soon.)
            rec.waiting_referee = True
            asyncio.get_running_loop().call_later(QUORUM_WAIT, self._quorum_timeout, room, rec)
        elif referee_fp == fp:
            self._start_partial(room, rec)
        else:
            log.warning("room %r: the referee differs from the quorum at step %d too",
                        room.name, step)
            room.recovery = None
            self._desync(room, step)

    @staticmethod
    def _tell_others(room: Room, peers: set[int], line: str) -> None:
        """Send `line` to the room's players not in `peers`."""
        for peer, p in sorted(room.players.items()):
            if peer not in peers:
                p.send(line)

    def _quorum_timeout(self, room: Room, rec: Recovery) -> None:
        if room.recovery is rec and rec.waiting_referee:
            log.warning("room %r: no word from the referee on step %d", room.name, rec.step)
            room.recovery = None
            self._desync(room, rec.step)

    def _start_partial(self, room: Room, rec: Recovery) -> None:
        rec.waiting_referee = False
        assert rec.only is not None
        for peer in sorted(rec.only):
            p = room.players.get(peer)
            if p is not None:
                p.send(encode("HOLD", step=rec.step, why="desync"))
        asyncio.get_running_loop().call_later(RECOVERY_TIMEOUT, self._recovery_timeout, room, rec)
        self._recovery_progress(room)

    def _repair_referee(self, room: Room, step: int) -> None:
        """Every player agrees and the referee does not: one of them (a bot
        if there is one, it is next to the server) sends its game, without
        stopping, and only the referee loads it."""
        players = sorted(room.players.values(),
                         key=lambda p: (not p.is_bot, p is not room.owner, p.peer))
        if room.referee is None or not players:
            self._desync(room, step)
            return
        saver = players[0]
        log.warning("room %r: only the referee differs at step %d; %r sends its game to it",
                    room.name, step, saver.name)
        rec = room.recovery = Recovery(step=step, asked=True, saver=saver, referee_only=True)
        saver.send(encode("SAVE", step=max(saver.last_step, step), why="referee"))
        asyncio.get_running_loop().call_later(REFEREE_REPAIR_TIMEOUT, self._recovery_timeout,
                                              room, rec)

    def _recovery_timeout(self, room: Room, rec: Recovery) -> None:
        if room.recovery is rec:
            if rec.only is not None or rec.referee_only:
                # (An older game that cannot do its part: everybody, as before.)
                log.warning("room %r: the quorum repair timed out; repairing everybody", room.name)
                room.recovery = None
                self._start_recovery(room, rec.step)
                return
            log.warning("room %r: desync repair timed out", room.name)
            self._recovery_failed(room)

    def _recovery_failed(self, room: Room) -> None:
        rec, room.recovery = room.recovery, None
        if rec is not None and room.name in self.rooms:
            room.desync_step = rec.step
            room.broadcast(encode("DESYNC", step=rec.step), referee=True)
            room.rejoin_queue = []  # (no referee's game to give them)

    def _on_held(self, player: Player, f: dict[str, str]) -> None:
        room = player.room
        rec = room.recovery if room else None
        if rec is None or player.is_referee:
            return
        rec.held[player.peer] = int(f.get("step", "0") or 0)
        self._recovery_progress(room)

    def _recovery_progress(self, room: Room) -> None:
        """Once every player has stopped (so every command they sent is in the
        command log), ask the referee for its game as soon as it has run the
        steps all of them have run: nobody goes back further than needed."""
        rec = room.recovery
        if rec is None or rec.asked or rec.waiting_referee or room.referee is None:
            return
        targets = set(room.players) if rec.only is None else rec.only & set(room.players)
        if rec.only is not None and not targets:
            room.recovery = None  # (the players to repair have left)
            return
        if targets and targets <= set(rec.held):
            rec.asked = True
            rec.saver = room.referee
            steps = [rec.held[p] for p in targets if rec.held[p] is not None]
            # Nobody but a rejoining player: the referee saves where it is.
            # (A quorum repair: the referee carries on, nobody else loads.)
            fields: dict[str, object] = {"step": min(steps) if steps else 0}
            if rec.only is not None:
                fields["why"] = "quorum"
            room.referee.send(encode("SAVE", **fields))

    def _on_savedata(self, player: Player, f: dict[str, str]) -> None:
        room = player.room
        rec = room.recovery if room else None
        if rec is None or not rec.asked or player is not rec.saver:
            return
        part = f.get("d", "")
        rec.size += len(part)
        if rec.size > MAX_SAVE_BYTES:
            log.warning("room %r: the referee's save is too big", room.name)
            self._recovery_failed(room)
            return
        rec.parts.append(part)

    def _on_saved(self, player: Player, f: dict[str, str]) -> None:
        room = player.room
        rec = room.recovery if room else None
        if rec is None or not rec.asked or player is not rec.saver:
            return
        step = int(f.get("step", "0") or 0)
        if int(f.get("parts", "-1") or -1) != len(rec.parts):
            log.warning("room %r: the referee's save is incomplete", room.name)
            self._recovery_failed(room)
            return
        replay = [line for line in room.command_log if (command_step(line) or 0) > step]
        if rec.only is not None or rec.referee_only:
            self._finish_partial(room, rec, step, replay)
            return
        # Everybody (the referee too) loads the save, then gets every command
        # for the steps after it, then carries on from there.
        lines = [encode("LOAD", step=step, parts=len(rec.parts),
                        peers=",".join(str(p) for p in sorted(room.players)),
                        **self._load_fields(room))]
        lines += [encode("SAVEDATA", d=part) for part in rec.parts]
        lines.append(encode("LOADEND", step=step))
        lines += replay
        lines.append(encode("RESUME", step=step))
        targets = list(room.players.values()) + ([room.referee] if room.referee else [])
        # (Places taken meanwhile get this game too.)
        room.rejoin_queue = [p for p in room.rejoin_queue if p not in room.players]
        room.base_save = (step, list(rec.parts))
        for target in targets:
            for line in lines:
                target.send(line)
        room.command_log = replay
        room.command_log_bytes = sum(len(line) for line in replay)
        room.fingerprints.clear()
        room.agreed.clear()
        room.referee_fps.clear()
        room.last_report.clear()
        room.left_log.clear()  # LOAD names the players from now on
        for p in room.players.values():
            p.last_step = step
        room.recovery = None
        room.verified_step = min(room.verified_step, step)
        if rec.start:
            log.info("room %r: started from the referee's game at step %d (%d bytes, %d commands "
                     "after it)", room.name, step, rec.size, len(replay))
            return
        room.recoveries += 1
        log.info("room %r: repaired: everybody loads the referee's game at step %d "
                 "(%d bytes, %d commands after it)", room.name, step, rec.size, len(replay))
        self._maybe_start_rejoins(room)

    def _finish_partial(self, room: Room, rec: Recovery, step: int, replay: list[str]) -> None:
        """A quorum repair's save is here: only the players that differed (or
        only the referee) load it, then the commands after it, then where
        the others have got to (their last step reports: they are ahead and
        wait), then carry on."""
        if rec.referee_only:
            targets = [room.referee] if room.referee else []
        else:
            assert rec.only is not None
            targets = [room.players[p] for p in sorted(rec.only) if p in room.players]
        repaired = {t.peer for t in targets}
        lines = [encode("LOAD", step=step, parts=len(rec.parts),
                        peers=",".join(str(p) for p in sorted(room.players)),
                        **self._load_fields(room))]
        lines += [encode("SAVEDATA", d=part) for part in rec.parts]
        lines.append(encode("LOADEND", step=step))
        lines += replay
        lines += [room.last_report[p] for p in sorted(room.last_report)
                  if p in room.players and p not in repaired]
        lines.append(encode("RESUME", step=step))
        for target in targets:
            for line in lines:
                target.send(line)
        room.recovery = None
        room.recoveries += 1
        if rec.referee_only:
            room.referee_fps.clear()  # (its reports from before the load were wrong)
            room.verified_step = min(room.verified_step, step)
            log.info("room %r: repaired the referee from %r's game at step %d (%d bytes)",
                     room.name, rec.saver.name if rec.saver else "?", step, rec.size)
            return
        self._tell_others(room, repaired, encode("REPAIRED", step=step,
                                                 peers=",".join(str(p) for p in sorted(repaired))))
        # The repaired players run the steps after the save again: those were
        # compared already (or skipped during the repair).
        room.fingerprints.clear()
        room.compare_from = max([p.last_step for p in room.players.values()] + [step]) + 1
        for p in targets:
            p.last_step = step
        log.info("room %r: repaired only %s from the referee's game at step %d (%d bytes)",
                 room.name, ", ".join(t.name for t in targets), step, rec.size)
        self._maybe_start_rejoins(room)

    # ------------------------------------------------------------ departures

    def _leave_room(self, player: Player, lost: bool = False, said: str | None = None) -> None:
        """`player` leaves their room; lost: a person's connection was lost
        (no QUIT or LEAVE): a running game they were the last person in
        waits DROP_WAIT for them, not EMPTY_WAIT. said: what the room's chat
        says of it in the lobby (else "<name> left")."""
        room = player.room
        if room is None:
            return
        room.players.pop(player.peer, None)
        player.room = None
        if player.is_referee:
            if room.referee is player:
                room.referee = None
                room.referee_token = ""  # no more repairs in this room
                log.warning("room %r: the referee disconnected", room.name)
                # (Only a repair from the referee's own save fails: a continued
                # game's save comes from its host.)
                rec = room.recovery
                if rec is not None and (rec.saver is player or not rec.asked):
                    self._recovery_failed(room)
            return
        if room.state == "running":
            room.left[player.peer] = player.last_step
            room.left_names[player.peer] = player.name
            # (replaced: somebody takes the place at once; not away.)
            left = encode("LEFT", peer=player.peer, step=player.last_step, name=player.name,
                          replaced=1 if player.replaced else None)
            room.last_report.pop(player.peer, None)
            room.left_log.append(left)
            room.broadcast(left, referee=True)
            room.broadcast(self._players_line(room))
            # Reports still missing only from the leaver are complete now.
            for step in sorted(room.fingerprints):
                fps = room.fingerprints[step]
                fps.pop(player.peer, None)
                if not fps:
                    del room.fingerprints[step]
                elif set(room.players) <= set(fps):
                    del room.fingerprints[step]
                    if len(set(fps.values())) > 1 and room.desync_step is None:
                        self._desync(room, step)
            self._recovery_progress(room)
            room.rejoin_queue = [p for p in room.rejoin_queue if p != player.peer]
            if player.replaced:
                return
            if KEEP_PLACES and not player.is_bot and room.humans() and \
                    self.referee_config is not None and room.referee is not None:
                # A person: a bot plays their place in a while. (A bot that
                # stops leaves its place to whoever takes it.)
                asyncio.get_running_loop().call_later(
                    STAND_IN_DELAY, self._stand_in_due, room, player.peer, player.name)
        else:
            room.broadcast(encode("CHAT", peer=0, name="server", text=said or f"{player.name} left"))
            # (Their assistant goes with them; in a game it plays on.)
            for helper in [p for p in room.players.values() if p.assistant_of == player.peer]:
                self._stop_bot(helper)
            for token, entry in list(room.bots_pending.items()):
                if _assists(entry) == player.peer:
                    self._cancel_pending(room, token)
        if not room.humans():
            # Nobody left to play with the bots: they go too.
            self._stop_bots(room)
            wait = DROP_WAIT if lost else EMPTY_WAIT
            if KEEP_PLACES and (wait > 0 or room.empty_since is not None) and \
                    room.state == "running" and room.referee is not None and room.referee_token and \
                    self.rooms.get(room.name) is room:
                # The game waits for somebody to come back (the bots that
                # stop leave after this; the room stays).
                if room.empty_since is None:
                    self._room_emptied(room, wait)
                return
        if not room.players:
            if self.rooms.get(room.name) is room:
                self._close_room(room)
            return
        if room.owner is player and room.humans():
            room.owner = min(room.humans(), key=lambda p: p.peer)
            room.owner.send(encode("OWNER"))
        self._send_lobby(room)

    @staticmethod
    def _record_game(room: Room) -> None:
        """A game that ran (not a room that only waited in the lobby): one
        line for the daily report."""
        if room.started_at is None:
            return
        stats.record_game({"room": room.name, "mode": room.current_mode(), "level": room.level,
                           "started": round(room.started_at),
                           "ended": round(room.ended_at or time.time()),
                           "humans": room.humans_seen, "bots": room.bots_seen,
                           "repairs": room.recoveries})

    @staticmethod
    def _stop_referee(room: Room) -> None:
        proc = room.referee_proc
        if proc is not None and proc.returncode is None:
            try:
                proc.terminate()
            except ProcessLookupError:
                pass
        if room.referee is not None:
            ref, room.referee = room.referee, None
            ref.closed = True
            ref.writer.close()

    @staticmethod
    def _stop_bot(bot: Player) -> None:
        """Close a bot's connection and end its process (it then leaves the
        room like a player who closed the game)."""
        proc = bot.bot_proc
        if proc is not None and getattr(proc, "returncode", 0) is None:
            try:
                proc.terminate()
            except ProcessLookupError:
                pass
        if not bot.closed:
            bot.closed = True
            try:
                bot.writer.close()
            except RuntimeError:
                pass

    def _stop_bots(self, room: Room) -> None:
        for bot in [p for p in room.players.values() if p.is_bot]:
            self._stop_bot(bot)
        for token in list(room.bots_pending):
            self._cancel_pending(room, token)

    def _disconnect(self, player: Player) -> None:
        if player.gone:
            return
        player.gone = True
        # (Without QUIT: a person's connection was lost; they may come back.)
        lost = not player.said_goodbye and not player.is_bot and not player.is_referee
        self._leave_room(player, lost=lost)
        self.players.pop(player.pid, None)
        log.info("player %d (%r) disconnected%s", player.pid, player.name,
                 " (no QUIT: connection lost)" if lost else "")

    def _close_silent(self, player: Player, why: str) -> None:
        """A person's connection that died without closing (nothing heard):
        they leave as if it had dropped, and it is cut."""
        log.info("player %d (%r): %s; connection closed", player.pid, player.name, why)
        self._disconnect(player)
        player.closed = True
        transport = player.writer.transport
        if transport is not None:
            transport.abort()

    def _on_quit(self, player: Player, f: dict[str, str]) -> None:
        player.said_goodbye = True
        player.closed = True


def main(argv: list[str] | None = None) -> None:
    parser = argparse.ArgumentParser(description="OpenTH multiplayer relay and lobby")
    parser.add_argument("--host", default=os.environ.get("CORSIXTH_MP_HOST", "0.0.0.0"))
    parser.add_argument("--port", type=int, default=int(os.environ.get("CORSIXTH_MP_PORT", "47800")))
    parser.add_argument("--motd", default=os.environ.get("CORSIXTH_MP_MOTD", ""))
    parser.add_argument("--log-level", default=os.environ.get("CORSIXTH_MP_LOG", "INFO"))
    parser.add_argument("--max-connections", type=int,
                        default=int(os.environ.get("CORSIXTH_MP_MAX_CONNECTIONS", MAX_CONNECTIONS)))
    parser.add_argument("--max-per-address", type=int,
                        default=int(os.environ.get("CORSIXTH_MP_MAX_PER_ADDRESS", MAX_PER_ADDRESS)))
    parser.add_argument("--max-bots", type=int,
                        default=int(os.environ.get("CORSIXTH_MP_MAX_BOTS", MAX_BOTS)))
    parser.add_argument("--bot-cpu-max", type=int,
                        default=int(os.environ.get("CORSIXTH_MP_BOT_CPU_MAX", BOT_CPU_MAX)),
                        help="no new bot once the cores would be this busy (percent)")
    parser.add_argument("--bot-mem-spare-mb", type=int,
                        default=int(os.environ.get("CORSIXTH_MP_BOT_MEM_SPARE_MB", BOT_MEM_SPARE_MB)),
                        help="no new bot that would leave less free memory than this (MB)")
    parser.add_argument("--shared-bots", type=int, choices=(0, 1),
                        default=int(os.environ.get("CORSIXTH_MP_SHARED_BOTS", "1") or 1),
                        help="1: a room's bots play in one game (0: one game each)")
    args = parser.parse_args(argv)
    logging.basicConfig(level=args.log_level.upper(),
                        format="%(asctime)s %(levelname)s %(message)s")

    async def run() -> None:
        referee = RefereeConfig.from_env()
        if referee:
            log.info("headless referee enabled: %s", referee.binary)
        build_check = BuildCheck.from_env(referee=referee)
        if build_check:
            log.info("players must have build %s (%s)", build_check.checksum,
                     build_check.release or "no release named")
        data_check = DataCheck.from_env(referee=referee)
        if data_check:
            log.info("players must have Theme Hospital data %s", data_check.data)
        packs_dir = os.environ.get("CORSIXTH_MP_PACKS", "").strip() or None
        server = Server(motd=args.motd, max_connections=args.max_connections,
                        max_per_address=args.max_per_address, referee=referee,
                        max_bots=args.max_bots, build_check=build_check, data_check=data_check,
                        advisor=Advisor(), packs_dir=packs_dir, shared_bots=bool(args.shared_bots),
                        bot_cpu_max=args.bot_cpu_max, bot_mem_spare_mb=args.bot_mem_spare_mb)
        if server.shared_bots:
            log.info("the bots of a room play in one shared game (bot_host.lua)")
        if referee:
            log.info("bots: at most %d, while the cores stay under %d%% busy and %d MB stay free",
                     server.max_bots, server.bot_cpu_max, server.bot_mem_spare_mb)
        if build_check and server.pack(build_check.checksum):
            log.info("players of other builds can download build %s here", build_check.checksum)
        await server.start(args.host, args.port)
        # Stop cleanly on SIGTERM (docker stop) as well as Ctrl+C.
        stop = asyncio.Event()
        loop = asyncio.get_running_loop()
        for sig in (signal.SIGTERM, signal.SIGINT):
            try:
                loop.add_signal_handler(sig, stop.set)
            except (NotImplementedError, RuntimeError):
                pass  # e.g. Windows; Ctrl+C still raises KeyboardInterrupt
        serving = asyncio.create_task(server.serve_forever())
        await stop.wait()
        log.info("shutting down")
        serving.cancel()
        await server.close()

    try:
        asyncio.run(run())
    except KeyboardInterrupt:
        pass
