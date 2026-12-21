--[[ Copyright (c) 2026 Jan Bakalar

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

--[[ The tips on a touch screen (Jan, 2026-12-21: "The tips would ideally have
a button at the bottom right corner (like an icon) and if clicked on, it would
display an overlay window over whatever is behind it (in full screen) and then
it should have a clear and easy-to-click-on close button"). The tips window
(dialogs/resizables/tip_of_the_day.lua) stays, hidden; this shows it: a
finger-sized "?" in the screen's bottom right corner, which opens the tip
over the whole screen in the finger menus' look, with Previous, Next and
Close as big boxes. Close goes back to the "?"; the tips the player asked
for (the main menu's row) open at once. ]]
local UITouchMenu = cth_require("dialogs.touch_menu")

class "UITouchTip" (Window)

---@class UITouchTip: Window
---@operator call: UITouchTip
local UITouchTip = _G["UITouchTip"] ---@type UITouchTip

--! Whether the tips window `window` (just added) is shown this way: a touch
--! screen with the touch controls on.
function UITouchTip.wanted(ui, window)
  local tips = rawget(_G, "UITipOfTheDay")
  if not tips or not class.is(window, tips) or window.parent ~= ui or window.touch_tip then return false end
  local start = rawget(_G, "UITouchStartMenu")
  return start and start.wanted(ui.app) or false
end

function UITouchTip.wrap(ui, window)
  if UITouchTip.wanted(ui, window) then
    ui:addWindow(UITouchTip(ui, window))
  end
end

function UITouchTip:UITouchTip(ui, tips)
  self:Window()
  self.ui = ui
  self.tips = tips
  tips.touch_tip = self
  tips.visible = false
  self.apply_ui_scale = false -- (all in screen pixels)
  self.on_top = true
  self.draggable = false
  self.x, self.y = 0, 0
  -- (The multiplayer tips wait behind the "?"; the tips asked for show.)
  self.open = tips.kind ~= "multiplayer"
  self.esc_closes = self.open
  local app = ui.app
  self.solid, self.glass = {}, {}
  for name, c in pairs(UITouchMenu.COLOURS) do
    self.solid[name] = app.video:mapRGB(c[1], c[2], c[3])
    self.glass[name] = UITouchMenu.glass(c[1], c[2], c[3], (name == "icon" or name == "ticked") and 255 or 245)
  end
  self.fonts = {}
  self:layout()
end

function UITouchTip:fontOf(mul)
  local font = self.fonts[mul]
  if not font then
    font = TheApp.gfx:loadFontAndSpriteTable("QData", "Font01V", nil, nil,
        {apply_ui_scale = true, scale_mul = mul, ttf_shadow = true}, false)
    self.fonts[mul] = font
  end
  return font
end

--! Sizes as the finger menus': rows a seventh of the screen high.
function UITouchTip:layout()
  local w, h = TheApp.video:getRenderSize()
  self.screen_w, self.screen_h = w, h
  self.top = UITouchMenu.topInset(h)
  self.pad = math.max(4, math.floor((h - self.top) / 60))
  local k = cth_require("touch").scale()
  self.row_h = math.max(40, math.floor((h - self.top - self.pad) / 7 * k))
  local s = TheApp.gfx:getUIScale()
  self.font_mul = math.max(1, math.floor(self.row_h * 0.3 / (8 * s) + 0.5))
  self.icon = math.max(40, self.row_h - self.pad * 2)
  self:place()
end

--! The window's size: the whole screen while open, else the "?" square.
function UITouchTip:place()
  if self.open then
    self.x, self.y, self.width, self.height = 0, 0, self.screen_w, self.screen_h
  else
    self.width, self.height = self.icon, self.icon
    self.x = self.screen_w - self.icon - self.pad
    self.y = self.screen_h - self.icon - self.pad
  end
end

function UITouchTip:onChangeResolution()
  self:layout()
end

--! The overlay's boxes: Previous, Next and Close along the bottom.
function UITouchTip:tipButtons()
  local pad, h = self.pad, self.row_h - self.pad
  local y = self.screen_h - self.row_h
  local w = math.floor((self.screen_w - pad * 4) / 3)
  return {
    {kind = "prev", text = _S.totd_window.previous, x = pad, y = y, w = w, h = h},
    {kind = "next", text = _S.totd_window.next, x = pad * 2 + w, y = y, w = w, h = h},
    {kind = "close", text = _S.lua_console.close, x = pad * 3 + w * 2, y = y, w = w, h = h},
  }
end

function UITouchTip:hitTest(x, y)
  return x >= 0 and y >= 0 and x < self.width and y < self.height
end

function UITouchTip:hitAt(x, y)
  if not self.open then return self:hitTest(x, y) and {kind = "icon"} or nil end
  for _, b in ipairs(self:tipButtons()) do
    if b.x <= x and x < b.x + b.w and b.y <= y and y < b.y + b.h then return b end
  end
  return {kind = "body"}
end

function UITouchTip:onMouseDown(button, x, y)
  if not self:hitTest(x, y) then return false end
  self.pressed = button == "left" and self:hitAt(x, y) or nil
  return true
end

function UITouchTip:onMouseMove(x, y, dx, dy)
  return self.open and true or false
end

function UITouchTip:onMouseUp(button, x, y)
  local pressed = self.pressed
  self.pressed = nil
  if not pressed then return self.open and true or false end
  local hit = self:hitAt(x, y)
  if not hit or hit.kind ~= pressed.kind then return true end
  local tips = self.tips
  if hit.kind == "icon" then
    self:setOpen(true)
  elseif hit.kind == "prev" then
    tips:buttonPrev()
  elseif hit.kind == "next" then
    tips:buttonNext()
  elseif hit.kind == "close" then
    self:setOpen(false)
  else
    return true
  end
  self.ui:playSound("selectx.wav")
  return true
end

function UITouchTip:setOpen(open)
  self.open = open or nil
  -- (Only the open tip takes Esc and the phone's Back key.)
  self.esc_closes = self.open and true or false
  self:place()
end

--! Esc and the phone's Back key: the overlay closes to the "?" (the "?"
--! itself stays while its tips are there).
function UITouchTip:close()
  if self.open and not self.really_closing then
    self:setOpen(false)
    return
  end
  if not self.really_closing and self.tips and not self.tips.closed then return end
  if self.tips and self.tips.touch_tip == self then self.tips.touch_tip = nil end
  return Window.close(self)
end

--! The tips closed (UI:removeWindow): the "?" goes too.
function UITouchTip:tipsGone()
  if self.closed then return end
  self.really_closing = true
  self:close()
end

function UITouchTip:onTick()
  if not self.tips or self.tips.closed then
    self:tipsGone()
    return
  end
  -- (Over every other window, finger menus included.)
  local windows = self.ui.windows
  if windows and windows[1] ~= self then self.ui:sendToTop(self) end
  return Window.onTick(self)
end

local function box(self, canvas, x, y, w, h, face)
  local c = self.colours
  local e = math.max(2, math.floor(self.pad / 2))
  canvas:drawRect(c.row_light, x, y, w - e, e)
  canvas:drawRect(c.row_light, x, y + e, e, h - e * 2)
  canvas:drawRect(c.row_dark, x + w - e, y, e, h)
  canvas:drawRect(c.row_dark, x, y + h - e, w - e, e)
  canvas:drawRect(face, x + e, y + e, w - e * 2, h - e * 2)
end

function UITouchTip:draw(canvas, x, y)
  -- (Open: solid, nothing behind shows through the text.)
  self.colours = self.open and self.solid or self.glass
  local c = self.colours
  local pad = self.pad
  local font = self:fontOf(self.font_mul)
  if not self.open then
    box(self, canvas, x + self.x, y + self.y, self.width, self.height,
        self.pressed and c.pressed or c.row)
    font:draw(canvas, "?", x + self.x, y + self.y, self.width, self.height)
    return
  end
  canvas:drawRect(c.back, x, y, self.width, self.height)
  -- The header: the tips' title.
  local tips = self.tips
  local title = tips.kind == "multiplayer" and _S.multiplayer_tips.title or _S.main_menu.tips
  font:draw(canvas, UITouchMenu.tidy(title), x + pad * 3, y + self.top + pad, 0, self.row_h - pad * 2)
  -- The tip, as big as fits between the header and the buttons.
  local text = tips.kind == "multiplayer" and _S.multiplayer_tips.tips[tips.tip_num] or _S.totd_window.tips[tips.tip_num]
  -- (The string itself, not its "<LocalisedString>" wrapper.)
  if type(text) == "userdata" then text = (require("TH").stringProxy._unwrap(text)) end
  text = tostring(text or "")
  local top = self.top + self.row_h
  local room_h = self.screen_h - self.row_h - top - pad * 2
  local room_w = self.screen_w - pad * 8
  local mul = self.font_mul
  local tip_font = self:fontOf(mul)
  while mul > 1 do
    local _, h = tip_font:sizeOf(text, room_w)
    if (h or 0) <= room_h then break end
    mul = mul - 1
    tip_font = self:fontOf(mul)
  end
  local _, text_h = tip_font:sizeOf(text, room_w)
  tip_font:drawWrapped(canvas, text, x + pad * 4, y + top + math.max(0, math.floor((room_h - (text_h or 0)) / 2)),
      room_w, "center")
  for _, b in ipairs(self:tipButtons()) do
    local face = (self.pressed and self.pressed.kind == b.kind) and c.pressed or c.row
    box(self, canvas, x + b.x, y + b.y, b.w, b.h, face)
    font:draw(canvas, UITouchMenu.tidy(b.text), x + b.x, y + b.y, b.w, b.h)
  end
end

return UITouchTip
