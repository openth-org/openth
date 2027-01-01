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
require("utility")
require("persistance")

-- (Loaded as in world_spec.lua.)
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
local triage = require("mp_triage")

describe("Multiplayer co-op turns", function()
  local function world(players, plan)
    local hospitals = {}
    for i = 1, players do hospitals[i] = {player_index = i} end
    local w = setmetatable({mp_coop = {players = players}, hospitals = hospitals, mp_triage = plan},
        {__index = World})
    for _, h in ipairs(hospitals) do h.world = w end
    return w
  end

  it("gives every hospital its turn in order", function()
    local w = world(3)
    local got = {}
    for i = 1, 4 do got[i] = w:_coopTurn("emergency").player_index end
    assert.same({1, 2, 3, 1}, got)
  end)

  it("gives the TRIAGE front hospital no emergency: the back hospitals take turns", function()
    local w = world(3, {front = 1, players = 3, owners = {}})
    local skip = function(h) return not triage.mayHaveEmergency(h) end
    local got = {}
    for i = 1, 4 do got[i] = w:_coopTurn("emergency", skip).player_index end
    assert.same({2, 3, 2, 3}, got)
    assert.is_false(triage.mayHaveEmergency(w.hospitals[1]))
    assert.is_true(triage.mayHaveEmergency(w.hospitals[2]))
  end)
end)
