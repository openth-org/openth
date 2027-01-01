--[[ Copyright (c) 2027 Jan Bakalar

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

local HumanoidAction = _G['HumanoidAction'] ---@type HumanoidAction

class "AssistBirthAction" (HumanoidAction)

---@class AssistBirthAction: HumanoidAction
---@operator call: AssistBirthAction
local AssistBirthAction = _G["AssistBirthAction"] ---@type AssistBirthAction

--! A nurse or surgeon stands at a mother's bed until the Nursery gives them
--! something else to do. Behind the closed curtain they are not seen.
--!param direction (string) Where the bed is.
function AssistBirthAction:AssistBirthAction(direction)
  self:HumanoidAction("assist_birth")
  self.direction = direction
end

local action_assist_birth_interrupt = permanent"action_assist_birth_interrupt"( function(action, humanoid, high_priority)
  humanoid.th:makeVisible()
  -- (A surgeon in green walks away in the usual white.)
  if humanoid.resetSurgeonState then humanoid:resetSurgeonState() end
  if high_priority then
    humanoid:setTimer(nil)
    humanoid:finishAction(action)
  else
    humanoid:setTimer(1, humanoid.finishAction)
  end
end)

--! Show the humanoid standing there, in what they wear now.
function AssistBirthAction:stand(humanoid)
  local anims = humanoid.walk_anims
  local direction = self.direction
  if direction == "north" then
    humanoid:setAnimation(anims.idle_north, 0)
  elseif direction == "east" then
    humanoid:setAnimation(anims.idle_east, 0)
  elseif direction == "south" then
    humanoid:setAnimation(anims.idle_east, 1)
  else
    humanoid:setAnimation(anims.idle_north, 1)
  end
end

local function action_assist_birth_start(action, humanoid)
  action:stand(humanoid)
  humanoid:setTilePositionSpeed(humanoid.tile_x, humanoid.tile_y)
  -- (Must happen: whatever comes next asks the interrupt above first, so a
  -- nurse never stays unseen.)
  action.must_happen = true
  action.on_interrupt = action_assist_birth_interrupt
end

return action_assist_birth_start
