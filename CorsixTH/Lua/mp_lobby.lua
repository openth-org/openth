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

--! Client side of the multiplayer relay and lobby server (mp_server/).
--!
--! Keeps the connection, the room list and the state of the room we are in,
--! and starts the game when the server says so: same seed, level and
--! gameplay settings for everybody, then a MultiplayerSession that talks
--! through the same connection. Protocol: docs/multiplayer/protocol.md.
--!
--! The lobby is stored on the App (TheApp.mp_lobby), never in a save game.

class "MultiplayerLobby"

---@class MultiplayerLobby
---@operator call: MultiplayerLobby
local MultiplayerLobby = _G["MultiplayerLobby"] ---@type MultiplayerLobby

MultiplayerLobby.PROTOCOL = 1
MultiplayerLobby.DEFAULT_PORT = 47800

--! In a room every player picks a colour, the hospital they play in (the
--! same colour, the same hospital), and a team, who they win with (the same
--! team wins together, different teams race). What that makes is a mode: one
--! shared hospital; a hospital each, as a team (co-op); a hospital each,
--! racing to the level's goals (competitive); a race of two teams, a hospital
--! each (teams); a race of two teams, a hospital per team (teamshared); or
--! any other race of teams (mixed: 2 against 1 against 1, ...).
MultiplayerLobby.MODES = {"shared", "coop", "competitive", "teams", "teamshared", "mixed"}
--! (Up to 8 players in a room, so as many colours and teams; a level's map
--! has room for 4 hospitals, a few for 8: mp_levels.maxHospitals.)
MultiplayerLobby.PLACES = 8
--! Players a game may have: every place, and an assistant beside each person
--! (it plays its person's hospital and takes no place; Jan, 2026-11-28:
--! alone against seven bots, with an assistant). The server's MAX_PEERS.
MultiplayerLobby.PEERS = 16
MultiplayerLobby.COLOURS = 8
MultiplayerLobby.TEAMS = 8

--! Does a game of this mode have several hospitals (the co-op machinery:
--! world.mp_coop)?
function MultiplayerLobby.hospitalEach(mode)
  return mode ~= "shared" and mode ~= nil
end

--! Is a game of this mode a race (places, dirty tricks)?
function MultiplayerLobby.isRace(mode)
  return mode == "competitive" or mode == "teams" or mode == "teamshared" or mode == "mixed"
end

--! What players' colours and teams make (the server's derive_mode):
--!param seats (table) {{colour, team}, ...}
function MultiplayerLobby.deriveMode(seats)
  local colours, teams, nc, nt = {}, {}, 0, 0
  for _, s in ipairs(seats) do
    if not colours[s[1]] then colours[s[1]], nc = true, nc + 1 end
    if not teams[s[2]] then teams[s[2]], nt = true, nt + 1 end
  end
  if nc <= 1 then return "shared" end
  if nt == 1 then return "coop" end
  if nc == #seats and nt == #seats then return "competitive" end
  if nt == 2 and nc == #seats then return "teams" end
  if nt == 2 and nc == 2 then return "teamshared" end
  return "mixed"
end

