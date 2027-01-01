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

-- A bed for a mother with her baby's cot beside its foot. The bed is the
-- ward's; the cot, the curtain round the bed and what flies out of it are
-- OpenTH's own pictures (Bitmap/nursery.spec).
local TH = require("TH")

local object = {}
object.id = "nursery_bed"
object.thob = 65
object.class = "NurseryBed"
object.name = _S.object.nursery_bed
object.tooltip = _S.tooltip.objects.nursery_bed
object.ticks = false
-- Not a machine and never broken, but research improves it as one: fewer
-- births have complications (Maternity.complicationRisk).
object.research_category = "cure"
object.research_fallback = 19 -- Kidney beans
object.default_strength = 10
object.only_with_pregnancy = true
object.build_preview_animation = 910
object.show_in_town_map = true
object.idle_animations = {
  north = 2644,
  east = 2646,
}

-- (Only mothers lie in it. Their markers are set in objects/bed.lua.)
object.usage_animations = {
  north = {
    begin_use = { ["Standard Female Patient"] = 4710 },
    in_use = { ["Standard Female Patient"] = 4718 },
    finish_use = { ["Standard Female Patient"] = 4726 },
  },
  east = {
    begin_use = { ["Standard Female Patient"] = 4712 },
    in_use = { ["Standard Female Patient"] = 4720 },
    finish_use = { ["Standard Female Patient"] = 4728 },
  },
}

-- (Of the bed's own four tiles "front" is the one nearest to the viewer. The
-- game moves the footprint so that the tile next to the user is 0, 0
-- (Object.processTypeDefinition), so places are looked up by these names.)
object.orientations = {
  north = {
    footprint = { {1, -1, only_passable = true}, {-1, -1, complete_cell = true},
                  {0, -1, complete_cell = true}, {-1, 0, complete_cell = true},
                  {0, 0, complete_cell = true, part = "front"}, {-1, 1, complete_cell = true, part = "cot"} },
    use_position = {1, -1},
    early_list = true,
  },
  east = {
    footprint = { {0, 1, only_passable = true}, {-1, -1, complete_cell = true},
                  {0, -1, complete_cell = true}, {-1, 0, complete_cell = true},
                  {0, 0, complete_cell = true, part = "front"}, {-1, 1, complete_cell = true, part = "cot"} },
    use_position = {0, 1},
    early_list = true,
  },
  south = {
    footprint = { {1, 0, only_passable = true}, {-1, -1, complete_cell = true},
                  {0, -1, complete_cell = true}, {-1, 0, complete_cell = true},
                  {0, 0, complete_cell = true, part = "front"}, {1, -1, complete_cell = true, part = "cot"} },
    use_position = {1, 0},
    render_attach_position = {{-2,0},{-1,0},{0,0},{0,-1,}},
  },
  west = {
    footprint = { {-1, 1, only_passable = true}, {-1, -1, complete_cell = true},
                  {0, -1, complete_cell = true}, {-1, 0, complete_cell = true},
                  {0, 0, complete_cell = true, part = "front"}, {1, -1, complete_cell = true, part = "cot"} },
    use_position = {-1, 1},
  },
}

-- The pictures in the sheet, with their place from the top corner of a tile.
local COT = {empty = 1, baby = 2, dark_baby = 23, x = -24, y = -22, width = 48}
local CURTAIN = {first = 3, last = 5, x = -67, y = -75}
-- On its way round the bed, from its two ends to the corner: each picture is
-- there for some rounds of the mother's animation.
local PULLED = {first = 12, count = 11, rounds = 4}
local STAR, PUFF, HEART = 6, 7, 8
local ALARM = {sprite = 9, x = -13, y = -116}

local function newSprite(sprite, x, y)
  local list = TH.spriteList()
  list:setSheet(TheApp.gfx:loadSpriteTable("Bitmap", "nursery", true))
  list:append(sprite, x, y)
  return list
end

--! Where a part of the bed is, from the bed's own tile.
--!param part (string) "cot" or "front"
local function partOffset(direction, part)
  for _, point in ipairs(object.orientations[direction].footprint) do
    if point.part == part then return point[1], point[2] end
  end
end

--! The cot's picture. Its left and right sides change places when the bed
--! stands the other way round.
local function newCot(state, direction)
  local mirrored = direction == "south" or direction == "west"
  local list = newSprite(COT[state], mirrored and -COT.x - COT.width or COT.x, COT.y)
  if mirrored then list:setFlag(DrawFlags.FlipHorizontal) end
  return list
end

--! The cot for the blueprint of a bed being placed (UIPlaceObjects), drawn
--! from the bed's own tile.
function object.blueprintExtra(direction)
  local list = newCot("empty", direction)
  local x, y = partOffset(direction, "cot")
  list:setPosition(Map:WorldToScreen(x + 1, y + 1))
  return list
end

class "NurseryBed" (Object)

---@class NurseryBed: Object
---@operator call: NurseryBed
local NurseryBed = _G["NurseryBed"] ---@type NurseryBed

function NurseryBed:NurseryBed(...)
  self.cot = "empty" -- "empty" or "baby"
  self.curtain = false -- false, or the picture of the curtain shown now
  self.alarm = false -- false, or how high the sign "a surgeon is needed" is now
  self:Object(...)
end

