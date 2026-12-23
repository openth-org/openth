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

corsixth.require("mp_lobby")
corsixth.require("mp_pack")

--! Multiplayer lobby window, opened from the main menu. Shows one of four
--! views depending on the lobby state: connect to a server, pick or create a
--! room, a running game's places to take, or wait in a room until the host
--! starts the game.
class "UIMultiplayer" (UIResizable)

---@class UIMultiplayer: UIResizable
---@operator call: UIMultiplayer
local UIMultiplayer = _G["UIMultiplayer"] ---@type UIMultiplayer

local col = {
  bg             = Colours.PanelDefault,
  button         = Colours.PanelDefault,
  setting        = Colours.Setting,
  setting_active = Colours.SettingActive,
  title          = Colours.Title,
  caption        = Colours.Caption,
  textbox        = Colours.Textbox,
  -- A place's menu (UIMultiplayer:_placeMenu): darker than the room's lines.
  menu           = Colours.Scrollbar,
  menu_hover     = Colours.HotkeyBoxActive,
}

local WIDTH = 420
local ROOM_ROWS = 4
local ROOMS_SCROLL_W = 20
-- The room list's message line (under Join) and the Start new game part.
local ROOMS_STATUS_Y = 40 + ROOM_ROWS * 27 + 38
local NEW_GAME_Y = ROOMS_STATUS_Y + 25
-- The room list asks the server again every few seconds while it is shown.
local ROOMS_REFRESH_MS = 3000

local function view_of(lobby)
  if not lobby or lobby.state == "closed" or lobby.state == "connecting" then return "connect" end
  if lobby.state == "in_room" then return "room" end
  if lobby.seat_choice then return "seats" end
  return "rooms"
end

