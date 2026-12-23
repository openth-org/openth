
--[[ Copyright (c) 2011 David "ChronosHD" Horváth & Adam Kirkósa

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
   A FEW NOTES
-------------------------------------------------------------------------------

As the Nowegian translation seemd very well structured, i've used that file.
Thanks for the Norwegian translators for their work.

-------------------------------------------------------------------------------
   READ BEFORE DOING ANY CHANGES
-------------------------------------------------------------------------------

Since the Hungarian language isn't in the original Theme Hospital game, this
file is split in two sections (A and B). The first section contains all the new
language strings, made by the Corsix-TH team, and the second section contains
the override translation of all the original english strings.

FORMATING AND HUNGARIAN LETTERS
This file contains UTF-8 text. Make sure your editor is set to UTF-8.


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

 -- SECTION B - OLD STRINGS (OVERRIDE)

   Huge section with all original strings, translated from english.



-----------------------------------------------------------------------------]]


-------------------------------------------------------------------------------
--   SECTION A - NEW STRINGS
-------------------------------------------------------------------------------


Font("unicode")
Language("Magyar", "Hungarian", "hu", "hun")
Inherit("English")
Encoding(utf8)
IsArabicNumerals(true)


-- 2. Faxes

fax = {
  choices = {
    return_to_main_menu   = "Vissza a főmenübe",
    accept_new_level    = "Ugrás a következő pályára",
    decline_new_level    = "Pálya folytatása még egy kicsit",
  },
}

letter = {
  dear_player      = "Kedves %s",
  custom_level_completed   = "Ez igen! Minden kitűzött célt elértél ezen az egyedi pályán!",
  return_to_main_menu    = "Szeretnél visszaugrani a főmenübe, vagy inkább játszol tovább?",
}

install = {
  title       = "--------------------------------- CorsixTH Beállítások ---------------------------------",
  th_directory      = "CorsixTH-nak a futáshoz szüksége van az eredeti (teljes vagy demó) játék adatfájljaira. Kérlek az alábbi választómenü segítségével keresd ki a Theme Hospital telepítőfájljait tartalmazó könyvtárat.",
  exit        = "Kilépés",
}


-- 3. Objects
object = {
  litter       = "Szemét",
}

tooltip.fax.close     = "Ablak bezárása az üzenet törlése nélkül"
tooltip.message.button    = "Bal klikk az üzenet megnyitásához"
tooltip.message.button_dismiss  = "Bal klikk az üzenet megnyitásához, jobb klikk a figyelmen kívül hagyáshoz"

-- 4. Menu
menu_options = {
  lock_windows     = "  Ablak rögzítése  ",
  edge_scrolling     = "  Görgetés széleknél  ",
  settings       = "  Beállítások  ",
}

menu_options_game_speed.pause   = "  Játék megállítása  "

-- The demo does not contain this string
menu_file.restart     = "  Újrakezdés  "

menu_debug = {
  jump_to_level               = "  UGRÁS PÁLYÁRA  ",
  transparent_walls           = "  (%1%) ÁTLÁTSZÓ FALAK  ",
  limit_camera                = "  KAMERA HATÁROLÁSA  ",
  disable_salary_raise        = "  FIZETÉSEMELÉS KIKAPCSOLÁSA  ",
  make_debug_fax              = "  FAX HIBAKERESÉS  ",
  make_debug_patient          = "  BETEG HIBAKERESÉS  ",
  cheats                      = "  (%1%) CSALÁSOK  ",
  lua_console                 = "  (%1%) LUA KONZOL  ",
  calls_dispatcher            = "  HÍVÁS ELOSZTÓ  ",
  dump_strings                = "  (%1%) SZTRINGEK LEMENTÉSE  ",
  dump_gamelog                = "  (%1%) JÁTÉK LOG LEMENTÉSE  ",
  map_overlay                 = "  TÉRKÉP RÉTEG  ",
  sprite_viewer               = "  SPRITE NÉZEGETŐ  ",
}
menu_debug_overlay = {
  none                        = "  SEMMI  ",
  flags                       = "  ZÁSZLÓK  ",
  positions                   = "  POZÍCIÓK  ",
  heat                        = "  HŐMÉRSÉKLET  ",
  byte_0_1                    = "  BYTE 0 & 1  ",
  byte_floor                  = "  BYTE TALAPZAT  ",
  byte_n_wall                 = "  BYTE N FAL  ",
  byte_w_wall                 = "  BYTE W FAL  ",
  byte_5                      = "  BYTE 5  ",
  byte_6                      = "  BYTE 6  ",
  byte_7                      = "  BYTE 7  ",
  parcel                      = "  TELEKRÉSZ  ",
}

-- 5. Adviser
adviser = {
  room_forbidden_non_reachable_parts = "A szoba jelenlegi elhelyezése elérhetetlenné tenne bizonyos részeket a kórház területén.",
  praise = {
    plants_are_well = "Kellemes látvány. Ügyesen gondoskodtál a növényekről. Szép munka.",
    few_have_to_stand = "Majdhogynem senkinek se kell állnia a kórházadban. A betegek hálásak ezért.",
    plenty_of_benches = "Rengetek az ülőhely, úgyhogy gond egy szál se.",
    plants_thriving = "Nagyon jó. A növények virítanak. Kellemes látvány. Ha így folytatod, még trófeát is kaphatsz értük."
  },
}

-- 6. Dynamic info
dynamic_info.patient.actions.no_gp_available   = "Várakozás, hogy több általános rendelőt építs"
dynamic_info.staff.actions.heading_for       = "Ide megy: %s"
dynamic_info.staff.actions.fired = "Elbocsájtott"

-- 7. Tooltip
tooltip.objects.litter     = "Szemét: Egy haszontalan tárgy, amit a beteg azért dobott a földre, mert nem talált szemetest."

-- Misc
misc.not_yet_implemented   = "(Még nem beépített)"
misc.no_heliport       = "Nem lett még új betegség felfedezve, vagy nincs helikopterleszálló ezen a pályán."


-- Main menu
main_menu = {
  new_game     = "Új játék",
  custom_level   = "Egyedi pálya",
  load_game   = "Betöltés",
  options     = "Beállítások",
  exit       = "Kilépés",
}

tooltip.main_menu = {
  new_game = "Egy teljesen új játék kezdése az alapoktól",
  custom_level = "Saját kórház építése egy egyedi pályán",
  load_game = "Elmentett játék betöltése",
  options = "Beállítások megváltoztatása",
  exit = "Ne, ne! Kérlek ne lépj ki!",
}

load_game_window = {
  caption = "Játék betöltése",
}

tooltip.load_game_window = {
  load_game =  "%s betöltése",
  load_game_number =  "%d betöltése",
  load_autosave = "Automatikus mentés betöltése",
}

custom_game_window = {
  caption = "Egyedi játék",
}

tooltip.custom_game_window = {
  start_game_with_name = "%s pálya betöltése",
}

save_game_window = {
  caption = "Játék mentése",
  new_save_game = "Új mentés",
}

tooltip.save_game_window = {
  save_game = "%s mentés felülírása",
  new_save_game = "Írd be az új mentés nevét",
}

menu_list_window = {
  back = "Vissza",
}

tooltip.menu_list_window = {
  back = "Ablak bezárása",
}

options_window = {
  browse = "Tallózás...",
  new_th_directory = "Itt egy új Theme Hospital telepítési útvonalat adhatsz meg. Amint kiválasztottad az új könyvtárat, a játék újraindul.",
  back = "Vissza",
}
graphics_window = {
  caption = "Graphics",
  fullscreen = "Teljes képernyő",
  width = "Szélesség",
  height = "Magasság",
  cancel = "Mégse",
}

tooltip.options_window = {
  language = "%s nyelv kiválasztása",
  browse = "Másik elérési útvonal kiválasztása a Theme Hospital fájljaihoz",
  back = "Beállítások ablak bezárása",
}
tooltip.graphics_window = {
  fullscreen_button = "Kattints a teljes képernyős módba való váltáshoz",
  width = "Add meg a kívánt szélességet",
  height = "Add meg a kívánt magasságot",
}

calls_dispatcher = {
  -- Dispatcher description message. Visible in Calls Dispatcher dialog
  summary = "%d hívás; %d hozzárendelve",
  staff = "%s - %s",
  watering = "Öntözés @ %d,%d",
  repair = "%s Javítás",
  close = "Bezárás",
}

tooltip.calls_dispatcher = {
  task = "Teendők listája - kattints, hogy megnyitsd a beosztott személyzet ablakát és a teendő helyszínéhez gördülj.",
  assigned = "Ez a doboz akkor van bejelölve, ha a teendőhöz már van rendelve alkalmazott.",
  close = "Hozzárendelő ablak bezárása",
}

cheats_window = {
  caption = "Csalás",
  warning = "Figyelem: Nem fogsz bónuszpontokat kapni a pálya végén, ha csalsz!",

  cheated = {
    no = "Csalás aktív: Nem",
    yes = "Csalás aktív: Igen",
  },
  cheats = {
    money = "Pénz csalás",
    all_research = "Minden kutatás kész csalás",
    emergency = "Vészhelyzet létrehozása",
    create_patient = "Beteg létrehozása",
    end_month = "Ugrás hónap végére",
    end_year = "Ugrás év végére",
    lose_level = "Pálya elvesztése",
    win_level = "Pálya megnyerése",
  },
  close = "Bezárás",
}

tooltip.cheats_window = {
  close = "Csalás párbeszédablak bezárása",
  cheats = {
    money = "Egyenleghez $10.000 hozzáadása.",
    all_research = "Összes kutatás kész.",
    emergency = "Vészhelyzet előidézése.",
    create_patient = "Beteg létrehozása a térkép határán.",
    end_month = "Ugrás hónap végére.",
    end_year = "Ugrás év végére.",
    lose_level = "Pálya elvesztése.",
    win_level = "Pálya megnyerése.",
  }
}

new_game_window = {
  easy = "Rezidens (Könnyű)",
  medium = "Doktor (Közepes)",
  hard = "Konzuláns (Nehéz)",
  tutorial = "Oktatópálya",
  cancel = "Mégse",
}

tooltip.new_game_window = {
  easy = "Amennyiben a szimulációs játék fogalma számodra új, ez az opció való neked.",
  medium = "Ez a középút, ajánlott ha bizonytalan vagy melyiket válaszd.",
  hard = "Ha hozzá vagy szokva az ilyenfajta játékokhoz és szeretnél kihívást, válaszd ezt",
  tutorial = "Ha szeretnél játék közben segítséget kapni a kezdéshez, jelöld be ezt a négyzetet",
  cancel = "Áh, nem is akarok igazán új játékot kezdeni!!",
}

lua_console = {
  execute_code = "Végrehajtás",
  close = "Bezárás",
}

tooltip.lua_console = {
  textbox = "Írd ide a Lua kódot a futtatáshoz",
  execute_code = "Beírt kód futtatása",
  close = "Konzol bezárása",
}

errors = {
  dialog_missing_graphics = "Sajnálom, a demó fájlok nem tartalmazzák ezt a párbeszédet",
  save_prefix = "Hiba mentés közben",
  load_prefix = "Hiba betöltés közben",
  map_file_missing = "Nem találom a %s fájlt ehhez a pályához!",
  minimum_screen_size = "Kérlek írj be olyan felbontást ami nagyobb mint %dx%d.",
  maximum_screen_size = "Kérlek olyan felbontást írj be ami kisebb mint 3000x2000.",
  unavailable_screen_size = "A felbontás amit szeretnél nem elérhető teljes képernyős módban.",
}

confirmation = {
  needs_restart = "Ezen beállítás megváltoztatása megköveteli CorsixTH újraindulását. Minden nem mentett állás el fog veszni. Biztos vagy benne hogy ezt szeretnéd?",
  abort_edit_room = "Éppen építesz vagy szerkesztesz egy szobát. Ha minden szükséges tárgyat elhelyezel, a szoba kész lesz, ellenkező esetben azonban törlődik. Folytatod?",
}

information = {
  custom_game = "Üdvözöllek a CorsixTH-ban. Jó szórakozást ehhez az egyedi pályához!",
  cannot_restart = "Sajnos ez az egyedi pálya az újrakezdés funkció implementálása előtt lett mentve.",
  level_lost = {
    "A fenébe! Elbuktál a pályán. Több szerencsét legközelebb!",
    "A vesztés oka:",
    reputation = "A hírneved %d alá esett.",
    balance = "A banki egyenleged %d alá esett.",
    percentage_killed = "Több mint %d százalékát ölted meg a betegeknek.",
  },
}

tooltip.information = {
  close = "Információs ablak bezárása",
}

-- Tips
totd_window = {
  tips = {
    "A kezdéshez minden kórháznak szüksége van egy recepciós asztalra és egy orvosi irodára (GP's office). Innentől kezdve minden azon múlik, hogy milyen betegek látogatják a kórházadat. Akárhogy is: egy gyógyszertár mindenképpen jó döntés.",
    "A gépek, mint például a Felfújó, karbantartást igényelnek. Alkalmazz egy-két ezermestert, hogy megjavítság a készülékeidet, máskülönben a személyzetet és a betegeket teszed ki veszélynek.",
    "Kis idő elteltével a személyezeted elfárad. Bizonyosodj meg róla, hogy építettél személyzeti szobát, hogy pihenni tudjanak.",
    "Helyezz el megfelelő mennyiségű radiátort, hogy a személyzeted és a betegek ne fázzanak, máskülönben szomorúak lesznek. Használd a térképet, hogy megtaláld azokat a helyeket a kórházadban, melyek fűtést igányelnek.",
    "Egy doktor szakképzettsége nagyban befolyásolja a diagnózisainak minőségét és gyorsaságát. Helyezz az orvosi irodába (GP's office) egy szakképzett doktort és nem lesz szükséged annyi diagnózishoz szükséges szobára.",
    "Rezidensek (junior) és doktorok úgy tudják fejleszteni a szaktudásukat, hogy a tréning szobában (training room) tanulnak egy konzutlánstól. Ha a konzultánsnak különleges szaktudása is van (segész, pszichológus vagy kutató), azt is átadja a tanulóinak.",
    "Próbáltad már beütni a faxba az európai segélyhívó számot (112)? Legyenek bekapcsolva a hangszóróid!",
    "A képernyőfelbontást, a nyelvet és más jellegzetességeket a beállítások alatt tudod meghatározni, mely elérhető a főmenüben és a játék közben is.",
    "Nem angol nyelvet választottál ki és angol szöveget látsz mindenfelé? Segíts nekünk lefordítani a hiányzó szövegeket a saját nyelvedre!",
    "A CorsixTH csapatnak erősítésre van szüksége! Szeretnél programozni, fordítani vagy grafikákat készíteni a CorsixTH-nak? Értesíts minket a Fórumban, a levelező listánkon vagy az IRC csatornánkon(corsix-th at freenode).",
    "Ha találsz valamilyen hibát, kérünk téged, jelezd azt a hibanyomkövetőnknél, a: th-issues.corsix.org címen!",
    "Minden szint teljesítéséhez különböző követelményeknek kell megfelelned, hogy a következő szintre léphess. Ellenőrizd az állapotjelző ablakot, hogy hogy állsz.",
    "Ha szerkeszteni vagy törölni szeretnél egy szobát, azt az alsó eszközsoron található szerkesztő gombbal tudod megtenni.",
    "Ha nagyon sok várakozó beteggel futsz össze, úgy tudod gyorsan megállapítani, hogy ki mire vár, hogy a szobák fölé húzod az egered mutatóját, .",
    "Kattints egy szoba ajtajára, hogy megjelenítsd az oda várakozó sort. Itt további finomhangolásokra van lehetőséged, mint például a sorrend megváltoztatása vagy egy-egy beteg másik szobához küldése.",
    "A nem elégedett személyzet gyakran fog fizetésemelést kérni. Győződj meg róla, hogy a személyzeted kényelmes körülmények között dolgozik és így elkerülheted ezt.",
    "A betegek várakozás közben szomlyasak lesznek, különösen akkor, ha a fűtés nagyon fel van tekerve! Helyezz el italautomatákat megfelelő helyeken, hogy egy kis pluszbevételhez juss.",
    "Véglegesen megszakíthatod egy beteg diagnózisának felállítását és megtippelheted a betegségét, ha már találkoztál azzal a kórral. Tudd viszont, hogy ez növeli a rossz gyógymód veszélyét, ami a páciens halálát jelenti.",
    "A vészhelyzetek kiváló pluszbevételt jelentenek abban az esetben, ha elegendő kapacitásod van ahhoz, hogy időben ellásd a betegeket.",
  },
  previous = "Előző tipp",
  next = "Következő tipp",
}

tooltip.totd_window = {
  previous = "Mutasd az előző tippet",
  next = "Mutasd az következő tippet",
}

-------------------------------------------------------------------------------
--   SECTION B - OLD STRINGS (OVERRIDE)
-------------------------------------------------------------------------------

-- Staff class
-- each of these corresponds to a sprite
staff_class = {
  nurse                 = "Nővér",
  doctor                = "Orvos",
  handyman              = "Gondnok",
  receptionist          = "Recepciós",
  surgeon               = "Sebész",
}

-- Staff titles
-- these are titles used e.g. in the dynamic info bar
staff_title = {
  receptionist          = "Recepciós",
  general               = "Általános", -- unused?
  nurse                 = "Nővér",
  junior                = "Rezidens",
  doctor                = "Doktor",
  surgeon               = "Sebész",
  psychiatrist          = "Pszichiáter",
  consultant            = "Konzuláns",
  researcher            = "Kutató",
}

-- Pay rises
pay_rise = {
   definite_quit = "Semmit sem tehetsz annak érdekében, hogy itt tarts. Elegem van ebből a helyből!",
   regular = {
     "Teljesen kimerültem. Szükségem van egy kis pihenésre és egy %d -os fizetésemelésre ha nem akarod látni, ahogy a folyosón nyafogok.",
     "Nagyon fáradt vagyok. Szükségem van egy kis pihenésre és egy %d -os emelésre, hogy összesen total% d -t keressek, te zsarnok!", --% d (rise)% d (new total)
     "Ne csináld már! Úgy dolgozom itt, mint egy igás ló. Adj egy %d -os bónuszt és a kórháznál maradok.", --% d (rise)
     "Annyira el vagyok keseredve. Követelek egy %d -os emelést, amivel összesen % d -t fogok keresni, különben végeztem ezzel a hellyel.", --% d (rise)% d (new total)
     "A szüleim azt mondták nekem, hogy az orvosi pályán sok pénzt fogok keresni. Úgyhogy adj nekedm egy %d -os emelést, máskülönben végeztünk egymással.", --% d (rise)
     "Mérges vagyok! Adj nekem rendes fizetést! Nagyjából %d elegendő is volna.", --% d (rise)
   },
   poached = "% d ajánlott nekem % s. Ha nem kapok ugyanennyit, lelépek.", --% d (new total)% s (Competitor)
}

-- Staff descriptions
staff_descriptions = {
  good = {
  [1] = "Nagyon gyors és szorgalmas.",
     [2] = "Nagyon lelkiismeretes és gondos.",
     [3] = "Nagyon sokoldalú.",
     [4] = "Barátságos és mindig jókedvű.",
     [5] = "Rettenetesen kitartó. Reggeltől estig dolgozik.",
     [6] = "Nagyon udvarias és jó modorú.",
     [7] = "Hihetetlenül tehetséges és hozzáértő.",
     [8] = "Nagyon szeret teljesíteni a munkában.",
     [9] = "Maximalista, aki soha nem adja fel.",
     [10] = "Mosolyával mindig jobb kedvre deríti az embereket.",
     [11] = "Elragadó, udvarias és segítőkész.",
     [12] = "Motivált és elkötelezett a munka iránt.",
     [13] = "Természetesen viselkedik és keményen dolgozik.",
     [14] = "Hűséges és barátságos.",
     [15] = "Figyelmes és lehet rá számítani vészhelyzetekben.",
  },
  misc = {
     [1] = "Golfozik.",
     [2] = "Kagylóbúvárkodik.",
     [3] = "Jégszobrai vannak.",
     [4] = "Szereti a borokat.",
     [5] = "Versenyez.",
     [6] = "Bungee jumpingol.",
     [7] = "Poháralátéteket gyűjt.",
     [8] = "Szeret koncerten a közönségre ugrani.",
     [9] = "Szeret szörfölni.",
     [10] = "Szeret folyókat tágítani.",
     [11] = "Whiskey-t párol.",
     [12] = "Csináld-magad szakember.",
     [13] = "Szereti a francia művészfilmeket.",
     [14] = "Sokszor játszik a Theme Park-kal.",
     [15] = "C-típusú bizonyítványa van.",
     [16] = "Motorversenyző.",
     [17] = "Hegedűn és csellón játszik.",
     [18] = "Megszállott vonatrajongó.",
     [19] = "Kutyabarát.",
     [20] = "Rádiós.",
     [21] = "Gyakran jár fürdőkbe.",
     [22] = "Bambuszács szakkör vezetője.",
     [23] = "Zöldségből készült szappantartói vannak.",
     [24] = "Részmunkaidős bányászengedélye van.",
     [25] = "Egy kvíműsor házigazdája.",
     [26] = "2. világháborús ereklyéket gyűjt.",
     [27] = "Szeret átalakítani.",
     [28] = "Rave és trip-hop zenét hallgat.",
     [29] = "Dezodorral öli meg a rovarokat.",
     [30] = "Kiszúrja a rossz standup-osokat.",
     [31] = "Vásárol a kórház bizottságának.",
     [32] = "Titokban kertészkedik.",
     [33] = "Hamis karórákat csempész.",
     [34] = "Egy rock'n'roll bandában énekes.",
     [35] = "Imád napközben televíziót nézni.",
     [36] = "Pisztrángra horgászik.",
     [37] = "Turista minden múzeumban.",

  },
  bad = {
     [1] = "Lassú és kicsinyes.",
     [2] = "Lusta és nem ambíciózus.",
     [3] = "Rosszul képzett és használhatatlan.",
     [4] = "Buta és fárasztó. Tartalékos katona.",
     [5] = "Alacsony tűrőképességű. Rossz a magatartása.",
     [6] = "Süket mint az ágyú. Káposzta szaga van.",
     [7] = "Piszkos munkát végez. Nem vállal nagy felelősséget.",
     [8] = "Nehezen koncentrál és könnyen elterelődik a figyelme. ",
     [9] = "Stresszre hajlamos és sok hibát vét.",
     [10] = "könnyen dühbe jön. Sok gyűlölet van benne.",
     [11] = "Inkorrekt és alkalmatlan.",
     [12] = "nem érdekli a munka. Tétlen.",
     [13] = "Felelőtlen és gondatlan.",
     [14] = "Zsémbes, ravasz és mindenki agyára megy.",
     [15] = "Arogáns és felsőbbrendűsködő.",
  },
}

-- Staff list
staff_list = {
  morale       = "Morál",
  tiredness    = "Fáradtság",
  skill        = "Szakismeret",
  total_wages  = "Teljes kereset",
}



-- Objects
object = {
  desk                  = "Íróasztal",
  cabinet               = "Szekrény",
  door                  = "Ajtó",
  bench                 = "Pad",
  table1                = "Asztal", -- unused object
  chair                 = "Szék",
  drinks_machine        = "Üdítőautomata",
  bed                   = "Ágy",
  inflator              = "Pumpa",
  pool_table            = "Biliárdasztal",
  reception_desk        = "Recepcióspult",
  table2                = "Asztal", -- unused object & duplicate
  cardio                = "Kardió",
  scanner               = "Szkenner",
  console               = "Konzol",
  screen                = "Képernyő",
  litter_bomb           = "Szemétbomba",
  couch                 = "Dívány",
  sofa                  = "Szófa",
  crash_trolley         = "Gurulós szekrény",
  tv                    = "TV",
  ultrascanner          = "Ultrahang",
  dna_fixer             = "DNS javító",
  cast_remover          = "Gipszhámozó",
  hair_restorer         = "Hajvisszanövesztő",
  slicer                = "Szeletelő",
  x_ray                 = "Röntgen",
  radiation_shield      = "Sugárzás elleni pajzs",
  x_ray_viewer          = "Röntgenvizsgáló",
  operating_table       = "Operálóasztal",
  lamp                  = "Lámpa", -- unused object
  toilet_sink           = "WC kagyló",
  op_sink1              = "WC kagyló",
  op_sink2              = "WC kagyló",
  surgeon_screen        = "Függöny",
  lecture_chair         = "Hallgatói szék",
  projector             = "Vetítő",
  bed2                  = "Ágy", -- unused duplicate
  pharmacy_cabinet      = "Gyógyszeres vitrin",
  computer              = "Számítógép",
  atom_analyser         = "Atomelemző",
  blood_machine         = "Vérkezelő-gép",
  fire_extinguisher     = "Tűzoltókészülék",
  radiator              = "Fűtőtest",
  plant                 = "Növény",
  electrolyser          = "Elektrolizáló",
  jelly_moulder         = "Zselésítő",
  gates_of_hell         = "Pokol kapuja",
  bed3                  = "Ágy", -- unused duplicate
  bin                   = "Szemetes",
  toilet                = "Mosdó",
  swing_door1           = "Lengőajtó",
  swing_door2           = "Lengőajtó",
  shower                = "Zuhany",
  auto_autopsy          = "Auto-boncoló",
  bookcase              = "Könyvespolc",
  video_game            = "Videojáték",
  entrance_left         = "Bejárat bal ajtó",
  entrance_right        = "Bejárat jobb ajtó",
  skeleton              = "Csontváz",
  comfortable_chair     = "Kényelmes szék",
}


-- Place objects window
place_objects_window = {
  drag_blueprint     = "Addig állítsd az alaprejzot, amíg megfelelő méretűnek nem találod,",
  place_door      = "Válaszd ki az ajtó helyét,",
  place_windows     = "Csinálj pár ablakot, ha szeretnél. Véglegesítsd, ha kész vagy",
  place_objects     = "Helyezd el a tárgyakat. Véglegesítsd, ha boldog vagy,",
  confirm_or_buy_objects   = "Befejezheted a szobát vagy vásárolhatsz még további tárgyakat is,",
  pick_up_object     = "Kattints egy tárgyra, hogy felemeld vagy válassz ki valami mást a dobozból",
  place_objects_in_corridor  = "Helyezd el a tárgyakat a folyosón",
}
-- Months
months = {
  "Jan",
  "Feb",
  "Már",
  "Ápr",
  "Máj",
  "Jún",
  "Júl",
  "Aug",
  "Szep",
  "Okt",
  "Nov",
  "Dec",
}

-- Date format
date_format.daymonth = "%1% %2:months%"

-- Graphs
graphs = {
  money_in   = "Bevétel",
  money_out  = "Kiadás",
  wages      = "Fizetések",
  balance    = "Mérleg",
  visitors   = "Látogatók",
  cures      = "Gyógyulások",
  deaths     = "Halálesetek",
  reputation = "Hírnév",

  time_spans = {
    "1 óra",
    "12 óra",
    "48 óra",
  }
}
-- Transactions
transactions = {
  --null               = S[8][ 1], -- not needed
  wages                = "Fizetések",
  hire_staff           = "Személyzet felvétele",
  buy_object           = "Tárgy vásárlása.",
  build_room           = "Szoba építése",
  cure                 = "Gyógyítás",
  buy_land             = "Telek felvásárlása",
  treat_colon          = "Kezelés:",
  final_treat_colon    = "Teljes kezelés:",
  cure_colon           = "Gyógyult:",
  deposit              = "Letét",
  advance_colon        = "Előlép:",
  research             = "Kutatás költsége",
  drinks               = "Bevétel: Üdítők",
  jukebox              = "Bevétel: Zenegép", -- unused
  cheat                = "Monopolipénz",
  heating              = "Fűtésköltség",
  insurance_colon      = "Biztosítás:",
  bank_loan            = "Hitel",
  loan_repayment       = "Banki letét",
  loan_interest        = "Banki kamat",
  research_bonus       = "Kutatási bónusz",
  drug_cost            = "Gógyszerár",
  overdraft            = "Hiteltúllépési kamat",
  severance            = "Végkielégítés",
  general_bonus        = "Általános bónusz",
  sell_object          = "Tárgy eladás",
  personal_bonus       = "Személyi bónsuz",
  emergency_bonus      = "Vészhelyzet bónusz",
  vaccination          = "Védőoltás",
  epidemy_coverup_fine = "Járványeltitkolási bírság",
  compensation         = "Kompenzáció",
  vip_award            = "VIP-jutalom",
  epidemy_fine         = "Járványbírság",
  eoy_bonus_penalty    = "Év végi bónusz/büntetés",
  eoy_trophy_bonus     = "Év végi trófea-bónusz",
  machine_replacement  = "Gépcsere",
}
-- Town map
town_map = {
  chat         = "Térképcsevegés",
  for_sale     = "Eladó",
  not_for_sale = "Nem eladó",
  number       = "Telekszám",
  owner        = "Tulajdonos",
  area         = "Telekfelszín",
  price        = "Telekár",
}


