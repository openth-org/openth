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

--! SPECIALISTS, three hospitals in co-op (Jan's idea, 2026-12-11; the level
--! is in mp_levels.lua, scenario "specialists"; a race of two teams of three
--! on MOUNT EVEREST's map until Argus asked for co-op only, 2026-12-12).
--! Every hospital has a role:
--!  * Mind: hires psychiatrists (no surgeons, no researchers);
--!  * Body: hires surgeons;
--!  * Lab: hires researchers.
--! Doctors without a specialty, nurses, handymen and receptionists are for
--! everybody. The rooms that need research are dealt out over the roles
--! (cheapest first: 1, 4, 7, ... to Mind, 2, 5, 8, ... to Body, the rest to
--! Lab); a hospital researches only its own and gets the others from its team
--! mates (research gifts, MultiplayerSession.shareableResearch). Improving
--! what it has is allowed, given or not. So the three players must trade
--! staff and research and refer patients, which multiplayer already offers.
--! (The roles come from the level's team_hospitals, one set of three per
--! team: the code still takes several teams.)
--!
--! All of this module's rules hang off the level's config (map.level_config
--! .mp_specialists, made by M.configure when the level loads): every other
--! level is unchanged. The hooks: ResearchDepartment (initResearch,
--! nextResearch, addResearchPointsForAutopsy, concentrateResearch),
--! World:staffPool, MultiplayerLobby (layout, startGame) and mp_levels.
local M = {}

M.ROLES = {"mind", "body", "lab"}
--! The doctor's specialty each role hires (StaffProfile fields).
M.SPECIALTY = {mind = "is_psychiatrist", body = "is_surgeon", lab = "is_researcher"}
--! (StaffProfile's ability_conf_id: the level's SalaryAdd of each specialty.)
local SALARY_ID = {is_surgeon = 5, is_psychiatrist = 6, is_researcher = 8}
local SPECIALTY_ORDER = {"is_psychiatrist", "is_surgeon", "is_researcher"}

--! The research of a level dealt over the roles: the rooms that need an
--! object researched, from the cheapest (the research points of their
--! objects together; equal ones by name), in turn to Mind, Body and Lab. A
--! room's objects go with it (an object two rooms need, with the first).
--!param config the level config (objects, expertise), as Map:load makes it
--!return {[thob] = role}, {[role] = {room id, ...}}
function M.dealResearch(config)
  local rooms = {}
  for _, room in ipairs(TheApp.rooms) do
    -- (Object names sorted: pairs() order differs between computers.)
    local names = {}
    for name in pairs(room.objects_needed) do names[#names + 1] = name end
    table.sort(names)
    local usable, objects, cost = true, {}, 0
    for _, name in ipairs(names) do
      local object = TheApp.objects[name]
      local spec = object and object.thob and config.objects[object.thob]
      if not spec or spec.AvailableForLevel == 0 then
        usable = false
        break
      end
      if spec.StartAvail == 0 and object.research_category then
        objects[#objects + 1] = object
        local needed = spec.RschReqd
        if not needed and object.research_fallback and config.expertise[object.research_fallback] then
          needed = config.expertise[object.research_fallback].RschReqd
        end
        cost = cost + (needed or 0)
      end
    end
    if usable and #objects > 0 then rooms[#rooms + 1] = {id = room.id, objects = objects, cost = cost} end
  end
  table.sort(rooms, function(a, b)
    if a.cost ~= b.cost then return a.cost < b.cost end
    return a.id < b.id
  end)
  local items, by_role, turn = {}, {mind = {}, body = {}, lab = {}}, 0
  for _, r in ipairs(rooms) do
    local role, got = M.ROLES[turn % 3 + 1], false
    for _, object in ipairs(r.objects) do
      if not items[object.thob] then
        items[object.thob] = role
        got = true
      end
    end
    if got then
      local list = by_role[role]
      list[#list + 1] = r.id
      turn = turn + 1
    end
  end
  return items, by_role
end

--! Put the rules into a level's config: the role of each hospital (the
--! level's team_hospitals: in each team the first is Mind, the second Body,
--! the third Lab) and the research dealt over the roles.
function M.configure(config, def)
  local roles = {}
  for _, set in ipairs(def.team_hospitals or {}) do
    for j, index in ipairs(set) do roles[index] = M.ROLES[(j - 1) % 3 + 1] end
  end
  local items, rooms = {}, {mind = {}, body = {}, lab = {}}
  if TheApp and TheApp.rooms and TheApp.objects then items, rooms = M.dealResearch(config) end
  config.mp_specialists = {roles = roles, items = items, rooms = rooms}
end

--! The level's rules (map.level_config.mp_specialists), or nil: no
--! SPECIALISTS game.
function M.settings(world)
  local config = world and world.mp_coop and world.map and world.map.level_config
  return config and config.mp_specialists or nil
end

--! A hospital's role ("mind", "body" or "lab"), or nil.
--!param hospital (Hospital or number) or its index
function M.role(world, hospital)
  local spec = M.settings(world)
  if not spec or not hospital then return nil end
  local index = hospital
  if type(hospital) == "table" then index = hospital.player_index or world:getHospitalIndex(hospital) end
  return spec.roles[index]
end

--! The rooms only one role may build: a complicated birth in the Nursery
--! needs a surgeon at once, whom only Body hires. The others refer their
--! expectant mothers to Body.
M.ROOM_OF = {nursery = "body"}

--! The rooms another role builds stay hidden from `hospital` (never
--! discovered: not in the build window). Called by Hospital() once its
--! room_discoveries are made.
function M.limitRooms(hospital)
  local role = M.role(hospital.world, hospital)
  if not role then return end
  for id, disc in pairs(hospital.room_discoveries) do
    if M.ROOM_OF[id] and M.ROOM_OF[id] ~= role then
      disc.is_discovered = false
      disc.mp_forbidden = true
    end
  end
end

--! The doctor's specialty field (StaffProfile) of a staff category.
M.CATEGORY_FIELD = {Psychiatrist = "is_psychiatrist", Surgeon = "is_surgeon", Researcher = "is_researcher"}

--! May `hospital` hire doctors of `category` (Psychiatrist, Surgeon,
--! Researcher)? nil outside SPECIALISTS or for any other category.
function M.mayHire(world, hospital, category)
  local field = M.CATEGORY_FIELD[category]
  local role = field and M.role(world, hospital)
  if not role then return nil end
  return M.SPECIALTY[role] == field
end

--! The index of the hospital on `hospital`'s team whose role hires
--! `category`, or nil (outside SPECIALISTS, another category, or none).
function M.hirerOf(world, hospital, category)
  local spec = M.settings(world)
  local field = M.CATEGORY_FIELD[category]
  if not spec or not field then return nil end
  local mine = world:mpTeam(hospital)
  for index, role in pairs(spec.roles) do
    local other = world.hospitals[index]
    if other and other ~= hospital and M.SPECIALTY[role] == field and world:mpTeam(other) == mine then
      return index
    end
  end
  return nil
end

--! May `hospital` research (discover) `object` itself? Everything but the
--! objects dealt to the other roles; improving is always allowed.
function M.mayDiscover(hospital, object)
  local spec = hospital and M.settings(hospital.world)
  if not spec or type(object) ~= "table" or not object.thob then return true end
  local owner = spec.items[object.thob]
  return not owner or owner == M.role(hospital.world, hospital)
end

--! Is room `room_id` one that another role builds, or researches, not discovered yet by
--! `hospital` (so it cannot concentrate its research on it)?
function M.othersRoom(hospital, room_id)
  local spec = hospital and M.settings(hospital.world)
  local room = spec and hospital.world.available_rooms[room_id]
  if not room then return false end
  local disc = hospital.room_discoveries and hospital.room_discoveries[room_id]
  if disc and disc.mp_forbidden then return true end
  local progress = hospital.research.research_progress
  for name in pairs(room.objects_needed) do
    local object = TheApp.objects[name]
    local p = object and progress[object]
    if p and not p.discovered and not M.mayDiscover(hospital, object) then return true end
  end
  return false
end

--! A hospital's copy of a doctor on the month's hiring list (World:staffPool)
--! without the specialties of the other roles, and their wage additions.
function M.filterProfile(world, index, profile)
  local spec = M.settings(world)
  local role = spec and spec.roles[index]
  if not role or profile.humanoid_class ~= "Doctor" then return end
  local keep = M.SPECIALTY[role]
  local gbv = world.map.level_config.gbv
  local add = gbv and gbv.SalaryAdd
  for _, field in ipairs(SPECIALTY_ORDER) do
    if field ~= keep and profile[field] == 1 then
      profile[field] = 0
      profile.wage = profile.wage - (add and add[SALARY_ID[field]] or 0)
    end
  end
end

--! A role's name for players: "Mind (psychiatrists)".
function M.roleName(role)
  return _S.multiplayer_window["specialists_role_" .. role]
end

--! A translated text as a plain string (they are proxies: tostring adds a
--! prefix, see build_room.lua).
local function plain(text)
  return (tostring(text):gsub("^<LocalisedString> Current value:", ""))
end

local function join(list)
  local text = ""
  for i, part in ipairs(list) do
    text = text .. (i > 1 and ", " or "") .. plain(part)
  end
  return text
end

--! The adviser tells `hospital`'s player `text` (three times as long).
local function tell(hospital, text)
  hospital:giveAdvice({{text = plain(text), longer = 3}})
end

--! The names of the rooms a role researches, or "-".
local function roomNames(world, role)
  local spec = M.settings(world)
  local names = {}
  for _, id in ipairs(spec.rooms[role] or {}) do
    local room = world.available_rooms[id]
    names[#names + 1] = room and room.name or id
  end
  return #names > 0 and join(names) or "-"
end

--! Why concentrating research on a disease is not possible: the role whose
--! research it is (the adviser says so).
function M.notYours(hospital, object)
  local spec = M.settings(hospital.world)
  local owner = spec and object and object.thob and spec.items[object.thob]
  if owner then
    tell(hospital, plain(_S.multiplayer_window.specialists_not_yours):format(plain(M.roleName(owner))))
  end
end

--! Every hospital's player hears their role and their team on the first day.
function M.onEndDay(world)
  local spec = M.settings(world)
  if not spec then return end
  local state = world.mp_level_events
  if not state then
    state = {}
    world.mp_level_events = state
  end
  if state.specialists_told then return end
  state.specialists_told = true
  local S = _S.multiplayer_window
  for index = 1, world.mp_coop.players do
    local hospital = world.hospitals[index]
    local role = spec.roles[index]
    if hospital and role then
      local team = {}
      local mine = world:mpTeam(hospital)
      for i = 1, world.mp_coop.players do
        local mate = world.hospitals[i]
        if mate and mate ~= hospital and spec.roles[i] and world:mpTeam(mate) == mine then
          team[#team + 1] = plain(mate.name) .. ": " .. plain(M.roleName(spec.roles[i]))
        end
      end
      tell(hospital, plain(S.specialists_your_role):format(plain(M.roleName(role)), roomNames(world, role)))
      if #team > 0 then tell(hospital, plain(S.specialists_team):format(join(team))) end
      if world.available_rooms.nursery then
        tell(hospital, role == M.ROOM_OF.nursery and S.specialists_nursery_yours or
            plain(S.specialists_nursery):format(plain(M.roleName(M.ROOM_OF.nursery))))
      end
    end
  end
end

--! A room's players for SPECIALISTS: three hospitals (colours), all on one
--! side (co-op)? The error text for the lobby if not, else nil.
--!param players (table) the lobby's players: peer -> {colour, team}
function M.lobbyProblem(players)
  local colour_team, teams, count = {}, {}, 0
  for _, p in pairs(players or {}) do
    local c, t = tonumber(p.colour), tonumber(p.team) or 1
    if c and not colour_team[c] then
      colour_team[c] = t
      count = count + 1
      teams[t] = (teams[t] or 0) + 1
    end
  end
  local sizes = {}
  for _, n in pairs(teams) do sizes[#sizes + 1] = n end
  if count == 3 and #sizes == 1 then return nil end
  return _S.multiplayer_window.specialists_need_teams
end

return M
