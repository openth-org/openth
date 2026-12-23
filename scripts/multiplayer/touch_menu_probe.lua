--[[ Usage: corsix-th --interpreter=scripts/multiplayer/touch_menu_probe.lua --config-file=...
(CORSIXTH_SOURCE: the checkout; MP_SHOT_DIR: folder for screenshots, optional)

The finger menu (dialogs/touch_menu.lua): starts level 1, taps the map (the
touch bar comes, and the adviser's hint), taps the touch bar's Menu button,
opens OPTIONS > GAME SPEED by finger, ticks SLOWEST, goes back with the
arrow, runs CHARTS > TOWN MAP (the menu closes, the map opens), opens and
closes it with Android's back button, and turns a bench being placed with
the rotate button (dialogs/touch_rotate.lua) without placing it. Prints "TOUCHMENU OK ..." and exits 0,
else "TOUCHMENU FAILED". ]]

local args = {...}
local unpack_args = table.unpack or unpack
local source_dir = assert(os.getenv("CORSIXTH_SOURCE"), "Missing CORSIXTH_SOURCE")
local shot_dir = os.getenv("MP_SHOT_DIR")
assert(loadfile(source_dir .. "/CorsixTH/CorsixTH.lua"))(unpack_args(args))
assert(TheApp.good_install_folder, "Game data was not accepted")

local function fail(why)
  print("TOUCHMENU FAILED: " .. tostring(why))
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

local function closeInformation(ui)
  for i = #(ui.windows or {}), 1, -1 do
    local win = ui.windows[i]
    if class.is(win, UIInformation) or class.is(win, UIFax) then win:close() end
  end
end

local function tick(n)
  for _ = 1, n do
    TheApp.ui:onTick()
    if TheApp.world then TheApp.world:onTick() end
  end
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

--! Taps the finger menu's row whose text starts with `title`.
local function tapRow(menu, title)
  local items = menu:entries()
  local per = menu.rows * menu.cols
  for i, item in ipairs(items) do
    local text = UITouchMenu.tidy(item.title)
    if text:sub(1, #title) == title then
      menu.page = math.floor((i - 1) / per) + 1
      local rx, ry, rw, rh = menu:rowRect((i - 1) % per + 1)
      tap(rx + rw / 2, ry + rh / 2)
      return item
    end
  end
  fail("no row " .. title)
end

local function tapHeader(menu, kind)
  for _, b in ipairs(menu:headerButtons()) do
    if b.kind == kind then
      tap(b.x + b.w / 2, b.y + b.h / 2)
      return
    end
  end
  fail("no header button " .. kind)
end

local ok, err = pcall(function()
  -- (Row names in English: the config's language.)
  TheApp.config.touch_hint = true
  TheApp.config.adviser_disabled = false
  TheApp:loadLevel(1, "full")
  local ui = TheApp.ui
  closeInformation(ui)
  tick(5)
  closeInformation(ui)
  local sw, sh = TheApp.video:getRenderSize()
  tap(sw / 2, sh / 2)
  local bar = findWindow(ui, UITouchBar)
  if not bar then fail("no touch bar after a tap") end
  if TheApp.config.touch_hint ~= false then fail("no hint") end
  for _ = 1, 60 do TheApp.ui:onTick() end
  shot("0-hint")
  -- The Menu button: the bar's first.
  local s = TheApp.gfx:getUIScale()
  local btn = bar.buttons[1]
  tap((bar.x + (btn.x + btn.r) / 2) * s, (bar.y + (btn.y + btn.b) / 2) * s)
  local menu = findWindow(ui, UITouchMenu)
  if not menu then fail("Menu did not open the finger menu") end
  local rows = #menu:entries()
  shot("1-top")
  tapRow(menu, "OPTIONS")
  if #menu.path ~= 1 then fail("OPTIONS did not open") end
  -- Game speed comes first in Options (Jan, 2026-12-21).
  local first = UITouchMenu.tidy(menu:entries()[1].title)
  if first:sub(1, 10) ~= "GAME SPEED" then fail("Options starts with " .. first) end
  shot("2-options")
  tapRow(menu, "GAME SPEED")
  if #menu.path ~= 2 then fail("GAME SPEED did not open") end
  tapRow(menu, "SLOWEST")
  if not TheApp.world:isCurrentSpeed("Slowest") then fail("SLOWEST not chosen") end
  if not findWindow(ui, UITouchMenu) then fail("the menu closed after a tick") end
  shot("3-speed")
  tapHeader(menu, "back")
  tapHeader(menu, "back")
  if #menu.path ~= 0 then fail("back did not go back") end
  tapRow(menu, "CHARTS")
  tapRow(menu, "TOWN MAP")
  if findWindow(ui, UITouchMenu) then fail("still open after TOWN MAP") end
  if not findWindow(ui, UITownMap) then fail("no town map") end
  findWindow(ui, UITownMap):close()
  -- Android's back button: opens, back, closes.
  TheApp:onKeyDown("AC Back", {})
  menu = findWindow(ui, UITouchMenu)
  if not menu then fail("back button did not open it") end
  tapRow(menu, "FILE")
  TheApp:onKeyDown("AC Back", {})
  if #menu.path ~= 0 or not findWindow(ui, UITouchMenu) then fail("back button did not go back") end
  TheApp:onKeyDown("AC Back", {})
  if findWindow(ui, UITouchMenu) then fail("back button did not close it") end
  -- BUTTON SIZE: 160% makes the touch bar bigger; back to 100%.
  local small = findWindow(ui, UITouchBar).width
  TheApp:onKeyDown("AC Back", {})
  menu = findWindow(ui, UITouchMenu)
  tapRow(menu, "BUTTON SIZE")
  tapRow(menu, "160%")
  if TheApp.config.touch_size ~= 160 then fail("160% not chosen") end
  local big = findWindow(ui, UITouchBar).width
  if big <= small then fail(("the touch bar did not grow: %d -> %d"):format(small, big)) end
  if not findWindow(ui, UITouchMenu) then fail("the menu closed after BUTTON SIZE") end
  shot("5-size")
  tapRow(menu, "100%")
  if findWindow(ui, UITouchBar).width ~= small then fail("100% did not bring the size back") end
  menu:close()

  -- The rotate button beside objects being placed (dialogs/touch_rotate.lua).
  TheApp:onMouseMove(sw / 2, sh / 2, 0, 0)
  local place = UIPlaceObjects(ui, {{object = TheApp.objects["bench"], qty = 1}})
  ui:addWindow(place)
  tick(2)
  TheApp:onMouseMove(sw / 2, sh / 2, 0, 0)
  local rotate = findWindow(ui, UITouchRotate)
  if not rotate or not rotate.visible then fail("no rotate button") end
  local before = place.object_orientation
  local cell = ("%s,%s"):format(tostring(place.object_cell_x), tostring(place.object_cell_y))
  if not place.object_cell_x then fail("no bench under the finger") end
  local rb = rotate.buttons[1]
  tap((rotate.x + (rb.x + rb.r) / 2) * s, (rotate.y + (rb.y + rb.b) / 2) * s)
  if place.object_orientation == before then fail("the rotate button did not turn the bench") end
  -- (BUTTON SIZE while it is open: made again at the new size.)
  local rotate_width = rotate.width
  local size_menu = UITouchMenu.sizeMenu()
  UIMenuBar.activateItem(size_menu, size_menu.items[3])
  local bigger = findWindow(ui, UITouchRotate)
  if not bigger or bigger.width <= rotate_width then fail("the rotate button kept its size") end
  size_menu = UITouchMenu.sizeMenu()
  UIMenuBar.activateItem(size_menu, size_menu.items[2])
  local now = ("%s,%s"):format(tostring(place.object_cell_x), tostring(place.object_cell_y))
  if now ~= cell then fail("the bench moved to the button: " .. cell .. " -> " .. now) end
  if not place.objects[1] or place.objects[1].qty ~= 1 then fail("a tap on the rotate button placed the bench") end
  shot("4-rotate")
  place:close()
  if findWindow(ui, UITouchRotate) then fail("rotate button left open") end
  print(("TOUCHMENU OK: %d menus, rows %d px, %d columns, text x%d; bar %d -> %d at 160%%; rotate %s -> %s"):format(
      rows, menu.row_h, menu.max_cols, menu.font_mul, small, big, tostring(before), tostring(place.object_orientation)))
end)
if not ok then fail(err) end
os.exit(0)
