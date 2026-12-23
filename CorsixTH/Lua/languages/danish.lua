--[[
Copyright (c) 2010 Robin Madsen (RobseRob)
Copyright (c) 2010-2011 Ole Frandsen (Froksen)
Copyright (c) 2011 Rene Bergfort (Kleeze)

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
SOFTWARE.

-------------------------------------------------------------------------------
   READ BEFORE DOING ANY CHANGES
-------------------------------------------------------------------------------

This danish translation is based apon the Norwegian file by Erlend Mongstad. I have changed it
so that is match the formatting of the norwegian file. Danish translations is done by the danish team.
Mostly Robin Madsen (RobseRob) or by Ole Frandsen (Froksen). Please read Mongstads description
of how the formatting is done.

Since the norwegian/DANISH language isn't in the original Theme Hospital game, this
file is split in two sections (A and B). The first section contains all the new
language strings, made by the Corsix-TH team, and the second section contains
the override translation of all the original english strings.

FORMATTING AND NORWEGIAN/DANISH LETTERS
This file contains UTF-8 text. Make sure your editor is set to UTF-8. For the
norwegian/danish letters ø and Ø, you must use the old-style ö and Ö instead. That is
because the letters ø and Ø is not included in the original ingame-font.



-------------------------------------------------------------------------------
    Table of Contents
-------------------------------------------------------------------------------

 -- SECTION A - NEW STRINGS

   1. Global settings
   2. Faxes
   3. Objects
   4. Menu
   5. Adviser
   6. Dynamic info
   7. Tooltip
   8. Cheats
   9. Dispatcher
 -- SECTION B - OLD STRINGS (OVERRIDE)

   Huge section with all original strings, translated from english.



-----------------------------------------------------------------------------]]
-- Translator warning:
-- Theme Hospital's original bitmap fonts have a limited character set, and
-- some letters are missing; supported characters are case-sensitive.
-- Unsupported characters appear as "?" in game. See the supported characters:
-- https://github.com/CorsixTH/CorsixTH/wiki/Localization
-- Translators may use plain-character substitutions (for example, "e" for an
-- accented "e").
-- If substitutions are unsuitable, change Font("cp437") to Font("unicode")
-- to use the Unicode font instead. You may translate this note into this
-- file's language if that would help other translators.


-------------------------------------------------------------------------------
--   SECTION A - NEW STRINGS
-------------------------------------------------------------------------------

-- 1. Global settings (do not edit!)
Font("cp437")
Language("Dansk", "Danish", "da", "dk")
Inherit("english")
IsArabicNumerals(true)

date_format = {
  daymonth = "%1% %2:months%",
}

-- 2. Faxes
fax = {
  choices = {
    return_to_main_menu = "Tilbage til hovedmenuen",
    accept_new_level = "Gå videre til næste bane",
    decline_new_level = "Spil videre lidt endnu",
  },
}

letter = {
  dear_player = "Kære %s",
  custom_level_completed = "Godt arbejde! Du har opfyldt alle mål på denne speicalbane!",
  return_to_main_menu = "Vil du gå tilbage til hovedmenuen eller fortsætte med at spille?",
}


install = {
  title = "--------------------------------- CorsixTH Installation ---------------------------------",
  th_directory = "CorsixTH kræver en original installation af Theme Hospital for at fungere. Angiv placeringen af spillet her.",
  exit = "Afslut",
}

-- 3. Objects
object = {
  litter               = "Skrald",
}

tooltip.fax.close = "Luk dette vindue uden at fjerne beskeden"
tooltip.message.button = "Venstreklik for at læse faxen"
tooltip.message.button_dismiss = "Venstreklik for at åbne faxen.Höjreklik for at ignorere den"

-- 4. Menu
menu_options = {
  lock_windows = "  LÅS VINDUER  ",
  edge_scrolling = "  KANTSCROLLING  ",
  settings = "  INDSTILLINGER  ",
}

menu_options_game_speed.pause   = "  PAUSE  "

-- The demo does not contain this string
menu_file.restart = "  START FORFRA  "

menu_debug = {
  jump_to_level               = "  Gå til bane  ",
  transparent_walls           = "  (%1%) Gennemsigtige VæGE  ",
  limit_camera                = "  BEGRæNS KAMERAET  ",
  disable_salary_raise        = "  STOP LÖNFORHÖJELSER  ",
  make_debug_fax              = "  LAV FEJLFINDINGS FAX  ",
  make_debug_patient          = "  LAV FEJLFINDINGS PATIENT  ",
  spawn_patient               = "  GENERER TILFæLDIG PATIENT  ",
  make_adviser_talk           = "  FÄ RÄDGIVEREN TIL AT SNAKKE  ",
  show_watch                  = "  VIS URET ",
  create_emergency            = "  LAV ET AKUTTILFæLDE  ",
  place_objects               = "  PLACER OBJEKTER  ",
  cheats                      = "  (%1%) SNYD  ",
  lua_console                 = "  (%1%) LUA KONSOL  ",
  calls_dispatcher            = "  KALD På AFSENDER  ",
  dump_strings                = "  (%1%) DUMP TEKT  ",
  dump_gamelog                = "  (%1%) DUMP SPILLOG  ",
  map_overlay                 = "  KORTOVERSIGT  ",
  sprite_viewer               = "  SPRITE VISER  ",
}

menu_debug_overlay = {
  none                        = "  INTET  ",
  flags                       = "  FLAG  ",
  positions                   = "  KORDINATER  ",
  heat                        = "  TEMPERATUR  ",
  byte_0_1                    = "  BYTE 0 & 1  ",
  byte_floor                  = "  BYTE GULV  ",
  byte_n_wall                 = "  BYTE N VÆG  ",
  byte_w_wall                 = "  BYTE W VÆG  ",
  byte_5                      = "  BYTE 5  ",
  byte_6                      = "  BYTE 6  ",
  byte_7                      = "  BYTE 7  ",
  parcel                      = "  TOMT  ",
}

-- 5. Adviser
adviser = {
  room_forbidden_non_reachable_parts = "Hvis du placerede rummet her, ville det resultere i, at dele af dit hospital ikke ville være tilgængelige.",

  cheats = {
    th_cheat = "Tillykke, du har nu muligheden for at snyde",
    crazy_on_cheat = "åh nej! Alle lægerne er blevet sköre!",
    crazy_off_cheat = "Puha... Alle lægerne er blevet normale igen.",
    roujin_on_cheat = "Roujin's udfordring er blevet aktiveret! Held og lykke...",
    roujin_off_cheat = "Roujin's udfordring deaktivateret.",
    hairyitis_cheat = "Skaldethed snydekoden er aktivateret!",
    hairyitis_off_cheat = "Skaldethed snydekoden deaktivateret.",
    bloaty_cheat = "Opsvulmet hoved snydekoden deaktivateret.!",
    bloaty_off_cheat = "Opsvulmet hoved snydekoden deaktivateret.",
  },
}


-- 6. Dynamic info
dynamic_info.patient.actions.no_gp_available = "Venter på du bygger en lægekonsultation"
dynamic_info.staff.actions.heading_for = "På vej til %s"
dynamic_info.staff.actions.fired = "Fyret"

-- 7. Tooltip
tooltip.research_policy.no_research = "Der forskes ikke på nuværrende tidspunkt i dette område"
tooltip.research_policy.research_progress = "Fremskidtet mod den næste opdagelse indenfor dette område: %1%/%2%"
tooltip.objects.litter = "Skrald: Smidt af dine patienter, da de ikke kunne finde en skraldespand"
-- Misc
misc.not_yet_implemented = "(ikke implanteret endnu)"
misc.no_heliport = "Enten er der ikke blevet opdaget nogle sygdomme endnu, ellers er der ingen helikopterplads på denne bane."

-- Main menu
main_menu = {
  new_game = "Nyt spil",
  custom_level = "Specialbane",
  load_game = "Indlæs spil",
  options = "Indstillinger",
  exit = "Afslut",
}

tooltip.main_menu = {
  new_game = "Start et nyt spil fra begyndelsen",
  custom_level = "Lav dit eget sygehus på en specialbane",
  load_game = "Indlæs et gemt spil",
  options = "Juster dine indstillinger",
  exit = "Er du sikker på, at du ikke vil spille mere?",
}

load_game_window = {
  caption = "Indlæs spil",
}

tooltip.load_game_window = {
  load_game = "Indlæs spil %s",
  load_game_number = "Indlæs spil %d",
  load_autosave = "Indlæs autogem",
}

custom_game_window = {
  caption = "Specialbane",
}

tooltip.custom_game_window = {
  start_game_with_name = "Indlæs banen %s",
}
save_game_window = {
  caption = "Gem spil",
  new_save_game = "Nyt gemt spil",
}

tooltip.save_game_window = {
  save_game = "Overskriv gemmet %s",
  new_save_game = "Skriv navnet for det nye gem",
}

menu_list_window = {
  back = "Tilbage",
}

tooltip.menu_list_window = {
  back = "Luk dette vindue",
}

options_window = {
  browse = "Gennemse",
  new_th_directory = "Her kan du specificere en ny installationsmappe for Theme Hospital. Så snart du har gjort det vil spillet genstarte.",
  back = "Tilbage",
}
graphics_window = {
  fullscreen = "Fuldskærm",
  width = "Bredde",
  height = "Höjde",
  cancel = "Annullér",
}

tooltip.options_window = {
  language = "Vælg %s som sprog",
  browse = "Gennemse et andet sted for installation af Theme Hospital. %1%",
  back = "Luk indstillingsvinduet",
}
tooltip.graphics_window = {
  fullscreen_button = "Klik for at skifte imellem fuldskærmsvisning",
  width = "Indtast den önskede skærmbrede",
  height = "Indtast den önskede skærmhöjde",
}

new_game_window = {
  easy = "Praktikant (Let)",
  medium = "Læge (Mellem)",
  hard = "Konsulent (Svær)",
  tutorial = "Oplæring",
  cancel = "Annuller",
}

tooltip.new_game_window = {
  easy = "Hvis du ikke har erfaring med simulationsspil, er dette niveau det rette",
  medium = "Hvis du er usikker på hvad du skal vælge, er dette niveau en mellemting",
  hard = "Hvis du er sikker på dine evner og önsker udfordring, bör du vælge denne.",
  tutorial = "Hvis du önsker lidt hjælp til at komme godt igang, skal du mærkere denne boks.",
  cancel = "Hmm... Var det ikke meningen, at du ville starte et nyt spil?!",
}

lua_console = {
  execute_code = "Kör",
  close = "Luk",
}

tooltip.lua_console = {
  textbox = "Skriv den Lua-kode du vil köre her",
  execute_code = "Kör koden",
  close = "Luk konsollen",
}

errors = {
dialog_missing_graphics = "Undskyld, men demo datafilerne har ikke en tekst.",
  save_prefix = "Fejl under gem af spil: ",
  load_prefix = "Fejl under indlæsning af spil: ",
  map_file_missing = "Kunne ikke finde kort filen %s for denne bane!",
  minimum_screen_size = "Indtast en oplösning på mindst %dx%d.",
   maximum_screen_size = "Indtast en oplösning på maksimalt 3000x2000.",
  unavailable_screen_size = "Skærmoplösningen du valgte er ikke tilgængelig i fuldskærmsvisning.",
}

confirmation = {
  needs_restart = "Hvis du vil benytte disse indstillinger, så kræver det en genstart af CorsixTH. Spil, som ikke er gemt, vil gå tabt. Er du sikker på, at du vil bruge disse indstillinger?",
  abort_edit_room = "Du er ved at opbygge eller ændre et lokale. Hvis alle obligatoriske genstande er placeret, kan du gemme lokalet. Hvis ikke, skal du slette rummet. Fortsætte?",
  restart = "Er du sikker på at du vil pröve på ny?",
}
confirmation.restart_level = "Er du sikker på at du vil begynde forfra?"

information = {
  custom_game = "Velkommen til CorsixTH. Hav det sjovt med denne specialbane!",
  cannot_restart = "Beklageligvis er denne specialbane lavet för genstartfuntionen blev implanteret.",
level_lost = {
    "Öv! Du gennemförte ikke banen. Bedre held næste gang!",
    "Derfor tabte du:",
    reputation = "Dit omdömme var under %d.",
    balance = "Din bankbalance var under %d.",
    percentage_killed = "Du har dræbt mere end %d procent af patienterne.",
  },
  }
tooltip.information = {
  close = "Luk informationsvinduet",
}

totd_window = {
  tips = {
    "I ethvert hospital er det nödvendigt at have en reception og en lægekonsultation for at komme i gang. Herefter er det, alt efter hvilke patienter der ankommer til dit hospital, op til dig at bygge de nödvendige rum - et apotek er dog altid godt at have.",
    "Maskiner, som for eksempel pumperum, har brug for vedligeholdelse. Ansæt en pedel eller to til at vedligeholde dine maskiner, ellers kan du risikere, at dine ansatte eller patienter kommer til skade.",
    "Med tiden bliver dine ansatte trætte. Husk at bygge et personalerum, så de kan slappe af.",
    "Placer radiatorer så dine patienter og ansatte kan holde varmen, ellers bliver de sure. Brug oversigtskortet til at lokalisere områder i dit hospital, som bör være varmere.",
    "En læges kvalifikationsniveau betyder meget for hastigheden og kvaliteten af hans diagnosticering. Hvis du placerer en meget kvalificeret læge i en lægekonsultation, behöver du ikke så mange yderligere diagnoserum.",
    --Juniors and doctors can improve their skills by learning from a consultant in the training room. If the consultant has a special qualification (surgeon, psychiatrist or researcher), he will also pass on this knowledge to his pupil(s).
    "Praktikanter og læger kan forbedre deres kvalifikationer ved at blive undervist af en konsulent i et undervisningslokale. Hvis konsulenten har specielle kvalifikationer (kirurg, psykiater eller forsker), vil han også give disse kvalifikationer videre til sine elever.",
   -- "Did you try to enter the European emergency number (112) into the fax machine? Make sure your sound is on!",
    "Har du prövet at indtaste det europæriske alarmnummer (1-1-2) på faxmaskinen? Husk at have lyd slået til!",
    --"You can adjust some settings such as the resolution and language in the options window found both in the main menu and ingame.",
    "Du kan ændre nogle indstillinger, såsom skærmoplösning og sprog, i indstillingsvinduet som findes både i hovedmenuen og inde i spillet.",
    --"You selected a language other than English, but there's English text all over the place? Help us by translating missing texts into your language!",
    "Du har valgt et andet sprog end engelsk, men der er alligevel engelsk over det hele? Hjælp os med at oversætte teksten til dit sprog.",
    --"The CorsixTH team is looking for reinforcements! Are you interested in coding, translating or creating graphics for CorsixTH? Contact us at our Forum, Mailing List or IRC Channel (corsix-th at freenode).",
    "Holdet bag CorsixTH er altid på udkig efter forskærkninger! Er du interesseret i kodning, oversættelse eller at lave grafik til CorsixTH? Så kontakt os på vores forum, mailingliste eller IRC kanalen (corsix-th på freenode).",
    --"If you find a bug, please report it at our bugtracker: th-issues.corsix.org",
    "Hvis du finder en fejl kan du rapportere den til os på vores bugtracker: th-issues.corsix.org",
    --"Each level has certain requirements to fulfill before you can move on to the next one. Check the status window to see your progression towards the level goals.",
    "På hver bane er der forskellige betingelser, som skal være opfyldt för du kan gå videre til den næste bane. Hold öje med statusvinduet for at se, hvor tæt du på at opfylde banens mål.",
    --"If you want to edit or remove an existing room, you can do so with the edit room button found in the bottom toolbar.",
    "Hvis du vil ændre eller fjerne eksisterende lokaler, kan du göre det ved at trykke på rediger lokale knappen som findes i væktöjslinjen i bunden af skærmen.",
   -- "In a horde of waiting patients, you can quickly find out which ones are waiting for a particular room by hovering over that room with your mouse cursor.",
    "I en gruppe af ventende patienter kan du hurtigt finde ud af, hvilke der er i kö til et specifikt rum, ved at bevæge musen over rummet.",
    --"Click on the door of a room to see its queue. You can do useful fine tuning here, such as reordering the queue or sending a patient to another room.",
    "Klik på dören til et rum for at se dens kö. Her kan du lave brugbar tilpasning, som for eksempel sortere i köen eller sende patienter til et andet rum.",
    --"Unhappy staff will ask for salary rises frequently. Make sure your staff is working in a comfortable environment to keep that from happening.",
    "Utilfredse medarbejdere vil oftere bede om lönforhöjelse. Husk at lave et komfortablet arbejdsmiljö for at holde dem tilfredse.",
    --"Patients will get thirsty while waiting in your hospital, even more so if you turn up the heating! Place vending machines in strategic positions for some extra income.",
    "Patienter bliver törstige mens de venter på, specielt hvis der er meget varmt på dit hospital! Placer drikkeautomater på strategiske steder for lidt ekstra indkomst.",
    --"You can abort the diagnosis progress for a patient prematurely and guess the cure, if you already encountered the disease. Beware that this may increase the risk of a wrong cure, resulting in death for the patient.",
    "Du kan afbryde en patients diagnoseproces för tid og gætte på en kur, hvis du allerede har opdaget denne sygdom tidligere. Men pas på! Det kan betyde en forhöjet risiko for fejldiagnosticering, som kan medföre patientens död.",
   -- "Emergencies can be a good source for some extra cash, provided that you have enough capacities to handle the emergency patients in time.",
  "Akuttilfælde kan være en god mulighed for at tjene lidt ekstra penge, så længe du har kapaciteten til at håndtere patienter fra akuttilfældet inden tiden löber ud.",
    },
  previous = "Forrige tip",
  next = "Næste tip",
}

tooltip.totd_window = {
  previous = "Vis det forrige tip",
  next = "Vis det næste tip",
}

    tooltip.cheats_window = {
  close = "Lukker dialogen",
  cheats = {
    money = "Overförer 10.000 til din bankkonto.",
    all_research = "Du har forsket alt.",
    emergency = "Skaber et akkuttilfælde.",
    create_patient = "Skaber en patient ved udkanten af kortet.",
    end_month = "Går til slutningen af måneden.",
    end_year = "Går til slutningen af året",
    lose_level = "Du taber banen.",
    win_level = "Du vinder banen.",
  },
 }

-- Cheats
  cheats_window = {
  caption = "Snyd",
  warning = "Advarsel: Det vil ikke være muligt at få bonuspoint ved slutningen af banen hvis du snyder!",
  cheated = {
    no = "Brugt snyd: Nej",
    yes = "Brugt snyd: Ja",
  },
  cheats = {
    money = "Snyd med penge",
    all_research = "Alt er forsket",
    emergency = "Skab et akkuttilfælde",
    create_patient = "Lav en patient",
    end_month = "Afslut måneden",
    end_year = "Afslut året",
    lose_level = "Tab runden",
    win_level = "Vind runden",
  },
  close = "Luk",
}

-- dispatcher
    calls_dispatcher = {
  -- Dispatcher description message. Visible in Calls Dispatcher dialog
  summary = "%d kalder; %d tildelt",
  staff = "%s - %s",
  watering = "Vander @ %d,%d",
  repair = "Reparerer %s",
  close = "Luk",
}


-------------------------------------------------------------------------------
--   SECTION B - OLD STRINGS (OVERRIDE)
-------------------------------------------------------------------------------

-- Staff class
-- each of these corresponds to a sprite
staff_class = {
  nurse                 = "Sygeplejerske",
  doctor                = "Læge",
  handyman              = "Pedel",
  receptionist          = "Receptionist",
  surgeon               = "Kirurg",
}

-- Staff titles
-- these are titles used e.g. in the dynamic info bar
staff_class = {
  nurse                 = "Sygeplejerske",
  doctor                = "Læge",
  handyman              = "Pedel",
  receptionist          = "Receptionist",
  surgeon               = "Kirurg",
  -- S[1][6] unused
}

staff_title = {
  receptionist          = "Receptionist",
  general               = "Generel", -- unused?
  nurse                 = "Sygeplejerske",
  junior                = "Praktikant",
  doctor                = "Læge",
  surgeon               = "Kirurg",
  psychiatrist          = "Psykiater",
  consultant            = "Konsulent",
  researcher            = "Forsker",
}

-- Pay rises
pay_rise = {
  definite_quit = "Jeg er ligeglad med, hvad du tilbyder mig. Jeg er træt af det her sted!",
  regular = {
    "Jeg er helt udkört. Jeg har brug for hvile og en lönforhöjelse på  %d, ellers skal du nok ikke forvente at se mere til mig.", -- %d (rise)
    "Jeg er så træt. Jeg har brug for hvile og en lönforhöjelse på %d, altså en lön på %d ialt. Gör det nu, din tyran!", -- %d (rise) %d (new total)
    "Helt ærligt. Jeg arbejder som en hund på dit hospital! Giv mig en bonus på %d så bliver jeg på dit hospital.", -- %d (rise)
    "Jeg er pissesur. Jeg kræver en lönforhöjelse på %d, altså en lön på %d ialt, ellers så er jeg den der er skredet.", -- %d (rise) %d (new total)
    "Mine forældre fortalte mig, at medicinalindustrien betalte godt. Så giv mig en lönforhöjelse på %d ellers bliver jeg videospilsproducent.", -- %d (rise)
    "Jeg gider ikke mere. Betal mig en ordenlig lön. En lönforhöjelse på %d skulle klare det.", -- %d (rise)
  },
  poached = "Jeg er blevet tilbudt %d af %s. Med mindre du betaler mig det samme er jeg skredet.", -- %d (new total) %s (competitor)
}

-------------------- Her til er kigget igennem // Froksen
-- Staff descriptions
staff_descriptions = {
  good = {
    [1] = "Altid glad og en flittig medarbejder. ",
    [2] = "Meget pligtopfyldende. Meget omsorgsfuld. ",
    [3] = "Er meget alsidig. ",
    [4] = "Er venlig og altid i godt humör. ",
    [5] = "Ekstremt udholdende. Löber en tur hver dag. ",
    [6] = "Utrolig höflig og er godt opdraget. ",
    [7] = "Utrolig dygtig og talentfuld. ",
    [8] = "Er meget opsat på at vise, hvem han er. ",
    [9] = "Er en perfektionist som aldrig giver op. ",
    [10] = "Hjælper altid patienter med et smil. ",
    [11] = "Charmerende, höflig og hjælpsom. ",
    [12] = "Er motiveret og dedikeret. ",
    [13] = "Stille af natur, men arbejder meget. ",
    [14] = "Loyal og venlig. ",
    [15] = "Eftertænksom og er altid til at stole på i akutte tilfælde. ",
  },
  misc = {
    [1] = "Spiller golf. ",
    [2] = "Dykker efter muslinger. ",
    [3] = "Laver is-skulpturer. ",
    [4] = "Drikker vin. ",
    [5] = "Körer rally. ",
    [6] = "Strikker i fritiden ",
    [7] = "Samler på frimærker. ",
    [8] = "Elsker at hoppe ned fra scener til publikums begejstring. ",
    [9] = "Elsker at surfe. ",
    [10] = "Elsker at undervise elever.",
    [11] = "Brænder selv sin whisky. ",
    [12] = "Gör-det-selv ekspert. ",
    [13] = "Elsker franske kunstfilm. ",
    [14] = "Spiller meget Theme Park. ",
    [15] = "Har stort körekort. ",
    [16] = "Deltager i motorcykelræs. ",
    [17] = "Spiller klassisk violin og cello. ",
    [18] = "Entusiastisk tog-förer. ",
    [19] = "Hundeelsker. ",
    [20] = "Hörer meget radio. ",
    [21] = "Bader ofte. ",
    [22] = "Instruktör i bambusfletning. ",
    [23] = "Laver figurer af gröntsager. ",
    [24] = "Deltids minerydder. ",
    [25] = "Quizvært. ",
    [26] = "Samler på splinter fra 2.Verdenskrig. ",
    [27] = "Elsker at indrette. ",
    [28] = "Danser til rave og hip-hop musik. ",
    [29] = "Dræber insekter med deodorantspray. ",
    [30] = "Buher af dårlige komikere. ",
    [31] = "Stillet op til sygehusrådet. ",
    [32] = "Gartner med en hemmelig opskrift. ",
    [33] = "Smugler uægte malerier. ",
    [34] = "Vokalist i et rock'n'roll-band. ",
    [35] = "Elsker at se fjernsyn i dagtimerne. ",
    [36] = "Fisker efter örret. ",
    [37] = "Lurer på turister på museum. ",
  },
  bad = {
    [1] = "Langsom og anmasende. ",
    [2] = "Træt og meget lidt motiveret. ",
    [3] = "Dårlig trænet og ubrugelig. ",
    [4] = "Dum i arbejde. Er en reserve. ",
    [5] = "Lav udholdenhed. Har en dårlig attitude. ",
    [6] = "Meget döv. Lugter af kål. ",
    [7] = "Er ligeglad med jobbet. Tager meget lidt ansvar. ",
    [8] = "Lider af koncentrationsbesvær og bliver let distraheret. ",
    [9] = "Stresset og laver mange fejl. ",
    [10] = "Let at provokere. Sidder meget på en stol. ",
    [11] = "Uforsigtig og uheldig. ",
    [12] = "Utroværdig og ubeslutsom. ",
    [13] = "Dumdristig og laver meget lidt. ",
    [14] = "Snu, udspekuleret og bagtaler andre. ",
    [15] = "Arrogant og er en karl-smart. ",
  },
}

-- Staff list
staff_list = {
  -- S[24][1] unused
  -- S[24][2] -- I have no idea what this is. Me neiter, seems like a early stupid way of doing the text overlay?
  morale       = "MORAL",
  tiredness    = "FRISKHED",
  skill        = "KVALIFIKATION",
  total_wages  = "TOTAL LÖN",
}

-- Objects
object = {
  -- S[2][ 1] unused
  desk                  = "Skrivebord",
  cabinet               = "Arkivskab",
  door                  = "Dör",
  bench                 = "Bænk",
  table1                = "Bord", -- unused object
  chair                 = "Stol",
  drinks_machine        = "Sodavandsautomat",
  bed                   = "Seng",
  inflator              = "Inflator",
  pool_table            = "Billiardbord",
  reception_desk        = "Receptionsbord",
  table2                = "Bord", -- unused object & duplicate
  cardio                = "Löbebånd",
  scanner               = "Skanner",
  console               = "Konsol",
  screen                = "Skærm",
  litter_bomb           = "Affaldsbombe",
  couch                 = "Lænestol",
  sofa                  = "Sofa",
  crash_trolley         = "Lægebord",
  tv                    = "Fjernsyn",
  ultrascanner          = "Ultraskanner",
  dna_fixer             = "DNA Fixer",
  cast_remover          = "Gibsfjerner",
  hair_restorer         = "Hårgenskaber",
  slicer                = "Tungeskærer",
  x_ray                 = "Röntgen",
  radiation_shield      = "Radioaktivitetsskjold",
  x_ray_viewer          = "Röntgenviser",
  operating_table       = "Operationsbord",
  lamp                  = "Lampe", -- unused object
  toilet_sink           = "Vask",
  op_sink1              = "Operationsvask",
  op_sink2              = "Operationsvask",
  surgeon_screen        = "Operationsskærm",
  lecture_chair         = "Undervisningsstol",
  projector             = "Projektor",
  bed2                  = "Seng", -- unused duplicate
  pharmacy_cabinet      = "Medicinskab",
  computer              = "Computer",
  atom_analyser         = "Atomanalyser",
  blood_machine         = "Blodmaskine",
  fire_extinguisher     = "Brandslukker",
  radiator              = "Radiator",
  plant                 = "Plante",
  electrolyser          = "Elektrolyser",
  jelly_moulder         = "Gelé former",
  gates_of_hell         = "Helvedes gab",
  bed3                  = "Seng", -- unused duplicate
  bin                   = "Skraldespand",
  toilet                = "Toilet",
  swing_door1           = "Svingdör",
  swing_door2           = "Svingdör",
  shower                = "Bruser",
  auto_autopsy          = "Auto obduktion",
  bookcase              = "Bogreol",
  video_game            = "videospil",
  entrance_left         = "Indgang venstre",
  entrance_right        = "Indgang höjre",
  skeleton              = "Skelet",
  comfortable_chair     = "Komfortabel stol",
}

-- Place objects window
place_objects_window = {
  drag_blueprint                = "Træk skitsen ud indtil du er tilfreds med rummets störrelse.",
  place_door                    = "Vælg dörens placering.",
  place_windows                 = "Placer de vinduer du har lyst til, klik derefter på godkend.",
  place_objects                 = "Placer genstandene indtil du er tilfreds, klik derefter på godkend.",
  confirm_or_buy_objects        = "Godkend rummet, köb flere genstande, eller flyt allerede placerede genstande.",
  pick_up_object                = "Klik på genstanden der skal samles op, eller vælg en anden i menuen.",
  place_objects_in_corridor     = "Placer genstanden i et gangareal.",
}

-- Competitor names
-- No need to translate!! //froksen

-- Months
months = {
  "Jan",
  "Feb",
  "Mar",
  "Apr",
  "Maj",
  "Jun",
  "Jul",
  "Aug",
  "Sep",
  "Okt",
  "Nov",
  "Dec",
}

-- Graphs
graphs = {
  money_in   = "Indtægter",
  money_out  = "Udgifter",
  wages      = "Lönninger",
  balance    = "Saldo",
  visitors   = "Besögene",
  cures      = "Helbredte",
  deaths     = "Döde",
  reputation = "Omdömme",

  time_spans = {
    "1 år",
    "12 år",
    "48 år",
  }
}

-- Transactions
transactions = {
  --null               = S[8][ 1], -- not needed
  wages                = "Lönninger",
  hire_staff           = "Ansat",
  buy_object           = "Köbt genstand",
  build_room           = "Bygget rum",
  cure                 = "Helbredt",
  buy_land             = "Köbt grund",
  treat_colon          = "Behandlet:",
  final_treat_colon    = "Endelige behandling:",
  cure_colon           = "Helbredt:",
  deposit              = "Behandlings indsættelse",
  advance_colon        = "Forskud",
  research             = "Forskningsomkostninger",
  drinks               = "Indtægt: Drikkevarer",
  jukebox              = "Indtægt: Jukebox", -- unused
  cheat                = "Snydepenge",
  heating              = "Varmeregning",
  insurance_colon      = "Forsikring:",
  bank_loan            = "Banklån",
  loan_repayment       = "Lån tilbagebetalning",
  loan_interest        = "Renter på lån",
  research_bonus       = "Forskningsbonus",
  drug_cost            = "Medicinomkostninger",
  overdraft            = "Renter på kredit",
  severance            = "Böde",
  general_bonus        = "Generel bonus",
  sell_object          = "Solgt genstand",
  personal_bonus       = "Personlig bonus",
  emergency_bonus      = "Akuttilfælde bonus",
  vaccination          = "Vaccinering",
  epidemy_coverup_fine = "Epidemiböde for forsög på mörklægning",
  compensation         = "Kompensation",
  vip_award            = "VIP belönning",
  epidemy_fine         = "Epidemiböde",
  eoy_bonus_penalty    = "Årsafslutning - straf",
  eoy_trophy_bonus     = "Årsafslutning - trofæbonus",
  machine_replacement  = "Udskiftning af maskine",
}


-- Level names
-- No need to translate these // froksen


-- Town map
town_map = {
  -- S[13][ 1] -- unused
  chat         = "Oversigtskort",
  for_sale     = "Til salg",
  not_for_sale = "Ikke til salg",
  number       = "Grundnummer",
  owner        = "Grundejer",
  area         = "Grundområde",
  price        = "Grundpris",
}

-- Rooms short
-- NB: includes some special "rooms"
-- reception, destroyed room and "corridor objects"
rooms_short = {
  -- S[14][1] -- unused
  -- S[14][3] -- unused
  reception         = "Reception",
  destroyed         = "Ödelagt",
  corridor_objects  = "Korridorgenstande",

  gps_office        = "Lægekonsultation",
  psychiatric       = "Psykiatri",
  ward              = "Sengeafsnit",
  operating_theatre = "Operationsstue",
  pharmacy          = "Apotek",
  cardiogram        = "Kardiogram",
  scanner           = "Skanner",
  ultrascan         = "Ultraskanner",
  blood_machine     = "Blodmaskine",
  x_ray             = "Röntgen",
  inflation         = "Pumperum",
  dna_fixer         = "DNA Fixer",
  hair_restoration  = "Hårgenskaber",
  tongue_clinic     = "Tungeklinik",
  fracture_clinic   = "Knoglebrudsklinik",
  training_room     = "Undervisningsrum",
  electrolysis      = "Elektrolyse",
  jelly_vat         = "Geléröret", -- Hmm. Donno if this is translateable
  staffroom         = "Personalerum",
  -- rehabilitation = S[14][24], -- unused, i laughed when i saw this though.. They didn't however get so stupid and include this in the game :P
  general_diag      = "General diagnose",
  research_room     = "Forskningsrum",
  toilets           = "Toiletter",
  decontamination   = "Dekontaminering",
}

rooms_long = {
  -- S[53][1] -- unused
  general           = "Generelt", -- unused?
  emergency         = "Akuttilfælde",
  corridors         = "Korridorer",

  gps_office        = "Lægekonsultationen",
  psychiatric       = "Psykiateren",
  ward              = "Sengeafsnittet",
  operating_theatre = "Operationsstuen",
  pharmacy          = "Apotektet",
  cardiogram        = "Kardiogrammet",
  scanner           = "Skannerrum",
  ultrascan         = "Ultraskannerrum",
  blood_machine     = "Blodmaskinerum",
  x_ray             = "Röntgen",
  inflation         = "Pumperum",
  dna_fixer         = "DNA Fixer",
  hair_restoration  = "Hårgenskaber",
  tongue_clinic     = "Tungeklinik",
  fracture_clinic   = "Konglebrudklinik",
  training_room     = "Undervisningsrum",
  electrolysis      = "Elektolyseklinik",
  jelly_vat         = "Geléröret", -- Same as rooms short version
  staffroom         = "Personalerum",
  -- rehabilitation = S[53][24], -- unused
  general_diag      = "General diagnose",
  research_room     = "Forskningsrum",
  toilets           = "Toiletter",
  decontamination   = "Dekontaminering",
}

