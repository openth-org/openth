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

-- What the bots in a person's hospital do: a switch for each job, a shared
-- command, and the room's "Allied bots build" option as everybody's limit
-- (Argus and Jan, 2026-11-21).
require("corsixth")
require("class_test_base")
require("date")
require("mp_session")

local MultiplayerSession = _G["MultiplayerSession"]
local handlers = MultiplayerSession.default_handlers

describe("Assistant jobs", function()
  local function make(helpers_off)
    local a, b = {name = "A"}, {name = "B"}
    local world = {hospitals = {a, b}, mp_coop = {players = 2, helpers_off = helpers_off}}
    return world, a, b
  end

  it("has the defaults of a new game", function()
    local world, a = make()
    local may = MultiplayerSession.assistantMay
    assert.is_true(may(world, a, "build"))
    assert.is_true(may(world, a, "hire"))
    assert.is_false(may(world, a, "replace"))
    assert.is_false(may(world, a, "faxes"))
    assert.is_true(may(world, a, "loan"))
    assert.is_false(may(world, a, "auctions"))
  end)

  it("switches a job of the sender's hospital only", function()
    local world, a, b = make()
    assert.is_true(handlers.assistant_job(world, {hospital = 1, job = "hire", on = "0"}))
    assert.is_true(handlers.assistant_job(world, {hospital = 1, job = "faxes", on = "1"}))
    assert.is_false(MultiplayerSession.assistantMay(world, a, "hire"))
    assert.is_true(MultiplayerSession.assistantMay(world, a, "faxes"))
    assert.is_true(MultiplayerSession.assistantMay(world, b, "hire"))
    assert.is_false(MultiplayerSession.assistantMay(world, b, "faxes"))
    assert.is_true(handlers.assistant_job(world, {hospital = 1, job = "hire", on = 1}))
    assert.is_true(MultiplayerSession.assistantMay(world, a, "hire"))
  end)

  it("refuses an unknown job", function()
    local world, a = make()
    local ok, why = handlers.assistant_job(world, {hospital = 1, job = "prices", on = "1"})
    assert.is_false(ok)
    assert.are.equal("no such job", why)
    assert.is_nil(a.mp_assistant)
  end)

  it("never lets bots build when the game options say they do not", function()
    local world, a = make(true)
    assert.is_false(MultiplayerSession.assistantMay(world, a, "build"))
    local ok, why = handlers.assistant_job(world, {hospital = 1, job = "build", on = "1"})
    assert.is_false(ok)
    assert.are.equal("bots do not build in this game", why)
    assert.is_false(MultiplayerSession.assistantMay(world, a, "build"))
    -- (Switching it off is fine, and the other jobs are as before.)
    assert.is_true(handlers.assistant_job(world, {hospital = 1, job = "build", on = "0"}))
    assert.is_true(MultiplayerSession.assistantMay(world, a, "hire"))
  end)
end)

