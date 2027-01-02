-- The bot's hospital manager (scripts/multiplayer/bot.lua): instead of a
-- fixed building order it looks at its hospital every game day, as a player
-- looks at the screen, and does what is needed most.
--
--  * It reads the hospital (Manager:assess): patients and the rooms their
--    diseases need (built or not), queues per room type, staff and their
--    tiredness, reception, litter, worn machines, thirst, warmth, toilets,
--    money, loan, reputation and how far it is from the level's goals.
--  * Every possible project (a room, a second room of a busy type, a member
--    of staff, a desk, benches, a drinks machine, radiators, land) gets a
--    score from those needs (Manager:projects); the best one it can afford
--    is done, one every one to three game days, like a person would.
--  * Smaller things happen on their own: a handyman to a machine half worn,
--    heating, prices once a month, loans, research aimed at a disease it
--    cannot treat, the faxes about patients, VIPs and epidemics.
--  * Machines are looked after: a new machine for one worn down by its
--    repairs, a room destroyed by an exploding machine built again where it
--    stands, land bought (borrowing for it) when there is no floor left.
--  * In a race it throws out evil handymen and shoots attack rats (after
--    a week or two, as a busy player would), more handymen for a broken
--    boiler, a word to whoever
--    played the trick; it aims its own dirty tricks at whoever leads.
--  * A research room with two desks, a researcher placed in it, and its
--    research shared for free with its allies when they lack it.
--  * A plan from a language model (Manager:applyPlan, through the server)
--    can raise the scores of some projects (never prices: bots keep them);
--    the manager still checks everything and plays on without it. The
--    report for it starts with the hospital's problems (Manager:problems),
--    and its most urgent choices come before the manager's own ideas.
--
-- Like the rest of the bot it never uses the game's random numbers.

local M = {}
M.__index = M

-- string.format that rounds a fraction given for %d instead of failing:
-- Lua 5.3 and later refuse it ("number has no integer representation"), and
-- one such line used to end the whole day's routine (Lua 5.5 on the servers,
-- 2026-11-29: a level goal that was not a whole number stopped an assistant
-- hiring a doctor).
local function fmt(pattern, ...)
  local ok, text = pcall(string.format, pattern, ...)
  if ok then return text end
  local n, values = select("#", ...), {...}
  for i = 1, n do
    local v = values[i]
    if type(v) == "number" then
      values[i] = (v ~= v or v == math.huge or v == -math.huge) and 0 or math.floor(v + 0.5)
    end
  end
  return string.format(pattern, (table.unpack or unpack)(values, 1, n))
end
M.fmt = fmt -- (tests)

--! A level goal's value as a number, 0 for none or not a number (a
--! referral before any patient was cured or died made the cure rate 0 / 0
--! in the game until the next one, Hospital:updatePercentages).
local function goal_now(ok, now)
  now = ok and tonumber(now) or 0
  if now ~= now or now == math.huge or now == -math.huge then return 0 end
  return now
end

-- Rooms it leaves alone (none: the training room is run by M:training).
local SKIP_ROOMS = {}
-- Doctors with a skill a room needs.
local SPECIALISTS = {Psychiatrist = true, Surgeon = true, Researcher = true}
-- Staff with a skill a room needs, and whose work they can do besides: a
-- doctor's, a nurse's (a Midwife, for the Nursery: nurses and midwives are on
-- one hiring list).
local BASE_CLASS = {Psychiatrist = "Doctor", Surgeon = "Doctor", Researcher = "Doctor", Midwife = "Nurse"}
-- Kept in the bank for wages and repairs.
local RESERVE = 3000
-- A patient it has no room for (and cannot build one now): this share is
-- referred to a team mate with the rooms, the rest sent home; and at most one
-- referral to the same hospital in this many game days (the person there
-- gets a fax for each one, Jan on eu2).
-- (Jan, 2026-11-28: referring is what multiplayer adds, and the bots let
-- most such patients wait or sent them home: now a patient it cannot treat
-- goes to an ally who can, one referral in this many game days, the allies
-- in turn; an ally who said no is not asked again, M:checkReferrals.)
local REFER_GAP_DAYS = 14
-- SPECIALISTS: referring is how the level works, and often only one ally has
-- the room: a referral every few days, and one who said no is asked again
-- after a month (Jan, 2027-01-02: Mind and Lab bots lost their mothers).
local REFER_GAP_SPECIALISTS, REFER_AGAIN_SPECIALISTS = 3, 30
-- A room nobody has used for this many game days (about 5 months) is taken
-- down for its floor (Jan, eu2), and none of the kind is built again for
-- REMOVED_REBUILD_DAYS unless patients keep asking for it. While the level's
-- hospital value is a goal not met yet: only after VACANT_DAYS_VALUE (a
-- year) and with no space left (M:projects, M:outOfSpace).
local VACANT_DAYS, VACANT_DAYS_VALUE = 150, 360
local REMOVED_REBUILD_DAYS = 180
-- A corridor object bought again within a week, with no more of them than
-- before the last purchase (the game refused it: never placed), is not
-- bought again for this many days (M:projects, M:doProject).
local REFUSED_BUY_WEEK, REFUSED_BUY_DAYS = 7, 20
-- A kind of room a person sharing the hospital took away is not built again
-- by the bot for a year, while they play, unless they ask for it (Jan,
-- 2026-11-14: he sold the research room, everything researched, and the bot
-- built it again; he could not stop it). Bot.mate_removed, M:mateRemoved.
local MATE_REMOVED_DAYS = 365
-- Rooms used by staff, not patients: used while staff are in them.
local STAFF_ROOMS = {staff_room = true, training = true, research = true}
-- Never taken down for being empty (a hospital without them is no hospital).
-- (Toilets too: their visits never reach the door's count, and a visit
-- is too short to be seen at a daily look; M:noteRoomUse.)
local KEEP_ROOMS = {gp = true, toilets = true}
-- Rooms worth a second (third) copy when their queues grow.
-- (GP's offices: 10. Argus, 2026-11-28: Fergus, Clive and Agnes had their
-- 6 with queues of 14 to 24 each and floor to spare; his own 8 had none.
-- 14, Argus 2026-11-30: Bertie's 10, each with its doctor, had 5 or 6
-- waiting at each.)
local COPIES = {gp = 14, pharmacy = 2, general_diag = 3, psych = 2, ward = 2, toilets = 3, staff_room = 4,
    cardiogram = 2, scanner = 2, ultrascan = 2, blood_machine = 2, x_ray = 2, inflation = 2,
    fracture_clinic = 2, hair_restoration = 2, slack_tongue = 2, electrolysis = 2, dna_fixer = 1,
    jelly_vat = 1, decontamination = 1, operating_theatre = 2, research = 1, nursery = 2}
