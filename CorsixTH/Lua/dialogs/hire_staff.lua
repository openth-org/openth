--[[ Copyright (c) 2009 Peter "Corsix" Cawley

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

local Window = cth_require("window")

class "UIHireStaff" (Window)

---@class UIHireStaff: Window
---@operator call: UIHireStaff
local UIHireStaff = _G["UIHireStaff"] ---@type UIHireStaff

function UIHireStaff:UIHireStaff(ui)
  self:Window()
  self.modal_class = "main"
  self.esc_closes = true
  self.world = ui.app.world
  self.ui = ui
  self.width = 242
  self.height = 323
  self:setDefaultPosition(100, 100)
  self.panel_sprites = ui.app.gfx:loadSpriteTable("QData", "Req11V", true)
  self.white_font = ui.app.gfx:loadFontAndSpriteTable("QData", "Font01V", nil, nil, { apply_ui_scale = true })
  self.face_parts = ui.app.gfx:loadRaw("Face01V", 65, 1350, nil, "Data", "MPalette.dat", false, { flags = DrawFlags.Nearest })

  -- Left hand side tab backgrounds
  self:addPanel(253, 0,   0)
  self:addPanel(254, 0,  83)
  self:addPanel(254, 0, 162)
  self:addPanel(255, 0, 241)

  -- Left hand side tabs
  local --[[persistable:hire_staff_category]] function category(name, state, btn)
    if #self.world:staffPool(self.ui.hospital)[name] == 0 then
      self.ui:playSound("wrong2.wav")
      if state then
        btn:toggle()
      end
    else
      self.ui:playSound("selectx.wav")
      self:setCategory(state and name or nil)
    end
  end
  self.tabs = {
    self:addPanel(264, 8,   8):makeToggleButton(0, 0, 40, 69, 265, category, "Doctor"):setTooltip(_S.tooltip.hire_staff_window.doctors),
    self:addPanel(266, 8,  87):makeToggleButton(0, 0, 40, 69, 267, category, "Nurse"):setTooltip(_S.tooltip.hire_staff_window.nurses),
    self:addPanel(268, 8, 166):makeToggleButton(0, 0, 40, 69, 269, category, "Handyman"):setTooltip(_S.tooltip.hire_staff_window.handymen),
    self:addPanel(270, 8, 245):makeToggleButton(0, 0, 40, 69, 271, category, "Receptionist"):setTooltip(_S.tooltip.hire_staff_window.receptionists),
  }

  -- Right hand side
  self:addPanel(256,  56,   0) -- Dialog header
  for y = 49, 113, 11 do
    self:addPanel(257,56,   y) -- Dialog background
  end
  self.ability_bg_panel =
  self:addPanel(260,  55, 114) -- Abilities background
  self.skill_bg_panel =
  self:addPanel(259,  68,  95):setTooltip(_S.tooltip.hire_staff_window.staff_ability, 109, 95) -- Skill background
  self.skill_bg_panel.visible = false
  self:addPanel(261,  55, 160) -- Wage background
  self.abilities_blanker =
  self:addColourPanel(73, 133, 156, 34, 60, 174, 203) -- Hides abilities list
  for y = 207, 262, 3 do
    self:addPanel(262, 54,  y) -- Description background
  end
  self:addColourPanel(155, 45, 72, 81, 211, 255, 255) -- Portrait background
  self:addPanel(263,  56, 263) -- Dialog midpiece
  self.complete_blanker =
  self:addColourPanel(68, 15, 161, 257, 60, 174, 203) -- Hides all staff info
  self:addPanel(272,  56, 277):makeButton(8, 10, 43, 27, 273, self.movePrevious):setTooltip(_S.tooltip.hire_staff_window.prev_person)
  self:addPanel(274, 106, 277):makeButton(0, 10, 58, 27, 275, self.hire):setTooltip(_S.tooltip.hire_staff_window.hire)
  self:addPanel(276, 163, 277):makeButton(0, 10, 28, 27, 277, self.close):setTooltip(_S.tooltip.hire_staff_window.cancel)
  self:addPanel(278, 190, 277):makeButton(0, 10, 44, 27, 279, self.moveNext):setTooltip(_S.tooltip.hire_staff_window.next_person)

  self:makeTooltip(_S.tooltip.hire_staff_window.salary, 68, 173, 227, 194)
  self:makeTooltip(_S.tooltip.hire_staff_window.doctor_seniority, 68, 44, 151, 95)
  self:makeTooltip(_S.tooltip.hire_staff_window.qualifications, 68, 134, 107, 167)

  self:makeTooltip(_S.tooltip.hire_staff_window.surgeon, 120, 136, 137, 167)
  self:makeTooltip(_S.tooltip.hire_staff_window.psychiatrist, 137, 136, 164, 167)
  self:makeTooltip(_S.tooltip.hire_staff_window.researcher, 164, 136, 191, 167)

  self:makeTooltip(_S.tooltip.hire_staff_window.midwife, 107, 134, 227, 164)

  self:updateTooltips()
  self:registerKeyHandlers()
end

--! The midwife shown, or nil: the box of a doctor's qualifications shows it.
function UIHireStaff:shownMidwife()
  local pool = self.category == "Nurse" and self.world:staffPool(self.ui.hospital).Nurse
  local profile = pool and pool[self.current_index]
  return profile and profile.is_midwife == 1.0 and profile or nil
end

function UIHireStaff:registerKeyHandlers()
  self:addKeyHandler("global_confirm", self.hire)
  self:addKeyHandler("global_confirm_alt", self.hire)
end

function UIHireStaff:updateTooltips()
  local cond = not not self.category
  self.tooltip_regions[1].enabled = cond

  cond = cond and self.category == "Doctor"
  self.tooltip_regions[2].enabled = cond
  self.tooltip_regions[3].enabled = cond
  cond = cond and self.current_index and self.world:staffPool(self.ui.hospital)[self.category]
  cond = cond and cond[self.current_index]
  self.tooltip_regions[4].enabled = cond and cond.is_surgeon >= 1.0
  self.tooltip_regions[5].enabled = cond and cond.is_psychiatrist >= 1.0
  self.tooltip_regions[6].enabled = cond and cond.is_researcher >= 1.0
  local midwife = self:shownMidwife() ~= nil
  -- (A window in a save from before the midwives has no tooltip for it.)
  if self.tooltip_regions[7] then self.tooltip_regions[7].enabled = midwife end
  self.abilities_blanker.visible = self.category ~= "Doctor" and not midwife
end

function UIHireStaff:onMouseUp(button, x, y)
  self.mouse_up_x = self.x + x
  self.mouse_up_y = self.y + y
  return Window.onMouseUp(self, button, x, y)
end

function UIHireStaff:hire()
  self.ui:tutorialStep(2, {3, 4, 5}, 6)
  self.ui:tutorialStep(4, 3, 4)
  -- (Multiplayer: the list may have changed since the window was last drawn;
  -- hire the person the player saw, or say they are gone.)
  local shown = self.mp_shown
  self:_mpFollow()
  if shown and self.mp_shown ~= shown then
    self.ui:playSound("wrong2.wav")
    return
  end
  local profile
  if self.category and self.current_index then
    profile = self.world:staffPool(self.ui.hospital)[self.category]
    profile = profile and profile[self.current_index]
  end
  if not profile then
    self.ui:playSound("wrong2.wav")
    return
  end
  if self.ui.hospital.balance < profile.wage then
    self:cannotAfford()
    self.ui:playSound("wrong2.wav")
    return
  end
  self.ui:playSound("YesX.wav")
  -- In multiplayer the profile leaves the shared pool when the hire command
  -- runs on every peer, not here (and is then no news to this player).
  if TheApp.mp_session then
    self.mp_hiring = self.mp_hiring or {}
    self.mp_hiring[MultiplayerSession.staffProfileKey(profile)] = true
  else
    table.remove(self.world:staffPool(self.ui.hospital)[self.category], self.current_index)
  end
  local UIPlaceStaff = cth_require("dialogs.place_staff")
  local place_window = UIPlaceStaff(self.ui, profile, self.mouse_up_x, self.mouse_up_y)
  place_window.mp_pool_index = self.current_index -- used in multiplayer
  self.ui:addWindow(place_window)
end

--! Multiplayer: the players sharing a hospital hire from its one list, so it changes under
--! this window. Keep showing the same person; when a team mate hired
--! them, show the next one in the list instead (and say so).
function UIHireStaff:_mpFollow()
  if not (TheApp.mp_session and self.category and self.current_index) then return end
  local pool = self.world:staffPool(self.ui.hospital)[self.category] or {}
  local key = MultiplayerSession.staffProfileKey
  local shown = pool[self.current_index]
  if self.mp_shown and not (shown and key(shown) == self.mp_shown) then
    local found
    for i, profile in ipairs(pool) do
      if key(profile) == self.mp_shown then found = i break end
    end
    if found then
      self.current_index = found
    else
      self.current_index = math.max(1, math.min(self.current_index, #pool))
      local was_ours = self.mp_hiring and self.mp_hiring[self.mp_shown]
      -- Who hired them (a person or a bot of this hospital), or they left
      -- the list: it is made anew at each month's start. (Jan, 2026-11-28,
      -- read "Your team mate just hired that candidate" with nobody else
      -- hiring in his hospital.) Nothing when this player hired them.
      local session = TheApp.mp_session
      local by = MultiplayerSession.hired_by and MultiplayerSession.hired_by[self.mp_shown]
      if by and by == session.peer_id then was_ours = true end
      if not was_ours and pool[self.current_index] and self.ui.adviser then
        local S = _S.multiplayer_window
        local name = by and session.peer_name and session.peer_name(by)
        self.ui.adviser:say({text = name and S.hire_taken_by:format(name) or S.hire_gone, priority = 5})
      end
    end
    self:updateTooltips()
  end
  shown = pool[self.current_index]
  self.mp_shown = shown and key(shown) or nil
end

function UIHireStaff:cannotAfford()
  local msg = {
    (_A.warnings.cannot_afford),
    (_A.warnings.cash_low_consider_loan),
  }
  if msg then
    self.world.ui.adviser:say(msg[math.cosmetic_random(1, #msg)])
  end
end

function UIHireStaff:draw(canvas, x, y)
  Window.draw(self, canvas, x, y)

  local s = TheApp.gfx:getUIScale()
  x, y = self.x * s + x, self.y * s + y

  self:_mpFollow()
  local font = self.white_font
  local staff = self.world:staffPool(self.ui.hospital)
  local staff_label_x = x + 16 * s
  local staff_label_w = 26 * s
  font:draw(canvas, #staff.Doctor      , staff_label_x, y +  58 * s, staff_label_w, 0)
  font:draw(canvas, #staff.Nurse       , staff_label_x, y + 137 * s, staff_label_w, 0)
  font:draw(canvas, #staff.Handyman    , staff_label_x, y + 216 * s, staff_label_w, 0)
  font:draw(canvas, #staff.Receptionist, staff_label_x, y + 295 * s, staff_label_w, 0)
  if self.category and self.current_index then
    local profile = staff[self.category]
    profile = profile and profile[self.current_index]
    if not profile then
      return
    end
    font:draw(canvas, profile:getFullName(), x + 79 * s, y + 21 * s)
    profile:drawFace(canvas, x + 158 * s, y + 48 * s, self.face_parts, s)
    font:draw(canvas, "$" .. profile.wage, x + 116 * s, y + 179 * s)
    font:drawWrapped(canvas, profile.desc, x + 74 * s, y + 205 * s, 149 * s)
    -- Skill bar
    if self.skill_bg_panel.visible then
      local skill_bar_width = math.floor(profile.skill * 40 * s + 0.5)
      if skill_bar_width ~= 0 then
        local px, py = self.skill_bg_panel.x, self.skill_bg_panel.y
        px = px * s + x
        py = py * s + y
        for dx = 0, skill_bar_width - 1, s do
          self.panel_sprites:draw(canvas, 3, px + 22 * s + dx, py + 9 * s, { scaleFactor = s })
        end
      end
    end
    if self.category == "Doctor" then
      -- Junior / Doctor / Consultant marker
      self.panel_sprites:draw(canvas, 258, x + 71 * s, y + 49 * s, { scaleFactor = s })
      if profile.is_junior then
        self.panel_sprites:draw(canvas, 296, x +  79 * s, y + 80 * s, { scaleFactor = s })
      elseif profile.is_consultant then
        self.panel_sprites:draw(canvas, 296, x + 131 * s, y + 80 * s, { scaleFactor = s })
      else
        self.panel_sprites:draw(canvas, 296, x + 101 * s, y + 80 * s, { scaleFactor = s })
      end
      -- Ability markers
      local px, py = self.ability_bg_panel.x, self.ability_bg_panel.y
      px = px * s + x
      py = py * s + y
      if profile.is_surgeon >= 1.0 then
        self.panel_sprites:draw(canvas, 292, px +  65 * s, py + 22 * s, { scaleFactor = s })
      end
      if profile.is_psychiatrist >= 1.0 then
        self.panel_sprites:draw(canvas, 293, px +  82 * s, py + 28 * s, { scaleFactor = s })
      end
      if profile.is_researcher >= 1.0 then
        self.panel_sprites:draw(canvas, 294, px + 109 * s, py + 27 * s, { scaleFactor = s })
      end
    elseif self:shownMidwife() then
      corsixth.require("maternity").drawMidwife(canvas, x + 117 * s, y + 138 * s, s)
      font:draw(canvas, _S.staff_title.midwife, x + 136 * s, y + 145 * s)
    end
  end
end

--! The big buttons beside the window on a touch screen (dialogs/touch_close.lua;
--! Jan, 2026-12-21: "the 'Hire,' 'X' and the 'Next' button are right next to
--! each other, it is easy to mis-click"): the person before, the next one,
--! Hire (gold), and the cross under them, each well apart.
function UIHireStaff:touchActions()
  return {
    {kind = "prev", fn = self.movePrevious},
    {kind = "next", fn = self.moveNext},
    {kind = "hire", text = _S.touch_controls.hire, primary = true, fn = self.hire},
  }
end

function UIHireStaff:movePrevious()
  self:moveBy(-1)
  self.ui:tutorialStep(2, 4, 5)
end

function UIHireStaff:moveNext()
  self.ui:tutorialStep(2, 3, 4)
  self:moveBy(1)
end

function UIHireStaff:moveBy(n)
  if self.category then
    self.current_index = self.current_index + n
    local category = self.world:staffPool(self.ui.hospital)[self.category]
    if self.current_index < 1 then
      self.current_index = 1
    elseif self.current_index > #category then
      self.current_index = #category
    else
      self.ui:playSound("selectx.wav")
      self.mp_shown = nil -- (the player chose another one)
      self:updateTooltips()
      return true
    end
  end
  self.ui:playSound("wrong2.wav")
  return false
end

function UIHireStaff:setCategory(name)
  if name == "Receptionist" then
    self.ui:tutorialStep(2, 2, 3)
  else
    self.ui:tutorialStep(2, {3, 4, 5}, 2)
  end
  if name == "Doctor" then
    self.ui:tutorialStep(4, 2, 3)
  else
    self.ui:tutorialStep(4, 3, 2)
  end
  self.skill_bg_panel.visible = not not name
  self.complete_blanker.visible = not name
  self.category = name
  for _, btn in ipairs(self.tabs) do
    local should_be_toggled = btn.on_click_self == name
    if btn.toggled ~= should_be_toggled then
      btn:toggle()
    end
  end
  self.current_index = 1
  self.mp_shown = nil
  self:updateTooltips()
end

function UIHireStaff:close()
  self.ui:tutorialStep(2, {2, 3, 4, 5}, 1)
  self.ui:tutorialStep(4, {2, 3}, 1)
  return Window.close(self)
end

function UIHireStaff:afterLoad(old, new)
  Window.afterLoad(self, old, new)
  self:registerKeyHandlers()

  if old < 236 then
    self.white_font = TheApp.gfx:loadFontAndSpriteTable("QData", "Font01V", nil, nil, { apply_ui_scale = true })
    self.face_parts = TheApp.gfx:loadRaw("Face01V", 65, 1350, nil, "Data", "MPalette.dat", false, { flags = DrawFlags.Nearest })
  end
end

return UIHireStaff
