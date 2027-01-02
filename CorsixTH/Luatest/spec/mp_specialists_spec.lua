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
local specialists = require("mp_specialists")

describe("Multiplayer SPECIALISTS", function()
  local saved_app, saved_s
  -- Four rooms that need research (costs 300, 100, 200, 400; the theatre's
  -- two machines together), one with nothing to research, one the level has
  -- not got at all.
  local function object(id, thob, category)
    return {id = id, thob = thob, research_category = category}
  end
  local OBJECTS = {
    object("couch", 1, "cure"), object("table", 2, "cure"), object("screen", 3, "cure"),
    object("scanner", 4, "diagnosis"), object("inflator", 5, "cure"), object("desk", 6, nil),
    object("vat", 7, "cure"),
  }
  for _, o in ipairs(OBJECTS) do OBJECTS[o.id] = o end
  local ROOMS = {
    {id = "psych", objects_needed = {couch = 1, desk = 1}},
    {id = "theatre", objects_needed = {table = 1, screen = 1}},
    {id = "scanner", objects_needed = {scanner = 1}},
    {id = "inflation", objects_needed = {inflator = 1}},
    {id = "gp", objects_needed = {desk = 1}},
    {id = "jelly", objects_needed = {vat = 1}},
  }
  local CONFIG = {objects = {
    [1] = {AvailableForLevel = 1, StartAvail = 0, RschReqd = 300},
    [2] = {AvailableForLevel = 1, StartAvail = 0, RschReqd = 150},
    [3] = {AvailableForLevel = 1, StartAvail = 0, RschReqd = 250},
    [4] = {AvailableForLevel = 1, StartAvail = 0, RschReqd = 100},
    [5] = {AvailableForLevel = 1, StartAvail = 0, RschReqd = 200},
    [6] = {AvailableForLevel = 1, StartAvail = 1},
    [7] = {AvailableForLevel = 0, StartAvail = 0, RschReqd = 50},
  }, expertise = {}}

  before_each(function()
    saved_app, saved_s = rawget(_G, "TheApp"), rawget(_G, "_S")
    _G.TheApp = {objects = OBJECTS, rooms = ROOMS}
    _G._S = {multiplayer_window = {}}
  end)
  after_each(function()
    _G.TheApp, _G._S = saved_app, saved_s
  end)

  it("deals the rooms that need research over the roles, cheapest first", function()
    local items, rooms = specialists.dealResearch(CONFIG)
    -- scanner 100, inflation 200, psych 300, theatre 400: Mind, Body, Lab, Mind.
    assert.same({mind = {"scanner", "theatre"}, body = {"inflation"}, lab = {"psych"}}, rooms)
    assert.same({[4] = "mind", [5] = "body", [1] = "lab", [2] = "mind", [3] = "mind"}, items)
  end)

  it("lets only Body build a Nursery", function()
    local config = {objects = CONFIG.objects, expertise = {}}
    specialists.configure(config, {team_hospitals = {{1, 2, 3}}})
    local world = {mp_coop = {players = 3}, map = {level_config = config}, available_rooms = {nursery = {}}}
    for index = 1, 3 do
      local hospital = {player_index = index, world = world,
          room_discoveries = {nursery = {is_discovered = true}, gp = {is_discovered = true}}}
      specialists.limitRooms(hospital)
      assert.equal(index == 2, hospital.room_discoveries.nursery.is_discovered)
      assert.equal(index ~= 2, hospital.room_discoveries.nursery.mp_forbidden == true)
      assert.is_true(hospital.room_discoveries.gp.is_discovered)
      if index ~= 2 then assert.is_true(specialists.othersRoom(hospital, "nursery")) end
    end
    config.mp_specialists = nil -- (any other level)
    local hospital = {player_index = 1, world = world, room_discoveries = {nursery = {is_discovered = true}}}
    specialists.limitRooms(hospital)
    assert.is_true(hospital.room_discoveries.nursery.is_discovered)
  end)

  it("gives each team's hospitals the roles in order", function()
    local config = {objects = CONFIG.objects, expertise = {}}
    specialists.configure(config, {team_hospitals = {{1, 2, 3}}})
    assert.same({[1] = "mind", [2] = "body", [3] = "lab"}, config.mp_specialists.roles)
    -- (Several teams, as the level was at first: each team's in order.)
    config = {objects = CONFIG.objects, expertise = {}}
    specialists.configure(config, {team_hospitals = {{1, 5, 3}, {4, 6, 2}}})
    assert.same({[1] = "mind", [5] = "body", [3] = "lab", [4] = "mind", [6] = "body", [2] = "lab"},
        config.mp_specialists.roles)
  end)

  local function world_with(spec)
    local world = {mp_coop = {players = 6}, map = {level_config = {mp_specialists = spec,
        gbv = {SalaryAdd = {[5] = 30, [6] = 40, [8] = 50}}}}}
    world.getHospitalIndex = function() return 1 end
    return world
  end

  it("lets a hospital discover only its own role's objects, and the others' nothing", function()
    local items = specialists.dealResearch(CONFIG)
    local world = world_with({roles = {[1] = "mind", [2] = "lab"}, items = items})
    local mind = {world = world, player_index = 1}
    local lab = {world = world, player_index = 2}
    assert.is_true(specialists.mayDiscover(mind, OBJECTS.scanner))
    assert.is_false(specialists.mayDiscover(mind, OBJECTS.couch))
    assert.is_true(specialists.mayDiscover(lab, OBJECTS.couch))
    assert.is_false(specialists.mayDiscover(lab, OBJECTS.table))
    -- (Objects of no role, and every level but this one: anybody.)
    assert.is_true(specialists.mayDiscover(lab, OBJECTS.desk))
    local plain = {world = {mp_coop = {}, map = {level_config = {}}}, player_index = 1}
    assert.is_true(specialists.mayDiscover(plain, OBJECTS.couch))
  end)

  it("takes the other roles' specialties off a hospital's hiring list, and their pay", function()
    local world = world_with({roles = {[1] = "mind", [2] = "body"}, items = {}})
    local function doctor()
      return {humanoid_class = "Doctor", is_psychiatrist = 1, is_surgeon = 1, is_researcher = 0, wage = 200}
    end
    local d = doctor()
    specialists.filterProfile(world, 1, d)
    assert.same({1, 0, 0, 170}, {d.is_psychiatrist, d.is_surgeon, d.is_researcher, d.wage})
    d = doctor()
    specialists.filterProfile(world, 2, d)
    assert.same({0, 1, 0, 160}, {d.is_psychiatrist, d.is_surgeon, d.is_researcher, d.wage})
    -- (A nurse, and a hospital with no role, as they are.)
    local nurse = {humanoid_class = "Nurse", wage = 100}
    specialists.filterProfile(world, 1, nurse)
    assert.equal(100, nurse.wage)
    d = doctor()
    specialists.filterProfile(world, 3, d)
    assert.equal(200, d.wage)
  end)

  it("knows who may hire which specialist, and which team mate hires one", function()
    local world = world_with({roles = {[1] = "mind", [2] = "body", [3] = "lab"}, items = {}})
    world.hospitals = {{player_index = 1}, {player_index = 2}, {player_index = 3}, {player_index = 4}}
    for i, h in ipairs(world.hospitals) do h.world = world; h.index = i end
    world.mpTeam = function(_, h) return h.index == 4 and 2 or 1 end
    local mind, body, lab = world.hospitals[1], world.hospitals[2], world.hospitals[3]
    assert.is_true(specialists.mayHire(world, mind, "Psychiatrist"))
    assert.is_false(specialists.mayHire(world, mind, "Researcher"))
    assert.is_false(specialists.mayHire(world, body, "Researcher"))
    assert.is_true(specialists.mayHire(world, lab, "Researcher"))
    -- (Other staff, and a hospital with no role: no rule.)
    assert.is_nil(specialists.mayHire(world, mind, "Nurse"))
    assert.is_nil(specialists.mayHire(world, world.hospitals[4], "Surgeon"))
    assert.equal(3, specialists.hirerOf(world, mind, "Researcher"))
    assert.equal(2, specialists.hirerOf(world, lab, "Surgeon"))
    assert.equal(1, specialists.hirerOf(world, body, "Psychiatrist"))
    -- (Not itself, nobody of another team, nothing outside SPECIALISTS.)
    assert.is_nil(specialists.hirerOf(world, lab, "Researcher"))
    assert.is_nil(specialists.hirerOf(world, world.hospitals[4], "Surgeon"))
    assert.is_nil(specialists.hirerOf(world, mind, "Nurse"))
    local plain = {mp_coop = {}, map = {level_config = {}}}
    assert.is_nil(specialists.hirerOf(plain, mind, "Researcher"))
  end)

  it("tells every player their role and team once, as the adviser's messages", function()
    local S = _S.multiplayer_window
    S.specialists_role_mind, S.specialists_role_body, S.specialists_role_lab = "Mind", "Body", "Lab"
    S.specialists_your_role, S.specialists_team = "You: %s; rooms: %s", "Team: %s"
    local said = {}
    local world = world_with({roles = {[1] = "mind", [2] = "body", [3] = "lab"},
        items = {}, rooms = {mind = {"scanner"}, body = {}, lab = {"psych"}}})
    world.mp_coop.players = 3
    world.available_rooms = {scanner = {name = "Scanner"}, psych = {name = "Psychiatry"}}
    world.hospitals = {}
    for i = 1, 3 do
      world.hospitals[i] = {name = "H" .. i, giveAdvice = function(_, msgs)
        assert.equal("table", type(msgs[1]))
        said[#said + 1] = i .. " " .. msgs[1].text
      end}
    end
    world.mpTeam = function(_, h) return h == world.hospitals[3] and 2 or 1 end
    specialists.onEndDay(world)
    specialists.onEndDay(world)
    assert.same({"1 You: Mind; rooms: Scanner", "1 Team: H2: Body", "2 You: Body; rooms: -",
        "2 Team: H1: Mind", "3 You: Lab; rooms: Psychiatry"}, said)
  end)

  it("wants three hospitals, all on one side (co-op)", function()
    _S.multiplayer_window.specialists_need_teams = "need co-op"
    local players = {}
    for peer = 1, 3 do players[peer] = {colour = tostring(peer), team = "1"} end
    assert.is_nil(specialists.lobbyProblem(players))
    -- A bot's place, an assistant (same colour): still three hospitals.
    players[4] = {colour = "2", team = "1"}
    assert.is_nil(specialists.lobbyProblem(players))
    -- A race: one on another team.
    players[3].team = "2"
    assert.equal("need co-op", specialists.lobbyProblem(players))
    players[3].team = "1"
    -- Two hospitals, or four.
    players[3].colour = "1"
    assert.equal("need co-op", specialists.lobbyProblem(players))
    players[3].colour, players[4].colour = "3", "4"
    assert.equal("need co-op", specialists.lobbyProblem(players))
  end)
end)
