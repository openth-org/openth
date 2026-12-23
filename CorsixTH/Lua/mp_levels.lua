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

--! The levels of a multiplayer game with a hospital each (co-op and
--! competitive). The map is one of Theme Hospital's original multiplayer maps
--! (LEVEL.L<players><n>), whose own level files (NET<players><n>.SAM) let
--! every disease come and every room be researched from the start, with a
--! reputation goal only. Instead, what a level has is taken from a single
--! player campaign level: the diseases that come and from when, the rooms and
--! machines there at the start, what can be researched, the emergencies and
--! how fast patients come. Level 1 has the fewest rooms. The goals and the
--! starting money are our own (below). Level 6 ("Emergency!") is a scenario
--! on level 3's rooms with events of its own (the end of this file).
local levels = {}

--! Criteria numbers of the level files (see endconditions.lua).
local REPUTATION, BALANCE, PERCENTAGE_CURED, NUM_CURED, PERCENTAGE_KILLED, VALUE = 1, 2, 3, 4, 5, 6

--! campaign: the single player level the diseases, rooms and research come
--! from; cash: starting money; goals: all of them to win (value: hospital
--! value above what the biggest starting plot is worth); map: which of the
--! original maps (LEVEL.L<players><map>; default level - 1); scenario: a
--! level with events of its own (levels.SCENARIOS); intro: its briefing
--! (a string of _S.multiplayer_window); name: the level's name; map_files:
--! a map of our own (in CorsixTH's Levels folder) by number of players,
--! instead of the original one (a map for 8 also serves 5 to 7: the plots
--! of the missing players are for sale; levels.ownMap); map_author: who
--! made those maps (shown in the lobby's level browser); map_patch: changes
--! to the original map, made as it loads (levels.MAP_PATCHES).
--! TRIAGE's earthquakes ({start month, end month, severity}, months of the
--! game): in April, August and December for five years, severity 3 in the
--! first year, 4 in the second, 5 after that. Their warning tremor comes on
--! the 1st and the quake itself 12 days later, on the 13th, each with 70 to
--! 80 injured for the front hospital (mp_triage, Jan 2026-12-19: 120 to 150
--! came before the front had seen to the last ones).
local function triage_quakes()
  local list = {}
  for n = 0, 14 do
    local month = 4 + 4 * n
    list[#list + 1] = {month, month, n < 3 and 3 or n < 6 and 4 or 5}
  end
  return list
end

levels.LEVELS = {
  {campaign = 1, cash = 40000,
    goals = {reputation = 550, balance = 20000, value = 40000, cured = 40, cure_rate = 40}},
  {campaign = 3, cash = 50000,
    goals = {reputation = 600, balance = 50000, value = 70000, cured = 100, cure_rate = 45}},
  -- (Map 2, EMERGENCY!; for three players with SPECIALISTS' plot for the
  -- middle hospital, MAP_PATCHES.specialists_body_plot: Jan, 2026-12-16,
  -- "so that they are the same". The patch leaves the maps for two and four
  -- alone.)
  {campaign = 5, cash = 50000, map_patch = "specialists_body_plot",
    goals = {reputation = 650, balance = 100000, value = 110000, cured = 200, cure_rate = 50}},
  {campaign = 8, cash = 60000,
    goals = {reputation = 700, balance = 200000, value = 150000, cured = 350, cure_rate = 55}},
  {campaign = 11, cash = 70000,
    goals = {reputation = 750, balance = 350000, value = 200000, cured = 500, cure_rate = 60}},
  -- On the map called EMERGENCY!, with level 3's rooms and research (and
  -- level 3's plot for the middle hospital of three).
  {campaign = 5, map = 2, cash = 60000, scenario = "emergency", intro = "level_intro_6",
    map_patch = "specialists_body_plot",
    goals = {reputation = 550, balance = 60000, value = 80000, cured = 150, cure_rate = 40}},
  -- "Cutthroat", made for a race: level 8's rooms and research on map 3;
  -- with four players on Matroftt's map (Levels/cutthroat4.map, 2026-10-31).
  {campaign = 8, map = 3, cash = 50000, scenario = "cutthroat", intro = "level_intro_7",
    name = "CUTTHROAT", map_files = {[4] = "cutthroat4.map"}, map_author = "Matroftt",
    goals = {reputation = 650, balance = 150000, value = 150000, cured = 300, cure_rate = 55}},
  -- MOUNT EVEREST, Jan's town square (2026-11-14) made into a town for six
  -- (Levels/everest6.map, 256 x 256, by scripts/multiplayer/make_everest6.py):
  -- three districts north of the square and three south of it, the same
  -- mirrored. Each is a start hospital with five smaller buildings round it,
  -- in 8 plots for sale; four big buildings in the middle band (4 plots
  -- each) and the square's four houses are for sale too: 68 plots of 144 to
  -- 299 tiles, land to fight over at auctions. Level 9's rooms, diseases and
  -- research (all but the DNA fixer and the jelly vat); the earthquakes, the
  -- climbers and the doctors of the scenario "everest" (the end of this
  -- file). With 2 to 4 players the corner districts are taken, with 5 the
  -- southern middle one is for sale. Goals (2026-11-26, harder: Argus met the
  -- old ones, reputation 650, $150,000, value $170,000, 450 cured, 50%, in
  -- about 19 months; at 23 months he had 824, $220,000, $261,000 and 503,
  -- the bots' values were over $250,000 too): for about 3 to 4 years (value
  -- $300,000: Jan).
  {campaign = 9, map = 0, cash = 70000, scenario = "everest", intro = "level_intro_everest",
    name = "MOUNT EVEREST",
    map_files = {[2] = "everest6.map", [3] = "everest6.map", [4] = "everest6.map",
      [6] = "everest6.map"},
    goals = {reputation = 800, balance = 400000, value = 300000, cured = 1000, cure_rate = 60}},
  -- Made for two against two (Matroftt's map, Levels/level40teams.map,
  -- 2026-11-02): the four hospitals in pairs in the middle of town, team
  -- mates side by side, land for sale all around; level 3's rooms and
  -- goals. With two or three players the original map 0. With five to
  -- eight the same town with four more hospitals, two north and two south
  -- of the middle (Levels/teamtown8.map, made from Matroftt's by
  -- scripts/multiplayer/make_teamtown8.py).
  {campaign = 5, map = 0, cash = 50000, intro = "level_intro_8",
    name = "TEAM TOWN", map_files = {[4] = "level40teams.map", [8] = "teamtown8.map"},
    map_author = "Matroftt",
    goals = {reputation = 650, balance = 100000, value = 110000, cured = 200, cure_rate = 50}},
  -- Matroftt's map for 8 (Levels/crossroads8.map, his 128-8p-v2.map of
  -- 2026-11-06 scaled to 192 x 192 by scripts/multiplayer/scale_map.py:
  -- every hospital about twice the floor, all eight the same within 1%,
  -- and a helipad by each; his had none, so no emergencies): a town of three
  -- rows of three, eight walled hospitals around four plots for sale where
  -- the paths cross. Players 1 to 4 have the corners: with 2 to 4 players
  -- only those, the other hospitals are for sale. A ring road round the
  -- middle (scripts/multiplayer/pave_roads.py) joins the roads between the
  -- hospitals, which otherwise run through them: an empty hospital cut the
  -- town apart. Level 4's rooms and research, CUTTHROAT's goals.
  {campaign = 8, map = 0, cash = 60000, intro = "level_intro_9",
    name = "CROSSROADS", map_author = "Matroftt",
    map_files = {[2] = "crossroads8.map", [3] = "crossroads8.map", [4] = "crossroads8.map",
      [8] = "crossroads8.map"},
    -- (Value: the bigger plots start every hospital about $21,500 higher.)
    goals = {reputation = 650, balance = 150000, value = 170000, cured = 300, cure_rate = 55},
    -- Map 0's settings have no earthquakes, and campaign level 8's first
    -- comes in month 13: one every half year instead, each stronger.
    quakes = {{7, 9, 2}, {13, 16, 3}, {19, 22, 4}, {26, 30, 5}, {34, 38, 6}}},
  -- SPECIALISTS (Jan, 2026-12-11; mp_specialists.lua): three hospitals in
  -- co-op, every one with a role (Mind, Body, Lab) that limits its research
  -- and the specialists it can hire, so they must share. Only for three
  -- (players: the level browser shows the map for three; the lobby starts it
  -- with three colours on one side, bots in the empty places). Argus,
  -- 2026-12-12: co-op only, not a race of two teams of three on MOUNT
  -- EVEREST's map as at first. The original map 2 for three (LEVEL.L32,
  -- EMERGENCY!'s): its three start hospitals, the biggest of the original
  -- maps for three (520 to 552 tiles), stand wall to wall in a row, 20 tiles
  -- apart, so staff and patients sent over have a short walk; 8 plots for
  -- sale, and a ninth for Body (Jan, 2026-12-16: map_patch, see
  -- MAP_PATCHES.specialists_body_plot). Hospitals 1, 2, 3 from west to east
  -- (team_hospitals: Mind, Body, Lab). Level 9's rooms and research, the
  -- campaign's earthquakes.
  -- Goals (Jan, 2026-12-13, after the first game with Argus: value $200,000
  -- and 600 cured were too far; 6 or 7 cured a month each by month 10):
  -- value $150,000, 300 cured.
  {campaign = 9, map = 2, cash = 70000, scenario = "specialists", intro = "level_intro_specialists",
    name = "SPECIALISTS", players = 3, map_patch = "specialists_body_plot",
    team_hospitals = {{1, 2, 3}},
    goals = {reputation = 700, balance = 200000, value = 150000, cured = 300, cure_rate = 55}},
  -- TRIAGE (Jan, 2026-12-18, its departments 2026-12-19; mp_triage.lua):
  -- three to five hospitals in co-op (min_players: the lobby starts it with 3
  -- to 5 colours on one side). The front hospital gets every new patient and
  -- diagnoses them; the back hospitals cure them, psychiatry's side (2, 4)
  -- and surgery's (3, 5), and the patients go on to them by themselves. On a
  -- map of our own for it (Levels/triage5.map, 128 x 128, by
  -- scripts/multiplayer/make_triage5.py): the front hospital by the main road
  -- in the south with a wing for sale on either side, the psychiatry side's
  -- hospitals west of it, surgery's east, each with a wing for sale; the
  -- hospitals of players who are not there are for sale too. Level 9's rooms,
  -- diseases and research. Patients cured and the cure rate are the team's
  -- goals: `cured` is per hospital (times the number of hospitals; four bots
  -- cured 158 in their first year on the first map, 248 with two thirds more
  -- patients; five bots 186). Reputation, money and value are each
  -- hospital's own (the reputation the team's average until Jan's game of
  -- 2026-12-19: each hospital needs 700, and as the front hospital cures
  -- nobody, the others give it some of theirs; four back bots reached 1000
  -- in their first year).
  {campaign = 9, map = 0, cash = 70000, scenario = "triage", intro = "level_intro_triage",
    name = "TRIAGE", min_players = 3,
    map_files = {[3] = "triage5.map", [4] = "triage5.map", [5] = "triage5.map"},
    quakes = triage_quakes(),
    goals = {reputation = 700, balance = 150000, value = 130000, cured = 150, cure_rate = 55}},
}
levels.COUNT = #levels.LEVELS

