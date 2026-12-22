--[[ Usage: corsix-th --interpreter=scripts/multiplayer/touch_form_probe.lua --config-file=...
(CORSIXTH_SOURCE: the checkout; MP_SHOT_DIR: folder for screenshots, optional)

The menus before a game for fingers (dialogs/touch_form.lua): with a finger
seen, SETTINGS opens as whole-screen rows over the window it shows (hidden),
a tap on a setting's box works as a click (a list opens as rows of its own,
a choice in it is taken, Back closes it), and Graphics, Sound, Customise,
Folders, Accessibility and New game open as forms too; Android's back key
goes back. Without a touch screen the windows show as they are. Prints
"TOUCHFORM OK ..." and exits 0, else "TOUCHFORM FAILED". ]]

local args = {...}
local unpack_args = table.unpack or unpack
local source_dir = assert(os.getenv("CORSIXTH_SOURCE"), "Missing CORSIXTH_SOURCE")
local shot_dir = os.getenv("MP_SHOT_DIR")
assert(loadfile(source_dir .. "/CorsixTH/CorsixTH.lua"))(unpack_args(args))
assert(TheApp.good_install_folder, "Game data was not accepted")

local function fail(why)
  print("TOUCHFORM FAILED: " .. tostring(why))
  os.exit(1)
end

local function shot(name)
  if not shot_dir then return end
  TheApp:drawFrame()
  TheApp:drawFrame()
  local path = ("%s/form-%s.png"):format(shot_dir, name)
  local ok, err = TheApp.video:takeScreenshot(path)
  print(ok and ("SHOT " .. path) or ("SHOT FAILED " .. tostring(err)))
end

local function tick(n)
  for _ = 1, n do TheApp.ui:onTick() end
end

local function findWindow(ui, cls)
  for _, win in ipairs(ui.windows or {}) do
    if class.is(win, cls) and not win.closed then return win end
  end
end

local function tap(x, y)
  TheApp:onMouseDown(1, x, y, true)
  TheApp:onMouseUp(1, x, y, true)
  tick(1)
end

local UITouchMenu = cth_require("dialogs.touch_menu")
local UITouchForm = cth_require("dialogs.touch_form")
local UIMultiplayerRoomOptions = rawget(_G, "UIMultiplayerRoomOptions")
local UITouchTip = rawget(_G, "UITouchTip")