-- The room's chat (Jan, 2026-11-14): its last rows (a long line wraps onto
-- more), a scrollbar to read back, and a box to type in. 5 rows with up to 6
-- places, one fewer for each place more (Jan: with 8 places the room did
-- not fit a smaller screen), and no more than the screen has room for.
local CHAT_ROWS, CHAT_MIN_ROWS, CHAT_ROW_H = 5, 2, 18
local CHAT_GAP = 33 -- (above the rows, and the box under them)
local CHAT_SCROLL_W = 20
-- (The places view: a line more for each place, as the room view. The
-- room's height without its chat rows.)
local heights = {connect = 225, rooms = 370, room = 295 + CHAT_GAP, seats = 185}
-- The room view has a line per place: 4 in that height, 27 pixels more for
-- each more (a room for up to 8).
local PLACE_H = 27

--! How many places the room view shows: the room's, at least 4.
local function placesOf(lobby)
  local max = lobby and lobby.room and tonumber(lobby.room.max) or 2
  return math.max(4, math.min(MultiplayerLobby.PLACES, max))
end

-- The assistants (bots that help in a person's hospital, no place of their
-- own: Argus, 2026-11-15) in a column beside the room's places, each beside
-- its person (Jan: beside the window, not lines of their own): a button,
-- "yes" (pressed) while the person has one, else "no", as wide as the team button
-- (Argus, 2026-11-26: the bot's name made the window wide for little; 82,
-- not quite the team button's 70, for "ASSISTENTE" in the menu font).
local ASSIST_W = 82
local SIDE_W = ASSIST_W + 5

--! Whether the room view has the assistants' column: a new game, or a saved
--! one being continued, on a server that runs bots.
local function sideColumn(lobby)
  -- (A saved game being continued too: Argus, 2026-11-28.)
  return lobby ~= nil and lobby.room ~= nil and lobby.room.bots == "1" and
      (lobby.room.free == "1" or lobby.room["continue"] == "1")
end

--! How many places a new room on this level may have: as many as the level
--! has hospitals (mp_levels.maxHospitals; a level above the multiplayer
--! levels plays the last one with several hospitals).
local function placesFor(level)
  return math.min(MultiplayerLobby.PLACES, corsixth.require("mp_levels").maxHospitals(tonumber(level) or 1))
end

--! The height of a view of the window.
--! How many rows of the room's chat the room view shows (CHAT_ROWS).
local function chatRows(lobby)
  local places = placesOf(lobby)
  local rows = CHAT_ROWS - math.max(0, places - 6)
  -- (And what the screen has room for, with a margin: the size drawn now,
  -- not the config's, which in fullscreen is the window's. Jan, 2026-11-15:
  -- 2 rows on a screen with room for 5.)
  local video = TheApp and TheApp.video
  local scale = TheApp and TheApp.gfx and TheApp.gfx:getUIScale() or 1
  local ok, _, screen_h = pcall(function() return video:getRenderSize() end)
  if ok and screen_h and screen_h > 0 then
    local free = math.floor(screen_h / scale) - 20 - heights.room - (places - 4) * PLACE_H
    rows = math.min(rows, math.floor(free / CHAT_ROW_H))
  end
  return math.max(CHAT_MIN_ROWS, rows)
end

--! Height the server buttons add to the connect view: one row of two is in
--! heights.connect, each more row adds SERVER_ROW_H.
local SERVER_ROW_H = 36
local function serverRowsExtra()
  return (math.ceil(#UIMultiplayer.SERVERS / 2) - 1) * SERVER_ROW_H
end

local function viewHeight(view, lobby)
  if view == "connect" then
    return heights.connect + serverRowsExtra()
  end
  if view == "seats" then
    return heights.seats + #lobby.seat_choice.seats * PLACE_H
  end
  if view == "room" then
    return heights.room + (placesOf(lobby) - 4) * PLACE_H + chatRows(lobby) * CHAT_ROW_H
  end
  return heights[view]
end

-- The new room's settings as last sent with Create: shown again when the
-- player leaves the room or a game ends, forgotten on Disconnect.
local last_room_form = nil

function UIMultiplayer:UIMultiplayer(ui, status)
  local lobby = TheApp.mp_lobby
  self.view = view_of(lobby)
  -- A server that turned this game version away says where to get its own;
  -- or the game can get it from the server (a game pack, mp_pack.lua).
  self.download = self.view == "connect" and lobby and MultiplayerLobby.downloadOffer(lobby.error)
      or nil
  self.pack_offer = self.view == "connect" and lobby and MultiplayerPack.offer(TheApp, lobby.error)
      or nil
  if self.pack_offer then
    status = self.pack_offer.how == "newer_game" and _S.multiplayer_window.version_newer_game or
        _S.multiplayer_window.version_other
    -- The game has the server's build already: it restarts as it by itself
    -- (once per Connect; onTick), no click on the button.
    if not lobby.switched and MultiplayerPack.switchesBySelf(self.pack_offer, lobby.switches) then
      self.switch_in = 3
      status = _S.multiplayer_window.version_starting
    end
  end
  self:UIResizable(ui, WIDTH + (self.view == "room" and sideColumn(lobby) and SIDE_W or 0),
      viewHeight(self.view, lobby) + ((self.download or self.pack_offer) and 35 or 0), col.bg)
  self.esc_closes = true
  self.resizable = false
  self.modal_class = "main menu"
  self.on_top = true
  self:setDefaultPosition(0.5, 0.25)
  self.default_button_sound = "selectx.wav"
  self.lobby = lobby
  self.seen_version = lobby and lobby.version or 0
  self.status_text = status or ""

  local S = _S.multiplayer_window
  local title
  if self.view == "connect" then
    title = S.caption
  elseif self.view == "rooms" then
    title = S.rooms_caption:format(lobby.address)
  elseif self.view == "seats" then
    title = S.seats_caption:format(lobby.seat_choice.room)
  else
    title = S.room_caption:format(lobby.room.room)
  end
  self:addBevelPanel(20, 10, WIDTH - 40, 20, col.title):setLabel(title).lowered = true

  if self.view == "connect" then
    self:_buildConnect()
  elseif self.view == "rooms" then
    self:_buildRooms()
  elseif self.view == "seats" then
    self:_buildSeats()
  else
    self:_buildRoom()
  end
  -- A line for messages (connecting, errors), shown only while it has one;
  -- in a room they go on the hint's line instead (UIMultiplayer:_updateRoom).
  if self.view ~= "room" then
    local status_y = self.view == "rooms" and ROOMS_STATUS_Y or viewHeight(self.view, lobby) - 75
    self.status_panel = self:addBevelPanel(20, status_y, WIDTH - 40, 20, col.bg)
    self.status_panel.lowered = true
    -- On the connect view the line says where to find people to play with
    -- while it has no message, and opens OpenTH's Discord (Argus,
    -- 2026-12-10: the Discord button alone did not tell them).
    if self.view == "connect" then
      self.discord_hint = self:addBevelPanel(20, status_y, WIDTH - 40, 20, col.bg, col.bg, col.bg)
        :setLabel(_S.multiplayer_window.discord_hint)
        :makeButton(0, 0, WIDTH - 40, 20, nil, function() openURL(UIMainMenu.DISCORD_URL) end)
        :setTooltip(_S.tooltip.multiplayer_window.discord)
    end
    self:setStatus(self.status_text)
  end
  -- The multiplayer tips beside it (main menu only).
  local tips = _G["UITipOfTheDay"]
  if tips and tips.showMultiplayer and not ui.app.world then tips.showMultiplayer(ui, self.width) end
end

--! Replace this window by a fresh one for the current lobby state.
function UIMultiplayer:rebuild(status)
  local ui = self.ui
  self.rebuilding = true
  self:close()
  ui:addWindow(UIMultiplayer(ui, status))
end

function UIMultiplayer:setStatus(text)
  self.status_text = text or ""
  if self.status_panel then
    self.status_panel:setLabel(self.status_text)
    self.status_panel:setVisible(self.status_text ~= "")
    if self.discord_hint then self.discord_hint:setVisible(self.status_text == "") end
  elseif self.hint_panel then
    self:_updateRoom()
  end
end

local function textbox(window, x, y, w, text, limit, input, tooltip)
  local box
  box = window:addBevelPanel(x, y, w, 25, col.textbox, col.bg, col.bg)
    :setAutoClip(true)
    :makeTextbox(function() end, function() end)
    :allowedInput(input):characterLimit(limit):setText(text)
  if tooltip then box.panel:setTooltip(tooltip) end
  return box
end

local function label(window, x, y, w, text)
  local panel = window:addBevelPanel(x, y, w, 25, col.caption, col.bg, col.bg)
  panel:setLabel(text)
  panel.lowered = true
  return panel
end

local function button(window, x, y, w, text, callback, tooltip, colour)
  local b = window:addBevelPanel(x, y, w, 30, colour or col.button):setLabel(text)
      :makeButton(0, 0, w, 30, nil, callback)
  if tooltip then b:setTooltip(tooltip) end
  return b
end

-- Connect view ----------------------------------------------------------------

--! The public servers offered on the connect view, two buttons to a row (at
--! most four fit above Connect). eu2 runs test builds, every other one the
--! stable release; eu2 is the default the first time.
UIMultiplayer.SERVERS = {
  {label = "server_eu1", address = "eu1.openth.org:47800"},
  {label = "server_us1", address = "us1.openth.org:47800"},
  {label = "server_eu2", address = "eu2.openth.org:47800", default = true},
}

--! The address offered when the player has not chosen one yet.
function UIMultiplayer.defaultServer()
  for _, server in ipairs(UIMultiplayer.SERVERS) do
    if server.default then return server.address end
  end
  return UIMultiplayer.SERVERS[1].address
end

function UIMultiplayer:_buildConnect()
  local S, T = _S.multiplayer_window, _S.tooltip.multiplayer_window
  local config = TheApp.config
  local address = (config.multiplayer_server ~= "" and config.multiplayer_server) or
      UIMultiplayer.defaultServer()
  local name = (config.player_name ~= "" and config.player_name) or os.getenv("USER")
      or os.getenv("USERNAME") or "Player"
  label(self, 20, 45, 130, S.server)
  self.address_box = textbox(self, 155, 45, WIDTH - 175, address, 60, {"all"}, T.server)
  label(self, 20, 75, 130, S.name)
  self.name_box = textbox(self, 155, 75, WIDTH - 175, name, 15, {"alpha", "numbers", "misc"}, T.name)
  -- The public servers, one click each (the address can still be typed),
  -- two to a row; one alone on the last row gets the whole row.
  local half = math.floor((WIDTH - 185) / 2)
  local servers = UIMultiplayer.SERVERS
  for i, server in ipairs(servers) do
    local column, row = (i - 1) % 2, math.floor((i - 1) / 2)
    local w = (column == 0 and i == #servers) and (2 * half + 10) or half
    button(self, 155 + column * (half + 10), 108 + row * SERVER_ROW_H, w, S[server.label],
        function(window)
      window.address_box:setText(server.address)
    end, T[server.label])
  end
  -- OpenTH's Discord (where players find each other), under the labels.
  button(self, 20, 108, 130, S.discord, function() openURL(UIMainMenu.DISCORD_URL) end,
      T.discord, UIMainMenu.DISCORD_COLOUR)
  local extra = serverRowsExtra()
  button(self, 20, 185 + extra, 180, S.connect, self.buttonConnect, T.connect)
  button(self, WIDTH - 200, 185 + extra, 180, S.back, self.close)
  local offer = self.pack_offer
  -- The server's version: what to press now, so orange (Jan, 2026-12-22: "I
  -- kept clicking on Connect and didn't notice the other button").
  self.version_button = nil
  if offer and offer.how ~= "newer_game" then
    -- (The server's build, downloaded by the game, or one it has already.)
    local text = offer.how == "download" and
        S.get_version:format(UIMultiplayerDownload.megabytes(offer.size)) or S.switch_version
    self.version_button = button(self, 20, 220 + extra, WIDTH - 40, text, self.buttonGetVersion,
        offer.how == "download" and T.get_version or T.switch_version, UIMultiplayer.VERSION_COLOUR)
  elseif self.download then
    local release = self.download.release ~= "" and self.download.release or S.server_version
    self.version_button = button(self, 20, 220 + extra, WIDTH - 40, S.download:format(release),
        self.buttonDownload, T.download, UIMultiplayer.VERSION_COLOUR)
  end
end

--! The server's-version button's colour: the finger pages' gold.
UIMultiplayer.VERSION_COLOUR = {red = 200, green = 170, blue = 60}

function UIMultiplayer:buttonDownload()
  openURL(self.download.url)
end

--! Get the server's build of the game and restart as it (it joins the
--! server again by itself).
function UIMultiplayer:buttonGetVersion()
  self:_getVersion(1)
end

--!param switches (integer) the restarts for this Connect, with this one
function UIMultiplayer:_getVersion(switches)
  local offer = self.pack_offer
  if not offer then return end
  local address = self.lobby and self.lobby.address ~= "" and self.lobby.address or self.address_box.text
  local name = self.name_box.text
  if offer.how == "download" then
    self.ui:addWindow(UIMultiplayerDownload(self.ui, offer, address, name, switches))
  else
    MultiplayerPack.switchTo(TheApp, offer.how == "switch" and offer.build or nil, address, name,
        switches)
  end
end

function UIMultiplayer:buttonConnect()
  local S = _S.multiplayer_window
  local address, name = self.address_box.text, self.name_box.text
  self:_stopConnecting()
  -- The window keeps working meanwhile (onTick polls); at most 10 seconds for
  -- a server that does not answer (a wrong address).
  local connecting, err = MultiplayerLobby.startConnect(address, name, 10)
  if not connecting then
    self:setStatus(err)
    return
  end
  self.connecting = connecting
  self.connecting_address = address
  -- (The restarts as another build that led to this Connect: none when the
  -- player clicked it; MultiplayerPack.afterStart sets them.)
  connecting.switches = self.switches or 0
  self:setStatus(S.connecting:format(address))
end

function UIMultiplayer:_stopConnecting()
  if self.connecting then MultiplayerTransport.cancelJoin(self.connecting.join) end
  self.connecting = nil
end

--! The connection is made: the lobby takes over (the window shows the rooms
--! once the server has answered).
function UIMultiplayer:_connected(lobby, address, name, switches)
  TheApp.mp_lobby = lobby
  self.lobby = lobby
  lobby.switches = switches
  TheApp.config.multiplayer_server = address
  if name:find("%S") then TheApp.config.player_name = name end
  TheApp:saveConfig()
end

-- Room list view ----------------------------------------------------------------

-- The room list (Argus, 2026-11-26): the rooms at the top, 4 rows with a
-- scrollbar when there are more, Join under them; under "Start new game"
-- the level or a saved game, the password, Create and Disconnect. The new
-- room is named after the player and has as many places as its map.
function UIMultiplayer:_buildRooms()
  local S, T = _S.multiplayer_window, _S.tooltip.multiplayer_window
  self.selected_room = nil
  -- A row for each room shown; the list is filled in by _updateRooms, also
  -- when it comes again from the server (every few seconds), without
  -- disturbing the rest of the window.
  self.room_rows = {}
  self.rooms_first = 1 -- (the room on the first row)
  for i = 1, ROOM_ROWS do
    self.room_rows[i] = self:addBevelPanel(20, 40 + (i - 1) * 27, WIDTH - 40, 25, col.setting, nil, nil, nil,
        col.setting_active)
        :makeToggleButton(0, 0, WIDTH - 40, 25, nil, function(window, state, btn)
          window:selectRoom(window.rooms_first + i - 1, state, btn)
        end)
  end
  -- (Shown only while there are more rooms than rows; the mouse wheel too.)
  local bar_base = self:addBevelPanel(WIDTH - 20 - ROOMS_SCROLL_W, 40, ROOMS_SCROLL_W, ROOM_ROWS * 27 - 2, col.bg)
  bar_base.lowered = true
  self.rooms_scrollbar = bar_base:makeScrollbar(col.setting, function()
    self.rooms_first = self.rooms_scrollbar.value
    self:_updateRooms()
  end, 1, ROOM_ROWS, ROOM_ROWS, 1)
  self.rooms_shown = nil
  self:_updateRooms()
  self.next_rooms_refresh = MultiplayerSession.defaultClock()() + ROOMS_REFRESH_MS
  button(self, 20, 40 + ROOM_ROWS * 27 + 3, WIDTH - 40, S.join, self.buttonJoin)

  -- Start new game: a level from the level browser or a saved game; once
  -- one is chosen it fills the row, with an x beside it to choose again.
  self:addBevelPanel(20, NEW_GAME_Y, WIDTH - 40, 20, col.title):setLabel(S.new_game_caption).lowered = true
  local form = last_room_form or {}
  -- (`new_mode`, `room_name` and `new_max` are for scripted tests only: a
  -- preset of the newcomers' colours and teams, the room's name and its
  -- number of places.)
  self.new_mode = form.mode
  self.room_name = form.room
  self.new_level, self.new_shared = form.level, form.shared
  self.new_max = form.level and math.min(form.max or placesFor(form.level), placesFor(form.level)) or nil
  local y = NEW_GAME_Y + 30
  local half = math.floor((WIDTH - 50) / 2)
  self.level_button = button(self, 20, y, half, S.select_level, self.buttonLevel, T.level)
  self.saves = nil
  self.continue_index = 0
  self.continue_button = button(self, WIDTH - 20 - half, y, half, S.load_game, self.buttonContinue,
      T.continue_game)
  self.new_game_button = button(self, WIDTH - 50, y, 30, "x", self.buttonNewGame)
  if form.continue_path then self:_continueSave(form.continue_path) else self:_showChoice() end

  y = y + 40
  label(self, 20, y, 110, S.password)
  -- The password shows as stars, unless Show is pressed: a streamer's
  -- screen and recorded videos gave it away (3 December 2026).
  self.password_box = textbox(self, 135, y, WIDTH - 155 - 75, form.password or "", 20, {"alpha", "numbers", "misc"},
      T.password)
  self.password_box:setMasked(not form.password_shown)
  self.password_shown = form.password_shown
  self.show_password_button = self:addBevelPanel(WIDTH - 90, y, 70, 25, col.setting, nil, nil, nil,
      col.setting_active):setLabel(S.show_password):makeToggleButton(0, 0, 70, 25, nil,
        function(_, state) self:showPassword(state) end):setTooltip(T.show_password)
  self.show_password_button:setToggleState(self.password_shown and true or false)
  y = heights.rooms - 50
  button(self, 20, y, 180, S.create, self.buttonCreate)
  button(self, WIDTH - 200, y, 180, S.disconnect, self.buttonDisconnect)
end

--! A button's place and width (it moves when a choice fills the row).
local function placeButton(btn, x, w)
  local panel = btn.panel_for_sprite
  panel.x, panel.w = x, w
  btn.x, btn.r = x, x + w
end

--! The Start new game row as chosen: the two buttons; or the level or the
--! saved game across the row, with the x beside it.
function UIMultiplayer:_showChoice()
  local S, T = _S.multiplayer_window, _S.tooltip.multiplayer_window
  local half = math.floor((WIDTH - 50) / 2)
  local save = self.saves and self.saves[self.continue_index]
  local level = not save and self.new_level
  self.level_button:setVisible(not save)
  self.level_button:enable(not save)
  self.continue_button:setVisible(not level)
  self.continue_button:enable(not level)
  self.new_game_button:setVisible(save ~= nil or level ~= nil)
  self.new_game_button:enable(save ~= nil or level ~= nil)
  self.new_game_button:setTooltip(save and T.new_game or nil)
  if level then
    placeButton(self.level_button, 20, WIDTH - 75)
    local name = UIMultiplayerLevels.nameOf(level, self.new_shared, placesFor(level))
    local max = self.new_max or placesFor(level)
    -- (A long map name ends in "..." to fit the button.)
    local font = self.level_button.panel_for_sprite.label_font
    local room = (WIDTH - 75 - 8) * TheApp.gfx:getUIScale()
    local text = S.level_chosen:format(level, name, max)
    local n = #name
    while font and font:sizeOf(text) > room and n > 4 do
      n = n - 1
      while n > 0 and (name:byte(n + 1) or 0) >= 128 and (name:byte(n + 1) or 0) < 192 do n = n - 1 end
      text = S.level_chosen:format(level, (name:sub(1, n):gsub("%s+$", "")) .. "...", max)
    end
    self.level_button:setLabel(text)
  else
    placeButton(self.level_button, 20, half)
    self.level_button:setLabel(S.select_level)
  end
  if save then
    placeButton(self.continue_button, 20, WIDTH - 75)
    self.continue_button:setLabel(S.continue_save:format(save.label))
  else
    placeButton(self.continue_button, WIDTH - 20 - half, half)
    self.continue_button:setLabel(S.load_game)
  end
end

--! How many rows the room list's lines may use, in pixels: narrower while
--! the scrollbar shows.
local function roomRowWidth(scrolling)
  return WIDTH - 40 - (scrolling and ROOMS_SCROLL_W + 5 or 0)
end

--! Show the lobby's room list in the rows (from the scrollbar's place). The
--! selected room stays selected if it is still there.
--! A room's line in the list: the mode's name (nil for a running game) and
--! a function making the line from the room's and the mode's names (each
--! maybe shortened to fit).
function UIMultiplayer.roomLineParts(r)
  local S = _S.multiplayer_window
  local flags = (r.locked == "1" and S.locked or "") .. (r.build_ok == "0" and S.other_build or "")
  if r.state == "running" then
    -- A running game: how many places a newcomer may take, and its level
    -- (the places view names the mode; players and "saved game" left out).
    local places = r.places and S.running_places:format(tonumber(r.places) or 0) or S.running_flag
    return nil, function(name)
      return name .. "   " .. places .. "   " .. S.level:format(tonumber(r.level) or 1) .. flags
    end
  end
  -- (The mode's name as plain text, to be shortened.)
  local mode = tostring(MultiplayerLobby.modeLabel(r.mode)):gsub("^<LocalisedString> Current value:", "")
  return mode, function(name, mode_text)
    return S.room_line:format(name, tonumber(r.players) or 0, tonumber(r.max) or 0,
        mode_text, r.level or "?", flags .. (r["continue"] == "1" and S.saved_flag or ""))
  end
end

--! The finger form's rows for the rooms view (dialogs/touch_form.lua): every
--! room a row of its own (the window shows a few with a scrollbar), the
--! chosen one lighter; a tap on it again joins it. Then the window's other
--! rows (Join, Start new game...).
function UIMultiplayer:touchFormRows(rows)
  -- (Connect view: the server's-version button gold, as on the PC.)
  local version = self.version_button and self.version_button.panel_for_sprite
  if self.view == "connect" and version then
    for _, row in ipairs(rows) do
      for _, cell in ipairs(row.cells) do
        if cell.panel == version then cell.primary = true end
      end
    end
  end
  if self.view == "room" and self.player_panels then return self:_touchRoomRows(rows) end
  if self.view ~= "rooms" or not self.room_rows then return rows end
  local own = {}
  for _, btn in ipairs(self.room_rows) do own[btn.panel_for_sprite] = true end
  local out = {}
  local rooms = self.lobby.rooms or {}
  for i, r in ipairs(rooms) do
    local mode, make = UIMultiplayer.roomLineParts(r)
    out[#out + 1] = {wide = true, cells = {{text = tostring(make(r.room, mode)), x = 0, w = 1,
      on = r.room == self.selected_room,
      action = function()
        if r.room == self.selected_room then
          self:buttonJoin()
        else
          self:selectRoom(i, true)
          self.rooms_shown = nil
          self:_updateRooms()
        end
      end}}}
  end
  if #rooms == 0 then
    out[1] = {cells = {{text = tostring(_S.multiplayer_window.no_rooms), x = 0, w = 1}}}
  end
  for _, row in ipairs(rows) do
    local cells = {}
    for _, cell in ipairs(row.cells) do
      if not own[cell.panel] then cells[#cells + 1] = cell end
    end
    if #cells > 0 then
      row.cells = cells
      out[#out + 1] = row
    end
  end
  return out
end

--! The finger form's rows for a room (Jan, 2026-12-21: "it is not clear
--! what to do, the 'Start game' button should be bold"; "The chat area
--! should be one box"): Start game (or Ready) first and gold, with Leave,
--! Game options and the map; a row for each place (who, colour, team,
--! assistant); what the room plays, the speed and the hint; the chat's last
--! lines in one box and the line to type in. Anything else the window shows
--! comes after.
function UIMultiplayer:_touchRoomRows(rows)
  local S = _S.multiplayer_window
  local cell_of, used = {}, {}
  local title
  for _, row in ipairs(rows) do
    for _, cell in ipairs(row.cells) do
      if cell.panel then cell_of[cell.panel] = cell end
      -- (The captions at the top: the room's name is the form's title; the
      -- assistants' column needs none.)
      if cell.y and cell.y < 30 and not cell.button and not cell.textbox then
        used[cell] = true
        if not title or cell.w > title.w then title = cell end
      end
    end
  end
  local function take(btn_or_panel)
    if not btn_or_panel then return nil end
    local panel = btn_or_panel.panel_for_sprite or btn_or_panel.panel or btn_or_panel
    local cell = cell_of[panel]
    if cell and not used[cell] then
      used[cell] = true
      return cell
    end
    return nil
  end
  local function by_click(fn)
    for _, btn in ipairs(self.buttons) do
      if btn.on_click == fn and btn.panel_for_sprite.visible ~= false then return take(btn) end
    end
    return nil
  end
  local out = {}
  local function add(cells, extra)
    local list = {}
    for _, cell in ipairs(cells) do list[#list + 1] = cell end
    if #list > 0 then
      local row = {cells = list}
      for k, v in pairs(extra or {}) do row[k] = v end
      out[#out + 1] = row
    end
  end
  -- The room's own steps.
  local start = take(self.start_button)
  if start then start.primary = true end
  local ready = not start and take(self.ready_button)
  if ready then ready.primary = true end
  add({start or ready, by_click(self.buttonLeave)})
  add({by_click(self.buttonOptions), by_click(self.buttonRoomMap)})
  -- The places.
  for i, panel in ipairs(self.player_panels) do
    local colour_btn = self.colour_buttons and self.colour_buttons[i]
    local colour
    if colour_btn and colour_btn.panel_for_sprite.visible ~= false then
      -- (Only a square of the colour, no name: room for bigger text. Jan,
      -- 2026-12-22: "just have a small square with the color to save
      -- space".)
      local cp = colour_btn.panel_for_sprite
      local c = colour_btn.touch_colour
      colour = {panel = cp, button = colour_btn, text = "", x = cp.x, y = cp.y, w = 30, h = cp.h,
        swatch = c and MultiplayerSession.colourRGB(c)}
    end
    -- (The assistant's button says "Assistant: yes", its column's caption
    -- being left out.)
    local side = take(self.side_buttons and self.side_buttons[i])
    if side and side.text ~= "" then side.text = tostring(S.assistants_caption) .. ": " .. side.text end
    add({take(self.place_buttons[i]) or take(panel), colour, take(self.team_buttons and self.team_buttons[i]), side})
  end
  -- (What the room plays heads the second column.)
  add({take(self.mode_panel)})
  add({take(self.summary_panel)})
  add({take(self.hint_panel)})
  -- The chat: one box (no gaps between its lines: they take no taps).
  for _, panel in ipairs(self.chat_panels or {}) do take(panel) end
  local lines = {}
  for _, line in ipairs(self.chat_rows or {}) do lines[#lines + 1] = tostring(line) end
  -- (Back through the chat: arrows and swipes on its box, touch_form.lua.)
  local back = math.max(0, math.min(#lines - 1, self.touch_chat_back or 0))
  out[#out + 1] = {span = 2, cells = {{text = "", lines = lines, x = 0, w = 1, back = back,
    scroll = function(n) self.touch_chat_back = math.max(0, math.min(#lines - 1, back + n)) end}}}
  add({take(self.chat_box)})
  -- Anything else.
  for _, row in ipairs(rows) do
    local rest = {}
    for _, cell in ipairs(row.cells) do
      if not used[cell] then rest[#rest + 1] = cell end
    end
    add(rest)
  end
  return out, title and title.text
end

function UIMultiplayer:_updateRooms()
  local S = _S.multiplayer_window
  local rooms = self.lobby.rooms
  local scrolling = #rooms > ROOM_ROWS
  local first = math.max(1, math.min(self.rooms_first or 1, #rooms - ROOM_ROWS + 1))
  self.rooms_first = first
  local lines = {}
  -- A line fits its row (Jan, 2026-11-12: running games' lines ran out of
  -- the list): the mode's name is shortened ("...") first, then the room's
  -- name, which says which room it is, down to 8 bytes at the least.
  local s = TheApp.gfx:getUIScale()
  local font = self.room_rows[1] and self.room_rows[1].panel_for_sprite.label_font or
      TheApp.gfx:loadFontAndSpriteTable("QData", "Font01V", nil, nil, {ttf_shadow = true, apply_ui_scale = true})
  local room_w = (roomRowWidth(scrolling) - 10) * s
  local SHORTEST = 8
  local function cut(text, n) -- the first n bytes, whole letters only (UTF-8), and "..."
    if n >= #text then return text end
    while n > 0 and (text:byte(n + 1) or 0) >= 128 and (text:byte(n + 1) or 0) < 192 do n = n - 1 end
    return (text:sub(1, n):gsub("%s+$", "")) .. "..."
  end
  local function fitted(name, mode, make)
    local line = make(name, mode)
    if mode and font:sizeOf(line) > room_w then
      -- ("Co-op: everybody wins together" is "Co-op" first.)
      local short = mode:match("^(.-)%s*:")
      if short and short ~= "" then
        mode = short
        line = make(name, mode)
      end
    end
    local n, m = #name, mode and #mode or 0
    while font:sizeOf(line) > room_w and (m > SHORTEST or n > SHORTEST) do
      if m > SHORTEST then m = m - 1 else n = n - 1 end
      line = make(cut(name, n), mode and cut(mode, m))
    end
    return line
  end
  for i = 1, math.min(ROOM_ROWS, #rooms - first + 1) do
    local r = rooms[first + i - 1]
    local mode, make = UIMultiplayer.roomLineParts(r)
    lines[i] = fitted(r.room, mode, make)
  end
  -- (Labels are localised strings: compared by their text.)
  local shown = {first .. "/" .. #rooms}
  for i, line in ipairs(lines) do shown[i + 1] = tostring(line) end
  shown = table.concat(shown, "\n")
  if shown == self.rooms_shown then return end
  self.rooms_shown = shown
  -- The scrollbar, and the rows beside it.
  local bar = self.rooms_scrollbar
  if bar then
    bar:setRange(1, math.max(#rooms, ROOM_ROWS), ROOM_ROWS, first)
    bar.base.visible, bar.slider.visible, bar.enabled = scrolling, scrolling, scrolling
  end
  local still_there
  for i, row in ipairs(self.room_rows) do
    placeButton(row, 20, roomRowWidth(scrolling))
    local r = rooms[first + i - 1]
    if i <= #lines then
      row.panel_for_sprite:setLabel(lines[i])
      row:enable(true)
      row:setToggleState(r.room == self.selected_room)
      if r.room == self.selected_room then still_there = true end
    else
      row.panel_for_sprite:setLabel(i == 1 and #rooms == 0 and S.no_rooms or "")
      row:setToggleState(false)
      row:enable(false)
    end
  end
  -- (A selected room scrolled out of sight stays selected.)
  for _, r in ipairs(rooms) do
    if r.room == self.selected_room then still_there = true end
  end
  if not still_there then self.selected_room = nil end
end

--! Select the room at `index` in the lobby's room list (its row, when one
--! shows it, is the toggle button `btn`).
function UIMultiplayer:selectRoom(index, state, btn)
  for _, b in ipairs(self.room_rows or {}) do
    if b ~= btn then b:setToggleState(false) end
  end
  local room = self.lobby.rooms[index]
  self.selected_room = state and room and room.room or nil
end

--! The mouse wheel scrolls the room list (in a room: its chat).
function UIMultiplayer:_scrollRooms(rows)
  local bar = self.rooms_scrollbar
  if not bar or not bar.enabled then return false end
  self.rooms_first = math.max(1, self.rooms_first + rows)
  self:_updateRooms()
  return true
end

function UIMultiplayer:buttonJoin()
  if not self.selected_room then
    self:setStatus(_S.multiplayer_window.select_room)
    return
  end
  self.lobby:joinRoom(self.selected_room, self.password_box.text)
end

--! Select level: the level browser (UIMultiplayerLevels), which opens this
--! window again when done.
function UIMultiplayer:buttonLevel()
  self:_rememberForm()
  local ui = self.ui
  self.rebuilding = true
  self:close()
  ui:addWindow(UIMultiplayerLevels(ui, self.new_level or 1, self.new_level and placesFor(self.new_level) or 4))
end

--! The level browser chose a level (1-12: the campaign's for one shared
--! hospital; with several hospitals a level above the multiplayer levels
--! plays the last). `shared`: it was picked in the campaign's list (only
--! its name: who shares a hospital is picked in the room).
function UIMultiplayer.chooseLevel(level, shared)
  last_room_form = last_room_form or {}
  last_room_form.level = level
  last_room_form.shared = shared or nil
  last_room_form.max = nil
  last_room_form.continue_path = nil
end

--! For scripted tests: the level, as the browser would choose it.
function UIMultiplayer:setLevel(level)
  self.new_level = math.max(1, math.min(12, level))
  self.new_shared = nil
  self.new_max = placesFor(self.new_level)
  self.saves, self.continue_index = nil, 0
  self:_showChoice()
end

--! The password as typed (true) or as stars.
function UIMultiplayer:showPassword(shown)
  self.password_shown = shown or nil
  self.password_box:setMasked(not shown)
end

--! The new room's settings so far (kept while the level browser or the Load
--! MP game window is open, and for the next room).
function UIMultiplayer:_rememberForm()
  local save = self.saves and self.saves[self.continue_index]
  last_room_form = {room = self.room_name, password = self.password_box and self.password_box.text,
      password_shown = self.password_shown,
      mode = self.new_mode, level = self.new_level, shared = self.new_shared, max = self.new_max,
      continue_path = save and save.path}
end

--! Load MP game: the saved multiplayer games in a file list
--! (UILoadMultiplayerGame), which opens this window again when done.
function UIMultiplayer:buttonContinue()
  self:_rememberForm()
  local ui = self.ui
  self.rebuilding = true
  self:close()
  ui:addWindow(UILoadMultiplayerGame(ui))
end

--! The Load MP game window chose a save (its path): the new room continues
--! it (the lobby window shows it when it opens again).
function UIMultiplayer.chooseSave(path)
  last_room_form = last_room_form or {}
  last_room_form.continue_path = path
end

--! The new room continues this save (a path in the multiplayer saves): it
--! decides the level and the number of players.
function UIMultiplayer:_continueSave(path)
  self.saves = MultiplayerLobby.listSaves()
  self.continue_index = 0
  for i, save in ipairs(self.saves) do
    if save.path == path then self.continue_index = i end
  end
  local save = self.saves[self.continue_index]
  if save then
    self.new_level = tonumber(save.info.level) or 1
    self.new_shared = nil
    self.new_max = math.max(2, tonumber(save.info.players) or 2)
  end
  self:_showChoice()
  return save
end

--! x: the level or saved game chosen goes; the two buttons are back.
function UIMultiplayer:buttonNewGame()
  self.saves, self.continue_index = nil, 0
  self.new_level, self.new_shared, self.new_max = nil, nil, nil
  self:_showChoice()
end

--! For scripted tests: choose a saved game by label ("latest": the newest).
function UIMultiplayer:selectContinue(wanted)
  for _, save in ipairs(MultiplayerLobby.listSaves()) do
    if wanted == "latest" or save.label == wanted then
      return self:_continueSave(save.path)
    end
  end
end

--! The new room's name: "<player>'s room", with " 2", " 3"... when a room
--! of that name is there already.
function UIMultiplayer:_freeRoomName(skip)
  local base = (self.lobby.name or "My") .. "'s room"
  local taken = {}
  for _, r in ipairs(self.lobby.rooms or {}) do taken[r.room] = true end
  local n = skip or 1
  while true do
    local name = n == 1 and base or (base .. " " .. n)
    if not taken[name] or n >= 99 then return name, n end
    n = n + 1
  end
end

function UIMultiplayer:buttonCreate()
  local save = self.saves and self.saves[self.continue_index]
  if not save and not self.new_level then
    self:setStatus(_S.multiplayer_window.choose_level_first)
    return
  end
  self:_rememberForm()
  local name = self.room_name
  if not name then
    -- (Named here; if the server has a room of that name already, the next
    -- number: UIMultiplayer:onTick.)
    name, self.auto_name_n = self:_freeRoomName()
  end
  self:_create(name)
end

function UIMultiplayer:_create(name)
  self.creating = name
  self.lobby:createRoom({room = name, password = self.password_box.text,
      max = self.new_max or placesFor(self.new_level), mode = self.new_mode, level = self.new_level,
      difficulty = "full", continue_save = self.saves and self.saves[self.continue_index]})
end

function UIMultiplayer:buttonDisconnect()
  last_room_form = nil
  self.lobby:disconnect()
  self:rebuild()
end

-- Places view ---------------------------------------------------------------
-- A running game's places (MultiplayerLobby:_onSEATS): each with its colour
-- and team; a click takes the place of a bot, or of a player who left.
-- The team, colour and options stay as the game started with them.

function UIMultiplayer:_buildSeats()
  local S = _S.multiplayer_window
  local choice = self.lobby.seat_choice
  local seats = choice.seats
  -- The game's mode and level (from the room list), then what to do.
  label(self, 20, 40, WIDTH - 40, MultiplayerLobby.modeLabel(choice.mode) ..
      (choice.level and (", " .. S.level:format(tonumber(choice.level) or 1)) or ""))
  label(self, 20, 70, WIDTH - 40, S.seats_hint)
  local colour_w, team_w = 30, 70
  local line_w = WIDTH - 40 - colour_w - team_w - 10
  for i, s in ipairs(seats) do
    local y = 100 + (i - 1) * PLACE_H
    local text = s.state == "bot" and MultiplayerLobby.botName(s.name, s.level) or
        (s.state == "on" and S.seat_on or s.state == "standin" and S.seat_standin or S.seat_left):format(s.name)
    local row = self:addBevelPanel(20, y, line_w, 25, col.setting):setLabel(text)
        :makeButton(0, 0, line_w, 25, nil, function() self:clickSeat(i) end)
    row:enable(s.state ~= "on")
    if s.colour then
      -- (As the room view's colour buttons, fixed.)
      local rgb = MultiplayerSession.colourRGB(s.colour)
      local swatch = self:addBevelPanel(WIDTH - 20 - team_w - 5 - colour_w, y, colour_w, 25, col.button)
          :makeButton(0, 0, colour_w, 25, nil, function() end)
      local panel = swatch.panel_for_sprite
      panel:setColour({red = rgb[1], green = rgb[2], blue = rgb[3]})
      panel.disabled_colour = panel.colour
      swatch:enable(false)
      if S.colour_names[s.colour] then swatch:setTooltip(S.colour_names[s.colour]) end
    end
    if s.team then
      label(self, WIDTH - 20 - team_w, y, team_w, S.team_button:format(s.team))
    end
  end
  button(self, 20, viewHeight("seats", self.lobby) - 45, 180, S.back, self.buttonSeatsBack)
end

function UIMultiplayer:clickSeat(i)
  local choice = self.lobby.seat_choice
  local s = choice and choice.seats[i]
  if not s or s.state == "on" then return end
  self.lobby:joinRoom(choice.room, choice.password, s.peer)
end

function UIMultiplayer:buttonSeatsBack()
  self.lobby:cancelSeats()
end

-- Room view -------------------------------------------------------------------

function UIMultiplayer:_buildRoom()
  local S, T = _S.multiplayer_window, _S.tooltip.multiplayer_window
  self.player_panels, self.place_buttons = {}, {}
  -- Each player's colour (the hospital: the same colour, the same hospital)
  -- and team (the same team wins together) on buttons at the end of their
  -- line. (A continued game shows its saved ones, fixed.)
  local colour_w, team_w = 30, 70
  local line_w = WIDTH - 40 - colour_w - team_w - 10
  self.colour_buttons, self.team_buttons = {}, {}
  local places = placesOf(self.lobby)
  for i = 1, places do
    local y = 40 + (i - 1) * PLACE_H
    self.player_panels[i] = label(self, 20, y, line_w, "")
    -- The host clicks an empty place to add a bot there, or a bot to take
    -- it away again.
    -- A person: a double click or a right click opens a small menu to
    -- remove them from the room (the host only).
    self.place_buttons[i] = self.player_panels[i]:makeButton(0, 0, line_w, 25, nil,
        function() self:clickPlace(i) end, nil, function() self:playerMenu(i) end)
    self.colour_buttons[i] = self:addBevelPanel(WIDTH - 20 - team_w - 5 - colour_w, y, colour_w, 25, col.button)
        :makeButton(0, 0, colour_w, 25, nil, function() self:clickColour(i) end)
        :setTooltip(T.colour)
    self.team_buttons[i] = self:addBevelPanel(WIDTH - 20 - team_w, y, team_w, 25, col.button)
        :setLabel(""):makeButton(0, 0, team_w, 25, nil, function() self:clickTeam(i) end, nil,
            function() self:clickTeam(i, -1) end)
        :setTooltip(T.team)
  end
  -- The assistants' column: beside each person a button, pressed ("yes")
  -- while they have an assistant. A click adds one (this player's own line,
  -- and the host's on anybody's) or sends it away (its person or the host);
  -- a right click (the host) picks its level.
  self.side_panels, self.side_buttons = {}, {}
  if sideColumn(self.lobby) then
    local side_x = WIDTH - 15
    self:addBevelPanel(side_x, 10, ASSIST_W, 20, col.title):setLabel(S.assistants_caption).lowered = true
    for i = 1, places do
      local y = 40 + (i - 1) * PLACE_H
      self.side_buttons[i] = self:addBevelPanel(side_x, y, ASSIST_W, 25, col.setting, nil, nil, nil,
          col.setting_active):setLabel(""):makeToggleButton(0, 0, ASSIST_W, 25, nil, function()
            self:clickSide(i)
            self:_updateSide() -- (pressed as the lobby has it until the server answers)
          end, nil, function() self:sideMenu(i) end)
      self.side_panels[i] = self.side_buttons[i].panel_for_sprite
    end
  end
  -- Below the places everything is as wide as the window, the assistants'
  -- column included (Argus, 2026-11-26: no empty corner at the bottom right).
  local inner = self.width - 40
  self.summary_panel = label(self, 20, 40 + places * PLACE_H + 5, inner, "")
  -- What the room plays, and its map (with who plays where) a click away.
  self.mode_panel = label(self, 20, 40 + (places + 1) * PLACE_H + 5, inner - 75, "")
  self:addBevelPanel(20 + inner - 70, 40 + (places + 1) * PLACE_H + 5, 70, 25, col.button):setLabel(S.room_map)
      :makeButton(0, 0, 70, 25, nil, self.buttonRoomMap):setTooltip(_S.tooltip.multiplayer_window.room_map)
  self.hint_panel = label(self, 20, 40 + (places + 2) * PLACE_H + 5, inner, S.room_hint)
  -- The room's chat: the last lines, and a box; Enter sends what is typed.
  local chat_y = 40 + (places + 3) * PLACE_H + 8
  local rows = chatRows(self.lobby)
  self.chat_panels = {}
  for i = 1, rows do
    local line = self:addBevelPanel(20, chat_y + (i - 1) * CHAT_ROW_H, inner - 5 - CHAT_SCROLL_W, CHAT_ROW_H,
        col.bg, col.bg, col.bg)
    line:setLabel("", nil, "left"):setAutoClip(true)
    line.lowered = true
    self.chat_panels[i] = line
  end
  -- The scrollbar: back through the room's chat (the mouse wheel too).
  local bar_base = self:addBevelPanel(20 + inner - CHAT_SCROLL_W, chat_y, CHAT_SCROLL_W, rows * CHAT_ROW_H, col.bg)
  bar_base.lowered = true
  self.chat_scrollbar = bar_base:makeScrollbar(col.setting, function() self:_showRoomChat() end, 1, 1, rows, 1)
  self.chat_at_end = true
  self.chat_box = textbox(self, 20, chat_y + rows * CHAT_ROW_H + 4, inner, "", 120, {"all"},
      _S.tooltip.multiplayer_window.room_chat)
  self.chat_box.confirm_callback = function() self:sendRoomChat() end
  local y = viewHeight("room", self.lobby) - 50
  -- Three buttons across the window, 10 apart.
  local button_w = math.floor((inner - 20) / 3)
  -- The game's options (UIMultiplayerRoomOptions): the host sets them,
  -- everybody may look.
  button(self, 30 + button_w, y, button_w, S.game_options, self.buttonOptions,
      _S.tooltip.multiplayer_window.game_options)
  -- The host starts the game; the others say they are ready. Both buttons
  -- sit in the same place, and only the one for this player is shown.
  self.ready_button = self:addBevelPanel(20, y, button_w, 30, col.setting, nil, nil, nil, col.setting_active)
      :setLabel(S.ready):makeToggleButton(0, 0, button_w, 30, nil, self.buttonReady):setTooltip(T.ready)
  self.start_button = button(self, 20, y, button_w, S.start, self.buttonStart, T.start)
  button(self, 20 + inner - button_w, y, button_w, S.leave, self.buttonLeave)
  self:_updateRoom()
end

--! The Map button: the room's map with who plays where
--! (UIMultiplayerLevels.roomMap), which opens this window again when done.
function UIMultiplayer:buttonRoomMap()
  local ui = self.ui
  self.rebuilding = true
  self:close()
  ui:addWindow(UIMultiplayerLevels(ui, nil, nil, self.lobby))
end

--! Send what is typed in the room's chat box (nothing when it is empty).
function UIMultiplayer:sendRoomChat()
  local box = self.chat_box
  local text = box and type(box.text) == "string" and box.text:gsub("^%s+", ""):gsub("%s+$", "") or ""
  if text ~= "" then
    self.lobby:sendChat(text)
    box:setText("")
  end
end

--! A chat line as rows that fit `width` pixels of `font`: wrapped at spaces,
--! a word longer than a row cut into pieces.
function UIMultiplayer.wrapChat(text, font, width)
  local rows, row = {}, ""
  local function fits(t) return font:sizeOf(t) <= width end
  for word in text:gmatch("%S+") do
    local try = row == "" and word or (row .. " " .. word)
    if fits(try) then
      row = try
    else
      if row ~= "" then rows[#rows + 1] = row end
      row = word
      -- (A word too long for a row on its own: as much of it as fits.)
      while not fits(row) do
        local n = #row - 1
        while n > 1 and not fits(row:sub(1, n)) do n = n - 1 end
        -- (Not inside a letter of several bytes: Russian, say.)
        while n > 1 and (row:byte(n + 1) or 0) >= 0x80 and (row:byte(n + 1) or 0) < 0xC0 do n = n - 1 end
        rows[#rows + 1] = row:sub(1, n)
        row = row:sub(n + 1)
      end
    end
  end
  if row ~= "" or #rows == 0 then rows[#rows + 1] = row end
  return rows
end

--! The room's chat as rows, "name: text" wrapped to the rows' width; the
--! scrollbar's range follows, and stays at the newest rows unless the player
--! scrolled back.
function UIMultiplayer:_updateRoomChat()
  local panels = self.chat_panels
  if not panels or not panels[1] then return end
  local font = panels[1].label_font
  local width = (panels[1].w - 8) * TheApp.gfx:getUIScale()
  local rows = {}
  for _, f in ipairs(self.lobby.room_chat or {}) do
    for _, row in ipairs(UIMultiplayer.wrapChat((f.name or "?") .. ": " .. (f.text or ""), font, width)) do
      rows[#rows + 1] = row
    end
  end
  self.chat_rows = rows
  local bar, page = self.chat_scrollbar, #panels
  local last = math.max(1, #rows - page + 1)
  local value = (self.chat_at_end or not bar.value) and last or math.min(bar.value, last)
  bar:setRange(1, math.max(#rows, page), page, value)
  self:_settleChatBar()
  self:_showRoomChat()
end

--! At the newest rows the scrollbar's handle sits at the very bottom (the
--! game's scrollbar puts it one step short of it, which looked as if there
--! were more below: Jan, 2026-11-15).
function UIMultiplayer:_settleChatBar()
  local bar = self.chat_scrollbar
  if bar and bar.value >= bar.max_value - bar.page_size + 1 then bar.slider.y = bar.slider.max_y end
end

--! The rows of the room's chat from the scrollbar's place.
function UIMultiplayer:_showRoomChat()
  local rows, bar = self.chat_rows or {}, self.chat_scrollbar
  local first = bar and bar.value or 1
  self.chat_at_end = first >= #rows - #self.chat_panels + 1
  for i, panel in ipairs(self.chat_panels) do panel:setLabel(rows[first + i - 1] or "") end
end

--! The mouse wheel scrolls the room's chat.
function UIMultiplayer:onMouseWheel(x, y)
  if self.view == "rooms" and y ~= 0 and self:_scrollRooms(-y) then return true end
  local bar = self.view == "room" and self.chat_scrollbar
  if not bar or y == 0 then return UIResizable.onMouseWheel(self, x, y) end
  bar:setRange(bar.min_value, bar.max_value, bar.page_size, math.max(1, bar.value - y))
  self:_settleChatBar()
  self:_showRoomChat()
  return true
end

--! The places' lines: the people and the bots in their place number order
--! (assistants beside their person, in the column; the empty places follow);
--! in a new game with a hospital each in hospital order first, so that line
--! 1 plays hospital 1, TRIAGE's front (Jan, 2026-12-19). A list of peers.
function UIMultiplayer:rowPeers()
  local lobby = self.lobby
  local rows = {}
  for peer, p in pairs(lobby.players) do
    if not p.assists then rows[#rows + 1] = peer end
  end
  local layout = lobby:isFreeRoom() and lobby:roomLayout()
  local order = layout and not layout.shared and layout.peer_hospital or {}
  table.sort(rows, function(a, b)
    local ha, hb = order[a] or 0, order[b] or 0
    if ha ~= hb then return ha < hb end
    return a < b
  end)
  return rows
end

--! The places' lines keep their order while the pointer is on them, and
--! for two seconds after a click on one (a finger leaves no pointer there):
--! a new team or colour can move a player to another line, and the next
--! click then hit somebody else (Jan, 2026-12-22). A player gone leaves
--! their line, a new one comes after the rest; the lines sort again once
--! the pointer leaves them. A list of peers.
function UIMultiplayer:_heldRows(sorted)
  local shown = self.row_peer
  self.rows_unsorted = nil
  if not shown or not self:_rowsHeld() then return sorted end
  local here, rows, seen = {}, {}, {}
  for _, peer in ipairs(sorted) do here[peer] = true end
  for _, peer in ipairs(shown) do
    if here[peer] then
      rows[#rows + 1] = peer
      seen[peer] = true
    end
  end
  for _, peer in ipairs(sorted) do
    if not seen[peer] then rows[#rows + 1] = peer end
  end
  for i, peer in ipairs(rows) do
    if sorted[i] ~= peer then self.rows_unsorted = true end
  end
  return rows
end

--! Is the pointer on the places' lines (or was one clicked just now)?
function UIMultiplayer:_rowsHeld()
  if self.rows_held_until and MultiplayerSession.defaultClock()() < self.rows_held_until then
    return true
  end
  local lines = self.player_panels
  local first, last = lines and lines[1], lines and lines[#lines]
  local x, y = self.cursor_x, self.cursor_y
  if not first or not x or not y then return false end
  local s = first.apply_ui_scale and TheApp.gfx:getUIScale() or 1
  local right = self.side_panels and self.side_panels[1] or
      (self.team_buttons[1] and self.team_buttons[1].panel_for_sprite) or first
  return x >= first.x * s and x <= (right.x + right.w) * s and
      y >= first.y * s and y <= (last.y + last.h) * s
end

--! A click on a place's line: its order stays a little (see _heldRows).
function UIMultiplayer:_holdRows()
  self.rows_held_until = MultiplayerSession.defaultClock()() + 2000
end

function UIMultiplayer:_updateRoom()
  local S = _S.multiplayer_window
  local lobby = self.lobby
  self:_updateRoomChat()
  local max = tonumber(lobby.room.max) or 2
  local bots = lobby:canAddBots()
  -- Bots the server is still starting take the first empty places.
  local starting = tonumber(lobby.summary and lobby.summary.starting) or 0
  -- A bot's name with its level, "Bot Agnes (hard bot)" (Jan, 2026-11-12; a
  -- right click picks the level), and for the host what a click does: after
  -- every bot's name, or (one too long for its line) after none.
  local scale = TheApp.gfx:getUIScale()
  local hint = bots and S.bot_remove or nil
  local rows = self:_heldRows(self:rowPeers())
  self.row_peer = rows
  -- (Bots starting for a place, not assistants starting.)
  local helpers = 0
  for _, p in pairs(lobby.players) do
    if p.assists then helpers = helpers + 1 end
  end
  starting = math.max(0, starting - math.max(0, (tonumber(lobby.summary and lobby.summary.assistants) or 0) - helpers))
  for i = 1, #self.player_panels do
    local p, panel = self:rowPlayer(i), self.player_panels[i]
    if hint and p and p.bot == "1" and
        panel.label_font:sizeOf(lobby:botLine(p) .. hint) > (panel.w - 8) * scale then
      hint = nil
    end
  end
  -- (The places still open, from the server: assistants take none; an
  -- older server: the lines up to the room's size.)
  local open = tonumber(lobby.summary and lobby.summary.open)
  self.add_lines = {}
  for i = 1, #self.player_panels do
    local p = self:rowPlayer(i)
    local text = ""
    if p and p.bot == "1" then
      local name = lobby:botLine(p)
      text = hint and (name .. hint) or name
    elseif p then
      -- (The host is not asked whether they are ready.)
      text = S.player_line:format(p.name, p.owner == "1" and S.owner_mark or "", p.rtt or "?",
          p.owner == "1" and "" or (p.ready == "1" and S.is_ready or S.not_ready))
    elseif starting > 0 and (open or i <= max) then
      starting = starting - 1
      text = S.bot_starting
    elseif (open and open > 0) or (not open and i <= max) then
      open = open and open - 1
      text = bots and S.add_bot or S.waiting_player
      self.add_lines[i] = true
    end
    self.player_panels[i]:setLabel(text)
    -- (One's own line: the menu moves to a hospital a bot plays. An
    -- assistant is added in the column beside it, not in the menu: Jan,
    -- 2026-12-19.)
    local mine = p and p.bot ~= "1" and tonumber(p.peer) == tonumber(lobby.room.peer)
    self.place_buttons[i]:setTooltip(p and p.bot == "1" and bots and
        _S.tooltip.multiplayer_window.bot_level or
        mine and #self:swapPlaces() > 0 and _S.tooltip.multiplayer_window.move_hospital or nil)
    -- (Only one's own, and the host the bots' too, in a new game: UIMultiplayer.maySeat.)
    local seated = p ~= nil and tonumber(p.colour) ~= nil
    local may = seated and self:maySeat(p)
    -- (A continued game: the own colour button picks a saved hospital.)
    local pick = seated and self:mayPickSaved(p)
    local colour_button, team_button = self.colour_buttons[i], self.team_buttons[i]
    colour_button:setVisible(seated)
    colour_button:enable(may or pick)
    team_button:setVisible(seated)
    team_button:enable(may)
    if seated then
      local rgb = MultiplayerSession.colourRGB(tonumber(p.colour))
      local panel = colour_button.panel_for_sprite
      panel:setColour({red = rgb[1], green = rgb[2], blue = rgb[3]})
      panel.disabled_colour = panel.colour -- (the colour shows when fixed too)
      colour_button.touch_colour = tonumber(p.colour) -- (its name, touch_form.lua)
      colour_button:setTooltip(S.colour_names[tonumber(p.colour)] .. ": " ..
          (pick and _S.tooltip.multiplayer_window.colour_saved or _S.tooltip.multiplayer_window.colour))
      team_button.panel_for_sprite:setLabel(S.team_button:format(tonumber(p.team) or 1))
    end
  end
  self:_updateSide()
  local s = lobby.summary
  self.summary_panel:setLabel(s and S.recommendation:format(MultiplayerLobby.speedName(s.speed),
      s.latency or "?") or S.measuring)
  -- What the colours and teams make now, and the level it plays.
  local mode = s and s.mode or lobby.room.mode
  local level = tonumber(lobby.room.level) or 1
  local level_text = S.level:format(level)
  local mp_levels = corsixth.require("mp_levels")
  if MultiplayerLobby.hospitalEach(mode) and level > mp_levels.COUNT then
    level_text = S.mp_level:format(level_text, mp_levels.clamp(level))
  end
  self.mode_panel:setLabel(MultiplayerLobby.modeLabel(mode) .. ", " .. level_text ..
      (lobby.room["continue"] == "1" and (", " .. S.continuing:format((lobby.room.date or ""):gsub("T.*", ""))) or ""))
  -- The options not as by default show for everybody, on the hint's line.
  local changed -- (strings of the language: joined with .., not table.concat)
  for _, option in ipairs(MultiplayerLobby.OPTIONS) do
    local short
    if option.choices then
      local value = lobby:optionValue(option.name)
      for _, choice in ipairs(option.choices) do
        if choice.value == value and value ~= MultiplayerLobby.optionDefault(option.name) then short = choice.short end
      end
    elseif lobby:optionValue(option.name) ~= MultiplayerLobby.optionDefault(option.name) then
      short = option.short
    end
    if short then changed = changed and (changed .. ", " .. S[short]) or S[short] end
  end
  -- (A message, as an error, comes first, in bold: Jan missed "This level
  -- needs 6 hospitals" in the hint's own letters, 2026-12-12.)
  local status = self.status_text ~= "" and self.status_text or nil
  self.hint_panel:setLabel(status or (changed and S.options_off_line:format(changed)) or S.room_hint)
  self.hint_panel:setLabelBold(status ~= nil)
  local owner = lobby:isOwner()
  local options = self.options_window
  if options and options.lobby == lobby then options:update() end
  self.start_button:setVisible(owner)
  self.start_button:enable(owner)
  self.ready_button:setVisible(not owner)
  self.ready_button:enable(not owner)
end

--! The player on line i of the room's places (nil: an empty place).
function UIMultiplayer:rowPlayer(i)
  local peer = self.row_peer and self.row_peer[i]
  return peer and self.lobby.players[peer] or nil
end

--! The assistants' column: beside the person on line i a button, pressed
--! ("yes") while they have an assistant (or one is starting), else "no"
--! (Jan, 2026-11-26: an empty button did not look like one to click); the
--! assistant's name in its tooltip; none beside a bot or an empty place.
function UIMultiplayer:_updateSide()
  local buttons = self.side_buttons
  if not buttons or not buttons[1] then return end
  local S, T = _S.multiplayer_window, _S.tooltip.multiplayer_window
  local lobby = self.lobby
  local me, owner = tonumber(lobby.room.peer), lobby:isOwner()
  local assisted = {}
  for p in (lobby.summary and lobby.summary.assisted or ""):gmatch("%d+") do assisted[tonumber(p)] = true end
  self.side_entry = {}
  for i, btn in ipairs(buttons) do
    local p = self:rowPlayer(i)
    local person = p ~= nil and p.bot ~= "1"
    local on, tip, entry = false, nil, nil
    local helper = person and lobby:assistantOf(p.peer)
    if helper then
      on = true
      local mine = tonumber(helper.assists) == me
      local name = helper.level and helper.level ~= "normal" and
          S.bot_named:format(helper.name, MultiplayerLobby.botKind(helper.level)) or helper.name
      entry = {peer = tonumber(helper.peer), helper = helper}
      tip = name .. ": " .. ((owner and T.assistant_host) or (mine and T.assistant_mine) or T.assistant)
    elseif person and assisted[tonumber(p.peer)] then
      on = true
      tip = S.assistant_starting
    elseif person and lobby:mayAddAssistant(p.peer) then
      entry = {add = tonumber(p.peer)}
      tip = T.add_assistant_button
    end
    btn:setVisible(person)
    btn:setToggleState(on)
    btn:setLabel(on and S.assistant_yes or S.assistant_no)
    btn:enable(entry ~= nil and (entry.add ~= nil or owner or tonumber(entry.helper.assists) == me))
    btn:setTooltip(tip)
    self.side_entry[i] = entry
  end
end

--! A click in the assistants' column: add one (this player's own line, or
--! the host's on anybody's), or send one away (its person or the host).
function UIMultiplayer:clickSide(i)
  self:_holdRows()
  local entry = self.side_entry and self.side_entry[i]
  if not entry then return end
  if entry.add then
    self.lobby:addAssistant(entry.add)
  else
    self.lobby:removeBot(entry.peer)
  end
end

--! A right click on an assistant: the host picks its level (its menu, under
--! the assistant's line).
function UIMultiplayer:sideMenu(i)
  local entry = self.side_entry and self.side_entry[i]
  local lobby = self.lobby
  if not (entry and entry.helper and lobby:canAddBots()) then return end
  local S, peer = _S.multiplayer_window, entry.peer
  local levels = {"easy", "normal", "hard"}
  local current = 2
  for index, level in ipairs(levels) do
    if level == (entry.helper.level or "normal") then current = index end
  end
  self:_placeMenu(i, {{text = S.bot_menu_easy}, {text = S.bot_menu_normal}, {text = S.bot_menu_hard}},
      function(_, index) lobby:setBotLevel(peer, levels[index]) end, current, self.side_panels[i])
end

--! A place in the room's player list was clicked: the host adds a bot to an
--! empty place or takes a bot away. (The server knows players by their peer
--! number, not by their line: assistants have one but no line of their own.)
function UIMultiplayer:clickPlace(i)
  self:_holdRows()
  local lobby = self.lobby
  local p = self:rowPlayer(i)
  -- (A second click on a person within half a second: the menu.)
  local now = MultiplayerSession.defaultClock()()
  if p and p.bot ~= "1" then
    local last = self.last_place_click
    self.last_place_click = {i = i, at = now}
    if last and last.i == i and now - last.at < 500 then
      self.last_place_click = nil
      self:playerMenu(i)
    end
    return
  end
  if not lobby:canAddBots() then return end
  if p and p.bot == "1" then
    lobby:removeBot(p.peer)
  elseif not p and self.add_lines and self.add_lines[i] then
    lobby:addBot()
  end
end

--! The game's options: a small window (the host changes them).
function UIMultiplayer:buttonOptions()
  for _, w in ipairs(self.windows or {}) do -- (one at a time)
    if w == self.options_window then w:close() break end
  end
  local options = rawget(_G, "UIMultiplayerRoomOptions")(self.ui, self.lobby) -- (defined below)
  self.options_window = options
  self:addWindow(options)
  -- (Over the room's window, in its middle: a window in a window is placed
  -- from its parent's corner; a negative x would count from the right.)
  options:setPosition(math.max(0, math.floor((self.width - options.width) / 2)), 80)
end

--! The hospitals a person may move to in a new game with a hospital each:
--! every other one only bots play, or (`bot`, a peer) that bot's. Each
--! {text, peer}: the bot whose place they take (MultiplayerLobby:swapPlace).
--! Jan, 2026-12-19: alone with bots he was always hospital 1, TRIAGE's
--! front, and a bot's colour shared its hospital.
function UIMultiplayer:swapPlaces(bot)
  local lobby, S = self.lobby, _S.multiplayer_window
  local me = lobby.players[tonumber(lobby.room.peer)]
  if not (me and lobby:isFreeRoom()) or me.bot == "1" or me.assists then return {} end
  local layout = lobby:roomLayout()
  if layout.shared then return {} end
  local hospital = layout.peer_hospital
  local bots_of, person = {}, {}
  for _, peer in ipairs(layout.peers) do
    local p, index = lobby.players[peer], hospital[peer]
    if index and not p.assists then
      if p.bot == "1" then
        bots_of[index] = bots_of[index] or {}
        local list = bots_of[index]
        list[#list + 1] = peer
      else
        person[index] = true
      end
    end
  end
  local places = {}
  for index = 1, layout.count do
    local list = bots_of[index]
    if list and not person[index] and (not bot or hospital[bot] == index) then
      local names
      for _, peer in ipairs(list) do
        local name = lobby.players[peer].name or "?"
        names = names and (names .. ", " .. name) or name
      end
      places[#places + 1] = {text = S.move_to_hospital:format(index, names), peer = list[1]}
    end
  end
  return places
end

--! The menu on a place's line. A bot's: its level (easy, normal, hard: Jan,
--! 2026-11-12), for the host; an assistant's: sending it away, for its
--! person too; and moving to its hospital (UIMultiplayer:swapPlaces). A
--! person's: for the host removing them, and on one's own line moving to
--! another hospital. (No assistant: the column beside the line adds one,
--! Jan, 2026-12-19: the menu's "Add an assistant" was the same twice.)
function UIMultiplayer:playerMenu(i)
  self:_holdRows()
  local lobby = self.lobby
  local p = self:rowPlayer(i)
  if not p then return end
  local S, peer = _S.multiplayer_window, p.peer
  local items, actions, current = {}, {}, nil
  if p.bot == "1" then
    if lobby:canAddBots() then
      local levels = {"easy", "normal", "hard"}
      current = 2
      for index, level in ipairs(levels) do
        if level == (p.level or "normal") then current = index end
      end
      for index, text in ipairs({S.bot_menu_easy, S.bot_menu_normal, S.bot_menu_hard}) do
        items[#items + 1] = {text = text}
        actions[#actions + 1] = function() lobby:setBotLevel(peer, levels[index]) end
      end
    end
    if p.assists and (lobby:isOwner() or tonumber(p.assists) == tonumber(lobby.room.peer)) then
      items[#items + 1] = {text = S.remove_assistant}
      actions[#actions + 1] = function() lobby:removeBot(peer) end
    end
    for _, place in ipairs(self:swapPlaces(tonumber(peer))) do
      items[#items + 1] = {text = place.text}
      actions[#actions + 1] = function() lobby:swapPlace(place.peer) end
    end
  else
    if tonumber(peer) == tonumber(lobby.room.peer) then
      for _, place in ipairs(self:swapPlaces()) do
        items[#items + 1] = {text = place.text}
        actions[#actions + 1] = function() lobby:swapPlace(place.peer) end
      end
    end
    if lobby:isOwner() and tonumber(peer) ~= tonumber(lobby.room.peer) then
      items[#items + 1] = {text = S.kick_player:format(p.name)}
      actions[#actions + 1] = function() lobby:kickPlayer(peer) end
    end
  end
  if #items == 0 then return end
  self:_placeMenu(i, items, function(_, index) actions[index]() end, current)
end

-- A place's menu: at least this wide, and this much wider than its longest
-- item; its frame (the windows' own) is this thick.
local MENU_MIN_W, MENU_PAD, MENU_FRAME = 90, 12, 9

--! A small menu (UIDropdown) under place i's line, so that it stands out from
--! the room's lines (Jan, 2026-11-12: the level menu looked like more of
--! them): as wide as its longest item, in the middle of the line, darker, and
--! framed as a window. `current`: the item shown pressed (the level now).
--! `line_panel`: another stretch to centre it under; all items are shown.
function UIMultiplayer:_placeMenu(i, items, callback, current, line_panel)
  for _, w in ipairs(self.windows or {}) do -- (one menu at a time)
    if w == self.player_dropdown then w:close() break end
  end
  local line = line_panel or self.place_buttons[i].panel_for_sprite
  local s = TheApp.gfx:getUIScale()
  local w = 0
  for _, item in ipairs(items) do
    w = math.max(w, math.ceil(line.label_font:sizeOf(item.text) / s))
  end
  w = math.min(line.w, math.max(MENU_MIN_W, w + 2 * MENU_PAD))
  -- (UIDropdown opens under a button's panel, as wide as it, and gives that
  -- button the chosen item for its label: a stand-in, not the line's own.
  -- The frame starts where the line ends.)
  local anchor = {panel_for_sprite = {x = line.x + math.floor((line.w - w) / 2),
      y = line.y + MENU_FRAME, w = w, h = line.h}}
  function anchor.setLabel(b) return b end
  function anchor.setToggleState(b) return b end
  function anchor.toggle() end
  local menu = UIDropdown(self.ui, self, anchor, items, callback, col.menu, col.menu_hover, nil, #items)
  menu.border_sprites = TheApp.gfx:loadSpriteTable("Bitmap", "aux_ui", true)
  if current and menu.item_buttons[current] then menu.item_buttons[current]:setToggleState(true) end
  self.player_dropdown = menu
  self:addWindow(menu)
end

--! May this player change the colour and team of `p` (a lobby player)? Their
--! own, and the host the bots' too, in a new game; never another person's
--! (the players of 3 December 2026 kept changing each other's). An
--! assistant's are its person's: they move it.
function UIMultiplayer:maySeat(p)
  local lobby = self.lobby
  if not (p and lobby:isFreeRoom()) or p.assists then return false end
  return p.peer == lobby.room.peer or (lobby:isOwner() and p.bot == "1")
end

--! May this player pick another saved hospital for `p`? Only their own
--! line, a person's, in a continued game (Argus, 2026-12-05).
function UIMultiplayer:mayPickSaved(p)
  local lobby = self.lobby
  return p ~= nil and not lobby:isFreeRoom() and p.bot ~= "1" and not p.assists and
      p.peer == lobby.room.peer and lobby:savedHospitals() ~= nil
end

--! A continued game: the own colour button lists the saved hospitals, each
--! with its colour and who has it; one that no other person fills already
--! can be picked (Argus, 2026-12-05).
function UIMultiplayer:savedHospitalMenu(i, p)
  local lobby, S = self.lobby, _S.multiplayer_window
  local items, current = {}, nil
  for index, h in ipairs(lobby:savedHospitals() or {}) do
    local names, people = nil, 0
    for _, other in pairs(lobby.players or {}) do
      if other ~= p and tonumber(other.seat) == index and other.bot ~= "1" and not other.assists then
        names = names and (names .. ", " .. other.name) or other.name
        people = people + 1
      end
    end
    local text = S.saved_hospital:format(S.colour_names[h.colour or 1] or "?", h.name)
    items[index] = {text = names and S.colour_with:format(text, names) or text, disabled = people >= h.room_for}
    if tonumber(p.seat) == index then current = index end
  end
  local colour = self.colour_buttons[i].panel_for_sprite
  local line = self.place_buttons[i].panel_for_sprite
  local w = 300
  self:_placeMenu(i, items, function(_, index) lobby:pickSavedHospital(index) end, current,
      {x = colour.x + colour.w - w, y = line.y, w = w, h = line.h, label_font = line.label_font})
end

--! Change the colour or team of `p` (one's own, or a bot's: maySeat).
function UIMultiplayer:_seat(p, colour, team)
  if not self:maySeat(p) then return end
  self:_holdRows()
  if p.peer == self.lobby.room.peer then
    self.lobby:setSeat(colour, team)
  else
    self.lobby:setSeat(colour, team, p.peer)
  end
end

--! A player's colour button: a small menu of the colours, each with who
--! has it (a colour somebody has means sharing their hospital). Picked
--! there, not by clicking through the colours: on the way that joined other
--! players' hospitals and took their teams (3 December 2026).
function UIMultiplayer:clickColour(i)
  self:_holdRows()
  local lobby, S = self.lobby, _S.multiplayer_window
  local p = self:rowPlayer(i)
  if self:mayPickSaved(p) then return self:savedHospitalMenu(i, p) end
  if not self:maySeat(p) then return end
  local items, current = {}, nil
  for c = 1, MultiplayerLobby.COLOURS do
    local names
    for _, other in pairs(lobby.players or {}) do
      if other ~= p and not other.assists and tonumber(other.colour) == c then
        names = names and (names .. ", " .. other.name) or other.name
      end
    end
    local name = S.colour_names[c]
    items[c] = {text = names and S.colour_with:format(name, names) or name}
    if tonumber(p.colour) == c then current = c end
  end
  -- (Under the colour button, to its left: the names stay readable.)
  local colour = self.colour_buttons[i].panel_for_sprite
  local line = self.place_buttons[i].panel_for_sprite
  local w = 220
  self:_placeMenu(i, items, function(_, c) self:_seat(p, c, nil) end, current,
      {x = colour.x + colour.w - w, y = line.y, w = w, h = line.h, label_font = line.label_font})
end

--! A player's team button: the next team, with a right click the one before
--! (Jan, 2026-11-21). (Somebody who shares a hospital takes a colour of
--! their own for it: the server moves nobody else.)
--!param step (number) optional: -1 for the team before
function UIMultiplayer:clickTeam(i, step)
  self:_holdRows()
  local p = self:rowPlayer(i)
  if not self:maySeat(p) then return end
  local n = MultiplayerLobby.TEAMS
  self:_seat(p, nil, ((tonumber(p.team) or 1) - 1 + (step or 1)) % n + 1)
end

function UIMultiplayer:buttonReady(state)
  self.lobby:setReady(state)
end

function UIMultiplayer:buttonStart()
  if self.lobby:isOwner() then self.lobby:startGame() end
end

function UIMultiplayer:buttonLeave()
  self.lobby:leaveRoom()
end

-- Updates ---------------------------------------------------------------------

function UIMultiplayer:onTick()
  if self.switch_in then
    -- ("Starting" has been shown; restart as the server's build.)
    self.switch_in = self.switch_in - 1
    if self.switch_in <= 0 then
      self.switch_in = nil
      if self.lobby then self.lobby.switched = true end
      self:_getVersion((self.lobby and self.lobby.switches or 0) + 1)
      return
    end
  end
  if self.connecting then
    local lobby, err = MultiplayerLobby.pollConnect(self.connecting)
    if lobby ~= nil then
      local name, switches = self.connecting.name, self.connecting.switches
      self.connecting = nil
      if lobby then
        self:_connected(lobby, self.connecting_address, name, switches)
      else
        self:setStatus(err)
      end
    end
  end
  local lobby = self.lobby
  if lobby then
    lobby:poll()
    if lobby.state == "in_game" then return end -- the game UI replaced this one
    if lobby.version ~= self.seen_version then
      self.seen_version = lobby.version
      local status = lobby.error and lobby.error.text or nil
      -- A room of the new room's name came in the meantime: the next number.
      if self.view == "rooms" and self.creating and self.auto_name_n and lobby.error and
          lobby.error.code == "room_exists" and self.auto_name_n < 99 then
        local name
        name, self.auto_name_n = self:_freeRoomName(self.auto_name_n + 1)
        self:_create(name)
        status = nil
      end
      -- Theme Hospital files of another edition: say what to do (once).
      if lobby.error and lobby.error.code == "data_mismatch" and lobby.data_help_shown ~= lobby.error then
        lobby.data_help_shown = lobby.error
        self.ui:addWindow(UIInformation(self.ui, {_S.multiplayer_window.data_mismatch_help}))
      end
      local download = self.view == "connect" and MultiplayerLobby.downloadOffer(lobby.error)
      local pack_offer = self.view == "connect" and MultiplayerPack.offer(TheApp, lobby.error)
      if view_of(lobby) ~= self.view or (download and not self.download) or
          (pack_offer and not self.pack_offer) then
        self:rebuild(status)
        return
      end
      if self.view == "room" then self:_updateRoom() end
      if self.view == "rooms" then self:_updateRooms() end
      if status and self.pack_offer then
        -- (Not the server's words about GitHub: the game can get its version.)
        status = self.pack_offer.how == "newer_game" and _S.multiplayer_window.version_newer_game or
            _S.multiplayer_window.version_other
        if self.switch_in then status = _S.multiplayer_window.version_starting end
      end
      if status then self:setStatus(status) end
    end
    -- The places' lines sort again once they are no longer held.
    if self.view == "room" and self.rows_unsorted and not self:_rowsHeld() then
      self:_updateRoom()
    end
    -- The room list keeps itself up to date.
    if self.view == "rooms" and self.next_rooms_refresh then
      local now = MultiplayerSession.defaultClock()()
      if now >= self.next_rooms_refresh then
        self.next_rooms_refresh = now + ROOMS_REFRESH_MS
        lobby:refreshRooms()
      end
    end
  end
  UIResizable.onTick(self)
end

function UIMultiplayer:close()
  self:_stopConnecting()
  UIResizable.close(self)
  -- This window took the main menu's place; give it back (not when a game
  -- has just started and replaced the whole screen).
  if not self.rebuilding and not TheApp.world and not (self.lobby and self.lobby.state == "in_game") then
    self.ui:openMainMenu()
  end
end

--------------------------------------------------------------------------------

--! A room's game options, one a line (MultiplayerLobby's OPTIONS list): a
--! switch, or a button for each choice (one chosen at a time); only the
--! host may change them, and not in a continued game (it keeps what it was
--! started with).
class "UIMultiplayerRoomOptions" (UIResizable)

---@class UIMultiplayerRoomOptions: UIResizable
---@operator call: UIMultiplayerRoomOptions
local UIMultiplayerRoomOptions = _G["UIMultiplayerRoomOptions"] ---@type UIMultiplayerRoomOptions

function UIMultiplayerRoomOptions:UIMultiplayerRoomOptions(ui, lobby)
  local S = _S.multiplayer_window
  local w = 400
  local options = MultiplayerLobby.OPTIONS
  self:UIResizable(ui, w, 45 + #options * 30 + 40, col.bg)
  self.lobby = lobby
  self.resizable = false
  self.on_top = true
  self:setDefaultPosition(0.5, 0.3)
  self.default_button_sound = "selectx.wav"
  self.caption_panel = self:addBevelPanel(20, 10, w - 40, 20, col.caption):setLabel(S.game_options)
  self.caption_panel.lowered = true
  self.option_buttons = {}
  local caption_w = 110
  for i, option in ipairs(options) do
    local y = 40 + (i - 1) * 30
    if option.choices then
      self:addBevelPanel(20, y, caption_w, 25, col.bg):setLabel(S[option.caption])
          :setTooltip(_S.tooltip.multiplayer_window[option.tooltip]).lowered = true
      local n = #option.choices
      local bw = math.floor((w - 40 - caption_w - 5 * n) / n)
      local buttons = {}
      for c, choice in ipairs(option.choices) do
        buttons[c] = self:addBevelPanel(20 + caption_w + 5 + (c - 1) * (bw + 5), y, bw, 25, col.setting,
            nil, nil, nil, col.setting_active):setLabel(S[choice.label])
            :makeToggleButton(0, 0, bw, 25, nil, function() self:choose(i, c) end)
            :setTooltip(_S.tooltip.multiplayer_window[choice.tooltip])
      end
      self.option_buttons[i] = buttons
    else
      self.option_buttons[i] = self:addBevelPanel(20, y, w - 40, 25, col.button)
          :setLabel(""):makeButton(0, 0, w - 40, 25, nil, function() self:toggle(i) end)
          :setTooltip(_S.tooltip.multiplayer_window[option.tooltip])
    end
  end
  self:addBevelPanel(w / 2 - 50, 45 + #options * 30, 100, 30, col.button):setLabel(S.options_close)
      :makeButton(0, 0, 100, 30, nil, self.close)
  self:update()
end

--! Labels and whether this player may change them, from the lobby.
function UIMultiplayerRoomOptions:update()
  local lobby, S = self.lobby, _S.multiplayer_window
  local may = lobby:isOwner() and lobby.room and lobby.room["continue"] ~= "1"
  for i, option in ipairs(MultiplayerLobby.OPTIONS) do
    if option.choices then
      local value = lobby:optionValue(option.name)
      for c, choice in ipairs(option.choices) do
        self.option_buttons[i][c]:setToggleState(choice.value == value)
        self.option_buttons[i][c]:enable(may)
      end
    else
      local on = lobby:optionOn(option.name)
      self.option_buttons[i]:setLabel(on and S[option.on] or S[option.off])
      self.option_buttons[i]:enable(may)
    end
  end
  -- (Who may not change them is told in the caption.)
  self.caption_panel:setLabel(may and S.game_options or S.options_host_only)
end

function UIMultiplayerRoomOptions:toggle(i)
  local lobby = self.lobby
  local option = MultiplayerLobby.OPTIONS[i]
  if not (option and lobby:isOwner()) then return end
  lobby:setOption(option.name, not lobby:optionOn(option.name))
end

--! Choose choice `c` of option `i` (the buttons show it once the server's
--! LOBBY says so).
--! The finger form's rows (dialogs/touch_form.lua): an option with several
--! choices is one row, its name and the choice now between arrows that step
--! through them (Jan, 2026-12-21: "'Contested' does not fit into the button
--! size ... one button with arrows to choose between the 3 available
--! options").
function UIMultiplayerRoomOptions:touchFormRows(rows)
  local S = _S.multiplayer_window
  local lobby = self.lobby
  local may = lobby:isOwner() and lobby.room and lobby.room["continue"] ~= "1"
  local option_of = {}
  for i, btns in pairs(self.option_buttons) do
    if btns[1] then
      for _, b in ipairs(btns) do option_of[b.panel_for_sprite] = i end
    end
  end
  local out = {}
  for _, row in ipairs(rows) do
    local i
    for _, cell in ipairs(row.cells) do i = i or option_of[cell.panel] end
    if i then
      local option = MultiplayerLobby.OPTIONS[i]
      local value = lobby:optionValue(option.name)
      local now = 1
      for c, choice in ipairs(option.choices) do
        if choice.value == value then now = c end
      end
      local n = #option.choices
      local caption
      for _, cell in ipairs(row.cells) do
        if not cell.button then caption = cell end
      end
      local function step(d)
        return function() self:choose(i, (now - 1 + d) % n + 1) end
      end
      local cells = {caption or {text = S[option.caption], x = 0, w = 3}}
      if may then cells[#cells + 1] = {text = "", arrow = "prev", x = 1, w = 1, action = step(-1)} end
      cells[#cells + 1] = {text = S[option.choices[now].label], x = 2, w = 3}
      if may then cells[#cells + 1] = {text = "", arrow = "next", x = 3, w = 1, action = step(1)} end
      out[#out + 1] = {cells = cells}
    else
      out[#out + 1] = row
    end
  end
  return out
end

function UIMultiplayerRoomOptions:choose(i, c)
  local lobby = self.lobby
  local option = MultiplayerLobby.OPTIONS[i]
  local choice = option and option.choices and option.choices[c]
  if choice and lobby:isOwner() then lobby:setOption(option.name, choice.value) end
  self:update()
end
