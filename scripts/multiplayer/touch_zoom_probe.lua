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

local function UITouchMenuTidy(text)
  return cth_require("dialogs.touch_menu").tidy(text)
end

local function back_key()
  TheApp:onKeyDown("AC Back", {})
  TheApp.ui:onTick()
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
  -- A change of screen size (Android: system bars, keyboard, turning the
  -- phone) must leave the bar on the screen, at the bottom (Jan, 2026-12-21:
  -- "the menu disappeared ... Nothing should make it go away").
  local function barOnScreen(when)
    local w, h = TheApp.video:getRenderSize()
    local s = TheApp.gfx:getUIScale()
    local z = Window.zoomOf(panel)
    local top, bottom = panel.y * s * z, (panel.y + panel.height) * s * z
    if top < 0 or bottom > h + 1 or bottom < h - 2 * s * z then
      fail(("bottom bar off the screen %s: rows %d-%d of %d (zoom %.2f)"):format(when, top, bottom, h, z))
    end
    local left, right = panel.x * s * z, (panel.x + panel.width) * s * z
    if left < 0 or right > w + 1 then
      fail(("bottom bar off the screen %s: columns %d-%d of %d"):format(when, left, right, w))
    end
  end
  barOnScreen("at the start")
  ui:onChangeResolution()
  TheApp:drawFrame()
  barOnScreen("after a resolution change")
  ui:onChangeResolution()
  TheApp:drawFrame()
  barOnScreen("after a second resolution change")
  if Window.zoomOf(panel) ~= zp then fail("bottom bar zoom changed by a resolution change") end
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
  -- A long briefing (SPECIALISTS'): pages with arrows, the box twice as big
  -- and above the adviser's balloon (Jan, 2026-12-21).
  local long = UIInformation(ui, {_S.multiplayer_window.level_intro_specialists})
  ui:addWindow(long)
  tick(1)
  local zl = Window.zoomOf(long)
  if not long.pages or #long.pages < 2 then fail("the long briefing is not in pages") end
  if zl < 2 then fail("long briefing zoom " .. zl) end
  local s = TheApp.gfx:getUIScale()
  local bottom = (long.y + long.height) * s * zl
  local balloon_top = sh - cth_require("touch").zoomReserve(long)
  if bottom > balloon_top + 1 then fail(("long briefing box ends at %d, below the adviser's balloon at %d"):format(bottom, balloon_top)) end
  shot("2b-long-page1")
  -- The arrows and the close button are big and apart (a finger each).
  local bs = {}
  for _, fn in ipairs({long.pageBack, long.pageOn, long.close}) do bs[#bs + 1] = buttonFor(long, fn) end
  for i, bb in ipairs(bs) do
    if bb.r - bb.x < 28 then fail("a pop-up button is only " .. (bb.r - bb.x) .. " units wide") end
    if i > 1 and bb.x - bs[i - 1].r < 12 then fail("pop-up buttons too close: " .. (bb.x - bs[i - 1].r)) end
  end
  local on = buttonFor(long, long.pageOn)
  tap(buttonPoint(long, on))
  if long.page ~= 2 then fail("a tap on the arrow did not turn the page") end
  shot("2c-long-page2")
  local back = buttonFor(long, long.pageBack)
  tap(buttonPoint(long, back))
  if long.page ~= 1 then fail("a tap on the back arrow did not go back") end
  local words_in, words_out = 0, 0
  for _ in (require("TH").stringProxy._unwrap(_S.multiplayer_window.level_intro_specialists)):gmatch("%S+") do words_in = words_in + 1 end
  local first = long.pages[1][1]
  if type(first) == "string" and first:find("LocalisedString", 1, true) then fail("page text has the proxy's name in it") end
  for _, p in ipairs(long.pages) do
    for _, t in ipairs(p) do for _ in t:gmatch("%S+") do words_out = words_out + 1 end end
  end
  if words_in ~= words_out then fail(("pages lost words: %d of %d"):format(words_out, words_in)) end
  long:close()
  tick(1)
  local paged = ("long briefing in %d pages x%.2f"):format(#long.pages, zl)
  -- Build room, furnish corridor, hire staff.
  local sizes = {}
  for _, d in ipairs({{"dialogBuildRoom", UIBuildRoom, "3-build"}, {"dialogFurnishCorridor", UIFurnishCorridor, "4-furnish"},
      {"dialogHireStaff", UIHireStaff, "5-hire"}}) do
    local b = buttonFor(panel, panel[d[1]])
    if not b then fail("no button " .. d[1]) end
    tap(buttonPoint(panel, b))
    local win = findWindow(ui, d[2])
    if not win then fail(d[1] .. ": a tap did not open it") end
    local form = win.touch_form
    if d[2] == UIHireStaff then
      local z = Window.zoomOf(win)
      sizes[#sizes + 1] = ("%s x%.2f"):format(d[3]:sub(3), z)
      if z <= 1 then fail(d[1] .. ": not bigger") end
    elseif not form then
      fail(d[1] .. ": not a finger form")
    end
    local function tapText(text, nth)
      local seen = 0
      for _, p in ipairs(form:placed(form:entries())) do
        if p.cell.text == text then
          seen = seen + 1
          if seen == (nth or 1) then return tap(p.x + p.w / 2, p.y + p.h / 2) end
        end
      end
      fail(d[1] .. ": no box " .. text)
    end
    if d[2] == UIBuildRoom then
      -- Departments, then a department's rooms (rows a finger hits apart).
      local rows = #form:entries().rows
      if rows ~= 4 then fail("build room: " .. rows .. " department rows") end
      shot(d[3])
      tapText(UITouchMenuTidy(_S.room_classes.diagnosis))
      local rooms = #form:entries().rows
      if rooms < 1 or win.category_index ~= 1 then fail("build room: the diagnosis rooms did not show") end
      shot(d[3] .. "-rooms")
      back_key()
      if win.category_index ~= 0 then fail("build room: back did not go to the departments") end
      sizes[#sizes + 1] = ("build: 4 departments, %d diagnosis rooms"):format(rooms)
    elseif d[2] == UIFurnishCorridor then
      -- A finger on the second item's "+" (a bench).
      local before = win.objects[2].qty
      tapText("+", 2)
      if win.objects[2].qty ~= before + 1 then
        fail(("a tap on + in the furnish form: %s -> %s"):format(tostring(before), tostring(win.objects[2].qty)))
      end
      shot(d[3])
      tapText("-", 2)
      if win.objects[2].qty ~= before then fail("a tap on - in the furnish form did not take it back") end
      sizes[#sizes + 1] = ("furnish: %d items, + and - by finger"):format(#win.objects)
    else
      -- Hiring: big buttons beside the window, well apart: the next person
      -- by a tap, and the cross.
      local closer = win.touch_close
      if not closer then fail("hire: no big buttons beside the window") end
      local before = win.current_index
      local nx = closer:rect("next")
      tap(nx.x + nx.size / 2, nx.y + nx.size / 2)
      if win.current_index == before and #(TheApp.world:staffPool(ui.hospital)[win.category] or {}) > 1 then
        fail("hire: a tap on the big next did not show the next person")
      end
      shot(d[3])
      local hire = closer:rect("hire")
      local cross = closer:rect("close")
      if not hire or cross.y - (hire.y + hire.size) < hire.size / 3 then fail("hire: Hire and the cross are too close") end
      sizes[#sizes] = sizes[#sizes] .. " (next, hire, close beside it)"
    end
    win:close()
    tick(2)
    if form and not form.closed then fail(d[1] .. ": its form stayed") end
  end
  -- Pinch to zoom (a player, 2026-12-21: "pinch to zoom seems to be not
  -- working"): the first finger is down and moving (it would drag the map),
  -- then SDL's pinch: spread to 1.6 times, the map zooms in about as much;
  -- lifting the finger then clicks nothing.
  local zoom0 = ui.zoom_factor
  local qx, qy = sw / 2, sh / 3
  TheApp:onMouseDown(1, qx, qy, true)
  for i = 1, 4 do TheApp:onMouseMove(qx + i * 10, qy, 10, 0, true) end
  TheApp:onPinchBegin()
  for i = 1, 5 do
    TheApp:onPinchUpdate(1.1)
    TheApp:onMouseMove(qx + 40 + i * 6, qy, 6, 0, true)
    tick(1)
  end
  TheApp:onPinchEnd()
  TheApp:onMouseUp(1, qx + 70, qy, true)
  tick(3)
  local zoomed = ui.zoom_factor / zoom0
  if zoomed < 1.4 then fail(("a pinch to 1.6x zoomed only %.2fx"):format(zoomed)) end
  TheApp:onPinchBegin()
  for _ = 1, 5 do TheApp:onPinchUpdate(1 / 1.1) end
  TheApp:onPinchEnd()
  tick(1)
  if math.abs(ui.zoom_factor - zoom0) > 0.05 then fail(("pinching back left the zoom at %.2f (was %.2f)"):format(ui.zoom_factor, zoom0)) end
  local pinched = ("a pinch zoomed %.2fx and back"):format(zoomed)

  -- Placing staff with a finger (ageekhere, 2026-12-21): held like an object.
  local profile = TheApp.world.available_staff.Nurse[1]
  local placer = UIPlaceStaff(ui, profile, 0, 0)
  ui:addWindow(placer)
  tick(1)
  local function screenOfTile(tx, ty)
    local px, py = ui:WorldToScreen(tx + 0.5, ty + 0.5)
    return px, py - 14
  end
  -- (A tile where a nurse may stand, near the screen's middle.)
  local ox0, oy0 = placer.tile_x, placer.tile_y
  local good
  for r = 0, 15 do
    for dy = -r, r do
      for dx = -r, r do
        if not good and math.max(math.abs(dx), math.abs(dy)) == r then
          placer.tile_x, placer.tile_y = ox0 + dx, oy0 + dy
          if placer:_isValidStaffPlacement() and (r >= 3) then good = {placer.tile_x, placer.tile_y} end
        end
      end
    end
  end
  placer.tile_x, placer.tile_y = ox0, oy0
  if not good then fail("no tile for a nurse near the middle") end
  local staff_before = #ui.hospital.staff
  -- A drag away from them moves the map only.
  local off_x, off_y = ui.screen_offset_x, ui.screen_offset_y
  local fx, fy = screenOfTile(ox0 - 4, oy0 + 4)
  TheApp:onMouseDown(1, fx, fy, true)
  for i = 1, 8 do TheApp:onMouseMove(fx + i * 12, fy + i * 4, 12, 4, true) end
  TheApp:onMouseUp(1, fx + 96, fy + 32, true)
  tick(3)
  if ui.screen_offset_x == off_x and ui.screen_offset_y == off_y then fail("a drag off the nurse did not move the map") end
  if placer.tile_x ~= ox0 or placer.tile_y ~= oy0 then fail("a drag off the nurse moved her") end
  -- A first tap brings her, nobody hired yet; a tap on her hires her there.
  tap(screenOfTile(good[1], good[2]))
  if placer.tile_x ~= good[1] or placer.tile_y ~= good[2] then
    fail(("a tap did not bring the nurse: %s,%s"):format(tostring(placer.tile_x), tostring(placer.tile_y)))
  end
  if #ui.hospital.staff ~= staff_before or placer.closed then fail("the first tap hired the nurse") end
  shot("6-staff-held")
  -- A drag on her moves her (the map stays).
  off_x, off_y = ui.screen_offset_x, ui.screen_offset_y
  local hx, hy = screenOfTile(good[1], good[2])
  TheApp:onMouseDown(1, hx, hy, true)
  for i = 1, 6 do TheApp:onMouseMove(hx + i * 10, hy + i * 5, 10, 5, true) end
  TheApp:onMouseUp(1, hx + 60, hy + 30, true)
  tick(1)
  if ui.screen_offset_x ~= off_x or ui.screen_offset_y ~= off_y then fail("dragging the nurse moved the map") end
  if placer.tile_x == good[1] and placer.tile_y == good[2] then fail("dragging the nurse did not move her") end
  -- Back to a good tile with a tap, then a tap on her hires her.
  tap(screenOfTile(good[1], good[2]))
  tap(screenOfTile(good[1], good[2]))
  if #ui.hospital.staff ~= staff_before + 1 then fail("a tap on the nurse did not hire her") end
  local staffed = "a nurse held, dragged and placed by finger"

  -- Saving: a finger page, the name and a gold Save first (Jan, 2026-12-21:
  -- "When I try saving the game, the menu is super small").
  do
    local save = UISaveGame(ui)
    ui:addWindow(save)
    tick(1)
    local form = save.touch_form
    if not form then fail("save: not a finger page") end
    local first_row = form:entries().rows[1]
    if not first_row or not first_row.cells[1].textbox or not first_row.cells[2].primary then
      fail("save: the first row is not the name with a gold Save")
    end
    shot("5b-save")
    save:close()
    tick(1)
    if not form.closed then fail("save: its page stayed") end
    sizes[#sizes + 1] = "save page"
  end
  -- The chart screens: as big as the screen allows, and a big close button
  -- a finger hits (Jan, 2026-12-21: "the closure button is tiny").
  local charts = {}
  for _, name in ipairs({"UIBankManager", "UIGraphs", "UIStaffManagement", "UIPolicy",
      "UIResearch", "UIProgressReport", "UITownMap"}) do
    local cls = rawget(_G, name)
    if cls then
      local win = cls(ui)
      ui:addWindow(win)
      tick(1)
      TheApp:drawFrame()
      local z = Window.zoomOf(win)
      local us = TheApp.gfx:getUIScale()
      local scr_w, scr_h = TheApp.video:getRenderSize()
      local wx, wy = win:getRealXY()
      if wx < -1 or wy < -1 or wx + win.width * us * z > scr_w + 1 then
        fail(("%s off the screen: %d,%d size %dx%d x%.2f"):format(name, wx, wy, win.width * us, win.height * us, z))
      end
      shot("chart-" .. name)
      local r = win.touch_close and win.touch_close:rect()
      if not r then fail(name .. ": no finger close button") end
      if r.size < scr_h / 10 then fail(("%s: close button %d px on a %d px screen"):format(name, r.size, scr_h)) end
      tap(r.x + r.size / 2, r.y + r.size / 2)
      if not win.closed then fail(name .. ": a tap on the close button did not close it") end
      charts[#charts + 1] = ("%s x%.2f"):format(name:gsub("^UI", ""), z)
    end
  end

  -- A mouse player (no finger seen): nothing zoomed, the buttons on hover.
  TheApp.touch_seen = nil
  if Window.zoomOf(panel) ~= 1 then fail("bottom bar still zoomed without a touch screen") end
  print(("TOUCHZOOM OK: bottom bar x%.2f with its chart buttons (town map by finger); pop-up x%.2f closed by finger; %s; %s; %s; %s; charts closed by finger: %s"):format(
      zp, zi, paged, table.concat(sizes, ", "), staffed, pinched, table.concat(charts, ", ")))
end)
if not ok then fail(err) end
os.exit(0)
