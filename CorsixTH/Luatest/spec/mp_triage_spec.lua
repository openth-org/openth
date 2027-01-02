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
local triage = require("mp_triage")

describe("Multiplayer TRIAGE", function()
  local saved_app, saved_s
  local function room(id, categories, objects)
    return {id = id, categories = categories, objects_needed = objects or {}, name = id}
  end
  local ROOMS = {
    room("gp", {diagnosis = 1}, {desk = 1}),
    room("x_ray", {diagnosis = 7}, {x_ray = 1}),
    room("ward", {treatment = 2, diagnosis = 9}, {bed = 1}),
    room("psych", {treatment = 1, diagnosis = 8}, {couch = 1}),
    room("pharmacy", {treatment = 4}, {cabinet = 1}),
    room("operating_theatre", {treatment = 3}, {table = 1}),
    room("inflation", {clinics = 1}, {inflator = 1}),
    room("fracture_clinic", {clinics = 3}, {cast = 1}),
    room("staff_room", {facilities = 1}, {sofa = 1}),
  }
  for _, r in ipairs(ROOMS) do ROOMS[r.id] = r end
  local function disease(...)
    return {treatment_rooms = {...}}
  end
  -- Pharmacy 5, psychiatry 3, surgery (the ward, then the theatre) 2,
  -- inflation 2, the fracture clinic 1.
  local DISEASES = {
    disease("pharmacy"), disease("pharmacy"), disease("pharmacy"), disease("pharmacy"), disease("pharmacy"),
    disease("psych"), disease("psych"), disease("psych"),
    disease("ward", "operating_theatre"), disease("ward", "operating_theatre"),
    disease("inflation"), disease("inflation"), disease("fracture_clinic"),
  }

  --! A world of `players` hospitals in a TRIAGE game. A hospital's rooms:
  --! hospital.built[room id] = how many.
  local function world_of(players)
    local world = {mp_coop = {players = players}, hospitals = {}, available_rooms = ROOMS}
    world.mp_triage = {front = 1, players = players, owners = triage.deal(ROOMS, DISEASES)}
    for i = 1, players do
      local hosp = {player_index = i, world = world, room_discoveries = {}, patients = {}, built = {}}
      for _, r in ipairs(ROOMS) do hosp.room_discoveries[r.id] = {room = r, is_discovered = true} end
      function hosp.countRoomOfType(self, id) return self.built[id] or 0 end
      world.hospitals[i] = hosp
    end
    function world.mpMayTrade(_, a, b) return a ~= b end
    return world
  end

  before_each(function()
    saved_app, saved_s = rawget(_G, "TheApp"), rawget(_G, "_S")
    _G.TheApp = {rooms = ROOMS}
    _G._S = {multiplayer_window = {triage_need_players = "need 3 to 5"}}
  end)
  after_each(function()
    _G.TheApp, _G._S = saved_app, saved_s
  end)

  it("puts the even back hospitals on psychiatry's side, the odd ones on surgery's", function()
    assert.is_nil(triage.sideOf(1))
    assert.equal("mind", triage.sideOf(2))
    assert.equal("body", triage.sideOf(3))
    assert.equal("mind", triage.sideOf(4))
    assert.equal("body", triage.sideOf(5))
  end)

  it("deals the treatment rooms to the two sides, each to the one with fewer patients so far", function()
    -- Psychiatry (3) is Mind's, surgery (the ward and the theatre, 2)
    -- Body's, the pharmacy both's; then inflation (2) to Body and the
    -- fracture clinic (1) to Mind: 4 and 4.
    assert.same({psych = "mind", operating_theatre = "body", ward = "body", pharmacy = "both",
        inflation = "body", fracture_clinic = "mind"}, triage.deal(ROOMS, DISEASES))
  end)

  it("gives the Nursery to surgery's side, however few come to it", function()
    local rooms = {{id = "nursery", categories = {treatment = 1}}}
    for i, other in ipairs(ROOMS) do rooms[i + 1] = other end
    assert.equal("body", triage.deal(rooms, DISEASES).nursery)
    assert.equal("body", triage.deal(rooms, {}).nursery)
  end)

  it("lets fewer patients come, never more than for four hospitals", function()
    assert.equal(6, triage.spawns(10, 3))
    assert.equal(6, triage.spawns(10, 4))
    assert.equal(5, triage.spawns(10, 5))
  end)

  it("lets the front hospital build doctors' diagnosis rooms only, a back one its side's", function()
    local world = world_of(5)
    assert.is_true(triage.mayBuild(world, 1, "gp"))
    assert.is_true(triage.mayBuild(world, 1, "x_ray"))
    assert.is_true(triage.mayBuild(world, 1, "staff_room"))
    assert.is_false(triage.mayBuild(world, 1, "ward"))
    assert.is_false(triage.mayBuild(world, 1, "psych"))
    assert.is_false(triage.mayBuild(world, 1, "pharmacy"))
    for _, index in ipairs({2, 4}) do
      assert.is_true(triage.mayBuild(world, index, "psych"))
      assert.is_true(triage.mayBuild(world, index, "fracture_clinic"))
      assert.is_true(triage.mayBuild(world, index, "pharmacy"))
      assert.is_true(triage.mayBuild(world, index, "gp"))
      assert.is_false(triage.mayBuild(world, index, "inflation"))
      assert.is_false(triage.mayBuild(world, index, "ward"))
      assert.is_false(triage.mayBuild(world, index, "x_ray"))
    end
    for _, index in ipairs({3, 5}) do
      assert.is_true(triage.mayBuild(world, index, "operating_theatre"))
      assert.is_true(triage.mayBuild(world, index, "ward"))
      assert.is_true(triage.mayBuild(world, index, "pharmacy"))
      assert.is_true(triage.mayBuild(world, index, "inflation"))
      assert.is_false(triage.mayBuild(world, index, "psych"))
      assert.is_false(triage.mayBuild(world, index, "fracture_clinic"))
    end
    -- Outside TRIAGE everything.
    assert.is_true(triage.mayBuild({mp_coop = {players = 4}}, 1, "pharmacy"))
  end)

  it("hides the rooms a hospital may not build, and their research", function()
    local world = world_of(3)
    local front = world.hospitals[1]
    triage.limitRooms(front)
    assert.is_false(front.room_discoveries.pharmacy.is_discovered)
    assert.is_true(front.room_discoveries.pharmacy.mp_forbidden)
    assert.is_true(front.room_discoveries.x_ray.is_discovered)
    assert.is_true(triage.forbiddenRoom(front, "pharmacy"))
    assert.is_false(triage.forbiddenRoom(front, "x_ray"))
    -- The X-ray machine is for the front hospital, the cabinet not; an
    -- object no room needs is nobody's business.
    assert.is_true(triage.mayDiscover(front, {id = "x_ray"}))
    assert.is_false(triage.mayDiscover(front, {id = "cabinet"}))
    assert.is_true(triage.mayDiscover(front, {id = "radiator"}))
  end)

  it("gives new patients to the front hospital only", function()
    local world = world_of(3)
    assert.is_true(triage.getsNewPatients(world.hospitals[1]))
    assert.is_false(triage.getsNewPatients(world.hospitals[2]))
    assert.is_false(triage.getsNewPatients(world.hospitals[3]))
    assert.is_true(triage.getsNewPatients({world = {mp_coop = {players = 3}}, player_index = 2}))
  end)

  it("has no epidemics in the front hospital, which hires no nurses", function()
    local world = world_of(3)
    assert.is_false(triage.mayHaveEpidemic(world.hospitals[1]))
    assert.is_true(triage.mayHaveEpidemic(world.hospitals[2]))
    assert.is_true(triage.mayHaveEpidemic(world.hospitals[3]))
    assert.is_true(triage.mayHaveEpidemic({world = {mp_coop = {players = 3}}, player_index = 1}))
  end)

  it("gives the front hospital no shared drugs or cure equipment", function()
    local world = world_of(3)
    local front, back = world.hospitals[1], world.hospitals[2]
    triage.limitRooms(front)
    triage.limitRooms(back)
    assert.is_false(triage.mayReceive(front, {kind = "d", disease = "itchiness"}))
    assert.is_false(triage.mayReceive(front, {kind = "e", object = {id = "cabinet"}}))
    assert.is_false(triage.mayReceive(front, {kind = "m", object = {id = "cabinet"}}))
    assert.is_true(triage.mayReceive(front, {kind = "e", object = {id = "x_ray"}}))
    assert.is_true(triage.mayReceive(front, {kind = "m", object = {id = "x_ray"}}))
    -- A back hospital takes drugs, and no diagnosis machine.
    assert.is_true(triage.mayReceive(back, {kind = "d", disease = "itchiness"}))
    assert.is_false(triage.mayReceive(back, {kind = "e", object = {id = "x_ray"}}))
    -- Outside TRIAGE everything.
    local other = {world = {mp_coop = {players = 3}}}
    assert.is_true(triage.mayReceive(other, {kind = "d", disease = "itchiness"}))
  end)

  it("sends a diagnosed patient to his side, an undiagnosed one to the front", function()
    local world = world_of(5)
    local h = world.hospitals
    local function patient(at, diagnosed)
      return {hospital = h[at], diagnosed = diagnosed}
    end
    -- Nobody has a pharmacy (both sides'): the lowest back hospital.
    assert.equal(2, triage.destination(world, patient(1, true), "pharmacy"))
    assert.equal(2, triage.destination(world, patient(1, true), "psych"))
    -- The one with the room first, then the one with fewer patients.
    h[5].built.pharmacy = 1
    assert.equal(5, triage.destination(world, patient(1, true), "pharmacy"))
    h[3].built.pharmacy = 2
    h[3].patients = {{}, {}}
    h[5].patients = {{}}
    assert.equal(5, triage.destination(world, patient(1, true), "pharmacy"))
    h[5].patients = {{}, {}, {}}
    assert.equal(3, triage.destination(world, patient(1, true), "pharmacy"))
    -- Equal ones: the one sent fewer so far.
    h[3].patients = {{}, {}, {}}
    world.mp_triage.sent = {[3] = 4, [5] = 2}
    assert.equal(5, triage.destination(world, patient(1, true), "pharmacy"))
    world.mp_triage.sent = {[3] = 1, [5] = 2}
    assert.equal(3, triage.destination(world, patient(1, true), "pharmacy"))
    -- Cured on his own side, or at any back hospital for both's: stays.
    assert.is_nil(triage.destination(world, patient(2, true), "psych"))
    assert.is_nil(triage.destination(world, patient(4, true), "fracture_clinic"))
    assert.is_nil(triage.destination(world, patient(2, true), "pharmacy"))
    assert.equal(3, triage.destination(world, patient(4, true), "inflation"))
    assert.is_nil(triage.destination(world, patient(5, true), "ward"))
    assert.equal(2, triage.destination(world, patient(3, true), "psych"))
    assert.equal(3, triage.destination(world, patient(4, true), "ward"))
    -- Undiagnosed: back to the front for its diagnosis rooms.
    assert.equal(1, triage.destination(world, patient(2, false), "x_ray"))
    assert.is_nil(triage.destination(world, patient(2, false), "gp"))
    assert.is_nil(triage.destination(world, patient(2, false), "psych")) -- (diagnosed here)
    assert.is_nil(triage.destination(world, patient(1, false), "x_ray"))
    -- Not when already on the way.
    local p = patient(1, true)
    p.mp_in_transit = {}
    assert.is_nil(triage.destination(world, p, "pharmacy"))
    -- With three hospitals nothing goes to a fourth or fifth.
    world = world_of(3)
    world.hospitals[3].patients = {{}, {}, {}}
    assert.equal(3, triage.destination(world, {hospital = world.hospitals[1], diagnosed = true}, "ward"))
    assert.equal(2, triage.destination(world, {hospital = world.hospitals[1], diagnosed = true}, "psych"))
    assert.equal(2, triage.destination(world, {hospital = world.hospitals[1], diagnosed = true}, "pharmacy"))
  end)

  it("pairs the back hospitals of a side", function()
    assert.is_nil(triage.twinOf(world_of(3), 2))
    assert.is_nil(triage.twinOf(world_of(3), 3))
    assert.equal(4, triage.twinOf(world_of(4), 2))
    assert.equal(2, triage.twinOf(world_of(4), 4))
    assert.is_nil(triage.twinOf(world_of(4), 3))
    assert.equal(5, triage.twinOf(world_of(5), 3))
    assert.equal(3, triage.twinOf(world_of(5), 5))
    assert.is_nil(triage.twinOf(world_of(5), 1))
  end)

  it("keeps only a hospital's own side's specialists on its hiring list", function()
    local world = world_of(5)
    world.map = {level_config = {gbv = {SalaryAdd = {[5] = 50, [6] = 40, [8] = 30}}}}
    local function doctor()
      return {humanoid_class = "Doctor", is_surgeon = 1, is_psychiatrist = 1, is_researcher = 1, wage = 200}
    end
    local front, mind, body = doctor(), doctor(), doctor()
    triage.filterProfile(world, 1, front)
    triage.filterProfile(world, 4, mind)
    triage.filterProfile(world, 3, body)
    assert.same({0, 0, 1, 110}, {front.is_surgeon, front.is_psychiatrist, front.is_researcher, front.wage})
    assert.same({0, 1, 1, 150}, {mind.is_surgeon, mind.is_psychiatrist, mind.is_researcher, mind.wage})
    assert.same({1, 0, 1, 160}, {body.is_surgeon, body.is_psychiatrist, body.is_researcher, body.wage})
    local nurse = {humanoid_class = "Nurse", wage = 100}
    triage.filterProfile(world, 1, nurse)
    assert.equal(100, nurse.wage)
  end)

  it("counts patients cured, the cure rate and the deaths for the whole team, not the reputation", function()
    local world = world_of(3)
    local h = world.hospitals
    h[1].num_cured, h[1].num_deaths, h[1].not_cured = 0, 0, 10
    h[2].num_cured, h[2].num_deaths, h[2].not_cured = 30, 5, 5
    h[3].num_cured, h[3].num_deaths, h[3].not_cured = 30, 0, 0
    assert.equal(60, triage.teamAttribute(world, "num_cured"))
    assert.equal(75, triage.teamAttribute(world, "percentage_cured"))
    -- The deaths against the cures of all: the front hospital cures nobody,
    -- and one death of its own was 100 %.
    h[1].num_deaths = 5
    assert.equal(14, triage.teamAttribute(world, "percentage_killed"))
    -- (Each hospital its own: the others give the front hospital some.)
    h[1].reputation, h[2].reputation, h[3].reputation = 400, 1000, 900
    assert.is_nil(triage.teamAttribute(world, "reputation"))
    assert.is_nil(triage.teamAttribute(world, "balance"))
    assert.is_nil(triage.teamAttribute({mp_coop = {players = 3}}, "num_cured"))
  end)

  it("judges the front hospital's year by the team's cures", function()
    local world = world_of(3)
    local h = world.hospitals
    h[1].num_cured_ty, h[1].num_deaths_this_year, h[1].not_cured_ty = 0, 3, 4
    h[2].num_cured_ty, h[2].num_deaths_this_year, h[2].not_cured_ty = 40, 2, 0
    h[3].num_cured_ty, h[3].num_deaths_this_year, h[3].not_cured_ty = 25, 1, 1
    assert.same({65, 6, 5}, {triage.yearFigures(h[1])})
    -- The back hospitals their own, and every hospital on other levels.
    assert.is_nil(triage.yearFigures(h[2]))
    assert.is_nil(triage.yearFigures(h[3]))
    world.mp_triage = nil
    assert.is_nil(triage.yearFigures(h[1]))
    assert.is_nil(triage.yearFigures({num_cured_ty = 5}))
  end)

  it("pays the front hospital a share of the price of a cure it sent on", function()
    _G._S.transactions = {cure_colon = "Cure:"}
    local world = world_of(3)
    local h = world.hospitals
    local log = {}
    for i = 1, 3 do
      local hosp = h[i]
      hosp.disease_casebook = {cold = {}}
      hosp.balance = 1000
      function hosp.getTreatmentPrice() return 1000 end
      function hosp.spendMoney(self, amount) self.balance = self.balance - amount end
      function hosp.receiveMoney(self, amount, reason)
        self.balance = self.balance + amount
        log[#log + 1] = reason
      end
    end
    local patient = {disease = {id = "cold", name = "Cold"}}
    triage.shareFee(world, h[2], h[1], patient)
    assert.equal(1300, h[1].balance)
    assert.equal(700, h[2].balance)
    assert.same({"Cure: Cold"}, log)
    -- (Only to the front hospital: a back hospital sending on gets nothing.)
    triage.shareFee(world, h[3], h[2], patient)
    assert.equal(700, h[2].balance)
    assert.equal(1000, h[3].balance)
  end)

  it("lets the front hospital research diagnosis and improvements only, the back ones all but diagnosis", function()
    local world = world_of(3)
    local front, back = world.hospitals[1], world.hospitals[2]
    for _, area in ipairs({"cure", "drugs", "specialisation"}) do
      assert.is_false(triage.mayResearch(front, area), area)
      assert.is_true(triage.mayResearch(back, area), area)
    end
    assert.is_true(triage.mayResearch(front, "diagnosis"))
    assert.is_false(triage.mayResearch(back, "diagnosis"))
    assert.is_true(triage.mayResearch(front, "improvements"))
    assert.is_true(triage.mayResearch(back, "improvements"))
    assert.is_true(triage.mayResearch({world = {}}, "cure"))
  end)

  it("moves the shares of areas a hospital may not research to its biggest other one", function()
    local world = world_of(3)
    local target, drain = {id = "scanner"}, {dummy = true}
    -- A front hospital's research as a game from before the rule has it.
    local research = {hospital = world.hospitals[1], research_policy = {
      cure = {frac = 10, current = {id = "computer"}},
      diagnosis = {frac = 50, current = target},
      drugs = {frac = 10, current = drain},
      improvements = {frac = 15, current = {id = "x_ray"}},
      specialisation = {frac = 15, current = drain},
      total = 100,
    }}
    triage.limitResearch(research)
    local p = research.research_policy
    assert.same({0, 85, 0, 15, 0, 100}, {p.cure.frac, p.diagnosis.frac, p.drugs.frac,
        p.improvements.frac, p.specialisation.frac, p.total})
    assert.is_nil(p.cure.current)
    assert.is_nil(p.drugs.current)
    assert.is_nil(p.specialisation.current)
    assert.equal(target, p.diagnosis.current)
    -- Loading it again changes nothing.
    triage.limitResearch(research)
    assert.same({0, 85, 0, 15, 0, 100}, {p.cure.frac, p.diagnosis.frac, p.drugs.frac,
        p.improvements.frac, p.specialisation.frac, p.total})
    -- Nothing left to research there: the shares go, the total falls.
    local done = {hospital = world.hospitals[2], research_policy = {
      cure = {frac = 0}, diagnosis = {frac = 30, current = target}, drugs = {frac = 0},
      improvements = {frac = 0}, specialisation = {frac = 20, current = drain}, total = 50,
    }}
    triage.limitResearch(done)
    assert.same({0, 20, 20}, {done.research_policy.diagnosis.frac, done.research_policy.specialisation.frac,
        done.research_policy.total})
  end)

  it("gives the front hospital no nurses to hire", function()
    local world = world_of(5)
    assert.is_false(triage.mayHire(world, 1, "Nurse"))
    assert.is_true(triage.mayHire(world, 1, "Doctor"))
    assert.is_true(triage.mayHire(world, 1, "Handyman"))
    assert.is_true(triage.mayHire(world, 2, "Nurse"))
    assert.is_true(triage.mayHire(world, 5, "Nurse"))
    assert.is_true(triage.mayHire({mp_coop = {players = 3}}, 1, "Nurse"))
  end)

  it("counts a patient sent on as one a back hospital took on, once, for its reputation", function()
    local world = world_of(5)
    local events = {}
    for i = 1, 5 do
      local hosp = world.hospitals[i]
      hosp.disease_casebook = {cold = {discovered = true}}
      function hosp.reputationEvent(_, event) events[#events + 1] = i .. ":" .. event end
    end
    local ReputationAccount = require("reputation")
    local patient = {diagnosed = true, disease = {id = "cold"}}
    triage.arrived(world.hospitals[3], patient)
    assert.same({"3:" .. ReputationAccount.event_patient_diagnosed, "3:" .. ReputationAccount.event_patient_registered},
        events)
    -- Sent on again to the twin: that one counts him too; back again: not twice.
    triage.arrived(world.hospitals[5], patient)
    triage.arrived(world.hospitals[3], patient)
    assert.equal(4, #events)
    -- The front hospital registered him at its reception already.
    triage.arrived(world.hospitals[1], {diagnosed = true, disease = {id = "cold"}})
    assert.equal(4, #events)
  end)

  it("plans its earthquakes' warnings on a fixed day", function()
    local world = world_of(3)
    local quake = {world = world, next_planned = true, start_day = 3}
    triage.planQuake(quake)
    assert.equal(triage.QUAKE_WARNING_DAY, quake.start_day)
    -- None left on the level's list, or not TRIAGE: left alone.
    local none = {world = world, next_planned = false, start_day = 3}
    triage.planQuake(none)
    assert.equal(3, none.start_day)
    local other = {world = {mp_coop = {players = 3}}, next_planned = true, start_day = 3}
    triage.planQuake(other)
    assert.equal(3, other.start_day)
  end)

  it("brings 5 % more injured with every earthquake", function()
    assert.equal(75, triage.quakeCount(75, 4)) -- April, the first
    assert.equal(79, triage.quakeCount(75, 8))
    assert.equal(83, triage.quakeCount(75, 12))
    assert.equal(87, triage.quakeCount(75, 16)) -- April of the second year
    assert.equal(148, triage.quakeCount(75, 60)) -- the fifth year's last
    assert.equal(75, triage.quakeCount(75, 2)) -- (never fewer)
  end)

  it("sends no VIP to a hospital without patients, and counts those the front hospital sent on", function()
    local world = world_of(3)
    local h = world.hospitals
    h[2].num_visitors = triage.VIP_PATIENTS - 1
    assert.is_false(triage.mayHaveVip(h[2]))
    h[2].num_visitors = triage.VIP_PATIENTS
    assert.is_true(triage.mayHaveVip(h[2]))
    h[1].num_cured, h[2].num_cured = 0, 7
    assert.equal(0, triage.vipCures(h[1]))
    world.mp_triage.passed_on = 12
    assert.equal(12, triage.vipCures(h[1]))
    assert.equal(7, triage.vipCures(h[2]))
    -- Other levels: as always.
    world.mp_triage = nil
    h[1].num_visitors = 0
    assert.is_true(triage.mayHaveVip(h[1]))
    assert.equal(0, triage.vipCures(h[1]))
  end)

  it("sends an earthquake's injured to the front hospital over two days, and tells everybody", function()
    _G._S.multiplayer_window.triage_quake = "Quake: %d for %s"
    local world = world_of(4)
    local told, spawned = {}, {}
    for i = 1, 4 do
      local hosp = world.hospitals[i]
      hosp.name = "H" .. i
      function hosp.giveAdvice(_, msg) told[#told + 1] = i .. " " .. msg[1].text end
    end
    function world.spawnPatient(_, hosp) spawned[#spawned + 1] = hosp end
    world.game_date = {monthOfGame = function() return 4 end}
    triage.quakeStrikes(world)
    local count = world.mp_triage_influx.total
    assert.is_true(count >= triage.QUAKE_PATIENTS[1] and count <= triage.QUAKE_PATIENTS[2])
    assert.same({"1 Quake: " .. count .. " for H1", "2 Quake: " .. count .. " for H1",
        "3 Quake: " .. count .. " for H1", "4 Quake: " .. count .. " for H1"}, told)
    -- Evenly over the ticks: none in a burst, all of them at the end.
    local most = 0
    for _ = 1, triage.QUAKE_TICKS do
      local before = #spawned
      triage.tickInflux(world)
      most = math.max(most, #spawned - before)
    end
    assert.equal(count, #spawned)
    assert.is_true(most <= 2)
    for _, hosp in ipairs(spawned) do assert.equal(world.hospitals[1], hosp) end
    assert.is_nil(world.mp_triage_influx)
    triage.tickInflux(world)
    assert.equal(count, #spawned)
  end)

  it("keeps a patient waiting to be sent on waiting, and sends him as soon as he is out of a room", function()
    local saved = {Patient = rawget(_G, "Patient"), IdleAction = rawget(_G, "IdleAction"),
        MultiplayerSession = rawget(_G, "MultiplayerSession")}
    local world = world_of(3)
    world.hospitals[2].name = "H2"
    _S.multiplayer_window.triage_going = "Going to %s"
    class "Patient"
    local Patient = _G["Patient"]
    function Patient:Patient() end
    local p = Patient()
    p.world, p.hospital = world, world.hospitals[1]
    local queued, finished, text = {}, 0, nil
    function p.setDynamicInfoText(_, t) text = t end
    function p.queueAction(_, a, pos) queued[#queued + 1] = {a.name, pos} end
    function p.finishAction() finished = finished + 1 end
    _G.IdleAction = function() return {name = "idle"} end
    world.mp_triage_sends = {{patient = p, to = 2, wait = 30}}
    -- Back from the toilet he looks for the GP's office he was in last:
    -- he waits on instead.
    assert.is_true(triage.seekRoom({room_type = "gp"}, p))
    assert.equal("Going to H2", text)
    assert.same({{"idle", 1}}, queued)
    assert.equal(1, finished)
    -- The toilet is still his to go to.
    assert.is_false(triage.seekRoom({room_type = "toilets"}, p))
    -- In a room when it was time to set off: again in a few ticks; any
    -- other reason, later.
    local why = "the patient is in a room"
    _G.MultiplayerSession = {transferPatient = function() return false, why end}
    world.mp_triage_sends[1].wait = 0
    triage.tick(world)
    assert.equal(triage.ROOM_RETRY_TICKS, world.mp_triage_sends[1].wait)
    why = "no room at the other hospital"
    world.mp_triage_sends[1].wait = 0
    triage.tick(world)
    assert.equal(triage.RETRY_TICKS, world.mp_triage_sends[1].wait)
    for k, v in pairs(saved) do rawset(_G, k, v) end
  end)

  it("needs three to five hospitals in co-op", function()
    local function players(...)
      local list = {}
      for i, spec in ipairs({...}) do list[i] = {colour = spec[1], team = spec[2]} end
      return list
    end
    assert.is_nil(triage.lobbyProblem(players({1, 1}, {2, 1}, {3, 1})))
    assert.is_nil(triage.lobbyProblem(players({1, 1}, {2, 1}, {3, 1}, {4, 1}, {4, 1})))
    assert.is_nil(triage.lobbyProblem(players({1, 1}, {2, 1}, {3, 1}, {4, 1}, {5, 1})))
    assert.equal("need 3 to 5", triage.lobbyProblem(players({1, 1}, {2, 1})))
    assert.equal("need 3 to 5", triage.lobbyProblem(players({1, 1}, {2, 1}, {3, 2})))
    assert.equal("need 3 to 5", triage.lobbyProblem(players({1, 1}, {2, 1}, {3, 1}, {4, 1}, {5, 1}, {6, 1})))
  end)
end)
