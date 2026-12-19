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
local builder = require("mp_room_builder")

describe("Multiplayer room builder", function()
  it("keeps the queues' standing places out of an area being cleared", function()
    local flags, cleared = {}, 0
    local world = {
      map = {th = {setCellFlags = function(_, x, y, f) flags[x .. "," .. y] = f.avoidTile end}},
      entities = {},
      clearCaches = function() cleared = cleared + 1 end,
    }
    builder.clearArea(world, 3, 4, 2, 2)
    assert.same({["3,4"] = true, ["4,4"] = true, ["3,5"] = true, ["4,5"] = true}, flags)
    -- (Standing places are cached: chosen again, they avoid those tiles.)
    assert.equal(1, cleared)
    builder.releaseArea(world, 3, 4, 2, 2)
    assert.is_false(flags["3,4"])
  end)
end)
