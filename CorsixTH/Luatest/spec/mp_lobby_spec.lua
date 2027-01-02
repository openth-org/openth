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
require("date")
require("mp_session")
require("mp_lobby")

local MultiplayerLobby = _G["MultiplayerLobby"]

-- A transport that records what is sent and returns queued server lines.
local function fake_transport()
  return {
    sent = {},
    inbox = {},
    send = function(self, line) self.sent[#self.sent + 1] = line end,
    receive = function(self) return table.remove(self.inbox, 1) end,
    close = function(self) self.closed = true end,
  }
end

local function make_lobby()
  local t = fake_transport()
  local lobby = MultiplayerLobby({transport = t, name = "Alice", build = "b1"})
  return lobby, t
end

describe("MultiplayerLobby", function()
  it("encodes like the server and the lockstep commands", function()
    assert.equal("JOIN password= room=Ward%207",
        MultiplayerLobby.encode("JOIN", {room = "Ward 7", password = ""}))
    assert.equal("READY ready=1", MultiplayerLobby.encode("READY", {ready = true}))
    local verb, f = MultiplayerLobby.decode("ERROR code=bad_password text=Wrong%20password")
    assert.equal("ERROR", verb)
    assert.same({code = "bad_password", text = "Wrong password"}, f)
    assert.equal("LIST", (MultiplayerLobby.decode("LIST")))
  end)

  it("names hospitals in capitals, Russian ones too", function()
    assert.equal("JAN", MultiplayerLobby.capitals("Jan"))
    assert.equal("АЛЁНА", MultiplayerLobby.capitals("Алёна"))
    assert.equal("ПЁТР ЩУКИН", MultiplayerLobby.capitals("Пётр Щукин"))
    assert.equal("ҐАНОК ЇЖАК", MultiplayerLobby.capitals("ґанок їжак"))
    assert.equal("小明", MultiplayerLobby.capitals("小明"))
    -- (Accented letters stay small: the bitmap font has few such capitals.)
    assert.equal("MARíA", MultiplayerLobby.capitals("María"))
  end)

  it("names speeds as the speed menu does, in the player's language", function()
    local saved = rawget(_G, "_S")
    _G._S = {menu_options_game_speed = {and_then_some_more = "    (%1%) Еще быстрее",
        max_speed = "  (%1%) MAX SPEED  "}}
    assert.equal("Еще быстрее", MultiplayerLobby.speedName("And then some more"))
    assert.equal("MAX SPEED", MultiplayerLobby.speedName("Max speed"))
    assert.equal("Warp", MultiplayerLobby.speedName("Warp"))
    _G._S = saved
  end)

  it("caps speed requests at the room's maximum", function()
    assert.equal("Pause", MultiplayerLobby.clampSpeed("Pause", "Normal"))
    assert.equal("Slower", MultiplayerLobby.clampSpeed("Slower", "Normal"))
    assert.equal("Normal", MultiplayerLobby.clampSpeed("And then some more", "Normal"))
    assert.equal("Max speed", MultiplayerLobby.clampSpeed("Speed Up", "Max speed"))
  end)

  it("names a save after its name, the saver and the game date, fit for any file system", function()
    assert.equal("TEAM TOWN Jan y3-m12-d21", MultiplayerLobby.saveLabel("TEAM TOWN", "Jan", 3, 12, 21))
    assert.equal("Final round Argus y1-m03-d05", MultiplayerLobby.saveLabel("  Final  round ", "Argus", 1, 3, 5))
    -- Russian and Ukrainian letters in Latin ones; a name in capitals stays in capitals.
    assert.equal("Alyona", MultiplayerLobby.fileSafe("Алёна"))
    assert.equal("ZHENYA Yizhak", MultiplayerLobby.fileSafe("ЖЕНЯ Їжак"))
    assert.equal("Bolnitsa Matroftt y2-m01-d30",
        MultiplayerLobby.saveLabel("Больница", "Matroftt", 2, 1, 30))
    -- Characters a file name cannot have go; a name with nothing left is left out.
    assert.equal("Jan's room no 1", MultiplayerLobby.fileSafe("Jan's room: no. 1?"))
    assert.equal("ab-b_c", MultiplayerLobby.fileSafe('a/b\\-b_c<>|*"'))
    assert.equal("y4-m06-d01", MultiplayerLobby.saveLabel("医院", nil, 4, 6, 1))
    assert.equal("CROSSROADS y4-m06-d01", MultiplayerLobby.saveLabel("CROSSROADS", "", 4, 6, 1))
    -- The date the save box starts with is not written twice (Jan, 2026-11-21);
    -- another date typed into the name stays.
    assert.equal("MOUNT EVEREST Jan y1-m07-d16",
        MultiplayerLobby.saveLabel("MOUNT EVEREST y1-m07-d16", "Jan", 1, 7, 16))
    assert.equal("MOUNT EVEREST y1-m07-d15 Jan y1-m07-d16",
        MultiplayerLobby.saveLabel("MOUNT EVEREST y1-m07-d15", "Jan", 1, 7, 16))
    -- At most 40 letters of the name, 20 of the player.
    local long = MultiplayerLobby.saveLabel(string.rep("x", 60), string.rep("p", 30), 1, 1, 1)
    assert.equal(string.rep("x", 40) .. " " .. string.rep("p", 20) .. " y1-m01-d01", long)
  end)

  it("parses server addresses", function()
    assert.same({"example.org", 47800}, {MultiplayerLobby.parseAddress("example.org")})
    assert.same({"10.0.0.2", 5000}, {MultiplayerLobby.parseAddress(" 10.0.0.2:5000 ")})
    assert.same({"::1", 47801}, {MultiplayerLobby.parseAddress("[::1]:47801")})
    assert.is_nil(MultiplayerLobby.parseAddress(""))
  end)

  it("says hello, then lists the rooms once welcomed", function()
    local lobby, t = make_lobby()
    assert.equal("HELLO build=b1 name=Alice proto=1", t.sent[1])
    assert.equal("connecting", lobby.state)
    t.inbox = {"WELCOME id=7 proto=1 server=0.1",
      "ROOM build_ok=1 level=1 locked=1 max=2 mode=shared players=1 room=Ward%207 state=lobby",
      "ROOMS_END count=1"}
    lobby:poll()
    assert.equal("connected", lobby.state)
    assert.equal("LIST", t.sent[2])
    assert.equal(1, #lobby.rooms)
    assert.equal("Ward 7", lobby.rooms[1].room)
  end)

  it("tracks the room, its players and the pacing summary", function()
    local lobby, t = make_lobby()
    local events = {}
    lobby:addListener(function(_, event) events[#events + 1] = event end)
    t.inbox = {"WELCOME id=1 proto=1",
      "JOINED difficulty=full level=2 max=2 mode=coop owner=0 peer=2 room=r",
      "PLAYER name=Bob owner=1 peer=1 ready=0 rtt=12",
      "PLAYER name=Alice owner=0 peer=2 ready=0 rtt=30",
      "LOBBY count=2 delay=3 latency=162 max=2 speed=Max%20speed"}
    lobby:poll()
    assert.equal("in_room", lobby.state)
    assert.is_false(lobby:isOwner())
    assert.equal("Bob", lobby.players[1].name)
    assert.equal("30", lobby.players[2].rtt)
    assert.equal("Max speed", lobby.summary.speed)
    assert.same({"connected", "joined", "lobby"}, events)
    t.inbox = {"OWNER"}
    lobby:poll()
    assert.is_true(lobby:isOwner())
  end)

  it("answers pings and keeps errors", function()
    local lobby, t = make_lobby()
    t.inbox = {"WELCOME id=1 proto=1", "PING id=5", "ERROR code=room_full text=The%20room%20is%20full"}
    lobby:poll()
    assert.truthy(table.concat(t.sent, "\n"):find("PONG id=5", 1, true))
    assert.equal("room_full", lobby.error.code)
    assert.equal("connected", lobby.state)
  end)

  it("shows a bot's chat as far as the player's BOT CHAT setting lets it", function()
    local person, bot = {name = "Bob"}, {name = "Bot Agnes", bot = "1"}
    local hello, answer = {text = "hi", banter = "1"}, {text = "done"}
    for _, setting in ipairs({"all", "useful", "off"}) do
      assert.is_true(MultiplayerLobby.chatShown(setting, hello, person)) -- people always
      assert.is_true(MultiplayerLobby.chatShown(setting, hello, nil)) -- the server's notes
    end
    assert.is_true(MultiplayerLobby.chatShown("all", hello, bot))
    assert.is_true(MultiplayerLobby.chatShown(nil, hello, bot)) -- (no setting: all)
    assert.is_false(MultiplayerLobby.chatShown("useful", hello, bot))
    assert.is_true(MultiplayerLobby.chatShown("useful", answer, bot))
    assert.is_false(MultiplayerLobby.chatShown("off", answer, bot))
    -- A bot's answer to this player (re=, or a private line) shows even
    -- with BOT CHAT off; an answer to somebody else and small talk do not.
    assert.is_true(MultiplayerLobby.chatShown("off", {text = "yes", re = "2"}, bot, 1, 2))
    assert.is_true(MultiplayerLobby.chatShown("useful", {text = "psst", to = "2"}, bot, 1, 2))
    assert.is_true(MultiplayerLobby.chatShown("off", {text = "yes", to = "2", re = "2"}, bot, 1, 2))
    -- (Not what it writes to them by itself. Argus, 2026-12-23.)
    assert.is_false(MultiplayerLobby.chatShown("off", {text = "psst", to = "2"}, bot, 1, 2))
    assert.is_false(MultiplayerLobby.chatShown("off", {text = "yes", re = "3"}, bot, 1, 2))
    assert.is_false(MultiplayerLobby.chatShown("off", {text = "team", to = "2,3", team = "1"}, bot, 1, 2))
    assert.is_false(MultiplayerLobby.chatShown("off", {text = "hi", re = "2", banter = "1"}, bot, 1, 2))
    -- The default ("auto", or "all" from before it): no small talk once the
    -- game has three bots or more; "every" shows it anyway.
    for _, setting in ipairs({"auto", "all"}) do
      assert.is_true(MultiplayerLobby.chatShown(setting, hello, bot, 2))
      assert.is_false(MultiplayerLobby.chatShown(setting, hello, bot, 3))
      assert.is_true(MultiplayerLobby.chatShown(setting, answer, bot, 3))
    end
    assert.is_true(MultiplayerLobby.chatShown("every", hello, bot, 5))
    -- Hidden lines do not reach the chat list.
    local saved, saved_chat = _G.TheApp, rawget(_G, "UIMultiplayerChat")
    _G.TheApp = {config = {multiplayer_bot_chat = "useful"}}
    rawset(_G, "UIMultiplayerChat", {colourOf = function(_, is_bot) return is_bot and "grey" or "blue" end})
    local lobby, t = make_lobby()
    t.inbox = {"WELCOME id=1 proto=1",
      "JOINED difficulty=full level=2 max=3 mode=coop owner=1 peer=1 room=r",
      "PLAYER name=Alice owner=1 peer=1 ready=0 rtt=0",
      "PLAYER bot=1 name=Bot%20Agnes owner=0 peer=2 ready=1 rtt=0",
      "LOBBY count=2 delay=3 latency=0 max=3 speed=Normal",
      "CHAT banter=1 name=Bot%20Agnes peer=2 text=Hello%20everybody",
      "CHAT name=Bot%20Agnes peer=2 text=Your%20ward%20is%20ready",
      "CHAT banter=1 name=Alice peer=1 text=hi"}
    lobby:poll()
    assert.is_true(lobby:_isPerson("1"))
    assert.is_false(lobby:_isPerson("2")) -- (a bot)
    assert.is_false(lobby:_isPerson("0")) -- (the server's own lines: "Anna joined")
    _G.TheApp = saved
    rawset(_G, "UIMultiplayerChat", saved_chat)
    -- (The chat history keeps the same lines, and who is a bot.)
    assert.equal(2, lobby.chat_history_count)
    assert.equal("Bot Agnes: Your ward is ready", lobby.chat_history[1].text)
    assert.is_true(lobby.chat_history[1].bot)
    assert.equal("Alice: hi", lobby.chat_history[2].text)
    assert.is_false(lobby.chat_history[2].bot)
    assert.truthy(lobby.chat_history[2].time:match("^%d%d:%d%d$"))
    assert.equal(2, #lobby.chat)
    assert.equal("Your ward is ready", lobby.chat[1].text)
    assert.equal("hi", lobby.chat[2].text)
  end)

  it("gives up when the server refuses the hello", function()
    local lobby, t = make_lobby()
    t.inbox = {"ERROR code=protocol text=old"}
    lobby:poll()
    assert.equal("closed", lobby.state)
    assert.is_true(t.closed)
  end)

  it("offers the release a server asks for, but only from GitHub", function()
    local lobby, t = make_lobby()
    local url = "https://github.com/openth-org/openth/releases/tag/mp-test-6d85201a"
    t.inbox = {"ERROR code=build_mismatch need=210d8203 release=mp-test-6d85201a text=Other%20game" ..
        "%20version url=" .. url}
    lobby:poll()
    assert.equal("closed", lobby.state)
    assert.same({release = "mp-test-6d85201a", url = url}, MultiplayerLobby.downloadOffer(lobby.error))
    assert.is_nil(MultiplayerLobby.downloadOffer(nil))
    assert.is_nil(MultiplayerLobby.downloadOffer({code = "protocol", url = url}))
    assert.is_nil(MultiplayerLobby.downloadOffer({code = "build_mismatch"}))
    for _, bad in ipairs({"http://github.com/x", "https://github.com.evil.example/x",
        'https://github.com/x" & calc & "', "https://github.com/x;rm", "https://github.com/x$(id)",
        "https://github.com/x y", "file:///etc/passwd"}) do
      assert.is_nil(MultiplayerLobby.downloadOffer({code = "build_mismatch", url = bad}), bad)
    end
  end)

  it("lets the owner add and remove bots where the server runs them", function()
    local lobby, t = make_lobby()
    t.inbox = {"WELCOME id=1 proto=1", "JOINED bots=1 max=4 mode=coop owner=0 peer=2 room=r",
      "PLAYER name=Bob owner=1 peer=1 ready=0 rtt=12",
      "PLAYER bot=1 name=Bot%20Agnes owner=0 peer=2 ready=1 rtt=0",
      "LOBBY count=2 max=4 starting=1"}
    lobby:poll()
    assert.is_false(lobby:canAddBots()) -- not the owner
    assert.equal("1", lobby.players[2].bot)
    assert.equal("1", lobby.summary.starting)
    t.inbox = {"OWNER"}
    lobby:poll()
    assert.is_true(lobby:canAddBots())
    lobby:addBot()
    assert.equal("BOT add=1", t.sent[#t.sent])
    lobby:removeBot(2)
    assert.equal("BOT remove=2", t.sent[#t.sent])
    -- A server without bots does not say bots=1.
    lobby.room.bots = nil
    assert.is_false(lobby:canAddBots())
  end)

  it("knows this player's team mates still in a race of two teams", function()
    local lobby = make_lobby()
    local h = {{}, {}, {}, {}}
    local teams = {1, 2, 1, 2}
    local world = {hospitals = h, mpTeam = function(_, hosp)
      for i, x in ipairs(h) do if x == hosp then return teams[i] end end
    end}
    -- Peers 1..4 at hospitals 1, 3, 2, 4: peer 1 and peer 3 are not team mates.
    lobby.peer_hospital = {1, 3, 2, 4}
    lobby.game_players = {
      {peer = 1, connected = true}, {peer = 2, connected = true},
      {peer = 3, connected = true}, {peer = 4, connected = true},
    }
    assert.same({2}, lobby:teamMates(world, 1))
    assert.same({4}, lobby:teamMates(world, 3))
    lobby.game_players[2].connected = false -- left the game
    assert.same({}, lobby:teamMates(world, 1))
    teams = nil -- not a race of two teams
    world.mpTeam = function() return nil end
    assert.same({}, lobby:teamMates(world, 3))
    -- Co-op (no race): every other player still there is an ally.
    world.mp_coop = {players = 4}
    assert.same({1, 4}, lobby:teamMates(world, 3))
    assert.is_true(MultiplayerLobby.alliesWord(world))
    -- A race of single hospitals: nobody.
    world.mp_coop.competitive = true
    assert.same({}, lobby:teamMates(world, 3))
    -- A race of teams says "team".
    world.mp_coop.teams = {1, 2, 1, 2}
    assert.is_false(MultiplayerLobby.alliesWord(world))
  end)

  it("works out the mode from the colours and teams, like the server", function()
    assert.equal("shared", MultiplayerLobby.deriveMode({{1, 1}, {1, 1}}))
    assert.equal("coop", MultiplayerLobby.deriveMode({{1, 1}, {2, 1}, {2, 1}}))
    assert.equal("competitive", MultiplayerLobby.deriveMode({{1, 1}, {2, 2}, {3, 3}}))
    assert.equal("teams", MultiplayerLobby.deriveMode({{1, 1}, {2, 1}, {3, 2}}))
    assert.equal("teamshared", MultiplayerLobby.deriveMode({{1, 1}, {1, 1}, {2, 2}}))
    assert.equal("mixed", MultiplayerLobby.deriveMode({{1, 1}, {1, 1}, {2, 2}, {3, 3}}))
  end)

  it("gives every colour a hospital", function()
    -- Two people share red (2), white (4) has one: hospitals in colour order.
    local layout = MultiplayerLobby.layout({1, 2, 3}, {[1] = 4, [2] = 2, [3] = 2}, {[1] = 1, [2] = 1, [3] = 1})
    assert.equal("coop", layout.mode)
    assert.equal(2, layout.count)
    assert.same({[1] = 2, [2] = 1, [3] = 1}, layout.peer_hospital)
    assert.same({2, 4}, layout.colours)
    assert.is_nil(layout.teams)
    -- Everybody alone races alone (no teams).
    layout = MultiplayerLobby.layout({1, 2}, {[1] = 1, [2] = 3}, {[1] = 1, [2] = 2})
    assert.equal("competitive", layout.mode)
    assert.is_nil(layout.teams)
    -- 2 against 1 against 1: three teams, one hospital shared.
    layout = MultiplayerLobby.layout({1, 2, 3, 4}, {[1] = 1, [2] = 1, [3] = 2, [4] = 3},
        {[1] = 1, [2] = 1, [3] = 2, [4] = 3})
    assert.equal("mixed", layout.mode)
    assert.same({[1] = 1, [2] = 1, [3] = 2, [4] = 3}, layout.peer_hospital)
    assert.same({1, 2, 3}, layout.teams)
    -- Two teams of two hospitals each: team mates are neighbours on the map.
    local MAP41 = {{55, 62}, {71, 62}, {56, 72}, {72, 72}}
    layout = MultiplayerLobby.layout({1, 2, 3, 4}, {[1] = 1, [2] = 2, [3] = 3, [4] = 4},
        {[1] = 1, [2] = 1, [3] = 2, [4] = 2}, function(count) return count == 4 and MAP41 end)
    assert.equal("teams", layout.mode)
    assert.same({[1] = 1, [2] = 3, [3] = 2, [4] = 4}, layout.peer_hospital)
    assert.same({1, 2, 1, 2}, layout.teams)
    assert.same({1, 3, 2, 4}, layout.colours)
  end)

  it("goes back to the main menu with a word when the demo's files cannot open the server's game", function()
    local saved = {app = rawget(_G, "TheApp"), S = rawget(_G, "_S"), load = rawget(_G, "LoadGame"),
        persist = package.loaded.persist}
    local menu_message
    local app = {using_demo_files = true, mp_starting = 1, mp_starting_ms = 1,
        loadMainMenu = function(_, message) menu_message = message end}
    rawset(_G, "TheApp", app)
    rawset(_G, "_S", {multiplayer_window = {demo_not_supported = "Needs the full game"}})
    rawset(_G, "LoadGame", function() end) -- refused: no new world
    package.loaded.persist = {decompress = function(data) return data end}
    local lobby, t = make_lobby()
    app.mp_lobby = lobby
    t.inbox = {"WELCOME id=1 proto=1"}
    lobby:poll()
    local ok, err = pcall(lobby._loadShared, lobby, {}, 0, "save")
    rawset(_G, "TheApp", saved.app)
    rawset(_G, "_S", saved.S)
    rawset(_G, "LoadGame", saved.load)
    package.loaded.persist = saved.persist
    assert.is_true(ok, tostring(err))
    assert.same({"Needs the full game"}, menu_message)
    assert.equal("closed", lobby.state)
    assert.is_true(t.closed)
    assert.equal("QUIT", t.sent[#t.sent])
    assert.is_nil(app.mp_lobby)
    assert.is_nil(app.mp_starting)
  end)

  it("leaves a room and asks for the room list again", function()
    local lobby, t = make_lobby()
    t.inbox = {"WELCOME id=1 proto=1", "JOINED max=2 mode=shared owner=1 peer=1 room=r"}
    lobby:poll()
    lobby:leaveRoom()
    assert.equal("connected", lobby.state)
    assert.is_nil(lobby.room)
    assert.equal("LIST", t.sent[#t.sent])
    assert.equal("LEAVE", t.sent[#t.sent - 1])
  end)

  it("sends its state to the server's log when held for a desync another game found", function()
    local lobby, t = make_lobby()
    local sent = {}
    local session = {lobby = lobby, step = 1703, world = {},
        send_diagnostics = function(step, text) sent[#sent + 1] = {step, text} end}
    local saved_app, saved_diag = rawget(_G, "TheApp"), MultiplayerSession.diagnostics
    _G.TheApp = {mp_session = session}
    MultiplayerSession.diagnostics = function() return "state" end
    lobby:_onHOLD({why = "desync", step = "1703"})
    assert.same({{1703, "state"}}, sent)
    assert.equal("HELD step=1703", t.sent[#t.sent])
    -- (The game that found it sent its state then; a rejoin is no desync.)
    session.desync = {step = 1703}
    lobby:_onHOLD({why = "desync", step = "1703"})
    session.desync = nil
    lobby:_onHOLD({why = "rejoin", step = "1703"})
    assert.equal(1, #sent)
    _G.TheApp, MultiplayerSession.diagnostics = saved_app, saved_diag
  end)

  it("offers an assistant to one's own hospital, the owner's to anybody's", function()
    local saved = rawget(_G, "_S")
    rawset(_G, "_S", {multiplayer_window = {assistant_named = "%s (%s's assistant)",
        bot_named = "%s (%s)", bot_kind_normal = "normal bot"}})
    local ok, err = pcall(function()
      local lobby, t = make_lobby()
      -- Bea in Alice's room (Alice owns it): Alice has an assistant, Bea not.
      t.inbox = {"WELCOME id=1 proto=1", "JOINED bots=1 free=1 max=2 mode=coop peer=2 room=r",
        "PLAYER colour=1 name=Alice owner=1 peer=1 team=1",
        "PLAYER colour=2 name=Bea peer=2 team=1",
        "PLAYER assists=1 bot=1 colour=1 name=Bot%20Agnes peer=3 team=1",
        "LOBBY assisted=1 assistants=1 count=3 max=2 open=0 room=r"}
      lobby:poll()
      assert.equal("Bot Agnes (Alice's assistant)", lobby:botLine(lobby.players[3]))
      assert.equal(3, tonumber(lobby:assistantOf(1).peer))
      assert.is_nil(lobby:assistantOf(2))
      -- Bea: one for herself, none for Alice (who has one, and is not hers).
      assert.is_true(lobby:mayAddAssistant(2))
      assert.is_false(lobby:mayAddAssistant(1))
      assert.is_false(lobby:mayAddAssistant(3))
      lobby:addAssistant(2)
      assert.equal("BOT assist=2", t.sent[#t.sent])
      -- Hers starting (the server names her): not again; another bot
      -- starting does not stop her.
      lobby.summary.assisted, lobby.summary.starting = "1,2", "1"
      assert.is_false(lobby:mayAddAssistant(2))
      lobby.summary.assisted = "1"
      assert.is_true(lobby:mayAddAssistant(2))
      lobby.summary.starting = nil
      -- A full room of eight still has room for her assistant: it takes no
      -- place. Not once the game has its most players (16, assistants too).
      for peer = 4, 8 do lobby.players[peer] = {peer = tostring(peer), name = "P" .. peer, bot = "1"} end
      assert.is_true(lobby:mayAddAssistant(2))
      for peer = 9, 16 do lobby.players[peer] = {peer = tostring(peer), name = "P" .. peer, bot = "1"} end
      assert.is_false(lobby:mayAddAssistant(2))
      lobby.players[16] = nil
      assert.is_true(lobby:mayAddAssistant(2))
      -- Not in a saved game.
      lobby.room.free = nil
      assert.is_false(lobby:mayAddAssistant(2))
    end)
    rawset(_G, "_S", saved)
    assert(ok, err)
  end)

  -- eu2 2026-12-23: one player had Fractured Bones for men and women; every
  -- such patient put their game out of sync with the others'.
  describe("the rules every player shares", function()
    local function make_app()
      return {
        config = {grant_wage_increase = true, free_build_mode = false, player_name = "Boku",
          disable_fractured_bones_females = false, alien_dna_only_by_emergency = false,
          alien_dna_must_stand = false, alien_dna_can_knock_on_doors = true, pregnancy = true},
        diseases = {alien_dna = {must_stand = false, only_emergency = false}},
      }
    end

    it("are the same whatever a player has set, and theirs come back", function()
      local lobby, app = make_lobby(), make_app()
      lobby:shareRules(app, {grant_wage_increase = "0", free_build_mode = "0"})
      assert.is_true(app.config.disable_fractured_bones_females)
      assert.is_true(app.config.alien_dna_only_by_emergency)
      assert.is_true(app.config.alien_dna_must_stand)
      assert.is_false(app.config.alien_dna_can_knock_on_doors)
      assert.is_false(app.config.pregnancy) -- (a game option of the room, off)
      assert.is_false(app.config.grant_wage_increase)
      assert.are.same({must_stand = true, only_emergency = true}, app.diseases.alien_dna)
      assert.are.equal("Boku", app.config.player_name)
      lobby:restoreRules(app)
      assert.are.same(make_app(), app)
      lobby:restoreRules(app) -- (nothing left to restore)
      assert.are.same(make_app(), app)
      lobby:shareRules(app, {pregnancy = "1"})
      assert.is_true(app.config.pregnancy)
      lobby:restoreRules(app)
      assert.are.same(make_app(), app)
    end)

    it("are the game's defaults", function()
      local defaults = require("config_finder").config_defaults()
      for name, value in pairs(MultiplayerLobby.PATIENT_RULES) do
        assert.are.equal(defaults[name], value)
      end
    end)
  end)
end)
