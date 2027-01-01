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

--! Rotate button: on a touch screen, while objects are placed
--! (dialogs/place_objects.lua, also a room's furniture), a button that turns
--! the object, as the right mouse button or the rotate key does (Jan,
--! 2026-12-20: "it's not clear to me how to rotate objects ... there should
--! be some button for that too"). It sits under the touch bar's buttons, as
--! big as they are and a little apart (Jan: "below the menu item, so that it
--! looks more cohesive"). Shown while an object is placed, closed with its
--! window.
-- Its own require: dialogs/ loads in the folder's order, which on Linux
-- (the server's referee and bots) may come before dialogs/resizable.lua.
local UIResizable = cth_require("dialogs.resizable")

class "UITouchRotate" (UIResizable)

---@class UITouchRotate: UIResizable
---@operator call: UITouchRotate
local UITouchRotate = _G["UITouchRotate"] ---@type UITouchRotate

-- (Colours and sizes as the touch bar's, dialogs/touch_bar.lua.)
local Touch = cth_require("touch")
local col_button = Touch.colours.button
local col_icon = Touch.colours.icon

-- A ring of squares open at the top right, with an arrow head at its end:
-- "turn".
local --[[persistable: touch_rotate_draw_icon]] function draw_icon(panel, canvas, x, y)
  local s = TheApp.gfx:getUIScale()
  local c = panel.window.icon_colour
  local w = panel.w
  local cx, cy = (panel.x + w / 2) * s, (panel.y + w / 2) * s
  local r = w * 0.3 * s
  local t = math.max(2, math.floor(w / 12)) * s
  for i = 0, 26 do
    local a = math.rad(-60 + i * 10)
    canvas:drawRect(c, math.floor(x + cx + r * math.cos(a) - t / 2),
        math.floor(y + cy + r * math.sin(a) - t / 2), t, t)
  end
  -- The arrow head at the ring's end (-60 degrees: up and to the right).
  local ex, ey = cx + r * math.cos(math.rad(-60)), cy + r * math.sin(math.rad(-60))
  for i = 0, 3 do
    local len = (4 - i) * t
    canvas:drawRect(c, math.floor(x + ex - len / 2 - i * t / 2), math.floor(y + ey - t / 2 + i * t),
        math.floor(len), t)
  end
end

function UITouchRotate:UITouchRotate(ui, place_window)
  local sizes = Touch.buttonSizes()
  local button, margin, f = sizes.button, sizes.margin, sizes.frame
  local size = margin * 2 + button
  -- Under the touch bar it joins it: one frame round Menu, Chat and this,
  -- the same gap between them (Jan, 2026-12-21: "It would be best if it was
  -- linked to it ... with the grey border that those two buttons are
  -- connected with").
  self.joined = ui:getWindow(_G["UITouchBar"]) and true or nil
  local top = self.joined and (sizes.gap - margin + f) or margin
  local height = top + button + margin
  self:UIResizable(ui, size, height, Touch.colours.frame, true)
  self.ui = ui
  self.resizable = false
  self.apart = sizes.apart
  if self.joined then
    -- (No frame line at the top: the bar's bottom line is covered too.)
    self:overrideMinSize(1, 1)
    self:setSize(size, height)
    self:setColour(Touch.colours.frame)
    self:addBevelPanel(f, 0, size - 2 * f, height - f, Touch.colours.back)
  else
    Touch.frameWindow(self, size, height, sizes)
  end
  self.place_window = place_window
  self.icon_colour = TheApp.video:mapRGB(col_icon.red, col_icon.green, col_icon.blue)
  self:addBevelPanel(margin, top, button, button, col_button)
    :makeButton(0, 0, button, button, nil, self.onRotate)
  local face = self:addBevelPanel(margin, top, button, button, col_button)
  face.custom_draw = draw_icon
  -- Above its objects window or room editor, which is opened after it and
  -- would take its taps (Touch.onTouchWindow).
  self.on_top = true
  self:follow()
end

function UITouchRotate:getSavedWindowPositionName()
  return "touch_rotate"
end

function UITouchRotate:onRotate()
  local pw = self.place_window
  if pw and pw.place_objects then pw:tryNextOrientation() end
end

--! Under the touch bar (else left of the objects window); shown only while
--! an object is being placed.
function UITouchRotate:follow()
  local pw = self.place_window
  local bar = self.ui:getWindow(_G["UITouchBar"])
  local x, y
  if bar and self.joined then
    -- (Over the bar's bottom frame line: one frame round all three.)
    x, y = bar.x, bar.y + bar.height - Touch.buttonSizes().frame
  elseif bar then
    x, y = bar.x, bar.y + bar.height + (self.apart or 20)
  else
    x, y = math.max(0, pw.x - self.width - 4), pw.y
  end
  if x ~= self.x or y ~= self.y then self:setPosition(x, y) end
  self.visible = (pw.place_objects and #(pw.objects or {}) > 0
      and pw.world and pw.world.user_actions_allowed
      and Touch.isShown(self.ui, pw)) and true or false
end

function UITouchRotate:onTick()
  self:follow()
  return UIResizable.onTick(self)
end

function UITouchRotate:hitTest(x, y)
  return self.visible and UIResizable.hitTest(self, x, y)
end

--! Opens the button for an objects window, on a touch screen.
function UITouchRotate.open(place_window)
  if not TheApp.touch_seen then return end
  place_window.touch_rotate = UITouchRotate(place_window.ui, place_window)
  place_window.ui:addWindow(place_window.touch_rotate)
end

--! Closes it with its window.
function UITouchRotate.closeFor(place_window)
  local button_window = place_window.touch_rotate
  place_window.touch_rotate = nil
  if button_window then button_window:close() end
end

return UITouchRotate
