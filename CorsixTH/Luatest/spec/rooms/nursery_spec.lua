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
require("corsixth")

require("class_test_base")

require("utility")

-- The room definition reads its names from the game strings.
local function any_string()
  return setmetatable({}, {__index = function() return any_string() end})
end
_G["_S"] = _G["_S"] or any_string()
_G["_A"] = _G["_A"] or any_string()

require("room")
require("rooms/nursery")
require("entity")
require("entities.humanoid")
require("entities.humanoids.staff.nurse")
require("entities.humanoids.patient")
require("staff_profile")
require("entities.object")
require("objects/nursery_bed")
local Maternity = require("maternity")
require("mp_session")
local NurseryRoom = _G["NurseryRoom"]
local NurseryBed = _G["NurseryBed"]
local Nurse, Patient, Room, StaffProfile = _G["Nurse"], _G["Patient"], _G["Room"], _G["StaffProfile"]

describe("Pregnancy on a level", function()
  local function config(value, price)
    return {visuals = {[12] = {Value = value}}, expertise = {[14] = {StartPrice = price}}, rooms = {}, objects = {}}
  end

  it("comes only with the option, or by the level itself", function()
    local level = config(0, 0)
    Maternity.setUpLevel(level, false)
    assert.is_false(Maternity.isOn(level))
    Maternity.setUpLevel(level, true)
    assert.is_true(Maternity.isOn(level))
    level = config(3, 0)
    Maternity.setUpLevel(level, false)
    assert.is_true(Maternity.isOn(level))
  end)

  it("gives a birth a price, and keeps the level's own", function()
    local level = config(0, 0)
    Maternity.setUpLevel(level, false)
    assert.are.equal(1000, level.expertise[14].StartPrice)
    level = config(0, 750)
    Maternity.setUpLevel(level, true)
    assert.are.equal(750, level.expertise[14].StartPrice)
  end)

  it("gives an old save the room and the bed", function()
    local level = config(1, 0)
    Maternity.updateOldLevel(level, {rooms = {[31] = {Cost = 2000}}, objects = {[65] = {StartCost = 300}}})
    assert.are.equal(1000, level.expertise[14].StartPrice)
    assert.are.equal(2000, level.rooms[31].Cost)
    assert.are.equal(300, level.objects[65].StartCost)
  end)
end)