-- A person who leaves a hospital their assistant bots share: the bots play it
-- on as their own (its goals count, it bids at auctions), and no hold waits
-- for it any more (Jan, 2026-11-28: everybody waited for Matroftt, who had
-- left, to close his annual report).
describe("A person leaving their assistant", function()
  local old_s, old_tell
  before_each(function()
    old_s, old_tell = _G._S, MultiplayerSession.tellOthers
    _G._S = {multiplayer_window = {player_away_note = "away %s", player_back_note = "back %s",
        player_away_bots_note = "bots play for %s", player_back_bots_note = "%s plays again"}}
  end)
  after_each(function() _G._S, MultiplayerSession.tellOthers = old_s, old_tell end)

  -- Peers 1 (person) and 2 (bot) in hospital 1, peer 3 (person) in hospital 2.
  local function session(coop, players)
    local issued = {}
    local s = setmetatable({
      world = {hospitals = {{name = "A"}, {name = "B"}}, mp_coop = coop},
      peers = {0, 1, 2, 3}, peer_id = 1,
      lobby = {peer_hospital = {[1] = 1, [2] = 1, [3] = 2}, game_players = players or {
          {peer = 1, bot = false}, {peer = 2, bot = true}, {peer = 3, bot = false}}},
      issue = function(_, cmd) issued[#issued + 1] = cmd end,
      peer_name = function(p) return "P" .. p end,
    }, {__index = MultiplayerSession})
    return s, issued
  end

  it("marks the hospital as played by its bots once its people are gone", function()
    local s, issued = session({players = 2})
    s.peer_id, s.peers = 2, {0, 2, 3} -- (peer 1 left; the bot is the lowest peer now)
    s:_markPlayerAway(1, "Matroftt")
    assert.equal(1, #issued)
    assert.equal(1, issued[1].seat)
    assert.equal(1, issued[1].bots)
    -- In a race too (a person without an assistant gets a stand-in there).
    s, issued = session({players = 2, competitive = true})
    s.peer_id, s.peers = 2, {0, 2, 3}
    s:_markPlayerAway(1)
    assert.equal(1, issued[1].bots)
    s.peers = {0, 2}
    s:_markPlayerAway(3)
    assert.equal(1, #issued)
  end)

  it("is not away while a person of the hospital is still there", function()
    local s, issued = session({players = 2}, {{peer = 1, bot = false}, {peer = 2, bot = false}, {peer = 3, bot = false}})
    s.peer_id, s.peers = 2, {0, 2, 3}
    s:_markPlayerAway(1)
    assert.same({}, issued)
  end)

  it("keeps the hospital's goals and auctions, and no hold waits for it", function()
    local said = {}
    MultiplayerSession.tellOthers = function(_, _, text) said[#said + 1] = text end
    local world = {hospitals = {{name = "A"}, {name = "B"}}, mp_coop = {players = 2},
        _mpStepFrames = function() return 1 end}
    assert.is_true(handlers.player_away(world, {seat = 1, away = 1, bots = 1, name = "M"}))
    local a = world.hospitals[1]
    assert.is_nil(a.mp_player_away)
    assert.is_true(a.mp_people_left)
    local hold = MultiplayerSession.startHold(world, "year")
    assert.same({[2] = true}, hold.waiting)
    world.mp_hold = nil
    -- Back: waited for again.
    assert.is_true(handlers.player_away(world, {seat = 1, away = 0, name = "M"}))
    assert.is_nil(a.mp_people_left)
    hold = MultiplayerSession.startHold(world, "year")
    assert.same({[1] = true, [2] = true}, hold.waiting)
    assert.same({"bots play for M", "M plays again"}, said)
    -- (Gone while a hold is on: it stops waiting for them.)
    assert.is_true(handlers.player_away(world, {seat = 1, away = 1, bots = 1, name = "M"}))
    local ticking = setmetatable({world = world, log = function() end}, {__index = MultiplayerSession})
    ticking:tickHold()
    assert.same({[2] = true}, world.mp_hold.waiting)
  end)
end)

-- A repair during the year's end reloads the game and closes this player's
-- annual report unread: nobody could close it any more, and everybody
-- waited out the countdown for "Waiting on  to close the annual report".
describe("The year-end hold after a repair", function()
  local old_wait, old_report
  before_each(function()
    old_wait, old_report = rawget(_G, "UIMultiplayerHoldWait"), rawget(_G, "UIAnnualReport")
    _G.UIMultiplayerHoldWait = setmetatable({}, {__call = function() return {close = function() end} end})
    _G.UIAnnualReport = {}
  end)
  after_each(function() _G.UIMultiplayerHoldWait, _G.UIAnnualReport = old_wait, old_report end)

  local function setup(report_open)
    local mine, other = {name = "A"}, {name = "B"}
    local windows = {}
    if report_open then windows[_G.UIAnnualReport] = {} end
    local ui = {hospital = mine,
        getWindow = function(_, class_) return windows[class_] end,
        addWindow = function(_, w) windows[_G.UIMultiplayerHoldWait] = w end}
    local world = {hospitals = {mine, other}, ui = ui,
        mp_hold = {id = 3, kind = "year", waiting = {[1] = true, [2] = true}, msgs = {}}}
    local issued = {}
    local s = setmetatable({world = world, issue = function(_, cmd) issued[#issued + 1] = cmd end},
        {__index = MultiplayerSession})
    return s, world, issued, windows
  end

  it("says this player is done when their report is gone", function()
    local s, world, issued, windows = setup(false)
    s:syncHold(world)
    assert.equal(1, #issued)
    assert.equal("hold_done", issued[1].kind)
    assert.equal(3, issued[1].hold)
    assert.equal(3, s.hold_done_sent)
    -- (Waiting for the others is still shown.)
    assert.is_not_nil(windows[_G.UIMultiplayerHoldWait])
  end)

  it("leaves it to the player while the report is open", function()
    local s, world, issued = setup(true)
    s:syncHold(world)
    assert.same({}, issued)
  end)
end)

-- A new game stands still until the people have read the level's briefing
-- (Argus, 2026-12-14: in the first minutes nobody reads it).
describe("The briefing hold", function()
  local old_wait
  before_each(function()
    old_wait = rawget(_G, "UIMultiplayerHoldWait")
    _G.UIMultiplayerHoldWait = setmetatable({}, {__call = function() return {close = function() end} end})
  end)
  after_each(function() _G.UIMultiplayerHoldWait = old_wait end)

  local function setup(at_start, hours)
    local windows, shown = {}, {}
    local ui = {hospital = nil, windows = shown,
        getWindow = function(_, class_) return windows[class_] end,
        addWindow = function(_, w) windows[_G.UIMultiplayerHoldWait] = w end}
    local world = {hospitals = {{name = "A"}, {name = "B"}, {name = "Bot"}}, ui = ui,
        mp_coop = {players = 3, bot_hospitals = {[3] = true}}, mp_hours = hours or 0,
        atStartDate = function() return at_start end,
        user_actions_allowed = true,
        getHospitalIndex = function(self, h)
          for i, x in ipairs(self.hospitals) do if x == h then return i end end
        end,
        _mpStepFrames = function() return 1 end}
    ui.hospital = world.hospitals[1]
    local issued = {}
    local s = setmetatable({world = world, log = function() end,
        issue = function(_, cmd) issued[#issued + 1] = cmd end}, {__index = MultiplayerSession})
    return s, world, issued, shown
  end

  it("starts at a new game's first step, for the people's hospitals, once", function()
    local s, world, _, shown = setup(true)
    shown[1] = {mp_briefing = true}
    s:tickHold()
    assert.equal("brief", world.mp_hold.kind)
    assert.same({[1] = true, [2] = true}, world.mp_hold.waiting)
    assert.is_true(world.mp_briefed)
    -- The map is tinted meanwhile (a quarter of the pause blue), not when paused anyway.
    local rects = {}
    local canvas = {drawRect = function(_, colour, x, y, w, h) rects[#rects + 1] = {colour, x, y, w, h} end}
    local ui = world.ui
    ui.app = {world = world}
    MultiplayerSession.drawHoldTint(ui, canvas, 640, 480)
    assert.same({{MultiplayerSession.HOLD_TINT, 0, 0, 640, 480}}, rects)
    assert.equal(64, math.floor(MultiplayerSession.HOLD_TINT / 0x1000000))
    world.user_actions_allowed = false
    MultiplayerSession.drawHoldTint(ui, canvas, 640, 480)
    assert.equal(1, #rects)
    world.user_actions_allowed = true
    world.mp_hold = nil
    s:tickHold()
    assert.is_nil(world.mp_hold)
    MultiplayerSession.drawHoldTint(ui, canvas, 640, 480)
    assert.equal(1, #rects)
  end)

  it("does not stop a game continued from a save", function()
    local s, world = setup(false, 0)
    s:tickHold()
    assert.is_nil(world.mp_hold)
    s, world = setup(true, 120)
    s:tickHold()
    assert.is_nil(world.mp_hold)
  end)

  it("says this player is done once their briefing is closed", function()
    local s, world, issued, shown = setup(true)
    shown[1] = {mp_briefing = true}
    s:tickHold()
    assert.same({}, issued)
    shown[1] = nil
    s:tickHold()
    assert.equal(1, #issued)
    assert.equal("hold_done", issued[1].kind)
    assert.equal(world.mp_hold.id, issued[1].hold)
    -- The other player has closed theirs too: the game goes on.
    assert.is_true(handlers.hold_done(world, {hold = world.mp_hold.id, hospital = 1}))
    assert.is_true(handlers.hold_done(world, {hold = world.mp_hold.id, hospital = 2}))
    s.hold_done_sent = world.mp_hold.id
    s:tickHold()
    assert.is_nil(world.mp_hold)
  end)

  -- Argus, 2026-12-23: who is ready and who still reads; the first X says
  -- "ready" and the briefing stays open while others read.
  it("lets a player who is ready read on, and names who is ready", function()
    local s, world, issued, shown = setup(true)
    shown[1] = {mp_briefing = true}
    s:tickHold()
    local ui = world.ui
    ui.app = {world = world}
    local saved = rawget(_G, "TheApp")
    rawset(_G, "TheApp", {mp_session = s})
    local mine = world.hospitals[1]
    local ready, waiting = MultiplayerSession.holdNames(world, mine, false)
    assert.same({}, ready)
    assert.same({"A", "B"}, waiting)
    assert.is_false(MultiplayerSession.keepReading(ui, "year")) -- (another window)
    assert.is_true(MultiplayerSession.keepReading(ui, "brief"))
    assert.equal(1, #issued)
    assert.equal("hold_done", issued[1].kind)
    ready, waiting = MultiplayerSession.holdNames(world, mine, true)
    assert.same({"A"}, ready)
    assert.same({"B"}, waiting)
    -- The second X closes it.
    assert.is_false(MultiplayerSession.keepReading(ui, "brief"))
    assert.equal(1, #issued)
    rawset(_G, "TheApp", saved)
  end)

  it("closes at the first X when nobody else reads", function()
    local s, world, issued, shown = setup(true)
    shown[1] = {mp_briefing = true}
    s:tickHold()
    world.mp_hold.waiting[2] = nil
    world.ui.app = {world = world}
    local saved = rawget(_G, "TheApp")
    rawset(_G, "TheApp", {mp_session = s})
    assert.is_false(MultiplayerSession.keepReading(world.ui, "brief"))
    assert.equal(1, #issued)
    rawset(_G, "TheApp", saved)
  end)
end)

-- A bot that takes a place in the race at the year end: its fax holds
-- nothing. It made the year's hold a win hold waiting for an answer to the
-- bot's fax, and the person who had closed their report waited five minutes
-- (ageekhere on eu2, 2026-12-21).
describe("A bot's place in the race", function()
  local function make()
    return {hospitals = {{name = "A"}, {name = "BOT B"}, {name = "C"}},
        mp_coop = {players = 3, bot_hospitals = {[2] = true}},
        _mpStepFrames = function() return 1 end,
        getHospitalIndex = function(self, h)
          for i, x in ipairs(self.hospitals) do if x == h then return i end end
        end}
  end

  it("does not turn the year's hold into a win hold", function()
    local world = make()
    local hold = MultiplayerSession.startHold(world, "year")
    assert.same({[1] = true, [3] = true}, hold.waiting)
    local limit = hold.limit
    assert.equal(hold, MultiplayerSession.startHold(world, "win", 41, 2))
    assert.equal("year", hold.kind)
    assert.same({}, hold.msgs)
    assert.equal(limit, hold.limit)
    -- The people close their reports: the game goes on.
    assert.is_true(handlers.hold_done(world, {hold = hold.id, hospital = 1}))
    assert.is_true(handlers.hold_done(world, {hold = hold.id, hospital = 3}))
    local ticking = setmetatable({world = world, log = function() end, syncHold = function() end},
        {__index = MultiplayerSession})
    ticking:tickHold()
    assert.is_nil(world.mp_hold)
  end)

  it("starts no hold of its own", function()
    local world = make()
    assert.is_nil(MultiplayerSession.startHold(world, "win", 41, 2))
    assert.is_nil(world.mp_hold)
  end)

  it("still holds for a person's place, with the year's report", function()
    local world = make()
    local hold = MultiplayerSession.startHold(world, "year")
    MultiplayerSession.startHold(world, "win", 42, 3)
    assert.equal("win", hold.kind)
    assert.same({42}, hold.msgs)
    assert.same({[1] = true, [3] = true}, hold.waiting)
  end)
end)
