--[[ Copyright (c) 2026 CorsixTH contributors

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
require("class_test_base")
require("corsixth")
require("utility")

require("calls_dispatcher")

-- A call checkpoint may carry no call (CallCheckPointAction allows nil): a
-- nurse queues one after her vaccination, also when the call was dropped
-- during her short wait. Replacing her queue then ran the interrupt handler,
-- which crashed on the missing call (a nurse's tick in a multiplayer game
-- with an epidemic).
describe("CallsDispatcher with a checkpoint without a call", function()
  it("interrupts and completes without an error", function()
    local nurse = {on_call = nil}
    local action = {call = nil}
    assert.has_no.errors(function()
      CallsDispatcher.actionInterruptHandler(action, nurse)
      CallsDispatcher.staffActionInterruptHandler(action, nurse)
      CallsDispatcher.onCheckpointCompleted(nil)
    end)
  end)

  it("still hands an interrupted call to other staff", function()
    local found
    local nurse = {world = {dispatcher = {findSuitableStaff = function(_, call) found = call end}}}
    local call = {assigned = nurse}
    nurse.on_call = call
    CallsDispatcher.actionInterruptHandler({call = call}, nurse)
    assert.is_nil(call.assigned)
    assert.is_nil(nurse.on_call)
    assert.equal(call, found)
  end)
end)

-- Multiplayer: the call queue is keyed by tables, so pairs() visits it in an
-- order that differs between the players' games. Of two calls with the same
-- score every game must hand the staff member the same one.
describe("CallsDispatcher:answerCall with tied calls in multiplayer", function()
  if not rawget(_G, "Handyman") then class "Handyman" end

  local function answer(rooms, mp)
    local dispatcher = setmetatable({call_queue = {}, world = {app = {mp_session = mp or nil}}},
        {__index = CallsDispatcher})
    for _, room in ipairs(rooms) do
      dispatcher.call_queue[room] = {Doctor = {object = room, key = "Doctor",
          verification = function() return true end, priority = function() return 5 end}}
    end
    local chosen
    dispatcher.executeCall = function(_, call) chosen = call.object end
    dispatcher:answerCall({hospital = {}})
    return chosen
  end

  it("picks the room with the lowest number, whatever the order", function()
    for _ = 1, 20 do
      local a = {room_info = {id = "gp"}, id = 7, x = 1, y = 1}
      local b = {room_info = {id = "gp"}, id = 3, x = 9, y = 9}
      local c = {room_info = {id = "gp"}, id = 12, x = 5, y = 5}
      assert.equal(b, answer({a, b, c}, true))
      assert.equal(b, answer({c, a, b}, true))
    end
  end)

  it("orders people and objects by their multiplayer number", function()
    local p1 = {mp_id = 40, tile_x = 1, tile_y = 1}
    local p2 = {mp_id = 9, tile_x = 5, tile_y = 5}
    assert.equal(p2, answer({p1, p2}, true))
    assert.is_true(CallsDispatcher.callComesFirst({object = p2, key = "a"}, {object = p1, key = "a"}))
    assert.is_true(CallsDispatcher.callComesFirst({object = p2, key = "a"}, {object = p2, key = "b"}))
  end)
end)

-- From Argus's branch 3017-epidemic-vaccination (calls_dispatcher_spec.lua):
require("class_test_base")
require("corsixth")

require("entity")
require("entities.humanoid")
require("entities.humanoids.staff.nurse")
require("humanoid_action")
require("humanoid_actions.call_checkpoint")
require("calls_dispatcher")

local CallsDispatcher = _G["CallsDispatcher"]
local Nurse = _G["Nurse"]

describe("checkpoint actions with no call:", function()
  -- CallCheckPointAction allows a nil call, so the code that consumes one has to
  -- cope. A checkpoint carrying nil reached setNextAction in game and took the
  -- timer handler down with it.

  local function makeHumanoid()
    return {
      on_call = nil,
      world = {dispatcher = {
        findSuitableStaff = function()
        end,
        callForStaff = function()
        end,
      }},
    }
  end

  it("completes without error when there is no call", function()
    assert.has_no.errors(function()
      CallsDispatcher.onCheckpointCompleted(nil)
    end)
  end)

  it("uses the default interrupt handler without error when there is no call",
    function()
      local humanoid = makeHumanoid()
      local action = {call = nil}

      assert.has_no.errors(function()
        CallsDispatcher.actionInterruptHandler(action, humanoid)
      end)
    end)

  it("uses the staff interrupt handler without error when there is no call",
    function()
      local humanoid = makeHumanoid()
      local action = {call = nil}

      assert.has_no.errors(function()
        CallsDispatcher.staffActionInterruptHandler(action, humanoid)
      end)
    end)
end)

describe("CallsDispatcher.sendStaffToRoom:", function()
  -- sendStaffToRoom replaced the staff member's current action before queuing
  -- its checkpoint. setNextAction runs the on_remove handler of the actions it
  -- displaces, and the default handler clears humanoid.on_call, so the
  -- checkpoint was queued holding no call and took the game down the next time
  -- that action was displaced in turn.
  it("keeps the call on the checkpoint when it displaces an earlier checkpoint",
    function()
      local call = {key = "staff"}
      local queued = {}

      local room = {
        createEnterAction = function()
          return {name = "enter_room"}
        end,
        onHumanoidLeave = function()
        end,
        onHumanoidEnter = function()
        end,
        room_info = {name = "Surgery"},
      }

      local staff = {
        on_call = call,
        action_queue = {},
        world = {dispatcher = {
          findSuitableStaff = function()
          end,
          callForStaff = function()
          end,
        }},
        getRoom = function()
          return nil
        end,
        setDynamicInfoText = function()
        end,
      }
      call.assigned = staff

      function staff:queueAction(action)
        queued[#queued + 1] = action
        table.insert(self.action_queue, action)
        return action
      end

      -- Models Humanoid:setNextAction: skip actions which must happen, then
      -- remove the rest from that index onwards, running each on_remove.
      function staff:setNextAction(action)
        local queue = self.action_queue
        local i = 1
        while queue[i] and queue[i].must_happen do
          i = i + 1
        end
        for j = #queue, i, -1 do
          local removed = queue[j]
          queue[j] = nil
          if removed and removed.on_remove then
            removed.on_remove(removed, staff)
          end
        end
        queue[i] = action
      end

      -- An earlier checkpoint, from a vaccination for instance, still holding
      -- an assigned call and using the default handler.
      staff.action_queue = {
        {name = "call_checkpoint", call = call,
         on_remove = CallsDispatcher.actionInterruptHandler},
      }

      -- sendStaffToRoom ends by setting a dynamic info string, which wants a
      -- real string rather than the test table. Swap in just enough of one.
      local saved_staff = _S.dynamic_info.staff
      _S.dynamic_info.staff = {actions = {heading_for = "heading for %s"}}
      CallsDispatcher.sendStaffToRoom(room, staff)
      _S.dynamic_info.staff = saved_staff

      local checkpoint
      for _, action in ipairs(queued) do
        if action.name == "call_checkpoint" then
          checkpoint = action
        end
      end

      assert.is_not_nil(checkpoint)
      assert.equals(call, checkpoint.call)
    end)
end)

describe("CallsDispatcher.verifyStaffForVaccination:", function()
  -- Both parties are described to the check by a handful of fields, so stubs
  -- keep the test independent of how a real nurse or patient is built. The
  -- nurse stub needs the Nurse class on its index chain for class.is to
  -- recognise it.
  local function makeNurse(x, y, overrides)
    local nurse = {
      world = {}, -- (OpenTH: the co-op check reads it)
      tile_x = x,
      tile_y = y,
      isIdle = function()
        return true
      end,
      getRoom = function()
        return nil
      end,
    }
    setmetatable(nurse, {__index = Nurse})
    for key, value in pairs(overrides or {}) do
      nurse[key] = value
    end
    return nurse
  end

  local function makePatient(x, y, overrides)
    local patient = {
      tile_x = x,
      tile_y = y,
      marked_for_vaccination = true,
      vaccinated = false,
      getRoom = function()
        return nil
      end,
      -- (OpenTH: the nurse must reach the tile she vaccinates from, east of
      -- the patient here, on an open floor.)
      hospital = {epidemic = {getBestVaccinationTile = function(_, _, p)
        return p.tile_x + 1, p.tile_y
      end}},
      world = {getPathDistance = function(_, x1, y1, x2, y2)
        return math.abs(x1 - x2) + math.abs(y1 - y2)
      end},
    }
    for key, value in pairs(overrides or {}) do
      patient[key] = value
    end
    return patient
  end

  it("accepts a nurse for a patient still waiting to be vaccinated", function()
    local patient = makePatient(10, 10)
    local nurse = makeNurse(12, 10)

    assert.is_true(CallsDispatcher.verifyStaffForVaccination(patient, nurse))
  end)

  it("refuses a patient who has already been vaccinated", function()
    -- A nurse interrupted before reporting the call done, for instance by being
    -- picked up, leaves the call in the queue. Answering it again would
    -- vaccinate the patient a second time.
    local patient = makePatient(10, 10, {vaccinated = true})
    local nurse = makeNurse(12, 10)

    assert.is_false(CallsDispatcher.verifyStaffForVaccination(patient, nurse))
  end)

  it("refuses a patient who is no longer marked", function()
    local patient = makePatient(10, 10, {marked_for_vaccination = false})
    local nurse = makeNurse(12, 10)

    assert.is_false(CallsDispatcher.verifyStaffForVaccination(patient, nurse))
  end)

  it("refuses a nurse who is busy", function()
    local patient = makePatient(10, 10)
    local nurse = makeNurse(12, 10, {isIdle = function()
      return false
    end})

    assert.is_false(CallsDispatcher.verifyStaffForVaccination(patient, nurse))
  end)

  it("refuses a patient who is inside a room", function()
    local patient = makePatient(10, 10, {getRoom = function()
      return {}
    end})
    local nurse = makeNurse(12, 10)

    assert.is_false(CallsDispatcher.verifyStaffForVaccination(patient, nurse))
  end)

  it("accepts a nurse from the far side of the hospital", function()
    -- Any nurse may answer a vaccination call; getPriorityForVaccination
    -- decides which one, preferring the closest. A radius here meant a marked
    -- patient was ignored whenever no nurse happened to be nearby.
    local patient = makePatient(10, 10)
    local nurse = makeNurse(80, 60)

    assert.is_true(CallsDispatcher.verifyStaffForVaccination(patient, nurse))
  end)

  it("refuses a patient whose position is not known yet", function()
    local patient = makePatient(nil, nil)
    local nurse = makeNurse(12, 10)

    assert.is_false(CallsDispatcher.verifyStaffForVaccination(patient, nurse))
  end)

  it("refuses a nurse whose position is not known yet", function()
    local patient = makePatient(10, 10)
    local nurse = makeNurse(nil, nil)

    assert.is_false(CallsDispatcher.verifyStaffForVaccination(patient, nurse))
  end)

  it("refuses a nurse walking over to another player's hospital (OpenTH)", function()
    local patient = makePatient(10, 10)
    local nurse = makeNurse(12, 10, {mp_in_transit = {to = 2, x = 90, y = 40}})

    assert.is_false(CallsDispatcher.verifyStaffForVaccination(patient, nurse))
  end)
end)
--[[ Both priority functions are scored on path distance, so a nurse went to
  whichever room or patient happened to be closer, and a marked patient was only
  vaccinated when no room was nearer. The original game does the opposite: with
  marked patients waiting, nurses vaccinate them in the corridors first. ]]
describe("CallsDispatcher vaccination call priority:", function()

  --! A nurse at |nurse_at| with the given fatigue, in the world at |world|.
  local function makeNurseAt(world, nurse_at, fatigue, in_room)
    return setmetatable({
      tile_x = nurse_at[1],
      tile_y = nurse_at[2],
      fatigue = fatigue or 0,
      world = world,
      getAttribute = function(self, name)
        return name == "fatigue" and self.fatigue or 0
      end,
      getRoom = function()
        return in_room
      end,
    }, {__index = _G["Nurse"]})
  end

  --! A patient the nurse is |patient_dist| away from along the corridor.
  local function makePatientAt(world, patient_at)
    return {tile_x = patient_at[1], tile_y = patient_at[2], world = world}
  end

  --! A room the nurse is |room_dist| away from, with |queue_size| waiting.
  local function makeRoomAt(world, room_at, queue_size, emergency, attribute)
    return {
      getEntranceXY = function()
        return room_at[1], room_at[2]
      end,
      door = {queue = {
        reportedSize = function()
          return queue_size
        end,
        hasEmergencyPatient = function()
          return emergency or false
        end,
      }},
      world = world,
      attribute = attribute,
    }
  end

  -- Distances keyed "x,y", so the nurse's own position can be a neighbour of
  -- either the room or the patient.
  local function corridorWorld(distances)
    return {getPathDistance = function(_, x1, y1, x2, y2)
      return distances[x2 .. "," .. y2]
    end}
  end

  it("beats an ordinary room even when the room is closer", function()
    -- Nurse at (1,1). Room one step away, patient four steps away. Before the
    -- bias the room won on distance; the original sends her to the patient.
    local world = corridorWorld({["2,1"] = 1, ["5,1"] = 4})
    local nurse = makeNurseAt(world, {1, 1})
    local patient = makePatientAt(world, {5, 1})
    local room = makeRoomAt(world, {2, 1}, 2)

    local vaccinate = CallsDispatcher.getPriorityForVaccination(patient, nurse)
    local go_to_room = CallsDispatcher.getPriorityForRoom(room, "Doctor", nurse)

    assert.is_true(vaccinate < go_to_room)
  end)

  it("beats a room with a long queue and a very tired nurse", function()
    -- The largest discount an ordinary room can give: 10 waiting (50), a nurse at
    -- fatigue 1 (-40) who is wandering (-50), against a distant patient.
    local world = corridorWorld({["2,1"] = 1, ["21,1"] = 20})
    local nurse = makeNurseAt(world, {1, 1}, 1, nil)
    local patient = makePatientAt(world, {21, 1})
    local room = makeRoomAt(world, {2, 1}, 10)

    local vaccinate = CallsDispatcher.getPriorityForVaccination(patient, nurse)
    local go_to_room = CallsDispatcher.getPriorityForRoom(room, "Doctor", nurse)

    assert.is_true(vaccinate < go_to_room)
  end)

  it("still loses to a room with an emergency patient waiting", function()
    -- Option B, agreed with the developer: a marked patient must not make a
    -- nurse walk past an emergency. hasEmergencyPatient gives -200000.
    local world = corridorWorld({["2,1"] = 1, ["21,1"] = 20})
    local nurse = makeNurseAt(world, {1, 1}, 1, nil)
    local patient = makePatientAt(world, {21, 1})
    local room = makeRoomAt(world, {2, 1}, 1, true)

    local vaccinate = CallsDispatcher.getPriorityForVaccination(patient, nurse)
    local go_to_room = CallsDispatcher.getPriorityForRoom(room, "Doctor", nurse)

    assert.is_true(go_to_room < vaccinate)
  end)

  it("still loses to a room needing a Researcher, Psychiatrist or Surgeon", function()
    -- Those rooms take -100000, so a specialist-only room is not starved either.
    local world = corridorWorld({["2,1"] = 1, ["21,1"] = 20})
    local nurse = makeNurseAt(world, {1, 1}, 1, nil)
    local patient = makePatientAt(world, {21, 1})
    local room = makeRoomAt(world, {2, 1}, 1, false, "Researcher")

    local vaccinate = CallsDispatcher.getPriorityForVaccination(patient, nurse)
    local go_to_room = CallsDispatcher.getPriorityForRoom(room, "Researcher", nurse)

    assert.is_true(go_to_room < vaccinate)
  end)

  it("still prefers the nearer of two marked patients", function()
    -- The bias must not flatten the existing "closest nurse/patient" preference.
    local world = corridorWorld({["3,1"] = 2, ["9,1"] = 8})
    local nurse = makeNurseAt(world, {1, 1})
    local near = makePatientAt(world, {3, 1})
    local far = makePatientAt(world, {9, 1})

    assert.is_true(
      CallsDispatcher.getPriorityForVaccination(near, nurse)
        < CallsDispatcher.getPriorityForVaccination(far, nurse))
  end)

  it("still penalises a nurse who cannot reach the patient", function()
    -- nil_penalty must still be able to lose to a reachable patient.
    local world = corridorWorld({["3,1"] = 2})
    local nurse = makeNurseAt(world, {1, 1})
    local reachable = makePatientAt(world, {3, 1})
    local unreachable = makePatientAt(world, {50, 1})

    assert.is_true(
      CallsDispatcher.getPriorityForVaccination(reachable, nurse)
        < CallsDispatcher.getPriorityForVaccination(unreachable, nurse))
  end)
end)

-- OpenTH, on top of Argus's branch: only a nurse who can get to the patient,
-- and a new call goes to the nearest free nurse at once.
describe("CallsDispatcher vaccination calls in OpenTH", function()
  if not rawget(_G, "Handyman") then class "Handyman" (_G["Staff"]) end
  -- Walks on an open floor, or none with `walled`; the nurse vaccinates from
  -- the tile east of the patient, or there is none with `crowded`.
  local function world(walled)
    return {getPathDistance = function(_, x1, y1, x2, y2)
      if walled then return nil end
      return math.abs(x1 - x2) + math.abs(y1 - y2)
    end}
  end
  local function patient(w, x, y, crowded)
    local epidemic = {getBestVaccinationTile = function(_, _, p)
      if crowded then return nil end
      return p.tile_x + 1, p.tile_y
    end}
    return {world = w, tile_x = x, tile_y = y, hospital = {epidemic = epidemic},
      marked_for_vaccination = true, vaccinated = false,
      getRoom = function() return nil end}
  end
  local function nurse(w, x, y)
    return setmetatable({world = w, tile_x = x, tile_y = y,
      isIdle = function() return true end,
      getRoom = function() return nil end}, {__index = Nurse})
  end

  it("sends a nurse from the other end of the hospital, by her walk", function()
    local w = world()
    local p, n = patient(w, 10, 10), nurse(w, 50, 40)
    assert.is_true(CallsDispatcher.verifyStaffForVaccination(p, n))
    -- (Argus's bias for vaccination, plus the walk to the tile east of them.)
    assert.equal(-10000 + 69, CallsDispatcher.getPriorityForVaccination(p, n))
  end)

  it("not a nurse who cannot get to the patient", function()
    local w = world(true)
    assert.is_false(CallsDispatcher.verifyStaffForVaccination(patient(w, 10, 10), nurse(w, 12, 10)))
  end)

  it("nobody while no tile next to the patient is free", function()
    local w = world()
    assert.is_false(CallsDispatcher.verifyStaffForVaccination(patient(w, 10, 10, true), nurse(w, 12, 10)))
  end)

  it("gives a new call to the nearest free nurse at once, and keeps it", function()
    local w = world()
    local p = patient(w, 10, 10)
    local far, near = nurse(w, 60, 10), nurse(w, 30, 12)
    local dispatcher = setmetatable({call_queue = {}, tick = 0, world = {entities = {far, near}}},
        {__index = CallsDispatcher})
    local sent = {}
    dispatcher.executeCall = function(_, _, staff) sent[#sent + 1] = staff end
    local call = dispatcher:callNurseForVaccination(p)
    assert.same({near}, sent)
    assert.equal(call, dispatcher:callNurseForVaccination(p), "the call waiting is kept")
    assert.equal(1, #sent, "and not handed out again")
  end)
end)