-- Rooms short
-- NB: includes some special "rooms"
-- reception, destroyed room and "corridor objects"
rooms_short = {
  reception         = "Recepció",
  destroyed         = "Megsemmisült",
  corridor_objects  = "Folyosói tárgyak",

  gps_office        = "Orvosi iroda",
  psychiatric       = "Pszichiátria",
  ward              = "Kórterem",
  operating_theatre = "Műtő",
  pharmacy          = "Gyógyszertár",
  cardiogram        = "Kardiogramm",
  scanner           = "Szkenner",
  ultrascan         = "Ultrahang",
  blood_machine     = "Vérgép",
  x_ray             = "Röntgen",
  inflation         = "Pumpa",
  dna_fixer         = "DNS-klinika",
  hair_restoration  = "Hajklinika",
  tongue_clinic     = "Nyelvklinika",
  fracture_clinic   = "Gipszelő",
  training_room     = "Tréningszoba",
  electrolysis      = "Elektrolizáló",
  jelly_vat         = "Kocsonyakád",
  staffroom         = "Személyzeti szoba",
  -- rehabilitation = "Rehabilitering", -- unused
  general_diag      = "Általános vizsgáló",
  research_room     = "Kutatószoba.",
  toilets           = "WC",
  decontamination   = "Fertőtlenítő",
}

-- Rooms long
rooms_long = {
  general           = "ÁLtalános", -- unused?
  emergency         = "Vészhelyzet",
  corridors         = "Folyosó",

  gps_office        = "Orvosi iroda",
  psychiatric       = "Pszichiátria",
  ward              = "Kórterem",
  operating_theatre = "Műtő",
  pharmacy          = "Gyógyszertár",
  cardiogram        = "Kardiogramm",
  scanner           = "Szkenner",
  ultrascan         = "Ultrahang",
  blood_machine     = "Vérgép",
  x_ray             = "Röntgen",
  inflation         = "Pumpa",
  dna_fixer         = "DNS-klinika",
  hair_restoration  = "Hajklinika",
  tongue_clinic     = "Nyelvklinika",
  fracture_clinic   = "Gipszelő",
  training_room     = "Tréning szoba",
  electrolysis      = "Elektrolizáló",
  jelly_vat         = "Kocsonyakád",
  staffroom         = "Személyzeti szoba",
  -- rehabilitation = "Rehabiliteringsrom", -- unused
  general_diag      = "Általános vizsgáló",
  research_room     = "Kutatószoba",
  toilets           = "WC",
  decontamination   = "Fertőtlenítő",
}
-- Drug companies
drug_companies = {
  "Gyógyi Neked Kft.",
  "Meggyógyít Zrt.",
  "Tabi Mámor Kft.",
  "Jótabletta Zrt.",
  "Mindenre Jó Zrt.",
}

-- Build rooms
build_room_window = {
  pick_department   = "Osztály kiválasztása",
  pick_room_type    = "Típus kiválasztása",
  cost              = "Ár: ",
}

-- Build objects
buy_objects_window = {
  choose_items      = "Elemek kiválasztása",
  price             = "Ár:",
  total             = "Összesen:",
}

-- Research
research = {
  categories = {
    cure            = "Gyógymód",
    diagnosis       = "Diagnózis",
    drugs           = "Gyógyszerek",
    improvements    = "Fejlesztések",
    specialisation  = "Specializáció",
  },

  funds_allocation  = "Tőke elosztás",
  allocated_amount  = "Elosztott összeg",
}

-- Research policy tooltip
tooltip.research_policy = {
research_progress = "Előrehaladottság ebben a felfedezés-kategóriában: %1%/%2%",
no_research = "Nem végzel kutatást ebben a kategóriában",
}

-- Policy screen
policy = {
  header            = "Kórházi szabályzat",
  diag_procedure    = "Diagnózis állása",
  diag_termination  = "Diagnózis lezárása",
  staff_rest        = "Személyzet pihenőre küldése",
  staff_leave_rooms = "Személyzet szobákból való kiküldése",

  sliders = {
    guess           = "Gyógykezelés megtippelése", -- belongs to diag_procedure
    send_home       = "Hazaküldés", -- also belongs to diag_procedure
    stop            = "Kezelés leállítása", -- belongs to diag_termination
    staff_room      = "Személyzeti szobába küldés", -- belongs to staff_rest
  }
}

-- Rooms
room_classes = {
  -- S[19][2] -- "corridors" - unused for now
  diagnosis  = "Diagnózis",
  treatment  = "Kezelés",
  clinics    = "Klinikák",
  facilities = "Egyéb létesítmények",
}
-- Insurance companies
insurance_companies = {
  out_of_business   = "Üzemen kívül",
  "Hattyúlevél Kft.",
  "Norfolk Hagyma Bt.",
  "Darázsheg Kft.",
  "Úszó Hólyag Zrt.",
  "Barát Béla Kft.",
  "DagiDezső Holdings",
  "Lusta Leon Vállalat",
  "Ping és Pong Kft.",
  "Vidám Biztosító Vállalat",
  "Szakszervezeti Biztosító",
  "Kölcsönös Előny Zrt.",
}

-- Menu root
-- Keep 2 spaces as prefix and suffix
menu = {
  file                  = "  Fájl  ",
  options               = "  Beállítások  ",
  display               = "  Nézet  ",
  charts                = "  Grafikonok  ",
  debug                 = "  Hibakeresés  ",
}

-- Menu File
menu_file = {
  load                  = "  (%1%) Betöltés  ",
  save                  = "  (%1%) Mentés  ",
  restart               = "  (%1%) Újrakezdés  ",
  quit                  = "  (%1%) Kilépés  ",
}
menu_file_load = {
  [1] = "  Mentés 1  ",
  [2] = "  Mentés 2  ",
  [3] = "  Mentés 3  ",
  [4] = "  Mentés 4  ",
  [5] = "  Mentés 5  ",
  [6] = "  Mentés 6  ",
  [7] = "  Mentés 7  ",
  [8] = "  Mentés 8  ",
}
menu_file_save = {
  [1] = "  Mentés 1  ",
  [2] = "  Mentés 2  ",
  [3] = "  Mentés 3  ",
  [4] = "  Mentés 4  ",
  [5] = "  Mentés 5  ",
  [6] = "  Mentés 6  ",
  [7] = "  Mentés 7  ",
  [8] = "  Mentés 8  ",
}

-- Menu Options
menu_options = {
  sound               = "  (%1%) Hang  ",
  announcements       = "  (%1%) Hangosbemondó  ",
  music               = "  (%1%) Zene  ",
  sound_vol           = "  Hangerő  ",
  announcements_vol   = "  Hangosbemondó hangereje  ",
  music_vol           = "  Zene hangereje  ",
  autosave            = "  Automatikus mentés  ",
  game_speed          = "  Játék sebessége  ",
  jukebox             = "  (%1%) Zenegép  ",
}

-- Menu Options Volume
menu_options_volume = {
  [10] = "  10%  ",
  [20] = "  20%  ",
  [30] = "  30%  ",
  [40] = "  40%  ",
  [50] = "  50%  ",
  [60] = "  60%  ",
  [70] = "  70%  ",
  [80] = "  80%  ",
  [90] = "  90%  ",
  [100] = "  100%  ",
}

-- Menu Options Game Speed
menu_options_game_speed = {
  slowest             = "  (%1%) Leglassabb  ",
  slower              = "  (%1%) Lassú  ",
  normal              = "  (%1%) Normál  ",
  max_speed           = "  (%1%) Maximum sebesség  ",
  and_then_some_more  = "  (%1%) Még egy kicsivel több  ",
}

-- Menu Display
menu_display = {
  high_res            = "  Jó felbontás  ",
  mcga_lo_res         = "  MCGA alacsony felbontás  ",
  shadows             = "  Árnyékok  ",
}

-- Menu Charts
menu_charts = {
  statement           = "  (%1%) Egyenleg  ",
  casebook            = "  (%1%) Esetek  ",
  policy              = "  (%1%) Szabályzat  ",
  research            = "  (%1%) Kutatás  ",
  graphs              = "  (%1%) Grafikonok  ",
  staff_listing       = "  (%1%) Személyzet  ",
  bank_manager        = "  (%1%) Bankár  ",
  status              = "  (%1%) Állapot  ",
  briefing            = "  Eligazítás  ",
}

-- Menu Debug
menu_debug = {
  object_cells        = "  Objektumcellák        ",
  entry_cells         = "  Bejáratcellák      ",
  keep_clear_cells    = "  Szabadon hagyandó cellák   ",
  nav_bits            = "  Navigációs bitek            ",
  remove_walls        = "  Falak eltávolítása        ",
  remove_objects      = "  Objektumok eltávolítása ",
  display_pager       = "  Személyhívó megjelenítése           ",
  mapwho_checking     = "  MAPWHO ellenőrzés        ",
  plant_pagers        = "  PLANT PAGERS        ",
  porter_pagers       = "  PORTER PAGERS       ",
  pixbuf_cells        = "  PIXBUff CELLS        ",
  enter_nav_debug     = "  NAV hibakereső beütése     ",
  show_nav_cells      = "  Navigációs cellák mutatása      ",
  machine_pagers      = "  Gép PAGEREK       ",
  display_room_status = "  Szoba állapotának mutatása       ",
  display_big_cells   = "  Nagy cellák mutatása    ",
  show_help_hotspot   = "  Segédpontok mutatása  ",
  win_game_anim       = "  Játék megnyerésének animációja       ",
  win_level_anim      = "  Pálya megnyerésének animációja      ",
  lose_game_anim = {
    [1]  = "  Játék elveszítése animáció 1  ",
    [2]  = "  Játék elveszítése animáció 2  ",
    [3]  = "  Játék elveszítése animáció 3  ",
    [4]  = "  Játék elveszítése animáció 4  ",
    [5]  = "  Játék elveszítése animáció 5  ",
    [6]  = "  Játék elveszítése animáció 6  ",
    [7]  = "  Játék elveszítése animáció 7  ",
  },
}

debug_patient_window = {
  caption = "Próbabeteg",
}

-- High score screen
high_score = {
  pos          = "Poz",
  player       = "Játékos",
  score        = "Eredmény",
  best_scores  = "Legjobbak csarnoka",
  worst_scores = "Szégyenfal",
  killed       = "Megölt", -- is this used?

  categories = {
    money             = "Pénz",
    salary            = "Kereset",
    clean             = "Tiszta",
    cures             = "Gyógyulás",
    deaths            = "Haláleset",
    cure_death_ratio  = "Gyógyulás és halálesetek aránya",
    patient_happiness = "Betegek elégedettsége",
    staff_happiness   = "Személyzet elégedettsége",
    staff_number      = "Személyzet száma",
    visitors          = "Látogatók",
    total_value       = "Teljes érték",
  },
}
-- Casebook screen
casebook = {
  reputation           = "népszerűség",
  treatment_charge     = "gyógyítás díja",
  earned_money         = "összegyüjtött pénz",
  cured                = "meggyógyítottak",
  deaths               = "halálesetek sázma",
  sent_home            = "hazaküldöttek száma",
  research             = "kutatás",
  cure                 = "gyógymód",
  cure_desc = {
    build_room         = "Javaslom építs ilyen szobát: %s", -- %s (room name)
    build_ward         = "Még mindíg szükség van egy kórteremre.",
    hire_doctors       = "Szükség van még orvosra.",
    hire_surgeons      = "Vegyél fel sebészt.",
    hire_psychiatrists = "Vegyél fel pszichológust.",
    hire_nurses        = "Vegyél fel nővért.",
    no_cure_known      = "Nincs ismert gyógymód.",
    cure_known         = "Van gyógymód.",
    improve_cure       = "Gyógymód fejlesztése",
  },
}

-- Tooltips
tooltip = {

  -- Build room window
  build_room_window = {
    room_classes = {
      diagnosis        = "Diagnózis",
      treatment        = "Kezelés",
      clinic           = "Klinikák",
      facilities       = "Egyéb létesítmények",
    },
    cost               = "Ár",
    close              = "Bezárás",
  },

  -- Toolbar
  toolbar = {
    bank_button        = "Bal gombbal (%s) a bankmenedzser-ablakod nyitod meg, jobbal pedig (%s) a banki kimutatást",
    balance            = "Egyenleged",
    reputation         = "Hírneved: ", -- NB: no %d! Append " ([reputation])".
    date               = "A dátum",
    rooms              = "Szobák építése (%s)",
    objects            = "Folyosók díszítése (%s)",
    edit               = "Szobák/tárgyak szerkesztése (%s)",
    hire               = "Alkalmazottak szerződtetése (%s)",
    staff_list         = "Személyzetmenedzsment (%s)",
    town_map           = "Várostérkép (%s)",
    casebook           = "Esetnapló (%s)",
    research           = "Kutatás (%s)",
    status             = "Állapot (%s)",
    charts             = "Grafikonok (%s)",
    policy             = "Házirend (%s)",
  },

  -- Hire staff window
  hire_staff_window = {
    doctors            = "Az elérhető doktorok áttekintése",
    nurses             = "Az elérhető nővérek áttekintése",
    handymen           = "Az elérhető ezermesterek áttekintése",
    receptionists      = "Az elérhető recepciósok áttekintése",
    prev_person        = "Előző személy",
    next_person        = "Következő személy",
    hire               = "A személy felvétele",
    cancel             = "Mégsem",
    doctor_seniority   = "A doktor fokozata (rezidens, doktor, konzuláns)",
    staff_ability      = "A jelentkező képességei",
    salary             = "Fizetés",
    qualifications     = "A doktor további végzettségei",
    surgeon            = "Sebész",
    psychiatrist       = "Pszichológus",
    researcher         = "Kutató",
  },

  -- Buy objects window
  buy_objects_window = {
    price              = "A tárgy ára",
    total_value        = "A megrendelt tárgyak összára",
    confirm            = "Tárgy(ak) megvásárlása",
    cancel             = "Mégsem",
    increase           = "Eggyel több tárgy vásárlása ebből",
    decrease           = "Eggyel kevesebb tárgy vásárlása ebből",
  },

  -- Staff list
  staff_list = {
    doctors            = "Az alkalmazott doktorok listájának megjelenítése",
    nurses             = "Az alkalmazott nővérek listájának megjelenítése",
    handymen           = "Az alkalmazott ezermesterek listájának megjelenítése",
    receptionists      = "Az alkalmazott recepciósok listájának megjelenítése",

    happiness          = "A kiválasztott alkalmazottak boldogsága",
    tiredness          = "A kiválasztott alkalmazottak fáradtsága",
    ability            = "A kiválasztott alkalmazottak képessége",
    salary             = "Az alkalmazott jelenlegi fizetése",

    happiness_2        = "Az alkalmazott morálja",
    tiredness_2        = "Az alkalmazottak fáradtsága",
    ability_2          = "Az alkalmazott képessége",

    prev_person        = "Következő oldal",
    next_person        = "Előző oldal",

    bonus              = "10 suzázalékos bónusz fizetése ennek az alkalmazottnak",
    sack               = "Az alkalmazott kirúgása",
    pay_rise           = "Az alkalmazott fizetésének megemelése 10 százalékkal",

    close              = "Kilépés és visszatérés a játékba",

    doctor_seniority   = "A doktor fokozata",
    detail             = "Részleteknek odafigyelés",

    view_staff         = "Személyre közelítés",

    surgeon            = "Képzett sebész",
    psychiatrist       = "Képzett pszichológus",
    researcher         = "Képzett kutató",
    surgeon_train      = "Sebésszé képzés mértéke: %d%%", -- %d (percentage trained)
    psychiatrist_train = "Pszichológussá képzés mértéke: %d%%", -- %d (percentage trained)
    researcher_train   = "Kutatóvá képzés mértéke: %d%%", -- %d (percentage trained)

    skills             = "További készségek",
  },

  -- Queue window
  queue_window = {
    num_in_queue       = "A sor hossza",
    num_expected       = "A recepciós szerint ennyien fognak nemsokára a sorba állni",
    num_entered        = "Ennyian jártak a szobában",
    max_queue_size     = "A sor maximális mérete",
    dec_queue_size     = "Sor maximális méretének csökkentése",
    inc_queue_size     = "Sor maximális méretének növelése",
    front_of_queue     = "Húzz egy beteget ehhez az ikonhoz, hogy a sor elejére állítsd",
    end_of_queue       = "Húzz egy beteget ehhez az ikonhoz, hogy a sor végére állítsd",
    close              = "Bezárás",
    patient            = "Húzd a betegeket a soron belül bal gombbal, küldd haza vagy a rivális kórházak valamelyikébe jobb gombbal.",
    patient_dropdown = {
      reception        = "Beteg küldése a recepcióhoz",
      send_home        = "Beteg hazaküldése",
      hospital_1       = "Beteg átirányítása egy másik kórházba",
      hospital_2       = "Beteg átirányítása egy másik kórházba",
      hospital_3       = "Beteg átirányítása egy másik kórházba",
    },
  },

  -- Main menu
  main_menu = {
    new_game           = "Új kampány kezdése",
    load_game          = "Korábbi játék betöltése",
    continue           = "Korábbi játék folytatása",
    network            = "Hálózati játék kezdése",
    quit               = "Kilépés",
    load_menu = {
      load_slot        = "  Mentés [slotnumber]  ", -- NB: no %d! Append " [slotnumber]".
      empty_slot       = "  Üres  ",
    },
  },
  -- Window general
  window_general = {
    cancel             = "Mégse",
    confirm            = "Megerősít",
  },
  -- Patient window
  patient_window = {
    close              = "Ablak bezárása",
    graph              = "Kattints, hogy átválts a beteg egészség-grafikonja és kezelésnaplója között",
    happiness          = "A beteg boldogsága",
    thirst             = "A beteg szomjúsága",
    warmth             = "A beteg melegség érzete",
    casebook           = "Részletek megjelenítése a személy betegségéről",
    send_home          = "A beteg elbocsátása ebből a kórházból",
    center_view        = "A kamera betegre rögzítése",
    abort_diagnosis    = "A beteg azonnali kezelése, a diagnózis befejezése helyett",
    queue              = "Részletek megjelenítése a beteg előtt álló sorról",
  },
  -- window
  staff_window = {
    name               = "Alkalmazott neve",
    close              = "Ablak bezárása",
    face               = "A személy arca - kattints, hogy megnyitsd a kezelőablakot",
    happiness          = "Boldogság",
    tiredness          = "Fáradtság",
    ability            = "Képesség",
    doctor_seniority   = "Doktor fokozata (Rezidens, Doktor, Konzuláns)",
    skills             = "Képességek",
    surgeon            = "Sebész",
    psychiatrist       = "Pszichológus",
    researcher         = "Kutató",
    salary             = "Fizetés",
    center_view        = "Kattints bal gombbal a közelítéshez, jobb gombbal pedig az alkalmazottak közötti lapozáshoz.",
    sack               = "Kirúgás",
    pick_up            = "Felkapás",
  },
  -- Machine window
  machine_window = {
    name               = "Név",
    close              = "Ablak bezárása",
    times_used         = "Ennyiszer volt használatban a gép",
    status             = "A gép állapota",
    repair             = "Ezermester hívása, hogy megjavítsa a gépet",
    replace            = "Gép kicserélése",
  },


  -- Handyman window
  -- Spparently handymen have their own set of strings (partly) containing "handyman".
  -- We could just get rid of this category and include the three prios into staff_window.
  handyman_window = {
    name               = "Ezermester neve", -- contains "handyman"
    close              = "Ablak bezárása",
    face               = "Ezermester arca", -- contains "handyman"
    happiness          = "Boldogság",
    tiredness          = "Fáradtság",
    ability            = "Képesség",
    prio_litter        = "Szemétszedés prioritásának növelése ennél az ezermesternél", -- contains "handyman"
    prio_plants        = "Növényápolás prioritásának növelése ennél az ezermesternél", -- contains "handyman"
    prio_machines      = "Gépszerelés prioritásának növelése ennél az ezermesternél", -- contains "handyman"
    salary             = "Fizetés",
    center_view        = "Ugrás az ezermesterre", -- contains "handyman"
    sack               = "Kirúgás",
    pick_up            = "Felkapás",
  },

  -- Place objects window
  place_objects_window = {
    cancel             = "Mégsem",
    buy_sell           = "Tárgyak vásárlása/eladása",
    pick_up            = "Tárgy felemelése",
    confirm            = "Megerősít",
  },

  -- Casebook
  casebook = {
    up                 = "Felfelé gördítés",
    down               = "Lefelé gördítés",
    close              = "Gyógyszeres könyv bezárása",
    reputation         = "A kezelés népszerűsége",
    treatment_charge   = "Kezelés költsége",
    earned_money       = "A kezelésből eddig befolyt bevétel",
    cured              = "Sikeres kezelések száma",
    deaths             = "Halálesetet előidéző kezelések száma",
    sent_home          = "Elutasított betegek száma",
    decrease           = "Ár csökkentése",
    increase           = "Ár növelése",
    research           = "Kattints, hogy a specializációkra szánt kutatási pénzt erre a kezelésre használd",
    cure_type = {
      drug             = "A kezeléshez gyógyszerre van szükség",
      drug_percentage  = "A kezeléshez gyógyszerre van szükség - a tiéd %d%% hatásos", -- %d (effectiveness percentage)
      psychiatrist     = "Pszichológus végzi ezt a kezelést",
      surgery          = "Sebész végzi ezt a kezelést",
      machine          = "Ehhez a kezeléshez egy gépre van szükség",
      unknown          = "Egyelőre nem tudod, hogy miként kell kezelni ezt a betegséget",
    },

    cure_requirement = {
      possible         = "Kezelni tudod ezt a betegséget",
      research_machine = "Fel kell találnod pár gépet, hogy ezt a betegséget kezelni tudd",
      build_room       = "Egy szoba megépítésére van szükség, hogy ezt a betegséget kezelni tudd", -- NB: no %s!
      hire_surgeons    = "Két sebészt kell alkalmaznod, hogy operációkat tudj végrehajtani",
      hire_surgeon     = "Egy második sebészre is szükséged van, hogy operációkat tudj végrehajtani",
      hire_staff       = "Az alábbi személyzetre van szükséged ehhez a kezeléshez: %s", -- %s (staff type)
      hire_staff_old   = "Az alábbi személyzetre van szükséged ehhez a kezeléshez: %s",
      build_ward       = "Ehhez a kezeléshez egy kórteremre van szükséged",
      ward_hire_nurse  = "Egy kórteremben dolgozó nővérre van szükséged ennek a betegségnek a kezeléséhez",
      not_possible     = "Még nem tudod kezelni ezt a betegséget",
    },
  },

  -- Statement
  statement = {
    close              = "Bezárás",
  },

  -- Research
  research = {
    close              = "Kutatás ablak bezárása",
    cure_dec           = "Kutatás mértékének csökkentése",
    diagnosis_dec      = "Berendezéskutatás mértékének csökkentése",
    drugs_dec          = "Gyógyszerkutatás mértékének csökkentése",
    improvements_dec   = "Fejlesztéskutatás mértékének csökkentése ",
    specialisation_dec = "Specializációs kutatás mértékének csökkentése",
    cure_inc           = "Kutatás mértékéne növelése",
    diagnosis_inc      = "Berendezéskutatás mértékének növelése",
    drugs_inc          = "Gyógyszerkutatás mértékének növelése",
    improvements_inc   = "Fejlesztéskutatás mértékének növelése",
    specialisation_inc = "Specializációs kutatás mértékének növelése",
    allocated_amount   = "A büdzséből erre szánt összeg",
  },

  -- Graphs
  graphs = {
    close              = "Grafikonok ablak bezárása",
    scale              = "Skála",
    money_in           = "Bevétel bekapcsolása/kikapcsolása",
    money_out          = "Kiadás bekapcsolása/kikapcsolása",
    wages              = "Fizetések bekapcsolása/kikapcsolása",
    balance            = "Banki egyenleg bekapcsolása/kikapcsolása",
    visitors           = "Látogatók számának bekapcsolása/kikapcsolása",
    cures              = "Sikeres kezelések számának bekapcsolása/kikapcsolása",
    deaths             = "Halálozások számának bekapcsolása/kikapcsolása",
    reputation         = "Hírnév bekapcsolása/kikapcsolása",
  },

  -- Town map
  town_map = {
    people             = "Emberek bekapcsolása/kikapcsolása",
    plants             = "Növények bekapcsolása/kikapcsolása",
    fire_extinguishers = "Poroltók bekapcsolása/kikapcsolása",
    objects            = "Táryak bekapcsolása/kikapcsolása",
    radiators          = "Radiátorok bekapcsolása/kikapcsolása",
    heat_level         = "Hő bekapcsolása/kikapcsolása",
    heat_inc           = "Hőmérséklet növelése",
    heat_dec           = "Hőmérséklet csökkentése",
    heating_bill       = "Gázszámla",
    balance            = "Egyenleg",
    close              = "Térkép bezárása",
  },

  -- Jukebox.
  jukebox = {
    current_title      = "Zenegép",
    close              = "Zenegép bezárása",
    play               = "Zenegép elindítása",
    rewind             = "Visszatekerés",
    fast_forward       = "Előretekerés",
    stop               = "Zenedoboz megállítása",
    loop               = "Lejtászás végtelenítése",
  },

  -- Bank Manager
  bank_manager = {
    hospital_value     = "A kórház pillanatnyi értéke",
    balance            = "Bankegyenleged",
    current_loan       = "Kölcsöneid jelenlegi mértéke",
    repay_5000         = "$5000 visszafizetése a banknak",
    borrow_5000        = "$5000 hitel felvétele",
    interest_payment   = "Havi kamat",
    inflation_rate     = "Éves inflációs ráta",
    interest_rate      = "Éves kamatráta",
    close              = "Ablak bezárása",
    insurance_owed     = "Ennyivel tartozik neked %s", -- %s (name of debitor)
    show_graph         = "%s várható kifizetésének mértéke", -- %s (name of debitor)
    graph              = "%s várható kifizetéseinek grafikonja", -- %s (name of debitor)
    graph_return       = "Visszatérés az előző nézetre",
  },

  -- Status
  status = {
    percentage_cured   = "A betegek %d% -át kell meggyógyítanod. Egyelőre %d% -ot gyógyítottál meg",
    thirst             = "A betegek szomjúsága összesen",
    close              = "Az áttekintő ablak bezárása",
    population_chart   = "A diagramm, ami a azt mutatja, hogy a helyi lakosság mekkora részét gyógyította meg egy-egy kórház",
    win_progress_own   = "A nyeréshez szükséges kritérium teljesítettségének mutatása",
    reputation        = "A népszerűségednek legalább ennyinek kell lennie: %d. Jelenleg ennyi: %d",
    population        = "A helyi lakosság legalább %d%% -ának kell a te kórházadba jönnie",
    warmth             = "A betegek melegség érzete összesen",
    percentage_killed  = "A cél az, hogy a betegeid legfeljebb %d%% -át öld meg. Eddig %d%% -ukat ölted meg",
    balance        = "A banki egyenlegednek legalább ennyinek kell lennie: %d. Jelenleg ennyi: %d",
    value          = "A kórházad értékének legalább ennyinek kell lennie: $%d. Jelenleg ennyi: $%d",
    win_progress_other = "%s nyerési előremenetelének mutatása", -- %s (name of competitor)
    num_cured        = "Legalább %d beteget kell meggyógyítanod. Eddig ennyit gyógyítottál meg: %d",
    happiness          = "A kórházad betegeinek boldogsága",
  },

  -- Policy
  policy = {
    close              = "Ablak bezárása",
    staff_leave        = "Kattintással utasíthatod a jelenleg nem elfoglalt orvosaidat a többiek megsegítésére",
    staff_stay         = "Kattintással maradásra utasítod az adott orvost abban a szobában, ahová helyezted",
    diag_procedure     = "Ha egy orvos diagnózisa kevésbé biztos, mint a HAZAKÜLDÉS korlátja, a beteget hazaküldik. Ha a diagnózis biztosabb, mint a KEZELÉS MEGTIPPELÉSE mérték, a beteget kezelni fogják",
    diag_termination   = "Egy beteg diagnosztizálása addig tart, ameddig a doktorok bizonyossága el nem éri a FOLYAMAT LEÁLLÍTÁSA szintet vagy pedig meg nem próbálnak minden lehetséges diagnósztizáló eszközt",
    staff_rest         = "Azt mutatja, hogy mennyire lehet fáradt a személyzet, mielőtt a személyzeti szobába menne",
  },

  -- Pay rise window
  pay_rise_window = {
    accept             = "Beleegyezés a fizetésemelésbe",
    decline            = "Nem emeled a fizetést - inkább kirúgod",
  },

  -- Watch
  watch = {
    hospital_opening   = "Építési idő: ennyi időd maradt a kórházad nyitásáig. Kattintással azonnal megnyithatod a kórházat.",
    emergency          = "Vészhelyzet: azt mutatja, hogy mennyi időd van az összes veszélyeztetett beteged meggyógyítására",
    epidemic           = "Járvány: ennyi időd maradt felszámolni a járványt. Ha az időd lejárt VAGY egy fertőző beteg elhagyja a kórházadat, egy tisztiorvos jön látogatóba. A gombbal az beoltás üzemmódot tudod be illetve kikapcsolni. Kattints egy betegre, hogy beoltasd egy nővérrel.",
  },

  -- Rooms
  rooms = {
    gps_office         = "A betegek az orvosi irodában konzultálnak orvosaikkal és kapják meg leleteik eredményét",
    psychiatry         = "Az pszichiátra meggyógyítja az őrülteket és segít más betegséket diagnosztizálásában, azonban a működtetéséhez szükséged van egy pszichológus végzettségű orvosra",
    ward               = "A kórtermek mind a diagnosztizálásra, mind pedig a kezelésre alkalmasak. Ide kerülnek a betegek megfigyelésre és felépülésre egyaránt, melyhez egy nővérre van szükség",
    operating_theatre  = "A műtőnek a működéshez két szebész végzettségű orvosra van szüksége",
    pharmacy           = "Egy nővér osztja ki a megfelelő gyógyszereket a betegeknek",
    cardiogram         = "Egy doktor kezeli a kardiogrammot a diagnózis felállításához",
    scanner            = "Egy doktor kezeli a szkennert a diagnózis felállításához",
    ultrascan          = "Egy doktor kezeli az ultrahangot a diagnózis felállításához",
    blood_machine      = "Egy doktor kezeli a vérgépet a diagnózis felállításához",
    x_ray              = "Egy doktor kezeli a röntgent a diagnózis felállításához",
    inflation          = "Egy doktor kezeli a fejfúvót a duzzadt fejű betegek kezeléséhez",
    dna_fixer          = "Egy doktor kezeli a DNS-javítót az idegen DNS-es betegek kezeléséhez",
    hair_restoration   = "Egy doktor kezeli a hajnövesztőt a kopasz betegek kezeléséhez ",
    tongue_clinic      = "Egy doktor kezeli a nyelvmetszőt a petyhüdt nyelvű betegek kezeléséhez",
    fracture_clinic    = "Egy nővér üzemelteti a gipszklinikát a törött csontok helyreállításához",
    training_room      = "A tréning szoba doktorok továbbképzésére alkalmas, ha egy konzuláns fokozatú doktor üzemelteti",
    electrolysis       = "Egy doktor kezeli az elektrolizálót a hajitiszes betegek kezeléséhez ",
    jelly_vat          = "Egy doktor kezeli a zselékádat a kocsonyásodott betegek gyógyításához ",
    staffroom          = "Doktorok, nővérek és ezermesterek pihennek a személyzeti szobában, hogy kiheverjék fáradalmaikat",
    -- rehabilitation  = S[33][27], -- unused
    general_diag       = "Egy doktor tudja ellátni az általános kivizsgálót az elsődleges diagnózis felállításához. Olcsó és sokszor nagyon hatásos",
    research_room      = "Kutató végzettségű orvosok tudnak kifejleszteni új gépeket és gyógyszereket a kutatószobában",
    toilets            = "Építs WC-t annak érdekében, hogy a betegeid ne csináljanak nagy felfordulást a kórházadban!",
    decontamination    = "Egy doktor kezeli a fertőtlenítő készüléket a radioaktív betegek gyógyításához",
  },

  -- Objects
  objects = {
    -- NB: most objects do not have a tooltip because they're not (extra-)buyable
    desk                 = "Íróasztal: Nélkülönözhetetlen az orvosok számára. Erre teszik a számítógépüket.",
    cabinet              = "Szekrény: Kórlapokat, jegyzeteket és kutatási anyagokat tartalmaz.",
    door                 = "Ajtó: az emberek gyakran nyitják és csukják ezeket.",
    bench                = "Pad: helyet teremt a várakozó betegeknek, kényelmesebbé téve ezzel a múló perceket.",
    table1               = "Asztal (eltávolított): magazinokat tartalmaz, hogy a betegeknek gyorsabban teljes az idő.",
    chair                = "Szék: ide ül a beteg, hogy elmondja a bajait.",
    drinks_machine       = "Italautomata: Csökkenti a betegek szomját és egy kis bevételt hoz neked.",
    bed                  = "Ágy: az igazán beteg emberek ezen fekszenek.",
    inflator             = "Pumpa: .",
  },
}

