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

--[[ Pregnancy: whether a level has it, and what a birth costs.

The disease (diseases/pregnant.lua) is switched on by the level's own
visuals[12], as every other one. Theme Hospital's campaign and multiplayer
levels all have it off; "Pregnancy" in the Custom Settings switches it on for
new single-player games. The Nursery is offered only where it is on. ]]
local TH = require("TH")

local Maternity = {}

Maternity.VISUALS_ID = 12
Maternity.EXPERTISE_ID = 14
Maternity.PRICE = 1000
Maternity.ROOM_ID = "nursery"
Maternity.BED_ID = "nursery_bed"
-- Births with complications, in percent: at first, less for every time research
-- improved the bed, and at least.
Maternity.RISK, Maternity.RISK_STEP, Maternity.RISK_MIN = 25, 5, 5
Maternity.MIDWIVES = 2 -- a birth needs them, so that many can always be hired
-- One nurse for hire in so many is a midwife, and what she earns more (base_config.lua).
Maternity.MIDWIFE_RATE, Maternity.MIDWIFE_SALARY = 4, 20

-- A hospital with a Nursery gets more mothers than others: one new patient in
-- so many, but not while this many are there for each Nursery.
Maternity.MOTHER_RATE, Maternity.MOTHERS_AT_ONCE = 5, 3

--! Whether pregnant patients come on the level.
--!param level_config (table) Map.level_config
function Maternity.isOn(level_config)
  local entry = level_config.visuals and level_config.visuals[Maternity.VISUALS_ID]
  return entry ~= nil and entry.Value ~= 0
end

--! How many births in a hundred have complications now.
function Maternity.complicationRisk(hospital)
  local progress = hospital.research.research_progress[TheApp.objects[Maternity.BED_ID]]
  local improved = progress and progress.strength_imp or 0
  return math.max(Maternity.RISK_MIN, Maternity.RISK - Maternity.RISK_STEP * improved)
end

--! A level without a price for a birth (none has one) gets the normal price:
--! births used to be free.
function Maternity.fixPrice(level_config)
  local entry = level_config.expertise and level_config.expertise[Maternity.EXPERTISE_ID]
  if entry and (entry.StartPrice or 0) == 0 then entry.StartPrice = Maternity.PRICE end
end

--! A new level's settings, as the player's option wants them.
--!param switch_on (boolean) The option: bring pregnancy to a level without it.
--! (Off leaves a level that has it by itself as it is.)
function Maternity.setUpLevel(level_config, switch_on)
  Maternity.fixPrice(level_config)
  if switch_on and level_config.visuals and not Maternity.isOn(level_config) then
    level_config.visuals[Maternity.VISUALS_ID] = {Value = 1}
  end
  if Maternity.isOn(level_config) then Maternity.setUpStaff(level_config) end
end

--! The midwives' settings, where a level has none: a save from before them,
--! or a multiplayer level with hiring lists of its own (mp_levels.lua).
function Maternity.setUpStaff(level_config)
  local add, first = level_config.gbv and level_config.gbv.SalaryAdd, level_config.staff_levels and level_config.staff_levels[0]
  if add then add[9] = add[9] or Maternity.MIDWIFE_SALARY end
  if first then first.MidwRate = first.MidwRate or Maternity.MIDWIFE_RATE end
end

--! Whether `disease` may be the one of an emergency. Multiplayer: not
--! pregnancy. An emergency brings up to ten patients at once, and a Nursery
--! has one birth at a time.
function Maternity.mayBeEmergency(world, disease)
  return not (world.mp_coop and disease.id == "pregnant")
end

--! How many midwives the month's hiring list has at least: enough for a birth
--! in every hospital that hires from it (multiplayer: the room's option of one
--! list for all; otherwise each hospital has a copy of its own).
function Maternity.midwivesToHire(world)
  local coop = world.mp_coop
  return Maternity.MIDWIVES * (coop and coop.staff_shared and coop.players or 1)
end

--! Settings a save from before the Nursery lacks.
--!param base_config (table) base_config.lua's table
function Maternity.updateOldLevel(level_config, base_config)
  Maternity.fixPrice(level_config)
  local room_id, bed_id = 31, 65 -- (rooms/nursery.lua, objects/nursery_bed.lua)
  level_config.rooms[room_id] = level_config.rooms[room_id] or base_config.rooms[room_id]
  level_config.objects[bed_id] = level_config.objects[bed_id] or base_config.objects[bed_id]
end