--! What a level takes from its campaign level.
local FROM_CAMPAIGN = {"visuals", "non_visuals", "visuals_available", "non_visuals_available",
    "expertise", "objects", "rooms", "emergency_control", "popn"}

--! The most hospitals a game may have: Theme Hospital's maps have room for
--! 4, a few of our own for 8 (levels.maxHospitals).
levels.MAX_HOSPITALS = 8

--! The level (1 .. COUNT) a room's level number stands for.
function levels.clamp(level)
  level = math.floor(tonumber(level) or 1)
  if level > levels.COUNT then
    -- (Above the list: the last level for any number of players, not one
    -- for three only, SPECIALISTS, or for three or more, TRIAGE.)
    level = levels.COUNT
    while level > 1 and (levels.LEVELS[level].players or levels.LEVELS[level].min_players) do
      level = level - 1
    end
  end
  return math.max(1, level)
end

--! How many hospitals a level has room for: 4 (the original maps), or as
--! many as its biggest map of our own; a level for a fixed number of players
--! (players, SPECIALISTS) that many.
function levels.maxHospitals(level)
  local def = levels.LEVELS[levels.clamp(level)]
  if def.players then return def.players end
  local most = 4
  for players in pairs(levels.LEVELS[levels.clamp(level)].map_files or {}) do
    most = math.max(most, players)
  end
  return most
end

--! A level's map of our own for `players` (a file in the Levels folder), or
--! nil (the original map): the one for that many, else (more than 4) the
--! smallest one for more.
function levels.ownMap(def, players)
  local files = def.map_files
  if not files then return nil end
  if files[players] or players <= 4 then return files[players] end
  for n = players + 1, levels.MAX_HOSPITALS do
    if files[n] then return files[n] end
  end
  return nil
end

