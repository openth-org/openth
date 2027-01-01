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

require("room")
require("rooms/nursery")
local Maternity = require("maternity")
require("mp_session")
local NurseryRoom = _G["NurseryRoom"]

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
    bed = {cot = "empty", curtain = false}
    function bed:setCurtain(closed) self.curtain = closed end
    function bed:setCot(state) self.cot = state end
    function bed:showBusy() end
    function bed:showBaby() self.shown = "baby" end
    function bed:showFalseAlarm() self.shown = "false alarm" end
    mother = {setDynamicInfoText = function() end, isTreatmentEffective = function() return true end}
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
    assert.are.equal("rest", action.birth_stage)
    assert.are.equal("baby", bed.cot)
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
    birthFor(60)
    assert.are.equal("rest", action.birth_stage)
    assert.are.equal("empty", bed.cot)
    assert.are.equal("false alarm", bed.shown)
    assert.is_false(mother.treatment_effective)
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
    assert.is_false(bed.curtain)
    assert.is_nil(room.birth)
    assert.is_true(nurses[2].seen)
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
