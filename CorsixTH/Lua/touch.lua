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

--[[ Touch screens (the Android build; any touch screen SDL reports). SDL turns
the first finger into mouse events marked as touch (sdl_core.cpp); this turns
them into what a mouse player does:
  * a tap is a left click where the finger was;
  * a long press (half a second, still) is a right click there;
  * a finger dragged over the map scrolls it, as the middle mouse button does
    (with its momentum);
  * over a window (buttons, scroll bars, a window's title), while something is
    dragged, or starting inside a room's outline, the finger is the mouse.
Pinching zooms (SDL's pinch events, GameUI:onPinch*). Mouse events that are
not from a finger go straight through. --]]

local Touch = {}

--! The size of the touch controls (config touch_size, percent; the finger
--! menu's BUTTON SIZE): the touch bar, the rotate and room size buttons, the
--! finger menu's rows. Jan, 2026-12-20: "an option to increase/decrease the
--! size ... based on their screen size".
Touch.SIZES = {75, 100, 130, 160}
function Touch.scale()
  local size = tonumber(TheApp and TheApp.config.touch_size) or 100
  return math.max(0.5, math.min(2.5, size / 100))
end

--! The touch bar's and the rotate button's sizes, in UI units, so that both
--! look alike: button, gap between buttons, margin round them, frame line,
--! and the space between the two windows (Jan, 2026-12-20: "the same border
--! thickness and a bit more apart ... so that a thick finger presses what is
--! intended").
function Touch.buttonSizes()
  local k = Touch.scale()
  return {
    button = math.floor(48 * k),
    gap = math.floor(16 * k),
    margin = math.floor(7 * k),
    frame = math.max(1, math.floor(2 * k)),
    apart = math.floor(20 * k),
  }
end

-- (Colours of the touch bar and the rotate button.)
Touch.colours = {
  frame = {red = 52, green = 46, blue = 88},
  back = {red = 154, green = 146, blue = 198},
  button = {red = 84, green = 200, blue = 84},
  icon = {red = 255, green = 255, blue = 255},
}

--! Gives a touch window (UIResizable made with no_borders) its look: a dark
--! frame line of the same thickness all round, the purple inside. The game's
--! border pictures are 40 units a piece and overlap on windows this small,
--! so each window's frame came out different.
function Touch.frameWindow(window, width, height, sizes)
  local f = sizes.frame
  window:overrideMinSize(1, 1) -- (UIResizable's least is 50: too big at 75%)
  window:setSize(width, height)
  window:setColour(Touch.colours.frame)
  window:addBevelPanel(f, f, width - 2 * f, height - 2 * f, Touch.colours.back)
end

local long_press_ms = 500

local function getTicks()
  return require("sdl").getTicks()
end

--! How far (pixels) a finger may wander and still tap.
local function slop()
  local w, h = TheApp.video:getRenderSize()
  return math.max(10, math.floor(math.min(w, h) / 50))
end

--! Is (x, y) on a window or room outline that takes a dragging finger as the
--! mouse, rather than the map?
function Touch.wantsMouse(ui, x, y)
  if ui.drag_mouse_move then return true end
  for _, window in ipairs(ui.windows or {}) do
    if window.visible ~= false then
      local s = window.apply_ui_scale and TheApp.gfx:getUIScale() or 1
      if window:hitTest(x - window.x * s, y - window.y * s) then return true end
      -- A room outline being drawn: a finger on it moves it.
      if window.phase == "walls" and window.blueprint_rect and window.blueprint_rect.w > 0 then
        local wx, wy = ui:ScreenToWorld(x, y)
        local r = window.blueprint_rect
        wx, wy = math.floor(wx), math.floor(wy)
        if wx >= r.x and wx < r.x + r.w and wy >= r.y and wy < r.y + r.h then return true end
      end
    end
  end
  return false
end

function Touch.down(app, code, x, y)
  local ui = app.ui
  app.touch_seen = true -- (bigger buttons where they matter, room_size.lua)
  -- Menu and chat buttons for the finger (dialogs/touch_bar.lua).
  local bar = rawget(_G, "UITouchBar")
  if bar then bar.ensure(app.ui) end
  if code ~= 1 then return ui:onMouseDown(code, x, y) end
  if app.moviePlayer.playing or Touch.wantsMouse(ui, x, y) then
    app.touch = {mode = "mouse"}
    ui:onMouseMove(x, y, 0, 0)
    return ui:onMouseDown(code, x, y)
  end
  app.touch = {mode = "pending", x = x, y = y, t = getTicks()}
  -- Show where the finger is (a tile, a door place), without a click yet.
  return ui:onMouseMove(x, y, 0, 0)
end

function Touch.move(app, x, y, dx, dy)
  local ui = app.ui
  local t = app.touch
  if not t then return ui:onMouseMove(x, y, dx, dy) end
  if t.mode == "pending" then
    if math.abs(x - t.x) + math.abs(y - t.y) <= slop() then return false end
    t.mode = "scroll"
    -- The map follows the finger, as with the middle mouse button.
    ui:onMouseDown(2, t.x, t.y)
  elseif t.mode == "done" then
    return false
  end
  return ui:onMouseMove(x, y, dx, dy)
end

function Touch.up(app, code, x, y)
  local ui = app.ui
  local t = app.touch
  app.touch = nil
  if code ~= 1 or not t then return ui:onMouseUp(code, x, y) end
  if t.mode == "pending" then
    ui:onMouseMove(t.x, t.y, 0, 0)
    ui:onMouseDown(1, t.x, t.y)
    return ui:onMouseUp(1, t.x, t.y)
  elseif t.mode == "scroll" then
    return ui:onMouseUp(2, x, y)
  elseif t.mode == "mouse" then
    return ui:onMouseUp(code, x, y)
  end
  return false
end

--! Called every app tick: a finger held still long enough is a right click.
function Touch.tick(app)
  local t = app.touch
  if t and t.mode == "pending" and getTicks() - t.t >= long_press_ms then
    t.mode = "done"
    app.ui:onMouseDown(3, t.x, t.y)
    app.ui:onMouseUp(3, t.x, t.y)
    return true
  end
  return false
end

return Touch
