--[[ Copyright (c) 2010-2014 Manuel "Roujin" Wolf, Edvin "Lego3" Linge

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

local UIConfirmDialog = cth_require("dialogs.confirm_dialog")
local UIInformation = cth_require("dialogs.information")
local UIResizable = cth_require("dialogs.resizable")
local TreeControl = cth_require("dialogs.tree_ctrl")
local FileTreeNode = TreeControl.FileTreeNode

--! Class for main menu window.
class "UIMainMenu" (UIResizable)

---@class UIMainMenu: UIResizable
---@operator call: UIMainMenu
local UIMainMenu = _G["UIMainMenu"] ---@type UIMainMenu

-- Green, to go with the background (Argus's design, 2026-11-26).
local col_bg = {
  red = 107,
  green = 158,
  blue = 97,
}

local label_ttf_col = { -- slightly translucent
  red = 255,
  green = 255,
  blue = 255,
  alpha = 192,
}

-- 36 + 8: nine buttons (with Multiplayer) and the version lines fit in a
-- 640x480 screen, the smallest the UI scale leaves.
local menu_item_height = 36
local menu_item_spacing = 8

function UIMainMenu:UIMainMenu(ui)

  -- First define all menu entries with a label, a callback and a tooltip.
  -- That way we can call the UIResizable constructor with a good height argument.
  local menu_items = {
    {_S.main_menu.new_game,        self.buttonNewGame,        _S.tooltip.main_menu.new_game},
    {_S.main_menu.custom_campaign, self.buttonCustomCampaign, _S.tooltip.main_menu.custom_campaign},
    {_S.main_menu.custom_level,    self.buttonCustomGame,     _S.tooltip.main_menu.custom_level},
    {_S.main_menu.multiplayer,     self.buttonMultiplayer,    _S.tooltip.main_menu.multiplayer},
    {_S.main_menu.continue,        self.buttonContinueGame,   _S.tooltip.main_menu.continue},
    {_S.main_menu.load_game,       self.buttonLoadGame,       _S.tooltip.main_menu.load_game},
    {_S.main_menu.options,         self.buttonOptions,        _S.tooltip.main_menu.options},
    {_S.main_menu.map_edit,        self.buttonMapEdit,        _S.tooltip.main_menu.map_edit},
    {_S.main_menu.exit,            self.buttonExit,           _S.tooltip.main_menu.exit}
  }
  self.no_menu_entries = #menu_items

  --! Work out the size of non-false items in array
  --!param items (list) what is to be checked
  --!return calculated size
  local function computeSize(items)
    local size = 0
    for _, item in pairs(items) do
      size = item and (size + 1) or size
    end
    return size
  end

  -- Work out the menu's height, giving extra space for the version information
  local line_height = 15
  local top_padding = 20
  -- OpenTH's number (1.6.0); CorsixTH's release string is in the console and error reports.
  local release_string = TheApp:getOpenTHVersion()
  local num_lines = computeSize({TheApp:isUpdateCheckDisabledByConfig(), TheApp.config.debug, release_string}) -- see UIMainMenu:draw for how these are used
  local bottom_text_height = (line_height * num_lines)
  self.height = top_padding + ((menu_item_height + menu_item_spacing) * #menu_items) + bottom_text_height

  self:UIResizable(ui, 200, self.height, col_bg)

  self.esc_closes = false
  self.modal_class = "main menu"
  self.on_top = true
  self:setDefaultPosition(0.5, 0.25)

  -- The main menu also shows the version number of the player's copy of the game.
  self.label_font = TheApp.gfx:loadFontAndSpriteTable("QData", "Font01V", nil, nil, {ttf_color = label_ttf_col, apply_ui_scale = true})
  self.release_string = release_string

  -- individual buttons
  self.default_button_sound = "selectx.wav"

  local next_y = 20
  for i, item in ipairs(menu_items) do
    if i == #menu_items then
      -- The last row: OpenTH's Discord next to Exit (a tenth row would not
      -- fit a 640x480 screen; 64 wide for "DISCORD" in the menu font).
      self:addMenuItem(_S.main_menu.discord, self.buttonDiscord, _S.tooltip.main_menu.discord,
          next_y, 20, 64, UIMainMenu.DISCORD_COLOUR)
      next_y = self:addMenuItem(item[1], item[2], item[3], next_y, 92, 88)
    else
      next_y = self:addMenuItem(item[1], item[2], item[3], next_y)
    end
  end
end

--! Adds a single menu item to the main menu.
--!param label (string) The (localized) label to use for the new button.
--!param callback (function) Function to call when the user clicks the button.
--!param tooltip (string) Text to show when the player hovers over the button.
--!param y_pos (integer) Y-position from where to add the menu item.
--!param x (integer) Optional x-position (default 20, the full row).
--!param w (integer) Optional width (default 160, the full row).
--!param colour (table) Optional background colour (default the menu's).
--!return (integer) Y-position below which more items can be added.
--        This function has added a menu item between y_pos and the return value.
function UIMainMenu:addMenuItem(label, callback, tooltip, y_pos, x, w, colour)
  x, w = x or 20, w or 160
  self:addBevelPanel(x, y_pos, w, menu_item_height, colour or col_bg)
      :setLabel(label):makeButton(0, 0, w, menu_item_height, nil, callback)
      :setTooltip(tooltip)
  return y_pos + menu_item_height + menu_item_spacing
end

function UIMainMenu:getSavedWindowPositionName()
  return "main_menu_group"
end

function UIMainMenu:draw(canvas, x, y)
  UIResizable.draw(self, canvas, x, y)
  local s = TheApp.gfx:getUIScale()
  x, y = self.x * s + x, self.y * s + y

  -- The following strings are drawn in reverse order
  local ly = y + self.height * s - (15 * s)
  -- Move the version string up a bit if showing check for updates disabled warning.
  if TheApp:isUpdateCheckDisabledByConfig() then
    self.label_font:draw(canvas, _S.main_menu.updates_off, x + 5 * s, ly, 190, 0, "right")
    ly = ly - (15 * s)
  end
  -- Move if also showing the savegame version.
  if TheApp.config.debug then
    self.label_font:draw(canvas, _S.main_menu.savegame_version .. TheApp.savegame_version, x + 5 * s, ly, 190, 0, "right")
    ly = ly - (15 * s)
  end
  self.label_font:draw(canvas, _S.main_menu.version .. self.release_string, x + 5 * s, ly, 190, 0, "right")
end

function UIMainMenu:onTick()
  TheApp:idle()
end

function UIMainMenu:onMouseMove(x, y, dx, dy)
  TheApp:resetIdle()
  UIResizable.onMouseMove(self, x, y, dx, dy)
end

function UIMainMenu:buttonNewGame()
  local UINewGame = cth_require("dialogs.resizables.new_game")
  local window = UINewGame(self.ui)
  self.ui:addWindow(window)
end

function UIMainMenu:buttonCustomCampaign()
  if TheApp.using_demo_files then
    self.ui:addWindow(UIInformation(self.ui, {_S.information.no_custom_game_in_demo}))
  else
    local UICustomCampaign = cth_require("dialogs.resizables.menu_list_dialogs.custom_campaign")
    local window = UICustomCampaign(self.ui)
    self.ui:addWindow(window)
  end
end

function UIMainMenu:buttonCustomGame()
  if TheApp.using_demo_files then
    self.ui:addWindow(UIInformation(self.ui, {_S.information.no_custom_game_in_demo}))
  else
    local UICustomGame = cth_require("dialogs.resizables.menu_list_dialogs.custom_game")
    local window = UICustomGame(self.ui)
    self.ui:addWindow(window)
  end
end

--! OpenTH's Discord server, opened in the web browser (from the main menu
--! and the multiplayer window).
UIMainMenu.DISCORD_URL = "https://openth.org/discord"
--! Discord's own blue, so the button is found at a glance.
UIMainMenu.DISCORD_COLOUR = {red = 88, green = 101, blue = 242}

function UIMainMenu:buttonDiscord()
  openURL(UIMainMenu.DISCORD_URL)
end

function UIMainMenu:buttonMultiplayer()
  self.ui:addWindow(UIMultiplayer(self.ui))
end

function UIMainMenu:buttonContinueGame()
  local most_recent_saved_game = FileTreeNode(self.ui.app.savegame_dir):getMostRecentlyModifiedChildFile(".%.sav$")
  if most_recent_saved_game then
    local path = most_recent_saved_game.path
    local app = self.ui.app
    self.ui:leaveMainMenu(function()
      local status, err = pcall(app.load, app, path)
      if not status then
        err = _S.errors.load_prefix .. err
        print(err)
        app.ui:addWindow(UIInformation(self.ui, {err}))
      end
    end)
  else
    local error = _S.errors.load_prefix .. _S.errors.no_games_to_contine
    print(error)
    self.ui.app.ui:addWindow(UIInformation(self.ui, {error}))
  end
end

function UIMainMenu:buttonLoadGame()
  local UILoadGame = cth_require("dialogs.resizables.file_browsers.load_game")
  local window = UILoadGame(self.ui, "menu")
  self.ui:addWindow(window)
end

function UIMainMenu:buttonOptions()
  local UIOptions = cth_require("dialogs.resizables.options")
  local window = UIOptions(self.ui, "menu")
  self.ui:addWindow(window)
end

function UIMainMenu:buttonMapEdit()
  local app = self.ui.app
  self.ui:leaveMainMenu(function() app:mapEdit() end)
end

function UIMainMenu:buttonExit()
  self.ui:addWindow(UIConfirmDialog(self.ui, false,
  _S.tooltip.main_menu.quit,
  --[[persistable:quit_confirm_dialog]]function()
  self.ui.app:exit()
  end
  ))
end

return UIMainMenu
