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

--! The main menu for fingers: on a touch screen, when the professor's chart
--! is off, the list of buttons (main_menu.lua, 36 units high: about four
--! millimetres on a phone) becomes the finger menu's whole-screen rows
--! (dialogs/touch_menu.lua; Jan, 2026-12-21: "the main menu ... is tiny for
--! the fingers"). Multiplayer opens the lobby; Single player is a menu of
--! its own (campaign, scenarios, continue, load, map editor). The windows
--! these open are UIMainMenu's, as from the list; they close this menu (the
--! "main menu" modal class) and their Back opens it again (UI:openMainMenu).
local UIMainMenu = cth_require("dialogs.resizables.main_menu")
local UITouchMenu = cth_require("dialogs.touch_menu")

class "UITouchStartMenu" (UIMainMenu)

---@class UITouchStartMenu: UIMainMenu
---@operator call: UITouchStartMenu
local UITouchStartMenu = _G["UITouchStartMenu"] ---@type UITouchStartMenu

-- The finger menu's layout, drawing and taps (a UIMainMenu, not a
-- UITouchMenu: App:idle and the lobby's return find the main menu by class).
for _, name in ipairs({"onChangeResolution", "pages", "rowRect", "headerButtons",
    "hitTest", "hitAt", "onMouseDown", "onMouseUp"}) do
  UITouchStartMenu[name] = UITouchMenu[name]
end

--! Whether the main menu is this one: a touch screen (a finger has touched
--! it, or Android), not the professor's, and the touch controls on.
function UITouchStartMenu.wanted(app)
  if app.config and app.config.touch_controls == false then return false end
  if app.touch_seen then return true end
  local ok, TH = pcall(require, "TH")
  return ok and type(TH) == "table" and TH.GetCompileOptions and TH.GetCompileOptions().os == "android" or false
end