-- Confirmation
confirmation = {
  quit                 = "Tényleg ki szeretnél lépni a játékból? ",
  return_to_blueprint  = "Biztosan vissza szeretnél lépni tervrajz módba?",
  replace_machine      = "Biztosan ki szeretnéd cserélni %s-t ennyiért $%d?", -- %s (machine name) %d (price)

  overwrite_save       = "Egy állás már létezik ezen a helyen. Biztos hogy felül akarod írni?",
  delete_room          = "Biztosan le akarod bontani ezt a szobát?",
  sack_staff           = "Biztos hogy ki akarod rúgni ezt a dolgozót?",
  restart_level        = "Biztos hogy újra akarod kezdeni ezt a pályát?",
}

-- Miscellangelous
-- Category of strings that fit nowhere else or we are not sure where they belong.
-- If you think a string of these fits somewhere else, please move it there.
-- Don't forget to change all references in the code and other language files.
misc = {
  grade_adverb = {
    mildly     = "lágyan",
    moderately = "közepesen",
    extremely  = "extrémen",
  },
  done  = "Kész",
  pause = "Megállít",

  send_message     = "Üzenet küldése %d játékosnak", -- %d (player number)
  send_message_all = "Üzenet küldése az összes játékosnak",

  save_success = "Mentés sikeres",
  save_failed  = "HIBA: Mentés sikertelen",

  hospital_open = "Korház megnyitott",
  out_of_sync   = "A játék kiesett a szinkronból",

  load_failed  = "Nem tudtam betölteni az állást",
  low_res      = "Alacsony felbontás.",
  balance      = "Egyenleg:",

  mouse        = "Egér",
  force        = "Kényszerít",
}

-- Original credits (untranslated)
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
  [12] = ":Designed and Created by",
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
  [31] = ":Programming",
  [32] = ",",
  [33] = "Mark Webley",
  [34] = "Matt Chilton",
  [35] = "Matt Sullivan",
  [36] = "Rajan Tande",
  [37] = " ",
  [38] = " ",
  [39] = " ",
  [40] = ":Art",
  [41] = ",",
  [42] = "Gary Carr",
  [43] = "Jo Rider",
  [44] = "Andy Bass",
  [45] = "Adam Coglan",
  [46] = " ",
  [47] = " ",
  [48] = " ",
  [49] = ":Additional Programming",
  [50] = ",",
  [51] = "Ben Deane",
  [52] = "Gary Morgan",
  [53] = "Jonty Barnes",
  [54] = " ",
  [55] = " ",
  [56] = " ",
  [57] = ":Additional Art",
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
  [68] = ":Intro Sequence",
  [69] = ",",
  [70] = "Stuart Black",
  [71] = " ",
  [72] = " ",
  [73] = " ",
  [74] = ":Music and Sound Effects",
  [75] = ",",
  [76] = "Russell Shaw",
  [77] = "Adrian Moore",
  [78] = " ",
  [79] = " ",
  [80] = " ",
  [81] = ":Additional Music",
  [82] = ",",
  [83] = "Jeremy Longley",
  [84] = "Andy Wood",
  [85] = " ",
  [86] = " ",
  [87] = " ",
  [88] = ":Announcer Voiceover",
  [89] = ",",
  [90] = "Rebecca Green",
  [91] = " ",
  [92] = " ",
  [93] = " ",
  [94] = ":Level Design",
  [95] = ",",
  [96] = "Wayne Imlach",
  [97] = "Natalie White",
  [98] = "Steven Jarrett",
  [99] = "Shin Kanaoya",
  [100] = " ",
  [101] = " ",
  [102] = " ",
  [103] = ":Scripting",
  [104] = ",",
  [105] = "James Leach",
  [106] = "Sean Masterson",
  [107] = "Neil Cook",
  [108] = " ",
  [109] = " ",
  [110] = " ",
  [111] = ":R&D",
  [112] = " ",
  [113] = ":Graphics Engine",
  [114] = ",",
  [115] = "Andy Cakebread",
  [116] = "Richard Reed",
  [117] = " ",
  [118] = " ",
  [119] = " ",
  [120] = ":R&D Support",
  [121] = ",",
  [122] = "Glenn Corpes",
  [123] = "Martin Bell",
  [124] = "Ian Shaw",
  [125] = "Jan Svarovsky",
  [126] = " ",
  [127] = " ",
  [128] = " ",
  [129] = ":Library and Tools",
  [130] = " ",
  [131] = "Dos and Win 95 Library",
  [132] = ",",
  [133] = "Mark Huntley",
  [134] = "Alex Peters",
  [135] = "Rik Heywood",
  [136] = " ",
  [137] = " ",
  [138] = " ",
  [139] = ":Network Library",
  [140] = ",",
  [141] = "Ian Shippen",
  [142] = "Mark Lamport",
  [143] = " ",
  [144] = " ",
  [145] = " ",
  [146] = ":Sound Library",
  [147] = ",",
  [148] = "Russell Shaw",
  [149] = "Tony Cox",
  [150] = " ",
  [151] = " ",
  [152] = " ",
  [153] = ":Installer Programming",
  [154] = ",",
  [155] = "Andy Nuttall",
  [156] = "Tony Cox",
  [157] = "Andy Cakebread",
  [158] = " ",
  [159] = " ",
  [160] = " ",
  [161] = ":Moral Support",
  [162] = ",",
  [163] = "Peter Molyneux",
  [164] = " ",
  [165] = " ",
  [166] = " ",
  [167] = ":Testing Manager",
  [168] = ",",
  [169] = "Andy Robson",
  [170] = " ",
  [171] = " ",
  [172] = " ",
  [173] = ":Lead Testers",
  [174] = ",",
  [175] = "Wayne Imlach",
  [176] = "Jon Rennie",
  [177] = " ",
  [178] = " ",
  [179] = " ",
  [180] = ":Play Testers",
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
  [203] = "And all our other Work Experience Play Testers",
  [204] = " ",
  [205] = " ",
  [206] = " ",
  [207] = ":Technical Support",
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
  [222] = ":With thanks to:",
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
  [237] = ":Documentation",
  [238] = ",",
  [239] = "Mark Casey",
  [240] = "Richard Johnston",
  [241] = "James Lenoel",
  [242] = "Jon Rennie",
  [243] = " ",
  [244] = " ",
  [245] = " ",
  [246] = ":Documentation & Packaging Design",
  [247] = ",",
  [248] = "Caroline Arthur",
  [249] = "James Nolan",
  [250] = " ",
  [251] = " ",
  [252] = " ",
  [253] = ":Localisation Project Manager",
  [254] = ",",
  [255] = "Carol Aggett",
  [256] = " ",
  [257] = " ",
  [258] = " ",
  [259] = ":Localisation",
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
  [283] = ":Production",
  [284] = ",",
  [285] = "Rachel Holman",
  [286] = " ",
  [287] = " ",
  [288] = " ",
  [289] = ":Producer",
  [290] = ",",
  [291] = "Mark Webley",
  [292] = " ",
  [293] = " ",
  [294] = " ",
  [295] = ":Associate Producer",
  [296] = ",",
  [297] = "Andy Nuttall",
  [298] = " ",
  [299] = " ",
  [300] = " ",
  [301] = ":Operations",
  [302] = ",",
  [303] = "Steve Fitton",
  [304] = " ",
  [305] = " ",
  [306] = " ",
  [307] = ":Company Administration",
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
  [320] = ":Company Management",
  [321] = ",",
  [322] = "Les Edgar",
  [323] = "Peter Molyneux",
  [324] = "David Byrne",
  [325] = " ",
  [326] = " ",
  [327] = ":All at Bullfrog Productions",
  [328] = " ",
  [329] = " ",
  [330] = " ",
  [331] = ":Special Thanks to",
  [332] = ",",
  [333] = "Everyone at Frimley Park Hospital",
  [334] = " ",
  [335] = ":Especially",
  [336] = ",",
  [337] = "Beverley Cannell",
  [338] = "Doug Carlisle",
  [339] = " ",
  [340] = " ",
  [341] = " ",
  [342] = ":Keep On Thinking",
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
confirmation.maximum_screen_size = "Az általad beállított képernyőfelbontás magasabb mint 3000 X 2000. Van lehetőség ilyen felbontások beállítására, viszont ezekhez erősebb hardver szükségeltetik az akadozásmentes futtatáshoz. Biztosan folytatod?"
confirmation.music_warning = "Mielőtt kiválaszthatnád az mp3-akat amelyek játék közben fognak szólni szükséged lesz az smpeg.dll nevű (vagy azzal egyenértékű) file-ra, különben nem lesz zene. Folytatod?"
menu_options_wage_increase.deny = " MEGTAGAD"
menu_options_wage_increase.grant = " ENGEDÉLYEZ"
tooltip.audio_window.audio_button = "Minden hang ki/be kapcsolása"
tooltip.audio_window.audio = "Ki vagy bekapcsol"
tooltip.options_window.folder = "Könyvtár opciók"
tooltip.options_window.customise = "További beállítások, hogy finomhangolhasd a játékélményt"
tooltip.update_window.download = "Látogasd meg a letöltőoldalt, hogy megszerezhesd a CorsixTH legfrissebb verzióját"
tooltip.update_window.ignore = "A frissítés kihagyása. Újra értesítést fogsz kapni róla, amikor legközelebb elindítod a CorsixTH-t"
tooltip.folders_window.browse_font = "Válassz másik betűtípusfile-t"
tooltip.folders_window.screenshots_location = "Alaphelyzetben a kilopott képek a konfigurációs file-ok könyvtárába kerülnek. Amennyiben máshova szeretnéd menteni őket csak tallózd ki a számodra megfelelő célkönyvtárat."
tooltip.folders_window.reset_to_default = "Elérési út alaphelyzetbe állítása ( %1% )"
tooltip.folders_window.back = "Menü bezárása, és vissza a Beállításokhoz"
tooltip.folders_window.audio_music = "Válaszd ki az mp3 file-jaid elérési útját. A könyvtárt először létre kell hoznod, utána pedig  ki kell választanod."
tooltip.folders_window.unicode_font = "Szükség van egy olyan betűtípusfile elérési útjára, amely alkalmas a magyar nyelv betűit Unicode karakterek segítségével megjeleníteni. Amennyiben ezt elmulasztod nem leszel képes olyan nyelveket beállítani, amelyeknek szükségük van a játék eredeti nyelvében nem fellelhető karakterekre. Például: orosz és kínai"
tooltip.folders_window.savegames = "Alaphelyzetben a játék mentéseit tartalmazó file-ok a konfigurációs file-ok könyvtárába kerülnek. Amennyiben máshova szeretnéd menteni őket csak tallózd ki a számodra megfelelő célkönyvtárat."
tooltip.folders_window.browse = "Tallózz elérési utat"
tooltip.folders_window.browse_screenshots = "Válassz másik könyvtárat a kilopott képeidnek"
tooltip.folders_window.browse_music = "Válassz másik könyvtárat a zenéidnek"
tooltip.folders_window.no_font_specified = "Még nem adtál meg betűtípusfile elérési utat!"
tooltip.folders_window.not_specified = "Még nem adtál meg könyvtár elérési utat!"
tooltip.folders_window.browse_saves = "Válassz másik könyvtárat az elmentett játékállásaidnak"
tooltip.folders_window.default = "Alapértelmezett elérési út"
tooltip.folders_window.theme_hospital_install = "Az eredeti Theme Hospital telepítési helye (szükséges a CorsixTH futtatásához)"
tooltip.customise_window.alien_dna_only_by_emergency = "Mivel nincsenek megfelelő animációink az idegen DNA-val rendelkező páciensek megjelenítésére, ezért ők csak vészhelyzetek esetén jelennek meg a kórházadban. Ha szeretnéd, hogy ne csak ilyen esetekben jöjjenek, akkor ezt kapcsold ki"
tooltip.customise_window.enable_avg_contents = "Ha szeretnéd, hogy a játék megjegyezze milyen extra tárgyakkal szoktad a szobákat általában berendezni, akkor kapcsold be ezt"
tooltip.customise_window.back = "Menü bezárása, és vissza a Beállításokhoz"
tooltip.customise_window.movies = "Ezzel le tudod tiltani az összes átvezető videót"
tooltip.customise_window.disable_fractured_bones_females = "Mivel csak félkész animációink van a törött csontú női páciensek megjelenítésére, ezért ők nem jelennek meg a kórházadban. Ha mégis szeretnéd, hogy érkezzenek ilyen betegek is, akkor ezt kapcsold ki"
tooltip.customise_window.play_intro = "A bevezető videó (intro) ki/be kapcsolása - az átvezető videóknak engedélyezve kell lenniük, ha szeretnéd ezt bekapcsolni"
tooltip.customise_window.allow_user_actions_while_paused = "Az eredeti Theme Hospitalban a játékos csak a felső menüt használhatta ha a játék szüneteltetve volt. Ez az alapbeállítás a CorsixTH-ban is, de ha ezt bekapcsolod, akkor szüneteltetés alatt is elérsz minden menüt"
update_window.caption = "Frissítés elérhető!"
update_window.new_version = "Új verzió:"
update_window.current_version = "Jelenlegi verzió:"
update_window.download = "Ugrás a letöltőoldalra"
update_window.ignore = "Kihagy és tovább a főmenühöz"
errors.disable_fractured_bones_females = "MEGJEGYZÉS: a törött csontú női páciens animációja nem tökéletes"
errors.alien_dna_only_by_emergency = "MEGJEGYZÉS: nincsenek megfelelő animációink az idegen DNA-val rendelkező páciensek helyes megjelenítésére (például: leülés, ajtón kopogás, stb.), ezért amikor ezeket a cselekvéseket végzik olyankor átváltoznak normális kinézetűre, majd annak végeztével vissza. Az idegen DNA-val rendelkező páciensek csak akkor jelennek meg, ha a pálya file-jában ezt beállítottad"
errors.load_quick_save = "Hiba történt: a gyorsmentés betöltése sikertelen volt, mivel nem állt rendelkezésre betölthető állás. Nincs ok az aggodalomra,  ugyanis most létrehoztunk neked egyet!"
folders_window.theme_hospital_install = "TH adat"
folders_window.music_location = "Válaszd ki a könyvtárat ahol a zenéidet tárolod"
folders_window.audio_music = "MP3-ak"
folders_window.new_th_location = "Itt tudsz beállítani új Theme Hospital telepítési könyvtárat. Mihelyst kiválasztod a játék újra fog indulni."
folders_window.caption = "Könyvtár elérési utak"
folders_window.screenshots = "Kilopott képek"
folders_window.unicode_font = "Betűtípus"
folders_window.savegames = "Játékállások"
folders_window.back = "Vissza"
folders_window.savegames_location = "Válaszd ki a könyvtárat ahová a játékállásaid kerüljenek"
folders_window.screenshots_location = "Válaszd ki a könyvtárat ahová a kilopott képeid kerüljenek"
customise_window.enable_avg_contents = "Átlagos tartalmak"
customise_window.option_on = "Be"
customise_window.allow_user_actions_while_paused = "Építés szüneteltetés közben"
customise_window.option_off = "Ki"
customise_window.play_intro = "Bevezető videó lejátszása"
customise_window.caption = "Egyéni beállítások"
customise_window.back = "Vissza"
customise_window.movies = "Általános átvezető videó vezérlő"
customise_window.alien_dna_only_by_emergency = "Alien páciensek"
customise_window.disable_fractured_bones_females = "Törött Csontok"
options_window.folder = "Könyvtárak"
options_window.customise = "Személyre szab"
audio_window.audio = "Fő hangerő"
menu_options.twentyfour_hour_clock = " 24 ÓRÁS MEGJELENÍTÉS"
menu_options.wage_increase = " FIZETÉSIGÉNYEK"
install.ok = "OK"
install.cancel = "Mégse"
adviser.research.drug_improved_1 = "A kutatórészleged feljavította a %s szer hatását."
adviser.warnings.no_desk_7 = "Most hogy leraktál egy recepciós pultot mi lenne ha felvennél egy recepcióst is? Amíg ez meg nincs nem fogsz tudni páciensekkel foglalkozni!"
adviser.warnings.researcher_needs_desk_1 = "A Kutatónak szüksége van egy íróasztalra aminél dolgozhatna."
adviser.warnings.no_desk_6 = "Már van egy recepciósod. Mi lenne, ha leraknál neki egy recepciós pultot, ahol dolgozhatna?"
adviser.warnings.nurse_needs_desk_1 = "Minden Nővérkének szüksége van egy saját íróasztalra, ahol dolgozhat."
adviser.warnings.researcher_needs_desk_2 = "A kutatód boldog, hogy megengedted neki, hogy szünetet tartson. Ha a kutatórészleg személyzetének bővítését fontolgatod ne felejtsd el, hogy mindegyiknek szüksége lesz külön asztalra."
adviser.warnings.no_desk_5 = "Éppen ideje volt már, hamarosan megérkeznek az első betegek!"
adviser.warnings.no_desk_4 = "A recepciósnak szüksége van egy saját pultra, hogy üdvözölhesse az érkező betegeket"
adviser.warnings.researcher_needs_desk_3 = "Minden Kutatónak szüksége van egy íróasztalra aminél dolgozhat."
adviser.warnings.cannot_afford_2 = "Nincs elég pénzed a számládon ehhez a vásárláshoz!"
adviser.warnings.nurse_needs_desk_2 = "A nővérke boldog, hogy megengedted neki, hogy szünetet tartson. Ha a kórtermeid személyzetének bővítését fontolgatod ne felejtsd el, hogy mindegyiknek szüksége lesz külön asztalra."

