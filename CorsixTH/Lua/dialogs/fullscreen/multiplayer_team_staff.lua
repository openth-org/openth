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

--! Multiplayer co-op: a team mate's staff, to ask them for someone, free or
--! for a price (Jan, 2026-12-12). The staff list (UIStaffManagement) with
--! another hospital's staff, in another shade of blue so it is not taken for
--! this player's own (Argus, 2026-12-12), opened from the MULTIPLAYER menu
--! or the purple button of the staff list. The team mate's name is at the
--! top, with arrows to the others; the money offered and Ask in place of
--! bonus, pay rise and sack.
local UIStaffManagement = cth_require("dialogs.fullscreen.staff_management")

class "UIMultiplayerTeamStaff" (UIStaffManagement)

---@class UIMultiplayerTeamStaff: UIStaffManagement
---@operator call: UIMultiplayerTeamStaff
local UIMultiplayerTeamStaff = _G["UIMultiplayerTeamStaff"] ---@type UIMultiplayerTeamStaff

--! The screen's shade of blue (a key of Graphics.TEAM_STAFF_SHADES).
UIMultiplayerTeamStaff.SHADE = "navy"

--!param hospital (Hospital) the team mate whose staff to show
function UIMultiplayerTeamStaff:UIMultiplayerTeamStaff(ui, hospital)
  self:UIStaffManagement(ui, hospital, UIMultiplayerTeamStaff.shade())
end

--! The shade in use (MP_TEAM_SHADE may name another, for the pictures that
--! compare them).
function UIMultiplayerTeamStaff.shade()
  local wanted = os.getenv("MP_TEAM_SHADE")
  if wanted and Graphics.TEAM_STAFF_SHADES[wanted] then return wanted end
  return UIMultiplayerTeamStaff.SHADE
end

--! The allied hospitals of this player (on their side), in order.
function UIMultiplayerTeamStaff.teamMatesOf(ui)
  local world = ui.app.world
  local own = ui.hospital
  local out = {}
  local n = world and world.mp_coop and world.mp_coop.players or 0
  for i = 1, n do
    local h = world.hospitals[i]
    if h and h ~= own and world:mpMayTrade(own, h) and not world:mpRivals(own, h) then out[#out + 1] = h end
  end
  return out
end

--! Open the screen on the first team mate (nothing without one).
--!return the window, or nil
function UIMultiplayerTeamStaff.open(ui)
  local mates = UIMultiplayerTeamStaff.teamMatesOf(ui)
  if #mates == 0 then return nil end
  local open = ui:getWindow(UIMultiplayerTeamStaff)
  if open then open:close() end
  local window = UIMultiplayerTeamStaff(ui, mates[1])
  ui:addWindow(window)
  return window
end
