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

--! Multiplayer in-game chat. Chat is not part of the game (no lockstep
--! command): the server relays CHAT lines, to everybody or to one player.
--!
--! UIMultiplayerChat shows the last lines at the top left of the game view,
--! each for a while on a bar in the sender's colour, and opens the input line
--! on Enter. UIMultiplayerChatInput is that line: Tab (or a click on the
--! "To ..." box) chooses who it is for (everybody, the own team in a race of
--! teams or the allies in co-op, then each other player), remembered for next
--! time; Enter sends, Escape closes.
class "UIMultiplayerChat" (Window)

---@class UIMultiplayerChat: Window
---@operator call: UIMultiplayerChat
local UIMultiplayerChat = _G["UIMultiplayerChat"] ---@type UIMultiplayerChat

local SHOW_MS = 30000 -- how long a line stays
local LINES = 6

-- The bar behind a player's lines (dark enough for the white font), by their
-- hospital in a game with a hospital each, else by peer: darker versions of
-- the hospital colours (mustard, salmon, lavender, white: the patients'
-- shirts and the staff bars, MultiplayerSession.markerColour). Bots are grey,
-- private lines get a purple mark at the start, team lines a green one.
local PLAYER_COLOURS = {
  {135, 98, 14}, {150, 62, 52}, {82, 66, 152}, {92, 104, 124},
  {45, 115, 30}, {30, 60, 155}, {20, 110, 125}, {12, 12, 12},
}
local BOT_COLOUR, NOTICE_COLOUR, PRIVATE_MARK = {75, 75, 75}, {30, 30, 40}, {180, 90, 255}
local TEAM_MARK = {70, 210, 90}

