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

--! Timer / clock / watch / countdown dialog for emergencies / level start
--! The timer lasts approximately 100 days, split into 13 segments
class "UIWatch" (Window)

---@class UIWatch: Window
---@operator call: UIWatch
local UIWatch = _G["UIWatch"] ---@type UIWatch

local TICK_DAYS = 100
local TICK_DAYS_EMERGENCY = 52
local TIMER_SEGMENTS = 13

--!param count_type (string) One of: "open_countdown" or "emergency" or "epidemic"
--!param hospital (Hospital) optional; whose countdown it is (default ui.hospital;
--!  in multiplayer co-op it can be another player's)
function UIWatch:UIWatch(ui, count_type, hospital)
  self:Window()

  local app = ui.app

  self.esc_closes = false
  self.modal_class = "open_countdown"
  local Date = _G["Date"] ---@type Date
  if count_type == "emergency" then
    self.tick_rate = math.floor((TICK_DAYS_EMERGENCY * Date.hoursPerDay()) / TIMER_SEGMENTS)
    self.tick_timer = self.tick_rate
  else
    self.tick_rate = math.floor((TICK_DAYS * Date.hoursPerDay()) / TIMER_SEGMENTS)
    self.tick_timer = self.tick_rate  -- Initialize tick timer
  end
  self.open_timer = 12
  self.ui = ui
  self.hospital = hospital or ui.hospital
  self.width = 39
  self.height = 79
  -- (Clear of the mini-map, when that is on; it makes way again when the
  -- mini-map moves: UIWatch:onTick.)
  self.place_x, self.place_y = cth_require("minimap").watchPlace(ui)
  self:setDefaultPosition(self.place_x, self.place_y)
  self.panel_sprites = app.gfx:loadSpriteTable("Data", "Watch01V", true)
  self.epidemic = false
  self.count_type = count_type
  self.active_hover = false
  -- For cycling the list of epidemic/emergency patients which index to use
  self.current_index = nil
  -- The last patient whose dialog was opened by clicking the timer
  self.lastCycledPatient = nil

  local end_sprite = (count_type == "epidemic") and 14 or 16
  self.end_sprite = end_sprite

  local tooltips = {
    ["initial_opening"] = _S.tooltip.watch.hospital_opening,
    ["emergency"]       = _S.tooltip.watch.emergency,
    ["epidemic"]        = _S.tooltip.watch.epidemic,
  }

  if count_type == "epidemic" then
    self.end_button = self:addPanel(end_sprite, 4, 0)
    :makeButton(4, 0, 27, 28, end_sprite + 1, self.toggleVaccinationMode)
    :setTooltip(tooltips[count_type])

    self:addPanel(end_sprite, 4, 0)
    .custom_draw = --[[persistable:epidemic_timer_button]] function(panel, canvas, x, y)
      local s = TheApp.gfx:getUIScale()
      x = x + panel.x * s
      y = y + panel.y * s
      panel.window.panel_sprites:draw(canvas, panel.sprite_index, x, y, { scaleFactor = s })
      if self.active_hover then
        self.panel_sprites:draw(canvas, 15, x, y, { scaleFactor = s })
      end
    end

  elseif count_type ~= "emergency" then
    self.end_button = self:addPanel(end_sprite, 4, 0)
      :makeButton(4, 0, 27, 28, end_sprite + 1, self.buttonEndCountdown)
      :setTooltip(tooltips[count_type])
  end

  local timer_sprite = 13
  if count_type == "epidemic" or count_type == "emergency" then
    self:addPanel(timer_sprite, 0, 28)
      :setTooltip(tooltips[count_type])
      :makeButton(timer_sprite, 0, 25, 50, timer_sprite,
        self.scrollToTimerEventPatient, nil, self.cycleTimerEventPatient)
  else
    self:addPanel(timer_sprite, 0, 28):setTooltip(tooltips[count_type])
    .custom_draw = --[[persistable:open_hospital_timer_button]] function(panel, canvas, x, y)
      local s = TheApp.gfx:getUIScale()
      x = x + panel.x * s
      y = y + panel.y * s
      panel.window.panel_sprites:draw(canvas, panel.sprite_index, x, y, { scaleFactor = s })
      if self.active_hover then
        self.panel_sprites:draw(canvas, 17, x + 4 * s, y - 28 * s, { scaleFactor = s })
      end
    end
  end
  self:addPanel(1, 2, 47)
end

--! The player clicked the button to end the countdown early.
function UIWatch:buttonEndCountdown()
  -- In multiplayer, opening the hospital is shared state: every peer opens
  -- it at the same step.
  local session = TheApp.mp_session
  if session and self.count_type == "initial_opening" then
    -- Only this player's own hospital (a countdown of another one, which
    -- should not be on this screen, opened that player's hospital instead).
    if self.hospital ~= self.ui.hospital then return end
    local index = 1
    for i, h in ipairs(self.ui.app.world.hospitals) do
      if h == self.hospital then index = i end
    end
    session:issue({kind = "open_hospital", hospital = index})
    return
  end
  self:onCountdownEnd()
end

function UIWatch:onCountdownEnd()
  self:close()
  if self.count_type == "emergency" then
    -- Multiplayer co-op: World:_tickCoopOpenings resolves it.
    if not self.ui.app.world.mp_coop then self.hospital:resolveEmergency() end
  elseif self.count_type == "epidemic" then
    -- Multiplayer co-op: World:_tickCoopOpenings ends it, on every peer.
    local epidemic = self.hospital.epidemic
    if epidemic and not self.ui.app.world.mp_coop then
      epidemic:coverUpTimeIsUp()
    end
  elseif self.count_type == "initial_opening" then
    -- In multiplayer co-op the simulation opens the hospital in the same
    -- game hour (World:_tickCoopOpenings); this window only shows it.
    if not self.hospital.opened then self.hospital:open() end
    self.ui:playSound("fanfare.wav")
  end
end

--! The mini-map was put elsewhere (or switched on or off): the watch goes
--! where it stands clear of it now, unless the player dragged the watch.
function UIWatch:onTick()
  local Minimap = cth_require("minimap")
  if self.place_x and not self.dragging and not Minimap.state.moving and
      self.x_original == self.place_x and self.y_original == self.place_y then
    local x, y = Minimap.watchPlace(self.ui)
    if x ~= self.place_x or y ~= self.place_y then
      self.place_x, self.place_y = x, y
      self:setPosition(x, y)
    end
  end
  return Window.onTick(self)
end

function UIWatch:onMouseMove(x, y, dx, dy)
  local s = TheApp.gfx:getUIScale()
  self.active_hover = self:hoverTest(self.active_hover, x, y, 4 * s, 31 * s, 0, 29 * s)
  return Window:onMouseMove(x, y, dx, dy)
end

--! Multiplayer co-op: the countdown runs in the simulation and this window
--! only shows it. Is that countdown over (or gone, e.g. after a repair)? Then
--! the window must not stay on the screen (it stayed, completely red).
function UIWatch:_mpCountdownGone()
  local world = self.ui.app.world
  if not (world and world.mp_coop) or not self.hospital then return false end
  if self.count_type == "emergency" then
    return not self.hospital.mp_emergency_timer
  elseif self.count_type == "epidemic" then
    local epidemic = self.hospital.epidemic
    return not (epidemic and epidemic.timer and not epidemic.timer.closed)
  end
  return false
end

--! Multiplayer: game hours a watch may stay completely red, beyond its last
--! step (tick_rate hours, normally red too), before it closes by itself. The
--! simulation's countdown ends it in time; this is only a safety net for a
--! watch that lost track of it.
UIWatch.MP_MAX_RED_HOURS = 48

--! The watch's picture for the open_timer just counted down to: it is built
--! step by step (the red segments from 11 on, the white face gone at 5).
function UIWatch:_showOpenTimer()
  if self.open_timer == 11 then
    self:addPanel(2, 2, 47, nil, nil, true, DrawFlags.Nearest)
  elseif self.open_timer == 0 then
    self.panels[#self.panels].sprite_index = 0
  elseif self.open_timer < 11 and self.open_timer > 0 then
    self.panels[#self.panels].sprite_index = 13 - self.open_timer
    if self.open_timer == 5 then
      table.remove(self.panels, #self.panels - 1)
    end
  end
end

--! Multiplayer: show the simulation's countdown {tick_rate, tick_timer,
--! open_timer} (a watch made or kept through a load: a repair, a rejoin).
--! Its picture goes through every step down to that point, as if it had
--! counted down here. (Argus and Jan, 2026-11-21: the open_timer set
--! straight away left the red segments out, an almost empty face with only
--! the two hands.) Returns false if this watch is already further on than
--! the countdown (make a new one then).
function UIWatch:mpSetCountdown(countdown)
  local target = countdown.open_timer
  if target > self.open_timer then return false end
  self.tick_rate = countdown.tick_rate
  while self.open_timer > math.max(target, 0) do
    self.open_timer = self.open_timer - 1
    self:_showOpenTimer()
  end
  self.open_timer = target
  self.tick_timer = countdown.tick_timer
  return true
end

function UIWatch:onWorldTick()
  if self:_mpCountdownGone() then
    self:close()
    return
  end
  local world = self.ui.app.world
  if world and world.mp_coop then
    -- (A counter below 0 would never reach 0 again: stuck, all red.)
    if self.tick_timer < 0 then self.tick_timer = 0 end
    if self.open_timer <= 0 then
      self.mp_red_hours = (self.mp_red_hours or 0) + 1
      if self.mp_red_hours > (self.tick_rate or 0) + UIWatch.MP_MAX_RED_HOURS then
        self:close()
        return
      end
    end
  end
  if self.tick_timer == 0 and self.open_timer >= 0 then -- Used for making a smooth animation
    self.tick_timer = self.tick_rate
    self.open_timer = self.open_timer - 1
    self:_showOpenTimer()
  elseif self.open_timer == -1 then -- the timer is at 0 when it is completely red.
    self:onCountdownEnd() -- Countdown terminated, so we open the hospital or ends the epidemic panic
  else
    self.tick_timer = self.tick_timer - 1
  end
end

--[[! The syringe button: vaccination mode on, or off when it is on or looks
on (the vaccination cursor). In multiplayer a repair loads the epidemic from
the shared save with the mode off while this screen may still show it: a
plain toggle then turned it on again instead of ending it.]]
function UIWatch:toggleVaccinationMode()
  local epidemic = self.hospital.epidemic
  if not epidemic then return end
  local looks_on = self.ui.cursor == self.ui.app.gfx:loadMainCursor("epidemic_hover")
  self:setVaccinationMode(not (epidemic.vaccination_mode_active or looks_on))
end

--[[! Vaccination mode on or off: the button, the epidemic and the cursor
agree. Turning it on, the adviser says how it works.
!param on (boolean) ]]
function UIWatch:setVaccinationMode(on)
  local epidemic = self.hospital.epidemic
  if self.end_button then self.end_button:setToggleState(on) end
  if not epidemic then return end
  if on then
    if not epidemic.vaccination_mode_active then epidemic:toggleVaccinationMode() end
    if self.ui.adviser then
      self.ui.adviser:say({text = _S.multiplayer_window.vaccination_mode_hint, priority = 10})
    end
  else
    epidemic:turnOffVaccinationMode()
  end
end

--[[! During an emergency - Cycles through the patient dialogs of all the emergency patients
    ! During an epidemic - Cycles to the first patient who is infected but not vaccinated]]
function UIWatch:cycleTimerEventPatient()
  self.ui:playSound("camclick.wav")
  local hospital = self.hospital

  local UIPatient = _G["UIPatient"] ---@type UIPatient
  if self.count_type == "emergency" then
    local patients = hospital.emergency_patients

    if #patients > 0 then
      if not self.current_index or self.current_index == #patients then
        self.current_index = 1
      else
        self.current_index = self.current_index + 1
      end
      self.lastCycledPatient = patients[self.current_index]
      self.ui:addWindow(UIPatient(self.ui, self.lastCycledPatient))
    end
  else
    for _, infected_patient in ipairs(hospital.epidemic.infected_patients) do
      if not infected_patient.vaccinated and not infected_patient.cured then
        self.lastCycledPatient = infected_patient
        self.ui:addWindow(UIPatient(self.ui, self.lastCycledPatient))
        break
      end
    end
  end
end

--[[! While cycling through timer event patients (@see
  UIWatch:cycleTimerEventPatient) scrolls the screen to centre on the selected patient
  If a patient dialog is open that does not belong to the timer event, does nothing]]
function UIWatch:scrollToTimerEventPatient()
  self.ui:playSound("camclick.wav")
  local patient = self.lastCycledPatient
  -- (One from before a multiplayer repair belongs to the old world.)
  if patient and (patient.world ~= self.ui.app.world or not patient.tile_x) then
    patient, self.lastCycledPatient = nil, nil
  end
  if not patient then
    -- Nobody picked yet (a right-click picks): pick the first one and go
    -- there, so a plain click (a Mac trackpad) shows the patients too.
    self:cycleTimerEventPatient()
    patient = self.lastCycledPatient
    local dialog = patient and self.ui:getWindow(UIPatient)
    if dialog and dialog.patient == patient then dialog:scrollToPatient() end
    return
  end
  if patient then
    -- Current open dialog
    local UIPatient = _G["UIPatient"] ---@type UIPatient
    local current_patient_dialog = self.ui:getWindow(UIPatient)
    if not current_patient_dialog then
      -- Create the dialog but don't add it to the window
      local patient_dialog = UIPatient(self.ui, patient)
      patient_dialog:scrollToPatient()
    elseif patient == current_patient_dialog.patient then
      current_patient_dialog:scrollToPatient()
    end
  end
end

function UIWatch:afterLoad(old, new)
  Window.afterLoad(self, old, new)
  if old < 237 then
    local pnl = self.panels[#self.panels]
    if pnl.sprite_index >= 2 and pnl.sprite_index < 13 then
      pnl.draw_flags = DrawFlags.Nearest
    end
  end
end

return UIWatch
