--[[ Copyright (c) 2026 OpenTH contributors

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
require("rooms/training")

--[[ A room the player asked to edit closes and sends everybody out; the
  editor opens once it is empty. A doctor put into a closed training room
  (picked up and dropped in) sat down and stayed, so the room never emptied
  and the edit waited for good (Jan's game on eu1, 2026-12-16). ]]
describe("Training room waiting to be edited", function()
  local saved

  before_each(function()
    saved = {Doctor = _G.Doctor, MeanderAction = _G.MeanderAction, class_is = class.is}
    _G.Doctor = {}
    _G.MeanderAction = function() return {name = "meander"} end
    -- (Doctors here are tables marked doctor = true.)
    class.is = function(obj, cls)
      if cls == _G.Doctor then return obj.doctor == true end
      return saved.class_is(obj, cls)
    end
  end)

  after_each(function()
    _G.Doctor, _G.MeanderAction, class.is = saved.Doctor, saved.MeanderAction, saved.class_is
  end)

  local function newRoom(active)
    local room = setmetatable({humanoids = {}, is_active = active, room_info = {id = "training"}},
        {__index = _G["TrainingRoom"]})
    local leave = {name = "leave"}
    room.createLeaveAction = function() return leave end
    room.commandEnteringStaff = function(_, humanoid) humanoid.seated = true end
    room.tryAdvanceQueue = function() end
    return room, leave
  end

  local function newDoctor()
    local actions = {}
    return {
      doctor = true,
      setCallCompleted = function() end,
      setNextAction = function(_, a) actions[#actions + 1] = a end,
      queueAction = function(_, a) actions[#actions + 1] = a end,
    }, actions
  end

  it("sends a doctor put into it out again", function()
    local room, leave = newRoom(false)
    local doctor, actions = newDoctor()
    room:onHumanoidEnter(doctor)
    assert.is_nil(doctor.seated)
    assert.are.equal(leave, actions[1])
    assert.are.equal("meander", actions[2].name)
    -- (Back once it is open again: the meander takes them to their last room.)
    assert.are.equal(room, doctor.last_room)
  end)

  it("still seats a doctor in an open one", function()
    local room = newRoom(true)
    local doctor, actions = newDoctor()
    room:onHumanoidEnter(doctor)
    assert.is_true(doctor.seated)
    assert.are.equal(0, #actions)
    assert.is_true(room.humanoids[doctor])
  end)
end)
