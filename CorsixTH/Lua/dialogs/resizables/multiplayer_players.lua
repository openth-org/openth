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

--! Multiplayer: who is in this game. The server sends the list every 2
--! seconds (MultiplayerLobby:_onPLAYERS): connected or left, the ping, and
--! how long it has not heard from a player; the hospital figures come from
--! this game's own world (the same on every player's machine).
class "UIMultiplayerPlayers" (UIResizable)

---@class UIMultiplayerPlayers: UIResizable
---@operator call: UIMultiplayerPlayers
local UIMultiplayerPlayers = _G["UIMultiplayerPlayers"] ---@type UIMultiplayerPlayers

local col = {
  bg      = Colours.PanelDefault,
  button  = Colours.PanelDefault,
  title   = Colours.Title,
  caption = Colours.Caption,
  row     = Colours.Setting,
}

-- Columns: key, width (measured with the game's fonts in every language).
-- (The team has a column of its own, Jan 2026-11-12: "BOT BERTIE (team 2)"
-- was cut off in the hospital's.)
local COLUMNS = {
  {"name", 80}, {"hospital", 130}, {"team", 52}, {"ping", 56}, {"status", 100},
  {"value", 60}, {"balance", 60}, {"reputation", 44}, {"goals", 60},
}
local WIDTH = 20 * 2 + (#COLUMNS - 1) * 4
for _, c in ipairs(COLUMNS) do WIDTH = WIDTH + c[2] end

-- A player more steps behind the others than this is shown as behind.
local BEHIND_STEPS = 24
-- No word from a player for this long (seconds) is shown.
local QUIET_SECONDS = 5

--! How many rows the window has: a row per place in the room (2 to 8), or
--! per player in the game's list if that has more (assistants too: up to
--! MultiplayerLobby.PEERS).
local function rowCount()
  local lobby = TheApp.mp_lobby
  local places = lobby and lobby.room and tonumber(lobby.room.max) or 4
  local listed = lobby and lobby.game_players and #lobby.game_players or 0
  return math.max(2, math.min(MultiplayerLobby.PEERS or MultiplayerLobby.PLACES, math.max(places, listed)))
end

function UIMultiplayerPlayers:UIMultiplayerPlayers(ui)
  local MAX_ROWS = rowCount()
  self.max_rows = MAX_ROWS
  -- (the rows, the note, and the Close button with a margin below it)
  local height = 40 + (MAX_ROWS + 1) * 25 + 5 + 28 + 30 + 15
  self:UIResizable(ui, WIDTH, height, col.bg)
  self.esc_closes = true
  self.resizable = false
  self.on_top = true
  self:setDefaultPosition(0.5, 0.2)
  self.default_button_sound = "selectx.wav"
  local S = _S.multiplayer_window

  self:addBevelPanel(20, 10, WIDTH - 40, 20, col.title):setLabel(S.players_caption).lowered = true
  self.cells = {}
  for row = 0, MAX_ROWS do
    local x = 20
    self.cells[row] = {}
    for _, c in ipairs(COLUMNS) do
      local panel = self:addBevelPanel(x, 40 + row * 25, c[2], 23, row == 0 and col.caption or col.row)
      panel:setLabel(row == 0 and S["players_" .. c[1]] or "")
      panel.lowered = row > 0
      self.cells[row][c[1]] = panel
      if row > 0 and (c[1] == "name" or c[1] == "hospital") then
        -- A click on a player or their hospital: the view goes there.
        panel:makeButton(0, 0, c[2], 23, nil, --[[persistable:mp_players_look_at]] function() self:lookAt(row) end)
            :setTooltip(_S.tooltip.multiplayer_window.player_row)
      end
      x = x + c[2] + 4
    end
  end
  local y = 40 + (MAX_ROWS + 1) * 25 + 5
  self.note_panel = self:addBevelPanel(20, y, WIDTH - 40, 20, col.bg)
  self.note_panel:setLabel(S.players_note)
  self.note_panel.lowered = true
  self:addBevelPanel(WIDTH - 130, y + 28, 110, 30, col.button):setLabel(S.trade_close)
      :makeButton(0, 0, 110, 30, nil, self.close)
  self:refresh()
end

local function money(n)
  return "$" .. tostring(math.floor(tonumber(n) or 0))
end

--! The rows to show: {name, hospital, team, ping, status, value, balance, reputation, goals}.
function UIMultiplayerPlayers.rows(lobby, session, world)
  local S = _S.multiplayer_window
  local rows = {}
  local list = lobby and lobby.game_players
  if not list then return rows end
  local newest = 0
  for _, p in ipairs(list) do
    if p.connected and p.step > newest then newest = p.step end
  end
  for _, p in ipairs(list) do
    local index = lobby.peer_hospital and lobby.peer_hospital[p.peer] or 1
    local hospital = world and world.hospitals[index]
    local status
    if not p.connected then
      status = S.players_left
    elseif p.standin then
      status = S.players_standin -- (a bot plays for them until they come back)
    elseif p.quiet >= QUIET_SECONDS then
      status = S.players_quiet:format(p.quiet)
    elseif newest - p.step > BEHIND_STEPS then
      status = S.players_behind:format(newest - p.step)
    elseif session and p.peer == session.peer_id then
      status = S.players_you
    elseif p.bot then
      status = MultiplayerLobby.botKind(p.level) -- ("hard bot")
    else
      status = S.players_playing
    end
    -- (A game of teams: the team's number.)
    local team = hospital and world:mpTeam(hospital)
    rows[#rows + 1] = {
      hospital_entity = hospital, -- (its colour tab)
      name = p.name,
      hospital = hospital and hospital.name or "-",
      team = team and tostring(team) or "-",
      ping = (p.connected and p.rtt >= 0) and S.players_ms:format(p.rtt) or "-",
      status = status,
      value = hospital and money(hospital.value) or "-",
      balance = hospital and money(hospital.balance) or "-",
      reputation = hospital and tostring(math.floor(hospital.reputation or 0)) or "-",
      -- Co-op: who has reached the level's goals, and who fails them.
      goals = not (hospital and world.mp_coop) and S.goals_open or
          world:mpPlaceText(hospital) or -- competitive: the place, or out
          (hospital.mp_goals_reached and S.goals_done) or
          (hospital.mp_failing_since and S.goals_failing) or S.goals_open,
    }
  end
  return rows
end

function UIMultiplayerPlayers:refresh()
  local rows = UIMultiplayerPlayers.rows(TheApp.mp_lobby, TheApp.mp_session, TheApp.world)
  for row = 1, self.max_rows do
    for _, c in ipairs(COLUMNS) do
      local text = rows[row] and rows[row][c[1]] or ""
      self.cells[row][c[1]]:setLabel(text)
    end
  end
  if #rows == 0 then
    self.cells[1].status:setLabel(_S.multiplayer_window.players_waiting)
  end
  self.shown_list = TheApp.mp_lobby and TheApp.mp_lobby.game_players
  self.row_hospitals = {}
  for row = 1, self.max_rows do self.row_hospitals[row] = rows[row] and rows[row].hospital_entity end
end

--! A row's player or hospital was clicked: show their hospital's starting
--! place and close the window.
function UIMultiplayerPlayers:lookAt(row)
  local hospital = self.row_hospitals and self.row_hospitals[row]
  if not hospital then return end
  MultiplayerSession.lookAtHospital(self.ui, hospital)
  self:close()
end

--! Each player's colour (a game with a hospital each) in a tab before the row.
function UIMultiplayerPlayers:draw(canvas, x_, y_)
  UIResizable.draw(self, canvas, x_, y_)
  for row = 1, self.max_rows do
    MultiplayerSession.drawColourTab(canvas, self, x_, y_, self.row_hospitals[row], 6, 40 + row * 25, 10, 23)
  end
end

function UIMultiplayerPlayers:onTick()
  -- A new list from the server (every 2 seconds), or the hospital figures
  -- changed: show it again about once a second.
  self.ticks = (self.ticks or 0) + 1
  if self.ticks % 30 == 0 or (TheApp.mp_lobby and TheApp.mp_lobby.game_players ~= self.shown_list) then
    self:refresh()
  end
  return UIResizable.onTick(self)
end