--! A new game's hospitals from the players' colours and teams: a hospital
--! per colour; in a race of teams with several hospitals a team's are
--! neighbours (mp_levels.teamSeats), else they go in colour order.
--!param peers (table) the peers in start order
--!param colour_of (table) peer -> colour (1-4)
--!param team_of (table) peer -> team (1-4)
--!param tiles_for (function) hospital count -> mp_levels.hospitalTiles (or nil)
--!param level (number) the room's level, or nil: a level's own hospitals for
--! its teams (mp_levels team_hospitals, SPECIALISTS) come first
--!return {mode, count, peer_hospital = peer -> index, colours = index ->
--! colour, teams = index -> team (a race of teams: nil when every player
--! races alone)}
function MultiplayerLobby.layout(peers, colour_of, team_of, tiles_for, level)
  local seats, colours, colour_team, seen = {}, {}, {}, {}
  for _, p in ipairs(peers) do
    local c, t = colour_of[p] or 1, team_of[p] or 1
    seats[#seats + 1] = {c, t}
    if not seen[c] then
      seen[c] = true
      colours[#colours + 1] = c
      colour_team[c] = t
    end
  end
  table.sort(colours)
  local mode = MultiplayerLobby.deriveMode(seats)
  local result = {mode = mode, count = #colours, peer_hospital = {}, colours = {}}
  local index_of = {}
  local team_colours = {}
  for _, c in ipairs(colours) do
    local t = colour_team[c]
    team_colours[t] = (team_colours[t] or 0) + 1
  end
  local spread = false
  for _, n in pairs(team_colours) do spread = spread or n > 1 end
  if MultiplayerLobby.isRace(mode) and spread then
    local mp_levels = corsixth.require("mp_levels")
    local def = level and level <= mp_levels.COUNT and mp_levels.LEVELS[mp_levels.clamp(level)]
    index_of = mp_levels.teamSeats(colours, colour_team, tiles_for and tiles_for(#colours),
        def and def.team_hospitals)
  else
    for i, c in ipairs(colours) do index_of[c] = i end
  end
  for _, c in ipairs(colours) do result.colours[index_of[c]] = c end
  for _, p in ipairs(peers) do result.peer_hospital[p] = index_of[colour_of[p] or 1] end
  if MultiplayerLobby.isRace(mode) and mode ~= "competitive" then
    result.teams = {}
    for _, c in ipairs(colours) do result.teams[index_of[c]] = colour_team[c] end
  end
  return result
end

--! The lobby's name for a mode.
function MultiplayerLobby.modeLabel(mode)
  local S = _S.multiplayer_window
  if mode == "coop" then return S.mode_coop end
  if mode == "competitive" then return S.mode_competitive end
  if mode == "teams" then return S.mode_teams end
  if mode == "teamshared" then return S.mode_teamshared end
  if mode == "mixed" then return S.mode_mixed end
  return S.mode_shared
end

--! What a bot of this level is: "hard bot" (level: "easy", "normal" or
--! "hard"; nil is a normal one).
function MultiplayerLobby.botKind(level)
  local S = _S.multiplayer_window
  if level == "easy" then return S.bot_kind_easy end
  if level == "hard" then return S.bot_kind_hard end
  return S.bot_kind_normal
end

--! A bot's name with its level, as the lists show it: "Bot Agnes (hard bot)"
--! (Jan, 2026-11-12).
function MultiplayerLobby.botName(name, level)
  return _S.multiplayer_window.bot_named:format(name, MultiplayerLobby.botKind(level))
end

--! A player's name in capitals, as hospitals are named ("ANN + BEN"): Russian
--! and Ukrainian letters too (Lua's upper changes only A to Z, and "Алёна"
--! stayed as it was beside "JAN"). Other letters stay as they are: the
--! original bitmap font has few capitals with accents.
function MultiplayerLobby.capitals(text)
  text = text:upper()
  -- (U+0430 to U+043F, U+0440 to U+044F and U+0450 to U+045F, as UTF-8.)
  text = text:gsub("\208([\176-\191])", function(c) return "\208" .. string.char(c:byte() - 32) end)
  text = text:gsub("\209([\128-\143])", function(c) return "\208" .. string.char(c:byte() + 32) end)
  text = text:gsub("\209([\144-\159])", function(c) return "\208" .. string.char(c:byte() - 16) end)
  return (text:gsub("\210\145", "\210\144")) -- (Ukrainian ґ)
end

--! The mode of a running game, from its world.
function MultiplayerLobby.worldMode(world)
  if not (world and world.mp_coop) then return "shared" end
  if world.mp_coop.mode then return world.mp_coop.mode end
  if world.mp_coop.teams then
    return world.mp_coop.team_hospitals and "teamshared" or "teams"
  end
  return world.mp_coop.competitive and "competitive" or "coop"
end

-- Game speeds from slowest to fastest (World tick_rates); the server allows
-- speeds up to the room's max_speed.
MultiplayerLobby.SPEEDS = {"Slowest", "Slower", "Normal", "Max speed", "And then some more"}

--! The speed to ask the server for: "Pause", or `speed` capped at `max_speed`.
function MultiplayerLobby.clampSpeed(speed, max_speed)
  if speed == "Pause" then return speed end
  local rank, max_rank = nil, nil
  for i, s in ipairs(MultiplayerLobby.SPEEDS) do
    if s == speed then rank = i end
    if s == max_speed then max_rank = i end
  end
  if not rank then return max_speed or "Normal" end
  if max_rank and rank > max_rank then return max_speed end
  return speed
end

local speed_menu_keys = {["Pause"] = "pause", ["Slowest"] = "slowest", ["Slower"] = "slower",
    ["Normal"] = "normal", ["Max speed"] = "max_speed", ["And then some more"] = "and_then_some_more"}

--! A speed's name in the player's language, as the speed menu has it
--! without its key ("And then some more" stayed English in Russian).
function MultiplayerLobby.speedName(speed)
  local key = speed_menu_keys[speed]
  if not key then return speed end
  local text = _S.menu_options_game_speed[key]
  if type(text) == "userdata" then text = require("TH").stringProxy._unwrap(text) end
  -- (Without the place for its key, "(%1%)".)
  text = tostring(text):gsub("%(%%1%%%)", "")
  return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function encode_value(v)
  if v == true then v = 1 elseif v == false then v = 0 end
  return (tostring(v):gsub("[%%%s=]", function(c) return string.format("%%%02X", c:byte()) end))
end

local function decode_value(v)
  return (v:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end))
end

local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local b64_char, b64_value = {}, {}
for i = 0, 63 do
  b64_char[i] = B64:sub(i + 1, i + 1)
  b64_value[B64:byte(i + 1)] = i
end

--! Base64 (saves travel as text; no bit operations, for Lua 5.1 too).
function MultiplayerLobby.toBase64(data)
  local out, floor = {}, math.floor
  local pad = (3 - #data % 3) % 3
  data = data .. string.rep("\0", pad)
  for i = 1, #data, 3 do
    local a, b, c = data:byte(i, i + 2)
    local n = a * 65536 + b * 256 + c
    out[#out + 1] = b64_char[floor(n / 262144)] .. b64_char[floor(n / 4096) % 64] ..
        b64_char[floor(n / 64) % 64] .. b64_char[n % 64]
  end
  local text = table.concat(out)
  return text:sub(1, #text - pad) .. string.rep("=", pad)
end

function MultiplayerLobby.fromBase64(text)
  local out, floor = {}, math.floor
  local pad = #text:match("=*$")
  text = text:sub(1, #text - pad) .. string.rep("A", pad)
  for i = 1, #text - 3, 4 do
    local a, b, c, d = text:byte(i, i + 3)
    local n = b64_value[a] * 262144 + b64_value[b] * 4096 + b64_value[c] * 64 + b64_value[d]
    out[#out + 1] = string.char(floor(n / 65536), floor(n / 256) % 256, n % 256)
  end
  local data = table.concat(out)
  return data:sub(1, #data - pad)
end

--! Build one protocol line: verb plus fields in sorted key order.
function MultiplayerLobby.encode(verb, fields)
  local keys = {}
  for k in pairs(fields or {}) do keys[#keys + 1] = k end
  table.sort(keys)
  local parts = {verb}
  for _, k in ipairs(keys) do
    parts[#parts + 1] = k .. "=" .. encode_value(fields[k])
  end
  return table.concat(parts, " ")
end

--! Split a protocol line into its verb and fields (values stay strings).
function MultiplayerLobby.decode(line)
  local verb, rest = line:match("^(%S+) ?(.*)$")
  if not verb then return nil end
  local fields = {}
  for k, v in rest:gmatch("([%w_]+)=(%S*)") do
    fields[k] = decode_value(v)
  end
  return verb, fields
end

--! Split "host:port" (port optional).
function MultiplayerLobby.parseAddress(address)
  address = (address or ""):match("^%s*(.-)%s*$")
  local host, port = address:match("^%[(.+)%]:(%d+)$")
  if not host then host, port = address:match("^([^:]+):(%d+)$") end
  if not host then host = address end
  port = tonumber(port) or MultiplayerLobby.DEFAULT_PORT
  if host == "" then return nil end
  return host, port
end

--! What to download after a server turned this game version away (ERROR
--! build_mismatch naming the release it needs): {release, url}, or nil. Only
--! GitHub pages are offered, as the address goes to the web browser (openURL).
function MultiplayerLobby.downloadOffer(err)
  if not err or err.code ~= "build_mismatch" then return nil end
  local url = err.url
  if type(url) ~= "string" or not url:match("^https://github%.com/[%w%-%._/]+$") then return nil end
  return {release = err.release or "", url = url}
end

--! Identity of the Theme Hospital data's level files. Editions differ (the
--! GOG one and older downloads have other multiplayer maps and level
--! settings), and games with different ones drift apart. CRC-32 of each
--! FULLnn.SAM, NETnn.SAM and LEVEL.Ln file's name (upper case) and content, in
--! name order, as the server computes it (mp_server/corsixth_mp/builds.py);
--! "" if they cannot be read.
function MultiplayerLobby.dataId(app)
  app = app or TheApp
  if MultiplayerLobby.cached_data_id then return MultiplayerLobby.cached_data_id end
  local ok, id = pcall(function()
    local TH = require("TH")
    local files = app.fs:listFiles("Levels") or {}
    local names = {}
    for name in pairs(files) do
      if name:match("^FULL%d%d%.SAM$") or name:match("^NET%d%d%.SAM$") or name:match("^LEVEL%.L%d+$") then
        names[#names + 1] = name
      end
    end
    if #names == 0 then return "" end
    table.sort(names)
    local parts = {}
    for _, name in ipairs(names) do
      parts[#parts + 1] = name .. "\0" .. assert(app.fs:readContents("Levels", name))
    end
    return string.format("%08x", TH.CRC32File(table.concat(parts, "\0")))
  end)
  MultiplayerLobby.cached_data_id = ok and id or ""
  return MultiplayerLobby.cached_data_id
end

--! Identity of this game build: version, savegame version, Lua runtime and a
--! checksum of all Lua game code (line endings ignored, so a Windows and a
--! Linux install of the same code match). Players must have the same build,
--! or their simulations would drift apart.
function MultiplayerLobby.buildId(app)
  app = app or TheApp
  if MultiplayerLobby.cached_build then return MultiplayerLobby.cached_build end
  local runtime = rawget(_G, "jit") and "luajit" or _VERSION:gsub("Lua ", "lua")
  -- (Not the language: players in different languages play together. What
  -- depended on it, how many random numbers a staff description takes, uses
  -- the cosmetic ones in multiplayer, StaffProfile:randomiseOrganical.)
  local build = string.format("%s-sv%d-%s-mp%d-%s", app:getReleaseString(),
      app.savegame_version, runtime, MultiplayerLobby.PROTOCOL,
      MultiplayerLobby.luaChecksum(app:getFullPath({"Lua"}, true)))
  MultiplayerLobby.cached_build = build
  return build
end

--! The checksum of the Lua game code in a folder (ending with a separator):
--! CRC-32 of every .lua file's path and content (line endings ignored),
--! sorted by path, as 8 hexadecimal digits; the last part of a build id.
function MultiplayerLobby.luaChecksum(root)
  local lfs = require("lfs")
  local TH = require("TH")
  local files = {}
  local function walk(dir, rel)
    for name in lfs.dir(dir) do
      if name ~= "." and name ~= ".." then
        local path = dir .. name
        local mode = lfs.attributes(path, "mode")
        if mode == "directory" then
          walk(path .. package.config:sub(1, 1), rel .. name .. "/")
        elseif name:match("%.lua$") then
          files[#files + 1] = {rel .. name, path}
        end
      end
    end
  end
  walk(root, "")
  table.sort(files, function(a, b) return a[1] < b[1] end)
  local parts = {}
  for _, f in ipairs(files) do
    local fh = io.open(f[2], "rb")
    if fh then
      parts[#parts + 1] = f[1] .. "\0" .. fh:read("*a"):gsub("\r", "")
      fh:close()
    end
  end
  return string.format("%08x", TH.CRC32File(table.concat(parts, "\0")))
end

--!param params (table) Fields:
--!  transport (table)    object with :send(line), :receive() -> line or nil, :close()
--!  name      (string)   player name
--!  build     (string)   build id (default MultiplayerLobby.buildId())
--!  address   (string)   "host:port", for display
--!  log       (function) optional message logger
function MultiplayerLobby:MultiplayerLobby(params)
  self.transport = params.transport
  self.name = params.name
  self.build = params.build or MultiplayerLobby.buildId()
  self.address = params.address or ""
  self.log = params.log or function() end
  self.state = "connecting" -- connecting | connected | in_room | in_game | closed
  self.rooms = {}           -- from the last LIST
  self.rooms_pending = {}
  self.room = nil           -- JOINED fields
  self.players = {}         -- peer -> PLAYER fields, current room
  self.players_pending = {}
  self.summary = nil        -- LOBBY fields
  self.ready = false
  self.error = nil          -- last ERROR {code, text}
  self.chat = {}
  self.version = 0          -- incremented whenever something visible changes
  self.listeners = {}
  local hello = {proto = MultiplayerLobby.PROTOCOL, build = self.build, name = self.name,
      data = params.data or MultiplayerLobby.dataId()}
  if hello.data == "" then hello.data = nil end
  -- The game's language ("cs"): a bot's notes to its team are written in its
  -- team mates' language (server: _note_language).
  local app = rawget(_G, "TheApp")
  if app and app.strings and app.config and app.config.language then
    local ok, code = pcall(app.strings.getLangCode, app.strings, app.config.language)
    if ok and type(code) == "string" then hello.lang = code:lower() end
  end
  -- Extra fields, e.g. role/room/token for the server's headless referee.
  for k, v in pairs(params.hello or {}) do hello[k] = v end
  self.is_referee = hello.role == "referee"
  self.transport:send(MultiplayerLobby.encode("HELLO", hello))
end

--! Connect to a server. Blocks for at most `timeout` seconds.
--!return lobby, or nil and an error message
--!param hello (table) optional extra HELLO fields (the referee's role and token)
function MultiplayerLobby.connect(address, name, timeout, hello)
  corsixth.require("mp_transport")
  if not MultiplayerTransport.available() then
    return nil, "LuaSocket is not available in this build"
  end
  local host, port = MultiplayerLobby.parseAddress(address)
  if not host then return nil, "No server address" end
  local transport, err = MultiplayerTransport.join(host, port, timeout or 5)
  if not transport then return nil, tostring(err) end
  return MultiplayerLobby({transport = transport, name = name, hello = hello,
      address = host .. ":" .. port, log = print})
end

--! Start connecting to a server without waiting (the lobby window polls it
--! with MultiplayerLobby.pollConnect every frame).
--!return (table) the connection being made, or nil and why not
function MultiplayerLobby.startConnect(address, name, timeout)
  corsixth.require("mp_transport")
  if not MultiplayerTransport.available() then
    return nil, "LuaSocket is not available in this build"
  end
  local host, port = MultiplayerLobby.parseAddress(address)
  if not host then return nil, "No server address" end
  return {join = MultiplayerTransport.startJoin(host, port, timeout or 10), host = host, port = port,
      name = name}
end

--! A connection started by startConnect: nil while it is being made, the
--! lobby once it is, or false and why it failed.
function MultiplayerLobby.pollConnect(connecting)
  local transport, err = MultiplayerTransport.pollJoin(connecting.join)
  if transport == nil then return nil end
  if not transport then return false, tostring(err) end
  return MultiplayerLobby({transport = transport, name = connecting.name,
      address = connecting.host .. ":" .. connecting.port, log = print})
end

--! Register function(lobby, event, fields) called on every change.
function MultiplayerLobby:addListener(fn)
  self.listeners[#self.listeners + 1] = fn
end

function MultiplayerLobby:_changed(event, fields)
  self.version = self.version + 1
  for _, fn in ipairs(self.listeners) do fn(self, event, fields) end
end

function MultiplayerLobby:send(verb, fields)
  self.transport:send(MultiplayerLobby.encode(verb, fields))
end

--! Read and handle everything that has arrived. Before the game starts the
--! lobby reads the connection itself; during the game the session does and
--! hands the server's messages to handleLine().
function MultiplayerLobby:poll()
  if self.state == "in_game" or self.state == "closed" then return end
  while true do
    local line = self.transport:receive()
    if not line then break end
    self:handleLine(line)
    if self.state == "in_game" then break end -- the session reads from now on
  end
  if self.transport.closed and self.state ~= "closed" then
    self.state = "closed"
    self.error = self.error or {code = "closed", text = "Connection to the server lost"}
    self:_changed("closed")
  end
end

--! Keep the connection alive while another window stands in for the lobby's
--! (the level browser, Load MP game): read and answer what has arrived, the
--! server's PINGs among it (it closes a connection silent for 20 seconds:
--! players browsing the levels for a while lost theirs, 3 December 2026).
--! Returns the lobby, if there is one.
function MultiplayerLobby.keepAlive()
  local lobby = TheApp and TheApp.mp_lobby
  if lobby and (lobby.state == "connected" or lobby.state == "in_room") then lobby:poll() end
  return lobby
end

function MultiplayerLobby:handleLine(line)
  local verb, f = MultiplayerLobby.decode(line)
  if not verb then return end
  local handler = self["_on" .. verb]
  if handler then
    handler(self, f)
  else
    self.log("multiplayer: ignoring " .. verb)
  end
end

-- Requests ------------------------------------------------------------------

function MultiplayerLobby:refreshRooms() self:send("LIST") end

--! The app is briefly behind another one (true; a phone pauses the game
--! then) or back (false): the server waits longer for this player meanwhile
--! instead of closing a silent connection (Jan, 2026-12-22: his room was
--! gone after he attached a screenshot). Only to a server that takes it.
function MultiplayerLobby:setAway(away)
  if not self.server_takes_away or self.state == "closed" then return end
  away = away and true or false
  if away == (self.away or false) then return end
  self.away = away
  self:send("AWAY", {on = away and 1 or 0})
end

--!param opts (table) room, password, max, mode, level, difficulty, speed_control
function MultiplayerLobby:createRoom(opts)
  self.error = nil
  -- Continuing a saved game: the room gets its mode, level and hospitals,
  -- and this game sends the save when the host starts (_onSTART).
  local save = opts.continue_save
  opts.continue_save = nil
  self.continue_save = save
  if save then
    local info = save.info
    opts["continue"] = 1
    opts.step = info.step
    opts.date = info.date
    opts.mode = info.mode
    opts.level = info.level
    opts.difficulty = info.difficulty
    opts.seats = info.hospitals
    opts.seat_colours = info.colours
    opts.seat_teams = info.teams
    opts.max = math.max(2, tonumber(info.players) or 2)
  else
    -- (The server gives newcomers colours up to this many.)
    opts.hospitals = corsixth.require("mp_levels").maxHospitals(opts.level)
  end
  self:send("CREATE", opts)
end

--! The folder of multiplayer saves (in the savegames folder).
function MultiplayerLobby.savesDir()
  local sep = package.config:sub(1, 1)
  local dir = TheApp.savegame_dir
  if dir:sub(-1) ~= sep then dir = dir .. sep end
  return dir .. "Multiplayer" .. sep
end

-- Russian and Ukrainian letters in Latin ones, for file names.
local TRANSLIT = {}
for _, pair in ipairs({
  {"а", "А", "a"}, {"б", "Б", "b"}, {"в", "В", "v"}, {"г", "Г", "g"}, {"ґ", "Ґ", "g"},
  {"д", "Д", "d"}, {"е", "Е", "e"}, {"ё", "Ё", "yo"}, {"є", "Є", "ye"}, {"ж", "Ж", "zh"},
  {"з", "З", "z"}, {"и", "И", "i"}, {"і", "І", "i"}, {"ї", "Ї", "yi"}, {"й", "Й", "y"},
  {"к", "К", "k"}, {"л", "Л", "l"}, {"м", "М", "m"}, {"н", "Н", "n"}, {"о", "О", "o"},
  {"п", "П", "p"}, {"р", "Р", "r"}, {"с", "С", "s"}, {"т", "Т", "t"}, {"у", "У", "u"},
  {"ф", "Ф", "f"}, {"х", "Х", "kh"}, {"ц", "Ц", "ts"}, {"ч", "Ч", "ch"}, {"ш", "Ш", "sh"},
  {"щ", "Щ", "shch"}, {"ъ", "Ъ", ""}, {"ы", "Ы", "y"}, {"ь", "Ь", ""}, {"э", "Э", "e"},
  {"ю", "Ю", "yu"}, {"я", "Я", "ya"},
}) do
  TRANSLIT[pair[1]] = {pair[3], false}
  TRANSLIT[pair[2]] = {pair[3]:sub(1, 1):upper() .. pair[3]:sub(2), true}
end

--! Text made fit for a file name on every system (Windows names are not
--! UTF-8 here): Russian and Ukrainian letters become Latin ones ("Алёна" ->
--! "Alyona", "ЖЕНЯ" -> "ZHENYA"), ASCII letters, digits, spaces, - _ and '
--! stay, anything else goes. At most `limit` bytes (default 40).
function MultiplayerLobby.fileSafe(text, limit)
  local words = {}
  for word in tostring(text or ""):gmatch("%S+") do
    local parts, lower, upper = {}, false, false
    for ch in word:gmatch("[\1-\127\194-\244][\128-\191]*") do
      local t = TRANSLIT[ch]
      if t then
        parts[#parts + 1] = t[1]
        if t[2] then upper = true elseif t[1] ~= "" then lower = true end
      elseif ch:match("^[%w%-_']$") then
        parts[#parts + 1] = ch
        if ch:match("%l") then lower = true elseif ch:match("%u") then upper = true end
      end
    end
    local w = table.concat(parts)
    if upper and not lower then w = w:upper() end
    if w ~= "" then words[#words + 1] = w end
  end
  local s = table.concat(words, " ")
  limit = limit or 40
  if #s > limit then s = s:sub(1, limit):gsub("%s+$", "") end
  return s
end

--! The game date as save names write it: "y3-m12-d21".
function MultiplayerLobby.saveDate(year, month, day)
  return string.format("y%d-m%02d-d%02d", year, month, day)
end

--! A multiplayer save's file name (without .sav): the name the saving
--! player gave it (the level's name and the date unless changed), the
--! player and the game date, e.g. "TEAM TOWN Jan y3-m12-d21". The date the
--! save box starts with is not written twice.
function MultiplayerLobby.saveLabel(name, by, year, month, day)
  local date = MultiplayerLobby.saveDate(year, month, day)
  local own = tostring(name or ""):match("^%s*(.-)%s*$")
  if own:sub(-#date) == date then own = own:sub(1, -#date - 1) end
  local parts = {}
  for _, part in ipairs({MultiplayerLobby.fileSafe(own, 40), MultiplayerLobby.fileSafe(by, 20)}) do
    if part ~= "" then parts[#parts + 1] = part end
  end
  parts[#parts + 1] = date
  return table.concat(parts, " ")
end

--! Multiplayer saves that can be continued, newest first:
--! {label, path, info = {room, mode, level, difficulty, step, date, hospitals, players,
--! and for a save (not an autosave) name and by: its name and who saved, as typed}}.
function MultiplayerLobby.listSaves()
  local lfs = require("lfs")
  local dir = MultiplayerLobby.savesDir()
  local saves = {}
  if not lfs.attributes(dir, "mode") then return saves end
  for file in lfs.dir(dir) do
    if file:match("%.mpinfo$") then
      local info = {}
      local f = io.open(dir .. file, "r")
      if f then
        for line in f:lines() do
          local k, v = line:match("^(%w+)=(.-)%s*$") -- (a save made on Windows has CRLF line ends)
          if k then info[k] = v end
        end
        f:close()
      end
      local path = dir .. file:gsub("%.mpinfo$", ".sav")
      if info.step and lfs.attributes(path, "size") then
        saves[#saves + 1] = {label = file:gsub("%.mpinfo$", ""), path = path, info = info,
            time = lfs.attributes(path, "modification") or 0}
      end
    end
  end
  table.sort(saves, function(a, b)
    if a.time ~= b.time then return a.time > b.time end
    return a.label < b.label
  end)
  return saves
end

--! Write this game to the multiplayer saves folder, with an .mpinfo file
--! next to it for the lobby. Every peer does this at the same step.
--!param info (table) for a save: {name, by} from the save_game command (the
--! name the player gave it and who saved), so every peer names it the same.
function MultiplayerLobby:_writeLocalSave(session, kind, info)
  local lfs = require("lfs")
  local world = TheApp.world
  local dir = MultiplayerLobby.savesDir()
  if not lfs.attributes(dir, "mode") then lfs.mkdir(dir) end
  local room = MultiplayerLobby.fileSafe(self.room and self.room.room or "game")
  if room == "" then room = "game" end
  local date = world.game_date
  info = info or {}
  local name = info.name ~= nil and tostring(info.name) or tostring(world.map.level_name or room)
  local label = kind == "autosave" and (room .. " autosave") or
      MultiplayerLobby.saveLabel(name, info.by, date:year(), date:monthOfYear(), date:dayOfMonth())
  local path = dir .. label .. ".sav"
  -- (Staff this player is moving are only hidden on this screen.)
  session:withHiddenShown(TheApp.save, TheApp, path)
  local p = self.start_params or {}
  local hospitals, n = {}, world.mp_coop and world.mp_coop.players or 1
  -- Each hospital's colour and team (shown in the room when continuing).
  local colours, teams = {}, {}
  for i = 1, n do
    hospitals[#hospitals + 1] = tostring(world.hospitals[i].name):gsub(",", " ")
    colours[i] = tostring(MultiplayerSession.hospitalColour(world, world.hospitals[i]) or 1)
    local race = world.mp_coop and world.mp_coop.competitive
    teams[i] = tostring(world:mpTeam(world.hospitals[i]) or (race and i or 1))
  end
  local f = assert(io.open(dir .. label .. ".mpinfo", "w"))
  f:write("room=", self.room and self.room.room or "", "\n",
      "mode=", MultiplayerLobby.worldMode(world), "\n",
      "level=", tostring(p.level or 1), "\n",
      "difficulty=", tostring(p.difficulty or "full"), "\n",
      "step=", tostring(session.step), "\n",
      "date=", date:tostring(), "\n",
      "hospitals=", table.concat(hospitals, ","), "\n",
      "colours=", table.concat(colours, ","), "\n",
      "teams=", table.concat(teams, ","), "\n",
      "players=", tostring(world.mp_coop and n or #session.peers), "\n")
  if kind ~= "autosave" then
    -- As typed (the file name may have lost letters): the name and who saved.
    local function line(v) return (tostring(v or ""):gsub("[\r\n]", " ")) end
    f:write("name=", line(name), "\n", "by=", line(info.by), "\n")
  end
  f:close()
  self.log(string.format("multiplayer: SAVED %s at step %d: %s", label, session.step,
      MultiplayerSession.defaultFingerprint(world)))
  if kind ~= "autosave" then
    session.notify(_S.multiplayer_window.saved_note:format(label))
    -- Every game tells the others that it has the file, so that everybody
    -- sees that all of them saved (handlers.game_saved: the host of
    -- 3 December 2026 could not tell whether the others had a save).
    session:issue({kind = "game_saved"})
  end
end

--! The host of a room continuing a saved game sends the save once the game
--! starts; the server passes it to everybody (like a desync repair).
function MultiplayerLobby:_sendContinueSave()
  local save = self.continue_save
  self.continue_save = nil
  local f = assert(io.open(save.path, "rb"))
  local data = f:read("*a")
  f:close()
  local text = MultiplayerLobby.toBase64(data)
  local parts = 0
  for i = 1, #text, MultiplayerLobby.SAVE_CHUNK do
    parts = parts + 1
    self:send("SAVEDATA", {d = text:sub(i, i + MultiplayerLobby.SAVE_CHUNK - 1)})
  end
  self:send("SAVED", {step = save.info.step, parts = parts})
  self.log(string.format("multiplayer: sent %s (step %s, %d bytes)", save.label, save.info.step, #data))
end

--! Join a room. A running game answers with its places (SEATS: the
--! lobby's seat_choice) unless this player's name has one; `seat` takes
--! the place chosen (a bot's, or a player's who left).
function MultiplayerLobby:joinRoom(room, password, seat)
  self.error = nil
  self.join_password = password or ""
  self:send("JOIN", {room = room, password = password or "", seat = seat})
end

--! Back from a running game's places to the room list.
function MultiplayerLobby:cancelSeats()
  self.seat_choice = nil
  self:_changed("seats")
end

function MultiplayerLobby:setReady(ready)
  self.ready = ready
  self:send("READY", {ready = ready})
end

--! The host starts the game: unless the room has more colours (hospitals)
--! than the level's map has room for (then an error says so).
function MultiplayerLobby:startGame()
  self.error = nil
  local most = self:hospitalsOver()
  if most then
    self.error = {code = "too_many_hospitals",
        text = _S.multiplayer_window.too_many_hospitals:format(most)}
    return
  end
  -- (SPECIALISTS: three hospitals in co-op, mp_specialists; TRIAGE: three
  -- to five, mp_triage.)
  local problem, code = self:specialistsProblem()
  if problem then
    self.error = {code = code, text = problem}
    return
  end
  self:send("START")
end

--! Is `level` one with fixed hospitals for its teams (SPECIALISTS)?
function MultiplayerLobby.fixedTeamsLevel(level)
  local mp_levels = corsixth.require("mp_levels")
  return level <= mp_levels.COUNT and mp_levels.LEVELS[mp_levels.clamp(level)].team_hospitals ~= nil
end

--! A new game of a level for teams of fixed hospitals (SPECIALISTS) whose
--! players are not three colours on one side (co-op), or of TRIAGE whose
--! players are not three to five colours on one side: the error text and
--! its code; else nil.
function MultiplayerLobby:specialistsProblem()
  if not self.room or not self:isFreeRoom() then return nil end
  local level = tonumber(self.room.level) or 1
  local mp_levels = corsixth.require("mp_levels")
  if level <= mp_levels.COUNT and mp_levels.LEVELS[mp_levels.clamp(level)].scenario == "triage" then
    local problem = corsixth.require("mp_triage").lobbyProblem(self.players)
    return problem, problem and "triage_need_players" or nil
  end
  if not MultiplayerLobby.fixedTeamsLevel(level) then return nil end
  local problem = corsixth.require("mp_specialists").lobbyProblem(self.players)
  return problem, problem and "specialists_need_teams" or nil
end

--! A new game whose players have more colours than the level has room for
--! hospitals: that many (mp_levels.maxHospitals); else nil.
function MultiplayerLobby:hospitalsOver()
  if not self.room or not self:isFreeRoom() then return nil end
  local colours, n = {}, 0
  for _, p in pairs(self.players) do
    local c = tonumber(p.colour)
    if c and not colours[c] then colours[c], n = true, n + 1 end
  end
  local most = corsixth.require("mp_levels").maxHospitals(tonumber(self.room.level) or 1)
  return n > most and most or nil
end

--! Give this player (or, the owner only, the player `peer`) a colour (1-8,
--! the hospital) and/or a team (1-8); nil leaves it as it is. (A colour
--! somebody has brings their team; a team moves the whole colour.)
function MultiplayerLobby:setSeat(colour, team, peer)
  self.error = nil
  self:send("SEAT", {colour = colour, team = team, peer = peer})
end

--! Take the bot `peer`'s place: its colour (the hospitals go in colour
--! order) and team; the bots there take this player's (the server's SEAT
--! swap). Jan, 2026-12-19: alone with bots he was always hospital 1.
function MultiplayerLobby:swapPlace(peer)
  self.error = nil
  self:send("SEAT", {swap = peer})
end

--! Who plays which hospital if the room's game started now, the way the
--! start works it out (MultiplayerLobby.layout): the layout, with `shared`
--! when everybody plays one hospital (its mode), and the level. The map
--! tiles a race of teams needs are read once per level and count.
function MultiplayerLobby:roomLayout()
  local level = tonumber(self.room and self.room.level) or 1
  local peers, colour_of, team_of = {}, {}, {}
  for peer, p in pairs(self.players or {}) do
    peers[#peers + 1] = peer
    colour_of[peer], team_of[peer] = tonumber(p.colour) or 1, tonumber(p.team) or 1
  end
  table.sort(peers)
  local cache = self.room_tiles or {}
  self.room_tiles = cache
  local layout = MultiplayerLobby.layout(peers, colour_of, team_of, function(count)
    local key = level .. ":" .. count
    if cache[key] == nil then
      cache[key] = corsixth.require("mp_levels").hospitalTiles(TheApp, count, level) or false
    end
    return cache[key] or nil
  end, level)
  local mode = self.summary and self.summary.mode or layout.mode
  layout.shared = not MultiplayerLobby.hospitalEach(mode)
  layout.peers = peers
  return layout, level
end

--! A continued game's saved hospitals, as the server lists them (LOBBY hn,
--! h<i>, hc<i>, ht<i>): {{name, colour, team, room_for}, ...}, or nil.
--! room_for: how many people it holds (as many as its name lists).
function MultiplayerLobby:savedHospitals()
  local s = self.summary
  local n = s and tonumber(s.hn)
  if not n or n < 1 then return nil end
  local list = {}
  for i = 1, n do
    local name = s["h" .. i] or "?"
    local people = 0
    for _ in name:gmatch("[^+]+") do people = people + 1 end
    list[i] = {name = name, colour = tonumber(s["hc" .. i]), team = tonumber(s["ht" .. i]),
        room_for = math.max(1, people)}
  end
  return list
end

--! A continued game: play saved hospital `index` (one no other person has;
--! the server answers with the room as it is then).
function MultiplayerLobby:pickSavedHospital(index)
  self.error = nil
  self:send("SEAT", {hospital = index})
end

--! Is this room's setup free to change (a new game; a saved one keeps its
--! colours and teams)?
function MultiplayerLobby:isFreeRoom()
  return self.room ~= nil and self.room.free == "1"
end

--! The room owner adds a computer player (the server starts it; it joins
--! like a player, ready at once) or takes one away by its peer number.
function MultiplayerLobby:addBot() self.error = nil; self:send("BOT", {add = 1}) end
function MultiplayerLobby:removeBot(peer) self.error = nil; self:send("BOT", {remove = peer}) end
--! The room owner sets a bot's level: "easy", "normal" or "hard".
function MultiplayerLobby:setBotLevel(peer, level)
  self.error = nil
  self:send("BOT", {peer = peer, level = level})
end
--! The room owner sets a game option (auctions, tricks, sharing): true or
--! false, or one of its values ("0" is off; see OPTIONS).
function MultiplayerLobby:setOption(name, value)
  if type(value) == "boolean" then value = value and "1" or "0" end
  self.error = nil
  self:send("OPTION", {[name] = value})
end
--! A game option's value in this room: LOBBY gives <name>=<value> when the
--! owner chose other than the default (OPTIONS: "1", on, unless it says).
function MultiplayerLobby:optionValue(name)
  return self.summary and self.summary[name] or MultiplayerLobby.optionDefault(name)
end
--! A game option's default value (as the server's GAME_OPTIONS).
function MultiplayerLobby.optionDefault(name)
  for _, option in ipairs(MultiplayerLobby.OPTIONS) do
    if option.name == name then return option.default or "1" end
  end
  return "1"
end
--! Is this game option on in this room (not "0")?
function MultiplayerLobby:optionOn(name) return self:optionValue(name) ~= "0" end
function MultiplayerLobby:setAuctions(on) self:setOption("auctions", on) end
function MultiplayerLobby:auctionsOn() return self:optionOn("auctions") end

--! The room's game options (UIMultiplayerRoomOptions shows a switch for
--! each; on by default, unless `default` is "0"): its name (OPTION, START: <name>=0 when off, the game
--! keeps world.mp_coop.<name>_off), the strings for on and off, the short
--! text in the room's hint line when off, and the tooltip
--! (_S.multiplayer_window, _S.tooltip.multiplayer_window). An option with
--! `choices` has more values than on and off: one button each, one chosen
--! at a time (the first the default); `short` for each other than it.
--! The Patients option's default (the server's GAME_OPTIONS["patients"][0],
--! which it always sends; this is for a server that does not know it).
MultiplayerLobby.PATIENTS_DEFAULT = "2"

MultiplayerLobby.OPTIONS = {
  {name = "auctions", caption = "auctions_caption", tooltip = "auctions", choices = {
    {value = "1", label = "auctions_near", tooltip = "auctions_near"},
    {value = "2", label = "auctions_all", tooltip = "auctions_all", short = "every_plot_auctioned"},
    {value = "0", label = "auctions_none", tooltip = "auctions_none", short = "no_auctions"},
  }},
  {name = "tricks", on = "tricks_on", off = "tricks_off", short = "no_tricks", tooltip = "tricks"},
  {name = "sharing", on = "sharing_on", off = "sharing_off", short = "no_sharing", tooltip = "sharing"},
  -- Bots sharing a person's hospital build rooms and furnish the corridors,
  -- or leave that to the person (and do the rest: staff, research, land).
  {name = "helpers", on = "helpers_on", off = "helpers_off", short = "no_helper_building", tooltip = "helpers"},
  -- The rat attack among the dirty tricks: off unless the host allows it
  -- (Argus: rats should cost nothing; Jan: an option, off by default).
  -- `default` "0": off by default; `short` is then shown when on.
  {name = "rats", default = "0", on = "rats_on", off = "rats_off", short = "rat_attacks", tooltip = "rats"},
  -- A new game starts at Slowest for five minutes, then Slower for five,
  -- then Normal, with a countdown everybody sees (MultiplayerSession.SLOW_START;
  -- ageekhere on Discord, Jan 2026-12-21). Off by default. Below the rat
  -- attack: Argus, 2026-12-23.
  {name = "slowstart", default = "0", on = "slow_start_on", off = "slow_start_off", short = "slow_start_short",
    tooltip = "slow_start"},
  -- Expectant mothers and the Nursery (maternity.lua). Off by default.
  {name = "pregnancy", default = "0", on = "pregnancy_on", off = "pregnancy_off", short = "pregnancy_short",
    tooltip = "pregnancy"},
  -- How many patients come (World:_prepareSpawnDates): a single player
  -- hospital shares the campaign level's with its 3 computer rivals and gets
  -- a quarter; "1" gives each hospital that, "2" twice (the default, Jan,
  -- 2026-12-04), "4" four times (all of it, as before: "a hectic battle
  -- mode", the players of 3 December). The server says which (GAME_OPTIONS).
  {name = "patients", caption = "patients_caption", tooltip = "patients",
    default = MultiplayerLobby.PATIENTS_DEFAULT, choices = {
    {value = "1", label = "patients_calm", tooltip = "patients_calm", short = "patients_calm_short"},
    {value = "2", label = "patients_busy", tooltip = "patients_busy", short = "patients_busy_short"},
    {value = "4", label = "patients_battle", tooltip = "patients_battle", short = "patients_battle_short"},
  }},
  -- The staff to hire (World:staffPool): every hospital a list of its own,
  -- each month the same people under other names (fair: the default), or
  -- one list for all, where whoever hires somebody first gets them (Jan,
  -- 2026-12-04: the players of 3 December asked).
  {name = "staff", caption = "staff_caption", tooltip = "staff", choices = {
    {value = "1", label = "staff_own", tooltip = "staff_note"},
    {value = "2", label = "staff_shared", tooltip = "staff_shared", short = "staff_shared_short"},
  }},
}

--! The room owner removes a player from the room (the server answers KICKED to them).
function MultiplayerLobby:kickPlayer(peer) self.error = nil; self:send("KICK", {peer = peer}) end

--! Can this room have bots (the server runs them, and this player owns it)?
function MultiplayerLobby:canAddBots()
  return self:isOwner() and self.room.bots == "1"
end

--! An assistant: a bot that helps the person of place `peer` in their own
--! hospital and takes none of the room's places (Argus, 2026-11-15). Anybody
--! for themselves, the owner for anybody, one each, in a new game or a saved
--! one being continued (Argus, 2026-11-28).
function MultiplayerLobby:addAssistant(peer) self.error = nil; self:send("BOT", {assist = peer}) end

--! Whether this player may give the person of place `peer` an assistant now.
function MultiplayerLobby:mayAddAssistant(peer)
  local p = self.players and self.players[tonumber(peer)]
  if not (p and p.bot ~= "1" and self.room and self.room.bots == "1" and
      (self:isFreeRoom() or self.room["continue"] == "1")) then
    return false
  end
  if tonumber(peer) ~= tonumber(self.room.peer) and not self:isOwner() then return false end
  -- (One each: the server names those who have one, starting or not.)
  for helped in (self.summary and self.summary.assisted or ""):gmatch("%d+") do
    if tonumber(helped) == tonumber(peer) then return false end
  end
  -- (Not once the game has its most players, assistants too: PEERS. An
  -- assistant takes no place, so a full room still has room for them.)
  local everybody = tonumber(self.summary and self.summary.starting) or 0
  for _ in pairs(self.players) do everybody = everybody + 1 end
  return self:assistantOf(peer) == nil and everybody < MultiplayerLobby.PEERS
end

--! The assistant of the person of place `peer` (their entry), or nil.
function MultiplayerLobby:assistantOf(peer)
  for _, p in pairs(self.players or {}) do
    if tonumber(p.assists) == tonumber(peer) then return p end
  end
  return nil
end

--! A bot's name as the lists show it: "Bot Agnes (hard bot)", or for an
--! assistant whose it is, "Bot Agnes (Argus's assistant)".
function MultiplayerLobby:botLine(p)
  local person = p.assists and self.players and self.players[tonumber(p.assists)]
  if person then return _S.multiplayer_window.assistant_named:format(p.name, person.name) end
  return MultiplayerLobby.botName(p.name, p.level)
end

function MultiplayerLobby:sendChat(text) self:send("CHAT", {text = text}) end

--! This player's allies still in the game, in peer order: in a race of
--! teams their team mates, in a game that is no race (co-op, one shared
--! hospital) every other player; none in a race of single hospitals.
--!param world (World) the game
--!param me (integer) this player's peer number
function MultiplayerLobby:teamMates(world, me)
  local mates = {}
  local hosp = self.peer_hospital or {}
  local coop = world and world.mp_coop
  local mine = world and hosp[me] and world:mpTeam(world.hospitals[hosp[me]])
  local everybody = coop and not coop.competitive
  if not (mine or everybody) then return mates end
  for _, p in ipairs(self.game_players or {}) do
    if p.peer ~= me and p.connected and hosp[p.peer]
        and (everybody or world:mpTeam(world.hospitals[hosp[p.peer]]) == mine) then
      mates[#mates + 1] = p.peer
    end
  end
  return mates
end

--! Does a team line in this game go to the team (a race of teams) or to the
--! allies (everybody else; co-op)?
function MultiplayerLobby.alliesWord(world)
  return not (world and world.mp_coop and world.mp_coop.teams)
end

function MultiplayerLobby:leaveRoom()
  self:send("LEAVE")
  self.room, self.players, self.summary, self.ready = nil, {}, nil, false
  self.state = "connected"
  self:_changed("left_room")
  self:refreshRooms()
end

function MultiplayerLobby:isOwner()
  return self.room ~= nil and self.room.owner == "1"
end

--! Close the connection (and end a running multiplayer game's session).
function MultiplayerLobby:disconnect()
  if self.state ~= "closed" then
    pcall(function() self:send("QUIT") end)
    self.transport:close()
  end
  self.state = "closed"
  self:_endSession()
  if TheApp and TheApp.mp_lobby == self then TheApp.mp_lobby = nil end
end

-- Server messages -------------------------------------------------------------

function MultiplayerLobby:_onWELCOME(f)
  self.state = "connected"
  self.player_id = tonumber(f.id)
  self.motd = f.motd
  -- (The server takes AWAY: MultiplayerLobby:setAway.)
  self.server_takes_away = f.away == "1"
  self:_changed("connected", f)
  self:refreshRooms()
end

function MultiplayerLobby:_onERROR(f)
  self.error = f
  self.log("multiplayer server: " .. tostring(f.code) .. ": " .. tostring(f.text))
  if self.state == "connecting" then
    self.state = "closed"
    self.transport:close()
  end
  self:_changed("error", f)
end

function MultiplayerLobby:_onPING(f) self:send("PONG", {id = f.id}) end
function MultiplayerLobby:_onPONG() end

function MultiplayerLobby:_onROOM(f)
  self.rooms_pending[#self.rooms_pending + 1] = f
end

function MultiplayerLobby:_onROOMS_END()
  self.rooms, self.rooms_pending = self.rooms_pending, {}
  self:_changed("rooms")
end

--! A running game's places (Server._join_running): peer, name, state (on:
--! a person plays it, bot, standin: a bot for the person named, left:
--! nobody), colour and team of each, and a bot's level (easy, normal, hard).
function MultiplayerLobby:_onSEATS(f)
  local seats = {}
  for i = 1, tonumber(f.n) or 0 do
    seats[#seats + 1] = {peer = tonumber(f["peer" .. i]), name = f["name" .. i] or "?",
        state = f["state" .. i] or "left", colour = tonumber(f["colour" .. i]),
        team = tonumber(f["team" .. i]), level = f["level" .. i] or "normal"}
  end
  -- (The room's mode and level, as the room list showed them.)
  local listed
  for _, r in ipairs(self.rooms or {}) do
    if r.room == f.room then listed = r end
  end
  self.seat_choice = {room = f.room, password = self.join_password or "", seats = seats,
      mode = listed and listed.mode, level = listed and listed.level}
  self:_changed("seats", f)
end

function MultiplayerLobby:_onJOINED(f)
  self.room = f
  self.seat_choice = nil
  -- (A bot the server started to play the place of a person who left.)
  self.stand_in = f.standin == "1"
  self.state = "in_room"
  self.players, self.players_pending = {}, {}
  self.ready = false
  -- (The room's chat starts here: older lines, of another room or game,
  -- are not shown in it.)
  self.room_chat = {}
  self.chat_history, self.chat_history_count = {}, 0 -- (MULTIPLAYER > CHAT HISTORY)
  self:_changed("joined", f)
end

--! The room's owner removed this player: back in the room list, told why.
function MultiplayerLobby:_onKICKED(f)
  self.log("multiplayer server: removed from room " .. tostring(f.room) .. " by " .. tostring(f.by))
  self.room, self.players, self.summary, self.ready = nil, {}, nil, false
  self.state = "connected"
  self.error = {code = "kicked", text = _S.multiplayer_window.kicked:format(tostring(f.by or "?"))}
  self:_changed("kicked", f)
  self:refreshRooms()
end

function MultiplayerLobby:_onOWNER()
  if self.room then self.room.owner = "1" end
  self:_changed("owner")
end

function MultiplayerLobby:_onPLAYER(f)
  self.players_pending[tonumber(f.peer)] = f
end

function MultiplayerLobby:_onLOBBY(f)
  self.players, self.players_pending = self.players_pending, {}
  self.summary = f
  self:_changed("lobby", f)
end

--! Bots in a game from which their small talk is left out by default.
MultiplayerLobby.QUIET_BOTS = 3

--! Whether this computer shows a chat line: a bot's only as far as the
--! player's BOT CHAT setting lets it ("auto", the default: everything, but
--! no small talk with QUIET_BOTS bots or more, Jan: taunts from many bots
--! drown the chat; "every"; "useful": not its small talk, which the bot
--! marks banter=1; "off"). People's lines always. ("all" was the default
--! before "auto": the same.)
--!param setting (string) the config's multiplayer_bot_chat
--!param f (table) the CHAT message
--!param sender (table) the sender in the player list, or nil
--!param bots (number) optional; how many bots the game has
--!param me (number) optional; this player's peer: a bot's answer to them
--! (re=<peer>, or a private line to them) shows whatever the setting (Jan,
--! eu2 2026-12-13: with BOT CHAT off he never saw Agnes's answers); with
--! "off" only an answer (re), not what a bot writes to them by itself
--! (Argus, 2026-12-23: three bots kept asking for research)
function MultiplayerLobby.chatShown(setting, f, sender, bots, me)
  if not (sender and sender.bot == "1") then return true end
  if me and f.banter ~= "1" and (tonumber(f.re) == me or
      (setting ~= "off" and f.team ~= "1" and tonumber(f.to) == me)) then
    return true
  end
  if setting == "off" then return false end
  if setting == "every" then return true end
  if setting == "useful" or (bots or 0) >= MultiplayerLobby.QUIET_BOTS then return f.banter ~= "1" end
  return true
end

--! How many bots are in this room's player list.
function MultiplayerLobby:botCount()
  local n = 0
  for _, p in pairs(self.players or {}) do
    if p.bot == "1" then n = n + 1 end
  end
  return n
end

--! A word with its first letter in lower case: Latin (A-Z) and Cyrillic
--! (А-Я, Ѐ-Џ with Ё, Є, І, Ї; Ґ) capitals, UTF-8.
function MultiplayerLobby.lowerFirst(word)
  local b1, b2 = word:byte(1, 2)
  if not b1 then return word end
  if b1 < 128 then return (word:gsub("^%u", string.lower)) end
  local rest = word:sub(3)
  if b1 == 0xD0 and b2 >= 0x90 and b2 <= 0x9F then return string.char(0xD0, b2 + 0x20) .. rest end
  if b1 == 0xD0 and b2 >= 0xA0 and b2 <= 0xAF then return string.char(0xD1, b2 - 0x20) .. rest end
  if b1 == 0xD0 and b2 >= 0x80 and b2 <= 0x8F then return string.char(0xD1, b2 + 0x10) .. rest end
  if b1 == 0xD2 and b2 == 0x90 then return string.char(0xD2, 0x91) .. rest end
  return word
end

-- A bot's line in this game's language (MultiplayerLobby.botChatText).
local function chat_fill(template, values)
  return (tostring(template):gsub("{(%w+)}", function(k)
    local v = values[k]
    return v ~= nil and tostring(v) or nil
  end))
end

--! A game word of a bot's line (a reference: kind and id, see bot.lua: ref)
--! in the language of `root` (a raw string table), or nil.
local function chat_word(root, kind, id, render)
  local W = root.bot_chat.words
  local function staff(cat)
    local key = cat:lower()
    local w = tostring(key == "handyman" and root.staff_class.handyman or root.staff_title[key])
    if tonumber(W.lower_staff) == 1 then w = MultiplayerLobby.lowerFirst(w) end
    return w
  end
  -- (A room's names come from its definition: the strings name rooms their
  -- own way, rooms_short.psychiatric for the room psych.)
  local function room_def(room)
    local app = rawget(_G, "TheApp")
    for _, rt in ipairs(app and app.rooms or {}) do
      if rt.id == room then return rt end
    end
  end
  local function plain(v)
    if type(v) == "userdata" then return require("TH").stringProxy._unwrap(v) end
    return v
  end
  local function short(room)
    local rt = room_def(room)
    if rt and rt.name then return tostring(plain(rt.name)) end
    return tostring(root.rooms_short[room])
  end
  local function long(room)
    local rt = room_def(room)
    if rt and (rt.long_name or rt.name) then return tostring(plain(rt.long_name or rt.name)) end
    local ok, name = pcall(function() return root.rooms_long[room] end)
    return tostring(ok and name or short(room))
  end
  local function object(obj) return tostring(root.object[obj]) end
  local function wish(key)
    local what_kind, what = key:match("^(%a+):([^:]+)")
    if key == "buy:land" then return tostring(W.wish_land) end
    if what_kind == "room" then return chat_fill(W.wish_room, {room = short(what)}) end
    if what_kind == "add" then
      return chat_fill(W.wish_add, {object = object(key:match("^add:[^:]+:(.+)$")), room = short(what)})
    end
    if what_kind == "bigger" then return chat_fill(W.wish_bigger, {room = short(what)}) end
    if what_kind == "remove" then return chat_fill(W.wish_remove, {room = short(what)}) end
    if what_kind == "hire" then return chat_fill(W.wish_hire, {staff = staff(what)}) end
    return nil
  end
  if kind == "room" then
    return long(id)
  elseif kind == "staff" then
    return staff(id)
  elseif kind == "obj" then
    return object(id)
  elseif kind == "wish" then
    return wish(id)
  elseif kind == "near" then
    if id == "reception" then return tostring(W.near_reception) end
    if id == "entrance" then return tostring(W.near_entrance) end
    return wish("room:" .. id)
  elseif kind == "terms" then
    if id == "free" then return tostring(W.terms_free) end
    return chat_fill(W.terms_price, {price = id:match("^price:(.*)$")})
  elseif kind == "names" then
    local parts = {}
    for part in (id .. "\t"):gmatch("([^\t]*)\t") do parts[#parts + 1] = part end
    local word = table.remove(parts, 1)
    if #parts <= 1 then return parts[1] or "" end
    local text = parts[1]
    for i = 2, #parts - 1 do text = tostring(W.list_comma):format(text, parts[i]) end
    return tostring(word == "or" and W.list_or or W.list_and):format(text, parts[#parts])
  elseif kind == "line" then
    return render(id, {})
  elseif kind == "count" then
    local n, cat = id:match("^(%d+):(%a+)$")
    return chat_fill(W.staff_count, {n = n, staff = staff(cat)})
  elseif kind == "everybody" then
    return tostring(W.everybody)
  elseif kind == "goal" then
    local ok, goal = pcall(function() return W["goal_" .. id] end)
    return tostring(ok and goal or W.goal_other)
  elseif kind == "purpose" or kind == "spent" then
    local key, cost = id, nil
    if kind == "spent" then key, cost = id:match("^(.*):([^:]*)$") end
    local what_kind, what = key:match("^(%a+):([^:@]+)")
    local name = kind .. "_"
    if key == "buy:land" then return chat_fill(W[name .. "land"], {cost = cost}) end
    if key == "loan" or key == "trick" then return chat_fill(W[name .. key], {cost = cost}) end
    if what_kind == "room" or what_kind == "hire" or what_kind == "add" then
      return chat_fill(W[name .. what_kind], {what = wish(key), cost = cost})
    end
    if what_kind == "repair" or what_kind == "replace" or what_kind == "bigger" then
      return chat_fill(W[name .. what_kind], {what = wish("room:" .. what), cost = cost})
    end
    if what_kind == "buy" then return chat_fill(W[name .. "buy"], {object = object(what), cost = cost}) end
    if what_kind == "gift" then return chat_fill(W[name .. "gift"], {name = what, cost = cost}) end
  end
  return nil
end

--! A bot's chat line in this game's language. The bot sends with its English
--! text the line's place in bot_chat (f.line, "lines.tricked.rats.2") and
--! its values (f.v_<name>; a game word as "@kind:id|English words"), and for
--! a second line said with it f.line2 and f.w_<name>. Nil when this game has
--! no such line or something does not fit: then the English text is shown.
--!param f (table) the CHAT message
--!param root (table) optional: the raw string table (default: this game's)
function MultiplayerLobby.botChatText(f, root)
  if not f.line then return nil end
  local ok, text = pcall(function()
    root = root or require("TH").stringProxy._unwrap(_S)
    local function render(path, values)
      local t = root.bot_chat
      for part in path:gmatch("[^.]+") do t = t[tonumber(part) or part] end
      if type(t) ~= "string" then error("no line " .. path) end
      local filled = {}
      for k, v in pairs(values) do
        local kind, id, english = v:match("^@(%a+):([^|]*)|(.*)$")
        if kind then
          local okw, word = pcall(chat_word, root, kind, id, render)
          filled[k] = okw and word or english
        else
          filled[k] = v
        end
      end
      return chat_fill(t, filled)
    end
    local function values_of(prefix)
      local out = {}
      for k, v in pairs(f) do
        if k:sub(1, 2) == prefix then out[k:sub(3)] = v end
      end
      return out
    end
    local first = render(f.line, values_of("v_"))
    if f.line2 then first = first .. " " .. render(f.line2, values_of("w_")) end
    return first
  end)
  if ok and type(text) == "string" and not text:find("{%w+}") then return text end
  return nil
end

function MultiplayerLobby:_onCHAT(f)
  -- A bot's line in this game's language (an English game shows the text as
  -- it came: it is English).
  local config = TheApp and TheApp.config
  if f.line and config and tostring(config.language):lower() ~= "english" then
    local text = MultiplayerLobby.botChatText(f)
    if text then f.text = text end
  end
  if not MultiplayerLobby.chatShown(config and config.multiplayer_bot_chat, f, self.players[tonumber(f.peer)],
      self:botCount(), tonumber(self.room and self.room.peer)) then
    return
  end
  self.chat[#self.chat + 1] = f
  if #self.chat > 20 then table.remove(self.chat, 1) end
  -- The room's own chat, shown in the room before the game starts (Jan,
  -- 2026-11-14: the players asked to talk there; everybody sees it all).
  if self.state == "in_room" and self.room_chat then
    self.room_chat[#self.room_chat + 1] = f
    if #self.room_chat > 50 then table.remove(self.room_chat, 1) end
    self:_keepChat((f.name or "?") .. ": " .. (f.text or ""), false,
        UIMultiplayerChat.colourOf(tonumber(f.peer), self:_isBot(f.peer)), not self:_isPerson(f.peer))
  end
  local session = TheApp and TheApp.mp_session
  if session and session.lobby == self then
    -- In the game: the chat lines at the top left (to = a private message).
    local S = _S.multiplayer_window
    local text, private = (f.name or "?") .. ": " .. (f.text or ""), f.to ~= nil
    if f.team == "1" then
      -- A team line (to the sender's team mates; in co-op to the allies).
      private = "team"
      local allies = MultiplayerLobby.alliesWord(TheApp.world)
      if tonumber(f.peer) == session.peer_id then
        text = (allies and S.chat_allies_out or S.chat_team_out):format(f.text or "")
      else
        text = (allies and S.chat_allies_in or S.chat_team_in):format(f.name or "?", f.text or "")
      end
    elseif private and tonumber(f.peer) == session.peer_id then
      local to_name = "?"
      for _, p in ipairs(self.game_players or {}) do
        if p.peer == tonumber(f.to) then to_name = p.name end
      end
      text = S.chat_private_out:format(to_name, f.text or "")
    elseif private then
      text = S.chat_private_in:format(f.name or "?", f.text or "")
    end
    local window = TheApp.ui and TheApp.ui:getWindow(UIMultiplayerChat)
    -- (In a game with a hospital each: the colour of their hospital.)
    local index = tonumber(f.peer)
    local world = TheApp.world
    if world and world.mp_coop and self.peer_hospital and self.peer_hospital[index] then
      index = MultiplayerSession.hospitalColour(world, world.hospitals[self.peer_hospital[index]]) or index
    end
    local bot = self:_isBot(f.peer)
    local colour = UIMultiplayerChat.colourOf(index, bot)
    self:_keepChat(text, private, colour, not self:_isPerson(f.peer))
    if window then window:add(text, private, colour) else session.notify(text) end
  end
  self:_changed("chat", f)
end

--! Does a computer player have this peer number?
function MultiplayerLobby:_isBot(peer)
  local player = self.players[tonumber(peer)]
  return player ~= nil and player.bot == "1"
end

--! Is a line of this peer number a person's (not a bot's, nor the server's
--! own, like "Anna joined")?
function MultiplayerLobby:_isPerson(peer)
  return (tonumber(peer) or 0) ~= 0 and not self:_isBot(peer)
end

-- Lines the chat history keeps.
local CHAT_HISTORY = 1000

--! Keep a chat line that this player saw for MULTIPLAYER > CHAT HISTORY.
function MultiplayerLobby:_keepChat(text, private, colour, bot)
  self.chat_history = self.chat_history or {}
  self.chat_history[#self.chat_history + 1] = {text = text, private = private, colour = colour, bot = bot,
      time = os.date("%H:%M")}
  if #self.chat_history > CHAT_HISTORY then table.remove(self.chat_history, 1) end
  self.chat_history_count = (self.chat_history_count or 0) + 1
end

--! The chat lines and input of a game (once per game UI; not on the
--! server's referee).
function MultiplayerLobby:_attachChat(ui)
  if self.is_referee or not ui then return end
  local chat = ui:getWindow(UIMultiplayerChat)
  if chat then
    -- One that came with a saved game (a continued game loads a player's
    -- own save): loading drops every key handler (UI:afterLoad), so the
    -- chat key is bound again here.
    chat:removeKeyHandler("ingame_mp_chat")
    chat:addKeyHandler("ingame_mp_chat", chat.openInput)
    chat:removeKeyHandler("ingame_mp_next_hospital")
    chat:addKeyHandler("ingame_mp_next_hospital", chat.nextHospital)
    chat:removeKeyHandler("ingame_mp_own_hospital")
    chat:addKeyHandler("ingame_mp_own_hospital", chat.ownHospital)
    return
  end
  ui:addWindow(UIMultiplayerChat(ui))
  -- The game screen was made before the session: now it may scroll past the
  -- map's edge (see GameUI:makeVisibleDiamond).
  if ui.updateVisibleDiamond then ui:updateVisibleDiamond() end
end

function MultiplayerLobby:_onSTART(f)
  self.start_params = f
  self.state = "in_game"
  self:_changed("start", f)
  local ok, err = pcall(self._beginGame, self, f)
  if ok and f.resume == "1" and self.continue_save then
    ok, err = pcall(self._sendContinueSave, self)
  end
  if not ok then
    self.log("multiplayer: could not start the game: " .. tostring(err))
    self.error = {code = "start_failed", text = tostring(err)}
    self:disconnect()
    self:_changed("error", self.error)
  end
end

function MultiplayerLobby:_onSPEED(f)
  -- The speed itself changes with the set_speed command (at the same step on
  -- every peer); this is the server's note of it.
  self.shared_speed = f.speed
end

function MultiplayerLobby:_onLEFT(f)
  -- The player list shows it at once (the server's next list says so too).
  for _, p in ipairs(self.game_players or {}) do
    if p.peer == tonumber(f.peer) then p.connected = false end
  end
  local session = TheApp and TheApp.mp_session
  if session and session.lobby == self then
    -- (replaced: somebody takes the place at once, Server._take_seat.)
    session:removePeer(tonumber(f.peer), f.replaced == "1", f.name)
    if f.replaced == "1" then return end
    -- (Not when the game is ending for everybody: that player's game only got
    -- there first.)
    if session:isEnding() then return end
    session.notify((f.name or "A player") .. " has left the game.")
    -- Also said aloud: "Warning! A player has left the game."
    if not self.is_referee and TheApp.audio then
      TheApp.audio:playOwnAnnouncement(TheApp:getFullPath({"Sounds", "mp_player_left.wav"}))
    end
  end
end

--! A person joined the running game (or came back): the adviser says so,
--! and the announcer (like "A player has left the game"; Jan, 2026-11-12).
function MultiplayerLobby:_onARRIVED(f)
  local session = TheApp and TheApp.mp_session
  if not (session and session.lobby == self) or self.is_referee or session:isEnding() then return end
  local S = _S.multiplayer_window
  session.notify((f.back == "1" and S.player_rejoined_game or S.player_joined_game):format(f.name or "?"))
  local path = TheApp:getFullPath({"Sounds", "mp_player_joined.wav"})
  local lfs = require("lfs")
  if TheApp.audio and lfs.attributes(path, "mode") == "file" then TheApp.audio:playOwnAnnouncement(path) end
end

function MultiplayerLobby:_onSHOW(f)
  local session = TheApp and TheApp.mp_session
  if not (session and session.lobby == self) then return end
  if f.kind == "busy" then
    session.busy = session.busy or {}
    session.busy[tonumber(f.peer)] = f.what ~= "" and f.what or nil
    return
  end
  if f.kind == "blueprint" then
    -- A race: the rivals' plans stay their own (a team mate's are shown).
    local world = TheApp.world
    if world and world.mp_coop and world.mp_coop.competitive then
      local index = self.peer_hospital and self.peer_hospital[tonumber(f.peer)]
      if world:mpRivals(world.hospitals[index or 0], world:getUIHospital()) then return end
    end
    session:showRemoteBlueprint(tonumber(f.peer), {room = f.room, x = tonumber(f.x) or 0,
        y = tonumber(f.y) or 0, w = tonumber(f.w) or 0, h = tonumber(f.h) or 0})
  end
end

function MultiplayerLobby:_onDESYNC(f)
  local session = TheApp and TheApp.mp_session
  if session and session.lobby == self then
    session.held = false
    session:serverDesync(tonumber(f.step))
  end
end

-- Desync repair: the server holds every game, the referee saves its game,
-- everybody (the referee too) loads that save and the commands after it, then
-- the server resumes the game. See docs/multiplayer/protocol.md.

function MultiplayerLobby:_ownSession()
  local session = TheApp and TheApp.mp_session
  if session and session.lobby == self then return session end
end

function MultiplayerLobby:_onHOLD(f)
  local session = self:_ownSession()
  if not session then return end
  session.held = true
  -- (A player rejoining also holds the game: why=rejoin.)
  session.repair_why = f.why or "desync"
  self.log(string.format("multiplayer: held at step %d (%s at step %s)", session.step,
      session.repair_why, tostring(f.step)))
  -- Every game held for a desync sends its state to the server's log, not
  -- only the ones that found it: a game the others outvoted shows up only
  -- this way (2026-11-30: the bots' shared game differed from the person's
  -- and the referee's, and only those two had sent theirs).
  local found = session.desync and session.desync.step == tonumber(f.step)
  if session.repair_why == "desync" and not found and session.send_diagnostics and session.world then
    local ok, text = pcall(MultiplayerSession.diagnostics, session.world)
    if ok then session.send_diagnostics(session.step, text) end
  end
  self:send("HELD", {step = session.step})
end

function MultiplayerLobby:_onSAVE(f)
  local session = self:_ownSession()
  if not session then return end
  if self.is_referee then
    session.save_at = tonumber(f.step) or session.step
    -- A quorum repair: only the players that differ load it; the referee
    -- carries on (no hold: nothing would resume it).
    session.save_goes_on = f.why == "quorum" or nil
  elseif f.why == "referee" and not session.observer then
    -- Every player agrees and only the referee differs: this game goes to
    -- the referee, and this player carries on (no hold).
    session.save_at = tonumber(f.step) or session.step
    session.save_goes_on = true
  end
end

--! A peer list ("1,3") as a set; nil for nil.
local function peer_set(text)
  if not text then return nil end
  local set = {}
  for p in text:gmatch("%d+") do set[tonumber(p)] = true end
  return set
end

function MultiplayerLobby:_onLOAD(f)
  local peers
  if f.peers then
    peers = {}
    for p in f.peers:gmatch("%d+") do peers[#peers + 1] = tonumber(p) end
  end
  -- (bots, standins: the places the room's own bots play, and those a bot
  -- plays for a person who left; from servers that let people take places.)
  self.incoming_save = {step = tonumber(f.step), parts = {}, peers = peers,
      places = f.bots and {bots = peer_set(f.bots), standins = peer_set(f.standins or ""),
          hard = peer_set(f.hard or ""), easy = peer_set(f.easy or "")} or nil}
end

function MultiplayerLobby:_onSAVEDATA(f)
  local save = self.incoming_save
  if save then save.parts[#save.parts + 1] = f.d end
end

function MultiplayerLobby:_onLOADEND()
  local save, session = self.incoming_save, self:_ownSession()
  self.incoming_save = nil
  if save and session then
    session.load_data = {step = save.step, data = table.concat(save.parts), peers = save.peers,
        places = save.places}
  end
end

--! A peer list ("1,3") in order; {} for nil.
local function peer_list(text)
  local list = {}
  for p in (text or ""):gmatch("%d+") do list[#list + 1] = tonumber(p) end
  return list
end

-- A quorum repair: most players agree with the referee, so only the others
-- (peers=) load its game. The players that agree hear about it and go on.
function MultiplayerLobby:_onREPAIRING(f)
  local session = self:_ownSession()
  if not session then return end
  self.log(string.format("multiplayer: the server repairs player(s) %s from step %s; this game goes on",
      tostring(f.peers), tostring(f.step)))
  session:othersRepairing(peer_list(f.peers))
end

function MultiplayerLobby:_onREPAIRED(f)
  local session = self:_ownSession()
  if session then session:othersRepaired(peer_list(f.peers)) end
end

function MultiplayerLobby:_onRESUME(f)
  local session = self:_ownSession()
  if not session then return end
  session.held = false
  self.log("multiplayer: resumed at step " .. tostring(f.step))
  -- Back in a co-op game after leaving it: this hospital counts again for
  -- the team's goals (MultiplayerSession:_markPlayerAway). (Not a bot playing
  -- for a person who left: that hospital stays away.)
  if session.rejoining and self.stand_in then
    session.rejoining = nil
  elseif session.rejoining then
    session.rejoining = nil
    local world = session.world
    local hospital = world and world.hospitals[session.hospital_index or 0]
    -- (Also where its assistant bots played on: the hold waits for them
    -- again, the bots go back to helping.)
    if hospital and (hospital.mp_player_away or hospital.mp_people_left) then
      session:issue({kind = "player_away", seat = session.hospital_index, away = 0, name = self.name})
    end
  end
  -- Only a word from the adviser: the game goes on where it was.
  -- (Not when somebody rejoins, nor when a saved game is continued: its
  -- save is loaded the same way, without a hold.)
  if not self.is_referee and session.repair_why == "desync" then
    session.notify("Your game got out of sync and was recovered successfully.")
  end
  session.repair_why = nil
end

--! Characters of save data per SAVEDATA line (lines are at most 64 KiB).
MultiplayerLobby.SAVE_CHUNK = 48000

--! Between game ticks (App:onTick): send the referee's save, or load the
--! shared one.
function MultiplayerLobby:serviceSaves(session)
  if session.local_save and session.step >= session.local_save.at then
    local kind, info = session.local_save.kind, session.local_save.info
    session.local_save = nil
    local ok, err = pcall(session.withoutBlueprints, session, function()
      self:_writeLocalSave(session, kind, info)
    end)
    if not ok then self.log("multiplayer: could not save: " .. tostring(err)) end
  end
  if session.save_at and session.step >= session.save_at then
    session.save_at = nil
    local persist = require("persist")
    local data
    session:withoutBlueprints(function() data = assert(persist.compress(SaveGame())) end)
    local text = MultiplayerLobby.toBase64(data)
    local parts = 0
    for i = 1, #text, MultiplayerLobby.SAVE_CHUNK do
      parts = parts + 1
      self:send("SAVEDATA", {d = text:sub(i, i + MultiplayerLobby.SAVE_CHUNK - 1)})
    end
    self:send("SAVED", {step = session.step, parts = parts})
    if session.save_goes_on then
      session.save_goes_on = nil -- (only the referee, or only some players, load it)
    else
      session.held = true -- until everybody, the referee too, has loaded it
    end
    self.log(string.format("multiplayer: sent the save at step %d (%d bytes)", session.step, #data))
  end
  local load = session.load_data
  if load then
    session.load_data = nil
    self:_loadShared(session, load.step, MultiplayerLobby.fromBase64(load.data), load.peers, load.places)
  end
end

--! Developers (debug menu, PLAY AS HOSPITAL): go on from another hospital's
--! side of a multiplayer game opened on its own, a bot's say, to see how it
--! grew, what it did and how it stands (Argus, 2026-11-22: to work out new
--! advice for the bots). Its messages, countdowns and camera become this
--! screen's; windows of the hospital before are closed. Refused while
--! playing online: every computer and the server go by the hospital each
--! player has.
--!return true when it switched
function MultiplayerLobby.playAsHospital(app, index)
  local ui, world = app.ui, app.world
  local hospital = world and world.mp_coop and world.hospitals[index]
  if not hospital then return false end
  if TheApp.mp_session then
    ui:playSound("wrong2.wav")
    if ui.adviser then ui.adviser:say({text = _S.multiplayer_window.play_as_online, priority = 10}) end
    return false
  end
  if hospital == ui.hospital then return true end
  -- (The other hospital's windows: staff, patients, rooms, reports.)
  for i = #(ui.windows or {}), 1, -1 do
    local window = ui.windows[i]
    if window ~= ui.bottom_panel and window ~= ui.menu_bar and not class.is(window, UIWatch) then window:close() end
  end
  world.mp_local_index = index
  ui.hospital = world:getUIHospital()
  if ui.bottom_panel then ui.bottom_panel:showOwnMessages() end
  MultiplayerLobby.showOwnWatches(world, ui)
  MultiplayerSession.lookAtHospital(ui, ui.hospital)
  return true
end

--! Multiplayer co-op, after loading a shared save: the countdown watches on
--! the screen are the ones of the computer that saved it (the referee's),
--! for its player's hospital. Close the other hospitals' watches and show
--! this player's own countdowns (opening, emergency, epidemic cover up), at
--! the time the game's own countdowns are at.
function MultiplayerLobby.showOwnWatches(world, ui)
  local mine = ui.hospital
  local shown = {}
  -- Vaccination mode is this screen's (the save has the saver's): off, and
  -- the cursor and the watch's button too.
  for _, hospital in ipairs(world.hospitals or {}) do
    if hospital.epidemic then hospital.epidemic.vaccination_mode_active = false end
  end
  if ui.app and ui.app.gfx and ui.cursor == ui.app.gfx:loadMainCursor("epidemic_hover") then
    ui:setCursor(ui.default_cursor)
  end
  for i = #(ui.windows or {}), 1, -1 do
    local window = ui.windows[i]
    if class.is(window, UIWatch) then
      if window.hospital == mine and not shown[window.count_type] then
        shown[window.count_type] = window
      else
        window:close()
      end
    end
  end
  local epidemic = mine.epidemic
  local wanted = {
    initial_opening = not mine.opened and mine.mp_opening or nil,
    emergency = mine.mp_emergency_timer,
    epidemic = epidemic and epidemic.mp_countdown and epidemic.timer and
        not epidemic.timer.closed and epidemic.timer or nil,
  }
  for _, kind in ipairs({"initial_opening", "emergency", "epidemic"}) do
    local countdown, window = wanted[kind], shown[kind]
    if countdown then
      -- (A watch further on than the loaded countdown cannot go back: a new
      -- one. UIWatch:mpSetCountdown draws the picture up to that point.)
      if window and not window:mpSetCountdown(countdown) then
        window:close()
        window = nil
      end
      if not window then
        window = UIWatch(ui, kind, mine)
        ui:addWindow(window)
        window:mpSetCountdown(countdown)
      end
    elseif window then
      window:close()
      window = nil
    end
    if kind == "epidemic" and epidemic then epidemic.watch = window end
    if kind == "epidemic" and window and window.end_button then window.end_button:setToggleState(false) end
  end
end

--! Each player's hospital from a loaded game's hospital names (a race of two
--! teams names every hospital after its player, MultiplayerLobby:_beginGame);
--! kept as it was unless every player has exactly one.
function MultiplayerLobby:_seatsFromSave(world, session)
  local seats, taken = {}, {}
  for p, name in pairs(self.peer_names or {}) do
    local found
    for i = 1, world.mp_coop.players do
      local hospital = world.hospitals[i]
      if hospital and MultiplayerLobby.capitals(tostring(hospital.name)) == name then
        if found then return end -- two hospitals of that name
        found = i
      end
    end
    if not found or taken[found] then return end
    seats[p], taken[found] = found, true
  end
  if not seats[session.peer_id] then return end
  for p, index in pairs(seats) do self.peer_hospital[p] = index end
  session.hospital_index = seats[session.peer_id]
end

--! The hospitals whose players (the peers the game started with) are all
--! in `set`: index -> true, or nil for none.
function MultiplayerLobby:_hospitalsOnlyOf(set)
  local only = {}
  for _, p in ipairs(self.start_peers or {}) do
    local index = self.peer_hospital and self.peer_hospital[p]
    if index then only[index] = (only[index] ~= false) and set[p] or false end
  end
  local out
  for index, yes in pairs(only) do
    if yes then
      out = out or {}
      out[index] = true
    end
  end
  return out
end

--! The hospitals whose bots are all hard (or all easy): index -> level, or
--! nil for none.
function MultiplayerLobby:_botLevels(hard, easy)
  local levels
  for level, set in pairs({hard = hard, easy = easy}) do
    for index in pairs(set and self:_hospitalsOnlyOf(set) or {}) do
      levels = levels or {}
      levels[index] = level
    end
  end
  return levels
end

function MultiplayerLobby:_loadShared(session, step, data, peers, places)
  local app = TheApp
  local persist = require("persist")
  local raw = assert(persist.decompress(data))
  local old_world = app.world
  -- This player's view (the save has the referee's): kept through a repair,
  -- with the transparent walls (Shift+X) and the warmth colours chosen.
  local view
  if old_world and app.ui and app.ui.getScreenOffset and not self.is_referee then
    local x, y = app.ui:getScreenOffset()
    view = {x = x, y = y, zoom = app.ui.zoom_factor, walls = app.ui.transparent_walls,
        walls_toggled = app.ui.toggled_transparency,
        warmth = old_world.map and old_world.map.temperature_display_method}
  end
  LoadGame(raw)
  local world = app.world
  -- The demo's Theme Hospital files cannot open a game made with the full
  -- game's (App:checkCompatibility), and the game a server sends is its
  -- referee's, which has the full game: a demo player starting or repaired
  -- there would stop with an error. Leave, and say why on the main menu
  -- (Jan, 2026-11-26).
  if app.using_demo_files and not self.is_referee and (not world or world == old_world) then
    self.log("multiplayer: the demo's files cannot open the server's game; back to the main menu")
    self:disconnect()
    app.mp_starting, app.mp_starting_ms = nil, nil
    app:loadMainMenu({_S.multiplayer_window.demo_not_supported})
    return
  end
  assert(world and world ~= old_world, "the shared save could not be loaded")
  -- Windows the referee's screen had open (the level's introduction, which
  -- nobody closes there) would pop up for every player again; so would a
  -- question box ("You have chosen to Quit...": every player saw it after
  -- repairs in Jan's game on eu2, 2026-11-07; the tick then would have
  -- taken them to the main menu).
  for i = #(app.ui.windows or {}), 1, -1 do
    local window = app.ui.windows[i]
    if class.is(window, UIInformation) or class.is(window, UIConfirmDialog) then window:close() end
  end
  -- The save is the referee's: show this player's own hospital again.
  if world.mp_coop then
    -- A race of two teams entered from the referee's game (a rejoin, or Theme
    -- Hospital files of another edition, whose map would seat the teams
    -- differently): each player's hospital is the one named after them.
    if session.rejoining and world.mp_coop.teams then self:_seatsFromSave(world, session) end
    world.mp_local_index = session.hospital_index
    -- The hospitals only the room's own bots play (a hidden bonus), and
    -- those a bot plays for a person who left (away; no hold waits for
    -- them): from the server, as people may take places in a running game
    -- (Jan, 2026-11-12). Every peer gets the same LOAD, so all set the same.
    local standin = places and places.standins or {}
    if places then
      world.mp_coop.bot_hospitals = self:_hospitalsOnlyOf(places.bots)
      world.mp_coop.bot_levels = self:_botLevels(places.hard, places.easy)
      local people, standins = {}, nil
      for _, p in ipairs(peers or session.peers or {}) do
        local index = p ~= 0 and self.peer_hospital and self.peer_hospital[p]
        if index and not standin[p] then people[index] = true end
      end
      for p in pairs(standin) do
        local index = self.peer_hospital and self.peer_hospital[p]
        if index and not people[index] then
          standins = standins or {}
          standins[index] = true
        end
      end
      world.mp_coop.standin_hospitals = standins
    end
    app.ui.hospital = world:getUIHospital()
    -- (and this player's messages and countdowns, not the referee's)
    if app.ui.bottom_panel then app.ui.bottom_panel:showOwnMessages() end
    MultiplayerLobby.showOwnWatches(world, app.ui)
    -- Epidemic icons show over this player's own patients only
    -- (Humanoid:setMood); the save has the referee's picture.
    for _, entity in ipairs(world.entities) do
      local moods = class.is(entity, Humanoid) and entity.active_moods
      if moods and (moods.epidemy1 or moods.epidemy2 or moods.epidemy3 or moods.epidemy4) then
        entity:setMood()
      end
    end
    -- Co-op: a hospital nobody plays in this game (a saved game continued by
    -- fewer players, or a player who left) does not count for the team's
    -- goals (World:checkIfGameWon). Every peer loads the save at the same
    -- step with the same players, so all mark the same hospitals. (The same
    -- for a team in a race of two teams.)
    if not world.mp_coop.competitive or world.mp_coop.teams then
      local present = {}
      for _, p in ipairs(peers or session.peers or {}) do
        local index = p ~= 0 and self.peer_hospital and self.peer_hospital[p]
        if index and not standin[p] then present[index] = true end
      end
      for i = 1, world.mp_coop.players do
        local hospital = world.hospitals[i]
        if hospital then
          -- (Somebody back, e.g. rejoined: the others hear it.)
          if hospital.mp_player_away and present[i] then
            MultiplayerSession.tellOthers(world, hospital,
                _S.multiplayer_window.player_back_note:format(hospital.name))
          end
          hospital.mp_player_away = (not present[i]) or nil
        end
      end
    end
  elseif not self.is_referee and world.hospitals[1] then
    -- One shared hospital: every computer names it after its own player (as
    -- World does at the start, not game state); the save has the referee's
    -- name, "Referee".
    world.hospitals[1].name = app.config.player_name
  end
  -- A continued or rejoined game's first game UI (no-op for the same menu bar).
  self:_addMultiplayerMenu(app.ui, MultiplayerLobby.worldMode(world))
  self:_attachChat(app.ui)
  session:restartAt(world, step, peers)
  -- The saved UI may still point at a room editor that is not open here
  -- (clicks would then be limited to that room).
  local room_builder = corsixth.require("mp_room_builder")
  room_builder.sanitizeUI(app.ui)
  local cleared = room_builder.clearStaleMarkers(world)
  if cleared > 0 then self.log("multiplayer: cleared " .. cleared .. " stale door/window markers") end
  -- "Attempt recovery" after an error switches the person it happened to
  -- off for good (entity.ticks = false). Every peer loads the same save, so
  -- every peer switches them on again here.
  for _, entity in ipairs(world.entities) do
    if entity.ticks == false and class.is(entity, Humanoid) then
      entity.ticks = true
      self.log(string.format("multiplayer: %s #%s moves again (it was stopped after an error)",
          tostring(entity.humanoid_class), tostring(entity.mp_id)))
      -- (A vaccination call whose actions went with the error: given up.)
      local epidemic = class.is(entity, Nurse) and entity.hospital and entity.hospital.epidemic
      if epidemic and epidemic:releaseLostVaccinationCall(entity) then
        self.log(string.format("multiplayer: Nurse #%s gave up a vaccination call she had lost",
            tostring(entity.mp_id)))
      end
    end
  end
  -- Rooms this player was furnishing by hand: their editors again.
  for _, entry in pairs(world.mp_furnishing or {}) do
    if entry.peer == session.peer_id and not self.is_referee then
      if entry.unbuilt then room_builder.startRedraw(world, entry) else room_builder.show(world, entry) end
    end
  end
  -- The shared speed is the saved one (older saves: the room's).
  world.mp_speed = world.mp_speed or self.shared_speed or "Normal"
  world.mp_hours = world.mp_hours or 0
  world:applySharedSpeed(world.mp_speed)
  if view and app.ui.scrollMap then
    if view.zoom and view.zoom ~= app.ui.zoom_factor then app.ui:setZoom(view.zoom) end
    app.ui:scrollMap(view.x - app.ui.screen_offset_x, view.y - app.ui.screen_offset_y)
    if app.ui.setWallsTransparent then
      app.ui.toggled_transparency = view.walls_toggled
      app.ui:setWallsTransparent(view.walls or false)
    end
    if view.warmth and world.map then world.map:setTemperatureDisplayMethod(view.warmth) end
  elseif not self.is_referee and world.mp_coop and app.ui and app.ui.hospital and app.ui.scrollMapTo then
    -- No view of this player's to keep (a place taken in a running game, a
    -- rejoin, a continued game): their own hospital, not where the referee's
    -- save looks (Argus, 2026-11-21: taking a bot's place, his camera was
    -- over another player's hospital).
    MultiplayerSession.lookAtHospital(app.ui, app.ui.hospital)
  end
  self.log(string.format("multiplayer: loaded the shared save at step %d (%d bytes): %s", step, #data,
      MultiplayerSession.defaultFingerprint(world)))
end

-- Starting and ending the game ------------------------------------------------

--! The level for a room with a hospital each: the original multiplayer map
--! LEVEL.L<players><n>, n = room level 1..5 -> 0..4, with what the level has
--! from mp_levels.
function MultiplayerLobby.coopLevelId(players, level)
  return corsixth.require("mp_levels").levelId(players, level)
end

-- Lists of game definitions that App:loadLuaFolder() fills in directory
-- listing order. That order differs between file systems (ext4 hashes, NTFS
-- sorts by name), and the game picks from these lists by index (new
-- patients' diseases, for example), so the same seed gave different games on
-- Windows and Linux.
local ORDERED_LISTS = {"diseases", "rooms", "objects", "walls"}

--! Sort the definition lists by id, the same on every platform, for a
--! multiplayer game. Single player keeps the original order, so it plays
--! exactly as before.
--!return (function) restores the original order
function MultiplayerLobby.useCanonicalOrder(app)
  local saved = {}
  for _, name in ipairs(ORDERED_LISTS) do
    local list = app[name]
    if type(list) == "table" then
      local original = {}
      for i, v in ipairs(list) do original[i] = v end
      saved[name] = original
      table.sort(list, function(a, b) return tostring(a.id) < tostring(b.id) end)
    end
  end
  return function()
    for name, original in pairs(saved) do
      local list = app[name]
      for i = #list, 1, -1 do list[i] = nil end
      for i, v in ipairs(original) do list[i] = v end
    end
  end
end

--! The ASSISTANT menu: what the bots in this player's hospital do, a tick for
--! each job (MultiplayerSession.ASSISTANT_JOBS). A click sends the switch to
--! everybody; the tick shows the game's state, so it changes once the command
--! has run. Building stays off when the room's game options say so.
function MultiplayerLobby:_assistantMenu()
  local lobby = self
  local function build_off()
    -- (One shared hospital has no world.mp_coop: the room's option then.)
    return MultiplayerSession.assistantsBuildOff(TheApp.world) or lobby:optionValue("helpers") == "0"
  end
  local jobs = UIMenu()
  for _, job in ipairs(MultiplayerSession.ASSISTANT_JOBS) do
    local name = job.name
    local function now()
      local world, ui = TheApp.world, TheApp.ui
      if not (world and ui and ui.hospital) then return job.default end
      if (name == "build" or name == "corridor") and build_off() then return false end
      return MultiplayerSession.assistantMay(world, ui.hospital, name)
    end
    jobs:appendCheckItem(_S.multiplayer_window["menu_assistant_" .. name], now(), function(item)
      local ui, session = TheApp.ui, TheApp.mp_session
      if (name == "build" or name == "corridor") and build_off() then
        item.checked = false
        ui:playSound("wrong2.wav")
        if ui.adviser then
          ui.adviser:say({text = _S.multiplayer_window.assistant_no_building, priority = 10})
        end
        return
      end
      if session then session:issue({kind = "assistant_job", job = name, on = item.checked and 1 or 0}) end
    end, nil, now)
  end
  return jobs
end

--! Does a bot play this player's hospital with them (their assistant, a bot
--! of their team's hospital, one standing in for a person who left), from
--! the server's list of the game's players? In a game of one shared
--! hospital any bot does.
function MultiplayerLobby:hospitalHasBot()
  local session = TheApp.mp_session
  local me = session and session.peer_id
  local seats = self.peer_hospital or {}
  for _, p in ipairs(self.game_players or {}) do
    if p.bot and p.peer ~= me and (not seats[me] or seats[p.peer] == seats[me]) then return true end
  end
  return false
end

--! The ASSISTANT menu in the MULTIPLAYER menu only while a bot plays this
--! player's hospital with them (Argus, 2026-11-28: it was there for
--! everybody). Put in or taken out when the players change (_onPLAYERS).
function MultiplayerLobby:_showAssistantMenu()
  local menu, item = self.mp_menu, self.mp_assistant_item
  if not (menu and item) then return end
  local want = self:hospitalHasBot()
  local at
  for i, it in ipairs(menu.items) do
    if it == item then at = i end
  end
  if want and not at then
    table.insert(menu.items, math.min(self.mp_assistant_at, #menu.items + 1), item)
    menu.has_size = false
  elseif at and not want then
    table.remove(menu.items, at)
    menu.has_size = false
    menu.hover_index = 0
  end
end

--! The MULTIPLAYER menu, once per menu bar: the player list; with a hospital
--! each also trades and research, and in a competitive game dirty tricks.
--!param mode (string) the room mode (MultiplayerLobby.MODES)
function MultiplayerLobby:_addMultiplayerMenu(ui, mode)
  if not (ui and ui.menu_bar) or self.mp_menu_bar == ui.menu_bar then return end
  local coop = MultiplayerLobby.hospitalEach(mode)
  self.mp_menu_bar = ui.menu_bar
  local menu = UIMenu()
  menu:appendItem(_S.multiplayer_window.menu_chat:format(UIMultiplayerChat.keyLabel()), function()
    local current = TheApp.ui
    if not current:getWindow(UIMultiplayerChatInput) then
      current:addWindow(UIMultiplayerChatInput(current))
    end
  end)
  menu:appendItem(_S.multiplayer_window.menu_chat_history, function()
    local current = TheApp.ui
    if not current:getWindow(UIMultiplayerChatHistory) then
      current:addWindow(UIMultiplayerChatHistory(current))
    end
  end)
  menu:appendItem(_S.multiplayer_window.menu_players, function()
    local current = TheApp.ui -- the menu bar outlives a desync repair's load
    current:addWindow(UIMultiplayerPlayers(current))
  end)
  -- (Only if some other hospital may trade with this one: with a hospital per
  -- team nobody has a team mate's hospital to trade with.)
  local world, partner = TheApp.world, false
  if coop and world and world.mp_coop then
    for i = 1, world.mp_coop.players do
      partner = partner or world:mpMayTrade(ui.hospital, world.hospitals[i])
    end
  end
  if partner then
    menu:appendItem(_S.multiplayer_window.menu_trade, function()
      local current = TheApp.ui
      current:addWindow(UIMultiplayerTrade(current))
    end)
    -- (Also on the research blackboard; this way needs no research room.
    -- Not when the room's owner switched research sharing off.)
    if not (world and world.mp_coop and world.mp_coop.sharing_off) then
      menu:appendItem(_S.multiplayer_window.menu_research, function()
        UIMultiplayerResearch.open(TheApp.ui)
      end)
    end
    -- A team mate's staff, to ask them for someone (with the other
    -- multiplayer screens: Argus, 2026-12-12). Not with only rivals.
    if #UIMultiplayerTeamStaff.teamMatesOf(ui) > 0 then
      menu:appendItem(_S.multiplayer_window.menu_team_staff, function()
        UIMultiplayerTeamStaff.open(TheApp.ui)
      end)
    end
  end
  if coop then
    -- Player colours under the patients and staff (MultiplayerSession.drawMarkers):
    -- off unless chosen, which the config keeps (players took them for health
    -- bars, and the patients' clothes show whose they are: 3 December 2026).
    local colours = UIMenu()
    local tags = TheApp.config.multiplayer_colour_tags
    MultiplayerSession.markers = (tags == "all" or tags == "others") and tags or "off"
    for _, choice in ipairs({"all", "others", "off"}) do
      colours:appendCheckItem(_S.multiplayer_window["menu_colours_" .. choice],
          MultiplayerSession.markers == choice, function()
            MultiplayerSession.markers = choice
            TheApp.config.multiplayer_colour_tags = choice
            TheApp:saveConfig()
          end, "mp_colours")
    end
    menu:appendMenu(_S.multiplayer_window.menu_colours, colours)
  end
  -- (Only while a bot plays this hospital too: _showAssistantMenu. Added
  -- here, so that the menu bar knows its place and level, and taken out
  -- again when no bot is there.)
  menu:appendMenu(_S.multiplayer_window.menu_assistant, self:_assistantMenu())
  self.mp_menu, self.mp_assistant_at, self.mp_assistant_item = menu, #menu.items, menu.items[#menu.items]
  -- What the bots say, on this computer only (saved in the config).
  local bot_chat = UIMenu()
  local labels = {auto = "menu_bot_chat_auto", every = "menu_bot_chat_all", useful = "menu_bot_chat_useful",
      off = "menu_bot_chat_off"}
  local setting = TheApp.config.multiplayer_bot_chat
  if setting == nil or setting == "all" then setting = "auto" end
  for _, choice in ipairs({"auto", "every", "useful", "off"}) do
    bot_chat:appendCheckItem(_S.multiplayer_window[labels[choice]], setting == choice, function()
          TheApp.config.multiplayer_bot_chat = choice
          TheApp:saveConfig()
        end, "mp_bot_chat")
  end
  menu:appendMenu(_S.multiplayer_window.menu_bot_chat, bot_chat)
  -- The scoreboard in the bottom right corner, on this computer only (saved
  -- in the config; off unless switched on: Jan, 2026-12-22).
  local mp_scores = corsixth.require("mp_scores")
  menu:appendCheckItem(_S.multiplayer_window.menu_scoreboard, mp_scores.boardOn(TheApp), function(item)
    TheApp.config.multiplayer_scoreboard = item.checked
    TheApp:saveConfig()
  end, nil, function() return mp_scores.boardOn(TheApp) end)
  if MultiplayerLobby.isRace(mode) and not (world and world.mp_coop and world.mp_coop.tricks_off) then
    menu:appendItem(_S.multiplayer_window.menu_sabotage, function()
      local current = TheApp.ui
      current:addWindow(UIMultiplayerSabotage(current))
    end)
  end
  -- Before Debug and Cheats (Argus, 2026-11-24).
  ui.menu_bar:addMenu(_S.multiplayer_window.menu_caption, menu,
      {_S.menu.debug, _S.menu.cheats_title})
  self:_showAssistantMenu()
end

--! The server's list of the players in this game (every 2 seconds): name,
--! connected or left, average round trip over the last 10 seconds, seconds
--! since it last heard from them, their last step, and a bot's level.
function MultiplayerLobby:_onPLAYERS(f)
  local list = {}
  for i = 1, tonumber(f.n) or 0 do
    list[#list + 1] = {
      peer = tonumber(f["peer" .. i]), name = f["name" .. i] or "?",
      connected = f["state" .. i] == "on", rtt = tonumber(f["rtt" .. i]) or -1,
      quiet = tonumber(f["quiet" .. i]) or 0, step = tonumber(f["step" .. i]) or 0,
      -- (A bot; standin: one playing for the person named, who left.)
      bot = f["bot" .. i] == "1", standin = f["standin" .. i] == "1",
      level = f["level" .. i] or "normal", -- (a bot's: easy, normal, hard)
    }
  end
  self.game_players = list
  self:_showAssistantMenu()
end

--! Load the agreed level and attach a lockstep session to it. A player
--! rejoining a running game (f.resume) gets no level: the game comes with the
--! shared save that everybody loads (see _loadShared).
-- The game starting (START) until its first step: the level loads in one
-- go, and a continued game, or a player with another edition's files, waits
-- for the referee's game; without a sign the screen looks frozen. A picture
-- only (TheApp.mp_starting, the start time; not game state), at most this
-- many seconds.
MultiplayerLobby.LOADING_LIMIT = 120
local loading_picture

--! Is the game's start pause still on (MultiplayerSession.START_PAUSE_MS
--! since START)? The loading picture stays up meanwhile.
function MultiplayerLobby.inStartPause(app)
  local since = app and app.mp_starting_ms
  local pause = MultiplayerSession.START_PAUSE_MS
  if not since or pause <= 0 then return false end
  return MultiplayerSession.defaultClock()() - since < pause
end

--! Is the game still starting (TheApp.mp_starting set, no step yet)?
function MultiplayerLobby.isStarting(app)
  local since = app.mp_starting
  if not since then return false end
  local session = app.mp_session
  if (session and session.step > 0) or os.time() - since > MultiplayerLobby.LOADING_LIMIT then
    app.mp_starting = nil
    return false
  end
  return true
end

--! "LOADING..." while the game starts: with `full`, on the original game's
--! loading picture (no hospital to see yet); else in a box over the map.
function MultiplayerLobby.drawLoading(canvas, full)
  local app = TheApp
  local scr_w, scr_h = canvas:getRenderSize()
  local s = app.gfx:getUIScale()
  local box_w, box_h = 240 * s, 36 * s
  local box_x, box_y = math.floor((scr_w - box_w) / 2), math.floor((scr_h - box_h) / 2)
  if full then
    canvas:fillBlack()
    loading_picture = loading_picture or app.gfx:loadRaw("Load01V", 640, 480)
    loading_picture:draw(canvas, math.floor((scr_w - 640) / 2), math.floor((scr_h - 480) / 2))
    box_y = math.floor((scr_h + 480) / 2 - box_h - 24 * s)
    if box_y + box_h > scr_h then box_y = scr_h - box_h - 8 * s end
  end
  canvas:drawRect(canvas:mapRGB(220, 220, 220), box_x - s, box_y - s, box_w + 2 * s, box_h + 2 * s)
  canvas:drawRect(canvas:mapRGB(40, 24, 64), box_x, box_y, box_w, box_h)
  local font = app.gfx:loadFontAndSpriteTable("QData", "Font01V", nil, nil, {ttf_shadow = true, apply_ui_scale = true})
  font:draw(canvas, _S.multiplayer_window.loading, box_x, box_y, box_w, box_h)
end

--! The loading picture at once (the level then loads without a frame drawn).
function MultiplayerLobby.showLoadingNow(app)
  local video = app.video
  if not video or not app.gfx then return end
  pcall(function()
    video:startFrame()
    MultiplayerLobby.drawLoading(video, true)
    video:endFrame()
  end)
end

-- Each player's own settings (Customise) that decide who the patients are and
-- what they do. In a multiplayer game everybody plays with the defaults: on
-- eu2 2026-12-23 one player had Fractured Bones for men and women, and every
-- such patient put their game out of sync with the others'.
MultiplayerLobby.PATIENT_RULES = {
  disable_fractured_bones_females = true,
  alien_dna_only_by_emergency = true,
  alien_dna_must_stand = true,
  alien_dna_can_knock_on_doors = false,
}

--! The alien patients' rules are copied from the settings when the game
--! starts (diseases/alien_dna.lua): copy them again after a change.
local function apply_alien_rules(app)
  local alien = app.diseases and app.diseases.alien_dna
  if not alien then return end
  alien.must_stand = app.config.alien_dna_must_stand
  alien.only_emergency = app.config.alien_dna_only_by_emergency
end

--! Play by the server's settings and the common patient rules until
--! restoreRules; the player's own are kept in `saved_config`.
--!param f (table) The server's START.
function MultiplayerLobby:shareRules(app, f)
  local config = app.config
  self.saved_config = {
    grant_wage_increase = config.grant_wage_increase,
    free_build_mode = config.free_build_mode,
    pregnancy = config.pregnancy,
  }
  config.grant_wage_increase = f.grant_wage_increase == "1"
  config.free_build_mode = f.free_build_mode == "1"
  config.pregnancy = f.pregnancy == "1" -- (the room's game option)
  for name, value in pairs(MultiplayerLobby.PATIENT_RULES) do
    self.saved_config[name] = config[name]
    config[name] = value
  end
  apply_alien_rules(app)
end

--! The game ended: the player's own settings again.
function MultiplayerLobby:restoreRules(app)
  if not self.saved_config then return end
  for k, v in pairs(self.saved_config) do app.config[k] = v end
  self.saved_config = nil
  apply_alien_rules(app)
end

function MultiplayerLobby:_beginGame(f)
  local app = TheApp
  app.mp_starting_ms = nil
  if not self.is_referee then
    app.mp_starting = os.time()
    app.mp_starting_ms = MultiplayerSession.defaultClock()()
    MultiplayerLobby.showLoadingNow(app)
  end
  local peers = {}
  for p in (f.peers or ""):gmatch("%d+") do peers[#peers + 1] = tonumber(p) end
  self.start_peers = peers
  local resume = f.resume == "1"
  -- The players now (some may have left); `peers` stays the start order.
  local active = peers
  if f.active then
    active = {}
    for p in f.active:gmatch("%d+") do active[#active + 1] = tonumber(p) end
  end
  -- Gameplay settings come from the server so every peer simulates the
  -- same rules (handover README, lesson 4). Restored when the game ends.
  self:shareRules(app, f)

  local my_index = 1
  -- A new game: each player's colour (their hospital) and team decide the
  -- hospitals, worked out the same way on every peer (MultiplayerLobby.layout).
  -- A continued game comes with its mode, and the server's seats.
  local colour_of, team_of = {}, {}
  for p, c in (f.colours or ""):gmatch("(%d+):(%d+)") do colour_of[tonumber(p)] = tonumber(c) end
  for p, team in (f.teams or ""):gmatch("(%d+):(%d+)") do team_of[tonumber(p)] = tonumber(team) end
  local layout
  if f.colours and not f.seats then
    layout = MultiplayerLobby.layout(peers, colour_of, team_of, function(count)
      local mp_levels = corsixth.require("mp_levels")
      return mp_levels.hospitalTiles(app, count, tonumber(f.level) or 1)
    end, tonumber(f.level) or 1)
  end
  local mode = layout and layout.mode or f.mode
  local coop = MultiplayerLobby.hospitalEach(mode)
  -- Each player's hospital (for the player list): from the layout, or as the
  -- server seated them in a continued game; or all share hospital 1.
  self.peer_hospital = {}
  for i, p in ipairs(peers) do
    self.peer_hospital[p] = coop and (layout and layout.peer_hospital[p] or i) or 1
  end
  for p, index in (f.seats or ""):gmatch("(%d+):(%d+)") do
    if coop then self.peer_hospital[tonumber(p)] = tonumber(index) end
  end
  self.game_players = nil
  if coop then
    -- Names from START (in peer order), so a peer that never saw the room
    -- (the server's referee) names the hospitals the same way. A hospital is
    -- named after all its players ("ANN + BEN").
    local start_names = {}
    for n in (f.names or ""):gmatch("[^,]+") do start_names[#start_names + 1] = n end
    self.peer_names = {}
    for i, p in ipairs(peers) do self.peer_names[p] = start_names[i] and MultiplayerLobby.capitals(start_names[i]) end
    local names = {}
    -- (An assistant helps its person: the hospital is named after the
    -- person only, START's assists. Jan, 2026-11-28: "JANBA + BOT DORA" did
    -- not fit the Players window.)
    local assists = {}
    for p in (f.assists or ""):gmatch("%d+") do assists[tonumber(p)] = true end
    local helpers = {}
    for i, p in ipairs(peers) do
      local player = self.players[p]
      local index = self.peer_hospital[p]
      local name = MultiplayerLobby.capitals(start_names[i] or (player and player.name) or ("Player " .. p))
      if assists[p] then
        helpers[index] = helpers[index] or name
      else
        names[index] = names[index] and (names[index] .. " + " .. name) or name
      end
      if p == tonumber(f.peer) then my_index = index end
    end
    -- (A hospital only assistants play, should one: their names.)
    for index, name in pairs(helpers) do names[index] = names[index] or name end
    local count = layout and layout.count or #peers
    -- Hospitals that only bots play (none of their players a person): a
    -- hidden monthly bonus, World:onEndMonth. (From START: the referee never
    -- saw the room's list of players.)
    local is_bot, bot_only = {}, {}
    for p in (f.bots or ""):gmatch("%d+") do is_bot[tonumber(p)] = true end
    for _, p in ipairs(peers) do
      local index = self.peer_hospital[p]
      if index then bot_only[index] = (bot_only[index] ~= false) and is_bot[p] or false end
    end
    local bot_hospitals
    for index, only in pairs(bot_only) do
      if only then
        bot_hospitals = bot_hospitals or {}
        bot_hospitals[index] = true
      end
    end
    -- (Their bots' level, easy or hard: World.MP_BOT_LEVEL_BONUS.)
    local bot_levels = self:_botLevels(peer_set(f.hard or ""), peer_set(f.easy or ""))
    -- A saved game continued: the server gave every player a hospital.
    for p, index in (f.seats or ""):gmatch("(%d+):(%d+)") do
      if tonumber(p) == tonumber(f.peer) then my_index = tonumber(index) end
    end
    app.mp_coop = {players = count, local_index = my_index, names = names,
        competitive = MultiplayerLobby.isRace(mode), teams = layout and layout.teams,
        team_hospitals = mode == "teamshared" or nil, colours = layout and layout.colours,
        mode = mode, bot_hospitals = bot_hospitals, bot_levels = bot_levels,
        auctions_off = f.auctions == "0" or nil,
        auctions_all = f.auctions == "2" or nil,
        -- (SPECIALISTS is about sharing: never off there.)
        tricks_off = f.tricks == "0" or nil,
        sharing_off = f.sharing == "0" and not MultiplayerLobby.fixedTeamsLevel(tonumber(f.level) or 1) or nil,
        -- (tricks=2: every trick from the start, sabotage.unlockMonth; no
        -- button, for the test rooms.)
        tricks_anytime = f.tricks == "2" or nil,
        helpers_off = f.helpers == "0" or nil, rats_on = f.rats == "1" or nil,
        patients = tonumber(f.patients or MultiplayerLobby.PATIENTS_DEFAULT), staff_shared = f.staff == "2" or nil}
  end
  f.mode = mode -- (the menu, the bots)

  self.restore_order = MultiplayerLobby.useCanonicalOrder(app)
  local world
  if not resume then
    math.randomseed(tonumber(f.seed))
    local level = tonumber(f.level) or 1
    local level_id = coop and MultiplayerLobby.coopLevelId(app.mp_coop.players, level) or level
    -- (While the level loads there is no session yet; research picks its
    -- first targets then, in the same order on every computer only if it
    -- knows it is a multiplayer game: ResearchDepartment's research_pairs.)
    app.mp_loading = true
    local loaded = app:loadLevel(level_id, f.difficulty or "full", nil, nil, nil, nil,
        _S.errors.load_level_prefix, nil)
    app.mp_loading = nil
    if not loaded or not app.world then
      app.mp_coop = nil
      app.mp_starting = nil
      error("level " .. tostring(level_id) .. " could not be loaded")
    end
    world = app.world
  end
  app.mp_coop = nil
  local lobby = self
  local session = MultiplayerSession({
    world = world,
    peer_id = tonumber(f.peer),
    peers = active,
    transport = self.transport,
    delay = tonumber(f.delay) or 2,
    log = function(msg) lobby.log("multiplayer: " .. msg) end,
    notify = function(msg)
      lobby.log("multiplayer: notice: " .. tostring(msg))
      local ui = TheApp.ui -- a desync repair loads another world and UI
      if TheApp.world and ui and ui.adviser then
        ui.adviser:say({text = msg, priority = 10})
      end
    end,
    control = function(line) lobby:handleLine(line) end,
    -- The referee (peer 0) only watches: it never issues commands, and the
    -- players never wait for it.
    observer = self.is_referee,
    send_cosmetic = function(fields) lobby:send("SHOW", fields) end,
    peer_name = function(p) local pl = lobby.players and lobby.players[p] return pl and pl.name end,
    send_diagnostics = function(step, text)
      for i = 1, #text, 3000 do
        lobby:send("DIAG", {step = step, part = math.floor(i / 3000) + 1, text = text:sub(i, i + 2999)})
      end
    end,
    request_speed = function() end, -- speed changes are set_speed commands
  })
  session.lobby = self
  session.max_speed = f.max_speed
  session.speed_control = f.speed_control
  -- The referee follows as fast as the players allow.
  if self.is_referee then session.unpaced, session.steps_per_tick = true, 32 end
  session.hospital_index = my_index
  app.mp_session = session
  self.shared_speed = f.speed or "Normal"
  if resume then
    session.held = true -- until the shared save is loaded and the server resumes
    session.rejoining = true
    self.log("multiplayer: rejoining; waiting for the shared save")
    return
  end
  self:_addMultiplayerMenu(world.ui, f.mode)
  self:_attachChat(world.ui)
  world.mp_speed = f.speed or "Normal" -- the shared speed (set_speed commands)
  if f.slowstart == "1" then world.mp_speed = MultiplayerSession.startSlowStart(world) end
  world.mp_hours = 0
  world:applySharedSpeed(world.mp_speed)
  self.log(string.format("multiplayer: playing as %s of %s, seed %s, delay %s, max speed %s",
      f.peer, f.peers, f.seed, f.delay, tostring(f.max_speed)))
end

--! Called when the game world goes away (level lost, back to the main menu).
function MultiplayerLobby:_endSession()
  local app = TheApp
  if app and app.mp_session and app.mp_session.lobby == self then
    app.mp_session = nil
    MultiplayerSession.traceRandomDraws(false)
  end
  if app then self:restoreRules(app) end
  if self.restore_order then
    self.restore_order()
    self.restore_order = nil
  end
end

function MultiplayerLobby:worldExited()
  if self.state == "in_game" then
    self:_endSession()
    self:disconnect()
  end
end
