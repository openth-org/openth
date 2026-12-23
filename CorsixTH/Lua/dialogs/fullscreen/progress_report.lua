--[[ Copyright (c) 2010 Edvin "Lego3" Linge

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

local UIInformation = cth_require("dialogs.information")
local UIFullscreen = cth_require("dialogs.fullscreen")

--! Progress Report fullscreen window (check level goals, competitors and alerts).
class "UIProgressReport" (UIFullscreen)

---@class UIProgressReport: UIFullscreen
---@operator call: UIProgressReport
local UIProgressReport = _G["UIProgressReport"] ---@type UIProgressReport

function UIProgressReport:UIProgressReport(ui)
  self:UIFullscreen(ui)

  local world = self.ui.app.world
  local gfx = ui.app.gfx

  if not pcall(function()
    local palette = gfx:getPalette("Rep01V.pal")

    self.background = gfx:loadRaw("Rep01V", 640, 480, "QData", "QData", "Rep01V.pal", true)
    self.red_font = gfx:loadFontAndSpriteTable("QData", "Font101V", false, palette, { apply_ui_scale = true })
    self.normal_font = gfx:loadFontAndSpriteTable("QData", "Font100V", false, palette, { apply_ui_scale = true })
    self.small_font = gfx:loadFontAndSpriteTable("QData", "Font106V", nil, nil, { apply_ui_scale = true })
    -- Load all sprite tables needed for all goal icons
    self.panel_sprites_table = {
      MPointer = gfx:loadSpriteTable("Data", "MPointer"),
      Rep02V = gfx:loadSpriteTable("QData", "Rep02V", true, palette),
      Font04V = gfx:loadSpriteTable("QData", "Font04V"),
    }
    self.panel_sprites = self.panel_sprites_table.Rep02V -- The default goals icons
  end) then
    ui:addWindow(UIInformation(ui, {_S.errors.dialog_missing_graphics}))
    self:close()
    return
  end

  self.default_button_sound = "selectx.wav"

  -- Selected hospital number (in multiplayer with a hospital each, the
  -- player's own one is not always the first)
  self.selected = world:getHospitalIndex(ui.hospital) or 1
  self.own = self.selected
  local hospital = world.hospitals[self.selected]
  -- Multiplayer with a hospital each: the other players' hospitals can be
  -- looked at too.
  local others_shown = world.mp_coop ~= nil

  -- Collect which criteria to show here, draw columns in draw
  -- Add the icons for the criteria. Their tooltips follow the selected
  -- hospital (UIProgressReport:criterionTooltip).
  local x = 263
  local crit_data = world.endconditions:generateReportTable(hospital)
  for _, crit_table in ipairs(crit_data) do
    crit_table.visible = true
    if crit_table.lose_value then
      crit_table.red = true
    end
    if not crit_table.icon_file then -- Icons from QData/Rep02V
      self:addPanel(crit_table.icon, x, 240)
    end
    self:makeDynamicTooltip(--[[persistable:progress_report_criterion_tooltip]] function()
      return self:criterionTooltip(crit_table)
    end, x, 180, x + 30, 180 + 90)
    x = x + 30
  end
  self.crit_data = crit_data

  self:addPanel(0, 606, 447):makeButton(0, 0, 26, 26, 8, self.close):setTooltip(_S.tooltip.status.close)

  -- Own and competitor hospital buttons
  local function btn_handler(num)
    return --[[persistable:progress_report_hospital_button]] function()
      self.selected = num
    end
  end
  local function tooltip(num)
    if num == self.own then return _S.tooltip.status.win_progress_own end
    local text = _S.tooltip.status.win_progress_other:format(world.hospitals[num].name)
    return others_shown and text or (text .. " " .. _S.misc.not_yet_implemented)
  end
  local function make_hosp_button(num)
    local bx, by = UIProgressReport.hospitalSlot(num)
    self:addPanel(0, bx, by)
      :makeButton(0, 0, 147, 20, 9, btn_handler(num))
      :setTooltip(tooltip(num))
      :enable(num == self.own or others_shown)
  end

  -- (Multiplayer games of 5 to 8 hospitals: a second column of four on the
  -- right, where the population chart would be.)
  self.two_columns = #world.hospitals > 4
  for i = 1, math.min(#world.hospitals, 8) do
    make_hosp_button(i)
  end

  if not self.two_columns then
    self:makeTooltip(_S.tooltip.status.population_chart .. " " .. _S.misc.not_yet_implemented, 433, 64, 578, 179)
  end
  self:makeTooltip(_S.tooltip.status.happiness, 433, 179, 578, 209)
  self:makeTooltip(_S.tooltip.status.thirst, 433, 209, 578, 239)
  self:makeTooltip(_S.tooltip.status.warmth, 433, 239, 578, 270)

  self.warning = self:addPanel(7, 252, 295)
  self.warning.visible = false
  -- TODO: 6 gray
end

--! Where hospital `num`'s button goes (its top left corner): four in a
--! column at the left, hospitals 5 to 8 in a second column to the right.
function UIProgressReport.hospitalSlot(num)
  local col, row = math.floor((num - 1) / 4), (num - 1) % 4
  return 265 + col * 175, 71 + row * 25
end

-- Get the localised name for the month
local function get_month_string(num)
  num = math.fmod(num, 12)
  if num == 0 then num = 12 end
  return _S.months[num]
end

--! Where the hospital stands on a win or lose criterion (towards a win
--! without borrowed money in multiplayer: EndConditions:goalAttribute).
function UIProgressReport.criterionValue(world, hospital, crit_table)
  if crit_table.lose_value then return world.endconditions:getAttribute(hospital, crit_table.name) end
  return world.endconditions:goalAttribute(hospital, crit_table.name)
end

--! The tooltip of a win or lose criterion, for the selected hospital.
function UIProgressReport:criterionTooltip(crit_table)
  local world = self.ui.app.world
  local hospital = world.hospitals[self.selected] or self.ui.hospital
  local crit_name = crit_table.name
  local res_value = crit_table.lose_value or crit_table.win_value
  local cur_value = UIProgressReport.criterionValue(world, hospital, crit_table)
  local S = _S.multiplayer_window
  if self.selected ~= self.own and S.goal_other[crit_name] then
    -- Another player's hospital (multiplayer): the original texts say "you".
    -- The goal first, then where they are, as in the original texts (Argus,
    -- 2026-11-22: "The objective is to cure 450 people. So far you've cured
    -- 470" for oneself, but "Jan: 470 patients cured (goal: 450)" for others).
    local kind = crit_table.lose_value and S.goal_limit or S.goal_target
    return S.goal_other[crit_name]:format(hospital.name, kind, math.floor(res_value),
        math.floor(cur_value))
  end
  -- FIXME: res_value and cur_value are depersisted as floating points, using
  -- string.format("%.0f", x) is not suitable due to %d (num) param in _S string
  local tooltip, direction
  if crit_table.two_tooltips then
    direction = crit_table.win_value and "over" or "under"
    tooltip = _S.tooltip.status[direction][crit_name]
  else
    tooltip = _S.tooltip.status[crit_name]
  end
  if crit_table.formats == 2 then
    tooltip = tooltip:format(math.floor(res_value), math.floor(cur_value))
  elseif crit_table.formats == 3 then
    tooltip = tooltip:format(math.floor(res_value) / 1000,
        math.floor(cur_value) / 1000)
  elseif crit_table.formats == 4 then -- Criterion months_played
    -- Years are shown starting at 2000
    if math.fmod(res_value, 12) == 0 then -- For whole years, use years_played string
      tooltip = _S.tooltip.status[direction].years_played
          :format(math.floor(res_value / 12) + 2000, math.floor((cur_value - 1) / 12) + 2000)
    else
      tooltip = tooltip:format(get_month_string(res_value), math.floor(res_value / 12) + 2000,
        get_month_string(cur_value), math.floor((cur_value - 1) / 12) + 2000)
    end
  else
    tooltip = tooltip:format(math.floor(res_value))
  end
  return tooltip
end

function UIProgressReport:close()
  UIFullscreen.close(self)
  local UIBottomPanel = cth_require("dialogs.bottom_panel")
  self.ui:getWindow(UIBottomPanel):updateButtonStates()
end

function UIProgressReport:drawMarkers(canvas, x, y)
  local s = TheApp.gfx:getUIScale()
  local x_min = 455 * s
  local x_max = 551 * s

  local width = x_max - x_min
  local world = self.ui.app.world
  local hospital = world.hospitals[self.selected] or self.ui.hospital
  local happiness = hospital:getAveragePatientAttribute("happiness", 0.5)
  local thirst = 1 - hospital:getAveragePatientAttribute("thirst", 0.5)
  local warmth = hospital:getAveragePatientAttribute("warmth", nil)
  local UIPatient = cth_require("dialogs.patient")
  warmth = UIPatient.normaliseWarmth(warmth)

  self.panel_sprites:draw(canvas, 5, math.floor(x + x_min + width * happiness), y + 193 * s, { scaleFactor = s })
  self.panel_sprites:draw(canvas, 5, math.floor(x + x_min + width * thirst), y + 223 * s, { scaleFactor = s })
  self.panel_sprites:draw(canvas, 5, math.floor(x + x_min + width * warmth), y + 254 * s, { scaleFactor = s })

  if world.free_build_mode then
    self.normal_font:drawWrapped(canvas, _S.progress_report.free_build, x + 265 * s, y + 194 * s, 150 * s, "center")
  end

  -- Possibly show warning that it's too cold, too hot, patients not happy
  -- or if there's need to build drink machines as folks are thirsty.  Only show one at a time though!
  -- TODO the levels may need adjustment
  local msg = self.ui.hospital.show_progress_screen_warnings
  if hospital ~= self.ui.hospital then
    self.warning.visible = false -- the advice is for the player's own hospital
  elseif warmth < 0.3 and msg == 1 then
    self.warning.visible = true
    self.normal_font:drawWrapped(canvas, _S.progress_report.too_cold, x + 285 * s, y + 285 * s, 285 * s)
  elseif warmth > 0.7 and msg == 1 then
    self.warning.visible = true
    self.normal_font:drawWrapped(canvas, _S.progress_report.too_hot, x + 285 * s, y + 285 * s, 285 * s)
  elseif thirst > 0.7 and msg == 2 then
    self.warning.visible = true
    self.normal_font:drawWrapped(canvas, _S.progress_report.more_drinks_machines, x + 285 * s, y + 285 * s, 285 * s)
  elseif happiness < 0.8 and happiness >= 0.6 and msg == 3 then
    self.warning.visible = true
    self.normal_font:drawWrapped(canvas, _S.progress_report.quite_unhappy, x + 285 * s, y + 285 * s, 285 * s)
  elseif happiness < 0.6 and msg == 3 then
    self.warning.visible = true
    self.normal_font:drawWrapped(canvas, _S.progress_report.very_unhappy, x + 285 * s, y + 285 * s, 285 * s)
  else
    self.warning.visible = false
  end
end

--! A hospital name that fits in `width` pixels: a team hospital's name (its
--! players' names joined) first leaves out the bots' "BOT ", then each name
--! is cut short in turn, the longest first ("BARTHOL. + CHRISTO.").
function UIProgressReport:fitName(font, name, width)
  if font:sizeOf(name) <= width then return name end
  local parts = {}
  for part in (name:gsub("%f[%w]BOT ", "") .. " + "):gmatch("(.-) %+ ") do parts[#parts + 1] = part end
  local cut = {}
  local short = table.concat(parts, " + ")
  while font:sizeOf(short) > width do
    local longest
    for i, part in ipairs(parts) do
      if not longest or #part > #parts[longest] then longest = i end
    end
    if #parts[longest] <= 1 then break end
    parts[longest] = parts[longest]:sub(1, -2)
    cut[longest] = true
    local shown = {}
    for i, part in ipairs(parts) do shown[i] = cut[i] and (part .. ".") or part end
    short = table.concat(shown, " + ")
  end
  return short
end

function UIProgressReport:draw(canvas, x, y)
  local s = TheApp.gfx:getUIScale()
  canvas:scale(s, "bitmap")
  self.background:draw(canvas, self.x * s + x, self.y * s + y)
  canvas:scale(1, "bitmap")
  UIFullscreen.draw(self, canvas, x, y)

  x, y = self.x * s + x, self.y * s + y
  local world    = self.ui.app.world
  local selected_hospital = world.hospitals[self.selected]

  -- for population calculation
  local total_visitors = 0

  -- Names of the players playing
  for pnum, hospital in ipairs(world.hospitals) do
    if pnum > 8 then break end
    local bx, by = UIProgressReport.hospitalSlot(pnum)
    local ly = (by + 2) * s
    if pnum > 4 then
      -- (The picture has bars for four: the second column's drawn alike.)
      local bar = {{65, 65, 61, 0, 147, 20}, {160, 160, 160, 1, 145, 18}, {250, 250, 250, 1, 143, 16},
          {219, 219, 215, 2, 142, 15}}
      for _, b in ipairs(bar) do
        canvas:drawRect(canvas:mapRGB(b[1], b[2], b[3]), x + (bx + b[4]) * s, y + (by + b[4]) * s,
            b[5] * s, b[6] * s)
      end
    end
    -- (Multiplayer: the square before the name in the hospital's colour, as
    -- picked in the room, over the picture's red, yellow, green and blue,
    -- in a dark frame like the bar's.)
    local rgb = world.mp_coop and MultiplayerSession.markerColour(world, hospital)
    if rgb then
      canvas:drawRect(canvas:mapRGB(65, 65, 61), x + (bx - 20) * s, y + by * s, 21 * s, 20 * s)
      canvas:drawRect(canvas:mapRGB(rgb[1], rgb[2], rgb[3]), x + (bx - 19) * s, y + (by + 1) * s, 19 * s, 18 * s)
    end
    local font = (pnum == self.selected) and self.red_font or self.normal_font
    font:draw(canvas, self:fitName(font, hospital.name:upper(), 136 * s), x + (bx + 7) * s, y + ly)
    total_visitors = total_visitors + hospital.num_visitors_pm
  end

  -- Draw the vertical bars for the selected conditions
  local lx = 270 * s
  for _, crit_table in ipairs(self.crit_data) do
    if crit_table.visible then
      local sprite_offset = crit_table.red and 2 or 0
      local cur_value = UIProgressReport.criterionValue(world, selected_hospital, crit_table)
      local height
      if crit_table.red then
        local lose = crit_table.lose_value
        height = s + 49 * (1 - ((cur_value - lose)/(crit_table.boundary - lose))) * s
      else
        height = s + 49 * (cur_value/crit_table.win_value) * s
      end
      if height > 50 * s then height = 50 * s end
      local result_y = 0
      for dy = 0, height - 1, 1 do
        self.panel_sprites:draw(canvas, 1 + sprite_offset, x + lx, y + 237 * s - dy, { scaleFactor = s })
        result_y = result_y + 1
      end
      self.panel_sprites:draw(canvas, 2 + sprite_offset, x + lx, y + 237 * s - result_y, { scaleFactor = s })
      if crit_table.icon_file then -- Icons not from QData/Rep02V
        local icon_sprites = self.panel_sprites_table[crit_table.icon_file]
        icon_sprites:draw(canvas, crit_table.icon, x + lx, y + 240 * s, { scaleFactor = s, flags = DrawFlags.Nearest })
      end
      lx = lx + 30 * s
    end
  end

  self:drawMarkers(canvas, x, y)

  self.normal_font:draw(canvas, _S.progress_report.header .. " " ..
      (world:date():year() + 1999), x + 227 * s, y + 40 * s, 400 * s, 0)
  self.small_font:draw(canvas, _S.progress_report.win_criteria:upper(), x + 263 * s, y + 172 * s)
  -- population percent. by default equal share per hospital
  local population_percent = 100 / #world.hospitals
  if total_visitors > 0 then
    population_percent = selected_hospital.num_visitors_pm / total_visitors * 100
  end
  -- TODO: `math.floor` may result in the total of all four hospitals not equal up to 100%.
  -- (Under the second column of hospitals when there is one.)
  local px, py = 450, 65
  if self.two_columns then px, py = 440, 172 end
  self.small_font:draw(canvas, _S.progress_report.percentage_pop:upper() .. " " ..
      math.floor(population_percent) .. "%", x + px * s, y + py * s)
end

function UIProgressReport:afterLoad(old, new)
  if old < 206 then
    self:close()
  end

  if old < 236 then
    local gfx = TheApp.gfx
    local palette = gfx:getPalette("Rep01V.pal")

    self.background = gfx:loadRaw("Rep01V", 640, 480, "QData", "QData", "Rep01V.pal", true)
    self.red_font = gfx:loadFontAndSpriteTable("QData", "Font101V", false, palette, { apply_ui_scale = true })
    self.normal_font = gfx:loadFontAndSpriteTable("QData", "Font100V", false, palette, { apply_ui_scale = true })
    self.small_font = gfx:loadFontAndSpriteTable("QData", "Font106V", nil, nil, { apply_ui_scale = true })
  end

  UIFullscreen.afterLoad(self, old, new)
end

return UIProgressReport
