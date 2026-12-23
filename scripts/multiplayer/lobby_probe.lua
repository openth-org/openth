-- Multiplayer through the relay server (mp_server/), driven like a player:
-- main menu -> Multiplayer -> connect -> create or join a room -> ready ->
-- start, then lockstep play with actions through the real game windows.
-- Run through the CorsixTH executable with --interpreter=<this file>.
--
-- Environment:
--   CORSIXTH_SOURCE   checkout root (required)
--   MP_ROLE           host (creates the room and starts) | join
--   MP_SERVER         server address host:port          (default 127.0.0.1:47800)
--   MP_NAME           player name
--   MP_ROOM, MP_PASSWORD  room to create or join         (default probe / secret)
--   MP_JOIN_PASSWORD  password the joiner types (default MP_PASSWORD)
--   MP_TAKE_SEAT      join a running game in this place (peer number) from the
--                     list of places it shows (a bot's, or a player's who left)
--   MP_PLAYERS        players the host waits for         (default 2)
--   MP_COOP           1: the host creates a co-op room (a hospital each)
--   MP_ADD_BOTS       the host clicks this many empty places in the room to
--                     add bots (the server must run them)
--   MP_MODE           the setup the host wants: shared, coop, competitive, teams or teamshared
--                     (the room seats newcomers that way; with teamshared the host then
--                     gives every team one colour, as a person would)
--   MP_TEAM           in a race of teams: this player's team (1 to 4), picked with the
--                     team button on their line
--   MP_SCENARIO       light | busy | none                (default light; none: no
--                     test setup, to join a game a person hosts)
--   MP_STEPS          game hours to play                 (default 1500)
--   MP_FAST           1: one lockstep step per tick, whatever the speed (test
--                     only, default 1); 0: steps at the game's own pace
--   MP_WIN_LETTER     <n>:<seconds>: with movies = true in the config, answer
--                     the win video's letter with button n (1 the tick, 2 the
--                     cross, 0 not at all) that long after the video starts;
--                     needs MP_REALTIME
--   MP_REALTIME       1: tick every 18 ms like the real game (default: as fast
--                     as possible)
--   MP_UI_SCRIPT      ";"-separated "hour:action[:arg]":
--                       buy:<object>, hire:<class>      as in ingame_probe.lua; hire:Doctor:surgeon for a skill
--                       room:<id>:<w>:<h>[:window]      draw a room in the room editor
--                       crowdroom:<id>:<w>:<h>          draw it where somebody stands
--                       vip[:<hospital>]                make a VIP visit fax appear for
--                                                       a hospital (test-only command)
--                       emergency[:<hospital>]          an emergency fax for a hospital
--                                                       (test-only command)
--                       answerfax:<type>:<n>            open the first fax of <type> and
--                                                       click choice <n> in the fax window
--                       openhospital                    click the opening watch's button
--                       edge:top|right                  scroll to that edge of the map, screenshot
--                       key:<name>                      press a key (return, escape, ...)
--                       furnishall:<gap>                every room this hospital can build, by hand
--                       openfax:<type>                  open the first fax of a type, leave it open
--                       staffsend                       staff management: send the first doctor
--                       rebuildcrashed                  clear a destroyed room away and build it again
--                       buyinroom:<object>:<room>       buy an object, put it into such a room
--                       researchlists                   log the share list for each other player
--                       buyunder:<object>               buy an object, put it where someone stands
--                       givemoney:<amount>              co-op trade window: send money
--                       sendstaff:<class>               co-op trade window: send the first
--                                                       member of staff of that class
--                       loan                            bank manager: borrow $5,000
--                       priceup                         casebook: raise the first price by 1%
--                       research:<area>                 research window: -1% for an area
--                       heatup                          town map: radiators one step warmer
--                       bonus:<class>, raise:<class>    staff management: bonus or 10% raise
--                                                       for the first member of staff of <class>
--                       sendhome                        patient window: send this hospital's
--                                                       first patient home
--                       pause[:<ticks>]                 press P (shared through the server),
--                                                       optionally <ticks> later; works
--                                                       while the game is paused
--                       unpause[:<ticks>]               P again, <ticks> after the shared
--                                                       pause has arrived here
--                       speed:<name>                    choose a speed in the menu
--                       quit                            close the connection and stop
--                       cheat                           change money locally only (must desync)
--                       transparent                     transparent walls on (Shift+X): a view
--                                                       of this player only (must not desync)
--                       warmth:<n>                      warmth colours <n> (1-3), this view only
--                       wallcount                       log how many corridor tiles count as by a wall
--                       faxtexts                        log the first line of each of this player's faxes
--                       furnishroom:<id>:<w>:<h>        draw a room and place its furniture
--                                                       by hand, one object at a time
--                       cancelroom:<id>:<w>:<h>         draw a room, cancel while furnishing
--                       editroom:<id>:<steps>           edit a room (see builder.edit_tick)
--   MP_FURNISH_PACE   game hours between furnishing steps (default 0)
--   MP_CONTINUE       host: create the room continuing a saved multiplayer
--                     game (its label, or "latest"); UI action mpsave saves one
--                     (mpsavebox:<name>: through File > Save's name box)
--   MP_SHOW_LOAD      host: before creating the room, Load MP game with two made-up
--                     saves: pick one, then x (a new game again)
--   MP_SHOW_LEVELS    host: before creating the room, the level browser: level 7 on the
--                     map for 4 players, the shared hospital's level 3, then level 6 chosen
--   MP_SHOT_LEVEL     with MP_SHOW_LEVELS: also a picture of that level's page
--   MP_SHOT_PLAYERS   with MP_SHOT_LEVEL: for that many players
--   MP_SHOT_MAPS      with MP_SHOW_LEVELS: "<players>:<level>,<level>,...": a picture of
--                     each level's map for that many players ("map-<players>-<level>")
--   MP_UI_COMMANDS    optional file; every line added to it while the game
--                     runs is done at once, as "action[:arg]" (the actions above),
--                     to direct a scripted player during a game with a person
--   MP_DRAW_EVERY     draw a frame every N ticks (0 = never)
--   MP_SHOT_DIR       if set, save screenshots (PNG) of the lobby views and of
--                     moments in the game there, named <player>-<what>.png;
--                     the UI script action shot:<what> takes one more
--   MP_PHOTO_MONTHS   with MP_SHOT_DIR: ","-separated game months (6 = six
--                     months in); at each, a picture of every other hospital,
--                     zoomed to fit its buildings (where the renderer can zoom;
--                     else 1:1, centred), named h<n>-m<months>.png
--   MP_LUA_CPATH, MP_LUA_PATH  where to find LuaSocket
local args = {...}
local unpack_args = table.unpack or unpack
local source_dir = assert(os.getenv("CORSIXTH_SOURCE"), "Missing CORSIXTH_SOURCE")
local role = assert(os.getenv("MP_ROLE"), "Missing MP_ROLE")
local server = os.getenv("MP_SERVER") or "127.0.0.1:47800"
local name = os.getenv("MP_NAME") or role
local room = os.getenv("MP_ROOM") or "probe"
local password = os.getenv("MP_PASSWORD") or "secret"
local join_password = os.getenv("MP_JOIN_PASSWORD") or password
local want_players = tonumber(os.getenv("MP_PLAYERS") or "2")
local scenario = os.getenv("MP_SCENARIO") or "light"
-- Seconds without progress before giving up (default 20, 30 while paused);
-- longer when playing with a person, who may pause or read a fax.
local stall_limit = tonumber(os.getenv("MP_STALL_LIMIT") or "")
local target = tonumber(os.getenv("MP_STEPS") or "1500")
local fast = (os.getenv("MP_FAST") or "1") == "1"
local draw_every = tonumber(os.getenv("MP_DRAW_EVERY") or "0")
local coop = os.getenv("MP_COOP") == "1"
local room_mode = os.getenv("MP_MODE") or (coop and "coop" or "shared")
local shot_dir = os.getenv("MP_SHOT_DIR")
local photo_months = {}
for m in (os.getenv("MP_PHOTO_MONTHS") or ""):gmatch("%d+") do photo_months[#photo_months + 1] = tonumber(m) end
local photos_done = {}
-- The start pause (MultiplayerSession.START_PAUSE_MS): off in tests unless
-- MP_START_PAUSE gives one (timing checks count from the start).
local start_pause = tonumber(os.getenv("MP_START_PAUSE") or "") or 0
-- With the server's referee a desync is repaired: keep playing through it.
local expect_repair = os.getenv("MP_EXPECT_REPAIR") == "1"
-- Join a running game again (this name left it earlier).
local take_seat = tonumber(os.getenv("MP_TAKE_SEAT") or "")
local rejoin = os.getenv("MP_REJOIN") == "1" or take_seat ~= nil
-- MP_AUTO_ROOMS=1: a joining player types the password first and waits;
-- the room list (which has no Refresh) must show the room by itself.
local auto_rooms = os.getenv("MP_AUTO_ROOMS") == "1"

-- Patients' waits in queues per hospital index (see Queue.mp_probe_push):
-- served/left counts, their total days, the longest served wait.
local probe_queue_times = {}

local function log(msg)
  io.stdout:write("[" .. name .. "] " .. msg .. "\n")
  io.stdout:flush()
end

if os.getenv("MP_LUA_CPATH") then package.cpath = os.getenv("MP_LUA_CPATH") .. ";" .. package.cpath end
if os.getenv("MP_LUA_PATH") then package.path = os.getenv("MP_LUA_PATH") .. ";" .. package.path end

local builder = assert(loadfile(source_dir .. "/scripts/multiplayer/probe_builder.lua"))()

local ui_script = {}
local commands_file = os.getenv("MP_UI_COMMANDS")
-- Game hours to wait between the steps of furnishing a room (for a person
-- watching; default none).
local furnish_pace = tonumber(os.getenv("MP_FURNISH_PACE") or "")
-- MP_HOVER=1: while furnishing a room by hand, move the object picture over
-- the room every tick, as a player's mouse does (other objects, facings).
local hover = os.getenv("MP_HOVER") == "1"
local hover_n = 0
local commands_seen = 0
if commands_file then
  -- Only lines added from now on count.
  local f = io.open(commands_file, "r")
  if f then for _ in f:lines() do commands_seen = commands_seen + 1 end f:close() end
end
for entry in (os.getenv("MP_UI_SCRIPT") or ""):gmatch("[^;]+") do
  local hour, action, arg = entry:match("^(%d+):(%w+):?(.*)$")
  ui_script[#ui_script + 1] = {hour = tonumber(hour), action = action, arg = arg}
end

local socket

-- MP_REALTIME=1: tick every 18 ms like the real game (SDL timer), not as
-- fast as possible.
local realtime = os.getenv("MP_REALTIME") == "1"
local next_tick
local watch_movie -- (MP_WIN_LETTER, below)
local function tick()
  if realtime then
    local now = socket.gettime()
    if next_tick and now < next_tick then socket.sleep(next_tick - now) end
    next_tick = math.max(now, next_tick or now) + 0.018
  end
  TheApp:onTick()
  if watch_movie then watch_movie() end
end

-- Tick the menus until cond() is true (or fail after `seconds`).
local function wait_for(what, cond, seconds)
  local deadline = socket.gettime() + (seconds or 20)
  while not cond() do
    if socket.gettime() > deadline then error("timed out waiting for " .. what) end
    tick()
    socket.sleep(0.01)
  end
end

local function lobby_window()
  return TheApp.ui:getWindow(UIMultiplayer)
end

--! MP_TEAM (1 to 4) is this player's team, picked with the team button on
--! their line (as a person clicks it: once per team further on).
local function pick_team(lobby)
  local want = tonumber(os.getenv("MP_TEAM") or "")
  if not want then return end
  local clicked_at, clicked_team = nil, nil
  wait_for("team " .. want, function()
    local me = lobby.players[tonumber(lobby.room.peer)]
    if me and tonumber(me.team) == want then return true end
    local win = lobby_window()
    -- (One click at a time: the next once the last one is shown.)
    if me and win and win.team_buttons and clicked_team ~= me.team then
      clicked_at, clicked_team = socket.gettime(), me.team
      win:clickTeam(tonumber(lobby.room.peer))
    end
    return false
  end, 15)
  log(string.format("UI: on team %d (clicked %s)", want, clicked_at and "yes" or "no"))
end

--! The room's colours and teams, for the log ("peer=colour/team ...").
local function seats_text(lobby)
  local parts = {}
  for peer = 1, MultiplayerLobby.PLACES do
    local p = lobby.players[peer]
    if p then parts[#parts + 1] = string.format("%s=%s/%s", p.name, tostring(p.colour), tostring(p.team)) end
  end
  return table.concat(parts, " ")
end

local shots_taken = {}
-- The doctor "senddeskdoctor" sent (for "staffwhere").
local sent_desk_doctor
local report_seen, hold_box_logged, hold_time_shown -- (the annual report; the box while the game waits, its time line)
local briefing_seen -- (the step the level's briefing was first seen)
local filming -- see the "film" action
local held_room -- see the "holdroom" action
local moved_from -- where the last object moved by "moveobject" stood
local held_user -- see the "holduser" action
--! The text of a game string (they are proxies), as plain text.
local function plain_text(text)
  return (tostring(text):gsub("^<LocalisedString> Current value:%s*", ""))
end
--! Draw a frame and save it as <shot_dir>/<name>-<what>.png (once per what).
--!param keep_info (bool) optional; leave the information popups open
local function shot(what, keep_info)
  if not shot_dir or shots_taken[what] then return end
  shots_taken[what] = true
  -- Close information popups so the map (or the main menu, under a test
  -- machine's warning about missing movies) is visible.
  -- (Not the level's briefing a test keeps open: MP_KEEP_BRIEFING.)
  local keep_briefing = (tonumber(os.getenv("MP_KEEP_BRIEFING") or "") or 0) > 0
  if not keep_info then
    for i = #TheApp.ui.windows, 1, -1 do
      local win = TheApp.ui.windows[i]
      if class.is(win, UIInformation) and not (keep_briefing and win.mp_briefing) then win:close() end
    end
  end
  -- (Twice: a screenshot shows the frame before the last one drawn.)
  TheApp:drawFrame()
  TheApp:drawFrame()
  local path = shot_dir .. "/" .. name .. "-" .. what .. ".png"
  local ok, err = TheApp.video:takeScreenshot(path)
  log(ok and ("SHOT " .. path) or ("SHOT FAILED " .. tostring(err)))
end

-- MP_WIN_LETTER: a person at the win video. This loop gets no SDL events, so
-- the engine's "movie over" is told here: its length is up, or it was stopped.
if os.getenv("MP_WIN_LETTER") then
  local choice, seconds = os.getenv("MP_WIN_LETTER"):match("^(%d):([%d.]+)$")
  choice, seconds = tonumber(choice), tonumber(seconds)
  local started, stopped, clicked, over
  watch_movie = function()
    local movie = TheApp.moviePlayer
    local session = TheApp.mp_session
    local step = session and session.step or -1
    local now = socket.gettime()
    if not movie.playing then
      if started then
        log(string.format("UI: the win video is over at step %d after %.1f s, in the %s", step, now - started,
            TheApp.world and "game" or "main menu"))
        started = nil
      end
      return
    end
    if not started then
      started, stopped, clicked, over = now, false, false, false
      log(string.format("UI: the win video starts at step %d (%.0f ms long)", step, movie.movie_length))
      local stop = movie.stop
      movie.stop = function(...) stopped = true; movie.stop = nil; return stop(...) end
    end
    TheApp:drawFrame()
    local letter = movie.win_letter
    if letter and letter.shown and letter.typed then shot("win-letter", true) end
    if letter and letter.shown and choice > 0 and not clicked and now - started >= seconds then
      clicked = true
      log(string.format("UI: letter answered with %d at step %d", choice, step))
      local at = choice == 1 and 390 or 340
      local x, y = letter.x + (at + 20) * letter.vs, letter.y + 421 * letter.vs
      letter.typed = true
      movie:onMouseDown("left", x, y)
      movie:onMouseUp("left", x, y)
    end
    if not over and (stopped or (not movie.letter_held and (now - started) * 1000 > movie.movie_length + 300)) then
      over = true
      TheApp:onMovieOver()
    end
  end
end

--! A picture with the tooltip of the screen point (x, y, unscaled UI units)
--! shown, as the mouse resting there shows it.
local function tip_shot(what, x, y)
  local ui = TheApp.ui
  local s = TheApp.gfx:getUIScale()
  ui.cursor_x, ui.cursor_y = math.floor(x * s), math.floor(y * s)
  ui.tooltip = ui:getTooltipAt(ui.cursor_x, ui.cursor_y)
  ui.tooltip_counter = 0
  log(string.format("UI: tooltip %s at %d,%d: %s", what, ui.cursor_x, ui.cursor_y,
      ui.tooltip and plain_text(ui.tooltip.text) or "none"))
  shot(what, true)
  ui.tooltip, ui.tooltip_counter = nil, nil
end

--! Centre the game view on a map tile.
local function look_at(tx, ty)
  local ui = TheApp.ui
  local x, y = TheApp.map:WorldToScreen(tx, ty)
  ui:scrollMapTo(x, y)
end

--! A picture of hospital h: its buildings zoomed to fit the screen.
local function photo_hospital(world, h, what)
  local hosp, ui = world.hospitals[h], world.ui
  local index = hosp:getPlayerIndex()
  local th = world.map.th
  local mw, mh = th:size()
  local sx0, sy0, sx1, sy1
  local flags = {}
  for ty = 1, mh do
    for tx = 1, mw do
      th:getCellFlags(tx, ty, flags)
      if flags.hospital and flags.owner == index then
        local x, y = TheApp.map:WorldToScreen(tx, ty)
        sx0, sy0 = math.min(sx0 or x, x), math.min(sy0 or y, y)
        sx1, sy1 = math.max(sx1 or x, x), math.max(sy1 or y, y)
      end
    end
  end
  if not sx0 then return end
  local sw, sh = TheApp.video:getRenderSize()
  local zoom = math.min(1, sw / (sx1 - sx0 + 160), (sh - 70) / (sy1 - sy0 + 160))
  zoom = math.max(zoom, ui:calculateMinimumZoom())
  -- (GameUI:draw falls back to 1:1 where the renderer cannot scale.)
  if zoom < 1 and not TheApp.video:scale(zoom) then zoom = 1 end
  TheApp.video:scale(1)
  ui:setZoom(zoom)
  ui:scrollMapTo((sx0 + sx1) / 2, (sy0 + sy1) / 2 + 40 / zoom)
  log(string.format("UI: photo of hospital %d (%s) at step %d, zoom %.2f", h, hosp.name,
      TheApp.mp_session and TheApp.mp_session.step or 0, zoom))
  shot(what)
  ui:setZoom(1)
end

--! MP_ASSISTANT=1: this player clicks "+ Add assistant" beside their own
--! line in the room (the assistants' column, UIMultiplayer:clickSide), waits
--! until the bot has joined their hospital, and logs the room's lines and the
--! column (with MP_SHOT_DIR: pictures before and after; and the menu on the
--! player's own line, which offers one too).
local function add_assistant(lobby)
  if os.getenv("MP_ASSISTANT") ~= "1" then return end
  local me = tonumber(lobby.room.peer)
  wait_for("the room window", function() return lobby_window() and lobby_window().view == "room" end, 10)
  -- (As a person would: once the lobby offers it.)
  wait_for("an assistant offered", function() return lobby:mayAddAssistant(me) end, 20)
  local win = lobby_window()
  win:_updateRoom()
  local function column()
    local out = {}
    for k, panel in ipairs(win.side_panels or {}) do
      local e = win.side_entry and win.side_entry[k]
      out[k] = plain_text(panel.label or "") .. (e and e.helper and (" (" .. e.helper.name .. ")") or "")
    end
    return table.concat(out, " | ")
  end
  local line
  for k = 1, #win.player_panels do
    local e = win.side_entry and win.side_entry[k]
    if e and e.add == me then line = k end
  end
  log("UI: assistants column before: " .. column())
  shot("assistant-add")
  -- (The menu on this player's own line offers one too.)
  local my_line
  for k = 1, #win.player_panels do
    local p = win:rowPlayer(k)
    if p and tonumber(p.peer) == me then my_line = k end
  end
  win:playerMenu(my_line)
  local items = {}
  for k, panel in ipairs(win.player_dropdown and win.player_dropdown.item_panels or {}) do
    items[k] = plain_text(panel.label or "")
  end
  log("UI: menu on my line: " .. table.concat(items, " | "))
  if win.player_dropdown then win.player_dropdown:close() end
  if not line then error("no \"+ Add assistant\" beside my line") end
  win:clickSide(line)
  wait_for("my assistant", function()
    local a = lobby:assistantOf(me)
    return a ~= nil and a.ready == "1"
  end, 60)
  win = lobby_window()
  win:_updateRoom()
  local lines = {}
  for k = 1, #win.player_panels do
    local p = win:rowPlayer(k)
    lines[k] = plain_text(win.player_panels[k].label or "") ..
        (p and p.colour and string.format(" [colour %s, team %s]", p.colour, p.team or "?") or "")
  end
  log(string.format("UI: room lines with my assistant (%d lines, open %s): %s", #win.player_panels,
      tostring(lobby.summary.open), table.concat(lines, " | ")))
  log("UI: assistants column: " .. column())
  shot("room-assistant")
end

--! MP_ROOM_CHAT=<text>: say it in the room's chat before the game (typed
--! into the room window's box, Enter), wait until MP_ROOM_CHAT_WAIT (another
--! player's name) has said something too, and log the lines the window shows.
local function room_chat(lobby)
  local text = os.getenv("MP_ROOM_CHAT")
  if not text then return end
  local win = lobby_window()
  win.chat_box:setText(text)
  win.chat_box:confirm()
  local other = os.getenv("MP_ROOM_CHAT_WAIT")
  wait_for("the room's chat", function()
    local own, theirs = false, other == nil
    for _, f in ipairs(lobby.room_chat or {}) do
      if f.text == text then own = true end
      if other and f.name == other then theirs = true end
    end
    return own and theirs
  end, 20)
  win = lobby_window()
  win:_updateRoom()
  local shown = {}
  for i, panel in ipairs(win.chat_panels) do shown[i] = tostring(panel.label or "") end
  local bar = win.chat_scrollbar
  log("UI: room chat: " .. table.concat(shown, " | ") .. "; box now \"" .. tostring(win.chat_box.text) .. "\"" ..
      string.format("; %d rows, scrollbar %d of %d, handle at the bottom: %s", #win.chat_panels, bar.value,
          bar.max_value - bar.page_size + 1, tostring(bar.slider.y == bar.slider.max_y)))
  shot("room-chat")
  -- The room's map (the Map button): who plays where, then back.
  win:buttonRoomMap()
  local map_win = TheApp.ui:getWindow(UIMultiplayerLevels)
  tick()
  local m = map_win and map_win.room
  local where = {}
  for i = 1, m and m.count or 0 do where[i] = i .. "=" .. tostring(m.colours[i]) .. ":" .. tostring(m.names[i]) end
  log(string.format("UI: room map: level %s, %s hospital(s), file %s; %s", tostring(m and m.level),
      tostring(m and m.count), tostring(map_win and map_win:mapFile()), table.concat(where, " ")))
  shot("room-map")
  map_win:close()
  tick()
  log("UI: back in the room: " .. tostring(lobby_window() and lobby_window().view))
end

local function run_lobby()
  -- (With movies on: the professor walks to his chart first, skipped here.)
  if TheApp.moviePlayer.playing then
    TheApp.moviePlayer:stop()
    TheApp:onMovieOver()
  end
  local menu = assert(TheApp.ui:getWindow(UIMainMenu), "no main menu")
  shot("main-menu")
  if shot_dir then
    -- The Settings window (its Back button must fit inside it).
    menu:buttonOptions()
    shot("options")
    assert(TheApp.ui:getWindow(UIOptions), "no options window"):buttonBack()
    menu = assert(TheApp.ui:getWindow(UIMainMenu), "no main menu after the options window")
  end
  menu:buttonMultiplayer()
  -- Closing the lobby window brings the main menu back.
  assert(lobby_window(), "no multiplayer window"):close()
  menu = assert(TheApp.ui:getWindow(UIMainMenu), "no main menu after closing the lobby window")
  menu:buttonMultiplayer()
  local w = assert(lobby_window(), "no multiplayer window")
  w.address_box:setText(server)
  w.name_box:setText(name)
  shot("lobby-connect")
  local clicked = socket.gettime()
  w:buttonConnect()
  log(string.format("UI: the connect click took %d ms", math.floor((socket.gettime() - clicked) * 1000)))
  wait_for("the connection", function() return TheApp.mp_lobby or not w.connecting end)
  local lobby = assert(TheApp.mp_lobby, "not connected: " .. tostring(w.status_text))
  log("connected as " .. lobby.build)
  wait_for("room list", function() return lobby.state == "connected" and lobby_window() and lobby_window().view == "rooms" end)

  if role == "host" then
    w = lobby_window()
    w.room_name = room -- (a person's room is named after them)
    if os.getenv("MP_SHOW_LOAD") then
      -- Load MP game: two saved games (made up: only listed), the file list,
      -- one picked, the lobby again with it; then "x", a new game.
      local dir = MultiplayerLobby.savesDir()
      require("lfs").mkdir(dir)
      for i, label in ipairs({"Jan's room y1-03-01", "Jan's room autosave"}) do
        local f = assert(io.open(dir .. label .. ".sav", "wb")) f:write("x") f:close()
        f = assert(io.open(dir .. label .. ".mpinfo", "w"))
        f:write("room=Jan's room\nmode=teamshared\nlevel=" .. (i + 2) .. "\ndifficulty=full\nstep=300\n",
            "date=1-03-01T00\nhospitals=JAN + BOT CLIVE,ANNA\ncolours=1,3\nteams=1,2\nplayers=3\n")
        f:close()
      end
      w:buttonContinue()
      local list = TheApp.ui:getWindow(UILoadMultiplayerGame)
      tick()
      shot("lobby-load")
      local root = list.control.tree_root
      local shown = {}
      for i = 1, root:getChildCount() do shown[i] = root:getChildByIndex(i):getLabel() end
      local first = root:getChildByIndex(1)
      list:choiceMade(first.path)
      w = lobby_window()
      local picked = tostring(w.continue_button.panel_for_sprite.label or ""):gsub("^<LocalisedString> Current value:%s*", "")
      log(string.format("UI: load window listed [%s]; picked: %s; level %d, %d players; room name kept: %s",
          table.concat(shown, " | "), picked, w.new_level, w.new_max, tostring(w.room_name == room)))
      shot("lobby-load-picked")
      w:buttonNewGame()
      log("UI: x: " .. tostring(w.continue_button.panel_for_sprite.label or ""):gsub("^<LocalisedString> Current value:%s*", "")
          .. ", continue index " .. w.continue_index)
    end
    if os.getenv("MP_SHOW_LEVELS") then
      w.new_max = 4
      w:buttonLevel()
      local lv = TheApp.ui:getWindow(UIMultiplayerLevels)
      lv:setShared(false)
      lv:select(7)
      lv:scroll(3)
      tick()
      shot("levels-mp")
      -- (MP_SHOT_LEVEL=n: also level n's page, "levels-<n>".)
      local extra = tonumber(os.getenv("MP_SHOT_LEVEL") or "")
      if extra then
        lv:select(extra)
        -- (MP_SHOT_PLAYERS=n: its map for n players.)
        local want = tonumber(os.getenv("MP_SHOT_PLAYERS") or "")
        for _ = 1, 8 do
          if not want or lv.players == want then break end
          lv:buttonPlayers(1)
        end
        tick()
        shot("levels-" .. extra)
        lv:scroll(4)
        tick()
        shot("levels-" .. extra .. "-more")
        lv:select(7)
        lv:scroll(3)
      end
      -- (MP_SHOT_MAPS="3:1,2,3": the map of each of those levels for that
      -- many players, "map-<players>-<level>": to compare maps.)
      local maps_players, maps_levels = (os.getenv("MP_SHOT_MAPS") or ""):match("^(%d+):([%d,]+)$")
      if maps_players then
        lv.wanted_players = tonumber(maps_players)
        for level in maps_levels:gmatch("%d+") do
          lv:select(tonumber(level))
          tick()
          shot("map-" .. maps_players .. "-" .. level)
        end
        lv.wanted_players = 4
        lv:select(7)
      end
      if os.getenv("MP_SHOT_MORE_LEVELS") then
        lv.wanted_players = 8
        lv:select(10)
        tick()
        shot("levels-crossroads-8")
        lv.wanted_players = 4
        lv:select(4)
        tick()
        shot("levels-rumbletown-4")
        lv:select(7)
        lv:scroll(3)
      end
      log(string.format("UI: levels briefing rows %d, showing from row %d", lv.scrollbar.max_value, lv.skip + 1))
      local names = {}
      for i = 1, lv:count() do names[i] = lv:levelName(i) end
      local mp_map = lv:preview() and true or false
      lv:setShared(true)
      lv:select(6)
      tick()
      shot("levels-shared")
      lv:select(3)
      local shared_name = lv:levelName(3)
      lv:setShared(false)
      lv:select(6)
      lv:buttonChoose()
      w = lobby_window()
      log(string.format("UI: levels listed [%s]; map drawn: %s; shared level 3: %s; chosen: level %d, room name kept: %s",
          table.concat(names, " | "), tostring(mp_map), shared_name, w.new_level, tostring(w.room_name == room)))
      w:setLevel(tonumber(os.getenv("MP_LEVEL") or 1))
    end
    w.password_box:setText(password)
    w.new_mode = room_mode -- (the newcomers' first colours and teams)
    w:setLevel(tonumber(os.getenv("MP_LEVEL") or 1))
    -- Room size: MP_PLAYERS (2 to 8; a person's room has as many places as
    -- its map).
    w.new_max = math.max(2, math.min(8, want_players))
    -- (More players than the level has hospitals: only a test server lets
    -- them in, CORSIXTH_MP_TEST_EXTRA_PLACES; the window stops at the level's.)
    if want_players > (w.new_max or 2) then w.new_max = math.min(8, want_players) end
    if os.getenv("MP_CONTINUE") then
      local save = w:selectContinue(os.getenv("MP_CONTINUE"))
      log("continuing saved game " .. tostring(save and save.label))
    end
    if os.getenv("MP_SHOT_PASSWORD") then
      w.password_box:setText("secret42")
      w:showPassword(false)
      shot("password-hidden")
      w.show_password_button:setToggleState(true)
      w:showPassword(true)
      shot("password-shown")
      w.show_password_button:setToggleState(false)
      w:showPassword(false)
      w.password_box:setText(password)
    end
    shot("lobby-create")
    w:buttonCreate()
    wait_for("own room", function() return lobby.state == "in_room" end)
    log("created room " .. room)
    -- MP_OPTIONS="helpers=0;tricks=0": the room's game options. (Unset:
    -- tricks=2, every dirty trick from the start, so that the tests need not
    -- wait for sabotage.SCHEDULE, and rats=1, the rat attack allowed;
    -- MP_OPTIONS="tricks=1" tests the schedule.)
    for option, value in (os.getenv("MP_OPTIONS") or "tricks=2 rats=1"):gmatch("(%w+)=(%w+)") do
      lobby:setOption(option, value)
      log(string.format("UI: game option %s=%s", option, value))
    end
    pick_team(lobby)
    -- (MP_ASSISTANT_LAST=1: the assistant after the other bots, so that it
    -- does not run the room's one game for its bots.)
    if os.getenv("MP_ASSISTANT_LAST") ~= "1" then add_assistant(lobby) end
    -- Bots: click the first empty place, once per bot, as a person would.
    local add_bots = tonumber(os.getenv("MP_ADD_BOTS") or "0")
    for k = 1, add_bots do
      local win = lobby_window()
      local labels = {}
      for i = 1, #win.player_panels do
        labels[i] = (tostring(win.player_panels[i].label or ""):gsub("^<LocalisedString> Current value:%s*", ""))
      end
      -- (The line that offers a bot, in the game's language.)
      local add_text = (tostring(_S.multiplayer_window.add_bot):gsub("^<LocalisedString> Current value:%s*", ""))
      local empty
      for i = 1, tonumber(lobby.room.max) or 2 do
        if not empty and not win:rowPlayer(i) and labels[i] == add_text then empty = i end
      end
      log(string.format("UI: room places before bot %d: %s", k, table.concat(labels, " | ")))
      if not empty then error("no empty place to click for a bot") end
      win:clickPlace(empty)
      wait_for("bot " .. k .. " starting", function()
        local n = 0
        for _ in pairs(lobby.players) do n = n + 1 end
        return n + (tonumber(lobby.summary and lobby.summary.starting) or 0) >= 1 + k
      end, 10)
    end
    if add_bots > 0 then
      wait_for("bots joined", function()
        local bots = 0
        for _, p in pairs(lobby.players) do if p.bot == "1" and p.ready == "1" then bots = bots + 1 end end
        return bots >= add_bots
      end, 60)
      if os.getenv("MP_ASSISTANT_LAST") == "1" then add_assistant(lobby) end
      -- MP_BOT_LEVELS: "peer:level,...": the host gives those bots that level
      -- (easy, normal, hard; a new bot is a hard one), "all:level" every bot
      -- (the menu on a bot's line, UIMultiplayer:playerMenu).
      -- (Lua 5.5: a loop's own variables cannot be assigned.)
      local wanted = {}
      for peer_text, level in (os.getenv("MP_BOT_LEVELS") or ""):gmatch("(%w+):(%a+)") do
        if peer_text == "all" then
          for peer, p in pairs(lobby.players) do
            if p.bot == "1" then wanted[#wanted + 1] = {peer, level} end
          end
        else
          wanted[#wanted + 1] = {tonumber(peer_text), level}
        end
      end
      for _, want in ipairs(wanted) do
        local peer, level = want[1], want[2]
        lobby:setBotLevel(peer, level)
        wait_for("bot " .. peer .. " " .. level, function()
          local p = lobby.players[peer]
          return p and (p.level or "normal") == level
        end, 15)
      end
      local win, labels = lobby_window(), {}
      win:_updateRoom()
      for i = 1, #win.player_panels do
        labels[i] = (tostring(win.player_panels[i].label or ""):gsub("^<LocalisedString> Current value:%s*", ""))
      end
      log("UI: room places with the bots: " .. table.concat(labels, " | "))
      -- (With MP_SHOT_DIR: the level menu on the first bot's line, as a
      -- right click opens it.)
      for i = 1, #win.player_panels do
        local p = win:rowPlayer(i)
        if shot_dir and p and p.bot == "1" then
          win:playerMenu(i)
          local level_menu, items = win.player_dropdown, {}
          for k, panel in ipairs(level_menu.item_panels) do
            items[k] = (tostring(panel.label or ""):gsub("^<LocalisedString> Current value:%s*", "")) ..
                (level_menu.item_buttons[k].toggled and " (now)" or "")
          end
          log(string.format("UI: bot menu on place %d at %d,%d, %dx%d: %s", i, level_menu.x, level_menu.y,
              level_menu.width, level_menu.height, table.concat(items, " | ")))
          shot("bot-menu")
          level_menu:close()
          break
        end
      end
    end
    wait_for("players", function()
      local n, ready = 0, true
      for peer, p in pairs(lobby.players) do
        n = n + 1
        if peer ~= 1 and p.ready ~= "1" then ready = false end
      end
      -- (MP_WAIT_PLAYERS: fewer than the room's places, for a look at a
      -- big room's window.)
      return n >= (tonumber(os.getenv("MP_WAIT_PLAYERS") or "") or want_players) and ready and lobby.summary ~= nil
    end, 60)
    -- MP_COLOURS: "peer:colour,..." the host gives those places these
    -- hospital colours (1-8; the shirts of 5 to 8 are recoloured ones).
    for peer_text, colour_text in (os.getenv("MP_COLOURS") or ""):gmatch("(%d+):(%d+)") do
      local peer, colour = tonumber(peer_text), tonumber(colour_text)
      lobby:setSeat(colour, nil, peer ~= 1 and peer or nil)
      wait_for("colour " .. colour .. " for place " .. peer, function()
        return lobby.players[peer] and tonumber(lobby.players[peer].colour) == colour
      end, 15)
    end
    if room_mode == "teamshared" and not os.getenv("MP_CONTINUE") then
      -- A hospital per team: everybody takes their team's colour (the
      -- teams as they are now; the host may change anybody's).
      local team_of = {}
      for peer, p in pairs(lobby.players) do team_of[peer] = tonumber(p.team) end
      for peer = 1, MultiplayerLobby.PLACES do
        if team_of[peer] then lobby:setSeat(team_of[peer], team_of[peer], peer) end
      end
      wait_for("a colour per team", function()
        for peer, team in pairs(team_of) do
          local p = lobby.players[peer]
          if not p or tonumber(p.colour) ~= team or tonumber(p.team) ~= team then return false end
        end
        return true
      end, 15)
    end
    -- MP_TEAM_CLICKS=<n>: the host clicks every line's team button n times,
    -- 2.5 s apart, and watches the lines: nobody may move to another line
    -- (Jan, 2026-12-23: they did, two seconds after a click).
    local team_clicks = tonumber(os.getenv("MP_TEAM_CLICKS") or "")
    if team_clicks then
      local win = lobby_window()
      win:_updateRoom()
      local function names()
        local out = {}
        for k = 1, #win.player_panels do
          local p = win:rowPlayer(k)
          if p then out[#out + 1] = p.name end
        end
        return table.concat(out, ", ")
      end
      local before, moved = names(), nil
      local function watch(ms)
        local clock = MultiplayerSession.defaultClock()
        local till = clock() + ms
        wait_for("the lines to stay", function()
          if names() ~= before then moved = moved or names() end
          return clock() >= till
        end, 15)
      end
      for k = 1, #win.player_panels do
        local p = win:rowPlayer(k)
        for _ = 1, p and team_clicks or 0 do
          local peer = tonumber(p.peer)
          local want = tonumber(lobby.players[peer].team) % MultiplayerLobby.TEAMS + 1
          win:clickTeam(k)
          wait_for("a new team on line " .. k, function()
            return tonumber(lobby.players[peer].team) == want
          end, 15)
          watch(2500)
        end
      end
      log("UI: lines after " .. team_clicks .. " team clicks each: " .. names())
      log("UI: LINES " .. (moved and ("MOVED: " .. before .. " -> " .. moved) or "STAYED"))
      -- (One side again, as TRIAGE and other co-op levels need.)
      for peer in pairs(lobby.players) do
        lobby:setSeat(nil, 1, peer ~= tonumber(lobby.room.peer) and peer or nil)
      end
      watch(1000)
    end
    -- MP_SWAP_TO=<n>: this player moves to hospital n from the menu on their
    -- own line (UIMultiplayer:swapPlaces; Jan, 2026-12-19: alone with bots
    -- he was always hospital 1), with pictures of the menu and the room.
    local swap_to = tonumber(os.getenv("MP_SWAP_TO") or "")
    if swap_to then
      local win, me = lobby_window(), tonumber(lobby.room.peer)
      win:_updateRoom()
      local function lines()
        local out = {}
        for k = 1, #win.player_panels do
          local p = win:rowPlayer(k)
          out[k] = plain_text(win.player_panels[k].label or "") ..
              (p and p.colour and string.format(" [colour %s]", p.colour) or "")
        end
        return table.concat(out, " | ")
      end
      log("UI: room lines before the move: " .. lines())
      local my_line
      for k = 1, #win.player_panels do
        local p = win:rowPlayer(k)
        if p and tonumber(p.peer) == me then my_line = k end
      end
      win:playerMenu(my_line)
      local items, pick = {}, nil
      for k, panel in ipairs(win.player_dropdown and win.player_dropdown.item_panels or {}) do
        items[k] = plain_text(panel.label or "")
      end
      for k, place in ipairs(win:swapPlaces()) do
        if place.text:find("%f[%d]" .. swap_to .. "%f[%D]") and not pick then pick = k end
      end
      log("UI: menu on my line: " .. table.concat(items, " | "))
      shot("swap-menu")
      if not pick then error("no hospital " .. swap_to .. " in the menu on my line") end
      local before = lobby.players[me].colour
      -- (The places come first in the menu on one's own line.)
      win.player_dropdown:selectItem(pick)
      wait_for("my new place", function()
        return lobby.players[me] and lobby.players[me].colour ~= before
      end, 15)
      win = lobby_window()
      win:_updateRoom()
      log("UI: room lines after the move: " .. lines())
      shot("lobby-swapped")
    end
    log("UI: room seats " .. seats_text(lobby) .. " (" .. tostring(lobby.summary.mode) .. ")")
    shot("lobby-room-host")
    -- (MP_SHOT_STATUS=1: the room's message line with an error on it, as
    -- after Start game when the places do not fit the level: "room-status".)
    if os.getenv("MP_SHOT_STATUS") then
      local win = lobby_window()
      win:setStatus(_S.multiplayer_window.specialists_need_teams)
      shot("room-status")
      win:setStatus(nil)
    end
    if os.getenv("MP_SHOT_COLOUR_MENU") then
      local win = lobby_window()
      win:clickColour(1)
      shot("colour-menu")
      if win.player_dropdown then win.player_dropdown:close() end
    end
    -- MP_SHOT_OPTIONS=1: the game options window, as by default, then every
    -- plot auctioned and dirty tricks and research sharing off.
    if os.getenv("MP_SHOT_OPTIONS") then
      local win = lobby_window()
      win:buttonOptions()
      shot("room-options")
      -- Where the tooltip of the "Every plot" button goes (a window in a
      -- window placed it from the wrong corner once).
      local ow = win.options_window
      local btn = ow.option_buttons[1][2]
      local bx, by = win.x + ow.x + btn.x, win.y + ow.y + btn.y
      local tip = TheApp.ui:getTooltipAt(bx + 5, by + 5)
      log(string.format("UI: options button at %d,%d; tooltip at %s,%s", bx, by,
          tostring(tip and tip.x), tostring(tip and tip.y)))
      win.options_window:choose(1, 2)
      win.options_window:toggle(2)
      win.options_window:toggle(3)
      wait_for("every plot auctioned, tricks and sharing off", function()
        return lobby:optionValue("auctions") == "2" and not lobby:optionOn("tricks") and not lobby:optionOn("sharing")
      end, 10)
      tick()
      shot("room-options-off")
      win.options_window:close()
      tick()
      shot("room-auctions-off")
    end
    room_chat(lobby)
    -- MP_KICK=<place>: the host double-clicks that player's line and picks
    -- the menu's "remove" (UIMultiplayer:playerMenu), then stops.
    local kick = tonumber(os.getenv("MP_KICK") or "")
    if kick then
      -- (Give the other player time to draw the room's chat and map first:
      -- kicked while doing so, lev's probe hit a room that was gone, 19 Dec
      -- 2026. Only the probe draws the room by hand like that.)
      local chat_t = socket.gettime() + 5
      wait_for("the other player's room chat", function() return socket.gettime() > chat_t end, 10)
      local win = lobby_window()
      win:clickPlace(kick)
      win:clickPlace(kick)
      log("UI: kick menu open: " .. tostring(win.player_dropdown ~= nil))
      shot("kick-menu")
      -- (The "remove" item: the menu also offers an assistant for them.)
      local remove_text, pick = plain_text(_S.multiplayer_window.kick_player:format(lobby.players[kick].name)), 1
      for k, panel in ipairs(win.player_dropdown.item_panels) do
        if plain_text(panel.label or "") == remove_text then pick = k end
      end
      win.player_dropdown:selectItem(pick)
      wait_for("the player removed", function() return lobby.players[kick] == nil end, 10)
      log("UI: after the kick: " .. seats_text(lobby))
      local until_t = socket.gettime() + 4
      wait_for("the kicked player's try", function() return socket.gettime() > until_t end, 10)
      log("RESULT: KICK DONE")
      log("PROBE: DONE")
      os.exit(0)
    end
    log(string.format("lobby: %d players, recommended speed %s, delay %s, one way %s ms",
        want_players, lobby.summary.speed, lobby.summary.delay, lobby.summary.one_way))
    for peer, p in pairs(lobby.players) do log(string.format("  player %d %s rtt %s ms", peer, p.name, p.rtt)) end
    wait_for("game start", function()
      local win = lobby_window()
      if win and win.view == "room" and lobby.state == "in_room" then win:buttonStart() end
      return lobby.state == "in_game"
    end)
  else
    local index
    if auto_rooms then
      lobby_window().password_box:setText(join_password)
      local since = socket.gettime()
      wait_for("room " .. room .. " in the list", function()
        local win = lobby_window()
        for i, r in ipairs(lobby.rooms) do
          -- (Scrolled to it, as a person would among more rooms than rows.)
          if r.room == room and win then
            win.rooms_first = i
            win:_updateRooms()
            if (win.rooms_shown or ""):find(room, 1, true) then index = i return true end
          end
        end
        return false
      end, 30)
      log(string.format("UI: the room list showed '%s' without Refresh after %.1f s; password kept: %s", room,
          socket.gettime() - since, tostring(lobby_window().password_box.text == join_password)))
    else
      wait_for("room " .. room, function()
        for i, r in ipairs(lobby.rooms) do
          if r.room == room then index = i return true end
        end
        lobby:refreshRooms()
        socket.sleep(0.2)
        return false
      end, 30)
    end
    w = lobby_window()
    shot("lobby-rooms")
    w:selectRoom(index, true)
    if not auto_rooms then w.password_box:setText(join_password) end
    w:buttonJoin()
    wait_for("joining", function()
      return lobby.state == "in_room" or lobby.state == "in_game" or lobby.error ~= nil or
          lobby.seat_choice ~= nil
    end)
    if lobby.seat_choice and lobby.state ~= "in_room" and lobby.state ~= "in_game" then
      -- A running game: its places; this player takes MP_TAKE_SEAT's.
      wait_for("the places", function() return lobby_window() and lobby_window().view == "seats" end, 10)
      local parts, seat_index = {}, nil
      for i, s in ipairs(lobby.seat_choice.seats) do
        parts[#parts + 1] = string.format("%d:%s:%s:%s:%s", s.peer, s.name, s.state, tostring(s.colour),
            tostring(s.team))
        if s.peer == take_seat then seat_index = i end
      end
      log("UI: places " .. table.concat(parts, ", "))
      shot("lobby-places")
      lobby_window():clickSeat(assert(seat_index, "no place " .. tostring(take_seat)))
      wait_for("taking the place", function()
        return lobby.state == "in_room" or lobby.state == "in_game" or lobby.error ~= nil
      end)
    end
    if lobby.state ~= "in_room" and lobby.state ~= "in_game" then
      log("JOIN REFUSED: " .. tostring(lobby.error.code))
      return nil
    end
    log("joined room " .. room .. " as player " .. lobby.room.peer)
    if rejoin then
      wait_for("game start", function() return lobby.state == "in_game" end, 30)
      return lobby
    end
    wait_for("ready button", function() return lobby_window() and lobby_window().view == "room" end)
    pick_team(lobby)
    lobby_window():buttonReady(true)
    wait_for("lobby update", function() return lobby.summary ~= nil end, 10)
    shot("lobby-room-joined")
    room_chat(lobby)
    add_assistant(lobby)
    if os.getenv("MP_EXPECT_KICK") then
      -- Removed by the host: back in the room list, told why; joining that
      -- room again is refused for a while.
      wait_for("the kick", function() return lobby.error and lobby.error.code == "kicked" end, 30)
      wait_for("the room list", function() return lobby_window() and lobby_window().view == "rooms" end, 10)
      log("UI: kicked: " .. tostring(lobby.error.text) .. "; view " .. lobby_window().view)
      shot("kicked")
      lobby.error = nil
      lobby:joinRoom(room, join_password)
      wait_for("the answer", function() return lobby.error ~= nil end, 10)
      log("UI: joining again: " .. tostring(lobby.error.code) .. ": " .. tostring(lobby.error.text))
      log("RESULT: KICK DONE")
      log("PROBE: DONE")
      os.exit(0)
    end
    wait_for("game start", function() return lobby.state == "in_game" end, 60)
  end
  return lobby
end

local probe_started, game_started
local function run()
  assert(loadfile(source_dir .. "/CorsixTH/CorsixTH.lua"))(unpack_args(args))
  assert(TheApp.good_install_folder, "Game data was not accepted")
  socket = require("socket")
  probe_started = socket.gettime()
  corsixth.require("mp_session")
  MultiplayerSession.START_PAUSE_MS = start_pause

  local lobby = run_lobby()
  if not lobby then log("PROBE: DONE") return end
  local session = assert(TheApp.mp_session, "no session after start")
  game_started = socket.gettime() - probe_started
  -- Chat lines that reach this player go into the log.
  lobby:addListener(function(_, event, f)
    if event == "chat" then
      log(string.format("CHAT IN at step %d: %s%s: %s", TheApp.mp_session and TheApp.mp_session.step or -1,
          tostring(f.name), f.team == "1" and " (team)" or f.to and " (private)" or "", tostring(f.text)))
      -- The colour of its bar in the chat lines (the sender's).
      local window = TheApp.ui and TheApp.ui:getWindow(UIMultiplayerChat)
      local line = window and window.lines[#window.lines]
      if line and line.colour then
        log(string.format("CHAT COLOUR: %s %s", tostring(f.name), table.concat(line.colour, ",")))
      end
    end
  end)
  -- MP_TRACE_HIT=1: log who turns clicks on the map on or off.
  if os.getenv("MP_TRACE_HIT") == "1" and not GameUI.mp_probe_set_hit then
    GameUI.mp_probe_set_hit = GameUI.setWorldHitTest
    GameUI.setWorldHitTest = function(ui, mode)
      log("HITTEST " .. tostring(mode) .. " at step " .. tostring(TheApp.mp_session and TheApp.mp_session.step)
          .. " " .. debug.traceback("", 2))
      return GameUI.mp_probe_set_hit(ui, mode)
    end
  end
  -- What the adviser tells this player goes into the log too.
  if Audio.playOwnAnnouncement and not Audio.mp_probe_announce then
    Audio.mp_probe_announce = Audio.playOwnAnnouncement
    Audio.playOwnAnnouncement = function(audio, path, ...)
      local handle = Audio.mp_probe_announce(audio, path, ...)
      log(string.format("ANNOUNCED: %s (sound %s, handle %s)", path:match("[^/\\]+$"),
          tostring(audio.own_sounds and audio.own_sounds[path]), tostring(handle)))
      return handle
    end
  end
  if not UIAdviser.mp_probe_say then
    UIAdviser.mp_probe_say = UIAdviser.say
    UIAdviser.say = function(adviser, speech, ...)
      local text = type(speech) == "table" and speech.text or speech
      log("ADVISER: " .. (tostring(text):gsub("^<LocalisedString> Current value:", "")))
      return UIAdviser.mp_probe_say(adviser, speech, ...)
    end
  end
  -- How long patients wait at rooms' doors, per hospital in game days (the
  -- "hospitals" action reports it): when a patient joins a queue and when it
  -- leaves it, into the room (pop) or not (remove: sent home, another room,
  -- gave up). Kept in a weak table of this player's; the game is not touched.
  if not Queue.mp_probe_push then
    local joined = setmetatable({}, {__mode = "k"})
    local function gameDay()
      local d = TheApp.world:date()
      local n = (d:year() - 1) * 365 + d:dayOfMonth() - 1 + d:hourOfDay() / Date.hoursPerDay()
      for m = 1, d:monthOfYear() - 1 do n = n + Date.daysPerMonth(m) end
      return n
    end
    local function done(h, how)
      local since = h and joined[h]
      if not since then return end
      joined[h] = nil
      local w = TheApp.world
      local idx = h.hospital and w and w:getHospitalIndex(h.hospital)
      if not idx then return end
      local t = probe_queue_times[idx] or {served = 0, served_days = 0, max = 0, left = 0, left_days = 0}
      probe_queue_times[idx] = t
      local days = gameDay() - since
      t[how], t[how .. "_days"] = t[how] + 1, t[how .. "_days"] + days
      if how == "served" then t.max = math.max(t.max, days) end
    end
    Queue.mp_probe_push, Queue.mp_probe_pop, Queue.mp_probe_remove = Queue.push, Queue.pop, Queue.remove
    Queue.push = function(q, h, ...)
      if class.is(h, Patient) and not joined[h] then joined[h] = gameDay() end
      return Queue.mp_probe_push(q, h, ...)
    end
    Queue.pop = function(q, ...)
      local h = Queue.mp_probe_pop(q, ...)
      done(h, "served")
      return h
    end
    Queue.remove = function(q, ...)
      local h = Queue.mp_probe_remove(q, ...)
      done(h, "left")
      return h
    end
  end
  local world = TheApp.world
  local p = lobby.start_params
  log(string.format("START: peer %s of %s, seed %s, delay %s, max speed %s, speed %s",
      p.peer, p.peers, p.seed, p.delay, p.max_speed, p.speed))

  local desk_x, desk_y
  if rejoin or p.resume == "1" then
    -- The game comes with the shared save everybody loads (rejoining, or a
    -- saved game continued).
    builder.register_handlers()
    wait_for("the shared save", function() return (session.restarts or 0) > 0 end, 60)
    world = TheApp.world
    if world.mp_coop then builder.hospital = world.ui.hospital end
    log(string.format("%s: loaded the shared save at step %d; playing %s (hospital %d): %s",
        rejoin and "REJOINED" or "LOADED", session.step, tostring(world.ui.hospital.name),
        world:getHospitalIndex(world.ui.hospital), MultiplayerSession.defaultFingerprint(world)))
    -- Rejoining: MP_STEPS steps from here (the others' steps went on while
    -- this player was away, also while their game was paused).
    if rejoin then target = session.step + target end
  elseif scenario == "none" then
    -- Playing with a person: their game has no test setup, so neither has this.
    builder.register_handlers()
    if world.mp_coop then builder.hospital = world.ui.hospital end -- this player's own
    if world.mp_coop then
      log(string.format("START: playing hospital %d of %d (%s)", world:getHospitalIndex(world.ui.hospital),
          #world.hospitals, tostring(world.ui.hospital.name)))
    end
  else
    -- The same test setup runs on every peer (and on the server's referee).
    desk_x, desk_y = builder.start_game(world, session, scenario, log)
  end
  -- MP_LOG_EVENTS=1: log the level's events as they happen (emergencies,
  -- epidemic patients) and each month's state of every hospital. Logging
  -- only, on this peer: nothing in the game changes.
  if os.getenv("MP_LOG_EVENTS") == "1" then
    local function where(hosp)
      return string.format("%s hospital %d", world.game_date:tostring(), world:getHospitalIndex(hosp))
    end
    local create, add = Hospital.createEmergency, Hospital.addToEpidemic
    Hospital.createEmergency = function(hosp, e, ...)
      local failed = create(hosp, e, ...)
      log(string.format("EVENT: emergency %s: %s x%s %s", where(hosp), e and e.disease.id or "random",
          tostring(e and e.victims), failed or "started"))
      return failed
    end
    Hospital.addToEpidemic = function(hosp, patient, ...)
      log(string.format("EVENT: epidemic patient %s: %s", where(hosp), patient.disease.id))
      return add(hosp, patient, ...)
    end
    local end_month = World.onEndMonth
    World.onEndMonth = function(w, ...)
      local parts = {}
      for h = 1, w.mp_coop.players do
        local hosp = w.hospitals[h]
        local rats = 0
        for _, e in ipairs(w.entities) do
          if class.is(e, Rat) and e.hospital == hosp then rats = rats + 1 end
        end
        parts[#parts + 1] = string.format("%d: rep %d rats %d epidemic %s cured %d died %d", h, hosp.reputation,
            rats, hosp.epidemic and hosp.epidemic.disease.id or "-", hosp.num_cured, hosp.num_deaths)
      end
      log("EVENT: month end " .. w.game_date:tostring() .. "; " .. table.concat(parts, "; "))
      return end_month(w, ...)
    end
  end
  -- Test runs: one lockstep step per tick, whatever the shared speed (a
  -- player's own speed setting does not change a multiplayer game).
  if fast then session.unpaced, session.steps_per_tick = true, 1 end
  -- A scripted player agrees to every speed vote (MP_VOTE=no declines,
  -- MP_VOTE=ask shows the fax, answered by the votefax action).
  local vote_mode = os.getenv("MP_VOTE") or "yes"
  -- A new speed asks the player first (MultiplayerSession:_confirmVote): a
  -- scripted player says yes in the box, as a person would.
  local function choose_speed(speed)
    world:setUserSpeed(speed)
    local box = TheApp.ui and TheApp.ui:getWindow(UIConfirmDialog)
    if box and box.mp_speed_vote then
      log("UI: confirmed the speed vote for " .. tostring(speed) .. " at step " .. session.step)
      box:ok()
    end
  end
  session.auto_agree = vote_mode ~= "ask" and vote_mode or nil
  if desk_x then look_at(desk_x, desk_y) end
  shot("game-start")

  local done = {}
  local ticks = 0
  local last_progress = socket.gettime()
  local quit = false
  local speed_seen = {}
  local seen_blueprints = {}
  local editor_seen = "none"
  local presses = {} -- {wait = ticks, paused = only count while paused}
  local last_speed = world:getCurrentSpeed()
  local repairs = session.restarts or 0
  local waiting_rejoin -- restarts seen when the "waitrejoin" pause began
  local furnishing -- state of a room being furnished by hand (furnishroom)
  local last_transfer_log
  local editing -- state of a room being edited (editroom)
  local holding -- a window that pauses this game, open for some seconds (holdpause)
  local monkey -- random clicks all over the screen, like a small child (monkey)
  while session.step < target and (expect_repair or not session.desync) and not quit do
    local before = session.step
    -- This player's view before the tick (a repair during it must keep it).
    local view_before = world.ui.getScreenOffset and {world.ui:getScreenOffset()} or {}
    tick()
    ticks = ticks + 1
    if waiting_rejoin and session.step > before then
      -- The game steps on while paused (so the unpause can arrive): while
      -- waiting for the rejoin, those steps count neither towards the end
      -- nor for the rest of the UI script.
      local made = session.step - before
      target = target + made
      for k, e in ipairs(ui_script) do
        if not done[k] then e.hour = e.hour + made end
      end
    end
    if (session.restarts or 0) > repairs then
      -- Desync repaired: everybody loaded the referee's game.
      repairs = session.restarts
      world = TheApp.world
      if world.mp_coop then builder.hospital = world.ui.hospital end
      if fast then world:setSpeed("And then some more") end
      -- The message icons on this player's bar (type@hospital).
      local shown = {}
      for _, icon in ipairs(world.ui.bottom_panel and world.ui.bottom_panel.message_windows or {}) do
        shown[#shown + 1] = string.format("%s@%s", tostring(icon.type),
            tostring(icon.hospital and world:getHospitalIndex(icon.hospital)))
      end
      -- And the countdowns (watches) on the screen (type@hospital).
      local watches = {}
      for _, win in ipairs(world.ui.windows or {}) do
        if class.is(win, UIWatch) then
          watches[#watches + 1] = string.format("%s@%s", tostring(win.count_type),
              tostring(win.hospital and world:getHospitalIndex(win.hospital)))
        end
      end
      -- Information popups left open (the referee's level introduction must
      -- not pop up again) and whether the view stayed where it was.
      local popups = 0
      for _, win in ipairs(world.ui.windows or {}) do
        if class.is(win, UIInformation) then popups = popups + 1 end
      end
      local vx, vy = world.ui:getScreenOffset()
      log(string.format("REPAIRED: loaded the shared save at step %d (repair %d); hospital %s; popups %d; view kept %s; walls %s, warmth %s; messages shown: %s; watches: %s",
          session.step, repairs, tostring(world.ui.hospital.name), popups, tostring(vx == view_before[1] and vy == view_before[2]),
          world.ui.transparent_walls and "transparent" or "solid", tostring(world.map.temperature_display_method),
          table.concat(shown, ","), table.concat(watches, ",")))
    end
    if TheApp.world ~= world then log("LEVEL ENDED at step " .. session.step) break end
    -- The room editor on this screen: each change of its phase, and whether
    -- its window is up.
    -- (A new room's editor is a window; a room's being furnished or edited
    -- is ui.edit_room too, also while hidden.)
    local ed_window = world.ui:getWindow(UIEditRoom)
    local ed = ed_window or (class.is(world.ui.edit_room, UIEditRoom) and world.ui.edit_room)
    local ed_now = "none"
    if ed then
      ed_now = tostring(ed.phase) .. (ed_window and " (window up)" or " (no window)")
    end
    if ed_now ~= editor_seen then
      editor_seen = ed_now
      log(string.format("UI: room editor %s at step %d", ed_now, session.step))
    end
    for peer, r in pairs(session.remote_blueprints) do
      local key = string.format("%d:%s:%d,%d", peer, tostring(r.room), r.x, r.y)
      if peer ~= session.peer_id and not seen_blueprints[key] then
        seen_blueprints[key] = true
        look_at(r.x + math.floor(r.w / 2), r.y + math.floor(r.h / 2))
        shot("reserved-outline")
        log(string.format("saw reserved area of player %d: %s at %d,%d size %dx%d (step %d)",
            peer, tostring(r.room), r.x, r.y, r.w, r.h, session.step))
      end
    end
    local now_speed = world:getCurrentSpeed()
    if now_speed ~= last_speed then
      speed_seen[#speed_seen + 1] = now_speed
      log("speed is now " .. tostring(now_speed) .. " at step " .. session.step)
      last_speed = now_speed
      -- Test runs go fast locally again after a shared unpause.
      if fast and now_speed ~= "Pause" and now_speed ~= "And then some more" then
        world:setSpeed("And then some more")
        last_speed = world:getCurrentSpeed()
      end
    end
    if waiting_rejoin and (session.restarts or 0) > waiting_rejoin and not session.held then
      waiting_rejoin = nil
      log("UI: a player rejoined; unpausing at step " .. session.step)
      choose_speed("Max speed")
    end
    if furnishing and builder.furnish_tick(world, furnishing, log) then furnishing = nil end
    local editor = hover and world.ui.edit_room
    if editor and class.is(editor, UIEditRoom) and editor.phase == "objects" and #editor.objects > 0 then
      local rect = editor.blueprint_rect
      local keep_index, keep_orientation = editor.active_index, editor.object_orientation
      local keep_x, keep_y = editor.object_cell_x, editor.object_cell_y
      for _ = 1, 6 do
        hover_n = hover_n + 1
        local index = hover_n % #editor.objects + 1
        editor:setActiveIndex(index)
        local object = editor.objects[index] and editor.objects[index].object
        local facings = {}
        for facing in pairs(object and object.orientations or {}) do facings[#facings + 1] = facing end
        table.sort(facings)
        if #facings > 0 then editor:setOrientation(facings[hover_n % #facings + 1]) end
        local tx = rect.x + (hover_n * 7) % math.max(1, rect.w)
        local ty = rect.y + (hover_n * 3) % math.max(1, rect.h)
        editor:setBlueprintCell(tx, ty)
      end
      if editor.objects[keep_index] then editor:setActiveIndex(keep_index) end
      if keep_orientation and editor.objects[editor.active_index] and
          editor.objects[editor.active_index].object.orientations[keep_orientation] then
        editor:setOrientation(keep_orientation)
      end
      editor:setBlueprintCell(keep_x, keep_y)
    end
    if os.getenv("MP_DEBUG_TRANSFERS") and session.step % 100 == 0 and session.step ~= last_transfer_log then
      last_transfer_log = session.step
      for _, e in ipairs(world.mp_transfers or {}) do
        local act = e:getCurrentAction()
        local t = e.mp_in_transit
        log(string.format("TRANSFER #%d %s at %s,%s action %s target %s,%s queue %d", e.mp_id, e.humanoid_class,
            tostring(e.tile_x), tostring(e.tile_y), act and act.name or "-", t and t.x or "-", t and t.y or "-",
            #e.action_queue))
      end
    end
    if editing and not furnishing and builder.edit_tick(world, editing, log) then editing = nil end
    if monkey and ticks % 3 == 0 then
      -- Its own random numbers (the game's must not change): a fixed seed.
      monkey.state = (monkey.state * 1103515245 + 12345) % 2147483648
      local r = monkey.state
      local sw, sh = TheApp.video:getRenderSize()
      local sx, sy = r % sw, math.floor(r / sw) % sh
      local button = (math.floor(r / 7) % 4 == 0) and 3 or 1
      local ok, err = pcall(function()
        world.ui:onMouseMove(sx, sy, 0, 0)
        world.ui:onMouseDown(button, sx, sy)
        world.ui:onMouseUp(button, sx, sy)
      end)
      monkey.n = monkey.n + 1
      if not ok then log("UI: monkey click error: " .. tostring(err)) end
      if monkey.n >= monkey.total then
        log(string.format("UI: monkey done after %d clicks at step %d; windows: %s", monkey.n, session.step,
            (function() local t = {} for _, w in ipairs(world.ui.windows) do t[#t + 1] = class.type(w) or "?" end return table.concat(t, ",") end)()))
        monkey = nil
      end
    end
    if holding and socket.gettime() >= holding.until_time then
      log(string.format("UI: closed the question at step %d", session.step))
      holding.win:close()
      holding = nil
    end
    -- In a person's game: once everybody else has left, leave too, so the
    -- room closes instead of running on with nobody watching.
    if scenario == "none" and not quit and #session.peers <= 1 then
      log("UI: the other players left; leaving too at step " .. session.step)
      quit = true
    end
    if draw_every > 0 and ticks % draw_every == 0 then TheApp:drawFrame() end
    -- The level's briefing of a new game (it stands still until everybody
    -- has closed it): closed at once (MP_KEEP_BRIEFING: after that many
    -- steps), as a person who knows the level would.
    for i = #TheApp.ui.windows, 1, -1 do
      local win = TheApp.ui.windows[i]
      if win.mp_briefing and session.hold_done_sent == nil then
        briefing_seen = briefing_seen or session.step
        local keep = tonumber(os.getenv("MP_KEEP_BRIEFING") or "") or 0
        if keep > 0 and session.step - briefing_seen >= 5 then shot("briefing", true) end
        if session.step - briefing_seen >= keep then
          log(string.format("UI: closed the briefing at step %d (game hours %d)", session.step,
              world.mp_hours or 0))
          win:close()
          -- (The first X only says "ready" while others read: read on for
          -- MP_READ_ON=1, else the second one closes it.)
          if TheApp.ui:getWindow(UIInformation) == win and not os.getenv("MP_READ_ON") then win:close() end
          briefing_seen = nil
          if os.getenv("MP_READ_ON") then
            TheApp.ui:onTick()
            shot("briefing-read-on", true)
          end
        end
      end
    end
    -- The annual report: closed at once (MP_KEEP_REPORT: after that many
    -- steps), and the box of a game that waits for the others, logged.
    local report = TheApp.ui:getWindow(UIAnnualReport)
    if report then
      report_seen = report_seen or session.step
      local keep = tonumber(os.getenv("MP_KEEP_REPORT") or "") or 0
      if session.step - report_seen >= keep then
        log(string.format("UI: closed the annual report at step %d (game hours %d)", session.step,
            world.mp_hours or 0))
        report:close()
        if TheApp.ui:getWindow(UIAnnualReport) == report and not os.getenv("MP_READ_ON") then report:close() end
        report_seen = nil
        if os.getenv("MP_READ_ON") then
          TheApp.ui:onTick()
          shot("report-read-on")
        end
      end
    end
    local hold_box = TheApp.ui:getWindow(rawget(_G, "UIMultiplayerHoldWait"))
    -- (And the time until the game goes on by itself: when the box opens
    -- and as it was last shown before it went.)
    local hold_time = hold_box and hold_box.time_panel and plain_text(hold_box.time_panel.label or "")
    if hold_box and not hold_box_logged then
      hold_box_logged = true
      log(string.format("UI: hold box at step %d (game hours %d): %s | %s", session.step, world.mp_hours or 0,
          hold_box.text_panel and plain_text(hold_box.text_panel.label or "") or
              "Still reading: " .. table.concat(hold_box.waiting or {}, ", "),
          hold_time or "-"))
      shot("hold-box")
    elseif not hold_box and hold_box_logged then
      hold_box_logged = false
      log(string.format("UI: hold box gone at step %d (game hours %d) | %s", session.step, world.mp_hours or 0,
          hold_time_shown or "-"))
    end
    hold_time_shown = hold_time
    for i = #presses, 1, -1 do
      local press = presses[i]
      -- An unpause only counts down once the shared pause has arrived.
      if not press.paused or world:isCurrentSpeed("Pause") then press.wait = press.wait - 1 end
      if press.wait <= 0 then
        table.remove(presses, i)
        log("UI: pressed P at step " .. session.step .. (world:isCurrentSpeed("Pause") and " (paused)" or ""))
        world:pauseOrUnpause()
      end
    end
    -- Live instructions: new lines in the MP_UI_COMMANDS file, done now.
    if commands_file and ticks % 25 == 0 then
      local f = io.open(commands_file, "r")
      if f then
        local n = 0
        for line in f:lines() do
          n = n + 1
          if n > commands_seen and line:match("%S") then
            local action, arg = line:match("^%s*(%w+):?(.-)%s*$")
            if action then
              ui_script[#ui_script + 1] = {hour = session.step, action = action, arg = arg, live = true}
              log(string.format("UI: live instruction %q at step %d", line, session.step))
            end
          end
        end
        commands_seen = math.max(commands_seen, n)
        f:close()
      end
    end
    -- Joining a person's game: the anchor for room and object searches is
    -- their reception desk (or the first tile of this hospital).
    if not desk_x and #ui_script > 0 then desk_x, desk_y = builder.anchor(world) end
    -- "holduser": while held, the object stays seen; then cancel the move.
    if held_user and session.step % 5 == 0 then
      local st, obj = held_user.staff, held_user.object
      local now = st.user_of
      log(string.format("UI: held %s at step %d: person seen %s, using %s, seen %s", st.humanoid_class,
          session.step, tostring(st.th:isVisible()), now and now.object_type.id or "nothing",
          tostring((now or obj).th:isVisible())))
      if session.step >= held_user.until_step then
        local win = world.ui:getWindow(UIPlaceStaff)
        if win then win:close() end
        log(string.format("UI: put back at step %d: person seen %s, using %s, its object seen %s",
            session.step, tostring(st.th:isVisible()), st.user_of and st.user_of.object_type.id or "nothing",
            st.user_of and tostring(st.user_of.th:isVisible()) or "-"))
        held_user = nil
      end
    end
    -- "holdroom": count, every 20 steps, how much of the held room's floor
    -- is still blue (Argus: parts of a blueprint disappear into the floor).
    if held_room and session.step % 20 == 0 then
      local blue, th = 0, world.map.th
      for ty = held_room.y, held_room.y + held_room.h - 1 do
        for tx = held_room.x, held_room.x + held_room.w - 1 do
          if th:getCell(tx, ty, 4) == 24 then blue = blue + 1 end
        end
      end
      log(string.format("UI: held blueprint blue %d of %d at step %d (editor %s)", blue,
          held_room.w * held_room.h, session.step, tostring(held_room.dlg.phase)))
    end
    -- "film": follow one walking person with the camera and take a
    -- screenshot every step (frames for a clip of the player colours).
    if filming and filming.left > 0 then
      local e = filming.who
      if e and e.tile_x then
        local x, y = TheApp.map:WorldToScreen(e.tile_x, e.tile_y)
        local px, py = e.th:getPosition()
        world.ui:scrollMapTo(x + px, y + py)
      end
      filming.n = filming.n + 1
      shot(string.format("film-%03d", filming.n))
      filming.left = filming.left - 1
    end
    -- MP_PHOTO_MONTHS: pictures of the other hospitals at those game months.
    if shot_dir and #photo_months > 0 then
      local months = world:date():monthOfGame() - 1
      for _, m in ipairs(photo_months) do
        if months >= m and not photos_done[m] then
          photos_done[m] = true
          for h, hosp in ipairs(world.hospitals) do
            if hosp ~= world.ui.hospital then photo_hospital(world, h, string.format("h%d-m%02d", h, m)) end
          end
        end
      end
    end
    for i, entry in ipairs(ui_script) do
      if not done[i] and session.step >= entry.hour then
        done[i] = true
        -- Without a test setup (MP_SCENARIO=none) build from where a person
        -- would: the reception desk, or the middle of the hospital.
        if not desk_x then desk_x, desk_y = builder.anchor(world) end
        local a, live = entry.action, entry.live
        if a == "buy" then builder.ui_buy(world, desk_x, desk_y, entry.arg, log)
        elseif a == "bigoutline" or a == "nooutline" then
          -- A room outline over the whole map, as a player dragging it far
          -- out would send (the others show only the tiles on this
          -- player's land); nooutline: none any more.
          local mw, mh = world.map.th:size()
          session:showBlueprint(a == "bigoutline" and {room = "gp", x = 1, y = 1, w = mw, h = mh} or nil)
          log(string.format("UI: %s sent at step %d (map %dx%d)", a, session.step, mw, mh))
        elseif a == "openhospital" then
          local watch
          for _, win in ipairs(world.ui.windows) do
            if class.is(win, UIWatch) and win.count_type == "initial_opening" then watch = win end
          end
          if watch then
            log("UI: clicked the opening watch at step " .. session.step)
            watch:buttonEndCountdown()
          else
            log("UI: no opening watch")
          end
        elseif a == "moneyask" then
          -- The trade window's money slider set to <amount>, the send button
          -- clicked: the question, then No (pictures of both).
          local trade = UIMultiplayerTrade(world.ui)
          world.ui:addWindow(trade)
          local want = tonumber(entry.arg) or 1000
          local index = 1
          for k, amount in ipairs(trade.amounts or {}) do if amount <= want then index = k end end
          if trade.money_bar then trade.money_bar:setRange(trade.money_bar.min_value, trade.money_bar.max_value,
              trade.money_bar.page_size, index) end
          trade:setMoney(index)
          shot("trade-money")
          trade:askSendMoney()
          local box = world.ui:getWindow(UIConfirmDialog)
          shot("trade-money-confirm", true)
          log(string.format("UI: money slider at $%s, question %s", tostring(trade.money), tostring(box ~= nil)))
          if box then box:cancel() end
          trade:close()
        elseif a == "givemoney" then
          local trade = UIMultiplayerTrade(world.ui)
          world.ui:addWindow(trade)
          shot("trade-window")
          log(string.format("UI: sent $%s to %s at step %d", entry.arg, trade.target.name, session.step))
          trade:sendMoney(tonumber(entry.arg))
          trade:close()
        elseif a == "acceptoffer" or a == "declineoffer" then
          -- Open the purple offer icon and answer it in its window.
          local icon
          for _, candidate in ipairs(world.ui.bottom_panel:allMessageIcons()) do
            if not icon and candidate.type == "mp_offer" and candidate.hospital == world.ui.hospital then
              icon = candidate
            end
          end
          if not icon and entry.arg == "wait" and (entry.retries or 0) < 80 and entry.hour < target - 100 then
            -- acceptoffer:wait: look again every 100 hours until it comes.
            entry.retries = (entry.retries or 0) + 1
            entry.hour = entry.hour + 100
            done[i] = nil
          elseif icon then
            if not icon.fax then icon:openMessage() end
            shot("offer-" .. icon.message.mp_offer.kind)
            local w = icon.fax
            log(string.format("UI: %s offer of %s (%s) at step %d", a == "acceptoffer" and "accepted" or
                "declined", (tostring(icon.message.mp_offer.name):gsub("^.*:", "")),
                icon.message.mp_offer.kind, session.step))
            if a == "acceptoffer" then w:accept() else w:decline() end
          else
            log("UI: no offer to answer")
          end
        elseif a == "referpatient" then
          -- Open this hospital's first free patient's window and press Refer.
          -- referpatient:emergency: an emergency patient, waiting until one is
          -- there (every 100 hours).
          local patient
          for _, p in ipairs(world.ui.hospital.patients) do
            if not patient and MultiplayerSession.referable(p) and not p.mp_offer and
                (entry.arg ~= "emergency" or p.is_emergency) then
              patient = p
            end
          end
          if not patient and entry.arg == "emergency" and (entry.retries or 0) < 80 and
              entry.hour < target - 100 then
            entry.retries = (entry.retries or 0) + 1
            entry.hour = entry.hour + 100
            done[i] = nil
          elseif patient then
            local w = UIPatient(world.ui, patient)
            world.ui:addWindow(w)
            shot("patient-refer")
            log(string.format("UI: referred %spatient #%d at step %d", patient.is_emergency and "emergency " or "",
                patient.mp_id, session.step))
            w:referPatient()
            -- (One other player: "Refer this patient to NAME?" first; yes.)
            local box = world.ui:getWindow(UIConfirmDialog)
            if box then
              shot("patient-refer-confirm", true)
              log("UI: refer question: " .. plain_text(box.text or ""))
              box:ok()
            end
            w:close()
          else
            log("UI: no patient to refer")
          end
        elseif a == "watches" then
          -- The countdown watches on this screen, and this hospital's
          -- countdowns in the simulation (emergency, epidemic cover up).
          local shown = {}
          for _, w in ipairs(world.ui.windows) do
            if class.is(w, UIWatch) then
              shown[#shown + 1] = string.format("%s@%d open %d tick %d", w.count_type,
                  world:getHospitalIndex(w.hospital), w.open_timer, w.tick_timer)
            end
          end
          local h = world.ui.hospital
          local e = h.mp_emergency_timer
          local ep = h.epidemic and h.epidemic.timer
          log(string.format("UI: watches at step %d: %s; emergency %s, timer %s; epidemic %s, timer %s", session.step,
              #shown > 0 and table.concat(shown, ", ") or "none", tostring(h.emergency ~= nil),
              e and string.format("open %d tick %d", e.open_timer, e.tick_timer) or "-",
              tostring(h.epidemic ~= nil), ep and ep.open_timer and string.format("open %d", ep.open_timer) or "-"))
        elseif a == "straywatch" then
          -- Test only: an emergency watch on this screen with no emergency
          -- countdown behind it (as the stuck red watch); it must go away.
          world.ui:addWindow(UIWatch(world.ui, "emergency", world.ui.hospital))
          log("UI: opened a stray emergency watch at step " .. session.step)
        elseif a == "rngcheat" then
          -- Test only: draw a random number in this game alone (a desync in
          -- which only the random numbers differ; the draw journal shows it).
          log("UI: drew a random number alone at step " .. session.step .. ": " .. math.random(1, 6))
        elseif a == "crash" then
          session:issue({kind = "probe_crash", room = entry.arg})
        elseif a == "removecrashed" then
          -- With the "remove destroyed rooms" option: click the room with the
          -- edit cursor and confirm.
          local found
          for _, room in pairs(world.rooms) do
            if room.crashed and room.hospital == world.ui.hospital and (not found or room.id < found.id) then
              found = room
            end
          end
          if found then
            TheApp.config.remove_destroyed_rooms = true
            log(string.format("UI: removing crashed room #%d (%s) at step %d", found.id, found.room_info.id, session.step))
            session:issue({kind = "remove_crashed_room", room = found.id})
          else
            log("UI: no crashed room")
          end
        elseif a == "buyunder" then
          builder.ui_buy_under_person(world, entry.arg, log)
        elseif a == "buyinroom" then
          -- Corridor shop: buy an object and put it into a room ("<object>:<room>").
          local object_id, room_id = entry.arg:match("^([%w_]+):([%w_]+)$")
          builder.ui_buy_into_room(world, object_id, room_id, log)
        elseif a == "rebuildcrashed" then
          -- Multiplayer: click a destroyed room with the edit cursor and
          -- confirm "clear it away and build it again" (whatever the remove
          -- option says); then (rebuildfinish) the editor that opens.
          local found
          for _, candidate in pairs(world.rooms) do
            if candidate.crashed and candidate.hospital == world.ui.hospital and
                (not found or candidate.id < found.id) then
              found = candidate
            end
          end
          if found then
            TheApp.config.remove_destroyed_rooms = false
            log(string.format("UI: rebuilding crashed room #%d (%s) at step %d", found.id, found.room_info.id, session.step))
            session:issue({kind = "remove_crashed_room", room = found.id, rebuild = 1,
                hospital = world:getHospitalIndex(world.ui.hospital)})
            ui_script[#ui_script + 1] = {hour = session.step + 20, action = "rebuildfinish",
                arg = string.format("%s:%d:%d:%d:%d", found.room_info.id, found.x, found.y, found.width, found.height)}
          else
            log("UI: no crashed room")
          end
        elseif a == "repaircrashed" then
          -- repaircrashed:<room>: a destroyed room of this type is repaired
          -- (the answer Yes to the first question); repaircheck looks at it
          -- 80 hours later.
          local found
          for _, candidate in pairs(world.rooms) do
            if candidate.crashed and candidate.hospital == world.ui.hospital and
                candidate.room_info.id == entry.arg and (not found or candidate.id < found.id) then
              found = candidate
            end
          end
          if found then
            local rb = corsixth.require("mp_room_builder")
            local shape = rb.repairCommand(world, found)
            local price = rb.repairPrice(found, world.ui.hospital)
            log("UI: crashed room's items: " .. rb.encodeItems(found.mp_items))
            log(string.format("UI: repairing crashed room #%d (%s) at step %d: %d,%d %dx%d door %s,%s,%s windows %s; " ..
                "balance %d, price %d", found.id, found.room_info.id, session.step, found.x, found.y, found.width,
                found.height, tostring(shape and shape.door_x), tostring(shape and shape.door_y),
                tostring(shape and shape.door_wall), tostring(shape and shape.windows),
                math.floor(world.ui.hospital.balance), price))
            session:issue({kind = "remove_crashed_room", room = found.id, repair = 1,
                hospital = world:getHospitalIndex(world.ui.hospital)})
            ui_script[#ui_script + 1] = {hour = session.step + 80, action = "repaircheck",
                arg = string.format("%s:%d:%d", found.room_info.id, found.x, found.y)}
          else
            log("UI: no crashed " .. tostring(entry.arg))
          end
        elseif a == "repaircheck" then
          local id, x, y = entry.arg:match("^([%w_]+):(%d+):(%d+)$")
          local room
          for _, candidate in pairs(world.rooms) do
            if candidate.room_info.id == id and candidate.x == tonumber(x) and candidate.y == tonumber(y) then
              room = candidate
            end
          end
          if room then
            local rb = corsixth.require("mp_room_builder")
            local shape = rb.repairCommand(world, room)
            local objects = 0
            for _ in pairs(room.objects) do objects = objects + 1 end
            log("UI: repaired room's items: " .. rb.encodeItems(rb.itemsOfRoom(room)))
            log(string.format("UI: repaired room #%d (%s) at %d,%d %dx%d: crashed %s, built %s, door %s,%s,%s " ..
                "windows %s, objects %d; balance %d", room.id, id, room.x, room.y, room.width, room.height,
                tostring(room.crashed or false), tostring(room.is_active or false), tostring(shape and shape.door_x),
                tostring(shape and shape.door_y), tostring(shape and shape.door_wall), tostring(shape and shape.windows),
                objects, math.floor(world.ui.hospital.balance)))
          else
            log("UI: no repaired " .. tostring(id))
          end
        elseif a == "rebuildfinish" then
          -- The editor opened on the old outline: build the room there again.
          local id, x, y, w, h = entry.arg:match("^([%w_]+):(%d+):(%d+):(%d+):(%d+)$")
          x, y, w, h = tonumber(x), tonumber(y), tonumber(w), tonumber(h)
          local dlg = world.ui:getWindow(UIEditRoom)
          local rect = dlg and dlg.blueprint_rect
          log(string.format("UI: rebuild editor %s; %s on the old outline: %s", dlg and "opened" or "missing",
              dlg and dlg.room_type.id or "-",
              tostring(rect ~= nil and rect.x == x and rect.y == y and rect.w == w and rect.h == h)))
          if dlg then dlg:close() end
          builder.ui_room(world, desk_x, desk_y, id, w, h, false, log, {x, y})
        elseif a == "epidemic" then
          session:issue({kind = "probe_epidemic"})
        elseif a == "vaccinate" then
          -- Mark every infected patient of this hospital for vaccination, as
          -- clicks in vaccination mode do (retried until the cover up runs).
          local epidemic = world.ui.hospital.epidemic
          if (not epidemic or not epidemic.coverup_selected) and (entry.retries or 0) < 60 then
            entry.retries = (entry.retries or 0) + 1
            entry.hour = entry.hour + 100
            done[i] = nil
          elseif epidemic then
            local n = 0
            for _, p in ipairs(epidemic.infected_patients) do
              if not p.marked_for_vaccination and not p.vaccinated then
                session:issue({kind = "mark_vaccinate", patient = p.mp_id})
                n = n + 1
              end
            end
            log(string.format("UI: marked %d infected patients for vaccination at step %d", n, session.step))
          end
        elseif a == "vacccount" then
          -- How the vaccination goes: the infected, how many are marked,
          -- vaccinated or have a nurse on the way, and the nurses free in the
          -- corridors.
          local hosp = world.ui.hospital
          local epidemic = hosp.epidemic
          local infected, marked, vaccinated, coming, free = 0, 0, 0, 0, 0
          for _, pat in ipairs(epidemic and epidemic.infected_patients or {}) do
            infected = infected + 1
            if pat.marked_for_vaccination then marked = marked + 1 end
            if pat.vaccinated then vaccinated = vaccinated + 1 end
            if pat.reserved_for then coming = coming + 1 end
          end
          for _, st in ipairs(hosp.staff) do
            if class.is(st, Nurse) and st:isIdle() and not st:getRoom() then free = free + 1 end
          end
          log(string.format("UI: vaccination at step %d: %d infected, %d marked, %d vaccinated, %d with a nurse coming, %d nurses free",
              session.step, infected, marked, vaccinated, coming, free))
        elseif a == "vaccmode" then
          -- vaccmode[:right|esc|look]: click the epidemic watch's syringe
          -- button (or right-click the map, press Esc, or only look) with real
          -- mouse/key events,
          -- as a person does; log whether vaccination mode is on (retried
          -- until the cover up runs).
          local ui = world.ui
          local watch
          for _, w in ipairs(ui.windows) do
            if class.is(w, UIWatch) and w.count_type == "epidemic" then watch = w end
          end
          local epidemic = ui.hospital.epidemic
          if not watch and (entry.retries or 0) < 60 then
            entry.retries = (entry.retries or 0) + 1
            entry.hour = entry.hour + 100
            done[i] = nil
          elseif watch then
            local sc = TheApp.gfx:getUIScale()
            if entry.arg == "look" then -- luacheck: ignore 542 (only the log line below)
            elseif entry.arg == "right" then
              local sx, sy = math.floor(ui.app.config.width / 2), math.floor(ui.app.config.height / 2)
              ui:onMouseMove(sx, sy, 0, 0)
              ui:onMouseDown(3, sx, sy)
              ui:onMouseUp(3, sx, sy)
            elseif entry.arg == "esc" then
              ui:onKeyDown("Escape", {})
              ui:onKeyUp("Escape", {})
            else
              local bx = math.floor((watch.x + 4 + 13) * sc)
              local by = math.floor((watch.y + 14) * sc)
              ui:onMouseMove(bx, by, 0, 0)
              ui:onMouseDown(1, bx, by)
              ui:onMouseUp(1, bx, by)
            end
            local cursor = "other"
            if ui.cursor == ui.app.gfx:loadMainCursor("epidemic_hover") then cursor = "epidemic_hover"
            elseif ui.cursor == ui.default_cursor then cursor = "default" end
            log(string.format("UI: vaccmode %s at step %d: mode %s (this epidemic %s, watch's %s), cursor %s",
                entry.arg ~= "" and entry.arg or "button", session.step,
                tostring(epidemic and epidemic.vaccination_mode_active),
                tostring(epidemic), tostring(watch.hospital.epidemic), cursor))
          else
            log("UI: vaccmode: no epidemic watch")
          end
        elseif a == "notreatfax" then
          session:issue({kind = "probe_notreat"})
        elseif a == "sendstaff" then
          -- sendstaff:<class>[:<price>], in the trade window.
          local class_name, price = entry.arg:match("^(%a+):?(%d*)$")
          local trade = UIMultiplayerTrade(world.ui)
          world.ui:addWindow(trade)
          local row
          for i, e in ipairs(trade.staff_list) do
            if not row and e.staff.humanoid_class == class_name then row = i end
          end
          if row then
            trade:selectStaff(row, true)
            local step = MultiplayerSession.STAFF_PRICE_STEP
            for _ = 1, math.floor((tonumber(price) or 0) / step) do trade:setPrice(trade.price + step) end
            log(string.format("UI: sent %s %s to %s for $%d at step %d", class_name,
                tostring(trade.staff_list[row].staff.profile:getFullName()), trade.target.name, trade.price,
                session.step))
            trade:sendStaff()
          else
            log("UI: no " .. entry.arg .. " to send")
          end
          trade:close()
        elseif a == "senddeskdoctor" then
          -- A doctor at a desk in a room with a patient there, sent through
          -- the trade window (once; later tries do nothing). The transfer
          -- must take him out of that room (a surgeon sent from a GP's desk
          -- stayed at it, Jan 2026-12-12). Where he is: "staffwhere".
          if not sent_desk_doctor then
            local trade = UIMultiplayerTrade(world.ui)
            world.ui:addWindow(trade)
            local found
            for j, e in ipairs(trade.staff_list) do
              local st, in_room = e.staff, e.staff:getRoom()
              if not found and st.humanoid_class == "Doctor" and st.user_of and in_room then
                for h in pairs(in_room.humanoids) do
                  if class.is(h, Patient) then found = j end
                end
              end
            end
            if found then
              local st = trade.staff_list[found].staff
              sent_desk_doctor = st
              trade.page = math.ceil(found / trade.staff_rows)
              trade:selectStaff(found - (trade.page - 1) * trade.staff_rows, true)
              log(string.format("UI: sent desk doctor %s (at the %s in the %s) to %s at step %d",
                  tostring(st.profile:getFullName()), st.user_of.object_type.id, st:getRoom().room_info.id,
                  trade.target.name, session.step))
              trade:sendStaff()
            else
              log("UI: no doctor at a desk with a patient at step " .. session.step)
            end
            trade:close()
          end
        elseif a == "askally" then
          -- askally[:<price>]: the staff list with its purple button, then
          -- the team mates' staff as the MULTIPLAYER menu opens it, their
          -- first doctor, the arrows to the next team mate, the money
          -- offered, Ask (Jan and Argus, 2026-12-12). A game is saved with
          -- its open windows: a save must work with each of them open.
          local function save_check(what)
            local ok, err = pcall(SaveGame)
            log(string.format("UI: save with the %s open: %s", what, ok and "ok" or tostring(err)))
          end
          local own = UIStaffManagement(world.ui)
          world.ui:addWindow(own)
          own:selectIndex(1)
          shot("own-staff")
          if own.allies_button then tip_shot("allies-button-tip", own.x + 616, own.y + 390) end
          save_check("staff list")
          own:close()
          local team = rawget(_G, "UIMultiplayerTeamStaff")
          local w = team and team.open(world.ui)
          if w then
            w:selectIndex(1)
            local step = MultiplayerSession.STAFF_PRICE_STEP
            for _ = 1, math.floor((tonumber(entry.arg) or 0) / step) do w:setAskPrice(w.ask_price + step) end
            shot("team-staff")
            tip_shot("ask-button-tip", w.x + 400, w.y + 430)
            if w.mate_next then
              -- (The arrows open the screen again, in that team mate's colour.)
              tip_shot("mate-next-tip", w.x + 614, w.y + 12)
              w:nextTeamMate()
              w = world.ui:getWindow(team)
              w:selectIndex(1)
              shot("team-staff-next")
              w:previousTeamMate()
              w = world.ui:getWindow(team)
              w:selectIndex(1)
              for _ = 1, math.floor((tonumber(entry.arg) or 0) / step) do w:setAskPrice(w.ask_price + step) end
            end
            save_check("team mates' staff")
            local st = w.selected_staff and w.staff_members[w.category][w.selected_staff]
            log(string.format("UI: asked %s for %s for $%d at step %d", plain_text(w.hospital.name),
                st and plain_text(st.profile:getFullName()) or "nobody", w.ask_price, session.step))
            w:askForStaff()
            -- (Ask opens a question first: a picture of it, then OK.)
            local box = world.ui:getWindow(UIConfirmDialog)
            if box then
              shot("ask-confirm", true)
              box:ok()
            else
              log("UI: no question before the ask")
            end
            w = world.ui:getWindow(team)
            if w then w:close() end
          else
            log("UI: no team mates' staff screen")
          end
        elseif a == "savewindows" then
          -- A game is saved with its open windows: save with each of the
          -- multiplayer windows open in turn (a function of theirs without a
          -- persistable name made the save fail, 2026-12-12).
          local makers = {
            trade = function() return UIMultiplayerTrade(world.ui) end,
            research = function() return UIMultiplayerResearch(world.ui) end,
            players = function() return UIMultiplayerPlayers(world.ui) end,
          }
          for _, what in ipairs({"trade", "research", "players"}) do
            local ok_open, win = pcall(makers[what])
            if ok_open and win then
              world.ui:addWindow(win)
              local ok, err = pcall(SaveGame)
              log(string.format("UI: save with the %s window open: %s", what, ok and "ok" or tostring(err)))
              win:close()
            else
              log(string.format("UI: could not open the %s window: %s", what, tostring(win)))
            end
          end
        elseif a == "teamcolours" then
          -- The team mates' staff in each of the 8 player colours (pictures
          -- team-colour-1 to 8; the game's own colours are not changed).
          local team = rawget(_G, "UIMultiplayerTeamStaff")
          local mates = team and team.teamMatesOf(world.ui) or {}
          if mates[1] then
            for colour = 1, 8 do
              local w = team(world.ui, mates[1], colour)
              world.ui:addWindow(w)
              w:selectIndex(1)
              shot("team-colour-" .. colour)
              w:close()
            end
            log("UI: team staff shown in 8 colours at step " .. session.step)
          else
            log("UI: no team mates for the colour pictures")
          end
        elseif a == "sharecolours" then
          -- The windows that deal with the other player (trade, research,
          -- money, dirty tricks) with that player in each of the 8 colours
          -- (pictures share-<window>-1 to 8, and their places in the log;
          -- the game's own colours are put back at once).
          local other
          for _, h in ipairs(world.hospitals) do
            if h ~= world.ui.hospital then other = h; break end
          end
          local index = other and world:getHospitalIndex(other)
          if index and world.mp_coop then
            local mpc = world.mp_coop
            local saved = mpc.colours
            local makers = {
              {"trade", function() return UIMultiplayerTrade(world.ui, other) end},
              {"research", function() return UIMultiplayerResearch(world.ui, other) end},
              {"money", function() return UIMultiplayerAskMoney(world.ui, other) end},
              {"tricks", function() return UIMultiplayerSabotage(world.ui, other) end},
            }
            for colour = 1, 8 do
              local colours = {}
              for k, c in pairs(saved or {}) do colours[k] = c end
              colours[index] = colour
              mpc.colours = colours
              for _, m in ipairs(makers) do
                local ok, w = pcall(m[2])
                if ok and w then
                  world.ui:addWindow(w)
                  shot("share-" .. m[1] .. "-" .. colour)
                  log(string.format("UI: share window %s %d at %d,%d size %dx%d", m[1], colour, w.x, w.y, w.width, w.height))
                  w:close()
                else
                  log("UI: share window " .. m[1] .. " failed: " .. tostring(w))
                end
              end
            end
            mpc.colours = saved
            log("UI: share windows shown in 8 colours at step " .. session.step)
          else
            log("UI: no other player for the share window pictures")
          end
        elseif a == "staffwhere" then
          local st = sent_desk_doctor
          if st then
            local in_room = st:getRoom()
            local action = st:getCurrentAction()
            log(string.format("UI: desk doctor at step %d: hospital %s, room %s of hospital %s, using %s, doing %s, in transit %s",
                session.step, tostring(st.hospital and world:getHospitalIndex(st.hospital)),
                in_room and in_room.room_info.id or "-", in_room and tostring(world:getHospitalIndex(in_room.hospital)) or "-",
                st.user_of and st.user_of.object_type.id or "-", tostring(action and action.name),
                tostring(st.mp_in_transit ~= nil)))
          end
        elseif a == "casebookodd" then
          -- The casebook opened on a disease this hospital does not list (as
          -- from a patient or a fax), then its keys: up, down, price up and
          -- down, and one frame drawn.
          local ok, err = pcall(function()
            local w = UICasebook(world.ui, entry.arg ~= "" and entry.arg or "no_such_disease")
            world.ui:addWindow(w)
            w:scrollUp()
            w:scrollDown()
            w:increasePay()
            w:decreasePay()
            shot("casebook-odd")
            log("UI: casebook opened on an unknown disease shows " .. tostring(w.selected_disease) ..
                " (" .. tostring(w.selected_index) .. " of " .. #w.names_sorted .. ")")
            w:close()
          end)
          if not ok then log("UI: casebook ERROR " .. tostring(err)) end
        elseif a == "loan" or a == "priceup" or a == "research" or a == "heatup" then
          -- Hospital settings through their real windows.
          local w
          if a == "loan" then w = UIBankManager(world.ui)
          elseif a == "priceup" then w = UICasebook(world.ui)
          elseif a == "research" then w = UIResearch(world.ui)
          else w = UITownMap(world.ui) end
          world.ui:addWindow(w)
          if a == "loan" then w:increaseLoan()
          elseif a == "priceup" then w:increasePay()
          elseif a == "research" then w:adjustResearch(entry.arg, "less")
          else w:increaseHeat() end
          log(string.format("UI: %s%s at step %d", a, entry.arg ~= "" and (" " .. entry.arg) or "", session.step))
          if a == "loan" then shot("bank-manager") end
          w:close()
        elseif a == "bonus" or a == "raise" then
          local w = UIStaffManagement(world.ui)
          world.ui:addWindow(w)
          w:setCategory(entry.arg)
          if #(w.staff_members[entry.arg] or {}) > 0 then
            w.selected_staff = 1
            log(string.format("UI: %s for %s at step %d", a, entry.arg, session.step))
            if a == "bonus" then w:payBonus() else w:increaseSalary() end
          else
            log("UI: no " .. entry.arg .. " for " .. a)
          end
          w:close()
        elseif a == "sendhome" then
          local patient
          for _, e in ipairs(world.entities) do
            if not patient and class.is(e, Patient) and e.hospital == world.ui.hospital and
                not e.going_home and e.tile_x then
              patient = e
            end
          end
          if patient then
            local w = UIPatient(world.ui, patient)
            world.ui:addWindow(w)
            log(string.format("UI: sent patient #%d home at step %d", patient.mp_id, session.step))
            w:goHome()
          else
            log("UI: no patient to send home")
          end
        elseif a == "emergency" then
          session:issue({kind = "probe_emergency", target = tonumber(entry.arg) or 1})
          log("UI: asked for an emergency at step " .. session.step)
        elseif a == "queueshot" then
          -- The queue window of the longest queue (any hospital's), in a
          -- picture (its patients in their hospital's shirt colour), and the
          -- map there.
          local queue
          for _, e in ipairs(world.entities) do
            local p1 = e.queue and e.queue:reportedSize() >= 1 and e.queue:reportedHumanoid(1)
            if p1 and (not queue or e.queue:reportedSize() > queue:reportedSize()) then
              queue = e.queue
            end
          end
          if queue then
            local first = queue:reportedHumanoid(1)
            world.ui:scrollMapTo(TheApp.map:WorldToScreen(first.tile_x, first.tile_y))
            local w = UIQueue(world.ui, queue)
            world.ui:addWindow(w)
            shot("queue-" .. session.step)
            w:close()
            log(string.format("UI: queue window of %d patients at step %d, the first in shirt %s",
                queue:reportedSize(), session.step, tostring(first.layers[1])))
          else
            log("UI: no queue to show at step " .. session.step)
          end
        elseif a == "shot" then
          shot(entry.arg)
        elseif a == "finalscores" then
          -- The final standings as at the end of a race (a picture of them;
          -- dialogs/resizables/multiplayer_scores.lua), and the scores now.
          rawget(_G, "UIMultiplayerFinalScores").show(world)
          for _, row in ipairs(corsixth.require("mp_scores").standings(world)) do
            log(string.format("UI: score %s %d", tostring(row.hospital.name), row.score))
          end
        elseif a == "hotkeys" then
          -- The hotkey window on its in-game page (the multiplayer keys at
          -- its end), a picture, closed again.
          local win = UIHotkeyAssign(world.ui)
          world.ui:addWindow(win)
          win:showKeyPane("ingame")
          shot("hotkeys", true)
          win:close()
        elseif a == "staffwindow" then
          -- Open the staff window of this hospital's first <arg> (a screenshot
          -- shows it), then click its send icon: the trade window opens.
          local member
          for _, st in ipairs(world.ui.hospital.staff) do
            if not member and st.humanoid_class == entry.arg then member = st end
          end
          if member then
            local win = UIStaff(world.ui, member)
            world.ui:addWindow(win)
            shot("staffwindow-" .. entry.arg)
            win:sendToPlayer()
            local trade = world.ui:getWindow(UIMultiplayerTrade)
            if trade then shot("trade-" .. entry.arg) end
            log(string.format("UI: staff window of %s at step %d: send icon opens the trade window: %s, selected: %s",
                entry.arg, session.step, tostring(trade ~= nil),
                tostring(trade and trade.selected and trade.selected.staff == member)))
            if trade then trade:close() end
            win:close()
          else
            log("UI: no " .. entry.arg .. " for the staff window")
          end
        elseif a == "matestaff" then
          -- A team mate's first doctor's staff window, with its ask icon (a
          -- screenshot), and what a click on the icon opens.
          local member
          for _, h in ipairs(world.hospitals) do
            if h ~= world.ui.hospital and not member then
              for _, st in ipairs(h.staff) do
                if not member and st.humanoid_class == "Doctor" then member = st end
              end
            end
          end
          if member then
            local win = UIStaff(world.ui, member)
            world.ui:addWindow(win)
            shot("matestaff")
            win:askForStaff()
            local confirm = world.ui:getWindow(UIConfirmDialog)
            if confirm then shot("matestaff-ask") end
            log(string.format("UI: a team mate's staff window at step %d: ask asks first: %s", session.step,
                tostring(confirm ~= nil)))
            if confirm then confirm:close() end
            win:close()
          else
            log("UI: no team mate's doctor for the staff window")
          end
        elseif a == "lookroom" then
          -- Centre the view on this hospital's newest room.
          local best
          for _, r in pairs(world.rooms) do
            if r.built and r.hospital == world.ui.hospital and (not best or r.id > best.id) then best = r end
          end
          if best then look_at(best.x + math.floor(best.width / 2), best.y + math.floor(best.height / 2)) end
        elseif a == "staffsend" then
          -- Staff management: select the first doctor, press "send to another
          -- player", screenshot the trade window it opens, close both.
          local manage = UIStaffManagement(world.ui)
          world.ui:addWindow(manage)
          manage:selectIndex(1)
          manage:sendToPlayer()
          local trade = world.ui:getWindow(UIMultiplayerTrade)
          shot("staffsend")
          log(string.format("UI: staff management sent %s to the trade window, selected there: %s",
              tostring(manage.staff_members.Doctor[1].profile:getFullName()):gsub("^.*:", ""),
              trade and trade.selected and tostring(trade.selected.staff.profile:getFullName()):gsub("^.*:", "") or "-"))
          if trade then trade:close() end
          manage:close()
        elseif a == "openfax" then
          -- Open the first fax of a type and leave it open (in multiplayer
          -- the game goes on meanwhile; answerfax answers it later).
          local icon
          for _, candidate in ipairs(world.ui.bottom_panel:allMessageIcons()) do
            if not icon and candidate.type == entry.arg and
                (not world.mp_coop or candidate.hospital == world.ui.hospital) then
              icon = candidate
            end
          end
          if icon and not icon.fax then icon:openMessage() end
          log(string.format("UI: %s fax %s at step %d (game speed %s)", entry.arg,
              icon and "opened" or "not found", session.step, tostring(world:getCurrentSpeed())))
        elseif a == "vip" then
          session:issue({kind = "probe_vip", target = tonumber(entry.arg) or 1})
          log("UI: asked for a VIP fax at step " .. session.step)
        elseif a == "answerfax" then
          -- answerfax:<type>:<n>[:wait]: with "wait", look again every 100
          -- hours until the fax comes. Only this player's faxes (co-op).
          local ftype, n, wait = entry.arg:match("^(%a+):(%d+):?(%a*)$")
          local icon
          for _, i in ipairs(world.ui.bottom_panel:allMessageIcons()) do
            if not icon and i.type == ftype and (not world.mp_coop or i.everyone or i.hospital == world.ui.hospital) then
              icon = i
            end
          end
          if not icon and wait == "wait" and (entry.retries or 0) < 80 and entry.hour < target - 100 then
            entry.retries = (entry.retries or 0) + 1
            entry.hour = entry.hour + 100
            done[i] = nil
          elseif icon then
            if not icon.fax then icon:openMessage() end
            shot("fax-" .. ftype)
            log(string.format("UI: clicked choice %s of %s fax #%s at step %d", n, ftype,
                tostring(icon.mp_id), session.step))
            icon.fax:buttonChoice(tonumber(n))
          else
            log("UI: no " .. ftype .. " fax to answer")
          end
        elseif a == "crowdroom" then
          local id, rw, rh = entry.arg:match("^([%w_]+):(%d+):(%d+)$")
          rw, rh = tonumber(rw), tonumber(rh)
          local rx, ry = builder.rect_with_person(world, rw, rh)
          if rx then
            builder.ui_room(world, desk_x, desk_y, id, rw, rh, false, log, {rx, ry})
          else
            log("UI: nobody standing in a free spot for " .. id)
          end
        elseif a == "room" then
          -- opt "window": with windows; "overmoved": centred on where the
          -- last object moved by moveobject stood.
          local id, rw, rh, opt = entry.arg:match("^([%w_]+):(%d+):(%d+):?(%a*)$")
          local at = opt == "overmoved" and moved_from and
              {moved_from[1] - math.floor(tonumber(rw) / 2), moved_from[2] - math.floor(tonumber(rh) / 2)}
          builder.ui_room(world, desk_x, desk_y, id, tonumber(rw), tonumber(rh), opt == "window", log, at)
        elseif a == "cornerdoor" then
          -- cornerdoor:<room>: a build_room command (as a bot sends) for a
          -- 7x7 room with swing doors whose second door would be on the top
          -- corner; every game must refuse it.
          local rx, ry = builder.find_free_rect(world, desk_x, desk_y, 7, 7, 40)
          if rx then
            session:issue({kind = "build_room", room = entry.arg, x = rx, y = ry, w = 7, h = 7,
                door_x = rx + 1, door_y = ry, door_wall = "north", windows = ""})
            log(string.format("UI: %s with its second door on the top corner at %d,%d, step %d", entry.arg, rx, ry,
                session.step))
          else
            log("UI: no space for the corner door test")
          end
        elseif a == "hire" then builder.ui_hire(world, desk_x, desk_y, entry.arg, log)
        elseif a == "pause" or a == "unpause" then
          presses[#presses + 1] = {wait = tonumber(entry.arg) or 0, paused = a == "unpause"}
        elseif a == "speed" then
          log("UI: chose speed " .. entry.arg .. " at step " .. session.step)
          choose_speed(entry.arg)
        elseif a == "speedother" then
          -- The slowest speed the room allows that is not the current one
          -- (the room's top speed depends on the connection).
          local pick
          for _, sp in ipairs(MultiplayerLobby.SPEEDS) do
            if not pick and sp ~= world.mp_speed and
                MultiplayerLobby.clampSpeed(sp, session.max_speed) == sp then
              pick = sp
            end
          end
          log("UI: chose speed " .. tostring(pick) .. " at step " .. session.step)
          if pick then choose_speed(pick) end
        elseif a == "votefax" then
          -- Answer the speed vote fax with choice <arg> (1 agree, 2 decline),
          -- clicked in the fax window; wait for it if it is not there yet.
          local icon
          for _, ic in ipairs(world.ui.bottom_panel:allMessageIcons()) do
            if ic.mp_vote then icon = ic end
          end
          if icon then
            local fax = UIFax(world.ui, icon)
            icon.fax = fax
            world.ui:addWindow(fax)
            log(string.format("UI: answered the speed vote fax with %s at step %d", entry.arg, session.step))
            fax:buttonChoice(tonumber(entry.arg) or 1)
          else
            done[i] = false
            entry.hour = session.step + 5
          end
        elseif a == "quit" then
          log("UI: quitting at step " .. session.step)
          quit = true
        elseif (a == "furnishroom" or a == "cancelroom") and furnishing then
          -- One room at a time: wait until the last one is furnished.
          done[i] = false
          entry.hour = session.step + 20
        elseif a == "furnishall" then
          -- Every room this hospital can build, one after the other (most
          -- needed first), each furnished by hand. Argument: steps between.
          local hospital = world.ui.hospital
          local first = {gp = 1, pharmacy = 2, general_diag = 3, ward = 4, psych = 5, staff_room = 6, toilets = 7}
          local ids = {}
          for _, room_type in ipairs(TheApp.rooms) do
            local discovery = hospital.room_discoveries[room_type.id]
            if discovery and discovery.is_discovered and hospital.research.research_progress[room_type] then
              ids[#ids + 1] = room_type
            end
          end
          table.sort(ids, function(r1, r2)
            local f1, f2 = first[r1.id] or 99, first[r2.id] or 99
            if f1 ~= f2 then return f1 < f2 end
            return r1.id < r2.id
          end)
          local gap, names = tonumber(entry.arg) or 100, {}
          for k, room_type in ipairs(ids) do
            local size = math.min(7, math.max(5, (room_type.minimum_size or 4) + 1))
            ui_script[#ui_script + 1] = {hour = session.step + k * gap, action = "furnishroom",
                arg = string.format("%s:%d:%d", room_type.id, size, size)}
            names[#names + 1] = room_type.id
          end
          log(string.format("UI: building every room at step %d: %s", session.step, table.concat(names, ",")))
        elseif a == "furnishroom" or a == "cancelroom" then
          -- Draw a room, then place its furniture by hand (or cancel then).
          local id, rw, rh = entry.arg:match("^([%w_]+):(%d+):(%d+)$")
          rw, rh = tonumber(rw), tonumber(rh)
          -- Smaller if there is no space (a room is at least 4 x 4 here).
          local drawn = false
          while not drawn and rw >= 4 and rh >= 4 do
            -- With a window in the top wall, like a person would build it.
            drawn = builder.ui_room(world, desk_x, desk_y, id, rw, rh, true, log, nil, true)
            if not drawn then rw, rh = rw - 1, rh - 1 end
          end
          if drawn then
            furnishing = {cancel = a == "cancelroom", pace = furnish_pace, clicks = true,
                not_before = furnish_pace and session.step + furnish_pace}
          end
        elseif a == "editroom" then
          -- Edit a room of this player's: editroom:<room>:<step>+<step>...
          local id, steps = entry.arg:match("^([%w_]+):(.+)$")
          local list = {}
          for s in steps:gmatch("[^+]+") do list[#list + 1] = s end
          editing = {room_type = id, steps = list}
        elseif a == "auctionscan" then
          -- Which plots this hospital would have to bid for (they border
          -- another hospital's land), and which it buys outright.
          local th, hospital = world.map.th, world.ui.hospital
          local contested, plain, peek = {}, {}, {}
          for plot = 1, th:getPlotCount() do
            local bidders = MultiplayerSession.auctionBidders(world, plot, hospital, peek)
            if bidders then
              local t = #bidders > 1 and contested or plain
              t[#t + 1] = plot .. "(" .. table.concat(bidders, ",") .. ")"
            end
          end
          log(string.format("UI: auction scan: contested %s; plain %s", table.concat(contested, " "),
              table.concat(plain, " ")))
          -- Every plot: its owner and which players may buy it (the game's
          -- rule: it touches their land or the town's own, plot 0).
          local rows = {}
          for plot = 1, th:getPlotCount() do
            local who = {}
            for player = 1, th:getPlayerCount() do
              if th:isParcelPurchasable(plot, player) then who[#who + 1] = tostring(player) end
            end
            rows[#rows + 1] = string.format("%d:o%d:b%s", plot, th:getPlotOwner(plot), table.concat(who))
          end
          log("UI: plots " .. table.concat(rows, " "))
        elseif a == "auctionbuy" then
          -- Ask for the cheapest plot that goes to auction.
          local th, hospital = world.map.th, world.ui.hospital
          local best, peek = nil, {}
          for plot = 1, th:getPlotCount() do
            local bidders = MultiplayerSession.auctionBidders(world, plot, hospital, peek)
            if bidders and #bidders > 1 and (not best or
                world.map:getParcelPrice(plot) < world.map:getParcelPrice(best)) then
              best = plot
            end
          end
          log(string.format("UI: asking for plot %s at step %d", tostring(best), session.step))
          if best then session:issue({kind = "buy_plot", plot = best}) end
        elseif a == "townmap" then
          -- The town map, as a player opens it to ask for a plot there.
          world.ui:addWindow(UITownMap(world.ui))
          log(string.format("UI: townmap at step %d: town map %s", session.step,
              tostring(world.ui:getWindow(UITownMap) ~= nil)))
          if os.getenv("MP_SHOT_TIPS") then
            local map = world.ui:getWindow(UITownMap)
            tip_shot("townmap-radiator-tip", map.x + 163, map.y + 269)
          end
        elseif a == "townmaphover" then
          -- townmaphover:auction / :plain: with the town map open, the mouse
          -- over a plot that would go to auction (the cheapest) or one bought
          -- at once; logs the line under the map, and a picture.
          local map = world.ui:getWindow(UITownMap)
          local hint
          if map then
            local th, hospital = world.map.th, world.ui.hospital
            local auctions, pick = map:auctionPlots(), nil
            for plot = 1, th:getPlotCount() do
              local fits = entry.arg == "auction" and auctions[plot] or
                  (entry.arg ~= "auction" and not auctions[plot] and th:isParcelPurchasable(plot, hospital:getPlayerIndex()))
              if fits and (not pick or world.map:getParcelPrice(plot) < world.map:getParcelPrice(pick)) then pick = plot end
            end
            map.hover_plot = pick
            hint = map:plotHint()
            local list = {}
            for plot, names in pairs(auctions) do list[#list + 1] = plot .. "(" .. table.concat(names, ",") .. ")" end
            table.sort(list)
            log(string.format("UI: townmaphover %s at step %d: plot %s, auction plots %s, hint %s", entry.arg,
                session.step, tostring(pick), table.concat(list, " "), hint and plain_text(hint) or "none"))
            shot("townmap-" .. entry.arg)
          end
        elseif a == "townmapclick" then
          -- townmapclick:auction / :plain: with the town map open (and a
          -- townmaphover before it, which picked the plot), a click on that
          -- plot: the question that comes up (Jan, 2026-11-13), logged and
          -- pictured. confirmok / confirmcancel answer it.
          local map = world.ui:getWindow(UITownMap)
          local plot = map and map.hover_plot
          local text
          if plot then
            local th = world.map.th
            local width, height = th:size()
            local s, tp = TheApp.gfx:getUIScale(), map:tilePixels()
            local cx, cy
            for ty = 1, height do
              for tx = 1, width do
                if not cx and th:getCellFlags(tx, ty).parcelId == plot then cx, cy = tx - 1, ty - 1 end
              end
            end
            if cx then
              map:onMouseUp("left", (227 + cx * tp + tp / 2) * s, (25 + cy * tp + tp / 2) * s)
            end
            local dialog = world.ui:getWindow(UIConfirmDialog)
            text = dialog and dialog.text
          end
          log(string.format("UI: townmapclick %s at step %d: plot %s, question %s", entry.arg, session.step,
              tostring(plot), text and plain_text(text) or "none"))
          shot("townmapclick-" .. entry.arg)
        elseif a == "confirmok" or a == "confirmcancel" then
          local dialog = world.ui:getWindow(UIConfirmDialog)
          if dialog then
            if a == "confirmok" then dialog:ok() else dialog:cancel() end
          end
          log(string.format("UI: %s at step %d: question was %s", a, session.step, tostring(dialog ~= nil)))
        elseif a == "auctionmap" or a == "auctionmapclose" then
          -- The town map button on the auction screen (a picture of the map),
          -- then the map closed again: the auction screen comes back.
          local auction_class, town_class = rawget(_G, "UIMultiplayerAuction"), rawget(_G, "UITownMap")
          local window = world.ui:getWindow(auction_class)
          local map = world.ui:getWindow(town_class)
          if a == "auctionmap" and window then
            window:openTownMap()
            shot("auctionmap-" .. session.step)
          elseif a == "auctionmapclose" and map then
            map:close()
          end
          log(string.format("UI: %s at step %d: town map %s, auction screen %s", a, session.step,
              tostring(world.ui:getWindow(town_class) ~= nil), tostring(world.ui:getWindow(auction_class) ~= nil)))
        elseif a == "auctionhide" or a == "auctionback" then
          -- Close the auction screen as a player who only watches does, or
          -- press "Back to the auction" in the box shown meanwhile.
          local window = world.ui:getWindow(rawget(_G, "UIMultiplayerAuction"))
          local wait = world.ui:getWindow(rawget(_G, "UIMultiplayerAuctionWait"))
          log(string.format("UI: %s at step %d: screen %s, waiting box %s", a, session.step,
              tostring(window ~= nil), tostring(wait ~= nil)))
          if a == "auctionhide" and window then
            session.auction_closed = window.auction_id
            window:close()
          elseif a == "auctionback" and wait then
            wait:back()
          end
        elseif a == "auctionbid" or a == "auctionpass" or a == "auctionshot" then
          -- The auction screen: press the tick (bid), the cross (drop out),
          -- or take a picture of it.
          local window = world.ui:getWindow(rawget(_G, "UIMultiplayerAuction"))
          local auction = world.mp_auction
          local wait = world.ui:getWindow(rawget(_G, "UIMultiplayerAuctionWait"))
          log(string.format("UI: %s at step %d: screen %s, auction %s, bid %s, %s, game hours %d, waiting box %s, " ..
              "closing in %s ticks", a,
              session.step, tostring(window ~= nil), auction and tostring(auction.id) or "none",
              auction and tostring(auction.bid) or "-", window and window:standing() or "-", world.mp_hours or 0,
              tostring(wait ~= nil), window and tostring(window.closing_in) or "-"))
          if window and a == "auctionbid" then window:bid()
          elseif window and a == "auctionpass" then window:dropOut()
          elseif a == "auctionshot" then
            -- (MP_SHOT_NAME: this hospital's name for the picture only, as a
            -- shared hospital's "ANA + BOT AGNES"; put back at once.)
            local rename, hosp = os.getenv("MP_SHOT_NAME"), world.ui.hospital
            local old_name = hosp.name
            if rename then hosp.name = rename end
            shot("auction-" .. session.step)
            hosp.name = old_name
          end
        elseif a == "startpause" then
          -- How long after START the first steps ran (the start pause).
          log(string.format("UI: step %d ran %d ms after the start (pause %d ms)", session.step,
              MultiplayerSession.defaultClock()() - (TheApp.mp_starting_ms or 0), MultiplayerSession.START_PAUSE_MS))
        elseif a == "loadingshot" then
          -- The game-start loading picture and box (MultiplayerLobby.drawLoading),
          -- as screenshots to look at (MP_SHOT_DIR).
          if shot_dir then
            local video = TheApp.video
            video:startFrame()
            MultiplayerLobby.drawLoading(video, true)
            video:endFrame()
            video:takeScreenshot(shot_dir .. "/" .. name .. "-loading-full.png")
            local is_starting = MultiplayerLobby.isStarting
            MultiplayerLobby.isStarting = function() return true end
            TheApp.mp_starting = os.time()
            shot("loading-box")
            MultiplayerLobby.isStarting, TheApp.mp_starting = is_starting, nil
          end
        elseif a == "moveinto" then
          -- moveinto:<object>:<room>: pick up a corridor object of this
          -- hospital and put it down inside its room of that kind (a plant
          -- into a ward), on the first tile there the screen accepts.
          local id, room_id = entry.arg:match("^([%w_]+):([%w_]+)$")
          local obj, rm
          for _, e in ipairs(world.entities) do
            if not obj and class.is(e, Object) and e.object_type.id == id and e.tile_x and
                not e:getRoom() and world.ui.hospital:isInHospital(e.tile_x, e.tile_y) then
              obj = e
            end
          end
          for _, r in pairs(world.rooms) do
            if not rm and r.hospital == world.ui.hospital and r.room_info.id == room_id and r.is_active then rm = r end
          end
          local place = obj and rm and (obj:onClick(world.ui, "right") or true) and world.ui:getWindow(UIPlaceObjects)
          local spot
          if place then
            for ty = rm.y, rm.y + rm.height - 1 do
              for tx = rm.x, rm.x + rm.width - 1 do
                if not spot and not world:anyHumanoidObscuringArea(tx, ty) then
                  place:setBlueprintCell(tx, ty)
                  if place.object_blueprint_good then spot = {tx, ty} end
                end
              end
            end
          end
          if spot then
            place.object_cell_x, place.object_cell_y = spot[1], spot[2]
            place:onMouseUp("left", 100000, 100000)
            log(string.format("UI: moved %s #%d into %s #%d at %d,%d, step %d", id, obj.mp_id, room_id, rm.id,
                spot[1], spot[2], session.step))
          else
            if place then place:close(true) end
            log(string.format("UI: no spot for %s in a %s (object %s, room %s)", id, room_id, tostring(obj and obj.mp_id),
                tostring(rm and rm.id)))
          end
        elseif a == "moveout" then
          -- moveout:<object>: pick up a corridor object standing in one of
          -- this hospital's rooms (no room editing, as in single player) and
          -- put it down on a free corridor tile near the room's door.
          local obj
          for _, e in ipairs(world.entities) do
            local r = not obj and class.is(e, Object) and e.object_type.id == entry.arg and e.tile_x and e:getRoom()
            if r and r.hospital == world.ui.hospital then obj = e end
          end
          local place = obj and (obj:onClick(world.ui, "right") or true) and world.ui:getWindow(UIPlaceObjects)
          local x, y
          if place then
            local room = obj:getRoom()
            x, y = builder.find_free_rect(world, room.x + room.width + 1, room.y, 1, 1, 12, function(tx, ty)
              if world:getRoom(tx, ty) or world:anyHumanoidObscuringArea(tx, ty) then return false end
              place:setBlueprintCell(tx, ty)
              return place.object_blueprint_good
            end)
          end
          if x then
            local from = obj:getRoom()
            place:setBlueprintCell(x, y)
            place.object_cell_x, place.object_cell_y = x, y
            place:onMouseUp("left", 100000, 100000)
            log(string.format("UI: moved %s #%d out of %s #%d to %d,%d at step %d", entry.arg, obj.mp_id,
                from.room_info.id, from.id, x, y, session.step))
          else
            if place then place:close(true) end
            log(string.format("UI: could not move %s out of a room (object %s, window %s)", entry.arg,
                tostring(obj and obj.mp_id), tostring(place and true)))
          end
        elseif a == "objectroom" then
          -- objectroom:<object>: which room of this hospital each one is in.
          local where = {}
          for _, r in pairs(world.rooms) do
            for o in pairs(r.objects or {}) do
              if o.object_type and o.object_type.id == entry.arg and r.hospital == world.ui.hospital then
                where[#where + 1] = string.format("#%d %s", o.mp_id or -1, r.room_info.id)
              end
            end
          end
          table.sort(where)
          log(string.format("UI: %s in rooms at step %d: %s", entry.arg, session.step, table.concat(where, ", ")))
        elseif a == "moveobject" or a == "sellobject" then
          -- Pick up a corridor object of this hospital (right click), then
          -- put it down a few tiles away (or <id>:<dx>:<dy> tiles away,
          -- exactly), or sell it (close the window).
          local id, dx, dy = entry.arg:match("^([%w_]+):?(-?%d*):?(-?%d*)$")
          dx, dy = tonumber(dx), tonumber(dy)
          local obj
          for _, e in ipairs(world.entities) do
            if not obj and class.is(e, Object) and e.object_type.id == id and e.tile_x and
                not e:getRoom() and world.ui.hospital:isInHospital(e.tile_x, e.tile_y) then
              obj = e
            end
          end
          if obj then
            obj:onClick(world.ui, "right")
            local place = world.ui:getWindow(UIPlaceObjects)
            if a == "moveobject" and place then
              local x, y
              if dx then
                x, y = obj.tile_x + dx, obj.tile_y + (dy or 0)
              else
                x, y = builder.find_free_rect(world, obj.tile_x + 3, obj.tile_y, 1, 1, 10,
                    function(tx, ty) return not world:anyHumanoidObscuringArea(tx, ty) end)
              end
              place:setBlueprintCell(x, y)
              place.object_cell_x, place.object_cell_y = x, y
              local someone = world:anyHumanoidObscuringArea(x, y)
              local valid = place.object_blueprint_good and not someone
              if dx and place.object_blueprint_good and someone and (entry.retries or 0) < 20 then
                -- Somebody stands on the spot: wait a moment and try again,
                -- as a player would.
                place:close(true)
                entry.retries = (entry.retries or 0) + 1
                done[i] = false
                entry.hour = session.step + 5
              else
                moved_from = {obj.tile_x, obj.tile_y}
                place:onMouseUp("left", 100000, 100000)
                log(string.format("UI: moved %s #%d from %d,%d to %d,%d at step %d (spot valid: %s)", id, obj.mp_id,
                    obj.tile_x, obj.tile_y, x, y, session.step, tostring(valid)))
                place = world.ui:getWindow(UIPlaceObjects)
                if place then
                  log("UI: the placement was refused on the screen; put back")
                  place:close(true) -- click refused: put it back
                end
              end
            elseif place then
              log(string.format("UI: sold %s #%d at step %d", entry.arg, obj.mp_id, session.step))
              place:close(false)
            end
          else
            log("UI: no " .. id .. " to pick up")
          end
        elseif a == "sabotage" then
          -- sabotage:<trick>:<level>:<hospital>: MULTIPLAYER > DIRTY TRICKS
          local trick, level, to = entry.arg:match("^(%a+):(%d+):(%d+)$")
          local win = UIMultiplayerSabotage(world.ui, world.hospitals[tonumber(to)])
          world.ui:addWindow(win)
          -- A click, as a person: it shows what it does and asks (yes); or
          -- espionage, the headhunter: their own window.
          win:choose(trick, tonumber(level))
          shot("sabotage-" .. trick)
          local ask = world.ui:getWindow(UIConfirmDialog)
          if ask then ask:ok() end
          -- Espionage: pick the first items of the list, then Steal.
          local spy = world.ui:getWindow(UIMultiplayerSpy)
          local picked = {}
          if spy then
            for row = 1, spy.wanted do
              spy.rows[row]:toggle()
              spy:toggleRow(row, true)
              picked[#picked + 1] = spy.items[row].name
            end
            shot("spy")
            spy:steal()
          end
          -- Headhunter: pick the first of the list (the most skilled), then Send.
          local hunt_class = rawget(_G, "UIMultiplayerHeadhunt")
          local hunt = hunt_class and world.ui:getWindow(hunt_class)
          if hunt then
            if hunt.rows[1] and hunt.staff[1] then
              hunt.rows[1]:toggle()
              hunt:pickRow(1, true)
              picked[#picked + 1] = tostring(hunt.picked.profile:getFullName())
            end
            shot("headhunt")
            -- The first row as shown, and a consultant with every specialism
            -- (the longest line: shortened to fit its row).
            local panel = hunt.rows[1].panel_for_sprite
            local row_w = (panel.w - 8) * TheApp.gfx:getUIScale()
            local long = hunt_class.rowText({profile = {humanoid_class = "Doctor", is_consultant = 1,
                is_surgeon = 1, is_psychiatrist = 1, is_researcher = 1, skill = 0.99, wage = 1250,
                getFullName = function() return "W. LONGBOTTOMSMITH" end}},
                function(t) return panel.label_font:sizeOf(t) <= row_w end)
            log(string.format("UI: headhunt row 1 %q; every specialism %q (%d of %d px)", tostring(panel.label),
                long, (panel.label_font:sizeOf(long)), row_w))
            hunt:send()
          end
          log(string.format("UI: dirty trick %s level %s against hospital %s at step %d: %s%s", trick, level, to,
              session.step, tostring(win.status_panel and win.status_panel.label),
              (spy or hunt) and (" (picked " .. table.concat(picked, ", ") .. ")") or ""))
          win:close()
        elseif a == "trickprices" then
          -- Level 7 and others: what each trick (level 1 and 3) costs this
          -- player now, why it is refused against hospital <arg>, the trick
          -- of the month, and the specialists on the hiring list.
          local sabotage = MultiplayerSession.sabotage
          local mine, target = world.ui.hospital, world.hospitals[tonumber(entry.arg) or 2]
          local parts = {}
          for _, kind in ipairs(sabotage.KINDS) do
            local why = sabotage.refusal(world, mine, target, kind, 1)
            parts[#parts + 1] = string.format("%s=%d/%d%s", kind, sabotage.price(world, mine, kind, 1),
                sabotage.price(world, mine, kind, 3), why and ("(" .. why .. ")") or "")
          end
          local pool = world:staffPool().Doctor or {}
          local cons, spec = 0, 0
          for _, profile in ipairs(pool) do
            if profile.is_consultant then cons = cons + 1 end
            if profile.is_surgeon == 1 or profile.is_psychiatrist == 1 or profile.is_researcher == 1 then
              spec = spec + 1
            end
          end
          local state = world.mp_level_events or {}
          log(string.format("UI: tricks at step %d, month %d: %s; of the month %s; rank %s; doctors %d, consultants %d, specialists %d; quake month %s",
              session.step, world.game_date:monthOfGame(), table.concat(parts, " "), tostring(state.trick_of_month),
              tostring(state.ranks and state.ranks[world:getHospitalIndex(mine)]), #pool, cons, spec,
              tostring(world.earthquake and world.earthquake.start_month)))
        elseif a == "kickevil" then
          -- Find a rival's evil handyman in this hospital and press the sack
          -- button of his staff window (then OK). Look again later if none yet.
          local evil
          for _, e in ipairs(world.entities) do
            if not evil and e.mp_saboteur and not e.mp_in_transit and e.hospital == world.ui.hospital then evil = e end
          end
          if not evil and (entry.retries or 0) < 40 and entry.hour < target - 100 then
            entry.retries = (entry.retries or 0) + 1
            entry.hour = entry.hour + 50
            done[i] = nil
          elseif evil then
            local win = UIStaff(world.ui, evil)
            world.ui:addWindow(win)
            win:fireStaff()
            local confirm = world.ui:getWindow(UIConfirmDialog)
            if confirm then confirm:ok() end
            log(string.format("UI: threw out evil handyman #%d at step %d", evil.mp_id, session.step))
            if win.close and world.ui:getWindow(UIStaff) then win:close() end
          else
            log("UI: no evil handyman found")
          end
        elseif a == "evilparcel" then
          -- The plot button of a rival's evil handyman's staff window (he
          -- looks like one of ours): one of our plots for him (Argus's game,
          -- 2026-11-23: thrown out after that, he froze every game at home).
          local evil
          for _, e in ipairs(world.entities) do
            if not evil and e.mp_saboteur and not e.mp_in_transit and e.hospital == world.ui.hospital then evil = e end
          end
          if not evil and (entry.retries or 0) < 40 and entry.hour < target - 100 then
            entry.retries = (entry.retries or 0) + 1
            entry.hour = entry.hour + 50
            done[i] = nil
          elseif evil then
            local win = UIStaff(world.ui, evil)
            world.ui:addWindow(win)
            win:changeParcel()
            log(string.format("UI: plot %s for evil handyman #%d at step %d",
                tostring(world.ui.hospital.ownedPlots[1]), evil.mp_id, session.step))
            if win.close and world.ui:getWindow(UIStaff) then win:close() end
          else
            log("UI: no evil handyman found")
          end
        elseif a == "bombplant" or a == "bombthrow" then
          -- bombplant:<level>:<hospital>: MULTIPLAYER > DIRTY TRICKS, the
          -- litter bomb at <level>, then a click on a free corridor tile of
          -- <hospital> (the first one from its start view outwards);
          -- bombthrow:<hospital>: the same click in the window that opened
          -- when this hospital picked a bomb up. Clicks as a person does:
          -- the mouse over the tile, then the window's mouse button.
          local sabotage = MultiplayerSession.sabotage
          local level, to
          if a == "bombplant" then
            level, to = entry.arg:match("^(%d+):(%d+)$")
            level, to = tonumber(level), tonumber(to)
          else
            to = tonumber(entry.arg)
          end
          local mine, aim = world.ui.hospital, world.hospitals[to]
          local win
          if a == "bombplant" then
            local tricks = UIMultiplayerSabotage(world.ui, aim ~= mine and aim or nil)
            world.ui:addWindow(tricks)
            shot("sabotage-litter_bomb")
            tricks:choose("litter_bomb", level)
            if world.ui:getWindow(UIMultiplayerSabotage) then
              log(string.format("UI: litter bomb refused at once at step %d: %s", session.step,
                  tostring(tricks.status_panel and tricks.status_panel.label)))
              tricks:close()
            end
          end
          win = world.ui:getWindow(UIMultiplayerLitterBomb)
          -- A corridor tile of `aim`: from its camera tile outwards, the
          -- first the game takes (for one's own: the first of its own).
          local th = world.map.th
          local cx, cy = th:getCameraTile(aim:getPlayerIndex())
          local tx, ty
          for r = 0, 20 do
            for dy = -r, r do
              for dx = -r, r do
                local x, y = cx + dx, cy + dy
                if not tx and (math.abs(dx) == r or math.abs(dy) == r) and world:isOnMap(x, y) and
                    aim:isInHospital(x, y) and th:getCellFlags(x, y).passable and not world:getRoom(x, y) and
                    (aim == mine or sabotage.bombSpot(world, mine, x, y) == aim) then
                  tx, ty = x, y
                end
              end
            end
          end
          if not win then
            log(string.format("UI: no litter bomb window at step %d", session.step))
          elseif not tx then
            log(string.format("UI: no corridor tile for a litter bomb in hospital %d at step %d", to, session.step))
          else
            look_at(tx, ty)
            local ui = world.ui
            local sx, sy = ui:WorldToScreen(tx + 0.5, ty + 0.5)
            -- (Not whole pixels, as SDL3 gives them on a Mac or a scaled
            -- screen: drawing the bomb on the cursor froze Argus's screen.)
            ui.cursor_x, ui.cursor_y = math.floor(sx) + 0.37, math.floor(sy) + 0.61
            local wx, wy = ui:ScreenToWorld(ui.cursor_x, ui.cursor_y)
            local spot = win:_spot()
            local drawn, draw_err = pcall(TheApp.drawFrame, TheApp)
            log(string.format("UI: %s window drawn with the mouse at %.2f,%.2f: %s", a, ui.cursor_x, ui.cursor_y,
                drawn and "ok" or tostring(draw_err)))
            shot(a == "bombplant" and ("bomb-cursor-" .. session.step) or "bomb-throw-window")
            local s = TheApp.gfx:getUIScale()
            win:onMouseUp("left", ui.cursor_x - win.x * s, ui.cursor_y - win.y * s)
            log(string.format("UI: %s at step %d onto %d,%d (mouse on %d,%d) in hospital %d: %s", a, session.step,
                tx, ty, math.floor(wx), math.floor(wy), to, spot and spot.target and "taken" or
                ("refused (" .. tostring(spot and spot.why) .. ")")))
            if world.ui:getWindow(UIMultiplayerLitterBomb) and a == "bombplant" then
              world.ui:getWindow(UIMultiplayerLitterBomb):close()
            end
          end
        elseif a == "bombpick" then
          -- bombpick:<n>: click the n-th litter bomb (by number) on this
          -- hospital's floor, as a person does (LitterBomb:onClick).
          local bombs = {}
          for _, e in ipairs(world.entities) do
            if e.mp_bomb and not e.mp_bomb.gone and e.tile_x and e.hospital == world.ui.hospital then
              bombs[#bombs + 1] = e
            end
          end
          table.sort(bombs, function(b1, b2) return b1.mp_id < b2.mp_id end)
          local bomb = bombs[tonumber(entry.arg) or 1]
          if bomb then
            look_at(bomb.tile_x, bomb.tile_y)
            shot("bomb-floor")
            bomb:onClick(world.ui, "left")
            log(string.format("UI: picked up litter bomb #%d at step %d (fuse %d hours)", bomb.mp_id, session.step,
                bomb.mp_bomb.fuse))
          else
            log(string.format("UI: no litter bomb to pick up at step %d", session.step))
          end
        elseif a == "litterview" then
          -- A picture of the litter in this hospital (where most of it lies).
          local sx, sy, n = 0, 0, 0
          for _, e in ipairs(world.entities) do
            if e.object_type and e.object_type.id == "litter" and e.hospital == world.ui.hospital and e.tile_x then
              sx, sy, n = sx + e.tile_x, sy + e.tile_y, n + 1
            end
          end
          if n > 0 then
            look_at(math.floor(sx / n + 0.5), math.floor(sy / n + 0.5))
            shot("litter-" .. session.step)
          end
          log(string.format("UI: litter view at step %d: %d pieces", session.step, n))
        elseif a == "bombs" then
          -- The litter bombs, the litter in each hospital and whether this
          -- player's window to throw one is open.
          local parts, litter = {}, {}
          for _, e in ipairs(world.entities) do
            local b = e.mp_bomb
            if b and not b.gone then
              parts[#parts + 1] = string.format("#%d L%d in %d %s fuse %d", e.mp_id, b.level,
                  world:getHospitalIndex(e.hospital), e.tile_x and (e.tile_x .. "," .. e.tile_y) or "held", b.fuse)
            end
            if e.object_type and e.object_type.id == "litter" and e.hospital then
              local hi = world:getHospitalIndex(e.hospital)
              litter[hi] = (litter[hi] or 0) + 1
            end
          end
          local counts = {}
          for hi = 1, #world.hospitals do counts[#counts + 1] = tostring(litter[hi] or 0) end
          log(string.format("UI: bombs at step %d: %s; litter %s; window %s", session.step,
              #parts > 0 and table.concat(parts, ", ") or "none", table.concat(counts, "/"),
              tostring(world.ui:getWindow(UIMultiplayerLitterBomb) ~= nil)))
        elseif a == "shootrat" then
          -- Click the first attack rat in this hospital (shoot_rat command).
          local rat
          for _, e in ipairs(world.entities) do
            if not rat and e.mp_attack_rat and not e.shot and e.hospital == world.ui.hospital then rat = e end
          end
          if rat then
            rat:onClick(world.ui, "left")
            log(string.format("UI: shot rat #%d at step %d (reputation %d)", rat.mp_id, session.step,
                world.ui.hospital.reputation))
          else
            log("UI: no rat to shoot")
          end
        elseif a == "map" then
          -- A hospital's floor plan in the log (map:<hospital>): a letter per
          -- room (in the order they were built), "." corridor, "_" floor that
          -- cannot be built on, corridor objects (b bench, p plant, r
          -- radiator, d drinks, R reception, u bin, x extinguisher, "," litter,
          -- o others), " " outside.
          local hosp = world.hospitals[tonumber(entry.arg) or 1]
          local mw, mh = world.map.th:size()
          local x0, y0, x1, y1 = mw, mh, 1, 1
          for y = 1, mh do
            for x = 1, mw do
              if hosp:isInHospital(x, y) then
                x0, y0, x1, y1 = math.min(x0, x), math.min(y0, y), math.max(x1, x), math.max(y1, y)
              end
            end
          end
          local letters, ids = {}, {}
          for id, r in pairs(world.rooms) do if r.hospital == hosp then ids[#ids + 1] = id end end
          table.sort(ids)
          local legend = {}
          for i, id in ipairs(ids) do
            letters[id] = string.char(64 + ((i - 1) % 26) + 1)
            legend[#legend + 1] = letters[id] .. "=" .. world.rooms[id].room_info.id
          end
          log(string.format("UI: map of hospital %d at step %d (%d,%d): %s", hosp and world:getHospitalIndex(hosp) or 0,
              session.step, x0, y0, table.concat(legend, " ")))
          for y = y0, y1 do
            local row = {}
            for x = x0, x1 do
              local r = world:getRoom(x, y)
              local c = " "
              local marks = {litter = ",", bench = "b", plant = "p", radiator = "r", drinks_machine = "d",
                  reception_desk = "R", bin = "u", extinguisher = "x"}
              if r and letters[r.id] then c = letters[r.id]
              elseif hosp:isInHospital(x, y) then
                local obj = world:getObject(x, y)
                local flags = world.map.th:getCellFlags(x, y)
                if obj then c = marks[obj.object_type.id] or "o"
                elseif not flags.buildable then c = "_"
                else c = "." end
              end
              row[#row + 1] = c
            end
            log("MAP |" .. table.concat(row) .. "|")
          end
        elseif a == "assistant" then
          -- A job of the bots in this hospital switched as a click in the
          -- MULTIPLAYER menu's ASSISTANT list would: "<job>=<0 or 1>".
          local job, value = entry.arg:match("^(%w+)=(%d)$")
          local item
          for _, it in ipairs(lobby:_assistantMenu().items) do
            if it.title == _S.multiplayer_window["menu_assistant_" .. tostring(job)] then item = it end
          end
          if item then
            item.checked = value == "1"
            item.handler(item)
            log(string.format("UI: assistant job %s switched to %s at step %d", job, value, session.step))
          else
            log("UI: no assistant job " .. tostring(entry.arg))
          end
        elseif a == "buildwindow" then
          -- The build window on page <arg> (1 diagnosis .. 4 facilities), a
          -- picture, closed again.
          local page = tonumber(entry.arg) or 4
          local win = UIBuildRoom(world.ui)
          world.ui:addWindow(win)
          win:setCategory(page)
          shot("build-window-" .. page)
          if os.getenv("MP_SHOT_TIPS") then
            -- (The first line's count, and the build button's red number.)
            tip_shot("build-count-tip-" .. page, win.x + 272, win.y + 43)
            local bar = world.ui.bottom_panel
            tip_shot("build-button-tip", bar.x + 225, bar.y + 25)
          end
          win:close()
        elseif a == "deleteroomcmd" then
          -- "deleteroomcmd:gp": a room_delete command for this hospital's
          -- first room of that kind, as removing it sends one. (Refused
          -- unless it is being edited; a bot sharing the hospital notes it
          -- all the same: Bot:noteMateRemoval.)
          local kind, found = entry.arg or "gp", nil
          for _, rm in pairs(world.rooms) do
            if rm.hospital == world.ui.hospital and rm.room_info.id == kind and (not found or rm.id < found.id) then
              found = rm
            end
          end
          if found then
            TheApp.mp_session:issue({kind = "room_delete", room = found.id})
            log("UI: room_delete sent for " .. kind .. " #" .. found.id)
          else
            log("UI: no " .. kind .. " to delete")
          end
        elseif a == "assistantmenu" then
          -- A picture of the MULTIPLAYER menu with its ASSISTANT list open,
          -- as the mouse opens them (and of the build button's count).
          local bar = world.ui.menu_bar
          local s = TheApp.gfx:getUIScale()
          local top
          for _, m in ipairs(bar.menus) do
            if m.title == _S.multiplayer_window.menu_caption then top = m end
          end
          if top then
            bar:appear()
            bar:onMouseDown("left", (top.x + 10) * s, 8 * s)
            local menu = bar.active_menu
            local index
            -- (assistantmenu:team: the mouse on TEAM MATES' STAFF instead.)
            local wanted = entry.arg == "team" and _S.multiplayer_window.menu_team_staff or
                _S.multiplayer_window.menu_assistant
            for n, it in ipairs(menu and menu.items or {}) do
              if it.title == wanted then index = n end
            end
            if index then bar:onMouseMove((menu.x + 20) * s, (menu.y + index * 14 - 4) * s) end
            shot(entry.arg == "team" and "team-menu" or "assistant-menu", true)
            bar.open_menus, bar.active_menu = {}, false
            log(string.format("UI: %s menu shown (item %s)", entry.arg == "team" and "team" or "assistant",
                tostring(index)))
          else
            log("UI: no MULTIPLAYER menu")
          end
        elseif a == "flow" then
          -- How well patients get from room to room in each hospital
          -- (flow_metrics.lua: Argus's metrics, 2026-11-22).
          local Flow = assert(loadfile(source_dir .. "/scripts/multiplayer/flow_metrics.lua"))()
          for _, line in ipairs(Flow.lines(world)) do log(line) end
        elseif a == "hospitals" then
          -- Every hospital: open or not, balance, its rooms and staff (to
          -- see what a bot built), with the game date.
          local d = world:date()
          local parts = {}
          local avoid, af = 0, {}
          local mw, mh = world.map.th:size()
          for ty = 1, mh do
            for tx = 1, mw do
              world.map.th:getCellFlags(tx, ty, af)
              if af.avoidTile then avoid = avoid + 1 end
            end
          end
          parts[#parts + 1] = "avoid_tiles=" .. avoid
          for h, hosp in ipairs(world.hospitals) do
            local rooms, staff = {}, {}
            for _, r in pairs(world.rooms) do
              if r.hospital == hosp and r.is_active then rooms[#rooms + 1] = r.room_info.id end
            end
            table.sort(rooms)
            for _, s in ipairs(hosp.staff) do staff[s.humanoid_class] = (staff[s.humanoid_class] or 0) + 1 end
            local st = {}
            for k, v in pairs(staff) do st[#st + 1] = k .. "=" .. v end
            table.sort(st)
            local objects = 0
            for _, e in ipairs(world.entities) do
              if e.object_type and e.tile_x and hosp:isInHospital(e.tile_x, e.tile_y) and
                  not world:getRoom(e.tile_x, e.tile_y) then
                objects = objects + 1
              end
            end
            -- (What its bots may do: MultiplayerSession.ASSISTANT_JOBS.)
            local jobs = {}
            for _, job in ipairs(MultiplayerSession.ASSISTANT_JOBS or {}) do
              jobs[#jobs + 1] = job.name .. ":" .. (MultiplayerSession.assistantMay(world, hosp, job.name) and 1 or 0)
            end
            -- Patients queueing at its rooms' doors, patients in it, and its
            -- progress on the level's goals (the best win group: each goal's
            -- value/target, how many are met).
            local queued, longest = 0, 0
            for _, r in pairs(world.rooms) do
              local q = r.hospital == hosp and r.is_active and r.door and r.door.queue
              if q then
                local n = q:reportedSize()
                queued, longest = queued + n, math.max(longest, n)
              end
            end
            local ec, progress = world.endconditions, {}
            local met, total = 0, 0
            local group = ec and ec.win_goals and ec.win_goals[ec:_findBestWinGroup(hosp)]
            local criteria = {}
            for crit in pairs(group or {}) do criteria[#criteria + 1] = crit end
            table.sort(criteria)
            for _, crit in ipairs(criteria) do
              local goal = group[crit]
              local now = ec:getAttribute(hosp, crit) or 0
              local ok = (now - goal.win_value) * (goal.max_min == 1 and 1 or -1) >= 0
              total, met = total + 1, met + (ok and 1 or 0)
              progress[#progress + 1] = string.format("%s:%d/%d", crit, math.floor(now), goal.win_value)
            end
            local qt = probe_queue_times[h] or {served = 0, served_days = 0, max = 0, left = 0, left_days = 0}
            parts[#parts + 1] = string.format("[%d %s opened=%s balance=%d reputation=%d rooms=%s staff=%s corridor_objects=%d"
                .. " value=%d cured=%d deaths=%d visitors=%d loan=%d goals=%s assistant=%s"
                .. " patients=%d queued=%d longest_queue=%d goals_met=%d/%d progress=%s"
                .. " queue_served=%d queue_served_days=%.1f queue_max_days=%.1f queue_left=%d queue_left_days=%.1f]", h,
                tostring(hosp.name), tostring(hosp.opened or false), math.floor(hosp.balance), math.floor(hosp.reputation),
                table.concat(rooms, ","), table.concat(st, ","), objects, math.floor(hosp.value or 0),
                hosp.num_cured or 0, hosp.num_deaths or 0, hosp.num_visitors or 0, hosp.loan or 0,
                tostring(world.endconditions and world.endconditions:goalsMet(hosp) or false), table.concat(jobs, ","),
                #(hosp.patients or {}), queued, longest, met, total, table.concat(progress, ","),
                qt.served, qt.served_days, qt.max, qt.left, qt.left_days)
          end
          log(string.format("UI: hospitals at step %d (%s, month %d): %s", session.step, d:tostring(),
              d:monthOfGame(), table.concat(parts, " ")))
        elseif a == "rivals" then
          -- Competitive: which people and doors the mouse may point at (the
          -- hover test of the game UI): own ones, and not the rivals'.
          local ui, mine = world.ui, world.ui.hospital
          local own, own_hidden, rival, rival_shown, evil = 0, 0, 0, 0, "-"
          for _, e in ipairs(world.entities) do
            if class.is(e, Humanoid) and e.hospital and not e.going_home then
              local hidden = ui:_isRivals(e)
              if e.mp_saboteur and e.hospital == mine then
                evil = tostring(not hidden)
              elseif e.hospital == mine then
                own = own + 1
                if hidden then own_hidden = own_hidden + 1 end
              else
                rival = rival + 1
                if not hidden then rival_shown = rival_shown + 1 end
              end
            end
          end
          local doors, doors_shown = 0, 0
          for _, r in pairs(world.rooms) do
            if r.door and r.hospital ~= mine then
              doors = doors + 1
              if not ui:_isRivals(r.door) then doors_shown = doors_shown + 1 end
            end
          end
          -- Rivals' rooms being furnished: their floor is not blue here.
          local furnished, blue = 0, 0
          for _, f in pairs(world.mp_furnishing or {}) do
            if f.peer ~= session.peer_id then
              furnished = furnished + 1
              for ty = f.y, f.y + f.h - 1 do
                for tx = f.x, f.x + f.w - 1 do
                  if world.map.th:getCell(tx, ty, 4) ~= 0 then blue = blue + 1 end
                end
              end
            end
          end
          log(string.format("UI: rivals at step %d: own hidden %d of %d; rivals shown %d of %d; " ..
              "rival doors shown %d of %d; evil handyman shown %s; rival rooms being furnished %d, " ..
              "blue tiles %d", session.step, own_hidden, own, rival_shown, rival, doors_shown, doors, evil,
              furnished, blue))
        elseif a == "teams" then
          -- A race of two teams: every hospital's team, this player's, and
          -- whom the windows offer for trades and for dirty tricks.
          local parts, trade, tricks = {}, {}, {}
          for i = 1, world.mp_coop.players do
            local h = world.hospitals[i]
            parts[#parts + 1] = string.format("%d=%s:%s", i, h.name, tostring(world:mpTeam(h)))
          end
          for _, i in ipairs(UIMultiplayerChooseHospital.otherHospitals(world.ui)) do trade[#trade + 1] = i end
          local sab = UIMultiplayerSabotage(world.ui)
          local first = sab.target
          local t = first
          repeat
            if t then tricks[#tricks + 1] = world:getHospitalIndex(t) end
            t = t and sab:_nextTarget(t)
          until not t or t == first
          sab:close()
          log(string.format("UI: teams at step %d: me %d; %s; trade with %s; tricks on %s", session.step,
              world:getHospitalIndex(world.ui.hospital), table.concat(parts, " "), table.concat(trade, ","),
              table.concat(tricks, ",")))
        elseif a == "giveto" then
          -- giveto:<hospital>:<amount>: the give_money command itself, as a
          -- changed game would send it (no window offers a rival).
          local to, amount = entry.arg:match("^(%d+):(%d+)$")
          log(string.format("UI: giving $%s to hospital %s at step %d", amount, to, session.step))
          session:issue({kind = "give_money", to = tonumber(to), amount = tonumber(amount)})
        elseif a == "plotbuy" then
          -- plotbuy:plot:<n> buys that plot; plotbuy:any the cheapest plot that can be bought; plotbuy:near
          -- the cheapest one that touches a plot another hospital bought
          -- (so that it can be handed over to them); plotbuy:again the plot
          -- bought (and sold) last. Bought outright (the room has no auctions).
          local th, hospital = world.map.th, world.ui.hospital
          local me = hospital:getPlayerIndex()
          local best
          local named = tonumber((entry.arg or ""):match("^plot:(%d+)$"))
          if entry.arg == "again" then
            best = session.probe_plot
          elseif named then
            best = named
          else
            for plot = 1, th:getPlotCount() do
              if th:isParcelPurchasable(plot, me) then
                local near = false
                for q in pairs(MultiplayerSession.plotsTouching(world, plot)) do
                  local owner = th:getPlotOwner(q)
                  if owner ~= 0 and owner ~= me and not MultiplayerSession.isStartingPlot(world, q) then near = true end
                end
                if (entry.arg ~= "near" or near) and
                    (not best or world.map:getParcelPrice(plot) < world.map:getParcelPrice(best)) then
                  best = plot
                end
              end
            end
          end
          session.probe_plot = best
          log(string.format("UI: plotbuy plot %s price %s balance %d at step %d", tostring(best),
              best and world.map:getParcelPrice(best) or "-", hospital.balance, session.step))
          if best then session:issue({kind = "buy_plot", plot = best}) end
        elseif a == "plotmap" then
          -- Every plot: owner, price, which players may buy it, what it touches.
          local th = world.map.th
          local rows = {}
          for plot = 1, th:getPlotCount() do
            local who, touch = {}, {}
            for player = 1, th:getPlayerCount() do
              if th:isParcelPurchasable(plot, player) then who[#who + 1] = tostring(player) end
            end
            for q in pairs(MultiplayerSession.plotsTouching(world, plot)) do touch[#touch + 1] = q end
            table.sort(touch)
            rows[#rows + 1] = string.format("%d:o%d:$%d:b%s:t%s", plot, th:getPlotOwner(plot),
                world.map:getParcelPrice(plot), table.concat(who), table.concat(touch, ","))
          end
          log("UI: plotmap " .. table.concat(rows, " "))
        elseif a == "plotshot" then
          -- The town map with the buttons on this player's plots.
          local ui = world.ui
          local map = UITownMap(ui)
          ui:addWindow(map)
          local kinds = {}
          for _, b in ipairs(map:plotButtons()) do kinds[#kinds + 1] = b.plot .. ":" .. b.kind end
          log(string.format("UI: town map buttons at step %d: %s", session.step, table.concat(kinds, " ")))
          if map:plotButtons()[1] then
            -- (Pointing at the first one: it lights up and says what it does.)
            local s = TheApp.gfx:getUIScale()
            local b = map:plotButtons()[1]
            map:onMouseMove((b.x + 4) * s, (b.y + 4) * s, 0, 0)
          end
          shot("plots-townmap")
          map:close()
        elseif a == "plotsell" then
          -- plotsell: the sale through the town map (its X, the question,
          -- Yes); plotsell:force: the command itself, as a changed game
          -- would send it.
          local ui = world.ui
          local plot = session.probe_plot
          local before = ui.hospital.balance
          if entry.arg == "force" then
            log(string.format("UI: forcing the sale of plot %s at step %d", tostring(plot), session.step))
            session:issue({kind = "sell_plot", plot = plot})
          else
            local map = UITownMap(ui)
            ui:addWindow(map)
            local found
            for _, b in ipairs(map:plotButtons()) do
              if b.plot == plot and b.kind == "sell" then found = b end
            end
            log(string.format("UI: sell button of plot %s: %s", tostring(plot), tostring(found ~= nil)))
            if found then
              local s = TheApp.gfx:getUIScale()
              map:onMouseUp("left", (found.x + 4) * s, (found.y + 4) * s)
              local dialog
              for _, win in ipairs(ui.windows) do
                if class.is(win, UIConfirmDialog) then dialog = win end
              end
              log("UI: the question " .. (dialog and ("asked: " .. plain_text(dialog.text)) or "was not asked"))
              shot("plot-sell-question")
              if dialog then dialog:ok() end
              for _, win in ipairs(ui.windows) do
                if class.is(win, UIInformation) then
                  log("UI: message after the sale: " .. plain_text(win.text and win.text[1]))
                  shot("plot-sell-refused", true)
                end
              end
            end
            map:close()
          end
          log(string.format("UI: balance before the sale $%d", before))
        elseif a == "plotroom" then
          -- plotroom:<room>:<w>:<h>: that room on the plot (session.probe_plot),
          -- through the room editor, where all its tiles are free floor of
          -- the plot with nothing on them.
          local id, rw, rh = entry.arg:match("^([%w_]+):(%d+):(%d+)$")
          rw, rh = tonumber(rw), tonumber(rh)
          local th, flags = world.map.th, {}
          local plot = session.probe_plot
          local tiles = MultiplayerSession.plotTiles(th, plot)
          local at
          for k = 1, #tiles, 2 do
            local x, y = tiles[k], tiles[k + 1]
            local fits = true
            for dy = 0, rh - 1 do
              for dx = 0, rw - 1 do
                th:getCellFlags(x + dx, y + dy, flags)
                if not (flags.parcelId == plot and flags.buildable and flags.passable and flags.hospital and
                    (flags.roomId or 0) == 0) or world:getObject(x + dx, y + dy) then
                  fits = false
                end
              end
            end
            if fits and (not at or y < at[2] or (y == at[2] and x < at[1])) then at = {x, y} end
          end
          log(string.format("UI: %s on plot %s at %s,%s, step %d", id, tostring(plot), tostring(at and at[1]),
              tostring(at and at[2]), session.step))
          if not at then
            -- (Where the plot's free floor is, to see why nothing fits.)
            local free = {}
            for k = 1, #tiles, 2 do
              local x, y = tiles[k], tiles[k + 1]
              th:getCellFlags(x, y, flags)
              if flags.buildable and flags.passable and flags.hospital and (flags.roomId or 0) == 0 and
                  not world:getObject(x, y) then
                free[#free + 1] = x .. "," .. y
              end
            end
            log(string.format("UI: free floor of plot %s (%d tiles of %d): %s", tostring(plot), #free, #tiles / 2,
                table.concat(free, " ")))
          end
          if at then builder.ui_room(world, desk_x, desk_y, id, rw, rh, false, log, at) end
        elseif a == "plotrooms" then
          -- The rooms on the plot now (all of them, any hospital's).
          local list = {}
          for _, r in ipairs(MultiplayerSession.plotRooms(world, session.probe_plot)) do
            list[#list + 1] = string.format("%s#%d:%s%s", r.room_info.id, r.id,
                r.is_active and "open" or "closed", next(r.humanoids) and "+people" or "")
          end
          log(string.format("UI: rooms on plot %s at step %d: %s", tostring(session.probe_plot), session.step,
              #list > 0 and table.concat(list, " ") or "none"))
        elseif a == "plotbench" then
          -- A bench on the plot: the free tile nearest its middle, with no
          -- object within two tiles (the entrance's doors).
          local th = world.map.th
          local plot = session.probe_plot
          local tiles = MultiplayerSession.plotTiles(th, plot)
          local flags = {}
          local sx, sy = 0, 0
          for k = 1, #tiles, 2 do sx, sy = sx + tiles[k], sy + tiles[k + 1] end
          sx, sy = sx / (#tiles / 2), sy / (#tiles / 2)
          local best_d
          for k = 1, #tiles, 2 do
            local x, y = tiles[k], tiles[k + 1]
            th:getCellFlags(x, y, flags)
            local clear = flags.buildable and flags.passable and flags.hospital
            for dx = -2, 2 do
              for dy = -2, 2 do
                if world:getObject(x + dx, y + dy) then clear = false end
              end
            end
            local d = (x - sx) ^ 2 + (y - sy) ^ 2
            if clear and (not best_d or d < best_d) then
              session.probe_bench, best_d = {x, y}, d
            end
          end
          local at = session.probe_bench
          log(string.format("UI: bench on plot %s at %s,%s, step %d", tostring(plot), tostring(at and at[1]),
              tostring(at and at[2]), session.step))
          if at then
            session:issue({kind = "place_object", object = "bench", x = at[1], y = at[2], orientation = "north"})
          end
        elseif a == "plotclear" then
          -- Sell that bench again.
          local at = session.probe_bench
          local bench = at and world:getObject(at[1], at[2], "bench")
          log(string.format("UI: selling the bench %s at step %d", tostring(bench and bench.mp_id), session.step))
          if bench then session:issue({kind = "sell_object", object = bench.mp_id}) end
          session.probe_bench = nil
        elseif a == "plotgive" then
          -- plotgive:<hospital>:<price>: through the town map's arrow and
          -- the window it opens.
          local ui = world.ui
          local to, price = entry.arg:match("^(%d+):(%d+)$")
          local plot = session.probe_plot
          local map = UITownMap(ui)
          ui:addWindow(map)
          local found
          for _, b in ipairs(map:plotButtons()) do
            if b.plot == plot and b.kind == "give" then found = b end
          end
          log(string.format("UI: give button of plot %s: %s", tostring(plot), tostring(found ~= nil)))
          if found then
            local s = TheApp.gfx:getUIScale()
            map:onMouseUp("left", (found.x + 4) * s, (found.y + 4) * s)
          end
          local window = ui:getWindow(UIMultiplayerGivePlot)
          if window then
            for k, ally in ipairs(window.allies) do
              if world:getHospitalIndex(ally) == tonumber(to) then window:selectAlly(k, true) end
            end
            window:setPrice(tonumber(price))
            shot("plot-give-window-" .. session.step)
            log(string.format("UI: giving plot %s to hospital %s for $%d at step %d", tostring(plot), to,
                window.price, session.step))
            window:give()
          else
            log("UI: no window to give the plot")
          end
          map:close()
        elseif a == "answerplot" then
          -- answerplot:accept / answerplot:decline: the fax with a plot offer.
          local icon
          for _, candidate in ipairs(world.ui.bottom_panel:allMessageIcons()) do
            local offer = type(candidate.message) == "table" and candidate.message.mp_offer
            if not icon and offer and offer.kind == "plot" and candidate.hospital == world.ui.hospital then
              icon = candidate
            end
          end
          if icon then
            if not icon.fax then icon:openMessage() end
            shot("plot-offer-fax-" .. session.step)
            local offer = icon.message.mp_offer
            log(string.format("UI: %s the offer of plot %s for $%d at step %d", entry.arg, tostring(offer.plot),
                offer.price or 0, session.step))
            session.probe_plot = offer.plot
            icon.fax:buttonChoice(entry.arg == "accept" and 1 or 2)
          else
            log("UI: no plot offer to answer")
          end
        elseif a == "plotstate" then
          local th, hospital = world.map.th, world.ui.hospital
          local plot = session.probe_plot
          local paid = world.mp_plot_paid and world.mp_plot_paid[plot]
          log(string.format("UI: plotstate at step %d: plot %s owner %d, paid %s, balance %d, loan %d, owned %s",
              session.step, tostring(plot), th:getPlotOwner(plot or 0), tostring(paid), hospital.balance,
              hospital.loan or 0, table.concat(hospital.ownedPlots, ",")))
          if plot then
            local why = MultiplayerSession.plotNotEmpty(world, plot)
            local found, flags = {}, {}
            local tiles = MultiplayerSession.plotTiles(th, plot)
            for k = 1, #tiles, 2 do
              th:getCellFlags(tiles[k], tiles[k + 1], flags)
              for _, o in ipairs(world:getObjects(tiles[k], tiles[k + 1]) or {}) do
                found[#found + 1] = string.format("%s@%d,%d", o.object_type.id, tiles[k], tiles[k + 1])
              end
              if (flags.roomId or 0) ~= 0 then found[#found + 1] = "room" .. flags.roomId end
            end
            log(string.format("UI: plot %d: %d tiles, not empty: %s; found %s", plot, #tiles / 2, tostring(why),
                table.concat(found, " ")))
          end
        elseif a == "giverep" then
          -- giverep:<points>: through the trade window.
          local trade = UIMultiplayerTrade(world.ui)
          world.ui:addWindow(trade)
          shot("trade-reputation")
          trade:setReputation(tonumber(entry.arg))
          log(string.format("UI: vouching %d points for %s at step %d", trade.reputation, trade.target.name,
              session.step))
          trade:sendReputation()
          trade:close()
        elseif a == "repstate" then
          local parts = {}
          for k, h in ipairs(world.hospitals) do parts[#parts + 1] = k .. ":" .. math.floor(h.reputation) end
          log(string.format("UI: reputation at step %d: %s", session.step, table.concat(parts, " ")))
        elseif a == "teamview" then
          -- What the mouse may point at: a team mate's people, and not the
          -- other team's.
          local ui, mine = world.ui, world.ui.hospital
          local mate, mate_shown, other, other_shown = 0, 0, 0, 0
          for _, e in ipairs(world.entities) do
            if class.is(e, Humanoid) and e.hospital and e.hospital ~= mine and not e.going_home and
                not e.mp_saboteur then
              local shown = not ui:_isRivals(e)
              if world:mpRivals(e.hospital, mine) then
                other = other + 1
                if shown then other_shown = other_shown + 1 end
              else
                mate = mate + 1
                if shown then mate_shown = mate_shown + 1 end
              end
            end
          end
          log(string.format("UI: teamview at step %d: team mates' people shown %d of %d; other team's shown %d of %d",
              session.step, mate_shown, mate, other_shown, other))
        elseif a == "level" then
          -- What the level has: diseases, rooms there at the start, rooms
          -- that come later (research or automatic), and the goals.
          local hosp = world.ui.hospital
          local now, later = {}, {}
          for id, disc in pairs(hosp.room_discoveries) do
            if disc.is_discovered then now[#now + 1] = id else later[#later + 1] = id end
          end
          table.sort(now)
          table.sort(later)
          local goals = {}
          for _, group in pairs(world.endconditions.win_goals) do
            for crit, goal in pairs(group) do goals[#goals + 1] = crit .. "=" .. tostring(goal.win_value) end
          end
          table.sort(goals)
          log(string.format("UI: level at step %d: level %s; diseases %d; balance %d; rooms now: %s; later: %s; goals: %s",
              session.step, tostring(world.map.level_config.mp_level), #world.available_diseases,
              math.floor(hosp.balance), table.concat(now, ","), table.concat(later, ","), table.concat(goals, " ")))
        elseif a == "race" then
          -- Competitive: each hospital's place, and whether the race is over.
          local parts = {}
          for h = 1, (world.mp_coop and world.mp_coop.players or 1) do
            local hosp = world.hospitals[h]
            -- (* reached the goals, in a race of two teams still playing)
            parts[#parts + 1] = string.format("%d=%s%s%s", h, tostring(hosp.mp_place or "-"),
                hosp.mp_place_how and ("(" .. hosp.mp_place_how .. ")") or "", hosp.mp_goals_reached and "*" or "")
          end
          local staff = {}
          for _, s in ipairs(world.ui.hospital.staff) do staff[#staff + 1] = s.humanoid_class end
          table.sort(staff)
          log(string.format("UI: race at step %d: %s; over: %s; my staff: %s; reputation %d", session.step,
              table.concat(parts, " "), tostring(world.mp_race_over or false), table.concat(staff, ","),
              world.ui.hospital.reputation))
        elseif a == "discover" then
          -- Test command: the room becomes available (as research would).
          session:issue({kind = "probe_discover", room = entry.arg})
        elseif a == "losteditor" or a == "reopen" then
          -- losteditor: this player's room editor closes without a command
          -- (as something else could close it); reopen: the edit room tool
          -- and a click on that room open it again.
          local own_entry
          for _, e in pairs(world.mp_furnishing or {}) do
            if e.peer == session.peer_id then own_entry = e end
          end
          local builder2 = corsixth.require("mp_room_builder")
          if not own_entry then
            log("UI: no room editor of this player")
          elseif a == "losteditor" then
            builder2.hide(world, own_entry)
            log(string.format("UI: the editor of %s#%d closed at step %d", own_entry.dlg.room.room_info.id,
                own_entry.dlg.room.id, session.step))
          else
            local rm = own_entry.dlg.room
            world.ui:setEditRoom(true)
            builder.mouse_click(world.ui, rm.x + 1, rm.y + 1)
            log(string.format("UI: reopened the editor of %s#%d at step %d: shown %s", rm.room_info.id, rm.id,
                session.step, tostring(world.ui.edit_room == own_entry.dlg)))
          end
        elseif a == "openshop" then
          -- The corridor shop window (buying a drinks machine), left open.
          world.ui:addWindow(UIFurnishCorridor(world.ui))
          log(string.format("UI: opened the corridor shop at step %d", session.step))
        elseif a == "holdobject" then
          -- holdobject:<object>:<x>:<y> bought in the corridor shop and held
          -- (not placed) with its preview at that tile, as while choosing a spot.
          local id, hx, hy = entry.arg:match("^([%w_]+):(%d+):(%d+)$")
          local place = UIPlaceObjects(world.ui, {{object = TheApp.objects[id], qty = 1}})
          world.ui:addWindow(place)
          place:setBlueprintCell(tonumber(hx), tonumber(hy))
          log(string.format("UI: holding a %s at %s,%s at step %d", id, hx, hy, session.step))
        elseif a == "monkey" then
          -- monkey:<clicks>:<seed> random left and right clicks anywhere.
          local n, seed = entry.arg:match("^(%d+):?(%d*)$")
          monkey = {total = tonumber(n) or 500, n = 0, state = tonumber(seed) or 1}
          log(string.format("UI: monkey starts (%d clicks, seed %s) at step %d", monkey.total, tostring(seed), session.step))
        elseif a == "holdpause" then
          -- A window that pauses this game (a question, like a fax would),
          -- left open for <arg> seconds: the other players wait.
          local win = UIConfirmDialog(world.ui, true, "Probe: a question", function() end)
          world.ui:addWindow(win)
          holding = {win = win, until_time = socket.gettime() + (tonumber(entry.arg) or 3)}
          log(string.format("UI: opened a question at step %d", session.step))
        elseif a == "freeze" then
          -- This game stops for <arg> seconds (a slow computer): the others wait.
          log(string.format("UI: freezing for %s s at step %d", entry.arg, session.step))
          socket.sleep(tonumber(entry.arg) or 3)
          log(string.format("UI: going on at step %d", session.step))
        elseif a == "inputerror" then
          -- An error in the mouse movement handler, as the game reports it
          -- (App:errorHandler): in multiplayer the handler stays connected.
          local had_handler = TheApp.eventHandlers.motion ~= nil
          TheApp:errorHandler("motion", "probe: an error in the motion handler")
          log(string.format("UI: motion handler after an error at step %d: %s (before %s)", session.step,
              TheApp.eventHandlers.motion ~= nil and "connected" or "disconnected", tostring(had_handler)))
        elseif a == "breakroom" then
          -- The next patient entering the first <arg> room makes its code fail
          -- once, in every game (test command probe_breakroom).
          log(string.format("UI: breaking the next patient's entry into a %s at step %d", entry.arg, session.step))
          session:issue({kind = "probe_breakroom", room = entry.arg})
        elseif a == "breakstaff" then
          -- A broken tick for the first member of staff of a class, in every
          -- game (test command probe_break): the game sets them aside alike.
          log(string.format("UI: breaking the tick of the first %s at step %d", entry.arg, session.step))
          session:issue({kind = "probe_break", class = entry.arg})
        elseif a == "ticks" then
          for _, st in ipairs(world.ui.hospital.staff) do
            if st.humanoid_class == entry.arg then
              log(string.format("UI: %s #%s ticks %s at step %d", entry.arg, tostring(st.mp_id), tostring(st.ticks), session.step))
            end
          end
        elseif a == "roomdump" then
          -- Every room of a type (entry.arg): its objects, and what a member
          -- of staff at the desk would find (findObjectNear, as gp.lua does).
          for _, rm in pairs(world.rooms) do
            if rm.room_info.id == entry.arg then
              local objs = {}
              for o in pairs(rm.objects) do
                objs[#objs + 1] = string.format("%s@%d,%d/%s", o.object_type.id, o.tile_x or -1, o.tile_y or -1,
                    tostring(o.direction))
              end
              table.sort(objs)
              local staff = rm:getStaffMember()
              local found = "-"
              for o in pairs(rm.objects) do
                if o.object_type.id == "cabinet" and staff then
                  local orient = o.object_type.orientations[o.direction]
                  local ux, uy = o.tile_x, o.tile_y
                  for _, t in ipairs(orient.footprint) do
                    if t.only_passable then ux, uy = o.tile_x + t[1], o.tile_y + t[2] end
                  end
                  local d = world:getPathDistance(staff.tile_x, staff.tile_y, ux, uy)
                  log(string.format("UI: cabinet use tile %d,%d, path from the doctor: %s; tiles: %s", ux, uy,
                      tostring(d), (function()
                        local t = {}
                        for yy = rm.y, rm.y + rm.height - 1 do
                          local row = {}
                          for xx = rm.x, rm.x + rm.width - 1 do
                            local f = world.map.th:getCellFlags(xx, yy)
                            row[#row + 1] = (f.passable and "." or "#") .. (f.travelNorth and "" or "^")
                          end
                          t[#t + 1] = table.concat(row, "")
                        end
                        return table.concat(t, " | ")
                      end)()))
                end
              end
              local ex, ey = rm:getEntranceXY(true)
              log(string.format("UI: door %d,%d %s, entrance inside %d,%d", rm.door.tile_x, rm.door.tile_y,
                  tostring(rm.door.direction), ex, ey))
              for o in pairs(rm.objects) do
                local orient = o.object_type.orientations[o.direction]
                if orient and o ~= rm.door then
                  local fp = {}
                  for _, t in ipairs(orient.footprint) do
                    fp[#fp + 1] = string.format("%d,%d%s%s%s", o.tile_x + t[1], o.tile_y + t[2],
                        t.only_passable and "p" or "", t.complete_cell and "c" or "", t.only_side and "s" or "")
                  end
                  local up = orient.use_position
                  local ux, uy = up and type(up) == "table" and o.tile_x + up[1], up and type(up) == "table" and o.tile_y + up[2]
                  log(string.format("UI: %s at %d,%d %s: footprint %s; use %s,%s; path from entrance %s",
                      o.object_type.id, o.tile_x, o.tile_y, o.direction, table.concat(fp, " "), tostring(ux), tostring(uy),
                      ux and tostring(world:getPathDistance(ex, ey, ux, uy)) or "-"))
                end
              end
              if staff then
                local obj, ox, oy = world:findObjectNear(staff, "cabinet")
                found = obj and string.format("cabinet use tile %d,%d", ox, oy) or "NO CABINET FOUND"
              end
              log(string.format("UI: room %s#%d at %d,%d %dx%d built %s active %s: %s; staff %s at %s,%s ticks %s; %s",
                  entry.arg, rm.id, rm.x, rm.y, rm.width, rm.height, tostring(rm.built), tostring(rm.is_active),
                  table.concat(objs, " "), staff and tostring(staff.mp_id) or "-", staff and tostring(staff.tile_x) or "-",
                  staff and tostring(staff.tile_y) or "-", staff and tostring(staff.ticks) or "-", found))
            end
          end
          for _, st in ipairs(world.ui.hospital.staff) do
            if st.ticks == false then
              log(string.format("UI: frozen %s #%s at %d,%d", st.humanoid_class, tostring(st.mp_id), st.tile_x or -1, st.tile_y or -1))
            end
          end
        elseif a == "buyplot" and entry.arg:match("^%d+$") then
          -- buyplot:<n>: ask for plot n (logs who may buy it, and its side).
          local th, hospital = world.map.th, world.ui.hospital
          local plot = tonumber(entry.arg)
          local may = {}
          for index, h in ipairs(world.hospitals) do
            if th:isParcelPurchasable(plot, h:getPlayerIndex()) then may[#may + 1] = index end
          end
          log(string.format("UI: buying plot %d for hospital %d at step %d: $%d, %d tiles, side %s, may buy: %s",
              plot, world:getHospitalIndex(hospital), session.step, world.map:getParcelPrice(plot),
              th:getParcelTileCount(plot), tostring(world.mp_coop and MultiplayerSession.plotSide(world, plot)),
              table.concat(may, ",")))
          TheApp.mp_session:issue({kind = "buy_plot", plot = plot})
        elseif a == "plotowner" and entry.arg:match("^%d+,%d+,%d+$") then
          -- plotowner:<plot>,<x>,<y>: log the plot's owner and the walls on tile x, y.
          local plot, x, y = entry.arg:match("^(%d+),(%d+),(%d+)$")
          local th = world.map.th
          local floor, north, west = th:getCell(tonumber(x), tonumber(y))
          log(string.format("UI: plot %s owner %d at step %d; tile %s,%s: floor %s, north wall %s, west wall %s, %s",
              plot, th:getPlotOwner(tonumber(plot)), session.step, x, y, tostring(floor), tostring(north),
              tostring(west), th:getCellFlags(tonumber(x), tonumber(y)).passable and "walkable" or "not walkable"))
        elseif a == "buyplot" then
          -- Town map: buy the plot this hospital can buy that has the most
          -- objects waiting on it (entrance doors), as a click there does.
          -- buyplot:other tries one on another player's side (an auction);
          -- buyplot:plain one that goes to no auction.
          local th, hospital = world.map.th, world.ui.hospital
          local me = world:getHospitalIndex(hospital)
          local best, best_n
          local peek = {}
          for plot = 1, th:getPlotCount() do
            local side = world.mp_coop and MultiplayerSession.plotSide(world, plot)
            local wanted = not side or (entry.arg == "other") == (side ~= me)
            if entry.arg == "plain" then
              local bidders = MultiplayerSession.auctionBidders(world, plot, hospital, peek)
              wanted = bidders ~= nil and #bidders == 1
            end
            if wanted and th:isParcelPurchasable(plot, hospital:getPlayerIndex()) then
              local n = 0
              for _, p2 in pairs(world.delayed_map_objects or {}) do
                if p2 == plot then n = n + 1 end
              end
              if not best or n > best_n then best, best_n = plot, n end
            end
          end
          if best then
            log(string.format("UI: buying plot %d ($%d, %d objects waiting on it) at step %d", best,
                world.map:getParcelPrice(best), best_n, session.step))
            TheApp.mp_session:issue({kind = "buy_plot", plot = best})
          else
            log("UI: no plot to buy")
          end
        elseif a == "holduser" then
          -- Pick up (right-click) a member of staff who is using an object
          -- (a doctor at a desk), log whether they and the object are seen,
          -- and cancel the move <arg> steps later (see "holdcheck").
          local st
          for _, s2 in ipairs(world.ui.hospital.staff) do
            if not st and s2.user_of and s2.tile_x and not s2.fired then st = s2 end
          end
          if not st then
            log("UI: nobody is using an object at step " .. session.step)
          else
            st:onClick(world.ui, "right")
            local obj = st.user_of
            held_user = {staff = st, object = obj, until_step = session.step + (tonumber(entry.arg) or 20)}
            log(string.format("UI: holding %s using %s at step %d: person seen %s, object seen %s",
                st.humanoid_class, obj.object_type.id, session.step, tostring(st.th:isVisible()),
                tostring(obj.th:isVisible())))
          end
        elseif a == "movestaff" or a == "whereis" then
          -- movestaff: right-click the first member of staff of that class,
          -- then click a free tile in one of this hospital's rooms (as a
          -- person does); "Doctor:research": the first one not in a room of
          -- that kind yet, into one; "Doctor:training:consultant": only one
          -- with that skill (consultant, junior, surgeon ...). whereis: log
          -- where they are and in which room.
          local want_class, want_room, want_skill = entry.arg:match("^(%a+):?([%w_]*):?(%a*)$")
          local function skilled(s2)
            local v = want_skill == "" or s2.profile["is_" .. want_skill]
            return v ~= nil and v ~= 0 and v ~= false
          end
          local st
          for _, s2 in ipairs(world.ui.hospital.staff) do
            local r2 = s2.tile_x and s2:getRoom()
            if not st and s2.humanoid_class == want_class and not s2.fired and s2.tile_x and skilled(s2) and
                (want_room == "" or not (r2 and r2.room_info.id == want_room)) then st = s2 end
          end
          if not st then
            log("UI: no " .. entry.arg .. " to move")
          elseif a == "whereis" then
            local in_room = st:getRoom()
            log(string.format("UI: %s #%s at step %d is at %d,%d in %s, visible %s", entry.arg, tostring(st.mp_id),
                session.step, st.tile_x, st.tile_y, in_room and (in_room.room_info.id .. "#" .. in_room.id) or "the_corridor",
                tostring(st.th:isVisible())))
          else
            builder.mouse_click(world.ui, st.tile_x, st.tile_y, "right")
            local win = world.ui:getWindow(UIPlaceStaff)
            if not win then
              -- (A walking sprite is not always on its tile: click them directly.
              -- A right click on an object there picks it up: put it back, as
              -- undo does; closed otherwise, it is sold.)
              local picked = world.ui:getWindow(UIPlaceObjects)
              if picked then picked:close(true) end
              log("UI: the right click missed the " .. entry.arg .. "; clicking them directly" ..
                  (picked and " (an object picked up instead was put back)" or ""))
              st:onClick(world.ui, "right")
              win = world.ui:getWindow(UIPlaceStaff)
            end
            local dest
            -- (A room this member of staff works in first: a doctor dropped
            -- into the pharmacy walks out again.)
            local rooms = {}
            for _, rm in pairs(world.rooms) do
              local works = rm.room_info.required_staff and rm.room_info.required_staff[st.humanoid_class]
              table.insert(rooms, works and 1 or #rooms + 1, rm)
            end
            for _, rm in ipairs(rooms) do
              if not dest and rm.hospital == world.ui.hospital and rm.built and not rm.crashed and
                  rm ~= st:getRoom() and (want_room == "" or rm.room_info.id == want_room) then
                for ty = rm.y + 1, rm.y + rm.height - 2 do
                  for tx = rm.x + 1, rm.x + rm.width - 2 do
                    if not dest and win then
                      win.tile_x, win.tile_y = tx, ty
                      if win:_isValidStaffPlacement() and not world:getObject(tx, ty) then
                        dest = {tx, ty, rm}
                      end
                    end
                  end
                end
              end
            end
            if not (win and dest) then
              log("UI: nowhere to move the " .. entry.arg)
              if win then win:close() end
            else
              log(string.format("UI: moving %s #%s from %d,%d to %d,%d in %s#%d (picked up: hidden %s)", entry.arg,
                  tostring(st.mp_id), st.tile_x, st.tile_y, dest[1], dest[2], dest[3].room_info.id, dest[3].id,
                  tostring(not st.th:isVisible())))
              -- A click there in the placement window (as hiring does).
              builder.click_tile(world.ui, win, "left", dest[1], dest[2])
              if world.ui:getWindow(UIPlaceStaff) then log("UI: the placement window did not take the click") end
            end
          end
        elseif a == "tire" then
          -- Test only: this hospital's staff of class <arg> become tired (a
          -- command, so in every game alike).
          local tclass, stuck = entry.arg:match("^(%a+):?(%a*)$")
          session:issue({kind = "probe_tire", class = tclass, fatigue = 0.95, stuck = stuck == "stuck" and 1 or 0})
          log(string.format("UI: tired %s at step %d", entry.arg, session.step))
        elseif a == "intruders" then
          -- Patients of this hospital inside a room before passing
          -- reception (CorsixTH issue 3611), and where the desks are.
          local n, where = 0, {}
          for _, e in ipairs(world.entities) do
            local r2 = class.is(e, Patient) and e.hospital == world.ui.hospital and e.tile_x and e:getRoom()
            if r2 and not e.has_passed_reception then
              n = n + 1
              where[#where + 1] = r2.room_info.id
            end
          end
          local desks = {}
          for _, d in ipairs(world.ui.hospital:getReceptionDesks()) do desks[#desks + 1] = d.tile_x .. "," .. d.tile_y end
          log(string.format("UI: patients in rooms before reception at step %d: %d %s; desks %s", session.step, n,
              table.concat(where, ","), table.concat(desks, " ")))
        elseif a == "stafflog" then
          -- Where this hospital's staff of class <arg> are, how tired, and
          -- their staff room flags.
          for _, s2 in ipairs(world.ui.hospital.staff) do
            if s2.humanoid_class == entry.arg and not s2.fired then
              local r2 = s2.tile_x and s2:getRoom()
              local act = s2:getCurrentAction()
              log(string.format("UI: staff %s #%s at step %d in %s, fatigue %.2f, action %s, needed %s going %s waiting %s",
                  entry.arg, tostring(s2.mp_id), session.step, r2 and r2.room_info.id or "the_corridor",
                  s2:getAttribute("fatigue") or -1, act and act.name or "-", tostring(s2.staffroom_needed),
                  tostring(s2.going_to_staffroom), tostring(s2.waiting_for_staffroom)))
            end
          end
        elseif a == "players" then
          -- MULTIPLAYER > PLAYERS: open the window and log its rows.
          local win = UIMultiplayerPlayers(world.ui)
          world.ui:addWindow(win)
          local parts = {}
          local function text(v) return (tostring(v):gsub("^<LocalisedString> Current value:", "")) end
          for _, r in ipairs(UIMultiplayerPlayers.rows(lobby, session, world)) do
            parts[#parts + 1] = table.concat({text(r.name), text(r.hospital), text(r.ping), text(r.status),
                text(r.value), text(r.goals)}, "|")
          end
          log(string.format("UI: players at step %d: %s", session.step, table.concat(parts, "; ")))
          if entry.arg == "shot" then shot("players") end
          if entry.arg == "click" then
            -- A click on the second row's name: the view goes to that
            -- hospital's camera tile and the window closes.
            local click_from = {world.ui.screen_offset_x, world.ui.screen_offset_y}
            win:lookAt(2)
            local h2 = win.row_hospitals[2]
            log(string.format("UI: players click at step %d: %s, view moved %s, window closed %s",
                session.step, h2 and h2.name or "-",
                tostring(click_from[1] ~= world.ui.screen_offset_x or click_from[2] ~= world.ui.screen_offset_y),
                tostring(not world.ui:getWindow(UIMultiplayerPlayers))))
          elseif entry.arg ~= "keep" then -- (keep: open, for a later shot:<name>)
            win:close()
          end
        elseif a == "nexthospital" then
          -- The next hospital key, as many times as the argument says.
          local chat = assert(world.ui:getWindow(UIMultiplayerChat), "no chat window")
          local seen = {}
          for _ = 1, tonumber(entry.arg) or 1 do
            chat:nextHospital()
            seen[#seen + 1] = tostring(chat.looked_at)
          end
          log(string.format("UI: next hospital at step %d: %s", session.step, table.concat(seen, ",")))
        elseif a == "overlay" then
          -- Blue marks left on the map's overlay layer (4) outside any room
          -- being edited: value, tile, room id there.
          local th = world.map.th
          local mw, mh = th:size()
          local marks = {}
          for y = 1, mh do
            for x = 1, mw do
              local v = th:getCell(x, y, 4)
              if v ~= 0 then
                marks[#marks + 1] = string.format("%d@%d,%d(room %d)", v, x, y, th:getCellFlags(x, y).roomId or 0)
              end
            end
          end
          log(string.format("UI: overlay at step %d: %d marks %s", session.step, #marks,
              table.concat(marks, " ", 1, math.min(#marks, 40))))
        elseif a == "mpmenu" then
          -- The MULTIPLAYER menu's items (Assistant only while a bot plays
          -- this hospital too: MultiplayerLobby:_showAssistantMenu).
          local titles = {}
          for _, m in ipairs(world.ui.menu_bar and world.ui.menu_bar.menus or {}) do
            if plain_text(m.title) == plain_text(_S.multiplayer_window.menu_caption) then
              for _, item in ipairs(m.menu.items) do titles[#titles + 1] = plain_text(item.title) end
            end
          end
          log(string.format("UI: multiplayer menu at step %d: %s", session.step, table.concat(titles, " | ")))
        elseif a == "uistate" then
          -- What decides whether clicks on the map reach people and objects.
          local ui = world.ui
          local names = {}
          for _, win in ipairs(ui.windows or {}) do
            names[#names + 1] = (class.type and class.type(win)) or tostring(win.modal_class or "window")
          end
          local hit = ui.do_world_hit_test
          log(string.format("UI: state at step %d: world hit test %s, edit_room %s, %d windows (%s), "
              .. "user actions %s, staff %d", session.step,
              hit == true and "on" or (hit and ("room #" .. tostring(hit.id)) or "off"),
              tostring(ui.edit_room), #(ui.windows or {}), table.concat(names, ","),
              tostring(world.user_actions_allowed), #ui.hospital.staff))
          for _, st in ipairs(ui.hospital.staff) do
            local ok, entity = pcall(function()
              local sx, sy = TheApp.map:WorldToScreen(st.tile_x, st.tile_y)
              return TheApp.map.th:hitTestObjects(math.floor(sx), math.floor(sy) - 10)
            end)
            log(string.format("UI:   %s at %s,%s fired=%s transit=%s hit=%s", st.humanoid_class,
                tostring(st.tile_x), tostring(st.tile_y), tostring(st.fired),
                tostring(st.mp_in_transit ~= nil), ok and tostring(entity and entity.humanoid_class) or "error"))
          end
        elseif a == "clickstaff" then
          -- Left-click every member of staff of this hospital and everybody
          -- walking over from it, like the player would (errors are logged).
          local list = {}
          for _, st in ipairs(world.ui.hospital.staff) do list[#list + 1] = st end
          for _, st in ipairs(world.mp_transfers or {}) do list[#list + 1] = st end
          for _, st in ipairs(list) do
            local ok, err = pcall(st.onClick, st, world.ui, "left")
            log(string.format("UI: clicked %s (transit %s): %s", st.humanoid_class,
                tostring(st.mp_in_transit ~= nil), ok and "ok" or ("ERROR " .. tostring(err))))
            local win = world.ui:getWindow(UIStaff)
            if win then win:close() end
          end
        elseif a == "staleui" then
          -- Leave the UI pointing at a room editor that is not open (as a
          -- player's game once did before saving): clicks limited to one room.
          log("UI: left a stale room editor in the UI at step " .. session.step)
          world.ui.edit_room = {stale = true}
          world.ui:setWorldHitTest({id = -1})
        elseif a == "uierror" then
          -- An error in the screen's own tick (as the announcer once had
          -- without a sound file): this game must carry on and say so.
          log("UI: an error in the screen tick at step " .. session.step)
          local ui = world.ui
          ui.onTick = function() ui.onTick = nil; error("probe: an error in the screen tick") end
        elseif a == "mpsave" then
          -- File > Save: every player's game saves at the same hour.
          log("UI: File > Save at step " .. session.step)
          MultiplayerSession.saveTogether()
        elseif a == "mpsavebox" then
          -- File > Save as a player does it: the box for the save's name (the
          -- level's name to start with), the name typed over it
          -- (mpsavebox:<name>), then Save.
          MultiplayerSession.openSave(world.ui)
          local box = world.ui:getWindow(UIMultiplayerSave)
          log("UI: save box at step " .. session.step .. " with '" .. tostring(box and box.name_box.text) .. "'")
          shot("savebox", true)
          if box then
            if entry.arg and entry.arg ~= "" then box.name_box:setText(entry.arg) end
            box:buttonSave()
          end
        elseif a == "transfers" then
          -- Where the staff on their way to another hospital are.
          for _, st in ipairs(world.mp_transfers or {}) do
            local t = st.mp_in_transit or {}
            local action = st:getCurrentAction()
            log(string.format("UI: transfer of %s at %s,%s doing %s, to %s,%s (step %d)",
                st.humanoid_class, tostring(st.tile_x), tostring(st.tile_y),
                action and action.name or "-", tostring(t.x), tostring(t.y), session.step))
          end
        elseif a == "faxes" then
          -- The messages this game holds (shown or queued), for the log.
          local parts = {}
          for _, icon in ipairs(world.ui.bottom_panel:allMessageIcons()) do
            parts[#parts + 1] = string.format("%s#%s%s%s", tostring(icon.type), tostring(icon.mp_id),
                icon.parent and "" or "(queued)", icon.everyone and "(everyone)" or "")
          end
          log("UI: messages at step " .. session.step .. ": " .. table.concat(parts, " "))
        elseif a == "goals" then
          -- goals:<hospital>:<win|lose|real> (test command on every peer)
          local target, outcome = entry.arg:match("^(%d+):(%a+)$")
          session:issue({kind = "probe_goals", target = tonumber(target),
              outcome = outcome ~= "real" and outcome or nil})
        elseif a == "teamstate" then
          -- Each hospital: counted for the team's goals (not away), reached.
          local parts = {}
          for i = 1, world.mp_coop and world.mp_coop.players or 0 do
            local h = world.hospitals[i]
            parts[#parts + 1] = string.format("%d:%s%s", i, h.mp_player_away and "away" or "playing",
                h.mp_goals_reached and ",reached" or "")
          end
          log(string.format("UI: team at step %d: %s; won %s", session.step, table.concat(parts, " "),
              tostring(world.mp_team_won)))
        elseif a == "patientfax" then
          -- patientfax:<hospital>: a fax about one of its patients (test command)
          session:issue({kind = "probe_patientfax", target = tonumber(entry.arg) or 1})
        elseif a == "clickfaxpatient" then
          -- A left click on the patient that fax is about: the fax opens for
          -- that patient's own hospital, anybody else gets the patient window.
          local patient = world.mp_probe_fax_patient
          if not patient then
            log("UI: no patient with a test fax")
          else
            patient:onClick(world.ui, "left")
            local fax, window = world.ui:getWindow(UIFax), world.ui:getWindow(UIPatient)
            log(string.format("UI: clicked hospital %d's patient with a fax at step %d (mine: %s): fax shown %s, patient window %s",
                world:getHospitalIndex(patient.hospital), session.step, tostring(patient.hospital == world.ui.hospital),
                tostring(fax ~= nil), tostring(window ~= nil)))
            if fax then fax:close() end
            if window then window:close() end
          end
        elseif a == "wincheck" or a == "yearend" then
          session:issue({kind = "probe_" .. a})
        elseif a == "patients" then
          session:issue({kind = "probe_patients", n = tonumber(entry.arg)})
        elseif a == "ownpatients" then
          -- (At this player's own desk; "patients": hospital 1's.)
          session:issue({kind = "probe_patients", n = tonumber(entry.arg),
              hospital = world:getHospitalIndex(world.ui.hospital)})
        elseif a == "surgery" then
          session:issue({kind = "probe_surgery", n = tonumber(entry.arg)})
          log(string.format("UI: surgery patients (%s) at step %d", entry.arg, session.step))
        elseif a == "chattype" or a == "chatkey" then
          -- chattype:<text>: the chat line opened (if it is not) and <text>
          -- typed, not sent (for a picture of the box); chatkey:<key>[:<n>]:
          -- that key (home, end, left, right) n times in the open line.
          local input = world.ui:getWindow(UIMultiplayerChatInput)
          if a == "chattype" then
            if not input then
              world.ui:onKeyDown("y", {})
              world.ui:onTextInput("y")
              input = world.ui:getWindow(UIMultiplayerChatInput)
            end
            for ch in entry.arg:gmatch("[\1-\127\194-\244][\128-\191]*") do world.ui:onTextInput(ch) end
          elseif input then
            local key, n = entry.arg:match("^(%a+):?(%d*)$")
            for _ = 1, tonumber(n) or 1 do world.ui:onKeyDown(key, {}) end
          end
          log(string.format("UI: %s %s at step %d: line %s, cursor %s, view from %s", a, entry.arg, session.step,
              input and string.format("%q", tostring(input.box.text)) or "none",
              input and tostring(input.box.cursor_pos[2]) or "-", input and tostring(input.view_from) or "-"))
        elseif a == "enterchat" then
          -- The chat key (Y, with its letter as text, as SDL sends it) while
          -- a room is being drawn: the chat opens with an empty line, and
          -- Enter stays the editor's (its checkmark).
          local dlg = UIEditRoom(world.ui, TheApp.rooms.gp)
          world.ui:addWindow(dlg)
          world.ui:onKeyDown("y", {})
          world.ui:onTextInput("y")
          local input = world.ui:getWindow(UIMultiplayerChatInput)
          local text = input and input.box.text
          if input then input:close() end
          -- Shift with it (a capital Y) opens it too.
          world.ui:onKeyDown("y", {shift = true})
          world.ui:onTextInput("Y")
          local capital = world.ui:getWindow(UIMultiplayerChatInput)
          local capital_text = capital and capital.box.text
          if capital then capital:close() end
          local enter = {}
          for _, handler in ipairs(world.ui.key_handlers["return"] or {}) do
            enter[#enter + 1] = class.type(handler.window) or "?"
          end
          log(string.format("UI: chat key with a room editor open at step %d: chat %s, text %q, editor %s; Enter for %s; Shift: chat %s, text %q",
              session.step, input and "opened" or "not opened", tostring(text), dlg.phase,
              table.concat(enter, ","), capital and "opened" or "not opened", tostring(capital_text)))
          dlg:close()
        elseif a == "chat" then
          -- In-game chat with the real keys: Y, the text, Tab <n> times
          -- (who it is for), Enter. Argument: "<tabs>:<text>".
          local tabs, text = entry.arg:match("^(%d+):(.*)$")
          -- (Enter goes to an open information box first, like the level
          -- briefing: a player closes it before chatting.)
          for i = #world.ui.windows, 1, -1 do
            if class.is(world.ui.windows[i], UIInformation) then world.ui.windows[i]:close() end
          end
          world.ui:onKeyDown("y", {})
          world.ui:onTextInput("y")
          local input = world.ui:getWindow(UIMultiplayerChatInput)
          if input then
            input.box:setText(text)
            for _ = 1, tonumber(tabs) do world.ui:onKeyDown("tab", {}) end
            shot("chat-input")
            log(string.format("UI: chat %q to %s at step %d", text, input.target_panel.label, session.step))
            world.ui:onKeyDown("return", {})
          else
            -- Something else holds the chat key (say which), so send the line as the
            -- input would: <tabs> picks the n-th other player.
            local holders = {}
            for _, handler in ipairs(world.ui.key_handlers["y"] or {}) do
              holders[#holders + 1] = class.type(handler.window) or tostring(handler.window)
            end
            local in_game, others = session.lobby, {}
            for _, player in ipairs(in_game and in_game.game_players or {}) do
              if player.peer ~= session.peer_id and player.connected then others[#others + 1] = player end
            end
            local to = others[tonumber(tabs)]
            if in_game then in_game:send("CHAT", {text = text, to = to and to.peer}) end
            log(string.format("UI: no chat input opened (Y held by %s); sent %q to %s at step %d",
                table.concat(holders, ","), text, to and to.name or "all", session.step))
          end
        elseif a == "iconsample" then
          -- Test only (changes this game's message list, so near the end):
          -- built-in message icons next to the offer icons, for a screenshot.
          local panel, mine = world.ui.bottom_panel, world.ui.hospital
          local function sample(kind, extra)
            local message = {{text = "sample"}, choices = {{text = "ok", choice = "close"}}}
            for k, v in pairs(extra or {}) do message[k] = v end
            panel:queueMessage(kind, message, nil, nil, nil, nil, mine)
          end
          sample("information")
          sample("personality")
          sample("mp_offer", {mp_offer = {kind = "staff", from = 1, to = 2, name = "sample"}})
          sample("mp_research", {mp_offer = {kind = "research", from = 1, to = 2, name = "sample"}})
        elseif a == "iconshots" then
          -- Test only: the multiplayer icons for screenshots: the four
          -- message icons (one open) and the staff window's send button.
          -- Arg "queue" adds the message icons (they slide in over a few
          -- steps); without it, the shots.
          local panel, mine = world.ui.bottom_panel, world.ui.hospital
          if entry.arg == "queue" then
            for _, kind in ipairs({"mp_offer", "mp_research", "mp_money", "mp_vote"}) do
              panel:queueMessage(kind, {{text = "sample"}, choices = {{text = "ok", choice = "close"}},
                  mp_offer = {kind = "staff", from = 1, to = 2, name = "sample"}}, nil, nil, nil, nil, mine)
            end
          else
            shot("icons-messages")
            local icons = {}
            for _, icon in ipairs(panel:allMessageIcons()) do
              if icon.type and icon.type:sub(1, 3) == "mp_" then icons[#icons + 1] = icon end
            end
            if icons[2] then
              icons[2].button.toggled = true
              shot("icons-messages-one-open")
              icons[2].button.toggled = false
            end
            local member = mine.staff[1]
            if member then
              local win = UIStaff(world.ui, member)
              world.ui:addWindow(win)
              shot("icons-staff-window")
              win:close()
            end
            log(string.format("UI: icon shots at step %d (%d message icons)", session.step, #icons))
          end
        elseif a == "learn" then
          session:issue({kind = "probe_learn"})
        elseif a == "askmoney" then
          -- The trade window: the request slider set to <amount> (the most
          -- it offers up to that), Request $X. (It was the bank manager's
          -- "Ask a player" until 2026-11-13.)
          local trade = UIMultiplayerTrade(world.ui)
          world.ui:addWindow(trade)
          if trade.request_bar then
            local want = tonumber(entry.arg) or 5000
            local index = 1
            for k, amount in ipairs(trade.request_amounts) do if amount <= want then index = k end end
            trade.request_bar:setRange(trade.request_bar.min_value, trade.request_bar.max_value,
                trade.request_bar.page_size, index)
            trade:setRequest(index)
            shot("trade-request")
            log(string.format("UI: asked for $%d at step %d", trade.request, session.step))
            trade:requestMoney()
            shot("trade-requested")
          else
            log("UI: no request row in the trade window")
          end
          trade:close()
        elseif a == "answermoney" then
          local icon
          for _, candidate in ipairs(world.ui.bottom_panel:allMessageIcons()) do
            if not icon and candidate.type == "mp_money" then icon = candidate end
          end
          if icon then
            shot("money-icon")
            if not icon.fax then icon:openMessage() end
            shot("money-fax")
            log(string.format("UI: %s the money request at step %d", entry.arg == "pay" and "paid" or
                "declined", session.step))
            icon.fax:buttonChoice(entry.arg == "pay" and 1 or 2)
          else
            log("UI: no money request to answer")
          end
        elseif a == "key" then
          -- Press a key, as a player would (say Enter or Escape while
          -- somebody else furnishes a room).
          world.ui:onKeyDown(entry.arg, {})
          world.ui:onKeyUp(entry.arg, {})
          log(string.format("UI: pressed %s at step %d", entry.arg, session.step))
        elseif a == "holdroom" then
          -- Draw a room up to its windows and leave the editor open there.
          local room_type = TheApp.rooms[entry.arg ~= "" and entry.arg or "psych"]
          local w, h = 5, 5
          local x, y = builder.find_free_rect(world, desk_x, desk_y, w, h, 40)
          local dlg = UIEditRoom(world.ui, room_type)
          world.ui:addWindow(dlg)
          dlg:setBlueprintRect(x, y, w, h)
          dlg:confirm()
          for tx = x + 1, x + w - 2 do
            dlg:setDoorBlueprint(tx, y + h - 1, "south")
            if dlg.blueprint_door.valid then dlg:placeDoorBlueprint() break end
          end
          held_room = {dlg = dlg, x = x, y = y, w = w, h = h}
          -- The mouse rests over the middle of it (where a player's would be).
          look_at(x + 2, y + 2)
          local sw, sh = TheApp.video:getRenderSize()
          world.ui:onMouseMove(math.floor(sw / 2), math.floor(sh / 2), 0, 0)
          log(string.format("UI: holding a %s at %d,%d in the %s phase (step %d)", room_type.id, x, y,
              tostring(dlg.phase), session.step))
        elseif a == "markershot" then
          -- For a picture of the player colour bars: the view on this
          -- player's receptionist (most people) without bars, the same with
          -- everybody hidden, and where each bar goes (screen x, y of the
          -- feet, colour), for drawing them outside the game.
          local someone = world.ui.hospital.staff[1]
          if someone and someone.tile_x then look_at(someone.tile_x, someone.tile_y) end
          local saved = MultiplayerSession.markers
          MultiplayerSession.markers = "off"
          for _, e in ipairs(world.entities) do
            if e.th and e.th.setFloorMarker then e.th:setFloorMarker() end
          end
          shot("markers-" .. entry.arg .. "-people")
          local hidden = {}
          for _, e in ipairs(world.entities) do
            if e.humanoid_class and e.th and e.th:isVisible() then
              hidden[#hidden + 1] = e
              e.th:makeInvisible()
            end
          end
          shot("markers-" .. entry.arg .. "-empty")
          for _, e in ipairs(hidden) do e.th:makeVisible() end
          MultiplayerSession.markers = saved
          local ui = world.ui
          local zoom = ui:getEffectiveZoom()
          for _, e in ipairs(world.entities) do
            local h = e.humanoid_class and e.tile_x and e.hospital
            if h and (class.is(e, Patient) or class.is(e, Staff)) then
              local c = MultiplayerSession.markerColour(world, h)
              local x, y = TheApp.map:WorldToScreen(e.tile_x, e.tile_y)
              local px, py = e.th:getPosition()
              log(string.format("MARKER %s %d %d %d %d %d", entry.arg,
                  math.floor((x + px - ui.screen_offset_x) * zoom), math.floor((y + py + 16 - ui.screen_offset_y) * zoom),
                  c[1], c[2], c[3]))
            end
          end
        elseif a == "film" then
          -- Follow a walking person (another player's if there is one) for
          -- <arg> steps; see above.
          local who
          for _, e in ipairs(world.entities) do
            local act = e.humanoid_class and e.hospital and e.action_queue and e.action_queue[1]
            if act and act.name == "walk" and (not who or e.hospital ~= world.ui.hospital) then who = e end
          end
          filming = {who = who, left = tonumber(entry.arg) or 40, n = 0}
          log(string.format("UI: filming %s for %d steps (step %d)", who and who.humanoid_class or "nobody",
              filming.left, session.step))
        elseif a == "lookat" and entry.arg:match("^%d+,%d+$") then
          -- lookat:x,y: centre the view on that tile, log what is there and
          -- take a screenshot (of the screen as last drawn: the view before).
          -- Also anywhere outside this hospital's part of the map.
          local x, y = entry.arg:match("^(%d+),(%d+)$")
          world.ui.limit_to_visible_diamond = false -- (anywhere on the map)
          look_at(tonumber(x), tonumber(y))
          local sw, sh = TheApp.video:getRenderSize()
          local cx, cy = world.ui:ScreenToWorld(sw / 2, sh / 2)
          local f = world.map.th:getCellFlags(tonumber(x), tonumber(y))
          local floor = world.map.th:getCell(tonumber(x), tonumber(y))
          log(string.format("UI: looking at %s (step %d), the screen's middle at %d,%d: plot %s, floor %s, %s; level dir %s",
              entry.arg, session.step, math.floor(cx), math.floor(cy), tostring(f.parcelId), tostring(floor),
              f.passable and "walkable" or "not walkable", tostring(TheApp.level_dir)))
          shot("lookat-" .. entry.arg:gsub(",", "-"))
        elseif a == "lookat" then
          -- lookat:rat|evil: centre the view on the first attack rat or evil
          -- handyman (in any hospital) and take a screenshot; looks again
          -- later if there is none yet. lookat:shirt<n>: a patient of
          -- colour <n> (5 to 8) using an object (a toilet, ...) or treated
          -- by a member of staff in one animation (the pharmacy's drink).
          local who
          local colour, wanted = entry.arg:match("^shirt(%d):?(.*)$")
          colour = tonumber(colour or "")
          if wanted == "" then wanted = nil end
          if colour then
            for _, e in ipairs(world.entities) do
              local patient = e
              if class.is(e, Staff) then
                local act = e:getCurrentAction()
                patient = act and act.name == "multi_use_object" and act.use_with
              elseif not e.user_of then
                patient = nil
              end
              local object = e.user_of
              if not who and patient and class.is(patient, Patient) and patient.hospital and
                  MultiplayerSession.hospitalColour(world, patient.hospital) == colour and
                  (not wanted or (object and object.object_type.id == wanted)) then
                who = e
              end
            end
          end
          for _, e in ipairs(world.entities) do
            if not who and e.tile_x and ((entry.arg == "rat" and e.mp_attack_rat and not e.shot) or
                (entry.arg == "evil" and e.mp_saboteur and not e.mp_in_transit)) then
              who = e
            end
          end
          if not who and (entry.retries or 0) < (colour and 400 or 40) and entry.hour < target - 100 then
            entry.retries = (entry.retries or 0) + 1
            entry.hour = entry.hour + (colour and 3 or 25)
            done[i] = nil
          elseif who then
            look_at(who.tile_x, who.tile_y)
            log(string.format("UI: looking at a %s at %d,%d (step %d)%s", entry.arg, who.tile_x, who.tile_y,
                session.step, colour and (" " .. tostring(who.humanoid_class) .. " using " ..
                tostring(who.user_of and who.user_of.object_type.id)) or ""))
            shot("lookat-" .. entry.arg:gsub(":", "-") .. "-" .. session.step)
            -- (The patients of that colour around it: what they wear.)
            for _, e in ipairs(colour and world.entities or {}) do
              if class.is(e, Patient) and e.hospital and e.tile_x and
                  MultiplayerSession.hospitalColour(world, e.hospital) == colour and
                  math.abs(e.tile_x - who.tile_x) <= 10 and math.abs(e.tile_y - who.tile_y) <= 10 then
                local l = e.layers or {}
                log(string.format("UI:   %s at %d,%d layers %s/%s/%s/%s/%s disease %s action %s",
                    e.humanoid_class, e.tile_x, e.tile_y, tostring(l[0]), tostring(l[1]), tostring(l[2]),
                    tostring(l[3]), tostring(l[4]), e.disease and e.disease.id or "?",
                    e.action_queue and e.action_queue[1] and e.action_queue[1].name or "?"))
              end
            end
          else
            log("UI: no " .. entry.arg .. " to look at")
          end
        elseif a == "lookheli" then
          -- lookheli:<hospital>: centre the view on that hospital's heliport
          -- and take a screenshot (logs the tile, or that it has none).
          local h = world.hospitals[tonumber(entry.arg) or 1]
          local x, y
          if h then x, y = h:getHeliportPosition() end
          if x then look_at(x, y) end
          shot("heli" .. tostring(entry.arg))
          log(string.format("UI: heliport of hospital %s: %s at step %d", entry.arg,
              x and (x .. "," .. y) or "none", session.step))
        elseif a == "shotview" then
          -- Centre the view on this player's first member of staff (the
          -- player colour bars, MultiplayerSession.drawMarkers) and take a
          -- screenshot; arg "others"/"off" sets the colour option first.
          if entry.arg ~= "" then MultiplayerSession.markers = entry.arg end
          local someone = world.ui.hospital.staff[1] or world.ui.hospital.patients[1]
          if someone and someone.tile_x then look_at(someone.tile_x, someone.tile_y) end
          log(string.format("UI: view on own staff, colours %s (step %d)", MultiplayerSession.markers,
              session.step))
          shot("view-" .. MultiplayerSession.markers)
        elseif a == "edge" then
          -- Scroll as far as the camera goes towards the top corner of the
          -- map ("top") or the right one ("right"), and take a screenshot.
          local ui = world.ui
          local dx, dy = 0, -100000
          if entry.arg == "right" then dx, dy = 100000, 0 end
          for _ = 1, 50 do ui:scrollMap(dx / 50, dy / 50) end
          log(string.format("UI: camera at the %s edge: offset %d,%d (step %d)", entry.arg,
              ui.screen_offset_x, ui.screen_offset_y, session.step))
          shot("edge-" .. entry.arg)
        elseif a == "patientwin" then
          -- The window of this player's first patient (its Refer button), shot.
          local patient = world.ui.hospital.patients[1]
          if patient then
            local window = UIPatient(world.ui, patient)
            world.ui:addWindow(window)
            shot("patient-window")
            window:close()
          else
            log("UI: no patient for the patient window at step " .. session.step)
          end
        elseif a == "screen" then
          -- Open a window by its class name, take a screenshot, close it.
          -- "<class>:<page>" turns to that page first; a list of staff shows
          -- its first member selected.
          local name_, page = entry.arg:match("^([%w_]+):?(%d*)$")
          local window = _G[name_](world.ui)
          world.ui:addWindow(window)
          if page ~= "" and window.turnPage then window:turnPage(tonumber(page) - 1) end
          if window.selectIndex then window:selectIndex(1) end
          shot("screen-" .. name_ .. page)
          window:close()
        elseif a == "progress" then
          -- The Progress Report, looking at hospital <arg> (a click on its
          -- name): which names can be clicked, the selected one's goals.
          local pr_window = UIProgressReport(world.ui)
          world.ui:addWindow(pr_window)
          local enabled = 0
          for _, b in ipairs(pr_window.buttons) do
            if b.enabled and b.panel_for_sprite and b.panel_for_sprite.x == 265 then enabled = enabled + 1 end
          end
          pr_window.selected = tonumber(entry.arg) or pr_window.selected
          local values = {}
          for _, c in ipairs(pr_window.crit_data) do
            values[#values + 1] = c.name .. "=" ..
                math.floor(world.endconditions:getAttribute(world.hospitals[pr_window.selected], c.name))
          end
          log(string.format("UI: progress report at step %d: own %d, names enabled %d, showing %d (%s): %s",
              session.step, pr_window.own, enabled, pr_window.selected, world.hospitals[pr_window.selected].name,
              table.concat(values, " ")))
          shot("progress-" .. pr_window.selected)
          pr_window:close()
        elseif a == "researchboard" then
          -- The research blackboard, with "Share research" next to the total.
          local board = UIResearch(world.ui)
          world.ui:addWindow(board)
          shot("research-board")
          board:close()
        elseif a == "tradeshots" then
          -- The trade window with each other player in turn (pictures).
          UIMultiplayerTrade.open(world.ui)
          for turn = 1, (world.mp_coop and world.mp_coop.players or 2) - 1 do
            local w = world.ui:getWindow(UIMultiplayerTrade)
            if not w or not w.target then break end
            if w.request_bar then
              w.request_bar:setRange(w.request_bar.min_value, w.request_bar.max_value, w.request_bar.page_size, 7)
              w:setRequest(7)
            end
            shot("trade-" .. turn)
            log(string.format("UI: trade window with %s", tostring(w.target.name)))
            w:nextPlayer()
          end
          local w = world.ui:getWindow(UIMultiplayerTrade)
          if w then w:close() end
        elseif a == "researchlists" then
          -- MULTIPLAYER > SHARE RESEARCH, then "Next player" round all the
          -- players: what the list offers each of them.
          UIMultiplayerResearch.open(world.ui)
          for _ = 1, (world.mp_coop and world.mp_coop.players or 2) - 1 do
            local w = world.ui:getWindow(UIMultiplayerResearch)
            if not w or not w.target then break end
            local keys = {}
            for _, item in ipairs(w.items or {}) do keys[#keys + 1] = item.key end
            log(string.format("UI: research list for %s: %s", tostring(w.target.name),
                #keys > 0 and table.concat(keys, ",") or "nothing"))
            w:nextPlayer()
          end
          local w = world.ui:getWindow(UIMultiplayerResearch)
          if w then w:close() end
        elseif a == "shareresearch" then
          -- MULTIPLAYER > SHARE RESEARCH: everything, at a price, Offer.
          UIMultiplayerResearch.open(world.ui)
          local w = world.ui:getWindow(UIMultiplayerResearch)
          if w and w.items then
            w:toggleAll(true)
            w:setPrice(tonumber(entry.arg) or 0)
            shot("research-window")
            local names = {}
            for _, item in ipairs(w.items) do names[#names + 1] = item.key end
            log(string.format("UI: offered research %s for $%d at step %d", table.concat(names, ","),
                w.price, session.step))
            w:offer()
            w:close()
          else
            log("UI: no research window")
          end
        elseif a == "answerresearch" then
          local icon
          for _, candidate in ipairs(world.ui.bottom_panel:allMessageIcons()) do
            if not icon and candidate.type == "mp_research" then icon = candidate end
          end
          if icon then
            shot("research-icon")
            if not icon.fax then icon:openMessage() end
            shot("research-fax")
            log(string.format("UI: %s the research offer at step %d", entry.arg == "accept" and
                "accepted" or "declined", session.step))
            icon.fax:buttonChoice(entry.arg == "accept" and 1 or 2)
          else
            log("UI: no research offer to answer")
          end
        elseif a == "askraise" then
          session:issue({kind = "probe_raise", class = entry.arg})
        elseif a == "answerraise" then
          local icon
          for _, candidate in ipairs(world.ui.bottom_panel:allMessageIcons()) do
            if candidate.type == "strike" then icon = candidate break end
          end
          if icon then
            icon:openMessage()
            local w = world.ui:getWindow(UIStaffRise)
            log(string.format("UI: %s the pay rise of %s at step %d", entry.arg == "accept" and
                "accepted" or "declined", w and tostring(w.staff.profile:getFullName()):gsub("^.*:", "") or "?",
                session.step))
            if w and entry.arg == "accept" then w:increaseSalary() elseif w then w:fireStaff() end
          else
            log("UI: no pay rise request to answer")
          end
        elseif a == "fire" then
          local w = UIStaffManagement(world.ui)
          world.ui:addWindow(w)
          w:setCategory(entry.arg)
          if #(w.staff_members[entry.arg] or {}) > 0 then
            w.selected_staff = 1
            w:fire()
            local confirm = world.ui:getWindow(UIConfirmDialog)
            log(string.format("UI: fired %s %s at step %d", entry.arg,
                (tostring(w.staff_members[entry.arg][1].profile:getFullName()):gsub("^.*:", "")), session.step))
            if confirm then confirm:ok() end
          else
            log("UI: nobody to fire in " .. entry.arg)
          end
          w:close()
        elseif a == "queuefront" then
          -- Drag the last patient of a queue of this hospital to its front.
          local queue
          for _, e in ipairs(world.entities) do
            if not queue and e.queue and e.queue:reportedSize() >= 2 then
              local p1 = e.queue:reportedHumanoid(1)
              if p1 and p1.hospital == world.ui.hospital then queue = e.queue end
            end
          end
          if not queue then
            local sizes, patients = {}, 0
            for _, e in ipairs(world.entities) do
              if e.queue then sizes[#sizes + 1] = e.queue:reportedSize() .. "/" .. e.queue:size() end
              if class.is(e, Patient) then patients = patients + 1 end
            end
            log(string.format("UI: queue sizes at step %d: %s (%d patients)", session.step,
                table.concat(sizes, " "), patients))
          end
          if not queue and (entry.retries or 0) < 40 and entry.hour < target - 100 then
            -- Not now; look again a little later.
            entry.retries = (entry.retries or 0) + 1
            entry.hour = entry.hour + 10
            done[i] = nil
          elseif queue then
            local w = UIQueue(world.ui, queue)
            world.ui:addWindow(w)
            local n = queue:reportedSize()
            local patient = queue:reportedHumanoid(n)
            w.dragged = {patient = patient}
            local s = TheApp.gfx:getUIScale()
            log(string.format("UI: dragged patient #%s from place %d to the front at step %d",
                tostring(patient.mp_id), n, session.step))
            w:onMouseUp("left", 190 * s, 60 * s)
            w:close()
          else
            local sizes = {}
            for _, e in ipairs(world.entities) do
              if e.queue then sizes[#sizes + 1] = e.queue:reportedSize() .. "/" .. e.queue:size() end
            end
            log("UI: no queue of two to reorder; queues " .. table.concat(sizes, " "))
          end
        elseif a == "waitrejoin" then
          -- Pause (shared) until a player has rejoined, then play on.
          log("UI: paused for a rejoin at step " .. session.step)
          waiting_rejoin = session.restarts or 0
          world:setUserSpeed("Pause")
        elseif a == "cheat" then
          world.hospitals[1].balance = world.hospitals[1].balance + 1
          log("UI: changed money locally only (cheat)")
        elseif a == "transparent" then
          world.ui.toggled_transparency = true
          world.ui:setWallsTransparent(true)
          log("UI: transparent walls on")
        elseif a == "askresearch" then
          -- askresearch:<hospital>:<price>: a fax asking that hospital for the
          -- first research it could share (handlers.ask_research).
          local to, price = entry.arg:match("^(%d+):(%d+)$")
          local item = MultiplayerSession.shareableResearch(world.hospitals[tonumber(to)], world.ui.hospital)[1]
          log(string.format("UI: asks hospital %s for %s at step %d; balance %d", to, item and item.key or "nothing",
              session.step, math.floor(world.ui.hospital.balance)))
          if item then
            session:issue({kind = "ask_research", to = tonumber(to), items = item.key, price = tonumber(price)})
          end
        elseif a == "chathistory" then
          -- MULTIPLAYER > CHAT HISTORY, everybody's lines, then the people's
          -- (chathistory:sample: with a bot's lines among them, a picture).
          for i = 1, entry.arg == "sample" and 20 or 0 do
            session.lobby:_keepChat("Bot Bertie: " .. (i % 3 == 0 and "I have built a GP's office and a pharmacy, " ..
                "and I have hired a nurse. The next patients may come, the benches are ready for them too." or
                "Morning, everybody!"), i % 5 == 0 and true or false, UIMultiplayerChat.colourOf(3, true), true)
          end
          local win = UIMultiplayerChatHistory(world.ui)
          world.ui:addWindow(win)
          log(string.format("UI: chat history: %d rows", #win.rows))
          shot("chat-history")
          win:setFilter(true)
          log(string.format("UI: chat history, players only: %d rows", #win.rows))
          shot("chat-history-players")
          win:setFilter(false)
          win:close()
        elseif a == "faxtexts" then
          -- The first line of every fax this player has (own or for everyone).
          local lines = {}
          for _, i in ipairs(world.ui.bottom_panel:allMessageIcons()) do
            if not world.mp_coop or i.everyone or i.hospital == world.ui.hospital then
              local first = i.message and i.message[1] and i.message[1].text
              lines[#lines + 1] = tostring(first)
            end
          end
          log(string.format("UI: own faxes at step %d: %s", session.step, table.concat(lines, " | ")))
        elseif a == "wallcount" then
          -- How many of hospital 1's corridor tiles the game takes for tiles
          -- by a wall (rat holes go there): the same in every game.
          local hosp, th, n = world.hospitals[1], world.map.th, 0
          local w, h = th:size()
          for ty = 1, h do
            for tx = 1, w do
              if hosp:isInHospital(tx, ty) and th:getCellFlags(tx, ty).roomId == 0 and
                  #hosp:getWallsAround(tx, ty) > 0 then
                n = n + 1
              end
            end
          end
          log(string.format("UI: corridor tiles by a wall at step %d: %d", session.step, n))
        elseif a == "warmth" then
          world.map:setTemperatureDisplayMethod(tonumber(entry.arg) or 2)
          log("UI: warmth colours " .. tostring(world.map.temperature_display_method))
        elseif live then log("UI: unknown action " .. a .. " (ignored)") -- a typo must not end a person's game
        else error("unknown UI action " .. a) end
      end
    end
    if session.step == before then
      socket.sleep(0.001)
      if lobby.transport.closed then log("SERVER CONNECTION LOST at step " .. session.step) break end
      local limit = stall_limit or (world:isCurrentSpeed("Pause") and 30 or 20)
      if socket.gettime() - last_progress > limit then
        log(string.format("NO PROGRESS for %d s at step %d (speed %s)", limit, session.step,
            tostring(world:getCurrentSpeed())))
        break
      end
    else
      last_progress = socket.gettime()
    end
  end
  if not quit then
    -- Let the last reports arrive so the final steps are compared too.
    local deadline = socket.gettime() + 10
    while socket.gettime() < deadline and not session.desync do
      session:poll()
      local behind = false
      for _, s in pairs(session.peer_step) do if s < session.step then behind = true end end
      if not behind then break end
      socket.sleep(0.01)
    end
  end
  log("final " .. MultiplayerSession.defaultFingerprint(world))
  log(string.format("wall seconds %.1f for %d steps (game started %.1f s after the probe)",
      socket.gettime() - probe_started - (game_started or 0), session.step, game_started or 0))
  log(string.format("steps=%d ticks=%d issued=%d applied=%d rejected=%d peers=%d",
      session.step, ticks, session.stats.issued, session.stats.applied,
      session.stats.rejected, #session.peers))
  log("speeds seen: " .. table.concat(speed_seen, ","))
  local rooms = {}
  for _, r in pairs(world.rooms) do
    if r.built then rooms[#rooms + 1] = string.format("%s@%d,%d", r.room_info.id, r.x, r.y) end
  end
  table.sort(rooms)
  log("rooms built: " .. table.concat(rooms, " "))
  for i, h in ipairs(world.hospitals) do
    local classes = {}
    for _, s in ipairs(h.staff) do classes[#classes + 1] = s.humanoid_class end
    table.sort(classes)
    log(string.format("hospital %d %s: balance %s, open %s, staff %s", i, h.name, tostring(h.balance),
        tostring(h.opened), table.concat(classes, ",")))
    if h.research then
      -- What it knows (to compare between players): equipment, drugs.
      local known, drugs = {}, {}
      for _, o in ipairs(TheApp.objects) do
        local progress = o.thob and h.research.research_progress[o]
        if progress and progress.discovered and o.research_category then known[#known + 1] = o.id end
      end
      local ids = {}
      for id, entry in pairs(h.disease_casebook) do if entry.drug then ids[#ids + 1] = id end end
      table.sort(ids)
      for _, id in ipairs(ids) do
        drugs[#drugs + 1] = id .. "=" .. h.disease_casebook[id].cure_effectiveness
      end
      log(string.format("hospital %d research: %s; drugs %s", i, table.concat(known, ","),
          table.concat(drugs, ",")))
    end
    if h.research and h.heating then
      log(string.format("hospital %d settings: loan %s, heat %s, cure research %s%%", i,
          tostring(h.loan), tostring(h.heating.radiator_heat),
          tostring(h.research.research_policy.cure and h.research.research_policy.cure.frac)))
    end
  end
  -- Objects bought but not placed yet (the placement window's list).
  for _, window in ipairs(TheApp.ui.windows or {}) do
    if class.type(window) == "UIPlaceObjects" then
      local waiting = {}
      for _, o in ipairs(window.objects) do waiting[#waiting + 1] = o.object.id .. " x" .. o.qty end
      log("objects to place: " .. table.concat(waiting, ", "))
    end
  end
  local chat = TheApp.ui:getWindow(UIMultiplayerChat)
  if chat then
    local seen = {}
    for _, line in ipairs(chat.lines) do seen[#seen + 1] = line.text .. (line.private and " [private]" or "") end
    log("chat seen: " .. table.concat(seen, " | "))
  end
  log(session.desync and ("RESULT: DESYNC at step " .. session.desync.step)
      or ("RESULT: IN SYNC through step " .. session.step))
  lobby:disconnect()
  log("PROBE: DONE")
end

local ok, err = xpcall(run, debug.traceback)
if not ok then
  io.stderr:write(tostring(err) .. "\n")
  io.stderr:flush()
  os.exit(1)
end
os.exit(0)