room_descriptions = {
  ultrascan = {
    [1] = "Ultraskanner//",
    [2] = "Ultraskanneren er toppen af poppen indenfor diagnoseudstyr. Den koster spidsen af en jetjager, men pengne er godt givet ud hvis du vil være i stand til at stille meget sikre diagnoser på dit hospital.//",
    [3] = "Ultraskanneren betjenes af en læge. Den kræver også vedligeholdelse. ",
  },
  gp = {
    [1] = "Lægekonsultation//",
    [2] = "Dette er det helt fundementale diagonseredskab på dit hospital. Nye patienter sendes hertil först for at finde ud af, hvad de fejler. Hvis der ikke straks kan stilles en diagnose, sendes patienten videre til andre diagnoserum. Du skal sandsynligvis med tiden bruge flere lægekonsultationer for at undgå lange köer. Jo större rummet er og jo flere genstande du placerer i rummet, des bedre arbejder lægen. Dette gælder for alle rum.//",
    [3] = "Alle typer læger kan arbejde i lægekonsultationen. ",
  },
  fracture_clinic = {
    [1] = "Knoglebrudsklinik//",
    [2] = "Patienter som har fået knoglebrud behandles her. Gipsfjerneren bruger en kraftig industrilaser til at skære gibsen væk, og forårsager kun ganske lidt smerte hos patienten.//",
    [3] = "En sygeplejerske står får betjeningen af maskinen, som også kræver vedligeholdelse af en pedel. ",
  },
  tv_room = {
    [1] = "TV RUM IKKE BRUGT",
  },
  inflation = {
    [1] = "Pumperum//",
    [2] = "Patienter som har et humoristisk, men dog smertefuldt, ballonhoved, behandles i pumperummet. Her stikkes der hul på hovedet så trykket forsvinder. Herefter pumper lægen hovedet op til normalstörrelse.//",
    [3] = "Pumperummet kan kun betjenes af læger. Regelmæssig vedligeholdelse er også vigtig. ",
  },
  jelly_vat = {
    [1] = "Geléröret//",
    [2] = "Patienter, som lider af denne forfærdelige sygdom, må slingre den lange vej til Geleröret. I röret bliver de helbredt på en måde, som stadig ikke fuldt ud kan forklares af lægevidenskaben.//",
    [3] = "Geleröret kræver en læge. Det kræver også vedligeholdelse fra af en pedel.",
  },
  scanner = {
    [1] = "Skanner//",
    [2] = "Patienter bliver præcist diagnosticeret ved brug af denne sofistikerede skanner. De skal efterfölgende se en læge i lægekonsultationen, som skal se på resultatet af skanningen og stille den endelige diagnose.//",
    [3] = "Skanneren betjenes af en læge. Den kræver vedligeholdelse af en pedel. ",
  },
  blood_machine = {
    [1] = "Blodmaskine//",
    [2] = "Blodmaskinen undersöger patientens blodceller for at finde ud af, hvad de fejler.//",
    [3] = "Blodmaskinen betjenes af en læge. Den kræver også vedligeholdelse af en pedel. ",
  },
  pharmacy = {
    [1] = "Apotek//",
    [2] = "Patienter, som er blevet diagnosticeret med en sygdom som kan kureres med medicin, sendes til apoteket. Efterhånden som flere og flere sygdomme som kan kureres med medicin opdages, kommer flere og flere patienter til apoteket. Det kan være en god idé at bygge flere apoteker når dit hospital vokser.//",
    [3] = "En sygeplejerske står for udleveringen af medicin i apoteket. ",
  },
  cardiogram = {
    [1] = "Kardio//",
    [2] = "Patienter forsöges diagnosticeret her för de sendes tilbage til lægekonsultationen for at finde en kur.//",
    [3] = "Kardioen betjenes af en læge. Den kræver også vedligeholdelse af en pedel. ",
  },
  ward = {
    [1] = "Sengeafsnit//",
    [2] = "Patienter observeres her af en sygeplejerske mens man forsöger at stille en diagnose. Patienter opholder sig også ofte i sengeafsnittet forud for operationer.//",
    [3] = "Sengeafsnittet kræver en sygeplejserke. ",
  },
  psych = {
    [1] = "Psykiatri//",
    [2] = "Patienter som diagnosticeres med en psykiatrisk sygdom, sendes til psykiateren for behandling. Psykiatere kan også holde samtaler med patienter under diagnosticeringsfasen for at finde ud af, hvad de fejler.//",
    [3] = "Psykiatrien kræver en læge med psykiatrisk uddannelse. ",
  },
  staff_room = {
    [1] = "Personalerum//",
    [2] = "Dine ansatte bliver trætte mens de udförer deres arbejde. I personalerummet kan de slappe af og komme til kræfter igen. Trætte ansatte arbejder langsommere, kræver flere penge og vil i sidste ende sige op. De laver også flere fejl. Et personalerum med flere forskellige ting for dine ansatte at give sig til, er bestemt udgiften værd. Sörg for, at der er plads til flere ansatte på samme tid. ",
  },
  operating_theatre = {
    [1] = "operationsstue//",
    [2] = "I dette vigtige rum bliver en række sygdomme behandlet. Operationsstuen kræver god plads og en masse dyrt udstyr. Den er en vital del af dit hospital.//",
    [3] = "Operationsstuen kræver to læger med kirurgisk uddannelse. ",
  },
  training = {
    [1] = "Undervisningsrum//",
    [2] = "Dine praktikanter og læger kan få nye, værdifulde færdigheder ved at studere i dette rum. En konsulent med kirurgisk, psikiatrisk eller forskningsmæssig uddannelse vil videregive disse færdigheder til de læger, de underviser. Læger, som allerede har disse færdigheder, bliver bedre til at bruge dem ved at blive undervist.//",
    [3] = "Undervisningen varetages af en konsulent. ",
  },
  dna_fixer = {
    [1] = "DNA Klinik//",
    [2] = "Patienter, som har været udsat for eksperimenter af aliens fra andre planeter, får deres DNA udskiftet i denne klinik. DNA-klinikken er udstyret med en meget avanceret maskine, og det ville nok være en god idé at have en brandslukker stående i rummet, bare for en sikkerheds skyld.//",
    [3] = "DNA-klinikken betjenes af en forskningsuddannet læge. Den kræver også vedligeholdelse af en pedel. ",
  },
  research = {
    [1] = "Forskningsrum//",
    [2] = "Ny medicin og nye kure opdages og forbedres i forskningsrummet. Det er en vital del af dit hospital, og vil med tiden forbedre dine helbredelsesprocenter.//",
    [3] = "Forskningsuddannede læger kan arbejde i forskningsrummet. ",
  },
  hair_restoration = {
    [1] = "Hårgenskabelsesklinik//",
    [2] = "Patienter som lider af en ekstrem grad af ufrivillig skaldethed, sendes til hårgenskabelsesklinikken. En læge vil betjene maskinen og vil hurtigt genskabe patientens mægtige hårpragt.//",
    [3] = "Hårgenskabelsesklinkken kræver en læge. Den kræver også vedligeholdelse af en pedel. ",
  },
  general_diag = {
    [1] = "Generel Diagnose//",
    [2] = "Patienter, som kræver yderligere diagnosticering, sendes hertil for at blive undersögt af en læge. Hvis en læge i lægekonsultationen ikke i förste omgang kan finde ud af, hvad patienten fejler, bliver de ofte sendt til Generel Diagnose for yderligere undersögelse. Herfra sendes de tilbage til lægekonsultationen hvor resultaterne bliver analyseret.//",
    [3] = "Generel Diagnose kræver en læge. ",
  },
  electrolysis = {
    [1] = "Elektrolyse//",
    [2] = "Patienter med eksplosiv hårvækst sendes til dette rum, hvor en speciel maskine kaldet en Elektrolyser, hiver hårene ud og lukker hårsækkene med elektriske stöd.//",
    [3] = "Betjening af elektrolysemaskinen kræver en læge. Den kræver også vedligeholdelse af en pedel. ",
  },
  slack_tongue = {
    [1] = "Slap-Tunge Klinik//",
    [2] = "Patienter som får stillet diagnosen slap tunge, sendes til denne klinik for behandling. Lægen anvender et stykke moderne udstyr til at forlænge tungen og skære den af, for derved at efterlade patienten med en helt normal tunge.//",
    [3] = "Slap-Tunge klinikken kræver en læge. Den kræver også vedligeholdelse af en pedel. ",
  },
  toilets = {
    [1] = "Toilet//",
    [2] = "Patienter som hörer naturens kalden, får brug for at lette byrden i dine komfortable toiletter. Du kan installere ekstra båse og vaske hvis du forventer mange besögende. Det kan være en god idé at bygge flere toiletter i dit hospital, så trængende patienter ikke skal gå for langt. ",
  },
  no_room = {
    [1] = "",
  },
  x_ray = {
    [1] = "Röntgen//",
    [2] = "Röntgenmaskinen fotograferer indersiden af folk med en speciel bestrålingsteknologi, så dine læger kan danne sig et bedre billede af, hvad de fejler.//",
    [3] = "Röntgenmaskinen betjenes af en læge. Den kræver også vedligeholdelse. ",
  },
  decontamination = {
    [1] = "DekontamineringsKlinik//",
    [2] = "Patienter, som har været udsat for radioaktivitet, sendes hurtigt til dekontamineringsklinikken. Dette rum indeholder en brusebad som renser dem for de forfærdelige radiaktive stoffer og mudder.//",
    [3] = "Dekontamineringsklinikken kræver en læge. Den kræver også vedligeholdelse af en pedel. ",
  },
}

-- Drug companies
drug_companies = {
  "Mediciner-Til-Dig",
  "Kur-R-Os",
  "Runde Små Piller Co.",
  "Dyremedicin AS",
  "Alle Piller Co.",
}

-- Build rooms
build_room_window = {
  -- S[16][1], -- unused
  pick_department   = "Vælg afdelning",
  pick_room_type    = "Vælg rumtype",
  cost              = "Pris:",
}

-- Build objects
buy_objects_window = {
  choose_items      = "Vælg genstand",
  price             = "Pris: ",
  total             = "Total: ",
}


-- Research
research = {
  categories = {
    cure            = "Behandlingsudstyr",
    diagnosis       = "Diagnoseudstyr",
    drugs           = "Medicinforskning",
    improvements    = "Forbedringer",
    specialisation  = "Specialisering",
  },

  funds_allocation  = "Forskningsbudget",
  allocated_amount  = "Totale budget",
}

-- Policy screen
policy = {
  header            = "Hospitalets politik",
  diag_procedure    = "Diagnose procedure",
  diag_termination  = "Diagnose annullering",
  staff_rest        = "Send personale til personalerum",
  staff_leave_rooms = "Personale må forlade rum",

  sliders = {
    guess           = "GæT PÅ KUR", -- belongs to diag_procedure
    send_home       = "SEND HJEM", -- also belongs to diag_procedure
    stop            = "STOP PROCEDURE", -- belongs to diag_termination
    staff_room      = "TIL PERSONALERUM", -- belongs to staff_rest
  }
}


-- Rooms
room_classes = {
  -- S[19][1] -- unused
  -- S[19][2] -- "corridors" - unused for now
  -- S[19][3] -- unused
  diagnosis  = "Diagnosticering",
  treatment  = "Behandling",
  clinics    = "Klinikker",
  facilities = "Faciliteter",
}

-- Insurance companies
insurance_companies = {
  out_of_business   = "GÅET KONKURS",
  "Nyköbt Lökke",
  "Bölgen Blå",
  "Årlige Forskud AS",
  "Stygge Arr Co.",
  "Svömmeblære Co.",
  "Drön Ærlig AS",
  "Sverres Beholdninger",
  "Kate Pus Og Kompani",
  "Larsen Jr. Forsikring",
  "Glade Forsikringer AS",
  "Mafia Forsikringer",
}

-- Menu root
-- Keep 2 spaces as prefix and suffix
menu = {
  file                = "  FILER  ",
  options             = "  INDSTILLINGER  ",
  display             = "  GRAFISKE INDSTILLINGER  ",
  charts              = "  SKEMAER  ",
  debug               = "  FEJLFINDING  ",
}

menu_file = {
  load                = "  (%1%) INDLæS  ",
  save                = "  (%1%) GEM  ",
  restart             = "  (%1%) START FORFRA  ",
  quit                = "  (%1%) AFSLUT  ",
}


menu_file_load = {
  [1]              = "  Gemt spil 1  ",
  [2]              = "  Gemt spil 2  ",
  [3]              = "  Gemt spil 3  ",
  [4]              = "  Gemt spil 4  ",
  [5]              = "  Gemt spil 5  ",
  [6]              = "  Gemt spil 6  ",
  [7]              = "  Gemt spil 7  ",
  [8]              = "  Gemt spil 8  ",
}

-- Menu Options
menu_options = {
  sound               = "  (%1%) LYD  ",
  announcements       = "  (%1%) ANNONCERINGER  ",
  music               = "  (%1%) MUSIK  ",
  sound_vol           = "  LYDSTYRKE  ",
  announcements_vol   = "  ANNONCERINGSSTYRKE  ",
  music_vol           = "  MUSIKSTYRKE  ",
  autosave            = "  AUTOMATISK GEM  ",
  game_speed          = "  SPILHASTIGHED  ",
  jukebox             = "  (%1%) JUKEBOX  ",
  edge_scrolling      = "  KANT SCROLLING  ",
  settings            = "  INDSTILLINGER  ",
}

-- Menu Options Game Speed
menu_options_game_speed = {
  pause               = "  (%1%) PAUSE  ",
  slowest             = "  (%1%) LANGSOMMEST  ",
  slower              = "  (%1%) LANGSOMMERE  ",
  normal              = "  (%1%) NORMAL  ",
  max_speed           = "  (%1%) HURTIGST  ",
  and_then_some_more  = "  (%1%) OG SÅ LIGE LIDT MERE  ",
}

-- Menu Display
menu_display = {
  high_res            = "  MANGE DETALJER  ",
  mcga_lo_res         = "  FÅ DETAILJER  ",
  shadows             = "  SKYGGER  ",
}

-- Menu Charts
menu_charts = {
  statement           = "  (%1%) ERKLÆRINGER  ",
  casebook            = "  (%1%) MEDICINBOG  ",
  policy              = "  (%1%) POLITIK  ",
  research            = "  (%1%) FORSKNING  ",
  graphs              = "  (%1%) DIAGRAMMER  ",
  staff_listing       = "  (%1%) PERSONALEHÅNDTERING  ",
  bank_manager        = "  (%1%) BANKKONSULENT  ",
  status              = "  (%1%) STATUS  ",
  briefing            = "  BRIEFING  ",
}


-- Menu Debug
menu_debug = {
  object_cells        = "  OBJEKTCELLER        ",
  entry_cells         = "  INDGANGSCELLER      ",
  keep_clear_cells    = "  KEEP-CLEAR CELLER   ",
  nav_bits            = "  NAV BITS            ",
  remove_walls        = "  FJERN VÆGGE        ",
  remove_objects      = "  FJERN OBJEKTER ",
  display_pager       = "  VIS PERSONSOEGER           ",
  mapwho_checking     = "  MAPWHO CHECKING        ",
  plant_pagers        = "  PLANT PERSONSOEGERE        ",
  porter_pagers       =  "  PORTER PERSONSOEGERE       ",
  pixbuf_cells        = "  PIXBUE CELLER        ",
  enter_nav_debug     = "  ENTER NAV FEJLSOEGNING     ",
  show_nav_cells      = "  VIS NAV CELER      ",
  machine_pagers      = "  MASKIN PERSONSOEGER       ",
  display_room_status = "  VIS RUM STATUS       ",
  display_big_cells   = "  VIS STORE CELLER    ",
  show_help_hotspot   = "  VIS HJÆLP HOTSPOTS  ",
  win_game_anim       = "  VIND SPIL ANIM       ",
  win_level_anim      = "  VIND RUNDE ANIM      ",
  lose_game_anim = {
    [1]  = "  TAPT SPIL 1 ANIM  ",
    [2]  = "  TAPT SPIL 2 ANIM  ",
    [3]  = "  TAPT SPIL 3 ANIM  ",
    [4]  = "  TAPT SPIL 4 ANIM  ",
    [5]  = "  TAPT SPIL 5 ANIM  ",
    [6]  = "  TAPT SPIL 6 ANIM  ",
    [7]  = "  TAPT SPIL 7 ANIM  ",
  },
}

-- High score screen
high_score = {
  -- S[25][1] unused
  pos          = "POS",
  player       = "SPILLER",
  score        = "SCORE",
  best_scores  = "HALL OF FAME",
  worst_scores = "HALL OF SHAME",
  killed       = "DRÆBT", -- is this used? No its not.

  categories = {
    money             = "RIGESTE",
    salary            = "HÖJESTE LÖN",
    clean             = "RENESTE",
    cures             = "ANTAL HELBREDTE",
    deaths            = "ANTAL DÖDSFALD",
    cure_death_ratio  = "HELBREDT-DÖDSFALDS RATIO",
    patient_happiness = "PATIENTTILFREDSHED",
    staff_happiness   = "PERSONALETILFREDSHED",
    staff_number      = "MEST PERSONALE",
    visitors          = "FLEST BESÖGENDE",
    total_value       = "TOTAL VÆRDI",
  },
}

    --mangler
-- Trophy room
-- Trophy room
trophy_room = {
  many_cured = {
    awards = {
      "Tillykke med Marie Curie-prisen for at have været i stand til at helbrede næsten alle patienter på hospitalet i det forgangne år.",
    },
    trophies = {
      "Den Internationale Behandlingsfond önsker at ære dig, fordi du har helbredt et stort antal mennesker på hospitalet i det forgangende år. De tildeler dig Kureret-Mange trofæet.",
      "Du har fået tildelt Sygdom-Gå-Væk trofæet for at have kureret en höj procentdel af patienter på hospitalet i det forgangne år.",
    },
  },
  all_cured = {
    awards = {
      "Tillykke med Marie Curie-prisen for at have været i stand til at helbrede alle patienter på hospitalet i det forgangne år.",
    },
    trophies = {
      "Den Internationale Behandlingsfond önsker at ære dig, fordi du har helbredt alle patienter på hospitalet i det forgangne år. De tildeler dig derfor Kureret-Alle trofæet.",
      "Du har fået tildelt Ingen-Syge-Mennesker trofæet for at have helbredt alle patienter på hospitalet i det forgangne år.",
    },
  },
  high_rep = {
    awards = {
      "Du er blevet tildelt Statsministerens Glitrende Ærespris, som tildeles det hospital med det bedste omdömme i det forgangne år. Tillykke!",
      "Smil og vær glad! Du tildeles Bullfrog-prisen for hospitalet med det bedste omdömme i det forgangne år. Nyd det - det er velfortjent!",
    },
    trophies = {
      "Tillykke med Rent-og-Pænt trofæet som tildeles hospitalet med det bedste omdömme i det forgangne år. Det er faktisk fortjent.",
    },
  },
  happy_staff = {
    awards = {
    },
    trophies = {
      "Du tildeles Smilets Pris for at holde dit hårdtarbejdende personale i godt humör.",
      "Instituttet for Humörspredere hædrer dig for ikke at have nogen sure og negative ansatte på hospitalet i det forgangne år, og giver dig derfor dette trofæ.",
      "Dette trofæ tildeles hermed dig fordi dit personle, på trods af en ihærdig arbejdsindsats, er glade og tilfredse. De ligefrem stråler af glæde!",
    },
  },
  happy_vips = {
    awards = {
      "Du har vundet Nobelprisen for at imponere VIP'erne. Alle, som besögte dit hospital i det forgangne år, taler ikke om andet.",
      "Tillykke med VIP-prisen for at have gjort livene for de hårdtarbejdende kendisser bedre, ved at sætte alle som besögte dit hospital i det forgangne år i et bedre lys. Fantastisk.",
    },
    trophies = {
      "Foreningen for Kendte Mennesker belönner dig med Kendistrofæet for at have taget dig godt af alle VIP'ere som besögte dit hospital i det forgangne år - du nærmer dig kendis-status, du er snart en af os.",
    },
  },
  no_deaths = {
    awards = {
      "Du har vundet Længe-Leve trofæet for at holde 100 procent af patienterne i live i det forgangne år.",
    },
    trophies = {
      "Foreningen Livet-Går-Videre belönner dig med dette trofæ for at have nul dödsfald i det forgangne år.",
      "Du er tildelt Længe Leve Livet trofæet for at have undgået dödsfald på dit hospital i det forgangne år. Storartet.",
    },
  },
  rats_killed = {
    awards = {
    },
    trophies = {
      "Du er tildelt Ingen-Gnavere trofæet for at have skudt %d rotter på dit sygehuset i det forgangne år.", -- %d (number of rats)
      "Du modtager dette trofæ af Foreningen For Mus og Rotters Bekæmpelse på grund af dine unikke evner til at skyde gnavere. Du fik ramt på %d af dem i det forgangne år!", -- %d (number of rats)
      "Du modtager Rotteskydertrofæet for dine unikke evner, som resulterede i udryddelsen af %d rotter på hospitalet i det forgangne år.", -- %d (number of rats)
    },
  },
  rats_accuracy = {
    awards = {
    },
    trophies = {
      "Du er tildelt Nöjagtige-Skud-I-Håblös-Krig Trofæet for at have en træfprocent på %d%% i jagten på ækle rotter.", -- %d (accuracy percentage)
      "Dette trofæ er for at ære din nöjagtighed ved dræbe %d%% af rottene i det forgangne år.", -- %d (accuracy percentage)
      "For at hædre din præstation med at dræbe intet mindre end %d%% af rottene på dit hospital, bliver du tildelt Dungeon Keepers Skadedyrspris, Tillykke!", -- %d (accuracy percentage)
    },
  },
  healthy_plants = {
    awards = {
      "Tillykke med Grönne-Glæder prisen for at have holdt dine planter ekstremt friske i det forgangne år.",
    },
    trophies = {
      "Venner-af-Potteplanter önsker at give dig Grön Helse Trofæet, fordi dine planter har strålet de sidste 12 måneder.",
      "Foreningen For Grönne Gamlinger önsker at give dig Grönfinger Trofæet for at have holdt plantene friske i det forgangne år.",
    },
  },
  sold_drinks = {
    awards = {
    },
    trophies = {
      "Foreningen for Globale Tandlæger er stolte over at kunne tildele dig dette trofæ for at have solgt utroligt store mængder sodavand på dit hospital i det forgangne år.",
      "Hospitalet tildeles Kulsyre-prisen for alle de sprudlende sodavand, der er solgt fra dine automater i de sidste 12 måneder.",
      "På vegne af Hulfyldernes Forening, tildeles du hermed dette trofæ dækket af Chokolade, for at have solgt enorme mængder sodavand på hospitalet i det forgangne år.",
    },
  },
}


-- Casebook screen
casebook = {
  reputation           = "Omdömme",
  treatment_charge     = "Behandlingspris",
  earned_money         = "Indtjent",
  cured                = "Helbredt",
  deaths               = "Dræbt",
  sent_home            = "Sendt hjem",
  research             = "Fokusér forskning",
  cure                 = "Kur",
   cure_desc = {
    build_room         = "Jeg anbefalder du bygger %s", -- %s (room name)
    build_ward         = "Du mangler stadig at bygge et sengeafsnit.",
    hire_doctors       = "Du mangler at ansætte nogle læger",
    hire_surgeons      = "Du mangler at ansætte kirurger.",
    hire_psychiatrists = "Du har ikke ansat en psykiatiker.",
    hire_nurses        = "Du skal ansætte sygeplejersker.",
    no_cure_known      = "Ingen kendt kur.",
    cure_known         = "Kur.",
    improve_cure       = "Forbedre kur.",
  },
}

-- Tooltips
tooltip = {

  -- Build room window
  build_room_window = {
    room_classes = {
      diagnosis        = "Diagnoserum",
      treatment        = "Behandlingrum",
      clinic           = "Klinikker",
      facilities       = "Faciliteter",
    },
    cost               = "Samlede omkostninger for rummet",
    close              = "Afbryd processen og vend tilbage til spillet",
  },

  -- Toolbar
  toolbar = {
    bank_button        = "Venstreklik (%s) for bankkonsulent, höjreklik (%s) for kontoudskrift",
    balance            = "Din Balance",
    reputation         = "Dit omdömme: ", -- NB: no %d! Append " ([reputation])".
    date               = "Dato",
    rooms              = "Byg rum (%s)",
    objects            = "Köb genstande (%s)",
    edit               = "Ændre rum/genstande (%s)",
    hire               = "Ansæt personale (%s)",
    staff_list         = "Personalhåndtering (%s)",
    town_map           = "Oversigtskort (%s)",
    casebook           = "Medicinbog (%s)",
    research           = "Forskning (%s)",
    status             = "Status (%s)",
    charts             = "Diagrammer (%s)",
    policy             = "Politik (%s)",
  },

  -- Hire staff window
  hire_staff_window = {
    doctors            = "Vis tilgængelige læger på arbejdsmarkedet",
    nurses             = "Vis tilgængelige sygeplejersker på abejdsmarkedet",
    handymen           = "Vis tilgængelige pedeller på arbejdsmarkedet",
    receptionists      = "Vis tilgængelige receptionister på arbejdsmarkedet",
    prev_person        = "Forrige person",
    next_person        = "Næste person",
    hire               = "Ansæt person",
    cancel             = "Afbryd",
    doctor_seniority   = "Lægens evner (Praktikant, Doktor, Konsulent)",
    staff_ability      = "Kvalifikation",
    salary             = "Lönkrav",
    qualifications     = "Lægens specialer",
    surgeon            = "Kirurg",
    psychiatrist       = "Psykiater",
    researcher         = "Forsker",
  },

  -- Buy objects window
  buy_objects_window = {
    price              = "Pris for genstand",
    total_value        = "Total værdi af köbte genstande",
    confirm            = "Köb genstand(e)",
    cancel             = "Afbryd",
    increase           = "Köb en til af denne genstand",
    decrease           = "Köb en færre af denne genstand",
  },

  -- Staff list
  staff_list = {
    doctors            = "Se en oversigt over dine læger",
    nurses             = "Se en oversigt over dine sygeplejersker",
    handymen           = "Se en oversigt over dine pedeller",
    receptionists      = "Se en oversigt over dine receptionister",

    happiness          = "Viser hvor tilfredse dine ansatte er",
    tiredness          = "Viser hvor trætte dine ansatte er",
    ability            = "Viser de ansattes evner",
    salary             = "Den pågældendes lön",

    happiness_2        = "Den ansattes moral",
    tiredness_2        = "Den ansattes træthedssniveau",
    ability_2          = "Den ansattes evner",

    prev_person        = "Forrige ansatte",
    next_person        = "Næste ansatte",

    bonus              = "Giv den ansatte 10% i bonus",
    sack               = "Giv den ansatte sparket",
    pay_rise           = "Hæv den ansattes lön med 10%",

    close              = "Luk og vend tilbage til spillet",

    doctor_seniority   = "Lægens evner",
    detail             = "Lægens öje for detaljer",

    view_staff         = "Fölg den ansatte",

    surgeon            = "Kvalificeret Kirurg",
    psychiatrist       = "Kvalificeret Psykiater",
    researcher         = "Kvalificeret Forsker",
    surgeon_train      = "%d%% gennemfört uddannelse som kirurg", -- %d (percentage trained)
    psychiatrist_train = "%d%% gennemfört uddannelse som psykiater", -- %d (percentage trained)
    researcher_train   = "%d%% gennemfört uddannelse som forsker", -- %d (percentage trained)

    skills             = "Ekstra evner",
  },

  -- Queue window
    queue_window = {
    num_in_queue       = "Antal patienter i köen",
    num_expected       = "Antal patienter som receptionen forventer ankommer til köen indenfor kort tid",
    num_entered        = "Antal patienter behandlet i dette rum",
    max_queue_size     = "Den maksimale længde köen må have",
    dec_queue_size     = "Mindre makslængde",
    inc_queue_size     = "Större makslængde",
    front_of_queue     = "Træk i en patient for at stille ham/hende forest i köen",
    end_of_queue       = "Træk i en patient for at stille ham/hende bagerst i köen",
    close              = "Luk vinduet",
    patient            = "Træk i en patient for at stille ham/hende i köen. Höjreklik på en patient for at sende patienten hjem eller til et konkurrerende hospital",
    patient_dropdown = {
      reception        = "Send patienten til receptionen",
      send_home        = "Send patienten hjem",
      hospital_1       = "Henvis patienten til et andet hospital",
      hospital_2       = "Henvis patienten til et andet hospital",
      hospital_3       = "Henvis patienten til et andet hospital",
    },
  },

  -- Main menu
  main_menu = {
    new_game           = "Begynd et nyt spil",
    load_game          = "Hent et gemt spil",
    continue           = "Indlæs et gemt spil",
    network            = "Ændre dine indstillinger",
    quit               = "Er du sikker på du ikke vil spille mere?",
    load_menu = {
      load_slot        = "  SPIL [slotnumber]  ", -- NB: no %d! Append " [slotnumber]".
      empty_slot       = "  TOM  ",
    },
  },
  -- Window general
  window_general = {
    cancel             = "Afbryd",
    confirm            = "Godkend",
  },
  -- Patient window
  patient_window = {
    close              = "Luk vinduet",
    graph              = "Klik for at skifte mellem en graf over patientens helbred og patientens behandlingshistorik",
    happiness          = "Patientens humör",
    thirst             = "Patientens törst",
    warmth             = "Patientens temperatur",
    casebook           = "Vis detaljer om patientens sygdom",
    send_home          = "Send patienten hjem fra hospitalet",
    center_view        = "Fokusér på patienten",
    abort_diagnosis    = "Send patienten til behandling i stedet for at vente til diagnosen er stillet med sikkerhed",
    queue              = "Se köen patienten er i",
  },
  -- window
  staff_window = {
    name               = "Den ansattes navn",
    close              = "Luk vinduet",
    face               = "Ansigtet på personen - klik for at administere de ansatte",
    happiness          = "Humörniveau",
    tiredness          = "Træthedsniveau",
    ability            = "Kvalifikation",
    doctor_seniority   = "Lægens særlige evner (Praktikant, Doktor, Konsulent)",
    skills             = "specialisering",
    surgeon            = "Kirurg",
    psychiatrist       = "Psykiater",
    researcher         = "Forsker",
    salary             = "Månedslön",
    center_view        = "Venstreklik for at finde den ansatte, höjreklik for at bladre igennem de ansatte.",
    sack               = "Fyr personen",
    pick_up            = "Saml op",
  },
  -- Machine window
  machine_window = {
    name               = "Navn",
    close              = "Luk vinduet",
    times_used         = "Antal gange maskinen har været brugt",
    status             = "Maskinstatus",
    repair             = "Kald en pedel til at vedligeholde maskinen",
    replace            = "Udskift maskinen med en ny",
  },


  -- Handyman window
  -- Spparently handymen have their own set of strings (partly) containing "handyman".
  -- We could just get rid of this category and include the three prios into staff_window.
  handyman_window = {
    name               = "Pedellens navn", -- contains "handyman"
    close              = "Luk vinduet",
    face               = "Pedellens ansigt", -- contains "handyman"
    happiness          = "Humörniveau",
    tiredness          = "Træthedsniveau",
    ability            = "Kvalifikation",
    prio_litter        = "Få pedellen til at priotere rengöring höjere", -- contains "handyman"
    prio_plants        = "Få pedellen til at priotere vanding af planter höjere.", -- contains "handyman"
    prio_machines      = "Få pedellen til at priotere vedligeholdelse af maskiner höjere", -- contains "handyman"
    salary             = "Månedslön",
    center_view        = "Fokusér på pedellen", -- contains "handyman"
    sack               = "Fyr pedellen",
    pick_up            = "Saml pedellen op",
  },

  -- Place objects window
  place_objects_window = {
    cancel             = "Afbryd",
    buy_sell           = "Köb/Sælg genstand",
    pick_up            = "Flyt genstand",
    confirm            = "Godkend",
  },

  -- Casebook
  casebook = {
    up                 = "Rul op",
    down               = "Rul ned",
    close              = "Luk medicinbogen",
    reputation         = "Ry om behandlingen eller diagnosen i nærområdet",
    treatment_charge   = "Pris for behandling",
    earned_money       = "Total tjent indtil nu",
    cured              = "Antal helbredte patienter",
    deaths             = "Antal patienter dræbt som fölge af behandlingen",
    sent_home          = "Antal patienter sendt hjem",
    decrease           = "Sænk pris",
    increase           = "Forhöj pris",
    research           = "Tryk her for at bruge forskningsbudgettet for specialisering til at forske i denne behandling",
    cure_type = {
      drug             = "Behandlingen kræver medicin",
      drug_percentage  = "Behandlingen kræver medicin, og din er %d%% effektiv", -- %d (effectiveness percentage)
      psychiatrist     = "Sygdommen kræver behandling hos en psykiater",
      surgery          = "Sygdommen kræver operation",
      machine          = "Sygdommen behandles med en maskine",
    },

    cure_requirement = {
      possible         = "Du kan genneföre behandlingen",
      research_machine = "Du skal forske i maskiner for at kunne behandle denne sygdom",
      build_room       = "Du skal bygge et rum for at kunne udföre behandlingen", -- NB: no %s!
      hire_surgeons    = "Du mangler to kirurger for at kunne gennemföre behandlingen",
      hire_surgeon     = "Du skal bruge en kirurg mere for at kunne gennemföre behandlingen",
      hire_staff       = "Du skal ansætte noget personale for at kunne behandle denne sygdom",
      build_ward       = "Du skal bygge er sengeafsnit for at kunne gennemföre denne behandling",
      ward_hire_nurse  = "Du mangler en sygeplejerske for at kunne gennemföre behandlingen",
      not_possible     = "Du kan ikke håndtere denne behandling endnu",
    },
  },

  -- Statement
  statement = {
    close              = "Luk kontoudskriften",
  },

  -- Research
  research = {
    close              = "Luk vinduet",
    cure_dec           = "Nedprioriter forskning i behandlingsudstyr",
    diagnosis_dec      = "Nedprioriter forskning i diagnoseudstyr",
    drugs_dec          = "Nedprioriter forskning i medicin",
    improvements_dec   = "Nedprioriter forskning i forbedring af eksisterende udstyr eller medicin",
    specialisation_dec = "Nedprioriter forskning i specialiseringer",
    cure_inc           = "Opprioriter forskning i behandlingsudstyr",
    diagnosis_inc      = "Opprioriter forskning i diagnoseudstyr",
    drugs_inc          = "Opprioriter forskning i medicin",
    improvements_inc   = "Opprioriter forskning i forbedringer af eksisterende udstyr eller medicin",
    specialisation_inc = "Opprioriter forskning i specialiseringer",
    allocated_amount   = "Penge afsat til forskning",
  },

  -- Graphs
  graphs = {
    close              = "Gå til diagramvinduet",
    scale              = "Skala på diagram",
    money_in           = "Vis/skjul indtægter",
    money_out          = "Vis/skjul udgifter",
    wages              = "Vis/skjul Lönninger",
    balance            = "Vis/skjul Balance",
    visitors           = "Vis/skjul Besögende",
    cures              = "Vis/skjul Helbredte",
    deaths             = "Vis/skjul Dödsfald",
    reputation         = "Vis/skjul Omdömme",
  },

  --- nået hertil 28 dec
  -- Town map
  town_map = {
    people             = "Vis/Skjul mennesker",
    plants             = "Vis/Skjul planter",
    fire_extinguishers = "Vis/Skjul brandslukningsudstyr",
    objects            = "Vis/Skjul genstande",
    radiators          = "Vis/Skjul radiatorer",
    heat_level         = "Temperatur",
    heat_inc           = "Skru op for varmen",
    heat_dec           = "Skrue ned for varmen",
    heating_bill       = "varmeomkostninger",
    balance            = "Balance",
    close              = "Luk oversigtskortet",
  },

  -- Jukebox.
  jukebox = {
    current_title      = "Jukebox",
    close              = "Luk jukebox",
    play               = "Spil jukebox",
    rewind             = "Spol tilbage - jukebox",
    fast_forward       = "Spol frem - jukebox",
    stop               = "Stop jukebox",
    loop               = "Gentag jukebox",
  },

  -- Bank Manager
  bank_manager = {
  hospital_value       = "Hospitalets samlede værdi",
  balance              = "Balance",
  current_loan         = "Nuværende lån",
    repay_5000         = "Tilbagebetal 5000 til banken",
    borrow_5000        = "Lån 5000 af banken",
    interest_payment   = "Månedlige renteomkostninger",
    inflation_rate     = "Årlig inflation",
    inflation_rate     = "Inflationsrate",
    close              = "Luk banken",
    insurance_owed     = "Penge %s skylder dig", -- %s (name of debitor)
    show_graph         = "Vis forventet tilbagebetalingsplan fra %s", -- %s (name of debitor)
    graph              = "Forventet tilbagebetalingsplan fra %s", -- %s (name of debitor)
    graph_return       = "Vend tilbage til forrige billede",
  },

  -- Status
  status = {
    percentage_cured   = "Du skal helbrede %d % af de besögende på dit hospital. Indtil nu har du helbredt %d %",
    thirst             = "Gennemsnitlig törst for dine patienter",
    close              = "Luk oversigten",
    population_chart   = "Andel af lokalbefolkningen som benytter dit hospital",
    win_progress_own   = "Vis hvor langt du er nået for at klare banens krav",
    reputation         = "Dit omdömme skal være på mindst %d. Indtil nu er det %d",
    population         = "Du skal have %d%% af befolkningen til at bruge dit sygehus",
    warmth             = "Gennemsnitlig temperatur for patienterne på dit sygehus",
    percentage_killed  = "Kriteriet er blandet andet at dræbe færre end %d%% af dine besögende. Indtil nu har du taget livet af %d%%",
    balance            = "Din bankbalance skal være på mindst %d. Indtil nu er den %d",
    value              = "Dit sygehus skal have en værdi på $%d. Indtil nu er det værd $%d",
    win_progress_other = "Vis progression i forhold til kravene for dette niveau for %s", -- %s (name of competitor)
    num_cured          = "Kriteriet er blandet andet at helbrede %d mennesker. Indtil nu har du helbredt %d",
    happiness          = "Gennemsnitligt humör på personene på dit sygehus",
  },

    -- Policy
  policy = {
    close              = "Luk sygehuspolitik",
    staff_leave        = "Klik her for at tillade, at dit peronale må forlade de rum, du har placeret dem i",
    staff_stay         = "Klik her for at få personalet til at blive i de rum, du har placeret dem i",
    diag_procedure     = "Hvis lægens diagonse er mindre sikker end angivet her, vil patitenten blive sendt hjem. Hvis diagnosen er mere sikker end fastsat under gæt kur procenten, vil patienten få den relevante behandling",
    diag_termination   = "Dine læger vil blive ved med at söge efter en diagnose indtil lægerne er helt sikre på en kur, eller indtil alle maskiner er afprövet. Du kan dog altid afbryde diagnosticeringen",
    staff_rest         = "Hvor træt dit personale skal være för de går til personalerummet",
  },


  -- Pay rise window
  pay_rise_window = {
    accept             = "Accepter kravet",
    decline            = "Afvis krav og afsked vedkommende",
  },

  -- Watch
  watch = {
    hospital_opening   = "Tid indtil hospitalet åbner og patienter begynder at ankomme. Klik på knappen for at åbne hospitalet med det samme.",
    emergency          = "Tilbageværende tid til at få behandlet de akutte patienter.",
    epidemic           = "Resterende tid til at få styr på epidemien. Når tiden er udlöbet, eller når en smittet patient forlader hospitalet, kommer der en sundhedsindpektör forbi og inspicerer hospitalet. Knappen tænder og slukker for vaccinationstilstanden. Tryk på patienterne for at få en sygeplejerske til at vaccinere dem.",
  },

  -- Rooms
  rooms = {
    gps_office         = "Patienterne modtager deres förste konsultation og resultaterne af efterfölgende undersögelser i lægekonsultationen.",
    psychiatry         = "Psykiateren behandler patienter med psykiatriske lidelser og hjælper med diagnosticering af andre patienter, men forudsætter en læge med psykiatrisk uddannelse.",
    ward               = "Sengeafsnittet er nyttigt både til diagnosticering og behandling. Patienter sendes hertil for observation, men også som forberedelse til operationer. Sengeafsnittet kræver en sygeplejerske.",
    operating_theatre  = "Operationsstuen kræver to læger med speciale i kirurgi.",
    pharmacy           = "Sygeplejersken udleverer medicin på apoteket for at helbrede patienter.",
    cardiogram         = "En læge bruger löbebåndet til at udarbejde et kardiogram som kan bruges til at diagnosticere patienternes sygdomme.",
    scanner            = "En læge bruger skanneren til at diagnosticere patienterne.",
    ultrascan          = "En læge bruger ultraskanneren til at diagnosticere patienterne.",
    blood_machine      = "En læge bruger blodmaskinen til at diagnosticere patienterne.",
    x_ray              = "En læge bruger röntgenmaskinen til at diagnosticere patienterne.",
    inflation          = "En læge bruger pumperummet til at behandle patienter med opsvulmet hoved.",
    dna_fixer          = "En læge bruger DNA-Maskinen til at behandle patienter med Alien DNA.",
    hair_restoration   = "En læge bruger hårmaskinen til at behandle patienter med ekstremt hårtab.",
    tongue_clinic      = "En læge bruger tungeklinikken til at behandle patienter med slap tunge.",
    fracture_clinic    = "En sygeplejerske bruger knoglebrudsklinikken til at behandle knoglebrud.",
    training_room      = "Et undervisningsrum med en konsulent kan bruges til at oplære andre læger.",
    electrolysis       = "En læge bruger elektrolyseklinikken til at behandle patienter med ekstrem hårvækst.",
    jelly_vat          = "En læge bruger geleröret til at behandle patienter med Gelésyndrom.",
    staffroom          = "Læger, sygeplejersker og pedeller bruger personalerummet til at hvile sig og for at hæve moralen.",
    -- rehabilitation  = S[33][27], -- unused
    general_diag       = "En læge udförer forskellige undersögelser af patienter i dette rum. Billigt og ofte meget effektivt.",
    research_room      = "Læger med specialisering inden for forskning kan forske sig frem til ny medicin og maskiner i forskningsafdelingen.",
    toilets            = "Lav toiletter så patienterne ikke skal bruge deres kræfter på at klemme balderne sammen.",
    decontamination    = "En læge bruger dekontaminering til at behandle patienter som har været udsat for radioaktiv stråling.",
  },

  -- Objects
  objects = {
    -- NB: most objects do not have a tooltip because they're not (extra-)buyable
    desk                 = "Bord: En læge bruger bordet til sin computer.",
    cabinet              = "Arkivskab: Indeholder patientjournaler, noter og forskningsdokumenter.",
    door                 = "Dör: Patienter åbner og lukker disse meget.",
    bench                = "Bænk: Giver en plads at sidde på og gör besöget mere behageligt.",
    table1               = S[40][ 6], -- unused
    chair                = "Stol: Patienten sidder på den og taler om sine problemer.",
    drinks_machine       = "Sodavandsautomat: Forhindrer at patienterne kommer til at törste og tiltrækker insekter.",
    bed                  = "Seng: Patienterne ligger i dem.",
    inflator             = "Pumpe: Helbreder patienter med opsvulmet hoved.",
    pool_table           = "Billardbord: Hjælper dit personale til at slappe af.",
    reception_desk       = "Reception: Herfra bliver patienterne sendt videre til andre områder af dit hospital.",
    table2               = S[40][13], -- unused & duplicate
    cardio               = S[40][14], -- no description
    scanner              = S[40][15], -- no description
    console              = S[40][16], -- no description
    screen               = S[40][17], -- no description
    litter_bomb          = "Skraldebombe: Saboterer konkurrentens hospital",
    couch                = S[40][19], -- no description
    sofa                 = "Sofa: Ansatte slapper af i sofaen, hvis der ikke er bedre måder at slappe af på.",
    crash_trolley        = S[40][21], -- no description
    tv                   = "TV: Sörg for, at personalet ikke går glip af deres ynligsprogrammer.",
    ultrascanner         = S[40][23], -- no description
    dna_fixer            = S[40][24], -- no description
    cast_remover         = S[40][25], -- no description
    hair_restorer        = S[40][26], -- no description
    slicer               = S[40][27], -- no description
    x_ray                = S[40][28], -- no description
    radiation_shield     = S[40][29], -- no description
    x_ray_viewer         = S[40][30], -- no description
    operating_table      = S[40][31], -- no description
    lamp                 = S[40][32], -- unused
    toilet_sink          = "Vask: Her kan dine patienter vaske deres hænder. Hvis der ikke er nok håndvaske bliver de sure. Vaske er gode for hygiejnen.",
    op_sink1             = S[40][34], -- no description
    op_sink2             = S[40][35], -- no description
    surgeon_screen       = S[40][36], -- no description
    lecture_chair        = ": Når dine læger sidder her og tager noter, kan de kun blive klogere. Jo flere stole du har, jo större kan klassen være.",
    projector            = S[40][38], -- no description
    bed2                 = S[40][39], -- unused duplicate
    pharmacy_cabinet     = "Apotekskab: Fyldt med medicin.",
    computer             = "Computer: Genialt forskningsværktöj",
    atom_analyser        = "Atomanalyser: Placeres i forskningsafdelingen, og gör hele forskningsprocessen hurtigere.",
    blood_machine        = S[40][43], -- no description
    fire_extinguisher    = "Brandslukker: Mindsker risikoen for, at dine maskiner brænder sammen.",
    radiator             = "Radiator: Holder hospitalet varmt.",
    plant                = "Plante: Holder patienternes humör oppe og renser luften.",
    electrolyser         = S[40][47], -- no description
    jelly_moulder        = S[40][48], -- no description
    gates_of_hell        = S[40][49], -- no description
    bed3                 = S[40][50], -- unused duplicate
    bin                  = "Skaldespand: Patienterne smider deres skrald her.. i hvert fald de velopdragne",
    toilet               = "Toilet: Patienterne.. bruger dette.",
    swing_door1          = S[40][53], -- no description
    swing_door2          = S[40][54], -- no description
    shower               = S[40][55], -- no description
    auto_autopsy         = "Obduktionsautomat: Godt hjælpemiddel til at opdage nye behandlingsmetoder.",
    bookcase             = "Bogreol: Indeholder opslagsværker til læger.",
    video_game           = "Videospil: Lader personale slappe af med et spil Hi-Octane.",
    entrance_left        = S[40][59], -- no description
    entrance_right       = S[40][60], -- no description
    skeleton             = "Skelet: Bruges til undervisning og til Halloween.",
    comfortable_chair    = S[40][62], -- no description
  },
}

