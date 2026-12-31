--[[ Copyright (c) 2026 Jan Bakalar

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

require("class_test_base")
require("corsixth")
require("utility")

require("humanoid_action")
require("entity")
require("entities.humanoid")
require("entities.humanoids.staff")
require("entities.humanoids.staff.handyman")

local Handyman = _G["Handyman"]

-- The meander's start handler on a humanoid whose queue works like the real
-- one: finishing an action starts the next, a meander by this handler.
describe("A handyman with no task and nowhere to walk", function()
  local meander_start = require("humanoid_actions.meander")
  local saved = {}

  before_each(function()
    saved.IdleAction = _G.IdleAction
    _G.IdleAction = setmetatable({}, {__call = function()
      local idle = {name = "idle"}
      function idle.setCount(self, n) self.count = n return self end
      return idle
    end})
  end)

  after_each(function()
    _G.IdleAction = saved.IdleAction
  end)

  local function stuck_handyman()
    local starts = 0
    local man = setmetatable({tile_x = 5, tile_y = 5, parcelNr = 1, last_room = nil}, {__index = Handyman})
    man.world = {pathfinder = {findIdleTile = function(_, x, y) return x, y end}}
    man.action_queue = {{name = "meander"}}
    function man.getRoom() return nil end
    function man.isIdle() return true end
    function man.getCurrentAction(self) return self.action_queue[1] end
    -- As Handyman:doMeandering does when he is not meandering yet: one more.
    function man.searchForHandymanTask(self)
      local q = self.action_queue
      if not (#q >= 2 and (q[1].name == "idle" or q[1].name == "walk") and q[2].name == "meander") then
        q[#q + 1] = {name = "meander"}
      end
      return false
    end
    function man.queueAction(self, action, pos)
      if pos then table.insert(self.action_queue, pos + 1, action) else self.action_queue[#self.action_queue + 1] = action end
    end
    function man.finishAction(self)
      table.remove(self.action_queue, 1)
      local head = self.action_queue[1]
      if head and head.name == "meander" then
        starts = starts + 1
        assert(starts < 50, "the next meander started at once, again and again")
        meander_start(head, self)
      end
    end
    return man
  end

  it("waits a moment before the next meander instead of starting it at once", function()
    local man = stuck_handyman()
    meander_start(man.action_queue[1], man)
    assert.equal("idle", man.action_queue[1].name)
    assert.equal(20, man.action_queue[1].count)
    assert.equal("meander", man.action_queue[2].name)
    assert.equal(2, #man.action_queue)
  end)
end)
