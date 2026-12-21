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

--! The multiplayer lobby's level browser (the Level button of a new room):
--! the levels by name, what each one is about (starting money, the goals,
--! special rules, the briefing) and a preview of its map with every player's
--! starting plot. Two lists: the multiplayer levels, for a game with several
--! hospitals, and the campaign's, for one shared hospital (the room's
--! colours decide which one is played). Choose takes the level back to the
--! lobby window, which opens again.
class "UIMultiplayerLevels" (UIResizable)

---@class UIMultiplayerLevels: UIResizable
---@operator call: UIMultiplayerLevels
local UIMultiplayerLevels = _G["UIMultiplayerLevels"] ---@type UIMultiplayerLevels

local col = {
  bg      = Colours.PanelDefault,
  button  = Colours.PanelDefault,
  title   = Colours.Title,
  caption = Colours.Caption,
  row     = Colours.Setting,
  active  = Colours.SettingActive,
}

local WIDTH, HEIGHT = 600, 470
local ROWS = 12
-- The preview: 2 pixels a tile on a 128 tile map (256 pixels; a bigger map
-- in the same space), under the button that picks it (the map for how many
-- players: right above the map it changes, Master Hellish, 2026-12-03).
local MAP_X, MAP_Y, TILE = 200, 100, 2
local LIST_Y, PLAYERS_Y = 70, 70
local INFO_X = MAP_X + 128 * TILE + 10
local TEXT_Y, TEXT_ROWS = MAP_Y + 128 * TILE + 10, 4
local SCROLL_W = 20

-- The preview's colours: each player's starting plot in their hospital's
-- colour (the building darker), land for sale grey, the rest of the town
-- green.
local GROUND, NATURE = {112, 160, 88}, {66, 112, 58}
local SALE_IN, SALE_OUT = {120, 120, 128}, {168, 168, 176}

--! A game string (or anything) as a plain Lua string.
local function plain(v)
  if type(v) == "userdata" then return require("TH").stringProxy._unwrap(v) end
  return tostring(v)
end

--! An amount with thousands separators ("150,000").
local function amount(n)
  local text = tostring(math.floor(n))
  while true do
    local done
    text, done = text:gsub("^(%d+)(%d%d%d)", "%1,%2")
    if done == 0 then return text end
  end
end

--! A room's map as its game would start now (Jan, 2026-11-14: the players
--! asked to see the map and where each colour plays before the start):
--! {level, count (hospitals), shared, colours = hospital -> colour, names =
--! hospital -> "ANN + BEN"}, from the players' colours and teams the way the
--! game start works them out (MultiplayerLobby.layout).
function UIMultiplayerLevels.roomMap(lobby)
  local layout, level = lobby:roomLayout()
  local shared = layout.shared
  local map = {level = level, count = shared and 1 or math.max(2, layout.count), shared = shared,
      colours = {}, names = {}}
  for _, peer in ipairs(layout.peers) do
    local index = shared and 1 or layout.peer_hospital[peer]
    local name = lobby.players[peer].name or "?"
    map.names[index] = map.names[index] and (map.names[index] .. " + " .. name) or name
    map.colours[index] = map.colours[index] or (shared and (tonumber(lobby.players[peer].colour) or 1)) or
        layout.colours[index]
  end
  return map
end

