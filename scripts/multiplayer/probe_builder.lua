-- Helpers that perform player actions through the game's own UI code paths
-- (UIEditRoom, UIPlaceObjects, staff profiles), without mouse input.
-- Diagnostic / experimental: used by sync_probe.lua to build a busier
-- hospital, and as the first "apply a command" implementation.
--
-- Every function is deterministic given the game state: it searches tiles in
-- a fixed order and consumes gameplay randomness only where the game itself
-- would (e.g. staff profile generation).

local builder = {}

-- The hospital the helpers act for (multiplayer co-op probes set it).
builder.hospital = nil
local function hospital_of(world) return builder.hospital or world.hospitals[1] end

--! Is something other than litter on this tile? (Rooms and objects may be
--! put down over litter: the game sweeps it away. Bots counting litter as
--! taken floor found no space for a 4x4 room with half their land free,
--! 2026-11-11.)
function builder.solid_object(world, x, y)
  for _, obj in ipairs(world:getObjects(x, y) or {}) do
    if obj.object_type.id ~= "litter" then return true end
  end
  return false
end

--! Is every tile of the rectangle (plus a one-tile margin) free hospital floor?
local function rect_is_free(world, x, y, w, h)
  local hospital = hospital_of(world)
  local th = world.map.th
  local mw, mh = th:size()
  if x - 1 < 1 or y - 1 < 1 or x + w > mw or y + h > mh then return false end
  for tx = x - 1, x + w do
    for ty = y - 1, y + h do
      if not hospital:isInHospital(tx, ty) or world:getRoom(tx, ty) then return false end
      local flags = th:getCellFlags(tx, ty)
      if not (flags.buildable and flags.passable) then return false end
      if builder.solid_object(world, tx, ty) then return false end
    end
  end
  return true
end

