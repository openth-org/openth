--[[ Copyright (c) 2010 Sjors Gielen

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

local TH = require("TH")
local UIInformation = cth_require("dialogs.information")
local UIFullscreen = cth_require("dialogs.fullscreen")

--! Town map fullscreen window (purchase land, set radiator levels, map overview).
class "UITownMap" (UIFullscreen)

---@class UITownMap: UIFullscreen
---@operator call: UITownMap
local UITownMap = _G["UITownMap"] ---@type UITownMap

function UITownMap:UITownMap(ui)
  self:UIFullscreen(ui)

  local app = self.ui.app
  local gfx = app.gfx
  self.app = app

  if not pcall(function()
    local palette = gfx:getPalette("Town01V.pal")

    self.background = gfx:loadRaw("Town01V", 640, 480, "QData", "QData", "Town01V.pal", true)
    self.info_font  = gfx:loadFontAndSpriteTable("QData", "Font34V", false, palette, { apply_ui_scale = true })
    self.city_font = gfx:loadFontAndSpriteTable("QData", "Font31V", false, palette, { apply_ui_scale = true })
    self.money_font = gfx:loadFontAndSpriteTable("QData", "Font05V", nil, nil, { apply_ui_scale = true })
    self.panel_sprites = gfx:loadSpriteTable("QData", "Town02V", true, palette)
  end) then
    ui:addWindow(UIInformation(ui, {_S.errors.dialog_missing_graphics}))
    self:close()
    return
  end

  self.default_button_sound = "selectx.wav"
  self.default_buy_sound    = "buy.wav"

  local config = self:initRuntimeConfig()

  -- A list of areas in the town, including the owner.
  -- In single player there are only bought and available areas, in multiplayer
  -- areas are owned by players and when a player wants to buy a piece of
  -- terrain, an auction is started.
  -- TODO display the areas, in the right color
  -- TODO display everything in the areas
  -- TODO multiplayer mode

  -- NB: original TH closed the town map on right click of balance button.
  -- This is likely a bug and we do not copy this behavior.
  self:addPanel(0, 30,  420):makeButton(0, 0, 200, 50, 0, self.bankManager, nil, self.bankStats):setTooltip(_S.tooltip.town_map.balance)
  self:addPanel(0, 594, 437):makeButton(0, 0, 26, 26, 8, self.close):setTooltip(_S.tooltip.town_map.close)
  self:addPanel(0, 171, 315):makeButton(0, 0, 20, 20, 6, self.increaseHeat):setTooltip(_S.tooltip.town_map.heat_inc)
  self:addPanel(0, 70,  314):makeButton(0, 0, 20, 20, 7, self.decreaseHeat):setTooltip(_S.tooltip.town_map.heat_dec)

  -- add the toggle buttons
  local function toggle_button(sprite, x, y, option, str)
    local panel = self:addPanel(sprite, x, y)
    local btn = panel:makeToggleButton(0, 0, 46, 46, 0, --[[persistable:town_map_config_button]] function(_, state)
      app.runtime_config.town_dialog[option] = state
    end):setTooltip(str)
    btn:setToggleState(config[option])
  end
  toggle_button(1, 140,  37, "people_enabled", _S.tooltip.town_map.people)
  toggle_button(2, 140,  89, "plants_enabled", _S.tooltip.town_map.plants)
  toggle_button(3, 140, 141, "fire_ext_enabled", _S.tooltip.town_map.fire_extinguishers)
  toggle_button(4, 140, 193, "objects_enabled", _S.tooltip.town_map.objects)
  toggle_button(5, 140, 246, "radiators_enabled", _S.tooltip.town_map.radiators)

  self:makeTooltip(_S.tooltip.town_map.heat_level, 94, 318, 167, 331)
  self:makeTooltip(_S.tooltip.town_map.heating_bill, 72, 351, 167, 374)
end

function UITownMap:initRuntimeConfig()
  -- config is a *runtime* configuration list; re-instantiations of the dialog
  -- share the same values, but it's not saved across saves or sessions
  local config = self.app.runtime_config.town_dialog
  if config == nil then
    config = {}
    self.app.runtime_config.town_dialog = config
    config.people_enabled = true
    config.plants_enabled = true
    config.fire_ext_enabled = true
    config.objects_enabled = true
    config.radiators_enabled = true
  end
  return config
end

function UITownMap:close()
  UIFullscreen.close(self)
  local UIBottomPanel = cth_require("dialogs.bottom_panel")
  self.ui:getWindow(UIBottomPanel):updateButtonStates()
end

local flag_cache = {}
--! Pixels per map tile (unscaled): 3 on Theme Hospital's 128 x 128 maps,
--! fewer on bigger ones (2 at 192, 1 at 256), so the map keeps its 384
--! pixels (the same as the engine's drawing, th_lua_ui.cpp).
--! Pixels per tile before the UI scale: the map fills 384 of them whatever
--! its size (3 on a 128 x 128 map, 1.5 on a 256 x 256 one), as
--! th_lua_ui.cpp l_town_map_draw draws it (tile i starts at i * 384 * scale
--! / size, whole pixels; Jan, 2026-11-15: MOUNT EVEREST filled two thirds of
--! the square at 1 pixel a tile).
function UITownMap:tilePixels()
  local map = self.ui.app.map
  return 384 / math.max(map.width or 128, map.height or 128)
end

--! A screen position as the whole pixel the engine draws it at (drawRect
--! takes no others; a hair over for numbers like 2.9999999).
local function whole_px(v)
  return math.floor(v + 1e-6)
end

-- Multiplayer: the size of the buttons on the player's plots and of the
-- auction badge on plots for sale (pixels before the UI scale; Jan,
-- 2026-11-13: the same size, they were 9 and 13).
local BUTTON = 13

-- Their pictures, BUTTON - 2 pixels square inside a dark border: "X"
-- ink, as runs {column, row, length} from 0 (icon_runs).
local SELL_ICON = {
  "...........",
  ".XX.....XX.",
  ".XXX...XXX.",
  "..XXX.XXX..",
  "...XXXXX...",
  "....XXX....",
  "...XXXXX...",
  "..XXX.XXX..",
  ".XXX...XXX.",
  ".XX.....XX.",
  "...........",
}
local GIVE_ICON = {
  "...........",
  "......X....",
  "......XX...",
  "......XXX..",
  ".XXXXXXXXX.",
  ".XXXXXXXXXX",
  ".XXXXXXXXX.",
  "......XXX..",
  "......XX...",
  "......X....",
  "...........",
}
local GAVEL_ICON = {
  ".....X.....",
  "....XXX....",
  "...XXXXX...",
  "..XXXXX....",
  ".XXXXX.....",
  "XXXXXX.....",
  ".XXX..X....",
  "..X....X...",
  "........X..",
  ".........X.",
  "..........X",
}
local function icon_runs(icon)
  local runs = {}
  for row, line in ipairs(icon) do
    local col = 1
    while col <= #line do
      local first, last = line:find("X+", col)
      if not first then break end
      runs[#runs + 1] = {first - 1, row - 1, last - first + 1}
      col = last + 1
    end
  end
  return runs
end
local SELL_RUNS, GIVE_RUNS, GAVEL_RUNS = icon_runs(SELL_ICON), icon_runs(GIVE_ICON), icon_runs(GAVEL_ICON)

--! Does the town map paint tile x, y (indoors in the level's own map, as
--! th_lua_ui.cpp l_town_map_draw asks of the original tile)? From the
--! tile's bytes in the level file (th_map.cpp: byte 5 bit 0 impassable,
--! byte 7 bit 4 outdoors). A plot may take in some grass round it, which
--! the map leaves green.
local function painted(th, x, y)
  local raw = th.getCellRaw and th:getCellRaw(x, y)
  if not raw or #raw < 8 then return true end
  return raw:byte(6) % 2 == 0 and math.floor(raw:byte(8) / 16) % 2 == 0
end

--! The top right tile of `plot` that the map paints (as
--! MultiplayerSession.plotCorner, of the painted tiles): where its buttons
--! or its auction badge go.
--!return x, y (nil, nil for a plot with no tile)
function UITownMap:drawnCorner(th, plot)
  self.drawn_corners = self.drawn_corners or {}
  local corner = self.drawn_corners[plot]
  if not corner then
    local tiles = MultiplayerSession.plotTiles(th, plot)
    local bx, by, best
    for i = 1, #tiles, 2 do
      local tx, ty = tiles[i], tiles[i + 1]
      local score = tx - ty
      if painted(th, tx, ty) and (not best or score > best) then bx, by, best = tx, ty, score end
    end
    if not bx then bx, by = MultiplayerSession.plotCorner(th, plot) end
    corner = {bx, by}
    self.drawn_corners[plot] = corner
  end
  return corner[1], corner[2]
end

--! Draw a BUTTON-sized icon at bx, by (screen pixels): border, face, ink.
local function draw_icon(canvas, bx, by, s, face, ink, runs)
  bx, by = whole_px(bx), whole_px(by)
  canvas:drawRect(canvas:mapRGB(30, 20, 20), bx, by, BUTTON * s, BUTTON * s)
  canvas:drawRect(face, bx + s, by + s, (BUTTON - 2) * s, (BUTTON - 2) * s)
  for _, run in ipairs(runs) do
    canvas:drawRect(ink, bx + (1 + run[1]) * s, by + (1 + run[2]) * s, run[3] * s, s)
  end
end

--! Multiplayer: the buttons in the top right corner of each of this player's
--! plots but the starting plot: a red X to sell the plot back to the bank,
--! and (with an ally in the game) a blue arrow to hand it to an ally.
--!return (list) {plot, kind ("sell" or "give"), x, y} in window pixels before
--! the UI scale (BUTTON wide and high)
function UITownMap:plotButtons()
  local list = {}
  local world = self.ui.hospital.world
  local session = TheApp.mp_session
  if not (session and not session.observer and world.mp_coop and world.mp_coop.players > 1) then
    return list
  end
  local hospital = self.ui.hospital
  local allies = false
  for _, other in ipairs(world.hospitals) do
    if other ~= hospital and world:mpMayTrade(hospital, other) and not world:mpRivals(hospital, other) then
      allies = true
    end
  end
  local th = world.map.th
  local player = hospital:getPlayerIndex()
  local tp = self:tilePixels()
  for plot = 1, th:getPlotCount() do
    if th:getPlotOwner(plot) == player and not MultiplayerSession.isStartingPlot(world, plot) then
      local cx, cy = self:drawnCorner(th, plot)
      if cx then
        -- (The corner tile's right and top edges: the engine draws tile row
        -- y at 25 + y * tp, th_lua_ui.cpp l_town_map_draw.)
        local right = 227 + cx * tp
        local top = 25 + cy * tp
        list[#list + 1] = {plot = plot, kind = "sell", x = right - BUTTON, y = top}
        if allies then
          list[#list + 1] = {plot = plot, kind = "give", x = right - 2 * BUTTON - 1, y = top}
        end
      end
    end
  end
  return list
end

--! The plot button under the mouse (window pixels), or nil.
function UITownMap:buttonAt(x, y)
  local s = TheApp.gfx:getUIScale()
  for _, button in ipairs(self:plotButtons()) do
    if x >= button.x * s and x < (button.x + BUTTON) * s and y >= button.y * s and y < (button.y + BUTTON) * s then
      return button
    end
  end
end

--! Draw the plot buttons: a red X (sell) and a blue arrow (give to an ally),
--! lighter while the mouse is over one.
function UITownMap:drawPlotButtons(canvas, x, y, s)
  local hover = self.hover_button
  local white = canvas:mapRGB(255, 255, 255)
  for _, button in ipairs(self:plotButtons()) do
    local sell = button.kind == "sell"
    local lit = hover and hover.plot == button.plot and hover.kind == button.kind
    local face = sell and (lit and canvas:mapRGB(255, 90, 80) or canvas:mapRGB(200, 30, 30)) or
        (lit and canvas:mapRGB(110, 160, 255) or canvas:mapRGB(40, 90, 210))
    draw_icon(canvas, x + button.x * s, y + button.y * s, s, face, white, sell and SELL_RUNS or GIVE_RUNS)
  end
end

--! Multiplayer: the plots this player may buy that would go to auction
--! (another hospital may bid, MultiplayerSession.auctionBidders): plot ->
--! the other bidders' names. Worked out again every half second (only the
--! screen asks: nothing is kept in the game).
function UITownMap:auctionPlots()
  local world = self.ui.hospital.world
  local session = TheApp.mp_session
  if not (session and not session.observer and world.mp_coop and world.mp_coop.players > 1) then
    return {}
  end
  local now = self.ticks or 0
  if self.auction_plots and now - (self.auction_plots_at or 0) < 28 then return self.auction_plots end
  local th, hospital = world.map.th, self.ui.hospital
  self.peek = self.peek or {}
  local list = {}
  for plot = 1, th:getPlotCount() do
    local bidders = MultiplayerSession.auctionBidders(world, plot, hospital, self.peek)
    if bidders and #bidders > 1 then
      local names = {}
      for k = 2, #bidders do names[#names + 1] = world.hospitals[bidders[k]].name end
      list[plot] = names
    end
  end
  self.auction_plots, self.auction_plots_at = list, now
  return list
end

function UITownMap:onTick()
  self.ticks = (self.ticks or 0) + 1
  return UIFullscreen.onTick(self)
end

--! The tiles of `plot` that get a gold stripe when it would go to auction:
--! every fourth diagonal, not on the plot's edge (its white line), flat
--! {x1, y1, ...}; kept, the plots never change.
function UITownMap:stripeTiles(th, plot)
  self.stripe_tiles = self.stripe_tiles or {}
  local list = self.stripe_tiles[plot]
  if list then return list end
  local tiles = MultiplayerSession.plotTiles(th, plot)
  local inside = {}
  for i = 1, #tiles, 2 do
    if painted(th, tiles[i], tiles[i + 1]) then inside[tiles[i] * 4096 + tiles[i + 1]] = true end
  end
  list = {}
  for i = 1, #tiles, 2 do
    local tx, ty = tiles[i], tiles[i + 1]
    if (tx + ty) % 4 == 0 and inside[(tx - 1) * 4096 + ty] and inside[(tx + 1) * 4096 + ty] and
        inside[tx * 4096 + ty - 1] and inside[tx * 4096 + ty + 1] then
      list[#list + 1] = tx
      list[#list + 1] = ty
    end
  end
  self.stripe_tiles[plot] = list
  return list
end

--! Mark each plot that would go to auction: gold stripes over it and a
--! gavel badge in its top right corner (Argus, 2026-11-13: whether a plot
--! goes to auction or is bought at once should show before it is clicked).
function UITownMap:drawAuctionBadges(canvas, x, y, s)
  local th = self.ui.hospital.world.map.th
  local tp = self:tilePixels()
  local face, ink = canvas:mapRGB(240, 190, 40), canvas:mapRGB(70, 40, 15)
  -- (Tile x, y is drawn at 227 + (x - 1) * tp, 25 + y * tp: the engine's
  -- rows start a tile down, th_lua_ui.cpp l_town_map_draw.)
  for plot in pairs(self:auctionPlots()) do
    local stripes = self:stripeTiles(th, plot)
    for i = 1, #stripes, 2 do
      local x0, y0 = whole_px(x + (227 + (stripes[i] - 1) * tp) * s), whole_px(y + (25 + stripes[i + 1] * tp) * s)
      local x1, y1 = whole_px(x + (227 + stripes[i] * tp) * s), whole_px(y + (25 + (stripes[i + 1] + 1) * tp) * s)
      canvas:drawRect(face, x0, y0, math.max(1, x1 - x0), math.max(1, y1 - y0))
    end
    local cx, cy = self:drawnCorner(th, plot)
    if cx then
      draw_icon(canvas, x + (227 + cx * tp - BUTTON) * s, y + (25 + cy * tp) * s, s, face, ink,
          GAVEL_RUNS)
    end
  end
end

--! The line under the map for the plot under the mouse: whether it goes to
--! auction or is bought at once; nil for none. (Jan, 2026-11-13: it names
--! nobody; with many players the list was long and told little.)
function UITownMap:plotHint()
  local plot = self.hover_plot
  local world = self.ui.hospital.world
  if not plot or plot == 0 or not (world.mp_coop and world.mp_coop.players > 1) then return nil end
  local S = _S.multiplayer_window
  if self:auctionPlots()[plot] then return S.plot_auction_hint end
  local session = TheApp.mp_session
  if session and not session.observer and not world.free_build_mode and
      world.map.th:isParcelPurchasable(plot, self.ui.hospital:getPlayerIndex()) then
    return S.plot_buy_hint
  end
  return nil
end

--! Multiplayer: the question before a plot goes to auction or is bought
--! (Jan, 2026-11-13). The command decides again in everybody's game; a
--! plot this player cannot buy gets no question, the command's refusal
--! says why.
function UITownMap:askToBuy(plot)
  local ui = self.ui
  local world = ui.hospital.world
  local th = world.map.th
  local buy = --[[persistable:town_map_buy_plot]] function()
    TheApp.mp_session:issue({kind = "buy_plot", plot = plot})
  end
  -- (A click on one of this hospital's own plots buys nothing: Jan,
  -- 2026-11-28, selling plots 12 and 14 on the map, read "That land cannot
  -- be bought now" without trying to buy anything.)
  if th:getPlotOwner(plot) == ui.hospital:getPlayerIndex() then return end
  if world.free_build_mode or world.mp_auction or
      not th:isParcelPurchasable(plot, ui.hospital:getPlayerIndex()) then
    buy()
    return
  end
  self.peek = self.peek or {}
  local bidders = MultiplayerSession.auctionBidders(world, plot, ui.hospital, self.peek)
  local S = _S.multiplayer_window
  local question = bidders and #bidders > 1 and S.plot_auction_question or S.plot_buy_question
  ui:addWindow(UIConfirmDialog(ui, false, question:format(world.map:getParcelPrice(plot)), buy))
end

--! The question before a plot is sold back (the sale itself is a command,
--! checked again by everybody's game).
function UITownMap:askToSell(plot)
  local world = self.ui.hospital.world
  local refund = MultiplayerSession.plotRefund(world, plot)
  local ui = self.ui
  ui:addWindow(UIConfirmDialog(ui, false, _S.multiplayer_window.plot_sell_question:format(refund),
      --[[persistable:town_map_sell_plot]] function() UITownMap.sellPlot(ui, plot) end))
end

--! Sell `plot` back: a message instead when it is not empty (or the like).
function UITownMap.sellPlot(ui, plot)
  local world = ui.hospital.world
  local why = MultiplayerSession.plotRefusal(world, ui.hospital, plot)
  if why then
    local texts = MultiplayerSession.rejection_texts.sell_plot
    ui:addWindow(UIInformation(ui, {texts[why] or ("That plot cannot be sold now (" .. why .. ").")}))
    return
  end
  TheApp.mp_session:issue({kind = "sell_plot", plot = plot})
end

function UITownMap:onMouseMove(x, y, dx, dy)
  local s = TheApp.gfx:getUIScale()
  self.hover_button = self:buttonAt(x, y)
  local tx = math.floor((x - 227 * s) / (self:tilePixels() * s))
  local ty = math.floor((y - 25 * s) / (self:tilePixels() * s))
  self.hover_plot = nil
  local map = self.ui.hospital.world.map.th
  local width, height = map:size()
  if 0 <= tx and tx < width and 0 <= ty and ty < height then
    self.hover_plot = map:getCellFlags(tx + 1, ty + 1, flag_cache).parcelId
  end
  return UIFullscreen.onMouseMove(self, x, y)
end

function UITownMap:onMouseUp(button, x, y)
  local redraw = false
  local s = TheApp.gfx:getUIScale()
  local plot_button = button == "left" and self:buttonAt(x, y)
  if plot_button then
    -- Where the town map is a window (a screen larger than the map, a Mac's),
    -- the press on the button began a drag of the window; it ends here, or
    -- the map went on following the mouse (Jan, eu2 2026-11-08).
    UIFullscreen.onMouseUp(self, button, x, y)
    if plot_button.kind == "sell" then
      self:askToSell(plot_button.plot)
    else
      UIMultiplayerGivePlot.open(self.ui, plot_button.plot)
    end
    return true
  elseif button == "left" then
    local tx = math.floor((x - 227 * s) / (self:tilePixels() * s))
    local ty = math.floor((y - 25 * s) / (self:tilePixels() * s))
    local map = self.ui.hospital.world.map.th
    local width, height = map:size()
    if 0 <= tx and tx < width and 0 <= ty and ty < height then
      local plot = map:getCellFlags(tx + 1, ty + 1, flag_cache).parcelId
      -- (Multiplayer: the command buys it, or starts an auction when
      -- another player may want it, MultiplayerSession.auctionBidders;
      -- after a question.)
      if plot ~= 0 and MultiplayerSession.actionsAreCommands() then
        -- (The till sounds when every peer has bought it: MultiplayerSession.success_sounds.)
        self:askToBuy(plot)
      elseif plot ~= 0 then
        if self.ui.hospital:purchasePlot(plot) then
          self.ui:playSound("cashreg.wav")
          redraw = true
        else
          self.ui:playSound("Wrong2.wav")
        end
      end
    end
  elseif button == "right" then
    local tx = math.floor((x - 227 * s) / (self:tilePixels() * s))
    local ty = math.floor((y - 25 * s) / (self:tilePixels() * s))
    local map = self.ui.hospital.world.map.th
    local width, height = map:size()
    if 0 <= tx and tx < width and 0 <= ty and ty < height then
      local plot = map:getCellFlags(tx + 1, ty + 1, flag_cache).parcelId
      if plot ~= 0 then
        local sx, sy = self.ui.app.map:WorldToScreen(tx, ty)
        self.ui:scrollMapTo(sx, sy)
        self:close()
      end
    end
  end

  return UIFullscreen.onMouseUp(self, button, x, y) or redraw
end

function UITownMap:draw(canvas, x, y)
  local s = TheApp.gfx:getUIScale()
  canvas:scale(s, "bitmap")
  self.background:draw(canvas, self.x * s + x, self.y * s + y)
  canvas:scale(1, "bitmap")
  UIFullscreen.draw(self, canvas, x, y)

  x, y = self.x * s + x, self.y * s + y
  local app      = self.ui.app
  local hospital = self.ui.hospital
  local world    = hospital.world
  local map      = world.map
  -- config is a *runtime* configuration list; re-instantiations of the dialog
  -- share the same values, but it's not saved across saves or sessions
  local config   = app.runtime_config.town_dialog
  if not config then
    config = self:initRuntimeConfig()
  end

  -- We need to draw number of people, plants, fire extinguishers, other objects
  -- and radiators.
  -- NB: original TH's patient count was always 1 too big (started counting at 1)
  -- This is likely a bug and we do not copy this behavior.
  local patientcount = hospital:countPatients()
  local plants = hospital:countPlants()
  local fireext = hospital:countFireExtinguishers()
  local objs = hospital:countGeneralObjects()
  local radiators = hospital:countRadiators()

  self.info_font:draw(canvas, patientcount, x + 95 * s, y +  57 * s)
  self.info_font:draw(canvas, plants,       x + 95 * s, y + 110 * s)
  self.info_font:draw(canvas, fireext,      x + 95 * s, y + 157 * s)
  self.info_font:draw(canvas, objs,         x + 95 * s, y + 211 * s)
  self.info_font:draw(canvas, radiators,    x + 95 * s, y + 265 * s)

  -- Heating costs
  local heating_costs = world.free_build_mode and 0 or
      math.floor(((hospital.heating.radiator_heat *10)* radiators)* 7.5)
  self.info_font:draw(canvas, ("%8i"):format(heating_costs),  x + 100 * s, y + 355 * s)

  -- Draw balance with temporary offset in unicode languages
  local offset_x, offset_y = 0, 0
  if self.ui.app.gfx:drawNumbersFromUnicode() then
    offset_x = 4 * s
    offset_y = 2 * s
  end
  local balance = math.floor(hospital.balance)
  local i = 7 - tostring(balance):len() -- Indent balances under 100k
  for digit in ("%7i"):format(balance):gmatch("[-0-9]") do
    self.money_font:draw(canvas, digit, x + offset_x + 49 * s + i * 13 * s, y + offset_y + 431 * s)
    i = i + 1
  end

  -- radiator heat
  local rad_max_width = 60 * s -- Radiator indicator width
  local rad_width = rad_max_width * hospital.heating.radiator_heat
  for dx = 0, rad_width, s do
    self.panel_sprites:draw(canvas, 9, x + 101 * s + dx, y + 319 * s, { scaleFactor = s })
  end

  -- city name (on a map bigger than Theme Hospital's the town reaches up to
  -- it: a dark band behind it keeps it readable. Jan, 2026-11-15.)
  local map_w, map_h = map.th:size()
  if math.max(map_w, map_h) > 128 then
    canvas:drawRect(canvas:mapRGB(30, 50, 30), x + 300 * s, y + 42 * s, 260 * s, 17 * s)
  end
  self.city_font:draw(canvas, map.level_name, x + 300 * s, y + 43 * s, 260 * s, 15 * s)

  local tp = self:tilePixels()
  local town_map_offset_x = x + 227 * s
  local town_map_offset_y = y + 25 * s
  -- (Multiplayer with a hospital each: the plots this player may buy in
  -- red, the plots for sale they cannot buy in red stripes, the other
  -- hospitals' land in their colours.)
  local player, options = 1, nil
  if world.mp_coop and world.mp_coop.players > 1 then
    player = hospital:getPlayerIndex()
    options = {others = {}, for_sale = {255, 0, 0}}
    for _, other in ipairs(world.hospitals) do
      local c = other ~= hospital and MultiplayerSession.markerColour(world, other)
      if c then
        options.others[other:getPlayerIndex()] = {math.floor(c[1] * 0.6), math.floor(c[2] * 0.6),
            math.floor(c[3] * 0.6)}
      end
    end
  end
  TH.windowHelpers.townMapDraw(self, map.th, canvas, town_map_offset_x, town_map_offset_y,
    config.radiators_enabled, s, player, options)
  self:drawPlotButtons(canvas, x, y, s)
  self:drawAuctionBadges(canvas, x, y, s)
  local hint = self.hover_button and (self.hover_button.kind == "sell" and _S.multiplayer_window.plot_sell_hint or
      _S.multiplayer_window.plot_give_hint) or self:plotHint()
  if hint then
    self.city_font:draw(canvas, hint, x + 227 * s, y + 413 * s, 380 * s, 15 * s)
  end

  -- Draw entities
  local function draw_entities(list, color, size)
    for _, ent in ipairs(list) do
      -- 3 is the number of pixel that are used to represent one world tile in the map
      canvas:drawRect(color, whole_px(town_map_offset_x + ent.tile_x * tp * s - 2 * s),
        whole_px(town_map_offset_y + ent.tile_y * tp * s + s), size * s, size * s)
    end
  end

  local function draw_entities_in_hospital(list, color, size)
    for _, ent in ipairs(list) do
      local tile_x, tile_y = ent.tile_x, ent.tile_y
      if tile_x and hospital:isInHospital(tile_x, tile_y) then
        -- 3 is the number of pixel that are used to represent one world tile in the map
        canvas:drawRect(color, whole_px(town_map_offset_x + tile_x * tp * s - 2 * s),
          whole_px(town_map_offset_y + tile_y * tp * s + s), size * s, size * s)
      end
    end
  end

  --! Select entities of the world by their id.
  --!param id Id of the objects to select.
  --!return (list) The selected entities.
  local function get_objects_by_id(id)
    local ret = {}
    for _, obj_list in pairs(world.objects) do
      for _, obj in ipairs(obj_list) do
        if obj.object_type.id == id then
          table.insert(ret, obj)
        end
      end
    end
    return ret
  end

  if config.people_enabled then
    local staff_color = canvas:mapRGB(97, 109, 235)
    local patient_color = canvas:mapRGB(255, 255, 255)
    draw_entities_in_hospital(self.ui.hospital.staff, staff_color, 2)
    draw_entities_in_hospital(self.ui.hospital.patients, patient_color, 2)
  end

  if config.radiators_enabled then
    local radiator_color = canvas:mapRGB(255, 0, 70)
    draw_entities(get_objects_by_id("radiator"), radiator_color, 1)
  end

  if config.fire_ext_enabled then
    local fire_ext_color = canvas:mapRGB(216, 0, 0)
    draw_entities(get_objects_by_id("extinguisher"), fire_ext_color, 2)
  end

  if config.plants_enabled then
    local plant_color = canvas:mapRGB(127, 180, 73)
    draw_entities(get_objects_by_id("plant"), plant_color, 2)
  end

  if config.objects_enabled then
    local machine_list = {}
    for _, obj_list in pairs(world.objects) do
      for _, obj in ipairs(obj_list) do
        if obj.object_type.show_in_town_map then
          table.insert(machine_list, obj)
        end
      end
    end

    local machine_color = canvas:mapRGB(142, 182, 182)
    draw_entities(machine_list, machine_color, 3)
  end

  -- plot number, owner, area and price
  local plot_num = "-"
  local tile_count = "-"
  local price = "-"
  local owner = "-"
  if self.hover_plot then
    if self.hover_plot == 0 then
      price = _S.town_map.not_for_sale
    else
      tile_count = map:getParcelTileCount(self.hover_plot)
      local owner_num = map.th:getPlotOwner(self.hover_plot)
      if owner_num == 0 then
        owner = _S.town_map.for_sale
        price = world.free_build_mode and "$0" or
            ("$" .. map:getParcelPrice(self.hover_plot))
      else
        owner = world.hospitals[owner_num].name
      end
      plot_num = self.hover_plot
    end
  end
  -- Two columns of "label: value". A label longer than the room the
  -- original left for it (Czech "Vlastník pozemku") moves its column's
  -- colons and values right instead of running into them.
  local font = self.city_font
  local function column(label_x, colon_x, value_x, rows)
    local widest = 0
    for _, row in ipairs(rows) do widest = math.max(widest, (font:sizeOf(row[1]))) end
    local shift = math.max(0, label_x + widest + 3 * s - colon_x)
    for _, row in ipairs(rows) do
      font:draw(canvas, row[1], label_x, row[3])
      font:draw(canvas, ":", colon_x + shift, row[3])
      font:draw(canvas, row[2], value_x + shift, row[3])
    end
  end
  column(x + 227 * s, x + 300 * s, x + 315 * s, {
    {_S.town_map.number, plot_num, y + 435 * s},
    {_S.town_map.owner, owner, y + 450 * s},
  })
  column(x + 432 * s, x + 495 * s, x + 515 * s, {
    {_S.town_map.area, tile_count, y + 435 * s},
    {_S.town_map.price, price, y + 450 * s},
  })
end

function UITownMap:decreaseHeat()
  local h = self.ui.hospital
  local heat = math.floor(h.heating.radiator_heat * 10 + 0.5)
  if not h.heating.heating_broke then
    heat = math.max(heat - 1, 1)
    if MultiplayerSession.actionsAreCommands() then
      TheApp.mp_session:issue({kind = "set_heat", level = heat})
      return
    end
    h.heating.radiator_heat = heat / 10
  end
end

function UITownMap:increaseHeat()
  local h = self.ui.hospital
  local heat = math.floor(h.heating.radiator_heat * 10 + 0.5)
  if not h.heating.heating_broke then
    heat = math.min(heat + 1, 10)
    if MultiplayerSession.actionsAreCommands() then
      TheApp.mp_session:issue({kind = "set_heat", level = heat})
      return
    end
    h.heating.radiator_heat = heat / 10
  end
end

function UITownMap:bankManager()
  local UIBankManager = cth_require("dialogs.fullscreen.bank_manager")
  local UIBottomPanel = cth_require("dialogs.bottom_panel")
  local dlg = UIBankManager(self.ui)
  self.ui:addWindow(dlg)
  self.ui:getWindow(UIBottomPanel):updateButtonStates()
end

function UITownMap:bankStats()
  local UIBankManager = cth_require("dialogs.fullscreen.bank_manager")
  local UIBottomPanel = cth_require("dialogs.bottom_panel")
  local dlg = UIBankManager(self.ui)
  dlg:showStatistics()
  self.ui:addWindow(dlg)
  self.ui:getWindow(UIBottomPanel):updateButtonStates()
end

function UITownMap:afterLoad(old, new)
  if old < 236 then
    local gfx = TheApp.gfx
    local palette = gfx:getPalette("Town01V.pal")
    self.background = gfx:loadRaw("Town01V", 640, 480, "QData", "QData", "Town01V.pal", true)
    self.info_font = gfx:loadFontAndSpriteTable("QData", "Font34V", false, palette, { apply_ui_scale = true })
    self.city_font = gfx:loadFontAndSpriteTable("QData", "Font31V", false, palette, { apply_ui_scale = true })
    self.panel_sprites = gfx:loadSpriteTable("QData", "Town02V", true, palette, { apply_ui_scale = true })
  end

  UIFullscreen.afterLoad(self, old, new)
end

return UITownMap
