--[[ Copyright (c) 2027 Jan Bakalar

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

-- Mothers give birth here. The Nursery works as a ward (staff with a desk
-- each, patients who stay in bed when a nurse goes), with a birth on top. Its
-- nurses are midwives (StaffProfile:setMidwife).
-- Some births are complicated: then the room calls for a surgeon as well, who
-- has to come in time. Nobody dies if none does.
cth_require("rooms.ward")

local room = {}
room.id = "nursery"
room.level_config_id = 31
room.class = "NurseryRoom"
room.name = _S.rooms_short.nursery
room.tooltip = _S.tooltip.rooms.nursery
room.long_name = _S.rooms_long.nursery
room.objects_additional = {
  "extinguisher",
  "radiator",
  "plant",
  "desk",
  "bin",
  "sink",
  "nursery_bed" }
room.objects_needed = { desk = 2, sink = 1, nursery_bed = 1 }
room.build_preview_animation = 910
room.categories = {
  treatment = 5,
}
room.minimum_size = 6
room.wall_type = "yellow"
room.floor_tile = 22
room.swing_doors = true
room.patients_stay_in_bed = true
room.only_with_pregnancy = true
-- (No call_sound: there is no announcement for it.)
room.required_staff = {
  Midwife = 2,
}

local WardRoom = _G["WardRoom"] ---@type WardRoom

class "NurseryRoom" (WardRoom)

---@class NurseryRoom: WardRoom
---@field birth (table?) The birth going on: {patient, bed, helpers}. One at a time.
---@field emergency (table?) A complicated birth: {patient, bed, time_left, surgeon, closed (none is wanted any more)}.
---@operator call: NurseryRoom
local NurseryRoom = _G["NurseryRoom"] ---@type NurseryRoom

local HELPERS = 2
-- How much there is to do, in rounds of the animation of a patient in bed (one
-- is about an hour, so 50 a day):
-- a birth and a rest take one off each round, labour what the nurses manage.
local LABOUR_MIN, LABOUR_MAX = 100, 300
local BIRTH_WORK = 60
local REST_WORK = 60
local BUSY_EVERY = 6 -- rounds between two stars, and a move of the curtain
-- A complicated birth, in the same rounds.
local HALF_WORK = BIRTH_WORK / 2 -- what is left to do when it shows
local SURGEON_TIME = 600 -- how long it waits for a surgeon
local ALONE_WORK = 300 -- more to do for the nurses when none came
local ADMIRE_WORK = 20 -- of her rest: the surgeon looks at the baby, then goes
local SURGEON_CALL = "birth" -- (the call's key in the dispatcher)

function NurseryRoom:NurseryRoom(...)
  self:WardRoom(...)
end

function NurseryRoom:roomFinished()
  local fx, fy = self:getEntranceXY(true)
  local beds, desks = 0, 0
  for object, _ in pairs(self.world:findAllObjectsNear(fx, fy)) do
    local id = object.object_type.id
    if id == "nursery_bed" then beds = beds + 1 end
    if id == "desk" then desks = desks + 1 end
  end
  self.maximum_staff = { Midwife = desks }
  self.maximum_patients = beds
  if self.hospital:countStaffOfCategory("Midwife", HELPERS) < HELPERS then
    self.hospital:giveAdvice({_A.room_requirements.nursery_need_two_midwives})
  elseif self.hospital:countStaffOfCategory("Surgeon", 1) == 0 then
    self.hospital:giveAdvice({_A.room_requirements.nursery_need_surgeon})
  end
  Room.roomFinished(self)
end

--! The nurses, and a surgeon while a birth needs one. (Not in required_staff:
--! without one the nurses still do the other births.)
function NurseryRoom:getMaximumStaffCriteria()
  if self.emergency and not self.emergency.closed then
    return { Midwife = self.maximum_staff.Midwife, Surgeon = 1 }
  end
  return self.maximum_staff
end

function NurseryRoom:commandEnteringStaff(staff)
  local emergency = self.emergency
  if class.is(staff, Nurse) or not emergency then
    return WardRoom.commandEnteringStaff(self, staff)
  end
  -- The surgeon, called or brought by the player: straight to the bed.
  self.staff_member_set[staff] = true
  emergency.surgeon = staff
  self.world.dispatcher:dropFromQueue(self, SURGEON_CALL)
  local place = self:helperPlaces(staff, emergency.bed)[HELPERS + 1]
  staff:setNextAction(WalkAction(place[1], place[2]))
  staff:queueAction(AssistBirthAction(place[3]))
  staff.dealing_with_patient = true
  Room.commandEnteringStaff(self, staff, true)
  staff:setDynamicInfoText(_S.dynamic_info.staff.actions.assisting_birth)
end

--! Enough nurses are here; a surgeon may still be on the way.
function NurseryRoom:dropStaffCalls()
  for i = 1, HELPERS do self.world.dispatcher:dropFromQueue(self, "Midwife" .. i) end
end

function NurseryRoom:commandEnteringPatient(patient)
  local bed, pat_x, pat_y = self.world:findFreeObjectNearToUse(patient, "nursery_bed")
  if not bed then
    patient:setNextAction(self:createLeaveAction())
    patient:queueAction(self:createEnterAction(patient))
    self.world:gameLog("Warning: A patient was called into the nursery even though there are no free beds.")
    return Room.commandEnteringPatient(self, patient)
  end

  bed.reserved_for = patient
  patient:walkTo(pat_x, pat_y)
  local bed_action = UseObjectAction(bed):setProlongedUsage(true)
      :setLoopCallback(--[[persistable:nursery_bed_loop_callback]] function(action)
        self:motherInBed(patient, bed, action)
      end)
      :setAfterUse(--[[persistable:nursery_bed_after_use]] function()
        self:dealtWithPatient(patient)
      end)
  bed_action.birth_stage = "labour"
  bed_action.remaining_work = math.random(LABOUR_MIN, LABOUR_MAX)
  patient:queueAction(bed_action)
  return Room.commandEnteringPatient(self, patient)
end

--! A round of the mother's time in bed: labour, then a birth as soon as two
--! nurses are free for it, then a rest.
--!param action (UseObjectAction) Hers; its birth_stage is "labour", "ready"
--! (waiting for the nurses), "birth" or "rest".
function NurseryRoom:motherInBed(patient, bed, action)
  local actions = _S.dynamic_info.patient.actions
  local stage = action.birth_stage
  local emergency = self.emergency
  if emergency and emergency.patient ~= patient then emergency = nil end
  if emergency and not emergency.closed then self:waitForSurgeon(action) end

  if stage == "labour" then
    patient:setDynamicInfoText(actions.in_labour)
    action.remaining_work = action.remaining_work - self.healing_amount
    if action.remaining_work <= 0 then
      action.birth_stage = "ready"
      action.remaining_work = BIRTH_WORK
    end
  elseif stage == "ready" then
    patient:setDynamicInfoText(actions.waiting_for_midwives)
    if bed.curtain then bed:pullCurtain(false) end -- (the midwives were called away)
    if self:startBirth(patient, bed) then action.birth_stage = "birth" end
  elseif stage == "birth" then
    self:continueBirth(patient, bed, action)
  else
    action.remaining_work = action.remaining_work - 1
    if emergency and action.remaining_work <= REST_WORK - ADMIRE_WORK then self:endEmergency() end
    if action.remaining_work <= 0 then action.prolonged_usage = false end
  end
end

--! Whether a nurse or surgeon is at a birth or on the way to the bed.
local function isHelping(nurse)
  if nurse.fired then return false end
  for _, action in ipairs(nurse.action_queue) do
    if action.is_leaving then return false end
    if action.name == "assist_birth" then return true end
  end
  return false
end

--! The nurses who could help at a birth now, always in the same order.
function NurseryRoom:freeNurses()
  local surgeon = self.emergency and self.emergency.surgeon
  local nurses = {}
  for _, humanoid in ipairs(self:humanoidsInOrder()) do
    if self.staff_member_set[humanoid] and humanoid ~= surgeon and not humanoid.fired and not humanoid:hasLeavingAction() and
        not humanoid.going_to_staffroom and not isHelping(humanoid) then
      nurses[#nurses + 1] = humanoid
    end
  end
  return nurses
end

--! Where the helpers stand: where the mother got into the bed, and other
--! tiles beside it if there are some to walk on. The last place is the surgeon's.
--!return (table) {{x, y, direction of the bed}, ...}
function NurseryRoom:helperPlaces(nurse, bed)
  local front_x, front_y = bed:getPartTile("front")
  local function place(x, y)
    local dx, dy = x - front_x, y - front_y
    local direction = dx > 0 and "west" or dy > 0 and "north" or dx < -1 and "east" or "south"
    return {x, y, direction}
  end
  local use = bed.object_type.orientations[bed.direction].use_position
  local first = place(bed.tile_x + use[1], bed.tile_y + use[2])
  local map = self.world.map.th
  local places = {first}
  for _, offset in ipairs({{0, 1}, {1, 0}, {-1, 1}, {1, -1}, {-2, 0}, {0, -2}, {-2, -1}, {-1, -2},
      {-2, 1}, {1, -2}, {1, 1}, {-2, -2}}) do -- (the corners last)
    local x, y = front_x + offset[1], front_y + offset[2]
    if #places <= HELPERS and (x ~= first[1] or y ~= first[2]) and self.world:getRoom(x, y) == self and
        map:getCellFlags(x, y).passable and
        self.world:getPathDistance(nurse.tile_x, nurse.tile_y, x, y) then
      places[#places + 1] = place(x, y)
    end
  end
  while #places <= HELPERS do places[#places + 1] = first end
  return places
end

--! Send two nurses to the mother's bed.
--!return (boolean) Whether they go: two are free and no other birth goes on.
function NurseryRoom:startBirth(patient, bed)
  if self.birth then return false end
  local emergency = self.emergency
  if emergency and not emergency.closed and emergency.patient ~= patient then return false end
  local nurses = self:freeNurses()
  if #nurses < HELPERS then return false end
  local helpers = {}
  local places = self:helperPlaces(nurses[1], bed)
  for i = 1, HELPERS do
    local nurse, place = nurses[i], places[i]
    helpers[i] = nurse
    nurse:setNextAction(WalkAction(place[1], place[2]))
    nurse:queueAction(AssistBirthAction(place[3]))
    nurse.dealing_with_patient = true
    nurse:setDynamicInfoText(_S.dynamic_info.staff.actions.assisting_birth)
  end
  self.birth = {patient = patient, bed = bed, helpers = helpers}
  return true
end

--! A round of a birth. It waits until both nurses are there, and starts
--! again with other ones if one was called away; what is done stays done.
function NurseryRoom:continueBirth(patient, bed, action)
  local birth = self.birth
  local all_there = true
  for _, nurse in ipairs(birth.helpers) do
    if not self.humanoids[nurse] or not isHelping(nurse) then
      self:showHelpers(bed)
      if action.remaining_work <= 0 then -- (only the curtain was left to do)
        bed:setCurtain(false)
        self:finishBirth(patient, bed, action)
        return
      end
      self:endBirth()
      action.birth_stage = "ready"
      return
    end
    all_there = all_there and nurse:getCurrentAction().name == "assist_birth"
  end
  if not all_there then return end

  if action.remaining_work <= 0 then
    if bed:pullCurtain(false) then self:finishBirth(patient, bed, action) end
    return
  end
  local actions = _S.dynamic_info.patient.actions
  if not bed:isCurtainClosed() then
    if not bed:pullCurtain(true) then return end
    for _, nurse in ipairs(birth.helpers) do nurse.th:makeInvisible() end
  end
  local emergency = self.emergency
  if emergency and not emergency.closed then
    local surgeon = self:surgeonAtBed()
    if not surgeon then
      patient:setDynamicInfoText(actions.needs_surgeon)
      return
    end
    bed:setAlarm(false)
    -- (Nobody sees how surgeons get into their green clothes. What they wear
    -- tells whether they did, not whether they are seen: a multiplayer game
    -- may hide them on one computer only, MultiplayerSession:hideLocally.)
    surgeon.th:makeInvisible()
    if not surgeon:isType("Surgeon") then
      surgeon:setType("Surgeon")
      surgeon:getCurrentAction():stand(surgeon)
    end
  end
  patient:setDynamicInfoText(patient.unattended_birth and actions.no_surgeon_came or actions.giving_birth)
  action.remaining_work = action.remaining_work - 1
  if action.remaining_work == HALF_WORK and action.baby == nil then
    action.baby = patient:isTreatmentEffective()
    if action.baby and self:isComplicated(patient) then
      self:callSurgeon(patient, bed)
      return
    end
  end
  if action.remaining_work > 0 then
    if action.remaining_work % BUSY_EVERY == 0 then
      bed:setCurtain(true)
      bed:showBusy()
    end
    return
  end
  -- It is over, and the curtain is folded back from now on.
  self:showHelpers(bed)
  if emergency then emergency.closed = true end -- (the surgeon goes a little later)
  -- (Decided before she gets up, so that the cot shows it; Patient:treatDisease uses it.
  -- Not yet decided halfway in a save from before the surgeons.)
  if action.baby == nil then action.baby = patient:isTreatmentEffective() end
  patient.treatment_effective = action.baby
  if action.baby then bed:setCot("baby", patient) end
end

--! The curtain is open again: there is a baby, or it was a false alarm.
function NurseryRoom:finishBirth(patient, bed, action)
  local actions = _S.dynamic_info.patient.actions
  if patient.treatment_effective then
    bed:showBaby()
    patient:setDynamicInfoText(actions.with_baby)
  else
    bed:showFalseAlarm()
    patient:setDynamicInfoText(actions.false_alarm)
  end
  self:endBirth()
  action.birth_stage = "rest"
  action.remaining_work = REST_WORK
end

--! No birth goes on any more: the nurses still at the bed work on.
function NurseryRoom:endBirth()
  local birth = self.birth
  self.birth = nil
  for _, nurse in ipairs(birth and birth.helpers or {}) do
    nurse.dealing_with_patient = nil
    if self.humanoids[nurse] and isHelping(nurse) then
      nurse:setDynamicInfoText("")
      self:doStaffUseCycle(nurse)
    end
  end
end

--! Whether a birth has complications. Decided once for each mother.
function NurseryRoom:isComplicated(patient)
  if patient.complicated_birth == nil then
    patient.complicated_birth = math.random(1, 100) <=
        corsixth.require("maternity").complicationRisk(self.hospital)
  end
  return patient.complicated_birth
end

--! Complications: call for a surgeon, and put up the sign over the curtain.
function NurseryRoom:callSurgeon(patient, bed)
  self.emergency = {patient = patient, bed = bed, time_left = SURGEON_TIME}
  bed:setAlarm(true)
  local employed = self.hospital:countStaffOfCategory("Surgeon", 1) > 0
  self.hospital:giveAdvice({employed and _A.warnings.nursery_surgeon_needed or _A.warnings.nursery_no_surgeon})
  self:lookForSurgeon()
end

--! Send the nearest free surgeon, if there is one now.
function NurseryRoom:lookForSurgeon()
  local dispatcher = self.world.dispatcher
  local calls = dispatcher.call_queue[self]
  local call = calls and calls[SURGEON_CALL]
  if not call then
    dispatcher:callForStaffEachRoom(self, "Surgeon", SURGEON_CALL)
  elseif not call.assigned then
    dispatcher:findSuitableStaff(call)
  end
end

--! A round of a complicated birth: without a surgeon in the room the time runs
--! out, and the nurses have to manage alone.
--!param action (UseObjectAction) The mother's.
function NurseryRoom:waitForSurgeon(action)
  local emergency = self.emergency
  local surgeon, bed = emergency.surgeon, emergency.bed
  if surgeon and self.humanoids[surgeon] and isHelping(surgeon) then return end
  emergency.surgeon = nil -- (or called away again)
  emergency.time_left = emergency.time_left - 1
  if emergency.time_left > 0 then
    if emergency.time_left % BUSY_EVERY == 0 then
      self:lookForSurgeon()
      bed:setAlarm(true)
      if bed:isCurtainClosed() then
        bed:setCurtain(true)
        bed:showBusy()
      end
    end
    return
  end
  emergency.closed = true
  bed:setAlarm(false)
  self.world.dispatcher:dropFromQueue(self, SURGEON_CALL)
  emergency.patient.unattended_birth = true -- (Patient:treatDisease)
  action.remaining_work = action.remaining_work + ALONE_WORK
  self.hospital:giveAdvice({_A.warnings.nursery_surgeon_too_late})
end

--!return (Staff) The surgeon who stands at the bed of a complicated birth, or nil.
function NurseryRoom:surgeonAtBed()
  local surgeon = self.emergency and self.emergency.surgeon
  if surgeon and self.humanoids[surgeon] and surgeon:getCurrentAction().name == "assist_birth" then
    return surgeon
  end
end

--! Those behind the curtain are seen again before it is folded back: a
--! surgeon in green, and the nurses who did not go (AssistBirthAction).
function NurseryRoom:showHelpers(bed)
  for _, nurse in ipairs(self.birth and self.birth.helpers or {}) do nurse.th:makeVisible() end
  local surgeon = self:surgeonAtBed()
  if surgeon and self.emergency.bed == bed then surgeon.th:makeVisible() end
end

--! The complicated birth is over, or its mother is gone: the surgeon goes.
--! (Nobody in a room with patients counts as free, so the next call would not
--! find a surgeon who stayed.)
function NurseryRoom:endEmergency()
  local emergency = self.emergency
  self.emergency = nil
  emergency.bed:setAlarm(false)
  self.world.dispatcher:dropFromQueue(self, SURGEON_CALL)
  local surgeon = emergency.surgeon
  if surgeon and self.humanoids[surgeon] and isHelping(surgeon) then
    surgeon.dealing_with_patient = nil
    surgeon:setDynamicInfoText("")
    surgeon:setNextAction(self:createLeaveAction())
    surgeon:queueAction(MeanderAction())
  end
end

--! The bed is free again (NurseryBed:removeUser).
function NurseryRoom:motherLeftBed(bed)
  if self.birth and self.birth.bed == bed then self:endBirth() end
  if self.emergency and self.emergency.bed == bed then self:endEmergency() end
end

function NurseryRoom:onHumanoidLeave(humanoid)
  -- (Whoever was at a birth, and however they were called away.)
  if class.is(humanoid, Staff) then humanoid.dealing_with_patient = nil end
  WardRoom.onHumanoidLeave(self, humanoid)
end

--! Whether a nurse or surgeon may take a break now: not in the middle of a birth.
function NurseryRoom:mayTakeBreak(staff)
  return not isHelping(staff)
end

return room
