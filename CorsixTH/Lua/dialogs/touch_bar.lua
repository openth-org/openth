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

--! Touch bar: on a touch screen (touch.lua) the top menu only comes down when
--! the mouse nears the screen's top edge and chat opens with a key, neither of
--! which a finger has (Jan, 2026-12-19, first game on his phone). Two buttons
--! at the left edge: Menu opens the finger menu (dialogs/touch_menu.lua: the
--! menu bar's rows were too small for a finger, Jan 2026-12-20), Chat
--! (multiplayer) opens the chat line and so the phone's keyboard.
-- Its own require: dialogs/ loads in the folder's order, which on Linux
-- (the server's referee and bots) may come before dialogs/resizable.lua.
local UIResizable = cth_require("dialogs.resizable")

class "UITouchBar" (UIResizable)

---@class UITouchBar: UIResizable
---@operator call: UITouchBar
local UITouchBar = _G["UITouchBar"] ---@type UITouchBar

local Touch = cth_require("touch")
local col_button = Touch.colours.button
local col_icon = Touch.colours.icon


-- Three bars (menu) or a speech bubble (chat), drawn in squares so that no
-- font or picture is needed.
local --[[persistable: touch_bar_draw_icon]] function draw_icon(panel, canvas, x, y)
  local s = TheApp.gfx:getUIScale()
  local c = panel.window.icon_colour
  local function rect(rx, ry, rw, rh)
    canvas:drawRect(c, x + (panel.x + rx) * s, y + (panel.y + ry) * s, rw * s, rh * s)
  end
  local w = panel.w
  if panel.icon == "menu" then
    local bar = math.floor(w * 0.6)
    local thick = math.max(2, math.floor(w / 10))
    local left = math.floor((w - bar) / 2)
    for i = -1, 1 do
      rect(left, math.floor(w / 2 - thick / 2) + i * thick * 2, bar, thick)
    end
  else
    local bw, bh = math.floor(w * 0.64), math.floor(w * 0.4)
    local left, top = math.floor((w - bw) / 2), math.floor(w * 0.22)
    local t = math.max(2, math.floor(w / 16))
    rect(left, top, bw, t)
    rect(left, top + bh - t, bw, t)
    rect(left, top, t, bh)
    rect(left + bw - t, top, t, bh)
    for i = 0, 2 do -- the tail
      rect(left + math.floor(bw * 0.25) + i * t, top + bh + i * t, t * (3 - i), t)
    end
  end
end

function UITouchBar:UITouchBar(ui)
  local sizes = Touch.buttonSizes()
  local button, gap, margin = sizes.button, sizes.gap, sizes.margin
  local count = TheApp.mp_session and 2 or 1
  local width = margin * 2 + button
  local height = margin * 2 + button * count + gap * (count - 1)
  self:UIResizable(ui, width, height, Touch.colours.frame, true)
  self.ui = ui
  self.resizable = false
  Touch.frameWindow(self, width, height, sizes)
  self.icon_colour = TheApp.video:mapRGB(col_icon.red, col_icon.green, col_icon.blue)
  local icons = {"menu", "chat"}
  for i = 1, count do
    local y = margin + (i - 1) * (button + gap)
    local btn = self:addBevelPanel(margin, y, button, button, col_button)
      :makeButton(0, 0, button, button, nil, self.onTouchButton)
    btn.icon = icons[i]
    local face = self:addBevelPanel(margin, y, button, button, col_button)
    face.icon = icons[i]
    face.custom_draw = draw_icon
  end
  self:setDefaultPosition(4, 0.2)
  self.on_top = true -- (above an objects window or a room editor: Touch.onTouchWindow)
end

function UITouchBar:getSavedWindowPositionName()
  return "touch_bar"
end

function UITouchBar:onTouchButton(_, btn)
  if btn.icon == "menu" then
    local finger_menu = rawget(_G, "UITouchMenu")
    if finger_menu then
      finger_menu.toggle(self.ui)
    elseif self.ui.menu_bar then
      self.ui.menu_bar:appear()
    end
  else
    local chat = self.ui:getWindow(_G["UIMultiplayerChat"])
    if not chat then return end
    chat:openInput()
    -- (openInput drops the chat key's letter; a button typed no letter)
    local input = self.ui:getWindow(_G["UIMultiplayerChatInput"])
    if input then input.box.skip_key_text = nil end
  end
end

--! Made again at another size (the finger menu's BUTTON SIZE).
function UITouchBar.remake(ui)
  local bar = ui:getWindow(UITouchBar)
  if bar then bar:close() end
  UITouchBar.ensure(ui)
end

--! Opens the bar in a game on a touch screen, once (touch.lua). The first
--! game ever on one, the adviser says how the fingers work (Jan, 2026-12-20:
--! "I don't know how to move to another part of the map").
function UITouchBar.ensure(ui)
  if not ui or not ui.app.world or not ui.menu_bar then return end
  -- (Before the bar: a saved game brings its bar along.)
  UITouchBar.hintOnce(ui)
  local bar = ui:getWindow(UITouchBar)
  -- (A bar saved with the older picture frame is made again.)
  if bar and bar.border_sprites then
    bar:close()
    bar = nil
  end
  if bar then
    -- (A bar from a saved game of the build before: below other windows.)
    if not bar.on_top then Touch.keepOnTop(ui, bar) end
    return
  end
  ui:addWindow(UITouchBar(ui))
end

function UITouchBar.hintOnce(ui)
  local config = ui.app.config
  if config.touch_hint ~= false and ui.adviser and not config.adviser_disabled then
    ui.adviser:say({text = _S.touch_controls.hint, priority = 10, longer = 3})
    config.touch_hint = false
    ui.app:saveConfig()
  end
end

return UITouchBar
