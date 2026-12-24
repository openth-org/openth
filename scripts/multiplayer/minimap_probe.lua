--[[ Usage: corsix-th --interpreter=scripts/multiplayer/minimap_probe.lua --config-file=...
(CORSIXTH_SOURCE: the checkout; MP_SHOT_DIR: folder for screenshots, optional;
MP_SAVE: a saved game to look at instead of level 1; MP_TOUCH=1: by finger)

The mini-map (minimap.lua): a click moves the view there, a drag on the
rectangle moves it without a jump, zooming out makes the rectangle bigger, a
bench being placed is not put down by a click on it, a new room shows after a
moment, and OPTIONS > MINI-MAP takes it away. Prints "MINIMAP OK ..." and
exits 0, else "MINIMAP FAILED". ]]

local args = {...}
local unpack_args = table.unpack or unpack
local source_dir = assert(os.getenv("CORSIXTH_SOURCE"), "Missing CORSIXTH_SOURCE")
local shot_dir = os.getenv("MP_SHOT_DIR")
local touch = os.getenv("MP_TOUCH") == "1" or nil
assert(loadfile(source_dir .. "/CorsixTH/CorsixTH.lua"))(unpack_args(args))
assert(TheApp.good_install_folder, "Game data was not accepted")
local Minimap = cth_require("minimap")

local function fail(why)
  print("MINIMAP FAILED: " .. tostring(why))
  os.exit(1)
end

local function shot(name)
  TheApp:drawFrame()
  TheApp:drawFrame()
  if not shot_dir then return end
  local path = ("%s/%s.png"):format(shot_dir, name)
  local ok, err = TheApp.video:takeScreenshot(path)
  print(ok and ("SHOT " .. path) or ("SHOT FAILED " .. tostring(err)))
end

local function closeWindows(ui)
  for i = #(ui.windows or {}), 1, -1 do
    local win = ui.windows[i]
    if class.is(win, UIInformation) or class.is(win, UIFax) then win:close() end
  end
end

local function centre(ui)
  local x, y, w, h = Minimap.viewRect(ui, Minimap.rect(ui))
  return x + w / 2, y + h / 2, w, h
end

local function near(a, b, by) return math.abs(a - b) <= by end

local function down(x, y) TheApp:onMouseDown(1, x, y, touch) end
local function move(x, y) TheApp:onMouseMove(x, y, 0, 0, touch) end
local function up(x, y) TheApp:onMouseUp(1, x, y, touch) end