--!param level (integer) the level picked now (1-12)
--!param players (integer) the room's number of players (the map shown)
--!param room (MultiplayerLobby) a room's map instead (UIMultiplayerLevels.roomMap):
--! only the map, with who plays where, and Back to the room
function UIMultiplayerLevels:UIMultiplayerLevels(ui, level, players, room)
  self:UIResizable(ui, WIDTH, HEIGHT, col.bg)
  if room then return self:_roomView(ui, room) end
  self.esc_closes = true
  self.resizable = false
  self.modal_class = "main menu"
  self.on_top = true
  self:setDefaultPosition(0.5, 0.25)
  self.default_button_sound = "selectx.wav"
  self.font = ui.app.gfx:loadFontAndSpriteTable("QData", "Font01V", nil, nil, {apply_ui_scale = true})
  self.levels = corsixth.require("mp_levels")
  self.level = level or 1
  -- (The map for this many players, or as many as a level has room for.)
  self.wanted_players = math.max(2, math.min(8, players or 2))
  self.players = self.wanted_players
  -- A level above the multiplayer ones is a campaign level for one shared
  -- hospital.
  self.shared = self.level > self.levels.COUNT
  self.skip = 0 -- the briefing's first row shown
  self.previews = {}
  local S = _S.multiplayer_window

  self:addBevelPanel(20, 10, WIDTH - 40, 20, col.title):setLabel(S.levels_caption).lowered = true
  local half = math.floor((WIDTH - 50) / 2)
  self.several_button = self:addBevelPanel(20, 40, half, 25, col.row, nil, nil, nil, col.active)
      :setLabel(S.levels_several):makeToggleButton(0, 0, half, 25, nil, function() self:setShared(false) end)
  self.shared_button = self:addBevelPanel(WIDTH - 20 - half, 40, half, 25, col.row, nil, nil, nil, col.active)
      :setLabel(S.levels_shared):makeToggleButton(0, 0, half, 25, nil, function() self:setShared(true) end)
  -- (A click the next number of players, a right click the one before.)
  self.players_button = self:addBevelPanel(MAP_X, PLAYERS_Y, 128 * TILE, 25, col.button):setLabel("")
      :makeButton(0, 0, 128 * TILE, 25, nil, self.buttonPlayers, nil, function() self:buttonPlayers(-1) end)
      :setTooltip(_S.tooltip.multiplayer_window.levels_players)
  self.rows = {}
  for i = 1, ROWS do
    -- (A name too long for its row ends in "...".)
    self.rows[i] = self:addBevelPanel(20, LIST_Y + (i - 1) * 22, 170, 20, col.row, nil, nil, nil, col.active)
        :setLabel(""):setAutoClip(true):makeToggleButton(0, 0, 170, 20, nil, function() self:select(i) end)
  end
  -- The briefing scrolls (a scrollbar as in the game's other lists, or the
  -- mouse wheel).
  local bar_base = self:addBevelPanel(WIDTH - 20 - SCROLL_W, TEXT_Y, SCROLL_W, TEXT_ROWS * 14 + 2, col.bg)
  bar_base.lowered = true
  self.scrollbar = bar_base:makeScrollbar(col.row, function() self.skip = self.scrollbar.value - 1 end,
      1, 1, TEXT_ROWS, 1)
  -- (Choose on the left, Back on the right, as in the room's other windows:
  -- Argus, 2026-11-28.)
  self.choose_button = self:addBevelPanel(20, HEIGHT - 40, 200, 30, col.button):setLabel("")
      :makeButton(0, 0, 200, 30, nil, self.buttonChoose)
  self:addBevelPanel(WIDTH - 170, HEIGHT - 40, 150, 30, col.button):setLabel(S.back)
      :makeButton(0, 0, 150, 30, nil, self.close)
  self:setShared(self.shared)
end

--! The room's map (UIMultiplayerLevels.roomMap), kept up to date while the
--! room changes; the lobby keeps running here (the game may start).
function UIMultiplayerLevels:_roomView(ui, lobby)
  self.esc_closes = true
  self.resizable = false
  self.modal_class = "main menu"
  self.on_top = true
  self:setDefaultPosition(0.5, 0.25)
  self.default_button_sound = "selectx.wav"
  self.font = ui.app.gfx:loadFontAndSpriteTable("QData", "Font01V", nil, nil, {apply_ui_scale = true})
  self.levels = corsixth.require("mp_levels")
  self.lobby, self.seen_version = lobby, -1
  self.previews = {}
  self.skip = 0
  local S = _S.multiplayer_window
  self:addBevelPanel(20, 10, WIDTH - 40, 20, col.title):setLabel(S.room_map_caption).lowered = true
  self:addBevelPanel(WIDTH - 170, HEIGHT - 40, 150, 30, col.button):setLabel(S.back)
      :makeButton(0, 0, 150, 30, nil, self.close)
  self:_updateRoomMap()
end