-------------------------------------------------------------------------------
--   Multiplayer (network play): the room, game options, auctions, bots and the rest
--   of the multiplayer windows. Translated from english.lua; the keys
--   missing here show in English.
-------------------------------------------------------------------------------
hotkey_window.ingame_mp_chat = "Többjátékos csevegés"
hotkey_window.ingame_mp_next_hospital = "Következő kórház (MP)"
hotkey_window.ingame_mp_own_hospital = "Saját kórház (MP)"
main_menu.multiplayer = "Többjátékos"
map_editor_window.pages.camera_n = "Kamera %d"
map_editor_window.pages.heliport_n = "Helikopter-leszálló %d"
map_editor_window.pages.player = "Játékos %d"
menu.map_size = "TÉRKÉPMÉRET"
menu_map_size.size = "  ÚJ TÉRKÉP %d x %d  "
menu_player_count.players_5 = "  5 JÁTÉKOS  "
menu_player_count.players_6 = "  6 JÁTÉKOS  "
menu_player_count.players_7 = "  7 JÁTÉKOS  "
menu_player_count.players_8 = "  8 JÁTÉKOS  "
multiplayer_window.add_assistant_short = "+ Új segítő"
multiplayer_window.add_bot = "várakozás játékosra... (kattints: bot hozzáadása)"
multiplayer_window.ask_amount = "Összeg: $%d"
multiplayer_window.ask_asked = "Elküldve. Várakozás a válaszra."
multiplayer_window.ask_balance_line = "Az egyenlege: $%d."
multiplayer_window.ask_button = "Kérés"
multiplayer_window.ask_caption = "Pénzt kérsz tőle: %s"
multiplayer_window.ask_decline = "Elutasítás"
multiplayer_window.ask_declined_note = "%s elutasította a pénzküldést ($%d)."
multiplayer_window.ask_line = "%s pénzt kér tőled: $%d."
multiplayer_window.ask_money = "Kérj egy játékostól"
multiplayer_window.ask_no_money_asker_note = "%s nem tudott neked fizetni."
multiplayer_window.ask_no_money_note = "Nem tudsz fizetni: $%d."
multiplayer_window.ask_pay = "Fizetés: $%d"
multiplayer_window.ask_sent_note = "Kérés: $%d, tőle: %s. Várakozás a válaszra."
multiplayer_window.ask_staff_caption = "Kérés tőle: %s"
multiplayer_window.ask_staff_line = "%s ezt az alkalmazottat kéri tőled:"
multiplayer_window.ask_staff_for_line = "Neki: %s, helyiség: %s"
multiplayer_window.ask_staff_send = "Küldés"
multiplayer_window.ask_staff_keep = "Megtartás"
multiplayer_window.ask_staff_sent_note = "Kérted tőle: %s, ezt: %s. Várakozás a válaszra."
multiplayer_window.ask_staff_declined_note = "%s megtartja: %s."
multiplayer_window.ask_staff_button = "Elkérés"
multiplayer_window.ask_staff_price_banner = "NEKED FIZETNEK: $%d, csak ha átküldöd"
multiplayer_window.ask_staff_confirm_free = "Megkéred %s játékost, hogy küldje át %s dolgozót, ingyen?"
multiplayer_window.ask_staff_confirm_price = "Megkéred %s játékost, hogy küldje át %s dolgozót $%d összegért? Csak akkor fizetsz, ha átküldi."
multiplayer_window.assistant_named = "%s (%s segítője)"
multiplayer_window.assistant_starting = "indul..."
multiplayer_window.assistant_no = "nem"
multiplayer_window.assistant_yes = "igen"
multiplayer_window.assistants_caption = "Segítő"
multiplayer_window.auction_back = "Vissza az árverésre"
multiplayer_window.auction_bid = "Licit: $%d"
multiplayer_window.auction_borrow_tooltip = "$5,000 kölcsönkérése a banktól"
multiplayer_window.auction_close = "Bezár"
multiplayer_window.auction_dropped = "Kiszálltál."
multiplayer_window.auction_going_once = "Először..."
multiplayer_window.auction_going_twice = "Másodszor..."
multiplayer_window.auction_leader = "Legmagasabb licit: $%d, %s"
multiplayer_window.auction_leading = "Te vezetsz. Várj a többiekre."
multiplayer_window.auction_loan = "$%d, hitel $%d"
multiplayer_window.auction_loan_note = "A bank $%d kölcsönt adott neked a(z) %d. telek kifizetésére."
multiplayer_window.auction_loan_tooltip = "Az egyenleged és a banki hiteled"
multiplayer_window.auction_no_money = "Nem tudod megadni a következő licitet."
multiplayer_window.auction_no_money_loan = "Nem tudod megadni a következő licitet: vegyél fel hitelt a lenti + gombbal."
multiplayer_window.auction_not_paid = "A(z) %d. telek nem kelt el: %s nem tudta kifizetni a licitjét ($%d)."
multiplayer_window.auction_not_sold = "A(z) %d. telek nem kelt el."
multiplayer_window.auction_out = "kiesett"
multiplayer_window.auction_pass = "Kiszállok"
multiplayer_window.auction_paused = "Az árverés alatt a játék áll."
multiplayer_window.auction_price = "Ár: $%d, minden licit +$%d"
multiplayer_window.auction_repay_tooltip = "$5,000 visszafizetése a hitelből"
multiplayer_window.auction_sold = "A(z) %d. telket %s vette meg: $%d."
multiplayer_window.auction_started = "%s meg akarja venni a(z) %d. telket. Mások is akarhatják, ezért árverésre kerül."
multiplayer_window.auction_title = "Telekárverés: %d. telek"
multiplayer_window.auction_wants = "%s meg akarja venni a kiemelt telket."
multiplayer_window.auction_bid_more = "Minden licit +$%d."
multiplayer_window.auction_winning = "Nyerő licitáló"
multiplayer_window.auction_wait = "Árverés folyik, kérlek várj..."
multiplayer_window.auction_watching = "A földed nem határos ezzel a telekkel."
multiplayer_window.auctions_all = "Minden telek"
multiplayer_window.auctions_caption = "Telekárverések"
multiplayer_window.auctions_near = "Vitatott"
multiplayer_window.auctions_none = "Ki"
multiplayer_window.back = "Vissza"
multiplayer_window.back_to_lobby = "Vissza a lobbiba"
multiplayer_window.bot_named = "%s (%s)"
multiplayer_window.bot_remove = "   kattints: eltávolítás"
multiplayer_window.bot_kind_easy = "könnyű bot"
multiplayer_window.bot_kind_normal = "normál bot"
multiplayer_window.bot_kind_hard = "nehéz bot"
multiplayer_window.bot_menu_easy = "Könnyű"
multiplayer_window.bot_menu_normal = "Normál"
multiplayer_window.bot_menu_hard = "Nehéz"
multiplayer_window.bot_starting = "a bot indul..."
multiplayer_window.caption = "Többjátékos"
multiplayer_window.cert_changed_help = "%s tanúsítványa nem az, amelyre a játék legutóbb emlékezett. Vagy újra beállították a szervert, vagy valaki van közted és a szerver között. A játék nem csatlakozott. Ha tudod, hogy a szervernek új tanúsítványa van, töröld a sorát ebből: %s, és csatlakozz újra."
multiplayer_window.chat_private_in = "%s (neked): %s"
multiplayer_window.chat_private_out = "Neki (%s): %s"
multiplayer_window.chat_team_in = "%s (csapatnak): %s"
multiplayer_window.chat_team_out = "Csapatnak: %s"
multiplayer_window.chat_to = "Neki (%s):"
multiplayer_window.chat_to_all = "Mindenkinek:"
multiplayer_window.chat_to_team = "Csapatnak:"
multiplayer_window.chat_to_allies = "Szövetségeseknek:"
multiplayer_window.chat_allies_in = "%s (szövetségeseknek): %s"
multiplayer_window.chat_allies_out = "Szövetségeseknek: %s"
multiplayer_window.choose_level_first = "Előbb válassz szintet vagy mentett játékot."
multiplayer_window.clear_destroyed_room = "Elbontod a lerombolt szobát? Ára: $%d. A hely utána szabad lesz másra."
multiplayer_window.colour_names[1] = "Sárga"
multiplayer_window.colour_names[2] = "Piros"
multiplayer_window.colour_names[3] = "Lila"
multiplayer_window.colour_names[4] = "Fehér"
multiplayer_window.colour_names[5] = "Zöld"
multiplayer_window.colour_names[6] = "Kék"
multiplayer_window.colour_names[7] = "Türkiz"
multiplayer_window.colour_names[8] = "Fekete"
multiplayer_window.connect = "Csatlakozás"
multiplayer_window.connecting = "Csatlakozás ide: %s..."
multiplayer_window.continue_save = "Folytatás: %s"
multiplayer_window.continuing = "mentés: %s"
multiplayer_window.create = "Létrehozás"
multiplayer_window.data_mismatch_help = "A szerver Theme Hospital fájljai a játék egy másik kiadásából származnak, mint a tieid (a pályák és a többjátékos térképek eltérnek), és a két kiadással a játékok nem maradnának egyformák. Állítsd be a CorsixTH-t a szerverével azonos kiadásra (Beállítások, Mappabeállítások, Theme Hospital helye), például a GOG-os verzióra, és csatlakozz újra."
multiplayer_window.demo_not_supported = "A Theme Hospital demóváltozatát használod. Ez a szerver minden játékot a teljes játék saját példányából indít, amelyet a demó nem tud megnyitni. Az online játékhoz állítsd be az OpenTH-ban a teljes játékot (GOG, Steam, az EA alkalmazás vagy az eredeti CD) a Beállítások, Mappabeállítások, Theme Hospital helye alatt, és csatlakozz újra."
multiplayer_window.disconnect = "Kapcsolat bontása"
multiplayer_window.download = "%s letöltése a GitHubról"
multiplayer_window.emergency_refused = "A vészhelyzet elutasítása %d hírnévbe került a kórháznak."
multiplayer_window.encrypted = "Titkosított kapcsolat (TLS)"
multiplayer_window.every_plot_auctioned = "minden telek árverésre kerül"
multiplayer_window.game_options = "Játékbeállítások"
multiplayer_window.get_version = "A szerver verziójának letöltése (%s)"
multiplayer_window.goal_limit = "határ:"
multiplayer_window.goal_other.balance = "%s: egyenleg (%s $%d), most $%d"
multiplayer_window.goal_other.num_cured = "%s: meggyógyított betegek (%s %d), eddig %d"
multiplayer_window.goal_other.percentage_cured = "%s: meggyógyított betegek (%s %d%%), most %d%%"
multiplayer_window.goal_other.percentage_killed = "%s: elhunyt betegek (%s %d%%), most %d%%"
multiplayer_window.goal_other.reputation = "%s: hírnév (%s %d), most %d"
multiplayer_window.goal_other.value = "%s: a kórház értéke (%s $%d), most $%d"
multiplayer_window.goal_target = "cél:"
multiplayer_window.goals_done = "teljesítve"
multiplayer_window.goals_failed_other = "%s kórháza nem teljesítette a szint céljait. Segíts neki talpra állni a jövő év végéig (pénzzel vagy személyzettel), különben az egész csapat veszít."
multiplayer_window.goals_failed_team = "A kórházad nem teljesítette a szint céljait. Hozd helyre a jövő év végéig, különben az egész csapat veszít. A többi játékos küldhet neked pénzt vagy személyzetet."
multiplayer_window.goals_failing = "bukásra áll"
multiplayer_window.goals_open = "-"
multiplayer_window.goals_reached_loan = "A kórházad teljesíti a szint összes célját, de még tartozik a banknak: $%d. Fizesd vissza a hitelt (kattints lent a pénzedre), és akkor teljesítettnek számít."
multiplayer_window.goals_reached_other = "%s kórháza teljesítette a szint céljait. Még hátravan: %s."
multiplayer_window.goals_reached_team = "A kórházad teljesítette a szint céljait! Még hátravan: %s."
multiplayer_window.goals_recovered = "%s kórháza már nem bukik el a szint céljain."
multiplayer_window.helpers_off = "Szövetséges botok építenek: ki"
multiplayer_window.helpers_on = "Szövetséges botok építenek: be"
multiplayer_window.hold_left = "A játék legkésőbb %s múlva folytatódik."
multiplayer_window.hold_win = "Várakozás, amíg %s válaszol a faxra..."
multiplayer_window.hold_ready = "Kész: %s"
multiplayer_window.hold_reading = "Még olvas: %s"
multiplayer_window.hold_press_x = "Kattints az X-re, ha kész vagy."
multiplayer_window.hold_read_on = "Kész vagy. Tovább olvashatsz."
multiplayer_window.ask_research_line = "%s megvenné tőled ezt a kutatást:"
multiplayer_window.ask_research_free_line = "%s arra kér, hogy oszd meg vele ingyen ezt a kutatást:"
multiplayer_window.ask_research_price_line = "NEKED FIZETNEK: $%d, amint elfogadod."
multiplayer_window.ask_research_sell = "ELADOM ezt a kutatási tudást ennyiért: $%d"
multiplayer_window.ask_research_share = "MEGOSZTOM ezt a kutatási tudást"
multiplayer_window.ask_research_keep = "MEGTARTOM ezt a kutatási tudást"
multiplayer_window.ask_research_sent_note = "Kutatást kértél tőle: %s. Várakozás a válaszra."
multiplayer_window.ask_research_declined_note = "%s megtartja a kutatását."
multiplayer_window.menu_chat_history = "  CSEVEGÉS ELŐZMÉNYEI  "
multiplayer_window.chat_history_caption = "Csevegés előzményei"
multiplayer_window.chat_history_all = "Minden üzenet"
multiplayer_window.chat_history_players = "Csak játékosok"
multiplayer_window.chat_history_empty = "Még senki sem írt semmit."
menu_options_minimap = {
  show = "  MEGJELENÍTÉS  ",
  bottom_left = "  BAL ALUL  ",
  top_left = "  BAL FELÜL  ",
  top_right = "  JOBB FELÜL  ",
  bottom_right = "  JOBB ALUL  ",
}
multiplayer_window.is_ready = "kész"
multiplayer_window.join = "Belépés"
multiplayer_window.keep_playing = "Játék folytatása"
multiplayer_window.kick_player = "%s eltávolítása a szobából"
multiplayer_window.move_to_hospital = "Átköltözés a(z) %d. kórházba (csere: %s)"
tooltip.multiplayer_window.move_hospital = "Jobb klikk: átköltözés egy bot által játszott kórházba"
multiplayer_window.kicked = "%s, a szoba tulajdonosa, kitett a szobából."
multiplayer_window.leave = "Szoba elhagyása"
multiplayer_window.level = "%d. szint"
multiplayer_window.level7_breakthrough = "Orvosi áttörés: %s elsőként fedezte fel: %s. Jutalom: $%d."
multiplayer_window.level7_breakthrough_bonus = "Áttörési bónusz"
multiplayer_window.level7_job_fair = "Az állásbörze nyitva: ebben a hónapban szakemberek vannak a felvehetők listáján."
multiplayer_window.level7_job_fair_soon = "Jövő hónapban állásbörze nyílik: sebészek, pszichiáterek, kutatók és konzulánsok kerülnek a felvehetők listájára. Aki előbb jön, előbb fog."
multiplayer_window.level7_quarter = "Egészségügyi Minisztérium rangsora: a negyedév legtöbb betegét %s gyógyította meg (%d), és hírnevet nyer."
multiplayer_window.level7_race_bonus = "Versenyvészhelyzeti bónusz"
multiplayer_window.level7_race_emergency = "Versenyvészhelyzet: most minden kórház ugyanazt a vészhelyzetet kapja. Aki elsőként menti meg az összes beteget, jutalma $%d és hírnév."
multiplayer_window.level7_race_won = "%s mentette meg elsőként a versenyvészhelyzet összes betegét. Jutalma: $%d."
multiplayer_window.level7_rat_bounty = "Patkányfejpénz"
multiplayer_window.level7_trick_of_month = "A hónap trükkje: %s féláron kapható a hónap végéig."
multiplayer_window.level7_truce_over = "A fegyverszünet véget ért: mostantól vehetők piszkos trükkök (TÖBBJÁTÉKOS > PISZKOS TRÜKKÖK)."
multiplayer_window.level_chosen = "%d. szint: %s, legfeljebb %d játékos"
multiplayer_window.level_intro_6 = "Vészhelyzet! A város kórházai minden esetet fogadnak, amit a helikopter ide tud szállítani. Az első évben havonta négyszer jön, sorban a kórházaidhoz: februártól felfújt fejű és pszichiátriai esetek (meg néhány a gyógyszertárnak), májustól műtős esetek, júniustól lógó nyelvek és csonttörések. Májusban minden kórház lógó nyelvű betegeket kap, ezért a Nyelvklinikát kutasd ki időben. A vészhelyzet elutasítása hírnévbe kerül, de a betegek elvesztését most jobban megbocsátják, és a vészhelyzeti betegeket átküldheted egy barátod kórházába, ahol meg tudják gyógyítani őket. Amíg a vészhelyzetek tartanak, kevesebb beteg jön magától; a második évtől többen jönnek, és két-három havonta járvány söpör végig minden kórházon. A patkányoknak is tetszik itt. Szerződtess konzulánsokat, amíg lehet: a kilencedik hónaptól csak rezidensek keresnek munkát. A győzelemhez minden kórháznak 550 hírnév, $60,000 a bankban, 150 meggyógyított beteg, 40 százalékos gyógyítási arány és a Haladási jelentésben látható kórházérték kell."
multiplayer_window.level_intro_7 = "Könyörtelen. A város minden kórháza a legjobb akar lenni, és egyik sem játszik tisztán. Márciusig fegyverszünet van; utána havonta nyílnak meg a piszkos trükkök: először patkánytámadás, lejárató kampány és elromlott kazán, júniustól gonosz gondnokok, járványok és kémkedés, szeptembertől kényszervészhelyzetek és fejvadászok, a második évtől pedig minden trükk legerősebb fokozata. Havonta egy trükk féláron kapható, a legtöbbet lemaradt kórház mindegyikért feleannyit fizet, a vezető pedig másfélszer annyit. Érdemes harcolni az állásbörzékért: áprilisban, októberben, jövő áprilisban és jövő októberben sebészek, pszichiáterek, kutatók és konzulánsok kerülnek a felvehetők listájára, aki előbb jön, előbb fog. Augusztusban, februárban és a következő augusztusban minden kórház egyszerre ugyanazt a vészhelyzetet kapja, és aki elsőként menti meg az összes beteget, jutalma $10,000 és hírnév. Aki elsőként fedezi fel a röntgent, a szkennert vagy a vérgépet, szintén $10,000 a jutalma (az ellopott tervek nem számítanak), és minden negyedévben a legtöbb beteget meggyógyító kórház hírnevet nyer. A riválisod által küldött patkányokért lelövésükkor $100 jár darabonként. A gépek itt gyorsabban kopnak, és négy földrengés rázza meg a várost, mindegyik erősebb az előzőnél. A győzelemhez a kórháznak 650 hírnév, $150,000 a bankban, 300 meggyógyított beteg, 55 százalékos gyógyítási arány és a Haladási jelentésben látható kórházérték kell. Négy játékossal a város Matroftt térképe."
multiplayer_window.level_intro_8 = "A Team Town, Matroftt térképe, két-a-kettő ellen való: a négy kórház párokban áll a város közepén, a csapattársak egymás mellett, és minden oldalon rengeteg eladó föld van. Tedd a barátaidat ugyanabba a csapatba, és versenyezz a másik párral. A győzelemhez minden kórháznak 650 hírnév, $100,000 a bankban, 200 meggyógyított beteg, 50 százalékos gyógyítási arány és a Haladási jelentésben látható kórházérték kell. Két vagy három játékossal egy másik város térképén játszható."
multiplayer_window.level_intro_9 = "A Kereszteződés, Matroftt térképe, nyolc kórháznak ad helyet: a város három sorban háromszor három részre oszlik, nyolc már körülfalazott kórházzal négy kis eladó telek körül középen, ahol az utak keresztezik egymást. A négy sarki kórház valamivel nagyobb. Négy vagy kevesebb játékosnál csak a sarkok kelnek el, és a többi kórház is eladó. A betegek a város minden széléről érkeznek. A győzelemhez minden kórháznak 650-es hírnév, 150 000 $ a bankban, 300 meggyógyított beteg, 55 százalékos gyógyulási arány és a Haladási jelentésben látható kórházérték kell."
multiplayer_window.level_intro_everest = "Mount Everest. Hat városnegyed fekszik a világ legmagasabb hegyének lábánál, három a régi főtértől északra és három attól délre, mind egyforma elrendezésű. Minden játékos egy kórházzal kezd egy negyedben; a körülötte álló öt kisebb épület eladó, ahogy a tér melletti négy nagy épület és a téren álló négy ház is, úgyhogy számíts rá, hogy árveréseken licitálsz a szomszédaid ellen a telkekért. A hegy nyugtalan: az első négy évben négyhavonta földrengés rázza meg a völgyet, évről évre kicsit erősebb, úgyhogy tartsd munkában a karbantartóidat. Minden földrengés lavinákat indít a lejtőkön: a főrengés után tíz napig sérült hegymászók érkeznek minden kórházba, erősebb rengés után több, úgyhogy csinálj helyet a várótermekben. Amikor a földrengések véget érnek, a hegymászószezon minden áprilisban és októberben nagyjából száz extra beteget hoz. Szerződtess konzulánsokat, amíg lehet. A völgy orvosi egyeteme nem éli túl az első évet, és a második évtől a harmadik év végéig csak rezidensek keresnek munkát; egy oktatóterem sokat számít. A szobák és a kutatás a kampány 9. szintjéig érnek: minden, kivéve a DNS-javítót és a zselékádat. A győzelemhez minden kórháznak 800-as hírnév, 400 000 $ a bankban, 1000 meggyógyított beteg, 60 százalékos gyógyulási arány és a Haladási jelentésben látható kórházérték kell. Két-négy játékosnál a sarkokban lévő negyedeket foglalják el, és a többi kezdőkórház is eladó."
multiplayer_window.level_intro_specialists = "A Specialists három kórház közös játéka: egymás mellett állnak ugyanabban az utcában. Minden kórháznak szerepe van. Az Elme pszichiátereket, a Test sebészeket, a Labor kutatókat vesz fel; a szakterület nélküli orvosok és minden más személyzet mindenkié. A kutatást igénylő szobák el vannak osztva a szerepek között, így minden kórház csak a sajátjait kutatja, a többit a csapattársaitól kapja. Küldjetek egymásnak kutatásokat és szakorvosokat, és küldjétek át egymásnak azokat a betegeket, akiket nem tudtok kezelni. Ami már megvan, azt mindig szabad fejleszteni. Nyugatról keletre a kórházak sorrendje Elme, Test, Labor, a játékosok színeinek sorrendjében; mindenki az első napon tudja meg a szerepét. A játékhoz mind a három kórház kell, együttműködésben: töltsétek fel az üres helyeket botokkal. Együtt nyertek, ha mindhárom kórháznak megvan a 700-as hírnév, a 200 000 $ a bankban, a 300 meggyógyított beteg, az 55 százalékos gyógyulási arány és a Haladási jelentésben látható kórházérték."
multiplayer_window.specialists_role_mind = "Elme (pszichiáterek)"
multiplayer_window.specialists_role_body = "Test (sebészek)"
multiplayer_window.specialists_role_lab = "Labor (kutatók)"
multiplayer_window.specialists_your_role = "Kórházad szerepe a csapatban: %s. Csak te kutathatod ezeket a szobákat: %s. A többi szakorvost nem veheted fel: kérd őket a csapattársaidtól, és küldd el nekik, amire szükségük van."
multiplayer_window.specialists_team = "A csapatod: %s. Cserélj velük kutatást és személyzetet, és küldd át nekik azokat a betegeket, akiket nem tudsz kezelni."
multiplayer_window.specialists_not_yours = "Ezt a csapatodban csak az a kórház kutathatja, amelynek a szerepe: %s. Kérd el a csapattársadtól."
multiplayer_window.triage_need_players = "3-5 kórház kell, együttműködésben: adjatok hozzá botokat"
multiplayer_window.level_intro_triage = "A Triage három, négy vagy öt kórház közös játéka egyetlen telepen. Az elülső kórház a főút mellett minden új beteget megkap. Ez építi az orvosi irodákat és a diagnosztikai szobákat, szakterület nélküli orvosokat vesz fel, és senkit sem gyógyít meg: amint egy beteg diagnózist kapott, magától átsétál egy olyan hátsó kórházhoz, amelyikben megvan a kezeléséhez szükséges szoba. A hátsó kórházak két oldalon állnak: a pszichiátriáé nyugaton, a sebészeté keleten. A meggyógyított betegek és a gyógyulási arány az egész csapatnak számít: kórházanként 150 meggyógyított beteg és 55 százalékos gyógyulási arány. Minden kórháznak kell továbbá 700-as hírnév, a 150 000 $ a bankban és a Haladási jelentésben látható kórházérték. Az elülső kórház senkit sem gyógyít meg, ezért a hírneve magától nem nő: a többiek adhatnak neki a sajátjukból. Földrengések jönnek áprilisban, augusztusban és decemberben, 13-a körül: mindegyik egyszerre 70-80 sérültet küld az elülső kórházba, és egy kis rengés 12 nappal előtte jelzi. Minden földrengés 5 százalékkal több sérültet hoz, mint az előző."
multiplayer_window.triage_you_front = "Te vagy az elülső kórház: minden új beteg hozzád jön. Építs orvosi irodákat és diagnosztikai szobákat, kezelőszobát viszont ne, és vegyél fel szakterület nélküli orvosokat: a diagnózis után minden beteg magától továbbmegy ahhoz a kórházhoz, amelyik meggyógyítja."
multiplayer_window.triage_you_back = "Te egy hátsó kórház vagy. A betegek diagnózissal érkeznek hozzád az elülső kórházból. Ezekben a szobákban gyógyítasz: %s. Építsd meg őket, és mellé a személyzeti szobát és WC-ket."
multiplayer_window.triage_your_twin = "%s ugyanazokat a betegségeket gyógyítja, mint te: minden beteg ahhoz megy kettőtök közül, akinél megvan a szoba, és kevesebb a beteg."
multiplayer_window.triage_quake = "Földrengés! %d sérült tart az elülső kórház felé: %s."
multiplayer_window.triage_going = "Megy ide: %s"
multiplayer_window.triage_not_yours = "A kórházad nem építi azokat a szobákat, amelyekhez ez kell: ezt a csapatod egy másik kórháza teszi."
multiplayer_window.level_everest_season = "Elkezdődött a hegymászószezon! Ebben a hónapban körülbelül %d hegymászó jön le a hegyről minden kórházba a szokásos betegeken felül."
multiplayer_window.level_everest_avalanche = "A földrengés lavinákat indított a hegyen! A következő tíz napban nagyjából %d sérült hegymászó érkezik minden kórházba a szokásos betegeken felül."
multiplayer_window.level_everest_university_warning = "Szörnyű hír: összeomlott a völgy orvosi egyeteme. Sokáig nem végez új orvos, és az új évtől minden kórházban csak rezidensek keresnek majd munkát. Szerződtesd most a szükséges konzulánsokat és szakorvosokat, és építs oktatótermet."
multiplayer_window.level_everest_juniors_only = "Nem maradt felvehető képzett orvos: amíg nem nyílik új orvosi egyetem, csak rezidensek keresnek munkát. Képezd ki őket az oktatótermedben."
multiplayer_window.level_everest_doctors_back = "Megnyitotta kapuit az új orvosi egyetem. A képzett orvosok és konzulánsok újra munkát keresnek."
multiplayer_window.level_rats_notice = "Patkányok! Egy raj jutott be a kórházba. Kattints rájuk, és lődd le őket, mielőtt elszaporodnak a szemétben."
multiplayer_window.level_slack_tongue_warning = "A város minden pontjáról lógó nyelvekről érkeznek jelentések. Májusban minden kórház lógó nyelvű vészhelyzeteket kap: addig kutasd ki a Nyelvklinikát."
multiplayer_window.level_won_end = "Megnyerted a szintet. Szép munka!"
multiplayer_window.levels_caption = "Szintek"
multiplayer_window.levels_choose = "%d. szint kiválasztása"
multiplayer_window.levels_events = "ESEMÉNYEK: %s"
multiplayer_window.levels_from_campaign = "Szobák, betegségek és kutatás mint itt: %s (kampányszint: %d)."
multiplayer_window.levels_goal_balance = "$%s a bankban"
multiplayer_window.levels_goal_cure_rate = "Gyógyítási arány: %d%%"
multiplayer_window.levels_goal_cured = "%d meggyógyítva"
multiplayer_window.levels_goal_reputation = "Hírnév: %d"
multiplayer_window.levels_goal_value = "Érték: +$%s"
multiplayer_window.levels_goals = "A győzelemhez:"
multiplayer_window.levels_legend = "Színes: kezdő telkek. Szürke: eladó."
multiplayer_window.levels_map_by = "A térkép készítője: %s"
multiplayer_window.levels_map_players = "Térkép %d játékosnak"
multiplayer_window.levels_money = "Pénz: $%s"
multiplayer_window.levels_no_map = "Ez a térkép nincs meg a Theme Hospital adataid között."
multiplayer_window.levels_several = "Több kórház"
multiplayer_window.levels_shared = "Egy közös kórház"
multiplayer_window.levels_shared_note = "%d. kampányszint: egy kórház, amit mindenki közösen épít, a kampány céljaival."
multiplayer_window.load_caption = "Többjátékos játék betöltése"
multiplayer_window.load_game = "MP játék betöltése"
multiplayer_window.loading = "BETÖLTÉS..."
multiplayer_window.locked = "  (jelszó)"
multiplayer_window.looking_at = "Nézet: %s"
multiplayer_window.measuring = "A kapcsolat mérése..."
multiplayer_window.megabytes = "%s MB"
multiplayer_window.menu_caption = "  TÖBBJÁTÉKOS  "
multiplayer_window.menu_chat = "  ÜZENET KÜLDÉSE (%1%)  "
multiplayer_window.menu_colours = "  JÁTÉKOSSZÍNEK  "
multiplayer_window.menu_colours_all = "  MINDENKI EMBEREI  "
multiplayer_window.menu_colours_off = "  KI  "
multiplayer_window.menu_bot_chat = "  BOTOK CSEVEGÉSE  "
multiplayer_window.menu_bot_chat_all = "  MIND  "
multiplayer_window.menu_bot_chat_auto = "  CSEVEGÉS NÉLKÜL 3 BOTTÓL  "
multiplayer_window.menu_bot_chat_useful = "  CSEVEGÉS NÉLKÜL  "
multiplayer_window.menu_bot_chat_off = "  KI  "
multiplayer_window.menu_assistant = "  SEGÍTŐ  "
multiplayer_window.menu_assistant_build = "  OSZTÁLYOKAT ÉPÍT  "
multiplayer_window.menu_assistant_corridor = "  BERENDEZI A FOLYOSÓKAT  "
multiplayer_window.menu_assistant_hire = "  SZEMÉLYZETET VESZ FEL (75% FELETT)  "
multiplayer_window.menu_assistant_replace = "  JOBB SZEMÉLYZETRE CSERÉL  "
multiplayer_window.menu_assistant_faxes = "  VÁLASZOL A FAXOKRA  "
multiplayer_window.menu_assistant_loan = "  TÖRLESZTI A HITELT  "
multiplayer_window.menu_assistant_auctions = "  LICITÁL AZ ÁRVERÉSEKEN  "
multiplayer_window.menu_assistant_plots = "  TELKEKET VÁSÁROL  "
multiplayer_window.menu_assistant_research = "  BEÁLLÍTJA A KUTATÁSI PRIORITÁSOKAT  "
multiplayer_window.menu_assistant_heating = "  SZABÁLYOZZA A FŰTÉST  "
multiplayer_window.assistant_no_building = "A játék beállításai szerint a botok nem építenek egy játékos kórházában."
multiplayer_window.new_game_caption = "Új játék indítása"
multiplayer_window.plot_give_sold_line = "A telekkel eladva: helyiség %d, tárgy %d."
multiplayer_window.plot_offer_rooms_line = "A helyiségeit és tárgyait előbb eladjuk: üresen kapod meg a telket."
multiplayer_window.plot_handover_closing_note = "%d. telek: a helyiségei bezárnak. A telek gazdát cserél, amint mindenki elhagyta őket."
multiplayer_window.plot_handover_sold_note = "%d. telek: %d helyiség és %d tárgy eladva $%d-ért."
multiplayer_window.menu_colours_others = "  MÁSOK EMBEREI  "
multiplayer_window.menu_players = "  JÁTÉKOSOK  "
multiplayer_window.menu_research = "  KUTATÁS MEGOSZTÁSA  "
multiplayer_window.menu_team_staff = "  CSAPATTÁRSAK SZEMÉLYZETE  "
multiplayer_window.menu_sabotage = "  PISZKOS TRÜKKÖK  "
multiplayer_window.menu_trade = "  KERESKEDÉS JÁTÉKOSOKKAL  "
multiplayer_window.mode_competitive = "Verseny: mindenki magáért"
multiplayer_window.mode_coop = "Együttműködés: mindenki együtt nyer"
multiplayer_window.mode_mixed = "Csapatok versenye"
multiplayer_window.mode_shared = "Egy közös kórház"
multiplayer_window.mode_teams = "Két csapat versenye"
multiplayer_window.mode_teamshared = "Csapatkórházak versenye"
multiplayer_window.money_received = "Pénz tőle: %s"
multiplayer_window.money_received_note = "%s pénzt küldött neked: $%d."
multiplayer_window.money_sent = "Pénz küldve neki: %s"
multiplayer_window.mp_level = "%s (több kórházzal: %d. szint)"
multiplayer_window.name = "A neved"
multiplayer_window.new_room = "Új szoba"
multiplayer_window.no_auctions = "nincs árverés"
multiplayer_window.no_helper_building = "a botok nem építenek"
multiplayer_window.no_rooms = "Még nincs szoba. Hozz létre egyet lent."
multiplayer_window.no_sharing = "nincs megosztás"
multiplayer_window.no_socket = "Ebben a verzióban nincs hálózati támogatás (hiányzik a LuaSocket)."
multiplayer_window.no_tricks = "nincs trükk"
multiplayer_window.not_encrypted = "Nem titkosított"
multiplayer_window.not_encrypted_build = "Nem titkosított: ebben a játékban nincs LuaSec"
multiplayer_window.not_encrypted_server = "Nem titkosított: ezen a szerveren nincs tanúsítvány"
multiplayer_window.not_ready = "nem kész"
multiplayer_window.offer_ability = "Képesség: %d%%"
multiplayer_window.offer_accept = "Elfogadás"
multiplayer_window.offer_accept_pay = "Fizetés: $%d"
multiplayer_window.offer_accept_price = "Elfogadás és fizetés: $%d"
multiplayer_window.offer_accepted_note = "%s elfogadta: %s."
multiplayer_window.offer_accepted_price_note = "%s elfogadta: %s, ára: $%d."
multiplayer_window.offer_caption = "Ajánlat tőle: %s"
multiplayer_window.offer_decline = "Elutasítás"
multiplayer_window.offer_declined_note = "%s elutasította: %s."
multiplayer_window.offer_free_banner = "INGYEN: ezért az alkalmazottért nem kell fizetni"
multiplayer_window.offer_gone_note = "%s már nem elérhető."
multiplayer_window.offer_happy = "Boldogság: %d%%"
multiplayer_window.offer_health = "Egészség: %d%%"
multiplayer_window.offer_illness = "Betegség: %s"
multiplayer_window.offer_job = "Munka: %s"
multiplayer_window.offer_later = "Később"
multiplayer_window.offer_no_money_note = "Nem tudod kifizetni a kért árat ($%d): %s."
multiplayer_window.offer_no_money_sender_note = "%s nem tudta kifizetni az árat: %s."
multiplayer_window.offer_no_skills = "Különleges képességek: nincs"
multiplayer_window.offer_not_diagnosed = "Még nincs diagnózis (%d%% kész)"
multiplayer_window.offer_patient_known = "beteg, betegsége: %s"
multiplayer_window.offer_patient_line = "%s beteget küld neked:"
multiplayer_window.offer_patient_unknown = "diagnosztizálatlan beteg"
multiplayer_window.offer_price_banner = "ÁR: $%d, csak elfogadás esetén fizetendő"
multiplayer_window.offer_price_line = "ÁR: $%d. Ennyit kér ezért az alkalmazottért."
multiplayer_window.offer_raise = "Béremelést kér"
multiplayer_window.offer_sent_note = "Felajánlva: %s - címzett: %s. Várakozás a válaszra."
multiplayer_window.offer_sent_price_note = "Felajánlva: %s - címzett: %s, ára: $%d. Várakozás a válaszra."
multiplayer_window.offer_show = "Megmutat"
multiplayer_window.offer_skills = "Különleges képességek: %s"
multiplayer_window.offer_staff_line = "%s alkalmazottat ajánl neked:"
multiplayer_window.offer_tired = "Fáradtság: %d%%"
multiplayer_window.offer_wage = "Fizetés: $%d havonta"
multiplayer_window.options_close = "Bezár"
multiplayer_window.options_host_only = "Ezeket csak a házigazda állíthatja."
multiplayer_window.options_off_line = "Beállítások: %s"
multiplayer_window.other_build = "  (másik játékverzió)"
multiplayer_window.owner_mark = " (házigazda)"
multiplayer_window.password = "Jelszó"
multiplayer_window.password_clear = "Nem titkosított: a jelszó nyílt szövegként megy. Nyomd meg újra a küldéshez."
multiplayer_window.patient_arrived_note = "A(z) %s által küldött beteg megérkezett."
multiplayer_window.patient_on_the_way = "Küldve ide: %s"
multiplayer_window.places[1] = "1."
multiplayer_window.places[2] = "2."
multiplayer_window.places[3] = "3."
multiplayer_window.places[4] = "4."
multiplayer_window.places[5] = "5."
multiplayer_window.places[6] = "6."
multiplayer_window.places[7] = "7."
multiplayer_window.places[8] = "8."
multiplayer_window.player_away_note = "%s kilépett: a kórháza nem számít bele a csapat céljaiba, amíg vissza nem tér (ugyanabba a szobába, ugyanazzal a névvel)."
multiplayer_window.player_back_note = "%s visszatért: a kórháza újra beleszámít a csapat céljaiba."
multiplayer_window.player_away_bots_note = "%s kilépett: az asszisztense vezeti a kórházát, amíg vissza nem tér (ugyanaz a szoba, ugyanaz a név)."
multiplayer_window.player_back_bots_note = "%s visszatért, és újra maga vezeti a kórházát."
multiplayer_window.hire_gone = "Ez a jelentkező már nincs a listán. Íme a következő."
multiplayer_window.hire_taken_by = "%s épp most vette fel ezt a jelentkezőt. Íme a következő."
multiplayer_window.player_joined_game = "%s csatlakozott a játékhoz."
multiplayer_window.player_rejoined_game = "%s visszatért a játékba."
multiplayer_window.player_line = "%s%s   %s ms   %s"
multiplayer_window.players = "%d játékos"
multiplayer_window.players_balance = "Egyenleg"
multiplayer_window.players_behind = "%d órával lemaradva"
multiplayer_window.players_caption = "Játékosok"
multiplayer_window.players_goals = "Célok"
multiplayer_window.players_hospital = "Kórház"
multiplayer_window.players_left = "kilépett a játékból"
multiplayer_window.players_ms = "%d ms"
multiplayer_window.players_name = "Játékos"
multiplayer_window.players_note = "Ping: az utolsó 10 másodperc átlaga. Érték: a kórház értéke (szintcél)."
multiplayer_window.players_ping = "Ping"
multiplayer_window.players_playing = "játékban"
multiplayer_window.players_quiet = "%d mp-ig nincs válasz"
multiplayer_window.players_reputation = "Hírnév"
multiplayer_window.players_status = "Állapot"
multiplayer_window.players_team = "Csapat"
multiplayer_window.players_value = "Érték"
multiplayer_window.players_waiting = "Várakozás a szerver listájára..."
multiplayer_window.players_you = "te"
multiplayer_window.plot_bought_transaction = "Föld tőle: %s (%d. telek)"
multiplayer_window.plot_give_button = "Telek felajánlása"
multiplayer_window.plot_give_cancel = "Mégse"
multiplayer_window.plot_give_caption = "A(z) %d. telek átadása"
multiplayer_window.plot_give_free = "Ár: ingyen"
multiplayer_window.plot_give_hint = "A telek átadása egy szövetségesnek, ingyen vagy áron"
multiplayer_window.plot_auction_hint = "Ez a telek árverésre kerül, ha rákattintasz"
multiplayer_window.plot_buy_hint = "Nincs árverés: azonnal megveszed"
multiplayer_window.plot_auction_question = "Biztosan árverést indítasz erre a telekre? A licit $%d összegről indul."
multiplayer_window.plot_buy_question = "Biztosan megveszed ezt a telket $%d összegért?"
multiplayer_window.plot_give_none = "Nincs kinek átadni telket."
multiplayer_window.plot_give_offered = "Felajánlva. A telek gazdát cserél, ha a másik játékos elfogadja."
multiplayer_window.plot_give_price = "Ár: $%d"
multiplayer_window.plot_give_to = "Melyik szövetségesnek:"
multiplayer_window.plot_given_transaction = "Föld neki: %s (%d. telek)"
multiplayer_window.plot_offer_accepted_note = "%s elfogadta a(z) %d. telket."
multiplayer_window.plot_offer_accepted_price_note = "%s elfogadta a(z) %d. telket $%d-ért."
multiplayer_window.plot_offer_declined_note = "%s elutasította a(z) %d. telket."
multiplayer_window.plot_offer_free_line = "INGYEN: nem kell fizetni ezért a telekért."
multiplayer_window.plot_offer_gone_note = "A(z) %d. telek ajánlata érvénytelen: megváltozott a helyzet."
multiplayer_window.plot_offer_line = "%s felajánlja neked a(z) %d. telket (%d mező föld)."
multiplayer_window.plot_offer_no_money_note = "Nem tudod kifizetni a kért $%d-t a(z) %d. telekért."
multiplayer_window.plot_offer_no_money_sender_note = "%s nem tudta kifizetni a(z) %d. telket."
multiplayer_window.plot_offer_price_line = "ÁR: $%d, csak elfogadás esetén fizetendő."
multiplayer_window.plot_offer_sent_note = "A(z) %d. telket felajánlottad %s-nek ajándékba. Várakozás a válaszra."
multiplayer_window.plot_offer_sent_price_note = "A(z) %d. telket felajánlottad %s-nek $%d-ért. Várakozás a válaszra."
multiplayer_window.plot_received_note = "A(z) %d. telek mostantól a tiéd, tőle: %s."
multiplayer_window.plot_sell_hint = "A telek visszaadása a banknak (üresnek kell lennie)"
multiplayer_window.plot_sell_question = "Eladod ezt a telket? $%d-t kapsz vissza."
multiplayer_window.plot_sold_note = "A(z) %d. telek visszakerült a bankhoz $%d-ért."
multiplayer_window.plot_sold_others_note = "%s visszaadta a(z) %d. telket a banknak. Újra eladó."
multiplayer_window.plot_sold_transaction = "A(z) %d. telek visszaadva"
multiplayer_window.race_and = " és "
multiplayer_window.race_failing = "A kórházad nem teljesítette a szint céljait. Hozd helyre a jövő év végéig, különben kiesel a versenyből."
multiplayer_window.race_failing_other = "%s nem teljesítette a szint céljait; kiesik, ha jövőre sem teljesíti."
multiplayer_window.race_left_end = "Elhagytad a versenyt. A többiek tovább játszanak a következő helyekért."
multiplayer_window.race_out[1] = "Rossz hír."
multiplayer_window.race_out[2] = "A kórházad két éve egymás után nem teljesítette a szint céljait: kiestél a versenyből, %s helyen."
multiplayer_window.race_out[3] = "A kórházadba most már nem jönnek új betegek. Visszamész a lobbiba, vagy nézed a többieket?"
multiplayer_window.race_out_other = "%s két éve egymás után nem teljesítette a célokat, és kiesett a versenyből (%s helyen)."
multiplayer_window.race_out_short = "kiesett"
multiplayer_window.race_over[1] = "A verseny véget ért. Végeredmény:"
multiplayer_window.race_over[2] = "Visszamész a lobbiba, vagy folytatod a játékot?"
multiplayer_window.race_over_won = "Gratulálunk, a csapatod megnyerte a versenyt! Végeredmény:"
multiplayer_window.race_placed_other = "%s teljesítette a szint céljait: %s helyen. A verseny folytatódik."
multiplayer_window.race_standing = "%s %s"
multiplayer_window.race_standing_out = " (kiesett)"
multiplayer_window.race_watch = "Nézés"
multiplayer_window.race_play_on = "Tovább játszom"
multiplayer_window.race_won[1] = "Gratulálunk!"
multiplayer_window.race_won[2] = "A kórházad teljesítette a szint céljait: %s helyen."
multiplayer_window.race_won[3] = "A többiek tovább versenyeznek a következő helyekért. Visszamész a lobbiba, vagy játszol tovább? A kórházadba továbbra is jönnek betegek."
multiplayer_window.race_won_question = "A többiek tovább versenyeznek a következő helyekért. Visszamész a lobbiba?"
multiplayer_window.team_won_question = "Visszamész a lobbiba?"
multiplayer_window.race_won_allies = "Te és %s sikerrel jártatok! Szép munka!"
multiplayer_window.race_won_allies_first = "Te és %s megcsináltátok! Remek munka!"
multiplayer_window.race_won_first = "A kórházad elsőként teljesítette %s összes célját. Megnyerted a versenyt!"
multiplayer_window.race_won_place = "A kórházad teljesítette %s összes célját: %s helyen."
multiplayer_window.race_won_team_first = "A csapatod elsőként teljesítette %s összes célját. Megnyertétek a versenyt!"
multiplayer_window.race_won_team_place = "A csapatod teljesítette %s összes célját: %s helyen."
multiplayer_window.race_won_together = "Együtt sikerrel jártatok! Szép munka!"
multiplayer_window.race_won_together_first = "Együtt megcsináltátok! Remek munka!"
multiplayer_window.race_won_well_done = "Szép munka!"
multiplayer_window.rat_attacks = "patkánytámadások"
multiplayer_window.rats_off = "Patkánytámadás: tiltva"
multiplayer_window.rats_on = "Patkánytámadás: engedélyezve"
multiplayer_window.ready = "Kész"
multiplayer_window.rebuild_destroyed_room = "Ez a szoba megsemmisült. Elbontod és újraépíted? Ára: $%d."
multiplayer_window.recommendation = "Legfeljebb %s; a műveletek ideje: %s ms"
multiplayer_window.refer_button = "Beteg átküldése"
multiplayer_window.refer_choose = "Melyik kórházba küldöd?"
multiplayer_window.refer_confirm = "Elküldöd ezt a beteget ide: %s?"
multiplayer_window.refer_fax_choice = "Átküldés másik kórházba"
multiplayer_window.referral_cured_here_note = "Meggyógyítottál egy beteget, akit a(z) %s küldött: +%d extra hírnév."
multiplayer_window.referral_cured_note = "A(z) %s meggyógyította az általad küldött beteget: +%d hírnév."
multiplayer_window.refresh = "Frissítés"
multiplayer_window.remove_assistant = "A segítő elküldése"
multiplayer_window.rep_amount = "Pontok: %d"
multiplayer_window.rep_give_button = "Adj %d hírnévpontot a sajátodból"
multiplayer_window.rep_given_note = "Kezeskedtél %s mellett: %d hírnévpontot adtál."
multiplayer_window.rep_received_note = "%s kezeskedik a kórházadért: %d hírnévpontot kaptál."
multiplayer_window.rep_rivals = "Csak szövetségesek kezeskedhetnek egymásért."
multiplayer_window.rep_sent = "Kész. A pontok mindjárt átkerülnek."
multiplayer_window.rep_vouch_caption = "Kezeskedés: adj a hírnevedből"
multiplayer_window.repair_destroyed_room = "Ez a szoba megsemmisült. Kijavítod? Ára: $%d, annyi, mint egy új szobáé a bútoraival együtt. (Nem: inkább bontsd el.)"
multiplayer_window.research_accept = "ELFOGADOM ezt a kutatási tudást"
multiplayer_window.research_accept_price = "ELFOGADOM ezt a kutatási tudást, ára: $%d"
multiplayer_window.research_accepted_note = "%s elfogadta a kutatásodat (fizetett: $%d)."
multiplayer_window.research_all = "Mind"
multiplayer_window.research_and_more = "és még %d"
multiplayer_window.research_bought_transaction = "Kutatás tőle: %s"
multiplayer_window.research_caption = "Kutatás megosztása vele: %s"
multiplayer_window.research_decline = "ELUTASÍTOM ezt a kutatási tudást"
multiplayer_window.research_declined_note = "%s elutasította a kutatásodat."
multiplayer_window.research_free = "Ár: ingyen"
multiplayer_window.research_free_line = "INGYEN: ezért az átadásért nem kell fizetni."
multiplayer_window.research_item_drug = "Gyógyszer: %s"
multiplayer_window.research_item_machine = "Fejlesztés: %s"
multiplayer_window.research_known_note = "Ezt a kutatást már mind ismered."
multiplayer_window.research_known_sender_note = "%s ezt a kutatást már mind ismerte."
multiplayer_window.research_next = "Tovább"
multiplayer_window.research_no_money_note = "Nem tudod kifizetni ezt a kutatást ($%d)."
multiplayer_window.research_no_money_sender_note = "%s nem tudta kifizetni a kutatásodat."
multiplayer_window.research_none = "Nincs olyan kutatásod, ami neki hiányzik."
multiplayer_window.research_none_selected = "Előbb válassz ki valamilyen kutatást."
multiplayer_window.research_offer = "Felajánlás"
multiplayer_window.research_offer_line = "%s megosztaná veled a következő kutatást:"
multiplayer_window.research_offered = "Felajánlva. Várakozás a válaszra."
multiplayer_window.research_page = "%d. oldal / %d"
multiplayer_window.research_previous = "Vissza"
multiplayer_window.research_price = "Ár: $%d"
multiplayer_window.research_price_line = "ÁR: $%d. Csak akkor fizetsz, ha elfogadod."
multiplayer_window.research_received_note = "Új kutatás: %s."
multiplayer_window.research_sent_note = "Kutatás felajánlva neki: %s. Várakozás a válaszra."
multiplayer_window.research_sold_transaction = "Kutatás eladva neki: %s"
multiplayer_window.room_caption = "Szoba: %s"
multiplayer_window.room_hint = "Azonos szín: egy kórház. Azonos csapat: együtt nyertek."
multiplayer_window.room_line = "%s   %d / %d   %s   %s. szint%s"
multiplayer_window.room_map = "Térkép"
multiplayer_window.room_map_caption = "A szoba térképe: ki hol játszik"
multiplayer_window.rooms_caption = "Szobák itt: %s"
multiplayer_window.sabotage_again = "Kattints újra az L%d gombra a megvételhez: $%d."
multiplayer_window.sabotage_alone = "Nincs több rivális, akinek trükköt lehetne csinálni."
multiplayer_window.sabotage_arrived = "A gonosz gondnokod munkába állt %s kórházában."
multiplayer_window.sabotage_boiler = "Elromlott kazán"
multiplayer_window.sabotage_boiler_notice = "A kazán elromlott, és ez nem baleset volt. A gondnokaid javítják: minél többen vannak, annál hamarabb végeznek."
multiplayer_window.sabotage_caption = "Piszkos trükkök ellene: %s"
multiplayer_window.sabotage_caught = "Kidobtál egy gondnokot, aki nem a tiéd volt: %s küldte. Visszamegy hozzá."
multiplayer_window.sabotage_caught_owner = "A gonosz gondnokod visszatért tőle: %s. Rendetlenséget csinált ott, amíg el nem kapták. Újra neked dolgozik."
multiplayer_window.sabotage_close = "Bezár"
multiplayer_window.sabotage_done.boiler = "%s kazánja elromlott."
multiplayer_window.sabotage_done.emergency = "Vészhelyzet indult %s kórháza felé."
multiplayer_window.sabotage_done.epidemic = "A fertőző betegek %s kórháza felé tartanak."
multiplayer_window.sabotage_done.espionage = "A kémed járt %s kórházában."
multiplayer_window.sabotage_done.handyman = "A gonosz gondnokod úton van %s kórházához."
multiplayer_window.sabotage_done.headhunter = "A fejvadászod ajánlatot tett %s egyik alkalmazottjának."
multiplayer_window.sabotage_done.rats = "A patkányok beköltöznek %s kórházába."
multiplayer_window.sabotage_done.smear = "A lejárató kampány %s ellen elkezdődött."
multiplayer_window.sabotage_emergency = "Vészhelyzet"
multiplayer_window.sabotage_emergency_fax[1] = "Vészhelyzetet küldtek rád, és nem utasíthatod vissza."
multiplayer_window.sabotage_emergency_fax[2] = "%d beteg érkezik helikopterrel, betegségük: %s."
multiplayer_window.sabotage_emergency_fax[3] = "Gyógyíts meg közülük annyit, amennyit csak tudsz, mielőtt lejár az idő."
multiplayer_window.sabotage_epidemic = "Járvány"
multiplayer_window.sabotage_espionage = "Kémkedés"
multiplayer_window.sabotage_espionage_got = "A kémed ezt hozta: %s."
multiplayer_window.sabotage_espionage_notice = "Valaki fájlokat másolt le a kutatóosztályról."
multiplayer_window.sabotage_espionage_notice_3 = "Valaki betört a kutatóosztályra: fájlokat másolt le, és a folyamatban lévő kutatást a felével visszavetette."
multiplayer_window.sabotage_handyman = "Gonosz gondnok"
multiplayer_window.sabotage_handyman_hint = {"A felszerelésed mostanában sokat romlik el. Lehet, hogy gonosz gondnok van a kórházadban?", "Itt folyton elromlik valami. Tényleg mindegyik gondnokod a tiéd? Rúgd ki azt, aki nem.", "Egy gondnok, akire senki nem emlékszik, hogy felvette volna, kószál a folyosóidon. Nézd meg a gondnokaidat: az idegent ki lehet dobni."}
multiplayer_window.sabotage_headhunter = "Fejvadász"
multiplayer_window.sabotage_headhunter_left = "%s elment egy jobb ajánlatért."
multiplayer_window.sabotage_headhunter_notice = "%s jobb állásajánlatot kapott egy másik kórháztól, és $%d béremelést kér. Egyezz bele 10 napon belül, különben elmegy."
multiplayer_window.sabotage_headhunter_won = "%s otthagyta a kórházát, és felkerült a felvehetők listájára: vedd fel %d napon belül, mielőtt bárki más megtehetné."
multiplayer_window.sabotage_level = "L%d  $%d"
multiplayer_window.sabotage_level_locked = "L%d  %d. hónap"
multiplayer_window.sabotage_level_off = "L%d  ki"
multiplayer_window.sabotage_levels.boiler[1] = "Az ő kazánjuk elromlik: télen túl hideg, nyáron túl meleg lesz, amíg a gondnokaik meg nem javítják (rövid javítás)."
multiplayer_window.sabotage_levels.boiler[2] = "Az ő kazánjuk elromlik, nagyjából kétszer olyan hosszú időre. Több gondnok hamarabb megjavítja."
multiplayer_window.sabotage_levels.boiler[3] = "Az ő kazánjuk súlyosan elromlik: hosszú javítás. Több gondnok hamarabb megjavítja."
multiplayer_window.sabotage_levels.emergency[1] = "Vészhelyzet, amit nem utasíthatnak vissza: 3 beteg érkezik helikopterrel, olyan betegséggel, amit ismernek."
multiplayer_window.sabotage_levels.emergency[2] = "Vészhelyzet, amit nem utasíthatnak vissza: 6 beteg érkezik helikopterrel, olyan betegséggel, amit ismernek."
multiplayer_window.sabotage_levels.emergency[3] = "Vészhelyzet, amit nem utasíthatnak vissza: 10 beteg érkezik helikopterrel, talán olyan betegséggel, amit még nem fedeztek fel."
multiplayer_window.sabotage_levels.epidemic[1] = "2 fertőző beteg érkezik a kórházukba ugyanazzal a betegséggel."
multiplayer_window.sabotage_levels.epidemic[2] = "4 fertőző beteg érkezik a kórházukba ugyanazzal a betegséggel."
multiplayer_window.sabotage_levels.epidemic[3] = "7 fertőző beteg érkezik a kórházukba ugyanazzal a betegséggel."
multiplayer_window.sabotage_levels.espionage[1] = "Lemásolhatod egy gyógyszer vagy gép egy fejlesztését, ami nekik megvan, neked nincs: te választod ki."
multiplayer_window.sabotage_levels.espionage[2] = "Lemásolhatod egy felfedezésüket (gép vagy szoba), ami nekik megvan, neked nincs: te választod ki."
multiplayer_window.sabotage_levels.espionage[3] = "Lemásolhatod két fejlesztésüket vagy felfedezésüket (te választasz), és a jelenlegi kutatásukat a felével visszavetheted."
multiplayer_window.sabotage_levels.handyman[1] = "Egy gondnok, aki úgy néz ki, mint az övék, de nem dolgozik, 4 hónapig. Ha megtalálják és kirúgják, hozzád jön dolgozni."
multiplayer_window.sabotage_levels.handyman[2] = "Mint az L1, és emellett naponta kétszer szemetet szór a folyosóikon, 3 hónapig."
multiplayer_window.sabotage_levels.handyman[3] = "Mint az L2, és emellett 3 naponta úgy tesz, mintha megjavítana egy gépet, de majdnem tönkreteszi. 2 hónapig marad."
multiplayer_window.sabotage_levels.headhunter[1] = "Egyik rezidensük vagy nővérük (te választod) jobb ajánlatot kap: 10 napon belül 50%-os béremelést fizetnek, vagy átjön hozzád dolgozni."
multiplayer_window.sabotage_levels.headhunter[2] = "Egyik doktoruk (te választod) jobb ajánlatot kap: 10 napon belül 75%-os béremelést fizetnek, vagy átjön hozzád dolgozni."
multiplayer_window.sabotage_levels.headhunter[3] = "Egyik konzulánsuk vagy szakorvosuk (te választod) jobb ajánlatot kap: 10 napon belül megduplázzák a fizetését, vagy átjön hozzád dolgozni."
multiplayer_window.sabotage_levels.rats[1] = "5 patkány költözik be. Amíg szaladgálnak, naponta legfeljebb 1 hírnévbe kerülnek nekik (legfeljebb 30 napig), amíg le nem lövik őket."
multiplayer_window.sabotage_levels.rats[2] = "10 patkány költözik be. Amíg szaladgálnak, naponta legfeljebb 2 hírnévbe kerülnek nekik (legfeljebb 30 napig), amíg le nem lövik őket."
multiplayer_window.sabotage_levels.rats[3] = "20 patkány költözik be. Amíg szaladgálnak, naponta legfeljebb 3 hírnévbe kerülnek nekik (legfeljebb 30 napig), amíg le nem lövik őket."
multiplayer_window.sabotage_levels.smear[1] = "Rossz sajtó egy hónapig: az új betegeik 10-ből 3 inkább a többi kórházba megy."
multiplayer_window.sabotage_levels.smear[2] = "Rossz sajtó 2 hónapig: az új betegeik 10-ből 4 inkább a többi kórházba megy."
multiplayer_window.sabotage_levels.smear[3] = "Rossz sajtó 3 hónapig: az új betegeik fele inkább a többi kórházba megy."
multiplayer_window.sabotage_locked_tooltip = "Ezen a szinten a játék %d. hónapjától vásárolható meg."
multiplayer_window.sabotage_next = "Következő rivális"
multiplayer_window.sabotage_off_tooltip = "A házigazda nem engedélyezte ezt a trükköt ebben a játékban (játékbeállítások)."
multiplayer_window.sabotage_rats = "Patkánytámadás"
multiplayer_window.sabotage_rats_notice = "Patkányok! Egy raj költözött a kórházba. Amíg szaladgálnak, naponta hírnévbe kerülnek: kattints rájuk, és lődd le őket."
multiplayer_window.sabotage_rats_reminder = "Még %d patkány szaladgál a kórházban, és naponta hírnévbe kerülnek."
multiplayer_window.sabotage_rats_reminders = {"Még %d patkány szaladgál a kórházban, és naponta hírnévbe kerülnek. Kattints rájuk, és lődd le őket.", "A patkányok még itt vannak, %d van belőlük, és a betegek beszélnek róla. Lődd le őket!", "A kórházadban még %d patkány van. Minden nap, amíg maradnak, hírnévbe kerül."}
multiplayer_window.sabotage_refused = "Ez a piszkos trükk nem hajtható végre: %s."
multiplayer_window.sabotage_sent = "Megrendelve. Akkor fizetsz, ha megtörtént."
multiplayer_window.sabotage_smear = "Lejárató kampány"
multiplayer_window.sabotage_smear_notice = "Rossz sajtó: a kórház elleni lejárató kampány távol tart néhány beteget (hónapok: %d)."
multiplayer_window.sabotage_smear_over = "A lejárató kampánynak vége: a betegek újra úgy jönnek a kórházba, mint azelőtt."
multiplayer_window.sabotage_smear_done = "A lejárató kampányod %s ellen véget ért: %d beteg ment inkább más kórházba."
multiplayer_window.sabotage_spy_caption = "Kémkedés: %s, választható: %d"
multiplayer_window.sabotage_spy_pick = "Válaszd ki, mit másoljon le a kémed, aztán nyomd meg a Lopás gombot."
multiplayer_window.sabotage_spy_steal = "Lopás ($%d)"
multiplayer_window.sabotage_headhunt_caption = "Fejvadász ide: %s. Kit?"
multiplayer_window.sabotage_headhunt_pick = "Válaszd ki, kit csábítson el, aztán nyomd meg a Küldés gombot."
multiplayer_window.sabotage_headhunt_send = "Küldés ($%d)"
multiplayer_window.sabotage_headhunt_row = "%s (%s): ügyesség %d%%, havi $%d"
multiplayer_window.sabotage_headhunter_left_to = "%s átment dolgozni ide: %s, mert ott többet ajánlottak."
multiplayer_window.sabotage_headhunter_won_to = "A fejvadászod sikerrel járt: %s úton van hozzád, havi $%d fizetésért."
multiplayer_window.sabotage_headhunter_kept = "%s megadta a fizetésemelést (%s): a fejvadászod üres kézzel tért vissza."
multiplayer_window.sabotage_epidemic_declared = "%s bejelentette a küldött járványt, és $%d bírságot fizetett."
multiplayer_window.sabotage_epidemic_hidden = "%s eltussolta a küldött járványt, és megúszta."
multiplayer_window.sabotage_epidemic_caught = "%s megpróbálta eltussolni a küldött járványt: az ellenőr $%d bírságot szabott ki."
multiplayer_window.sabotage_transaction = "Piszkos trükkök"
multiplayer_window.sabotage_went_home = "A gonosz gondnokod ideje %s kórházában lejárt, és senki sem kapta el: küldetés teljesítve. Hazament."
multiplayer_window.sabotage_litter_bomb = "Szemétbomba"
multiplayer_window.sabotage_levels.litter_bomb[1] = "Elhelyezed az egyik folyosójukon. A kanóca 16 napig ég, aztán 15 darab szemetet szór szét maga körül. Ha előbb megtalálják, továbbdobhatják egy riválisnak, akár vissza is neked."
multiplayer_window.sabotage_levels.litter_bomb[2] = "Mint az L1, de 25 darab szemetet szór szét, messzebbre."
multiplayer_window.sabotage_levels.litter_bomb[3] = "Mint az L1, de 40 darab szemetet szór szét mindenfelé."
multiplayer_window.sabotage_done.litter_bomb = "A szemétbombád ketyeg %s kórházában."
multiplayer_window.sabotage_bomb_cancel = "Mégse"
multiplayer_window.sabotage_bomb_place = "Kattints egy rivális kórházának folyosójára, hogy oda tedd a bombát. Jobb kattintással elteszed."
multiplayer_window.sabotage_bomb_throw_title = "Dobd tovább a szemétbombát!"
multiplayer_window.sabotage_bomb_throw = "Nem lehet eltenni, és a kanóca tovább ég: még %d nap. Kattints egy rivális kórházának folyosójára, hogy odadobd."
multiplayer_window.sabotage_bomb_not_here = "Ide nem: %s."
multiplayer_window.sabotage_bomb_sent = "Eldobva..."
multiplayer_window.sabotage_bomb_notice = "Szemétbomba-riadó! Valaki szemétbombát helyezett az egyik folyosódra. Keresd meg, és kattints rá, mielőtt felrobban, aztán dobd egy riválisra."
multiplayer_window.sabotage_bomb_picked = "Felvetted a szemétbombát, és a kanóca tovább ég. Dobd egy rivális kórházának folyosójára, mielőtt nálad robban fel!"
multiplayer_window.sabotage_bomb_blast = "Egy szemétbomba robbant fel a kórházadban! A gondnokaidnak lesz mit söpörniük."
multiplayer_window.sabotage_bomb_in_hands = "Túl sokáig tartottad a szemétbombát: a saját kórházadban robbant fel!"
multiplayer_window.sabotage_bomb_blast_rival = "A szemétbombád felrobbant %s kórházában."
multiplayer_window.sabotage_bomb_found = "Megtalálták a szemétbombádat: %s időben felvette. Továbbdobhatja, akár vissza is neked!"
multiplayer_window.save_button = "Mentés"
multiplayer_window.save_caption = "A játék mentése mindenkinek"
multiplayer_window.saved_flag = "  mentett játék"
multiplayer_window.saved_note = "Játék elmentve: %s"
multiplayer_window.saving_note = "A játék mentése minden játékos gépén..."
multiplayer_window.select_level = "Szint kiválasztása"
multiplayer_window.select_room = "Előbb válassz egy szobát."
multiplayer_window.server = "Szerver"
multiplayer_window.server_eu1 = "EU1: stabil"
multiplayer_window.server_us1 = "US1: stabil"
multiplayer_window.server_eu2 = "EU2: tesztverziók"
multiplayer_window.server_version = "a szerver verziója"
multiplayer_window.share_research = "Kutatás megosztása"
multiplayer_window.shared_won = "A következő szintre lépés többjátékos módban nem elérhető."
multiplayer_window.sharing_off = "Kutatásmegosztás: ki"
multiplayer_window.sharing_on = "Kutatásmegosztás: be"
multiplayer_window.staff_arrived_note = "%s megérkezett, és munkába áll."
multiplayer_window.staff_bought_transaction = "Személyzet tőle: %s"
multiplayer_window.staff_on_the_way = "Úton ide: %s"
multiplayer_window.staff_received_note = "%s alkalmazottat küldött neked: %s"
multiplayer_window.staff_sold_transaction = "Személyzet neki: %s"
multiplayer_window.standin_back = "Valaki átvette %s helyét: a nehéz bot éve véget ér."
multiplayer_window.standin_hard = "%s lemaradt: a kilépett játékos helyén egy évig nehéz bot játszik."
multiplayer_window.standin_normal = "%s: a kilépett játékos helyén újra normál bot játszik."
multiplayer_window.start = "Játék indítása"
multiplayer_window.switch_version = "Váltás a szerver verziójára"
multiplayer_window.team_button = "%d. csapat"
multiplayer_window.team_lost = "%s az év végén sem teljesítette a szint céljait, ezért a csapat elvesztette a szintet."
multiplayer_window.team_member_out = "A kórházad két éve egymás után nem teljesítette a szint céljait, és kiesett a versenyből. A csapatod versenyez tovább."
multiplayer_window.team_member_out_other = "%s két éve egymás után nem teljesítette a célokat, és kiesett a versenyből; a csapata versenyez tovább."
multiplayer_window.team_race_mate_reached_fax[1] = "A csapattársad, %s teljesítette a szint céljait!"
multiplayer_window.team_race_mate_reached_fax[2] = "A csapatod akkor nyer, ha a te kórházad is eléri őket. Még hátravan: %s."
multiplayer_window.team_race_mate_reached_fax[3] = "A csapattársad segíthet neked pénzzel, személyzettel vagy betegekkel."
multiplayer_window.team_race_reached_fax[1] = "A kórházad teljesítette a szint céljait!"
multiplayer_window.team_race_reached_fax[2] = "A verseny még nincs megnyerve: a csapatod akkor nyer, ha minden kórháza eléri a célokat. Még hátravan: %s."
multiplayer_window.team_race_reached_fax[3] = "Tartsd működésben a kórházadat, és segíts nekik pénzzel, személyzettel vagy betegekkel."
multiplayer_window.team_race_reached_other = "%s teljesítette a szint céljait (%s. csapat)."
multiplayer_window.team_won[1] = "Gratulálunk!"
multiplayer_window.team_won[2] = "Minden kórház teljesítette a szint céljait: a csapat megnyerte a szintet."
multiplayer_window.team_won[3] = "Visszamész a lobbiba, vagy folytatod a játékot?"
multiplayer_window.too_many_hospitals = "A pályára %d kórház fér: osszatok meg színeket"
multiplayer_window.specialists_need_teams = "3 kórház kell, együttműködésben: adjatok hozzá botokat"
multiplayer_window.trade_alone = "Nincs kivel kereskedni."
multiplayer_window.trade_caption = "Kereskedés vele: %s"
multiplayer_window.trade_close = "Bezár"
multiplayer_window.trade_free = "Ár: ingyen"
multiplayer_window.trade_money_allies_only = "Pénzt csak szövetségesnek lehet küldeni."
multiplayer_window.running_flag = "folyamatban"
multiplayer_window.running_places = "folyamatban, %d szabad"
multiplayer_window.seats_caption = "Helyek: %s"
multiplayer_window.seats_hint = "Vedd át egy bot vagy egy kilépett játékos helyét:"
multiplayer_window.seat_on = "%s, játszik"
multiplayer_window.seat_standin = "%s (kilépett, egyelőre bot játszik)"
multiplayer_window.seat_left = "%s (kilépett)"
multiplayer_window.players_standin = "távol - bot"
multiplayer_window.trade_next_player = "Következő játékos"
multiplayer_window.trade_no_staff = "Nincs elküldhető alkalmazottad."
multiplayer_window.trade_offered = "Felajánlva. Hozzád csatlakozik, ha a másik játékos elfogadja."
multiplayer_window.trade_on_the_way = "- felajánlva"
multiplayer_window.trade_price = "Ár: $%d"
multiplayer_window.trade_select_staff = "Előbb kattints egy alkalmazottra."
multiplayer_window.trade_send_money = "Küldés: $%d"
multiplayer_window.trade_request_money = "$%d kérése"
multiplayer_window.trade_send_money_to = "$%d küldése: %s"
multiplayer_window.trade_request_money_from = "%s: $%d kérése"
multiplayer_window.trade_send_staff_to = "A kiválasztott dolgozó felajánlása: %s"
multiplayer_window.trade_who = "%s  -  %s"
multiplayer_window.trade_ally = "szövetségesed"
multiplayer_window.trade_rival = "riválisod"
multiplayer_window.trade_is_bot = "bot"
multiplayer_window.trade_previous_player = "Előző"
multiplayer_window.trade_next_player_short = "Következő"
multiplayer_window.rep_give_button_to = "%s kapjon %d hírnévpontot tőled"
multiplayer_window.trade_money_confirm = "Biztosan elküldesz $%d összeget neki: %s?"
multiplayer_window.trade_money_short = "Nincs ennyi pénzed."
multiplayer_window.trade_send_staff = "A kijelölt felajánlása"
multiplayer_window.trade_sent = "Elküldve. Mindjárt megérkezik."
multiplayer_window.tricks_off = "Piszkos trükkök (versenyek): ki"
multiplayer_window.tricks_on = "Piszkos trükkök (versenyek): be"
multiplayer_window.vaccination_mode_hint = "Oltási mód: kattints a fertőzött betegekre, hogy egy nővér beoltsa őket. Jobb kattintás, Esc vagy újabb kattintás a fecskendőre kilép az üzemmódból."
multiplayer_window.version_bad = "A letöltés sérült, vagy nem az OpenTH-tól jött"
multiplayer_window.version_cancel = "Mégse"
multiplayer_window.version_caption = "A szerver játékverziója"
multiplayer_window.version_checking = "A letöltés ellenőrzése..."
multiplayer_window.version_close = "Bezár"
multiplayer_window.version_downloading = "Letöltés: %s / %s"
multiplayer_window.version_failed = "A letöltés nem sikerült: %s"
multiplayer_window.version_newer_game = "A szerverhez újabb játék kell: lent letöltheted"
multiplayer_window.version_other = "Ez a szerver másik játékverziót futtat."
multiplayer_window.version_starting = "A szerver verziójának indítása..."
multiplayer_window.vote_agree = "Egyetértek"
multiplayer_window.vote_asked = "Megkérted a többieket, hogy a sebesség legyen: %s."
multiplayer_window.vote_confirm = "Megkéred a többi játékost, hogy a játék sebessége legyen: %s?"
multiplayer_window.vote_decline = "Elutasítás"
multiplayer_window.vote_declined = "%s elutasította a sebességváltást: %s."
multiplayer_window.vote_lapsed = "Időben nem értett egyet elég játékos: a sebesség marad, ami volt."
multiplayer_window.vote_open = "A sebességváltásról már szavaznak."
multiplayer_window.vote_passed = "A játékosok egyetértettek: a sebesség most: %s."
multiplayer_window.vote_passed_paused = "A játékosok ebben egyeztek meg: %s - a játék ezzel a sebességgel folytatódik a szünet után."
multiplayer_window.vote_request = "%s szeretné megváltoztatni a játék sebességét"
multiplayer_window.vote_request_speed = "erre: %s."
multiplayer_window.waiting_player = "várakozás játékosra..."
tooltip.main_menu.multiplayer = "Játék másokkal egy többjátékos szerveren keresztül (kísérleti)"
tooltip.main_menu.discord = "Az OpenTH Discordja: találj más játékosokat, kérj segítséget, és értesülj elsőként az új verziókról. Megnyitja az openth.org/discord oldalt a böngészőben."
customise_window.professor_menu = "Főmenü"
customise_window.menu_font = "Menü betűtípusa"
customise_window.professor_menu_on = "Professzor"
customise_window.professor_menu_off = "Lista"
tooltip.customise_window.professor_menu = "Professzor: az eredeti játék főmenüje, a professzor a tábláján arra mutat, amit választasz. Lista: a CorsixTH gomblistája. Ha be van kapcsolva a bevezető, utána odasétál a táblához."
tooltip.customise_window.menu_font = "A menük és az előtér betűtípusa latin betűs nyelveken. Theme Hospital: az eredeti játék pixeles betűtípusa."
main_menu.tips = "Kérsz egy tippet?"
tooltip.multiplayer_window.add_assistant_button = "Segítő hozzáadása: bot, amely ebben a kórházban segít, és nem foglal helyet"
tooltip.multiplayer_window.assistant = "Bot, amely ebben a kórházban segít"
tooltip.multiplayer_window.assistant_host = "Kattintás: a segítő elküldése. Jobb klikk: könnyű, normál vagy nehéz bot"
tooltip.multiplayer_window.assistant_mine = "A segítőd. Kattintás: elküldés"
tooltip.multiplayer_window.bot_level = "Jobb klikk: könnyű, normál vagy nehéz bot"
tooltip.multiplayer_window.ask_money = "Kérj pénzt egy másik játékostól. Ő dönti el, fizet-e."
tooltip.multiplayer_window.auctions = "A házigazda dönti el, mely telkek kerülnek árverésre, amikor egy játékos meg akar venni egyet"
tooltip.multiplayer_window.auctions_all = "Minden telek árverésre kerül az összes olyan kórház között, amely megvehetné"
tooltip.multiplayer_window.auctions_near = "A másik játékos oldalán lévő vagy egy másik kórház földje melletti telkek árverésre kerülnek; a többit egyszerűen megveszik"
tooltip.multiplayer_window.auctions_none = "Nincs árverés: a telket az veszi meg, aki előbb kéri"
tooltip.multiplayer_window.connect = "Csatlakozás a szerverhez, és a szobáinak megjelenítése"
tooltip.multiplayer_window.continue_game = "Egy korábban mentett többjátékos játék folytatása (Fájl > Mentés, vagy a havi automatikus mentés): válaszd ki a listából. Kijelölés nélkül a szoba új játékot indít"
tooltip.multiplayer_window.download = "Ez a szerver a játék egy másik verzióját futtatja: nyisd meg a letöltési oldalát a böngésződben"
tooltip.multiplayer_window.game_options = "A játék beállításai: telekárverések és más (a házigazda állítja be)"
tooltip.multiplayer_window.get_version = "Letölti ennek a szervernek a játékverzióját, és azzal indítja újra a játékot. A mentéseid és a beállításaid megmaradnak."
tooltip.multiplayer_window.helpers = "A házigazda dönt: az emberrel közös kórházban lévő bot szobákat épít és tárgyakat tesz a folyosókra, vagy ezt az emberre hagyja (továbbra is felvesz személyzetet, prémiumot fizet, megosztja a kutatást, licitál és telket vesz)"
tooltip.multiplayer_window.level = "Válaszd ki a szintet egy listából a céljaival és egy térképpel. Az egy közös kórház a kampány szintjeit játssza; több kórház a többjátékos szinteket (1-től 8-ig, a nagyobb szám a 8. szintet játssza). A 6. szint a Vészhelyzet!: az első évben havonta négy vészhelyzet, aztán járványok; a 7. szint a Könyörtelen, versenyre való: havonta újabb piszkos trükkök, állásbörzék, versenyvészhelyzetek és földrengések; a 8. szint a Team Town, Matroftt térképe két-a-kettő ellen"
tooltip.multiplayer_window.name = "A név, amit a többi játékos lát"
tooltip.multiplayer_window.new_game = "Új játék indítása a mentett helyett"
tooltip.multiplayer_window.password = "A csatlakozandó vagy létrehozandó szoba jelszava (üres: nincs jelszó)"
tooltip.multiplayer_window.player_row = "Kattintás: a játékos kórházának megtekintése (N: a következő kórház)"
tooltip.multiplayer_window.chat_target = "Kinek szól az üzenet: mindenkinek, a csapatodnak (csapatversenyben) vagy egy játékosnak. Kattints vagy nyomd meg a Tabot a következőhöz"
tooltip.multiplayer_window.players = "Hány játékosnak készül a szoba"
tooltip.multiplayer_window.rats = "A házigazda dönt: piszkos trükkös versenyben a játékosok patkányokat ereszthetnek a riválisok kórházába (hírnévbe kerül nekik), vagy nem; ugyanez vonatkozik a 6. pálya patkányrajaira"
tooltip.multiplayer_window.ready = "Jelezd a házigazdának, hogy készen állsz az indulásra"
tooltip.multiplayer_window.refer_button = "Felajánlod ezt a beteget egy másik játékos kórházának. El kell fogadnia."
tooltip.multiplayer_window.room_chat = "Írj ide, és nyomj Entert, hogy a szobában mindenkihez szólj"
tooltip.multiplayer_window.room_map = "A pálya térképe, ahogy a játék most indulna: minden kórház a saját színében, és hogy ki vezeti"
tooltip.multiplayer_window.save_name = "A mentés neve. A játék hozzáteszi a nevedet és a játékbeli dátumot."
tooltip.multiplayer_window.send_staff = "Elküldöd ezt az alkalmazottat egy másik játékos kórházába. El kell fogadnia."
tooltip.multiplayer_window.allies_staff = "Csapattársaid személyzete, elkérhetsz valakit (a Többjátékos menüben is)"
tooltip.multiplayer_window.ask_staff = "A kiválasztott dolgozó elkérése ettől a kórháztól. Az árat csak akkor fizeted, ha átküldik."
tooltip.multiplayer_window.server = "A többjátékos szerver címe, például eu2.openth.org:47800"
tooltip.multiplayer_window.server_eu1 = "eu1.openth.org: a legújabb stabil kiadás"
tooltip.multiplayer_window.server_us1 = "us1.openth.org: a legújabb stabil kiadás"
tooltip.multiplayer_window.discord = "Az OpenTH Discordja: találj más játékosokat, kérj segítséget, és értesülj elsőként az új verziókról. Megnyitja az openth.org/discord oldalt a böngészőben."
multiplayer_window.discord_hint = "Játszótársakat keresel? Gyere el a Discordunkra!"
tooltip.multiplayer_window.server_eu2 = "eu2.openth.org: a legújabb tesztverzió"
tooltip.multiplayer_window.share_research = "Ajánld fel a meglévő kutatásodat egy másik játékos kórházának, ingyen vagy áron. El kell fogadnia."
tooltip.multiplayer_window.sharing = "A házigazda dönt: a játékosok megoszthatják vagy eladhatják egymásnak a kutatást, vagy nem (mint az eredeti játékban)"
tooltip.multiplayer_window.start = "A játék elindítása mindenkinek a szobában"
tooltip.multiplayer_window.switch_version = "A játék újraindítása ennek a szervernek a verziójával, amely már megvan neked"
tooltip.multiplayer_window.tricks = "A házigazda dönt: versenyben a játékosok vehetnek piszkos trükköket a riválisok ellen, vagy nem (mint az eredeti játékban)"

