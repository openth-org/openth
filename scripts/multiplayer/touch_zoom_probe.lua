--[[ Usage: corsix-th --interpreter=scripts/multiplayer/touch_zoom_probe.lua --config-file=...
(CORSIXTH_SOURCE: the checkout; MP_SHOT_DIR: folder for screenshots, optional)

Bigger windows on a touch screen (Window.zoomOf, Touch.zoomFor): starts
level 1, taps the map (a finger: touch_seen), and checks that the bottom
bar is drawn bigger with its chart buttons shown and a finger tap on one
(the town map) working; that an information pop-up is twice as big and a
tap on its close button closes it; that the build room, furnish corridor
and hire staff windows open bigger and take a tap. Prints "TOUCHZOOM OK
..." and exits 0, else "TOUCHZOOM FAILED". ]]

local args = {...}
local unpack_args = table.unpack or unpack
local source_dir = assert(os.getenv("CORSIXTH_SOURCE"), "Missing CORSIXTH_SOURCE")
local shot_dir = os.getenv("MP_SHOT_DIR")
assert(loadfile(source_dir .. "/CorsixTH/CorsixTH.lua"))(unpack_args(args))
assert(TheApp.good_install_folder, "Game data was not accepted")

local function fail(why)
  print("TOUCHZOOM FAILED: " .. tostring(why))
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

local function closeInformation(ui)
  for i = #(ui.windows or {}), 1, -1 do
    local win = ui.windows[i]
    if class.is(win, UIInformation) or class.is(win, UIFax) then win:close() end
  end
end

local function tap(x, y)
  TheApp:onMouseMove(x, y, 0, 0, true)
  TheApp:onMouseDown(1, x, y, true)
  TheApp:onMouseUp(1, x, y, true)
  tick(1)
end

--! The screen point of a button's middle in a (possibly zoomed) window.
local function buttonPoint(win, btn)
  local s = TheApp.gfx:getUIScale()
  local z = Window.zoomOf(win)
  return (win.x * s + (btn.x + btn.r) / 2 * s) * z, (win.y * s + (btn.y + btn.b) / 2 * s) * z
end

local function buttonFor(win, fn)
  for _, b in ipairs(win.buttons) do
    if b.on_click == fn then return b end
  end
end

local ok, err = pcall(function()
  TheApp.config.touch_hint = false
  TheApp:loadLevel(1, "full")
  local ui = TheApp.ui
  closeInformation(ui)
  tick(5)
  closeInformation(ui)
  local sw, sh = TheApp.video:getRenderSize()
  tap(sw / 2, sh / 3)
  local panel = ui.bottom_panel
  -- (Shown from the first frame on a touch screen, without a finger on the bar.)
  for _, p in ipairs(panel.additional_panels) do p.visible = false end
  TheApp:drawFrame()
  local zp = Window.zoomOf(panel)
  if zp <= 1 then fail("bottom bar not bigger: zoom " .. zp) end
  if not panel.additional_panels[1].visible then fail("chart buttons not shown on a touch screen") end
  shot("1-bottom-bar")
  -- A finger on the town map button.
  local btn = buttonFor(panel, panel.dialogTownMap)
  if not btn then fail("no town map button") end
  tap(buttonPoint(panel, btn))
  local map = findWindow(ui, UITownMap)
  if not map then fail("a tap on the town map button did not open it") end
  map:close()
  tick(2)
  -- A pop-up: twice as big, its close button takes a tap.
  local info = UIInformation(ui, {"A message from the probe, to check that pop-ups are big enough to read and to close with a finger."})
  ui:addWindow(info)
  tick(1)
  local zi = Window.zoomOf(info)
  if zi < 2 then fail("pop-up zoom " .. zi) end
  shot("2-popup")
  local close = buttonFor(info, info.close)
  if not close then fail("no close button on the pop-up") end
  tap(buttonPoint(info, close))
  if findWindow(ui, UIInformation) then fail("a tap on the pop-up's close button did not close it") end
  -- Build room, furnish corridor, hire staff.
  local sizes = {}
  for _, d in ipairs({{"dialogBuildRoom", UIBuildRoom, "3-build"}, {"dialogFurnishCorridor", UIFurnishCorridor, "4-furnish"},
      {"dialogHireStaff", UIHireStaff, "5-hire"}}) do
    local b = buttonFor(panel, panel[d[1]])
    if not b then fail("no button " .. d[1]) end
    tap(buttonPoint(panel, b))
    local win = findWindow(ui, d[2])
    if not win then fail(d[1] .. ": a tap did not open it") end
    local z = Window.zoomOf(win)
    sizes[#sizes + 1] = ("%s x%.2f"):format(d[3]:sub(3), z)
    if z <= 1 then fail(d[1] .. ": not bigger") end
    if d[2] == UIFurnishCorridor then
      -- A finger on the second row's "+" (a bench) in the bigger window.
      local plus = {}
      for _, pb in ipairs(win.buttons) do
        if pb.sprite_index_normal == 246 then plus[#plus + 1] = pb end -- (the "+" picture)
      end
      local before = win.objects[2].qty
      tap(buttonPoint(win, plus[2]))
      if win.objects[2].qty ~= before + 1 then
        fail(("a tap on + in the bigger furnish window: %s -> %s"):format(tostring(before), tostring(win.objects[2].qty)))
      end
      sizes[#sizes] = sizes[#sizes] .. " (+ by finger)"
    end
    shot(d[3])
    win:close()
    tick(2)
  end
  -- A mouse player (no finger seen): nothing zoomed, the buttons on hover.
  TheApp.touch_seen = nil
  if Window.zoomOf(panel) ~= 1 then fail("bottom bar still zoomed without a touch screen") end
  print(("TOUCHZOOM OK: bottom bar x%.2f with its chart buttons (town map by finger); pop-up x%.2f closed by finger; %s"):format(
      zp, zi, table.concat(sizes, ", ")))
end)
if not ok then fail(err) end
os.exit(0)
