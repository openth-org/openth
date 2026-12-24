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

--[[ The mini-map, in the bottom left corner unless the player puts it
elsewhere (OPTIONS > MINI-MAP, or drag it by its top: Argus, 2026-12-23; Jan, 2026-12-23: "a little
mini-map in the bottom left area that one can use to navigate on the map",
as in Age of Empires and Stronghold). It shows the hospitals' plots and the
land around them in the game's own slanted view, so the part of the map on
the screen is an upright rectangle, which grows as the player zooms out;
dragging on it moves the view.

Like the scoreboard it is drawn by GameUI:draw over the map and under the
windows and is no window itself: nothing of it goes into a save. GameUI
hands it the mouse (and so the finger, touch.lua) before anything else, so a
click on it never places an object or a room.

The ground, walls, rooms and land are one picture, looked over a few rows a
frame and made again only when something of it changed; the people and the
rectangle are drawn on top. ]]

local Minimap = {}

-- The places OPTIONS > MINI-MAP offers (config minimap_place).
Minimap.CORNERS = {"bottom_left", "top_left", "top_right", "bottom_right"}

-- The average colour of each of Theme Hospital's floor tiles (VBlk-0).
local GROUND = {
  [1] = 0x239721, [2] = 0x6b792e, [3] = 0x088c06, [4] = 0xb2b2b2, [5] = 0x8e8e8e, [6] = 0x676b2f,
  [7] = 0x797b23, [8] = 0x797b23, [9] = 0x8e5f55, [10] = 0xa27971, [11] = 0xa2786e, [12] = 0x6d782d,
  [13] = 0x6d782d, [14] = 0x838024, [15] = 0x926c64, [16] = 0x8b847d, [17] = 0x8176a2, [18] = 0xb27772,
  [19] = 0x9e615a, [20] = 0x805136, [21] = 0x8a878f, [22] = 0x9791aa, [23] = 0xaa6e82, [41] = 0x6f6f6f,
  [42] = 0x6b6964, [43] = 0x7d786b, [44] = 0x7a766b, [45] = 0x79756b, [46] = 0x79756b, [47] = 0x706866,
  [48] = 0x706866, [49] = 0x716461, [50] = 0x949494, [51] = 0x7d786b, [52] = 0x6a6864, [53] = 0x7a766b,
  [54] = 0x6a6864, [55] = 0x716461, [56] = 0x706866, [57] = 0x706866, [58] = 0x929292, [59] = 0x629066,
  [60] = 0x769183, [61] = 0x6b9b65, [62] = 0xa2786e, [63] = 0x8e5f55, [64] = 0x6b7a2e, [65] = 0x839097,
  [66] = 0xa6a5a7, [67] = 0xb03410, [68] = 0x839598, [69] = 0x918cc1, [70] = 0x74688c, [74] = 0x3d3d3d,
  [75] = 0x675157, [76] = 0xaaaaab, [77] = 0x726846, [78] = 0x756941, [79] = 0x6b782e, [80] = 0x719178,
  [201] = 0x23720f, [202] = 0x277312, [203] = 0x286c0f, [204] = 0x4a653a, [205] = 0x939e92, [206] = 0x889c86,
  [207] = 0x8c9b8c, [208] = 0x8e9d8e,
}
for i = 24, 40 do GROUND[i] = 0x2649b9 end -- (the pond)
local GRASS = 0x239721

local OWN = {70, 130, 255} -- the player's land in a game alone, as on the town map
local TEXTURE_W, TEXTURE_H = 512, 256
local MARGIN = 8 -- to the screen's edges and other windows (before the UI scale)
local FRAME = 4 -- the frame around the picture
local GRIP, GRIP_TOUCH = 9, 18 -- the handle on top of the frame, to drag it elsewhere
local TOP = 18 -- the menu bar's height
local SNAP = 24 -- let go this near to a corner, it goes there
local MIN_W, MAX_W = 180, 330
local SHARE, SHARE_TOUCH = 0.17, 0.21 -- of the screen's width
local ROWS_A_FRAME = 8 -- map rows looked over, and four times as many picture rows made, each frame
local AROUND = 10 -- tiles of the land around the plots that it shows
local PAUSE_MS = 700 -- between two looks over the map
local PEOPLE_MS = 250 -- between two looks for the people

