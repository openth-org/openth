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

--! Multiplayer co-op: offer research to another player's hospital, free or
--! for a price. Lists what this hospital knows and the other one does not
--! (MultiplayerSession.shareableResearch); the offer is the offer_research
--! command, and the other player accepts or declines it in a fax.
class "UIMultiplayerResearch" (UIResizable)

---@class UIMultiplayerResearch: UIResizable
---@operator call: UIMultiplayerResearch
local UIMultiplayerResearch = _G["UIMultiplayerResearch"] ---@type UIMultiplayerResearch

-- The window's greens; in a game with a hospital each, in the other
-- player's colour (MultiplayerSession.windowColours).
local GREEN = {
  bg             = Colours.PanelDefault,
  button         = Colours.PanelDefault,
  setting        = Colours.Setting,
  setting_active = Colours.SettingActive,
  title          = Colours.Title,
  caption        = Colours.Caption,
}

local WIDTH = 420
local ROWS = 8
local ROW_H = 23
local BAR_X, BAR_W = 20, 260 -- the price slider, in window coordinates

--!param target (Hospital) optional; the hospital to offer to (default: the next one)
function UIMultiplayerResearch:UIMultiplayerResearch(ui, target)
  local S = _S.multiplayer_window
  local height = 40 + ROWS * (ROW_H + 2) + 5 + 38 + 30 + 75
  self:UIResizable(ui, WIDTH, height, GREEN.bg)
  self.esc_closes = true
  self.resizable = false
  self.on_top = true
  self:setDefaultPosition(0.5, 0.15)
  self.default_button_sound = "selectx.wav"
  self.world = ui.app.world
  self.hospital = ui.hospital
  self.target = target or self:_nextTarget(nil)
  local col = MultiplayerSession.windowColours(GREEN, self.world, self.target)
  self:setColour(col.bg)
  self.selected = {}
  self.page = 1
  self.price = 0
  -- (A rival pays at least $1,000: Jan, 2026-11-12. An ally: free to start with.)
  self.min_price = self.target and self.world:mpRivals(self.hospital, self.target) and
      MultiplayerSession.RIVAL_MIN_PRICE or 0

  if not self.target then
    self:addBevelPanel(20, 10, WIDTH - 40, 20, col.title):setLabel(S.trade_alone).lowered = true
    self:addBevelPanel(WIDTH - 140, height - 45, 120, 30, col.button):setLabel(S.trade_close)
        :makeButton(0, 0, 120, 30, nil, self.close)
    return
  end
  -- Who it goes to and the buttons to change it, as in the trade window
  -- (Argus, 2026-11-28: one header for both, no "Next player" below).
  self.who_panel = MultiplayerSession.addTargetHeader(self, self.target, self.previousPlayer, self.nextPlayer)
  self.items = MultiplayerSession.shareableResearch(self.hospital, self.target)

  -- The list (one page of ROWS) and its paging.
  self.rows = {}
  for row = 1, ROWS do
    local y = 40 + (row - 1) * (ROW_H + 2)
    local panel = self:addBevelPanel(20, y, WIDTH - 40, ROW_H, col.setting, nil, nil, nil, col.setting_active)
    self.rows[row] = panel:makeToggleButton(0, 0, WIDTH - 40, ROW_H, nil,
        --[[persistable:mp_research_toggle_row]] function(window, state) window:toggleRow(row, state) end)
  end
  local y = 40 + ROWS * (ROW_H + 2) + 5
  self.all_button = self:addBevelPanel(20, y, 100, 28, col.setting, nil, nil, nil, col.setting_active)
      :setLabel(S.research_all):makeToggleButton(0, 0, 100, 28, nil, self.toggleAll)
  self.page_panel = self:addBevelPanel(130, y, 140, 28, col.caption)
  self.page_panel.lowered = true
  -- (The game's font has no arrows or slashes: words instead.)
  self:addBevelPanel(280, y, 55, 28, col.button):setLabel(S.research_previous)
      :makeButton(0, 0, 55, 28, nil, --[[persistable:mp_research_page_back]] function(window) window:turnPage(-1) end)
  self:addBevelPanel(345, y, 55, 28, col.button):setLabel(S.research_next)
      :makeButton(0, 0, 55, 28, nil, --[[persistable:mp_research_page_more]] function(window) window:turnPage(1) end)

  -- The price: a slider over the prices (the trade window's money slider;
  -- Argus, 2026-11-28), the price beside it.
  y = y + 38
  local step = MultiplayerSession.RESEARCH_PRICE_STEP
  self.prices = {}
  for price = self.min_price, MultiplayerSession.RESEARCH_MAX_PRICE, step do self.prices[#self.prices + 1] = price end
  local n = #self.prices
  -- (The slider's knob a tenth of the bar or so: a page of that many.)
  self.price_page = math.max(1, math.ceil(n / 9))
  local bar = self:addBevelPanel(BAR_X, y + 4, BAR_W, 20, col.caption)
  bar.lowered = true
  self.price_bar = bar:makeScrollbar(col.button,
      --[[persistable:multiplayer_research_price_slider]] function() self:_priceFromBar() end,
      1, n + self.price_page - 1, self.price_page, 1)
  self.price_bar.direction = "x"
  self.price_bar:setRange(1, n + self.price_page - 1, self.price_page, 1)
  self.price_panel = self:addBevelPanel(BAR_X + BAR_W + 10, y, WIDTH - 40 - BAR_W - 10, 28, col.caption)
  self.price_panel.lowered = true

  -- Status line; offer, close.
  y = height - 75
  self.status_panel = self:addBevelPanel(20, y, WIDTH - 40, 22, col.bg)
  self.status_panel.lowered = true
  self.status_panel:setVisible(false) -- (shown with a message)
  y = height - 45
  self:addBevelPanel(20, y, 120, 30, col.button):setLabel(S.research_offer)
      :makeButton(0, 0, 120, 30, nil, self.offer)
  self:addBevelPanel(WIDTH - 140, y, 120, 30, col.button):setLabel(S.trade_close)
      :makeButton(0, 0, 120, 30, nil, self.close)

  self:setPrice(self.min_price)
  self:_showPage()
  if #self.items == 0 then self:setStatus(S.research_none) end
end

--! The next player hospital after `current` (wrapping), other than ours.
function UIMultiplayerResearch:_nextTarget(current)
  local hospitals = self.world.hospitals
  local n = self.world.mp_coop and self.world.mp_coop.players or 1
  local start = current and self.world:getHospitalIndex(current) or 0
  -- (Opened without one: an ally first, then a rival.)
  if not current then
    for i = 1, n do
      local h = hospitals[i]
      if h and self.world:mpMayTrade(self.hospital, h) and not self.world:mpRivals(self.hospital, h) then return h end
    end
  end
  for step = 1, n do
    local h = hospitals[(start + step - 1) % n + 1]
    if h and self.world:mpMayTrade(self.hospital, h) then return h end
  end
end

function UIMultiplayerResearch:setStatus(text)
  if self.status_panel then self.status_panel:setLabel(text or ""):setVisible((text or "") ~= "") end
end

function UIMultiplayerResearch:_pages()
  return math.max(1, math.ceil(#self.items / ROWS))
end

--! Show the items of the current page, selected ones toggled on.
function UIMultiplayerResearch:_showPage()
  local first = (self.page - 1) * ROWS
  for row, button in ipairs(self.rows) do
    local item = self.items[first + row]
    button:setLabel(item and item.name or "")
    button:enable(item ~= nil)
    if (item and self.selected[item.key] or false) ~= (button.toggled or false) then button:toggle() end
  end
  self.page_panel:setLabel(_S.multiplayer_window.research_page:format(self.page, self:_pages()))
end

function UIMultiplayerResearch:turnPage(delta)
  self.page = math.min(self:_pages(), math.max(1, self.page + delta))
  self:_showPage()
end

function UIMultiplayerResearch:toggleRow(row, state)
  local item = self.items[(self.page - 1) * ROWS + row]
  if item then self.selected[item.key] = state or nil end
end

function UIMultiplayerResearch:toggleAll(state)
  for _, item in ipairs(self.items) do self.selected[item.key] = state or nil end
  self:_showPage()
end

--! Set the price, in steps of $500 from $0 (a rival: $1,000) to $20,000,
--! and put the slider's knob there.
function UIMultiplayerResearch:setPrice(price)
  local S = _S.multiplayer_window
  local step = MultiplayerSession.RESEARCH_PRICE_STEP
  price = math.floor((price + step / 2) / step) * step
  self.price = math.max(self.min_price or 0, math.min(MultiplayerSession.RESEARCH_MAX_PRICE, price))
  self.price_panel:setLabel(self.price > 0 and S.research_price:format(self.price) or S.research_free)
  if self.price_bar and self.prices then
    local index = math.floor((self.price - (self.min_price or 0)) / step) + 1
    if self.price_bar.value ~= index then
      self.price_bar:setRange(1, #self.prices + self.price_page - 1, self.price_page, index)
    end
  end
end

--! The slider moved: its place (1 = the least) is the price.
function UIMultiplayerResearch:_priceFromBar()
  local price = self.prices[math.max(1, math.min(#self.prices, self.price_bar.value or 1))]
  if price then self:setPrice(price) end
end

function UIMultiplayerResearch:draw(canvas, x_, y_)
  UIResizable.draw(self, canvas, x_, y_)
  MultiplayerSession.drawTitleTabs(canvas, self, x_, y_, self.target)
  MultiplayerSession.drawTargetFrame(canvas, self, self.who_panel, x_, y_)
end

--! Send the offer: a command, so every peer creates it at the same step.
function UIMultiplayerResearch:offer()
  local S = _S.multiplayer_window
  local session = TheApp.mp_session
  if not session or not self.target then return end
  local keys = {}
  for _, item in ipairs(self.items) do
    if self.selected[item.key] then keys[#keys + 1] = item.key end
  end
  if #keys == 0 then
    self:setStatus(#self.items == 0 and S.research_none or S.research_none_selected)
    return
  end
  session:issue({kind = "offer_research", to = self.world:getHospitalIndex(self.target),
      items = table.concat(keys, ";"), price = self.price})
  self:setStatus(S.research_offered)
  self.selected = {}
  if self.all_button.toggled then self.all_button:toggle() end
  self:_showPage()
end

--! The player before this one (wrapping), as nextPlayer goes the other way.
function UIMultiplayerResearch:previousPlayer()
  local h = MultiplayerSession.stepTarget(self.world, self.target, -1,
      function(other) return self.world:mpMayTrade(self.hospital, other) end)
  if h then return self:nextPlayer(h) end
end

--!param target (Hospital) optional: this player instead of the next one
function UIMultiplayerResearch:nextPlayer(target)
  local ui = self.ui
  target = target or self:_nextTarget(self.target)
  local price, selected = self.price, self.selected
  self:close()
  local window = UIMultiplayerResearch(ui, target)
  ui:addWindow(window)
  -- The price and the items chosen stay (Argus, 2026-11-12: the price was
  -- reset at every player); a rival still pays at least $1,000 (setPrice).
  if window.price_panel then
    window:setPrice(price or 0)
    for _, item in ipairs(window.items or {}) do
      if selected and selected[item.key] then window.selected[item.key] = true end
    end
    window:_showPage()
  end
end

--! Open the window (Multiplayer menu or the research blackboard): co-op only.
function UIMultiplayerResearch.open(ui)
  if not (TheApp.mp_session and ui.app.world and ui.app.world.mp_coop) then return end
  local window = ui:getWindow(UIMultiplayerResearch)
  if window then window:close() end
  ui:addWindow(UIMultiplayerResearch(ui))
end
