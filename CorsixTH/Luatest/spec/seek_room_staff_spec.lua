--[[ Copyright (c) 2026 CorsixTH Development Team

Permission is hereby granted, free of charge, to any person obtaining a copy of
this software and associated documentation files (the "Software"), to deal in
the Software without restriction, including without limitation the rights to
use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of
the Software, and to permit persons to whom the Software is furnished to do so,
subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS
FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR
COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER
IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. --]]
require("class_test_base")
require("corsixth")
require("utility")

require("humanoid_action")

-- seek_room.lua wraps its handlers in permanent"..."(), which the test
-- harness stubs to return an empty table; keep the functions instead (see
-- walk_destroyed_room_spec.lua).
local saved_permanent = _G.permanent
_G.permanent = function()
  return function(fn) return fn end
end
local seek_room_start = require("humanoid_actions.seek_room")
_G.permanent = saved_permanent

--! Any game string: a table whose fields are tables too, and which can be
--! called (string.format through the `:format` method).
local function anyString(path)
  return setmetatable({}, {
    __index = function(t, key)
      local v = anyString(path .. "." .. key)
      rawset(t, key, v)
      return v
    end,
    __call = function() return path end,
  })
end

--! A patient waits for an operating theatre (a ward and an operating theatre
--! treat them). It is built, but with one surgeon it cannot work yet. Before,
--! the build took the patient's fax away for good: they kept the "waiting
--! for a decision" mood, nothing watched for staff any more, and they left
--! two months later (Jan, 2026-12-12, SPECIALISTS on eu2).
describe("A patient waiting for a room that is built without its staff", function()
  local saved, patient, rooms, req, faxes, removed, entered

  before_each(function()
    saved = {_S = _G._S, MeanderAction = _G.MeanderAction, Receptionist = _G.Receptionist,
        Handyman = _G.Handyman}
    _G._S = anyString("_S")
    _G.MeanderAction = function()
      local meander = {action_name = "meander"}
      function meander:setCount() return self end
      function meander:setMustHappen() return self end
      return meander
    end
    _G.Receptionist, _G.Handyman = {}, {}

    rooms, faxes, removed, entered = {}, 0, 0, nil
    req = {rooms = {}, staff = {}}
    local callbacks = {build = {}, remove = {}, staff = {}}
    local function register(kind)
      return function(_, fn) callbacks[kind][fn] = true end
    end
    local function unregister(kind)
      return function(_, fn) if fn then callbacks[kind][fn] = nil end end
    end
    patient = {
      diagnosed = true,
      disease = {id = "kidney_beans", treatment_rooms = {"ward", "operating_theatre"}},
      action_queue = {},
      moods = {},
      tile_x = 10, tile_y = 10,
      walk_anims = {idle_north = 1, idle_east = 2},
      callbacks = callbacks,
      world = {
        findRoomNear = function(_, _, room_type) return rooms[room_type] end,
        dispatcher = {callForStaff = function() end},
      },
      hospital = {
        checkDiseaseRequirements = function() return req end,
        makeNoTreatmentRoomFax = function() faxes = faxes + 1 end,
        removeMessage = function() removed = removed + 1 end,
      },
      setMood = function(self, mood, state) self.moods[mood] = state == "activate" end,
      setDynamicInfoText = function() end,
      updateMessage = function() end,
      registerRoomBuildCallback = register("build"),
      registerRoomRemoveCallback = register("remove"),
      registerStaffChangeCallback = register("staff"),
      unregisterRoomBuildCallback = unregister("build"),
      unregisterRoomRemoveCallback = unregister("remove"),
      unregisterStaffChangeCallback = unregister("staff"),
      queueAction = function(self, action, pos)
        table.insert(self.action_queue, (pos or #self.action_queue) + 1, action)
      end,
      setNextAction = function(_, action) entered = action end,
      finishAction = function() end,
      setAnimation = function() end,
      setTilePositionSpeed = function() end,
    }
  end)

  after_each(function()
    for k, v in pairs(saved) do _G[k] = v end
  end)

  local function makeRoom(id)
    return {
      room_info = {id = id, name = id},
      door = {updateDynamicInfo = function() end},
      createEnterAction = function() return {action_name = "enter " .. id} end,
      testStaffCriteria = function() return true end,
      getRequiredStaffCriteria = function() return {} end,
    }
  end

  local function fire(kind, arg)
    local list = {}
    for fn in pairs(patient.callbacks[kind]) do list[#list + 1] = fn end
    for _, fn in ipairs(list) do fn(arg) end
  end

  local function count(kind)
    local n = 0
    for _ in pairs(patient.callbacks[kind]) do n = n + 1 end
    return n
  end

  it("gets a new fax and goes once the second surgeon comes", function()
    rooms.ward = makeRoom("ward")
    req = {rooms = {"operating_theatre"}, staff = {Surgeon = 2}}
    local action = {room_type = "ward", treatment_room = true}
    seek_room_start(action, patient)
    assert.equal(1, faxes)
    assert.is_true(patient.moods.patient_wait)
    assert.equal(1, count("staff"))

    -- The operating theatre is built, with one surgeon of the two.
    rooms.operating_theatre = makeRoom("operating_theatre")
    req = {rooms = {}, staff = {Surgeon = 1}}
    fire("build", rooms.operating_theatre)
    assert.equal(1, removed) -- the old fax ("build an operating theatre")
    assert.equal(2, faxes)   -- a new one ("employ a surgeon")
    assert.is_true(patient.moods.patient_wait)
    assert.equal(1, count("staff"))
    assert.equal(1, count("build"))
    assert.is_nil(entered)

    -- The second surgeon is hired: the patient goes.
    req = nil
    fire("staff", {fired = false})
    assert.is_false(patient.moods.patient_wait)
    assert.equal("enter ward", entered and entered.action_name)
    assert.equal(0, count("staff"))
  end)

  it("goes at once when the room is built with its staff", function()
    rooms.ward = makeRoom("ward")
    req = {rooms = {"operating_theatre"}, staff = {}}
    local action = {room_type = "ward", treatment_room = true}
    seek_room_start(action, patient)
    assert.equal(1, faxes)

    rooms.operating_theatre = makeRoom("operating_theatre")
    req = nil
    fire("build", rooms.operating_theatre)
    assert.equal(1, faxes)
    assert.is_false(patient.moods.patient_wait)
    assert.equal("enter ward", entered and entered.action_name)
    assert.equal(0, count("staff"))
  end)
end)