function UITouchStartMenu:UITouchStartMenu(ui)
  self:Window()
  local app = ui.app
  self.ui = ui
  self.apply_ui_scale = false -- (all in screen pixels, as the finger menu)
  self.draggable = false
  self.esc_closes = false
  self.modal_class = "main menu"
  self.keep_open = true -- (a row's window closes it: see above)
  self.tips_when_asked = true -- (a row opens the tips; App:loadMainMenu)
  self.x, self.y = 0, 0
  self.default_button_sound = "selectx.wav"
  self.release_string = app:getOpenTHVersion()
  self.colours = {}
  self.glass = {} -- (the same, see-through, over the menu's picture)
  for name, c in pairs(UITouchMenu.COLOURS) do
    self.colours[name] = app.video:mapRGB(c[1], c[2], c[3])
    local alpha = (name == "icon" or name == "ticked") and 255 or 238
    self.glass[name] = UITouchMenu.glass(c[1], c[2], c[3], alpha)
  end
  self.solid = self.colours
  self.path = {}
  self.page = 1
  self.root = self:_menus()
  self:layout()
end

--! The rows: the top menu, with Single player and Button size under it.
function UITouchStartMenu:_menus()
  local function call(name)
    return function() self[name](self) end
  end
  local single = UIMenu()
  single:appendItem(_S.main_menu.continue, call("buttonContinueGame"))
  single:appendItem(_S.main_menu.new_game, call("buttonNewGame"))
  single:appendItem(_S.main_menu.custom_campaign, call("buttonCustomCampaign"))
  single:appendItem(_S.main_menu.custom_level, call("buttonCustomGame"))
  single:appendItem(_S.main_menu.load_game, call("buttonLoadGame"))
  -- (Not on a phone: the map editor is a desktop tool, its buttons a few
  -- pixels; Jan, 2026-12-21: "Not sure if it is realistic to support it".)
  if not UITouchMenu.onAndroid() then
    single:appendItem(_S.main_menu.map_edit, call("buttonMapEdit"))
  end
  local root = UIMenu()
  root:appendItem(_S.main_menu.multiplayer, call("buttonMultiplayer"))
  root:appendMenu(_S.touch_controls.single_player, single)
  root:appendItem(_S.main_menu.options, call("buttonOptions"))
  root:appendMenu(_S.touch_controls.size_menu, UITouchMenu.sizeMenu())
  root:appendItem(_S.main_menu.tips, call("buttonTips"))
  root:appendItem(_S.main_menu.discord, call("buttonDiscord"))
  root:appendItem(_S.main_menu.exit, call("buttonExit"))
  return root
end

function UITouchStartMenu:layout()
  UITouchMenu.layout(self)
  self.rows_fit = self.rows
end

--! The rows, shared out evenly between the columns when they fit one page
--! (seven rows: four and three, not six and one).
function UITouchStartMenu:entries()
  local open = self.path[#self.path]
  local menu = open and open.menu or self.root
  local list = menu.items
  self.cols = self.max_cols
  self.rows = self.rows_fit or self.rows
  if self.cols > 1 then
    local pad = self.pad
    local half = math.floor((self.width - pad * 3) / 2) - self.row_h - pad * 2
    for _, item in ipairs(list) do
      if self.font:sizeOf(UITouchMenu.tidy(item.title)) > half then
        self.cols = 1
        break
      end
    end
  end
  if #list <= self.rows * self.cols then
    self.rows = math.max(1, math.ceil(#list / self.cols))
  end
  return list, menu
end

function UITouchStartMenu:title()
  local open = self.path[#self.path]
  if open then return UITouchMenu.tidy(open.title) end
  return "OpenTH " .. tostring(self.release_string or "")
end

--! No cross: the main menu stays; back only from Single player.
function UITouchStartMenu:headerButtons()
  local out = {}
  for _, b in ipairs(UITouchMenu.headerButtons(self)) do
    if b.kind ~= "close" then out[#out + 1] = b end
  end
  return out
end

--! Over the main menu's picture (UI:setMenuBackground, as behind the list
--! of buttons; Jan, 2026-12-21: "the background image that we have on the
--! desktop") when there is one: the rows see-through, the picture in the
--! gaps, a band behind the header so that it reads.
function UITouchStartMenu:draw(canvas, x, y)
  self.see_through = self.ui.background and true or false
  self.colours = self.see_through and self.glass or self.solid
  if self.see_through then
    canvas:drawRect(self.glass.back, x, y, self.width, (self.top or 0) + self.row_h - self.pad)
  end
  return UITouchMenu.draw(self, canvas, x, y)
end

--! A bevelled box, as the finger menu's, its edges side by side rather than
--! drawn over each other (see-through colours would add up).
function UITouchStartMenu:drawBox(canvas, x, y, w, h, face)
  if not self.see_through then return UITouchMenu.drawBox(self, canvas, x, y, w, h, face) end
  local c = self.colours
  local e = math.max(2, math.floor(self.pad / 2))
  canvas:drawRect(c.row_light, x, y, w - e, e)
  canvas:drawRect(c.row_light, x, y + e, e, h - e * 2)
  canvas:drawRect(c.row_dark, x + w - e, y, e, h)
  canvas:drawRect(c.row_dark, x, y + h - e, w - e, e)
  canvas:drawRect(face, x + e, y + e, w - e * 2, h - e * 2)
end

function UITouchStartMenu:goBack()
  if #self.path > 0 then
    self.path[#self.path] = nil
    self.page = 1
  end
end

function UITouchStartMenu:onMouseMove(x, y, dx, dy)
  TheApp:resetIdle()
  return false
end

function UITouchStartMenu:buttonTips()
  local tips = self.ui:getWindow(UITipOfTheDay)
  if tips and tips.touch_tip then
    -- (Behind its "?": shown over the screen.)
    tips.touch_tip:setOpen(true)
  elseif tips then
    tips:close()
  else
    self.ui:addWindow(UITipOfTheDay(self.ui))
  end
end

return UITouchStartMenu
