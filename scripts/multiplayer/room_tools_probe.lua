--[[ Usage: corsix-th --interpreter=scripts/multiplayer/room_tools_probe.lua --config-file=...
(CORSIXTH_SOURCE: the checkout; MP_SHOT_DIR: folder for screenshots, optional)

Quick rooms (config quick_rooms_on, dialogs/room_size.lua): starts level 1,
checks that by default they are off unless the game runs on Android, then
turns them on, opens the GP's office through the build window and checks
that its outline
starts at the minimum size, that the size buttons make it longer and shorter
along each wall direction (never below the minimum), and that windows go in
once the door is placed. Prints "ROOMTOOLS OK ..." and exits 0, else
"ROOMTOOLS FAILED". ]]

local args = {...}
local unpack_args = table.unpack or unpack
local source_dir = assert(os.getenv("CORSIXTH_SOURCE"), "Missing CORSIXTH_SOURCE")
local shot_dir = os.getenv("MP_SHOT_DIR")
assert(loadfile(source_dir .. "/CorsixTH/CorsixTH.lua"))(unpack_args(args))
assert(TheApp.good_install_folder, "Game data was not accepted")

local function fail(why)
  print("ROOMTOOLS FAILED: " .. tostring(why))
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

local ok, err = pcall(function()
  TheApp:loadLevel(1, "full")
  local ui = TheApp.ui
  local world = TheApp.world
  closeInformation(ui)
  tick(5)
  closeInformation(ui)
  world.free_build_mode = true

  -- Touch (touch.lua): a finger dragged over the map scrolls it.
  local sw, sh = TheApp.video:getRenderSize()
  local ox, oy = ui.screen_offset_x, ui.screen_offset_y
  TheApp:onMouseDown(1, sw / 2, sh / 2, true)
  for i = 1, 10 do TheApp:onMouseMove(sw / 2 - i * 15, sh / 2 - i * 5, -15, -5, true) end
  TheApp:onMouseUp(1, sw / 2 - 150, sh / 2 - 50, true)
  tick(3)
  if ui.screen_offset_x == ox and ui.screen_offset_y == oy then fail("a finger drag did not scroll the map") end
  local scrolled = ("%d,%d"):format(ui.screen_offset_x - ox, ui.screen_offset_y - oy)
  ui:scrollMap(ox - ui.screen_offset_x, oy - ui.screen_offset_y)
  local UIEditRoom = cth_require("dialogs.edit_room")
  local UIRoomSize = cth_require("dialogs.room_size")
  local gp
  for _, room in ipairs(world.available_rooms) do
    if room.id == "gp" then gp = room end
  end
  if not gp then fail("no GP room type") end
  -- The default (quick_rooms_on = [[android]]): on a computer a new room
  -- is drawn by hand as in the original, without size buttons (Jan,
  -- 2026-12-21).
  local android = require("TH").GetCompileOptions().os == "android"
  TheApp.config.quick_rooms_on = require("config_finder").config_defaults().quick_rooms_on
  local plain = UIEditRoom(ui, gp)
  plain.quick_rooms = true
  ui:addWindow(plain)
  tick(2)
  local default_shown = findWindow(ui, UIRoomSize) and true or false
  if default_shown ~= android then
    fail(("by default the size buttons %s on %s"):format(default_shown and "show" or "do not show",
        android and "Android" or "a computer"))
  end
  if not android and plain.blueprint_rect.w ~= 0 then fail("by default a computer got a start outline") end
  plain:cancel()
  tick(2)
  local default_note = android and "on by default (Android)" or "off by default on a computer"
  TheApp.config.quick_rooms_on = true
  local editor = UIEditRoom(ui, gp)
  editor.quick_rooms = true -- (as the build window does)
  ui:addWindow(editor)
  tick(2)
  local rect = editor.blueprint_rect
  local min = gp.minimum_size
  if rect.w ~= min or rect.h ~= min then fail(("start outline %dx%d, minimum %d"):format(rect.w, rect.h, min)) end
  local sizer = findWindow(ui, UIRoomSize)
  if not sizer then fail("no size buttons") end
  shot("1-start")
  local function press(axis, delta, times)
    for _ = 1, times do
      for _, b in ipairs(sizer.buttons) do
        if b.axis == axis and b.delta == delta then b:handleClick("left") end
      end
    end
  end
  -- A tap (touch.lua) on the first row's "+".
  local s = TheApp.gfx:getUIScale()
  for _, b in ipairs(sizer.buttons) do
    if b.axis == "x" and b.delta == 1 then
      local bx, by = (sizer.x + (b.x + b.r) / 2) * s, (sizer.y + (b.y + b.b) / 2) * s
      TheApp:onMouseDown(1, bx, by, true)
      TheApp:onMouseUp(1, bx, by, true)
    end
  end
  if rect.w ~= min + 1 then fail("a tap on + made the outline " .. rect.w .. " long") end
  press("x", 1, 1)
  press("y", 1, 1)
  if rect.w ~= min + 2 or rect.h ~= min + 1 then fail(("after + + / +: %dx%d"):format(rect.w, rect.h)) end
  shot("2-bigger")
  press("y", -1, 5)
  if rect.h ~= min then fail("shrunk below the minimum: " .. rect.h) end
  local w, h = rect.w, rect.h
  if not editor.confirm_button.enabled then fail("outline not valid where it starts: move the camera") end
  editor:confirm()
  tick(1)
  if editor.phase ~= "door" then fail("phase " .. tostring(editor.phase)) end
  if findWindow(ui, UIRoomSize) then fail("size buttons still open in the door phase") end
  -- The door in the middle of the north wall (as a click there does).
  editor:setDoorBlueprint(rect.x + math.floor(w / 2), rect.y, "north")
  if not editor.blueprint_door.valid then fail("door not valid") end
  editor:placeDoorBlueprint()
  tick(1)
  if editor.phase ~= "windows" then fail("phase after door " .. tostring(editor.phase)) end
  local windows = 0
  for _, col in pairs(editor.blueprint_wall_anims) do
    for _, anim in pairs(col) do
      if anim:getTag() == "window" then windows = windows + 1 end
    end
  end
  shot("3-windows")
  if windows == 0 then fail("no windows went in") end
  -- Every wall tile that can have a window has one (Jan, 2026-12-21: "It
  -- should add all the windows possible"), but the corners and the door.
  local door_x = rect.x + math.floor(w / 2)
  local sides = {
    {"north", rect.x, rect.y, 1, 0, w}, {"south", rect.x, rect.y + h - 1, 1, 0, w},
    {"west", rect.x, rect.y, 0, 1, h}, {"east", rect.x + w - 1, rect.y, 0, 1, h},
  }
  local missed = 0
  for _, side in ipairs(sides) do
    for i = 1, side[6] - 2 do
      local x, y = side[2] + side[4] * i, side[3] + side[5] * i
      -- (Beside the door too: Jan, 2026-12-21, "The windows are missing
      -- (1-2) next to the door".)
      if not (side[1] == "north" and x == door_x) then
        editor:setWindowBlueprint(x, y, side[1])
        if editor.blueprint_window.valid then missed = missed + 1 end
      end
    end
  end
  editor:setWindowBlueprint(nil, nil, nil)
  if missed > 0 then fail(missed .. " wall tiles could still take a window") end

  -- Furnishing: taps on the touch bar's Menu and on the rotate button are
  -- theirs; they place nothing (Jan, 2026-12-21: the object went under the
  -- buttons instead). It starts with the room in the middle of the screen
  -- (ageekhere's idea, without a camera lock).
  ui:scrollMap(-300, -200)
  editor:confirm()
  tick(2)
  if editor.phase ~= "objects" then fail("phase after windows " .. tostring(editor.phase)) end
  local sw2, sh2 = TheApp.video:getRenderSize()
  local cx, cy = ui:WorldToScreen(rect.x + w / 2, rect.y + h / 2)
  if math.abs(cx - sw2 / 2) > sw2 / 10 or math.abs(cy - sh2 / 2) > sh2 / 10 then
    fail(("room not in the middle when furnishing starts: %d,%d on %dx%d"):format(cx, cy, sw2, sh2))
  end
  local centred = ("room centred (%d,%d)"):format(math.floor(cx), math.floor(cy))
  local UITouchBar = cth_require("dialogs.touch_bar")
  local UITouchRotate = cth_require("dialogs.touch_rotate")
  local UITouchMenu = cth_require("dialogs.touch_menu")
  local bar, rotate = findWindow(ui, UITouchBar), findWindow(ui, UITouchRotate)
  if not bar then fail("no touch bar") end
  if not rotate or not rotate.visible then fail("no rotate button while furnishing") end
  local function objects_left()
    local n = 0
    for _, o in ipairs(editor.objects) do n = n + (o.qty or 1) end
    return n
  end
  local before, turn = objects_left(), editor.object_orientation
  local function tapButton(win)
    local b = win.buttons[1]
    local bx, by = (win.x + (b.x + b.r) / 2) * s, (win.y + (b.y + b.b) / 2) * s
    TheApp:onMouseMove(bx, by, 0, 0, true)
    TheApp:onMouseDown(1, bx, by, true)
    TheApp:onMouseUp(1, bx, by, true)
    tick(1)
  end
  tapButton(rotate)
  if objects_left() ~= before then fail("a tap on rotate placed an object") end
  if editor.object_orientation == turn then fail("a tap on rotate did not turn the object") end
  tapButton(bar)
  if objects_left() ~= before then fail("a tap on Menu placed an object") end
  local menu = findWindow(ui, UITouchMenu)
  if not menu then fail("a tap on Menu while furnishing did not open the menu") end
  shot("4-menu-while-furnishing")
  menu:close()

  -- A finger places an object in two taps; a drag moves only the map (a
  -- player, 2026-12-21: "it fights with moving the camera").
  local cell0x, cell0y = editor.object_cell_x, editor.object_cell_y
  local left0 = objects_left()
  -- (Furnishing starts with the first object in the middle of the room,
  -- UIPlaceObjects:_touchBringObject: a finger on it would drag it, so the
  -- drag starts outside the room.)
  if not cell0x or cell0x < rect.x or cell0x >= rect.x + w then
    fail(("the first object is not in the room when furnishing starts: %s,%s"):format(tostring(cell0x), tostring(cell0y)))
  end
  local mx, my = ui:WorldToScreen(rect.x - 3 + 0.5, rect.y + math.floor(h / 2) + 0.5)
  local drag_ox, drag_oy = ui.screen_offset_x, ui.screen_offset_y
  TheApp:onMouseDown(1, mx, my, true)
  for i = 1, 8 do TheApp:onMouseMove(mx + i * 12, my + i * 4, 12, 4, true) end
  TheApp:onMouseUp(1, mx + 96, my + 32, true)
  tick(5)
  if objects_left() ~= left0 then fail("a drag put the object down") end
  if ui.screen_offset_x == drag_ox and ui.screen_offset_y == drag_oy then fail("the map did not move: locked?") end
  if editor.object_cell_x ~= cell0x or editor.object_cell_y ~= cell0y then
    fail(("a drag moved the object: %s,%s -> %s,%s"):format(tostring(cell0x), tostring(cell0y),
        tostring(editor.object_cell_x), tostring(editor.object_cell_y)))
  end
  -- A first tap away from the object brings it there (a spot where it can
  -- stand, away from it); a second tap on the same spot puts it down.
  local moved = false
  for _, t in ipairs({{rect.x + 1, rect.y + 1}, {rect.x + 1, rect.y + h - 2}, {rect.x + w - 2, rect.y + h - 2},
      {rect.x + w - 2, rect.y + 1}}) do
    local before_x, before_y = editor.object_cell_x, editor.object_cell_y
    mx, my = ui:WorldToScreen(t[1] + 0.5, t[2] + 0.5)
    TheApp:onMouseDown(1, mx, my, true)
    TheApp:onMouseUp(1, mx, my, true)
    tick(1)
    if objects_left() ~= left0 then fail("the first tap put the object down") end
    moved = moved or editor.object_cell_x ~= before_x or editor.object_cell_y ~= before_y
    if moved and editor.object_blueprint_good then break end
  end
  shot("5-first-tap")
  if not moved then fail("a first tap did not bring the object") end
  if not editor.object_blueprint_good then fail("the object cannot stand where the first tap brought it") end
  TheApp:onMouseDown(1, mx, my, true)
  TheApp:onMouseUp(1, mx, my, true)
  tick(1)
  if objects_left() ~= left0 - 1 then fail("the second tap did not put the object down") end
  shot("6-second-tap")
  local placed = ("%s; drag kept it, first tap moved it (%s), second put it down"):format(centred, tostring(moved))

  -- A finger that starts on the object drags it; a tap on it puts it down;
  -- dragged to the screen's edge, the map scrolls under it (ageekhere,
  -- 2026-12-21). Touch.tick runs the edge scrolling, as every app tick does.
  local Touch = cth_require("touch")
  local function screenOf(tx, ty) return ui:WorldToScreen(tx + 0.5, ty + 0.5) end
  local function tapTile(tx, ty)
    local sx, sy = screenOf(tx, ty)
    TheApp:onMouseDown(1, sx, sy, true)
    TheApp:onMouseUp(1, sx, sy, true)
    tick(1)
  end
  local function dragFrom(tx, ty, ex, ey, hold)
    local sx, sy = screenOf(tx, ty)
    TheApp:onMouseDown(1, sx, sy, true)
    for i = 1, 10 do
      local px, py = sx + (ex - sx) * i / 10, sy + (ey - sy) * i / 10
      TheApp:onMouseMove(px, py, (ex - sx) / 10, (ey - sy) / 10, true)
    end
    for _ = 1, hold or 0 do Touch.tick(TheApp) end
    TheApp:onMouseUp(1, ex, ey, true)
    tick(2)
  end
  local ax, ay = rect.x + 1, rect.y + 1
  tapTile(ax, ay)
  local left1 = objects_left()
  if editor.object_cell_x ~= ax or editor.object_cell_y ~= ay then
    -- (the object's own anchor may differ from the tapped tile)
    ax, ay = editor.object_cell_x, editor.object_cell_y
  end
  local off_x, off_y = ui.screen_offset_x, ui.screen_offset_y
  -- (Drag targets away from the door, in the north wall's middle; the first
  -- where the object can stand.)
  local targets = {{rect.x + w - 2, rect.y + h - 2}, {rect.x + 1, rect.y + h - 2},
    {rect.x + w - 2, rect.y + h - 3}, {rect.x + 2, rect.y + h - 2}}
  local from_x, from_y = ax, ay
  for _, b in ipairs(targets) do
    local ex, ey = screenOf(b[1], b[2])
    dragFrom(from_x, from_y, ex, ey)
    if objects_left() ~= left1 then fail("dragging the object put it down") end
    if ui.screen_offset_x ~= off_x or ui.screen_offset_y ~= off_y then fail("dragging the object moved the map") end
    if editor.object_cell_x == from_x and editor.object_cell_y == from_y then fail("dragging the object did not move it") end
    from_x, from_y = editor.object_cell_x, editor.object_cell_y
    if editor.object_blueprint_good then break end
  end
  shot("7-dragged")
  if not editor.object_blueprint_good then fail("the object cannot stand anywhere it was dragged") end
  tapTile(editor.object_cell_x, editor.object_cell_y)
  if objects_left() ~= left1 - 1 then fail("a tap on the object did not put it down") end
  -- The next object, dragged to the left edge and held there.
  local left2 = objects_left()
  if left2 > 0 then
    tapTile(rect.x + 1, rect.y + 1)
    local hx, hy = editor.object_cell_x, editor.object_cell_y
    off_x, off_y = ui.screen_offset_x, ui.screen_offset_y
    local _, sh3 = TheApp.video:getRenderSize()
    dragFrom(hx, hy, 6, sh3 / 2, 20)
    if objects_left() ~= left2 then fail("dragging the object to the edge put it down") end
    if ui.screen_offset_x == off_x and ui.screen_offset_y == off_y then fail("the map did not scroll at the edge") end
    shot("8-edge")
    placed = placed .. ("; drag on the object moved it, a tap put it down, the edge scrolled the map by %d,%d"):format(
        math.floor(ui.screen_offset_x - off_x), math.floor(ui.screen_offset_y - off_y))
  end

  -- An item bought while furnishing comes into the room at once, so a finger
  -- drags it and the map stays (ageekhere, 2026-12-21: "if you buy an extra
  -- item it unlocks the camera").
  editor:purchaseItems()
  tick(1)
  local shop = findWindow(ui, UIFurnishCorridor)
  if not shop then fail("no shop window for extra items") end
  shop:purchaseItem(1, 1)
  shop:confirm()
  tick(2)
  if not editor.place_objects or #editor.objects == 0 then fail("the bought item is not to be placed") end
  local bx2, by2 = editor.object_cell_x, editor.object_cell_y
  if not bx2 or bx2 < rect.x or bx2 >= rect.x + w or by2 < rect.y or by2 >= rect.y + h then
    fail(("the bought item is not in the room: %s,%s"):format(tostring(bx2), tostring(by2)))
  end
  shot("9-bought-item")
  local off_bx, off_by = ui.screen_offset_x, ui.screen_offset_y
  local tx, ty = rect.x + 1, rect.y + h - 2
  if tx == bx2 and ty == by2 then tx = rect.x + w - 2 end
  dragFrom(bx2, by2, screenOf(tx, ty))
  if ui.screen_offset_x ~= off_bx or ui.screen_offset_y ~= off_by then fail("dragging the bought item moved the map") end
  if editor.object_cell_x == bx2 and editor.object_cell_y == by2 then fail("dragging the bought item did not move it") end
  placed = placed .. "; a bought item came into the room and a finger dragged it"
  -- Another item picked from the list (as a tap on its row) comes onto the
  -- map at once (ageekhere: "you click select the item it does not show").
  if #editor.objects > 1 then
    local other = editor.active_index == 1 and 2 or 1
    editor.object_cell_x, editor.object_cell_y = nil, nil
    editor.place_objects = true
    editor:setActiveIndex(other)
    local lx, ly = editor.object_cell_x, editor.object_cell_y
    if not lx or lx < rect.x or lx >= rect.x + w or ly < rect.y or ly >= rect.y + h then
      fail(("an item picked from the list is not on the map: %s,%s"):format(tostring(lx), tostring(ly)))
    end
    placed = placed .. "; an item picked from the list came onto the map"
  end

  -- Cancelling a new room takes its size buttons with it, also when the
  -- editor only goes off the screen (multiplayer, mp_room_builder.hide).
  editor:close()
  tick(2)
  for round = 1, 2 do
    local other = UIEditRoom(ui, gp)
    other.quick_rooms = true
    ui:addWindow(other)
    tick(2)
    if not findWindow(ui, UIRoomSize) then fail("no size buttons on a new room") end
    if round == 1 then other:cancel() else ui:removeWindow(other) end
    tick(2)
    if findWindow(ui, UIRoomSize) then fail(round == 1 and "size buttons left after cancel" or
        "size buttons left after the editor went off the screen") end
  end
  shot("7-after-cancel")

  -- Settings > Accessibility: the two switches (ageekhere, Argus,
  -- 2026-12-21). Touch controls off: a finger is the mouse, the finger's bar
  -- goes; quick rooms: the button says on or off and flips the setting.
  local UIAccessibility = cth_require("dialogs.resizables.menu_list_dialogs.accessibility")
  TheApp.config.quick_rooms_on = "android"
  ui:addWindow(UIAccessibility(ui, "menu"))
  tick(2)
  local acc = findWindow(ui, UIAccessibility)
  if not acc or not acc.buttons.touch_controls or not acc.buttons.quick_rooms_on then fail("no switches in Accessibility") end
  local on_text, off_text = tostring(_S.options_window.option_on), tostring(_S.options_window.option_off)
  local function label(button) return tostring(button.panel_for_sprite and button.panel_for_sprite.label or "") end
  if label(acc.buttons.touch_controls) ~= on_text then fail("touch controls not shown on: " .. label(acc.buttons.touch_controls)) end
  local quick_default = android and on_text or off_text
  if label(acc.buttons.quick_rooms_on) ~= quick_default then
    fail(("quick rooms shown %s, want %s"):format(label(acc.buttons.quick_rooms_on), quick_default))
  end
  shot("8-accessibility")
  acc.buttons.touch_controls:handleClick("left")
  tick(2)
  if TheApp.config.touch_controls ~= false then fail("touch controls did not turn off") end
  if TheApp.touch_seen then fail("touch controls off, the game still counts a touch screen") end
  if UITouchBar and findWindow(ui, UITouchBar) then fail("touch controls off, the finger's bar stayed") end
  acc = findWindow(ui, UIAccessibility)
  if not acc or label(acc.buttons.touch_controls) ~= off_text then fail("touch controls not shown off") end
  shot("9-touch-off")
  -- A finger now (on the window's frame): a click as the mouse makes it,
  -- nothing of the finger's.
  local fx, fy = (acc.x + 4) * s, (acc.y + 4) * s
  TheApp:onMouseDown(1, fx, fy, true)
  TheApp:onMouseUp(1, fx, fy, true)
  tick(2)
  if TheApp.touch_seen or TheApp.touch then fail("touch controls off, a finger still went to touch.lua") end
  if UITouchBar and findWindow(ui, UITouchBar) then fail("touch controls off, a finger opened the bar") end
  acc = findWindow(ui, UIAccessibility)
  if acc then
    acc.buttons.quick_rooms_on:handleClick("left")
    tick(2)
  end
  if TheApp.config.quick_rooms_on ~= not android then fail("the quick rooms switch did not flip: " .. tostring(TheApp.config.quick_rooms_on)) end
  acc = findWindow(ui, UIAccessibility)
  if acc then
    acc.buttons.touch_controls:handleClick("left")
    tick(2)
  end
  if TheApp.config.touch_controls ~= true then fail("touch controls did not turn on again") end
  acc = findWindow(ui, UIAccessibility)
  if acc then acc:close() end
  local switches = "Accessibility switches work (touch off: a finger is the mouse)"
  print(("ROOMTOOLS OK: quick rooms %s; finger scrolled %s; started %dx%d, grew to %dx%d, %d windows; Menu and rotate taps while furnishing; size buttons go with a cancel; %s"):format(
      default_note, scrolled, min, min, w, h, windows, placed) .. "; " .. switches)
end)
if not ok then fail(err) end
os.exit(0)
