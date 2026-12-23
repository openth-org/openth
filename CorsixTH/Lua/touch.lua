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

--! Are the touch controls on? (config touch_controls, Settings >
--! Accessibility; ageekhere, 2026-12-21: "an option in the settings to
--! enable\disable touch interface"). Off: a finger is the mouse, as SDL
--! makes it, with none of the finger's bars, buttons or bigger windows.
function Touch.on(app)
  app = app or TheApp
  return not (app and app.config and app.config.touch_controls == false)
end

--! Turns the touch controls on or off. Off takes the finger's bar and rotate
--! button away at once; the bigger windows and buttons go with touch_seen.
function Touch.setOn(app, on)
  app.config.touch_controls = on and true or false
  if on then return end
  app.touch_seen = nil
  app.touch = nil
  app.touch_input = nil
  local ui = app.ui
  if not ui then return end
  for _, name in ipairs({"UITouchBar", "UITouchRotate"}) do
    local cls = rawget(_G, name)
    for _ = 1, 4 do
      local window = cls and ui:getWindow(cls)
      if not window then break end
      window:close()
    end
  end
end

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

--! A screen point in a window's own coordinates (Window.childPoint: also a
--! window drawn bigger, Window.zoomOf).
local function childPoint(window, x, y)
  local W = rawget(_G, "Window")
  if W and W.childPoint then return W.childPoint(window, x, y) end
  local s = window.apply_ui_scale and TheApp.gfx:getUIScale() or 1
  return x - window.x * s, y - window.y * s
end

--! Is (x, y) on a window or room outline that takes a dragging finger as the
--! mouse, rather than the map?
function Touch.wantsMouse(ui, x, y)
  if ui.drag_mouse_move then return true end
  if ui.bottom_panel and cth_require("minimap").hit(ui, x, y) then return true end
  for _, window in ipairs(ui.windows or {}) do
    if window.visible ~= false then
      if window:hitTest(childPoint(window, x, y)) then return true end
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