-- Big rooms whose second (third) copy waits while the floor is scarce (no
-- land left to buy): only for patients queueing for the ones it has, and only
-- while FLOOR_KEEP tiles stay free for the small rooms every patient goes
-- through (GP's offices, diagnosis): M:bigCopyBlocked. (Jan's 3-year races,
-- 2026-12-10: without the language model's plans, Bot Agnes on level 5's
-- cramped side built four operating theatres and two wards on her three
-- plots, found no floor for a GP's office from month 18 and lost: queues of
-- 20, 139 deaths, $200,000 unspent. The bot with the plans, on the same land,
-- built two theatres, one ward and eight GP's offices.)
local BIG_COPIES = {operating_theatre = true, ward = true, nursery = true}
local FLOOR_KEEP = 50
M.FLOOR_KEEP = FLOOR_KEEP
-- Staff rooms: one for every this many staff, up to COPIES.staff_room
-- (Argus, 2026-11-28: Clive had one with 4 sofas for 56 staff, six doctors
-- in it at once; Argus has three with 6 sofas each for 53).
local STAFF_PER_STAFF_ROOM = 18
-- Sofas a new staff room gets besides the one it needs (more where they fit).
local STAFF_ROOM_SOFAS = 3
M.STAFF_PER_STAFF_ROOM = STAFF_PER_STAFF_ROOM
-- Queue per room above which another room of the type helps.
local BUSY_QUEUE = 5
-- A GP's office: another one once more than this many wait per office
-- (Argus, 2026-11-28: "build another when a queue exceeds 2-3").
local GP_BUSY_QUEUE = 3
-- Spending for the hospital's value (Argus, 2026-11-30): once the bank has
-- VALUE_PUSH_CASH of the money goal (a level with none: VALUE_PUSH_CURED of
-- the cures it asks for) while the value goal is not met, the money goes to
-- what adds value: every plot it can get, a decontamination room nobody is
-- sent to (its queue set to 0), and an atom analyser and a computer in each
-- research department, until the value is reached. Their score: above
-- corridor things and most rooms. Not before VALUE_PUSH_FROM (game days:
-- where the starting money is half the money goal already, the bots spent
-- it all on land in their first fortnight), and never the bank below half
-- the money goal (M.valueSpare).
local VALUE_PUSH_CASH, VALUE_PUSH_CURED, VALUE_PUSH_SCORE, VALUE_PUSH_FROM = 0.5, 0.9, 40, 120
local VALUE_RESEARCH_OBJECTS = {"analyser", "computer"}

--! Is it time to spend for the hospital's value (see VALUE_PUSH_CASH)?
--!param s the state (M:assess): day, goals, goal_progress
function M.valuePush(s)
  local value = s.goal_progress and s.goal_progress.value
  if not value or value >= 1 or (s.day or 0) < VALUE_PUSH_FROM then return false end
  if s.goals.balance then return (s.goal_progress.balance or 0) >= VALUE_PUSH_CASH end
  local cured = s.goal_progress.num_cured
  return cured ~= nil and cured >= VALUE_PUSH_CURED
end

--! The money a value purchase may use: what is in the bank above half the
--! money goal (and above `reserve`).
function M.valueSpare(s, reserve)
  local cash = s.goals and s.goals.balance
  return s.balance - math.max(reserve, cash and cash.want * VALUE_PUSH_CASH or 0)
end
-- What each patient waiting above that line is worth to another room (a
-- queue of 10 for one room: 18, above a bench's 15).
local BUSY_ROOM_SCORE = 3
-- Fewer staff of a kind than its rooms need: each patient waiting at those
-- rooms adds this to the hire, up to the most (M.shortStaffScore; 7 waiting:
-- 24, above most benches).
local STAFF_QUEUE_SCORE, STAFF_QUEUE_MAX = 2, 40
-- The model's plan names a room the hospital has: another one only while at
-- least this many patients per room wait for those (M.planRoomWanted).
local PLAN_COPY_QUEUE = 2
-- With this much in the bank, shorter queues are worth another room and one
-- more copy of a type is allowed (the money is no use in the bank: the bots
-- of 2026-11-03 ended two years with $100k-150k and a falling reputation).
local RICH = 40000
-- A project this urgent may be paid with a loan (a repair, land, a machine).
local URGENT = 20
-- Game days before it deals with a dirty trick (an evil handyman, rats): a
-- player notices them only after a while.
local NOTICE_DAYS = {10, 18}
-- Game days before it finds a litter bomb on its floor, by its level (the
-- fuse burns 16 days: an easy bot is often too late).
local BOMB_NOTICE_DAYS = {easy = {8, 18}, normal = {3, 8}, hard = {1, 3}}
-- Game hours of fuse below which it leaves a bomb where it lies: it throws
-- one the day after picking it up, so it would go off in its hands anyway,
-- at some other spot (Jan, 2026-11-14: Bertie picked one up with 39 hours
-- left).
local BOMB_LEAVE_HOURS = 75
-- Game days between research offers to the same ally.
local SHARE_DAYS = 21
-- (A bot sharing a person's hospital: once a month, without asking them
-- first. Jan, 2026-11-14: it kept asking him whether to share.)
local SHARE_MATE_DAYS = 30
-- Game days between specialists sent to the same ally (of one kind), and
-- between asking the allies for one (an emergency: sooner).
-- (Asks: the same kind at most once in 3 months, Jan 2026-11-12; an
-- emergency sooner, it is over in days.)
local GIVE_DAYS, ASK_DAYS, ASK_DAYS_EMERGENCY = 20, 90, 7
-- Game days after anybody offered a hospital staff of a kind (its
-- mp_staff_offered, MultiplayerSession's create_offer) before a bot offers
-- it another of that kind by itself (Jan, 2026-12-12: several bots offered
-- him a surgeon in one go). Asked for, it sends one anyway.
local OFFER_QUIET_DAYS = 30
-- Game days between faxes asking an ally for a member of staff of one kind
-- (M:askStaff; an answer comes within MultiplayerSession.OFFER_DAYS = 20),
-- and before the same one is asked for again (they said no).
local ASK_STAFF_DAYS, ASK_SAME_DAYS = 25, 60
-- Game days it keeps someone it asked for, or the kind a room it waits to
-- build needs, when an ally asks in turn (M:staffAskAnswer).
local KEEP_ASKED_DAYS = 120
-- An ask with money for one it would keep: sent for this many months of their pay.
local ASK_PRICE_MONTHS = 6
-- Game days a specialist must be missing (a room waits for one, or cannot work
-- without one) before the allies are asked for one (an emergency: sooner), and
-- before an allied bot lends one although the ally could hire (Jan, 2026-11-07:
-- no bot ever asked).
local LACK_DAYS, LACK_EMERGENCY_DAYS = 10, 3
-- The most benches by a room's door and by a reception desk (as many as
-- the queue needs, M:projects). (Were 4 and 6: Jan, 2026-11-13, seven
-- patients waited for Bertie's operating theatre, four of them standing.)
local BENCHES_AT_DOOR, BENCHES_AT_DESK = 8, 10
-- A radiator or a plant in the corridor only with none of its kind this
-- many tiles near, and a radiator only where the heat map is cold there
-- (Bot.COLD, about 12 degrees). Jan, 2026-11-13: Clive had 84 radiators
-- and 40 plants, rows of them between the doors.
local COMFORT_APART = 5
-- Reception: a desk (and a receptionist for it) for every DESK_PATIENTS
-- patients in the hospital, at most MAX_DESKS; one more while the queue
-- is long with every desk staffed. (Jan, 2026-11-13. A receptionist checks
-- in a patient every 4 + 50 x (1 - skill) game hours, a day being 50:
-- about two a day at average skill; while the only one is on a break,
-- nobody is checked in.)
local DESK_PATIENTS, MAX_DESKS, DESK_QUEUE = 40, 3, 8

--! Is there a corridor object `id` within r tiles of x, y (s.comfort)?
local function comfort_near(s, id, x, y, r)
  for _, c in ipairs(s.comfort or {}) do
    if c[1] == id and math.abs(c[2] - x) <= r and math.abs(c[3] - y) <= r then return true end
  end
  return false
end
-- Money left after a plot bought for the hospital's value (not for room).
local VALUE_LAND_SPARE = 15000
-- Game days between warnings that an opponent can win (4 months).
local RIVAL_WARN_DAYS = 120
-- A failing hospital is looked at from the second game year (Jan, 2026-11-08:
-- the thresholds stay, "with the exception of year 1": no review by the
-- advisor and no ask to the allies before month 13 of the game), and at most
-- every RESCUE_DAYS (3 months).
local RESCUE_FROM_MONTH, RESCUE_DAYS = 13, 90
-- A bot sharing a person's hospital that may answer its faxes opens it from
-- this game day on (mid-January), if the person has not (M:think).
local OPEN_BY_DAY = 15
-- Waiting areas (Jan, 2026-11-03): by each room's door and the reception
-- benches for the queue, a plant and a radiator, and a drinks machine by
-- every third, within WAITING_R tiles. Not by rooms nobody queues for.
local WAITING = {bench = true, plant = true, radiator = true, drinks_machine = true}
-- A drinks machine serves the waiting places this many tiles around it.
local DRINKS_R = 8
local WAITING_R = 4
-- Thirsty patients this near a waiting place (a box) count for it.
local DRY_R = 6
-- Heating (Argus, 2026-11-28): the level stays at medium, HEAT_LEVEL of 10;
-- radiators go where patients are cold and leave where they are hot. A
-- patient is cold below COLD_WARMTH and hot above HOT_WARMTH (the game's
-- comfort, Humanoid:tickDay: 11 to 18 degrees; the bots counted hot from
-- 0.75, never reached, so they only ever turned the heating up: Fergus,
-- Agnes and Clive had it at 8).
local HEAT_LEVEL = 5
local COLD_WARMTH, HOT_WARMTH = 0.22, 0.36
-- A radiator warms its corner slowly: none more within RADIATOR_WAIT_R
-- tiles for RADIATOR_WAIT_DAYS game days after one was put there.
local RADIATOR_WAIT_R, RADIATOR_WAIT_DAYS = 8, 14
-- Once a game week a corridor radiator with at least HOT_PATIENTS hot
-- patients within HOT_R tiles, where the heat map is above HOT_HEAT, is sold.
local HOT_R, HOT_PATIENTS, HOT_HEAT = 4, 3, 0.38
M.HEAT_LEVEL, M.COLD_WARMTH, M.HOT_WARMTH = HEAT_LEVEL, COLD_WARMTH, HOT_WARMTH
local MAX_HANDYMEN = 8
-- Junior doctors (Argus, 2026-11-14): looked for every JUNIOR_DAYS; from
-- JUNIORS_GONE_DAY on (the 4th month) none works anywhere but in training.
local JUNIOR_DAYS, JUNIORS_GONE_DAY = 7, 90
-- Nurses, handymen and receptionists (Argus, 2026-11-14): from the 4th month
-- one at or below this skill is replaced by one above it, once a week each.
local STAFF_MIN_SKILL = 0.75
local SKILLED = {"Nurse", "Handyman", "Receptionist"}
-- The specialist a junior is (one nobody else may replace is kept).
local JUNIOR_SKILLS = {is_surgeon = "Surgeon", is_psychiatrist = "Psychiatrist", is_researcher = "Researcher"}
-- Handymen's jobs (UIStaff.raiseHandymanPriority, +0.1 a step): the first
-- mostly repairs while there are machines, the others mostly clean while
-- there is litter.
local HANDYMAN_FOCUS = 0.6
local NO_WAITING = {staff_room = true, research = true, training = true}
-- Rooms that earn the most: repaired and looked after first.
local EARNERS = {operating_theatre = 25, scanner = 10, x_ray = 8, cardiogram = 8, ultrascan = 8,
    fracture_clinic = 8, inflation = 8, dna_fixer = 8, hair_restoration = 6, slack_tongue = 6, electrolysis = 6,
    jelly_vat = 6, decontamination = 6, blood_machine = 6}
-- The score a team mate's wish adds: before the bot's own ideas, after the
-- basics of an opening hospital (90 and more).
local WISH = 50
-- At least this score for a wished project: before everything else.
local WISH_FIRST = 100
-- The size a bot gives a room (square). A room for one doctor or one machine
-- gets the game's smallest (Jan, 2026-11-11: bots' rooms were too large and
-- the land was gone early; a GP's office of 4x4 instead of 5x5 is a third
-- less floor). One more than the smallest only where more floor serves more
-- people: beds, seats, loos, desks, lecture chairs. Bot:layoutSpot puts a
-- room snugly against walls and other rooms, so floor is left for the GP's
-- offices a busy hospital needs later (a 3-year level 7 race: land gone by
-- month 7, GP queues of 60 to 80). Extras that do not fit are sold.
-- An X-ray room one more too: at its smallest, 6 x 6, the radiation shield
-- found no place beside the machine in 12 of 16 rooms (a 2-year race on
-- level 6, 2026-11-12).
local SIZES = {ward = 7, nursery = 7, staff_room = 6, toilets = 5, research = 6, training = 5, x_ray = 7}
-- The training room: 3 lecture chairs, at most 3 students at once (more
-- learn slower each: 2/(n-1) of the rate; Argus, 2026-11-13: with 4 to 6
-- the students learned very slowly, so no more than 3 even where an older
-- room has more chairs), the days between reviews of the teacher (a
-- year, first in the 2nd month) and, from the 3rd year, of the staff. Until
-- the 3rd year its chairs are kept full, with students hired while the bank
-- holds TRAIN_HIRE_FLOOR; from then on new doctors are juniors trained first
-- (M:training).
local CHAIRS_MIN, CHAIRS_MAX = 3, 3
local MAX_STUDENTS = 3
local TEACHER_REVIEW_DAYS, FIRST_TEACHER_REVIEW = 360, 31
local STAFF_REVIEW_FROM, STAFF_REVIEW_DAYS = tonumber(os.getenv("MP_BOT_STAFF_REVIEW_FROM") or "") or 720, 30
local TRAIN_HIRE_FLOOR = 10000
-- What a player puts into a new room besides what it needs: warmth, a
-- plant, a bin; comfort in the staff room; more toilets and beds.
local EXTRAS = {
  staff_room = {sofa = 1, tv = 1, pool_table = 1, radiator = 1, plant = 1},
  toilets = {loo = 1, sink = 1, radiator = 1},
  -- (Four beds in all: Jan, 2026-11-11.)
  ward = {bed = 3, radiator = 1, plant = 1},
  -- (Two beds in all: a mother rests in hers while the next one is in labour.)
  nursery = {nursery_bed = 1, radiator = 1, plant = 1},
  psych = {radiator = 1, plant = 1, bookcase = 1},
  -- (A second desk: room for a second researcher.)
  research = {desk = 1, radiator = 1, plant = 1},
  -- (Three students at a time.)
  training = {lecture_chair = 2, radiator = 1},
}
local DEFAULT_EXTRAS = {radiator = 1, plant = 1, bin = 1}

--! The smallest size of a room type (the game's minimum, the staff room's 5).
local function smallest_size(id)
  for _, rt in ipairs(TheApp.rooms) do
    if rt.id == id then return math.max(rt.minimum_size or 4, id == "staff_room" and 5 or 0) end
  end
end

--! How far a room is taken in when there is no floor and no land left
--! (M:projects, edit:shrink): one more than its smallest size, room for its
--! plant and radiator (Jan, 2026-11-14: Clive's research room lost both,
--! taken in twice); a normal or hard bot's research room no smaller than 6
--! (its three desks).
local function shrink_size(id)
  local s = smallest_size(id)
  if not s then return nil end
  s = s + 1
  if id == "research" and (M.hard or M.research_heavy) then s = math.max(s, 6) end
  return s
end

--! The planned size of a room type (SIZES, else the smallest).
-- (A bot set to research hard, Bot.research_heavy: a bigger room with four
-- desks, a researcher at each. Jan's test of 2026-11-12.)
local function SIZES_OF(id)
  if id == "research" and M.research_heavy then return 8 end
  -- (A hard bot: three desks, three researchers; a 7 x 7 room holds them.)
  if id == "research" and M.hard then return 7 end
  return SIZES[id] or smallest_size(id)
end

-- Research shares, every bot (its own hospital, or an assistant allowed to
-- set them): all of the research (100%) over the areas with something left
-- to research, none to specialisation (Argus, 2026-11-28: the share of an
-- area that was done was lost, and specialisation goes nowhere unless a
-- disease is picked). Argus, 2026-11-30: while diagnosis or cure equipment
-- is left, 10% improvements, 50% drugs and 40% to one of the two, taking
-- turns: diagnosis until it finds a new room, then cure until it finds one,
-- and so on, so that rooms of both kinds come; improvements never above
-- 20% then. Once both are done, 20% improvements and 80% drugs. An area
-- with nothing left gives its share to the largest one still open.
-- (It replaces the hard bots' 70% cure of their first two years, Jan
-- 2026-11-12.)
local RESEARCH_TURNS = {drugs = 50, improvements = 10, equipment = 40}
local RESEARCH_DONE_EQUIPMENT = {drugs = 80, improvements = 20}
local RESEARCH_AREAS = {"cure", "diagnosis", "drugs", "improvements", "specialisation"}
M.RESEARCH_TURNS, M.RESEARCH_DONE_EQUIPMENT = RESEARCH_TURNS, RESEARCH_DONE_EQUIPMENT

--! How many machines (rooms) of each equipment area research has found in
--! `hosp` so far: {cure = n, diagnosis = n} (those the level started with
--! not counted).
function M.equipmentFound(hosp)
  local found = {cure = 0, diagnosis = 0}
  local research = hosp and hosp.research
  local cfg = hosp and hosp.world and hosp.world.map and hosp.world.map.level_config
  if not (research and research.research_progress and cfg and cfg.objects) then return found end
  for item, progress in pairs(research.research_progress) do
    local area = type(item) == "table" and item.research_category
    local c = area and item.thob and cfg.objects[item.thob]
    if c and found[area] and progress.discovered and c.StartAvail ~= 1 then
      found[area] = found[area] + 1
    end
  end
  return found
end

--! The research shares a bot wants now (area -> percent, 100 in all), or
--! nil: leave them (nothing left to research).
--!param policy the hospital's research_policy; drain: the research
--! department's drain (an area researching it has nothing to research yet:
--! it gets no share); found: M.equipmentFound (whose turn it is)
function M.researchWanted(policy, drain, found)
  if not policy then return nil end
  local function open(area)
    local c = policy[area]
    return c and c.current and c.current ~= drain and true or false
  end
  local shares
  if open("diagnosis") or open("cure") then
    local turn
    if open("diagnosis") and open("cure") then
      found = found or {}
      turn = (found.diagnosis or 0) <= (found.cure or 0) and "diagnosis" or "cure"
    else
      turn = open("diagnosis") and "diagnosis" or "cure"
    end
    shares = {[turn] = RESEARCH_TURNS.equipment, drugs = RESEARCH_TURNS.drugs,
        improvements = RESEARCH_TURNS.improvements}
  else
    shares = {drugs = RESEARCH_DONE_EQUIPMENT.drugs, improvements = RESEARCH_DONE_EQUIPMENT.improvements}
  end
  local want, left, best = {}, 0, nil
  for _, area in ipairs(RESEARCH_AREAS) do
    local n = shares[area]
    if n and open(area) then
      want[area] = n
      if not best or n > want[best] then best = area end
    elseif n then
      left = left + n
    end
  end
  if not best then return nil end
  want[best] = want[best] + left
  for _, area in ipairs(RESEARCH_AREAS) do want[area] = want[area] or 0 end
  return want
end

--! Set the research shares (lowered ones first, so the raised ones have
--! room), a few days apart at most once.
function M:researchPolicy(s)
  local research = s.hosp.research
  local policy = research and research.research_policy
  local want = M.researchWanted(policy, research and research.drain, M.equipmentFound(s.hosp))
  if not want or (self.research_set_day and s.day - self.research_set_day < 7) then return end
  local lower, raise = {}, {}
  for _, area in ipairs({"cure", "diagnosis", "drugs", "improvements", "specialisation"}) do
    local now = policy[area] and policy[area].frac
    local target = want[area]
    -- (An area with nothing left to research stays as the game has it.)
    if now and target and now ~= target and (target < now or policy[area].current) then
      if target < now then lower[#lower + 1] = {area, target} else raise[#raise + 1] = {area, target} end
    end
  end
  if #lower + #raise == 0 then return end
  self.research_set_day = s.day
  local parts = {}
  for _, list in ipairs({lower, raise}) do
    for _, a in ipairs(list) do
      self:issue({kind = "research_frac", area = a[1], frac = a[2]})
      parts[#parts + 1] = a[1] .. " " .. a[2] .. "%"
    end
  end
  self:note(fmt("day %d: research %s", s.day, table.concat(parts, ", ")))
end

--! The size and extras for a new room of this type.
--! May the model's plan add a room of type `id` (n built, q patients
--! waiting for them)? The first one; another one within COPIES only while
--! patients wait for those there are (Jan, 2026-11-12: Bot Edna built a
--! second ward nobody waited for, because her plans kept naming one).
function M.planRoomWanted(id, n, q)
  if n == 0 then return true end
  return n < (COPIES[id] or 1) and q / n >= PLAN_COPY_QUEUE
end

-- Every room gets a radiator and a plant at least (Jan, 2026-11-29: in March
-- no bot had a plant in its rooms, and the staff rooms no radiator: the
-- experts' rooms the bots learn from have none). (Not a plant in the room of
-- a bot that researches hard: its floor is for desks.)
local COMFORT_IN_ROOMS = {"radiator", "plant"}
-- Days before an extra that did not fit into a room is tried there again
-- (the editor leaves it out, and the room is shut while it is open).
local EXTRA_RETRY_DAYS = 60

--! Add a radiator and a plant to a new room's extras if it has none.
function M.comfortExtras(id, extras)
  for _, obj in ipairs(COMFORT_IN_ROOMS) do
    if not (obj == "plant" and id == "research" and M.research_heavy) then
      extras[obj] = math.max(extras[obj] or 0, 1)
    end
  end
  return extras
end

function M.roomPlan(id)
  -- What an expert player builds (bot_learned.lua, learnt from their saved
  -- games): their size, and what they put in besides what the room needs
  -- (Argus: radiators by the room's size, no plants or bins).
  local recipe = M.learned and M.Learned and M.Learned.recipe(M.learned, id, SIZES_OF(id))
  if recipe then
    local rt = TheApp and TheApp.rooms and TheApp.rooms[id]
    local size, extras = math.max(recipe.w, recipe.d), M.Learned.extras(recipe.objects, rt and rt.objects_needed)
    -- (A bot set to research hard, Bot Clive's character: its own bigger
    -- room with four desks, not the experts' 6 x 6, where only two fitted.
    -- Jan, 2026-11-28.)
    if id == "research" and M.research_heavy then
      size = math.max(size, SIZES_OF(id))
      extras.desk = 3
    end
    if id == "staff_room" then extras.sofa = math.max(extras.sofa or 0, STAFF_ROOM_SOFAS) end
    M.comfortExtras(id, extras)
    return size, extras
  end
  local extras = EXTRAS[id] or DEFAULT_EXTRAS
  local copy = {}
  for k, v in pairs(extras) do copy[k] = v end
  -- (No plant: the floor is for desks.)
  if id == "research" and M.research_heavy then copy.desk, copy.plant = 3, nil end
  if id == "research" and M.hard and not M.research_heavy then copy.desk, copy.plant = 2, nil end
  if id == "staff_room" then copy.sofa = math.max(copy.sofa or 0, STAFF_ROOM_SOFAS) end
  M.comfortExtras(id, copy)
  return SIZES_OF(id), copy
end

--! The size a room of type `id` may be taken in to (edit:shrink): its
--! planned size while there is `land` left to buy, else one more than its
--! smallest (shrink_size); never below the size the type is planned at
--! (M.roomPlan, the experts' recipe): their things do not fit a smaller
--! room. 2026-12-10: 67 of 78 shrinks in the 3-year races failed, each
--! closing the room and stopping the bot for 3 to 44 game days (an operating
--! theatre built 6x7 by the recipe, taken in to 6x6: no place for its x-ray
--! viewer).
function M.shrinkTo(id, land)
  local base = (land and SIZES_OF or shrink_size)(id)
  local plan = M.roomPlan(id)
  if base and plan then return math.max(base, plan) end
  return base or plan
end

--! A manager for the bot `bot` (its helpers: drawRoom, hireCategory,
--! buyCorridor, buyPlot, canHire, roomPlan, roomCost, playerOfHospital,
--! say, later, gameDay) and `ctx` = {log, rand, pick, sabotage, lines, typing}.
function M.new(bot, ctx)
  local self = setmetatable({}, M)
  self.bot, self.log, self.rand, self.pick = bot, ctx.log, ctx.rand, ctx.pick
  self.sabotage, self.lines, self.typing = ctx.sabotage, ctx.lines, ctx.typing
  self.fill_in = ctx.fill
  -- bot_chat of english.lua, and game words as references (bot.lua: ref) so
  -- that each player's game writes them in its language.
  self.chat = ctx.chat or {}
  self.ref = ctx.ref or function(_, _, text) return text end
  self.names_ref = ctx.names_ref or function(names, word)
    if #names <= 1 then return names[1] or "" end
    return table.concat(names, ", ", 1, #names - 1) .. " " .. (word or "and") .. " " .. names[#names]
  end
  self.line_ref = ctx.line_ref or function(text) return text end
  self.demand = {}         -- room id -> patients who needed it lately (decaying)
  self.next_project = 0    -- game day of the next project
  self.next_daily = -1
  self.next_monthly = -1
  self.called = {}         -- machine entity id -> day a handyman was sent
  self.answered = {}       -- message number -> true
  self.referred_day = {}   -- hospital index -> game day this hospital last referred a patient there
  self.last_referral = nil -- game day of its last referral (any ally)
  self.referrals = {}      -- patient mp_id -> {to = ally index, day, patient, seen = offer seen open}
  self.refer_refused = {}  -- ally index -> true: said no to a referral (not asked again)
  self.room_used = {}      -- room id -> last game day somebody used it (a patient; staff in staff-only rooms)
  self.removed_type = {}   -- room type id -> game day a room of it was removed for being empty
  self.extra_tried = {}    -- "edit:<object>@room<id>" -> game day it was last put into the editor
  self.noticed = {}        -- saboteur entity id -> day it was noticed
  self.boost = {}          -- project key -> extra score from the model's plan
  self.wishes = {}         -- project key -> {until = last game day, had = how many then} (a team mate's wish)
  self.sent_to_lab = {}    -- staff mp_id -> game day it was sent into the research room
  self.hands_off = {}      -- project key -> last game day a team mate keeps it for themselves
  self.failed = {}         -- project key -> day it failed (try again later)
  self.bought_last = {}    -- "buy:..." project key -> {day, count}: its last purchase, how many there were
  self.history = {}        -- what it did lately (for the model's report and chat)
  self.left = {}           -- why patients left: cured, kicked, fed_up, over_priced
  self.lost = {}           -- disease id -> patients who left uncured
  self.no_space = {}       -- project key -> last game day it found no floor for it
  self.no_space_tries = {} -- project key -> times it found no floor (since the last land)
  self.tricks = {}         -- kind of dirty trick -> game day noticed (from the adviser)
  self.shared = {}         -- ally hospital index -> {item key -> game day offered}
  self.gave = {}           -- "<ally index>:<category>" -> game day a specialist was sent
  self.asked_for = {}      -- category -> game day the allies were asked for one
  self.asked_staff = {}    -- mp_id of an ally's staff member -> game day asked for (M:askStaff)
  self.lacking = {}        -- specialist category -> game day it was first missing for a room
  self.ally_lack = {}      -- "<ally index>:<category>" -> game day an ally was first missing one
  self.blocked_spec = {}   -- category -> {day, room}: a room patients need waits for this specialist
  self.spent = nil         -- its last big spending, {key, cost, day} (M:noteSpent)
  self.plot_bought = {}    -- plot -> game day it asked to buy it itself (Bot:buyPlot)
  self.plot_sent = {}      -- plot -> game day it offered it to an ally (M:plotRequest)
  self.research_need = {}  -- room id -> game day a patient needed it and it was not discovered
  self.faxed_for = {}      -- "<hospital>:<research or staff kind>" -> game day of its last fax for it
  self.player_asked = {}   -- hospital index -> game day it asked them for help (M:askForNeeds)
  self.rival_bought = {}   -- rival hospital index -> game day it bought research from them
  self.rival_staff_asked = {} -- category -> game day a rival was asked for one
  self.s = nil             -- the last assessment (M:assess), for answers between days
  M.research_heavy = bot.research_heavy or false
  -- (What it learnt from experts, bot_learned.lua, while it is a hard bot:
  -- Bot:applyLevel sets M.learned.)
  M.learned, M.Learned = bot.expert_data, ctx.learned_module
  return self
end

--! A setting of the bot's character (bot_personality.lua), or `default`.
function M:knob(name, default)
  local p = self.bot.persona
  local v = p and p[name]
  if v == nil then return default end
  return v
end

--! Game days times its character's pace, rounded up or down by chance (so
--! that 1.35 times one or two days still comes out longer on average).
function M:paced(days)
  local d = days * self:knob("pace", 1)
  local whole = math.floor(d)
  if d > whole and self.rand() < d - whole then whole = whole + 1 end
  return whole
end

function M:note(text)
  self.log(text)
  self.history[#self.history + 1] = text
  if #self.history > 12 then table.remove(self.history, 1) end
end

-- Spending worth telling an ally who asks for money where it went (Jan,
-- 2026-11-08): this much or more, within SPENT_DAYS game days.
local SPENT_NOTE, SPENT_DAYS = 2000, 90

--! Note what the bot spent money on (`key`: a project key, "loan" for a
--! repayment, "gift:<name>" for money sent to an ally, "trick"), if it was
--! big enough to be worth a word (M:spentWords).
function M:noteSpent(key, cost)
  if (cost or 0) >= SPENT_NOTE then
    self.spent = {key = key, cost = math.floor(cost), day = self.bot:gameDay()}
  end
end

--------------------------------------------------------------------------------
-- Reading the hospital
--------------------------------------------------------------------------------

local function avg(sum, n) return n > 0 and sum / n or 0 end

-- A staff room this near a research department (tiles between the doors,
-- along x and y) counts as beside it (Argus, 2026-11-22). (24, not 14:
-- Jan, 2026-11-28, his assistant built a second staff room by research
-- 17 tiles from an empty one; the rule is for walks like Mount Everest's.)
M.STAFF_NEAR_RESEARCH = 24

--! Has the hospital a research department but no staff room near it?
function M.staffFarFromResearch(world, hosp)
  -- (Nobody to rest there without a researcher at work.)
  if hosp.countStaffOfCategory and hosp:countStaffOfCategory("Researcher") == 0 then return false end
  local research, staff = {}, {}
  for _, r in pairs(world.rooms) do
    if r.hospital == hosp and r.is_active and r.door and r.door.tile_x and r.getEntranceXY and not r.crashed then
      local id = r.room_info.id
      if id == "research" or id == "staff_room" then
        local x, y = r:getEntranceXY(false)
        local list = id == "research" and research or staff
        list[#list + 1] = {x, y}
      end
    end
  end
  if #research == 0 or #staff == 0 then return false end
  for _, a in ipairs(research) do
    for _, b in ipairs(staff) do
      if math.abs(a[1] - b[1]) + math.abs(a[2] - b[2]) <= M.STAFF_NEAR_RESEARCH then return false end
    end
  end
  return true
end

--! What a player would see on the screen and in the reports, as numbers.
function M:assess()
  local bot, world = self.bot, self.bot.world
  local hosp = world.ui.hospital
  local s = {hosp = hosp, day = bot:gameDay(), month = world:date():monthOfGame()}

  -- Rooms: built per type, queues, unstaffed.
  s.rooms, s.queue, s.unstaffed, s.room_count, s.crashed, s.building = {}, {}, {}, 0, {}, {}
  s.doors = {} -- where patients wait: {key, x, y, queue, max benches}
  for _, r in pairs(world.rooms) do
    -- (A room destroyed by an exploding machine: out of use, still there.)
    if r.hospital == hosp and r.crashed then s.crashed[#s.crashed + 1] = r end
    -- (Drawn, being furnished or finished but not open yet: no second one.)
    if r.hospital == hosp and not r.crashed and not r.is_active then
      s.building[r.room_info.id] = (s.building[r.room_info.id] or 0) + 1
    end
    if r.hospital == hosp and r.is_active then
      local id = r.room_info.id
      s.rooms[id] = (s.rooms[id] or 0) + 1
      s.room_count = s.room_count + 1
      local q = r.door and r.door.queue
      s.queue[id] = (s.queue[id] or 0) + (q and q:reportedSize() or 0)
      if r.door and r.door.tile_x and not NO_WAITING[id] then
        s.doors[#s.doors + 1] = {key = "room" .. r.id, x = r.door.tile_x, y = r.door.tile_y,
            queue = q and q:reportedSize() or 0, max = BENCHES_AT_DOOR}
      end
      local crit = r.getRequiredStaffCriteria and r:getRequiredStaffCriteria()
      if crit and next(crit) and not r:testStaffCriteria(crit) then
        s.unstaffed[id] = (s.unstaffed[id] or 0) + 1
      end
    end
  end

  -- Patients: what their diseases need, comfort.
  local need = {}
  -- Diagnosed patients in the hospital now, by the treatment room they wait
  -- for and it does not have (M:projects builds it soon).
  s.waiting_for = {}
  local thirst, warm, toilet, happy, n = 0, 0, 0, 0, 0
  s.patients, s.cold, s.hot = 0, 0, 0
  -- (Where in the corridors patients are cold or hot: radiators.)
  s.chilly, s.hot_spots = {}, {}
  -- Thirsty patients (over the game's own 0.7) with no drinks machine within
  -- the 8 tiles they walk to find one (Patient: findObjectNear): where one is
  -- missing. (Jan, 2026-11-13: Agnes had 3 machines for 44 patients, none
  -- near her reception and GP, and everybody there was thirsty.)
  s.dry = {}
  for _, p in ipairs(hosp.patients or {}) do
    if p.tile_x and not p.going_home and not p.dead and p.disease then
      s.patients = s.patients + 1
      local a = p.attributes or {}
      thirst, toilet, happy = thirst + (a.thirst or 0), toilet + (a.toilet_need or 0), happy + (a.happiness or 0.5)
      if (a.thirst or 0) > 0.7 and not world:getRoom(p.tile_x, p.tile_y) and
          not world:findObjectNear(p, "drinks_machine", 8) then
        s.dry[#s.dry + 1] = {p.tile_x, p.tile_y}
      end
      local w = a.warmth or 0.3
      warm = warm + w
      local in_corridor = not world:getRoom(p.tile_x, p.tile_y)
      if w < COLD_WARMTH then
        s.cold = s.cold + 1
        if in_corridor then s.chilly[#s.chilly + 1] = {p.tile_x, p.tile_y} end
      elseif w > HOT_WARMTH then
        s.hot = s.hot + 1
        if in_corridor then s.hot_spots[#s.hot_spots + 1] = {p.tile_x, p.tile_y} end
      end
      n = n + 1
      local d = p.disease
      if p.diagnosed then
        for _, room in ipairs(d.treatment_rooms or {}) do
          if not s.rooms[room] then
            need[room] = (need[room] or 0) + 1
            s.waiting_for[room] = (s.waiting_for[room] or 0) + 1
          end
        end
      else
        for _, room in ipairs(d.diagnosis_rooms or {}) do
          if not s.rooms[room] then need[room] = (need[room] or 0) + 0.25 end
        end
        -- (Undiagnosed patients will need the treatment room too.)
        for _, room in ipairs(d.treatment_rooms or {}) do
          if not s.rooms[room] then need[room] = (need[room] or 0) + 0.4 end
        end
      end
    end
  end
  s.thirst, s.warmth, s.toilet, s.happiness = avg(thirst, n), avg(warm, n), avg(toilet, n), avg(happy, n)
  -- Demand decays, so a room asked for long ago counts less than today's.
  for room, v in pairs(self.demand) do self.demand[room] = v * 0.9 end
  for room, v in pairs(need) do self.demand[room] = (self.demand[room] or 0) + v end
  for room in pairs(s.rooms) do self.demand[room] = nil end

  -- A research department with no staff room near it (M.STAFF_NEAR_RESEARCH
  -- tiles from door to door): its researchers walk far for a rest.
  s.staff_far_from_research = M.staffFarFromResearch(world, hosp)

  -- Staff.
  s.staff, s.fatigue, s.staff_happy, s.staff_total = {}, 0, 0, 0
  local sn = 0
  for _, st in ipairs(hosp.staff) do
    if not st.fired then
      local c = st.humanoid_class
      s.staff[c] = (s.staff[c] or 0) + 1
      s.staff_total = s.staff_total + 1
      if c ~= "Receptionist" and c ~= "Handyman" then
        s.fatigue = s.fatigue + ((st.attributes and st.attributes.fatigue) or 0)
        s.staff_happy = s.staff_happy + ((st.attributes and st.attributes.happiness) or 0.5)
        sn = sn + 1
      end
    end
  end
  s.fatigue, s.staff_happy = avg(s.fatigue, sn), avg(s.staff_happy, sn)

  -- An emergency on (accepted, or one a rival sent): its disease, the rooms
  -- that cure it and the days left (Agnes, 2026-11-06, took 30 days to hire
  -- the second surgeon for her emergency: nothing told her it was missing).
  s.emergency = nil
  local em = hosp.emergency
  local em_rooms = M.emergencyRooms(world, hosp)
  if em_rooms then
    local t = hosp.mp_emergency_timer
    local days
    if t and t.tick_rate and Date and Date.hoursPerDay then
      days = math.max(0, math.floor((t.open_timer + 1) * t.tick_rate / Date.hoursPerDay()))
    end
    s.emergency = {disease = em.disease.id, name = em.disease.name, victims = em.victims or 0,
        cured = em.cured_emergency_patients or 0, killed = em.killed_emergency_patients or 0,
        rooms = em_rooms, days = days}
    if self.noted_emergency ~= em then
      self.noted_emergency = em
      self:note(fmt("day %d: emergency on: %d %s, cured in %s", s.day, s.emergency.victims,
          s.emergency.disease, table.concat(em.disease.treatment_rooms or {}, ", ")))
    end
  end

  -- Rooms that cannot work at all for want of staff (M.shortStaff).
  s.short = M.shortStaff(world, hosp, em_rooms)

  -- Desks, corridor objects, litter, machines, rats and saboteurs.
  s.desks = #hosp:getReceptionDesks()
  s.staffed_desks = #hosp:getReceptionDesks(true)
  s.reception_queue = 0
  for _, desk in ipairs(hosp:getReceptionDesks()) do
    local q = desk.queue and desk.queue:reportedSize() or 0
    s.reception_queue = s.reception_queue + q
    if desk.tile_x then
      s.doors[#s.doors + 1] = {key = "desk" .. desk.tile_x .. "," .. desk.tile_y, x = desk.tile_x, y = desk.tile_y,
          queue = q, max = BENCHES_AT_DESK}
    end
  end
  local comfort = {} -- corridor benches, plants, radiators, drinks machines

  s.objects, s.litter, s.worn, s.rats, s.saboteurs, s.machines = {}, 0, {}, {}, {}, {}
  s.radiators = {} -- corridor radiators: {e, x, y}
  local me = world:getHospitalIndex(hosp)
  for _, e in ipairs(world.entities) do
    if e.tile_x and hosp:isInHospital(e.tile_x, e.tile_y) then
      local t = e.object_type and e.object_type.id
      if t == "litter" then
        s.litter = s.litter + 1
      elseif t and not world:getRoom(e.tile_x, e.tile_y) then
        s.objects[t] = (s.objects[t] or 0) + 1
        if WAITING[t] then comfort[#comfort + 1] = {t, e.tile_x, e.tile_y} end
        if t == "radiator" and e.mp_id then s.radiators[#s.radiators + 1] = {e = e, x = e.tile_x, y = e.tile_y} end
      end
      -- (A machine's second part, like the operating table's, has no strength.)
      if class.is(e, Machine) and e.hospital == hosp and e.strength and e.getRemainingUses then
        local left = e:getRemainingUses()
        if left <= 3 then s.worn[#s.worn + 1] = e end
        local rm = world:getRoom(e.tile_x, e.tile_y)
        local progress = hosp.research.research_progress[e.object_type]
        if rm and rm.is_active and progress then
          s.machines[#s.machines + 1] = {e = e, room = rm.room_info.id, left = left, strength = e.strength,
              new = progress.start_strength or e.strength, cost = progress.cost or 0}
        end
      end
      if class.is(e, Rat) and e.mp_attack_rat and not e.shot then s.rats[#s.rats + 1] = e end
    end
    if e.mp_saboteur and e.mp_saboteur.target == me and not e.mp_in_transit then
      s.saboteurs[#s.saboteurs + 1] = e
    end
  end

  -- What already stands by each waiting place.
  s.comfort = comfort
  for _, d in ipairs(s.doors) do
    d.near = {bench = 0, plant = 0, radiator = 0, drinks_machine = 0}
    for _, c in ipairs(comfort) do
      if math.abs(c[2] - d.x) <= WAITING_R and math.abs(c[3] - d.y) <= WAITING_R then
        d.near[c[1]] = d.near[c[1]] + 1
      end
    end
  end

  -- Money and goals.
  s.balance, s.loan, s.reputation = hosp.balance, hosp.loan or 0, hosp.reputation or 0
  s.max_loan = math.floor((hosp.value or 0) * 0.33 / 5000) * 5000 + 10000
  s.goals = {}
  local ec = world.endconditions
  -- (The first group of goals: the levels here have one.)
  local group = ec and ec.win_goals and (ec.win_goals[1] or select(2, next(ec.win_goals)))
  for name, g in pairs(group or {}) do
    if g.win_value then
      local ok, now = pcall(ec.goalAttribute or ec.getAttribute, ec, hosp, name)
      s.goals[name] = {now = goal_now(ok, now), want = g.win_value}
    end
  end
  -- How far each goal is (1 = met; a death rate is met below its value).
  s.goal_progress, s.goals_left = {}, 0
  for name, g in pairs(s.goals) do
    local p
    if name == "percentage_killed" then
      p = g.now <= g.want and 1 or g.want / math.max(g.now, 1)
    else
      p = g.want > 0 and math.min(1, g.now / g.want) or 1
    end
    s.goal_progress[name] = p
    if p < 1 then s.goals_left = s.goals_left + 1 end
  end
  s.heat = hosp.heating and math.floor((hosp.heating.radiator_heat or 0.5) * 10 + 0.5) or 5
  self.state = s
  return s
end

--------------------------------------------------------------------------------
-- Projects: what to build, hire or buy next
--------------------------------------------------------------------------------

local function room_types()
  local types = {}
  for _, rt in ipairs(TheApp.rooms) do types[rt.id] = rt end
  return types
end

--! The rooms that cure the emergency `hosp` has on (room id -> true), or
--! nil. (In multiplayer the emergency is set while its fax waits for an
--! answer too; it is on once accepted, when its countdown runs.)
function M.emergencyRooms(world, hosp)
  local em = hosp.emergency
  if not (em and em.disease and (hosp.mp_emergency_timer or not world.mp_coop)) then return nil end
  local rooms = {}
  for _, id in ipairs(em.disease.treatment_rooms or {}) do rooms[id] = true end
  return rooms
end

--! Rooms of `hosp` (built, being built, or wanted by its emergency) that
--! cannot work at all: one needs more staff of a kind than the whole
--! hospital has, like an operating theatre with one surgeon. (Any doctor or
--! nurse is called over from another room; a missing surgeon is missing.)
--! Staff walking over from another hospital count as there.
--!param emergency_rooms (table or nil) M.emergencyRooms
--!return {{room, cat, need, have, built, building, emergency}, ...}, the
--! emergency's first
function M.shortStaff(world, hosp, emergency_rooms)
  local types = room_types()
  local built, building = {}, {}
  for _, r in pairs(world.rooms) do
    if r.hospital == hosp and not r.crashed then
      local id = r.room_info.id
      if r.is_active then built[id] = true else building[id] = true end
    end
  end
  local index = world:getHospitalIndex(hosp)
  local function coming(cat)
    local n = 0
    for _, st in ipairs(world.mp_transfers or {}) do
      local t = st.mp_in_transit
      if t and t.to == index and st.fulfillsCriterion and st.humanoid_class ~= "Patient" and
          st:fulfillsCriterion(cat) then
        n = n + 1
      end
    end
    return n
  end
  local out, checked = {}, {}
  local function check(id)
    if checked[id] or not types[id] then return end
    checked[id] = true
    for cat, k in pairs(types[id].required_staff or {}) do
      local have = hosp:countStaffOfCategory(cat, k)
      if have < k then have = have + coming(cat) end
      if have < k then
        out[#out + 1] = {room = id, cat = cat, need = k, have = have, built = built[id] or false,
            building = building[id] or false, emergency = emergency_rooms and emergency_rooms[id] or false}
      end
    end
  end
  for id in pairs(emergency_rooms or {}) do check(id) end
  for id in pairs(built) do check(id) end
  for id in pairs(building) do check(id) end
  table.sort(out, function(a, b)
    if a.emergency ~= b.emergency then return a.emergency end
    return a.room .. a.cat < b.room .. b.cat
  end)
  return out
end

--! How many specialists of kind `cat` `hosp` can spare: those beyond what
--! its rooms need (every room, built, being built or destroyed, and the
--! rooms its emergency wants).
function M.spareStaff(world, hosp, cat, emergency_rooms)
  local types = room_types()
  local need, counted = 0, {}
  for _, r in pairs(world.rooms) do
    if r.hospital == hosp then
      local rt = types[r.room_info.id]
      need = need + (rt and rt.required_staff and rt.required_staff[cat] or 0)
      -- (The midwives of a Nursery are no nurses to spare.)
      if cat == "Nurse" then need = need + (rt and rt.required_staff and rt.required_staff.Midwife or 0) end
      counted[r.room_info.id] = true
    end
  end
  if cat == "Surgeon" and counted.nursery then need = math.max(need, 1) end
  for id in pairs(emergency_rooms or {}) do
    local rt = types[id]
    if not counted[id] and rt and rt.required_staff then need = need + (rt.required_staff[cat] or 0) end
  end
  return math.max(0, hosp:countStaffOfCategory(cat) - need)
end

function M:available(room_id)
  local hosp = self.bot.world.ui.hospital
  local d = hosp.room_discoveries[room_id]
  return d and d.is_discovered and not SKIP_ROOMS[room_id]
end

--! What a first staff room and first toilets are worth to the hospital of
--! state `s` (M:projects), nil while it needs none yet (fewer than three
--! rooms; fewer than six patients). `opening`: the GP's office, pharmacy
--! and general diagnosis do not all stand yet; these come first (Jan,
--! 2026-11-12). After them both come soon, and the longer the hospital goes
--! without them, the more they are worth: the model's plans always had them
--! early (days 26 to 84 in eight two-year races, 2026-11-29), but without
--! the model they scored below every ward and extra GP's office, and two
--! bots filled their floor without a staff room: their staff stayed tired
--! and unhappy, and the hospitals collapsed (reputation 0 by year two).
function M.comfortRooms(s, opening)
  local staff_room, toilets
  if not s.rooms.staff_room and s.room_count >= 3 then
    staff_room = opening and 5 + s.fatigue * 12 or
        math.min(75, 30 + s.fatigue * 20 + 5 * math.max(0, s.room_count - 4))
  end
  if not s.rooms.toilets and s.patients >= 6 then
    toilets = opening and 2 + s.toilet * 8 or
        math.min(60, 18 + s.toilet * 15 + math.min(s.patients, 40) * 0.4 + 3 * math.max(0, s.room_count - 5))
  end
  return staff_room, toilets
end

--! Do patients wait for a room of type `id` (one diagnosed for it in the
--! hospital now, or about two asking for it lately)?
function M.patientsWaitFor(s, demand, id)
  return (s.waiting_for and s.waiting_for[id] or 0) >= 1 or (demand[id] or 0) >= 2
end

--! The level's SPECIALISTS rules (mp_specialists), or nil (outside the game,
--! as in the tests).
local function specialistsRules()
  local cth = rawget(_G, "corsixth")
  return cth and cth.require("mp_specialists") or nil
end

--! Is it a game of SPECIALISTS, with a role for `hosp`?
function M.hasRole(world, hosp)
  local sp = specialistsRules()
  return sp ~= nil and sp.role(world, hosp) ~= nil
end

--! TRIAGE (mp_triage): a room `hosp` may not build (false outside TRIAGE,
--! as in the tests).
function M.triageForbidden(hosp, room_id)
  local cth = rawget(_G, "corsixth")
  return cth ~= nil and cth.require("mp_triage").forbiddenRoom(hosp, room_id)
end

--! TRIAGE: the rooms a back hospital cures in (its side's, room id list,
--! sorted), or nil (the front hospital, or no TRIAGE game).
function M.triageRooms(world, hosp)
  local cth = rawget(_G, "corsixth")
  local triage = cth and cth.require("mp_triage")
  local plan = triage and triage.settings(world)
  if not plan then return nil end
  local side = triage.sideOf(hosp.player_index or world:getHospitalIndex(hosp))
  if not side then return nil end
  local ids = {}
  for id, owner in pairs(plan.owners) do
    if owner == side or owner == "both" then ids[#ids + 1] = id end
  end
  table.sort(ids)
  return #ids > 0 and ids or nil
end

--! SPECIALISTS: may `hosp` hire doctors of `cat`? nil outside SPECIALISTS.
function M.specialistsMayHire(world, hosp, cat)
  local sp = specialistsRules()
  return sp and sp.mayHire(world, hosp, cat)
end

--! SPECIALISTS: the index of the team mate whose role hires `cat`, or nil.
function M.specialistsHirer(world, hosp, cat)
  local sp = specialistsRules()
  return sp and sp.hirerOf(world, hosp, cat) or nil
end

--! Another staff room for the staff there are (STAFF_PER_STAFF_ROOM each,
--! at most COPIES.staff_room): its score, or nil. Bot:drawRoom puts it
--! beside the rooms farthest on foot from the staff rooms there are.
function M.moreStaffRooms(s)
  local have = s.rooms.staff_room or 0
  if have == 0 then return nil end
  local wanted = math.min(COPIES.staff_room, math.ceil((s.staff_total or 0) / STAFF_PER_STAFF_ROOM))
  if have >= wanted then return nil end
  return 6 + 4 * (wanted - have) + (s.fatigue or 0) * 10
end

--! May it take on the project `key` (M:projects), as its people let it
--! (Bot:mayDo)? builds: it may build rooms (not left to the person by the
--! game option or the switch); corridors: it may furnish the corridors too.
--! What a team mate asked for (self.wishes) is done all the same.
function M:mayTake(key, builds, corridors)
  local bot = self.bot
  -- (Land: as its people let it, building or not. Jan, 2026-11-21.)
  if key == "buy:land" then return bot:mayDo("plots") end
  if self.wishes[key] then return true end
  -- (A radiator in the corridors is heating and a corridor thing: only when
  -- its people let it do both. Argus, 2026-11-28, heating; 2026-12-16: "The
  -- assistant still buys heaters, even when the purchase of hallway items
  -- is disabled.")
  if key:find("^buy:radiator") and not bot:mayDo("heating") then return false end
  if not builds and (key:find("^room:") or key:find("^buy:") or key:find("^edit:")) then return false end
  if not corridors and key:find("^buy:") then return false end
  return true
end

--! Every project worth doing now with its score (higher is more urgent).
function M:projects(s)
  local bot, hosp = self.bot, s.hosp
  local world = bot.world
  local list = {}
  local listed = {}
  -- (The room's owner chose that bots sharing a person's hospital leave the
  -- rooms and the corridors to the person: no rooms, nothing bought for
  -- the corridors or rooms, no room taken in; land, staff and the rest
  -- still. What the person asks for is still done.)
  local builds = not bot:leavesBuilding()
  if not builds and not self.said_hands_off then
    self.said_hands_off = true
    self:note(fmt("day %d: leaves the rooms and corridors to the person (game option)", s.day))
  end
  -- (The corridors' things have their own switch: Argus let his bot build
  -- rooms and put the benches and plants down himself, 2026-12-13.)
  local corridors = builds and bot:mayDo("corridor")
  if builds and not corridors and not self.said_corridors_off then
    self.said_corridors_off = true
    self:note(fmt("day %d: leaves the corridors to the person (assistant switch)", s.day))
  end
  local function add(key, score, run, cost)
    if not self:mayTake(key, builds, corridors) then return end
    -- (Not what a team mate said they would do themselves.)
    if self.hands_off[key] and s.day <= self.hands_off[key] then return end
    -- (Not a room just taken down for standing empty, unless patients ask
    -- for it now or a team mate wants it.)
    local room_kind = key:match("^room:(.+)$")
    if room_kind and self.removed_type[room_kind] and s.day - self.removed_type[room_kind] < REMOVED_REBUILD_DAYS and
        (self.demand[room_kind] or 0) < 3 and not self.wishes[key] then
      return
    end
    -- (Only the basics of an opening hospital are done without the money
    -- for them; not what a plan or a wish lifted that high.)
    local basic = score >= 90
    score = score + (self.boost[key] or 0) + (self.wishes[key] and WISH or 0) + self:goalBonus(key, s)
    -- (Asked for by a person: comes first, also before hiring for an
    -- opening hospital. Jan, eu2 2026-12-13: a ward he asked Agnes for on
    -- day 8 waited behind a doctor's hire until day 12.)
    if self.wishes[key] then score = math.max(score, WISH_FIRST) end
    -- (What its character likes more or less: bot_personality.lua.)
    score = score + (self:knob("scores", {})[key:match("^[^@]+")] or 0)
    listed[key] = true
    if self.failed[key] and s.day < self.failed[key] then return end
    -- (A purchase the game refused never shows up: Bot Dora "bought" a
    -- bench at 40,31 eleven times in three weeks, each refused, and the
    -- bench outscored hiring a researcher; Jan, 2026-11-29.)
    local last = self.bought_last[key]
    if last and s.day > last.day and s.day - last.day <= REFUSED_BUY_WEEK and
        self:objectCount(key) <= last.count then
      self.bought_last[key] = nil
      self.failed[key] = s.day + REFUSED_BUY_DAYS
      self:note(fmt("day %d: %s never showed up after the last purchase: not again before day %d", s.day, key,
          self.failed[key]))
      return
    end
    if score > 0.5 then list[#list + 1] = {key = key, score = score, run = run, cost = cost or 0, basic = basic} end
  end
  local rooms_by_id = {}
  for _, rt in ipairs(TheApp.rooms) do rooms_by_id[rt.id] = rt end
  local function room(id, score, size)
    local rt = rooms_by_id[id]
    if not rt or not self:available(id) or s.building[id] then return end
    -- (No research room with nothing left to research; nor a kind of room a
    -- person sharing the hospital took away, unless they ask for it.)
    if id == "research" and not M.researchLeft(hosp) then return end
    if self:mateRemoved(id, s.day) and not self.wishes["room:" .. id] then return end
    -- A room for a specialist (a psychiatrist, surgeons, a researcher) with
    -- none on the staff or the hiring list: built when patients wait for it
    -- or a team mate asked for it, the specialist hired once there is one
    -- and the allies asked meanwhile (M:askAllies); else it waits (an empty
    -- room nobody needs helps nobody). (Jan, 2026-11-28: he asked his
    -- assistant for a research room three times; it said yes and built
    -- nothing, as no researcher was for hire. Jan, 2026-11-29: a patient
    -- with unexpected swelling waited for an operating theatre that was
    -- only built in March, when a surgeon came on the list.)
    local wanted_now = self.wishes["room:" .. id] or M.patientsWaitFor(s, self.demand, id)
    -- (SPECIALISTS: a Mind or Body hospital never has a researcher on its
    -- hiring list, and no patient waits for a research room: with research
    -- of its own left it is wanted now, built, and a researcher asked of
    -- the Lab, M:askAllies. Jan, 2026-12-12: his assistant never built one.)
    if id == "research" and M.specialistsMayHire(world, hosp, "Researcher") == false then wanted_now = true end
    for cat, k in pairs(rt.required_staff or {}) do
      -- (A Nursery needs both its midwives: no room for one of them.)
      local least = cat == "Midwife" and k or 1
      if BASE_CLASS[cat] and hosp:countStaffOfCategory(cat, least) < least and not bot:canHire(cat) then
        if wanted_now then self.blocked_spec[cat] = {day = s.day, room = id} end
        if not wanted_now then return end
      end
    end
    local want, extras = M.roomPlan(id)
    if id == "training" then
      want, extras.lecture_chair = self:trainingPlan()
    end
    -- (Another big room on scarce floor: M:bigCopyBlocked. Not what a team
    -- mate asked for.)
    if not self.wishes["room:" .. id] then
      local why = self:bigCopyBlocked(s, id, size or want)
      if why then
        local said = self.big_copy_said or {}
        self.big_copy_said = said
        if not said[id] or s.day - said[id] >= 30 then
          said[id] = s.day
          self:note(fmt("day %d: no other %s for now: %s", s.day, id, why))
        end
        return
      end
    end
    add("room:" .. id, score, function()
      -- (A team mate may have asked for it beside something: "a toilet next
      -- to the GP's office".)
      local wish = self.wishes["room:" .. id]
      local near = wish and wish.near
      local ok, why = bot:drawRoom(rt, size or want, extras, near)
      if ok and near and bot.near_missed then wish.near_missed = near end
      return ok, why
    end, bot:roomCost(rt))
  end
  -- (From the 3rd year a doctor hired for a need is a junior hired into a
  -- free chair of the training room, trained before he works: M:training.)
  -- (An assistant hires only when its people let it, and only staff above
  -- its floor: Bot:mayDo, Bot:hireFloor. No juniors to train for it.)
  -- (`stands`: a room cannot work for want of this kind; then an assistant
  -- hires the best on the list, above its floor or not. Jan, 2026-12-12:
  -- on EVEREST SPECIALISTS no doctor above the floor came for weeks, and
  -- his assistant hired none, the GP's office and the diagnosis room idle.)
  local may_hire = bot:mayDo("hire")
  local trainee_chair = not bot:hireFloor("Doctor") and self:traineeChair(s)
  local function hire(cat, score, stands)
    if not may_hire or not bot:canHire(cat, nil, not stands and bot:hireFloor(cat) or nil) then return end
    add("hire:" .. cat, score, function()
      if cat == "Doctor" and trainee_chair and bot:hireStudent(true) then
        self:note(fmt("day %d: a junior for a need, trained first", s.day))
        return true
      end
      return bot:hireCategory(cat, stands)
    end, 0)
  end
  -- (Students in the training room are not at work: the hiring rules do not
  -- count them, but for the juniors hired for a need from the 3rd year.)
  local away = self:studentsAway(s.day)
  local function staff(cat)
    return hosp:countStaffOfCategory(cat) - (cat == "Doctor" and away or 0)
  end
  local function buy(id, score)
    local ok, cost = pcall(hosp.getObjectBuildCost, hosp, id)
    if ok then add("buy:" .. id, score, function() return bot:buyCorridor(id) end, cost or 0) end
  end

  -- The basics of an opening hospital.
  -- (A receptionist for a desk there is, not before: staff only for a need.)
  if s.desks > 0 and s.staffed_desks == 0 and (s.staff.Receptionist or 0) == 0 then hire("Receptionist", 100) end
  -- (TRIAGE: not in a back hospital, whose patients come diagnosed; Jan,
  -- eu2 2026-12-19.)
  local triage_back = M.triageRooms(world, hosp) ~= nil
  if not s.rooms.gp and not triage_back then room("gp", 90) end
  if s.rooms.gp and (s.staff.Doctor or 0) == 0 then hire("Doctor", 95, true) end
  -- Then as a person opens a hospital: a pharmacy and a general diagnosis
  -- next, before toilets and a staff room (they come once patients and staff
  -- need them). Jan, 2026-11-12: the bots built a GP's office, then toilets
  -- and a staff room (the model's plan named those first).
  local opening = not (s.rooms.gp and (s.rooms.pharmacy or not self:available("pharmacy")) and
      (s.rooms.general_diag or not self:available("general_diag")))
  if s.rooms.gp and not s.rooms.pharmacy then room("pharmacy", 85) end
  if s.rooms.gp and not s.rooms.general_diag then room("general_diag", 80) end
  -- (TRIAGE: a back hospital's patients come diagnosed from the front
  -- hospital, for its own treatment rooms: those early, as if patients
  -- waited for them; mp_triage.)
  for _, id in ipairs(M.triageRooms(world, hosp) or {}) do
    if not s.rooms[id] then
      self.demand[id] = math.max(self.demand[id] or 0, 2)
      room(id, 45)
    end
  end

  -- Rooms the patients need (treatment first), by the decaying demand; a
  -- pharmacy and a general diagnosis are always worth it.
  -- (Not one more of a type that stands destroyed: that one is repaired.)
  local destroyed = {}
  for _, r in ipairs(s.crashed) do destroyed[r.room_info.id] = true end
  for id, v in pairs(self.demand) do
    if not s.rooms[id] and not destroyed[id] and not s.waiting_for[id] then room(id, 1 + v * 1.5) end
  end
  -- A treatment room diagnosed patients in the hospital wait for now: soon,
  -- before comfort, with a loan if need be (its fees go otherwise). Jan,
  -- 2026-11-12: a patient waited for an operating theatre while the bot
  -- bought radiators; it came only when the model's plan named it.
  for id, n in pairs(s.waiting_for) do
    if not destroyed[id] then room(id, 55 + 5 * math.min(n, 5) + (self.demand[id] or 0) * 0.5) end
  end
  if not s.rooms.pharmacy then room("pharmacy", 6) end
  if not s.rooms.general_diag then room("general_diag", 5) end
  -- Tired staff need a staff room; patients need toilets (M.comfortRooms).
  local staff_room_score, toilets_score = M.comfortRooms(s, opening)
  if staff_room_score then room("staff_room", staff_room_score) end
  if toilets_score then room("toilets", toilets_score) end
  local more_staff_rooms = M.moreStaffRooms(s)
  if more_staff_rooms then
    room("staff_room", more_staff_rooms)
  elseif s.rooms.staff_room and s.fatigue > 0.6 and (s.rooms.staff_room or 0) < COPIES.staff_room then
    room("staff_room", (s.fatigue - 0.5) * 12)
  end
  -- A small second staff room beside the research department when the first
  -- is far from it (Argus, 2026-11-22; Bot:drawRoom puts a staff room beside
  -- research when it can). Only a second: one that found no place there
  -- stood elsewhere, the research stayed far, and another came, three for
  -- five people in Jan's hospital (eu2 2026-12-19).
  if s.staff_far_from_research and (s.rooms.staff_room or 0) < 2
      and not (s.building and s.building.staff_room) then
    room("staff_room", 4 + s.fatigue * 6)
  end
  -- A research room once the basics stand, if diseases wait for rooms it
  -- has not discovered.
  local undiscovered = 0
  for id, v in pairs(self.demand) do
    if not self:available(id) then undiscovered = undiscovered + v end
  end
  -- (A normal or hard bot: right after the first three rooms, as experts do,
  -- to catch up on what the level has not discovered. Jan, 2026-11-28: his
  -- assistant had none by April; it scored 6, below every ward and toilet.)
  if not s.rooms.research and s.room_count >= 4 then room("research", 6 + undiscovered * 0.4) end
  if bot.skill ~= "easy" and not s.rooms.research and s.room_count >= 3 then
    room("research", 40 + undiscovered * 0.4)
  end
  if M.research_heavy and not s.rooms.research and s.room_count >= 3 then room("research", 55 + undiscovered * 0.4) end
  -- Training: a lecture room once doctors want teaching (juniors, or doctors
  -- not yet consultants) and a consultant can teach them (on the staff or
  -- the hiring list), when money allows.
  local learners = self:doctorsWhere(function(p) return not bot.flag(p, "is_consultant") end)
  local consultants = self:doctorsWhere(function(p) return bot.flag(p, "is_consultant") end)
  if not s.rooms.training and #learners >= 2 and (#consultants > 0 or bot:canHire("Consultant")) and
      (s.staff.Doctor or 0) >= 5 and s.balance > 20000 then
    room("training", 4 + #learners)
  end
  -- A researcher for each desk in it (two at most).
  local lab = s.rooms.research and self:roomOf("research")
  if lab then
    local desks = 0
    for o in pairs(lab.objects or {}) do
      if o.object_type and o.object_type.id == "desk" then desks = desks + 1 end
    end
    -- (Researchers elsewhere in the hospital do not count: the game never
    -- calls staff into a research room, nobody queues at its door. One on
    -- the staff goes over; else one more is hired straight into it.)
    local working, spare, spare_rank = 0, nil, 9
    for _, st in ipairs(hosp.staff) do
      if not st.fired and st.tile_x and st:fulfillsCriterion("Researcher") then
        local where = world:getRoom(st.tile_x, st.tile_y)
        if where == lab then
          working = working + 1
        elseif not st.pickup and st.mp_id and s.day - (self.sent_to_lab[st.mp_id] or -99) > 10 then
          -- (From the corridor first, then a staff room; never one at work
          -- in another room, nor the training room's teacher or students.
          -- Jan, 2026-11-29: his assistant hired one researcher for two
          -- desks, while five researchers were for hire: the doctors with
          -- the research skill in his GP's office, psychiatry and diagnosis
          -- rooms counted as spare, and taking one would have emptied that
          -- room, so nobody was hired and nobody moved.)
          -- (Nor one on the way back to his room: from a break, or sent out
          -- while it was edited. Jan, eu2 2026-12-19: the bot in his
          -- hospital took the consultant he had put into the training room
          -- for the lab, twice.)
          local back_to = st.last_room
          local returning = back_to and back_to ~= lab and back_to.is_active and
              back_to.room_info.id ~= "staff_room"
          local rank = not where and 1 or where.room_info.id == "staff_room" and 2 or nil
          if rank and not returning and rank < spare_rank then spare, spare_rank = st, rank end
        end
      end
    end
    -- (At least two researchers, a hard bot three: Jan, 2026-11-12.)
    local wanted = math.min(M.research_heavy and 4 or M.hard and 3 or 2, math.max(1, desks))
    if working < wanted then
      -- (An empty lab first, above benches and radiators: Jan, 2026-11-29,
      -- his assistant's lab stood empty while it bought corridor things.)
      if spare then
        add("staff:research", working == 0 and 30 or 10, function()
          self.sent_to_lab[spare.mp_id] = s.day
          return bot:moveStaffInto(spare, lab)
        end, 0)
      else
        -- (The second and third soon too: Jan, 2026-11-12, a lab with fewer
        -- researchers than desks.)
        hire("Researcher", working == 0 and 30 or 14)
      end
    end
  end
  -- Full GP's offices send patients on to diagnosis rooms: more of those.
  local busy_q, more = BUSY_QUEUE, 0
  if s.balance > RICH then busy_q, more = BUSY_QUEUE - 2, 1 end
  local gp_per = s.rooms.gp and s.queue.gp / s.rooms.gp or 0
  if gp_per > busy_q and s.rooms.general_diag and s.rooms.general_diag < COPIES.general_diag + more then
    room("general_diag", gp_per - busy_q + 1)
  end
  -- Busy rooms: another one of the type. (A room without its doctor at
  -- this moment is no reason not to: the doctor may be on a break.)
  -- (Worth BUSY_ROOM_SCORE a waiting patient above the line: Jan,
  -- 2026-11-21, his assistant bought benches (score 15-16) for weeks while
  -- a dozen waited for its one cardiogram, which scored 7 at 1.2 a patient.)
  for id, n in pairs(s.rooms) do
    local per = s.queue[id] / n
    -- (GP's offices: at most COPIES.gp, rich or not, and only for a queue,
    -- above GP_BUSY_QUEUE.)
    local line = id == "gp" and GP_BUSY_QUEUE or busy_q
    if per > line and n < (COPIES[id] or 1) + (COPIES[id] and id ~= "gp" and more or 0) then
      room(id, (per - line + 1) * BUSY_ROOM_SCORE)
    end
  end
  -- A second operating theatre once the first works and somebody waits for
  -- it, or the bank is full: surgery earns the most (Jan, 2026-11-11: the
  -- people in a game built two each, the bots one, its queue never long).
  local surgery_q = s.queue.operating_theatre or 0
  if s.rooms.operating_theatre == 1 and (surgery_q >= 1 or s.balance > RICH) then
    room("operating_theatre", 6 + surgery_q * 2)
  end
  -- A Nursery before anybody asks for one, once the basics stand and it can
  -- pay for it (pregnancy is a game option): without one a mother is as rare
  -- as any of some thirty diseases; with one, one patient in five or so is a
  -- mother (Maternity.motherComesNext).
  if not s.rooms.nursery and not opening and not destroyed.nursery and s.rooms.staff_room and
      s.day >= 60 and (hosp.loan or 0) == 0 and s.balance > M.NURSERY_FROM then
    room("nursery", 12)
  end

  -- Staff: rooms that nobody works in, then busy ones.
  local want = {Doctor = 0, Nurse = 0}
  for id, n in pairs(s.rooms) do
    for cat, k in pairs(rooms_by_id[id] and rooms_by_id[id].required_staff or {}) do
      want[cat] = (want[cat] or 0) + k * n
      if BASE_CLASS[cat] then want[BASE_CLASS[cat]] = want[BASE_CLASS[cat]] + k * n end
    end
  end
  -- (A room without its doctor for a moment is not short of staff: the
  -- doctor is in another room. Only fewer people than rooms, or long
  -- queues, call for more; and never more than the patients need.)
  -- (Doctors: as many spare as M:surplusDoctors keeps, or it would let go
  -- the ones hired here. Jan, 2026-11-14: was 1 more for every 12 patients;
  -- Bertie's corridors were full of idle doctors.)
  local cap = {Doctor = want.Doctor + M.doctorSlack(want.Doctor),
      Nurse = want.Nurse + math.max(M.nurseSlack(want.Nurse), 1 + math.floor(s.patients / 20))}
  -- (A plain doctor only for the places a plain doctor can work in: a room
  -- that needs a specialist gets one (that kind's line here, s.short), not a
  -- doctor who cannot work there. The specialists at work in their rooms
  -- are not free for the others. Jan, 2026-11-28: his assistant hired four
  -- consultants in a month for a theatre, a psychiatry and a research room
  -- while no specialist was for hire, then the specialists too.)
  -- (And so the nurses: the midwives are in the Nursery.)
  local plain, busy_specialists = {Doctor = 0, Nurse = 0}, {Doctor = 0, Nurse = 0}
  for id, n in pairs(s.rooms) do
    local required = rooms_by_id[id] and rooms_by_id[id].required_staff or {}
    for class in pairs(plain) do plain[class] = plain[class] + (required[class] or 0) * n end
  end
  for cat, k in pairs(want) do
    local class = BASE_CLASS[cat]
    if class then busy_specialists[class] = busy_specialists[class] + math.min(staff(cat), k) end
  end
  -- (Patients waiting at the rooms each kind works in: M.shortStaffScore.)
  local queued_for = {}
  for id in pairs(s.rooms) do
    for cat in pairs(rooms_by_id[id] and rooms_by_id[id].required_staff or {}) do
      queued_for[cat] = (queued_for[cat] or 0) + (s.queue[id] or 0)
    end
  end
  for cat, k in pairs(want) do
    local have = staff(cat)
    if plain[cat] then k, have = plain[cat], have - busy_specialists[cat] end
    if have < k then hire(cat, M.shortStaffScore(k - have, queued_for[cat])) end
  end
  -- A spare nurse once two rooms need one (M.nurseSlack): a ward whose only
  -- nurse is on a break stands still.
  local nurses = staff("Nurse")
  if nurses >= want.Nurse and nurses < want.Nurse + M.nurseSlack(want.Nurse) then hire("Nurse", 9) end
  -- M.SURGEONS_PER_THEATRE surgeons for each operating theatre, once the
  -- theatres have the two they need.
  local theatres = s.rooms.operating_theatre or 0
  local surgeons = staff("Surgeon")
  if theatres > 0 and surgeons >= (want.Surgeon or 0) and surgeons < theatres * M.SURGEONS_PER_THEATRE then
    hire("Surgeon", 9)
  end
  -- A Nursery: a third midwife for the breaks (M.MIDWIVES_PER_NURSERY), once
  -- it has its two, and a surgeon for the births with complications, if no
  -- theatre has any (it works as a doctor between them).
  local nurseries = s.rooms.nursery or 0
  if nurseries > 0 then
    local midwives = staff("Midwife")
    if midwives >= (want.Midwife or 0) and midwives < nurseries * M.MIDWIVES_PER_NURSERY then hire("Midwife", 9) end
    if theatres == 0 and surgeons == 0 then hire("Surgeon", 20) end
  end
  -- A room that cannot work for want of a specialist (or of anybody of a
  -- kind) comes before new rooms, and an emergency's rooms before all but
  -- the basics: its patients die while the room waits. (A research room
  -- treats nobody: less urgent. A room the emergency wants that it cannot
  -- build gets nobody.)
  for _, sh in ipairs(s.short) do
    if sh.built or s.building[sh.room] or self:available(sh.room) then
      local score = (sh.room == "research" and 15 or 45) + math.min(20, (s.queue[sh.room] or 0) * 2)
      if sh.emergency then score = score + 35 end
      hire(sh.cat, score, sh.built or sh.emergency)
    end
  end
  -- SPECIALISTS: a team mate's room lacks a specialist only this hospital's
  -- role hires, and it has none to spare: one hired for them (offered by
  -- M:helpAllies, or sent when they ask, M:staffAskAnswer). Not by a bot
  -- sharing a person's hospital: its staff are the person's to give. (Jan,
  -- 2026-12-12: nobody hired the specialist the team lacked.)
  if not bot:sharesWithPerson() then
    for _, cat in ipairs(self:hireForAllies(s)) do hire(cat, 20) end
  end
  -- The emergency's rooms it lacks, built at once (room() waits for a
  -- specialist on the staff or the hiring list).
  if s.emergency then
    for id in pairs(s.emergency.rooms) do
      if not s.rooms[id] and not destroyed[id] then room(id, 70) end
    end
  end
  for id, n in pairs(s.rooms) do
    local per = s.queue[id] / n
    if per > BUSY_QUEUE then
      for cat in pairs(rooms_by_id[id] and rooms_by_id[id].required_staff or {}) do
        local have = staff(cat)
        local base = BASE_CLASS[cat] or cat
        if have < (want[cat] or 0) + 2 and staff(base) < (cap[base] or 99) then
          hire(cat, per - BUSY_QUEUE)
        end
      end
    end
  end
  -- A room destroyed by an exploding machine: built again where it stands
  -- (it still takes up the floor), or cleared away if it cannot be.
  local builder = corsixth.require("mp_room_builder")
  for _, r in ipairs(s.crashed) do
    local id = r.room_info.id
    local repair = builder.repairCommand(bot.world, r) ~= nil
    local cost = repair and builder.repairPrice(r, hosp) or r:calculateRemovalCost()
    add("repair:" .. id, 30 + (EARNERS[id] or 0) + (self.demand[id] or 0) * 1.5, function()
      return self:issue({kind = "remove_crashed_room", room = r.id, repair = repair and 1 or nil,
          hospital = bot.world:getHospitalIndex(hosp)})
    end, cost)
  end
  -- A machine worn down by its repairs (each takes some strength): a new
  -- one before it explodes; urgent once it is nearly done for. (Scored 6
  -- before: Bot Agnes never got to it, and three of her rooms exploded;
  -- 2026-11-14.)
  for _, m in ipairs(s.machines) do
    if m.new > m.strength + 1 and m.strength <= math.max(3, math.floor(m.new / 2)) then
      add("replace:" .. m.room, (m.strength <= 3 and 25 or 12) + (EARNERS[m.room] or 0) * 0.5, function()
        return self:issue({kind = "replace_machine", machine = m.e.mp_id})
      end, m.cost)
    end
  end
  -- No floor for what it wants: first a room that is bigger than it needs
  -- taken in by a row (no cost, and the land may be gone), then land.
  -- With no land left to buy, rooms go down to one more than their smallest
  -- size, the plant and radiator still in (shrink_size); never below the
  -- size the type is planned at (M.shrinkTo).
  local wanted = self:landWanted(s)
  local _, land_price
  if wanted then _, land_price = bot:cheapestPlot() end
  local function size_of(id) return M.shrinkTo(id, land_price ~= nil) end
  -- (One room at a time, a month apart: each edit closes the room a while.)
  -- (Never in a hospital a person plays in too: the rooms are theirs as well.)
  if wanted and #bot:hospitalMates() == 0 and
      s.day - (self.shrink_day or -99) > 30 and bot:oversizedRoom(size_of) then
    add("edit:shrink", 12 + wanted * 6, function()
      local ok, why = bot:shrinkRoom(size_of)
      if ok then self.shrink_day = s.day end
      return ok, why
    end, 0)
  end
  if wanted and land_price then
    add("buy:land", 10 + wanted * 6, function() return bot:buyPlot() end, land_price)
  end
  -- The hospital's value is a goal still to reach: land counts in full, so a
  -- plot is bought when the money is there, needed or not (GOAL_LEVERS
  -- raises it further).
  local value_left = s.goal_progress.value
  -- (Only with money to spare and no loan: Jan, 2026-11-12, Bertie bought
  -- two plots with $14,000 in the bank and $20,000 owed, its land a quarter
  -- full.)
  -- (Or at any point of the way when the money in the bank, past a balance
  -- goal, would make up all the value still missing: Jan, 2026-11-28, Agnes
  -- sat on $968,903 with her value at 262,430 of 355,000, three goals left,
  -- and bought no land while her floor had no room for another room.)
  if not wanted and value_left and value_left < 1 and (hosp.loan or 0) == 0 then
    local _, price = bot:cheapestPlot()
    local value, cash = s.goals.value, s.goals.balance
    local spare = s.balance - math.max(VALUE_LAND_SPARE, cash and cash.want or 0)
    local rich = price and value and spare - price >= 0 and spare >= value.want - value.now
    if rich then
      add("buy:land", 10, function() return bot:buyPlot() end, price)
    elseif price and (value_left >= 0.8 or s.goals_left == 1) and s.balance > 3 * RESERVE and
        price < s.balance - VALUE_LAND_SPARE then
      add("buy:land", 6, function() return bot:buyPlot() end, price)
    end
  end
  -- Half the money goal in the bank (no money goal: 90% of the cures) and
  -- the value goal still short: the money goes into value (M.valuePush).
  if M.valuePush(s) and bot:mayDo("plots") then
    if not self.value_push_day then
      self.value_push_day = s.day
      self:note(fmt("day %d: spending for the hospital's value (%d of %d)", s.day, s.goals.value.now,
          s.goals.value.want))
    end
    local _, price = bot:cheapestPlot()
    if price and (hosp.loan or 0) == 0 and M.valueSpare(s, RESERVE) >= price then
      add("buy:land", VALUE_PUSH_SCORE, function() return bot:buyPlot() end, price)
    end
  end
  if M.valuePush(s) then
    local decon = rooms_by_id.decontamination
    if decon and not (s.rooms.decontamination or s.building.decontamination) and
        M.valueSpare(s, RESERVE) >= bot:roomCost(decon) then
      self.value_decon = true
      room("decontamination", VALUE_PUSH_SCORE - 2)
    end
    for _, rm in pairs(world.rooms) do
      if rm.hospital == hosp and rm.built and rm.is_active and not rm.crashed and rm.room_info.id == "research" then
        local have = {}
        for o in pairs(rm.objects or {}) do
          if o.object_type then have[o.object_type.id] = true end
        end
        for _, obj in ipairs(VALUE_RESEARCH_OBJECTS) do
          local key = "edit:" .. obj .. "@room" .. rm.id
          if not have[obj] and bot:extraAllowed(rm, obj) and
              s.day - (self.extra_tried[key] or -EXTRA_RETRY_DAYS) >= EXTRA_RETRY_DAYS then
            local ok, cost = pcall(hosp.getObjectBuildCost, hosp, obj)
            if ok and cost and M.valueSpare(s, RESERVE) >= cost then
              add(key, VALUE_PUSH_SCORE - 4, function()
                self.extra_tried[key] = s.day
                local done, why = bot:editRoom(rm, {"buy:" .. obj, "place", "done"})
                if done then self:note(fmt("day %d: a %s into research #%d, for the value", s.day, obj, rm.id)) end
                return done, why
              end, cost)
            end
          end
        end
      end
    end
  end
  -- A room nobody has used for about five months: taken down for its floor.
  -- While the level's hospital value is a goal not reached yet, a room is
  -- sold only as a last resort (it takes the room's whole price off the value,
  -- for half of it back: Argus, Jan 2026-11-08): unused for a year, and only
  -- when it has no space for what it needs and no land it can get
  -- (M:outOfSpace); the cheapest such room, after a room bigger than it needs
  -- was taken in (edit:shrink scores higher).
  -- (Not in a hospital a person plays in too: the rooms are theirs as well.)
  if #bot:hospitalMates() == 0 then
    local value_goal = s.goal_progress.value ~= nil and s.goal_progress.value < 1
    local days = value_goal and VACANT_DAYS_VALUE or VACANT_DAYS
    local rm = (not value_goal or self:outOfSpace(s)) and self:vacantRoom(s, days, value_goal)
    if rm then
      local kind = rm.room_info.id
      add("edit:remove", (value_goal and 8 or 14) + (wanted or 0) * 6, function()
        local ok, why = bot:editRoom(rm, {"delete"})
        if ok then
          self.removed_type[kind] = s.day
          self.room_used[rm.id] = nil
          self:note(fmt("day %d: removing %s #%d: nobody used it for %d days%s", s.day, kind, rm.id, days,
              value_goal and " and there is no space left (the value goal is not met)" or ""))
        end
        return ok, why
      end, 0)
    end
  end

  -- Reception: more desks for more patients, or a long queue. All of them at
  -- the main reception, by the first one (Bot:anchor; buyCorridor puts a
  -- desk near it): one entrance for the patients, and the hospital is built
  -- out from there. (Argus, 2026-11-29, as he and Matrofft play; a desk in
  -- each bought plot, tried the same day, spread the hospital's entrances.)
  local desks_wanted = math.min(MAX_DESKS, 1 + math.floor((s.patients or 0) / DESK_PATIENTS))
  if (s.reception_queue or 0) > DESK_QUEUE and (s.staffed_desks or 0) >= s.desks then
    desks_wanted = math.max(desks_wanted, math.min(MAX_DESKS, s.desks + 1))
  end
  if s.desks > 0 and s.desks < desks_wanted then
    buy("reception_desk", 8 + (desks_wanted - s.desks) * 4 + s.reception_queue * 0.5)
  end
  if (s.staff.Receptionist or 0) < s.desks then hire("Receptionist", 12) end
  -- Handymen: litter, machines, plants.
  local machines = 0
  for id, n in pairs(s.rooms) do
    if rooms_by_id[id] and rooms_by_id[id].objects_needed then
      for obj in pairs(rooms_by_id[id].objects_needed) do
        if TheApp.objects[obj] and TheApp.objects[obj].default_strength then machines = machines + n end
      end
    end
  end
  -- One for every 4 rooms (from the 3rd), one more for every 8 pieces of
  -- litter and every 4 machines. (Jan, 2026-11-13: Clive had 3 handymen for
  -- 16 rooms and his corridors were a mess; the formula was one in all,
  -- plus litter / 12, at most 5.)
  local handymen = math.min(MAX_HANDYMEN, (s.room_count >= 3 and math.ceil(s.room_count / 4) or 0) +
      math.floor(s.litter / 8) + math.floor(machines / 4))
  -- A broken boiler: the more handymen, the sooner it is repaired.
  if hosp.heating and hosp.heating.heating_broke then handymen = math.max(handymen, 3) end
  -- (Litter piling up makes it urgent: Bots Agnes and Bertie had 2 and 3
  -- handymen and 90 to 100 pieces of litter in the corridors, 2026-11-11.)
  if (s.staff.Handyman or 0) < handymen then
    hire("Handyman", 3 + (handymen - (s.staff.Handyman or 0)) * 2 + math.min(20, math.floor(s.litter / 5)))
  end

  -- Corridor comfort, once the hospital is open and has a few rooms.
  if hosp.opened and s.room_count >= 3 then
    local waiting = s.reception_queue
    for _, q in pairs(s.queue) do waiting = waiting + q end
    -- Waiting areas, the busiest first (standing patients get fed up).
    table.sort(s.doors, function(a, b) return a.queue > b.queue or (a.queue == b.queue and a.key < b.key) end)
    local function place(id, d, score)
      local ok, cost = pcall(hosp.getObjectBuildCost, hosp, id)
      if ok then
        add("buy:" .. id .. "@" .. d.key, score, function()
          local done = bot:buyCorridor(id, d.x, d.y)
          if done and id == "radiator" then self:noteRadiator(d.x, d.y, s.day) end
          return done
        end, cost or 0)
      end
    end
    for i, d in ipairs(s.doors) do
      local benches_wanted = math.min(d.max, 1 + math.ceil(d.queue * 0.6))
      -- (Patients standing in a queue: before radiators and plants. Jan,
      -- 2026-11-12: standing patients and no benches at Bertie's.)
      if d.near.bench < benches_wanted then
        local missing = benches_wanted - d.near.bench
        -- (A hard bot: a bench by every door soon, before anybody stands.)
        place("bench", d, ((d.queue >= 2 or M.hard) and 8 or 3) + missing * 2 + d.queue * 0.5)
      end
      if not comfort_near(s, "plant", d.x, d.y, COMFORT_APART) then place("plant", d, 2 + (1 - s.happiness)) end
      if not comfort_near(s, "radiator", d.x, d.y, COMFORT_APART) and not self:radiatorWaiting(d.x, d.y, s.day) and
          (not bot.coldAround or bot:coldAround(d.x, d.y, WAITING_R)) then
        place("radiator", d, 2 + s.cold * 0.5)
      end
    end
    -- Drinks machines: one per 25 patients (one at least), each by the
    -- busiest waiting place with none within DRINKS_R tiles. (Before, every
    -- third place wanted one within 4 tiles, and which places were third
    -- changed with the queues: machines everywhere, side by side.) A plan
    -- naming buy:drinks_machine only raises this rule's score: before, it
    -- bought one by the reception every week (Matroftt, 2026-11-07: 76
    -- machines in eight hospitals of about 30 patients, in rows).
    local drinks_now = s.objects.drinks_machine or 0
    local drinks_boost = self.boost["buy:drinks_machine"] or 0
    -- Thirsty patients no machine reaches (s.dry): one by the waiting place
    -- most of them stand by, up to one machine per 12 patients.
    local dry_door, dry_n = nil, 0
    if #s.dry > 0 and drinks_now < 1 + s.patients / 12 then
      for _, d in ipairs(s.doors) do
        local count = 0
        for _, t in ipairs(s.dry) do
          if math.abs(t[1] - d.x) <= DRY_R and math.abs(t[2] - d.y) <= DRY_R then count = count + 1 end
        end
        if count > dry_n then dry_door, dry_n = d, count end
      end
    end
    if dry_door then
      local score = math.min(URGENT - 5, 3 + dry_n * 0.5 + s.thirst * 4 + drinks_boost)
      local ok, cost = pcall(hosp.getObjectBuildCost, hosp, "drinks_machine")
      if ok then
        add("buy:drinks_machine@" .. dry_door.key, score, function()
          return bot:buyCorridor("drinks_machine", dry_door.x, dry_door.y)
        end, cost or 0)
      end
    elseif s.patients >= 8 and drinks_now < 1 + s.patients / 25 then
      local covered = false
      for _, d in ipairs(s.doors) do
        if not covered then
          local near = 0
          for _, c in ipairs(s.comfort or {}) do
            if c[1] == "drinks_machine" and math.abs(c[2] - d.x) <= DRINKS_R and math.abs(c[3] - d.y) <= DRINKS_R then
              near = near + 1
            end
          end
          if near == 0 then
            -- (The plan never makes it urgent: no loan for it. The first
            -- machine goes anywhere if nothing fits by the door.)
            local score = math.min(URGENT - 5, 2 + s.thirst * 4 + drinks_boost)
            local ok, cost = pcall(hosp.getObjectBuildCost, hosp, "drinks_machine")
            if ok then
              add("buy:drinks_machine@" .. d.key, score, function()
                return bot:buyCorridor("drinks_machine", d.x, d.y) or (drinks_now == 0 and bot:buyCorridor("drinks_machine"))
              end, cost or 0)
            end
            covered = true
          end
        end
      end
    end
    local benches = s.objects.bench or 0
    if benches < waiting * 0.6 and benches < 40 then buy("bench", 1 + (waiting * 0.6 - benches) * 0.5) end
    -- Radiators: the first by the reception; then by the waiting place most
    -- cold patients stand near (Argus, 2026-11-28: where it is coldest),
    -- not again near one put down lately (M:radiatorWaiting).
    local radiators = s.objects.radiator or 0
    if radiators == 0 then buy("radiator", 2 + s.cold * 0.5) end
    local cold_door, cold_n = nil, 0
    if #s.chilly >= 2 and radiators < 3 + s.room_count / 2 then
      for _, d in ipairs(s.doors) do
        if not self:radiatorWaiting(d.x, d.y, s.day) then
          local count = 0
          for _, t in ipairs(s.chilly) do
            if math.abs(t[1] - d.x) <= DRY_R and math.abs(t[2] - d.y) <= DRY_R then count = count + 1 end
          end
          if count > cold_n then cold_door, cold_n = d, count end
        end
      end
    end
    if cold_door and cold_n >= 2 then place("radiator", cold_door, 3 + cold_n * 0.7) end
    if (s.objects.bin or 0) < 2 and s.litter > 8 then buy("bin", 1.5) end
    if (s.objects.plant or 0) < 2 + s.room_count / 4 then buy("plant", 0.8 + (1 - s.happiness)) end
  end
  -- Fire extinguishers go into the rooms with a costly machine, not into the
  -- corridors (Jan, 2026-11-13): a worn-out machine in a room with one may
  -- not explode, the more of them (up to 4) the likelier
  -- (Machine:calculateIsMachineMustExplode). A hard bot puts 1 to 3 into
  -- every room whose machine costs $4000 or more (X-ray, scanner, operating
  -- theatre, ultrascan, decontamination, ...; how many from the room's
  -- number: no random numbers in bot code), a normal bot 1, an easy bot
  -- none. One at a time, into a room nobody is in.
  if bot.skill ~= "easy" and s.balance > RESERVE then
    local rooms = {}
    for _, rm in pairs(world.rooms) do
      if rm.hospital == hosp and rm.built and rm.is_active and not rm.crashed then rooms[#rooms + 1] = rm end
    end
    table.sort(rooms, function(a, b) return a.id < b.id end)
    for _, rm in ipairs(rooms) do
      local costly, have = rm.room_info.id == "operating_theatre", 0
      for o in pairs(rm.objects or {}) do
        local id = o.object_type and o.object_type.id
        if id == "extinguisher" then have = have + 1 end
        if id and not costly and class.is(o, Machine) and o.strength then
          local ok, price = pcall(hosp.getObjectBuildCost, hosp, id)
          costly = ok and (price or 0) >= 4000
        end
      end
      local wanted_here = not costly and 0 or (M.hard and 1 + (rm.id * 7) % 3 or 1)
      local key = "edit:extinguisher@room" .. rm.id
      if have < wanted_here and rm:getPatientCount() == 0 and bot:extraAllowed(rm, "extinguisher") and
          s.day - (self.extra_tried[key .. ":" .. have] or -EXTRA_RETRY_DAYS) >= EXTRA_RETRY_DAYS then
        local ok, cost = pcall(hosp.getObjectBuildCost, hosp, "extinguisher")
        add(key, 2.5 + (wanted_here - have), function()
          self.extra_tried[key .. ":" .. have] = s.day
          local done, why = bot:editRoom(rm, {"buy:extinguisher", "place", "done"})
          if done then
            self:note(fmt("day %d: a fire extinguisher into %s #%d (%d of %d)", s.day,
                rm.room_info.id, rm.id, have + 1, wanted_here))
          end
          return done, why
        end, ok and cost or 0)
        break
      end
    end
  end
  -- A radiator and a plant in every room that has none (M.comfortExtras):
  -- one at a time, into a room nobody is in; where one did not fit, not
  -- again for EXTRA_RETRY_DAYS (a bot test, 2026-11-29: a GP's office too
  -- small for a plant was opened in the editor every day).
  if s.balance > RESERVE then
    local rooms = {}
    for _, rm in pairs(world.rooms) do
      if rm.hospital == hosp and rm.built and rm.is_active and not rm.crashed then rooms[#rooms + 1] = rm end
    end
    table.sort(rooms, function(a, b) return a.id < b.id end)
    local found = false
    for _, rm in ipairs(rooms) do
      local have = {}
      for o in pairs(rm.objects or {}) do
        local oid = o.object_type and o.object_type.id
        if oid then have[oid] = true end
      end
      local comfort = M.comfortExtras(rm.room_info.id, {})
      for _, obj in ipairs(COMFORT_IN_ROOMS) do
        local key = "edit:" .. obj .. "@room" .. rm.id
        -- (Not into a training room with a lecture on: an edit sends the
        -- teacher and the students out. Jan, eu2 2026-12-19.)
        local lecture = rm.room_info.id == "training" and next(rm.humanoids or {}) ~= nil
        if not found and not lecture and comfort[obj] and not have[obj] and rm:getPatientCount() == 0 and
            bot:extraAllowed(rm, obj) and
            s.day - (self.extra_tried[key] or -EXTRA_RETRY_DAYS) >= EXTRA_RETRY_DAYS then
          found = true
          local ok, cost = pcall(hosp.getObjectBuildCost, hosp, obj)
          add(key, 3 + (obj == "radiator" and s.cold * 0.3 or 1 - s.happiness), function()
            self.extra_tried[key] = s.day
            local done, why = bot:editRoom(rm, {"buy:" .. obj, "place", "done"})
            if done then self:note(fmt("day %d: a %s into %s #%d", s.day, obj, rm.room_info.id, rm.id)) end
            return done, why
          end, ok and cost or 0)
        end
      end
    end
  end
  -- What a team mate asked for in the chat, if nothing above wanted it. A
  -- wish somebody has done meanwhile (the team mate built the room
  -- themselves, say) is over.
  for key, w in pairs(self.wishes) do
    if s.day > w.until_day or self:howMany(key) > w.had then
      self.wishes[key] = nil
      self:note("wish over: " .. key)
    elseif not listed[key] then
      local kind, what = key:match("^(%a+):(.+)$")
      if key == "buy:land" then
        local _, price = bot:cheapestPlot()
        if price then add(key, 0, function() return bot:buyPlot() end, price) end
      elseif kind == "room" then
        room(what, 0)
      elseif kind == "hire" then
        hire(what, 0)
      elseif kind == "buy" then
        buy(what, 0)
      elseif kind == "remove" then
        -- A team mate asks for a room to go (its floor for something else).
        local rm = self:roomOf(what)
        if rm then
          add(key, 0, function()
            local ok, why = bot:editRoom(rm, {"delete"})
            if ok then self.removed_type[what] = s.day end
            return ok, why
          end, 0)
        end
      elseif kind == "add" or kind == "bigger" then
        -- An object more in a room, or the room bigger: edit it as a person
        -- would (Bot:editRoom).
        local room_id, obj = what:match("^([%w_]+):?([%w_]*)$")
        local rm = self:roomOf(room_id)
        if rm then
          local steps = kind == "add" and {"buy:" .. obj, "place", "done"} or {"resize:1:1", "place", "done"}
          local ok, cost = pcall(hosp.getObjectBuildCost, hosp, obj ~= "" and obj or "radiator")
          add(key, 0, function() return bot:editRoom(rm, steps) end, kind == "add" and ok and cost or 1000)
        end
      end
    end
  end
  -- What the model's plan named that no rule above listed (one nurse more,
  -- say): tried, within the copies of a room, and never urgent (no loan for
  -- it). (Before, such a plan item was dropped without a word; tried without
  -- those limits, the bots built six pharmacies on loans.) Staff only for a
  -- need: a desk or a room without its staff (Jan: a second receptionist
  -- and a doctor came before there was a desk or a room for them).
  local need = {Receptionist = s.desks, Doctor = want.Doctor, Nurse = want.Nurse, Handyman = handymen}
  for key, b in pairs(self.boost) do
    if b > 0 and not listed[key] then
      local kind, what = key:match("^(%a+):(.+)$")
      local score = math.min(0, URGENT - 5 - b)
      if kind == "hire" then
        local base = BASE_CLASS[what] or what
        if staff(base) < math.min(cap[base] or 99, need[base] or 0) then hire(what, score) end
      elseif kind == "room" then
        -- (Not while the opening rooms are still to come.)
        if not opening and M.planRoomWanted(what, s.rooms[what] or 0, s.queue[what] or 0) then room(what, score) end
      elseif kind == "buy" and what ~= "drinks_machine" then -- (drinks: the rule above)
        buy(what, score)
      end
    end
  end
  -- Rooms it found no floor for in the last month wait for land while land
  -- can be bought: the land goes first, and the rest (benches, staff) goes
  -- on meanwhile. (Jan, 2026-11-13: Bertie tried its operating theatre, ward
  -- and psychiatry room in turn, every second day for a month, "no space"
  -- each time; patients queued with no benches, a doctor short, and the
  -- land, 28 points to the rooms' 55 and more, never came.)
  local land
  for _, p in ipairs(list) do
    if p.key == "buy:land" then land = p end
  end
  if land then
    local kept, top = {}, nil
    for _, p in ipairs(list) do
      local day = self.no_space[p.key]
      if day and s.day - day <= 30 then
        top = math.max(top or 0, p.score)
      else
        kept[#kept + 1] = p
      end
    end
    if top then
      land.score = math.max(land.score, top + 1)
      list = kept
    end
  end
  table.sort(list, function(a, b) return a.score > b.score end)
  return list
end

--! The doctors on the staff whose profile passes `test`.
function M:doctorsWhere(test)
  local out = {}
  for _, st in ipairs(self.bot.world.ui.hospital.staff) do
    if not st.fired and st.humanoid_class == "Doctor" and st.profile and test(st.profile) then out[#out + 1] = st end
  end
  return out
end

--! The size and the extra chairs of a new training room: this bot's number of
--! lecture chairs (CHAIRS_MIN to CHAIRS_MAX, now 3, picked once from its own
--! random numbers) less the one the room needs. Five or six chairs want a
--! bigger room.
function M:trainingPlan()
  self.training_chairs = self.training_chairs or self.rand(CHAIRS_MIN, CHAIRS_MAX)
  return self.training_chairs >= 5 and 6 or SIZES.training, self.training_chairs - 1
end

--! Can this doctor be taken from his work to the training room? Not from a
--! room with a patient in it or in its queue (a GP's office with patients),
--! and never the last of a specialism a room needs (the only surgeon of an
--! operating theatre).
function M:canSpareDoctor(st)
  local world, hosp = self.bot.world, self.bot.world.ui.hospital
  local room = st.tile_x and world:getRoom(st.tile_x, st.tile_y)
  if room then
    for h in pairs(room.humanoids or {}) do
      if class.is(h, Patient) then return false end
    end
    local q = room.door and room.door.queue
    if q and q:reportedSize() > 0 then return false end
  end
  for cat in pairs(SPECIALISTS) do
    if st:fulfillsCriterion(cat) then
      local need = 0
      for _, rm in pairs(world.rooms) do
        if rm.hospital == hosp and rm.is_active and not rm.crashed then
          need = need + ((rm.room_info.required_staff or {})[cat] or 0)
        end
      end
      if need > 0 and hosp:countStaffOfCategory(cat) - 1 < need then return false end
    end
  end
  return true
end

--! The training room as it is now: {room, teacher (the one at the projector,
--! or a consultant of the room away on a break: he comes back by himself,
--! last_room), chairs (lecture chairs), students (the doctors inside but the
--! teacher)}, or nil when it has no working training room.
function M:trainingRoom()
  local bot = self.bot
  local room = self:roomOf("training")
  if not room or not room.is_active then return nil end
  local world = bot.world
  local teacher = room.staff_member
  if not teacher then
    for _, st in ipairs(self:doctorsWhere(function(p) return bot.flag(p, "is_consultant") end)) do
      if st.last_room == room then teacher = st end
    end
  end
  local chairs, students = 0, {}
  for o in pairs(room.objects or {}) do
    if o.object_type and o.object_type.id == "lecture_chair" then chairs = chairs + 1 end
  end
  for _, st in ipairs(self:doctorsWhere(function() return true end)) do
    if st ~= teacher and st.tile_x and world:getRoom(st.tile_x, st.tile_y) == room then
      students[#students + 1] = st
    end
  end
  -- (Chairs beyond MAX_STUDENTS stay empty.)
  return {room = room, teacher = teacher, chairs = math.min(chairs, MAX_STUDENTS), students = students}
end

--! Is this student in the training room a trainee: from the 3rd year
--! (STAFF_REVIEW_FROM) a junior, hired for a need and trained to a doctor
--! before he works (Jan, 2026-11-08)? A trainee counts as staff for that need
--! (M:projects), other students do not.
function M:isTrainee(st, day)
  return day >= STAFF_REVIEW_FROM and self.bot.flag(st.profile, "is_junior")
end

--! Doctors in the training room who are not at work and not hired for a need
--! (M:isTrainee): the hiring rules do not count them (M:projects).
function M:studentsAway(day)
  local t = self:trainingRoom()
  local n = 0
  for _, st in ipairs(t and t.students or {}) do
    if not self:isTrainee(st, day) then n = n + 1 end
  end
  return n
end

--! From the 3rd year: a training room with its teacher and a free chair, for a
--! junior hired for a need (M:projects), or nil.
function M:traineeChair(s)
  if s.day < STAFF_REVIEW_FROM then return nil end
  local t = self:trainingRoom()
  if t and t.teacher and #t.students < t.chairs then return t end
  return nil
end

--! Junior doctors are catastrophically slow (Argus, 2026-11-14: they made
--! massive queues at the GP's offices). Once a week: a GP's office with a
--! junior in it gets a better doctor, and from the 4th month any junior at
--! work is replaced, one a week, as a person does. The new doctor is hired
--! first (only one who is not a junior, when the bank allows), then the
--! junior goes to the training room if a chair is free, else is let go.
--! Juniors in training (students, trainees hired for a need from the 3rd
--! year) stay, and so does a junior specialist nobody else can replace (a
--! surgeon or psychiatrist hired at the start because there was no other).
function M:juniors(s)
  local bot = self.bot
  if s.day - (self.junior_day or -99) < JUNIOR_DAYS then return end
  self.junior_day = s.day
  local world, hosp = bot.world, s.hosp
  local t = self:trainingRoom()
  local function junior(st)
    return st and st.humanoid_class == "Doctor" and not st.fired and st.mp_id and st.profile and
        bot.flag(st.profile, "is_junior") and not (t and st.tile_x and world:getRoom(st.tile_x, st.tile_y) == t.room) and
        not self:isTrainee(st, s.day)
  end
  -- A GP's office first, then (from the 4th month) any junior.
  local pick, at_gp
  for _, rm in pairs(world.rooms) do
    if not pick and rm.hospital == hosp and rm.is_active and rm.room_info.id == "gp" and junior(rm.staff_member) then
      pick, at_gp = rm.staff_member, true
    end
  end
  if not pick and s.day >= JUNIORS_GONE_DAY then
    for _, st in ipairs(hosp.staff or {}) do
      if not pick and junior(st) then pick = st end
    end
  end
  if not pick then return end
  -- A specialist junior is replaced by one with the same skill, or kept.
  local category = "Doctor"
  for flag, cat in pairs(JUNIOR_SKILLS) do
    if bot.flag(pick.profile, flag) then category = cat end
  end
  if not bot:canHireSenior(category) or s.balance < RESERVE + 5000 then return end
  if not bot:hireCategory(category) then return end
  local name = (tostring(pick.profile:getFullName()):gsub("^<LocalisedString> Current value:", ""))
  if t and t.teacher and #t.students < t.chairs and bot:moveStaffInto(pick, t.room) then
    self:note(fmt("day %d: hired a %s for junior %s%s, who goes to the training room", s.day,
        category:lower(), name, at_gp and " (in a GP's office)" or ""))
  else
    self:issue({kind = "fire_staff", staff = pick.mp_id})
    self:note(fmt("day %d: hired a %s for junior %s%s, who is let go", s.day, category:lower(), name,
        at_gp and " (in a GP's office)" or ""))
  end
end

--! Every GP's office with patients waiting has its doctor (Argus,
--! 2026-11-30: Clive had 10 offices, a doctor in 3, patients queuing at the
--! others while doctors wandered the corridors). Once a game week each such
--! office, the longest queue first, with no doctor in it or on the way, gets
--! one: a consultant from the corridor, else a consultant from another room
--! nobody waits for (never the research department, a staff room or the
--! training room), then a doctor (not a junior) the same way.
local GP_STAFF_DAYS = 7
M.GP_STAFF_DAYS = GP_STAFF_DAYS

--! The doctor to send to a GP's office (M:staffGPs), or nil: by rank, then
--! from the corridor before another room. `taken`: doctors already sent.
function M.gpDoctor(world, hosp, flag, taken)
  local NOT_FROM = {research = true, staff_room = true, training = true, gp = true}
  local best, best_key
  for _, st in ipairs(hosp.staff or {}) do
    local p = st.profile
    if st.humanoid_class == "Doctor" and p and st.mp_id and st.tile_x and not st.fired and not st.pickup and
        not taken[st] and not st.on_call and not st.going_to_staffroom and not st.staffroom_needed and
        not flag(p, "is_junior") then
      local rm = world:getRoom(st.tile_x, st.tile_y)
      local from_room
      if rm then
        local q = rm.door and rm.door.queue and rm.door.queue:reportedSize() or 0
        if not NOT_FROM[rm.room_info.id] and q == 0 and rm:getPatientCount() == 0 then from_room = 1 end
      else
        from_room = 0
      end
      if from_room then
        local key = (flag(p, "is_consultant") and 0 or 2) + from_room
        if not best_key or key < best_key or (key == best_key and st.mp_id < best.mp_id) then
          best, best_key = st, key
        end
      end
    end
  end
  return best
end

function M:staffGPs(s)
  if s.day - (self.gp_staff_day or -99) < GP_STAFF_DAYS then return end
  self.gp_staff_day = s.day
  local bot = self.bot
  local world, hosp = bot.world, s.hosp
  local dispatcher = world.dispatcher
  local offices = {}
  for _, rm in pairs(world.rooms) do
    if rm.hospital == hosp and rm.is_active and not rm.crashed and rm.room_info.id == "gp" and not rm.staff_member then
      local q = rm.door and rm.door.queue and rm.door.queue:reportedSize() or 0
      local coming = false
      for _, call in pairs(dispatcher and dispatcher.call_queue[rm] or {}) do
        if call.assigned then coming = true end
      end
      if q > 0 and not coming then offices[#offices + 1] = {room = rm, queue = q} end
    end
  end
  table.sort(offices, function(a, b)
    if a.queue ~= b.queue then return a.queue > b.queue end
    return a.room.id < b.room.id
  end)
  local taken = {}
  for _, o in ipairs(offices) do
    local doc = M.gpDoctor(world, hosp, bot.flag, taken)
    if not doc then break end
    taken[doc] = true
    if bot:moveStaffInto(doc, o.room) then
      self:note(fmt("day %d: %s into GP's office #%d (%d waiting, no doctor)", s.day,
          tostring(doc.profile:getFullName()), o.room.id, o.queue))
    end
  end
end

-- A birth with complications waits for a surgeon some twelve days, and the
-- game calls one who is free. None came in this many days: one is taken from
-- the corridor, the training room or an empty room, and later from a room
-- with a patient or a break, as a person would carry one over. (Bots with
-- six surgeons, all in theatres and GP's offices, had half of their births
-- with complications without one; 2027-01-02.)
local BIRTH_WAIT_DAYS, BIRTH_WAIT_LONG = 2, 5

--! The surgeon to send to a birth (M:birthSurgeons), or nil: never one from
--! an operating theatre with patients. `long`: from any other room as well.
function M.birthSurgeon(world, hosp, long, taken)
  local best, best_key
  for _, st in ipairs(hosp.staff or {}) do
    -- (Of the class "Surgeon" while it wears the green clothes.)
    if (st.humanoid_class == "Doctor" or st.humanoid_class == "Surgeon") and st.mp_id and st.tile_x and not st.fired and not st.pickup and
        not st.on_call and not st.mp_in_transit and not taken[st] and st:fulfillsCriterion("Surgeon") then
      local rm = world:getRoom(st.tile_x, st.tile_y)
      local key = 0
      if rm then
        local id = rm.room_info.id
        local waiting = rm.door and rm.door.queue and rm.door.queue:reportedSize() or 0
        local busy = rm:getPatientCount() > 0 or waiting > 0
        if id == "nursery" or (id == "operating_theatre" and busy) then key = nil
        elseif id == "staff_room" then key = 4
        elseif busy then key = 3
        elseif id == "operating_theatre" then key = 2
        else key = 1 end
      elseif st.going_to_staffroom then
        key = 4
      end
      if key and (key < 3 or long) and
          (not best_key or key < best_key or (key == best_key and st.mp_id < best.mp_id)) then
        best, best_key = st, key
      end
    end
  end
  return best
end

--! Once a day: a surgeon for each birth of its own that has waited for one.
function M:birthSurgeons(s)
  if (s.rooms.nursery or 0) == 0 then return end
  local world, hosp = self.bot.world, s.hosp
  local nurseries = {}
  for _, rm in pairs(world.rooms) do
    local e = rm.hospital == hosp and rm.is_active and not rm.crashed and rm.room_info.id == "nursery" and rm.emergency
    if e and not e.closed and not e.surgeon then
      nurseries[#nurseries + 1] = rm
    end
  end
  table.sort(nurseries, function(a, b) return a.id < b.id end)
  local taken, calls = {}, self.birth_calls or {}
  self.birth_calls = calls -- (room id -> {the mother, since when it knows})
  for _, rm in ipairs(nurseries) do
    local mother = rm.emergency.patient
    if not calls[rm.id] or calls[rm.id].mother ~= mother then calls[rm.id] = {mother = mother, day = s.day} end
    local waited = s.day - calls[rm.id].day
    local coming = false
    for _, call in pairs(world.dispatcher and world.dispatcher.call_queue[rm] or {}) do
      if call.assigned and call.assigned.humanoid_class ~= "Nurse" then coming = true end
    end
    local surgeon = not coming and waited >= BIRTH_WAIT_DAYS and
        M.birthSurgeon(world, hosp, waited >= BIRTH_WAIT_LONG, taken)
    if surgeon then
      taken[surgeon] = true
      if self.bot:moveStaffInto(surgeon, rm) then
        self:note(fmt("day %d: %s to the birth in nursery #%d", s.day,
            tostring(surgeon.profile:getFullName()), rm.id))
      end
    end
  end
end

-- Doctors with nothing to do (Jan, 2026-11-14: Bot Bertie had 24 doctors
-- for rooms that need about 19, standing about in the corridors; students
-- who finished their training come back to work and nobody asked whether a
-- room needed them): from the 4th month, once a week, while it has more
-- doctors than its rooms need and M.doctorSlack, the least wanted one its
-- rooms do not need is let go.
local SURPLUS_FROM, SURPLUS_EVERY = 90, 7
-- Surgeons a bot keeps for each operating theatre (it needs 2): one more, for
-- breaks (Argus, 2026-11-14: "if there are 2 operating theatres, there
-- should be 6 surgeons in the hospital at least; 3 with one"). Hired after
-- the ones a theatre lacks, and never let go as spare doctors.
M.SURGEONS_PER_THEATRE = 3
-- Midwives a bot keeps for each Nursery (it needs 2), one for the breaks.
M.MIDWIVES_PER_NURSERY = 3
-- What it has in the bank before it builds one that no patient waits for.
M.NURSERY_FROM = 20000

--! How many doctors more than its rooms need (`n`) a hospital keeps, for
--! those on a break: 1, and 1 more for every 8 places (19 places: 3).
--! Is anything left for `hosp` to research? (As the game sees it,
--! ResearchDepartment: a category is done once it has nothing current, or
--! only its drain.)
function M.researchLeft(hosp)
  local r = hosp and hosp.research
  local p = r and r.research_policy
  if not p then return true end
  for _, cat in ipairs({"cure", "diagnosis", "drugs", "improvements"}) do
    local c = p[cat] and p[cat].current
    if c and c ~= r.drain then return true end
  end
  return false
end

--! Did a person sharing the hospital take a room of kind `id` away within
--! MATE_REMOVED_DAYS (Bot.mate_removed), and are they playing now?
function M:mateRemoved(id, day)
  local bot = self.bot
  local when = bot.mate_removed and bot.mate_removed[id]
  return when ~= nil and day - when < MATE_REMOVED_DAYS and bot.sharesWithPerson ~= nil and
      bot:sharesWithPerson() or false
end

function M.doctorSlack(n)
  return 1 + math.floor(n / 8)
end

--! The score of hiring one of a kind its rooms need more of: `short` people
--! fewer than its rooms need, `queued` patients waiting at the rooms that
--! need that kind (one person takes turns in two rooms, and both queues
--! grow). 2026-12-10: in the 3-year races Bot Agnes, with no model, kept one
--! nurse for a pharmacy, a ward and a cardiogram for nine months (queues of
--! 7 to 11), and one psychiatrist for two psychiatry rooms for a year
--! (queue 12 to 20): the hire scored 10, the benches 15 to 30.
function M.shortStaffScore(short, queued)
  return 8 + short * 2 + math.min(STAFF_QUEUE_MAX, (queued or 0) * STAFF_QUEUE_SCORE)
end

--! How many nurses more than its rooms need (`n`) a hospital keeps: none
--! while at most one room needs a nurse, then 1, and 1 more for every 8
--! places (Jan, 2026-11-14: "once the hospital gets larger, there should
--! always be a spare nurse"; Clive's two wards stood without a nurse while
--! his were on a break).
function M.nurseSlack(n)
  if n < 2 then return 0 end
  return 1 + math.floor(n / 8)
end
local SPECIAL = {Surgeon = "is_surgeon", Psychiatrist = "is_psychiatrist", Researcher = "is_researcher"}
local SPECIAL_ORDER = {"Surgeon", "Psychiatrist", "Researcher"}

--! The doctors its rooms do not need (M:surplusDoctors), the least wanted
--! first: each room's doctors as the game asks for them (a research room one
--! for every desk, as the bot staffs it), specialists to the rooms that need
--! their skill first, then the others by skill; a student in the training
--! room and its teacher are not counted. Also: how many doctors were
--! counted, and how many its rooms need.
function M:spareDoctors(s)
  local bot = self.bot
  local world, hosp = bot.world, s.hosp
  local t = self:trainingRoom()
  local need = {Doctor = 0, Surgeon = 0, Psychiatrist = 0, Researcher = 0}
  for _, rm in pairs(world.rooms) do
    if rm.hospital == hosp and rm.is_active and rm.room_info.id ~= "training" then
      for cat, n in pairs(rm.room_info.required_staff or {}) do
        if need[cat] then need[cat] = need[cat] + n end
      end
      if rm.room_info.id == "operating_theatre" then
        need.Surgeon = need.Surgeon + math.max(0, M.SURGEONS_PER_THEATRE -
            ((rm.room_info.required_staff or {}).Surgeon or 0))
      end
      if rm.room_info.id == "research" and rm.objects then
        local desks = 0
        for o in pairs(rm.objects) do
          if o.object_type and o.object_type.id == "desk" then desks = desks + 1 end
        end
        need.Researcher = need.Researcher + math.max(0, desks - ((rm.room_info.required_staff or {}).Researcher or 0))
      end
    end
  end
  -- (A Nursery keeps one for its births with complications.)
  if need.Surgeon == 0 and s.rooms and (s.rooms.nursery or 0) > 0 then need.Surgeon = 1 end
  local doctors = {}
  for _, st in ipairs(hosp.staff or {}) do
    if st.humanoid_class == "Doctor" and not st.fired and st.mp_id and st.profile and
        not (t and st.tile_x and world:getRoom(st.tile_x, st.tile_y) == t.room) and
        not (self.isTrainee and self:isTrainee(st, s.day)) then
      doctors[#doctors + 1] = st
    end
  end
  local function value(st)
    local v = st.profile.skill or 0
    if bot.flag(st.profile, "is_junior") then v = v - 2 end
    if bot.flag(st.profile, "is_consultant") then v = v + 1 end
    for _, f in pairs(SPECIAL) do
      if bot.flag(st.profile, f) then v = v + 0.5 end
    end
    return v
  end
  table.sort(doctors, function(a, b)
    local va, vb = value(a), value(b)
    if va ~= vb then return va > vb end
    return a.mp_id < b.mp_id
  end)
  local used = {}
  for _, cat in ipairs(SPECIAL_ORDER) do
    local f, left = SPECIAL[cat], need[cat]
    for _, st in ipairs(doctors) do
      if left > 0 and not used[st] and bot.flag(st.profile, f) then
        used[st], left = true, left - 1
      end
    end
    -- (A room short of its specialist takes no one else: that doctor cannot
    -- do the work.)
  end
  local left = need.Doctor
  for _, st in ipairs(doctors) do
    if left > 0 and not used[st] then used[st], left = true, left - 1 end
  end
  local spare = {}
  for i = #doctors, 1, -1 do
    if not used[doctors[i]] then spare[#spare + 1] = doctors[i] end
  end
  return spare, #doctors, need.Doctor + need.Surgeon + need.Psychiatrist + need.Researcher
end

function M:surplusDoctors(s)
  if s.day < SURPLUS_FROM or s.day - (self.surplus_day or -99) < SURPLUS_EVERY then return end
  self.surplus_day = s.day
  local spare, have, need = self:spareDoctors(s)
  -- (Counted against all its doctors, not the spare ones: a room short of a
  -- specialist leaves a doctor spare that the hiring rules count as working.)
  if have - need <= M.doctorSlack(need) or #spare == 0 then return end
  local st = spare[1]
  if self:issue({kind = "fire_staff", staff = st.mp_id}) then
    self:note(fmt("day %d: let go %s, a doctor no room needs (%d doctors for %d places)", s.day,
        tostring(st.profile:getFullName()), have, need))
  end
end

--! From the 4th month (JUNIORS_GONE_DAY), once a week, for nurses, handymen
--! and receptionists in turn: the least skilled at or below STAFF_MIN_SKILL
--! is replaced, when one above it is on the list and the bank allows: the
--! new one is hired first, then the other is let go. (Argus, 2026-11-14: a
--! stable staff of nurses and handymen above 75%; low ones only early on.)
function M:skilledStaff(s)
  local bot = self.bot
  if s.day < JUNIORS_GONE_DAY or s.day - (self.skilled_day or -99) < JUNIOR_DAYS then return end
  self.skilled_day = s.day
  for _, category in ipairs(SKILLED) do
    local worst
    for _, st in ipairs(s.hosp.staff or {}) do
      local skill = st.profile and st.profile.skill
      if st.humanoid_class == category and not st.fired and st.mp_id and skill and skill <= STAFF_MIN_SKILL and
          (not worst or skill < worst.profile.skill) then
        worst = st
      end
    end
    -- (A midwife of a Nursery by a midwife.)
    if worst and category == "Nurse" and worst.profile.is_midwife == 1.0 and s.rooms and
        (s.rooms.nursery or 0) > 0 then
      category = "Midwife"
    end
    if worst and s.balance >= RESERVE + 5000 and bot:canHireSkilled(category, STAFF_MIN_SKILL) and
        bot:hireCategory(category) then
      self:issue({kind = "fire_staff", staff = worst.mp_id})
      self:note(fmt("day %d: hired a better %s for %s (skill %d%%), who is let go", s.day,
          category:lower(), (tostring(worst.profile:getFullName()):gsub("^<LocalisedString> Current value:", "")),
          math.floor(worst.profile.skill * 100 + 0.5)))
    end
  end
end

--! The training room: its teacher and students.
--! How training works (rooms/training.lua, Doctor:trainSkills): a doctor
--! who is not yet a consultant learns only while he sits in a lecture chair
--! of the training room and a consultant stands at the projector; he does
--! no work for patients meanwhile, and his pay keeps going. A student gains
--! general skill every day (juniors become doctors, doctors consultants);
--! a special skill (surgeon, psychiatrist, researcher) only if the teacher
--! has it and he has not. More chairs than 3 are filled but slow each
--! student (2/(n-1) of the rate). The room holds the chairs plus the teacher.
--!
--! The teacher is chosen again every TEACHER_REVIEW_DAYS (a year, the first
--! time in the 2nd month, or when there is none for a month): the
--! consultant with the most special skills (then the most skill), from the
--! staff or, if one there is better, from the hiring list (hired straight
--! into the room). Students fill the chairs: juniors first, then other
--! doctors not yet consultants, while the other rooms keep their doctors
--! (M:canSpareDoctor).
--!
--! Until the 3rd year (STAFF_REVIEW_FROM) the chairs are kept full from the
--! day the room has its teacher (Jan, 2026-11-08): with no doctor to spare,
--! a junior (else a doctor not yet a consultant) is hired straight into the
--! room as a student, one every 3 days, while the bank holds TRAIN_HIRE_FLOOR.
--! Those students do not count as staff, so the rooms still get their
--! doctors (M:projects); one goes back to work only when the hospital has
--! fewer doctors at work than its rooms need and none can be hired.
--!
--! From the 3rd year doctors are hired only for a need, and such a doctor is
--! a junior hired into a free chair (M:projects, M:traineeChair): he is
--! trained first and goes to work once he is a doctor and more staff is
--! needed. The staff are reviewed every STAFF_REVIEW_DAYS and the doctors the
--! hospital can spare (a room with no patient, the others still enough) go in
--! without the margin kept before. A student who is not a junior goes back to
--! work when the hospital has fewer doctors at work than its rooms need.
--!
--! A student who became a consultant goes back to work at once (to a room
--! short of one, else the staff room: he learns nothing more).
function M:training(s)
  local bot = self.bot
  local t = self:trainingRoom()
  if not t then return end
  local room, teacher = t.room, t.teacher
  local world = bot.world
  if s.day >= (self.teacher_review or FIRST_TEACHER_REVIEW) or
      (not teacher and s.day - (self.teacher_sent or -99) > 30) then
    self.teacher_review = s.day + TEACHER_REVIEW_DAYS
    self.student_day = nil -- (the chairs are filled again now)
    local best, best_v
    for _, st in ipairs(self:doctorsWhere(function(p) return bot.flag(p, "is_consultant") end)) do
      local v = bot.teacherScore(st.profile)
      if not st.pickup and st.mp_id and (not best_v or v > best_v) then best, best_v = st, v end
    end
    local pool = (world.staffPool and world:staffPool() or world.available_staff).Doctor or {}
    local hire_v
    for _, p in ipairs(pool) do
      if bot.flag(p, "is_consultant") then
        local v = bot.teacherScore(p)
        if not hire_v or v > hire_v then hire_v = v end
      end
    end
    -- (One more special skill than the best on the staff is worth a wage.)
    if hire_v and hire_v >= (best_v or -1) + 1 and s.balance > 20000 then
      if bot:hireTeacher() then
        self.teacher_sent = s.day
        self:note(fmt("day %d: hired a teacher (%d special skills) for the training room",
            s.day, math.floor(hire_v)))
        return
      end
    end
    if best and best ~= teacher then
      if bot:moveStaffInto(best, room) then
        self.teacher_sent = s.day
        self:note(fmt("day %d: %s teaches (%d special skills)", s.day,
            tostring(best.profile:getFullName()), bot.specialisms(best.profile)))
        return
      end
    end
  end
  -- Students: one change every 3 days at most.
  if s.day - (self.student_day or -99) < 3 then return end
  local chairs, students = t.chairs, t.students
  local full = s.day < STAFF_REVIEW_FROM
  local short = self:roomShortOf("Doctor")
  local doctors = #self:doctorsWhere(function() return true end)
  local needed = bot:staffWanted().Doctor
  -- (A room without its doctor at this moment may have him on a break: the
  -- hospital lacks one when fewer doctors are at work than its rooms need.)
  local lacking = short and doctors - #students < needed
  -- Back to work, one at a time: a student now a consultant; or, when the
  -- hospital lacks a doctor, the most skilled student (until the 3rd year
  -- only when none can be hired; from then on never a junior in training).
  -- (More students than MAX_STUDENTS, in an older game: the most skilled
  -- goes back to work too.)
  local over = #students > chairs
  local leaving, leaving_skill
  for _, st in ipairs(students) do
    if not st.pickup and st.mp_id then
      if bot.flag(st.profile, "is_consultant") then
        leaving, leaving_skill = st, 99
      elseif ((lacking and (not full or not bot:canHire("Doctor"))) or over) and not self:isTrainee(st, s.day) and
          (st.profile.skill or 0) > (leaving_skill or -1) then
        leaving, leaving_skill = st, st.profile.skill or 0
      end
    end
  end
  if leaving then
    local target = short or self:roomShortOf("Consultant")
    if not target and (over or bot.flag(leaving.profile, "is_consultant")) then target = self:roomOf("staff_room") end
    if target and bot:moveStaffInto(leaving, target) then
      self.student_day = s.day
      self:note(fmt("day %d: %s trained, back to the %s", s.day,
          tostring(leaving.profile:getFullName()), target.room_info.id))
      return
    end
  end
  -- A room with fewer chairs than the 3 it should have (an older game's):
  -- one more, as a person would add it.
  if chairs < CHAIRS_MIN and s.balance > 8000 and s.day - (self.chair_day or -99) > 30 and
      bot:extraAllowed(room, "lecture_chair") then
    self.chair_day = s.day
    if bot:editRoom(room, {"buy:lecture_chair", "place", "done"}) then
      self:note(fmt("day %d: one more lecture chair (%d)", s.day, chairs))
      return
    end
  end
  -- From the 3rd year the staff are reviewed (every STAFF_REVIEW_DAYS):
  -- nothing is kept back but the doctors the rooms need.
  local review = s.day >= STAFF_REVIEW_FROM and s.day - (self.staff_review or -99) >= STAFF_REVIEW_DAYS
  local margin = full and 1 or 0
  local filled = false
  if #students < chairs and not short and doctors - #students - (teacher and 1 or 0) - margin >= needed then
    -- Juniors first, then the least skilled doctor not yet a consultant,
    -- among those who can be spared from their work.
    local pick, pick_v
    for _, st in ipairs(self:doctorsWhere(function(p) return not bot.flag(p, "is_consultant") end)) do
      local inside = st.tile_x and world:getRoom(st.tile_x, st.tile_y) == room
      if not inside and not st.pickup and st.mp_id and self:canSpareDoctor(st) then
        local v = (bot.flag(st.profile, "is_junior") and 0 or 1) + (st.profile.skill or 0)
        if not pick_v or v < pick_v then pick, pick_v = st, v end
      end
    end
    if pick and bot:moveStaffInto(pick, room) then
      filled = true
      self.student_day = s.day
      self:note(fmt("day %d: %s to the training room%s", s.day, tostring(pick.profile:getFullName()),
          review and " (staff review)" or ""))
    end
  end
  -- Until the 3rd year the chairs are kept full: nobody to spare, so a
  -- student is hired (never while the room has no teacher: nobody would learn).
  if full and not filled and #students < chairs and teacher and s.balance > TRAIN_HIRE_FLOOR and
      bot:hireStudent() then
    self.student_day = s.day
    self:note(fmt("day %d: hired a student for the training room (%d of %d chairs taken)", s.day,
        #students, chairs))
  end
  if review and #students >= chairs then self.staff_review = s.day end
end

--! A room of this hospital with fewer staff of `category` than it needs
--! (the first by id), or nil.
function M:roomShortOf(category)
  local world, hosp = self.bot.world, self.bot.world.ui.hospital
  local best
  for _, rm in pairs(world.rooms) do
    local need = rm.hospital == hosp and rm.is_active and rm.room_info.id ~= "training" and
        (rm.room_info.required_staff or {})[category]
    if need and not best or (need and rm.id < best.id) then
      local have = 0
      for h in pairs(rm.humanoids or {}) do
        if h.humanoid_class == "Doctor" and h:fulfillsCriterion(category) then have = have + 1 end
      end
      if have < need then best = rm end
    end
  end
  return best
end

--! How full its land is (MultiplayerSession.landFill), worked out once a day.
function M:landFill(s)
  if self.fill_day ~= s.day then
    self.fill_day = s.day
    self.fill = MultiplayerSession.landFill(self.bot.world, s.hosp)
  end
  return self.fill
end

--! Is the floor scarce: no plot of land left that it could buy (asked once
--! a game day).
function M:floorScarce(s)
  if self.scarce_day ~= s.day then
    self.scarce_day = s.day
    self.scarce = self.bot:cheapestPlot() == nil
  end
  return self.scarce
end

--! Why another big room of this kind (BIG_COPIES) waits, or nil: on scarce
--! floor (M:floorScarce) a second (third) operating theatre or ward only
--! for patients queueing at the ones it has (more than BUSY_QUEUE each), and
--! only while FLOOR_KEEP tiles of floor stay free besides it for the small
--! rooms (GP's offices, diagnosis) every patient needs.
--!param s (table) the day's state (M:state)
--!param id (string) the room kind
--!param size (number) optional: the side of the room it would draw
function M:bigCopyBlocked(s, id, size)
  local have = s.rooms[id] or 0
  if not BIG_COPIES[id] or have < 1 or not self:floorScarce(s) then return nil end
  if (s.queue[id] or 0) / have <= BUSY_QUEUE then
    return "no land left to buy, and the ones it has keep up"
  end
  local side = size or M.roomPlan(id) or 6
  if self.bot:freeFloor() - side * side < FLOOR_KEEP then
    return "no land left to buy, and the floor is kept for GP's offices and diagnosis"
  end
  return nil
end

--! Does it need land: how many kinds of room found no floor in the last 30
--! days, or nil. Not while plenty of floor is free (then the rooms were
--! badly placed, more land would not help), unless three kinds failed.
--! Once rooms take BOT_LAND_FILL of its floor it looks for a plot anyway
--! (2: urgent enough to borrow for), before a rival buys up the land.
--!param free_floor (number) optional: its free floor tiles (Bot:freeFloor)
--!param fill (number) optional: how full its land is (M:landFill); both
--! as they would be without a plot it is asked for (M:plotRequest)
function M:landWanted(s, free_floor, fill)
  local wanted, again = 0, false
  for key, day in pairs(self.no_space) do
    if s.day - day <= 30 then
      wanted = wanted + 1
      -- (The same room not fitting three times: the free floor is in bits
      -- too small for it. Jan, 2026-11-13: Bertie's second operating theatre
      -- did not fit for weeks, seven patients queued for the first, and it
      -- bought no land: 120 tiles of floor were free, here and there.)
      -- (A big room it plans for, research above all, already twice: Jan's
      -- assistant found no floor for its research room in months 1 and 2
      -- and bought no land, 2026-11-28.)
      local big = key == "room:research" or key == "room:operating_theatre" or key == "room:ward"
      if ((self.no_space_tries or {})[key] or 0) >= (big and 2 or 3) then again = true end
    end
  end
  if wanted < 3 and wanted > 0 and not again and (free_floor or self.bot:freeFloor()) >= 120 then wanted = 0 end
  if (fill or self:landFill(s)) >= MultiplayerSession.BOT_LAND_FILL then wanted = math.max(wanted, 2) end
  if wanted == 0 then return nil end
  return wanted
end

-- An ally asking for one of its plots does not get it while less than this
-- much of its own land would be free (its rooms take more than 65% of the
-- indoor floor): M:plotRequest.
local PLOT_TAKE_FREE = 0.35
-- (What it says about plots: bot_chat.plot and bot_chat.plot_ask in english.lua.)

--! An ally offers a plot (offer.plot, offer.price): it takes it whenever it
--! can pay, with a loan if need be (the loan is taken when the plot changes
--! hands: MultiplayerSession.botBorrow). A plot adds to the hospital's value
--! and floor, and the ally knows why it gives it. (Jan, 2026-11-28: Agnes
--! and Fergus said no to free plots again and again, "still plenty of room"
--! by the share of their land in use, while their floor was in bits, no
--! room fitted and the team missed the value goal. An ally asking for one
--! of its plots: M:plotRequest.)
--!return (bool, string) accept, and the line to say (%s: the other player's name)
function M:plotAnswer(offer)
  local world = self.bot.world
  local hosp = world.ui.hospital
  local free = 1 - MultiplayerSession.landFill(world, hosp)
  local price = offer.price or 0
  local borrow = math.max(0, MultiplayerSession.maxLoan(world, hosp) - (hosp.loan or 0))
  local verdict, why = true, "take"
  if price > 0 and hosp.balance + borrow - price < MultiplayerSession.BOT_AUCTION_RESERVE then
    verdict, why = false, "broke"
  end
  self.log(fmt("plot %s offered for $%d: %d%% of its land free, balance $%d, may borrow $%d: %s",
      tostring(offer.plot), price, math.floor(free * 100 + 0.5), math.floor(hosp.balance), borrow,
      verdict and "accepts" or ("declines (" .. why .. ")")))
  return verdict, self.pick(self.chat.plot[why])
end

--! Do the most urgent project it can afford (one at a time, like a person).
function M:doProject(s, wishes_only)
  local bot = self.bot
  if s.day < self.next_project then return end
  local list = self:projects(s)
  -- (Off its turn, M:requests: only what a team mate wished.)
  if wishes_only then
    local wished = {}
    for _, p in ipairs(list) do
      if self.wishes[p.key] then wished[#wished + 1] = p end
    end
    list = wished
  end
  -- (Its character may keep more in the bank, borrow sooner or later, and
  -- build at its own pace: bot_personality.lua.)
  local reserve = math.max(RESERVE, self:knob("reserve", RESERVE))
  local borrow = self:knob("borrow", URGENT)
  local function later(days) return bot:later(self:paced(days)) end
  for i = 1, math.min(#list, 6) do
    -- (Between projects its think may stop for now: Bot:pause.)
    if bot.pause then bot:pause() end
    local p = list[i]
    -- (Something urgent it cannot pay: a loan, then it is done.)
    local short = p.cost + reserve - s.balance
    -- (Once in a few days: the bank may say no.)
    -- (Not for a project that found no floor in the last month: Bot Dora
    -- borrowed for an X-ray room and a scanner again and again, and neither
    -- fitted; 2026-11-14.)
    local floorless = self.no_space[p.key] and s.day - self.no_space[p.key] <= 30
    if short > 0 and p.score >= borrow and not p.basic and not floorless and
        s.day - (self.loan_day or -99) > 5 then
      local amount = math.ceil(short / 5000) * 5000
      if s.loan + amount <= s.max_loan and s.hosp.opened and self:issue({kind = "loan", amount = amount}) then
        self.loan_day = s.day
        self:note(fmt("day %d: loan of $%d for %s", s.day, amount, p.key))
        self.next_project = later(1)
        return
      end
    end
    if s.balance - p.cost >= reserve or p.basic then
      local buys = p.key:find("^buy:") and p.key ~= "buy:land"
      local had = buys and self:objectCount(p.key)
      local ok, why = p.run()
      if ok then
        self:note(fmt("day %d: %s (score %.1f, $%d)", s.day, p.key, p.score, math.floor(s.balance)))
        self:noteSpent(p.key, p.cost)
        if buys then self.bought_last[p.key] = {day = s.day, count = had} end
        if p.key == "buy:land" or p.key == "edit:shrink" then self.no_space, self.no_space_tries = {}, {} end
        self.no_space[p.key] = nil
        if self.no_space_tries then self.no_space_tries[p.key] = nil end
        self.boost[p.key] = nil
        self.boost[(p.key:gsub("@.*$", ""))] = nil -- (buy:bench@desk... was the plan's buy:bench)
        local furnished_later = bot.furnishing and p.key == "room:" .. tostring(bot.furnishing.room_id)
        if self.wishes[p.key] and furnished_later then
          -- (Told once its furniture is in, M:roomFurnished: Agnes said
          -- "Your Ward room is done" of a ward she then took down for want
          -- of a place for its desk, eu2 2026-12-13.)
          self.wish_rooms = self.wish_rooms or {}
          self.wish_rooms[p.key] = self.wishes[p.key]
        elseif self.wishes[p.key] and not (self.hire_for and self.hire_for[p.key:match("^hire:(.+)$") or ""]) then
          -- (A hire for an ally: the offer of that person is the answer,
          -- M:sendAskedStaff.)
          self:tellWisher(self.wishes[p.key], "wish_done", p.key)
        end
        self.wishes[p.key] = nil
        -- Rooms take a few days to build; staff and objects less.
        self.next_project = later(p.key:find("^room:") and self.rand(2, 4) or self.rand(1, 2))
        return
      end
      if why == "busy" then
        self.next_project = s.day
        return
      end
      if why == "space" then
        -- Out of floor: buy land, then try again.
        self:note(fmt("day %d: no space for %s", s.day, p.key))
        local w = self.wishes[p.key]
        if w and not w.told_space then
          w.told_space = true
          self:tellWisher(w, "wish_no_space", p.key)
        end
        self.no_space[p.key] = s.day
        self.no_space_tries = self.no_space_tries or {}
        self.no_space_tries[p.key] = (self.no_space_tries[p.key] or 0) + 1
        -- (Tried again later, the more often it failed the later: up to a
        -- month. Meanwhile the next project gets its turn today: Bot Agnes,
        -- out of floor and land, tried a GP's office, a fracture clinic and
        -- a slack tongue clinic in turn for a year, and never replaced the
        -- worn machines that then exploded; 2026-11-14.)
        self.failed[p.key] = s.day + math.min(30, 5 * self.no_space_tries[p.key])
      else
        -- (A spot being cleared for it: corridor objects sold, Bot:clearSpot;
        -- the room goes there in two days.)
        self.failed[p.key] = s.day + (why == "money" and 3 or why == "clearing" and 2 or 10)
        self:note(fmt("day %d: %s failed (%s)", s.day, p.key, tostring(why or "?")))
      end
    elseif self.wishes[p.key] and not self.wishes[p.key].told_money then
      self.wishes[p.key].told_money = true
      self:tellWisher(self.wishes[p.key], "wish_no_money", p.key)
    end
  end
  self.next_project = bot:later(1)
end

--------------------------------------------------------------------------------
-- Every day and every month
--------------------------------------------------------------------------------

function M:issue(cmd)
  local session = TheApp.mp_session
  if session and not session.held then session:issue(cmd) return true end
  return false
end

--! Small things a player does every day: handymen to worn machines, the
--! heating, a loan when money runs out, faxes, rats and evil handymen. A
--! helper (a person runs the hospital too) sends the handymen, and does
--! what its people let it (Bot:mayDo): better staff, faxes, the loan.
function M:daily(s)
  local bot = self.bot
  local hosp = s.hosp
  local helper = bot:sharesWithPerson()
  local mates = #bot:hospitalMates() > 0
  self:noteRoomUse(s)
  -- (Research shares: not while its person is here, nor with the research
  -- switch off. Jan, 2026-11-21.)
  if not helper and bot:mayDo("research") then self:researchPolicy(s) end
  -- Machines half worn: a handyman to each (once in a while per machine).
  -- Repaired early, a machine seldom loses strength (the game takes it
  -- with the share used up) and does not explode while the handyman walks.
  if (s.staff.Handyman or 0) > 0 then
    for _, m in ipairs(s.machines) do
      local id, used = m.e.mp_id, m.strength - m.left
      if id and used >= math.max(2, math.ceil(m.strength / 2)) and
          (not self.called[id] or s.day - self.called[id] > 3) then
        self.called[id] = s.day
        self:issue({kind = "call_handyman", machine = id})
      end
    end
    -- Their jobs: one repairs (machines), the others clean (Jan, 2026-11-13:
    -- with every handyman doing a third of each, called to machines all the
    -- time, Clive's corridors were never clean). One step a day each.
    if not helper then
      local list = {}
      for _, h in ipairs(s.hosp.staff or {}) do
        if class.is(h, Handyman) and h.mp_id and not h.fired then list[#list + 1] = h end
      end
      table.sort(list, function(a, b) return a.mp_id < b.mp_id end)
      -- (One repairer for every 4 machines: with one alone, Bot Agnes's
      -- busy machines exploded before he got round to them; 2026-11-14.)
      local repairers = #s.machines > 0 and math.max(1, math.ceil(#s.machines / 4)) or 0
      for i, h in ipairs(list) do
        local job = i <= repairers and "repairing" or (s.litter >= 4 and "cleaning") or nil
        if job and (h:getAttribute(job) or 1) < HANDYMAN_FOCUS then
          self:issue({kind = "handyman_prio", staff = h.mp_id, attr = job})
        end
      end
    end
  end
  -- Dirty tricks (in a race): only with no person of the hospital in the
  -- game (M:defend).
  self:defend(s)
  -- Better staff and the loan, as its people let it, also while they are
  -- here (a bot alone in its hospital does it all).
  if bot:mayDo("replace") then
    self:juniors(s)
    self:skilledStaff(s)
  end
  if mates and bot:mayDo("loan") then self:assistantLoan(s) end
  -- Heating, as its people let it (also while they are here: Argus,
  -- 2026-11-28, assistants keep to the same rules when heating is on).
  if bot:mayDo("heating") then self:heating(s) end
  if helper then
    if bot:mayDo("faxes") then self:answerFaxes(s) end
    self:checkReferrals(s)
    return
  end
  self:surplusDoctors(s)
  self:birthSurgeons(s)
  self:staffGPs(s)
  -- A decontamination room built for the value (M.valuePush): nobody
  -- queues for it (Argus, 2026-11-30: its queue limit 0).
  if self.value_decon then
    for _, rm in pairs(bot.world.rooms) do
      local door = rm.door
      if rm.hospital == hosp and rm.is_active and rm.room_info.id == "decontamination" and door and door.queue and
          door.mp_id and door.queue.max_size ~= 0 then
        self:issue({kind = "queue_size", owner = door.mp_id, size = 0})
        self:note(fmt("day %d: decontamination #%d is for the value: nobody queues for it", s.day, rm.id))
      end
    end
  end
  -- (The training room's students are juniors: none for an assistant.)
  if not mates then self:training(s) end
  -- Its floor in pieces (Bot:repairFloor): looked at once a game week, every
  -- 2 days while it is being mended. (Not when it leaves the building to the
  -- person it shares with: those are their things.)
  -- Then two doors near each other a long walk apart because of a corridor
  -- object (Bot:repairWalks).
  if s.day >= (self.floor_check or 0) and not bot:leavesBuilding() then
    local sold = bot:repairFloor()
    if not sold and bot.repairWalks then sold = bot:repairWalks() end
    -- (Then an object that splits the corridor around it, or a drinks
    -- machine beside another: Bot:repairCorridor.)
    if not sold and bot.repairCorridor then sold = bot:repairCorridor() end
    self.floor_check = s.day + (sold and 2 or 7)
    if sold then self:note(fmt("day %d: %s", s.day, sold)) end
  end
  -- Money: a loan before the bank account runs dry.
  if s.balance < 1500 and s.loan + 5000 <= s.max_loan and hosp.opened then
    if self:issue({kind = "loan", amount = 5000}) then self:note(fmt("day %d: loan of $5,000", s.day)) end
  end
  if bot:mayDo("faxes") then self:answerFaxes(s) end
  self:checkReferrals(s)
end

--! Was a radiator put down within RADIATOR_WAIT_R tiles of x, y in the last
--! RADIATOR_WAIT_DAYS days (its warmth still spreading)?
function M:radiatorWaiting(x, y, day)
  for _, r in ipairs(self.radiators_put or {}) do
    if day - r[3] < RADIATOR_WAIT_DAYS and math.abs(r[1] - x) <= RADIATOR_WAIT_R and
        math.abs(r[2] - y) <= RADIATOR_WAIT_R then
      return true
    end
  end
  return false
end

--! A radiator was put down by x, y today (M:radiatorWaiting).
function M:noteRadiator(x, y, day)
  local kept = {}
  for _, r in ipairs(self.radiators_put or {}) do
    if day - r[3] < RADIATOR_WAIT_DAYS then kept[#kept + 1] = r end
  end
  kept[#kept + 1] = {x, y, day}
  self.radiators_put = kept
end

--! The heating (Argus, 2026-11-28): the level kept at medium (HEAT_LEVEL),
--! one step a day; radiators added where patients are cold (M:projects);
--! once a game week a corridor radiator sold where patients are hot
--! (HOT_PATIENTS within HOT_R tiles, the heat map above HOT_HEAT there).
--! (Not while the boiler is broken: the heating cannot be set then.)
function M:heating(s)
  local hosp, bot = s.hosp, self.bot
  if not hosp.opened or (hosp.heating and hosp.heating.heating_broke) then return end
  if s.heat ~= HEAT_LEVEL then
    self:issue({kind = "set_heat", level = s.heat + (s.heat > HEAT_LEVEL and -1 or 1)})
    return
  end
  -- (Selling a hot corridor radiator: only when its people let it furnish
  -- the corridors, Argus, 2026-12-16.)
  if not bot:mayDo("corridor") then return end
  if s.day < (self.cool_check or 0) or #s.hot_spots < HOT_PATIENTS then return end
  self.cool_check = s.day + 7
  local best, best_n
  for _, r in ipairs(s.radiators or {}) do
    local n = 0
    for _, t in ipairs(s.hot_spots) do
      if math.abs(t[1] - r.x) <= HOT_R and math.abs(t[2] - r.y) <= HOT_R then n = n + 1 end
    end
    if n >= HOT_PATIENTS and (not best or n > best_n) then
      local heat = bot.temperatureAround and bot:temperatureAround(r.x, r.y, 2)
      if heat and heat > HOT_HEAT then best, best_n = r, n end
    end
  end
  if best and self:issue({kind = "sell_object", object = best.e.mp_id}) then
    self:note(fmt("day %d: sold the radiator at %d,%d: %d patients hot near it", s.day, best.x, best.y,
        best_n))
  end
end

-- The loan in a hospital a person plays too (Argus and Jan, 2026-11-21): in
-- a month's last days, once, with more than ASSIST_LOAN_ABOVE in the bank,
-- what leaves at least ASSIST_LOAN_KEEP is paid back.
local ASSIST_LOAN_ABOVE, ASSIST_LOAN_KEEP, ASSIST_LOAN_DAYS = 10000, 5000, 3

--! An assistant repays the loan at the end of a month (M:daily, when its
--! people let it: Bot:mayDo "loan").
function M:assistantLoan(s)
  if s.loan <= 0 or s.balance <= ASSIST_LOAN_ABOVE then return end
  local date = self.bot.world:date()
  if date:dayOfMonth() <= date:lastDayOfMonth() - ASSIST_LOAN_DAYS then return end
  local month = date:monthOfGame()
  if self.loan_repaid_month == month then return end
  -- (In steps of $5000, like the bank manager: Argus, 2026-11-24, owed $9,000.)
  local amount = math.min(s.loan, math.floor((s.balance - ASSIST_LOAN_KEEP) / 5000) * 5000)
  if amount > 0 and self:issue({kind = "loan", amount = -amount}) then
    self.loan_repaid_month = month
    self:noteSpent("loan", amount)
    self:note(fmt("day %d: repaid $%d of the loan ($%d left), the month's end", s.day, amount,
        s.loan - amount))
  end
end

--! The month in one line for the log: why patients left, which diseases
--! it lost most, specialists.
function M:monthLine(s)
  local left = {}
  for k, v in pairs(self.left) do left[#left + 1] = k .. "=" .. v end
  table.sort(left)
  local lost = {}
  for d, n in pairs(self.lost) do lost[#lost + 1] = {d, n} end
  table.sort(lost, function(a, b) return a[2] > b[2] end)
  local top = {}
  for i = 1, math.min(5, #lost) do top[#top + 1] = lost[i][1] .. "=" .. lost[i][2] end
  local hosp = s.hosp
  local queues = {}
  for id, n in pairs(s.rooms) do queues[#queues + 1] = fmt("%s:%d/%d", id, s.queue[id] or 0, n) end
  table.sort(queues)
  local staff, n = {}, 0
  for c, k in pairs(s.staff) do staff[#staff + 1] = c .. "=" .. k; n = n + k end
  table.sort(staff)
  local juniors = #self:doctorsWhere(function(p) return self.bot.flag(p, "is_junior") end)
  local consultants = #self:doctorsWhere(function(p) return self.bot.flag(p, "is_consultant") end)
  local goals = {}
  for name, g in pairs(s.goals or {}) do
    goals[#goals + 1] = fmt("%s %d/%d", name, math.floor(g.now), g.want)
  end
  table.sort(goals)
  -- (Its floor, Bot:floorReport: in how many parts, with and without its
  -- corridor objects, and what must be reached.)
  local ok, floor_text = pcall(self.bot.floorReport, self.bot)
  if not ok then floor_text = "?" end
  return fmt("month %d: left %s; lost most: %s; in hospital %d; queues %s, reception %d; psychiatrists %d,"
      .. " surgeons %d; prices %d%%; reputation %d, $%d; loan $%d; staff %d (%s), juniors %d, consultants %d;"
      .. " staff happy %d%%, tired %d%%; patients happy %d%%, thirsty %d%% (%d with no drinks machine near);"
      .. " land %d%% full; goals %s; floor %s", s.month,
      table.concat(left, " "), table.concat(top, " "),
      s.patients, table.concat(queues, " "), s.reception_queue, hosp:countStaffOfCategory("Psychiatrist"),
      hosp:countStaffOfCategory("Surgeon"), 100, s.reputation, math.floor(s.balance),
      math.floor(s.loan or 0), n, table.concat(staff, ","), juniors, consultants, math.floor(s.staff_happy * 100 + 0.5),
      math.floor(s.fatigue * 100 + 0.5), math.floor((s.happiness or 0) * 100 + 0.5),
      math.floor((s.thirst or 0) * 100 + 0.5), #(s.dry or {}),
      math.floor(self:landFill(s) * 100 + 0.5), #goals > 0 and table.concat(goals, " ") or "none", floor_text)
end

--! Once a month: prices, repaying the loan, research.
function M:monthly(s)
  local hosp = s.hosp
  self.log(self:monthLine(s))
  -- Prices: a bot never changes them (Argus, 2026-11-07: its patients
  -- walked out over prices, and that is the person's business, not a
  -- computer player's). It sets back to normal what an older bot changed
  -- (a game continued from a save), once.
  if not self.prices_normal then
    self.prices_normal = true
    local changed = false
    for id, entry in pairs(hosp.disease_casebook) do
      if entry.price and entry.discovered ~= false and not entry.pseudo and math.floor(entry.price * 100 + 0.5) ~= 100 then
        changed = self:issue({kind = "set_price", disease = id, percent = 100}) or changed
      end
    end
    if changed then self:note(fmt("day %d: prices back to 100%%", s.day)) end
  end
  -- Loan: repay it once the money flows in again (the balance up since a
  -- month ago), keeping $12,000; or what it can spare above $25,000.
  local flowing = self.last_balance and s.balance > self.last_balance
  self.last_balance = s.balance
  -- (Not in a hospital a person plays too: M:assistantLoan.)
  if s.loan > 0 and (s.balance > 25000 or (flowing and s.balance > 17000)) and #self.bot:hospitalMates() == 0 then
    local keep = s.balance > 25000 and 20000 or 12000
    local amount = math.min(s.loan, math.floor((s.balance - keep) / 5000) * 5000)
    if amount > 0 and self:issue({kind = "loan", amount = -amount}) then
      self:noteSpent("loan", amount)
      self:note(fmt("day %d: repaid $%d of the loan ($%d left)", s.day, amount, s.loan - amount))
    end
  end
  -- Research: aim it at the disease whose treatment room it lacks most
  -- (unless its people switched research off).
  if s.rooms.research and self.bot:mayDo("research") then
    local best, best_v
    -- (SPECIALISTS: only the rooms of its role; a team mate sends the rest.)
    local specialists = corsixth.require("mp_specialists")
    for room_id, v in pairs(self.demand) do
      if not self:available(room_id) and (not best_v or v > best_v) and
          not specialists.othersRoom(hosp, room_id) and not M.triageForbidden(hosp, room_id) then
        best, best_v = room_id, v
      end
    end
    -- (Not a room this level does not have at all: canConcentrateResearch
    -- fails on it.)
    if best and best_v > 1 and best ~= self.research_room and hosp.world.available_rooms[best] then
      -- (A diagnosis room's machine is researched as its "diag_" entry.)
      local diag = "diag_" .. best
      if hosp.disease_casebook[diag] and hosp:canConcentrateResearch(diag) then
        if self:issue({kind = "concentrate_research", disease = diag}) then
          self.research_room = best
          self:note(fmt("day %d: research on %s (for a %s)", s.day, diag, best))
        end
      end
      for id, entry in pairs(best ~= self.research_room and hosp.disease_casebook or {}) do
        local d = entry.disease
        local rooms = d and d.treatment_rooms
        if rooms and rooms[#rooms] == best and hosp:canConcentrateResearch(id) then
          if self:issue({kind = "concentrate_research", disease = id}) then
            self.research_room = best
            self:note(fmt("day %d: research on %s (for a %s)", s.day, id, best))
          end
          break
        end
      end
    end
  end
end

--! Answer the faxes a player answers: a patient it cannot help yet, a VIP,
--! an epidemic. (Offers and emergencies: bot.lua.)
function M:answerFaxes(s)
  local world, hosp = self.bot.world, s.hosp
  local panel = world.ui and world.ui.bottom_panel
  if not panel then return end
  for _, icon in ipairs(panel:allMessageIcons()) do
    local msg = type(icon.message) == "table" and icon.message
    local choices = msg and msg.choices
    if choices and icon.hospital == hosp and icon.mp_id and not self.answered[icon.mp_id] and not msg.mp_offer and
        icon.type ~= "emergency" then
      local index = {}
      for i, c in ipairs(choices) do
        if c.enabled ~= false then index[c.choice] = i end
      end
      local pick, why, refer_to
      local diagnosis = false
      for _, c in ipairs(choices) do
        if c.choice == "guess_cure" then diagnosis = true end
      end
      if diagnosis then
        -- A patient who has been to every diagnosis room it has and is
        -- still not sure: a guess (a waiting patient stands in the corridor
        -- for two months, then leaves or dies), or a diagnosis room more.
        local patient = icon.owner
        local missing = false
        for _, r in ipairs(patient and patient.disease and patient.disease.diagnosis_rooms or {}) do
          if not s.rooms[r] and self:available(r) then
            missing = true
            self.demand[r] = (self.demand[r] or 0) + 1
          elseif not s.rooms[r] and hosp.room_discoveries[r] and not SKIP_ROOMS[r] and
              not M.triageForbidden(hosp, r) then
            -- (Not discovered yet: research to ask for, M:askForNeeds.)
            self.research_need[r] = s.day
          end
        end
        -- (A diagnosis room it can build beats a guess: a guessed cure
        -- kills more often.)
        if missing and s.balance > 15000 and index.wait then
          pick, why = index.wait, "building a diagnosis room"
        elseif index.guess_cure then
          pick, why = index.guess_cure, "a good guess"
        else
          pick, why = index.send_home, "cannot diagnose it"
        end
      elseif index.send_home or index.wait then
        -- A patient whose room it does not have (or cannot diagnose).
        local patient = icon.owner
        local rooms = patient and patient.disease and patient.disease.treatment_rooms or {}
        local missing, buildable = false, true
        for _, r in ipairs(rooms) do
          if not s.rooms[r] then missing = true end
        end
        -- A team mate whose hospital has the rooms gets the patient first
        -- (M:referTarget: one referral in REFER_GAP_DAYS, the allies in turn,
        -- none to one who said no); else it waits while the room is built,
        -- or goes home.
        local mate, mate_index, soon
        if missing then mate, mate_index, soon = self:referTarget(patient, rooms, s.day) end
        for _, r in ipairs(soon and {} or rooms) do
          if not s.rooms[r] then
            self.demand[r] = (self.demand[r] or 0) + 2
            if not self:available(r) then
              buildable = false
              if hosp.room_discoveries[r] and not M.triageForbidden(hosp, r) then self.research_need[r] = s.day end
            end
          end
        end
        -- (Never "research": that is an autopsy, and it costs the hospital
        -- a lot of reputation when it comes out.)
        if soon then
          -- (SPECIALISTS: the fax stays open for the day or two until the
          -- next referral; the patient was sent home. 2027-01-02.)
          pick = nil
        elseif not missing then
          pick, why = index.wait, "the room is there"
        elseif mate and index.wait then
          pick, why = index.wait, "referred to " .. tostring(mate.name)
          refer_to = mate_index
          self.referred_day[mate_index] = s.day
          self.last_referral = s.day
          if patient and patient.mp_id then
            self.referrals[patient.mp_id] = {to = mate_index, day = s.day, patient = patient}
          end
        elseif buildable and s.balance > 15000 then
          pick, why = index.wait, "building the room"
        else
          pick, why = index.send_home, "no room for it"
        end
      elseif index.accept_vip or index.refuse_vip then
        local good = s.reputation >= 450 and s.room_count >= 5 and s.litter < 10
        pick, why = good and index.accept_vip or index.refuse_vip, good and "a good day for a VIP" or "not ready"
      elseif index.declare_epidemic then
        pick, why = index.declare_epidemic, "safer"
      end
      if pick then
        self.answered[icon.mp_id] = true
        local id = icon.mp_id
        local choice_name = choices[pick].choice
        local patient_id = refer_to and icon.owner and icon.owner.mp_id
        self.bot:say(nil, 2 + self.rand() * 4, nil, function()
          -- (A referral as a person makes it: the offer, then "wait" so the
          -- patient stays until the team mate answers, UIMultiplayerChooseHospital.)
          if patient_id then self:issue({kind = "offer_patient", to = refer_to, patient = patient_id}) end
          self:issue({kind = "fax_choice", msg = id, choice = pick})
        end)
        self:note(fmt("day %d: fax #%d (%s): %s, %s", s.day, id, tostring(icon.type), choice_name, why))
      end
    end
  end
end

--! What raises each of the level's goals (Jan: a bot should know them and
--! work towards them; Bertie won by his value only by the way). Keys are a
--! project key or its kind ("room", "buy", "hire").
-- How far a goal must be (its share of the way) before the bot works at it.
local GOAL_REACH = 0.7
local GOAL_LEVERS = {
  -- (The value is land, rooms and what is in them: cash does not count.)
  value = {["buy:land"] = 8, room = 3, buy = 1},
  num_cured = {room = 2, hire = 2},
  percentage_cured = {room = 2, hire = 2},
  reputation = {["room:toilets"] = 3, ["room:staff_room"] = 2, ["buy:plant"] = 2, ["buy:bench"] = 2,
      ["buy:radiator"] = 2, ["buy:bin"] = 2, ["hire:Handyman"] = 2},
  patient_happiness = {["room:toilets"] = 3, ["buy:bench"] = 3, ["buy:plant"] = 2, ["buy:radiator"] = 2,
      ["buy:drinks_machine"] = 1, ["buy:bin"] = 1},
  staff_happiness = {["room:staff_room"] = 5, ["buy:plant"] = 1, ["buy:radiator"] = 1},
}

--! Extra score for a project from the goals not met yet but within reach
--! (GOAL_REACH of the way there): more the nearer, double when it is the
--! last one. Early on every goal is far and nothing changes: the hospital
--! is built as usual first (with pushes from the start, a bot bought land
--! before anything else and had no money for tricks or auctions). A money
--! goal within reach, with at most one other left, makes spending wait (not
--! what is urgent: repairs, a loan for those).
function M:goalBonus(key, s)
  local left = s.goals_left or 0
  if left == 0 then return 0 end
  local kind = key:match("^(%a+):")
  local push = left == 1 and 2 or 1
  local bonus = 0
  for name, p in pairs(s.goal_progress) do
    local levers = p < 1 and p >= GOAL_REACH and GOAL_LEVERS[name]
    local b = levers and (levers[key] or levers[kind])
    if b then bonus = bonus + b * p * push end
  end
  local money = s.goal_progress.balance
  if money and money < 1 and money >= GOAL_REACH and left <= 2 and
      (kind == "room" or kind == "buy" or kind == "edit") then
    bonus = bonus - 4 * push * money
  end
  return bonus
end

--! Once a day: the rooms in use (a patient inside; staff in a staff-only
--! room). A room first seen today counts as used today.
function M:noteRoomUse(s)
  local world = self.bot.world
  self.room_visits = self.room_visits or {}
  for _, rm in pairs(world.rooms) do
    if rm.hospital == s.hosp and rm.is_active then
      local used = not self.room_used[rm.id]
      for h in pairs(rm.humanoids or {}) do
        if class.is(h, Patient) or (STAFF_ROOMS[rm.room_info.id] and class.is(h, Staff)) then used = true end
      end
      -- A visit since the last look counts too, however short (the door
      -- counts everybody who went in: Room:commandEnteringPatient), and so
      -- do patients queueing for it or on their way. (A look once a day
      -- missed nearly every visit to the toilets: Bot Bertie took his
      -- toilets, an operating theatre, a ward and a general diagnosis room
      -- down as unused, then found no space for a theatre; 2026-11-14.)
      local q = rm.door and rm.door.queue
      if q then
        local count = q.visitor_count or 0
        local seen = self.room_visits[rm.id]
        if seen and count > seen then used = true end
        self.room_visits[rm.id] = count
        if (q.reportedSize and q:reportedSize() or 0) > 0 or (q.expected_count or 0) > 0 then used = true end
      end
      if used then self.room_used[rm.id] = s.day end
    end
  end
end

--! A room of its own nobody has used for `days` game days (VACANT_DAYS by
--! default): the one empty longest, or with `cheapest` the one that costs
--! least (the least value lost); nil if none.
function M:vacantRoom(s, days, cheapest)
  days = days or VACANT_DAYS
  local world = self.bot.world
  local best, best_day, best_cost
  for _, rm in pairs(world.rooms) do
    local day = self.room_used[rm.id]
    if rm.hospital == s.hosp and rm.built and rm.is_active and not rm.crashed and day and
        not KEEP_ROOMS[rm.room_info.id] and s.day - day >= days then
      local cost = cheapest and self.bot:roomCost(rm.room_info) or 0
      if not best or cost < best_cost or
          (cost == best_cost and (day < best_day or (day == best_day and rm.id < best.id))) then
        best, best_day, best_cost = rm, day, cost
      end
    end
  end
  return best
end

--! No room to grow: something it wanted found no floor in the last 30 days
--! (M:doProject), and no plot is left that it may buy and pay for, with a
--! loan if need be.
function M:outOfSpace(s)
  local cramped = false
  for _, day in pairs(self.no_space) do
    if s.day - day <= 30 then cramped = true end
  end
  if not cramped then return false end
  local _, price = self.bot:cheapestPlot()
  return not price or s.balance + math.max(0, s.max_loan - s.loan) - price < RESERVE
end

--! A team mate's hospital to refer a patient to: one that has every room in
--! `rooms`, is still in the race and had no referral from this hospital in
--! the last REFER_GAP_DAYS game days (SPECIALISTS: fewer). Its index, or nil.
--!return the hospital and its index; or nil, nil and true: soon (SPECIALISTS:
--! it has an ally for the patient, only the last referral was too recent)
function M:referTarget(patient, rooms, day)
  local world = self.bot.world
  local mine = world.ui.hospital
  if not (patient and patient.mp_id and MultiplayerSession.referable(patient)) then return nil end
  local roles = M.hasRole(world, mine)
  local gap = roles and REFER_GAP_SPECIALISTS or REFER_GAP_DAYS
  local recent = self.last_referral ~= nil and day - self.last_referral < gap
  if recent and not roles then return nil end
  local function refused(i)
    local since = self.refer_refused[i]
    return since ~= nil and not (roles and day - since >= REFER_AGAIN_SPECIALISTS)
  end
  local n = world.mp_coop and world.mp_coop.players or 0
  local best, best_i
  for i = 1, n do
    local h = world.hospitals[i]
    -- (Allies only: in a race everyone for themselves the rivals may trade,
    -- but a bot does not hand its patients to them. Not one who said no.)
    if h and h ~= mine and not h.mp_place and world:mpMayTrade(mine, h) and not world:mpRivals(mine, h) and
        not refused(i) then
      local has = true
      for _, r in ipairs(rooms) do
        if h:countRoomOfType(r, 1) == 0 then has = false break end
      end
      -- (The ally it referred to longest ago, or never: the allies in turn.)
      if has and (not best or (self.referred_day[i] or -1) < (self.referred_day[best_i] or -1)) then
        best, best_i = h, i
      end
    end
  end
  if recent then return nil, nil, best ~= nil end
  return best, best_i
end

--! Its referrals answered: once the offer is closed, a patient still in its
--! hospital was refused (or the fax was left unanswered), and that ally is
--! not asked again (SPECIALISTS: for a month); one who walked over was
--! taken. (Every game day.)
function M:checkReferrals(s)
  for id, r in pairs(self.referrals) do
    local p = r.patient
    if p.mp_offer then
      r.seen = true
    elseif not r.seen and s.day - r.day > 10 then
      self.referrals[id] = nil -- (the offer never opened: refused by the game)
    elseif r.seen then
      self.referrals[id] = nil
      -- (On the way is a yes: the ally accepted that day, and until the
      -- patient arrives it is still this hospital's. 2027-01-02.)
      if p.hospital == s.hosp and not p.mp_in_transit and not p.going_home and p.tile_x then
        self.refer_refused[r.to] = s.day
        local h = self.bot.world.hospitals[r.to]
        self:note(fmt("day %d: %s said no to a referred patient: no more referrals there%s", s.day,
            tostring(h and h.name), M.hasRole(self.bot.world, s.hosp) and " for a month" or ""))
      end
    end
  end
end

--! A race: throw out evil handymen once noticed, shoot attack rats, pick up
--! and throw on litter bombs. Not in a hospital it shares with a person who
--! is in the game, also while they give no orders for a while: the tricks are
--! theirs to deal with (Jan, 2026-11-21: Argus's assistant threw out two
--! evil handymen by itself). Once they have left the game it defends again.
function M:defend(s)
  if self.bot.hospitalMates and #self.bot:hospitalMates() > 0 then return end
  for _, e in ipairs(s.saboteurs) do
    local id = e.mp_id
    if id then
      self.noticed[id] = self.noticed[id] or (s.day + self.rand(NOTICE_DAYS[1], NOTICE_DAYS[2]))
      if s.day >= self.noticed[id] and not self.noticed[-id] then
        self.noticed[-id] = true
        self:issue({kind = "fire_staff", staff = id})
        self:note(fmt("day %d: threw out an evil handyman", s.day))
        -- (Throwing him out tells who sent him, as it tells a person.)
        local owner = e.mp_saboteur and e.mp_saboteur.owner
        if self.bot.fiery then self.bot:tellRival("handyman", owner) end
      end
    end
  end
  -- Rats: noticed after a while, then a few a day, like clicks (those out of
  -- their holes); a word once they are all gone. (Counted by the game: on a
  -- day when all are in their holes they are still there.)
  local count = self.sabotage and self.sabotage.countRats and self.sabotage.countRats(self.bot.world, s.hosp)
  if (count or #s.rats) > 0 then
    self.rats_from = self.rats_from or (s.day + self.rand(NOTICE_DAYS[1], NOTICE_DAYS[2]))
    if s.day >= self.rats_from then
      if not self.rats_shooting then
        self.rats_shooting = true
        self:note(fmt("day %d: shooting %d rats", s.day, #s.rats))
      end
      for i = 1, math.min(#s.rats, 4) do
        local rat = s.rats[i]
        if rat.mp_id then self:issue({kind = "shoot_rat", rat = rat.mp_id}) end
      end
    end
  elseif self.rats_from then
    if self.rats_shooting and self.bot.fiery then self.bot:tellRival("rats") end
    self.rats_from, self.rats_shooting = nil, nil
  end
  self:defendBombs(s)
end

--! Litter bombs: one on its floor is found after a while (BOMB_NOTICE_DAYS)
--! and picked up; one it holds is thrown on the next day, at the rival
--! closest to winning (else any rival still in the race).
function M:defendBombs(s)
  local sab = self.sabotage
  if not (sab and sab.heldBomb) then return end
  -- (A bot sharing a person's hospital leaves the bombs to the person while
  -- they are in the game, also while they give no orders for a while: Jan,
  -- 2026-11-14, the bomb window flashed up on his screen each time the bot
  -- picked one up to throw it on; 2026-11-21, it still did once he counted
  -- as away. Once the person has left the game it defends as before.)
  if self.bot.hospitalMates and #self.bot:hospitalMates() > 0 then return end
  local world = self.bot.world
  local held = sab.heldBomb(world, s.hosp)
  if held then
    local target = self:trickTarget()
    if not target then
      for _, h in ipairs(world.hospitals) do
        if world:mpRivals(s.hosp, h) and not h.mp_place and h.opened then
          target = h
          break
        end
      end
    end
    local x, y
    if target then x, y = self.bot:bombSpot(target) end
    if x and self:issue({kind = "litter_bomb_throw", bomb = held.mp_id, x = x, y = y}) then
      self:note(fmt("day %d: threw the litter bomb on at hospital %d", s.day, world:getHospitalIndex(target)))
    end
    return
  end
  self.bombs_seen = self.bombs_seen or {}
  for _, e in ipairs(world.entities) do
    local b = e.mp_bomb
    if b and not b.gone and e.tile_x and e.hospital == s.hosp and e.mp_id then
      -- (The same bomb thrown back later is found anew.)
      local key = e.mp_id .. ":" .. tostring(b.throws)
      if not self.bombs_seen[key] then
        local r = BOMB_NOTICE_DAYS[self.bot.skill] or BOMB_NOTICE_DAYS.normal
        self.bombs_seen[key] = s.day + self.rand(r[1], r[2])
      end
      if s.day >= self.bombs_seen[key] and (b.fuse or 0) >= BOMB_LEAVE_HOURS then
        if self:issue({kind = "litter_bomb_pick", bomb = e.mp_id}) then
          self:note(fmt("day %d: picked up a litter bomb", s.day))
        end
        return
      end
    end
  end
end

-- The text of a game string (translatable strings are wrapped objects).
local function plain(text)
  if type(text) ~= "userdata" then return tostring(text) end
  return (require("TH").stringProxy._unwrap(text))
end

--! Does `text` read as the game string `format` (its %s and %d any text)?
local function says(format, text)
  if not format then return false end
  local pattern = plain(format):gsub("%%[sd]", ""):gsub("[%%%^%$%(%)%.%[%]%*%+%-%?]", "%%%0")
  pattern = "^" .. pattern:gsub("", ".-") .. "$"
  return plain(text):find(pattern) ~= nil
end

--! The adviser told the bot's player something: dirty tricks it can see
--! (a broken boiler, a smear campaign, a spy) get a word to the rivals. (An
--! epidemic or an emergency sent by a rival looks like any other; evil
--! handymen and rats are found in the hospital itself, M:defend.)
function M:notice(text)
  local S = _S.multiplayer_window
  local kind
  if says(S.sabotage_boiler_notice, text) then
    kind = "boiler"
  elseif says(S.sabotage_smear_notice, text) then
    kind = "smear"
  elseif says(S.sabotage_espionage_notice, text) or says(S.sabotage_espionage_notice_3, text) then
    kind = "espionage"
  end
  if not kind then return end
  local day = self.bot:gameDay()
  self.tricks[kind] = day
  self:note(fmt("day %d: dirty trick noticed: %s", day, kind))
  if self.bot.fiery then self.bot:tellRival(kind) end
end

--! Why the bot should not spend `cost` on a dirty trick now (nil: it may;
--! Jan, 2026-11-14): it owes the bank, or one of the things it needs most
--! (its urgent projects, the basics of the hospital) would then be short of
--! money.
function M:trickMoney(cost)
  local s = self.state
  if not s then return nil end
  local hosp = s.hosp
  if (hosp.loan or 0) > 0 then return "it owes the bank" end
  local left = (hosp.balance or 0) - cost
  if left < 2 * RESERVE then return "not enough money" end
  local ok, list = pcall(self.projects, self, s)
  if not ok then return nil end
  for i = 1, math.min(#list, 4) do
    local p = list[i]
    if p.cost > 0 and (p.basic or p.score >= URGENT) and left - p.cost < RESERVE then
      return "it needs the money for " .. p.key
    end
  end
end

--! The rival to play a dirty trick on: the one closest to winning (its
--! reputation and money), a person rather than a bot.
function M:trickTarget()
  local bot, world = self.bot, self.bot.world
  local mine = world.ui.hospital
  local best, best_score, best_name
  for index, hospital in ipairs(world.hospitals) do
    local peer, name, is_bot = bot:playerOfHospital(index)
    -- (Not a hospital that is closed or has nobody working in it: no
    -- patients to lose, money wasted.)
    if peer and world:mpRivals(mine, hospital) and not hospital.mp_place and hospital.opened and
        #hospital.staff > 0 then
      local score = (hospital.reputation or 0) + (hospital.balance or 0) / 500 + (is_bot and -200 or 0)
      if not best or score > best_score then best, best_score, best_name = hospital, score, name end
    end
  end
  return best, best_name
end

--! Which trick hurts this rival most: machines to wear down, a staffed
--! desk for an epidemic or emergency, else rats.
function M:trickKind(target)
  local world = self.bot.world
  local machines = 0
  for _, e in ipairs(world.entities) do
    if class.is(e, Machine) and e.hospital == target then machines = machines + 1 end
  end
  local kinds = {}
  if machines >= 3 then kinds[#kinds + 1] = "handyman" end
  if target:hasReceptionDesk(true) then kinds[#kinds + 1] = self.rand() < 0.5 and "epidemic" or "emergency" end
  -- (Litter bombs twice: cheap, and only a mess; Jan wants them seen often.)
  if target:hasReceptionDesk(true) then
    kinds[#kinds + 1] = "litter_bomb"
    kinds[#kinds + 1] = "litter_bomb"
  end
  kinds[#kinds + 1] = "rats"
  return kinds
end

--------------------------------------------------------------------------------
-- The model's plan (through the server) and the report for it
--------------------------------------------------------------------------------

--! The hospital in a few lines, for the language model.
function M:report()
  local s = self.state
  if not s then return nil end
  local lines = {}
  local function add(pattern, ...) lines[#lines + 1] = fmt(pattern, ...) end
  add("Month %d of the game, day %d. Mode: %s.", s.month, s.day, self.bot.mode)
  add("Money $%d, loan $%d (up to $%d), reputation %d, patients in the hospital %d, open: %s. Rooms take %d%% of its floor.",
      math.floor(s.balance), s.loan, s.max_loan, s.reputation, s.patients, tostring(s.hosp.opened or false),
      math.floor(self:landFill(s) * 100 + 0.5))
  local problems = self:problems(s)
  if #problems > 0 then
    add("PROBLEMS TO FIX FIRST (found from its numbers):")
    for _, p in ipairs(problems) do add("- %s", p) end
  end
  local goals = {}
  for name, g in pairs(s.goals) do goals[#goals + 1] = fmt("%s %d of %d", name, math.floor(g.now), g.want) end
  table.sort(goals)
  add("Goals to win the level: %s.", #goals > 0 and table.concat(goals, ", ") or "none")
  local rooms = {}
  for id, n in pairs(s.rooms) do
    rooms[#rooms + 1] = fmt("%s x%d (queue %d%s)", id, n, s.queue[id] or 0, s.unstaffed[id] and ", unstaffed" or "")
  end
  table.sort(rooms)
  add("Rooms: %s.", #rooms > 0 and table.concat(rooms, "; ") or "none")
  local needed = {}
  for id, v in pairs(self.demand) do
    if v >= 0.5 then needed[#needed + 1] = fmt("%s (%.1f%s)", id, v, self:available(id) and "" or ", not researched") end
  end
  table.sort(needed)
  add("Rooms patients needed lately but it does not have: %s.", #needed > 0 and table.concat(needed, ", ") or "none")
  local staff = {}
  for c, n in pairs(s.staff) do staff[#staff + 1] = c .. " " .. n end
  table.sort(staff)
  add("Staff: %s; tiredness %.0f%%, staff happiness %.0f%%.", table.concat(staff, ", "), s.fatigue * 100, s.staff_happy * 100)
  local machines = {}
  for _, m in ipairs(s.machines) do
    machines[#machines + 1] = fmt("%s strength %d of %d, %d uses left", m.room, m.strength, m.new, m.left)
  end
  table.sort(machines)
  add("Reception: %d desks (%d staffed), queue %d. Litter %d. Machines: %s.", s.desks, s.staffed_desks,
      s.reception_queue, s.litter, #machines > 0 and table.concat(machines, "; ") or "none")
  add("Patients: thirst %.0f%%, warmth %.0f%% (%d cold, %d hot), toilet need %.0f%%, happiness %.0f%%. Heating %d/10.",
      s.thirst * 100, s.warmth * 100, s.cold, s.hot, s.toilet * 100, s.happiness * 100, s.heat)
  if self.bot.fiery then
    local rivals = {}
    local world = self.bot.world
    for index, h in ipairs(world.hospitals) do
      local _, name = self.bot:playerOfHospital(index)
      if name and world:mpRivals(s.hosp, h) then
        rivals[#rivals + 1] = fmt("%s: reputation %d, money $%d%s", name, h.reputation or 0,
            math.floor(h.balance or 0), h.mp_place and (", placed " .. h.mp_place) or "")
      end
    end
    add("Rivals: %s. Evil handymen in its hospital: %d, attack rats: %d.", table.concat(rivals, "; "),
        #s.saboteurs, #s.rats)
  end
  local left = {}
  for k, v in pairs(self.left) do left[#left + 1] = k .. " " .. v end
  table.sort(left)
  local lost = {}
  for d, n in pairs(self.lost) do lost[#lost + 1] = fmt("%s %d", d, n) end
  table.sort(lost)
  add("Patients so far: %s. Left uncured, by disease: %s.", #left > 0 and table.concat(left, ", ") or "none",
      #lost > 0 and table.concat(lost, ", ") or "none")
  if #self.history > 0 then add("Recently: %s.", table.concat(self.history, "; ")) end
  return table.concat(lines, "\n")
end

--! What is going wrong, as a good player would see it, each with the
--! project that fixes it (for the top of the model's report).
function M:problems(s)
  local out = {}
  local function add(pattern, ...) out[#out + 1] = fmt(pattern, ...) end
  local hosp = s.hosp
  local e = s.emergency
  if e then
    local need = {}
    for id in pairs(e.rooms) do need[#need + 1] = id .. (s.rooms[id] and "" or " (MISSING: room:" .. id .. ")") end
    table.sort(need)
    add("EMERGENCY: %d %s patients by helicopter, %d cured, %d dead so far%s. They need: %s."
        .. " Every one of those rooms must work, with all its staff, before anything else.",
        e.victims, e.disease, e.cured, e.killed, e.days and fmt(", %d days left", e.days) or "",
        table.concat(need, ", "))
  end
  for _, sh in ipairs(s.short or {}) do
    local state = sh.built and "cannot work" or "will not work"
    if self.bot:canHire(sh.cat) then
      add("The %s %s%s: it needs %d %s, the hospital has %d. Hire one now: hire:%s.", sh.room, state,
          sh.emergency and " (the EMERGENCY needs it)" or "", sh.need, sh.cat, sh.have, sh.cat)
    else
      add("The %s %s%s: it needs %d %s, the hospital has %d, and none is on the hiring list now"
          .. " (wait for one, or train a doctor in the training room).", sh.room, state,
          sh.emergency and " (the EMERGENCY needs it)" or "", sh.need, sh.cat, sh.have)
    end
  end
  for _, r in ipairs(s.crashed) do
    local id = r.room_info.id
    local progress = hosp.research.research_progress[r.room_info]
    add("The %s was destroyed by an exploding machine: no patient can use it and it still takes up the floor."
        .. " Repair it: repair:%s ($%d).", id, id, progress and progress.build_cost or 0)
  end
  for _, m in ipairs(s.machines) do
    if m.new > m.strength + 1 and m.strength <= math.max(3, math.floor(m.new / 2)) then
      add("The machine in the %s is worn down (strength %d, a new one has %d) and will soon explode: replace:%s ($%d).",
          m.room, m.strength, m.new, m.room, m.cost)
    end
  end
  local blocked = {}
  for key, day in pairs(self.no_space) do
    if s.day - day <= 30 then blocked[#blocked + 1] = key end
  end
  table.sort(blocked)
  if #blocked > 0 and self:landWanted(s) then
    local _, price = self.bot:cheapestPlot()
    if price then
      add("No floor space left: it could not build %s. Buy land first: buy:land ($%d; a loan pays for it if needed).",
          table.concat(blocked, ", "), price)
    else
      add("No floor space left (and no land to buy): it could not build %s.", table.concat(blocked, ", "))
    end
  end
  for id, n in pairs(s.rooms) do
    local per = s.queue[id] / n
    if per > 2 * BUSY_QUEUE then
      add("Long queue at the %s: %d patients for %d room(s)%s. Another room:%s or more staff for it.", id,
          s.queue[id], n, s.unstaffed[id] and ", one without its staff" or "", id)
    end
  end
  if s.balance < 2 * RESERVE and s.loan < s.max_loan then
    add("Money is short ($%d); a loan of up to $%d more is possible.", math.floor(s.balance), s.max_loan - s.loan)
  end
  if s.reputation < 300 then
    add("Reputation is low (%d): cure patients (enough rooms and staff, short queues), lower prices.", s.reputation)
  end
  return out
end

--! The menu for a plan: every project (M.menu) and, for its rooms now, a
--! repair or a new machine.
function M:planMenu()
  local items = M.menu()
  local s = self.state
  if not s then return items end
  -- Land only once it has found no floor for a room (the model liked to buy
  -- it from the first day).
  if self:landWanted(s) then items[#items + 1] = "buy:land" end
  local seen = {}
  for _, r in ipairs(s.crashed) do
    local key = "repair:" .. r.room_info.id
    if not seen[key] then seen[key] = true items[#items + 1] = key end
  end
  for _, m in ipairs(s.machines) do
    local key = "replace:" .. m.room
    if not seen[key] then seen[key] = true items[#items + 1] = key end
  end
  return items
end

--! The projects a plan may name (for the model's menu).
function M.menu()
  local rooms = {}
  local level_config = TheApp.world and TheApp.world.map and TheApp.world.map.level_config
  local pregnancy = level_config and corsixth.require("maternity").isOn(level_config)
  for _, rt in ipairs(TheApp.rooms) do
    if not SKIP_ROOMS[rt.id] and (pregnancy or not rt.only_with_pregnancy) then rooms[#rooms + 1] = "room:" .. rt.id end
  end
  local items = {"hire:Doctor", "hire:Nurse", "hire:Handyman", "hire:Receptionist", "hire:Psychiatrist",
      "hire:Surgeon", "hire:Researcher", "buy:bench", "buy:drinks_machine", "buy:radiator", "buy:plant",
      "buy:bin", "buy:reception_desk", "buy:extinguisher"}
  if pregnancy then items[#items + 1] = "hire:Midwife" end
  for _, r in ipairs(rooms) do items[#items + 1] = r end
  return items
end

--! The projects a team mate may ask for now: rooms it has discovered, and
--! for the rooms it has, an object more (add:<room>:<object>) or the room
--! bigger (bigger:<room>).
function M:wishMenu()
  local items = {}
  -- (TRIAGE: no GP's office in a back hospital, whose patients come
  -- diagnosed. Jan, eu2 2026-12-19: he asked Bot Agnes, a back hospital,
  -- for GP's offices; she said yes and built one in her own hospital.)
  local triage_back = M.triageRooms(self.bot.world, self.bot.world.ui.hospital) ~= nil
  for _, k in ipairs(M.menu()) do
    local room_id = k:match("^room:(.+)$")
    if not room_id or (self:available(room_id) and not (triage_back and room_id == "gp")) then
      items[#items + 1] = k
    end
  end
  -- (A team mate may always ask for land.)
  items[#items + 1] = "buy:land"
  local world = self.bot.world
  local seen = {}
  for _, rm in pairs(world.rooms) do
    local id = rm.room_info.id
    if rm.hospital == world.ui.hospital and rm.is_active and not seen[id] then
      seen[id] = true
      items[#items + 1] = "bigger:" .. id
      items[#items + 1] = "remove:" .. id
      for _, obj in ipairs(rm.room_info.objects_additional or {}) do
        if self.bot:extraAllowed(rm, obj) then items[#items + 1] = "add:" .. id .. ":" .. obj end
      end
    end
  end
  return items
end

--! The first active room of a type in this hospital (the one a team mate
--! means), or nil.
function M:roomOf(id)
  local world = self.bot.world
  local found
  for _, rm in pairs(world.rooms) do
    if rm.hospital == world.ui.hospital and rm.is_active and rm.room_info.id == id and
        (not found or rm.id < found.id) then
      found = rm
    end
  end
  return found
end

--! How many of a project's thing this hospital has: rooms of the type (also
--! ones still being built), staff of the kind, or corridor objects.
--! How many objects of the type a "buy:<object>[@...]" project key buys the
--! hospital has (anywhere on its land, in rooms too).
function M:objectCount(key)
  local id = key:match("^buy:([%w_]+)")
  local world = self.bot.world
  local hosp = world.ui.hospital
  local n = 0
  for _, e in ipairs(world.entities or {}) do
    if e.object_type and e.object_type.id == id and e.tile_x and hosp:isInHospital(e.tile_x, e.tile_y) then n = n + 1 end
  end
  return n
end

function M:howMany(key)
  local world = self.bot.world
  local hosp = world.ui.hospital
  local kind, what = key:match("^(%a+):(.+)$")
  local n = 0
  if kind == "room" then
    for _, r in pairs(world.rooms) do
      if r.hospital == hosp and r.room_info.id == what and not r.crashed then n = n + 1 end
    end
  elseif kind == "hire" then
    n = hosp:countStaffOfCategory(what)
  elseif kind == "add" then
    local room_id, obj = what:match("^([%w_]+):([%w_]+)$")
    for _, rm in pairs(world.rooms) do
      if rm.hospital == hosp and rm.room_info.id == room_id then
        for o in pairs(rm.objects or {}) do
          if o.object_type and o.object_type.id == obj then n = n + 1 end
        end
      end
    end
  elseif kind == "remove" then
    -- (Counted down: one room fewer is one more, so the wish is over.)
    for _, r in pairs(world.rooms) do
      if r.hospital == hosp and r.room_info.id == what and not r.crashed then n = n - 1 end
    end
  elseif kind == "bigger" then
    for _, rm in pairs(world.rooms) do
      if rm.hospital == hosp and rm.room_info.id == what then n = n + rm.width * rm.height end
    end
  elseif kind == "buy" then
    for _, e in ipairs(world.entities) do
      if e.object_type and e.object_type.id == what and e.tile_x and hosp:isInHospital(e.tile_x, e.tile_y) and
          not world:getRoom(e.tile_x, e.tile_y) then
        n = n + 1
      end
    end
  end
  return n
end

--! A team mate asked for this project in the chat: it comes next (for 60
--! game days: a request for every room takes a while; then it lapses, if it could not be done), unless somebody
--! does it first.
function M:wish(key, peer)
  -- A room may come with a place: "room:toilets@near:gp" (next to the GP's
  -- office), "@near:entrance", "@near:reception". Other places are ignored.
  local base, place = key:match("^([^@]+)@near:([%w_]+)$")
  if base then
    key = base
    local known = place == "entrance" or place == "reception"
    for _, rt in ipairs(TheApp.rooms) do known = known or rt.id == place end
    if not known or not key:find("^room:") then place = nil end
  end
  -- A specialist for an ally in another hospital ("Clive, a surgeon for
  -- me"): the bot sends one it can spare, or hires one and sends that
  -- (M:sendAskedStaff). Jan, eu2 2026-12-13: Clive hired six surgeons for
  -- Jan's asks, said "ready" and kept every one.
  local cat = key:match("^hire:(.+)$")
  local bot = self.bot
  local world = bot.world
  local theirs = cat and peer and bot.lobby and bot.lobby.peer_hospital and bot.lobby.peer_hospital[peer]
  local mine = world and world.ui and world.ui.hospital
  if theirs and mine and world.hospitals[theirs] and world.hospitals[theirs] ~= mine then
    self.hire_for = self.hire_for or {}
    self.hire_for[cat] = {index = theirs, peer = peer, until_day = bot:gameDay() + 60}
    self:note(fmt("wish: a %s for hospital %d", cat, theirs))
    if M.spareStaff(world, mine, cat, M.emergencyRooms(world, mine)) > 0 then
      self.next_project = math.min(self.next_project, bot:gameDay())
      return true -- (one it can spare goes; nobody hired for it)
    end
  end
  for _, k in ipairs(self:wishMenu()) do
    if k == key then
      self.wishes[key] = {until_day = self.bot:gameDay() + 60, had = self:howMany(key), peer = peer, near = place}
      self.next_project = math.min(self.next_project, self.bot:gameDay())
      self:note("wish: " .. key .. (place and (" next to the " .. place) or ""))
      return true
    end
  end
  return false
end

--! A wish's project in words ("an inflation room", "a nurse", "a bench").
local function wish_words(key)
  local kind, what = key:match("^(%a+):([^:]+)")
  local function room_name(id)
    -- (The room's short name from its definition: "GP", "X-Ray". The
    -- strings name rooms their own way, rooms_short.gps_office.)
    local rt = rawget(_G, "TheApp") and TheApp.rooms and room_types()[id]
    local name = rt and rt.name and plain(rt.name)
    return (name or (id:gsub("_", " "))) .. " room"
  end
  if kind == "room" then
    return room_name(what)
  elseif kind == "add" then
    -- "add:gp:plant": the plant in the GP room
    local obj = key:match("^add:[^:]+:(.+)$") or "thing"
    return obj:gsub("_", " ") .. " in the " .. room_name(what)
  elseif kind == "bigger" then
    return "bigger " .. room_name(what)
  elseif kind == "remove" then
    return room_name(what)
  elseif kind == "hire" then
    -- ("your surgeon is ready": "your a surgeon" before, eu2 2026-12-13.)
    return what:lower()
  elseif key == "buy:land" then
    return "more land"
  end
  return (what or key):gsub("_", " ")
end

--! A place a room was asked to be built beside, in words.
local function near_words(place)
  if place == "reception" then return "reception desk" end
  if place == "entrance" then return "entrance" end
  return wish_words("room:" .. place)
end

--! Tell whoever wished for a project how it went (done, no space yet, no
--! money yet), so a "certainly!" in the chat is not the last word.
function M:tellWisher(w, kind, key)
  local bot = self.bot
  local peers = w.peer and {w.peer} or bot:hospitalMates()
  for _, peer in ipairs(peers) do
    local name = bot:playerName(peer)
    if name then
      -- (Something put into a room: "the plant in the GP room is in place".)
      local lines = (kind == "wish_done" and key:find("^add:") and self.lines.wish_done_add) or
          (kind == "wish_done" and key:find("^remove:") and self.lines.wish_done_remove) or
          (kind == "wish_done" and w.near_missed and self.lines.wish_done_far) or self.lines[kind]
      local line = self.fill_in(self.pick(lines), {name = name, what = self.ref("wish", key, wish_words(key)),
          near = w.near_missed and self.ref("near", w.near_missed, near_words(w.near_missed)) or ""})
      bot:say(line, self.typing(line), peer)
    end
  end
end

--! A room drawn for a team mate's wish is furnished (`ok`) or was given up
--! (Bot:furnishTick): they hear it now. Given up, the wish stands: the room
--! is tried again once M:failed lets it.
function M:roomFurnished(room_id, ok)
  local key = "room:" .. tostring(room_id)
  local w = self.wish_rooms and self.wish_rooms[key]
  if not w then return end
  self.wish_rooms[key] = nil
  if ok then
    self:tellWisher(w, "wish_done", key)
  else
    self.wishes[key] = w
    self:tellWisher(w, "wish_room_failed", key)
  end
end

--! A team mate keeps this project for themselves (or took back their
--! wish): no wish for it, and the bot leaves it alone for 60 game days.
function M:leaveTo(key)
  self.wishes[key] = nil
  self.hands_off[key] = self.bot:gameDay() + 60
  self:note("left to a team mate: " .. key)
end

--! A plan from the model: {priorities = {{action, weight}}}. Raises those projects' scores until done: a
--! weight of 10 comes before the manager's own ideas (as a team mate's
--! wish), a weight of 3 only tips the balance.
function M:applyPlan(plan)
  if type(plan) ~= "table" then return end
  self.boost = {}
  local valid = {}
  for _, k in ipairs(self:planMenu()) do valid[k] = true end
  local taken = {}
  for i, p in ipairs(type(plan.priorities) == "table" and plan.priorities or {}) do
    if type(p) == "table" and valid[p.action] and i <= 6 then
      local w = math.max(0, math.min(10, tonumber(p.weight) or 3))
      self.boost[p.action] = w * w / 2
      taken[#taken + 1] = p.action
    end
  end
  -- (A plan to revive a failing hospital stays in force for a month, M:rescue.)
  if self.rescue_until and self.bot:gameDay() <= self.rescue_until then
    for key, b in pairs(self.rescue_boost or {}) do self.boost[key] = math.max(self.boost[key] or 0, b) end
  end
  -- (No price: bots keep the normal prices, M:monthly.)
  self:note("plan: " .. table.concat(taken, ", "))
end

--! Its research (discoveries, better drugs and machines) to every ally, a
--! hospital on its side that another player plays, who lacks it: for free,
--! once in SHARE_DAYS per ally (SHARE_MATE_DAYS when it shares a person's
--! hospital), again only when there is something new.
function M:shareResearch(s)
  local bot, world = self.bot, self.bot.world
  local mine = s.hosp
  if not world.mp_coop or not world.mpMayTrade or not MultiplayerSession.shareableResearch then return end
  if world.mp_coop.sharing_off then return end -- (the room's owner switched it off)
  local every = bot:sharesWithPerson() and SHARE_MATE_DAYS or self:knob("share_days", SHARE_DAYS)
  for index, h in ipairs(world.hospitals) do
    local peer = bot:playerOfHospital(index)
    -- (Never to a rival: in a race only to team mates.)
    if h ~= mine and peer and world:mpMayTrade(mine, h) and not world:mpRivals(mine, h) then
      local seen = self.shared[index] or {}
      self.shared[index] = seen
      local items = MultiplayerSession.shareableResearch(mine, h)
      -- (Not what another hospital's open offer brings them already: every
      -- ally shared the same with everybody at once, and all but the first
      -- offer came to nothing. Jan, 2026-12-12.)
      local offered = M.openResearchOffers(world, index)
      local keys, new = {}, false
      for _, item in ipairs(items) do
        if not offered[item.key] then
          keys[#keys + 1] = item.key
          if not seen[item.key] then new = true end
        end
      end
      if new and s.day - (seen.offered or -999) >= every and
          self:issue({kind = "offer_research", to = index, items = table.concat(keys, ";"), price = 0}) then
        seen.offered = s.day
        for _, key in ipairs(keys) do seen[key] = s.day end
        self:note(fmt("day %d: research for hospital %d: %s", s.day, index, table.concat(keys, ",")))
        -- (No chat line: the offer arrives as a fax in their messages.)
      end
    end
  end
end

--! The research keys of the open research offers to hospital `index`, from
--! any hospital (the offers wait in every game's message queue): key -> true.
--! With `asks`, of the open requests for its research instead
--! (handlers.ask_research).
function M.openResearchOffers(world, index, asks)
  local out = {}
  local panel = world.ui and world.ui.bottom_panel
  for _, icon in ipairs(panel and panel.allMessageIcons and panel:allMessageIcons() or {}) do
    local offer = type(icon.message) == "table" and icon.message.mp_offer
    if offer and offer.kind == "research" and (offer.ask or false) == (asks or false) and offer.to == index and
        offer.items then
      for key in tostring(offer.items):gmatch("[^;]+") do out[key] = true end
    end
  end
  return out
end

--! Was hospital `h` offered staff of kind `cat` (by anybody) within
--! OFFER_QUIET_DAYS of `day`?
function M.offeredLately(h, cat, day)
  local at = h and h.mp_staff_offered and h.mp_staff_offered[cat]
  return at ~= nil and day - at < OFFER_QUIET_DAYS
end

--! Allied hospitals (not its own, played by somebody, on its side): index ->
--! hospital, in index order.
function M:allies()
  local bot, world = self.bot, self.bot.world
  local mine, out = world.ui.hospital, {}
  if not (world.mp_coop and world.mpMayTrade) then return out end
  for index, h in ipairs(world.hospitals) do
    if h ~= mine and bot:playerOfHospital(index) and world:mpMayTrade(mine, h) and not world:mpRivals(mine, h) then
      out[#out + 1] = {index = index, hosp = h}
    end
  end
  return out
end

-- (Specialists for the rooms patients use: a research room waits.)
-- (A consultant too, for the training room: Jan, 2026-11-12.)
--! A shortage allies lend for: a specialist, a midwife or a consultant, not a
--! research room's researcher, except in SPECIALISTS for a hospital whose role never
--! hires researchers (Mind, Body): the Lab sends them. (`world`, `hosp`: the
--! hospital that lacks them.)
local function lends(sh, world, hosp)
  if not (BASE_CLASS[sh.cat] or sh.cat == "Consultant") then return false end
  if sh.room ~= "research" then return true end
  return world ~= nil and M.specialistsMayHire(world, hosp, sh.cat) == false
end

--! SPECIALISTS: the kinds of specialist a team mate's room (built or being
--! built) lacks that only this hospital's role hires, while it has none to
--! spare (and none is on the way to them, M.shortStaff): one of each to hire
--! for them, M:projects.
function M:hireForAllies(s)
  local world, mine = self.bot.world, s.hosp
  local out = {}
  for _, cat in ipairs(SPECIAL_ORDER) do
    if M.specialistsMayHire(world, mine, cat) and
        M.spareStaff(world, mine, cat, s.emergency and s.emergency.rooms) == 0 then
      local lacked = false
      for _, ally in ipairs(self:allies()) do
        for _, sh in ipairs(M.shortStaff(world, ally.hosp, M.emergencyRooms(world, ally.hosp))) do
          if sh.cat == cat and (sh.built or sh.building) and lends(sh, world, ally.hosp) then lacked = true end
        end
      end
      if lacked then out[#out + 1] = cat end
    end
  end
  return out
end

--! The name of a room type for the chat ("operating theatre").
local function room_name(id)
  local rt = room_types()[id]
  return rt and rt.name and plain(rt.name) or id:gsub("_", " ")
end

--! A specialist an ally needs and cannot get (an operating theatre with one
--! surgeon, none on their hiring list, or none hired for LACK_DAYS): one of
--! its own it can spare is offered for free (they accept in their messages,
--! as any offer of staff; a bot accepts an ally's), at most once in
--! GIVE_DAYS per ally and kind. (A bot sharing a person's hospital leaves
--! its staff to the person.)
--! The room a specialist of kind `cat` works in, for the line that offers one.
local SPECIALIST_ROOM = {Surgeon = "operating_theatre", Psychiatrist = "psych", Researcher = "research",
    Midwife = "nursery"}

--! A specialist an ally asked this bot for (M:wish): offered to them as
--! soon as it has one beyond what its own rooms need (the one it hired for
--! them, if it had none to spare). True if it offered one.
function M:sendAskedStaff(s)
  local bot, world = self.bot, self.bot.world
  local mine = s.hosp
  for cat, h in pairs(self.hire_for or {}) do
    local target = world.hospitals[h.index]
    if s.day > h.until_day or not target then
      self.hire_for[cat] = nil
    elseif M.spareStaff(world, mine, cat, s.emergency and s.emergency.rooms) > 0 then
      local pick
      for _, st in ipairs(mine.staff) do
        if not st.fired and not st.mp_saboteur and not st.mp_in_transit and not st.mp_offer and st.mp_id and
            st.fulfillsCriterion and st:fulfillsCriterion(cat) and
            -- (A nurse asked for: no midwife its Nursery needs.)
            not (cat == "Nurse" and st:fulfillsCriterion("Midwife") and
                M.spareStaff(world, mine, "Midwife", s.emergency and s.emergency.rooms) <= 0) and
            (not pick or (st.profile.skill or 0) < (pick.profile.skill or 0)) then
          pick = st
        end
      end
      if pick and self:issue({kind = "offer_staff", to = h.index, staff = pick.mp_id}) then
        self.hire_for[cat] = nil
        self.gave[h.index .. ":" .. cat] = s.day
        local who = plain(pick.profile:getFullName())
        self:note(fmt("day %d: offered %s (%s) to hospital %d, as asked", s.day, who, cat, h.index))
        local peers, people = bot:peopleOfHospital(h.index)
        if #peers > 0 then
          local room = SPECIALIST_ROOM[cat] or "gp"
          local line = self.fill_in(self.pick(self.lines.staff_sent), {names = self.names_ref(people),
              who = who, kind = self.ref("staff", cat, cat:lower()), room = self.ref("room", room, room_name(room)),
              urgent = ""})
          bot:say(line, self.typing(line), table.concat(peers, ","))
        end
        return true
      end
    end
  end
  return false
end

function M:helpAllies(s)
  local bot, world = self.bot, self.bot.world
  local mine = s.hosp
  if self:sendAskedStaff(s) then return end
  if bot:sharesWithPerson() then return end
  for _, ally in ipairs(self:allies()) do
    local h, index = ally.hosp, ally.index
    local short = M.shortStaff(world, h, M.emergencyRooms(world, h))
    -- How long each kind has been missing there (the same days they count).
    local missing = {}
    for _, sh in ipairs(short) do
      if lends(sh, world, h) and (sh.built or sh.building) then
        local key = index .. ":" .. sh.cat
        missing[key] = true
        self.ally_lack[key] = self.ally_lack[key] or s.day
      end
    end
    for key in pairs(self.ally_lack) do
      if key:find("^" .. index .. ":") and not missing[key] then self.ally_lack[key] = nil end
    end
    for _, sh in ipairs(short) do
      local key = index .. ":" .. sh.cat
      local lacking = self.ally_lack[key] and s.day - self.ally_lack[key] >= (sh.emergency and LACK_EMERGENCY_DAYS or LACK_DAYS)
      if lends(sh, world, h) and (sh.built or sh.building) and s.day - (self.gave[key] or -999) >= self:knob("lend_days", GIVE_DAYS) and
          not M.offeredLately(h, sh.cat, s.day) and (lacking or not bot:canHire(sh.cat, h)) and
          M.spareStaff(world, mine, sh.cat, s.emergency and s.emergency.rooms) > 0 then
        -- (The least skilled of them: it keeps its best.)
        local pick
        for _, st in ipairs(mine.staff) do
          if not st.fired and not st.mp_saboteur and not st.mp_in_transit and not st.mp_offer and st.mp_id and
              st:fulfillsCriterion(sh.cat) and not self:keepsOwn(st, sh.cat, s.day) and
              (not pick or (st.profile.skill or 0) < (pick.profile.skill or 0)) then
            pick = st
          end
        end
        if pick and self:issue({kind = "offer_staff", to = index, staff = pick.mp_id}) then
          self.gave[key] = s.day
          local who = plain(pick.profile:getFullName())
          self:note(fmt("day %d: offered %s (%s) to hospital %d for its %s", s.day, who, sh.cat, index, sh.room))
          local peers, people = bot:peopleOfHospital(index)
          if #peers > 0 then
            local line = self.fill_in(self.pick(self.lines.staff_sent), {names = self.names_ref(people),
                who = who, kind = self.ref("staff", sh.cat, sh.cat:lower()), room = self.ref("room", sh.room, room_name(sh.room)),
                urgent = sh.emergency and self.line_ref(self.pick(self.lines.staff_for_emergency)) or ""})
            bot:say(line, self.typing(line), table.concat(peers, ","))
          end
          return -- (one at a time)
        end
      end
    end
  end
end

--! The specialists this hospital lacks for a room (it has, or is building,
--! or patients ask for): {room, cat, need, have, built, building, emergency}.
--! A room it cannot build for want of one (M:projects) counts when patients
--! need it, or an ally wished for it. (Tests: MP_BOT_TEST_LACK="day:Cat:room"
--! makes it lack one from that game day.)
function M:lackedStaff(s)
  local lacks = {}
  local have_cat = {}
  for _, sh in ipairs(s.short) do
    if lends(sh, self.bot.world, s.hosp) and (sh.built or sh.building) then
      lacks[#lacks + 1] = sh
      have_cat[sh.cat] = true
    end
  end
  local cats = {}
  for cat in pairs(self.blocked_spec) do cats[#cats + 1] = cat end
  table.sort(cats)
  for _, cat in ipairs(cats) do
    local b = self.blocked_spec[cat]
    if s.day - b.day <= 5 and not have_cat[cat] and BASE_CLASS[cat] then
      local need = 1
      for _, rt in ipairs(TheApp.rooms) do
        if rt.id == b.room then need = (rt.required_staff or {})[cat] or 1 end
      end
      lacks[#lacks + 1] = {room = b.room, cat = cat, need = need, have = s.hosp:countStaffOfCategory(cat),
          built = false, building = false, emergency = false}
      have_cat[cat] = true
    end
  end
  local test_day, test_cat, test_room = (os.getenv("MP_BOT_TEST_LACK") or ""):match("^(%d+):(%a+):([%w_]+)$")
  if test_day and s.day >= tonumber(test_day) and not have_cat[test_cat] then
    lacks[#lacks + 1] = {room = test_room, cat = test_cat, need = 1, have = 0, built = false, building = false,
        emergency = false, test = true}
  end
  return lacks
end

--! A specialist its own room needs (or patients ask a room for) and it has
--! lacked for LACK_DAYS (an emergency: sooner), whether or not one is on the
--! hiring list: the allies are asked (at most once in ASK_DAYS per kind; an
--! emergency sooner). Before, it asked only when none was on the hiring
--! list, which hardly ever happens: a room waits for its specialist to be on
--! the list before it is built. An allied bot with one to spare sends one by
--! itself (M:helpAllies, an offer): no need to ask. People with one to spare
--! are asked by name, else the team's chat asks everybody on its side.
function M:askAllies(s)
  local bot, world = self.bot, self.bot.world
  local lacks = self:lackedStaff(s)
  -- Since when each kind is missing (and forgotten once it is not).
  local now = {}
  for _, sh in ipairs(lacks) do
    now[sh.cat] = true
    self.lacking[sh.cat] = self.lacking[sh.cat] or s.day
  end
  for cat in pairs(self.lacking) do
    if not now[cat] then self.lacking[cat] = nil end
  end
  for _, sh in ipairs(lacks) do
    local wait = sh.emergency and ASK_DAYS_EMERGENCY or ASK_DAYS
    local days = s.day - self.lacking[sh.cat]
    -- (Only while it cannot hire one: none on the hiring list, or no money
    -- for the wage: Jan, 2026-11-12.)
    local cannot_hire = sh.test or not bot:canHire(sh.cat) or s.balance < RESERVE
    -- (And still so the next day: a new month's hiring list comes on its
    -- first day, and Bertie asked Jan for a psychiatrist that very day,
    -- before his own list had the one Jan's had. Jan, 2026-11-12.)
    self.cannot_hire_since = self.cannot_hire_since or {}
    if not cannot_hire then
      self.cannot_hire_since[sh.cat] = nil
    elseif not self.cannot_hire_since[sh.cat] then
      self.cannot_hire_since[sh.cat] = s.day
    end
    local looked_twice = sh.test or (self.cannot_hire_since[sh.cat] and s.day > self.cannot_hire_since[sh.cat])
    -- (A fax to the ally with the least senior one of that kind, asking for
    -- them by name: M:askStaff. The chat below asks only when no ally has
    -- one. Not for the tests' made-up need.)
    if days >= (sh.emergency and LACK_EMERGENCY_DAYS or LACK_DAYS) and cannot_hire and looked_twice and
        not sh.test and self:askStaff(s, sh) then
      return
    end
    if days >= (sh.emergency and LACK_EMERGENCY_DAYS or LACK_DAYS) and cannot_hire and looked_twice and
        s.day - (self.asked_for[sh.cat] or -999) >= wait then
      local bot_spares, spare_peers, spare_names, everybody = false, {}, {}, {}
      for _, ally in ipairs(self:allies()) do
        local spare = M.spareStaff(world, ally.hosp, sh.cat, M.emergencyRooms(world, ally.hosp)) > 0
        local peers, names = bot:peopleOfHospital(ally.index)
        local _, _, is_bot = bot:playerOfHospital(ally.index)
        -- (An allied bot lends one by itself only for a room that stands or is being built.)
        if spare and #peers == 0 and is_bot and (sh.built or sh.building) then bot_spares = true end
        for i, peer in ipairs(peers) do
          everybody[#everybody + 1] = peer
          if spare then spare_peers[#spare_peers + 1], spare_names[#spare_names + 1] = peer, names[i] end
        end
      end
      -- (SPECIALISTS: nobody on the team has one, and only one hospital's
      -- role hires them: its people are asked to hire one; a bot there hires
      -- one by itself, M:hireForAllies, and nobody else could help. Jan,
      -- 2026-12-12.)
      local hirer = #spare_peers == 0 and M.specialistsHirer(world, s.hosp, sh.cat)
      local hirer_peers, hirer_names = {}, {}
      if hirer then
        hirer_peers, hirer_names = bot:peopleOfHospital(hirer)
        if #hirer_peers == 0 then bot_spares = true end
      end
      -- (Nobody to read it, or an allied bot sends one anyway.)
      if not bot_spares and #everybody > 0 then
        self.asked_for[sh.cat] = s.day
        local urgent = sh.emergency and self.line_ref(self.pick(self.lines.staff_for_emergency)) or ""
        local needs = self.ref("count", sh.need .. ":" .. sh.cat, sh.need .. " " .. sh.cat:lower() .. (sh.need > 1 and "s" or ""))
        local kind, room = self.ref("staff", sh.cat, sh.cat:lower()), self.ref("room", sh.room, room_name(sh.room))
        local line, to
        if #spare_peers > 0 then
          line = self.fill_in(self.pick(self.lines.staff_ask_one), {names = self.names_ref(spare_names, "or"),
              kind = kind, room = room, needs = needs, have = sh.have, urgent = urgent})
          to = table.concat(spare_peers, ",")
        elseif #hirer_peers > 0 then
          line = self.fill_in(self.pick(self.lines.staff_ask_hire), {names = self.names_ref(hirer_names, "or"),
              kind = kind, room = room, needs = needs, have = sh.have, urgent = urgent})
          to = table.concat(hirer_peers, ",")
        else
          line = self.fill_in(self.pick(self.lines.staff_ask_all), {kind = kind, room = room,
              needs = needs, have = sh.have, urgent = urgent})
          to = "team"
        end
        self:note(fmt("day %d: asked the allies for a %s (%s), missing for %d days", s.day, sh.cat,
            sh.room, days))
        bot:say(line, self.typing(line), to)
        return
      end
    end
  end
end

--! How senior a doctor is: 0 a junior, 1 a doctor, 2 a consultant (other
--! staff 1).
function M.seniority(profile, flag)
  if flag(profile, "is_junior") then return 0 end
  if flag(profile, "is_consultant") then return 2 end
  return 1
end

--! Its allies' staff who can work as `cat` (a Surgeon, Psychiatrist,
--! Researcher, Consultant) and may be asked for (not on the way, not
--! offered, not asked for in ASK_SAME_DAYS), least senior first, then the
--! least skilled: {staff, ally}.
function M:askableStaff(s, cat)
  local bot = self.bot
  local world = bot.world
  local out = {}
  -- (SPECIALISTS: the ally whose role hires this kind is asked first, and
  -- an ally who cannot hire them is only asked for one beyond what its
  -- rooms need. Jan, eu2 2026-12-13: Agnes asked Argus, the Lab, for
  -- surgeons, and Bertie asked Jan for the one his theatre needed.)
  local hirer = M.specialistsHirer(world, s.hosp, cat)
  for _, ally in ipairs(self:allies()) do
    local spare = M.spareStaff(world, ally.hosp, cat, M.emergencyRooms(world, ally.hosp))
    if spare > 0 or not hirer or hirer == ally.index then
      for _, st in ipairs(ally.hosp.staff) do
        if not st.fired and not st.mp_saboteur and not st.mp_in_transit and not st.mp_offer and st.mp_id and
            st.profile and st.fulfillsCriterion and st:fulfillsCriterion(cat) and
            s.day - (self.asked_staff[st.mp_id] or -999) >= ASK_SAME_DAYS then
          out[#out + 1] = {staff = st, ally = ally, rank = M.seniority(st.profile, bot.flag),
              skill = st.profile.skill or 0, spare = spare > 0, hirer = hirer == ally.index}
        end
      end
    end
  end
  table.sort(out, function(a, b)
    if a.spare ~= b.spare then return a.spare end
    if a.hirer ~= b.hirer then return a.hirer end
    if a.rank ~= b.rank then return a.rank < b.rank end
    if a.skill ~= b.skill then return a.skill < b.skill end
    return a.staff.mp_id < b.staff.mp_id
  end)
  return out
end

--! A specialist its room lacks (M:askAllies decides when): a fax to the ally
--! who has the least senior one of that kind, asking for that one by name
--! (handlers.ask_staff). They send them, or keep them: then the next time
--! another is asked for. At most one ask of a kind in ASK_STAFF_DAYS. A
--! person asked gets a line in the chat too. (Jan, 2026-12-12: "my allied
--! bots never ask their fellow allies for specialties that they are
--! missing"; the least senior, as he asked.)
--!return true if it asked
function M:askStaff(s, sh)
  local bot = self.bot
  if not bot:mayDo("hire") then return false end
  if s.day - (self.asked_staff_for and self.asked_staff_for[sh.cat] or -999) < ASK_STAFF_DAYS then return true end
  local best = self:askableStaff(s, sh.cat)[1]
  if not best then return false end
  local st, ally = best.staff, best.ally
  if not self:issue({kind = "ask_staff", to = ally.index, staff = st.mp_id, cat = sh.cat, room = sh.room}) then
    return false
  end
  self.asked_staff_for = self.asked_staff_for or {}
  self.asked_staff_for[sh.cat] = s.day
  self.asked_staff[st.mp_id] = s.day
  local who = plain(st.profile:getFullName())
  self:note(fmt("day %d: asked hospital %d for %s (%s, %s) for its %s", s.day, ally.index, who, sh.cat,
      ({"junior", "doctor", "consultant"})[best.rank + 1], sh.room))
  local peers, people = bot:peopleOfHospital(ally.index)
  if #peers > 0 then
    local urgent = sh.emergency and self.line_ref(self.pick(self.lines.staff_for_emergency)) or ""
    local needs = self.ref("count", sh.need .. ":" .. sh.cat, sh.need .. " " .. sh.cat:lower() .. (sh.need > 1 and "s" or ""))
    local line = self.fill_in(self.pick(self.lines.staff_ask_one), {names = self.names_ref(people, "or"),
        kind = self.ref("staff", sh.cat, sh.cat:lower()), room = self.ref("room", sh.room, room_name(sh.room)),
        needs = needs, have = sh.have, urgent = urgent})
    bot:say(line, self.typing(line), table.concat(peers, ","))
  end
  return true
end

--! Does it keep staff member `st` (of kind `cat`) whatever it can spare:
--! one it asked for itself, or of a kind a room it waits to build needs
--! (that room is no room yet, and M.spareStaff would count them spare), for
--! KEEP_ASKED_DAYS? (In a six-bot game a psychiatrist asked for went on to a
--! third hospital the week he came; in a SPECIALISTS game a surgeon asked
--! for was offered on four days later, M:helpAllies.)
function M:keepsOwn(st, cat, day)
  if self.asked_staff and self.asked_staff[st.mp_id] and day - self.asked_staff[st.mp_id] < KEEP_ASKED_DAYS then
    return true
  end
  -- (After a room of its own waited for one of these, it keeps what its
  -- rooms need, not every one it has: Clive kept seven surgeons for 120
  -- days after his theatre once waited, while Jan's and Argus's theatres
  -- had queues. eu2 2026-12-13.)
  local blocked = self.blocked_spec and self.blocked_spec[cat]
  if not (blocked and day - blocked.day <= KEEP_ASKED_DAYS) then return false end
  local world = self.bot.world
  return M.spareStaff(world, st.hospital, cat, M.emergencyRooms(world, st.hospital)) <= 0
end

--! A team mate asks for one of its staff (handlers.ask_staff, by fax): sent
--! if it can do without them: one more of that kind than its rooms need, or
--! another on its hiring list to take their place.
--!return (boolean) send them
function M:staffAskAnswer(offer)
  local bot, world = self.bot, self.bot.world
  local mine = world.ui.hospital
  local st = world:getEntityById(offer.entity)
  if not st or st.hospital ~= mine or st.fired or st.mp_in_transit then return false end
  local cat = offer.cat
  if not (cat and st.fulfillsCriterion and st:fulfillsCriterion(cat)) then cat = st.humanoid_class end
  -- (A nurse who is a midwife is as good as the Nursery needs her.)
  if cat == "Nurse" and st.fulfillsCriterion and st:fulfillsCriterion("Midwife") then cat = "Midwife" end
  -- (Each answer with its reason in the log: Clive's refusals of surgeons
  -- left no trace of why. eu2 2026-12-13.)
  local who = plain(st.profile and st.profile:getFullName() or "?")
  local function answer(yes, why)
    self:note(fmt("asked for %s (%s) by hospital %s: %s (%s)", who, tostring(cat), tostring(offer.from),
        yes and "sent" or "kept", why))
    return yes
  end
  if self:keepsOwn(st, cat, bot:gameDay()) then return answer(false, "my rooms need them") end
  local spare = M.spareStaff(world, mine, cat, M.emergencyRooms(world, mine))
  if spare > 0 then return answer(true, fmt("%d beyond what my rooms need", spare)) end
  -- (Money offered for them, a person's ask from the staff window: one of
  -- two or more of the kind goes for ASK_PRICE_MONTHS of their pay. Jan,
  -- 2026-12-12.)
  local price = offer.price or 0
  if price > 0 and price >= (st.profile and st.profile.wage or 0) * ASK_PRICE_MONTHS and
      mine:countStaffOfCategory(cat) >= 2 then
    return answer(true, "paid for")
  end
  if mine.balance >= RESERVE and bot:canHire(cat) then return answer(true, "I can hire another") end
  return answer(false, mine.balance < RESERVE and "no money to hire another" or "nobody to hire in their place")
end

--------------------------------------------------------------------------------
-- The level's requirements: who meets them, and what the bot still lacks
--------------------------------------------------------------------------------

local function sorted_keys(t)
  local keys = {}
  for k in pairs(t) do keys[#keys + 1] = k end
  table.sort(keys, function(a, b)
    if type(a) == type(b) then return a < b end
    return type(a) == "number"
  end)
  return keys
end

--! Dollars in the chat: $850, $20k.
local function money(n)
  n = math.max(0, math.ceil(n))
  if n >= 1000 then return fmt("$%dk", math.ceil(n / 1000)) end
  return fmt("$%d", n)
end

--! A value of requirement `name` in the chat (money for the bank and the value).
local function amount(name, v)
  if name == "balance" or name == "value" then return money(v) end
  return fmt("%d", math.floor(v + 0.5))
end

--! Game days from the first (tests, MP_BOT_TEST_WIN).
local function game_day(world)
  local d = world:date()
  return (d:monthOfGame() - 1) * 30 + d:dayOfMonth()
end

--! How a hospital stands to the level's requirements to win, as the game
--! counts them (EndConditions): the group of goals it comes closest to,
--! {group, list = {{name, now, want, ok, progress}}, met, complete (every goal
--! of the group), loan, ready (complete and no loan: what the game wants for a
--! win), reached (the game already said so: the flag co-op and teams keep, or a
--! place won in a race)}. nil if the level has no goals.
--! (Tests: MP_BOT_TEST_WIN="<hospital index>:<day>;..." makes those hospitals
--! meet them from that game day on; "<room>/<hospital index>:<day>" only in
--! that room, MP_BOT_ROOM.)
function M.requirements(world, hosp)
  local ec = world.endconditions
  if not (ec and type(ec.win_goals) == "table" and ec.getAttribute) then return nil end
  local best
  for _, g in ipairs(sorted_keys(ec.win_goals)) do
    local list, met = {}, 0
    local goals = ec.win_goals[g]
    for _, name in ipairs(sorted_keys(goals)) do
      local crit = goals[name]
      if crit.win_value then
        local ok, now = pcall(ec.goalAttribute or ec.getAttribute, ec, hosp, name)
        now = goal_now(ok, now)
        -- (max_min 1: at least this much; else at most.)
        local atleast = crit.max_min == 1
        local good = atleast and now >= crit.win_value or (not atleast and now <= crit.win_value)
        local progress
        if atleast then
          progress = crit.win_value > 0 and math.min(1, now / crit.win_value) or 1
        else
          progress = good and 1 or crit.win_value / math.max(now, 1)
        end
        list[#list + 1] = {name = name, now = now, want = crit.win_value, ok = good, progress = progress}
        if good then met = met + 1 end
      end
    end
    if #list > 0 then
      local score = met / #list
      if not best or score > best.score then best = {group = g, list = list, score = score, met = met} end
    end
  end
  if not best then return nil end
  best.loan = hosp.loan or 0
  best.complete = best.met == #best.list
  best.ready = best.complete and best.loan == 0
  best.reached = hosp.mp_goals_reached == true or (hosp.mp_place ~= nil and hosp.mp_place_how == "won")
  local forced = os.getenv("MP_BOT_TEST_WIN")
  if forced then
    local index = world:getHospitalIndex(hosp)
    local room = os.getenv("MP_BOT_ROOM") or ""
    for entry in forced:gmatch("[^;]+") do
      local where, i, day = entry:match("^%s*([%w_]-)/?(%d+):(%d+)%s*$")
      if i and (where == "" or where == room) and tonumber(i) == index and game_day(world) >= tonumber(day) then
        best.ready, best.reached = true, true
      end
    end
  end
  return best
end

--! Does this hospital meet the requirements to win (now, or already said so)?
function M.meets(world, hosp)
  local r = M.requirements(world, hosp)
  return r ~= nil and (r.ready or r.reached) or false
end

--! How many people can read what the bot says to its team: the people who
--! share its hospital and those who play allied hospitals.
function M:sideReaders()
  local bot = self.bot
  local n = #bot:hospitalMates()
  for _, ally in ipairs(self:allies()) do
    n = n + #bot:peopleOfHospital(ally.index)
  end
  return n
end

--! Is this the bot that speaks for its side when only one should: the allied
--! bot (itself included) with the lowest hospital number?
function M:isCaller()
  local bot = self.bot
  local mine = bot:hospitalIndex()
  for _, ally in ipairs(self:allies()) do
    local _, _, is_bot = bot:playerOfHospital(ally.index)
    if is_bot and ally.index < mine then return false end
  end
  return true
end

--! Names for the chat: "Ann", "Ann and Bob", "Ann, Bob and Cleo".
local function join_names(names)
  if #names <= 1 then return names[1] or "" end
  return table.concat(names, ", ", 1, #names - 1) .. " and " .. names[#names]
end

--! The one thing this bot still lacks for the win, in a chat line: the
--! requirement it has said least about, the furthest from it first.
function M:needLine(me)
  local cands = {}
  for _, c in ipairs(me.list) do
    if not c.ok then cands[#cands + 1] = c end
  end
  local name, c = "loan", nil
  if #cands > 0 then
    self.need_said = self.need_said or {}
    table.sort(cands, function(a, b)
      local sa, sb = self.need_said[a.name] or 0, self.need_said[b.name] or 0
      if sa ~= sb then return sa < sb end
      if a.progress ~= b.progress then return a.progress < b.progress end
      return a.name < b.name
    end)
    c = cands[1]
    name = c.name
    self.need_said[name] = (self.need_said[name] or 0) + 1
  elseif me.loan <= 0 then
    return nil
  end
  local lines = self.lines.win_need[name]
  if not lines then return nil end
  local vars = {loan = money(me.loan)}
  if c then
    local left = math.max(1, math.ceil(c.want - c.now))
    vars.now, vars.want, vars.left = amount(name, c.now), amount(name, c.want), tostring(left)
    vars.short = money(left)
  end
  return self.fill_in(self.pick(lines), vars)
end

--! Once a day: the level's requirements in the team chat (only when a person
--! on its side can read it). When a person on its side now meets them, the
--! allied bot with the lowest number says so ("Good job, ..."); a bot that
--! meets them too says that in a line of its own; and a bot that does not
--! says what it still needs, one requirement at a time, again every 6 months
--! while an ally meets them and it does not.
function M:winChat(s)
  local bot, world = self.bot, self.bot.world
  if not (world.mp_coop and world.endconditions) then return end
  local me = M.requirements(world, s.hosp)
  if not me then return end
  local mine = me.ready or me.reached
  local newly, human_met = {}, false
  self.ally_met = self.ally_met or {}
  for _, ally in ipairs(self:allies()) do
    local meets = M.meets(world, ally.hosp)
    local peers, names = bot:peopleOfHospital(ally.index)
    if meets and #peers > 0 then human_met = true end
    if meets and not self.ally_met[ally.index] then
      self.ally_met[ally.index] = s.day
      for _, n in ipairs(names) do newly[#newly + 1] = n end
    elseif not meets then
      self.ally_met[ally.index] = nil
    end
  end
  local i_newly = mine and not self.me_met
  self.me_met = mine
  local mates = {}
  for _, peer in ipairs(bot:hospitalMates()) do mates[#mates + 1] = bot:playerName(peer) or "friend" end
  if self:sideReaders() == 0 then return end
  local stagger = (bot:botRank() - 1) * 3 -- (several bots: not all at the same moment)
  local function say(line, extra)
    bot:say(line, self.typing(line) + stagger + (extra or 0), "team")
  end
  local first = 0
  -- Somebody on its side got there: a good word, from one bot.
  if #newly > 0 and self:isCaller() then
    say(self.fill_in(self.pick(self.lines.win_good), {names = self.names_ref(newly)}))
    first = 3
  end
  -- The people who share its hospital got there with it.
  if i_newly and #mates > 0 then
    say(self.fill_in(self.pick(self.lines.win_own), {names = self.names_ref(mates)}))
    first = 3
  elseif mine and (#newly > 0 or (i_newly and human_met)) then
    say(self.pick(self.lines.win_me_too), first + 3)
  end
  -- Not there yet while an ally is: what is missing, now and every 6 months.
  if not mine and (human_met or next(self.ally_met)) and (#newly > 0 or s.day >= (self.need_next or 0)) then
    local line = self:needLine(me)
    if line then
      self.need_next = s.day + 180
      self:note(fmt("day %d: tells the team what it still needs for the win", s.day))
      say(line, first + 6)
    end
  end
end

--! In a race: an opponent (a bot or a person) that meets all the
--! requirements to win gets a warning in the team chat, as soon as the bot
--! sees it and then every 4 months while it is still so. Only one allied bot
--! says it (M:isCaller), and only when a person on the bot's side can read
--! it.
function M:rivalWatch(s)
  local bot, world = self.bot, self.bot.world
  if not (world.mp_coop and world.mp_coop.competitive and world.endconditions) then return end
  local winners, names, fresh = {}, {}, false
  self.rival_seen = self.rival_seen or {}
  for index, h in ipairs(world.hospitals) do
    local _, name = bot:playerOfHospital(index)
    if h ~= s.hosp and name and world:mpRivals(s.hosp, h) and M.meets(world, h) then
      winners[#winners + 1] = index
      names[#names + 1] = name
      if not self.rival_seen[index] then fresh = true end
    end
  end
  -- (One that stops meeting them is news again when it meets them again.)
  local now = {}
  for _, index in ipairs(winners) do now[index] = true end
  for index in pairs(self.rival_seen) do
    if not now[index] then self.rival_seen[index] = nil end
  end
  if #winners == 0 or not (fresh or s.day >= (self.rival_next or 0)) then return end
  for _, index in ipairs(winners) do self.rival_seen[index] = true end
  self.rival_next = s.day + RIVAL_WARN_DAYS
  if not self:isCaller() or self:sideReaders() == 0 then return end
  local line = self.fill_in(self.pick(#names > 1 and self.lines.win_rivals or self.lines.win_rival),
      {names = self.names_ref(names)})
  self:note(fmt("day %d: warns the team: %s meet the winning conditions", s.day, join_names(names)))
  bot:say(line, self.typing(line), "team")
end

--------------------------------------------------------------------------------
-- Dealing with rivals and asking for help (Jan, 2026-11-12): a race is no
-- reason to turn down a good deal. A bot takes a rival's referred patient it
-- can treat, buys research its patients need (by how big it is: an X-ray
-- is worth more than a slack tongue clinic, up to RIVAL_PAY_MAX) and a
-- specialist it lacks badly. From month ASK_FROM_MONTH it asks for them
-- itself: an ally to share research for free, a rival for a price, and a
-- rival for a specialist (allies: M:askAllies), at most one ask a month and
-- the same player at most once in ASK_PLAYER_DAYS. A bot asked by another
-- bot answers with an offer (M:botRequest); a person answers in the game.
--------------------------------------------------------------------------------

local RIVAL_PAY_MAX = 4000      -- the most it pays a rival for research
local RIVAL_STAFF_PAY = 3000    -- ... for a specialist it lacks
local RIVAL_STAFF_PRICE = 2000  -- what it asks a rival for a spare specialist
local RIVAL_QUEUE = 4           -- a rival's patient only to a queue this short (per room)
local ASK_FROM_MONTH = 4        -- the first month it asks (after the third)
local ASK_PLAYER_DAYS = 90      -- game days between asks to the same player
local ASK_AGAIN_DAYS = 365      -- ... between faxes to a person for the same thing
local RIVAL_BUY_DAYS = 90       -- game days between research bought from the same rival
local RIVAL_LACK_DAYS = 30      -- a specialist missing this long is missed badly
local NEED_DAYS = 60            -- a room patients needed this lately is still wanted
M.RIVAL_PAY_MAX, M.RIVAL_STAFF_PAY, M.RIVAL_STAFF_PRICE = RIVAL_PAY_MAX, RIVAL_STAFF_PAY, RIVAL_STAFF_PRICE

local function round500(n) return math.floor((n + 250) / 500) * 500 end

--! Dollars in a chat line: $4,000.
local function price_text(n)
  local text = fmt("%d", math.max(0, math.floor(n + 0.5)))
  local out = text:reverse():gsub("(%d%d%d)", "%1,"):reverse()
  return "$" .. (out:gsub("^,", ""))
end
M.priceText = price_text

--! What one piece of research (a key of MultiplayerSession.shareableResearch:
--! e:<object>, m:<object>, d:<disease>) is worth to `mine` in dollars. A
--! discovery that opens a room in `need` (room id -> true: its patients
--! needed it lately): three quarters of the machine's price, a diagnosis
--! room a quarter more (it serves many diseases), $1,000 to RIVAL_PAY_MAX.
--! A better machine it has in a room: a quarter of its price, $500 to
--! $1,000; a better drug for a disease it treats: $500. Anything else: 0.
function M.researchValue(world, mine, key, need)
  local kind, id = tostring(key):match("^(%a):([%w_]+)$")
  local config = world.map and world.map.level_config
  local function machine_cost(object)
    local o = config and config.objects and object.thob and config.objects[object.thob]
    return o and o.StartCost or 0
  end
  if kind == "e" or kind == "m" then
    local object = TheApp.objects[id]
    if not object then return 0 end
    if kind == "e" then
      local best = 0
      for _, rt in ipairs(TheApp.rooms) do
        if need[rt.id] and rt.objects_needed and rt.objects_needed[id] then
          local v = machine_cost(object) * 0.75 * (rt.categories and rt.categories.diagnosis and 1.25 or 1)
          best = math.max(best, math.min(RIVAL_PAY_MAX, math.max(1000, round500(v))))
        end
      end
      return best
    end
    for _, r in pairs(world.rooms or {}) do
      if r.hospital == mine and not r.crashed and r.room_info and r.room_info.objects_needed and
          r.room_info.objects_needed[id] then
        return math.min(1000, math.max(500, round500(machine_cost(object) * 0.25)))
      end
    end
    return 0
  elseif kind == "d" then
    local case = mine.disease_casebook and mine.disease_casebook[id]
    if case and (case.recoveries or 0) + (case.turned_away or 0) > 0 then return 500 end
  end
  return 0
end

--! Rooms its patients needed lately (noted from the faxes, M:answerFaxes)
--! that it has not discovered: room id -> true.
function M:neededRooms(s)
  local need = {}
  for id, day in pairs(self.research_need) do
    if s.day - day <= NEED_DAYS and not self:available(id) then need[id] = true end
  end
  return need
end

--! What an offer of research (";"-separated keys) is worth to it, capped at
--! RIVAL_PAY_MAX, and whether any of it is new knowledge it can use.
function M:offerValue(s, keys)
  local need = self:neededRooms(s)
  local world = self.bot.world
  local total, any = 0, false
  for key in tostring(keys or ""):gmatch("[^;]+") do
    local v = M.researchValue(world, s.hosp, key, need)
    total = total + v
    if v > 0 or key:sub(1, 2) == "e:" then any = true end
  end
  return math.min(RIVAL_PAY_MAX, total), any
end

--! How far `hosp` is on the level's goals (0 to 1; 0 without goals).
local function goal_progress(world, hosp)
  local r = M.requirements(world, hosp)
  if not r then return 0 end
  local sum = 0
  for _, c in ipairs(r.list) do sum = sum + c.progress end
  return #r.list > 0 and sum / #r.list or 0
end

--! Would it help rival `h` (sell it research or a specialist)? Not one
--! that meets the goals or is well ahead of it (a fifth of the way).
function M:helpsRival(s, h)
  local world = self.bot.world
  if M.meets(world, h) then return false end
  return goal_progress(world, h) <= goal_progress(world, s.hosp) + 0.2
end

--! The kind of specialist it lacks now that `staff` is, or nil.
function M:lackedKind(s, staff)
  if not (staff and staff.fulfillsCriterion) then return nil end
  for _, sh in ipairs(self:lackedStaff(s)) do
    if staff:fulfillsCriterion(sh.cat) then return sh.cat end
  end
end

--! Does it deal with rivals at all? Only in a race where everyone plays
--! alone: in a race of teams only with its team mates (Jan, 2026-11-12), also
--! where the game (build 25eb54cb) would let the other team trade.
local function deals_with_rivals(world)
  return not (world.mp_coop and world.mp_coop.teams)
end
M.dealsWithRivals = deals_with_rivals

--! A rival's offer (Bot:answerOffers): accept it?, and its answer (a line
--! filled in), or nil for the usual refusal.
function M:rivalOffer(offer, name)
  local s = self.s
  if not s or not deals_with_rivals(self.bot.world) then return false end
  local bot, world = self.bot, self.bot.world
  local L = self.lines
  local function say(set, vars)
    vars = vars or {}
    vars.name = name
    return self.fill_in(self.pick(set), vars)
  end
  local price = offer.price or 0
  if offer.kind == "patient" then
    local patient = world:getEntityById(offer.entity)
    if not bot:canTreat(patient) then return false, say(L.rival_cannot_treat) end
    local rooms = patient and patient.diagnosed and patient.disease and patient.disease.treatment_rooms
    local room = rooms and rooms[1] or "gp"
    if (s.queue[room] or 0) / math.max(1, s.rooms[room] or 1) > RIVAL_QUEUE then
      return false, say(L.rival_patient_busy)
    end
    self:note(fmt("day %d: takes a patient from %s (rival)", s.day, name))
    return true, say(L.rival_patient_yes)
  elseif offer.kind == "research" then
    local value, any = self:offerValue(s, offer.items)
    -- (What its character pays a rival: bot_personality.lua.)
    if value > 0 then value = math.max(500, round500(value * self:knob("pays", 1))) end
    if price == 0 then
      if any then
        self:note(fmt("day %d: takes free research from %s (rival)", s.day, name))
        return true, say(L.rival_research_free)
      end
      return false, say(L.rival_research_useless)
    end
    if value <= 0 then return false, say(L.rival_research_useless) end
    if price > value then
      self:note(fmt("day %d: research from %s for $%d: too dear (worth $%d)", s.day, name, price, value))
      return false, say(L.rival_research_dear, {value = price_text(value)})
    end
    local last = self.rival_bought[offer.from]
    if last and s.day - last < RIVAL_BUY_DAYS then return false, say(L.rival_research_later) end
    if s.balance - price < RESERVE then return false, say(L.rival_broke) end
    self.rival_bought[offer.from] = s.day
    self:note(fmt("day %d: buys research from %s for $%d (worth $%d)", s.day, name, price, value))
    return true, say(L.rival_research_yes, {value = price_text(price)})
  elseif offer.kind == "staff" then
    local kind = self:lackedKind(s, world:getEntityById(offer.entity))
    if not kind then return false end
    local most = round500(RIVAL_STAFF_PAY * self:knob("pays", 1))
    if price > most then
      return false, say(L.rival_staff_dear, {value = price_text(most), kind = self.ref("staff", kind, kind:lower())})
    end
    if s.balance - price < RESERVE then return false, say(L.rival_broke) end
    self:note(fmt("day %d: buys a %s from %s for $%d", s.day, kind, name, price))
    return true, say(L.rival_staff_yes, {kind = self.ref("staff", kind, kind:lower())})
  end
  return false
end

--! The undiscovered machine of room `room_id` that hospital `from` could
--! give `to` (an item of MultiplayerSession.shareableResearch), or nil.
local function research_for_room(from, to, room_id)
  local rt = room_types()[room_id]
  if not (rt and rt.objects_needed and MultiplayerSession.shareableResearch) then return nil end
  for _, item in ipairs(MultiplayerSession.shareableResearch(from, to)) do
    if item.kind == "e" and rt.objects_needed[item.object.id] then return item end
  end
end

--! The players to ask in hospital `index`: its people, or its bot when
--! nobody else plays it ({peers, names, bot}); nil when there is none.
function M:contactsOf(index)
  local bot = self.bot
  local peers, names = bot:peopleOfHospital(index)
  if #peers > 0 then return {peers = peers, names = names, bot = false} end
  local peer, name, is_bot = bot:playerOfHospital(index)
  if peer and name and is_bot then return {peers = {peer}, names = {name}, bot = true} end
end

--! The hospitals it may ask now (allies or rivals): index, hosp, contacts;
--! not asked in ASK_PLAYER_DAYS.
function M:askable(s, rivals)
  local world = self.bot.world
  local out = {}
  if rivals and not deals_with_rivals(world) then return out end
  for index, h in ipairs(world.hospitals) do
    if h ~= s.hosp and not h.mp_place and world:mpMayTrade(s.hosp, h) and world:mpRivals(s.hosp, h) == rivals and
        s.day - (self.player_asked[index] or -999) >= ASK_PLAYER_DAYS then
      local who = self:contactsOf(index)
      if who then out[#out + 1] = {index = index, hosp = h, who = who} end
    end
  end
  return out
end

--! The least skilled member of staff of kind `cat` that hospital `h` could
--! hand over now, or nil.
function M.leastSkilled(h, cat)
  local pick
  for _, st in ipairs(h.staff) do
    if not st.fired and not st.mp_saboteur and not st.mp_in_transit and not st.mp_offer and st.mp_id and
        st:fulfillsCriterion(cat) and (not pick or (st.profile.skill or 0) < (pick.profile.skill or 0)) then
      pick = st
    end
  end
  return pick
end

--! Another hospital asks by fax for its research (handlers.ask_research), or
--! a rival for one of its staff (handlers.ask_staff), when nobody else plays
--! this hospital: as in M:botRequest, an ally gets the research, a rival
--! pays and must not be ahead.
function M:tradeAskAnswer(offer)
  local s, world = self.s, self.bot.world
  local h = world.hospitals[offer.from]
  if not s or not h then return false end
  if world:mpRivals(s.hosp, h) and not (deals_with_rivals(world) and self:helpsRival(s, h)) then return false end
  if offer.kind == "research" then return true end
  return self:staffAskAnswer(offer)
end

--! Once a month from ASK_FROM_MONTH: the research its patients need (an ally
--! who has it is asked to share it, else a rival is offered money for it),
--! or a specialist it has missed badly and cannot hire (a rival who can
--! spare one; the allies are asked in M:askAllies). A bot is asked in the
--! (private) chat, which people do not see, and answers with an offer
--! (M:botRequest); a person gets a fax, with nothing in the chat (Argus,
--! 2026-12-23), and for the same thing again only after ASK_AGAIN_DAYS.
--! Called every day.
function M:askForNeeds(s)
  local bot, world = self.bot, self.bot.world
  if not world.mp_coop or s.month < ASK_FROM_MONTH or self.asked_month == s.month then return end
  if bot:sharesWithPerson() or s.hosp.mp_place then return end
  --! A person's fax: true when it was sent.
  local function fax(target, cmd, thing, what)
    local key = target.index .. ":" .. thing
    if s.day - (self.faxed_for[key] or -9999) < ASK_AGAIN_DAYS then return false end
    if (cmd.price or 0) > 0 and s.balance - cmd.price < RESERVE then return false end
    cmd.to = target.index
    if not self:issue(cmd) then return false end
    self.faxed_for[key] = s.day
    self.player_asked[target.index] = s.day
    self.asked_month = s.month
    self:note(fmt("day %d: asks hospital %d (a person) by fax for %s", s.day, target.index, what))
    return true
  end
  local function ask(target, set, vars, what)
    vars.name = self.names_ref(target.who.names)
    local line = self.fill_in(self.pick(set), vars)
    self.player_asked[target.index] = s.day
    self.asked_month = s.month
    self:note(fmt("day %d: asks hospital %d (%s) for %s", s.day, target.index,
        target.who.bot and "a bot" or "a person", what))
    bot:say(line, self.typing(line), table.concat(target.who.peers, ","))
  end
  if not world.mp_coop.sharing_off then
    local need = self:neededRooms(s)
    -- (The room most patients asked for first.)
    local order = sorted_keys(need)
    table.sort(order, function(a, b)
      local da, db = self.demand[a] or 0, self.demand[b] or 0
      if da ~= db then return da > db end
      return a < b
    end)
    for _, rid in ipairs(order) do
      for _, rivals in ipairs({false, true}) do
        for _, target in ipairs(self:askable(s, rivals)) do
          local item = research_for_room(target.hosp, s.hosp, rid)
          if item and not target.who.bot then
            -- (Another bot's request for it waits for their answer: not now.)
            if M.openResearchOffers(world, target.index, true)[item.key] then return end
            local price = rivals and math.max(MultiplayerSession.RIVAL_MIN_PRICE or 1000,
                round500(M.researchValue(world, s.hosp, item.key, need) * self:knob("pays", 1))) or 0
            if fax(target, {kind = "ask_research", items = item.key, price = price}, item.key,
                item.key .. " for $" .. price) then
              return
            end
          elseif item then
            local vars = {item = self.ref("obj", item.object.id, plain(item.name)), room = self.ref("room", rid, room_name(rid))}
            if rivals then
              vars.price = price_text(math.max(500, round500(M.researchValue(world, s.hosp, item.key, need) * self:knob("pays", 1))))
              ask(target, self.lines.research_buy, vars, item.key .. " for " .. vars.price)
            else
              ask(target, self.lines.research_please, vars, item.key .. " (free)")
            end
            return
          end
        end
      end
    end
  end
  for _, sh in ipairs(self:lackedStaff(s)) do
    local since = self.lacking[sh.cat]
    if sh.built and since and s.day - since >= RIVAL_LACK_DAYS and not bot:canHire(sh.cat) and
        s.day - (self.rival_staff_asked[sh.cat] or -999) >= ASK_PLAYER_DAYS then
      for _, target in ipairs(self:askable(s, true)) do
        local spare = M.spareStaff(world, target.hosp, sh.cat, M.emergencyRooms(world, target.hosp)) > 0
        if spare and not target.who.bot then
          local st = M.leastSkilled(target.hosp, sh.cat)
          local price = math.max(MultiplayerSession.RIVAL_MIN_PRICE or 1000,
              round500(RIVAL_STAFF_PRICE * self:knob("pays", 1)))
          if st and fax(target, {kind = "ask_staff", staff = st.mp_id, cat = sh.cat, room = sh.room, price = price},
              sh.cat, "a " .. sh.cat .. " for $" .. price) then
            self.rival_staff_asked[sh.cat] = s.day
            return
          end
        elseif spare then
          self.rival_staff_asked[sh.cat] = s.day
          ask(target, self.lines.staff_ask_rival, {kind = self.ref("staff", sh.cat, sh.cat:lower()),
              room = self.ref("room", sh.room, room_name(sh.room))},
              "a " .. sh.cat)
          return
        end
      end
    end
  end
end

--! Patterns that read the asks of M:askForNeeds back: {pattern, names (what
--! each capture is: item, kind, price), set}.
local ask_patterns
local function asks_of(lines)
  if ask_patterns then return ask_patterns end
  ask_patterns = {}
  for _, set in ipairs({"research_buy", "research_please", "staff_ask_rival"}) do
    for _, line in ipairs(lines[set] or {}) do
      local names = {}
      local pattern = line:gsub("[%%%^%$%(%)%.%[%]%*%+%-%?]", "%%%0"):gsub("{(%w+)}", function(k)
        if k == "item" or k == "kind" then
          names[#names + 1] = k
          return "(.-)"
        end
        if k == "price" then
          names[#names + 1] = k
          return "%$([%d,]+)"
        end
        return ".-"
      end)
      ask_patterns[#ask_patterns + 1] = {pattern = "^" .. pattern .. "$", names = names, set = set}
    end
  end
  return ask_patterns
end

--! Read an ask of M:askForNeeds: {set, item, kind, price}, or nil.
function M.readAsk(lines, text)
  for _, a in ipairs(asks_of(lines)) do
    local caps = {text:match(a.pattern)}
    if caps[1] then
      local out = {set = a.set}
      for i, k in ipairs(a.names) do out[k] = caps[i] end
      if out.price then out.price = tonumber((out.price:gsub(",", ""))) end
      return out
    end
  end
end

--! Another bot asked it (privately) for research or a specialist
--! (M:askForNeeds): it answers with an offer, an ally for free, a rival for
--! the price named (research) or RIVAL_STAFF_PRICE (a specialist), unless
--! that rival is ahead (M:helpsRival). People decide for themselves.
function M:botRequest(peer, name, text)
  local s = self.s
  local bot, world = self.bot, self.bot.world
  if not s or not world.mp_coop or bot:sharesWithPerson() then return end
  local ask = M.readAsk(self.lines, text)
  if not ask then return end
  local index = (bot.lobby.peer_hospital or {})[peer]
  local h = index and world.hospitals[index]
  if not h or h == s.hosp or not world:mpMayTrade(s.hosp, h) then return end
  local rival = world:mpRivals(s.hosp, h)
  if rival and not deals_with_rivals(world) then return end
  local L = self.lines
  local function reply(set, vars)
    vars = vars or {}
    vars.name = name
    local line = self.fill_in(self.pick(set), vars)
    bot:say(line, 3 + self.typing(line), tostring(peer))
  end
  if ask.set == "research_buy" or ask.set == "research_please" then
    local item
    local shareable = MultiplayerSession.shareableResearch and MultiplayerSession.shareableResearch(s.hosp, h) or {}
    for _, it in ipairs(shareable) do
      if plain(it.name) == ask.item then item = it end
    end
    local item_word = item and item.object and self.ref("obj", item.object.id, ask.item) or ask.item
    if not item or world.mp_coop.sharing_off then
      self:note(fmt("day %d: %s asked for %s research: none to give", s.day, name, tostring(ask.item)))
      return reply(L.ask_research_none, {item = item_word})
    end
    local price = rival and math.max(MultiplayerSession.RIVAL_MIN_PRICE or 1000, ask.price or 0) or 0
    if rival and not self:helpsRival(s, h) then
      self:note(fmt("day %d: %s (ahead) asked for %s research: refused", s.day, name, item.key))
      return reply(L.ask_rival_ahead)
    end
    if self:issue({kind = "offer_research", to = index, items = item.key, price = price}) then
      self:note(fmt("day %d: offers %s research to %s for $%d (asked)", s.day, item.key, name, price))
      reply(rival and L.ask_research_sold or L.ask_research_shared, {item = item_word, price = price_text(price)})
    end
  elseif ask.set == "staff_ask_rival" then
    local cat
    for _, c in ipairs({"Surgeon", "Psychiatrist", "Researcher", "Midwife", "Consultant"}) do
      if c:lower() == ask.kind then cat = c end
    end
    if not cat then return end
    if rival and not self:helpsRival(s, h) then
      self:note(fmt("day %d: %s (ahead) asked for a %s: refused", s.day, name, cat))
      return reply(L.ask_rival_ahead)
    end
    if M.spareStaff(world, s.hosp, cat, s.emergency and s.emergency.rooms) < 1 then
      self:note(fmt("day %d: %s asked for a %s: none to spare", s.day, name, cat))
      return reply(L.ask_staff_none, {kind = ask.kind})
    end
    local pick = M.leastSkilled(s.hosp, cat)
    local price = rival and round500(RIVAL_STAFF_PRICE * self:knob("asks", 1)) or 0
    if pick and self:issue({kind = "offer_staff", to = index, staff = pick.mp_id, price = price > 0 and price or nil}) then
      local who = plain(pick.profile:getFullName())
      self:note(fmt("day %d: offers %s (%s) to %s for $%d (asked)", s.day, who, cat, name, price))
      reply(L.ask_staff_sold, {who = who, kind = ask.kind, price = price_text(price)})
    end
  end
end

--------------------------------------------------------------------------------
-- A hospital that is failing its objectives: review with the model, ask the allies
--------------------------------------------------------------------------------

--! Dollars with thousands separators: 20,000.
local function dollars(n)
  local text = fmt("%d", math.max(0, math.floor(n + 0.5)))
  local out = text:reverse():gsub("(%d%d%d)", "%1,"):reverse()
  return (out:gsub("^,", ""))
end

--! Why this hospital is failing its objectives, as a list of reasons (empty:
--! it is not): close to a way of losing the level, failing at the last year
--! end (a race, or co-op), far behind the goals a year in, out of money and
--! loans, or a low reputation that keeps falling. (Tests: MP_BOT_TEST_FAIL
--! makes it fail from that game day.)
function M:failing(s)
  local world, hosp = self.bot.world, s.hosp
  local reasons = {}
  local forced = tonumber(os.getenv("MP_BOT_TEST_FAIL") or "")
  if forced and s.day >= forced then reasons[#reasons + 1] = "(a test) the objectives are not met" end
  -- A group of lose goals all past the point where the game warns, and half
  -- the way to the limit or more (as EndConditions:generateReportTable counts it).
  local ec = world.endconditions
  if ec and type(ec.lose_goals) == "table" and ec.getAttribute then
    for _, g in ipairs(sorted_keys(ec.lose_goals)) do
      local total, near, worst, names = 0, 0, 1, {}
      for _, name in ipairs(sorted_keys(ec.lose_goals[g])) do
        local crit = ec.lose_goals[g][name]
        total = total + 1
        local ok, now = pcall(ec.getAttribute, ec, hosp, name)
        local mm = crit.max_min == 1 and 1 or -1
        if ok and tonumber(now) and crit.boundary and crit.lose_value and crit.boundary ~= crit.lose_value and
            (tonumber(now) - crit.boundary) * mm > 0 then
          near = near + 1
          names[#names + 1] = name
          worst = math.min(worst, 1 - (tonumber(now) - crit.lose_value) / (crit.boundary - crit.lose_value))
        end
      end
      if total > 0 and near == total and worst >= 0.5 then
        reasons[#reasons + 1] = "close to losing the level (" .. table.concat(names, ", ") .. ")"
      end
    end
  end
  if hosp.mp_failing_since then
    reasons[#reasons + 1] = "it failed the goals at the last year end and fails the level at the next"
  end
  -- A year in and far from the goals.
  local me = s.month >= 12 and M.requirements(world, hosp)
  if me and not (me.ready or me.reached) then
    local sum, n = 0, 0
    for _, c in ipairs(me.list) do
      if c.name ~= "months_played" then sum, n = sum + c.progress, n + 1 end
    end
    if n > 0 and sum / n < 0.3 then
      reasons[#reasons + 1] = fmt("far behind on the goals after %d months (%d%% of the way)", s.month,
          math.floor(100 * sum / n + 0.5))
    end
  end
  -- No money, no loan left.
  if hosp.opened and s.balance < 2000 and s.loan >= s.max_loan - 5000 then
    self.broke_since = self.broke_since or s.day
    if s.day - self.broke_since >= 20 then reasons[#reasons + 1] = "out of money with the loan used up" end
  else
    self.broke_since = nil
  end
  -- A low reputation that fell by 50 or more in the last 3 months.
  self.rep_hist = self.rep_hist or {}
  if self.rep_hist.month ~= s.month then
    self.rep_hist.month = s.month
    table.insert(self.rep_hist, s.reputation)
    if #self.rep_hist > 4 then table.remove(self.rep_hist, 1) end
  end
  if #self.rep_hist >= 4 and s.reputation < 250 and s.reputation <= self.rep_hist[1] - 50 then
    reasons[#reasons + 1] = fmt("reputation %d and falling (it was %d three months ago)",
        math.floor(s.reputation), math.floor(self.rep_hist[1]))
  end
  return reasons
end

--! goalWords as a reference (each game writes it in its language).
function M:goalRef(s)
  local words, name = self:goalWords(s)
  return self.ref("goal", name or "other", words)
end

--! What the weakest of the level's goals needs, in words after "to": raise the
--! value of my hospital, cure more patients... (and the goal's name).
function M:goalWords(s)
  local me = M.requirements(self.bot.world, s.hosp)
  local worst
  for _, c in ipairs(me and me.list or {}) do
    if not c.ok and c.name ~= "months_played" and (not worst or c.progress < worst.progress) then worst = c end
  end
  local words = {value = "raise the value of my hospital", reputation = "improve my reputation",
      num_cured = "cure more patients", percentage_cured = "cure more patients",
      percentage_killed = "keep more patients alive", staff_happiness = "make my staff happier",
      patient_happiness = "make my patients happier", balance = "get my finances back in order"}
  local name = worst and words[worst.name] and worst.name or nil
  return words[worst and worst.name or ""] or "get back on track", name
end

--! A project in words after "to": build a new X-Ray room, hire a surgeon...
local function purpose_words(key)
  local kind, what = key:match("^(%a+):([^:@]+)")
  if kind == "room" then
    return "build a new " .. wish_words(key)
  elseif kind == "hire" then
    return "hire " .. wish_words(key)
  elseif key == "buy:land" then
    return "buy more land"
  elseif kind == "buy" then
    return "buy a " .. what:gsub("_", " ")
  elseif kind == "repair" then
    return "repair the " .. wish_words("room:" .. what)
  elseif kind == "replace" then
    return "replace the machine in the " .. wish_words("room:" .. what)
  end
  return nil
end

--! spentWords as a reference ("<project key>:<sum>"), or nil.
function M:spentRef(day)
  local words = self:spentWords(day)
  if not words then return nil end
  return self.ref("spent", self.spent.key .. ":$" .. dollars(self.spent.cost), words)
end

--! The bot's last big spending (M:noteSpent) in words for the chat: "the new
--! X-Ray room ($12,000)", if it was within SPENT_DAYS game days of `day`;
--! else nil.
function M:spentWords(day)
  local sp = self.spent
  if not sp or day - sp.day > SPENT_DAYS then return nil end
  local kind, what = sp.key:match("^(%a+):([^:@]+)")
  local words
  if kind == "room" then
    words = "the new " .. wish_words(sp.key)
  elseif sp.key == "buy:land" then
    words = "a new plot of land"
  elseif kind == "repair" then
    words = "repairing the " .. wish_words("room:" .. what)
  elseif kind == "replace" then
    words = "a new machine for the " .. wish_words("room:" .. what)
  elseif kind == "add" then
    words = "the " .. wish_words(sp.key)
  elseif kind == "bigger" then
    words = "making the " .. wish_words("room:" .. what) .. " bigger"
  elseif kind == "gift" then
    words = "the money I sent to " .. what
  elseif sp.key == "loan" then
    words = "paying back my loan"
  elseif sp.key == "trick" then
    words = "a dirty trick"
  elseif kind == "buy" then
    words = "a new " .. what:gsub("_", " ")
  else
    return nil
  end
  return fmt("%s ($%s)", words, dollars(sp.cost))
end

--------------------------------------------------------------------------------
-- An ally asks for one of its plots (Bot:answerPlotRequest; the other way
-- round, a plot an ally offers it, is M:plotAnswer)
--------------------------------------------------------------------------------

-- An ally may ask a bot in the chat for one of its plots (Jan, 2026-11-08).
-- It hands over an empty plot that the game lets it give
-- (MultiplayerSession.plotRefusal: its own, not the starting plot, empty,
-- nobody on it, not the plot that joins the rest of its land to the
-- hospital) unless it needs it:
--  * the land: without the plot less than PLOT_TAKE_FREE of its indoor floor
--    would be free (it would take that plot back if it were offered,
--    M:plotAnswer), or it would be looking for land (M:landWanted, counted
--    without the plot: rooms that found no floor lately while too little
--    floor is left, or BOT_LAND_FILL full);
--  * rooms to come: it bought the plot itself in the last PLOT_FRESH_DAYS
--    game days (it buys land for rooms that found no floor);
--  * the level's hospital value goal: without what the plot cost it
--    (MultiplayerSession.plotPaid; the plot is empty, nothing else on it
--    counts) its value would be under the goal, and the hospital has not
--    reached the level's requirements yet (the game's flag, M.requirements).
-- A bank under the floor it keeps when an ally asks for money (Bot GIVE_KEEP,
-- $15,000) is short of cash: then it asks what the plot cost it, rounded to
-- PLOT_PRICE_STEP (at least one step, at most PLOT_MAX_PRICE); else the
-- plot is free.
local PLOT_FRESH_DAYS = 30
-- An offer it sent counts as waiting for an answer this long before the game
-- shows it (the command runs a few steps later).
local PLOT_SENT_DAYS = 1
-- What it says: {name}, {plot}, {price}, {terms} ("for free", "for $8,000"),
-- {want} (the value goal).
-- (The lines: bot_chat.plot_ask in english.lua.)
-- plotRefusal's reasons -> the line it says.
local PLOT_REFUSED = {["no such plot"] = "no_such", ["not your plot"] = "not_mine", ["starting plot"] = "start",
    ["an auction is on"] = "auction", ["plot not empty"] = "in_use", ["joins your land"] = "joins",
    ["does not touch their land"] = "far", ["already offered"] = "offered"}
M.PLOT_REFUSED = PLOT_REFUSED

--! Note a plot it asks to buy itself (Bot:buyPlot): it is kept for the
--! rooms to come (PLOT_FRESH_DAYS).
function M:notePlotBought(plot)
  if plot then self.plot_bought[plot] = self.bot:gameDay() end
end

--! Note a plot it offered to an ally (until the game shows the offer).
function M:notePlotOffered(plot)
  self.plot_sent[plot] = self.bot:gameDay()
end

--! Is a fax offering `plot` waiting for an answer (the check the game's own
--! offer_plot makes)?
function M.plotOnOffer(world, plot)
  local id = world.mp_plot_offers and world.mp_plot_offers[plot]
  local panel = world.ui and world.ui.bottom_panel
  return id ~= nil and panel ~= nil and panel.findMessageIcon ~= nil and panel:findMessageIcon(id) ~= nil
end

--! Its indoor floor as MultiplayerSession.landFill counts it: {inside =
--! tiles, rooms = tiles with a room, per_plot = plot -> tiles}.
local function indoor_floor(world, hosp)
  local th = world.map.th
  local player = hosp:getPlayerIndex()
  local w, h = th:size()
  local flags = {}
  local land = {inside = 0, rooms = 0, per_plot = {}}
  for y = 1, h do
    for x = 1, w do
      th:getCellFlags(x, y, flags)
      if flags.hospital and flags.owner == player then
        land.inside = land.inside + 1
        if (flags.roomId or 0) ~= 0 then land.rooms = land.rooms + 1 end
        local p = flags.parcelId or 0
        land.per_plot[p] = (land.per_plot[p] or 0) + 1
      end
    end
  end
  return land
end

--! What it asks for `plot`: nothing, or, short of cash (a bank under
--! `keep`), what the plot cost it, rounded to PLOT_PRICE_STEP, from one step
--! to PLOT_MAX_PRICE.
function M.plotPrice(world, hosp, plot, keep)
  local paid = MultiplayerSession.plotPaid(world, plot)
  if hosp.balance >= keep or paid <= 0 then return 0 end
  local step = MultiplayerSession.PLOT_PRICE_STEP
  return math.max(step, math.min(MultiplayerSession.PLOT_MAX_PRICE, math.floor(paid / step + 0.5) * step))
end

--! Why it keeps `plot` (one the game would let it hand over): "land",
--! "fresh", "value" or nil (it can spare it); and what it worked out, for
--! the log: {fill = how full its land would be without it, want = the value goal}.
function M:plotNeed(s, plot, land)
  local bot, world = self.bot, self.bot.world
  local left = land.inside - (land.per_plot[plot] or 0)
  local info = {fill = left > 0 and land.rooms / left or 1}
  -- Its free floor without the plot's.
  local tiles = MultiplayerSession.plotTiles(world.map.th, plot)
  local free_on = 0
  for i = 1, #tiles, 2 do
    if bot:freeTile(tiles[i], tiles[i + 1]) then free_on = free_on + 1 end
  end
  land.free_floor = land.free_floor or bot:freeFloor()
  if 1 - info.fill < PLOT_TAKE_FREE or self:landWanted(s, land.free_floor - free_on, info.fill) then
    return "land", info
  end
  local bought = self.plot_bought[plot]
  if bought and s.day - bought <= PLOT_FRESH_DAYS then return "fresh", info end
  local r = M.requirements(world, s.hosp)
  if r and not r.reached then
    for _, c in ipairs(r.list) do
      if c.name == "value" and c.now - MultiplayerSession.plotPaid(world, plot) < c.want then
        info.want = c.want
        return "value", info
      end
    end
  end
  return nil, info
end

--! An ally (hospital `asker`, called `name`) asks for one of its plots:
--! `plot`, or any it can spare (nil). `keep`: the bank's floor for gifts to
--! allies (Bot GIVE_KEEP). Without a number it picks, among its plots the
--! game would let go and it does not need, one that touches the asker's land
--! first (MultiplayerSession.plotsTouching), then the smallest, then the
--! lowest number; with none, it says why it keeps the best of the rest.
--!return {give = true: offer `plot` for `price` (wait = "people": once nobody
--! is on it), why = the kind of answer (a key of bot_chat.plot_ask), line = what
--! it says}
function M:plotRequest(asker, plot, keep, name)
  local bot, world = self.bot, self.bot.world
  local hosp, to = world.ui.hospital, world.hospitals[asker or 0]
  local th = world.map.th
  local today = bot:gameDay()
  local s = self.state and self.state.day == today and self.state or {hosp = hosp, day = today}
  local v = {plot = plot, price = 0}
  local function answer(why, detail, want)
    v.why = why
    local price = v.price > 0 and dollars(v.price)
    v.line = self.fill_in(self.pick(self.chat.plot_ask[why]), {name = name, plot = v.plot or "", price = price or "",
        terms = self.ref("terms", price and ("price:$" .. price) or "free",
            price and ("for $" .. price .. ", what it cost me") or "for free"),
        want = want and money(want) or ""})
    self.log(fmt("plot request from %s (plot %s): %s%s", tostring(name), tostring(plot or "any"),
        v.give and fmt("offers plot %d for $%d", v.plot, v.price) or ("keeps it: " .. why),
        detail and (" (" .. detail .. ")") or ""))
    return v
  end
  if not to then return answer("none") end
  if to == hosp then return answer("same") end
  if world.mp_auction then return answer("auction") end
  -- Why the game would not let it hand `p` to the asker now (nil: it would).
  local function refusal(p)
    local why = MultiplayerSession.plotRefusal(world, hosp, p)
    -- (The released game wants the plot to touch the asker's land: guarded.)
    if not why and MultiplayerSession.plotHandoverRefusal then
      why = MultiplayerSession.plotHandoverRefusal(world, to, p)
    end
    -- (Offered, about to be, or promised once nobody is on it: Bot:plotWaitTick.)
    if not why and (M.plotOnOffer(world, p) or today - (self.plot_sent[p] or -99) <= PLOT_SENT_DAYS or
        (bot.plot_wait and bot.plot_wait.plot == p)) then
      why = "already offered"
    end
    return why
  end
  local land = indoor_floor(world, hosp)
  local function detail(info, p)
    return fmt("land %d%% full without it, bank $%d, it cost $%d", math.floor(info.fill * 100 + 0.5),
        math.floor(hosp.balance), math.floor(MultiplayerSession.plotPaid(world, p)))
  end
  local function offer(p, wait, info)
    v.give, v.plot, v.wait = true, p, wait or nil
    v.price = M.plotPrice(world, hosp, p, keep)
    return answer(wait and "wait" or (v.price > 0 and "price" or "free"), detail(info, p))
  end
  if plot then
    local why = refusal(plot)
    if why and why ~= "people on the plot" then return answer(PLOT_REFUSED[why] or "none", why) end
    local need, info = self:plotNeed(s, plot, land)
    if need then return answer(need, detail(info, plot), info.want) end
    return offer(plot, why and "people", info)
  end
  -- Any plot: the ones it may give, the best first.
  local mine = hosp:getPlayerIndex()
  local theirs = to:getPlayerIndex()
  local spare, kept, offered = {}, {}, nil
  for p = 1, th:getPlotCount() do
    if th:getPlotOwner(p) == mine and not MultiplayerSession.isStartingPlot(world, p) then
      local why = refusal(p)
      if not why or why == "people on the plot" then
        local touches = false
        for q in pairs(MultiplayerSession.plotsTouching(world, p)) do
          if th:getPlotOwner(q) == theirs then touches = true end
        end
        local need, info = self:plotNeed(s, p, land)
        local entry = {plot = p, busy = why ~= nil, touches = touches, need = need, info = info,
            tiles = #MultiplayerSession.plotTiles(th, p)}
        if need then kept[#kept + 1] = entry else spare[#spare + 1] = entry end
      elseif why == "already offered" then
        offered = offered or p
      end
    end
  end
  local function better(a, b)
    if a.busy ~= b.busy then return not a.busy end
    if a.touches ~= b.touches then return a.touches end
    if a.tiles ~= b.tiles then return a.tiles < b.tiles end
    return a.plot < b.plot
  end
  table.sort(spare, better)
  table.sort(kept, better)
  if spare[1] then return offer(spare[1].plot, spare[1].busy and "people", spare[1].info) end
  if kept[1] then
    v.plot = kept[1].plot
    return answer(kept[1].need, detail(kept[1].info, kept[1].plot), kept[1].info.want)
  end
  if offered then
    v.plot = offered
    return answer("offered")
  end
  return answer("none")
end

--! The bot is failing its objectives: it asks its allies, in the team chat,
--! for one concrete thing: money for the project it cannot afford that now
--! matters most (the top of its list that the bank cannot pay), and what for.
function M:askForHelp(s, reasons)
  if self:sideReaders() == 0 then return end
  local list = self:projects(s)
  local pick
  -- The top project the bank cannot pay, else the top one that costs anything.
  for i = 1, math.min(#list, 8) do
    local p = list[i]
    if not pick and p.cost > 0 and s.balance - p.cost < RESERVE and purpose_words(p.key) then pick = p end
  end
  for i = 1, math.min(#list, 8) do
    local p = list[i]
    if not pick and p.cost > 0 and purpose_words(p.key) then pick = p end
  end
  local vars = {goal = self:goalRef(s)}
  local line
  if pick then
    local need = pick.cost + RESERVE - s.balance
    vars.amount = dollars(math.min(30000, math.max(2000, math.ceil(math.max(need, pick.cost) / 1000) * 1000)))
    vars.purpose = self.ref("purpose", pick.key, purpose_words(pick.key))
    line = self.fill_in(self.pick(self.lines.rescue_ask), vars)
    -- (The server cuts a chat line at 200 letters: a long room name takes the short form.)
    if #line > 195 then pick = nil end
  end
  if not pick then
    vars.amount = dollars(math.min(30000, math.max(5000, math.ceil((2 * RESERVE - s.balance) / 1000) * 1000)))
    line = self.fill_in(self.pick(self.lines.rescue_ask_plain), vars)
  end
  self:note(fmt("day %d: asked the team for $%s (%s)", s.day, vars.amount, pick and pick.key or "no project"))
  self.bot:say(line, self.typing(line), "team")
end

--! Once a day: is the hospital failing its objectives (M:failing)? Then, at
--! most every RESCUE_DAYS, the model reviews it (a "rescue" question to the
--! server, its answer a plan like the weekly one that stays in force for a
--! month) and the allies are asked for help (M:askForHelp), after the answer
--! or a minute without one. Never in the first game year (RESCUE_FROM_MONTH;
--! the check still runs, so the reputation it remembers is there in month
--! 13). (Tests: MP_BOT_TEST_FAIL=<day> from that game day instead.)
function M:rescue(s)
  local bot = self.bot
  if s.hosp.mp_place or bot.standin then
    self.rescue_wait = nil
    return
  end
  local wait = self.rescue_wait
  if wait then
    if wait.done or bot:now() - wait.at > 70 then
      self.rescue_wait = nil
      self:askForHelp(s, wait.reasons)
    end
    return
  end
  local reasons = self:failing(s)
  local test_from = tonumber(os.getenv("MP_BOT_TEST_FAIL") or "")
  local too_early
  if test_from then too_early = s.day < test_from else too_early = (s.month or 0) < RESCUE_FROM_MONTH end
  if #reasons == 0 or too_early or s.day < (self.rescue_next or 0) then return end
  self.rescue_next = s.day + RESCUE_DAYS
  self:note(fmt("day %d: failing its objectives: %s", s.day, table.concat(reasons, "; ")))
  wait = {at = bot:now(), reasons = reasons}
  self.rescue_wait = wait
  local text = (self:report() or "") .. "\nFAILING ITS OBJECTIVES: " .. table.concat(reasons, "; ") .. "."
  local asked = bot:askRescue(text, table.concat(self:planMenu(), ","), function(plan)
    if plan then
      self:applyPlan(plan)
      self.rescue_boost, self.rescue_until = {}, s.day + 30
      for key, b in pairs(self.boost) do self.rescue_boost[key] = b end
    end
    wait.done = true
  end)
  if not asked then wait.done = true end
end

--------------------------------------------------------------------------------
-- The hospital's floor in one piece (Argus, 2026-11-08: a bot's benches and
-- drinks machines cut its floor apart, and its patients walked outside and
-- through three other hospitals to get from one part to the other. The
-- game's own rule only asks that some way exists, even one outside.)
--------------------------------------------------------------------------------

-- Tiles are keyed y * FLOOR_W + x. The sides of a tile one may cross (the
-- game's travel flags) are bits, north 1, east 2, south 4, west 8, and a side
-- is keyed tile key * 16 + its bit.
local FLOOR_W = 1000
M.FLOOR_W = FLOOR_W
local SIDES = {{bit = 1, step = -FLOOR_W, back = 4}, {bit = 2, step = 1, back = 8},
    {bit = 4, step = FLOOR_W, back = 1}, {bit = 8, step = -1, back = 2}}
local SIDE_OF = {north = SIDES[1], east = SIDES[2], south = SIDES[3], west = SIDES[4]}

local function has_bit(bits, bit) return math.floor(bits / bit) % 2 == 1 end

--! In how many separate parts of the floor are the places that must be
--! reached? `floor` (Bot:floorMap) = {walk = {[tile] = side bits} (the
--! hospital's corridor tiles, in no room, one can walk on), held = {[tile] =
--! side bits} (those an object stands on), targets = {tile, ...} (its
--! entrances, the front of each reception desk, the tile before each room's
--! door)}. `change` (optional, M.objectChange) is what an object or a room
--! would do: {block = {[tile] = true}, cut = {[side] = true}} put down, or
--! {open = {[tile] = true}, join = {[side] = true}} taken away. A target on a
--! tile nobody can walk on is a part of its own.
--!return the number of parts, and the part of each tile reached from a target
function M.floorParts(floor, change)
  change = change or {}
  local block, cut, open, join = change.block or {}, change.cut or {}, change.open or {}, change.join or {}
  local walk, held = floor.walk, floor.held
  local function walkable(k)
    return not block[k] and (walk[k] ~= nil or (open[k] ~= nil and held[k] ~= nil))
  end
  local part, parts = {}, 0
  for _, t in ipairs(floor.targets) do
    if not walkable(t) then
      parts = parts + 1
    elseif not part[t] then
      parts = parts + 1
      part[t] = parts
      local queue, head = {t}, 1
      while head <= #queue do
        local k = queue[head]
        head = head + 1
        local bits = walk[k] or held[k] or 0
        for _, d in ipairs(SIDES) do
          local n = k + d.step
          if not part[n] and walkable(n) and not cut[k * 16 + d.bit] and not cut[n * 16 + d.back] and
              (has_bit(bits, d.bit) or join[k * 16 + d.bit] or join[n * 16 + d.back]) then
            part[n] = parts
            queue[#queue + 1] = n
          end
        end
      end
    end
  end
  return parts, part
end

--! What an object of type `object` (with its orientations and footprints)
--! does to the floor (M.floorParts) at x, y facing `direction`, added to
--! `change` (a new table if nil): the tiles it takes (`block`) and the sides
--! it closes (`cut`: a radiator, a bin, an extinguisher stand against one
--! side of a tile); with `away`, what taking it away does (`open`, `join`).
function M.objectChange(object, x, y, direction, change, away)
  change = change or {}
  local o = object.orientations and object.orientations[direction]
  if not o then return change end
  -- (A bin facing east stands on its tile's west side, as the game has it:
  -- Object:occupyTilesByObjectFootprintAt.)
  if object.thob == 50 and direction == "east" then direction = "west" end
  local side = SIDE_OF[direction]
  local tiles, sides = away and "open" or "block", away and "join" or "cut"
  for _, t in ipairs(o.footprint or {}) do
    local k = (y + t[2]) * FLOOR_W + x + t[1]
    if t.only_side then
      if side then
        change[sides] = change[sides] or {}
        change[sides][k * 16 + side.bit] = true
      end
    elseif not t.only_passable then
      change[tiles] = change[tiles] or {}
      change[tiles][k] = true
    end
  end
  return change
end

--! The first thing in the way between two parts of the floor (M.floorParts),
--! with every object of `away` (M.objectChange of them all, taken away): the
--! shortest way from one part to another (or to a target an object stands
--! on), and the first tile on it that an object stands on, or side one
--! closes.
--!return "tile", tile key or "side", side key; nil when no object is in the way
function M.floorBlocker(floor, away)
  local parts, part = M.floorParts(floor)
  local walk, held = floor.walk, floor.held
  local open, join = away.open or {}, away.join or {}
  local held_target = {}
  for _, t in ipairs(floor.targets) do
    if walk[t] == nil then held_target[t] = true end
  end
  local function walkable(k) return walk[k] ~= nil or (open[k] ~= nil and held[k] ~= nil) end
  for p = 1, parts do
    local prev, queue, head = {}, {}, 1
    for k, q in pairs(part) do
      if q == p then
        prev[k] = false
        queue[#queue + 1] = k
      end
    end
    table.sort(queue) -- (the same way every time)
    while head <= #queue do
      local k = queue[head]
      head = head + 1
      local bits = walk[k] or held[k] or 0
      for _, d in ipairs(SIDES) do
        local n = k + d.step
        local through = has_bit(bits, d.bit) or join[k * 16 + d.bit] or join[n * 16 + d.back]
        if prev[n] == nil and walkable(n) and through then
          prev[n] = k
          if (part[n] and part[n] ~= p) or held_target[n] then
            -- Back along the way to part p: its first step out of the part is
            -- through an object (else the two would be one part).
            local a, b = k, n
            while prev[a] do a, b = prev[a], a end
            if walk[b] == nil then return "tile", b end
            for _, e in ipairs(SIDES) do
              if a + e.step == b then
                return "side", join[a * 16 + e.bit] and a * 16 + e.bit or b * 16 + e.back
              end
            end
            return nil
          end
          queue[#queue + 1] = n
        end
      end
    end
  end
  return nil
end

--! (MP_BOT_DIAG) Where the GP's offices, their doctors, the patients and
--! the doctors are, in the log once a month.
function M:diagnose(s)
  local world, hosp = self.bot.world, s.hosp
  local function act(h)
    local a = h.action_queue and h.action_queue[1]
    return a and a.name or "-"
  end
  local function where(h)
    local r = h.tile_x and world:getRoom(h.tile_x, h.tile_y)
    return r and (r.room_info.id .. "#" .. r.id) or (h.tile_x and "corridor" or "nowhere")
  end
  for _, r in pairs(world.rooms) do
    if r.hospital == hosp and r.room_info.id == "gp" then
      local q = r.door and r.door.queue
      local st = r.staff_member
      local inside = 0
      for _ in pairs(r.humanoids or {}) do inside = inside + 1 end
      self.log(fmt("diag gp#%d door %s,%s active %s: doctor %s, inside %d, queue %d (size %d, expected %d,"
          .. " max %s)", r.id, tostring(r.door and r.door.tile_x), tostring(r.door and r.door.tile_y),
          tostring(r.is_active), st and (act(st) .. " fatigue " .. fmt("%.2f", st.attributes.fatigue or 0)) or "none",
          inside, q and q:reportedSize() or -1, q and q:size() or -1, q and q:expectedSize() or -1,
          tostring(q and q.max_size)))
    end
  end
  local pat, gpv, prog, diag, n = {}, {}, 0, 0, 0
  local gp_name
  for _, rt in ipairs(TheApp.rooms) do
    if rt.id == "gp" then gp_name = tostring(rt.name) end
  end
  for _, p in ipairs(hosp.patients or {}) do
    if p.tile_x and not p.dead then
      n = n + 1
      local k = act(p) .. "@" .. where(p):gsub("#%d+", "")
      pat[k] = (pat[k] or 0) + 1
      prog = prog + (p.diagnosis_progress or 0)
      if p.diagnosed then diag = diag + 1 end
      local visits = 0
      for _, room in ipairs(p.treatment_history or {}) do
        if tostring(room) == gp_name then visits = visits + 1 end
      end
      local vk = visits >= 4 and "4+" or tostring(visits)
      gpv[vk] = (gpv[vk] or 0) + 1
    end
  end
  local list = {}
  for k, v in pairs(pat) do list[#list + 1] = k .. "=" .. v end
  table.sort(list)
  local vl = {}
  for k, v in pairs(gpv) do vl[#vl + 1] = k .. ":" .. v end
  table.sort(vl)
  self.log(fmt("diag patients %d, diagnosed %d, progress %.2f; gp visits %s; %s", n, diag,
      n > 0 and prog / n or 0, table.concat(vl, " "), table.concat(list, " ")))
  local docs = {}
  for _, st in ipairs(hosp.staff) do
    if st.humanoid_class == "Doctor" and not st.fired then
      local k = act(st) .. "@" .. where(st):gsub("#%d+", "")
      docs[k] = (docs[k] or 0) + 1
    end
  end
  list = {}
  for k, v in pairs(docs) do list[#list + 1] = k .. "=" .. v end
  table.sort(list)
  self.log("diag doctors: " .. table.concat(list, " "))
end

--------------------------------------------------------------------------------

--! Called from Bot:think twice a second.
--! Off its turn (Bot:hospitalTurn: another bot of its hospital runs it
--! now), once a game day: only what somebody asked this bot for, so that
--! nobody waits a month for it: staff for an ally (M:sendAskedStaff) and a
--! team mate's wishes.
function M:requests()
  if not next(self.wishes) and not next(self.hire_for or {}) then return end
  local day = self.bot:gameDay()
  if day < (self.next_request or 0) then return end
  self.next_request = day + 1
  local s = self:assess()
  self.s = s
  if self:sendAskedStaff(s) or not next(self.wishes) then return end
  self:doProject(s, true)
end

function M:think()
  local bot = self.bot
  local day = bot:gameDay()
  if day < self.next_daily then
    return
  end
  self.next_daily = day + 1
  local s = self:assess()
  self.s = s
  self:daily(s)
  -- Specialists: lent to allies who cannot hire one (a hospital out of the
  -- race or done still helps its team), asked for when it cannot hire one.
  if bot.world.mp_coop then
    self:helpAllies(s)
    -- (Not a bot playing for a person who left: their name asks nobody.)
    if not s.hosp.mp_place and not bot.standin then
      self:askAllies(s)
      self:askForNeeds(s)
    end
    -- The level's requirements, in the team chat.
    self:winChat(s)
    self:rivalWatch(s)
  end
  -- Failing its objectives: a review by the model, and a word to the allies.
  self:rescue(s)
  if s.hosp.mp_place then return end -- out of the race (or won): no more building
  -- (Sharing a person's hospital: once it may answer the faxes, it opens
  -- it too, from mid-January, if the person has not. Jan, 2026-11-28.)
  local person = bot:sharesWithPerson()
  local opens = not person or (bot:mayDo("faxes") and s.day >= OPEN_BY_DAY)
  -- (Its own hospital opens once its desk has a receptionist, on the first
  -- day; the GP's office and its doctor follow. Argus, 2026-11-30.)
  local ready = s.staffed_desks > 0 and (not person or (s.rooms.gp and (s.staff.Doctor or 0) > 0))
  if not s.hosp.opened and ready and opens then
    bot:openHospital()
  end
  if s.month ~= self.last_month then
    self.last_month = s.month
    -- (Prices, the loan and research belong to a person sharing the hospital.)
    if bot:sharesWithPerson() then self.log(self:monthLine(s)) else self:monthly(s) end
    for _, p in ipairs(self:problems(s)) do self.log("problem: " .. p) end
    if (os.getenv("MP_BOT_DIAG") or "") ~= "" then self:diagnose(s) end
    self.next_plan = s.day
  end
  -- Research its allies lack, for free, once in a while.
  if s.day >= (self.next_share or 0) then
    self.next_share = s.day + 7
    self:shareResearch(s)
  end
  -- A fresh plan once a game week (and at each month's start).
  if s.day >= (self.next_plan or 0) and bot:askPlan() then self.next_plan = s.day + 7 end
  self:doProject(s)
end

return M
