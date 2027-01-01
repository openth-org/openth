--[[ Usage: corsix-th --interpreter=scripts/multiplayer/nursery_probe.lua --config-file=...
(CORSIXTH_SOURCE: the checkout; MP_SHOT_DIR: folder for screenshots, optional;
the config needs pregnancy = true)

Plays pregnancy on level 1 (single player): the price, mothers from the door to
the GP, the Nursery and home again, a nurse picked up in the middle of a birth,
a mother sent home in the middle of one, the room edited, a false alarm, a
game saved and loaded while the curtain is closed. Midwives: always some to
hire, called to the Nursery and kept from a ward where others can go, while
other nurses are sent out of the Nursery. Then complicated births:
without a surgeon, with one who is called, picked up, brought by hand, saved and
loaded, and the mother or the room going away meanwhile. MP_PART=births,
midwives or surgeon plays only one part. Prints "NURSERY OK ..."
and exits 0, else "NURSERY FAILED". ]]

local args = {...}
local unpack_args = table.unpack or unpack
local source_dir = assert(os.getenv("CORSIXTH_SOURCE"), "Missing CORSIXTH_SOURCE")
local shot_dir = os.getenv("MP_SHOT_DIR")
assert(loadfile(source_dir .. "/CorsixTH/CorsixTH.lua"))(unpack_args(args))
assert(TheApp.good_install_folder, "Game data was not accepted")
local builder = assert(loadfile(source_dir .. "/scripts/multiplayer/probe_builder.lua"))()

local function fail(why) error("NURSERY: " .. tostring(why), 0) end
local function check(ok, why) if not ok then fail(why) end end

local world, hospital, room, zoom_done
local describe, watched

local function closeWindows()
  local ui = TheApp.ui
  for i = #(ui.windows or {}), 1, -1 do
    local win = ui.windows[i]
    if class.is(win, UIInformation) or class.is(win, UIFax) or class.is(win, UIWatch) or
        class.is(win, UIAnnualReport) then win:close() end
  end
end

local function shot(name)
  if not shot_dir then return end
  local ui = TheApp.ui
  closeWindows()
  if not zoom_done then ui:setZoom(2, false); zoom_done = true end
  ui:scrollMapTo(ui.app.map:WorldToScreen(room.x + room.width / 2, room.y + room.height / 2))
  TheApp:drawFrame()
  TheApp:drawFrame()
  local ok, err = TheApp.video:takeScreenshot(("%s/%s.png"):format(shot_dir, name))
  print(ok and ("SHOT " .. name) or ("SHOT FAILED " .. tostring(err)))
end

--! Tick until `done` returns something, at most `limit` ticks.
local function tickUntil(what, limit, done)
  for n = 1, limit do
    local result = done()
    if result then return result, n end
    TheApp:onTick()
    if n % 200 == 0 then
      closeWindows()
      -- (Nobody answers their pay requests here: unhappy staff would all quit.)
      for _, staff in ipairs(hospital.staff) do staff.attributes.happiness = 1 end
    end
  end
  fail("waited too long: " .. what .. (watched and ": " .. describe(watched) or ""))
end

--!param complicated (boolean) Whether she needs a surgeon (never by chance here).
local function newMother(diagnosed, complicated)
  local mother = world:newEntity("Patient", 2, 1)
  mother.complicated_birth = complicated or false
  mother:setDisease(TheApp.diseases.pregnant)
  mother:setNextAction(SpawnAction("spawn", world.spawn_points[1]))
  mother:setHospital(hospital)
  if diagnosed then
    mother.diagnosis_progress = 1
    mother:setDiagnosed()
    mother.action_queue[2] = nil
    mother:queueAction(SeekRoomAction("nursery"):enableTreatmentRoom())
  end
  return mother
end

local function bedOf(mother)
  return mother.user_of
end

local function stage(mother)
  local action = mother.action_queue[1]
  return action and action.birth_stage
end

