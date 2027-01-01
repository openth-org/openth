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

-- Confirming a room's outline checks that nobody gets cut off, with the
-- outline's tiles blocked for a moment. A tile an object already blocked (a
-- team mate's, put there while this player drew) stays blocked: made
-- passable, it was so in this player's game only, a desync (eu2 2026-12-23).
describe("The room outline's reachability check", function()
  setup(function()
    require("corsixth")
    require("class_test_base")
    require("TH")
    require("utility")
    require("window")
    require("dialogs/place_objects")
    require("dialogs/edit_room")
  end)

  local function editor(reachable, blocking, seen)
    local cells = {}
    for y = 1, 6 do for x = 1, 6 do cells[y * 10 + x] = {passable = true} end end
    cells[3 * 10 + 4].passable = false -- (the plant)
    local th = {
      getCellFlags = function(_, x, y, flags)
        flags = flags or {}
        flags.passable = cells[y * 10 + x].passable
        return flags
      end,
      setCellFlags = function(_, x, y, flags) cells[y * 10 + x].passable = flags.passable end,
    }
    return {
      ui = {app = {map = {th = th}, config = {blocking_off_areas = blocking or 1}}},
      blueprint_rect = {x = 2, y = 2, w = 4, h = 3},
      _setCellFlagsOnBlueprint = UIEditRoom._setCellFlagsOnBlueprint,
      checkReachability = function()
        for y = 2, 4 do for x = 2, 5 do seen[#seen + 1] = cells[y * 10 + x].passable end end
        return reachable
      end,
    }, cells
  end

  for _, reachable in ipairs({true, false}) do
    it("leaves every tile as it was, reachable " .. tostring(reachable), function()
      local seen = {}
      local dlg, cells = editor(reachable, 1, seen)
      assert.equal(reachable, UIEditRoom._checkCanBuildRoomHere(dlg))
      -- All of the outline was blocked during the check.
      assert.equal(12, #seen)
      for _, passable in ipairs(seen) do assert.is_false(passable) end
      for key, cell in pairs(cells) do assert.equal(key ~= 34, cell.passable) end
    end)
  end
end)
