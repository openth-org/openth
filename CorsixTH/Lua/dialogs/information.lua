--[[ Copyright (c) 2009 Edvin "Lego3" Linge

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

local Window = cth_require("window")

--! Dialog that informs the player of for example what the goals for the level are.
local TH = require("TH")

class "UIInformation" (Window)

---@class UIInformation: Window
---@operator call: UIInformation
local UIInformation = _G["UIInformation"] ---@type UIInformation

--! Constructor for the Information Dialog.
--!param text The text to show, held in a table. All elements of the table will be written
-- beneath each other. If instead a table within the table is supplied the texts
-- will be shown in consecutive dialogs.
--!param use_built_in_font Whether the built-in font should be used to make sure that
-- the given message can be read without distortions.
function UIInformation:UIInformation(ui, text, use_built_in_font)
  self:Window()

  local app = ui.app
  self.modal_class = "information"
  self.esc_closes = true
  self.on_top = true
  self.ui = ui
  self.panel_sprites = app.gfx:loadSpriteTable("Data", "PulldV", true)
  self.active_hover = false
  if not use_built_in_font then
    self.black_font = app.gfx:loadFontAndSpriteTable("QData", "Font00V", nil, nil, { apply_ui_scale = true })
  else
    self.black_font = app.gfx:loadBuiltinFont()
    self.black_background = true
  end

  if type(text[1]) == "table" then
    self.text = text[1]
    table.remove(text, 1)
    self.additional_text = text
  else
    self.text = text
  end

  -- Window size parameters
  self.text_width = 300
  self.spacing = {
    l = 15,
    r = 15,
    t = 15,
    b = 18 + 15, -- Size of close button + padding
  }

  self:onChangeLanguage()

  -- Enter closes the window
  self:registerKeyHandlers()
end

function UIInformation:registerKeyHandlers()
  self:addKeyHandler("global_confirm", self.close)
  self:addKeyHandler("global_confirm_alt", self.close)
end

--! Touch screens: how high the text may be (window units) so that the box,
--! drawn bigger (Touch.zoomFor), fits above the bottom bar and the adviser's
--! balloon; nil elsewhere (Jan, 2026-12-21: the box went over the adviser's
--! text, and a long briefing such as SPECIALISTS' must fit too).
function UIInformation:_touchTextLimit()
  local app = TheApp
  if not app or not app.touch_seen or not app.ui then return nil end
  local Touch = cth_require("touch")
  local z = Touch.ZOOM and Touch.ZOOM.UIInformation or 1
  local _, H = app.video:getRenderSize()
  local s = app.gfx:getUIScale()
  local free = (H - Touch.zoomReserve(self)) * 0.94 / (s * z)
  return math.max(40, math.floor(free - self.spacing.t - self.spacing.b))
end

--! The text split into pages that are each at most `limit` high (window
--! units): whole paragraphs where they fit, else words up to the line that
--! would not fit.
function UIInformation:_paginate(limit)
  local s = TheApp.gfx:getUIScale()
  local font, width = self.black_font, self.text_width * s
  local function height(texts)
    local total = 0
    for _, t in ipairs(texts) do
      local _, h = font:sizeOf(t, width)
      total = total + math.ceil(h / s)
    end
    return total
  end
  local pages, page = {}, {}
  local function flush()
    if #page > 0 then pages[#pages + 1] = page end
    page = {}
  end
  for _, text in ipairs(self.text) do
    local try = {(table.unpack or unpack)(page)}
    try[#try + 1] = text
    if height(try) <= limit then
      page = try
    else
      -- The paragraph word by word: a new page where the next word would not fit.
      local line = ""
      -- (A game text is a string proxy: its plain text, not tostring's.)
      local plain = type(text) == "userdata" and (TH.stringProxy._unwrap(text)) or tostring(text)
      for word in plain:gmatch("%S+") do
        local longer = line == "" and word or (line .. " " .. word)
        local test = {(table.unpack or unpack)(page)}
        test[#test + 1] = longer
        if height(test) > limit and line ~= "" then
          page[#page + 1] = line
          flush()
          line = word
        else
          line = longer
        end
      end
      if line ~= "" then page[#page + 1] = line end
    end
  end
  flush()
  return pages, function(p) return height(p) end
end

function UIInformation:onChangeLanguage()
  local total_req_height = 0
  local s = TheApp.gfx:getUIScale()
  for _, text in ipairs(self.text) do
    local _, req_height = self.black_font:sizeOf(text, self.text_width * s)
    total_req_height = total_req_height + math.ceil(req_height / s)
  end
  -- Touch screens: bigger buttons, further apart (Jan, 2026-12-21: "thick
  -- fingers will press either of them"); 18 units and the old places with a
  -- mouse.
  local touch = TheApp.touch_seen and true or false
  self.button = touch and 30 or 18
  self.button_gap = touch and 16 or 4
  self.spacing.b = self.button + 15
  -- Touch screens: a long text in pages, with arrows (_touchTextLimit).
  self.pages, self.page = nil, nil
  local limit = self:_touchTextLimit()
  if limit and total_req_height > limit then
    local pages, height = self:_paginate(limit)
    if #pages > 1 then
      self.pages, self.page = pages, 1
      total_req_height = 0
      for _, p in ipairs(pages) do total_req_height = math.max(total_req_height, height(p)) end
    end
  end

  self.width = self.spacing.l + self.text_width + self.spacing.r
  self.height = self.spacing.t + total_req_height + self.spacing.b
  self:setDefaultPosition(0.5, 0.5)

  self:removeAllPanels()

  for x = 4, self.width - 4, 4 do
    self:addPanel(12, x, 0, 0, 0, 1)  -- Dialog top and bottom borders
    self:addPanel(16, x, self.height - 4, 0, 0, 1)
  end
  for y = 4, self.height - 4, 4 do
    self:addPanel(18, 0, y, 0, 0, 1)  -- Dialog left and right borders
    self:addPanel(14, self.width - 4, y, 0, 0, 1)
  end
  self:addPanel(11, 0, 0, 0, 0, 1)  -- Border top left corner
  self:addPanel(17, 0, self.height - 4, 0, 0, 1)  -- Border bottom left corner
  self:addPanel(13, self.width - 4, 0, 0, 0, 1)  -- Border top right corner
  self:addPanel(15, self.width - 4, self.height - 4, 0, 0, 1)  -- Border bottom right corner

  -- Close button (its picture is 18 units; drawn bigger for a finger)
  local b, gap = self.button, self.button_gap
  local bx, by = self.width - 10 - b, self.height - 10 - b
  self.close_rect = {x = bx, y = by, w = b}
  self:addPanel(19, bx, by, b, b, 1):makeButton(0, 0, b, b, 20, self.close):setTooltip(_S.tooltip.information.close)
  .panel_for_sprite.custom_draw = --[[persistable:information_close_button]] function(panel, canvas, x, y)
      local ds = TheApp.gfx:getUIScale()
      x = x + panel.x * ds
      y = y + panel.y * ds
      if (panel.w or 18) > 18 then
        -- A finger's close button: a teal square as big as the button with a
        -- white cross, like the page arrows (the picture scales only by
        -- whole numbers).
        local w = panel.w * ds
        canvas:drawRect(canvas:mapRGB(0, 120, 112), x, y, w, w)
        local white = canvas:mapRGB(255, 255, 255)
        local t = math.max(2, math.floor(w / 10))
        local n = math.floor(w * 0.3)
        local cx, cy = x + math.floor(w / 2), y + math.floor(w / 2)
        for i = -n, n, math.max(1, math.floor(t / 2)) do
          canvas:drawRect(white, cx + i - math.floor(t / 2), cy + i - math.floor(t / 2), t, t)
          canvas:drawRect(white, cx + i - math.floor(t / 2), cy - i - math.floor(t / 2), t, t)
        end
        return
      end
      panel.window.panel_sprites:draw(canvas, panel.sprite_index, x, y, { scaleFactor = ds })
      if self.active_hover then
        self.panel_sprites:draw(canvas, 20, x, y, { scaleFactor = ds })
      end
    end
  if self.pages then
    -- Page arrows left of the close button, a gap between each: back and on,
    -- greyed at the ends.
    local function arrow(px, on_click, sign)
      self:addColourPanel(px, by, b, b, 0, 120, 112, 1)
        :makeButton(0, 0, b, b, nil, on_click)
      local face = self:addColourPanel(px, by, b, b, 0, 120, 112, 1)
      face.custom_draw = --[[persistable:information_page_arrow]] function(panel, canvas, x, y)
        local ds = TheApp.gfx:getUIScale()
        local w = panel.window
        local off = (sign < 0 and w.page <= 1) or (sign > 0 and w.page >= #w.pages)
        local col = canvas:mapRGB(off and 150 or 0, off and 170 or 120, off and 166 or 112)
        canvas:drawRect(col, x + panel.x * ds, y + panel.y * ds, panel.w * ds, panel.h * ds)
        local white = canvas:mapRGB(255, 255, 255)
        local u = ds * panel.w / 18 -- (drawn for 18 units, then as big as the button)
        local cx, cy = x + panel.x * ds + panel.w * ds / 2, y + panel.y * ds + panel.h * ds / 2
        for i = 0, 4 do -- a triangle pointing the way
          local h = (5 - i) * 2 * u
          canvas:drawRect(white, cx + sign * (i - 2) * 2 * u - u, cy - h / 2, 2 * u, h)
        end
      end
    end
    arrow(bx - 2 * (b + gap), self.pageBack, -1)
    arrow(bx - (b + gap), self.pageOn, 1)
  end
end

function UIInformation:pageBack() self:turnPage(-1) end
function UIInformation:pageOn() self:turnPage(1) end

--! Shows the next (step 1) or the previous (-1) page of a long text.
function UIInformation:turnPage(step)
  if not self.pages then return end
  local page = math.max(1, math.min(#self.pages, self.page + step))
  if page ~= self.page then
    self.page = page
    self.ui:playSound("selectx.wav")
  end
end

function UIInformation:draw(canvas, x, y)
  local s = TheApp.gfx:getUIScale()
  local dx, dy = x + self.x * s, y + self.y * s
  local background = self.black_background and canvas:mapRGB(0, 0, 0) or canvas:mapRGB(255, 255, 255)
  canvas:drawRect(background, dx + 4 * s, dy + 4 * s, self.width * s - 8 * s, self.height * s - 8 * s)
  local last_y = dy + self.spacing.t * s
  for _, text in ipairs(self.pages and self.pages[self.page] or self.text) do
    last_y = self.black_font:drawWrapped(canvas, text, dx + self.spacing.l, last_y, self.text_width * s)
  end
  if self.pages then
    -- Which page of how many, at the bottom left.
    local b = self.button or 18
    self.black_font:draw(canvas, ("%d/%d"):format(self.page, #self.pages), dx + self.spacing.l * s,
        dy + (self.height - 10 - b / 2 - 4) * s)
  end

  Window.draw(self, canvas, x, y)
end

function UIInformation:onMouseMove(x, y, dx, dy)
  local s = TheApp.gfx:getUIScale()
  local r = self.close_rect or {x = self.width - 28, y = self.height - 28, w = 18}
  self.active_hover = self:hoverTest(
      self.active_hover,
      x, y,
      (r.x - 1) * s, (r.x + r.w) * s,
      (r.y - 1) * s, (r.y + r.w) * s)
  return Window:onMouseMove(x, y, dx, dy)
end

function UIInformation:hitTest(x, y)
  local s = TheApp.gfx:getUIScale()
  if x >= 0 and y >= 0 and x < self.width * s and y < self.height * s then
    return true
  else
    return Window.hitTest(self, x, y)
  end
end

function UIInformation:close()
  local more = self.additional_text and #self.additional_text > 0
  -- (Multiplayer: the first X of the level's briefing says "ready", and it
  -- can be read on while the others read theirs.)
  if self.mp_briefing and not more and MultiplayerSession.keepReading(self.ui, "brief") then return end
  self.ui:tutorialStep(3, 16, "next")
  Window.close(self)
  if more then
    local window = UIInformation(self.ui, self.additional_text)
    window.mp_briefing = self.mp_briefing
    self.ui:addWindow(window)
  end
end

function UIInformation:afterLoad(old, new)
  -- box resized to be more like the original
  self.spacing = {
    l = 15,
    r = 15,
    t = 15,
    b = 18 + 15,
  }
  self:onChangeLanguage()
  Window.afterLoad(self, old, new)
  self:registerKeyHandlers()
end

return UIInformation