--! A save from before the Nursery where pregnant patients come: the room can
--! be built now, in every hospital. (Not where pregnancy is on but was left
--! out because the level has no operating theatre: nobody would come.)
function Maternity.updateOldWorld(world)
  if not world.available_diseases.pregnant or world.available_rooms[Maternity.ROOM_ID] then return end
  for _, avail_room in ipairs(world:getAvailableRooms()) do
    local room = avail_room.room
    if room.id == Maternity.ROOM_ID then
      world.available_rooms[#world.available_rooms + 1] = room
      world.available_rooms[room.id] = room
      for _, hospital in ipairs(world.hospitals) do
        hospital.room_discoveries[room.id] = {room = room, is_discovered = avail_room.is_discovered}
        hospital.research.research_progress[room] = {
          build_cost = hospital.free_build_mode and 0 or avail_room.build_cost,
        }
        local casebook = hospital.disease_casebook.pregnant
        if casebook then casebook.surgeon = nil end -- (no operation any more)
      end
    end
  end
  -- Mothers who wait for a ward or an operating theatre wait for the Nursery
  -- now. (Those on their way to one, or in it, are still treated there.)
  for _, entity in ipairs(world.entities) do
    if class.is(entity, Patient) and entity.disease and entity.disease.id == "pregnant" then
      for _, action in ipairs(entity.action_queue) do
        if action.name == "seek_room" and action.treatment_room then
          action.room_type = Maternity.ROOM_ID
          action.room_type_needed = nil
        end
      end
    end
  end
end

--! A save from before research could improve the bed.
function Maternity.updateOldResearch(world)
  if not world.available_rooms[Maternity.ROOM_ID] then return end
  local bed = TheApp.objects[Maternity.BED_ID]
  local config = world.map.level_config.objects[bed.thob]
  for _, hospital in ipairs(world.hospitals) do
    local progress = hospital.research.research_progress
    progress[bed] = progress[bed] or {
      points = 0,
      start_strength = config.StartStrength,
      cost = world.free_build_mode and 0 or config.StartCost,
      discovered = true,
      strength_imp = 0,
      cost_imp = 0,
    }
  end
end

local function countMothers(hospital)
  local count = 0
  for _, patient in ipairs(hospital.patients) do
    if patient.disease and patient.disease.id == "pregnant" and not patient.going_home then count = count + 1 end
  end
  return count
end

--! Whether the next patient is a mother because the hospital has a Nursery.
--! Otherwise pregnancy is as likely as every other disease, and with more than
--! thirty of them a Nursery would stand empty. The first new patient after it
--! is built is a mother. (She does not wait for the hospital's first visitors,
--! as visual diseases do, but for the month the level itself may set.)
--!return (boolean)
function Maternity.motherComesNext(world, hospital)
  if not world.available_diseases.pregnant then return false end
  local from_month = world.map.level_config.visuals_available[Maternity.VISUALS_ID]
  if from_month and from_month.Value >= world:date():monthOfGame() then return false end
  -- (Multiplayer TRIAGE: the front hospital gets every new patient and sends
  -- the mothers on to those with a Nursery.)
  local triage = world.mp_triage and corsixth.require("mp_triage").settings(world)
  local free, mothers = 0, 0
  for _, room in pairs(world.rooms) do
    if room.room_info.id == Maternity.ROOM_ID and (triage or room.hospital == hospital) and room.is_active then
      free = free + Maternity.MOTHERS_AT_ONCE
    end
  end
  if free == 0 then return false end
  for i, one in ipairs(triage and world.hospitals or {hospital}) do
    if not triage or i <= triage.players then mothers = mothers + countMothers(one) end
  end
  free = free - mothers
  return free > 0 and (not hospital.had_mother or math.random(1, Maternity.MOTHER_RATE) == 1)
end

--! Enough of the nurses to be hired are midwives.
--!param nurses (table) Their profiles.
function Maternity.ensureMidwives(world, nurses)
  if not Maternity.isOn(world.map.level_config) then return end
  local missing = Maternity.midwivesToHire(world)
  for _, profile in ipairs(nurses) do
    if profile.is_midwife == 1.0 then missing = missing - 1 end
  end
  for i = #nurses, 1, -1 do
    if missing <= 0 then return end
    if nurses[i].is_midwife ~= 1.0 then
      nurses[i]:setMidwife()
      missing = missing - 1
    end
  end
end

--! A save from before the midwives: the nurses who work in a Nursery are
--! some, and others can be hired.
function Maternity.updateOldStaff(world)
  local level_config = world.map.level_config
  Maternity.setUpStaff(level_config)
  if not world.available_rooms[Maternity.ROOM_ID] then return end
  Maternity.ensureMidwives(world, world.available_staff.Nurse)
  for _, hospital in ipairs(world.hospitals) do
    for _, staff in ipairs(hospital.staff) do
      local room = staff.in_room or staff.last_room
      if class.is(staff, Nurse) and room and room.room_info.id == Maternity.ROOM_ID then
        local wage = staff.profile.wage
        staff.profile:setMidwife()
        staff.profile.wage = wage -- (as agreed)
        staff:updateDynamicInfo()
      end
    end
  end
  for _, room in pairs(world.rooms) do
    if room.room_info.id == Maternity.ROOM_ID then
      local nurses = room.maximum_staff and room.maximum_staff.Nurse
      if nurses then room.maximum_staff = {Midwife = nurses} end
      -- (Calls for plain nurses, who could not stay.)
      for i = 1, Maternity.MIDWIVES do world.dispatcher:dropFromQueue(room, "Nurse" .. i) end
    end
  end
end

-- A midwife is drawn as a nurse with the teal of the uniform turned rose:
-- palette entry -> palette entry. No door, desk or sofa has these shades.
local UNIFORM = {[82] = 1, [83] = 1, [84] = 2, [85] = 3, [86] = 5, [87] = 7, [88] = 57}
-- The pharmacy cabinet has them too, and is drawn together with the nurse:
-- there a midwife is seen in teal.
local AT_CABINET = {}
for _, animation in ipairs({1590, 1594, 1598, 1630, 1638, 1662, 1666, 1686, 1694, 1700, 1704,
    3104, 3108, 3112, 3120, 3124}) do AT_CABINET[animation] = true end
local uniform_of = setmetatable({}, {__mode = "k"}) -- animations -> the world they were set up for

--! Get the rose uniform ready to be drawn. (Once for each game: one in
--! multiplayer uses the same place for its patients' shirts.)
--!return (boolean) Whether this engine can.
function Maternity.setUpUniform(world)
  local anims = world.anims
  if not anims.setLayerAltPalette then return false end
  if uniform_of[anims] ~= world then
    local map = {}
    for i = 0, 255 do map[i + 1] = string.char(UNIFORM[i] or i) end
    map = table.concat(map)
    anims:setLayerAltPalette(0, 0, map, 0, 2)
    anims:setLayerAltPalette(5, 2, map, 0, 2) -- (her back at a desk, drawn with the arms)
    MultiplayerSession.forgetShirtColours(anims)
    uniform_of[anims] = world
  end
  return true
end

--! How a midwife is drawn.
--!param animation (integer) What the midwife does, or nil
--!return (integer) The flag to add
function Maternity.uniformFlag(world, animation)
  if AT_CABINET[animation or 0] or not Maternity.setUpUniform(world) then return 0 end
  return DrawFlags.AltPalette2
end

--! The sign of a midwife in a window: a baby's bottle.
--!param card (boolean) On a card, as in the list of staff
function Maternity.drawMidwife(canvas, x, y, scale, card)
  TheApp.gfx:loadSpriteTable("Bitmap", "nursery", true):draw(canvas, card and 11 or 10, x, y, {scaleFactor = scale})
end

--! Whether a mother, and so her baby, is dark-skinned.
function Maternity.isDark(patient)
  return patient.layers[0] == 8
end

-- What is seen of a mother's bump lies over her animation as a picture of its
-- own, and so does the baby she takes home in a sling. That is only for show:
-- nothing in the game depends on it.

local carrying = setmetatable({}, {__mode = "k"}) -- the mothers being drawn with one
-- What she carries (the script with its steps) -> animation -> its frame ->
-- where it is in it
local steps_of = {maternity_bump = {}, maternity_sling = {}}

--! The palette of the bump's pictures: her jacket's own shades, so that the
--! bump is a part of it (maternity_bump.lua tells its entries).
--!param data (string) The game's palette, MPalette.dat
--!param clothes (integer) What she wears (layer 1)
--!param colour (integer) The colour it is redrawn in in multiplayer, or nil
--!return (string) The palette, as in MPalette.dat
function Maternity.bumpPalette(data, clothes, colour)
  local bump = corsixth.require("maternity_bump")
  local map = colour and MultiplayerSession.shirtMaps(data)[colour]
  local entries = {string.char(0, 0, 0)}
  local shades = {}
  for i, shade in ipairs(bump.jackets[clothes] or bump.jackets[0]) do
    if map then shade = map:byte(shade + 1) end
    shades[i] = {data:byte(shade * 3 + 1, shade * 3 + 3)}
    entries[#entries + 1] = string.char(unpack(shades[i]))
  end
  for _, glass in ipairs(bump.glass) do
    local pane, share = {data:byte(glass[1] * 3 + 1, glass[1] * 3 + 3)}, glass[2] / 100
    for _, shade in ipairs(shades) do
      local mixed = {}
      for i = 1, 3 do mixed[i] = math.floor(pane[i] * share + shade[i] * (1 - share)) end
      entries[#entries + 1] = string.char(unpack(mixed))
    end
  end
  for _, entry in ipairs(bump.fixed) do
    entries[#entries + 1] = data:sub(entry * 3 + 1, entry * 3 + 3)
  end
  return table.concat(entries) .. string.rep("\0", 768 - #entries * 3)
end

local function findSteps(anims, load, animation)
  local steps, frame = {}, anims:getFirstFrame(animation)
  for _, run in ipairs(corsixth.require(load).steps[animation] or {}) do
    for _ = 1, run[1] do
      if steps[frame] ~= nil then return steps end
      steps[frame] = run[2] > 0 and run
      frame = anims:getNextFrame(frame)
    end
  end
  return steps
end

--! What she carries: the baby still to come, or the one she takes home from
--! its cot. (At a false alarm it was only wind.)
--!return (string) The script with its steps, or nil
local function getLoad(patient)
  if not patient.disease or patient.disease.id ~= "pregnant" then return nil end
  if patient.treatment_effective == nil then return not patient.cured and "maternity_bump" or nil end
  return patient.treatment_effective and not patient.user_of and "maternity_sling" or nil
end

--! Who she is drawn with: in some machines she is part of the doctor's
--! animation and not seen herself.
local function getShower(patient)
  if patient.th:isVisible() then return patient end
  local room = patient:getRoom()
  for humanoid in pairs(room and room.humanoids or {}) do
    local action = humanoid.action_queue[1]
    if action and action.use_with == patient then return humanoid end
  end
end

--! The tile her bump is drawn with. That is her own, but a bed across several
--! tiles is drawn a strip for each: the front one is drawn last.
local function getBumpTile(shower)
  local x, y = shower.tile_x, shower.tile_y
  local bed = shower.user_of
  if bed and bed.split_anims and bed.tile_x then
    for _, point in ipairs(bed.split_anim_positions) do
      local tile_x, tile_y = bed.tile_x + point[1], bed.tile_y + point[2]
      if tile_x + tile_y > x + y then x, y = tile_x, tile_y end
    end
  end
  return x, y
end

local function updateBump(patient)
  local load = patient.tile_x and getLoad(patient)
  local shower = load and getShower(patient)
  local step
  if shower and shower.tile_x and shower.animation_idx then
    local steps = steps_of[load][shower.animation_idx]
    if not steps then
      steps = findSteps(patient.world.anims, load, shower.animation_idx)
      steps_of[load][shower.animation_idx] = steps
    end
    step = steps[shower.th:getFrame()]
  end
  local bump = patient.bump
  if not step then
    if bump then bump.list:setTile(nil) end
    patient.bump = nil
    return
  end

  local picture = step[2]
  local sling = load == "maternity_sling"
  if sling and Maternity.isDark(patient) then
    picture = picture + corsixth.require("maternity_sling").pictures
  end
  local clothes = patient.layers[1] or 0
  local colour = MultiplayerSession.redrawnShirt(patient)
  local mirrored = flag_isset(shower.animation_flags, DrawFlags.FlipHorizontal)
  local early = flag_isset(shower.animation_flags, DrawFlags.EarlyList)
  local tile_x, tile_y = getBumpTile(shower)
  if not bump or bump.load ~= load or bump.picture ~= picture or bump.x ~= step[3] or bump.y ~= step[4] or
      bump.mirrored ~= mirrored or bump.early ~= early or
      bump.clothes ~= clothes or bump.colour ~= colour then
    if bump then bump.list:setTile(nil) end
    local gfx = TheApp.gfx
    local sheet = sling and gfx:loadSpriteTable("Bitmap", "mother_sling", true) or gfx:loadBump(clothes, colour)
    bump = {list = TH.spriteList(), load = load, picture = picture, x = step[3], y = step[4],
        mirrored = mirrored, early = early, clothes = clothes, colour = colour}
    bump.list:setSheet(sheet)
    bump.list:append(picture, mirrored and -step[3] - sheet:size(picture) or step[3], step[4])
    bump.list:setFlag((mirrored and DrawFlags.FlipHorizontal or 0) + (early and DrawFlags.EarlyList or 0))
    patient.bump = bump
  end
  if bump.tile_x ~= tile_x or bump.tile_y ~= tile_y then
    bump.tile_x, bump.tile_y = tile_x, tile_y
    bump.list:setTile(patient.world.map.th, tile_x, tile_y, DrawingLayers.ReceptionistFacingAway)
  end
  local x, y = shower.th:getPosition()
  local dx, dy = Map:WorldToScreen(shower.tile_x - tile_x + 1, shower.tile_y - tile_y + 1)
  bump.list:setPosition(x + dx, y + dy)
end

--! A patient lives on: if it is a mother, draw her with what she carries from now on.
function Maternity.onPatientTick(patient)
  if patient.bump or getLoad(patient) then carrying[patient] = true end
end

--! Everybody has moved: the bumps and babies follow.
function Maternity.updateBumps(world)
  for patient in pairs(carrying) do
    if patient.world == world then updateBump(patient) end
    if patient.world ~= world or not patient.bump and not getLoad(patient) or not patient.tile_x then
      carrying[patient] = nil
    end
  end
end

return Maternity