--! The room's map again, as its players' colours and teams are now.
function UIMultiplayerLevels:_updateRoomMap()
  self.room = UIMultiplayerLevels.roomMap(self.lobby)
  self.players, self.shared = self.room.count, self.room.shared
  -- (A level above the multiplayer ones with a hospital each plays the last.)
  self.level = self.shared and self.room.level or self.levels.clamp(self.room.level)
end

function UIMultiplayerLevels:onTick()
  local lobby = self.lobby
  if not lobby then
    -- (Browsing levels for a new room: the lobby's connection still has to
    -- answer the server.)
    MultiplayerLobby.keepAlive()
  else
    lobby:poll()
    if lobby.state == "in_game" then return end -- (the game's screen replaced this one)
    if lobby.state ~= "in_room" then
      self:close()
      return
    end
    if lobby.version ~= self.seen_version then
      self.seen_version = lobby.version
      self:_updateRoomMap()
    end
  end
  UIResizable.onTick(self)
end

--! How many levels the list has now.
function UIMultiplayerLevels:count()
  return self.shared and 12 or self.levels.COUNT
end

--! Show the campaign's levels (one shared hospital) or the multiplayer ones.
function UIMultiplayerLevels:setShared(shared)
  self.shared = shared
  self.several_button:setToggleState(not shared)
  self.shared_button:setToggleState(shared)
  self.players_button:setVisible(not shared)
  local count = self:count()
  for i = 1, ROWS do
    local row = self.rows[i]
    row:setVisible(i <= count)
    if i <= count then
      local name = self:levelName(i)
      row.panel_for_sprite:setLabel(i .. "  " .. name)
      row:setTooltip(name) -- (the whole name, also when the row cuts it short)
    end
  end
  self:select(math.min(self.level, count))
end

function UIMultiplayerLevels:select(i)
  -- (Only a level the list has: the campaign has more than the multiplayer
  -- list, whose rows below its last are hidden.)
  if i < 1 or i > self:count() then return end
  self.level = i
  self.skip = 0
  self.players = math.min(self.wanted_players, self.levels.maxHospitals(i))
  -- (A level for a fixed number of hospitals, SPECIALISTS: only that map.)
  local fixed = not self.shared and self.levels.LEVELS[i] and self.levels.LEVELS[i].players
  if fixed then self.players = fixed end
  -- (A level for at least so many hospitals, TRIAGE: not a smaller map.)
  local least = not self.shared and self.levels.LEVELS[i] and self.levels.LEVELS[i].min_players
  if least then self.players = math.max(self.players, least) end
  -- The scrollbar: one step a row of the briefing.
  local s = TheApp.gfx:getUIScale()
  local _, text = self:details()
  local _, _, count = self.font:drawWrapped(nil, text, 0, 0, self:textWidth() * s)
  self.scrollbar:setRange(1, math.max(count or 1, TEXT_ROWS), TEXT_ROWS, 1)
  for k, row in ipairs(self.rows) do row:setToggleState(k == i) end
  self.choose_button.panel_for_sprite:setLabel(_S.multiplayer_window.levels_choose:format(i))
  self.players_button.panel_for_sprite:setLabel("<   " ..
      _S.multiplayer_window.levels_map_players:format(self.players) .. "   >")
end

--! The map shown: for 2, 3, 4 players or (a level with room for more) up to 8:
--! the next one (`step` -1: the one before).
function UIMultiplayerLevels:buttonPlayers(step)
  local most = self.levels.maxHospitals(self.level)
  if not self.shared and self.levels.LEVELS[self.level].players then return end
  -- (2 .. most, round; TRIAGE from its least.)
  local least = not self.shared and self.levels.LEVELS[self.level].min_players or 2
  self.players = (self.players - least + (step == -1 and -1 or 1)) % (most - least + 1) + least
  self.wanted_players = self.players
  self:select(self.level)
end

--! The briefing's width (unscaled).
function UIMultiplayerLevels:textWidth()
  return WIDTH - 20 - SCROLL_W - 10 - MAP_X
end

--! The mouse wheel scrolls the briefing.
function UIMultiplayerLevels:onMouseWheel(x, y)
  if y == 0 or not self.scrollbar then return UIResizable.onMouseWheel(self, x, y) end
  self:scroll(-y)
  return true
end

function UIMultiplayerLevels:scroll(rows)
  local bar = self.scrollbar
  bar:setRange(bar.min_value, bar.max_value, bar.page_size, math.max(1, bar.value + rows))
  self.skip = bar.value - 1
end

--! Back to the lobby with this level.
function UIMultiplayerLevels:buttonChoose()
  UIMultiplayer.chooseLevel(self.level, self.shared)
  self:close()
end

function UIMultiplayerLevels:close()
  UIResizable.close(self)
  -- Back to the lobby (its room list), or the main menu if it went away.
  if TheApp.mp_lobby and (TheApp.mp_lobby.state == "connected" or TheApp.mp_lobby.state == "in_room") then
    self.ui:addWindow(UIMultiplayer(self.ui))
  else
    self.ui:openMainMenu()
  end
end

--! A level's name: the campaign town (`shared`: one shared hospital), or the
--! multiplayer map's name for this many players (a level with events of its
--! own on another level's map says so). Also for the lobby's Start new game.
function UIMultiplayerLevels.nameOf(level, shared, players)
  if shared then return plain(_S.level_names[level] or level):upper() end
  local levels = corsixth.require("mp_levels")
  local name = levels.levelName(TheApp, players, level) or tostring(level)
  local def = levels.LEVELS[levels.clamp(level)]
  if def.scenario and not def.name then name = plain(_S.multiplayer_window.levels_events):format(name) end
  return name
end

function UIMultiplayerLevels:levelName(i)
  return UIMultiplayerLevels.nameOf(i, self.shared, self.players)
end

--! The map file of the level shown (Levels folder): a campaign level's, or
--! the multiplayer map for this many players.
function UIMultiplayerLevels:mapFile()
  if self.shared then return "LEVEL.L" .. self.level, 1 end
  return self.levels.mapFile(TheApp, self.players, self.level), self.players
end

--! The preview of a map: per row, runs of tiles of one colour
--! ({x, length, {r, g, b}}), or false if the map cannot be read.
function UIMultiplayerLevels:preview()
  local file, players = self:mapFile()
  local room = self.room
  -- (An original map the level changes as it loads, as the game will have
  -- it: SPECIALISTS' ninth plot showed as eight, Jan, 2026-12-16.)
  local def = not self.shared and self.levels.LEVELS[self.level]
  local patch = def and def.map_patch and file:find("^LEVEL%.L") and def
  -- (A room's: the colours as its players chose them.)
  local key = file .. "/" .. players .. (patch and ("/" .. patch.map_patch) or "")
  if room then
    for i = 1, players do key = key .. "/" .. tostring(room.colours[i]) end
  end
  if self.previews[key] ~= nil then return self.previews[key] end
  local ok, data = pcall(TheApp.readDataFile, TheApp, "Levels", file)
  if ok and patch then data = self.levels.patchMap(patch, data) end
  local th = ok and type(data) == "string" and require("TH").map()
  if not (th and th:load(data)) then
    self.previews[key] = false
    return false
  end
  -- (A map for more players than shown: the others' plots are for sale.)
  local owners = math.min(th:getPlayerCount(), players)
  local w, h = th:size()
  local rows, plots = {}, {}
  for y = 1, h do
    local runs, run = {}, nil
    for x = 1, w do
      local f = th:getCellFlags(x, y)
      local plot = f.parcelId or 0
      plots[plot] = true
      local c
      if plot == 0 then
        c = f.passable and GROUND or NATURE
      elseif plot <= owners then
        local rgb = MultiplayerSession.colourRGB(room and room.colours[plot] or plot)
        -- (The building darker; a light colour only a little: white at 60%
        -- was the grey of the plots for sale. Jan, 2026-11-14.)
        local light = math.min(rgb[1], rgb[2], rgb[3]) > 200
        local k = f.hospital and (light and 0.85 or 0.6) or 1
        c = {math.floor(rgb[1] * k), math.floor(rgb[2] * k), math.floor(rgb[3] * k)}
      else
        c = f.hospital and SALE_IN or SALE_OUT
      end
      if run and run[3][1] == c[1] and run[3][2] == c[2] and run[3][3] == c[3] then
        run[2] = run[2] + 1
      else
        run = {x, 1, c}
        runs[#runs + 1] = run
      end
    end
    rows[y] = runs
  end
  rows.size = math.max(w, h)
  -- (What the info column says about the map: its size, the hospitals'
  -- starting plots and the plots for sale. Squally, 2026-12-03: are the maps
  -- for 8 bigger, or only more starts on the same land?)
  rows.w, rows.h, rows.owners, rows.for_sale = w, h, owners, 0
  for plot in pairs(plots) do
    if plot > owners then rows.for_sale = rows.for_sale + 1 end
  end
  self.previews[key] = rows
  return rows
end

--! What to say about the level shown: {lines on the right}, the briefing.
function UIMultiplayerLevels:details()
  local S = _S.multiplayer_window
  if self.shared then
    local intro = _S.introduction_texts["level" .. self.level]
    intro = intro and (plain(intro):gsub("//", " "):gsub("^%s+", "")) or ""
    return {S.levels_shared_note:format(self.level), self:mapFacts()}, intro
  end
  local def = self.levels.LEVELS[self.level]
  local g = def.goals
  local lines = {
    S.levels_money:format(amount(def.cash)), S.levels_goals,
    S.levels_goal_reputation:format(g.reputation), S.levels_goal_balance:format(amount(g.balance)),
    -- (TRIAGE: patients cured is the team's goal, per hospital in the game.)
    S.levels_goal_value:format(amount(g.value)),
    S.levels_goal_cured:format(def.scenario == "triage" and g.cured * self.players or g.cured),
    S.levels_goal_cure_rate:format(g.cure_rate),
  }
  -- (A map a player made: who.)
  if def.map_author and self.levels.ownMap(def, self.players) then
    table.insert(lines, 1, S.levels_map_by:format(def.map_author))
  end
  table.insert(lines, 1, self:mapFacts())
  local text = plain(S.levels_from_campaign):format(plain(_S.level_names[def.campaign] or def.campaign):upper(),
      def.campaign)
  if def.intro then text = text .. " " .. plain(S[def.intro]) end
  return lines, text
end

--! The map shown in a line: "128 x 128 tiles, 4 hospitals, 6 plots for
--! sale" (or "" if it cannot be read).
function UIMultiplayerLevels:mapFacts()
  local rows = self:preview()
  if not rows then return "" end
  return _S.multiplayer_window.levels_map_facts:format(rows.w, rows.h, rows.owners, rows.for_sale)
end

--! Draws the map's preview `size` screen pixels square at (x, y); false if
--! the map cannot be read.
function UIMultiplayerLevels:drawMap(canvas, x, y, size)
  local rows = self:preview()
  if not rows then return false end
  local tile = size / (rows.size or 128)
  for ty, runs in ipairs(rows) do
    for _, run in ipairs(runs) do
      local c = run[3]
      local rx, ry = math.floor((run[1] - 1) * tile), math.floor((ty - 1) * tile)
      canvas:drawRect(canvas:mapRGB(c[1], c[2], c[3]), x + rx, y + ry,
          math.floor((run[1] - 1 + run[2]) * tile) - rx, math.max(1, math.floor(ty * tile) - ry))
    end
  end
  return true
end

-- The finger form (dialogs/touch_form.lua; Jan, 2026-12-21: "the map
-- previews are still small ... May be good to simplify it"): the map as tall
-- as the screen on the left, the rows beside it (who plays where in a room;
-- the levels and Choose in the browser), and a row for the level's facts
-- and briefing, which are a page of their own.

--! The form shows the map beside its rows (not on the text's page).
function UIMultiplayerLevels:touchFormMap()
  return not self.touch_details
end

--! The form's rows: the window's own, a room's hospitals (colour and who),
--! and the row for the text.
function UIMultiplayerLevels:touchFormRows(rows)
  if self.touch_details then
    -- (The text's page: only Choose, under the text.)
    local out = {}
    for _, row in ipairs(rows) do
      for _, cell in ipairs(row.cells) do
        if cell.button == self.choose_button then
          cell.primary = true
          out[#out + 1] = {cells = {cell}}
        end
      end
    end
    return out
  end
  local details = {text = _S.touch_controls.level_details, x = 0, w = 200, more = true,
    action = function() self.touch_details = true end}
  local out = {}
  if self.room then
    for i = 1, self.room.count do
      out[#out + 1] = {cells = {{text = self.room.names[i] or "-", x = 0, w = 1,
        swatch = MultiplayerSession.colourRGB(self.room.colours[i] or i)}}}
    end
    out[#out + 1] = {cells = {details}}
    return out
  end
  -- The browser: the two lists' switch, the map's number of players,
  -- Choose with the text's row, then the levels two to a row.
  local level_of = {}
  for i, btn in ipairs(self.rows or {}) do level_of[btn.panel_for_sprite] = i end
  local levels, choose, others = {}, nil, {}
  for _, row in ipairs(rows) do
    for _, cell in ipairs(row.cells) do
      if level_of[cell.panel] then
        levels[#levels + 1] = cell
      elseif cell.button == self.choose_button then
        choose = cell
      else
        others[#others + 1] = cell
      end
    end
  end
  local switch, players = {}, nil
  for _, cell in ipairs(others) do
    if cell.button == self.players_button then players = cell else switch[#switch + 1] = cell end
  end
  if #switch > 0 then out[#out + 1] = {cells = switch} end
  if players then out[#out + 1] = {cells = {players}} end
  -- (Choose in gold: what to tap once a level is picked. Jan, 2026-12-21.)
  if choose then choose.primary = true end
  out[#out + 1] = {cells = choose and {choose, details} or {details}}
  for i = 1, #levels, 2 do
    out[#out + 1] = {cells = {levels[i], levels[i + 1]}}
  end
  return out
end

--! The text's page: the map's facts, the goals and the briefing.
function UIMultiplayerLevels:touchFormBody()
  if not self.touch_details then return nil end
  local lines, text = self:details()
  local out = {}
  for _, line in ipairs(lines) do
    if tostring(line) ~= "" then out[#out + 1] = plain(line) end
  end
  out[#out + 1] = plain(text)
  return table.concat(out, "  ")
end

--! Back from the text's page to the map (true: done).
function UIMultiplayerLevels:touchFormBack()
  if not self.touch_details then return false end
  self.touch_details = nil
  return true
end

function UIMultiplayerLevels:draw(canvas, x, y)
  UIResizable.draw(self, canvas, x, y)
  local s = TheApp.gfx:getUIScale()
  x, y = x + self.x * s, y + self.y * s
  if not self:drawMap(canvas, x + MAP_X * s, y + MAP_Y * s, 128 * TILE * s) then
    self.font:drawWrapped(canvas, _S.multiplayer_window.levels_no_map, x + (MAP_X + 10) * s,
        y + (MAP_Y + 100) * s, (128 * TILE - 20) * s, "center")
  end
  local lines, text = self:details()
  local ly = y + MAP_Y * s
  for _, line in ipairs(lines) do
    ly = self.font:drawWrapped(canvas, line, x + INFO_X * s, ly, (WIDTH - 20 - INFO_X) * s) + 4 * s
  end
  if self.room then
    -- Who plays where (on the left, where the browser lists the levels):
    -- each hospital's colour, and its players.
    local wy = y + MAP_Y * s
    for i = 1, self.room.count do
      local rgb = MultiplayerSession.colourRGB(self.room.colours[i] or i)
      canvas:drawRect(canvas:mapRGB(rgb[1], rgb[2], rgb[3]), x + 20 * s, wy + 2 * s, 12 * s, 12 * s)
      wy = self.font:drawWrapped(canvas, self.room.names[i] or "-", x + 38 * s, wy, (MAP_X - 48) * s) + 6 * s
    end
  elseif not self.shared then
    self.font:drawWrapped(canvas, _S.multiplayer_window.levels_legend, x + INFO_X * s, ly + 6 * s,
        (WIDTH - 20 - INFO_X) * s)
  end
  self.font:drawWrapped(canvas, text, x + MAP_X * s, y + TEXT_Y * s, self:textWidth() * s, nil,
      TEXT_ROWS, self.skip)
end
