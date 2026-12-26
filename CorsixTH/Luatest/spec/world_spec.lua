--[[ Copyright (c) 2026 Bruno Lima
Copyright (c) 2026 Joshua "gojomoso1" DeVries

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
require("persistance")

-- Load the modules world.lua depends on in the same order as app.lua does.
-- world.lua also reads the global _A (the app) while loading, so provide a
-- minimal stub for that.
local saved_A = _G._A
_G._A = {cheats = {}}
require("map")
require("entity")
require("entities.humanoid")
require("entities.object")
require("entities.machine")
require("room")
require("humanoid_action")
require("world")
_G._A = saved_A

local World = _G["World"]
local EntityMap = _G["EntityMap"]

describe("world.lua: ", function()
  local function makeWorld(entities)
    local world = {entities = entities, entities_to_destroy = {}}
    setmetatable(world, {__index = World})
    return world
  end

  local function makeEntity(name)
    local entity = {
      name = name,
      ticks = true,
      tick_count = 0,
    }
    function entity:tick()
      self.tick_count = self.tick_count + 1
    end
    function entity:onDestroy()
      self.destroyed = true
    end
    return entity
  end

  -- Simulates the entity tick loop of World:onTick, including the guard that
  -- skips entities queued for destruction and the flush after the loop.
  local function runTickLoop(world)
    for _, entity in ipairs(world.entities) do
      if entity.ticks and not entity.to_destroy then
        world.current_tick_entity = entity
        entity:tick()
      end
    end
    world.current_tick_entity = nil
    world:_flushDestroyedEntities()
  end

  -- Simulates the entity tickDay loop of World:onEndDay. Mirrors the real
  -- structure: humanoids and plants are dispatched separately, and plants
  -- also set current_tick_entity so deferred destruction applies to them.
  local function runTickDayLoop(world)
    for _, entity in ipairs(world.entities) do
      if entity.kind == "humanoid" and not entity.to_destroy then
        world.current_tick_entity = entity
        entity:tickDay()
      elseif entity.kind == "plant" and not entity.to_destroy then
        world.current_tick_entity = entity
        entity:tickDay()
      end
    end
    world.current_tick_entity = nil
    world:_flushDestroyedEntities()
  end

  -- Simulates the entity checkForDeadlock loop of World:onEndMonth.
  local function runDeadlockLoop(world)
    for _, entity in ipairs(world.entities) do
      if entity.checkForDeadlock and not entity.to_destroy then
        world.current_tick_entity = entity
        entity:checkForDeadlock()
      end
    end
    world.current_tick_entity = nil
    world:_flushDestroyedEntities()
  end

  it("removes entity immediately outside an entities loop", function()
    local e1, e2 = makeEntity("e1"), makeEntity("e2")
    local world = makeWorld({e1, e2})

    world:destroyEntity(e1)

    assert.are.equal(1, #world.entities)
    assert.is.equal(e2, world.entities[1])
    assert.is_true(e1.destroyed)
    assert.are.equal(0, #world.entities_to_destroy)
  end)

  it("destroys entity not present in the list", function()
    local e1 = makeEntity("e1")
    local world = makeWorld({})

    world:destroyEntity(e1)

    assert.is_true(e1.destroyed)
    assert.are.equal(0, #world.entities)
  end)

  it("defers removal while iterating the entities list", function()
    local e1, e2, e3 = makeEntity("e1"), makeEntity("e2"), makeEntity("e3")
    local world = makeWorld({e1, e2, e3})
    world.current_tick_entity = e2

    world:destroyEntity(e2)

    assert.are.equal(3, #world.entities)
    assert.are.equal(1, #world.entities_to_destroy)
    assert.is_true(e2.destroyed)
    assert.is_true(e2.to_destroy)

    world.current_tick_entity = nil
    world:_flushDestroyedEntities()

    assert.are.equal(2, #world.entities)
    assert.is.equal(e1, world.entities[1])
    assert.is.equal(e3, world.entities[2])
    assert.is_nil(e2.to_destroy)
    assert.are.equal(0, #world.entities_to_destroy)
  end)

  it("queues an entity for destruction only once", function()
    local e1 = makeEntity("e1")
    local world = makeWorld({e1})
    world.current_tick_entity = e1

    world:destroyEntity(e1)
    world:destroyEntity(e1)

    assert.are.equal(1, #world.entities_to_destroy)
  end)

  it("flushes multiple deferred destructions in one pass", function()
    local e1, e2, e3, e4 = makeEntity("e1"), makeEntity("e2"), makeEntity("e3"), makeEntity("e4")
    local world = makeWorld({e1, e2, e3, e4})
    world.current_tick_entity = e2

    world:destroyEntity(e2)
    world:destroyEntity(e4)

    world.current_tick_entity = nil
    world:_flushDestroyedEntities()

    assert.are.equal(2, #world.entities)
    assert.is.equal(e1, world.entities[1])
    assert.is.equal(e3, world.entities[2])
  end)

  it("flush does nothing with an empty queue", function()
    local e1 = makeEntity("e1")
    local world = makeWorld({e1})

    world:_flushDestroyedEntities()

    assert.are.equal(1, #world.entities)
    assert.are.equal(0, #world.entities_to_destroy)
  end)

  it("does not skip entities when an earlier entity is destroyed mid-loop", function()
    local e1, e2, e3, e4 = makeEntity("e1"), makeEntity("e2"), makeEntity("e3"), makeEntity("e4")
    local world = makeWorld({e1, e2, e3, e4})
    e2.tick = function(self)
      self.tick_count = self.tick_count + 1
      -- Destroy an entity that already ticked (before the current index) and
      -- one that has not ticked yet (after the current index). Without the
      -- deferred removal, e3 would be skipped.
      world:destroyEntity(e1)
      world:destroyEntity(e4)
    end

    runTickLoop(world)

    assert.are.equal(1, e1.tick_count)
    assert.are.equal(1, e2.tick_count)
    assert.are.equal(1, e3.tick_count)
    assert.is_true(e4.destroyed)
    assert.are.equal(0, e4.tick_count)
    assert.are.equal(2, #world.entities)
    assert.is.equal(e2, world.entities[1])
    assert.is.equal(e3, world.entities[2])
  end)

  it("does not tick an entity destroyed earlier in the same loop", function()
    local e1, e2, e3 = makeEntity("e1"), makeEntity("e2"), makeEntity("e3")
    local world = makeWorld({e1, e2, e3})
    e1.tick = function(self)
      self.tick_count = self.tick_count + 1
      world:destroyEntity(e3)
    end

    runTickLoop(world)

    assert.are.equal(1, e1.tick_count)
    assert.are.equal(1, e2.tick_count)
    assert.is_true(e3.destroyed)
    assert.are.equal(0, e3.tick_count)
    assert.are.equal(2, #world.entities)
  end)

  it("destroys itself during its tick and is removed after the loop", function()
    local e1, e2 = makeEntity("e1"), makeEntity("e2")
    local world = makeWorld({e1, e2})
    e1.tick = function(self)
      self.tick_count = self.tick_count + 1
      world:destroyEntity(self)
    end

    runTickLoop(world)

    assert.are.equal(1, e1.tick_count)
    assert.are.equal(1, e2.tick_count)
    assert.is_true(e1.destroyed)
    assert.are.equal(1, #world.entities)
    assert.is.equal(e2, world.entities[1])
  end)

  it("handles cascading destructions during a single loop", function()
    local e1, e2, e3, e4 = makeEntity("e1"), makeEntity("e2"), makeEntity("e3"), makeEntity("e4")
    local world = makeWorld({e1, e2, e3, e4})
    e2.tick = function(self)
      self.tick_count = self.tick_count + 1
      world:destroyEntity(e3)
    end
    -- Destroying e3 destroys e4 as well, mimicking a room crashing and
    -- taking its objects with it.
    e3.onDestroy = function(self)
      self.destroyed = true
      world:destroyEntity(e4)
    end

    runTickLoop(world)

    assert.are.equal(1, e1.tick_count)
    assert.are.equal(1, e2.tick_count)
    assert.is_true(e3.destroyed)
    assert.is_true(e4.destroyed)
    assert.are.equal(0, e3.tick_count)
    assert.are.equal(0, e4.tick_count)
    assert.are.equal(2, #world.entities)
  end)

  it("ticks entities added to the list during the loop", function()
    local e1, e2, e3 = makeEntity("e1"), makeEntity("e2"), makeEntity("e3")
    local world = makeWorld({e1, e2, e3})
    local e4 = makeEntity("e4")
    e2.tick = function(self)
      self.tick_count = self.tick_count + 1
      world.entities[#world.entities + 1] = e4
    end

    runTickLoop(world)

    assert.are.equal(1, e1.tick_count)
    assert.are.equal(1, e2.tick_count)
    assert.are.equal(1, e3.tick_count)
    assert.are.equal(1, e4.tick_count)
    assert.are.equal(4, #world.entities)
  end)

  it("recovers when the loop is interrupted before flushing", function()
    local e1, e2, e3 = makeEntity("e1"), makeEntity("e2"), makeEntity("e3")
    local world = makeWorld({e1, e2, e3})
    world.current_tick_entity = e1
    world:destroyEntity(e2)
    -- The error handling in app.lua clears current_tick_entity without a
    -- flush, so the queue survives into the next loop.
    world.current_tick_entity = nil

    runTickLoop(world)

    assert.are.equal(1, e1.tick_count)
    assert.are.equal(1, e3.tick_count)
    assert.is_true(e2.destroyed)
    assert.are.equal(0, e2.tick_count)
    assert.are.equal(2, #world.entities)
  end)

  it("does nothing when destroying an already queued entity outside a loop", function()
    local e1, e2 = makeEntity("e1"), makeEntity("e2")
    local world = makeWorld({e1, e2})
    world.current_tick_entity = e1
    world:destroyEntity(e2)
    world.current_tick_entity = nil

    world:destroyEntity(e2)

    assert.are.equal(2, #world.entities)
    assert.is_true(e2.to_destroy)
    world:_flushDestroyedEntities()
    assert.are.equal(1, #world.entities)
  end)

  it("destroys immediately outside a loop even with pending queued entities", function()
    local e1, e2, e3 = makeEntity("e1"), makeEntity("e2"), makeEntity("e3")
    local world = makeWorld({e1, e2, e3})
    world.current_tick_entity = e1
    world:destroyEntity(e1)
    world.current_tick_entity = nil

    world:destroyEntity(e3)

    assert.is_true(e3.destroyed)
    assert.is_nil(e3.to_destroy)
    assert.are.equal(1, #world.entities_to_destroy)
    world:_flushDestroyedEntities()
    assert.are.equal(1, #world.entities)
    assert.is.equal(e2, world.entities[1])
  end)

  it("reuses the queue across consecutive loops", function()
    local e1, e2, e3 = makeEntity("e1"), makeEntity("e2"), makeEntity("e3")
    local world = makeWorld({e1, e2, e3})
    e1.tick = function(self)
      self.tick_count = self.tick_count + 1
      world:destroyEntity(e2)
    end

    runTickLoop(world)

    assert.are.equal(2, #world.entities)
    assert.is_true(e2.destroyed)
    assert.are.equal(0, #world.entities_to_destroy)
    e3.tick = function(self)
      self.tick_count = self.tick_count + 1
      world:destroyEntity(e1)
    end

    runTickLoop(world)

    assert.are.equal(1, #world.entities)
    assert.is.equal(e3, world.entities[1])
    assert.are.equal(2, e1.tick_count)
    assert.are.equal(2, e3.tick_count)
    assert.are.equal(0, #world.entities_to_destroy)
  end)

  it("does not skip entities destroyed during the tickDay loop", function()
    local e1 = makeEntity("e1")
    local e2, e3, e4 = makeEntity("e2"), makeEntity("e3"), makeEntity("e4")
    e1.kind, e2.kind, e3.kind, e4.kind = "humanoid", "humanoid", "humanoid", "humanoid"
    local world = makeWorld({e1, e2, e3, e4})
    e2.tickDay = function(self)
      self.tick_count = self.tick_count + 1
      world:destroyEntity(e1)
      world:destroyEntity(e4)
    end
    e1.tickDay = function(self) self.tick_count = self.tick_count + 1 end
    e3.tickDay = function(self) self.tick_count = self.tick_count + 1 end

    runTickDayLoop(world)

    assert.are.equal(1, e1.tick_count)
    assert.are.equal(1, e2.tick_count)
    assert.are.equal(1, e3.tick_count)
    assert.is_true(e4.destroyed)
    assert.are.equal(0, e4.tick_count)
    assert.are.equal(2, #world.entities)
  end)

  it("defers destruction triggered by a plant during the tickDay loop", function()
    local plant = makeEntity("plant")
    local e2, e3 = makeEntity("e2"), makeEntity("e3")
    plant.kind, e2.kind, e3.kind = "plant", "humanoid", "humanoid"
    local world = makeWorld({plant, e2, e3})
    plant.tickDay = function(self)
      self.tick_count = self.tick_count + 1
      world:destroyEntity(e3)
    end
    e2.tickDay = function(self) self.tick_count = self.tick_count + 1 end

    runTickDayLoop(world)

    assert.are.equal(1, plant.tick_count)
    assert.are.equal(1, e2.tick_count)
    assert.is_true(e3.destroyed)
    assert.are.equal(0, e3.tick_count)
    assert.are.equal(2, #world.entities)
    assert.is.equal(plant, world.entities[1])
    assert.is.equal(e2, world.entities[2])
  end)

  it("does not skip entities destroyed during the checkForDeadlock loop", function()
    local e1, e2, e3 = makeEntity("e1"), makeEntity("e2"), makeEntity("e3")
    local world = makeWorld({e1, e2, e3})
    e1.checkForDeadlock = function(self)
      self.tick_count = self.tick_count + 1
      world:destroyEntity(e3)
    end
    e2.checkForDeadlock = function(self) self.tick_count = self.tick_count + 1 end

    runDeadlockLoop(world)

    assert.are.equal(1, e1.tick_count)
    assert.are.equal(1, e2.tick_count)
    assert.is_true(e3.destroyed)
    assert.are.equal(2, #world.entities)
  end)



  it("destroys an entity not in the list during a loop without side effects", function()
    local e1, e2 = makeEntity("e1"), makeEntity("e2")
    local stray = makeEntity("stray")
    local world = makeWorld({e1, e2})
    world.current_tick_entity = e1

    world:destroyEntity(stray)

    assert.is_true(stray.destroyed)
    assert.is_true(stray.to_destroy)
    assert.are.equal(1, #world.entities_to_destroy)
    world.current_tick_entity = nil
    world:_flushDestroyedEntities()
    assert.are.equal(2, #world.entities)
    assert.is_nil(stray.to_destroy)
    assert.are.equal(0, #world.entities_to_destroy)
  end)

  it("flush is safe to call twice in a row", function()
    local e1, e2 = makeEntity("e1"), makeEntity("e2")
    local world = makeWorld({e1, e2})
    world.current_tick_entity = e1
    world:destroyEntity(e2)
    world.current_tick_entity = nil

    world:_flushDestroyedEntities()
    world:_flushDestroyedEntities()

    assert.are.equal(1, #world.entities)
    assert.are.equal(0, #world.entities_to_destroy)
  end)

  it("destroys from a nested iteration still defer until the outer loop ends", function()
    local e1, e2, e3 = makeEntity("e1"), makeEntity("e2"), makeEntity("e3")
    local world = makeWorld({e1, e2, e3})
    e2.tick = function(self)
      self.tick_count = self.tick_count + 1
      -- Simulates code that iterates world.entities from inside a tick.
      for _, inner in ipairs(world.entities) do
        if inner == e3 then
          world:destroyEntity(e3)
        end
      end
    end

    runTickLoop(world)

    assert.are.equal(1, e1.tick_count)
    assert.are.equal(1, e2.tick_count)
    assert.is_true(e3.destroyed)
    assert.are.equal(0, e3.tick_count)
    assert.are.equal(2, #world.entities)
  end)

  it("adds rat buckets when loading an upstream version 265 save", function()
    local entity_map = {
      width = 1,
      height = 1,
      entity_map = {{{humanoids = {}, objects = {}}}},
    }
    setmetatable(entity_map, {__index = EntityMap})

    entity_map:afterLoad(265, 266)

    assert.same({}, entity_map.entity_map[1][1].rats)

    local rat = {}
    entity_map.entity_map[1][1].rats = {rat}
    entity_map:afterLoad(265, 266)
    assert.is.equal(rat, entity_map.entity_map[1][1].rats[1])
  end)

  it("detects a moving rat across the full proximity radius", function()
    local rat = {
      tile_x = 64,
      tile_y = 64,
      th = {getPosition = function() return -32, -16 end},
    }
    local map = {width = 128, height = 128}
    setmetatable(map, {__index = Map})
    local world = makeWorld({rat})
    world.map = map
    world.entity_map = {
      getRatsAtCoordinate = function(_, x, y)
        return x == rat.tile_x and y == rat.tile_y and {rat} or {}
      end,
    }

    -- The rat is drawn one tile west of its entity-map tile while moving.
    -- This cursor is exactly 24 pixels farther west, crossing another tile.
    assert.is_true(world:isNearRat(-56, 2000))
    assert.is_false(world:isNearRat(-57, 2000))
  end)
end)

describe("world.lua co-op staff transfers: ", function()
  -- A member of staff sent to another player's hospital in the middle of
  -- something that must happen first (an operation).
  local function makeTransfer()
    local operation = {name = "use_object", must_happen = true}
    local walk = {name = "walk", must_happen = true}
    local idle = {name = "idle"}
    local new_hospital = {staff = {}, notifyOfStaffChange = function() end, name = "IRIS"}
    local staff = {
      action_queue = {operation, walk, idle},
      mp_in_transit = {to = 2, x = 5, y = 6},
      mp_transfer_walk = walk,
      tile_x = 1, tile_y = 1, mp_id = 28,
      profile = {getFullName = function() return "P. ANDERS" end},
    }
    function staff:getCurrentAction() return self.action_queue[1] end
    function staff:setTile(x, y) self.tile_x, self.tile_y = x, y end
    function staff:setHospital(h) self.hospital = h end
    function staff:onPlaceInCorridor() self.placed = true end
    function staff:getRoom() return self.in_room end
    function staff:setNextAction(action, high) self.next_action, self.next_high = action, high end
    local world = setmetatable({mp_transfers = {staff}, hospitals = {{}, new_hospital}, app = {}},
        {__index = World})
    return world, staff, new_hospital, walk, idle
  end

  local saved
  before_each(function()
    saved = {MultiplayerSession = _G.MultiplayerSession, _S = _G._S}
    _G.MultiplayerSession = {tellPlayer = function() end}
    _G._S = {multiplayer_window = {staff_arrived_note = "%s"}}
  end)
  after_each(function()
    _G.MultiplayerSession, _G._S = saved.MultiplayerSession, saved._S
  end)

  it("someone still operating has not arrived yet", function()
    local world, staff, new_hospital = makeTransfer()
    world:_tickCoopTransfers()
    assert.is_not_nil(staff.mp_in_transit)
    assert.are.same({}, new_hospital.staff)
    assert.are.same({staff}, world.mp_transfers)
  end)

  it("they arrive once their walk over is done", function()
    local world, staff, new_hospital, _, idle = makeTransfer()
    table.remove(staff.action_queue, 1) -- the operation is over: walking now
    world:_tickCoopTransfers()
    assert.is_not_nil(staff.mp_in_transit)
    staff.action_queue = {idle} -- the walk is over
    world:_tickCoopTransfers()
    assert.is_nil(staff.mp_in_transit)
    assert.are.same({staff}, new_hospital.staff)
    assert.are.equal(new_hospital, staff.hospital)
    assert.are.equal(5, staff.tile_x)
    assert.is_true(staff.placed)
  end)

  it("one whose walk an order of the old room cut short is taken out of it", function()
    -- (Jan, 2026-12-12: a surgeon sent from a GP's desk went back to the
    -- desk; he was moved to the new hospital's tile while still the room's
    -- doctor, and stayed there.)
    local saved_pickup = _G.PickupAction
    _G.PickupAction = function() return {name = "pickup"} end
    local world, staff, new_hospital = makeTransfer()
    local desk = {name = "use_object"}
    staff.action_queue = {desk} -- the room's next order replaced the walk
    staff.in_room, staff.user_of = {}, {}
    world:_tickCoopTransfers()
    _G.PickupAction = saved_pickup
    assert.is_nil(staff.mp_in_transit)
    assert.are.same({staff}, new_hospital.staff)
    assert.are.equal(new_hospital, staff.hospital)
    -- Not moved under the room's feet: picked up and put down there.
    assert.are.equal(1, staff.tile_x)
    assert.is_nil(staff.placed)
    assert.is_true(staff.pickup)
    assert.are.equal("pickup", staff.next_action.name)
    assert.are.same({5, 6}, staff.next_action.mp_place)
    assert.is_true(staff.next_high)
  end)
end)

describe("world.lua co-op patients: ", function()
  local function makeWorld(open, attempts)
    local hospitals = {}
    for i, is_open in ipairs(open) do
      hospitals[i] = {opened = is_open, spawn_attempts = attempts or 0}
    end
    return setmetatable({hospitals = hospitals, mp_coop = {players = #open}}, {__index = World})
  end

  it("a patient whose turn is at a closed hospital goes to the next open one", function()
    local world = makeWorld({false, false, true})
    -- Turn of hospital 1 (closed), then 2 (closed), then 3 (open).
    assert.are.equal(world.hospitals[3], world:_coopPatientHospital())
    world.hospitals[1].spawn_attempts = 1
    assert.are.equal(world.hospitals[3], world:_coopPatientHospital())
    world.hospitals[1].spawn_attempts = 2
    assert.are.equal(world.hospitals[3], world:_coopPatientHospital())
  end)

  it("the next open hospital after the closed one, in hospital order", function()
    local world = makeWorld({true, false, true})
    world.hospitals[1].spawn_attempts = 1 -- turn of hospital 2 (closed)
    assert.are.equal(world.hospitals[3], world:_coopPatientHospital())
    world = makeWorld({true, true, false})
    world.hospitals[1].spawn_attempts = 2 -- turn of hospital 3 (closed): round to 1
    assert.are.equal(world.hospitals[1], world:_coopPatientHospital())
  end)

  it("open hospitals keep their own turns, and nobody comes while all are closed", function()
    local world = makeWorld({true, true, true})
    world.hospitals[2].spawn_attempts = 1
    assert.are.equal(world.hospitals[2], world:_coopPatientHospital())
    assert.is_nil(makeWorld({false, false}):_coopPatientHospital())
  end)

  it("a winner who stays on the level keeps getting patients, one out of the race does not", function()
    -- (Jan, 2026-11-21: Argus won, stayed, and no patient came any more.)
    local world = makeWorld({true, true})
    local winner, other = world.hospitals[1], world.hospitals[2]
    winner.mp_place, winner.mp_place_how = 1, "won"
    -- Won, not staying (yet): its turn goes to the next hospital.
    assert.are.equal(other, world:_coopPatientHospital())
    winner.win_declined = true
    assert.are.equal(winner, world:_coopPatientHospital())
    -- The other one out of the race: its turn comes to the winner who stays.
    other.mp_place, other.mp_place_how = 2, "out"
    winner.spawn_attempts = 1 -- turn of hospital 2
    assert.are.equal(winner, world:_coopPatientHospital())
    assert.is_true(world:_patientsCanArrive())
    winner.win_declined = nil
    assert.is_false(world:_patientsCanArrive())
  end)
end)

-- Multiplayer: people come to a hospital by an edge point near it (Argus:
-- patients walked across the whole map), World:spawnPointFor.
describe("world.lua multiplayer spawn points: ", function()
  -- Six edge points; the walk from the desk at (50, 50) to each is given.
  local function makeWorld(walks, opts)
    opts = opts or {}
    local points = {}
    for i = 1, 6 do points[i] = {x = i, y = 1, direction = "north"} end
    local world = setmetatable({
      spawn_points = points,
      mp_coop = not opts.single and {players = 2} or nil,
      month = 1,
      searches = 0,
    }, {__index = World})
    world.game_date = {monthOfGame = function() return world.month end}
    function world:getPathDistance(_, _, x2, _)
      self.searches = self.searches + 1
      return walks[x2]
    end
    local desks = opts.desks or {{tile_x = 50, tile_y = 50}}
    local hospital = {getReceptionDesks = function() return desks end}
    return world, hospital, desks
  end

  -- Which points come up over many picks.
  local function picked(world, hospital)
    local seen = {}
    for _ = 1, 200 do seen[world:spawnPointFor(hospital).x] = true end
    return seen
  end

  it("picks among the nearest few, never a far one", function()
    -- Nearest 20 (point 1), then 21 (6) and 22 (2); 30 and 31 are within
    -- reach but three is enough; 80 is far.
    local world, hospital = makeWorld({20, 22, 30, 31, 80, 21})
    assert.are.same({[1] = true, [2] = true, [6] = true}, picked(world, hospital))
    assert.are.same({1, 6, 2}, hospital.mp_spawn_near.points)
  end)

  it("leaves out points much further than the nearest", function()
    local world, hospital = makeWorld({20, 60, nil, nil, nil, 36})
    assert.are.same({[1] = true}, picked(world, hospital))
  end)

  it("any point when none can be walked to, or without a staffed desk", function()
    local world, hospital = makeWorld({})
    local count = 0
    for _ in pairs(picked(world, hospital)) do count = count + 1 end
    assert.are.equal(6, count)
    assert.are.same({}, hospital.mp_spawn_near.points)
    world, hospital = makeWorld({20, 22, 30, 31, 80, 21}, {desks = {}})
    assert.is_true(picked(world, hospital)[5])
  end)

  it("walks are looked at again only in a new month or with other desks", function()
    local world, hospital, desks = makeWorld({20, 22, 30, 31, 80, 21},
        {desks = {{tile_x = 50, tile_y = 50}, {tile_x = 60, tile_y = 50}}})
    world:spawnPointFor(hospital)
    local searches = world.searches
    assert.are.equal(12, searches)
    -- The same desks in another order (they come from a pairs() walk).
    desks[1], desks[2] = desks[2], desks[1]
    world:spawnPointFor(hospital)
    assert.are.equal(searches, world.searches)
    world.month = 2
    world:spawnPointFor(hospital)
    assert.are.equal(2 * searches, world.searches)
    desks[2] = nil
    world:spawnPointFor(hospital)
    assert.are.equal(2 * searches + 6, world.searches)
  end)

  it("single player: any point, and no walks looked at", function()
    local world, hospital = makeWorld({20, 22, 30, 31, 80, 21}, {single = true})
    assert.is_true(picked(world, hospital)[5])
    assert.are.equal(0, world.searches)
    assert.is_nil(hospital.mp_spawn_near)
  end)
end)

describe("world.lua VIP visits: ", function()
  local saved_t_random, saved_round

  before_each(function()
    -- As App:init defines them (the tests have no App).
    saved_t_random, saved_round = math.t_random, math.round
    math.round = math.round or function(x) return math.floor(x + 0.5) end
    math.t_random = function(a, c, b)
      assert(a < c, "Left boundary a should be less than center c.")
      assert(c < b, "Right boundary b should more than center c.")
      return c
    end
  end)

  after_each(function()
    math.t_random, math.round = saved_t_random, saved_round
  end)

  local function makeWorld(mayor_launch)
    return setmetatable({
      map = {level_config = {gbv = {MayorLaunch = mayor_launch}}},
      game_date = Date(1, 1, 1),
    }, {__index = World})
  end

  it("plans the next visit around the level's MayorLaunch days", function()
    local date = makeWorld(150):_generateNextVipDate()
    assert.are.equal(Date(1, 1, 1):plusDays(150):tostring(), date:tostring())
  end)

  it("still plans a visit when a level sets MayorLaunch to 0 or 1", function()
    for _, value in ipairs({0, 1}) do
      local date = makeWorld(value):_generateNextVipDate()
      assert.is_true(date > Date(1, 1, 1))
    end
  end)
end)

-- Multiplayer: the crosshair shows only over rats the player may shoot (the
-- shoot_rat command's rule), not over rats on other hospitals' land (Argus,
-- 2026-11-22).
describe("world.lua: rats the player may shoot", function()
  local function hospital(tiles)
    return {isInHospital = function(_, x, y) return tiles[x .. "," .. y] == true end}
  end
  local mine = hospital({["5,5"] = true})
  local theirs = hospital({["9,9"] = true})

  it("are the player's own or on their land", function()
    local world = setmetatable({}, {__index = World})
    assert.is_true(world:mayShootRat(mine, {tile_x = 5, tile_y = 5}))
    assert.is_false(world:mayShootRat(mine, {tile_x = 9, tile_y = 9}))
    -- (A rat sent to a hospital is that hospital's, wherever it runs.)
    assert.is_true(world:mayShootRat(mine, {hospital = mine, tile_x = 9, tile_y = 9}))
    assert.is_false(world:mayShootRat(mine, {hospital = theirs, tile_x = 5, tile_y = 5}))
    assert.is_false(world:mayShootRat(mine, {mp_in_transit = true, tile_x = 5, tile_y = 5}))
  end)

  it("are the only ones near the cursor when a hospital is given", function()
    local rat = {tile_x = 9, tile_y = 9, th = {getPosition = function() return 0, 0 end}}
    local world = setmetatable({
      map = {
        ScreenToWorld = function(_, x, y) return x, y end,
        WorldToScreen = function(_, x, y) return x, y end,
      },
      entity_map = {getRatsAtCoordinate = function(_, x, y) return x == 9 and y == 9 and {rat} or {} end},
      isOnMap = function() return true end,
    }, {__index = World})
    assert.is_true(world:isNearRat(9, 9))
    assert.is_false(world:isNearRat(9, 9, mine))
    assert.is_true(world:isNearRat(9, 9, theirs))
  end)
end)

-- Normal became slower, to sit between Slower and the old Normal, and Max
-- speed and And then some more moved down with it (OpenTH issue 10).
describe("world.lua: game speeds", function()
  local function world_at(hours_per_tick, tick_rate)
    return setmetatable({hours_per_tick = hours_per_tick, tick_rate = tick_rate}, {__index = World})
  end

  local function converted(old, hours_per_tick, tick_rate)
    local world = world_at(hours_per_tick, tick_rate)
    world:_convertOldSpeed(old)
    return world:getCurrentSpeed()
  end

  it("of a save from before the change keep their names", function()
    assert.equal("Pause", converted(272, 0, 1))
    assert.equal("Slowest", converted(272, 1, 56))
    assert.equal("Slower", converted(272, 1, 12))
    assert.equal("Normal", converted(272, 1, 3)) -- (now Max speed's numbers)
    assert.equal("Max speed", converted(272, 1, 2)) -- (now And then some more's)
    assert.equal("And then some more", converted(272, 1, 1))
    assert.equal("Speed Up", converted(208, 8, 1))
  end)

  it("of older saves keep their names too, converted only once", function()
    assert.equal("Normal", converted(182, 1, 3))
    assert.equal("Max speed", converted(182, 1, 1))
    assert.equal("And then some more", converted(182, 3, 1))
    assert.equal("Slower", converted(207, 1, 6)) -- (now Normal's numbers)
    assert.equal("Normal", converted(207, 2, 3))
    assert.equal("Max speed", converted(207, 1, 1))
  end)

  it("that no table knows become Normal", function()
    local world = world_at(5, 5)
    world.setSpeed = function(self, speed) self.asked = speed end
    world:_convertOldSpeed(272)
    assert.equal("Normal", world.asked)
  end)

  it("take the same steps in multiplayer up to Max speed, Normal two an hour", function()
    local function hours_in(speed, steps)
      local world, hours = world_at(1, 3), 0
      world.mp_speed = speed
      for _ = 1, steps do hours = hours + world:_mpHoursForStep() end
      return hours
    end
    for speed, frames in pairs({["Slowest"] = 3, ["Slower"] = 3, ["Normal"] = 3, ["Max speed"] = 3,
        ["And then some more"] = 2}) do
      assert.equal(frames, world_at(1, 3):_mpStepFrames(speed), speed)
    end
    assert.equal(30, hours_in("Slower", 120))
    assert.equal(60, hours_in("Normal", 120))
    assert.equal(120, hours_in("Max speed", 120))
    assert.equal(120, hours_in("And then some more", 120))
    assert.equal(0, hours_in("Pause", 120))
  end)
end)