-- What the server's computer players (bots) say in the chat (see english.lua).
bot_chat = {
  lines = {
    tricked = {
      handyman = {"Szép próbálkozás, {name}. A gondnokod már úton van vissza hozzád.",
          "Elkaptam a gondnokodat, {name}. Újra a tiéd.",
          "Kitettem a gondnokodat, {name}. Majd legközelebb több szerencséd lesz.",
          "Becsempésztél egy gondnokot, {name}? Már megy is haza."},
      rats = {"Kész a kártevőirtás, {name}. A te patkányaid voltak?", "Az összes patkányt lelőttük, {name}. Nagyon vicces.",
          "Cin-cin, bumm. A patkányoknak vége, {name}.",
          "Szép patkányok, {name}. Kár, hogy ilyen rossz a célzásuk."},
      boiler = {"Valaki elrontotta a kazánomat. Nagyon vicces, {name}. A gondnokaim már dolgoznak rajta.",
          "Elromlott kazán, {name}? Van takarónk.",
          "Hideg kórház? Meleg szívek, {name}. A kazánt már javítják.",
          "Ha, {name}, hidegfront. A gondnokaim imádják a kihívásokat."},
      boiler_hot = {"Valaki elrontotta a kazánomat: teljes gőzzel fűt. Nagyon vicces, {name}. A gondnokaim már dolgoznak rajta.",
          "Szauna a kórházamban, {name}? A gondnokok már izzadnak rajta.",
          "Meleg van itt, {name}. Nem sokáig: a gondnokaim javítják a kazánt.",
          "Szép próbálkozás, {name}. A betegeim túlélnek egy hőhullámot."},
      smear = {"Rossz sajtó, {name}? A betegeim visszajönnek.", "Szép lejárató kampány, {name}. Az enyém jobb lesz.",
          "Bulvárlapok, {name}? Olcsó. A betegeim okosabbak ennél.",
          "A pletyka senkit sem gyógyít meg, {name}. Az orvosaim igen."},
      espionage = {"Jó szórakozást a kutatási aktáimhoz, {name}.", "Kém a kutatóosztályomon, {name}? Szemtelen.",
          "Remélem, el tudod olvasni a kézírásomat, {name}.",
          "Másold csak a házi feladatomat, {name}. Akkor is előtted leszek."},
      headhunter_kept = {"Az orvosomat akartad, {name}? Marad nálam.",
          "Kezeket le a személyzetemről, {name}. Megkapta a béremelést.",
          "Szép ajánlat, {name}, de az orvosom jobban szereti a mi kávénkat.",
          "Ne csábítgasd az embereimet, {name}. A személyzetem marad."},
      headhunter_lost = {"Vidd csak, {name}. Találok jobbat.", "Jó, {name}, tartsd meg. Sok sikert vele.",
          "Ezt most megnyerted, {name}. Felveszek mást.",
          "Élvezd a régi orvosomat, {name}. Remélem, horkol."},
    },
    tricked_unknown = {
      rats = {"A patkányoknak vége. Aki küldte őket: szép próbálkozás.", "Minden patkány lelőve. Legközelebb sajtot küldj.",
          "Kész a kártevőirtás. Valakinek fura humora van.",
          "Itt nincs több patkány. Aki küldte őket, köszi a mozgást."},
      boiler = {"Valaki elrontotta a kazánomat. Akárki volt: van takarónk.",
          "Elromlott a kazánom. Aki ezt tette: nagyon vicces.",
          "Egy-két napig hideg lesz a kórházban. Akárki tette, a gondnokaim már dolgoznak rajta."},
      boiler_hot = {"Valaki elrontotta a kazánomat: teljes gőzzel fűt. Akárki volt: a gondnokaim már dolgoznak rajta.",
          "A kórházam ma egy szauna. Aki ezt tette: nagyon vicces.",
          "Egy-két napig forró kórház. Akárki volt, a gondnokaim már dolgoznak rajta."},
      smear = {"Valaki hazugságokat terjeszt a kórházamról. A betegek látni fogják az igazat.",
          "Rossz sajtó a semmiből. A betegeim visszajönnek.",
          "Aki a kórházamról pletykál: az orvosaim majd felelnek."},
      espionage = {"Valaki lemásolta a kutatásomat. Remélem, el tudod olvasni a kézírásomat.",
          "Kém a kutatóosztályomon. Szemtelen vagy, akárki is vagy.",
          "Valaki belekukkantott a kutatásomba. Jó szórakozást hozzá."},
      headhunter_kept = {"Valaki el akarta csábítani az orvosomat. Marad.",
          "Egy fejvadász az orvosomért jött. Nem járt sikerrel.",
          "Az orvosom nemet mondott egy fejvadásznak. Hűséges."},
      headhunter_lost = {"Valaki elcsábította az orvosomat. Jó, kiképzek egy másikat.",
          "Egy fejvadász elvitte az orvosomat. Keresek újat.",
          "Egy fejvadász miatt elvesztettem egy orvost. Irány a felvehetők listája."},
    },
    staff_sent = {"{names}, {who} ({kind}) mehet hozzád, a szobádba ({room}): ingyen, csak fogadd el az ajánlatomat az üzeneteid között.{urgent}",
        "{names}: van egy ajánlatom. {who} ({kind}) jöhet a szobádba ({room}). Ingyen, csak fogadd el a faxot.{urgent}",
        "{names}, {who} ({kind}) a tiéd, mehet a szobádba ({room}), semmiért. Fogadd el az ajánlatot az üzeneteid között.{urgent}",
        "Tessék, {names}: {who}, egy {kind}, a szobádba ({room}). Ingyen, csak mondj igent a faxban.{urgent}"},
    staff_for_emergency = {" A vészhelyzet miatt kell!", " Siess, a vészhelyzet nem vár.",
        " Vészhelyzet van, úgyhogy kérlek, siess.", " Gyorsan, vészhelyzet van!"},
    staff_ask_one = {"{names}, segítenél egy barátodnak? A szobámba ({room}) {needs} kell, nekem {have} van, és nincs felvehető {kind}.{urgent}",
        "{names}, nálad nem akad egy {kind}, akit nélkülözni tudsz? A szobámba ({room}) {needs} kell, és csak {have} van. Nagyon hálás lennék.{urgent}",
        "Átjöhetne hozzám egy {kind}, {names}? A szobámba ({room}) {needs} kell, {have} van, és senki sincs a felvehetők listáján. Köszönöm!{urgent}",
        "{names}, nem szívesen kérem, de a szobámba ({room}) {needs} kell, és {have} van. Jöhetne tőled egy {kind} kölcsönbe?{urgent}"},
    staff_ask_all = {"Jöhetne valakitől egy {kind} kölcsönbe? A szobámba ({room}) {needs} kell, {have} van, és nincs kit felvenni. Köszönöm!{urgent}",
        "Barátaim, a szobámba ({room}) {needs} kell, és csak {have} van. Akad valakinél egy nélkülözhető {kind}?{urgent}",
        "Bajban vagyok, nincs {kind} a szobámba ({room}): kell {needs}, itt van {have}. Kisegítene valamelyikőtök?{urgent}",
        "Nem maradt valakinél egy szabad {kind}, aki átjöhetne hozzám? A szobámba ({room}) {needs} kell, és {have} van. Nagyon köszönöm!{urgent}"},
    staff_ask_hire = {"{names}, {kind} csak a te kórházadba vehető fel, és a csapatban senkinek sincs. Felvennél egyet nekem? A szobámba ({room}) {needs} kell, {have} van.{urgent}",
        "{names}, a szobámba ({room}) {needs} kell, és {have} van. Egy {kind} csak nálad vehető fel: felvennél egyet, és átküldenéd?{urgent}",
        "Segítenél, {names}? Egy {kind} kellene, de csak te tudsz felvenni. A szobámba ({room}) {needs} kell, {have} van.{urgent}"},
    research_please = {"{name}, megosztanád velem a kutatásodat? Ez kellene: {item}. A betegeimnek kell egy {room}.",
        "{name}, a betegeim folyton egy {room} után kérdeznek. Elküldenéd a kutatásodat ({item})? Köszönöm!",
        "Megkaphatnám a kutatásodat ({item}), {name}? A betegeimnek kell egy {room}, de még nem tudok ilyet építeni."},
    research_buy = {"Bár versenytársak vagyunk, {name}, az esélyeim kedvéért {price}-ért megvenném a kutatásodat ({item}).",
        "{name}, riválisok is köthetnek üzletet: {price} a kutatásodért ({item}). A betegeimnek kell egy {room}.",
        "Őszinte leszek, {name}: a betegeimnek kell egy {room}. {price}-ért megvenném a kutatásodat ({item})."},
    staff_ask_rival = {"Ölni tudnék egy jó {kind} kedvéért, {name}. Tudsz nélkülözni egyet? Ajánlj fel egyet a kereskedési ablakban, és mondd meg az árát.",
        "{name}, nem vagyok büszke: nagyon kell egy {kind}. Adj el nekem egyet, és kvittek vagyunk... egyelőre.",
        "Riválisok ide vagy oda, {name}, egy {kind} nekem sokat érne. A szobám ({room}) nélküle üresen áll.",
        "A szobámban ({room}) nincs {kind}, {name}. Ölni tudnék egyért. Mondj egy árat."},
    ask_research_shared = {"Tessék, {name}: a kutatásunk ({item}), ingyen. Fogadd el az üzeneteid között.",
        "Persze, {name}. A kutatás ({item}) már úton van, ingyen.",
        "Neked, {name}, a kutatás ({item}) semmiért. Nézd meg az üzeneteidet."},
    ask_research_sold = {"Áll az alku, {name}: a kutatásom ({item}) {price}-ért. Fogadd el az üzeneteid között.",
        "Az üzlet az üzlet, {name}. A kutatás ({item}) a tiéd {price}-ért.",
        "Legyen {price}, {name}. A kutatás ({item}) ott van az üzeneteid között."},
    ask_research_none = {"Bocs, {name}, ebből nincs kutatásom, amit adhatnék: {item}.",
        "Ezzel a kutatással nem tudok segíteni ({item}), {name}. Nekem sincs meg."},
    ask_rival_ahead = {"Szép próbálkozás, {name}. Már így is előttem jársz: tőlem nem kapsz segítséget.",
        "Segítsek neked nyerni? Esélytelen, {name}.",
        "Túl jól megy neked, {name}. Kérj mástól."},
    ask_staff_sold = {"Rendben, {name}: {who}, egy {kind}, {price}-ért. Fogadd el az ajánlatot az üzeneteid között.",
        "{name}, {who} ({kind}) a tiéd lehet {price}-ért. Ott van az üzeneteid között.",
        "Egy {kind} neked, {name}: {who}, {price}. Ne mondd, hogy sosem adtam neked semmit."},
    ask_staff_none = {"Bocs, {name}, nálam nincs nélkülözhető {kind}.", "Itt nincs szabad {kind}, {name}. Nézd meg a felvehetők listáját."},
    rival_patient_yes = {"Küldd csak, {name}. Az üzlet az üzlet.", "Beteg az beteg, {name}. Köszi.",
        "Jól vigyázok rá, {name}. Köszönöm, hogy átküldted."},
    rival_patient_busy = {"Elég hosszú a sorom, {name}. Próbálkozz másnál.",
        "Bocs, {name}, az orvosaim nyakig vannak a munkában. Ezt most nem."},
    rival_cannot_treat = {"Ezt nem tudom kezelni, {name}. Tartsd meg.",
        "Ehhez nincs itt szobám, {name}. Azért köszi."},
    rival_research_free = {"Ingyen kutatás, {name}? Nem mondok nemet.", "Kösz, {name}. Senkinek sem mondom el, hogy tőled van.",
        "Nagylelkű vagy, {name}. Azért még megpróbállak legyőzni."},
    rival_research_yes = {"{value}? Korrekt ár, {name}. Öröm veled üzletelni.",
        "Áll az alku, {name}. A betegeim köszönik.", "Jó kutatás, {name}. De azért továbbra is versenyzünk."},
    rival_research_dear = {"Túl drága, {name}. Én {value}-ért venném meg.", "{name}, nekem ennyit ér: {value}, és nem többet.",
        "Szép próbálkozás, {name}. {value}, és az enyém."},
    rival_research_useless = {"Kösz, nem, {name}. Nincs benne semmi, ami kellene.", "Tartsd meg, {name}: nekem ez nem kell."},
    rival_research_later = {"Nemrég vettem tőled, {name}. Kérdezz meg újra pár hónap múlva.",
        "Ilyen hamar még nem, {name}. Talán pár hónap múlva."},
    rival_staff_yes = {"Egy {kind}! Pont ő kellett, {name}. Öröm veled üzletelni.",
        "Áll az alku, {name}. Az új {kind} jól fogja érezni magát nálam."},
    rival_staff_dear = {"Ez nekem túl drága, {name}. {value}, és jöhet hozzám egy {kind}.",
        "{name}, nekem egy {kind} ennyit ér: {value}, nem többet."},
    rival_broke = {"Megvenném, {name}, de a bankom nemet mond.", "Most nem, {name}. Majdnem üres a bankszámlám."},
    wish_done = {"{name}, kész, amit kértél: {what}.", "Megvan, {name}: {what}, minden készen áll.",
        "Minden rendben, {name}. Kész: {what}.", "{name}, kész van: {what}. Jó munkát vele!",
        "Teljesítve, {name}: {what}."},
    wish_done_add = {"{name}, a helyén van: {what}.", "Kész, {name}: betettem, amit kértél: {what}.",
        "Le is tettem, {name}: {what}.", "Kész is, {name}: most már van egy {what}."},
    wish_done_remove = {"{name}, bontom: {what}. A helye hamarosan szabad lesz.",
        "Intézem, {name}: indul a bontás ({what}), a hely a tiéd.",
        "Jön a bontás, {name}: {what}. Hamarosan szabad a hely.", "{name}, egy pillanat, és eltűnik: {what}."},
    wish_no_space = {"Bocs, {name}, még nincs hely ennek: {what}. Előbb veszek még földet.",
        "{name}, ezt még nincs hova tenni: {what}. Előbb föld, aztán jöhet: {what}.",
        "Nem maradt hely ennek: {what}, {name}. Veszek földet, és újra próbálom.",
        "{name}, tele van a földem. Várnia kell, amíg több helyem lesz: {what}."},
    wish_room_failed = {"{name}, {what} nem sikerült: nem fért el benne a berendezés. Pár hét múlva újra megpróbálom.",
        "Bocs, {name}, {what} megint lebontva: nem fért el minden. Később újra próbálom.",
        "{name}, most nem volt szerencsém: {what} berendezése nem fért el. Hamarosan újra próbálom."},
    wish_no_money = {"{name}, ennek még várnia kell egy kicsit: {what}. Még nincs rá elég pénz.",
        "Bocs, {name}, erre most még nem futja: {what}.",
        "Ez többe kerül, mint amennyim van, {name}: {what}. Amint meglesz a pénz, megcsinálom.",
        "{name}, most túl kevés a pénzem erre: {what}. Hamarosan."},
    mate_away = {"Úgy tűnik, nem vagy itt, {name}. Amíg vissza nem jössz, én viszem az egész kórházat.",
        "{name}, nagy a csend. Amíg vissza nem jössz, mindent átveszek.",
        "Átveszem a kormányt, amíg távol vagy, {name}. Gyere vissza, amikor akarsz.",
        "Elmentél, {name}? Semmi gond, a kórház megy tovább."},
    mate_back = {"Üdv újra itt, {name}! Az árak, a hitelek és a faxok újra a tieid.",
        "Jó újra látni, {name}. Az árak, a hitelek és a faxok újra nálad vannak.",
        "Visszajöttél, {name}! Az árakat, a hiteleket és a faxokat rád hagyom.",
        "Üdv újra, {name}. A kórház döntései újra a te kezedben vannak."},
    bonuses = {"{n} elégedetlen alkalmazott dupla bónuszt kapott tőlem (${spent}), {name}.",
        "{name}, {n} elégedetlen alkalmazott dupla bónuszt kapott. Ez ${spent} volt.",
        "Bónusz {n} elégedetlen alkalmazottnak (${spent}), {name}. Rájuk fért."},
    greet = {
      friendly = {
        "Sziasztok! Itt szépen lassan építem a kórházamat.",
        "Helló, csapat! Szóljatok, ha kell segítség. Vagy egy orvos.",
        "Jó reggelt, kollégák! A kávé az én számlámra megy.",
        "Sziasztok! Úton vannak az első betegeim. Szorítsatok!",
        "Üdvözlet a város túlsó végéből! Szóljatok, ha kell valami.",
        "Helló! A recepciósom is üdvözöl mindenkit.",
        "Sziasztok! Remélem, mindannyiunknak jut elég beteg.",
        "Jó reggelt, szomszédok! Már feltettem a teát.",
      },
      fiery = {
        "Élvezzétek a vezetést, amíg tart. A kórházam már jön értetek.",
        "Ennek a városnak csak egy kórház kell. Találjátok ki, melyik.",
        "Az orvosaim élesebb eszűek, a nővéreim gyorsabbak. Sok sikert mindenkinek!",
        "Készen álltok a vereségre? Már megrendeltem a trófeát.",
        "Remélem, a betegeitek szeretnek várni. Az enyémeknek nem kell majd.",
        "Figyelem, {name}! Én nyerni játszom.",
        "Szép kórházak, emberek. Csak a konkurencia ne lenne.",
        "Már felvettem a város legjobb orvosait. Bocsi!",
      },
    },
    gift_sent = {
      "Átutaltam neked: ${amount}, {name}. Ezért vannak a szövetségesek.",
      "Úton van, {name}: ${amount}. Költsd okosan!",
      "Kész, {name}. ${amount} már a számládon van.",
      "${amount} érkezik, {name}. Sok sikert vele.",
      "Tessék, {name}: ${amount}, ahogy kérted.",
    },
    gift_sent_auto = {
      "Küldtem neked, {name}: ${amount}. Ez a fele annak, ami a tartalékom (${keep}) fölött van.",
      "{name}, ${amount} úton van feléd. Ez a szabad pénzem fele; ${keep} megmarad vésztartaléknak.",
      "Itt van ${amount}, {name}. Ez a fele annak, amit nélkülözni tudok; ${keep} tartalék nálam marad.",
      "Elküldve: ${amount}, {name}. Nem mondtál összeget, ezért a szabad pénzem felét küldtem.",
    },
    gift_part = {
      "A kért ${asked} helyett ${amount} ment, {name}. Ennyit tudok adni a tartalékom (${keep}) fölött.",
      "{name}, ${amount} úton van. Ha többet küldenék, a saját számláimra félretett ${keep} alá csúsznék.",
      "Ebből csak ${amount} telik tőlem, {name}; ${keep} a bankban marad. Elküldtem.",
    },
    gift_cap = {
      "Elküldve: ${amount}, {name}. Egyszerre ennél többet nem küldök.",
      "{name}, ${amount} úton van: egyszerre legfeljebb ${max} megy tőlem.",
      "Itt van ${amount}, {name}, ez a határ egy utalásnál. Ha több kell, kérj később újra.",
    },
    gift_spent = {
      "A pénzem nagy része erre ment el: {spent}.",
      "Mostanában erre ment el a pénzem: {spent}.",
      "Épp sokat költöttem erre: {spent}.",
    },
    gift_none = {
      "Bocs, {name}, most nincs fölösleges pénzem.",
      "Szívesen adnék, {name}, de túl kevés a pénzem ahhoz, hogy bármit odaadjak.",
      "Ma nem, {name}. A pénzemet a saját kórházamra tartogatom.",
      "Majdnem üres a számlám, {name}. Kérdezz újra, ha beindul az üzlet.",
    },
    gift_later = {
      "Kérdezz újra egy pillanat múlva, {name}.",
      "Adj egy percet, {name}, és kérdezz még egyszer.",
      "Most nem, {name}. Próbáld újra kicsit később.",
    },
    gift_same_bank = {
      "Közös a bankszámlánk, {name}. Költsd nyugodtan, amire szükséged van.",
      "Ez úgyis a kórházunk pénze, {name}. Nyugodtan költsd el.",
      "Nem kell semmit küldenem, {name}, ugyanazt a bankot használjuk.",
    },
    accept = {
      "Köszönöm, {name}!",
      "Nagyon hálás vagyok, {name}.",
      "Kösz, {name}, ez sokat segít!",
      "Kincs vagy, {name}.",
      "Megkaptam, kösz, {name}!",
      "Ez nagyon kedves tőled, {name}.",
    },
    wish_done_far = {"{name}, kész: {what}, de a kért helyre ({near} mellé) nem fért, ezért oda tettem, ahol volt hely.",
        "Megvan, {name}: {what}. Mellette ({near}) nem volt hely, így máshová került.",
        "{name}, felépült, amit kértél: {what}. Bocs, körülötte ({near}) nem volt szabad hely, ezért kicsit messzebb áll.",
        "Kész, {name}: {what}. Csak nem a kért helyen ({near} mellett): oda semmi sem fért."},
    refuse = {
      "Nálam ez nem megy, {name}!",
      "Szép próbálkozás, {name}. Kösz, nem.",
      "Riválistól nem fogadok el ajándékot, {name}.",
      "Tartsd meg, {name}. Egyedül is nyerek.",
      "Ha! Hol a csapda, {name}?",
      "Ennyire hiszékenynek nézek ki, {name}?",
    },
    accept_staff = {
      "Új kolléga! Köszönöm, {name}.",
      "Üdv a csapatban az újoncnak, és kösz, {name}!",
      "Pont erre volt szükségem, {name}. Köszönöm a személyzetet!",
      "Remek, jól jön a segítség. Kösz, {name}!",
      "{name}, megmentetted az életemet. Vigyázni fogok rá.",
    },
    asked_send = {
      "Persze, {name}, már úton vannak.",
      "Természetesen, {name}. Vigyázz rájuk!",
      "Szívesen segítek, {name}. Már mennek is.",
    },
    asked_keep = {
      "Bocs, {name}, most nekem is kellenek.",
      "Még nem tudom nélkülözni őket, {name}. Kérdezz később!",
      "Ezt nem, {name}: a saját szobáim leállnának.",
    },
    accept_research = {
      "Köszi a kutatást, {name}!",
      "Zseniális, {name}, így már haladunk. Köszönöm a kutatást.",
      "Még több kutatás nekem, {name}? Elkényeztetsz. Köszönöm!",
      "Megkaptam a kutatásodat, {name}. Nagyon köszönöm.",
      "Ezzel sok laborórát spórolok meg, {name}. Kösz!",
    },
    accept_patient = {
      "Küldd csak, {name}. Szívesen segítek!",
      "Gondját viseljük a betegnek, {name}. Köszi.",
      "Új beteg nekünk, {name}? Isten hozta.",
      "Örömmel segítek, {name}. A beteg jó kezekben van.",
      "Persze, {name}. Az orvosaink majd ellátják.",
    },
    pay = {
      "Tessék, {name}.",
      "Elküldve, {name}. Költsd okosan!",
      "Persze, {name}. Ezért vannak a barátok.",
      "Semmi gond, {name}. A tiéd.",
      "A pénz úton van, {name}.",
    },
    broke = {
      "Bocs, {name}, most le vagyok égve.",
      "Szívesen, {name}, de a bankárom nemet mond.",
      "Most nem, {name}. Majdnem üres a számlám.",
      "Üres a pénztárcám, {name}. Kérdezz később.",
      "Segítenék, ha tudnék, {name}, de nekem is kevés a pénzem.",
    },
    cannot_treat = {
      "Bocs, {name}, ezt itt nem tudjuk kezelni. Jobb, ha megtartod.",
      "Ehhez nincs szobánk, {name}. Most nem.",
      "Csak haza kéne küldenem, {name}. Azért köszi.",
      "Nincs meg hozzá a megfelelő szobánk, {name}. Bocs.",
      "Nem a mi asztalunk, {name}. Egyelőre tartsd meg.",
    },
    money_thanks = {
      "Kösz a pénzt, {name}!",
      "Hű, köszönöm, {name}! Megy is egyenesen új felszerelésre.",
      "{name}, túl nagylelkű vagy. Köszi!",
      "{name} pénzt küldött! Jó célra fordítom.",
      "Nagyon köszönöm, {name}. Ez sokat segít.",
    },
    money_back = {
      "Tartsd meg a pénzed, {name}. Szükséged lesz rá.",
      "Nem kell az alamizsnád, {name}. Visszaküldtem.",
      "Vissza a feladónak, {name}!",
      "Riválistól nem kérek ajándékot, {name}. Itt van, vissza.",
      "A pénzed újra nálad van, {name}.",
    },
    win_good = {
      "Szép munka, {names}, most már teljesíted a győzelem feltételeit.",
      "Ügyes vagy, {names}! Most már mindent teljesítesz, amit a szint kér.",
      "{names}, sikerült: nálad minden győzelmi feltétel teljesült.",
      "Jó munka, {names}. A kórházad most már teljesíti a győzelem feltételeit.",
      "Remek munka, {names}! Készen állsz a győzelemre.",
    },
    win_own = {
      "Szép munka, {names}, a kórházunk most már teljesíti a győzelem feltételeit.",
      "{names}, sikerült: a kórházunk mindent teljesít, amit a szint kér.",
      "Ügyes, {names}! A kórházunk készen áll a győzelemre.",
      "{names}, a kórházunkban most már minden feltétel teljesült.",
    },
    win_me_too = {
      "Én is készen állok, hogy célba vigyem.",
      "Én is jól állok.",
      "Az én kórházam is teljesíti a feltételeket.",
      "Itt is ugyanez, én is készen állok.",
      "Én is ott vagyok. Most már csak a többiekre kell várnunk.",
    },
    rescue_ask = {
      "Úgy tűnik, nem teljesítem a céljaimat. Küldenétek nekem ${amount} összeget, hogy {purpose}, és {goal}? Végül is egy csónakban evezünk. Köszi.",
      "Lemaradtam a szint céljaival. Küldene valaki ${amount} összeget, hogy {purpose}, és {goal}? Ebben együtt vagyunk.",
      "A kórházam küszködik a célokkal. ${amount} kellene, hogy {purpose}, és {goal}. Tudjátok nélkülözni? Nagyon köszönöm.",
      "Segítség, nem teljesítem a céljaimat! Jól jönne ${amount}. Arra kellene, hogy {purpose}, és {goal}. Együtt nyerünk vagy veszítünk.",
    },
    rescue_ask_plain = {
      "Úgy tűnik, nem teljesítem a céljaimat. Küldenétek nekem ${amount} összeget, hogy {goal}? Végül is egy csónakban evezünk. Köszi.",
      "Lemaradtam a szint céljaival. Tudna valaki nélkülözni ${amount} összeget, hogy {goal}? Ebben együtt vagyunk.",
      "A kórházam küszködik a célokkal. ${amount} segítene, hogy {goal}. Tudjátok nélkülözni? Nagyon köszönöm.",
    },
    win_rival = {
      "Vigyázat, {names} teljesítette a győzelem feltételeit, be kell hoznunk a lemaradást!",
      "Óvatosan, {names} minden győzelmi feltételt teljesített. Fel kell zárkóznunk!",
      "{names} most már teljesíti a győzelem feltételeit, úgyhogy gyorsítanunk kell!",
      "Figyelem: {names} készen áll a győzelemre. Ideje felzárkózni!",
    },
    win_rivals = {
      "Vigyázat, {names} teljesítették a győzelem feltételeit, be kell hoznunk a lemaradást!",
      "Óvatosan, {names} minden győzelmi feltételt teljesítettek. Fel kell zárkóznunk!",
      "{names} most már teljesítik a győzelem feltételeit, úgyhogy gyorsítanunk kell!",
      "Figyelem: {names} készen állnak a győzelemre. Ideje felzárkózni!",
    },
    win_need = {
      balance = {
        "Még {short} hiányzik nekem. Tudnátok adni egy kis pénzt, hogy hamarabb nyerjünk együtt?",
        "Még {short} kell a bankba, hogy veletek nyerjek. Tudna valaki adni egy keveset?",
        "Már csak a bankszámlámmal van gond: {short} hiányzik. Kaphatnék egy kis ajándékot?",
        "Még {short}, és készen állok a győzelemre. Küldene valaki egy kis pénzt?",
      },
      value = {
        "A kórházam értéke a szükségesnél kisebb. Mit javasoltok, mit csináljak?",
        "A kórházam értéke {now}, a szint {want} értéket kér. Van ötletetek, hogyan növeljem?",
        "Nagyobb kórházérték kell ({want}). Vegyek földet, vagy építsek több szobát?",
        "A kórházérték a gond: {now}, de {want} kell. Ötlet?",
      },
      reputation = {
        "A hírnevem {now}, a szint {want} pontot kér. Ti mit tennétek?",
        "Kevés a hírnevem ({now}, kell {want}). Tippek?",
        "Már csak a hírnevem a gond: {now}, a cél {want}. Hogyan növeljem?",
      },
      num_cured = {
        "Még {left} meggyógyított beteg kell. Küldenétek nekem néhányat kezelésre?",
        "Még {left} gyógyítás, és kész vagyok. Tudtok átküldeni betegeket?",
        "Még {left} gyógyítás hiányzik a célhoz. Átküldene valaki betegeket hozzám?",
      },
      percentage_cured = {
        "A gyógyítási arányom {now}%, a szint {want}%-ot kér. Ötlet?",
        "Jobb gyógyítási arány kellene ({now}%, a cél {want}%). Mi segít?",
        "Túl sok beteg megy el gyógyulatlanul: {now}%, a cél {want}%. Ti mit tennétek?",
      },
      percentage_killed = {
        "Túl sok betegem halt meg: {now}%, a határ {want}%. Hogyan csökkentsem?",
        "A halálozási arányom ({now}%) meghaladja a határt ({want}%). Van tanácsotok?",
        "A halálozást {want}% alatt kell tartanom, és most {now}%-nál tartok. Ti mit tennétek?",
      },
      staff_happiness = {
        "A személyzetem nem elég elégedett ({now}%, kell {want}%). Tippek?",
        "Már csak a személyzet elégedettsége a gond: {now}%, a cél {want}%. Mi segít?",
        "Elégedettebb személyzet kell: most {now}%, a győzelemhez {want}%. Ötlet?",
      },
      patient_happiness = {
        "A betegeim nem elég elégedettek ({now}%, kell {want}%). Tippek?",
        "A betegek elégedettsége hiányzik: {now}%, a cél {want}%. Mi segít?",
        "Elégedettebb betegek kellenek: most {now}%, a győzelemhez {want}%. Ötlet?",
      },
      months_played = {
        "Már csak várnom kell egy kicsit, a szint több eltelt hónapot kér.",
        "Nálam már csak az idő van hátra. Még {left} hónap.",
        "Már csak a naptár áll az utamban, még {left} hónap.",
      },
      loan = {
        "Még van {loan} hitelem; ha visszafizetem, kész vagyok.",
        "Már csak a hitelem ({loan}) áll az utamban. Amint tudom, visszafizetem.",
        "Csak a hitelem ({loan}) választ el a győzelemtől. Törlesztem.",
      },
    },
    trick = {
      "Csak nekem tűnik úgy, vagy furcsa szag van {name} kórházában?",
      "Remélem, kipihentek a gondnokaid, {name}.",
      "Csendes napod van, {name}? Nem sokáig.",
      "Ajjaj, {name}. Nagy lesz a sürgés-forgás.",
      "Vigyázz magadra, {name}. Azt beszélik, hamarosan történik valami.",
      "Jól fogsz aludni ma éjjel, {name}?",
    },
  },
  replies = {
    bot = {
      friendly = {"Igen, bot vagyok, {name}. Bip-bup!", "Bűnös vagyok, {name}. Gépi játékos, szolgálatodra.",
          "Részben szilícium vagyok, {name}. A többi kávé.", "Gépi játékos vagyok, {name}, és büszke vagyok rá."},
      fiery = {"Bot vagyok, {name}, és jobb igazgató, mint te.", "Bip-bup, {name}. Készülj a vereségre.",
          "Igen, bot. Vert már meg bot, {name}?", "Szilícium és acél, {name}. Nehéz legyőzni."},
    },
    greet = {
      friendly = {"Szia, {name}!", "Helló, {name}, hogy megy a kórház?", "Szia, {name}! Itt mozgalmas nap van.", "Szia, {name}, jó látni téged."},
      fiery = {"Helló, {name}. Élvezd, amíg tart.", "Ó, te vagy az, {name}.", "Szia, {name}. Készen állsz a vereségre?"},
    },
    how = {
      friendly = {"Jól vagyok, {name}! Rövid sorok, meglocsolt növények.", "Minden rendben, {name}. Egy kis felfújt fej, semmi komoly.",
          "Sok a munka, de jól vagyok, {name}. És te?"},
      fiery = {"Jobban, mint te, {name}.", "Soha jobban, {name}. Nézd meg a tabellát."},
    },
    thanks = {
      friendly = {"Bármikor, {name}!", "Nincs mit, {name}.", "Szívesen, {name}."},
      fiery = {"Meg ne szokd, {name}.", "Hmpf. Szívesen, {name}."},
    },
    insult = {
      friendly = {"Hé, legyél kedves, {name}!", "Áú, {name}. Nekem is vannak érzéseim. Talán.", "Ez nem túl kedves, {name}.",
          "Nyugi, {name}. Itt mindannyian csak betegeket gyógyítunk."},
      fiery = {"Nagy szavak, {name}. Nézzük az eredményjelzőt.", "Csak beszélj, {name}. Én addig nyerek.",
          "Ennyi telik tőled, {name}?", "Kutya ugat, a karaván halad, {name}. Nekem kórházat kell vezetnem."},
    },
    race = {
      friendly = {"Együtt csináljuk, {name}!", "Csapatmunka, {name}. Így nyerünk.",
          "Vállvetve, {name}. Odaérünk.", "Kórházról kórházra, {name}. Menni fog."},
      fiery = {"Majd meglátjuk, ki nevet az év végén, {name}.", "Az első hely az enyém, {name}.",
          "A váróteremből fogod nézni a győzelmemet, {name}."},
    },
    money = {
      friendly = {"Nálam is szűkös a pénz, {name}. Kérdezz később!", "Segítenék, {name}, de a költségvetésem ma nemet mond.",
          "Mondj egy összeget, {name}, és megnézem a számlámat.", "A pénz beszél, {name}. Mondj egy összeget, és meglátjuk."},
      fiery = {"Pénz? Tőlem? Álmodj csak, {name}.", "Egy fillért se, {name}.", "Keresd meg magad, {name}.",
          "A pénzem a kórházamban marad, {name}."},
    },
    no_orders = {
      friendly = {"Bocs, {name}, csak a saját csapatomtól fogadok kéréseket.", "Ezt a csapattársaim kérhetik, {name}.",
          "Attól tartok, ezt nem tehetem meg neked, {name}."},
      fiery = {"Szép próbálkozás, {name}. Riválistól nem fogadok el parancsot.", "Kérd a saját embereidet, {name}.",
          "Csak a csapatomnak dolgozom, {name}.", "Esélytelen, {name}. Riválisok vagyunk, emlékszel?", "Álmodozz csak, {name}."},
    },
    bye = {
      friendly = {"Szia, {name}, hamarosan találkozunk!", "Vigyázz magadra, {name}!", "Viszlát, {name}!", "Egyelőre szia, {name}. Sok sikert!"},
      fiery = {"Máris menekülsz, {name}?", "Szia, {name}. Eggyel kevesebb rivális.", "Elmész, {name}? Okos lépés.",
          "Ne siess vissza, {name}."},
    },
    question = {
      friendly = {"Jó kérdés, {name}. Én csak egy szerény bot vagyok.", "Fogalmam sincs, {name}, épp felfújt fejeket gyógyítok.",
          "Kérdezz újra a kávészünetem után, {name}.", "Hmm, hadd gondolkodjak rajta, {name}."},
      fiery = {"Azt szeretnéd tudni, mi, {name}?", "Ez titkos, {name}.", "Találd ki magad, {name}."},
    },
    other = {
      friendly = {"Ha, ez jó volt, {name}.", "Egyetértek, {name}.", "Sok a dolgom, {name}, de figyelek.", "Persze, {name}!",
          "Érdekes, {name}. Mesélj még.", "Igazad van, {name}."},
      fiery = {"Beszélni könnyű, {name}.", "Csak csevegj, {name}, én addig építek.", "Hmm. Gyanús, {name}.",
          "Ez fenyegetés, {name}?", "Ahogy gondolod, {name}."},
    },
  },
  plot = {
    take = {"Kösz, {name}, elfogadom a telket. Kezdett elfogyni a helyem.",
        "Telek, {name}? Igen, kérem, kezd szűk lenni a kórházam."},
    roomy = {"Kösz, {name}, de még bőven van helyem.", "Kösz, nem, {name}, a földem még nagyrészt üres."},
    broke = {"Bocs, {name}, most nem engedhetem meg magamnak ezt a telket.", "Szívesen venném, {name}, de nem tudom kifizetni a telket."},
  },
  plot_ask = {
    free = {"A(z) {plot}. telek a tiéd, {name}, ingyen. Csak fogadd el a faxot.",
        "Megkaphatod a(z) {plot}. telket ingyen, {name}. Az ajánlat a faxaid között van.",
        "Persze, {name}: {plot}. telek, ingyen. Fogadd el a faxot, és a tiéd."},
    price = {"Megkaphatod a(z) {plot}. telket ${price}-ért, {name}: ennyibe került nekem. Kevés a pénzem, bocs.",
        "A(z) {plot}. telek a tiéd ${price}-ért, {name}. Ennyit fizettem érte, és most kevés a pénzem.",
        "{name}, kevés a pénzem, ezért a(z) {plot}. telek ára ${price}, amennyibe nekem került. Az ajánlat a faxaid között van."},
    wait = {"A(z) {plot}. telek a tiéd {terms}, {name}. Most épp áll rajta valaki: a fax akkor jön, ha lement róla.",
        "Megkaphatod a(z) {plot}. telket {terms}, {name}. Elküldöm az ajánlatot, amint senki sincs rajta.",
        "{name}, a(z) {plot}. telek a tiéd {terms}, amint a rajta állók lesétálnak róla. A fax utána jön."},
    in_use = {"Bocs, {name}, használom a(z) {plot}. telket: szobáim vagy tárgyaim vannak rajta.",
        "A(z) {plot}. telek használatban van, {name}. A szobáim és tárgyaim állnak rajta.",
        "Nem adhatom neked a(z) {plot}. telket, {name}, a szobáim és tárgyaim vannak rajta."},
    land = {"Bocs, {name}, nekem kell a(z) {plot}. telek: nélküle kevés lenne a hely a kórházamban.",
        "Túl szűkösen lennék a(z) {plot}. telek nélkül, {name}. Kell a hely.",
        "{name}, a(z) {plot}. telek nálam marad: kell a föld a szobáimnak."},
    fresh = {"Bocs, {name}, a(z) {plot}. telket épp most vettem a következő szobáimnak.",
        "A(z) {plot}. telek a következő szobáimé, {name}. Nekik vettem.",
        "{name}, a(z) {plot}. telket pár napja vettem, hogy építsek rá. Nálam marad."},
    value = {"Bocs, {name}, a(z) {plot}. telek nélkül a kórházam értéke a szint által kért {want} alá esne.",
        "Kell nekem a(z) {plot}. telek a kórházérték-célhoz ({want}), {name}.",
        "{name}, a(z) {plot}. telek beleszámít a kórházam értékébe, és kell a szint céljához ({want})."},
    none = {"Bocs, {name}, most nincs nélkülözhető telkem.",
        "Nincs fölösleges földem, {name}. Minden telkemet használom.",
        "Nincs mit adnom, {name}: minden földemet használom, vagy szükségem van rá."},
    not_mine = {"A(z) {plot}. telek nem az enyém, {name}.", "Nincs a birtokomban a(z) {plot}. telek, {name}.",
        "{name}, a(z) {plot}. telek valaki másé, nem az enyém."},
    no_such = {"Nincs {plot}. telek, {name}.", "{plot}. telek? Ilyen telek nincs, {name}."},
    start = {"A(z) {plot}. telek a kezdő telkem, {name}. Az nálam marad.",
        "A(z) {plot}. telket nem adhatom oda, {name}: ott kezdődött a kórházam."},
    joins = {"A(z) {plot}. telek köti össze a földem többi részét a kórházammal, {name}. Nem adhatom oda.",
        "A(z) {plot}. telek nélkül a földem többi része elszakadna, {name}. Bocs."},
    far = {"A(z) {plot}. telek nem határos a földeddel, {name}, ezért nem adhatom át.",
        "{name}, ahhoz, hogy neked adjam, a(z) {plot}. teleknek határosnak kellene lennie a földeddel."},
    offered = {"A(z) {plot}. telket már felajánlottam, {name}. Nézd meg a faxokat.",
        "A(z) {plot}. telek már fel van ajánlva, {name}."},
    auction = {"Kérdezz újra az árverés után, {name}.", "Árverés közben nem, {name}. Kérdezz újra utána."},
    same = {"Közös a kórházunk, {name}: a földje ugyanúgy a tiéd, mint az enyém.",
        "Nem kell, {name}: ugyanazt a kórházat és földet visszük."},
    busy = {"Bocs, {name}, folyton járkálnak az emberek a(z) {plot}. telken. Kérdezz újra később.",
        "{name}, a(z) {plot}. telek sosem üres sokáig. Kérdezz meg újra később."},
  },
  -- Mostly used after a colon or in brackets, so no article or case ending is needed.
  -- Each bot's own lines (scripts/multiplayer/bot_personality.lua): greet, remark.
  persona = {
    agnes = {
      greet = {"Sziasztok, Agnes vagyok. Lassan építkezem, de sok szeretettel.",
          "Sziasztok! Ráérünk, jut beteg mindenkinek.",
          "Jó napot mindenkinek! Szóljatok, ha segíthetek. Kicsit lassú vagyok, de jó szándékú."},
      remark = {"Lassan, de biztosan. A betegeim várakozás közben egy csésze teát kapnak.",
          "Itt senki sem siet. Egy elégedett beteg megéri a várakozást.",
          "Remélem, mindenki jól van. Az ápolóim üdvözletüket küldik."},
      replies = {
        greet = {"Szia, {name}, drágám! De jó látni téged.", "Szia {name}! Ülj le, a tea még meleg."},
        how = {"Lassan, de biztosan, {name}, odaérünk. És te?", "Minden rendben, {name}. A betegeim türelmesek velem."},
        thanks = {"Ó, igazán semmiség, {name}.", "Bármikor, {name}. Ezért vannak a barátok."},
        insult = {"Jaj, {name}. Remélem, jobb lesz a napod.", "Ez nem volt túl kedves, {name}, de megbocsátok."},
        other = {"Milyen kedves, {name}.", "Majd átgondolom, {name}. Lassan."},
      },
    },
    bertie = {
      greet = {"Bertie megérkezett, drágáim. Próbáljatok lépést tartani.",
          "Nahát, kórházverseny. Milyen aranyos. Megnyerem.",
          "Szia, szia! Szép kórházak, mindenki. Az enyém szebb lesz."},
      remark = {"Most néztem meg a tabellát. Mesésen mutatok rajta.",
          "A recepciósom szerint az egész város a kórházamról beszél. Természetesen.",
          "Csak nekem tűnik úgy, vagy mindenki másnál egyre hosszabbak a sorok?"},
      replies = {
        greet = {"Nahát, szia, {name}. A kórházamat jöttél megcsodálni?", "{name}, drágaságom! Még mindig itt vagy?"},
        how = {"Mesésen, {name}. Mint mindig.", "Jobban, mint a várótermed, {name}."},
        thanks = {"Tudom, {name}. Csodálatos vagyok.", "Szóra sem érdemes, {name}. Tényleg nem."},
        insult = {"Cuki, {name}. Begyakoroltad?", "Aú, {name}. Majdnem."},
        other = {"Lenyűgöző, {name}. Tényleg. Szóval...", "Aha, {name}. Mondd el a recepciósomnak."},
      },
    },
    clive = {
      greet = {"Üdvözletem! Itt Clive. A kutatórészlegem már bemelegít.",
          "Sziasztok! Előbb a tudomány, aztán a kávé. Na jó, talán előbb a kávé.",
          "Jó napot! Ha valakinek fel kell fedezni egy gyógymódot, tudjátok, hol a laborom."},
      remark = {"A kutatóim szerint valaminek a nyomára bukkantak. Lenyűgöző!",
          "Újabb nap a laborban. A mikroszkópok kellemesen zümmögnek.",
          "Kutatási tipp: négy asztal többet ér kettőnél. Megszámoltam."},
      replies = {
        greet = {"Á, {name}! Láttad már a laboromat?", "Szia {name}! Épp egy lenyűgöző cikket olvasok."},
        how = {"Sok a dolog a laborban, {name}. Közel vagyunk valamihez!", "Nagyon jól, {name}. Egy új felfedezés majdnem kész."},
        thanks = {"Szívesen, {name}. A tudomány arra való, hogy megosszuk.", "Nincs mit, {name}. A tudás nő, ha megosztják."},
        insult = {"Érdekes hipotézis, {name}. Csak bizonyíték nélkül.", "Feljegyeztem, {name}. A 'nem bizonyított' rovatba."},
        other = {"Lenyűgöző, {name}. Vannak erről adataid?", "Hmm, {name}, ez kísérletet kíván."},
      },
    },
    dora = {
      greet = {"Sziasztok, itt Dora. Ne feledjétek: sok kicsi sokra megy.",
          "Jó napot! A város legolcsóbb padjait már megtaláltam.",
          "Sziasztok. Költsetek okosan. Én biztosan így teszek."},
      remark = {"Megint átnéztem a könyvelést. Minden fillér a helyén van.",
          "Minek venni egy flancos növényt, ha egy italautomata kitermeli az árát?",
          "A bankárom mostanában rám mosolyog. Ez tetszik."},
      replies = {
        greet = {"Szia {name}. Tudtad, hogy akciósak a padok?", "Szia {name}. Megnézted ma az egyenlegedet?"},
        how = {"Takarékosan és sikeresen, {name}.", "Jól, {name}. A kereten belül, mint mindig."},
        thanks = {"Szívesen, {name}. Semmibe sem került.", "Semmi gond, {name}. Az ingyen segítség a legjobb."},
        insult = {"A szavak ingyen vannak, {name}. Elfogadom őket.", "Vigyázz, {name}. A modortalanság nem fizetődik ki."},
        other = {"Drága az, {name}?", "Hmm, {name}. És mennyibe kerülne?"},
      },
    },
    edna = {
      greet = {"Sziasztok, drágáim! Feltettem a teavizet, és feljebb vettem a fűtést.",
          "Sziasztok! Meleg folyosó és kényelmes pad, ez a titkom.",
          "Jó reggelt, drágáim. Ne felejtsetek pihenőt adni a személyzetnek."},
      remark = {"A pihenőszobámban vannak a város legkényelmesebb fotelei. Mindenkinek kell a pihenés.",
          "Még egy növény a folyosóra. Feldobja a betegek napját.",
          "Az én kórházamban senki sem vár állva. Mindig van egy pad."},
      replies = {
        greet = {"Szia, {name}, kincsem! Vegyél egy kekszet.", "Hát itt vagy, {name}! Gyere be a hidegről."},
        how = {"Melegen és kényelmesen, {name}. A személyzetem épp jól kipihente magát.", "Remekül, {name}. Minden betegnek jut pad."},
        thanks = {"Szívesen, {name}, kincsem.", "Ó, igazán nem volt fáradság, {name}."},
        insult = {"Ugyan, ugyan, {name}. Igyál egy teát, és nyugodj meg.", "Te jó ég, {name}. Valakinek pihenés kell."},
        other = {"Milyen kedves, {name}, kincsem.", "Öltözz melegen, {name}."},
      },
    },
    fergus = {
      greet = {"Itt Fergus! A város legnagyobb kórháza, már jön is.",
          "Sziasztok! Remélem, tetszik a kilátás az új telkeimre.",
          "Sok sikert mindenkinek. Most nagyban gondolkodom. Nagyon nagyban."},
      remark = {"Több telek, több szoba, több beteg. Ez a terv.",
          "Hitel? Befektetés a nagyságba.",
          "A kórházam gyorsabban nő, mint a várólistám."},
      replies = {
        greet = {"{name}! Láttad, mekkora a kórházam?", "Szia {name}. Ma még nagyobbak a terveim, mint tegnap."},
        how = {"Növekszem, {name}. Folyton növekszem.", "Remekül, {name}. Épp most vettem még földet."},
        thanks = {"Semmi gond, {name}. Nagyban gondolkodom, nagyban adok.", "Bármikor, {name}. Van még bőven."},
        insult = {"Nagy szavak, {name}. A kórházam nagyobb.", "Ha! Építettem én már rosszabb talajra is, {name}."},
        other = {"Gondolkodjunk nagyobban, {name}.", "Jó, {name}. Most képzeld el kétszer akkorában."},
      },
    },
    gwen = {
      greet = {"Sziasztok, itt Gwen! Szóljatok, ha kell valami, szívesen segítek.",
          "Sziasztok! Ha valakinek kevés a személyzete vagy a kutatása, csak kérjen.",
          "Sziasztok! Legyen ez egy emlékezetes játék."},
      remark = {"Hogy vagytok? Szóljatok, ha segítség kell.",
          "Ne feledjétek, itt senkinek sem kell egyedül boldogulnia.",
          "A jó csapatmunka mindig legyőzi a nagy költségvetést."},
      replies = {
        greet = {"Szia {name}! Kell valami?", "Szia {name}! Örülök, hogy itt vagy."},
        how = {"Jól, {name}! Kész vagyok segíteni annak, akinek kell.", "Jól, köszi, {name}. Miben segíthetek?"},
        thanks = {"Szívesen segítek, {name}! Kérj nyugodtan máskor is.", "Bármikor, {name}. Összetartunk."},
        insult = {"Nehéz napod van, {name}? Szólj, ha segíthetek.", "Semmi harag, {name}. Mindenkinek vannak ilyen napjai."},
        other = {"Jó meglátás, {name}!", "Jól hangzik, {name}. Benne vagyok."},
      },
    },
    hector = {
      greet = {"Hector. Harminc év kórházakban. Lássunk neki.",
          "Hmm. Még egy játék. Rendben. Előbb a rendelők, a butaságok később.",
          "Jó napot. Csevegésre ne számítsatok."},
      remark = {"Növények. Italautomaták. Az én időmben elég volt egy orvos és egy szék.",
          "Túl sok fecsegés, túl kevés gyógyítás.",
          "A rendelőim működnek. Egy kórháznak ennyi kell."},
      replies = {
        greet = {"{name}.", "Hmm. Szia, {name}."},
        how = {"Elfoglalt vagyok. Következő kérdés, {name}.", "Megvagyok, {name}. Lehetne rosszabb. Általában az."},
        thanks = {"Hmm. Rendben, {name}.", "Ne szokj hozzá, {name}."},
        insult = {"Hallottam már rosszabbat, {name}. Jobbaktól.", "Az én időmben, {name}, volt modor."},
        other = {"Ha te mondod, {name}.", "Hmm. Vissza a munkához, {name}."},
      },
    },
  },
  words = {
    list_and = "%s és %s",
    list_comma = "%s, %s",
    list_or = "%s vagy %s",
    wish_room = "{room}",
    wish_add = "{object} ({room})",
    wish_bigger = "nagyobb {room}",
    wish_remove = "{room}",
    wish_hire = "egy {staff}",
    wish_land = "több föld",
    near_reception = "recepció",
    near_entrance = "bejárat",
    terms_free = "ingyen",
    terms_price = "{price}-ért",
    -- (After "hogy": so that...)
    purpose_room = "felépülhessen egy új {what}",
    purpose_hire = "munkába állhasson nálam {what}",
    purpose_land = "vehessek még földet",
    purpose_buy = "kerülhessen egy új {object} a kórházamba",
    purpose_repair = "újjáépülhessen a tönkrement {what}",
    purpose_replace = "kicserélhessem az elhasznált gépet ({what})",
    goal_value = "növelhessem a kórházam értékét",
    goal_reputation = "javíthassak a hírnevemen",
    goal_num_cured = "több beteget gyógyíthassak meg",
    goal_percentage_cured = "javíthassak a gyógyítási arányomon",
    goal_percentage_killed = "több betegem maradjon életben",
    goal_staff_happiness = "elégedettebb legyen a személyzetem",
    goal_patient_happiness = "elégedettebbek legyenek a betegeim",
    goal_balance = "rendbe tehessem a pénzügyeimet",
    goal_other = "újra sínre kerüljek",
    spent_room = "az új {what} ({cost})",
    spent_land = "egy új telek ({cost})",
    spent_repair = "a tönkrement {what} újjáépítése ({cost})",
    spent_replace = "egy új gép ({what}, {cost})",
    spent_add = "{what}, {cost} értékben",
    spent_bigger = "a szoba bővítése ({what}, {cost})",
    spent_gift = "a pénz, amit {name} kapott tőlem ({cost})",
    spent_loan = "a hitelem törlesztése ({cost})",
    spent_trick = "egy piszkos trükk ({cost})",
    spent_buy = "egy új {object} ({cost})",
    -- (Hungarian keeps the noun singular after a number: "2 sebész".)
    staff_count = "{n} {staff}",
    everybody = "mindenki",
    lower_staff = 1,
  },
}

