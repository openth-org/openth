-- A quick check of the manager's judgements on made-up hospitals: who meets
-- the level's requirements to win, what a bot says it still lacks, when it
-- counts as failing its objectives, and who goes to the training room.
-- Usage: lua scripts/multiplayer/bot_manager_test.lua scripts/multiplayer/bot_manager.lua
-- (any Lua 5.1 to 5.5; the manager is loaded without the game).
local M = assert(loadfile(arg[1]))()

local function eq(a, b, what)
  if a ~= b then
    print("FAIL", what, tostring(a), tostring(b))
    os.exit(1)
  end
end

-- A level: win with $20,000, a hospital worth $100,000 and under 10% deaths
-- (one group); lose when the reputation is below 200 (warned at 400).
local ec = {
  win_goals = {[1] = {
    balance = {win_value = 20000, max_min = 1},
    value = {win_value = 100000, max_min = 1},
    percentage_killed = {win_value = 10, max_min = 0},
  }},
  lose_goals = {[1] = {
    reputation = {boundary = 400, lose_value = 200, max_min = 0},
  }},
}
function ec.getAttribute(_, hospital, name) return hospital[name] end
local world = {endconditions = ec}

local function hospital(fields)
  local h = {balance = 0, value = 0, percentage_killed = 0, reputation = 500, loan = 0}
  for k, v in pairs(fields) do h[k] = v end
  return h
end

