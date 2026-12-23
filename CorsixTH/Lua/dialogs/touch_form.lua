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

--[[ The menus before a game for fingers: on a touch screen the windows the
main menu opens (Settings, Graphics, Sound, Customise, Folders,
Accessibility, New game, Multiplayer...) are shown as the finger main menu is
(touch_start_menu.lua): whole-screen rows over the menu picture, the
window's name in the header and its Back as the arrow there (Jan,
2026-12-21: "re-working all the sub menus ... to be similar to the enlarged
main menu with the background").

The window itself stays as it is, hidden: this form reads its rows from the
window's own panels each frame (a row: the panels side by side in it, as
wide as the screen allows, in the same proportions) and a tap on a box
clicks that box's button, so every setting keeps working as with a mouse,
and a window that changes its labels shows the change. A list the window
opens (a dropdown: language, volume...) becomes rows of its own. ]]
local UITouchMenu = cth_require("dialogs.touch_menu")

class "UITouchForm" (Window)

---@class UITouchForm: Window
---@operator call: UITouchForm
local UITouchForm = _G["UITouchForm"] ---@type UITouchForm

--! The windows shown this way (on a touch screen, before a game).
UITouchForm.CLASSES = {
  "UIOptions", "UIGraphicSettings", "UISoundSettings", "UICustomise",
  "UIFolder", "UIAccessibility", "UINewGame", "UIWindowSize", "UIZoomSpeed",
  "UIScrollSpeed", "UIShiftScrollSpeed",
  -- Lists: custom levels and campaigns, saved games (a row an item).
  "UIMenuList", "UIFileBrowser",
  -- The lobby: connecting, the rooms, a room; a room's options; the level
  -- browser and a room's map.
  "UIMultiplayer", "UIMultiplayerRoomOptions", "UIMultiplayerLevels",
}

--! The game's windows shown this way in a game (Jan, 2026-12-21: rooms and
--! the furnishing's + and - too small for a finger): build a room, buy
--! furniture.
UITouchForm.IN_GAME = {"UIBuildRoom", "UIFurnishCorridor", "UISaveGame", "UILoadGame"}

--! Whether `window` is shown as a finger form: the touch controls on, a
--! touch screen (a finger seen, or Android), and a window of one of the
--! classes above (before a game) or of UITouchForm.IN_GAME (in a game).
function UITouchForm.wanted(ui, window)
  local app = ui.app
  if window.parent ~= ui or window.touch_form then return false end
  local start = rawget(_G, "UITouchStartMenu")
  if not start or not start.wanted(app) then return false end
  for _, name in ipairs(app.world and UITouchForm.IN_GAME or UITouchForm.CLASSES) do
    local cls = rawget(_G, name)
    if cls and class.is(window, cls) then return true end
  end
  return false
end

--! Shows `window` (just added to the UI) as a finger form, when wanted.
function UITouchForm.wrap(ui, window)
  if UITouchForm.wanted(ui, window) then
    ui:addWindow(UITouchForm(ui, window))
  end
end

function UITouchForm:UITouchForm(ui, dialog)
  self:Window()
  self.ui = ui
  self.dialog = dialog
  dialog.touch_form = self
  dialog.visible = false
  self.apply_ui_scale = false -- (all in screen pixels)
  self.on_top = true
  self.esc_closes = true
  self.draggable = false
  self.x, self.y = 0, 0
  local app = ui.app
  self.solid, self.glass = {}, {}
  for name, c in pairs(UITouchMenu.COLOURS) do
    self.solid[name] = app.video:mapRGB(c[1], c[2], c[3])
    local alpha = (name == "icon" or name == "ticked") and 255 or 238
    self.glass[name] = UITouchMenu.glass(c[1], c[2], c[3], alpha)
  end
  self.colours = self.solid
  self.label_back = app.video:mapRGB(40, 66, 36)
  self.label_glass = UITouchMenu.glass(40, 66, 36, 200)
  self.disabled_text = app.video:mapRGB(150, 160, 150)
  self.page = 1
  self.fonts = {}
  self:layout()
end

--! The finger menu's sizes (rows about a seventh of the screen high).
function UITouchForm:layout()
  local w, h = TheApp.video:getRenderSize()
  self.width, self.height = w, h
  self.top = UITouchMenu.topInset(h)
  h = h - self.top
  self.pad = math.max(4, math.floor(h / 60))
  local k = cth_require("touch").scale()
  self.row_h = math.max(40, math.floor((h - self.pad) / 7 * k))
  self.rows_fit = math.max(1, math.floor((h - self.row_h - self.pad) / self.row_h))
  local s = TheApp.gfx:getUIScale()
  self.font_mul = math.max(1, math.floor(self.row_h * 0.3 / (8 * s) + 0.5))
  self.font = self:fontOf(self.font_mul)
end

--! The menu font at `mul` times its size (made once).
function UITouchForm:fontOf(mul)
  local font = self.fonts[mul]
  if not font then
    font = TheApp.gfx:loadFontAndSpriteTable("QData", "Font01V", nil, nil,
        {apply_ui_scale = true, scale_mul = mul, ttf_shadow = true}, false)
    self.fonts[mul] = font
  end
  return font
end

function UITouchForm:onChangeResolution()
  self:layout()
end