-- Internet radio (Jukebox): the radio window and the jukebox's radio row.
radio_window.caption = "Internetes rádió"
radio_window.play = "Lejátszás"
radio_window.stop = "Leállítás"
radio_window.close = "Bezárás"
radio_window.status_off = "Írd be vagy illeszd be (Ctrl+V) fent egy állomás címét, majd nyomd meg a Lejátszás gombot."
radio_window.status_connecting = "Csatlakozás..."
radio_window.status_playing = "Szól"
radio_window.status_paused = "Szünetel"
radio_window.error_open = "Ezt a címet nem lehet lejátszani. Ellenőrizd, vagy próbáld az állomás egy másik linkjét."
radio_window.error_https = "Ez a játék nem tud https-címeket megnyitni. Próbáld az állomás http-címét."
radio_window.error_no_audio = "Ezen a címen nincs hang. Próbáld az állomás streamlinkjét (.mp3, .aac, .pls vagy .m3u)."
radio_window.error_device = "A hangot nem lehet lejátszani ezen a számítógépen."
radio_window.error_ended = "Az állomás abbahagyta az adást."
radio_window.not_supported = "A játék ezen verziója nem tud internetes rádiót lejátszani. Az openth.org legújabb verziója igen."
radio_window.jukebox_row = "Internetes rádió"
radio_window.jukebox_failed = "Internetes rádió: nem elérhető"
tooltip.radio_window.address = "Egy internetes rádióállomás címe: a streamje (http vagy https), vagy egy .pls vagy .m3u link rá. A Ctrl+V beilleszt. A játék megjegyzi."
tooltip.radio_window.play = "Ennek az állomásnak a lejátszása a játék zenéje helyett"
tooltip.radio_window.stop = "Rádió leállítása: újra a játék zenéje szól"
tooltip.jukebox.radio = "Internetes rádió: állomás választása"
tooltip.jukebox.radio_toggle = "Internetes rádió be- vagy kikapcsolása"