local floor, max, min = math.floor, math.max, math.min

-- All of it is about the game on this screen now.
local state = {}
Minimap.state = state
-- Which game and map that is (weak: it does not keep a game that is over).
local of = setmetatable({}, {__mode = "v"})

local function now() return require("sdl").getTicks() end

local function rgb(value)
  return floor(value / 0x10000), floor(value / 0x100) % 0x100, value % 0x100
end

--! Does this player have the mini-map on (config minimap; on unless
--! switched off in OPTIONS)?
function Minimap.isOn(app)
  local config = app and app.config
  return config ~= nil and config.minimap ~= false
end

--! Is it on the screen of `ui` now?
function Minimap.isShown(ui)
  local app = ui and ui.app
  if not app or not Minimap.isOn(app) or not app.world or not app.map or not app.map.th or
      ui.map_editor or not ui.bottom_panel or not ui.hospital then
    return false
  end
  local session = app.mp_session
  return not (session and (session.observer or session.abstains))
end

--------------------------------------------------------------------------------
-- Where it is.
--------------------------------------------------------------------------------

-- A window's rectangle on the screen, in pixels.
local function windowRect(window)
  local s = window.apply_ui_scale and TheApp.gfx:getUIScale() or 1
  local z = window._zoom or 1
  local x, y = window:getRealXY()
  return x, y, (window.width or 0) * s * z, (window.height or 0) * s * z
end

--! The picture's place for a screen: beside the bottom bar where the screen
--! is wide enough, else above it and its message icons.
--!param scr_w, scr_h (number) the screen
--!param s (number) UI scale
--!param bar (table) the bottom bar's {x, y, zoom} on the screen
--!param share (number) the part of the screen's width it may take
--!param taken (table) rectangles {x, y, w, h} at the left edge to stay clear of
--!return (table) {x, y, w, h}: the picture without its frame, in pixels
function Minimap.place(scr_w, scr_h, s, bar, share, taken)
  local edge = (MARGIN + FRAME) * s
  local want = max(MIN_W * s, min(MAX_W * s, scr_w * share))
  local beside = bar.x - 2 * edge
  local w, bottom
  if beside >= MIN_W * s then
    w, bottom = min(want, beside), scr_h - edge
  else
    -- (The message icons stand 28 pixels above the bar.)
    w, bottom = min(want, scr_w * 0.4), bar.y - 30 * s * bar.zoom - edge
  end
  w = floor(w / 2) * 2
  local h = w / 2
  local x, y = floor(edge), floor(bottom - h)
  for _, r in ipairs(taken or {}) do
    if x - edge < r[1] + r[3] and r[1] < x + w + edge and y - edge < r[2] + r[4] and r[2] < y + h + edge then
      x = floor(r[1] + r[3] + edge)
    end
  end
  return {x = x, y = y, w = w, h = h}
end

--! The height of the handle on top of the frame (before the UI scale).
function Minimap.grip(app)
  return app and app.touch_seen and GRIP_TOUCH or GRIP
end

--! The place nearest to x, y where a w by h picture with its frame meets none
--! of the rectangles `taken`.
--!param area ({x0, y0, x1, y1}) where its top left corner may be
--!param edge, head (number) the room to leave around it, and above it
function Minimap.clearOf(x, y, w, h, taken, area, edge, head)
  local x0, y0, x1, y1 = area[1], area[2], area[3], area[4]
  x, y = max(x0, min(x1, x)), max(y0, min(y1, y))
  for _ = 1, 6 do
    local hit
    for _, r in ipairs(taken) do
      if x - edge < r[1] + r[3] and r[1] < x + w + edge and y - head < r[2] + r[4] and r[2] < y + h + edge then
        hit = r
        break
      end
    end
    if not hit then break end
    local best
    for _, to in ipairs({{hit[1] - edge - w, y}, {hit[1] + hit[3] + edge, y},
        {x, hit[2] - edge - h}, {x, hit[2] + hit[4] + head}}) do
      local way = math.abs(to[1] - x) + math.abs(to[2] - y)
      if to[1] >= x0 and to[1] <= x1 and to[2] >= y0 and to[2] <= y1 and (not best or way < best[3]) then
        best = {to[1], to[2], way}
      end
    end
    if not best then break end
    x, y = best[1], best[2]
  end
  return floor(x), floor(y)