-- 32.

adviser = {
  -- Epidemic
  epidemic = {
    hurry_up         = "Hvis du ikke tager dig af epidemien nu, kan du få store problemer. Skynd dig!",
    serious_warning     = "Den smitsomme sygdom begynder at blive et seriöst problem. Du må göre noget snart!",
    multiple_epidemies     = "Det ser ud som om du har mere end en epidemi i gang. Dette kan blive en enorm katastrofe for hospitalet!",
  },

  -- Staff advice
  staff_advice = {
    need_handyman_machines   = "Du bör ansætte flere pedeller til at tage sig af dine maskiner.",
    need_doctors       = "Du har brug for flere læger. Pröv at placere lægerne i de rum, hvor der er længst kö.",
    need_handyman_plants   = "Du skal ansætte en pedel til at vande planterne.",
    need_handyman_litter   = "Folk er begyndt at svine på dit hospital. Få en pedel til at rydde op efter dine patienter og köb eventuelt flere skraldespande.",
    need_nurses       = "Du har brug for flere sygeplejersker. Sengeafsnit og apoteker drives af sygeplejersker.",
    too_many_doctors     = "Jeg tror du har for mange læger. Nogle af dem har ikke noget at lave.",
    too_many_nurses     = "Jeg tror du har ansat for mange sygeplejersker.",
  },

  -- Earthquake
  earthquake = {
    damage     = "Jordskælvet har skadet %d maskiner og %d patienter i hospitalet.", -- %d (count machines), &d (count patients)
    alert     = "Jordskælvsvarsel! Under et jordskælv tager dine maskiner skade. De kan brænde sammen hvis de ikke er ordentligt vedligeholdt.",
    ended     = "Puha! Det var et stort skælv - det målte %d på Richters skala.",
  },

  -- Multiplayer
  multiplayer = {
    objective_completed       = "Du har klaret udfordringerne for denne bane - tillykke!",
    everyone_failed         = "Ingen klarede udfordringerne, så alle kan spille videre!",
    players_failed           = "Fölgende spiller(e) klarede ikke den forrige udfordring : ",

    poaching = {
      in_progress           = "Jeg skal sige fra denne person, at han gerne vil arbejde for dig.",
      not_interested         = "Ha! De er ikke interesserede i at arbejde for dig..",
      already_poached_by_someone   = "Ikke tale om! Andre pröver allerede at overtale personen.",
    },
    objective_failed         = "Det lykkedes ikke for dig at klare udfordringerne.",
  },

  -- Goals
  goals = {
    win = {
      money     = "Du skal opnå %d  for at klare de finansielle krav for denne bane.",
      cure       = "Når du har helbredt yderligere %d patienter har du helbredt nok til et gennemföre banen.",
      reputation   = "Sörg for at have et omdömme på over %d for at du kan genneföre banen.",
      value     = "Dit hospital skal have en værdi på over %d för du kan gennemföre banen",
    },
    lose = {
      kill       = "Dræb %d patienter mere og du har tabt banen!",
    },
  },

  -- Information
  information = {
    larger_rooms           = "Större rum får de ansatte til at föle sig bedre tilpas og forbedrer deres arbejde.",
    extra_items           = "Flere genstande i kontorer og lokaler får dine ansatte til at föle sig bedre tilpas og forbedrer deres præstationer.",
    epidemic             = "Der er en smitsom epidemi på dit hospital. Det skal du göre noget ved, NU!",
    promotion_to_doctor       = "En af dine praktikanter er blevet forfremmet til doktor.",
    emergency             = "Akkuttilfælde på vej, gör plads!",
    patient_abducted         = "En af dine patienter er blevet bortfört af et rumvæsen!",
    first_cure             = "Godt arbejde! Du har netop helbredt din förste patient! Fortsæt det gode arbejde.",
    promotion_to_consultant     = "En af dine læger er blevet forfremmet til konsulent.",
    handyman_adjust         = "Du kan göre en pedel mere effektiv ved at justere på hans prioriteringer.",
    promotion_to_specialist     = "En af dine læger er blevet forfremmet til %s.",
    patient_leaving_too_expensive   = "En patient forlader dit hospital. Dine priser er alt for höje for vedkommende!",
    vip_arrived           = "Tid til fokus! - %s er netop ankommet til dit hospital. Sörg for at alt körer på skinner, så du kan göre et godt indtryk.",
    epidemic_health_inspector     = "Sundhedsmyndighederne har fået besked om din epidemi. Du kan forvente et besög fra myndighederne meget snart.",
    first_death           = "Du har netop dræbt din förste patient. Hvordan har du det med det?!",
    pay_rise             = "En af dine ansatte truer med at sige op. Du skal vælge om du vil gå med til lönkravene eller om du vil fyre vedkommende. Klik på ikonet nede i venstre hjörne for at se, hvem som truer med at sige op.",
    place_windows           = "Vinduer gör rum lysere og forbedrer arbejdsglæden hos dine ansatte.",
    fax_received           = "Du har modtaget en fax. Du finder den i bunden af skærmen. En fax kan indeholde vigtig information som du skal forholde dig til.",

    initial_general_advice = {
      rats_have_arrived = "Rotterne har invaderet dit hospital! Pröv at skyde dem med musen.",
      autopsy_available = "Obduktionsautomaten er færdigudviklet. Med denne kan du få det bedste ud af patienter, som du ikke kan finde ud af hvad fejler.  Advarsel! - Brug af denne maskine er meget kontrovatielt, hvis offentligheden får kendskab til den, kan det få negative konsekvenser for dit omdömme.",
      first_patients_thirsty = "Flere af dine patienter er törstige. De ville sætte pris på flere sodavandsautomater.",
      research_now_available = "Du har bygget din förste forskningsafdeling. Du kan styre afdelingens arbejde via forskningsskærmen som du finder i bundet af skærmbilledet.",
      psychiatric_symbol = "Læger med prykiatrisk uddannelse kan genkendes med symbolet: |",
      decrease_heating = "Folk på dit hospital sveder. Skru ned for varmen, det kan du göre på oversigtskortet.",
      surgeon_symbol = "Læger kan udföre kirurgiske indgreb hvis de har symbolet: {",
      first_emergency = "Akutte patienter har et blinkende blåt lys over deres hoved. Hvis du ikke helbreder dem inden tiden löber ud, dör de!",
      first_epidemic = "Der er udbrudt en epidemi på dit hospital. Du skal tage stilling til, om du vil forsöge at behandle de ramte selv, eller om du vil betale dig fra det.",
      taking_your_staff = "Nogen pröver at stjæle dit personale. Du må kæmpe for at beholde dem.",
      place_radiators = "Patienterne fryser - du bör placere flere radiatorer i dit hospital så patienterne kan holde varmen.",
      epidemic_spreading = "Epidemien spreder sig på dit hospital. Du skal vaccinere de inficerede patienter inden de forlader hospitalet.",
      research_symbol = "Forskere er læger med symbolet: }",
      machine_needs_repair = "Du har udstyr i dit hospital som har brug for at blive repareret. Find udstyret - det ryger fra det - og klik på det for at tilkalde en pedel.",
      increase_heating = "Folk fryser på dit hospital. Du kan Skrue op for varmen på oversigtskortet.",
      first_VIP = "Du er ved at modtage dit förste VIP-besög. Sörg for at VIP'en ikke ser noget uhygiejnisk eller triste patienter.",
    },
  },


  -- Build advice
  build_advice = {
    placing_object_blocks_door     = "Hvis du placerer genstanden der, kan folk ikke komme til dören.",
    blueprint_would_block       = "Hvis du placerede rummet sådan, ville det blokere for andre rum. Pröv at ændre rumstörrelsen eller flyt rummet til et andet sted!",
    door_not_reachable         = "Folk kan ikke komme til dören.",
    blueprint_invalid         = "Det er ikke en gyldig skitse.",
  },
}

-- Confirmation
confirmation = {
  quit                 = "Du har valgt at afslutte spillet. Er du sikker på, at du vil forlade spillet?",
  return_to_blueprint  = "Er du sikker på, at du vil returnere til skitsen?",
  replace_machine      = "Er du sikker på du vil erstatte %s for %d?", -- %s (machine name) %d (price)
  overwrite_save       = "Der er allerede et spil gemt på denne plads. Skal det gemte spil overskrives?",
  delete_room          = "Vil du virkeligt slette dette rum?",
  sack_staff           = "Er du sikker på, at du vil give den ansatte sparket?",
  restart_level        = "Er du sikker på, at du vil starte forfra med denne bane?",
}

-- Bank manager
bank_manager = {
  hospital_value    = "Hospitalets værdi",
  balance           = "Balance",
  current_loan      = "Nuværende lån",
  interest_payment  = "Renter",
  insurance_owed    = "Forsikringer skyldet", -- Is this even used in the game?
  inflation_rate    = "Inflationsrate", -- Inflation rate.. never heard of that either.
  interest_rate     = "Rente",
  statistics_page = {
    date            = "Dato",
    details         = "Detaljer",
    money_out       = "Ud",
    money_in        = "Ind",
    balance         = "Balance",
    current_balance = "Nuværende balance",
  },
}


-- Letters
letter = {
    --original line-ends:             5          4               2    3
  [1] = {
    [1] = "Kære %s//",
    [2] = "Fantastisk! Du har drevet hospitalet virkelig godt. Vi i Ministeriet vil höre, om du er intersseret i et deltage i et större projekt. Vi har et job, som vi tror ville passe dig rigtig godt. Vi kan friste med en lön på $%d. Tænk over det.//",
    [3] = "Er du interessert i jobbet på hospitalet %s?",
  },
  [2] = {
    [1] = "Kære %s//",
    [2] = "Imponerende! Hospitalet er undergået en fantastisk udvikling. Vi har et andet sted, som du kan overtage, hvis du klar til nye udfordringer. Du behöver ikke tage udfordringen op, men det vil give en belönning i form af en lön på $%d//",
    [3] = "Er du interessert i at jobbet på hospitalet %s?",
  },
  [3] = {
    [1] = "Kære %s//",
    [2] = "Din tid på dette hospital har været ekstremt vellykket. Vi spår dig en stor fremtid, og önsker at tilbyde dig en stilling et andet sted. Lönnen vil være $%d, og vi tror du vil elske de nye udfordringer, stillingen förer med sig.//",
    [3] = "Er du interessert i jobbet på hospitalet %s?",
  },
  [4] = {
    [1] = "Kære %s//",
    [2] = "Tillykke! Vi i Ministeriet er meget imponerede over dine evner til drive hospitaler. Du er helt sikkert en gulddreng for sundhedsmyndighederne. Vi er overbeviste om, at du er klar til nye udfordringer på et större hospital. Vi er klar til at tilbyde en lön på $%d, men beslutningen er din.//",
    [3] = "Er du interessert i jobbet på hospitalet %s?",
  },
  [5] = {
    [1] = "Kære %s//",
    [2] = "Hej igen. Vi respekterer dine önsker om at ikke forlade dette fantastiske hospital som du har opbygget, men vi beder dig overveje din beslutning igen. Vi er klar til at tilbyde en god lön på $%d hvis du er klar på at flytte til et andet område og få skabt et respektabelt hospital.//",
    [3] = "Er du klar til nye udfordringer på hospitalet %s?",
  },
  [6] = {
    [1] = "Kære %s//",
    [2] = "Ministeriet hilser dig. Vi ved hvor glad du er blevet for dette nydelige og velorganiserede hospital, men vi mener, at du nu bör koncentrere dig om din karriere. Du vil få en respektabel lederlön på $%d hvis du bestemmer dig for at flytte. Det er i hvert fald en overvejelse værd.//",
    [3] = "Er du interessert i et nyt job på hospitalet %s?",
  },
  [7] = {
    [1] = "Kære %s//",
    [2] = "Goddag! Sundhedsministeren tænker på, om du vil revurdere din stilling på dit nuværende hospital. Vi sætter pris på dit nydelige hospital, men vi tror, at du vil göre meget for en lidt mere udfordrende stilling, og en lön på $%d.//",
    [3] = "Er du interessert i et job på hospitalet %s?",
  },
  [8] = {
    [1] = "Kære %s//",
    [2] = "Hej igen. Du tog ikke imod den forrige udfordring, da vi tilböd dig en alle tiders udfordring på et nyt hospital, og en lön på $%d. Vi mener, at tiden er inde til, at du bör revurdere beslutningen. Vi har det perfekte job til dig, tror vi.//",
    [3] = "Er du interessert i at tage jobbet på hospitalet %s?",
  },
  [9] = {
    [1] = "Kære %s//",
    [2] = "Du har mere end en gang bevist, at du er den bedste i sundhedsvæsnet. Ingen tvivl! En så fantastisk præstation skal belönnes, så vi önsker at tilbyde dig stillingen som Administrerende Direktör for Alle Sygehuse. Dette er en ærefuld stilling, og giver dig en lön på hele $%d. Du får din egen Ticker-Tape parade, og folk kommer til at vise deres taknemmelighed, hvor end du går.//",
    [3] = "Tak for alt du har gjort i din tid som hospitalsdirektör. Vi önsker dig en lang og fantastisk pension.//",
  },
  [10] = {
    [1] = "Kære %s//",
    [2] = "Tillykke! Du har drevet alle de hospitaler vi har givet dig ansvaret for på en udmærket facon. En sådan præstation kvalificerer dig til at få friheden til at rejse Jorden rundt. Du bliver belönnet med en pension på $%d, plus en limousine, og alt vi beder dig om er, at du rejser fra by til by, möder dine lidenskabelige fans, og promoverer hospitalets arbejde, hvor end du måtte befinde dig.//",
    [3] = "Vi er stolte af dig. Vi er alle taknemmelige over dit hårde arbejde som livredder.//",
  },
  [11] = {
    [1] = "Kære %s//",
    [2] = "Din karriere har været eksemplarisk, og du er en stor inspiration for os alle. Tak for, at du har drevet så mange hospitaler, og gjort det så godt i alle dine stillinger. Vi önsker at give dig en livslang lön på $%d, og alt vi beder dig om er at rejse officelt fra by til by, og fortælle folk, hvordan du tjente så mange penge.//",
    [3] = "Du er et pragteksempel for alle os andre, og vi önsker dig al lykke og glæde fremover!//",
  },
  [12] = {
    [1] = "Kære %s//",
    [2] = "Din succeskarriere som den beste hospitalsadministrator, den bedste siden Moses' tid, er ved vejs ende. Men siden du har haft så stor indvirkning på den medicinske verden, önsker Ministeriet at tilbyde dig en livsvarig lön på $%d bare for at være til stede på vore vegne, åbne fester, sösætte skibe og stille op i shows. Hele verden efterlyser dig, og du ville være fantastisk PR for os ude i verden!//",
    [3] = "Vær så venlig at tage imod denne stilling, det bliver ikke hårdt arbejde! Og vi skal sörge for, at du får politieskorte hvorend du kommer.//",
  },
}



-- Humanoid start of names
humanoid_name_starts = {
  [1] = "BJÖRN",
  [2] = "PER",
  [3] = "STOR",
  [4] = "GUL",
  [5] = "RIG",
  [6] = "SOL",
  [7] = "LANGE",
  [8] = "FLAD",
  [9] = "HÅRD",
  [10] = "MYG",
  [11] = "BAR",
  [12] = "SKODDE",
  [13] = "MÖRKE",
  [14] = "BLÅ",
  [15] = "KRIG",
  [16] = "LAT",
  [17] = "KRABBE",
  [18] = "FISK",
  [19] = "VÅD",
  [20] = "SEN",
  [21] = "GRAV",
  [22] = "BAK",
  [23] = "LAVE",
  [24] = "UD",
  [25] = "ENGE",
  [26] = "GRÖN",
  [27] = "KUR",
  [28] = "KVIT",
  [29] = "KJEVE",
  [30] = "TRYGLE",
  [31] = "KVÆAEN",
  [32] = "KRYKKE",
  [33] = "SKADE",
}

-- Humanoid end of names
humanoid_name_ends = {
  [1] = "STAD",
  [2] = "BERG",
  [3] = "NES",
  [4] = "DAL",
  [5] = "LID",
  [6] = "HEIM",
  [7] = "HEM",
  [8] = "LAND",
  [9] = "SETH",
  [10] = "RUD",
  [11] = "VIK",
  [12] = "BÖ",
  [13] = "GAARD",
  [14] = "GÅRD",
  [15] = "HAUG",
  [16] = "LUND",
  [17] = "LOFT",
  [18] = "VER",
  [19] = "SAND",
  [20] = "LIE",
  [21] = "VOLD",
  [22] = "STRÖM",
  [23] = "LI",
  [24] = "DALEN",
  [25] = "DAHL",
  [26] = "BAKKEN",
}


-- VIP names
vip_names = {
  health_minister = "Sundhedsministeren",
  "Peter Brixtofte", -- A guy that liked to drink VERY expensive vine on the whole cities bill.
  "Prins Henrik",
  "Master fatman",
  "Anders Fogh",
  "Lars Hjortshöj",
  "Svampebob",
  "Jes Dorph",
  "Michael Laudrup",
  "Lars larsen", -- Jysk sengetöjslager
  "Justin bæver",  -- Dont think i like him.. i hate him!
}