function describe(mother)
  local names = {}
  for i, action in ipairs(mother.action_queue) do
    names[i] = action.name .. (action.birth_stage and (":" .. action.birth_stage .. ":" .. action.remaining_work) or "")
  end
  local inside = 0
  for _ in pairs(room.humanoids) do inside = inside + 1 end
  for _, staff in ipairs(hospital.staff) do
    if staff.humanoid_class == "Nurse" then
      local todo = {}
      for i, action in ipairs(staff.action_queue) do todo[i] = action.name .. (action.is_leaving and "(leaving)" or "") end
      local where = staff:getRoom()
      print("  nurse", staff.tile_x, staff.tile_y, where and where.room_info.id or "-", table.concat(todo, " "),
          "fatigue " .. tostring(staff.attributes.fatigue), "on_call " .. tostring(staff.on_call ~= nil),
          "dealing " .. tostring(staff.dealing_with_patient), "resting " .. tostring(staff.going_to_staffroom),
          "idle " .. tostring(staff:isIdle()))
    end
  end
  return ("%s at %s,%s, queue %d, inside %d, nurses %d, birth %s, home %s"):format(table.concat(names, " "),
      tostring(mother.tile_x), tostring(mother.tile_y), room.door.queue:size(), inside, room:getStaffMember() and 1 or 0,
      tostring(room.birth), tostring(mother.going_home))
end

--! Her bump is seen until the baby is there, and nothing of it stays behind.
local function checkBump(mother, seen, why)
  check((mother.bump ~= nil and mother.bump.load == "maternity_bump") == seen,
      (seen and "no bump " or "still a bump ") .. why)
end

--! She walks home with her baby in a sling, or without one.
local function checkSling(mother, seen, why)
  local found = false
  for _ = 1, 150 do
    TheApp:onTick()
    if mother.bump and mother.bump.load == "maternity_sling" then found = true end
  end
  check(found == seen, (seen and "no baby in a sling " or "a baby in a sling ") .. why)
end

local function closedCurtain(mother)
  watched = mother
  return tickUntil("the curtain", 20000, function()
    return stage(mother) == "birth" and bedOf(mother) and bedOf(mother):isCurtainClosed() and bedOf(mother)
  end)
end

--! The curtain is pulled, or folded back, picture by picture.
local function pulledCurtain(bed, closing)
  local pictures, last = 0, nil
  tickUntil(closing and "the curtain to be pulled" or "the curtain to be folded back", 20000, function()
    if bed.curtain and not bed:isCurtainClosed() and bed.curtain ~= last then
      check(not last or (bed.curtain > last) == closing, "the curtain goes the wrong way")
      pictures, last = pictures + 1, bed.curtain
    end
    if closing then return bed:isCurtainClosed() end
    return not bed.curtain
  end)
  check(pictures == 11, "the curtain moved in " .. pictures .. " pictures")
end

local function allNursesSeen(why)
  for _, nurse in ipairs(hospital.staff) do
    if nurse.humanoid_class == "Nurse" and nurse:getCurrentAction().name ~= "assist_birth" then
      check(nurse.th:isVisible(), "a nurse stays unseen " .. why)
    end
  end
end

local function isNursery(r) return r.room_info.id == "nursery" end

