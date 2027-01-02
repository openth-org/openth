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

--! Multiplayer competitive: buy a dirty trick against a rival's hospital
--! (MULTIPLAYER > DIRTY TRICKS). The first click on a level shows what it
--! does, a second click on it buys it: a lockstep command (`sabotage`, see
--! mp_sabotage.lua); the price is paid when it is done.
class "UIMultiplayerSabotage" (UIResizable)

---@class UIMultiplayerSabotage: UIResizable
---@operator call: UIMultiplayerSabotage
local UIMultiplayerSabotage = _G["UIMultiplayerSabotage"] ---@type UIMultiplayerSabotage

-- The window's greens; in a game with a hospital each, in the other
-- player's colour (MultiplayerSession.windowColours).
local GREEN = {
  bg      = Colours.PanelDefault,
  button  = Colours.PanelDefault,
  title   = Colours.Title,
  caption = Colours.Caption,
  setting = Colours.Setting,
  setting_active = Colours.SettingActive,
}

local WIDTH = 500
local ROW = 32 -- a trick: its name, then its three levels, on one line
local NAME_W = 140
local INFO_H = 56 -- the box saying what the chosen level does

--!param target (Hospital) optional: the rival to play tricks on
function UIMultiplayerSabotage:UIMultiplayerSabotage(ui, target)
  local sabotage = MultiplayerSession.sabotage
  local height = 40 + #sabotage.KINDS * ROW + INFO_H + 52
  self:UIResizable(ui, WIDTH, height, GREEN.bg)
  self.esc_closes = true
  self.resizable = false
  self.on_top = true
  self:setDefaultPosition(0.5, 0.2)
  self.default_button_sound = "selectx.wav"
  local S = _S.multiplayer_window
  self.world = ui.app.world
  self.hospital = ui.hospital
  self.target = target or self:_nextTarget(nil)
  local col = MultiplayerSession.windowColours(GREEN, self.world, self.target)
  self:setColour(col.bg)
  self.white_font = ui.app.gfx:loadFontAndSpriteTable("QData", "Font01V", nil, nil, { apply_ui_scale = true })
  self.info = S.sabotage_pick

  if not self.target then
    self.title_panel = self:addBevelPanel(20, 10, WIDTH - 40, 20, col.title)
    self.title_panel.lowered = true
    self.title_panel:setLabel(S.sabotage_alone)
    self:addBevelPanel(WIDTH - 130, height - 45, 110, 30, col.button):setLabel(S.sabotage_close)
        :makeButton(0, 0, 110, 30, nil, self.close)
    return
  end
  -- The rival and the buttons to change it, as in the trade window (Argus,
  -- 2026-11-28: one header for all, no "Next rival" below).
  self.who_panel = MultiplayerSession.addTargetHeader(self, self.target, self.previousRival, self.nextRival)

  local y = 40
  for _, kind in ipairs(sabotage.KINDS) do
    self:addBevelPanel(20, y, NAME_W, 26, col.caption):setLabel(S["sabotage_" .. kind]).lowered = true
    local prices = sabotage.PRICES[kind]
    local x0 = 20 + NAME_W + 8
    local w = math.floor((WIDTH - 20 - x0 - 6 * (#prices - 1)) / #prices)
    self.level_buttons = self.level_buttons or {}
    self.level_buttons[kind] = {}
    for level in ipairs(prices) do
      self.level_buttons[kind][level] = self:addBevelPanel(x0 + (level - 1) * (w + 6), y, w, 26, col.button)
          :makeButton(0, 0, w, 26, nil, --[[persistable:mp_sabotage_choose]] function() self:choose(kind, level) end)
    end
    y = y + ROW
  end
  self:_showLevels()
  self.info_y = y + 2
  self:addBevelPanel(20, self.info_y, WIDTH - 40, INFO_H, col.caption).lowered = true
  y = y + INFO_H + 10

  self.status_panel = self:addBevelPanel(20, y + 5, WIDTH - 160, 25, col.bg)
  self.status_panel:setLabel("")
  self.status_panel.lowered = true
  self.status_panel:setVisible(false) -- (shown with a message)
  self:addBevelPanel(WIDTH - 130, y + 2, 110, 30, col.button):setLabel(S.sabotage_close)
      :makeButton(0, 0, 110, 30, nil, self.close)
end

--! Each level's price for this player now, greyed out with the month it
--! can first be bought (sabotage.unlockMonth: the tricks unlock month by
--! month in the first year, on level 7 later). Again when the month changes
--! (onTick): prices change too.
function UIMultiplayerSabotage:_showLevels()
  local S = _S.multiplayer_window
  local sabotage = MultiplayerSession.sabotage
  local month = self.world.game_date:monthOfGame()
  self.shown_month = month
  for kind, buttons in pairs(self.level_buttons or {}) do
    local allowed = not sabotage.allowed or sabotage.allowed(self.world, kind)
    for level, button in ipairs(buttons) do
      local from = sabotage.unlockMonth(self.world, kind, level)
      local locked = from and month < from
      if not allowed then
        -- (The room's game options leave this trick out: the rat attack.)
        button.panel_for_sprite:setLabel(S.sabotage_level_off:format(level))
        button:setTooltip(S.sabotage_off_tooltip)
        locked = true
      elseif locked then
        button.panel_for_sprite:setLabel(S.sabotage_level_locked:format(level, from))
        button:setTooltip(S.sabotage_levels[kind][level] .. " " .. S.sabotage_locked_tooltip:format(from))
      else
        button.panel_for_sprite:setLabel(S.sabotage_level:format(level,
            sabotage.price(self.world, self.hospital, kind, level)))
        button:setTooltip(S.sabotage_levels[kind][level])
      end
      button:enable(not locked)
    end
  end
end

function UIMultiplayerSabotage:onTick()
  if self.level_buttons and self.world.game_date:monthOfGame() ~= self.shown_month then
    self:_showLevels()
  end
  return UIResizable.onTick(self)
end

--! The next rival after `current` (wrapping) that is still in the race (in a
--! race of two teams: on the other team).
function UIMultiplayerSabotage:_nextTarget(current)
  local hospitals = self.world.hospitals
  local n = self.world.mp_coop and self.world.mp_coop.players or 1
  local start = current and self.world:getHospitalIndex(current) or 0
  for step = 1, n do
    local h = hospitals[(start + step - 1) % n + 1]
    if h and self.world:mpRivals(self.hospital, h) and not h.mp_place then return h end
  end
end

--!param target (Hospital) optional: this rival instead of the next one
function UIMultiplayerSabotage:nextRival(target)
  target = target or self:_nextTarget(self.target)
  if target and target ~= self.target then
    local ui = self.ui
    self:close()
    ui:addWindow(UIMultiplayerSabotage(ui, target))
  end
end

--! The rival before this one (wrapping), as nextRival goes the other way.
function UIMultiplayerSabotage:previousRival()
  local h = MultiplayerSession.stepTarget(self.world, self.target, -1,
      function(other) return self.world:mpRivals(self.hospital, other) and not other.mp_place end)
  if h then return self:nextRival(h) end
end

function UIMultiplayerSabotage:draw(canvas, x_, y_)
  UIResizable.draw(self, canvas, x_, y_)
  MultiplayerSession.drawTitleTabs(canvas, self, x_, y_, self.target)
  MultiplayerSession.drawTargetFrame(canvas, self, self.who_panel, x_, y_)
  if not self.info_y then return end
  local s = TheApp.gfx:getUIScale()
  local x, y = self.x * s + x_, self.y * s + y_
  self.white_font:drawWrapped(canvas, self.info, x + 28 * s, y + (self.info_y + 6) * s, (WIDTH - 56) * s)
end

--! A level button: what it does, and a question whether to buy it, yes or
--! no (a second click used to buy it: players clicked on and on and bought
--! four evil handymen, 3 December 2026). Espionage, the headhunter and the
--! litter bomb go on to a window of their own instead (what to steal, whom
--! to tempt away, where to put it), which asks enough.
function UIMultiplayerSabotage:choose(kind, level)
  local S = _S.multiplayer_window
  local sabotage = MultiplayerSession.sabotage
  self.chosen_kind, self.chosen_level = kind, level
  self.info = S["sabotage_" .. kind] .. " L" .. level .. ": " .. S.sabotage_levels[kind][level]
  self:setStatus("")
  if kind == "espionage" or kind == "headhunter" or kind == "litter_bomb" or not self.target then
    return self:buy(kind, level)
  end
  -- (What cannot be done is said at once, without a question.)
  local why = sabotage.refusal(self.world, self.hospital, self.target, kind, level)
  if why then
    self.ui:playSound("wrong2.wav")
    self:setStatus(why)
    return
  end
  local text = S.sabotage_confirm:format(S["sabotage_" .. kind], level, self.target.name,
      sabotage.price(self.world, self.hospital, kind, level))
  self.ui:addWindow(UIConfirmDialog(self.ui, false, text,
      --[[persistable:multiplayer_sabotage_confirm]] function() self:buy(kind, level) end))
end

function UIMultiplayerSabotage:setStatus(text)
  if self.status_panel then self.status_panel:setLabel(text):setVisible((text or "") ~= "") end
end

--! Order a trick. The game checks again when the command runs (the same on
--! every computer); this only answers at once when it clearly cannot be done.
function UIMultiplayerSabotage:buy(kind, level)
  local session = TheApp.mp_session
  if not session or not self.target then return end
  local S = _S.multiplayer_window
  local why = MultiplayerSession.sabotage.refusal(self.world, self.hospital, self.target, kind, level)
  if why then
    self.ui:playSound("wrong2.wav")
    self:setStatus(why)
    return
  end
  if kind == "espionage" then
    -- The player picks what to steal first.
    self.ui:addWindow(UIMultiplayerSpy(self.ui, self, level))
    return
  end
  if kind == "headhunter" then
    -- The player picks whom to tempt away first (Jan, 2026-11-28).
    self.ui:addWindow(_G["UIMultiplayerHeadhunt"](self.ui, self, level))
    return
  end
  if kind == "litter_bomb" then
    -- The bomb goes onto the cursor, to be put down on a corridor of a
    -- rival (it is paid when it is down).
    local ui = self.ui
    self:close()
    ui:addWindow(_G["UIMultiplayerLitterBomb"](ui, {level = level, target = self.target}))
    return
  end
  session:issue({kind = "sabotage", trick = kind, level = level,
      to = self.world:getHospitalIndex(self.target)})
  self:setStatus(S.sabotage_sent)
end

--! Espionage: the rival's research results the player lacks (of the kinds
--! the level allows), to pick one (two at level 3) from before the spy goes.
class "UIMultiplayerSpy" (UIResizable)

---@class UIMultiplayerSpy: UIResizable
---@operator call: UIMultiplayerSpy
local UIMultiplayerSpy = _G["UIMultiplayerSpy"] ---@type UIMultiplayerSpy

local SPY_WIDTH = 420
local SPY_ROWS = 8
local SPY_ROW_H = 23

--!param tricks (UIMultiplayerSabotage) the dirty tricks window it came from
--!param level (integer) the espionage level bought
function UIMultiplayerSpy:UIMultiplayerSpy(ui, tricks, level)
  local S = _S.multiplayer_window
  local sabotage = MultiplayerSession.sabotage
  local height = 40 + SPY_ROWS * (SPY_ROW_H + 2) + 35 + 75
  local col = MultiplayerSession.windowColours(GREEN, tricks.world, tricks.target)
  self:UIResizable(ui, SPY_WIDTH, height, col.bg)
  self.esc_closes = true
  self.resizable = false
  self.on_top = true
  self:setDefaultPosition(0.5, 0.25)
  self.default_button_sound = "selectx.wav"
  self.tricks, self.level = tricks, level
  self.world, self.hospital, self.target = tricks.world, tricks.hospital, tricks.target
  self.items = sabotage.stealable(self.target, self.hospital, level)
  self.wanted = math.min(sabotage.spyItems(level), #self.items)
  self.selected, self.count, self.page = {}, 0, 1

  self:addBevelPanel(20, 10, SPY_WIDTH - 40, 20, col.title)
      :setLabel(S.sabotage_spy_caption:format(self.target.name, self.wanted)).lowered = true
  self.rows = {}
  for row = 1, SPY_ROWS do
    local y = 40 + (row - 1) * (SPY_ROW_H + 2)
    local panel = self:addBevelPanel(20, y, SPY_WIDTH - 40, SPY_ROW_H, col.setting, nil, nil, nil,
        col.setting_active)
    self.rows[row] = panel:makeToggleButton(0, 0, SPY_WIDTH - 40, SPY_ROW_H, nil,
        --[[persistable:mp_sabotage_toggle_row]] function(window, state) window:toggleRow(row, state) end)
  end
  local y = 40 + SPY_ROWS * (SPY_ROW_H + 2) + 5
  self.page_panel = self:addBevelPanel(20, y, 230, 28, col.caption)
  self.page_panel.lowered = true
  self:addBevelPanel(260, y, 65, 28, col.button):setLabel(S.research_previous)
      :makeButton(0, 0, 65, 28, nil, --[[persistable:mp_sabotage_page_back]] function(window) window:turnPage(-1) end)
  self:addBevelPanel(335, y, 65, 28, col.button):setLabel(S.research_next)
      :makeButton(0, 0, 65, 28, nil, --[[persistable:mp_sabotage_page_more]] function(window) window:turnPage(1) end)
  self.status_panel = self:addBevelPanel(20, height - 72, SPY_WIDTH - 40, 22, col.bg)
  self.status_panel.lowered = true
  self.status_panel:setLabel(S.sabotage_spy_pick)
  self:addBevelPanel(20, height - 45, 200, 30, col.button)
      :setLabel(S.sabotage_spy_steal:format(sabotage.price(self.world, self.hospital, "espionage", level)))
      :makeButton(0, 0, 200, 30, nil, self.steal)
  self:addBevelPanel(SPY_WIDTH - 140, height - 45, 120, 30, col.button):setLabel(S.sabotage_close)
      :makeButton(0, 0, 120, 30, nil, self.close)
  self:_showPage()
end

function UIMultiplayerSpy:draw(canvas, x_, y_)
  UIResizable.draw(self, canvas, x_, y_)
  MultiplayerSession.drawTitleTabs(canvas, self, x_, y_, self.target)
end

function UIMultiplayerSpy:_pages()
  return math.max(1, math.ceil(#self.items / SPY_ROWS))
end

function UIMultiplayerSpy:_showPage()
  local first = (self.page - 1) * SPY_ROWS
  for row, button in ipairs(self.rows) do
    local item = self.items[first + row]
    button:setLabel(item and item.name or "")
    button:enable(item ~= nil)
    if (item and self.selected[item.key] or false) ~= (button.toggled or false) then button:toggle() end
  end
  self.page_panel:setLabel(_S.multiplayer_window.research_page:format(self.page, self:_pages()))
end

function UIMultiplayerSpy:turnPage(delta)
  self.page = math.min(self:_pages(), math.max(1, self.page + delta))
  self:_showPage()
end

--! Pick an item, or drop it; at most as many as the level takes.
function UIMultiplayerSpy:toggleRow(row, state)
  local item = self.items[(self.page - 1) * SPY_ROWS + row]
  if not item then return end
  if state and not self.selected[item.key] then
    if self.count >= self.wanted then
      self.ui:playSound("wrong2.wav")
      self:_showPage() -- (un-presses it)
      return
    end
    self.selected[item.key], self.count = true, self.count + 1
  elseif not state and self.selected[item.key] then
    self.selected[item.key], self.count = nil, self.count - 1
  end
end

--! Send the spy for the items picked: a command, checked again when it runs.
function UIMultiplayerSpy:steal()
  local S = _S.multiplayer_window
  local session = TheApp.mp_session
  if not session then return end
  if self.count < self.wanted then
    self.ui:playSound("wrong2.wav")
    self.status_panel:setLabel(S.sabotage_spy_pick)
    return
  end
  local keys = {}
  for _, item in ipairs(self.items) do
    if self.selected[item.key] then keys[#keys + 1] = item.key end
  end
  session:issue({kind = "sabotage", trick = "espionage", level = self.level,
      to = self.world:getHospitalIndex(self.target), items = table.concat(keys, ";")})
  if self.tricks.setStatus then self.tricks:setStatus(S.sabotage_sent) end
  self:close()
end

--! Headhunter: the rival's staff a headhunter of this level may tempt away,
--! with their kind, specialisms, skill and pay, the most skilled first; the
--! player picks one before the headhunter goes (Jan, 2026-11-28: as with
--! espionage). The one picked leaves for the player's hospital unless the
--! rival pays their rise (sabotage.headhunt, sabotage.poached).
class "UIMultiplayerHeadhunt" (UIResizable)

---@class UIMultiplayerHeadhunt: UIResizable
---@operator call: UIMultiplayerHeadhunt
local UIMultiplayerHeadhunt = _G["UIMultiplayerHeadhunt"] ---@type UIMultiplayerHeadhunt

-- (560: a consultant's four specialisms with skill and pay fit in English.)
local HUNT_WIDTH = 560

--! Is this staff profile flag set (1, true; not 0 or nil)?
local function has(v) return v ~= nil and v ~= 0 and v ~= false end

--! A translated string's text (a string proxy otherwise prints as
--! "<LocalisedString> Current value:Nurse"; Jan's eu2 screenshot, 2026-11-28).
local function plain(s)
  return (tostring(s):gsub("^<LocalisedString> Current value:", ""))
end

--! `word` cut to its first four letters and a dot ("Psychiatrist": "Psyc.").
local function shortWord(word)
  local short, n = "", 0
  for ch in word:gmatch("[\1-\127\194-\244][\128-\191]*") do
    if n == 4 then return short .. "." end
    short, n = short .. ch, n + 1
  end
  return word
end

--!param tricks (UIMultiplayerSabotage) the dirty tricks window it came from
--!param level (integer) the headhunter level bought
function UIMultiplayerHeadhunt:UIMultiplayerHeadhunt(ui, tricks, level)
  local S = _S.multiplayer_window
  local sabotage = MultiplayerSession.sabotage
  local height = 40 + SPY_ROWS * (SPY_ROW_H + 2) + 35 + 75
  local col = MultiplayerSession.windowColours(GREEN, tricks.world, tricks.target)
  self:UIResizable(ui, HUNT_WIDTH, height, col.bg)
  self.esc_closes = true
  self.resizable = false
  self.on_top = true
  self:setDefaultPosition(0.5, 0.25)
  self.default_button_sound = "selectx.wav"
  self.tricks, self.level = tricks, level
  self.world, self.hospital, self.target = tricks.world, tricks.hospital, tricks.target
  self.staff = sabotage.headhuntCandidates(self.target, level)
  self.picked, self.page = nil, 1

  self:addBevelPanel(20, 10, HUNT_WIDTH - 40, 20, col.title)
      :setLabel(S.sabotage_headhunt_caption:format(self.target.name)).lowered = true
  self.rows = {}
  for row = 1, SPY_ROWS do
    local y = 40 + (row - 1) * (SPY_ROW_H + 2)
    local panel = self:addBevelPanel(20, y, HUNT_WIDTH - 40, SPY_ROW_H, col.setting, nil, nil, nil,
        col.setting_active)
    panel:setLabel("") -- (its font, to measure the lines: _showPage)
    self.rows[row] = panel:makeToggleButton(0, 0, HUNT_WIDTH - 40, SPY_ROW_H, nil,
        --[[persistable:mp_sabotage_pick_row]] function(window, state) window:pickRow(row, state) end)
  end
  local y = 40 + SPY_ROWS * (SPY_ROW_H + 2) + 5
  self.page_panel = self:addBevelPanel(20, y, HUNT_WIDTH - 190, 28, col.caption)
  self.page_panel.lowered = true
  self:addBevelPanel(HUNT_WIDTH - 160, y, 65, 28, col.button):setLabel(S.research_previous)
      :makeButton(0, 0, 65, 28, nil, --[[persistable:mp_sabotage_pick_back]] function(window) window:turnPage(-1) end)
  self:addBevelPanel(HUNT_WIDTH - 85, y, 65, 28, col.button):setLabel(S.research_next)
      :makeButton(0, 0, 65, 28, nil, --[[persistable:mp_sabotage_pick_more]] function(window) window:turnPage(1) end)
  self.status_panel = self:addBevelPanel(20, height - 72, HUNT_WIDTH - 40, 22, col.bg)
  self.status_panel.lowered = true
  self.status_panel:setLabel(S.sabotage_headhunt_pick)
  self:addBevelPanel(20, height - 45, 240, 30, col.button)
      :setLabel(S.sabotage_headhunt_send:format(sabotage.price(self.world, self.hospital, "headhunter", level)))
      :makeButton(0, 0, 240, 30, nil, self.send)
  self:addBevelPanel(HUNT_WIDTH - 140, height - 45, 120, 30, col.button):setLabel(S.sabotage_close)
      :makeButton(0, 0, 120, 30, nil, self.close)
  self:_showPage()
end

function UIMultiplayerHeadhunt:draw(canvas, x_, y_)
  UIResizable.draw(self, canvas, x_, y_)
  MultiplayerSession.drawTitleTabs(canvas, self, x_, y_, self.target)
end

--! A member of staff's line: name, kind and specialisms, skill, pay.
--!param fits (function, optional) whether a line fits its row; a line that
--! does not gets its kind and specialisms shortened, the last first.
function UIMultiplayerHeadhunt.rowText(staff, fits)
  local T = _S.staff_title
  local p = staff.profile
  local kinds = {}
  if p.humanoid_class == "Nurse" then
    kinds[1] = p.is_midwife == 1.0 and T.midwife or T.nurse
  else
    kinds[1] = has(p.is_consultant) and T.consultant or has(p.is_junior) and T.junior or T.doctor
    if has(p.is_surgeon) then kinds[#kinds + 1] = T.surgeon end
    if has(p.is_psychiatrist) then kinds[#kinds + 1] = T.psychiatrist end
    if has(p.is_researcher) then kinds[#kinds + 1] = T.researcher end
  end
  for i, k in ipairs(kinds) do kinds[i] = plain(k) end
  local name, skill, wage = plain(p:getFullName()), math.floor((p.skill or 0) * 100 + 0.5), math.floor(p.wage or 0)
  local function line()
    return plain(_S.multiplayer_window.sabotage_headhunt_row:format(name, table.concat(kinds, ", "), skill, wage))
  end
  local text = line()
  for i = #kinds, 1, -1 do
    if not fits or fits(text) then break end
    kinds[i] = shortWord(kinds[i])
    text = line()
  end
  return text
end

function UIMultiplayerHeadhunt:_pages()
  return math.max(1, math.ceil(#self.staff / SPY_ROWS))
end

function UIMultiplayerHeadhunt:_showPage()
  local first = (self.page - 1) * SPY_ROWS
  local scale = TheApp.gfx:getUIScale()
  for row, button in ipairs(self.rows) do
    local staff = self.staff[first + row]
    local panel = button.panel_for_sprite
    local function fits(text) return panel.label_font:sizeOf(text) <= (panel.w - 8) * scale end
    button:setLabel(staff and UIMultiplayerHeadhunt.rowText(staff, fits) or "")
    button:enable(staff ~= nil)
    if (staff ~= nil and self.picked == staff) ~= (button.toggled or false) then button:toggle() end
  end
  self.page_panel:setLabel(_S.multiplayer_window.research_page:format(self.page, self:_pages()))
end

function UIMultiplayerHeadhunt:turnPage(delta)
  self.page = math.min(self:_pages(), math.max(1, self.page + delta))
  self:_showPage()
end

--! Pick a member of staff (one only: another click picks another), or drop them.
function UIMultiplayerHeadhunt:pickRow(row, state)
  local staff = self.staff[(self.page - 1) * SPY_ROWS + row]
  if not staff then return end
  if state then
    self.picked = staff
  elseif self.picked == staff then
    self.picked = nil
  end
  self:_showPage()
end

--! Send the headhunter after the one picked: a command, checked again when
--! it runs (they may have left or got busy since).
function UIMultiplayerHeadhunt:send()
  local S = _S.multiplayer_window
  local session = TheApp.mp_session
  if not session then return end
  if not self.picked then
    self.ui:playSound("wrong2.wav")
    self.status_panel:setLabel(S.sabotage_headhunt_pick)
    return
  end
  session:issue({kind = "sabotage", trick = "headhunter", level = self.level,
      to = self.world:getHospitalIndex(self.target), staff = self.picked.mp_id})
  if self.tricks.setStatus then self.tricks:setStatus(S.sabotage_sent) end
  self:close()
end

--! Placing a litter bomb, as an object is placed (UIPlaceObjects): the bomb's
--! blueprint on the tile under the mouse, the floor marked green where it
--! can go and red where not (Argus). A click on a corridor of a rival's
--! hospital plants a bomb just bought from the dirty tricks window (it is
--! paid when it is down: the `sabotage` command with the spot), or throws on
--! the one this player's hospital picked up (`litter_bomb_throw`). A bomb
--! picked up cannot be put away: the window stays while the hospital holds
--! it (sabotage.syncBombWindow) and its fuse burns on.
class "UIMultiplayerLitterBomb" (UIResizable)

---@class UIMultiplayerLitterBomb: UIResizable
---@operator call: UIMultiplayerLitterBomb
local UIMultiplayerLitterBomb = _G["UIMultiplayerLitterBomb"] ---@type UIMultiplayerLitterBomb

local BOMB_W = 400
local BOMB_H = 118
-- The blueprint's floor tile, where the bomb can go and where not, and its
-- red picture (as UIPlaceObjects: map layer 4, the ghost palette).
local GOOD_TILE, BAD_TILE = 24 + 256 * 8, 67 + 256 * 8
local FLAG_ALTPAL = 16

--!param opts (table) {level = 1-3, target = Hospital} to plant a new bomb
--! (the view goes to `target` first), or {bomb = LitterBomb}: the one this
--! hospital holds, to throw on.
function UIMultiplayerLitterBomb:UIMultiplayerLitterBomb(ui, opts)
  local S = _S.multiplayer_window
  local col = GREEN -- (a bar while placing: the view shows whose hospital)
  self:UIResizable(ui, BOMB_W, BOMB_H, col.bg)
  self.resizable = false
  self.on_top = true
  self.esc_closes = not opts.bomb
  self:setDefaultPosition(0.5, 0.05)
  self.default_button_sound = "selectx.wav"
  self.world = ui.app.world
  self.hospital = ui.hospital
  self.bomb = opts.bomb
  self.level = opts.level
  self.target = opts.target
  self.white_font = ui.app.gfx:loadFontAndSpriteTable("QData", "Font01V", nil, nil, { apply_ui_scale = true })
  self.title_panel = self:addBevelPanel(20, 10, BOMB_W - 40, 20, col.title)
  self.title_panel.lowered = true
  self.title_panel:setLabel(self.bomb and S.sabotage_bomb_throw_title or
      (S.sabotage_litter_bomb .. " L" .. tostring(self.level)))
  self:addBevelPanel(20, 36, BOMB_W - 40, 40, col.caption).lowered = true
  self:addBevelPanel(20, BOMB_H - 36, 150, 26, col.button):setLabel(S.sabotage_next)
      :makeButton(0, 0, 150, 26, nil, self.nextRival)
  if not self.bomb then
    self:addBevelPanel(BOMB_W - 130, BOMB_H - 36, 110, 26, col.button):setLabel(S.sabotage_bomb_cancel)
        :makeButton(0, 0, 110, 26, nil, self.close)
  end
  local TH = require("TH")
  self.preview = TH.animation()
  -- (A game saved before there were litter bombs has the type from the
  -- game itself, App:afterLoad.)
  local bomb_type = self.world.object_types.litter_bomb or ui.app.objects.litter_bomb
  local anims = bomb_type.fuse_animations
  local world_anims = self.world.anims
  local _, ghost = ui.app.gfx:getPalette("MPalette.dat")
  for _, anim in ipairs(anims) do
    world_anims:setAnimationGhostPalette(anim, ghost, world_anims.Alt32_GreyScale)
  end
  self.preview:setAnimation(world_anims, self.bomb and self.bomb.animation_idx or anims[1])
  if self.target then
    MultiplayerSession.lookAtHospital(ui, self.target)
  end
end

--! The tile under the mouse, and whether the bomb may go there (and why not):
--! looked at again when the mouse moves to another tile, else twice a second.
function UIMultiplayerLitterBomb:_spot()
  local ui = self.ui
  if not ui.cursor_x then return end
  local wx, wy = ui:ScreenToWorld(ui.cursor_x, ui.cursor_y)
  local x, y = math.floor(wx), math.floor(wy)
  local now = require("sdl").getTicks()
  local c = self.spot_cache
  if c and c.x == x and c.y == y and now - c.at < 500 then return c end
  local sabotage = MultiplayerSession.sabotage
  local target, why = sabotage.bombSpot(self.world, self.hospital, x, y)
  if target and not self.bomb then
    why = sabotage.refusal(self.world, self.hospital, target, "litter_bomb", self.level)
    if why then target = nil end
  end
  c = {x = x, y = y, at = now, target = target, why = why}
  self.spot_cache = c
  return c
end

--! Is the screen point (x, y) of this window (its own coordinates) on it?
function UIMultiplayerLitterBomb:_inside(x, y)
  local s = TheApp.gfx:getUIScale()
  return x >= 0 and y >= 0 and x < self.width * s and y < self.height * s
end

function UIMultiplayerLitterBomb:onTick()
  -- A bomb held: its blueprint shows how much of the fuse is left.
  if self.bomb and self.bomb.animation_idx ~= self.preview_anim then
    self.preview_anim = self.bomb.animation_idx
    self.preview:setAnimation(self.world.anims, self.preview_anim)
  end
  -- The blueprint's fuse burns, and beeps, a frame a game hour, as a bomb's
  -- on the floor does (Argus: in the hands it beeped on every screen tick,
  -- three times as often at Normal speed, more at the slower ones, and on
  -- in a paused game). (Its frames carry the original's beep.)
  local hours = self.world.mp_hours or 0
  local last = self.preview_hours or hours
  for _ = 1, math.min(hours - last, 4) do self.preview:tick() end
  self.preview_hours = hours
  return UIResizable.onTick(self)
end

--! The floor of the tile `spot` (nil: none) marked green or red, the one
--! marked before cleared (picture only, this machine).
function UIMultiplayerLitterBomb:_markTile(spot)
  local key = spot and string.format("%d,%d,%s", spot.x, spot.y, spot.target and "+" or "-")
  if key == self.marked_key then return end
  local map = self.world.map.th
  if self.marked then map:setCell(self.marked[1], self.marked[2], 4, 0) end
  self.marked, self.marked_key = nil, key
  if spot then
    map:setCell(spot.x, spot.y, 4, spot.target and GOOD_TILE or BAD_TILE)
    self.marked = {spot.x, spot.y}
  end
end

function UIMultiplayerLitterBomb:close()
  self:_markTile(nil)
  return UIResizable.close(self)
end

function UIMultiplayerLitterBomb:draw(canvas, x_, y_)
  local S = _S.multiplayer_window
  local s = TheApp.gfx:getUIScale()
  local x, y = self.x * s + x_, self.y * s + y_
  local spot = self:_spot()
  local ui = self.ui
  -- The blueprint: on a tile of a hospital, not under this window, while the
  -- game lets the player act. (The mouse position can be fractional, SDL3 on
  -- a Mac or a scaled screen; drawing takes whole pixels.)
  local shown = spot and ui.cursor_x and self.world.user_actions_allowed and
      self.world:isOnMap(spot.x, spot.y) and self.world.map.th:getCellFlags(spot.x, spot.y).hospital and
      not self:_inside(math.floor(ui.cursor_x) - x, math.floor(ui.cursor_y) - y)
  self:_markTile(shown and spot or nil)
  if shown then
    local xpos, ypos = ui:WorldToScreen(spot.x, spot.y)
    local zoom = ui:getEffectiveZoom()
    if canvas:scale(zoom) then
      xpos, ypos = xpos / zoom, ypos / zoom
    end
    self.preview:setPartialFlag(FLAG_ALTPAL, not spot.target)
    self.preview:draw(canvas, math.floor(xpos), math.floor(ypos))
    canvas:scale(1)
  end
  UIResizable.draw(self, canvas, x_, y_)
  local text
  -- (A throw refused, the spot taken meanwhile: the bomb is still here.)
  if self.sent and require("sdl").getTicks() - self.sent > 3000 then self.sent = nil end
  if self.sent then
    text = S.sabotage_bomb_sent
  elseif spot and spot.why and spot.why ~= "not inside a hospital" then
    text = S.sabotage_bomb_not_here:format(spot.why)
  elseif self.bomb then
    local days = math.max(1, math.ceil((self.bomb.mp_bomb and self.bomb.mp_bomb.fuse or 0) / 50))
    text = S.sabotage_bomb_throw:format(days)
  else
    text = S.sabotage_bomb_place
  end
  self.white_font:drawWrapped(canvas, text, x + 28 * s, y + 42 * s, (BOMB_W - 56) * s)
end

function UIMultiplayerLitterBomb:onMouseUp(button, x, y)
  if self:_inside(x, y) then return UIResizable.onMouseUp(self, button, x, y) end
  if button == "right" then
    -- (Planting a new one: put it away. One picked up cannot be: the right
    -- button scrolls the view as ever.)
    if self.bomb then return false end
    self:close()
    return true
  end
  if button ~= "left" then return false end
  local session = TheApp.mp_session
  local spot = self:_spot()
  if not session or not spot then return true end
  if not spot.target then
    self.ui:playSound("wrong2.wav")
    return true
  end
  local to = self.world:getHospitalIndex(spot.target)
  -- (The sound of an object put down, as a bench or a plant.)
  self.ui:playSound("place_r.wav")
  if self.bomb then
    session:issue({kind = "litter_bomb_throw", bomb = self.bomb.mp_id, x = spot.x, y = spot.y})
    self.sent = require("sdl").getTicks()
  else
    session:issue({kind = "sabotage", trick = "litter_bomb", level = self.level, to = to, x = spot.x, y = spot.y})
    self:close()
  end
  return true
end

--! Look at the next rival's hospital (only the view moves).
function UIMultiplayerLitterBomb:nextRival()
  local world = self.world
  local n = world.mp_coop and world.mp_coop.players or 1
  local start = self.target and world:getHospitalIndex(self.target) or world:getHospitalIndex(self.hospital)
  for step = 1, n do
    local h = world.hospitals[(start + step - 1) % n + 1]
    if h and h ~= self.hospital and world:mpRivals(self.hospital, h) and not h.mp_place then
      self.target = h
      MultiplayerSession.lookAtHospital(self.ui, h)
      return
    end
  end
end
