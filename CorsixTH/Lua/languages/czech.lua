--[[ Copyright (c) 2011, 2012 <Zbyněk "teh dude :D" Schwarz>, 2021-2026 <Jan "jansakos" Sako>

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

Font("unicode")
Language("Čeština", "Czech", "cs", "cze", "cz")
Inherit("English")
IsArabicNumerals(true)

high_score = {
  player = "HRÁČ",
  pos = "POZ",
  best_scores = "SÍŇ SLÁVY",
  killed = "Zabil",
  categories = {
    salary = "NEJVYŠŠÍ VÝPLATA",
    total_value = "CELKOVÁ HODNOTA",
    money = "NEJBOHATŠÍ",
    clean = "ČISTOTA",
    cures = "POČET VYLÉČENÝCH",
    patient_happiness = "SPOKOJENOST PACIENTŮ",
    deaths = "POČET ÚMRTÍ",
    cure_death_ratio = "POMĚR VYLÉČENÍ-ÚMRTÍ",
    staff_happiness = "SPOKOJENOST ZAMĚSTNANCŮ",
    visitors = "POČET NÁVŠTĚVNÍKŮ",
    staff_number = "POČET ZAMĚSTNANCŮ",
  },
  worst_scores = "SÍŇ HANBY",
  score = "SKÓRE",
}
menu_display = {
  shadows = "  STÍNY  ",
  mcga_lo_res = "  MCGA NÍZKÉ ROZ  ",
  high_res = "  VYSOKÉ ROZ  ",
}
hotkeys_file_err = {
  file_err_01 = "Nepovedlo se načíst soubor hotkeys.txt. Ověřte prosím, že CorsixTH má právo číst/zapisovat soubor ",
  file_err_02 = ", nebo použijte v příkazovém řádku parametr --hotkeys-file=filename se jménem souboru. Popis chyby: ",
}
rooms_long = {
  dna_fixer = "Genex 2000", --[[Original translation of Theme Hospital named it the same way, both the room and the machine.--]]
  psychiatric = "Psychiatrie",
  corridors = "Chodby",
  gps_office = "Kancelář Praktického Lékaře",
  general = "Všeobecné",
  emergency = "Pohotovost",
  general_diag = "Vyšetřovna",
  hair_restoration = "Sázeč Vlasů",
  scanner = "Skener",
  research_room = "Výzkumná Laboratoř",
  cardiogram = "Kardiogram",
  toilets = "Toalety",
  decontamination = "Oddělení Dekontaminace",
  staffroom = "Místnost pro Zaměstnance",
  ward = "Lůžkové Oddělení",
  jelly_vat = "Klinika Slizu",
  x_ray = "Rentgen",
  inflation = "Hustírna",
  ultrascan = "Ultraskener",
  blood_machine = "Hemogram",
  tongue_clinic = "Oddělení Ochablého Jazyka",
  fracture_clinic = "Ortopedie",
  training_room = "Učebna",
  electrolysis = "Oddělení Elektrolýzy",
  pharmacy = "Lékárna",
  operating_theatre = "Operační Sál",
}
menu_file_load = {
  [1] = "    HRA 1  ",
  [2] = "    HRA 2  ",
  [3] = "    HRA 3  ",
  [4] = "    HRA 4  ",
  [5] = "    HRA 5  ",
  [6] = "    HRA 6  ",
  [7] = "    HRA 7  ",
  [8] = "    HRA 8  ",
}
cheats_window = {
  warning = "Varování: Pokud budete podvádět, nedostanete na konci úrovně žádné bonusové body!",
  caption = "Cheaty",
  cheated = {
    no = "Cheaty použity: Ne",
    yes = "Cheaty použity: Ano",
  },
  close = "Zavřít",
  cheats = {
    lose_level = "Prohrát úroveň",
    emergency = "Vytvořit havárii",
    end_year = "Konec roku",
    money = "Peníze",
    win_level = "Vyhrát úroveň",
    earthquake = "Vytvořit zemětřesení",
    all_research = "Všechen výzkum",
    create_patient = "Vytvořit pacienta",
    end_month = "Konec měsíce",
    vip = "Vytvořit VIP",
    epidemic = "Vytvořit nakažlivého pacienta",
    toggle_infected = "Vypnout/zapnout ikony nakažení",
    increase_prices = "Zvýšit ceny",
    decrease_prices = "Snížit ceny",
    toggle_earthquake = "Vypnout/zapnout zemětřesení",
    max_reputation = "Max reputace",
    toggle_epidemic = "Vypnout/zapnout epidemie",
    show_infected = "Ukázat/Skrýt ikony nakažení",
    reset_death_count = "Resetovat počet úmrtí",
    repair_all_machines = "Opravit všechny stroje",
    toggle_invulnerable_machines = "Přepnout nezničitelné stroje",
  },
}
menu_file_save = {
  [1] = "    HRA 1  ",
  [2] = "    HRA 2  ",
  [3] = "    HRA 3  ",
  [4] = "    HRA 4  ",
  [5] = "    HRA 5  ",
  [6] = "    HRA 6  ",
  [7] = "    HRA 7  ",
  [8] = "    HRA 8  ",
}
level_names = {
  [1] = "Filutov",
  [2] = "Ospalá Díra",
  [3] = "Velkovice",
  [4] = "Mokrovousy pod Mořem",
  [5] = "Prosťáčkov",
  [6] = "Hnojnice",
  [7] = "Zelené Kaluže",
  [8] = "Lidový Čunín",
  [9] = "Východní Polipsy",
  [10] = "Vejcošunky",
  [11] = "Skřehotálkov",
  [12] = "Tlustice",
  [13] = "Telecí",
  [14] = "Malé Udeřice",
  [15] = "Krchov-Zemřelov",
}
custom_game_window = {
  free_build = "Volné stavění",
  caption = "Vlastní Hra",
  load_selected_level = "Spustit",
}
menu_debug_overlay = {
  positions = "    POZICE  ",
  parcel = "    PARCELA  ",
  byte_6 = "    BAJT 6  ",
  byte_floor = "    BAJT PODLAHY  ",
  none = "    NIC  ",
  flags = "    VLAJKY  ",
  byte_0_1 = "    BAJT 0 a 1  ",
  byte_n_wall = "    BAJT S ZDI  ",
  byte_w_wall = "    BAJT Z ZDI  ",
  byte_5 = "    BAJT 5  ",
  byte_7 = "    BAJT 7  ",
  heat = "    TEPLOTA  ",
}
newspaper = {
  [1] = {
    [1] = "HOROR DR. ŠOKA",
    [2] = "LÉKAŘ SI HRAJE NA BOHA",
    [3] = "ŠOK ŠPRÝMOŠTAINA",
    [4] = "CO SE SKRÝVALO V LABORATOŘI?",
    [5] = "RAZIE ZASTAVILA NEETICKÝ VÝZKUM",
  },
  [2] = {
    [1] = "DOKTOR POD PAROU",
    [2] = "CHOCHOLOUŠEK A VODKY DOUŠEK",
    [3] = "PROMILÉKAŘ",
    [4] = "CHIRURGICKÁ NÁSOSKA",
    [5] = "DOKTOR SKRUŽNÝ V AKCI",
    [6] = "LOK-LOKÁLNÍ ANESTEZIE",
  },
  [3] = {
    [1] = "NADSTANDARDNÍ PROHLÍDKA",
    [2] = "DOKTOR ŠUPHOTAM",
    [3] = "ODHALUJÍCÍ VYŠETŘENÍ",
    [4] = "CHIRURGOVY CHOUTKY",
  },
  [4] = {
    [1] = "LÉKAŘ OPERUJE S FONDY",
    [2] = "ORGÁN-IZOVANÝ ZLOČIN",
    [3] = "OPERACE DAŇOVÉ OPTIMALIZACE",
    [4] = "ODDĚLENÍ KREATIVNÍHO ÚČETNICTVÍ",
  },
  [5] = {
    [1] = "NEETICKÝ PATOLOGICKÝ VÝZKUM",
    [2] = "DOKTOR KROTITEL DUCHŮ",
    [3] = "PRIMÁŘ POHROBEK",
    [4] = "DEN ZÚČTOVÁNÍ DR. SMRTKY",
    [5] = "VÝZKUM IN MEMORIAM",
    [6] = "DOKTOROVO NALEZIŠTĚ ODHALENO",
  },
  [6] = {
    [1] = "DOKTOROVA TAJNÁ DOHODA!",
    [2] = "POCHYBNÝ MASTIČKÁŘ",
    [3] = "CHIRURG ŠARLATÁN",
    [4] = "DOKTOR KAZISVĚT",
    [5] = "PRIMÁŘ SAMOUK",
  },
  [7] = {
    [1] = "DOKTOR NEMÁ CO DĚLAT",
    [2] = "CHIRURG 'OPERUJE' SÁM SEBE",
    [3] = "RUČNÍ PRÁCE NA WC",
    [4] = "DOKTORŮV SKANDÁL UCHOPEN",
    [5] = "MEDIK DĚLÁ BORDEL",
  },
}
months = {
  [1] = "Led",
  [2] = "Úno",
  [3] = "Bře",
  [4] = "Dub",
  [5] = "Kvě",
  [6] = "Čer",
  [7] = "Čvc",
  [8] = "Srp",
  [9] = "Zář",
  [10] = "Říj",
  [11] = "Lis",
  [12] = "Pro",
}
dynamic_info = {
  object = {
    strength = "Síla %d",
    queue_size = "Velikost fronty %d",
    times_used = "Použito %d krát",
    queue_expected = "Očekávaná fronta %d",
    strength_extra_info = "Výdrž %d (Vyzkoumatelná až %d)",
  },
  patient = {
    diagnosed = "Diagnóza: %s ",
    diagnosis_progress = "Průběh vyšetření",
    guessed_diagnosis = "Odhadnutá diagnóza: %s ",
    actions = {
      no_diagnoses_available = "Nemáte pro mě žádné další diagnózy - Jdu domů!",
      no_gp_available = "Čekám, až postavíte Kancelář Praktického Lékaře",
      cured = "Vyléčen!",
      waiting_for_treatment_rooms = "Čekám, až pro mě vybudujete místnost k léčení",
      fed_up = "Jsem naštvaný a odcházím",
      prices_too_high = "Vaše ceny jsou příliš vysoké - Jdu domů",
      on_my_way_to = "Mířím do %s",
      sent_home = "Poslán domů",
      dying = "Umírá!",
      no_treatment_available = "Není pro mě léčba - Jdu domů",
      epidemic_contagious = "Jsem nakažlivý",
      waiting_for_diagnosis_rooms = "Čekám, až postavíte další diagnostická oddělení",
      queueing_for = "Ve frontě na %s",
      awaiting_decision = "Čekám na vaše rozhodnutí",
      sent_to_other_hospital = "Odkázán jinam",
      epidemic_sent_home = "Poslán domů Inspektorem",
      epidemic_vaccinated = "Již nejsem nakažlivý",
    },
    emergency = "Havárie: %s",
  },
  staff = {
    psychiatrist_abbrev = "Psych.",
    tiredness = "Únava",
    actions = {
      heading_for = "Mířím do %s",
      fired = "Propuštěn",
      wandering = "Jen se tak poflakuji",
      waiting_for_patient = "Čekám na pacienta",
      going_to_repair = "Jdu opravit %s",
      vaccine = "Očkuji pacienta",
    },
    ability = "Schopnosti",
  },
  vip = "VIP Návštěvník",
  health_inspector = "Hygienický Inspektor",
}
calls_dispatcher = {
  summary = "%d volání; %d přiřazeno",
  watering = "Zalévám na %d,%d",
  repair = "Opravuji %s",
  staff = "%s - %s",
  close = "Zavřít",
}
town_map = {
  number = "Pozemek č.",
  area = "Plocha",
  not_for_sale = "Nelze vlastnit",
  owner = "Vlastník",
  chat = "Podrobnosti města",
  for_sale = "Na prodej",
  price = "Cena",
}
confirmation = {
  replace_machine = "Opravdu chcete nahradit %s za %d$?",
  music_warning = "Před zvolením hudby ve formátu mp3 se ujistěte, že máte dostupný soubor smpeg.dll (nebo podobný pro vás operační systém), jinak ve hře nebudete mít žádnou hudbu. Opravdu chcete pokračovat?",
  abort_edit_room = "Právě stavíte nebo upravujete místnost. Pokud jsou všechny povinné objekty umístěny, bude dokončena, ale jinak bude smazána. Pokračovat?",
  quit = "Opravdu chcete odejít ze hry?",
  needs_restart = "Změna tohoto nastavení vyžaduje restart CorsixTH. Jakýkoli neuložený postup bude ztracen. Opravdu to chcete udělat?",
  delete_room = "Opravdu chcete tuto místnost smazat?",
  sack_staff = "Opravdu chcete tohoto zaměstnance propustit?",
  restart_level = "Opravdu chcete tuto úroveň restartovat?",
  overwrite_save = "Na této pozici je již uložena jiná hra. Chcete ji přepsat?",
  return_to_blueprint = "Opravdu se chcete vrátit k režimu Návrhu?",
  maximum_screen_size = "Velikost obrazovky, kterou jste zadali, je vyšší než 3000 x 2000. Na tato rozlišení lze přejít za předpokladu, že máte hardware schopný tuto hru udržet v hratelné rychlosti. Opravdu chcete pokračovat?",
  remove_destroyed_room = "Opravdu chcete odstranit místnost? Bude to stát $%d.",
  very_old_save = "Tuto hru jste hráli ve starší verzi a několik věcí se změnilo. Chcete teď restartovat úroveň, aby vše opravdu správně fungovalo?//" ..
  "Vaše uložené hry nebudou smazány (dokud si je sami nepřepíšete).",
  restart_mapeditor = "Opravdu chcete restartovat editor map?",
  replace_machine_extra_info = "Výdrž nového stroje bude %d (nyní je %d).",
  quit_mapeditor = "Opravdu chcete odejít z editoru map?",
}
adviser = {
  goals = {
    win = {
      reputation = "Zlepšete vaši reputaci alespoň na %d ke splnění úrovně.",
      money = "Potřebujete vydělat alespoň %d ke splnění úrovně.",
      cure = "Vylečte dalších %d pacientů pro splnění úrovně.",
      value = "Musíte zvýšit vaši hodnotu nemocnice alespoň na %d.",
    },
    lose = {
      kill = "Zabijte dalších %d pacientů a prohrajete úroveň!",
    },
  },
  competitors = {
    staff_poached = "Jeden z vašich zaměstnanců byl ukraden jinou nemocnicí.",
    land_purchased = "%s právě koupil pozemek.",
    hospital_opened = "%s otevřel v oblasti konkurenční nemocnici.",
  },
  information = {
    promotion_to_doctor = "Jeden z vašich REZIDENTŮ se stal DOKTOREM.",
    pay_rise = "Jeden z Vašich zaměstnanců hrozí výpovědí. Zvolte, zda s jejich požadavky souhlasíte, nebo zda je vykopnete. Klikněte na ikonu vlevo, abyste viděli, který zaměstnanec hrozí výpovědí.",
    handyman_adjust = "Údržbáři můžou uklízet lépe když jim zadáte priority.",
    emergency = "Je tu pohotovost! Pohyb! Pohyb! POHYB!",
    epidemic_health_inspector = "Zprávy o vaší epidemii se donesly na Ministerstvo zdravotnictví. Připravte se na návštěvu Inspektora.",
    fax_received = "Ikona, která vyskočila vlevo dole na obrazovce, vás upozorňuje na důležitou informaci nebo rozhodnutí, které musíte udělat.",
    larger_rooms = "Větší místnosti dávají zaměstnancům pocit důležitosti a zlepšují jejich výkon.",
    first_cure = "Výborně! Právě jste vyléčili vašeho prvního pacienta.",
    promotion_to_specialist = "Jeden z vašich doktorů se vyučil na %s.",
    initial_general_advice = {
      psychiatric_symbol = "Doktoři kvalifikování v psychiatrických záležitostech mají symbol: |",
      research_symbol = "Doktoři schopní výzkumu mají symbol: }",
      surgeon_symbol = "Doktoři, kteří mohou operovat, mají symbol: {",
      epidemic_spreading = "Ve vaší nemocnici je nákaza. Musíte nakažené lidi vyléčit dříve než odejdou.",
      first_epidemic = "Ve vaší nemocnici je epidemie! Rozhodněte, zdali to chcete ututlat, nebo přiznáte barvu.",
      autopsy_available = "Auto-Pitevní stroj byl vynalezen. Tímto se můžete zbavit problémových a nevítaných pacientů a udělat na jejich zbytcích výzkum. Berte na vědomí, že použití tohoto stroje je vysoce kontroverzní.",
      first_VIP = "Chystáte se pořádat vaši první návštěvu VIP. Snažte se zajistit, aby VIP neviděl nic nehygienického nebo nepotkali nešťastné pacienty.",
      place_radiators = "Lidem ve vaší nemocnici je zima - můžete umístit více radiátorů tím, že je vyberete z menu Vybavit chodbu.",
      first_emergency = "Pacienti z pohotovosti mají nad svými hlavami majáky. Vylečte je dříve než zemřou nebo než vám vyprší čas.",
      research_now_available = "Vybudovali jste vaši první Výzkumnou Laboratoř. Nyní můžete vstoupit do obrazovky Výzkumu.",
      taking_your_staff = "Někdo vám krade personál. Budete muset bojovat více, aby tu zůstali.",
      first_patients_thirsty = "Lidé mají ve vaší nemocnici žízeň. Automaty na nápoje by mohly pomoci.",
      machine_needs_repair = "Máte stroj, který potřebuje opravit. Najděte tento stroj - bude se z něj kouřit - a klikněte na něj. Pak klikněte na tlačítko Přivolat Údržbáře.",
      decrease_heating = "Lidé se ve vaší nemocnici roztékají! Třeba je na čase snížit teplotu vytápění v Plánu nemocnice.",
      increase_heating = "Lidem visí u nosů rampouchy. Možná byste mohl zvýšit teplotu vytápění v Plánu nemocnice.",
      rats_have_arrived = "Ve vaší nemocnici je více krys než pacientů. Zkuste pár krys svojí myší zastřelit.",
    },
    place_windows = "Umístěním oken bude místnost jasnější a zlepší náladu vašich zaměstnanců.",
    patient_leaving_too_expensive = "Pacient odchází, aniž by zaplatil za %s. Je to pro něj příliš drahé.",
    vip_arrived = "Pozor! - %s právě přijel na obhlídku vaší nemocnice! Ujistěte se, že vše běží hladce, aby měl radost.",
    epidemic = "Ve vaší nemocnici máte nakažlivou chorobu. Musíte s tím okamžitě něco dělat!",
    first_death = "Právě jste zabili svého prvního pacienta. Jak se cítíte?",
    extra_items = "Dodatečné věci v místnostech vaše zaměstnance uklidňují a zlepšují jejich výkon.",
    promotion_to_consultant = "Jeden z Vašich DOKTORŮ se stal PRIMÁŘEM.",
    patient_abducted = "Jednoho z vašich pacientů unášejí mimozemšťané.",
  },
  praise = {
    many_plants = "Jak milé. Máte spousty rostlin. Vaši pacienti to jistě ocení.",
    few_have_to_stand = "Jen málokdo musí ve vaší nemocnici stát. To pacienty potěší.",
    plenty_of_benches = "Je tu spousta míst k sezení. Gratuluji.",
    many_benches = "Pacienti teď mají dostatek míst k sezení. Bod pro vás.",
    plants_thriving = "Úžasné. Vaše rostliny přímo vzkvétají. Jen tak dál, třeba vyhrajete medaili.",
    plants_are_well = "Krása střídá nádheru. Umíte se postarat o vaše květiny.",
    patients_cured = "%d pacientů vyléčeno.",
  },
  placement_info = {
    reception_can_place = "Zde můžete umístit recepci.",
    window_can_place = "Tady okno může klidně být. To by šlo.",
    door_can_place = "Sem se ty dveře mohou dát.",
    reception_cannot_place = "Sem recepci dát nemůžete.",
    object_can_place = "Zde můžete umístit tento objekt.",
    room_cannot_place = "Zde nemůžete tuto místnost postavit.",
    room_cannot_place_2 = "Tato místnost tady být nemůže.",
    window_cannot_place = "Aha. Sem se okno dát nedá.",
    staff_cannot_place = "Zde nemůžete položit zaměstnance. Položte ho jinam.",
    staff_can_place = "Zde můžete zaměstnance položit. ",
    door_cannot_place = "Bohužel, tady se dveře nevejdou.",
    object_cannot_place = "Tuto věc sem dát nemůžete.",
  },
  surgery_requirements = {
    need_surgeons_ward_op = "Musíte postavit Lůžkové Oddělení, Operační Sál a mít alespoň dva Chirurgy k provedení operace.",
    need_surgeon_ward = "Stále potřebujete zaměstnat dalšího Chirurga nebo postavit Lůžkové Oddělení, abyste mohli provádět Operace.",
  },
  build_advice = {
    placing_object_blocks_door = "Umístěním tohoto objektu zde by lidé neprošli ke dveřím.",
    door_not_reachable = "Lidé by se ke dveřím nedostali. To je možná problém, že?",
    blueprint_would_block = "Taková místnost by zablokovala místnosti okolo. Změňte její velikost nebo ji přesuňte jinam!",
    blueprint_invalid = "Takový návrh místnosti není platný.",
  },
  multiplayer = {
    poaching = {
      not_interested = "Ha! Nemají zájem pro Vás pracovat - jsou spokojeni tam, kde jsou.",
      already_poached_by_someone = "To snad ne! Někdo se snaží tuto osobu ukrást.",
      in_progress = "Dám vám vědět, zdali tato osoba bude chtít pracovat pro vás.",
    },
    everyone_failed = "Nikdo nedokázal splnit poslední úkol. Takže všichni hrají dál!",
    players_failed = "Následující hráč(i) nedokázal(i) splnit poslední úkol: ",
    objective_completed = "Splnil jste cíl. Můžeme vám zatleskat!",
    objective_failed = "Nesplnil jste cíl. Potlesk nečekejte.",
  },
  staff_place_advice = {
    only_doctors_in_room = "Pouze Doktoři mohou pracovat v %s.",
    only_nurses_in_room = "Pouze Sestry mohou pracovat v %s.",
    receptionists_only_at_desk = "Recepční mohou pracovat pouze na Recepci.",
    nurses_cannot_work_in_room = "Sestry nemohou pracovat v %s.",
    only_researchers = "Doktoři mohou zkoumat ve Výzkumné Laboratoři pouze pokud jsou kvalifikovaní Výzkumníci.",
    only_surgeons = "Doktoři mohou operovat na Operačním Sále pouze pokud jsou kvalifikovaní Chirurgové.",
    only_psychiatrists = "Doktoři mohou pracovat na Psychiatrii pouze pokud jsou kvalifikovaní Psychiatři.",
    doctors_cannot_work_in_room = "Doktoři nemohou pracovat v %s.",
    not_enough_lecture_chairs = "Každý žák potřebuje svoji vlastní Učební lavici, aby si měl kam sednout.",
  },
  tutorial = {
    start_tutorial = "Přečtěte si Úvod do Mise, pak klikněte levým tlačítkem myši ke spuštění výuky.",
    room_too_small_and_invalid = "Návrh místnosti je příliš malý nebo na špatném místě. Zkuste to znovu.",
    place_receptionist = "Přesuňte Recepční a umístěte ji kamkoliv. Za odměnu dojde ke svému stolu.",
    next_receptionist = "Toto je první Recepční v seznamu. Klikněte levým tlačítkem na blikající ikonku k zobrazení další dostupné.",
    build_reception = "Hezký den! Není času nazbyt. Začněte tím, že postavíte Recepci. Kupte jednu v menu Vybavit chodbu.",
    accept_purchase = "Klikněte levým tlačítkem, abyste ji zakoupili.",
    window_in_invalid_position = "Sem okno umístit nejde. Buďte té lásky a umístěte jej jinam.",
    order_one_reception = "Klikněte jednou na blikající řádek levým tlačítkem myši k objednání jedné Recepce.",
    place_door = "Pohybujte myší okolo zdí návrhu, abyste umístili dveře tam, kam je chcete.",
    object_in_invalid_position = "Tento objekt zde nemůže být. Prosím, buď jej umístěte někam jinam, nebo jej otočte tak, aby se sem vešel.",
    click_and_drag_to_build = "Pro vybudování Kanceláře Praktického Lékaře si nejdříve musíte promyslet, jak bude velká. Klikněte a držte levé tlačítko pro změnu velikosti.",
    doctor_in_invalid_position = "Tak to ne! Sem Doktora dát nemůžete.",
    build_gps_office = "Abyste mohli začít vyšetřovat nemoci pacientů, musíte postavit Kancelář Praktického Lékaře.",
    prev_receptionist = "Klikněte levým tlačítkem na blikající ikonu k zobrazení předešlé Recepční.",
    door_in_invalid_position = "Aaaa! Sem dveře umístit nemůžete. Zkuste to někde jinde na zdech návrhu.",
    room_big_enough = "Návrh místnosti je nyní dostatečně velký. To tlačítko myši už můžete pustit. Stále můžete návrh místnosti přemisťovat i měnit jeho velikost.",
    select_receptionists = "Klikněte levým tlačítkem na blikající ikonu pro zobrazení dostupných Recepčních. To číslo na ikoně označuje, z kolika uchazeček máte na výběr.",
    hire_doctor = "Potřebujete Doktora, který bude vyšetřovat a léčit nemocné lidi.",
    place_doctor = "Umístěte Doktora kdekoliv v nemocnici. Jakmile ho bude někdo potřebovat, vyrazí tam sám.",
    choose_doctor = "Dobře se podívejte na dovednosti každého Doktora, než si vyberete svého nového zaměstnance.",
    click_gps_office = "Klikněte levým tlačítkem na řádek pro vybrání Kanceláře Praktického Lékaře.",
    choose_receptionist = "Vyberte si, která Recepční má dobré vlastnosti a chce přijatelný plat. Pak klikněte levým tlačítkem na blikající ikonu, abyste ji zaměstnali.",
    hire_receptionist = "Budete také potřebovat Recepční, aby pacienty správně nasměrovala.",
    reception_invalid_position = "Recepce je zašedivělá, protože je v neplatné pozici. Zkuste ji posunout nebo otočit.",
    rotate_and_place_reception = "Klikněte pravým tlačítkem myši k otočení Recepce a umístěte ji ve vaší nemocnici levým tlačítkem myši.",
    place_windows = "Okna umístěte stejným způsobem jako dveře. Okna sice nepotřebujete, ale vaši zaměstnanci jsou šťastnější, když se mají z čeho koukat ven. (Někteří ocení i když se na ně bude koukat někdo cizí.)",
    room_too_small = "Tento návrh místnosti je červený, protože je moc malý. Roztáhněte ho více, aby byl větší.",
    build_pharmacy = "Blahopřeji! Nyní vybudujte Lékárnu a zaměstnejte Sestru, abyste zprovoznili fungující nemocnici.",
    room_in_invalid_position = "Jejda! Tento návrh je neplatný - červené oblasti označují, kde se překrývá s jinou místností nebo zdmi nemocnice.",
    select_doctors = "Klikněte levým tlačítkem na blikající ikonu, abyste se podívali na Doktory dostupné k zaměstnání.",
    place_objects = "Pravým tlačítkem otáčíte položky místnosti a levým tlačítkem je umisťujete.",
    receptionist_invalid_position = "Sem nemůžete Recepční položit.",
    select_diagnosis_rooms = "Klikněte levým tlačítkem na blikající ikonu pro zobrazení seznamu dostupných diagnostických místností.",
    information_window = "Rámeček Nápovědy vám říká vše o té hezké kanceláři, kterou jste právě vybudovali.",
    confirm_room = "Klikněte levým tlačítkem na blikající ikonu pro dokončení místnosti, nebo klikněte na ikonku X, abyste se vrátili k umístění dveří a oken.",
  },
  room_requirements = {
    op_need_two_surgeons = "Zaměstnejte dva Chirurgy k provádění operací na Operačním Sále.",
    op_need_ward = "Musíte vybudovat Lůžkové Oddělení k vyšetření pacientů před operací.",
    research_room_need_researcher = "K použití Výzkumné Laboratoře musíte zaměstnat Doktora s kvalifikací Výzkumníka.",
    training_room_need_consultant = "Musíte zaměstnat Primáře, který bude v Učebně učit.",
    pharmacy_need_nurse = "Pro tuto Lékárnu musíte zaměstnat Sestru.",
    reception_need_receptionist = "Musíte zaměstnat Recepční, jinak vám pacienti nepřestanou bloudit.",
    op_need_another_surgeon = "Stále musíte ještě zaměstnat jednoho Chirurga, abyste mohli léčit na Operačním Sále.",
    psychiatry_need_psychiatrist = "Když jste nyní postavili Psychiatrii, musíte také zaměstnat Psychiatra.",
    ward_need_nurse = "Pro toto Lůžkové Oddělení musíte zaměstnat Sestru.",
    gps_office_need_doctor = "Potřebujete zaměstnat Doktora, aby v této Kanceláři pracoval.",
  },
  research = {
    new_available = "Nový %s je dostupný.",
    drug_fully_researched = "%s jste vyzkoumali na 100 %.",
    new_drug_researched = "Byl vynalezen nový lék pro léčbu %s.",
    drug_improved = "Lék na %s byl vylepšen vaší Výzkumnou Laboratoří.",
    autopsy_discovered_rep_loss = "Váš Auto-pitevní stroj byl odhalen. Za to vás veřejnost nepochválí!",
    new_machine_researched = "Povedlo se vynalézt zbrusu novou věc - %s.",
    machine_improved = "%s byl vylepšen vaší Výzkumnou Laboratoří.",
    drug_improved_1 = "Lék %s byl vylepšen vaší Výzkumnou Laboratoří."
  },
  cheats = {
    th_cheat = "Blahopřejeme, právě jste odemkli cheaty!",
    roujin_off_cheat = "Roujinova výzva deaktivována.",
    roujin_on_cheat = "Roujinova výzva aktivována! Hodně štěstí...",
    norest_off_cheat = "Už bylo na čase! Snad teď bude větší klid. Zaměstnanci opět budou odpočívat jako obvykle.",
    norest_on_cheat = "Ale ne! Vaši zaměstnanci objevili skládku kávy a kratomu a nepotřebují žádný odpočinek.",
    queuejump_off_cheat = "Lidé jsou zase sobci a nedovolí ani pacientům před smrtí je předběhnout ve frontě.",
    queuejump_on_cheat = "Pacienti v nemocnici jsou ohleduplní a pouští umírající pacienty před sebe.",
    superdoctor_off_cheat = "Nejlepší lékařská fakulta v okolí už tuto nemocnici svým absolventům nedoporučuje.",
    superdoctor_on_cheat = "Nejlepší lékařská fakulta v okolí doporučuje tuto nemocnici svým absolventům. Je na čase najmout nové lékaře.",
  },
  room_forbidden_non_reachable_parts = "Umístění místnosti zde by zapříčinilo, že části nemocnice by byly nedostupné.",
  level_progress = {
    improve_reputation = "Potřebujete svoji reputaci zlepšit alespoň o %d, abyste vůbec měli šanci tuto úroveň vyhrát.",
    three_quarters_lost = "Jste na třech čtvrtinách cesty k prohře v této úrovni.",
    another_patient_cured = "Výborně – další pacient vyléčen. To už máme %d vyléčených.",
    three_quarters_won = "Jste na třech čtvrtinách cesty k výhře této úrovně.",
    nearly_lost = "Dostáváte se velmi blízko k prohře této úrovně.",
    halfway_won = "Jste tak na půli cesty k výhře v této úrovni.",
    another_patient_killed = "Ale ne! Zabili jste dalšího pacienta. To už je %d úmrtí.",
    dont_kill_more_patients = "Jste nemocnice, ne pohřebiště! Pokuste se nikoho už nezabít.",
    reputation_good_enough = "Krásně, vaše reputace je dost vysoká na výhru této úrovně. Udržujte ji nad %d a vyřešte všechny požadavky, abyste mohli postoupit.",
    nearly_won = "Výhra této úrovně je vám na dosah.",
    hospital_value_enough = "Udržte hodnotu své nemocnice nad %d a věnujte se dalším požadavkům k výhře úrovně.",
    close_to_win_increase_value = "Dostáváte se velmi blízko k výhře. Zvyšte hodnotu Vaší nemocnice alespoň o %d.",
    cured_enough_patients = "Sice jste vyléčili dostatek pacientů, ale musíte splnit ještě pár požadavků, abyste úroveň vyhráli.",
    financial_criteria_met = "Splnili jste finanční kritéria pro tuto úroveň. Nyní udržujte váš účet nad %d a zároveň se ujistěte, že vaše nemocnice dobře běží.",
    halfway_lost = "Jste na půli cesty k prohře v této úrovni.",
  },
  warnings = {
    litter_catastrophy = "Situace s odpadky je bezútěšná. Ať na tom hned začne pracovat tým Údržbářů!",
    financial_trouble = "Jste ve vážných finančních potížích. Hned si udělejte pořádek v účetnictví! Pokud ztratíte dalších %d, tak zahodíte celou tuto úroveň!",
    need_toilets = "Pacienti potřebují toalety. Vybudujte je na snadno přístupném místě.",
    many_epidemics = "Vypadá to, že u vás propukla více než jedna epidemie najednou. To by mohla být obrovská katastrofa, takže s tím rychle něco dělejte.",
    need_staffroom = "Postavte Místnost pro Zaměstnance, aby si vaši zaměstnanci měli kde odpočinout.",
    nobody_cured_last_month = "Minulý měsíc nebyl vůbec nikdo vyléčen. Víte, že jsme v nemocnici, že jo?",
    charges_too_high = "Vaše poplatky jsou vysoké. Sice budete mít krátkodobě vysoké příjmy, ale později se lidé raději zvednou a odejdou k levnější konkurenci.",
    patient_stuck = "Někdo zabloudil, ani recepce mu nepomohla. Zkuste nestavět labyrinty.",
    build_staffroom = "Okamžitě postavte Místnost pro Zaměstnance. Vaši zaměstnanci pracují příliš tvrdě a jsou na pokraji zhroucení. No tak - mějte rozum!",
    doctor_crazy_overwork = "Ale ne! Jeden z vašich Doktorů se kvůli přepracování zbláznil. Okamžitě mu dopřejte odpočinek, než bude pozdě!",
    machinery_very_damaged = "Naléhavé! Řekněte vašemu Údržbáři, aby okamžitě opravil vaše stroje, jinak brzy vybuchnou!",
    nurses_tired2 = "Vaše Sestry jsou velmi unavené. Dopřejte jim chvilku odpočinku.",
    patients_very_thirsty = "Pacienti trpí žízní. Pokud brzy neumístíte automaty na nápoje, budete čelit velkému odlivu pacientů do hospody vedle.",
    machinery_deteriorating = "Vaše stroje začaly chátrat kvůli nadměrnému užívání. Hlídejte je, jinak je budete sbírat po kouscích.",
    machine_severely_damaged = "%s je velmi blízko k neopravitelné škodě.",
    people_have_to_stand = "Trpící lid musí stát. Popřemýšlejte nad magickým lékem na stání.",
    machinery_damaged2 = "Musíte brzy zaměstnat Údržbáře, aby opravil vaše stroje.",
    no_desk_3 = "Užíváte si klidu? Skoro rok a vy nemáte pracující recepci! Jak si myslíte, že vám sem budou chodit pacienti? Hned to vyřešte a přestaňte se flákat!",
    deal_with_epidemic_now = "Pokud se s touto epidemií brzo něco neprovede, budete až po uši v průšvihu. Tak pohyb!",
    too_many_plants = "Máte příliš mnoho květin. Jsme v nemocnici, ne v džungli.",
    cannot_afford = "S vaším účtem tuto osobu opravdu k práci u vás nepřesvědčíte!",
    cannot_afford_2 = "To není drahé, jen vy nejste dost bohatí!",
    patients_thirsty = "Lidé začínají vysychat jako rozinky. Možná byste je mohl ovlažit několika automaty na nápoje.",
    machinery_slightly_damaged = "Vaše stroje v nemocnici jsou lehce poškozené. Udržujte je v kondici, než se stane neštěstí.",
    change_priorities_to_plants = "Musíte změnit priority vašich Údržbářů, jinak máte ze zeleně sušeň.",
    queue_too_long_send_doctor = "Vaše fronty v %s jsou delší než na banány. Ujistěte se, že v místnosti je doktor.",
    too_much_litter = "Máte problém s odpadky. Třeba by to mohli vyřešit Údržbáři.",
    place_plants_to_keep_people = "Lidé odchází. Umístěním kytiček je můžete přesvědčit, aby zůstali.",
    research_screen_open_1 = "Předtím, než můžete vstoupit na obrazovku Výzkumu, musíte postavit Výzkumnou Laboratoř.",
    researcher_needs_desk_1 = "Každý Výzkumník potřebuje pro práci svůj stůl.",
    researcher_needs_desk_2 = "Váš Výzkumník je potěšen vaší velkorysostí mu poskytnout přestávku při práci. Pokud jste zamýšleli, aby současně pracovalo více výzkumníků, musíte každému pořídit vlastní stůl pro práci.",
    researcher_needs_desk_3 = "Dva Výzkumníky k jednomu stolu nenatlačíte.",
    nurse_needs_desk_1 = "Každá Sestra potřebuje pro svoji práci vlastní stůl.",
    nurse_needs_desk_2 = "Vaše Sestra je přímo nadšená množstvím volna, které ji poskytujete. Pokud jste měli v úmyslu její začlenění do pracovního procesu, možná by se hodilo dát každé stůl, u kterého mohou pracovat.",
    research_screen_open_2 = "Výzkum je v současné úrovni zakázán.",
    no_desk_1 = "Pokud chcete, aby lidé do vaší nemocnice chodili, budete muset najmout Recepční a postavit jí Recepci, kde může pracovat!",
    queue_too_long_at_reception = "Máte příliš mnoho pacientů čekajících na Recepci. Napadlo vás postavit další Recepci a zaměstnat k ní Recepční?",
    machines_falling_apart = "Vaše stroje se začínají rozpadat. Okamžitě k nim pošlete Údržbáře s izolepou!",
    patients_too_hot = "Pacientům začíná být velké horko. Buď nějaké radiátory odstraňte, snižte teplotu nebo umístěte více automatů na nápoje.",
    staff_tired = "Vaši zaměstnanci začínají být pěkně unavení. Pokud je nenecháte trochu si odpočinout v Místnosti pro Zaměstnance, někteří pod tlakem zešílí.",
    cash_low_consider_loan = "Váš účet se blíží k absolutní nule. Přemýšleli jste o půjčce?",
    patient_leaving = "Pacient odchází. Důvod? Vaše mizerně spravovaná, nepřívětivá a špatně vybavená nemocnice.",
    build_toilet_now = "Hned vybudujte toaletu, jinak to lidé nevydrží. Nesmějte se - jinak vás ten smích rychle přejde.",
    epidemic_getting_serious = "Ta Nakažlivá Choroba se stává vážnou. Musíte brzo něco udělat!",
    money_very_low_take_loan = "Výše vašeho účtu za chvilku klesne pod Mariánský příkop. Mohli byste si vzít půjčku, víte?",
    more_benches = "Promyslete si umístění více laviček. Nemocní lidé nenávidí, když musejí stát.",
    some_litter = "Více Údržbářů by mohlo stihnout uklidit dříve, než se tady z toho stane skládka.",
    patients_very_cold = "Pacienti se mění v kostky ledu. Zkuste zvýšit teplotu vytápění nebo umístěte více radiátorů ve vaší nemocnici.",
    receptionists_tired2 = "Vaše Recepční jsou velmi vyčerpané. Hned je nechte odpočinout.",
    patients_getting_hot = "Pacienti se začínají vypařovat. Snižte teplotu vytápění nebo odstraňte některé radiátory.",
    people_did_it_on_the_floor = "Někteří pacienti to už nezvládli. Čištění bude pro někoho velká práce.",
    patients_really_thirsty = "Vaše nemocnice připomíná Saharu. Umístěte více automatů na nápoje nebo přemístěte existující blízko k největším frontám.",
    doctors_tired = "Vaši Doktoři téměř usínají při práci. Hned je nechte odpočinout.",
    financial_trouble3 = "Vaše bankovní bilance vypadá lehce znepokojivě. Přemýšlejte, kde se dá něco přivydělat. Ke katastrofě vám zbývá jen %d.",
    handymen_tired2 = "Vaši Údržbáři jsou naprosto zničení. Dopřejte jim odpočinek, nebo se rozsypou... a vaše stroje s nimi.",
    no_desk_2 = "Výborně, to musí být světový rekord: skoro rok a žádní pacienti! Pokud chcete pokračovat jako správce této nemocnice, budete muset najmout recepční a postavit recepci kde může pracovat!",
    patients_thirsty2 = "V nemocnici jsou lidé, ne kaktusy. Měli byste umístit další automaty na nápoje nebo existující přesunout blíže k lidem.",
    people_freezing = "Neuvěřitelné, i přes objev ohně a plynu někteří vaši pacienti mrznou zimou. Postavte radiátory, aby jim bylo tepleji, a zvyšte vytápění.",
    staff_too_hot = "Vaši zaměstnanci se přehřívají. Snižte teplotu nebo odstraňte radiátory z jejich místností.",
    staff_unhappy2 = "Vaši zaměstnanci jsou celkově nešťastní. To vás přijde na odměnách draho.",
    charges_too_low = "Účtujete si příliš málo. Sice to přinese více lidí do nemocnice, ale z nikoho nebudete mít moc velký výdělek.",
    staff_very_cold = "Zaměstnanci pomalu umrzají. Zvyšte teplotu vytápění nebo umístěte více radiátorů.",
    place_plants4 = "Utěšte pacienty pomocí více zeleně v prostředí.",
    nurses_tired = "Vaše Sestry jsou unavené. Dopřejte jim klidu.",
    bankruptcy_imminent = "Hej! Ještě chvilka a zbankrotujete! Není na čase něco změnit?",
    handymen_tired = "Vaši Údržbáři jsou unavení. Pusťte je chvilku na gauč.",
    finanical_trouble2 = "Zařiďte, aby vám přicházely peníze, jinak budete švorc. Úroveň prohrajete, jestli přijdete o dalších %d.",
    desperate_need_for_watering = "Zoufale potřebujete zaměstnat Údržbáře, aby se staral o vaše rostliny.",
    machinery_damaged = "Hned opravte vaše stroje, jinak zanedlouho nebudete mít co opravovat.",
    many_killed = "Už jste zabili %d lidí. Víte, že jste nemocnice, a ne jatka?",
    litter_everywhere = "Všude jsou odpadky. Pošlete na tento problém hejno Údržbářů.",
    falling_3 = "Au, to muselo bolet, zavolejte někdo doktora!",
    no_patients_last_month = "Minulý měsíc nepřišli do vaší nemocnice žádní noví pacienti. Já jen, že bez nich nemocnice ztrácí význam.",
    receptionists_tired = "Vaše Recepční jsou vážně unavené. Nechte je také někdy vyklouznout zpoza recepcí.",
    falling_5 = "Toto není místo pro srážení lidí, přece víte, že jsou nemocní!",
    falling_2 = "Přestaňte si zahrávat, jak by se to líbilo vám?",
    falling_1 = "Hej! Tohle není sranda, dívejte se, kam s tou myší klikáte; mohli byste někoho zranit!",
    falling_6 = "Toto není kuželník, s nemocnými lidmi by se takto nemělo zacházet!",
    more_toilets = "Potřebujete více toalet. Jinak zanedlouho budete muset objednávat plenky. Nebo mopy.",
    falling_4 = "Tohle je nemocnice, ne Theme Park!",
    plants_thirsty = "Starejte se i o vaše rostliny. Nejsou umělé, potřebují nějakou vodu.",
    doctors_tired2 = "Vaši Doktoři jsou neuvěřitelně unavení. Potřebují okamžitý odpočinek, jinak je ani polibek neprobudí.",
    staff_overworked = "Vaši zaměstnanci jsou strašně přepracovaní. Stávají se neschopnými a začnou dělat katastrofické chyby.",
    patients_annoyed = "Lidé jsou strašně naštvaní na vaše vedení nemocnice. A já se jim nedivím. Vzpamatujte se, nebo čelte následkům!",
    hospital_is_rubbish = "Lidé otevřeně říkají, že vaše nemocnice je příšerná. Než se nadáte, vezmou si svoje nemoci jinam.",
    pay_back_loan = "Máte peněz jako šlupek. Skoro stojí za zvážení splatit svoje půjčky.",
    plants_dying = "Vaše rostliny umírají. Voda je pro ně snad cizí slovo. Ať na tom pracuje více Údržbářů, pacienti klestí neocení.",
    patients_unhappy = "Pacienti nemají rádi vaši nemocnici. Měl byste něco udělat pro lepší prostředí.",
    queues_too_long = "Během čekání ve frontě lze zkouknout celou Ulici. Co třeba postavit více místností?",
    place_plants2 = "Lidé prchají. Trochu více rostlin by je mohlo třeba udržet déle.",
    patients_leaving = "Pacienti odcházejí. Zlepšete nemocnici pro vaše návštěvníky umístěním rostlin, laviček, automatů na nápoje a tak dále.",
    money_low = "Váš stav konta tiká na druhou stranu, než by měl!",
    reception_bottleneck = "Na Recepci je zácpa. Postavte další Recepci s Recepční.",
    no_desk = "Není pomalu čas vybudovat Recepci a najmout Recepční?",
    staff_unhappy = "Vaši zaměstnanci jsou nešťastní. Zkuste je uplatit prémiemi, nebo ještě lépe, postavte jim Místnost pro Zaměstnance. Také byste mohli změnit zásady odpočinku vašich zaměstnanců na obrazovce Pravidla.",
    reduce_staff_rest_threshold = "Zkuste snížit práh Odpočinku Zaměstnanců ve vaší obrazovce Pravidel tak, aby vaši zaměstnanci častěji odpočívali. Jen taková rada.",
    place_plants3 = "Pacienti začínají být nešťastní. Umístěte více rostlin, abyste je utěšili.",
    build_toilets = "Hned teď vybudujte Toaletu nebo uvidíte něco velmi nepěkného. A představte si, jak vaše nemocnice bude smrdět.",
    no_desk_4 = "Recepční potřebuje svoji vlastní pracovní stanici, kde bude vítat pacienty při jejich příchodu.",
    no_desk_5 = "Pomalu je na čase investovat do Recepce, za chvíli by vám měli začít chodit pacienti!",
    no_desk_6 = "Recepční máte, tak co kdybyste jí postavili recepci, kde by mohla začít pracovat?",
    no_desk_7 = "Recepci jste postavili, a teď jenom najmout Recepční. Bez ní se ve vaší nemocnici nevyznáte ani vy!",
    another_desk = "Musíte postavit Recepci pro svou novou Recepční.",
    low_prices = "Účtujete si málo za %s. Tím sice do nemocnice nalákáte hodně pacientů, ale moc z nich nevyděláte.",
    high_prices = "Za %s si účtujete moc vysokou částku. Sice zkásnete pacienty o více, ale oni budou rádi platit u konkurence méně.",
    patient_not_paying = "Pacient odešel bez zaplacení %s, protože je to prý moc drahé.",
    fair_prices = "Vaše částka za %s vypadá přijatelně a vyváženě.",
    no_doctor_no_gp_office = "Možná je na čase postavit Kancelář Praktického Lékaře a někoho v ní i zaměstnat.",
    cannot_buy = "Tohoto si již více koupit nemůžete!",
    cannot_afford_machine = "Potřebujete alespoň $%1% na vašem účtu, abyste si mohli koupit novou %2%!",
    no_gp_office = "Trochu vám tu chybí Kancelář Praktického Lékaře, ve které mohou Doktoři diagnostikovat pacienty.",
  },
  earthquake = {
    ended = "Uf. To skoro vypadalo na velký třesk. To byl %d stupeň Richterovy škály.",
    damage = "Toto zemětřesení poškodilo %d strojů a %d lidí v nemocnici.",
    alert = "Varování o zemětřesení. Během zemětřesení budou vaše stroje poškozeny. A pokud se o ně nestaráte, máte oslavu i s ohňostrojem.",
  },
  staff_advice = {
    need_handyman_plants = "Budete muset zaměstnat Údržbáře, aby zaléval květiny.",
    need_doctors = "Potřebujete více Doktorů. Zkuste vaše nejlepší Doktory umístit do místností s dlouhými frontami.",
    need_handyman_litter = "Lidé začali dělat ve vaší nemocnici nepořádek. Zaměstnejte Údržbáře, aby po nich uklízel.",
    too_many_doctors = "Máte příliš mnoho Doktorů. Někteří v současnosti nemají nic na práci.",
    need_handyman_machines = "Pokud budete chtít udržovat stroje ve vaší nemocnici, musíte zaměstnat Údržbáře.",
    need_nurses = "Musíte zaměstnat více Sester. Lůžková Oddělení a Lékárny potřebují Sestru.",
    too_many_nurses = "Myslím, že v současnosti zaměstnáváte příliš mnoho Sester.",
  },
  vomit_wave = {
    started = "Rozmohl se nám tady takový nešvar... Zvratková epidemie. Možná by pomohlo, kdybyste najal více Údržbářů, nemocnice poté nebude zatouchat.",
    ended = "Uf! Vypadá to, že jste tu pouklízeli. Lidem již není ze smrádku nevolno. Do budoucna udržujte vaši nemocnici čistou.",
  },
  epidemic = {
    multiple_epidemies = "Vypadá to, že u vás propukla více než jedna epidemie najednou. To by mohla být obrovská katastrofa, takže s tím rychle něco dělejte.",
    serious_warning = "Ta Nakažlivá Choroba se stává vážnou. Musíte brzo něco udělat!",
    hurry_up = "Pokud s tou epidemií brzo něco neprovedete, budete až po uši v průšvihu. Tak pohyb!",
  },
  boiler_issue = {
    resolved = "Dobré zprávy. Bojler a radiátory nyní opět správně fungují. Během chvilky budou lidé v nemocnici zase ve správném skupenství.",
    maximum_heat = "Bojler ve sklepě se zbláznil. Teplo radiátorů se zaseklo na maximu. Lidé začínají tát! Umístění více automatů na nápoje by pomohlo.",
    minimum_heat = "Ah, tady jste. Bojler ve sklepě je rozbitý. Slyšíte to drkotání zubů pacientů?",
  },
}
staff_descriptions = {
  good = {
    [1] = "Výhodou je rychlost a pilnost. ",
    [2] = "Velká svědomitost. Detailista. ",
    [3] = "Má široký rozsah dovedností. ",
    [4] = "Přátelská povaha a třpytivý úsměv. ",
    [5] = "Úžasná výdrž. Prostě pořád jede. ",
    [6] = "Pozoruhodná slušnost, vlídné chování. ",
    [7] = "Neuvěřitelný talent a schopnosti. ",
    [8] = "Práci, kterou dělá, přikládá velký význam. ",
    [9] = "Puntičkář, který se prostě nevzdává. ",
    [10] = "Nadšeně a s úsměvem pomáhá lidem. ",
    [11] = "Pečující a nápomocný typ. ",
    [12] = "Silná motivace a oddanost práci. ",
    [13] = "Srdce na pravém místě. ",
    [14] = "Nemá předsudky, chce všem pomoct. ",
    [15] = "Jedná klidně a pohotově v nouzových situacích. ",
  },
  bad = {
    [1] = "Šnek. Hádá se kvůli každé maličkosti. ",
    [2] = "Lenoch bez motivace. ",
    [3] = "Ze školy si moc nepamatuje. Zapomíná. ",
    [4] = "Příliš vysoké ego. Leze lidem na nervy. ",
    [5] = "Hrozná výdrž - má špatný přístup. ",
    [6] = "Nedoslýchá. Je slabě cítit zelím. ",
    [7] = "Při práci je k ničemu. Možná přítěž. ",
    [8] = "Dříve koná než přemýšlí. Neumí se soustředit. ",
    [9] = "Často ve stresu. Dost chybuje. ",
    [10] = "Výbuchy hněvu - žhne nenávistí. ",
    [11] = "Neopatrnost a časté nehody. ",
    [12] = "Nezájem o práci. Líná veš. ",
    [13] = "Pošetile riskuje, prý na tom nezáleží. ",
    [14] = "Svému okolí často podkopává nohy. ",
    [15] = "Zosobnění arogance a nafoukanosti. ",
  },
  misc = {
    [1] = "Sbírá figurky slonů. ",
    [2] = "Chodí se potápět. ",
    [3] = "Dělá sochy z ledu. ",
    [4] = "Vítěz jednoho dílu Neváhej a toč! ",
    [5] = "Jezdí v závodních autech. ",
    [6] = "Skáče bungee-jumping. ",
    [7] = "Sbírá pivní tácky. ",
    [8] = "Ve volném čase skáče z pódií. ",
    [9] = "Nejraději surfuje pomocí prdění. ",
    [10] = "Užívá si rozšiřování řek. ",
    [11] = "Destiluje whisky. ",
    [12] = "Zkušenosti s kutilstvím. ",
    [13] = "Obdivuje hry Járy Cimrmana. ",
    [14] = "Hodně hraje Theme Park. ",
    [15] = "Má řidičák na náklaďák. ",
    [16] = "Chodí závodit na motorkách. ",
    [17] = "Hraje na klasické housle a violoncello. ",
    [18] = "Vykrádá vraky vlaků. ",
    [19] = "Miluje psy. ",
    [20] = "Zpívá si ve sprše. ",
    [21] = "Často se koupe v kašně. ",
    [22] = "Vyučuje práce s rafií. ",
    [23] = "Vydlabává zeleninu a používá ji jako držáky na mýdlo. ",
    [24] = "Zvláštní policejní detektiv na částečný úvazek. ",
    [25] = "Zkušenost s moderováním kvízového pořadu. ",
    [26] = "Sbírá šrapnely z 2. světové války. ",
    [27] = "Přemisťuje nábytek. ",
    [28] = "Poslouchá rave a trip-hop. ",
    [29] = "Zbavuje se hmyzu deodorantem ve spreji. ",
    [30] = "Pokřikuje na špatné komiky. ",
    [31] = "Špehuje pro obecní úřad. ",
    [32] = "Tajně pečuje o zahradu. ",
    [33] = "Pašuje falešné hodinky. ",
    [34] = "Zpívá v rock'n'rollové skupině. ",
    [35] = "Uctívá denní televizní vysílání. ",
    [36] = "Lechtá pstruhy. ",
    [37] = "Láká turisty v muzeu. ",
  },
}
load_game_window = {
  caption = "Načíst hru (%1%)",
  load_button = "Načíst",
}
load_map_window = {
  caption = "Načíst mapu (%1%)",
  load_button = "Načíst",
}
menu_options_game_speed = {
  slowest = "    (%1%) NEJPOMALEJŠÍ  ",
  slower = "    (%1%) POMALEJŠÍ  ",
  pause = "    (%1%) POZASTAVENO  ",
  normal = "    (%1%) NORMÁLNÍ  ",
  max_speed = "    (%1%) MAX RYCHLOST  ",
  and_then_some_more = "    (%1%) A JEŠTĚ O TROCHU VÍC ",
}
humanoid_name_starts = {
  [1] = "ZLA",
  [2] = "VYSO",
  [3] = "TO",
  [4] = "JESA",
  [5] = "BOŘI",
  [6] = "NEPRA",
  [7] = "RA",
  [8] = "PAVO",
  [9] = "PODE",
  [10] = "DARDA",
  [11] = "BA",
  [12] = "PRA",
  [13] = "ČLO",
  [14] = "DVĚ",
  [15] = "VLA",
  [16] = "MARU",
  [17] = "KRA",
  [18] = "RYBA",
  [19] = "VODA",
  [20] = "MILE",
  [21] = "MIKA",
  [22] = "NE",
  [23] = "BOHA",
  [24] = "SKORO",
  [25] = "BUKO",
  [26] = "HRO",
  [27] = "CUKA",
  [28] = "BÍLO",
  [29] = "VLA",
  [30] = "BŘE",
  [31] = "PODI",
  [32] = "BRA",
  [33] = "KRALE",
}
humanoid_name_ends = {
  [1] = "K",
  [2] = "TOKNOT",
  [3] = "TAK",
  [4] = "MIK",
  [5] = "SNOB",
  [6] = "KOBKA",
  [7] = "TUNA",
  [8] = "SYN",
  [9] = "LAD",
  [10] = "PLOD",
  [11] = "STROM",
  [12] = "LOK",
  [13] = "ŠUNKA",
  [14] = "PRÁH",
  [15] = "PRD",
  [16] = "PECH",
  [17] = "MÁK",
  [18] = "KUNA",
  [19] = "VON",
  [20] = "MUŽ",
  [21] = "MĚLTO",
  [22] = "PILA",
  [23] = "VIC",
  [24] = "PAN",
  [25] = "NECH",
  [26] = "ČIN",
}
trophy_room = {
  rats_accuracy = {
    trophies = {
      [1] = "Je Vám udělen Pohár Syndicate Wars Přesnosti ve Střílení za to, že jste měli %d%% přesnost při střílení krys.",
      [2] = "Tento pohár připomíná Vaši neuvěřitelnou přesnost při zabití %d%% krys, na které jste ve Vaší nemocnici mířili v posledním roce.",
      [3] = "Na oslavu události Vašeho zabití %d%% všech krys ve Vaší nemocnici, je Vám udělen Pohár Dungeon Keeper Havěti Zbavený. Blahokrysujeme!",
    },
  },
  happy_staff = {
   regional_bad = {
      [1] = "Všichni Vaši zaměstnanci byli minulý rok velmi nešťastní. Měli jste si toho všimnout. Teď mají všechny ostatní nemocnice zaměstnance šťastnější než Vy.",
    },
    awards = {
      [1] = "Vaši zaměstnanci Vám udělují tuto cenu. Říkají, že i když je vždy co zlepšovat, zacházíte s nimi nadmíru dobře.",
      [2] = "Vaši zaměstnanci pro Vás tak rádi pracují, že se nemůžou přestat usmívat. Jste výborný správce.",
    },
    regional_good = {
      [1] = "Vaši zaměstnanci jsou šťastnější než v ostatních nemocnicích. Šťastní zaměstnanci jsou výdělečnější a přesnější. Ministerstvo je potěšeno.",
    },
    penalty = {
      [1] = "Vaši zaměstnanci chtějí, aby se vědělo, že jsou velmi nešťastní. Přitom spokojenost zaměstnanců by měla být Vaší prioritou. Udělejte je šťastnějšími dříve, než je ztratíte.",
    },
    trophies = {
      [1] = "Je Vám udělen Pohár Chechtáka za udržení radosti Vašich pracovitých zaměstnanců tak, jak to jen jde.",
      [2] = "Adami Institut Radosti Vás oceňuje za to, že jste ve Vaší nemocnici neměli minulý rok žádné nešťastné zaměstnance.",
      [3] = "Toto ocenění, Pohár Více Úsměvů, je Vám slavnostně udělen za to, že jste Vaše zaměstnance udrželi šťastné nad rámec Vašich povinností. Úsměvy všude kolem!",
    },
  },
  happy_patients = {
    penalty = {
      [1] = "Lidé přicházející do nemocnice mají otřesné zážitky. Pokud si chcete vysloužit respekt ministerstva, budete se muset snažit více.",
      [2] = "Lidé dostávající ve Vaší nemocnici léčbu jsou velmi nespokojeni se stavem tohoto místa. Měli byste více myslet na blaho svých pacientů.",
    },
    awards = {
      [1] = "Můžete se dmout pýchou nad tím, že lidé v předchozím roce byli ve Vaší nemocnici velmi šťastní.",
      [2] = "Lidé navštěvující Vaši nemocnici byli během jejich léčby v šťastnější než v kterékoliv jiné nemocnici v okolí.",
    },
  },
  happy_vips = {
    trophies = {
      [1] = "Vyhráli jste Nobelovu cenu za dojem na VIP. Každý, kdo v minulém roce navštívil Vaši nemocnici, o ní pěl jen samou chválu.",
      [2] = "Agentura Slavných Lidí by Vám chtěla darovat Pohár Celebrity za potěšení těch, kteří navštívili Vaše zařízení. Považujte se za mírně slavného a skoro jednoho z nás.",
      [3] = "Blahopřejeme Vám k získání ocenění VIP Výlet za ulehčení života těžce pracujících osobností v oku veřejnosti uspokojením těch, co Vaši nemocnici navštívili.",
    },
  },
    pop_percentage = {
    penalty = {
      [1] = "V poslední době se návštěvnost ve Vaší nemocnici blíží k nule. Bez pacientů těžko něco vyděláte.",
      [2] = "Zdejší obyvatelé raději navštěvují okolní nemocnice než tu Vaši. Měli byste se stydět a změnit to.",
    },
    awards = {
      [1] = "Poznamenejte si, že za poslední rok se pacienti nejčastěji obraceli na Vaše služby. Výborně.",
      [2] = "Blahopřejeme. Vaši nemocnici navštěvuje vyšší podíl místní populace než kteroukoliv jinou.",
      [3] = "Úžasné. Do Vaší nemocnice jste nalákali více obyvatel než konkurence v okolí. Jen tak dál.",
    },
  },
  rats_killed = {
    awards = {
    },
    trophies = {
      [1] = "Byl Vám udělen Pohár Proti Havěti za zastřelení %d krys ve Vaší nemocnici během minulého roku.",
      [2] = "Díky Vašim výjimečným schopnostem střílení krys jste získali tento pohár od Federace Proti Krysám a Myším, přesněji pro zabití %d potvor.",
      [3] = "Kvalifikovali jste se na Pohár Deratizérů za výjimečné dovednosti zbavení se %d krys ve Vaší nemocnici v minulém roce.",
    },
  },
  no_deaths = {
    awards = {
      [1] = "Obdrželi jste Ocenění Nikdo-Nechcíp za udržení všech svých pacientů při životě. Jdete ostatním příkladem.",
      [2] = "Toto ocenění jste obdrželi, aby Vám připomínalo nulový počet úmrtí ve Vaší nemocnici tento rok. Blahopřejeme.",
    },
    trophies = {
      [1] = "Společnost Život Jde Dál Vám uděluje tento pohár za zabránění jakémukoliv úmrtí v posledním roce.",
      [2] = "Byl Vám udělen Pohár Zůstávám Naživu za vyhnutí se byť jedinému úmrtí v posledním roce ve Vaší nemocnici. Skvělé.",
      [3] = "Byla Vám udělena trofej Dech a Tep za to, že jste dokázali v tomto roce zabránit jakémukoliv úmrtí ve Vaší nemocnici. Výborně.",
    },
    penalty = {
      [1] = "Počet smrtí ve Vaší nemocnici je nadprůměrný. Věnujte větší pozornost Vaší práci a zajistěte, aby více lidí přežilo.",
      [2] = "Vaše nemocnice je rizikem pro zdraví pacientů. Očekává se, že lidé budou odcházet vyléčeni, a ne mrtvi.",
    },
    regional = {
      [1] = "Počet smrtí ve Vaší nemocnici byl minulý rok nižší než v ostatních nemocnicích. Přijměte prosím cenu Okresního Výboru Nemocnic.",
    },
  },
  healthy_plants = {
    awards = {
      [1] = "Blahopřejeme k získání ocenění společnosti Rosť Více za udržení neobyčejného zdraví Vašich rostlin během minulého roku.",
    },
    trophies = {
      [1] = "Přátelé Pokojových Rostlin Vám udělují Zelený Pohár Zdraví za udržení všech Vašich květin v dobrém stavu.",
      [2] = "Senza Trifidi by Vám chtěli udělit Pohár Fotosyntézy za udržení Vašich rostlin v nemocnici v tom nejlepším možném stavu.",
    },
  },
  many_cured = {
    awards = {
      [1] = "Ministerstvo zdravotnictví Vám gratuluje k vyléčení mnoha pacientů v minulém roce. Díky Vaší práci se zlepšila v okolí životní úroveň.",
      [2] = "Společnost Vašek a Prášek s.r.o. Vám uděluje ocenění za vyléčení více pacientů než kterákoli jiná nemocnice.",
    },
    penalty = {
      [1] = "Vaše nemocnice selhává v poskytnutí účinné léčby pacientům, kteří ji potřebují. Soustřeďte se na Vaše léčby, abyste zvýšili jejich účinnost.",
      [2] = "Vaše nemocnice léčí méně pacientů než kterákoliv jiná. Ministerstvo se cítí Vaším výkonem zklamané. Zkuste s tím něco udělat.",
    },
    regional ={
      [1] = "Slavnostně Vám udělujeme cenu Všemocného léku za vyléčení více lidí než kterákoliv jiná nemocnice.",
    },
    trophies = {
      [1] = "Gratulujeme k výhře Ocenění Antonína Holého za vyléčení mnoha pacientů ve Vaší nemocnici v minulém roce.",
      [2] = "Mezinárodní Nadace Léčení si přeje ocenit skutečnost, že jste vyléčili ohromný počet lidí ve Vaší nemocnici minulý rok, udělením poháru Hodně-Léčíš-Někde.",
      [3] = "Byl Vám darován pohár Kapitána Zdravého za úspěšnou léčbu vysokého procenta pacientů ve Vaší nemocnici v minulém roce.",
    },
  },
  sold_drinks = {
    trophies = {
      [1] = "Světová Asociace Zubařů je hrdá, že Vás může ocenit touto cenou a plaketou za prodej spousty slazených nápojů ve Vaší nemocnici.",
      [2] = "Vaše nemocnice byla oceněna pohárem Šumivý Byznys za prodej nealkoholických nápojů ve Vaší nemocnici za poslední rok.",
      [3] = "Jménem DK Plomby a.s., je Vám udělenen tento čokoládou plněný pohár na oslavu neobyčejného počtu prodaných sodovek.",
    },
  },
  gen_repairs = {
     penalty = {
      [1] = "Vaši údržbáři moc dobře Vaše stroje neudržovali. Měli byste na ně dohlédnout pečlivěji, nebo jich najmout více, aby byli schopni množství práce pojmout.",
      [2] = "V údržbě máte nepořádek. Vaši zaměstnanci by se o stroje měli starat jako o svoje vlastní.",
     },
     awards = {
      [1] = "Obdrželi jste ocenění Šroubek a Vroubek za pohotovost Vašich údržbářů, kteří udržují stroje Vaší nemocnice v dobrém stavu. Gratulujeme.",
      [2] = "Odbor Údržbářů oceňuje pohotové opravy všech strojů ve Vaší nemocnici. Toto je velký úspěch, za který blahopřejeme.",
      [3] = "Vaše stroje jsou skvěle udržované. Oddanost Vašich údržbářů je výjimečná. Vy všichni si toto prestižní ocenění zasloužíte. Výtečná práce.",
     },
  },
  research = {
     regional_good = {
      [1] = "Vaše výzkumné oddělení je nejúspěšnější v okolí. Přijměte cenu Asociace Nemocnic pro své moderní poznatky.",
     },
     regional_bad = {
      [1] = "Všechny nemocnice v okolí mají lepší výzkum než Vy. Ministerstvo vyjadřuje nad Vaším zanedbáním výzkumu silné znepokojení.",
     },
     penalty = {
      [1] = "Ve výzkumu nové léčby, vybavení a léků jste zaostali. Zdravotnictví musí stát na nových poznatcích, které musíte sami získat.",
     },
     awards = {
      [1] = "Výzkum Vaší nemocnice udržel krok s nejnovějšími poznatky. Vaši výzkumní zaměstnanci si tuto cenu zaslouží. Skvělé.",
      [2] = "Během posledního roku jste prozkoumali více léků a zařízení než kdokoliv jiný. Prosím, přijměte toto ocenění od nás všech na ministerstvu.",
     },
  },
    curesvdeaths = {
    penalty = {
      [1] = "Váš poměr vyléčení k úmrtím je opravdu špatný. Měli byste zajistit, že vyléčíte mnohem více lidí, než necháte zemřít. Nebuďte naší ostudou.",
    },
    awards = {
      [1] = "Srdečné gratulace za dosažení úchvatného poměru vyléčení k úmrtím ve Vaší nemocnici minulý rok.",
    },
  },
  emergencies = {
    regional_good = {
      [1] = "Ministerstvo uznává, že Vaše nemocnice zvládla předešlý rok pohotovosti lépe než kterákoliv jiná nemocnice, a uděluje Vám ocenění Rychlonožka.",
    },
    award = {
      [1] = "Blahopřejeme: Vaše efektivní a účinné zvládnutí pohotovostí Vám získalo toto ocenění. Dobrá práce.",
      [2] = "Vaše zacházení s pohotovostmi je výjimečné. Toto ocenění je za to, že jste nejlepší ve zvládání velkých návalů nemocných a trpících.",
    },
    penalty = {
      [1] = "Pohotovosti moc nezvládáte. Přicházející pacienti vyžadují rychlou a přesnou léčbu, kterou nezvládáte poskytovat.",
    },
    regional_bad = {
      [1] = "Vaše nemocnice je ve zvládání pohotovostí ta nejhorší v oblasti. Je Vaší chybou, že se potácíte na konci Okresní Ligy Pohotovostí.",
    },
  },
  all_cured = {
    awards = {
      [1] = "Blahopřejeme k vítězství Ocenění Jana Jánského za úspěšnou léčbu všech pacientů ve Vaší nemocnici za poslední rok.",
    },
    trophies = {
      [1] = "Mezinárodní Nadace Léčení si přeje ocenit skutečnost, že jste vyléčili všechny ve Vaší nemocnici minulý rok tím, že Vám udělí pohár Hodně-Léčíš-Někde.",
      [2] = "Byl Vám darován pohár Kapitána Zdravého za úspěšnou léčbu všech pacientů ve Vaší nemocnici v minulém roce.",
    },
  },
    best_value_hosp = {
    regional = {
      [1] = "Společnost Oligarchů Vám blahopřeje k nejcennější nemocnici v okolí. Dobrá práce. Pokračujte v tom, co děláte.",
    },
    penalty = {
      [1] = "Každá nemocnice v oblasti má vyšší hodnotu než ta Vaše. Udělejte něco s touto ostudnou situací. Investujte do zdraví vašich pacientů!",
    },
    trophies = {
      [1] = "Blahopřejeme k získání ocenění Zlatá Truhlice za nemocnici s nejvyšší hodnotou během minulého roku. Ovšemže je plně zasloužená.",
    },
  },
  high_rep = {
    penalty = {
      [1] = "Za velmi špatnou reputaci za poslední rok vás trest nemine. Ujistěte se, že se to do budoucna zlepší.",
      [2] = "Reputace Vaší nemocnice je nejhorší v oblasti. Jaká ostuda! Zlepšete ji, nebo si hledejte jinou práci.",
    },
    regional = {
      [1] = "Přijměte prosím Cenu Bullfrog za nejvyšší reputaci v tomto roce ze všech nemocnic. Užijte si to - zasloužili jste si ji.",
      [2] = "Tento rok reputace Vaší nemocnice překonala všechny ostatní v oblasti dohromady. To je významný úspěch.",
    },
    awards = {
      [1] = "Výborně. Vyhráváte maličké ocenění za dosažení velmi úctyhodné reputace v posledním roce.",
      [2] = "Úžasné! Vaše nemocnice vyhrává cenu za vybudování nejlepší reputace za poslední rok.",
    },
    },
  cash = "PENÍZE",
  reputation = "REPUTACE",
    consistant_rep = {
    trophies = {
      [1] = "Tímto se Vám slavnostně uděluje ocenění Kabinetu Ministra za dokonalé standardy a nejvyšší možnou reputaci tento rok. Úžasné.",
      [2] = "Blahopřejeme k získání ocenění Křišťálová Lilie za nemocnici s nejlepší reputací během minulého roku. Netřeba dodat, že si jej plně zasloužíte.",
  },
  },
  wait_times = {
    penalty = {
      [1] = "Lidé ve Vaší nemocnici musejí dlouho čekat. Fronty jsou zde delší než na podpultové zboží. Kdybyste se více snažili, mohli by se Vaši pacienti léčit účinněji.",
    },
    award = {
      [1] = "Anonymní Klub Nestíhačů oceňuje, že se ve Vaší nemocnici nestojí žádné dlouhé fronty. Toto je důležité ocenění.",
    },
  },
  cleanliness = {
    regional_good = {
      [1] = "Vaše nemocnice byla vyhodnocena jako jedna z nejčistších široko daleko. Vaši údržbáři si zaslouží prémie. A vy za jejich výcvik také.",
    },
    award = {
      [1] = "Kontroloři si poznamenali, že Vaše nemocnice je velmi čistá. Čisté nemocnice jsou bezpečné nemocnice. Jen tak dál.",
    },
    regional_bad = {
      [1] = "Vaše nemocnice je nejšpinavější v oblasti. Ostatní správci zvládli udržet svoje chodby čistší. Čistota půl zdraví. Zapracujte na tom.",
    },
  },
  hosp_value = {
    penalty = {
      [1] = "Vaší nemocnici se nepodařilo dosáhnout slušné hodnoty. Zkuste změnit svůj způsob nakládání s penězi. Nezapomeňte, že dobrá nemocnice je také drahá nemocnice.",
    },
    regional = {
      [1] = "Jste ekonomický Einstein. Vaše nemocnice má větší hodnotu než kterákoliv jiná nemocnice v oblasti.",
    },
    awards = {
      [1] = "Ministerstvo zdravotnictví by chtělo využít této příležitosti a poblahopřát Vám k působivé celkové hodnotě Vaší nemocnice.",
    },
  },
}
build_room_window = {
  pick_room_type = "Vyberte typ místnosti",
  pick_department = "Vyberte oddělení",
  cost = "Náklady: ",
}
object = {
  dna_fixer = "Genex 2000",
  op_sink1 = "Umyvadlo",
  litter_bomb = "Odpadková bomba",
  auto_autopsy = "Auto-Pitvač",
  door = "Dveře",
  projector = "Projektor",
  radiation_shield = "Radiační štít",
  entrance_left = "Vchodové levé dveře",
  operating_table = "Operační stůl",
  bed2 = "Postel",
  cabinet = "Kartotéka",
  console = "Konzole",
  bed = "Postel",
  couch = "Sedačka",
  drinks_machine = "Automat na nápoje",
  shower = "Sprcha",
  electrolyser = "Elektrolyzér",
  table2 = "Stůl",
  radiator = "Radiátor",
  chair = "Sedačka",
  jelly_moulder = "Forma na sliz",
  computer = "Počítač",
  ultrascanner = "Ultraskener",
  bin = "Koš",
  surgeon_screen = "Zástěna chirurga",
  slicer = "Kráječ",
  bed3 = "Postel",
  x_ray = "Rentgen",
  video_game = "Videohra",
  atom_analyser = "Analyzátor atomů",
  inflator = "Hustilka",
  toilet = "Toaleta",
  x_ray_viewer = "Prohlížeč rentgenových snímků",
  cast_remover = "Řezačka sádry",
  entrance_right = "Vchodové pravé dveře",
  litter = "Odpadek",
  cardio = "Kardiogram",
  plant = "Rostlina",
  pool_table = "Kulečníkový stůl",
  tv = "Televize",
  sofa = "Pohovka",
  lamp = "Lampa",
  fire_extinguisher = "Hasicí přístroj",
  bench = "Sedačka",
  scanner = "Skener",
  op_sink2 = "Umyvadlo",
  toilet_sink = "Umyvadlo",
  hair_restorer = "Sázeč vlasů",
  desk = "Stůl",
  swing_door2 = "Křídlové dveře",
  lecture_chair = "Učební lavice",
  pharmacy_cabinet = "Skříň s léky",
  screen = "Zástěna",
  table1 = "Stůl",
  gates_of_hell = "Brány pekla",
  blood_machine = "Hemogram",
  comfortable_chair = "Pohodlné křeslo",
  bookcase = "Knihovna",
  reception_desk = "Recepce",
  crash_trolley = "Manipulační vozík",
  swing_door1 = "Křídlové dveře",
  skeleton = "Kostlivec",
  rathole = "Krysí díra",
}
handyman_window = {
    all_parcels = "Všude",
    parcel = "Parcela",
    }
policy = {
  staff_leave_rooms = "opouštění pracoviště",
  diag_procedure = "proces vyšetření",
  header = "PRAVIDLA NEMOCNICE",
  sliders = {
    send_home = "POSLAT DOMŮ",
    guess = "ZAČÍT LÉČBU",
    stop = "UKONČIT DIAGNÓZU",
    staff_room = "JÍT SI ODPOČINOUT",
  },
  diag_termination = "ukončení diagnózy",
  staff_rest = "poslat zaměstnance odpočinout",
}
room_classes = {
  treatment = "Léčba",
  diagnosis = "Diagnóza",
  facilities = "Zázemí",
  clinics = "Klinika",
}
tooltip = {
  autosave_frequency = {
    daily = "Automatické uložení každý herní den (vždy na začátku). Celkem 365 uložení v rámci jednoho roku. Počítejte s tím, že jedno uložení může zabrat více než megabajt, tedy adresář s automatickými uloženími může mít 300–500 MB.",
    monthly = "Automatické uložení jednou za herní měsíc (vždy na začátku prvního dne). Celkově 12 uložení v rámci jednoho roku.",
    weekly = "Automatické uložení jednou za herní týden (vždy 1., 7., 14., 21. a 28. den v měsíci). Celkově 60 uložení v rámci jednoho roku.",
  },
  adviser_history = {
    close = "Zavřít historii hlášení",
    delete_message = "Klikněte pro skrytí této zprávy",
    message = "Seznam hlášení - Nejnovější jsou první",
    header = {
      delete_message = "Klikněte pro smazání všech zpráv",
      message = "Historie hlášení",
    },
  },
  folders_window = {
    theme_hospital_install = "Adresář instalace původní hry Theme Hospital, jenž je vyžadován pro spuštění CorsixTH",
    no_font_specified = "Umístění písma zatím nezadáno!",
    browse_font = "Procházet pro výběr jiného souboru s písmem",
    unicode_font = "Umístění souboru s písmem, které je schopno zobrazit znaky Unicode vyžadované vaším jazykem. Pokud toto není zadáno, nebudete moci zvolit jazyky, které potřebují více znaků, než původní hra obsahuje. Příklad: čeština, čínština",
    screenshots = "Standardně je adresář se snímky obrazovky ve stejném umístění jako soubor s nastavením. Pokud toto nechcete, můžete si zvolit vlastní. Stačí zvolit adresář, který chcete použít.",
    reset_to_default = "Resetovat adresář na jeho výchozí umístění ( %1% )",
    back = "Zavřít tuto nabídku a vrátit se zpět do nabídky Nastavení",
    audio_music = "Vyberte umístění .mp3 souborů s hudbou. Adresář musí být již vytvořen, až pak jej můžete zde zvolit.",
    savegames = "Standardně je adresář uložených her na stejném místě jako soubor s nastavením. Pokud toto nechcete, můžete si zvolit svůj vlastní. Stačí zvolit adresář, který chcete používat.",
    browse = "Procházet pro zvolení adresáře",
    browse_screenshots = "Procházet pro zvolení jiného umístění adresáře snímků obrazovky",
    browse_music = "Procházet pro zvolení jiného umístění adresáře s hudbou",
    not_specified = "Žádné umístění adresáře zatím nezadáno!",
    browse_saves = "Procházet pro zvolení jiného umístění vašeho adresáře uložených her",
    default = "Výchozí umístění",
    clear_directory = "Vymazat aktuální výběr adresářů.",
  },
  customise_window = {
    alien_dna_only_by_emergency = "Kvůli chybějícím správným animacím standardně pacienti s Mimozemskou DNA přicházejí pouze jako pohotovost. Abyste je povolili i jako normální pacienty, stačí toto vypnout.",
    enable_avg_contents = "Pokud chcete, aby si hra pamatovala objekty v místnostech, co běžně přidáváte, pak toto zapněte.",
    back = "Zavřít tuto nabídku a přejít zpět do Nastavení",
    movies = "Globální zapnutí videí, pokud je VYPNUTO, nebude se přehrávat žádné video ze hry.",
    disable_fractured_bones_females = "Kvůli špatné animaci jsou standardně zakázány pacientky se Zlomenými Kostmi. Pro povolení pacientek s touto diagnózou ve vaší nemocnici musíte toto vypnout.",
    play_intro = "Zapne nebo vypne úvodní video. Pokud chcete, aby se video přehrálo při spuštění CorsixTH, je třeba mít zapnutá videa.",
    allow_user_actions_while_paused = "V Theme Hospital může hráč při pozastavení hry použít pouze horní lištu. To samé platí v CorsixTH, ale pomocí této volby můžete při pozastavení hry povolit cokoliv.",
    remove_destroyed_rooms = "Pokud chcete povolit možnost odstranit zničené místnosti (za poplatek), zapněte tuto možnost.",
    enable_announcer_subtitles= "Pokud chcete zobrazovat historii hlášení ve hře, povolte tuto možnost.",
    enable_screen_shake = "Zemětřesení ve hře třesou obrazovkou hry. Pokud chcete třes vypnout, vypněte tuto možnost.",
    machine_menu_button = "Pokud chcete mít ve hře k dispozici Správu strojů, povolte tuto možnost. Při příliš malém rozlišení nabídka zůstane skrytá.",
  },
  debug_patient_window = {
    item = "Vytvořit pacienta pro ladění s %s",
  },
  options_window = {
    language = "Vybrat %s jako jazyk hry.",
    language_dropdown_item = "Zvolit %s jako jazyk hry.",
    select_language = "Vybrat jazyk hry",
    back = "Zavřít nastavení",
    folder = "Nastavení složek",
    customise = "Další nastavení, pomocí kterých si můžete svoji hru přizpůsobit.",
    hotkey = "Změnit klávesové zkratky",
    check_for_updates = "Nastavuje, zda má hra při spuštění kontrolovat aktualizace.",
    right_mouse_scrolling = "Přepnout tlačítko myši, kterým lze posouvat kameru",
    language_dropdown_no_font = "Pro použití tohoto jazyka musíte vybrat font podporující tento jazyk v Nastavení > Umístění složek > Písmo",
    autosave_frequency = "Nastavuje, jak často bude hra automaticky ukládána.",
    sound = "Změnit nastavení audia",
    ui_scale_unavailable = "Měřítko UI není k dispozici, je třeba nejprve zvýšit rozlišení hry.",
  },
  graphics_window = {
    fullscreen = "Nastavení, zda má být hra spuštěna v okně nebo v režimu celé obrazovky.",
    fullscreen_button = "Klikněte pro přepnutí režimu celé obrazovky.",
    ui_scale = "Měřítko UI. Zobrazeny jsou pouze možnosti podporované v aktuálním rozlišení, pro další možnosti zvyšte rozlišení hry.",
    select_ui_scale = "Vyberte nové měřítko UI",
    width = "Zadejte požadovanou šířku obrazovky hry.",
    height = "Zadejte požadovanou výšku obrazovky hry.",
    apply = "Použít zadané rozlišení",
    cancel = "Vrátit se zpět bez změny rozlišení",
  },
  audio_window = {
    audio_button = "Zapnout nebo vypnout všechny zvuky ve hře.",
    audio = "Globální zapnutí zvuků, pokud je VYPNUTO, nebude se přehrávat žádný zvuk ze hry.",
    jukebox = "Otevře Jukebox pro ovládání hudby ve hře",
    announcement_volume = "Hlasitost hlášení",
    back = "Zavřít okno",
    browse = "Prohlížet pro nalezení adresáře",
    browse_soundfont = "Prohlížet pro jiný Soundfont (sf2, sf3) ( Nyní zvolen: %1% ) ",
    midi_api = "API pro přehrávání (MIDI) hudby ze hry. Nevyužívá adresář s vlastní hudbou.",
    midi_port = "MIDI port pro přehrávání hudby ze hry.",
    music_volume = "Hlasitost hudby",
    no_soundfont_specified = "Používá výchozí Soundfont",
    sound_volume = "Hlasitost zvuků",
    soundfont = "Umístění Soundfont souboru pro přehrávání (MIDI) hudby ze hry. Pokud není žádný vybrán, používá výchozí Soundfont.",
  },
  accessibility_window = {
    apply_shift_scrollspeed = "Použít nastavenou rychlost posouvání po obrazovce s shiftem.",
    apply_scrollspeed = "Použít nastavenou rychlost posouvání po obrazovce.",
    cancel_shift_scrollspeed = "Neměnit rychlost posouvání po obrazovce s shiftem.",
    apply_zoomspeed = "Použít nastavenou rychlost přibližování.",
    scrollspeed = "Nastavte rychlost posouvání po obrazovce v rozmezí 1 (nejpomalejší) až 10 (nejrychlejší). Výchozí hodnota je 2.",
    capture_mouse = "Kliknutím přepnete zachytávání kurzoru v okně hry (tedy myš nebude moct opustit okno hry).",
    cancel_scrollspeed = "Neměnit rychlost posouvání po obrazovce.",
    shift_scrollspeed = "Nastavte rychlost posouvání po obrazovce s shiftem v rozmezí 1 (nejpomalejší) až 10 (nejrychlejší). Výchozí hodnota je 4.",
    zoom_speed = "Nastavte rychlost přibližování v rozmezí 10 (nejpomalejší) až 1000 (nejrychlejší). Výchozí hodnota je 80.",
    cancel_zoomspeed = "Neměnit rychlost přibližování",
  },
  update_window = {
    download = "Stáhnout nejnovější verzi CorsixTH.",
    ignore = "Zatím neaktualizovat. Při příštím spuštění CorsixTH vám toto upozornění vyskočí znovu.",
  },
  information = {
    close = "Zavřít informační dialogové okno",
  },
  menu_list_window = {
    save_date = "Klikněte zde pro seřazení seznamu podle posledního data změny.",
    name = "Klikněte zde pro seřazení seznamu podle názvu.",
    back = "Zavřít toto okno",
    ok = "Potvrdit volby",
  },
  cheats_window = {
    close = "Zavřít dialogové okno cheatů.",
    cheats = {
      lose_level = "Prohrát tuto úroveň.",
      emergency = "Vytvořit havárii.",
      end_year = "Přeskočit na konec roku.",
      earthquake = "Vytvořit zemětřesení.",
      money = "Přidat 10 000$ na bankovní účet.",
      win_level = "Vyhrát tuto úroveň.",
      vip = "Vytvořit VIP.",
      all_research = "Dokončit veškerý výzkum.",
      create_patient = "Vytvořit pacienta (na kraji mapy).",
      end_month = "Přeskočit na konec měsíce.",
      epidemic = "Vytvořit nakažlivého pacienta, který může způsobit epidemii.",
      toggle_infected = "Zobrazit/Skrýt ikony nakažení pro aktivní zjištěné epidemie.",
      increase_prices = "Zvýšit všechny ceny o 50% (max. 200%).",
      decrease_prices = "Snížit všechny ceny o 50% (min. 50%).",
      toggle_earthquake = "Vypne/zapne zemětřesení",
      max_reputation = "Nastaví reputaci nemocnice na maximum",
      toggle_epidemic = "Vypne/zapne možnost epidemií",
      show_infected = "Ukáže/Skryje ikony u nakažených pacientů aktivní, odhalené epidemie",
      reset_death_count = "Nastaví počet úmrtí v nemocnici na 0",
      repair_all_machines = "Opraví všechny stroje v nemocnici.",
      toggle_invulnerable_machines = "Přepne, zda se stroje opotřebovávají.",
    },
  },
  buy_objects_window = {
    price = "Cena položky",
    cancel = "Zrušit",
    confirm = "Koupit položku/y",
    total_value = "Celková hodnota objednaných položek",
    decrease = "Koupit o jednu položku méně",
    increase = "Koupit o jednu položku více",
  },
  custom_game_window = {
    free_build = "Toto políčko zaškrtněte, pokud nechcete řešit peníze ani podmínky výhry/prohry.",
    load_selected_level = "Načíst a hrát zvolenou úroveň.",
    choose_game = "Klikněte na úroveň pro zobrazení jejího popisu.",
  },
  new_game_window = {
    easy = "Pokud jste začátečníci v simulačních hrách, tak toto je volba pro Vás.",
    cancel = "Ah, já vlastně nechtěl začít novou hru!",
    difficulty = "Vyberte úroveň obtížnosti, se kterou chcete hru hrát.",
    tutorial = "Pokud chcete se začátkem trochu pomoct, zapněte tuto volbu.",
    hard = "Pokud hru znáte a prahnete po výzvě, tak si vyberte tuto volbu.",
    medium = "Toto je střední cesta, když nevíte, co si vybrat.",
    player_name = "Zadejte jméno, kterým chcete být ve hře oslovováni.",
    start = "Zahájit hru.",
  },
  machine_window = {
    close = "Zavřít",
    replace = "Vyměnit stroj",
    status = "Stav stroje",
    repair = "Přivolat Údržbáře, aby stroj opravil",
    name = "Název",
    times_used = "Počet použití stroje",
    toggle_machine_menu = "Klikněte pro zobrazení Správy strojů",
  },
  machine_menu = {
    smoking = "Toto políčko je zaškrtnuté pokud tomuto stroji hrozí výbuch. Kliknutím koupíte nový stroj a nahradíte jím starý.",
    remaining_strength = "Tato hodnota ukazuje, kolik použití tento stroj ještě snese před opravou.",
    header = {
      smoking = "Kontrolka nebezpečí",
      remaining_strength = "Zbývající výdrž do nutné opravy.",
      machine = "Typ stroje",
      ratio = "Poměr zbývající výdrže k celkové výdrži stroje.",
      total_strength = "Celková výdrž stroje do první opravy.",
      assigned = "Kontrolka přidělení opravy stroje.",
      status = "Stav strojů",
    },
    close = "Zavře okno správy strojů",
    sort = "Klikněte pro seřazení dle této hodnoty.",
    machine = "Seznam strojů - klikněte na stroj pro otevření jeho okna s informacemi a umístění kamery na něj.",
    ratio = "Tato hodnota ukazuje poměr zbývající výdrže k celkové výdrži stroje.",
    total_strength = "Tato hodnota ukazuje, kolik použití tento stroj jako nový snese před první opravou.",
    assigned = "Toto políčko je zaškrtnuté pokud je k opravě tohoto stroje přivolán Údržbář. Klikněte pro ukázání přiděleného Údržbáře.",
  },
  calls_dispatcher = {
    close = "Zavřít okno úkolů a přiřazení.",
    task = "Seznam úkolů - klikněte na úkol pro otevření okna přiděleného zaměstnance a přejděte na místo úkolu.",
    assigned = "Tento rámeček je zaškrtnut, když je úkol někomu přidělen.",
  },
  staff_window = {
    happiness = "Spokojenost",
    salary = "Měsíční plat",
    doctor_seniority = "Zkušenost - Rezident, Doktor nebo Primář",
    skills = "Kvalifikace",
    tiredness = "Únava",
    name = "Jméno zaměstnance",
    psychiatrist = "Psychiatr",
    close = "Zavřít",
    face = "Fotografie - klikněte pro otevření obrazovky Správy zaměstnanců",
    pick_up = "Přemístit",
    center_view = "Levým kliknutím se přiblížíte na zaměstnance, pravým kliknutím mezi zaměstnanci přepínáte",
    researcher = "Výzkumník",
    sack = "Propustit",
    surgeon = "Chirurg",
    ability = "Schopnosti",
  },
  town_map = {
    people = "Zobrazit lidi",
    fire_extinguishers = "Zobrazit hasicí přístroje",
    plants = "Zobrazit rostliny",
    heat_inc = "Zvýšit teplotu vytápění",
    balance = "Stav účtu",
    heat_level = "Úroveň tepla",
    objects = "Zobrazit objekty",
    radiators = "Zobrazit radiátory",
    heat_dec = "Snížit teplotu vytápění",
    close = "Odejít z Mapy města",
    heating_bill = "Měsíční platba za vytápění",
  },
  casebook = {
    cure_type = {
      surgery = "Tato nemoc vyžaduje operaci.",
      drug_percentage = "Tato léčba používá lék - Váš je účinný na %d%%.",
      drug = "Tato léčba vyžaduje lék.",
      machine = "Tato léčba vyžaduje stroj.",
      unknown = "Stále nevíte, jak léčit tuto nemoc.",
      psychiatrist = "Tuto léčbu provádí psychiatr.",
    },
    cured = "Počet vyléčení",
    reputation = "Reputace vyšetření/léčby",
    down = "Dolů",
    research = "Klikněte zde k použití rozpočtu Výzkumu Specializací pro tuto léčbu.",
    sent_home = "Počet pacientů poslaných domů",
    close = "Zavřít Seznam nemocí",
    up = "Nahoru",
    deaths = "Počet úmrtí",
    earned_money = "Částka, kterou zatím vyšetření vydělalo.",
    increase = "Zvýšit poplatek",
    decrease = "Snížit poplatek",
    cure_requirement = {
      hire_surgeons = "K provádění operací potřebujete zaměstnat dva chirurgy.",
      not_possible = "Tuto nemoc ještě nezvládnete léčit.",
      hire_staff_old = "Ke zvládnutí této léčby potřebujete zaměstnat %s.",
      hire_staff = "Ke zvládnutí této léčby potřebujete najmout zaměstnance.",
      hire_surgeon = "K provedení operace potřebujete zaměstnat alespoň dva chirurgy.",
      build_room = "Ke zvládnutí této léčby potřebujete vybudovat novou místnost.",
      build_ward = "Ke zvládnutí této léčby potřebujete vybudovat Lůžkové Oddělení.",
      ward_hire_nurse = "Ke zvládnutí této léčby potřebujete Sestru na Lůžkovém Oddělení.",
      possible = "Tuto nemoc zvládáte vyléčit.",
      research_machine = "Pro tuto léčbu potřebujete vynalézt nové stroje.",
    },
    treatment_charge = "Poplatek za vyšetření, který pacient platí.",
  },
  hire_staff_window = {
    qualifications = "Kvalifikace",
    salary = "Požadovaný plat",
    receptionists = "Zobrazit uchazečky na Recepční",
    prev_person = "Zobrazit předchozího uchazeče",
    psychiatrist = "Psychiatr",
    nurses = "Zobrazit uchazečky na Sestru",
    doctors = "Zobrazit uchazeče na Doktora",
    doctor_seniority = "Zkušenost Doktora (Rezident/Doktor/Primář)",
    cancel = "Zrušit",
    staff_ability = "Schopnosti",
    next_person = "Zobrazit dalšího uchazeče",
    researcher = "Výzkumník",
    handymen = "Zobrazit uchazeče na Údržbáře",
    surgeon = "Chirurg",
    hire = "Zaměstnat uchazeče",
  },
  toolbar = {
    charts = "Grafy (%s)",
    policy = "Pravidla (%s)",
    objects = "Vybavit chodbu (%s)",
    status = "Postup v úrovni (%s)",
    reputation = "Vaše reputace",
    research = "Výzkum (%s)",
    bank_button = "Levé kliknutí (%s) pro Správce banky, pravé kliknutí (%s) pro Bankovní výpisy",
    rooms = "Postavit místnosti (%s)",
    town_map = "Mapa města (%s)",
    casebook = "Seznam nemoc (%s)",
    edit = "Upravit místnosti/položky (%s)",
    date = "Datum",
    staff_list = "Správa zaměstnanců (%s)",
    balance = "Stav vašeho účtu",
    hire = "Najmout zaměstnance (%s)",
    machine_menu = "Správa strojů (%s)",
  },
  main_menu = {
    load_game = "Načíst uloženou hru",
    options = "Nastavení hry",
    load_menu = {
      load_slot = "NAČÍST HRU",
      empty_slot = "PRÁZDNÉ",
    },
    new_game = "Začít novou hru (od začátku)",
    continue = "Pokračovat v předchozí hře",
    custom_level = "Hrát úroveň vytvořenou komunitou",
    network = "Spustit hru po síti",
    exit = "Ne, ne, prosím neodcházejte!",
    quit = "Odejít",
    custom_campaign = "Hrát kampaň vytvořenou komunitou",
    map_edit = "Vytvořit vlastní mapu",
  },
  queue_window = {
    num_expected = "Počet pacientů, kteří jdou od Recepční do této fronty",
    dec_queue_size = "Zmenšit maximální počet lidí ve frontě",
    num_entered = "Počet pacientů, kteří doteď do místnosti vešli",
    num_in_queue = "Počet pacientů čekajících ve frontě",
    close = "Zavřít",
    patient = "Přetáhněte pacienta pro jeho přesun ve frontě. Pravým kliknutím jej z nemocnice vykážete (domů nebo ke konkurenci)",
    max_queue_size = "Maximální počet lidí ve frontě (Recepční při překročení velikosti pacienty sem nepošle)",
    inc_queue_size = "Zvětšit maximální počet lidí ve frontě",
    front_of_queue = "Přetáhněte pacienta na tuto ikonu pro přesun na začátek fronty",
    end_of_queue = "Přetáhněte pacienta na tuto ikonu pro přesun na konec fronty",
    patient_dropdown = {
      send_home = "Vykázat pacienta z nemocnice",
      hospital_3 = "Odkázat pacienta do jiné nemocnice",
      reception = "Poslat pacienta k Recepční",
      hospital_2 = "Odkázat pacienta do jiné nemocnice",
      hospital_1 = "Odkázat pacienta do jiné nemocnice",
    },
  },
  load_game_window = {
    load_game_number = "Načíst hru číslo %d",
    load_game = "Načíst hru %s",
    load_autosave = "Načíst poslední automaticky uloženou hru",
  },
  statement = {
    close = "Zavřít obrazovku Bankovních výpisů",
  },
  graphs = {
    scale = "Měřítko grafu",
    reputation = "Zobrazit reputaci",
    cures = "Zobrazit počet vyléčených",
    close = "Zavřít Grafy",
    wages = "Zobrazit výplaty",
    deaths = "Zobrazit počet úmrtí",
    balance = "Zobrazit stav účtu",
    money_in = "Zobrazit příjmy",
    money_out = "Zobrazit výdaje",
    visitors = "Zobrazit počet návštěvníků",
  },
  totd_window = {
    previous = "Zobrazit předchozí radu",
    next = "Zobrazit další radu",
  },
  fax = {
    close = "Zatím na fax nijak nereagovat",
  },
  save_game_window = {
    save_game = "Přepsat uloženou hru %s",
    new_save_game = "Zadejte název pro svou nově uloženou hru",
  },
  hotkey_window = {
    button_recallPosKeys = "Nastavit klávesové zkratky pro pohyb kamery",
    button_defaults = "Resetovat všechny klávesové zkratky na výchozí",
    button_back_02 = "Vrátit se k nastavení hlavních klávesových zkratek. Všechny změny zde provedené lze uložit v hlavní nabídce",
    button_accept = "Potvrdit a uložit nastavení klávesových zkratek",
    button_cancel = "Vrátit se do nastavení bez ukládání změn",
    caption_panels = "Nastavit klávesové zkratky pro zobrazení panelů (Výzkum, Mapa města, Pravidla atd.)",
    button_gameSpeedKeys = "Nastavit klávesové zkratky pro ovládání rychlosti hry",
    panel_globalKeys = "Nastavit klávesové zkratky použitelné v celém programu",
    panel_scrollKeys = "Nastavit klávesové zkratky pro pohyb kamery ve hře",
    panel_generalInGameKeys = "Nastavit klávesové zkratky použitelné během hry",
    panel_zoomKeys = "Nastavit klávesové zkratky pro přiblížení a oddálení",
    panel_toggleKeys = "Nastavit klávesové zkratky pro vypnutí/zapnutí věcí",
    panel_debugKeys = "Nastavit klávesové zkratky pro ladění (debugging)",
  },
  pay_rise_window = {
    accept = "Splnit požadavky zaměstnance",
    decline = "Zaměstnance raději propustit",
  },
  jukebox = {
    close = "Zavřít jukebox",
    fast_forward = "Další",
    rewind = "Předcházející",
    current_title = "Jukebox",
    play = "Hrát",
    stop = "Zastavit",
    loop = "Přehrávat ve smyčce",
  },
  handyman_window = {
    happiness = "Spokojenost",
    salary = "Měsíční plat",
    prio_machines = "Zvýšit Údržbářovu prioritu opravy strojů",
    tiredness = "Únava",
    sack = "Propustit",
    close = "Zavřít",
    name = "Jméno zaměstnance",
    pick_up = "Přemístit",
    prio_litter = "Zvýšit Údržbářovu prioritu zametání odpadků",
    center_view = "Levým kliknutím se přiblížíte na zaměstnance, pravým kliknutím mezi zaměstnanci přepínáte",
    prio_plants = "Zvýšit Údržbářovu prioritu zalévání rostlin",
    face = "Fotografie - klikněte pro otevření obrazovky Správy zaměstnanců",
    ability = "Schopnosti",
    parcel_select = "Parcela, kde Údržbář vykonává práci"
  },
  watch = {
    hospital_opening = "Období výstavby: toto je zbývající čas do otevření vaší nemocnice veřejnosti. Kliknutím na zelené tlačítko ji otevřete veřejnosti okamžitě.",
    epidemic = "Epidemie: čas zbývající pro vyřešení epidemie. Když tento čas vyprší NEBO některý nakažený pacient odejde z Vaší nemocnice, navštíví vás Hygienický Inspektor. Tlačítko vypíná a zapíná režim očkování. Klikněte na pacienta, aby ho Sestra naočkovala.",
    emergency = "Pohotovost: zbývající čas na vyléčení všech pacientů pohotovosti.",
  },
  policy = {
    close = "Zavřít obrazovku Pravidel",
    staff_leave = "Klikněte zde, aby zaměstnanci, kteří nemají nic na práci, pomohli kolegům, kteří to potřebují",
    staff_stay = "Klikněte zde, aby zaměstnanci zůstali tam, kam jste je umístili, i když nic nedělají",
    staff_rest = "Jak moc musí být zaměstnanci unavení, než si mohou jít odpočinout",
    diag_termination = "Diagnóza pacienta bude pokračovat, dokud si nebudou Doktoři tak jistí správnou léčbou, jako je procento UKONČIT DIAGNÓZU, nebo dokud nebudou vyzkoušeny všechny diagnostické nástroje",
    diag_procedure = "Pokud je jistota Doktorovy diagnózy nižší než POSLAT DOMŮ, pacient bude poslán domů. Pokud je diagnóza jistější než ZAČÍT LÉČBU, pacient bude poslán na příslušnou léčbu",
  },
  research_policy = {
    research_progress = "Vývoj směrem k dalšímu objevu v této kategorii: %1%/%2%",
    no_research = "V této kategorii nyní žádný výzkum neprobíhá",
  },
  status = {
    happiness = "Celková spokojenost lidí ve vaší nemocnici",
    thirst = "Spokojenost lidí s dostupností nápojů ve vaší nemocnici",
    reputation = "Vaše Reputace musí být alespoň %d. Nyní je %d",
    population = "Potřebujete, aby %d%% zdejší populace chodilo do vaší nemocnice",
    population_chart = "Graf zobrazující, jaká část zdejší populace navštěvuje kterou nemocnici",
    num_cured = "Musíte vyléčit alespoň %d lidí. Dosud jste vyléčili %d",
    close = "Zavřít obrazovku Postupu v úrovni",
    balance = "Na vašem bankovním účtu musí být alespoň %d. Nyní máte %d",
    win_progress_other = "Zobrazit postup %s k výhře",
    value = "Vaše nemocnice musí mít hodnotu alespoň %d$. Nyní má %d$",
    win_progress_own = "Zobrazit postup vaší nemocnice k výhře",
    warmth = "Spokojenost lidí s teplotou ve vaší nemocnici",
    percentage_killed = "Nesmíte zabít více než %d%% vašich návštěvníků. Dosud jste zabili %d%% z nich",
    percentage_cured = "Potřebujete vyléčit alespoň %d%% návštěvníků vaší nemocnice. Nyní léčíte průměrně %d%%",
    over = {
      staff_happiness = "Průměrná spokojenost vašich zaměstnanců by měla být přes %d%. Nyní je %d%",
      patient_happiness = "Průměrná spokojenost vašich pacientů by měla být přes %d%. Nyní je %d%",
    },
    under = {
      staff_happiness = "Průměrná spokojenost vašich zaměstnanců by neměla být nižší než %d%. Nyní je %d%",
      patient_happiness = "Průměrná spokojenost vašich pacientů by neměla být nižší než %d%. Nyní je %d%",
    },
  },
  patient_window = {
    happiness = "Spokojenost",
    thirst = "Žízeň",
    queue = "Zobrazit frontu místnosti, kde pacient čeká",
    abort_diagnosis = "Poslat osobu na léčbu hned místo čekání na dokončení diagnostiky",
    close = "Zavřít",
    casebook = "Zobrazit podrobnosti o nemoci této osoby",
    warmth = "Spokojenost s teplotou v nemocnici této osoby",
    graph = "Klikněte pro přepínání mezi grafem zdraví osoby a historií vyšetření",
    send_home = "Vykázat pacienta z nemocnice",
    center_view = "Levým kliknutím se přiblížíte na pacienta, pravým kliknutím mezi pacienty přepínáte",
  },
  message = {
    button_dismiss = "Levým kliknutím si zprávu přečtete, pravým kliknutím ji zahodíte",
    button = "Levým kliknutím zprávu otevřete",
  },
  build_room_window = {
    room_classes = {
      treatment = "Vybrat místnosti Léčby",
      clinic = "Vybrat místnosti Kliniky",
      facilities = "Vybrat místnosti Zázemí (Toalety, Místnost pro zam. atd.)",
      diagnosis = "Vybrat místnosti Diagnostiky",
    },
    close = "Zavřít",
    cost = "Cena vybrané místnosti",
  },
  rooms = {
    dna_fixer = "Doktor používá Genex 2000 pro léčbu pacientů s Mimozemskou DNA",
    gps_office = "Pacienti obdrží úvodní konzultaci a první výsledky v Kanceláři Praktického Lékaře",
    toilets = "Postavte Toalety, abyste zabránili Pacientům dělat ve vaší nemocnici bordel!",
    general_diag = "Doktor používá Vyšetřovnu pro základní vyšetření pacientů. Levné a často velmi účinné",
    hair_restoration = "Doktor používá Sázeč Vlasů pro léčbu Plešatosti",
    scanner = "Doktor používá Skener k diagnóze Pacientových vnitřností",
    research_room = "Doktoři s kvalifikací Výzkumníka můžou objevit nové léky a stroje ve Výzkumné Laboratoři",
    cardiogram = "Doktor používá Kardiogram k vyšetření srdce Pacientů",
    ward = "Lůžkové Oddělení je užitečné jak pro vyšetření, tak i pro léčbu. Pacienti jsou posláni na pozorování a také pro zotavení se z operace na Lůžkové Oddělení se Sestrou",
    psychiatry = "Psychiatrie léčí psychicky nemocné pacienty a pomáhá vylučovat psychiatrická onemocnění u všech ostatních, ale vyžaduje Doktora s kvalifikací Psychiatra",
    staffroom = "Doktoři a Sestry si v Místnosti pro zaměstnance odpočinou a nebudou tak unaveni",
    electrolysis = "Doktor používá Oddělení Elektrolýzy k léčbě Chlupatidy",
    jelly_vat = "Doktor používá Kliniku Slizu k léčbě Slizitidy",
    x_ray = "Doktor používá Rentgen k vyšetření kostí Pacientů",
    inflation = "Doktor používá Hustírnu k léčbě Pacientů s Nafouknutými Hlavami",
    ultrascan = "Doktor používá Ultraskener k důkladnému vyšetření Pacientů",
    blood_machine = "Doktor používá Hemogram k vyšetření krve Pacientů",
    tongue_clinic = "Doktor používá ORL k léčbě Ochablého Jazyka",
    fracture_clinic = "Sestra používá Ortopedii pro léčbu Zlomených Kostí",
    training_room = "Učebna s Primářem může být použita k výuce jiných Rezidentů a Doktorů",
    decontamination = "Doktor používá Oddělení Dekontaminace k léčbě Ozáření",
    pharmacy = "Sestra v Lékárně podává léky k léčbě pacientů",
    operating_theatre = "Operační Sál umožňuje operace, potřebuje však dva Doktory s kvalifikací Chirurgů",
  },
  bank_manager = {
    interest_payment = "Měsíční splátka úroků",
    borrow_5000 = "Půjčit si 5000$ od banky",
    current_loan = "Současná výše půjček",
    repay_5000 = "Splatit 5000$ bance",
    hospital_value = "Současná hodnota vaší nemocnice",
    show_graph = "Zobrazit graf očekávaných plateb od %s",
    insurance_owed = "Množství peněz, které vám dluží %s",
    graph = "Graf očekávaných plateb od %s",
    inflation_rate = "Roční míra inflace",
    graph_return = "Vrátit se k předchozímu zobrazení",
    interest_rate = "Roční úroková míra",
    close = "Zavřít obrazovku Správce banky",
    balance = "Stav vašeho účtu",
  },
  window_general = {
    cancel = "Zrušit",
    confirm = "Potvrdit",
  },
  research = {
    cure_dec = "Snížit prioritu výzkumu Léčebných oddělení",
    drugs_inc = "Zvýšit prioritu výzkumu Léků",
    diagnosis_dec = "Snížit prioritu výzkumu Diagnostiky",
    improvements_inc = "Zvýšit prioritu výzkumu Vylepšení",
    drugs_dec = "Snížit prioritu výzkumu Léků",
    diagnosis_inc = "Zvýšit prioritu výzkumu Diagnostiky",
    close = "Zavřít obrazovku Výzkumu",
    specialisation_inc = "Zvýšit prioritu výzkumu Specializací",
    improvements_dec = "Snížit prioritu výzkumu Vylepšení",
    cure_inc = "Zvýšit prioritu výzkumu Léčebných oddělení",
    specialisation_dec = "Snížit prioritu výzkumu Specializací",
    allocated_amount = "Množství přiděleného rozpočtu",
  },
  lua_console = {
    close = "Zavřít konzoli",
    textbox = "Zde zadejte Lua kód, který chcete spustit",
    execute_code = "Spustit kód, který jste zadali",
  },
  place_objects_window = {
    pick_up = "Přemístit objekt",
    cancel = "Změnit rozložení dveří a oken",
    buy_sell = "Koupit/prodat objekty",
    confirm = "Potvrdit",
  },
  staff_list = {
    happiness = "Ukazuje spokojenost zaměstnanců",
    researcher_train = "Absolvoval %d%% školení na Výzkumníka",
    ability_2 = "Schopnost zaměstnance",
    surgeon_train = "Absolvoval %d%% školení na Chirurga",
    tiredness = "Ukazuje únavu zaměstnanců",
    psychiatrist = "Kvalifikovaný Psychiatr",
    sack = "Propustit zaměstnance",
    next_person = "Zobrazit další stránku",
    researcher = "Kvalifikovaný Výzkumník",
    handymen = "Zobrazit seznam Údržbářů zaměstnaných v této nemocnici",
    surgeon = "Kvalifikovaný Chirurg",
    ability = "Ukazuje schopnost zaměstnanců",
    salary = "Současný plat zaměstnance",
    skills = "Kvalifikace",
    happiness_2 = "Spokojenost Zaměstnance",
    prev_person = "Zobrazit předchozí stránku",
    tiredness_2 = "Únava Zaměstnance",
    nurses = "Zobrazit seznam Sester zaměstnaných v této nemocnici",
    doctors = "Zobrazit seznam Doktorů zaměstnaných v této nemocnici",
    close = "Zavřít Správu zaměstnanců",
    bonus = "Zaplatit zaměstnanci prémii ve výši 10% platu",
    pay_rise = "Zvýšit trvale plat zaměstnance o 10%",
    doctor_seniority = "Zkušenost Doktora",
    detail = "Důraz na Detail",
    view_staff = "Zobrazit profil zaměstnance",
    psychiatrist_train = "Absolvoval %d%% školení na Psychiatra",
    receptionists = "Zobrazit seznam Recepčních zaměstnaných v této nemocnici",
  },
  objects = {
    dna_fixer = "23 OB_DNA_FIXER",
    op_sink1 = "33 OB_OP_SINK_1",
    litter_bomb = "Odpadková bomba: zahltí nepořádkem nemocnice konkurenta",
    auto_autopsy = "Auto-Pitvač: velmi efektivní i kontroverzní pomoc při výzkumu",
    door = "Dveře: lidé je často zavírají a otevírají",
    projector = "37 OB_PROJECTOR",
    radiation_shield = "28 OB_RAD_SHIELD",
    entrance_left = "58 OB_ENT_LDOOR",
    operating_table = "30 OB_OP_TABLE",
    bed2 = "nepoužito",
    cabinet = "Kartotéka: obsahuje složky pacientů, poznámky a dokumenty výzkumu",
    console = "15 OB_SCANNER_CONSOLE",
    bed = "Postel: hodně nemocní lidé na nich leží",
    couch = "18 OB_COUCH",
    drinks_machine = "Automat na Nápoje: zabraňuje žízni pacientů a poskytuje výdělek",
    shower = "54 OB_DECON_SHOWER",
    electrolyser = "46 OB_ELECTRO",
    table2 = "12 OB_BTABLE",
    radiator = "Radiátor: poskytuje teplo ve vaší nemocnici",
    chair = "Židle: pacienti na nich sedí a povídají o svých nemocech",
    jelly_moulder = "47 OB_JELLY_VAT",
    computer = "Počítač: klíčová součást rychlého výzkumu",
    ultrascanner = "22 OB_ULTRASCAN",
    bin = "Koš: pacienti sem házejí své odpadky",
    surgeon_screen = "35 OB_SURGEON_SCREEN",
    slicer = "26 OB_SLICER",
    bed3 = "nepoužito",
    x_ray = "27 OB_XRAY",
    video_game = "Videohra: nechte vaše zaměstnance odpočinout si u Petrisu",
    atom_analyser = "Analyzátor atomů: umístěn ve výzkumné laboratoři, tento stroj zrychlí celý výzkumný proces",
    inflator = "Hustilka: léčí lidi s Nafouknutou Hlavou",
    toilet = "Záchod: pacienti to, eh, používají na vy víte co",
    x_ray_viewer = "29 OB_XRAY_VIEWER",
    cast_remover = "24 OB_CAST_REMOVE",
    entrance_right = "59 OB_ENT_RDOOR",
    litter = "Odpadek: pohozen na zem, protože pacient nenalezl koš, do kterého by ho mohl hodit",
    cardio = "13 OB_CARDIO",
    plant = "Rostlina: udržuje pacienty spokojené a čistí vzduch",
    pool_table = "Kulečníkový stůl: zaměstnanci mohou předstírat, že umí hrát kulečník",
    tv = "TV: zajistěte, aby zaměstnanci nezmeškali jejich oblíbené telenovely",
    sofa = "Pohovka: zaměstnanci odpočívající v Místnosti pro zaměstnance budou tiše sedět na pohovce, ledaže by existoval lepší způsob, jak si odpočinout",
    lamp = "Lampa: září z ní světlo a tím umožňuje zaměstnanci vidět",
    fire_extinguisher = "Hasicí přístroj: zmenšuje nebezpečí selhávajících strojů",
    bench = "Sedačka: poskytuje sezení pro jednoho pacienta, dělá čekání pohodlnější",
    scanner = "14 OB_SCANNER",
    op_sink2 = "34 OB_OP_SINK_2",
    toilet_sink = "Umyvadlo: vaši pacienti uvědomělejší v hygieně si můžou v tomto umýt své zašpiněné ruce. Pokud není dostatek umyvadel, pacienti budou nespokojeni",
    hair_restorer = "25 OB_HAIR_RESTORER",
    desk = "Stůl: důležitý pro Doktora, aby si na něj mohl dát PC",
    swing_door2 = "53 OB_DOUBLE_DOOR2",
    lecture_chair = "Přednášková židle: vaši školící se Doktoři zde sedí a píšou si poznámky, nudí se a jen tak si čmárají. Čím více židlí umístíte, tím více Doktorů můžete školit",
    pharmacy_cabinet = "Lékárna: zde jsou uchovávány různé vodičky a prášky",
    screen = "16 OB_SCREEN",
    table1 = "Stůl (ODSTRANĚNO): obsahuje kolekci časopisů, aby udržoval čekající pacienty spokojené",
    gates_of_hell = "48 OB_HELL",
    blood_machine = "42 OB_BLOOD_MC",
    comfortable_chair = "61 OB_COMFY_CHAIR",
    bookcase = "Knihovna: skládka nikdy neotevřených knih, díky kterým Doktoři vypadají chytřeji",
    reception_desk = "Recepce: vyžaduje Recepční, která posílá pacienty do správných dveří",
    crash_trolley = "20 OB_CRASH",
    swing_door1 = "52 OB_DOUBLE_DOOR1",
    skeleton = "Kostlivec: používán ke cvičebním účelům a na dušičky jako dekorace",
    rathole = "Byteček krysí rodinky, které se zalíbila vaše špinavoučká nemocnice",
  },
  custom_campaign_window = {
    choose_campaign = "Zvolte kampaň pro zobrazení informací o ní",
    start_selected_campaign = "Načíst první úroveň kampaně",
    duplicates_warning = "Podívejte se do konzole pro specifické chyby",
  },
  save_map_window = {
    map = "Přepsat mapu %s",
    new_map = "Zadejte název nové uložené mapy",
  },
}
place_objects_window = {
  drag_blueprint = "Táhnutím myší za okraje upravte návrh, dokud nebudete spokojeni s rozměry místnosti",
  place_objects = "Nyní umístěte všechny objekty do místnosti (pravým tlačítkem je můžete otočit)",
  place_objects_in_corridor = "Umístěte objekty na chodbě",
  place_door = "Umístěte dveře",
  pick_up_object = "Klikněte na objekt pro zvednutí a přesunutí",
  confirm_or_buy_objects = "Můžete stavbu místnosti potvrdit, nebo dokoupit či přesunout objekty",
  place_windows = "Umístěte okna pokud chcete, pak klikněte na potvrdit",
}
transactions = {
  cure = "Léčba",
  eoy_bonus_penalty = "Bonus/Penalizace za roční ohodnocení",
  wages = "Platy",
  machine_replacement = "Pořízení nového stroje",
  cheat = "Peníze získané cheaty",
  bank_loan = "Půjčka od banky",
  build_room = "Postavení místnosti",
  research = "Náklady na výzkum",
  general_bonus = "Obecný bonus",
  heating = "Náklady na vytápění",
  buy_object = "Nákup objektu",
  cure_colon = "Léčba:",
  emergency_bonus = "Bonus za pohotovost",
  epidemy_coverup_fine = "Pokuta za nenahlášení epidemie",
  research_bonus = "Bonus za výzkum",
  buy_land = "Nákup nového pozemku",
  final_treat_colon = "Konečná léčba:",
  drug_cost = "Cena léku",
  personal_bonus = "Vyplacení osobní prémie",
  severance = "Odškodné",
  jukebox = "Příjmy: Jukebox",
  drinks = "Příjmy: Automaty na nápoje",
  vaccination = "Očkování",
  insurance_colon = "Pojištění:",
  epidemy_fine = "Pokuta za vznik epidemie",
  deposit = "Záloha za léčbu",
  compensation = "Odškodné vlády",
  loan_interest = "Úrok z půjčky",
  sell_object = "Prodej objektu",
  vip_award = "Peněžní odměna od VIP",
  treat_colon = "Léčba:",
  loan_repayment = "Splacení půjčky",
  eoy_trophy_bonus = "Bonus za Ocenění na konci roku",
  advance_colon = "Pokrok:",
  hire_staff = "Najmutí zaměstnance",
  overdraft = "Úrok z přečerpání účtu",
  remove_room = "Odklizení rozbité místnosti",
}
machine_menu = {
  percentage = "%d%",
  ratio = "Poměr",
  machine = "Stroj",
  remaining_strength = "Zbývá",
  close = "Zavřít",
  total_strength = "Celk. výdrž",
  status = "Stav",
}
diseases = {
  jellyitis = {
    cure = "Léčba - Pacient je šetrně vhozen do Formy na Sliz ve speciální místnosti.",
    cause = "Příčina - Dieta využívající k hubnutí želatinu.",
    name = "Slizitida",
    symptoms = "Příznaky - Nadměrný třes, časté padání a podivná konzistence.",
  },
  hairyitis = {
    cure = "Léčba - Elektrolytický stroj odstraní chloupky a uzavře póry.",
    cause = "Příčina - Dlouhodobé vystavení úplňku.",
    name = "Chlupatida",
    symptoms = "Příznaky - Pacient má výrazně vyvinutý čich.",
  },
  golf_stones = {
    cure = "Léčba - Kameny musí odstranit dvojice šikovných Chirurgů během operace.",
    cause = "Příčina - Časté pacientovo pojídání tučných jídel z vozovky.",
    name = "Žulové Kameny",
    symptoms = "Symptomy - Delirium a zvýšený stud.",
  },
  discrete_itching = {
    cure = "Léčba - Pacient vypije lékárnický lepkavý sirup k zabránění svědění kůže.",
    cause = "Příčina - Malý hmyz s ostrými zoubky.",
    name = "Extrémní Svědění",
    symptoms = "Příznaky - Škrábání pacienta na místě nepatrných červených skvrnek.",
  },
  serious_radiation = {
    cure = "Léčba - Pacient musí být umístěn do Dekontaminační Sprchy a řádně vykartáčován.",
    cause = "Příčina - Záměna vzorku plutonia za žvýkačku.",
    name = "Vážné Osvícení",
    symptoms = "Příznaky - Pacienti s touto nemocí se cítí velmi, velmi mizerně.",
  },
  broken_wind = {
    cure = "Léčba - Pacientovi je podán lék s výraznou vůní fialek.",
    cause = "Příčina - Cvičení na hrazdě po dojezení hrachové kaše.",
    name = "Odražené Větry",
    symptoms = "Příznaky - Kolíčky na nosech osob stojících za pacientem.",
  },
  ruptured_nodules = {
    cure = "Léčba - Dva kvalifikovaní Chirurgové musí uzlinky odstranit použitím pevných rukou.",
    cause = "Příčina - Bungee jumping za studeného počasí.",
    name = "Roztržené Uzlinky",
    symptoms = "Příznaky - Neschopnost si pohodlně sednout.",
  },
  invisibility = {
    cure = "Léčba - Barevný inkoust vypitý v Lékárně brzy pacienta obarví do plné pozorovatelnosti.",
    cause = "Příčina - Kousnutí radioaktivním (a neviditelným) mravencem.",
    name = "Neviditelnost",
    symptoms = "Příznaky - Pacienti nijak netrpí. Ba naopak, někteří zneužívají této nemoci k provádění kanadských žertíků na své známé.",
  },
  infectious_laughter = {
    cure = "Léčba - Kvalifikovaný Psychiatr musí pacientovi připomenout závažnost jeho nemoci.",
    cause = "Příčina - Časté sledování klasických komedií.",
    name = "Nakažlivý Smích",
    symptoms = "Příznaky - Bezmocné potlačování smíchu a opakování starých vtipů.",
  },
  diag_blood_machine = {
    name = "Diag Hemogram",
  },
  general_practice = {
    name = "Diag Prakt. Lékař",
  },
  fractured_bones = {
    cure = "Léčba - Pacient je mumifikován v sádře. Následně je třeba přebytečnou sádru odřezat na míru pacienta.",
    cause = "Příčina - Pád z výšky ega na výšku IQ pacienta.",
    name = "Zlomené Kosti",
    symptoms = "Příznaky - Hlasité křupnutí a nezvyklé tvary končetin.",
  },
  corrugated_ankles = {
    cure = "Léčba - Křeč způsobená lehce jedovatou směsí bylin navrátí kotníky do původní podoby.",
    cause = "Příčina - Přejíždění zpomalovacích prahů v plné rychlosti.",
    name = "Zvlněné Kotníky",
    symptoms = "Příznaky - Pacientovi nepadnou jeho oblíbené boty.",
  },
  diag_psych = {
    name = "Diag Psychiatr",
  },
  sweaty_palms = {
    cure = "Léčba - Psychiatr musí pacientovi jeho výmysly doslova vymluvit.",
    cause = "Příčina - Strach z pracovních pohovorů.",
    name = "Zpocené Dlaně",
    symptoms = "Příznaky - Potřást si rukou s pacientem je jako potřást si s čerstvě nacucanou houbou.",
  },
  diag_x_ray = {
    name = "Diag Rentgen",
  },
  diag_ward = {
    name = "Diag Lůžkové Oddělení",
  },
  slack_tongue = {
    cure = "Léčba - Jazyk je umístěn do Sekáčku a je rychle, účinně a bolestně odstraněn.",
    cause = "Příčina - Věčné diskutování o televizních seriálech.",
    name = "Ochablý Jazyk",
    symptoms = "Příznaky - Jazyk se natáhne do pětinásobku své původní délky.",
  },
  sleeping_illness = {
    cure = "Léčba - Vypití velmi silné kávy.",
    cause = "Příčina - Hyperaktivní spánková žláza pár centimetrů nad ústy.",
    name = "Spavá Nemoc",
    symptoms = "Příznaky - Nepřekonatelná touha se všude vyspat.",
  },
  uncommon_cold = {
    cure = "Léčba - Štamprle přísně tajného, přesně připraveného a drahého extraktu ze švestek.",
    cause = "Příčina - Kašlající prcek od souseda.",
    name = "Silná Rýmička",
    symptoms = "Příznaky - Kýchání, bílý jazyk a velký červený nos.",
  },
  transparency = {
    cure = "Léčba - Drahý lék vyrobený z vychlazené obarvené vody tuto nemoc vyléčí.",
    cause = "Příčina - Lízání jogurtu z víčka.",
    name = "Průhlednost",
    symptoms = "Příznaky - Svaly pacienta fungují jako dokonalé sklo.",
  },
  diag_cardiogram = {
    name = "Diag Kardiogram",
  },
  diag_general_diag = {
    name = "Diag Vyšetřovna",
  },
  spare_ribs = {
    cure = "Léčba - Žebra musí být vyňata dvěma Chirurgy a předána pacientovi v igelitovém sáčku.",
    cause = "Příčina - Hltání pilulek bez zapíjení.",
    name = "Přebytečná Žebra",
    symptoms = "Příznaky - Pacient si připadá, jako by byl vyztužen.",
  },
  the_squits = {
    cure = "Léčba - Lepkavá směs vláknitých lékárenských chemikálií zalepí neklidný zažívací trakt.",
    cause = "Příčina - Jezení pizzy nalezené za sporákem.",
    name = "Hnačka",
    symptoms = "Příznaky - Ehm... Tohle jistě znáte.",
  },
  broken_heart = {
    cure = "Léčba - Dva Chirurgové otevřou hrudník a, ani nedutaje, něžně srdce slepí izolepou.",
    cause = "Příčina - Někdo bohatší, mladší a štíhlejší než pacient.",
    name = "Zlomené Srdce",
    symptoms = "Příznaky - Neustávající pláč a ruce plné fotek z dovolené s drahou polovičkou.",
  },
  baldness = {
    cure = "Léčba - Umělé vlasy z neprodejných paruk jsou bez anestezie nasázeny zpátky do pacientovy hlavy.",
    cause = "Příčina - Lhaní a vymýšlení si příběhů pro zvýšení popularity.",
    name = "Plešatost",
    symptoms = "Příznaky - Povrch hlavy připomínající zrcadlo.",
  },
  bloaty_head = {
    cure = "Léčba - Nafouknutá hlava se napřed propíchne, velmi opatrně a přesně od oka, pak je nafouknuta na správný tlak s použitím chytré mašinky.",
    cause = "Příčina - Čichání sýra a pití nefiltrované dešťové vody.",
    name = "Nafouknutá Hlava",
    symptoms = "Příznaky - Pacient se cítí velmi nekomfortně.",
  },
  gut_rot = {
    cure = "Léčba - Pacientovi je podán výběr rozpuštěných chemikálií, které pokryjí stěnu žaludku.",
    cause = "Příčina - Sousedova domácí borovička, co nemocné uzdravuje.",
    name = "Shnilé Vnitřnosti",
    symptoms = "Příznaky - Žádný kašel, ale také žádná pokrývka stěny žaludku.",
  },
  iron_lungs = {
    cure = "Léčba - Dva Chirurgové na Operačním Sále operací odstraní plíce pevné jako sádra.",
    cause = "Příčina - Čerstvý městský smog smíchaný s drobky kebabu.",
    name = "Železné Plíce",
    symptoms = "Příznaky - Schopnost vdechovat oheň a hlasitě křičet pod vodou.",
  },
  chronic_nosehair = {
    cure = "Léčba - Pacientovi je v lékárně podán lék stejné kvality jako pro všechny ostatní.",
    cause = "Příčina - Pohrdavé čichání k chudším lidem v okolí.",
    name = "Chronické Chlupy v Nose",
    symptoms = "Příznaky - Knír z chlupů z nosu, ve kterých by si i čáp mohl udělat hnízdo.",
  },
  kidney_beans = {
    cure = "Léčba - Dva Chirurgové musí fazole pinzetou odstranit, aniž by se dotkli okrajů ledviny.",
    cause = "Příčina - Chroupání kostek ledu v nápojích.",
    name = "Ledvinové Fazole",
    symptoms = "Příznaky - Bolest a časté výlety na záchod.",
  },
  fake_blood = {
    cure = "Léčba - Uklidnění Psychiatrem je jediný způsob, jak tuto poruchu řešit.",
    cause = "Příčina - Pacient je častou obětí kanadských žertíků.",
    name = "Falešná Krev",
    symptoms = "Příznaky - Pacientovi v těle koluje červená kapalina, která se při styku s oblečením vypařuje.",
  },
  heaped_piles = {
    cure = "Léčba - Příjemný, přesto účinný kyselinný nápoj pročistí pacienta důkladně zevnitř.",
    cause = "Příčina - Sezení na chladných, kamenných schodech.",
    name = "Nahromadění Zlatých Žil",
    symptoms = "Příznaky - Pacient má pocit, jako by seděl na hromádce zlaťáčků.",
  },
  gastric_ejections = {
    cure = "Léčba - Vypití speciálního lepidla zabrání čemukoliv opustit pacientovy vnitřnosti.",
    cause = "Příčina - Kořeněné mexické nebo indické jídlo.",
    name = "Žaludeční Výstřelky",
    symptoms = "Příznaky - Pacientův oběd se vrací místy, kudy vcházel, ve zcela náhodných intervalech.",
  },
  diag_ultrascan = {
    name = "Diag Ultraskener",
  },
  alien_dna = {
    cure = "Léčba - DNA je mechanicky odstraněna, vyčištěna od mimozemských částic a rychle navrácena na své místo.",
    cause = "Příčina - Skupinka chuligánů se zkumavkou mimozemské krve.",
    name = "Mimozemská DNA",
    symptoms = "Příznaky - Postupná proměna v mimozemšťana a touha zničit lidskou civilizaci.",
  },
  king_complex = {
    cure = "Léčba - Psychiatr vysvětlí pacientovi, jak neskutečně směšně vypadá.",
    cause = "Příčina - Králův duch vstoupí do podvědomí pacienta, čímž kompletně ovládne pacientovu mysl.",
    name = "Králův Komplex",
    symptoms = "Příznaky - Nošení barevné semišové obuvi a nadměrné jezení cheeseburgerů.",
  },
  autopsy = {
    name = "Pitva",
  },
  unexpected_swelling = {
    cure = "Léčba - Otok může být zmenšen vpichem akupunkturních jehel, což vyžaduje operaci a dva Chirurgy.",
    cause = "Příčina - Něco nečekaného.",
    name = "Nečekaný Otok",
    symptoms = "Příznak - Otok.",
  },
  third_degree_sideburns = {
    cure = "Léčba - Proškolený Psycholog musí, za použití nejmodernějších technik, přesvědčit pacienta, že jeho účes nestojí za nic.",
    cause = "Příčina - Melancholická touha po návratu 70. let",
    name = "Afrofie",
    symptoms = "Příznaky - Trvalá, zvonáče, platformy a třpytkový make-up.",
  },
  pregnancy = {
    cure = "Léčba - Dítě je odstraněno na Operačním Sále, umyto a představeno pacientovi.",
    cause = "Příčina - Alespoň jeden muž.",
    name = "Těhotenství",
    symptoms = "Příznaky - Neustávající touha jíst a nepřehlédnutelné pivní panděro.",
  },
  diag_scanner = {
    name = "Diag Skener",
  },
  tv_personalities = {
    cure = "Léčba - Vyškolený Psychiatr musí přesvědčit pacienta, aby prodal svoji TV a koupil si rádio.",
    cause = "Příčina - Každodenní sledování televize.",
    name = "TV Osobnost",
    symptoms = "Příznaky - Postiženému se zdá, že by mohl být Klukem v akci.",
  },
}
pay_rise = {
  poached = "%s mi nabídl %d. Jestliže mi nebudete platit stejně, tak jdu pryč.",
  regular = {
    [1] = "Jsem na pokraji sil. Potřebuji si hodně odpočinout, navíc chci zvýšit plat o %d, pokud nechcete, aby se mé místo uvolnilo někomu, komu taková almužnička bude stačit.",
    [2] = "Naprosto mě semlela únava. Potřebuji si odpočinout a zvýšit plat o %d, tedy celkově chci měsíčně %d. Udělejte to hned, Vy despoto.",
    [3] = "No tak. Dřu tady jako kůň. Přidejte mi měsíčně %d a já zůstanu ve Vaší nemocnici.",
    [4] = "Už dlouho se cítím nešťastně. Požaduji zvýšení platu o %d, tím se dostaneme na %d měsíčně. Jinak odcházím.",
    [5] = "Mí rodiče mi říkali, že nemocniční personál má dobré platy. Takže mi zvyšte ten můj o %d, jinak začnu produkovat počítačové hry.",
    [6] = "Opravdu se zlobím. Máte mi platit férovou mzdu. Myslím si, že zvýšení o %d by mohlo zatím stačit.",
  },
  definite_quit = "Tady už mě neudrží ani zlaté hodinky s vodotryskem. Mám tohoto místa plné zuby.",
}
menu_list_window = {
  back = "Zpět",
  save_date = "Uloženo",
  name = "Název",
  ok = "OK",
}
misc = {
  low_res = "Nízké rozli.",
  send_message = "Poslat zprávu hráči %d",
  send_message_all = "Poslat zprávu všem hráčům",
  done = "Vše hotovo",
  pause = "Pozastavit",
  no_heliport = "Buď ještě nebyly objeveny žádné nemoci, nebo na této mapě není heliport.",
  cant_treat_emergency = "Vaše nemocnice nemůže řešit tuto pohotovost, protože tuto nemoc ještě neznáte.",
  save_success = "Hra úspěšně uložena",
  not_yet_implemented = "(není ještě zprovozněno)",
  force = "Donutit",
  mouse = "Myš",
  grade_adverb = {
    extremely = "extrémně",
    moderately = "středně",
    mildly = "mírně",
  },
  balance = "Stav účtu:",
  hospital_open = "Nemocnice otevřena veřejnosti",
  out_of_sync = "Hra není synchronizována",
  save_failed = "CHYBA: Hru se nepovedlo uložit",
  load_failed = "CHYBA: Uloženou hru nelze načíst",
  epidemics_off = "Epidemie jsou vypnuty. Žádné další epidemie nevzniknou",
  earthquakes_off = "Zemětřesení jsou vypnuta",
  earthquakes_on = "Zemětřesení jsou opět zapnuta",
  epidemics_on = "Epidemie jsou opět zapnuty",
  epidemic_no_icon_to_toggle = "Nebylo možné ukázat/schovat ikony nakažení - žádná probíhající neodhalená epidemie",
  epidemic_no_diseases = "Nelze vytvořit epidemii - zatím nebyla odhalena žádná nakažlivá choroba",
  epidemic_no_receptionist = "Nelze vytvořit epidemii - nemáte Recepci nebo Recepční",
  invulnerable_machines_off = "Stroje se opět budou opotřebovávat a porouchávat.",
  invulnerable_machines_on = "Stroje se neopotřebovávají ani neporouchávají.",
}
progress_report = {
  win_criteria = "KRITÉRIA VÍTĚZSTVÍ",
  more_drinks_machines = "Postavte více Automatů na nápoje. ",
  quite_unhappy = "Vaši lidé jsou trochu nešťastní. Co pár květin? ",
  too_cold = "Je tu příliš velká zima. Umístěte radiátory. ",
  header = "Hlášení o Postupu",
  free_build = "VOLNÉ STAVĚNÍ",
  too_hot = "Přehodnoťte vaši metodu vytápění. Je tu příliš horko. ",
  percentage_pop = "% populace",
  very_unhappy = "Vaši lidé jsou velmi nešťastní. ",
}
new_game_window = {
  easy = "Rezident (Jednoduché)",
  cancel = "Zpět",
  caption = "Kampaň",
  difficulty = "Obtížnost",
  option_off = "Vypnuto",
  option_on = "Zapnuto",
  tutorial = "První hra",
  hard = "Primář (Těžké)",
  medium = "Doktor (Střední)",
  start = "Zahájit",
  player_name = "Jméno hráče",
}
date_format = {
  daymonth = "%1% %2:months%",
}
research = {
  allocated_amount = "Přidělené množství",
  funds_allocation = "Přidělení financí",
  categories = {
    cure = "Nástroje pro léčbu",
    drugs = "Výzkum léků",
    improvements = "Vylepšení",
    diagnosis = "Diagnostické nástroje",
    specialisation = "Specializace",
  },
}
bank_manager = {
  current_loan = "Současná půjčka",
  balance = "Stav účtu",
  interest_payment = "Placený úrok",
  hospital_value = "Hodnota nemocnice",
  interest_rate = "Úroková míra",
  statistics_page = {
    balance = "Stav účtu",
    current_balance = "Aktuální stav účtu",
    date = "Datum",
    details = "Podrobnosti",
    money_out = "Výdaje",
    money_in = "Příjmy",
  },
  inflation_rate = "Míra inflace",
  insurance_owed = "Pohledávky pojišťoven",
}
casebook = {
  cure = "Léčba",
  treatment_charge = "Poplatek za zákrok",
  reputation = "Reputace",
  research = "Soustředit výzkum",
  sent_home = "Odmítnuto",
  deaths = "Úmrtí",
  earned_money = "Vyděláno peněz",
  cure_desc = {
    hire_surgeons = "Potřebujete zaměstnat Chirurgy",
    improve_cure = "Zlepšit léčbu",
    no_cure_known = "Žádná známá léčba",
    build_room = "Měli byste postavit %s",
    hire_nurses = "Měli byste zaměstnat Sestru",
    build_ward = "Potřebujete postavit Lůžkové Oddělení",
    hire_psychiatrists = "Musíte zaměstnat Psychiatra",
    cure_known = "Léčba",
    hire_doctors = "Potřebujete zaměstnat Doktora",
  },
  cured = "Uzdravení",
}
original_credits = {
  [1] = " ",
  [2] = " ",
  [3] = " ",
  [4] = " ",
  [5] = " ",
  [6] = " ",
  [7] = " ",
  [8] = " ",
  [9] = " ",
  [10] = " ",
  [11] = " ",
  [12] = ":Navrhl a vytvořil",
  [13] = ":Bullfrog Productions",
  [14] = " ",
  [15] = ":Pluto Development Team",
  [16] = ",",
  [17] = "Mark Webley",
  [18] = "Gary Carr",
  [19] = "Matt Chilton",
  [20] = "Matt Sullivan",
  [21] = "Jo Rider",
  [22] = "Rajan Tande",
  [23] = "Wayne Imlach",
  [24] = "Andy Bass",
  [25] = "Jon Rennie",
  [26] = "Adam Coglan",
  [27] = "Natalie White",
  [28] = " ",
  [29] = " ",
  [30] = " ",
  [31] = ":Programování",
  [32] = ",",
  [33] = "Mark Webley",
  [34] = "Matt Chilton",
  [35] = "Matt Sullivan",
  [36] = "Rajan Tande",
  [37] = " ",
  [38] = " ",
  [39] = " ",
  [40] = ":Grafika",
  [41] = ",",
  [42] = "Gary Carr",
  [43] = "Jo Rider",
  [44] = "Andy Bass",
  [45] = "Adam Coglan",
  [46] = " ",
  [47] = " ",
  [48] = " ",
  [49] = ":Dodatečné programování",
  [50] = ",",
  [51] = "Ben Deane",
  [52] = "Gary Morgan",
  [53] = "Jonty Barnes",
  [54] = " ",
  [55] = " ",
  [56] = " ",
  [57] = ":Dodatečná grafika",
  [58] = ",",
  [59] = "Eoin Rogan",
  [60] = "George Svarovsky",
  [61] = "Saurev Sarkar",
  [62] = "Jason Brown",
  [63] = "John Kershaw",
  [64] = "Dee Lee",
  [65] = " ",
  [66] = " ",
  [67] = " ",
  [68] = ":Úvodní video",
  [69] = ",",
  [70] = "Stuart Black",
  [71] = " ",
  [72] = " ",
  [73] = " ",
  [74] = ":Hudba a zvuky",
  [75] = ",",
  [76] = "Russell Shaw",
  [77] = "Adrian Moore",
  [78] = " ",
  [79] = " ",
  [80] = " ",
  [81] = ":Dodatečná hudba",
  [82] = ",",
  [83] = "Jeremy Longley",
  [84] = "Andy Wood",
  [85] = " ",
  [86] = " ",
  [87] = " ",
  [88] = ":Hlas oznamovatelky",
  [89] = ",",
  [90] = "Rebecca Green",
  [91] = " ",
  [92] = " ",
  [93] = " ",
  [94] = ":Návrh úrovní",
  [95] = ",",
  [96] = "Wayne Imlach",
  [97] = "Natalie White",
  [98] = "Steven Jarrett",
  [99] = "Shin Kanaoya",
  [100] = " ",
  [101] = " ",
  [102] = " ",
  [103] = ":Skriptování",
  [104] = ",",
  [105] = "James Leach",
  [106] = "Sean Masterson",
  [107] = "Neil Cook",
  [108] = " ",
  [109] = " ",
  [110] = " ",
  [111] = ":Výzkum a vývoj",
  [112] = " ",
  [113] = ":Grafické jádro",
  [114] = ",",
  [115] = "Andy Cakebread",
  [116] = "Richard Reed",
  [117] = " ",
  [118] = " ",
  [119] = " ",
  [120] = ":Podpora výzkumu a vývoje",
  [121] = ",",
  [122] = "Glenn Corpes",
  [123] = "Martin Bell",
  [124] = "Ian Shaw",
  [125] = "Jan Svarovsky",
  [126] = " ",
  [127] = " ",
  [128] = " ",
  [129] = ":Knihovny a nástroje",
  [130] = " ",
  [131] = "Knihovna Dos a Win 95",
  [132] = ",",
  [133] = "Mark Huntley",
  [134] = "Alex Peters",
  [135] = "Rik Heywood",
  [136] = " ",
  [137] = " ",
  [138] = " ",
  [139] = ":Síťová knihovna",
  [140] = ",",
  [141] = "Ian Shippen",
  [142] = "Mark Lamport",
  [143] = " ",
  [144] = " ",
  [145] = " ",
  [146] = ":Zvuková knihovna",
  [147] = ",",
  [148] = "Russell Shaw",
  [149] = "Tony Cox",
  [150] = " ",
  [151] = " ",
  [152] = " ",
  [153] = ":Programování instalátoru",
  [154] = ",",
  [155] = "Andy Nuttall",
  [156] = "Tony Cox",
  [157] = "Andy Cakebread",
  [158] = " ",
  [159] = " ",
  [160] = " ",
  [161] = ":Morální podpora",
  [162] = ",",
  [163] = "Peter Molyneux",
  [164] = " ",
  [165] = " ",
  [166] = " ",
  [167] = ":Manažer testování",
  [168] = ",",
  [169] = "Andy Robson",
  [170] = " ",
  [171] = " ",
  [172] = " ",
  [173] = ":Hlavní testeři",
  [174] = ",",
  [175] = "Wayne Imlach",
  [176] = "Jon Rennie",
  [177] = " ",
  [178] = " ",
  [179] = " ",
  [180] = ":Testeři hraní",
  [181] = ",",
  [182] = "Jeff Brutus",
  [183] = "Wayne Frost",
  [184] = "Steven Lawrie",
  [185] = "Tristan Paramor",
  [186] = "Nathan Smethurst",
  [187] = " ",
  [188] = "Ryan Corkery",
  [189] = "Simon Doherty",
  [190] = "James Dormer",
  [191] = "Martin Gregory",
  [192] = "Ben Lawley",
  [193] = "Joel Lewis",
  [194] = "David Lowe",
  [195] = "Robert Monczak",
  [196] = "Dominic Mortoza",
  [197] = "Karl O'Keeffe",
  [198] = "Michael Singletary",
  [199] = "Andrew Skipper",
  [200] = "Stuart Stephen",
  [201] = "David Wallington",
  [202] = " ",
  [203] = "A všichni naši ostatní zkušení testeři hraní",
  [204] = " ",
  [205] = " ",
  [206] = " ",
  [207] = ":Technická podpora",
  [208] = ",",
  [209] = "Kevin Donkin",
  [210] = "Mike Burnham",
  [211] = "Simon Handby",
  [212] = " ",
  [213] = " ",
  [214] = " ",
  [215] = ":Marketing",
  [216] = ",",
  [217] = "Pete Murphy",
  [218] = "Sean Ratcliffe",
  [219] = " ",
  [220] = " ",
  [221] = " ",
  [222] = ":Děkujeme:",
  [223] = ",",
  [224] = "Tamara Burke",
  [225] = "Annabel Roose",
  [226] = "Chris Morgan",
  [227] = "Pete Larsen",
  [228] = " ",
  [229] = " ",
  [230] = " ",
  [231] = ":PR",
  [232] = ",",
  [233] = "Cathy Campos",
  [234] = " ",
  [235] = " ",
  [236] = " ",
  [237] = ":Dokumentace",
  [238] = ",",
  [239] = "Mark Casey",
  [240] = "Richard Johnston",
  [241] = "James Lenoel",
  [242] = "Jon Rennie",
  [243] = " ",
  [244] = " ",
  [245] = " ",
  [246] = ":Úprava dokumentace a balení",
  [247] = ",",
  [248] = "Caroline Arthur",
  [249] = "James Nolan",
  [250] = " ",
  [251] = " ",
  [252] = " ",
  [253] = ":Manažer lokalizace projektu",
  [254] = ",",
  [255] = "Carol Aggett",
  [256] = " ",
  [257] = " ",
  [258] = " ",
  [259] = ":Lokalizace",
  [260] = ",",
  [261] = "Sandra Picaper",
  [262] = "Sonia 'Sam' Yazmadjian",
  [263] = " ",
  [264] = "Bettina Klos",
  [265] = "Alexa Kortsch",
  [266] = "Bianca Normann",
  [267] = " ",
  [268] = "C.T.O. S.p.A. Zola Predosa (BO)",
  [269] = "Gian Maria Battistini",
  [270] = "Maria Ziino",
  [271] = "Gabriele Vegetti",
  [272] = " ",
  [273] = "Elena Ruiz de Velasco",
  [274] = "Julio Valladares",
  [275] = "Ricardo Martínez",
  [276] = " ",
  [277] = "Kia Collin",
  [278] = "CBG Consult",
  [279] = "Ulf Thor",
  [280] = " ",
  [281] = " ",
  [282] = " ",
  [283] = ":Produkce",
  [284] = ",",
  [285] = "Rachel Holman",
  [286] = " ",
  [287] = " ",
  [288] = " ",
  [289] = ":Producent",
  [290] = ",",
  [291] = "Mark Webley",
  [292] = " ",
  [293] = " ",
  [294] = " ",
  [295] = ":Vedoucí výroby",
  [296] = ",",
  [297] = "Andy Nuttall",
  [298] = " ",
  [299] = " ",
  [300] = " ",
  [301] = ":Operace",
  [302] = ",",
  [303] = "Steve Fitton",
  [304] = " ",
  [305] = " ",
  [306] = " ",
  [307] = ":Správa společnosti",
  [308] = ",",
  [309] = "Audrey Adams",
  [310] = "Annette Dabb",
  [311] = "Emma Gibbs",
  [312] = "Lucia Gobbo",
  [313] = "Jo Goodwin",
  [314] = "Sian Jones",
  [315] = "Kathy McEntee",
  [316] = "Louise Ratcliffe",
  [317] = " ",
  [318] = " ",
  [319] = " ",
  [320] = ":Vedení společnosti",
  [321] = ",",
  [322] = "Les Edgar",
  [323] = "Peter Molyneux",
  [324] = "David Byrne",
  [325] = " ",
  [326] = " ",
  [327] = ":Všichni v Bullfrog Productions",
  [328] = " ",
  [329] = " ",
  [330] = " ",
  [331] = ":Zvláštní poděkování",
  [332] = ",",
  [333] = "Všem ve Frimley Park Hospital",
  [334] = " ",
  [335] = ":Zvláště",
  [336] = ",",
  [337] = "Beverley Cannell",
  [338] = "Doug Carlisle",
  [339] = " ",
  [340] = " ",
  [341] = " ",
  [342] = ":Nepřestávejte myslet",
  [343] = " ",
  [344] = " ",
  [345] = " ",
  [346] = " ",
  [347] = " ",
  [348] = " ",
  [349] = " ",
  [350] = " ",
  [351] = " ",
  [352] = " ",
  [353] = " ",
  [354] = " ",
  [355] = " ",
  [356] = " ",
  [357] = " ",
  [358] = " ",
  [359] = " ",
  [360] = " ",
  [361] = ".",
}
competitor_names = {
  [1] = "RATH",
  [2] = "PRYMULA",
  [3] = "FANTOMAS",
  [4] = "DLAHA",
  [5] = "MENDEL",
  [6] = "ŠPIDLA",
  [7] = "KENTÁN",
  [8] = "JANOUŠEK",
  [9] = "CIMRMAN",
  [10] = "OZZÁK",
  [11] = "HAMLET",
  [12] = "JÁNOŠÍK",
  [13] = "WICHTERLE",
  [14] = "HIPPOKRATÉS",
  [15] = "MRÁČEK",
  [16] = "BABICA",
  [17] = "FORMAN",
  [18] = "FAUST",
  [19] = "JANDERA",
  [20] = "BOHOUŠEK",
  [21] = "CHOCHOLOUŠEK",
  [22] = "PAROUBEK",
  [23] = "SOVA",
  [24] = "MÁZL",
}
staff_title = {
  general = "Praktický",
  doctor = "Doktor",
  nurse = "Sestra",
  psychiatrist = "Psychiatr",
  receptionist = "Recepční",
  researcher = "Výzkumník",
  junior = "Rezident",
  surgeon = "Chirurg",
  consultant = "Primář",
}
room_descriptions = {
  gp = {
    [1] = "Kancelář Praktického Lékaře\n\n",
    [2] = "Toto je základní vyšetřovací místnost ve vaší nemocnici. Její dominantou je velmi chytrý počítač s doktorem, který je jediný schopen odhadnout diagnózu. Proto jsou sem posíláni všichni pacienti. Čím větší je místnost a čím více předmětů do ní umístíte, tím vyšší je prestiž doktora (to platí pro všechny místnosti).\n\n",
    [3] = "Kancelář Praktického Lékaře vyžaduje jakéhokoliv Doktora. ",
  },
  x_ray = {
    [1] = "Rentgen\n\n",
    [2] = "Rentgen pořizuje snímky vnitřku pacientů použitím rentgenového záření, čímž doktorům poskytuje dobrou představu o tom, co se v nich nachází.\n\n",
    [3] = "Rentgen vyžaduje jakéhokoliv Doktora. Také vyžaduje údržbu. ",
  },
  toilets = {
    [1] = "Toalety\n\n",
    [2] = "Pacienti, kteří cítí volání přírody, si budou muset ulehčit v pohodlí vašich toaletních zařízení. Můžete postavit další kabinky a umyvadla pokud očekáváte spousty návštěvníků. V některých případech byste mohli zvážit postavit dalších toalet někde jinde v nemocnici. ",
  },
  tv_room = {
    [1] = "TV MÍSTNOST NENÍ POUŽITA",
  },
  general_diag = {
    [1] = "Vyšetřovna\n\n",
    [2] = "Pacienti, kteří vyžadují další vyšetření, jsou sem posláni na prohlídku. Pokud praktický lékař nepřijde na to, co je s pacientem špatně, na Vyšetřovně se na to často přijde. Odtud je poslán zpátky do Kanceláře Praktického Lékaře k analýze výsledků tohoto vyšetření.\n\n",
    [3] = "Vyšetřovna vyžaduje jakéhokoliv Doktora. ",
  },
  hair_restoration = {
    [1] = "Sázeč Vlasů\n\n",
    [2] = "Pacienti trpící extrémním případem Plešatosti budou nasměrování směrem k Sázeči Vlasů v této Klinice. Doktor bude obsluhovat stroj, který rychle zasází pacientovu hlavu novými vlasy téměř přijatelné kvality.\n\n",
    [3] = "Sázeč Vlasů vyžaduje jakéhokoliv Doktora. Také vyžaduje pravidelnou údržbu. ",
  },
  ward = {
    [1] = "Lůžkové Oddělení\n\n",
    [2] = "Pacienti jsou zde drženi na pozorování, které zajišťuje Sestra. Zůstávají zde také před provedením operace. Některým slouží poležení s čajem s citronem i jako léčba.\n\n",
    [3] = "Lůžkové Oddělení vyžaduje alespoň jednu Sestru. ",
  },
  scanner = {
    [1] = "Skener\n\n",
    [2] = "Pacienti jsou přesně vyšetřeni použitím důmyslného Skeneru. Následně si jdou pro vásledky k praktickému lékaři.\n\n",
    [3] = "Skener vyžaduje jakéhokoliv Doktora. Také vyžaduje údržbu. ",
  },
  slack_tongue = {
    [1] = "ORL (Ochablojazyková Rychlo Léčebna)\n\n",
    [2] = "Pacienti s diagnózou Ochablého Jazyka jsou posláni na tuto kliniku k vyléčení. Doktor použije velmi moderní a precizní stroj k natáhnutí a ušmiknutí jazyka, čímž jej navrátí do správné podoby.\n\n",
    [3] = "ORL vyžaduje jakéhokoliv Doktora. Také vyžaduje údržbu. ",
  },
  cardiogram = {
    [1] = "Kardiogram\n\n",
    [2] = "Nesportovní pacienti jsou zde podrobeni nenáviděnému běhu, čímž se jim vzteky zvýší tlak. Tato hodnota pomáhá praktikovi stanovit diagnózu.\n\n",
    [3] = "Kardiogram vyžaduje jakéhokoliv Doktora. Také vyžaduje údržbu. ",
  },
  decontamination = {
    [1] = "Oddělení Dekontaminace\n\n",
    [2] = "Pacienti, kteří byli vystaveni Radiaci, jsou rychle odkázáni na Oddělení Dekontaminace. V této místnosti se nachází Dekontaminační sprcha, ve které jsou pacienti nejdříve omyti vodou a mýdlem a nakonec důkladně vykartáčováni.\n\n",
    [3] = "Oddělení Dekontaminace vyžaduje jakéhokoliv Doktora. Také potřebuje údržbu. ",
  },
  dna_fixer = {
    [1] = "Genex 2000\n\n",
    [2] = "Pacientům, jejichž DNA obsahuje mimo jiné geny pro zelenou kůži, musí být DNA vyjmuta, důkladně vyčištěna a navrácena zpět ve všech buňkách. Stroj Genex 2000 je velmi složitý kus vybavení a není od věci mít u něj hasicí přístroj.\n\n",
    [3] = "Stroj Genex 2000 vyžaduje pravidelnou kontrolu od Údržbáře. Také vyžaduje Doktora s Výzkumnou kvalifikací k jeho fungování. ",
  },
  training = {
    [1] = "Učebna\n\n",
    [2] = "Vaši Rezidenti a Doktoři můžou studiem v této místnosti získat cenné další kvalifikace. Primář s kvalifikací Chirurgickou, Výzkumnou nebo Psychiatrickou bude předávat svou kvalifikaci všem Doktorům, kteří jsou zde vyučování. Doktoři, kteří už tyto kvalifikace mají, náhle zjistí, že je mohou používat efektivněji.\n\n",
    [3] = "Učebna vyžaduje Primáře k výuce. ",
  },
  electrolysis = {
    [1] = "Oddělení Elektrolýzy\n\n",
    [2] = "Pacienti s Chlupatidou jsou posláni do této místnosti, kde zvláštní stroj jménem Elektrolyzér elektricky vlasy spálí a uzavře póry použitím směsi ne nepodobné maltě.\n\n",
    [3] = "Elektrolyzér vyžaduje jakéhokoliv Doktora. Také potřebuje údržbu od Údržbáře. ",
  },
  jelly_vat = {
    [1] = "Klinika Slizu\n\n",
    [2] = "Pacienti prokletí srandovní nemocí Slizitidou se musí dokymácet do Kliniky Slizu a být umístěni do Formy na Sliz. Vyléčí je to způsobem, který stále není ve zdravotnických kruzích plně pochopen ani doceněn.\n\n",
    [3] = "Klinika Slizu vyžaduje jakéhokoliv Doktora. Také potřebuje opravy od Údržbáře. ",
  },
  research = {
    [1] = "Výzkumná Laboratoř\n\n",
    [2] = "Nové léky a postupy léčby vymýšlí a zdokonalují mozky ve Výzkumné Laboratoři. Toto je důležitá část vaší nemocnice, která bude dělat zázraky v úspěšnosti vaší léčby.\n\n",
    [3] = "Výzkumná Laboratoř vyžaduje alespoň jednoho Doktora s kvalifikací Výzkumníka. ",
  },
  inflation = {
    [1] = "Hustírna\n\n",
    [2] = "Pacienti s bolestivou (i když legrační) nemocí Nafouknutá Hlava musí přijít do Hustírny, kde je předimenzovaná lebka opatrně propíchnuta a nahuštěna na správný tlak.\n\n",
    [3] = "Hustírna vyžaduje jakéhokoliv Doktora. Také vyžaduje soustavnou opravu od Údržbáře. ",
  },
  no_room = {
    [1] = "",
  },
  blood_machine = {
    [1] = "Hemogram\n\n",
    [2] = "Hemogram je kus vyšetřovacího vybavení, které kontroluje buňky v pacientově krvi. Pokud mají špatnou barvu, dá se tento poznatek využít k diagnóze.\n\n",
    [3] = "Hemogram vyžaduje jakéhokoliv Doktora. Také vyžaduje údržbu. ",
  },
  psych = {
    [1] = "Psychiatrie\n\n",
    [2] = "Pacienti s diagnózou psychiatrického onemocnění musí navštívit Psychiatrii, kde na ně čeká psychiatr na pohodlném křesle. Oni si následně lehnou na jetou pohovku a jsou správně diagnostikováni a případně rovnou i léčení pomocí smlouvání.\n\n",
    [3] = "Psychiatrie vyžaduje Psychiatricky kvalifikovaného Doktora. ",
  },
  fracture_clinic = {
    [1] = "Ortopedie\n\n",
    [2] = "Ti pacienti, kteří mají takovou smůlu, že mají Zlomené Kosti, se dobelhají sem. Stroj na Odstranění Sádry použije účinné průmyslové lasery k uříznutí jakékoli zatuhnuté sádry, což pacienta jen „lehce štípne“.\n\n",
    [3] = "Ortopedie vyžaduje Sestru. Také čas od času vyžaduje údržbu. ",
  },
  ultrascan = {
    [1] = "Ultraskener\n\n",
    [2] = "Ultraskener je složitě vyvinutý skener schopný přiblížení 1,1x. Cena je sice vysoká, ale díky svým úžasným schopnostem dokáže lépe a rychleji diagnostikovat pacienty.\n\n",
    [3] = "Ultraskener vyžaduje jakéhokoliv Doktora. Také vyžaduje údržbu. ",
  },
  staff_room = {
    [1] = "Místnost pro Zaměstnance\n\n",
    [2] = "Vaši zaměstnanci se při provádění jejich práce unaví. Tuto místnost potřebují, aby si odpočinuli a obnovili síly. Unavení zaměstnanci jsou pomalí, požadují více peněz a nakonec i odejdou. Také dělají více chyb. Postavení místnosti pro debatní kroužky a možnost závislosti na videohrách je od únavy odradí. Ujistěte se, že je tam místo pro více zaměstnanců najednou. ",
  },
  pharmacy = {
    [1] = "Lékárna\n\n",
    [2] = "Pacienti, kteří byli vyšetřeni a kterým je předepsán některý z lektvarů, musí navštívit Lékárnu, aby si ho vzali. Je dobré zmínit, že lektvarů budete muset míchat hodně, takže možná byste mohli chtít později postavit další Lékárnu.\n\n",
    [3] = "Lékárna vyžaduje Sestru. ",
  },
  operating_theatre = {
    [1] = "Operační Sál\n\n",
    [2] = "Na tomto místě probíhají veškeré chirurgické zákroky (občas doprovázené komickými čísly). Jedná se o často používanou součást nemocnice.\n\n",
    [3] = "Operační Sál vyžaduje dva Doktory s Chirurgickými kvalifikacemi. ",
  },
}
queue_window = {
  num_expected = "Očekáváno",
  num_entered = "Počet návštěvníků",
  max_queue_size = "Max velikost fronty",
  num_in_queue = "Velikost fronty",
}
debug_patient_window = {
  caption = "Pacient pro ladění",
  item = "Vytvoří ladicího pacienta s %s",
}
totd_window = {
  next = "Další Rada",
  previous = "Předchozí Rada",
  tips = {
    [1] = "Každá nemocnice potřebuje Recepci a Kancelář Praktického Lékaře, aby mohla fungovat. Poté záleží na tom, jací pacienti navštěvují vaši nemocnici. Lékárna se ale nikdy neztratí.",
    [2] = "Stroje, jako je Hustilka, potřebují údržbu. Zaměstnejte jednoho nebo dva Údržbáře pro opravu vašich strojů, jinak riskujete, že se vaši pacienti a zaměstnanci zraní.",
    [3] = "Po chvíli se vaši zaměstnanci unaví. Ujistěte se, že postavíte místnost pro zaměstnance, aby si mohli odpočinout.",
    [4] = "Umístěte dostatek radiátorů, aby vašim pacientům a zaměstnancům bylo teplo, jinak budou nešťastní. Použijte Mapu města k nalezení míst ve vaší nemocnici, která potřebují vytopit více.",
    [5] = "Doktorova úroveň zkušeností výrazně ovlivňuje kvalitu a rychlost jeho diagnóz. Umístěte zkušeného doktora do vaší Kanceláře a nebudete potřebovat tolik dodatečných diagnostických místností.",
    [6] = "Rezidenti a Doktoři můžou své dovednosti zlepšit výukou od Primáře v učebně. Pokud Primář má nějaké kvalifikace (Chirurg, Psychiatr nebo Výzkumník), tak také tyto vědomosti předá svým žákům.",
    [7] = "Zkusili jste zadat evropské číslo tísňového volání (112) do faxu? Nezapomeňte si zapnout zvuk!",
    [8] = "Jistá nastavení, jako např. rozlišení obrazovky a jazyk, můžete upravit v okně nastavení, které naleznete jak v hlavním menu, tak i ve hře.",
    [9] = "Vybrali jste jiný jazyk než angličtina, ale přesto je všude anglický text? Pomozte nám přeložit chybějící texty do vašeho jazyka!",
    [10] = "Tým CorsixTH hledá posily! Zajímá vás programování, překládání, nebo vytváření grafiky pro CorsixTH? Kontaktuje nás na našem Discordu, případně se podívejte na naše stránky.",
    [11] = "Pokud naleznete chybu, ohlaste ji prosím na našem GitHubu: github.com/CorsixTH/CorsixTH/issues",
    [12] = "Každá úroveň má jisté požadavky, které musíte splnit předtím, než můžete pokračovat do další. Podívejte se na Postup v úrovni, abyste viděli, co vám k výhře ještě chybí.",
    [13] = "Pokud chcete upravit nebo odstranit existující místnost, můžete tak učinit pomocí tlačítka Upravit místnosti/položky, které naleznete dole na panelu nástrojů.",
    [14] = "V davu čekajících pacientů můžete rychle najít ty, kteří čekají na určitou místnost tím, že nad tuto místnost najedete kurzorem myši.",
    [15] = "Klikněte na dveře místnosti, abyste viděli její frontu. Zde můžete udělat drobné úpravy, jako např. změnit pořadí fronty nebo poslat pacienta do jiné místnosti.",
    [16] = "Nešťastní zaměstnanci budou žádat o zvýšení platu častěji. Ujistěte se, že vaši zaměstnanci pracují v pohodlném prostředí, abyste tomuto zabránili.",
    [17] = "Pacienti budou mít žízeň, zatímco čekají ve vaší nemocnici, a pokud zvýšite teplotu, bude žízeň ještě vyšší! Umístěte Automaty na Nápoje ve strategických pozicích pro správnou hydrataci.",
    [18] = "Můžete předčasně ukončit proces vyšetření a hádat léčbu, pokud jste se již s nemocí setkali. Uvědomte si ale, že toto může zvýšit riziko špatné léčby, což způsobí smrt pacienta.",
    [19] = "Pohotovost může být dobrým zdrojem peněz navíc, za předpokladu, že máte dostatečné kapacity na včasné zvládnutí pacientů pohotovosti.",
    [20] = "Věděli jste, že můžete Údržbářům nastavit parcely, kde mají pracovat? Stačí v jejich profilu kliknout na text „Všude“ a postupně se proklikat k parcele, kde má Údržbář pracovat.",
  },
}
information = {
  custom_game = "Vítejte v CorsixTH. Užijte si tuto vytvořenou mapu!",
  cannot_restart = "Bohužel, tato hra byla uložena dříve, než byla zavedena funkce restart.",
  no_custom_game_in_demo = "Je nám líto, ale ve zkušební verzi nemůžete hrát žádné vytvořené mapy (chybějící grafiky, zvuky atd.).",
  very_old_save = "Tuto hru jste hráli ve starší verzi a několik věcí se změnilo. Měli byste zvážit restartování úrovně, aby vše fungovalo tak, jak má.",
  cheat_not_possible = "Tento cheat nelze v této úrovni použít. Už ani podvádět vám nejde, to je život, co?",
  level_lost = {
    [1] = "Tak to se úplně nepovedlo. Hodně štěstí příště!",
    [2] = "Důvod, proč jste prohráli:",
    reputation = "Vaše reputace se kamsi vytratila, přitom nesměla jít pod %d.",
    balance = "Stav vašeho účtu klesl pod bod mrazu, přitom nejhůře měl být %d.",
    percentage_killed = "Jsme nemocnice, ne jatka. Nesmíte zabít více než %d %% pacientů.",
    cheat = "Snad to víte sami. A pokud ne, tak si propříště cheaty pořádně pročtěte.",
    staff_happiness = "Průměrná spokojenost zaměstnanců v nemocnici spadla pod %d%.",
    patient_happiness = "Průměrná spokojenost pacientů v nemocnici spadla pod %d%.",
  },
}
errors = {
  minimum_screen_size = "Minimální rozlišení obrazovky je %dx%d.",
  map_file_missing = "Nelze nalézt soubor s mapou %s",
  dialog_missing_graphics = "Soubory z demoverze toto dialogové okno neobsahují",
  load_prefix = "CHYBA při načítání hry: ",
  unavailable_screen_size = "Nastavené rozlišení obrazovky není dostupné v režimu celé obrazovky.",
  save_prefix = "CHYBA při uložení hry: ",
  alien_dna_only_by_emergency = "POZNÁMKA: Pro animaci s Mimozemskou DNA neexistují animace pro sednutí, otevírání, klepání na dveře atd. Proto se pacienti při těchto činnostech, stejně jako v Theme Hospital, dočasně změní na normálně vypadající pacienty, a pak se změní zpět. Tito pacienti se v nemocnici objeví pouze pokud jsou v úrovni povoleni",
  disable_fractured_bones_females = "POZNÁMKA: Animace pacientek se Zlomenými Kostmi není dokonalá",
  load_quick_save = "Automaticky uloženou hru nelze načíst, protože neexistuje. Není však třeba se obávat, vytvořili jsme vám novou!",
  no_games_to_contine = "Žádné uložené hry",
  could_not_load_campaign = "Nelze načíst kampaň: %s",
  could_not_find_first_campaign_level = "Nelze načíst první úroveň kampaně %s",
  save_to_tmp = "Soubor %s nemohl být použit, hra byla proto uložena do %s, důvodem je: %s",
  dialog_empty_queue = "Postava aktuálně nemá nic na práci ve své řadě úloh, a tak neví, co má dělat dále. Zkontrolujte příkazové okno pro více informací. Jednáme s tímto potížistou. Chcete ho z nemocnice vyhodit?",
  compatibility_error = {
    new_in_old = "Pozor! Tato hra byla uložena v novější verzi CorsixTH a není s nainstalovanou verzí kompatibilní. Pro hraní aktualizujte na novější verzi CorsixTH.",
  },
  cannot_restart_missing_files = "Tato úroveň nemůže být restartována, protože chybí soubory %s nebo %s.",
  missing_th_data_file = "Varování: Nepovedlo se najít soubor %s, data ze hry Theme Hospital nejsou kompletní.",
  missing_level_file = "CHYBA: Nepovedlo se najít soubor vybrané úrovně.",
  compatibility_error = {
    demo_in_full = "Nelze otevřít hru z demo verze, když máte nastavené soubory z plné verze hry Theme Hospital. Můžete však vybrat adresář obsahující demo verzi v Nastavení > Umístění složek > Data TH.",
    full_in_demo = "Nelze otevřít hru z plné verze, když máte nastavené soubory z demo verze hry Theme Hospital. Můžete však vybrat adresář obsahující plnou verzi v Nastavení > Umístění složek > Data TH.",
  },
  music = "Při přehrávání některých souborů hudby došlo k potížím. Tyto soubory se v Jukeboxu zakázány. Pro více informací se podívejte do konzole hry.",
  load_level_prefix = "CHYBA při načítání úrovně: ",
  missing_corsixth_file = "Varování: Nepovedlo se najít soubor %s, zkuste přeinstalovat CorsixTH.",
  load_map_prefix = "CHYBA při načítání mapy: ",
  overlay = {
    incorrect_difficulty = "Obtížnost musí být nastavená na lehkou (easy), střední (full) nebo těžkou (hard). Nyní je nastavena na ",
    missing_setting = "Nebyla nastavena obtížnost ani číslo úrovně v této vlastní úrovni.",
    incorrect_level_number = "Číslo úrovně musí být 1-12. Nyní je nastaveno na ",
  },
  recoverable = "Nastala CHYBA. Jedná se o obecnou chybu - pro detaily zkontrolujte konzoli hry. Chcete zkusit pokračovat ve hře?",
  fatal_can_reset = "Nastala KRITICKÁ CHYBA. Hra nemůže pokračovat. Zmáčkněte klávesu 'X' pro restartování programu. Poslední automatické uložení bylo nejspíše Autosave%d.// Budeme rádi, když tuto chybu nahlásíte vývojářům CorsixTH. Ke krátkému popisu chyby přiložte i tento log soubor://",
  fatal_can_debug = "Nastala KRITICKÁ CHYBA. Hra nemůže pokračovat. Poslední automatické uložení bylo nejspíše Autosave%d.// Pokud jste vývojář a chcete ladit program, zmáčkněte 'X' pro zavření tohoto okna. Budeme rádi, když tuto chybu nahlásíte vývojářům CorsixTH. Ke krátkému popisu chyby přiložte i tento log soubor://",
  fatal_cant_reset = "Nastala KRITICKÁ CHYBA. Hra nemůže pokračovat. Prosím, ukončete program, poté jej můžete spustit znovu. Poslední automatické uložení bylo nejspíše Autosave%d.// Budeme rádi, když tuto chybu nahlásíte vývojářům CorsixTH. Ke krátkému popisu chyby přiložte i tento log soubor://"
}
menu = {
  charts = "  PŘEHLEDY  ",
  options = "  NASTAVENÍ  ",
  file = "  SOUBOR  ",
  display = "  ZOBRAZENÍ  ",
  debug = "  LADĚNÍ  ",
  player_count = "POČET HRÁČŮ",
}
lua_console = {
  close = "Zavřít",
  execute_code = "Spustit",
}
menu_options = {
  edge_scrolling = "    POSUN KAMERY ZA MYŠÍ  ",
  autosave = "    AUTOMATICKÉ UKLÁDÁNÍ  ",
  game_speed = "    RYCHLOST HRY  ",
  sound_vol = "    HLASITOST ZVUKŮ  ",
  announcements = "    (%1%) HLASATELKA  ",
  lock_windows = "    UZAMKNOUT OKNA PŘEHLEDŮ  ",
  music = "    (%1%) HUDBA  ",
  adviser_disabled = "    (%1%) PORADCE  ",
  music_vol = "    HLASITOST HUDBY  ",
  sound = "    (%1%) ZVUK  ",
  announcements_vol = "    HLASITOST HLASATELKY  ",
  jukebox = "    (%1%) JUKEBOX  ",
  warmth_colors = "    BARVY TEPLOTY  ",
  twentyfour_hour_clock = "    24-HODINOVÝ REŽIM  ",
  wage_increase = "    MZDOVÉ POŽADAVKY  ",
  capture_mouse = "    ZACHYCOVAT KURZOR  ",
}
menu_options_warmth_colors = {
  choice_1 = "     ČERVENÁ  ",
  choice_2 = "     MODRÁ ZELENÁ ČERVENÁ  ",
  choice_3 = "     ŽLUTÁ ORANŽOVÁ ČERVENÁ  ",
}
menu_debug = {
  cheats = "    (%1%) CHEATY  ",
  win_level_anim = "    ANIM VÝHRY ÚROVNĚ  ",
  enter_nav_debug = "    VSTOUPIT DO LADĚNÍ NAV  ",
  object_cells = "    BUŇKY OBJEKTU  ",
  show_nav_cells = "    ZOBRAZIT BUŇKY NAV  ",
  dump_strings = "    (%1%) VYPSAT ŘETĚZCE  ",
  disable_salary_raise = "    ZAKÁZAT ZVYŠOVÁNÍ PLATU  ",
  display_pager = "    ZOBRAZIT PAGER  ",
  make_debug_patient = "    VYTVOŘIT UKÁZKOVÉHO PACIENTA  ",
  keep_clear_cells = "    UDRŽET ČISTÉ BUŇKY  ",
  show_help_hotspot = "    ZOBRAZIT AKTIVNÍ BODY NÁPOVĚDY  ",
  map_overlay = "    PŘEKRYV MAPY  ",
  remove_walls = "    ODSTRANIT ZDI  ",
  pixbuf_cells = "    BUŇKY VYRPPIX  ",
  plant_pagers = "    UMÍSTIT PAGERY  ",
  nav_bits = "    BITY NAV  ",
  sprite_viewer = "    PROHLÍŽEČ SPRITŮ  ",
  display_room_status = "    ZOBRAZIT STAV MÍSTNOSTI  ",
  machine_pagers = "    PAGERY STROJŮ  ",
  transparent_walls = "    (%1%) PRŮHLEDNÉ ZDI  ",
  limit_camera = "    OMEZIT KAMERU  ",
  make_debug_fax = "    VYTVOŘIT UKÁZKOVÝ FAX  ",
  jump_to_level = "    SKOČIT DO ÚROVNĚ  ",
  win_game_anim = "    ANIM VÝHRY HRY  ",
  dump_gamelog = "    (%1%) VYPSAT ZÁZNAM HRY  ",
  entry_cells = "    BUŇKY VSTUPU  ",
  lose_game_anim = {
    [1] = "    ANIM PROHRY ÚROVNĚ 1    ",
    [2] = "    ANIM PROHRY ÚROVNĚ 2    ",
    [3] = "    ANIM PROHRY ÚROVNĚ 3    ",
    [4] = "    ANIM PROHRY ÚROVNĚ 4    ",
    [5] = "    ANIM PROHRY ÚROVNĚ 5    ",
    [6] = "    ANIM PROHRY ÚROVNĚ 6    ",
    [7] = "    ANIM PROHRY ÚROVNĚ 7    ",
  },
  calls_dispatcher = "    VOLÁNÍ A PŘIŘAZENÍ  ",
  remove_objects = "    ODSTRANIT OBJEKTY  ",
  lua_console = "    (%1%) LUA KONZOLE  ",
  mapwho_checking = "    KONTROLA MAPYKDO  ",
  display_big_cells = "    ZOBRAZIT VELKÉ BUŇKY  ",
  porter_pagers = "    PAGERY OBSLUHY  ",
  debug_script = "    (%1%) SPUSTIT SKRIPT PRO LADĚNÍ  ",
  connect_debugger = "    (%1%) PŘIPOJIT LUA DBGp SERVER  ",
  allow_blocking_off_areas = "    POVOLIT VYBLOKOVÁNÍ OBLASTÍ  ",
  allow_falling = "    POVOLIT PADÁNÍ  ",
}
save_game_window = {
  caption = "Uložit hru (%1%)",
  new_save_game = "Zadejte název hry",
  save_button = "Uložit",
  missing_filename = "Prosím, napište jméno nové uložené hry nebo vyberte hru, kterou chcete přepsat.",
}
main_menu = {
  custom_level = "Vytvořená úroveň",
  load_game = "Načíst hru",
  options = "Nastavení",
  savegame_version = "Verze ukládaných her: ",
  version = "Verze: ",
  exit = "Ukončit",
  new_game = "Nová hra",
  continue = "Pokračovat ve hře",
  custom_campaign = "Vytvořená kampaň",
  map_edit = "Editor map",
  updates_off = "Kontrola aktualizací vypnuta",
}
letter = {
  [1] = {
    [1] = "Vážený/á %s\n\n",
    [2] = "Úžasné! Zvládli jste provoz této nemocnice na výbornou. My, pohlaváři na Ministerstvu zdravotnictví, bychom chtěli, abyste zvážil přijetí většího projektu. Našli jsme pro vás práci, o níž si myslíme, že je pro Vás jako stvořená. Dostali byste grant ve výši %d$. Promyslete si to.\n\n",
    [3] = "Máte zájem o správu Nemocnice %s?",
  },
  [2] = {
    [1] = "Vážený/á %s\n\n",
    [2] = "Výborně! S Vaší nemocnicí jste udělali vydatný posun. Našli jsme pro Vás však další výzvu. Novou nemocnici, kterou můžete spravovat. Takže, pokud máte chuť na změnu prostředí, nový kolektiv a nové výzvy, zvažte naši nabídku. Na začátek Vám poskytneme %d$.\n\n",
    [3] = "Chcete spravovat Nemocnici %s?",
  },
  [3] = {
    [1] = "Vážený/á %s\n\n",
    [2] = "Od vašeho nástupu do funkce správce této nemocnice se to tu úspěchy jen hemží. Máme proto vůči Vám velká očekávání a chtěli bychom Vám nabídnout nové místo. Do začátku byste dostali %d$. Myslíme si také, že si zamilujete nové výzvy, které místní prostředí přináší.\n\n",
    [3] = "Přijímáte pozici správce v Nemocnici %s?",
  },
  [4] = {
    [1] = "Vážený/á %s\n\n",
    [2] = "Blahopřejeme! Na Ministerstvu jsme ohromeni Vašimi schopnostmi provozovat nemocnici. V našich statistikách vycházíte jako jeden z nejlepších správců nemocnice v kraji. Myslíme si ale, že byste zvládli i trochu těžší práci. Jako úvodní dotaci Vám nabízíme %d$, ale rozhodnutí je na Vás.\n\n",
    [3] = "Chcete se stát správcem Nemocnice %s?",
  },
  [5] = {
    [1] = "Vážený/á %s\n\n",
    [2] = "Dobrý den. Naše zdroje uvádějí, že je Vaším přáním neodejít z této okouzlující nemocnice, ale naléháme, abyste si to rozmysleli. Nabízíme Vám nadstandardní grant %d$, pokud odejdete do jiné nemocnice a zajistíte, aby běžela stejně hladce jako Vaše nynější.\n\n",
    [3] = "Jste připraven ujmout se pozice správce Nemocnice %s?",
  },
  [6] = {
    [1] = "Vážený/á %s\n\n",
    [2] = "Zdravíme. Víme, že jste šťastní v této milé a dobře provozované instituci, ale myslíme si, že je na čase zvážit Váš další kariérní postup. Takový postup se samozřejmě neobejde bez počátečního kapitálu. Nabízíme Vám %d$, pokud se rozhodnete naši nabídku přijmout. To stojí za popřemýšlení, ne?\n\n",
    [3] = "Přejete si vzít místo v Nemocnici %s?",
  },
  [7] = {
    [1] = "Vážený/á %s\n\n",
    [2] = "Dobrý den! Ministr zdravotnictví se osobně zajímá, zda nechcete přehodnotit Vaše další působení v této nemocnici. Potvrzujeme, že máte perfektně fungující nemocnici, a proto si myslíme, že by Vám prospěly výzvy nově vznikající nemocnice. Nabízíme Vám startovní investici ve výši %d$.\n\n",
    [3] = "Chtěli byste přijmout tuto pozici v Nemocnici %s?",
  },
  [8] = {
    [1] = "Vážený/á %s\n\n",
    [2] = "Hezký den. Jak lze jednoduše poznat, opravdu stojíme o Vaše zkušenosti s řízením provozu nemocnice. Statisticky jste vybudovali nemocnici lepší než konkurence. Proto bychom Vám osobně chtěli nabídnout další příležitost zazářit. Víme, že Vaši nynější nemocnici jste vybudovali od základů a vypracovali ji k nejlepší v kraji. Chceme Vás proto poprosit o zvážení nabídky vybudování další úplně nové nemocnice. Samozřejmě, má své specifické požadavky a výzvy, ale Vy jste v tomto všem již expert. Nabízíme Vám %d$ na začátek nového projektu.\n\n",
    [3] = "Ujmete se role správce Nemocnice %s? Prosím?",
  },
  [9] = {
    [1] = "Vážený/á %s\n\n",
    [2] = "Předvedli jste, že jste nejlepší správce nemocnice v celé známé historii lékařství. Takový významný úspěch nemůže zůstat bez odměny, takže bychom Vám rádi nabídli místo Vrchního Šéfa Všech Nemocnic. Toto je čestná práce a přichází s platem %d$. Bude Vám uspořádán oslavný průvod a lidé Vám budou vyjadřovat své uznání, kamkoliv půjdete.\n\n",
    [3] = "Díky za všechno, co jste udělali. Ať si pořádně užijete dlouhý napůl-důchod.\n\n",
    [4] = "",
  },
  [10] = {
    [1] = "Vážený/á %s\n\n",
    [2] = "Blahopřejeme k úspěšnému provozu všech nemocnic, ve kterých jste působili. Takový výtečný výkon Vás opravňuje ke svobodě cestovat po celém světě. Je Vám přiznán důchod %d$, navíc limuzína, a přitom vše, co po Vás žádáme, je cestovat od města k městu, setkávat se s lidmi, kteří Vás obdivují, a propagovat práci našich nemocnic.\n\n",
    [3] = "Všichni jsme na Vás pyšní. Není mezi námi nikdo, kdo by se necítil vděčný za Vaši tvrdou práci při zachraňování životů.\n\n",
    [4] = "",
  },
  [11] = {
    [1] = "Vážený/á %s\n\n",
    [2] = "Vaše kariéra byla ukázková, a Vy jste inspirací pro nás všechny. Děkujeme, že jste spravovali tolik nemocnic a v každé si tak dobře vedli. Chtěli bychom Vám darovat doživotní plat %d$, a přitom bychom od Vás chtěli pouze, abyste cestovali oficiálním autem s otevřenou střechou od města k městu a přednášeli veřejnosti o tom, jak jste dosáhli takového úspěchu tak rychle.\n\n",
    [3] = "Jste příkladem pro každého správně smýšlejícího člověka, a to bez výjimky. Všichni na světě Vás považují za přínosného člověka.\n\n",
    [4] = "",
  },
  [12] = {
    [1] = "Vážený/á %s\n\n",
    [2] = "Vaše úspěšná kariéra nejlepšího správce nemocnice od dob Mojžíše se chýlí ke konci. Nicméně, Váš dopad na pohodlný svět lékařství byl tak výrazný, že by Vám Ministerstvo rádo nabídlo plat %d$, jen abyste se objevili jako náš zástupce, tedy zahajovat slavnosti, spouštět lodě a moderovat televizní zábavný program. Celý svět po Vás volá a pro nás všechny by to byla dobrá reklama!\n\n",
    [3] = "Prosím, přijměte tuto pozici. Nebude to těžká práce a poskytneme Vám auto a policejní doprovod kamkoliv budete chtít.\n\n",
    [4] = "",
  },
  custom_level_completed = "Výborně! Dokončili jste všechny úkoly v této vlastní úrovni!",
  dear_player = "Vážený/á %s",
  return_to_main_menu = "Chtěli byste se vrátit do hlavního menu, nebo pokračovat v hraní?",
  campaign_level_completed = "Dobrá práce! Splnili jste úroveň. Ale ještě není konec! Chtěli byste přijmout pozici v nemocnici %s?",
  campaign_level_missing = "Je nám líto, ale zdá se, že následující úroveň této kampaně chybí. (Název: %s)",
  campaign_completed = "Neuvěřitelné! Zvládli jste splnit všechny úrovně. Nyní si můžete oddychnout a začít sepisovat sebechválu na všech fórech na Internetu. Hodně štěstí!",
}
rooms_short = {
  dna_fixer = "Genex 2000",
  psychiatric = "Psychiatrie",
  gps_office = "Kancelář Prak. Lékaře",
  toilets = "Toalety",
  general_diag = "Vyšetřovna",
  hair_restoration = "Sázeč Vlasů",
  corridor_objects = "Objekty Chodby",
  electrolysis = "Oddělení Elektrolýzy",
  scanner = "Skener",
  research_room = "Výzkumná Laboratoř",
  cardiogram = "Kardiogram",
  destroyed = "Zničená",
  reception = "Recepce",
  staffroom = "Místnost pro Zam.",
  ward = "Lůžkové Oddělení",
  jelly_vat = "Klinika Slizu",
  x_ray = "Rentgen",
  inflation = "Hustírna",
  ultrascan = "Ultraskener",
  blood_machine = "Hemogram",
  tongue_clinic = "ORL",
  fracture_clinic = "Ortopedie",
  training_room = "Učebna",
  decontamination = "Oddělení Dekontaminace",
  pharmacy = "Lékárna",
  operating_theatre = "Operační Sál",
}
buy_objects_window = {
  price = "Cena: ",
  choose_items = "Zvolte položky",
  total = "Celkem: ",
}
vip_names = {
  [1] = "Starosta Horních Kotěhůlek",
  [2] = "Karel Schwarzenberg",
  [3] = "Jan Novák, pracovník ve skladu Jednoty Malý Beranov",
  [4] = "Tomáš Marný, zástupný ředitel pojišťovny Neplaťto",
  [5] = "Franta Kocourek",
  [6] = "Karel Gott",
  [7] = "Rada Vacátko",
  [8] = "Karel Brückner",
  [9] = "Aštar Šeran, vedoucí Velké vesmírné flotily",
  [10] = "Marek Vašut, prezident chlapáků",
  health_minister = "Ministr zdravotnictví",
}
fax = {
  vip_visit_query = {
    choices = {
      invite = "Vydat oficiální pozvánku V.I.P.",
      refuse = "Odmítnout s omluvou V.I.P.",
    },
    vip_name = "%s vyjádřil přání navštívit Vaši nemocnici",
  },
  vip_visit_result = {
    telegram = "Telegram!",
    vip_remarked_name = "Po návštěvě Vaší nemocnice, %s poznamenal:",
    remarks = {
      [1] = "To je úžasný špitál! Až zase něco lapnu, hoďte mě semka.",
      [2] = "Tak tomuto říkám nemocnice!",
      [3] = "Máte skvělou nemocnici. A v tom se vyznám, pár jsem jich již navštívil.",
      [4] = "Jak krásně fungující nemocnice. Děkuji za pozvání.",
      [5] = "Hmm. Docela pěkné zdravotnické zařízení, vážně.",
      [6] = "Čas strávený ve vaší okouzlující nemocnici jsem si užil. Dáte si někdo gyros v Taj?",
      [7] = "Mno... viděl jsem i horší. I tak by se hodilo něco vylepšit.",
      [8] = "Ach bože. Nechtěl bych tady skončit, kdyby mi bylo špatně.",
      [9] = "Taková normální nemocnice, abych pravdu řekl. Upřímně, čekal jsem více.",
      [10] = "Proč jsem se s váma vůbec obtěžoval? Bylo to horší než čtyřhodinová opera!",
      [11] = "Jsem znechucen tím, co jsem u vás viděl. Tomu říkáte nemocnice? Spíše popelnice!",
      [12] = "Už mě nebaví být veřejně známý a navštěvovat takové díry jako je ta vaše! Kašlu na to!",
      [13] = "To nebyla skládka? Udělám cokoliv budu moct, aby vám to tu zavřeli!",
      [14] = "Doteď jsem neviděl takto otřesnou nemocnici. Jaká ostuda!",
      [15] = "To je děs! Tomuto jako říkáte nemocnice? S tím se střízlivý nevypořádám.",
      free_build = {
        [1] = "Zařídili jste fakt pěkný špitál! Ale asi to není tak těžké, když nemusíte řešit čísla v bance, co?",
        [2] = "Nejsem žádný ekonom, ale myslím si, že bych tuto nemocnici finančně uřídil taky, jestli si rozumíme...",
        [3] = "Krásně běžící nemocnice. Jen si dávejte bacha na pád burzy! Vlastně... to vás nějak moc netrápí.",
      },
    },
    close_text = "Děkuji za návštěvu nemocnice.",
    cash_grant = "Byl Vám darován peněžní dar ve výši %d.",
    rep_loss = "Vaše reputace tímto značně utrpěla.",
    rep_boost = "Vaše reputace ve společnosti se zlepšila.",
  },
  disease_discovered = {
    can_cure = "Tuto nemoc již umíte vyléčit.",
    close_text = "Byla objevena nová nemoc.",
    need_to_build = "Musíte vybudovat %s, abyste mohli nemoc léčit.",
    need_to_build_and_employ = "Pokud vybudujete %s a zaměstnáte %s, můžete tuto nemoc léčit.",
    need_to_employ = "Zaměstnejte %s, abyste mohli tuto chorobu léčit.",
    discovered_name = "Váš tým objevil novou nemoc. Je to %s",
  },
  diagnosis_failed = {
    choices = {
      send_home = "Poslat pacienta domů.",
      wait = "Nechat pacienta čekat, dokud nepostavíte další diagnostické místnosti.",
      take_chance = "Zkusit možnou léčbu.",
    },
    situation = "Vyčerpali jsme všechny diagnostické procedury na tomto pacientovi a stále si nejsme jisti, co je s ním špatně.",
    what_to_do_question = "Co máme s pacientem dělat?",
    partial_diagnosis_percentage_name = "Existuje %d procentní šance, že jsme správně poznali %s.",
  },
  epidemic_result = {
    fine_amount = "Vláda vyhlásila obecné ohrožení a uděluje Vám pokutu ve výši %d.",
    succeeded = {
      part_1_name = "Hygienický Inspektor slyšel zvěsti, že Vaše zařízení řeší zlý případ %s.",
      part_2 = "Nicméně se mu nepodařilo najít důkazy k potvrzení těchto zpráv.",
    },
    close_text = "Uf.",
    rep_loss_fine_amount = "Noviny si na Vás smlsnou. Vaše reputace tím značně utrpí. Navíc musíte zaplatit pokutu ve výši %d.",
    failed = {
      part_1_name = "Při pokusu o zakrytí faktu, že mají před sebou nakažlivé propuknutí %s",
      part_2 = "Vaši zaměstnanci nemocnice způsobili, že se choroba rozšířila do širokého okolí.",
    },
    compensation_amount = "Vláda se rozhodla Vás odměnit %d jako vyrovnání za škodu, kterou tyto malé lži způsobily dobrému jménu Vaší nemocnice.",
    hospital_evacuated = "Zdravotnická Rada neměla jinou možnost, než evakuovat nemocnici.",
  },
  emergency = {
    cure_not_possible_build = "Potřebujete postavit %s",
    locations = {
      [1] = "Chemickém závodě Spolana Neratovice",
      [2] = "Fakultě technické Univerzity Ústí nad Labem",
      [3] = "Herbicidním zahradnickém centru",
      [4] = "JZD Slušovice",
      [5] = "Cvičebně tanečníků České besedy",
      [6] = "Hospodě Žába a Býk",
      [7] = "Pohřební síni a výčepu Velkého Dejva",
      [8] = "Rychlém občerstvení Taj",
      [9] = "Rafinérii ropné a bahenní Bruntál",
    },
    choices = {
      accept = "Ano. Jsem připraven zvládnout tuto pohotovost. ",
      refuse = "Ne. Odmítám řešit tuto pohotovost.",
    },
    cure_not_possible_employ = "Potřebujete zaměstnat %s",
    free_build = "Pokud budete úspěšní, Vaše reputace se zvýší, pokud ale selžete, bude to mít velký dopad na Vaši reputaci.",
    num_disease_singular = "Je tu 1 osoba s %s a vyžaduje okamžitou pozornost.",
    cure_not_possible_build_and_employ = "Bude potřeba postavit %s a zaměstnat %s",
    bonus = "K dispozici je maximální bonus %d za zvládnutí této pohotovosti. Pokud ale selžete, Vaše reputace bude silně pošramocena.",
    cure_not_possible = "V tuto chvíli nemůžete nemoc léčit.",
    location = "V %s vyhlásili pohotovost. ",
    cure_possible_drug_name_efficiency = "Lék na %s máte vyzkoumaný a je na %d procent účinný.",
    cure_possible = "Máte správné vybavení a dovednosti, takže teoreticky byste pohotovost měli zvládnout.",
    num_disease = "Je tu %d osob s onemocněním %s a vyžadují okamžitou pozornost.",
  },
  epidemic = {
    cover_up_explanation_2 = "Pokud nemocnici Hygienický inspektor navštíví a zjistí, že jste se snažili ututlat epidemii, může proti vám vznést drastická opatření.",
    disease_name = "Vaši doktoři objevili nakažlivý kmen %s.",
    choices = {
      declare = "Vyhlásit Epidemii. Zaplatit pokutu a přijmout zásah do reputace.",
      cover_up = "Pokusit se vyléčit všechny nakažené pacienty ve vymezeném čase a dříve, než kdokoliv nakažený odejde z nemocnice.",
    },
    declare_explanation_fine = "Pokud vyhlásíte epidemii, zaplatíte pokutu %d a vaše reputace utrpí, ale všichni vaši pacienti budou automaticky očkováni.",
    cover_up_explanation_1 = "Na druhou stranu, pokud se pokusíte epidemii ututlat, máte omezený čas na vyléčení všech nakažených pacientů dříve, než dorazí na kontrolu Hygienický inspektor.",
  },
  choices = {
    return_to_main_menu = "Návrat do hlavního menu",
    accept_new_level = "Pokračovat do další úrovně",
    decline_new_level = "Hrát ještě o trochu déle",
  },
  emergency_result = {
    earned_money = "Z maximálního bonusu %d$ jste získali %d$.",
    close_text = "Zavřít.",
    saved_people = "Zachránili jste %d lidí z %d.",
  },
  disease_discovered_patient_choice = {
    what_to_do_question = "Co chcete s pacientem dělat?",
    need_to_employ = "Musíte zaměstnat %s, abyste tuto nemoc uměli zvládnout.",
    can_not_cure = "Tuto chorobu nemůžete zatím vyléčit.",
    need_to_build = "Musíte vybudovat %s, abyste byli schopni nemoc léčit.",
    choices = {
      send_home = "Poslat pacienta domů.",
      wait = "Nechat pacienta chvilku čekat v nemocnici.",
      research = "Poslat pacienta na pitvu do Výzkumné Laboratoře.",
    },
    need_to_build_and_employ = "Pokud vybudujete %s a zaměstnáte %s, můžete nemoc léčit.",
    guessed_percentage_name = "Vaši lékaři museli odhadnout pacientovu nemoc. Je tu %d procentní šance, že je to %s.",
    disease_name = "Váš tým objevil novou nemoc. Je to %s.",
  },
  debug_fax = {
    text2 = "CELKEM %d LIDÍ V NEMOCNICI ZAPSÁNO PROTI %d",
    text7 = "REPUTACE: %d OČEKÁVÁNA %d SNÍŽENÍ %d",
    text9 = "KATASTROFY %d POVOLENO (MĚS) %d (%d)SNÍŽENÍ %d",
    text4 = "FAKTORY  : DOKT %d  SESTRY %d  OBLAST %d  MÍSTNOSTI %d  CENA %d",
    text1 = "NEJLEPŠÍ SKÓRE %d",
    text6 = "NÁSLEDUJÍCÍ FAKTORY JSOU TAKÉ ZAHRNUTY",
    close_text = "Jo, jo, jo!",
    text3 = "ČÍSLA  : DOKT %d  SESTRY %d  OBLAST %d  MÍSTNOSTI %d  CENA %d",
    text5 = "ZISKY : DOKT %d  SESTRY %d  OBLAST %d  MÍSTNOSTI %d  CENA %d PROCENT",
    text8 = "POHODLÍ %d LIDÍ ZVLÁDNUTO %d SNÍŽENÍ O %d",
    text10 = "ÚMRTÍ %d POVOLENO (MĚS) %d (%d) SNÍŽENÍ O %d",
    text11 = "LIDÍ TENTO MĚSÍC %d",
  },
}
insurance_companies = {
  [1] = "RadyBaby a.s.",
  [2] = "Sparta pojišťovna k.s.",
  [3] = "Solidarita s.r.o.",
  [4] = "Zbořil a Pobořil v.o.s.",
  [5] = "Poj. zaměstnanců Bruntál",
  [6] = "Jindřich Zlámal a.s.",
  [7] = "Koncern Pana Baculatého",
  [8] = "Němý a spol. v.o.s.",
  [9] = "Petr Klíč s.r.o.",
  [10] = "Pojišťovna Neplaťto",
  [11] = "Družstevní Pojišťovna",
  out_of_business = "BANKROT",
}
menu_file = {
  save = "    (%1%) ULOŽIT  ",
  load = "    (%1%) NAČÍST  ",
  restart = "    (%1%) RESTARTOVAT  ",
  quit = "    (%1%) ODEJÍT  ",
}
graphs = {
  visitors = "Návštěvníci",
  time_spans = {
    [1] = "1 Rok",
    [2] = "12 Let",
    [3] = "48 Let",
  },
  cures = "Vyléčení",
  wages = "Výplaty",
  deaths = "Úmrtí",
  balance = "Stav účtu",
  money_in = "Příjmy",
  money_out = "Výdaje",
  reputation = "Reputace",
}
staff_list = {
  total_wages = "PLATY CELKEM",
  tiredness = "ÚNAVA",
  morale = "SPOKOJENOST",
  skill = "SCHOPNOSTI",
}
introduction_texts = {
  level14 =
    "Je tu ještě jedna výzva - naprosto nečekané překvapení v podobě další nemocnice. " ..
    "Pokud to tu úspěšně zvládnete, stanete se vítězem všech vítězů. " ..
    "Nemyslete si ale, že to bude lehké, protože vás čeká ten nejtěžší úkol, před jakým jste kdy stanuli. " ..
    "Hodně štěstí!",
  level16 =
    "Jakmile jste diagnostikovali pár pacientů, budete muset pro jejich léčbu postavit různé místnosti léčby a kliniky - doporučujeme začít " ..
    "Lékarnou. Pro provoz Lékárny je třeba ještě zaměstnat Sestru.",
  level15 =
    "To by tak byly základní instrukce ke zprovoznění nemocnice.\n\n" ..
    "Vaši Doktoři budou potřebovat veškerou pomoc s diagnostikou nových pacientů. Můžete jim pomoci " ..
    "postavením dalšího diagnostického zařízení jako např. Vyšetřovny.",
  level18 = "",
  level12 =
    "Nyní máte před sebou opravdu náročnou výzvu. " ..
    "Ohromeni vaším úspěchem, Ministerstvo má pro vás špičkovou práci; chtějí, aby někdo postavil tu nejlepší nemocnici, vydělal obrovské množství penízků a měl neposkvrněnou reputaci. " ..
    "Očekává se, že také koupíte všechny pozemky, které můžete, všechno vyléčíte (a tím myslíme opravdu všechno) a vyhrajete všechna ocenění. " ..
    "Myslíte, že na to máte? " ..
    "Vydělejte 650 000$, vylečte 750 lidí a mějte reputaci alespoň 800, abyste obhájili své správcovské dovednosti.",
  level17 =
    "Malé varování - opravdu si hlídejte vaši reputaci - zkušenosti okolí jsou to, co ovlivní kolik lidí z kraje vloží svůj osud do vašich rukou. " ..
    "Pokud nezabijete příliš mnoho lidí a udržíte je rozumně šťastné, neměli byste mít v této úrovni problémy!\n\n" ..
    "Teď jste v tom sami. Hodně štěstí a tak dále.",
  level4 =
    "Udržte všechny lidi šťastné, zacházejte s nimi jako v rukavičkách a udržte počet úmrtí na absolutním minimu. " ..
    "V sázce je vaše reputace, takže se ujistěte, že ji budete držet tak vysoko, jak je to jen možné. " ..
    "O peníze se moc nestarejte - ty přijdou společně s růstem vaší reputace. " ..
    "Máte také možnost učit Doktory a zlepšit tím jejich schopnosti. " ..
    "Mohli by mít na starost pacienta, který se zdá být méně neprůhledný než ostatní. " ..
    "Musíte dosáhnout reputace alespoň 500.",
  level13 =
    "Vaše jedinečné triky při správě nemocnice neunikly Bezpečnostní Informační Službě. " ..
    "Mají pro vás zvláštní bonus; je tu krysami zamořená nemocnice, která potřebuje účinného Terminátora. " ..
    "Musíte zastřelit tolik krys, kolik můžete, než Údržbáři uklidí všechen bordel. " ..
    "Myslíte, že to zvládnete?",
  level6 =
    "Použijte všechny vaše znalosti k zřízení bezproblémové, dobře spravované nemocnice, která má zdravý příjem a může se vypořádat s čímkoliv, co na ni nemocná veřejnost může hodit. " ..
    "Musíte si uvědomit, že zdejší klima je zvláště vhodné k přenášení bacilů a infekcí. " ..
    "Pokud nebudete vaše zařízení udržovat až puntičkářsky čisté, můžete čelit řadě epidemií mezi pacienty. " ..
    "Ujistěte se, že si vyděláte 150 000$ a že vaše nemocnice má hodnotu přes 140 000$.",
  level5 =
    "Toto bude přelidněná nemocnice, která bude řešit všemožné případy. " ..
    "Vaši Doktoři jsou všichni přímo z medicíny, takže bude zásadní vybudovat učebnu a vyučit si je. " ..
    "Máte pouze tři Primáře, kteří vám pomohou s výukou vašich nezkušených zaměstnanců, takže je udržujte šťastné. " ..
    "Nezapomeňte také, že základy této nemocnice stojí na geologickém zlomu San Robot. " ..
    "Je tu stále hrozící nebezpečí zemětřesení. " ..
    "To může způsobit vážné poškození vašich strojů a narušení hladkého chodu vaší nemocnice. " ..
    "Dostaňte vaši reputaci na cifru 400 a vydřete suprových 50 000$ abyste uspěli. Navíc vylečte 200 pacientů.",
  level8 =
    "Je na vás zřídit tu nejúčinnější a nejefektivnější nemocnici, prací i penězi. " ..
    "Lidé v okolí se tu nemají vůbec špatně, takže z nich vymáčkněte tolik prašulí, kolik jen můžete. " ..
    "Nezapomeňte, léčení lidí je sice hezké, ale daleko hezčí jsou PENÍZE, které to přináší. " ..
    "Nezapomeňte proto své lidi řádně vyprášit. " ..
    "Nasyslete astronomických 300 000$ k dokončení této úrovně.",
  level7 =
    "Zde budete pod pečlivou kontrolou Ministerstva Zdravotnictví, takže se ujistěte, že vaše účty ukazují, že vyděláváte hodně peněz, a že vaše reputace ční vysoko nad okolím. " ..
    "Nemůžeme si dovolit zbytečná úmrtí - z toho dobrý slogan neuděláte. " ..
    "Ujistěte se, že vaši zaměstnanci jsou v nejlepší formě, a že máte veškeré vybavení, které potřebujete. " ..
    "Dostaňte reputaci na výši 600 a vaše konto aspoň na 200 000$.",
  level2 =
    "V této oblasti je široká škála nemocí. " ..
    "Postavte vaši nemocnici, aby zvládla přílivy pacientů, a nevyhýbejte se vybudování Výzkumné Laboratoře. " ..
    "Nezapomeňte udržovat vaše zařízení čisté a zkuste dostat vaši reputaci tak vysoko, jak to jen jde - budete čelit nemocem jako je Ochablý Jazyk, takže potřebujete ORL. " ..
    "Můžete také postavit Kardiogram, aby vám pomohl odhalovat nové nemoci. " ..
    "Obě tyto místnosti musí být vynalezeny předtím, než je budete moci postavit. Také si můžete zakoupit dodatečné parcely pozemků k rozšíření vaší nemocnice - pro toto použijte Mapu města. " ..
    "Miřte k reputaci 300, bankovní bilanci 10 000$ a 40 vyléčeným lidem.",
  level9 =
    "Když jste naplnili bankovní účet Ministerstva a zaplatili novou limuzínu pro samotného Ministra, můžete se vrátit zpět k vytváření pečující, dobře zřízené nemocnice ve prospěch nemocných a potřebných. " ..
    "Můžete očekávat, že se zde objeví spousta různorodých potíží. " ..
    "Pokud ale máte dostatek dobře vyškolených zaměstnanců a místností, nemělo by se jednat o větší problém. " ..
    "Vaše nemocnice musí mít hodnotu přes 200 000$ a budete potřebovat 400 000$ v bance. " ..
    "Cokoliv méně a nebudete moct dokončit úroveň.",
  demo =
    "Vítejte v demo nemocnici!\n\n" ..
    "Bohužel, demo verze obsahuje pouze tuto úroveň. Nicméně je toho více než dost, abyste se na chvilku zabavili! " ..
    "Setkáte se s různými nemocemi, které potřebují různé místnosti k léčbě. Čas od času můžete narazit na pohotovosti. A budete potřebovat vyzkoumat dodatečné místnosti pomocí Výzkumné Laboratoře. " ..
    "Vaším úkolem je vydělat 100 000$, zvýšit hodnotu nemocnice na 70 000$ a reputaci na 700, přičemž musíte vyléčit alespoň 75 % vašich pacientů. " ..
    "Ujistěte se, že vaše reputace nespadne pod 300 a že nezabijete více než 40 % vašich pacientů, jinak prohrajete.\n\n" ..
    "Zlomte vaz! (Ale ne doslova prosím.)",
  level10 =
    "Stejně jako na zvládnutí všech nemocí, které se v této oblasti vyskytují, vás Ministerstvo žádá, abyste strávili nějaký čas soustředěním se na účinnost vašich léků. " ..
    "Z ČasNemoci, Hlídacího Psa Zdravotnictví, se ozývají jisté stížnosti. Tudíž, abyste vypadali dobře, musíte zajistit, že vaše léky jsou mimořádně účinné. " ..
    "Také zajistěte, aby vaše nemocnice nemusela být kárána. Ať ta úmrtnost není příliš vysoká. " ..
    "Malá nápověda: možná byste měli vyhradit prostor pro Kliniku Slizu. " ..
    "Zdokonalte všechny svoje léky na účinnost alespoň 80 procent, mějte reputaci 650 a uložte 500 000$ v bance, abyste vyhráli. ",
  level11 =
    "Dostali jste šanci vybudovat tu nejlepší nemocnici ze všech. " ..
    "Toto je mimořádně prestižní oblast a Ministerstvo by tu rádo vidělo vzorovou nemocnici. " ..
    "Očekáváme, že budete vydělávat velké peníze, získáte vysokou reputaci a zvládnete všechny možné nemoci. " ..
    "Toto je důležitá práce. " ..
    "Musíte se opravdu snažit, abyste to zvládli. " ..
    "Nezapomeňte také, že v oblasti byla zpozorována UFO. Ujistěte se, že vaši zaměstnanci jsou připraveni na nečekané návštěvníky. " ..
    "Vaše nemocnice potřebuje mít hodnotu 240 000$, v bance potřebujete 500 000$ a vaše reputace musí dosahovat alespoň 700.",
  level3 =
    "Tentokrát budete zřizovat nemocnici v zámožné oblasti. " ..
    "Ministerstvo zdravotnictví od vás očekává, že zde zajistíte čistý a zdravý příjem. " ..
    "Především budete muset získat dobrou reputaci, ale jakmile se to tu rozběhne, soustřeďte se co nejvíce na vydělávání peněz. " ..
    "Je tu také možnost výskytu Pohotovostí. " ..
    "To znamená, že přijde najednou velký počet lidí a všichni mají stejnou nemoc. " ..
    "Vyléčení všech v časovém limitu vám zvýší reputaci a přidá velký finanční bonus. " ..
    "Mohou se objevit nemoci jako Králův Komplex. Také byste měli zahrnout do rozpočtu výstavbu Operačního Sálu a u něj i Lůžkového Oddělení. " ..
    "Vydělejte 20 000$ abyste dosáhli na další úroveň.",
  level1 =
    "Vítejte ve vaší první nemocnici!\n\n" ..
    "Rozchoďte to tu umístěním Recepce, vybudováním Kanceláře Praktického Lékaře a najmutím Recepční a Doktora. " ..
    "Pak počkejte, až se objeví příležitost k zisku. " ..
    "Je dobrý nápad postavit Psychiatrii a najmout Doktora s Psychiatrickou kvalifikací. " ..
    "Lékárna a Sestra jsou také často nutné k léčbě vašich pacientů. " ..
    "Dejte si pozor na případy podivné nemoci Nafouknutá Hlava - Hustírna jim pomůže. " ..
    "Musíte vyléčit alespoň 10 lidí a zajistit, že vaše reputace nespadne pod 200.",
}
install = {
  th_directory = "CorsixTH potřebuje kopii datových souborů z původní hry Theme Hospital (nebo alespoň z demoverze), aby mohla běžet. Prosím, použijte okno níže k nalezení instalačního adresáře Theme Hospital.",
  title = "-------------------------------- Nastavení CorsixTH --------------------------------",
  exit = "Odejít",
  ok = "OK",
  cancel = "Zrušit",
}
staff_class = {
  receptionist = "Recepční",
  surgeon = "Chirurg",
  handyman = "Údržbář",
  doctor = "Doktor",
  nurse = "Sestra",
}
menu_charts = {
  bank_manager  = "  (%1%) SPRÁVCE BANKY  ",
  statement     = "  (%1%) BANKOVNÍ VÝPISY  ",
  staff_listing = "  (%1%) SPRÁVA ZAMĚSTNANCŮ  ",
  town_map      = "  (%1%) MAPA MĚSTA  ",
  casebook      = "  (%1%) SEZNAM NEMOCÍ  ",
  research      = "  (%1%) VÝZKUM  ",
  status        = "  (%1%) POSTUP V ÚROVNI  ",
  graphs        = "  (%1%) GRAFY  ",
  policy        = "  (%1%) PRAVIDLA  ",
  machine_menu  = "  (%1%) SPRÁVA STROJŮ  ",
  briefing      = "  ÚVOD DO ÚROVNĚ  ",
  adviser_history = "  (%1%) HISTORIE HLÁŠENÍ  "
}
level_progress = {
  cured_enough_patients = "Vyléčil jste dost svých pacientů, ale k výhře musíte dostat nemocnici do lepšího stavu.",
  hospital_value_enough = "Neklesněte s hodnotou své nemocnice pod %d a k výhře vám postačí dořešit zbylé problémy.",
}
menu_options_volume = {
  [30] = "    30%  ",
  [10] = "    10%  ",
  [90] = "    90%  ",
  [40] = "    40%  ",
  [20] = "    20%  ",
  [50] = "    50%  ",
  [70] = "    70%  ",
  [60] = "    60%  ",
  [100] = "    100%  ",
  [80] = "    80%  ",
}
drug_companies = {
  [1] = "Léky Všech n.f.",
  [2] = "Léky A Alchymie s.p.",
  [3] = "Nespolknutelná Pilulka v.o.s.",
  [4] = "Heřman Dobromyslný s.r.o.",
  [5] = "Placebo a.s.",
}
options_window = {
  caption = "Nastavení",
  option_off = "Vypnuto",
  option_on = "Zapnuto",
  language = "Jazyk hry",
  back = "Zpět",
  folder = "Umístění složek",
  customise = "Přizpůsobit",
  capture_mouse = "Zachytávat myš v okně hry",
  hotkey = "Klávesové zkratky",
  option_enabled = "Povoleno",
  option_disabled = "Zakázáno",
  check_for_updates = "Kontrola aktualizací",
  right_mouse_scrolling = "Scrolling myší",
  right_mouse_scrolling_option_middle = "Prostřední tlač. myši",
  right_mouse_scrolling_option_right = "Pravé tlač. myši",
  autosave_frequency = "Frekvence auto. uložení",
  sound = "Zvuk",
}
graphics_window = {
  fullscreen = "Celá obrazovka",
  ui_scale = "Měřítko UI",
  width = "Šířka",
  height = "Výška",
  option_on = "Zapnuto",
  option_off = "Vypnuto",
  apply = "Použít",
  cancel = "Zrušit",
}
audio_window = {
  audio = "Zvuky",
  jukebox = "Jukebox",
  back = "Zpět",
  announcement_volume = "Hlasitost hlasatelky",
  caption = "Nastavení zvuku",
  default_midi_api = "Výchozí (software)",
  default_midi_port = "Výchozí",
  midi_api = "MIDI API",
  midi_port = "MIDI port",
  music_volume = "Hlasitost hudby",
  sound_volume = "Hlasitost zvuků",
  soundfont = "SoundFont",
  soundfont_location_caption = "Vyberte soundfont (%1%)",
}
folders_window = {
  new_th_location = "Zde můžete vybrat novou instalační adresář Theme Hospital. Jakmile jej zvolíte, hra bude restartována.",
  theme_hospital_install = "Data TH",
  audio_music = "MP3",
  savegames = "Uložené hry",
  music_location = "Vyberte adresář s hudbou, která bude hrát ve hře.",
  caption = "Umístění složek",
  screenshots = "Snímky obrazovky",
  unicode_font = "Písmo",
  back = "Zpět",
  savegames_location = "Vyberte adresář, kam budou ukládány vaše hry.",
  screenshots_location = "Vyberte adresář, kam budou ukládány snímky obrazovky.",
}
font_location_window = {
  caption = "Zvolte písmo (%1%)"
}
multiplayer = {
  everyone_failed = "Nikdo nesplnil poslední cíl. Všichni tedy s chutí do práce!",
  players_failed = "Tito hráči nezvládli splnit poslední cíl:",
}
disease_discovered_patient_choice = {
  need_to_employ = "K léčbě musíte zaměstnat %s.",
}
menu_options_wage_increase = {
  deny = "    ZAMÍTNOUT",
  grant = "    VYHOVĚT",
}
hotkey_window = {
  ingame_scroll_left = "Posun kamery doleva",
  ingame_panel_research_alt = "Výzkum",
  ingame_recallPosition_6 = "6",
  button_accept = "Potvrdit",
  ingame_panel_casebook_alt = "Sez. nemocí",
  ingame_loadMenu = "Načíst hru",
  ingame_patient_gohome = "Poslat pacienta domů",
  ingame_recallPosition_0 = "10",
  ingame_storePosition_0 = "10",
  ingame_panel_bankStats = "Bankovní výpisy",
  caption_main = "Nastavení klávesových zkratek",
  ingame_zoom_in_more = "Přiblížit více",
  ingame_panel_hireStaff = "Najmout zaměstnance",
  button_recallPosKeys = "Přepnout na nastavenou pozici kamery",
  ingame_zoom_in = "Přiblížit",
  panel_generalInGameKeys = "Zkratky ve hře",
  ingame_toggleSounds = "Vypnout/zapnout zvuky",
  ingame_poopLog = "Vypsat log",
  ingame_panel_casebook = "Sez. nemocí",
  global_screenshot = "Snímek obrazovky",
  panel_altPanelKeys = "Náhradní klávesy",
  ingame_toggleAdvisor = "Vypnout/zapnout poradce",
  global_connectDebugger = "Debugger",
  ingame_quickSave = "Rychlé uložení hry",
  ingame_scroll_up = "Posun kamery nahoru",
  global_exitApp = "Ukončit program",
  global_resetApp = "Restartovat program",
  panel_toggleKeys = "Zkratky vypnutí/zapnutí",
  button_back = "Zpět",
  global_stop_movie_alt = "Vypnout všechna videa",
  ingame_scroll_right = "Posun kamery vpravo",
  ingame_toggleInfo = "Vypnout/zapnout info",
  global_cancel = "Zrušit",
  ingame_gamespeed_slowest = "Nejpomalejší",
  ingame_storePosition_8 = "8",
  panel_scrollKeys = "Posouvání kamery",
  button_defaults = "Resetovat na výchozí",
  ingame_storePosition_2 = "2",
  global_runDebugScript = "Spustit skript pro ladění",
  ingame_recallPosition_3 = "3",
  ingame_panel_editRoom = "Upravit místnost",
  ingame_panel_policy = "Pravidla",
  ingame_recallPosition_8 = "8",
  ingame_quitLevel = "Odejít z úrovně",
  ingame_jukebox = "Jukebox",
  global_releaseMouse = "Uvolnit kurzor (přestat zachytávat)",
  ingame_storePosition_9 = "9",
  ingame_recallPosition_9 = "9",
  ingame_pause = "Pozastaveno",
  ingame_panel_map_alt = "Mapa města",
  ingame_scroll_down = "Posun kamery dolů",
  panel_storePosKey = "Uložit pozici kamery",
  ingame_recallPosition_7 = "7",
  global_showLuaConsole = "Lua konzole",
  ingame_recallPosition_4 = "4",
  ingame_saveMenu = "Uložit hru",
  ingame_gamespeed_slower = "Pomalejší",
  panel_globalKeys = "Zkratky v celém programu",
  ingame_storePosition_5 = "5",
  ingame_openFirstMessage = "Úvod do úrovně",
  panel_miscInGameKeys = "Další zkratky",
  ingame_zoom_out_more = "Oddálit více",
  ingame_showCheatWindow = "Nabídka cheatů",
  ingame_panel_staffManage = "Správa zaměstnanců",
  ingame_gamespeed_max = "Max rychlost",
  ingame_showmenubar = "Zobrazit horní lištu",
  ingame_gamespeed_speedup = "Zrychlit",
  ingame_panel_townMap = "Mapa města",
  panel_recallPosKeys = "Přepnout na pozici kamery",
  ingame_recallPosition_2 = "2",
  ingame_panel_research = "Výzkum",
  global_confirm_alt = "Potvrdit",
  ingame_toggleMusic = "Vypnout/zapnout hudbu",
  panel_zoomKeys = "Zkratky přiblížení kamery",
  ingame_panel_casebook_alt02 = "Sez. nemocí",
  global_cancel_alt = "Zrušit",
  ingame_toggleAnnouncements = "Vypnout/zapnout oznámení",
  ingame_storePosition_7 = "7",
  button_cancel = "Zrušit",
  ingame_zoom_out = "Oddálit",
  ingame_panel_status = "Postup v úrovni",
  ingame_storePosition_4 = "4",
  global_fullscreen_toggle = "Celá obrazovka",
  ingame_panel_bankManager = "Správce banky",
  ingame_setTransparent = "Zprůhlednit stěny",
  ingame_restartLevel = "Restartovat úroveň",
  panel_gameSpeedKeys = "Zkratky rychlosti hry",
  panel_debugKeys = "Zkratky pro vývojáře",
  ingame_panel_furnishCorridor = "Vybavit chodbu",
  ingame_panel_buildRoom = "Postavit místnost",
  ingame_storePosition_1 = "1",
  global_confirm = "Potvrdit",
  ingame_scroll_shift = "Rychlejší posun",
  ingame_recallPosition_1 = "1",
  ingame_panel_charts = "Grafy",
  button_toggleKeys = "Přenastavit klávesy",
  ingame_gamespeed_thensome = "A ještě o trochu víc",
  ingame_quickLoad = "Rychlé načtení hry",
  ingame_recallPosition_5 = "5",
  global_window_close_alt = "Zavřít okno",
  ingame_storePosition_6 = "6",
  ingame_rotateobject = "Otočit objekt",
  ingame_poopStrings = "Vypsat text. řetězce",
  caption_panels = "Zkratky panelů (výzkum, grafy)",
  ingame_storePosition_3 = "3",
  ingame_gamespeed_normal = "Normální",
  button_gameSpeedKeys = "Zkratky rychlosti hry",
  ingame_reset_zoom = "Obnovit výchozí přiblížení",
  panel_storePosKeys = "Uložit pozici kamery",
  ingame_panel_machineMenu = "Správa strojů",
  ingame_toggleTransparent = "Vypnout/zapnout průhlednost stěn",
  ingame_panel_adviserHistory = "Historie hlášení",
  ingame_sellPickedUpItem = "Prodat předmět",
}
update_window = {
  caption = "Vyšla nová verze CorsixTH!",
  new_version = "Nová verze:",
  current_version = "Nainstalovaná verze:",
  download = "Chci novou verzi",
  ignore = "Prozatím ignorovat",
}
customise_window = {
  enable_avg_contents = "Objekty navíc",
  option_on = "Zapnuto",
  allow_user_actions_while_paused = "Stavět při pozastavení",
  option_off = "Vypnuto",
  play_intro = "Přehrát úvodní video",
  caption = "Další nastavení",
  back = "Zpět",
  movies = "Videa",
  alien_dna_only_by_emergency = "Pacienti s Mimozem. DNA",
  disable_fractured_bones_females = "Pacientky se Zlom. Kostmi",
  remove_destroyed_rooms = "Odstranění zničené místnosti",
  alien_dna_only_by_emergency_on = "Pouze pohotovosti",
  enable_announcer_subtitles= "Titulky hlasatelky",
  enable_screen_shake = "Třes obrazovky",
  machine_menu_button = "Tlačítko Správy strojů",
  disable_fractured_bones_females_off = "Muži i ženy",
  disable_fractured_bones_females_on = "Pouze muži",
  alien_dna_only_by_emergency_off = "Standardní pacienti",
}
accessibility_window = {
  zoom_speed = "Rychlost přibližování",
  scrollspeed = "Rychlost kamery",
  shift_scrollspeed = "Rychlost kamery se shiftem",
}
custom_campaign_window = {
  caption = "Vlastní kampaň",
  start_selected_campaign = "Spustit kampaň",
  duplicates_warning = "%d kampaní se stejnými jmény bylo skryto (nesmějí mít stejná jména).",
}
warnings = {
  levelfile_variable_is_deprecated = "Upozornění: Úroveň '%s' obsahuje starý formát definice nastavení. " ..
                                     "Proměnná '%LevelFile' byla změněna na '%MapFile'. Prosím, kontaktujte autora této úrovně.",
  newersave = "Pozor! Snažíte se spustit hru z novější verze CorsixTH. Nedoporučujeme pokračovat z důvodu možné nestability hry. Na vlastní riziko.",
}
map_editor_window = {
  pages = {
    paste = "Vložit oblast",
    camera_3 = "Kamera 3",
    hedgerow = "Živý plot",
    delete_wall = "Smazat zdi",
    road = "Silnice",
    parcel_7 = "Parcela 7",
    pond = "Jezírka",
    heliport_3 = "Heliport 3",
    outside = "Vnější prostory",
    parcel_3 = "Parcela 3",
    helipad = "Přistávací plocha",
    parcel_1 = "Parcela 1",
    heliport_4 = "Heliport 4",
    parcel_6 = "Parcela 6",
    foliage = "Zeleň",
    parcel_2 = "Parcela 2",
    parcel_5 = "Parcela 5",
    parcel_4 = "Parcela 4",
    parcel_0 = "Parcela 0",
    north_wall = "Severní zdi",
    inside = "Vnitřní prostory",
    parcel_9 = "Parcela 9",
    heliport_2 = "Heliport 2",
    parcel_8 = "Parcela 8",
    camera_4 = "Kamera 4",
    camera_1 = "Kamera 1",
    camera_2 = "Kamera 2",
    west_wall = "Západní zdi",
    heliport_1 = "Heliport 1",
    parcel = "Parcela %d",
    set_parcel_tooltip = "Vepište číslo a potvrďte Enterem.",
    set_parcel = "Nastavit č. parcely",
  },
  checks = {
    spawn_points_and_path = "Varování: Pacienti se nemohou dostat do nemocnice. Potřebují políčka 'Silnice' nebo šedá políčka 'Vnějších prostor' na okraji mapy a nepřerušenou cestu z těchto políček až ke dveřím nemocnice."
  },
}
save_map_window = {
  new_map = "Nová mapa",
  caption = "Uložit mapu (%1%)",
  save_button = "Uložit",
  missing_filename = "Prosím, napište jméno nové uložené mapy, nebo vyberte mapu, kterou chcete přepsat.",
}
menu_player_count = {
  players_1 = "  1 HRÁČ  ",
  players_2 = "  2 HRÁČI  ",
  players_3 = "  3 HRÁČI  ",
  players_4 = "  4 HRÁČI  ",
}

autosave_frequency = {
  daily = "Denně",
  monthly = "Měsíčně",
  weekly = "Týdně",
}

menu_debug_overlay_blocking_off_areas = {
  choice_1 = "  ZCELA ZAKÁZÁNO  ",
  choice_2 = "  ČÁSTEČNĚ POVOLENO  ",
  choice_3 = "  ZCELA POVOLENO  ",
}

adviser_history = {
  close = "Zavřít",
  message = "Zpráva",
}

subtitles = {
  alien001 = "Šedý kód! Útok z kosmu!",
  alien002 = "Marťani právě přistáli, pomoc!",
  alien003 = "Ve vesmíru nejsme sami! V této budově také ne!",
  alien004 = "Žádáme mimozemšťany, aby moc nerušili pořádek v nemocnici!",
  alien005 = "Marťani, zapište se do knihy návštěv.",
  cheat001 = "Ředitel nemocnice podvádí!",
  cheat002 = "Pozor! Nemocnici řídí podvodníček!",
  cheat003 = "Podvůdky! Podvůdky!",
  emerg001 = "Hlášení pro zaměstnance: šourají se pacienti s Nahromaděním Zlatých Žil.",
  emerg002 = "Hlášení pro zaměstnance: ženou se sem lidé s Hnačkou.",
  emerg003 = "Hlášení pro zaměstnance: přicházejí TV Osobnosti.",
  emerg004 = "Hlášení pro zaměstnance: přicházejí pacienti se Silnou Rýmičkou.",
  emerg005 = "Hlášení pro zaměstnance: přicházejí pacienti se Zlomenými Kostmi.",
  emerg006 = "Hlášení pro zaměstnance: blíží se pacienti s Neviditelností.",
  emerg007 = "Hlášení pro zaměstnance: přicházejí pacienti s Nafouknutými hlavami.",
  emerg008 = "Hlášení pro zaměstnance: blíží se pacienti s Chlupatidou.",
  emerg009 = "Hlášení pro zaměstnance: přicházejí pacienti s Královým Komplexem.",
  emerg010 = "Hlášení pro zaměstnance: přicházejí Vážně Osvícení pacienti.",
  emerg011 = "Hlášení pro zaměstnance: blíží se pacienti s Ochablým jazykem.",
  emerg012 = "Hlášení pro zaměstnance: přicházejí pacienti s Plešatostí.",
  emerg013 = "Hlášení pro zaměstnance: přicházejí pacienti s Extrémním Svěděním.",
  emerg014 = "Hlášení pro zaměstnance: blíží se pacienti se Slizitidou.",
  emerg015 = "Hlášení pro zaměstnance: pomalu přicházejí pacienti se Spánkovou Nemocí.",
  emerg016 = "Hlášení pro zaměstnance: cítíme příchod pacientů s Odraženými Větry.",
  emerg017 = "Hlášení pro zaměstnance: blíží se pacienti se Zpocenými Dlaněmi.",
  emerg018 = "Hlášení pro zaměstnance: přicházejí pacienti s Nečekaným Otokem.",
  emerg019 = "Hlášení pro zaměstnance: přicházejí pacienti se Shnilými Vnitřnostmi.",
  emerg020 = "Hlášení pro zaměstnance: blíží se pacienti s Mimozemskou DNA.",
  emerg021 = "Hlášení pro zaměstnance: přicházejí pacienti s Těhotenstvím.",
  emerg022 = "Hlášení pro zaměstnance: nepozorovaně přicházejí pacienti s Průhledností.",
  emerg023 = "Hlášení pro zaměstnance: blíží se pacienti s Přebytečnými Žebry.",
  emerg024 = "Hlášení pro zaměstnance: přicházejí pacienti s Ledvinovými Fazolemi.",
  emerg025 = "Hlášení pro zaměstnance: smutně přicházejí pacienti se Zlomeným Srdcem.",
  emerg026 = "Hlášení pro zaměstnance: blíží se pacienti s Roztrženými Uzlinkami.",
  emerg027 = "Hlášení pro zaměstnance: slyšíme příchozí pacienty s Nakažlivým Smíchem.",
  emerg028 = "Hlášení pro zaměstnance: přicházejí pacienti se Zvlněnými Kotníky.",
  emerg029 = "Hlášení pro zaměstnance: blíží se pacienti s Chronickými Chlupy v Nose.",
  emerg030 = "Hlášení pro zaměstnance: přicházejí pacienti s Afrofií.",
  emerg031 = "Hlášení pro zaměstnance: přicházejí pacienti s Falešnou Krví.",
  emerg032 = "Hlášení pro zaměstnance: slyšíme příchod pacientů s Žaludečními Výstřelky.",
  emerg033 = "Hlášení pro zaměstnance: blíží se pacienti s Železnými Plícemi.",
  emerg034 = "Hlášení pro zaměstnance: přicházejí pacienti s Žulovými Kameny.",
  epid001 = "Vyhlašujeme stav epidemie!",
  epid002 = "Hlášení pro zaměstnance: epidemie!",
  epid003 = "Poplach, epidemie!",
  epid004 = "Varování!",
  epid005 = "Konec epidemie, poplach odvolán.",
  epid006 = "Epidemie je pod kontrolou.",
  epid007 = "Epidemie zajištěna.",
  epid008 = "Stav epidemie odvolán.",
  machwarn = "*Alarm stroje*",
  maint004 = "Údržbář vyžadován na opravu Kráječe.",
  maint005 = "Prosím, údržbář na Rentgen.",
  maint006 = "Údržbář k opravě Genexu 2000 prosím.",
  maint007 = "Vyžadována revize Sázeče vlasů.",
  maint008 = "Prosím, údržbář k opravě Elektrolyzéru.",
  maint009 = "Vyžadována revize Formy na sliz.",
  maint010 = "Vyžadována údržba Kardiogramu.",
  maint011 = "Prosím, údržbář k opravě diagnostických strojů.",
  maint012 = "Prosím, údržbář na Oddělení Dekontaminace.",
  maint013 = "Vyžadujeme údržbáře u Hustilky.",
  maint014 = "Údržbář vyžadován na Ortopedii.",
  maint015 = "Prosím, vyžadován údržbář na Hemogramu.",
  maint016 = "Údržbář na Ultraskener! Hned!",
  quake001 = "Poplach! Hlášeno zemětřesení.",
  quake002 = "Poplach! Blíží se zemětřesení.",
  quake003 = "Pozor! Výstraha před zemětřesením.",
  quake004 = "Pozor! Přichází zemětřesení.",
  rand001 = "Bílý pohotovostní telefon.",
  rand002 = "Doktor Jekyll na psychiatrii prosím.",
  rand003 = "V nemocnici nekuřte, prosím.",
  rand005 = "Žádáme pacienty, aby neumírali na chodbách.",
  rand006 = "Kýchání i kašlání viry šíří na potkání.",
  rand008 = "Vzkaz pro pacienty: požadovány stravenky.",
  rand009 = "Vzkaz pro pacienty: požadovány kreditky.",
  rand010 = "Tiše prosím, pacientům není dobře.",
  rand012 = "Žádáme pacienty, aby zvraceli s mírou.",
  rand013 = "Pozor: Toto je upozornění.",
  rand016 = "Pacienti jsou zde na vlastní riziko.",
  rand017 = "Žádáme nepříčetné pacienty, aby byli co nejtišší.",
  rand018 = "Žádáme pacienty o trpělivost.",
  rand019 = "Prosíme pacienty, aby čekali tiše.",
  rand021 = "Prosíme, udržujte čistotu.",
  rand022 = "Skládky jsou proti řádu nemocnice.",
  rand024 = "Pacienti, prosím, nechte si své bacily pro sebe.",
  rand025 = "Žádáme pacienty o nachystání stravenek.",
  rand026 = "Žádáme pacienty o nachystání kreditek.",
  rand027 = "Pacienti těsně před smrtí mají přednost.",
  rand028 = "Prosím, tvořte uspořádané fronty.",
  rand029 = "Koukněte i na další hry od Bullfrog.",
  rand030 = "Zákaz lelkování.",
  rand031 = "Zákaz nepořádku.",
  rand032 = "Zákaz zvracení.",
  rand033 = "Připomínáme zaměstnancům, odpočívejte často.",
  rand034 = "Dnes v akci: sázení vlasů za polovic.",
  rand035 = "Milostpáni Burke a Hare k zadnímu východu prosím.",
  rand036 = "Prosíme, nekrmte zdejší havěť, děkujeme!",
  rand037 = "Žádáme pacienty, aby úpěli potichu, děkujeme!",
  rand040 = "Poplach! Odpadková bomba!",
  rand041 = "Už mě štve hlásit, chci jít domů.",
  rand044 = "Žádáme osoby na chodbách, aby nebyly nemocné.",
  rand045 = "Doktor Lecter nechť se hlásí ostraze, doktor Lecter k ostraze.",
  rand046 = "Vaše zvuková karta funguje.",
  reqd001 = "Doktor na Kardiogram prosím.",
  reqd002 = "Doktor na Skener prosím.",
  reqd003 = "Psychiatr do ordinace prosím.",
  reqd004 = "Sestra na Ortopedii prosím.",
  reqd005 = "Doktor vyžadován na ORL.",
  reqd006 = "Potřebujeme doktora na Hemogramu.",
  reqd007 = "Doktor na Ultrasken prosím.",
  reqd008 = "Praktický lékař do ordinace.",
  reqd009 = "Sestra na Lůžkové oddělení prosím.",
  reqd010 = "Žádáme dva chirurgy na Operační sál.",
  reqd011 = "Na Operačním sále stále chybí jeden chirurg.",
  reqd012 = "Sestra do lékárny prosím.",
  reqd013 = "Některý lékař na Rentgen prosím.",
  reqd014 = "Doktor vyžadován na Hustilce.",
  reqd015 = "Doktor na Genex 2000.",
  reqd016 = "Chybí lékař na Sázečce vlasů.",
  reqd017 = "Profesor do Učebny prosím.",
  reqd019 = "Doktor na Oddělení Elektrolýzy prosím.",
  reqd020 = "Prosím, některý doktor na Kliniku Slizu.",
  reqd021 = "Doktor na Vyšetřovnu.",
  reqd023 = "Výzkumník požadován ve Výzkumné Laboratoři.",
  reqd024 = "Lékař vyžadován na Oddělení Dekontaminace.",
  sack001 = "Lékař vyhozen.",
  sack002 = "Lékař odchází.",
  sack003 = "Lékař na odchodu.",
  sack004 = "Sestra odchází.",
  sack005 = "Sestra už odchází.",
  sack006 = "Vyhozený údržbář odchází pryč.",
  sack007 = "Recepční byla odejita.",
  sack008 = "Recepční odchází.",
  sack009 = "Zaměstnanec byl přeplacen konkurencí.",
  sack010 = "Lékař byl přeplacen konkurencí.",
  sorry001 = "Omlouváme se za nepořádek na chodbách.",
  sorry002 = "Mrzí nás příliš nízké teploty.",
  sorry003 = "Omlouváme se za přetopené prostory.",
  sorry004 = "Odpusťte nám teplotní nepohodlí, nefungují radiátory.",
  sorry005 = "Žaludeční nevolnosti, dávejte pozor, kam šlapete.",
  sorry006 = "Údržbáři, zvratkový poplach na chodbách.",
  vip001 = "Ale pozor, do nemocnice vešla celebrita.",
  vip002 = "VIP nás obšťastnilo svojí návštěvou.",
  vip003 = "Celebrita je u nás na návštěvě.",
  vip004 = "VIP se prochází nemocnicí.",
  vip005 = "Je mezi námi celebrita.",
  vip008 = "Náměstek ministra v nemocnici.",
}












-------------------------------------------------------------------------------
--   Multiplayer (network play): the room, game options, auctions, bots and the rest
--   of the multiplayer windows. Translated from english.lua; the keys
--   missing here show in English.
-------------------------------------------------------------------------------
hotkey_window.ingame_mp_chat = "Chat pro více hráčů"
hotkey_window.ingame_mp_next_hospital = "Další nemocnice (MP)"
hotkey_window.ingame_mp_own_hospital = "Vlastní nemocnice (MP)"
main_menu.multiplayer = "Multiplayer"
map_editor_window.pages.camera_n = "Kamera %d"
map_editor_window.pages.heliport_n = "Heliport %d"
map_editor_window.pages.player = "Hráč %d"
menu.map_size = "VELIKOST MAPY"
menu_map_size.size = "  NOVÁ MAPA %d x %d  "
menu_player_count.players_5 = "  5 HRÁČŮ  "
menu_player_count.players_6 = "  6 HRÁČŮ  "
menu_player_count.players_7 = "  7 HRÁČŮ  "
menu_player_count.players_8 = "  8 HRÁČŮ  "
multiplayer_window.add_assistant_short = "+ Přidat pomocníka"
multiplayer_window.add_bot = "čeká se na hráče... (klikněte: přidat bota)"
multiplayer_window.ask_amount = "Částka: $%d"
multiplayer_window.ask_asked = "Požádáno. Čeká se na odpověď."
multiplayer_window.ask_balance_line = "Zůstatek hráče: $%d."
multiplayer_window.ask_button = "Požádat"
multiplayer_window.ask_caption = "Požádat hráče %s o peníze"
multiplayer_window.ask_decline = "Odmítnout"
multiplayer_window.ask_declined_note = "Hráč %s vám odmítl poslat $%d."
multiplayer_window.ask_line = "%s vás žádá o $%d."
multiplayer_window.ask_money = "Požádat hráče"
multiplayer_window.ask_no_money_asker_note = "Hráč %s vám nemohl zaplatit."
multiplayer_window.ask_no_money_note = "Nemůžete zaplatit $%d."
multiplayer_window.ask_pay = "Zaplatit $%d"
multiplayer_window.ask_sent_note = "Požádali jste o $%d hráče %s. Čeká se na odpověď."
multiplayer_window.ask_staff_caption = "Žádost od hráče %s"
multiplayer_window.ask_staff_line = "Hráč %s vás žádá o tohoto zaměstnance:"
multiplayer_window.ask_staff_for_line = "Pro hráče %s, místnost %s:"
multiplayer_window.ask_staff_send = "Poslat"
multiplayer_window.ask_staff_keep = "Nechat si"
multiplayer_window.ask_staff_sent_note = "Požádali jste hráče %s o: %s. Čeká se na odpověď."
multiplayer_window.ask_staff_declined_note = "Hráč %s si nechává: %s."
multiplayer_window.ask_staff_button = "Vyžádat si"
multiplayer_window.ask_staff_price_banner = "ZAPLATÍ VÁM: $%d, jen pokud ho pošlete"
multiplayer_window.ask_staff_confirm_free = "Požádat hráče %s, ať vám pošle zaměstnance %s, zdarma?"
multiplayer_window.ask_staff_confirm_price = "Požádat hráče %s, ať vám pošle zaměstnance %s za $%d? Zaplatíte, jen pokud ho pošle."
multiplayer_window.assistant_named = "%s (pomocník hráče %s)"
multiplayer_window.assistant_starting = "spouští se..."
multiplayer_window.assistant_no = "ne"
multiplayer_window.assistant_yes = "ano"
multiplayer_window.assistants_caption = "Pomocník"
multiplayer_window.auction_back = "Zpět na dražbu"
multiplayer_window.auction_bid = "Příhoz $%d"
multiplayer_window.auction_borrow_tooltip = "Půjčit si $5,000 od banky"
multiplayer_window.auction_close = "Zavřít"
multiplayer_window.auction_dropped = "Odstoupili jste."
multiplayer_window.auction_going_once = "Po prvé..."
multiplayer_window.auction_going_twice = "Po druhé..."
multiplayer_window.auction_leader = "Nejvyšší nabídka: $%d, %s"
multiplayer_window.auction_leading = "Vedete. Počkejte na ostatní."
multiplayer_window.auction_loan = "$%d, půjčka $%d"
multiplayer_window.auction_loan_note = "Banka vám půjčila $%d na zaplacení pozemku %d."
multiplayer_window.auction_loan_tooltip = "Váš zůstatek a půjčka u banky"
multiplayer_window.auction_no_money = "Nemáte na další příhoz."
multiplayer_window.auction_no_money_loan = "Nemáte na další příhoz: půjčte si tlačítkem + dole."
multiplayer_window.auction_not_paid = "Pozemek %d nebyl prodán: hráč %s nemohl zaplatit svou nabídku $%d."
multiplayer_window.auction_not_sold = "Pozemek %d nebyl prodán."
multiplayer_window.auction_out = "venku"
multiplayer_window.auction_pass = "Odstoupit"
multiplayer_window.auction_paused = "Během dražby hra stojí."
multiplayer_window.auction_price = "Cena $%d, každý příhoz o $%d více"
multiplayer_window.auction_repay_tooltip = "Splatit $5,000 z půjčky"
multiplayer_window.auction_sold = "Pozemek %d prodán hráči %s za $%d."
multiplayer_window.auction_started = "%s chce pozemek %d. Mohou ho chtít i další hráči, proto jde do dražby."
multiplayer_window.auction_title = "Dražba pozemku: %d"
multiplayer_window.auction_wants = "%s chce koupit vyznačený pozemek."
multiplayer_window.auction_bid_more = "Každé přihození je o $%d víc."
multiplayer_window.auction_winning = "Vítězná nabídka"
multiplayer_window.auction_wait = "Probíhá dražba, vyčkejte..."
multiplayer_window.auction_watching = "Váš pozemek s touto parcelou nesousedí."
multiplayer_window.auctions_all = "Všechny"
multiplayer_window.auctions_caption = "Dražby pozemků"
multiplayer_window.auctions_near = "Sporné"
multiplayer_window.auctions_none = "Vypnuto"
multiplayer_window.back = "Zpět"
multiplayer_window.back_to_lobby = "Zpět do lobby"
multiplayer_window.bot_named = "%s (%s)"
multiplayer_window.bot_remove = "   klik: odebrat"
multiplayer_window.bot_kind_easy = "lehký bot"
multiplayer_window.bot_kind_normal = "normální bot"
multiplayer_window.bot_kind_hard = "těžký bot"
multiplayer_window.bot_menu_easy = "Lehký"
multiplayer_window.bot_menu_normal = "Normální"
multiplayer_window.bot_menu_hard = "Těžký"
multiplayer_window.bot_starting = "bot se spouští..."
multiplayer_window.caption = "Multiplayer"
multiplayer_window.cert_changed_help = "Certifikát serveru %s není ten, který si hra pamatovala z minulého připojení. Buď byl server znovu nastaven, nebo je mezi vámi a serverem někdo další. Hra se nepřipojila. Pokud víte, že server má nový certifikát, smažte jeho řádek ze souboru %s a připojte se znovu."
multiplayer_window.chat_private_in = "%s (vám): %s"
multiplayer_window.chat_private_out = "Pro %s: %s"
multiplayer_window.chat_team_in = "%s (týmu): %s"
multiplayer_window.chat_team_out = "Týmu: %s"
multiplayer_window.chat_to = "Pro %s:"
multiplayer_window.chat_to_all = "Všem:"
multiplayer_window.chat_to_team = "Týmu:"
multiplayer_window.chat_to_allies = "Spojencům:"
multiplayer_window.chat_allies_in = "%s (spojencům): %s"
multiplayer_window.chat_allies_out = "Spojencům: %s"
multiplayer_window.choose_level_first = "Nejdřív vyberte úroveň nebo uloženou hru."
multiplayer_window.clear_destroyed_room = "Odklidit zničenou místnost za $%d? Místo pak bude volné pro něco jiného."
multiplayer_window.colour_names[1] = "Žlutá"
multiplayer_window.colour_names[2] = "Červená"
multiplayer_window.colour_names[3] = "Fialová"
multiplayer_window.colour_names[4] = "Bílá"
multiplayer_window.colour_names[5] = "Zelená"
multiplayer_window.colour_names[6] = "Modrá"
multiplayer_window.colour_names[7] = "Tyrkysová"
multiplayer_window.colour_names[8] = "Černá"
multiplayer_window.connect = "Připojit"
multiplayer_window.connecting = "Připojování k %s..."
multiplayer_window.continue_save = "Pokračovat: %s"
multiplayer_window.continuing = "uloženo %s"
multiplayer_window.create = "Vytvořit"
multiplayer_window.data_mismatch_help = "Soubory Theme Hospital na tomto serveru pocházejí z jiného vydání hry než ty vaše (liší se úrovně i mapy pro více hráčů), takže by se hry s oběma vydáními rozcházely. Nastavte v CorsixTH stejné vydání, jaké má server (Možnosti, Možnosti složek, Umístění Theme Hospital), například verzi z GOG, a připojte se znovu."
multiplayer_window.demo_not_supported = "Používáte demoverzi Theme Hospital. Tento server spouští každou hru ze své vlastní kopie plné hry, kterou demoverze neumí otevřít. Chcete-li hrát online, nastavte v OpenTH plnou hru (GOG, Steam, aplikace EA nebo původní CD) v Možnosti, Možnosti složek, Umístění Theme Hospital, a připojte se znovu."
multiplayer_window.disconnect = "Odpojit"
multiplayer_window.download = "Stáhnout %s z GitHubu"
multiplayer_window.emergency_refused = "Odmítnutí pohotovosti stálo nemocnici %d reputace."
multiplayer_window.encrypted = "Šifrované spojení (TLS)"
multiplayer_window.every_plot_auctioned = "všechny pozemky v dražbě"
multiplayer_window.game_options = "Možnosti hry"
multiplayer_window.get_version = "Stáhnout verzi hry, kterou má server (%s)"
multiplayer_window.goal_limit = "limit:"
multiplayer_window.goal_other.balance = "%s: zůstatek (%s $%d), nyní $%d"
multiplayer_window.goal_other.num_cured = "%s: vyléčení pacienti (%s %d), zatím %d"
multiplayer_window.goal_other.percentage_cured = "%s: vyléčení pacienti (%s %d%%), nyní %d%%"
multiplayer_window.goal_other.percentage_killed = "%s: zemřelí pacienti (%s %d%%), nyní %d%%"
multiplayer_window.goal_other.reputation = "%s: reputace (%s %d), nyní %d"
multiplayer_window.goal_other.value = "%s: hodnota nemocnice (%s $%d), nyní $%d"
multiplayer_window.goal_target = "cíl:"
multiplayer_window.goals_done = "splněno"
multiplayer_window.goals_failed_other = "Nemocnice hráče %s nesplnila cíle této úrovně. Pomozte jí vzpamatovat se do konce příštího roku (penězi nebo personálem), jinak prohraje celý tým."
multiplayer_window.goals_failed_team = "Vaše nemocnice nesplnila cíle této úrovně. Napravte to do konce příštího roku, jinak prohraje celý tým. Ostatní hráči vám mohou poslat peníze nebo personál."
multiplayer_window.goals_failing = "selhává"
multiplayer_window.goals_open = "-"
multiplayer_window.goals_reached_loan = "Vaše nemocnice splňuje všechny cíle této úrovně, ale stále dluží bance $%d. Splaťte půjčku (klikněte dole na své peníze) a cíle se vám započítají."
multiplayer_window.goals_reached_other = "Nemocnice hráče %s splnila cíle této úrovně. Zbývá ještě: %s."
multiplayer_window.goals_reached_team = "Vaše nemocnice splnila cíle této úrovně! Zbývá ještě: %s."
multiplayer_window.goals_recovered = "Nemocnice hráče %s už u cílů této úrovně neselhává."
multiplayer_window.helpers_off = "Spojenečtí boti stavějí: ne"
multiplayer_window.helpers_on = "Spojenečtí boti stavějí: ano"
multiplayer_window.hold_left = "Hra pokračuje nejpozději za %s."
multiplayer_window.hold_win = "Čeká se, až hráč %s odpoví na fax..."
multiplayer_window.hold_ready = "Připraveni: %s"
multiplayer_window.hold_reading = "Ještě čtou: %s"
multiplayer_window.hold_press_x = "Až budete připraveni, klikněte na X."
multiplayer_window.hold_read_on = "Jste připraveni. Můžete číst dál."
multiplayer_window.ask_research_line = "Hráč %s by od vás chtěl koupit tento výzkum:"
multiplayer_window.ask_research_free_line = "Hráč %s vás žádá o tento výzkum, zdarma:"
multiplayer_window.ask_research_price_line = "ZAPLATÍ VÁM: $%d, jakmile přijmete."
multiplayer_window.ask_research_sell = "PRODÁVÁM tyto výzkumné poznatky za $%d"
multiplayer_window.ask_research_share = "SDÍLÍM tyto výzkumné poznatky"
multiplayer_window.ask_research_keep = "NECHÁVÁM SI tyto výzkumné poznatky"
multiplayer_window.ask_research_sent_note = "Požádali jste hráče %s o výzkum. Čeká se na odpověď."
multiplayer_window.ask_research_declined_note = "Hráč %s si svůj výzkum nechává."
multiplayer_window.menu_chat_history = "  HISTORIE CHATU  "
multiplayer_window.chat_history_caption = "Historie chatu"
multiplayer_window.chat_history_all = "Všechny zprávy"
multiplayer_window.chat_history_players = "Jen hráči"
multiplayer_window.chat_history_empty = "Zatím nikdo nic nenapsal."
menu_options_minimap = {
  show = "  ZOBRAZIT  ",
  bottom_left = "  VLEVO DOLE  ",
  top_left = "  VLEVO NAHOŘE  ",
  top_right = "  VPRAVO NAHOŘE  ",
  bottom_right = "  VPRAVO DOLE  ",
}
multiplayer_window.is_ready = "připraven"
multiplayer_window.join = "Vstoupit"
multiplayer_window.keep_playing = "Hrát dál"
multiplayer_window.kick_player = "Vyhodit hráče %s z místnosti"
multiplayer_window.move_to_hospital = "Přesunout se do nemocnice %d (výměna s %s)"
tooltip.multiplayer_window.move_hospital = "Pravé tlačítko: přesunout se do nemocnice, kterou hraje bot"
multiplayer_window.kicked = "%s, majitel místnosti, vás z místnosti vyhodil."
multiplayer_window.leave = "Opustit místnost"
multiplayer_window.level = "Úroveň %d"
multiplayer_window.level7_breakthrough = "Lékařský průlom: %s jako první vyzkoumal: %s. Odměna $%d."
multiplayer_window.level7_breakthrough_bonus = "Bonus za průlom"
multiplayer_window.level7_job_fair = "Veletrh práce je otevřen: tento měsíc jsou na seznamu k zaměstnání specialisté."
multiplayer_window.level7_job_fair_soon = "Příští měsíc se otevře veletrh práce: na seznamu k zaměstnání budou chirurgové, psychiatři, výzkumníci a primáři. Kdo dřív přijde, ten dřív mele."
multiplayer_window.level7_quarter = "Žebříček ministerstva zdravotnictví: nejvíce pacientů tento čtvrtrok vyléčil %s (%d) a získává reputaci."
multiplayer_window.level7_race_bonus = "Bonus za závodní pohotovost"
multiplayer_window.level7_race_emergency = "Závodní pohotovost: každá nemocnice dostane nyní stejnou pohotovost. Kdo první zachrání všechny pacienty, získá $%d a reputaci."
multiplayer_window.level7_race_won = "%s jako první zachránil všechny pacienty závodní pohotovosti a získává $%d."
multiplayer_window.level7_rat_bounty = "Odměna za krysy"
multiplayer_window.level7_trick_of_month = "Trik měsíce: %s stojí do konce měsíce poloviční cenu."
multiplayer_window.level7_truce_over = "Příměří skončilo: špinavé triky lze od teď kupovat (MULTIPLAYER > ŠPINAVÉ TRIKY)."
multiplayer_window.level_chosen = "Úroveň %d: %s, počet hráčů až %d"
multiplayer_window.level_intro_6 = "Pohotovost! Nemocnice v tomto městě přijímají každý případ, který vrtulník dopraví. V prvním roce přilétá čtyřikrát za měsíc, k vašim nemocnicím postupně: od února případy nafouknutých hlav a psychiatrie (a pár pro lékárnu), od května případy pro operační sál, od června ochablé jazyky a zlomené kosti. V květnu dostane každá nemocnice pacienty s ochablým jazykem, takže si ORL vyzkoumejte včas. Odmítnutí pohotovosti stojí reputaci, ale ztráty pacientů se tu odpouštějí víc než jinde a pacienty z pohotovosti můžete poslat do nemocnice kamaráda, který je umí vyléčit. Dokud pohotovosti trvají, chodí méně pacientů sama; od druhého roku jich přibývá a každé dva až tři měsíce se přes všechny nemocnice přežene epidemie. Krysám se tu také líbí. Najímejte primáře, dokud to jde: od devátého měsíce hledají práci jen rezidenti. K výhře potřebuje každá nemocnice reputaci 550, $60,000 v bance, 150 vyléčených pacientů, úspěšnost léčby 40 procent a hodnotu nemocnice uvedenou ve Zprávě o postupu."
multiplayer_window.level_intro_7 = "Bez slitování. Každá nemocnice v tomto městě chce být nejlepší a žádná nehraje fér. Do března platí příměří; pak se špinavé triky odemykají měsíc po měsíci: nejdřív útoky krys, pomlouvačné kampaně a rozbité bojlery, od června zlí údržbáři, epidemie a špionáž, od září vynucené pohotovosti a lovci hlav a od druhého roku nejsilnější stupeň každého triku. Každý měsíc se jeden trik prodává za půl ceny, nemocnice, která je nejvíc pozadu, platí za všechny polovinu a vedoucí o polovinu víc. Stojí za to bojovat o veletrhy práce: v dubnu, říjnu, příštím dubnu a příštím říjnu přivedou na seznam k zaměstnání chirurgy, psychiatry, výzkumníky a primáře, kdo dřív přijde, ten dřív mele. V srpnu, únoru a v dalším srpnu dostane každá nemocnice najednou stejnou pohotovost a kdo první zachrání všechny pacienty, získá $10,000 a reputaci. Kdo jako první objeví rentgen, skener nebo krevní stroj, získá také $10,000 (ukradené plány se nepočítají) a každý čtvrtrok získá reputaci nemocnice, která vyléčila nejvíc pacientů. Krysy poslané soupeřem vynesou za každou zastřelenou $100. Stroje se tu opotřebují rychleji a město otřesou čtyři zemětřesení, každé silnější než to předchozí. K výhře potřebuje nemocnice reputaci 650, $150,000 v bance, 300 vyléčených pacientů, úspěšnost léčby 55 procent a hodnotu nemocnice uvedenou ve Zprávě o postupu. Pro čtyři hráče je město mapou od Matrofttu."
multiplayer_window.level_intro_8 = "Team Town, mapa od Matrofttu, je určena pro hru dva proti dvěma: čtyři nemocnice stojí uprostřed města po dvojicích, spoluhráči vedle sebe, a na všech stranách je spousta pozemků na prodej. Dejte kamarády do stejného týmu a závoďte proti druhé dvojici. K výhře potřebuje každá nemocnice reputaci 650, $100,000 v bance, 200 vyléčených pacientů, úspěšnost léčby 50 procent a hodnotu nemocnice uvedenou ve Zprávě o postupu. Pro dva nebo tři hráče se hraje na mapě jiného města."
multiplayer_window.level_intro_9 = "Křižovatka, mapa od Matrofttu, má místo pro osm: město je rozdělené do tří řad po třech, s osmi nemocnicemi, které už mají zdi, kolem čtyř malých pozemků na prodej uprostřed, kde se cesty kříží. Čtyři rohové nemocnice jsou o něco větší. Se čtyřmi hráči nebo méně se obsadí jen rohy a ostatní nemocnice jsou také na prodej. Pacienti přicházejí ze všech okrajů města. K vítězství potřebuje každá nemocnice reputaci 650, 150 000 $ v bance, 300 vyléčených pacientů, úspěšnost léčby 55 procent a hodnotu nemocnice uvedenou ve Zprávě o pokroku."
multiplayer_window.level_intro_everest = "Mount Everest. Šest čtvrtí leží na úpatí nejvyšší hory světa, tři severně od starého městského náměstí a tři jižně od něj, všechny uspořádané stejně. Každý hráč začíná s nemocnicí v jedné čtvrti; pět menších budov kolem ní je na prodej, stejně jako čtyři velké budovy u náměstí a čtyři domy na něm, takže počítejte s tím, že se budete o pozemky přetahovat se sousedy v dražbách. Hora je neklidná: první čtyři roky otřese údolím každé čtyři měsíce zemětřesení, každý rok o něco silnější, takže ať mají údržbáři pořád co dělat. Každé zemětřesení strhne na svazích laviny: deset dní po hlavním otřesu přicházejí do každé nemocnice zranění horolezci, po silnějším zemětřesení víc, takže udělejte místo v čekárnách. Až zemětřesení skončí, přivede horolezecká sezóna každý duben a říjen zhruba sto pacientů navíc. Najímejte primáře, dokud to jde. Lékařská univerzita v údolí nepřežije první rok a od druhého roku do konce třetího hledají práci jen rezidenti; školicí místnost rozhodne. Místnosti a výzkum sahají do 9. úrovně kampaně: vše kromě opravny DNA a želatinové kádě. K vítězství potřebuje každá nemocnice reputaci 800, 400 000 $ v bance, 1 000 vyléčených pacientů, úspěšnost léčby 60 procent a hodnotu nemocnice uvedenou ve Zprávě o pokroku. Se dvěma až čtyřmi hráči se obsadí rohové čtvrti a ostatní počáteční nemocnice jsou také na prodej."
multiplayer_window.level_intro_specialists = "Specialists je hra pro tři nemocnice, které spolupracují vedle sebe v jedné ulici. Každá nemocnice má svou roli. Mysl najímá psychiatry, Tělo najímá chirurgy a Laboratoř najímá výzkumníky; lékaři bez specializace a veškerý ostatní personál jsou pro všechny. Místnosti, které je třeba vyzkoumat, jsou rozdělené mezi role, takže každá nemocnice zkoumá jen své a ostatní dostává od spoluhráčů. Posílejte si navzájem výzkum a specialisty a posílejte si pacienty, které nedokážete léčit. Vylepšovat to, co už máte, můžete vždycky. Od západu na východ jsou nemocnice Mysl, Tělo a Laboratoř, v pořadí barev hráčů; každý se svou roli dozví první den. Hra potřebuje všechny tři nemocnice v kooperaci: zaplňte prázdná místa boty. Vyhráváte společně, když všechny tři nemocnice mají reputaci 700, 200 000 $ v bance, 300 vyléčených pacientů, úspěšnost léčby 55 procent a hodnotu nemocnice uvedenou ve Zprávě o pokroku."
multiplayer_window.specialists_role_mind = "Mysl (psychiatři)"
multiplayer_window.specialists_role_body = "Tělo (chirurgové)"
multiplayer_window.specialists_role_lab = "Laboratoř (výzkumníci)"
multiplayer_window.specialists_your_role = "Role vaší nemocnice v týmu: %s. Jen vy můžete zkoumat tyto místnosti: %s. Ostatní specialisty najmout nemůžete: požádejte o ně spoluhráče a posílejte jim, co potřebují."
multiplayer_window.specialists_team = "Váš tým: %s. Vyměňujte si s nimi výzkum a personál a posílejte jim pacienty, které nedokážete léčit."
multiplayer_window.specialists_not_yours = "Tohle může vyzkoumat jen nemocnice vašeho týmu s rolí %s. Požádejte o to spoluhráče."
multiplayer_window.triage_need_players = "Úroveň chce 3-5 nemocnic v kooperaci: přidejte boty"
multiplayer_window.level_intro_triage = "Triage je hra pro tři až pět nemocnic, které spolupracují v jednom areálu. Přední nemocnice u hlavní silnice dostává všechny nové pacienty. Staví Kanceláře Praktického Lékaře a diagnostické místnosti, najímá doktory bez specializace a nikoho neléčí: jakmile má pacient diagnózu, dojde sám do zadní nemocnice, která má místnost pro jeho léčbu. Zadní nemocnice stojí na dvou stranách: psychiatrie na západě, chirurgie na východě. Vyléčení pacienti a úspěšnost léčby se počítají za celý tým: 150 vyléčených pacientů na každou nemocnici a úspěšnost léčby 55 procent. Každá nemocnice navíc potřebuje reputaci 700, 150 000 $ v bance a hodnotu nemocnice uvedenou ve Zprávě o pokroku. Přední nemocnice nikoho neléčí, takže její reputace sama neroste: ostatní jí mohou dát část své. Zemětřesení přicházejí v dubnu, srpnu a prosinci, kolem třináctého: každé pošle do přední nemocnice najednou 70 až 80 zraněných a malý otřes na ně upozorní 12 dní předem. Každé další zemětřesení přinese o 5 procent více zraněných než to předchozí."
multiplayer_window.triage_you_front = "Jste přední nemocnice: všichni noví pacienti přicházejí k vám. Stavte Kanceláře Praktického Lékaře a diagnostické místnosti, žádné místnosti k léčení, a najímejte doktory bez specializace: s diagnózou jde každý pacient sám dál do nemocnice, která ho vyléčí."
multiplayer_window.triage_you_back = "Jste zadní nemocnice. Pacienti k vám přicházejí s diagnózou z přední nemocnice. Léčíte v těchto místnostech: %s. Postavte je a k tomu Místnost pro Zaměstnance a Toalety."
multiplayer_window.triage_your_twin = "%s léčí stejné nemoci jako vy: každý pacient jde k tomu z vás, kdo má místnost a méně pacientů."
multiplayer_window.triage_quake = "Zemětřesení! %d zraněných míří do přední nemocnice %s."
multiplayer_window.triage_going = "Jde do: %s"
multiplayer_window.triage_not_yours = "Vaše nemocnice nestaví místnosti, ke kterým tohle patří: staví je jiná nemocnice vašeho týmu."
multiplayer_window.level_everest_season = "Horolezecká sezóna začala! Tento měsíc sestoupí z hory do každé nemocnice asi %d horolezců, navíc k obvyklým pacientům."
multiplayer_window.level_everest_avalanche = "Zemětřesení strhlo na hoře laviny! Během příštích deseti dnů sestoupí do každé nemocnice asi %d zraněných horolezců, navíc k obvyklým pacientům."
multiplayer_window.level_everest_university_warning = "Hrozná zpráva: Lékařská univerzita v údolí se zřítila. Dlouho nebude promovat žádný lékař a od nového roku budou ve všech nemocnicích hledat práci jen rezidenti. Najměte teď primáře a specialisty, které potřebujete, a postavte školicí místnost."
multiplayer_window.level_everest_juniors_only = "Už nejsou k najmutí žádní vystudovaní lékaři: dokud se neotevře nová Lékařská univerzita, hledají práci jen rezidenti. Vyškolte je ve své školicí místnosti."
multiplayer_window.level_everest_doctors_back = "Nová Lékařská univerzita otevřela své brány. Vystudovaní lékaři a primáři zase hledají práci."
multiplayer_window.level_rats_notice = "Krysy! Do nemocnice se dostalo hejno krys. Klikejte na ně a střílejte je dřív, než se v odpadcích rozmnoží."
multiplayer_window.level_slack_tongue_warning = "Z celého města hlásí případy ochablého jazyka. V květnu dostane každá nemocnice pacienty s ochablým jazykem: do té doby vyzkoumejte ORL."
multiplayer_window.level_won_end = "Vyhráli jste úroveň. Dobrá práce!"
multiplayer_window.levels_caption = "Úrovně"
multiplayer_window.levels_choose = "Vybrat úroveň %d"
multiplayer_window.levels_events = "UDÁLOSTI: %s"
multiplayer_window.levels_from_campaign = "Místnosti, nemoci a výzkum jako v: %s (úroveň kampaně %d)."
multiplayer_window.levels_goal_balance = "$%s v bance"
multiplayer_window.levels_goal_cure_rate = "Úspěšnost %d%%"
multiplayer_window.levels_goal_cured = "%d vyléčených"
multiplayer_window.levels_goal_reputation = "Reputace %d"
multiplayer_window.levels_goal_value = "Hodnota +$%s"
multiplayer_window.levels_goals = "K výhře:"
multiplayer_window.levels_legend = "Barevné: výchozí pozemky. Šedé: na prodej."
multiplayer_window.levels_map_by = "Autor mapy: %s"
multiplayer_window.levels_map_players = "Mapa pro %d hráče"
multiplayer_window.levels_money = "Peníze: $%s"
multiplayer_window.levels_no_map = "Tato mapa není ve vašich datech Theme Hospital."
multiplayer_window.levels_several = "Více nemocnic"
multiplayer_window.levels_shared = "Jedna společná nemocnice"
multiplayer_window.levels_shared_note = "Úroveň kampaně %d: jedna nemocnice, kterou stavějí všichni společně, s cíli z kampaně."
multiplayer_window.load_caption = "Načíst hru pro více hráčů"
multiplayer_window.load_game = "Načíst MP hru"
multiplayer_window.loading = "NAČÍTÁNÍ..."
multiplayer_window.locked = "  (heslo)"
multiplayer_window.looking_at = "Pohled na %s"
multiplayer_window.measuring = "Měří se připojení..."
multiplayer_window.megabytes = "%s MB"
multiplayer_window.menu_caption = "  MULTIPLAYER  "
multiplayer_window.menu_chat = "  POSLAT ZPRÁVU (%1%)  "
multiplayer_window.menu_colours = "  BARVY HRÁČŮ  "
multiplayer_window.menu_colours_all = "  LIDÉ VŠECH HRÁČŮ  "
multiplayer_window.menu_colours_off = "  VYPNUTO  "
multiplayer_window.menu_bot_chat = "  CHAT BOTŮ  "
multiplayer_window.menu_bot_chat_all = "  VŠE  "
multiplayer_window.menu_bot_chat_auto = "  BEZ TLACHÁNÍ OD 3 BOTŮ  "
multiplayer_window.menu_bot_chat_useful = "  BEZ TLACHÁNÍ  "
multiplayer_window.menu_bot_chat_off = "  VYPNUTO  "
multiplayer_window.menu_assistant = "  POMOCNÍK  "
multiplayer_window.menu_assistant_build = "  STAVÍ ODDĚLENÍ  "
multiplayer_window.menu_assistant_corridor = "  ZAŘIZUJE CHODBY  "
multiplayer_window.menu_assistant_hire = "  NAJÍMÁ PERSONÁL (NAD 75 %)  "
multiplayer_window.menu_assistant_replace = "  NAHRAZUJE PERSONÁL LEPŠÍM  "
multiplayer_window.menu_assistant_faxes = "  ODPOVÍDÁ NA FAXY  "
multiplayer_window.menu_assistant_loan = "  SPLÁCÍ ÚVĚR  "
multiplayer_window.menu_assistant_auctions = "  PŘIHAZUJE V AUKCÍCH  "
multiplayer_window.menu_assistant_plots = "  KUPUJE POZEMKY  "
multiplayer_window.menu_assistant_research = "  URČUJE PRIORITY VÝZKUMU  "
multiplayer_window.menu_assistant_heating = "  NASTAVUJE TOPENÍ  "
multiplayer_window.assistant_no_building = "Podle herních voleb této hry boti v nemocnici hráče nestavějí."
multiplayer_window.new_game_caption = "Začít novou hru"
multiplayer_window.plot_give_sold_line = "Prodá se s pozemkem: místnosti %d, předměty %d."
multiplayer_window.plot_offer_rooms_line = "Jeho místnosti a předměty se nejdřív prodají: pozemek dostanete prázdný."
multiplayer_window.plot_handover_closing_note = "Pozemek %d: jeho místnosti se zavírají. Pozemek změní majitele, jakmile z nich všichni odejdou."
multiplayer_window.plot_handover_sold_note = "Pozemek %d: prodáno místností %d a předmětů %d za $%d."
multiplayer_window.menu_colours_others = "  LIDÉ OSTATNÍCH HRÁČŮ  "
multiplayer_window.menu_players = "  HRÁČI  "
multiplayer_window.menu_research = "  SDÍLET VÝZKUM  "
multiplayer_window.menu_team_staff = "  ZAMĚSTNANCI SPOLUHRÁČŮ  "
multiplayer_window.menu_sabotage = "  ŠPINAVÉ TRIKY  "
multiplayer_window.menu_trade = "  OBCHOD S OSTATNÍMI HRÁČI  "
multiplayer_window.mode_competitive = "Závod: každý sám za sebe"
multiplayer_window.mode_coop = "Spolupráce: vyhrajeme všichni"
multiplayer_window.mode_mixed = "Závod týmů"
multiplayer_window.mode_shared = "Jedna společná nemocnice"
multiplayer_window.mode_teams = "Závod dvou týmů"
multiplayer_window.mode_teamshared = "Závod týmových nemocnic"
multiplayer_window.money_received = "Peníze od: %s"
multiplayer_window.money_received_note = "Hráč %s vám poslal $%d."
multiplayer_window.money_sent = "Peníze poslány: %s"
multiplayer_window.mp_level = "%s (pro více nemocnic: úroveň %d)"
multiplayer_window.name = "Vaše jméno"
multiplayer_window.new_room = "Nová místnost"
multiplayer_window.no_auctions = "bez dražeb"
multiplayer_window.no_helper_building = "boti nestavějí"
multiplayer_window.no_rooms = "Zatím žádné místnosti. Vytvořte jednu dole."
multiplayer_window.no_sharing = "bez sdílení"
multiplayer_window.no_socket = "Tato verze nemá podporu sítě (chybí LuaSocket)."
multiplayer_window.no_tricks = "bez triků"
multiplayer_window.not_encrypted = "Nešifrováno"
multiplayer_window.not_encrypted_build = "Nešifrováno: tato hra nemá LuaSec"
multiplayer_window.not_encrypted_server = "Nešifrováno: tento server nemá certifikát"
multiplayer_window.not_ready = "nepřipraven"
multiplayer_window.offer_ability = "Schopnost: %d%%"
multiplayer_window.offer_accept = "Přijmout"
multiplayer_window.offer_accept_pay = "Zaplatit $%d"
multiplayer_window.offer_accept_price = "Přijmout a zaplatit $%d"
multiplayer_window.offer_accepted_note = "Hráč %s přijal: %s."
multiplayer_window.offer_accepted_price_note = "Hráč %s přijal: %s, za $%d."
multiplayer_window.offer_caption = "Nabídka od hráče %s"
multiplayer_window.offer_decline = "Odmítnout"
multiplayer_window.offer_declined_note = "Hráč %s odmítl: %s."
multiplayer_window.offer_free_banner = "ZDARMA: za tohoto zaměstnance se neplatí"
multiplayer_window.offer_gone_note = "%s už není k dispozici."
multiplayer_window.offer_happy = "Spokojenost: %d%%"
multiplayer_window.offer_health = "Zdraví: %d%%"
multiplayer_window.offer_illness = "Nemoc: %s"
multiplayer_window.offer_job = "Profese: %s"
multiplayer_window.offer_later = "Později"
multiplayer_window.offer_no_money_note = "Nemáte na $%d, které se chtějí za: %s."
multiplayer_window.offer_no_money_sender_note = "Hráč %s nemohl zaplatit cenu za: %s."
multiplayer_window.offer_no_skills = "Zvláštní dovednosti: žádné"
multiplayer_window.offer_not_diagnosed = "Zatím nevyšetřen (hotovo %d%%)"
multiplayer_window.offer_patient_known = "pacient s nemocí: %s"
multiplayer_window.offer_patient_line = "Hráč %s vám posílá pacienta:"
multiplayer_window.offer_patient_unknown = "nevyšetřený pacient"
multiplayer_window.offer_price_banner = "CENA: $%d, platí se jen při přijetí"
multiplayer_window.offer_price_line = "CENA: $%d. Žádá se za tohoto zaměstnance."
multiplayer_window.offer_raise = "Žádá zvýšení platu"
multiplayer_window.offer_sent_note = "Nabídnuto (%s) hráči %s. Čeká se na odpověď."
multiplayer_window.offer_sent_price_note = "Nabídnuto (%s) hráči %s za $%d. Čeká se na odpověď."
multiplayer_window.offer_show = "Ukázat"
multiplayer_window.offer_skills = "Zvláštní dovednosti: %s"
multiplayer_window.offer_staff_line = "Hráč %s vám nabízí zaměstnance:"
multiplayer_window.offer_tired = "Únava: %d%%"
multiplayer_window.offer_wage = "Plat: $%d měsíčně"
multiplayer_window.options_close = "Zavřít"
multiplayer_window.options_host_only = "Tohle mění jen hostitel."
multiplayer_window.options_off_line = "Možnosti: %s"
multiplayer_window.other_build = "  (jiná verze hry)"
multiplayer_window.owner_mark = " (hostitel)"
multiplayer_window.password = "Heslo"
multiplayer_window.password_clear = "Nešifrováno: heslo se pošle jako prostý text. Klikněte znovu pro odeslání."
multiplayer_window.patient_arrived_note = "Dorazil pacient, kterého poslal hráč %s."
multiplayer_window.patient_on_the_way = "Poslán: %s"
multiplayer_window.places[1] = "1."
multiplayer_window.places[2] = "2."
multiplayer_window.places[3] = "3."
multiplayer_window.places[4] = "4."
multiplayer_window.places[5] = "5."
multiplayer_window.places[6] = "6."
multiplayer_window.places[7] = "7."
multiplayer_window.places[8] = "8."
multiplayer_window.player_away_note = "Hráč %s odešel: jeho nemocnice se nepočítá do cílů týmu, dokud se nevrátí (stejná místnost, stejné jméno)."
multiplayer_window.player_back_note = "Hráč %s je zpět: jeho nemocnice se do cílů týmu zase počítá."
multiplayer_window.player_away_bots_note = "Hráč %s odešel: jeho nemocnici vede jeho asistent, dokud se nevrátí (stejná místnost, stejné jméno)."
multiplayer_window.player_back_bots_note = "Hráč %s je zpět a vede svou nemocnici zase sám."
multiplayer_window.hire_gone = "Tento uchazeč už na seznamu není. Tady je další."
multiplayer_window.hire_taken_by = "Tohoto uchazeče právě najal hráč %s. Tady je další."
multiplayer_window.player_joined_game = "%s se připojil(a) ke hře."
multiplayer_window.player_rejoined_game = "%s se vrátil(a) do hry."
multiplayer_window.player_line = "%s%s   %s ms   %s"
multiplayer_window.players = "%d hráčů"
multiplayer_window.players_balance = "Zůstatek"
multiplayer_window.players_behind = "%d hodin pozadu"
multiplayer_window.players_caption = "Hráči"
multiplayer_window.players_goals = "Cíle"
multiplayer_window.players_hospital = "Nemocnice"
multiplayer_window.players_left = "opustil hru"
multiplayer_window.players_ms = "%d ms"
multiplayer_window.players_name = "Hráč"
multiplayer_window.players_note = "Ping: průměr za posledních 10 sekund. Hodnota: hodnota nemocnice (cíl úrovně)."
multiplayer_window.players_ping = "Ping"
multiplayer_window.players_playing = "hraje"
multiplayer_window.players_quiet = "bez odpovědi %d s"
multiplayer_window.players_reputation = "Rep."
multiplayer_window.players_status = "Stav"
multiplayer_window.players_team = "Tým"
multiplayer_window.players_value = "Hodnota"
multiplayer_window.players_waiting = "Čeká se na seznam ze serveru..."
multiplayer_window.players_you = "vy"
multiplayer_window.plot_bought_transaction = "Země od hráče %s (pozemek %d)"
multiplayer_window.plot_give_button = "Nabídnout pozemek"
multiplayer_window.plot_give_cancel = "Zrušit"
multiplayer_window.plot_give_caption = "Předat pozemek %d"
multiplayer_window.plot_give_free = "Cena: zdarma"
multiplayer_window.plot_give_hint = "Předat tento pozemek spojenci, zdarma nebo za cenu"
multiplayer_window.plot_auction_hint = "Tento pozemek půjde do aukce, když na něj kliknete"
multiplayer_window.plot_buy_hint = "Bez aukce: koupíte ho hned"
multiplayer_window.plot_auction_question = "Opravdu chcete zahájit aukci o tento pozemek? Přihazuje se od $%d."
multiplayer_window.plot_buy_question = "Opravdu chcete koupit tento pozemek za $%d?"
multiplayer_window.plot_give_none = "Není komu pozemek předat."
multiplayer_window.plot_give_offered = "Nabídnuto. Pozemek změní majitele, pokud druhý hráč přijme."
multiplayer_window.plot_give_price = "Cena: $%d"
multiplayer_window.plot_give_to = "Kterému spojenci:"
multiplayer_window.plot_given_transaction = "Země hráči %s (pozemek %d)"
multiplayer_window.plot_offer_accepted_note = "Hráč %s přijal pozemek %d."
multiplayer_window.plot_offer_accepted_price_note = "Hráč %s přijal pozemek %d za $%d."
multiplayer_window.plot_offer_declined_note = "Hráč %s odmítl pozemek %d."
multiplayer_window.plot_offer_free_line = "ZDARMA: za tento pozemek se neplatí."
multiplayer_window.plot_offer_gone_note = "Nabídka pozemku %d je neplatná: situace se změnila."
multiplayer_window.plot_offer_line = "Hráč %s vám nabízí pozemek %d (%d polí země)."
multiplayer_window.plot_offer_no_money_note = "Nemáte na požadovaných $%d za pozemek %d."
multiplayer_window.plot_offer_no_money_sender_note = "Hráč %s neměl na pozemek %d."
multiplayer_window.plot_offer_price_line = "CENA: $%d, platí se jen při přijetí."
multiplayer_window.plot_offer_sent_note = "Pozemek %d byl nabídnut hráči %s jako dar. Čeká se na odpověď."
multiplayer_window.plot_offer_sent_price_note = "Pozemek %d byl nabídnut hráči %s za $%d. Čeká se na odpověď."
multiplayer_window.plot_received_note = "Pozemek %d je nyní váš, od hráče %s."
multiplayer_window.plot_sell_hint = "Prodat tento pozemek zpět bance (musí být prázdný)"
multiplayer_window.plot_sell_question = "Chcete tento pozemek prodat? Dostanete zpět $%d."
multiplayer_window.plot_sold_note = "Pozemek %d byl prodán zpět bance za $%d."
multiplayer_window.plot_sold_others_note = "Hráč %s prodal pozemek %d zpět. Je znovu na prodej."
multiplayer_window.plot_sold_transaction = "Pozemek %d prodán zpět"
multiplayer_window.race_and = " a "
multiplayer_window.race_failing = "Vaše nemocnice nesplnila cíle této úrovně. Napravte to do konce příštího roku, jinak vypadnete ze závodu."
multiplayer_window.race_failing_other = "Hráč %s nesplnil cíle této úrovně; vypadne ze závodu, pokud je nesplní ani příští rok."
multiplayer_window.race_left_end = "Opustili jste závod. Ostatní hrají dál o další místa."
multiplayer_window.race_out[1] = "Špatné zprávy."
multiplayer_window.race_out[2] = "Vaše nemocnice nesplnila cíle této úrovně dva roky po sobě: vypadáváte ze závodu na %s místě."
multiplayer_window.race_out[3] = "Do vaší nemocnice už nepřijdou noví pacienti. Vrátit se do lobby, nebo sledovat ostatní?"
multiplayer_window.race_out_other = "Hráč %s nesplnil cíle dva roky po sobě a vypadl ze závodu (%s místo)."
multiplayer_window.race_out_short = "venku"
multiplayer_window.race_over[1] = "Závod skončil. Konečné pořadí:"
multiplayer_window.race_over[2] = "Vrátit se do lobby, nebo hrát dál?"
multiplayer_window.race_over_won = "Gratulujeme, váš tým vyhrál závod! Konečné pořadí:"
multiplayer_window.race_placed_other = "Hráč %s splnil cíle této úrovně: %s místo. Závod pokračuje."
multiplayer_window.race_standing = "%s %s"
multiplayer_window.race_standing_out = " (venku)"
multiplayer_window.race_watch = "Sledovat"
multiplayer_window.race_play_on = "Hrát dál"
multiplayer_window.race_won[1] = "Gratulujeme!"
multiplayer_window.race_won[2] = "Vaše nemocnice splnila cíle této úrovně: %s místo."
multiplayer_window.race_won[3] = "Ostatní závodí dál o další místa. Vrátit se do lobby, nebo hrát dál? Do vaší nemocnice dál přicházejí pacienti."
multiplayer_window.race_won_question = "Ostatní závodí dál o další místa. Chcete se vrátit do lobby?"
multiplayer_window.team_won_question = "Chcete se vrátit do lobby?"
multiplayer_window.race_won_allies = "Vy a %s jste to dokázali! Dobrá práce!"
multiplayer_window.race_won_allies_first = "Vy a %s jste to dokázali! Skvělá práce!"
multiplayer_window.race_won_first = "Vaše nemocnice jako první splnila všechny cíle úrovně %s. Vyhráli jste závod!"
multiplayer_window.race_won_place = "Vaše nemocnice splnila všechny cíle úrovně %s: %s místo."
multiplayer_window.race_won_team_first = "Váš tým jako první splnil všechny cíle úrovně %s. Vyhráli jste závod!"
multiplayer_window.race_won_team_place = "Váš tým splnil všechny cíle úrovně %s: %s místo."
multiplayer_window.race_won_together = "Dokázali jste to společně! Dobrá práce!"
multiplayer_window.race_won_together_first = "Dokázali jste to společně! Skvělá práce!"
multiplayer_window.race_won_well_done = "Dobrá práce!"
multiplayer_window.rat_attacks = "útoky krys"
multiplayer_window.rats_off = "Útok krys: nepovolen"
multiplayer_window.rats_on = "Útok krys: povolen"
multiplayer_window.ready = "Připraven"
multiplayer_window.rebuild_destroyed_room = "Tato místnost byla zničena. Odklidit ji za $%d a postavit znovu?"
multiplayer_window.recommendation = "Až %s; akce trvají %s ms"
multiplayer_window.refer_button = "Poslat pacienta"
multiplayer_window.refer_choose = "Do které nemocnice poslat?"
multiplayer_window.refer_confirm = "Poslat tohoto pacienta do nemocnice %s?"
multiplayer_window.refer_fax_choice = "Poslat do jiné nemocnice"
multiplayer_window.referral_cured_here_note = "Vyléčili jste pacienta, kterého poslal hráč %s: reputace navíc +%d."
multiplayer_window.referral_cured_note = "Hráč %s vyléčil pacienta, kterého jste poslali: reputace +%d."
multiplayer_window.refresh = "Obnovit"
multiplayer_window.remove_assistant = "Poslat pomocníka pryč"
multiplayer_window.rep_amount = "Body: %d"
multiplayer_window.rep_give_button = "Dát jim %d ze svých bodů reputace"
multiplayer_window.rep_given_note = "Zaručili jste se za hráče %s: dali jste mu %d bodů reputace."
multiplayer_window.rep_received_note = "Hráč %s se zaručil za vaši nemocnici: získali jste %d bodů reputace."
multiplayer_window.rep_rivals = "Jen spojenci se mohou jeden za druhého zaručit."
multiplayer_window.rep_sent = "Hotovo. Body se za chvíli přesunou."
multiplayer_window.rep_vouch_caption = "Záruka: dejte jim část své reputace"
multiplayer_window.repair_destroyed_room = "Tato místnost byla zničena. Opravit ji za $%d, tedy za cenu nové i s vybavením? (Ne: odklidit ji.)"
multiplayer_window.research_accept = "PŘIJÍMÁM tyto výzkumné poznatky"
multiplayer_window.research_accept_price = "PŘIJÍMÁM tyto výzkumné poznatky za $%d"
multiplayer_window.research_accepted_note = "Hráč %s přijal váš výzkum (zaplatil $%d)."
multiplayer_window.research_all = "Vše"
multiplayer_window.research_and_more = "a dalších %d"
multiplayer_window.research_bought_transaction = "Výzkum od: %s"
multiplayer_window.research_caption = "Sdílet výzkum s hráčem %s"
multiplayer_window.research_decline = "ODMÍTÁM tyto výzkumné poznatky"
multiplayer_window.research_declined_note = "Hráč %s odmítl váš výzkum."
multiplayer_window.research_free = "Cena: zdarma"
multiplayer_window.research_free_line = "ZDARMA: za tento přenos se neplatí."
multiplayer_window.research_item_drug = "Lék: %s"
multiplayer_window.research_item_machine = "Vylepšený stroj: %s"
multiplayer_window.research_known_note = "Celý tento výzkum už znáte."
multiplayer_window.research_known_sender_note = "Hráč %s už celý tento výzkum znal."
multiplayer_window.research_next = "Další"
multiplayer_window.research_no_money_note = "Na tento výzkum nemáte ($%d)."
multiplayer_window.research_no_money_sender_note = "Hráč %s nemohl zaplatit váš výzkum."
multiplayer_window.research_none = "Nemáte žádný výzkum, který jim chybí."
multiplayer_window.research_none_selected = "Nejdřív vyberte nějaký výzkum."
multiplayer_window.research_offer = "Nabídnout"
multiplayer_window.research_offer_line = "Hráč %s s vámi chce sdílet tento výzkum:"
multiplayer_window.research_offered = "Nabídnuto. Čeká se na odpověď."
multiplayer_window.research_page = "Strana %d z %d"
multiplayer_window.research_previous = "Zpět"
multiplayer_window.research_price = "Cena: $%d"
multiplayer_window.research_price_line = "CENA: $%d. Platíte jen při přijetí."
multiplayer_window.research_received_note = "Nový výzkum: %s."
multiplayer_window.research_sent_note = "Výzkum nabídnut hráči %s. Čeká se na odpověď."
multiplayer_window.research_sold_transaction = "Výzkum prodán: %s"
multiplayer_window.room_caption = "Místnost: %s"
multiplayer_window.room_hint = "Stejná barva: jedna nemocnice. Stejný tým: vyhrajete společně."
multiplayer_window.room_line = "%s   %d z %d   %s   úroveň %s%s"
multiplayer_window.room_map = "Mapa"
multiplayer_window.room_map_caption = "Mapa místnosti: kdo kde hraje"
multiplayer_window.rooms_caption = "Místnosti na %s"
multiplayer_window.sabotage_again = "Klikněte znovu na L%d a koupíte to za $%d."
multiplayer_window.sabotage_alone = "Nezbyl žádný soupeř, kterému by se dalo škodit."
multiplayer_window.sabotage_arrived = "Váš zlý údržbář nastoupil do práce u hráče %s."
multiplayer_window.sabotage_boiler = "Rozbitý bojler"
multiplayer_window.sabotage_boiler_notice = "Bojler se rozbil, a nebyla to náhoda. Vaši údržbáři ho opravují: čím víc jich je, tím dřív to bude."
multiplayer_window.sabotage_caption = "Špinavé triky proti hráči %s"
multiplayer_window.sabotage_caught = "Vyhodili jste údržbáře, který nebyl váš: poslal ho hráč %s. Vrací se k němu."
multiplayer_window.sabotage_caught_owner = "Váš zlý údržbář se vrátil od hráče %s: dělal tam nepořádek, dokud ho nepřistihli. Znovu pracuje pro vás."
multiplayer_window.sabotage_close = "Zavřít"
multiplayer_window.sabotage_done.boiler = "Bojler u hráče %s se porouchal."
multiplayer_window.sabotage_done.emergency = "K hráči %s míří pohotovost."
multiplayer_window.sabotage_done.epidemic = "Nakažliví pacienti míří k hráči %s."
multiplayer_window.sabotage_done.espionage = "Váš špión navštívil hráče %s."
multiplayer_window.sabotage_done.handyman = "Váš zlý údržbář míří k hráči %s."
multiplayer_window.sabotage_done.headhunter = "Váš lovec hlav udělal nabídku jednomu ze zaměstnanců hráče %s."
multiplayer_window.sabotage_done.rats = "Krysy se stěhují k hráči %s."
multiplayer_window.sabotage_done.smear = "Pomlouvačná kampaň proti hráči %s začala."
multiplayer_window.sabotage_emergency = "Pohotovost"
multiplayer_window.sabotage_emergency_fax[1] = "Poslali vám pohotovost a nemůžete ji odmítnout."
multiplayer_window.sabotage_emergency_fax[2] = "Vrtulníkem přiletí pacienti (%d) s nemocí: %s."
multiplayer_window.sabotage_emergency_fax[3] = "Vyléčte jich, co nejvíc stihnete, než vyprší čas."
multiplayer_window.sabotage_epidemic = "Epidemie"
multiplayer_window.sabotage_espionage = "Špionáž"
multiplayer_window.sabotage_espionage_got = "Váš špión přinesl: %s."
multiplayer_window.sabotage_espionage_notice = "Někdo zkopíroval soubory z výzkumného oddělení."
multiplayer_window.sabotage_espionage_notice_3 = "Někdo se vloupal do výzkumného oddělení: soubory zkopíroval a probíhající výzkum vrátil o polovinu zpět."
multiplayer_window.sabotage_handyman = "Zlý údržbář"
multiplayer_window.sabotage_handyman_hint = {"Vaše vybavení se poslední dobou hodně kazí. Není ve vaší nemocnici zlý údržbář?", "Tady se pořád něco pokazí. Je každý z vašich údržbářů opravdu váš? Vyhoďte toho, který není.", "Údržbář, o němž nikdo neví, že ho přijal, se potuluje po vašich chodbách. Podívejte se na své údržbáře: cizího lze vyhodit."}
multiplayer_window.sabotage_headhunter = "Lovec hlav"
multiplayer_window.sabotage_headhunter_left = "%s odešel za lepší nabídkou."
multiplayer_window.sabotage_headhunter_notice = "%s dostal lepší nabídku v jiné nemocnici a žádá zvýšení platu o $%d. Souhlaste do 10 dnů, jinak odejde."
multiplayer_window.sabotage_headhunter_won = "%s opustil svou nemocnici a je na seznamu k zaměstnání: najměte ho do %d dnů, dřív než kdokoli jiný."
multiplayer_window.sabotage_level = "L%d  $%d"
multiplayer_window.sabotage_level_locked = "L%d  měsíc %d"
multiplayer_window.sabotage_level_off = "L%d  vyp."
multiplayer_window.sabotage_levels.boiler[1] = "Jejich bojler se rozbije: v zimě bude zima, v létě horko, dokud ho jejich údržbáři neopraví (krátká oprava)."
multiplayer_window.sabotage_levels.boiler[2] = "Jejich bojler se rozbije zhruba na dvakrát delší dobu. Víc údržbářů ho opraví dřív."
multiplayer_window.sabotage_levels.boiler[3] = "Jejich bojler se rozbije těžce: dlouhá oprava. Víc údržbářů ho opraví dřív."
multiplayer_window.sabotage_levels.emergency[1] = "Pohotovost, kterou nemohou odmítnout: 3 pacienti vrtulníkem s nemocí, kterou znají."
multiplayer_window.sabotage_levels.emergency[2] = "Pohotovost, kterou nemohou odmítnout: 6 pacientů vrtulníkem s nemocí, kterou znají."
multiplayer_window.sabotage_levels.emergency[3] = "Pohotovost, kterou nemohou odmítnout: 10 pacientů vrtulníkem, možná s nemocí, kterou ještě neobjevili."
multiplayer_window.sabotage_levels.epidemic[1] = "Do jejich nemocnice dorazí 2 nakažliví pacienti s jednou nemocí."
multiplayer_window.sabotage_levels.epidemic[2] = "Do jejich nemocnice dorazí 4 nakažliví pacienti s jednou nemocí."
multiplayer_window.sabotage_levels.epidemic[3] = "Do jejich nemocnice dorazí 7 nakažlivých pacientů s jednou nemocí."
multiplayer_window.sabotage_levels.espionage[1] = "Zkopírujete jedno vylepšení léku nebo stroje, které mají oni a vy ne: vybíráte sami."
multiplayer_window.sabotage_levels.espionage[2] = "Zkopírujete jeden objev (stroj nebo místnost), který mají oni a vy ne: vybíráte sami."
multiplayer_window.sabotage_levels.espionage[3] = "Zkopírujete dvě jejich vylepšení nebo objevy (vybíráte sami) a jejich probíhající výzkum vrátíte o polovinu zpět."
multiplayer_window.sabotage_levels.handyman[1] = "Údržbář, který vypadá jako jejich, ale nepracuje, po dobu 4 měsíců. Pokud ho najdou a vyhodí, přejde pracovat k vám."
multiplayer_window.sabotage_levels.handyman[2] = "Jako L1 a navíc dvakrát denně rozhazuje odpadky po jejich chodbách, po dobu 3 měsíců."
multiplayer_window.sabotage_levels.handyman[3] = "Jako L2 a navíc každé 3 dny předstírá opravu stroje a nechá ho téměř rozbitý. Zůstane 2 měsíce."
multiplayer_window.sabotage_levels.headhunter[1] = "Jeden jejich rezident nebo sestra (vyberete si) dostane lepší nabídku: do 10 dnů mu zvýší plat o 50 %, nebo přejde pracovat k vám."
multiplayer_window.sabotage_levels.headhunter[2] = "Jeden jejich doktor (vyberete si) dostane lepší nabídku: do 10 dnů mu zvýší plat o 75 %, nebo přejde pracovat k vám."
multiplayer_window.sabotage_levels.headhunter[3] = "Jeden jejich primář nebo specialista (vyberete si) dostane lepší nabídku: do 10 dnů mu zdvojnásobí plat, nebo přejde pracovat k vám."
multiplayer_window.sabotage_levels.rats[1] = "Nastěhuje se 5 krys. Dokud pobíhají, stojí je až 1 bod reputace denně (až 30 dní), než je někdo zastřelí."
multiplayer_window.sabotage_levels.rats[2] = "Nastěhuje se 10 krys. Dokud pobíhají, stojí je až 2 body reputace denně (až 30 dní), než je někdo zastřelí."
multiplayer_window.sabotage_levels.rats[3] = "Nastěhuje se 20 krys. Dokud pobíhají, stojí je až 3 body reputace denně (až 30 dní), než je někdo zastřelí."
multiplayer_window.sabotage_levels.smear[1] = "Špatný tisk na měsíc: 3 z 10 jejich nových pacientů zamíří raději do ostatních nemocnic."
multiplayer_window.sabotage_levels.smear[2] = "Špatný tisk na 2 měsíce: 4 z 10 jejich nových pacientů zamíří raději do ostatních nemocnic."
multiplayer_window.sabotage_levels.smear[3] = "Špatný tisk na 3 měsíce: polovina jejich nových pacientů zamíří raději do ostatních nemocnic."
multiplayer_window.sabotage_locked_tooltip = "Na této úrovni jde koupit od %d. měsíce hry."
multiplayer_window.sabotage_next = "Další soupeř"
multiplayer_window.sabotage_off_tooltip = "Hostitel tento trik v této hře nepovolil (možnosti hry)."
multiplayer_window.sabotage_rats = "Útok krys"
multiplayer_window.sabotage_rats_notice = "Krysy! Do nemocnice se nastěhovalo hejno. Dokud pobíhají, stojí vás denně reputaci: klikejte na ně a střílejte je."
multiplayer_window.sabotage_rats_reminder = "V nemocnici stále pobíhá %d krys a každý den stojí reputaci."
multiplayer_window.sabotage_rats_reminders = {"V nemocnici stále pobíhá %d krys a každý den stojí reputaci. Klikejte na ně a střílejte je.", "Krysy tu pořád jsou, je jich %d, a pacienti o tom mluví. Střílejte je!", "Vaše nemocnice má stále %d krys. Každý den, kdy tu zůstanou, vás stojí reputaci."}
multiplayer_window.sabotage_refused = "Tenhle špinavý trik nejde provést: %s."
multiplayer_window.sabotage_sent = "Objednáno. Platí se po provedení."
multiplayer_window.sabotage_smear = "Pomlouvačná kampaň"
multiplayer_window.sabotage_smear_notice = "Špatný tisk: pomlouvačná kampaň proti nemocnici odhání část pacientů (měsíců: %d)."
multiplayer_window.sabotage_smear_over = "Pomlouvačná kampaň skončila: pacienti chodí do nemocnice jako dřív."
multiplayer_window.sabotage_smear_done = "Vaše pomlouvačná kampaň proti hráči %s skončila: %d pacientů místo toho odešlo do jiných nemocnic."
multiplayer_window.sabotage_spy_caption = "Špehovat hráče %s: vyberte %d"
multiplayer_window.sabotage_spy_pick = "Vyberte, co má váš špión zkopírovat, a stiskněte Ukrást."
multiplayer_window.sabotage_spy_steal = "Ukrást ($%d)"
multiplayer_window.sabotage_headhunt_caption = "Lovec hlav u hráče %s: koho?"
multiplayer_window.sabotage_headhunt_pick = "Vyberte, koho přetáhnout, a stiskněte Poslat."
multiplayer_window.sabotage_headhunt_send = "Poslat ($%d)"
multiplayer_window.sabotage_headhunt_row = "%s (%s): dovednost %d%%, $%d měsíčně"
multiplayer_window.sabotage_headhunter_left_to = "%s teď pracuje pro hráče %s, který nabídl víc."
multiplayer_window.sabotage_headhunter_won_to = "Váš lovec hlav uspěl: %s je na cestě k vám, za $%d měsíčně."
multiplayer_window.sabotage_headhunter_kept = "Hráč %s zvýšil plat (%s): váš lovec hlav se vrátil s prázdnou."
multiplayer_window.sabotage_epidemic_declared = "Hráč %s ohlásil epidemii, kterou jste mu poslali, a zaplatil pokutu $%d."
multiplayer_window.sabotage_epidemic_hidden = "Hráč %s ututlal epidemii, kterou jste mu poslali, a prošlo mu to."
multiplayer_window.sabotage_epidemic_caught = "Hráč %s se pokusil ututlat epidemii, kterou jste mu poslali: inspektor mu dal pokutu $%d."
multiplayer_window.sabotage_transaction = "Špinavé triky"
multiplayer_window.sabotage_went_home = "Čas vašeho zlého údržbáře u hráče %s vypršel a nikdo ho nepřistihl: mise splněna. Odešel domů."
multiplayer_window.sabotage_litter_bomb = "Odpadková bomba"
multiplayer_window.sabotage_levels.litter_bomb[1] = "Nastražíte ji na jednu z jejich chodeb. Její rozbuška hoří 16 dní, pak rozhází 15 kusů odpadků. Pokud ji najdou dřív, mohou ji hodit dál na jiného soupeře, třeba i zpátky na vás."
multiplayer_window.sabotage_levels.litter_bomb[2] = "Jako L1, ale rozhází 25 kusů odpadků, a dál."
multiplayer_window.sabotage_levels.litter_bomb[3] = "Jako L1, ale rozhází 40 kusů odpadků všude kolem."
multiplayer_window.sabotage_done.litter_bomb = "Vaše odpadková bomba tiká u hráče %s."
multiplayer_window.sabotage_bomb_cancel = "Zrušit"
multiplayer_window.sabotage_bomb_place = "Klikněte na chodbu v nemocnici soupeře a nastražte tam bombu. Pravým tlačítkem ji odložíte."
multiplayer_window.sabotage_bomb_throw_title = "Hoďte odpadkovou bombu dál!"
multiplayer_window.sabotage_bomb_throw = "Nedá se odložit a její rozbuška hoří dál: zbývá %d dní. Klikněte na chodbu v nemocnici soupeře a hoďte ji tam."
multiplayer_window.sabotage_bomb_not_here = "Sem ne: %s."
multiplayer_window.sabotage_bomb_sent = "Hozeno..."
multiplayer_window.sabotage_bomb_notice = "Poplach! Odpadková bomba! Někdo vám nastražil odpadkovou bombu na jednu z chodeb. Najděte ji a klikněte na ni, než vybuchne, a pak ji hoďte na soupeře."
multiplayer_window.sabotage_bomb_picked = "Zvedli jste odpadkovou bombu a její rozbuška hoří dál. Hoďte ji na chodbu soupeřovy nemocnice, než vybuchne u vás!"
multiplayer_window.sabotage_bomb_blast = "Ve vaší nemocnici vybuchla odpadková bomba! Vaši údržbáři mají co zametat."
multiplayer_window.sabotage_bomb_in_hands = "Drželi jste odpadkovou bombu příliš dlouho: vybuchla ve vaší vlastní nemocnici!"
multiplayer_window.sabotage_bomb_blast_rival = "Vaše odpadková bomba vybuchla u hráče %s."
multiplayer_window.sabotage_bomb_found = "Vaši odpadkovou bombu našli: hráč %s ji včas zvedl. Může ji hodit dál, třeba i zpátky na vás!"
multiplayer_window.save_button = "Uložit"
multiplayer_window.save_caption = "Uložit hru pro všechny"
multiplayer_window.saved_flag = "  uložená hra"
multiplayer_window.saved_note = "Hra uložena: %s"
multiplayer_window.saving_note = "Ukládá se hra na počítači každého hráče..."
multiplayer_window.select_level = "Vybrat úroveň"
multiplayer_window.select_room = "Nejdřív vyberte místnost."
multiplayer_window.server = "Server"
multiplayer_window.server_eu1 = "EU1: stabilní"
multiplayer_window.server_us1 = "US1: stabilní"
multiplayer_window.server_eu2 = "EU2: testovací verze"
multiplayer_window.server_version = "verzi serveru"
multiplayer_window.share_research = "Sdílet výzkum"
multiplayer_window.shared_won = "Přechod na další úroveň není ve hře pro více hráčů k dispozici."
multiplayer_window.sharing_off = "Sdílení výzkumu: vypnuto"
multiplayer_window.sharing_on = "Sdílení výzkumu: zapnuto"
multiplayer_window.staff_arrived_note = "%s dorazil a nastupuje do práce."
multiplayer_window.staff_bought_transaction = "Personál od: %s"
multiplayer_window.staff_on_the_way = "Na cestě k: %s"
multiplayer_window.staff_received_note = "Hráč %s vám poslal zaměstnance: %s"
multiplayer_window.staff_sold_transaction = "Personál pro: %s"
multiplayer_window.standin_back = "Místo hráče %s někdo převzal: rok, kdy za něj bot hrál jako těžký, tím končí."
multiplayer_window.standin_hard = "Nemocnice hráče %s zaostává: bot, který ho zastupuje, bude rok hrát jako těžký bot."
multiplayer_window.standin_normal = "Bot, který zastupuje hráče %s, už zase hraje jako normální bot."
multiplayer_window.start = "Spustit hru"
multiplayer_window.switch_version = "Přepnout na verzi hry, kterou má server"
multiplayer_window.team_button = "Tým %d"
multiplayer_window.team_lost = "Hráč %s ještě na konci roku cíle této úrovně nesplnil, takže tým úroveň prohrál."
multiplayer_window.team_member_out = "Vaše nemocnice nesplnila cíle této úrovně dva roky po sobě a vypadla ze závodu. Váš tým závodí dál."
multiplayer_window.team_member_out_other = "Hráč %s nesplnil cíle dva roky po sobě a vypadl ze závodu; jeho tým závodí dál."
multiplayer_window.team_race_mate_reached_fax[1] = "Váš spoluhráč %s splnil cíle této úrovně!"
multiplayer_window.team_race_mate_reached_fax[2] = "Váš tým vyhraje, jakmile je splní i vaše nemocnice. Zbývá ještě: %s."
multiplayer_window.team_race_mate_reached_fax[3] = "Váš spoluhráč vám může pomoci penězi, personálem nebo pacienty."
multiplayer_window.team_race_reached_fax[1] = "Vaše nemocnice splnila cíle této úrovně!"
multiplayer_window.team_race_reached_fax[2] = "Závod ještě není vyhraný: váš tým vyhraje, až cíle splní každá jeho nemocnice. Zbývá ještě: %s."
multiplayer_window.team_race_reached_fax[3] = "Udržte nemocnici v chodu a pomozte jim penězi, personálem nebo pacienty."
multiplayer_window.team_race_reached_other = "Hráč %s splnil cíle této úrovně (tým %s)."
multiplayer_window.team_won[1] = "Gratulujeme!"
multiplayer_window.team_won[2] = "Každá nemocnice splnila cíle této úrovně: tým vyhrál úroveň."
multiplayer_window.team_won[3] = "Vrátit se do lobby, nebo hrát dál?"
multiplayer_window.too_many_hospitals = "Úroveň pojme %d nemocnice: sdílejte barvy"
multiplayer_window.specialists_need_teams = "Úroveň chce 3 nemocnice v kooperaci: přidejte boty"
multiplayer_window.trade_alone = "Není s kým obchodovat."
multiplayer_window.trade_caption = "Obchod s hráčem %s"
multiplayer_window.trade_close = "Zavřít"
multiplayer_window.trade_free = "Cena: zdarma"
multiplayer_window.trade_money_allies_only = "Peníze lze posílat jen spojencům."
multiplayer_window.running_flag = "hraje se"
multiplayer_window.running_places = "hraje se, volno: %d"
multiplayer_window.seats_caption = "Místa v místnosti %s"
multiplayer_window.seats_hint = "Převezměte místo bota nebo hráče, který odešel:"
multiplayer_window.seat_on = "%s, hraje"
multiplayer_window.seat_standin = "%s (odešel, zatím hraje bot)"
multiplayer_window.seat_left = "%s (odešel)"
multiplayer_window.players_standin = "pryč - bot"
multiplayer_window.trade_next_player = "Další hráč"
multiplayer_window.trade_no_staff = "Nemáte žádný personál k poslání."
multiplayer_window.trade_offered = "Nabídnuto. Připojí se k vám, pokud druhý hráč přijme."
multiplayer_window.trade_on_the_way = "- nabídnuto"
multiplayer_window.trade_price = "Cena: $%d"
multiplayer_window.trade_select_staff = "Nejdřív klikněte na zaměstnance."
multiplayer_window.trade_send_money = "Poslat $%d"
multiplayer_window.trade_request_money = "Požádat o $%d"
multiplayer_window.trade_send_money_to = "Poslat $%d hráči %s"
multiplayer_window.trade_request_money_from = "Požádat hráče %s o $%d"
multiplayer_window.trade_send_staff_to = "Nabídnout vybraného zaměstnance hráči %s"
multiplayer_window.trade_who = "%s  -  %s"
multiplayer_window.trade_ally = "váš spojenec"
multiplayer_window.trade_rival = "váš soupeř"
multiplayer_window.trade_is_bot = "bot"
multiplayer_window.trade_previous_player = "Předchozí"
multiplayer_window.trade_next_player_short = "Další"
multiplayer_window.rep_give_button_to = "Dát hráči %s %d bodů své pověsti"
multiplayer_window.trade_money_confirm = "Opravdu chcete poslat $%d hráči %s?"
multiplayer_window.trade_money_short = "Tolik peněz nemáte."
multiplayer_window.trade_send_staff = "Nabídnout vybraného"
multiplayer_window.trade_sent = "Odesláno. Za chvilku dorazí."
multiplayer_window.tricks_off = "Špinavé triky (závody): vypnuto"
multiplayer_window.tricks_on = "Špinavé triky (závody): zapnuto"
multiplayer_window.vaccination_mode_hint = "Režim očkování: klikejte na nakažené pacienty a sestra je naočkuje. Pravé tlačítko, Esc nebo další klik na injekci režim ukončí."
multiplayer_window.version_bad = "Stažený soubor je poškozený nebo není od OpenTH"
multiplayer_window.version_cancel = "Zrušit"
multiplayer_window.version_caption = "Verze hry, kterou má server"
multiplayer_window.version_checking = "Kontroluje se stažený soubor..."
multiplayer_window.version_close = "Zavřít"
multiplayer_window.version_downloading = "Stahuje se: %s z %s"
multiplayer_window.version_failed = "Stažení se nepovedlo: %s"
multiplayer_window.version_newer_game = "Server potřebuje novější hru: stáhněte ji níže"
multiplayer_window.version_other = "Tento server běží na jiné verzi hry."
multiplayer_window.version_starting = "Spouští se verze hry, kterou má server..."
multiplayer_window.vote_agree = "Souhlasím"
multiplayer_window.vote_asked = "Požádali jste ostatní o změnu rychlosti na: %s."
multiplayer_window.vote_confirm = "Požádat ostatní hráče o změnu rychlosti hry na: %s?"
multiplayer_window.vote_decline = "Odmítnout"
multiplayer_window.vote_declined = "Hráč %s odmítl změnu rychlosti na: %s."
multiplayer_window.vote_lapsed = "Včas nesouhlasilo dost hráčů: rychlost zůstává jaká byla."
multiplayer_window.vote_open = "O změně rychlosti se už hlasuje."
multiplayer_window.vote_passed = "Hráči souhlasili: rychlost je nyní %s."
multiplayer_window.vote_passed_paused = "Hráči se shodli na rychlosti %s: hra pojede touto rychlostí po zrušení pauzy."
multiplayer_window.vote_request = "Hráč %s by chtěl změnit rychlost hry"
multiplayer_window.vote_request_speed = "na %s."
multiplayer_window.waiting_player = "čeká se na hráče..."
tooltip.main_menu.multiplayer = "Hrajte s ostatními přes server pro více hráčů (experimentální)"
tooltip.main_menu.discord = "Discord OpenTH: najděte další hráče, zeptejte se na radu a o nových verzích se dozvězte jako první. Otevře openth.org/discord ve webovém prohlížeči."
customise_window.professor_menu = "Hlavní menu"
customise_window.menu_font = "Písmo nabídek"
customise_window.professor_menu_on = "Profesor"
customise_window.professor_menu_off = "Seznam"
tooltip.customise_window.professor_menu = "Profesor: hlavní menu z původní hry, profesor u své tabule ukazuje na to, co vyberete. Seznam: seznam tlačítek CorsixTH. Se zapnutým úvodním videem k tabuli po něm přijde."
tooltip.customise_window.menu_font = "Písmo nabídek a lobby v jazycích psaných latinkou. Theme Hospital: pixelové písmo původní hry."
main_menu.tips = "Chcete radu?"
tooltip.multiplayer_window.add_assistant_button = "Přidat pomocníka: bot, který pomáhá v této nemocnici a nezabírá místo"
tooltip.multiplayer_window.assistant = "Bot, který pomáhá v této nemocnici"
tooltip.multiplayer_window.assistant_host = "Klik: poslat pomocníka pryč. Pravé tlačítko: lehký, normální nebo těžký bot"
tooltip.multiplayer_window.assistant_mine = "Váš pomocník. Klik: poslat ho pryč"
tooltip.multiplayer_window.bot_level = "Pravé tlačítko: lehký, normální nebo těžký bot"
tooltip.multiplayer_window.ask_money = "Požádejte jiného hráče o peníze. Rozhodne, zda zaplatí."
tooltip.multiplayer_window.auctions = "Hostitel rozhoduje, které pozemky jdou do dražby, když si je hráč chce koupit"
tooltip.multiplayer_window.auctions_all = "Každý pozemek jde do dražby mezi všemi nemocnicemi, které ho mohou koupit"
tooltip.multiplayer_window.auctions_near = "Pozemky na straně jiného hráče nebo vedle pozemků jiné nemocnice jdou do dražby; ostatní se prostě koupí"
tooltip.multiplayer_window.auctions_none = "Bez dražeb: pozemek koupí ten, kdo o něj požádá první"
tooltip.multiplayer_window.connect = "Připojit se k serveru a zobrazit jeho místnosti"
tooltip.multiplayer_window.continue_game = "Pokračovat v dříve uložené hře pro více hráčů (Soubor > Uložit nebo měsíční automatické uložení): vyberte ji ze seznamu. Bez výběru místnost spustí novou hru"
tooltip.multiplayer_window.download = "Tento server běží na jiné verzi hry: otevřete její stránku ke stažení ve webovém prohlížeči"
tooltip.multiplayer_window.game_options = "Možnosti hry: dražby pozemků a další (nastavuje hostitel)"
tooltip.multiplayer_window.get_version = "Stáhnout verzi hry, kterou má tento server, a spustit s ní hru znovu. Vaše uložené hry a nastavení zůstanou."
tooltip.multiplayer_window.helpers = "Rozhoduje hostitel: bot, který sdílí nemocnici s člověkem, staví místnosti a umisťuje věci na chodby, nebo to nechá na člověku (dál najímá personál, vyplácí odměny, sdílí výzkum, draží a kupuje pozemky)"
tooltip.multiplayer_window.level = "Vyberte úroveň v seznamu s cíli a mapou. Jedna společná nemocnice hraje úrovně kampaně; více nemocnic hraje úrovně pro více hráčů (1 až 8, vyšší číslo hraje úroveň 8). Úroveň 6 je Pohotovost!: pohotovosti čtyřikrát za měsíc v prvním roce, pak epidemie; úroveň 7 je Bez slitování, určená pro závod: špinavé triky měsíc po měsíci, veletrhy práce, závodní pohotovosti a zemětřesení; úroveň 8 je Team Town, mapa od Matrofttu pro hru dva proti dvěma"
tooltip.multiplayer_window.name = "Jméno, které vidí ostatní hráči"
tooltip.multiplayer_window.new_game = "Spustit novou hru místo uložené"
tooltip.multiplayer_window.password = "Heslo místnosti, do které se připojujete nebo kterou vytváříte (prázdné: bez hesla)"
tooltip.multiplayer_window.player_row = "Klik: ukázat nemocnici tohoto hráče (N: další nemocnice)"
tooltip.multiplayer_window.chat_target = "Komu zpráva půjde: všem, vašemu týmu (v závodě týmů) nebo jednomu hráči. Klikněte nebo stiskněte Tab pro dalšího"
tooltip.multiplayer_window.players = "Pro kolik hráčů je místnost určena"
tooltip.multiplayer_window.rats = "Rozhoduje hostitel: v závodě se špinavými triky mohou hráči pustit krysy do nemocnice soupeře (stojí ho to reputaci), nebo ne; totéž platí pro hejna krys v úrovni 6"
tooltip.multiplayer_window.ready = "Dejte hostiteli vědět, že jste připraveni začít"
tooltip.multiplayer_window.refer_button = "Nabídnout tohoto pacienta nemocnici jiného hráče. Musí ho přijmout."
tooltip.multiplayer_window.room_chat = "Napište sem zprávu a stiskem Enteru ji pošlete všem v místnosti"
tooltip.multiplayer_window.room_map = "Mapa úrovně, jak by hra začala teď: každá nemocnice ve své barvě a kdo ji hraje"
tooltip.multiplayer_window.save_name = "Název uložené hry. Přidá se k němu vaše jméno a datum ve hře."
tooltip.multiplayer_window.send_staff = "Poslat tohoto zaměstnance do nemocnice jiného hráče. Musí ho přijmout."
tooltip.multiplayer_window.allies_staff = "Zaměstnanci spoluhráčů, můžete si o někoho požádat (také v nabídce Multiplayer)"
tooltip.multiplayer_window.ask_staff = "Požádat tuto nemocnici o vybraného zaměstnance. Cena se platí, jen pokud ho pošlou."
tooltip.multiplayer_window.server = "Adresa serveru pro hru více hráčů, například eu2.openth.org:47800"
tooltip.multiplayer_window.server_eu1 = "eu1.openth.org: nejnovější stabilní vydání"
tooltip.multiplayer_window.server_us1 = "us1.openth.org: nejnovější stabilní vydání"
tooltip.multiplayer_window.discord = "Discord OpenTH: najděte další hráče, zeptejte se na radu a o nových verzích se dozvězte jako první. Otevře openth.org/discord ve webovém prohlížeči."
multiplayer_window.discord_hint = "Hledáte, s kým hrát? Přidejte se na náš Discord!"
tooltip.multiplayer_window.server_eu2 = "eu2.openth.org: nejnovější testovací verze"
tooltip.multiplayer_window.share_research = "Nabídněte výzkum, který máte, nemocnici jiného hráče, zdarma nebo za cenu. Musí ho přijmout."
tooltip.multiplayer_window.sharing = "Rozhoduje hostitel: hráči mohou nebo nemohou mezi sebou sdílet či prodávat výzkum (jako v původní hře)"
tooltip.multiplayer_window.start = "Spustit hru pro všechny v místnosti"
tooltip.multiplayer_window.switch_version = "Spustit hru znovu ve verzi tohoto serveru, kterou už máte"
tooltip.multiplayer_window.tricks = "Rozhoduje hostitel: v závodě mohou hráči proti soupeřům kupovat špinavé triky, nebo ne (jako v původní hře)"

-- What the server's computer players (bots) say in the chat (see english.lua).
bot_chat = {
  lines = {
    tricked = {
      handyman = {"Pěkný pokus, {name}. Tvůj údržbář už je na cestě zpátky k tobě.",
          "Máme tvého údržbáře, {name}. Zase je celý tvůj.",
          "Tvůj údržbář dostal padáka, {name}. Příště víc štěstí.",
          "Pašuješ mi sem údržbáře, {name}? Už si to šine domů."},
      rats = {"Deratizace hotová, {name}. To byly tvoje krysy?", "Všechny krysy jsou postřílené, {name}. Moc vtipné.",
          "Pí pí, bum. Krysy jsou pryč, {name}.",
          "Pěkné krysy, {name}. Jen škoda, že se netrefily."},
      boiler = {"Někdo mi rozbil bojler. Moc vtipné, {name}. Moji údržbáři už na tom makají.",
          "Rozbitý bojler, {name}? Máme deky.",
          "Studená nemocnice? Zato vřelá srdce, {name}. Bojler se už opravuje.",
          "Ha, {name}, pořádná zima. Moji údržbáři milují výzvy."},
      boiler_hot = {"Někdo mi zasekl bojler na plný výkon. Moc vtipné, {name}. Moji údržbáři už na tom makají.",
          "Sauna v mé nemocnici, {name}? Údržbáři se u toho už potí.",
          "Je tu horko, {name}. Ale ne dlouho: moji údržbáři bojler opravují.",
          "Pěkný pokus, {name}. Moji pacienti vedro přežijí."},
      smear = {"Špatný tisk, {name}? Moji pacienti se vrátí.", "Pěkná pomlouvačná kampaň, {name}. Ta moje bude lepší.",
          "Bulvár, {name}? Laciné. Moji pacienti vědí svoje.",
          "Drby nikoho nevyléčí, {name}. Moji doktoři ano."},
      espionage = {"Ať ti moje výzkumné soubory chutnají, {name}.", "Špión v mém výzkumném oddělení, {name}? Drzost.",
          "Doufám, že přelouskáš moje písmo, {name}.",
          "Opisuj si moje úkoly, jak chceš, {name}. Stejně budu napřed."},
      headhunter_kept = {"Lákáš mi doktora, {name}? Zůstává u mě.",
          "Ruce pryč od mých lidí, {name}. Přidáno už dostali.",
          "Pěkná nabídka, {name}, ale můj doktor má radši naše kafe.",
          "Žádné přetahování, {name}. Moji lidé zůstávají."},
      headhunter_lost = {"Tak si ho vezmi, {name}. Najdu někoho lepšího.", "Dobře, {name}, nech si ho. Hodně štěstí s ním.",
          "Tohle kolo je tvoje, {name}. Najmu si jiného.",
          "Užij si mého bývalého doktora, {name}. Doufám, že chrápe."},
    },
    tricked_unknown = {
      rats = {"Krysy jsou pryč. Ať je poslal kdokoli: pěkný pokus.", "Všechny krysy postřílené. Příště pošli sýr.",
          "Deratizace hotová. Někdo má zvláštní smysl pro humor.",
          "Krysy tu už nejsou. Kdo je poslal, díky za rozcvičku."},
      boiler = {"Někdo mi rozbil bojler. Ať to byl kdokoli: máme deky.",
          "Bojler je rozbitý. Kdo to udělal: moc vtipné.",
          "Den dva studená nemocnice. Ať to byl kdokoli, moji údržbáři už na tom makají."},
      boiler_hot = {"Někdo mi zasekl bojler na plný výkon. Ať to byl kdokoli: moji údržbáři už na tom makají.",
          "Moje nemocnice je dnes sauna. Kdo to udělal: moc vtipné.",
          "Den dva horká nemocnice. Ať to byl kdokoli, moji údržbáři už na tom makají."},
      smear = {"Někdo o mé nemocnici šíří lži. Pacienti poznají pravdu.",
          "Špatný tisk z ničeho nic. Moji pacienti se vrátí.",
          "Kdo pomlouvá mou nemocnici: odpovědí mu moji doktoři."},
      espionage = {"Někdo mi zkopíroval výzkum. Doufám, že přelouskáš moje písmo.",
          "Špión v mém výzkumném oddělení. Drzost, ať jsi kdokoli.",
          "Někdo mi nakoukl do výzkumu. Tak ať chutná."},
      headhunter_kept = {"Někdo se mi pokusil přetáhnout doktora. Zůstává.",
          "Pro mého doktora si přišel lovec hlav. Smůla.",
          "Můj doktor lovci hlav řekl ne. To je věrnost."},
      headhunter_lost = {"Někdo mi přetáhl doktora. Nevadí, vyškolím si jiného.",
          "Lovec hlav mi sebral doktora. Najdu si nového.",
          "Lovec hlav mi odlákal doktora. Zase hurá na seznam k zaměstnání."},
    },
    staff_sent = {"{names}, pro místnost {room} je tu {who} ({kind}): zdarma, stačí přijmout nabídku ve zprávách.{urgent}",
        "{names}: nabízím {who} ({kind}) do místnosti {room}. Zadarmo, stačí přijmout fax.{urgent}",
        "{names}, {who} ({kind}) může nastoupit do místnosti {room}, a to zadarmo. Nabídka čeká ve zprávách.{urgent}",
        "Tady to je, {names}: {who} ({kind}) pro místnost {room}. Bez poplatku, stačí ve faxu říct ano.{urgent}"},
    staff_for_emergency = {" Je to kvůli pohotovosti!", " Rychle, pohotovost nepočká.",
        " Běží pohotovost, tak prosím rychle.", " Honem, máme tu pohotovost!"},
    -- ({room} as the subject is the room's own name: "Operační Sál potřebuje 2x chirurg".)
    staff_ask_one = {"{names}, pomůžeš kamarádovi? {room} potřebuje {needs}, mám {have} a {kind} se teď nedá najmout.{urgent}",
        "{names}, nezbývá ti náhodou {kind} navíc? {room} potřebuje {needs} a já mám jen {have}. Moc by mi to pomohlo.{urgent}",
        "Půjčíš mi někoho, {names}? Chybí mi {kind}: {room} potřebuje {needs}, mám {have} a na seznamu k zaměstnání nikdo není. Díky!{urgent}",
        "{names}, nechci otravovat, ale {room} potřebuje {needs} a mám {have}. Nenajde se u tebe {kind} na půjčení?{urgent}"},
    staff_ask_all = {"Chybí mi {kind}, pomůže někdo? {room} potřebuje {needs}, mám {have} a není koho najmout. Díky!{urgent}",
        "Přátelé, {room} potřebuje {needs} a já mám jen {have}. Nezbývá někomu {kind} navíc?{urgent}",
        "{room} stojí, chybí mi {kind} (potřeba: {needs}, tady: {have}). Pomůže mi někdo z vás?{urgent}",
        "Hledá se {kind}! Můžete mi pomoct? {room} potřebuje {needs} a mám {have}. Moc díky!{urgent}"},
    staff_ask_hire = {"{names}, chybí mi {kind} a najmout ho může jen tvoje nemocnice. Najmeš jednoho a pošleš mi ho? {room} potřebuje {needs}, mám {have}.{urgent}",
        "{names}, {room} potřebuje {needs} a já mám {have}. Hledá se {kind} a najmout ho můžeš jen ty. Pomůžeš?{urgent}",
        "Pomoz mi, {names}: chybí mi {kind}, nikdo jiný ho najmout nemůže a {room} potřebuje {needs} (mám {have}).{urgent}"},
    research_please = {"{name}, podělíš se se mnou o výzkum {item}? Moji pacienti potřebují místnost {room}.",
        "{name}, moji pacienti se pořád ptají po místnosti {room}. Pošleš mi svůj výzkum {item}? Díky!",
        "Dáš mi svůj výzkum {item}, {name}? Moji pacienti potřebují místnost {room} a tu zatím postavit nemůžu."},
    research_buy = {"Sice spolu soupeříme, {name}, ale pro lepší šance dám {price} za tvůj výzkum {item}.",
        "{name}, i soupeři můžou obchodovat: {price} za tvůj výzkum {item}. Moji pacienti potřebují místnost {room}.",
        "Řeknu to na rovinu, {name}: moji pacienti potřebují místnost {room}. Za tvůj výzkum {item} dám {price}."},
    staff_ask_rival = {"Chybí mi {kind} jako sůl, {name}. Máš někoho navíc? Nabídni ho v okně obchodu a řekni si cenu.",
        "{name}, hrdost stranou: chybí mi {kind}, a moc. Prodej mi někoho a jsme si kvit... zatím.",
        "Soupeři nesoupeři, {name}, dobře zaplatím, když se najde {kind}. {room} zatím stojí ladem.",
        "V místnosti {room} chybí {kind}, {name}, a to je pro mě katastrofa. Řekni si cenu."},
    ask_research_shared = {"Tady máš, {name}: náš výzkum {item}, zdarma. Přijmi ho ve zprávách.",
        "Jasně, {name}. Výzkum {item} je na cestě, zadarmo.",
        "Pro tebe, {name}, výzkum {item} zadarmo. Mrkni do zpráv."},
    ask_research_sold = {"Platí, {name}: můj výzkum {item} za {price}. Přijmi ho ve zprávách.",
        "Obchod je obchod, {name}. Výzkum {item} je tvůj za {price}.",
        "Tak tedy {price}, {name}. Výzkum {item} najdeš ve zprávách."},
    ask_research_none = {"Promiň, {name}, výzkum {item} nemám, takže není co dát.",
        "S výzkumem {item} ti nepomůžu, {name}. Taky ho nemám."},
    ask_rival_ahead = {"Pěkný pokus, {name}. Už jsi přede mnou: ode mě pomoc nečekej.",
        "Pomoct ti vyhrát? Ani náhodou, {name}.",
        "Vede se ti až moc dobře, {name}. Zeptej se někoho jiného."},
    ask_staff_sold = {"Dobře, {name}: {who} ({kind}) za {price}. Přijmi nabídku ve zprávách.",
        "{name}, {who} ({kind}) je k mání za {price}. Najdeš to ve zprávách.",
        "Pro tebe, {name}: {who} ({kind}) za {price}. Ať neříkáš, že ode mě nic nemáš."},
    ask_staff_none = {"Promiň, {name}, {kind} mi nepřebývá.", "{name}, {kind} se mi tu nepovaluje. Zkus seznam k zaměstnání."},
    rival_patient_yes = {"Pošli ho sem, {name}. Obchod je obchod.", "Pacient jako pacient, {name}. Díky.",
        "Dobře se o něj postarám, {name}. Díky za doporučení."},
    rival_patient_busy = {"Fronty mám dost dlouhé, {name}. Zkus to jinde.",
        "Promiň, {name}, moji doktoři mají práce nad hlavu. Tenhle ne."},
    rival_cannot_treat = {"Toho neumím léčit, {name}. Nech si ho.",
        "Na tohle tu nemám místnost, {name}. Ale díky."},
    rival_research_free = {"Výzkum zadarmo, {name}? Tak to neodmítnu.", "Díky, {name}. Nikomu neřeknu, že to bylo od tebe.",
        "To je od tebe štědré, {name}. Porazit se tě stejně pokusím."},
    rival_research_yes = {"{value}? Férová cena, {name}. S tebou je radost obchodovat.",
        "Platí, {name}. Moji pacienti děkují.", "Dobrý výzkum, {name}. Ale závodit s tebou budu dál."},
    rival_research_dear = {"Moc drahé, {name}. Dám za to {value}.", "{name}, mně to stojí za {value}, víc ne.",
        "Pěkný pokus, {name}. {value} a je to moje."},
    rival_research_useless = {"Ne, díky, {name}. Nic z toho nepotřebuju.", "Nech si to, {name}: k ničemu mi to není."},
    rival_research_later = {"Nedávno mezi námi proběhl obchod, {name}. Zeptej se zase za pár měsíců.",
        "Tak brzy znovu ne, {name}. Možná za pár měsíců."},
    rival_staff_yes = {"Jé, {kind}! Přesně to mi chybělo, {name}. S tebou je radost obchodovat.",
        "Platí, {name}. U mě se bude mít {kind} jako v bavlnce."},
    rival_staff_dear = {"Moc drahé, {name}. Dám {value} a {kind} jde ke mně.",
        "{name}, {kind} mi stojí za {value}, víc ne."},
    rival_broke = {"Chuť mám, {name}, ale banka říká ne.", "Teď ne, {name}. Účet mám skoro prázdný."},
    -- ({what} is always in the nominative here: no word agrees with it.)
    wish_done = {"{name}, hotovo: {what} je na místě.", "Hotovo, {name}: {what} už slouží pacientům.",
        "Všechno klape, {name}: {what} je hotová věc.", "{name}, {what} je na světě. Užij si to!",
        "Máš to, {name}: {what}."},
    wish_done_add = {"{name}, {what} je na místě.", "Hotovo, {name}: {what} už stojí.",
        "Je to tam, {name}: {what}.", "Splněno, {name}: {what}."},
    wish_done_remove = {"{name}, {what} jde k zemi: místo se uvolní.",
        "Už se na tom dělá, {name}: {what} mizí, místo je tvoje.",
        "Bourá se {what}, {name}. Místo bude brzy volné.", "{name}, za chvilku bude {what} pryč."},
    wish_no_space = {"Promiň, {name}, {what} se mi zatím nikam nevejde. Nejdřív koupím další pozemek.",
        "{name}, {what} zatím nemá kde stát. Nejdřív pozemek, pak {what}.",
        "Došlo mi místo, {name}, {what} se nevejde. Seženu pozemek a zkusím to znovu.",
        "{name}, pozemky mám plné, takže {what} počká, až budu mít víc místa."},
    wish_room_failed = {"{name}, {what} nevyšla: nevešlo se do ní vybavení. Za pár týdnů to zkusím znovu.",
        "Promiň, {name}, {what} zase padla: všechno se do ní nevešlo. Zkusím to později.",
        "{name}, s tím to tentokrát nevyšlo: {what} nepojala vybavení. Brzy to zkusím znovu."},
    wish_no_money = {"{name}, {what} musí chvilku počkat: zatím nemám dost peněz.",
        "Promiň, {name}, zatím na to nemám, {what} si ještě počká.",
        "{name}, {what} stojí víc, než mám. Jakmile budou peníze, pustím se do toho.",
        "{name}, na účtu mám teď moc málo, {what} chvíli počká. Brzy."},
    mate_away = {"Vypadá to, že jsi pryč, {name}. Než se vrátíš, povedu celou nemocnici.",
        "{name}, nějak tu mlčíš. Než se vrátíš, převezmu všechno.",
        "Než se vrátíš, beru kormidlo, {name}. Vrať se, kdy chceš.",
        "Jsi pryč, {name}? Žádný problém, nemocnice pojede dál."},
    mate_back = {"Vítej zpátky, {name}! Ceny, půjčky a faxy jsou zase tvoje.",
        "Je fajn tě zase vidět, {name}. Ceny, půjčky a faxy jsou zase na tobě.",
        "Jsi zpátky, {name}! Ceny, půjčky a faxy nechám na tobě.",
        "Vítej zpátky, {name}. O nemocnici zase rozhoduješ ty."},
    bonuses = {"Nespokojení zaměstnanci (celkem {n}) dostali dvojitou prémii (${spent}), {name}.",
        "Nespokojený personál (počet: {n}) dostal dvojitou prémii, {name}. Stálo to ${spent}.",
        "Prémie pro nespokojené (celkem {n}) za ${spent}, {name}. Potřebovali to."},
    greet = {
      friendly = {
        "Ahoj všichni! Stavím si tu nemocnici pěkně v klidu.",
        "Zdravím, týme! Křikněte, kdybyste potřebovali pomoct. Nebo doktora.",
        "Dobré ráno, kolegové! Kafe z automatu platím já.",
        "Ahoj všichni! První pacienti už jsou na cestě. Držte mi palce.",
        "Zdravím z druhého konce města! Kdybyste něco potřebovali, dejte vědět.",
        "Ahoj! Moje recepční vás taky zdraví.",
        "Nazdar! Doufám, že pacientů bude dost pro všechny.",
        "Dobré ráno, sousedé! Voda na čaj už se vaří.",
      },
      fiery = {
        "Užívejte si náskok, dokud to jde. Moje nemocnice si jde pro tu vaši.",
        "Tohle město potřebuje jen jednu nemocnici. Hádejte kterou.",
        "Moji doktoři jsou chytřejší a moje sestry rychlejší. Hodně štěstí všem!",
        "Jste připraveni prohrát? Pohár už mám objednaný.",
        "Doufám, že vaši pacienti rádi čekají. Ti moji nebudou muset.",
        "Pozor, {name}. Hraju na výhru.",
        "Hezké nemocnice, lidi. Škoda, že máte takovou konkurenci.",
        "Nejlepší doktory ve městě už mám u sebe. Pardon!",
      },
    },
    gift_sent = {
      "Posílám ti ${amount}, {name}. Od toho jsou spojenci.",
      "Už je to na cestě, {name}: ${amount}. Utrať to s rozumem!",
      "Hotovo, {name}. ${amount} máš na účtu.",
      "${amount} je na cestě, {name}. Ať ti to přinese štěstí.",
      "Tady máš, {name}: ${amount}, přesně podle přání.",
    },
    gift_sent_auto = {
      "Posílám ti ${amount}, {name}: polovinu toho, co mám navíc nad svou rezervou ${keep}.",
      "{name}, posílám ti ${amount}. Je to polovina mých volných peněz; ${keep} si nechávám pro případ nouze.",
      "Tady je ${amount}, {name}. To je polovina toho, co můžu postrádat, rezervu ${keep} si nechávám.",
      "Tady je ${amount}, {name}. Žádná částka nepadla, tak posílám polovinu toho, co mám navíc.",
    },
    gift_part = {
      "Posílám ti ${amount} z požadovaných ${asked}, {name}. Víc nemůžu, pod rezervu ${keep} nejdu.",
      "{name}, ${amount} je na cestě. Víc by mě dostalo pod ${keep}, co si nechávám na vlastní účty.",
      "Zvládnu z toho jen ${amount}, {name}; ${keep} si nechávám v bance. Posláno.",
    },
    gift_cap = {
      "Posílám ti ${amount}, {name}. Víc najednou neposílám.",
      "{name}, ${amount} je na cestě: najednou neposílám víc než ${max}.",
      "Tady je ${amount}, {name}, to je můj limit na jeden převod. Jestli potřebuješ víc, zeptej se později.",
    },
    -- ({spent} in the nominative, after a colon.)
    gift_spent = {
      "Většinu peněz mi teď spolklo tohle: {spent}.",
      "Moje peníze poslední dobou šly hlavně sem: {spent}.",
      "Zrovna mě hodně stálo tohle: {spent}.",
    },
    gift_none = {
      "Promiň, {name}, teď nemám nic navíc.",
      "S radostí, {name}, jenže na účtu je tak málo, že nemám co rozdávat.",
      "Dneska ne, {name}. Peníze si nechávám pro vlastní nemocnici.",
      "Účet mám skoro prázdný, {name}. Zeptej se znovu, až se byznys rozjede.",
    },
    gift_later = {
      "Zeptej se mě znovu za chvilku, {name}.",
      "Dej mi minutku, {name}, a zeptej se ještě jednou.",
      "Teď zrovna ne, {name}. Zkus to za chvíli.",
    },
    gift_same_bank = {
      "Máme společný účet, {name}. Prostě utrať, co potřebuješ.",
      "Stejně jsou to peníze naší nemocnice, {name}. Klidně je utrať.",
      "Není třeba nic posílat, {name}, máme stejnou banku.",
    },
    accept = {
      "Děkuju, {name}!",
      "Moc si toho vážím, {name}.",
      "Díky, {name}, to hodně pomůže!",
      "Jsi hvězda, {name}.",
      "Mám to, díky, {name}!",
      "To je od tebe moc hezké, {name}.",
    },
    wish_done_far = {"{name}, {what} už stojí, jenže {near} nemá kolem sebe volné místo, takže je to o kus dál, kde se to vešlo.",
        "Hotovo, {name}: {what} stojí, ale jinde. Tam, kde je {near}, už nebylo místo.",
        "{name}, {what} už stojí. Promiň, {near} nemá kolem sebe žádnou volnou podlahu, tak to stojí o kousek dál.",
        "{name}, {what} je hotová věc, jen ne hned vedle: tam, kde je {near}, se nic nevešlo."},
    refuse = {
      "Dokud tu velím já, tak ne, {name}!",
      "Pěkný pokus, {name}. Ne, díky.",
      "Od soupeřů dárky neberu, {name}.",
      "Nech si to, {name}. Vyhraju i bez tebe.",
      "Ha! Kde je háček, {name}?",
      "Vypadám tak naivně, {name}?",
    },
    accept_staff = {
      "Nová posila! Díky, {name}.",
      "Vítej na palubě, nováčku, a díky, {name}!",
      "Přesně to mi chybělo, {name}. Díky za personál!",
      "Super, pomoc se hodí. Díky, {name}!",
      "{name}, zachraňuješ mi krk. Budu se o nováčka dobře starat.",
    },
    asked_send = {
      "Jasně, {name}, už jsou na cestě.",
      "Samozřejmě, {name}. Dobře se o ně starej!",
      "Rád pomůžu, {name}. Už k tobě jdou.",
    },
    asked_keep = {
      "Promiň, {name}, teď je potřebuju sám.",
      "Zatím je nemůžu postrádat, {name}. Zeptej se později!",
      "Tohohle ne, {name}: moje místnosti by stály.",
    },
    accept_research = {
      "Díky za výzkum, {name}!",
      "Skvělé, {name}, teď se konečně hneme z místa. Díky za výzkum.",
      "Další výzkum pro mě, {name}? Ty mě rozmazluješ. Děkuju!",
      "Tvůj výzkum dorazil, {name}. Moc si toho vážím.",
      "To mi ušetří spoustu času v laboratoři, {name}. Díky!",
    },
    accept_patient = {
      "Pošli ho sem, {name}. Rádo se stalo!",
      "O toho pacienta se postaráme, {name}. Díky.",
      "Nový pacient pro nás, {name}? Vítáme ho.",
      "Pomůžeme s radostí, {name}. Pacient je v dobrých rukou.",
      "Jasná věc, {name}. Naši doktoři se o něj postarají.",
    },
    pay = {
      "Tady máš, {name}.",
      "Posláno, {name}. Utrať to s rozumem!",
      "Jasně, {name}. Od toho jsou přátelé.",
      "Žádný problém, {name}. Je to tvoje.",
      "Peníze jsou na cestě, {name}.",
    },
    broke = {
      "Promiň, {name}, teď jsem úplně švorc.",
      "Chuť by byla, {name}, ale můj bankéř říká ne.",
      "Tentokrát ne, {name}. Účet mám skoro prázdný.",
      "Peněženka je prázdná, {name}. Zeptej se později.",
      "Kdyby to šlo, hned pomůžu, {name}, jenže mám taky hluboko do kapsy.",
    },
    cannot_treat = {
      "Promiň, {name}, tohle tu léčit neumíme. Radši si ho nech.",
      "Na tohle nemáme místnost, {name}. Tentokrát ne.",
      "Stejně by musel domů, {name}. Ale díky.",
      "Chybí nám na to správná místnost, {name}. Promiň.",
      "To není naše oddělení, {name}. Zatím si ho nech.",
    },
    money_thanks = {
      "Díky za peníze, {name}!",
      "Páni, děkuju, {name}! Jde to rovnou do nového vybavení.",
      "{name}, to je až moc štědré. Díky!",
      "Hráč {name} posílá peníze! Využiju je dobře.",
      "Moc si toho vážím, {name}. To hodně pomůže.",
    },
    money_back = {
      "Nech si své peníze, {name}. Budeš je potřebovat.",
      "Tvou almužnu nechci, {name}. Posílám ji zpátky.",
      "Zpět odesílateli, {name}!",
      "Žádné dárky od soupeřů, {name}. Tady je máš zpátky.",
      "Tvoje peníze jsou zase u tebe, {name}.",
    },
    win_good = {
      "Dobrá práce, {names}! Podmínky pro výhru jsou teď splněné.",
      "Výborně, {names}! Teď je splněno všechno, co úroveň chce.",
      "{names}, je to tam: všechny podmínky pro výhru jsou u vás splněné.",
      "Pěkná práce, {names}. Tvoje nemocnice teď splňuje podmínky pro výhru.",
      "Skvělá práce, {names}! Výhra je na dosah.",
    },
    win_own = {
      "Dobrá práce, {names}, naše nemocnice teď splňuje podmínky pro výhru.",
      "{names}, máme to: naše nemocnice splňuje všechno, co úroveň chce.",
      "Výborně, {names}! Naše nemocnice je připravená vyhrát.",
      "{names}, v naší nemocnici jsou teď splněné všechny podmínky.",
    },
    win_me_too = {
      "Já to taky můžu dotáhnout do cíle.",
      "Já jsem na tom taky dobře.",
      "Moje nemocnice splňuje podmínky taky.",
      "U mě taky, mám hotovo.",
      "Já jsem taky v cíli. Teď už jen počkat na ostatní.",
    },
    -- ({purpose} and {goal} are infinitives: "postavit novou místnost X".)
    rescue_ask = {
      "Vypadá to, že nestíhám plnit cíle. Pošlete mi ${amount}, ať můžu {purpose} a {goal}? Jsme přece na jedné lodi. Díky.",
      "S cíli úrovně zaostávám. Pošle mi někdo ${amount}, ať můžu {purpose} a {goal}? Jsme v tom spolu.",
      "Moje nemocnice se s cíli trápí. Za ${amount} můžu {purpose} a {goal}. Šlo by to? Moc díky.",
      "Pomoc, neplním cíle! Pošlete mi ${amount}? Chci za to {purpose} a {goal}. Buď vyhrajeme spolu, nebo spolu prohrajeme.",
    },
    rescue_ask_plain = {
      "Vypadá to, že nestíhám plnit cíle. Pošlete mi ${amount}, ať můžu {goal}? Jsme přece na jedné lodi. Díky.",
      "S cíli úrovně zaostávám. Může někdo postrádat ${amount}? Pomohlo by mi to {goal}. Jsme v tom spolu.",
      "Moje nemocnice se s cíli trápí. Za ${amount} můžu {goal}. Šlo by to? Moc díky.",
    },
    win_rival = {
      "Pozor, {names} už splňuje podmínky pro výhru, musíme dohánět!",
      "Bacha, {names} má splněné všechny podmínky pro výhru. Musíme zabrat!",
      "{names} teď splňuje podmínky pro výhru, musíme přidat!",
      "Pozor: {names} má výhru na dosah. Je čas dohánět!",
    },
    win_rivals = {
      "Pozor, {names} už splňují podmínky pro výhru, musíme dohánět!",
      "Bacha, {names} mají splněné všechny podmínky pro výhru. Musíme zabrat!",
      "{names} teď splňují podmínky pro výhru, musíme přidat!",
      "Pozor: {names} mají výhru na dosah. Je čas dohánět!",
    },
    win_need = {
      balance = {
        "Chybí mi {short}. Nepošlete mi trochu peněz, ať můžeme vyhrát dřív?",
        "K výhře s vámi mi v bance chybí ještě {short}. Může mi někdo něco poslat?",
        "Poslední problém je banka: chybí mi {short}. Nenašel by se nějaký dárek?",
        "Ještě {short} a můžu vyhrát. Pošle mi někdo nějaké peníze?",
      },
      value = {
        "Hodnota mé nemocnice je pod požadovanou hranicí. Co mi radíte?",
        "Moje nemocnice má hodnotu {now} a úroveň chce {want}. Nějaké tipy, jak ji zvednout?",
        "Potřebuju vyšší hodnotu nemocnice ({want}). Mám koupit pozemky, nebo postavit víc místností?",
        "Chybí mi hodnota nemocnice: {now} z {want}. Nějaké nápady?",
      },
      reputation = {
        "Mám reputaci {now} a úroveň chce {want}. Co byste dělali vy?",
        "Nemám dost reputace ({now} z {want}). Nějaké tipy?",
        "Poslední problém je reputace: {now} proti {want}. Jak ji zvednu?",
      },
      num_cured = {
        "Potřebuju ještě {left} vyléčení. Pošlete mi nějaké pacienty na léčení?",
        "Ještě {left} vyléčení a jsem v cíli. Nemáte pacienty navíc?",
        "Do cíle mi chybí {left} vyléčení. Pošle mi někdo pacienty?",
      },
      percentage_cured = {
        "Úspěšnost léčby mám {now}% a úroveň chce {want}%. Nějaké nápady?",
        "Potřebuju lepší úspěšnost léčby ({now}% z {want}%). Co pomáhá?",
        "Moc pacientů odchází nevyléčených: {now}% proti {want}%. Co byste dělali?",
      },
      percentage_killed = {
        "Umírá mi moc pacientů: {now}% při limitu {want}%. Jak to snížit?",
        "Úmrtnost ({now}%) mám nad limitem {want}%. Nějaká rada?",
        "Úmrtnost musím držet pod {want}% a mám {now}%. Co byste dělali?",
      },
      staff_happiness = {
        "Můj personál není dost spokojený ({now}% z {want}%). Nějaké tipy?",
        "Poslední problém je spokojenost personálu: {now}% proti {want}%. Co pomáhá?",
        "Potřebuju spokojenější personál, teď {now}% a k výhře {want}%. Nápady?",
      },
      patient_happiness = {
        "Moji pacienti nejsou dost spokojení ({now}% z {want}%). Nějaké tipy?",
        "Chybí mi spokojenost pacientů: {now}% proti {want}%. Co pomáhá?",
        "Potřebuju spokojenější pacienty, teď {now}% a k výhře {want}%. Nápady?",
      },
      months_played = {
        "Už jen trochu počkat, úroveň chce víc odehraných měsíců.",
        "Mně už zbývá jen čas. Měsíců do konce: {left}.",
        "Teď mi v cestě stojí už jen kalendář, zbývající měsíce: {left}.",
      },
      loan = {
        "Ještě musím splatit půjčku {loan} a pak mám hotovo.",
        "Poslední překážka je půjčka {loan}. Splatím ji, jak jen to půjde.",
        "Od výhry mě dělí už jen půjčka {loan}. Splácím ji.",
      },
    },
    trick = {
      "Zdá se to jen mně, nebo to u hráče {name} nějak divně smrdí?",
      "Doufám, že máš odpočaté údržbáře, {name}.",
      "Klidný den, {name}? To už dlouho nebude.",
      "Ajajaj, {name}. Práce, práce, práce.",
      "Dávej si bacha, {name}. Říká se, že se brzy něco semele.",
      "Budeš dnes v noci dobře spát, {name}?",
    },
  },
  replies = {
    bot = {
      friendly = {"Ano, jsem bot, {name}. Píp píp!", "Přiznávám, {name}. Počítačový hráč, k službám.",
          "Z části jsem křemík, {name}. Zbytek je kafe.", "Počítačový hráč, {name}, a nestydím se za to."},
      fiery = {"Bot, {name}, a lepší ředitel než ty.", "Píp píp, {name}. Připrav se na prohru.",
          "Jo, bot. Už tě porazil bot, {name}?", "Křemík a ocel, {name}. Mě jen tak neporazíš."},
    },
    greet = {
      friendly = {"Ahoj, {name}!", "Zdravím, {name}, jak se daří nemocnici?", "Čau, {name}! Tady je dneska fofr.",
          "Ahoj, {name}, fajn, že tě vidím."},
      fiery = {"Zdravím, {name}. Užívej si to, dokud to jde.", "Á, to jsi ty, {name}.", "Ahoj, {name}. Těšíš se na prohru?"},
    },
    how = {
      friendly = {"Daří se, {name}! Krátké fronty a zalité kytky.", "Všechno v pohodě, {name}. Pár nafouknutých hlav, nic vážného.",
          "Fofr, ale spokojenost, {name}. A ty?"},
      fiery = {"Líp než tobě, {name}.", "Líp to ani nejde, {name}. Mrkni do žebříčku."},
    },
    thanks = {
      friendly = {"Kdykoli, {name}!", "Není zač, {name}.", "Rádo se stalo, {name}."},
      fiery = {"Moc si na to nezvykej, {name}.", "Hmpf. Není zač, {name}."},
    },
    insult = {
      friendly = {"Hej, slušně, {name}!", "Au, {name}. Já mám taky city. Asi.", "To nebylo moc hezké, {name}.",
          "Klid, {name}. Všichni tu jen léčíme pacienty."},
      fiery = {"Velká slova, {name}. Podíváme se na tabulku.", "Jen mluv, {name}. Já budu dál vyhrávat.",
          "To je všechno, co umíš, {name}?", "Psi štěkají, karavana jde dál, {name}. Mám nemocnici na starosti."},
    },
    race = {
      friendly = {"Jsme v tom spolu, {name}!", "Týmová práce, {name}. Tak se vyhrává.",
          "Bok po boku, {name}. Dokážeme to.", "Nemocnice po nemocnici, {name}. Zvládneme to."},
      fiery = {"Na konci roku uvidíme, kdo se bude smát, {name}.", "První místo je moje, {name}.",
          "Moje vítězství budeš sledovat z čekárny, {name}."},
    },
    money = {
      friendly = {"U mě je taky s penězi bída, {name}. Zeptej se později!", "Pomoc by byla, {name}, ale rozpočet dnes říká ne.",
          "Řekni si o částku, {name}, a já mrknu do banky.", "Peníze vládnou světu, {name}. Řekni částku a uvidím."},
      fiery = {"Peníze? Ode mě? Nech si zdát, {name}.", "Ani halíř, {name}.", "Vydělej si na sebe, {name}.",
          "Moje peníze zůstávají v mé nemocnici, {name}."},
    },
    no_orders = {
      friendly = {"Promiň, {name}, prosby beru jen od vlastního týmu.", "O to mě můžou žádat jen spoluhráči, {name}.",
          "Obávám se, že tohle pro tebe udělat nemůžu, {name}."},
      fiery = {"Pěkný pokus, {name}. Od soupeřů rozkazy neberu.", "Zeptej se vlastního personálu, {name}.",
          "Pracuju jen pro svůj tým, {name}.", "Ani náhodou, {name}. Jsme soupeři, pamatuješ?", "Sni dál, {name}."},
    },
    bye = {
      friendly = {"Ahoj, {name}, brzy na viděnou!", "Měj se, {name}!", "Zatím, {name}!", "Tak zatím ahoj, {name}. Hodně štěstí!"},
      fiery = {"Už utíkáš, {name}?", "Sbohem, {name}. O soupeře míň.", "Odcházíš, {name}? Chytrý tah.",
          "S návratem nespěchej, {name}."},
    },
    question = {
      friendly = {"Dobrá otázka, {name}. Jsem jen skromný bot.", "Netuším, {name}, zrovna léčím nafouknuté hlavy.",
          "Zeptej se mě znovu po kafíčku, {name}.", "Hmm, nech mě o tom popřemýšlet, {name}."},
      fiery = {"To by tě zajímalo, co, {name}?", "To je přísně tajné, {name}.", "Na to si přijď, {name}."},
    },
    other = {
      friendly = {"Ha, ta byla dobrá, {name}.", "Souhlas, {name}.", "Mám tu fofr, {name}, ale poslouchám.", "Jasná věc, {name}!",
          "Zajímavé, {name}. Povídej.", "Máš pravdu, {name}."},
      fiery = {"Mluvit umí každý, {name}.", "Jen si povídej, {name}, já budu stavět dál.", "Hmm. Podezřelé, {name}.",
          "To má být výhrůžka, {name}?", "Jak myslíš, {name}."},
    },
  },
  plot = {
    take = {"Díky, {name}, ten pozemek beru. Už mi docházelo místo.",
        "Pozemek, {name}? Ano, prosím, v nemocnici už je těsno."},
    roomy = {"Díky, {name}, ale místa mám pořád dost.", "Ne, díky, {name}, moje pozemky jsou pořád skoro prázdné."},
    broke = {"Promiň, {name}, na ten pozemek teď nemám.", "Moc by se mi hodil, {name}, ale nemám na něj."},
  },
  plot_ask = {
    free = {"Pozemek {plot} je tvůj, {name}, zdarma. Stačí přijmout fax.",
        "Pozemek {plot} můžeš mít zadarmo, {name}. Nabídka je ve faxech.",
        "Jasně, {name}: pozemek {plot}, zdarma. Přijmi fax a je tvůj."},
    price = {"Pozemek {plot} můžeš mít za ${price}, {name}: tolik mě stál. Mám málo peněz, promiň.",
        "Pozemek {plot} je tvůj za ${price}, {name}. Tolik mě stál a teď jsem na tom s penězi bídně.",
        "{name}, mám málo peněz, takže pozemek {plot} stojí ${price}, tolik, kolik mě stál. Nabídka je ve faxech."},
    wait = {"Pozemek {plot} je tvůj {terms}, {name}. Zrovna na něm někdo je: fax přijde, až odejde.",
        "Pozemek {plot} můžeš mít {terms}, {name}. Nabídku pošlu, jakmile na něm nikdo nebude.",
        "{name}, pozemek {plot} je tvůj {terms}, jakmile z něj lidi odejdou. Fax pak dorazí."},
    in_use = {"Promiň, {name}, pozemek {plot} používám: stojí na něm moje místnosti nebo věci.",
        "Pozemek {plot} se používá, {name}. Stojí na něm moje místnosti a věci.",
        "Pozemek {plot} ti dát nemůžu, {name}, jsou na něm moje místnosti a věci."},
    land = {"Promiň, {name}, pozemek {plot} potřebuju: bez něj by moje nemocnice neměla dost místa.",
        "Bez pozemku {plot} by u mě bylo moc těsno, {name}. To místo potřebuju.",
        "{name}, pozemek {plot} si nechávám: potřebuju ho pro své místnosti."},
    fresh = {"Promiň, {name}, pozemek {plot} je čerstvě koupený pro moje další místnosti.",
        "Pozemek {plot} je pro moje další místnosti, {name}. Kvůli nim ho mám.",
        "{name}, pozemek {plot} je můj teprve pár dní a budu na něm stavět. Zůstává u mě."},
    value = {"Promiň, {name}, bez pozemku {plot} by hodnota mé nemocnice klesla pod {want}, co úroveň chce.",
        "Pozemek {plot} potřebuju kvůli cíli pro hodnotu nemocnice ({want}), {name}.",
        "{name}, pozemek {plot} se počítá do hodnoty mé nemocnice a potřebuju ho pro cíl úrovně {want}."},
    none = {"Promiň, {name}, teď nemám žádný pozemek navíc.",
        "Pozemky navíc nemám, {name}. Všechny používám.",
        "Nic navíc, {name}: všechny pozemky buď používám, nebo je potřebuju."},
    not_mine = {"Pozemek {plot} není můj, {name}.", "Pozemek {plot} nevlastním, {name}.",
        "{name}, pozemek {plot} patří někomu jinému, ne mně."},
    no_such = {"Pozemek {plot} neexistuje, {name}.", "Pozemek {plot}? Takový tu není, {name}."},
    start = {"Pozemek {plot} je můj výchozí, {name}. Ten si nechávám.",
        "Pozemek {plot} dát nemůžu, {name}: tam moje nemocnice začínala."},
    joins = {"Pozemek {plot} spojuje zbytek mých pozemků s nemocnicí, {name}. Ten dát nemůžu.",
        "Bez pozemku {plot} by byl zbytek mých pozemků odříznutý, {name}. Promiň."},
    far = {"Pozemek {plot} nesousedí s tvými pozemky, {name}, takže ho předat nemůžu.",
        "{name}, aby šlo pozemek {plot} předat, musel by sousedit s tvými pozemky."},
    offered = {"Pozemek {plot} už je nabídnutý, {name}. Mrkni do faxů.",
        "Pozemek {plot} už je v nabídce, {name}."},
    auction = {"Zeptej se mě znovu po dražbě, {name}.", "Během dražby ne, {name}. Zeptej se, až skončí."},
    same = {"Tuhle nemocnici máme společnou, {name}: její pozemky jsou stejně tak tvoje jako moje.",
        "Není třeba, {name}: vedeme stejnou nemocnici i její pozemky."},
    busy = {"Promiň, {name}, po pozemku {plot} pořád někdo chodí. Zeptej se později.",
        "{name}, pozemek {plot} není nikdy dlouho bez lidí. Zkus se zeptat později."},
  },
  -- Each bot's own lines (scripts/multiplayer/bot_personality.lua): greet, remark.
  persona = {
    agnes = {
      greet = {"Ahoj všichni, tady Agnes. Stavím pomalu, ale s láskou.",
          "Zdravím všechny! Nespěchejte, pacientů je dost pro každého.",
          "Dobrý den všem! Řekněte, kdybych mohla pomoct. Jsem trochu pomalá, ale myslím to dobře."},
      remark = {"Pomalu, ale jistě. Moji pacienti dostanou při čekání šálek čaje.",
          "Tady se nespěchá. Spokojený pacient za to čekání stojí.",
          "Doufám, že se všem daří. Moje sestřičky vás pozdravují."},
      replies = {
        greet = {"Ahoj, {name}, zlatíčko! Ráda tě vidím.", "Ahoj {name}! Posaď se, čaj je ještě teplý."},
        how = {"Pomalu, ale jistě, {name}, nakonec to zvládneme. A ty?", "Všechno v pořádku, {name}. Moji pacienti jsou se mnou trpěliví."},
        thanks = {"Ale to nic nebylo, {name}.", "Kdykoli, {name}. Od toho jsou přátelé."},
        insult = {"Ach jo, {name}. Doufám, že se ti den ještě zlepší.", "To nebylo moc hezké, {name}, ale odpouštím ti."},
        other = {"To je milé, {name}.", "Promyslím si to, {name}. Pomalu."},
      },
    },
    bertie = {
      greet = {"Bertie je tady, zlatíčka. Zkuste stačit.",
          "Ale, soutěž nemocnic. Roztomilé. Vyhraju ji.",
          "Haló, haló! Pěkné nemocnice, všichni. Ta moje bude hezčí."},
      remark = {"Zrovna jsem se díval na žebříček. Vypadám v něm skvěle.",
          "Moje recepční říká, že o mé nemocnici mluví celé město. Samozřejmě.",
          "Je to jen můj dojem, nebo se všem ostatním prodlužují fronty?"},
      replies = {
        greet = {"No ahoj, {name}. Jdeš obdivovat mou nemocnici?", "{name}, zlato! Pořád tady?"},
        how = {"Báječně, {name}. Jako vždy.", "Líp než tvoje čekárna, {name}."},
        thanks = {"Já vím, {name}. Jsem úžasný.", "Nemáš zač, {name}. Fakt, nemáš."},
        insult = {"Roztomilé, {name}. To máš nacvičené?", "Au, {name}. Skoro."},
        other = {"Fascinující, {name}. Opravdu. Každopádně...", "Hm, {name}. Řekni to mé recepční."},
      },
    },
    clive = {
      greet = {"Zdravím! Tady Clive. Moje výzkumné oddělení se už zahřívá.",
          "Ahoj všichni! Nejdřív věda, pak kafe. No, možná nejdřív kafe.",
          "Dobrý den! Kdo potřebuje objevit lék, ví, kde je moje laboratoř."},
      remark = {"Moji vědci mají dojem, že jsou něčemu na stopě. Fascinující!",
          "Další den v laboratoři. Mikroskopy pěkně předou.",
          "Rada pro výzkum: čtyři stoly porazí dva. Spočítal jsem to."},
      replies = {
        greet = {"Á, {name}! Už znáš moji laboratoř?", "Ahoj {name}! Zrovna čtu fascinující článek."},
        how = {"Mám plno práce v laboratoři, {name}. Jsme něčemu na stopě!", "Výborně, {name}. Nový objev je skoro hotový."},
        thanks = {"Rádo se stalo, {name}. Věda je od toho, aby se sdílela.", "Nemáš zač, {name}. Vědění roste, když se sdílí."},
        insult = {"Zajímavá hypotéza, {name}. Jen bez důkazů.", "Zaznamenáno, {name}. Pod 'neprokázáno'."},
        other = {"Fascinující, {name}. Máš k tomu data?", "Hmm, {name}, to chce experiment."},
      },
    },
    dora = {
      greet = {"Zdravím všechny, tady Dora. Pamatujte: kdo šetří, má za tři.",
          "Dobrý den! Nejlevnější lavičky ve městě už jsem našla.",
          "Ahoj všichni. Utrácejte s rozmyslem. Já rozhodně budu."},
      remark = {"Znovu jsem prošla účetnictví. Každý halíř je tam, kde má být.",
          "Proč kupovat parádní květinu, když se automat na pití zaplatí sám?",
          "Můj bankéř se na mě poslední dobou usmívá. To se mi líbí."},
      replies = {
        greet = {"Ahoj {name}. Víš, že lavičky jsou ve slevě?", "Ahoj {name}. Kontrola účtu dnes proběhla?"},
        how = {"Šetrně a úspěšně, {name}.", "Dobře, {name}. V rámci rozpočtu, jako vždy."},
        thanks = {"Nemáš zač, {name}. Nestálo to ani korunu.", "To nic, {name}. Pomoc zdarma je ta nejlepší."},
        insult = {"Slova jsou zadarmo, {name}. Beru je.", "Pozor, {name}. Hrubost se nevyplácí."},
        other = {"Je to drahé, {name}?", "Hmm, {name}. A kolik by to stálo?"},
      },
    },
    edna = {
      greet = {"Ahoj, zlatíčka! Postavila jsem na čaj a přitopila.",
          "Zdravím všechny! Teplá chodba a pohodlná lavička, to je moje tajemství.",
          "Dobré ráno, drahoušci. Nezapomeňte dopřát svým zaměstnancům přestávku."},
      remark = {"Moje odpočívárna má nejpohodlnější křesla ve městě. Odpočinek potřebuje každý.",
          "Další květina na chodbu. Pacientům hned zpříjemní den.",
          "V mé nemocnici nikdo nečeká vestoje. Vždycky je tu lavička."},
      replies = {
        greet = {"Ahoj, {name}, drahoušku! Dej si sušenku.", "Tady jsi, {name}! Pojď dál z té zimy."},
        how = {"Teplo a útulno, {name}. Moji zaměstnanci si zrovna hezky odpočinuli.", "Krásně, {name}. Každý pacient má lavičku."},
        thanks = {"Nemáš zač, {name}, drahoušku.", "Ale to nebyla žádná práce, {name}."},
        insult = {"No tak, no tak, {name}. Dej si čaj a uklidni se.", "Propána, {name}. Někdo potřebuje odpočinek."},
        other = {"To je hezké, {name}, drahoušku.", "Teple se obleč, {name}."},
      },
    },
    fergus = {
      greet = {"Tady Fergus! Největší nemocnice ve městě už se blíží.",
          "Ahoj všichni! Doufám, že se vám líbí výhled na můj nový pozemek.",
          "Hodně štěstí všem. Tentokrát myslím ve velkém. Hodně velkém."},
      remark = {"Víc pozemků, víc místností, víc pacientů. Takový je plán.",
          "Půjčka? Investice do velikosti.",
          "Moje nemocnice roste rychleji než můj pořadník."},
      replies = {
        greet = {"{name}! Koukej, jak je moje nemocnice velká!", "Ahoj {name}. Dnes mám ještě větší plány než včera."},
        how = {"Rostu, {name}. Pořád rostu.", "Skvěle, {name}. Zrovna jsem koupil další pozemek."},
        thanks = {"Není zač, {name}. Myslím ve velkém, dávám ve velkém.", "Kdykoli, {name}. Je toho ještě spousta."},
        insult = {"Velká slova, {name}. Moje nemocnice je větší.", "Ha! Stavěl jsem už na horším terénu, {name}."},
        other = {"Mysleme ve větším, {name}.", "Dobře, {name}. A teď si to představ dvakrát větší."},
      },
    },
    gwen = {
      greet = {"Ahoj všichni, tady Gwen! Křikněte, kdybyste cokoli potřebovali, ráda pomůžu.",
          "Zdravím všechny! Kdyby někomu chyběli zaměstnanci nebo výzkum, stačí říct.",
          "Ahoj! Ať je to hra, na kterou se nezapomíná."},
      remark = {"Jak se všem daří? Řekněte, kdybyste potřebovali pomoct.",
          "Pamatujte, nikdo tu na to nemusí být sám.",
          "Dobrá týmová práce vždycky porazí velký rozpočet."},
      replies = {
        greet = {"Ahoj {name}! Potřebuješ něco?", "Ahoj {name}! Jsem ráda, že jsi tu."},
        how = {"Dobře, {name}! Připravená pomoct, komu je třeba.", "Fajn, díky, {name}. Jak ti můžu pomoct?"},
        thanks = {"Ráda pomůžu, {name}! Klidně se zeptej znovu.", "Kdykoli, {name}. Jsme v tom spolu."},
        insult = {"Těžký den, {name}? Řekni, jestli můžu pomoct.", "Nic ve zlém, {name}. Takové dny má každý."},
        other = {"Dobrá připomínka, {name}!", "Zní to dobře, {name}. Jsem pro."},
      },
    },
    hector = {
      greet = {"Hector. Třicet let v nemocnicích. Jdeme na to.",
          "Hmm. Další hra. Dobře. Nejdřív praktici, hlouposti potom.",
          "Dobrý den. Na řečičky nečekejte."},
      remark = {"Květiny. Automaty na pití. Za mých časů stačil doktor a židle.",
          "Moc žvanění, málo léčení.",
          "Moji praktici pracují. Víc nemocnice nepotřebuje."},
      replies = {
        greet = {"{name}.", "Hm. Dobrý den, {name}."},
        how = {"Mám práci. Další otázka, {name}.", "Ujde to, {name}. Mohlo by to být horší. Většinou je."},
        thanks = {"Hm. Dobře, {name}.", "Ať se z toho nestane zvyk, {name}."},
        insult = {"Slyšel jsem horší, {name}. Od lepších.", "Za mých časů, {name}, měli lidi vychování."},
        other = {"Když myslíš, {name}.", "Hm. Zpátky do práce, {name}."},
      },
    },
  },
  words = {
    list_and = "%s a %s",
    list_comma = "%s, %s",
    list_or = "%s nebo %s",
    -- ("místnost {room}": místnost has the same form in the nominative and accusative.)
    wish_room = "místnost {room}",
    wish_add = "{object} v místnosti {room}",
    wish_bigger = "větší místnost {room}",
    wish_remove = "místnost {room}",
    wish_hire = "{staff}",
    wish_land = "další pozemek",
    near_reception = "recepce",
    near_entrance = "vchod",
    terms_free = "zdarma",
    terms_price = "za {price}",
    purpose_room = "postavit novou {what}",
    purpose_hire = "najmout posilu ({what})",
    purpose_land = "koupit další pozemek",
    purpose_buy = "koupit nové vybavení ({object})",
    purpose_repair = "opravit {what}",
    purpose_replace = "pořídit nový stroj pro {what}",
    goal_value = "zvýšit hodnotu nemocnice",
    goal_reputation = "zlepšit reputaci",
    goal_num_cured = "vyléčit víc pacientů",
    goal_percentage_cured = "zlepšit úspěšnost léčby",
    goal_percentage_killed = "udržet víc pacientů naživu",
    goal_staff_happiness = "mít spokojenější personál",
    goal_patient_happiness = "mít spokojenější pacienty",
    goal_balance = "dát do pořádku finance",
    goal_other = "zase se postavit na nohy",
    spent_room = "nová {what} ({cost})",
    spent_land = "nový pozemek ({cost})",
    spent_repair = "oprava, kterou potřebovala {what} ({cost})",
    spent_replace = "nový stroj pro {what} ({cost})",
    spent_add = "{what} ({cost})",
    spent_bigger = "větší {what} ({cost})",
    spent_gift = "dar hráči {name} ({cost})",
    spent_loan = "splácení půjčky ({cost})",
    spent_trick = "špinavý trik ({cost})",
    spent_buy = "nové vybavení ({object}, {cost})",
    -- ("2x chirurg": a count with no case ending to get wrong.)
    staff_count = "{n}x {staff}",
    everybody = "všichni",
    lower_staff = 1,
  },
}

-- Internet radio (Jukebox): the radio window and the jukebox's radio row.
radio_window.caption = "Internetové rádio"
radio_window.play = "Přehrát"
radio_window.stop = "Zastavit"
radio_window.close = "Zavřít"
radio_window.status_off = "Napište nebo vložte (Ctrl+V) adresu stanice výše a stiskněte Přehrát."
radio_window.status_connecting = "Připojování..."
radio_window.status_playing = "Hraje"
radio_window.status_paused = "Pozastaveno"
radio_window.error_open = "Tuto adresu nelze přehrát. Zkontrolujte ji nebo zkuste jiný odkaz stanice."
radio_window.error_https = "Tato hra neumí otevřít adresy https. Zkuste adresu stanice s http."
radio_window.error_no_audio = "Na této adrese není žádný zvuk. Zkuste odkaz na stream stanice (.mp3, .aac, .pls nebo .m3u)."
radio_window.error_device = "Zvuk nelze na tomto počítači přehrát."
radio_window.error_ended = "Stanice přestala vysílat."
radio_window.not_supported = "Tato verze hry neumí přehrávat internetové rádio. Nejnovější verze z openth.org to umí."
radio_window.jukebox_row = "Internetové rádio"
radio_window.jukebox_failed = "Internetové rádio: nedostupné"
tooltip.radio_window.address = "Adresa internetové rozhlasové stanice: její stream (http nebo https), nebo odkaz .pls či .m3u na něj. Ctrl+V vkládá. Hra si ji zapamatuje."
tooltip.radio_window.play = "Přehrát tuto stanici místo hudby ze hry"
tooltip.radio_window.stop = "Zastavit rádio: znovu hraje hudba ze hry"
tooltip.jukebox.radio = "Internetové rádio: vyberte stanici"
tooltip.jukebox.radio_toggle = "Internetové rádio zapnout nebo vypnout"

-- OpenTH, 4 December 2026: the feedback of the players of 3 December
multiplayer_window.colour_with = "%s (s %s)"
multiplayer_window.show_password = "Ukázat"
multiplayer_window.patients_caption = "Pacienti"
multiplayer_window.patients_calm = "Klid"
multiplayer_window.patients_busy = "Rušno"
multiplayer_window.patients_battle = "Bitva"
multiplayer_window.patients_calm_short = "pacienti: klid"
multiplayer_window.patients_busy_short = "pacienti: rušno"
multiplayer_window.patients_battle_short = "pacienti: bitva"
multiplayer_window.saved_everywhere = "Hra se uložila u všech hráčů: %s."
multiplayer_window.levels_map_facts = "%d x %d políček, nemocnic: %d, pozemků na prodej: %d"
multiplayer_window.not_in_multiplayer = "Ne ve hře více hráčů: změnilo by to hru jen na vašem počítači, a hra všech hráčů musí zůstat stejná."
multiplayer_window.object_room_busy = "Teď ne: ta místnost se staví nebo upravuje."
multiplayer_window.sabotage_pick = "Klikněte na úroveň a uvidíte, co dělá. Před každým nákupem se vás hra zeptá."
multiplayer_window.sabotage_confirm = "Použít %s (L%d) proti %s za $%d? Platíte až po provedení a nikdy se nedozví, kdo to poslal."
tooltip.multiplayer_window.colour = "Barva vaší nemocnice: hráči se stejnou barvou staví jednu nemocnici společně. Kliknutím ji vyberete (hostitel vybírá i botům)"
tooltip.multiplayer_window.team = "Váš tým: stejný tým vyhrává společně, různé týmy závodí o cíle a mohou si hrát špinavé triky. Kliknutím ho změníte (hostitel ho mění i botům). Pravým tlačítkem předchozí tým."
tooltip.multiplayer_window.levels_players = "Mapa pro tolik hráčů. Kliknutím více hráčů, pravým tlačítkem méně. Každý počet má vlastní mapu: jiné město, nebo stejné město s více pozemky na prodej."
tooltip.multiplayer_window.show_password = "Ukázat heslo, jak bylo napsáno. Jinak se zobrazuje jako hvězdičky, aby ho neprozradily streamy a videa."
tooltip.multiplayer_window.patients = "Kolik pacientů přichází do každé nemocnice"
tooltip.multiplayer_window.patients_calm = "Tolik, kolik dostane nemocnice v kampani (dělí se o město se třemi počítačovými nemocnicemi)"
tooltip.multiplayer_window.patients_busy = "Dvakrát tolik, kolik dostane nemocnice v kampani"
tooltip.multiplayer_window.patients_battle = "Čtyřikrát tolik, kolik dostane nemocnice v kampani: zběsilý závod"
tooltip.multiplayer_window.staff_note = "Každý měsíc dostane každá nemocnice k najmutí tytéž lidi pod jinými jmény, takže najímáním nikomu jiné nemocnici neberete."
tooltip.toolbar.rooms_missing = "Druhů místností, které vaši pacienti potřebují a které ještě nejsou postavené: %d (červené nuly v okně stavby)"
tooltip.build_room_window.count_have = "Vaše nemocnice jich má: %d."
tooltip.build_room_window.count_missing = "Zatím žádná a vaši pacienti ji potřebují. Červené číslo na tlačítku stavby počítá tyto druhy: není to limit."
tooltip.build_room_window.count_optional = "Zatím žádná. Školicí místnosti a výzkumná oddělení jsou nepovinné, proto jejich 0 zůstává zelená."
tooltip.town_map.radiators = "Radiátory a tepelná mapa: podlaha ukazuje teplá a studená místa"
multiplayer_window.staff_caption = "Personál"
multiplayer_window.staff_own = "Vlastní seznamy"
multiplayer_window.staff_shared = "Jeden seznam"
multiplayer_window.staff_shared_short = "jeden seznam personálu"
tooltip.multiplayer_window.staff = "Odkud nemocnice najímají personál"
tooltip.multiplayer_window.staff_shared = "Jeden seznam pro všechny nemocnice: kdo někoho najme první, ten ho má, ostatní uvidí dalšího"
-- OpenTH, 5 December 2026: picking a saved hospital (Argus)
multiplayer_window.saved_hospital = "%s: %s"
tooltip.multiplayer_window.colour_saved = "Vaše nemocnice v této uložené hře. Kliknutím vyberete jinou, kterou nemá žádný jiný hráč"
-- OpenTH, 20 December 2026: touch screens (Android)
touch_controls.menu = "NABÍDKA"
touch_controls.size = "VELIKOST TLAČÍTEK"
touch_controls.single_player = "Hra jednoho hráče"
touch_controls.size_menu = "Velikost tlačítek"
touch_controls.level_details = "O této úrovni"
touch_controls.hire = "Najmout"
touch_controls.hint = "Po mapě se pohybujete tahem prstu, dvěma prsty ji přiblížíte nebo oddálíte. Klepnutí je kliknutí, podržený prst pravé tlačítko. Tlačítka vlevo otevírají nabídku a chat. Předmět přesunete klepnutím nebo tažením a položíte ho dalším klepnutím na něj."
-- OpenTH, 21 December 2026: slow start (ageekhere)
multiplayer_window.slow_start_on = "Pomalý začátek: zapnuto"
multiplayer_window.slow_start_off = "Pomalý začátek: vypnuto"
multiplayer_window.slow_start_short = "pomalý začátek"
multiplayer_window.slow_start_left = "Pomalý začátek: %s ještě %s, pak %s"
multiplayer_window.slow_start_held = "Pomalý začátek: rychlost zůstává %s ještě %s."
multiplayer_window.slow_start_warning = "Pomalý začátek: za %s sekund se rychlost zvýší na %s."
multiplayer_window.slow_start_next = "Pomalý začátek: rychlost je teď %s, na %s."
multiplayer_window.slow_start_over = "Pomalý začátek skončil: rychlost je teď %s."
menu_options.minimap = "  MINIMAPA  "
multiplayer_window.menu_scoreboard = "  TABULKA SKÓRE  "
multiplayer_window.scores_header = "Skóre (1000: cíle splněny)"
multiplayer_window.scores_title = "Konečné pořadí"
multiplayer_window.scores_close = "Zavřít"
tooltip.multiplayer_window.slow_start = "Hra začne nejpomalejší rychlostí na 5 minut, pak 5 minut běží pomaleji a potom pokračuje normální rychlostí. Všichni vidí odpočet a dostanou varování před každou změnou"
-- OpenTH, 21 December 2026: touch controls and quick rooms in Settings (ageekhere, Argus)
accessibility_window.touch_controls = "Dotykové ovládání"
accessibility_window.quick_rooms_on = "Rychlé místnosti"
tooltip.accessibility_window.touch_controls = "Zapnuto: prst na dotykové obrazovce má vlastní ovládání (klepnutí je kliknutí, dlouhé podržení pravé kliknutí, tažení posouvá mapu, větší tlačítka a lišta s nabídkou). Vypnuto: prst funguje jako myš."
tooltip.accessibility_window.quick_rooms_on = "Zapnuto: nová místnost začne v nejmenší velikosti uprostřed obrazovky, s tlačítky - a + pro velikost, a okna se vloží po umístění dveří. Vypnuto: místnost nakreslíte myší jako v původní hře. Ve výchozím stavu zapnuto jen na Androidu."
