--[[ Copyright (c) 2009 Peter "Corsix" Cawley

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

local TH = require("TH")
local Window = cth_require("window")
local math_floor
    = math.floor

--! Invisible window which handles placing a `Staff` member in the world.
class "UIPlaceStaff" (Window)

---@class UIPlaceStaff: Window
---@operator call: UIPlaceStaff
local UIPlaceStaff = _G["UIPlaceStaff"] ---@type UIPlaceStaff

function UIPlaceStaff:UIPlaceStaff(ui, profile, x, y)
  self.ui = ui
  self.world = ui.app.world
  self.modal_class = "main"
  self.esc_closes = true
  if class.is(profile, Staff) then
    self.staff = profile
    profile = profile.profile
  end
  self.profile = profile
  -- The receptionist has no door animations, and hence would not
  -- be able to leave a room if placed in one.
  self.allow_in_rooms = not profile:isType("Receptionist")
  self.anim = TH.animation()
  self.anim:setLayer(5, profile.layer5)
  local Humanoid = cth_require("entities.humanoid")
  local idle_anim = Humanoid.getIdleAnimation(profile.humanoid_class)
  self.anim:setAnimation(self.world.anims, idle_anim)
  local _, ghost = ui.app.gfx:getPalette("MPalette.dat")
  local grey_scale = self.world.anims.Alt32_GreyScale
  self.world.anims:setAnimationGhostPalette(idle_anim, ghost, grey_scale)
  if ui.app.touch_seen then
    -- Touch screens: in the middle of the screen (the cursor is where the
    -- hire button was), held like an object being placed: a tap brings them,
    -- a tap on them puts them down, a drag on them moves them (ageekhere,
    -- 2026-12-21: "placing staff has the same free camera issue").
    local w, h = ui.app.video:getRenderSize()
    x, y = w / 2, h / 2
  end
  self:setTileAt(x, y)
  self:Window()
end

--! Holds the person over the tile under a screen point.
function UIPlaceStaff:setTileAt(x, y)
  x, y = self.ui:ScreenToWorld(x, y + 14)
  self.tile_x = math_floor(x)
  self.tile_y = math_floor(y)
end

function UIPlaceStaff:close()
  if self.mp_moving then
    -- Multiplayer: nothing was picked up in the shared game. Not placed:
    -- show them again where they are (placed: once move_staff has run).
    if not self.mp_sent and TheApp.mp_session then TheApp.mp_session:showLocally(self.mp_moving) end
    Window.close(self)
    return
  end
  local employed_staff = self.staff
  local play_placement_sound = true
  if employed_staff then
    employed_staff.pickup = false
    employed_staff.staffroom_needed = nil
    employed_staff.going_to_staffroom = nil
    employed_staff:getCurrentAction().window = nil
    local room = self.world:getRoom(employed_staff.tile_x, employed_staff.tile_y)
    if room and room == employed_staff.last_room and room.crashed then
      employed_staff:die()
      employed_staff:despawn()
      self.world:destroyEntity(employed_staff)
    else
      employed_staff:setNextAction(MeanderAction())
    end
  elseif self.profile then -- Cancel hiring newcomer
    self.ui:tutorialStep(2, {6, 7}, 1)
    self.ui:tutorialStep(4, {4, 5}, 1)
    -- Return the profile to the available staff list (in multiplayer it was
    -- never taken out)
    if not TheApp.mp_session then
      local staff_pool = self.world.available_staff[self.profile.humanoid_class]
      staff_pool[#staff_pool + 1] = self.profile
    end
    play_placement_sound = false
  end
  if play_placement_sound then
    self.ui:playSound("plac_st2.wav")
  end
  Window.close(self)
end

function UIPlaceStaff:onCursorWorldPositionChange(x, y)
  local app = self.ui.app
  if app.touch_seen then
    -- A finger: they move only with a tap or a drag that started on them
    -- (Touch.objectStays); where they were before a tap decides whether it
    -- puts them down (onMouseUp).
    if cth_require("touch").objectStays(app) then return end
    if app.touch_tap == true then self.tap_from_x, self.tap_from_y = self.tile_x, self.tile_y end
  end
  self:setTileAt(x, y)
end

local flag_cache = {}
local flag_altpal = 16
--! Private function. Is the staff member (self) permitted
-- to be placed where the user is hovering or clicking?
function UIPlaceStaff:_isValidStaffPlacement()
  local world, x, y = self.world, self.tile_x, self.tile_y
  world.map.th:getCellFlags(x, y, flag_cache)
  -- Is the tile inside the player's hospital building?
  if not (self.ui.hospital:getPlayerIndex() == flag_cache.owner and
      flag_cache.hospital) then
    return false
  end
  local room = world:getRoom(x, y)
  -- On a tile humanoids can walk on?
  local walkable = flag_cache.passable
  if room then
    if room.door and room.door.tile_x and room.door.tile_y then
      -- Check that the door is accessible from this tile. Otherwise, forbid placement.
      local reachable = world.pathfinder:findDistance(x, y, room.door.tile_x, room.door.tile_y)
      walkable = walkable and not room.crashed and reachable
    else
      walkable = false
    end
  end
  -- and in an area the regular staff (doctors, nurses and handymen) can go?
  local staffable = (self.allow_in_rooms or flag_cache.roomId == 0)
  -- Or is it a receptionist placed on an unstaffed reception desk?
  local reception = false
  if self.profile:isType("Receptionist") then
    local desk = world:getObject(x, y, "reception_desk", true) or
        world:findObjectNear(self, "reception_desk", 0, true)
    reception = desk and not desk.receptionist
  end
  return (walkable and staffable) or reception
end

function UIPlaceStaff:draw(canvas)
  if self.world.user_actions_allowed then
    local valid = self:_isValidStaffPlacement()
    local usual = self.profile.is_midwife == 1.0 and
        corsixth.require("maternity").uniformFlag(self.world) or 0
    self.anim:setFlag(valid and usual or flag_altpal)
    local zoom = self.ui:getEffectiveZoom()
    if canvas:scale(zoom) then
      local x, y = self.ui:WorldToScreen(self.tile_x, self.tile_y)
      self.anim:draw(canvas, math.floor(x / zoom), math.floor(y / zoom))
      canvas:scale(1)
    else
      self.anim:draw(canvas, self.ui:WorldToScreen(self.tile_x, self.tile_y))
    end
    self.ui:tutorialStep(2, valid and 7 or 6, valid and 6 or 7)
    self.ui:tutorialStep(4, valid and 5 or 4, valid and 4 or 5)
  end
end

function UIPlaceStaff:onMouseUp(button, x, y)
  if self.world.user_actions_allowed then
    if button == "right" then
      self:close()
      return true
    elseif button == "left" then
      self:onMouseMove(x, y)
      -- A finger's first tap only brought them here; a tap on them (or the
      -- same spot again) puts them down.
      local app = self.ui.app
      if app.touch_tap == true and (self.tap_from_x ~= self.tile_x or self.tap_from_y ~= self.tile_y) then
        return true
      end
      if self:_isValidStaffPlacement() then
        -- Multiplayer: no command goes out while the games are being put
        -- back in sync (MultiplayerSession:issue only says to wait), so the
        -- person stays in hand. (Jan, 2026-11-28: a consultant he put down
        -- during a repair of his game was never shown again on his screen.)
        local held = TheApp.mp_session and TheApp.mp_session.held
        if self.mp_moving then
          -- Multiplayer: every peer moves them when the command runs.
          TheApp.mp_session:issue({kind = "move_staff", staff = self.mp_moving.mp_id,
              x = self.tile_x, y = self.tile_y})
          if held then return true end
          self.mp_sent = true
          self.ui:playSound("plac_st2.wav")
        elseif self.staff then
          self.staff:setTile(self.tile_x, self.tile_y)
        elseif TheApp.mp_session then
          -- Multiplayer: every peer hires and places this person when the
          -- command runs.
          TheApp.mp_session:issue({kind = "hire", category = self.profile.humanoid_class,
              index = self.mp_pool_index or 0,
              key = MultiplayerSession.staffProfileKey(self.profile),
              x = self.tile_x, y = self.tile_y})
          if held then return true end
          self.profile = nil
        else
          local entity = self.world:newEntity(self.profile.humanoid_class, 2, 2)
          entity:setProfile(self.profile)
          self.profile = nil
          entity:setTile(self.tile_x, self.tile_y)
          self.ui.hospital:addStaff(entity)
          entity:setHospital(self.ui.hospital)
          local entity_room = entity:getRoom()
          if entity_room then
            entity_room:onHumanoidEnter(entity)
          else
            entity:onPlaceInCorridor()
          end
          self.ui:tutorialStep(2, 6, "next")
          self.ui:tutorialStep(4, 4, "next")
          -- Update the staff management window if it is open.
          local UIStaffManagement = _G["UIStaffManagement"] ---@type UIStaffManagement
          local window = self.world.ui:getWindow(UIStaffManagement)
          if window then
            window:updateStaffList(self)
          end
        end
        self:close()
        return true
      else
        self.ui.adviser:say(_A.placement_info.staff_cannot_place)
        return true
      end
    end
  end
end

return UIPlaceStaff
