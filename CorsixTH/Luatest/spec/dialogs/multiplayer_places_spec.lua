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

-- The room's places: a click on a line acts on the player on that line. The
-- server knows players by peer number, and an assistant has one but no line
-- of its own, so after an assistant the line and the peer number differ
-- (Argus, 2026-11-21: a click acted on another player, some colours and
-- teams could not be changed).
describe("Multiplayer room places", function()
  setup(function()
    require("corsixth")
    require("class_test_base")
    require("TH")
    require("utility")
    require("mp_session")
    require("window")
    require("dialogs/resizable")
    require("dialogs/resizables/multiplayer")
  end)

  -- The host (peer 1) with an assistant (peer 2), Ann (peer 3) and a bot
  -- (peer 4): lines 1 to 3 are peers 1, 3 and 4, as _updateRoom lists them.
  local function room_window()
    local sent = {}
    local lobby = {
      room = {peer = "1", free = "1"},
      players = {
        [1] = {peer = "1", name = "Host", owner = "1", colour = "1", team = "1"},
        [2] = {peer = "2", name = "Bot Agnes", bot = "1", assists = "1", colour = "1", team = "1"},
        [3] = {peer = "3", name = "Ann", colour = "2", team = "1"},
        [4] = {peer = "4", name = "Bot Bert", bot = "1", colour = "3", team = "2"},
      },
    }
    function lobby.isFreeRoom() return true end
    function lobby.isOwner() return true end
    function lobby.canAddBots() return true end
    function lobby.setSeat(_, colour, team, peer) sent[#sent + 1] = {"seat", colour, team, peer} end
    function lobby.removeBot(_, peer) sent[#sent + 1] = {"remove", peer} end
    function lobby.addBot() sent[#sent + 1] = {"add"} end
    local window = setmetatable({lobby = lobby, row_peer = {1, 3, 4}}, {__index = _G["UIMultiplayer"]})
    -- The colour menu (UIMultiplayer:_placeMenu): what it lists, and its
    -- callback, to pick an item as a click would.
    function window._placeMenu(_, i, items, callback, current)
      window.menu = {line = i, items = items, callback = callback, current = current}
    end
    -- (Where the colour menu goes: under the line's colour button.)
    local panel = {panel_for_sprite = {x = 400, y = 40, w = 30, h = 25}}
    window.colour_buttons, window.place_buttons = {panel, panel, panel}, {panel, panel, panel}
    return window, sent
  end

  -- (clickColour names the colours: these strings.)
  local old_S
  before_each(function()
    old_S = rawget(_G, "_S")
    rawset(_G, "_S", {multiplayer_window = {colour_with = "%s (with %s)",
        colour_names = {"Yellow", "Red", "Purple", "White", "Green", "Blue", "Teal", "Black"}}})
  end)
  after_each(function() rawset(_G, "_S", old_S) end)

  it("lets the host change a bot's colour on its line, from the colour menu", function()
    local window, sent = room_window()
    window:clickColour(3)
    assert.are.equal(3, window.menu.current)
    -- (Who has each colour: the host and Ann, not the assistant.)
    assert.are.equal("Yellow (with Host)", window.menu.items[1].text)
    assert.are.equal("Red (with Ann)", window.menu.items[2].text)
    assert.are.equal("White", window.menu.items[4].text)
    window.menu.callback(nil, 5)
    assert.are.same({{"seat", 5, nil, "4"}}, sent)
  end)

  it("gives the team to the bot on the line, not to the player with that peer number", function()
    local window, sent = room_window()
    window:clickTeam(3)
    assert.are.same({{"seat", nil, 3, "4"}}, sent)
  end)

  it("never changes another person's colour or team, not even for the host", function()
    local window, sent = room_window()
    window:clickColour(2)
    window:clickTeam(2)
    assert.is_nil(window.menu)
    assert.are.same({}, sent)
  end)

  it("takes away the bot on the line, not the player with that peer number", function()
    local window, sent = room_window()
    window:clickPlace(3)
    assert.are.same({{"remove", "4"}}, sent)
  end)

  it("lets a person pick a saved hospital nobody else has in a continued game", function()
    local window = room_window()
    local lobby, picked = window.lobby, {}
    lobby.room = {peer = "1", ["continue"] = "1"}
    function lobby.isFreeRoom() return false end
    function lobby.savedHospitals()
      return {{name = "ANN", colour = 3, team = 1, room_for = 1}, {name = "CAT", colour = 5, team = 2, room_for = 1}}
    end
    function lobby.pickSavedHospital(_, index) picked[#picked + 1] = index end
    lobby.players = {
      [1] = {peer = "1", name = "Zed", owner = "1", colour = "3", team = "1", seat = "1"},
      [3] = {peer = "3", name = "Cat", colour = "5", team = "2", seat = "2"},
    }
    window.row_peer = {1, 3}
    _S.multiplayer_window.saved_hospital = "%s: %s"
    -- (Not another person's line.)
    window:clickColour(2)
    assert.is_nil(window.menu)
    window:clickColour(1)
    assert.are.equal(1, window.menu.current)
    assert.are.equal("Purple: ANN", window.menu.items[1].text)
    assert.are.equal("Green: CAT (with Cat)", window.menu.items[2].text)
    assert.is_true(window.menu.items[2].disabled)
    window.menu.callback(nil, 1)
    assert.are.same({1}, picked)
  end)

  it("still changes the host's own colour without a peer", function()
    local window, sent = room_window()
    window:clickColour(1)
    window.menu.callback(nil, 2)
    assert.are.same({{"seat", 2, nil, nil}}, sent)
  end)

  -- Jan (peer 1) alone with bots on TRIAGE: the hospitals go in colour
  -- order, so with his colour 1 he was always hospital 1, the front, and a
  -- bot's colour shared its hospital (2026-12-19).
  local function bots_room()
    local window, sent = room_window()
    local lobby = window.lobby
    lobby.room = {peer = "1", free = "1", level = "12"}
    lobby.players = {
      [1] = {peer = "1", name = "Jan", owner = "1", colour = "1", team = "1"},
      [2] = {peer = "2", name = "Bot Agnes", bot = "1", colour = "2", team = "1"},
      [3] = {peer = "3", name = "Bot Bertie", bot = "1", colour = "3", team = "1"},
      [4] = {peer = "4", name = "Ann", colour = "4", team = "1"},
    }
    lobby.roomLayout = _G["MultiplayerLobby"].roomLayout
    -- (An assistant could be added: the column beside the line does it,
    -- not the menu; Jan, 2026-12-19.)
    function lobby.mayAddAssistant() return true end
    function lobby.swapPlace(_, peer) sent[#sent + 1] = {"swap", peer} end
    window.row_peer = nil -- (another room's lines)
    window.row_peer = window:rowPeers()
    local S = _S.multiplayer_window
    S.move_to_hospital = "Move to hospital %d (swap with %s)"
    S.kick_player = "Remove %s"
    S.bot_menu_easy, S.bot_menu_normal, S.bot_menu_hard = "Easy", "Normal", "Hard"
    function window._placeMenu(_, i, items, callback, current)
      window.menu = {line = i, items = items, callback = callback, current = current}
    end
    return window, sent
  end

  it("moves a person to a hospital only bots play, from their own line's menu", function()
    local window, sent = bots_room()
    window:playerMenu(1)
    local texts = {}
    for _, item in ipairs(window.menu.items) do texts[#texts + 1] = item.text end
    -- (Not Ann's hospital: a person plays it.)
    assert.are.same({"Move to hospital 2 (swap with Bot Agnes)", "Move to hospital 3 (swap with Bot Bertie)"}, texts)
    window.menu.callback(nil, 2)
    assert.are.same({{"swap", 3}}, sent)
  end)

  it("offers a bot's hospital on the bot's line too, for any person", function()
    local window, sent = bots_room()
    function window.lobby.isOwner() return false end
    function window.lobby.canAddBots() return false end
    window:playerMenu(2)
    assert.are.equal(1, #window.menu.items)
    assert.are.equal("Move to hospital 2 (swap with Bot Agnes)", window.menu.items[1].text)
    window.menu.callback(nil, 1)
    assert.are.same({{"swap", 2}}, sent)
    -- Another person's line: nothing to swap (and no host to remove them).
    window.menu = nil
    window:playerMenu(4)
    assert.is_nil(window.menu)
  end)

  it("moves nobody to another line after a swap, and never offers a hospital a person shares", function()
    local window = bots_room()
    local lobby = window.lobby
    -- Jan takes colour 3 (after the swap with Bertie): Bertie plays
    -- hospital 1, Agnes 2, Jan 3, Ann 4.
    lobby.players[1].colour, lobby.players[3].colour = "3", "1"
    assert.are.same({1, 2, 3, 4}, window:rowPeers())
    -- Ann shares Agnes's hospital: Jan may only move to Bertie's.
    lobby.players[4].colour = "2"
    window.row_peer = window:rowPeers()
    local places = window:swapPlaces()
    assert.are.equal(1, #places)
    assert.are.same({text = "Move to hospital 1 (swap with Bot Bertie)", peer = 3}, places[1])
    -- One hospital for everybody: no places to move to, lines by peer.
    lobby.summary = {mode = "shared"}
    assert.are.same({}, window:swapPlaces())
    assert.are.same({1, 2, 3, 4}, window:rowPeers())
  end)

  -- Jan, 2026-12-22 and 2026-12-23: a click on a team button moved players
  -- to other lines (at once, then two seconds later), so the next click
  -- changed somebody else's team.
  it("keeps every player on their line when teams and colours change", function()
    local window, sent = room_window()
    local players = window.lobby.players
    -- (A new room window: the place numbers, without the assistant.)
    window.row_peer = nil
    window.row_peer = window:rowPeers()
    assert.are.same({1, 3, 4}, window.row_peer)
    -- The bot's team, clicked round and round, always the same bot's.
    for team = 1, 4 do
      window:clickTeam(3)
      assert.are.equal("4", sent[#sent][4])
      players[4].team = tostring(team)
      players[4].colour = tostring(5 - team)
      window.row_peer = window:rowPeers()
      assert.are.same({1, 3, 4}, window.row_peer)
    end
  end)

  it("takes a player who left off the lines, and adds new ones after the rest", function()
    local window = room_window()
    local players = window.lobby.players
    players[3] = nil
    window.row_peer = window:rowPeers()
    assert.are.same({1, 4}, window.row_peer)
    -- (The server gives a new player the lowest free number.)
    players[3] = {peer = "3", name = "Bot Clive", bot = "1", colour = "2", team = "1"}
    players[5] = {peer = "5", name = "Eve", colour = "4", team = "1"}
    window.row_peer = window:rowPeers()
    assert.are.same({1, 4, 3, 5}, window.row_peer)
    -- One who becomes an assistant has no line of their own.
    players[3].assists = "1"
    assert.are.same({1, 4, 5}, window:rowPeers())
  end)
end)