end

--! The picture's place where the player wants it (config minimap_place).
--!param want (string or table) "bottom_left" (Minimap.place), "top_left",
--! "top_right", "bottom_right", "<x> <y>" (each 0 to 1: how far along the
--! room the screen leaves it) or {x, y} in pixels (being dragged)
--!param grip (number) the handle's height; the rest as for Minimap.place,
--! with the bar's width in bar.w
--!return (table) {x, y, w, h}, and the area {x0, y0, x1, y1} its corner may be in
function Minimap.placeAt(want, scr_w, scr_h, s, bar, share, taken, grip)
  local edge = (MARGIN + FRAME) * s
  local head = edge + grip * s
  local fx, fy
  if type(want) == "string" then
    fx, fy = want:match("^([%d.]+) ([%d.]+)$")
    fx, fy = tonumber(fx), tonumber(fy)
  end
  local r
  if want == "bottom_right" then
    -- (The bottom left's mirror image.)
    r = Minimap.place(scr_w, scr_h, s, {x = scr_w - bar.x - bar.w, y = bar.y, zoom = bar.zoom}, share)
    r.x = scr_w - r.x - r.w
  else
    r = Minimap.place(scr_w, scr_h, s, bar, share, want == "bottom_left" and taken or nil)
  end
  local area = {floor(edge), floor(TOP * s + head), floor(scr_w - edge - r.w), floor(scr_h - edge - r.h)}
  if type(want) == "table" then
    r.x, r.y = want[1], want[2]
  elseif fx and fy then
    r.x, r.y = area[1] + min(1, fx) * (area[3] - area[1]), area[2] + min(1, fy) * (area[4] - area[2])
  elseif want == "top_left" then
    r.x, r.y = area[1], area[2]
  elseif want == "top_right" then
    r.x, r.y = area[3], area[2]
  elseif want ~= "bottom_right" then
    return r, area -- (the bottom left, also for a word nobody knows)
  end
  -- (The message icons stand 28 pixels above the bar.)
  local top = bar.y - 30 * s * bar.zoom
  local rects = {{bar.x, top, bar.w, scr_h - top}}
  for _, t in ipairs(taken or {}) do rects[#rects + 1] = t end
  r.x, r.y = Minimap.clearOf(r.x, r.y, r.w, r.h, rects, area, edge, head)
  return r, area
end

--! Where this player wants it (config minimap_place).
function Minimap.wanted(app)
  local place = app.config and app.config.minimap_place
  return type(place) == "string" and place or "bottom_left"
end

--! The finger's buttons on the screen of `ui` (Menu and Chat, the rotate
--! button): their rectangles {x, y, w, h} in pixels.
function Minimap.fingerButtons(ui)
  local rects = {}
  for _, name in ipairs({"UITouchBar", "UITouchRotate"}) do
    local cls = rawget(_G, name)
    local window = cls and ui:getWindow(cls)
    if window and window.visible ~= false then rects[#rects + 1] = {windowRect(window)} end
  end
  return rects
end

--! Where it is on the screen of `ui` now.
--!param want (optional) as if it were wanted there (Minimap.placeAt)
function Minimap.rect(ui, want)
  local app = ui.app
  local scr_w, scr_h = app.video:getRenderSize()
  local s = app.gfx:getUIScale()
  local panel = ui.bottom_panel
  local bx, by = panel:getRealXY()
  local taken = Minimap.fingerButtons(ui)
  -- (The scoreboard in the bottom right corner.)
  local scores = rawget(_G, "UIMultiplayerFinalScores")
  if scores and scores.board and scores.board.rect then taken[#taken + 1] = scores.board.rect end
  local zoom = panel._zoom or 1
  return Minimap.placeAt(want or state.moving and state.moving.at or Minimap.wanted(app), scr_w, scr_h, s,
      {x = bx, y = by, w = (panel.width or 640) * s * zoom, zoom = zoom},
      app.touch_seen and SHARE_TOUCH or SHARE, taken, Minimap.grip(app))
end

--! The chat's lines start at the top left: with the mini-map in their way
--! above it or below it, where there is more room.
--!param y (number) where they would start
--!param w, h (number) the room they would like
--!return (number, number) where they start, and the height they may take (to
--! the mini-map or the bottom bar)
function Minimap.chatTop(ui, y, w, h)
  if not Minimap.isShown(ui) then return y, math.huge end
  local r = Minimap.rect(ui)
  local s = ui.app.gfx:getUIScale()
  local _, bar_y = ui.bottom_panel:getRealXY()
  if r.x - FRAME * s >= w then return y, bar_y - y end
  local above = r.y - (FRAME + Minimap.grip(ui.app) + 2) * s - y
  local below_y = max(y, r.y + r.h + (FRAME + 4) * s)
  if above >= h or above >= bar_y - below_y then return y, above end
  return below_y, bar_y - below_y
end

--! The chat's lines at the left edge begin beside the finger's buttons where
--! those are (they covered the names).
--!param x, y (number) where the lines would start
--!param h (number) the height they may take
--!return (number) where they start: x, or right of the buttons
function Minimap.chatLeft(ui, x, y, h)
  local scr_w = ui.app.video:getRenderSize()
  local gap = 4 * ui.app.gfx:getUIScale()
  local left = x
  for _, r in ipairs(Minimap.fingerButtons(ui)) do
    -- (Not for buttons the player has dragged off to the middle or the right.)
    if r[1] + r[3] < scr_w / 3 and r[2] < y + h and y < r[2] + r[4] then left = max(left, r[1] + r[3] + gap) end
  end
  return left
end

--! Where a small window that opens in the bottom left corner (the watch) goes
--! to stay clear of it: above it where it stands down beside the bottom bar,
--! else to its right (above it are a phone's buttons).
--!param r ({x, y, w, h}) the mini-map
--!param grip (number) the height of its handle (Minimap.grip)
--!return (integer, integer) as for Window:setPosition: x, and the distance to
--! the screen's bottom as a negative number
function Minimap.besideIt(r, scr_h, s, bar_y, grip)
  if r.y + r.h > bar_y then
    return 20, -max(100, math.ceil((scr_h - r.y) / s) + FRAME + (grip or 0) + MARGIN)
  end
  return math.ceil((r.x + r.w) / s) + FRAME + MARGIN, -max(100, math.ceil((scr_h - r.y - r.h) / s))
end

--! The same on the screen of `ui` now (the watch's old place without it).
function Minimap.watchPlace(ui)
  if not Minimap.isShown(ui) then return 20, -100 end
  local _, scr_h = ui.app.video:getRenderSize()
  local _, bar_y = ui.bottom_panel:getRealXY()
  local r, s, grip = Minimap.rect(ui), ui.app.gfx:getUIScale(), Minimap.grip(ui.app)
  -- (The watch, 39 by 79, 100 above the screen's bottom: is the mini-map there?)
  local edge = (FRAME + MARGIN) * s
  if r.x - edge >= 59 * s or r.y + r.h + edge <= scr_h - 179 * s or r.y - edge - grip * s >= scr_h - 100 * s then
    return 20, -100
  end
  return Minimap.besideIt(r, scr_h, s, bar_y, grip)
end

--! The part of the map the picture shows, in pixels of the map at zoom 1
--! (Map:WorldToScreen): every plot and AROUND tiles more, twice as wide as
--! high and inside the map.
--!param n (integer) the map's size
--!param plots (table) the plot number of each tile, row after row
--!return (table) {x, y, w, h}
function Minimap.shownPart(n, plots)
  local x0, y0, x1, y1
  for ty = 0, n - 1 do
    for tx = 0, n - 1 do
      if plots[ty * n + tx + 1] > 0 then
        local x, y = 32 * (tx - ty), 16 * (tx + ty)
        x0, y0 = min(x0 or x, x), min(y0 or y, y)
        x1, y1 = max(x1 or x, x), max(y1 or y, y)
      end
    end
  end
  local whole = {x = -32 * n, y = 0, w = 64 * n, h = 32 * n}
  if not x0 then return whole end
  x0, x1 = x0 - (AROUND + 1) * 32, x1 + (AROUND + 1) * 32
  y0, y1 = y0 - AROUND * 16, y1 + (AROUND + 2) * 16
  local w = min(whole.w, max(x1 - x0, 2 * (y1 - y0)))
  local h = w / 2
  return {x = max(whole.x, min(-whole.x - w, (x0 + x1 - w) / 2)), y = max(0, min(whole.h - h, (y0 + y1 - h) / 2)),
      w = w, h = h}
end

--! The part of the map on the screen, as a rectangle on the picture (it may
--! reach over the picture's edges).
function Minimap.viewRect(ui, r)
  local part = Minimap.part(ui)
  local k = r.w / part.w
  local zoom = ui:getEffectiveZoom()
  local scr_w, scr_h = ui.app.video:getRenderSize()
  return r.x + (ui.screen_offset_x - part.x) * k, r.y + (ui.screen_offset_y - part.y) * k,
      scr_w / zoom * k, scr_h / zoom * k
end

--------------------------------------------------------------------------------
-- The mouse and the finger.
--------------------------------------------------------------------------------

--! Is the screen point on the mini-map, with no window over it?
function Minimap.hit(ui, x, y)
  if not x or not y or not Minimap.isShown(ui) then return false end
  local r = Minimap.rect(ui)
  local s = ui.app.gfx:getUIScale()
  local f = FRAME * s
  if x < r.x - f or y < r.y - f - Minimap.grip(ui.app) * s or x >= r.x + r.w + f or y >= r.y + r.h + f then return false end
  for _, window in ipairs(ui.windows or {}) do
    if window.visible ~= false and window:hitTest(Window.childPoint(window, x, y)) then return false end
  end
  return true
end

local function lookAt(ui, x, y)
  local r, part = Minimap.rect(ui), Minimap.part(ui)
  local k = part.w / r.w
  -- (A scroll still running out would pull the view away again.)
  ui.current_momentum.x, ui.current_momentum.y = 0, 0
  ui.tick_scroll_amount_mouse = false
  -- (Not past the picture: the pointer may leave it during a drag.)
  x, y = max(0, min(r.w, x - r.x)), max(0, min(r.h, y - r.y))
  ui:scrollMapTo(part.x + x * k, part.y + y * k)
end

--! A button goes down. On the rectangle it is taken where it is, elsewhere
--! the view jumps there first. On the handle or the frame the mini-map itself
--! is taken, to be put elsewhere.
--!return (boolean) whether it was the mini-map's
function Minimap.down(ui, code, x, y)
  local right = code == 3 and not ui.app.config.right_mouse_scrolling
  if (code ~= 1 and not right) or not Minimap.hit(ui, x, y) then return false end
  state.held = state.held or {}
  state.held[code] = true
  local r = Minimap.rect(ui)
  if code == 1 and (x < r.x or y < r.y or x >= r.x + r.w or y >= r.y + r.h) then
    state.moving = {ui = ui, dx = x - r.x, dy = y - r.y}
  elseif code == 1 then
    local vx, vy, vw, vh = Minimap.viewRect(ui, r)
    state.drag = {0, 0}
    if x >= vx and y >= vy and x < vx + vw and y < vy + vh then
      state.drag = {x - vx - vw / 2, y - vy - vh / 2}
    end
    lookAt(ui, x - state.drag[1], y - state.drag[2])
  end
  return true
end

--! The place to keep for a mini-map that was put at r: a corner it is near
--! to, else how far along the room it is, "<x> <y>".
function Minimap.placeOf(ui, r)
  local near = SNAP * ui.app.gfx:getUIScale()
  for _, corner in ipairs(Minimap.CORNERS) do
    local c = Minimap.rect(ui, corner)
    if math.abs(c.x - r.x) <= near and math.abs(c.y - r.y) <= near then return corner end
  end
  local _, area = Minimap.rect(ui)
  local function share(at, from, to)
    return to > from and max(0, min(1, (at - from) / (to - from))) or 0
  end
  return ("%.3f %.3f"):format(share(r.x, area[1], area[3]), share(r.y, area[2], area[4]))
end

--! The mouse moves.
--!return (boolean) whether the view is being dragged on the mini-map, or the
--! mini-map itself
function Minimap.move(ui, x, y)
  local moving = state.moving
  if moving then
    if moving.ui ~= ui or not Minimap.isShown(ui) then
      state.moving = nil
      return false
    end
    moving.at = {x - moving.dx, y - moving.dy}
    return true
  end
  if not state.drag then return false end
  if not Minimap.isShown(ui) then
    state.drag = nil
    return false
  end
  lookAt(ui, x - state.drag[1], y - state.drag[2])
  return true
end

--! A button comes up.
--!return (boolean) whether it went down on the mini-map
function Minimap.up(code)
  local moving = state.moving
  if code == 1 then
    state.drag = nil
    if moving and moving.at and Minimap.isShown(moving.ui) then
      local app = moving.ui.app
      app.config.minimap_place = Minimap.placeOf(moving.ui, Minimap.rect(moving.ui))
      if app.saveConfig then app:saveConfig() end
    end
    state.moving = nil
  end
  if not state.held or not state.held[code] then return false end
  state.held[code] = nil
  return true
end

--! The window lost the mouse: whatever was held is let go.
function Minimap.letGo() state.drag, state.held, state.moving = nil, nil, nil end

--------------------------------------------------------------------------------
-- The picture.
--------------------------------------------------------------------------------

local function mix(r, g, b, c, part)
  return r + (c[1] - r) * part, g + (c[2] - g) * part, b + (c[3] - b) * part
end

--! The colours of the hospitals' land: player number -> {r, g, b}.
local function ownerColours(ui)
  local world = ui.app.world
  local colours = {}
  if world.mp_coop and world.mp_coop.players > 1 then
    for _, hospital in ipairs(world.hospitals) do
      colours[hospital:getPlayerIndex()] = MultiplayerSession.markerColour(world, hospital)
    end
  else
    colours[ui.hospital:getPlayerIndex()] = OWN
  end
  return colours
end

--! The colour of a tile (0xRRGGBB).
--!param ground (integer) its floor block
--!param room (boolean) is it in a room?
--!param owner ({r, g, b} or nil) whose land it is
function Minimap.tileColour(ground, room, owner)
  local r, g, b = rgb(GROUND[ground % 256] or GRASS)
  if owner then
    -- (Rooms light, corridors dark, both in the owner's colour.)
    if room then
      r, g, b = mix(r, g, b, {255, 255, 255}, 0.35)
      r, g, b = mix(r, g, b, owner, 0.45)
    else
      r, g, b = mix(r * 0.45, g * 0.45, b * 0.45, owner, 0.42)
    end
  else
    r, g, b = r * 0.62, g * 0.62, b * 0.62
  end
  -- (In steps of 8: the picture has 256 colours.)
  return floor(r / 8) * 8 * 0x10000 + floor(g / 8) * 8 * 0x100 + floor(b / 8) * 8
end

-- Looks over a map row: each tile's colour, and which of its two upper sides
-- has a wall (1: north, 2: west, 3: both).
local function scanRow(ui, y)
  local th, n = ui.app.map.th, state.size
  local wall_ids = ui.app.world.wall_id_by_block_id
  local tiles, walls, plots = state.tiles, state.walls, state.plots
  local at = (y - 1) * n
  for x = 1, n do
    local i = at + x
    local ground, north, west = th:getCell(x, y)
    local plot = plots[i]
    if not plot then
      plot = th:getCellFlags(x, y, state.flags).parcelId or 0
      plots[i] = plot
    end
    local owner = plot > 0 and state.owner_of[plot] or nil
    -- (A block is the low byte of its layer; the rest is how it is drawn.)
    ground = ground % 256
    local room = owner and th:getRoomId(x, y) ~= 0
    local key = ground + (room and 256 or 0) + (owner and plot * 512 or 0)
    local colour = state.colours[key]
    if not colour then
      colour = Minimap.tileColour(ground, room, owner)
      state.colours[key] = colour
    end
    -- (Not the hedges and lamps, which are in the same layers.)
    local wall = (wall_ids[north % 256] and 1 or 0) + (wall_ids[west % 256] and 2 or 0)
    if tiles[i] ~= colour or walls[i] ~= wall then
      tiles[i], walls[i] = colour, wall
      state.changed = true
    end
  end
end

-- Starts looking over the map again: whose the plots are now.
local function startScan(ui)
  local th = ui.app.map.th
  local colours = ownerColours(ui)
  local owner_of, key = {}, {}
  for plot = 1, th:getPlotCount() do
    local c = colours[th:getPlotOwner(plot)]
    owner_of[plot] = c
    key[plot] = c and table.concat(c, ",") or "-"
  end
  key = table.concat(key, ";")
  if key ~= state.owner_key then
    state.owner_key, state.owner_of, state.colours = key, owner_of, {}
  end
  state.row = 1
end

-- A row of the picture, as a string of palette numbers.
local function pictureRow(py)
  local n = state.size
  local tiles, walls, index_of, palette = state.tiles, state.walls, state.index_of, state.palette
  local out = state.line
  local wall_index = state.wall_index
  local part = state.part
  local v = (part.y + (py + 0.5) / TEXTURE_H * part.h) / 32
  for px = 0, TEXTURE_W - 1 do
    local u = (part.x + (px + 0.5) / TEXTURE_W * part.w) / 64
    local wx, wy = v + u, v - u
    local index = 0
    if wx >= 0 and wy >= 0 and wx < n and wy < n then
      local tx, ty = floor(wx), floor(wy)
      local i = ty * n + tx + 1
      local wall = walls[i]
      if wall ~= 0 and ((wall % 2 == 1 and wy - ty < 0.5) or (wall >= 2 and wx - tx < 0.5)) then
        index = wall_index
      else
        local colour = tiles[i]
        index = index_of[colour]
        if not index then
          index = min(#palette + 1, 255)
          palette[index] = palette[index] or colour
          index_of[colour] = index
        end
      end
    end
    out[px + 1] = index
  end
  local parts = {}
  for from = 1, TEXTURE_W, 128 do
    parts[#parts + 1] = string.char((table.unpack or unpack)(out, from, from + 127))
  end
  return table.concat(parts)
end

local function startPicture()
  state.rows, state.next_row = {}, 0
  state.palette, state.index_of, state.wall_index = {0xe8e4d8}, {}, 1
  state.changed = false
end

-- The finished rows as a bitmap (number 0, around the map, stays clear).
local function finishPicture(ui)
  local gfx = ui.app.gfx
  local data = table.concat(state.rows)
  local colours = {string.char(255, 0, 255)}
  for i = 1, 255 do colours[i + 1] = string.char(rgb(state.palette[i] or 0)) end
  local TH = require("TH")
  local palette = TH.palette(table.concat(colours), true)
  local bitmap = TH.bitmap()
  local function load(bm)
    bm:setPalette(palette)
    assert(bm:load(data, TEXTURE_W, gfx.target))
  end
  load(bitmap)
  gfx.reload_functions[bitmap] = load -- (the video was set up anew)
  state.bitmap = bitmap
  state.rows = nil
end

-- A new game or map: everything from the start, at once.
local function start(ui)
  local held, drag = state.held, state.drag
  for key in pairs(state) do state[key] = nil end
  state.held, state.drag = held, drag
  of.world, of.th, state.size = ui.app.world, ui.app.map.th, ui.app.map.width
  state.tiles, state.walls, state.plots, state.flags, state.line = {}, {}, {}, {}, {}
  startScan(ui)
  for y = 1, state.size do scanRow(ui, y) end
  state.part = Minimap.shownPart(state.size, state.plots)
  startPicture()
  for py = 0, TEXTURE_H - 1 do state.rows[py + 1] = pictureRow(py) end
  finishPicture(ui)
  state.row = nil
  state.next_scan = now() + PAUSE_MS
end

local function isStale(ui)
  return of.world ~= ui.app.world or of.th ~= ui.app.map.th or state.size ~= ui.app.map.width
end

--! Makes all of it anew at the next look (tests).
function Minimap.forget() of.world = nil end

--! The part of the map it shows now (Minimap.shownPart).
function Minimap.part(ui)
  if isStale(ui) then start(ui) end
  return state.part
end

--! Brings the picture up to date, a little each frame.
function Minimap.update(ui)
  if isStale(ui) then return start(ui) end
  if state.rows then
    for _ = 1, ROWS_A_FRAME * 2 do
      state.rows[state.next_row + 1] = pictureRow(state.next_row)
      state.next_row = state.next_row + 1
      if state.next_row == TEXTURE_H then
        finishPicture(ui)
        state.next_scan = now() + PAUSE_MS
        return
      end
    end
  elseif state.row then
    for _ = 1, ROWS_A_FRAME do
      scanRow(ui, state.row)
      state.row = state.row + 1
      if state.row > state.size then
        state.row = nil
        if state.changed then startPicture() else state.next_scan = now() + PAUSE_MS end
        return
      end
    end
  elseif now() >= state.next_scan then
    startScan(ui)
  end
end

--------------------------------------------------------------------------------
-- Drawing.
--------------------------------------------------------------------------------

-- The people: every hospital's patients white, its staff in its light colour.
local function findPeople(ui)
  local world = ui.app.world
  local people = {}
  local colours = ownerColours(ui)
  local function add(list, r, g, b)
    for _, person in ipairs(list or {}) do
      local x, y = person.tile_x, person.tile_y
      if x and y then people[#people + 1] = {32 * (x - y), 16 * (x + y - 1), r, g, b} end
    end
  end
  for _, hospital in ipairs(world.hospitals) do
    local c = colours[hospital:getPlayerIndex()]
    if c then
      add(hospital.patients, 255, 255, 255)
      add(hospital.staff, mix(c[1], c[2], c[3], {255, 255, 255}, 0.35))
    end
  end
  return people
end

local function outline(canvas, colour, x, y, w, h, t)
  if w <= 2 * t or h <= 2 * t then return canvas:drawRect(colour, x, y, max(w, 1), max(h, 1)) end
  canvas:drawRect(colour, x, y, w, t)
  canvas:drawRect(colour, x, y + h - t, w, t)
  canvas:drawRect(colour, x, y + t, t, h - 2 * t)
  canvas:drawRect(colour, x + w - t, y + t, t, h - 2 * t)
end

--! Draws it (GameUI:draw).
function Minimap.draw(ui, canvas)
  if not Minimap.isShown(ui) then return end
  Minimap.update(ui)
  local s = ui.app.gfx:getUIScale()
  local r = Minimap.rect(ui)
  -- The frame: the bottom bar's blue-grey, light at the top left.
  local grip = Minimap.grip(ui.app) * s
  local function box(grow, cr, cg, cb, above)
    above = above or 0
    canvas:drawRect(canvas:mapRGB(cr, cg, cb), r.x - grow, r.y - grow - above, r.w + 2 * grow,
        r.h + 2 * grow + above)
  end
  box(FRAME * s, 24, 32, 40, grip)
  box((FRAME - 1) * s, 108, 140, 148, grip)
  -- The handle: three short lines in its middle.
  local mid, gap = r.x + floor(r.w / 2), max(2, floor(grip / 4))
  for i = -1, 1 do
    canvas:drawRect(canvas:mapRGB(44, 62, 70), mid - 14 * s,
        floor(r.y - FRAME * s / 2 - grip / 2 + i * gap), 28 * s, max(1, floor(gap / 2)))
  end
  box((FRAME - 3) * s, 24, 32, 40)
  box(0, 12, 18, 22)
  if canvas:scale(r.w / TEXTURE_W, "bitmap") then
    state.bitmap:draw(canvas, r.x, r.y)
    canvas:scale(1, "bitmap")
  end
  local t = now()
  if not state.people or t >= state.next_people then
    state.people, state.next_people = findPeople(ui), t + PEOPLE_MS
  end
  local dot = max(1, floor(r.w / 160 + 0.5))
  local part = state.part
  local k = r.w / part.w
  for _, p in ipairs(state.people) do
    local x = floor(r.x + (p[1] - part.x) * k - dot / 2)
    local y = floor(r.y + (p[2] - part.y) * k - dot / 2)
    if x >= r.x and y >= r.y and x + dot <= r.x + r.w and y + dot <= r.y + r.h then
      canvas:drawRect(canvas:mapRGB(floor(p[3]), floor(p[4]), floor(p[5])), x, y, dot, dot)
    end
  end
  -- The rectangle: what of the view is on the picture.
  local line = max(1, floor(s + 0.5))
  local x, y, w, h = Minimap.viewRect(ui, r)
  local x1 = max(r.x + 3 * line, min(r.x + r.w, floor(x + w + 0.5)))
  local y1 = max(r.y + 3 * line, min(r.y + r.h, floor(y + h + 0.5)))
  x = min(r.x + r.w - 3 * line, max(r.x, floor(x + 0.5)))
  y = min(r.y + r.h - 3 * line, max(r.y, floor(y + 0.5)))
  w, h = x1 - x, y1 - y
  outline(canvas, canvas:mapRGB(255, 236, 120), x, y, w, h, line)
  outline(canvas, canvas:mapRGB(40, 30, 0), x + line, y + line, w - 2 * line, h - 2 * line, line)
end

return Minimap
