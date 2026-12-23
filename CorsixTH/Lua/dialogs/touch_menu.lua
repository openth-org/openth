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

--! The finger menu: the menu bar's menus (dialogs/menu.lua) on the whole
--! screen in rows a finger can hit, for a touch screen (the touch bar's Menu
--! button, dialogs/touch_bar.lua). The menu bar's rows are 14 pixels high at
--! the UI scale, two millimetres on a phone (Jan, 2026-12-20: "The top menu
--! is hard to access"). A row opens a menu, ticks a choice or runs its item;
--! the arrow at the top goes back, the cross closes it, and the arrows beside
--! the title turn the page when a menu has more rows than fit.
class "UITouchMenu" (Window)

---@class UITouchMenu: Window
---@operator call: UITouchMenu
local UITouchMenu = _G["UITouchMenu"] ---@type UITouchMenu

-- The green of OpenTH's own main menu (dialogs/resizables/main_menu.lua,
-- Argus's design; Jan, 2026-12-20: "the green color ... just the main menu").
local col = {
  back = {58, 92, 52},
  row = {107, 158, 97},
  row_light = {150, 196, 138},
  row_dark = {54, 86, 48},
  pressed = {200, 170, 60},
  icon = {255, 255, 255},
  ticked = {255, 220, 80}, -- (yellow: a green tick would vanish on green)
}

UITouchMenu.COLOURS = col -- (also the main menu's, touch_start_menu.lua)

--! A colour with alpha (0-255) for drawRect, which blends it: packed as the
--! engine packs colours, blue in the high byte and red in the low byte
--! (palette::pack_argb, th_gfx_sdl.h; mapRGB has no alpha).
function UITouchMenu.glass(r, g, b, alpha)
  return ((alpha * 256 + b) * 256 + g) * 256 + r
end

function UITouchMenu:UITouchMenu(ui)
  self:Window()
  self.ui = ui
  self.apply_ui_scale = false -- (all in screen pixels)
  self.on_top = true
  self.x, self.y = 0, 0
  self.esc_closes = true
  self.colours = {}
  for name, c in pairs(col) do
    self.colours[name] = TheApp.video:mapRGB(c[1], c[2], c[3])
  end
  -- The menus open, the first the menu bar's own list of menus.
  self.path = {}
  self.page = 1
  self:layout()
  ui:playSound("selectx.wav")
end

--! Rows and text sized to the screen: about seven rows high.
function UITouchMenu:layout()
  local w, h = TheApp.video:getRenderSize()
  self.width, self.height = w, h
  -- Android: the phone's status bar (clock, battery) may cover the top of
  -- the game; everything starts below it (Jan, 2026-12-21: "the OpenTH text
  -- is covered over ... could you move it lower?"). The band behind the
  -- header fills that strip.
  self.top = UITouchMenu.topInset(h)
  h = h - self.top
  self.pad = math.max(4, math.floor(h / 60))
  -- (BUTTON SIZE: bigger rows, fewer on the screen.)
  local k = cth_require("touch").scale()
  self.row_h = math.max(40, math.floor((h - self.pad) / 7 * k))
  self.max_cols = w >= h * 1.3 and 2 or 1
  self.cols = self.max_cols
  self.rows = math.max(1, math.floor((h - self.row_h - self.pad) / self.row_h))
  -- Text about a third of a row high (Font01V is about 8 pixels a scale).
  local s = TheApp.gfx:getUIScale()
  local mul = math.max(1, math.floor(self.row_h * 0.3 / (8 * s) + 0.5))
  if mul ~= self.font_mul then
    self.font_mul = mul
    self.font = TheApp.gfx:loadFontAndSpriteTable("QData", "Font01V", nil, nil,
        {apply_ui_scale = true, scale_mul = mul, ttf_shadow = true}, false)
  end
end

--! Room left at the top for the phone's status bar: on Android, about a
--! status bar's height (24 dp is about 6% of a phone's shorter side);
--! nothing elsewhere. (The engine does not tell Lua the real inset.)
function UITouchMenu.topInset(h)
  if not UITouchMenu.onAndroid() and not UITouchMenu.force_top_inset then return 0 end
  return math.floor(h * 0.065)
end

--! Whether the game runs on Android (a phone or tablet).
function UITouchMenu.onAndroid()
  local ok, TH = pcall(require, "TH")
  return ok and type(TH) == "table" and TH.GetCompileOptions and
      TH.GetCompileOptions().os == "android" or false
end

function UITouchMenu:onChangeResolution()
  self:layout()
end

--! A row's text: the plain text of a localised string, without its hotkey
--! ("(SHIFT+L)": a phone has no keys) and the spaces around it.
local function tidy(text)
  text = tostring(text or ""):gsub("^<LocalisedString> Current value:", "")
  text = text:gsub("%([%u%d%+%-_ ]+%)", "")
  return (text:gsub("^%s+", ""):gsub("%s+$", ""):gsub("%s%s%s+", "  "))
end
UITouchMenu.tidy = tidy

--! The Options menu with its Game speed row first: what a player wants most
--! often (Jan, 2026-12-21). Other menus are as on the menu bar.
local function speedFirst(items)
  local speed = tostring(_S.menu_options.game_speed)
  for i, item in ipairs(items) do
    if i > 1 and item.submenu and tostring(item.title) == speed then
      local list = {item}
      for j, other in ipairs(items) do
        if j ~= i then list[#list + 1] = other end
      end
      return list
    end
  end
  return items
end
UITouchMenu.speedFirst = speedFirst

--! The rows shown: the menu bar's menus, or the open menu's items. (Two
--! columns on a wide screen, one when a row's text would not fit in half.)
function UITouchMenu:entries()
  local open = self.path[#self.path]
  local list, menu
  if open then
    list, menu = speedFirst(open.menu.items), open.menu
  else
    list = {}
    local bar = self.ui.menu_bar
    for _, m in ipairs(bar and bar.menus or {}) do
      list[#list + 1] = {title = m.title, submenu = m.menu}
    end
    self.size_menu = self.size_menu or UITouchMenu.sizeMenu()
    list[#list + 1] = {title = _S.touch_controls.size, submenu = self.size_menu}
  end
  self.cols = self.max_cols
  if self.cols > 1 then
    local pad = self.pad
    local half = math.floor((self.width - pad * 3) / 2) - self.row_h - pad * 2
    for _, item in ipairs(list) do
      if self.font:sizeOf(tidy(item.title)) > half then
        self.cols = 1
        break
      end
    end
  end
  return list, menu
end

function UITouchMenu:title()
  local open = self.path[#self.path]
  return open and tidy(open.title) or tidy(_S.touch_controls.menu)
end

function UITouchMenu:pages()
  local items = self:entries() -- (and self.cols)
  return math.max(1, math.ceil(#items / (self.rows * self.cols)))
end

--! Where row `i` of this page is: x, y, w, h (screen pixels).
function UITouchMenu:rowRect(i)
  local pad = self.pad
  local col_w = math.floor((self.width - pad * (self.cols + 1)) / self.cols)
  local c = math.floor((i - 1) / self.rows)
  local r = (i - 1) % self.rows
  return pad + c * (col_w + pad), (self.top or 0) + self.row_h + r * self.row_h, col_w, self.row_h - pad
end

--! The header's square buttons: back (left), close (right), page arrows.
function UITouchMenu:headerButtons()
  local pad, size = self.pad, self.row_h - self.pad * 2
  local top = (self.top or 0) + pad
  local out = {}
  if #self.path > 0 then
    out[#out + 1] = {kind = "back", x = pad, y = top, w = size * 1.5, h = size}
  end
  out[#out + 1] = {kind = "close", x = self.width - pad - size * 1.5, y = top, w = size * 1.5, h = size}
  if self:pages() > 1 then
    local right = self.width - pad * 2 - size * 1.5
    out[#out + 1] = {kind = "next", x = right - size * 1.5, y = top, w = size * 1.5, h = size}
    out[#out + 1] = {kind = "prev", x = right - size * 3 - pad, y = top, w = size * 1.5, h = size}
  end
  return out
end

function UITouchMenu:hitTest(x, y)
  return true -- (the whole screen: no tap goes to the map below)
end

--! What is at (x, y): a header button {kind=...}, or the index of an item.
function UITouchMenu:hitAt(x, y)
  local items = self:entries()
  for _, b in ipairs(self:headerButtons()) do
    if b.x <= x and x < b.x + b.w and b.y <= y and y < b.y + b.h then return b end
  end
  local per = self.rows * self.cols
  for i = 1, per do
    local index = (self.page - 1) * per + i
    if not items[index] then break end
    local rx, ry, rw, rh = self:rowRect(i)
    if rx <= x and x < rx + rw and ry <= y and y < ry + rh then return index end
  end
  return nil
end

function UITouchMenu:onMouseDown(button, x, y)
  self.pressed = button == "left" and self:hitAt(x, y) or nil
  return true
end

function UITouchMenu:onMouseMove(x, y, dx, dy)
  return false
end

function UITouchMenu:onMouseUp(button, x, y)
  local pressed = self.pressed
  self.pressed = nil
  if button == "right" then
    self:goBack()
    return true
  end
  if button ~= "left" or pressed == nil then return true end
  local hit = self:hitAt(x, y)
  if hit ~= pressed and not (type(hit) == "table" and type(pressed) == "table" and hit.kind == pressed.kind) then
    return true
  end
  if type(hit) == "table" then
    if hit.kind == "back" then self:goBack()
    elseif hit.kind == "close" then self:close()
    elseif hit.kind == "next" then self.page = self.page % self:pages() + 1
    elseif hit.kind == "prev" then self.page = (self.page - 2) % self:pages() + 1
    end
    self.ui:playSound("selectx.wav")
    return true
  end
  local items, menu = self:entries()
  local item = items[hit]
  self.ui:playSound("selectx.wav")
  if item.submenu then
    self.path[#self.path + 1] = {title = item.title, menu = item.submenu}
    self.page = 1
  elseif item.is_check_item then
    -- (Stays open: the tick shows what was chosen.)
    UIMenuBar.activateItem(menu, item)
  else
    -- (Closed first: the window the item opens comes on top. The main
    -- menu stays: the window it opens closes it, an error leaves it.)
    if not self.keep_open then self:close() end
    UIMenuBar.activateItem(menu, item)
  end
  return true
end

function UITouchMenu:goBack()
  if #self.path == 0 then
    self:close()
  else
    self.path[#self.path] = nil
    self.page = 1
  end
end

--! A bevelled box: lighter top and left edges, darker bottom and right.
function UITouchMenu:drawBox(canvas, x, y, w, h, face)
  local c = self.colours
  local e = math.max(2, math.floor(self.pad / 2))
  canvas:drawRect(c.row_dark, x, y, w, h)
  canvas:drawRect(c.row_light, x, y, w - e, h - e)
  canvas:drawRect(face, x + e, y + e, w - e * 2, h - e * 2)
end

local function draw_icon(canvas, c, kind, x, y, w, h)
  local t = math.max(3, math.floor(h / 10))
  local cx, cy = x + math.floor(w / 2), y + math.floor(h / 2)
  local n = math.floor(h * 0.3)
  if kind == "close" then
    for i = -n, n, math.max(1, math.floor(t / 2)) do
      canvas:drawRect(c, cx + i - math.floor(t / 2), cy + i - math.floor(t / 2), t, t)
      canvas:drawRect(c, cx + i - math.floor(t / 2), cy - i - math.floor(t / 2), t, t)
    end
  else
    -- An arrow head: left for back and the previous page, right for the next.
    local dir = (kind == "next" or kind == "more") and 1 or -1
    for i = 0, n, math.max(1, math.floor(t / 2)) do
      local ax = cx - dir * math.floor(n / 2) + dir * i
      canvas:drawRect(c, ax - math.floor(t / 2), cy - (n - i) - math.floor(t / 2), t, t)
      canvas:drawRect(c, ax - math.floor(t / 2), cy + (n - i) - math.floor(t / 2), t, t)
    end
  end
end

function UITouchMenu:draw(canvas, x, y)
  local c = self.colours
  local pad = self.pad
  -- (The main menu for fingers lets its picture show: touch_start_menu.lua.)
  if not self.see_through then canvas:drawRect(c.back, x, y, self.width, self.height) end
  local items = self:entries()
  -- The header: the menu's name, and its buttons.
  local buttons = self:headerButtons()
  local left = pad
  for _, b in ipairs(buttons) do
    local face = (type(self.pressed) == "table" and self.pressed.kind == b.kind) and c.pressed or c.row
    self:drawBox(canvas, x + b.x, y + b.y, b.w, b.h, face)
    draw_icon(canvas, c.icon, b.kind, x + b.x, y + b.y, b.w, b.h)
    if b.kind == "back" then left = b.x + b.w + pad end
  end
  local title = self:title()
  self.font:draw(canvas, title, x + left + pad, y + (self.top or 0) + pad, 0, self.row_h - pad * 2)
  if self:pages() > 1 then
    -- (A dot a page, the page shown filled: the font has no slash.)
    local dot = math.floor(self.row_h / 6)
    local dx = x + left + pad * 3 + self.font:sizeOf(title)
    local dy = y + (self.top or 0) + math.floor((self.row_h - dot) / 2)
    for p = 1, self:pages() do
      canvas:drawRect(c.icon, dx, dy, dot, dot)
      if p ~= self.page then
        local t = math.max(2, math.floor(dot / 5))
        canvas:drawRect(c.back, dx + t, dy + t, dot - t * 2, dot - t * 2)
      end
      dx = dx + dot * 2
    end
  end
  -- The rows.
  local per = self.rows * self.cols
  for i = 1, per do
    local index = (self.page - 1) * per + i
    local item = items[index]
    if not item then break end
    local rx, ry, rw, rh = self:rowRect(i)
    rx, ry = x + rx, y + ry
    self:drawBox(canvas, rx, ry, rw, rh, self.pressed == index and c.pressed or c.row)
    local mark = rh -- (the right end: a tick box, or the arrow of a menu)
    self.font:draw(canvas, tidy(item.title), rx + pad * 2, ry, 0, rh, "left")
    if item.submenu then
      draw_icon(canvas, c.icon, "more", rx + rw - mark, ry, mark, rh)
    elseif item.is_check_item then
      if item.condition then item.checked = item.condition() end
      local box = math.floor(rh * 0.5)
      local bx, by = rx + rw - mark + math.floor((mark - box) / 2), ry + math.floor((rh - box) / 2)
      local t = math.max(3, math.floor(box / 8))
      canvas:drawRect(c.icon, bx, by, box, box)
      canvas:drawRect(c.row_dark, bx + t, by + t, box - t * 2, box - t * 2)
      if item.checked then
        canvas:drawRect(c.ticked, bx + t * 2, by + t * 2, box - t * 4, box - t * 4)
      end
    end
  end
end

-- BUTTON SIZE: the touch controls bigger or smaller (touch.lua).
local --[[persistable: touch_menu_set_size]] function set_size(item)
  local app = TheApp
  app.config.touch_size = item.touch_size
  app:saveConfig()
  local ui = app.ui
  local finger_menu = ui:getWindow(UITouchMenu)
  if finger_menu then finger_menu:layout() end
  local start = rawget(_G, "UITouchStartMenu")
  local start_menu = start and ui:getWindow(start)
  if start_menu then start_menu:layout() end
  local bar = rawget(_G, "UITouchBar")
  if bar then bar.remake(ui) end
  -- (A rotate button open while objects are placed: made again too.)
  local rotate = rawget(_G, "UITouchRotate")
  local open = rotate and ui:getWindow(rotate)
  if open and open.place_window then
    local place_window = open.place_window
    rotate.closeFor(place_window)
    rotate.open(place_window)
  end
  if finger_menu then ui:sendToTop(finger_menu) end
end

function UITouchMenu.sizeMenu()
  local menu = UIMenu()
  local now = tonumber(TheApp.config.touch_size) or 100
  for _, size in ipairs(cth_require("touch").SIZES) do
    menu:appendCheckItem(("%d%%"):format(size), size == now, set_size, "touch_size")
    menu.items[#menu.items].touch_size = size
  end
  return menu
end

--! Opens the finger menu (the touch bar's Menu button), or closes it.
function UITouchMenu.toggle(ui)
  local open = ui:getWindow(UITouchMenu)
  if open then
    open:close()
  else
    ui:addWindow(UITouchMenu(ui))
  end
end

return UITouchMenu