--! The colour of a player's chat lines.
--!param peer (integer) the sender's peer number (or, in a game with a
--! hospital each, their hospital's colour: MultiplayerSession.hospitalColour)
--!param bot (boolean) the sender is a computer player
function UIMultiplayerChat.colourOf(peer, bot)
  if bot then return BOT_COLOUR end
  if not peer then return NOTICE_COLOUR end
  return PLAYER_COLOURS[(peer - 1) % #PLAYER_COLOURS + 1]
end

-- Milliseconds. (SDL is a module, not a global: rawget(_G, "SDL") was always
-- nil, the clock always 0, and chat lines never went away.)
local clock
local function now()
  clock = clock or MultiplayerSession.defaultClock() -- (loaded after this file)
  return clock()
end

function UIMultiplayerChat:UIMultiplayerChat(ui)
  self:Window()
  self.ui = ui
  self.x, self.y = 0, 0
  self.width, self.height = 0, 0
  self.on_top = false
  self.lines = {}
  self.font = ui.app.gfx:loadFontAndSpriteTable("QData", "Font01V", nil, nil, { apply_ui_scale = true })
  self:addKeyHandler("ingame_mp_chat", self.openInput)
  self:addKeyHandler("ingame_mp_next_hospital", self.nextHospital)
  self:addKeyHandler("ingame_mp_own_hospital", self.ownHospital)
end

--! The next hospital key (ingame_mp_next_hospital, N by default): the view
--! goes to the next hospital's starting place, each press the next one.
function UIMultiplayerChat:nextHospital()
  local world = self.ui.app.world
  if not world or not world.mp_coop then return end
  local last = self.looked_at or world:getHospitalIndex(self.ui.hospital)
  local index = MultiplayerSession.nextHospital(world, last)
  local hospital = index and world.hospitals[index]
  if not hospital then return end
  self.looked_at = index
  MultiplayerSession.lookAtHospital(self.ui, hospital)
  self:add(_S.multiplayer_window.looking_at:format(hospital.name), true,
      UIMultiplayerChat.colourOf(MultiplayerSession.hospitalColour(world, hospital)))
end

--! The own hospital key (ingame_mp_own_hospital, Shift+N by default): the
--! view goes straight back to this player's own hospital (Argus), and the
--! next hospital key starts again from there.
function UIMultiplayerChat:ownHospital()
  local world = self.ui.app.world
  local hospital = self.ui.hospital
  if not world or not world.mp_coop or not hospital then return end
  self.looked_at = nil
  MultiplayerSession.lookAtHospital(self.ui, hospital)
  self:add(_S.multiplayer_window.looking_at:format(hospital.name), true,
      UIMultiplayerChat.colourOf(MultiplayerSession.hospitalColour(world, hospital)))
end

--! Never in the way of clicks on the map.
function UIMultiplayerChat:hitTest()
  return false
end

--! Add a line.
--!param private (boolean or "team") only for this player (or sent by them
--! to one), or a line to (or from) a team mate
--!param colour ({r, g, b} or nil) the sender's colour (UIMultiplayerChat.colourOf)
function UIMultiplayerChat:add(text, private, colour)
  if type(text) == "userdata" then text = require("TH").stringProxy._unwrap(text) end -- a game string
  self.lines[#self.lines + 1] = {text = tostring(text), private = private, at = now(),
      colour = colour or NOTICE_COLOUR}
  while #self.lines > 20 do table.remove(self.lines, 1) end
end

function UIMultiplayerChat:draw(canvas, x, y)
  local s = TheApp.gfx:getUIScale()
  local t = now()
  local shown = {}
  for i = #self.lines, 1, -1 do
    local line = self.lines[i]
    if t - line.at > SHOW_MS or #shown >= LINES then break end
    table.insert(shown, 1, line)
  end
  local ly = y + 28 * s -- below the menu bar
  -- (Below the mini-map, when the player has that in the top left corner.)
  local left, room = 6 * s, math.huge
  if #shown > 0 then
    local Minimap = cth_require("minimap")
    local z, h = self._zoom or 1, LINES * 18 * s * (self._zoom or 1)
    local top
    top, room = Minimap.chatTop(self.ui, (ly - y) * z, 300 * s * z, h)
    ly, room = y + top / z, room / z
    -- (Beside the Menu and Chat buttons of a touch screen.)
    left = math.floor(Minimap.chatLeft(self.ui, left * z, (ly - y) * z, h) / z)
  end
  -- (A long line wraps onto more rows, each on a bar as wide as its text.)
  -- (Drawn twice as big on a touch screen, Window.zoomOf: half as wide.)
  local max_w = math.min(560 * s, (TheApp.video:getRenderSize()) / (self._zoom or 1) - left - 34 * s)
  -- (Where the mini-map or the bottom bar leaves less room, the oldest lines go.)
  local rows = 0
  for i = #shown, 1, -1 do
    rows = rows + #self:_rows(shown[i], max_w)
    if i < #shown and rows * 18 * s > room then
      for _ = 1, i do table.remove(shown, 1) end
      break
    end
  end
  for _, line in ipairs(shown) do
    local c = line.colour
    for _, row in ipairs(self:_rows(line, max_w)) do
      local w = self.font:sizeOf(row) + 8 * s
      canvas:drawRect(canvas:mapRGB(c[1], c[2], c[3]), x + left, ly, w, 16 * s)
      if line.private then
        local m = line.private == "team" and TEAM_MARK or PRIVATE_MARK
        canvas:drawRect(canvas:mapRGB(m[1], m[2], m[3]), x + left, ly, 3 * s, 16 * s)
      end
      self.font:draw(canvas, row, x + left + 4 * s, ly + 3 * s)
      ly = ly + 18 * s
    end
  end
end

--! A line's text word-wrapped to `max_w` pixels (kept until the width
--! changes).
function UIMultiplayerChat:_rows(line, max_w)
  if line.rows and line.rows_w == max_w then return line.rows end
  line.rows, line.rows_w = UIMultiplayerChat.wrap(self.font, line.text, max_w), max_w
  return line.rows
end