-- Deseases
diseases = {
  general_practice       = {
    name     = "Lægekonsultation",
  },
  bloaty_head        = {
    name        = "Opsvulmet hoved",
    cause       = "Årsag - Patienten har sniffet ost og drukket forurenet vand.",
    symptoms    = "Symptomer - Den ramte har det meget ukomfortabelt. Föler mildest talt en vis oppustethed i hovedregionen.",
    cure        = "Behandling - Der stikkes hul på det opsvulmede hoved, og ved hjælp af en genial maskine bliver hovedet sat tilbage til den korekte PSI.",
  },
  hairyitis              = {
    name      = "Ekstrem hårvækst",
    cause     = "Årsag - Lange gåture i måneskin medförer en uhensigtsmæssig udsættelse for månens stråler, som beskadiger hovedbunden og forårsager hårvækst i ukontrollabelt omfang på resten af kroppen.",
    symptoms  = "Symptomer - Nedsat fremdrift i vand.",
    cure      = "Behandling - En elektrolysemaskine fjerner hårvæksten og tilbageförer porene til deres normale stadie.",
  },
  king_complex           = {
    name     = "Kongekompleks",
    cause     = "Årsag - Elivs' ånd har taget kontrollen over patienten",
    symptoms   = "Symptomer - Går med farvede lædersko, spiser cheesebrugere og udsætter hofter og knæ for ganske akavede stillinger",
    cure     = "Behandling - En psykiater fortæller patienten hvor tåbelig han ser ud",
  },
  invisibility           = {
    name     = "Usynlighed",
    cause     = "Årsag - Bidt af en radioaktiv (og usynlig) myre",
    symptoms   = "Symptomer - Patienten lider ikke - tværtimod! De udnytter situationen og lurer på deres familie og venner!",
    cure     = "Behandling - En farverig drik fra apoteket gör patienten fuldt synlig igen",
  },
  serious_radiation      = {
    name     = "Alvorlig bestråling",
    cause     = "Årsag - Har forvekslet plutonium-isotoper med tyggegummi",
    symptoms   = "Symptomer - Patienten föler sig meget ukomfortabel",
    cure     = "Behandling - Patienten placeres i en saniteringsbruser og renset fuldstændigt.",
  },
  slack_tongue           = {
    name     = "Slap tunge",
    cause     = "Årsag - Kronisk overivrighed i diskussioner om sæbeoperaer.",
    symptoms   = "Symptomer - Tungen hæver til det femdobbelte.",
    cure     = "Behandling - Tungen bliver placeret i en tungeskærer. Hævelsen fjernes derefter hurtigt, effektivt og smertefuldt.",
  },
  alien_dna              = {
    name     = "Udenjordisk DNA",
    cause     = "Årsag - Patienten er blevet bidt af iler udstyret med intelligent rumvæsenblod.",
    symptoms   = "Symptomer - Er under gradvis forvandling til et rumvæsen, og udvikler et önske om at overtage verdensherredömmet",
    cure     = "Behandling - Alt DNA fjernes mekanisk, renses for rumvæsenceller, og bliver hurtig erstattet",
  },
  fractured_bones        = {
    name     = "Knoglebrud",
    cause     = "Årsag - Fald fra höjder ned på beton",
    symptoms   = "Symptomer - Höje knaselyde og meget lidt bevægelighed på de udsatte steder",
    cure     = "Behandling - Gipsen fjernes ved hjælp af en laserstyret gipsfjerner",
  },
  baldness               = {
    name     = "Ekstremt hårtab",
    cause     = "Årsag - Fortæller lögne og opdigter historier for at forbedre sin popularitet.",
    symptoms   = "Symptomer - Forlegen patient med skinnende pande.",
    cure     = "Behandling - Håret bliver hurtigt smeltet fast til patientens hoved med en smertefuld hårmaskine.",
  },
  discrete_itching       = {
    name     = "Skrabesyge",
    cause     = "Årsag - Små insekter med skarpe tænder.",
    symptoms   = "Symptomer - Patienten klör intenst, og huden slår revner.",
    cure     = "Behandling - En sygeplejeske giver patienten en sirupagtig drik som heler huden og som hindrer flere revner.",
  },
  jellyitis              = {
    name     = "Gelésyndrom",
    cause     = "Årsag - Geletholdig kost og megen motion.",
    symptoms   = "Symptomer - Meget ustabil og falder ofte.",
    cure     = "Behandling - Patienten bliver presset ned i et gelérör i et specielt rum.",
  },
  sleeping_illness       = {
    name     = "Sövnsyge",
    cause     = "Årsag - Forårsaget af overaktive sövnkirtler i ganen.",
    symptoms   = "Symptomer - Stærkt önske om at sove, hvor og når som helst.",
    cure     = "Behandling - En stærk dosis af stimulerende medicin uddelt af en sygeplejerske.",
  },
  pregnancy              = {
    name     = "Graviditet",
    cause     = "Årsag - Forårsaget af strömafbrydelser i bebyggede områder.",
    symptoms   = "Symptomer - Spiser ustandseligt og udvikler en ölmave.",
    cure     = "Behandling - Sprædbanet fjernes ved kejsersnit, vaskes og præsenteres derefter for sin mor.",
  },   -- unused
  transparency           = {
    name     = "Gennemsigtighed",
    cause     = "Årsag - Slikket på folien på gamle yougurtkartoner.",
    symptoms   = "Symptomer - Kroppen bliver gennemsigtig og ækel.",
    cure     = "Behandling - En kölig, farverige drik fra apoteket skulle göre underværker.",
  },
  uncommon_cold          = {
    name     = "Forkölelse",
    cause     = "Årsag - Små smörpartikler i luften.",
    symptoms   = "Symptomer - Rendende næse, hoste og misfarvet slim fra lungerne.",
    cure     = "Behandling - En rigtig stor mundfuld hostesaft fra apoteket medförer öjeblikkelig lindring.",
  },
  broken_wind            = {
    name     = "Forurenende gasser",
    cause     = "Årsag - Löb på en trædemölle umiddelbart efter indtagelse af frokost.",
    symptoms   = "Symptomer - Ubehag hos folk som befinder sig i patientens nærhed.",
    cure     = "Behandling - En stærk blandning af specielle vandatomer der drikkes hurtigt.",
  },
  spare_ribs             = {
    name     = "Spareribs",
    cause     = "Årsag - Patienten har siddet for længe på et koldt gulv.",
    symptoms   = "Symptomer - Ubehagelig fölelse i brystet.",
    cure     = "Behandling - Ribbenene fjernes af to kirurger, og leveres til patienten i en doggybag.",
  },
  kidney_beans           = {
    name     = "Kikærter",
    cause     = "Årsag - patienten har spist isterninger.",
    symptoms   = "Symptomer - Smerte og hyppige ture til toilettet",
    cure     = "Behandling - To kirurger fjerner de ærtelignende parasitter, uden at beröre nyrerne!",
  },
  broken_heart           = {
    name     = "Knust hjerte",
    cause     = "Årsag - Nogen er rigere, yngre og slankere end patienten.",
    symptoms   = "Symptomer - Hysterisk grædende. Blodsprængte fingerspidser efter at have revet feriebilleder i stykker.",
    cure     = "Behandling - To kirurger sprætter brystet op og sætter derefter hjertet forsigtigt sammen, mens de holder vejret.",
  },
  ruptured_nodules       = {
    name     = "Ödelagte nödder",
    cause     = "Årsag - Skihop om vinteren.",
    symptoms   = "Symptomer - Umulig at sidde ned med vedbehag.",
    cure     = "Behandling - To kvalificerede kirurger må fjerne nödderne med forsigtige hænder.",
  },
  tv_personalities       = {
    name     = "Programledersyndrom",
    cause     = "Årsag - Ser TV i dagstimerne.",
    symptoms   = "Symptomer - Forestiller sig at han/hun er programleder på formiddagstv og elsker at introducere madseancen.",
    cure     = "Behandling - En psykiater må overtale patienten til at köbe en radio og sælge fjernsynet.",
  },
  infectious_laughter    = {
    name     = "Smitsom latter",
    cause     = "Årsag - Klassisk komedie på TV.",
    symptoms   = "Symptomer - Ler hjælpelöst hele tiden og gentager dårlige passager som absolut ikke er morsomme.",
    cure     = "Behandling - En kvalificeret psykiater må göre det klart for patienten, at det faktisk er en alvorlig tilstand.",
  },
  corrugated_ankles      = {
    name      = "Böjede ankler",
    cause     = "Årsag - Kört med bus over fartbump.",
    symptoms   = "Symptomer - Skoene passer ikke.",
    cure     = "Behandling - En giftig blanding af urter og krydderier må drikkes for at udrette anklerne.",
  },
  chronic_nosehair       = {
    name     = "Kronisk næsehår",
    cause     = "Årsag - Snöfter med foragt af folk med lavere indlægt.",
    symptoms   = "Symptomer - Så mange næsehår at en grævling kunne bo der.",
    cure     = "Behandling - En ækel, hårfjernende kur som skal drikkes. Fås på apoteket.",
  },
  third_degree_sideburns = {
    name     = "Tredjegrads bakkenbarter",
    cause     = "Årsag - Længes efter 70-erne.",
    symptoms   = "Symptomer - Stort hår, farverigt töj, lange bakkenbarter og glitter.",
    cure     = "Behandling - Psykiatrisk personale må, ved brug af moderne teknikker, overbevise patienten om, at paryk yt.",
  },
  fake_blood             = {
    name     = "Teaterblod",
    cause     = "Årsag - Patienten er ofte udsat for narrestreger.",
    symptoms   = "Symptomer - Rödt blod som fremkommer når der er kontakt med töj.",
    cure     = "Behandling - Eneste måde at behandle dette på er at få en psykiater til at berolige patienten.",
  },
  gastric_ejections      = {
    name     = "Sure opstöd",
    cause     = "Årsag - Stærk krydret mexikansk eller indisk mad.",
    symptoms   = "Symptomer - Gylper karrykylling og tacostykker op..",
    cure     = "Behandling - En sygeplejerske giver patienten en speciel indisk komælk som forhindrer sure opstöd.",
  },
  the_squits             = {
    name     = "Tynd mave",
    cause     = "Årsag - Har spist pizzastykker som har været på gulvet.",
    symptoms   = "Symptomer - Uh. Tror du kender symptomerne.",
    cure     = "Behandling - En klæbrig blanding af kemikalier der skal drikkes for at stabilisere maven.",
  },
  iron_lungs             = {
    name     = "Jernlunger",
    cause     = "Årsag - Forurenet luft indeholdende bly og kebabrester.",
    symptoms   = "Symptomer - Kan lave flammer og råbe höjlydt under vand.",
    cure     = "Behandling - To kirurger blödgör de hårde lunger i operationsstuen.",
  },
  sweaty_palms           = {
    name     = "Svedige håndflader",
    cause     = "Årsag - Har lige været til jobsamtale.",
    symptoms   = "Symptomer - At give hånd til patienten er som at give hånd til en våd svamp.",
    cure     = "Behandling - En pskiater taler med patienten om lidelsen.",
  },
  heaped_piles           = {
    name     = "Hæmorider",
    cause     = "Årsag - Siddet for længe på det kolde gulv.",
    symptoms   = "Symptomer - Patienten föler, at han/hun sidder på en pose sten.",
    cure     = "Behandling - En behagelig, men syrlig væske som löser hæmorideproblemet.",
  },
  gut_rot                = {
    name     = "Dårlig mave",
    cause     = "Årsag - Onkel Georges blanding af hostesaft og whisky.",
    symptoms   = "Symptomer - Ingen hoste, men heller ingen mavesæk.",
    cure     = "Behandling - En sygeplejerske udskriver en række kemikalier som genskaber væggene i mavesækken.",
  },
  golf_stones            = {
    name     = "Golfsten",
    cause     = "Årsag - Udsat for giftige gasser fra golfbolde.",
    symptoms   = "Symptomer - Forvirring og en kraftig skamfölelse.",
    cure     = "Behandling - Stenene fjernes hurtigt og effektivt af to kirurger.",
  },
  unexpected_swelling    = {
    name     = "Uventet hævelse",
    cause     = "Årsag - Hvad som helst uventet.",
    symptoms   = "Symptomer - Hævelse.",
    cure     = "Behandling - Hævelsen må skæres bort af to kirurger.",
  },
  diag_scanner           = { name = "Diag Skanner", },
  diag_blood_machine     = { name = "Diag Blodmaskine", },
  diag_cardiogram        = { name = "Diag löbebånd", },
  diag_x_ray             = { name = "Diag Röntgen", },
  diag_ultrascan         = { name = "Diag Ultraskanner", },
  diag_general_diag      = { name = "Diag Generel", },
  diag_ward              = { name = "Diag Sengeafd.", },
  diag_psych             = { name = "Diag Psykiatri", },
  autopsy                = { name = "Obduktion", },
}


-- Faxes
fax = {
  -- Debug fax
  debug_fax = {
    -- never seen this, must be a debug option of original TH
    -- TODO: make this nicer if we ever want to make use of it
    close_text = "Yes, yes, yes!",
    text1      = "BEST COUNT %d", -- %d
    text2      = "TOTAL PEOPLE IN HOSPITAL %d CHECKING AGAINST %d", -- %d %d
    text3      = "FIGURES  : DOCS %d  NURSES %d  AREA %d  ROOMS %d  PRICING %d", -- %d %d %d %d %d
    text4      = "FACTORS  : DOCS %d  NURSES %d  AREA %d  ROOMS %d  PRICING %d", -- %d %d %d %d %d
    text5      = "CONTRIBN : DOCS %d  NURSES %d  AREA %d  ROOMS %d  PRICING %d PERCENT", -- %d %d %d %d %d
    text6      = "THE FOLLOWING FACTORS ARE ALSO APPLIED",
    text7      = "REPUTATION: %d EXPECTED %d REDUCTION %d", -- %d %d %d
    text8      = "AMENITIES %d PEEPS HANDLED %d REDUCTION %d", -- %d %d %d
    text9      = "DISASTERS %d ALLOWED (MTHS) %d (%d)REDUCTION %d", -- %d %d %d %d
    text10     = "KILLS %d ALLOWED (MTHS) %d (%d) REDUCTION %d", -- %d %d %d %d
    text11     = "PEOPLE THIS MONTH %d", -- %d
  },

  -- Emergency
  emergency = {
    choices = {
      accept = "Ja, jeg kan håndtere dette akkuttilfælde",
      refuse = "Nej, jeg nægter at tage mig af dette akkuttilfælde",
    },
    location                = "Der er sket en ulykke ved %s",
    num_disease              = "Der er %d mennesker med %s som har brug for behandling med det samme.",
    cure_possible_drug_name_efficiency = "Du har den medicin som er nödvendig for at behandle patienterne. Det er %s og medicinen er %d procent effektiv.",
    cure_possible              = "Du har det nödvendige udstyr og de færdigheder som skal bruges for at håndtere akuttilfældet.",
    cure_not_possible_build_and_employ = "Det vil være nödvendigt at bygge %s og ansætte en %s",
    cure_not_possible_build            = "Du mangler %s for at håndtere dette",
    cure_not_possible_employ           = "Du mangler en %s for at kunne håndtere dette",
    cure_not_possible                  = "Du kan ikke behandle denne sygdom i öjeblikket",
    bonus                              = "Hvis du klarer dette akkuttilfælde, vil du modtage en bonus på maksimalt %d. Hvis du derimod fejler, vil det få negative fölger for dit omdömme.",

    locations = {
      "A.Tom's Våbenkælder",
      "Snoppeuniversitetet",
      "Buskerud Hagecenter",
      "Forskningsinstituttet For Farlige Emner",
      "Foreningen For Folkedansende Mænd",
      "Puben Frosk Og Kyr",
      "Hallgeir Juniors Begravelses- og Spritbutik",
      "Mamma-Tai Krydderhus",
      "Berts Varehus For Brugt Petrokemi",
    },
  },

  emergency_result = {
    close_text     = "Klik for at lukke",
    earned_money   = "Af den maksimale bonus på %d, har du tjent %d.",
    saved_people   = "Du reddede %d mennesker af i alt %d.",
  },

  -- Deseace discovered
  disease_discovered_patient_choice = {
    choices = {
      send_home = "Send patienten hjem.",
      wait      = "Få patienten til at vente et stykke tid på hospitalet.",
      research  = "Send patienten til forskningsafdelingen.",
    },
    need_to_build_and_employ = "Hvis du bygger %s og ansætter en %s kan du löse problemet med det samme.",
    need_to_build            = "Du skal bygge %s for at kunne håndtere dette.",
    need_to_employ           = "Ansæt en %s for at hjælpe patienten.",
    can_not_cure             = "Du kan ikke behandle denne sygdom.",
    disease_name             = "Dine ansatte er stödt på et tilfælde af %s.",
    what_to_do_question      = "Hvad skal vi göre med patienten?",
    guessed_percentage_name  = "Dine læger mener, at de ved hvad patienten fejler. Der er %d procent sandsynlighed for at det er %s",
  },

  disease_discovered = {
    close_text          = "Luk.",
    can_cure          = "Du kan behandle denne sygdom.",
    need_to_build_and_employ = "Hvis du bygger %s og ansætter en %s kan du håndtere dette.",
    need_to_build            = "Du skal bygge %s for at håndtere dette.",
    need_to_employ           = "Ansæt en %s for at behandle patienter med denne sygdom.",
    discovered_name          = "Dine læger har oppdaget et tilfælde af %s.",
  },

  -- Epidemic
  epidemic = {
    choices = {
      declare  = "Offentliggör epidemien og betal en böde. Dit omrömme vil blive svækket.",
      cover_up = "Forsög at behandle alle inficerede patienter inden tiden löber ud, og för nogen smittede forlader hospitalet.",
    },

    disease_name             = "Dine læger har opdaget en meget smitsom form for %s.",
    declare_explanation_fine = "Hvis du offentliggör epidemien, skal du betale en böde på %d og dit omdömme lider et knæk, men samtlige patienter bliver vaccineret automatisk.",
    cover_up_explanation_1   = "Hvis du derimod forsöger at holde epidemien skjult, skal du behandle samtlige vaccinerede patienter för sundhedsmyndighederne opdager, hvad der foregår.",
    cover_up_explanation_2   = "Hvis en sundhedsinspektör kommer på besög og finder ud af, at du har forsögt at skjule epidemien, vil han gå drastisk til værks.",
  },

  -- Epidemic result
  epidemic_result = {
    close_text = "Hurra!",

    failed = {
      part_1_name = "Du forsögte at skjule det faktum, at vi stod overfor et smitsomt udbrud af %s.",
      part_2      = "Selvfölgelig var dine medarbejdere i stand til at sprede epidemien til alle hospitalets naboer.",
    },
    succeeded = {
      part_1_name = "Sundhedsinspektören hörte rygter om at dit hospital kæmpede med et alvorligt tilfælde af %s.",
      part_2      = "Han har dog ikke fundet noget, som har kunne bekræfte rygterne.",
    },

    compensation_amount  = "Myndigherne har besluttet at give dig en kompensation på %d for den skade, dit ellers gode rygte har lidt.",
    fine_amount          = "Myndighederne har erklæret en national undtagelsestilstand og forlanger, at du betaler en böde på %d.",
    rep_loss_fine_amount = "Velkommen på forsiden! Dit rygte har fået en ordenligt lussing! Samtidigt får du en böde på %d.",
    hospital_evacuated   = "Sundhedsmyndighederne ser ingen anden mulighed end at evakuere dit hospital.",
  },

  -- VIP visit query
  vip_visit_query = {
    choices = {
      invite = "Send en officiel invitation.",
      refuse = "Afvis besöget med en dårlig undskyldning.",
    },

    vip_name = "%s har ytret et önske om at besöge dit hospital",
  },

  -- VIP visit result
  vip_visit_result = {
    close_text = "Tak fordi du besögte hospitalet.",
    telegram          = "Telegram!",
    vip_remarked_name = "Efter sit besög på dit hospital, udtalte %s fölgende:",
    cash_grant = "Du får %d i kontanter.",
    rep_boost  = "Dit ry i nærområdet har fået en optur.",
    rep_loss   = "Dit ry i nærområdet har taget skade.",

    remarks = {
      [1] = "Det er et meget flot hospital. Næste gang jeg bliver alvorligt syg, vil jeg indlægges der.",
      [2] = "Se det er hvad jeg kalder for et hospital af topklasse!",
      [3] = "Et super hospital, og det er noget jeg ved en del om, for jeg har været indlagt en hel del gange.",
      [4] = "Det er et godt organiseret hospital. Tak fordi jeg måtte komme.",
      [5] = "Hmm. Det er absolut ikke noget dårligt sted, jeg har set.",
      [6] = "Jeg kan godt lide dit charmerende hospital. Forresten, er der nogen som vil med ud at spise indisk?",
      [7] = "Nå, jeg har set værre. Men du kunne göre en lang række forbedringer.",
      [8] = "Åh, min kære tid. Det her er ikke det sted man går hen, hvis man föler sig dårlig.",
      [9] = "Et helt normalt hospital, for at være ærlig. Jeg havde forventet noget mere.",
      [10] = "Hvad laver jeg egentlig her?! Det er jo værre end en fire timers opera!",
      [11] = "Det var ækelt! Kalder du det her et hospital?! Det ligner mere en svinesti!",
      [12] = "Jeg er træt af at være en offentlig person, og træt af at skulle besöge steder som dette stinkende hul! Jeg siger op!.",
      [13] = "Föj for et syn! Dette hospital skal jeg nok få lukket ned!",
      [14] = "Jeg har aldrig set magen. Det er en skandale!",
      [15] = "Jeg er chokeret! Du kan ikke kalde dette et hospital! Jeg går ud og tager mig en stærk drink!",
    },
  },

  -- Diagnosis failed
  diagnosis_failed = {
    choices = {
      send_home   = "Send patienten hjem",
      take_chance = "Tag chancen med den mest sandsynlige diagnose.",
      wait        = "Få patienten til at vente mens du bygger flere diagnoserum.",
    },
    situation = "Vi har prövet alle vores diagnoserum på denne patient, men vi er ikke helt sikre på, hvad patienten fejler.",
    what_to_do_question = "Hvad skal vi göre med patienten?",
    partial_diagnosis_percentage_name = "Det er %d procent sikkert at patienten har en type af %s, men hvis vi tager fejl, kan det få alvorlige konsekvenser for patienten.",
  },
}

-- Queue window
queue_window = {
  num_in_queue       = "Antal ventende",
  num_expected       = "Yderligere på vej",
  num_entered        = "Antal besög",
  max_queue_size     = "Maks kö",
}

-- Dynamic info
dynamic_info = {
  patient = {
    actions = {
      dying                       = "Döende",
      awaiting_decision           = "Venter på din beslutning",
      queueing_for                = "I kö til %s", -- %s
      on_my_way_to                = "På vej til %s", -- %s
      cured                       = "Helbredt!",
      fed_up                      = "Irriteret, forlader hospitalet",
      sent_home                   = "Sendt hjem",
      sent_to_other_hospital      = "Henvist til et andet hospital",
      no_diagnoses_available      = "Ikke flere diagnosemuligheder",
      no_treatment_available      = "Ingen behandling er mulig - Jeg går hjem",
      waiting_for_diagnosis_rooms = "Venter på du byggger flere diagnoserum",
      waiting_for_treatment_rooms = "Venter på du bygger et behandlingsrum",
      prices_too_high             = "Prisene er for höje - Jeg går hjem",
      epidemic_sent_home          = "Sendt hjem af inspektör",
      epidemic_contagious         = "Jeg er smittebærende",
    },
    diagnosed                   = "Diagnose: %s", -- %s
    guessed_diagnosis           = "Gættet diagnose: %s", -- %s
    diagnosis_progress          = "Diagnoseproces",
    emergency                   = "Akut: %s", -- %s (disease name)
  },
  vip                           = "Besögende VIP",
  health_inspector              = "Sundhedsinspektör",

  staff = {
    psychiatrist_abbrev         = "Psyk.",
    actions = {
      waiting_for_patient         = "Venter på patient",
      wandering                   = "Vandrer rundt",
      going_to_repair             = "Skal reparere %s", -- %s (name of machine)
    },
    tiredness                   = "Udbrændthed",
    ability                     = "Evner", -- unused?
  },

  object = {
    strength                    = "Udholdenhed: %d", -- %d (max. uses)
    times_used                  = "Timer brugt: %d", -- %d (times used)
    queue_size                  = "Kölængde: %d", -- %d (num of patients)
    queue_expected              = "Forventet kölængde: %d", -- %d (num of patients)
  },
}


introduction_texts = {
  level17 =
    "Dette er sidste advarsel - hold öje med dit omdömme - det er det, som tiltrækker patienter til dit hospital. " ..
    "Hvis der ikke dör for mange patienter og du samtidig holder resten af patienterne i nogenlunde godt humör, skulle denne bane ikke være noget problem.//" ..
    "Nu må du klare dig selv. Held og lykke!",
  level1 =
    "Velkommen til dit förste hospital!//" ..
    "Du kan komme godt fra start ved at ved at få placeret en reception, bygge en lægekonsultation og ansætte en læge og en receptionist. " ..
    "Derefter kan du åbne hospitalet, og de første patienter vil derefter begynde at ankomme til hospitalet." ..
    "Det vil være fornuftigt at bygge en psykiatri rimelig hurtigt og ansætte en læge med speciale i psykiatri. " ..
    "Et apotek og en sygeplejerske er essentielle for at helbrede dine patienter. Mange sygdomme behandles nemlig med medicin. " ..
    "Læg mærke til hvis der er mange tilfælde af opsvulmet hoved - et pumperum kan klare opgaven. " ..
    "For at gennemföre banen skal du helbrede mindst 10 patienter og sörge for, at dit omdömme ikke dykker under 200. ",
  level9 =
    "Efter du har fyldt ministerens bankkonto op og betalt for hans nye limousine, kan du nu koncentrere dig om at lave et omsorgsfuldt, velfungerende hospital for de trængende. " ..
    "Du må forvente at möde en række problemer her." ..
    "Hvis du har nok lokaler og flinke ansatte, vil du sikkert få styr på banens udfordringer. " ..
    "Dit hospital skal have en værdi af 200,000, og du skal have mindst 400,000 i banken. " ..
    "Mindre kan ikke göre det.",
  level2 =
    "Der er store problemer med sygdomme i dette område. " ..
    "Byg hospitalet med henblik på at behandle flere patienter og anlæg en forskningsafdeling. " ..
    "Husk at holde hospitalet rent og stræb efter at få så höjt et omdömme som muligt - hvis du vil kunne håndtere sygdomme som slap tunge, bliver det nödvendigt at bygge en tungeklinik. " ..
    "Du kan også bygge et löbebånd for at forbedre diagnosticeringen. Disse rum er först tilgængelige, når du har forsket i området i din forskningsafdeling. " ..
    "Du kan udvide hospitalet så du får mere plads at bygge på - brug oversigtskortet til dette " ..
    "Stræb efter at få et omdömme på 300 og en banksaldo på 10,000, samt helbrede mindst 40 patienter. ",
  level7 =
    "Her vil du være under overvågning af sundhedsmyndighederne, så husk at få det til at se ud som om du tjener kassen samtidig med at du opbygger et godt omdömme. " ..
    "Vi kan ikke holde til unödvendige dödsfald - de er dårlige for virksomheden. " ..
    "Vær sikker på at dit personale er i tip-top form, og at du har alt det udstyr, de har brug for. " ..
    "Opbyg dit omdömme til 600, og få 200,000 ind på din bankkonto.",
  level5 =
    "Dette bliver et travlt hospital, hvor du skal håndtere en lang række sager. " ..
    "Alle læger kommer direkte fra fakultetet, så det er vitalt, at du får bygget et undervisningsrum og uddanner lægerne så de bliver dygtigere, hurtigere og gerne så de får et speciale eller to. " ..
    "Du har kun tre konsulenter til at undervise dit uerfarende personale med, så hold dem glade. " ..
    "Hold for öje, at hospitalet er bygget på San Androids geologiske undergrund. " ..
    "Der er derfor en evig risiko for, at der kommer jordskælv. " ..
    "Jordskælv kan forårsage betydlig skade på dine maskiner og påvirke effektiviteten på dit hospital. " ..
    "Få dit omdömme op på 400 og din bankbalance op på 50,000 for at gennemföre banen. Du skal også helbrede 200 patienter.",
  level4 =
    "Hold alle dine patienter glade, få dem hurtigt igennem systemet og hold dödstallet så lavt som muligt." ..
    "Dit omdömme er på spil, sörg for at have et så godt omdömme som muligt." ..
    "Lad være med at fokusere for meget på pengene - de skal nok rulle ind i takt med dit stigende omdömme. " ..
    "Det vil være muligt for dig at undervise dine læger, så de kan udvikle deres evner og blive endnu hurtigere. " ..
    "Undervisningen varetages af konsulenter. Hvis de har særlige færdigheder som psykiater eller kirurg, vil deres elever med tiden også blive oplært i disse færdigheder. Og det kan de hurtigt få brug for, når patienter med mere krævende sygdomme begynder at ankomme. " ..
    "Opnå et omdömme på mere end 500.",
  level14 =
    "Der er lige en udfordring mere - det fuldstændigt uregerlige hospital. " ..
    "Hvis det lykkedes for dig at göre dette hospital til en succes, vil du være en mester af mestrene. " ..
    "Men forvent ikke, at du kan tage den på rutinen, for dette er den stöste udfordring, du nogensinde vil möde. " ..
    "Held og lykke!",
  level15 =
    "Sådan, det er det mest basale, som holder et hospital sammen.//" ..
    "Dine læger får brug for al den hjælp de kan få til at diagosticere patienterne. Du kan hjælpe dig ved at" ..
    "bygge andre diagnose faciliteter, så som et generel diagnoserum.",
  level8 =
    "Det er op til dig at skabe det mest effektive og produktive hospital som muligt. " ..
    "Folk fra dette område er ret velhavende, så pres dem for så mange penge som muligt. " ..
    "Husk: At helbrede folk er meget rart, men du har VIRKELIG BRUG FOR de penge det giver." ..
    "Flå disse patienter indtil selv Stein Bagger ville få moralske skrubler! " ..
    "Opnå et massivt overskud på 300,000 for at gennemföre denne bane.",
  level13 =
    "Dine fantastiske evner til at administrere et hospital, er blevet bemærket af en speciel hemmelig afdeling under hemmelige specielle afdelinger. " ..
    "De har en speciel bonus til dig; der er et rotteproblem på et hospital, som mangler en kærlig hånd. " ..
    "Du skal skyde så mange rotter som muligt för pedellerne kan rydde op i skidtet. " ..
    "Tror du, at du kan klare opgaven?",
  level16 =
    "Når du har diagnosticeret nogle af patienterne, bliver du nödt til at bygge behandlingsfaciliteter og klinikker til at helbrede dem - en godt sted at begynde med" ..
    "er et apotek. Du skal bruge en sygeplejerske til at udlevere medicinen.",
  level6 =
    "Brug al din viden til at udvikle et velfungerende og komfortabelt hospital, som kan skabe et sundt overskud og håndtere alle former for sygdomme, som samfundet smider efter det. " ..
    "Du skal være opmærksom på, at atmosfæren i dette område er perfekt til at bære infektioner og sygdomme. " ..
    "Med mindre du holder dit hospital helt rent, risikerer du, at der udbryder epidemier blandt patienterne. " ..
    "Tjen 150,000 og forög hospitalets samlede værdi til 140,000.",
  level12 =
    "Du möder nu udfordringen over dem alle. " ..
    "Ministeriet er imponeret over dine succeser og har derfor et top-job til dig: De vil have dig til at bygge det ultimative hospital, hvor du skal tjene en pokkers masse penge og have et skyhöjt omdömme. " ..
    "Det forventes, at du köber alle bygninger, helbreder alle sygdomme (og vi mener alle!) og opnår banens mål og priser. " ..
    "Klar til udfordringen?" ..
    "Tjen 650,000, helbred 750 personer, og få et omdömme på 800 for at gennemföre banen.",
  level3 =
    "Du vil denne gang skulle bygge dit hospital i et velhavende kvarter. " ..
    "Sundhedsmyndighederne holder öje med dig for at sikre, at du skaber et overskud her. " ..
    "Du begynder med et godt omdömme, men så snart hospitalet er åbent, skal du fokusere på at få tjent så mange penge som muligt. " ..
    "Der er også stor sandsynlighed for akuttilfælde. " ..
    "Disse indeholder et stort antal patienter, som ankommer samtidig og som alle har den samme sygdom. " ..
    "Hvis du helbreder dem indenfor tidsgrænsen, forbedrer det dit omdömme og modtager en stor bonus. Når du ikke at helbrede dem inden tiden löber ud, dör patienterne og dit omdömme falder. " ..
    "Sygdomme som kongekomplekset kan forekomme, og du bör bygge en operationsstue samt et sengeafsnit i nærheden af operationsstuen. " ..
    "Tjen 20,000 for at gennemföre banen.",
  level10 =
    "Såvel som at kunne behandle alle former for sygdomme, vil Sundhedsmyndighederne gerne have, at du bruger noget tid på at forske i effektiviteten af din medicin. " ..
    "Der har været nogle klager fra Foreningen af Syge, de syges vagthund. Så for at holde dit omdömme höjt skal du sörge for, at din medicin er effektiv. " ..
    "Du skal også sikre dig, at dit hospital er over gennemsnittet. Hold dödstallet så lavt som muligt" ..
    "Et lille tip er at du holder lidt plads fri til et gelérör. " ..
    "Udvikl al din medicin til mindst 80% i effektivitet og få et omdömme på 650 og en bankbeholdning på 500,000 for at gennemföre banen. ",
  level11 =
    "Du har nu fået chancen for at bygge det ultimative hospital. " ..
    "Dette er et ekstremt velhavende område, hvor Sundhedsmyndighederne gerne vil sig, at der opföres det bedst mulige hospital. " ..
    "Vi forventer, at du tjener kassen, har et skyhöjt omdömme og håndterer alle uventede situationer. " ..
    "Dette er en vigtig opgave." ..
    "Du skal være lavet af noget specielt for at dette skal lykkedes. " ..
    "Bemærk, at en UFO er set i området. Så forbered dit personale på uventet besög. " ..
    "Dit hospital skal være mindst 240,000 værd, og du skal have mindst 500,000 i banken samt et omdömme på 700 för syndhedsmyndighederne er tilfredse.",
  level18 = "",
}

-- Miscellangelous
-- Category of strings that fit nowhere else or we are not sure where they belong.
-- If you think a string of these fits somewhere else, please move it there.
-- Don't forget to change all references in the code and other language files.
misc = {
  grade_adverb = {
    mildly     = "Mildt",
    moderately = "Moderat",
    extremely  = "Ekstremt",
  },
  done  = "Færdig",
  pause = "Pause",

  send_message     = "Beskeden er sendt til: %d", -- %d (player number)
  send_message_all = "Beskeden er sendt til alle",

  save_success = "Gemt med success",
  save_failed  = "Mislykkedes at gemme",

  hospital_open = "Åbent hospital",
  out_of_sync   = "Spillet er ikke synkroniseret",

  load_failed  =  "Indlæsning fejlede",
  low_res      = "Lav oplösning",
  balance      = "Balance fil: ",

  mouse        = "Mus",
  force        = "Styrke",
}

----- Old but strings that failed with previous setup
progress_report.quite_unhappy = "Folk er ret triste. "
progress_report.header = "Progessionsrapport"
progress_report.very_unhappy = "Folk er meget triste. "
progress_report.more_drinks_machines = "Opsæt flere sodavandsautomater. "
progress_report.too_cold = "Det er alt for koldt. Placer flere radiatorer eller skru op for varmen. "
progress_report.too_hot = "Juster varmen. Det er alt for varmt. "
progress_report.percentage_pop = "% population"
progress_report.win_criteria = "Kriterier for at vinde"

debug_patient_window.caption = "Fejlfindingspatient"
tooltip.casebook.cure_requirement.hire_staff_old = "Du skal ansætte en %s  for at kunne håndtere denne sygdom"
tooltip.casebook.cure_type.unknown = "Du kan endnu ikke behandle denne sygdom"
tooltip.bank_manager.interest_rate = "Årlig rente"
tooltip.calls_dispatcher.assigned = "Denne box er afkrydset hvis nogen har fået den pågældende opgave tildelt."
tooltip.calls_dispatcher.task = "Liste over opgaver - Klik på en opgave for at se vinduet over tildelt personale og scroll til opgaven"
tooltip.calls_dispatcher.close = "Luk kald på afsender vinduet"

adviser.level_progress.halfway_lost = "Du er omkring halvejs mod at tabe denne bane."
adviser.level_progress.dont_kill_more_patients = "Du har ikke råd til at lade flere patienter dö!"
adviser.level_progress.another_patient_killed = "Åh nej! Du har dræbt endnu en patient. Det giver samlet %d dödsfald."
adviser.level_progress.halfway_won = "Du er halvejs mod at vinde denne bane."
adviser.level_progress.close_to_win_increase_value = "Du er tæt på at vinde banen. Forög hospitalets værdi med %d."
adviser.level_progress.financial_criteria_met = "Du har opnået de finatielle kriterier for denne bane. Nu skal du holde din balance over %d, imens du skal sikre dig at dit hospital körer som smurt"
adviser.level_progress.nearly_won = "Du er meget tæt på at gennemföre banen."
adviser.level_progress.hospital_value_enough = "Hold hospitalets værdi over %d og arbejd med de andre problemer for at vinde banen."
adviser.level_progress.another_patient_cured = "Meget flot - endnu en patient helbredt. Det er samlet %d patienter."
adviser.level_progress.three_quarters_lost = "Du er tre fjerdedele fra at tabe runden."
adviser.level_progress.reputation_good_enough = "Okay, dit ry er godt nok for at kunne gennemföre runden. Hold det over %d og arbejd med de andre problemer for at vinde runden."
adviser.level_progress.cured_enough_patients = "Du har kureret nok patienter, men du skal foröge dit hospitals værdi for at vinde runden."
adviser.level_progress.nearly_lost = "Du er meget tæt på at vinde runden."
adviser.level_progress.improve_reputation = "Du skal forbedre dit ry med %d for at have en chance for at vinde runden."
adviser.level_progress.three_quarters_won = "Du er tre fjerdedele væk fra at vinde runden."

adviser.praise.many_benches = "Der er rigelig med siddeplads. Flot arbejde!"
adviser.praise.many_plants = "Smukt. Du har masser af planter. Dine patienter sætter pris på det."
adviser.praise.plants_are_well = "Hvor dejligt! Du tager dig rigtig godt af dine planter. Smukt."
adviser.praise.few_have_to_stand = "Der er næsten ingen der skal stå op på dit hospital mens de venter. Det sætter dine patienter pris på det."
adviser.praise.plenty_of_benches = "Der er fornuftigt med siddepladser, så det er ikke et problem."
adviser.praise.plants_thriving = "Meget godt. Dine planter trives. De ser fantastiske ud. Bliv ved med det, så kan du måske vinde et trofæ for dem."
adviser.praise.patients_cured = "%d patienter helbredt."

adviser.surgery_requirements.need_surgeons_ward_op = "Du skal ansætte to kirurger og bygge et sengeafsnit og en operationsstue för du kan udföre operationer."
adviser.surgery_requirements.need_surgeon_ward = "Du mangler stadigt at ansætte en kirurg og bygge et sengeafsnit för du kan udföre operationer."
adviser.vomit_wave.started = "Der ser ud til du har en mavevirus på dit hospital. Hvis hospitalet var renere var det ikke sket. Måske skulle du ansætte flere pedeller."
adviser.vomit_wave.ended = "Puha! Der ser ud til mavevirussen er döet ud. Hold dit hospital rent for fremtiden."

adviser.room_requirements.research_room_need_researcher = "Kun læger med speciale i forskning kan arbejde i forskningsrummet."
adviser.room_requirements.op_need_another_surgeon = "Du mangler stadigt at ansætte en kirurg mere för operationsstuen er brugbar."
adviser.room_requirements.op_need_ward = "Du skal bygge et sengeafsnit så patienterne kan hvile sig för de skal opereres."
adviser.room_requirements.reception_need_receptionist = "Du skal ansætte en receptionist til at tage imod dine patienter."
adviser.room_requirements.psychiatry_need_psychiatrist = "Du skal ansætte en psykiater, nu da du har bygget en psykiatri."
adviser.room_requirements.pharmacy_need_nurse = "Du skal ansætte en sygeplejerske til at passe apoteket."
adviser.room_requirements.ward_need_nurse = "Du skal ansætte en sygeplejerske til at arbejde på sengeafsnittet."
adviser.room_requirements.op_need_two_surgeons = "Ansæt to kirurger for at kunne udföre operationer."
adviser.room_requirements.training_room_need_consultant = "Du skal ansætte en konsulent til at undervise i undervisningslokalet."
adviser.room_requirements.gps_office_need_doctor = "Du skal ansætte en læge til at arbejde i lægekonsultationen."