--! The tile a part of the bed is on.
--!param part (string) "cot" or "front"
function NurseryBed:getPartTile(part)
  local x, y = partOffset(self.direction, part)
  return self.tile_x + x, self.tile_y + y
end

--! Draw the cot, the curtain and the alarm sign as they are now.
function NurseryBed:updateExtras()
  for _, name in ipairs({"cot_sprite", "curtain_sprite", "alarm_sprite"}) do
    if self[name] then self[name]:setTile(nil) end
    self[name] = nil
  end
  if not self.tile_x or self.hidden then return end
  local map = self.world.map.th
  local cot_x, cot_y = self:getPartTile("cot")
  local front_x, front_y = self:getPartTile("front")
  self.cot_sprite = newCot(self.cot == "baby" and self.dark_baby and "dark_baby" or self.cot, self.direction)
  if self.curtain then
    self.curtain_sprite = newSprite(self.curtain, CURTAIN.x, CURTAIN.y)
    self.curtain_sprite:setTile(map, front_x, front_y, DrawingLayers.MachineSmoke)
  end
  if self.alarm then
    self.alarm_sprite = newSprite(ALARM.sprite, ALARM.x, ALARM.y - self.alarm)
    self.alarm_sprite:setTile(map, front_x, front_y, DrawingLayers.FloatingDollars)
  end
  if self.curtain and cot_x < front_x then
    -- A row of tiles is drawn from left to right: the cot left of the bed
    -- would be behind the curtain. Drawn with the next row it is in front.
    self.cot_sprite:setPosition(-32, -16)
    self.cot_sprite:setTile(map, cot_x + 1, cot_y, DrawingLayers.Entity)
  else
    self.cot_sprite:setTile(map, cot_x, cot_y, DrawingLayers.Entity)
  end
end

function NurseryBed:setTile(x, y)
  Object.setTile(self, x, y)
  self:updateExtras()
  return self
end

--! A bed in the player's hand is not seen where it stood: nor is its cot.
function NurseryBed:setInvisible(invisible)
  Object.setInvisible(self, invisible)
  self.hidden = invisible
  self:updateExtras()
end

--!param state (string) "empty" or "baby"
--!param mother (Patient) The baby's mother, or nil
function NurseryBed:setCot(state, mother)
  if self.cot == state then return end
  self.cot = state
  self.dark_baby = mother and corsixth.require("maternity").isDark(mother)
  self:updateExtras()
end

--! Whether the curtain is all the way round the bed.
function NurseryBed:isCurtainClosed()
  return self.curtain and self.curtain <= CURTAIN.last
end

--! Pull the curtain a little further round the bed, or fold it back.
--!param closing (boolean)
--!return (boolean) Whether that is done: it is closed, or gone.
function NurseryBed:pullCurtain(closing)
  local most = PULLED.count * PULLED.rounds
  local pulled = self:isCurtainClosed() and most + 1 or self.curtain and self.curtain_pulled or 0
  pulled = pulled + (closing and 1 or -1)
  if pulled > most or pulled <= 0 then
    if not closing or not self:isCurtainClosed() then self:setCurtain(closing) end
    return true
  end
  self.curtain_pulled = pulled
  local sprite = PULLED.first + math.ceil(pulled / PULLED.rounds) - 1
  if self.curtain ~= sprite then
    self.curtain = sprite
    self:updateExtras()
  end
  return false
end

--! Close or open the curtain round the bed at once; closing it again moves its folds.
function NurseryBed:setCurtain(closed)
  local sprite = false
  if closed then
    sprite = (self.curtain or CURTAIN.first - 1) + 1
    if sprite > CURTAIN.last then sprite = CURTAIN.first end
  end
  if self.curtain == sprite then return end
  self.curtain = sprite
  self:updateExtras()
end

--! Put up or take down the sign that a surgeon is needed; putting it up again
--! makes it hop.
function NurseryBed:setAlarm(on)
  local height = on and (self.alarm == 0 and 4 or 0)
  if (self.alarm or false) == height then return end
  self.alarm = height
  self:updateExtras()
end

-- (Only for show, so never the game's random numbers.)
local function letFly(self, sprites, count)
  local world = self.world
  if not self.tile_x or not world:isUIHospital(self.hospital) then return end
  local x, y = self:getPartTile("front")
  for _ = 1, count do
    local list = newSprite(sprites[math.cosmetic_random(1, #sprites)], -6, -6)
    list:setPosition(math.cosmetic_random(-36, 36), math.cosmetic_random(-72, -56))
    list:setSpeed(math.cosmetic_random(-1, 1), -1):setLifetime(math.cosmetic_random(18, 34))
    list:setTile(world.map.th, x, y, DrawingLayers.FloatingDollars)
    world.floating_dollars[list] = true
  end
end

--! Stars and puffs out of the curtain, hearts for a baby, or only puffs.
function NurseryBed:showBusy() letFly(self, {STAR, STAR, PUFF}, 2) end
function NurseryBed:showBaby() letFly(self, {HEART}, 6) end
function NurseryBed:showFalseAlarm() letFly(self, {PUFF}, 8) end

--! The mother got up, or was taken out of the bed: the baby goes with her.
function NurseryBed:removeUser(user)
  Object.removeUser(self, user)
  self:setCurtain(false)
  self:setAlarm(false)
  self:setCot("empty")
  local room = self:getRoom()
  if room and room.motherLeftBed then room:motherLeftBed(self) end
end

return object
