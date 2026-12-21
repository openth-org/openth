--[[ Copyright (c) 2026 OpenTH contributors

Permission is hereby granted, free of charge, to any person obtaining a copy of
this software and associated documentation files (the "Software"), to deal in
the Software without restriction, including without limitation the rights to
use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies
of the Software, and to permit persons to whom the Software is furnished to do
so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE. --]]

require("corsixth")
require("class_test_base")
require("mp_session")

local MultiplayerSession = _G["MultiplayerSession"]

-- Two in-memory transports wired to each other.
local function linked_transports()
  local a_to_b, b_to_a = {}, {}
  local function make(out_q, in_q)
    return {
      send = function(_, line) out_q[#out_q + 1] = line end,
      receive = function(_) return table.remove(in_q, 1) end,
    }
  end
  return make(a_to_b, b_to_a), make(b_to_a, a_to_b)
end

-- A toy world: a list of applied values; fingerprint is the list as text.
local handlers = {
  append = function(world, cmd)
    if cmd.value == "bad" then return false, "rejected value" end
    world.log[#world.log + 1] = cmd.value
    return true
  end,
}
local function fingerprint(world) return table.concat(world.log, ",") end

local function make_pair(delay)
  local ta, tb = linked_transports()
  local wa, wb = {log = {}}, {log = {}}
  local a = MultiplayerSession({world = wa, peer_id = 1, peers = {1, 2}, transport = ta,
      delay = delay, handlers = handlers, fingerprint = fingerprint})
  local b = MultiplayerSession({world = wb, peer_id = 2, peers = {1, 2}, transport = tb,
      delay = delay, handlers = handlers, fingerprint = fingerprint})
  return a, b, wa, wb
end

-- Run one step if allowed, like World:onTick does.
local function try_step(s)
  if not s:canStep() then return false end
  s:beforeStep()
  s:afterStep()
  return true
end

local function run_both(a, b, steps)
  for _ = 1, steps do
    assert(try_step(a), "peer 1 stalled")
    assert(try_step(b), "peer 2 stalled")
  end
end

describe("MultiplayerSession", function()
  it("encodes and decodes commands, including awkward characters", function()
    local cmd = {kind = "hire", name = "Dr. 100% Jones=Smith", x = 12, step = 7}
    local line = MultiplayerSession.encodeCommand(cmd)
    assert.equal("C ", line:sub(1, 2))
    assert.same(cmd, MultiplayerSession.decodeCommand(line))
    assert.is_nil(MultiplayerSession.decodeCommand("S 1 2 abc"))
  end)

  it("encodes keys in a fixed order", function()
    assert.equal(MultiplayerSession.encodeCommand({b = 1, a = 2, c = 3}), "C a=2 b=1 c=3")
  end)

  it("refuses a delay below 2 steps", function()
    assert.has_error(function() make_pair(1) end)
  end)

  it("applies a command on both peers at the scheduled step", function()
    local a, b, wa, wb = make_pair(2)
    local cmd = b:issue({kind = "append", value = "bench"})
    assert.equal(2, cmd.step)
    run_both(a, b, 1)
    assert.same({}, wa.log)
    run_both(a, b, 1)
    assert.same({"bench"}, wa.log)
    assert.same({"bench"}, wb.log)
    run_both(a, b, 3)
    assert.is_nil(a.desync)
    assert.is_nil(b.desync)
  end)

  it("orders same-step commands by peer then sequence on every peer", function()
    local a, b, wa, wb = make_pair(2)
    b:issue({kind = "append", value = "b1"})
    a:issue({kind = "append", value = "a1"})
    b:issue({kind = "append", value = "b2"})
    a:issue({kind = "append", value = "a2"})
    run_both(a, b, 3)
    assert.same({"a1", "a2", "b1", "b2"}, wa.log)
    assert.same(wa.log, wb.log)
    assert.is_nil(a.desync)
  end)

  it("rejects a command the same way on every peer", function()
    local a, b, wa, wb = make_pair(2)
    a:issue({kind = "append", value = "bad"})
    b:issue({kind = "append", value = "ok"})
    run_both(a, b, 3)
    assert.same({"ok"}, wa.log)
    assert.same({"ok"}, wb.log)
    assert.equal(1, a.stats.rejected)
    assert.equal(1, b.stats.rejected)
  end)

  it("lets a retry wait game hours, not steps (steps below Normal are shorter)", function()
    local tries = 0
    local h = {wait = function() tries = tries + 1 if tries < 2 then return false, "retry" end return true end}
    local ta, tb = linked_transports()
    local world = {log = {}, mp_hours = 0}
    local a = MultiplayerSession({world = world, peer_id = 1, peers = {1, 2}, transport = ta,
        handlers = h, fingerprint = fingerprint})
    local b = MultiplayerSession({world = {log = {}, mp_hours = 0}, peer_id = 2, peers = {1, 2},
        transport = tb, handlers = {wait = function() return true end}, fingerprint = fingerprint})
    a:issue({kind = "wait"})
    run_both(a, b, 12) -- no game hour passes: the retry keeps waiting
    assert.equal(1, tries)
    world.mp_hours = MultiplayerSession.RETRY_STEPS
    run_both(a, b, 2)
    assert.equal(2, tries)
    assert.equal(1, a.stats.applied)
  end)

  it("stalls a peer that would run ahead of the other", function()
    local a, b = make_pair(2)
    -- With delay 2, a peer may be at most one step ahead.
    assert.is_true(try_step(a))
    assert.is_false(try_step(a))
    assert.is_true(a.stats.stalls > 0)
    assert.is_true(try_step(b))
    assert.is_true(try_step(a))
    assert.is_false(try_step(a))
  end)

  it("allows more run-ahead with a longer delay", function()
    local a = make_pair(4)
    assert.is_true(try_step(a))
    assert.is_true(try_step(a))
    assert.is_true(try_step(a))
    assert.is_false(try_step(a))
  end)

  it("never applies a command early even if it arrives early", function()
    local a, b, wa = make_pair(3)
    b:issue({kind = "append", value = "x"}) -- scheduled for step 3
    assert.is_true(try_step(a))
    assert.is_true(try_step(b))
    assert.is_true(try_step(a))
    assert.same({}, wa.log)
    assert.is_true(try_step(b))
    assert.is_true(try_step(a))
    assert.same({"x"}, wa.log)
  end)

  it("detects a desync on both peers", function()
    local a, b, wa = make_pair(2)
    run_both(a, b, 2)
    wa.log[#wa.log + 1] = "local-only change" -- applied without a command
    run_both(a, b, 3)
    assert.is_not_nil(a.desync)
    assert.is_not_nil(b.desync)
    assert.equal(3, a.desync.step)
    assert.equal(3, b.desync.step)
  end)

  it("flags a command that arrives after its step already ran", function()
    local a, b = make_pair(2)
    run_both(a, b, 3)
    -- Forge a command for a step that is already over.
    a.transport:send(MultiplayerSession.encodeCommand(
        {kind = "append", value = "late", step = 2, peer = 1, seq = 99}))
    b:poll()
    assert.is_not_nil(b.desync)
  end)
end)

describe("MultiplayerSession notices", function()
  local function pair_with_clock(now)
    local a_to_b, b_to_a = {}, {}
    local ta = {send = function(_, l) a_to_b[#a_to_b + 1] = l end,
                receive = function(_) return table.remove(b_to_a, 1) end}
    local notes = {}
    local a = MultiplayerSession({world = {log = {}}, peer_id = 1, peers = {1, 2}, transport = ta,
        handlers = {}, fingerprint = function() return "x" end,
        clock = function() return now[1] end,
        notify = function(msg) notes[#notes + 1] = msg end})
    return a, notes, b_to_a
  end

  it("tells the player once when waiting for the other peer for a while", function()
    local now = {0}
    local a, notes = pair_with_clock(now)
    a:beforeStep() a:afterStep() -- step 1 allowed without the peer
    assert.is_false(a:canStep())
    now[1] = 1000
    assert.is_false(a:canStep())
    assert.equal(0, #notes)
    now[1] = 2000
    assert.is_false(a:canStep())
    now[1] = 5000
    assert.is_false(a:canStep())
    assert.equal(1, #notes)
    assert.truthy(notes[1]:find("Waiting"))
  end)

  it("says whom the game waits for, and why", function()
    local now = {0}
    local a, notes = pair_with_clock(now)
    a.peer_name = function(p) return p == 2 and "iris" or nil end
    a.busy = {[2] = "UIFax"}
    a:beforeStep() a:afterStep()
    assert.is_false(a:canStep())
    now[1] = 2000
    assert.is_false(a:canStep())
    assert.equal("Waiting for iris: a fax is open.", notes[#notes])
    assert.equal("Waiting for the other player...", MultiplayerSession.waitingText({}, 2))
  end)

  it("counts down the year end wait from three minutes", function()
    assert.equal(180, MultiplayerSession.HOLD_SECONDS.year)
    local hold = {limit = math.ceil(180 * 1000 / 18), frames = 0}
    assert.equal(180, MultiplayerSession.holdSecondsLeft(hold))
    hold.frames = 1000 -- world ticks of 18 ms: 18 s later
    assert.equal(162, MultiplayerSession.holdSecondsLeft(hold))
    hold.frames = 1001 -- (a part of a second still shows as a whole one)
    assert.equal(162, MultiplayerSession.holdSecondsLeft(hold))
    hold.frames = hold.limit + 5
    assert.equal(0, MultiplayerSession.holdSecondsLeft(hold))
    assert.equal(0, MultiplayerSession.holdSecondsLeft(nil))
  end)

  it("tells the player about a desync", function()
    local now = {0}
    local a, notes, inbox = pair_with_clock(now)
    a:beforeStep() a:afterStep()
    inbox[#inbox + 1] = "S 2 1 different"
    a:poll()
    assert.is_not_nil(a.desync)
    -- A moment later, unless the server has started to repair it.
    a:checkDesyncNotice()
    assert.equal(0, #notes)
    now[1] = MultiplayerSession.DESYNC_NOTICE_MS
    a:checkDesyncNotice()
    assert.truthy(notes[#notes]:find("out of sync"))
  end)

  it("says nothing about a desync the server repairs", function()
    local now = {0}
    local a, notes, inbox = pair_with_clock(now)
    a:beforeStep() a:afterStep()
    inbox[#inbox + 1] = "S 2 1 different"
    a:poll()
    a.held = true -- HOLD: the server repairs it
    now[1] = MultiplayerSession.DESYNC_NOTICE_MS * 2
    a:checkDesyncNotice()
    a:restartAt(a.world, 1)
    now[1] = MultiplayerSession.DESYNC_NOTICE_MS * 4
    a:checkDesyncNotice()
    assert.equal(0, #notes)
  end)

  it("goes on while the server repairs another player's game", function()
    local now = {0}
    local a, notes, inbox = pair_with_clock(now)
    a:beforeStep() a:afterStep()
    inbox[#inbox + 1] = "S 2 1 different"
    a:poll()
    assert.is_not_nil(a.desync)
    -- REPAIRING peers=2: this game agrees with the referee's; only peer 2
    -- loads it.
    a:othersRepairing({2})
    assert.is_nil(a.desync)
    -- What peer 2 reports until then is not compared...
    inbox[#inbox + 1] = "S 2 2 wrong-too"
    a:poll()
    a:beforeStep() a:afterStep()
    assert.is_nil(a.desync)
    now[1] = MultiplayerSession.DESYNC_NOTICE_MS * 2
    a:checkDesyncNotice()
    assert.equal(0, #notes)
    -- ...what it reports with the referee's game is (REPAIRED). It runs
    -- steps again: those this game no longer has a fingerprint of are not
    -- kept.
    a:othersRepaired({2})
    inbox[#inbox + 1] = "S 2 1 x"
    a:poll()
    assert.is_nil(a.peer_fps[1])
    a:beforeStep() a:afterStep()
    inbox[#inbox + 1] = "S 2 3 different"
    a:poll()
    assert.is_not_nil(a.desync)
  end)

  it("reports a game that stops for no visible reason once, not a shared pause", function()
    local now = {0}
    local sent = {}
    local a = pair_with_clock(now)
    a.send_diagnostics = function(step, text) sent[#sent + 1] = text end
    local speed, user_paused = "Normal", false
    local world = {hours_per_tick = 1, ui = {windows = {}},
      isCurrentSpeed = function(_, s) return s == speed end,
      getCurrentSpeed = function() return speed end,
      isGameUserPaused = function() return user_paused end,
      isMustPauseActive = function() return false end}
    a:checkStall(world)
    now[1] = 14000
    a:checkStall(world)
    assert.equal(0, #sent)
    now[1] = 16000
    a:checkStall(world)
    a:checkStall(world)
    assert.equal(1, #sent)
    assert.truthy(sent[1]:find("^STALL at step 0 for 16s: speed Normal"))
    -- Running again, then a pause everybody chose: nothing to report.
    a:beforeStep() a:afterStep()
    a:checkStall(world)
    speed, user_paused = "Pause", true
    now[1] = 60000
    a:checkStall(world)
    assert.equal(1, #sent)
  end)

  it("reports each Lua error once", function()
    local sent = {}
    local a = pair_with_clock({0})
    a.send_diagnostics = function(step, text) sent[#sent + 1] = text end
    assert.is_true(a:reportError("screen tick", "audio.lua:410: oops\nstack traceback: ..."))
    assert.is_nil(a:reportError("screen tick", "audio.lua:410: oops\nstack traceback: elsewhere"))
    assert.is_true(a:reportError("timer handler", "world.lua:1: other"))
    assert.equal(2, #sent)
    assert.truthy(sent[1]:find("^ERROR at step 0 in the screen tick: audio.lua:410: oops"))
  end)

  it("tells only the player who asked when their action is turned down", function()
    local notes = {a = {}, b = {}}
    local ta, tb = linked_transports()
    local function make(id, t, list)
      return MultiplayerSession({world = {log = {}}, peer_id = id, peers = {1, 2}, transport = t,
          handlers = handlers, fingerprint = fingerprint,
          notify = function(msg) list[#list + 1] = msg end})
    end
    local a, b = make(1, ta, notes.a), make(2, tb, notes.b)
    a:issue({kind = "append", value = "bad"})
    run_both(a, b, 3)
    assert.equal(1, #notes.a)
    assert.truthy(notes.a[1]:find("rejected value"))
    assert.equal(0, #notes.b)
  end)
end)

describe("MultiplayerSession speed votes", function()
  require("mp_lobby")
  local saved

  before_each(function()
    saved = {TheApp = _G.TheApp, _S = _G._S}
    _G.TheApp = {} -- no mp_session: the handlers tell nobody
    local texts = {}
    for _, key in ipairs({"vote_asked", "vote_open", "vote_passed", "vote_passed_paused",
        "vote_declined", "vote_lapsed", "vote_request", "vote_request_speed", "vote_agree",
        "vote_decline"}) do
      texts[key] = key .. " %s %s"
    end
    _G._S = {multiplayer_window = texts}
  end)

  after_each(function()
    _G.TheApp, _G._S = saved.TheApp, saved._S
  end)

  -- n peers that all hear each other, on the game's own command handlers.
  local function make_group(n)
    local queues, sessions, worlds = {}, {}, {}
    local peers = {}
    for i = 1, n do peers[i], queues[i] = i, {} end
    for i = 1, n do
      local transport = {
        send = function(_, line)
          for j = 1, n do
            if j ~= i then queues[j][#queues[j] + 1] = line end
          end
        end,
        receive = function(_) return table.remove(queues[i], 1) end,
      }
      local world = {mp_speed = "Normal", applySharedSpeed = function() end}
      worlds[i] = world
      sessions[i] = MultiplayerSession({world = world, peer_id = i, peers = peers,
          transport = transport, fingerprint = function(w) return tostring(w.mp_speed) end})
      sessions[i].request_speed = function() end
    end
    return sessions, worlds
  end

  local function run_all(sessions, steps)
    for _ = 1, steps do
      for i, s in ipairs(sessions) do assert(try_step(s), "peer " .. i .. " stalled") end
    end
  end

  it("changes the speed once more than half of the players agree", function()
    local s, w = make_group(3)
    assert.is_true(s[1]:requestSpeed("Max speed"))
    run_all(s, 3)
    for i = 1, 3 do
      assert.equal("Normal", w[i].mp_speed)
      assert.equal(2, w[i].mp_vote.need)
    end
    s[3]:issue({kind = "speed_vote_answer", vote = w[3].mp_vote.id, agree = 1})
    run_all(s, 3)
    for i = 1, 3 do
      assert.equal("Max speed", w[i].mp_speed)
      assert.is_nil(w[i].mp_vote)
    end
  end)

  it("keeps the speed when the majority is out of reach", function()
    local s, w = make_group(2)
    s[1]:requestSpeed("Slowest")
    run_all(s, 3)
    s[2]:issue({kind = "speed_vote_answer", vote = w[2].mp_vote.id, agree = 0})
    run_all(s, 3)
    for i = 1, 2 do
      assert.equal("Normal", w[i].mp_speed)
      assert.is_nil(w[i].mp_vote)
    end
  end)

  it("lets a scripted player agree by itself", function()
    local s, w = make_group(2)
    s[2].auto_agree = "yes"
    s[1]:requestSpeed("Slower")
    run_all(s, 6)
    assert.equal("Slower", w[1].mp_speed)
    assert.equal("Slower", w[2].mp_speed)
  end)

  it("lets an unanswered vote lapse", function()
    local s, w = make_group(2)
    s[1]:requestSpeed("Slower")
    run_all(s, 3)
    assert.truthy(w[1].mp_vote)
    run_all(s, math.ceil(MultiplayerSession.VOTE_SECONDS * 1000 / 18 / 3))
    assert.is_nil(w[1].mp_vote)
    assert.is_nil(w[2].mp_vote)
    assert.equal("Normal", w[2].mp_speed)
  end)

  it("pauses and unpauses at once, and votes on a different speed", function()
    local s, w = make_group(2)
    s[2]:requestSpeed("Pause")
    run_all(s, 3)
    assert.equal("Pause", w[1].mp_speed)
    assert.is_nil(w[1].mp_vote)
    s[1]:requestSpeed("Max speed") -- unpauses at Normal, and asks for Max speed
    run_all(s, 3)
    assert.equal("Normal", w[2].mp_speed)
    assert.equal("Max speed", w[2].mp_vote.speed)
  end)

  it("changes the speed at once for a player alone", function()
    local s, w = make_group(1)
    s[1]:requestSpeed("Max speed")
    run_all(s, 3)
    assert.equal("Max speed", w[1].mp_speed)
  end)

  it("asks the player before a vote starts on a game screen", function()
    local s, w = make_group(2)
    local windows = {}
    local saved_dialog = _G.UIConfirmDialog
    finally(function() _G.UIConfirmDialog = saved_dialog end)
    _G.UIConfirmDialog = function(_, _, text, ok)
      return {text = text, ok = ok, close = function(box) box.closed = true end}
    end
    _G.TheApp = {mp_session = s[1], ui = {
      addWindow = function(_, window) windows[#windows + 1] = window end,
      getWindow = function() return windows[#windows] end,
    }}
    _G._S.multiplayer_window.vote_confirm = "vote_confirm %s"
    assert.is_true(s[1]:requestSpeed("Slower"))
    assert.is_true(s[1]:requestSpeed("Max speed")) -- a second key: the newest speed
    run_all(s, 3)
    assert.is_nil(w[2].mp_vote) -- nothing asked yet
    assert.equal(2, #windows)
    assert.is_true(windows[1].closed)
    assert.equal("vote_confirm Max speed", windows[2].text)
    windows[2].ok()
    run_all(s, 3)
    assert.equal("Max speed", w[2].mp_vote.speed)
  end)

  -- The slow start (a game option): Slowest, then Slower, then Normal.
  local function slow_group(n, max_speed)
    local s, w = make_group(n)
    local told = {}
    _G._S.menu_options_game_speed = {slowest = "  (%1%) SLOWEST  ", slower = "  (%1%) SLOWER  ",
        normal = "  (%1%) NORMAL  "}
    for _, key in ipairs({"slow_start_held", "slow_start_warning", "slow_start_next", "slow_start_over"}) do
      _G._S.multiplayer_window[key] = key .. " %s %s"
    end
    _G._S.multiplayer_window.slow_start_over = "slow_start_over %s"
    for i = 1, n do
      w[i].mp_speed = MultiplayerSession.startSlowStart(w[i])
      s[i].max_speed = max_speed or "Max speed"
      told[i] = {}
      s[i].notify = function(msg) told[i][#told[i] + 1] = msg end
    end
    return s, w, told
  end
  -- Steps of play in a phase of `seconds` (a step is 3 world ticks of 18 ms).
  local function phase_steps(seconds) return math.ceil(math.ceil(seconds * 1000 / 18) / 3) end

  it("starts slowly, warns, and speeds up after each phase", function()
    local s, w, told = slow_group(2)
    assert.equal("Slowest", w[1].mp_speed)
    local limit = math.ceil(300 * 1000 / 18)
    local warn_step = math.ceil((limit - math.ceil(30 * 1000 / 18)) / 3)
    local end_step = phase_steps(300)
    run_all(s, warn_step - 1)
    assert.equal(0, #told[1])
    run_all(s, 1)
    assert.equal("slow_start_warning 30 SLOWER", told[1][1])
    assert.equal("slow_start_warning 30 SLOWER", told[2][1])
    run_all(s, end_step - warn_step - 1)
    assert.equal("Slowest", w[2].mp_speed)
    run_all(s, 1)
    for i = 1, 2 do
      assert.equal("Slower", w[i].mp_speed)
      assert.equal(2, w[i].mp_slow_start.phase)
      assert.equal("slow_start_next SLOWER 5:00", told[i][2])
    end
    run_all(s, phase_steps(300))
    for i = 1, 2 do
      assert.equal("Normal", w[i].mp_speed)
      assert.is_nil(w[i].mp_slow_start)
      assert.equal("slow_start_warning 30 NORMAL", told[i][3])
      assert.equal("slow_start_over NORMAL", told[i][4])
    end
  end)

  it("lets nobody go faster during the slow start, slower yes", function()
    local s, w, told = slow_group(2)
    assert.is_true(s[1]:requestSpeed("Normal"))
    run_all(s, 3)
    assert.equal("Slowest", w[2].mp_speed)
    assert.is_nil(w[2].mp_vote) -- (nothing to vote on)
    assert.equal("slow_start_held SLOWEST 5:00", told[1][1])
    -- A set_speed command from elsewhere (a script, an older game) too.
    s[2]:issue({kind = "set_speed", speed = "Max speed"})
    run_all(s, 3)
    assert.equal("Slowest", w[1].mp_speed)
    -- In the second phase Slowest may be asked for (a vote).
    w[1].mp_slow_start.frames, w[2].mp_slow_start.frames = 10 ^ 6, 10 ^ 6
    run_all(s, 1)
    assert.equal("Slower", w[1].mp_speed)
    s[1]:requestSpeed("Slowest")
    run_all(s, 3)
    assert.equal("Slowest", w[2].mp_vote.speed)
  end)

  it("stands still while paused", function()
    local s, w = slow_group(2)
    run_all(s, 10)
    local frames = w[1].mp_slow_start.frames
    s[2]:requestSpeed("Pause")
    run_all(s, 3)
    local paused_at = w[1].mp_slow_start.frames
    run_all(s, 1000)
    assert.equal(paused_at, w[1].mp_slow_start.frames)
    assert.equal(paused_at, w[2].mp_slow_start.frames)
    assert.is_true(paused_at > frames)
    s[1]:requestSpeed("Normal") -- unpauses at Slowest, the slow start's speed
    run_all(s, 3)
    assert.equal("Slowest", w[2].mp_speed)
    assert.is_true(w[2].mp_slow_start.frames > paused_at)
  end)

  it("ends at the room's fastest when that is slower than Normal", function()
    local s, w = slow_group(1, "Slower")
    run_all(s, 2 * phase_steps(300))
    assert.equal("Slower", w[1].mp_speed)
    assert.is_nil(w[1].mp_slow_start)
  end)
end)

describe("MultiplayerSession game options", function()
  it("refuses dirty tricks when the room's owner switched them off", function()
    local a, b = {}, {}
    local world = {mp_coop = {competitive = true, tricks_off = true},
        mpRivals = function() return true end}
    local why = MultiplayerSession.sabotage.refusal(world, a, b, "handyman", 1)
    assert.equal("dirty tricks are off in this game", why)
    world.mp_coop.tricks_off = nil
    assert.are_not.equal("dirty tricks are off in this game",
        MultiplayerSession.sabotage.refusal(world, a, b, "handyman", 1))
  end)

  it("lets a vaccinated patient go to another hospital, an infected one not", function()
    local patient = {getRoom = function() return nil end}
    assert.is_true(MultiplayerSession.referable(patient))
    patient.infected = true
    local ok, why = MultiplayerSession.referable(patient)
    assert.is_false(ok)
    assert.equal("infected patients stay", why)
    -- (An epidemic's end vaccinates them and leaves them infected.)
    patient.vaccinated = true
    assert.is_true(MultiplayerSession.referable(patient))
  end)

  it("refuses research offers when research sharing is off", function()
    local world = {hospitals = {{}, {}}, mp_coop = {sharing_off = true},
        mpMayTrade = function() return true end}
    local old_S = rawget(_G, "_S")
    rawset(_G, "_S", {multiplayer_window = {}})
    local ok, why = MultiplayerSession.default_handlers.offer_research(world,
        {hospital = 1, to = 2, items = "e:x", price = 0})
    rawset(_G, "_S", old_S)
    assert.is_false(ok)
    assert.equal("research sharing is off in this game", why)
  end)

  -- A map one row of four plots: hospital 1 owns plot 1, hospital 2 plot 4.
  local function plot_world(coop)
    local owner = {1, 0, 0, 2}
    local th = {
      size = function() return 4, 1 end,
      getPlotCount = function() return 5 end,
      getCellFlags = function(_, x, _, t) t = t or {}; t.parcelId = x; return t end,
      getPlotOwner = function(_, plot) return owner[plot] or 0 end,
      isParcelPurchasable = function(_, plot) return owner[plot] == 0 end,
    }
    local hospitals = {}
    for i = 1, 2 do hospitals[i] = {getPlayerIndex = function() return i end} end
    return {map = {th = th}, hospitals = hospitals, mp_coop = coop,
        getHospitalIndex = function(_, h) return h == hospitals[1] and 1 or 2 end}
  end

  it("auctions only contested plots, every plot or none, as the room's owner chose", function()
    local world = plot_world({})
    -- Plot 2: hospital 1's side, hospital 2's land does not border it.
    assert.same({1}, MultiplayerSession.auctionBidders(world, 2, world.hospitals[1]))
    -- Plot 3 borders hospital 2's land.
    assert.same({1, 2}, MultiplayerSession.auctionBidders(world, 3, world.hospitals[1]))
    world = plot_world({auctions_all = true})
    assert.same({1, 2}, MultiplayerSession.auctionBidders(world, 2, world.hospitals[1]))
    world = plot_world({auctions_off = true})
    assert.same({1}, MultiplayerSession.auctionBidders(world, 3, world.hospitals[1]))
    -- Owned land is not for sale.
    assert.is_nil(MultiplayerSession.auctionBidders(world, 4, world.hospitals[1]))
  end)

  it("gives bots different appetites for a plot, the same on every peer", function()
    local auction = {id = 3, plot = 9}
    local seen = {}
    for i = 1, 8 do
      local a = MultiplayerSession.botAppetite(auction, i)
      assert.is_true(a >= 0 and a <= 1)
      assert.equal(a, MultiplayerSession.botAppetite({id = 3, plot = 9}, i))
      seen[math.floor(a * 4)] = true
    end
    -- (spread out: in at least three of the four quarters)
    local quarters = 0
    for _ in pairs(seen) do quarters = quarters + 1 end
    assert.is_true(quarters >= 3)
  end)

  it("lets at most four bid: the asker and the hospitals nearest the plot", function()
    -- A row of twelve plots: hospital i owns plot i (its camera there), 9 to
    -- 12 are for sale.
    local th = {
      size = function() return 12, 1 end,
      getPlotCount = function() return 13 end,
      getCellFlags = function(_, x, _, t) t = t or {}; t.parcelId = x; return t end,
      getPlotOwner = function(_, plot) return plot <= 8 and plot or 0 end,
      isParcelPurchasable = function(_, plot) return plot > 8 end,
      getCameraTile = function(_, player) return player, 1 end,
    }
    local hospitals = {}
    for i = 1, 8 do hospitals[i] = {getPlayerIndex = function() return i end} end
    local world = {map = {th = th}, hospitals = hospitals, mp_coop = {auctions_all = true},
        getHospitalIndex = function(_, h)
          for i, x in ipairs(hospitals) do if x == h then return i end end
        end}
    assert.same({1, 8, 7, 6}, MultiplayerSession.auctionBidders(world, 12, hospitals[1]))
    assert.same({7, 8, 6, 5}, MultiplayerSession.auctionBidders(world, 9, hospitals[7]))
  end)

  it("tops the auction's time up to 10 s with a bid, never lowers it", function()
    local hospitals = {{balance = 100000}, {balance = 100000}}
    local world = {hospitals = hospitals, mp_coop = {},
        getHospitalIndex = function(_, h) return h == hospitals[1] and 1 or 2 end}
    local ticks = function(seconds) return math.ceil(seconds * 1000 / 18) end
    local left = function(a) return (a.limit - a.frames) * 18 / 1000 end
    -- 15 s to the first bid; hospital 2 bids after 2 s: still 13 s left.
    world.mp_auction = {id = 1, bid = 1000, step = 100, leader = 1, bidders = {1, 2}, bids = {[1] = 1000},
        out = {}, frames = ticks(2), limit = ticks(15)}
    local bid = MultiplayerSession.default_handlers.auction_bid
    local saved = _G.TheApp
    _G.TheApp = {} -- no mp_session: nothing logged
    local ok1 = bid(world, {hospital = 2, auction = 1, amount = 1100})
    local frames1, left1 = world.mp_auction.frames, left(world.mp_auction)
    -- 3 s later (10 s left), hospital 1 bids: 10 s.
    world.mp_auction.frames = ticks(3)
    local ok2 = bid(world, {hospital = 1, auction = 1, amount = 1200})
    local left2 = left(world.mp_auction)
    -- 8 s later (2 s left): back up to 10 s.
    world.mp_auction.frames = ticks(8)
    local ok3 = bid(world, {hospital = 2, auction = 1, amount = 1300})
    local left3 = left(world.mp_auction)
    _G.TheApp = saved
    assert.is_true(ok1 and ok2 and ok3)
    assert.equal(0, frames1)
    assert.is_true(math.abs(left1 - 13) < 0.05)
    assert.is_true(math.abs(left2 - 10) < 0.05)
    assert.is_true(math.abs(left3 - 10) < 0.05)
  end)

  -- Argus, 2026-11-15: matroftt borrowed for each bid and paid the loan back
  -- at once; he led three auctions for one plot and could pay for none.
  local function money_world(balances, loans)
    local hospitals = {}
    for i, balance in ipairs(balances) do
      local h = {balance = balance, loan = loans[i] or 0, value = 100000, name = "H" .. i}
      function h.receiveMoney(self, amount) self.balance = self.balance + amount end
      function h.spendMoney(self, amount) self.balance = self.balance - amount end
      function h.purchasePlot(self, plot, cost)
        if cost > self.balance then return false end
        self.balance, self.plot = self.balance - cost, plot
        return true
      end
      hospitals[i] = h
    end
    return {hospitals = hospitals, mp_coop = {},
        getHospitalIndex = function(_, h)
          for i, x in ipairs(hospitals) do if x == h then return i end end
        end}
  end
  local function with_texts(f)
    local saved_S, saved_app = rawget(_G, "_S"), rawget(_G, "TheApp")
    rawset(_G, "_S", {transactions = {}, multiplayer_window = {auction_sold = "Plot %d sold to %s for $%d.",
        auction_not_sold = "Plot %d was not sold.", auction_not_paid = "Plot %d was not sold: %s could not pay the $%d bid.",
        auction_loan_note = "The bank lent you $%d to pay for plot %d."}})
    rawset(_G, "TheApp", {}) -- no mp_session: nothing logged
    local ok, err = pcall(f)
    rawset(_G, "_S", saved_S)
    rawset(_G, "TheApp", saved_app)
    assert(ok, err)
  end

  it("goes on with a waiting room exactly as saved after a load", function()
    -- (A game that loads alone, as in a quorum repair, must go on as those
    -- that did not load: the same step and game hour, the map untouched.)
    local waiting = {kind = "build_room", peer = 2, seq = 7, step = 105, retry_at_hour = 50, retries = 3}
    local late = {kind = "build_room", peer = 1, seq = 4, step = 90}
    local world = {mp_retries = {["2:7"] = waiting, ["1:4"] = late},
        map = {th = setmetatable({}, {__index = function() error("the map is not touched") end})}}
    local session = {pending = {}}
    MultiplayerSession._resumeRetries(session, world, 100)
    assert.equal(2, #session.pending)
    assert.same({105, 50, 3}, {waiting.step, waiting.retry_at_hour, waiting.retries})
    assert.equal(101, late.step)
  end)

  it("counts the map's tile flags and lists the messages for a desync's dump", function()
    local cells = {[1] = {passable = true}, [2] = {passable = true, avoidTile = true}}
    local th = {size = function() return 2, 1 end,
        getCellFlags = function(_, x, _, t)
          for k in pairs(t) do t[k] = nil end
          for k, v in pairs(cells[x]) do t[k] = v end
          return t
        end}
    local h1 = {}
    local world = {map = {th = th}, hospitals = {h1},
        getHospitalIndex = function(_, h) return h == h1 and 1 or nil end,
        ui = {bottom_panel = {allMessageIcons = function()
          return {{mp_id = 3, type = "personality", hospital = h1, timer = 12}, {type = "mp_vote"}}
        end}}}
    local counts = MultiplayerSession.flagCounts(world)
    assert.truthy(counts:find("passable=2/", 1, true))
    assert.truthy(counts:find("avoidTile=1/2069", 1, true)) -- (2 * 1031 + 1 * 7)
    assert.truthy(counts:find("buildable=0/0", 1, true))
    assert.equal("3:personality:1:12,nil:mp_vote:-:nil", MultiplayerSession.messageList(world))
  end)

  it("keeps the money for the bid a hospital leads with: no loan paid back below it", function()
    with_texts(function()
      local world = money_world({8000, 8000}, {10000, 10000})
      world.mp_auction = {id = 4, plot = 13, bid = 6000, step = 400, leader = 1, bidders = {1, 2},
          bids = {[1] = 6000}, out = {}, frames = 0, limit = 100}
      local loan = MultiplayerSession.default_handlers.loan
      local ok1, why1 = loan(world, {hospital = 1, amount = -5000})
      local ok2 = loan(world, {hospital = 2, amount = -5000})
      world.mp_auction = nil
      local ok4 = loan(world, {hospital = 1, amount = -5000})
      assert.is_false(ok1)
      assert.equal("leading an auction", why1)
      assert.is_true(ok2 and ok4)
      assert.same({3000, 3000}, {world.hospitals[1].balance, world.hospitals[2].balance})
    end)
  end)

  -- Argus, 2026-11-24: owed the bank $9,000; bots repaid in steps of $1000.
  it("moves a loan in steps of $5000, or repays an odd sum owed at once", function()
    with_texts(function()
      local world = money_world({20000, 20000}, {9000, 10000})
      local loan = MultiplayerSession.default_handlers.loan
      local h1, h2 = world.hospitals[1], world.hospitals[2]
      local ok1, why1 = loan(world, {hospital = 2, amount = -2000})
      local ok2, why2 = loan(world, {hospital = 2, amount = 3000})
      assert.is_false(ok1)
      assert.equal("not in steps of $5000", why1)
      assert.is_false(ok2)
      assert.equal("not in steps of $5000", why2)
      assert.is_true(loan(world, {hospital = 2, amount = -5000}))
      assert.is_true(loan(world, {hospital = 2, amount = 10000}))
      assert.same({15000, 25000}, {h2.loan, h2.balance})
      -- An odd sum from an older game: a step of $5000, then the rest at once.
      assert.is_true(loan(world, {hospital = 1, amount = -5000}))
      assert.equal(4000, h1.loan)
      assert.is_false(loan(world, {hospital = 1, amount = -1000}))
      assert.is_true(loan(world, {hospital = 1, amount = -4000}))
      assert.same({0, 11000}, {h1.loan, h1.balance})
    end)
  end)

  it("lends a winner short of money the rest; one the bank cannot help is named", function()
    with_texts(function()
      local pass = MultiplayerSession.default_handlers.auction_pass
      -- $2175 left of a $7175 bid: the bank lends $5000 and the plot is sold.
      local world = money_world({2175, 50000}, {0, 0})
      world.mp_auction = {id = 13, plot = 13, bid = 7175, step = 400, leader = 1, bidders = {1, 2},
          bids = {[1] = 7175, [2] = 6775}, out = {}, frames = 0, limit = 100}
      assert.is_true(pass(world, {hospital = 2, auction = 13}))
      local h = world.hospitals[1]
      assert.is_nil(world.mp_auction)
      assert.same({13, 5000, 0}, {h.plot, h.loan, h.balance})
      assert.equal("Plot 13 sold to H1 for $7175.", MultiplayerSession.auctionResult(world.mp_auction_last))
      -- The loan at its limit (a third of $100000 and $10000): not sold,
      -- and the players are told why.
      world = money_world({2175, 50000}, {40000, 0})
      world.mp_auction = {id = 14, plot = 13, bid = 7175, step = 400, leader = 1, bidders = {1, 2},
          bids = {[1] = 7175, [2] = 6775}, out = {}, frames = 0, limit = 100}
      assert.is_true(pass(world, {hospital = 2, auction = 14}))
      h = world.hospitals[1]
      assert.same({nil, 40000, 2175}, {h.plot, h.loan, h.balance})
      assert.equal("Plot 13 was not sold: H1 could not pay the $7175 bid.",
          MultiplayerSession.auctionResult(world.mp_auction_last))
    end)
  end)
end)

describe("Evil handyman hints", function()
  require("date")
  local sabotage = MultiplayerSession.sabotage

  it("wonders at most once in 14 days, however many evil handymen there are", function()
    local said = {}
    local old_tell, old_S = MultiplayerSession.tellPlayer, _G._S
    MultiplayerSession.tellPlayer = function(_, hospital, text, longer)
      said[#said + 1] = {hospital = hospital, text = text, longer = longer}
    end
    _G._S = {multiplayer_window = {sabotage_handyman_hint = {"one", "two", "three"}}}
    local ok, err = pcall(function()
      local mine, theirs = {}, {}
      local world = {game_date = Date(3, 3, 1, 0)}
      local a = {hospital = mine, mp_saboteur = {}}
      local b = {hospital = mine, mp_saboteur = {}}
      local c = {hospital = theirs, mp_saboteur = {}}
      sabotage.hint(world, a)
      world.game_date = Date(3, 3, 12, 0)
      sabotage.hint(world, b) -- 11 days after a's: not again
      sabotage.hint(world, c) -- another hospital: its own 14 days
      world.game_date = Date(3, 3, 15, 0)
      sabotage.hint(world, a) -- 14 days after a's first: the next words
      world.game_date = Date(3, 3, 26, 0)
      sabotage.hint(world, b)
      world.game_date = Date(3, 3, 29, 0)
      sabotage.hint(world, a)
      assert.equal(4, #said)
      assert.same({mine, "one", 2}, {said[1].hospital, said[1].text, said[1].longer})
      assert.same({theirs, "one"}, {said[2].hospital, said[2].text})
      assert.same({mine, "two"}, {said[3].hospital, said[3].text})
      assert.same({mine, "three"}, {said[4].hospital, said[4].text})
      assert.is_nil(b.mp_saboteur.hints)
    end)
    MultiplayerSession.tellPlayer, _G._S = old_tell, old_S
    assert(ok, err)
  end)
end)

describe("The win video's letter", function()
  it("is the win fax's words, after a greeting", function()
    local old_S = _G._S
    _G._S = {letter = {dear_player = "Dear %s"}}
    local ok, err = pcall(function()
      local jan = {name = "JAN"}
      local fax = {{text = "Congratulations!"}, {text = "First!"}, {text = "Lobby, or watch?"},
          choices = {{text = "Back to the lobby"}}}
      -- A race won: the fax comes after the video, its question in the letter.
      assert.same({"Dear JAN", "Congratulations!", "First!", "Lobby, or watch?"},
          MultiplayerSession.winLetter(fax, jan))
      -- Answered "Back to the lobby": without the question.
      assert.same({"Dear JAN", "Congratulations!", "First!"}, MultiplayerSession.winLetter(fax, jan, true))
      -- A fax with its own greeting (a shared hospital won) keeps it.
      local shared = {{text = "Dear JAN + ARGUS", greeting = true}, {text = "Well done!"}, {text = "No next level."}}
      assert.same({"Dear JAN + ARGUS", "Well done!"}, MultiplayerSession.winLetter(shared, jan, true))
      assert.is_nil(MultiplayerSession.winLetter(nil, jan))
    end)
    _G._S = old_S
    assert(ok, err)
  end)
end)

describe("The header's name on a player's colour", function()
  it("is dark on light colours, white on the blue", function()
    -- (Jan, 2026-12-01: the white menu font on the white hospital's colour.)
    local function rgb(r, g, b) return {red = r, green = g, blue = b} end
    assert.is_true(MultiplayerSession.darkText(rgb(236, 236, 236)))  -- white
    assert.is_true(MultiplayerSession.darkText(rgb(232, 186, 52)))   -- yellow
    assert.is_true(MultiplayerSession.darkText(rgb(152, 152, 152)))  -- black, lightened
    assert.is_false(MultiplayerSession.darkText(rgb(70, 120, 235)))  -- blue
  end)
end)