confirmation.maximum_screen_size = "Skærmopløsningen du har valgt er større end 3000 x 2000. Større opløsninger kan bruges men vil kræve bedre hardware for at køre med en spilbar FPS. Er du sikker på du vil fortsætte?"
confirmation.music_warning = "Før du  vælger at bruge mp3'er til musikken i spillet, har du brug for smpeg.dll eller lignende til dit styresystem, ellers vil du ikke have musik i spillet. Vil du fortsætte?"
menu_options_wage_increase.deny = "    AFVIS "
menu_options_wage_increase.grant = "    TILLAD "
tooltip.audio_window.audio_button = "Slå alle lyde til og fra i spillet "
tooltip.audio_window.audio = "Slå til og fra"
tooltip.options_window.folder = "Mappeindstillinger"
tooltip.options_window.customise = "Flere indstillinger som du kan ændre for at tilpasse din spiloplevelse."
tooltip.update_window.download = "Gå til downloadsiden for den nyeste version af CorsixTH"
tooltip.update_window.ignore = "Ignorer denne opdatering for nu. Du vil blive påmindet igen næste gang du åbner CorsixTH"
tooltip.folders_window.browse_font = "Led efter en anden skrifttype fil"
tooltip.folders_window.screenshots = "Normalt er skærmbilleder gemt i samme mappe som konfigurationsfilen. Hvis du gerne vil have skærmbilleder gemt et andet sted, skal du blot navigere til den pågældende mappe."
tooltip.folders_window.reset_to_default = "Gendan biblioteket til standard placeringen ( %1% )"
tooltip.folders_window.back = "Luk denne menu og gå tilbage til indstillinger"
tooltip.folders_window.browse = "Find placering af mappe"
tooltip.folders_window.browse_screenshots = "Find en anden mappe til dine skærmbilleder"
tooltip.folders_window.browse_music = "Find en anden mappe til dine lydfiler"
tooltip.folders_window.no_font_specified = "Du har ikke valgt en skrifttype-placering endnu!"
tooltip.folders_window.not_specified = "Du har ikke valgt en mappeplacering endnu!"
tooltip.folders_window.browse_saves = "Find en anden mappe til din gemte spil"
tooltip.folders_window.default = "Standard lokation"
tooltip.folders_window.theme_hospital_install = "Placeringen af den originale Theme Hospital installation som kræves for at køre CorsixTH"
tooltip.customise_window.back = "Luk denne menu og gå tilbage til indstillinger"
tooltip.customise_window.movies = "Global film kontrol, dette vil tillade dig at deaktivere alle film"
update_window.caption = "Ny opdatering klar!"
update_window.new_version = "Ny Version:"
update_window.current_version = "Nuværende Version:"
update_window.download = "Gå til downloadsiden"
update_window.ignore = "Spring over og gå til hovedmenu"
errors.disable_fractured_bones_females = "NOTE: Animationen for kvindelige patienter med brækkede knogler er ikke perfekt"
folders_window.theme_hospital_install = "TH Data"
folders_window.music_location = "Vælg mappen du vil bruge til dit musik"
folders_window.audio_music = "MP3'er"
folders_window.caption = "Mappe placeringer"
folders_window.screenshots = "Skærmbilleder"
folders_window.unicode_font = "Skrifttype"
folders_window.savegames = "Gemte spil"
folders_window.back = "Tilbage"
folders_window.savegames_location = "Vælg mappen du vil bruge til dine gemte spil"
folders_window.screenshots_location = "Vælg mappen du vil bruge til dine skærmbilleder"
customise_window.enable_avg_contents = "Average contents"
customise_window.option_on = "Til"
customise_window.allow_user_actions_while_paused = "Byggeproces sat på pause"
customise_window.option_off = "Fra"
customise_window.play_intro = "Afspil Introfilmen"
customise_window.caption = "Brugerdefineret indstillinger"
customise_window.back = "Tilbage"
customise_window.movies = "Global film kontrol"
customise_window.alien_dna_only_by_emergency = "Fremmede patienter"
customise_window.disable_fractured_bones_females = "Brækkede knogler"
options_window.folder = "Mapper"
options_window.customise = "Tilpasse"
audio_window.audio = "Global Lyd"
menu_options.twentyfour_hour_clock = "  24-TIMERS UR  "
menu_options.wage_increase = "  LØN ANMODNING"
install.ok = "OK"
install.cancel = "Anullér"
adviser.research.drug_improved_1 = "%s medicin er blevet forbædret af din forskningsafdeling."
adviser.warnings.researcher_needs_desk_1 = "En Forsker har brug for et bord til at arbejde ved."
adviser.warnings.nurse_needs_desk_1 = "Hver Sygeplejerske har brug sit eget bord til at arbejde fra."
adviser.warnings.no_desk_5 = "Nu er det ved at være på tide, du burde snart se patienter ankomme!"
adviser.warnings.no_desk_4 = "En receptionist skal have sit eget bord for at tage imod nye patienter"

