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

--! Big buttons beside the game's windows on a touch screen, whose own are a
--! few pixels of the original pictures (Jan, 2026-12-21: "the closure button
--! is tiny"; "the machine menu has no extra X to close it"; hiring: "the
--! 'Hire,' 'X' and the 'Next' button are right next to each other"): a
--! column of finger-sized squares, well apart, beside the window's top right
--! corner (or at the screen's right edge when there is no room beside it):
--! a cross that closes it, and what the window adds (UIHireStaff: the
--! previous and next person, Hire). They go with their window.
local UITouchMenu = cth_require("dialogs.touch_menu")

class "UITouchClose" (Window)

---@class UITouchClose: Window
---@operator call: UITouchClose
local UITouchClose = _G["UITouchClose"] ---@type UITouchClose

--! Whether a chart screen gets the button: a touch screen, the touch
--! controls on, a chart screen of the game's own screen.
UITouchClose.CLASSES = {"UIFullscreen", "UIMachine", "UIStaff", "UIPatient", "UIHireStaff"}

--! A button's width: a square, or three for a button with a sentence on
--! it (a fax's answers).
function UITouchClose:widthOf(a)
  return a.wide and self.size * 3 or self.size
end

function UITouchClose.wanted(ui, window)
  local app = ui.app
  if window.parent ~= ui or app.config.touch_controls == false or window.touch_close then return false end
  local known = false
  for _, name in ipairs(UITouchClose.CLASSES) do
    local cls = rawget(_G, name)
    if cls and class.is(window, cls) then known = true end
  end
  if not known then return false end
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

--! The buttons, top to bottom: the window's own (touchActions: {kind, text,
--! primary, fn}) and the cross.
function UITouchClose:actions()
  local target = self.target
  local list = {}
  if target and target.touchActions then
    for _, a in ipairs(target:touchActions()) do list[#list + 1] = a end
  end
  list[#list + 1] = {kind = "close"}
  return list
end

--! Where the column goes now: squares as big as a finger menu row, a gap
--! of half a square between them, beside the window's top right corner,
--! else at the screen's right edge.
function UITouchClose:place()
  local sw, sh = TheApp.video:getRenderSize()
  local touch = cth_require("touch")
  local size = math.max(48, math.floor(sh / 7 * touch.scale()))
  local pad = math.max(4, math.floor(sh / 60))
  local target = self.target
  self.size, self.gap = size, math.floor(size / 2)
  local count = #self:actions()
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
  local column = count * size + (count - 1) * self.gap
  local widest = size
  for _, a in ipairs(self:actions()) do widest = math.max(widest, a.wide and size * 3 or size) end
  if target and target.width then
    -- (Room for the widest beside the window, else at the screen's edge.)
    local s = TheApp.gfx:getUIScale()
    local tx = target:getRealXY()
    local right = tx + target.width * s * (target._zoom or 1)
    x = right + pad + widest <= sw and right + pad or sw - widest - pad
  end
  self.x = math.floor(x)
  self.y = math.max(0, math.min(math.floor(y + UITouchMenu.topInset(sh)), sh - column - pad))
  self.width, self.height = widest, column
end

--! The button at (x, y) in the column, if any.
function UITouchClose:actionAt(x, y)
  if x < 0 or x >= self.width or y < 0 then return nil end
  local step = self.size + self.gap
  local i = math.floor(y / step) + 1
  if y - (i - 1) * step >= self.size then return nil end
  local list = self:actions()
  if not list[i] or x >= self:widthOf(list[i]) then return nil end
  return i
end

--! A button's place on the screen (for scripted tests): the cross, or the
--! button of `kind`.
function UITouchClose:rect(kind)
  self:place()
  for i, a in ipairs(self:actions()) do
    if a.kind == (kind or "close") then
      return {x = self.x, y = self.y + (i - 1) * (self.size + self.gap), size = self.size}
    end
  end
  return nil
end

function UITouchClose:hitTest(x, y)
  return self:actionAt(x, y) ~= nil
end

function UITouchClose:onMouseDown(button, x, y)
  if button ~= "left" then return false end
  local i = self:actionAt(x, y)
  if not i then return false end
  self.pressed = i
  return true
end

function UITouchClose:onMouseUp(button, x, y)
  local pressed = self.pressed
  if not pressed then return false end
  self.pressed = nil
  local target = self.target
  if button == "left" and self:actionAt(x, y) == pressed and target and not target.closed then
    local a = self:actions()[pressed]
    self.ui:playSound("selectx.wav")
    if a.kind == "close" then target:close() else a.fn(target) end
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
  local size = self.size
  local e = math.max(2, math.floor(size / 20))
  local t = math.max(3, math.floor(size / 10))
  local n = math.floor(size * 0.28)
  for i, a in ipairs(self:actions()) do
    local px, py = x + self.x, y + self.y + (i - 1) * (size + self.gap)
    local bw = self:widthOf(a)
    local face = self.pressed == i and self.light or (a.primary and self.gold or self.face)
    canvas:drawRect(self.dark, px, py, bw, size)
    canvas:drawRect(self.light, px, py, bw - e, size - e)
    canvas:drawRect(face, px + e, py + e, bw - e * 2, size - e * 2)
    local cx, cy = px + math.floor(size / 2), py + math.floor(size / 2)
    if a.kind == "close" then
      -- The cross, in squares (no font or picture needed).
      for k = -n, n, math.max(1, math.floor(t / 2)) do
        canvas:drawRect(self.icon, cx + k - math.floor(t / 2), cy + k - math.floor(t / 2), t, t)
        canvas:drawRect(self.icon, cx + k - math.floor(t / 2), cy - k - math.floor(t / 2), t, t)
      end
    elseif a.kind == "prev" or a.kind == "next" then
      -- An arrow head: left for the one before, right for the next.
      local dir = a.kind == "next" and 1 or -1
      for k = 0, n, math.max(1, math.floor(t / 2)) do
        local ax = cx - dir * math.floor(n / 2) + dir * k
        canvas:drawRect(self.icon, ax - math.floor(t / 2), cy - (n - k) - math.floor(t / 2), t, t)
        canvas:drawRect(self.icon, ax - math.floor(t / 2), cy + (n - k) - math.floor(t / 2), t, t)
      end
    elseif a.text then
      if not self.font then
        local s = TheApp.gfx:getUIScale()
        local mul = math.max(1, math.floor(size * 0.25 / (8 * s) + 0.5))
        self.font = TheApp.gfx:loadFontAndSpriteTable("QData", "Font01V", nil, nil,
            {apply_ui_scale = true, scale_mul = mul, ttf_shadow = true}, false)
      end
      local text = UITouchMenu.tidy(a.text)
      if a.wide then
        -- (A sentence: on as many lines as the button holds.)
        local _, text_h = self.font:sizeOf(text, bw - e * 4)
        self.font:drawWrapped(canvas, text, px + e * 2, py + math.max(e, math.floor((size - (text_h or 0)) / 2)),
            bw - e * 4, "center", 3)
      else
        self.font:draw(canvas, text, px, py, size, size)
      end
    end
  end
end

return UITouchClose