--! `text` word-wrapped to `max_w` pixels of `font`: its rows.
function UIMultiplayerChat.wrap(font, text, max_w)
  local rows, cur = {}, nil
  for word in text:gmatch("%S+") do
    local try = cur and (cur .. " " .. word) or word
    if cur and font:sizeOf(try) > max_w then
      rows[#rows + 1] = cur
      cur = word
    else
      cur = try
    end
  end
  rows[#rows + 1] = cur or ""
  return rows
end

--! The chat key (ingame_mp_chat, Y by default): open the input line. In
--! multiplayer the chat key is the chat's alone (see UI:onKeyDown).
function UIMultiplayerChat:openInput()
  if self.ui:getWindow(UIMultiplayerChatInput) or not TheApp.mp_session then return end
  local input = UIMultiplayerChatInput(self.ui)
  input.box.skip_key_text = true -- the letter of the key that opened it
  self.ui:addWindow(input)
end

--! The chat key's name for the menu, e.g. "Y".
function UIMultiplayerChat.keyLabel()
  local key = TheApp.hotkeys and TheApp.hotkeys.ingame_mp_chat or "y"
  if type(key) == "table" then key = table.concat(key, "+") end
  return string.upper(tostring(key))
end

class "UIMultiplayerChatInput" (UIResizable)

---@class UIMultiplayerChatInput: UIResizable
---@operator call: UIMultiplayerChatInput
local UIMultiplayerChatInput = _G["UIMultiplayerChatInput"] ---@type UIMultiplayerChatInput

local WIDTH = 480

function UIMultiplayerChatInput:UIMultiplayerChatInput(ui)
  self:UIResizable(ui, WIDTH, 40, Colours.PanelDefault)
  self.resizable = false
  self.on_top = true
  self.esc_closes = true
  -- Just above the bottom bar; on a touch screen at the top, where the
  -- phone's keyboard does not cover it.
  if TheApp.touch_seen then
    self:setPosition(10, 10)
  else
    self:setPosition(10, -70)
  end
  self.target_panel = self:addBevelPanel(8, 8, 110, 24, Colours.Caption)
  self.target_panel.lowered = true
  -- (A click does what Tab does: the box says who it is for, and players
  -- did not find the team behind Tab.)
  self.target_panel:makeButton(0, 0, 110, 24, nil, self.nextTarget)
      :setTooltip(_S.tooltip.multiplayer_window.chat_target)
  self.box = self:addBevelPanel(124, 8, WIDTH - 132, 24, Colours.Textbox, Colours.PanelDefault,
      Colours.PanelDefault):setAutoClip(true)
      :makeTextbox(--[[persistable:mp_chat_send]] function() self:send() end,
                   --[[persistable:mp_chat_abort]] function() self:close() end)
      :allowedInput({"alpha", "numbers", "misc"}):characterLimit(120)
  -- Tab (reserved by text boxes) chooses who the message is for.
  self.box.keyInput = --[[persistable:mp_chat_keyinput]] function(box, char, rawchar)
    box.skip_key_text = nil -- the next key types as usual
    if char == "tab" then
      box.panel.window:nextTarget()
      return true
    end
    return _G["Textbox"].keyInput(box, char, rawchar) -- (a global class, not declared for luacheck)
  end
  -- The chat key's own letter arrives as text right after it opened the line.
  self.box.textInput = --[[persistable:mp_chat_textinput]] function(box, text)
    if box.skip_key_text then
      box.skip_key_text = nil
      return true
    end
    return _G["Textbox"].textInput(box, text)
  end
  -- A line longer than the box scrolls: the part around the cursor stays in
  -- view and the start goes off to the left. (Argus, 2026-11-14: the text
  -- was cut off with "..." and he typed on blind.)
  self.box.panel.drawLabel = --[[persistable:mp_chat_draw_label]] function(panel, canvas, x, y, limit)
    return panel.window:_drawLine(panel, canvas, x, y, limit)
  end
  -- (From the left, as a line one types: centred, the room kept for the
  -- cursor was half on the left, and it touched the box's right edge.)
  self.box.panel.align = "left"
  self:_showTarget()
  self.box:setActive(true)
end

-- Pixels between the box's left edge and the line (besides the panel's own 2).
local LINE_INSET = 2

--! Is byte `i` of `text` inside a character (a UTF-8 continuation byte)?
local function inside_char(text, i)
  local b = text:byte(i)
  return b ~= nil and b >= 0x80 and b < 0xC0
end

--! The part of the line `text` that shows in the box: from and to (byte
--! positions, whole characters), the cursor (after byte `cursor`) always in
--! it. The view only moves when the cursor would leave it.
function UIMultiplayerChatInput:_view(panel, text, cursor)
  local s = panel.apply_ui_scale and TheApp.gfx:getUIScale() or 1
  -- (Room for the cursor after the last letter, Textbox:drawCursor, and a
  -- small gap before the box's edge: Jan saw it touch the frame.)
  local width = panel.w * s - 4 * s - panel.label_font:sizeOf("0") - 5 * s - LINE_INSET * s
  local function wide(a, b)
    local _, w = panel.label_font:draw(nil, text:sub(a, b), 0, 0)
    return w
  end
  if wide(1, #text) <= width then
    self.view_from = 1
    return 1, #text
  end
  local from = math.min(self.view_from or 1, cursor + 1)
  while inside_char(text, from) do from = from + 1 end
  while from <= cursor and wide(from, cursor) > width do
    from = from + 1
    while inside_char(text, from) do from = from + 1 end
  end
  -- After the cursor, as much as fits.
  local to = cursor
  while to < #text do
    local stop = to + 1
    while inside_char(text, stop + 1) do stop = stop + 1 end
    if wide(from, stop) > width then break end
    to = stop
  end
  self.view_from = from
  return from, to
end

--! Draw the typed line (Panel:drawLabel for the box's panel), only the part
--! that shows (UIMultiplayerChatInput:_view); `limit` as for drawLabel, its
--! character counted in the whole line (the cursor's place).
function UIMultiplayerChatInput:_drawLine(panel, canvas, x, y, limit)
  local Panel = _G["Panel"] -- (a global class, not declared for luacheck)
  local text = panel.label
  if type(text) ~= "string" or not self.box then return Panel.drawLabel(panel, canvas, x, y, limit) end
  local from, to = self:_view(panel, text, math.min(self.box.cursor_pos[2] or #text, #text))
  local cut = limit and {limit[1], math.max(0, math.min(limit[2], to) - from + 1)}
  local clip = panel.auto_clip
  panel.label, panel.auto_clip = text:sub(from, to), false
  local s = panel.apply_ui_scale and TheApp.gfx:getUIScale() or 1
  local ok, next_y, last_x = pcall(Panel.drawLabel, panel, canvas, x + LINE_INSET * s, y, cut)
  panel.label, panel.auto_clip = text, clip
  if not ok then error(next_y, 0) end
  return next_y, last_x
end

function UIMultiplayerChatInput:_lobby()
  local session = TheApp.mp_session
  return session and session.lobby, session
end

--! The other players still in the game: {peer, name}, in peer order.
function UIMultiplayerChatInput:_others()
  local lobby, session = self:_lobby()
  local others = {}
  for _, p in ipairs(lobby and lobby.game_players or {}) do
    if p.peer ~= session.peer_id and p.connected then others[#others + 1] = p end
  end
  return others
end

--! This player's team mates (a race of teams) or allies (co-op) still in the
--! game: their peers (MultiplayerLobby:teamMates).
function UIMultiplayerChatInput:_teamMates()
  local lobby, session = self:_lobby()
  return lobby and lobby:teamMates(TheApp.world, session.peer_id) or {}
end

--! Who a line can be for, in Tab order: everybody (nil), the own team
--! ("team": the team mates, or the allies, when there is one), then each other
--! player (their peer).
function UIMultiplayerChatInput:_targets()
  local targets = {false}
  if #self:_teamMates() > 0 then targets[#targets + 1] = "team" end
  for _, p in ipairs(self:_others()) do targets[#targets + 1] = p.peer end
  return targets
end

function UIMultiplayerChatInput:_showTarget()
  local lobby = self:_lobby()
  local S = _S.multiplayer_window
  local label
  if lobby and lobby.chat_target == "team" and #self:_teamMates() > 0 then
    label = MultiplayerLobby.alliesWord(TheApp.world) and S.chat_to_allies or S.chat_to_team
  end
  for _, p in ipairs(self:_others()) do
    if lobby and p.peer == lobby.chat_target then label = S.chat_to:format(p.name) end
  end
  if lobby and not label then lobby.chat_target = nil end -- that player (or team) is gone
  self.target_panel:setLabel(label or S.chat_to_all)
end

--! Tab: everybody, the own team, then each other player in turn.
function UIMultiplayerChatInput:nextTarget()
  local lobby = self:_lobby()
  if not lobby then return end
  local targets = self:_targets()
  local next_target = false
  for i, target in ipairs(targets) do
    if target == (lobby.chat_target or false) then next_target = targets[i + 1] or false end
  end
  lobby.chat_target = next_target or nil
  self:_showTarget()
end

function UIMultiplayerChatInput:send()
  local lobby = self:_lobby()
  local text = tostring(self.box.text or ""):match("^%s*(.-)%s*$")
  if lobby and text ~= "" then
    if lobby.chat_target == "team" then
      local mates = self:_teamMates()
      if #mates > 0 then lobby:send("CHAT", {text = text, to = table.concat(mates, ","), team = 1}) end
    else
      lobby:send("CHAT", {text = text, to = lobby.chat_target})
    end
  end
  self:close()
end

--------------------------------------------------------------------------------

--! MULTIPLAYER > CHAT HISTORY (Argus, 2026-12-23): who wrote what in this
--! room, as far as this player saw it (MultiplayerLobby.chat_history: not the
--! others' private lines, not bots' lines that BOT CHAT hides), oldest first,
--! on a solid background, with a scroll bar. "Players only" leaves the bots'
--! lines out.
class "UIMultiplayerChatHistory" (UIResizable)

---@class UIMultiplayerChatHistory: UIResizable
---@operator call: UIMultiplayerChatHistory
local UIMultiplayerChatHistory = _G["UIMultiplayerChatHistory"] ---@type UIMultiplayerChatHistory

local HISTORY_W, HISTORY_ROWS, ROW_H = 560, 16, 16
local TEXT_X, TIME_W = 26, 44 -- a row's text, after the time

function UIMultiplayerChatHistory:UIMultiplayerChatHistory(ui)
  local S = _S.multiplayer_window
  local text_h = HISTORY_ROWS * ROW_H + 8
  self:UIResizable(ui, HISTORY_W, 72 + text_h + 42, Colours.PanelDefault)
  self.resizable = false
  self.on_top = true
  self.esc_closes = true
  self.modal_class = "mp_chat_history"
  self:setDefaultPosition(0.5, 0.35)
  self.default_button_sound = "selectx.wav"
  self.font = ui.app.gfx:loadFontAndSpriteTable("QData", "Font01V", nil, nil, { apply_ui_scale = true })
  self:addBevelPanel(20, 10, HISTORY_W - 40, 20, Colours.Title):setLabel(S.chat_history_caption).lowered = true
  local function filter(x, label, players_only)
    return self:addBevelPanel(x, 38, 160, 24, Colours.PanelDefault, nil, nil, nil, Colours.Textbox):setLabel(label)
        :makeToggleButton(0, 0, 160, 24, nil,
            --[[persistable:mp_chat_history_filter]] function() self:setFilter(players_only) end)
  end
  self.all_button = filter(20, S.chat_history_all, false)
  self.players_button = filter(186, S.chat_history_players, true)
  self.text_panel = self:addBevelPanel(20, 70, HISTORY_W - 64, text_h, Colours.Textbox)
  self.text_panel.lowered = true
  self.scrollbar = self:addColourPanel(HISTORY_W - 40, 70, 20, text_h, 40, 40, 60)
      :makeScrollbar(Colours.PanelDefault, --[[persistable:mp_chat_history_scroll]] function() end, 1, 1, HISTORY_ROWS)
  self:addBevelPanel(HISTORY_W / 2 - 50, 70 + text_h + 10, 100, 24, Colours.PanelDefault):setLabel(S.options_close)
      :makeButton(0, 0, 100, 24, nil, self.close)
  self:setFilter(TheApp.mp_chat_players_only or false)
end

--! Everybody's lines, or only those of the people (kept until the game ends).
function UIMultiplayerChatHistory:setFilter(players_only)
  self.players_only = players_only
  TheApp.mp_chat_players_only = players_only
  self.all_button:setToggleState(not players_only)
  self.players_button:setToggleState(players_only)
  self.rows = nil
  self:update()
end

--! The rows to show of the lines `history`: {text, colour, time (a line's
--! first row only), private}.
function UIMultiplayerChatHistory.rowsOf(history, players_only, font, max_w)
  local rows = {}
  for _, line in ipairs(history) do
    if not (players_only and line.bot) then
      for i, text in ipairs(UIMultiplayerChat.wrap(font, line.text, max_w)) do
        rows[#rows + 1] = {text = text, colour = line.colour, private = line.private,
            time = i == 1 and line.time or nil}
      end
    end
  end
  return rows
end

--! The list anew after a new line, another filter or another scale. At its
--! end it stays at the end; else at its place.
function UIMultiplayerChatHistory:update()
  local lobby = TheApp.mp_session and TheApp.mp_session.lobby
  local history = lobby and lobby.chat_history or {}
  local s = TheApp.gfx:getUIScale()
  local count = lobby and lobby.chat_history_count or 0
  if self.rows and self.rows_count == count and self.rows_scale == s then return end
  local bar = self.scrollbar
  local at_end = not self.rows or bar.value + bar.page_size > bar.max_value
  self.rows = UIMultiplayerChatHistory.rowsOf(history, self.players_only, self.font,
      (HISTORY_W - 64 - TEXT_X - TIME_W - 6) * s)
  self.rows_count, self.rows_scale = count, s
  local last = math.max(1, #self.rows - HISTORY_ROWS + 1)
  bar:setRange(1, math.max(1, #self.rows), HISTORY_ROWS, at_end and last or math.min(bar.value, last))
end

function UIMultiplayerChatHistory:onTick()
  self:update()
  return UIResizable.onTick(self)
end

--! The mouse wheel scrolls the list, three rows at a time.
function UIMultiplayerChatHistory:onMouseWheel(x, y)
  if y == 0 then return UIResizable.onMouseWheel(self, x, y) end
  self:_scrollTo(self.scrollbar.value - 3 * y)
  return true
end

--! Row `row` comes to the top, as far as the list goes.
function UIMultiplayerChatHistory:_scrollTo(row)
  local bar = self.scrollbar
  local last = math.max(1, bar.max_value - bar.page_size + 1)
  bar:setRange(bar.min_value, bar.max_value, bar.page_size, math.max(1, math.min(last, row)))
end

--! A finger on the text scrolls it, as in any phone app; it moved the whole
--! window. (By its title and frame the window still moves; a mouse has its
--! wheel, and moves the window by the text as it does any other.)
function UIMultiplayerChatHistory:onMouseDown(button, x, y)
  local s = TheApp.gfx:getUIScale()
  local p = self.text_panel
  if button == "left" and TheApp.touch_input and self.visible and
      x >= p.x * s and x < (p.x + p.w) * s and y >= p.y * s and y < (p.y + p.h) * s then
    self.text_held = {y = y, row = self.scrollbar.value, touch = TheApp.touch}
    self:bringToTop()
    return true
  end
  return UIResizable.onMouseDown(self, button, x, y)
end

function UIMultiplayerChatHistory:onMouseMove(x, y, dx, dy)
  -- (Only by the touch that took it: one that became a pinch never let go.)
  local held = self.text_held
  if not held or held.touch ~= TheApp.touch then return UIResizable.onMouseMove(self, x, y, dx, dy) end
  self:_scrollTo(held.row + math.floor((held.y - y) / (ROW_H * TheApp.gfx:getUIScale()) + 0.5))
  return true
end

function UIMultiplayerChatHistory:onMouseUp(button, x, y)
  if button == "left" and self.text_held then
    self.text_held = nil
    return true
  end
  return UIResizable.onMouseUp(self, button, x, y)
end

function UIMultiplayerChatHistory:draw(canvas, x, y)
  UIResizable.draw(self, canvas, x, y)
  local s = TheApp.gfx:getUIScale()
  local left, top = x + (self.x + 20) * s, y + (self.y + 74) * s
  local rows = self.rows or {}
  if #rows == 0 then
    self.font:draw(canvas, _S.multiplayer_window.chat_history_empty, left + 8 * s, top + 2 * s)
    return
  end
  for i = 1, HISTORY_ROWS do
    local row = rows[self.scrollbar.value + i - 1]
    if not row then break end
    local ry = top + (i - 1) * ROW_H * s
    local c = row.colour
    canvas:drawRect(canvas:mapRGB(c[1], c[2], c[3]), left + 6 * s, ry, 12 * s, ROW_H * s)
    if row.private then
      local m = row.private == "team" and TEAM_MARK or PRIVATE_MARK
      canvas:drawRect(canvas:mapRGB(m[1], m[2], m[3]), left + 6 * s, ry, 3 * s, ROW_H * s)
    end
    if row.time then self.font:draw(canvas, row.time, left + TEXT_X * s, ry + 2 * s) end
    self.font:draw(canvas, row.text, left + (TEXT_X + TIME_W) * s, ry + 2 * s)
  end
end

--! (A window of a saved game: its lines are gone.)
function UIMultiplayerChatHistory:afterLoad(old, new)
  UIResizable.afterLoad(self, old, new)
  self:close()
end