describe("Nursery", function()
  local room, nurses, bed, mother, action

  local function newNurse(name)
    local nurse = {name = name, action_queue = {{name = "use_object"}}, seen = true}
    nurse.th = {makeInvisible = function() nurse.seen = false end, makeVisible = function() nurse.seen = true end}
    function nurse:hasLeavingAction() return self.leaving == true end
    function nurse:getCurrentAction() return self.action_queue[1] end
    function nurse:setDynamicInfoText() end
    return nurse
  end

  local function arrive()
    for _, nurse in ipairs(nurses) do nurse.action_queue = {{name = "assist_birth"}} end
  end

  local function birthFor(rounds)
    for _ = 1, rounds do room:motherInBed(mother, bed, action) end
  end

  before_each(function()
    nurses = {newNurse("a"), newNurse("b")}
    bed = {cot = "empty", curtain = false, alarm = false}
    function bed:setAlarm(on) self.alarm = on end
    function bed:setCurtain(closed) self.curtain = closed end
    function bed:isCurtainClosed() return self.curtain end
    function bed:pullCurtain(closing) self.curtain = closing; return true end
    function bed:setCot(state) self.cot = state end
    function bed:showBusy() end
    function bed:showBaby() self.shown = "baby" end
    function bed:showFalseAlarm() self.shown = "false alarm" end
    mother = {setDynamicInfoText = function() end, isTreatmentEffective = function() return true end,
        complicated_birth = false}
    action = {birth_stage = "labour", remaining_work = 10, prolonged_usage = true}
    room = setmetatable({humanoids = {}, staff_member_set = {}, healing_amount = 5,
        room_info = {patients_stay_in_bed = true}}, {__index = NurseryRoom})
    for _, nurse in ipairs(nurses) do
      room.humanoids[nurse] = true
      room.staff_member_set[nurse] = true
    end
    room.humanoidsInOrder = function() return nurses end
    room.doStaffUseCycle = function(_, nurse)
      nurse.th.makeVisible()
      nurse.action_queue = {{name = "meander"}}
    end
    -- (Sending the nurses needs the map: only that they go is of interest here.)
    room.startBirth = function(self, patient, at)
      if self.birth or #self:freeNurses() < 2 then return false end
      for _, nurse in ipairs(nurses) do nurse.action_queue = {{name = "walk"}, {name = "assist_birth"}} end
      self.birth = {patient = patient, bed = at, helpers = {nurses[1], nurses[2]}}
      return true
    end
  end)

  it("goes from labour over the birth to a baby and a rest", function()
    birthFor(2)
    assert.are.equal("ready", action.birth_stage)
    birthFor(2)
    assert.are.equal("birth", action.birth_stage)
    assert.is_false(bed.curtain) -- (the nurses are still on their way)
    arrive()
    birthFor(1)
    assert.is_true(bed.curtain)
    assert.is_false(nurses[1].seen)
    birthFor(59)
    assert.is_true(bed.curtain) -- (they are seen again, and fold it back)
    assert.is_true(nurses[1].seen and nurses[2].seen)
    assert.are.equal("baby", bed.cot)
    assert.is_nil(bed.shown)
    birthFor(1)
    assert.are.equal("rest", action.birth_stage)
    assert.are.equal("baby", bed.shown)
    assert.is_true(mother.treatment_effective)
    assert.is_false(bed.curtain)
    assert.is_true(nurses[1].seen and nurses[2].seen)
    assert.is_nil(room.birth)
    assert.is_true(action.prolonged_usage)
    birthFor(60)
    assert.is_false(action.prolonged_usage)
  end)

  it("leaves the cot empty at a false alarm", function()
    mother.isTreatmentEffective = function() return false end
    birthFor(3)
    arrive()
    birthFor(61)
    assert.are.equal("rest", action.birth_stage)
    assert.are.equal("empty", bed.cot)
    assert.are.equal("false alarm", bed.shown)
    assert.is_false(mother.treatment_effective)
  end)

  it("still has a baby when it was saved before surgeons came", function()
    action.birth_stage, action.remaining_work = "ready", 10
    birthFor(1)
    arrive()
    birthFor(11)
    assert.are.equal("baby", bed.cot)
    assert.is_true(mother.treatment_effective)
  end)

  it("waits for two free nurses", function()
    nurses[2].leaving = true
    birthFor(5)
    assert.are.equal("ready", action.birth_stage)
    nurses[2].leaving = nil
    nurses[1].fired = true
    birthFor(1)
    assert.are.equal("ready", action.birth_stage)
    nurses[1].fired = nil
    birthFor(1)
    assert.are.equal("birth", action.birth_stage)
  end)

  it("stops when a nurse is called away, and keeps what is done", function()
    birthFor(3)
    arrive()
    birthFor(20)
    local left = action.remaining_work
    room.humanoids[nurses[1]] = nil
    nurses[1].action_queue = {{name = "pickup"}}
    birthFor(1)
    assert.are.equal("ready", action.birth_stage)
    assert.are.equal(left, action.remaining_work)
    assert.is_nil(room.birth)
    birthFor(1)
    assert.is_false(bed.curtain)
    assert.is_true(nurses[2].seen)
  end)

  it("is over when a nurse is called away while the curtain is folded back", function()
    birthFor(3)
    arrive()
    birthFor(60)
    nurses[1].action_queue = {{name = "pickup"}}
    birthFor(1)
    assert.are.equal("rest", action.birth_stage)
    assert.are.equal("baby", bed.shown)
    assert.is_false(bed.curtain)
  end)

  it("lets a nurse rest with mothers in bed, but not during a birth", function()
    assert.is_true(room:mayTakeBreak(nurses[1]))
    birthFor(3)
    assert.is_false(room:mayTakeBreak(nurses[1]))
  end)

  it("ends the birth when the mother leaves the bed", function()
    birthFor(3)
    arrive()
    birthFor(2)
    room:motherLeftBed({})
    assert.is_truthy(room.birth)
    room:motherLeftBed(bed)
    assert.is_nil(room.birth)
    assert.is_true(nurses[1].seen)
  end)
end)