--! The level id Map:load knows for a room with a hospital each: the original
--! multiplayer map "net<players><map>", plus "_<level>" when the level is not
--! the map's own (level 6 plays on level 3's map). (5 to 8 players: a map of
--! our own; its settings come from the 4 player map's NET4<map>.SAM.)
function levels.levelId(players, level)
  level = levels.clamp(level)
  players = math.max(2, math.min(levels.maxHospitals(level), players))
  local map = levels.LEVELS[level].map or level - 1
  local id = string.format("net%d%d", players, map)
  if map ~= level - 1 then id = id .. "_" .. level end
  return id
end

--! The other way: players, map digits ("42") and level of a level id, or nil.
function levels.parseLevelId(id)
  if type(id) ~= "string" then return nil end
  local players, map, level = id:match("^net(%d)(%d)_?(%d*)$")
  if not players then return nil end
  return tonumber(players), players .. map, tonumber(level) or tonumber(map) + 1
end

--! The map file of a level for `players` (for App:readDataFile "Levels"):
--! the original multiplayer map, or one of our own.
function levels.mapFile(app, players, level)
  local _, digits, mp_level = levels.parseLevelId(levels.levelId(players, level))
  local def = levels.LEVELS[levels.clamp(mp_level)]
  local own_map = levels.ownMap(def, tonumber(digits:sub(1, 1)))
  return own_map and (app.level_dir .. own_map) or ("LEVEL.L" .. digits)
end

--! Changes to an original map (def.map_patch, a name in levels.MAP_PATCHES),
--! made in memory as Map:load reads it: the original game's map files are
--! not ours to ship changed. A patch gets an editor of the map's bytes
--! (Theme Hospital's 128 x 128 layout, th_map.cpp: 34 bytes first, then 8
--! bytes a tile, then the plot numbers, 2 bytes a tile; x and y from 0) and
--! returns false when the map is not the one it was made for (then nothing
--! changes).
levels.MAP_PATCHES = {}

--! A map's bytes, to read and change tile by tile; result() gives the map
--! with the changes, edits() how many tiles changed.
local function mapEditor(data)
  local W = 128
  local plots_at = 34 + W * W * 8
  local tiles, plots, count = {}, {}, 0
  local editor = {}
  function editor.size() return #data end
  --! The tile's 8 bytes (a new table).
  function editor.tile(x, y)
    local at = 34 + (y * W + x) * 8
    local t = tiles[at] or {data:byte(at + 1, at + 8)}
    return {t[1], t[2], t[3], t[4], t[5], t[6], t[7], t[8]}
  end
  function editor.plot(x, y)
    local at = plots_at + 2 * (y * W + x)
    local p = plots[at]
    if p then return p end
    local lo, hi = data:byte(at + 1, at + 2)
    return lo + 256 * hi
  end
  --! Set the tile's bytes (a table of 8) and, if given, its plot.
  function editor.set(x, y, bytes, plot)
    local at = 34 + (y * W + x) * 8
    if not tiles[at] then count = count + 1 end
    tiles[at] = {bytes[1], bytes[2], bytes[3], bytes[4], bytes[5], bytes[6], bytes[7], bytes[8]}
    if plot then plots[plots_at + 2 * (y * W + x)] = plot end
  end
  function editor.edits() return count end
  function editor.result()
    local offsets = {}
    for at in pairs(tiles) do offsets[#offsets + 1] = at end
    for at in pairs(plots) do offsets[#offsets + 1] = at end
    table.sort(offsets)
    local parts, from = {}, 1
    for _, at in ipairs(offsets) do
      parts[#parts + 1] = data:sub(from, at)
      local t = tiles[at]
      if t then
        parts[#parts + 1] = string.char(t[1], t[2], t[3], t[4], t[5], t[6], t[7], t[8])
        from = at + 9
      else
        local p = plots[at]
        parts[#parts + 1] = string.char(p % 256, math.floor(p / 256))
        from = at + 3
      end
    end
    parts[#parts + 1] = data:sub(from)
    return table.concat(parts)
  end
  return editor
end

-- SPECIALISTS (Jan, 2026-12-16, after a game: "there just was not enough
-- space to build" for Body): a new plot for Body, the middle hospital, which
-- had the least land (one plot on its side, 216 tiles; Mind three, Lab
-- four). The garden between Body's north wing and Lab's becomes a building
-- of 13 x 15 floor tiles joined to Body's wing: Body's east wall there is
-- only a dividing wall, which the game takes down when Body buys the plot
-- (the wing grows to the east), and the plot touches no other land, so only
-- Body can buy it, no auction. The garden's dead-end road goes (the main
-- road's kerb runs on). Plot 12: 0 to 11 are the map's own.
levels.MAP_PATCHES.specialists_body_plot = function(map)
  local PLOT, BODY = 12, 2
  local x0, x1, y0, y1 = 70, 82, 72, 86 -- the new floor
  -- (Only LEVEL.L32 as the original has it: 12 plot numbers, Body's wing
  -- with its east wall at x 70, the road through the garden.)
  if map.size() ~= 163948 or map.plot(69, 80) ~= BODY or map.plot(70, 80) ~= BODY or
      map.tile(70, 80)[5] ~= 113 or map.tile(77, 71)[3] ~= 4 or map.plot(76, 80) ~= 0 then
    return false
  end
  for y = 0, 127 do
    for x = 0, 127 do
      if map.plot(x, y) >= PLOT then return false end
    end
  end
  -- Wall pieces as on the hospitals (a plain piece, then window pairs).
  local function pattern(plain, a, b, n)
    local list = {plain}
    while #list + 2 <= n - 1 do
      list[#list + 1], list[#list + 2] = a, b
    end
    while #list < n do list[#list + 1] = plain end
    return list
  end
  local north = pattern(120, 122, 124, x1 - x0 + 1)
  local east = pattern(113, 115, 117, y1 - y0 + 1)
  local south = pattern(112, 114, 116, x1 - x0 + 1)
  local west = {121, 123, 125} -- (the 3 rows north of Body's wing)
  -- The floor: hospital, buildable (byte 5: 16 next to the east wall, as
  -- in Body's wing).
  for y = y0, y1 do
    for x = x0, x1 do
      local n = y == y0 and north[x - x0 + 1] or 0
      local w = x == x0 and y < 75 and west[y - y0 + 1] or 0
      map.set(x, y, {0, 0, 17, n, w, x == x1 and 16 or 0, w ~= 0 and 48 or 0, 0}, PLOT)
    end
  end
  -- Body's tiles by the old wall: nothing stops building next to it now.
  for y = 75, 86 do
    local t = map.tile(69, y)
    t[6] = 0
    map.set(69, y, t)
  end
  -- The outside of the walls (the plot's: grass while nobody owns it): east,
  -- south, the paved strip along the north.
  for y = y0, y1 do
    map.set(x1 + 1, y, {0, 0, 8, 0, east[y - y0 + 1], y == y1 and 17 or 1, y == y1 and 24 or 48, 16}, PLOT)
  end
  for x = x0, x1 do
    map.set(x, y1 + 1, {0, 0, 10, south[x - x0 + 1], 0, x == x1 and 17 or 1, 0, 16}, PLOT)
    map.set(x, y0 - 1, {0, 0, 6, 0, 0, 17, 0, 16}, PLOT)
  end
  map.set(x1 + 1, y1 + 1, {0, 0, 9, 0, 0, 1, 0, 16}, PLOT)
  map.set(x1 + 1, y0 - 1, {0, 0, 7, 0, 0, 17, 32, 16}, PLOT)
  -- The dead-end road's mouth: kerb like the rest of the main road's.
  for x = 76, 79 do map.set(x, 70, {0, 0, 10, 0, 0, 17, 0, 16}) end
  return true
end

--! The map data `data` of level `def` with its patch (if any), and whether
--! it was patched.
function levels.patchMap(def, data)
  local patch = def.map_patch and levels.MAP_PATCHES[def.map_patch]
  if not patch or type(data) ~= "string" then return data, false end
  local map = mapEditor(data)
  if not patch(map) then return data, false end
  return map.result(), true
end

--! A level's name for `players`: its own, or its original map's (the
--! NET<players>.DAT index), or nil.
function levels.levelName(app, players, level)
  local def = levels.LEVELS[levels.clamp(level)]
  if def.name then return def.name end
  local _, digits = levels.parseLevelId(levels.levelId(math.min(players, 4), level))
  local ok, index = pcall(app.fs.readContents, app.fs, "Levels", "NET" .. digits:sub(1, 1) .. ".DAT")
  if not ok or not index then return nil end
  local block = index:match("#" .. digits .. "[^#]*")
  local name = block and block:match("&0[ \t]*([^\r\n]+)")
  return name and (name:gsub("%s+$", "")) or nil
end

--! Where each player's hospital lies on the map of a level for `players`:
--! {[player] = {x, y}}, the map's starting camera tiles (the same map file
--! Map:load uses), or nil if the file cannot be read.
function levels.hospitalTiles(app, players, level)
  local ok, data = pcall(app.readDataFile, app, "Levels", levels.mapFile(app, players, level))
  if not ok or type(data) ~= "string" then return nil end
  -- (th_map.cpp: Theme Hospital's 128 x 128 layout, or a bigger map's with a
  -- 16 byte header first: "CTHMAP1", the width and the height. The player
  -- count is the first byte; the camera tiles follow the tiles and the plot
  -- numbers, two bytes each, y * width + x; those of players 5 to 8 after
  -- the heliports.)
  local base, w, h = 0, 128, 128
  if data:sub(1, 8) == "CTHMAP1\0" then
    w, h = data:byte(9) + data:byte(10) * 256, data:byte(11) + data:byte(12) * 256
    base = 16
  end
  local camera = base + 34 + w * h * 10 + 2 -- (0 based: 163876 on 128 x 128)
  local function at(i) return i <= 4 and camera + 2 * (i - 1) + 1 or camera + 16 + 2 * (i - 5) + 1 end
  if #data < at(players) + 1 then return nil end
  local tiles = {}
  for i = 1, players do
    local lo, hi = data:byte(at(i), at(i) + 1)
    local index = hi * 256 + lo
    tiles[i] = {index % w, math.floor(index / w)}
  end
  return tiles
end

--! A race of teams: which hospital each player (or each colour: a hospital
--! its players share) gets, so that the members of a team are neighbours.
--! Teams choose in team order: of all the ways to give each team its
--! hospitals, the one with the smallest sum of squared distances between
--! team mates (all teams) wins; the first one in order on a tie. Team members
--! get their hospitals in the given order. Without `tiles`, the lowest team
--! gets the first hospitals.
--!param peers (table) the peer (or colour) numbers in start order
--!param teams (table) peer -> team (1 to 4)
--!param tiles (table) levels.hospitalTiles, or nil
--!param fixed (table) a level's own hospitals for its teams (team_hospitals:
--! {{index, ...}, ...}, the lowest team the first set), or nil; used when
--! the teams are as many and as big as its sets
--!return peer -> hospital index
function levels.teamSeats(peers, teams, tiles, fixed)
  local n = #peers
  local order, members = {}, {}
  for _, p in ipairs(peers) do
    local t = teams[p] or 1
    if not members[t] then
      members[t] = {}
      order[#order + 1] = t
    end
    local list = members[t]
    list[#list + 1] = p
  end
  table.sort(order)
  if fixed and #fixed == #order then
    local fits = true
    for k, team in ipairs(order) do fits = fits and #fixed[k] == #members[team] end
    if fits then
      local seats = {}
      for k, team in ipairs(order) do
        for j, p in ipairs(members[team]) do seats[p] = fixed[k][j] end
      end
      return seats
    end
  end
  local function spread(set)
    local sum = 0
    for i = 1, #set do
      for j = i + 1, #set do
        local a, b = tiles[set[i]], tiles[set[j]]
        local dx, dy = a[1] - b[1], a[2] - b[2]
        sum = sum + dx * dx + dy * dy
      end
    end
    return sum
  end
  local best, best_cost
  local taken, sets = {}, {}
  -- Team k (in `order`) takes every set of its size from the hospitals the
  -- teams before it left, in increasing order.
  local function try(k, set, from, cost)
    if k > #order then
      if not best_cost or cost < best_cost then
        best, best_cost = {}, cost
        for i, s in ipairs(sets) do best[i] = {(table.unpack or unpack)(s)} end
      end
      return
    end
    if #set == #members[order[k]] then
      sets[k] = set
      try(k + 1, {}, 1, cost + (tiles and spread(set) or 0))
      sets[k] = nil
      return
    end
    for i = from, n do
      if not taken[i] then
        taken[i] = true
        set[#set + 1] = i
        try(k, set, i + 1, cost)
        set[#set] = nil
        taken[i] = nil
      end
    end
  end
  try(1, {}, 1, 0)
  local seats = {}
  for k, team in ipairs(order) do
    for j, p in ipairs(members[team]) do seats[p] = best[k][j] end
  end
  return seats
end

--! Put level `level`'s content into `config` (the multiplayer map's level
--! config): the sections above from `campaign` (the campaign level's
--! config), the starting money, and the goals. The value goal is set later
--! by levels.setValueGoal, once the map's plots are known.
--!param players (number) how many hospitals (2 .. 4)
function levels.apply(config, campaign, level, players)
  local def = levels.LEVELS[levels.clamp(level)]
  for _, key in ipairs(FROM_CAMPAIGN) do
    config[key] = campaign[key]
  end
  -- Earthquakes: the level's own ({start month, end month, severity}), else
  -- the map's, else the campaign level's (the multiplayer maps 0 and 1 have
  -- none, so TEAM TOWN and CROSSROADS had no earthquake at all).
  if def.quakes then
    config.quake_control = {}
    for n, quake in ipairs(def.quakes) do
      config.quake_control[n - 1] = {StartMonth = quake[1], EndMonth = quake[2], Severity = quake[3]}
    end
  elseif not (config.quake_control and config.quake_control[0]) and campaign.quake_control then
    config.quake_control = campaign.quake_control
  end
  -- Every level but the first has the training room from the start (with
  -- its projector, lecture chairs, skeleton and bookcase): the staff to hire
  -- are few, so training must begin early. (object numbers: TheApp.objects)
  if levels.clamp(level) > 1 then
    for _, thob in ipairs({36, 37, 56, 60}) do
      local spec = config.objects and config.objects[thob]
      if spec then spec.StartAvail, spec.AvailableForLevel = 1, 1 end
    end
  end
  -- (a multiplayer map's level number is no campaign town: `town` is used)
  config.town = {StartCash = def.cash, StartRep = 500, InterestRate = 100, OverdraftDiff = 200}
  local g = def.goals
  local function goal(criterion, value, group, bound, max_min)
    return {Criteria = criterion, MaxMin = max_min or 1, Value = value, Group = group, Bound = bound or 0}
  end
  config.win_criteria = {
    [0] = goal(REPUTATION, g.reputation, 1),
    goal(BALANCE, g.balance, 1),
    goal(VALUE, g.value, 1),
    goal(NUM_CURED, g.cured, 1),
    goal(PERCENTAGE_CURED, g.cure_rate, 1),
  }
  -- Out of the race (or the team in trouble) at a year end: deep in debt,
  -- killing half the patients, or a reputation below 100 (warned below 200).
  config.lose_criteria = {
    [0] = goal(BALANCE, -20000, 1, -15000, 0),
    goal(PERCENTAGE_KILLED, 50, 2, 40),
    goal(REPUTATION, 100, 3, 200, 0),
  }
  config.mp_level = levels.clamp(level)
  if def.scenario then levels.SCENARIOS[def.scenario].apply(config, players or 2, def) end
end

--! The value goal: what the biggest of the players' starting plots is worth
--! (with the 20000 every hospital starts with) plus the level's amount.
--!param map (Map) loaded, with the plots counted
function levels.setValueGoal(map)
  local config = map.level_config
  local def = levels.LEVELS[config.mp_level]
  local start = 0
  for plot = 1, map.th:getPlayerCount() do
    start = math.max(start, map:getParcelPrice(plot) + 20000)
  end
  -- (rounded up to $5,000)
  local goal = math.ceil((start + def.goals.value) / 5000) * 5000
  for _, crit in pairs(config.win_criteria) do
    if crit.Criteria == VALUE then crit.Value = goal end
  end
end


-- Level 6, "Emergency!" -------------------------------------------------------
--
-- Year one is the emergency season: four times a month the helicopter brings
-- emergency patients to the hospitals in turn: pharmacy, inflation and
-- psychiatry cases from month 2 (pharmacy ones least, the easy ones),
-- operating theatre cases from May, slack tongues and broken bones (research
-- first) from June. In May every hospital
-- gets a slack tongue emergency (announced in March), so the clinic must be
-- researched quickly. An emergency's disease counts as discovered for the
-- hospital it comes to. Fewer patients walk in meanwhile. From the second
-- year epidemics come in waves, every two or three months to every hospital.
-- Rats are about all the time. Plenty of consultants to hire at first, only
-- juniors from month 9. Refusing an emergency costs reputation; losing
-- patients to emergencies is forgiven more than on the other levels.
--
-- The events run in World:onEndDay (levels.onEndDay), so in the lockstep
-- simulation of every peer, with the game's own random numbers.

--! The emergencies' diseases (expertise ids, diseases/*.lua) by the room
--! that cures them: how many victims, the share that must be saved, and the
--! bonus per patient saved.
local EMERGENCY_KINDS = {
  -- uncommon cold, transparency, sleeping illness, the squits, gut rot
  pharmacy = {illnesses = {16, 15, 13, 29, 33}, min = 2, max = 4, win = 50, bonus = 500},
  inflation = {illnesses = {2}, min = 2, max = 4, win = 50, bonus = 600}, -- bloaty head
  psychiatry = {illnesses = {4, 22}, min = 2, max = 5, win = 50, bonus = 700}, -- king complex, tv personalities
  theatre = {illnesses = {18, 19}, min = 1, max = 3, win = 50, bonus = 1500}, -- spare ribs, kidney beans
  -- slack tongue clinic, fracture clinic (both researched)
  clinics = {illnesses = {7, 9}, min = 3, max = 6, win = 60, bonus = 1000},
}
--! How often each kind comes, from month `from` on (weights): the pharmacy
--! is the easy one, so it comes least; the operating theatre from May.
local EMERGENCY_PHASES = {
  {from = 2, weights = {pharmacy = 2, inflation = 4, psychiatry = 4}},
  {from = 5, weights = {pharmacy = 1, inflation = 2, psychiatry = 3, theatre = 4}},
  {from = 6, weights = {pharmacy = 1, inflation = 2, psychiatry = 2, theatre = 3, clinics = 2}},
}
local EMERGENCY_LAST_MONTH = 12
--! Days of each month that bring an emergency: one in each range.
local EMERGENCY_DAYS = {{3, 8}, {10, 15}, {17, 22}, {24, 28}}
--! The slack tongue emergency every hospital gets in May (expertise id 7),
--! announced at the start of March. A hospital busy then gets it as soon as
--! it is free (until the end of July). No other emergencies in May before it.
local SLACK_TONGUE = {illness = 7, month = 5, day = 5, until_month = 7, warn_month = 3,
    min = 4, max = 6, win = 60, bonus = 1000}
local EPIDEMIC_FIRST_MONTH = 14
local EPIDEMIC_DAYS = {60, 90}       -- between waves
local EPIDEMIC_PATIENTS = {2, 3}     -- per hospital and wave
local RAT_SWARM_DAYS = {45, 75}      -- between swarms, each to the next hospital
local RAT_SWARM_SIZE = {3, 5}

--! A hiring list with many consultants first, then only juniors (every
--! hospital has its own, World:staffPool); nurses, handymen and
--! receptionists vary. (An entry with Month = m is used for the list from
--! month m + 1 on.)
local function staffLevels()
  local result = {}
  local months = {0, 3, 5, 8, 11, 14, 17, 20, 23}
  for i, month in ipairs(months) do
    local juniors_only = month >= 8
    result[i - 1] = {
      Month = month,
      Doctors = 6,
      Nurses = 3 + math.random(0, 1),
      Handymen = 1 + math.random(0, 1),
      Receptionists = 1 + math.random(0, 1),
      ShrkRate = 3, SurgRate = 3, RschRate = 4,
      -- One in two doctors a consultant at first (none junior); then all junior.
      ConsRate = juniors_only and 0 or 2,
      JrRate = juniors_only and 1 or 0,
    }
  end
  return result
end

levels.SCENARIOS = {
  emergency = {
    apply = function(config, players)
      -- The level's own events (levels.onEndDay) instead of the campaign's emergencies.
      config.emergency_control = {[0] = {StartMonth = 0, EndMonth = 0, Min = 0, Max = 0, Illness = 0,
          PercWin = 0, Bonus = 0}}
      config.mp_events = "emergency"
      -- Few patients walk in during the emergency season (per hospital; the
      -- first month counts twice, see World:onEndMonth), more from month 13.
      config.popn = {
        [0] = {Month = 0, Change = 2},
        {Month = 1, Change = 1},
        {Month = 3, Change = 0},
        {Month = 12, Change = 2},
        {Month = 17, Change = 0},
        {Month = 30, Change = 1},
        {Month = 32, Change = 0},
      }
      config.staff_levels = staffLevels()
      -- More rats (Hospital:onEndDay; the defaults are 0.05, 0.5 and 200).
      config.mp_rats = {chance = 0.15, litter = 1.0, tiles_per_rat = 100}
      -- Refusing (or not answering) an emergency fax.
      config.mp_refused_emergency = -15
      -- Deaths from emergencies are expected: a hospital fails a year end
      -- only when it kills more than 70 % (warning from 60 %).
      for _, crit in pairs(config.lose_criteria) do
        if crit.Criteria == PERCENTAGE_KILLED then crit.Value, crit.Bound = 70, 60 end
      end
    end,
  },
}

local function between(range)
  return math.random(range[1], range[2])
end

--! An emergency for `hospital`, of disease `disease` (the victims, share to
--! save and bonus from `spec`: a phase or SLACK_TONGUE).
local function makeEmergency(disease, spec)
  local most = math.min(spec.max, TheApp.diseases[disease.id].emergency_number or spec.max)
  return {
    disease = disease,
    victims = math.random(math.min(spec.min, most), most),
    bonus = spec.bonus,
    percentage = spec.win / 100,
    killed_emergency_patients = 0,
    cured_emergency_patients = 0,
  }
end

local function diseaseOf(world, illness)
  for _, disease in ipairs(world.available_diseases) do
    if disease.expertise_id == illness then return disease end
  end
end

--! An emergency of month `month`: a kind by the weights of the phase begun
--! last, then one of its diseases (kinds without one on the level left out).
local function pickEmergency(world, month, phases)
  local phase
  for _, p in ipairs(phases or EMERGENCY_PHASES) do
    if p.from <= month then phase = p end
  end
  if not phase then return nil end
  local kinds, total = {}, 0
  -- (In a fixed order: pairs() would not be the same on every computer.)
  for _, name in ipairs({"pharmacy", "inflation", "psychiatry", "theatre", "clinics"}) do
    local weight, kind = phase.weights[name], EMERGENCY_KINDS[name]
    if weight then
      local diseases = {}
      for _, illness in ipairs(kind.illnesses) do
        diseases[#diseases + 1] = diseaseOf(world, illness)
      end
      if #diseases > 0 then
        kinds[#kinds + 1] = {kind = kind, weight = weight, diseases = diseases}
        total = total + weight
      end
    end
  end
  if total == 0 then return nil end
  local roll = math.random(1, total)
  for _, k in ipairs(kinds) do
    if roll <= k.weight then
      return makeEmergency(k.diseases[math.random(1, #k.diseases)], k.kind)
    end
    roll = roll - k.weight
  end
end

--! Start `emergency` in `hospital` if it can take one (helipad, staffed
--! desk): its disease becomes known there first, so it can be treated.
--!return (boolean) whether it started
local function startEmergency(hospital, emergency)
  if not (hospital:getHeliportSpawnPosition() and hospital:hasReceptionDesk(true)) then return false end
  local casebook = hospital.disease_casebook[emergency.disease.id]
  if casebook and not casebook.discovered then hospital.research:discoverDisease(emergency.disease) end
  return not hospital:createEmergency(emergency)
end

local function busy(hospital)
  return hospital.mp_place or hospital.mp_opening or hospital.emergency or hospital.epidemic
end

--! The next hospital in turn that can take an emergency gets one.
--!return (boolean) whether one did
local function sendEmergency(world, month, phases)
  for _ = 1, world.mp_coop.players do
    local hospital = world:_coopTurn("level_emergency")
    if not busy(hospital) then
      local emergency = pickEmergency(world, month, phases)
      if emergency and startEmergency(hospital, emergency) then return true end
    end
  end
  return false
end

--! The May slack tongue emergency to every hospital still waiting for it
--! that can take it now.
local function sendSlackTongue(world, state)
  local disease = diseaseOf(world, SLACK_TONGUE.illness)
  if not disease then state.slack_pending = {} return end
  for index = 1, world.mp_coop.players do
    local hospital = world.hospitals[index]
    if state.slack_pending[index] and not busy(hospital) and
        startEmergency(hospital, makeEmergency(disease, SLACK_TONGUE)) then
      state.slack_pending[index] = nil
    end
  end
end

--! A contagious disease for an epidemic in `hospital`: one it has discovered
--! if there is one (so it can be diagnosed), else any.
local function epidemicDisease(world, hospital)
  local known, any = {}, {}
  for _, disease in ipairs(world.available_diseases) do
    if disease.contagious then
      any[#any + 1] = disease
      local casebook = hospital.disease_casebook[disease.id]
      if casebook and casebook.discovered then known[#known + 1] = disease end
    end
  end
  local list = #known > 0 and known or any
  return #list > 0 and list[math.random(1, #list)] or nil
end

--! A wave: every hospital that is open and not busy gets a few contagious
--! patients walking in, the start of an epidemic.
local function epidemicWave(world)
  local started = 0
  for index = 1, world.mp_coop.players do
    local hospital = world.hospitals[index]
    if not busy(hospital) and not hospital.epidemics_disabled and hospital.opened and
        #hospital.future_epidemics_pool == 0 and hospital:hasReceptionDesk(true) and
        #world.spawn_points > 0 then
      local disease = epidemicDisease(world, hospital)
      if disease then
        for _ = 1, between(EPIDEMIC_PATIENTS) do
          local patient = world:newEntity("Patient", 2, 1)
          patient:setDisease(disease)
          patient:setNextAction(SpawnAction("spawn", world:spawnPointFor(hospital)))
          patient:setHospital(hospital)
          hospital:addToEpidemic(patient)
        end
        started = started + 1
      end
    end
  end
  return started
end

--! A swarm of rats in the next hospital in turn (with holes for them).
local function ratSwarm(world)
  -- (Only when the host allowed rat attacks, the room's game option; Jan,
  -- 2026-11-28: a swarm came although he had switched rat attacks off.)
  if not (world.mp_coop and world.mp_coop.rats_on) then return 0 end
  local hospital = world:_coopTurn("level_rats")
  if not hospital.opened then return 0 end
  hospital:mpAddRatholes(3)
  local spawned = 0
  for _ = 1, between(RAT_SWARM_SIZE) do
    if hospital:spawnRat() then spawned = spawned + 1 end
  end
  if spawned > 0 then
    MultiplayerSession.tellPlayer(world, hospital, _S.multiplayer_window.level_rats_notice)
  end
  return spawned
end

--! Level 6's events, at the end of every day.
local function emergencyDay(world)
  local state = world.mp_level_events
  if not state then
    state = {days_to_wave = nil, days_to_rats = between(RAT_SWARM_DAYS)}
    world.mp_level_events = state
  end
  local date = world.game_date
  local month, day = date:monthOfGame(), date:dayOfMonth()
  -- Four times a month, on days chosen at the start of the month.
  if state.month ~= month then
    state.month = month
    state.waiting = 0
    state.emergency_days = {}
    for i, range in ipairs(EMERGENCY_DAYS) do state.emergency_days[i] = math.random(range[1], range[2]) end
    if month == SLACK_TONGUE.warn_month then
      MultiplayerSession.tellOthers(world, nil, _S.multiplayer_window.level_slack_tongue_warning)
    end
  end
  -- The slack tongue emergency of May, to every hospital.
  if month == SLACK_TONGUE.month and day == SLACK_TONGUE.day then
    state.slack_pending = {}
    for index = 1, world.mp_coop.players do state.slack_pending[index] = true end
  end
  if state.slack_pending then
    if month > SLACK_TONGUE.until_month then
      state.slack_pending = nil
    else
      sendSlackTongue(world, state)
    end
  end
  -- An emergency nobody can take on its day (each hospital has one at a
  -- time) waits for the first hospital that is free, until the month ends.
  if month >= EMERGENCY_PHASES[1].from and month <= EMERGENCY_LAST_MONTH and
      not (month == SLACK_TONGUE.month and day <= SLACK_TONGUE.day) then
    for _, d in ipairs(state.emergency_days) do
      if day == d then state.waiting = (state.waiting or 0) + 1 end
    end
    while (state.waiting or 0) > 0 and sendEmergency(world, month) do
      state.waiting = state.waiting - 1
    end
  end
  if month >= EPIDEMIC_FIRST_MONTH then
    state.days_to_wave = (state.days_to_wave or 1) - 1
    if state.days_to_wave <= 0 then
      epidemicWave(world)
      state.days_to_wave = between(EPIDEMIC_DAYS)
    end
  end
  state.days_to_rats = state.days_to_rats - 1
  if state.days_to_rats <= 0 then
    ratSwarm(world)
    state.days_to_rats = between(RAT_SWARM_DAYS)
  end
end


-- Level 7, "Cutthroat" -------------------------------------------------------
--
-- A race with level 8's rooms and research, made for the dirty tricks
-- (mp_sabotage.lua). A truce until March; then the tricks unlock by what
-- they hit (sabotage.unlockMonth), level 3 of each from the second year.
-- Each month one trick costs half price (the trick of the month), the last
-- hospital in the race pays half for every trick and the leader half as
-- much again (sabotage.price). Things worth a trick: job fairs bring
-- specialists to the shared hiring list (months 4, 10, 16, 22: headhunters
-- poach them), race emergencies come to every hospital at once (months 8,
-- 14, 20: the first to save every patient gets a bonus), the first to
-- discover the X-ray, scanner or blood machine gets a breakthrough bonus (not
-- by espionage), the hospital that cures the most patients in a quarter
-- gains reputation (a smear campaign takes patients away), attack rats
-- shot pay a bounty, machines wear out faster (the evil handyman), and four
-- earthquakes shake every hospital.
-- In co-op the same events run, without the tricks.

--! When each trick can first be bought (month of the game), and the month
--! level 3 of every trick can (a truce until then: none before month 3).
local TRICK_UNLOCK = {rats = 3, smear = 3, boiler = 3, handyman = 6, epidemic = 6, espionage = 6,
    litter_bomb = 6, emergency = 9, headhunter = 9}
local TRICK_TOP_LEVEL_MONTH = 13
--! The trick of the month, from month 3 on, round and round.
local TRICK_ROTATION = {"rats", "smear", "boiler", "handyman", "epidemic", "espionage", "emergency",
    "headhunter"}
local TRICK_ROTATION_FROM = 3
--! Price factors: the trick of the month, the last hospital in the race and
--! the leader (by how close they are to the goals at the start of the month).
local PRICE_OF_THE_MONTH, PRICE_LAST, PRICE_LEADER = 0.5, 0.5, 1.5
--! Months whose hiring list has the specialists.
local JOB_FAIRS = {4, 10, 16, 22}
--! Race emergencies: months, the day they come, the bonus to the first
--! hospital to save every patient.
local RACE_EMERGENCY_MONTHS = {8, 14, 20}
local RACE_EMERGENCY_DAY = 3
local RACE_BONUS, RACE_REPUTATION = 10000, 20
--! The emergencies of the first year, one a month for each hospital.
local CUTTHROAT_PHASES = {
  {from = 2, weights = {pharmacy = 2, inflation = 3, psychiatry = 3}},
  {from = 6, weights = {pharmacy = 1, inflation = 2, psychiatry = 2, theatre = 3, clinics = 2}},
}
local CUTTHROAT_EMERGENCY_LAST_MONTH = 12
--! The first discovery of these machines earns a bonus.
local BREAKTHROUGHS = {"x_ray", "scanner", "blood_machine"}
local BREAKTHROUGH_BONUS, BREAKTHROUGH_REPUTATION = 10000, 15
--! The quarter's best: reputation for the hospital that cured the most.
local QUARTER_REPUTATION = 15
--! Paid for every attack rat shot.
local RAT_BOUNTY = 100
--! Earthquakes: in a window of months, of a strength (Earthquake class).
local CUTTHROAT_QUAKES = {
  {StartMonth = 7, EndMonth = 9, Severity = 2},
  {StartMonth = 13, EndMonth = 16, Severity = 3},
  {StartMonth = 19, EndMonth = 22, Severity = 4},
  {StartMonth = 26, EndMonth = 30, Severity = 5},
}

--! A hiring list with few specialists, but many at the job fairs, for
--! `players` hospitals sharing it. (An entry with Month = m is used for the
--! list from month m + 1 on.)
local function cutthroatStaff(players)
  local result, i = {}, 0
  local function entry(month, fair)
    result[i] = {
      Month = month,
      Doctors = fair and 3 * players + 2 or 2 * players + 1,
      Nurses = 3 * players + math.random(0, players),
      Handymen = players + math.random(0, players),
      Receptionists = players + math.random(0, players),
      -- One in two of the fair's doctors a surgeon, a psychiatrist, a
      -- researcher; one in three a consultant. Otherwise few of them, and
      -- half the doctors junior.
      ShrkRate = fair and 2 or 10, SurgRate = fair and 2 or 10, RschRate = fair and 2 or 10,
      ConsRate = fair and 3 or 0,
      JrRate = fair and 0 or 2,
    }
    i = i + 1
  end
  entry(0, false)
  for _, month in ipairs(JOB_FAIRS) do
    entry(month - 1, true)
    entry(month, false)
  end
  return result
end

levels.SCENARIOS.cutthroat = {
  apply = function(config, players)
    -- The level's own emergencies (levels.onEndDay) instead of the campaign's.
    config.emergency_control = {[0] = {StartMonth = 0, EndMonth = 0, Min = 0, Max = 0, Illness = 0,
        PercWin = 0, Bonus = 0}}
    config.mp_events = "cutthroat"
    config.staff_levels = cutthroatStaff(players)
    -- The dirty tricks' schedule and prices (mp_sabotage.lua).
    config.mp_tricks = {unlock = TRICK_UNLOCK, top_level_month = TRICK_TOP_LEVEL_MONTH}
    config.mp_rat_bounty = RAT_BOUNTY
    -- Machines last three quarters as long.
    for _, spec in pairs(config.objects or {}) do
      if type(spec) == "table" and spec.StartStrength then
        spec.StartStrength = math.max(1, math.floor(spec.StartStrength * 3 / 4))
      end
    end
    config.quake_control = {}
    for n, quake in ipairs(CUTTHROAT_QUAKES) do
      config.quake_control[n - 1] = {StartMonth = quake.StartMonth, EndMonth = quake.EndMonth,
          Severity = quake.Severity}
    end
  end,
}

--! The hospitals still racing (all of them in co-op), in hospital order.
local function racing(world)
  local list = {}
  for index = 1, world.mp_coop.players do
    local hospital = world.hospitals[index]
    if hospital and not hospital.mp_place then list[#list + 1] = hospital end
  end
  return list
end

--! How close `hospital` is to the goals: the average of each goal's share
--! reached (0 .. 1), in a fixed order of goals.
local function goalScore(world, hospital)
  local conditions = world.endconditions
  local goals = conditions and conditions.win_goals and conditions.win_goals[1]
  if not goals then return 0 end
  local names = {}
  for name in pairs(goals) do names[#names + 1] = name end
  table.sort(names)
  local total = 0
  for _, name in ipairs(names) do
    local goal = goals[name]
    local value = conditions:goalAttribute(hospital, name) or 0
    local share
    if goal.max_min == 1 then
      share = goal.win_value > 0 and value / goal.win_value or 1
    else
      share = value <= goal.win_value and 1 or goal.win_value / math.max(value, 1)
    end
    total = total + math.max(0, math.min(1, share))
  end
  return #names > 0 and total / #names or 0
end

--! The leader and the last of the race (by hospital index): none when all
--! are as close to the goals. (A race of two teams ranks the teams: each
--! hospital counts with its team's average.)
local function rankRace(world)
  local ranks = {}
  local list = racing(world)
  if #list < 2 then return ranks end
  local team_sum, team_count = {}, {}
  for _, hospital in ipairs(list) do
    local team = world:mpTeam(hospital)
    if team then
      team_sum[team] = (team_sum[team] or 0) + goalScore(world, hospital)
      team_count[team] = (team_count[team] or 0) + 1
    end
  end
  local scores, best, worst = {}, nil, nil
  for _, hospital in ipairs(list) do
    local team = world:mpTeam(hospital)
    local share = team and team_sum[team] / team_count[team] or goalScore(world, hospital)
    local score = math.floor(share * 1000)
    scores[hospital] = score
    best = math.max(best or score, score)
    worst = math.min(worst or score, score)
  end
  if best == worst then return ranks end
  for _, hospital in ipairs(list) do
    local index = world:getHospitalIndex(hospital)
    if scores[hospital] == best then ranks[index] = "leader" end
    if scores[hospital] == worst then ranks[index] = "last" end
  end
  return ranks
end

local function tellAll(world, text)
  MultiplayerSession.tellOthers(world, nil, text)
end

--! The trick of month `month` in this game, or nil (before the rotation
--! starts, or no dirty tricks in this game). Only tricks the game allows
--! take turns (Jan, 2026-11-11: "rat attack costs half" while rats were off).
function levels.trickOfTheMonth(world, month)
  if month < TRICK_ROTATION_FROM then return nil end
  -- (The game's options as in sabotage.allowed, mp_sabotage.lua: keep the
  -- two in step.)
  local coop = world.mp_coop
  if not coop or coop.tricks_off then return nil end
  local rotation = {}
  for _, kind in ipairs(TRICK_ROTATION) do
    if kind ~= "rats" or coop.rats_on then rotation[#rotation + 1] = kind end
  end
  if #rotation == 0 then return nil end
  return rotation[(month - TRICK_ROTATION_FROM) % #rotation + 1]
end

--! The price factor of a trick for `buyer` this month on a level with its
--! own trick rules (1 elsewhere).
function levels.trickPriceFactor(world, buyer, kind)
  local state = world.mp_level_events
  if not (world.map.level_config.mp_tricks and state) then return 1 end
  local factor = 1
  -- (By the date: the notice of the month comes at the end of its first day.)
  if world.mp_coop and world.mp_coop.competitive and
      levels.trickOfTheMonth(world, world.game_date:monthOfGame()) == kind then
    factor = factor * PRICE_OF_THE_MONTH
  end
  local rank = state.ranks and state.ranks[world:getHospitalIndex(buyer)]
  if rank == "last" then factor = factor * PRICE_LAST
  elseif rank == "leader" then factor = factor * PRICE_LEADER end
  return factor
end

--! A race emergency for every hospital still waiting for this month's.
local function sendRaceEmergency(world, state)
  local race = state.race
  for index = 1, world.mp_coop.players do
    local hospital = world.hospitals[index]
    if race.pending[index] and not hospital.mp_place and not busy(hospital) then
      local emergency = makeEmergency(race.disease, race.spec)
      emergency.victims = race.victims
      emergency.mp_race = race.month
      if startEmergency(hospital, emergency) then race.pending[index] = nil end
    end
  end
end

--! A race emergency ended in `hospital` (Hospital:resolveEmergency): the
--! first to save every patient gets the bonus.
function levels.raceEmergencyResolved(hospital, emergency)
  local world = hospital.world
  local race = world.mp_level_events and world.mp_level_events.race
  if not race or race.month ~= emergency.mp_race or race.winner then return end
  if emergency.cured_emergency_patients < emergency.victims then return end
  race.winner = world:getHospitalIndex(hospital)
  hospital:receiveMoney(RACE_BONUS, _S.multiplayer_window.level7_race_bonus)
  MultiplayerSession.changeReputation(hospital, RACE_REPUTATION)
  tellAll(world, _S.multiplayer_window.level7_race_won:format(hospital.name, RACE_BONUS))
end

--! The first hospital to discover one of the BREAKTHROUGHS (not by
--! espionage, sabotage.spy) gets a bonus.
local function checkBreakthroughs(world, state)
  for _, id in ipairs(BREAKTHROUGHS) do
    local object = TheApp.objects and TheApp.objects[id]
    if state.breakthroughs[id] == nil then
      -- Open only when it is still to be researched by every hospital.
      local open = object ~= nil
      for index = 1, world.mp_coop.players do
        local progress = object and world.hospitals[index].research.research_progress[object]
        if not progress or progress.discovered then open = false end
      end
      state.breakthroughs[id] = open and "open" or false
    end
    if state.breakthroughs[id] == "open" then
      for _, hospital in ipairs(racing(world)) do
        local progress = hospital.research.research_progress[object]
        local spied = hospital.mp_spied and hospital.mp_spied[id]
        if state.breakthroughs[id] == "open" and progress and progress.discovered and not spied then
          state.breakthroughs[id] = world:getHospitalIndex(hospital)
          hospital:receiveMoney(BREAKTHROUGH_BONUS, _S.multiplayer_window.level7_breakthrough_bonus)
          MultiplayerSession.changeReputation(hospital, BREAKTHROUGH_REPUTATION)
          tellAll(world, _S.multiplayer_window.level7_breakthrough:format(hospital.name,
              object.name, BREAKTHROUGH_BONUS))
        end
      end
    end
  end
end

--! The quarter's best: the hospital that cured the most since the last one.
local function quarterRanking(world, state)
  local best, winners = 0, {}
  for _, hospital in ipairs(racing(world)) do
    local index = world:getHospitalIndex(hospital)
    local cured = (hospital.num_cured or 0) - (state.quarter_start[index] or 0)
    if cured > best then best, winners = cured, {hospital}
    elseif cured == best and cured > 0 then winners[#winners + 1] = hospital end
  end
  for _, hospital in ipairs(winners) do
    MultiplayerSession.changeReputation(hospital, QUARTER_REPUTATION)
    tellAll(world, _S.multiplayer_window.level7_quarter:format(hospital.name, best))
  end
  for index = 1, world.mp_coop.players do
    state.quarter_start[index] = world.hospitals[index].num_cured or 0
  end
end

local function isIn(list, value)
  for _, v in ipairs(list) do if v == value then return true end end
  return false
end

--! Level 7's events, at the end of every day.
local function cutthroatDay(world)
  local state = world.mp_level_events
  if not state then
    state = {breakthroughs = {}, quarter_start = {}}
    for index = 1, world.mp_coop.players do
      state.quarter_start[index] = world.hospitals[index].num_cured or 0
    end
    world.mp_level_events = state
  end
  local competitive = world.mp_coop.competitive
  local date = world.game_date
  local month, day = date:monthOfGame(), date:dayOfMonth()
  if state.month ~= month then
    state.month = month
    state.waiting = 0
    state.emergency_days = {}
    for i = 1, math.min(world.mp_coop.players, #EMERGENCY_DAYS) do
      state.emergency_days[i] = between(EMERGENCY_DAYS[i])
    end
    if competitive then
      state.ranks = rankRace(world)
      state.trick_of_month = levels.trickOfTheMonth(world, month)
      -- (No truce to end in a game without dirty tricks.)
      if month == TRICK_ROTATION_FROM and not world.mp_coop.tricks_off then
        tellAll(world, _S.multiplayer_window.level7_truce_over)
      end
      if state.trick_of_month then
        tellAll(world, _S.multiplayer_window.level7_trick_of_month:format(
            _S.multiplayer_window["sabotage_" .. state.trick_of_month]))
      end
    end
    if isIn(JOB_FAIRS, month) then tellAll(world, _S.multiplayer_window.level7_job_fair) end
    if month > 1 and (month - 1) % 3 == 0 then quarterRanking(world, state) end
  end
  if day == 25 and isIn(JOB_FAIRS, month + 1) then
    tellAll(world, _S.multiplayer_window.level7_job_fair_soon)
  end
  -- The first year's emergencies, each hospital in turn (not in a month of
  -- a race emergency).
  if month >= CUTTHROAT_PHASES[1].from and month <= CUTTHROAT_EMERGENCY_LAST_MONTH and
      not isIn(RACE_EMERGENCY_MONTHS, month) then
    for _, d in ipairs(state.emergency_days) do
      if day == d then state.waiting = (state.waiting or 0) + 1 end
    end
    while (state.waiting or 0) > 0 and sendEmergency(world, month, CUTTHROAT_PHASES) do
      state.waiting = state.waiting - 1
    end
  end
  -- A race emergency: the same one for every hospital (one busy then gets
  -- it as soon as it is free, until the month ends).
  if isIn(RACE_EMERGENCY_MONTHS, month) and day == RACE_EMERGENCY_DAY then
    local emergency = pickEmergency(world, math.max(month, CUTTHROAT_PHASES[#CUTTHROAT_PHASES].from),
        CUTTHROAT_PHASES)
    if emergency then
      local spec = {min = emergency.victims, max = emergency.victims, win = emergency.percentage * 100,
          bonus = emergency.bonus}
      state.race = {month = month, disease = emergency.disease, spec = spec, victims = emergency.victims,
          pending = {}}
      for index = 1, world.mp_coop.players do state.race.pending[index] = true end
      tellAll(world, _S.multiplayer_window.level7_race_emergency:format(RACE_BONUS))
    end
  end
  if state.race and state.race.month == month then sendRaceEmergency(world, state) end
  checkBreakthroughs(world, state)
end


-- Level 8, "Mount Everest" --------------------------------------------------
--
-- Six hospitals at the foot of the mountain. Earthquakes shake the valley
-- every four months for the first four years, a little harder each year
-- (every three months until 2026-11-21: Jan, too many to deal with), and
-- each sets off avalanches: from the day of its main shock injured climbers
-- come down to every hospital for ten days, more after a stronger one, on
-- top of the usual patients (Jan, 2026-11-21: the wave should follow the
-- quake; until 2026-11-26 the climbers came in April and October whatever
-- the earthquakes did). From the fifth year, with no more earthquakes, the
-- climbing seasons (April and October) bring about a hundred each within
-- the month. The hiring list starts with consultants; in the ninth month the
-- medical university in the capital collapses (players are warned in the
-- middle of the month), and from the second year until the end of the third
-- only junior doctors look for work. From the fourth year a new university
-- sends trained doctors again.

--! The climbing seasons, once the earthquakes are over (from month
--! SEASONS_FROM): months of the year, how many climbers each hospital gets
--! (one number per season, the same for all) over how many days.
local SEASON_MONTHS = {4, 10}
local SEASON_CLIMBERS = {90, 110}
local SEASON_DAYS = 28
local SEASONS_FROM = 49
--! After an earthquake's main shock: AVALANCHE_PER_SIZE injured climbers for
--! each point of its size (2 to 6) to every hospital, over AVALANCHE_DAYS
--! days (30 to 90; about 100 to 225 a year).
local AVALANCHE_PER_SIZE, AVALANCHE_DAYS = 15, 10
--! The doctors: the warning (month, day), juniors only from month
--! JUNIORS_FROM to JUNIORS_TO (the hiring list of a month is made at the end
--! of the month before).
local UNIVERSITY_WARNING = {month = 9, day = 15}
local JUNIORS_FROM, JUNIORS_TO = 13, 36
--! Earthquakes: one in each four months for the first four years, in March,
--! July and November (never in a climbing season's April or October; with
--! four months between them a window of two months could not miss both),
--! severity by year.
local QUAKE_EVERY, QUAKE_FIRST = 4, 3
local function everestQuakes()
  local quakes = {}
  local severity = {{2, 2, 3}, {3, 3, 4}, {3, 4, 5}, {4, 5, 6}}
  local per_year = 12 / QUAKE_EVERY
  for n = 0, 4 * per_year - 1 do
    local month = QUAKE_EVERY * n + QUAKE_FIRST
    quakes[n] = {StartMonth = month, EndMonth = month,
        Severity = severity[math.floor(n / per_year) + 1][n % per_year + 1]}
  end
  return quakes
end

--! The hiring list (every hospital has its own, World:staffPool; an entry
--! with Month = m is used for the lists from month m + 1 on): consultants
--! first, an ordinary mix until the end of the first year, only juniors in
--! years 2 and 3, then a different mix each quarter.
local function everestStaff()
  local result, i = {}, 0
  local function entry(month, doctors, cons_rate, jr_rate)
    result[i] = {
      Month = month,
      Doctors = doctors,
      Nurses = 5 + math.random(0, 3),
      Handymen = 2 + math.random(0, 2),
      Receptionists = 2 + math.random(0, 1),
      ShrkRate = 4, SurgRate = 4, RschRate = 4,
      ConsRate = cons_rate, JrRate = jr_rate,
    }
    i = i + 1
  end
  -- Months 1 to 3: about one junior in six doctors, the rest consultants.
  entry(0, 6, 1, 6)
  -- Months 4 to 12: mostly doctors (registrars), some of either.
  entry(3, 6, 4, 3)
  -- Years 2 and 3: juniors only, a few more of them.
  entry(JUNIORS_FROM - 1, 8, 0, 1)
  -- From year 4: each quarter a mix of its own.
  for month = JUNIORS_TO, 120, 3 do
    entry(month, 5 + math.random(0, 3), math.random(2, 6), math.random(2, 5))
  end
  return result
end

levels.SCENARIOS.everest = {
  apply = function(config, _)
    config.mp_events = "everest"
    config.staff_levels = everestStaff()
    config.quake_control = everestQuakes()
  end,
}

-- SPECIALISTS (mp_specialists.lua) ------------------------------------------

--! The hiring list: plenty of specialists (one doctor in three has each
--! specialty; a hospital sees only its role's, mp_specialists.filterProfile),
--! some consultants and juniors, about the same all game.
local function specialistsStaff()
  local result = {}
  for i = 0, 40 do
    result[i] = {
      Month = i * 3,
      Doctors = 6 + math.random(0, 2),
      Nurses = 5 + math.random(0, 3),
      Handymen = 2 + math.random(0, 2),
      Receptionists = 2 + math.random(0, 1),
      ShrkRate = 3, SurgRate = 3, RschRate = 3,
      ConsRate = 4, JrRate = 4,
    }
  end
  return result
end

levels.SCENARIOS.specialists = {
  apply = function(config, _, def)
    config.mp_events = "specialists"
    config.staff_levels = specialistsStaff()
    corsixth.require("mp_specialists").configure(config, def)
  end,
}

-- TRIAGE (mp_triage.lua): the rules hang off config.mp_triage; patients
-- cured is a goal of the whole team, so `cured` counts once per hospital.
levels.SCENARIOS.triage = {
  apply = function(config, players)
    config.mp_events = "triage"
    config.mp_triage = true
    for _, crit in pairs(config.win_criteria) do
      if crit.Criteria == NUM_CURED then crit.Value = crit.Value * players end
    end
  end,
}

--! An announcement for every player, shown `longer` times as long.
local function announce(world, text, longer)
  MultiplayerSession.tellOthers(world, nil, text, longer)
end

--! Level 8's events, at the end of every day.
local function everestDay(world)
  local state = world.mp_level_events
  if not state then
    state = {}
    world.mp_level_events = state
  end
  local date = world.game_date
  local month, day = date:monthOfGame(), date:dayOfMonth()
  local S = _S.multiplayer_window
  if month == UNIVERSITY_WARNING.month and day == UNIVERSITY_WARNING.day then
    announce(world, S.level_everest_university_warning, 3)
  end
  if day == 1 and month ~= state.month then
    state.month = month
    if month == JUNIORS_FROM then announce(world, S.level_everest_juniors_only, 3) end
    if month == JUNIORS_TO + 1 then announce(world, S.level_everest_doctors_back, 2) end
    -- A climbing season begins (once the earthquakes are over).
    if month >= SEASONS_FROM and isIn(SEASON_MONTHS, (month - 1) % 12 + 1) then
      local climbers = between(SEASON_CLIMBERS)
      state.season = {days = SEASON_DAYS, left = {}}
      for index = 1, world.mp_coop.players do state.season.left[index] = climbers end
      announce(world, S.level_everest_season:format(climbers), 2)
    end
  end
  -- An earthquake's main shock (Earthquake:tick: active, the warning over;
  -- it lasts its size times 16 hours, so at least one day's end): its
  -- avalanches send injured climbers, from today, in place of a season.
  local quake = world.earthquake
  if quake and quake.active and not quake.disabled and (quake.warning_timer or 1) <= 0 and
      state.avalanche_quake ~= quake.start_month then
    state.avalanche_quake = quake.start_month
    local injured = AVALANCHE_PER_SIZE * math.max(1, quake.size or 1)
    state.season = {days = AVALANCHE_DAYS, left = {}}
    for index = 1, world.mp_coop.players do state.season.left[index] = injured end
    announce(world, S.level_everest_avalanche:format(injured), 2)
  end
  -- The season's (or the avalanche's) climbers: each day an even share of
  -- those still to come, hospital by hospital (one that is not open or has
  -- no staffed desk loses them, as with any patient).
  local season = state.season
  if season then
    for index = 1, world.mp_coop.players do
      local hospital = world.hospitals[index]
      local left = season.left[index] or 0
      local today = math.ceil(left / season.days)
      if hospital and not hospital.mp_place then
        for _ = 1, today do world:spawnPatient(hospital) end
      end
      season.left[index] = left - today
    end
    season.days = season.days - 1
    if season.days <= 0 then state.season = nil end
  end
end

--! The level's events, at the end of every day (World:onEndDay).
function levels.onEndDay(world)
  if not world.mp_coop then return end
  local events = world.map.level_config.mp_events
  if events == "specialists" then return corsixth.require("mp_specialists").onEndDay(world) end
  if events == "triage" then return corsixth.require("mp_triage").onEndDay(world) end
  if events ~= "emergency" and events ~= "cutthroat" and events ~= "everest" then return end
  corsixth.require("mp_session")
  if events == "emergency" then emergencyDay(world)
  elseif events == "cutthroat" then cutthroatDay(world)
  else everestDay(world) end
end

return levels
