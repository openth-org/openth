--[[ Copyright (c) 2010-2024 Manuel "Roujin" Wolf, Edvin "Lego3" Linge, MandrakeHorse, lewri et al.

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

Font("cp437")
Language("English", "English", "en", "eng")
Inherit("original_strings", 0)
IsArabicNumerals(true)

--Note: All strings should use a single space after full-stops. Only exception is level descriptions.
-------------------------------  OVERRIDE  ----------------------------------
adviser.warnings.money_low = "Your money is getting low!" -- Funny. Exists in German translation, but not existent in english?
tooltip.graphs.reputation = "Toggle reputation" -- Incorrectly said "toggle hospital value"
tooltip.status.close = "Close status window" -- Incorrectly said "close overview window"

-- tooltip.staff_list.next_person, prev_person is rather next/prev page (also in german, maybe more languages?)
tooltip.staff_list.next_person = "Show next page"
tooltip.staff_list.prev_person = "Show previous page"
tooltip.status.reputation = "Your Reputation should not be less than %d. Currently it's %d"
tooltip.status.balance = "Your bank balance should not be less than %d. Currently it's %d"

-- The originals of these two contain one space too much
fax.emergency.cure_not_possible_build = "You will need to build a %s"
fax.emergency.cure_not_possible_build_and_employ = "You will need to build a %s and employ a %s"
fax.emergency.num_disease = "There are %d people with %s and they require immediate attention."
adviser.goals.lose.kill = "Kill another %d patients to lose the level!"

-- Improve tooltips in staff window to mention hidden features
tooltip.staff_window.face = "This person's face - click to open management screen"
tooltip.staff_window.center_view = "Left click to zoom to staff, right click to cycle through staff members"

-- Improve tooltips in Build Rooms menu
tooltip.rooms.inflation = "A Doctor uses the Inflation Room to cure patients with Bloaty Head"
tooltip.rooms.tongue_clinic = "A Doctor uses the Slack Tongue Clinic to cure Slack Tongue"
tooltip.rooms.fracture_clinic = "A Nurse uses the Fracture Clinic to repair Fractured Bones"
tooltip.rooms.hair_restoration = "A Doctor uses the Hair Restoration Room to cure Baldness"
tooltip.rooms.decontamination = "A Doctor uses the Decontamination Shower to cure Serious Radiation"
tooltip.rooms.ward = "Wards are useful for both diagnosis and treatment. Patients are sent here for observation and also prepare for operations in a Ward with a Nurse"
tooltip.rooms.nursery = "Expectant mothers give birth in the Nursery. It needs two Midwives, each with a desk, and sometimes a Surgeon"
tooltip.rooms.research_room = "Doctors with Research skills can discover new drugs and machines in the Research Dept"
tooltip.objects.reception_desk = "Reception Desk: requires a Receptionist who directs patients to the GP's office"

-- Improve tooltips in Research Screen
tooltip.research.cure_dec = "Decrease Cure research percentage"
tooltip.research.cure_inc = "Increase Cure research percentage"
tooltip.research.diagnosis_dec = "Decrease Diagnosis research percentage"
tooltip.research.diagnosis_inc = "Increase Diagnosis research percentage"
tooltip.research.drugs_dec = "Decrease Drugs research percentage"
tooltip.research.improvements_dec = "Decrease Improvements research percentage"
tooltip.research.improvements_inc = "Increase Improvements research percentage"
tooltip.research.specialisation_dec = "Decrease Specialisation research percentage"
tooltip.research.specialisation_inc = "Increase Specialisation research percentage"

-- These strings are missing in some versions of TH (unpatched?)
confirmation.restart_level = "Are you sure you want to restart the level?"
-- TODO adviser.multiplayer.objective_completed
-- TODO adviser.multiplayer.objective_failed

-- Replace Billy Savile
-- this is only relevant to the English game so does not need adding
-- in other language files
vip_names = {
 [6] = "Sir Lancelot Spratt",
}

-- An override for the squits becoming the the squits see issue 1646
adviser.research.drug_improved_1 = "%s drug has been improved by your Research Department."

-- Disease overrides where there are typos
diseases.golf_stones.cure = "Cure - These must be removed by an operation requiring two Surgeons."
diseases.ruptured_nodules.cure = "Cure - Two qualified Surgeons must remove the nodules using steady hands."
diseases.slack_tongue.cause = "Cause - Chronic over-discussion of soap operas."
diseases.slack_tongue.cure = "Cure - The tongue is placed in the Slicer Machine and removed quickly, efficiently, and painfully."
diseases.the_squits.cure = "Cure - A glutinous mix of stringy pharmaceutical chemicals solidify the patient's innards."
diseases.bloaty_head.cure = "Cure - The swollen head is popped, then re-inflated to the correct PSI using a clever machine."

diseases.pregnancy.cure = "Cure - Two Midwives draw the curtain round the mother's bed in the Nursery. The baby is washed, put in a cot and presented to her. If there are complications, a Surgeon has to come quickly."

-- OpenTH's own room
rooms_short.nursery = "Nursery"
rooms_long.nursery = "Nursery"
room_descriptions.nursery = {
  [1] = "Nursery//",
  [2] = "Expectant mothers come to the Nursery to have their babies. Every bed has a cot beside it. When her time comes, two Midwives go to the mother and draw the curtain, and a little later there is a baby in the cot. Some births are complicated: then a Surgeon has to hurry to the Nursery. Research on the bed makes this less common.//",
  [3] = "The Nursery requires two Midwives, each with a desk, and a sink. Midwives are Nurses with a special skill: look for the baby's bottle when you hire. Keep a Surgeon free for complicated births. It must be at least 6x6 in size.",
}
object.nursery_bed = "Bed with cot"
tooltip.objects.nursery_bed = "Bed with cot: for a mother and her baby"
adviser.room_requirements.nursery_need_two_midwives = "You need two Midwives in the Nursery before a baby can be born there. They are the Nurses with a baby's bottle among their skills."
adviser.room_requirements.nursery_need_surgeon = "Hire a Surgeon too. Some births in the Nursery are complicated, and the Midwives will need help."
adviser.warnings.nursery_surgeon_needed = "A complicated birth! A Surgeon is needed in the Nursery. If none comes, bring one there quickly."
adviser.warnings.nursery_no_surgeon = "A complicated birth in the Nursery, and you have no Surgeon! Hire one quickly."
adviser.warnings.nursery_surgeon_too_late = "No Surgeon came to the Nursery in time. The Midwives will manage, but the mother won't pay, and your reputation will suffer."

-- Rooms overrides where there are typos
room_descriptions.inflation[2] = "Patients with the painful-yet-humorous condition of Bloaty Head must come to the Inflation Clinic, where the overlarge cranium will be popped and instantly re-inflated to the correct pressure.//"
room_descriptions.staff_room[2] = "Your staff get tired as they carry out their jobs. They require this room to relax and refresh themselves. Tired staff slow down, demand more money, and will eventually quit. They also make more mistakes. Building a staff room with plenty for them to do is very worthwhile. Make sure there is room for several staff members at one time. "

-- Staff description overrides where there are typos
staff_descriptions.bad[14] = "Sly, cunning, and subversive. "
staff_descriptions.misc[11] = "Distils whisky. "

-- Correction to a pay rise prompt with typos
pay_rise.regular[1] = "I'm totally frazzled. I need a good rest, plus a rise of %d if you don't want to see me jack in this poxy job."

-- Level description overrides where there are typos. Note: This is the only portion of the game that SHOULD use double space after fullstops etc.
introduction_texts.level17 = " Last word of warning - keep a keen eye on your Reputation - this is what will attract the patients from far and wide to your establishment.  If you don't kill too many people and keep them reasonably happy you shouldn't have too much trouble on this level!// You're on you own now.  Good luck and all that."
introduction_texts.level11 = " You've been given the chance to build the ultimate in hospitals.  This is an exceedingly prestigious area, and the Ministry would like to see the best possible hospital.  We'll be expecting you to make big money, have a superbly high reputation and cover every possible eventuality.  It's an important job, this.  You'll have to be something special to pull it off.  Note, too, that there have been sightings of UFOs in the area.  Make sure your staff are prepared for some unexpected visitors.  Your hospital will need to be worth $240,000, you'll need $500,000 in the bank, and your reputation will need to be 700."
introduction_texts.level9 = " Having filled the Ministry's bank account and paid for a new limousine for the Minister himself, you can now get back to creating a caring, well-run hospital for the benefit of the unwell and needy.  You can expect a lot of different problems to crop up here.  If you have enough well-trained staff and rooms, you should have all the angles covered.  Your hospital will need to be worth $200,000, and you'll need $400,000 in the bank.  Any less and you won't be able to finish the level."
introduction_texts.level16 = " Once you have diagnosed some of the patients you will need to build treatment facilities and clinics to cure them - a good one to start off with is the Pharmacy.  You'll also need a Nurse to dispense the various drugs in the Pharmacy."
introduction_texts.level10 = " As well as covering all the illnesses which crop up in this neck of the woods, the Ministry request that you spend some time concentrating on the efficiency of your drugs.  There have been some complaints from Ofsick, the Health Watchdog, so in order to look good you must make sure all your drugs are extremely efficient.  Also, make sure your hospital is above reproach as well. Keep those deaths down.  As a hint, you might like to keep space free for a Jelly Vat.  Develop all your drugs to at least 80 per cent efficiency, get a reputation of 650 and stash $500,000 in the bank to win."
introduction_texts.level12 = " You've got the mother of all challenges now.  Impressed with your success, the Ministry has got the top job for you; they want someone to build another ultimate hospital, make a vast amount of dosh and have an incredible reputation.  You'll also be expected to buy all the land you can, cure everything (and we mean everything) and win all the awards.  Think you're up to it?  Earn $650,000, cure 750 people, and get a reputation of 800 to win this one."
introduction_texts.level15 = " Okay that's the basic mechanics of putting a hospital together.// Your Doctors are going to need all the help they can get to diagnose some of these patients.  You can assist them by building another diagnosis facility such as the General Diagnosis Room."
-- A small error in the introduction text of level 2
introduction_texts.level2 = " There is a greater variety of ailments in this area.  Set up your hospital to deal with more patients, " ..
                            "and plan to build a Research Department.  Remember to keep your establishment clean, and try to get your " ..
                            "reputation as high as possible - you'll be dealing with diseases like Slack Tongue, so you'll need a Slack " ..
                            "Tongue Clinic.  You can also build a Cardiogram to help you diagnose new illnesses.  Both these rooms will " ..
                            "need to be researched before you can build them.  Now you can also buy extra plots of land to expand your " ..
                            "hospital - use the Town map for this.  Aim for a reputation of 300 a bank balance of $10,000 and 40 people cured."

-- Override for level progress typo
level_progress.hospital_value_enough = "Keep the value of your hospital above %d and attend to your other problems to win the level."
level_progress.cured_enough_patients = "You've cured enough of your patients, but you need to get your hospital in better order to win the level."

-- Override for multiplayer typos
multiplayer.players_failed = "The following player(s) failed to achieve the last objective:"
multiplayer.everyone_failed = "Everyone failed to satisfy that last objective. So everyone gets to play on!"

-- Override for a disease patient choice typo
disease_discovered_patient_choice.need_to_employ = "Employ a %s to be able to handle this situation."

-- Override for shorter messages and a typo in 12.2
letter[9][2] = "You have proved yourself to be the best hospital administrator in medicine's long and chequered history. Such a momentous achievement cannot go unrewarded, so we would like to offer you the honorary post of Supreme Chief of All Hospitals. This comes with a salary of $%d. You will be given a tickertape parade, and people will show their appreciation wherever you go.//"
letter[10][2] = "Congratulations on successfully running every hospital we assigned you to. Such a superb performance qualifies you for the freedom of all the world's cities. You are to be given a pension of $%d, and all we ask is that you travel, for free, around the nation, promoting the work of all hospitals to your adoring public.//"
letter[11][2] = "Your career has been exemplary, and you are an inspiration to all of us. Thank you for running so many hospitals so well. We would like to grant you a lifetime salary of $%d, and would ask simply that you travel by official open-topped car from city to city, giving lectures about how you achieved so much so fast.//"
letter[11][3] = "You are an example to every wise person, and without exception, everybody in the world regards you as a supreme asset.//"
letter[12][2] = "Your successful career as the best hospital administrator since Moses is nearing an end. Befitting your impact on the nation, the Ministry would like to offer you a salary of $%d simply to appear on our behalf, opening fetes, launching ships, and doing chat shows. It would be great PR for us all!//"

-------------------------------  NEW STRINGS  -------------------------------
date_format = {
  daymonth = "%1% %2:months%",
}

object.litter = "Litter"
tooltip.objects.litter = "Litter: Left on the floor by a patient because he did not find a bin to throw it in."

object.rathole = "Rathole"
tooltip.objects.rathole = "Home of a rat family that found your hospital dirty enough to live here."

tooltip.fax.close = "Close this window without deleting the message"
tooltip.message.button = "Left click to open message"
tooltip.message.button_dismiss = "Left click to open message, right click to dismiss it"
tooltip.casebook.cure_requirement.hire_staff = "You need to employ staff to handle this treatment"
tooltip.casebook.cure_type.unknown = "You do not yet know how to treat this disease"
tooltip.research_policy.no_research = "No research is being carried out in this category at the moment"
tooltip.research_policy.research_progress = "Progress towards the next discovery in this category: %1%/%2%"

menu = {
  player_count = "PLAYER COUNT",
  map_size = "MAP SIZE",
  cheats_title = "CHEATS",
  cheats       = "  (%1%) CHEATS  ",
}

menu_file = {
  load =    "  (%1%) LOAD  ",
  save =    "  (%1%) SAVE   ",
  restart = "  (%1%) RESTART",
  quit =    "  (%1%) QUIT   "
}

menu_options = {
  sound = "  (%1%) SOUND   ",
  announcements = "  (%1%) ANNOUNCEMENTS   ",
  music = "  (%1%) MUSIC   ",
  jukebox = "  (%1%) JUKEBOX  ",
  lock_windows = "  LOCK WINDOWS  ",
  edge_scrolling = "  EDGE SCROLLING  ",
  minimap = "  MINI-MAP  ",
  capture_mouse = "  CAPTURE MOUSE  ",
  adviser_disabled = "  (%1%) ADVISER  ",
  warmth_colors = "  WARMTH COLOURS  ",
  wage_increase = "  WAGE REQUESTS  ",
  twentyfour_hour_clock = "  24 HOUR CLOCK  "
}

menu_options_minimap = {
  show = "  SHOW  ",
  bottom_left = "  BOTTOM LEFT  ",
  top_left = "  TOP LEFT  ",
  top_right = "  TOP RIGHT  ",
  bottom_right = "  BOTTOM RIGHT  ",
}

menu_options_game_speed = {
  pause               = "  (%1%) PAUSE  ",
  slowest             = "  (%1%) SLOWEST  ",
  slower              = "  (%1%) SLOWER  ",
  normal              = "  (%1%) NORMAL  ",
  max_speed           = "  (%1%) MAX SPEED  ",
  and_then_some_more  = "  (%1%) AND THEN SOME MORE  ",
}

menu_options_warmth_colors = {
  choice_1 = "  RED  ",
  choice_2 = "  BLUE GREEN RED  ",
  choice_3 = "  YELLOW ORANGE RED  ",
}

menu_options_wage_increase = {
  grant = "    GRANT ",
  deny =  "    DENY ",
}

-- Add F-keys to entries in charts menu (except briefing), also town_map was added.
menu_charts = {
  bank_manager  = "  (%1%) BANK MANAGER  ",
  statement     = "  (%1%) STATEMENT  ",
  staff_listing = "  (%1%) STAFF LISTING  ",
  town_map      = "  (%1%) TOWN MAP  ",
  casebook      = "  (%1%) CASEBOOK  ",
  research      = "  (%1%) RESEARCH  ",
  status        = "  (%1%) STATUS  ",
  graphs        = "  (%1%) GRAPHS  ",
  policy        = "  (%1%) POLICY  ",
  machine_menu  = "  (%1%) MACHINES MENU",
  adviser_history = "  (%1%) ADVISER HISTORY ",
}

menu_debug = {
  jump_to_level               = "  JUMP TO LEVEL  ",
  connect_debugger            = "  (%1%) CONNECT LUA DBGp SERVER  ",
  transparent_walls           = "  (%1%) TRANSPARENT WALLS  ",
  limit_camera                = "  LIMIT CAMERA  ",
  disable_salary_raise        = "  DISABLE SALARY RAISE  ",
  allow_blocking_off_areas    = "  ALLOW BLOCKING OFF AREAS  ",
  make_debug_fax              = "  MAKE DEBUG FAX  ",
  make_debug_patient          = "  MAKE DEBUG PATIENT  ",
  make_debug_rat              = "  MAKE DEBUG RAT  ",
  lua_console                 = "  (%1%) LUA CONSOLE  ",
  debug_script                = "  (%1%) RUN DEBUG SCRIPT  ",
  calls_dispatcher            = "  CALLS DISPATCHER  ",
  dump_strings                = "  (%1%) DUMP STRINGS  ",
  dump_gamelog                = "  (%1%) DUMP GAME LOG  ",
  map_overlay                 = "  MAP OVERLAY  ",
  sprite_viewer               = "  SPRITE VIEWER  ",
  play_as_hospital            = "  PLAY AS HOSPITAL  ",
}
menu_debug_overlay_blocking_off_areas = {
  choice_1 = "  TOTALLY FORBIDDEN  ",
  choice_2 = "  PARTIALLY ALLOWED  ",
  choice_3 = "  COMPLETELY ALLOWED  ",
}
menu_debug_overlay = {
  none                        = "  NONE  ",
  flags                       = "  FLAGS  ",
  positions                   = "  POSITIONS  ",
  heat                        = "  TEMPERATURE  ",
  byte_0_1                    = "  BYTE 0 & 1  ",
  byte_floor                  = "  BYTE FLOOR  ",
  byte_n_wall                 = "  BYTE N WALL  ",
  byte_w_wall                 = "  BYTE W WALL  ",
  byte_5                      = "  BYTE 5  ",
  byte_6                      = "  BYTE 6  ",
  byte_7                      = "  BYTE 7  ",
  parcel                      = "  PARCEL  ",
}
menu_player_count = {
  players_1 = "  1 PLAYER  ",
  players_2 = "  2 PLAYERS  ",
  players_3 = "  3 PLAYERS  ",
  players_4 = "  4 PLAYERS  ",
  players_5 = "  5 PLAYERS  ",
  players_6 = "  6 PLAYERS  ",
  players_7 = "  7 PLAYERS  ",
  players_8 = "  8 PLAYERS  ",
}
menu_map_size = {
  size = "  NEW MAP %d x %d  ",
}

-- machine_menu is new, the rest are the original strings plus the "(%s) for the hotkey"
tooltip.toolbar = {
  bank_button = "Left Click (or %s) for Bank Manager, Right Click (or %s) for Bank Statement",
  rooms = "Build rooms (%s)",
  rooms_missing = "%d kinds of room your patients need are not built yet (the red 0s in the build window)",
  objects = "Furnish corridor (%s)",
  edit = "Edit rooms/items (%s)",
  hire = "Hire staff (%s)",
  staff_list = "Staff management (%s)",
  machine_menu = "Machine menu (%s)",
  town_map = "Town map (%s)",
  casebook = "Drug casebook (%s)",
  research = "Research (%s)",
  status = "Status (%s)",
  charts = "Charts (%s)",
  policy = "Policy (%s)",
}

adviser = {
  room_forbidden_non_reachable_parts = "Placing the room in this location would result in parts of the hospital not being reachable.",
  warnings = {
    no_desk = "You should build a reception desk and hire a receptionist at some point!",
    no_desk_1 = "If you want patients to come to your hospital, you will need to hire a receptionist and build her a desk to work at!",
    no_desk_2 = "Well done, that must be a world record: nearly a year and no patients! If you want to continue as Manager of this hospital, you will need to hire a receptionist and build a reception desk for her to work from!",
    no_desk_3 = "That's just brilliant, nearly a year and you don't have a staffed reception! How do you expect to get any patients? Now get it sorted out and stop messing around!",
    no_desk_4 = "A Receptionist needs to have her own work station to greet your patients as they arrive.",
    no_desk_5 = "Well it's about time, you should start to see some patients arriving soon!",
    no_desk_6 = "You have a receptionist, so how about building a reception desk for her to work from?",
    no_desk_7 = "You've built the reception desk, so how about hiring a receptionist? You won't see any patients until you get this sorted out you know!",
    another_desk = "You'll need to build another desk for that new receptionist.",
    cannot_buy = "You can't buy more of that item!",
    cannot_afford = "You don't have enough money in the bank to hire that person!", -- I can't see anything like this in the original strings
    cannot_afford_2 = "You don't have enough money in the bank to make that purchase!",
    cannot_afford_machine = "You need at least $%1% in the bank to afford a new %2%!",
    falling_1 = "Hey! That is not funny, watch where you click that mouse; someone could get hurt!",
    falling_2 = "Stop messing about, how would you like it?",
    falling_3 = "Ouch, that had to hurt, someone call a Doctor!",
    falling_4 = "This is a Hospital, not a Theme Park!",
    falling_5 = "This is not the place for knocking people over, they're ill you know!",
    falling_6 = "This is not a bowling alley, sick people should not be treated like that!",
    research_screen_open_1 = "You have to build a Research Department before you can access the Research screen.",
    research_screen_open_2 = "Research is disabled for the current level.",
    researcher_needs_desk_1 = "A Researcher needs to have a desk to work at.",
    researcher_needs_desk_2 = "Your Researcher is pleased that you have allowed him to have a break. If you were intending to have more staff researching, then you need to provide them each with a desk to work from.",
    researcher_needs_desk_3 = "Each Researcher needs to have his own desk to work from.",
    nurse_needs_desk_1 = "Each Nurse needs to have her own desk to work from.",
    nurse_needs_desk_2 = "Your Nurse is pleased that you have allowed her to have a break. If you were intending to have more than one working in the ward, then you need to provide them each with a desk to work from.",
    low_prices = "You're charging too little for %s. This will bring people to your hospital, but you won't make a lot of profit from each one.",
    high_prices = "Your charges for %s are high. This will make big profits in the short-term, but ultimately you'll start to drive people away.",
    fair_prices = "Your charges for %s seem fair and balanced.",
    patient_not_paying = "A patient left without paying for %s because it's too expensive!",
    no_doctor_no_gp_office = "You should build a GP's Office and hire a doctor at some point!",
    no_gp_office = "You haven't built a GP's Office where your doctors can diagnose the patients!",
  },
  cheats = {
    th_cheat = "Congratulations, you have unlocked cheats!",
    roujin_on_cheat = "Roujin's challenge activated! Good luck in the coming months...",
    roujin_off_cheat = "Roujin's challenge deactivated. Everything will be back to normal soon.",
    norest_on_cheat = "Oh no! It appears your staff have consumed too much caffeine and no longer feel a need to rest.",
    norest_off_cheat = "Phew! Looks like that buzz finally wore off. Your staff will now rest properly.",
    queuejump_on_cheat = "Your patients know how to queue. They let nearly dead patients go to the front of the line.",
    queuejump_off_cheat = "People have turned selfish and are no longer letting nearly dead patients jump the queues.",
    superdoctor_on_cheat = "A superb medical school has recommended you to their graduates! Check the staff for hire.",
    superdoctor_off_cheat = "The medical school chief no longer recommends you to their graduates.",
  },
  staff_place_advice = {
    not_enough_lecture_chairs = "Each student doctor needs a lecture chair to sit in!",
  },
}

dynamic_info.patient.actions.no_gp_available = "Waiting for you to build a GP's office"
dynamic_info.patient.actions.in_labour = "In labour"
dynamic_info.patient.actions.waiting_for_midwives = "Waiting for two Midwives"
dynamic_info.patient.actions.giving_birth = "Giving birth"
dynamic_info.patient.actions.needs_surgeon = "Complications: needs a Surgeon"
dynamic_info.patient.actions.no_surgeon_came = "Giving birth without a Surgeon"
dynamic_info.patient.actions.unattended_birth = "Going home with her baby, angry that no Surgeon came"
dynamic_info.patient.actions.with_baby = "It's a baby!"
dynamic_info.patient.actions.false_alarm = "False alarm: it was only wind"
dynamic_info.staff.actions.assisting_birth = "Delivering a baby"
staff_title.midwife = "Midwife"
adviser.staff_place_advice.only_midwives_in_room = "Only Midwives can work in the %s. They are Nurses with a special skill."
tooltip.hire_staff_window.midwife = "Midwife: may work in the Nursery as well as anywhere a Nurse can"
tooltip.staff_window.midwife = "Midwife"
tooltip.staff_list.midwife = "Midwife"
dynamic_info.staff.actions.heading_for = "Heading for %s"
dynamic_info.staff.actions.fired = "Fired"
dynamic_info.staff.actions.vaccine = "Vaccinating a patient"
dynamic_info.patient.actions.epidemic_vaccinated = "I am no longer contagious"
dynamic_info.object.strength_extra_info = "Strength %d (Upgradeable to %d)"

progress_report.free_build = "FREE BUILD"

fax = {
  choices = {
    return_to_main_menu = "Return to the main menu",
    accept_new_level = "Move on to the next level",
    decline_new_level = "Continue playing a while longer",
  },
  emergency = {
    num_disease_singular = "There is 1 person with %s and they require immediate attention.",
    free_build = "If you are successful your reputation will increase but if you fail your reputation will be seriously dented.",
  },
  vip_visit_result = {
    remarks = {
      free_build = {
        "It is a very nice hospital you have there! Not very hard to get it working without money limitations though, eh?",
        "I'm no economist, but I think I could run this hospital too if you know what I mean...",
        "A very well run hospital. Watch out for the recession though! Right... you don't have to worry about that.",
      }
    }
  }
}

letter = {
  dear_player = "Dear %s\n",
  custom_level_completed = "Well done! You've completed all goals on this custom level!",
  return_to_main_menu = "Would you like to return to the main menu or continue playing?",
  campaign_level_completed = "Good job! You beat the level. But it's not over yet!\n Would you like a position at %s Hospital?",
  campaign_completed = "Incredible! You managed to finish all the levels. You can now relax and enjoy filling forums across the Internet of your achievements. Good luck!",
  campaign_level_missing = "Sorry, but the next level of this campaign seems to be missing. (Name: %s)",
}

install = {
  title = "--------------------------------- CorsixTH Setup ---------------------------------",
  th_directory = "CorsixTH needs a copy of the data files from the original Theme Hospital game (or demo) in order to run. Please use the below selector to locate the Theme Hospital install directory.",
  ok = "OK",
  exit = "Exit",
  cancel = "Cancel",
}

misc = {
  not_yet_implemented = "(not yet implemented)",
  no_heliport = "Either no diseases have been discovered yet, or there is no heliport on this map. It might be that you need to build a reception desk and hire a receptionist",
  cant_treat_emergency = "Your hospital cannot treat this emergency because its disease has not been discovered. Feel free to try again.",
  epidemics_off = "Epidemics are disabled. No new epidemics will be created",
  epidemics_on = "Epidemics are re-enabled",
  earthquakes_off = "Earthquakes are disabled",
  earthquakes_on = "Earthquakes are re-enabled",
  epidemic_no_icon_to_toggle = "Unable to show/hide infected icons - no epidemics in progress that are not revealed",
  epidemic_no_diseases = "Cannot create epidemic - no contagious diseases available",
  epidemic_no_receptionist = "Cannot create epidemic - no staffed reception desk",
  invulnerable_machines_off = "Machines will wear and break down again.",
  invulnerable_machines_on = "Machines will no longer wear or break down.",
}

main_menu = {
  new_game = "Campaign",
  custom_campaign = "Custom Campaign",
  custom_level = "Single Scenario",
  continue = "Continue Game",
  load_game = "Load Game",
  options = "Settings",
  map_edit = "Map Editor",
  multiplayer = "Multiplayer",
  discord = "Discord",
  tips = "Want some tips?",
  savegame_version = "Savegame version: ",
  updates_off = "Not checking for updates",
  version = "Version: ",
  exit = "Exit",
}

multiplayer_window = {
  caption = "Multiplayer",
  server = "Server",
  name = "Your name",
  connect = "Connect",
  connecting = "Connecting to %s...",
  download = "Download %s from GitHub",
  server_version = "the server's version",
  get_version = "Get the server's version of the game (%s)",
  switch_version = "Switch to the server's version of the game",
  version_caption = "The server's version of the game",
  version_other = "This server plays another version of the game.",
  version_downloading = "Downloading: %s of %s",
  version_checking = "Checking the download...",
  version_starting = "Starting the server's version...",
  version_failed = "The download did not work: %s",
  version_bad = "The download is damaged or not from OpenTH",
  version_newer_game = "This server needs a newer game: get it below",
  version_cancel = "Cancel",
  version_close = "Close",
  megabytes = "%s MB",
  back = "Back",
  rooms_caption = "Rooms on %s",
  no_rooms = "No rooms yet. Create one below.",
  room_line = "%s   %d of %d   %s   level %s%s",
  locked = "  (password)",
  other_build = "  (other game version)",
  password = "Password",
  join = "Join",
  refresh = "Refresh",
  new_room = "New room",
  mode_shared = "One shared hospital",
  mode_coop = "Co-op: everybody wins together",
  mode_competitive = "Race: everyone for themselves",
  mode_teams = "Race of two teams",
  mode_teamshared = "Race of team hospitals",
  mode_mixed = "Race of teams",
  colour_names = {"Yellow", "Red", "Purple", "White", "Green", "Blue", "Teal", "Black"},
  colour_with = "%s (with %s)",
  saved_hospital = "%s: %s",
  show_password = "Show",
  staff_caption = "Staff",
  staff_own = "Own lists",
  staff_shared = "One list",
  staff_shared_short = "one staff list",
  -- The slow start (MultiplayerSession.SLOW_START); the speeds are the speed menu's names.
  slow_start_on = "Slow start time: on",
  slow_start_off = "Slow start time: off",
  slow_start_short = "slow start",
  pregnancy_on = "Pregnancy: on",
  pregnancy_off = "Pregnancy: off",
  pregnancy_short = "pregnancy",
  slow_start_left = "Slow start: %s for %s, then %s",
  slow_start_held = "Slow start: the speed stays at %s for another %s.",
  slow_start_warning = "Slow start: in %s seconds the speed goes up to %s.",
  slow_start_next = "Slow start: the speed is now %s, for %s.",
  slow_start_over = "The slow start is over: the speed is now %s.",
  too_many_hospitals = "This level fits %d hospitals: share colours",
  specialists_need_teams = "This level needs 3 hospitals in co-op: add bots",
  triage_need_players = "This level needs 3 to 5 hospitals in co-op: add bots",
  team_button = "Team %d",
  room_hint = "Same colour: one hospital. Same team: you win together.",
  room_map = "Map",
  room_map_caption = "The room's map: who plays where",
  mp_level = "%s (with several hospitals: level %d)",
  level = "Level %d",
  players = "%d players",
  new_game_caption = "Start new game",
  select_level = "Select level",
  level_chosen = "Level %d: %s, up to %d players",
  choose_level_first = "Select a level or a saved game first.",
  create = "Create",
  disconnect = "Disconnect",
  room_caption = "Room: %s",
  player_line = "%s%s   %s ms   %s",
  owner_mark = " (host)",
  is_ready = "ready",
  not_ready = "not ready",
  waiting_player = "waiting for a player...",
  add_bot = "waiting for a player... (click: add a bot)",
  bot_starting = "a bot is starting...",
  bot_named = "%s (%s)",
  bot_remove = "  click: remove",
  bot_kind_easy = "easy bot",
  bot_kind_normal = "normal bot",
  bot_kind_hard = "hard bot",
  bot_menu_easy = "Easy",
  bot_menu_normal = "Normal",
  bot_menu_hard = "Hard",
  recommendation = "Up to %s; actions take %s ms",
  measuring = "Measuring the connection...",
  ready = "Ready",
  start = "Start game",
  leave = "Leave room",
  no_socket = "This build has no network support (LuaSocket missing).",
  select_room = "Select a room first.",
  -- Co-op trades
  trade_caption = "Trade with %s",
  trade_send_money = "Send $%d",
  trade_request_money = "Request $%d",
  trade_send_money_to = "Send $%d to %s",
  trade_request_money_from = "Ask %s for $%d",
  trade_send_staff_to = "Offer the selected staff to %s",
  trade_who = "%s  -  %s",
  trade_ally = "your ally",
  trade_rival = "your rival",
  trade_is_bot = "a bot",
  trade_previous_player = "Previous",
  trade_next_player_short = "Next",
  rep_give_button_to = "Give %s %d of your reputation points",
  trade_money_confirm = "Do you really want to send $%d to %s?",
  trade_money_short = "You do not have that much money.",
  trade_money_allies_only = "Money goes only to allies.",
  -- A running game's places (taking a bot's, or a player's who left).
  running_flag = "playing",
  running_places = "playing, %d free",
  seats_caption = "Places in %s",
  seats_hint = "Take the place of a bot, or of a player who left:",
  seat_on = "%s, playing",
  seat_standin = "%s (left, a bot plays for now)",
  seat_left = "%s (left)",
  players_standin = "away - bot",
  trade_send_staff = "Offer selected staff",
  trade_next_player = "Next player",
  trade_close = "Close",
  trade_no_staff = "You have no staff to send.",
  trade_select_staff = "Click a member of staff first.",
  trade_sent = "Sent. It arrives in a moment.",
  trade_on_the_way = "- offered",
  trade_offered = "Offered. They join you if the other player accepts.",
  loading = "LOADING...",
  kick_player = "Remove %s from the room",
  remove_assistant = "Send the assistant away",
  move_to_hospital = "Move to hospital %d (swap with %s)",
  assistant_named = "%s (%s's assistant)",
  assistants_caption = "Assistant",
  assistant_yes = "yes",
  assistant_no = "no",
  add_assistant_short = "+ Add assistant",
  assistant_starting = "starting...",
  hold_ready = "Ready: %s",
  hold_reading = "Still reading: %s",
  hold_press_x = "Click the X when you are ready.",
  hold_read_on = "You are ready. You can read on.",
  hold_win = "Waiting on %s to answer the fax...",
  hold_left = "The game goes on in %s at the latest.",
  game_options = "Game options",
  options_close = "Close",
  options_host_only = "Only the host changes these.",
  no_auctions = "no auctions",
  every_plot_auctioned = "all plots auctioned",
  options_off_line = "Options: %s",
  auctions_caption = "Land auctions",
  auctions_near = "Contested",
  auctions_all = "Every plot",
  auctions_none = "Off",
  tricks_on = "Dirty tricks (races): on",
  tricks_off = "Dirty tricks (races): off",
  no_tricks = "no tricks",
  sharing_on = "Research sharing: on",
  sharing_off = "Research sharing: off",
  helpers_on = "Allied bots build: on",
  helpers_off = "Allied bots build: off",
  no_sharing = "no sharing",
  rats_on = "Rat attack: allowed",
  rats_off = "Rat attack: not allowed",
  rat_attacks = "rat attacks",
  patients_caption = "Patients",
  patients_calm = "Calm",
  patients_busy = "Busy",
  patients_battle = "Battle",
  patients_calm_short = "calm patients",
  patients_busy_short = "busy patients",
  patients_battle_short = "battle patients",
  no_helper_building = "bots don't build",
  kicked = "%s, the room's owner, removed you from the room.",
  auction_title = "Land auction: plot %d",
  auction_wants = "%s wants to buy the highlighted plot.",
  auction_bid_more = "Each bid is an extra $%d.",
  auction_winning = "Winning bidder",
  auction_paused = "The game stands still during the auction.",
  auction_price = "Price $%d, each bid $%d more",
  auction_leader = "Highest bid: $%d, %s",
  auction_out = "out",
  auction_bid = "Bid $%d",
  auction_pass = "Drop out",
  auction_close = "Close",
  auction_wait = "Auction in progress, please wait...",
  auction_back = "Back to the auction",
  auction_watching = "Your land does not border this plot.",
  auction_leading = "You lead. Wait for the others.",
  auction_dropped = "You dropped out.",
  auction_no_money = "You cannot afford the next bid.",
  auction_no_money_loan = "You cannot afford the next bid: borrow with + below.",
  auction_loan = "$%d, loan $%d",
  auction_loan_tooltip = "Your balance and your bank loan",
  auction_borrow_tooltip = "Borrow $5,000 from the bank",
  auction_repay_tooltip = "Pay $5,000 of the loan back",
  auction_going_once = "Going once...",
  auction_going_twice = "Going twice...",
  auction_started = "%s wants plot %d. Other players may want it too: it goes to auction.",
  auction_sold = "Plot %d sold to %s for $%d.",
  auction_not_sold = "Plot %d was not sold.",
  auction_not_paid = "Plot %d was not sold: %s could not pay the $%d bid.",
  auction_loan_note = "The bank lent you $%d to pay for plot %d.",
  offer_caption = "Offer from %s",
  offer_staff_line = "%s offers you a member of staff:",
  offer_patient_line = "%s refers a patient to you:",
  offer_patient_known = "a patient with %s",
  offer_patient_unknown = "an undiagnosed patient",
  offer_accept = "Accept",
  offer_decline = "Decline",
  offer_show = "Show",
  offer_later = "Later",
  offer_job = "Job: %s",
  offer_skills = "Special skills: %s",
  offer_no_skills = "Special skills: none",
  offer_ability = "Ability: %d%%",
  offer_wage = "Wage: $%d a month",
  offer_tired = "Tiredness: %d%%",
  offer_happy = "Happiness: %d%%",
  offer_raise = "Is asking for a pay rise",
  offer_illness = "Illness: %s",
  offer_not_diagnosed = "Not diagnosed yet (%d%% done)",
  offer_health = "Health: %d%%",
  offer_sent_note = "%s was offered to %s. Waiting for their answer.",
  offer_accepted_note = "%s accepted: %s.",
  offer_accepted_price_note = "%s accepted: %s, for $%d.",
  offer_sent_price_note = "%s was offered to %s for $%d. Waiting for their answer.",
  offer_price_line = "PRICE: $%d. They ask it for this member of staff.",
  offer_price_banner = "PRICE: $%d, paid only if you accept",
  offer_free_banner = "FREE: no charge for this member of staff",
  offer_accept_pay = "Pay $%d",
  offer_accept_price = "Accept and pay $%d",
  offer_no_money_note = "You cannot afford the $%d asked for %s.",
  offer_no_money_sender_note = "%s could not afford the price for %s.",
  staff_bought_transaction = "Staff from %s",
  staff_sold_transaction = "Staff to %s",
  trade_price = "Price: $%d",
  trade_free = "Price: free",
  offer_declined_note = "%s declined: %s.",
  offer_gone_note = "%s is no longer available.",
  patient_on_the_way = "Referred to %s",
  patient_arrived_note = "A patient referred by %s has arrived.",
  referral_cured_note = "%s cured the patient you referred: +%d reputation.",
  referral_cured_here_note = "You cured a patient %s referred: +%d extra reputation.",
  refer_button = "Refer patient",
  refer_choose = "Refer to which hospital?",
  refer_confirm = "Refer this patient to %s?",
  refer_fax_choice = "Refer to another hospital",
  -- In-game chat (Enter, Tab chooses who it is for)
  chat_to_all = "To all:",
  chat_to = "To %s:",
  chat_private_in = "%s (to you): %s",
  chat_private_out = "To %s: %s",
  chat_to_team = "To team:",
  chat_team_in = "%s (to team): %s",
  chat_team_out = "To team: %s",
  chat_to_allies = "To allies:",
  chat_allies_in = "%s (to allies): %s",
  chat_allies_out = "To allies: %s",
  rebuild_destroyed_room = "This room was destroyed. Clear it away for $%d and build it again?",
  repair_destroyed_room = "This room was destroyed. Repair it for $%d, the price of a new one with its furniture? (No: clear it away instead.)",
  clear_destroyed_room = "Clear the destroyed room away for $%d? The space is then free for something else.",
  -- Asking for money (bank manager)
  ask_money = "Ask a player",
  ask_caption = "Ask %s for money",
  ask_amount = "Amount: $%d",
  ask_button = "Ask",
  ask_asked = "Asked. Waiting for their answer.",
  ask_line = "%s asks you for $%d.",
  ask_balance_line = "Their balance: $%d.",
  ask_pay = "Pay $%d",
  ask_decline = "Decline",
  ask_sent_note = "You asked for $%d from %s. Waiting for their answer.",
  ask_declined_note = "%s declined to send you $%d.",
  ask_no_money_note = "You cannot pay $%d.",
  ask_no_money_asker_note = "%s could not pay you.",
  -- Staff asked for (handlers.ask_staff): the request in the purple offer window
  ask_staff_caption = "Request from %s",
  ask_staff_line = "%s asks you for this member of staff:",
  ask_staff_for_line = "For %s's %s:",
  ask_staff_send = "Send",
  ask_staff_keep = "Keep",
  ask_staff_sent_note = "You asked %s for %s. Waiting for their answer.",
  ask_staff_declined_note = "%s keeps %s.",
  ask_staff_button = "Ask for them",
  ask_staff_price_banner = "THEY PAY YOU: $%d, only if you send them",
  ask_staff_confirm_free = "Ask %s to send you %s, free?",
  ask_staff_confirm_price = "Ask %s to send you %s for $%d? You pay only if they send them.",
  -- Research sharing
  share_research = "Share research",
  research_caption = "Share research with %s",
  research_none = "You have no research they lack.",
  research_all = "All",
  research_page = "Page %d of %d",
  research_previous = "Back",
  research_next = "More",
  research_none_selected = "Select some research first.",
  research_price = "Price: $%d",
  research_free = "Price: free",
  research_offer = "Offer",
  research_offered = "Offered. Waiting for their answer.",
  research_item_drug = "Drug: %s",
  research_item_machine = "Improved %s",
  research_and_more = "and %d more",
  -- Research asked for (handlers.ask_research): the request in the fax window
  ask_research_line = "%s would like to buy this research from you:",
  ask_research_free_line = "%s asks you to share this research, free of charge:",
  ask_research_price_line = "THEY PAY YOU: $%d, as soon as you accept.",
  ask_research_sell = "I SELL this research knowledge for $%d",
  ask_research_share = "I SHARE this research knowledge",
  ask_research_keep = "I KEEP this research knowledge",
  ask_research_sent_note = "You asked %s for research. Waiting for their answer.",
  ask_research_declined_note = "%s keeps their research.",
  research_offer_line = "%s wants to share the following research with you:",
  research_price_line = "PRICE: $%d. You pay it only if you accept.",
  research_free_line = "FREE: there is no charge for this transfer.",
  research_accept_price = "I ACCEPT this research knowledge for $%d",
  research_accept = "I ACCEPT this research knowledge",
  research_decline = "I REJECT this research knowledge",
  research_sent_note = "Research offered to %s. Waiting for their answer.",
  research_declined_note = "%s declined your research.",
  research_accepted_note = "%s accepted your research (they paid $%d).",
  research_received_note = "New research: %s.",
  research_known_note = "You already know all of that research.",
  research_known_sender_note = "%s already knew all of that research.",
  research_no_money_note = "You cannot afford that research ($%d).",
  research_no_money_sender_note = "%s could not afford your research.",
  research_bought_transaction = "Research from %s",
  research_sold_transaction = "Research sold to %s",
  trade_alone = "There is nobody to trade with.",
  money_sent = "Money sent to %s",
  money_received = "Money from %s",
  money_received_note = "%s sent you $%d.",
  staff_received_note = "%s sent you a member of staff: %s",
  staff_on_the_way = "On the way to %s",
  saving_note = "Saving the game on every player's computer...",
  save_caption = "Save the game for everybody",
  save_button = "Save",
  -- Vouching for an ally (reputation)
  rep_vouch_caption = "Vouch: give them some of your reputation",
  rep_amount = "Points: %d",
  rep_give_button = "Give them %d of your reputation points",
  rep_sent = "Done. The points move in a moment.",
  rep_rivals = "Only allies can vouch for each other.",
  rep_given_note = "You vouched for %s: you gave %d reputation points.",
  rep_received_note = "%s vouches for your hospital: you gained %d reputation points.",
  -- Land: selling a plot back, handing it to an ally (town map)
  plot_sell_question = "Do you want to sell this plot? You will receive back $%d.",
  plot_sell_hint = "Sell this plot back to the bank (it must be empty)",
  plot_give_hint = "Hand this plot to an ally, free or for a price",
  plot_auction_hint = "This plot goes to auction if you click on it",
  plot_buy_hint = "No auction: you buy it straight away",
  plot_auction_question = "Do you really want to start an auction for this plot? Bidding starts at $%d.",
  plot_buy_question = "Do you really want to buy this plot for $%d?",
  plot_sold_transaction = "Plot %d sold back",
  plot_sold_note = "Plot %d is sold back to the bank for $%d.",
  plot_sold_others_note = "%s sold plot %d back. It is for sale again.",
  plot_give_caption = "Hand over plot %d",
  plot_give_to = "To which ally:",
  plot_give_free = "Price: free",
  plot_give_price = "Price: $%d",
  plot_give_button = "Offer the plot",
  plot_give_cancel = "Cancel",
  plot_give_offered = "Offered. The plot changes hands if the other player accepts.",
  plot_give_none = "There is nobody to hand a plot to.",
  plot_offer_line = "%s offers you plot %d (%d tiles of land).",
  plot_offer_price_line = "PRICE: $%d, paid only if you accept.",
  plot_offer_free_line = "FREE: no charge for this plot.",
  plot_offer_sent_note = "Plot %d was offered to %s as a gift. Waiting for their answer.",
  plot_offer_sent_price_note = "Plot %d was offered to %s for $%d. Waiting for their answer.",
  plot_offer_declined_note = "%s declined plot %d.",
  plot_offer_gone_note = "The offer of plot %d is void: things have changed.",
  plot_offer_no_money_note = "You cannot afford the $%d asked for plot %d.",
  plot_offer_no_money_sender_note = "%s could not afford plot %d.",
  plot_offer_accepted_note = "%s accepted plot %d.",
  plot_offer_accepted_price_note = "%s accepted plot %d for $%d.",
  plot_received_note = "Plot %d is yours now, from %s.",
  plot_bought_transaction = "Land from %s (plot %d)",
  plot_given_transaction = "Land to %s (plot %d)",
  plot_give_sold_line = "Sold with the plot: rooms %d, objects %d.",
  plot_offer_rooms_line = "Its rooms and objects are sold first: you get the plot empty.",
  plot_handover_closing_note = "Plot %d: its rooms are closing. The plot changes hands once everybody has left them.",
  plot_handover_sold_note = "Plot %d: %d rooms and %d objects sold for $%d.",
  saved_note = "Game saved: %s",
  saved_everywhere = "Every player's game has saved it: %s.",
  load_game = "Load MP game",
  levels_caption = "Levels",
  levels_several = "Several hospitals",
  levels_shared = "One shared hospital",
  levels_map_players = "Map for %d players",
  levels_map_facts = "%d x %d tiles, %d hospitals, %d plots for sale",
  levels_choose = "Choose level %d",
  levels_map_by = "Map by %s",
  levels_money = "Money: $%s",
  levels_goals = "To win:",
  levels_goal_reputation = "Reputation %d",
  levels_goal_balance = "$%s in the bank",
  levels_goal_value = "Value +$%s",
  levels_goal_cured = "%d cured",
  levels_goal_cure_rate = "Cure rate %d%%",
  levels_events = "%s EVENTS",
  levels_from_campaign = "Rooms, illnesses and research as in %s (campaign level %d).",
  levels_shared_note = "Campaign level %d: one hospital that everybody builds together, with the campaign's goals.",
  levels_legend = "Coloured: starting plots. Grey: for sale.",
  levels_no_map = "This map is not in your Theme Hospital data.",
  load_caption = "Load a multiplayer game",
  continue_save = "Continue: %s",
  continuing = "saved %s",
  saved_flag = "  saved game",
  staff_arrived_note = "%s has arrived and starts work.",
  -- Level goals (co-op: the team wins when every hospital has reached them)
  goals_reached_team = "Your hospital has reached this level's goals! Still to get there: %s.",
  goals_reached_other = "%s has reached this level's goals. Still to get there: %s.",
  goals_reached_loan = "Your hospital meets all of this level's goals but still owes the bank $%d. Pay off the loan (click your money at the bottom) and it counts as having reached them.",
  goals_failed_team = "Your hospital has failed this level's goals. Recover by the end of next year, or the whole team loses. The other players can send you money or staff.",
  goals_failed_other = "%s has failed this level's goals. Help it recover by the end of next year (money or staff), or the whole team loses.",
  goals_recovered = "%s no longer fails this level's goals.",
  team_won = {
    "Congratulations!",
    "Every hospital has reached this level's goals: the team has won the level.",
    "Go back to the lobby, or keep playing?",
  },
  -- The question on the winning video's letter: its tick goes back to the
  -- lobby, its cross plays on.
  team_won_question = "Do you want to go back to the lobby?",
  team_lost = "%s still failed this level's goals at the end of the year, so the team has lost the level.",
  shared_won = "Moving on to the next level is not available in multiplayer.",
  not_in_multiplayer = "Not in a multiplayer game: it would change the game on your computer only, and every player's game must stay the same.",
  object_room_busy = "Not now: that room is being built or changed.",
  back_to_lobby = "Back to the lobby",
  keep_playing = "Keep playing",
  level_won_end = "You won the level. Well done!",
  -- Competitive: a race to the level's goals
  places = {"1st", "2nd", "3rd", "4th", "5th", "6th", "7th", "8th"},
  race_won = {
    "Congratulations!",
    "Your hospital has reached this level's goals: %s place.",
    "The others race on for the next places. Go back to the lobby, or play on? Patients keep coming to your hospital.",
  },
  -- The same on the winning video's letter, answered with its tick (back to
  -- the lobby) or cross (watch).
  race_won_question = "The others race on for the next places. Do you want to go back to the lobby?",
  -- The fax for a place in a race, with the winning video (%s: the level's
  -- name, then the place).
  race_won_first = "Your hospital is the first to reach every goal of %s. You have won the race!",
  race_won_place = "Your hospital has reached every goal of %s: %s place.",
  race_won_well_done = "Well done!",
  race_won_allies_first = "You and %s did it! Great job!",
  race_won_allies = "You and %s made it! Well done!",
  race_won_together_first = "You did it together! Great job!",
  race_won_together = "You made it together! Well done!",
  race_won_team_first = "Your team is the first to reach every goal of %s. You have won the race!",
  race_won_team_place = "Your team has reached every goal of %s: %s place.",
  race_and = " and ",
  race_out = {
    "Bad news.",
    "Your hospital failed this level's goals two years running: it is out of the race, in %s place.",
    "No new patients come to your hospital now. Go back to the lobby, or watch the others?",
  },
  race_over = {
    "The race is over. Final standings:",
    "Go back to the lobby, or keep playing?",
  },
  race_over_won = "Congratulations, your team has won the race! Final standings:",
  race_standing = "%s %s",
  race_standing_out = " (out)",
  race_out_short = "out",
  race_watch = "Watch",
  race_play_on = "Play on",
  race_placed_other = "%s has reached this level's goals: %s place. The race goes on.",
  race_out_other = "%s failed the goals two years running and is out of the race (%s place).",
  race_failing = "Your hospital has failed this level's goals. Recover by the end of next year, or you are out of the race.",
  race_failing_other = "%s has failed this level's goals; it is out if it still fails them next year.",
  race_left_end = "You left the race. The others play on for the next places.",
  -- A race of two teams
  -- A fax to the hospital that got there, and one to each of its team mates.
  standin_hard = "%s is behind: the bot playing for the player who left plays at hard for a year.",
  standin_normal = "The bot playing %s for the player who left plays at normal again.",
  standin_back = "Somebody took over %s: the bot's year at hard ends.",
  team_race_reached_fax = {
    "Your hospital has reached this level's goals!",
    "The race is not won yet: your team wins once every hospital of it gets there. Still to go: %s.",
    "Keep your hospital running, and help them with money, staff or patients.",
  },
  team_race_mate_reached_fax = {
    "Your team mate %s has reached this level's goals!",
    "Your team wins once your hospital gets there too. Still to go: %s.",
    "Your team mate can help you with money, staff or patients.",
  },
  team_race_reached_other = "%s has reached this level's goals (team %s).",
  team_member_out = "Your hospital failed this level's goals two years running and is out of the race. Your team races on.",
  team_member_out_other = "%s failed the goals two years running and is out of the race; its team races on.",
  players_team = "Team",
  -- Competitive: dirty tricks
  sabotage_caption = "Dirty tricks against %s",
  sabotage_alone = "There is no rival left to play tricks on.",
  sabotage_handyman = "Evil handyman",
  sabotage_epidemic = "Epidemic",
  sabotage_emergency = "Emergency",
  sabotage_rats = "Rat attack",
  sabotage_headhunter = "Headhunter",
  sabotage_boiler = "Broken boiler",
  sabotage_smear = "Smear campaign",
  sabotage_espionage = "Espionage",
  sabotage_litter_bomb = "Litter bomb",
  sabotage_level = "L%d  $%d",
  sabotage_level_locked = "L%d  month %d",
  sabotage_level_off = "L%d  off",
  sabotage_off_tooltip = "The host did not allow this trick in this game (game options).",
  sabotage_locked_tooltip = "On this level it can be bought from month %d of the game.",
  sabotage_levels = {
    handyman = {
      "A handyman who looks like theirs but does no work, for 4 months. If they find him and sack him, he comes to work for you.",
      "Like L1, and he drops litter in their corridors twice a day, for 3 months.",
      "Like L2, and every 3 days he pretends to repair a machine, leaving it nearly broken. Stays 2 months.",
    },
    epidemic = {
      "2 contagious patients of one disease arrive at their hospital.",
      "4 contagious patients of one disease arrive at their hospital.",
      "7 contagious patients of one disease arrive at their hospital.",
    },
    emergency = {
      "An emergency they cannot refuse: 3 patients by helicopter, with a disease they know.",
      "An emergency they cannot refuse: 6 patients by helicopter, with a disease they know.",
      "An emergency they cannot refuse: 10 patients by helicopter, maybe with a disease they have not discovered.",
    },
    rats = {
      "5 rats move in. While they run about they cost them up to 1 reputation a day (up to 30 days), until shot.",
      "10 rats move in. While they run about they cost them up to 2 reputation a day (up to 30 days), until shot.",
      "20 rats move in. While they run about they cost them up to 3 reputation a day (up to 30 days), until shot.",
    },
    headhunter = {
      "One of their junior doctors or nurses (you pick) gets a better offer: they pay a 50% pay rise within 10 days, or that person comes to work for you.",
      "One of their doctors (you pick) gets a better offer: they pay a 75% pay rise within 10 days, or that person comes to work for you.",
      "One of their consultants or specialists (you pick) gets a better offer: they double their wage within 10 days, or that person comes to work for you.",
    },
    boiler = {
      "Their boiler breaks down: too cold in winter, too hot in summer, until their handymen repair it (a short repair).",
      "Their boiler breaks down, for about twice as long. More handymen repair it sooner.",
      "Their boiler breaks down badly: a long repair. More handymen repair it sooner.",
    },
    smear = {
      "Bad press for a month: 3 in 10 of their new patients go to the other hospitals instead.",
      "Bad press for 2 months: 4 in 10 of their new patients go to the other hospitals instead.",
      "Bad press for 3 months: half of their new patients go to the other hospitals instead.",
    },
    espionage = {
      "Copy one improvement of a drug or machine that they have and you do not: you pick which.",
      "Copy one discovery (a machine or room) that they have and you do not: you pick which.",
      "Copy two of their improvements or discoveries (you pick), and set their current research back by half.",
    },
    litter_bomb = {
      "You plant it on one of their corridors. Its fuse burns for 16 days, then it throws 15 pieces of litter about. If they find it first, they can throw it on at a rival, even back at you.",
      "Like L1, but it throws 25 pieces of litter about, further.",
      "Like L1, but it throws 40 pieces of litter all over the place.",
    },
  },
  sabotage_pick = "Click a level to see what it does. You are asked before anything is bought.",
  sabotage_confirm = "Play %s (L%d) on %s for $%d? You pay when it is done, and they never learn who sent it.",
  sabotage_again = "Click L%d again to buy it for $%d.",
  sabotage_next = "Next rival",
  sabotage_close = "Close",
  sabotage_sent = "Ordered. You pay when it is done.",
  sabotage_transaction = "Dirty tricks",
  sabotage_done = {
    handyman = "Your evil handyman is on his way to %s.",
    epidemic = "The contagious patients are on their way to %s.",
    emergency = "An emergency is on its way to %s.",
    rats = "The rats are moving into %s.",
    headhunter = "Your headhunter has made an offer to one of the staff at %s.",
    boiler = "The boiler at %s has broken down.",
    smear = "The smear campaign against %s has begun.",
    espionage = "Your spy has been to %s.",
    litter_bomb = "Your litter bomb is ticking in the hospital of %s.",
  },
  sabotage_bomb_cancel = "Cancel",
  sabotage_bomb_place = "Click a corridor in a rival's hospital to plant the bomb there. Right-click to put it away.",
  sabotage_bomb_throw_title = "Throw the litter bomb!",
  sabotage_bomb_throw = "It cannot be put away and its fuse burns on: %d days left. Click a corridor in a rival's hospital to throw it there.",
  sabotage_bomb_not_here = "Not here: %s.",
  sabotage_bomb_sent = "Thrown...",
  sabotage_bomb_notice = "Litter bomb alert! Somebody has planted a litter bomb on one of your corridors. Find it and click it before it goes off, then throw it at a rival.",
  sabotage_bomb_picked = "You have picked up the litter bomb, and its fuse burns on. Throw it onto a corridor of a rival's hospital before it goes off in yours!",
  sabotage_bomb_blast = "A litter bomb has gone off in your hospital! Your handymen have some sweeping to do.",
  sabotage_bomb_in_hands = "You held on to the litter bomb for too long: it went off in your own hospital!",
  sabotage_bomb_blast_rival = "Your litter bomb has gone off in the hospital of %s.",
  sabotage_bomb_found = "Your litter bomb was found: %s picked it up in time. They may throw it on, even back at you!",
  level_rats_notice = "Rats! A swarm has found its way into the hospital. Click them to shoot them before they breed in the litter.",
  data_mismatch_help = "This server's Theme Hospital files are from another edition of the game than yours (the levels and multiplayer maps differ), and games with both would not stay the same. Point CorsixTH at the same edition as the server's (Options, Folder Options, Theme Hospital location), for example the GOG version, and connect again.",
  demo_not_supported = "You are using the demo of Theme Hospital. This server starts every game from its own copy of the full game, which the demo cannot open. To play online, point OpenTH at the full game (GOG, Steam, the EA app or the original CD) in Options, Folder Options, Theme Hospital location, and connect again.",
  vaccination_mode_hint = "Vaccination mode: click the infected patients to have a nurse vaccinate them. Right-click, press Esc or click the syringe again to stop.",
  emergency_refused = "Refusing the emergency cost the hospital %d reputation.",
  level_intro_6 = "Emergency! This town's hospitals take every emergency the helicopter can fly in. For the first year it comes four times a month, to each of your hospitals in turn: inflation and psychiatry cases from February (and a few for the pharmacy), operating theatre cases from May, slack tongues and broken bones from June. In May every hospital gets slack tongue patients, so research the Slack Tongue Clinic early. Refusing an emergency costs reputation, but losing patients to them is forgiven more than usual, and you can refer emergency patients to a friend's hospital that can cure them. Fewer patients walk in while the emergencies last; from the second year more come, and epidemics sweep through every two or three months. Rats like it here too. Hire consultants while you can: from the ninth month only junior doctors are looking for work. To win, each hospital needs a reputation of 550, $60,000 in the bank, 150 patients cured, a cure rate of 40 per cent and the hospital value shown in the Progress Report.",
  level_slack_tongue_warning = "Reports are coming in of slack tongues all over town. In May every hospital will get slack tongue emergencies: research the Slack Tongue Clinic before then.",
  level_intro_8 = "Team Town, Matroftt's map, is made for two against two: the four hospitals stand in pairs in the middle of town, team mates side by side, with plenty of land for sale on every side. Put friends on the same team and race the other pair. To win, each hospital needs a reputation of 650, $100,000 in the bank, 200 patients cured, a cure rate of 50 per cent and the hospital value shown in the Progress Report. With two or three players it is played on another town's map.",
  level_intro_9 = "Crossroads, Matroftt's map, has room for eight: the town is laid out in three rows of three, with eight hospitals already walled in around four small plots for sale in the middle, where the paths cross. The four corner hospitals are a little bigger. With four players or fewer only the corners are taken and the other hospitals are for sale too. Patients walk in from every edge of town. To win, each hospital needs a reputation of 650, $150,000 in the bank, 300 patients cured, a cure rate of 55 per cent and the hospital value shown in the Progress Report.",
  level_intro_everest = "Mount Everest. Six districts lie at the foot of the highest mountain in the world, three north of the old town square and three south of it, all laid out alike. Each player starts with a hospital in a district; the five smaller buildings round it are for sale, and so are four big buildings beside the square and the four houses on it, so expect to bid against your neighbours for land. The mountain is restless: an earthquake shakes the valley every four months for the first four years, a little harder each year, so keep your handymen busy. Each one sets off avalanches on the slopes: for ten days after the main shock injured climbers come down to every hospital, more after a stronger quake, so make room in your waiting areas. When the earthquakes are over, the climbing season brings about a hundred extra patients each April and October. Hire consultants while you can. The valley's Medical University will not last the first year, and from the second year to the end of the third only junior doctors look for work; a training room makes the difference. Rooms and research go as far as level 9 of the campaign: everything but the DNA fixer and the jelly vat. To win, each hospital needs a reputation of 800, $400,000 in the bank, 1,000 patients cured, a cure rate of 60 per cent and the hospital value shown in the Progress Report. With two to four players the corner districts are taken and the other start hospitals are for sale too.",
  level_intro_specialists = "Specialists is a game for three hospitals that work together, side by side in one street. Every hospital has a role. Mind hires psychiatrists, Body hires surgeons and Lab hires researchers; doctors without a specialty and all other staff are for everybody. The rooms that need research are dealt out over the roles, so each hospital researches only its own and gets the others from its team mates. Send each other research and specialists, and refer the patients you cannot treat. Improving what you already have is always allowed. From west to east the hospitals are Mind, Body and Lab, in the order of the players' colours; everybody hears their role on the first day. The game needs all three hospitals in co-op: fill the empty places with bots. You win together when all three hospitals have a reputation of 700, $200,000 in the bank, 300 patients cured, a cure rate of 55 per cent and the hospital value shown in the Progress Report.",
  specialists_role_mind = "Mind (psychiatrists)",
  specialists_role_body = "Body (surgeons)",
  specialists_role_lab = "Lab (researchers)",
  specialists_your_role = "You are the %s hospital of your team. Only you can research these rooms: %s. You cannot hire the other specialists: ask your team mates for them, and send them what they need.",
  specialists_team = "Your team: %s. Trade research and staff with them, and refer the patients you cannot treat.",
  specialists_nursery = "Only the %s hospital of your team can build a Nursery. Refer expectant mothers to it.",
  specialists_nursery_yours = "Only you can build a Nursery: your team mates will refer expectant mothers to you. Keep a Surgeon free for complicated births.",
  specialists_not_yours = "Only the %s hospital of your team can research this. Ask your team mate for it.",
  level_intro_triage = "Triage is a game for three to five hospitals that work together on one campus. The front hospital by the main road gets every new patient. It builds the GP's offices and the diagnosis rooms, hires doctors without a specialty, and cures nobody: once a patient is diagnosed, he walks over by himself to a back hospital that has the room for his cure. The back hospitals stand on two sides: psychiatry's in the west, surgery's in the east. Patients cured and the cure rate count for the whole team: 150 patients cured for every hospital and a cure rate of 55 per cent. Each hospital also needs a reputation of 700, $150,000 in the bank and the hospital value shown in the Progress Report. The front hospital cures nobody, so its reputation does not rise by itself: the others can give it some of theirs. Earthquakes strike in April, August and December, around the 13th: each one sends 70 to 80 injured to the front hospital at once, and a small tremor warns of it 12 days before. Every earthquake brings 5 per cent more injured than the one before.",
  triage_you_front = "You are the front hospital: every new patient comes to you. Build GP's offices and diagnosis rooms, and no treatment rooms, and hire doctors without a specialty: once diagnosed, each patient goes on by himself to the hospital that cures him.",
  triage_you_back = "You are a back hospital. Patients come to you diagnosed, from the front hospital. You cure in these rooms: %s. Build them, and the staff room and toilets.",
  triage_your_twin = "%s cures the same diseases as you: each patient goes to whichever of you has the room and fewer patients.",
  triage_quake = "An earthquake! %d injured are on their way to the front hospital, %s.",
  triage_going = "Going to %s",
  triage_not_yours = "Your hospital does not build the rooms this is for: another hospital of your team does.",
  level_everest_season = "The climbing season has begun! About %d climbers are coming down the mountain to every hospital this month, on top of the usual patients.",
  level_everest_avalanche = "The earthquake has set off avalanches on the mountain! About %d injured climbers are coming down to every hospital over the next ten days, on top of the usual patients.",
  level_everest_university_warning = "Terrible news: the valley's Medical University has collapsed. No more doctors will graduate for a long time, and from the new year only junior doctors will be looking for work in every hospital. Hire the consultants and specialists you need now, and build a training room.",
  level_everest_juniors_only = "There are no trained doctors left to hire: until a new Medical University opens, only junior doctors are looking for work. Train them up in your training room.",
  level_everest_doctors_back = "The new Medical University has opened its doors. Trained doctors and consultants are looking for work again.",
  level_intro_7 = "Cutthroat. Every hospital in this town wants to be the best, and none of them plays fair. There is a truce until March; then the dirty tricks open up month by month: rat attacks, smear campaigns and broken boilers first, evil handymen, epidemics and espionage from June, forced emergencies and headhunters from September, and the strongest level of every trick from the second year. Each month one trick is sold at half price, the hospital furthest behind pays half for all of them, and the leader pays half as much again. Worth fighting over: job fairs in April, October, next April and next October bring surgeons, psychiatrists, researchers and consultants to the hiring list, first come first served. In August, February and the August after, every hospital gets the same emergency at once, and the first to save every patient earns $10,000 and reputation. The first to discover the X-ray, the scanner or the blood machine earns $10,000 too (stolen plans do not count), and every quarter the hospital that cured the most patients gains reputation. Rats sent by a rival pay $100 each when shot. Machines wear out faster here, and four earthquakes will shake the town, each stronger than the last. To win, a hospital needs a reputation of 650, $150,000 in the bank, 300 patients cured, a cure rate of 55 per cent and the hospital value shown in the Progress Report. With four players the town is Matroftt's map.",
  level7_truce_over = "The truce is over: dirty tricks can be bought from now on (MULTIPLAYER > DIRTY TRICKS).",
  level7_trick_of_month = "Trick of the month: %s costs half price until the month ends.",
  level7_job_fair_soon = "A job fair opens next month: surgeons, psychiatrists, researchers and consultants will be on the hiring list. First come, first served.",
  level7_job_fair = "The job fair is open: specialists are on the hiring list this month.",
  level7_race_emergency = "A race emergency: every hospital gets the same emergency now. The first to save every patient earns $%d and reputation.",
  level7_race_won = "%s saved every patient of the race emergency first and earns $%d.",
  level7_race_bonus = "Race emergency bonus",
  level7_breakthrough = "Medical breakthrough: %s discovered the %s first and earns $%d.",
  level7_breakthrough_bonus = "Breakthrough bonus",
  level7_quarter = "Health Ministry rankings: %s cured the most patients this quarter (%d) and gains reputation.",
  level7_rat_bounty = "Rat bounty",
  sabotage_rats_notice = "Rats! A swarm has moved into the hospital. While they run about they cost reputation every day: click them to shoot them.",
  sabotage_rats_reminder = "%d rats are still running about the hospital, costing reputation every day.",
  -- Every two weeks while attack rats run about (%d: how many), in turn.
  sabotage_rats_reminders = {
    "%d rats are still running about the hospital, costing reputation every day. Click them to shoot them.",
    "The rats are still here, %d of them, and the patients are talking about it. Shoot them!",
    "Your hospital still has %d rats. Every day they stay costs you reputation.",
  },
  -- A month after an evil handyman (from a rival) started in this hospital,
  -- and every month he stays, in turn.
  sabotage_handyman_hint = {
    "Your equipment has been breaking a lot lately. Could there be an evil handyman in your hospital?",
    "Things keep going wrong around here. Is every one of your handymen really yours? Sack one who is not.",
    "A handyman nobody remembers hiring is wandering your corridors. Look at your handymen: a stranger can be thrown out.",
  },
  sabotage_headhunter_notice = "%s has been offered a better job at another hospital and asks for a $%d pay rise. Agree within 10 days, or they leave.",
  sabotage_headhunter_left = "%s has left for a better offer.",
  sabotage_headhunter_won = "%s left their hospital and is on the hiring list: hire them within %d days, before anybody else may.",
  sabotage_boiler_notice = "The boiler has broken down, and it was no accident. Your handymen are repairing it: the more of them, the sooner.",
  sabotage_smear_notice = "Bad press: a smear campaign against the hospital keeps some patients away for %d month(s).",
  sabotage_smear_over = "The smear campaign is over: patients come to the hospital as before.",
  sabotage_smear_done = "Your smear campaign against %s is over: %d patients went to other hospitals instead.",
  sabotage_espionage_got = "Your spy brought back: %s.",
  sabotage_spy_caption = "Spy on %s: pick %d",
  sabotage_spy_pick = "Pick what your spy should copy, then press Steal.",
  sabotage_spy_steal = "Steal ($%d)",
  sabotage_headhunt_caption = "Headhunter at %s: whom?",
  sabotage_headhunt_pick = "Pick the member of staff to tempt away, then press Send.",
  sabotage_headhunt_send = "Send ($%d)",
  sabotage_headhunt_row = "%s (%s): skill %d%%, $%d a month",
  sabotage_headhunter_left_to = "%s has left to work for %s, who offered more.",
  sabotage_headhunter_won_to = "Your headhunter succeeded: %s is on the way to work for you, at $%d a month.",
  sabotage_headhunter_kept = "%s gave %s the pay rise: your headhunter came back empty-handed.",
  sabotage_epidemic_declared = "%s declared the epidemic you sent them and paid a $%d fine.",
  sabotage_epidemic_hidden = "%s covered up the epidemic you sent them and got away with it.",
  sabotage_epidemic_caught = "%s tried to cover up the epidemic you sent them: the inspector fined them $%d.",
  sabotage_espionage_notice = "Somebody has copied files from the research department.",
  sabotage_espionage_notice_3 = "Somebody broke into the research department: files copied, and the current research set back by half.",
  sabotage_arrived = "Your evil handyman has started work at %s.",
  sabotage_caught = "You threw out a handyman who was not yours: %s sent him. He goes back to them.",
  sabotage_caught_owner = "Your evil handyman is back from %s: he made a mess there until they caught him. He works for you again.",
  sabotage_went_home = "Your evil handyman's time at %s is up and nobody caught him: mission accomplished. He has gone home.",
  sabotage_refused = "That dirty trick cannot be done: %s.",
  sabotage_emergency_fax = {
    "An emergency has been sent your way, and you cannot refuse it.",
    "%d patients with %s are arriving by helicopter.",
    "Treat as many as you can before the time runs out.",
  },
  -- Speed votes (a new speed needs more than half of the players)
  vote_request = "%s would like to change the game speed",
  vote_request_speed = "to %s.",
  vote_agree = "Agree",
  vote_decline = "Decline",
  vote_asked = "You asked the others to change the speed to %s.",
  vote_open = "A speed change is already being voted on.",
  vote_confirm = "Ask the other players to change the game speed to %s?",
  vote_passed = "The players agreed: the speed is now %s.",
  vote_passed_paused = "The players agreed on %s: the game goes on at that speed when it is unpaused.",
  vote_declined = "%s declined the change of speed to %s.",
  vote_lapsed = "Not enough players agreed in time: the speed stays as it was.",
  menu_caption = "  MULTIPLAYER  ",
  menu_trade = "  TRADE WITH OTHER PLAYERS  ",
  menu_research = "  SHARE RESEARCH  ",
  menu_team_staff = "  TEAM MATES' STAFF  ",
  player_away_note = "%s has left: their hospital does not count for the team's goals until they rejoin (same room, same name).",
  player_back_note = "%s is back: their hospital counts for the team's goals again.",
  player_away_bots_note = "%s has left: their assistant runs their hospital until they rejoin (same room, same name).",
  player_back_bots_note = "%s is back and runs their hospital again.",
  hire_gone = "That candidate is no longer on the list. Here is the next one.",
  hire_taken_by = "%s just hired that candidate. Here is the next one.",
  play_as_online = "Only in a multiplayer game opened on its own, not while playing online.",
  player_joined_game = "%s has joined the game.",
  player_rejoined_game = "%s is back in the game.",
  server_eu1 = "EU1: stable",
  server_us1 = "US1: stable",
  discord = "Discord",
  discord_hint = "Looking for people to play with? Join our Discord!",
  server_eu2 = "EU2: test builds",
  menu_colours = "  PLAYER COLOURS  ",
  menu_colours_all = "  EVERYBODY'S PEOPLE  ",
  menu_colours_others = "  OTHER PLAYERS' PEOPLE  ",
  menu_colours_off = "  OFF  ",
  menu_bot_chat = "  BOT CHAT  ",
  menu_bot_chat_all = "  ALL  ",
  menu_bot_chat_auto = "  NO SMALL TALK FROM 3 BOTS ON  ",
  menu_bot_chat_useful = "  NO SMALL TALK  ",
  menu_bot_chat_off = "  OFF  ",
  menu_scoreboard = "  SCOREBOARD  ",
  scores_header = "Score (1000: goals met)",
  scores_title = "Final scores",
  scores_close = "Close",
  -- What the bots in your hospital (your assistant) do; a tick for each job.
  menu_assistant = "  ASSISTANT  ",
  menu_assistant_build = "  BUILDS DEPARTMENTS  ",
  menu_assistant_corridor = "  FURNISHES THE CORRIDORS  ",
  menu_assistant_hire = "  HIRES STAFF (ABOVE 75%)  ",
  menu_assistant_replace = "  REPLACES STAFF WITH BETTER ONES  ",
  menu_assistant_faxes = "  ANSWERS FAXES  ",
  menu_assistant_loan = "  REPAYS THE LOAN  ",
  menu_assistant_auctions = "  BIDS AT AUCTIONS  ",
  menu_assistant_plots = "  BUYS PLOTS  ",
  menu_assistant_research = "  SETS RESEARCH PRIORITIES  ",
  menu_assistant_heating = "  ADJUSTS THE HEATING  ",
  assistant_no_building = "The game options of this game say that bots do not build in a player's hospital.",
  menu_chat = "  SEND A MESSAGE (%1%)  ",
  menu_chat_history = "  CHAT HISTORY  ",
  chat_history_caption = "Chat history",
  chat_history_all = "All messages",
  chat_history_players = "Players only",
  chat_history_empty = "Nobody has written anything yet.",
  menu_players = "  PLAYERS  ",
  menu_sabotage = "  DIRTY TRICKS  ",
  -- Player list (in game)
  players_caption = "Players",
  players_name = "Player",
  players_hospital = "Hospital",
  players_ping = "Ping",
  players_status = "Status",
  players_value = "Value",
  players_balance = "Balance",
  players_reputation = "Rep",
  players_goals = "Goals",
  goals_done = "reached",
  goals_failing = "failing",
  goals_open = "-",
  players_ms = "%d ms",
  players_you = "you",
  players_playing = "playing",
  players_left = "left the game",
  players_quiet = "no answer for %d s",
  players_behind = "%d hours behind",
  players_waiting = "Waiting for the server's list...",
  players_note = "Ping: average of the last 10 seconds. Value: the hospital value (a level goal).",
  looking_at = "Looking at %s",
  -- Progress Report tooltips for another player's hospital: name, goal_target
  -- or goal_limit, the goal's value, then the current value (goal first, as
  -- in your own hospital's tooltips)
  goal_other = {
    reputation = "%s: reputation (%s %d), now %d",
    balance = "%s: balance (%s $%d), now $%d",
    percentage_cured = "%s: patients cured (%s %d%%), now %d%%",
    num_cured = "%s: patients cured (%s %d), so far %d",
    percentage_killed = "%s: patients who died (%s %d%%), now %d%%",
    value = "%s: hospital value (%s $%d), now $%d",
  },
  goal_target = "goal:",
  goal_limit = "limit:",
}

tooltip.multiplayer_window = {
  save_name = "The save's name. Your name and the game date are added to it.",
  move_hospital = "Right click: move to a hospital a bot plays",
  add_assistant_button = "Add an assistant: a bot that helps in this hospital and takes no place",
  assistant = "A bot that helps in this hospital",
  assistant_mine = "Your assistant. Click: send it away",
  assistant_host = "Click: send the assistant away. Right click: an easy, normal or hard bot",
  bot_level = "Right click: an easy, normal or hard bot",
  player_row = "Click: look at this player's hospital (N: the next hospital)",
  chat_target = "Who the message is for: everybody, your team (in a race of teams) or one player. Click or press Tab for the next",
  auctions = "The host decides which plots of land go to auction when a player asks to buy one",
  auctions_near = "Plots on another player's side or next to another hospital's land go to auction; the others are simply bought",
  auctions_all = "Every plot goes to auction among all the hospitals that may buy it",
  auctions_none = "No auctions: whoever asks first buys the plot",
  game_options = "The game's options: land auctions and more (the host sets them)",
  tricks = "The host decides: in a race, players may buy dirty tricks against rivals, or not (as in the original game)",
  sharing = "The host decides: players may share or sell research to each other, or not (as in the original game)",
  rats = "The host decides: in a race with dirty tricks, players may let rats loose in a rival's hospital (they cost it reputation), or not; the same goes for the swarms of rats on level 6",
  helpers = "The host decides: a bot sharing a person's hospital builds rooms and puts things in the corridors, or leaves that to the person (it still hires staff, pays bonuses, shares research, bids at auctions and buys land)",
  refer_button = "Offer this patient to another player's hospital. They must accept.",
  share_research = "Offer research you have to another player's hospital, free or for a price. They must accept.",
  ask_money = "Ask another player for money. They decide whether to pay.",
  send_staff = "Send this member of staff to another player's hospital. They must accept.",
  allies_staff = "Your team mates' staff, to ask them for someone (also in the Multiplayer menu)",
  ask_staff = "Ask this hospital for the member of staff you selected. The price is paid only if they send them.",
  server = "Address of the multiplayer server, for example eu2.openth.org:47800",
  server_eu1 = "eu1.openth.org: the newest stable release",
  server_us1 = "us1.openth.org: the newest stable release",
  discord = "OpenTH's Discord: find other players, ask for help and hear about new versions first. Opens openth.org/discord in your web browser.",
  server_eu2 = "eu2.openth.org: the newest test build",
  name = "The name other players see",
  connect = "Connect to the server and show its rooms",
  download = "This server runs another version of the game: open its download page in your web browser",
  get_version = "Download this server's version of the game and restart the game with it. Your saves and settings stay.",
  switch_version = "Restart the game as this server's version, which you have already",
  password = "Password of the room to join or create (empty: no password)",
  room_chat = "Type here and press Enter to talk to everybody in the room",
  room_map = "The level's map as the game would start now: each hospital in its colour, and who plays it",
  colour = "Your hospital's colour: players with the same colour build one hospital together. Click to pick one (the host sets the bots' too)",
  colour_saved = "Your hospital in this saved game. Click to pick another one that no other player has",
  team = "Your team: the same team wins together, different teams race to the goals and may play dirty tricks on each other. Click to change it (the host sets the bots' too). Right-click for the team before.",
  levels_players = "The map for this many players. Click for more players, right-click for fewer. Each number has its own map: another town, or the same town with more plots for sale.",
  show_password = "Show the password as typed. Otherwise it shows as stars, so that streams and videos do not give it away.",
  patients = "How many patients come to each hospital",
  patients_calm = "As many as a single player hospital gets (it shares the town with three computer hospitals)",
  patients_busy = "Twice as many as a single player hospital gets",
  patients_battle = "Four times as many as a single player hospital gets: a hectic race",
  staff_note = "Each month every hospital gets the same people to hire, under other names, so hiring takes nobody away from another hospital.",
  staff = "Where the hospitals hire their staff",
  staff_shared = "One list for all hospitals: whoever hires somebody first gets them, the others see the next one",
  slow_start = "The game starts at the slowest speed for 5 minutes, then runs at the slower speed for 5 minutes and then continues at normal speed. Everybody sees a countdown and is warned before each change",
  pregnancy = "Expectant mothers come to the hospitals and give birth in a Nursery, a new room with Midwives. Bots cannot run a Nursery yet",
  level = "Choose the level in a list with its goals and a map. One shared hospital plays the campaign's levels; several hospitals play the multiplayer levels (1 to 8, a higher number plays level 8). Level 6 is Emergency!: emergencies four times a month in the first year, then epidemics; level 7 is Cutthroat, made for a competitive race: dirty tricks month by month, job fairs, race emergencies and earthquakes; level 8 is Team Town, Matroftt's map made for two against two",
  players = "How many players the room is for",
  ready = "Tell the host you are ready to start",
  continue_game = "Continue a multiplayer game saved earlier (File > Save, or the monthly autosave): pick it from the list. Without one the room starts a new game",
  new_game = "Start a new game instead of the saved one",
  start = "Start the game for everybody in the room",
}

tooltip.main_menu = {
  new_game = "Start the first level on the campaign",
  custom_campaign = "Play a campaign created by the community",
  custom_level = "Build your hospital in a single scenario",
  continue = "Continue your latest saved game",
  load_game = "Load a saved game",
  options = "Tweak various settings",
  map_edit = "Create a custom map",
  multiplayer = "Play with others through a multiplayer server (experimental)",
  discord = "OpenTH's Discord: find other players, ask for help and hear about new versions first. Opens openth.org/discord in your web browser.",
  exit = "No, no, please don't leave!",
  quit = "You are about to quit from CorsixTH. Are you sure this is what you want to do?",
}

load_game_window = {
  caption = "Load Game (%1%)",
  load_button = "Load",
}

tooltip.load_game_window = {
  load_game = "Load game %s",
  load_game_number = "Load game %d",
  load_autosave = "Load autosave",
}

custom_game_window = {
  caption = "Custom Game",
  free_build = "Free Build",
  load_selected_level = "Start",
}

tooltip.custom_game_window = {
  choose_game = "Click a level to read more about it",
  free_build = "Tick this box if you want to play without money or winning and losing conditions",
  load_selected_level = "Load and play the selected level",
}

custom_campaign_window = {
  caption = "Custom Campaign",
  start_selected_campaign = "Start campaign",
  duplicates_warning = "%d campaign(s) with duplicate names have been hidden",
}

tooltip.custom_campaign_window = {
  choose_campaign = "Choose a campaign to read more about it",
  start_selected_campaign = "Load the first level of this campaign",
  duplicates_warning = "See the console window for specific errors",
}

save_game_window = {
  caption = "Save Game (%1%)",
  new_save_game = "New Savegame",
  save_button = "Save",
  missing_filename = "Please enter the name of the new save or select the save to overwrite.",
}

tooltip.save_game_window = {
  save_game = "Overwrite savegame %s",
  new_save_game = "Enter name for a new savegame",
}

save_map_window = {
  caption = "Save Map (%1%)",
  new_map = "New Map",
  save_button = "Save",
  missing_filename = "Please enter the name of the new map file or select the map file to overwrite.",
}

tooltip.save_map_window = {
  map = "Overwrite map %s",
  new_map = "Enter name for a map savegame",
}

load_map_window = {
  caption = "Load Map (%1%)",
  load_button = "Load",
}

menu_list_window = {
  name = "Name",
  save_date = "Modified",
  ok = "OK",
  back = "Back",
}

tooltip.menu_list_window = {
  name = "Click here to sort the list by name",
  save_date = "Click here to sort the list by last modification date",
  ok = "Confirm choice",
  back = "Close this window",
}

options_window = {
  caption = "Settings",
  option_on = "On",
  option_off = "Off",
  option_enabled = "Enabled",
  option_disabled = "Disabled",
  capture_mouse = "Capture Mouse",
  right_mouse_scrolling = "Mouse Scrolling",
  right_mouse_scrolling_option_middle = "Middle Button",
  right_mouse_scrolling_option_right = "Right Button",
  customise = "Customise",
  folder = "Folders",
  accessibility = "Accessibility",
  language = "Game Language",
  back = "Back",
  autosave_frequency = "Autosave Frequency",
  hotkey = "Hotkeys",
  check_for_updates = "Check for Updates",
  sound = "Sound",
  graphics = "Graphics",
  apply = "Apply",
  cancel = "Cancel",
}

graphics_window = {
  caption = "Graphics",
  fullscreen = "Fullscreen",
  window_size = "Window Size",
  original_aspect_ratio = "Original Aspect (4:3)",
  ui_scale = "UI Scale",
  scale_auto = "Auto",
  cursor_scale = "Cursor Scale",
  custom_window_size = "Custom...",
  override_resolution = "Override Resolution",
  width = "Width",
  height = "Height",
  option_on = "On",
  option_off = "Off",
  apply = "Apply",
  cancel = "Cancel",
}

autosave_frequency = {
    monthly = "Monthly",
    weekly = "Weekly",
    daily = "Daily",
}

tooltip.autosave_frequency = {
    monthly = "Autosave once per month, on the first day of each month. A total of 12 saves with a depth of 1 year.",
    weekly = "Autosave once per week on the 1st, 7th, 14th, 21nd, and 28th of each month. A total of 60 saves with a depth of 1 year.",
    daily = "Autosave once per day at the start of each in-game day. A total of 365 saves with a depth of 1 year. Please note that a typical save can take up to 1 megabyte or even more. This way your autosaves folder can grow to 300-500 MB.",
}

tooltip.options_window = {
  capture_mouse = "Click to toggle capturing the cursor while in game",
  right_mouse_scrolling = "Toggle the mouse button that is used to scroll the map",
  customise = "More settings you can change to customise your game play experience",
  folder = "Folder Options",
  accessibility = "Accessibility Options",
  language = "The language texts in the game will appear in",
  select_language = "Select the game language",
  language_dropdown_item = "Choose %s as language",
  language_dropdown_no_font = "Select a font in the folders settings to enable this language",
  back = "Close the Settings window",
  autosave_frequency = "Set how often the game will make autosaves.",
  hotkey = "Change keyboard hotkeys.",
  check_for_updates = "Sets whether the game should look for updates on launch.",
  sound = "Change audio settings",
  graphics = "Change display settings",
}

tooltip.graphics_window = {
  fullscreen = "Whether the game should run in fullscreen or windowed mode",
  fullscreen_button = "Click to toggle fullscreen mode",
  window_size = "The window size the game should run in",
  select_window_size = "Select a new window size",
  original_aspect_ratio = "Apply black bars if necessary to preserve the original game's 4:3 aspect ratio",
  window_size_does_not_fit = "The window size does not fit the current display",
  ui_scale = "Scale the user interface.",
  select_ui_scale = "Select a new user interface scale",
  cursor_scale = "Scale the cursor.",
  select_cursor_scale = "Select a new cursor scale",
  override_resolution = "Specify a resolution to use instead of the native window resolution. When off the native monitor resolution is used instead.",
  width = "Enter desired window width",
  height = "Enter desired window height",
  apply = "Apply the entered window size",
  cancel = "Return without changing the window size",
}

audio_window = {
  caption = "Sound Settings",
  audio = "Global Audio",
  sound_volume = "Sound Volume",
  announcement_volume = "Announcement Volume",
  music_volume = "Music Volume",
  play_own_music = "Play Own Music",
  midi_api = "MIDI API",
  midi_port = "MIDI Port",
  soundfont = "SoundFont",
  default_midi_api = "Default (Software)",
  default_midi_port = "Default",
  jukebox = "Jukebox",
  back = "Back",
  soundfont_location_caption = "Choose soundfont (%1%)",
  no_soundfont_specified = "Using default soundfont",
}

tooltip.audio_window = {
  audio_button = "Turn on or off all game audio",
  audio = "Toggle on or off",
  sound_volume = "Sound volume",
  announcement_volume = "Announcement volume",
  music_volume = "Music volume",
  play_own_music = "Choose between your own music, or Theme Hospital's original soundtrack",
  play_own_music_button = "Turn on to play your own music, or off to listen to the original Theme Hospital soundtrack",
  play_own_music_no_folder_set = "No personal music folder set. Please set one in Folder Settings first.",
  midi_api = "The API to use for in game music. Not used with custom music folder.",
  midi_port = "Device port to use for in game music.",
  soundfont = "Location of a Soundfont file for playing MIDI music. A default Soundfont is used if not specified.",
  browse = "Browse for folder location",
  browse_soundfont = "Browse for another Soundfont file (sf2, or sf3) ( Current location: %1% ) ",
  no_soundfont_specified = "Using default soundfont",
  jukebox = "Open the Jukebox to control the music",
  back = "Close the window",
}

customise_window = {
  caption = "Custom Settings",
  option_on = "On",
  option_off = "Off",
  alien_dna_only_by_emergency_on = "Emergency Only",
  alien_dna_only_by_emergency_off = "Regular Patients",
  disable_fractured_bones_females_on = "Male Only",
  disable_fractured_bones_females_off = "Male and Female",
  professor_menu_on = "Professor",
  professor_menu_off = "List",
  back = "Back",
  movies = "Movies",
  play_intro = "Play Intro Movie",
  professor_menu = "Main Menu",
  menu_font = "Menu Font",
  allow_user_actions_while_paused = "Build While Paused",
  alien_dna_only_by_emergency = "Alien Patients",
  disable_fractured_bones_females = "Fractured Bones",
  pregnancy = "Pregnancy",
  enable_avg_contents = "Average Contents",
  remove_destroyed_rooms = "Remove destroyed rooms",
  machine_menu_button = "Machine menu button",
  enable_insurance_blue_banknote = "Insurance Blue Banknote",
}

tooltip.customise_window = {
  movies = "Global movie control. This will allow you to enable or disable all movies",
  play_intro = "Turn the intro movie on and off. Global movies must be on if you want the intro movie to play each time you launch CorsixTH",
  professor_menu = "Professor: the original game's main menu, the professor at his chart points at what you pick. List: CorsixTH's list of buttons. With the intro on, the professor walks up to his chart after it.",
  menu_font = "The font of the menus and the lobby, in languages written in Latin letters. Theme Hospital: the original game's pixel font.",
  allow_user_actions_while_paused = "In the original Theme Hospital, the player could only use the top menu while the game was paused. This is the default behaviour in CorsixTH, but turning this option on will allow you to build rooms and pick up objects while the game is paused",
  alien_dna_only_by_emergency = "Due to incomplete animations, patients with Alien DNA will only appear via Emergencies by default. To allow patients with Alien DNA to visit your hospital normally, set this option to Regular Patients",
  disable_fractured_bones_females = "Due to poor animation, female patients with Fractured Bones will not appear by default. To allow female patients with Fractured Bones to visit your hospital, set this option to Male and Female",
  pregnancy = "In new single-player games, expectant mothers come to your hospital and give birth in a Nursery. In multiplayer the host switches it on in the room's game options. Levels that have them by themselves keep them",
  enable_avg_contents = "If you would like the game to remember which extra objects you usually add while building rooms, turn this option on",
  remove_destroyed_rooms = "In the original Theme Hospital, exploded machines made rooms permanently unusable. If you would like to be able to remove destroyed rooms for a fee, turn this option on",
  machine_menu_button = "If you would like to have a machine menu button in bottom panel, turn this option on. Keep in mind that this button will not be available in small screen resolutions",
  enable_insurance_blue_banknote = "Patient payments made via an insurance company feature a blue floating banknote animation, allowing for immediate visual distinction from payments made directly to the hospital. If you prefer the original display style, where all payments are in green, you can disable this option",
  back = "Close this menu and go back to the Settings Menu",
}

folders_window = {
  caption = "Folder Locations",
  theme_hospital_install = "TH Data",
  unicode_font = "Font",
  audio_music = "Music",
  savegames = "Saves",
  screenshots = "Screenshots",
  not_specified = "No folder location specified yet!",
  -- next four are the captions for the browser window, which are called from the folder setting menu
  new_th_location = "Here you can specify a new Theme Hospital installation directory or ISO file. As soon as you choose the new directory the game will be restarted. Note that file extensions are not currently shown.",
  savegames_location = "Select the directory you want to use for Saves",
  music_location = "Select the directory you want to use for your Music. Upon submission, your music will start playing. To switch back to the Theme Hospital original soundtrack later, you can do so from Sound Settings.",
  screenshots_location = "Select the directory you want to use for Screenshots",
  back  = "Back",
}

tooltip.folders_window = {
  browse = "Browse for folder location",
  theme_hospital_install = "The directory or ISO file of the original Theme Hospital installation, which is required to run CorsixTH",
  unicode_font = "Location of a font file that is capable of displaying Unicode characters required by your language. If this is not specified you will not be able to choose languages that need more characters than the original game can supply. Example: Russian and Chinese",
  savegames = "By default, the Saves directory is alongside the config file and will be used for storing saved games in. Alternatively, you can choose your own by browsing to the directory that you want to use.",
  screenshots = "By default, the Screenshots are stored in a folder alongside the config file. Alternatively, you can choose your own by browsing to the directory that you want to use.",
  audio_music = "Select a location for your music files by browsing to the directory you want to use (directory must already exist beforehand).",
  browse_font = "Browse for another font file",
  browse_saves = "Browse for another location for your Saves directory",
  browse_screenshots = "Browse for another location for your Screenshots directory",
  browse_music = "Browse for another location for your Music directory",
  no_font_specified = "No font location specified yet!",
  not_specified = "No folder location specified yet!",
  default = "Default location",
  reset_to_default = "Reset the directory to its default location ( %1% )",
  clear_directory = "Clear current directory selection",
  back  = "Close this menu and go back to the Settings Menu",
}

hotkey_window = {
  caption_main = "Hotkey Assignment",
  caption_panels = "Panel Keys",
  button_accept = "Accept",
  button_defaults = "Reset to Defaults",
  button_cancel = "Cancel",
  button_back = "Back",
  button_toggleKeys = "Toggle Keys",
  button_gameSpeedKeys = "Game Speed Keys",
  button_recallPosKeys = "Recall Position Keys",
  panel_globalKeys = "Global Keys",
  panel_generalInGameKeys = "General In-Game Keys",
  panel_scrollKeys = "Scroll Keys",
  panel_zoomKeys = "Zoom Keys",
  panel_gameSpeedKeys = "Game Speed Keys",
  panel_toggleKeys = "Toggle Keys",
  panel_debugKeys = "Debug Keys",
  panel_storePosKeys = "Store Position Keys",
  panel_recallPosKeys = "Recall Position Keys",
  panel_altPanelKeys = "Alternate Panel Keys",
  global_confirm = "Confirm",
  global_confirm_alt = "Confirm Alt",
  global_cancel = "Cancel",
  global_cancel_alt = "Cancel Alt",
  global_fullscreen_toggle = "Fullscreen",
  global_exitApp = "Exit App",
  global_resetApp = "Reset App",
  global_releaseMouse = "Release Mouse",
  global_connectDebugger = "Debugger",
  global_showLuaConsole = "Lua Console",
  global_runDebugScript = "Debug Script",
  global_screenshot = "Screenshot",
  global_stop_movie_alt = "Stop Movie",
  global_window_close_alt = "Close Window",
  ingame_scroll_up = "Scroll Up",
  ingame_scroll_down = "Scroll Down",
  ingame_scroll_left = "Scroll Left",
  ingame_scroll_right = "Scroll Right",
  ingame_scroll_shift = "Speed Shift",
  ingame_zoom_in = "Zoom In",
  ingame_zoom_in_more = "Zoom In More",
  ingame_zoom_out = "Zoom Out",
  ingame_zoom_out_more = "Zoom Out More",
  ingame_reset_zoom = "Reset Zoom",
  ingame_showmenubar = "Show Menu Bar",
  ingame_showCheatWindow = "Cheat Menu",
  ingame_loadMenu = "Load Game",
  ingame_saveMenu = "Save Game",
  ingame_jukebox = "Jukebox",
  ingame_openFirstMessage = "Level Message",
  ingame_pause = "Pause",
  ingame_gamespeed_slowest = "Slowest",
  ingame_gamespeed_slower = "Slower",
  ingame_gamespeed_normal = "Normal",
  ingame_gamespeed_max = "Max",
  ingame_gamespeed_thensome = "Then Some",
  ingame_gamespeed_speedup = "Speed Up",
  ingame_panel_bankManager = "Bank Manager",
  ingame_panel_bankStats = "Bank Status",
  ingame_panel_staffManage = "Manage Staff",
  ingame_panel_townMap = "Town Map",
  ingame_panel_casebook = "Casebook",
  ingame_panel_research = "Research",
  ingame_panel_status = "Status",
  ingame_panel_charts = "Charts",
  ingame_panel_policy = "Policy",
  ingame_panel_machineMenu = "Machines Menu",
  ingame_panel_adviserHistory = "Adviser History",
  ingame_panel_map_alt = "Town Map 2",
  ingame_panel_research_alt = "Research 2",
  ingame_panel_casebook_alt = "Casebook 2",
  ingame_panel_casebook_alt02 = "Casebook 3",
  ingame_panel_buildRoom = "Build Room",
  ingame_panel_furnishCorridor = "Furnish Corridor",
  ingame_panel_editRoom = "Edit Room",
  ingame_panel_hireStaff = "Hire Staff",
  ingame_rotateobject = "Rotate Object",
  ingame_quickSave = "Quick Save",
  ingame_quickLoad = "Quick Load",
  ingame_restartLevel = "Restart Level",
  ingame_quitLevel = "Quit Level",
  ingame_setTransparent = "Transparent",
  ingame_toggleTransparent = "Toggle transparent",
  ingame_toggleAnnouncements = "Announcements",
  ingame_toggleSounds = "Sounds",
  ingame_toggleMusic = "Music",
  ingame_toggleAdvisor = "Advisor",
  ingame_toggleInfo = "Info",
  ingame_poopLog = "Dump Log",
  ingame_poopStrings = "Dump Strings",
  ingame_patient_gohome = "Send Home",
  ingame_mp_chat = "Multiplayer Chat",
  ingame_mp_next_hospital = "Next Hospital (MP)",
  ingame_mp_own_hospital = "Own Hospital (MP)",
  ingame_sellPickedUpItem = "Sell Picked-up Item",
  ingame_storePosition_1 = "1",
  ingame_storePosition_2 = "2",
  ingame_storePosition_3 = "3",
  ingame_storePosition_4 = "4",
  ingame_storePosition_5 = "5",
  ingame_storePosition_6 = "6",
  ingame_storePosition_7 = "7",
  ingame_storePosition_8 = "8",
  ingame_storePosition_9 = "9",
  ingame_storePosition_0 = "10",
  ingame_recallPosition_1 = "1",
  ingame_recallPosition_2 = "2",
  ingame_recallPosition_3 = "3",
  ingame_recallPosition_4 = "4",
  ingame_recallPosition_5 = "5",
  ingame_recallPosition_6 = "6",
  ingame_recallPosition_7 = "7",
  ingame_recallPosition_8 = "8",
  ingame_recallPosition_9 = "9",
  ingame_recallPosition_0 = "10",
}

tooltip.hotkey_window = {
  button_accept = "Accept and save hotkey assignments",
  button_defaults = "Reset all hotkeys to the program's defaults",
  button_cancel = "Cancel the assignment and go back to the options menu",
  panel_globalKeys = "Assign global hotkeys",
  panel_generalInGameKeys = "Assign general in-game hotkeys",
  button_gameSpeedKeys = "Assign hotkeys to control the game speed",
  panel_scrollKeys = "Assign hotkeys to scroll the screen",
  panel_zoomKeys = "Assign hotkeys to zoom in and out",
  panel_toggleKeys = "Assign hotkeys to toggle options",
  caption_panels = "Assign hotkeys to open panels",
  button_recallPosKeys = "Assign hotkeys to save and recall camera positions",
  panel_debugKeys = "Assign hotkeys for debugging",
  button_back_02 = "Go back to the main hotkey window. Hotkeys changed in this window can be accepted there",
}

font_location_window = {
  caption = "Choose font (%1%)",
}

accessibility_window = {
  caption = "Accessibility Settings",
  enable_screen_shake = "Screen Shake",
  enable_announcer_subtitles = "Announcer Subtitles",
  scroll_speed = "Scroll Speed",
  shift_scroll_speed = "Shift Scroll Speed",
  zoom_speed = "Zoom Speed",
  touch_controls = "Touch Controls",
  quick_rooms_on = "Quick Rooms",
}

tooltip.accessibility_window = {
  enable_screen_shake = "Earthquakes will cause the entire screen to shake. If you would prefer the screen to remain still, turn this option off",
  enable_announcer_subtitles = "If you would like the game to display subtitles for your hospital's announcements, turn this option on",
  scroll_speed = "Set the scroll speed between 1 (slowest) to 10 (fastest). The default is 2.",
  shift_scroll_speed = "Set the speed of scrolling while the shift key is pressed. 1 (slowest) to 10 (fastest). The default is 4.",
  zoom_speed = "Set the camera zoom speed from 10 (slowest) to 1000 (fastest). The default is 80.",
  apply_scrollspeed = "Apply the entered scroll speed.",
  cancel_scrollspeed = "Return without changing the scroll speed.",
  apply_shift_scrollspeed = "Apply the entered shift scroll speed.",
  cancel_shift_scrollspeed = "Return without changing the shift scroll speed.",
  apply_zoomspeed = "Apply the entered zoom speed.",
  cancel_zoomspeed = "Return without changing the zoom speed.",
  touch_controls = "On: a finger on a touch screen gets its own controls (a tap clicks, a long press is a right click, a drag moves the map, bigger buttons and a menu bar). Off: a finger works like the mouse.",
  quick_rooms_on = "On: a new room starts at its smallest size in the middle of the screen, with - and + buttons for its size, and windows go in once the door is placed. Off: you draw the room with the mouse, as in the original game. On by default only on Android.",
}

handyman_window = {
  all_parcels = "All plots",
  parcel = "Plot"
}

tooltip.handyman_window = {
  parcel_select = "The plot where the handyman accepts tasks, click to change setting"
}

new_game_window = {
  caption = "Campaign",
  player_name = "Player name",
  option_on = "On",
  option_off = "Off",
  difficulty = "Difficulty",
  easy = "Junior (Easy)",
  medium = "Doctor (Medium)",
  hard = "Consultant (Hard)",
  tutorial = "Tutorial",
  start = "Start",
  cancel = "Cancel",
}

tooltip.new_game_window = {
  player_name = "Enter the name you wish to be referred to as in the game",
  difficulty = "Select the difficulty level you want to play the game in",
  easy = "If you are new to simulation games this is the option for you",
  medium = "This is the middle way to go if you are unsure what to choose",
  hard = "If you are used to this kind of game and want more of a challenge, pick this option",
  tutorial = "Click here to turn on some help to get you started once in the game",
  start = "Start the game with the chosen settings",
  cancel = "Oh, I didn't really mean to start a new game!",
}

lua_console = {
  execute_code = "Execute",
  close = "Close",
}

tooltip.lua_console = {
  textbox = "Enter Lua code to run here",
  execute_code = "Run the code you have entered",
  close = "Close the console",
}

errors = {
  dialog_missing_graphics = "Sorry, the demo data files don't contain this dialog.",
  save_prefix = "Error while saving game: ",
  load_prefix = "Error while loading game: ",
  load_map_prefix = "Error while loading map: ",
  load_level_prefix = "Error while loading level: ",
  no_games_to_contine = "There are no saved games.",
  load_quick_save = "Error, cannot load the quicksave as it does not exist, not to worry as we have now created one for you!",
  map_file_missing = "Could not find the map file %s for this level!",
  minimum_screen_size = "Please enter a screen size of at least %dx%d.",
  unavailable_screen_size = "The screen size you requested is not available in fullscreen mode.",
  alien_dna_only_by_emergency = "NOTE: There are no animations for Alien patients for sitting down, opening or knocking on doors etc. Like with Theme Hospital, performing those actions will change the patient to normal then back to Alien. Patients with Alien DNA will only appear if they are set to in the level file.",
  disable_fractured_bones_females = "NOTE: The animation for female patients with Fractured Bones is not perfect",
  could_not_load_campaign = "Failed to load the campaign: %s",
  could_not_find_first_campaign_level = "Could not find the first level of this campaign: %s",
  save_to_tmp = "Attempt to write to %s failed. File was written instead to temporary location %s because of the error: %s",
  dialog_empty_queue = "Sorry, a humanoid just had an empty action queue, which means that they didn't know what to do next. Please consult the command window for more detailed information. A dialog with the offending humanoid has been opened. Would you like them to leave the hospital?",
  compatibility_error = {
    new_in_old = "Sorry, this save was created with a newer version of CorsixTH and is not compatible. Please update to a more recent version.",
    demo_in_full = "Sorry, you can't open a demo savegame with the full game files loaded. Please update your TH Data folder setting.",
    full_in_demo = "Sorry, you can't open a full game save with the demo files loaded. Please update your TH Data folder setting.",
  },
  music = "There are playback issues with one or more files in your music directory. Problematic files will be disabled in the jukebox. See the console window for more information.",
  custom_music_bad_path = "Custom Music directory chosen is not a valid directory. Please check the directory and try again.// %s",
  custom_music_no_tracks = "Custom Music directory chosen contains no playable music files. Please check the directory and try again.// %s",
  missing_corsixth_file = "Warning: Could not find file %s, try reinstalling CorsixTH.",
  missing_th_data_file = "Warning: Could not find file %s, the Theme Hospital data is incomplete.",
  missing_level_file = "Error: Could not find the chosen level file.",
  overlay = {
    incorrect_difficulty = "Overlay difficulty must be easy, full or hard. Current value is ",
    incorrect_level_number = "Overlay level number must be 1-12. Current value is ",
    missing_setting = "No difficulty and level number given in overlay field of custom level.",
  },
  cannot_restart_missing_files = "Sorry, but this level cannot be restarted because of missing files %s or %s.",
}

warnings = {
  levelfile_variable_is_deprecated = "Notice: The level '%s' contains a deprecated variable definition in the level file." ..
                                     "'%LevelFile' has been renamed to '%MapFile'. Please advise the map creator to update the level.",
  newersave = "Warning, you have loaded a save from a newer version of CorsixTH. It is not recommended to continue as crashes may occur. Play at your own risk."
}

confirmation = {
  needs_restart = "Changing this setting requires CorsixTH to restart. Any unsaved progress will be lost. Are you sure you want to do this?",
  abort_edit_room = "You are currently building or editing a room. If all required objects are placed it will be finished, but otherwise it will be deleted. Continue?",
  maximum_screen_size = "The window size you have entered is greater than 3000 x 2000. Larger window sizes are possible but will require better hardware in order to maintain a playable frame rate. Are you sure you want to continue?",
  remove_destroyed_room = "Would you like to remove the room for $%d?",
  replace_machine_extra_info = "The new machine will have %d strength (currently %d).",
  restart_mapeditor = "Are you sure you want to restart the map editor?",
  quit_mapeditor = "Are you sure you want to quit the map editor?",
  very_old_save = "There have been a lot of updates to the game since you started. To be sure that all features work as intended would you like to restart this level now?//" ..
  "Your old save won't be deleted unless you overwrite it.",
}

information = {
  custom_game = "Welcome to CorsixTH. Have fun with this custom map!",
  no_custom_game_in_demo = "Sorry, but in the demo version you can't play any custom maps.",
  cannot_restart = "Unfortunately this custom game was saved before the restart feature was implemented.",
  level_lost = {
    "Bummer! You failed the level. Better luck next time!",
    "The reason you lost:",
    reputation = "Your reputation fell below %d.",
    balance = "Your bank balance fell below %d.",
    percentage_killed = "You killed more than %d percent of the patients.",
    cheat = "Hope you didn't click the Lose Level button by accident!",
    staff_happiness = "Your average staff happiness fell below %d%.",
    patient_happiness = "Your average patient happiness fell below %d%.",
    months_played = "You didn't meet the level goals within %d months.",
  },
  cheat_not_possible = "You cannot use that cheat on this level.",
}

tooltip.information = {
  close = "Close the information dialog",
}

totd_window = {
  tips = {
    "Every hospital needs a reception desk and a GP's office to get going. After that, it depends on what kind of patients are visiting your hospital. A pharmacy is always a good choice, though.",
    "Machines such as the Inflator need maintenance. Employ a handyman or two to repair your machines, or you'll risk your staff and patients getting hurt.",
    "After a while, your staff will get tired. Be sure to build a staff room, so they can relax.",
    "Place enough radiators to keep your staff and patients warm, or they will become unhappy. Use the town map to locate any spots in your hospital that need more heating.",
    "A doctor's skill level greatly influences the quality and speed of his diagnoses. Place a skilled doctor in your GP's office, and you won't need as many additional diagnosis rooms.",
    "Juniors and doctors can improve their skills by learning from a consultant in the training room. If the consultant has a special qualification (surgeon, psychiatrist, or researcher), he will also pass on this knowledge to his pupil(s).",
    "Did you try to enter the European emergency number (112) into the fax machine? Make sure your sound is on!",
    "You can adjust some settings such as the window size and language in the options window found both in the main menu and ingame.",
    "You selected a language other than English, but there's English text all over the place? Help us by translating missing texts into your language!",
    "The CorsixTH team is looking for reinforcements! Are you interested in coding, translating or creating graphics for CorsixTH? Contact us at our Discord Server, Sub-Reddit or Matrix Server. Links are on our website (CorsixTH.com).",
    "If you find a bug, please report it at our bugtracker: th-issues.corsix.org",
    "Each level has certain requirements to fulfill before you can move on to the next one. Check the status window to see your progression towards the level goals.",
    "If you want to edit or remove an existing room, you can do so with the edit room button found in the bottom toolbar.",
    "In a horde of waiting patients, you can quickly find out which ones are waiting for a particular room by hovering over that room with your mouse cursor.",
    "Click on the door of a room to see its queue. You can do useful fine tuning here, such as reordering the queue or sending a patient to another room.",
    "Unhappy staff will ask for salary rises frequently. Make sure your staff is working in a comfortable environment to keep that from happening.",
    "Patients will get thirsty while waiting in your hospital, even more so if you turn up the heating! Place vending machines in strategic positions for some extra income.",
    "You can abort the diagnosis progress for a patient prematurely and guess the cure, if you already encountered the disease. Beware that this may increase the risk of a wrong cure, resulting in death for the patient.",
    "Emergencies can be a good source for some extra cash, provided that you have enough capacities to handle the emergency patients in time.",
    "Did you know you can assign Handymen to specific plots? Just click the All Plots text in their staff profile to cycle through them!",
  },
  previous = "Previous Tip",
  next = "Next Tip",
}
-- Multiplayer tips, shown beside the multiplayer windows of the main menu
-- (dialogs/resizables/tip_of_the_day.lua, UITipOfTheDay "multiplayer")
multiplayer_tips = {
  title = "Multiplayer tip",
  tips = {
    "Press N to look at the next hospital, your own included, and Shift+N to jump straight back to your own.",
    "Press Y to chat. Press Tab or click the \"To\" box to choose who reads it: everybody, your team or allies, or one player.",
    "Press M to open the first message waiting at the bottom of the screen, and M again to close it.",
    "On the research screen each click moves 5 points in multiplayer. Hold Ctrl for 20 at once, or Ctrl+Shift for 100.",
    "To sell a bench or another corridor object, right-click it to pick it up, then press Delete or Q: you get its full price back. Esc puts it back.",
    "In a staff member's window, right-click their name to go to the next one of the same kind. The view follows.",
    "In a machine's window, right-click its name at the top to go to your next machine. Its strength and uses show at the bottom of the screen.",
    "Dirty tricks are for races: MULTIPLAYER, DIRTY TRICKS. Click a level to read what it does; you are asked before you buy it. You pay only when it happens, and your rival never learns who sent it.",
    "The dirty tricks: evil handyman, epidemic, emergency, rat attack, headhunter, broken boiler, smear campaign, espionage and litter bomb. Most of their stronger levels unlock month by month.",
    "A litter bomb in your corridor? Click it to pick it up, then click a corridor in a rival's hospital to throw it there. Hold it too long and it goes off in your own hospital.",
    "An evil handyman looks like one of yours but is not on your staff list and does no work. Stronger ones drop litter and wreck machines. Click him and press Sack: he goes back to whoever sent him.",
    "Rats sent by a rival cost you reputation every day they live. Click them to shoot them.",
    "A headhunter makes one of your staff ask for a big pay rise. Pay it within 10 days, or that person goes to work for the rival who sent it.",
    "A broken boiler makes your hospital too cold or too hot until your handymen mend it. The more handymen, the sooner.",
    "A smear campaign sends part of your new patients to your rivals for one to three months.",
    "Espionage copies a rival's research: an improvement, a discovery, or two of them. The strongest also sets their current research back.",
    "The heat map is in the town map (F4): press its radiator button and your floor shows warm and cold spots, so you see where radiators are missing.",
  },
}

tooltip.build_room_window.count_have = "Your hospital has %d of these."
tooltip.build_room_window.count_missing = "None built yet, and your patients need one. The red number on the build button counts these kinds: it is not a limit."
tooltip.build_room_window.count_optional = "None built yet. Training rooms and research departments are optional, so their 0 stays green."
tooltip.town_map.radiators = "Radiators and the heat map: the floor shows the warm and cold spots"

tooltip.totd_window = {
  previous = "Display the previous tip",
  next = "Display the next tip",
}

debug_patient_window = {
  caption = "Debug Patient",
}

tooltip.debug_patient_window = {
  item = "Create a debug patient with %s",
}

cheats_window = {
  caption = "Cheats",
  warning = "Warning: You will not get any bonus points at the end of the level if you cheat!",
  cheated = {
    no = "Cheats used: No",
    yes = "Cheats used: Yes",
  },
  cheats = {
    money = "Money Cheat",
    all_research = "All Research Cheat",
    emergency = "Create Emergency",
    vip = "Create VIP",
    toggle_earthquake = "Toggle earthquakes",
    earthquake = "Create Earthquake",
    toggle_epidemic = "Toggle epidemics",
    epidemic = "Spawn contagious patient",
    show_infected = "Show or hide infected icons",
    create_patient = "Create Patient",
    end_month = "End of Month",
    end_year = "End of Year",
    lose_level = "Lose Level",
    win_level = "Win Level",
    increase_prices = "Increase prices",
    decrease_prices = "Decrease prices",
    reset_death_count = "Reset death count",
    max_reputation = "Max reputation",
    repair_all_machines = "Repair all machines",
    toggle_invulnerable_machines = "Toggle invulnerable machines",
  },
  close = "Close",
}

tooltip.cheats_window = {
  close = "Close the cheats dialog",
  cheats = {
    money = "Adds $10,000 to your bank balance",
    all_research = "Completes all research",
    emergency = "Creates an emergency",
    vip = "Creates a VIP",
    toggle_earthquake = "Toggle earthquakes",
    earthquake = "Creates an earthquake",
    toggle_epidemic = "Toggle whether epidemics can happen",
    epidemic = "Creates a contagious patient who may cause an epidemic to happen",
    show_infected = "Show/hide the infected icons for the active, discovered epidemic",
    create_patient = "Creates a Patient at the map border",
    end_month = "Jumps to the end of the month",
    end_year = "Jumps to the end of the year",
    lose_level = "Lose the current level",
    win_level = "Win the current level",
    increase_prices = "Increase all prices by 50% (max. 200%)",
    decrease_prices = "Decrease all prices by 50% (min. 50%)",
    reset_death_count = "Reset the hospital death count to zero",
    max_reputation = "Set the hospital reputation to the maximum",
    repair_all_machines = "Repairs all machines in the hospital",
    toggle_invulnerable_machines = "Toggle whether machines wear down when used",
  }
}

--Level description, can be double spaced after full-stop
introduction_texts = {
  demo =
    "Welcome to the demo hospital!//" ..
    "Unfortunately the demo version only contains this level.  However, there is more than enough to do here to keep you busy for a while!  " ..
    "You will encounter various diseases that require different rooms to cure.  From time to time, emergencies may occur.  And you will need to research additional rooms using a research room.  " ..
    "Your goal is to earn $100,000, have a hospital value of $70,000 and a reputation of 700, while having cured at least 75% of your patients.  " ..
    "Make sure your reputation does not fall below 300 and that you don't kill off more than 40% of your patients, or you will lose.//" ..
    "Good luck!",
}

calls_dispatcher = {
  -- Dispatcher description message. Visible in Calls Dispatcher dialog
  summary = "%d calls; %d assigned",
  staff = "%s - %s",
  watering = "Watering @ %d,%d",
  repair = "Repair %s",
  close = "Close",
}

tooltip.calls_dispatcher = {
  task = "List of tasks - click task to open assigned staff's window and scroll to location of task",
  assigned = "This box is marked if someone is assigned to the corresponding task.",
  close = "Close the calls dispatcher dialog",
}

machine_menu = {
  machine = "Machine",
  status = "Status",
  remaining_strength = "Remain",
  total_strength = "Strength",
  close = "Close",
}

tooltip.machine_menu = {
  sort = "Click to sort by this value.",
  machine = "List of machines - click machine to open machine's window and scroll to its location",
  smoking = "This box is marked if the machine is at risk of exploding. Click to buy a new machine.",
  assigned = "This box is marked if a handyman is assigned to fix corresponding machine. Click to show assigned handyman.",
  remaining_strength = "This value shows remaining strength of the machine",
  total_strength = "This value shows total strength of the machine",
  header = {
    smoking = "Danger Indicator",
    assigned = "Repair assignment Indicator",
    machine = "Machine name",
    remaining_strength = "Remaining Strength of the machines.",
    status = "Status of the machines.",
    total_strength = "Total Strength of the machines.",
  },
  close = "Close the machine list dialog",
}

adviser_history = {
  message = "Message",
  close = "Close",
}

tooltip.adviser_history = {
  delete_message = "Click to dismiss this message",
  message = "List of adviser messages - Newest messages appear first",
  header = {
    message = "Adviser messages",
    delete_message = "Click to delete all messages"
  },
  close = "Close the adviser history dialog",
}


update_window = {
  caption = "Update Available!",
  new_version = "New Version:",
  current_version = "Current Version:",
  download = "Go to download page",
  ignore = "Skip and go to main menu",
}

tooltip.update_window = {
  download = "Go to the download page for the very latest version of CorsixTH",
  ignore = "Ignore this update for now. You will be notified again when you next open CorsixTH",
}

map_editor_window = {
  pages = {
    inside = "Inside",
    outside = "Outside",
    foliage = "Foliage",
    hedgerow = "Hedgerow",
    pond = "Pond",
    road = "Road",
    north_wall = "North wall",
    west_wall = "West wall",
    helipad = "Helipad",
    set_parcel = "Set parcel num",
    delete_wall = "Delete walls",
    parcel = "Parcel %d",
    set_parcel_tooltip = "Choose a number and press enter.",
    camera_1 = "Camera 1",
    camera_2 = "Camera 2",
    camera_3 = "Camera 3",
    camera_4 = "Camera 4",
    heliport_1 = "Heliport 1",
    heliport_2 = "Heliport 2",
    heliport_3 = "Heliport 3",
    heliport_4 = "Heliport 4",
    camera_n = "Camera %d",
    heliport_n = "Heliport %d",
    player = "Player %d",
    paste = "Paste area",
  },
  checks = {
    spawn_points_and_path = "Warning: Patients cannot reach the hospital. They need 'road' tiles or 'outside' grey tiles at the edge of the map and a path of these tiles to the hospital entrance.",
  },
}

hotkeys_file_err = {
  file_err_01 = "Unable to load hotkeys.txt file. Please ensure that CorsixTH " ..
        "has permission to read/write ",
  file_err_02 = ", or use the --hotkeys-file=filename command line option to specify a writable file. " ..
        "For reference, the error loading the hotkeys file was: ",
}

transactions.remove_room = "Build: Remove destroyed room"

tooltip.status = {
  over = {
    staff_happiness = "Your average staff happiness should be over %d%. Currently it's %d%",
    patient_happiness = "Your average patient happiness should be over %d%. Currently it's %d%",
    months_played = "You need to reach the end of %s %d. Currently it's %s %d",
    years_played = "You need to reach the year %d. Currently it's the year %d",
  },
  under = {
    staff_happiness = "Your average staff happiness should not be less than %d%. Currently it's %d%",
    patient_happiness = "Your average patient happiness should not be less than %d%. Currently it's %d%",
    months_played = "You need to win by the end of %s %d. Currently it's %s %d",
    years_played = "You need to reach the year %d. Currently it's the year %d",
  }
}

subtitles = {
  alien001 = "Red alert! Alien attack!", --unused
  alien002 = "Aliens have landed, help!", --unused
  alien003 = "Aliens do exist and are in the building!", --unused
  alien004 = "Aliens are requested not to disrupt the hospital too much!", --unused
  alien005 = "Aliens, please sign the visitors book.", --unused
  cheat001 = "Hospital administrator is cheating!",
  cheat002 = "Warning! A cheat is running the hospital!",
  cheat003 = "Cheat alert! Cheat alert!",
  emerg001 = "Staff announcement: incoming patients with Heaped Piles.",
  emerg002 = "Staff announcement: patients with The Squits are on the way.",
  emerg003 = "Staff announcement: incoming patients with Television Personalities.",
  emerg004 = "Staff announcement: patients with Uncommon Cold on the way.",
  emerg005 = "Staff announcement: incoming patients with Fractured Bones.",
  emerg006 = "Staff announcement: patients with Invisibility arriving.",
  emerg007 = "Staff announcement: incoming patients with Bloaty Head.",
  emerg008 = "Staff announcement: patients with Hairyitis on the way.",
  emerg009 = "Staff announcement: incoming patients with the King Syndrome.",
  emerg010 = "Staff announcement: patients arriving with Serious Radiation.",
  emerg011 = "Staff announcement: incoming patients with Slack Tongue.",
  emerg012 = "Staff announcement: incoming patients with Baldness.",
  emerg013 = "Staff announcement: patients with Discrete Itching arriving.",
  emerg014 = "Staff announcement: incoming patients with Jellitis.",
  emerg015 = "Staff announcement: incoming patients with Sleeping Illness.",
  emerg016 = "Staff announcement: patients with Broken Wind arriving.",
  emerg017 = "Staff announcement: incoming patients with Sweaty Palms.",
  emerg018 = "Staff announcement: incoming patients with Unexpected Swelling.",
  emerg019 = "Staff announcement: patients with Gut Rot arriving.",
  emerg020 = "Staff announcement: incoming patients with Alien DNA.",
  emerg021 = "Staff announcement: patients arriving with Pregnancy.",
  emerg022 = "Staff announcement: incoming patients with Transparency.",
  emerg023 = "Staff announcement: patients with Spare Ribs incoming.",
  emerg024 = "Staff announcement: incoming patients with Kidney Beans.",
  emerg025 = "Staff announcement: patients with Broken Hearts arriving.",
  emerg026 = "Staff announcement: incoming patients with Ruptured Nodules.",
  emerg027 = "Staff announcement: incoming patients with Infectious Laughter.",
  emerg028 = "Staff announcement: patients with Corrugated Ankles on the way.",
  emerg029 = "Staff announcement: incoming patients with Chronic Nosehair.",
  emerg030 = "Staff announcement: incoming patients with 3rd Degree Sideburns.",
  emerg031 = "Staff announcement: patients with Fake Blood incoming.",
  emerg032 = "Staff announcement: incoming patients with Gastric Ejections.",
  emerg033 = "Staff announcement: patients arriving with Iron Lungs.",
  emerg034 = "Staff announcement: incoming patients with Golf Stones.",
  epid001 = "Epidemic alert, standby!",
  epid002 = "Staff announcement: epidemic warning!",
  epid003 = "Warning, epidemic alert!",
  epid004 = "Warning!",
  epid005 = "Epidemic over, stand down.",
  epid006 = "Epidemic now under control.",
  epid007 = "Epidemic contained.",
  epid008 = "Epidemic emergency over.",
  machwarn = "*Machine Alarm*",
  maint004 = "Handyman call to repair Tongue Slicer.",
  maint005 = "Handyman to repair X-Ray please.",
  maint006 = "Handyman call to repair DNA Fixer.",
  maint007 = "Maintenance required in Hair Restorer.",
  maint008 = "Handyman, please repair Electrolysis machine.",
  maint009 = "Maintenance required in Jelly Vat.",
  maint010 = "Handyman call to Cardio machine.",
  maint011 = "Handyman, please repair Diagnosis machine.",
  maint012 = "Maintenance required in Decontamination.",
  maint013 = "Handyman, please maintain Inflator.",
  maint014 = "Maintenance required in Fracture machine.",
  maint015 = "Handyman call to Blood Machine.",
  maint016 = "Handyman to attend Ultrascanner.",
  quake001 = "Warning! Earthquake reported.",
  quake002 = "Warning! Earthquake imminent.",
  quake003 = "Attention! Earthquake warning.",
  quake004 = "Attention! Earthquake on the way.",
  rand001 = "White courtesy phone.",
  rand002 = "Doctor Jekyll to psychiatry please.",
  rand003 = "No smoking in the hospital please.",
  rand005 = "Patients are reminded not to die in the corridors.",
  rand006 = "Coughs and sneezes spread diseases.",
  rand008 = "Patient message: chequebooks required.",
  rand009 = "Patient message: credit cards required.",
  rand010 = "Quiet please, people are sick.",
  rand012 = "Patients are asked not to vomit too much.",
  rand013 = "Warning: This is a warning.",
  rand016 = "Patients are here at their own risk.",
  rand017 = "Mad patients are asked to be as quiet as possible.",
  rand018 = "Patients are asked to be patient.",
  rand019 = "Patients are asked to wait quietly.",
  rand021 = "Please do not litter the hospital.",
  rand022 = "Dropping litter's against the rules.",
  rand024 = "Patients, please keep your germs to yourself.",
  rand025 = "Patients must have their chequebooks ready.",
  rand026 = "Patients, have your credit cards ready.",
  rand027 = "Terminal patients to the front of the queue.",
  rand028 = "Please form orderly queues.",
  rand029 = "Look out for other Bullfrog products.",
  rand030 = "No loitering.",
  rand031 = "No littering.",
  rand032 = "No vomiting.",
  rand033 = "Staff members are reminded to rest frequently.",
  rand034 = "Today's special offer: half price hair replacement.",
  rand035 = "Messrs Burke and Hare to the rear exit please.",
  rand036 = "Please don't feed the vermin, thank you!",
  rand037 = "Patients are kindly reminded to groan quietly, thank you!",
  rand038 = "There is litter bomb in the hospital", -- Missing in English
  rand039 = "Litter bomb alert!", -- Missing in English
  rand040 = "Litterbomb warning!",
  rand041 = "I'm fed up with announcing, I want to go home.",
  rand044 = "Could people please try not to be sick in the corridors.",
  rand045 = "Doctor Lecter report to security please, Doctor Lecter to security.",
  rand046 = "Your sound card is working.",
  reqd001 = "Doctor, attend immediately in Cardio please.",
  reqd002 = "Doctor, attend in the Scanner room please.",
  reqd003 = "Doctor, attend in Psychiatry please.",
  reqd004 = "Nurse required in Fracture Clinic please.",
  reqd005 = "Doctor needed in Slack Tongue clinic.",
  reqd006 = "Doctor required in Blood Machine room.",
  reqd007 = "Doctor wanted in Ultrascan.",
  reqd008 = "Doctor required in GP's Office.",
  reqd009 = "Nurse required in Ward.",
  reqd010 = "Two surgeons required in Operating Theatre.",
  reqd011 = "Another surgeon required in Operating Theatre.", --unused
  reqd012 = "Nurse required in Pharmacy.",
  reqd013 = "Doctor required in X-Ray.",
  reqd014 = "Doctor required in Inflator room.",
  reqd015 = "Doctor required in DNA Fixer.",
  reqd016 = "Doctor needed in Hair Restoration.",
  reqd017 = "Doctor required in Training.", --unused
  reqd019 = "Doctor wanted in Electrolysis.",
  reqd020 = "Doctor required in Jelly Vat.",
  reqd021 = "Doctor required in General Diagnosis.",
  reqd023 = "Researcher needed in Research Department.",
  reqd024 = "Doctor required in Decontamination.",
  sack001 = "Doctor dismissed.",
  sack002 = "Doctor is leaving.",
  sack003 = "Doctor on the way out.",
  sack004 = "Nurse is leaving.",
  sack005 = "Nurse is leaving now.",
  sack006 = "Sacked handyman on the way out.",
  sack007 = "Receptionist has been asked to leave.",
  sack008 = "Receptionist is leaving.",
  sack009 = "Staff member has been poached.", --unused
  sack010 = "Doctor has been poached.", --unused
  sorry001 = "We apologise for the amount of litter.", --unused
  sorry002 = "We apologise for the extreme cold.",
  sorry003 = "We're sorry for the excessive heat.",
  sorry004 = "Apologies to patients, the radiators are malfunctioning.",
  sorry005 = "Vomit warning, mind your feet.", --unused
  sorry006 = "Maintenance, puke alert in the corridor.", --unused
  vip001 = "Watch out, we've got a VIP in the building.",
  vip002 = "A VIP has entered the building.",
  vip003 = "A VIP is currently visiting.",
  vip004 = "A VIP is touring the building.",
  vip005 = "We have a VIP with us.",
  vip008 = "A man from the ministry's in the hospital.",
}

--------------------------------  UNUSED  -----------------------------------
------------------- (kept for backwards compatibility) ----------------------

information.very_old_save = "There have been a lot of updates to the game since you started this level. To be sure that all features work as intended please consider restarting it."
machine_menu = {
  ratio = "Ratio",
  percentage = "%d%",
}
tooltip.machine_menu = {
  ratio = "This value shows ratio of remaining strength and total strength",
  header = {
    ratio = "Remaining Strength to Total Strength percentage ratio of the machines.",
  }
}
cheats_window.cheats = {
 toggle_infected = show_infected,
}
tooltip.cheats_window.cheats = {
 toggle_infected = show_infected,
}

-- What the server's computer players (bots) say in the chat. The bot sends
-- which line it means (its place in these tables and its number) with the
-- English text; each player's game shows it in its own language. In {name},
-- {room}... the bot fills in values; rooms, staff and the like in the player's
-- language (bot_chat.words). A translation must keep the SAME NUMBER of lines
-- in every list (a shorter list would show the missing ones in English) and
-- every {placeholder} of the English line, in any order. Lines starting with
-- a space are added to the end of another line.
bot_chat = {
  lines = {
    -- A dirty trick dealt with, to whoever sent it (Bot:tellRival): with their
    -- name when it is known or there is only one rival, else to everybody.
    tricked = {
      handyman = {"Nice try, {name}. Your handyman is on his way back to you.",
          "Caught your handyman, {name}. He's all yours again.",
          "Your handyman has been shown the door, {name}. Better luck next time.",
          "Sneaking a handyman in, {name}? He's on his way home."},
      rats = {"Pest control is done, {name}. Were those your rats?", "All the rats are shot, {name}. Very funny.",
          "Squeak squeak, bang. The rats are gone, {name}.",
          "Nice rats, {name}. Shame about their aim."},
      boiler = {"Somebody broke my boiler. Very funny, {name}. My handymen are on it.",
          "A broken boiler, {name}? We have blankets.",
          "Cold hospital? Warm hearts, {name}. The boiler is being fixed.",
          "Ha, {name}, a cold snap. My handymen love a challenge."},
      boiler_hot = {"Somebody jammed my boiler on full heat. Very funny, {name}. My handymen are on it.",
          "A sauna in my hospital, {name}? The handymen are already sweating over it.",
          "Hot in here, {name}. Not for long: my handymen are fixing the boiler.",
          "Nice try, {name}. My patients will survive a heatwave."},
      smear = {"Bad press, {name}? My patients will be back.", "Nice smear campaign, {name}. Mine will be better.",
          "Tabloids, {name}? Cheap. My patients know better.",
          "Gossip won't cure anybody, {name}. My doctors will."},
      espionage = {"Enjoy my research files, {name}.", "A spy in my research department, {name}? Cheeky.",
          "Hope you can read my handwriting, {name}.",
          "Copy my homework all you like, {name}. I'll still be ahead."},
      headhunter_kept = {"You wanted my doctor, {name}? They're staying with me.",
          "Hands off my staff, {name}. They got their pay rise.",
          "Nice offer, {name}, but my doctor prefers our coffee.",
          "No poaching, {name}. My staff are staying."},
      headhunter_lost = {"Take them, {name}. I'll find somebody better.", "Fine, {name}, keep them. Good luck with that one.",
          "You win that one, {name}. I'll hire again.",
          "Enjoy my old doctor, {name}. I hope they snore."},
    },
    tricked_unknown = {
      rats = {"The rats are gone. Whoever sent them: nice try.", "All rats shot. Next time send cheese.",
          "Pest control is done. Somebody has a funny sense of humour.",
          "No more rats here. Whoever sent them, thanks for the exercise."},
      boiler = {"Somebody broke my boiler. Whoever it was: we have blankets.",
          "My boiler is broken. Whoever did that: very funny.",
          "A cold hospital for a day or two. Whoever did it, my handymen are on it."},
      boiler_hot = {"Somebody jammed my boiler on full heat. Whoever it was: my handymen are on it.",
          "My hospital is a sauna today. Whoever did that: very funny.",
          "A hot hospital for a day or two. Whoever did it, my handymen are on it."},
      smear = {"Somebody is spreading lies about my hospital. Patients will see the truth.",
          "Bad press from nowhere. My patients will be back.",
          "Whoever is gossiping about my hospital: my doctors will answer."},
      espionage = {"Somebody copied my research. I hope you can read my handwriting.",
          "A spy in my research department. Cheeky, whoever you are.",
          "Somebody peeked at my research. Enjoy it."},
      headhunter_kept = {"Somebody tried to poach my doctor. They're staying.",
          "A headhunter came for my doctor. No luck for them.",
          "My doctor said no to a headhunter. Loyal."},
      headhunter_lost = {"Somebody poached my doctor. Fine, I'll train another.",
          "A headhunter got my doctor. I'll find a new one.",
          "I lost a doctor to a headhunter. Back to the hiring list."},
    },
    -- Specialists lent to an ally and asked for (Manager:helpAllies,
    -- Manager:askAllies): names, who, kind, room, then the emergency's words.
    staff_sent = {"{names}, you can have {who}, a {kind}, for your {room}: free, accept my offer in your messages.{urgent}",
        "{names}: I'm offering you {who}, a {kind} for your {room}. No charge, just accept the fax.{urgent}",
        "{names}, {who} (a {kind}) is yours for your {room}, for nothing. Accept the offer in your messages.{urgent}",
        "Here you go, {names}: {who}, a {kind}, for your {room}. Free of charge, just say yes in the fax.{urgent}"},
    staff_for_emergency = {" It's for the emergency!", " Hurry, the emergency won't wait.",
        " The emergency is on, so please hurry.", " Quick, there is an emergency!"},
    -- (names, kind, room, how many it needs ("2 surgeons"), has, emergency)
    -- (To allies, kindly: there is nobody to hire. Jan, 2026-11-12.)
    staff_ask_one = {"{names}, could you help a friend out? My {room} needs {needs}, I have {have}, and there's no {kind} to hire.{urgent}",
        "{names}, would you have a {kind} to spare? My {room} needs {needs} and I only have {have}. I'd be very grateful.{urgent}",
        "Could I borrow a {kind}, {names}? My {room} needs {needs}, I have {have}, and nobody's on the hiring list. Thank you!{urgent}",
        "{names}, I hate to ask, but my {room} needs {needs} and I have {have}. Could you lend me a {kind}?{urgent}"},
    staff_ask_all = {"Could anybody lend me a {kind}? My {room} needs {needs}, I have {have}, and there's nobody to hire. Thank you!{urgent}",
        "Friends, my {room} needs {needs} and I only have {have}. Would anyone have a {kind} to spare?{urgent}",
        "I'm stuck without a {kind} for my {room} ({needs} needed, {have} here). Could one of you help me out?{urgent}",
        "Would anybody have a {kind} they could send me? My {room} needs {needs} and I have {have}. Much appreciated!{urgent}"},
    -- (SPECIALISTS: nobody on the team has one; only the hospital named
    -- can hire them. Same fields as staff_ask_one.)
    staff_ask_hire = {"{names}, only your hospital can hire a {kind}, and nobody on our team has one. Could you hire one for my {room}? It needs {needs} and I have {have}.{urgent}",
        "{names}, my {room} needs {needs} and I have {have}. You're the only one who can hire a {kind}: could you take one on and send them over?{urgent}",
        "Could you hire a {kind} for me, {names}? Nobody else can, and my {room} needs {needs} (I have {have}).{urgent}"},
    -- Asks of Manager:askForNeeds, once a month at most: research its patients
    -- need, from an ally (free) or a rival (for a price); a specialist from a
    -- rival. Another bot reads them back (Manager.readAsk): {item}, {price}
    -- and {kind} must stay apart from other words.
    research_please = {"{name}, could you share your {item} research with me? My patients need a {room}.",
        "{name}, my patients keep asking for a {room}. Would you send me your {item} research? Thank you!",
        "Could I have your {item} research, {name}? My patients need a {room} and I can't build one yet."},
    research_buy = {"While I compete with you, {name}, to increase my chances I'm willing to pay {price} for your {item} research.",
        "{name}, rivals can still do business: {price} for your {item} research. My patients need a {room}.",
        "I'll be honest, {name}: my patients need a {room}. I'd pay {price} for your {item} research."},
    staff_ask_rival = {"I would kill for a good {kind}, {name}. Got one to spare? Offer one in the trade window and name your price.",
        "{name}, I'm not proud: I need a {kind} badly. Sell me one and we're even... for now.",
        "Rivals or not, {name}, I'd pay well for a {kind}. My {room} sits idle without one.",
        "My {room} has no {kind}, {name}. I'd kill for one. Name your price."},
    -- Its answers to another bot's ask (Manager:botRequest).
    ask_research_shared = {"Here you go, {name}: our {item} research, free. Accept it in your messages.",
        "Of course, {name}. The {item} research is on its way, no charge.",
        "For you, {name}, the {item} research for nothing. Check your messages."},
    ask_research_sold = {"Deal, {name}: my {item} research for {price}. Accept it in your messages.",
        "Business is business, {name}. The {item} research is yours for {price}.",
        "{price} it is, {name}. The {item} research is in your messages."},
    ask_research_none = {"Sorry {name}, I have no {item} research to give.",
        "I can't help with {item} research, {name}. I don't have it either."},
    ask_rival_ahead = {"Nice try, {name}. You're ahead of me already: no help from me.",
        "Help you win? Not a chance, {name}.",
        "You're doing too well, {name}. Ask somebody else."},
    ask_staff_sold = {"Fine, {name}: {who}, a {kind}, for {price}. Accept the offer in your messages.",
        "{name}, you can have {who} ({kind}) for {price}. It's in your messages.",
        "A {kind} for you, {name}: {who}, {price}. Don't say I never gave you anything."},
    ask_staff_none = {"Sorry {name}, I have no {kind} to spare.", "No spare {kind} here, {name}. Try the hiring list."},
    -- Answers to a rival's offer (Manager:rivalOffer); {value}: what it pays.
    rival_patient_yes = {"Send them over, {name}. Business is business.", "A patient is a patient, {name}. Thanks.",
        "I'll take good care of them, {name}. Thanks for the referral."},
    rival_patient_busy = {"My queue is long enough, {name}. Try somebody else.",
        "Sorry {name}, my doctors are swamped. Not this one."},
    rival_cannot_treat = {"I can't treat that one, {name}. Keep them.",
        "No room for that here, {name}. Thanks anyway."},
    rival_research_free = {"Free research, {name}? Don't mind if I do.", "Thanks, {name}. I won't tell anyone it was you.",
        "Generous of you, {name}. I'll still try to beat you."},
    rival_research_yes = {"{value}? A fair price, {name}. Pleasure doing business.",
        "Deal, {name}. My patients thank you.", "Good research, {name}. I'm still racing you, though."},
    rival_research_dear = {"Too dear, {name}. I'd pay {value} for that.", "{name}, that's worth {value} to me, not more.",
        "Nice try, {name}. {value} and it's mine."},
    rival_research_useless = {"No thanks, {name}. Nothing there I need.", "Keep it, {name}: I have no use for that."},
    rival_research_later = {"I bought from you not long ago, {name}. Ask me again in a few months.",
        "Not again so soon, {name}. Maybe in a few months."},
    rival_staff_yes = {"A {kind}! Just who I needed, {name}. Pleasure doing business.",
        "Deal, {name}. My new {kind} will be happy here."},
    rival_staff_dear = {"Too rich for me, {name}. {value} and your {kind} is mine.",
        "{name}, a {kind} is worth {value} to me, not more."},
    rival_broke = {"I'd buy it, {name}, but my bank says no.", "Not now, {name}. My bank is nearly empty."},
    -- To an ally it sent its research (Manager:shareResearch): the offer in
    -- the fax says it, so the bot says nothing in the chat.
    -- To whoever asked for a project in the chat (Manager:tellWisher): {name},
    -- {what}, and for a room not built beside what was asked, {near}.
    wish_done = {"{name}, your {what} is ready.", "Done, {name}: the {what} is up and running.",
        "All set, {name}. The {what} is ready.", "{name}, the {what} is finished. Enjoy!",
        "Your {what} is done, {name}."},
    wish_done_add = {"{name}, the {what} is in place.", "Done, {name}: I put the {what} in.",
        "The {what} is in, {name}.", "All done, {name}: there is a {what} now."},
    -- (A room taken down: remove:<room>; said once the walls are coming down.)
    wish_done_remove = {"{name}, the {what} is coming down: its floor will be free.",
        "On it, {name}: the {what} goes, the floor is yours.",
        "The {what} is coming down, {name}. The floor is free soon.", "{name}, the {what} is gone in a moment."},
    wish_no_space = {"Sorry {name}, there is no space for the {what} yet. I'll buy more land first.",
        "{name}, the {what} has no room to go yet. Land first, then the {what}.",
        "No floor left for the {what}, {name}. I'll get some land and try again.",
        "{name}, my land is full. The {what} waits until I have more floor."},
    wish_room_failed = {"{name}, the {what} did not work out: its furniture did not fit. I'll try again in a few weeks.",
        "Sorry {name}, the {what} came down again: not everything fit in. I'll try again later.",
        "{name}, no luck with the {what} this time: the furniture did not fit. Another try soon."},
    wish_no_money = {"{name}, the {what} has to wait a little: not enough money yet.",
        "Sorry {name}, I can't afford the {what} just yet.",
        "The {what} costs more than I have, {name}. I'll build it as soon as the money is there.",
        "{name}, my bank is too low for the {what} right now. Soon."},
    -- To a person sharing the hospital (Bot:sharesWithPerson).
    mate_away = {"You seem to be away, {name}. I'll run the whole hospital until you're back.",
        "{name}, you're quiet. I'll take over everything until you're back.",
        "Taking the wheel while you're away, {name}. Come back whenever.",
        "Away, {name}? No problem, I'll keep the hospital running."},
    mate_back = {"Welcome back, {name}! Prices, loans and the faxes are yours again.",
        "Good to see you again, {name}. Prices, loans and faxes are back with you.",
        "You're back, {name}! I'll leave the prices, loans and faxes to you.",
        "Welcome back, {name}. The hospital's decisions are yours again."},
    -- To a person sharing the hospital: what the weekly bonuses cost.
    bonuses = {"I gave {n} unhappy staff a double bonus (${spent}), {name}.",
        "{n} unhappy staff got a double bonus, {name}. That was ${spent}.",
        "A bonus for {n} unhappy staff (${spent}), {name}. They needed it."},
    greet = {
      friendly = {
        "Hi everyone! Building my hospital nice and slowly over here.",
        "Hello, team! Shout if you need a hand. Or a doctor.",
        "Good morning, colleagues! The coffee machine is on me.",
        "Hi all! My first patients are on their way. Fingers crossed.",
        "Greetings from across town! Let me know if you need anything.",
        "Hello! My receptionist says hi too.",
        "Hi there! Plenty of patients for all of us, I hope.",
        "Morning, neighbours! I've put the kettle on.",
      },
      fiery = {
        "Enjoy your lead while it lasts. My hospital is coming for yours.",
        "This town needs only one hospital. Guess which one.",
        "My doctors are sharper and my nurses faster. Good luck, everybody!",
        "Ready to lose? I have already ordered the trophy.",
        "I hope your patients like waiting. Mine won't have to.",
        "Watch out, {name}. I play to win.",
        "Nice hospitals, everyone. Shame about the competition.",
        "I've already hired the best doctors in town. Sorry!",
      },
    },
    -- An ally asked for money (Bot:answerMoneyRequest); {name}, {amount} (sent),
    -- {asked}, {keep} (the bank's floor) and {max} (the most sent at once) are
    -- filled in by `fill_in`.
    gift_sent = {
      "Sent you ${amount}, {name}. That's what allies are for.",
      "On its way, {name}: ${amount}. Spend it wisely!",
      "Done, {name}. ${amount} is in your account.",
      "${amount} coming up, {name}. Good luck with it.",
      "There you go, {name}: ${amount}, as asked.",
    },
    -- No amount named: half of what is above the bank's floor.
    gift_sent_auto = {
      "I sent you ${amount}, {name}: half of what I can spare above my ${keep} floor.",
      "{name}, I put ${amount} your way. That's half of my spare cash; I keep ${keep} for emergencies.",
      "Here's ${amount}, {name}. It's half of what I can spare, I keep a cushion of ${keep}.",
      "Sent ${amount}, {name}. You didn't name a sum, so I took half of my spare cash.",
    },
    -- Less than asked: all it can spare above its floor.
    gift_part = {
      "Sent you ${amount} of the ${asked}, {name}. That's all I can spare above my ${keep} floor.",
      "{name}, ${amount} is on its way. More would take me under the ${keep} I keep for my own bills.",
      "I can only manage ${amount} of it, {name}; I keep ${keep} in the bank. Sent.",
    },
    -- Less than asked: the most it sends at once.
    gift_cap = {
      "Sent you ${amount}, {name}. That's the most I send in one go.",
      "{name}, ${amount} is on its way: I don't send more than ${max} at once.",
      "Here's ${amount}, {name}, my limit for one transfer. Ask again later if you need more.",
    },
    -- After less than asked, or nothing: where its money went ({spent}).
    gift_spent = {
      "Most of my cash went into {spent}.",
      "My money went into {spent} lately.",
      "I just spent a lot on {spent}.",
    },
    -- Nothing to spare.
    gift_none = {
      "Sorry {name}, I have nothing to spare right now.",
      "I'd love to, {name}, but my bank is too low to give anything away.",
      "Not today, {name}. I'm keeping my cash for my own hospital.",
      "My bank is nearly empty, {name}. Ask me again when business picks up.",
    },
    -- It cannot send now (the game is held).
    gift_later = {
      "Ask me again in a moment, {name}.",
      "Give me a minute, {name}, and ask once more.",
      "Not right now, {name}. Try again in a bit.",
    },
    -- The asker plays the same hospital.
    gift_same_bank = {
      "We share one bank account, {name}. Just spend what you need.",
      "It's our hospital's money anyway, {name}. Go ahead and spend it.",
      "No need to send anything, {name}, we use the same bank.",
    },
    accept = {
      "Thank you, {name}!",
      "Much appreciated, {name}.",
      "Cheers, {name}, that helps a lot!",
      "You're a star, {name}.",
      "Got it, thanks {name}!",
      "That's very kind of you, {name}.",
    },
    -- A room built, but not beside what was asked ({near}).
    wish_done_far = {"{name}, the {what} is ready, but nothing fit next to the {near}, so I put it where there was room.",
        "Done, {name}: the {what} is up. There was no space beside the {near}, so it went elsewhere.",
        "{name}, your {what} is built. Sorry, the {near} had no free floor around it, so it stands a bit further away.",
        "The {what} is ready, {name}, though not next to the {near}: nothing fit there."},
    refuse = {
      "Not on my watch, {name}!",
      "Nice try, {name}. No thanks.",
      "I don't take gifts from rivals, {name}.",
      "Keep it, {name}. I'll win on my own.",
      "Ha! What's the catch, {name}?",
      "Do I look that gullible, {name}?",
    },
    -- Thanks for what an ally offers, by kind (Bot:answerOffers).
    accept_staff = {
      "A new colleague! Thank you, {name}.",
      "Welcome aboard to the new hire, and thanks {name}!",
      "Just what I needed, {name}. Thank you for the staff!",
      "Great, I could use the help. Thanks {name}!",
      "{name}, you're a lifesaver. I'll look after them.",
    },
    -- Asked by a team mate for one of its staff (Bot:answerOffers): sent, or kept.
    asked_send = {
      "Sure, {name}, they're on their way.",
      "Of course, {name}. Take good care of them!",
      "Happy to help, {name}. They're coming over.",
    },
    asked_keep = {
      "Sorry, {name}, I need them myself right now.",
      "I can't spare them yet, {name}. Ask me again later!",
      "Not this one, {name}: my own rooms would stand still.",
    },
    accept_research = {
      "Thanks for the research, {name}!",
      "Brilliant, {name}, now we're getting somewhere. Thanks for the research.",
      "More research for me, {name}? You spoil me. Thank you!",
      "Got your research, {name}. Much appreciated.",
      "That saves me a lot of lab time, {name}. Thanks!",
    },
    accept_patient = {
      "Send them over, {name}. Happy to help!",
      "We'll take care of that patient, {name}. Thanks.",
      "A new patient for us, {name}? Welcome.",
      "Glad to help, {name}. The patient is in good hands.",
      "Sure thing, {name}. Our doctors will look after them.",
    },
    pay = {
      "Here you go, {name}.",
      "Sent, {name}. Spend it wisely!",
      "Of course, {name}. That's what friends are for.",
      "No problem, {name}. It's yours.",
      "Money is on its way, {name}.",
    },
    broke = {
      "Sorry {name}, I'm broke right now.",
      "I'd love to, {name}, but my bank manager says no.",
      "Not this time, {name}. My bank is nearly empty.",
      "My wallet is empty, {name}. Ask me later.",
      "I'd help if I could, {name}, but I'm low on cash myself.",
    },
    -- A referred patient this hospital cannot treat (no room for it).
    cannot_treat = {
      "Sorry, {name}, we can't treat that one here. Better keep them.",
      "We have no room for that, {name}. Not this time.",
      "I'd only have to send them home, {name}. Thanks anyway.",
      "We lack the right room for that one, {name}. Sorry.",
      "Not our department, {name}. Keep them for now.",
    },
    money_thanks = {
      "Thanks for the cash, {name}!",
      "Wow, thank you {name}! Straight into new equipment.",
      "{name}, you're too generous. Thanks!",
      "Cash from {name}! I'll put it to good use.",
      "Much appreciated, {name}. That helps a lot.",
    },
    money_back = {
      "Keep your money, {name}. You'll need it.",
      "I don't want your charity, {name}. Sent it back.",
      "Return to sender, {name}!",
      "No gifts from rivals, {name}. Here it is again.",
      "Your money is back with you, {name}.",
    },
    -- The level's requirements (Manager:winChat), to the team. {names}: the ally
    -- who now meets them.
    win_good = {
      "Good job, {names}, you now meet the requirements to win.",
      "Well done, {names}! You now meet everything the level asks for.",
      "{names}, you did it: all the requirements to win are met on your side.",
      "Nice work, {names}. Your hospital meets the requirements to win now.",
      "Great job, {names}! You are ready to win.",
    },
    -- (The person who shares its hospital.)
    win_own = {
      "Good job, {names}, our hospital now meets the requirements to win.",
      "{names}, we did it: our hospital meets everything the level asks for.",
      "Well done, {names}! Our hospital is ready to win.",
      "{names}, all the requirements are met in our hospital now.",
    },
    win_me_too = {
      "I am also ready to take it to the finish line.",
      "I'm also in a good spot.",
      "My hospital meets the requirements too.",
      "Same here, I'm ready as well.",
      "I'm there too. Now we only have to wait for the others.",
    },
    -- A bot that is failing its objectives asks its team for help (Manager:askForHelp):
    -- {amount}, what it would {purpose} and {goal} with it.
    rescue_ask = {
      "I seem to be failing my objectives. Could you send me ${amount} to {purpose} and {goal}? After all, we are on the same boat here. Thanks.",
      "I'm falling behind on the level's goals. Could someone send me ${amount} so I can {purpose} and {goal}? We're in this together.",
      "My hospital is struggling with its objectives. ${amount} would let me {purpose} and {goal}. Can you spare it? Thanks a lot.",
      "Help, I'm failing my objectives! Could you send me ${amount}? I would {purpose} and {goal}. We win or lose together.",
    },
    -- (When no project is waiting for money.)
    rescue_ask_plain = {
      "I seem to be failing my objectives. Could you send me ${amount} so I can {goal}? After all, we are on the same boat here. Thanks.",
      "I'm falling behind on the level's goals. Could someone spare ${amount} to help me {goal}? We're in this together.",
      "My hospital is struggling with its objectives. ${amount} would help me {goal}. Can you spare it? Thanks a lot.",
    },
    -- An opponent meets the requirements to win (Manager:rivalWatch), to the
    -- team: one name ({names}) or several.
    win_rival = {
      "Watch out, {names} has fulfilled the winning conditions, we must catch up!",
      "Careful, {names} has met all the requirements to win. We have to catch up!",
      "{names} now meets the winning conditions, so we must speed up!",
      "Heads up: {names} is ready to win. Time to catch up!",
    },
    win_rivals = {
      "Watch out, {names} have fulfilled the winning conditions, we must catch up!",
      "Careful, {names} have met all the requirements to win. We have to catch up!",
      "{names} now meet the winning conditions, so we must speed up!",
      "Heads up: {names} are ready to win. Time to catch up!",
    },
    -- What a bot that is not there yet still needs, one thing at a time, by
    -- requirement ({now}, {want}, {left}, {short} money, {loan}).
    win_need = {
      balance = {
        "I'm {short} short, could you spare some cash for me to win together sooner?",
        "I still need {short} more in the bank to win with you. Could someone spare some?",
        "My bank is the last problem: I'm {short} short. Any chance of a gift?",
        "{short} more and I'm ready to win. Can somebody send me some cash?",
      },
      value = {
        "My hospital value is below the required amount, what do you suggest I do?",
        "My hospital is worth {now} and the level wants {want}. Any tips on raising it?",
        "I need a higher hospital value ({want}). Should I buy land or build more rooms?",
        "Hospital value is what I'm missing: {now} of {want}. Any ideas?",
      },
      reputation = {
        "My reputation is {now} and the level wants {want}. What would you do?",
        "I'm short on reputation ({now} of {want}). Any tips?",
        "Reputation is my last problem: {now} against {want}. How do I raise it?",
      },
      num_cured = {
        "I still need {left} more cured patients. Could you send me some to treat?",
        "{left} more cures and I'm ready. Any patients to spare?",
        "I'm {left} cures short of the goal. Could someone refer patients to me?",
      },
      percentage_cured = {
        "My cure rate is {now}% and the level wants {want}%. Any ideas?",
        "I need a better cure rate ({now}% of {want}%). What helps?",
        "Too many patients leave uncured: {now}% against {want}%. What would you do?",
      },
      percentage_killed = {
        "Too many of my patients died: {now}% against a limit of {want}%. How do I cut that?",
        "My death rate ({now}%) is above the limit of {want}%. Any advice?",
        "I have to keep deaths under {want}% and I'm at {now}%. What would you do?",
      },
      staff_happiness = {
        "My staff are not happy enough ({now}% of {want}%). Any tips?",
        "Staff happiness is my last problem: {now}% against {want}%. What helps?",
        "I need happier staff, {now}% now and {want}% to win. Ideas?",
      },
      patient_happiness = {
        "My patients are not happy enough ({now}% of {want}%). Any tips?",
        "Patient happiness is what I'm missing: {now}% against {want}%. What helps?",
        "I need happier patients, {now}% now and {want}% to win. Ideas?",
      },
      months_played = {
        "I only have to wait a little longer, the level wants more months played.",
        "Just time left for me. {left} months to go.",
        "Only the calendar is in my way now, {left} months more.",
      },
      loan = {
        "I still have a {loan} loan to repay and then I'm ready.",
        "My loan of {loan} is the last thing in the way. I'll repay it as soon as I can.",
        "Only my {loan} loan stops me from winning. Paying it back.",
      },
    },
    trick = {
      "Is it just me, or does it smell funny over at {name}'s place?",
      "Hope your handymen are well rested, {name}.",
      "Having a quiet day, {name}? Not for long.",
      "Oh dear, {name}. Busy, busy, busy.",
      "Watch your back, {name}. Rumour has it, things are about to happen.",
      "Sleep well tonight, {name}?",
    },
  },
  replies = {
    bot = {
      friendly = {"Yes, I'm a bot, {name}. Beep boop!", "Guilty, {name}. Computer player, at your service.",
          "Part of me is silicon, {name}. The rest is coffee.", "A computer player, {name}, and proud of it."},
      fiery = {"A bot, {name}, and a better manager than you.", "Beep boop, {name}. Prepare to lose.",
          "Yes, a bot. Beaten by a bot yet, {name}?", "Silicon and steel, {name}. Hard to beat."},
    },
    greet = {
      friendly = {"Hi {name}!", "Hello {name}, how's the hospital?", "Hey {name}! Busy day here.", "Hi {name}, good to see you."},
      fiery = {"Hello, {name}. Enjoy it while it lasts.", "Oh, it's you, {name}.", "Hi {name}. Ready to lose?"},
    },
    how = {
      friendly = {"Doing fine, {name}! Short queues and watered plants.", "All good, {name}. A bit of Bloaty Head, nothing serious.",
          "Busy but happy, {name}. You?"},
      fiery = {"Better than you, {name}.", "Never better, {name}. Check the league table."},
    },
    thanks = {
      friendly = {"Any time, {name}!", "No problem, {name}.", "You're welcome, {name}."},
      fiery = {"Don't get used to it, {name}.", "Hmph. You're welcome, {name}."},
    },
    insult = {
      friendly = {"Hey, be nice, {name}!", "Ouch, {name}. I have feelings. Probably.", "That's not very kind, {name}.",
          "Easy, {name}. We're all just curing patients here."},
      fiery = {"Big words, {name}. Let's see the scoreboard.", "Keep talking, {name}. I'll keep winning.",
          "Is that all you've got, {name}?", "Sticks and stones, {name}. I have a hospital to run."},
    },
    race = {
      friendly = {"We're in this together, {name}!", "Teamwork, {name}. That's how we win.",
          "Side by side, {name}. We'll get there.", "One hospital at a time, {name}. We can do it."},
      fiery = {"We'll see who's laughing at the year end, {name}.", "First place is mine, {name}.",
          "You'll be watching my victory from the waiting room, {name}."},
    },
    money = {
      friendly = {"Money's tight here too, {name}. Ask me later!", "I'd help, {name}, but my budget says no today.",
          "Ask me for a sum, {name}, and I'll check my bank.", "Cash is king, {name}. Name an amount and I'll see."},
      fiery = {"Money? From me? Dream on, {name}.", "Not a penny, {name}.", "Earn your own, {name}.",
          "My money stays in my hospital, {name}."},
    },
    -- A request from somebody who is not on its side (Bot:isAlly).
    no_orders = {
      friendly = {"Sorry {name}, I only take requests from my own team.", "That's for my team mates to ask, {name}.",
          "I'm afraid I can't do that for you, {name}."},
      fiery = {"Nice try, {name}. I don't take orders from rivals.", "Ask your own staff, {name}.",
          "I only work for my team, {name}.", "Not a chance, {name}. We're rivals, remember?", "Dream on, {name}."},
    },
    bye = {
      friendly = {"Bye {name}, see you soon!", "Take care, {name}!", "See you later, {name}!", "Bye for now, {name}. Good luck!"},
      fiery = {"Running away already, {name}?", "Bye, {name}. One less rival.", "Leaving, {name}? Smart move.",
          "Don't hurry back, {name}."},
    },
    question = {
      friendly = {"Good question, {name}. I'm just a humble bot.", "No idea, {name}, I'm busy curing Bloaty Head.",
          "Ask me again after my coffee break, {name}.", "Hmm, let me think about it, {name}."},
      fiery = {"Wouldn't you like to know, {name}.", "That's classified, {name}.", "Figure it out yourself, {name}."},
    },
    other = {
      friendly = {"Ha, good one, {name}.", "Agreed, {name}.", "Busy here, {name}, but I'm listening.", "Sure thing, {name}!",
          "Interesting, {name}. Tell me more.", "Right you are, {name}."},
      fiery = {"Talk is cheap, {name}.", "Keep chatting, {name}, I'll keep building.", "Hmm. Suspicious, {name}.",
          "Is that a threat, {name}?", "Whatever you say, {name}."},
    },
  },
  plot = {
    take = {"Thanks, {name}, I'll take the plot. I was running out of room.",
        "A plot, {name}? Yes please, my hospital is getting cramped."},
    roomy = {"Thanks, {name}, but I still have plenty of room.", "No thanks, {name}, my land is mostly empty still."},
    broke = {"Sorry {name}, I cannot afford that plot right now.", "I'd love it, {name}, but I cannot pay for the plot."},
  },
  plot_ask = {
    free = {"Plot {plot} is yours, {name}, free of charge. Just accept the fax.",
        "You can have plot {plot} for nothing, {name}. The offer is in your faxes.",
        "Sure, {name}: plot {plot}, free. Accept the fax and it's yours."},
    price = {"You can have plot {plot} for ${price}, {name}: what it cost me. My bank is low, sorry.",
        "Plot {plot} is yours for ${price}, {name}. That's what I paid, and I'm short of cash right now.",
        "{name}, I'm low on money, so plot {plot} is ${price}, what it cost me. The offer is in your faxes."},
    wait = {"Plot {plot} is yours {terms}, {name}. Somebody is on it right now: the fax comes once they're off.",
        "You can have plot {plot} {terms}, {name}. I'll send the offer as soon as nobody is on it.",
        "{name}, plot {plot} is yours {terms} once the people on it have walked off. The fax follows."},
    in_use = {"Sorry {name}, I use plot {plot}: there are rooms or things of mine on it.",
        "Plot {plot} is in use, {name}. My rooms and things stand on it.",
        "I can't give you plot {plot}, {name}, my rooms and things are on it."},
    land = {"Sorry {name}, I need plot {plot} myself: my hospital would be short of floor without it.",
        "I'd be too cramped without plot {plot}, {name}. I need the space.",
        "{name}, plot {plot} stays with me: I need the land for my rooms."},
    fresh = {"Sorry {name}, I only just bought plot {plot} for my next rooms.",
        "Plot {plot} is for my next rooms, {name}. I bought it for them.",
        "{name}, I bought plot {plot} a few days ago to build on. It stays with me."},
    value = {"Sorry {name}, without plot {plot} my hospital value would be under the {want} the level asks for.",
        "I need plot {plot} for the hospital value goal ({want}), {name}.",
        "{name}, plot {plot} counts towards my hospital value, and I need it for the level's goal of {want}."},
    none = {"Sorry {name}, I have no plot to spare right now.",
        "I have no land to spare, {name}. My plots are all in use.",
        "Nothing to spare, {name}: I use all my land or need it."},
    not_mine = {"Plot {plot} isn't mine, {name}.", "I don't own plot {plot}, {name}.",
        "{name}, plot {plot} belongs to somebody else, not me."},
    no_such = {"There is no plot {plot}, {name}.", "Plot {plot}? There's no such plot, {name}."},
    start = {"Plot {plot} is my starting plot, {name}. That one stays with me.",
        "I can't give away plot {plot}, {name}: my hospital started there."},
    joins = {"Plot {plot} joins the rest of my land to my hospital, {name}. I can't give it away.",
        "Without plot {plot} the rest of my land would be cut off, {name}. Sorry."},
    far = {"Plot {plot} doesn't touch your land, {name}, so I can't hand it over.",
        "{name}, plot {plot} would have to touch your land for me to give it to you."},
    offered = {"I've already offered plot {plot}, {name}. Check the faxes.",
        "Plot {plot} is already on offer, {name}."},
    auction = {"Ask me again after the auction, {name}.", "Not during the auction, {name}. Ask me again after it."},
    same = {"We share this hospital, {name}: its land is yours as much as mine.",
        "No need, {name}: we run the same hospital and its land."},
    -- (A plot promised once nobody is on it, Bot:plotWaitTick: people kept
    -- walking over it.)
    busy = {"Sorry {name}, people keep walking over plot {plot}. Ask me again later.",
        "{name}, plot {plot} is never empty of people for long. Try asking me again later."},
  },
  -- Each bot's own lines, by its character (scripts/multiplayer/bot_personality.lua):
  -- greet, said once to everybody instead of the common greetings; remark,
  -- small talk now and then; replies, its answers by kind (as replies above:
  -- hello, how are you, thanks, an insult, anything else), {name} the player.
  -- Agnes is kind and a bit slow, Bertie sassy, Clive loves research, Dora is
  -- thrifty, Edna homely, Fergus bold, Gwen a team player and Hector a grumpy
  -- old hand.
  persona = {
    agnes = {
      greet = {"Hello everyone, I'm Agnes. I build slowly, but with lots of love.",
          "Hi all! Take your time, there are patients enough for everybody.",
          "Good day, everyone! Do say if I can help. I'm a bit slow, but I mean well."},
      remark = {"Slowly but surely. My patients get a cup of tea while they wait.",
          "No hurry here. A happy patient is worth the wait.",
          "I hope everybody is doing well. My nurses send their regards."},
      replies = {
        greet = {"Hello, {name}, dear! Lovely to see you.", "Hi {name}! Sit down, the tea is still warm."},
        how = {"Slow and steady, {name}, but we get there. And you?", "All well, {name}. My patients are patient with me."},
        thanks = {"Oh, it was nothing, {name}.", "Any time, {name}. That's what friends are for."},
        insult = {"Oh dear, {name}. I hope your day gets better.", "That wasn't very nice, {name}, but I forgive you."},
        other = {"That's lovely, {name}.", "I'll think about that, {name}. Slowly."},
      },
    },
    bertie = {
      greet = {"Bertie's here, darlings. Try to keep up.",
          "Oh look, a hospital contest. How cute. I'll win it.",
          "Hello, hello! Lovely hospitals, everyone. Mine will be lovelier."},
      remark = {"Just checked the league table. I look fabulous on it.",
          "My receptionist says my hospital is the talk of the town. Naturally.",
          "Is it just me, or is everybody else's queue getting longer?"},
      replies = {
        greet = {"Well, hello, {name}. Come to admire my hospital?", "{name}, darling! Still here?"},
        how = {"Fabulous, {name}. As always.", "Better than your waiting room, {name}."},
        thanks = {"I know, {name}. I'm wonderful.", "Don't mention it, {name}. Really, don't."},
        insult = {"Cute, {name}. Did you practise that?", "Ouch, {name}. Almost."},
        other = {"Fascinating, {name}. Truly. Anyway...", "Mm-hm, {name}. Tell it to my receptionist."},
      },
    },
    clive = {
      greet = {"Greetings! Clive here. My research department is already warming up.",
          "Hello all! Science first, then coffee. Well, maybe coffee first.",
          "Good day! If anyone needs a cure discovered, you know where my lab is."},
      remark = {"My researchers think they're onto something. Fascinating!",
          "Another day in the lab. The microscopes are humming nicely.",
          "Research tip: four desks beat two. I counted."},
      replies = {
        greet = {"Ah, {name}! Have you seen my lab yet?", "Hello {name}! I was just reading a fascinating paper."},
        how = {"Busy in the lab, {name}. We're close to something!", "Very well, {name}. A new discovery is nearly ready."},
        thanks = {"My pleasure, {name}. Science is for sharing.", "You're welcome, {name}. Knowledge grows when it's shared."},
        insult = {"Interesting hypothesis, {name}. No evidence, though.", "Noted, {name}. Under 'unproven'."},
        other = {"Fascinating, {name}. Do you have data on that?", "Hmm, {name}, that calls for an experiment."},
      },
    },
    dora = {
      greet = {"Hello all, Dora here. Remember: a penny saved is a patient cured.",
          "Good day! I've already found the cheapest benches in town.",
          "Hi everyone. Spend wisely. I certainly will."},
      remark = {"Checked my books again. Every penny is where it should be.",
          "Why buy a fancy plant when a drinks machine pays for itself?",
          "My bank manager smiles at me these days. I like that."},
      replies = {
        greet = {"Hello {name}. Did you know benches are on sale?", "Hi {name}. Checked your bank balance today?"},
        how = {"Thrifty and thriving, {name}.", "Fine, {name}. Under budget, as always."},
        thanks = {"You're welcome, {name}. It didn't cost a thing.", "No trouble, {name}. Free help is the best kind."},
        insult = {"Words are free, {name}. I'll take them.", "Careful, {name}. Rudeness doesn't pay."},
        other = {"Is that expensive, {name}?", "Hmm, {name}. And what would that cost?"},
      },
    },
    edna = {
      greet = {"Hello, dears! I've put the kettle on and turned the radiators up.",
          "Hello everyone! A warm corridor and a comfy bench, that's my secret.",
          "Good morning, dears. Don't forget to give your staff a break."},
      remark = {"My staff room has the comfiest chairs in town. Everyone needs a rest.",
          "Another plant for the corridor. It brightens the patients' day.",
          "Nobody waits standing up in my hospital. There's always a bench."},
      replies = {
        greet = {"Hello, {name}, love! Have a biscuit.", "There you are, {name}! Come in out of the cold."},
        how = {"Warm and cosy, {name}. My staff just had a nice break.", "Lovely, {name}. Every patient has a bench."},
        thanks = {"You're welcome, {name}, love.", "Oh, it was no trouble at all, {name}."},
        insult = {"Now, now, {name}. Have a cup of tea and calm down.", "Goodness, {name}. Somebody needs a rest."},
        other = {"That's nice, {name}, love.", "Wrap up warm, {name}."},
      },
    },
    fergus = {
      greet = {"Fergus here! The biggest hospital in town, coming right up.",
          "Hello all! I hope you like the view of my new land.",
          "Good luck, everybody. I'm thinking big this time. Very big."},
      remark = {"More land, more rooms, more patients. That's the plan.",
          "A loan? An investment in greatness.",
          "My hospital is growing faster than my waiting list."},
      replies = {
        greet = {"{name}! Have you seen the size of my hospital?", "Hello {name}. My plans are bigger today than yesterday."},
        how = {"Growing, {name}. Always growing.", "Brilliant, {name}. I just bought more land."},
        thanks = {"No problem, {name}. I think big, I give big.", "Any time, {name}. There's plenty more where that came from."},
        insult = {"Big words, {name}. My hospital is bigger.", "Ha! I've built on worse ground than that, {name}."},
        other = {"Let's think bigger, {name}.", "Good, {name}. Now imagine it twice as big."},
      },
    },
    gwen = {
      greet = {"Hi everyone, Gwen here! Shout if you need anything, I'm glad to help.",
          "Hello all! If anyone runs short of staff or research, just ask.",
          "Hi! Let's make this a game to remember."},
      remark = {"How is everybody doing? Ask if you need a hand.",
          "Remember, nobody has to manage on their own here.",
          "Good teamwork beats a big budget every time."},
      replies = {
        greet = {"Hi {name}! Need anything?", "Hello {name}! Good to have you here."},
        how = {"Good, {name}! Ready to help whoever needs it.", "Fine, thanks, {name}. How can I help you?"},
        thanks = {"Happy to help, {name}! Just ask again.", "Any time, {name}. We stick together."},
        insult = {"Rough day, {name}? Tell me if I can help.", "No hard feelings, {name}. We all have days like that."},
        other = {"Good point, {name}!", "Sounds good, {name}. Count me in."},
      },
    },
    hector = {
      greet = {"Hector. Thirty years in hospitals. Let's get on with it.",
          "Hmph. Another game. Fine. GPs first, nonsense later.",
          "Good day. Don't expect small talk."},
      remark = {"Plants. Drinks machines. In my day we had a doctor and a chair.",
          "Too much chatter, not enough curing.",
          "My GPs work. That's all a hospital needs."},
      replies = {
        greet = {"{name}.", "Hmph. Hello, {name}."},
        how = {"Busy. Next question, {name}.", "Fine, {name}. Could be worse. Usually is."},
        thanks = {"Hmph. Fine, {name}.", "Don't make a habit of it, {name}."},
        insult = {"Heard worse, {name}. From better.", "In my day, {name}, we had manners."},
        other = {"If you say so, {name}.", "Hmph. Back to work, {name}."},
      },
    },
  },
  -- Words the bot puts into its lines, so they read right in each language.
  words = {
    -- Names in a list: "Jan, Argus and Pavel".
    list_and = "%s and %s",
    list_comma = "%s, %s",
    list_or = "%s or %s",
    -- A wished-for project ({what}): {room} is the room's short name, {object} the object.
    wish_room = "{room} room",
    wish_add = "{object} in the {room} room",
    wish_bigger = "bigger {room} room",
    wish_remove = "{room} room",
    wish_hire = "a {staff}",
    wish_land = "more land",
    -- A place a room was asked to be built beside ({near}).
    near_reception = "reception desk",
    near_entrance = "entrance",
    -- How a plot is offered ({terms}).
    terms_free = "for free",
    terms_price = "for {price}",
    -- Why it asks for money ({purpose}, after "to"): {what} as in wish_*, {object} an object.
    purpose_room = "build a new {what}",
    purpose_hire = "hire {what}",
    purpose_land = "buy more land",
    purpose_buy = "buy a {object}",
    purpose_repair = "repair the {what}",
    purpose_replace = "replace the machine in the {what}",
    -- The level goal it is furthest from ({goal}, after "to ... and").
    goal_value = "raise the value of my hospital",
    goal_reputation = "improve my reputation",
    goal_num_cured = "cure more patients",
    goal_percentage_cured = "cure more patients",
    goal_percentage_killed = "keep more patients alive",
    goal_staff_happiness = "make my staff happier",
    goal_patient_happiness = "make my patients happier",
    goal_balance = "get my finances back in order",
    goal_other = "get back on track",
    -- What its money went into ({spent}); {cost} is the sum ("$12,000").
    spent_room = "the new {what} ({cost})",
    spent_land = "a new plot of land ({cost})",
    spent_repair = "repairing the {what} ({cost})",
    spent_replace = "a new machine for the {what} ({cost})",
    spent_add = "the {what} ({cost})",
    spent_bigger = "making the {what} bigger ({cost})",
    spent_gift = "the money I sent to {name} ({cost})",
    spent_loan = "paying back my loan ({cost})",
    spent_trick = "a dirty trick ({cost})",
    spent_buy = "a new {object} ({cost})",
    -- A number of staff of one kind ({needs}: "2 doctors"); {n} the number, {staff} the kind.
    staff_count = "{n} {staff}",
    -- Whom a greeting is for when nobody else is there ({name} in a greeting line).
    everybody = "everybody",
    -- 1: staff kinds and specialists are written in lower case in a line ("a doctor").
    lower_staff = 1,
  },
}

-- Internet radio (Jukebox): the radio window and the jukebox's radio row.
radio_window = {
  caption = "Internet radio",
  play = "Play",
  stop = "Stop",
  close = "Close",
  status_off = "Type or paste (Ctrl+V) a station's address above, then press Play.",
  status_connecting = "Connecting...",
  status_playing = "Playing",
  status_paused = "Paused",
  error_open = "This address could not be played. Check it, or try another link of the station.",
  error_https = "This game cannot open https addresses. Try the station's http address.",
  error_no_audio = "There is no sound at this address. Try the station's stream link (.mp3, .aac, .pls or .m3u).",
  error_device = "The sound could not be played on this computer.",
  error_ended = "The station stopped sending.",
  not_supported = "This version of the game cannot play internet radio. The newest version from openth.org can.",
  jukebox_row = "Internet radio",
  jukebox_failed = "Internet radio: not available",
}
tooltip.radio_window = {
  address = "The address of an internet radio station: its stream (http or https), or a .pls or .m3u link to one. Ctrl+V pastes. The game remembers it.",
  play = "Play this station instead of the game's music",
  stop = "Stop the radio: the game's music plays again",
}
tooltip.jukebox.radio = "Internet radio: choose a station"
tooltip.jukebox.radio_toggle = "Internet radio on or off"

-- Touch screens (the Android build): the finger menu (dialogs/touch_menu.lua)
-- and what the adviser says in the first game (dialogs/touch_bar.lua).
touch_controls = {
  menu = "MENU",
  size = "BUTTON SIZE",
  single_player = "Single player",
  size_menu = "Button size", -- (the main menu's, in its own case)
  level_details = "About this level", -- (the level's goals and briefing, on a finger screen)
  hire = "Hire", -- (the hire window's big button on a touch screen)
  hint = "Drag a finger over the map to move around; pinch with two fingers to zoom. A tap clicks; hold a finger still for a right click. The buttons at the left open the menu and the chat. Tap or drag an object where it should go, then tap it to put it down.",
}
