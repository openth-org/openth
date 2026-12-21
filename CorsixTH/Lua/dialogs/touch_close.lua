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

--! A big close button for the game's chart screens (the bank, graphs, staff,
--! policy, research, town map...: dialogs/fullscreen.lua) on a touch screen.
--! Their own close buttons are a few pixels of the original pictures (Jan,
--! 2026-12-21: "the closure button is tiny"). A finger-sized square with a
--! cross beside the screen's top right corner (or in the screen's corner
--! when there is no room beside it); it goes with its screen.
local UITouchMenu = cth_require("dialogs.touch_menu")

class "UITouchClose" (Window)

---@class UITouchClose: Window
---@operator call: UITouchClose
local UITouchClose = _G["UITouchClose"] ---@type UITouchClose

--! Whether a chart screen gets the button: a touch screen, the touch
--! controls on, a chart screen of the game's own screen.
function UITouchClose.wanted(ui, window)
  local app = ui.app
  local fullscreen = rawget(_G, "UIFullscreen")
  if not fullscreen or not class.is(window, fullscreen) or window.parent ~= ui then return false end
  if app.config.touch_controls == false or window.touch_close then return false end
  if app.touch_seen then return true end
  local ok, TH = pcall(require, "TH")
  return ok and type(TH) == "table" and TH.GetCompileOptions and TH.GetCompileOptions().os == "android" or false
end

--! Gives `window` (just added) its button, when wanted (UI:addWindow).
function UITouchClose.wrap(ui, window)
  if UITouchClose.wanted(ui, window) then
    ui:addWindow(UITouchClose(ui, window))
  end
end

function UITouchClose:UITouchClose(ui, target)
  self:Window()
  self.ui = ui
  self.target = target
  target.touch_close = self
  self.apply_ui_scale = false -- (all in screen pixels)
  self.on_top = true
  self.draggable = false
  self.x, self.y, self.width, self.height = 0, 0, 1, 1
  local c = UITouchMenu.COLOURS
  self.face = TheApp.video:mapRGB(c.row[1], c.row[2], c.row[3])
  self.light = TheApp.video:mapRGB(c.row_light[1], c.row_light[2], c.row_light[3])
  self.dark = TheApp.video:mapRGB(c.row_dark[1], c.row_dark[2], c.row_dark[3])
  self.gold = TheApp.video:mapRGB(c.pressed[1], c.pressed[2], c.pressed[3])
  self.icon = TheApp.video:mapRGB(c.icon[1], c.icon[2], c.icon[3])
  self:place()
end

--! Where the button goes now: as big as a finger menu row, beside the
--! screen's top right corner, else in the screen's corner.
function UITouchClose:place()
  local sw, sh = TheApp.video:getRenderSize()
  local touch = cth_require("touch")
  local size = math.max(48, math.floor(sh / 7 * touch.scale()))
  local pad = math.max(4, math.floor(sh / 60))
  local target = self.target
  local x, y = sw - size - pad, pad
  if target and target.width then
    local s = TheApp.gfx:getUIScale()
    local z = target._zoom or 1
    local tx, ty = target:getRealXY()
    local right = tx + target.width * s * z
    if right + pad + size <= sw then
      x, y = right + pad, math.max(pad, ty)
    end
  end
  self.x, self.y = math.floor(x), math.floor(y + UITouchMenu.topInset(sh))
  self.width, self.height = size, size
end

--! The button's place on the screen (for scripted tests).
function UITouchClose:rect()
  self:place()
  return {x = self.x, y = self.y, size = self.width}
end

function UITouchClose:hitTest(x, y)
  return x >= 0 and y >= 0 and x < self.width and y < self.height
end

function UITouchClose:onMouseDown(button, x, y)
  if button ~= "left" or not self:hitTest(x, y) then return false end
  self.pressed = true
  return true
end

function UITouchClose:onMouseUp(button, x, y)
  if not self.pressed then return false end
  self.pressed = nil
  if button == "left" and self:hitTest(x, y) and self.target and not self.target.closed then
    self.ui:playSound("selectx.wav")
    self.target:close()
  end
  return true
end

function UITouchClose:onTick()
  if not self.target or self.target.closed then
    self:close()
    return
  end
  return Window.onTick(self)
end

function UITouchClose:close()
  if self.target and self.target.touch_close == self then self.target.touch_close = nil end
  return Window.close(self)
end

function UITouchClose:draw(canvas, x, y)
  self:place()
  local px, py, size = x + self.x, y + self.y, self.width
  local e = math.max(2, math.floor(size / 20))
  canvas:drawRect(self.dark, px, py, size, size)
  canvas:drawRect(self.light, px, py, size - e, size - e)
  canvas:drawRect(self.pressed and self.gold or self.face, px + e, py + e, size - e * 2, size - e * 2)
  -- The cross, in squares (no font or picture needed).
  local t = math.max(3, math.floor(size / 10))
  local cx, cy = px + math.floor(size / 2), py + math.floor(size / 2)
  local n = math.floor(size * 0.28)
  for i = -n, n, math.max(1, math.floor(t / 2)) do
    canvas:drawRect(self.icon, cx + i - math.floor(t / 2), cy + i - math.floor(t / 2), t, t)
    canvas:drawRect(self.icon, cx + i - math.floor(t / 2), cy - i - math.floor(t / 2), t, t)
  end
end

return UITouchClose