local function newSurgeon(x, y)
  builder.hire(world, "Doctor", x, y)
  local surgeon = hospital.staff[#hospital.staff]
  surgeon.profile.is_surgeon = 1.0
  return surgeon
end

--! The surgeon is out of the nursery, in white, seen, and nobody calls for one.
local function surgeonFree(surgeon, why)
  for _ = 1, 400 do TheApp:onTick() end
  check(surgeon:getRoom() ~= room, "the surgeon stays in the nursery " .. why)
  check(surgeon.humanoid_class == "Doctor", "the surgeon stays green " .. why)
  check(surgeon.th:isVisible(), "the surgeon stays unseen " .. why)
  check(not surgeon.dealing_with_patient, "the surgeon still has a patient " .. why)
  check(not room.emergency, "an emergency goes on " .. why)
  local calls = world.dispatcher.call_queue[room]
  check(not (calls and calls.birth), "a surgeon is still called " .. why)
end

local function alarm(mother)
  watched = mother
  return tickUntil("the alarm", 20000, function()
    return room.emergency and room.emergency.patient == mother and bedOf(mother).alarm and bedOf(mother)
  end)
end

local function atBed(surgeon)
  return tickUntil("the surgeon behind the curtain", 20000, function()
    return surgeon:getCurrentAction().name == "assist_birth" and not surgeon.th:isVisible()
  end)
end

local function isMidwife(profile) return profile.is_midwife == 1.0 end

local function midwives(x0, y0)
  -- To be hired: one nurse in four, but two at least in every month.
  local found = 0
  for _ = 1, 2000 do
    local profile = StaffProfile(world, "Nurse", _S.staff_class.nurse)
    profile:randomise(1)
    if isMidwife(profile) then found = found + 1 end
  end
  print(("%d of 2000 nurses are midwives"):format(found))
  check(found > 420 and found < 580, "too many or too few midwives")
  for month = 1, 60 do
    world:makeAvailableStaff(month)
    local here = 0
    for _, profile in ipairs(world.available_staff.Nurse) do
      if isMidwife(profile) then
        here = here + 1
        local wage = profile.wage
        profile.is_midwife = nil
        check(wage == profile:getFairWage() + 20, "a midwife earns " .. wage)
        profile.is_midwife = 1.0
      end
    end
    check(here >= 2, "only " .. here .. " midwives to hire in month " .. month)
  end
  world:makeAvailableStaff(1)
  local missing = hospital:checkDiseaseRequirements("pregnant")
  check(missing and missing.staff.Midwife == 2, "no midwives are asked for")
  local _, _, title = world:getRoomNameAndRequiredStaffName("nursery")
  check(tostring(title):find("Midwife"), "they are called " .. tostring(title))

  -- Others are not called, and cannot stay.
  local plain = {}
  for i = 1, 2 do plain[i] = builder.hire(world, "Nurse", x0 + i, y0 + 4) end
  local mother = newMother(true)
  mother.diagnosis_progress = 1.2
  watched = mother
  -- (She waits, and the player is told whom to hire.)
  local fax = tickUntil("the fax", 20000, function() return mother.message end)
  check(tostring(fax[3].text):find("Midwife"), "the fax says " .. tostring(fax[3].text))
  print("fax: " .. tostring(fax[3].text):gsub("^.*value:", ""))
  for _ = 1, 600 do TheApp:onTick() end
  check(not stage(mother) and not plain[1].on_call and not plain[2].on_call, "other nurses are called")
  builder.ui_hire(world, x0, y0, "Nurse@nursery", print, function(profile) return not isMidwife(profile) and 1 or nil end)
  local hired = hospital.staff[#hospital.staff]
  check(hired.humanoid_class == "Nurse" and not isMidwife(hired.profile), "no other nurse was hired")
  check(hired:getRoom() == room, "the nurse is not in the nursery")
  tickUntil("the other nurse to leave", 2000, function() return not hired:getRoom() end)

  -- Two of them come by themselves, in rose.
  local own = {}
  for i = 1, 2 do own[i] = builder.hire(world, "Midwife", x0 + i, y0 + 4) end
  tickUntil("the mother going home", 30000, function() return mother.going_home end)
  check(mother.cured, "no baby with two midwives")
  for i = 1, 2 do
    check(own[i]:getRoom() == room, "a midwife left the nursery")
    check(flag_isset(own[i].animation_flags, DrawFlags.AltPalette2), "a midwife is not in rose")
    check(not flag_isset(plain[i].animation_flags, DrawFlags.AltPalette2), "another nurse is in rose")
  end

  -- On a ward: a midwife may work there, but others who are free go first.
  local x, y = builder.find_free_rect(world, x0, y0, 6, 6, 40)
  local ward = x and builder.build_room(world, "ward", x, y, 6, 6)
  check(ward, "no ward")
  local third = builder.hire(world, "Midwife", x + 6, y + 6)
  for _ = 1, 50 do TheApp:onTick() end
  local dispatcher = CallsDispatcher
  check(dispatcher.verifyStaffForRoom(ward, "Nurse", third), "a midwife cannot be called to a ward")
  check(not dispatcher.verifyStaffForRoom(room, "Midwife", plain[1]), "another nurse can be called to the nursery")
  check(dispatcher.getPriorityForRoom(ward, "Nurse", third) > dispatcher.getPriorityForRoom(ward, "Nurse", plain[1]),
      "a midwife goes to a ward first")
  check(ward:staffFitsInRoom(third) and ward:staffFitsInRoom(plain[1]), "a nurse does not fit on a ward")
  check(room:staffMeetsRoomRequirements(third) and not room:staffFitsInRoom(plain[1]), "who fits in the nursery")
end

local function surgeonBirths(x0, y0)
  for _, staff in ipairs(hospital.staff) do
    if staff.profile.is_surgeon then staff.profile.is_surgeon = 0 end
  end
  local maternity = corsixth.require("maternity")
  check(maternity.complicationRisk(hospital) == 25, "the risk is not 25% at first")
  local bed_type = TheApp.objects.nursery_bed
  local progress = hospital.research.research_progress[bed_type]
  check(progress, "the bed cannot be researched")
  for _ = 1, 3 do hospital.research:improveMachine(bed_type) end -- (strength, cost, strength)
  check(maternity.complicationRisk(hospital) == 15, "research does not lower the risk")
  for _ = 1, 9 do hospital.research:improveMachine(bed_type) end
  check(maternity.complicationRisk(hospital) == 5, "the risk is not 5% at last")

  -- Nobody can come: the nurses manage alone.
  local casebook = hospital.disease_casebook.pregnant
  local deaths, not_cured = hospital.num_deaths, hospital.not_cured
  local mother = newMother(true, true)
  local credit = casebook.reputation_account.credit -- (after her diagnosis counted)
  mother.diagnosis_progress = 1.2
  closedCurtain(mother)
  local start = world:date():clone()
  local bed = alarm(mother)
  print("alarm after " .. start:tostring() .. " to " .. world:date():tostring())
  check(bed.curtain, "the curtain is open at the alarm")
  for _ = 1, 12 do TheApp:onTick() end
  shot("s1-alarm")
  local earned, called = casebook.money_earned, world:date():clone()
  tickUntil("the time to run out", 20000, function() return mother.unattended_birth end)
  print("no surgeon: " .. called:tostring() .. " to " .. world:date():tostring())
  check(not bed.alarm, "the sign stays when nobody is waited for")
  check(not (world.dispatcher.call_queue[room] or {}).birth, "a surgeon is still called too late")
  tickUntil("the baby without a surgeon", 20000, function() return bed.cot == "baby" end)
  print("the baby: " .. world:date():tostring())
  tickUntil("the mother going home", 5000, function() return mother.going_home end)
  check(casebook.money_earned == earned, "she paid without a surgeon")
  check(not mother.cured and hospital.not_cured == not_cured + 1 and hospital.num_deaths == deaths,
      "a birth without a surgeon is not counted as not cured")
  check(casebook.reputation_account.credit == credit - 1, "the reputation does not suffer")
  checkBump(mother, false, "after a birth without a surgeon")
  checkSling(mother, true, "after a birth without a surgeon")

  -- A surgeon is called from the corridor.
  local surgeon = newSurgeon(x0 + 1, y0 + 4)
  mother = newMother(true, true)
  mother.diagnosis_progress = 1.2
  bed = alarm(mother)
  called = world:date():clone()
  tickUntil("the surgeon in the nursery", 20000, function()
    check(room.emergency and not room.emergency.closed, "the surgeon is not waited for any more")
    return room.emergency.surgeon == surgeon
  end)
  for _ = 1, 10 do TheApp:onTick() end
  shot("s2-surgeon")
  atBed(surgeon)
  print("the surgeon came: " .. called:tostring() .. " to " .. world:date():tostring())
  check(not bed.alarm, "the sign stays with the surgeon at the bed")
  check(surgeon.humanoid_class == "Surgeon", "the surgeon is not in green")
  shot("s3-behind")
  earned = casebook.money_earned
  tickUntil("the baby with a surgeon", 20000, function() return bed.cot == "baby" end)
  check(surgeon.th:isVisible() and surgeon.humanoid_class == "Surgeon", "the surgeon is not seen in green")
  shot("s4-baby")
  tickUntil("the mother going home", 5000, function() return mother.going_home end)
  check(mother.cured and casebook.money_earned > earned, "the mother is not cured, or did not pay")
  surgeonFree(surgeon, "after the birth")

  -- Picked up in the middle, and brought back by hand.
  mother = newMother(true, true)
  mother.diagnosis_progress = 1.2
  bed = alarm(mother)
  atBed(surgeon)
  surgeon:setNextAction(PickupAction(world.ui), true)
  tickUntil("the alarm again", 2000, function() return bed.alarm end)
  check(surgeon.humanoid_class == "Doctor", "a surgeon in the hand is green")
  local hand = world.ui:getWindow(UIPlaceStaff)
  check(hand, "the surgeon is not in the player's hand")
  hand.tile_x, hand.tile_y = room:getEntranceXY(true)
  hand:onMouseUp("left", 0, 0)
  atBed(surgeon)

  -- Saved and loaded with the surgeon behind the curtain.
  local function saveAndLoad()
    local path = (shot_dir or os.getenv("TMPDIR") or ".") .. "/surgeon-probe.sav"
    local mother_id, surgeon_id
    for i, e in ipairs(world.entities) do
      if e == mother then mother_id = i end
      if e == surgeon then surgeon_id = i end
    end
    world.spawnPatient = nil
    SaveGameFile(path)
    LoadGameFile(path)
    world = TheApp.world
    hospital = world.hospitals[1]
    world.spawnPatient = function() end
    mother, surgeon = world.entities[mother_id], world.entities[surgeon_id]
    for _, r in pairs(world.rooms) do if isNursery(r) then room = r end end
  end
  saveAndLoad()
  check(room.emergency and room.emergency.surgeon == surgeon, "no surgeon after loading")
  tickUntil("the mother going home after loading", 20000, function() return mother.going_home end)
  check(mother.cured, "the mother is not cured after loading")
  surgeonFree(surgeon, "after loading")

  -- Saved and loaded while the surgeon is on the way.
  mother = newMother(true, true)
  mother.diagnosis_progress = 1.2
  alarm(mother)
  check(surgeon.on_call and surgeon:getRoom() ~= room, "the surgeon is not on the way")
  saveAndLoad()
  check(surgeon.on_call and bedOf(mother).alarm, "the call is gone after loading")
  atBed(surgeon)
  tickUntil("the mother going home after the call was loaded", 20000, function() return mother.going_home end)
  check(mother.cured, "the mother is not cured after the call was loaded")
  surgeonFree(surgeon, "after the call was loaded")

  -- The mother goes home while the surgeon is on the way.
  mother = newMother(true, true)
  alarm(mother)
  mother:goHome("kicked")
  for _ = 1, 60 do TheApp:onTick() end
  surgeonFree(surgeon, "after the mother left")

  -- The room is edited with the surgeon at the bed.
  mother = newMother(true, true)
  mother.diagnosis_progress = 1.2
  alarm(mother)
  atBed(surgeon)
  room:tryToEdit()
  tickUntil("the room to empty", 20000, function() return not next(room.humanoids) end)
  surgeonFree(surgeon, "after the room was edited")
  local edit = world.ui:getWindow(UIEditRoom)
  check(edit, "the editor did not open")
  edit:confirm(true)
  tickUntil("the mother going home after the edit", 30000, function() return mother.going_home end)
  check(mother.cured, "the mother is not cured after the edit")
  surgeonFree(surgeon, "at the end")
end

local ok, err = pcall(function()
  TheApp:loadLevel(1, "full")
  world = TheApp.world
  hospital = world.hospitals[1]
  hospital.balance = 500000
  local disease = world.available_diseases.pregnant
  check(disease, "no pregnancy on the level")
  check(disease.cure_price == 1000, "a birth costs " .. tostring(disease.cure_price))
  local x0, y0 = builder.setup_scenario(world, "busy")
  check(hospital.room_discoveries.nursery, "the nursery cannot be built")
  local x, y = builder.find_free_rect(world, x0, y0, 9, 7, 40)
  check(x, "no space for a nursery")
  local why
  room, why = builder.build_room(world, "nursery", x, y, 9, 7)
  check(room, "the nursery was not built: " .. tostring(why))
  -- (Two more beds, each standing another way.)
  local free = {north = "east", east = "south", south = "west", west = "north"}
  local count, turn = 1, "south"
  for ty = y, y + 6 do
    for tx = x, x + 8 do
      if count < 3 then
        local ui = world.ui
        local placer = UIPlaceObjects(ui, {{object = TheApp.objects.nursery_bed, qty = 1}}, false)
        placer.room = room
        ui:addWindow(placer)
        placer:setActiveIndex(1)
        placer:setOrientation(turn)
        placer.anims = placer.anims or TheApp.anims
        placer:setBlueprintCell(tx, ty)
        if placer.object_blueprint_good and world:getRoom(tx, ty) == room then
          placer:placeObject()
          count, turn = count + 1, free[turn]
        end
        if not placer.closed then placer:close() end
      end
    end
  end
  room:roomFinished()
  print("beds " .. room.maximum_patients .. ", nurses " .. room.maximum_staff.Midwife)
  world:setSpeed("Max speed")
  world.spawnPatient = function() end
  shot("1-empty")
  local part = os.getenv("MP_PART")
  if part == "midwives" then return midwives(x0, y0) end
  for i = 1, 3 do builder.hire(world, "Midwife", x0 + i, y0 + 4) end
  if part == "surgeon" then return surgeonBirths(x0, y0) end

  -- From the door by the GP to the nursery and home.
  local first = newMother(false)
  local _, n = tickUntil("a mother in bed", 60000, function() return stage(first) end)
  checkBump(first, true, "in bed")
  local date0 = world:date():clone()
  print(("in bed after %d ticks, diagnosed %.2f"):format(n, first.diagnosis_progress))
  shot("2-labour")
  tickUntil("labour in bed", 20000, function() return first.action_queue[1].remaining_work < 90 or stage(first) ~= "labour" end)
  shot("2-labour")
  tickUntil("nurses on their way", 20000, function() return stage(first) == "birth" end)
  tickUntil("the first nurse at the bed", 2000, function()
    return room.birth and room.birth.helpers[1]:getCurrentAction().name == "assist_birth"
  end)
  shot("3-nurses")
  local bed = bedOf(first)
  pulledCurtain(bed, true)
  for _ = 1, 40 do TheApp:onTick() end
  shot("4-curtain")
  first.diagnosis_progress = 1.2 -- (a sure success)
  tickUntil("the baby", 5000, function() return bed.cot == "baby" end)
  pulledCurtain(bed, false)
  allNursesSeen("after a birth")
  for _ = 1, 8 do TheApp:onTick() end
  checkBump(first, false, "after the birth")
  shot("5-baby")
  local casebook = hospital.disease_casebook.pregnant
  local earned, cured = casebook.money_earned, hospital.num_cured
  tickUntil("the mother going home", 5000, function() return first.going_home end)
  check(first.cured and hospital.num_cured > cured, "the mother is not cured")
  check(bed.cot == "empty" and not bed.curtain, "the cot is not free again")
  checkSling(first, true, "after a birth")
  print(("home after %s to %s, paid %d"):format(date0:tostring(), world:date():tostring(), casebook.money_earned - earned) ..
      (first.insurance_company and " (insured)" or ""))

  -- A nurse is picked up in the middle of a birth.
  local second = newMother(true)
  bed = closedCurtain(second)
  local work = second.action_queue[1].remaining_work
  local nurse = room.birth.helpers[1]
  nurse:setNextAction(PickupAction(world.ui), true)
  for _ = 1, 30 do TheApp:onTick() end
  check(not room.birth or room.birth.helpers[1] ~= nurse and room.birth.helpers[2] ~= nurse,
      "the birth goes on with the nurse in the player's hand")
  check(room.birth or not bed:isCurtainClosed(), "the curtain stays closed without a birth")
  local hand = world.ui:getWindow(UIPlaceStaff)
  check(hand, "the nurse is not in the player's hand")
  hand.tile_x, hand.tile_y = x0 + 1, y0 + 4
  hand:onMouseUp("left", 0, 0)
  for _ = 1, 30 do TheApp:onTick() end
  check(not nurse.pickup and nurse.th:isVisible(), "the nurse put down is unseen")
  allNursesSeen("after one was picked up")
  bed = closedCurtain(second)
  check(second.action_queue[1].remaining_work <= work, "the birth began again from nothing")

  -- Saved and loaded with the curtain closed.
  local path = (shot_dir or os.getenv("TMPDIR") or ".") .. "/nursery-probe.sav"
  local id
  for i, e in ipairs(world.entities) do if e == second then id = i end end
  world.spawnPatient = nil -- (a test's function cannot be saved)
  SaveGameFile(path)
  LoadGameFile(path)
  world = TheApp.world
  hospital = world.hospitals[1]
  world.spawnPatient = function() end
  second = world.entities[id]
  for _, r in pairs(world.rooms) do if r.room_info.id == "nursery" then room = r end end
  check(stage(second) == "birth" and bedOf(second).curtain, "the birth is not going on after loading")
  checkBump(second, true, "after loading")
  shot("6-loaded")
  second.diagnosis_progress = 1.2
  tickUntil("the second baby", 20000, function() return bedOf(second).cot == "baby" end)
  for _ = 1, 40 do TheApp:onTick() end
  check(bedOf(second).curtain and not bedOf(second):isCurtainClosed(), "the curtain is not being folded back")
  -- Saved and loaded again while it is folded back.
  for i, e in ipairs(world.entities) do if e == second then id = i end end
  world.spawnPatient = nil
  SaveGameFile(path)
  LoadGameFile(path)
  world = TheApp.world
  hospital = world.hospitals[1]
  world.spawnPatient = function() end
  second = world.entities[id]
  for _, r in pairs(world.rooms) do if r.room_info.id == "nursery" then room = r end end
  tickUntil("the second mother going home", 20000, function() return second.going_home end)
  check(second.cured, "the second mother is not cured")

  -- A false alarm: nobody dies.
  local deaths, not_cured = hospital.num_deaths, hospital.not_cured
  local third = newMother(true)
  closedCurtain(third)
  third.isTreatmentEffective = function() return false end
  tickUntil("the false alarm", 20000, function() return third.going_home end)
  checkBump(third, false, "after a false alarm")
  checkSling(third, false, "after a false alarm")
  check(hospital.num_deaths == deaths and not third.cured and hospital.not_cured == not_cured + 1,
      "a false alarm is not counted as not cured")

  -- Sent home in the middle of a birth.
  local fourth = newMother(true)
  bed = closedCurtain(fourth)
  fourth:goHome("kicked")
  for _ = 1, 60 do TheApp:onTick() end
  check(not bed.curtain and bed.cot == "empty", "the curtain stays closed for a mother who left")
  checkBump(fourth, true, "on the way home without a birth")
  allNursesSeen("after the mother left")

  -- The room edited in the middle of a birth: everybody goes out.
  local fifth = newMother(true)
  bed = closedCurtain(fifth)
  room:tryToEdit()
  tickUntil("the room to empty", 20000, function() return not next(room.humanoids) end)
  check(not bed.curtain, "the curtain stays closed in an edited room")
  check(not room.birth, "a birth goes on in an empty room")
  for _ = 1, 10 do TheApp:onTick() end
  allNursesSeen("after the room was edited")
  local edit = world.ui:getWindow(UIEditRoom)
  check(edit, "the editor did not open")
  -- A bed is picked up, turned and put down again: its cot goes with it.
  local moved
  for object in pairs(world:findAllObjectsNear(room:getEntranceXY(true))) do
    if object.object_type.id == "nursery_bed" and object ~= bed and (not moved or object.tile_y > moved.tile_y) then
      moved = object
    end
  end
  check(moved and moved.cot_sprite, "no bed to move")
  moved:onClick(world.ui, "right")
  check(moved.picked_up and not moved.cot_sprite, "the cot stays when its bed is picked up")
  shot("7-hand")
  local placed
  for _, turn_to in ipairs({"west", "north", "east", "south"}) do
    if turn_to ~= moved.direction and not placed then
      edit:setOrientation(turn_to)
      for ty = room.y, room.y + room.height - 1 do
        for tx = room.x, room.x + room.width - 1 do
          if not placed then
            edit:setBlueprintCell(tx, ty)
            if edit.object_blueprint_good then
              edit:placeObject()
              placed = turn_to
            end
          end
        end
      end
    end
  end
  check(placed and moved.direction == placed and moved.cot_sprite and not moved.picked_up,
      "the bed was not put down turned with its cot")
  shot("8-moved")
  edit:confirm(true)
  check(room.is_active, "the edited room is not open again")
  fifth.diagnosis_progress = 1.2
  tickUntil("the fifth mother going home", 30000, function() return fifth.going_home end)
  check(fifth.cured, "the fifth mother is not cured")

  -- Ill for too long outside: she goes home too.
  deaths = hospital.num_deaths
  local sixth = newMother(false)
  for _ = 1, 20 do TheApp:onTick() end
  sixth:setToDying()
  tickUntil("the sixth mother going home", 3000, function() return sixth.going_home end)
  check(hospital.num_deaths == deaths, "a mother died")

  -- A busy time: many mothers, nurses who get tired.
  local before = hospital.num_cured
  local mothers = {}
  for i = 1, 8 do mothers[i] = newMother(true); mothers[i].diagnosis_progress = 1.2 end
  local started, reported = world:date(), 0
  for n = 1, 60000 do
    TheApp:onTick()
    if n % 200 == 0 then
      closeWindows()
      for _, staff in ipairs(hospital.staff) do staff.attributes.happiness = 1 end
    end
    if n % 1000 == 0 and os.getenv("MP_VERBOSE") then print(world:date():tostring(), describe(mothers[1])) end
    local cured_now = hospital.num_cured - before
    if cured_now > reported then
      reported = cured_now
      print(("  %d cured by %s (from %s)"):format(cured_now, world:date():tostring(), started:tostring()))
    end
    if cured_now >= 8 then break end
  end
  for i, mother in ipairs(mothers) do
    if not mother.cured then
      print("not cured: mother", i, mother.going_home, mother.diagnosis_progress, mother.attributes and
          mother.attributes.health, describe(mother))
    end
  end
  print(("busy: %d deaths, %d not cured"):format(hospital.num_deaths, hospital.not_cured))
  check(hospital.num_cured >= before + 8, "the nursery does not keep up")
  if part ~= "births" then
    surgeonBirths(x0, y0)
    print("(the midwives: with MP_PART=midwives)")
  end
end)
if not ok then
  print("NURSERY FAILED: " .. tostring(err))
  os.exit(1)
end
print("NURSERY OK")
os.exit(0)
