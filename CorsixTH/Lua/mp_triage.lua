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

--! TRIAGE, three to five hospitals in co-op (Jan's choice of ideas,
--! 2026-12-18, its departments 2026-12-19; the level is in mp_levels.lua,
--! scenario "triage", on the map Levels/triage5.map):
--!  * hospital 1, the front hospital, gets every new patient. It may build
--!    the GP's office, the diagnosis rooms that need doctors (not the ward or
--!    psychiatry) and the facilities, and hires doctors without a specialty:
--!    it cures nobody itself;
--!  * the back hospitals stand on two sides: Mind (2 and 4: psychiatry) and
--!    Body (3 and 5: the operating theatre and the ward). The pharmacy, the
--!    most used room, is both sides' (its patients go to the back hospital
--!    that has one and fewer patients: it evens out the sides), every other
--!    treatment room goes to one side, so that both sides get about as many
--!    patients (M.deal). A hospital may build the GP's office,
--!    the facilities and its side's treatment rooms, and hires its side's
--!    specialists only (psychiatrists, surgeons); scientists everybody.
--!    With four or five players two hospitals share a side, twins: the same
--!    rooms, and a patient goes to the one with the room and fewer patients.
--! A patient the front hospital diagnoses goes on to a back hospital that has
--! the room for the cure by himself: no fax, no offer to accept (Jan:
--! referring every patient by hand would be all the game). A diagnosed
--! patient at a back hospital that does not cure his disease goes on the
--! same way, and an undiagnosed one who needs a diagnosis room goes back to
--! the front hospital. The goals for patients cured and the cure rate are
--! the team's (all hospitals together); reputation, money and value each
--! hospital's own (Jan, 2026-12-19: the front hospital cures nobody, so the
--! others give it some of theirs). Research too goes by the hospital's part:
--! the front hospital researches diagnosis equipment and improvements of its
--! own machines only, the back hospitals everything but diagnosis equipment
--! (M.mayResearch); the front hospital hires no nurses (M.mayHire: none of
--! its rooms needs one). The hospital that cures a patient the front hospital sent
--! on pays it a share of the price; no reputation for it and no note (Jan:
--! every patient is sent on, so it would be too easy, and the front player
--! would get them all the time and the others never).
--!
--! All of it hangs off the level's config (level_config.mp_triage, set by
--! the scenario) and the plan made when the world is created (world.mp_triage,
--! saved with the game); every other level is unchanged. The hooks: World
--! (creation, the new patients' hospital, the tick, the hiring list),
--! Hospital (its rooms), ResearchDepartment, SeekRoomAction, EndConditions,
--! MultiplayerSession (arrivals, referrals cured), MultiplayerLobby and the
--! bots.
local M = {}

--! The front hospital's index.
M.FRONT = 1
--! The most hospitals: the front one and two on each side.
M.MOST = 5
--! The share of the level's new patients (for this many hospitals, at most
--! M.PATIENTS_MOST) that come: all of them go through the front hospital's
--! GP's offices, several times each (a year with four bots at 1.0: 233
--! patients inside the front hospital, 89 waiting for its 10 GP's offices,
--! while each back hospital saw fewer patients than on any other level; with
--! five at 0.6: 195 inside, 134 waiting).
M.PATIENTS = 0.6
M.PATIENTS_MOST = 4
--! The share of a cure's price the curing hospital pays the front hospital
--! for a patient it diagnosed and sent on (a year with four bots without:
--! the front hospital $4,000 in the bank, the back ones $32,000 to $67,000).
M.FRONT_SHARE = 0.3
--! Ticks before a patient who could not set off yet tries again.
M.RETRY_TICKS = 100
--! ... and before one who was in a room (the toilet, mostly) does: he sets
--! off as soon as he is out. (Jan, eu2 2026-12-19: patients waiting to be
--! sent on went to the toilet, were in it whenever they were to set off,
--! and died waiting.)
M.ROOM_RETRY_TICKS = 4
--! The side's own treatment rooms, before the others are dealt.
-- (The Nursery: a complicated birth needs a surgeon, whom only Body hires.)
M.FIXED = {psych = "mind", operating_theatre = "body", nursery = "body", pharmacy = "both"}
--! The doctors' specialties a hospital keeps on its hiring list (StaffProfile
--! fields): the front hospital's, and each side's.
M.KEEP = {
  front = {is_researcher = true},
  mind = {is_psychiatrist = true, is_researcher = true},
  body = {is_surgeon = true, is_researcher = true},
}
-- (StaffProfile's ability_conf_id: the level's SalaryAdd of each specialty;
-- as in mp_specialists.lua.)
local SALARY_ID = {is_surgeon = 5, is_psychiatrist = 6, is_researcher = 8}
local SPECIALTY_ORDER = {"is_psychiatrist", "is_surgeon", "is_researcher"}