-------------------------------------------------------------------------------
--   Multiplayer (network play): the room, game options, auctions, bots and the rest
--   of the multiplayer windows. Translated from english.lua; the keys
--   missing here show in English.
-------------------------------------------------------------------------------
hotkey_window.ingame_mp_chat = "Multiplayer-chat"
hotkey_window.ingame_mp_next_hospital = "Næste hospital (MP)"
hotkey_window.ingame_mp_own_hospital = "Eget hospital (MP)"
main_menu.multiplayer = "Multiplayer"
map_editor_window.pages.camera_n = "Kamera %d"
map_editor_window.pages.heliport_n = "Helikopterplads %d"
map_editor_window.pages.player = "Spiller %d"
menu.map_size = "KORTSTÖRRELSE"
menu_map_size.size = "  NYT KORT %d x %d  "
menu_player_count.players_5 = "  5 SPILLERE  "
menu_player_count.players_6 = "  6 SPILLERE  "
menu_player_count.players_7 = "  7 SPILLERE  "
menu_player_count.players_8 = "  8 SPILLERE  "
multiplayer_window.add_assistant_short = "+ Tilföj assistent"
multiplayer_window.add_bot = "venter på en spiller... (klik: tilföj en bot)"
multiplayer_window.ask_amount = "Belöb: $%d"
multiplayer_window.ask_asked = "Spurgt. Venter på svar."
multiplayer_window.ask_balance_line = "Spillerens saldo: $%d."
multiplayer_window.ask_button = "Spörg"
multiplayer_window.ask_caption = "Bed %s om penge"
multiplayer_window.ask_decline = "Afvis"
multiplayer_window.ask_declined_note = "%s afviste at sende dig $%d."
multiplayer_window.ask_line = "%s beder dig om $%d."
multiplayer_window.ask_money = "Spörg en spiller"
multiplayer_window.ask_no_money_asker_note = "%s kunne ikke betale dig."
multiplayer_window.ask_no_money_note = "Du kan ikke betale $%d."
multiplayer_window.ask_pay = "Betal $%d"
multiplayer_window.ask_sent_note = "Du bad om $%d fra %s. Venter på svar."
multiplayer_window.ask_staff_caption = "Anmodning fra %s"
multiplayer_window.ask_staff_line = "%s beder dig om denne medarbejder:"
multiplayer_window.ask_staff_for_line = "Til %s, rummet %s:"
multiplayer_window.ask_staff_send = "Send"
multiplayer_window.ask_staff_keep = "Behold"
multiplayer_window.ask_staff_sent_note = "Du bad %s om %s. Venter på svar."
multiplayer_window.ask_staff_declined_note = "%s beholder %s."
multiplayer_window.ask_staff_button = "Anmod om"
multiplayer_window.ask_staff_price_banner = "DE BETALER DIG: $%d, kun hvis du sender"
multiplayer_window.ask_staff_confirm_free = "Bede %s om at sende dig %s, gratis?"
multiplayer_window.ask_staff_confirm_price = "Bede %s om at sende dig %s for $%d? Du betaler kun, hvis vedkommende bliver sendt."
multiplayer_window.assistant_named = "%s (assistent for %s)"
multiplayer_window.assistant_starting = "starter..."
multiplayer_window.assistant_no = "nej"
multiplayer_window.assistant_yes = "ja"
multiplayer_window.assistants_caption = "Assistent"
multiplayer_window.auction_back = "Tilbage til auktionen"
multiplayer_window.auction_bid = "Byd $%d"
multiplayer_window.auction_borrow_tooltip = "Lån $5,000 af banken"
multiplayer_window.auction_close = "Luk"
multiplayer_window.auction_dropped = "Du faldt fra."
multiplayer_window.auction_going_once = "Förste gang..."
multiplayer_window.auction_going_twice = "Anden gang..."
multiplayer_window.auction_leader = "Höjeste bud: $%d, %s"
multiplayer_window.auction_leading = "Du förer. Vent på de andre."
multiplayer_window.auction_loan = "$%d, lån $%d"
multiplayer_window.auction_loan_note = "Banken lånte dig $%d til at betale for grund %d."
multiplayer_window.auction_loan_tooltip = "Din saldo og dit banklån"
multiplayer_window.auction_no_money = "Du har ikke råd til næste bud."
multiplayer_window.auction_no_money_loan = "Du har ikke råd til næste bud: lån penge med + nedenfor."
multiplayer_window.auction_not_paid = "Grund %d blev ikke solgt: %s kunne ikke betale buddet på $%d."
multiplayer_window.auction_not_sold = "Grund %d blev ikke solgt."
multiplayer_window.auction_out = "ude"
multiplayer_window.auction_pass = "Udgå"
multiplayer_window.auction_paused = "Spillet står stille under auktionen."
multiplayer_window.auction_price = "Pris $%d, hvert bud $%d mere"
multiplayer_window.auction_repay_tooltip = "Betal $5,000 af lånet tilbage"
multiplayer_window.auction_sold = "Grund %d solgt til %s for $%d."
multiplayer_window.auction_started = "%s vil have grund %d. Andre spillere vil måske også have den: den går til auktion."
multiplayer_window.auction_title = "Grundauktion: grund %d"
multiplayer_window.auction_wants = "%s vil köbe den markerede grund."
multiplayer_window.auction_bid_more = "Hvert bud er $%d mere."
multiplayer_window.auction_winning = "Vindende byder"
multiplayer_window.auction_wait = "Auktion i gang, vent venligst..."
multiplayer_window.auction_watching = "Din jord grænser ikke op til denne grund."
multiplayer_window.auctions_all = "Alle grunde"
multiplayer_window.auctions_caption = "Grundauktioner"
multiplayer_window.auctions_near = "Omstridte"
multiplayer_window.auctions_none = "Fra"
multiplayer_window.back = "Tilbage"
multiplayer_window.back_to_lobby = "Tilbage til lobbyen"
multiplayer_window.bot_named = "%s (%s)"
multiplayer_window.bot_remove = "   klik: fjern"
multiplayer_window.bot_kind_easy = "let bot"
multiplayer_window.bot_kind_normal = "normal bot"
multiplayer_window.bot_kind_hard = "svær bot"
multiplayer_window.bot_menu_easy = "Let"
multiplayer_window.bot_menu_normal = "Normal"
multiplayer_window.bot_menu_hard = "Svær"
multiplayer_window.bot_starting = "en bot starter..."
multiplayer_window.caption = "Multiplayer"
multiplayer_window.cert_changed_help = "Certifikatet fra %s er ikke det, spillet huskede fra sidste gang. Enten er serveren sat op igen, eller også er nogen mellem dig og serveren. Spillet oprettede ikke forbindelse. Hvis du ved, at serveren har et nyt certifikat, så slet dens linje i %s og opret forbindelse igen."
multiplayer_window.chat_private_in = "%s (til dig): %s"
multiplayer_window.chat_private_out = "Til %s: %s"
multiplayer_window.chat_team_in = "%s (til holdet): %s"
multiplayer_window.chat_team_out = "Til holdet: %s"
multiplayer_window.chat_to = "Til %s:"
multiplayer_window.chat_to_all = "Til alle:"
multiplayer_window.chat_to_team = "Til holdet:"
multiplayer_window.chat_to_allies = "Til allierede:"
multiplayer_window.chat_allies_in = "%s (til allierede): %s"
multiplayer_window.chat_allies_out = "Til allierede: %s"
multiplayer_window.choose_level_first = "Vælg først en bane eller et gemt spil."
multiplayer_window.clear_destroyed_room = "Ryd det ödelagte rum væk for $%d? Pladsen er så fri til noget andet."
multiplayer_window.colour_names[1] = "Gul"
multiplayer_window.colour_names[2] = "Röd"
multiplayer_window.colour_names[3] = "Lilla"
multiplayer_window.colour_names[4] = "Hvid"
multiplayer_window.colour_names[5] = "Grön"
multiplayer_window.colour_names[6] = "Blå"
multiplayer_window.colour_names[7] = "Turkis"
multiplayer_window.colour_names[8] = "Sort"
multiplayer_window.connect = "Forbind"
multiplayer_window.connecting = "Forbinder til %s..."
multiplayer_window.continue_save = "Fortsæt: %s"
multiplayer_window.continuing = "gemt %s"
multiplayer_window.create = "Opret"
multiplayer_window.data_mismatch_help = "Denne servers Theme Hospital-filer er fra en anden udgave af spillet end dine (banerne og multiplayer-kortene er forskellige), og spil med begge ville ikke forblive ens. Peg CorsixTH på den samme udgave som serverens (Indstillinger, Mappeindstillinger, Theme Hospital-placering), for eksempel GOG-versionen, og forbind igen."
multiplayer_window.demo_not_supported = "Du bruger demoversionen af Theme Hospital. Denne server starter hvert spil fra sin egen kopi af det fulde spil, som demoen ikke kan åbne. For at spille online skal du pege OpenTH på det fulde spil (GOG, Steam, EA-appen eller den originale cd) under Indstillinger, Mappeindstillinger, Theme Hospital-placering, og forbinde igen."
multiplayer_window.disconnect = "Afbryd"
multiplayer_window.download = "Hent %s fra GitHub"
multiplayer_window.emergency_refused = "At afvise nödsituationen kostede hospitalet %d omdömme."
multiplayer_window.encrypted = "Krypteret forbindelse (TLS)"
multiplayer_window.every_plot_auctioned = "alle grunde på auktion"
multiplayer_window.game_options = "Spilindstillinger"
multiplayer_window.get_version = "Hent serverens version af spillet (%s)"
multiplayer_window.goal_limit = "grænse:"
multiplayer_window.goal_other.balance = "%s: saldo (%s $%d), nu $%d"
multiplayer_window.goal_other.num_cured = "%s: helbredte patienter (%s %d), indtil nu %d"
multiplayer_window.goal_other.percentage_cured = "%s: helbredte patienter (%s %d%%), nu %d%%"
multiplayer_window.goal_other.percentage_killed = "%s: döde patienter (%s %d%%), nu %d%%"
multiplayer_window.goal_other.reputation = "%s: omdömme (%s %d), nu %d"
multiplayer_window.goal_other.value = "%s: hospitalets værdi (%s $%d), nu $%d"
multiplayer_window.goal_target = "mål:"
multiplayer_window.goals_done = "nået"
multiplayer_window.goals_failed_other = "%s har ikke nået denne banes mål. Hjælp med at komme på fode igen inden udgangen af næste år (penge eller personale), ellers taber hele holdet."
multiplayer_window.goals_failed_team = "Dit hospital har ikke nået denne banes mål. Kom på fode igen inden udgangen af næste år, ellers taber hele holdet. De andre spillere kan sende dig penge eller personale."
multiplayer_window.goals_failing = "fejler"
multiplayer_window.goals_open = "-"
multiplayer_window.goals_reached_loan = "Dit hospital opfylder alle denne banes mål, men skylder stadig banken $%d. Betal lånet tilbage (klik på dine penge nederst), så tæller de som nået."
multiplayer_window.goals_reached_other = "%s har nået denne banes mål. Mangler stadig: %s."
multiplayer_window.goals_reached_team = "Dit hospital har nået denne banes mål! Mangler stadig: %s."
multiplayer_window.goals_recovered = "%s fejler ikke længere denne banes mål."
multiplayer_window.helpers_off = "Allierede bots bygger: fra"
multiplayer_window.helpers_on = "Allierede bots bygger: til"
multiplayer_window.hold_left = "Spillet fortsætter senest om %s."
multiplayer_window.hold_win = "Venter på, at %s svarer på faxen..."
multiplayer_window.hold_ready = "Klar: %s"
multiplayer_window.hold_reading = "Læser stadig: %s"
multiplayer_window.hold_press_x = "Klik på X, når du er klar."
multiplayer_window.hold_read_on = "Du er klar. Du kan læse videre."
multiplayer_window.ask_research_line = "%s vil gerne köbe denne forskning af dig:"
multiplayer_window.ask_research_free_line = "%s beder dig dele denne forskning, gratis:"
multiplayer_window.ask_research_price_line = "DE BETALER DIG: $%d, så snart du accepterer."
multiplayer_window.ask_research_sell = "Jeg SÆLGER denne forskningsviden for $%d"
multiplayer_window.ask_research_share = "Jeg DELER denne forskningsviden"
multiplayer_window.ask_research_keep = "Jeg BEHOLDER denne forskningsviden"
multiplayer_window.ask_research_sent_note = "Du bad %s om forskning. Venter på svar."
multiplayer_window.ask_research_declined_note = "%s beholder sin forskning."
multiplayer_window.menu_chat_history = "  CHATHISTORIK  "
multiplayer_window.chat_history_caption = "Chathistorik"
multiplayer_window.chat_history_all = "Alle beskeder"
multiplayer_window.chat_history_players = "Kun spillere"
multiplayer_window.chat_history_empty = "Ingen har skrevet noget endnu."
menu_options_minimap = {
  show = "  VIS  ",
  bottom_left = "  NEDERST TIL VENSTRE  ",
  top_left = "  ÖVERST TIL VENSTRE  ",
  top_right = "  ÖVERST TIL HÖJRE  ",
  bottom_right = "  NEDERST TIL HÖJRE  ",
}
multiplayer_window.is_ready = "klar"
multiplayer_window.join = "Deltag"
multiplayer_window.keep_playing = "Spil videre"
multiplayer_window.kick_player = "Fjern %s fra rummet"
multiplayer_window.move_to_hospital = "Flyt til hospital %d (byt med %s)"
tooltip.multiplayer_window.move_hospital = "Højreklik: flyt til et hospital, som en bot spiller"
multiplayer_window.kicked = "%s, rummets vært, fjernede dig fra rummet."
multiplayer_window.leave = "Forlad rum"
multiplayer_window.level = "Bane %d"
multiplayer_window.level7_breakthrough = "Medicinsk gennembrud: %s opdagede först fölgende: %s. Belönning: $%d."
multiplayer_window.level7_breakthrough_bonus = "Gennembrudsbonus"
multiplayer_window.level7_job_fair = "Jobmessen er åben: specialister står på ansættelseslisten denne måned."
multiplayer_window.level7_job_fair_soon = "Næste måned åbner en jobmesse: kirurger, psykiatere, forskere og konsulenter kommer på ansættelseslisten. Först til mölle."
multiplayer_window.level7_quarter = "Sundhedsministeriets rangliste: %s helbredte flest patienter i dette kvartal (%d) og får omdömme."
multiplayer_window.level7_race_bonus = "Löbsnödsituation-bonus"
multiplayer_window.level7_race_emergency = "En löbsnödsituation: alle hospitaler får nu den samme nödsituation. Den förste, der redder alle patienter, får $%d og omdömme."
multiplayer_window.level7_race_won = "%s reddede först alle patienter i löbets nödsituation og får $%d."
multiplayer_window.level7_rat_bounty = "Rottepræmie"
multiplayer_window.level7_trick_of_month = "Månedens trick: %s koster det halve, til måneden er slut."
multiplayer_window.level7_truce_over = "Våbenhvilen er forbi: beskidte tricks kan köbes fra nu af (MULTIPLAYER > BESKIDTE TRICKS)."
multiplayer_window.level_chosen = "Bane %d: %s, op til %d spillere"
multiplayer_window.level_intro_6 = "Emergency! Hospitalerne i denne by tager imod alle nödsituationer, som helikopteren kan flyve ind. Det förste år kommer den fire gange om måneden, til hvert af dine hospitaler på skift: oppustnings- og psykiatritilfælde fra februar (og nogle få til apoteket), operationstilfælde fra maj, slappe tunger og knoglebrud fra juni. I maj får alle hospitaler patienter med slap tunge, så forsk i tungeklinikken i god tid. At afvise en nödsituation koster omdömme, men det tilgives mere end ellers at miste patienter i dem, og du kan henvise nödpatienter til en vens hospital, som kan helbrede dem. Mens nödsituationerne varer, kommer der færre patienter af sig selv; fra andet år kommer der flere, og hver anden eller tredje måned fejer epidemier gennem alle hospitaler. Rotter trives også her. Ansæt konsulenter, mens du kan: fra niende måned söger kun praktikanter arbejde. For at vinde skal hvert hospital have et omdömme på 550, $60,000 i banken, 150 helbredte patienter, en helbredelsesprocent på 40 og den hospitalsværdi, der vises i statusvinduet."
multiplayer_window.level_intro_7 = "Cutthroat. Alle hospitaler i denne by vil være de bedste, og ingen spiller fair. Der er våbenhvile til marts; derefter åbner de beskidte tricks måned for måned: först rotteangreb, smædekampagner og defekte kedler, fra juni onde pedeller, epidemier og spionage, fra september tvungne nödsituationer og headhuntere, og fra andet år den stærkeste udgave af hvert trick. Hver måned sælges ét trick til halv pris, hospitalet længst bagud betaler halv pris for dem alle, og lederen betaler det halve mere. Det er værd at kæmpe om: jobmesser i april, oktober, næste april og næste oktober bringer kirurger, psykiatere, forskere og konsulenter på ansættelseslisten, först til mölle. I august, februar og den næste august får alle hospitaler den samme nödsituation på én gang, og den förste, der redder alle patienter, får $10,000 og omdömme. Den förste, der opdager röntgenapparatet, skanneren eller blodmaskinen, får også $10,000 (stjålne planer tæller ikke), og hvert kvartal får det hospital, der helbredte flest patienter, omdömme. Rotter sendt af en rival giver $100 stykket, når de skydes. Maskiner slides hurtigere her, og fire jordskælv ryster byen, hvert stærkere end det forrige. For at vinde skal et hospital have et omdömme på 650, $150,000 i banken, 300 helbredte patienter, en helbredelsesprocent på 55 og den hospitalsværdi, der vises i statusvinduet. Med fire spillere er byen Matroftts kort."
multiplayer_window.level_intro_8 = "Team Town, Matroftts kort, er lavet til to mod to: de fire hospitaler ligger parvis midt i byen, holdkammerater side om side, med masser af jord til salg på alle sider. Sæt venner på samme hold og dyst mod det andet par. For at vinde skal hvert hospital have et omdömme på 650, $100,000 i banken, 200 helbredte patienter, en helbredelsesprocent på 50 og den hospitalsværdi, der vises i statusvinduet. Med to eller tre spillere spilles der på en anden bys kort."
multiplayer_window.level_intro_9 = "Korsvejen, Matroftts kort, har plads til otte: byen er inddelt i tre rækker af tre, med otte hospitaler, der allerede har mure, omkring fire små grunde til salg i midten, hvor stierne krydser hinanden. De fire hjørnehospitaler er lidt større. Med fire spillere eller færre bliver kun hjørnerne taget, og de andre hospitaler er også til salg. Patienterne kommer ind fra alle byens kanter. For at vinde skal hvert hospital have et omdømme på 650, $150.000 i banken, 300 helbredte patienter, en helbredelsesrate på 55 procent og den hospitalsværdi, der vises i statusrapporten."
multiplayer_window.level_intro_everest = "Mount Everest. Seks bydele ligger ved foden af verdens höjeste bjerg, tre nord for det gamle torv og tre syd for det, alle anlagt ens. Hver spiller begynder med et hospital i et bydel; de fem mindre bygninger omkring det er til salg, og det er fire store bygninger ved torvet og de fire huse på det også, så regn med at byde mod naboerne om grunde på auktion. Bjerget er uroligt: et jordskælv ryster dalen hver fjerde måned de første fire år, lidt kraftigere hvert år, så hold dine viceværter i gang. Hvert jordskælv udlöser laviner på skråningerne: i ti dage efter hovedskælvet kommer tilskadekomne bjergbestigere ned til hvert hospital, flere efter et kraftigere skælv, så gör plads i venteområderne. Når jordskælvene er forbi, bringer klatresæsonen omkring hundrede ekstra patienter hver april og oktober. Ansæt konsulenter, mens du kan. Dalens medicinske universitet holder ikke det förste år, og fra andet år til slutningen af det tredje söger kun praktikanter arbejde; et undervisningslokale gör forskellen. Rum og forskning går til kampagnens niveau 9: alt undtagen DNA-reparatören og geléformeren. For at vinde skal hvert hospital have et omdömme på 800, $400.000 i banken, 1.000 helbredte patienter, en helbredelsesrate på 60 procent og den hospitalsværdi, der vises i statusrapporten. Med to til fire spillere tages hjörnebydelene, og de andre start-hospitaler er også til salg."
multiplayer_window.level_intro_specialists = "Specialists er et spil for tre hospitaler, der arbejder sammen side om side i samme gade. Hvert hospital har en rolle. Sind ansætter psykiatere, Krop ansætter kirurger og Lab ansætter forskere; læger uden speciale og alt andet personale er for alle. De rum, der kræver forskning, er fordelt mellem rollerne, så hvert hospital forsker kun i sine egne og får de andre fra sine holdkammerater. Send hinanden forskning og specialister, og henvis de patienter, I ikke kan behandle, til hinanden. Det er altid tilladt at forbedre det, I allerede har. Fra vest mod öst er hospitalerne Sind, Krop og Lab, i rækkefölgen af spillernes farver; alle får deres rolle at vide den förste dag. Spillet skal bruge alle tre hospitaler i samarbejde: fyld de tomme pladser med bots. I vinder sammen, når alle tre hospitaler har et omdömme på 700, $200.000 i banken, 300 helbredte patienter, en helbredelsesrate på 55 procent og den hospitalsværdi, der vises i statusrapporten."
multiplayer_window.specialists_role_mind = "Sind (psykiatere)"
multiplayer_window.specialists_role_body = "Krop (kirurger)"
multiplayer_window.specialists_role_lab = "Lab (forskere)"
multiplayer_window.specialists_your_role = "Dit hospital har rollen %s på dit hold. Kun du kan forske i disse rum: %s. Du kan ikke ansætte de andre specialister: bed dine holdkammerater om dem, og send dem det, de har brug for."
multiplayer_window.specialists_team = "Dit hold: %s. Byt forskning og personale med dem, og henvis de patienter, du ikke kan behandle, til dem."
multiplayer_window.specialists_not_yours = "Kun hospitalet med rollen %s på dit hold kan forske i dette. Bed din holdkammerat om det."
multiplayer_window.triage_need_players = "Banen kræver 3-5 hospitaler i samarbejde: tilföj bots"
multiplayer_window.level_intro_triage = "Triage er et spil for tre til fem hospitaler, der arbejder sammen på ét område. Det forreste hospital ved hovedvejen får alle nye patienter. Det bygger lægekonsultationerne og diagnoserummene, ansætter læger uden speciale og helbreder ingen: når en patient er diagnosticeret, går han selv over til et bageste hospital, der har rummet til hans behandling. De bageste hospitaler ligger på to sider: psykiatriens mod vest, kirurgiens mod öst. Helbredte patienter og helbredelsesraten tæller for hele holdet: 150 helbredte patienter for hvert hospital og en helbredelsesrate på 55 procent. Hvert hospital skal desuden have et omdömme på 700, $150.000 i banken og den hospitalsværdi, der vises i statusrapporten. Det forreste hospital helbreder ingen, så dets omdömme stiger ikke af sig selv: de andre kan give det noget af deres. Jordskælv rammer i april, august og december, omkring den 13.: hvert sender 70 til 80 sårede til det forreste hospital på én gang, og et lille skælv varsler det 12 dage för. Hvert nyt jordskælv giver 5 procent flere sårede end det forrige."
multiplayer_window.triage_you_front = "Du er det forreste hospital: alle nye patienter kommer til dig. Byg lægekonsultationer og diagnoserum og ingen behandlingsrum, og ansæt læger uden speciale: når en patient er diagnosticeret, går han selv videre til det hospital, der helbreder ham."
multiplayer_window.triage_you_back = "Du er et bageste hospital. Patienterne kommer diagnosticerede til dig fra det forreste hospital. Du helbreder i disse rum: %s. Byg dem, og også personalerummet og toiletter."
multiplayer_window.triage_your_twin = "%s helbreder de samme sygdomme som dig: hver patient går til den af jer, der har rummet og færre patienter."
multiplayer_window.triage_quake = "Et jordskælv! %d sårede er på vej til det forreste hospital, %s."
multiplayer_window.triage_going = "På vej til %s"
multiplayer_window.triage_not_yours = "Dit hospital bygger ikke de rum, som dette er til: det gör et andet hospital på dit hold."
multiplayer_window.level_everest_season = "Klatresæsonen er begyndt! Omkring %d bjergbestigere kommer ned ad bjerget til hvert hospital denne måned, oven i de sædvanlige patienter."
multiplayer_window.level_everest_avalanche = "Jordskælvet har udlöst laviner på bjerget! Omkring %d tilskadekomne bjergbestigere kommer ned til hvert hospital i löbet af de næste ti dage, oven i de sædvanlige patienter."
multiplayer_window.level_everest_university_warning = "Frygtelige nyheder: dalens medicinske universitet er styrtet sammen. Der bliver ikke uddannet læger i lang tid, og fra nytår söger kun praktikanter arbejde på alle hospitaler. Ansæt de konsulenter og specialister, du har brug for, nu, og byg et undervisningslokale."
multiplayer_window.level_everest_juniors_only = "Der er ingen uddannede læger tilbage at ansætte: indtil et nyt medicinsk universitet åbner, söger kun praktikanter arbejde. Uddan dem i dit undervisningslokale."
multiplayer_window.level_everest_doctors_back = "Det nye medicinske universitet har åbnet dörene. Uddannede læger og konsulenter söger arbejde igen."
multiplayer_window.level_rats_notice = "Rotter! En sværm har fundet vej ind på hospitalet. Klik på dem for at skyde dem, för de formerer sig i skraldet."
multiplayer_window.level_slack_tongue_warning = "Der kommer meldinger om slappe tunger over hele byen. I maj får alle hospitaler nödsituationer med slap tunge: forsk i tungeklinikken inden da."
multiplayer_window.level_won_end = "Du vandt banen. Godt gået!"
multiplayer_window.levels_caption = "Baner"
multiplayer_window.levels_choose = "Vælg bane %d"
multiplayer_window.levels_events = "%s-BEGIVENHEDER"
multiplayer_window.levels_from_campaign = "Rum, sygdomme og forskning som i %s (kampagnebane %d)."
multiplayer_window.levels_goal_balance = "$%s i banken"
multiplayer_window.levels_goal_cure_rate = "Helbredelsesprocent %d%%"
multiplayer_window.levels_goal_cured = "%d helbredt"
multiplayer_window.levels_goal_reputation = "Omdömme %d"
multiplayer_window.levels_goal_value = "Værdi +$%s"
multiplayer_window.levels_goals = "For at vinde:"
multiplayer_window.levels_legend = "Farvet: startgrunde. Grå: til salg."
multiplayer_window.levels_map_by = "Kort af %s"
multiplayer_window.levels_map_players = "Kort til %d spillere"
multiplayer_window.levels_money = "Penge: $%s"
multiplayer_window.levels_no_map = "Dette kort findes ikke i dine Theme Hospital-data."
multiplayer_window.levels_several = "Flere hospitaler"
multiplayer_window.levels_shared = "Ét fælles hospital"
multiplayer_window.levels_shared_note = "Kampagnebane %d: ét hospital, som alle bygger sammen, med kampagnens mål."
multiplayer_window.load_caption = "Indlæs et multiplayer-spil"
multiplayer_window.load_game = "Indlæs MP-spil"
multiplayer_window.loading = "INDLÆSER..."
multiplayer_window.locked = "  (adgangskode)"
multiplayer_window.looking_at = "Kigger på %s"
multiplayer_window.measuring = "Måler forbindelsen..."
multiplayer_window.megabytes = "%s MB"
multiplayer_window.menu_caption = "  MULTIPLAYER  "
multiplayer_window.menu_chat = "  SEND EN BESKED (%1%)  "
multiplayer_window.menu_colours = "  SPILLERFARVER  "
multiplayer_window.menu_colours_all = "  ALLES FOLK  "
multiplayer_window.menu_colours_off = "  FRA  "
multiplayer_window.menu_bot_chat = "  BOTTERNES SNAK  "
multiplayer_window.menu_bot_chat_all = "  ALT  "
multiplayer_window.menu_bot_chat_auto = "  UDEN SMALLTALK FRA 3 BOTS  "
multiplayer_window.menu_bot_chat_useful = "  UDEN SMALLTALK  "
multiplayer_window.menu_bot_chat_off = "  FRA  "
multiplayer_window.menu_assistant = "  ASSISTENT  "
multiplayer_window.menu_assistant_build = "  BYGGER AFDELINGER  "
multiplayer_window.menu_assistant_corridor = "  MØBLERER GANGENE  "
multiplayer_window.menu_assistant_hire = "  ANSÆTTER PERSONALE (OVER 75 %)  "
multiplayer_window.menu_assistant_replace = "  ERSTATTER PERSONALE MED BEDRE  "
multiplayer_window.menu_assistant_faxes = "  BESVARER FAX  "
multiplayer_window.menu_assistant_loan = "  BETALER LÅNET TILBAGE  "
multiplayer_window.menu_assistant_auctions = "  BYDER PÅ AUKTIONER  "
multiplayer_window.menu_assistant_plots = "  KØBER GRUNDE  "
multiplayer_window.menu_assistant_research = "  SÆTTER FORSKNINGENS PRIORITETER  "
multiplayer_window.menu_assistant_heating = "  REGULERER VARMEN  "
multiplayer_window.assistant_no_building = "Spilindstillingerne for dette spil siger, at bots ikke bygger på en spillers hospital."
multiplayer_window.new_game_caption = "Start nyt spil"
multiplayer_window.plot_give_sold_line = "Sælges med grunden: rum %d, genstande %d."
multiplayer_window.plot_offer_rooms_line = "Dens rum og genstande sælges først: du får grunden tom."
multiplayer_window.plot_handover_closing_note = "Grund %d: dens rum lukker. Grunden skifter ejer, når alle har forladt dem."
multiplayer_window.plot_handover_sold_note = "Grund %d: %d rum og %d genstande solgt for $%d."
multiplayer_window.menu_colours_others = "  DE ANDRES FOLK  "
multiplayer_window.menu_players = "  SPILLERE  "
multiplayer_window.menu_research = "  DEL FORSKNING  "
multiplayer_window.menu_team_staff = "  HOLDKAMMERATERNES PERSONALE  "
multiplayer_window.menu_sabotage = "  BESKIDTE TRICKS  "
multiplayer_window.menu_trade = "  HANDEL MED ANDRE SPILLERE  "
multiplayer_window.mode_competitive = "Löb: hver mand for sig"
multiplayer_window.mode_coop = "Co-op: alle vinder sammen"
multiplayer_window.mode_mixed = "Löb mellem hold"
multiplayer_window.mode_shared = "Ét fælles hospital"
multiplayer_window.mode_teams = "Löb mellem to hold"
multiplayer_window.mode_teamshared = "Löb mellem holdhospitaler"
multiplayer_window.money_received = "Penge fra %s"
multiplayer_window.money_received_note = "%s sendte dig $%d."
multiplayer_window.money_sent = "Penge sendt til %s"
multiplayer_window.mp_level = "%s (med flere hospitaler: bane %d)"
multiplayer_window.name = "Dit navn"
multiplayer_window.new_room = "Nyt rum"
multiplayer_window.no_auctions = "ingen auktioner"
multiplayer_window.no_helper_building = "bots bygger ikke"
multiplayer_window.no_rooms = "Ingen rum endnu. Opret et nedenfor."
multiplayer_window.no_sharing = "ingen deling"
multiplayer_window.no_socket = "Denne version har ikke netværksunderstöttelse (LuaSocket mangler)."
multiplayer_window.no_tricks = "ingen tricks"
multiplayer_window.not_encrypted = "Ikke krypteret"
multiplayer_window.not_encrypted_build = "Ikke krypteret: dette spil har ikke LuaSec"
multiplayer_window.not_encrypted_server = "Ikke krypteret: denne server har intet certifikat"
multiplayer_window.not_ready = "ikke klar"
multiplayer_window.offer_ability = "Evner: %d%%"
multiplayer_window.offer_accept = "Acceptér"
multiplayer_window.offer_accept_pay = "Betal $%d"
multiplayer_window.offer_accept_price = "Acceptér og betal $%d"
multiplayer_window.offer_accepted_note = "%s accepterede: %s."
multiplayer_window.offer_accepted_price_note = "%s accepterede: %s, for $%d."
multiplayer_window.offer_caption = "Tilbud fra %s"
multiplayer_window.offer_decline = "Afvis"
multiplayer_window.offer_declined_note = "%s afviste: %s."
multiplayer_window.offer_free_banner = "GRATIS: ingen betaling for dette medlem af personalet"
multiplayer_window.offer_gone_note = "%s er ikke længere tilgængelig."
multiplayer_window.offer_happy = "Tilfredshed: %d%%"
multiplayer_window.offer_health = "Helbred: %d%%"
multiplayer_window.offer_illness = "Sygdom: %s"
multiplayer_window.offer_job = "Job: %s"
multiplayer_window.offer_later = "Senere"
multiplayer_window.offer_no_money_note = "Du har ikke råd til de $%d, der kræves for %s."
multiplayer_window.offer_no_money_sender_note = "%s havde ikke råd til prisen for %s."
multiplayer_window.offer_no_skills = "Særlige evner: ingen"
multiplayer_window.offer_not_diagnosed = "Endnu ikke diagnosticeret (%d%% færdig)"
multiplayer_window.offer_patient_known = "en patient med %s"
multiplayer_window.offer_patient_line = "%s henviser en patient til dig:"
multiplayer_window.offer_patient_unknown = "en patient uden diagnose"
multiplayer_window.offer_price_banner = "PRIS: $%d, betales kun hvis du accepterer"
multiplayer_window.offer_price_line = "PRIS: $%d. Det kræver de for dette medlem af personalet."
multiplayer_window.offer_raise = "Beder om lönforhöjelse"
multiplayer_window.offer_sent_note = "%s blev tilbudt til %s. Venter på svar."
multiplayer_window.offer_sent_price_note = "%s blev tilbudt til %s for $%d. Venter på svar."
multiplayer_window.offer_show = "Vis"
multiplayer_window.offer_skills = "Særlige evner: %s"
multiplayer_window.offer_staff_line = "%s tilbyder dig et medlem af personalet:"
multiplayer_window.offer_tired = "Træthed: %d%%"
multiplayer_window.offer_wage = "Lön: $%d om måneden"
multiplayer_window.options_close = "Luk"
multiplayer_window.options_host_only = "Kun værten ændrer disse."
multiplayer_window.options_off_line = "Indstillinger: %s"
multiplayer_window.other_build = "  (anden spilversion)"
multiplayer_window.owner_mark = " (vært)"
multiplayer_window.password = "Adgangskode"
multiplayer_window.password_clear = "Ikke krypteret: adgangskoden sendes i klartekst. Tryk igen for at sende."
multiplayer_window.patient_arrived_note = "En patient henvist af %s er ankommet."
multiplayer_window.patient_on_the_way = "Henvist til %s"
multiplayer_window.places[1] = "1."
multiplayer_window.places[2] = "2."
multiplayer_window.places[3] = "3."
multiplayer_window.places[4] = "4."
multiplayer_window.places[5] = "5."
multiplayer_window.places[6] = "6."
multiplayer_window.places[7] = "7."
multiplayer_window.places[8] = "8."
multiplayer_window.player_away_note = "%s er gået: hospitalet tæller ikke med i holdets mål, för spilleren kommer tilbage (samme rum, samme navn)."
multiplayer_window.player_back_note = "%s er tilbage: hospitalet tæller igen med i holdets mål."
multiplayer_window.player_away_bots_note = "%s er gået: assistenten driver hospitalet, indtil de kommer tilbage (samme rum, samme navn)."
multiplayer_window.player_back_bots_note = "%s er tilbage og driver selv hospitalet igen."
multiplayer_window.hire_gone = "Den kandidat er ikke længere på listen. Her er den næste."
multiplayer_window.hire_taken_by = "%s har lige ansat den kandidat. Her er den næste."
multiplayer_window.player_joined_game = "%s er kommet med i spillet."
multiplayer_window.player_rejoined_game = "%s er tilbage i spillet."
multiplayer_window.player_line = "%s%s   %s ms   %s"
multiplayer_window.players = "%d spillere"
multiplayer_window.players_balance = "Saldo"
multiplayer_window.players_behind = "%d timer bagud"
multiplayer_window.players_caption = "Spillere"
multiplayer_window.players_goals = "Mål"
multiplayer_window.players_hospital = "Hospital"
multiplayer_window.players_left = "har forladt spillet"
multiplayer_window.players_ms = "%d ms"
multiplayer_window.players_name = "Spiller"
multiplayer_window.players_note = "Ping: gennemsnit af de sidste 10 sekunder. Værdi: hospitalets værdi (et banemål)."
multiplayer_window.players_ping = "Ping"
multiplayer_window.players_playing = "spiller"
multiplayer_window.players_quiet = "intet svar i %d s"
multiplayer_window.players_reputation = "Omd."
multiplayer_window.players_status = "Status"
multiplayer_window.players_team = "Hold"
multiplayer_window.players_value = "Værdi"
multiplayer_window.players_waiting = "Venter på serverens liste..."
multiplayer_window.players_you = "du"
multiplayer_window.plot_bought_transaction = "Land fra %s (grund %d)"
multiplayer_window.plot_give_button = "Tilbyd grunden"
multiplayer_window.plot_give_cancel = "Annuller"
multiplayer_window.plot_give_caption = "Overdrag grund %d"
multiplayer_window.plot_give_free = "Pris: gratis"
multiplayer_window.plot_give_hint = "Giv denne grund til en allieret, gratis eller til en pris"
multiplayer_window.plot_auction_hint = "Denne grund går på auktion, hvis du klikker på den"
multiplayer_window.plot_buy_hint = "Ingen auktion: du køber den med det samme"
multiplayer_window.plot_auction_question = "Vil du virkelig starte en auktion om denne grund? Buddene starter ved $%d."
multiplayer_window.plot_buy_question = "Vil du virkelig købe denne grund for $%d?"
multiplayer_window.plot_give_none = "Der er ingen at overdrage en grund til."
multiplayer_window.plot_give_offered = "Tilbudt. Grunden skifter ejer, hvis den anden spiller accepterer."
multiplayer_window.plot_give_price = "Pris: $%d"
multiplayer_window.plot_give_to = "Til hvilken allieret:"
multiplayer_window.plot_given_transaction = "Land til %s (grund %d)"
multiplayer_window.plot_offer_accepted_note = "%s accepterede grund %d."
multiplayer_window.plot_offer_accepted_price_note = "%s accepterede grund %d for $%d."
multiplayer_window.plot_offer_declined_note = "%s afviste grund %d."
multiplayer_window.plot_offer_free_line = "GRATIS: ingen betaling for denne grund."
multiplayer_window.plot_offer_gone_note = "Tilbuddet på grund %d er ugyldigt: tingene har ændret sig."
multiplayer_window.plot_offer_line = "%s tilbyder dig grund %d (%d felter land)."
multiplayer_window.plot_offer_no_money_note = "Du har ikke råd til de $%d, der kræves for grund %d."
multiplayer_window.plot_offer_no_money_sender_note = "%s havde ikke råd til grund %d."
multiplayer_window.plot_offer_price_line = "PRIS: $%d, betales kun hvis du accepterer."
multiplayer_window.plot_offer_sent_note = "Grund %d blev tilbudt til %s som gave. Venter på svar."
multiplayer_window.plot_offer_sent_price_note = "Grund %d blev tilbudt til %s for $%d. Venter på svar."
multiplayer_window.plot_received_note = "Grund %d er din nu, fra %s."
multiplayer_window.plot_sell_hint = "Sælg denne grund tilbage til banken (den skal være tom)"
multiplayer_window.plot_sell_question = "Vil du sælge denne grund? Du får $%d tilbage."
multiplayer_window.plot_sold_note = "Grund %d er solgt tilbage til banken for $%d."
multiplayer_window.plot_sold_others_note = "%s solgte grund %d tilbage. Den er til salg igen."
multiplayer_window.plot_sold_transaction = "Grund %d solgt tilbage"
multiplayer_window.race_and = " og "
multiplayer_window.race_failing = "Dit hospital har ikke nået denne banes mål. Kom på fode igen inden udgangen af næste år, ellers er du ude af löbet."
multiplayer_window.race_failing_other = "%s har ikke nået denne banes mål; er ude, hvis målene stadig ikke nås næste år."
multiplayer_window.race_left_end = "Du forlod löbet. De andre spiller videre om de næste pladser."
multiplayer_window.race_out[1] = "Dårlige nyheder."
multiplayer_window.race_out[2] = "Dit hospital har ikke nået denne banes mål to år i træk: det er ude af löbet, på %s plads."
multiplayer_window.race_out[3] = "Der kommer ikke flere nye patienter til dit hospital. Tilbage til lobbyen, eller se de andre?"
multiplayer_window.race_out_other = "%s nåede ikke målene to år i træk og er ude af löbet (%s plads)."
multiplayer_window.race_out_short = "ude"
multiplayer_window.race_over[1] = "Löbet er slut. Slutstilling:"
multiplayer_window.race_over[2] = "Tilbage til lobbyen, eller spil videre?"
multiplayer_window.race_over_won = "Tillykke, dit hold har vundet löbet! Slutstilling:"
multiplayer_window.race_placed_other = "%s har nået denne banes mål: %s plads. Löbet fortsætter."
multiplayer_window.race_standing = "%s %s"
multiplayer_window.race_standing_out = " (ude)"
multiplayer_window.race_watch = "Se på"
multiplayer_window.race_play_on = "Spil videre"
multiplayer_window.race_won[1] = "Tillykke!"
multiplayer_window.race_won[2] = "Dit hospital har nået denne banes mål: %s plads."
multiplayer_window.race_won[3] = "De andre dyster videre om de næste pladser. Tilbage til lobbyen, eller spil videre? Der kommer stadig patienter til dit hospital."
multiplayer_window.race_won_question = "De andre dyster videre om de næste pladser. Vil du tilbage til lobbyen?"
multiplayer_window.team_won_question = "Vil du tilbage til lobbyen?"
multiplayer_window.race_won_allies = "Du og %s klarede det! Godt gået!"
multiplayer_window.race_won_allies_first = "Du og %s klarede det! Flot arbejde!"
multiplayer_window.race_won_first = "Dit hospital er det förste, der har nået alle mål i %s. Du har vundet löbet!"
multiplayer_window.race_won_place = "Dit hospital har nået alle mål i %s: %s plads."
multiplayer_window.race_won_team_first = "Dit hold er det förste, der har nået alle mål i %s. Du har vundet löbet!"
multiplayer_window.race_won_team_place = "Dit hold har nået alle mål i %s: %s plads."
multiplayer_window.race_won_together = "I klarede det sammen! Godt gået!"
multiplayer_window.race_won_together_first = "I klarede det sammen! Flot arbejde!"
multiplayer_window.race_won_well_done = "Godt gået!"
multiplayer_window.rat_attacks = "rotteangreb"
multiplayer_window.rats_off = "Rotteangreb: ikke tilladt"
multiplayer_window.rats_on = "Rotteangreb: tilladt"
multiplayer_window.ready = "Klar"
multiplayer_window.rebuild_destroyed_room = "Dette rum blev ödelagt. Ryd det væk for $%d og byg det igen?"
multiplayer_window.recommendation = "Op til %s; handlinger tager %s ms"
multiplayer_window.refer_button = "Henvis patient"
multiplayer_window.refer_choose = "Henvis til hvilket hospital?"
multiplayer_window.refer_confirm = "Henvis denne patient til %s?"
multiplayer_window.refer_fax_choice = "Henvis til et andet hospital"
multiplayer_window.referral_cured_here_note = "Du helbredte en patient henvist af %s: +%d ekstra omdömme."
multiplayer_window.referral_cured_note = "%s helbredte patienten, du henviste: +%d omdömme."
multiplayer_window.refresh = "Opdater"
multiplayer_window.remove_assistant = "Send assistenten væk"
multiplayer_window.rep_amount = "Point: %d"
multiplayer_window.rep_give_button = "Giv dem %d af dine omdömmepoint"
multiplayer_window.rep_given_note = "Du gik i god for %s: du gav %d omdömmepoint."
multiplayer_window.rep_received_note = "%s går i god for dit hospital: du fik %d omdömmepoint."
multiplayer_window.rep_rivals = "Kun allierede kan gå i god for hinanden."
multiplayer_window.rep_sent = "Færdig. Pointene flyttes om et öjeblik."
multiplayer_window.rep_vouch_caption = "Gå i god for: giv af dit omdömme"
multiplayer_window.repair_destroyed_room = "Dette rum blev ödelagt. Reparer det for $%d, prisen for et nyt med inventar? (Nej: ryd det væk i stedet.)"
multiplayer_window.research_accept = "Jeg ACCEPTERER denne forskningsviden"
multiplayer_window.research_accept_price = "Jeg ACCEPTERER denne forskningsviden for $%d"
multiplayer_window.research_accepted_note = "%s accepterede din forskning (betalt: $%d)."
multiplayer_window.research_all = "Alle"
multiplayer_window.research_and_more = "og %d flere"
multiplayer_window.research_bought_transaction = "Forskning fra %s"
multiplayer_window.research_caption = "Del forskning med %s"
multiplayer_window.research_decline = "Jeg AFVISER denne forskningsviden"
multiplayer_window.research_declined_note = "%s afviste din forskning."
multiplayer_window.research_free = "Pris: gratis"
multiplayer_window.research_free_line = "GRATIS: denne overförsel koster ikke noget."
multiplayer_window.research_item_drug = "Medicin: %s"
multiplayer_window.research_item_machine = "Forbedret %s"
multiplayer_window.research_known_note = "Du kender allerede al den forskning."
multiplayer_window.research_known_sender_note = "%s kendte allerede al den forskning."
multiplayer_window.research_next = "Mere"
multiplayer_window.research_no_money_note = "Du har ikke råd til den forskning ($%d)."
multiplayer_window.research_no_money_sender_note = "%s havde ikke råd til din forskning."
multiplayer_window.research_none = "Du har ingen forskning, som spilleren mangler."
multiplayer_window.research_none_selected = "Vælg noget forskning först."
multiplayer_window.research_offer = "Tilbyd"
multiplayer_window.research_offer_line = "%s vil dele fölgende forskning med dig:"
multiplayer_window.research_offered = "Tilbudt. Venter på svar."
multiplayer_window.research_page = "Side %d af %d"
multiplayer_window.research_previous = "Tilbage"
multiplayer_window.research_price = "Pris: $%d"
multiplayer_window.research_price_line = "PRIS: $%d. Du betaler kun, hvis du accepterer."
multiplayer_window.research_received_note = "Ny forskning: %s."
multiplayer_window.research_sent_note = "Forskning tilbudt til %s. Venter på svar."
multiplayer_window.research_sold_transaction = "Forskning solgt til %s"
multiplayer_window.room_caption = "Rum: %s"
multiplayer_window.room_hint = "Samme farve: ét hospital. Samme hold: I vinder sammen."
multiplayer_window.room_line = "%s   %d af %d   %s   bane %s%s"
multiplayer_window.room_map = "Kort"
multiplayer_window.room_map_caption = "Rummets kort: hvem spiller hvor"
multiplayer_window.rooms_caption = "Rum på %s"
multiplayer_window.sabotage_again = "Klik på L%d igen for at köbe det for $%d."
multiplayer_window.sabotage_alone = "Der er ingen rival tilbage at spille tricks på."
multiplayer_window.sabotage_arrived = "Din onde pedel er begyndt at arbejde hos %s."
multiplayer_window.sabotage_boiler = "Defekt kedel"
multiplayer_window.sabotage_boiler_notice = "Kedlen er gået i stykker, og det var ikke et uheld. Dine pedeller reparerer den: jo flere, jo hurtigere."
multiplayer_window.sabotage_caption = "Beskidte tricks mod %s"
multiplayer_window.sabotage_caught = "Du smed en pedel ud, som ikke var din: %s sendte ham. Han går tilbage til dem."
multiplayer_window.sabotage_caught_owner = "Din onde pedel er tilbage fra %s: han lavede rod der, til de fangede ham. Han arbejder for dig igen."
multiplayer_window.sabotage_close = "Luk"
multiplayer_window.sabotage_done.boiler = "Kedlen hos %s er gået i stykker."
multiplayer_window.sabotage_done.emergency = "En nödsituation er på vej til %s."
multiplayer_window.sabotage_done.epidemic = "De smitsomme patienter er på vej til %s."
multiplayer_window.sabotage_done.espionage = "Din spion har været hos %s."
multiplayer_window.sabotage_done.handyman = "Din onde pedel er på vej til %s."
multiplayer_window.sabotage_done.headhunter = "Din headhunter har givet et tilbud til en af de ansatte hos %s."
multiplayer_window.sabotage_done.rats = "Rotterne flytter ind hos %s."
multiplayer_window.sabotage_done.smear = "Smædekampagnen mod %s er begyndt."
multiplayer_window.sabotage_emergency = "Nödsituation"
multiplayer_window.sabotage_emergency_fax[1] = "En nödsituation er sendt din vej, og du kan ikke afvise den."
multiplayer_window.sabotage_emergency_fax[2] = "%d patienter med %s ankommer med helikopter."
multiplayer_window.sabotage_emergency_fax[3] = "Behandl så mange du kan, för tiden löber ud."
multiplayer_window.sabotage_epidemic = "Epidemi"
multiplayer_window.sabotage_espionage = "Spionage"
multiplayer_window.sabotage_espionage_got = "Din spion bragte med tilbage: %s."
multiplayer_window.sabotage_espionage_notice = "Nogen har kopieret filer fra forskningsafdelingen."
multiplayer_window.sabotage_espionage_notice_3 = "Nogen er brudt ind i forskningsafdelingen: filer kopieret, og den igangværende forskning er sat halvt tilbage."
multiplayer_window.sabotage_handyman = "Ond pedel"
multiplayer_window.sabotage_handyman_hint = {"Dit udstyr er gået i stykker mange gange på det seneste. Mon der er en ond pedel på dit hospital?", "Tingene går stadig galt her. Er alle dine pedeller virkelig dine? Fyr en, som ikke er.", "En pedel, ingen husker at have ansat, render rundt på dine gange. Se på dine pedeller: en fremmed kan smides ud."}
multiplayer_window.sabotage_headhunter = "Headhunter"
multiplayer_window.sabotage_headhunter_left = "%s er gået for et bedre tilbud."
multiplayer_window.sabotage_headhunter_notice = "%s har fået et bedre jobtilbud fra et andet hospital og beder om en lönforhöjelse på $%d. Sig ja inden for 10 dage, ellers forsvinder vedkommende."
multiplayer_window.sabotage_headhunter_won = "%s har forladt sit hospital og står på ansættelseslisten: ansæt vedkommende inden for %d dage, för andre må."
multiplayer_window.sabotage_level = "L%d  $%d"
multiplayer_window.sabotage_level_locked = "L%d  måned %d"
multiplayer_window.sabotage_level_off = "L%d  fra"
multiplayer_window.sabotage_levels.boiler[1] = "Rivalens kedel går i stykker: for koldt om vinteren, for varmt om sommeren, indtil deres pedeller reparerer den (en kort reparation)."
multiplayer_window.sabotage_levels.boiler[2] = "Rivalens kedel går i stykker, ca. dobbelt så længe. Flere pedeller reparerer den hurtigere."
multiplayer_window.sabotage_levels.boiler[3] = "Rivalens kedel går slemt i stykker: en lang reparation. Flere pedeller reparerer den hurtigere."
multiplayer_window.sabotage_levels.emergency[1] = "En nödsituation, rivalen ikke kan afvise: 3 patienter med helikopter, med en sygdom de kender."
multiplayer_window.sabotage_levels.emergency[2] = "En nödsituation, rivalen ikke kan afvise: 6 patienter med helikopter, med en sygdom de kender."
multiplayer_window.sabotage_levels.emergency[3] = "En nödsituation, rivalen ikke kan afvise: 10 patienter med helikopter, måske med en sygdom, de ikke har opdaget."
multiplayer_window.sabotage_levels.epidemic[1] = "2 smitsomme patienter med samme sygdom ankommer til deres hospital."
multiplayer_window.sabotage_levels.epidemic[2] = "4 smitsomme patienter med samme sygdom ankommer til deres hospital."
multiplayer_window.sabotage_levels.epidemic[3] = "7 smitsomme patienter med samme sygdom ankommer til deres hospital."
multiplayer_window.sabotage_levels.espionage[1] = "Kopiér én forbedring af en medicin eller maskine, som de har, og du ikke har: du vælger hvilken."
multiplayer_window.sabotage_levels.espionage[2] = "Kopiér én opdagelse (en maskine eller et rum), som de har, og du ikke har: du vælger hvilken."
multiplayer_window.sabotage_levels.espionage[3] = "Kopiér to af deres forbedringer eller opdagelser (du vælger) og sæt deres igangværende forskning halvt tilbage."
multiplayer_window.sabotage_levels.handyman[1] = "En pedel, der ligner deres, men ikke arbejder, i 4 måneder. Hvis de finder ham og fyrer ham, kommer han til at arbejde for dig."
multiplayer_window.sabotage_levels.handyman[2] = "Som L1, og han smider skrald i deres gange to gange om dagen, i 3 måneder."
multiplayer_window.sabotage_levels.handyman[3] = "Som L2, og hver 3. dag lader han som om, han reparerer en maskine, og efterlader den næsten ödelagt. Bliver i 2 måneder."
multiplayer_window.sabotage_levels.headhunter[1] = "En af deres praktikanter eller sygeplejersker (du vælger) får et bedre tilbud: de betaler 50% mere i lön inden for 10 dage, ellers kommer vedkommende og arbejder for dig."
multiplayer_window.sabotage_levels.headhunter[2] = "En af deres læger (du vælger) får et bedre tilbud: de betaler 75% mere i lön inden for 10 dage, ellers kommer vedkommende og arbejder for dig."
multiplayer_window.sabotage_levels.headhunter[3] = "En af deres konsulenter eller specialister (du vælger) får et bedre tilbud: de fordobler lönnen inden for 10 dage, ellers kommer vedkommende og arbejder for dig."
multiplayer_window.sabotage_levels.rats[1] = "5 rotter flytter ind. Mens de render rundt, koster de dem op til 1 omdömme om dagen (op til 30 dage), indtil de er skudt."
multiplayer_window.sabotage_levels.rats[2] = "10 rotter flytter ind. Mens de render rundt, koster de dem op til 2 omdömme om dagen (op til 30 dage), indtil de er skudt."
multiplayer_window.sabotage_levels.rats[3] = "20 rotter flytter ind. Mens de render rundt, koster de dem op til 3 omdömme om dagen (op til 30 dage), indtil de er skudt."
multiplayer_window.sabotage_levels.smear[1] = "Dårlig presse i en måned: 3 ud af 10 af deres nye patienter går til de andre hospitaler i stedet."
multiplayer_window.sabotage_levels.smear[2] = "Dårlig presse i 2 måneder: 4 ud af 10 af deres nye patienter går til de andre hospitaler i stedet."
multiplayer_window.sabotage_levels.smear[3] = "Dårlig presse i 3 måneder: halvdelen af deres nye patienter går til de andre hospitaler i stedet."
multiplayer_window.sabotage_locked_tooltip = "På denne bane kan det köbes fra måned %d i spillet."
multiplayer_window.sabotage_next = "Næste rival"
multiplayer_window.sabotage_off_tooltip = "Værten har ikke tilladt dette trick i dette spil (spilindstillinger)."
multiplayer_window.sabotage_rats = "Rotteangreb"
multiplayer_window.sabotage_rats_notice = "Rotter! En sværm er flyttet ind på hospitalet. Mens de render rundt, koster de omdömme hver dag: klik på dem for at skyde dem."
multiplayer_window.sabotage_rats_reminder = "%d rotter render stadig rundt på hospitalet og koster omdömme hver dag."
multiplayer_window.sabotage_rats_reminders = {"%d rotter render stadig rundt på hospitalet og koster omdömme hver dag. Klik på dem for at skyde dem.", "Rotterne er her stadig, %d af dem, og patienterne taler om det. Skyd dem!", "Dit hospital har stadig %d rotter. Hver dag de bliver, koster dig omdömme."}
multiplayer_window.sabotage_refused = "Det beskidte trick kan ikke udföres: %s."
multiplayer_window.sabotage_sent = "Bestilt. Du betaler, når det er gjort."
multiplayer_window.sabotage_smear = "Smædekampagne"
multiplayer_window.sabotage_smear_notice = "Dårlig presse: en smædekampagne mod hospitalet holder nogle patienter væk i %d måned(er)."
multiplayer_window.sabotage_smear_over = "Smædekampagnen er forbi: patienterne kommer til hospitalet som för."
multiplayer_window.sabotage_smear_done = "Din smædekampagne mod %s er slut: %d patienter tog til andre hospitaler i stedet."
multiplayer_window.sabotage_spy_caption = "Spionér på %s: vælg %d"
multiplayer_window.sabotage_spy_pick = "Vælg, hvad din spion skal kopiere, og tryk så på Stjæl."
multiplayer_window.sabotage_spy_steal = "Stjæl ($%d)"
multiplayer_window.sabotage_headhunt_caption = "Headhunter hos %s: hvem?"
multiplayer_window.sabotage_headhunt_pick = "Vælg, hvem der skal lokkes væk, og tryk på Send."
multiplayer_window.sabotage_headhunt_send = "Send ($%d)"
multiplayer_window.sabotage_headhunt_row = "%s (%s): dygtighed %d%%, $%d om måneden"
multiplayer_window.sabotage_headhunter_left_to = "%s er gået over til %s, som bød mere."
multiplayer_window.sabotage_headhunter_won_to = "Din headhunter lykkedes: %s er på vej til at arbejde for dig, for $%d om måneden."
multiplayer_window.sabotage_headhunter_kept = "%s gav %s lönforhöjelsen: din headhunter kom tomhændet tilbage."
multiplayer_window.sabotage_epidemic_declared = "%s erklærede den epidemi, du sendte, og betalte en böde på $%d."
multiplayer_window.sabotage_epidemic_hidden = "%s dækkede over den epidemi, du sendte, og slap godt fra det."
multiplayer_window.sabotage_epidemic_caught = "%s prövede at dække over den epidemi, du sendte: inspektören gav en böde på $%d."
multiplayer_window.sabotage_transaction = "Beskidte tricks"
multiplayer_window.sabotage_went_home = "Din onde pedels tid hos %s er gået, og ingen fangede ham: mission fuldført. Han er taget hjem."
multiplayer_window.sabotage_litter_bomb = "Affaldsbombe"
multiplayer_window.sabotage_levels.litter_bomb[1] = "Du lægger den på en af deres gange. Lunten brænder i 16 dage, så kaster den 15 stykker affald omkring sig. Finder de den först, kan de kaste den videre til en rival, endda tilbage til dig."
multiplayer_window.sabotage_levels.litter_bomb[2] = "Som L1, men den kaster 25 stykker affald, længere ud."
multiplayer_window.sabotage_levels.litter_bomb[3] = "Som L1, men den kaster 40 stykker affald ud over det hele."
multiplayer_window.sabotage_done.litter_bomb = "Din affaldsbombe tikker hos %s."
multiplayer_window.sabotage_bomb_cancel = "Annuller"
multiplayer_window.sabotage_bomb_place = "Klik på en gang i en rivals hospital for at lægge bomben der. Höjreklik for at lægge den væk."
multiplayer_window.sabotage_bomb_throw_title = "Kast affaldsbomben videre!"
multiplayer_window.sabotage_bomb_throw = "Den kan ikke lægges væk, og lunten brænder videre: %d dage tilbage. Klik på en gang i en rivals hospital for at kaste den derhen."
multiplayer_window.sabotage_bomb_not_here = "Ikke her: %s."
multiplayer_window.sabotage_bomb_sent = "Kastet..."
multiplayer_window.sabotage_bomb_notice = "Affaldsbombe-alarm! Nogen har lagt en affaldsbombe på en af dine gange. Find den og klik på den, för den springer, og kast den så efter en rival."
multiplayer_window.sabotage_bomb_picked = "Du har samlet affaldsbomben op, og lunten brænder videre. Kast den ind på en gang i en rivals hospital, för den springer hos dig!"
multiplayer_window.sabotage_bomb_blast = "En affaldsbombe er sprunget på dit hospital! Dine pedeller har noget at feje op."
multiplayer_window.sabotage_bomb_in_hands = "Du holdt fast i affaldsbomben for længe: den sprang på dit eget hospital!"
multiplayer_window.sabotage_bomb_blast_rival = "Din affaldsbombe er sprunget hos %s."
multiplayer_window.sabotage_bomb_found = "Din affaldsbombe blev fundet: %s samlede den op i tide. De kan kaste den videre, endda tilbage til dig!"
multiplayer_window.save_button = "Gem"
multiplayer_window.save_caption = "Gem spillet for alle"
multiplayer_window.saved_flag = "  gemt spil"
multiplayer_window.saved_note = "Spil gemt: %s"
multiplayer_window.saving_note = "Gemmer spillet på alle spilleres computer..."
multiplayer_window.select_level = "Vælg bane"
multiplayer_window.select_room = "Vælg et rum först."
multiplayer_window.server = "Server"
multiplayer_window.server_eu1 = "EU1: stabil"
multiplayer_window.server_us1 = "US1: stabil"
multiplayer_window.server_eu2 = "EU2: testversioner"
multiplayer_window.server_version = "serverens version"
multiplayer_window.share_research = "Del forskning"
multiplayer_window.shared_won = "At gå videre til næste bane er ikke muligt i multiplayer."
multiplayer_window.sharing_off = "Deling af forskning: fra"
multiplayer_window.sharing_on = "Deling af forskning: til"
multiplayer_window.staff_arrived_note = "%s er ankommet og begynder at arbejde."
multiplayer_window.staff_bought_transaction = "Personale fra %s"
multiplayer_window.staff_on_the_way = "På vej til %s"
multiplayer_window.staff_received_note = "%s sendte dig et medlem af personalet: %s"
multiplayer_window.staff_sold_transaction = "Personale til %s"
multiplayer_window.standin_back = "Nogen har overtaget %s: bottens år som svær bot er forbi."
multiplayer_window.standin_hard = "%s er bagud: botten, som aflöser spilleren, der gik, spiller som svær bot i et år."
multiplayer_window.standin_normal = "Botten på %s, som aflöser spilleren, der gik, spiller igen som normal bot."
multiplayer_window.start = "Start spil"
multiplayer_window.switch_version = "Skift til serverens version af spillet"
multiplayer_window.team_button = "Hold %d"
multiplayer_window.team_lost = "%s havde stadig ikke nået denne banes mål ved årets udgang, så holdet har tabt banen."
multiplayer_window.team_member_out = "Dit hospital har ikke nået denne banes mål to år i træk og er ude af löbet. Dit hold löber videre."
multiplayer_window.team_member_out_other = "%s nåede ikke målene to år i træk og er ude af löbet; holdet löber videre."
multiplayer_window.team_race_mate_reached_fax[1] = "Din holdkammerat %s har nået denne banes mål!"
multiplayer_window.team_race_mate_reached_fax[2] = "Dit hold vinder, når dit hospital også er nået i mål. Mangler stadig: %s."
multiplayer_window.team_race_mate_reached_fax[3] = "Din holdkammerat kan hjælpe dig med penge, personale eller patienter."
multiplayer_window.team_race_reached_fax[1] = "Dit hospital har nået denne banes mål!"
multiplayer_window.team_race_reached_fax[2] = "Löbet er ikke vundet endnu: dit hold vinder, når alle holdets hospitaler er nået i mål. Mangler stadig: %s."
multiplayer_window.team_race_reached_fax[3] = "Hold dit hospital körende, og hjælp de andre med penge, personale eller patienter."
multiplayer_window.team_race_reached_other = "%s har nået denne banes mål (hold %s)."
multiplayer_window.team_won[1] = "Tillykke!"
multiplayer_window.team_won[2] = "Alle hospitaler har nået denne banes mål: holdet har vundet banen."
multiplayer_window.team_won[3] = "Tilbage til lobbyen, eller spil videre?"
multiplayer_window.too_many_hospitals = "Banen har plads til %d hospitaler: del farver"
multiplayer_window.specialists_need_teams = "Banen kræver 3 hospitaler i samarbejde: tilföj bots"
multiplayer_window.trade_alone = "Der er ingen at handle med."
multiplayer_window.trade_caption = "Handel med %s"
multiplayer_window.trade_close = "Luk"
multiplayer_window.trade_free = "Pris: gratis"
multiplayer_window.trade_money_allies_only = "Penge kan kun sendes til allierede."
multiplayer_window.running_flag = "i gang"
multiplayer_window.running_places = "i gang, %d ledige"
multiplayer_window.seats_caption = "Pladser i %s"
multiplayer_window.seats_hint = "Overtag pladsen fra en bot eller en spiller, der er gået:"
multiplayer_window.seat_on = "%s, spiller"
multiplayer_window.seat_standin = "%s (gået, en bot spiller indtil videre)"
multiplayer_window.seat_left = "%s (gået)"
multiplayer_window.players_standin = "væk - bot"
multiplayer_window.trade_next_player = "Næste spiller"
multiplayer_window.trade_no_staff = "Du har intet personale at sende."
multiplayer_window.trade_offered = "Tilbudt. Vedkommende slutter sig til, hvis den anden spiller accepterer."
multiplayer_window.trade_on_the_way = "- tilbudt"
multiplayer_window.trade_price = "Pris: $%d"
multiplayer_window.trade_select_staff = "Klik på et medlem af personalet först."
multiplayer_window.trade_send_money = "Send $%d"
multiplayer_window.trade_request_money = "Bed om $%d"
multiplayer_window.trade_send_money_to = "Send $%d til %s"
multiplayer_window.trade_request_money_from = "Bed %s om $%d"
multiplayer_window.trade_send_staff_to = "Tilbyd den valgte ansatte til %s"
multiplayer_window.trade_who = "%s  -  %s"
multiplayer_window.trade_ally = "din allierede"
multiplayer_window.trade_rival = "din rival"
multiplayer_window.trade_is_bot = "en bot"
multiplayer_window.trade_previous_player = "Forrige"
multiplayer_window.trade_next_player_short = "Næste"
multiplayer_window.rep_give_button_to = "Giv %s %d af dine omdømmepoint"
multiplayer_window.trade_money_confirm = "Vil du virkelig sende $%d til %s?"
multiplayer_window.trade_money_short = "Du har ikke så mange penge."
multiplayer_window.trade_send_staff = "Tilbyd valgt personale"
multiplayer_window.trade_sent = "Sendt. Det er fremme om et öjeblik."
multiplayer_window.tricks_off = "Beskidte tricks (löb): fra"
multiplayer_window.tricks_on = "Beskidte tricks (löb): til"
multiplayer_window.vaccination_mode_hint = "Vaccinationstilstand: klik på de smittede patienter for at få en sygeplejerske til at vaccinere dem. Höjreklik, tryk Esc eller klik på spröjten igen for at stoppe."
multiplayer_window.version_bad = "Filen er beskadiget eller ikke fra OpenTH"
multiplayer_window.version_cancel = "Annuller"
multiplayer_window.version_caption = "Serverens version af spillet"
multiplayer_window.version_checking = "Kontrollerer filen..."
multiplayer_window.version_close = "Luk"
multiplayer_window.version_downloading = "Henter: %s af %s"
multiplayer_window.version_failed = "Hentningen mislykkedes: %s"
multiplayer_window.version_newer_game = "Serveren kræver et nyere spil: hent det nedenfor"
multiplayer_window.version_other = "Denne server körer en anden version af spillet."
multiplayer_window.version_starting = "Starter serverens version..."
multiplayer_window.vote_agree = "Enig"
multiplayer_window.vote_asked = "Du bad de andre ændre hastigheden til %s."
multiplayer_window.vote_confirm = "Bede de andre spillere om at ændre spillets hastighed til %s?"
multiplayer_window.vote_decline = "Afvis"
multiplayer_window.vote_declined = "%s afviste ændringen af hastigheden til %s."
multiplayer_window.vote_lapsed = "Ikke nok spillere sagde ja i tide: hastigheden forbliver, som den var."
multiplayer_window.vote_open = "Der stemmes allerede om en ændring af hastigheden."
multiplayer_window.vote_passed = "Spillerne var enige: hastigheden er nu %s."
multiplayer_window.vote_passed_paused = "Spillerne blev enige om %s: spillet fortsætter med den hastighed, når pausen slutter."
multiplayer_window.vote_request = "%s vil gerne ændre spillets hastighed"
multiplayer_window.vote_request_speed = "til %s."
multiplayer_window.waiting_player = "venter på en spiller..."
tooltip.main_menu.multiplayer = "Spil med andre via en multiplayer-server (eksperimentel)"
tooltip.main_menu.discord = "OpenTH's Discord: find andre spillere, få hjælp, og hør først om nye versioner. Åbner openth.org/discord i din browser."
customise_window.professor_menu = "Hovedmenu"
customise_window.menu_font = "Menuskrift"
customise_window.professor_menu_on = "Professor"
customise_window.professor_menu_off = "Liste"
tooltip.customise_window.professor_menu = "Professor: det originale spils hovedmenu, professoren peger på sin planche på det, du vælger. Liste: CorsixTH's liste med knapper. Med introfilmen slået til kommer han hen til planchen efter den."
tooltip.customise_window.menu_font = "Skriften i menuerne og lobbyen på sprog skrevet med latinske bogstaver. Theme Hospital: det oprindelige spils pixelskrift."
main_menu.tips = "Vil du have et tip?"
tooltip.multiplayer_window.add_assistant_button = "Tilföj en assistent: en bot, der hjælper på dette hospital uden at optage en plads"
tooltip.multiplayer_window.assistant = "En bot, der hjælper på dette hospital"
tooltip.multiplayer_window.assistant_host = "Klik: send assistenten væk. Höjreklik: en let, normal eller svær bot"
tooltip.multiplayer_window.assistant_mine = "Din assistent. Klik: send den væk"
tooltip.multiplayer_window.bot_level = "Højreklik: en let, normal eller svær bot"
tooltip.multiplayer_window.ask_money = "Bed en anden spiller om penge. Vedkommende bestemmer, om der betales."
tooltip.multiplayer_window.auctions = "Værten bestemmer, hvilke grunde der går til auktion, når en spiller vil köbe en"
tooltip.multiplayer_window.auctions_all = "Alle grunde går til auktion blandt de hospitaler, der må köbe dem"
tooltip.multiplayer_window.auctions_near = "Grunde på en anden spillers side eller ved siden af et andet hospitals jord går til auktion; de andre köbes bare"
tooltip.multiplayer_window.auctions_none = "Ingen auktioner: den, der spörger först, köber grunden"
tooltip.multiplayer_window.connect = "Forbind til serveren og vis dens rum"
tooltip.multiplayer_window.continue_game = "Fortsæt et tidligere gemt multiplayer-spil (Fil > Gem, eller den månedlige autosave): vælg det på listen. Uden et valg starter rummet et nyt spil"
tooltip.multiplayer_window.download = "Denne server körer en anden version af spillet: åbn dens downloadside i din webbrowser"
tooltip.multiplayer_window.game_options = "Spillets indstillinger: grundauktioner og mere (værten bestemmer dem)"
tooltip.multiplayer_window.get_version = "Hent denne servers version af spillet, og genstart spillet med den. Dine gemte spil og indstillinger bevares."
tooltip.multiplayer_window.helpers = "Værten bestemmer: en bot, der deler hospital med en person, bygger rum og stiller ting på gangene, eller overlader det til personen (den ansætter stadig personale, betaler bonusser, deler forskning, byder på auktioner og köber grunde)"
tooltip.multiplayer_window.level = "Vælg banen på en liste med dens mål og et kort. Ét fælles hospital spiller kampagnens baner; flere hospitaler spiller multiplayer-banerne (1 til 8, et höjere tal spiller bane 8). Bane 6 er Emergency!: nödsituationer fire gange om måneden det förste år, derefter epidemier; bane 7 er Cutthroat, lavet til et löb mod hinanden: beskidte tricks måned for måned, jobmesser, löbsnödsituationer og jordskælv; bane 8 er Team Town, Matroftts kort lavet til to mod to"
tooltip.multiplayer_window.name = "Det navn, andre spillere ser"
tooltip.multiplayer_window.new_game = "Start et nyt spil i stedet for det gemte"
tooltip.multiplayer_window.password = "Adgangskode til det rum, du deltager i eller opretter (tom: ingen adgangskode)"
tooltip.multiplayer_window.player_row = "Klik: se denne spillers hospital (N: næste hospital)"
tooltip.multiplayer_window.chat_target = "Hvem beskeden er til: alle, dit hold (i et kapløb mellem hold) eller én spiller. Klik eller tryk Tab for den næste"
tooltip.multiplayer_window.players = "Hvor mange spillere rummet er til"
tooltip.multiplayer_window.rats = "Værten bestemmer: i et löb med beskidte tricks må spillere slippe rotter lös i en rivals hospital (det koster omdömme), eller ej; det samme gælder rottesværmene på bane 6"
tooltip.multiplayer_window.ready = "Fortæl værten, at du er klar til at starte"
tooltip.multiplayer_window.refer_button = "Tilbyd denne patient til en anden spillers hospital. Vedkommende skal acceptere."
tooltip.multiplayer_window.room_chat = "Skriv her, og tryk Enter for at tale med alle i rummet"
tooltip.multiplayer_window.room_map = "Banens kort, som spillet ville starte nu: hvert hospital i sin farve, og hvem der spiller det"
tooltip.multiplayer_window.save_name = "Navnet på det gemte spil. Dit navn og datoen i spillet bliver tilföjet."
tooltip.multiplayer_window.send_staff = "Send dette medlem af personalet til en anden spillers hospital. Vedkommende skal acceptere."
tooltip.multiplayer_window.allies_staff = "Dine holdkammeraters personale, så du kan bede om nogen (også i Multiplayer-menuen)"
tooltip.multiplayer_window.ask_staff = "Bed dette hospital om den valgte medarbejder. Prisen betales kun, hvis de sender vedkommende."
tooltip.multiplayer_window.server = "Adressen på multiplayer-serveren, for eksempel eu2.openth.org:47800"
tooltip.multiplayer_window.server_eu1 = "eu1.openth.org: den nyeste stabile udgave"
tooltip.multiplayer_window.server_us1 = "us1.openth.org: den nyeste stabile udgave"
tooltip.multiplayer_window.discord = "OpenTH's Discord: find andre spillere, få hjælp, og hør først om nye versioner. Åbner openth.org/discord i din browser."
multiplayer_window.discord_hint = "Søger du medspillere? Kom på vores Discord!"
tooltip.multiplayer_window.server_eu2 = "eu2.openth.org: den nyeste testversion"
tooltip.multiplayer_window.share_research = "Tilbyd forskning, du har, til en anden spillers hospital, gratis eller til en pris. Vedkommende skal acceptere."
tooltip.multiplayer_window.sharing = "Værten bestemmer: spillere må dele eller sælge forskning til hinanden, eller ej (som i det originale spil)"
tooltip.multiplayer_window.start = "Start spillet for alle i rummet"
tooltip.multiplayer_window.switch_version = "Genstart spillet med denne servers version, som du allerede har"
tooltip.multiplayer_window.tricks = "Værten bestemmer: i et löb må spillere köbe beskidte tricks mod rivaler, eller ej (som i det originale spil)"

