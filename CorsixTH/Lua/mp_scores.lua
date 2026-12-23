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

--! Multiplayer scores: how far each hospital is on the way to the level's
--! goals, as one number (ageekhere on Discord, 2026-12-21: a score board in
--! the bottom right corner, as some strategy games have; Jan: the sum of the
--! goals, a small board during the game, off unless switched on, and the
--! final standings in big letters in the middle when the game is over).
--!
--! Each goal of the level's win group counts the same: from where the
--! hospital started (the start money, the neutral reputation, else 0) to the
--! goal is 0 to 1, a goal met is 1. The score is their average out of
--! M.MAX, so M.MAX is every goal met (the hospital's best win group, as the
--! progress report). Borrowed money is no way towards the money goal
--! (EndConditions:goalAttribute); a loan still open stops a win
--! (EndConditions), so it stops the full score too. Only for the screen: it
--! reads the game, it
--! changes nothing in it (each peer works it out from the same game).
local M = {}

M.MAX = 1000

--! One goal's part, 0 to 1. goal: an EndConditions win goal (win_value,
--! max_min 1 = at least, else at most; start).
function M.goalProgress(value, goal)
  local target = goal.win_value or 0
  value = value or 0
  if goal.max_min == 1 then
    if value >= target then return 1 end
    -- (From the start towards the goal; a goal below the start, from 0.)
    local base = goal.start or 0
    if base >= target then base = 0 end
    if target <= base then return 0 end
    return math.max(0, math.min(1, (value - base) / (target - base)))
  end
  if value <= target then return 1 end
  if value <= 0 then return 0 end
  return math.max(0, math.min(1, target / value))
end

--! The level's win goals, or nil (free build, a level without goals).
local function win_groups(world)
  local ends = world and world.endconditions
  local groups = ends and ends.win_goals
  if not groups or next(groups) == nil then return nil end
  return groups, ends
end

--! Does this game have goals to score?
function M.available(world)
  return world ~= nil and world.mp_coop ~= nil and win_groups(world) ~= nil
end

--! A hospital's place in a race and how it got it ("won", "out", "last"),
--! its own or, in a race of teams, its team's (World.mp_team_places).
function M.placeOf(world, hospital)
  if hospital.mp_place then return hospital.mp_place, hospital.mp_place_how end
  local places = world.mp_team_places
  local team = places and world.mpTeam and world:mpTeam(hospital)
  local p = team and places[team]
  if p then return p.place, p.how end
  return nil, nil
end

--! The score of `hospital` (0 to M.MAX), or nil without goals. A hospital
--! that took a place in a race keeps the full score.
function M.score(world, hospital)
  local groups, ends = win_groups(world)
  if not groups or not hospital then return nil end
  local _, how = M.placeOf(world, hospital)
  if how == "won" then return M.MAX end
  local best = 0
  for _, group in pairs(groups) do
    local sum, count = 0, 0
    for name, goal in pairs(group) do
      sum = sum + M.goalProgress(ends:goalAttribute(hospital, name), goal)
      count = count + 1
    end
    if count > 0 then best = math.max(best, sum / count) end
  end
  local score = math.floor(best * M.MAX + 0.5)
  if score >= M.MAX and (hospital.loan or 0) > 0 then score = M.MAX - 1 end
  return score
end

--! The hospitals in the game, best first: {hospital, index, score, place,
--! out}. In a race the hospitals that took a place come first in their
--! order, the ones out of it last in theirs; the others by score (then
--! hospital number, so every screen shows the same order).
function M.standings(world)
  local rows = {}
  if not M.available(world) then return rows end
  local count = world.mp_coop.players or #world.hospitals
  for i = 1, count do
    local h = world.hospitals[i]
    if h then
      local place, how = M.placeOf(world, h)
      rows[#rows + 1] = {hospital = h, index = i, score = M.score(world, h) or 0, place = place,
          out = how == "out" or nil,
          rank = how == "won" and 0 or (how == "out" or how == "last") and 2 or 1}
    end
  end
  table.sort(rows, function(a, b)
    if a.rank ~= b.rank then return a.rank < b.rank end
    if a.rank ~= 1 and a.place ~= b.place then return (a.place or 0) < (b.place or 0) end
    if a.score ~= b.score then return a.score > b.score end
    return a.index < b.index
  end)
  for _, row in ipairs(rows) do row.rank = nil end
  return rows
end

--! The player's own switch for the board during the game (config
--! multiplayer_scoreboard, off unless switched on: Jan, 2026-12-22).
function M.boardOn(app)
  local config = app and app.config
  return config ~= nil and config.multiplayer_scoreboard == true
end

return M
