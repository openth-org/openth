--[[ Copyright (c) 2026 CorsixTH-Multiplayer contributors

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
require("date")

local levels = require("mp_levels")

-- Expertise ids of the diseases level 6 (level 3's campaign level) has, with
-- whether they are contagious and their most emergency victims.
local DISEASES = {
  {id = "uncommon_cold", expertise_id = 16, contagious = true, emergency_number = 18},
  {id = "transparency", expertise_id = 15, emergency_number = 12},
  {id = "bloaty_head", expertise_id = 2, emergency_number = 18},
  {id = "sleeping_illness", expertise_id = 13, contagious = true, emergency_number = 18},
  {id = "king_complex", expertise_id = 4, emergency_number = 18},
  {id = "tv_personalities", expertise_id = 22, contagious = true, emergency_number = 14},
  {id = "slack_tongue", expertise_id = 7, emergency_number = 18},
  {id = "spare_ribs", expertise_id = 18, contagious = true, emergency_number = 4},
  {id = "fractured_bones", expertise_id = 9, emergency_number = 16},
}
local FROM = { -- the month from which an emergency may bring a disease, by expertise id
  [16] = 2, [15] = 2, [13] = 2, [29] = 2, [33] = 2, [2] = 2, [4] = 2, [22] = 2,
  [18] = 5, [19] = 5,
  [7] = 6, [9] = 6,
}

-- A world with `players` hospitals, enough of one for levels.onEndDay.
local function fake_world(players, discovered)
  local world = {
    available_diseases = {}, spawn_points = {{x = 1, y = 1}}, hospitals = {},
    mp_coop = {players = players}, game_date = Date(1, 1, 1), entities = {},
    map = {level_config = {mp_events = "emergency"}},
    emergencies = {}, epidemics = {}, rats = {}, told = {},
  }
  _G.TheApp = {diseases = {}}
  for _, d in ipairs(DISEASES) do
    world.available_diseases[#world.available_diseases + 1] = d
    TheApp.diseases[d.id] = d
  end
  function world:_coopTurn(event) -- as World:_coopTurn
    self.mp_turns = self.mp_turns or {}
    local turn = (self.mp_turns[event] or 0) % self.mp_coop.players + 1
    self.mp_turns[event] = turn
    return self.hospitals[turn]
  end
  function world:spawnPointFor() return self.spawn_points[1] end -- (as World:spawnPointFor)
  function world:newEntity()
    local patient = {}
    function patient:setDisease(d) self.disease = d end
    function patient:setNextAction() end
    function patient:setHospital(h) self.hospital = h end
    return patient
  end
  for index = 1, players do
    local hospital = {index = index, opened = true, future_epidemics_pool = {}, disease_casebook = {},
        ratholes = {}}
    for _, d in ipairs(DISEASES) do
      hospital.disease_casebook[d.id] = {discovered = not discovered or discovered[index][d.id] or false}
    end
    function hospital:hasReceptionDesk() return true end
    function hospital:getHeliportSpawnPosition() return 1, 1 end
    hospital.research = {discoverDisease = function(_, d) hospital.disease_casebook[d.id].discovered = true end}
    function hospital:createEmergency(e)
      assert(self.disease_casebook[e.disease.id].discovered, "emergency of an undiscovered disease")
      world.emergencies[#world.emergencies + 1] = {hospital = self.index, month = world.game_date:monthOfGame(),
          day = world.game_date:dayOfMonth(), emergency = e}
    end
    function hospital:addToEpidemic(patient)
      world.epidemics[#world.epidemics + 1] = {hospital = self.index, patient = patient,
          day = world.day, month = world.game_date:monthOfGame()}
    end
    function hospital:mpAddRatholes() end
    function hospital:spawnRat()
      world.rats[#world.rats + 1] = {hospital = self.index, day = world.day}
      return {}
    end
    world.hospitals[index] = hospital
  end
  return world
end

-- Run levels.onEndDay for `days` days.
local function play(world, days)
  for _ = 1, days do
    world.day = (world.day or 0) + 1
    levels.onEndDay(world)
    world.game_date = world.game_date:plusDays(1)
  end
end

describe("Multiplayer levels", function()
  local saved_spawn, saved_session, saved_strings
  before_each(function()
    math.randomseed(42)
    saved_spawn, saved_session, saved_strings = _G.SpawnAction, _G.MultiplayerSession, _G._S
    _G.SpawnAction = function() return {} end
    _G.MultiplayerSession = {tellPlayer = function() end, tellOthers = function(world, _, text)
      world.told[#world.told + 1] = {text = text, month = world.game_date:monthOfGame()}
    end, changeReputation = function(hospital, amount) hospital.rep = hospital.rep + amount end}
    _G._S = {multiplayer_window = {level_rats_notice = "rats", level_slack_tongue_warning = "slack",
        level7_truce_over = "truce over", level7_trick_of_month = "trick %s", level7_job_fair_soon = "fair soon",
        level7_job_fair = "fair", level7_race_emergency = "race %d", level7_race_won = "won %s %d",
        level7_race_bonus = "race bonus", level7_breakthrough = "breakthrough %s %s %d",
        level7_breakthrough_bonus = "breakthrough bonus", level7_quarter = "quarter %s %d"}}
    for _, kind in ipairs({"rats", "smear", "boiler", "handyman", "epidemic", "espionage", "emergency",
        "headhunter"}) do
      _S.multiplayer_window["sabotage_" .. kind] = kind
    end
    corsixth.require = function() end
  end)
  after_each(function()
    _G.SpawnAction, _G.MultiplayerSession, _G._S = saved_spawn, saved_session, saved_strings
    corsixth.require = require
  end)

  it("names the original maps, and level 6 on the map of level 3", function()
    assert.equal("net20", levels.levelId(2, 1))
    assert.equal("net44", levels.levelId(4, 5))
    assert.equal("net32", levels.levelId(3, 3))
    assert.equal("net42_6", levels.levelId(4, 6))
    -- (2 to 4 players; above the list the last level for any number of
    -- players: 10 on map 0, not 11, SPECIALISTS, for three only, on map 2,
    -- nor 12, TRIAGE, for three to five)
    assert.equal("net20_10", levels.levelId(1, 13))
    assert.equal("net32_11", levels.levelId(3, 11))
    assert.equal(3, levels.maxHospitals(11))
    assert.is_nil(levels.ownMap(levels.LEVELS[11], 3))
    -- TRIAGE: its own map for three to five.
    assert.equal(5, levels.maxHospitals(12))
    assert.equal("net30_12", levels.levelId(3, 12))
    assert.equal("net40_12", levels.levelId(4, 12))
    assert.equal("net50_12", levels.levelId(5, 12))
    assert.equal("triage5.map", levels.ownMap(levels.LEVELS[12], 3))
    assert.equal("triage5.map", levels.ownMap(levels.LEVELS[12], 4))
    assert.equal("triage5.map", levels.ownMap(levels.LEVELS[12], 5))
    assert.equal(3, levels.LEVELS[12].min_players)
    assert.equal("net33_7", levels.levelId(3, 7)) -- level 7 on map 3
    -- (with four players on a map of its own, Map:load)
    assert.equal("cutthroat4.map", levels.LEVELS[7].map_files[4])
    assert.is_nil(levels.LEVELS[7].map_files[3])
    -- (level 9, TEAM TOWN, with four players on a player's map for two against two)
    assert.equal("level40teams.map", levels.LEVELS[9].map_files[4])
    assert.equal("net40_9", levels.levelId(4, 9))
    -- (up to 8 hospitals on a level with a map for 8; 4 on the others)
    assert.equal(8, levels.maxHospitals(9))
    assert.equal(4, levels.maxHospitals(1))
    assert.equal("net60_9", levels.levelId(6, 9))
    assert.equal("net80_9", levels.levelId(9, 9))
    assert.equal("net43", levels.levelId(8, 4))
    assert.equal("teamtown8.map", levels.ownMap(levels.LEVELS[9], 5))
    assert.equal("teamtown8.map", levels.ownMap(levels.LEVELS[9], 8))
    assert.is_nil(levels.ownMap(levels.LEVELS[9], 3))
    assert.is_nil(levels.ownMap(levels.LEVELS[7], 6))
    -- (level 10, CROSSROADS: a map for 8 that serves 2 to 8 players, the corners for 2 to 4)
    assert.equal(8, levels.maxHospitals(10))
    assert.equal("net80_10", levels.levelId(8, 10))
    assert.equal("net20_10", levels.levelId(2, 10))
    for players = 2, 8 do
      assert.equal("crossroads8.map", levels.ownMap(levels.LEVELS[10], players))
    end
    -- (level 8, MOUNT EVEREST: a map for 6, the corners for 2 to 4)
    assert.equal(6, levels.maxHospitals(8))
    assert.equal("net60_8", levels.levelId(6, 8))
    assert.equal("net60_8", levels.levelId(8, 8))
    for players = 2, 6 do
      assert.equal("everest6.map", levels.ownMap(levels.LEVELS[8], players))
    end
    local players, digits, level = levels.parseLevelId("net60_8")
    assert.equal(6, players)
    assert.equal("60", digits)
    assert.equal(8, level)
    players, digits, level = levels.parseLevelId("net42_6")
    assert.equal(4, players)
    assert.equal("42", digits)
    assert.equal(6, level)
    players, digits, level = levels.parseLevelId("net31")
    assert.equal(3, players)
    assert.equal("31", digits)
    assert.equal(2, level)
    assert.is_nil(levels.parseLevelId("net4"))
    assert.is_nil(levels.parseLevelId(5))
    assert.is_nil(levels.parseLevelId("/levels/net42.level"))
  end)

  it("gives level 6 its goals, staff, patients and rules", function()
    local campaign = {emergency_control = {[0] = {StartMonth = 6, EndMonth = 8}}, popn = {[0] = {Month = 0, Change = 4}},
        rooms = {"campaign rooms"}, objects = {}}
    local config = {}
    levels.apply(config, campaign, 6, 3)
    assert.equal(6, config.mp_level)
    assert.equal("emergency", config.mp_events)
    assert.same({"campaign rooms"}, config.rooms)
    -- The campaign's own emergencies are off (an entry that ends before it starts).
    assert.equal(0, config.emergency_control[0].EndMonth)
    assert.is_nil(config.emergency_control[1])
    assert.equal(-15, config.mp_refused_emergency)
    assert.equal(550, config.win_criteria[0].Value)
    -- A reputation below 100 fails a year end (a warning below 200).
    local rep
    for _, crit in pairs(config.lose_criteria) do
      if crit.Criteria == 1 then rep = crit end
    end
    assert.equal(100, rep.Value)
    assert.equal(200, rep.Bound)
    assert.equal(0, rep.MaxMin)
    for _, crit in pairs(config.lose_criteria) do
      if crit.Criteria == 5 then assert.equal(70, crit.Value) end
    end
    -- Many consultants and no juniors first, only juniors from month 9.
    local staff = config.staff_levels
    assert.equal(0, staff[0].Month)
    assert.equal(2, staff[0].ConsRate)
    assert.equal(0, staff[0].JrRate)
    assert.equal(6, staff[0].Doctors) -- (in every hospital's own list)
    for i = 0, #staff do
      if staff[i].Month >= 8 then
        assert.equal(1, staff[i].JrRate)
        assert.equal(0, staff[i].ConsRate)
      end
      assert.truthy(staff[i].Nurses >= 3)
      -- Every hospital can hire a receptionist and a handyman each month.
      assert.truthy(staff[i].Receptionists >= 1 and staff[i].Handymen >= 1)
    end
    -- Patients: few in the first year, more from month 13.
    assert.equal(2, config.popn[0].Change)
    assert.truthy(config.mp_rats.chance > 0.05)
    -- The other levels keep the campaign's emergencies and no events.
    local plain = {}
    levels.apply(plain, campaign, 3, 3)
    assert.equal(campaign.emergency_control, plain.emergency_control)
    assert.is_nil(plain.mp_events)
  end)

  it("has earthquakes on every level whose map or campaign level has them", function()
    local map_quakes = {[0] = {StartMonth = 4, EndMonth = 8, Severity = 2}}
    local campaign_quakes = {[0] = {StartMonth = 13, EndMonth = 16, Severity = 4}}
    local campaign = {quake_control = campaign_quakes, objects = {}}
    -- The map's own earthquakes stay.
    local config = {quake_control = map_quakes}
    levels.apply(config, campaign, 3, 3)
    assert.equal(map_quakes, config.quake_control)
    -- A map without any (TEAM TOWN, map 0): the campaign level's.
    config = {}
    levels.apply(config, campaign, 9, 4)
    assert.equal(campaign_quakes, config.quake_control)
    -- CROSSROADS: its own, one every half year from month 7, each stronger.
    config = {}
    levels.apply(config, campaign, 10, 6)
    local quakes = config.quake_control
    assert.equal(7, quakes[0].StartMonth)
    for i = 1, #quakes do
      assert.truthy(quakes[i].StartMonth > quakes[i - 1].EndMonth)
      assert.truthy(quakes[i].Severity > quakes[i - 1].Severity)
    end
    -- TRIAGE: one every four months, in April, August and December, for
    -- five years (warned on the 1st, the quake on the 13th: mp_triage).
    config = {}
    levels.apply(config, campaign, 12, 3)
    quakes = config.quake_control
    assert.equal(14, #quakes)
    for i = 0, #quakes do
      assert.equal(4 + 4 * i, quakes[i].StartMonth)
      assert.equal(quakes[i].StartMonth, quakes[i].EndMonth)
    end
    assert.same({3, 4, 5}, {quakes[0].Severity, quakes[3].Severity, quakes[14].Severity})
  end)

  -- The level's random emergencies, and the May slack tongue ones apart.
  local function split(world)
    local random, slack = {}, {}
    for _, e in ipairs(world.emergencies) do
      if e.month == 5 and e.day == 5 and e.emergency.disease.expertise_id == 7 then
        slack[#slack + 1] = e
      else
        random[#random + 1] = e
      end
    end
    return random, slack
  end

  it("sends emergencies four times a month in the first year, by turns", function()
    local world = fake_world(2)
    play(world, 30) -- month 1: time to build
    assert.equal(0, #world.emergencies)
    play(world, 335)
    local random = split(world)
    local per_month = {}
    for i, e in ipairs(random) do
      per_month[e.month] = (per_month[e.month] or 0) + 1
      assert.equal(2 - i % 2, e.hospital) -- hospitals 1, 2, 1, 2, ...
      local from = FROM[e.emergency.disease.expertise_id]
      assert.truthy(from and from <= e.month, "disease too early: " .. e.emergency.disease.id)
      assert.truthy(e.emergency.victims >= 1 and e.emergency.victims <= e.emergency.disease.emergency_number)
      assert.truthy(not (e.month == 5 and e.day <= 5), "none in May before the slack tongues")
    end
    for month = 2, 12 do
      if month == 5 then
        assert.truthy(per_month[5] >= 3 and per_month[5] <= 4)
      else
        assert.equal(4, per_month[month], "month " .. month)
      end
    end
    play(world, 365)
    assert.equal(#random, #split(world)) -- none in the second year
  end)

  it("makes pharmacy cases rare, and theatre cases common from May", function()
    local ROOM = {[16] = "pharmacy", [15] = "pharmacy", [13] = "pharmacy", [29] = "pharmacy", [33] = "pharmacy",
        [2] = "inflation", [4] = "psychiatry", [22] = "psychiatry", [18] = "theatre", [19] = "theatre",
        [7] = "clinics", [9] = "clinics"}
    local early, late = {total = 0}, {total = 0}
    for seed = 1, 20 do
      math.randomseed(seed)
      local world = fake_world(4)
      play(world, 365)
      for _, e in ipairs(split(world)) do
        local count = e.month >= 5 and late or early
        local room = ROOM[e.emergency.disease.expertise_id]
        count[room] = (count[room] or 0) + 1
        count.total = count.total + 1
      end
    end
    -- February to April: about 20 % pharmacy, no theatre yet.
    assert.truthy((early.pharmacy or 0) / early.total < 0.3, "pharmacy early " .. (early.pharmacy or 0))
    assert.is_nil(early.theatre)
    assert.truthy((early.inflation or 0) + (early.psychiatry or 0) > 0.6 * early.total)
    -- From May: about 10 % pharmacy, the theatre the most common kind.
    assert.truthy((late.pharmacy or 0) / late.total < 0.15, "pharmacy late " .. (late.pharmacy or 0))
    assert.truthy(late.theatre / late.total > 0.25, "theatre " .. late.theatre)
    for room, n in pairs(late) do
      if room ~= "total" then assert.truthy(n <= late.theatre, room) end
    end
  end)

  it("brings undiscovered diseases too, and makes them known", function()
    -- Nothing discovered at all (createEmergency asserts the disease is known by then).
    local world = fake_world(2, {{}, {}})
    play(world, 120)
    local kinds = {}
    for _, e in ipairs(world.emergencies) do kinds[e.emergency.disease.id] = true end
    -- February to April: more than pharmacy cases (inflation, psychiatry or theatre).
    assert.truthy(kinds.bloaty_head or kinds.king_complex or kinds.tv_personalities or kinds.spare_ribs)
  end)

  it("gives an emergency to a hospital that is free", function()
    -- Hospital 1 busy with an emergency: all of them go to hospital 2.
    local world = fake_world(2)
    world.hospitals[1].emergency = {}
    play(world, 90)
    assert.truthy(#world.emergencies >= 8)
    for _, e in ipairs(world.emergencies) do assert.equal(2, e.hospital) end
    -- Nobody free: the emergencies wait for a free hospital, until the month ends.
    world = fake_world(2)
    world.hospitals[1].emergency, world.hospitals[2].epidemic = {}, {}
    play(world, 47) -- to 16 February: the first two of February waiting
    assert.equal(0, #world.emergencies)
    world.hospitals[2].epidemic = nil
    play(world, 1) -- (fake emergencies do not keep a hospital busy)
    assert.truthy(#world.emergencies >= 2) -- (and the 17th may be a day of its own)
    for _, e in ipairs(world.emergencies) do assert.equal(2, e.hospital) end
    -- Not taken by the end of the month: dropped, not carried into the next.
    world = fake_world(2)
    world.hospitals[1].emergency, world.hospitals[2].emergency = {}, {}
    play(world, 60) -- to 1 March
    world.hospitals[1].emergency = nil
    play(world, 1)
    assert.equal(0, #world.emergencies)
  end)

  it("sends slack tongues to every hospital in May, announced in March", function()
    local world = fake_world(3, {{}, {}, {}})
    play(world, 151) -- to the end of May
    local _, slack = split(world)
    assert.equal(3, #slack)
    local got = {}
    for _, e in ipairs(slack) do
      got[e.hospital] = true
      assert.truthy(e.emergency.victims >= 4 and e.emergency.victims <= 6)
    end
    assert.truthy(got[1] and got[2] and got[3])
    assert.equal(1, #world.told)
    assert.equal(3, world.told[1].month)
    assert.equal("slack", world.told[1].text)
    -- A hospital busy in May gets it when it is free (until July).
    world = fake_world(2)
    world.hospitals[2].emergency = {}
    play(world, 130) -- 10 May
    for _, e in ipairs(world.emergencies) do assert.equal(1, e.hospital) end
    world.hospitals[2].emergency = nil
    play(world, 1)
    local last = world.emergencies[#world.emergencies]
    assert.equal(2, last.hospital)
    assert.equal(7, last.emergency.disease.expertise_id)
  end)

  it("sends epidemics to every hospital in waves from month 14", function()
    local world = fake_world(3)
    play(world, 365 * 3)
    assert.truthy(#world.epidemics > 0)
    local waves, last = {}, nil
    for _, e in ipairs(world.epidemics) do
      assert.truthy(e.month >= 14)
      assert.truthy(e.patient.disease.contagious)
      if e.day ~= last then waves[#waves + 1] = {day = e.day, hospitals = {}} end
      last = e.day
      local wave = waves[#waves]
      wave.hospitals[e.hospital] = (wave.hospitals[e.hospital] or 0) + 1
    end
    for i, wave in ipairs(waves) do
      for h = 1, 3 do
        local n = wave.hospitals[h]
        assert.truthy(n and n >= 2 and n <= 3, "hospital " .. h .. " in wave " .. i)
      end
      if i > 1 then
        local gap = wave.day - waves[i - 1].day
        assert.truthy(gap >= 60 and gap <= 90, "gap " .. gap)
      end
    end
    assert.truthy(#waves >= 7) -- about two years of waves
    -- A hospital with an epidemic on (or coming) gets no new one.
    world = fake_world(2)
    world.hospitals[2].future_epidemics_pool = {{}}
    play(world, 365 * 2)
    for _, e in ipairs(world.epidemics) do assert.equal(1, e.hospital) end
  end)

  it("lets rats swarm into the hospitals by turns", function()
    -- (Only when the host allowed rat attacks: none by default.)
    local world = fake_world(2)
    play(world, 365)
    assert.equal(0, #world.rats)
    world = fake_world(2)
    world.mp_coop.rats_on = true
    play(world, 365)
    local swarms, last = {}, nil
    for _, r in ipairs(world.rats) do
      if r.day ~= last then swarms[#swarms + 1] = r end
      last = r.day
    end
    assert.truthy(#swarms >= 4 and #swarms <= 8)
    for i, swarm in ipairs(swarms) do assert.equal(2 - i % 2, swarm.hospital) end
  end)

  -- Level 7, "Cutthroat" ------------------------------------------------------

  local function cutthroat_world(players, competitive)
    local world = fake_world(players)
    world.map.level_config.mp_events = "cutthroat"
    world.map.level_config.mp_tricks = {}
    world.mp_coop.competitive = competitive
    for index, hospital in ipairs(world.hospitals) do
      hospital.research.research_progress = {}
      hospital.world = world
      hospital.name = "H" .. index
      hospital.money, hospital.rep = 0, 0
      function hospital:receiveMoney(amount) self.money = self.money + amount end
    end
    function world:getHospitalIndex(hospital) return hospital.index end
    function world:mpTeam(hospital) -- as World:mpTeam
      return self.mp_coop.teams and self.mp_coop.teams[hospital.index] or nil
    end
    return world
  end

  it("gives level 7 its tricks, staff, machines and earthquakes", function()
    local campaign = {emergency_control = {[0] = {StartMonth = 6, EndMonth = 8}}, popn = {},
        objects = {{StartStrength = 10}, {StartStrength = 8}, {StartStrength = 1}}}
    local config = {gbv = {EpidemicFine = 2000}}
    levels.apply(config, campaign, 7, 3)
    assert.equal(7, config.mp_level)
    assert.equal("cutthroat", config.mp_events)
    assert.equal(0, config.emergency_control[0].EndMonth)
    assert.equal(650, config.win_criteria[0].Value)
    assert.equal(3, config.mp_tricks.unlock.rats)
    assert.equal(9, config.mp_tricks.unlock.headhunter)
    assert.equal(13, config.mp_tricks.top_level_month)
    assert.equal(100, config.mp_rat_bounty)
    assert.equal(2000, config.gbv.EpidemicFine) -- (as on the other levels)
    -- Machines last three quarters as long (at least 1).
    assert.equal(7, config.objects[1].StartStrength)
    assert.equal(6, config.objects[2].StartStrength)
    assert.equal(1, config.objects[3].StartStrength)
    -- Four earthquakes, each stronger than the last, in order.
    local quakes = config.quake_control
    for i = 0, 3 do
      assert.equal(i + 2, quakes[i].Severity)
      if i > 0 then assert.truthy(quakes[i].StartMonth > quakes[i - 1].EndMonth) end
    end
    assert.is_nil(quakes[4])
    -- Job fairs: the lists for months 4, 10, 16 and 22 (entries 3, 9, 15
    -- and 21) have the specialists; the others few, and half juniors.
    local fair_months = {}
    for i = 0, #config.staff_levels do
      local entry = config.staff_levels[i]
      if entry.ConsRate > 0 then
        fair_months[#fair_months + 1] = entry.Month + 1
        assert.equal(0, entry.JrRate)
        assert.equal(2, entry.SurgRate)
      else
        assert.equal(2, entry.JrRate)
        assert.equal(10, entry.SurgRate)
      end
      assert.truthy(entry.Receptionists >= 3 and entry.Handymen >= 3)
    end
    assert.same({4, 10, 16, 22}, fair_months)
  end)

  it("names a trick of the month from March, round and round", function()
    local world = {mp_coop = {players = 2, rats_on = true}}
    assert.is_nil(levels.trickOfTheMonth(world, 2))
    assert.equal("rats", levels.trickOfTheMonth(world, 3))
    assert.equal("headhunter", levels.trickOfTheMonth(world, 10))
    assert.equal("rats", levels.trickOfTheMonth(world, 11))
  end)

  it("names only tricks the game allows as the trick of the month", function()
    -- Rats off (the default): the other seven take turns.
    local world = {mp_coop = {players = 2}}
    assert.equal("smear", levels.trickOfTheMonth(world, 3))
    assert.equal("headhunter", levels.trickOfTheMonth(world, 9))
    assert.equal("smear", levels.trickOfTheMonth(world, 10))
    for month = 3, 30 do
      assert.are_not.equal("rats", levels.trickOfTheMonth(world, month))
    end
    -- No dirty tricks at all: no trick of the month.
    world.mp_coop.tricks_off = true
    for month = 1, 30 do
      assert.is_nil(levels.trickOfTheMonth(world, month))
    end
  end)

  it("prices tricks by the month's trick and the place in the race", function()
    local world = cutthroat_world(3, true)
    world.mp_coop.rats_on = true
    world.game_date = Date(1, 3, 1) -- March: rats are the trick of the month
    world.mp_level_events = {ranks = {[1] = "leader", [3] = "last"}}
    local h = world.hospitals
    assert.equal(1.5, levels.trickPriceFactor(world, h[1], "boiler"))
    assert.equal(0.75, levels.trickPriceFactor(world, h[1], "rats"))
    assert.equal(1, levels.trickPriceFactor(world, h[2], "boiler"))
    assert.equal(0.5, levels.trickPriceFactor(world, h[2], "rats"))
    assert.equal(0.25, levels.trickPriceFactor(world, h[3], "rats"))
    world.map.level_config.mp_tricks = nil -- other levels
    assert.equal(1, levels.trickPriceFactor(world, h[3], "rats"))
  end)

  it("sends level 7's emergencies: one a month each, and race emergencies", function()
    local world = cutthroat_world(2, true)
    play(world, 365)
    local per_month, race = {}, {}
    for _, e in ipairs(world.emergencies) do
      if e.emergency.mp_race then
        race[#race + 1] = e
      else
        per_month[e.month] = (per_month[e.month] or 0) + 1
      end
    end
    assert.is_nil(per_month[1])
    for month = 2, 12 do
      if month == 8 then
        assert.is_nil(per_month[8]) -- the race emergency's month
      else
        assert.equal(2, per_month[month], "month " .. month)
      end
    end
    -- The race emergency: the same disease and victims for both, on 3 August.
    assert.equal(2, #race)
    assert.equal(race[1].emergency.disease, race[2].emergency.disease)
    assert.equal(race[1].emergency.victims, race[2].emergency.victims)
    assert.equal(8, race[1].month)
    assert.equal(3, race[1].day)
    assert.truthy(race[1].hospital ~= race[2].hospital)
    -- The first to save every patient gets the bonus, the second nothing.
    local h1, h2 = world.hospitals[race[1].hospital], world.hospitals[race[2].hospital]
    local e1, e2 = race[1].emergency, race[2].emergency
    e2.cured_emergency_patients = e2.victims - 1
    levels.raceEmergencyResolved(h2, e2) -- one lost: no bonus
    e1.cured_emergency_patients = e1.victims
    levels.raceEmergencyResolved(h1, e1)
    e2.cured_emergency_patients = e2.victims
    levels.raceEmergencyResolved(h2, e2) -- (too late anyway)
    assert.equal(10000, h1.money)
    assert.equal(20, h1.rep)
    assert.equal(0, h2.money)
    -- Told: the truce's end in March, a trick of the month from March, the
    -- job fair (soon, then open) in April and October.
    local texts = {}
    for _, t in ipairs(world.told) do texts[#texts + 1] = t.month .. ":" .. t.text end
    local all = table.concat(texts, "|")
    assert.truthy(all:find("3:truce over", 1, true))
    -- (Rat attacks are off unless the host allows them: no trick of the
    -- month for them.)
    assert.truthy(all:find("3:trick smear", 1, true))
    assert.truthy(all:find("9:trick headhunter", 1, true))
    assert.falsy(all:find("trick rats", 1, true))
    assert.truthy(all:find("3:fair soon", 1, true))
    assert.truthy(all:find("4:fair", 1, true))
    assert.truthy(all:find("10:fair", 1, true))
    assert.truthy(all:find("8:race 10000", 1, true))
  end)

  it("plays level 7 in co-op without the tricks' notices", function()
    local world = cutthroat_world(2, false)
    play(world, 120)
    for _, t in ipairs(world.told) do
      assert.falsy(t.text:find("trick", 1, true) or t.text:find("truce", 1, true))
    end
    assert.truthy(#world.emergencies > 0)
  end)

  it("rewards the first discovery of a breakthrough machine, not a stolen one", function()
    local world = cutthroat_world(2, true)
    local xray = {id = "x_ray", name = "X-ray"}
    TheApp.objects = {x_ray = xray}
    for _, h in ipairs(world.hospitals) do h.research.research_progress[xray] = {discovered = false} end
    play(world, 5)
    -- Hospital 2 steals it from hospital 1 the day hospital 1 discovers it.
    world.hospitals[1].research.research_progress[xray].discovered = true
    world.hospitals[2].research.research_progress[xray].discovered = true
    world.hospitals[2].mp_spied = {x_ray = true}
    play(world, 1)
    assert.equal(10000, world.hospitals[1].money)
    assert.equal(0, world.hospitals[2].money)
    play(world, 30)
    assert.equal(10000, world.hospitals[1].money) -- once only
    TheApp.objects = nil
  end)

  it("ranks the quarter by patients cured", function()
    local world = cutthroat_world(3, true)
    play(world, 1)
    world.hospitals[1].num_cured, world.hospitals[2].num_cured, world.hospitals[3].num_cured = 10, 25, 3
    play(world, 95) -- into April
    assert.equal(15, world.hospitals[2].rep)
    assert.equal(0, world.hospitals[1].rep)
    -- The next quarter counts from April.
    world.hospitals[1].num_cured = 40
    play(world, 92) -- into July
    assert.equal(15, world.hospitals[1].rep)
    assert.equal(15, world.hospitals[2].rep)
  end)

  it("gives level 8 its doctors and an earthquake every four months", function()
    local config = {}
    levels.apply(config, {objects = {}}, 8, 6)
    assert.equal(8, config.mp_level)
    assert.equal("everest", config.mp_events)
    -- (an entry with Month = m makes the lists from month m + 1 on)
    local staff = config.staff_levels
    local function entry(month)
      local found
      for i = 0, #staff do
        if staff[i].Month < month then found = staff[i] end
      end
      return found
    end
    -- Months 1 to 3: consultants (all but a junior now and then).
    for month = 1, 3 do
      assert.equal(1, entry(month).ConsRate)
      assert.truthy(entry(month).JrRate >= 5)
    end
    -- Months 4 to 12: some consultants still.
    for month = 4, 12 do assert.truthy(entry(month).ConsRate > 0) end
    -- Years 2 and 3: juniors only.
    for month = 13, 36 do
      assert.equal(1, entry(month).JrRate)
      assert.equal(0, entry(month).ConsRate)
    end
    -- From year 4: a mix again, for years.
    for month = 37, 120 do
      assert.truthy(entry(month).ConsRate > 0 and entry(month).JrRate > 1)
    end
    for i = 0, #staff do
      assert.truthy(staff[i].Doctors >= 5 and staff[i].Nurses >= 3)
      assert.truthy(staff[i].Receptionists >= 1 and staff[i].Handymen >= 1)
    end
    -- Twelve earthquakes, one in each four months of the first four years
    -- (Jan, 2026-11-21: every three months were too many), in March, July
    -- and November, never in a climbing season (April, October), a little
    -- stronger each year.
    local quakes = config.quake_control
    assert.equal(11, #quakes)
    for n = 0, 11 do
      assert.equal(4 * n + 3, quakes[n].StartMonth)
      assert.equal(quakes[n].StartMonth, quakes[n].EndMonth)
      local calendar = (quakes[n].StartMonth - 1) % 12 + 1
      assert.truthy(calendar ~= 4 and calendar ~= 10)
      assert.truthy(quakes[n].Severity >= 2 and quakes[n].Severity <= 6)
      if n >= 3 then assert.truthy(quakes[n].Severity >= quakes[n - 3].Severity) end
    end
  end)

  it("sends injured climbers to every hospital after each earthquake's main shock", function()
    local world = fake_world(6)
    world.map.level_config.mp_events = "everest"
    local came = {}
    function world:spawnPatient(hospital)
      came[hospital.index] = came[hospital.index] or {}
      came[hospital.index][self.day] = (came[hospital.index][self.day] or 0) + 1
    end
    _S.multiplayer_window.level_everest_avalanche = "avalanche %d"
    _S.multiplayer_window.level_everest_season = "season %d"
    _S.multiplayer_window.level_everest_university_warning = "university"
    -- An earthquake as Earthquake has it: planned for March, its warning
    -- from day 61, the main shock on days 85 and 86.
    world.earthquake = {active = false, start_month = 3, size = 4, warning_timer = 600}
    play(world, 60)
    world.earthquake.active = true
    play(world, 24)
    assert.same({}, came) -- (not for the warning)
    world.earthquake.warning_timer = 0
    play(world, 2)
    world.earthquake.active = false
    play(world, 30)
    -- 60 each (15 for each point of its size), over ten days from the main
    -- shock, the same for every hospital.
    for index = 1, 6 do
      local total, first, last = 0, nil, nil
      for day, n in pairs(came[index]) do
        total = total + n
        first, last = math.min(first or day, day), math.max(last or day, day)
      end
      assert.equal(60, total)
      assert.equal(85, first)
      assert.equal(94, last)
      assert.same(came[1], came[index])
    end
    local told = {}
    for _, t in ipairs(world.told) do told[#told + 1] = t.text end
    assert.same({"avalanche 60"}, told)
  end)

  it("brings the climbing seasons back once the earthquakes are over", function()
    local world = fake_world(6)
    world.map.level_config.mp_events = "everest"
    local came = {}
    function world:spawnPatient(hospital)
      local month = self.game_date:monthOfGame()
      came[month] = came[month] or {}
      came[month][hospital.index] = (came[month][hospital.index] or 0) + 1
    end
    _S.multiplayer_window.level_everest_season = "season %d"
    _S.multiplayer_window.level_everest_university_warning = "university"
    _S.multiplayer_window.level_everest_juniors_only = "juniors"
    _S.multiplayer_window.level_everest_doctors_back = "doctors"
    play(world, 365 * 4 + 125) -- (into May of the fifth year)
    -- No season while there are earthquakes (the first four years), then
    -- about a hundred climbers each April and October.
    for month = 1, 51 do assert.is_nil(came[month], "climbers in month " .. month) end
    local n = came[52][1]
    assert.truthy(n >= 90 and n <= 110, "April of the fifth year: " .. n)
    for index = 2, 6 do assert.equal(n, came[52][index]) end
    -- Told: the season, the university's fall (month 9, by the 15th), the
    -- juniors (month 13) and the new university (month 37).
    local told = {}
    for _, t in ipairs(world.told) do
      local key = t.text:match("^season") and "season" or t.text
      told[key] = told[key] or {}
      table.insert(told[key], t.month)
    end
    assert.same({52}, told.season)
    assert.same({9}, told.university)
    assert.same({13}, told.juniors)
    assert.same({37}, told.doctors)
  end)

  it("does nothing on the other levels", function()
    local world = fake_world(2)
    world.map.level_config.mp_events = nil
    play(world, 365 * 2)
    assert.equal(0, #world.emergencies + #world.epidemics + #world.rats)
  end)

  describe("two teams", function()
    -- The hospitals of the 4 player map 41: 1 and 2 at the top, 3 and 4
    -- below them (camera tiles).
    local MAP41 = {{55, 62}, {71, 62}, {56, 72}, {72, 72}}

    it("seats team mates next to each other", function()
      -- Peers 1 and 2 against 3 and 4: 1 and 3 are neighbours, 2 and 4.
      local seats = levels.teamSeats({1, 2, 3, 4}, {[1] = 1, [2] = 1, [3] = 2, [4] = 2}, MAP41)
      assert.same({[1] = 1, [2] = 3, [3] = 2, [4] = 4}, seats)
      -- Whoever is on which team.
      seats = levels.teamSeats({1, 2, 3, 4}, {[1] = 2, [2] = 1, [3] = 1, [4] = 2}, MAP41)
      assert.same({[2] = 1, [3] = 3, [1] = 2, [4] = 4}, seats)
    end)

    it("gives a pair against one the two closest hospitals", function()
      -- Map 30: hospital 1 far left, 2 bottom middle, 3 far right.
      local map30 = {{21, 42}, {56, 81}, {102, 35}}
      local seats = levels.teamSeats({1, 2, 3}, {[1] = 2, [2] = 1, [3] = 1}, map30)
      assert.same({[2] = 1, [3] = 2, [1] = 3}, seats)
      -- The one alone on team 1.
      seats = levels.teamSeats({1, 2, 3}, {[1] = 1, [2] = 2, [3] = 2}, map30)
      assert.same({[1] = 3, [2] = 1, [3] = 2}, seats)
    end)

    it("seats teams in a level's own hospitals when they fit", function()
      -- (SPECIALISTS was a race of two teams of three on Everest's six, the
      -- north row (1, 5, 3) against the south row (4, 6, 2); it is co-op on
      -- one set now, {1, 2, 3}, but the seats still take a level's sets.)
      assert.same({{1, 2, 3}}, levels.LEVELS[11].team_hospitals)
      local fixed = {{1, 5, 3}, {4, 6, 2}}
      local seats = levels.teamSeats({1, 2, 3, 4, 5, 6},
          {[1] = 2, [2] = 1, [3] = 2, [4] = 1, [5] = 1, [6] = 2}, nil, fixed)
      assert.same({[2] = 1, [4] = 5, [5] = 3, [1] = 4, [3] = 6, [6] = 2}, seats)
      -- Teams that do not fit the sets: seated as on any level.
      seats = levels.teamSeats({1, 2, 3, 4}, {[1] = 1, [2] = 1, [3] = 2, [4] = 2}, MAP41, fixed)
      assert.same({[1] = 1, [2] = 3, [3] = 2, [4] = 4}, seats)
    end)

    it("seats three teams, each team's members together", function()
      -- Map 41 again: team 1 (peers 1, 4) on one side, teams 2 and 3 alone.
      local seats = levels.teamSeats({1, 2, 3, 4}, {[1] = 1, [2] = 2, [3] = 3, [4] = 1}, MAP41)
      assert.same({[1] = 1, [4] = 3, [2] = 2, [3] = 4}, seats)
    end)

    it("seats by team in hospital order without the map", function()
      local seats = levels.teamSeats({2, 3, 5}, {[2] = 2, [3] = 1, [5] = 2})
      assert.same({[3] = 1, [2] = 2, [5] = 3}, seats)
    end)

    it("reads where the hospitals are from the map file", function()
      local data = {string.char(4)}
      for _ = 2, 163876 do data[#data + 1] = "\0" end
      -- y * 128 + x, low byte first
      for _, tile in ipairs(MAP41) do
        local index = tile[2] * 128 + tile[1]
        data[#data + 1] = string.char(index % 256, math.floor(index / 256))
      end
      local read
      local app = {level_dir = "/levels/"}
      function app:readDataFile(dir, file) read = dir .. ":" .. file return table.concat(data) end
      assert.same(MAP41, levels.hospitalTiles(app, 4, 2))
      assert.equal("Levels:LEVEL.L41", read)
      -- Level 7 with four players: its own map.
      levels.hospitalTiles(app, 4, 7)
      assert.equal("Levels:/levels/cutthroat4.map", read)
      -- Players 5 to 8 (a map for 8): their camera tiles after the heliports.
      for _ = 1, 8 do data[#data + 1] = " " end
      local extra = {{39, 39}, {82, 35}, {48, 98}, {78, 98}}
      for _, tile in ipairs(extra) do
        local index = tile[2] * 128 + tile[1]
        data[#data + 1] = string.char(index % 256, math.floor(index / 256))
      end
      local tiles = levels.hospitalTiles(app, 7, 9)
      assert.equal("Levels:/levels/teamtown8.map", read)
      assert.same({MAP41[1], MAP41[2], MAP41[3], MAP41[4], extra[1], extra[2], extra[3]}, tiles)
      -- (A file that cannot be read: none.)
      function app:readDataFile() error("missing") end
      assert.is_nil(levels.hospitalTiles(app, 4, 2))
    end)
  end)
end)


-- SPECIALISTS: a ninth plot for Body, made as the original map loads
-- (Jan, 2026-12-16; levels.MAP_PATCHES.specialists_body_plot).
describe("The SPECIALISTS map patch", function()
  local W = 128
  local PLOTS = 34 + W * W * 8
  -- A map with only what the patch checks for: Body's wing (plot 2) with
  -- its east wall on tile 70, 80 and the road through the garden at 77, 71.
  local function fake_map()
    local bytes = {}
    for i = 1, 163948 do bytes[i] = 0 end
    local function tile(x, y) return 34 + (y * W + x) * 8 end
    local function plot(x, y, p) bytes[PLOTS + 2 * (y * W + x) + 1] = p end
    for y = 75, 86 do
      plot(69, y, 2)
      plot(70, y, 2)
      bytes[tile(69, y) + 6] = 16
      bytes[tile(70, y) + 5] = 113
    end
    bytes[tile(77, 71) + 3] = 4
    local parts = {}
    for i = 1, #bytes, 4096 do
      parts[#parts + 1] = string.char((table.unpack or unpack)(bytes, i, math.min(i + 4095, #bytes)))
    end
    return table.concat(parts)
  end
  local function tile_of(data, x, y)
    local at = 34 + (y * W + x) * 8
    return {data:byte(at + 1, at + 8)}
  end
  local function plot_of(data, x, y)
    local lo, hi = data:byte(PLOTS + 2 * (y * W + x) + 1, PLOTS + 2 * (y * W + x) + 2)
    return lo + 256 * hi
  end
  local def
  for _, d in ipairs(levels.LEVELS) do
    if d.name == "SPECIALISTS" then def = d end
  end

  it("adds plot 12 beside Body's wing, which only Body touches", function()
    local data = fake_map()
    local out, patched = levels.patchMap(def, data)
    assert.is_true(patched)
    assert.equal(#data, #out)
    local count = 0
    for y = 0, W - 1 do
      for x = 0, W - 1 do
        if plot_of(out, x, y) == 12 then count = count + 1 end
      end
    end
    assert.equal(238, count) -- 13 x 15 floor, the walls' outside, the paved strip
    -- The floor: hospital, walkable, buildable; no wall towards Body (the
    -- game puts a dividing wall there while the owners differ).
    assert.same({0, 0, 17, 0, 0, 0, 0, 0}, tile_of(out, 70, 80))
    assert.equal(12, plot_of(out, 70, 80))
    assert.same({0, 0, 17, 120, 121, 0, 48, 0}, tile_of(out, 70, 72)) -- the corner
    assert.equal(16, tile_of(out, 82, 80)[6]) -- by the east wall
    assert.equal(0, tile_of(out, 69, 80)[6]) -- Body's side of the old wall
    assert.equal(2, plot_of(out, 69, 80))
    -- Walls: east and south on the outside tiles, all the plot's.
    assert.equal(113, tile_of(out, 83, 72)[5])
    assert.equal(12, plot_of(out, 83, 80))
    assert.equal(112, tile_of(out, 70, 87)[4])
    assert.equal(0, plot_of(out, 84, 80)) -- (a strip of grass towards Lab)
    -- The garden road's mouth is kerb now: not walkable.
    assert.equal(10, tile_of(out, 77, 70)[3])
    assert.equal(1, tile_of(out, 77, 70)[6] % 2)
  end)

  it("leaves any other map alone, and changes nothing twice", function()
    local data = fake_map()
    -- Not the map's size; the garden road not there (another map for three).
    local short = data:sub(1, 1000)
    assert.equal(short, (levels.patchMap(def, short)))
    local road = 34 + (71 * W + 77) * 8 + 3
    local other = data:sub(1, road - 1) .. "\0" .. data:sub(road + 1)
    local same, patched = levels.patchMap(def, other)
    assert.is_false(patched)
    assert.equal(other, same)
    -- Patched once only; a level without a patch keeps its map.
    local out = levels.patchMap(def, data)
    local again
    again, patched = levels.patchMap(def, out)
    assert.is_false(patched)
    assert.equal(out, again)
    assert.is_false(select(2, levels.patchMap({name = "x"}, data)))
  end)
end)