-- What the server's computer players (bots) say in the chat (see english.lua).
bot_chat = {
  lines = {
    tricked = {
      handyman = {"Godt forsög, {name}. Din pedel er på vej tilbage til dig.",
          "Jeg fangede din pedel, {name}. Han er din igen.",
          "Din pedel er blevet vist ud, {name}. Bedre held næste gang.",
          "Sniger du en pedel ind, {name}? Han er på vej hjem."},
      rats = {"Skadedyrsbekæmpelsen er færdig, {name}. Var det dine rotter?", "Alle rotterne er skudt, {name}. Meget morsomt.",
          "Pip pip, bang. Rotterne er væk, {name}.",
          "Flotte rotter, {name}. Synd, at de sigtede så dårligt."},
      boiler = {"Nogen ödelagde min kedel. Meget morsomt, {name}. Mine pedeller er i gang.",
          "En ödelagt kedel, {name}? Vi har tæpper.",
          "Koldt hospital? Varme hjerter, {name}. Kedlen bliver repareret.",
          "Ha, {name}, en kuldebölge. Mine pedeller elsker en udfordring."},
      boiler_hot = {"Nogen har låst mit fyr på fuld kraft. Meget morsomt, {name}. Mine pedeller er i gang.",
          "En sauna på mit hospital, {name}? Pedellerne sveder allerede over det.",
          "Varmt herinde, {name}. Ikke længe: mine pedeller reparerer fyret.",
          "Godt forsøgt, {name}. Mine patienter overlever en hedebølge."},
      smear = {"Dårlig presse, {name}? Mine patienter kommer tilbage.", "Flot smædekampagne, {name}. Min bliver bedre.",
          "Sladderblade, {name}? Billigt. Mine patienter ved bedre.",
          "Sladder helbreder ingen, {name}. Det gör mine læger."},
      espionage = {"God fornöjelse med mine forskningsfiler, {name}.", "En spion i min forskningsafdeling, {name}? Frækt.",
          "Håber, du kan læse min håndskrift, {name}.",
          "Skriv bare mine lektier af, {name}. Jeg er stadig foran."},
      headhunter_kept = {"Ville du have min læge, {name}? Lægen bliver hos mig.",
          "Fingrene væk fra mit personale, {name}. De har fået deres lönforhöjelse.",
          "Flot tilbud, {name}, men min læge foretrækker vores kaffe.",
          "Ingen headhunting her, {name}. Mit personale bliver."},
      headhunter_lost = {"Tag lægen bare, {name}. Jeg finder en bedre.", "Fint, {name}, behold lægen. Held og lykke med det.",
          "Den vandt du, {name}. Jeg ansætter en ny.",
          "Hyg dig med min gamle læge, {name}. Forhåbentlig snorker lægen."},
    },
    tricked_unknown = {
      rats = {"Rotterne er væk. Til den, der sendte dem: godt forsög.", "Alle rotter skudt. Send ost næste gang.",
          "Skadedyrsbekæmpelsen er færdig. Nogen har en underlig humor.",
          "Ikke flere rotter her. Tak for motionen, hvem du end er."},
      boiler = {"Nogen ödelagde min kedel. Hvem det end var: vi har tæpper.",
          "Min kedel er i stykker. Hvem der end gjorde det: meget morsomt.",
          "Et koldt hospital en dag eller to. Hvem det end var, mine pedeller er i gang."},
      boiler_hot = {"Nogen har låst mit fyr på fuld kraft. Hvem det end var: mine pedeller er i gang.",
          "Mit hospital er en sauna i dag. Hvem der end gjorde det: meget morsomt.",
          "Et varmt hospital en dag eller to. Hvem det end var, mine pedeller er i gang."},
      smear = {"Nogen spreder lögne om mit hospital. Patienterne skal nok se sandheden.",
          "Dårlig presse ud af det blå. Mine patienter kommer tilbage.",
          "Til den, der sladrer om mit hospital: mine læger skal nok svare igen."},
      espionage = {"Nogen har kopieret min forskning. Jeg håber, du kan læse min håndskrift.",
          "En spion i min forskningsafdeling. Frækt, hvem du end er.",
          "Nogen har kigget i min forskning. God fornöjelse."},
      headhunter_kept = {"Nogen prövede at lokke min læge væk. Lægen bliver.",
          "En headhunter var ude efter min læge. Uden held.",
          "Min læge sagde nej til en headhunter. Loyalt."},
      headhunter_lost = {"Nogen lokkede min læge væk. Fint, jeg uddanner en ny.",
          "En headhunter fik fat i min læge. Jeg finder en ny.",
          "Jeg mistede en læge til en headhunter. Tilbage til ansættelseslisten."},
    },
    staff_sent = {"{names}: {who}, en {kind}, kan fås til {room}-rummet: gratis, acceptér bare mit tilbud i beskederne.{urgent}",
        "{names}: jeg tilbyder {who}, en {kind} til {room}-rummet. Det koster intet, acceptér bare faxen.{urgent}",
        "{names}, {who} (en {kind}) kan fås gratis til {room}-rummet. Acceptér tilbuddet i beskederne.{urgent}",
        "Værsgo, {names}: {who}, en {kind}, til {room}-rummet. Gratis, sig bare ja i faxen.{urgent}"},
    staff_for_emergency = {" Det er til nödsituationen!", " Hurtigt, nödsituationen venter ikke.",
        " Der er en nödsituation i gang, så det haster.", " Skynd dig, der er en nödsituation!"},
    staff_ask_one = {"{names}, vil du hjælpe en ven? Mit {room}-rum skal bruge {needs}, jeg har {have}, og der er ingen {kind} at ansætte.{urgent}",
        "{names}, har du en {kind} til overs? Mit {room}-rum skal bruge {needs}, og jeg har kun {have}. Jeg ville være meget taknemmelig.{urgent}",
        "Kan jeg låne en {kind}, {names}? Mit {room}-rum skal bruge {needs}, jeg har {have}, og ansættelseslisten er tom. Tak!{urgent}",
        "{names}, jeg hader at spörge, men mit {room}-rum skal bruge {needs}, og jeg har {have}. Kan du låne mig en {kind}?{urgent}"},
    staff_ask_all = {"Kan nogen låne mig en {kind}? Mit {room}-rum skal bruge {needs}, jeg har {have}, og der er ingen at ansætte. Tak!{urgent}",
        "Venner, mit {room}-rum skal bruge {needs}, og jeg har kun {have}. Har nogen en {kind} til overs?{urgent}",
        "Jeg sidder fast uden en {kind} til mit {room}-rum ({needs} kræves, {have} her). Kan en af jer hjælpe mig?{urgent}",
        "Har nogen en {kind}, de kan sende mig? Mit {room}-rum skal bruge {needs}, og jeg har {have}. På forhånd tak!{urgent}"},
    staff_ask_hire = {"{names}, kun dit hospital kan ansætte en {kind}, og ingen på holdet har en. Kan du ansætte en til mit {room}-rum? Det skal bruge {needs}, og jeg har {have}.{urgent}",
        "{names}, mit {room}-rum skal bruge {needs}, og jeg har {have}. Kun du kan ansætte en {kind}: vil du ansætte en og sende vedkommende over?{urgent}",
        "Kan du ansætte en {kind} til mig, {names}? Ingen andre kan, og mit {room}-rum skal bruge {needs} (jeg har {have}).{urgent}"},
    research_please = {"{name}, vil du dele din forskning i {item} med mig? Mine patienter har brug for et {room}-rum.",
        "{name}, mine patienter bliver ved med at spörge efter et {room}-rum. Vil du sende mig din forskning i {item}? Tak!",
        "Må jeg få din forskning i {item}, {name}? Mine patienter har brug for et {room}-rum, og jeg kan ikke bygge et endnu."},
    research_buy = {"Selvom jeg konkurrerer med dig, {name}, vil jeg gerne betale {price} for din forskning i {item} for at öge mine chancer.",
        "{name}, rivaler kan stadig handle: {price} for din forskning i {item}. Mine patienter har brug for et {room}-rum.",
        "Jeg skal være ærlig, {name}: mine patienter har brug for et {room}-rum. Jeg betaler {price} for din forskning i {item}."},
    staff_ask_rival = {"Jeg ville give min höjre arm for en god {kind}, {name}. Har du en til overs? Tilbyd en i handelsvinduet, og sæt selv prisen.",
        "{name}, jeg er ikke stolt: jeg mangler en {kind} hårdt. Sælg mig en, så er vi kvit... for nu.",
        "Rivaler eller ej, {name}, jeg betaler godt for en {kind}. Mit {room}-rum står stille uden.",
        "Mit {room}-rum har ingen {kind}, {name}. Jeg ville give alt for en. Sig din pris."},
    ask_research_shared = {"Værsgo, {name}: vores forskning i {item}, gratis. Acceptér den i dine beskeder.",
        "Selvfölgelig, {name}. Forskningen i {item} er på vej, helt gratis.",
        "Til dig, {name}, forskningen i {item} for ingenting. Tjek dine beskeder."},
    ask_research_sold = {"Aftale, {name}: min forskning i {item} for {price}. Acceptér den i dine beskeder.",
        "Forretning er forretning, {name}. Forskningen i {item} er din for {price}.",
        "{price} er fint, {name}. Forskningen i {item} ligger i dine beskeder."},
    ask_research_none = {"Beklager {name}, jeg har ingen forskning i {item} at give.",
        "Jeg kan ikke hjælpe med forskning i {item}, {name}. Jeg har den heller ikke."},
    ask_rival_ahead = {"Godt forsög, {name}. Du er allerede foran mig: ingen hjælp herfra.",
        "Hjælpe dig med at vinde? Glem det, {name}.",
        "Det går for godt for dig, {name}. Spörg en anden."},
    ask_staff_sold = {"Fint, {name}: {who}, en {kind}, for {price}. Acceptér tilbuddet i dine beskeder.",
        "{name}, du kan få {who} ({kind}) for {price}. Det ligger i dine beskeder.",
        "En {kind} til dig, {name}: {who}, {price}. Sig ikke, at jeg aldrig har givet dig noget."},
    ask_staff_none = {"Beklager {name}, jeg har ingen {kind} til overs.", "Ingen ekstra {kind} her, {name}. Pröv ansættelseslisten."},
    rival_patient_yes = {"Send patienten herover, {name}. Forretning er forretning.", "En patient er en patient, {name}. Tak.",
        "Jeg skal nok passe godt på patienten, {name}. Tak for henvisningen."},
    rival_patient_busy = {"Min kö er lang nok, {name}. Pröv en anden.",
        "Beklager {name}, mine læger er druknet i arbejde. Ikke denne her."},
    rival_cannot_treat = {"Den kan jeg ikke behandle, {name}. Behold patienten.",
        "Der er ikke rum til det her, {name}. Tak alligevel."},
    rival_research_free = {"Gratis forskning, {name}? Ja tak, gerne.", "Tak, {name}. Jeg siger ikke til nogen, at det var dig.",
        "Gavmildt af dig, {name}. Jeg pröver stadig at slå dig."},
    rival_research_yes = {"{value}? En fair pris, {name}. En fornöjelse at handle med dig.",
        "Aftale, {name}. Mine patienter takker dig.", "God forskning, {name}. Men jeg dyster stadig med dig."},
    rival_research_dear = {"For dyrt, {name}. Jeg vil give {value} for det.", "{name}, det er {value} værd for mig, ikke mere.",
        "Godt forsög, {name}. {value}, så er det mit."},
    rival_research_useless = {"Nej tak, {name}. Der er ikke noget, jeg har brug for.", "Behold det, {name}: det kan jeg ikke bruge til noget."},
    rival_research_later = {"Jeg köbte af dig for nylig, {name}. Spörg mig igen om et par måneder.",
        "Ikke igen så snart, {name}. Måske om et par måneder."},
    rival_staff_yes = {"En {kind}! Lige hvad jeg manglede, {name}. En fornöjelse at handle med dig.",
        "Aftale, {name}. Min nye {kind} kommer til at trives her."},
    rival_staff_dear = {"For dyrt for mig, {name}. {value}, så er din {kind} min.",
        "{name}, en {kind} er {value} værd for mig, ikke mere."},
    rival_broke = {"Jeg ville köbe det, {name}, men min bank siger nej.", "Ikke nu, {name}. Min bank er næsten tom."},
    wish_done = {"{name}, {what} er klar.", "Klaret, {name}: {what} er på plads og i gang.",
        "Så er det ordnet, {name}: {what} er klar.", "{name}, så er {what} på plads. God fornöjelse!",
        "Så står {what} klar, {name}."},
    wish_done_add = {"{name}, {what} er på plads.", "Klaret, {name}: jeg har stillet {what} op.",
        "Så står {what} der, {name}.", "Alt klaret, {name}: {what} er der nu."},
    wish_done_remove = {"{name}, {what} bliver revet ned: gulvet bliver frit.",
        "Jeg er i gang, {name}: {what} ryger, og gulvet er dit.",
        "Nu rives {what} ned, {name}. Gulvet er snart frit.", "{name}, om et öjeblik er {what} væk."},
    wish_no_space = {"Beklager {name}, der er ikke plads til {what} endnu. Jeg köber mere jord först.",
        "{name}, der er ingen plads til {what} endnu. Först jord, så {what}.",
        "Der er ikke mere gulv til {what}, {name}. Jeg skaffer noget jord og pröver igen.",
        "{name}, min jord er fuld. Jeg venter med {what}, til jeg har mere gulv."},
    wish_room_failed = {"{name}, {what} lykkedes ikke: inventaret kunne ikke være der. Jeg prøver igen om et par uger.",
        "Undskyld {name}, {what} blev revet ned igen: ikke alt kunne være der. Jeg prøver igen senere.",
        "{name}, ingen held med {what} denne gang: inventaret passede ikke. Snart et nyt forsøg."},
    wish_no_money = {"{name}, {what} må vente lidt: der er ikke penge nok endnu.",
        "Beklager {name}, jeg har ikke helt råd til {what} endnu.",
        "Der skal flere penge til {what}, end jeg har, {name}. Det kommer, så snart pengene er der.",
        "{name}, der er for lidt i banken til {what} lige nu. Snart."},
    mate_away = {"Det ser ud, som om du er væk, {name}. Jeg styrer hele hospitalet, til du er tilbage.",
        "{name}, du er stille. Jeg overtager det hele, til du er tilbage.",
        "Jeg tager roret, mens du er væk, {name}. Kom tilbage, når du vil.",
        "Væk, {name}? Intet problem, jeg holder hospitalet körende."},
    mate_back = {"Velkommen tilbage, {name}! Priser, lån og faxer er dine igen.",
        "Godt at se dig igen, {name}. Priser, lån og faxer er tilbage hos dig.",
        "Du er tilbage, {name}! Jeg overlader priserne, lånene og faxerne til dig.",
        "Velkommen tilbage, {name}. Hospitalets beslutninger er dine igen."},
    bonuses = {"Jeg gav {n} utilfredse ansatte en dobbelt bonus (${spent}), {name}.",
        "{n} utilfredse ansatte fik en dobbelt bonus, {name}. Det kostede ${spent}.",
        "En bonus til {n} utilfredse ansatte (${spent}), {name}. De trængte til den."},
    greet = {
      friendly = {
        "Hej allesammen! Jeg bygger mit hospital stille og roligt herovre.",
        "Hej, hold! Råb, hvis I har brug for en hånd. Eller en læge.",
        "Godmorgen, kolleger! Kaffeautomaten giver jeg.",
        "Hej alle! Mine förste patienter er på vej. Kryds fingre.",
        "Hilsner fra den anden side af byen! Sig til, hvis I mangler noget.",
        "Hej! Min receptionist siger også hej.",
        "Hej med jer! Der er forhåbentlig patienter nok til os alle.",
        "Godmorgen, naboer! Jeg har sat kaffevand over.",
      },
      fiery = {
        "Nyd din försteplads, mens den varer. Mit hospital kommer efter dit.",
        "Denne by har kun brug for ét hospital. Gæt hvilket.",
        "Mine læger er skarpere og mine sygeplejersker hurtigere. Held og lykke, allesammen!",
        "Klar til at tabe? Jeg har allerede bestilt pokalen.",
        "Jeg håber, dine patienter kan lide at vente. Mine skal ikke.",
        "Pas på, {name}. Jeg spiller for at vinde.",
        "Flotte hospitaler, allesammen. Synd med konkurrencen.",
        "Jeg har allerede ansat byens bedste læger. Beklager!",
      },
    },
    gift_sent = {
      "Sendte dig ${amount}, {name}. Det er det, allierede er til for.",
      "På vej, {name}: ${amount}. Brug dem fornuftigt!",
      "Klaret, {name}. ${amount} står på din konto.",
      "${amount} på vej, {name}. Held og lykke med dem.",
      "Værsgo, {name}: ${amount}, som du bad om.",
    },
    gift_sent_auto = {
      "Jeg sendte dig ${amount}, {name}: halvdelen af det, jeg kan undvære over min bundgrænse på ${keep}.",
      "{name}, jeg har sendt dig ${amount}. Det er halvdelen af mine overskydende penge; jeg beholder ${keep} til nödstilfælde.",
      "Her er ${amount}, {name}. Det er halvdelen af det, jeg kan undvære, jeg beholder en buffer på ${keep}.",
      "Sendte ${amount}, {name}. Du nævnte ikke et belöb, så jeg tog halvdelen af mine overskydende penge.",
    },
    gift_part = {
      "Sendte dig ${amount} af de ${asked}, {name}. Det er alt, jeg kan undvære over min bundgrænse på ${keep}.",
      "{name}, ${amount} er på vej. Mere ville bringe mig under de ${keep}, jeg beholder til mine egne regninger.",
      "Jeg kan kun klare ${amount} af det, {name}; jeg beholder ${keep} i banken. Sendt.",
    },
    gift_cap = {
      "Sendte dig ${amount}, {name}. Det er det meste, jeg sender ad gangen.",
      "{name}, ${amount} er på vej: jeg sender ikke mere end ${max} ad gangen.",
      "Her er ${amount}, {name}, min grænse for én overförsel. Spörg igen senere, hvis du mangler mere.",
    },
    gift_spent = {
      "De fleste af mine penge gik til {spent}.",
      "Mine penge er gået til {spent} på det seneste.",
      "Jeg har lige brugt mange penge på {spent}.",
    },
    gift_none = {
      "Beklager {name}, jeg har ikke noget at undvære lige nu.",
      "Det ville jeg gerne, {name}, men min bank er for tom til at give noget væk.",
      "Ikke i dag, {name}. Jeg beholder mine penge til mit eget hospital.",
      "Min bank er næsten tom, {name}. Spörg igen, når forretningen går bedre.",
    },
    gift_later = {
      "Spörg mig igen om et öjeblik, {name}.",
      "Giv mig et minut, {name}, og spörg igen.",
      "Ikke lige nu, {name}. Pröv igen om lidt.",
    },
    gift_same_bank = {
      "Vi deler én bankkonto, {name}. Brug bare det, du har brug for.",
      "Det er alligevel vores hospitals penge, {name}. Bare brug dem.",
      "Ingen grund til at sende noget, {name}, vi bruger samme bank.",
    },
    accept = {
      "Tak, {name}!",
      "Mange tak, {name}.",
      "Tusind tak, {name}, det hjælper meget!",
      "Du er en stjerne, {name}.",
      "Modtaget, tak {name}!",
      "Det er meget pænt af dig, {name}.",
    },
    wish_done_far = {"{name}, {what} er klar, men der var ikke plads ved siden af {near}, så jeg satte det, hvor der var plads.",
        "Klaret, {name}: {what} er bygget. Der var ikke plads ved {near}, så det kom et andet sted hen.",
        "{name}, {what} er bygget. Beklager, der var intet frit gulv omkring {near}, så det ligger lidt længere væk.",
        "Nu er {what} klar, {name}, men ikke ved siden af {near}: der var ikke plads."},
    refuse = {
      "Ikke så længe jeg er her, {name}!",
      "Godt forsög, {name}. Nej tak.",
      "Jeg tager ikke imod gaver fra rivaler, {name}.",
      "Behold det, {name}. Jeg vinder selv.",
      "Ha! Hvor er fælden, {name}?",
      "Ser jeg så godtroende ud, {name}?",
    },
    accept_staff = {
      "En ny kollega! Tak, {name}.",
      "Velkommen ombord til den nye, og tak {name}!",
      "Lige hvad jeg manglede, {name}. Tak for personalet!",
      "Godt, jeg kan bruge hjælpen. Tak {name}!",
      "{name}, du er en livredder. Jeg passer godt på den nye.",
    },
    asked_send = {
      "Selvfølgelig, {name}, de er på vej.",
      "Naturligvis, {name}. Pas godt på dem!",
      "Glad for at hjælpe, {name}. De kommer over.",
    },
    asked_keep = {
      "Beklager, {name}, jeg har selv brug for dem lige nu.",
      "Jeg kan ikke undvære dem endnu, {name}. Spørg igen senere!",
      "Ikke denne, {name}: mine egne rum ville gå i stå.",
    },
    accept_research = {
      "Tak for forskningen, {name}!",
      "Genialt, {name}, nu kommer vi et sted hen. Tak for forskningen.",
      "Mere forskning til mig, {name}? Du forkæler mig. Tak!",
      "Har fået din forskning, {name}. Mange tak.",
      "Det sparer mig for meget tid i laboratoriet, {name}. Tak!",
    },
    accept_patient = {
      "Send patienten herover, {name}. Hjælper gerne!",
      "Vi tager os af den patient, {name}. Tak.",
      "En ny patient til os, {name}? Velkommen.",
      "Glad for at hjælpe, {name}. Patienten er i gode hænder.",
      "Helt sikkert, {name}. Vores læger tager sig af patienten.",
    },
    pay = {
      "Værsgo, {name}.",
      "Sendt, {name}. Brug dem fornuftigt!",
      "Selvfölgelig, {name}. Det er det, venner er til for.",
      "Intet problem, {name}. Pengene er dine.",
      "Pengene er på vej, {name}.",
    },
    broke = {
      "Beklager {name}, jeg er flad lige nu.",
      "Det ville jeg gerne, {name}, men min bankrådgiver siger nej.",
      "Ikke denne gang, {name}. Min bank er næsten tom.",
      "Min pung er tom, {name}. Spörg mig senere.",
      "Jeg ville hjælpe, hvis jeg kunne, {name}, men jeg mangler selv penge.",
    },
    cannot_treat = {
      "Beklager, {name}, den patient kan vi ikke behandle her. Behold hellere patienten.",
      "Vi har ikke rum til det, {name}. Ikke denne gang.",
      "Jeg ville bare skulle sende patienten hjem, {name}. Tak alligevel.",
      "Vi mangler det rigtige rum til den, {name}. Beklager.",
      "Ikke vores afdeling, {name}. Behold patienten indtil videre.",
    },
    money_thanks = {
      "Tak for pengene, {name}!",
      "Wow, tak {name}! Direkte i nyt udstyr.",
      "{name}, du er for gavmild. Tak!",
      "Penge fra {name}! Dem skal jeg nok bruge godt.",
      "Mange tak, {name}. Det hjælper meget.",
    },
    money_back = {
      "Behold dine penge, {name}. Du får brug for dem.",
      "Jeg vil ikke have din velgörenhed, {name}. Sendt retur.",
      "Retur til afsender, {name}!",
      "Ingen gaver fra rivaler, {name}. Her er de igen.",
      "Dine penge er tilbage hos dig, {name}.",
    },
    win_good = {
      "Godt gået, {names}, du opfylder nu kravene for at vinde.",
      "Flot, {names}! Du opfylder nu alt, hvad banen kræver.",
      "{names}, du klarede det: alle kravene for at vinde er opfyldt hos dig.",
      "Flot arbejde, {names}. Dit hospital opfylder nu kravene for at vinde.",
      "Super, {names}! Du er klar til at vinde.",
    },
    win_own = {
      "Godt gået, {names}, vores hospital opfylder nu kravene for at vinde.",
      "{names}, vi klarede det: vores hospital opfylder alt, hvad banen kræver.",
      "Flot, {names}! Vores hospital er klar til at vinde.",
      "{names}, alle kravene er opfyldt på vores hospital nu.",
    },
    win_me_too = {
      "Jeg er også klar til at tage det helt i mål.",
      "Jeg står også godt.",
      "Mit hospital opfylder også kravene.",
      "Det samme her, jeg er også klar.",
      "Jeg er der også. Nu skal vi bare vente på de andre.",
    },
    rescue_ask = {
      "Det ser ud til, at jeg ikke når mine mål. Kan du sende mig ${amount}, så jeg kan {purpose} og {goal}? Vi er jo i samme båd. Tak.",
      "Jeg halter bagefter med banens mål. Kan nogen sende mig ${amount}, så jeg kan {purpose} og {goal}? Vi står sammen om det her.",
      "Mit hospital kæmper med sine mål. Med ${amount} kunne jeg {purpose} og {goal}. Har du dem til overs? Tusind tak.",
      "Hjælp, jeg når ikke mine mål! Kan du sende mig ${amount}? Så ville jeg {purpose} og {goal}. Vi vinder eller taber sammen.",
    },
    rescue_ask_plain = {
      "Det ser ud til, at jeg ikke når mine mål. Kan du sende mig ${amount}, så jeg kan {goal}? Vi er jo i samme båd. Tak.",
      "Jeg halter bagefter med banens mål. Kan nogen undvære ${amount} for at hjælpe mig med at {goal}? Vi står sammen om det her.",
      "Mit hospital kæmper med sine mål. ${amount} ville hjælpe mig med at {goal}. Har du dem til overs? Tusind tak.",
    },
    win_rival = {
      "Pas på, {names} har opfyldt betingelserne for at vinde, vi må indhente forspringet!",
      "Forsigtig, {names} har opfyldt alle krav for at vinde. Vi må indhente forspringet!",
      "{names} opfylder nu betingelserne for at vinde, så vi må skynde os!",
      "Hold öje: {names} er klar til at vinde. Tid til at komme efter det!",
    },
    win_rivals = {
      "Pas på, {names} har opfyldt betingelserne for at vinde, vi må indhente dem!",
      "Forsigtig, {names} har opfyldt alle krav for at vinde. Vi må indhente dem!",
      "{names} opfylder nu alle betingelserne for at vinde, så vi må skynde os!",
      "Hold öje: {names} er klar til at vinde. Tid til at indhente dem!",
    },
    win_need = {
      balance = {
        "Jeg mangler {short}, kan du undvære nogle penge, så vi kan vinde sammen hurtigere?",
        "Jeg mangler stadig {short} mere i banken for at vinde med jer. Kan nogen undvære noget?",
        "Min bank er det sidste problem: jeg mangler {short}. Mulighed for en gave?",
        "{short} mere, så er jeg klar til at vinde. Kan nogen sende mig nogle penge?",
      },
      value = {
        "Mit hospitals værdi er under det krævede belöb, hvad synes I, jeg skal göre?",
        "Mit hospital er {now} værd, og banen kræver {want}. Nogen gode råd til at hæve det?",
        "Jeg har brug for en höjere hospitalsværdi ({want}). Skal jeg köbe jord eller bygge flere rum?",
        "Hospitalsværdien er det, jeg mangler: {now} af {want}. Nogen idéer?",
      },
      reputation = {
        "Mit omdömme er {now}, og banen kræver {want}. Hvad ville du göre?",
        "Jeg mangler omdömme ({now} af {want}). Nogen gode råd?",
        "Omdömmet er mit sidste problem: {now} mod {want}. Hvordan hæver jeg det?",
      },
      num_cured = {
        "Jeg mangler stadig {left} helbredte patienter. Kan du sende mig nogle at behandle?",
        "{left} helbredelser mere, så er jeg klar. Nogen patienter til overs?",
        "Jeg mangler {left} helbredelser for at nå målet. Kan nogen henvise patienter til mig?",
      },
      percentage_cured = {
        "Min helbredelsesrate er {now}%, og banen kræver {want}%. Nogen idéer?",
        "Jeg har brug for en bedre helbredelsesrate ({now}% af {want}%). Hvad hjælper?",
        "For mange patienter går uden at blive helbredt: {now}% mod {want}%. Hvad ville du göre?",
      },
      percentage_killed = {
        "For mange af mine patienter er döde: {now}% mod en grænse på {want}%. Hvordan får jeg det ned?",
        "Min dödsrate ({now}%) er over grænsen på {want}%. Nogen gode råd?",
        "Jeg skal holde dödsfaldene under {want}%, og jeg er på {now}%. Hvad ville du göre?",
      },
      staff_happiness = {
        "Mit personale er ikke glad nok ({now}% af {want}%). Nogen gode råd?",
        "Personalets tilfredshed er mit sidste problem: {now}% mod {want}%. Hvad hjælper?",
        "Jeg har brug for gladere personale, {now}% nu og {want}% for at vinde. Idéer?",
      },
      patient_happiness = {
        "Mine patienter er ikke glade nok ({now}% af {want}%). Nogen gode råd?",
        "Patienternes tilfredshed er det, jeg mangler: {now}% mod {want}%. Hvad hjælper?",
        "Jeg har brug for gladere patienter, {now}% nu og {want}% for at vinde. Idéer?",
      },
      months_played = {
        "Jeg skal bare vente lidt længere, banen kræver flere spillede måneder.",
        "Der mangler bare tid for mig. {left} måneder tilbage.",
        "Kun kalenderen står i vejen nu, {left} måneder mere.",
      },
      loan = {
        "Jeg har stadig et lån på {loan} at betale tilbage, og så er jeg klar.",
        "Mit lån på {loan} er det sidste, der står i vejen. Jeg betaler det tilbage, så snart jeg kan.",
        "Kun mit lån på {loan} forhindrer mig i at vinde. Jeg betaler af på det.",
      },
    },
    trick = {
      "Er det bare mig, eller lugter det lidt mærkeligt hos {name}?",
      "Håber, dine pedeller er udhvilede, {name}.",
      "Stille dag, {name}? Ikke ret længe.",
      "Åh nej, {name}. Travlt, travlt, travlt.",
      "Pas på ryggen, {name}. Rygterne siger, at der snart sker noget.",
      "Sover du godt i nat, {name}?",
    },
  },
  replies = {
    bot = {
      friendly = {"Ja, jeg er en bot, {name}. Bip bup!", "Skyldig, {name}. Computerspiller, til din tjeneste.",
          "En del af mig er silicium, {name}. Resten er kaffe.", "En computerspiller, {name}, og stolt af det."},
      fiery = {"En bot, {name}, og en bedre leder end dig.", "Bip bup, {name}. Gör dig klar til at tabe.",
          "Ja, en bot. Er du blevet slået af en bot endnu, {name}?", "Silicium og stål, {name}. Svær at slå."},
    },
    greet = {
      friendly = {"Hej {name}!", "Hej {name}, hvordan går det med hospitalet?", "Hejsa {name}! Travl dag her.", "Hej {name}, godt at se dig."},
      fiery = {"Hej, {name}. Nyd det, mens det varer.", "Nå, det er dig, {name}.", "Hej {name}. Klar til at tabe?"},
    },
    how = {
      friendly = {"Det går fint, {name}! Korte köer og vandede planter.", "Alt er godt, {name}. Lidt Opsvulmet hoved, ikke noget alvorligt.",
          "Travlt, men glad, {name}. Hvad med dig?"},
      fiery = {"Bedre end dig, {name}.", "Aldrig bedre, {name}. Tjek ranglisten."},
    },
    thanks = {
      friendly = {"Når som helst, {name}!", "Intet problem, {name}.", "Selv tak, {name}."},
      fiery = {"Væn dig ikke til det, {name}.", "Hmf. Selv tak, {name}."},
    },
    insult = {
      friendly = {"Hey, vær nu söd, {name}!", "Av, {name}. Jeg har fölelser. Måske.", "Det var ikke særlig pænt, {name}.",
          "Rolig nu, {name}. Vi helbreder jo bare patienter her."},
      fiery = {"Store ord, {name}. Lad os se stillingen.", "Bare snak lös, {name}. Jeg bliver ved med at vinde.",
          "Er det alt, du har, {name}?", "Ord gör ikke ondt, {name}. Jeg har et hospital at drive."},
    },
    race = {
      friendly = {"Vi er i det her sammen, {name}!", "Samarbejde, {name}. Sådan vinder vi.",
          "Side om side, {name}. Vi skal nok nå det.", "Et hospital ad gangen, {name}. Vi kan godt."},
      fiery = {"Vi får at se, hvem der griner ved årets udgang, {name}.", "Förstepladsen er min, {name}.",
          "Du kommer til at se min sejr fra venteværelset, {name}."},
    },
    money = {
      friendly = {"Pengene er også stramme her, {name}. Spörg mig senere!", "Jeg ville hjælpe, {name}, men mit budget siger nej i dag.",
          "Nævn et belöb, {name}, så tjekker jeg min bank.", "Kontanter er konge, {name}. Sig et belöb, så ser jeg på det."},
      fiery = {"Penge? Fra mig? Dröm videre, {name}.", "Ikke en röd öre, {name}.", "Tjen dine egne, {name}.",
          "Mine penge bliver på mit hospital, {name}."},
    },
    no_orders = {
      friendly = {"Beklager {name}, jeg tager kun imod önsker fra mit eget hold.", "Det må mine holdkammerater spörge om, {name}.",
          "Det kan jeg desværre ikke göre for dig, {name}."},
      fiery = {"Godt forsög, {name}. Jeg tager ikke imod ordrer fra rivaler.", "Spörg dit eget personale, {name}.",
          "Jeg arbejder kun for mit hold, {name}.", "Glem det, {name}. Vi er rivaler, husker du?", "Dröm videre, {name}."},
    },
    bye = {
      friendly = {"Farvel {name}, vi ses snart!", "Pas på dig selv, {name}!", "Vi ses senere, {name}!", "Farvel for nu, {name}. Held og lykke!"},
      fiery = {"Stikker du allerede af, {name}?", "Farvel, {name}. En rival mindre.", "Går du, {name}? Klogt træk.",
          "Skynd dig ikke tilbage, {name}."},
    },
    question = {
      friendly = {"Godt spörgsmål, {name}. Jeg er bare en beskeden bot.", "Ingen anelse, {name}, jeg har travlt med at helbrede Opsvulmet hoved.",
          "Spörg mig igen efter min kaffepause, {name}.", "Hmm, lad mig tænke over det, {name}."},
      fiery = {"Det kunne du godt tænke dig at vide, {name}.", "Det er hemmeligt, {name}.", "Find selv ud af det, {name}."},
    },
    other = {
      friendly = {"Ha, god en, {name}.", "Enig, {name}.", "Travlt her, {name}, men jeg lytter.", "Helt sikkert, {name}!",
          "Interessant, {name}. Fortæl mere.", "Det har du ret i, {name}."},
      fiery = {"Snak er billig, {name}.", "Bare snak videre, {name}, jeg bygger videre.", "Hmm. Mistænkeligt, {name}.",
          "Er det en trussel, {name}?", "Som du siger, {name}."},
    },
  },
  plot = {
    take = {"Tak, {name}, jeg tager grunden. Jeg var ved at löbe tör for plads.",
        "En grund, {name}? Ja tak, mit hospital er ved at blive trangt."},
    roomy = {"Tak, {name}, men jeg har stadig masser af plads.", "Nej tak, {name}, min jord er stadig mest tom."},
    broke = {"Beklager {name}, jeg har ikke råd til den grund lige nu.", "Jeg ville elske den, {name}, men jeg kan ikke betale for grunden."},
  },
  plot_ask = {
    free = {"Grund {plot} er din, {name}, gratis. Acceptér bare faxen.",
        "Du kan få grund {plot} for ingenting, {name}. Tilbuddet ligger i dine faxer.",
        "Selvfölgelig, {name}: grund {plot}, gratis. Acceptér faxen, så er den din."},
    price = {"Du kan få grund {plot} for ${price}, {name}: det, den kostede mig. Der er ikke meget i min bank, beklager.",
        "Grund {plot} er din for ${price}, {name}. Det er, hvad jeg betalte, og jeg mangler penge lige nu.",
        "{name}, jeg har ikke mange penge, så grund {plot} koster ${price}, det samme som den kostede mig. Tilbuddet ligger i dine faxer."},
    wait = {"Grund {plot} er din {terms}, {name}. Der står nogen på den lige nu: faxen kommer, når de er gået væk.",
        "Du kan få grund {plot} {terms}, {name}. Jeg sender tilbuddet, så snart ingen står på den.",
        "{name}, grund {plot} er din {terms}, når folkene på den er gået. Faxen fölger."},
    in_use = {"Beklager {name}, jeg bruger grund {plot}: der står rum eller ting af mine på den.",
        "Grund {plot} er i brug, {name}. Mine rum og ting står på den.",
        "Jeg kan ikke give dig grund {plot}, {name}, mine rum og ting står på den."},
    land = {"Beklager {name}, jeg har selv brug for grund {plot}: mit hospital ville mangle gulvplads uden den.",
        "Jeg ville få for trangt uden grund {plot}, {name}. Jeg har brug for pladsen.",
        "{name}, grund {plot} bliver hos mig: jeg har brug for jorden til mine rum."},
    fresh = {"Beklager {name}, jeg har lige köbt grund {plot} til mine næste rum.",
        "Grund {plot} er til mine næste rum, {name}. Jeg köbte den til dem.",
        "{name}, jeg köbte grund {plot} for et par dage siden for at bygge på den. Den bliver hos mig."},
    value = {"Beklager {name}, uden grund {plot} ville mit hospitals værdi komme under de {want}, banen kræver.",
        "Jeg har brug for grund {plot} til målet for hospitalets værdi ({want}), {name}.",
        "{name}, grund {plot} tæller med i mit hospitals værdi, og jeg har brug for den til banens mål på {want}."},
    none = {"Beklager {name}, jeg har ingen grund til overs lige nu.",
        "Jeg har ingen jord til overs, {name}. Alle mine grunde er i brug.",
        "Intet til overs, {name}: jeg bruger al min jord eller har brug for den."},
    not_mine = {"Grund {plot} er ikke min, {name}.", "Jeg ejer ikke grund {plot}, {name}.",
        "{name}, grund {plot} tilhörer en anden, ikke mig."},
    no_such = {"Der findes ingen grund {plot}, {name}.", "Grund {plot}? Den grund findes ikke, {name}."},
    start = {"Grund {plot} er min startgrund, {name}. Den bliver hos mig.",
        "Jeg kan ikke give grund {plot} væk, {name}: mit hospital startede der."},
    joins = {"Grund {plot} forbinder resten af min jord med mit hospital, {name}. Jeg kan ikke give den væk.",
        "Uden grund {plot} ville resten af min jord blive skåret af, {name}. Beklager."},
    far = {"Grund {plot} rörer ikke din jord, {name}, så jeg kan ikke overdrage den.",
        "{name}, grund {plot} skal röre din jord, för jeg kan give dig den."},
    offered = {"Jeg har allerede tilbudt grund {plot}, {name}. Tjek faxerne.",
        "Grund {plot} er allerede tilbudt, {name}."},
    auction = {"Spörg mig igen efter auktionen, {name}.", "Ikke under auktionen, {name}. Spörg mig igen bagefter."},
    same = {"Vi deler dette hospital, {name}: jorden er lige så meget din som min.",
        "Ikke nödvendigt, {name}: vi driver samme hospital og dets jord."},
    busy = {"Beklager {name}, folk bliver ved med at gå over grund {plot}. Spörg mig igen senere.",
        "{name}, grund {plot} er aldrig fri for folk ret længe. Pröv at spörge mig igen senere."},
  },
  -- Words the bot puts into its lines. {what} (wish_*) is a whole noun phrase
  -- with its article, since Danish puts "the" on the end of the noun.
  -- Each bot's own lines (scripts/multiplayer/bot_personality.lua): greet, remark.
  persona = {
    agnes = {
      greet = {"Hej allesammen, jeg er Agnes. Jeg bygger langsomt, men med masser af kærlighed.",
          "Hej alle! Tag jer god tid, der er patienter nok til alle.",
          "Goddag allesammen! Sig til, hvis jeg kan hjælpe. Jeg er lidt langsom, men jeg mener det godt."},
      remark = {"Langsomt, men sikkert. Mine patienter får en kop te, mens de venter.",
          "Her har ingen travlt. En glad patient er ventetiden værd.",
          "Jeg håber, alle har det godt. Mine sygeplejersker hilser."},
      replies = {
        greet = {"Hej, {name}, min ven! Dejligt at se dig.", "Hej {name}! Sæt dig, teen er stadig varm."},
        how = {"Langsomt, men sikkert, {name}, vi når det. Og du?", "Alt er godt, {name}. Mine patienter er tålmodige med mig."},
        thanks = {"Åh, det var ingenting, {name}.", "Når som helst, {name}. Det er det, venner er til for."},
        insult = {"Åh nej, {name}. Jeg håber, din dag bliver bedre.", "Det var ikke særlig pænt, {name}, men jeg tilgiver dig."},
        other = {"Hvor dejligt, {name}.", "Det vil jeg tænke over, {name}. I ro og mag."},
      },
    },
    bertie = {
      greet = {"Bertie er her, skatter. Prøv at følge med.",
          "Nå, en hospitalskonkurrence. Hvor sødt. Den vinder jeg.",
          "Hej, hej! Pæne hospitaler, allesammen. Mit bliver pænere."},
      remark = {"Har lige kigget på stillingen. Jeg ser fabelagtig ud på den.",
          "Min receptionist siger, at hele byen taler om mit hospital. Naturligvis.",
          "Er det bare mig, eller bliver alle andres køer længere?"},
      replies = {
        greet = {"Nå, hej, {name}. Kommer du for at beundre mit hospital?", "{name}, skat! Stadig her?"},
        how = {"Fabelagtigt, {name}. Som altid.", "Bedre end dit venteværelse, {name}."},
        thanks = {"Jeg ved det, {name}. Jeg er vidunderlig.", "Ingen årsag, {name}. Virkelig ikke."},
        insult = {"Sødt, {name}. Har du øvet dig?", "Av, {name}. Næsten."},
        other = {"Fascinerende, {name}. Virkelig. Nå...", "Mm-hm, {name}. Sig det til min receptionist."},
      },
    },
    clive = {
      greet = {"Goddag! Clive her. Min forskningsafdeling er allerede ved at varme op.",
          "Hej alle! Først videnskab, så kaffe. Nå, måske kaffe først.",
          "Goddag! Hvis nogen har brug for at få opdaget en kur, ved I, hvor mit laboratorium er."},
      remark = {"Mine forskere tror, de er på sporet af noget. Fascinerende!",
          "Endnu en dag i laboratoriet. Mikroskoperne summer fornøjet.",
          "Forskningstip: fire borde slår to. Jeg har talt efter."},
      replies = {
        greet = {"Åh, {name}! Har du set mit laboratorium?", "Hej {name}! Jeg læser lige en fascinerende artikel."},
        how = {"Travlt i laboratoriet, {name}. Vi er tæt på noget!", "Rigtig godt, {name}. En ny opdagelse er næsten klar."},
        thanks = {"Det var så lidt, {name}. Videnskab er til at dele.", "Velbekomme, {name}. Viden vokser, når den deles."},
        insult = {"Interessant hypotese, {name}. Bare uden beviser.", "Noteret, {name}. Under 'ikke bevist'."},
        other = {"Fascinerende, {name}. Har du data på det?", "Hmm, {name}, det kræver et eksperiment."},
      },
    },
    dora = {
      greet = {"Hej allesammen, Dora her. Husk: mange bække små gør en stor å.",
          "Goddag! Jeg har allerede fundet byens billigste bænke.",
          "Hej alle. Brug pengene med omtanke. Det gør jeg i hvert fald."},
      remark = {"Har tjekket regnskabet igen. Hver en øre er, hvor den skal være.",
          "Hvorfor købe en fin plante, når en drikkeautomat betaler sig selv?",
          "Min bankrådgiver smiler til mig for tiden. Det kan jeg lide."},
      replies = {
        greet = {"Hej {name}. Vidste du, at bænke er på tilbud?", "Hej {name}. Har du tjekket din saldo i dag?"},
        how = {"Sparsommelig og velstående, {name}.", "Fint, {name}. Inden for budgettet, som altid."},
        thanks = {"Velbekomme, {name}. Det kostede ingenting.", "Intet problem, {name}. Gratis hjælp er den bedste."},
        insult = {"Ord er gratis, {name}. Dem tager jeg.", "Pas på, {name}. Uhøflighed betaler sig ikke."},
        other = {"Er det dyrt, {name}?", "Hmm, {name}. Og hvad ville det koste?"},
      },
    },
    edna = {
      greet = {"Hej, mine kære! Jeg har sat kedlen over og skruet op for radiatorerne.",
          "Hej allesammen! En varm gang og en behagelig bænk, det er min hemmelighed.",
          "Godmorgen, kære. Glem ikke at give personalet en pause."},
      remark = {"Mit personalerum har byens mest behagelige stole. Alle har brug for hvile.",
          "Endnu en plante til gangen. Den lyser patienternes dag op.",
          "Ingen venter stående på mit hospital. Der er altid en bænk."},
      replies = {
        greet = {"Hej, {name}, min skat! Tag en småkage.", "Der er du, {name}! Kom ind fra kulden."},
        how = {"Varmt og hyggeligt, {name}. Mit personale har lige haft en god pause.", "Dejligt, {name}. Hver patient har en bænk."},
        thanks = {"Det var så lidt, {name}, min skat.", "Åh, det var ingen ulejlighed, {name}."},
        insult = {"Så, så, {name}. Tag en kop te og fald ned.", "Du milde, {name}. Der er nogen, der trænger til en pause."},
        other = {"Hvor sødt, {name}, min skat.", "Klæd dig varmt på, {name}."},
      },
    },
    fergus = {
      greet = {"Fergus her! Byens største hospital er på vej.",
          "Hej alle! Jeg håber, I kan lide udsigten til min nye jord.",
          "Held og lykke, allesammen. Denne gang tænker jeg stort. Meget stort."},
      remark = {"Mere jord, flere rum, flere patienter. Det er planen.",
          "Et lån? En investering i storhed.",
          "Mit hospital vokser hurtigere end min venteliste."},
      replies = {
        greet = {"{name}! Har du set, hvor stort mit hospital er?", "Hej {name}. Mine planer er større i dag end i går."},
        how = {"Voksende, {name}. Altid voksende.", "Fantastisk, {name}. Jeg har lige købt mere jord."},
        thanks = {"Intet problem, {name}. Jeg tænker stort, jeg giver stort.", "Når som helst, {name}. Der er masser mere, hvor det kom fra."},
        insult = {"Store ord, {name}. Mit hospital er større.", "Ha! Jeg har bygget på værre jord end det, {name}."},
        other = {"Lad os tænke større, {name}.", "Godt, {name}. Forestil dig det nu dobbelt så stort."},
      },
    },
    gwen = {
      greet = {"Hej allesammen, Gwen her! Råb, hvis I mangler noget, jeg hjælper gerne.",
          "Hej alle! Hvis nogen mangler personale eller forskning, så spørg bare.",
          "Hej! Lad os gøre det til et spil, vi husker."},
      remark = {"Hvordan går det med alle? Spørg, hvis I har brug for en hånd.",
          "Husk, ingen behøver klare sig alene her.",
          "Godt samarbejde slår et stort budget hver gang."},
      replies = {
        greet = {"Hej {name}! Mangler du noget?", "Hej {name}! Godt at have dig her."},
        how = {"Godt, {name}! Klar til at hjælpe, hvem der end har brug for det.", "Fint, tak, {name}. Hvordan kan jeg hjælpe dig?"},
        thanks = {"Glad for at hjælpe, {name}! Bare spørg igen.", "Når som helst, {name}. Vi står sammen."},
        insult = {"Hård dag, {name}? Sig til, hvis jeg kan hjælpe.", "Ingen sure miner, {name}. Alle har sådan nogle dage."},
        other = {"Godt set, {name}!", "Lyder godt, {name}. Jeg er med."},
      },
    },
    hector = {
      greet = {"Hector. Tredive år på hospitaler. Lad os komme i gang.",
          "Hmf. Endnu et spil. Fint. Lægekonsultationer først, pjat bagefter.",
          "Goddag. Forvent ingen småsnak."},
      remark = {"Planter. Drikkeautomater. I min tid havde vi en læge og en stol.",
          "For meget snak, for lidt helbredelse.",
          "Mine lægekonsultationer virker. Det er alt, et hospital behøver."},
      replies = {
        greet = {"{name}.", "Hmf. Hej, {name}."},
        how = {"Travlt. Næste spørgsmål, {name}.", "Fint, {name}. Kunne være værre. Er det som regel."},
        thanks = {"Hmf. Fint, {name}.", "Gør det ikke til en vane, {name}."},
        insult = {"Har hørt værre, {name}. Fra bedre folk.", "I min tid, {name}, havde folk manerer."},
        other = {"Hvis du siger det, {name}.", "Hmf. Tilbage til arbejdet, {name}."},
      },
    },
  },
  words = {
    list_and = "%s og %s",
    list_comma = "%s, %s",
    list_or = "%s eller %s",
    wish_room = "{room}-rummet",
    wish_add = "{room}-rummets {object}",
    wish_bigger = "det större {room}-rum",
    wish_remove = "{room}-rummet",
    wish_hire = "en ny {staff}",
    wish_land = "en ny grund",
    near_reception = "receptionen",
    near_entrance = "indgangen",
    terms_free = "gratis",
    terms_price = "for {price}",
    purpose_room = "bygge {what}",
    purpose_hire = "ansætte {what}",
    purpose_land = "köbe mere jord",
    purpose_buy = "köbe en {object}",
    purpose_repair = "reparere maskinen i {what}",
    purpose_replace = "udskifte maskinen i {what}",
    goal_value = "hæve mit hospitals værdi",
    goal_reputation = "forbedre mit omdömme",
    goal_num_cured = "helbrede flere patienter",
    goal_percentage_cured = "helbrede flere patienter",
    goal_percentage_killed = "holde flere patienter i live",
    goal_staff_happiness = "göre mit personale gladere",
    goal_patient_happiness = "göre mine patienter gladere",
    goal_balance = "få styr på min ökonomi igen",
    goal_other = "komme på ret köl igen",
    spent_room = "at bygge {what} ({cost})",
    spent_land = "en ny grund ({cost})",
    spent_repair = "at reparere maskinen i {what} ({cost})",
    spent_replace = "en ny maskine til {what} ({cost})",
    spent_add = "{what} ({cost})",
    spent_bigger = "at göre {what} större ({cost})",
    spent_gift = "at sende penge til {name} ({cost})",
    spent_loan = "at betale af på mit lån ({cost})",
    spent_trick = "et beskidt trick ({cost})",
    spent_buy = "en ny {object} ({cost})",
    staff_count = "{n} x {staff}",
    everybody = "allesammen",
    lower_staff = 1,
  },
}

