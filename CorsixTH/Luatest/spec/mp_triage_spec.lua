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

  --! A world of `players` hospitals in a TRIAGE game.
  local function world_of(players)
    local world = {mp_coop = {players = players}, hospitals = {}, available_rooms = ROOMS}
    world.mp_triage = {front = 1, players = players, owners = triage.deal(ROOMS, DISEASES, players)}
    for i = 1, players do
      world.hospitals[i] = {player_index = i, world = world, room_discoveries = {}}
      for _, r in ipairs(ROOMS) do world.hospitals[i].room_discoveries[r.id] = {room = r, is_discovered = true} end
    end
    function world.mpMayTrade(_, a, b) return a ~= b end
    return world
  end

  before_each(function()
    saved_app, saved_s = rawget(_G, "TheApp"), rawget(_G, "_S")
    _G.TheApp = {rooms = ROOMS}
    _G._S = {multiplayer_window = {triage_need_players = "need 3 or 4"}}
  end)
  after_each(function()
    _G.TheApp, _G._S = saved_app, saved_s
  end)

  it("deals the treatment rooms to the back hospitals, most used first, to and fro", function()
    -- Pharmacy (5), psych (3), inflation (2), surgery (2), fracture (1):
    -- 2, 3, 4, then back 4, 3.
    assert.same({pharmacy = 2, psych = 3, inflation = 4, operating_theatre = 4, ward = 4,
        fracture_clinic = 3}, triage.deal(ROOMS, DISEASES, 4))
    -- Three hospitals: 2, 3, then 3, 2, then 2.
    assert.same({pharmacy = 2, psych = 3, inflation = 3, operating_theatre = 2, ward = 2,
        fracture_clinic = 2}, triage.deal(ROOMS, DISEASES, 3))
  end)

  it("lets the front hospital build diagnosis rooms only, a back one its own treatment rooms", function()
    local world = world_of(4)
    assert.is_true(triage.mayBuild(world, 1, "gp"))
    assert.is_true(triage.mayBuild(world, 1, "x_ray"))
    assert.is_true(triage.mayBuild(world, 1, "ward")) -- (for diagnosis)
    assert.is_true(triage.mayBuild(world, 1, "staff_room"))
    assert.is_false(triage.mayBuild(world, 1, "pharmacy"))
    assert.is_true(triage.mayBuild(world, 2, "pharmacy"))
    assert.is_true(triage.mayBuild(world, 2, "gp"))
    assert.is_false(triage.mayBuild(world, 2, "x_ray"))
    assert.is_false(triage.mayBuild(world, 2, "psych"))
    assert.is_true(triage.mayBuild(world, 4, "ward"))
    assert.is_false(triage.mayBuild(world, 3, "ward"))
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

  it("sends a diagnosed patient to the hospital that cures him, an undiagnosed one to the front", function()
    local world = world_of(4)
    local h = world.hospitals
    local function patient(at, diagnosed)
      return {hospital = h[at], diagnosed = diagnosed}
    end
    assert.equal(2, triage.destination(world, patient(1, true), "pharmacy"))
    assert.equal(4, triage.destination(world, patient(1, true), "ward"))
    assert.equal(3, triage.destination(world, patient(2, true), "psych"))
    assert.is_nil(triage.destination(world, patient(2, true), "pharmacy")) -- (cured here)
    assert.equal(1, triage.destination(world, patient(2, false), "x_ray"))
    assert.is_nil(triage.destination(world, patient(2, false), "gp"))
    assert.is_nil(triage.destination(world, patient(1, false), "x_ray"))
    -- Not when already on the way, or going home.
    local p = patient(1, true)
    p.mp_in_transit = {}
    assert.is_nil(triage.destination(world, p, "pharmacy"))
    -- With three hospitals nothing goes to a fourth.
    world = world_of(3)
    assert.equal(2, triage.destination(world, {hospital = world.hospitals[1], diagnosed = true}, "ward"))
  end)

  it("counts patients cured and the cure rate for the whole team", function()
    local world = world_of(3)
    local h = world.hospitals
    h[1].num_cured, h[1].num_deaths, h[1].not_cured = 0, 0, 10
    h[2].num_cured, h[2].num_deaths, h[2].not_cured = 30, 5, 5
    h[3].num_cured, h[3].num_deaths, h[3].not_cured = 30, 0, 0
    assert.equal(60, triage.teamAttribute(world, "num_cured"))
    assert.equal(75, triage.teamAttribute(world, "percentage_cured"))
    assert.is_nil(triage.teamAttribute(world, "reputation"))
    assert.is_nil(triage.teamAttribute({mp_coop = {players = 3}}, "num_cured"))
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

  it("needs three or four hospitals in co-op", function()
    local function players(...)
      local list = {}
      for i, spec in ipairs({...}) do list[i] = {colour = spec[1], team = spec[2]} end
      return list
    end
    assert.is_nil(triage.lobbyProblem(players({1, 1}, {2, 1}, {3, 1})))
    assert.is_nil(triage.lobbyProblem(players({1, 1}, {2, 1}, {3, 1}, {4, 1}, {4, 1})))
    assert.equal("need 3 or 4", triage.lobbyProblem(players({1, 1}, {2, 1})))
    assert.equal("need 3 or 4", triage.lobbyProblem(players({1, 1}, {2, 1}, {3, 2})))
    assert.equal("need 3 or 4", triage.lobbyProblem(players({1, 1}, {2, 1}, {3, 1}, {4, 1}, {5, 1})))
  end)
end)