local ok, err = pcall(function()
  local save = os.getenv("MP_SAVE")
  if save then
    local loaded, why = pcall(LoadGameFile, save)
    if not loaded then fail(why) end
  else
    TheApp:loadLevel(1, "full")
  end
  local ui = TheApp.ui
  ui:setZoom(tonumber(os.getenv("MP_ZOOM")) or 1, false) -- (a save may start zoomed in)
  for _ = 1, 5 do ui:onTick() end
  closeWindows(ui)
  if touch then -- (the finger's bigger bar and buttons)
    TheApp:onMouseDown(1, 400, 100, true)
    TheApp:onMouseUp(1, 400, 100, true)
    closeWindows(ui)
  end
  TheApp:drawFrame()
  -- (A picture of the whole screen, and what the level's people make of it.)
  shot("1-start")
  if not Minimap.isShown(ui) then fail("not shown") end
  local clock = os.clock
  Minimap.forget()
  local t = clock()
  Minimap.update(ui)
  local whole = clock() - t

  -- A click: the view goes there.
  local r = Minimap.rect(ui)
  local sw, sh = TheApp.video:getRenderSize()
  if r.x < 0 or r.y < 0 or r.x + r.w > sw or r.y + r.h > sh then fail("off the screen") end
  local vx, _, vw = Minimap.viewRect(ui, r)
  local tx, ty = r.x + r.w * 0.5, r.y + r.h * 0.5
  if vx + vw / 2 > tx then tx = math.max(r.x + 2, math.min(tx, vx - 4)) else tx = math.min(r.x + r.w - 3, math.max(tx, vx + vw + 4)) end
  move(tx, ty)
  down(tx, ty)
  up(tx, ty)
  local cx, cy, w, h = centre(ui)
  if not near(cx, tx, 1) or not near(cy, ty, 1) then
    fail(("click at %.1f,%.1f shows %.1f,%.1f"):format(tx, ty, cx, cy))
  end
  -- A drag from off its middle: no jump, then as far as the pointer.
  -- (Towards the middle of the picture: a big view's rectangle may stick out.)
  local gx = cx + w * (cx > r.x + r.w / 2 and -0.3 or 0.3)
  local gy = cy + h * (cy > r.y + r.h / 2 and -0.3 or 0.3)
  down(gx, gy)
  local jx, jy = centre(ui)
  if not near(jx, cx, 1) or not near(jy, cy, 1) then fail("the rectangle jumped when taken") end
  for i = 1, 10 do move(gx + i * 2, gy - i) end
  up(gx + 20, gy - 10)
  local mx, my = centre(ui)
  if not near(mx, cx + 20, 1.5) or not near(my, cy - 10, 1.5) then
    fail(("drag by 20,-10 moved it by %.1f,%.1f"):format(mx - cx, my - cy))
  end
  move(gx - 30, gy)
  local nx = centre(ui)
  if not near(nx, mx, 0.1) then fail("still dragged after the button came up") end
  shot("2-dragged")

  -- Zoomed out and in: the rectangle grows and shrinks.
  ui:setZoom(math.max(ui:calculateMinimumZoom(), 0.6), false)
  local _, _, w_out = centre(ui)
  shot("3-out")
  ui:setZoom(2, false)
  local _, _, w_in = centre(ui)
  ui:setZoom(1, false)
  if not (w_out > w and w_in < w) then fail(("rectangle %.1f, out %.1f, in %.1f"):format(w, w_out, w_in)) end

  -- The watch stands clear of it and of a phone's buttons.
  local watch = UIWatch(ui, "initial_opening")
  ui:addWindow(watch)
  shot("5-watch")
  local s = TheApp.gfx:getUIScale()
  local function meets(x, y, rw, rh)
    return watch.x * s < x + rw and x < (watch.x + watch.width) * s and
        watch.y * s < y + rh and y < (watch.y + watch.height) * s
  end
  if meets(r.x, r.y, r.w, r.h) then fail("the watch is on it") end
  local bar = UITouchBar and ui:getWindow(UITouchBar)
  if bar and meets(bar.x * s, bar.y * s, bar.width * s, bar.height * s) then fail("the watch is on the touch bar") end
  if watch.x < 0 or watch.y < 0 or (watch.y + watch.height) * s > sh then fail("the watch is off the screen") end
  -- It makes way again when the mini-map moves: put away, the watch goes to
  -- its old corner; back in its own, the watch leaves it.
  local wx, wy = watch.x, watch.y
  TheApp.config.minimap_place = "top_right"
  ui:onTick()
  if watch.x_original ~= 20 or watch.y_original ~= -100 then fail("the watch did not go to the free corner") end
  shot("5-watch-away")
  TheApp.config.minimap_place = "bottom_left"
  ui:onTick()
  if watch.x ~= wx or watch.y ~= wy or meets(r.x, r.y, r.w, r.h) then fail("the watch is on it again") end
  -- (One the player dragged stays there.)
  watch:setPosition(0.5, 0.5)
  TheApp.config.minimap_place = "top_right"
  ui:onTick()
  if watch.x_original ~= 0.5 then fail("a dragged watch was moved") end
  TheApp.config.minimap_place = "bottom_left"
  watch:close()

  -- The chat: its lines beside a phone's Menu and Chat buttons, and the
  -- history scrolled by a finger on its text (by a mouse the window moves).
  local history = {}
  for i = 1, 60 do
    history[i] = {text = "Janos: line " .. i, colour = {30, 60, 155}, time = ("10:%02d"):format(i % 60)}
  end
  local session = TheApp.mp_session
  TheApp.mp_session = {lobby = {chat_history = history, chat_history_count = 60}}
  if touch then UITouchBar.remake(ui) end -- (with its Chat button)
  local win = UIMultiplayerChatHistory(ui)
  TheApp.mp_session = session
  local chat = UIMultiplayerChat(ui)
  ui:addWindow(chat)
  for i = 1, 6 do chat:add("Janos: a line of chat that should show whose it is, number " .. i, false, {30, 60, 155}) end
  shot("8-chat")
  -- (Full screen keeps the window's size in the config: a phone's is 800 wide.
  -- The lines are as wide as the screen allows all the same.)
  local config_w = TheApp.config.width
  TheApp.config.width = 800
  TheApp:drawFrame()
  TheApp.config.width = config_w
  local last = chat.lines[#chat.lines]
  local wide = math.min(560 * s, sw / (chat._zoom or 1) - 120 * s)
  if #last.rows > 1 and last.rows_w < wide then
    fail(("a chat line in %d rows of %d pixels on a screen %d wide"):format(#last.rows, last.rows_w, sw))
  end
  chat:add(("Janos: a long line that takes several rows of the screen, as some do. "):rep(4), false, {30, 60, 155})
  shot("8-chat-long")
  TheApp.config.minimap_place = "top_left"
  shot("8-chat-top-left")
  TheApp.config.minimap_place = "bottom_left"
  chat:close()
  ui:addWindow(win)
  TheApp:drawFrame()
  local px, py = win:getRealXY()
  local k = s * (win._zoom or 1)
  local fx, fy = px + 200 * k, py + 120 * k
  local first, x0, y0 = win.scrollbar.value, win.x, win.y
  move(fx, fy)
  down(fx, fy)
  move(fx, fy + 40 * k)
  move(fx, fy + 80 * k)
  up(fx, fy + 80 * k)
  if touch then
    if win.x ~= x0 or win.y ~= y0 then fail("the finger moved the chat history's window") end
    if win.scrollbar.value ~= first - 5 then
      fail(("a finger over five rows took the chat history from %d to %d"):format(first, win.scrollbar.value))
    end
    move(fx, fy)
    if win.scrollbar.value ~= first - 5 then fail("the text still follows a lifted finger") end
    down(fx, fy)
    move(fx, fy - 3000)
    up(fx, fy - 3000)
    if win.scrollbar.value ~= first then fail("the chat history went past its end") end
    down(fx, fy)
    move(fx, fy + 100 * k)
    up(fx, fy + 100 * k)
  elseif win.x == x0 and win.y == y0 then
    fail("the mouse no longer moves the chat history's window")
  end
  shot("9-history")
  win:close()
  TheApp.runtime_config.window_position = nil

  -- A bench being placed: a click on the mini-map puts none down.
  local place = UIPlaceObjects(ui, {{object = TheApp.objects["bench"], qty = 1}})
  ui:addWindow(place)
  move(tx, ty)
  down(tx, ty)
  up(tx, ty)
  if not place.objects[1] or place.objects[1].qty ~= 1 then fail("a click placed the bench") end
  place:close()

  -- Something new on the map shows soon.
  local before = Minimap.state.bitmap
  local th = TheApp.map.th
  local camera_x, camera_y = th:getCameraTile(1)
  camera_x, camera_y = math.floor(camera_x), math.floor(camera_y)
  local old = {th:getCell(camera_x, camera_y)}
  th:setCell(camera_x, camera_y, 1, 24)
  local frames, worst = 0, 0
  local sdl = require("sdl")
  local from = sdl.getTicks()
  while Minimap.state.bitmap == before and sdl.getTicks() - from < 5000 do
    t = clock()
    Minimap.update(ui)
    worst = math.max(worst, clock() - t)
    frames = frames + 1
  end
  local seen_after = sdl.getTicks() - from
  th:setCell(camera_x, camera_y, 1, old[1])
  if Minimap.state.bitmap == before then fail("a changed tile never showed") end

  -- The other corners (OPTIONS > MINI-MAP), then dragged by its handle and
  -- let go in the middle, and back to a corner.
  local save_config, saved = TheApp.saveConfig, 0
  TheApp.saveConfig = function() saved = saved + 1 end -- (not into the config file)
  local function on_screen(what)
    local at = Minimap.rect(ui)
    if at.x < 0 or at.y < 0 or at.x + at.w > sw or at.y + at.h > sh then fail(what .. ": off the screen") end
    return at
  end
  for _, corner in ipairs({"top_left", "top_right", "bottom_right"}) do
    TheApp.config.minimap_place = corner
    local at = on_screen(corner)
    if corner:find("right") and at.x < sw / 2 - at.w or corner:find("top") and at.y > sh / 2 then fail(corner) end
    shot("6-" .. corner)
  end
  TheApp.config.minimap_place = "bottom_left"
  local at = Minimap.rect(ui)
  local hx, hy = at.x + at.w / 2, at.y - 5 * s
  local vx0, vy0 = ui.screen_offset_x, ui.screen_offset_y
  down(hx, hy)
  for i = 1, 10 do move(hx + (sw / 2 - hx) * i / 10, hy + (sh / 3 - hy) * i / 10) end
  up(sw / 2, sh / 3)
  local there = on_screen("dragged")
  if not near(there.x + there.w / 2, sw / 2, 4) or not near(there.y - 5 * s, sh / 3, 4) then
    fail(("dragged to %d,%d, it is at %d,%d"):format(sw / 2, sh / 3, there.x + there.w / 2, there.y - 5 * s))
  end
  if ui.screen_offset_x ~= vx0 or ui.screen_offset_y ~= vy0 then fail("the view moved with the mini-map") end
  if saved ~= 1 or not TheApp.config.minimap_place:find("^[%d.]+ [%d.]+$") then fail("the place was not kept") end
  shot("7-moved")
  hx, hy = there.x + there.w / 2, there.y - 5 * s
  down(hx, hy)
  move(hx - 10, hy + 10)
  move(at.x + at.w / 2 + 6, at.y - 5 * s - 6)
  up(at.x + at.w / 2 + 6, at.y - 5 * s - 6)
  if TheApp.config.minimap_place ~= "bottom_left" then fail("not back in its corner: " .. TheApp.config.minimap_place) end
  TheApp.saveConfig = save_config

  -- OPTIONS > MINI-MAP.
  TheApp.config.minimap = false
  if Minimap.hit(ui, tx, ty) then fail("switched off, but it still takes clicks") end
  shot("4-off")
  TheApp.config.minimap = true
  print(("MINIMAP OK: %dx%d at %d,%d of %dx%d; first picture %.0f ms, longest frame %.1f ms, change shown after %d ms")
      :format(r.w, r.h, r.x, r.y, sw, sh, whole * 1000, worst * 1000, seen_after))
end)
if not ok then fail(err) end
os.exit(0)