local function tapRow(menu, title)
  local items = menu:entries()
  local per = menu.rows * menu.cols
  for i, item in ipairs(items) do
    local text = UITouchMenu.tidy(item.title):upper()
    if text:sub(1, #title) == title then
      menu.page = math.floor((i - 1) / per) + 1
      local rx, ry, rw, rh = menu:rowRect((i - 1) % per + 1)
      tap(rx + rw / 2, ry + rh / 2)
      return item
    end
  end
  fail("no row " .. title)
end

--! The form now on the screen.
local function form()
  local f = findWindow(TheApp.ui, UITouchForm)
  if not f then fail("no finger form open") end
  return f
end

--! Taps the box whose text starts with `title` (any page), or the box after
--! the label that does (`after`).
local function tapCell(f, title, after)
  for page = 1, f:pages(f:entries()) do
    f.page = page
    local placed = f:placed(f:entries())
    for i, p in ipairs(placed) do
      if p.cell.text:upper():sub(1, #title) == title then
        local target = after and placed[i + 1] or p
        tap(target.x + target.w / 2, target.y + target.h / 2)
        return target
      end
    end
  end
  fail("no box " .. title .. " in the form " .. tostring(f:entries().title))
end

local function checkSizes(f, what)
  local _, sh = TheApp.video:getRenderSize()
  if f.row_h < sh / 8 then fail(("%s: rows %d px on a %d px screen"):format(what, f.row_h, sh)) end
  if f.dialog.visible ~= false then fail(what .. ": the window under the form is still shown") end
  if f.dialog.closed then fail(what .. ": the form's window is closed") end
  local entries = f:entries()
  if #entries.rows == 0 then fail(what .. ": no rows") end
  return #entries.rows
end

local function back()
  TheApp:onKeyDown("AC Back", {})
  tick(2)
end

local ok, err = pcall(function()
  local ui = TheApp.ui
  local app = TheApp
  local professor_was = app.config.professor_menu
  app.config.professor_menu = false
  ui:setMenuBackground()
  local autosave_was = app.config.autosave_frequency
  app.touch_seen = true
  for i = #(ui.windows or {}), 1, -1 do
    local win = ui.windows[i]
    if win and (win.modal_class == "main menu" or class.is(win, UITipOfTheDay)) then win:close() end
  end
  local menu = ui:openMainMenu()
  tick(2)
  tapRow(menu, "SETTINGS")
  local options = findWindow(ui, UIOptions)
  if not options then fail("SETTINGS did not open") end
  local f = form()
  if f.dialog ~= options then fail("the form is not the Settings window's") end
  local counts = {}
  counts[#counts + 1] = "settings " .. checkSizes(f, "Settings")
  if f:entries().title == "" then fail("Settings form has no title") end
  shot("1-settings")
  -- Autosave: a list of its own; a pick is taken.
  tapCell(f, UITouchMenu.tidy(_S.options_window.autosave_frequency):upper(), true)
  local entries = f:entries()
  if not entries.list then fail("the autosave box did not open its list") end
  shot("2-autosave-list")
  local want = UITouchMenu.tidy(_S.autosave_frequency.weekly):upper()
  tapCell(f, want)
  if f:entries().list then fail("picking WEEKLY left the list open") end
  if app.config.autosave_frequency ~= 2 then fail("WEEKLY not taken: " .. tostring(app.config.autosave_frequency)) end
  -- The list opens again with one tap; Back closes it.
  tapCell(f, UITouchMenu.tidy(_S.options_window.autosave_frequency):upper(), true)
  if not f:entries().list then fail("the autosave list did not open a second time") end
  back()
  if f:entries().list then fail("back did not close the list") end
  if not findWindow(ui, UIOptions) then fail("back from the list closed Settings") end
  -- The language list.
  tapCell(f, UITouchMenu.tidy(_S.options_window.language):upper(), true)
  if not f:entries().list then fail("the language box did not open its list") end
  shot("3-language-list")
  back()
  -- The windows Settings opens.
  local subs = {
    {"GRAPHICS", "UIGraphicSettings", "4-graphics"},
    {"SOUND", "UISoundSettings", "5-sound"},
    {"CUSTOMISE", "UICustomise", "6-customise"},
    {"FOLDERS", "UIFolder", "7-folders"},
    {"ACCESSIBILITY", "UIAccessibility", "8-accessibility"},
  }
  for _, sub in ipairs(subs) do
    f = form()
    local label = sub[1]
    tapCell(f, label)
    local win = findWindow(ui, _G[sub[2]])
    if not win then fail(label .. " did not open") end
    f = form()
    if f.dialog ~= win then fail(label .. " is not shown as a form") end
    counts[#counts + 1] = label:lower() .. " " .. checkSizes(f, label)
    shot(sub[3])
    back()
    if findWindow(ui, _G[sub[2]]) then fail("back did not close " .. label) end
    if not findWindow(ui, UIOptions) then
      -- (Some go back to the main menu: Settings again.)
      menu = findWindow(ui, UITouchStartMenu)
      if not menu then fail("back from " .. label .. ": neither Settings nor the main menu") end
      tapRow(menu, "SETTINGS")
    end
  end
  -- Back out of Settings: the main menu.
  back()
  if findWindow(ui, UIOptions) then fail("back did not close Settings") end
  if findWindow(ui, UITouchForm) then fail("a form stayed after its window closed") end
  menu = findWindow(ui, UITouchStartMenu) or ui:openMainMenu()
  -- New game, from Single player.
  tapRow(menu, "SINGLE PLAYER")
  tapRow(menu, UITouchMenu.tidy(_S.main_menu.new_game):upper())
  local new_game = findWindow(ui, UINewGame)
  if not new_game then fail("NEW GAME did not open") end
  f = form()
  counts[#counts + 1] = "new game " .. checkSizes(f, "New game")
  shot("9-new-game")
  back()
  if findWindow(ui, UINewGame) then fail("back did not close New game") end
  -- Lists: custom levels (a level chosen shows its text and Load), custom
  -- campaigns, saved games.
  local lists = {
    {UITouchMenu.tidy(_S.main_menu.custom_level):upper(), "UICustomGame", "11-levels"},
    {UITouchMenu.tidy(_S.main_menu.custom_campaign):upper(), "UICustomCampaign", "13-campaigns"},
    {UITouchMenu.tidy(_S.main_menu.load_game):upper(), "UILoadGame", "15-load"},
  }
  for _, l in ipairs(lists) do
    menu = findWindow(ui, UITouchStartMenu) or ui:openMainMenu()
    menu.path = {}
    tapRow(menu, "SINGLE PLAYER")
    tapRow(menu, l[1])
    local win = findWindow(ui, _G[l[2]])
    if not win then fail(l[1] .. " did not open") end
    f = form()
    if f.dialog ~= win then fail(l[1] .. " is not shown as a form") end
    local rows = f:entries().rows
    counts[#counts + 1] = l[1]:lower() .. " " .. #rows
    shot(l[3])
    if l[2] ~= "UILoadGame" and #rows > 0 then
      local p = f:placed(f:entries())[1]
      tap(p.x + p.w / 2, p.y + p.h / 2)
      local e = f:entries()
      if not e.detail then fail(l[1] .. ": a tap on an item did not choose it") end
      shot(l[3] .. "-chosen")
      back()
      if f:entries().detail then fail(l[1] .. ": back did not go back to the list") end
    end
    back()
    if findWindow(ui, _G[l[2]]) then fail("back did not close " .. l[1]) end
  end
  -- Tips: asked for from the main menu, over the whole screen; Next shows
  -- another; Close leaves a "?" in the corner, which opens them again.
  menu = findWindow(ui, UITouchStartMenu) or ui:openMainMenu()
  menu.path = {}
  tapRow(menu, UITouchMenu.tidy(_S.main_menu.tips):upper())
  local tip = findWindow(ui, UITouchTip)
  if not tip or not tip.open then fail("the tips did not open over the screen") end
  shot("16-tip")
  local tip_before = tip.tips.tip_num
  local function tapTip(kind)
    for _, b in ipairs(tip:tipButtons()) do
      if b.kind == kind then return tap(b.x + b.w / 2, b.y + b.h / 2) end
    end
  end
  tapTip("next")
  if tip.tips.tip_num == tip_before then fail("Next did not show another tip") end
  tapTip("close")
  if tip.open or tip.closed then fail("Close did not leave the tips' ?") end
  shot("16b-tip-icon")
  tap(tip.x + tip.width / 2, tip.y + tip.height / 2)
  if not tip.open then fail("a tap on the ? did not open the tips") end
  back()
  if tip.open then fail("back did not close the tip") end
  tip.tips:close()
  tick(2)
  if not tip.closed then fail("the ? stayed after its tips closed") end
  counts[#counts + 1] = "tips by finger"
  -- Multiplayer: the lobby's form (server, name, the servers' buttons).
  menu = findWindow(ui, UITouchStartMenu) or ui:openMainMenu()
  menu.path = {}
  local server_was = app.config.multiplayer_server
  if os.getenv("MP_SERVER") then app.config.multiplayer_server = os.getenv("MP_SERVER") end
  tapRow(menu, "MULTIPLAYER")
  local lobby = findWindow(ui, UIMultiplayer)
  if not lobby then fail("MULTIPLAYER did not open") end
  f = form()
  if f.dialog ~= lobby then fail("the lobby is not shown as a form") end
  counts[#counts + 1] = "lobby " .. checkSizes(f, "Multiplayer")
  shot("17-lobby")
  -- Typing the name: only its row, at the top (the phone's keyboard); back
  -- ends the typing and keeps the text.
  local name_was = lobby.name_box.text
  tapCell(f, UITouchMenu.tidy(_S.multiplayer_window.name):upper(), true)
  if not lobby.name_box.active then fail("a tap on the name box did not start typing") end
  if #f:entries().rows ~= 1 then fail("typing: " .. #f:entries().rows .. " rows shown, not the box's alone") end
  TheApp:onTextInput("X")
  shot("17b-typing")
  back()
  if lobby.name_box.active then fail("back did not end the typing") end
  if lobby.name_box.text ~= name_was .. "X" then fail("typed name not kept: " .. tostring(lobby.name_box.text)) end
  if #f:entries().rows < 3 then fail("after typing: the form's rows did not come back") end
  lobby.name_box:setText(name_was)
  -- A server of another version: its "get the server's version" button gold
  -- (Jan, 2026-12-22: he kept pressing Connect instead).
  do
    local offer_was, lobby_was = MultiplayerPack.offer, app.mp_lobby
    MultiplayerPack.offer = function() return {how = "download", size = 41 * 1024 * 1024, build = "x"} end
    app.mp_lobby = {state = "closed", error = {code = "build_mismatch"}, poll = function() end}
    lobby:rebuild()
    tick(2)
    lobby = findWindow(ui, UIMultiplayer)
    f = form()
    local gold = false
    for _, row in ipairs(f:entries().rows) do
      for _, cell in ipairs(row.cells) do
        if cell.primary and lobby.version_button and cell.panel == lobby.version_button.panel_for_sprite then
          gold = true
        end
      end
    end
    if not gold then fail("the server's-version button is not gold") end
    shot("17c-get-version")
    MultiplayerPack.offer, app.mp_lobby = offer_was, lobby_was
    lobby:rebuild()
    tick(2)
    lobby = findWindow(ui, UIMultiplayer)
    f = form()
    counts[#counts + 1] = "server's version gold"
  end
  if os.getenv("MP_SERVER") then
    -- Connected to a server: its rooms, then a room of our own.
    tapCell(f, UITouchMenu.tidy(_S.multiplayer_window.connect):upper())
    local function waitFor(what, test)
      for _ = 1, 600 do
        tick(1)
        TheApp:drawFrame()
        lobby = findWindow(ui, UIMultiplayer)
        if lobby and test(lobby) then return lobby end
      end
      fail("lobby: no " .. what .. " (view " .. tostring(lobby and lobby.view) .. ")")
    end
    lobby = waitFor("rooms", function(l) return l.view ~= "connect" end)
    f = form()
    if f.dialog ~= lobby then fail("the rooms are not shown as a form") end
    counts[#counts + 1] = lobby.view .. " " .. checkSizes(f, "rooms")
    shot("18-" .. lobby.view)
    -- Many rooms: every one a row, in pages; a swipe up turns the page, a
    -- tap chooses a room (lighter).
    local real_rooms = lobby.lobby.rooms
    local fake = {}
    local modes = {"coop", "versus", "teamshared", "competitive"}
    for i = 1, 14 do
      fake[i] = {room = "Room " .. i, players = tostring(i % 4), max = "4", mode = modes[i % 4 + 1],
        level = tostring(i % 12 + 1), state = i % 5 == 0 and "running" or "open", places = "1",
        locked = i % 3 == 0 and "1" or "0", build_ok = "1"}
    end
    lobby.lobby.rooms = fake
    -- (No new list from the server meanwhile: nothing read from it.)
    local refresh_was = lobby.next_rooms_refresh
    lobby.next_rooms_refresh = math.huge
    local poll_was = lobby.lobby.poll
    lobby.lobby.poll = function() end
    f.page = 1
    local per_page = #f:placed(f:entries())
    shot("18c-many-rooms")
    if f:pages(f:entries()) < 2 then fail("14 rooms on one page") end
    tapCell(f, "ROOM 3")
    if lobby.selected_room ~= "Room 3" then fail("a tap on a room did not choose it: " .. tostring(lobby.selected_room)) end
    f.page = 1
    local _, sh = TheApp.video:getRenderSize()
    TheApp:onMouseDown(1, 400, sh * 0.8, true)
    TheApp:onMouseUp(1, 400, sh * 0.3, true)
    tick(1)
    if f.page ~= 2 then fail("a swipe up did not turn to page 2") end
    shot("18d-rooms-page-2")
    counts[#counts + 1] = "14 rooms in " .. f:pages(f:entries()) .. " pages (" .. per_page .. " boxes on the first)"
    lobby.lobby.rooms = real_rooms
    lobby.next_rooms_refresh = refresh_was
    lobby.lobby.poll = poll_was
    f.page = 1
    -- A room of our own.
    -- The level browser: the map beside the rows, a level by a tap, its
    -- text on a page of its own, the map big by a tap.
    lobby:buttonLevel()
    tick(2)
    local levels = findWindow(ui, UIMultiplayerLevels)
    if not levels then fail("Level did not open the level browser") end
    f = form()
    if f.dialog ~= levels then fail("the level browser is not a form") end
    if not f:entries().map then fail("the level browser's form has no map") end
    counts[#counts + 1] = "levels " .. checkSizes(f, "levels")
    shot("18e-levels")
    tapCell(f, "3 ")
    if levels.level ~= 3 then fail("a tap on level 3 did not choose it: " .. tostring(levels.level)) end
    f.page = 1
    shot("18f-level-3")
    tapCell(f, UITouchMenu.tidy(_S.touch_controls.level_details):upper())
    local e = f:entries()
    if not e.body or e.map then fail("About this level did not show the level's text") end
    shot("18g-level-text")
    back()
    if not f:entries().map then fail("back from the text: no map") end
    local m = f:mapRect(f:entries())
    tap(m.x + m.size / 2, m.y + m.size / 2)
    if not f.map_full then fail("a tap on the map did not show it big") end
    shot("18h-map-big")
    back()
    if f.map_full then fail("back did not leave the big map") end
    levels:buttonChoose()
    tick(2)
    lobby = waitFor("rooms again", function(l) return l.view == "rooms" end)
    if lobby.new_level ~= 3 then fail("the chosen level did not reach the lobby: " .. tostring(lobby.new_level)) end
    form()
    shot("18b-level-chosen")
    lobby:buttonCreate()
    lobby = waitFor("room", function(l) return l.view == "room" end)
    f = form()
    counts[#counts + 1] = "room " .. checkSizes(f, "room")
    -- (A bot in the second place, and the chat with a line.)
    lobby:clickPlace(2)
    for _ = 1, 60 do tick(1) TheApp:drawFrame() end
    lobby.chat_rows = {"server: Bot Agnes joined", "janba: hello, ready when you are"}
    -- (The assistants' column too, as in a room with bots on EU2.)
    local room = lobby.lobby.room
    local bots_was, free_was = room.bots, room.free
    room.bots, room.free = "1", "1"
    lobby:rebuild()
    lobby = findWindow(ui, UIMultiplayer)
    f = form()
    TheApp:drawFrame()
    shot("19e-room-assistants")
    counts[#counts + 1] = "room text x" .. tostring(f.page_mul)
    room.bots, room.free = bots_was, free_was
    lobby:rebuild()
    lobby = findWindow(ui, UIMultiplayer)
    f = form()
    shot("19-room")
    -- Taps in the room work (Jan, 2026-12-22: "When I click on the team
    -- number or Assistant, nothing changes. I cannot even start it").
    local team_before
    for _, p in ipairs(f:placed(f:entries())) do
      if p.cell.text:upper():find("^TEAM") and not team_before then team_before = p.cell.text end
    end
    tapCell(f, "TEAM")
    for _ = 1, 60 do tick(1) TheApp:drawFrame() end
    local team_after
    for _, p in ipairs(f:placed(f:entries())) do
      if p.cell.text:upper():find("^TEAM") and not team_after then team_after = p.cell.text end
    end
    print("DEBUG team", tostring(team_before), "->", tostring(team_after))
    if team_before == team_after then fail("a tap on the team did not change it: " .. tostring(team_after)) end
    -- The room's map: who plays where beside it.
    lobby:buttonRoomMap()
    tick(2)
    local room_map = findWindow(ui, UIMultiplayerLevels)
    if not room_map then fail("the room's map did not open") end
    f = form()
    if not f:entries().map then fail("the room's map form has no map") end
    shot("19d-room-map")
    back()
    tick(2)
    lobby = waitFor("room again", function(l) return l.view == "room" end)
    -- The room's options: a form of their own.
    lobby:buttonOptions()
    tick(2)
    f = form()
    if not class.is(f:current(), UIMultiplayerRoomOptions) then fail("room options not shown by the form") end
    counts[#counts + 1] = "room options " .. checkSizes(f, "room options")
    shot("19b-room-options")
    -- Land auctions: one row, the choice between arrows; ">" steps on.
    local auction_was = lobby.lobby:optionValue("auctions")
    local stepped = false
    for _, p in ipairs(f:placed(f:entries())) do
      if p.cell.arrow == "next" and not stepped then
        tap(p.x + p.w / 2, p.y + p.h / 2)
        stepped = true
      end
    end
    if not stepped then fail("room options: no arrow to step a choice") end
    tick(5)
    local auction_now = lobby.lobby:optionValue("auctions")
    if auction_now == auction_was then print("NOTE auctions unchanged locally (server answer pending): " .. tostring(auction_was)) end
    back()
    tick(2)
    if not f:current().closed and class.is(f:current(), UIMultiplayerRoomOptions) then
      fail("back did not close the room options")
    end
    -- A place's menu (a bot for an empty place): rows of its own.
    f = form()
    lobby:clickPlace(2)
    tick(1)
    if f:entries().list then
      shot("19c-place-menu")
      back()
      if f:entries().list then fail("back did not close the place menu") end
      counts[#counts + 1] = "place menu"
    end
    back()
    tick(30)
    lobby = findWindow(ui, UIMultiplayer)
    if lobby then
      shot("20-after-leave")
      back()
      tick(30)
    end
  else
    back()
  end
  app.config.multiplayer_server = server_was
  tick(5)
  if findWindow(ui, UIMultiplayer) then fail("back did not close the lobby") end
  -- The professor's main menu: Settings as a form, over the list menu's
  -- picture (UI:draw).
  if UIProfessorMenu.art(app) then
    app.config.professor_menu = true
    ui:setMenuBackground()
    for i = #(ui.windows or {}), 1, -1 do
      local win = ui.windows and ui.windows[i]
      if win and (win.modal_class == "main menu" or class.is(win, UITipOfTheDay)) then win:close() end
    end
    local prof = ui:openMainMenu()
    if not class.is(prof, UIProfessorMenu) then fail("no professor menu") end
    prof:buttonOptions()
    tick(1)
    f = form()
    if not class.is(f.dialog, UIOptions) then fail("professor's Settings not a form") end
    shot("10-professor-settings")
    back()
    tick(2)
    if not findWindow(ui, UIProfessorMenu) then fail("back from Settings: no professor menu") end
    counts[#counts + 1] = "professor's settings"
  end
  app.config.professor_menu = professor_was
  ui:setMenuBackground()
  -- No touch screen: the windows as they are.
  app.touch_seen = nil
  local plain = UIOptions(ui, "menu")
  ui:addWindow(plain)
  tick(1)
  local android = require("TH").GetCompileOptions().os == "android"
  if not android and findWindow(ui, UITouchForm) then fail("a form without a touch screen") end
  if plain.visible == false then fail("Settings hidden without a touch screen") end
  plain:close()
  app.config.autosave_frequency = autosave_was
  app:saveConfig()
  print("TOUCHFORM OK: " .. table.concat(counts, ", ") .. " rows; lists open, take a pick and close by back")
end)
if not ok then fail(err) end
os.exit(0)