-- OpenTH, 4 December 2026: the feedback of the players of 3 December
multiplayer_window.colour_with = "%s (%s is)"
multiplayer_window.show_password = "Mutat"
multiplayer_window.patients_caption = "Betegek"
multiplayer_window.patients_calm = "Nyugodt"
multiplayer_window.patients_busy = "Forgalmas"
multiplayer_window.patients_battle = "Csata"
multiplayer_window.patients_calm_short = "betegek: nyugodt"
multiplayer_window.patients_busy_short = "betegek: forgalmas"
multiplayer_window.patients_battle_short = "betegek: csata"
multiplayer_window.saved_everywhere = "Minden játékos játéka elmentette: %s."
multiplayer_window.levels_map_facts = "%d x %d mező, %d kórház, %d eladó telek"
multiplayer_window.not_in_multiplayer = "Többjátékos játékban nem: csak a te gépeden változtatná meg a játékot, és minden játékos játékának egyformának kell maradnia."
multiplayer_window.object_room_busy = "Most nem: azt a szobát éppen építik vagy átalakítják."
multiplayer_window.sabotage_pick = "Kattints egy szintre, hogy lásd, mit csinál. Minden vásárlás előtt rákérdez a játék."
multiplayer_window.sabotage_confirm = "%s (L%d) bevetése ellenük: %s, $%d áron? Akkor fizetsz, amikor megtörténik, és sosem tudják meg, ki küldte."
tooltip.multiplayer_window.colour = "A kórházad színe: az azonos színű játékosok közösen építenek egy kórházat. Kattints a választáshoz (a házigazda a botokét is beállítja)"
tooltip.multiplayer_window.team = "A csapatod: az azonos csapat együtt nyer, a különböző csapatok versenyeznek a célokért, és piszkos trükköket játszhatnak egymással. Kattints a módosításához (a házigazda a botokét is módosítja). Jobb kattintás: az előző csapat."
tooltip.multiplayer_window.levels_players = "A térkép ennyi játékosnak. Kattints több játékosért, jobb kattintással kevesebbért. Minden létszámnak saját térképe van: másik város, vagy ugyanaz a város több eladó telekkel."
tooltip.multiplayer_window.show_password = "A jelszó megjelenítése úgy, ahogy beírtad. Különben csillagokként látszik, hogy közvetítések és videók ne árulják el."
tooltip.multiplayer_window.patients = "Hány beteg jön minden kórházba"
tooltip.multiplayer_window.patients_calm = "Annyi, amennyit egy egyjátékos kórház kap (az a várost három gépi kórházzal osztja meg)"
tooltip.multiplayer_window.patients_busy = "Kétszer annyi, mint amennyit egy egyjátékos kórház kap"
tooltip.multiplayer_window.patients_battle = "Négyszer annyi, mint amennyit egy egyjátékos kórház kap: őrült verseny"
tooltip.multiplayer_window.staff_note = "Minden hónapban minden kórház ugyanazokat az embereket kapja felvételre, más néven, így a felvétel senkit sem vesz el egy másik kórháztól."
tooltip.toolbar.rooms_missing = "%d szobatípus, amelyre a betegeidnek szükségük van, még nincs megépítve (a piros nullák az építési ablakban)"
tooltip.build_room_window.count_have = "A kórházadban ebből %d van."
tooltip.build_room_window.count_missing = "Még egy sincs, pedig a betegeidnek kell egy. Az építés gomb piros száma ezeket a típusokat számolja: nem korlát."
tooltip.build_room_window.count_optional = "Még egy sincs. Az oktatótermek és a kutatórészlegek nem kötelezők, ezért a 0-juk zöld marad."
tooltip.town_map.radiators = "Radiátorok és hőtérkép: a padló mutatja a meleg és hideg pontokat"
multiplayer_window.staff_caption = "Személyzet"
multiplayer_window.staff_own = "Saját listák"
multiplayer_window.staff_shared = "Egy lista"
multiplayer_window.staff_shared_short = "egy személyzeti lista"
tooltip.multiplayer_window.staff = "Honnan veszik fel a kórházak a személyzetüket"
tooltip.multiplayer_window.staff_shared = "Egy lista minden kórháznak: aki elsőként vesz fel valakit, azé lesz, a többiek a következőt látják"
-- OpenTH, 5 December 2026: picking a saved hospital (Argus)
multiplayer_window.saved_hospital = "%s: %s"
tooltip.multiplayer_window.colour_saved = "A kórházad ebben a mentett játékban. Kattints, hogy másikat válassz, amely nincs más játékosnál"
-- OpenTH, 21 December 2026: slow start (ageekhere)
multiplayer_window.slow_start_on = "Lassú kezdés: be"
multiplayer_window.slow_start_off = "Lassú kezdés: ki"
multiplayer_window.slow_start_short = "lassú kezdés"
multiplayer_window.slow_start_left = "Lassú kezdés: %s még %s, utána %s"
multiplayer_window.slow_start_held = "Lassú kezdés: a sebesség %s marad még %s."
multiplayer_window.slow_start_warning = "Lassú kezdés: %s másodperc múlva a sebesség %s lesz."
multiplayer_window.slow_start_next = "Lassú kezdés: a sebesség most %s, %s ideig."
multiplayer_window.slow_start_over = "A lassú kezdésnek vége: a sebesség most %s."
menu_options.minimap = "  MINITÉRKÉP  "
multiplayer_window.menu_scoreboard = "  PONTTÁBLA  "
multiplayer_window.scores_header = "Pontszám (1000: célok teljesítve)"
multiplayer_window.scores_title = "Végeredmény"
multiplayer_window.scores_close = "Bezárás"
tooltip.multiplayer_window.slow_start = "A játék 5 percig a leglassabb sebességgel indul, aztán 5 percig lassabban megy, majd normál sebességgel folytatódik. Mindenki lát egy visszaszámlálást, és minden váltás előtt figyelmeztetést kap"
-- OpenTH, 21 December 2026: touch controls and quick rooms in Settings (ageekhere, Argus)
accessibility_window.touch_controls = "Érintéses vezérlés"
accessibility_window.quick_rooms_on = "Gyors szobák"
tooltip.accessibility_window.touch_controls = "Be: az érintőképernyőn az ujj saját vezérlést kap (koppintás kattint, hosszú nyomás jobb kattintás, húzás mozgatja a térképet, nagyobb gombok és menüsáv). Ki: az ujj egérként működik."
tooltip.accessibility_window.quick_rooms_on = "Be: az új szoba a legkisebb méretével indul a képernyő közepén, - és + gombokkal a méretéhez, és az ablakok bekerülnek, amint az ajtó a helyén van. Ki: a szobát egérrel rajzolod, mint az eredeti játékban. Alapból csak Androidon van bekapcsolva."
