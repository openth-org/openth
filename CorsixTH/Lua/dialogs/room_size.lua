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
-- Its own require: dialogs/ loads in the folder's order, which on Linux
-- (the server's referee and bots) may come before dialogs/resizable.lua.
local UIResizable = cth_require("dialogs.resizable")

class "UIRoomSize" (UIResizable)

---@class UIRoomSize: UIResizable
---@operator call: UIRoomSize
local UIRoomSize = _G["UIRoomSize"] ---@type UIRoomSize

local col_bg = {red = 154, green = 146, blue = 198}
local col_button = {red = 84, green = 200, blue = 84}
local col_icon = {red = 255, green = 255, blue = 255}

-- Sizes (UI pixels): a mouse needs little; on a touch screen (Jan,
-- 2026-12-19: "Consider 5.5" phone screens and thick fingers") each button is
-- about a centimetre at UI scale 2, with room between them.
local function layout()
  local touch = cth_require("touch").on(TheApp) and
      (TheApp.touch_seen or require("TH").GetCompileOptions().os == "android")
  if touch then
    local k = cth_require("touch").scale()
    return {button = math.floor(64 * k), gap = math.floor(20 * k), margin = math.floor(10 * k)}
  end
  return {button = 30, gap = 6, margin = 8}
end

-- A staircase of squares from one corner to the opposite one.
local --[[persistable: room_size_draw_direction]] function draw_direction(panel, canvas, x, y)
  local s = TheApp.gfx:getUIScale()
  local colour = panel.window.icon_colour
  local size = math.max(4, math.floor(panel.w / 8))
  local steps = 6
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

-- A thick - or + over a button (the menu font's signs are tiny).
local --[[persistable: room_size_draw_sign]] function draw_sign(panel, canvas, x, y)
  local s = TheApp.gfx:getUIScale()
  local colour = panel.window.icon_colour
  local len = math.floor(panel.w * 0.55)
  local thick = math.max(2, math.floor(panel.w / 9))
  local cx = panel.x + math.floor((panel.w - len) / 2)
  local cy = panel.y + math.floor((panel.h - thick) / 2)
  canvas:drawRect(colour, x + cx * s, y + cy * s, len * s, thick * s)
  if panel.sign == "+" then
    local vx = panel.x + math.floor((panel.w - thick) / 2)
    local vy = panel.y + math.floor((panel.h - len) / 2)
    canvas:drawRect(colour, x + vx * s, y + vy * s, thick * s, len * s)
  end
end

--!param editor (UIEditRoom) The room editor whose outline the buttons change.
function UIRoomSize:UIRoomSize(ui, editor)
  local l = layout()
  local button, gap, margin = l.button, l.gap, l.margin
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
    for i, delta in ipairs({-1, 1}) do
      local bx = margin + (button + gap) * i
      local btn = self:addBevelPanel(bx, y, button, button, col_button)
        :makeRepeatButton(0, 0, button, button, nil, self.onSizeButton)
      btn.axis, btn.delta = axis, delta
      local sign = self:addBevelPanel(bx, y, button, button, col_button)
      sign.sign = delta > 0 and "+" or "-"
      sign.custom_draw = draw_sign
    end
  end
  -- Under the room's own window (its right edge), else at the screen's edge.
  if editor.width and editor.x then
    self:setPosition(editor.x + editor.width - width, editor.y + editor.height + 4)
  else
    self:setDefaultPosition(-10, 0.4)
  end
end

--! The window keeps the room editor's own position; it is not dragged.
function UIRoomSize:getSavedWindowPositionName()
  return "room_size"
end

--! Goes with its editor: closed, off the screen (multiplayer cancel) or past
--! the outline (Jan, 2026-12-21: the buttons stayed after a cancel).
function UIRoomSize:onTick()
  local editor = self.editor
  if not editor or editor.closed or editor.phase ~= "walls" or
      not cth_require("touch").isShown(self.ui, editor) then
    if editor and editor.size_window == self then editor.size_window = nil end
    self:close()
    return true
  end
  return UIResizable.onTick(self)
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
