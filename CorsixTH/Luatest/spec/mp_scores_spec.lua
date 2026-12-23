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

-- The multiplayer scores (mp_scores.lua): the level's goals as one number.
require("corsixth")
require("class_test_base")
local scores = require("mp_scores")

describe("Multiplayer scores", function()
  -- A level with one win group: reputation 600 (from 500), money $50000
  -- (from $40000), 100 patients cured.
  local function world_of(hospitals, groups)
    local ends = {
      win_goals = groups or {{
        reputation = {win_value = 600, max_min = 1, start = 500},
        balance = {win_value = 50000, max_min = 1, start = 40000},
        num_cured = {win_value = 100, max_min = 1, start = 0},
      }},
      getAttribute = function(_, h, name) return h[name] end,
      goalAttribute = function(_, h, name) return name == "balance" and h.balance - h.loan or h[name] end,
    }
    return {hospitals = hospitals, mp_coop = {players = #hospitals}, endconditions = ends}
  end
  local function hosp(name, reputation, balance, cured)
    return {name = name, reputation = reputation, balance = balance, num_cured = cured, loan = 0}
  end

  it("is each goal's way from the start, out of 1000", function()
    local a = hosp("A", 550, 45000, 25) -- 1/2, 1/2, 1/4
    local world = world_of({a})
    assert.equal(417, scores.score(world, a))
    a.reputation, a.balance, a.num_cured = 700, 60000, 100
    assert.equal(1000, scores.score(world, a))
    -- Below the start: nothing, not less.
    a.reputation, a.balance, a.num_cured = 300, 20000, 0
    assert.equal(0, scores.score(world, a))
  end)

  it("keeps the full score for a win only: a loan still open", function()
    local a = hosp("A", 700, 60000, 100)
    a.balance, a.loan = 70000, 10000
    assert.equal(999, scores.score(world_of({a}), a))
  end)

  it("does not grow with borrowed money (Argus, 2026-12-23)", function()
    local a = hosp("A", 550, 45000, 25)
    local before = scores.score(world_of({a}), a)
    a.balance, a.loan = 45000 + 20000, 20000
    assert.equal(before, scores.score(world_of({a}), a))
  end)

  it("takes the best win group and at-most goals", function()
    local a = hosp("A", 500, 40000, 0)
    a.percentage_killed = 20
    local world = world_of({a}, {
      {num_cured = {win_value = 100, max_min = 1, start = 0}},
      {percentage_killed = {win_value = 10, max_min = 0, start = 0}},
    })
    assert.equal(500, scores.score(world, a))
    a.percentage_killed = 5
    assert.equal(1000, scores.score(world, a))
  end)

  it("has nothing to score without goals", function()
    local a = hosp("A", 500, 40000, 0)
    local world = world_of({a}, {})
    assert.is_false(scores.available(world))
    assert.is_nil(scores.score(world, a))
    assert.same({}, scores.standings(world))
    assert.is_false(scores.available({hospitals = {a}, endconditions = world.endconditions}))
  end)

  it("ranks by score, a race's places first and those out of it last", function()
    local a, b, c, d = hosp("A", 550, 40000, 0), hosp("B", 600, 50000, 50), hosp("C", 500, 40000, 0),
        hosp("D", 520, 41000, 10)
    local world = world_of({a, b, c, d})
    local function order()
      local names = {}
      for _, row in ipairs(scores.standings(world)) do names[#names + 1] = row.hospital.name .. row.score end
      return table.concat(names, " ")
    end
    assert.equal("B833 A167 D133 C0", order())
    -- C reached the goals first (and lets them slip while watching), A is out.
    c.mp_place, c.mp_place_how = 1, "won"
    a.mp_place, a.mp_place_how = 4, "out"
    assert.equal("C1000 B833 D133 A167", order())
    -- The race is over: D took the place left.
    b.mp_place, b.mp_place_how = 2, "won"
    d.mp_place, d.mp_place_how = 3, "last"
    assert.equal("C1000 B1000 D133 A167", order())
    assert.is_true(scores.standings(world)[4].out)
    -- Equal scores: hospital order, the same on every screen.
    local e, f = hosp("E", 500, 40000, 0), hosp("F", 500, 40000, 0)
    world = world_of({e, f})
    assert.equal("E0 F0", order())
  end)

  it("ranks a race of teams by the team's place", function()
    local a, b, c = hosp("A", 500, 40000, 0), hosp("B", 600, 50000, 50), hosp("C", 550, 40000, 0)
    local world = world_of({a, b, c})
    world.mp_coop.teams = {2, 1, 2}
    world.mpTeam = function(self, h)
      for i, x in ipairs(self.hospitals) do if x == h then return self.mp_coop.teams[i] end end
    end
    world.mp_team_places = {[2] = {place = 1, how = "won"}}
    local rows = scores.standings(world)
    assert.same({"A", "C", "B"}, {rows[1].hospital.name, rows[2].hospital.name, rows[3].hospital.name})
    assert.same({1000, 1000, 833}, {rows[1].score, rows[2].score, rows[3].score})
  end)

  it("is the player's own switch, off unless switched on", function()
    assert.is_false(scores.boardOn({config = {}}))
    assert.is_true(scores.boardOn({config = {multiplayer_scoreboard = true}}))
    assert.is_false(scores.boardOn(nil))
  end)
end)