--! Find the nearest free rectangle to (cx, cy), scanning in a fixed order.
--!param extra (function) optional; x, y -> also acceptable?
function builder.find_free_rect(world, cx, cy, w, h, max_radius, extra)
  for r = 0, max_radius or 30 do
    -- (A bot's think may stop here for now: bot.lua pause.)
    if builder.pause then builder.pause() end
    for dy = -r, r do
      for dx = -r, r do
        if math.max(math.abs(dx), math.abs(dy)) == r then
          local x, y = cx + dx, cy + dy
          if rect_is_free(world, x, y, w, h) and (not extra or extra(x, y)) then return x, y end
        end
      end
    end
  end
end

--! Build a room of the given type at an exact rectangle, the way a player
--! would: outline, door, (no windows), clear area, required objects, confirm.
--!param door (table) optional {x=, y=, wall=} door position; otherwise the
--!  first valid position around the edge (fixed search order) is used.
--!param no_wait (bool) if true, fail instead of ticking the game while
--!  people walk out of the area (used when applying lockstep commands, which
--!  must not advance game time).
--!return room on success, or nil and an error message.
function builder.build_room(world, room_id, x, y, w, h, door, no_wait)
  -- The room editor works for ui.hospital; build for the helpers' hospital
  -- (multiplayer co-op setup builds in every player's hospital).
  local ui = world.ui
  local saved = ui.hospital
  ui.hospital = hospital_of(world)
  local results = {pcall(builder._build_room, world, room_id, x, y, w, h, door, no_wait)}
  ui.hospital = saved
  if not results[1] then error(results[2], 0) end
  return results[2], results[3], results[4]
end

function builder._build_room(world, room_id, x, y, w, h, door, no_wait)
  local ui = world.ui
  local room_type = TheApp.rooms[room_id]
  if not room_type then return nil, "unknown room type " .. room_id end
  if not hospital_of(world).research.research_progress[room_type] then
    return nil, room_id .. " is not available on this level"
  end

  local dlg = UIEditRoom(ui, room_type)
  ui:addWindow(dlg)

  -- 1. Walls
  dlg:setBlueprintRect(x, y, w, h)
  if not dlg.confirm_button.enabled then
    dlg:close()
    return nil, "invalid room outline"
  end
  dlg:confirm(true)
  if dlg.phase ~= "door" then
    dlg:close()
    return nil, "room would block part of the hospital"
  end

  -- 2. Door: given position, or first valid spot clockwise from the top-left.
  local candidates = {}
  if door then
    candidates[1] = door
  else
    -- Corner tiles are skipped: UIEditRoom:_finishRoomFoundation() handles the
    -- top-left corner specially and would not create a door there.
    for tx = x + 1, x + w - 2 do candidates[#candidates + 1] = {x = tx, y = y, wall = "north"} end
    for ty = y + 1, y + h - 2 do candidates[#candidates + 1] = {x = x + w - 1, y = ty, wall = "east"} end
    for tx = x + w - 2, x + 1, -1 do candidates[#candidates + 1] = {x = tx, y = y + h - 1, wall = "south"} end
    for ty = y + h - 2, y + 1, -1 do candidates[#candidates + 1] = {x = x, y = ty, wall = "west"} end
  end
  local placed_door
  for _, c in ipairs(candidates) do
    dlg:setDoorBlueprint(c.x, c.y, c.wall)
    if dlg.blueprint_door.valid then
      placed_door = c
      dlg:placeDoorBlueprint() -- confirms -> windows phase
      break
    end
  end
  if not placed_door then
    dlg:abortRoom()
    return nil, "no valid door position"
  end

  -- 3. Windows: none. 4. Clear area: may need ticks for people to walk out.
  dlg:confirm(true)
  if no_wait and dlg.phase == "clear_area" then
    dlg:abortRoom()
    return nil, "people are standing in the area"
  end
  local guard = 0
  while dlg.phase == "clear_area" and guard < 2000 do
    TheApp:onTick()
    guard = guard + 1
  end
  if dlg.phase ~= "objects" and dlg.phase ~= "closed" then
    return nil, "room area did not clear (phase " .. tostring(dlg.phase) .. ")"
  end

  -- 5. Required objects: try every tile and orientation in a fixed order.
  local orientations = {"north", "east", "south", "west"}
  local attempts = 0
  while dlg.phase == "objects" and #dlg.objects > 0 and attempts < 20 do
    attempts = attempts + 1
    -- UIEditRoom fills dlg.objects with pairs() over a string-keyed table,
    -- whose order varies between processes (Lua string hash seeding). Pick
    -- objects in name order so every peer places them identically.
    local first = 1
    for i, o in ipairs(dlg.objects) do
      if o.object.id < dlg.objects[first].object.id then first = i end
    end
    dlg:setActiveIndex(first)
    local done = false
    for ty = y, y + h - 1 do
      for tx = x, x + w - 1 do
        for _, o in ipairs(orientations) do
          if dlg.objects[dlg.active_index].object.orientations[o] then
            dlg:setOrientation(o)
            dlg:setBlueprintCell(tx, ty)
            if dlg.object_blueprint_good then
              dlg:placeObject()
              done = true
              break
            end
          end
        end
        if done then break end
      end
      if done then break end
    end
    if not done then
      dlg:abortRoom()
      return nil, "could not place " .. dlg.objects[dlg.active_index].object.id
    end
  end

  -- 6. Confirm: pays for the room and marks it built.
  if dlg.phase == "objects" then
    if not dlg.confirm_button.enabled then
      dlg:abortRoom()
      return nil, "required objects missing"
    end
    dlg:confirm(true)
  end
  local room = world:getRoom(x, y)
  if not room or not room.is_active then
    return nil, "room not active after confirm"
  end
  return room, nil, placed_door
end

--! Place a single corridor object (bench, plant, desk...) like UIPlaceObjects.
function builder.place_object(world, object_id, x, y, orientation)
  local object_type = world.object_types[object_id]
  local footprint = object_type.orientations[orientation].footprint
  world:prepareFootprintTilesForBuild(footprint, x, y)
  local obj = world:newObject(object_id, x, y, orientation)
  local hospital = hospital_of(world)
  hospital:spendMoney(hospital:getObjectBuildCost(object_id), "probe: " .. object_id)
  return obj
end

--! Hire a staff member of the given class and place them at (x, y), using the
--! same sequence as Hospital:initStaff() for level-provided staff.
function builder.hire(world, class, x, y, skill)
  local hospital = hospital_of(world)
  -- If the tile is not corridor floor of the hospital (e.g. on a co-op map),
  -- use the nearest one that is, in a fixed search order.
  local th = world.map.th
  local function usable(tx, ty)
    local mw, mh = th:size()
    return tx >= 1 and ty >= 1 and tx <= mw and ty <= mh and hospital:isInHospital(tx, ty) and
        not world:getRoom(tx, ty) and th:getCellFlags(tx, ty).passable
  end
  if not usable(x, y) then
    local found = false
    for r = 1, 20 do
      for dy = -r, r do
        for dx = -r, r do
          if not found and math.max(math.abs(dx), math.abs(dy)) == r and usable(x + dx, y + dy) then
            x, y, found = x + dx, y + dy, true
          end
        end
      end
      if found then break end
    end
  end
  local midwife = class == "Midwife" -- (a nurse who may work in the Nursery)
  if midwife then class = "Nurse" end
  local profile = StaffProfile(world, class, _S.staff_class[class:lower()])
  if class == "Doctor" then
    profile:initDoctor(0, 0, 0, nil, nil, skill or 0.5)
  else
    profile:init(skill or 0.5)
    if midwife then profile:setMidwife() end
  end
  local staff = world:newEntity(profile.humanoid_class, 2, 2)
  staff:setProfile(profile)
  staff:setTile(x, y)
  hospital.staff[#hospital.staff + 1] = staff
  staff:setHospital(hospital)
  staff:onPlaceInCorridor()
  return staff
end

-- Player actions through the real game windows (used by ingame_probe.lua and
-- lobby_probe.lua).

-- Shared setup, identical on both peers, done before the session starts.
--!param keep_closed (bool) leave the hospital closed (the test opens it)
function builder.setup_scenario(world, scenario, keep_closed)
  local hospital = hospital_of(world)
  local cx, cy = world.map.th:getCameraTile(hospital:getPlayerIndex())
  local desk_x, desk_y = builder.find_free_rect(world, cx, cy, 1, 3, 25)
  builder.place_object(world, "reception_desk", desk_x, desk_y, "north")
  builder.hire(world, "Receptionist", desk_x + 2, desk_y + 2)
  if scenario == "busy" then
    for _, spec in ipairs({{"gp", 5, 5}, {"pharmacy", 4, 4}, {"general_diag", 5, 5},
        {"staff_room", 5, 5}, {"toilets", 4, 4}}) do
      local x, y = builder.find_free_rect(world, desk_x, desk_y, spec[2], spec[3], 40)
      if x or not keep_closed then
        assert(builder.build_room(world, spec[1], x, y, spec[2], spec[3]), "building " .. spec[1])
      else
        -- Co-op maps have smaller plots; leave out a room that does not fit.
        print("probe setup: no space for " .. spec[1] .. " in " .. tostring(hospital.name))
      end
    end
    for i, class in ipairs({"Doctor", "Doctor", "Doctor", "Nurse", "Nurse", "Handyman", "Handyman"}) do
      builder.hire(world, class, desk_x + i, desk_y + 3)
    end
  end
  if not keep_closed then hospital:open() end
  return desk_x, desk_y
end

--! A real mouse click on a map tile, as a person makes it: the mouse moves
--! there (the game finds what is under it), then the button goes down and up.
--! It goes through the whole game UI (GameUI, then the windows).
function builder.mouse_click(ui, tx, ty, button)
  local sx, sy = ui:WorldToScreen(tx + 0.5, ty + 0.5)
  local code = button == "right" and 3 or 1
  sx, sy = math.floor(sx), math.floor(sy)
  ui:onMouseMove(sx, sy, 0, 0)
  ui:onMouseDown(code, sx, sy)
  ui:onMouseUp(code, sx, sy)
end

-- Simulated mouse click at a map tile, in window-relative coordinates.
function builder.click_tile(ui, window, button, tx, ty)
  local sx, sy = ui:WorldToScreen(tx + 0.5, ty + 0.5)
  return window:onMouseUp(button, sx - window.x, sy - window.y)
end

function builder.ui_buy(world, desk_x, desk_y, object_id, log)
  local ui = world.ui
  local shop = UIFurnishCorridor(ui)
  ui:addWindow(shop)
  local found
  for _, o in ipairs(shop.objects) do
    if o.object.id == object_id then o.qty = o.qty + 1 found = true end
  end
  assert(found, "shop does not sell " .. object_id)
  local balance_before = world.hospitals[1].balance
  shop:confirm() -- opens UIPlaceObjects
  local place = ui:getWindow(UIPlaceObjects)
  assert(place, "no placement window")
  -- Same search order on both peers, but only this peer clicks. Nobody may
  -- stand there (the game ignores the click then).
  local x, y = builder.find_free_rect(world, desk_x, desk_y, 1, 1, 40,
      function(tx, ty) return not world:anyHumanoidObscuringArea(tx, ty) end)
  place:setBlueprintCell(x, y)
  place.object_cell_x, place.object_cell_y = x, y
  place:onMouseUp("left", 100000, 100000) -- a click outside the window
  log(string.format("UI: bought %s, clicked %d,%d (balance unchanged locally: %s)%s",
      object_id, x, y, tostring(world.hospitals[1].balance == balance_before),
      ui:getWindow(UIPlaceObjects) and " (click refused)" or ""))
  if ui:getWindow(UIPlaceObjects) then ui:getWindow(UIPlaceObjects):close() end
end

--! Buy an object in the corridor shop and put it into one of this
--! hospital's rooms of type `room_id` (a radiator in a working room, say):
--! the first tile and facing (fixed order) that the placement window shows
--! as allowed, then a click there. Returns the tile, or nil.
function builder.ui_buy_into_room(world, object_id, room_id, log)
  local ui = world.ui
  local room
  for _, r in pairs(world.rooms) do
    if r.room_info.id == room_id and r.hospital == ui.hospital and r.is_active and
        (not room or r.id < room.id) then
      room = r
    end
  end
  if not room then log("UI: no " .. room_id .. " to put a " .. object_id .. " into") return end
  local shop = UIFurnishCorridor(ui)
  ui:addWindow(shop)
  for _, o in ipairs(shop.objects) do
    if o.object.id == object_id then o.qty = o.qty + 1 end
  end
  shop:confirm()
  local place = ui:getWindow(UIPlaceObjects)
  if not place then log("UI: no placement window") return end
  local facings = {}
  for name in pairs(place.objects[1].object.orientations) do facings[#facings + 1] = name end
  table.sort(facings)
  local fx, fy
  for ty = room.y, room.y + room.height - 1 do
    for tx = room.x, room.x + room.width - 1 do
      for _, facing in ipairs(facings) do
        if not fx and not world:anyHumanoidObscuringArea(tx, ty) then
          place:setOrientation(facing)
          place:setBlueprintCell(tx, ty)
          if place.object_blueprint_good then fx, fy = tx, ty end
        end
      end
    end
  end
  if not fx then
    log(string.format("UI: no place for a %s in %s #%d", object_id, room_id, room.id))
    place:close()
    return
  end
  place.object_cell_x, place.object_cell_y = fx, fy
  place:onMouseUp("left", 100000, 100000) -- a click outside the window
  log(string.format("UI: put a %s into %s #%d at %d,%d facing %s", object_id, room_id, room.id,
      fx, fy, tostring(place.object_orientation)))
  if ui:getWindow(UIPlaceObjects) then ui:getWindow(UIPlaceObjects):close() end
  return fx, fy
end

--! Buy an object in the corridor shop and put it down on a corridor tile
--! where a person stands, as if they stepped there just after the click
--! (the window's own place, without its "somebody there" check).
function builder.ui_buy_under_person(world, object_id, log)
  local ui = world.ui
  local shop = UIFurnishCorridor(ui)
  ui:addWindow(shop)
  for _, o in ipairs(shop.objects) do
    if o.object.id == object_id then o.qty = o.qty + 1 end
  end
  shop:confirm()
  local place
  for _, window in ipairs(ui.windows) do
    if class.type(window) == "UIPlaceObjects" then place = window end
  end
  if not place then log("UI: no placement window") return end
  local people = {}
  for _, e in ipairs(world.entities) do
    if class.is(e, Humanoid) and e.tile_x and e.mp_id and not world:getRoom(e.tile_x, e.tile_y) and
        ui.hospital:isInHospital(e.tile_x, e.tile_y) then
      people[#people + 1] = e
    end
  end
  table.sort(people, function(a, b) return a.mp_id < b.mp_id end)
  for _, person in ipairs(people) do
    place:setBlueprintCell(person.tile_x, person.tile_y)
    if place.object_blueprint_good then
      log(string.format("UI: put a %s where %s #%d stands, at %d,%d (step %d)", object_id,
          tostring(person.humanoid_class), person.mp_id, person.tile_x, person.tile_y, TheApp.mp_session.step))
      place:placeObject()
      if ui:getWindow(UIPlaceObjects) then place:close() end
      return
    end
  end
  log("UI: nobody standing where a " .. object_id .. " fits")
  place:close()
end

function builder.ui_hire(world, desk_x, desk_y, class, log, score)
  local ui = world.ui
  local dlg = UIHireStaff(ui)
  ui:addWindow(dlg)
  -- "Doctor:surgeon": the first doctor with that skill (surgeon,
  -- psychiatrist, researcher, junior, consultant), else the first one;
  -- "...@research": placed straight into this hospital's room of that kind.
  -- With `score` (profile -> number, or nil for not this one): the one of
  -- those with the highest score (the first of equals).
  local skill, at_room
  class, at_room = class:match("^([^@]+)@?([%w_]*)$")
  class, skill = class:match("^(%a+):?(%a*)$")
  dlg:setCategory(class)
  -- (Its hospital's own list; a game without World:staffPool has one list.)
  local pool = (world.staffPool and world:staffPool() or world.available_staff)[class]
  assert(pool and #pool > 0, "nobody to hire in " .. class)
  local function has(profile)
    local v = profile["is_" .. skill]
    return v ~= nil and v ~= 0 and v ~= false
  end
  if skill ~= "" then
    for i, profile in ipairs(pool) do
      if has(profile) then
        dlg.current_index = i
        break
      end
    end
    class = class .. " (" .. skill .. (has(pool[dlg.current_index]) and "" or ": none, so any") .. ")"
  end
  if score then
    local any_with_skill = skill ~= "" and has(pool[dlg.current_index])
    local best
    for i, profile in ipairs(pool) do
      local v = (not any_with_skill or has(profile)) and score(profile)
      if v and (not best or v > best) then best, dlg.current_index = v, i end
    end
  end
  local hired = pool[dlg.current_index]
  local name = tostring(hired:getFullName()):gsub("^.*:", "")
  dlg.mouse_up_x, dlg.mouse_up_y = 0, 0 -- where the click happened
  dlg:hire() -- opens UIPlaceStaff
  local place = ui:getWindow(UIPlaceStaff)
  assert(place, "no staff placement window")
  -- Below the desk, or the nearest valid tile around it (fixed search order).
  local tx, ty = desk_x + 1, desk_y + 4
  place.tile_x, place.tile_y = tx, ty
  local r = 0
  while not place:_isValidStaffPlacement() and r < 12 do
    r = r + 1
    local found = false
    for dy = -r, r do
      for dx = -r, r do
        if not found and math.max(math.abs(dx), math.abs(dy)) == r then
          place.tile_x, place.tile_y = desk_x + 1 + dx, desk_y + 4 + dy
          found = place:_isValidStaffPlacement()
        end
      end
    end
  end
  if at_room ~= "" then
    local found
    for _, rm in pairs(world.rooms) do
      if not found and rm.hospital == ui.hospital and rm.built and rm.room_info.id == at_room then
        for y = rm.y + 1, rm.y + rm.height - 2 do
          for x = rm.x + 1, rm.x + rm.width - 2 do
            if not found then
              place.tile_x, place.tile_y = x, y
              found = place:_isValidStaffPlacement() and not world:getObject(x, y)
            end
          end
        end
      end
    end
    if not found then log("UI: no free tile in a " .. at_room .. " to hire into") end
  end
  tx, ty = place.tile_x, place.tile_y
  place.onMouseMove = function() end -- keep the tile we set (no real cursor)
  place:onMouseUp("left", 0, 0)
  log(string.format("UI: hired %s %s at %d,%d (pool size still %d) key %s", class, name,
      tx, ty, #pool, MultiplayerSession and MultiplayerSession.staffProfileKey(hired) or "-"))
  if ui:getWindow(UIHireStaff) then ui:getWindow(UIHireStaff):close() end
end

--! Draw a room in the room editor like a player: outline next to (cx, cy),
--! the first valid door clockwise from the top-left, optionally a window
--! on each wall, then confirm. In multiplayer the confirm
--! sends the build_room command; nothing is built locally yet.
--!param at (table) optional {x, y}: exact top-left corner instead of a search
--!param by_hand (bool) optional; multiplayer: place the furniture by hand
--!  afterwards (builder.furnish_tick); otherwise it is placed automatically
--!param door_toward (table) optional {x, y}: the door on whichever wall is
--!  the shortest walk from there (a bot: its reception), not the first one
--!  found clockwise (which put every door on the south wall)
--!param door_pref (table) optional: where an expert's room has its door
--!  (scripts/multiplayer/bot_learned.lua; columns seen from the door, the
--!  door's wall at the top): {wall =, col =} exactly there if it can go
--!  there, or {width =, cols = {a, b}} on a wall `width` tiles long, at one
--!  of those columns (a few tiles more to walk do)
function builder.ui_room(world, cx, cy, room_id, w, h, with_window, log, at, by_hand, door_toward, door_pref)
  local ui = world.ui
  local room_type = assert(TheApp.rooms[room_id], "unknown room " .. room_id)
  local x, y
  if at then x, y = at[1], at[2] else x, y = builder.find_free_rect(world, cx, cy, w, h, 40) end
  if not x then
    log(string.format("UI: no space for %s %dx%d", room_id, w, h))
    return false
  end
  local dlg = UIEditRoom(ui, room_type)
  dlg.mp_auto_furnish = not by_hand
  ui:addWindow(dlg)
  dlg:setBlueprintRect(x, y, w, h)
  dlg:confirm()
  if dlg.phase ~= "door" then
    log("UI: room outline refused at " .. x .. "," .. y)
    dlg:close()
    return
  end
  local candidates = {}
  for tx = x + 1, x + w - 2 do candidates[#candidates + 1] = {x = tx, y = y + h - 1, wall = "south"} end
  for ty = y + 1, y + h - 2 do candidates[#candidates + 1] = {x = x + w - 1, y = ty, wall = "east"} end
  if door_toward then
    for tx = x + 1, x + w - 2 do candidates[#candidates + 1] = {x = tx, y = y, wall = "north"} end
    for ty = y + 1, y + h - 2 do candidates[#candidates + 1] = {x = x, y = ty, wall = "west"} end
    -- The tile in front of each door, and how far it is to walk from there.
    local th = world.map.th
    local function outside(c)
      if c.wall == "south" then return c.x, c.y + 1 elseif c.wall == "north" then return c.x, c.y - 1
      elseif c.wall == "east" then return c.x + 1, c.y else return c.x - 1, c.y end
    end
    local mw, mh = th:size()
    local hospital = hospital_of(world)
    -- Open corridor floor in front of a door (3 wide, 3 deep): a door onto
    -- a one-tile gap between the room and an outer wall is short to walk
    -- to but cramped (patients queue there, nothing fits), as a person sees.
    local function open_floor(c, ox, oy)
      local nx, ny = ox - c.x, oy - c.y -- the way out of the door
      local n = 0
      for depth = 0, 2 do
        for side = -1, 1 do
          local tx, ty = ox + nx * depth + ny * side, oy + ny * depth + nx * side
          if tx >= 1 and ty >= 1 and tx <= mw and ty <= mh and th:getCellFlags(tx, ty).passable and
              hospital:isInHospital(tx, ty) and not world:getRoom(tx, ty) then
            n = n + 1
          end
        end
      end
      return n
    end
    for i, c in ipairs(candidates) do
      local ox, oy = outside(c)
      local d, open = nil, 0
      if ox >= 1 and oy >= 1 and ox <= mw and oy <= mh and th:getCellFlags(ox, oy).passable then
        d = world:getPathDistance(door_toward[1], door_toward[2], ox, oy)
        open = open_floor(c, ox, oy)
      end
      -- (Equal walks: the middle of a wall, then the order above.)
      local mid = (c.wall == "south" or c.wall == "north") and math.abs(c.x - (x + (w - 1) / 2))
          or math.abs(c.y - (y + (h - 1) / 2))
      -- Each tile of floor missing in front counts as 6 tiles more to walk.
      c.cost = (d or 100000) + (9 - open) * 6 + mid * 0.1 + i * 0.001
    end
    table.sort(candidates, function(a, b) return a.cost < b.cost end)
  end
  if door_pref then
    for i, c in ipairs(candidates) do
      local len = (c.wall == "north" or c.wall == "south") and w or h
      local col
      if c.wall == "north" then col = c.x - x
      elseif c.wall == "south" then col = w - 1 - (c.x - x)
      elseif c.wall == "west" then col = h - 1 - (c.y - y)
      else col = c.y - y end
      local bonus = 0
      if door_pref.wall then
        if c.wall == door_pref.wall and col == door_pref.col then bonus = -1000000 end
      elseif len == door_pref.width then
        bonus = (col == door_pref.cols[1] or col == door_pref.cols[2]) and -16 or -8
      end
      c.cost = (c.cost or i * 0.001) + bonus
    end
    table.sort(candidates, function(a, b) return a.cost < b.cost end)
  end
  local door_wall
  for _, c in ipairs(candidates) do
    -- (Swing doors: never with the second door on the top corner, which an
    -- older game still allows and then loses; UIEditRoom:setDoorBlueprint.)
    local corner = room_type.swing_doors and ((c.wall == "north" and c.x == x + 1) or
        (c.wall == "west" and c.y == y + 1))
    if not corner then dlg:setDoorBlueprint(c.x, c.y, c.wall) end
    if not corner and dlg.blueprint_door.valid then
      dlg:placeDoorBlueprint()
      door_wall = c.wall
      break
    end
  end
  if dlg.phase ~= "windows" then
    log("UI: no door position for " .. room_id)
    dlg:close()
    return
  end
  if with_window then
    -- A window on every wall tile that takes one (not the door's; not a wall
    -- another room or the building has already): as many as possible, for
    -- bots of every level (Jan, 2026-11-13: many bots' rooms had none or
    -- one). (Windows on the south and east walls once left blue markers on
    -- the corridor: builder.windowCell, 3fece4db.)
    local walls = {
      north = {}, west = {}, south = {}, east = {},
    }
    for tx = x + 1, x + w - 2 do
      walls.north[#walls.north + 1] = {tx, y}
      walls.south[#walls.south + 1] = {tx, y + h - 1}
    end
    for ty = y + 1, y + h - 2 do
      walls.west[#walls.west + 1] = {x, ty}
      walls.east[#walls.east + 1] = {x + w - 1, ty}
    end
    for _, wall in ipairs({"north", "west", "south", "east"}) do
      for _, c in ipairs(walls[wall]) do
        dlg:setWindowBlueprint(c[1], c[2], wall)
        if dlg.blueprint_window.anim and dlg.blueprint_window.valid then
          dlg:placeWindowBlueprint()
        end
      end
    end
    -- (The last blueprint tried and not placed leaves no marker behind.)
    dlg:setWindowBlueprint(nil, nil, nil)
  end
  dlg:confirm()
  log(string.format("UI: drew %s at %d,%d size %dx%d%s (editor %s; door on the %s wall)", room_id, x, y, w, h,
      with_window and " with a window" or "", dlg.phase, tostring(door_wall)))
  -- Until the room is built its floor stays blue (layer 4, value 24).
  local blue, th = 0, world.map.th
  for ty = y, y + h - 1 do
    for tx = x, x + w - 1 do
      if th:getCell(tx, ty, 4) == 24 then blue = blue + 1 end
    end
  end
  -- ... and its walls, door and windows stay drawn (the editor's pictures).
  local session = TheApp.mp_session
  local own = session and session.remote_blueprints[session.peer_id]
  local walls = 0
  for _, column in pairs(own and own.walls or {}) do
    if column.setTile then walls = walls + 1 else for _ in pairs(column) do walls = walls + 1 end end
  end
  log(string.format("UI: outline of %s after the checkmark: %d of %d tiles blue, %d wall pieces",
      room_id, blue, w * h, walls))
  return true
end

--! A tile to search from for this player's rooms and objects: the first
--! reception desk of their hospital, or else the free floor tile nearest the
--! middle of the hospital (its corners are often unusable).
function builder.anchor(world)
  local hospital = hospital_of(world)
  local desk = hospital:getReceptionDesks()[1]
  if desk and desk.tile_x then return desk.tile_x, desk.tile_y end
  local map, th = world.map, world.map.th
  local tiles, sx, sy = {}, 0, 0
  for y = 1, map.height do
    for x = 1, map.width do
      if hospital:isInHospital(x, y) then
        tiles[#tiles + 1] = {x, y}
        sx, sy = sx + x, sy + y
      end
    end
  end
  if #tiles == 0 then return nil end
  local cx, cy = sx / #tiles, sy / #tiles
  local best, best_d
  for _, t in ipairs(tiles) do
    local flags = th:getCellFlags(t[1], t[2])
    if flags.buildable and flags.passable and not world:getRoom(t[1], t[2]) then
      local d = (t[1] - cx) ^ 2 + (t[2] - cy) ^ 2
      if not best_d or d < best_d then best, best_d = t, d end
    end
  end
  best = best or tiles[1]
  return best[1], best[2]
end

--! Multiplayer, a room furnished by hand: call once per tick while it runs.
--! Waits for this player's room editor, then puts down one object at a
--! time like a click (each one a room_object command) and waits for it to
--! appear; a refused spot is not tried again. When the room is complete it
--! confirms (room_finish), or with `cancel` it cancels instead (room_abort).
--!return true when done
function builder.furnish_tick(world, state, log)
  local ui = world.ui
  local dlg = ui.edit_room
  -- A person watching: wait state.pace game hours between objects.
  local step = TheApp.mp_session and TheApp.mp_session.step or 0
  if state.not_before and step < state.not_before then return false end
  -- A room that was refused (no money, say) never opens its editor.
  state.since = state.since or step
  if not state.started and step > state.since + 200 then
    log("UI: furnishing: the room was not built")
    return true
  end
  if not (dlg and dlg.mp_room_id) then
    state.waited = (state.waited or 0) + 1
    if state.started and state.waited > 400 then log("UI: furnishing: editor gone") return true end
    return false
  end
  state.started = true
  state.waited = 0
  if state.cancel then
    -- Cancel: the walls come down (room_unbuild), then cancel once more in
    -- the outline phase to remove the room (room_delete), as in single player.
    local entry = world.mp_furnishing and world.mp_furnishing[dlg.mp_room_id]
    if not state.cancelled then
      log(string.format("UI: cancelled furnishing room #%d", dlg.mp_room_id))
      state.cancelled = dlg.mp_room_id
      dlg:cancel()
      return false
    elseif entry and entry.unbuilt and dlg.phase == "walls" then
      log(string.format("UI: removing room #%d", dlg.mp_room_id))
      dlg:cancel()
      return true
    end
    return false
  end
  if state.pending then
    -- Wait until the object is in the room (or the command was refused).
    local count = 0
    for _, o in ipairs(dlg.objects) do count = count + o.qty end
    if count < state.pending.count then
      log(string.format("UI: furnishing: %s is in the room", state.pending.id))
      state.pending = nil
      if state.pace then state.not_before = step + state.pace return false end
    elseif step > state.pending.by_step then
      state.pending = nil -- refused; that spot was marked as tried
    else
      return false
    end
  end
  if dlg.confirm_button.enabled and not (state.no_confirm and dlg.objects[1]) then
    if state.no_confirm then return true end
    log(string.format("UI: furnished room #%d; confirming", dlg.mp_room_id))
    dlg:confirm()
    return true
  end
  local o = dlg.objects[1]
  if not o then return state.no_confirm == true end
  state.tried = state.tried or {}
  local room = dlg.room
  local rx, ry, rw, rh = room.x, room.y, room.width, room.height
  for ty = ry, ry + rh - 1 do
    for tx = rx, rx + rw - 1 do
      for _, dir in ipairs({"north", "east", "south", "west"}) do
        local key = string.format("%s:%d,%d:%s", o.object.id, tx, ty, dir)
        if o.object.orientations[dir] and not state.tried[key] then
          dlg:setActiveIndex(1)
          dlg:setOrientation(dir)
          dlg:setBlueprintCell(tx, ty)
          if dlg.object_blueprint_good and not world:anyHumanoidObscuringArea(tx, ty) then
            state.tried[key] = true
            local count = 0
            for _, p in ipairs(dlg.objects) do count = count + p.qty end
            -- It runs `delay` game hours from now; a refusal shows as no change.
            local delay = TheApp.mp_session and TheApp.mp_session.delay or 2
            state.pending = {id = o.object.id, count = count, by_step = step + delay + 2}
            log(string.format("UI: furnishing: put %s at %d,%d facing %s", o.object.id, tx, ty, dir))
            if state.clicks then
              if not state.rotated then
                -- A right click turns the object (it must not close the editor).
                state.rotated = true
                builder.mouse_click(ui, tx, ty, "right")
                dlg:setOrientation(dir)
              end
              builder.mouse_click(ui, tx, ty) -- (the blueprint follows the mouse there)
            else
              dlg:placeObject()
            end
            return false
          end
        end
      end
    end
  end
  log("UI: furnishing: no place left for " .. o.object.id)
  -- (An edited room keeps its walls: the edit decides; a new one is
  -- given up.)
  if not state.edit then dlg:cancel() end
  return true
end

--! Edit one of this player's rooms like a person would (multiplayer): the
--! edit room button and a click on the room, then the steps in state.steps:
--!   pickup:<object>   pick up an object of the room (pick up mode, click)
--!   buy:<object>      buy one more in the purchase window (first allowed if "first")
--!   place             put every object waiting in the list into the room
--!   move:<dx>:<dy>    cancel (walls down), draw the room again shifted
--!   resize:<dw>:<dh>  cancel (walls down), draw the room again that much
--!                     bigger (growing left or up where right or down is
--!                     taken); without space it goes back as it was (FAILED)
--!   shrink:<side>     cancel (walls down), draw the room again one tile
--!                     smaller on that side (left, right, top or bottom)
--!   done              confirm (the room opens again)
--!   delete            cancel twice (walls down, then remove the room); once
--!                     when its walls are down already
--!   redraw            a room whose walls are down: drawn again where it was
--! state.adopt: the room's editor is open already (its walls may be down),
--! left over from an edit or furnishing that was given up or from before a
--! load (Bot:takeUpLeftovers): no click on the room, the steps at once.
--! A step that fails with the room's walls down never leaves it so (a room
--! nobody sees, still counted as being built, Argus 2026-11-30): it is
--! drawn again where it was, else removed.
--! Returns true when finished. Logs "UI: edit <step> ok" or "... FAILED".
function builder.edit_tick(world, state, log)
  local ui = world.ui
  local session = TheApp.mp_session
  local step = session.step
  local entry = state.room and world.mp_furnishing and world.mp_furnishing[state.room.id]
  local dlg = entry and entry.dlg
  local shown = dlg and ui.edit_room == dlg
  -- (A room taken up again: its editor shown, as a click on the room would;
  -- not while its new outline is on its way, room_rebuild.)
  if state.adopt and entry and not shown and not (entry.unbuilt and dlg.phase ~= "walls") then
    local room_builder = corsixth.require("mp_room_builder")
    for _, other in pairs(world.mp_furnishing) do
      if other ~= entry and ui.edit_room == other.dlg then room_builder.hide(world, other) end
    end
    if entry.unbuilt then room_builder.startRedraw(world, entry) else room_builder.show(world, entry) end
    shown = ui.edit_room == dlg
  end
  local function count()
    local n = 0
    for _, o in ipairs(dlg.objects) do n = n + o.qty end
    return n
  end
  -- A failed step with the walls down (or of a room taken up again): back
  -- where it was (an edited room), else the room removed; then no more.
  local function recover(what)
    if not ((entry and entry.unbuilt) or state.adopt) or state.recovering == "delete" then return false end
    local again = entry and entry.unbuilt and entry.edit and not state.recovering
    state.recovering = again and "redraw" or "delete"
    state.steps = again and {"redraw", "place", "done"} or {"delete"}
    state.i, state.since, state.failed = 1, step, true
    state.drawn, state.walls_since, state.deleting = nil, nil, nil
    log(string.format("UI: edit: %s; the room is %s at step %d", what,
        again and "drawn again where it was" or "removed", step))
    return true
  end
  local function finish_step(ok, what)
    log(string.format("UI: edit %s %s at step %d", state.current or "?", ok and "ok" or ("FAILED: " .. what), step))
    state.current, state.wait = nil, nil
    state.i = state.i + 1
    if not ok and not recover(what) then state.i = #state.steps + 1 end
  end
  if not state.room and state.adopt then
    state.room = world.rooms[state.room_id]
    if not state.room then log("UI: edit: room #" .. tostring(state.room_id) .. " is gone") return true end
    log(string.format("UI: edit: taking up %s #%d again (%s)", state.room_type, state.room.id,
        table.concat(state.steps, ", ")))
    state.i, state.since = 1, step
    return false
  end
  if not state.room then
    for _, room in pairs(world.rooms) do
      if room.room_info.id == state.room_type and room.hospital == ui.hospital and room.built and
          room.is_active and (not state.room or room.id < state.room.id) and
          (not state.room_id or room.id == state.room_id) then
        state.room = room
      end
    end
    if not state.room then log("UI: edit: no " .. state.room_type .. " to edit") return true end
    local x, y = state.room.x + 1, state.room.y + 1
    ui:setEditRoom(true)
    local sx, sy = ui:WorldToScreen(x + 0.5, y + 0.5)
    ui:onMouseUp(1, sx, sy)
    log(string.format("UI: edit: clicked %s #%d at %d,%d", state.room_type, state.room.id, x, y))
    state.i, state.since = 1, step
    if state.steps[1] == "tool" then
      -- The player picks the edit room tool again while the room empties.
      ui:setEditRoom(true)
      log("UI: edit: chose the edit room tool again while waiting")
      state.i = 2
    end
    return false
  end
  if state.i > #state.steps then return true end
  -- Wait for this player's editor (the room empties first). A room whose
  -- walls are down is drawn again or removed from the outline phase.
  if not state.current then
    local from_walls = entry and entry.unbuilt and
        (state.steps[state.i] == "redraw" or state.steps[state.i] == "delete")
    if not (shown and (dlg.phase == "objects" or (from_walls and dlg.phase == "walls"))) then
      if step - state.since > 300 and not state.giving_back and not state.adopt then
        -- The room was asked for (everybody walks out) but its editor has
        -- not opened yet: the edit is given up, but the room is still
        -- waited for and given back as it was (confirmed) once it opens,
        -- else it would stay closed.
        log(string.format("UI: edit %s FAILED: editor did not open at step %d; the room is given back when it does",
            state.steps[state.i] or "?", step))
        state.giving_back = true
        state.failed = true
        state.steps, state.i, state.since = {"done"}, 1, step
      elseif step - state.since > 3000 then
        state.current = state.current or state.steps[state.i]
        finish_step(false, "editor did not open")
      end
      return false
    end
    state.current = state.steps[state.i]
    state.since = step
    local name, a1, a2 = state.current:match("^(%w+):?([%w_%-]*):?([%-%d]*)$")
    state.name, state.a1, state.a2 = name, a1, a2
    if name == "pickup" then
      local obj
      for o in pairs(dlg.room.objects) do
        if o.object_type.id == a1 and o ~= dlg.room.door and (not obj or o.mp_id < obj.mp_id) then obj = o end
      end
      if not obj then finish_step(false, "no " .. a1) return false end
      state.before = count()
      dlg:pickupItems()
      builder.mouse_click(ui, obj.tile_x, obj.tile_y)
    elseif name == "buy" then
      dlg:purchaseItems()
      local shop = ui:getWindow(UIFurnishCorridor)
      if not shop then finish_step(false, "no purchase window") return false end
      local index
      for i, o in ipairs(shop.objects) do
        if not index and (a1 == "first" or o.object.id == a1) then index = i end
      end
      if not index then shop:close() finish_step(false, "nothing to buy") return false end
      state.bought = shop.objects[index].object.id
      state.before = count()
      shop:purchaseItem(index, 1)
      shop:confirm()
    elseif name == "place" then
      -- (In an edited room an extra with no place left stays in the list:
      -- the room is confirmed without it.)
      state.placing = {no_confirm = true, clicks = true, edit = true}
    elseif name == "move" or name == "resize" or name == "shrink" then
      state.old = {x = dlg.room.x, y = dlg.room.y, w = dlg.room.width, h = dlg.room.height}
      dlg:cancel()
    elseif name == "redraw" then
      -- (Its walls are down already: the outline it had, from the entry.)
      state.old = {x = entry.x, y = entry.y, w = entry.w, h = entry.h}
    elseif name == "done" then
      dlg:confirm()
    elseif name == "delete" then
      state.deleting = 1
      if not entry.unbuilt then dlg:cancel() end
    else
      finish_step(false, "unknown step")
    end
    return false
  end
  local name = state.name
  if step - state.since > 800 then
    -- (Things that would not go back in: the room is confirmed if it has
    -- what it needs, rather than left in the editor.)
    if name == "place" and shown and dlg.phase == "objects" and dlg.confirm_button.enabled then
      log(string.format("UI: edit: %d thing(s) left out at step %d", #dlg.objects, step))
      finish_step(true)
      return false
    end
    finish_step(false, "timed out")
    return false
  end
  if name == "pickup" then
    if shown and count() > state.before then finish_step(true) end
  elseif name == "buy" then
    if shown and count() > state.before then
      log("UI: edit: bought " .. state.bought)
      finish_step(true)
    end
  elseif name == "place" then
    if shown and dlg.phase == "objects" and builder.furnish_tick(world, state.placing, log) then
      -- (Extras left over: fine as long as the room has what it needs.)
      if #dlg.objects > 0 and dlg.confirm_button.enabled then
        log(string.format("UI: edit: %d extra(s) left out at step %d", #dlg.objects, step))
        finish_step(true)
      elseif #dlg.objects > 0 and state.shrunk then
        -- What the room needs did not fit into the smaller room: walls down
        -- again, back to its old size, its things put back.
        log(string.format("UI: edit: the smaller room cannot take what it needs; back to its size at step %d", step))
        local back = state.shrunk
        state.shrunk = nil
        -- (A shrink that did not work: Bot:editTick leaves the room, and
        -- rooms of its type, alone from now on. It was not counted as
        -- failed before, and the same operating theatre was taken in three
        -- times in a game, 2026-12-10.)
        state.failed, state.shrink_failed = true, true
        table.insert(state.steps, state.i + 1, string.format("resize:%d:%d", back[1], back[2]))
        table.insert(state.steps, state.i + 2, "place")
        finish_step(true)
      else
        finish_step(#dlg.objects == 0, "objects left")
      end
    end
  elseif name == "move" or name == "resize" or name == "shrink" or name == "redraw" then
    if shown and entry.unbuilt and dlg.phase == "walls" and not state.drawn then
      -- Draw it again a little further (the first offset that works), or
      -- bigger ({dx, dy, extra w, extra h}); the old place last.
      local a, b = tonumber(state.a1) or 1, tonumber(state.a2) or 0
      local tries = {{a, b, 0, 0}, {-a, -b, 0, 0}, {b, a, 0, 0}, {-b, -a, 0, 0}, {0, 0, 0, 0}}
      if name == "resize" then
        tries = {{0, 0, a, b}, {-a, 0, a, b}, {0, -b, a, b}, {-a, -b, a, b}, {0, 0, a, 0}, {-a, 0, a, 0},
            {0, 0, 0, b}, {0, -b, 0, b}, {0, 0, 0, 0}}
      elseif name == "shrink" then
        local by_side = {left = {1, 0, -1, 0}, right = {0, 0, -1, 0}, top = {0, 1, 0, -1}, bottom = {0, 0, 0, -1}}
        tries = {by_side[state.a1] or by_side.right, {0, 0, 0, 0}}
      elseif name == "redraw" then
        tries = {{0, 0, 0, 0}}
      end
      for _, d in ipairs(tries) do
        if not state.drawn then
          dlg:setBlueprintRect(state.old.x + d[1], state.old.y + d[2], state.old.w + d[3], state.old.h + d[4])
          if dlg.confirm_button.enabled then
            dlg:confirm()
            if dlg.phase == "door" then
              local r = dlg.blueprint_rect
              -- The door on the south wall if it can go there, else the
              -- north, west or east one (a room against a wall below).
              local spots = {}
              for tx = r.x + 1, r.x + r.w - 2 do spots[#spots + 1] = {tx, r.y + r.h - 1, "south"} end
              for tx = r.x + 1, r.x + r.w - 2 do spots[#spots + 1] = {tx, r.y, "north"} end
              for ty = r.y + 1, r.y + r.h - 2 do spots[#spots + 1] = {r.x, ty, "west"} end
              for ty = r.y + 1, r.y + r.h - 2 do spots[#spots + 1] = {r.x + r.w - 1, ty, "east"} end
              for _, spot in ipairs(spots) do
                if dlg.phase == "door" then
                  dlg:setDoorBlueprint(spot[1], spot[2], spot[3])
                  if dlg.blueprint_door.valid then dlg:placeDoorBlueprint() end
                end
              end
              if dlg.phase == "windows" then
                state.drawn = {x = r.x, y = r.y}
                log(string.format("UI: edit: drew the room again at %d,%d", r.x, r.y))
                dlg:confirm()
              else
                dlg:cancel()
              end
            end
          end
        end
      end
      -- (Right after the walls come down the old floor may not take a room
      -- yet: try again every step for a while before giving up.)
      state.walls_since = state.walls_since or step
      if not state.drawn and step - state.walls_since > 300 then
        state.walls_since = nil
        finish_step(false, "no place to move to")
      end
    elseif shown and state.drawn and not entry.unbuilt and dlg.phase == "objects" then
      log(string.format("UI: edit: room now at %d,%d size %dx%d (was %d,%d size %dx%d)", dlg.room.x, dlg.room.y,
          dlg.room.width, dlg.room.height, state.old.x, state.old.y, state.old.w, state.old.h))
      state.drawn = nil
      -- (A room that could not grow is back as it was: say so, then
      -- put its things back and confirm as usual.)
      local grown = dlg.room.width * dlg.room.height > state.old.w * state.old.h
      if name == "shrink" and dlg.room.width * dlg.room.height >= state.old.w * state.old.h then
        log("UI: edit shrink FAILED: drawn as it was at step " .. step)
        state.failed = true
        state.current, state.wait = nil, nil
        state.i = state.i + 1
        return false
      end
      if name == "shrink" then
        state.shrunk = {state.old.w - dlg.room.width, state.old.h - dlg.room.height}
      end
      if name == "resize" and not grown then
        log("UI: edit resize FAILED: no space to grow at step " .. step)
        state.grew = false
        state.current, state.wait = nil, nil
        state.i = state.i + 1
        return false
      end
      state.grew = grown or nil
      finish_step(true)
    end
  elseif name == "done" then
    if not entry and state.room.is_active then finish_step(true) end
  elseif name == "delete" then
    if state.deleting == 1 and shown and entry.unbuilt and dlg.phase == "walls" then
      state.deleting = 2
      dlg:cancel() -- a paid room asks first
      local confirm = ui:getWindow(UIConfirmDialog)
      if confirm then confirm:ok() end
    elseif state.deleting == 2 and not world.rooms[state.room.id] then
      finish_step(true)
    end
  end
  return false
end

--! A free w x h rectangle that has a person standing in it right now
--! (to test that building waits for people to walk out). Nil if none.
function builder.rect_with_person(world, w, h)
  local hospital = hospital_of(world)
  local th = world.map.th
  -- Like rect_is_free, but without the one-tile margin.
  local function free(x, y)
    for tx = x, x + w - 1 do
      for ty = y, y + h - 1 do
        if not hospital:isInHospital(tx, ty) or world:getRoom(tx, ty) or world:getObject(tx, ty) then
          return false
        end
        local flags = th:getCellFlags(tx, ty)
        if not (flags.buildable and flags.passable) then return false end
      end
    end
    return true
  end
  for _, e in ipairs(world.entities) do
    if class.is(e, Humanoid) and e.tile_x and not class.is(e, Receptionist) then
      for dx = 0, w - 1 do
        for dy = 0, h - 1 do
          local x, y = e.tile_x - dx, e.tile_y - dy
          if free(x, y) then return x, y end
        end
      end
    end
  end
end

--! Test setup at the start of a multiplayer game, the same on every peer
--! before the first step: test-only commands and the scenario's hospital
--! (each player's, in co-op). Returns this player's desk tile.
--! Test-only commands, registered on every peer.
function builder.register_handlers()
  -- The level's goals of a hospital decided by the test: {target, outcome =
  -- "win" (all goals reached) or "lose" (bankrupt)}; nil outcome: the real check.
  MultiplayerSession.default_handlers.probe_goals = function(w, cmd)
    w.mp_test_goals = w.mp_test_goals or {}
    w.mp_test_goals[tonumber(cmd.target) or 1] = cmd.outcome
    return true
  end
  -- (A class method, so nothing of the test ends up in saved games.)
  if not EndConditions.mp_probe_check then
    EndConditions.mp_probe_check = EndConditions.checkEndGame
    EndConditions.checkEndGame = function(self, hospital)
      local w = hospital.world
      local outcome = w.mp_test_goals and w.mp_test_goals[w:getHospitalIndex(hospital)]
      if outcome == "win" then return "win" end
      if outcome == "lose" then return "balance", -20000 end
      -- "met": every goal met; the real rule decides (a loan stops the win).
      if outcome == "met" then return hospital.loan == 0 and "win" or "nothing" end
      return EndConditions.mp_probe_check(self, hospital)
    end
    EndConditions.mp_probe_met = EndConditions.goalsMet
    EndConditions.goalsMet = function(self, hospital)
      local w = hospital.world
      local outcome = w.mp_test_goals and w.mp_test_goals[w:getHospitalIndex(hospital)]
      if outcome == "met" or outcome == "win" then return true end
      return EndConditions.mp_probe_met(self, hospital)
    end
  end
  -- Run the level's win check now (normally at the end of every month).
  MultiplayerSession.default_handlers.probe_wincheck = function(w)
    w:checkIfGameWon()
    return true
  end
  -- Run the year-end checks now (the team loses at a second failing year end).
  MultiplayerSession.default_handlers.probe_yearend = function(w)
    w:_annualReports() -- (as at a real year end: the reports first)
    w:onEndYear()
    return true
  end
  -- A room type becomes available to build, as finished research makes it.
  MultiplayerSession.default_handlers.probe_discover = function(w, cmd)
    local hospital = w.hospitals[cmd.hospital or 1]
    local room_type = TheApp.rooms[cmd.room]
    local discovery = room_type and hospital.room_discoveries[room_type.id]
    if not discovery or not hospital.research.research_progress[room_type] then
      return false, "not on this level"
    end
    discovery.is_discovered = true
    return true
  end
  -- The first member of staff of `class` gets a tick that fails (as a bug in
  -- the game would make it), in every game, the referee's too; the value
  -- survives a save.
  MultiplayerSession.default_handlers.probe_break = function(w, cmd)
    for _, st in ipairs(w.hospitals[cmd.hospital or 1].staff) do
      if st.humanoid_class == cmd.class then
        st.num_animation_ticks = "broken by the probe"
        return true
      end
    end
    return false, "no such staff"
  end
  -- The next patient entering the first room of type <room> makes the
  -- room's code fail once there (as a machine out of reach would).
  MultiplayerSession.default_handlers.probe_breakroom = function(w, cmd)
    local ids = {}
    for id, r in pairs(w.rooms) do
      if r.room_info.id == cmd.room and r.is_active then ids[#ids + 1] = id end
    end
    table.sort(ids) -- (pairs order differs between games)
    local room = ids[1] and w.rooms[ids[1]]
    if not room then return false, "no such room" end
    room.commandEnteringPatient = function(self)
      self.commandEnteringPatient = nil -- the room's own code again next time
      error("broken by the probe")
    end
    return true
  end
  -- A VIP asks to visit.
  MultiplayerSession.default_handlers.probe_vip = function(w, cmd)
    w.hospitals[cmd.target or 1]:createVip()
    return true
  end
  -- An emergency for hospital `target`.
  -- An emergency of the first disease the hospital knows (on most levels a
  -- random one may not be discovered yet, and the game skips it then).
  MultiplayerSession.default_handlers.probe_emergency = function(w, cmd)
    local h = w.hospitals[cmd.target or 1]
    local emergency
    for _, d in ipairs(w.available_diseases) do
      if not emergency and h.disease_casebook[d.id] and h.disease_casebook[d.id].discovered then
        local disease = TheApp.diseases[d.id]
        emergency = {disease = disease, victims = math.min(3, disease.emergency_number), bonus = 1000,
            percentage = 0.75, killed_emergency_patients = 0, cured_emergency_patients = 0}
      end
    end
    local err = h:createEmergency(emergency)
    return err == nil, err
  end
  -- The first room of type `room` in this hospital is destroyed, as by an
  -- exploding machine (to test clearing it away).
  MultiplayerSession.default_handlers.probe_crash = function(w, cmd)
    local h = w.hospitals[cmd.hospital or 1]
    for _, room in pairs(w.rooms) do
      if room.hospital == h and room.room_info.id == cmd.room and not room.crashed then
        room:crashRoom()
        return true
      end
    end
    return false, "no such room"
  end
  -- An epidemic in this hospital: a contagious patient, and every infected
  -- patient diagnosed so that it is revealed at once (the epidemic fax).
  MultiplayerSession.default_handlers.probe_epidemic = function(w, cmd)
    local h = w.hospitals[cmd.hospital or 1]
    local ok, why = h:spawnContagiousPatient()
    if ok == false then return false, why end
    for _, ep in ipairs(h.future_epidemics_pool or {}) do
      for _, p in ipairs(ep.infected_patients) do
        if not p.diagnosed then p:setDiagnosed() end
      end
    end
    return true
  end
  -- The "no treatment yet" fax for this hospital's first patient in a
  -- corridor (to answer it with "refer to another hospital").
  MultiplayerSession.default_handlers.probe_notreat = function(w, cmd)
    local h = w.hospitals[cmd.hospital or 1]
    for _, p in ipairs(h.patients) do
      if not p:getRoom() and not p.going_home and not p.mp_offer and not p.message_callback then
        h:makeNoTreatmentRoomFax(p)
        return true
      end
    end
    return false, "no patient"
  end
  -- `n` patients arrive at once next to the reception desk (to make a queue
  -- now; from the map edge they would walk for hundreds of hours).
  -- `n` patients needing an operation (kidney beans or spare ribs), already
  -- diagnosed and past the ward, arrive next to the desk and head for the
  -- operating theatre (a test of the theatre's two surgeons).
  MultiplayerSession.default_handlers.probe_surgery = function(w, cmd)
    local hospital = w.hospitals[cmd.hospital or 1]
    local desk = hospital:getReceptionDesks()[1]
    if not desk then return false, "no reception desk" end
    local disease
    for _, d in ipairs(w.available_diseases) do
      if not disease and (d.id == "kidney_beans" or d.id == "spare_ribs") then disease = d end
    end
    if not disease then return false, "no disease needing an operation on this level" end
    local saved = builder.hospital
    builder.hospital = hospital
    local x, y = builder.find_free_rect(w, desk.tile_x, desk.tile_y + 3, 1, 1, 10)
    builder.hospital = saved
    if not x then return false, "no room next to the desk" end
    for _ = 1, math.min(tonumber(cmd.n) or 1, 10) do
      local patient = w:spawnPatient(hospital)
      if patient then
        patient:setDisease(disease)
        patient:setDiagnosed()
        patient.has_passed_reception = true
        patient.cure_rooms_visited = 1 -- (the ward done)
        patient:setNextAction(SpawnAction("spawn", {x = x, y = y, direction = "north"}))
        patient:queueAction(SeekRoomAction("operating_theatre"))
      end
    end
    return true
  end
  -- A fax with choices about the first patient of a hospital who has none,
  -- created at the same step on every peer: {hospital}.
  MultiplayerSession.default_handlers.probe_patientfax = function(w, cmd)
    local hospital = w.hospitals[tonumber(cmd.target) or 1]
    for _, e in ipairs(w.entities) do
      if class.is(e, Patient) and e.hospital == hospital and not e.message_callback and not e.going_home then
        w.ui.bottom_panel:queueMessage("information", {
          {text = "Test fax about a patient"},
          choices = {{text = "Wait", choice = "wait"}, {text = "Send home", choice = "send_home"}},
        }, e)
        w.mp_probe_fax_patient = e
        return true
      end
    end
    return false, "no patient without a fax"
  end

  MultiplayerSession.default_handlers.probe_patients = function(w, cmd)
    local hospital = w.hospitals[cmd.hospital or 1]
    local desk = hospital:getReceptionDesks()[1]
    if not desk then return false, "no reception desk" end
    -- The search must be about the command's hospital on every peer (in
    -- co-op builder.hospital is each peer's own).
    local saved = builder.hospital
    builder.hospital = hospital
    local x, y = builder.find_free_rect(w, desk.tile_x, desk.tile_y + 3, 1, 1, 10)
    builder.hospital = saved
    if not x then return false, "no room next to the desk" end
    for _ = 1, math.min(tonumber(cmd.n) or 1, 20) do
      local patient = w:spawnPatient(hospital)
      if patient then patient:setNextAction(SpawnAction("spawn", {x = x, y = y, direction = "north"})) end
    end
    return true
  end
  -- A member of staff of `class` asks for a pay rise (like Staff:requestRaise,
  -- without the dice).
  -- This hospital discovers the first equipment (by id) it has not found
  -- yet, and its first drug gets 10% more effective: research to share.
  MultiplayerSession.default_handlers.probe_learn = function(w, cmd)
    local h = w.hospitals[cmd.hospital or 1]
    local object
    for _, o in ipairs(TheApp.objects) do
      local progress = o.thob and h.research.research_progress[o]
      if not object and progress and not progress.discovered and o.research_category then object = o end
    end
    if not object then return false, "nothing left to discover" end
    h.research:discoverObject(object)
    local ids = {}
    for id, entry in pairs(h.disease_casebook) do
      if entry.drug and entry.cure_effectiveness < 100 then ids[#ids + 1] = id end
    end
    table.sort(ids)
    if ids[1] then
      local entry = h.disease_casebook[ids[1]]
      entry.cure_effectiveness = math.min(100, entry.cure_effectiveness + 10)
    end
    return true
  end
  -- This hospital's staff of `class` become tired (fatigue `fatigue`);
  -- stuck = 1: also marked as going to the staff room without heading there
  -- (the state Staff:checkIfNeedRest repairs).
  MultiplayerSession.default_handlers.probe_tire = function(w, cmd)
    local h = w.hospitals[cmd.hospital or 1]
    local n = 0
    for _, s in ipairs(h.staff) do
      if s.humanoid_class == cmd.class and not s.fired then
        s.attributes.fatigue = tonumber(cmd.fatigue) or 0.95
        if tonumber(cmd.stuck) == 1 then s.going_to_staffroom = true end
        n = n + 1
      end
    end
    if n == 0 then return false, "nobody to tire" end
    return true
  end
  MultiplayerSession.default_handlers.probe_raise = function(w, cmd)
    local h = w.hospitals[cmd.hospital or 1]
    for _, s in ipairs(h.staff) do
      if s.humanoid_class == cmd.class and not s.fired and not s.quitting_in then
        h:makeRaiseRequest(math.floor(s.profile.wage * 0.1) + 1, s)
        s.quitting_in = 25 * 30
        s:setMood("pay_rise", "activate")
        return true
      end
    end
    return false, "nobody to ask"
  end
end

function builder.start_game(world, session, scenario, log)
  builder.register_handlers()

  -- Same setup on every peer before the first step, so it stays in sync.
  -- It changes the shared world directly, like a command handler does.
  session.applying = true
  local desk_x, desk_y
  if world.mp_coop then
    -- Each player's hospital gets the same start, in hospital order.
    for i = 1, world.mp_coop.players do
      builder.hospital = world.hospitals[i]
      local x, y = builder.setup_scenario(world, scenario, true)
      if world.hospitals[i] == world.ui.hospital then desk_x, desk_y = x, y end
    end
    builder.hospital = world.ui.hospital -- the UI actions below are this player's
    log(string.format("co-op: %d hospitals, playing %s (hospital %d)", world.mp_coop.players,
        world.ui.hospital.name, world:getHospitalIndex(world.ui.hospital)))
  else
    desk_x, desk_y = builder.setup_scenario(world, scenario)
  end
  session.applying = false
  return desk_x, desk_y
end

return builder