--! Is the screen point (x, y) on the touch bar or a rotate button? Those sit
--! above every other window (on_top): a tap on them while an object or a
--! room is placed is theirs, not a place for the object (Jan, 2026-12-21:
--! "the menu and rotate buttons are unclickable ... it is understood as put
--! the object on the left side where the buttons are").
function Touch.onTouchWindow(ui, x, y)
  local bar, rotate = rawget(_G, "UITouchBar"), rawget(_G, "UITouchRotate")
  if not ui or not x or not y then return false end
  for _, win in ipairs(ui.windows or {}) do
    if win.visible ~= false and ((bar and class.is(win, bar)) or (rotate and class.is(win, rotate))) then
      if win:hitTest(childPoint(win, x, y)) then return true end
    end
  end
  return false
end

--! Placing an object with a finger (dialogs/place_objects.lua): a finger
--! dragged over the map moves the map, not the object, and a tap moves the
--! object there; a second tap on the same spot puts it down (Jan, 2026-12-21,
--! a player: "when placing an object it fights with moving the camera";
--! Jan: "What if placing an object would require a double tap?"). Before,
--! the object jumped under every finger that touched the map and a short
--! drag could put it down.
--!return (boolean) whether the object should keep its place now (a finger
--!  is on the map, or was last and this is no tap)
function Touch.objectStays(app)
  if not app.touch_input then return false end
  if app.touch_tap == true then return false end -- (a tap beside the object)
  return not (app.touch and app.touch.mode == "object")
end

--! The object being placed under a finger: the placing window when the
--! screen point (x, y) is on the object or a tile beside it (a finger is
--! about a tile wide), else nil. A finger that starts there drags the object
--! (ageekhere, 2026-12-21: "the camera should only move when holding an
--! object if you slide to the edge of the device"); anywhere else it drags
--! the map.
function Touch.heldObjectAt(ui, x, y)
  local cls = rawget(_G, "UIPlaceObjects")
  if not cls or not ui.ScreenToWorld then return nil end
  -- A person being placed (dialogs/place_staff.lua), held over a tile: a
  -- finger on it or a tile beside it.
  local staff_cls = rawget(_G, "UIPlaceStaff")
  for _, win in ipairs(ui.windows or {}) do
    if staff_cls and class.is(win, staff_cls) and win.tile_x then
      local wx, wy = ui:ScreenToWorld(x, y + 14)
      if wx and math.abs(math.floor(wx) - win.tile_x) <= 1 and math.abs(math.floor(wy) - win.tile_y) <= 1 then
        return win
      end
      return nil
    end
  end
  for _, win in ipairs(ui.windows or {}) do
    if class.is(win, cls) and win.place_objects and #(win.objects or {}) > 0 and
        win.object_cell_x and win.object_footprint and
        (not win.mpShownHere or win:mpShownHere()) then
      local wx, wy = ui:ScreenToWorld(x, y)
      if not wx then return nil end
      wx, wy = math.floor(wx), math.floor(wy)
      for _, xy in ipairs(win.object_footprint) do
        if xy[1] and xy[2] and math.abs(xy[1] - wx) <= 1 and math.abs(xy[2] - wy) <= 1 then
          return win
        end
      end
      return nil
    end
  end
  return nil
end

--! While an object is dragged by a finger near the screen's edge, the map
--! scrolls that way, faster the nearer the edge; the object stays under the
--! finger. The strip is a tenth of the screen's shorter side.
local function edgeScroll(app, t)
  local ui = app.ui
  if not ui.scrollMap or not t.cx then return false end
  local w, h = app.video:getRenderSize()
  local strip = math.max(30, math.floor(math.min(w, h) / 10))
  local function push(pos, size)
    if pos < strip then return -(strip - pos) / strip end
    if pos > size - strip then return (pos - (size - strip)) / strip end
    return 0
  end
  local px, py = push(t.cx, w), push(t.cy, h)
  if px == 0 and py == 0 then return false end
  local zoom = ui.getEffectiveZoom and ui:getEffectiveZoom() or 1
  local speed = 16 / zoom
  ui:scrollMap(px * speed, py * speed)
  if ui.onCursorWorldPositionChange then ui:onCursorWorldPositionChange() end
  return true
end
Touch.edgeScroll = edgeScroll

--[[ Pinching (two fingers) zooms the map, following the fingers: spread to
twice the distance, twice the zoom. The first finger is the mouse (SDL):
moving with the pinch it dragged the map, and the map's drag stops the
game's zoom momentum (GameUI:onMouseMove), so a pinch did nothing; that
momentum, made for a trackpad, was also far too small for a phone's pinch
(a player, 2026-12-21: "pinch to zoom seems to be not working"). While
pinching the finger neither drags nor taps; once the pinch ends, lifting
the last finger does nothing. ]]
function Touch.pinchBegin(app)
  local ui = app.ui
  local t = app.touch
  if t and t.mode == "scroll" then ui:onMouseUp(2, t.x, t.y) end
  app.touch = {mode = "pinch"}
  if ui.current_momentum then
    ui.current_momentum.x, ui.current_momentum.y, ui.current_momentum.z = 0, 0, 0
  end
  return true
end

--!param scale (number) the change since the last update (> 1: fingers apart)
function Touch.pinchUpdate(app, scale)
  local ui = app.ui
  scale = tonumber(scale)
  if not scale or scale <= 0 or not ui.setZoom or not ui.zoom_factor then return false end
  local factor = ui.zoom_factor * scale
  -- (No closer than the mouse wheel lets: World:adjustZoom's 200 pixels.)
  local w = app.video:getRenderSize()
  local ds = app.gfx:getWindowDisplayScale()
  if scale > 1 and w / (factor * ds) < 200 * ds then return false end
  return ui:setZoom(factor, false)
end

function Touch.pinchEnd(app)
  local t = app.touch
  if t and t.mode == "pinch" then t.mode = "done" end
  return true
end

--! Puts a touch window above all others, and keeps it there: windows opened
--! later (an objects window, a room editor) go below on_top ones.
function Touch.keepOnTop(ui, window)
  window.on_top = true
  local list = ui.windows
  if not list or list[1] == window then return end
  for i = 2, #list do
    if list[i] == window then
      table.remove(list, i)
      table.insert(list, 1, window)
      return
    end
  end
end

--! Is this window open on the screen (in the UI's list)? A multiplayer room
--! editor is taken off the screen without being closed (mp_room_builder.hide).
function Touch.isShown(ui, window)
  for _, w in ipairs(ui and ui.windows or {}) do
    if w == window then return true end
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
  -- (On the object being placed: a drag moves the object, a tap puts it
  -- down; Touch.heldObjectAt.)
  app.touch = {mode = "pending", x = x, y = y, t = getTicks(),
    held = Touch.heldObjectAt(ui, x, y) and true or nil}
  -- Show where the finger is (a tile, a door place), without a click yet.
  return ui:onMouseMove(x, y, 0, 0)
end

function Touch.move(app, x, y, dx, dy)
  local ui = app.ui
  local t = app.touch
  if not t then return ui:onMouseMove(x, y, dx, dy) end
  if t.mode == "pending" then
    if math.abs(x - t.x) + math.abs(y - t.y) <= slop() then return false end
    if t.held then
      -- The object follows the finger (Touch.objectStays lets it).
      t.mode = "object"
      t.cx, t.cy = x, y
      return ui:onMouseMove(x, y, dx, dy)
    end
    t.mode = "scroll"
    -- The map follows the finger, as with the middle mouse button.
    ui:onMouseDown(2, t.x, t.y)
  elseif t.mode == "object" then
    t.cx, t.cy = x, y
  elseif t.mode == "done" or t.mode == "pinch" then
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
    -- (A tap: an object being placed goes there, and a tap on it puts it
    -- down; Touch.objectStays.)
    app.touch_tap = t.held and "on_object" or true
    ui:onMouseMove(t.x, t.y, 0, 0)
    ui:onMouseDown(1, t.x, t.y)
    local repaint = ui:onMouseUp(1, t.x, t.y)
    app.touch_tap = nil
    return repaint
  elseif t.mode == "scroll" then
    return ui:onMouseUp(2, x, y)
  elseif t.mode == "object" then
    return true -- (dragged there: it waits for a tap to be put down)
  elseif t.mode == "mouse" then
    return ui:onMouseUp(code, x, y)
  end
  return false
end

--! Called every app tick: a finger held still long enough is a right click.
function Touch.tick(app)
  local t = app.touch
  if t and t.mode == "object" then return edgeScroll(app, t) end
  if t and t.mode == "pending" and getTicks() - t.t >= long_press_ms then
    t.mode = "done"
    app.ui:onMouseDown(3, t.x, t.y)
    app.ui:onMouseUp(3, t.x, t.y)
    return true
  end
  return false
end

--! How much bigger windows are drawn on a touch screen (Window.zoomOf):
--! up to this many times, as far as the screen has room; 1 for the rest.
--! The bottom bar as wide as the screen allows; pop-ups twice (Jan,
--! 2026-12-21); the build, furnish and hire windows too ("in-game first").
Touch.ZOOM = {
  UIBottomPanel = 4,
  UIInformation = 2, UIConfirmDialog = 2,
  UIBuildRoom = 2, UIFurnishCorridor = 2, UIHireStaff = 2,
  -- A machine's, a person's and a patient's windows (Jan, 2026-12-21: "make
  -- the default X larger"); the multiplayer chat and its line ("the chat
  -- window is tiny ... should be doubled in size").
  UIMachine = 2, UIStaff = 2, UIPatient = 2,
  UIMultiplayerChat = 2, UIMultiplayerChatInput = 2, UIMultiplayerChatHistory = 2,
  -- The chart screens (bank, graphs, staff...): as tall as the room above
  -- the bottom bar allows (Jan, 2026-12-21: "how could it be redone as a
  -- whole to make it more screen friendly").
  UIFullscreen = 4,
}

--! The zoom for a window (Window.zoom_policy): only on a touch screen, only
--! windows of the game's own screen (not windows inside windows), in steps
--! of a quarter, never bigger than fits the screen.
function Touch.zoomFor(window)
  local app = TheApp
  if not app or not app.touch_seen or not app.ui or window.parent ~= app.ui then return 1 end
  local want
  for name, z in pairs(Touch.ZOOM) do
    local cls = rawget(_G, name)
    if cls and class.is(window, cls) then
      want = z
      break
    end
  end
  if not want or not window.width or not window.height then return 1 end
  local W, H = app.video:getRenderSize()
  local s = window.apply_ui_scale and app.gfx:getUIScale() or 1
  H = H - Touch.zoomReserve(window)
  -- (A chart screen may fill the room to its edges: it has its own frame.)
  local fullscreen = rawget(_G, "UIFullscreen")
  local edge = fullscreen and class.is(window, fullscreen) and 1 or nil
  local fit = math.min(W * (edge or 0.98) / (window.width * s), H * (edge or 0.96) / (window.height * s))
  local z = math.floor(math.min(want, fit) * 4) / 4
  return z >= 1.25 and z or 1
end

--! Screen pixels at the bottom that a zoomed window keeps clear: the bottom
--! bar's (as big as it is drawn), for every window but the bar.
function Touch.zoomReserve(window)
  local app = TheApp
  local ui = app and app.ui
  local panel = ui and ui.bottom_panel
  if not app or not app.touch_seen or not panel or window == panel or panel.visible == false
      or not panel.height then
    return 0
  end
  local s = app.gfx:getUIScale()
  local reserve = panel.height * s * (panel._zoom or 1)
  -- Pop-ups also keep clear of the adviser's balloon, which rises about 56
  -- units above the bar (dialogs/adviser.lua).
  for _, name in ipairs({"UIInformation", "UIConfirmDialog"}) do
    local cls = rawget(_G, name)
    if cls and class.is(window, cls) then return reserve + 60 * s * (panel._zoom or 1) end
  end
  return reserve
end

--! A finger's tap just beside one of a chart screen's small buttons: the
--! button's middle (Window:onMouseDown), if one is within a few pixels of
--! the original pictures; nil when it hit one, or none is near.
function Touch.snapTap(window, x, y)
  local app = TheApp
  if not app or not app.touch_input or app.config.touch_controls == false then return nil end
  local fullscreen = rawget(_G, "UIFullscreen")
  if not fullscreen or not class.is(window, fullscreen) then return nil end
  local best, best_d
  for _, btn in ipairs(window.buttons or {}) do
    if btn.enabled and btn.panel_for_sprite.visible ~= false then
      local bs = btn.panel_for_sprite.apply_ui_scale and app.gfx:getUIScale() or 1
      local l, t, r, b = btn.x * bs, btn.y * bs, btn.r * bs, btn.b * bs
      if l <= x and x < r and t <= y and y < b then return nil end
      local dx = math.max(l - x, 0, x - r + 1)
      local dy = math.max(t - y, 0, y - b + 1)
      local d = math.max(dx, dy)
      if d <= Touch.SNAP * bs and (not best_d or d < best_d) then
        best, best_d = {math.floor((l + r) / 2), math.floor((t + b) / 2)}, d
      end
    end
  end
  if best then return best[1], best[2] end
  return nil
end

--! How far beside a chart screen's button a tap still hits it (UI units).
Touch.SNAP = 10

if rawget(_G, "Window") then
  Window.zoom_policy = Touch.zoomFor
  Window.zoom_reserve = Touch.zoomReserve
  Window.touch_snap = Touch.snapTap
end

return Touch
