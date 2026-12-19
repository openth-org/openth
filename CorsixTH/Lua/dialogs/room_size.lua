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

--! Room size buttons: while a new room's outline is drawn, two rows of - and +
--! at the right edge of the screen make it one tile shorter or longer along
--! each wall direction, so a room can be built without dragging (touch
--! screens). The row's picture shows the direction on screen: the x walls run
--! down to the right, the y walls down to the left.
class "UIRoomSize" (UIResizable)

---@type UIRoomSize
local UIRoomSize = _G["UIRoomSize"]

local col_bg = {red = 154, green = 146, blue = 198}
local col_button = {red = 84, green = 200, blue = 84}
local col_icon = {red = 255, green = 255, blue = 255}

local button = 30
local gap = 6
local margin = 8

-- A staircase of small squares from one corner to the opposite one.
local --[[persistable: room_size_draw_direction]] function draw_direction(panel, canvas, x, y)
  local s = TheApp.gfx:getUIScale()
  local colour = panel.window.icon_colour
  local steps = 6
  local size = 4
  local x0 = x + (panel.x + 3) * s
  local y0 = y + (panel.y + 3) * s
  local span = (panel.w - 6 - size)
  for i = 0, steps - 1 do
    local f = i / (steps - 1)
    local dx = math.floor(span * f + 0.5)
    if panel.direction == "y" then dx = span - dx end
    local dy = math.floor(span * f + 0.5)
    canvas:drawRect(colour, x0 + dx * s, y0 + dy * s, size * s, size * s)
  end
end

--!param editor (UIEditRoom) The room editor whose outline the buttons change.
function UIRoomSize:UIRoomSize(ui, editor)
  local width = margin * 2 + button * 3 + gap * 2
  local height = margin * 2 + button * 2 + gap
  self:UIResizable(ui, width, height, col_bg)
  self.ui = ui
  self.editor = editor
  self.resizable = false
  self.icon_colour = TheApp.video:mapRGB(col_icon.red, col_icon.green, col_icon.blue)
  for row, axis in ipairs({"x", "y"}) do
    local y = margin + (row - 1) * (button + gap)
    local icon = self:addBevelPanel(margin, y, button, button, col_bg)
    icon.lowered = true
    icon.direction = axis
    icon.custom_draw = draw_direction
    local shrink = self:addBevelPanel(margin + button + gap, y, button, button, col_button)
      :setLabel("-"):makeRepeatButton(0, 0, button, button, nil, self.onSizeButton)
    shrink.axis, shrink.delta = axis, -1
    local grow = self:addBevelPanel(margin + (button + gap) * 2, y, button, button, col_button)
      :setLabel("+"):makeRepeatButton(0, 0, button, button, nil, self.onSizeButton)
    grow.axis, grow.delta = axis, 1
  end
  self:setDefaultPosition(-10, 0.4)
end

--! The window keeps the room editor's own position; it is not dragged.
function UIRoomSize:getSavedWindowPositionName()
  return "room_size"
end

function UIRoomSize:onSizeButton(_, btn)
  self:resize(btn.axis, btn.delta)
end

--!param axis (string) "x" or "y".
--!param delta (int) +1 longer, -1 shorter (never below the room's minimum).
function UIRoomSize:resize(axis, delta)
  local editor = self.editor
  if not editor or editor.closed or editor.phase ~= "walls" then return end
  editor:resizeBlueprint(axis, delta)
end

return UIRoomSize