-- Internet radio (Jukebox): the radio window and the jukebox's radio row.
radio_window.caption = "Internetradio"
radio_window.play = "Afspil"
radio_window.stop = "Stop"
radio_window.close = "Luk"
radio_window.status_off = "Skriv eller indsæt (Ctrl+V) en stations adresse ovenfor, og tryk på Afspil."
radio_window.status_connecting = "Forbinder..."
radio_window.status_playing = "Spiller"
radio_window.status_paused = "Pause"
radio_window.error_open = "Denne adresse kunne ikke afspilles. Tjek den, eller pröv et andet link til stationen."
radio_window.error_https = "Dette spil kan ikke åbne https-adresser. Pröv stationens http-adresse."
radio_window.error_no_audio = "Der er ingen lyd på denne adresse. Pröv stationens stream-link (.mp3, .aac, .pls eller .m3u)."
radio_window.error_device = "Lyden kunne ikke afspilles på denne computer."
radio_window.error_ended = "Stationen holdt op med at sende."
radio_window.not_supported = "Denne version af spillet kan ikke afspille internetradio. Den nyeste version fra openth.org kan."
radio_window.jukebox_row = "Internetradio"
radio_window.jukebox_failed = "Internetradio: ikke tilgængelig"
tooltip.radio_window.address = "Adressen på en internetradiostation: dens stream (http eller https) eller et .pls- eller .m3u-link til den. Ctrl+V indsætter. Spillet husker den."
tooltip.radio_window.play = "Afspil denne station i stedet for spillets musik"
tooltip.radio_window.stop = "Stop radioen: spillets musik spiller igen"
tooltip.jukebox.radio = "Internetradio: vælg en station"
tooltip.jukebox.radio_toggle = "Internetradio til eller fra"

-- OpenTH, 4 December 2026: the feedback of the players of 3 December
multiplayer_window.colour_with = "%s (med %s)"
multiplayer_window.show_password = "Vis"
multiplayer_window.patients_caption = "Patienter"
multiplayer_window.patients_calm = "Roligt"
multiplayer_window.patients_busy = "Travlt"
multiplayer_window.patients_battle = "Kamp"
multiplayer_window.patients_calm_short = "patienter: roligt"
multiplayer_window.patients_busy_short = "patienter: travlt"
multiplayer_window.patients_battle_short = "patienter: kamp"
multiplayer_window.saved_everywhere = "Alle spilleres spil har gemt det: %s."
multiplayer_window.levels_map_facts = "%d x %d felter, %d hospitaler, %d grunde til salg"
multiplayer_window.not_in_multiplayer = "Ikke i et multiplayerspil: det ville kun ændre spillet på din computer, og alle spilleres spil skal forblive ens."
multiplayer_window.object_room_busy = "Ikke nu: det rum er ved at blive bygget eller ændret."
multiplayer_window.sabotage_pick = "Klik på et niveau for at se, hvad det gör. Du bliver spurgt, för noget köbes."
multiplayer_window.sabotage_confirm = "Bruge %s (L%d) mod %s for $%d? Du betaler, når det er gjort, og de finder aldrig ud af, hvem der sendte det."
tooltip.multiplayer_window.colour = "Dit hospitals farve: spillere med samme farve bygger ét hospital sammen. Klik for at vælge den (værten vælger også botternes)"
tooltip.multiplayer_window.team = "Dit hold: samme hold vinder sammen, forskellige hold löber om målene og må spille beskidte tricks mod hinanden. Klik for at ændre det (værten ændrer også botternes). Höjreklik for holdet för."
tooltip.multiplayer_window.levels_players = "Kortet for så mange spillere. Klik for flere spillere, höjreklik for færre. Hvert antal har sit eget kort: en anden by, eller samme by med flere grunde til salg."
tooltip.multiplayer_window.show_password = "Vis adgangskoden, som den er skrevet. Ellers vises den som stjerner, så streams og videoer ikke afslörer den."
tooltip.multiplayer_window.patients = "Hvor mange patienter der kommer til hvert hospital"
tooltip.multiplayer_window.patients_calm = "Lige så mange som et hospital i enspillerspillet får (det deler byen med tre computerhospitaler)"
tooltip.multiplayer_window.patients_busy = "Dobbelt så mange som et hospital i enspillerspillet får"
tooltip.multiplayer_window.patients_battle = "Fire gange så mange som et hospital i enspillerspillet får: et hektisk kaplöb"
tooltip.multiplayer_window.staff_note = "Hver måned får hvert hospital de samme folk at ansætte, under andre navne, så ansættelser tager ingen fra et andet hospital."
tooltip.toolbar.rooms_missing = "%d slags rum, som dine patienter har brug for, er ikke bygget endnu (de röde 0 i byggevinduet)"
tooltip.build_room_window.count_have = "Dit hospital har %d af dem."
tooltip.build_room_window.count_missing = "Ingen bygget endnu, og dine patienter har brug for et. Det röde tal på byggeknappen tæller disse slags: det er ikke en grænse."
tooltip.build_room_window.count_optional = "Ingen bygget endnu. Træningsrum og forskningsafdelinger er valgfrie, så deres 0 forbliver grön."
tooltip.town_map.radiators = "Radiatorer og varmekortet: gulvet viser varme og kolde steder"
multiplayer_window.staff_caption = "Personale"
multiplayer_window.staff_own = "Egne lister"
multiplayer_window.staff_shared = "Én liste"
multiplayer_window.staff_shared_short = "én personaleliste"
tooltip.multiplayer_window.staff = "Hvor hospitalerne ansætter deres personale"
tooltip.multiplayer_window.staff_shared = "Én liste for alle hospitaler: den, der ansætter nogen först, får dem, de andre ser den næste"
-- OpenTH, 5 December 2026: picking a saved hospital (Argus)
multiplayer_window.saved_hospital = "%s: %s"
tooltip.multiplayer_window.colour_saved = "Dit hospital i dette gemte spil. Klik for at vælge et andet, som ingen anden spiller har"
-- OpenTH, 21 December 2026: slow start (ageekhere)
multiplayer_window.slow_start_on = "Langsom start: til"
multiplayer_window.slow_start_off = "Langsom start: fra"
multiplayer_window.slow_start_short = "langsom start"
multiplayer_window.slow_start_left = "Langsom start: %s i %s endnu, så %s"
multiplayer_window.slow_start_held = "Langsom start: hastigheden bliver på %s i %s endnu."
multiplayer_window.slow_start_warning = "Langsom start: om %s sekunder stiger hastigheden til %s."
multiplayer_window.slow_start_next = "Langsom start: hastigheden er nu %s, i %s."
multiplayer_window.slow_start_over = "Den langsomme start er slut: hastigheden er nu %s."
menu_options.minimap = "  MINIKORT  "
multiplayer_window.menu_scoreboard = "  POINTTAVLE  "
multiplayer_window.scores_header = "Point (1000: målene nået)"
multiplayer_window.scores_title = "Slutstilling"
multiplayer_window.scores_close = "Luk"
tooltip.multiplayer_window.slow_start = "Spillet starter på den langsomste hastighed i 5 minutter, kører så langsommere i 5 minutter og fortsætter derefter med normal hastighed. Alle ser en nedtælling og bliver advaret før hver ændring"
-- OpenTH, 21 December 2026: touch controls and quick rooms in Settings (ageekhere, Argus)
accessibility_window.touch_controls = "Touch-styring"
accessibility_window.quick_rooms_on = "Hurtige rum"
tooltip.accessibility_window.touch_controls = "Til: en finger på en berøringsskærm får sin egen styring (et tryk klikker, et langt tryk er et højreklik, at trække flytter kortet, større knapper og en menulinje). Fra: en finger virker som musen."
tooltip.accessibility_window.quick_rooms_on = "Til: et nyt rum starter i sin mindste størrelse midt på skærmen, med - og + knapper til størrelsen, og vinduer sættes i, når døren er placeret. Fra: du tegner rummet med musen som i det originale spil. Som standard kun til på Android."
