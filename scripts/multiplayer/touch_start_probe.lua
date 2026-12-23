--[[ Usage: corsix-th --interpreter=scripts/multiplayer/touch_start_probe.lua --config-file=...
(CORSIXTH_SOURCE: the checkout; MP_SHOT_DIR: folder for screenshots, optional)

The main menu for fingers (dialogs/resizables/touch_start_menu.lua): with the
professor's chart off and a finger seen, the main menu is the finger rows.
Opens SINGLE PLAYER and goes back with Android's back button, opens
MULTIPLAYER (the lobby replaces the menu; its Back brings it again) and
SETTINGS, and checks the rows are finger-sized and that a computer without
a touch screen keeps the list of buttons. Prints "TOUCHSTART OK ..." and
exits 0, else "TOUCHSTART FAILED". ]]

local args = {...}
local unpack_args = table.unpack or unpack
local source_dir = assert(os.getenv("CORSIXTH_SOURCE"), "Missing CORSIXTH_SOURCE")
local shot_dir = os.getenv("MP_SHOT_DIR")
assert(loadfile(source_dir .. "/CorsixTH/CorsixTH.lua"))(unpack_args(args))
assert(TheApp.good_install_folder, "Game data was not accepted")

local function fail(why)
  print("TOUCHSTART FAILED: " .. tostring(why))
  os.exit(1)
end

local function shot(name)
  if not shot_dir then return end
  TheApp:drawFrame()
  TheApp:drawFrame()
  local path = ("%s/%s.png"):format(shot_dir, name)
  local ok, err = TheApp.video:takeScreenshot(path)
  print(ok and ("SHOT " .. path) or ("SHOT FAILED " .. tostring(err)))
end

local function tick(n)
  for _ = 1, n do TheApp.ui:onTick() end
end

local function findWindow(ui, cls)
  for _, win in ipairs(ui.windows or {}) do
    if class.is(win, cls) then return win end
  end
end

local function tap(x, y)
  TheApp:onMouseDown(1, x, y, true)
  TheApp:onMouseUp(1, x, y, true)
  tick(1)
end

local UITouchMenu = cth_require("dialogs.touch_menu")
local UITouchStartMenu = cth_require("dialogs.resizables.touch_start_menu")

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

--! Closes every main menu window and opens the main menu again.
local function reopen(ui)
  for i = #(ui.windows or {}), 1, -1 do
    local win = ui.windows[i]
    if win and (win.modal_class == "main menu" or class.is(win, UITipOfTheDay)) then win:close() end
  end
  return ui:openMainMenu()
end

local ok, err = pcall(function()
  local ui = TheApp.ui
  TheApp.config.professor_menu = false
  -- A computer without a touch screen: the list of buttons.
  TheApp.touch_seen = nil
  local menu = reopen(ui)
  local android = require("TH").GetCompileOptions().os == "android"
  if not android and class.is(menu, UITouchStartMenu) then fail("finger menu without a touch screen") end
  -- A finger on the screen: the rows.
  TheApp.touch_seen = true
  menu = reopen(ui)
  if not class.is(menu, UITouchStartMenu) then fail("no finger main menu") end
  if not findWindow(ui, UIMainMenu) then fail("not found as the main menu (App:idle, lobby return)") end
  local _, sh = TheApp.video:getRenderSize()
  if menu.row_h < sh / 8 then fail(("rows %d px on a %d px screen"):format(menu.row_h, sh)) end
  local top = #menu:entries()
  shot("1-start")
  tapRow(menu, "SINGLE PLAYER")
  if #menu.path ~= 1 then fail("SINGLE PLAYER did not open") end
  local single = #menu:entries()
  shot("2-single")
  TheApp:onKeyDown("AC Back", {})
  if #menu.path ~= 0 then fail("back button did not go back") end
  if not findWindow(ui, UITouchStartMenu) then fail("back button closed the main menu") end
  TheApp:onKeyDown("AC Back", {})
  if not findWindow(ui, UITouchStartMenu) then fail("a second back closed the main menu") end
  -- Multiplayer: the lobby takes the menu's place; its Back opens it again.
  tapRow(menu, "MULTIPLAYER")
  local lobby = findWindow(ui, UIMultiplayer)
  if not lobby then fail("MULTIPLAYER did not open the lobby") end
  if findWindow(ui, UITouchStartMenu) then fail("menu still open under the lobby") end
  shot("3-lobby")
  lobby:close()
  menu = ui:openMainMenu()
  if not class.is(menu, UITouchStartMenu) then fail("back from the lobby: no finger menu") end
  tapRow(menu, "SETTINGS")
  if not findWindow(ui, UIOptions) then fail("SETTINGS did not open") end
  shot("4-settings")
  menu = reopen(ui)
  -- BUTTON SIZE: bigger rows.
  local before = menu.row_h
  tapRow(menu, "BUTTON SIZE")
  tapRow(menu, "130%")
  if menu.row_h <= before then fail("BUTTON SIZE did not make the rows bigger") end
  menu:goBack()
  tapRow(menu, "BUTTON SIZE")
  tapRow(menu, "100%")
  -- Android: room for the status bar at the top (as there; forced here).
  UITouchMenu.force_top_inset = true
  menu = reopen(ui)
  local inset = menu.top or 0
  if inset < sh / 20 then fail("no room at the top for the status bar: " .. inset) end
  local _, first_y = menu:rowRect(1)
  if first_y < inset + menu.row_h then fail("rows start under the status bar") end
  shot("5-status-bar-room")
  tapRow(menu, "SINGLE PLAYER")
  if #menu.path ~= 1 then fail("SINGLE PLAYER did not open below the status bar room") end
  for _, b in ipairs(menu:headerButtons()) do
    if b.y < inset then fail("a header button under the status bar") end
  end
  menu:goBack()
  UITouchMenu.force_top_inset = nil
  print(("TOUCHSTART OK: %d rows, %d in Single player, rows %d px on a %d px screen; %d px kept for the status bar"):format(
      top, single, before, sh, inset))
end)
if not ok then fail(err) end
os.exit(0)