describe("A complicated birth", function()
  local room, nurses, surgeon, bed, mother, action, calls, advice

  local function person(name)
    local who = {name = name, seen = true, action_queue = {{name = "use_object"}}}
    who.th = {makeInvisible = function() who.seen = false end, makeVisible = function() who.seen = true end,
        isVisible = function() return who.seen end}
    function who:hasLeavingAction() return self.leaving == true end
    function who:getCurrentAction() return self.action_queue[1] end
    function who:setDynamicInfoText() end
    function who:setType(kind) self.kind = kind end
    function who:isType(kind) return self.kind == kind end
    function who:setNextAction(next_action) self.action_queue = {next_action} end
    function who:queueAction(next_action) self.action_queue[#self.action_queue + 1] = next_action end
    return who
  end

  local function rounds(count)
    for _ = 1, count do room:motherInBed(mother, bed, action) end
  end

  --! The surgeon walks in and stands at the bed.
  local function surgeonComes()
    room.humanoids[surgeon], room.staff_member_set[surgeon] = true, true
    room.emergency.surgeon = surgeon
    surgeon.action_queue = {{name = "assist_birth", stand = function() end}}
    calls.birth = nil
  end

  before_each(function()
    nurses, surgeon = {person("a"), person("b")}, person("s")
    calls, advice = {}, 0
    bed = {cot = "empty", curtain = false, alarm = false}
    function bed:setAlarm(on) self.alarm = on end
    function bed:setCurtain(closed) self.curtain = closed end
    function bed:isCurtainClosed() return self.curtain end
    function bed:pullCurtain(closing) self.curtain = closing; return true end
    function bed:setCot(state) self.cot = state end
    function bed:showBusy() end
    function bed:showBaby() end
    function bed:showFalseAlarm() end
    mother = {setDynamicInfoText = function() end, isTreatmentEffective = function() return true end,
        complicated_birth = true}
    action = {birth_stage = "ready", remaining_work = 60, prolonged_usage = true}
    local dispatcher = {call_queue = {}}
    function dispatcher:callForStaffEachRoom(at, _, key)
      calls[key] = {}
      self.call_queue[at] = calls
    end
    function dispatcher:findSuitableStaff(call) call.searched = (call.searched or 0) + 1 end
    function dispatcher:dropFromQueue(_, key) calls[key] = nil end
    room = setmetatable({humanoids = {}, staff_member_set = {}, healing_amount = 5, maximum_staff = {Midwife = 2},
        room_info = {patients_stay_in_bed = true}, world = {dispatcher = dispatcher},
        hospital = {countStaffOfCategory = function() return 1 end, giveAdvice = function() advice = advice + 1 end}},
        {__index = NurseryRoom})
    for _, nurse in ipairs(nurses) do
      room.humanoids[nurse], room.staff_member_set[nurse] = true, true
    end
    room.humanoidsInOrder = function() return nurses end
    room.doStaffUseCycle = function(_, nurse) nurse.action_queue = {{name = "meander"}} end
    room.createLeaveAction = function() return {name = "walk", is_leaving = true} end
    room.startBirth = function(self, patient, at)
      if self.birth then return false end
      for _, nurse in ipairs(nurses) do nurse.action_queue = {{name = "assist_birth"}} end
      self.birth = {patient = patient, bed = at, helpers = {nurses[1], nurses[2]}}
      return true
    end
    _G["MeanderAction"] = _G["MeanderAction"] or function() return {name = "meander"} end
  end)

  it("calls for a surgeon halfway, and wants one in the room only then", function()
    rounds(30)
    assert.is_false(bed.alarm)
    assert.is_nil(room:getMaximumStaffCriteria().Surgeon)
    rounds(1)
    assert.is_truthy(bed.alarm)
    assert.is_truthy(calls.birth)
    assert.are.equal(1, room:getMaximumStaffCriteria().Surgeon)
    assert.are.equal(2, room:getMaximumStaffCriteria().Midwife)
    assert.are.equal(1, advice)
    rounds(60) -- (nothing goes on without the surgeon, who is looked for again)
    assert.are.equal(30, action.remaining_work)
    assert.is_true(calls.birth.searched > 1)
  end)

  it("goes on with the surgeon, who leaves after a look at the baby", function()
    rounds(40)
    surgeonComes()
    rounds(1)
    assert.is_false(bed.alarm)
    assert.is_false(surgeon.seen)
    assert.are.equal("Surgeon", surgeon.kind)
    rounds(30)
    assert.are.equal("baby", bed.cot)
    assert.is_true(surgeon.seen)
    assert.is_nil(mother.unattended_birth)
    assert.is_nil(room:getMaximumStaffCriteria().Surgeon)
    assert.are.equal("assist_birth", surgeon:getCurrentAction().name)
    rounds(20)
    assert.is_true(surgeon:getCurrentAction().is_leaving)
    assert.is_nil(room.emergency)
  end)

  it("takes the nurses much longer alone when no surgeon comes in time", function()
    rounds(31 + 600)
    assert.is_true(mother.unattended_birth)
    assert.is_false(bed.alarm)
    assert.is_nil(calls.birth)
    assert.is_nil(room:getMaximumStaffCriteria().Surgeon)
    assert.are.equal("birth", action.birth_stage)
    rounds(330)
    assert.are.equal("baby", bed.cot)
  end)

  it("calls again when the surgeon is taken away", function()
    rounds(35)
    surgeonComes()
    rounds(10)
    local left = action.remaining_work
    room.humanoids[surgeon] = nil
    surgeon.action_queue = {{name = "pickup"}}
    rounds(12)
    assert.is_truthy(bed.alarm)
    assert.is_truthy(calls.birth)
    assert.are.equal(left, action.remaining_work)
  end)

  it("is over when the mother leaves", function()
    rounds(35)
    surgeonComes()
    rounds(2)
    room:motherLeftBed(bed)
    assert.is_nil(room.emergency)
    assert.is_nil(room.birth)
    assert.is_true(surgeon:getCurrentAction().is_leaving)
  end)

  it("never counts the surgeon as one of the nurses", function()
    rounds(35)
    surgeonComes()
    surgeon.action_queue = {{name = "use_object"}}
    room.humanoidsInOrder = function() return {surgeon, nurses[1], nurses[2]} end
    for _, nurse in ipairs(nurses) do nurse.action_queue = {{name = "use_object"}} end
    assert.are.same({nurses[1], nurses[2]}, room:freeNurses())
  end)

  it("is no more than a false alarm when there is no baby", function()
    mother.isTreatmentEffective = function() return false end
    rounds(62)
    assert.is_nil(room.emergency)
    assert.are.equal("rest", action.birth_stage)
    assert.are.equal("empty", bed.cot)
  end)

  it("is rarer after research, and never stops", function()
    local app = _G["TheApp"]
    local bed_type = {}
    _G["TheApp"] = {objects = {nursery_bed = bed_type}}
    local function risk(improved)
      return Maternity.complicationRisk({research = {research_progress = {[bed_type] = {strength_imp = improved}}}})
    end
    local risks = {risk(0), risk(1), risk(4), risk(9)}
    _G["TheApp"] = app
    assert.are.same({25, 20, 5, 5}, risks)
  end)
end)

describe("A mother's bump", function()
  it("has a picture in the sheet for every step it is seen in", function()
    local tab = assert(io.open("../Bitmap/mother_bump.tab", "rb"))
    local pictures = tab:seek("end") / 6 - 1 -- (the first is a dummy)
    tab:close()
    for animation, runs in pairs(require("maternity_bump").steps) do
      for _, run in ipairs(runs) do
        assert.is_true(run[1] > 0 and run[2] <= pictures, "animation " .. animation)
      end
    end
  end)

  it("gives way to a baby in a sling, light or dark", function()
    local sling = require("maternity_sling")
    local tab = assert(io.open("../Bitmap/mother_sling.tab", "rb"))
    assert.are.equal(2 * sling.pictures, tab:seek("end") / 6 - 1)
    tab:close()
    for animation, runs in pairs(sling.steps) do
      for _, run in ipairs(runs) do
        assert.is_true(run[1] > 0 and run[2] <= sling.pictures, "animation " .. animation)
      end
    end
  end)

  it("has the colours of her jacket, also those of multiplayer", function()
    local greys = {} -- a game palette of greys, 0 to 63
    for i = 0, 255 do greys[i + 1] = string.rep(string.char(math.floor(i / 4)), 3) end
    local data = table.concat(greys)
    local jackets = require("maternity_bump").jackets
    for clothes, shades in pairs(jackets) do
      local palette = Maternity.bumpPalette(data, clothes)
      assert.are.equal(768, #palette)
      for i, shade in ipairs(shades) do
        assert.are.equal(greys[shade + 1], palette:sub(i * 3 + 1, i * 3 + 3))
      end
    end
    local maps = MultiplayerSession.shirtMaps(data)
    for colour, clothes in pairs({[5] = 6, [6] = 6, [7] = 4, [8] = 2}) do
      local palette = Maternity.bumpPalette(data, clothes, colour)
      assert.are.equal(768, #palette)
      for i, shade in ipairs(jackets[clothes]) do
        assert.are.equal(greys[maps[colour]:byte(shade + 1) + 1], palette:sub(i * 3 + 1, i * 3 + 3))
      end
    end
  end)
end)

describe("The curtain of a bed", function()
  local bed, pictures
  before_each(function()
    pictures = {}
    bed = setmetatable({curtain = false, updateExtras = function(self) pictures[#pictures + 1] = self.curtain end},
        {__index = NurseryBed})
  end)

  it("is pulled round it, and folded back", function()
    local rounds = 1
    while not bed:pullCurtain(true) do rounds = rounds + 1 end
    assert.are.equal(45, rounds)
    assert.is_true(bed:isCurtainClosed())
    assert.are.same({12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 3}, pictures)
    bed:setCurtain(true)
    assert.are.equal(4, bed.curtain)
    rounds, pictures = 1, {}
    while not bed:pullCurtain(false) do rounds = rounds + 1 end
    assert.are.equal(45, rounds)
    assert.are.same({22, 21, 20, 19, 18, 17, 16, 15, 14, 13, 12, false}, pictures)
    assert.is_true(bed:pullCurtain(false))
  end)

  it("can change its way", function()
    for _ = 1, 10 do bed:pullCurtain(true) end
    for _ = 1, 9 do assert.is_false(bed:pullCurtain(false)) end
    assert.is_true(bed:pullCurtain(false))
    assert.is_false(bed.curtain)
  end)
end)

describe("Check-ups of a mother", function()
  local mother, built
  before_each(function()
    built = {}
    mother = setmetatable({available_diagnosis_rooms = {"general_diag", "scanner", "ultrascan", "blood_machine"},
        disease = require("diseases/pregnant"),
        world = {findRoomNear = function(_, _, id) return built[id] end}}, {__index = Patient})
  end)
  local function visit(place) return table.remove(mother.available_diagnosis_rooms, place) end

  it("are a general diagnosis and one scan", function()
    built.general_diag, built.scanner, built.ultrascan, built.blood_machine = true, true, true, true
    assert.are.equal("general_diag", visit(mother:getNextCheckUp()))
    assert.are.equal("ultrascan", visit(mother:getNextCheckUp()))
    assert.is_nil(mother:getNextCheckUp())
  end)

  it("are only in the rooms there are", function()
    assert.is_nil(mother:getNextCheckUp())
    built.scanner = true
    assert.are.equal("scanner", visit(mother:getNextCheckUp()))
    assert.is_nil(mother:getNextCheckUp())
    mother.disease = {}
    assert.is_nil(mother:getNextCheckUp())
  end)
end)

describe("Mothers", function()
  local world, hospital, nursery
  before_each(function()
    hospital = {patients = {}}
    nursery = {room_info = {id = "nursery"}, hospital = hospital, is_active = true}
    world = {available_diseases = {pregnant = {}}, rooms = {nursery},
        map = {level_config = {visuals_available = {[12] = {Value = 0}}}},
        date = function() return {monthOfGame = function() return 3 end} end}
  end)
  local function often(n)
    local count = 0
    for _ = 1, n do
      if Maternity.motherComesNext(world, hospital) then count = count + 1 end
    end
    return count
  end

  it("come to a hospital with an open Nursery, at once and then often", function()
    assert.are.equal(20, often(20))
    hospital.had_mother = true
    local count = often(4000)
    assert.is_true(count > 680 and count < 920)
  end)

  it("are no more than others without one", function()
    nursery.is_active = false
    assert.are.equal(0, often(100))
    nursery.is_active, nursery.hospital = true, {}
    assert.are.equal(0, often(100))
    nursery.hospital, world.available_diseases = hospital, {}
    assert.are.equal(0, often(100))
    world.available_diseases = {pregnant = {}}
    world.map.level_config.visuals_available[12].Value = 3 -- (from the fourth month)
    assert.are.equal(0, often(100))
  end)

  it("come to the front hospital of TRIAGE when another one has a Nursery", function()
    local back = {patients = {}}
    nursery.hospital = back
    world.hospitals = {hospital, back}
    world.mp_coop, world.mp_triage = {players = 2}, {front = 1, players = 2, owners = {}}
    assert.are.equal(20, often(20))
    for i = 1, 3 do back.patients[i] = {disease = {id = "pregnant"}} end
    assert.are.equal(0, often(100))
  end)

  it("are never an emergency in multiplayer", function()
    assert.is_true(Maternity.mayBeEmergency(world, {id = "pregnant"}))
    world.mp_coop = {players = 2}
    assert.is_false(Maternity.mayBeEmergency(world, {id = "pregnant"}))
    assert.is_true(Maternity.mayBeEmergency(world, {id = "gut_rot"}))
  end)

  it("do not crowd the Nursery", function()
    for i = 1, 3 do hospital.patients[i] = {disease = {id = "pregnant"}} end
    hospital.patients[4] = {disease = {id = "gut_rot"}}
    assert.are.equal(0, often(100))
    hospital.patients[1].going_home = true
    assert.are.equal(20, often(20))
  end)
end)

describe("Midwives", function()
  local world
  local function nurse(midwife)
    local profile = StaffProfile(world, "Nurse", "Nurse")
    profile.skill = 0.5
    profile.wage = profile:getFairWage()
    if midwife then profile:setMidwife() end
    return profile
  end
  local function inRoom(required, people)
    local humanoids = {}
    for _, one in ipairs(people) do humanoids[one] = true end
    return setmetatable({humanoids = humanoids, room_info = {required_staff = required},
        isRoomStaffMember = function() return true end}, {__index = Room})
  end
  local function person(midwife)
    local staff = setmetatable({humanoid_class = "Nurse", profile = nurse(midwife), action_queue = {}}, {__index = Nurse})
    staff.isLeaving = function() return false end
    return staff
  end

  before_each(function()
    world = {app = {config = {language = "English"}}, map = {level_config = {
      visuals = {[12] = {Value = 1}},
      staff = {[0] = {MinSalary = 60}},
      staff_levels = {[0] = {MidwRate = 4}},
      gbv = {SalaryAdd = {{}, {}, -30, 30, 40, 30, 100, 20, 20}, SalaryAbilityDivisor = 10,
          DoctorThreshold = 250, ConsultantThreshold = 750},
    }}}
  end)

  it("earn more than other nurses", function()
    assert.are.equal(110, nurse(false).wage)
    assert.are.equal(130, nurse(true).wage)
  end)

  it("can always be hired where there is pregnancy, and only there", function()
    local list = {nurse(false), nurse(true), nurse(false)}
    Maternity.ensureMidwives(world, list)
    assert.is_nil(list[1].is_midwife)
    assert.are.equal(1.0, list[3].is_midwife)
    world.map.level_config.visuals[12].Value = 0
    list = {nurse(false), nurse(false)}
    Maternity.ensureMidwives(world, list)
    assert.is_nil(list[1].is_midwife or list[2].is_midwife)
  end)

  it("can be hired by every hospital when all share one list", function()
    world.mp_coop = {players = 2, staff_shared = true}
    local list = {nurse(false), nurse(true), nurse(false), nurse(false), nurse(false)}
    Maternity.ensureMidwives(world, list)
    local midwives = 0
    for _, profile in ipairs(list) do if profile.is_midwife == 1.0 then midwives = midwives + 1 end end
    assert.are.equal(4, midwives)
    world.mp_coop.staff_shared = nil
    assert.are.equal(2, Maternity.midwivesToHire(world))
  end)

  it("have their settings on a level with hiring lists of its own", function()
    local config = {visuals = {[12] = {Value = 0}}, staff_levels = {[0] = {Nurses = 3}}, gbv = {SalaryAdd = {}}}
    Maternity.setUpLevel(config, false)
    assert.is_nil(config.staff_levels[0].MidwRate)
    Maternity.setUpLevel(config, true)
    assert.are.equal(4, config.staff_levels[0].MidwRate)
    assert.are.equal(20, config.gbv.SalaryAdd[9])
  end)

  it("count as nurses too, but other nurses not as midwives", function()
    local one, other = person(true), person(false)
    assert.is_true(Nurse.fulfillsCriterion(one, "Nurse"))
    assert.is_true(Nurse.fulfillsCriterion(one, "Midwife"))
    assert.is_true(Nurse.fulfillsCriterion(other, "Nurse"))
    assert.is_false(Nurse.fulfillsCriterion(other, "Midwife"))
    assert.is_false(Nurse.fulfillsCriterion(one, "Surgeon"))
    local nursery = inRoom({Midwife = 2}, {})
    assert.is_true(nursery:testStaffCriteria({Midwife = 2}, one))
    assert.is_false(nursery:testStaffCriteria({Midwife = 2}, other))
    assert.is_true(nursery:testStaffCriteria({Nurse = 1}, one))
  end)

  it("are made of the nurses in a Nursery of an old save", function()
    local config = world.map.level_config
    config.staff_levels[0].MidwRate, config.gbv.SalaryAdd[9] = nil, nil
    local nursery = {room_info = {id = "nursery"}, maximum_staff = {Nurse = 3}}
    local ward = {room_info = {id = "ward"}, maximum_staff = {Nurse = 1}}
    local one, resting, other = person(false), person(false), person(false)
    one.in_room, resting.last_room, other.in_room = nursery, nursery, ward
    for _, staff in ipairs({one, resting, other}) do staff.updateDynamicInfo = function() end end
    world.available_rooms = {nursery = {}}
    world.available_staff = {Nurse = {nurse(false), nurse(false)}}
    world.hospitals = {{staff = {one, resting, other}}}
    world.rooms = {nursery, ward}
    local dropped = {}
    world.dispatcher = {dropFromQueue = function(_, room, key) dropped[key] = room end}
    Maternity.updateOldStaff(world)
    assert.are.same({Midwife = 3}, nursery.maximum_staff)
    assert.are.same({Nurse = 1}, ward.maximum_staff)
    assert.are.equal(1.0, one.profile.is_midwife)
    assert.are.equal(110, one.profile.wage)
    assert.are.equal(1.0, resting.profile.is_midwife)
    assert.is_nil(other.profile.is_midwife)
    assert.are.equal(1.0, world.available_staff.Nurse[1].is_midwife)
    assert.are.equal(nursery, dropped.Nurse2)
  end)
end)