-- Requirements: all met, no loan: ready.
local r = M.requirements(world, hospital({balance = 25000, value = 120000, percentage_killed = 5}))
eq(r.ready, true, "ready")
eq(r.met, 3, "met")
-- The loan stops the win (the game's rule), the goals are met.
r = M.requirements(world, hospital({balance = 25000, value = 120000, percentage_killed = 5, loan = 5000}))
eq(r.complete, true, "complete with a loan")
eq(r.ready, false, "a loan is no win")
-- A death rate is met below its value; progress counts the way there.
r = M.requirements(world, hospital({balance = 10000, value = 50000, percentage_killed = 20}))
eq(r.met, 0, "none met")
eq(r.complete, false, "not complete")
for _, c in ipairs(r.list) do
  if c.name == "balance" then eq(c.progress, 0.5, "balance progress") end
  if c.name == "value" then eq(c.progress, 0.5, "value progress") end
  if c.name == "percentage_killed" then eq(c.progress, 0.5, "deaths progress") end
end
-- The game's own flag (a hospital that once reached the goals in co-op) counts.
eq(M.meets(world, hospital({mp_goals_reached = true})), true, "reached flag")
eq(M.meets(world, hospital({mp_place = 1, mp_place_how = "won"})), true, "a place won")
eq(M.meets(world, hospital({mp_place = 3, mp_place_how = "out"})), false, "a place lost")
-- No goals at all: nothing to tell.
eq(M.requirements({endconditions = {win_goals = {}, getAttribute = ec.getAttribute}}, hospital({})), nil, "no goals")

-- What a bot says it lacks: one requirement, the furthest away first, and a
-- different one the next time.
-- The bots' lines: bot_chat in english.lua.
local BotChat = dofile((arg[1]:gsub("bot_manager%.lua$", "bot_chat.lua")))
local EN_CHAT = assert(BotChat.load((arg[1]:gsub("scripts/multiplayer/bot_manager%.lua$",
    "CorsixTH/Lua/languages/english.lua"))))

local fill = function(line, vars) return (line:gsub("{(%w+)}", function(k) return vars[k] end)) end
local manager = setmetatable({
  fill_in = fill, pick = function(list) return list[1] end,
  lines = {win_need = {
    balance = {"short {short}"}, value = {"worth {now} of {want}"}, percentage_killed = {"dead {now}% of {want}%"},
    loan = {"loan {loan}"},
  }},
}, M)
r = M.requirements(world, hospital({balance = 5000, value = 90000, percentage_killed = 20}))
-- (balance: 25% of the way; deaths 50%; value 90%)
eq(manager:needLine(r), "short $15k", "first the furthest")
eq(manager:needLine(r), "dead 20% of 10%", "then another")
eq(manager:needLine(r), "worth $90k of $100k", "then the third")
eq(manager:needLine(r), "short $15k", "and round again")
r = M.requirements(world, hospital({balance = 25000, value = 120000, percentage_killed = 5, loan = 15000}))
eq(manager:needLine(r), "loan $15k", "only the loan left")
r = M.requirements(world, hospital({balance = 25000, value = 120000, percentage_killed = 5}))
eq(manager:needLine(r), nil, "nothing left to say")

-- Failing: close to losing, and a year in far from the goals.
local function failing(h, month, extra)
  local self = setmetatable({bot = {world = {endconditions = ec, date = function() end}}}, M)
  local s = {hosp = h, day = month * 30, month = month, balance = h.balance, loan = h.loan, max_loan = 20000,
      reputation = h.reputation}
  for k, v in pairs(extra or {}) do s[k] = v end
  return self:failing(s)
end
eq(#failing(hospital({balance = 20000, value = 100000, reputation = 500}), 6), 0, "healthy")
-- Reputation 250: past the warning (400), 75% of the way to 200: close to losing.
eq(#failing(hospital({reputation = 250}), 6), 1, "close to losing")
-- A year in with less than 30% of the way on average.
eq(#failing(hospital({balance = 1000, value = 10000, percentage_killed = 40}), 12), 1, "far behind")
eq(#failing(hospital({balance = 1000, value = 10000, percentage_killed = 40}), 6), 0, "too early to say")
-- The game's own mark.
eq(#failing(hospital({balance = 20000, value = 100000, mp_failing_since = 1}), 6), 1, "failed at the year end")
-- Out of money and loans for 20 days.
local broke = hospital({balance = 500, loan = 20000, opened = true, value = 90000, percentage_killed = 5})
local self = setmetatable({bot = {world = {endconditions = ec}}}, M)
local s = {hosp = broke, day = 100, month = 4, balance = 500, loan = 20000, max_loan = 20000, reputation = 500}
eq(#self:failing(s), 0, "broke, but not for long")
s.day = 121
eq(#self:failing(s), 1, "broke for 20 days")
-- A failing bot asks the advisor and its allies, but never in the first game
-- year (months 1 to 12), and then at most every 3 months.
do
  local reviews, asks = 0, 0
  local m = setmetatable({bot = {now = function() return 0 end,
      askRescue = function() reviews = reviews + 1 return false end},
      log = function() end, history = {}, failing = function() return {"(a test) failing"} end,
      report = function() return "" end, planMenu = function() return {} end,
      askForHelp = function() asks = asks + 1 end}, M)
  local function day(d) local st = {day = d, month = math.floor((d - 1) / 30) + 1, hosp = {}} m:rescue(st) m:rescue(st) end
  day(200)
  day(360)
  eq(reviews + asks, 0, "no rescue in the first year")
  day(361)
  eq(reviews, 1, "a review in month 13")
  eq(asks, 1, "and an ask to the allies")
  day(400)
  eq(reviews, 1, "not again within 3 months")
  day(452)
  eq(reviews, 2, "again after 3 months")
end
print("manager judgements ok")

-- Where its money went (said to an ally it gives less than asked, or nothing):
-- its last big spending, in words, for three months.
do
  local today = 100
  local m = setmetatable({bot = {gameDay = function() return today end}, log = function() end, history = {}}, M)
  eq(m:spentWords(today), nil, "nothing spent yet")
  m:noteSpent("buy:bench", 150)
  eq(m:spentWords(today), nil, "a bench is no big spending")
  m:noteSpent("room:x_ray", 12000)
  eq(m:spentWords(today), "the new x ray room ($12,000)", "a room")
  m:noteSpent("gift:Ann", 5000)
  eq(m:spentWords(today), "the money I sent to Ann ($5,000)", "a gift")
  m:noteSpent("buy:land", 30000)
  eq(m:spentWords(today + 10), "a new plot of land ($30,000)", "land")
  eq(m:spentWords(today + 91), nil, "too long ago")
end
print("spending ok")

-- An ally asks a bot for one of its plots (M:plotRequest). A map of 30 x 10
-- indoor tiles in columns: plot 1 (x 1-6, the asker's start), plot 2 (x 7-12,
-- the bot's start), plot 5 (x 13-18, 60 tiles), plot 6 (x 19-26, 80 tiles),
-- plot 7 (x 27-30, the asker's). Plot 6 touches plot 7. Rooms fill the
-- first `room_rows` rows of a plot. The level wants a hospital worth $100,000.
do
  local function plot_of(x)
    if x <= 6 then return 1 elseif x <= 12 then return 2 elseif x <= 18 then return 5 elseif x <= 26 then return 6 end
    return 7
  end
  local owner = {[1] = 1, [2] = 2, [5] = 2, [6] = 2, [7] = 1}
  local room_rows = {[2] = 3}
  local paid = {[5] = 7875, [6] = 9000}
  local touch = {[5] = {[2] = true, [6] = true}, [6] = {[5] = true, [7] = true}, [7] = {[6] = true}}
  local blocked, far, icons = {}, {}, {}
  local th = {
    size = function() return 30, 10 end,
    getCellFlags = function(_, x, y, flags)
      flags = flags or {}
      local p = plot_of(x)
      flags.parcelId, flags.owner, flags.hospital = p, owner[p] or 0, true
      flags.roomId = y <= (room_rows[p] or 0) and 1 or 0
      return flags
    end,
    getPlotCount = function() return 7 end,
    getPlotOwner = function(_, p) return owner[p] or 0 end,
  }
  MultiplayerSession = {
    BOT_LAND_FILL = 0.70, PLOT_PRICE_STEP = 500, PLOT_MAX_PRICE = 50000,
    plotTiles = function(_, p)
      local t = {}
      for y = 1, 10 do
        for x = 1, 30 do
          if plot_of(x) == p then t[#t + 1] = x t[#t + 1] = y end
        end
      end
      return t
    end,
    plotPaid = function(_, p) return paid[p] or 0 end,
    plotsTouching = function(_, p) return touch[p] or {} end,
    isStartingPlot = function(_, p) return p <= 2 end,
    plotRefusal = function(_, h, p)
      if p < 1 or p > 7 then return "no such plot" end
      if owner[p] ~= h:getPlayerIndex() then return "not your plot" end
      if p <= 2 then return "starting plot" end
      return blocked[p]
    end,
    -- (The released game's rule: the plot must touch the asker's land.)
    plotHandoverRefusal = function(_, _, p) return far[p] end,
  }
  local asker = {getPlayerIndex = function() return 1 end}
  local mine = hospital({balance = 50000, value = 150000})
  mine.getPlayerIndex = function() return 2 end
  local tworld = {map = {th = th}, hospitals = {asker, mine}, endconditions = ec, mp_plot_offers = {},
      ui = {hospital = mine, bottom_panel = {findMessageIcon = function(_, id) return icons[id] end}}}
  local today, free_floor = 100, 400
  local bot = {world = tworld, gameDay = function() return today end, freeFloor = function() return free_floor end,
      freeTile = function(_, x, y) local p = plot_of(x) return owner[p] == 2 and y > (room_rows[p] or 0) end}
  local m = setmetatable({bot = bot, log = function() end, pick = function(l) return l[1] end, fill_in = fill,
      chat = EN_CHAT, ref = function(_, _, text) return text end,
      no_space = {}, plot_bought = {}, plot_sent = {}}, M)
  local function ask(plot, asker_index) return m:plotRequest(asker_index or 1, plot, 15000, "ann") end
  local function gives(v, plot, price, what)
    eq(v.give, true, what .. ": given")
    eq(v.plot, plot, what .. ": the plot")
    eq(v.price, price, what .. ": the price")
  end
  local function keeps(v, why, what)
    eq(v.give, nil, what .. ": kept")
    eq(v.why, why, what .. ": why")
  end
  -- An empty plot it does not need: free (its bank holds $15,000 or more).
  local v = ask(5)
  gives(v, 5, 0, "empty plot")
  eq(v.why, "free", "free")
  eq(v.line, "Plot 5 is yours, ann, free of charge. Just accept the fax.", "the line")
  -- Short of cash: what it cost, rounded to $500, at least $500, at most $50,000.
  mine.balance = 9000
  gives(ask(5), 5, 8000, "short of cash: $7,875 asks $8,000")
  eq(ask(5).why, "price", "a price")
  eq(ask(5).line:find("$8,000", 1, true) ~= nil, true, "the price in the line")
  paid[5], mine.value = 120000, 300000
  gives(ask(5), 5, 50000, "never more than $50,000")
  paid[5] = 100
  gives(ask(5), 5, 500, "at least one step")
  paid[5], mine.balance, mine.value = 7875, 50000, 150000
  -- Kept: rooms or things on it.
  blocked[5] = "plot not empty"
  keeps(ask(5), "in_use", "in use")
  -- Somebody walking on it: given, once nobody is (Bot:plotWaitTick).
  blocked[5] = "people on the plot"
  v = ask(5)
  gives(v, 5, 0, "people on it")
  eq(v.wait, "people", "offered once nobody is on it")
  blocked[5] = nil
  -- Kept: it needs the land. Without plot 5, rooms would take 124 of 140 tiles
  -- (less than 35% free).
  room_rows = {[2] = 10, [6] = 8}
  keeps(ask(5), "land", "too little floor left without it")
  room_rows = {[2] = 3}
  -- A room found no floor lately, and without the plot's 60 free tiles only 70
  -- would be left (under 120): it is about to build there.
  m.no_space["room:psych"] = today - 5
  free_floor = 130
  keeps(ask(5), "land", "a room waits for floor")
  free_floor = 400
  gives(ask(5), 5, 0, "plenty of floor besides it")
  m.no_space = {}
  -- Kept: it bought the plot itself a few days ago (for rooms to come).
  m:notePlotBought(5)
  today = today + 10
  keeps(ask(5), "fresh", "just bought")
  today = today + 30
  gives(ask(5), 5, 0, "bought more than 30 days ago")
  -- Kept: the value goal ($100,000). Worth $105,000, without the plot's $7,875
  -- it would be under it.
  mine.value = 105000
  v = ask(5)
  keeps(v, "value", "the value goal would fail")
  eq(v.line, "Sorry ann, without plot 5 my hospital value would be under the $100k the level asks for.", "value line")
  mine.value = 50000
  keeps(ask(5), "value", "the value goal not met yet")
  mine.mp_goals_reached = true
  gives(ask(5), 5, 0, "the requirements reached: the value no longer matters")
  mine.mp_goals_reached, mine.value = nil, 150000
  -- No plot named: the one touching the asker's land first (plot 6, though
  -- bigger), then the smallest; one with nobody on it first.
  gives(ask(nil), 6, 0, "any: the one touching the asker's land")
  owner[7] = 0
  gives(ask(nil), 5, 0, "any: the smallest")
  blocked[5] = "people on the plot"
  v = ask(nil)
  gives(v, 6, 0, "any: one nobody is on")
  eq(v.wait, nil, "offered at once")
  blocked[5] = nil
  -- None to spare: the reason of the best kept, or none at all.
  mine.value = 105000
  v = ask(nil)
  keeps(v, "value", "all kept for the value goal")
  eq(v.plot, 5, "the best of the rest named")
  mine.value = 150000
  owner[5], blocked[6] = 0, "plot not empty"
  keeps(ask(nil), "none", "none to spare")
  owner[5], blocked[6] = 2, nil
  -- Plots it cannot give.
  keeps(ask(7), "not_mine", "not its plot")
  keeps(ask(99), "no_such", "no such plot")
  keeps(ask(2), "start", "its starting plot")
  blocked[5] = "joins your land"
  keeps(ask(5), "joins", "joins its land")
  blocked[5] = nil
  far[5] = "does not touch their land"
  keeps(ask(5), "far", "the released game: must touch the asker's land")
  far[5] = nil
  -- Offered already: a fax waiting, or an offer just sent.
  tworld.mp_plot_offers[5], icons[77] = 77, {}
  keeps(ask(5), "offered", "a fax waiting")
  icons[77] = nil
  gives(ask(5), 5, 0, "the fax answered")
  m:notePlotOffered(5)
  keeps(ask(5), "offered", "an offer just sent")
  today = today + 2
  gives(ask(5), 5, 0, "the offer long gone")
  -- The same hospital, an auction on.
  keeps(ask(5, 2), "same", "a person sharing its hospital")
  tworld.mp_auction = {}
  keeps(ask(5), "auction", "during an auction")
  tworld.mp_auction = nil
  -- The other way round: an ally offers it a plot (M:plotAnswer). Taken even
  -- with most of its land free (Agnes and Fergus said no to free plots as
  -- "roomy" while no room fitted, 2026-11-28); refused only when it cannot
  -- pay, a loan included.
  MultiplayerSession.landFill = function() return 0.29 end
  MultiplayerSession.maxLoan = function() return 20000 end
  MultiplayerSession.BOT_AUCTION_RESERVE = 5000
  mine.balance, mine.loan = 2000, 0
  local ok, line = m:plotAnswer({plot = 13, price = 0})
  eq(ok, true, "a free plot, most of its land free: taken")
  eq(line, EN_CHAT.plot.take[1], "the thanks")
  eq((m:plotAnswer({plot = 13, price = 15000})), true, "a price it pays with a loan")
  ok, line = m:plotAnswer({plot = 13, price = 30000})
  eq(ok, false, "a price it cannot pay")
  eq(line, EN_CHAT.plot.broke[1], "cannot pay")
  MultiplayerSession = nil
end
print("plot requests ok")

-- Rooms taken down: one nobody used for 5 months; while the level's value goal
-- is not met, only one unused for a year and only with no space left (a room
-- found no floor lately and no land can be got), the cheapest first.
do
  local hosp = {}
  local function room(id, kind, cost)
    return {id = id, hospital = hosp, built = true, is_active = true, room_info = {id = kind, cost = cost}}
  end
  local plot_price
  local m = setmetatable({bot = {world = {rooms = {room(1, "gp", 5000), room(2, "x_ray", 12000),
      room(3, "training", 3000)}}, roomCost = function(_, rt) return rt.cost end,
      cheapestPlot = function() return plot_price and 1, plot_price end},
      room_used = {[1] = 0, [2] = 0, [3] = 10}, no_space = {}}, M)
  local st = {hosp = hosp, day = 200, balance = 5000, loan = 0, max_loan = 20000}
  eq(m:vacantRoom(st).id, 2, "five months unused: the one empty longest (never the GP's office)")
  eq(m:vacantRoom(st, 360, true), nil, "the value goal: not before a year")
  st.day = 400
  eq(m:vacantRoom(st, 360, true).id, 3, "a year unused: the cheapest")
  eq(m:outOfSpace(st), false, "not without a room that found no floor")
  m.no_space["room:psych"] = 390
  plot_price = 10000
  eq(m:outOfSpace(st), false, "land it can get (with a loan)")
  plot_price = 40000
  eq(m:outOfSpace(st), true, "land too dear: out of space")
  plot_price = nil
  -- A short visit counts (the door's visitor count), and so does a patient
  -- on the way (Bot Bertie's toilets, 2026-11-14: a daily look missed them).
  local toilets = room(4, "toilets", 2000)
  toilets.door = {queue = {visitor_count = 3, expected_count = 0, reportedSize = function() return 0 end}}
  m.bot.world.rooms[4] = toilets
  m:noteRoomUse({hosp = hosp, day = 10})
  eq(m.room_used[4], 10, "first seen: used today")
  m:noteRoomUse({hosp = hosp, day = 50})
  eq(m.room_used[4], 10, "nobody since")
  toilets.door.queue.visitor_count = 4
  m:noteRoomUse({hosp = hosp, day = 60})
  eq(m.room_used[4], 60, "a visit since the last look")
  toilets.door.queue.expected_count = 1
  m:noteRoomUse({hosp = hosp, day = 70})
  eq(m.room_used[4], 70, "a patient on the way")
  m.bot.world.rooms[4] = nil
  eq(m:outOfSpace(st), true, "no land left: out of space")
  st.day = 430
  eq(m:outOfSpace(st), false, "the last room without floor was a month ago")
end
print("rooms taken down ok")

-- Another big room on scarce floor (M:bigCopyBlocked): with no land left to
-- buy, a second operating theatre or ward only for a real queue, and only
-- while floor stays free for GP's offices and diagnosis (Bot Agnes, level 5,
-- 2026-12-10: four theatres and two wards on three plots, then no GP's office).
do
  local plot, free = 3, 200
  local m = setmetatable({bot = {cheapestPlot = function() return plot end,
      freeFloor = function() return free end}}, M)
  local st = {day = 100, rooms = {operating_theatre = 1, gp = 2}, queue = {operating_theatre = 2, gp = 4}}
  eq(m:bigCopyBlocked(st, "operating_theatre", 6), nil, "land to buy: as before")
  st.day, plot = 101, nil
  eq(m:bigCopyBlocked(st, "operating_theatre", 6) ~= nil, true, "no land, a short queue: it waits")
  eq(m:bigCopyBlocked(st, "gp", 4), nil, "small rooms never wait")
  st.queue.operating_theatre = 8
  eq(m:bigCopyBlocked(st, "operating_theatre", 6), nil, "a long queue, floor to spare: built")
  free = M.FLOOR_KEEP + 30
  eq(m:bigCopyBlocked(st, "operating_theatre", 6) ~= nil, true, "less than FLOOR_KEEP left beside it: it waits")
  st.rooms.operating_theatre = nil
  eq(m:bigCopyBlocked(st, "operating_theatre", 6), nil, "the first one: always")
end
print("big rooms on scarce floor ok")

-- The floor in one piece: a corridor 7 tiles long and 3 wide, the entrance at
-- its west end, a room's door at its east end. A bench or drinks machine
-- (a whole tile) or a radiator (one side of a tile) that would cut it in two
-- is refused (Bot:floorKept: more parts than before); one that already does
-- is found and taken away (M.floorBlocker).
do
  local W = M.FLOOR_W
  local function key(x, y) return y * W + x end
  local walk, held = {}, {}
  for y = 1, 3 do
    for x = 1, 7 do
      walk[key(x, y)] = (y > 1 and 1 or 0) + (x < 7 and 2 or 0) + (y < 3 and 4 or 0) + (x > 1 and 8 or 0)
    end
  end
  local floor = {walk = walk, held = held, targets = {key(1, 2), key(7, 2)}}
  local function parts(change) return (M.floorParts(floor, change)) end
  local function put(x, y) walk[key(x, y)], held[key(x, y)] = nil, walk[key(x, y)] end
  local bench = {orientations = {north = {footprint = {{0, 0, complete_cell = true},
      {0, -1, only_passable = true, invisible = true, shareable = true}}}}}
  local radiator = {orientations = {east = {footprint = {{0, 0, only_side = true}}},
      south = {footprint = {{0, 0, only_side = true}}}}}
  eq(parts(), 1, "one piece")
  eq(parts(M.objectChange(bench, 4, 3, "north")), 1, "a bench by the wall is fine")
  local across = {}
  for y = 1, 3 do M.objectChange(bench, 4, y, "north", across) end
  eq(parts(across), 2, "a row of benches across the corridor would split it")
  -- Two benches stand (as a bot put them down); the third would close the gap.
  put(4, 1)
  put(4, 2)
  local before = parts()
  eq(before, 1, "two benches leave a gap")
  eq(parts(M.objectChange(bench, 4, 3, "north")) > before, true, "the third is refused: it splits the floor")
  eq(parts(M.objectChange(bench, 2, 3, "north")) > before, false, "elsewhere a bench is fine")
  eq(parts(M.objectChange(radiator, 4, 3, "east")) > before, true, "a radiator closing the gap's side is refused")
  eq(parts(M.objectChange(radiator, 4, 3, "south")) > before, false, "against the wall it is fine")
  eq(parts(M.objectChange(bench, 7, 2, "north")) > before, true, "nothing on the tile before a door")
  -- A floor already in two (three benches across): the bench in the way is
  -- the one the bot sells, and without it the floor is one piece again.
  put(4, 3)
  eq(parts(), 2, "three benches split it")
  local away = {}
  for y = 1, 3 do M.objectChange(bench, 4, y, "north", away, true) end
  local kind, k = M.floorBlocker(floor, away)
  eq(kind, "tile", "an object is in the way")
  eq(k % W, 4, "one of the three benches")
  eq(parts(M.objectChange(bench, k % W, math.floor(k / W), "north", nil, true)), 1, "taken away, the floor is whole")
  -- A floor parted by walls (nothing to take away): no object is blamed.
  eq(M.floorBlocker({walk = {[key(1, 1)] = 0, [key(3, 1)] = 0}, held = {}, targets = {key(1, 1), key(3, 1)}}, {}),
      nil, "walls: nothing to sell")
end
print("floor ok")

-- The training room: students fill the chairs from the doctors who can be
-- spared; a doctor with a patient, or the only surgeon of an operating
-- theatre, stays at work.
do
  class = {is = function(x, c) return x and x.is_a == c end} -- (the game's class library, for Patient)
  Patient = "Patient"
  local moved = {}
  local theatre = {id = 2, is_active = true, room_info = {id = "operating_theatre", required_staff = {Surgeon = 1}},
      humanoids = {}, x = 10, y = 10, width = 5, height = 5}
  local gp = {id = 3, is_active = true, room_info = {id = "gp", required_staff = {Doctor = 1}},
      humanoids = {}, x = 20, y = 10, width = 5, height = 5}
  local chair = {object_type = {id = "lecture_chair"}}
  local teacher
  local training = {id = 1, is_active = true, room_info = {id = "training", required_staff = {Consultant = 1}},
      objects = {[chair] = true, [{object_type = {id = "lecture_chair"}}] = true, [{object_type = {id = "lecture_chair"}}] = true},
      humanoids = {}, x = 1, y = 1, width = 5, height = 5}
  local clinic = {staff = {}}
  for _, rm in ipairs({training, theatre, gp}) do rm.hospital = clinic end
  local rooms_at = {} -- "x,y" -> room
  local function doctor(name, tile_x, room, fields)
    local st = {humanoid_class = "Doctor", tile_x = tile_x, tile_y = 1, mp_id = #clinic.staff + 1, name = name,
        profile = {skill = 0.5, getFullName = function() return name end},
        fulfillsCriterion = function(_, cat) return cat == "Doctor" end}
    for k, v in pairs(fields or {}) do st[k] = v end
    st.profile.is_junior, st.profile.is_consultant = fields and fields.junior, fields and fields.consultant
    rooms_at[tile_x .. ",1"] = room
    clinic.staff[#clinic.staff + 1] = st
    if room then room.humanoids[st] = true end
    return st
  end
  teacher = doctor("Teacher", 2, training, {consultant = true})
  training.staff_member = teacher
  local junior = doctor("Junior", 30, nil, {junior = true})
  local gp_doc = doctor("GPdoc", 31, gp, {})
  gp.humanoids[{is_a = "Patient"}] = true          -- (a patient in his room)
  local surgeon = doctor("Surgeon", 32, theatre, {})
  surgeon.fulfillsCriterion = function(_, cat) return cat == "Surgeon" or cat == "Doctor" end
  local plain = doctor("Plain", 33, nil, {skill = 0.2})
  plain.profile.skill = 0.2
  function clinic.countStaffOfCategory(_, cat) return cat == "Surgeon" and 1 or 0 end
  local tworld = {ui = {hospital = clinic}, rooms = {training, theatre, gp}, available_staff = {Doctor = {}},
      getRoom = function(_, x, y) return rooms_at[x .. "," .. y] end}
  local wanted, hired, can_hire = 2, 0, true
  local bot = {world = tworld, flag = function(p, name) return p[name] ~= nil and p[name] ~= false end,
      teacherScore = function() return 0 end, specialisms = function() return 0 end,
      staffWanted = function() return {Doctor = wanted} end,
      canHire = function() return can_hire end,
      hireStudent = function() hired = hired + 1 return true end,
      moveStaffInto = function(_, st) moved[#moved + 1] = st.name return true end}
  local m = setmetatable({bot = bot, log = function() end, history = {}, rand = function(_, b) return b or 1 end}, M)
  local first = {day = 40, balance = 50000}
  m:training(first)
  eq(moved[1], "Junior", "a junior first")
  m:training({day = 41, balance = 50000})
  eq(#moved, 1, "not again within 3 days")
  -- (the junior sits in the room now)
  junior.tile_x = 4
  rooms_at["4,1"] = training
  training.humanoids[junior] = true
  m:training({day = 45, balance = 50000})
  eq(moved[2], "Plain", "then the doctor who can be spared, not the one with a patient or the only surgeon")
  eq(m:canSpareDoctor(gp_doc), false, "a doctor with a patient stays")
  eq(m:canSpareDoctor(surgeon), false, "the only surgeon of a theatre stays")
  eq(m:canSpareDoctor(plain), true, "a plain doctor can go")
  -- Three chairs, two students: the third is no doctor who must stay at work,
  -- but (until the 3rd year the chairs are kept full) one hired as a student.
  local second = moved[2]
  plain.tile_x = 5
  rooms_at["5,1"] = training
  training.humanoids[plain] = true
  m:training({day = 50, balance = 50000})
  eq(#moved, 2, "no third student for a doctor who must stay (" .. tostring(moved[3]) .. ", " .. second .. ")")
  eq(hired, 1, "a student hired for the third chair")
  m:training({day = 52, balance = 50000})
  eq(hired, 1, "one every 3 days")
  m:training({day = 53, balance = 5000})
  eq(hired, 1, "not without the money for it")
  -- The hospital lacks a doctor (the GP's office stands empty and fewer
  -- doctors work than its rooms need). Until the 3rd year a student goes back
  -- only when no doctor can be hired (the students do not count as staff, so
  -- a doctor is hired for the room); then the most skilled one.
  wanted = 4
  gp.humanoids[gp_doc] = nil
  m:training({day = 600, balance = 50000})
  eq(#moved, 2, "a doctor can be hired: the students stay")
  eq(m:studentsAway(600), 2, "both students are away from work")
  can_hire = false
  m:training({day = 603, balance = 50000})
  eq(moved[3], "Junior", "none to hire: the most skilled student goes back")
  -- From the 3rd year nobody is hired to fill a chair, a junior learns until
  -- he is a doctor (and counts as staff for the need he was hired for), and
  -- a student who is not a junior goes back when a doctor is lacking.
  local before = hired
  m:training({day = 800, balance = 50000})
  eq(moved[4], "Plain", "the student who is not a junior goes back")
  eq(hired, before, "no student hired from the 3rd year")
  eq(m:studentsAway(800), 1, "the junior counts as staff")
  eq(m:traineeChair({day = 800}) ~= nil, true, "a free chair for a junior hired for a need")
  eq(m:traineeChair({day = 700}), nil, "not before the 3rd year")
  -- Chairs: 3 (Argus, 2026-11-13: more students learn very slowly).
  local n1 = m:trainingPlan()
  local _, extra = m:trainingPlan()
  eq(extra, 2, "3 chairs: 2 besides the one the room needs")
  eq(m.training_chairs - 1, extra, "the same number every time")
  eq(n1, 5, "its size")
end
print("training ok")

-- Dealing with rivals (2026-11-12): research is worth what its machine
-- costs (an X-ray more than a slack tongue clinic), only when patients need
-- the room; another bot's ask is read back from the chat line.
do
  local saved = rawget(_G, "TheApp")
  TheApp = {objects = {x_ray = {id = "x_ray", thob = 27}, slicer = {id = "slicer", thob = 26}},
    rooms = {{id = "x_ray", objects_needed = {x_ray = 1, radiation_shield = 1}, categories = {diagnosis = 7}},
      {id = "slack_tongue", objects_needed = {slicer = 1}, categories = {clinics = 1}}}}
  local w = {map = {level_config = {objects = {[26] = {StartCost = 1500}, [27] = {StartCost = 4000}}}}, rooms = {}}
  local mine = {disease_casebook = {}}
  local need = {x_ray = true, slack_tongue = true}
  eq(M.researchValue(w, mine, "e:x_ray", need), 4000, "an X-ray: $4,000")
  eq(M.researchValue(w, mine, "e:slicer", need), 1000, "a slack tongue clinic: $1,000")
  eq(M.researchValue(w, mine, "e:x_ray", {}), 0, "no patient needs it: nothing")
  eq(M.researchValue(w, mine, "m:x_ray", need), 0, "a better X-ray without one: nothing")
  w.rooms = {{hospital = mine, room_info = TheApp.rooms[1]}}
  eq(M.researchValue(w, mine, "m:x_ray", need), 1000, "a better X-ray it has: $1,000")
  mine.disease_casebook.bloaty_head = {recoveries = 3}
  eq(M.researchValue(w, mine, "d:bloaty_head", need), 500, "a better drug it uses: $500")
  eq(M.researchValue(w, mine, "d:baldness", need), 0, "a drug for a disease it never saw: nothing")
  eq(M.priceText(4000), "$4,000", "price 4000")
  eq(M.priceText(500), "$500", "price 500")
  eq(M.priceText(12500), "$12,500", "price 12500")
  TheApp = saved

  local lines = EN_CHAT.lines
  for _, set in ipairs({"research_buy", "research_please", "staff_ask_rival"}) do
    for _, t in ipairs(lines[set]) do
      local text = t:gsub("{name}", "Bot Clive and ann"):gsub("{item}", "X-Ray"):gsub("{price}", "$3,500")
          :gsub("{room}", "X-ray"):gsub("{kind}", "surgeon")
      local got = M.readAsk(lines, text)
      eq(got and got.set, set, "read back: " .. text)
      if set ~= "staff_ask_rival" then eq(got.item, "X-Ray", "item: " .. text) end
      if set == "research_buy" then eq(got.price, 3500, "price: " .. text) end
      if set == "staff_ask_rival" then eq(got.kind, "surgeon", "kind: " .. text) end
    end
  end
  eq(M.readAsk(lines, "Deal, Bot Clive: my X-Ray research for $3,500. Accept it in your messages."), nil,
      "an answer is no ask")
  eq(M.readAsk(lines, "Hello everybody!"), nil, "small talk is no ask")
  -- Rivals only in a race where everyone plays alone.
  eq(M.dealsWithRivals({mp_coop = {competitive = true}}), true, "a race of all against all")
  eq(M.dealsWithRivals({mp_coop = {competitive = true, teams = {1, 2, 1, 2}}}), false, "a race of teams")
end
-- The model's plan names a room the hospital has: another one only for a
-- queue (Bot Edna's second ward, nobody waiting: Jan, 2026-11-12).
eq(M.planRoomWanted("ward", 0, 0), true, "plan: the first ward")
eq(M.planRoomWanted("ward", 1, 0), false, "plan: no second ward without a queue")
eq(M.planRoomWanted("ward", 1, 3), true, "plan: a second ward for a queue")
eq(M.planRoomWanted("ward", 2, 9), false, "plan: no third ward (COPIES)")
eq(M.planRoomWanted("dna_fixer", 1, 9), false, "plan: one DNA fixer")
-- Research (Argus, 2026-11-28 and 2026-11-30): 100% over the areas left,
-- none to specialisation. While diagnosis or cure equipment is left: 10%
-- improvements, 50% drugs, 40% to diagnosis and cure in turns (diagnosis
-- until it finds a room, then cure until it finds one); both done: 20%
-- improvements, 80% drugs. A closed area's share goes to the largest open.
do
  local drain = {dummy = true}
  local function sum(w)
    local n = 0
    for _, v in pairs(w) do n = n + v end
    return n
  end
  local policy = {cure = {frac = 20, current = "x"}, diagnosis = {frac = 20, current = "y"},
    drugs = {frac = 20, current = "d"}, improvements = {frac = 20, current = "z"},
    specialisation = {frac = 20, current = drain}}
  local w = M.researchWanted(policy, drain, {diagnosis = 0, cure = 0})
  eq(sum(w), 100, "research: 100% in all")
  eq(w.specialisation, 0, "research: none to specialisation")
  eq(w.diagnosis, 40, "research: diagnosis's turn first")
  eq(w.cure, 0, "research: cure waits for its turn")
  eq(w.drugs, 50, "research: half to drugs")
  eq(w.improvements, 10, "research: improvements 10%")
  w = M.researchWanted(policy, drain, {diagnosis = 1, cure = 0})
  eq(w.cure, 40, "research: a diagnosis room found, cure's turn")
  eq(w.diagnosis, 0, "research: diagnosis waits")
  w = M.researchWanted(policy, drain, {diagnosis = 1, cure = 1})
  eq(w.diagnosis, 40, "research: a cure room found too, diagnosis again")
  -- Nothing to research in drugs yet (the drain): its half to the turn's area.
  local no_drug = {cure = {frac = 20, current = "x"}, diagnosis = {frac = 20, current = "y"},
    drugs = {frac = 20, current = drain}, improvements = {frac = 20, current = "z"},
    specialisation = {frac = 20, current = drain}}
  w = M.researchWanted(no_drug, drain, {diagnosis = 0, cure = 0})
  eq(w.drugs, 0, "research: none to an area with nothing to research yet")
  eq(w.diagnosis, 90, "research: its share to the largest open area")
  eq(w.improvements, 10, "research: improvements still 10%")
  -- Diagnosis done, cure left: cure has every turn.
  local diag_done = {cure = {frac = 20, current = "x"}, diagnosis = {frac = 0},
    drugs = {frac = 20, current = "d"}, improvements = {frac = 20, current = "z"}}
  w = M.researchWanted(diag_done, drain, {diagnosis = 5, cure = 0})
  eq(w.cure, 40, "research: the equipment left gets the 40%")
  -- Both equipment areas done: 80% drugs, 20% improvements.
  local equip_done = {cure = {frac = 0}, diagnosis = {frac = 0}, drugs = {frac = 20, current = "d"},
    improvements = {frac = 20, current = "z"}, specialisation = {frac = 20, current = drain}}
  w = M.researchWanted(equip_done, drain, {diagnosis = 5, cure = 5})
  eq(w.drugs, 80, "research: equipment done, drugs 80%")
  eq(w.improvements, 20, "research: equipment done, improvements 20%")
  -- Fergus's and Clive's (the save of 2026-11-28): cures, diagnosis, drugs
  -- done; improvements 20, specialisation 20, 40% in all.
  local done = {cure = {frac = 0}, diagnosis = {frac = 0}, drugs = {frac = 0},
    improvements = {frac = 20, current = "z"}, specialisation = {frac = 20, current = drain}}
  w = M.researchWanted(done, drain, {diagnosis = 5, cure = 5})
  eq(w.improvements, 100, "research: all of it to the area left")
  eq(w.specialisation, 0, "research: specialisation lowered to nothing")
  eq(M.researchWanted({cure = {frac = 0}, specialisation = {frac = 20, current = drain}}, drain), nil,
      "research: nothing left to research, left alone")
end

-- Spending for the value (Argus, 2026-11-30): half the money goal in the
-- bank (no money goal: 90% of the cures), the value short, from day 120;
-- never the bank below half the money goal.
do
  local function state(day, bal_p, val_p, cured_p, balance)
    local st = {day = day, balance = balance or 300000, goals = {}, goal_progress = {}}
    if bal_p then st.goals.balance = {now = 400000 * bal_p, want = 400000}; st.goal_progress.balance = bal_p end
    if val_p then st.goals.value = {now = 300000 * val_p, want = 300000}; st.goal_progress.value = val_p end
    if cured_p then st.goals.num_cured = {now = 1000 * cured_p, want = 1000}; st.goal_progress.num_cured = cured_p end
    return st
  end
  eq(M.valuePush(state(700, 0.9, 0.8)), true, "value: half the money in the bank, the value short")
  eq(M.valuePush(state(700, 0.4, 0.8)), false, "value: not with less than half the money")
  eq(M.valuePush(state(700, 0.9, 1)), false, "value: not once the value is met")
  eq(M.valuePush(state(60, 0.9, 0.8)), false, "value: not in the first months")
  eq(M.valuePush(state(700, nil, 0.8, 0.95)), true, "value: no money goal, 90% of the cures")
  eq(M.valuePush(state(700, nil, 0.8, 0.5)), false, "value: no money goal, too few cures")
  eq(M.valuePush(state(700, 0.9, nil)), false, "value: no value goal")
  eq(M.valueSpare(state(700, 0.9, 0.8, nil, 300000), 3000), 100000, "value: spare above half the money goal")
  eq(M.valueSpare(state(700, nil, 0.8, 0.95, 50000), 3000), 47000, "value: no money goal, above the reserve")
end

print("rivals ok")

-- A project that finds no floor gives the next one its turn the same day,
-- and is tried again later the more often it failed (Bot Agnes, 2026-11-14:
-- rooms with no floor took every turn for a year, and her worn machines were
-- never replaced before they exploded).
do
  local ran = {}
  local function project(key, score, why)
    return {key = key, score = score, cost = 100, run = function()
      ran[#ran + 1] = key
      if why then return false, why end
      return true
    end}
  end
  local m = setmetatable({bot = {later = function(_, d) return 100 + d end, gameDay = function() return 100 end},
      next_project = 0, failed = {}, no_space = {}, boost = {}, wishes = {}, history = {},
      rand = function(a) return a end, log = function() end}, M)
  function m.projects()
    return {project("room:gp", 20, "space"), project("room:fracture_clinic", 18, "space"), project("replace:x_ray", 12)}
  end
  m:doProject({day = 100, balance = 50000, loan = 0, max_loan = 0, hosp = {}})
  eq(table.concat(ran, ","), "room:gp,room:fracture_clinic,replace:x_ray", "no floor: the next project the same day")
  eq(m.failed["room:gp"], 105, "no floor once: again in 5 days")
  m.next_project, m.failed = 0, {}
  m:doProject({day = 110, balance = 50000, loan = 0, max_loan = 0, hosp = {}})
  eq(m.failed["room:gp"], 120, "twice: in 10 days")
  -- No loan for a project that found no floor lately (Bot Dora, 2026-11-14).
  local loans = 0
  m.issue = function(_, cmd) if cmd.kind == "loan" then loans = loans + 1 end return true end
  function m.projects() return {project("room:gp", 200, "space")} end
  m.next_project, m.failed, m.loan_day = 0, {}, nil
  m:doProject({day = 130, balance = 0, loan = 0, max_loan = 50000, hosp = {opened = true}})
  eq(loans, 0, "no loan for a room with no floor")
  m.no_space["room:gp"] = 90
  m.next_project, m.failed = 0, {}
  m:doProject({day = 130, balance = 0, loan = 0, max_loan = 50000, hosp = {opened = true}})
  eq(loans, 1, "a month later: the loan again")
end
print("projects ok")

-- Two bots in one hospital take turns (Bot:hospitalTurn, Jan, eu2
-- 2026-12-22). Off its turn a bot does only what a team mate wished
-- (M:requests), not its own plans; without a wish not even an assessment.
do
  local ran = {}
  local function project(key, score)
    return {key = key, score = score, cost = 100, run = function()
      ran[#ran + 1] = key
      return true
    end}
  end
  local assessed = 0
  local m = setmetatable({bot = {later = function(_, d) return 100 + d end, gameDay = function() return 100 end},
      next_project = 0, failed = {}, no_space = {}, boost = {}, wishes = {}, history = {}, bought_last = {},
      rand = function(a) return a end, log = function() end, note = function() end,
      noteSpent = function() end, objectCount = function() return 0 end, tellWisher = function() end,
      sendAskedStaff = function() return false end}, M)
  function m.assess()
    assessed = assessed + 1
    return {day = 100, balance = 50000, loan = 0, max_loan = 0, hosp = {}}
  end
  function m.projects()
    return {project("buy:bench", 30), project("room:toilets", 20), project("hire:Nurse", 10)}
  end
  m:requests()
  eq(assessed, 0, "off its turn, no wish: nothing assessed")
  eq(#ran, 0, "off its turn, no wish: nothing done")
  m.wishes["room:toilets"] = {until_day = 160, had = 0}
  m:requests()
  eq(table.concat(ran, ","), "room:toilets", "off its turn: only the wish")
  eq(m.wishes["room:toilets"], nil, "the wish is done")
  m:requests()
  eq(#ran, 1, "the same day: nothing more")
  -- On its turn the whole list as before.
  ran, m.next_project = {}, 0
  m:doProject({day = 101, balance = 50000, loan = 0, max_loan = 0, hosp = {}})
  eq(table.concat(ran, ","), "buy:bench", "on its turn: its best project")
end
print("turns ok")

-- Junior doctors (Argus, 2026-11-14): a GP's office gets a better doctor at
-- the weekly look; from the 4th month any junior at work is replaced; a
-- junior surgeon nobody can replace stays; one in the training room stays.
do
  class = {is = function(x, c) return x and x.is_a == c end}
  local issued, hired, notes = {}, {}, {}
  local hosp = {staff = {}}
  local function doctor(id, fields)
    local st = {humanoid_class = "Doctor", mp_id = id, tile_x = id, tile_y = 1,
        profile = {getFullName = function() return "D" .. id end}}
    for k, v in pairs(fields or {}) do st.profile[k] = v end
    hosp.staff[#hosp.staff + 1] = st
    return st
  end
  local gp_junior = doctor(1, {is_junior = true})
  local ward_junior = doctor(2, {is_junior = true})
  doctor(3, {is_junior = true, is_surgeon = true}) -- (a junior surgeon)
  local gp = {id = 10, hospital = hosp, is_active = true, room_info = {id = "gp"}, staff_member = gp_junior}
  local seniors = {Doctor = true, Surgeon = false}
  local bot = {world = {rooms = {gp}, getRoom = function() return nil end},
      flag = function(p, name) return p[name] ~= nil and p[name] ~= false end,
      canHireSenior = function(_, cat) return seniors[cat] end,
      hireCategory = function(_, cat) hired[#hired + 1] = cat return true end}
  local m = setmetatable({bot = bot, log = function() end, history = {},
      issue = function(_, cmd) issued[#issued + 1] = cmd return true end}, M)
  m.trainingRoom = function() return nil end
  m.note = function(_, text) notes[#notes + 1] = text end
  m:juniors({day = 20, balance = 50000, hosp = hosp})
  eq(hired[1], "Doctor", "a doctor for the GP's junior")
  eq(issued[1] and issued[1].staff, 1, "the GP's junior is let go")
  gp.staff_member = nil
  gp_junior.fired = true
  m:juniors({day = 24, balance = 50000, hosp = hosp})
  eq(#hired, 1, "once a week")
  m:juniors({day = 40, balance = 50000, hosp = hosp})
  eq(#hired, 1, "before the 4th month a junior elsewhere stays")
  m:juniors({day = 95, balance = 50000, hosp = hosp})
  eq(issued[2] and issued[2].staff, 2, "from the 4th month the other junior is replaced")
  ward_junior.fired = true
  m:juniors({day = 102, balance = 50000, hosp = hosp})
  eq(#issued, 2, "a junior surgeon nobody can replace stays")
  seniors.Surgeon = true
  m:juniors({day = 109, balance = 50000, hosp = hosp})
  eq(hired[3], "Surgeon", "a surgeon for the junior surgeon once one can be hired")
  eq(issued[3] and issued[3].staff, 3, "then the junior surgeon goes")
end
print("juniors ok")

-- Nurses, handymen and receptionists (Argus, 2026-11-14): from the 4th month
-- the least skilled at or below 75% is replaced by one above it, if any.
do
  local issued, hired = {}, {}
  local hosp = {staff = {}}
  local function member(id, class, skill)
    local st = {humanoid_class = class, mp_id = id, profile = {skill = skill, getFullName = function() return "S" .. id end}}
    hosp.staff[#hosp.staff + 1] = st
    return st
  end
  member(1, "Nurse", 0.5)
  member(2, "Nurse", 0.3)
  member(3, "Nurse", 0.9)
  member(4, "Handyman", 0.6)
  member(5, "Receptionist", 0.8)
  local skilled = {Nurse = true, Handyman = false, Receptionist = true}
  local bot = {canHireSkilled = function(_, cat) return skilled[cat] end,
      hireCategory = function(_, cat) hired[#hired + 1] = cat return true end}
  local m = setmetatable({bot = bot, log = function() end, history = {},
      issue = function(_, cmd) issued[#issued + 1] = cmd return true end}, M)
  m:skilledStaff({day = 60, balance = 50000, hosp = hosp})
  eq(#hired, 0, "not before the 4th month")
  m:skilledStaff({day = 95, balance = 50000, hosp = hosp})
  eq(hired[1], "Nurse", "a better nurse")
  eq(issued[1] and issued[1].staff, 2, "the least skilled nurse goes first")
  eq(#issued, 1, "no better handyman on the list: the handyman stays; the receptionist is good")
  m:skilledStaff({day = 97, balance = 50000, hosp = hosp})
  eq(#hired, 1, "once a week")
end
print("skilled staff ok")

-- Money for a dirty trick (Jan, 2026-11-14): never while it owes the bank,
-- nor when an urgent or basic project of its top four would then be short.
do
  local list = {}
  local m = setmetatable({bot = {}, log = function() end, history = {}}, M)
  function m.projects() return list end
  local hosp = {balance = 20000, loan = 0}
  m.state = {hosp = hosp}
  eq(m:trickMoney(1000), nil, "plenty of money, nothing urgent")
  hosp.loan = 5000
  eq(m:trickMoney(1000), "it owes the bank", "a loan")
  hosp.loan = 0
  hosp.balance = 6500
  eq(m:trickMoney(1000), "not enough money", "the reserve")
  hosp.balance = 20000
  list = {{key = "room:gp", score = 50, cost = 2000}, {key = "room:ward", score = 30, cost = 17000}}
  eq(m:trickMoney(1000), "it needs the money for room:ward", "an urgent room it could not pay after the trick")
  list = {{key = "room:ward", score = 5, cost = 16000}}
  eq(m:trickMoney(1000), nil, "a room that can wait")
  list = {{key = "buy:reception_desk", score = 95, basic = true, cost = 18000}}
  eq(m:trickMoney(1000), "it needs the money for buy:reception_desk", "the basics first")
end
print("trick money ok")

-- A litter bomb on its floor (Jan, 2026-11-14): picked up once noticed, but
-- left where it lies with less than 75 hours of fuse (it would go off in the
-- bot's hands before it throws it).
do
  local issued = {}
  local hosp = {}
  local bomb = {mp_id = 7, tile_x = 5, tile_y = 5, hospital = hosp, mp_bomb = {fuse = 40, throws = 1}}
  local floor = {entities = {bomb}}
  local m = setmetatable({bot = {world = floor, skill = "hard"}, log = function() end, history = {},
      rand = function(a) return a end, sabotage = {heldBomb = function() return nil end},
      note = function() end, issue = function(_, cmd) issued[#issued + 1] = cmd return true end}, M)
  m:defendBombs({day = 10, hosp = hosp})
  m:defendBombs({day = 12, hosp = hosp})
  eq(#issued, 0, "a bomb with 40 hours left stays where it lies")
  bomb.mp_bomb = {fuse = 300, throws = 2}
  m:defendBombs({day = 20, hosp = hosp})
  m:defendBombs({day = 22, hosp = hosp})
  eq(issued[1] and issued[1].kind, "litter_bomb_pick", "one with 300 hours is picked up once noticed")
  -- Sharing a person's hospital, it leaves the bomb to them while they are
  -- in the game, also while they give no orders (Jan, 2026-11-21); once they
  -- have left the game it picks it up.
  issued = {}
  local mates = {1}
  m.bot.hospitalMates = function() return mates end
  m.bot.sharesWithPerson = function() return false end -- (away: no orders for days)
  bomb.mp_bomb = {fuse = 300, throws = 3}
  m:defendBombs({day = 30, hosp = hosp})
  m:defendBombs({day = 32, hosp = hosp})
  eq(#issued, 0, "the person in the game picks it up, not the bot, even while away")
  mates = {}
  m:defendBombs({day = 34, hosp = hosp}) -- (it notices the bomb a day or more later)
  m:defendBombs({day = 36, hosp = hosp})
  eq(issued[1] and issued[1].kind, "litter_bomb_pick", "the person gone: the bot picks it up")
end
print("bombs left ok")

-- Evil handymen (and rats) are left to the people of the hospital while one
-- of them is in the game (Jan, 2026-11-21); once they have left, the bot
-- throws him out when it notices him.
do
  local issued = {}
  local mates = {1}
  local m = setmetatable({bot = {hospitalMates = function() return mates end}, noticed = {},
      rand = function(a) return a end, note = function() end,
      issue = function(_, cmd) issued[#issued + 1] = cmd return true end}, M)
  local st = {day = 100, saboteurs = {{mp_id = 5}}, rats = {}, hosp = {}}
  m:defend(st)
  st.day = 130
  m:defend(st)
  eq(#issued, 0, "a person of the hospital is in the game: the evil handyman is theirs")
  mates = {}
  m:defend(st) -- (noticed now, thrown out some days later)
  st.day = 160
  m:defend(st)
  eq(issued[1] and issued[1].kind, "fire_staff", "nobody of the hospital left: the bot throws him out")
end
print("tricks left ok")

-- A research room (Jan, 2026-11-14): none with nothing left to research; a
-- kind of room the person sharing the hospital took away stays away.
do
  local drain = {}
  local hosp = {research = {drain = drain, research_policy = {
    cure = {current = nil}, diagnosis = {current = nil}, drugs = {current = drain},
    improvements = {current = {}}}}}
  eq(M.researchLeft(hosp), true, "an improvement still to research")
  hosp.research.research_policy.improvements.current = nil
  eq(M.researchLeft(hosp), false, "everything researched")
  hosp.research.research_policy.drugs.current = {}
  eq(M.researchLeft(hosp), true, "a drug still to improve")
  eq(M.researchLeft({}), true, "no research department known: as before")
  local here = true
  local m = setmetatable({bot = {mate_removed = {research = 100}, sharesWithPerson = function() return here end},
      log = function() end, history = {}}, M)
  eq(m:mateRemoved("research", 150), true, "taken away by the person 50 days ago")
  eq(m:mateRemoved("gp", 150), false, "another kind")
  eq(m:mateRemoved("research", 500), false, "a year later")
  here = false
  eq(m:mateRemoved("research", 150), false, "the person away: the bot runs it all")
end
print("research room ok")

-- Doctors no room needs (Jan, 2026-11-14: Bertie's corridors were full of
-- them): a GP's office (a doctor), a psychiatry (a psychiatrist), an
-- operating theatre (2 surgeons and a third: M.SURGEONS_PER_THEATRE), a
-- research room with 3 desks (3 researchers). 12 doctors: those 8 and 4 more; from the 4th month, once a
-- week, one is let go while more than M.doctorSlack are spare, the least
-- wanted first.
do
  local issued = {}
  local hosp = {staff = {}}
  local n = 0
  local function doctor(skill, flags)
    n = n + 1
    local p = {skill = skill, getFullName = function() return "D" .. n end}
    for k, v in pairs(flags or {}) do p[k] = v end
    local st = {humanoid_class = "Doctor", mp_id = n, profile = p}
    hosp.staff[#hosp.staff + 1] = st
    return st
  end
  local function desk() return {object_type = {id = "desk"}} end
  local rooms = {
    {hospital = hosp, is_active = true, room_info = {id = "gp", required_staff = {Doctor = 1}}, objects = {}},
    {hospital = hosp, is_active = true, room_info = {id = "psych", required_staff = {Psychiatrist = 1}}, objects = {}},
    {hospital = hosp, is_active = true, room_info = {id = "operating_theatre", required_staff = {Surgeon = 2}},
      objects = {}},
    {hospital = hosp, is_active = true, room_info = {id = "research", required_staff = {Researcher = 1}},
      objects = {[desk()] = true, [desk()] = true, [desk()] = true}},
  }
  doctor(0.8, {is_surgeon = 1}); doctor(0.6, {is_surgeon = 1}); doctor(0.7, {is_psychiatrist = 1})
  local third_surgeon = doctor(0.3, {is_surgeon = 1}) -- (a theatre keeps 3: Argus)
  doctor(0.5, {is_researcher = 1}); doctor(0.6, {is_researcher = 1}); doctor(0.9, {is_researcher = 1})
  doctor(0.9, {is_consultant = 1}) -- the GP
  local spare_a = doctor(0.5)
  local junior = doctor(0.2, {is_junior = 1})
  doctor(0.7)
  local spare_b = doctor(0.4)
  local bot = {world = {rooms = rooms, getRoom = function() return nil end},
      flag = function(p, name) return p[name] ~= nil and p[name] ~= false end}
  local m = setmetatable({bot = bot, log = function() end, history = {},
      trainingRoom = function() return nil end, isTrainee = function() return false end,
      note = function() end, issue = function(_, cmd) issued[#issued + 1] = cmd return true end}, M)
  local spare = m:spareDoctors({day = 100, hosp = hosp})
  eq(#spare, 4, "four doctors no room needs")
  for _, st in ipairs(spare) do
    eq(st == third_surgeon, false, "the theatre's third surgeon is not spare")
  end
  eq(spare[1], junior, "the junior is the least wanted")
  eq(spare[2] == spare_b and spare[3] == spare_a, true, "then by skill")
  m:surplusDoctors({day = 60, hosp = hosp})
  eq(#issued, 0, "not before the 4th month")
  m:surplusDoctors({day = 100, hosp = hosp})
  eq(issued[1] and issued[1].staff, junior.mp_id, "the junior is let go first")
  m:surplusDoctors({day = 103, hosp = hosp})
  eq(#issued, 1, "once a week")
  -- One doctor more than the rooms need (8 places: M.doctorSlack 2) stays.
  for i = #hosp.staff, 10, -1 do hosp.staff[i] = nil end
  m:surplusDoctors({day = 110, hosp = hosp})
  eq(#issued, 1, "one spare doctor stays")
  eq(M.doctorSlack(19), 3, "Bertie's 19 places keep 3 spare")
  -- A spare nurse once two rooms need one (Clive's two wards).
  eq(M.nurseSlack(0), 0, "no nurse rooms, no spare nurse")
  eq(M.nurseSlack(1), 0, "one ward, no spare nurse")
  eq(M.nurseSlack(2), 1, "two wards, a spare nurse")
  eq(M.nurseSlack(8), 2, "8 nurse places, 2 spare")
end
print("spare doctors ok")

-- The Nursery (a game with pregnancy): its midwives and the surgeon of a birth
-- with complications.
do
  local theatre = {id = 1, room_info = {id = "operating_theatre", required_staff = {Surgeon = 2}}}
  local gp = {id = 2, room_info = {id = "gp", required_staff = {Doctor = 1}}}
  local nursery = {id = 3, is_active = true, room_info = {id = "nursery", required_staff = {Midwife = 2}}}
  local patients, where = {[theatre] = 1, [gp] = 1}, {}
  for _, rm in ipairs({theatre, gp, nursery}) do
    rm.getPatientCount = function() return patients[rm] or 0 end
  end
  local hosp = {staff = {}}
  nursery.hospital = hosp
  local function surgeon(id, class, room)
    local st = {humanoid_class = class, mp_id = id, tile_x = id, tile_y = 1, profile = {getFullName = function() return "S" .. id end}}
    st.fulfillsCriterion = function(_, cat) return cat == "Surgeon" end
    where[id] = room
    hosp.staff[#hosp.staff + 1] = st
    return st
  end
  local operating = surgeon(1, "Surgeon", theatre)
  local at_gp = surgeon(2, "Doctor", gp)
  local w = {rooms = {nursery}, getRoom = function(_, x) return where[x] end, dispatcher = {call_queue = {}}}
  eq(M.birthSurgeon(w, hosp, false, {}), nil, "nobody from a room with a patient at first")
  eq(M.birthSurgeon(w, hosp, true, {}), at_gp, "later the one in the GP's office")
  eq(M.birthSurgeon(w, hosp, true, {[at_gp] = true}), nil, "never one from a theatre with a patient")
  patients[theatre] = 0
  eq(M.birthSurgeon(w, hosp, false, {}), operating, "one in an empty theatre, in the green clothes")
  patients[theatre] = 1
  local sent = {}
  local bot = {world = w, moveStaffInto = function(_, st, rm) sent[#sent + 1] = {st, rm} return true end}
  local m = setmetatable({bot = bot, note = function() end}, M)
  local function day(n) m:birthSurgeons({day = n, hosp = hosp, rooms = {nursery = 1}}) end
  day(10)
  eq(#sent, 0, "no birth, nobody sent")
  nursery.emergency = {patient = "Ann"}
  day(11)
  day(13)
  eq(#sent, 0, "after two days only one who is free")
  local free = surgeon(3, "Doctor", nil)
  w.dispatcher.call_queue[nursery] = {birth = {assigned = free}}
  day(14)
  eq(#sent, 0, "one is on the way")
  w.dispatcher.call_queue[nursery] = nil
  day(14)
  eq(sent[1] and sent[1][1], free, "the one in the corridor is sent")
  nursery.emergency = {patient = "Bea"}
  day(15)
  eq(#sent, 1, "another birth waits its own two days")
  nursery.emergency.surgeon = at_gp
  day(30)
  eq(#sent, 1, "a surgeon is there")
  nursery.emergency = {patient = "Cat", closed = true}
  day(31)
  day(40)
  eq(#sent, 1, "no surgeon is wanted any more")

  -- Spare for an ally: not the midwives, nor the last surgeon.
  local count = {Nurse = 3, Surgeon = 1}
  hosp.countStaffOfCategory = function(_, cat) return count[cat] or 0 end
  local saved = rawget(_G, "TheApp")
  rawset(_G, "TheApp", {rooms = {nursery.room_info, theatre.room_info, gp.room_info}})
  eq(M.spareStaff(w, hosp, "Nurse"), 1, "the two midwives stay")
  eq(M.spareStaff(w, hosp, "Surgeon"), 0, "the only surgeon stays for the births")
  w.rooms = {}
  eq(M.spareStaff(w, hosp, "Nurse"), 3, "no Nursery: as before")
  eq(M.spareStaff(w, hosp, "Surgeon"), 1, "no Nursery: a surgeon to spare")
  rawset(_G, "TheApp", saved)

  -- A midwife is replaced by a better midwife while there is a Nursery.
  local hired = {}
  bot.canHireSkilled = function() return true end
  bot.hireCategory = function(_, cat) hired[#hired + 1] = cat return true end
  m.issue = function() return true end
  hosp.staff = {{humanoid_class = "Nurse", mp_id = 9,
      profile = {skill = 0.2, is_midwife = 1.0, getFullName = function() return "N" end}}}
  m:skilledStaff({day = 200, hosp = hosp, balance = 50000, rooms = {nursery = 1}})
  eq(hired[1], "Midwife", "a midwife for a midwife")
  m:skilledStaff({day = 300, hosp = hosp, balance = 50000, rooms = {}})
  eq(hired[2], "Nurse", "any nurse without a Nursery")

  -- A referred patient on the way was taken, not refused.
  local p = {hospital = hosp, tile_x = 1, mp_in_transit = {to = 2}}
  m.referrals, m.refer_refused = {[5] = {patient = p, to = 2, day = 1, seen = true}}, {}
  w.hospitals = {hosp, {name = "B"}}
  m:checkReferrals({day = 8, hosp = hosp})
  eq(m.refer_refused[2], nil, "on the way: a yes")
  p.mp_in_transit = nil
  m.referrals = {[5] = {patient = p, to = 2, day = 1, seen = true}}
  m:checkReferrals({day = 8, hosp = hosp})
  eq(m.refer_refused[2], 8, "still here: a no")

  -- How often a patient is referred: every 14 days and never again to one who
  -- said no; in SPECIALISTS every 3 days, and again a month after a no.
  local saved_session, saved_role = rawget(_G, "MultiplayerSession"), M.hasRole
  rawset(_G, "MultiplayerSession", {referable = function() return true end})
  local ally = {name = "B", countRoomOfType = function() return 1 end}
  local rw = {ui = {hospital = hosp}, hospitals = {hosp, ally}, mp_coop = {players = 2},
      mpMayTrade = function() return true end, mpRivals = function() return false end}
  local r = setmetatable({bot = {world = rw}, refer_refused = {}, referred_day = {}, last_referral = 10}, {__index = M})
  local function target(n) return (r:referTarget({mp_id = 1}, {"nursery"}, n)) end
  M.hasRole = function() return false end
  eq(target(13), nil, "3 days after the last one: not yet")
  eq(target(24), ally, "14 days after: again")
  M.hasRole = function() return true end
  eq(target(12), nil, "SPECIALISTS, 2 days after: not yet")
  eq(select(3, r:referTarget({mp_id = 1}, {"nursery"}, 12)), true, "the patient waits for it")
  eq(target(13), ally, "SPECIALISTS, 3 days after: again")
  -- The fax of such a patient stays open, and is answered with the referral.
  local told, today = {}, 12
  local icon = {hospital = hosp, mp_id = 77, type = "information", owner = {mp_id = 1,
      disease = {treatment_rooms = {"nursery"}}}, message = {choices = {{choice = "send_home"}, {choice = "wait"}}}}
  rw.ui.bottom_panel = {allMessageIcons = function() return {icon} end}
  r.answered, r.demand, r.referrals, r.research_need, r.rand = {}, {}, {}, {}, function() return 0 end
  r.available = function() return false end
  r.note = function() end
  r.issue = function(_, c) told[#told + 1] = c.kind .. ":" .. tostring(c.to or c.choice) return true end
  r.bot.say = function(_, _, _, _, fn) fn() end
  hosp.room_discoveries = {}
  local function answer() r:answerFaxes({day = today, hosp = hosp, rooms = {}, balance = 50000}) end
  answer()
  eq(#told, 0, "2 days after the last referral: the fax waits")
  today = 13
  answer()
  eq(table.concat(told, " "), "offer_patient:2 fax_choice:2", "a day later: referred, and the patient stays")
  r.last_referral, r.answered, told, today = 10, {}, {}, 12
  M.hasRole = function() return false end
  answer()
  eq(table.concat(told, " "), "fax_choice:1", "elsewhere: home")
  M.hasRole = function() return true end
  r.last_referral = 10
  r.refer_refused[2] = 20
  eq(target(49), nil, "SPECIALISTS, 29 days after a no: not yet")
  eq(target(50), ally, "SPECIALISTS, 30 days after a no: asked again")
  M.hasRole = function() return false end
  eq(target(400), nil, "elsewhere never again")
  M.hasRole = saved_role
  rawset(_G, "MultiplayerSession", saved_session)

  -- Midwives in trades: a team mate asks for one.
  rawset(_G, "TheApp", {rooms = {nursery.room_info}})
  w.rooms, w.ui = {nursery}, {hospital = hosp}
  local ann = {mp_id = 21, hospital = hosp, humanoid_class = "Nurse", profile = {is_midwife = 1.0, skill = 0.1,
      getFullName = function() return "A" end}}
  ann.fulfillsCriterion = function(_, cat) return cat == "Nurse" or cat == "Midwife" end
  local bob = {mp_id = 22, hospital = hosp, humanoid_class = "Nurse", profile = {skill = 0.9,
      getFullName = function() return "B" end}}
  bob.fulfillsCriterion = function(_, cat) return cat == "Nurse" end
  hosp.staff, hosp.balance = {ann, bob}, 50000
  function w.getEntityById(_, id) return id == 21 and ann or bob end
  local on_list = false
  local t = setmetatable({bot = {world = w, gameDay = function() return 100 end, canHire = function() return on_list end,
      peopleOfHospital = function() return {}, {} end},
      asked_staff = {}, blocked_spec = {}, gave = {}, note = function() end}, {__index = M})
  count = {Nurse = 3, Midwife = 2}
  eq(t:staffAskAnswer({entity = 21, cat = "Midwife"}), false, "its two midwives are kept")
  eq(t:staffAskAnswer({entity = 21, cat = "Nurse"}), false, "nor does one go as a nurse")
  eq(t:staffAskAnswer({entity = 22, cat = "Nurse"}), true, "the third nurse goes")
  on_list = true
  eq(t:staffAskAnswer({entity = 21, cat = "Midwife"}), true, "another midwife on the list: sent")
  count = {Nurse = 3, Midwife = 3}
  on_list = false
  eq(t:staffAskAnswer({entity = 21, cat = "Midwife"}), true, "a third midwife goes")
  -- A nurse promised to a team mate: not a midwife its Nursery needs.
  local offered
  t.issue = function(_, c) offered = c.staff return true end
  count = {Nurse = 3, Midwife = 2}
  t.hire_for = {Nurse = {index = 2, until_day = 200}}
  t:sendAskedStaff({day = 100, hosp = hosp})
  eq(offered, 22, "the other nurse, though more skilled")
  -- A Nursery short of a midwife is lent one, as a theatre a surgeon.
  local lacks = t:lackedStaff({hosp = hosp, day = 100, short = {{room = "nursery", cat = "Midwife", need = 2, have = 1,
      built = true, building = false}, {room = "ward", cat = "Nurse", need = 1, have = 0, built = true, building = false}}})
  eq(#lacks, 1, "asked for: one kind")
  eq(lacks[1].cat, "Midwife", "the midwife, not the nurse")
  rawset(_G, "TheApp", saved)
end
print("nursery ok")

-- Fewer staff than the rooms need (2026-12-10: one nurse for a pharmacy, a
-- ward and a cardiogram for nine months, her hire at 10 below the benches):
-- the patients waiting at those rooms raise the hire.
eq(M.shortStaffScore(1, 0), 10, "a nurse short, nobody waiting: 10")
eq(M.shortStaffScore(1, 14), 38, "a nurse short, 14 waiting at her rooms: above the benches")
eq(M.shortStaffScore(1, 60), 50, "no higher than 40 for the queues")
eq(M.shortStaffScore(2, nil), 12, "two short, no queue known")
print("short staff ok")

-- How far a room may be taken in (2026-12-10: an operating theatre built
-- 6x7 by the experts' recipe was taken in to 6x6, and its things did not fit).
do
  local saved = rawget(_G, "TheApp")
  local learned, Learned = M.learned, M.Learned
  TheApp = {rooms = {{id = "operating_theatre", minimum_size = 6}, {id = "gp", minimum_size = 4}}}
  M.learned, M.Learned = nil, nil
  eq(M.shrinkTo("operating_theatre", true), 6, "land to buy, no recipe: its smallest")
  eq(M.shrinkTo("operating_theatre", false), 7, "no land left: one more than its smallest")
  M.learned = {}
  M.Learned = {
    recipe = function(_, id) if id == "operating_theatre" then return {w = 6, d = 7, objects = {}} end end,
    extras = function() return {} end,
  }
  eq(M.shrinkTo("operating_theatre", true), 7, "the experts' 6x7 theatre: never below 7")
  eq(M.shrinkTo("gp", true), 4, "no recipe for a GP's office: its smallest")
  M.learned, M.Learned = learned, Learned
  TheApp = saved
end
print("shrink sizes ok")

-- An assistant's loan (Argus and Jan, 2026-11-21): in a month's last days,
-- once a month, with more than $10,000 in the bank it repays what leaves at
-- least $5,000.
do
  local today, month = {day = 25, last = 30}, 7
  local date = {dayOfMonth = function() return today.day end, lastDayOfMonth = function() return today.last end,
      monthOfGame = function() return month end}
  local issued = {}
  local m = setmetatable({bot = {world = {date = function() return date end}}, log = function() end, history = {},
      note = function() end, noteSpent = function() end,
      issue = function(_, cmd) issued[#issued + 1] = cmd return true end}, M)
  m:assistantLoan({loan = 20000, balance = 30000, day = 200})
  eq(#issued, 0, "not before the month's last days")
  today.day = 28
  m:assistantLoan({loan = 20000, balance = 30000, day = 203})
  eq(issued[1] and issued[1].amount, -20000, "the whole loan, $10,000 left")
  today.day = 29
  m:assistantLoan({loan = 5000, balance = 30000, day = 204})
  eq(#issued, 1, "once a month")
  month, today.day = 8, 31
  today.last = 31
  m:assistantLoan({loan = 8000, balance = 10000, day = 235})
  eq(#issued, 1, "not with $10,000 or less")
  m:assistantLoan({loan = 8000, balance = 12345, day = 235})
  eq(issued[2] and issued[2].amount, -5000, "in steps of $5000, leaving at least $5,000 (Argus, 2026-11-24)")
end
print("assistant loan ok")

-- A staff room beside the research department (Argus, 2026-11-22): a
-- hospital with research but its staff rooms far away wants another one.
do
  local researchers = 1
  local hosp = {countStaffOfCategory = function(_, cat) return cat == "Researcher" and researchers or 0 end}
  local function room(id, x, y)
    return {hospital = hosp, is_active = true, door = {tile_x = x}, room_info = {id = id},
        getEntranceXY = function() return x, y end}
  end
  local w = {rooms = {room("research", 50, 50), room("staff_room", 20, 20), room("gp", 52, 50)}}
  eq(M.staffFarFromResearch(w, hosp), true, "staff room far from research")
  w.rooms[#w.rooms + 1] = room("staff_room", 58, 55)
  eq(M.staffFarFromResearch(w, hosp), false, "a staff room beside research")
  eq(M.staffFarFromResearch({rooms = {room("staff_room", 20, 20)}}, hosp), false, "no research: nothing to say")
  -- (Jan, 2026-11-28: a staff room 17 tiles from research is near enough,
  -- and none is built for a research room without a researcher.)
  w = {rooms = {room("research", 41, 88), room("staff_room", 59, 85)}}
  eq(M.staffFarFromResearch(w, hosp), false, "17 tiles away is near enough")
  w = {rooms = {room("research", 50, 50), room("staff_room", 20, 20)}}
  researchers = 0
  eq(M.staffFarFromResearch(w, hosp), false, "no researcher: no staff room for research")
end
print("staff room by research ok")

-- A first staff room and toilets (M.comfortRooms): low while the opening
-- rooms are not all there, then above a ward or an extra GP's office, and
-- worth more the longer the hospital goes without them (2026-11-29: two bots
-- without the model never built a staff room and their hospitals collapsed).
do
  local function state(rooms, n, fatigue, patients, toilet)
    return {rooms = rooms, room_count = n, fatigue = fatigue or 0.2, patients = patients or 0, toilet = toilet or 0.3}
  end
  local basics = {gp = 1, pharmacy = 1, general_diag = 1}
  eq(M.comfortRooms(state({gp = 1}, 2), true), nil, "two rooms: no staff room yet")
  local early = M.comfortRooms(state({gp = 1, ward = 1, psych = 1}, 3), true)
  eq(early < 10, true, "while opening: the pharmacy and diagnosis first")
  local soon = M.comfortRooms(state(basics, 3), false)
  eq(soon > 30, true, "after the basics: above a ward (about 20)")
  local late = M.comfortRooms(state(basics, 8), false)
  eq(late > 45, true, "eight rooms without one: above an extra GP's office (about 42)")
  eq(late > soon, true, "worth more the longer it waits")
  eq(M.comfortRooms(state({gp = 1, staff_room = 1}, 20, 1), false), nil, "one there: no first one")
  eq(M.comfortRooms(state(basics, 40, 1), false), 75, "never above 75")
  local _, toilets = M.comfortRooms(state(basics, 5, 0.2, 5), false)
  eq(toilets, nil, "five patients: no toilets yet")
  _, toilets = M.comfortRooms(state(basics, 5, 0.2, 20), false)
  eq(toilets > 25, true, "twenty patients: toilets above a ward")
  local _, opening_toilets = M.comfortRooms(state({gp = 1}, 3, 0.2, 20), true)
  eq(opening_toilets < 10, true, "toilets wait for the opening rooms too")
end
print("staff room and toilets ok")

-- More staff rooms for more staff (M.moreStaffRooms; Argus, 2026-11-28:
-- Clive had one staff room for 56 staff, Argus three for 53).
do
  local function state(rooms, staff, fatigue)
    return {rooms = rooms, staff_total = staff, fatigue = fatigue or 0.3}
  end
  eq(M.moreStaffRooms(state({gp = 1}, 56)), nil, "no staff room yet: the first one's rule (M.comfortRooms)")
  eq(M.moreStaffRooms(state({staff_room = 1}, 18)), nil, "18 staff: one is enough")
  local clive = M.moreStaffRooms(state({staff_room = 1}, 56))
  eq(clive ~= nil and clive > 20, true, "56 staff, one staff room: another, soon")
  eq(M.moreStaffRooms(state({staff_room = 3}, 53)), nil, "Argus's three for 53")
  eq(M.moreStaffRooms(state({staff_room = 4}, 200)), nil, "at most four")
  eq(M.moreStaffRooms(state({staff_room = 2}, 56)) < clive, true, "worth less with two there")
end
-- A room for a specialist when patients wait for it (Jan, 2026-11-29: an
-- operating theatre only in March, when a surgeon came on the list).
eq(M.patientsWaitFor({waiting_for = {operating_theatre = 1}}, {}, "operating_theatre"), true,
    "a patient diagnosed for it in the hospital")
eq(M.patientsWaitFor({waiting_for = {}}, {operating_theatre = 2.4}, "operating_theatre"), true,
    "patients asking for it lately")
eq(M.patientsWaitFor({waiting_for = {}}, {operating_theatre = 0.8}, "operating_theatre"), false,
    "one undiagnosed patient who may need it: not yet")
-- A radiator and a plant in every room (Jan, 2026-11-29).
do
  local e = M.comfortExtras("gp", {})
  eq(e.radiator, 1, "a GP's office: a radiator")
  eq(e.plant, 1, "and a plant")
  eq(M.comfortExtras("ward", {radiator = 2}).radiator, 2, "more than one kept")
  eq(M.comfortExtras("staff_room", {sofa = 3}).radiator, 1, "a staff room: a radiator too")
end
print("more staff rooms ok")

-- Heating (Argus, 2026-11-28): the level back to medium a step a day; with
-- it there, once a week the corridor radiator with hot patients around it
-- (the heat map warm there) is sold; radiators put down lately keep others
-- away from their corner for a while.
do
  local issued, notes = {}, {}
  local warm = 0.45
  local off = {}
  local bot = {temperatureAround = function() return warm end, mayDo = function(_, job) return not off[job] end}
  local m = setmetatable({bot = bot, issue = function(_, cmd) issued[#issued + 1] = cmd return true end,
      note = function(_, line) notes[#notes + 1] = line end}, M)
  local st = {hosp = {opened = true, heating = {}}, heat = 8, day = 100, hot_spots = {}, radiators = {}}
  m:heating(st)
  eq(issued[1] and issued[1].kind, "set_heat", "too warm a level: set")
  eq(issued[1] and issued[1].level, 7, "one step down a day")
  st.heat = 3
  m:heating(st)
  eq(issued[2] and issued[2].level, 4, "too cold a level: one step up")
  st.heat = M.HEAT_LEVEL
  st.radiators = {{e = {mp_id = 41}, x = 50, y = 50}, {e = {mp_id = 42}, x = 80, y = 80}}
  st.hot_spots = {{51, 50}, {52, 51}, {50, 53}, {81, 80}}
  off.corridor = true
  m:heating(st)
  eq(#issued, 2, "corridor things left to its people: the radiator kept")
  off.corridor = nil
  m:heating(st)
  eq(issued[3] and issued[3].kind, "sell_object", "hot patients by a radiator: sold")
  eq(issued[3] and issued[3].object, 41, "the one most of them stand by")
  st.day = 103
  m:heating(st)
  eq(#issued, 3, "once a week")
  st.day = 110
  warm = 0.3
  m:heating(st)
  eq(#issued, 3, "the heat map not warm there: kept")
  st.hosp.heating.heating_broke = true
  st.heat = 8
  m:heating(st)
  eq(#issued, 3, "a broken boiler: nothing set")
  m:noteRadiator(10, 10, 200)
  eq(m:radiatorWaiting(15, 12, 205), true, "a radiator put down nearby lately: wait")
  eq(m:radiatorWaiting(30, 30, 205), false, "far from it: no wait")
  eq(m:radiatorWaiting(15, 12, 220), false, "two weeks later: no wait")
end
print("heating ok")

-- What an assistant may take on (M:mayTake): Argus, 2026-12-16, "The
-- assistant still buys heaters, even when the purchase of hallway items is
-- disabled": a corridor radiator needs both switches, corridor and heating.
do
  local off = {}
  local m = setmetatable({bot = {mayDo = function(_, job) return not off[job] end}, wishes = {}}, M)
  eq(m:mayTake("buy:radiator@12,40", true, true), true, "all on: a radiator")
  eq(m:mayTake("buy:radiator@12,40", true, false), false, "corridor things off: no radiator")
  eq(m:mayTake("buy:bench@12,40", true, false), false, "corridor things off: no bench")
  eq(m:mayTake("room:gp", true, false), true, "corridor things off: rooms still")
  off.heating = true
  eq(m:mayTake("buy:radiator@12,40", true, true), false, "heating off: no radiator")
  eq(m:mayTake("buy:plant@12,40", true, true), true, "heating off: plants still")
  off.heating = nil
  eq(m:mayTake("buy:radiator@12,40", false, false), false, "building left to the person: no radiator")
  eq(m:mayTake("room:gp", false, false), false, "building left to the person: no rooms")
  eq(m:mayTake("buy:land", false, false), true, "land still")
  off.plots = true
  eq(m:mayTake("buy:land", true, true), false, "plots off: no land")
  m.wishes["buy:radiator@12,40"] = true
  eq(m:mayTake("buy:radiator@12,40", true, false), true, "a team mate's wish: done all the same")
end
print("assistant switches ok")

-- A level goal that is not a whole number (Jan, 2026-11-29: on Lua 5.5 the
-- day's routine stopped at "%d" for it, so his assistant hired nobody).
eq(M.fmt("%s %d/%d", "value", 3, 87.2), "value 3/87", "a fraction for %d")
eq(M.fmt("%d%%", 40), "40%", "whole numbers as before")
print("format ok")

-- Asking an ally for a specialist (Jan, 2026-12-12): the least senior one
-- of that kind among the allies' staff, then the least skilled; one asked
-- lately is not asked again. An ally asked sends one it can do without.
do
  local flag = function(p, f) return p[f] == 1 end
  eq(M.seniority({is_junior = 1}, flag), 0, "a junior first")
  eq(M.seniority({}, flag), 1, "then a doctor")
  eq(M.seniority({is_consultant = 1}, flag), 2, "a consultant last")
  local function staff(id, profile, surgeon)
    profile.getFullName = function() return "Dr. " .. id end
    return {mp_id = id, profile = profile, humanoid_class = "Doctor",
        fulfillsCriterion = function(_, cat) return cat == "Surgeon" and surgeon end}
  end
  local cons = staff(1, {is_consultant = 1, skill = 0.1}, true)
  local doc_hi = staff(2, {skill = 0.9}, true)
  local doc_lo = staff(3, {skill = 0.5}, true)
  local junior = staff(4, {is_junior = 1, skill = 0.3}, true)
  local psych = staff(5, {is_junior = 1, skill = 0.1}, false)
  local away = staff(6, {is_junior = 1, skill = 0.1}, true)
  away.mp_in_transit = {to = 1}
  local function count(h, cat)
    local n = 0
    for _, st in ipairs(h.staff) do if st:fulfillsCriterion(cat) then n = n + 1 end end
    return n
  end
  local h2 = {staff = {cons, doc_hi, psych}, countStaffOfCategory = count}
  local h3 = {staff = {doc_lo, away, junior}, countStaffOfCategory = count}
  local saved_app = rawget(_G, "TheApp")
  TheApp = {rooms = {}}
  local m = setmetatable({bot = {flag = flag, world = {rooms = {}}}, asked_staff = {}}, {__index = M})
  function m.allies() return {{index = 2, hosp = h2}, {index = 3, hosp = h3}} end
  local list = m:askableStaff({day = 100}, "Surgeon")
  eq(#list, 4, "surgeons only, none on the way")
  eq(list[1].staff, junior, "the junior first")
  eq(list[1].ally.index, 3, "of hospital 3")
  eq(list[2].staff, doc_lo, "then the less skilled doctor")
  eq(list[3].staff, doc_hi, "then the other doctor")
  eq(list[4].staff, cons, "the consultant last")
  m.asked_staff[4] = 80
  eq(m:askableStaff({day = 100}, "Surgeon")[1].staff, doc_lo, "the junior asked 20 days ago: not again yet")
  eq(m:askableStaff({day = 200}, "Surgeon")[1].staff, junior, "two months later: again")
  TheApp = saved_app

  -- The answer: one of two surgeons with one theatre (two needed): kept,
  -- unless another surgeon is on its hiring list (and it has the money).
  local saved = rawget(_G, "TheApp")
  TheApp = {rooms = {{id = "operating_theatre", required_staff = {Surgeon = 2}}}}
  local mine = {balance = 50000}
  local s1 = staff(11, {skill = 0.4}, true)
  s1.hospital = mine
  function mine.countStaffOfCategory(_, cat) return cat == "Surgeon" and 2 or 0 end
  local w = {ui = {hospital = mine}, rooms = {{hospital = mine, room_info = {id = "operating_theatre"}}}}
  function w.getEntityById(_, id) return id == 11 and s1 or nil end
  local on_list = false
  local b = {world = w, canHire = function(_, cat) return cat == "Surgeon" and on_list end,
      gameDay = function() return 100 end}
  local a = setmetatable({bot = b, asked_staff = {}, blocked_spec = {}, note = function() end}, {__index = M})
  eq(a:staffAskAnswer({entity = 11, cat = "Surgeon"}), false, "its last two surgeons for its theatre: kept")
  on_list = true
  eq(a:staffAskAnswer({entity = 11, cat = "Surgeon"}), true, "another on its list: sent")
  mine.balance = 1000
  eq(a:staffAskAnswer({entity = 11, cat = "Surgeon"}), false, "no money for another: kept")
  mine.balance = 50000
  on_list = false
  function mine.countStaffOfCategory(_, cat) return cat == "Surgeon" and 3 or 0 end
  eq(a:staffAskAnswer({entity = 11, cat = "Surgeon"}), true, "a third surgeon: spare, sent")
  a.asked_staff[11] = 60
  eq(a:staffAskAnswer({entity = 11, cat = "Surgeon"}), false, "one it asked for itself 40 days ago: kept")
  a.asked_staff[11] = nil
  a.blocked_spec.Surgeon = {day = 90, room = "operating_theatre"}
  -- (Since 2026-12-13: what its rooms need, not every one it has.)
  eq(a:staffAskAnswer({entity = 11, cat = "Surgeon"}), true, "a theatre waited for one: the third is still spare")
  function mine.countStaffOfCategory(_, cat) return cat == "Surgeon" and 2 or 0 end
  on_list = true
  eq(a:staffAskAnswer({entity = 11, cat = "Surgeon"}), false, "but the two it needs are kept, whoever is on its list")
  on_list = false
  a.blocked_spec.Surgeon = nil
  -- (Money offered, the staff window's ask: one of two goes for six months'
  -- pay, not for less, and never its last one.)
  function mine.countStaffOfCategory(_, cat) return cat == "Surgeon" and 2 or 0 end
  s1.profile.wage = 200
  eq(a:staffAskAnswer({entity = 11, cat = "Surgeon", price = 1000}), false, "five months' pay: kept")
  eq(a:staffAskAnswer({entity = 11, cat = "Surgeon", price = 1200}), true, "six months' pay: sent")
  function mine.countStaffOfCategory(_, cat) return cat == "Surgeon" and 1 or 0 end
  eq(a:staffAskAnswer({entity = 11, cat = "Surgeon", price = 5000}), false, "its only surgeon: kept")
  s1.hospital = {}
  eq(a:staffAskAnswer({entity = 11, cat = "Surgeon"}), false, "not its own any more")
  TheApp = saved
end
print("asking for staff ok")

-- SPECIALISTS (Jan, 2026-12-12): a Mind or Body hospital's research room
-- gets its researcher from the Lab (asked for like any specialist), and the
-- hospital whose role hires a kind the team lacks hires one for them.
do
  local saved = {M.specialistsMayHire, M.spareStaff, M.shortStaff, M.emergencyRooms}
  local mind, body, lab = {}, {}, {}
  local roles = {[mind] = "Psychiatrist", [body] = "Surgeon", [lab] = "Researcher"}
  M.specialistsMayHire = function(_, h, cat)
    if not roles[h] then return nil end
    return roles[h] == cat
  end
  local shorts = {[mind] = {{room = "research", cat = "Researcher", need = 1, have = 0, built = true,
      building = false, emergency = false}}}
  M.shortStaff = function(_, h) return shorts[h] or {} end
  M.emergencyRooms = function() return {} end
  local spare = 0
  M.spareStaff = function() return spare end
  local m = setmetatable({bot = {world = {}}}, {__index = M})
  function m.allies() return {{index = 1, hosp = mind}, {index = 2, hosp = body}} end
  eq(table.concat(m:hireForAllies({hosp = lab}), ","), "Researcher", "the Lab hires one for Mind's research room")
  spare = 1
  eq(#m:hireForAllies({hosp = lab}), 0, "one to spare: offered, none hired")
  spare = 0
  eq(#m:hireForAllies({hosp = body}), 0, "Body hires no researchers")
  local asker = setmetatable({bot = {world = {}}, blocked_spec = {}}, {__index = M})
  eq(#asker:lackedStaff({short = shorts[mind], hosp = mind, day = 10}), 1, "Mind asks the team for a researcher")
  roles[mind] = nil
  eq(#asker:lackedStaff({short = shorts[mind], hosp = mind, day = 10}), 0, "elsewhere a research room just waits")
  eq(#m:hireForAllies({hosp = lab}), 0, "and nobody hires for it")
  M.specialistsMayHire, M.spareStaff, M.shortStaff, M.emergencyRooms = saved[1], saved[2], saved[3], saved[4]
end
print("specialists for the team ok")

-- One offer of a kind at a time (Jan, 2026-12-12: several bots offered him
-- the same surgeon, and every ally sent the same research to everybody).
do
  local h = {mp_staff_offered = {Surgeon = 100}}
  eq(M.offeredLately(h, "Surgeon", 110), true, "a surgeon offered 10 days ago: no other bot offers one")
  eq(M.offeredLately(h, "Surgeon", 130), false, "30 days later: again")
  eq(M.offeredLately(h, "Psychiatrist", 110), false, "another kind: not held back")
  eq(M.offeredLately({}, "Surgeon", 110), false, "never offered")
  local function icon(kind, to, items) return {message = {mp_offer = {kind = kind, to = to, items = items}}} end
  local icons = {icon("research", 1, "a;b"), icon("research", 2, "c"), icon("staff", 1, nil), {message = "text"}}
  local w = {ui = {bottom_panel = {allMessageIcons = function() return icons end}}}
  local open = M.openResearchOffers(w, 1)
  eq(open.a and open.b and not open.c and true or false, true, "research offered to hospital 1: a and b")
  eq(next(M.openResearchOffers({ui = {}}, 1)), nil, "no message panel: nothing")
  -- Requests for research (handlers.ask_research) are no offers.
  icons[1].message.mp_offer.ask = true
  eq(M.openResearchOffers(w, 1).a, nil, "a request is no offer")
  eq(M.openResearchOffers(w, 1, true).a, true, "but an open request")
end
print("one offer at a time ok")

-- A person is asked by fax, never in the chat, and for the same thing only
-- once a year; a bot in the (private) chat (Argus, 2026-12-23).
do
  local saved = {M.researchValue, rawget(_G, "MultiplayerSession"), rawget(_G, "TheApp")}
  MultiplayerSession = {RIVAL_MIN_PRICE = 1000}
  local rt = {id = "x_ray", name = "X-Ray", objects_needed = {x_ray = 1}}
  TheApp = {rooms = {rt, x_ray = rt}, objects = {}}
  M.researchValue = function() return 2400 end
  local mine, theirs = {name = "mine"}, {name = "theirs"}
  local target = {index = 2, hosp = theirs, who = {bot = false, names = {"Argus"}, peers = {1}}}
  local said, sent = {}, {}
  local world = {mp_coop = {}, ui = {hospital = mine}, hospitals = {mine, theirs}}
  local bot = {world = world, sharesWithPerson = function() return false end,
      say = function(_, line) said[#said + 1] = line end}
  local item = {kind = "e", key = "e:x_ray", name = "X-Ray", object = {id = "x_ray"}}
  MultiplayerSession.shareableResearch = function(from) return from == theirs and {item} or {} end
  local m = setmetatable({bot = bot, demand = {}, lacking = {}, faxed_for = {}, player_asked = {},
      rival_staff_asked = {}}, {__index = M})
  function m.neededRooms() return {x_ray = 1} end
  function m.askable(_, _, rivals) return rivals and {target} or {} end
  function m.knob() return 1 end
  function m.lackedStaff() return {} end
  function m.note() end
  function m.issue(_, cmd) sent[#sent + 1] = cmd return true end
  local s = {month = 20, day = 600, balance = 50000, hosp = mine}
  m:askForNeeds(s)
  if #sent == 1 then
    eq(sent[1].kind .. " " .. sent[1].to .. " " .. sent[1].items, "ask_research 2 e:x_ray", "a person gets a fax")
    eq(sent[1].price >= 1000, true, "a rival is offered at least the least price")
  else
    eq(#sent, 1, "a person gets a fax")
  end
  eq(#said, 0, "and nothing in the chat")
  s.month, s.day = 21, 630
  m:askForNeeds(s)
  eq(#sent, 1, "not again the next month")
  s.month, s.day = 33, 990
  m:askForNeeds(s)
  eq(#sent, 2, "a year later: once more")
  s.month, s.day, s.balance = 50, 1500, 1000
  m:askForNeeds(s)
  eq(#sent, 2, "not without the money")
  M.researchValue, MultiplayerSession, TheApp = saved[1], saved[2], saved[3]
end
print("requests to people by fax ok")
