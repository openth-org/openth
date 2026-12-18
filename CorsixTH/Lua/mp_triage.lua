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

--! TRIAGE, three or four hospitals in co-op (Jan's choice of ideas,
--! 2026-12-18; the level is in mp_levels.lua, scenario "triage", on the map
--! Levels/triage4.map):
--!  * hospital 1, the front hospital, gets every new patient. It may build
--!    the GP's office, the diagnosis rooms (the ward and psychiatry too, for
--!    diagnosis) and the facilities, but it cures nobody itself;
--!  * the others, the back hospitals, may build the GP's office, the
--!    facilities and the treatment rooms dealt to them: every treatment room
--!    of the level goes to exactly one back hospital (the ward with the
--!    operating theatre), so that the patients are shared about evenly.
--! A patient the front hospital diagnoses goes on to the back hospital that
--! has the room for the cure by himself: no fax, no offer to accept (Jan:
--! referring every patient by hand would be all the game). A diagnosed
--! patient at a back hospital that does not cure his disease goes on the
--! same way, and an undiagnosed one who needs a diagnosis room goes back to
--! the front hospital. The goals for patients cured and the cure rate are
--! the team's (all hospitals together); reputation, money and value each
--! hospital's own. The front hospital gains reputation for every patient it
--! sent on who is cured.
--!
--! All of it hangs off the level's config (level_config.mp_triage, set by
--! the scenario) and the plan made when the world is created (world.mp_triage,
--! saved with the game); every other level is unchanged. The hooks: World
--! (creation, the new patients' hospital, the tick), Hospital (its rooms),
--! ResearchDepartment, SeekRoomAction, EndConditions, MultiplayerSession
--! (arrivals, referral reputation), MultiplayerLobby and the bots.
local M = {}

--! The front hospital's index.
M.FRONT = 1
--! Reputation for the front hospital for each patient it sent on who is
--! cured (a cure's own is 1, see Hospital:updateCuredCounts).
M.SENT_ON_REPUTATION = 1
--! The share of the level's new patients (for this many hospitals) that
--! come: all of them go through the front hospital's GP's offices, several
--! times each (a year with four bots at 1.0: 233 patients inside the front
--! hospital, 89 waiting for its 10 GP's offices, while each back hospital
--! saw fewer patients than on any other level).
M.PATIENTS = 0.6
--! The share of a cure's price the curing hospital pays the front hospital
--! for a patient it diagnosed and sent on (a year with four bots without:
--! the front hospital $4,000 in the bank, the back ones $32,000 to $67,000).
M.FRONT_SHARE = 0.3
--! Ticks before a patient who could not set off yet tries again.
M.RETRY_TICKS = 100

--! A translated text as a plain string (they are proxies: tostring adds a
--! prefix, see build_room.lua).
local function plain(text)
  return (tostring(text):gsub("^<LocalisedString> Current value:", ""))
end

--! Rooms every hospital may build.
local EVERYWHERE = {gp = true}

--! The treatment rooms of the world's level, dealt to the back hospitals
--! (2 .. `players`): groups of rooms (the ward goes with the operating
--! theatre, the room a surgery patient goes on to), the most used first (by
--! the level's diseases that end in them; equal ones by name), dealt to and
--! fro (2, 3, 4, 4, 3, 2, ...) so that each gets about as many patients.
--!param rooms (table) the level's rooms (world.available_rooms: a list)
--!param diseases (table) the level's diseases (world.available_diseases)
--!return {[room id] = hospital index}
function M.deal(rooms, diseases, players)
  local available = {}
  for _, room in ipairs(rooms) do available[room.id] = room end
  local groups, group_of = {}, {}
  local function group(key)
    local g = group_of[key]
    if not g then
      g = {key = key, rooms = {}, weight = 0}
      group_of[key] = g
      groups[#groups + 1] = g
    end
    return g
  end
  for _, room in ipairs(rooms) do
    local c = room.categories or {}
    if c.treatment or c.clinics then
      local key = room.id
      if room.id == "ward" and available.operating_theatre then key = "operating_theatre" end
      local g = group(key)
      g.rooms[#g.rooms + 1] = room.id
    end
  end
  for _, disease in ipairs(diseases) do
    local last = disease.treatment_rooms and disease.treatment_rooms[#disease.treatment_rooms]
    if last and group_of[last] then group_of[last].weight = group_of[last].weight + 1 end
  end
  table.sort(groups, function(a, b)
    if a.weight ~= b.weight then return a.weight > b.weight end
    return a.key < b.key
  end)
  local backs = math.max(1, players - 1)
  local owners = {}
  for n, g in ipairs(groups) do
    local round, pos = math.floor((n - 1) / backs), (n - 1) % backs
    local index = M.FRONT + 1 + (round % 2 == 0 and pos or backs - 1 - pos)
    table.sort(g.rooms)
    for _, id in ipairs(g.rooms) do owners[id] = index end
  end
  return owners
end

--! The plan of a new TRIAGE game (World:World, before the hospitals are
--! made), or nil on any other level.
function M.plan(world, players)
  local config = world.map and world.map.level_config
  if not (config and config.mp_triage) then return nil end
  return {front = M.FRONT, players = players,
      owners = M.deal(world.available_rooms or {}, world.available_diseases or {}, players)}
end

--! The game's plan (world.mp_triage), or nil: no TRIAGE game.
function M.settings(world)
  return world and world.mp_coop and world.mp_triage or nil
end

local function indexOf(world, hospital)
  if type(hospital) ~= "table" then return hospital end
  return hospital.player_index or world:getHospitalIndex(hospital)
end

--! May hospital `index` build rooms of kind `room_id`? (Always outside
--! TRIAGE.)
function M.mayBuild(world, hospital, room_id)
  local plan = M.settings(world)
  if not plan then return true end
  local index = indexOf(world, hospital)
  local room = TheApp and TheApp.rooms and TheApp.rooms[room_id]
  local c = room and room.categories or {}
  if EVERYWHERE[room_id] or c.facilities then return true end
  if index == plan.front then return c.diagnosis ~= nil end
  return plan.owners[room_id] == index
end

--! The rooms `hospital` may not build are hidden from it (never discovered:
--! not in the build window, not for research). Called by Hospital() once its
--! room_discoveries are made.
function M.limitRooms(hospital)
  local world = hospital.world
  if not M.settings(world) then return end
  for id, disc in pairs(hospital.room_discoveries) do
    if not M.mayBuild(world, hospital, id) then
      disc.is_discovered = false
      disc.mp_forbidden = true
    end
  end
end

--! May `hospital` research (discover) `object` itself? Only what one of the
--! rooms it may build needs.
function M.mayDiscover(hospital, object)
  local world = hospital and hospital.world
  if not M.settings(world) or type(object) ~= "table" or not object.id then return true end
  local used = false
  for id, disc in pairs(hospital.room_discoveries or {}) do
    local needs = disc.room and disc.room.objects_needed
    if needs and needs[object.id] then
      used = true
      if not disc.mp_forbidden then return true end
    end
  end
  return not used
end

--! Is room `room_id` one `hospital` may not build (so it cannot concentrate
--! its research on it either)?
function M.forbiddenRoom(hospital, room_id)
  local disc = hospital and M.settings(hospital.world) and hospital.room_discoveries[room_id]
  return disc ~= nil and disc.mp_forbidden == true
end

--! Why concentrating research on `object` is not possible (the adviser
--! says so): a room this hospital may not build needs it.
function M.notYours(hospital, object)
  if not M.settings(hospital.world) or M.mayDiscover(hospital, object) then return end
  hospital:giveAdvice({{text = plain(_S.multiplayer_window.triage_not_yours), longer = 2}})
end

--! The hospital (index) that cures in rooms of `room_id`, or nil.
function M.ownerOf(world, room_id)
  local plan = M.settings(world)
  return plan and plan.owners[room_id] or nil
end

--! Where should `patient`, about to look for a room of `room_type`, go
--! instead? The index of another hospital, or nil (here). A diagnosed patient
--! goes to the hospital that cures in that room, if that is not this one; an
--! undiagnosed one who needs a diagnosis room this hospital may not build to
--! the front hospital.
function M.destination(world, patient, room_type)
  local plan = M.settings(world)
  if not plan or not room_type or patient.mp_in_transit or patient.going_home then return nil end
  local here = indexOf(world, patient.hospital)
  local there
  if patient.diagnosed then
    there = plan.owners[room_type]
  elseif room_type ~= "gp" and here ~= plan.front and not M.mayBuild(world, here, room_type) then
    there = plan.front
  end
  if not there or there == here or there > (world.mp_coop.players or 0) then return nil end
  local to = world.hospitals[there]
  if not to or not world:mpMayTrade(patient.hospital, to) then return nil end
  return there
end

--! SeekRoomAction's start (humanoid_actions/seek_room.lua): a patient who is
--! to go to another hospital (M.destination) stops looking here and waits
--! for the walk over (World:_tickTriage starts it).
--!return true when the patient goes elsewhere (the action is finished)
function M.seekRoom(action, patient)
  local world = patient.world
  if not M.settings(world) or not class.is(patient, Patient) then return false end
  if action.room_type == "research" or action.room_type == "toilets" then return false end
  local there = M.destination(world, patient, action.room_type)
  if not there then return false end
  world.mp_triage_sends = world.mp_triage_sends or {}
  local list = world.mp_triage_sends
  for _, entry in ipairs(list) do
    if entry.patient == patient then return false end
  end
  list[#list + 1] = {patient = patient, to = there, wait = 0}
  patient.hospital:removeMessage(patient)
  patient:setDynamicInfoText(_S.multiplayer_window.triage_going:format(world.hospitals[there].name))
  patient:queueAction(IdleAction(), 1)
  patient:finishAction()
  return true
end

--! Every tick: the patients waiting to go to another hospital set off
--! (MultiplayerSession.transferPatient), in the order they began to wait.
function M.tick(world)
  local list = world.mp_triage_sends
  if not list or #list == 0 then return end
  local keep = {}
  for _, entry in ipairs(list) do
    local patient = entry.patient
    local to = world.hospitals[entry.to]
    -- (Gone, or already on the way: nothing more to do.)
    local gone = patient.going_home or patient.dead or patient.going_to_die or not patient.hospital or
        not to or patient.mp_in_transit
    if gone then
      entry.wait = -1
    elseif entry.wait > 0 then
      entry.wait = entry.wait - 1
      keep[#keep + 1] = entry
    else
      local ok = MultiplayerSession.transferPatient(world, patient.hospital, to, patient)
      if ok then
        patient.mp_in_transit.triage = true
      else
        entry.wait = M.RETRY_TICKS
        keep[#keep + 1] = entry
      end
    end
  end
  world.mp_triage_sends = keep
end

--! A patient the front hospital (`by`) sent on was cured at `hospital`
--! (MultiplayerSession.referralCured): `hospital` pays `by` FRONT_SHARE of
--! the cure's price.
function M.shareFee(world, hospital, by, patient)
  local plan = M.settings(world)
  local disease = patient.disease
  if not plan or not disease or by ~= world.hospitals[plan.front] then return end
  local book = hospital.disease_casebook and hospital.disease_casebook[disease.id]
  if not book then return end
  local amount = math.floor(hospital:getTreatmentPrice(disease.id) * M.FRONT_SHARE)
  if amount <= 0 then return end
  local reason = _S.transactions.cure_colon .. " " .. disease.name
  hospital:spendMoney(amount, reason)
  by:receiveMoney(amount, reason)
end

--! A patient sent on by TRIAGE arrived at `to` (World:_tickCoopTransfers):
--! that hospital knows his disease from now on (its casebook, prices).
function M.arrived(to, patient)
  local disease = patient.diagnosed and patient.disease
  local book = disease and to.disease_casebook[disease.id]
  if book and not book.discovered then to.research:discoverDisease(disease) end
end

--! The team's goals (EndConditions:getAttribute): patients cured, and the
--! cure rate of all hospitals together. nil for any other attribute, or
--! outside TRIAGE.
function M.teamAttribute(world, attribute)
  if not M.settings(world) then return nil end
  if attribute ~= "num_cured" and attribute ~= "percentage_cured" then return nil end
  local cured, seen = 0, 0
  for index = 1, world.mp_coop.players do
    local h = world.hospitals[index]
    if h then
      cured = cured + (h.num_cured or 0)
      seen = seen + (h.num_cured or 0) + (h.num_deaths or 0) + (h.not_cured or 0)
    end
  end
  if attribute == "num_cured" then return cured end
  return seen > 0 and math.floor(cured / seen * 100 + 0.5) or 0
end

--! The room names of hospital `index`'s cures (its treatment rooms), "-"
--! when it has none.
function M.roomNames(world, index)
  local plan = M.settings(world)
  local ids = {}
  for id, owner in pairs(plan and plan.owners or {}) do
    if owner == index then ids[#ids + 1] = id end
  end
  table.sort(ids)
  local names = {}
  for _, id in ipairs(ids) do
    local room = world.available_rooms[id]
    names[#names + 1] = plain(room and room.name or id)
  end
  return #names > 0 and table.concat(names, ", ") or "-"
end

local function tell(hospital, text)
  hospital:giveAdvice({{text = plain(text), longer = 3}})
end

--! Every hospital's player hears their part on the first day.
function M.onEndDay(world)
  local plan = M.settings(world)
  if not plan then return end
  local state = world.mp_level_events
  if not state then
    state = {}
    world.mp_level_events = state
  end
  if state.triage_told then return end
  state.triage_told = true
  local S = _S.multiplayer_window
  for index = 1, world.mp_coop.players do
    local hospital = world.hospitals[index]
    if hospital then
      if index == plan.front then
        tell(hospital, S.triage_you_front)
      else
        tell(hospital, plain(S.triage_you_back):format(M.roomNames(world, index)))
      end
    end
  end
end

--! A room's players for TRIAGE: three or four hospitals (colours), all on
--! one side (co-op)? The error text for the lobby if not, else nil.
--!param players (table) the lobby's players: peer -> {colour, team}
function M.lobbyProblem(players)
  local colours, teams, count = {}, {}, 0
  for _, p in pairs(players or {}) do
    local c, t = tonumber(p.colour), tonumber(p.team) or 1
    if c and not colours[c] then
      colours[c] = true
      count = count + 1
      teams[t] = true
    end
  end
  local sides = 0
  for _ in pairs(teams) do sides = sides + 1 end
  if (count == 3 or count == 4) and sides == 1 then return nil end
  return _S.multiplayer_window.triage_need_players
end

return M