local tidy = UITouchMenu.tidy

local function isList(window)
  return window.items and window.parent_button and not window.closed
end

--! The window shown: the window's own, or a window open inside it (the
--! lobby's room options), as the form's page while it is open.
function UITouchForm:current()
  local dialog = self.dialog
  for _, window in ipairs(dialog.windows or {}) do
    -- (A dialog: not a part of the window such as a saved games' tree.)
    local resizable = rawget(_G, "UIResizable")
    if not window.closed and not isList(window) and resizable and class.is(window, resizable)
        and window.visible ~= false then
      return window
    end
  end
  return dialog
end

--! The open list of the window (a dropdown), if any.
function UITouchForm:openList()
  for _, window in ipairs(self:current().windows or {}) do
    if isList(window) then return window end
  end
  return nil
end

--! The window's rows: {cells, y}; a cell {panel, button, textbox, text, x, w}.
--! The first row is the title when it is one label alone.
function UITouchForm:readRows()
  local dialog = self:current()
  local button_of, box_of = {}, {}
  for _, btn in ipairs(dialog.buttons or {}) do
    if btn.panel_for_sprite then button_of[btn.panel_for_sprite] = btn end
  end
  for _, box in ipairs(dialog.textboxes or {}) do
    if box.panel then box_of[box.panel] = box end
  end
  -- (A list's own rows are the form's list: UITouchForm:entries.)
  local skip = {}
  for _, panel in ipairs(dialog.item_panels or {}) do skip[panel] = true end
  local cells = {}
  for _, panel in ipairs(dialog.panels or {}) do
    local btn, box = button_of[panel], box_of[panel]
    local text = panel.label and tidy(box and box:shownText() or panel.label) or ""
    if btn and btn.is_toggle and text == "" and not panel.w and not skip[panel] then
      -- (A tick box with no text, as Free build's: On or Off.)
      text = tidy(btn.toggled and _S.options_window.option_on or _S.options_window.option_off)
    end
    local pw, ph = panel.w, panel.h
    if btn and not pw then pw, ph = btn.r - btn.x, btn.b - btn.y end
    local shown = panel.visible ~= false and (pw or 0) > 0 and (ph or 0) > 0
    -- (Back is the header's arrow.)
    local back = btn and not box and (dialog.buttonBack and btn.on_click == dialog.buttonBack
        or btn.on_click == dialog.close)
    -- (An empty box without text is a list's unused row: left out.)
    if shown and not back and not skip[panel] and (text ~= "" or box or (btn and not panel.w)) then
      cells[#cells + 1] = {panel = panel, button = btn, textbox = box, text = text,
        x = panel.x, y = panel.y, w = pw, h = ph}
    end
  end
  -- A row: the boxes whose middles are level with it (a label 20 high
  -- beside a button 40 high is in the button's row), left to right.
  table.sort(cells, function(a, b)
    local am, bm = a.y + a.h / 2, b.y + b.h / 2
    if am ~= bm then return am < bm end
    return a.x < b.x
  end)
  local rows = {}
  for _, cell in ipairs(cells) do
    local row = rows[#rows]
    local mid = cell.y + cell.h / 2
    if row and mid < row.bottom then
      row.cells[#row.cells + 1] = cell
      row.bottom = math.max(row.bottom, cell.y + cell.h)
    else
      rows[#rows + 1] = {y = cell.y, bottom = cell.y + cell.h, cells = {cell}}
    end
  end
  for _, row in ipairs(rows) do
    table.sort(row.cells, function(a, b) return a.x < b.x end)
  end
  local title
  local first = rows[1]
  if first and #first.cells == 1 and not first.cells[1].button and not first.cells[1].textbox then
    title = first.cells[1].text
    table.remove(rows, 1)
  end
  -- (A window may give its rows its own way: the lobby's rooms.)
  if dialog.touchFormRows then
    local own_title
    rows, own_title = dialog:touchFormRows(rows)
    if own_title then title = tidy(own_title) end
    for _, row in ipairs(rows) do
      for _, cell in ipairs(row.cells) do cell.text = tidy(cell.text) end
    end
  end
  return rows, title
end

--! What the form shows: {title, rows, list}, rows as {cells} with each
--! cell's place on the screen worked out for this page.
function UITouchForm:entries()
  local list = self:openList()
  if list then
    local rows = {}
    for i, item in ipairs(list.items) do
      rows[#rows + 1] = {cells = {{text = tidy(item.text), item = i, disabled = item.disabled,
        x = 0, w = 1}}}
    end
    local label = tidy(list.parent_button.panel_for_sprite.label)
    -- (The list's name: the label beside its button.)
    local rows_of = self:readRows()
    for _, row in ipairs(rows_of) do
      for i, cell in ipairs(row.cells) do
        if cell.button == list.parent_button and i > 1 then label = row.cells[i - 1].text end
      end
    end
    return {title = label, rows = rows, list = list}
  end
  local rows, title = self:readRows()
  -- Typing: only the box's row, at the top (the phone's keyboard covers the
  -- lower half of the screen); Enter or a tap on it ends the typing.
  for _, row in ipairs(rows) do
    for _, cell in ipairs(row.cells) do
      if cell.textbox and cell.textbox.active then
        return {title = title or "", rows = {row}, typing = true}
      end
    end
  end
  local dialog = self:current()
  local menu_list = rawget(_G, "UIMenuList")
  if menu_list and class.is(dialog, menu_list) then
    local chosen = self:chosenItem()
    if chosen then
      -- An item chosen: its name, what it says, and the window's buttons
      -- for it (load, free build).
      return {title = tidy(chosen.name), rows = rows, body = chosen.description or chosen.intro
          or dialog.chosen_level_description, detail = true}
    end
    local items = {}
    for i, item in ipairs(dialog.items or {}) do
      items[#items + 1] = {cells = {{text = tidy(item.name), pick = i, x = 0, w = 1}}}
    end
    return {title = title or "", rows = items}
  end
  local browser = rawget(_G, "UIFileBrowser")
  if browser and class.is(dialog, browser) and dialog.control then
    local root = dialog.control.tree_root
    local folder = self.folder or root
    local files = {}
    -- Saving: the name to type and Save (gold) first; a saved game below is
    -- a tap to save over it (Jan, 2026-12-21: "When I try saving the game,
    -- the menu is super small").
    local box = dialog.new_savegame_textbox
    if box then
      local shown = box:shownText()
      files[#files + 1] = {cells = {
        {panel = box.panel, textbox = box, text = tidy(shown ~= "" and shown or box.panel.label), x = 0, w = 3},
        {text = tidy(_S.save_game_window.save_button), x = 1, w = 1, primary = true,
          action = function() dialog:confirmName() end},
      }}
    end
    for _, node in ipairs(UITouchForm.filesIn(folder)) do
      -- (A saved game's name without its ".sav".)
      local name = tidy(node:getLabel())
      if not node:isDirectory() then name = name:gsub("%.%w+$", "") end
      local cells = {{text = name, node = node, x = 0, w = 3}}
      local stamp = not node:isDirectory() and node:getLastModification()
      if stamp then cells[2] = {text = os.date("%Y-%m-%d %H:%M", stamp), node = node, x = 1, w = 1} end
      files[#files + 1] = {cells = cells}
    end
    return {title = folder == root and title or tidy(folder:getLabel()), rows = files}
  end
  local out = {title = title or "", rows = rows}
  -- (A window's text page and map: the lobby's level browser and room map.)
  if dialog.touchFormBody then out.body = dialog:touchFormBody() end
  if dialog.drawMap and dialog.touchFormMap and dialog:touchFormMap() then out.map = true end
  return out
end

--! The item a list window has chosen (custom level, campaign), if any.
function UITouchForm:chosenItem()
  local dialog = self.dialog
  if dialog.chosen_item then return dialog.chosen_item end
  if dialog.chosen_index and dialog.items and dialog.scrollbar then
    return dialog.items[dialog.chosen_index + dialog.scrollbar.value - 1]
  end
  return nil
end

--! A folder's folders (by name) and files (newest first) that the window
--! offers: saved games, maps.
function UITouchForm.filesIn(folder)
  local dirs, files = {}, {}
  for i = 1, folder:getChildCount() do
    local node = folder:getChildByIndex(i)
    if node:isDirectory() then
      dirs[#dirs + 1] = node
    elseif node.is_valid_file ~= false then
      files[#files + 1] = node
    end
  end
  table.sort(dirs, function(a, b) return a:getLabel():lower() < b:getLabel():lower() end)
  table.sort(files, function(a, b)
    return (a:getLastModification() or 0) > (b:getLastModification() or 0)
  end)
  for _, node in ipairs(files) do dirs[#dirs + 1] = node end
  return dirs
end

--! Columns for these rows: two on a wide screen when one would not hold
--! them all, rows of up to four boxes (as the main menu's rows).
function UITouchForm:columns(entries)
  local units = 0
  for _, row in ipairs(entries.rows) do units = units + (row.span or 1) end
  if self.width < self.height * 1.3 or units <= self.rows_fit then return 1 end
  if entries.map then return 1 end
  for _, row in ipairs(entries.rows) do
    -- (A long line, as a lobby room's, keeps the whole width.)
    if #row.cells > 4 or row.wide then return 1 end
  end
  return 2
end

--! Where each row goes: a list of {row, page, col, r, span} (r: rows down
--! from the top of its column), the number of pages and of columns. A row
--! may be several rows high (span: the lobby room's chat). On one page the
--! rows are shared out evenly between the columns (four and three, not six
--! and one).
function UITouchForm:arrange(entries)
  local cols = self:columns(entries)
  local fit = self.rows_fit
  local units, tallest = 0, 1
  for _, row in ipairs(entries.rows) do
    local span = math.min(row.span or 1, fit)
    units, tallest = units + span, math.max(tallest, span)
  end
  local down = fit
  if cols > 1 and units <= fit * cols then down = math.max(tallest, math.ceil(units / cols)) end
  local out, page, col, r = {}, 1, 0, 0
  for _, row in ipairs(entries.rows) do
    local span = math.min(row.span or 1, fit)
    if r + span > down then
      col, r = col + 1, 0
      if col >= cols then page, col, down = page + 1, 0, fit end
    end
    out[#out + 1] = {row = row, page = page, col = col, r = r, span = span}
    r = r + span
  end
  return out, page, cols
end

function UITouchForm:pages(entries)
  local _, pages = self:arrange(entries)
  -- (While typing, the page it was on is kept for afterwards.)
  if self.page > pages and not entries.typing then self.page = pages end
  return pages
end

--! Header buttons: back (left), page arrows (right).
function UITouchForm:headerButtons(entries)
  local pad, size = self.pad, self.row_h - self.pad * 2
  local top = self.top + pad
  local out = {{kind = "back", x = pad, y = top, w = size * 1.5, h = size}}
  local pages = self:pages(entries)
  if pages > 1 then
    local right = self.width - pad
    out[#out + 1] = {kind = "next", x = right - size * 1.5, y = top, w = size * 1.5, h = size}
    out[#out + 1] = {kind = "prev", x = right - size * 3 - pad, y = top, w = size * 1.5, h = size}
    -- The pages' numbers after the title, each a tap to its page.
    local box = math.floor(size * 0.8)
    local x = pad * 2 + size * 1.5 + pad * 3 + self.font:sizeOf(entries.title or "")
    local room = right - size * 3 - pad * 2 - x
    local step = math.min(box + pad, math.floor(room / pages))
    for p = 1, pages do
      out[#out + 1] = {kind = "page", n = p, x = x, y = top + math.floor((size - box) / 2), w = step - pad, h = box}
      x = x + step
    end
  end
  return out
end

--! The cells of this page with their screen places: {cell, x, y, w, h}.
function UITouchForm:placed(entries)
  local pad = self.pad
  local out = {}
  local arranged, _, cols = self:arrange(entries)
  local page = entries.typing and 1 or self.page
  local mine, used = {}, 0
  for _, a in ipairs(arranged) do
    if a.page == page then
      mine[#mine + 1] = a
      used = math.max(used, a.r + a.span)
    end
  end
  -- (Under a text, as a chosen level's: the rows at the bottom.)
  local skip_rows = entries.body and math.max(0, self.rows_fit - used) or 0
  -- (A map on the left: the rows beside it.)
  local map = self:mapRect(entries)
  local start = map and map.x + map.size + pad or 0
  local col_w = math.floor((self.width - start - pad * (cols + 1)) / cols)
  -- One text size for the whole page (Jan, 2026-12-21: texts in other sizes
  -- side by side "looks very messy"): the biggest at which every box's text
  -- fits, on two lines where one is not enough.
  -- (The same size on every page of the form: Jan, 2026-12-21, the level
  -- browser's second page had bigger text than its first.)
  local mul = self.font_mul
  while true do
    local font = self:fontOf(mul)
    local fits = true
    for _, a in ipairs(arranged) do
      local cells = a.row.cells
      local widths = self:cellWidths(cells, col_w - pad * (#cells - 1), font)
      for i, cell in ipairs(cells) do
        -- (Set by the boxes to tap; a plain text, as a room's long hint,
        -- does not make the whole page small: Jan, 2026-12-21, "This menu's
        -- font is way too small". It wraps, or alone gets smaller.)
        local tap = cell.button or cell.textbox or cell.item or cell.pick or cell.node or cell.action
        if tap and not cell.lines and not self:textFits(font, cell.text, widths[i], self.row_h * a.span - pad) then
          fits = false
          break
        end
      end
      if not fits then break end
    end
    if fits or mul == 1 then break end
    mul = mul - 1
  end
  self.page_mul = mul
  local widths_of = {}
  for k, a in ipairs(mine) do
    widths_of[k] = self:cellWidths(a.row.cells, col_w - pad * (#a.row.cells - 1), self:fontOf(mul))
  end
  for k, a in ipairs(mine) do
    local row = a.row
    local left = start + pad + a.col * (col_w + pad)
    local y = self.top + self.row_h + (a.r + skip_rows) * self.row_h
    local widths = widths_of[k]
    local x = left
    for i, cell in ipairs(row.cells) do
      local w = widths[i]
      if i == #row.cells then w = left + col_w - x end
      out[#out + 1] = {cell = cell, x = x, y = y, w = w, h = self.row_h * a.span - pad}
      x = x + w + pad
    end
  end
  return out
end

--! Whether `text` fits a box w x h in `font`: on one line, or on two.
function UITouchForm:textFits(font, text, w, h)
  local room = w - self.pad * 2
  if font:sizeOf(text) <= room then return true end
  local _, line_h = font:sizeOf("A")
  if line_h * 2 > h then return false end
  -- (Each word on a line of its own at the least: "Assistant:" in a narrow
  -- box ran out of it.)
  for word in tostring(text):gmatch("%S+") do
    if font:sizeOf(word) > room then return false end
  end
  local _, _, rows = font:sizeOf(text, room)
  return (rows or 3) <= 2
end

--! Where the map is drawn (entries.map): a square as tall as the room under
--! the header, at most half the screen wide; the whole room when it is
--! tapped (self.map_full).
function UITouchForm:mapRect(entries)
  if not entries.map then return nil end
  local pad = self.pad
  local y = self.top + self.row_h
  local size = self.height - y - pad
  if self.map_full then
    return {x = math.floor((self.width - size) / 2), y = y, size = size}
  end
  size = math.min(size, math.floor(self.width * 0.5))
  return {x = pad, y = y, size = size}
end

--! Widths for a row's boxes in `room` pixels: each first as wide as its
--! text needs at the row's size (when they all fit), the rest shared out as
--! the window shares it (a label as long as "Autosave Frequency" stays big).
function UITouchForm:cellWidths(cells, room, font)
  font = font or self.font
  local total, need, least, needed = 0, {}, {}, 0
  for i, cell in ipairs(cells) do
    total = total + cell.w
    need[i] = font:sizeOf(cell.text) + self.pad * 4 + (cell.arrow and self.row_h or 0) + (cell.swatch and math.floor(self.row_h * 0.5) + self.pad * 2 or 0)
    -- (Its longest word: a box no narrower, else the word runs out of it.)
    local word_w = 0
    for word in tostring(cell.text):gmatch("%S+") do word_w = math.max(word_w, font:sizeOf(word)) end
    least[i] = word_w + self.pad * 4 + (cell.swatch and math.floor(self.row_h * 0.5) + self.pad * 2 or 0)
    needed = needed + need[i]
  end
  local out = {}
  if needed > room then
    -- Not all on one line: shared out as the texts need it, each at least
    -- as wide as its longest word (the rest on a second line).
    local spare, short = 0, 0
    for i in ipairs(cells) do
      local share = room * need[i] / needed
      if share >= least[i] then spare = spare + share - least[i] else short = short + least[i] - share end
    end
    for i in ipairs(cells) do
      local share = room * need[i] / needed
      if share >= least[i] then
        out[i] = math.floor(share - (share - least[i]) * math.min(1, short / math.max(1, spare)))
      else
        out[i] = least[i]
      end
    end
    return out
  end
  -- (Each box as the window has it, or wider when its text needs it; the
  -- room left over taken from the boxes with room to spare.)
  local spare, short = 0, 0
  for i, cell in ipairs(cells) do
    local share = room * cell.w / total
    if share >= need[i] then spare = spare + share - need[i] else short = short + need[i] - share end
  end
  for i, cell in ipairs(cells) do
    local share = room * cell.w / total
    if share >= need[i] then
      out[i] = math.floor(share - (share - need[i]) * short / math.max(1, spare))
    else
      out[i] = need[i]
    end
  end
  return out
end

function UITouchForm:hitTest(x, y)
  return true -- (the whole screen)
end

--! What is at (x, y): a header button {kind=...} or a placed cell.
function UITouchForm:hitAt(x, y)
  local entries = self:entries()
  for _, b in ipairs(self:headerButtons(entries)) do
    if b.x <= x and x < b.x + b.w and b.y <= y and y < b.y + b.h then return b end
  end
  local map = self:mapRect(entries)
  if map and (self.map_full or (map.x <= x and x < map.x + map.size and map.y <= y and y < map.y + map.size)) then
    return {kind = "map"}
  end
  for _, p in ipairs(self:placed(entries)) do
    if p.x <= x and x < p.x + p.w and p.y <= y and y < p.y + p.h then return p end
  end
  return nil
end

--! Whether a placed cell takes a tap.
local function tappable(p)
  local cell = p.cell
  if cell.item then return not cell.disabled end
  if cell.pick or cell.node or cell.action then return true end
  if cell.lines and cell.scroll then return true end
  if cell.textbox then return cell.textbox.enabled ~= false end
  return cell.button ~= nil and cell.button.enabled ~= false
end

--! The same box (between a finger's touch and its lift): the same place on
--! the screen (the rows are read again each frame).
local function same(a, b)
  if a == nil or b == nil then return false end
  if a.kind or b.kind then return a.kind == b.kind and a.n == b.n end
  return a.x == b.x and a.y == b.y
end

function UITouchForm:onMouseDown(button, x, y)
  local hit = button == "left" and self:hitAt(x, y) or nil
  if hit and not hit.kind and not tappable(hit) then hit = nil end
  self.pressed = hit
  self.down_x, self.down_y = x, y
  return true
end

function UITouchForm:onMouseMove(x, y, dx, dy)
  TheApp:resetIdle()
  return false
end

function UITouchForm:onMouseUp(button, x, y)
  local pressed = self.pressed
  self.pressed = nil
  if button == "right" then
    self:goBack()
    return true
  end
  local entries = self:entries()
  -- A swipe up or down turns the page (Jan, 2026-12-21, of the lobby's
  -- rooms: "is there a scrolling button? It feels a bit hard to orientate").
  local sx, sy = x - (self.down_x or x), y - (self.down_y or y)
  -- (A swipe on the chat's box goes back through its lines: down for older.)
  if button == "left" and pressed and pressed.cell and pressed.cell.lines and pressed.cell.scroll and
      math.abs(sy) > self:lineHeight() and math.abs(sy) > math.abs(sx) then
    pressed.cell.scroll(math.floor(sy / self:lineHeight() + 0.5))
    return true
  end
  if button == "left" and math.abs(sy) > self.row_h and math.abs(sy) > math.abs(sx) then
    local pages = self:pages(entries)
    if pages > 1 then
      self.page = math.max(1, math.min(pages, self.page + (sy < 0 and 1 or -1)))
      self.ui:playSound("selectx.wav")
    end
    return true
  end
  if button ~= "left" or not pressed then return true end
  local hit = self:hitAt(x, y)
  if not same(hit, pressed) then return true end
  if hit.kind then
    local pages = self:pages(entries)
    if hit.kind == "back" then self:goBack()
    elseif hit.kind == "next" then self.page = self.page % pages + 1
    elseif hit.kind == "prev" then self.page = (self.page - 2) % pages + 1
    elseif hit.kind == "page" then self.page = hit.n
    elseif hit.kind == "map" then self.map_full = not self.map_full or nil
    end
    self.ui:playSound("selectx.wav")
    return true
  end
  local cell = hit.cell
  if cell.item then
    self:pickItem(entries.list, cell.item)
  elseif cell.pick then
    self:pickListItem(cell.pick)
  elseif cell.node then
    self:pickFile(cell.node)
  elseif cell.action then
    self.ui:playSound("selectx.wav")
    cell.action()
  elseif cell.lines and cell.scroll then
    -- A tap on the chat's top half: older lines; the bottom half: newer.
    local step = math.max(1, self:linesFit(hit) - 1)
    cell.scroll(y < hit.y + hit.h / 2 and step or -step)
  elseif cell.textbox then
    -- (Its button turns it on or off: the phone's keyboard comes up.)
    cell.textbox.button:handleClick("left")
  else
    -- (Sounds as a click does: the button's own, or the window's.)
    local owner = self:current()
    if not cell.button.sound and owner.default_button_sound then
      self.ui:playSound(owner.default_button_sound)
    end
    cell.button:handleClick("left")
    self.page = math.min(self.page, self:pages(self:entries()))
  end
  return true
end

--! A chat line's height in the page's text size.
function UITouchForm:lineHeight()
  local font = self:fontOf(self.page_mul or self.font_mul)
  local _, line_h = font:sizeOf("A")
  return math.max(1, line_h + math.floor(self.pad / 2))
end

--! How many chat lines a placed box shows.
function UITouchForm:linesFit(p)
  return math.max(1, math.floor((p.h - self.pad * 2) / self:lineHeight()))
end

--! Picks item `i` of the open list, as a click on it does; the window
--! forgets the closed list (else its button wants two taps to open it again).
function UITouchForm:pickItem(list, i)
  local first = list.scrollbar and list.scrollbar.value or 1
  self.ui:playSound("selectx.wav")
  local owner = self:current()
  list:selectItem(i - first + 1)
  for key, value in pairs(owner) do
    if value == list then owner[key] = nil end
  end
  self.page = self.list_page or 1
  self.list_page = nil
end

--! Chooses item `i` of a list window, as a click on its row does (the
--! window's list scrolled to show it first).
function UITouchForm:pickListItem(i)
  local dialog = self.dialog
  local bar = dialog.scrollbar
  bar:setRange(bar.min_value, bar.max_value, bar.page_size, i)
  dialog:updateButtons()
  self.ui:playSound("selectx.wav")
  self.list_page = self.page
  self.page = 1
  dialog:buttonClicked(i - bar.value + 1)
end

--! A folder opens; a file is chosen as the window's OK does.
function UITouchForm:pickFile(node)
  self.ui:playSound("selectx.wav")
  if node:isDirectory() then
    self.folder = node
    self.page = 1
    return
  end
  local dialog = self.dialog
  if dialog:checkChoice(node) then dialog:choiceMade(node.path) end
end

--! Back: out of the typing or an open list, else the window's own Back.
function UITouchForm:goBack()
  for _, box in ipairs(self:current().textboxes or {}) do
    if box.active then
      box:confirm()
      return
    end
  end
  local list = self:openList()
  if list then
    -- (A click on its button closes it as the window wants; a menu with no
    -- button of its own, as the lobby's, just closes.)
    if list.parent_button.handleClick then list.parent_button:handleClick("left") end
    if not list.closed then list:close() end
    local owner = self:current()
    for key, value in pairs(owner) do
      if value == list then owner[key] = nil end
    end
    self.page = self.list_page or 1
    self.list_page = nil
    return
  end
  -- The map shown big: back to the rows.
  if self.map_full then
    self.map_full = nil
    return
  end
  -- A window's own step back (the lobby's level text: to its map).
  local own = self:current()
  if own.touchFormBack and own:touchFormBack() then
    self.page = 1
    return
  end
  -- A window inside the window (the lobby's room options): closed.
  local inner = self:current()
  if inner ~= self.dialog then
    inner:close()
    self.page = 1
    return
  end
  local dialog = self.dialog
  -- A list window: from the chosen item to the list; up a folder.
  if self:chosenItem() then
    dialog.chosen_item, dialog.chosen_index = nil, nil
    dialog.chosen_level_name, dialog.chosen_level_description = nil, nil
    self.page = self.list_page or 1
    self.list_page = nil
    return
  end
  if self.folder and dialog.control and self.folder ~= dialog.control.tree_root then
    self.folder = self.folder:getParent()
    self.page = 1
    return
  end
  if dialog.buttonBack then dialog:buttonBack() else dialog:close() end
  if dialog.closed then self:close() end
end

--! Esc and the phone's Back key: back one step (UI:closeWindow).
function UITouchForm:close()
  if not self.dialog.closed and not self.really_closing then
    return self:goBack()
  end
  self.really_closing = true
  self.dialog.touch_form = nil
  return Window.close(self)
end

--! The window closed (UI:removeWindow): the form goes too, at once (a tap
--! straight after must reach what is under it).
function UITouchForm:dialogGone()
  if self.closed then return end
  self.really_closing = true
  self:close()
end

function UITouchForm:onTick()
  if self.dialog.closed and not self.closed then
    self.really_closing = true
    self:close()
    return
  end
  -- A list opened: its first page; the form's page kept for afterwards.
  local list = self:openList()
  if list and self.shown_list ~= list then
    self.list_page = self.page
    self.page = 1
  end
  self.shown_list = list
  return Window.onTick(self)
end

--! A bevelled box, its edges side by side (see-through colours would add up).
function UITouchForm:drawBox(canvas, x, y, w, h, face)
  local c = self.colours
  local e = math.max(2, math.floor(self.pad / 2))
  canvas:drawRect(c.row_light, x, y, w - e, e)
  canvas:drawRect(c.row_light, x, y + e, e, h - e * 2)
  canvas:drawRect(c.row_dark, x + w - e, y, e, h)
  canvas:drawRect(c.row_dark, x, y + h - e, w - e, e)
  canvas:drawRect(face, x + e, y + e, w - e * 2, h - e * 2)
end

--! `text` in the box, in the page's size (UITouchForm:placed), in its
--! middle: on two lines when one is not enough (a smaller size only for a
--! text too long even for that). `bold`: drawn twice, a pixel apart.
function UITouchForm:drawText(canvas, text, x, y, w, h, bold)
  local mul = self.page_mul or self.font_mul
  local font = self:fontOf(mul)
  while mul > 1 and not self:textFits(font, text, w, h) do
    mul = mul - 1
    font = self:fontOf(mul)
  end
  local room = w - self.pad * 2
  local function put(dx)
    if font:sizeOf(text) <= room then
      font:draw(canvas, text, x + self.pad + dx, y, room, h)
    else
      local _, text_h = font:sizeOf(text, room)
      font:drawWrapped(canvas, text, x + self.pad + dx, y + math.floor((h - (text_h or 0)) / 2), room, "center", 2)
    end
  end
  put(0)
  if bold then put(math.max(1, math.floor(mul / 2))) end
end

local function draw_arrow(canvas, c, kind, x, y, w, h)
  local t = math.max(3, math.floor(h / 10))
  local cx, cy = x + math.floor(w / 2), y + math.floor(h / 2)
  local n = math.floor(h * 0.3)
  if kind == "up" or kind == "down" then
    -- (Up or down: the chat's arrows.)
    local dir = kind == "down" and 1 or -1
    for i = 0, n, math.max(1, math.floor(t / 2)) do
      local ay = cy - dir * math.floor(n / 2) + dir * i
      canvas:drawRect(c, cx - (n - i) - math.floor(t / 2), ay - math.floor(t / 2), t, t)
      canvas:drawRect(c, cx + (n - i) - math.floor(t / 2), ay - math.floor(t / 2), t, t)
    end
    return
  end
  local dir = kind == "next" and 1 or -1
  for i = 0, n, math.max(1, math.floor(t / 2)) do
    local ax = cx - dir * math.floor(n / 2) + dir * i
    canvas:drawRect(c, ax - math.floor(t / 2), cy - (n - i) - math.floor(t / 2), t, t)
    canvas:drawRect(c, ax - math.floor(t / 2), cy + (n - i) - math.floor(t / 2), t, t)
  end
end

function UITouchForm:draw(canvas, x, y)
  -- (Over the list menu's picture, the professor's main menu too: UI:draw.)
  local ui = self.ui
  local see_through = (ui.background or ui.professor_background) and true or false
  self.colours = see_through and self.glass or self.solid
  local c = self.colours
  local pad = self.pad
  if see_through then
    canvas:drawRect(c.back, x, y, self.width, self.top + self.row_h - pad)
  else
    canvas:drawRect(c.back, x, y, self.width, self.height)
  end
  local entries = self:entries()
  local left = pad
  local small = self:fontOf(math.max(1, self.font_mul - 1))
  for _, b in ipairs(self:headerButtons(entries)) do
    if b.kind == "page" then
      -- "1 [2] 3": this page's number in a gold box.
      if b.n == self.page then canvas:drawRect(c.pressed, x + b.x, y + b.y, b.w, b.h) end
      small:draw(canvas, tostring(b.n), x + b.x, y + b.y, b.w, b.h)
    else
      local face = same(self.pressed, b) and c.pressed or c.row
      self:drawBox(canvas, x + b.x, y + b.y, b.w, b.h, face)
      draw_arrow(canvas, c.icon, b.kind, x + b.x, y + b.y, b.w, b.h)
      if b.kind == "back" then left = b.x + b.w + pad end
    end
  end
  self.font:draw(canvas, entries.title, x + left + pad, y + self.top + pad, 0, self.row_h - pad * 2)
  local placed = self:placed(entries)
  local map = self:mapRect(entries)
  if map then
    local owner = self:current()
    canvas:drawRect(see_through and self.label_glass or self.label_back, x + map.x, y + map.y, map.size, map.size)
    owner:drawMap(canvas, x + map.x, y + map.y, map.size)
    if self.map_full then return end
  end
  if entries.body and entries.body ~= "" then
    -- The text, on a dark band, down to the first row.
    local bottom = placed[1] and placed[1].y - pad or self.height - pad
    local by = self.top + self.row_h
    canvas:drawRect(see_through and self.label_glass or self.label_back, x + pad, y + by, self.width - pad * 2, bottom - by)
    local font = self:fontOf(math.max(1, self.font_mul - 1))
    local _, line_h = font:sizeOf("A")
    local lines = math.max(1, math.floor((bottom - by - pad * 2) / math.max(1, line_h)))
    font:drawWrapped(canvas, tostring(entries.body), x + pad * 3, y + by + pad, self.width - pad * 6, nil, lines)
  end
  for _, p in ipairs(placed) do
    local cell = p.cell
    local px, py = x + p.x, y + p.y
    if cell.button or cell.textbox or cell.item or cell.pick or cell.node or cell.action then
      local face = same(self.pressed, p) and c.pressed or c.row
      if cell.textbox and cell.textbox.active then face = c.pressed end
      -- (The window's main step, as the room's Start game: gold, its text
      -- bold; pressed: lighter.)
      if cell.primary then face = face == c.pressed and c.row_light or c.pressed end
      -- (A colour's button, as a lobby place's: that colour.)
      if cell.fill then face = cell.fill end
      -- (A choice that is on, as a room option's: lighter.)
      local btn = cell.button
      if (cell.on or btn and btn.is_toggle and btn.toggled and not cell.textbox) and face == c.row then
        face = c.row_light
      end
      self:drawBox(canvas, px, py, p.w, p.h, face)
      local text = cell.text
      if cell.textbox and cell.textbox.active and cell.textbox.cursor_state then text = text .. "_" end
      -- (A colour's square before its name: a lobby place's colour.)
      local tx = px
      if cell.swatch then
        -- (Alone, the square in the middle of its box.)
        local sq = math.floor(math.min(p.h, p.w) * 0.5)
        local sx = text == "" and px + math.floor((p.w - sq) / 2) or px + pad * 2
        local rgb = cell.swatch
        canvas:drawRect(c.row_dark, sx - 2, py + math.floor((p.h - sq) / 2) - 2, sq + 4, sq + 4)
        canvas:drawRect(canvas:mapRGB(rgb[1], rgb[2], rgb[3]), sx, py + math.floor((p.h - sq) / 2), sq, sq)
        tx = px + sq + pad * 2
      end
      if text ~= "" then self:drawText(canvas, text, tx, py, p.w - (tx - px), p.h, cell.primary) end
      -- (An arrow drawn, not written: the font has no "<" or ">".)
      if cell.arrow then
        local a = math.min(p.w, p.h)
        draw_arrow(canvas, c.icon, cell.arrow, px + math.floor((p.w - a) / 2), py, a, p.h)
      end
      if not tappable(p) then
        -- (Greyed: a setting that cannot change now.)
        canvas:drawRect(see_through and self.label_glass or self.label_back, px + pad, py + pad, p.w - pad * 2, p.h - pad * 2)
        self:drawText(canvas, text, px, py, p.w, p.h)
      end
    elseif cell.lines then
      -- Lines of text in one box (the lobby room's chat): the last ones that
      -- fit, from the left, in the page's size.
      canvas:drawRect(see_through and self.label_glass or self.label_back, px, py, p.w, p.h)
      local font = self:fontOf(self.page_mul or self.font_mul)
      local line_h = self:lineHeight()
      local fit = self:linesFit(p)
      -- (Scrolled back `back` lines from the newest; arrows on the right say
      -- there is more above or below: a tap there, or a swipe, goes on.)
      local last = math.max(0, #cell.lines - (cell.back or 0))
      local first = math.max(1, last - fit + 1)
      local arrow_w = cell.scroll and math.floor(self.row_h * 0.6) or 0
      local ly = py + pad
      for i = first, last do
        font:draw(canvas, cell.lines[i], px + pad * 2, ly, p.w - pad * 4 - arrow_w, line_h, "left")
        ly = ly + line_h
      end
      if cell.scroll then
        local ax = px + p.w - arrow_w - pad
        if first > 1 then draw_arrow(canvas, c.icon, "up", ax, py + pad, arrow_w, arrow_w) end
        if (cell.back or 0) > 0 then draw_arrow(canvas, c.icon, "down", ax, py + p.h - arrow_w - pad, arrow_w, arrow_w) end
      end
    else
      -- A label: dark, its text in the middle (after a colour's square: who
      -- plays which hospital).
      canvas:drawRect(see_through and self.label_glass or self.label_back, px, py, p.w, p.h)
      local tx = px
      if cell.swatch then
        local sq = math.floor(p.h * 0.5)
        local rgb = cell.swatch
        canvas:drawRect(canvas:mapRGB(rgb[1], rgb[2], rgb[3]), px + pad * 2, py + math.floor((p.h - sq) / 2), sq, sq)
        tx = px + sq + pad * 2
      end
      self:drawText(canvas, cell.text, tx, py, p.w - (tx - px), p.h)
    end
    if cell.more then
      -- (A row that opens a page: its arrow at the right end.)
      draw_arrow(canvas, c.icon, "next", px + p.w - p.h, py, p.h, p.h)
    end
  end
end

return UITouchForm
