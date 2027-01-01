import datetime
import json

from corsixth_mp import daily_report, stats


def _ts(day, hour, minute=0):
    tz = stats.timezone({})
    return datetime.datetime(*day, hour, minute, tzinfo=tz).timestamp()


def test_report_of_a_day(tmp_path):
    env = {"CORSIXTH_MP_STATS_DIR": str(tmp_path), "CORSIXTH_MP_SERVER_NAME": "eu2"}
    day = (2026, 11, 3)
    stats.record_game({"room": "Jan's room", "mode": "teamshared", "level": 3,
                       "started": _ts(day, 20), "ended": _ts(day, 21, 30),
                       "humans": ["Jan"], "bots": ["Bot Agnes", "Bot Bertie"], "repairs": 1}, env)
    stats.record_game({"room": "duo", "mode": "coop", "level": 2,
                       "started": _ts(day, 22), "ended": _ts(day, 22, 40),
                       "humans": ["jan", "Mira"], "bots": [], "repairs": 0}, env)
    # (Another day: not in it.)
    stats.record_game({"room": "old", "mode": "coop", "level": 1, "started": _ts((2026, 11, 2), 10),
                       "ended": _ts((2026, 11, 2), 11), "humans": ["X"], "bots": []}, env)
    stats.record_advice(0.25, _ts(day, 20, 5), env)
    stats.record_advice(0.05, _ts(day, 21), env)
    stats.record_advice(1.0, _ts((2026, 11, 4), 1), env)
    text = daily_report.report("2026-11-03", env)
    # (Jan and jan are one person.)
    assert text.splitlines() == ["**eu2: Tue 03 Nov 2026**", "Games played: 2, 2 h 10 min in all",
                                 "Human players: 2", "Who played: Jan (2 games), Mira (1 game)",
                                 "Bots: 2", "Bot advice (Haiku): $0.30"]
    data = json.loads((tmp_path / "ai-daily.json").read_text())
    assert data["2026-11-04"] == {"usd": 1.0, "answers": 1}


def test_report_of_a_quiet_day(tmp_path):
    env = {"CORSIXTH_MP_STATS_DIR": str(tmp_path), "CORSIXTH_MP_SERVER_NAME": "eu1"}
    text = daily_report.report("2026-11-01", env)
    assert text.splitlines()[1:] == ["No games played.", "Bot advice (Haiku): $0.00"]


def test_nothing_kept_without_a_folder(tmp_path, monkeypatch):
    monkeypatch.delenv("CORSIXTH_MP_STATS_DIR", raising=False)
    env = {"CORSIXTH_MP_STATS_DIR": ""}
    assert stats.stats_dir(env) in (None, stats.stats_dir({}))


def test_who_played(tmp_path):
    games = [{"humans": ["argus", "Mira"]}, {"humans": ["Argus", "Kay"]}, {"humans": ["Argus"]},
             {"humans": ["*Bold* @everyone"]}]
    # (Most games first, then by name; the spelling seen most.)
    assert daily_report.who_played(games) == [("Argus", 3), ("*Bold* @everyone", 1), ("Kay", 1), ("Mira", 1)]
    env = {"CORSIXTH_MP_STATS_DIR": str(tmp_path), "CORSIXTH_MP_SERVER_NAME": "eu1"}
    day = (2026, 12, 9)
    for i in range(daily_report.MAX_NAMES + 3):
        stats.record_game({"room": "r", "mode": "coop", "level": 1, "started": _ts(day, 10),
                           "ended": _ts(day, 11), "humans": [f"p{i:02d}", "*Bold* @everyone"], "bots": []}, env)
    line = [x for x in daily_report.report("2026-12-09", env).splitlines() if x.startswith("Who played")][0]
    # (Formatting characters escaped; the rest counted.)
    assert line.startswith("Who played: \\*Bold\\* @everyone (43 games), p00 (1 game), ")
    assert line.endswith(", and 4 more")


def test_the_post_pings_nobody(monkeypatch):
    sent = {}

    class Answer:
        def __enter__(self):
            return self

        def __exit__(self, *a):
            return False

        def read(self):
            return b""

    def fake_urlopen(request, timeout=0):
        sent["body"] = json.loads(request.data.decode("utf-8"))
        return Answer()

    monkeypatch.setattr(daily_report.urllib.request, "urlopen", fake_urlopen)
    daily_report.post("https://example.invalid/hook", "Who played: @everyone (1 game)")
    assert sent["body"]["allowed_mentions"] == {"parse": []}
