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

--! The multiplayer scores on the screen (mp_scores.lua works them out):
--! * the board: a small list in the bottom right corner during the game,
--!   best first, a box in each hospital's colour with its rank. Each
--!   player switches it on for their own screen (Options menu, config
--!   multiplayer_scoreboard; off unless switched on: Jan, 2026-12-22). Drawn by
--!   GameUI:draw over the map and under the windows, not a window: nothing
--!   of it goes into a save, and it never takes a click;
--! * UIMultiplayerFinalScores: the final standings in big letters in the
--!   middle of the screen when the game is over (a race decided, a team's
--!   win or loss), for everybody.
class "UIMultiplayerFinalScores" (UIResizable)

---@class UIMultiplayerFinalScores: UIResizable
---@operator call: UIMultiplayerFinalScores
local UIMultiplayerFinalScores = _G["UIMultiplayerFinalScores"] ---@type UIMultiplayerFinalScores

local function scores() return corsixth.require("mp_scores") end

-- The box behind a rank: the chat's darker hospital colours, so the white
-- digits read on every one (the light ones are the patients' shirts).
local function rank_colour(world, hospital)
  local chat = rawget(_G, "UIMultiplayerChat")
  local index = MultiplayerSession.hospitalColour(world, hospital)
  if chat and chat.colourOf then return chat.colourOf(index) end
  return {60, 60, 60}
end

-- A game string as plain text (tostring of one gives its debug form).
local function text_of(value)
  if type(value) == "userdata" then return require("TH").stringProxy._unwrap(value) end
  return tostring(value or "")
end

local function name_of(row)
  local text = text_of(row.hospital.name)
  if row.out then text = text .. text_of(_S.multiplayer_window.race_standing_out) end
  return text
end

--------------------------------------------------------------------------------
-- The board during the game.
--------------------------------------------------------------------------------

local board = {}
UIMultiplayerFinalScores.board = board

--! Draw the board (GameUI:draw), when this player has it on and the level
--! has goals.
function UIMultiplayerFinalScores.drawBoard(ui, canvas, scr_w, scr_h)
  local app = ui and ui.app
  local world = app and app.world
  local M = scores()
  board.rect = nil -- (where it is: the mini-map stays clear of it)
  if not M.boardOn(app) or not M.available(world) then
    board.rows = nil
    return
  end
  -- (Worked out again once per game step: the same order on every screen,
  -- mp_scores.standings.)
  local session = app.mp_session
  local step = session and session.step or 0
  if not board.rows or board.world ~= world or board.step ~= step then
    board.rows, board.world, board.step = M.standings(world), world, step
  end
  local rows = board.rows
  if #rows == 0 then return end
  local s = TheApp.gfx:getUIScale()
  board.font = board.font or app.gfx:loadFontAndSpriteTable("QData", "Font01V", nil, nil, {apply_ui_scale = true})
  local font = board.font
  local row_h, box, pad = 16 * s, 13 * s, 4 * s
  local header = text_of(_S.multiplayer_window.scores_header)
  local name_w, score_w = font:sizeOf(header), 0
  for _, row in ipairs(rows) do
    name_w = math.max(name_w, font:sizeOf(name_of(row)) + box + pad)
    score_w = math.max(score_w, font:sizeOf(tostring(row.score)))
  end
  local w = pad + name_w + 3 * pad + score_w + pad
  local h = pad + row_h * (#rows + 1) + pad
  -- The bottom right corner: beside the bottom bar where the screen is
  -- wider than it, else just above it.
  local x, bottom = scr_w - w - 6 * s, scr_h - 6 * s
  local panel = ui.bottom_panel
  if panel and panel.getRealXY and panel.width then
    local px, py = panel:getRealXY()
    local right = px + panel.width * s * (panel._zoom or 1)
    if x < right + 6 * s then bottom = math.min(bottom, py - 4 * s) end
  end
  local y = bottom - h
  board.rect = {x, y, w, h}
  -- Dark and a little see-through (alpha in the top byte, as the hold tint).
  canvas:drawRect(176 * 0x1000000 + 24 * 0x10000 + 20 * 0x100 + 16, x, y, w, h)
  font:draw(canvas, header, x + pad, y + pad + 3 * s)
  local mine = ui.hospital
  local ry = y + pad + row_h
  for i, row in ipairs(rows) do
    if row.hospital == mine then
      canvas:drawRect(70 * 0x1000000 + 255 * 0x10000 + 255 * 0x100 + 255, x + 2 * s, ry, w - 4 * s, row_h - s)
    end
    local c = rank_colour(world, row.hospital)
    canvas:drawRect(canvas:mapRGB(c[1], c[2], c[3]), x + pad, ry + s, box, box)
    local rank = tostring(i)
    font:draw(canvas, rank, x + pad + math.floor((box - font:sizeOf(rank)) / 2), ry + 3 * s)
    font:draw(canvas, name_of(row), x + pad + box + pad, ry + 3 * s)
    local score = tostring(row.score)
    font:draw(canvas, score, x + w - pad - font:sizeOf(score), ry + 3 * s)
    ry = ry + row_h
  end
end

--------------------------------------------------------------------------------
-- The final standings.
--------------------------------------------------------------------------------

local col = {
  bg     = {red = 92, green = 60, blue = 40},
  text   = {red = 70, green = 44, blue = 28},
  button = {red = 132, green = 92, blue = 56},
}

local WIDTH, TITLE_H, ROW_H, BUTTON_H = 460, 44, 34, 30

function UIMultiplayerFinalScores:UIMultiplayerFinalScores(ui)
  local world = ui.app.world
  self.rows = scores().standings(world)
  self.world = world
  local height = 14 + TITLE_H + ROW_H * #self.rows + 14 + BUTTON_H + 14
  self:UIResizable(ui, WIDTH, height, col.bg)
  self.resizable = false
  self.on_top = true
  self.esc_closes = true
  self:setDefaultPosition(0.5, 0.4)
  self.default_button_sound = "selectx.wav"
  -- (Twice the size: the same font drawn on a scaled canvas, as the
  -- auction's top line.)
  self.big_font = ui.app.gfx:loadFontAndSpriteTable("QData", "Font01V", nil, nil, {ttf_shadow = true})
  self.list_panel = self:addBevelPanel(14, 14, WIDTH - 28, TITLE_H + ROW_H * #self.rows, col.text)
  self.list_panel.lowered = true
  self:addBevelPanel(math.floor((WIDTH - 160) / 2), height - 14 - BUTTON_H, 160, BUTTON_H, col.button)
      :setLabel(_S.multiplayer_window.scores_close):makeButton(0, 0, 160, BUTTON_H, nil, self.close)
end

--! Open the final standings on this screen (not for the referee or a bot:
--! nobody looks), once per game over. World calls it when the game ends.
function UIMultiplayerFinalScores.show(world)
  local session = TheApp and TheApp.mp_session
  local ui = world and world.ui
  if not session or session.observer or session.abstains or not ui or not ui.addWindow then return end
  if not scores().available(world) or #scores().standings(world) < 2 then return end
  local old = ui:getWindow(UIMultiplayerFinalScores)
  if old then old:close() end
  ui:addWindow(UIMultiplayerFinalScores(ui))
end

--! Text at twice the size: (x, y) and w in this window's screen pixels.
function UIMultiplayerFinalScores:_big(canvas, text, x, y, w, align)
  local k = 2 * TheApp.gfx:getUIScale()
  canvas:scale(k)
  self.big_font:drawWrapped(canvas, text, math.floor(x / k), math.floor(y / k), math.floor(w / k), align)
  canvas:scale(1)
end

function UIMultiplayerFinalScores:draw(canvas, x, y)
  UIResizable.draw(self, canvas, x, y)
  local s = TheApp.gfx:getUIScale()
  local left, top = x + (self.x + 14) * s, y + (self.y + 14) * s
  local inner = (WIDTH - 28) * s
  self:_big(canvas, text_of(_S.multiplayer_window.scores_title), left, top + 8 * s, inner, "center")
  local ry = top + TITLE_H * s
  local box = 26 * s
  for i, row in ipairs(self.rows) do
    local c = rank_colour(self.world, row.hospital)
    canvas:drawRect(canvas:mapRGB(c[1], c[2], c[3]), left + 12 * s, ry + 4 * s, box, box)
    self:_big(canvas, tostring(i), left + 12 * s, ry + 7 * s, box, "center")
    self:_big(canvas, name_of(row), left + 12 * s + box + 12 * s, ry + 7 * s, inner - box - 120 * s)
    self:_big(canvas, tostring(row.score), left + inner - 112 * s, ry + 7 * s, 100 * s, "right")
    ry = ry + ROW_H * s
  end
end

return UIMultiplayerFinalScores