--! How many new patients come, of `number` for `players` hospitals: a share
--! (M.PATIENTS) of those for at most M.PATIENTS_MOST hospitals.
function M.spawns(number, players)
  players = math.max(1, players or 1)
  return math.ceil(number * M.PATIENTS * math.min(players, M.PATIENTS_MOST) / players)
end

--! The side of hospital `index`: "mind" (2, 4), "body" (3, 5), or nil (the
--! front hospital).
function M.sideOf(index)
  if type(index) ~= "number" or index <= M.FRONT then return nil end
  return (index - M.FRONT) % 2 == 1 and "mind" or "body"
end

--! A translated text as a plain string (they are proxies: tostring adds a
--! prefix, see build_room.lua).
local function plain(text)
  return (tostring(text):gsub("^<LocalisedString> Current value:", ""))
end

--! Rooms every hospital may build.
local EVERYWHERE = {gp = true}

--! The treatment rooms of the world's level, dealt to the two sides: groups
--! of rooms (the ward goes with the operating theatre, the room a surgery
--! patient goes on to), weighed by the level's diseases that end in them.
--! Psychiatry is Mind's, the theatre and the Nursery Body's, the pharmacy both sides'
--! ("both"); the others, the most used first (equal ones by name), each to
--! the side with fewer patients so far (Mind when equal).
--!param rooms (table) the level's rooms (world.available_rooms: a list)
--!param diseases (table) the level's diseases (world.available_diseases)
--!return {[room id] = "mind", "body" or "both"}
function M.deal(rooms, diseases)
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
  local owners, weight, rest = {}, {mind = 0, body = 0, both = 0}, {}
  local function give(g, side)
    weight[side] = weight[side] + g.weight
    for _, id in ipairs(g.rooms) do owners[id] = side end
  end
  for _, g in ipairs(groups) do
    if M.FIXED[g.key] then give(g, M.FIXED[g.key]) else rest[#rest + 1] = g end
  end
  table.sort(rest, function(a, b)
    if a.weight ~= b.weight then return a.weight > b.weight end
    return a.key < b.key
  end)
  for _, g in ipairs(rest) do give(g, weight.mind <= weight.body and "mind" or "body") end
  return owners
end

--! The plan of a new TRIAGE game (World:World, before the hospitals are
--! made), or nil on any other level.
function M.plan(world, players)
  local config = world.map and world.map.level_config
  if not (config and config.mp_triage) then return nil end
  return {front = M.FRONT, players = players,
      owners = M.deal(world.available_rooms or {}, world.available_diseases or {})}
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
  if index == plan.front then return c.diagnosis ~= nil and not c.treatment end
  local side, owner = M.sideOf(index), plan.owners[room_id]
  return side ~= nil and (owner == side or owner == "both")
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

--! Does `hospital` get new patients of its own? Only the front hospital (as
--! World:_coopPatientHospital sends them): a back hospital took the first
--! patient a hospital without visitors gets (PlayerHospital:onEndDay) and
--! sent him on, undiagnosed, to the front hospital (Jan, eu2 2026-12-19).
function M.getsNewPatients(hospital)
  local world = hospital and hospital.world
  local plan = M.settings(world)
  return not plan or indexOf(world, hospital) == plan.front
end

--! May `hospital` have an emergency (World:onEndDay's turns)? Not the front
--! hospital: it cures nobody, and its helicopter patients were sent on to
--! a back hospital at once (Jan, eu2 2026-12-19). The back hospitals take
--! turns.
function M.mayHaveEmergency(hospital)
  local world = hospital and hospital.world
  local plan = M.settings(world)
  return not plan or indexOf(world, hospital) ~= plan.front
end

--! Patients a hospital must have had before a VIP comes (M.mayHaveVip).
M.VIP_PATIENTS = 10

--! May a VIP visit `hospital` yet (World:onEndDay's turns)? Not before it has
--! had some patients: a back hospital's first ones arrive weeks after the
--! front hospital's, and a VIP found nobody cured there (Jan, eu2 2026-12-23:
--! 10 of 15 for a hospital with everything in order).
function M.mayHaveVip(hospital)
  local world = hospital and hospital.world
  return not M.settings(world) or (hospital.num_visitors or 0) >= M.VIP_PATIENTS
end

--! The patients a VIP counts as cured at `hospital` (Vip:setVIPRating, World:
--! spawnVIP): the front hospital, which cures nobody itself, is judged by
--! those it diagnosed and sent on.
function M.vipCures(hospital)
  local world = hospital and hospital.world
  local plan = M.settings(world)
  local cured = hospital.num_cured or 0
  if not plan or indexOf(world, hospital) ~= plan.front then return cured end
  return cured + (plan.passed_on or 0)
end

--! May `hospital` have an epidemic (Hospital:addToEpidemic)? Not the front
--! hospital: it hires no nurses, so it could neither vaccinate nor cover one
--! up (Jan, eu2 2026-12-19). A back hospital may: a patient it takes on
--! (Hospital:addPatient) can be contagious there.
function M.mayHaveEpidemic(hospital)
  local world = hospital and hospital.world
  local plan = M.settings(world)
  return not plan or indexOf(world, hospital) ~= plan.front
end

--! May `hospital` be given an item of another hospital's research
--! (MultiplayerSession's research items: kind "e" equipment, "m" a better
--! machine, "d" a better drug)? Only what it could research itself: no cure
--! equipment and no drugs for the front hospital, which cures nobody (Jan,
--! eu2 2026-12-19: the bots kept faxing it drugs it could not use).
function M.mayReceive(hospital, item)
  if not M.settings(hospital and hospital.world) or type(item) ~= "table" then return true end
  if item.kind == "d" then return M.mayResearch(hospital, "drugs") end
  if item.object then return M.mayDiscover(hospital, item.object) end
  return true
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

--! The research areas (ResearchDepartment's research_policy) of the front
--! hospital: what its diagnosis rooms need and the upkeep of its own
--! machines. It cures nobody, so cure equipment, drugs and concentrating on
--! a disease would be lost on it (Jan, 2026-12-19: another hospital can
--! share what it found with it).
M.FRONT_RESEARCH = {diagnosis = true, improvements = true}
--! The research areas in the order the research window shows them.
M.RESEARCH_AREAS = {"cure", "diagnosis", "drugs", "improvements", "specialisation"}

--! May `hospital` put research into `area` ("cure", "diagnosis", "drugs",
--! "improvements", "specialisation")? The front hospital its diagnosis
--! equipment and improvements only, a back one everything but diagnosis
--! equipment (its patients come diagnosed); always outside TRIAGE.
function M.mayResearch(hospital, area)
  local world = hospital and hospital.world
  local plan = M.settings(world)
  if not plan then return true end
  if indexOf(world, hospital) == plan.front then return M.FRONT_RESEARCH[area] == true end
  return area ~= "diagnosis"
end

--! An area `hospital` may not research gets no share and no target (the
--! research window and the research_frac command then keep it at 0 %); its
--! share goes to the area with the biggest one that has something to
--! research. Called when the research department is made (before its shares
--! add up to 100) and when a game is loaded (games of builds before the
--! rule).
function M.limitResearch(research)
  local hospital = research and research.hospital
  local policy = research and research.research_policy
  if not policy or not M.settings(hospital and hospital.world) then return end
  local freed = 0
  for _, area in ipairs(M.RESEARCH_AREAS) do
    local p = policy[area]
    if p and not M.mayResearch(hospital, area) then
      freed = freed + (p.frac or 0)
      p.frac, p.current = 0, nil
    end
  end
  if freed == 0 or not policy.total then return end
  local best
  for _, area in ipairs(M.RESEARCH_AREAS) do
    local p = policy[area]
    if p and p.current and area ~= "specialisation" and (not best or p.frac > policy[best].frac) then
      best = area
    end
  end
  if best then
    policy[best].frac = policy[best].frac + freed
  else
    policy.total = policy.total - freed
  end
end

--! Earthquakes (Jan, 2026-12-19: every four months from April, each with
--! 70 to 80 injured at once; 120 to 150 came before the front hospital had
--! seen to the last ones). The level's quake list (mp_levels,
--! triage_quakes) has one for April, August and December of each year;
--! their warning tremor comes on this day of the month and the quake itself
--! 12 days later (Earthquake's warning period, 600 hours of 50 a day), on
--! the 13th.
M.QUAKE_WARNING_DAY = 1
--! How many injured a quake sends to the front hospital (at least, at most).
M.QUAKE_PATIENTS = {70, 80}
--! ... and how many more each quake brings than the one before: 5 % (Jan,
--! 2026-12-23: "getting more brutal over time"; about twice as many after
--! five years).
M.QUAKE_GROWTH = 1.05
--! The first quake's month of the game and the months from one to the next
--! (mp_levels, triage_quakes).
M.QUAKE_FIRST_MONTH, M.QUAKE_MONTHS = 4, 4
--! Over how many ticks (game hours) they arrive: about two days.
M.QUAKE_TICKS = 100

--! A TRIAGE earthquake was just planned (Earthquake:nextEarthquake): its
--! warning on a fixed day of its month, not a random one.
function M.planQuake(earthquake)
  if not M.settings(earthquake.world) or not earthquake.next_planned then return end
  earthquake.start_day = M.QUAKE_WARNING_DAY
end

--! `count` injured of the first quake, grown to those of a quake in month
--! `month` of the game (1 = the first January). By the date, not counted, so
--! that games already running have it right too; multiplied step by step, the
--! same on every computer.
function M.quakeCount(count, month)
  local before = math.floor((month - M.QUAKE_FIRST_MONTH) / M.QUAKE_MONTHS)
  for _ = 1, before do count = count * M.QUAKE_GROWTH end
  return math.floor(count + 0.5)
end

--! An earthquake's main quake begins (Earthquake:tick): the injured set off
--! for the front hospital, M.QUAKE_TICKS ticks for all of them (M.tick), and
--! everybody hears how many.
function M.quakeStrikes(world)
  local plan = M.settings(world)
  if not plan then return end
  local count = M.quakeCount(math.random(M.QUAKE_PATIENTS[1], M.QUAKE_PATIENTS[2]),
      world.game_date:monthOfGame())
  world.mp_triage_influx = {total = count, done = 0, ticks = 0}
  local front = world.hospitals[plan.front]
  local text = _S.multiplayer_window.triage_quake
  for index = 1, world.mp_coop.players do
    local hospital = world.hospitals[index]
    if hospital and text then
      hospital:giveAdvice({{text = plain(text):format(count, front and front.name or "?"), longer = 3}})
    end
  end
end

--! The injured of an earthquake still to come: as many new patients for the
--! front hospital this tick as keep them evenly spread over M.QUAKE_TICKS.
local function tickInflux(world)
  local influx = world.mp_triage_influx
  if not influx then return end
  influx.ticks = influx.ticks + 1
  local due = math.min(influx.total, math.ceil(influx.total * influx.ticks / M.QUAKE_TICKS))
  local front = world.hospitals[world.mp_triage.front]
  while influx.done < due do
    influx.done = influx.done + 1
    if front then world:spawnPatient(front) end
  end
  if influx.done >= influx.total then world.mp_triage_influx = nil end
end
M.tickInflux = tickInflux

--! May the hospital of index `index` hire staff of class `class` ("Doctor",
--! "Nurse", ...)? Not the front hospital nurses: none of its rooms needs one
--! (the ward goes with the operating theatre). World:staffPool leaves that
--! list empty, so neither its player, the assistant nor a bot hires one.
function M.mayHire(world, index, class)
  local plan = M.settings(world)
  return not (plan and index == plan.front and class == "Nurse")
end

--! The side ("mind" or "body") that cures in rooms of `room_id`, or nil.
function M.ownerOf(world, room_id)
  local plan = M.settings(world)
  return plan and plan.owners[room_id] or nil
end

--! The hospital of side `side` ("both": any back hospital) a patient at
--! `from` who needs a room of `room_type` goes to: of those he may go to,
--! one with such a room first, then the one with fewer patients, then the
--! one sent fewer so far (plan.sent), then the lower index (all of it the
--! same on every computer). nil if there is none.
function M.choose(world, from, side, room_type)
  local plan = M.settings(world)
  local sent = plan.sent or {}
  local best, best_has, best_load, best_sent
  for index = M.FRONT + 1, math.min(plan.players or 0, M.MOST) do
    local h = world.hospitals[index]
    local of_side = M.sideOf(index) == side or side == "both"
    if of_side and h and h ~= from and world:mpMayTrade(from, h) then
      local has = (h.countRoomOfType and h:countRoomOfType(room_type, 1) or 0) > 0 and 0 or 1
      local load, count = h.patients and #h.patients or 0, sent[index] or 0
      local better = not best or has < best_has or (has == best_has and (load < best_load or
          (load == best_load and count < best_sent)))
      if better then best, best_has, best_load, best_sent = index, has, load, count end
    end
  end
  return best
end

--! Where should `patient`, about to look for a room of `room_type`, go
--! instead? The index of another hospital, or nil (here). A diagnosed patient
--! goes to a hospital of the side that cures in that room, if this one is
--! not of it (M.choose); an undiagnosed one who needs a diagnosis room this
--! hospital may not build to the front hospital.
function M.destination(world, patient, room_type)
  local plan = M.settings(world)
  if not plan or not room_type or patient.mp_in_transit or patient.going_home then return nil end
  local here = indexOf(world, patient.hospital)
  local there
  if patient.diagnosed then
    local side, mine = plan.owners[room_type], M.sideOf(here)
    if not side or side == mine or (side == "both" and mine) then return nil end
    there = M.choose(world, patient.hospital, side, room_type)
  elseif room_type ~= "gp" and here ~= plan.front and not M.mayBuild(world, here, room_type) then
    there = plan.front
  end
  if not there or there == here or there > (world.mp_coop.players or 0) then return nil end
  local to = world.hospitals[there]
  if not to or not world:mpMayTrade(patient.hospital, to) then return nil end
  return there
end

--! A hospital's copy of a doctor on the month's hiring list (World:staffPool)
--! without the specialties it may not hire (M.KEEP), and their wage
--! additions.
function M.filterProfile(world, index, profile)
  if not M.settings(world) or profile.humanoid_class ~= "Doctor" then return end
  local keep = M.KEEP[M.sideOf(index) or "front"]
  local gbv = world.map and world.map.level_config and world.map.level_config.gbv
  local add = gbv and gbv.SalaryAdd
  for _, field in ipairs(SPECIALTY_ORDER) do
    if not keep[field] and profile[field] == 1 then
      profile[field] = 0
      profile.wage = profile.wage - (add and add[SALARY_ID[field]] or 0)
    end
  end
end

--! SeekRoomAction's start (humanoid_actions/seek_room.lua): a patient who is
--! to go to another hospital (M.destination) stops looking here and waits
--! for the walk over (World:_tickTriage starts it).
--!return true when the patient goes elsewhere (the action is finished)
function M.seekRoom(action, patient)
  local world = patient.world
  if not M.settings(world) or not class.is(patient, Patient) then return false end
  if action.room_type == "research" or action.room_type == "toilets" then return false end
  world.mp_triage_sends = world.mp_triage_sends or {}
  local list = world.mp_triage_sends
  -- (One already waiting to be sent on waits on: after the toilet he looked
  -- for the room he had been to last, mostly a GP's office, and sat there
  -- again, away when it was time to set off. Jan, eu2 2026-12-19.)
  for _, entry in ipairs(list) do
    if entry.patient == patient then
      if patient.mp_in_transit then return false end
      patient:setDynamicInfoText(_S.multiplayer_window.triage_going:format(world.hospitals[entry.to].name))
      patient:queueAction(IdleAction(), 1)
      patient:finishAction()
      return true
    end
  end
  local there = M.destination(world, patient, action.room_type)
  if not there then return false end
  list[#list + 1] = {patient = patient, to = there, wait = 0}
  local plan = M.settings(world)
  plan.sent = plan.sent or {}
  plan.sent[there] = (plan.sent[there] or 0) + 1
  if indexOf(world, patient.hospital) == plan.front then plan.passed_on = (plan.passed_on or 0) + 1 end
  patient.hospital:removeMessage(patient)
  patient:setDynamicInfoText(_S.multiplayer_window.triage_going:format(world.hospitals[there].name))
  patient:queueAction(IdleAction(), 1)
  patient:finishAction()
  return true
end

--! Every tick: the patients waiting to go to another hospital set off
--! (MultiplayerSession.transferPatient), in the order they began to wait.
function M.tick(world)
  if not M.settings(world) then return end
  tickInflux(world)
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
      local ok, why = MultiplayerSession.transferPatient(world, patient.hospital, to, patient)
      if ok then
        patient.mp_in_transit.triage = true
      else
        entry.wait = why == "the patient is in a room" and M.ROOM_RETRY_TICKS or M.RETRY_TICKS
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
--! that hospital knows his disease from now on (its casebook, prices). A
--! back hospital also takes him on for its reputation, once: a weight and a
--! credit, as for a patient it diagnosed itself (Hospital:recordDiagnosis),
--! so that his cure there moves it as fast as in a hospital of its own. A
--! patient registers only once, at the front hospital, so the back
--! hospitals' cures were all credit and no weight before: 20 cures took one
--! from 500 to 1000, every bot at 1000 by September (Jan, 2026-12-19).
function M.arrived(to, patient)
  local disease = patient.diagnosed and patient.disease
  local book = disease and to.disease_casebook[disease.id]
  if book and not book.discovered then to.research:discoverDisease(disease) end
  local world = to.world
  local plan = M.settings(world)
  local index = indexOf(world, to)
  if not disease or not plan or index == plan.front or patient.is_debug then return end
  patient.mp_triage_counted = patient.mp_triage_counted or {}
  if patient.mp_triage_counted[index] then return end
  patient.mp_triage_counted[index] = true
  local ReputationAccount = corsixth.require("reputation")
  to:reputationEvent(ReputationAccount.event_patient_diagnosed, disease)
  to:reputationEvent(ReputationAccount.event_patient_registered, disease)
end

--! The patients cured, the deaths and the patients not cured of this year that
--! hospital `hospital`'s annual report judges its cures by (UIAnnualReport): the
--! whole team's for the front hospital, which cures nobody itself, or nil: the hospital's own (the other
--! hospitals, and outside TRIAGE). (Argus, eu2 2026-12-23: fined $3000 for
--! being "less effective at curing patients than any other".)
function M.yearFigures(hospital)
  local world = hospital and hospital.world
  local plan = M.settings(world)
  if not plan or indexOf(world, hospital) ~= plan.front then return nil end
  local cured, deaths, left = 0, 0, 0
  for index = 1, world.mp_coop.players do
    local h = world.hospitals[index]
    if h then
      cured = cured + (h.num_cured_ty or 0)
      deaths = deaths + (h.num_deaths_this_year or 0)
      left = left + (h.not_cured_ty or 0)
    end
  end
  return cured, deaths, left
end

--! The team's goals (EndConditions:getAttribute): patients cured, the cure
--! rate and the share of patients who died, of all hospitals together. nil
--! for any other attribute (each hospital's own: the reputation too, Jan
--! 2026-12-19, other hospitals give the front hospital some of theirs), or
--! outside TRIAGE. (The deaths against the cures: the front hospital cures
--! nobody, so its own share was 100 % after its first death, over the
--! level's 50 % for good, and the team lost a year later. Jan, eu2
--! 2026-12-19.)
function M.teamAttribute(world, attribute)
  if not M.settings(world) then return nil end
  if attribute ~= "num_cured" and attribute ~= "percentage_cured" and attribute ~= "percentage_killed" then
    return nil
  end
  local cured, deaths, seen = 0, 0, 0
  for index = 1, world.mp_coop.players do
    local h = world.hospitals[index]
    if h then
      cured = cured + (h.num_cured or 0)
      deaths = deaths + (h.num_deaths or 0)
      seen = seen + (h.num_cured or 0) + (h.num_deaths or 0) + (h.not_cured or 0)
    end
  end
  if attribute == "num_cured" then return cured end
  if attribute == "percentage_killed" then
    return cured + deaths > 0 and math.floor(deaths / (cured + deaths) * 100 + 0.5) or 0
  end
  return seen > 0 and math.floor(cured / seen * 100 + 0.5) or 0
end

--! The room names of hospital `index`'s cures (its side's treatment rooms),
--! "-" when it has none.
function M.roomNames(world, index)
  local plan = M.settings(world)
  local ids = {}
  local side = M.sideOf(index)
  for id, owner in pairs(plan and plan.owners or {}) do
    if side and (owner == side or owner == "both") then ids[#ids + 1] = id end
  end
  table.sort(ids)
  local names = {}
  for _, id in ipairs(ids) do
    local room = world.available_rooms[id]
    names[#names + 1] = plain(room and room.name or id)
  end
  return #names > 0 and table.concat(names, ", ") or "-"
end

--! The other hospital of `index`'s side (2 and 4, 3 and 5), or nil.
function M.twinOf(world, index)
  local players = math.min(world.mp_coop and world.mp_coop.players or 0, M.MOST)
  if not M.sideOf(index) then return nil end
  local twin = index + 2 <= players and index + 2 or index - 2
  if twin <= M.FRONT or twin > players then return nil end
  return twin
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
        local twin = world.hospitals[M.twinOf(world, index) or 0]
        if twin then tell(hospital, plain(S.triage_your_twin):format(plain(twin.name))) end
      end
    end
  end
end

--! A room's players for TRIAGE: three to five hospitals (colours), all on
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
  if count >= 3 and count <= M.MOST and sides == 1 then return nil end
  return _S.multiplayer_window.triage_need_players
end

return M
