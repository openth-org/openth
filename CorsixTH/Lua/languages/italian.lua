--[[ Copyright (c) 2010 Manuel "Roujin" Wolf, 2024 Peppe "Inkub0" Malara,
   2024 Sebastiano Pistore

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

Font("cp437")
Language("Italiano", "Italian", "it", "ita")
Inherit("english")
Inherit("original_strings", 3)
Encoding(utf8)
IsArabicNumerals(true)

-- override
-- TODO? Any more original strings that are off in italian translation?
adviser.warnings.money_low = "Stai finendo i soldi!"
-- TODO: tooltip.graphs.reputation -- this tooltip talks about hospital value. Actually it should say reputation.
-- TODO: tooltip.status.close -- it's called status window, not overview window.

-- The originals of these two contain one space too much
fax.emergency.cure_not_possible_build = "E' necessario costruire un %s" -- È unsupported by TH font
fax.emergency.cure_not_possible_build_and_employ = "E' necessario costruire un %s e assumere un %s" -- È unsupported in TH font

-- An override for the squits becoming the the squits see issue 1646
adviser.research.drug_improved_1 = "Il medicinale per %s è stato migliorato dal Reparto ricerca."

-------------------------------  NEW STRINGS  -------------------------------
date_format = {
  daymonth = "%1% %2:months%",
}

object.litter = "Spazzatura"
tooltip.objects.litter = "Spazzatura: Lasciata sul pavimento da un paziente perché non ha trovato un cestino in cui gettarla."

object.rathole = "Tana di ratti"
tooltip.objects.rathole = "Casa di una famiglia di ratti che trova l'ospedale abbastanza sporco da poterci vivere."

tooltip.fax.close = "Chiudi questa finestra senza cancellare il messaggio"
tooltip.message.button = "Click sinistro per aprire il messaggio"
tooltip.message.button_dismiss = "Click sinistro per aprire il messaggio, click destro per eliminarlo"
tooltip.casebook.cure_requirement.hire_staff = "Hai bisogno di assumere personale per somministrare questa cura"
tooltip.casebook.cure_type.unknown = "Ancora non sei a conoscenza di una cura per questa malattia"
tooltip.research_policy.no_research = "Non c'è nessuna ricerca in corso in questa categoria al momento"
tooltip.research_policy.research_progress = "Progresso verso una nuova scoperta in questa categoria: %1%/%2%"

menu["player_count"] = "NUMERO GIOCATORI"

menu_file = {
  load =    " (%1%) CARICA   ",
  save =    " (%1%) SALVA   ",
  restart = " (%1%) RIAVVIA",
  quit =    " (%1%) ESCI   "
}

menu_options = {
  sound = "  (%1%) SUONO   ",
  announcements = "  (%1%) ANNUNCI   ",
  music = "  (%1%) MUSICA   ",
  jukebox = "  (%1%) JUKEBOX  ",
  lock_windows = "  BLOCCA FINESTRE  ",
  edge_scrolling = "  SCORRIMENTO AI BORDI  ",
  capture_mouse = "  CATTURA MOUSE  ",
  adviser_disabled = "  (%1%) CONSIGLIERE  ",
  warmth_colors = "  COLORI RISCALDAMENTO  ",
  wage_increase = "  RICHIESTE STIPENDI",
  twentyfour_hour_clock = "  OROLOGIO 24 ORE  "
}

menu_options_game_speed = {
  pause               = "  (%1%) PAUSA  ",
  slowest             = "  (%1%) LENTISSIMO  ",
  slower              = "  (%1%) LENTO  ",
  normal              = "  (%1%) NORMALE  ",
  max_speed           = "  (%1%) VELOCITA' MASSIMA  ",
  and_then_some_more  = "  (%1%) E ANCORA DI PIU'  ",
}

menu_options_warmth_colors = {
  choice_1 = "  ROSSO  ",
  choice_2 = "  BLU VERDE ROSSO  ",
  choice_3 = "  GIALLO ARANCIONE ROSSO  ",
}

menu_options_wage_increase = {
  grant = "    CONCEDI ",
  deny =  "    NEGA ",
}

-- Add F-keys to entries in charts menu (except briefing), also town_map was added.
menu_charts = {
  bank_manager  = "  (%1%) BANCA  ",
  statement     = "  (%1%) RENDICONTO  ",
  staff_listing = "  (%1%) PERSONALE  ",
  town_map      = "  (%1%) MAPPA CITTADINA  ",
  casebook      = "  (%1%) REGISTRO CURE  ",
  research      = "  (%1%) RICERCA  ",
  status        = "  (%1%) RIEPILOGO  ",
  graphs        = "  (%1%) GRAFICI  ",
  policy        = "  (%1%) GESTIONE  ",
}


-- The demo does not contain this string
menu_file.restart = "  RIAVVIA  "

menu_debug = {
  jump_to_level               = "  SALTA AL LIVELLO  ",
  connect_debugger            = "  (%1%) CONNETTI SERVER LUA DBGp  ",
  transparent_walls           = "  (%1%) MURI TRASPARENTI  ",
  limit_camera                = "  LIMITA TELECAMERA  ",
  disable_salary_raise        = "  DISABILITA AUMENTI DI SALARIO  ",
  make_debug_fax              = "  CREA FAX DI DEBUG  ",
  make_debug_patient          = "  CREA PAZIENTE DI DEBUG  ",
  cheats                      = "  (%1%) CHEAT  ",
  lua_console                 = "  (%1%) CONSOLE LUA  ",
  debug_script                = "  (%1%) ESEGUI SCRIPT DI DEBUG  ",
  calls_dispatcher            = "  GESTORE CHIAMATE  ",
  dump_strings                = "  (%1%) DUMP DELLE STRINGHE  ",
  dump_gamelog                = "  (%1%) DUMP DEL GAMELOG  ",
  map_overlay                 = "  MAPPA IN SOVRAPPOSIZIONE  ",
  sprite_viewer               = "  VISUALIZZATORE SPRITE  ",
  allow_blocking_off_areas    = " CONSENTI IL BLOCCO DI ALCUNE AREE ",
}
menu_debug_overlay = {
  none                        = "  NESSUN OVERLAY  ",
  flags                       = "  FLAG  ",
  positions                   = "  POSIZIONI  ",
  heat                        = "  TEMPERATURA  ",
  byte_0_1                    = "  BYTE 0 & 1  ",
  byte_floor                  = "  BYTE PAVIMENTO  ",
  byte_n_wall                 = "  BYTE N MURO  ",
  byte_w_wall                 = "  BYTE W MURO  ",
  byte_5                      = "  BYTE 5  ",
  byte_6                      = "  BYTE 6  ",
  byte_7                      = "  BYTE 7  ",
  parcel                      = "  LOTTO  ",
}
menu_player_count = {
    players_1 = "  1 GIOCATORE  ",
    players_2 = "  2 GIOCATORI  ",
    players_3 = "  3 GIOCATORI  ",
    players_4 = "  4 GIOCATORI  ",
}
adviser = {
  room_forbidden_non_reachable_parts = "Mettere la stanza in questa posizione bloccherebbe l'accesso ad alcune parti dell'ospedale.",
  staff_place_advice = {
    not_enough_lecture_chairs = "Agli studenti di medicina serve sempre uno sgabello per sedersi!",
  },
  warnings = {
    no_desk = "Dovresti costruire un banco di accettazione ed assumere una receptionist!",
    no_desk_1 = "Se vuoi che i pazienti vengano nel tuo ospedale dovrai assumere una receptionist e costruirle un banco accettazione dove farla lavorare!",
    no_desk_2 = "Ben fatto, deve essere un record mondiale: quasi un anno e nessun paziente! Se vuoi continuare come Manager di questo ospedale dovrai assumere una receptionist e costruire un banco di accettazione dove farla lavorare!",
    no_desk_3 = "Grandioso, quasi un anno e ancora non hai personale all'accettazione! Come ti aspetti di trovare pazienti, ora vedi di rimediare e di non fare più casini!",
    no_desk_4 = "Una receptionist ha bisogno del banco accettazione per accogliere i clienti quando arrivano",
    no_desk_5 = "Beh, era ora, presto dovresti cominciare a vedere arrivare i pazienti!",
    no_desk_6 = "Hai una receptionist, che ne dici quindi di costruirle un banco di accettazione dove poter lavorare?",
    no_desk_7 = "Hai costruito il banco di accettazione, quindi che ne dici di assumere una receptionist? Non vedrai pazienti finché non risolvi questa cosa!",
    cannot_afford = "Non hai abbastanza soldi in banca per assumere quella persona!", -- I can't see anything like this in the original strings
    cannot_afford_2 = "Non hai abbastanza soldi in banca per fare quell'acquisto!",
    falling_1 = "Ehi! Non è divertente, attento a dove clicchi: qualcuno potrebbe farsi male!",
    falling_2 = "Basta fare casini, a te piacerebbe?",
    falling_3 = "Ahi, deve far male, qualcuno chiami un dottore!",
    falling_4 = "Questo è un ospedale, non un parco giochi!",
    falling_5 = "Non è il luogo adatto per far cadere le persone, sono malate sai!",
    falling_6 = "Non è una sala da bowling, i malati non dovrebbero essere trattati così!",
    research_screen_open_1 = "Devi costruire un Reparto Ricerca prima di poter accedere alla schermata Ricerca.",
    research_screen_open_2 = "La ricerca è disabilitata in questo livello.",
    researcher_needs_desk_1 = "Un ricercatore ha bisogno di una scrivania su cui lavorare.",
    researcher_needs_desk_2 = "Al tuo ricercatore ha fatto piacere tu gli abbia concesso una pausa. Se invece volevi assegnare più personale alla ricerca devi procurare a ognuno di loro una scrivania sulla quale lavorare.",
    researcher_needs_desk_3 = "Ogni ricercatore ha bisogno della propria scrivania su cui poter lavorare.",
    nurse_needs_desk_1 = "Ogni infermiera ha bisogno della propria scrivania su cui poter lavorare.",
    nurse_needs_desk_2 = "Alla tua infermiera ha fatto piacere tu le abbia concesso una pausa. Se invece volevi assegnare più personale al reparto devi procurare a ognuna di loro una scrivania sulla quale lavorare.",
    low_prices = "I tuoi prezzi per %s sono troppo bassi. Questo attirerà più persone nel tuo ospedale, ma non guadagnerai molto da ognuno di loro.",
    high_prices = "I tuoi prezzi per %s sono alti. In questo modo vedrai buoni guadagni sul breve periodo, ma a lungo andare spingerai molte persone ad andarsene.",
    fair_prices = "I tuoi prezzi per %s sembrano giusti ed equilibrati.",
    patient_not_paying = "Un paziente è andato via senza pagare %s perché è troppo costosa!",
    another_desk = "Dovrai costruire un'altra scrivania per la nuova receptionist.",
    cannot_afford_machine = "Ti servono almeno $%1% in banca per pagare %2%!",
  },
  cheats = {
    th_cheat = "Congratulazioni, hai sbloccato i cheat!",
    roujin_on_cheat = "Sfida di Roujin attivata! Buona fortuna...",
    roujin_off_cheat = "Sfida di Roujin disattivata.",
    norest_off_cheat = "Uff! Sembra che quel ronzio finalmente sia svanito. Ora il tuo staff riposerà adeguatamente.",
    norest_on_cheat = "Oh no! Sembra che il tuo personale abbia assunto troppa caffeina e non senta più il bisogno di riposare.",
  },
}

dynamic_info.patient.actions.no_gp_available = "In attesa che venga costruito un ambulatorio"
dynamic_info.staff.actions.heading_for = "Sta andando verso %s"
dynamic_info.staff.actions.fired = "Licenziato"
dynamic_info.patient.actions.epidemic_vaccinated = "Non sono più infetto"
dynamic_info.object.strength_extra_info = "Forza %d (Migliorabile a %d)"
dynamic_info.staff.actions.vaccine = "Sta vaccinando un paziente"

progress_report.free_build = "COSTRUZIONE LIBERA"

fax = {
   choices = {
    return_to_main_menu = "Ritorna al menu principale",
    accept_new_level = "Vai al livello successivo",
    decline_new_level = "Continua a giocare un altro po'",
  },
  emergency = {
    num_disease_singular = "C'è una persona con %s che richiede la tua immediata attenzione.",
    free_build = "Se hai successo la tua reputazione aumenterà, ma se fallisci la tua reputazione verrà intaccata pesantemente.",
  },
  vip_visit_result = {
    remarks = {
      free_build = {
        "Hai proprio un bell'ospedale! Anche se non è difficile ottenerlo con fondi illimitati, eh?",
        "Non sono un economista, ma penso che anch'io avrei potuto dirigere quest'ospedale, non so se mi spiego...",
        "Un ospedale molto ben gestito. Attento alla crisi economica però! Ah, giusto... non te ne sei dovuto preoccupare.",
      }
    }
  }
}

letter = {
  dear_player = "Caro %s\n",
  custom_level_completed = "Ben fatto! Hai completato tutti gli obiettivi di questo livello personalizzato!",
  return_to_main_menu = "Vuoi tornare al menu principale o vuoi continuare a giocare?",
  campaign_level_completed = "Ottimo lavoro! Hai completato il livello. Ma non è ancora finita!\n Saresti interessato a una posizione nell'ospedale %s?",
  campaign_completed = "Incredibile! Sei riuscito a completare tutti i livelli. Ora puoi rilassarti e divertirti a riempire i forum su internet con i tuoi fantastici risultati. Buona fortuna!",
  campaign_level_missing = "Mi dispiace, ma sembra che il livello successivo di questa campagna non sia presente. (Nome: %s)",
}

install = {
  title = "----------------------------- Installazione CorsixTH -----------------------------",
  th_directory = "CorsixTH ha bisogno di una copia dei file dati di Theme Hospital (o della demo) per essere eseguito. Per favore indica la posizione della cartella HOSP nell'installazione di Theme Hospital.",
  ok = "Ok",
  exit = "Esci",
  cancel = "Annulla",
}

misc = {
  not_yet_implemented = "(non ancora implementato)",
  no_heliport = "Non è stata ancora scoperta nessuna malattia, non c'è un eliporto sulla mappa oppure potrebbe essere necessario costruire un banco accettazione e assumere una receptionist",
  epidemic_no_icon_to_toggle = "Impossibile mostrare/nascondere icone infezione - non ci sono epidemie in corso che non siano gia' state rivelate",
  epidemic_no_diseases = "Impossibile creare epidemia - non ci sono malattie contagiose disponibili.",
  cant_treat_emergency = "Il tuo ospedale non può affrontare questa emergenza perché la sua malattia non è stata scoperta. Sentiti libero di riprovare.",
  earthquakes_on = "I terremoti sono abilitati",
  epidemics_on = "Le epidemie sono abilitate",
  epidemic_no_receptionist = "Impossibile creare epidemia - nessuna reception funzioante",
  epidemics_off = "Le epidemie sono disabilitate",
  earthquakes_off = "I terremoti sono disabilitati",
}

hotkeys_file_err.file_err_01 = "Impossibile caricare il file hotkeys.txt. Assicurati che CorsixTH abbia permessi in lettura/scrittura "
hotkeys_file_err.file_err_02 = ", oppure usa l'opzione --hotkeys-file=filename in riga di comando per specificare un file con tali permessi. Per riferimento, l'errore durante il caricamento era: "

main_menu = {
  new_game = "Nuova partita",
  custom_campaign = "Campagna personalizzata",
  custom_level = "Livello personalizzato",
  continue = "Continua partita",
  load_game = "Carica partita",
  options = "Opzioni",
  map_edit = "Editor mappe",
  savegame_version = "Versione salvataggi: ",
  version = "Versione: ",
  exit = "Esci",
  updates_off = "Disabilita aggiornamenti",
}

tooltip.main_menu = {
  new_game = "Nuova partita",
  custom_campaign = "Gioca una campagna creata dalla comunità",
  custom_level = "Costruisci il tuo ospedale in un livello personalizzato",
  load_game = "Carica una partita salvata in precedenza",
  options = "Modifica le impostazioni",
  map_edit = "Crea una mappa personalizzata",
  exit = "No, per favore non andartene!",
}

load_game_window = {
  caption = "Carica partita (%1%)",
}

tooltip.load_game_window = {
  load_game = "Carica la partita %s",
  load_game_number = "Carica la partita %d",
  load_autosave = "Carica autosalvataggio",
}

custom_game_window = {
  caption = "Partita personalizzata",
  free_build = "Costruzione libera",
  load_selected_level = "Inizia",
}

tooltip.custom_game_window = {
  choose_game = "Clicca su un livello per avere più informazioni",
  free_build = "Spunta questa casella per giocare senza soldi, né vittoria o sconfitta",
  load_selected_level = "Carica e gioca il livello selezionato",
}

custom_campaign_window = {
  caption = "Campagna personalizzata",
  start_selected_campaign = "Inizia campagna",
}

tooltip.custom_campaign_window = {
  choose_campaign = "Seleziona una campagna per avere più informazioni",
  start_selected_campaign = "Carica il primo livello di questa campagna",
}

save_game_window = {
  caption = "Salva partita (%1%)",
  new_save_game = "Nuovo salvataggio",
}

tooltip.save_game_window = {
  save_game = "Sovrascrivere salvataggio %s",
  new_save_game = "Inserisci il nome per un nuovo salvataggio",
}

save_map_window = {
  caption = "Salva mappa (%1%)",
  new_map = "Nuova mappa",
}

tooltip.save_map_window = {
  map = "Sovrascrivi mappa %s",
  new_map = "Inserisci il nome per il salvataggio della mappa",
}

menu_list_window = {
  name = "Nome",
  save_date = "Modificata",
  back = "Indietro",
  ok = "OK",
}

tooltip.menu_list_window = {
  name = "Clicca qui per ordinare la lista in ordine alfabetico",
  save_date = "Clicca qui per ordinare la lista in base alla data dell'ultima modifica",
  back = "Chiudi questa finestra",
  ok = "Conferma scelta",
}

-- Width / height's translation doesn't fit - had to write "larghezza" and "altezza" shorter
options_window = {
  caption = "Opzioni",
  option_on = "On",
  option_off = "Off",
  capture_mouse = "Cattura Mouse",
  option_enabled = "Attiv.",
  check_for_updates = "Cerca aggiornamenti",
  customise = "Personalizza",
  folder = "Cartelle",
  language = "Lingua del gioco",
  hotkey = "Scorciatoie",
  back = "Indietro",
  option_disabled = "Disabilitato",
  hotkey = "Scorciatoie",
  option_enabled = "Abilitato",
  right_mouse_scrolling_option_right = "Bottone Destro",
  right_mouse_scrolling_option_middle = "Bottone Centrale",
  right_mouse_scrolling = "Scorrimento con Mouse",
}
graphics_window = {
  fullscreen = "Schermo intero",
  width = "Largh",
  height = "Alt",
  option_on = "On",
  option_off = "Off",
  apply = "Applica",
  cancel = "Cancella",
}

tooltip.options_window = {
  capture_mouse = "Clicca per attivare o disattivare la cattura del puntatore all'interno della finestra di gioco",
  customise = "Altre impostazioni che puoi cambiare per personalizzare la tua esperienza di gioco",
  folder = "Opzioni cartelle",
  language = "La lingua in cui verrà mostrato il testo",
  select_language = "Seleziona la lingua del gioco",
  language_dropdown_item = "Seleziona %s come lingua",
  back = "Chiudi la finestra delle opzioni",
  hotkey = "Cambia le scorciatoie da tastiera.",
  language_dropdown_no_font = "Seleziona un font nelle impostazioni delle cartelle per abilitare questa lingua",
  cancel_zoomspeed = "Esci senza cambiare la velocità di zoom",
  cancel_shift_scrollspeed = "Esci senza cambiare la velocità di scorrimento con Maiusc.",
  check_for_updates = "Imposta se il gioco deve cercare aggiornamenti all'avvio.",
}
tooltip.graphics_window = {
  fullscreen = "Decidi se il gioco verrà eseguito a schermo intero o in finestra",
  fullscreen_button = "Clicca per attivare o disattivare la modalità a schermo intero",
  width = "Inserisci la larghezza dello schermo desiderata",
  height = "Inserisci l'altezza dello schermo desiderata",
  apply = "Applica la risoluzione inserita",
  cancel = "Esci senza cambiare la risoluzione",
}

accessibility_window = {
  scrollspeed = "Vel. scorrimento",
  shift_scrollspeed = "Vel. scorrimento veloce",
  zoom_speed = "Velocità zoom",
}

tooltip.accessibility_window = {
  scrollspeed = "Imposta la velocità di scorrimento con il mouse tra 1 (più bassa) e 10 (più veloce). Il default è 2.",
  shift_scrollspeed = "Imposta la velocità di scorrimento con il tasto MAIUSC premuto tra 1 (più bassa) e 10 (più veloce). Il default è 4.",
  scrollspeed = "Imposta la velocità di scorrimento tra 1 (minimo) e 10 (massimo). Il valore predefinito è 2.",
  shift_scrollspeed = "Imposta la velocità di scorrimento mentre si tiene premuto il tasto Maiusc. Da 1 (minimo) a 10 (massimo). Il valore predefinito è 4.",
  apply_shift_scrollspeed = "Applica la velocità di scorrimento dello spostamento selezionata.",
  cancel_scrollspeed = "Esci senza cambiare la velocità di scorrimento.",
  zoom_speed = "Imposta la velocità di zoom della telecamera da 10 (minimo) a 1000 (massimo). Il valore predefinito è 80.",
  cancel_zoomspeed = "Esci senza cambiare la velocità di zoom",
  cancel_shift_scrollspeed = "Esci senza cambiare la velocità di scorrimento con Maiusc.",
  apply_zoomspeed = "Applica la velocità di zoom selezionata.",
  apply_scrollspeed = "Applica la velocità di scorrimento selezionata.",
}

audio_window = {
  audio = "Audio globale",
  jukebox = "Jukebox",
  back = "Indietro",
}

tooltip.audio_window = {
  audio_button = "Attiva o disattiva tutti i suoni del gioco",
  audio = "Attiva o Disattiva Audio",
  jukebox = "Apri il Jukebox per controllare la musica",
}

customise_window = {
  caption = "Impostazioni personalizzate",
  option_on = "On",
  option_off = "Off",
  back = "Indietro",
  movies = "Controllo filmati globale",
  play_intro = "Riproduci filmato introduttivo",
  allow_user_actions_while_paused = "Costruzione durante la pausa",
  volume = "Scorciatoia volume basso",
  alien_dna_only_by_emergency = "Pazienti alieni",
  disable_fractured_bones_females = "Ossa rotte",
  enable_avg_contents = "Oggetti frequenti",
  remove_destroyed_rooms = "Rimuovi stanze distrutte",
}

tooltip.customise_window = {
  movies = "Controllo filmati globale, questo ti permette di disattivare tutti i filmati",
  play_intro = "Disattiva o attiva la riproduzione del filmato introduttivo. I filmati globali devono essere attivati se vuoi che il filmato introduttivo venga riprodotto ogni volta che avvii CorsixTH",
  allow_user_actions_while_paused = "In Theme Hospital al giocatore è consentito utilizzare il menu in alto solo se il gioco è in pausa. Questa è l'impostazione predefinita anche in CorsixTH, ma attivandola tutto è consentito mentre il gioco è in pausa",
  volume = "Se il pulsante per abbassare il volume ti fa aprire anche il Registro Cure, attiva questa opzione per impostare Shift + C come scorciatoia per il Registro Cure",
  alien_dna_only_by_emergency = "A causa dell'assenza delle giuste animazioni abbiamo fatto sì che i pazienti con DNA Alieno possano arrivare solo con un'emergenza. Per permettere ai pazienti con DNA Alieno di visitare il tuo ospedale anche al di fuori delle emergenze disattiva questa opzione",
  disable_fractured_bones_females = "A causa della scarsa qualità di alcune animazioni abbiamo fatto sì che non ci siano pazienti donne con Ossa Rotte. Per far sì che donne con Ossa Rotte visitino il tuo ospedale, disattiva questa opzione",
  enable_avg_contents = "Se vuoi che il gioco ricordi quali oggetti extra aggiungi di solito quando crei una stanza attiva questa opzione",
  back = "Chiudi questo menù e torna al menù delle impostazioni",
  remove_destroyed_rooms = "Se desideri poter rimuovere le stanze distrutte a pagamento, attiva questa opzione",
}

folders_window = {
  caption = "Posizione cartelle",
  theme_hospital_install = "Posizione TH",
  unicode_font = "Font",
  audio_music = "Musica",
  savegames = "Salvataggi",
  screenshots = "Screenshot",
  -- next four are the captions for the browser window, which are called from the folder setting menu
  new_th_location = "Qui puoi specificare una nuova directory di installazione di Theme Hospital o un file ISO. Non appena scegli la nuova directory, il gioco verrà riavviato. Tieni presente che le estensioni dei file non sono attualmente visualizzate.",
  savegames_location = "Seleziona la cartella che vuoi usare per i salvataggi",
  music_location = "Seleziona la cartella che vuoi usare per la tua musica",
  screenshots_location = "Seleziona la cartella che vuoi usare per i tuoi screenshot",
  back  = "Indietro",
}

tooltip.folders_window = {
  browse = "Sfoglia le cartelle",
  theme_hospital_install = "La cartella dell'installazione originale di Theme Hospital, che è richiesto per eseguire CorsixTH",
  unicode_font = "Posizione di un font che è in grado di mostrare i caratteri Unicode richiesti dalla tua lingua. Se non specificata, non potrai scegliere lingue che hanno bisogno di più caratteri rispetto a quelli di cui dispone il gioco originale. Esempio: Russo e Cinese",
  savegames = "Per impostazione predefinita, la cartella dei salvataggi si trova accanto al file di configurazione e verrà utilizzata per archiviare i giochi salvati. In alternativa, puoi usarne un'altra selezionando quella che desideri utilizzare.",
  screenshots = "Per impostazione predefinita, la cartella dei salvataggi si trova accanto al file di configurazione. In alternativa, puoi usarne un'altra selezionando quella che desideri utilizzare.",
  audio_music = "Seleziona la posizione per i tuoi file MP3. Devi aver già creato la cartella e poi selezionare la cartella che hai creato.",
  browse_font = "Sfoglia per selezionare un altro file font",
  browse_saves = "Sfoglia per selezionare un percorso diverso per la tua cartella dei salvataggi",
  browse_screenshots = "Sfoglia per selezionare percorso diverso per la tua cartella degli screenshot",
  browse_music = "Sfoglia per selezionare un percorso diverso per la tua cartella della musica",
  no_font_specified = "Non è stata ancora specificata nessuna posizione per il font!",
  not_specified = "Non è stato ancora specificato nessun percorso per la cartella!",
  default = "Posizione di default",
  reset_to_default = "Ripristina la cartella al suo percorso originario ( %1% )",
  back  = "Chiudi questo menù e torna al menù delle impostazioni",
}

hotkey_window = {
  button_accept = "Accetta",
  button_back = "Indietro",
  button_cancel = "Cancella",
  button_defaults = "Ripristina impostazioni predefinite",
  button_gameSpeedKeys = "Tasti Velocità Gioco",
  button_recallPosKeys = "Richiama tasti Posizione",
  button_toggleKeys = "Attiva/Disattiva Tasti",
  caption_main = "Assegnazione Scorciatoie",
  caption_panels = "Tasti Pannello",
  global_cancel = "Cancella",
  global_cancel_alt = "Cancel Alt",
  global_confirm = "Conferma",
  global_confirm_alt = "Conferma Alt",
  global_connectDebugger = "Debugger",
  global_exitApp = "Esci da App",
  global_fullscreen_toggle = "Schermo Intero",
  global_releaseMouse = "Rilascia Puntatore",
  global_resetApp = "Reset App",
  global_runDebugScript = "Script per Debug",
  global_screenshot = "Screenshot",
  global_showLuaConsole = "Console Lua",
  global_stop_movie_alt = "Ferma Video",
  global_window_close_alt = "Chiudi Finestra",
  ingame_gamespeed_max = "Max",
  ingame_gamespeed_normal = "Normale",
  ingame_gamespeed_slower = "Rallenta",
  ingame_gamespeed_slowest = "Lentissimo",
  ingame_gamespeed_speedup = "Accellera",
  ingame_gamespeed_thensome = "E ancora",
  ingame_jukebox = "Jukebox",
  ingame_loadMenu = "Carica Gioco",
  ingame_openFirstMessage = "Messaggio Livello",
  ingame_panel_bankManager = "Azioni Banca",
  ingame_panel_bankStats = "Saldo in Banca",
  ingame_panel_buildRoom = "Costruisci Stanza",
  ingame_panel_casebook = "Diario clinico",
  ingame_panel_casebook_alt = "Diario clinico 2",
  ingame_panel_casebook_alt02 = "Diario clinico 3",
  ingame_panel_charts = "Grafici",
  ingame_panel_editRoom = "Modifica Stanza",
  ingame_panel_furnishCorridor = "Arreda Corridoio",
  ingame_panel_hireStaff = "Assumi Personale",
  ingame_panel_map_alt = "Mappa Città 2",
  ingame_panel_policy = "Policy",
  ingame_panel_research = "Ricerca",
  ingame_panel_research_alt = "Ricerca 2",
  ingame_panel_staffManage = "Gestisci il Personale",
  ingame_panel_status = "Status",
  ingame_panel_townMap = "Mappa Città",
  ingame_patient_gohome = "Manda a Casa",
  ingame_pause = "Pausa",
  ingame_poopLog = "Visualizza Log",
  ingame_poopStrings = "Visualizza Stringhe",
  ingame_quickLoad = "Carica Salvataggio Veloce",
  ingame_quickSave = "Salvataggio Veloce",
  ingame_quitLevel = "Esci dal Livello",
  ingame_recallPosition_0 = "10",
  ingame_recallPosition_1 = "1",
  ingame_recallPosition_2 = "2",
  ingame_recallPosition_3 = "3",
  ingame_recallPosition_4 = "4",
  ingame_recallPosition_5 = "5",
  ingame_recallPosition_6 = "6",
  ingame_recallPosition_7 = "7",
  ingame_recallPosition_8 = "8",
  ingame_recallPosition_9 = "9",
  ingame_reset_zoom = "Reimposta Zoom",
  ingame_restartLevel = "Riavvia Livello",
  ingame_rotateobject = "Ruota Oggetto",
  ingame_saveMenu = "Salva Gioco",
  ingame_scroll_down = "Scorri in Basso",
  ingame_scroll_left = "Scorri a Sinistra",
  ingame_scroll_right = "Scorri a Destra",
  ingame_scroll_shift = "Velocità Maiusc",
  ingame_scroll_up = "Scorri in Alto",
  ingame_setTransparent = "Trasparente",
  ingame_showCheatWindow = "Menu Cheat",
  ingame_showmenubar = "Mostra barra dei Menu",
  ingame_storePosition_0 = "10",
  ingame_storePosition_1 = "1",
  ingame_storePosition_2 = "2",
  ingame_storePosition_3 = "3",
  ingame_storePosition_4 = "4",
  ingame_storePosition_5 = "5",
  ingame_storePosition_6 = "6",
  ingame_storePosition_7 = "7",
  ingame_storePosition_8 = "8",
  ingame_storePosition_9 = "9",
  ingame_toggleAdvisor = "Consulente",
  ingame_toggleAnnouncements = "Annunci",
  ingame_toggleInfo = "Info",
  ingame_toggleMusic = "Musica",
  ingame_toggleSounds = "Suoni",
  ingame_zoom_in = "Zoom",
  ingame_zoom_in_more = "Ingrandisci",
  ingame_zoom_out = "Rimpicciolisci",
  ingame_zoom_out_more = "Rimpicciolisci",
  panel_altPanelKeys = "Tasti Pannello Alternativi",
  panel_debugKeys = "Tasti Debug",
  panel_gameSpeedKeys = "Tasti Velocità Gioco",
  panel_generalInGameKeys = "Tasti Generali di Gioco",
  panel_globalKeys = "Tasti Generali",
  panel_recallPosKeys = "Richiama Tasti di Posizione",
  panel_scrollKeys = "Tasti Scorrimento",
  panel_storePosKeys = "Salvare Tasti di Posizione",
  panel_toggleKeys = "Attiva/Disattiva Tasti",
  panel_zoomKeys = "Tasti Zoom",
}

font_location_window = {
  caption = "Scegli il font (%1%)",
}

handyman_window = {
  all_parcels = "Tutti i lotti",
  parcel = "Lotto"
}

tooltip.handyman_window = {
  parcel_select = "Il lotto dove l'inserviente può operare, clicca per cambiarlo"
}

new_game_window = {
  caption = "Campagna",
  player_name = "Nome del giocatore",
  option_on = "On",
  option_off = "Off",
  difficulty = "Difficoltà",
  easy = "Assistente (Facile)",
  medium = "Dottore (Medio)",
  hard = "Consulente (Difficile)",
  tutorial = "Tutorial",
  start = "Comincia",
  cancel = "Annulla",
}

tooltip.new_game_window = {
  player_name = "Inserisci il nome col quale vuoi essere chiamato nel gioco",
  difficulty = "Seleziona il livello di difficoltà a cui vuoi giocare",
  easy = "Se non sei pratico di simulatori questa è l'opzione per te",
  medium = "Questa è la via di mezzo se non sei sicuro su cosa scegliere",
  hard = "Se sei abituato a questo tipo di giochi e vuoi una sfida più impegnativa, scegli questa opzione",
  tutorial = "Se vuoi aiuto per cominciare mentre sei in gioco, spunta questa casella",
  start = "Avvia il gioco con le impostazioni scelte",
  cancel = "Oh, non volevo davvero cominciare una nuova partita!",
}

lua_console = {
  execute_code = "Esegui",
  close = "Chiudi",
}

tooltip.lua_console = {
  textbox = "Inserisci qui il codice Lua da eseguire",
  execute_code = "Esegui il codice che hai inserito",
  close = "Chiudi la console",
}

tooltip.toolbar = {
  status = "Riepilogo (%s)",
  casebook = "Registro cure (%s)",
  objects = "Sistemazione oggetti di corridoio (%s)",
  edit = "Modifica stanze/oggetti (%s)",
  reputation = "La tua reputazione",
  research = "Ricerca (%s)",
  date = "La data",
  bank_button = "Tasto Sinistro (%s) per la Gestione Bancaria, Tasto Destro (%s) per il Rendiconto",
  balance = "Il tuo bilancio ",
  machine_menu = "Machine menu (%s)",
  town_map = "Pianta della città (%s)",
  charts = "Grafici (%s)",
  hire = "Assunzione personale (%s)",
  policy = "Gestione (%s)",
  staff_list = "Personale (%s)",
  rooms = "Costruzione stanze (%s)",
}

errors = {
  dialog_missing_graphics = "I file dei dati della demo non contengono questa stringa.",
  save_prefix = "Errore durante il salvataggio: ",
  load_prefix = "Errore durante il caricamento: ",
  no_games_to_contine = "Non ci sono partite salvate.",
  load_quick_save = "Errore, non è possibile caricare il salvataggio veloce perché non esiste, ma non preoccuparti: ne abbiamo appena creato uno al posto tuo!",
  map_file_missing = "Non ho potuto trovare la mappa %s per questo livello!",
  minimum_screen_size = "Per favore inserisci almeno una risoluzione di %dx%d.",
  unavailable_screen_size = "La risoluzione che hai richiesto non è disponibile a schermo intero.",
  alien_dna_only_by_emergency = "NOTA: Non ci sono animazioni per i pazienti Alieni per quando si siedono, aprono o bussano sulle porte etc. Quindi, così come in Theme Hospital, mentre fanno queste cose appariranno normali per poi tornare ad apparire alieni. I pazienti con DNA Alieno appariranno solo se impostati dal file del livello",
  disable_fractured_bones_females = "NOTA: L'animazione per i pazienti donne con Ossa Rotte non è perfetta",
  could_not_load_campaign = "Errore nel caricare la campagna: %s",
  could_not_find_first_campaign_level = "Non è stato possibile trovare il primo livello di questa campagna: %s",
  load_map_prefix = "Errore nel caricamento della Mappa: ",
  save_to_tmp = "Il file al percorso %s non può essere usato. Il gioco è stato salvato qui %s. Errore: %s",
  load_level_prefix = "Errore durante il caricamento del livello: ",
  compatibility_error = {
    new_in_old = "Mi dispiace, ma questo salvataggio è stato creato con una versione più recente di CorsixTH e non è compatibile. Per favore, aggiorna a una versione più recente.",
    full_in_demo = "Mi dispicae, non puoi aprire un salvataggio completo del gioco con i file demo caricati. Aggiorna il percorso della cartella Dati di TH.",
    demo_in_full = "Spiacenti, non puoi aprire un salvataggio demo con i file di gioco completi caricati. Aggiorna il percorso della cartella Dati di TH.",
  },
  dialog_empty_queue = "Mi dispiace, un umanoide aveva una coda di azioni vuota, il che significa che non sapeva cosa doveva fare. Consultare la finestra di comando per informazioni più dettagliate. È stato aperto un dialogo con l'umanoide incriminato. Vorresti che lasciasse l'ospedale?",
}

warnings = {
  levelfile_variable_is_deprecated = "Attenzione: Il livello %s contiene una definizione di variabile deprecata nel file di livello." ..
                                     "'%LevelFile' è stato rinominato in '%MapFile'. Per favore richiedi al creatore della mappa di aggiornare il livello.",
  newersave = "Attenzione, hai caricato un salvataggio da una versione più recente di CorsixTH. Non è consigliabile continuare poiché potrebbero verificarsi arresti anomali. Gioca a tuo rischio.",
}

confirmation = {
  needs_restart = "Cambiare questa impostazione richiede che CorsixTH sia riavviato. Ogni progresso non salvato sarà perduto. Sei sicuro di volerlo fare?",
  abort_edit_room = "Stai attualmente costruendo o modificando una stanza. Se tutti gli oggetti richiesti sono stati posizionati sarà completata, altrimenti sarà cancellata. Continuare?",
  maximum_screen_size = "La risoluzione che hai inserito è superiore a 3000x2000. Risoluzioni maggiori sono supportate, ma richiederanno un hardware migliore per mantenere un livello di frame rate giocabile. Sei sicuro di voler continuare?",
  music_warning = "Nota: è necessario avere la libreria smpeg.dll o equivalente nel tuo sistema operativo, altrimenti non sentirai alcuna musica nel gioco. Vuoi continuare?",
 --This next line isn't in the english.lua, but when strings are dump it is reported missing
  restart_level = "Sei sicuro di voler riavviare il livello?",
  remove_destroyed_room = "Vuoi rimuovere la stanza per $X?",
}

information = {
  custom_game = "Benvenuto in CorsixTH. Divertiti con questa mappa personalizzata!",
  no_custom_game_in_demo = "Spiacente, ma nella versione demo non puoi giocare mappe personalizzate.",
  cannot_restart = "Sfortunatamente questa mappa personalizzata è stata salvata prima che venisse implementata la funzione per riavviare.",
  very_old_save = "Il gioco è stato molto aggiornato da quando hai avviato questo livello. Per assicurarti che tutto funzioni a dovere, considera l'idea di riavviarlo.",
  level_lost = {
    "Peccato! Hai perso il livello. Avrai più fortuna la prossima volta!",
    "Hai perso perchè:",
    reputation = "Hai ucciso più del %d percento dei pazienti.",
    balance = "Il tuo conto in banca è sceso sotto %d.",
    percentage_killed = "Hai ucciso più del %d dei pazienti.",
    cheat = "È stata una tua scelta o hai selezionato il pulsante sbagliato? Non riesci nemmeno a barare correttamente. Divertente, vero?",
  },
  cheat_not_possible = "Non puoi usare questo cheat in questo livello. Non riesci nemmeno a barare correttamente. Divertente, vero?",
}

tooltip.information = {
  close = "Chiudi la finestra delle informazioni",
}

totd_window = {
  tips = {
    "Ogni ospedale per funzionare ha bisogno di alcune strutture di base. Inizia con una reception e un ambulatorio, e il personale necessario. Una volta iniziato, dipenderà tutto dal tipo di pazienti che visiteranno il tuo ospedale. Qualche stanza per le diagnosi e una farmacia sono una buona scelta per iniziare.",
    "I macchinari come la Pompa hanno bisogno di manutenzione più o meno costante. Assumi qualche tuttofare per ripararle, o rischierai che i pazienti e il tuo staff si facciano male.",
    "Il tuo staff lavora duramente, e ogni tanto ha bisogno di riposare. Costruisci una sala del personale per loro.",
    "Ricordati di fornire il tuo ospedale di un impianto di riscaldamento funzionante, o lo staff ed i pazienti rimarranno infelici e infreddoliti.",
    "Il livello di competenza influenza in maniera enorme la qualità e la velocità delle diagnosi. Assegnando un dottore molto abile al tuo ambulatorio non avrai bisogno di costruire molte strutture di diagnosi addizionali.",
    "Assistenti e dottori possono aumentare il loro livello di competenza imparando da un consulente nella sala tirocinio. Se il consulente è anche uno specialista (chirurgo, psichiatra e/o ricercatore), passerà le sue conoscente ai suoi studenti.",
    "Hai provato a digitare il numero di emergenza europea (112) nel fax? Assicurati di avere l'audio attivato!",
    "Il menu d'opzioni non è ancora implementato, ma puoi regolare le impostazioni modificando il file config.txt nella directory di gioco.",
    "Hai selezionato la tua lingua, ma è tutto in Inglese? Aiutaci a tradurre il gioco!",
    "Il team di CorsixTH sta cercando rinforzi!  Ti piacerebbe programmare, tradurre o creare nuovi elementi grafici per CorsixTH? Contattaci nei forum, tramite mail o sul canale IRC (corsix-th su freenode).",
    "Hai trovato un bug? Vuoi segnalare un errore di qualsiasi genere? Invia una segnalazione al nostro bug tracker: th-issues.corsix.org",
    "Ogni livello ha degli obiettivi da raggiungere prima di poter passare al successivo. Controlla la finestra di riepilogo per vedere a che punto sei.",
    "Se vuoi modificare o rimuovere una stanza esistente, puoi farlo con il tasto modifica stanza nella barra degli strumenti in basso.",
    "In un'orda di pazienti in attesa, puoi vedere velocemente chi sta aspettando il proprio turno per una stanza particolare spostando il mouse sulla stanza.",
    "Clicca sulla porta di una stanza per vederne la coda. Puoi fare diverse cose utili, come riordinare la coda o mandare il paziente in un'altra stanza.",
    "Se il personale è infelice chiederà spesso aumenti di salario. Assicurati che il tuo staff stia lavorando in un'ambiente di lavoro confortevole per evitare che accada.",
    "I pazienti avranno sete durante le attese, soprattutto se alzi il riscaldamento! Piazza i distributori di bevande in posizioni strategiche per un po' di guadagni extra. ",
    "Puoi cancellare prematuramente il processo di diagnosi per un paziente e deciderne la cura se hai già incontrato la malattia. Fai attenzione però, dato che fare ciò può incrementare il rischio di una cura sbagliata, risultando nella morte del paziente.",
    "Le emergenze possono essere una buona fonte di guadagno extra, sempre che tu abbia i mezzi sufficienti a gestire l'emergenza in tempo.",
    "Sapevi che puoi assegnare i Tuttofare ad aree specifiche? Basta fare clic sul testo Tutte le aree nel profilo dello staff per scorrerle!",
  },
  previous = "Suggerimento precedente",
  next = "Suggerimento successivo",
}

tooltip.totd_window = {
  previous = "Passa al suggerimento precedente",
  next = "Passa al suggerimento successivo",
}

debug_patient_window = {
  caption = "Debug paziente",
}

tooltip.debug_patient_window = {
  item = "Crea un paziente debug con %s",
}

cheats_window = {
  caption = "Cheat",
  warning = "Attenzione: non riceverai alcun punto bonus alla fine del livello se usi i trucchi!",
  cheated = {
    no = "Cheat usati: No",
    yes = "Cheat usati: Sì",
  },
  cheats = {
    money = "Cheat soldi",
    all_research = "Completa ricerche",
    emergency = "Crea emergenza",
    vip = "Crea VIP",
    earthquake = "Crea terremoto",
    epidemic = "Genera paziente contagioso",
    toggle_infected = "Attiva o disattiva icone infetti",
    create_patient = "Crea paziente",
    end_month = "Fine mese",
    end_year = "Fine anno",
    lose_level = "Perdi livello",
    win_level = "Vinci livello",
    increase_prices = "Aumenta prezzi",
    decrease_prices = "Diminuisci prezzi",
    toggle_earthquake = "Attiva/Disattiva terremoti",
    reset_death_count = "Azzera il conto dei decessi",
    max_reputation = "Reputazione Massima",
    toggle_epidemic = "Attiva/Disattiva epidemie",
    show_infected = "Mostra/Nascondi icone infezione",
  },
  close = "Chiudi",
}

tooltip.cheats_window = {
  close = "Chiudi il menu dei trucchi",
  cheats = {
    money = "Aggiunge 10.000 al tuo conto in banca.",
    all_research = "Completa tutte le ricerche.",
    emergency = "Crea un'emergenza.",
    vip = "Crea un VIP.",
    earthquake = "Crea un terremoto.",
    epidemic = "Crea un paziente contagioso che potrebbe causare un'epidemia",
    toggle_infected = "Attiva o disattiva le icone infetti per le epidemie attive scoperte",
    create_patient = "Crea un paziente sul bordo della mappa.",
    end_month = "Salta alla fine del mese.",
    end_year = "Salta alla fine dell'anno.",
    lose_level = "Perdi il livello corrente.",
    win_level = "Vinci il livello corrente.",
    increase_prices = "Aumenta tutti i prezzi del 50% (max 200%)",
    decrease_prices = "Diminuisci tutti i prezzi del 50% (min 50%)",
    toggle_earthquake = "Attiva/Disattiva terremoti",
    reset_death_count = "Azzerare il conteggio dei decessi in ospedale",
    max_reputation = "Imposta la reputazione dell'ospedale al massimo",
    toggle_epidemic = "Attiva/Disattiva la possibilità di epidemie",
    show_infected = "Mostra/nascondi le icone infezione per l'epidemia attiva e scoperta",
  }
}

introduction_texts = {
  demo =
    "Benvenuto nell'ospedale demo!//" ..
    "Sfortunatamente la versione demo contiene solo questo livello. Ad ogni modo c'è abbastanza da fare per tenerti occupato per un bel po'! " ..
    "Incontrerai diverse malattie che richiederanno diverse cliniche per essere curate. Ogni tanto potrebbero presentarsi delle emergenze. " ..
    "E avrai bisogno di ricercare nuove strumentazioni tramite il centro ricerche. " ..
    "Il tuo obiettivo è di guadagnare $100,000, avere un ospedale che valga $70,000 e una reputazione di 700, oltre che curare almeno il 75% dei tuoi pazienti. " ..
    "Assicurati che la tua reputazione non scenda al di sotto di 300 e di non uccidere più del 40% dei tuoi pazienti, o perderai.//" ..
    "Buona fortuna!",
}

calls_dispatcher = {
  -- Dispatcher description message. Visible in Calls Dispatcher dialog
  summary = "%d chiamate; %d assegnate",
  staff = "%s - %s",
  watering = "Annaffiare @ %d,%d",
  repair = "Riparazione %s",
  close = "Chiudi",
}

tooltip.calls_dispatcher = {
  task = "Lista dei compiti - clicca il compito per aprire la finestra del membro del personale assegnato e scorrere alla posizione del compito",
  assigned = "Questo box è segnato se qualcuno è assegnato al compito corrispondente.",
  close = "Chiude la finestra del gestore chiamate",
}

update_window = {
  caption = "Aggiornamento disponibile!",
  new_version = "Nuova versione:",
  current_version = "Versione attuale:",
  download = "Vai alla pagina del download",
  ignore = "Salta e vai al menù principale",
}

tooltip.update_window = {
  download = "Vai alla pagina di download per trovare l'ultima versione di CorsixTH",
  ignore = "Ignora l'aggiornamento per ora. Questa notifica apparirà di nuovo al prossimo avvio di CorsixTH",
}

map_editor_window = {
  pages = {
    inside = "Interno",
    outside = "Esterno",
    foliage = "Fogliame",
    hedgerow = "Siepe",
    pond = "Laghetto",
    road = "Strada",
    north_wall = "Muro nord",
    west_wall = "Muro ovest",
    helipad = "Eliporto",
    delete_wall = "Cancella muri",
    parcel = "Pacco %d",
    set_parcel = "Imposta num pacco",
    set_parcel_tooltip = "Scegli un numero e premi Invio.",
    camera_1 = "Telecamera 1",
    camera_2 = "Telecamera 2",
    camera_3 = "Telecamera 3",
    camera_4 = "Telecamera 4",
    heliport_1 = "Eliporto 1",
    heliport_2 = "Eliporto 2",
    heliport_3 = "Eliporto 3",
    heliport_4 = "Eliporto 4",
    paste = "Incolla area",
  },
  checks = {
    spawn_points_and_path = "Avvertenza: i pazienti non possono raggiungere l'ospedale. Hanno bisogno di caselle 'strada' o caselle grigie 'esterne' sul bordo della mappa e di un percorso fino all'ingresso dell'ospedale.",
  },
}

tooltip = {
  hotkey_window = {
    button_accept = "Accetta e salva i tasti scorciatoia",
    button_cancel = "Cancella l'assegnazione e torna al menu opzioni",
    button_recallPosKeys = "Apri una finestra per impostare scorciatoie per salvare e richiamare posizioni della telecamera",
    caption_panels = "Open window to assign panel keys",
    button_back_02 = "Torna alla finestra principale delle scorciatoie. Cio' che hai cambiato in questa finestra può essere salvato li'",
    button_defaults = "Ripristina tutte le scorciatoie alle impostazioni predefinite del programma",
    button_gameSpeedKeys = "Apri la finestra per impostare i tasti che controllano la velocità del gioco",
  }
}

level_progress = {
  cured_enough_patients = "Hai curato abbastanza pazienti, ma devi migliorare ancora il tuo ospedale per vincere il livello.",
  hospital_value_enough = "Mantieni il valore del tuo ospedale al di sopra di %d e occupati dei tuoi altri problemi per vincere il livello.",
}

disease_discovered_patient_choice.need_to_employ = "Assumi un %s per poter gestire questa sitazione."

transactions.remove_room = "Costruzione: rimuovi stanza distrutta"

multiplayer.everyone_failed = "Nessuno è riuscito ad arrivare a duell'ultimo obiettivo. Quindi tutti possono continuare a giocare!"
multiplayer.players_failed = "I seguenti giocatori non sono riusciti a raggiungere l'ultimo obiettivo:"


--------------------------------  UNUSED  -----------------------------------
------------------- (kept for backwards compatibility) ----------------------

-- I added those lines because I didn't like 'em to show up in every diff dump!
original_credits[302] = ","
original_credits[303] = "Steve Fitton"
original_credits[304] = " "
original_credits[305] = " "
original_credits[306] = " "
original_credits[307] = ":Company Administration"
original_credits[308] = ","
original_credits[309] = "Audrey Adams"
original_credits[310] = "Annette Dabb"
original_credits[311] = "Emma Gibbs"
original_credits[312] = "Lucia Gobbo"
original_credits[313] = "Jo Goodwin"
original_credits[314] = "Sian Jones"
original_credits[315] = "Kathy McEntee"
original_credits[316] = "Louise Ratcliffe"
original_credits[317] = " "
original_credits[318] = " "
original_credits[319] = " "
original_credits[320] = ":Company Management"
original_credits[321] = ","
original_credits[322] = "Les Edgar"
original_credits[323] = "Peter Molyneux"
original_credits[324] = "David Byrne"
original_credits[325] = " "
original_credits[326] = " "
original_credits[327] = ":Tutti alla Bullfrog Productions"
original_credits[328] = " "
original_credits[329] = " "
original_credits[330] = " "
original_credits[331] = ":Un Ringraziamento Speciale A"
original_credits[332] = ","
original_credits[333] = "Tutti al Frimley Park Hospital"
original_credits[334] = " "
original_credits[335] = ":Specialmente"
original_credits[336] = ","
original_credits[337] = "Beverley Cannell"
original_credits[338] = "Doug Carlisle"
original_credits[339] = " "
original_credits[340] = " "
original_credits[341] = " "
original_credits[342] = ":Keep On Thinking"
original_credits[343] = " "
original_credits[344] = " "
original_credits[345] = " "
original_credits[346] = " "
original_credits[347] = " "
original_credits[348] = " "
original_credits[349] = " "
original_credits[350] = " "
original_credits[351] = " "
original_credits[352] = " "
original_credits[353] = " "
original_credits[354] = " "
original_credits[355] = " "
original_credits[356] = " "
original_credits[357] = " "
original_credits[358] = " "
original_credits[359] = " "
original_credits[360] = " "
original_credits[361] = "."

-------------------------------------------------------------------------------
--   Multiplayer (network play): the room, game options, auctions, bots and the rest
--   of the multiplayer windows. Translated from english.lua; the keys
--   missing here show in English.
-------------------------------------------------------------------------------
hotkey_window.ingame_mp_chat = "Chat multigiocatore"
hotkey_window.ingame_mp_next_hospital = "Ospedale successivo (MG)"
hotkey_window.ingame_mp_own_hospital = "Il tuo ospedale (MG)"
main_menu.multiplayer = "Multigiocatore"
map_editor_window.pages.camera_n = "Telecamera %d"
map_editor_window.pages.heliport_n = "Eliporto %d"
map_editor_window.pages.player = "Giocatore %d"
menu.map_size = "DIMENSIONE MAPPA"
menu_map_size.size = "  NUOVA MAPPA %d x %d  "
menu_player_count.players_5 = "  5 GIOCATORI  "
menu_player_count.players_6 = "  6 GIOCATORI  "
menu_player_count.players_7 = "  7 GIOCATORI  "
menu_player_count.players_8 = "  8 GIOCATORI  "
multiplayer_window.add_assistant_short = "+ Aggiungi assistente"
multiplayer_window.add_bot = "in attesa... (clic: aggiungi un bot)"
multiplayer_window.ask_amount = "Importo: $%d"
multiplayer_window.ask_asked = "Richiesta inviata. In attesa della risposta."
multiplayer_window.ask_balance_line = "Il suo saldo: $%d."
multiplayer_window.ask_button = "Chiedi"
multiplayer_window.ask_caption = "Chiedi soldi a %s"
multiplayer_window.ask_decline = "Rifiuta"
multiplayer_window.ask_declined_note = "%s ha rifiutato di mandarti $%d."
multiplayer_window.ask_line = "%s ti chiede $%d."
multiplayer_window.ask_money = "Chiedi a un giocatore"
multiplayer_window.ask_no_money_asker_note = "%s non ha potuto pagarti."
multiplayer_window.ask_no_money_note = "Non puoi pagare $%d."
multiplayer_window.ask_pay = "Paga $%d"
multiplayer_window.ask_sent_note = "Hai chiesto $%d a %s. In attesa della risposta."
multiplayer_window.ask_staff_caption = "Richiesta da %s"
multiplayer_window.ask_staff_line = "%s ti chiede questo membro del personale:"
multiplayer_window.ask_staff_for_line = "Per %s, stanza %s:"
multiplayer_window.ask_staff_send = "Manda"
multiplayer_window.ask_staff_keep = "Tieni"
multiplayer_window.ask_staff_sent_note = "Hai chiesto a %s: %s. In attesa della risposta."
multiplayer_window.ask_staff_declined_note = "%s tiene %s."
multiplayer_window.ask_staff_button = "Chiedi"
multiplayer_window.ask_staff_price_banner = "TI PAGANO: $%d, solo se lo mandi"
multiplayer_window.ask_staff_confirm_free = "Chiedere a %s di mandarti %s, gratis?"
multiplayer_window.ask_staff_confirm_price = "Chiedere a %s di mandarti %s per $%d? Paghi solo se lo manda."
multiplayer_window.assistant_named = "%s (assistente di %s)"
multiplayer_window.assistant_starting = "avvio..."
multiplayer_window.assistant_no = "no"
multiplayer_window.assistant_yes = "sì"
multiplayer_window.assistants_caption = "Assistente"
multiplayer_window.auction_back = "Torna all'asta"
multiplayer_window.auction_bid = "Offri $%d"
multiplayer_window.auction_borrow_tooltip = "Prendi in prestito $5,000 dalla banca"
multiplayer_window.auction_close = "Chiudi"
multiplayer_window.auction_dropped = "Ti sei ritirato."
multiplayer_window.auction_going_once = "Uno..."
multiplayer_window.auction_going_twice = "Due..."
multiplayer_window.auction_leader = "Offerta più alta: $%d, %s"
multiplayer_window.auction_leading = "Sei in testa. Aspetta gli altri."
multiplayer_window.auction_loan = "$%d, prestito $%d"
multiplayer_window.auction_loan_note = "La banca ti ha prestato $%d per pagare il lotto %d."
multiplayer_window.auction_loan_tooltip = "Il tuo saldo e il tuo prestito in banca"
multiplayer_window.auction_no_money = "Non puoi permetterti la prossima offerta."
multiplayer_window.auction_no_money_loan = "Non puoi permetterti la prossima offerta: chiedi un prestito con + qui sotto."
multiplayer_window.auction_not_paid = "Il lotto %d non è stato venduto: %s non ha potuto pagare l'offerta di $%d."
multiplayer_window.auction_not_sold = "Il lotto %d non è stato venduto."
multiplayer_window.auction_out = "fuori"
multiplayer_window.auction_pass = "Ritirati"
multiplayer_window.auction_paused = "Il gioco resta fermo durante l'asta."
multiplayer_window.auction_price = "Prezzo $%d, ogni offerta $%d in più"
multiplayer_window.auction_repay_tooltip = "Restituisci $5,000 del prestito"
multiplayer_window.auction_sold = "Lotto %d venduto a %s per $%d."
multiplayer_window.auction_started = "%s vuole il lotto %d. Anche altri giocatori potrebbero volerlo: va all'asta."
multiplayer_window.auction_title = "Asta di terreni: lotto %d"
multiplayer_window.auction_wants = "%s vuole comprare il lotto evidenziato."
multiplayer_window.auction_bid_more = "Ogni offerta aggiunge $%d."
multiplayer_window.auction_winning = "Miglior offerente"
multiplayer_window.auction_wait = "Asta in corso, attendi..."
multiplayer_window.auction_watching = "Il tuo terreno non confina con questo lotto."
multiplayer_window.auctions_all = "Tutti"
multiplayer_window.auctions_caption = "Aste di terreni"
multiplayer_window.auctions_near = "Contesi"
multiplayer_window.auctions_none = "No"
multiplayer_window.back = "Indietro"
multiplayer_window.back_to_lobby = "Torna alla lobby"
multiplayer_window.bot_named = "%s (%s)"
multiplayer_window.bot_remove = "   clic: rimuovi"
multiplayer_window.bot_kind_easy = "bot facile"
multiplayer_window.bot_kind_normal = "bot normale"
multiplayer_window.bot_kind_hard = "bot difficile"
multiplayer_window.bot_menu_easy = "Facile"
multiplayer_window.bot_menu_normal = "Normale"
multiplayer_window.bot_menu_hard = "Difficile"
multiplayer_window.bot_starting = "un bot si sta avviando..."
multiplayer_window.caption = "Multigiocatore"
multiplayer_window.cert_changed_help = "Il certificato di %s non è quello che questo gioco ricordava dall'ultima volta. O il server è stato configurato di nuovo, o qualcuno si è messo tra te e il server. Il gioco non si è connesso. Se sai che il server ha un nuovo certificato, cancella la sua riga da %s e connettiti di nuovo."
multiplayer_window.chat_private_in = "%s (a te): %s"
multiplayer_window.chat_private_out = "A %s: %s"
multiplayer_window.chat_team_in = "%s (alla squadra): %s"
multiplayer_window.chat_team_out = "Alla squadra: %s"
multiplayer_window.chat_to = "A %s:"
multiplayer_window.chat_to_all = "A tutti:"
multiplayer_window.chat_to_team = "Alla squadra:"
multiplayer_window.chat_to_allies = "Agli alleati:"
multiplayer_window.chat_allies_in = "%s (agli alleati): %s"
multiplayer_window.chat_allies_out = "Agli alleati: %s"
multiplayer_window.choose_level_first = "Prima scegli un livello o una partita salvata."
multiplayer_window.clear_destroyed_room = "Sgomberare la stanza distrutta per $%d? Lo spazio sarà poi libero per altro."
multiplayer_window.colour_names[1] = "Giallo"
multiplayer_window.colour_names[2] = "Rosso"
multiplayer_window.colour_names[3] = "Viola"
multiplayer_window.colour_names[4] = "Bianco"
multiplayer_window.colour_names[5] = "Verde"
multiplayer_window.colour_names[6] = "Blu"
multiplayer_window.colour_names[7] = "Turchese"
multiplayer_window.colour_names[8] = "Nero"
multiplayer_window.connect = "Connetti"
multiplayer_window.connecting = "Connessione a %s..."
multiplayer_window.continue_save = "Continua: %s"
multiplayer_window.continuing = "salvataggio %s"
multiplayer_window.create = "Crea"
multiplayer_window.data_mismatch_help = "I file di Theme Hospital di questo server sono di un'altra edizione del gioco rispetto ai tuoi (i livelli e le mappe multigiocatore sono diversi), e le partite con entrambi non resterebbero uguali. Indica a CorsixTH la stessa edizione del server (Opzioni, Opzioni cartelle, posizione di Theme Hospital), per esempio la versione GOG, e connettiti di nuovo."
multiplayer_window.demo_not_supported = "Stai usando la demo di Theme Hospital. Questo server avvia ogni partita dalla propria copia del gioco completo, che la demo non può aprire. Per giocare online, indica a OpenTH il gioco completo (GOG, Steam, l'app EA o il CD originale) in Opzioni, Opzioni cartelle, posizione di Theme Hospital, e connettiti di nuovo."
multiplayer_window.disconnect = "Disconnetti"
multiplayer_window.download = "Scarica %s da GitHub"
multiplayer_window.emergency_refused = "Rifiutare l'emergenza è costato all'ospedale %d di reputazione."
multiplayer_window.encrypted = "Connessione cifrata (TLS)"
multiplayer_window.every_plot_auctioned = "tutti i lotti all'asta"
multiplayer_window.game_options = "Opzioni di gioco"
multiplayer_window.get_version = "Scarica la versione del gioco del server (%s)"
multiplayer_window.goal_limit = "limite:"
multiplayer_window.goal_other.balance = "%s: saldo (%s $%d), ora $%d"
multiplayer_window.goal_other.num_cured = "%s: pazienti curati (%s %d), finora %d"
multiplayer_window.goal_other.percentage_cured = "%s: pazienti curati (%s %d%%), ora %d%%"
multiplayer_window.goal_other.percentage_killed = "%s: pazienti morti (%s %d%%), ora %d%%"
multiplayer_window.goal_other.reputation = "%s: reputazione (%s %d), ora %d"
multiplayer_window.goal_other.value = "%s: valore dell'ospedale (%s $%d), ora $%d"
multiplayer_window.goal_target = "obiettivo:"
multiplayer_window.goals_done = "raggiunto"
multiplayer_window.goals_failed_other = "%s ha fallito gli obiettivi di questo livello. Aiutalo a riprendersi entro la fine del prossimo anno (soldi o personale), o perde tutta la squadra."
multiplayer_window.goals_failed_team = "Il tuo ospedale ha fallito gli obiettivi di questo livello. Riprenditi entro la fine del prossimo anno, o perde tutta la squadra. Gli altri giocatori possono mandarti soldi o personale."
multiplayer_window.goals_failing = "in difficoltà"
multiplayer_window.goals_open = "-"
multiplayer_window.goals_reached_loan = "Il tuo ospedale rispetta tutti gli obiettivi di questo livello ma deve ancora $%d alla banca. Salda il prestito (clicca sui tuoi soldi in basso) e conteranno come raggiunti."
multiplayer_window.goals_reached_other = "%s ha raggiunto gli obiettivi di questo livello. Manca ancora: %s."
multiplayer_window.goals_reached_team = "Il tuo ospedale ha raggiunto gli obiettivi di questo livello! Manca ancora: %s."
multiplayer_window.goals_recovered = "%s non fallisce più gli obiettivi di questo livello."
multiplayer_window.helpers_off = "I bot alleati costruiscono: no"
multiplayer_window.helpers_on = "I bot alleati costruiscono: sì"
multiplayer_window.hold_left = "Il gioco riprende al massimo tra %s."
multiplayer_window.hold_win = "In attesa che %s risponda al fax..."
multiplayer_window.hold_ready = "Pronti: %s"
multiplayer_window.hold_reading = "Leggono ancora: %s"
multiplayer_window.hold_press_x = "Fai clic sulla X quando sei pronto."
multiplayer_window.hold_read_on = "Sei pronto. Puoi continuare a leggere."
multiplayer_window.ask_research_line = "%s vorrebbe comprare da te questa ricerca:"
multiplayer_window.ask_research_free_line = "%s ti chiede di condividere questa ricerca, gratis:"
multiplayer_window.ask_research_price_line = "TI PAGANO: $%d, appena accetti."
multiplayer_window.ask_research_sell = "VENDO questa ricerca per $%d"
multiplayer_window.ask_research_share = "CONDIVIDO questa ricerca"
multiplayer_window.ask_research_keep = "TENGO questa ricerca"
multiplayer_window.ask_research_sent_note = "Hai chiesto una ricerca a %s. In attesa della risposta."
multiplayer_window.ask_research_declined_note = "%s tiene la sua ricerca."
multiplayer_window.menu_chat_history = "  CRONOLOGIA CHAT  "
multiplayer_window.chat_history_caption = "Cronologia chat"
multiplayer_window.chat_history_all = "Tutti i messaggi"
multiplayer_window.chat_history_players = "Solo giocatori"
multiplayer_window.chat_history_empty = "Nessuno ha ancora scritto niente."
menu_options_minimap = {
  show = "  MOSTRA  ",
  bottom_left = "  IN BASSO A SINISTRA  ",
  top_left = "  IN ALTO A SINISTRA  ",
  top_right = "  IN ALTO A DESTRA  ",
  bottom_right = "  IN BASSO A DESTRA  ",
}
multiplayer_window.is_ready = "pronto"
multiplayer_window.join = "Entra"
multiplayer_window.keep_playing = "Continua a giocare"
multiplayer_window.kick_player = "Rimuovi %s dalla stanza"
multiplayer_window.move_to_hospital = "Passa all'ospedale %d (scambio con %s)"
tooltip.multiplayer_window.move_hospital = "Clic destro: passa a un ospedale giocato da un bot"
multiplayer_window.kicked = "%s, il proprietario della stanza, ti ha rimosso dalla stanza."
multiplayer_window.leave = "Esci dalla stanza"
multiplayer_window.level = "Livello %d"
multiplayer_window.level7_breakthrough = "Svolta medica: %s ha scoperto per primo: %s, e guadagna $%d."
multiplayer_window.level7_breakthrough_bonus = "Bonus svolta"
multiplayer_window.level7_job_fair = "La fiera del lavoro è aperta: questo mese ci sono specialisti nella lista di assunzione."
multiplayer_window.level7_job_fair_soon = "Il mese prossimo apre una fiera del lavoro: chirurghi, psichiatri, ricercatori e consulenti saranno nella lista di assunzione. Chi prima arriva, meglio alloggia."
multiplayer_window.level7_quarter = "Classifica del Ministero della Salute: %s ha curato più pazienti questo trimestre (%d) e guadagna reputazione."
multiplayer_window.level7_race_bonus = "Bonus emergenza gara"
multiplayer_window.level7_race_emergency = "Un'emergenza di gara: ora ogni ospedale riceve la stessa emergenza. Il primo a salvare tutti i pazienti guadagna $%d e reputazione."
multiplayer_window.level7_race_won = "%s ha salvato per primo tutti i pazienti dell'emergenza di gara e guadagna $%d."
multiplayer_window.level7_rat_bounty = "Taglia sui ratti"
multiplayer_window.level7_trick_of_month = "Colpo del mese: %s costa metà prezzo fino alla fine del mese."
multiplayer_window.level7_truce_over = "La tregua è finita: da ora si possono comprare i colpi bassi (MULTIGIOCATORE > COLPI BASSI)."
multiplayer_window.level_chosen = "Livello %d: %s, fino a %d giocatori"
multiplayer_window.level_intro_6 = "Emergenza! Gli ospedali di questa città accolgono ogni emergenza che l'elicottero riesce a portare. Per il primo anno ne arrivano quattro al mese, a turno in ognuno dei tuoi ospedali: casi di gonfiore e psichiatria da febbraio (e alcuni per la farmacia), casi di sala operatoria da maggio, lingua lunga e fratture da giugno. A maggio ogni ospedale riceve pazienti con la lingua lunga, quindi ricerca presto la Clinica della lingua. Rifiutare un'emergenza costa reputazione, ma i pazienti persi a causa loro vengono perdonati più del solito, e puoi mandare i pazienti d'emergenza all'ospedale di un amico che sa curarli. Finché durano le emergenze entrano meno pazienti; dal secondo anno ne arrivano di più, e ogni due o tre mesi le epidemie attraversano tutti gli ospedali. Anche ai ratti qui piace. Assumi consulenti finché puoi: dal nono mese cercano lavoro solo medici junior. Per vincere, ogni ospedale deve avere una reputazione di 550, $60,000 in banca, 150 pazienti curati, un tasso di guarigione del 40 per cento e il valore dell'ospedale indicato nel Rapporto sui progressi."
multiplayer_window.level_intro_7 = "Senza pietà. Ogni ospedale di questa città vuole essere il migliore, e nessuno gioca pulito. C'è una tregua fino a marzo; poi i colpi bassi si aprono mese dopo mese: prima attacchi di ratti, campagne diffamatorie e caldaie rotte, poi tuttofare malvagi, epidemie e spionaggio da giugno, emergenze forzate e cacciatori di teste da settembre, e il livello più forte di ogni colpo dal secondo anno. Ogni mese un colpo si vende a metà prezzo, l'ospedale più indietro paga metà per tutti, e chi è in testa paga una volta e mezza. Da conquistare: le fiere del lavoro di aprile, ottobre, del prossimo aprile e del prossimo ottobre portano chirurghi, psichiatri, ricercatori e consulenti nella lista di assunzione, chi prima arriva meglio alloggia. In agosto, febbraio e nell'agosto dopo, ogni ospedale riceve la stessa emergenza nello stesso momento, e il primo a salvare tutti i pazienti guadagna $10,000 e reputazione. Anche il primo a scoprire i raggi X, lo scanner o la macchina del sangue guadagna $10,000 (i progetti rubati non contano), e ogni trimestre l'ospedale che ha curato più pazienti guadagna reputazione. I ratti mandati da un rivale rendono $100 l'uno quando vengono abbattuti. Qui i macchinari si usurano più in fretta, e quattro terremoti scuoteranno la città, ognuno più forte del precedente. Per vincere, un ospedale deve avere una reputazione di 650, $150,000 in banca, 300 pazienti curati, un tasso di guarigione del 55 per cento e il valore dell'ospedale indicato nel Rapporto sui progressi. Con quattro giocatori la città è la mappa di Matroftt."
multiplayer_window.level_intro_8 = "Team Town, la mappa di Matroftt, è fatta per due contro due: i quattro ospedali stanno a coppie in centro, i compagni di squadra fianco a fianco, con molto terreno in vendita su ogni lato. Metti gli amici nella stessa squadra e sfida l'altra coppia. Per vincere, ogni ospedale deve avere una reputazione di 650, $100,000 in banca, 200 pazienti curati, un tasso di guarigione del 50 per cento e il valore dell'ospedale indicato nel Rapporto sui progressi. Con due o tre giocatori si gioca sulla mappa di un'altra città."
multiplayer_window.level_intro_9 = "Crocevia, la mappa di Matroftt, ha posto per otto: la città è divisa in tre file da tre, con otto ospedali già murati intorno a quattro piccoli lotti in vendita nel mezzo, dove i sentieri si incrociano. I quattro ospedali d'angolo sono un po' più grandi. Con quattro giocatori o meno vengono occupati solo gli angoli e anche gli altri ospedali sono in vendita. I pazienti arrivano da ogni lato della città. Per vincere, ogni ospedale deve avere una reputazione di 650, $150.000 in banca, 300 pazienti curati, un tasso di guarigione del 55 per cento e il valore dell'ospedale indicato nel Rapporto sui progressi."
multiplayer_window.level_intro_everest = "Monte Everest. Sei quartieri sorgono ai piedi della montagna più alta del mondo, tre a nord della vecchia piazza e tre a sud, tutti disposti allo stesso modo. Ogni giocatore parte con un ospedale in un quartiere; i cinque edifici più piccoli intorno sono in vendita, come anche quattro grandi edifici accanto alla piazza e le quattro case sulla piazza, quindi preparati a fare offerte contro i vicini alle aste per il terreno. La montagna è inquieta: nei primi quattro anni un terremoto scuote la valle ogni quattro mesi, un po' più forte ogni anno, quindi tieni occupati i tuoi tuttofare. Ogni terremoto provoca valanghe sui pendii: per dieci giorni dopo la scossa principale scendono in ogni ospedale scalatori feriti, di più dopo un terremoto più forte, quindi fai spazio nelle sale d'attesa. Finiti i terremoti, la stagione delle scalate porta circa cento pazienti in più ogni aprile e ottobre. Assumi consulenti finché puoi. L'Università di Medicina della valle non durerà il primo anno, e dal secondo anno alla fine del terzo cercano lavoro solo medici junior; una sala di formazione fa la differenza. Le stanze e la ricerca arrivano fino al livello 9 della campagna: tutto tranne il riparatore di DNA e la vasca della gelatina. Per vincere, ogni ospedale deve avere una reputazione di 800, $400.000 in banca, 1000 pazienti curati, un tasso di guarigione del 60 per cento e il valore dell'ospedale indicato nel Rapporto sui progressi. Con due-quattro giocatori vengono occupati i quartieri d'angolo e anche gli altri ospedali iniziali sono in vendita."
multiplayer_window.level_intro_specialists = "Specialists è una partita per tre ospedali che lavorano insieme, uno accanto all'altro nella stessa via. Ogni ospedale ha un ruolo. Mente assume psichiatri, Corpo assume chirurghi e Laboratorio assume ricercatori; i medici senza specializzazione e tutto il resto del personale sono per tutti. Le stanze che richiedono ricerca sono divise tra i ruoli, quindi ogni ospedale ricerca solo le sue e riceve le altre dai compagni di squadra. Scambiatevi ricerche e specialisti, e mandatevi i pazienti che non potete curare. Migliorare ciò che avete già è sempre permesso. Da ovest a est gli ospedali sono Mente, Corpo e Laboratorio, nell'ordine dei colori dei giocatori; ognuno scopre il proprio ruolo il primo giorno. La partita richiede tutti e tre gli ospedali in cooperativa: riempite i posti vuoti con i bot. Vincete insieme quando tutti e tre gli ospedali hanno una reputazione di 700, $200.000 in banca, 300 pazienti curati, un tasso di guarigione del 55 per cento e il valore dell'ospedale indicato nel Rapporto sui progressi."
multiplayer_window.specialists_role_mind = "Mente (psichiatri)"
multiplayer_window.specialists_role_body = "Corpo (chirurghi)"
multiplayer_window.specialists_role_lab = "Laboratorio (ricercatori)"
multiplayer_window.specialists_your_role = "Il tuo ospedale ha il ruolo %s nella tua squadra. Solo tu puoi ricercare queste stanze: %s. Non puoi assumere gli altri specialisti: chiedili ai tuoi compagni di squadra e manda loro ciò che gli serve."
multiplayer_window.specialists_team = "La tua squadra: %s. Scambia ricerche e personale con loro e manda loro i pazienti che non puoi curare."
multiplayer_window.specialists_not_yours = "Solo l'ospedale della tua squadra con il ruolo %s può ricercarlo. Chiedilo al tuo compagno di squadra."
multiplayer_window.triage_need_players = "Servono 3-5 ospedali in cooperativa: aggiungete bot"
multiplayer_window.level_intro_triage = "Triage è una partita per tre, quattro o cinque ospedali che lavorano insieme in un unico complesso. L'ospedale anteriore, sulla strada principale, riceve ogni nuovo paziente. Costruisce gli ambulatori e le stanze di diagnosi, assume medici senza specializzazione e non cura nessuno: appena un paziente ha la diagnosi, va da solo a un ospedale posteriore che ha la stanza per la sua cura. Gli ospedali posteriori stanno su due lati: quelli della psichiatria a ovest, quelli della chirurgia a est. I pazienti curati e il tasso di guarigione contano per tutta la squadra: 150 pazienti curati per ogni ospedale e un tasso di guarigione del 55 per cento. Ogni ospedale ha anche bisogno di una reputazione di 700, di $150.000 in banca e del valore dell'ospedale indicato nel Rapporto sui progressi. L'ospedale anteriore non cura nessuno, quindi la sua reputazione non sale da sola: gli altri possono dargliene un po' della loro. I terremoti colpiscono ad aprile, agosto e dicembre, verso il 13: ognuno manda in una volta da 70 a 80 feriti all'ospedale anteriore, e una piccola scossa lo annuncia 12 giorni prima. Ogni terremoto porta il 5 per cento di feriti in più del precedente."
multiplayer_window.triage_you_front = "Sei l'ospedale anteriore: ogni nuovo paziente viene da te. Costruisci ambulatori e stanze di diagnosi, e nessuna stanza di cura, e assumi medici senza specializzazione: una volta diagnosticato, ogni paziente va da solo all'ospedale che lo cura."
multiplayer_window.triage_you_back = "Sei un ospedale posteriore. I pazienti arrivano da te già diagnosticati, dall'ospedale anteriore. Curi in queste stanze: %s. Costruiscile, insieme alla sala del personale e ai bagni."
multiplayer_window.triage_your_twin = "%s cura le stesse malattie che curi tu: ogni paziente va da quello di voi due che ha la stanza e meno pazienti."
multiplayer_window.triage_quake = "Un terremoto! %d feriti stanno arrivando all'ospedale anteriore, %s."
multiplayer_window.triage_going = "Diretto a %s"
multiplayer_window.triage_not_yours = "Il tuo ospedale non costruisce le stanze a cui serve questo: le costruisce un altro ospedale della tua squadra."
multiplayer_window.level_everest_season = "E cominciata la stagione delle scalate! Questo mese circa %d alpinisti scendono dalla montagna verso ogni ospedale, oltre ai soliti pazienti."
multiplayer_window.level_everest_avalanche = "Il terremoto ha provocato valanghe sulla montagna! Nei prossimi dieci giorni circa %d scalatori feriti scenderanno in ogni ospedale, oltre ai soliti pazienti."
multiplayer_window.level_everest_university_warning = "Notizie terribili: l'Università di Medicina della valle è crollata. Per molto tempo non si laureerà nessun medico, e dall'anno nuovo in ogni ospedale cercheranno lavoro solo medici junior. Assumi subito i consulenti e gli specialisti che ti servono e costruisci una sala di formazione."
multiplayer_window.level_everest_juniors_only = "Non ci sono più medici formati da assumere: finché non apre una nuova Università di Medicina, cercano lavoro solo medici junior. Formali nella tua sala di formazione."
multiplayer_window.level_everest_doctors_back = "La nuova Università di Medicina ha aperto le sue porte. Medici formati e consulenti cercano di nuovo lavoro."
multiplayer_window.level_rats_notice = "Ratti! Uno sciame è entrato nell'ospedale. Cliccaci sopra per abbatterli prima che si riproducano nella spazzatura."
multiplayer_window.level_slack_tongue_warning = "Arrivano notizie di lingue lunghe in tutta la città. A maggio ogni ospedale riceverà emergenze di lingua lunga: ricerca la Clinica della lingua prima di allora."
multiplayer_window.level_won_end = "Hai vinto il livello. Ben fatto!"
multiplayer_window.levels_caption = "Livelli"
multiplayer_window.levels_choose = "Scegli il livello %d"
multiplayer_window.levels_events = "EVENTI %s"
multiplayer_window.levels_from_campaign = "Stanze, malattie e ricerca come in %s (livello %d della campagna)."
multiplayer_window.levels_goal_balance = "$%s in banca"
multiplayer_window.levels_goal_cure_rate = "Guarigione %d%%"
multiplayer_window.levels_goal_cured = "%d curati"
multiplayer_window.levels_goal_reputation = "Reputazione %d"
multiplayer_window.levels_goal_value = "Valore +$%s"
multiplayer_window.levels_goals = "Per vincere:"
multiplayer_window.levels_legend = "A colori: lotti iniziali. Grigio: in vendita."
multiplayer_window.levels_map_by = "Mappa di %s"
multiplayer_window.levels_map_players = "Mappa per %d giocatori"
multiplayer_window.levels_money = "Soldi: $%s"
multiplayer_window.levels_no_map = "Questa mappa non è nei tuoi dati di Theme Hospital."
multiplayer_window.levels_several = "Più ospedali"
multiplayer_window.levels_shared = "Un ospedale condiviso"
multiplayer_window.levels_shared_note = "Livello %d della campagna: un ospedale che costruiscono tutti insieme, con gli obiettivi della campagna."
multiplayer_window.load_caption = "Carica una partita multigiocatore"
multiplayer_window.load_game = "Carica partita MG"
multiplayer_window.loading = "CARICAMENTO..."
multiplayer_window.locked = "  (password)"
multiplayer_window.looking_at = "Vista su %s"
multiplayer_window.measuring = "Misurazione della connessione..."
multiplayer_window.megabytes = "%s MB"
multiplayer_window.menu_caption = "  MULTIGIOCATORE  "
multiplayer_window.menu_chat = "  INVIA UN MESSAGGIO (%1%)  "
multiplayer_window.menu_colours = "  COLORI DEI GIOCATORI  "
multiplayer_window.menu_colours_all = "  PERSONE DI TUTTI  "
multiplayer_window.menu_colours_off = "  NO  "
multiplayer_window.menu_bot_chat = "  CHAT DEI BOT  "
multiplayer_window.menu_bot_chat_all = "  TUTTO  "
multiplayer_window.menu_bot_chat_auto = "  SENZA CHIACCHIERE DA 3 BOT IN SU  "
multiplayer_window.menu_bot_chat_useful = "  SENZA CHIACCHIERE  "
multiplayer_window.menu_bot_chat_off = "  NO  "
multiplayer_window.menu_assistant = "  ASSISTENTE  "
multiplayer_window.menu_assistant_build = "  COSTRUISCE REPARTI  "
multiplayer_window.menu_assistant_corridor = "  ARREDA I CORRIDOI  "
multiplayer_window.menu_assistant_hire = "  ASSUME PERSONALE (OLTRE 75%)  "
multiplayer_window.menu_assistant_replace = "  SOSTITUISCE IL PERSONALE CON UNO MIGLIORE  "
multiplayer_window.menu_assistant_faxes = "  RISPONDE AI FAX  "
multiplayer_window.menu_assistant_loan = "  RIMBORSA IL PRESTITO  "
multiplayer_window.menu_assistant_auctions = "  FA OFFERTE ALLE ASTE  "
multiplayer_window.menu_assistant_plots = "  COMPRA LOTTI  "
multiplayer_window.menu_assistant_research = "  IMPOSTA LE PRIORITÀ DI RICERCA  "
multiplayer_window.menu_assistant_heating = "  REGOLA IL RISCALDAMENTO  "
multiplayer_window.assistant_no_building = "Le opzioni di questa partita dicono che i bot non costruiscono nell'ospedale di un giocatore."
multiplayer_window.new_game_caption = "Inizia una nuova partita"
multiplayer_window.plot_give_sold_line = "Venduti con il lotto: stanze %d, oggetti %d."
multiplayer_window.plot_offer_rooms_line = "Le sue stanze e i suoi oggetti vengono venduti prima: ricevi il lotto vuoto."
multiplayer_window.plot_handover_closing_note = "Lotto %d: le sue stanze chiudono. Il lotto cambia proprietario quando tutti ne sono usciti."
multiplayer_window.plot_handover_sold_note = "Lotto %d: %d stanze e %d oggetti venduti per $%d."
multiplayer_window.menu_colours_others = "  PERSONE DEGLI ALTRI  "
multiplayer_window.menu_players = "  GIOCATORI  "
multiplayer_window.menu_research = "  CONDIVIDI RICERCA  "
multiplayer_window.menu_team_staff = "  PERSONALE DEI COMPAGNI  "
multiplayer_window.menu_sabotage = "  COLPI BASSI  "
multiplayer_window.menu_trade = "  SCAMBIA CON ALTRI GIOCATORI  "
multiplayer_window.mode_competitive = "Gara: ognuno per sé"
multiplayer_window.mode_coop = "Coop: si vince tutti insieme"
multiplayer_window.mode_mixed = "Gara di squadre"
multiplayer_window.mode_shared = "Un ospedale condiviso"
multiplayer_window.mode_teams = "Gara di due squadre"
multiplayer_window.mode_teamshared = "Gara di ospedali di squadra"
multiplayer_window.money_received = "Soldi da %s"
multiplayer_window.money_received_note = "%s ti ha mandato $%d."
multiplayer_window.money_sent = "Soldi mandati a %s"
multiplayer_window.mp_level = "%s (con più ospedali: livello %d)"
multiplayer_window.name = "Il tuo nome"
multiplayer_window.new_room = "Nuova stanza"
multiplayer_window.no_auctions = "nessuna asta"
multiplayer_window.no_helper_building = "i bot non costruiscono"
multiplayer_window.no_rooms = "Ancora nessuna stanza. Creane una qui sotto."
multiplayer_window.no_sharing = "nessuna condivisione"
multiplayer_window.no_socket = "Questa versione non ha il supporto di rete (manca LuaSocket)."
multiplayer_window.no_tricks = "nessun colpo basso"
multiplayer_window.not_encrypted = "Non cifrata"
multiplayer_window.not_encrypted_build = "Non cifrata: questo gioco non ha LuaSec"
multiplayer_window.not_encrypted_server = "Non cifrata: questo server non ha un certificato"
multiplayer_window.not_ready = "non pronto"
multiplayer_window.offer_ability = "Abilità: %d%%"
multiplayer_window.offer_accept = "Accetta"
multiplayer_window.offer_accept_pay = "Paga $%d"
multiplayer_window.offer_accept_price = "Accetta e paga $%d"
multiplayer_window.offer_accepted_note = "%s ha accettato: %s."
multiplayer_window.offer_accepted_price_note = "%s ha accettato: %s, per $%d."
multiplayer_window.offer_caption = "Offerta da %s"
multiplayer_window.offer_decline = "Rifiuta"
multiplayer_window.offer_declined_note = "%s ha rifiutato: %s."
multiplayer_window.offer_free_banner = "GRATIS: nessun costo per questo membro del personale"
multiplayer_window.offer_gone_note = "%s non è più disponibile."
multiplayer_window.offer_happy = "Felicità: %d%%"
multiplayer_window.offer_health = "Salute: %d%%"
multiplayer_window.offer_illness = "Malattia: %s"
multiplayer_window.offer_job = "Lavoro: %s"
multiplayer_window.offer_later = "Dopo"
multiplayer_window.offer_no_money_note = "Non puoi permetterti i $%d richiesti per %s."
multiplayer_window.offer_no_money_sender_note = "%s non ha potuto permettersi il prezzo per %s."
multiplayer_window.offer_no_skills = "Abilità speciali: nessuna"
multiplayer_window.offer_not_diagnosed = "Non ancora diagnosticato (%d%% fatto)"
multiplayer_window.offer_patient_known = "un paziente con %s"
multiplayer_window.offer_patient_line = "%s ti manda un paziente:"
multiplayer_window.offer_patient_unknown = "un paziente non diagnosticato"
multiplayer_window.offer_price_banner = "PREZZO: $%d, pagato solo se accetti"
multiplayer_window.offer_price_line = "PREZZO: $%d. Lo chiedono per questo membro del personale."
multiplayer_window.offer_raise = "Chiede un aumento"
multiplayer_window.offer_sent_note = "%s è stato offerto a %s. In attesa della risposta."
multiplayer_window.offer_sent_price_note = "%s è stato offerto a %s per $%d. In attesa della risposta."
multiplayer_window.offer_show = "Mostra"
multiplayer_window.offer_skills = "Abilità speciali: %s"
multiplayer_window.offer_staff_line = "%s ti offre un membro del personale:"
multiplayer_window.offer_tired = "Stanchezza: %d%%"
multiplayer_window.offer_wage = "Stipendio: $%d al mese"
multiplayer_window.options_close = "Chiudi"
multiplayer_window.options_host_only = "Solo l'host le cambia."
multiplayer_window.options_off_line = "Opzioni: %s"
multiplayer_window.other_build = "  (altra versione del gioco)"
multiplayer_window.owner_mark = " (host)"
multiplayer_window.password = "Password"
multiplayer_window.password_clear = "Non cifrata: la password viaggia in chiaro. Premi di nuovo per inviare."
multiplayer_window.patient_arrived_note = "E arrivato un paziente mandato da %s."
multiplayer_window.patient_on_the_way = "Mandato a %s"
multiplayer_window.places[1] = "1º"
multiplayer_window.places[2] = "2º"
multiplayer_window.places[3] = "3º"
multiplayer_window.places[4] = "4º"
multiplayer_window.places[5] = "5º"
multiplayer_window.places[6] = "6º"
multiplayer_window.places[7] = "7º"
multiplayer_window.places[8] = "8º"
multiplayer_window.player_away_note = "%s è uscito: il suo ospedale non conta per gli obiettivi della squadra finché non rientra (stessa stanza, stesso nome)."
multiplayer_window.player_back_note = "%s è tornato: il suo ospedale conta di nuovo per gli obiettivi della squadra."
multiplayer_window.player_away_bots_note = "%s è uscito: il suo assistente gestisce l'ospedale finché non torna (stessa stanza, stesso nome)."
multiplayer_window.player_back_bots_note = "%s è tornato e gestisce di nuovo il suo ospedale."
multiplayer_window.hire_gone = "Quel candidato non è più nella lista. Ecco il prossimo."
multiplayer_window.hire_taken_by = "%s ha appena assunto quel candidato. Ecco il prossimo."
multiplayer_window.player_joined_game = "%s è entrato nella partita."
multiplayer_window.player_rejoined_game = "%s è tornato nella partita."
multiplayer_window.player_line = "%s%s   %s ms   %s"
multiplayer_window.players = "%d giocatori"
multiplayer_window.players_balance = "Saldo"
multiplayer_window.players_behind = "%d ore indietro"
multiplayer_window.players_caption = "Giocatori"
multiplayer_window.players_goals = "Obiettivi"
multiplayer_window.players_hospital = "Ospedale"
multiplayer_window.players_left = "ha lasciato la partita"
multiplayer_window.players_ms = "%d ms"
multiplayer_window.players_name = "Giocatore"
multiplayer_window.players_note = "Ping: media degli ultimi 10 secondi. Valore: il valore dell'ospedale (un obiettivo del livello)."
multiplayer_window.players_ping = "Ping"
multiplayer_window.players_playing = "in gioco"
multiplayer_window.players_quiet = "nessuna risposta da %d s"
multiplayer_window.players_reputation = "Rep."
multiplayer_window.players_status = "Stato"
multiplayer_window.players_team = "Squadra"
multiplayer_window.players_value = "Valore"
multiplayer_window.players_waiting = "In attesa dell'elenco del server..."
multiplayer_window.players_you = "tu"
multiplayer_window.plot_bought_transaction = "Terreno da %s (lotto %d)"
multiplayer_window.plot_give_button = "Offri il lotto"
multiplayer_window.plot_give_cancel = "Annulla"
multiplayer_window.plot_give_caption = "Cedi il lotto %d"
multiplayer_window.plot_give_free = "Prezzo: gratis"
multiplayer_window.plot_give_hint = "Cedere questo lotto a un alleato, gratis o a un prezzo"
multiplayer_window.plot_auction_hint = "Questo lotto va all'asta se ci clicchi sopra"
multiplayer_window.plot_buy_hint = "Nessuna asta: lo compri subito"
multiplayer_window.plot_auction_question = "Vuoi davvero avviare un'asta per questo lotto? Le offerte partono da $%d."
multiplayer_window.plot_buy_question = "Vuoi davvero comprare questo lotto per $%d?"
multiplayer_window.plot_give_none = "Non c'è nessuno a cui cedere un lotto."
multiplayer_window.plot_give_offered = "Offerto. Il lotto cambia proprietario se l'altro giocatore accetta."
multiplayer_window.plot_give_price = "Prezzo: $%d"
multiplayer_window.plot_give_to = "A quale alleato:"
multiplayer_window.plot_given_transaction = "Terreno a %s (lotto %d)"
multiplayer_window.plot_offer_accepted_note = "%s ha accettato il lotto %d."
multiplayer_window.plot_offer_accepted_price_note = "%s ha accettato il lotto %d per $%d."
multiplayer_window.plot_offer_declined_note = "%s ha rifiutato il lotto %d."
multiplayer_window.plot_offer_free_line = "GRATIS: nessun costo per questo lotto."
multiplayer_window.plot_offer_gone_note = "L'offerta per il lotto %d non vale più: le cose sono cambiate."
multiplayer_window.plot_offer_line = "%s ti offre il lotto %d (%d caselle di terreno)."
multiplayer_window.plot_offer_no_money_note = "Non puoi permetterti i $%d richiesti per il lotto %d."
multiplayer_window.plot_offer_no_money_sender_note = "%s non ha potuto permettersi il lotto %d."
multiplayer_window.plot_offer_price_line = "PREZZO: $%d, pagato solo se accetti."
multiplayer_window.plot_offer_sent_note = "Il lotto %d è stato offerto a %s in regalo. In attesa della risposta."
multiplayer_window.plot_offer_sent_price_note = "Il lotto %d è stato offerto a %s per $%d. In attesa della risposta."
multiplayer_window.plot_received_note = "Il lotto %d è ora tuo, da parte di %s."
multiplayer_window.plot_sell_hint = "Rivendere questo lotto alla banca (deve essere vuoto)"
multiplayer_window.plot_sell_question = "Vuoi vendere questo lotto? Riceverai indietro $%d."
multiplayer_window.plot_sold_note = "Il lotto %d è stato rivenduto alla banca per $%d."
multiplayer_window.plot_sold_others_note = "%s ha rivenduto il lotto %d. Torna in vendita."
multiplayer_window.plot_sold_transaction = "Lotto %d rivenduto"
multiplayer_window.race_and = " e "
multiplayer_window.race_failing = "Il tuo ospedale ha fallito gli obiettivi di questo livello. Riprenditi entro la fine del prossimo anno, o sei fuori dalla gara."
multiplayer_window.race_failing_other = "%s ha fallito gli obiettivi di questo livello; è fuori se li fallisce ancora il prossimo anno."
multiplayer_window.race_left_end = "Hai lasciato la gara. Gli altri continuano per i posti successivi."
multiplayer_window.race_out[1] = "Brutte notizie."
multiplayer_window.race_out[2] = "Il tuo ospedale ha fallito gli obiettivi di questo livello due anni di fila: è fuori dalla gara, al posto: %s."
multiplayer_window.race_out[3] = "Al tuo ospedale non arriveranno più nuovi pazienti. Tornare alla lobby o guardare gli altri?"
multiplayer_window.race_out_other = "%s ha fallito gli obiettivi due anni di fila ed è fuori dalla gara (posto: %s)."
multiplayer_window.race_out_short = "fuori"
multiplayer_window.race_over[1] = "La gara è finita. Classifica finale:"
multiplayer_window.race_over[2] = "Tornare alla lobby o continuare a giocare?"
multiplayer_window.race_over_won = "Complimenti, la tua squadra ha vinto la gara! Classifica finale:"
multiplayer_window.race_placed_other = "%s ha raggiunto gli obiettivi di questo livello: posto %s. La gara continua."
multiplayer_window.race_standing = "%s %s"
multiplayer_window.race_standing_out = " (fuori)"
multiplayer_window.race_watch = "Guarda"
multiplayer_window.race_play_on = "Continua a giocare"
multiplayer_window.race_won[1] = "Complimenti!"
multiplayer_window.race_won[2] = "Il tuo ospedale ha raggiunto gli obiettivi di questo livello: posto %s."
multiplayer_window.race_won[3] = "Gli altri gareggiano per i posti successivi. Tornare alla lobby o continuare a giocare? I pazienti continuano ad arrivare al tuo ospedale."
multiplayer_window.race_won_question = "Gli altri gareggiano per i posti successivi. Vuoi tornare alla lobby?"
multiplayer_window.team_won_question = "Vuoi tornare alla lobby?"
multiplayer_window.race_won_allies = "Tu e %s ce l'avete fatta! Ben fatto!"
multiplayer_window.race_won_allies_first = "Tu e %s ce l'avete fatta! Ottimo lavoro!"
multiplayer_window.race_won_first = "Il tuo ospedale è il primo a raggiungere tutti gli obiettivi di %s. Hai vinto la gara!"
multiplayer_window.race_won_place = "Il tuo ospedale ha raggiunto tutti gli obiettivi di %s: posto %s."
multiplayer_window.race_won_team_first = "La tua squadra è la prima a raggiungere tutti gli obiettivi di %s. Hai vinto la gara!"
multiplayer_window.race_won_team_place = "La tua squadra ha raggiunto tutti gli obiettivi di %s: posto %s."
multiplayer_window.race_won_together = "Ce l'avete fatta insieme! Ben fatto!"
multiplayer_window.race_won_together_first = "Ce l'avete fatta insieme! Ottimo lavoro!"
multiplayer_window.race_won_well_done = "Ben fatto!"
multiplayer_window.rat_attacks = "attacchi di ratti"
multiplayer_window.rats_off = "Attacco di ratti: non consentito"
multiplayer_window.rats_on = "Attacco di ratti: consentito"
multiplayer_window.ready = "Pronto"
multiplayer_window.rebuild_destroyed_room = "Questa stanza è stata distrutta. Sgomberarla per $%d e ricostruirla?"
multiplayer_window.recommendation = "Fino a %s; le azioni richiedono %s ms"
multiplayer_window.refer_button = "Manda paziente"
multiplayer_window.refer_choose = "A quale ospedale mandarlo?"
multiplayer_window.refer_confirm = "Mandare questo paziente a %s?"
multiplayer_window.refer_fax_choice = "Manda a un altro ospedale"
multiplayer_window.referral_cured_here_note = "Hai curato un paziente mandato da %s: +%d di reputazione in più."
multiplayer_window.referral_cured_note = "%s ha curato il paziente che hai mandato: +%d di reputazione."
multiplayer_window.refresh = "Aggiorna"
multiplayer_window.remove_assistant = "Manda via l'assistente"
multiplayer_window.rep_amount = "Punti: %d"
multiplayer_window.rep_give_button = "Dai %d dei tuoi punti di reputazione"
multiplayer_window.rep_given_note = "Hai garantito per %s: hai dato %d punti di reputazione."
multiplayer_window.rep_received_note = "%s garantisce per il tuo ospedale: hai guadagnato %d punti di reputazione."
multiplayer_window.rep_rivals = "Solo gli alleati possono garantire l'uno per l'altro."
multiplayer_window.rep_sent = "Fatto. I punti passano tra un attimo."
multiplayer_window.rep_vouch_caption = "Garanzia: dai parte della tua reputazione"
multiplayer_window.repair_destroyed_room = "Questa stanza è stata distrutta. Ripararla per $%d, il prezzo di una nuova con i suoi arredi? (No: sgomberala invece.)"
multiplayer_window.research_accept = "ACCETTO questa ricerca"
multiplayer_window.research_accept_price = "ACCETTO questa ricerca per $%d"
multiplayer_window.research_accepted_note = "%s ha accettato la tua ricerca (ha pagato $%d)."
multiplayer_window.research_all = "Tutte"
multiplayer_window.research_and_more = "e altre %d"
multiplayer_window.research_bought_transaction = "Ricerca da %s"
multiplayer_window.research_caption = "Condividi ricerca con %s"
multiplayer_window.research_decline = "RIFIUTO questa ricerca"
multiplayer_window.research_declined_note = "%s ha rifiutato la tua ricerca."
multiplayer_window.research_free = "Prezzo: gratis"
multiplayer_window.research_free_line = "GRATIS: questo trasferimento non costa nulla."
multiplayer_window.research_item_drug = "Medicinale: %s"
multiplayer_window.research_item_machine = "Migliorato: %s"
multiplayer_window.research_known_note = "Conosci già tutta quella ricerca."
multiplayer_window.research_known_sender_note = "%s conosceva già tutta quella ricerca."
multiplayer_window.research_next = "Altro"
multiplayer_window.research_no_money_note = "Non puoi permetterti quella ricerca ($%d)."
multiplayer_window.research_no_money_sender_note = "%s non ha potuto permettersi la tua ricerca."
multiplayer_window.research_none = "Non hai ricerche che a loro mancano."
multiplayer_window.research_none_selected = "Seleziona prima qualche ricerca."
multiplayer_window.research_offer = "Offri"
multiplayer_window.research_offer_line = "%s vuole condividere con te questa ricerca:"
multiplayer_window.research_offered = "Offerta fatta. In attesa della risposta."
multiplayer_window.research_page = "Pagina %d di %d"
multiplayer_window.research_previous = "Indietro"
multiplayer_window.research_price = "Prezzo: $%d"
multiplayer_window.research_price_line = "PREZZO: $%d. Lo paghi solo se accetti."
multiplayer_window.research_received_note = "Nuova ricerca: %s."
multiplayer_window.research_sent_note = "Ricerca offerta a %s. In attesa della risposta."
multiplayer_window.research_sold_transaction = "Ricerca venduta a %s"
multiplayer_window.room_caption = "Stanza: %s"
multiplayer_window.room_hint = "Stesso colore: un ospedale. Stessa squadra: vincete insieme."
multiplayer_window.room_line = "%s   %d di %d   %s   livello %s%s"
multiplayer_window.room_map = "Mappa"
multiplayer_window.room_map_caption = "La mappa della stanza: chi gioca dove"
multiplayer_window.rooms_caption = "Stanze su %s"
multiplayer_window.sabotage_again = "Clicca di nuovo L%d per comprarlo a $%d."
multiplayer_window.sabotage_alone = "Non è rimasto nessun rivale a cui fare scherzi."
multiplayer_window.sabotage_arrived = "Il tuo tuttofare malvagio ha iniziato a lavorare da %s."
multiplayer_window.sabotage_boiler = "Caldaia rotta"
multiplayer_window.sabotage_boiler_notice = "La caldaia si è rotta, e non è stato un caso. I tuoi tuttofare la riparano: più sono, prima finiscono."
multiplayer_window.sabotage_caption = "Colpi bassi contro %s"
multiplayer_window.sabotage_caught = "Hai cacciato un tuttofare che non era tuo: lo ha mandato %s. Torna da loro."
multiplayer_window.sabotage_caught_owner = "Il tuo tuttofare malvagio è tornato da %s: ha fatto disordine finché non l'hanno scoperto. Lavora di nuovo per te."
multiplayer_window.sabotage_close = "Chiudi"
multiplayer_window.sabotage_done.boiler = "La caldaia di %s si è rotta."
multiplayer_window.sabotage_done.emergency = "Un'emergenza sta arrivando da %s."
multiplayer_window.sabotage_done.epidemic = "I pazienti contagiosi stanno arrivando da %s."
multiplayer_window.sabotage_done.espionage = "La tua spia è stata da %s."
multiplayer_window.sabotage_done.handyman = "Il tuo tuttofare malvagio sta andando da %s."
multiplayer_window.sabotage_done.headhunter = "Il tuo cacciatore di teste ha fatto un'offerta a un membro del personale di %s."
multiplayer_window.sabotage_done.rats = "I ratti si stanno trasferendo da %s."
multiplayer_window.sabotage_done.smear = "La campagna diffamatoria contro %s è iniziata."
multiplayer_window.sabotage_emergency = "Emergenza"
multiplayer_window.sabotage_emergency_fax[1] = "Ti è stata mandata un'emergenza, e non puoi rifiutarla."
multiplayer_window.sabotage_emergency_fax[2] = "%d pazienti con %s stanno arrivando in elicottero."
multiplayer_window.sabotage_emergency_fax[3] = "Cura più pazienti che puoi prima che scada il tempo."
multiplayer_window.sabotage_epidemic = "Epidemia"
multiplayer_window.sabotage_espionage = "Spionaggio"
multiplayer_window.sabotage_espionage_got = "La tua spia ha portato: %s."
multiplayer_window.sabotage_espionage_notice = "Qualcuno ha copiato dei file dal reparto ricerca."
multiplayer_window.sabotage_espionage_notice_3 = "Qualcuno è entrato nel reparto ricerca: file copiati, e la ricerca in corso è tornata indietro della metà."
multiplayer_window.sabotage_handyman = "Tuttofare malvagio"
multiplayer_window.sabotage_handyman_hint = {"Le tue attrezzature si sono rotte spesso ultimamente. Che ci sia un tuttofare malvagio nel tuo ospedale?", "Qui continua ad andare tutto storto. Ogni tuo tuttofare è davvero tuo? Licenzia quello che non lo è.", "Un tuttofare che nessuno ricorda di aver assunto si aggira per i tuoi corridoi. Guarda i tuoi tuttofare: uno sconosciuto si può cacciare."}
multiplayer_window.sabotage_headhunter = "Cacciatore di teste"
multiplayer_window.sabotage_headhunter_left = "%s se n'è andato per un'offerta migliore."
multiplayer_window.sabotage_headhunter_notice = "A %s è stato offerto un lavoro migliore in un altro ospedale e chiede un aumento di $%d. Accetta entro 10 giorni, o se ne va."
multiplayer_window.sabotage_headhunter_won = "%s ha lasciato il suo ospedale ed è nella lista di assunzione: assumilo entro %d giorni, prima che possa farlo qualcun altro."
multiplayer_window.sabotage_level = "L%d  $%d"
multiplayer_window.sabotage_level_locked = "L%d  mese %d"
multiplayer_window.sabotage_level_off = "L%d  no"
multiplayer_window.sabotage_levels.boiler[1] = "La loro caldaia si rompe: troppo freddo in inverno, troppo caldo in estate, finché i loro tuttofare non la riparano (riparazione breve)."
multiplayer_window.sabotage_levels.boiler[2] = "La loro caldaia si rompe, per circa il doppio del tempo. Più tuttofare la riparano prima."
multiplayer_window.sabotage_levels.boiler[3] = "La loro caldaia si rompe malamente: riparazione lunga. Più tuttofare la riparano prima."
multiplayer_window.sabotage_levels.emergency[1] = "Un'emergenza che non possono rifiutare: 3 pazienti in elicottero, con una malattia che conoscono."
multiplayer_window.sabotage_levels.emergency[2] = "Un'emergenza che non possono rifiutare: 6 pazienti in elicottero, con una malattia che conoscono."
multiplayer_window.sabotage_levels.emergency[3] = "Un'emergenza che non possono rifiutare: 10 pazienti in elicottero, forse con una malattia che non hanno scoperto."
multiplayer_window.sabotage_levels.epidemic[1] = "2 pazienti contagiosi della stessa malattia arrivano nel loro ospedale."
multiplayer_window.sabotage_levels.epidemic[2] = "4 pazienti contagiosi della stessa malattia arrivano nel loro ospedale."
multiplayer_window.sabotage_levels.epidemic[3] = "7 pazienti contagiosi della stessa malattia arrivano nel loro ospedale."
multiplayer_window.sabotage_levels.espionage[1] = "Copia un miglioramento di un medicinale o di una macchina che hanno loro e tu no: scegli tu quale."
multiplayer_window.sabotage_levels.espionage[2] = "Copia una scoperta (una macchina o una stanza) che hanno loro e tu no: scegli tu quale."
multiplayer_window.sabotage_levels.espionage[3] = "Copia due loro miglioramenti o scoperte (scegli tu) e fai tornare indietro della metà la loro ricerca in corso."
multiplayer_window.sabotage_levels.handyman[1] = "Un tuttofare che sembra il loro ma non lavora, per 4 mesi. Se lo trovano e lo licenziano, viene a lavorare per te."
multiplayer_window.sabotage_levels.handyman[2] = "Come L1, e due volte al giorno getta rifiuti nei loro corridoi, per 3 mesi."
multiplayer_window.sabotage_levels.handyman[3] = "Come L2, e ogni 3 giorni finge di riparare una macchina, lasciandola quasi rotta. Resta 2 mesi."
multiplayer_window.sabotage_levels.headhunter[1] = "Un loro medico junior o infermiere (scegli tu) riceve un'offerta migliore: pagano un aumento del 50 per cento entro 10 giorni, o viene a lavorare per te."
multiplayer_window.sabotage_levels.headhunter[2] = "Un loro dottore (scegli tu) riceve un'offerta migliore: pagano un aumento del 75 per cento entro 10 giorni, o viene a lavorare per te."
multiplayer_window.sabotage_levels.headhunter[3] = "Un loro consulente o specialista (scegli tu) riceve un'offerta migliore: raddoppiano il suo stipendio entro 10 giorni, o viene a lavorare per te."
multiplayer_window.sabotage_levels.rats[1] = "5 ratti si trasferiscono. Finché corrono in giro costano loro fino a 1 di reputazione al giorno (fino a 30 giorni), finché non vengono abbattuti."
multiplayer_window.sabotage_levels.rats[2] = "10 ratti si trasferiscono. Finché corrono in giro costano loro fino a 2 di reputazione al giorno (fino a 30 giorni), finché non vengono abbattuti."
multiplayer_window.sabotage_levels.rats[3] = "20 ratti si trasferiscono. Finché corrono in giro costano loro fino a 3 di reputazione al giorno (fino a 30 giorni), finché non vengono abbattuti."
multiplayer_window.sabotage_levels.smear[1] = "Stampa negativa per un mese: 3 nuovi pazienti su 10 vanno invece negli altri ospedali."
multiplayer_window.sabotage_levels.smear[2] = "Stampa negativa per 2 mesi: 4 nuovi pazienti su 10 vanno invece negli altri ospedali."
multiplayer_window.sabotage_levels.smear[3] = "Stampa negativa per 3 mesi: metà dei loro nuovi pazienti va invece negli altri ospedali."
multiplayer_window.sabotage_locked_tooltip = "A questo livello si può comprare dal mese %d della partita."
multiplayer_window.sabotage_next = "Rivale seguente"
multiplayer_window.sabotage_off_tooltip = "L'host non ha consentito questo colpo basso in questa partita (opzioni di gioco)."
multiplayer_window.sabotage_rats = "Attacco di ratti"
multiplayer_window.sabotage_rats_notice = "Ratti! Uno sciame si è trasferito nell'ospedale. Finché corrono in giro costano reputazione ogni giorno: cliccaci sopra per abbatterli."
multiplayer_window.sabotage_rats_reminder = "%d ratti corrono ancora per l'ospedale e costano reputazione ogni giorno."
multiplayer_window.sabotage_rats_reminders = {"%d ratti corrono ancora per l'ospedale e costano reputazione ogni giorno. Clicca su di loro per abbatterli.", "I ratti sono ancora qui, %d in tutto, e i pazienti ne parlano. Abbattili!", "Il tuo ospedale ha ancora %d ratti. Ogni giorno che restano ti costa reputazione."}
multiplayer_window.sabotage_refused = "Questo colpo basso non si può fare: %s."
multiplayer_window.sabotage_sent = "Ordinato. Paghi quando è fatto."
multiplayer_window.sabotage_smear = "Campagna diffamatoria"
multiplayer_window.sabotage_smear_notice = "Stampa negativa: una campagna diffamatoria contro l'ospedale tiene lontani alcuni pazienti per %d mese/i."
multiplayer_window.sabotage_smear_over = "La campagna diffamatoria è finita: i pazienti vengono in ospedale come prima."
multiplayer_window.sabotage_smear_done = "La tua campagna diffamatoria contro %s è finita: %d pazienti sono andati in altri ospedali."
multiplayer_window.sabotage_spy_caption = "Spia %s: scegli %d"
multiplayer_window.sabotage_spy_pick = "Scegli cosa deve copiare la tua spia, poi premi Ruba."
multiplayer_window.sabotage_spy_steal = "Ruba ($%d)"
multiplayer_window.sabotage_headhunt_caption = "Cacciatore di teste da %s: chi?"
multiplayer_window.sabotage_headhunt_pick = "Scegli chi convincere ad andarsene, poi premi Invia."
multiplayer_window.sabotage_headhunt_send = "Invia ($%d)"
multiplayer_window.sabotage_headhunt_row = "%s (%s): abilità %d%%, $%d al mese"
multiplayer_window.sabotage_headhunter_left_to = "%s se n'è andato a lavorare per %s, che offriva di più."
multiplayer_window.sabotage_headhunter_won_to = "Il tuo cacciatore di teste ce l'ha fatta: %s sta venendo a lavorare per te, a $%d al mese."
multiplayer_window.sabotage_headhunter_kept = "%s ha concesso l'aumento (%s): il tuo cacciatore di teste è tornato a mani vuote."
multiplayer_window.sabotage_epidemic_declared = "%s ha dichiarato l'epidemia che gli hai mandato e ha pagato una multa di $%d."
multiplayer_window.sabotage_epidemic_hidden = "%s ha insabbiato l'epidemia che gli hai mandato e l'ha fatta franca."
multiplayer_window.sabotage_epidemic_caught = "%s ha cercato di insabbiare l'epidemia che gli hai mandato: l'ispettore ha dato una multa di $%d."
multiplayer_window.sabotage_transaction = "Colpi bassi"
multiplayer_window.sabotage_went_home = "Il tempo del tuo tuttofare malvagio da %s è scaduto e nessuno l'ha scoperto: missione compiuta. È tornato a casa."
multiplayer_window.sabotage_litter_bomb = "Bomba di rifiuti"
multiplayer_window.sabotage_levels.litter_bomb[1] = "La piazzi in uno dei loro corridoi. La sua miccia brucia per 16 giorni, poi sparge intorno 15 rifiuti. Se la trovano prima, possono lanciarla a un rivale, persino di nuovo a te."
multiplayer_window.sabotage_levels.litter_bomb[2] = "Come L1, ma sparge 25 rifiuti, più lontano."
multiplayer_window.sabotage_levels.litter_bomb[3] = "Come L1, ma sparge 40 rifiuti ovunque."
multiplayer_window.sabotage_done.litter_bomb = "La tua bomba di rifiuti ticchetta da %s."
multiplayer_window.sabotage_bomb_cancel = "Annulla"
multiplayer_window.sabotage_bomb_place = "Clicca su un corridoio dell'ospedale di un rivale per piazzarvi la bomba. Clic destro per metterla via."
multiplayer_window.sabotage_bomb_throw_title = "Lancia la bomba di rifiuti!"
multiplayer_window.sabotage_bomb_throw = "Non si può mettere via e la miccia brucia ancora: mancano %d giorni. Clicca su un corridoio dell'ospedale di un rivale per lanciarla lì."
multiplayer_window.sabotage_bomb_not_here = "Non qui: %s."
multiplayer_window.sabotage_bomb_sent = "Lanciata..."
multiplayer_window.sabotage_bomb_notice = "Allarme bomba di rifiuti! Qualcuno ha piazzato una bomba di rifiuti in uno dei tuoi corridoi. Trovala e cliccaci sopra prima che esploda, poi lanciala a un rivale."
multiplayer_window.sabotage_bomb_picked = "Hai raccolto la bomba di rifiuti e la sua miccia brucia ancora. Lanciala in un corridoio dell'ospedale di un rivale prima che esploda nel tuo!"
multiplayer_window.sabotage_bomb_blast = "Una bomba di rifiuti è esplosa nel tuo ospedale! I tuoi tuttofare hanno parecchio da spazzare."
multiplayer_window.sabotage_bomb_in_hands = "Hai tenuto la bomba di rifiuti troppo a lungo: è esplosa nel tuo stesso ospedale!"
multiplayer_window.sabotage_bomb_blast_rival = "La tua bomba di rifiuti è esplosa da %s."
multiplayer_window.sabotage_bomb_found = "La tua bomba di rifiuti è stata trovata: %s l'ha raccolta in tempo. Può lanciarla ad altri, persino di nuovo a te!"
multiplayer_window.save_button = "Salva"
multiplayer_window.save_caption = "Salva la partita per tutti"
multiplayer_window.saved_flag = "  partita salvata"
multiplayer_window.saved_note = "Partita salvata: %s"
multiplayer_window.saving_note = "Salvataggio della partita sul computer di ogni giocatore..."
multiplayer_window.select_level = "Scegli il livello"
multiplayer_window.select_room = "Seleziona prima una stanza."
multiplayer_window.server = "Server"
multiplayer_window.server_eu1 = "EU1: stabile"
multiplayer_window.server_us1 = "US1: stabile"
multiplayer_window.server_eu2 = "EU2: versioni di prova"
multiplayer_window.server_version = "la versione del server"
multiplayer_window.share_research = "Condividi ricerca"
multiplayer_window.shared_won = "Passare al livello successivo non è disponibile in multigiocatore."
multiplayer_window.sharing_off = "Condivisione ricerca: no"
multiplayer_window.sharing_on = "Condivisione ricerca: sì"
multiplayer_window.staff_arrived_note = "%s è arrivato e inizia a lavorare."
multiplayer_window.staff_bought_transaction = "Personale da %s"
multiplayer_window.staff_on_the_way = "In viaggio verso %s"
multiplayer_window.staff_received_note = "%s ti ha mandato un membro del personale: %s"
multiplayer_window.staff_sold_transaction = "Personale a %s"
multiplayer_window.standin_back = "Qualcuno ha preso in mano %s: l'anno del bot a livello difficile finisce."
multiplayer_window.standin_hard = "%s è indietro: per un anno il bot che sostituisce il giocatore uscito gioca a livello difficile."
multiplayer_window.standin_normal = "Il bot che gestisce %s al posto del giocatore uscito torna a giocare a livello normale."
multiplayer_window.start = "Inizia partita"
multiplayer_window.switch_version = "Passa alla versione del gioco del server"
multiplayer_window.team_button = "Squadra %d"
multiplayer_window.team_lost = "%s ha ancora fallito gli obiettivi di questo livello a fine anno, quindi la squadra ha perso il livello."
multiplayer_window.team_member_out = "Il tuo ospedale ha fallito gli obiettivi di questo livello due anni di fila ed è fuori dalla gara. La tua squadra continua."
multiplayer_window.team_member_out_other = "%s ha fallito gli obiettivi due anni di fila ed è fuori dalla gara; la sua squadra continua."
multiplayer_window.team_race_mate_reached_fax[1] = "Il tuo compagno di squadra %s ha raggiunto gli obiettivi di questo livello!"
multiplayer_window.team_race_mate_reached_fax[2] = "La tua squadra vince quando ci arriva anche il tuo ospedale. Manca ancora: %s."
multiplayer_window.team_race_mate_reached_fax[3] = "Il tuo compagno di squadra può aiutarti con soldi, personale o pazienti."
multiplayer_window.team_race_reached_fax[1] = "Il tuo ospedale ha raggiunto gli obiettivi di questo livello!"
multiplayer_window.team_race_reached_fax[2] = "La gara non è ancora vinta: la tua squadra vince quando ci arriva ogni suo ospedale. Manca ancora: %s."
multiplayer_window.team_race_reached_fax[3] = "Tieni in funzione il tuo ospedale e aiutali con soldi, personale o pazienti."
multiplayer_window.team_race_reached_other = "%s ha raggiunto gli obiettivi di questo livello (squadra %s)."
multiplayer_window.team_won[1] = "Complimenti!"
multiplayer_window.team_won[2] = "Ogni ospedale ha raggiunto gli obiettivi di questo livello: la squadra ha vinto il livello."
multiplayer_window.team_won[3] = "Tornare alla lobby o continuare a giocare?"
multiplayer_window.too_many_hospitals = "Il livello ospita %d ospedali: condividete i colori"
multiplayer_window.specialists_need_teams = "Servono 3 ospedali in cooperativa: aggiungete bot"
multiplayer_window.trade_alone = "Non c'è nessuno con cui scambiare."
multiplayer_window.trade_caption = "Scambia con %s"
multiplayer_window.trade_close = "Chiudi"
multiplayer_window.trade_free = "Prezzo: gratis"
multiplayer_window.trade_money_allies_only = "Il denaro va solo agli alleati."
multiplayer_window.running_flag = "in corso"
multiplayer_window.running_places = "in corso, %d liberi"
multiplayer_window.seats_caption = "Posti in %s"
multiplayer_window.seats_hint = "Prendi il posto di un bot o di un giocatore uscito:"
multiplayer_window.seat_on = "%s, gioca"
multiplayer_window.seat_standin = "%s (uscito, per ora gioca un bot)"
multiplayer_window.seat_left = "%s (uscito)"
multiplayer_window.players_standin = "assente - bot"
multiplayer_window.trade_next_player = "Giocatore seguente"
multiplayer_window.trade_no_staff = "Non hai personale da mandare."
multiplayer_window.trade_offered = "Offerto. Si unisce a te se l'altro giocatore accetta."
multiplayer_window.trade_on_the_way = "- offerto"
multiplayer_window.trade_price = "Prezzo: $%d"
multiplayer_window.trade_select_staff = "Clicca prima su un membro del personale."
multiplayer_window.trade_send_money = "Manda $%d"
multiplayer_window.trade_request_money = "Chiedi $%d"
multiplayer_window.trade_send_money_to = "Invia $%d a %s"
multiplayer_window.trade_request_money_from = "Chiedi a %s: $%d"
multiplayer_window.trade_send_staff_to = "Offri il personale scelto a %s"
multiplayer_window.trade_who = "%s  -  %s"
multiplayer_window.trade_ally = "tuo alleato"
multiplayer_window.trade_rival = "tuo rivale"
multiplayer_window.trade_is_bot = "un bot"
multiplayer_window.trade_previous_player = "Precedente"
multiplayer_window.trade_next_player_short = "Successivo"
multiplayer_window.rep_give_button_to = "Dai a %s %d dei tuoi punti reputazione"
multiplayer_window.trade_money_confirm = "Vuoi davvero inviare $%d a %s?"
multiplayer_window.trade_money_short = "Non hai così tanti soldi."
multiplayer_window.trade_send_staff = "Offri il personale scelto"
multiplayer_window.trade_sent = "Mandato. Arriva tra un attimo."
multiplayer_window.tricks_off = "Colpi bassi (gare): no"
multiplayer_window.tricks_on = "Colpi bassi (gare): sì"
multiplayer_window.vaccination_mode_hint = "Modalità vaccinazione: clicca sui pazienti infetti perché un'infermiera li vaccini. Clic destro, Esc o un nuovo clic sulla siringa per smettere."
multiplayer_window.version_bad = "Il download è danneggiato o non viene da OpenTH"
multiplayer_window.version_cancel = "Annulla"
multiplayer_window.version_caption = "La versione del gioco del server"
multiplayer_window.version_checking = "Controllo del download..."
multiplayer_window.version_close = "Chiudi"
multiplayer_window.version_downloading = "Download: %s di %s"
multiplayer_window.version_failed = "Il download non è riuscito: %s"
multiplayer_window.version_newer_game = "Questo server richiede un gioco più recente: vedi sotto"
multiplayer_window.version_other = "Questo server usa un'altra versione del gioco."
multiplayer_window.version_starting = "Avvio della versione del server..."
multiplayer_window.vote_agree = "D'accordo"
multiplayer_window.vote_asked = "Hai chiesto agli altri di cambiare la velocità a %s."
multiplayer_window.vote_confirm = "Chiedere agli altri giocatori di cambiare la velocità di gioco a %s?"
multiplayer_window.vote_decline = "Rifiuta"
multiplayer_window.vote_declined = "%s ha rifiutato il cambio di velocità a %s."
multiplayer_window.vote_lapsed = "Non abbastanza giocatori d'accordo in tempo: la velocità resta com'era."
multiplayer_window.vote_open = "Un cambio di velocità è già in votazione."
multiplayer_window.vote_passed = "I giocatori sono d'accordo: la velocità ora è %s."
multiplayer_window.vote_passed_paused = "I giocatori hanno scelto %s: la partita continua a quella velocità quando esce dalla pausa."
multiplayer_window.vote_request = "%s vorrebbe cambiare la velocità di gioco"
multiplayer_window.vote_request_speed = "a %s."
multiplayer_window.waiting_player = "in attesa di un giocatore..."
tooltip.main_menu.multiplayer = "Gioca con altri tramite un server multigiocatore (sperimentale)"
tooltip.main_menu.discord = "Il Discord di OpenTH: trova altri giocatori, chiedi aiuto e scopri per primo le nuove versioni. Apre openth.org/discord nel browser."
customise_window.professor_menu = "Menu principale"
customise_window.menu_font = "Carattere dei menu"
customise_window.professor_menu_on = "Professore"
customise_window.professor_menu_off = "Elenco"
tooltip.customise_window.professor_menu = "Professore: il menu principale del gioco originale, il professore indica sulla sua tavola ciò che scegli. Elenco: l'elenco dei pulsanti di CorsixTH. Con il filmato introduttivo, arriva alla tavola dopo di esso."
tooltip.customise_window.menu_font = "Il carattere dei menu e della lobby, nelle lingue scritte in caratteri latini. Theme Hospital: il carattere pixel del gioco originale."
main_menu.tips = "Vuoi un suggerimento?"
tooltip.multiplayer_window.add_assistant_button = "Aggiungi un assistente: un bot che aiuta in questo ospedale e non occupa un posto"
tooltip.multiplayer_window.assistant = "Un bot che aiuta in questo ospedale"
tooltip.multiplayer_window.assistant_host = "Clic: manda via l'assistente. Clic destro: un bot facile, normale o difficile"
tooltip.multiplayer_window.assistant_mine = "Il tuo assistente. Clic: mandalo via"
tooltip.multiplayer_window.bot_level = "Clic destro: un bot facile, normale o difficile"
tooltip.multiplayer_window.ask_money = "Chiedi soldi a un altro giocatore. Decide lui se pagare."
tooltip.multiplayer_window.auctions = "L'host decide quali lotti di terreno vanno all'asta quando un giocatore chiede di comprarne uno"
tooltip.multiplayer_window.auctions_all = "Ogni lotto va all'asta tra tutti gli ospedali che possono comprarlo"
tooltip.multiplayer_window.auctions_near = "I lotti dal lato di un altro giocatore o accanto al terreno di un altro ospedale vanno all'asta; gli altri si comprano e basta"
tooltip.multiplayer_window.auctions_none = "Nessuna asta: chi chiede per primo compra il lotto"
tooltip.multiplayer_window.connect = "Connettiti al server e mostra le sue stanze"
tooltip.multiplayer_window.continue_game = "Continua una partita multigiocatore salvata in precedenza (File > Salva, o il salvataggio automatico mensile): sceglila dall'elenco. Senza salvataggio la stanza inizia una nuova partita"
tooltip.multiplayer_window.download = "Questo server usa un'altra versione del gioco: apri la sua pagina di download nel browser"
tooltip.multiplayer_window.game_options = "Le opzioni della partita: aste di terreni e altro (le imposta l'host)"
tooltip.multiplayer_window.get_version = "Scarica la versione del gioco usata da questo server e riavvia il gioco con quella. I tuoi salvataggi e le impostazioni restano."
tooltip.multiplayer_window.helpers = "Decide l'host: un bot che condivide l'ospedale di una persona costruisce stanze e mette oggetti nei corridoi, oppure lo lascia fare alla persona (continua ad assumere, pagare premi, condividere la ricerca, fare offerte alle aste e comprare terreni)"
tooltip.multiplayer_window.level = "Scegli il livello in un elenco con i suoi obiettivi e una mappa. Un ospedale condiviso gioca i livelli della campagna; più ospedali giocano i livelli multigiocatore (da 1 a 8, un numero più alto gioca il livello 8). Il livello 6 è Emergenza!: emergenze quattro volte al mese nel primo anno, poi epidemie; il livello 7 è Senza pietà, fatto per una gara competitiva: colpi bassi mese dopo mese, fiere del lavoro, emergenze di gara e terremoti; il livello 8 è Team Town, la mappa di Matroftt fatta per due contro due"
tooltip.multiplayer_window.name = "Il nome che vedono gli altri giocatori"
tooltip.multiplayer_window.new_game = "Inizia una nuova partita invece di quella salvata"
tooltip.multiplayer_window.password = "Password della stanza a cui entrare o da creare (vuota: nessuna password)"
tooltip.multiplayer_window.player_row = "Clic: guarda l'ospedale di questo giocatore (N: l'ospedale successivo)"
tooltip.multiplayer_window.chat_target = "A chi va il messaggio: a tutti, alla tua squadra (in una gara a squadre) o a un giocatore. Clicca o premi Tab per il successivo"
tooltip.multiplayer_window.players = "Per quanti giocatori è la stanza"
tooltip.multiplayer_window.rats = "Decide l'host: in una gara con colpi bassi i giocatori possono liberare dei ratti nell'ospedale di un rivale (gli costano reputazione), oppure no; lo stesso vale per gli sciami di ratti del livello 6"
tooltip.multiplayer_window.ready = "Dì all'host che sei pronto a iniziare"
tooltip.multiplayer_window.refer_button = "Offri questo paziente all'ospedale di un altro giocatore. Deve accettare."
tooltip.multiplayer_window.room_chat = "Scrivi qui e premi Invio per parlare con tutti nella stanza"
tooltip.multiplayer_window.room_map = "La mappa del livello se la partita iniziasse adesso: ogni ospedale nel suo colore, e chi ci gioca"
tooltip.multiplayer_window.save_name = "Il nome del salvataggio. Vengono aggiunti il tuo nome e la data nel gioco."
tooltip.multiplayer_window.send_staff = "Manda questo membro del personale all'ospedale di un altro giocatore. Deve accettare."
tooltip.multiplayer_window.allies_staff = "Personale dei tuoi compagni, per chiedere qualcuno (anche nel menu Multigiocatore)"
tooltip.multiplayer_window.ask_staff = "Chiedi a questo ospedale il membro del personale scelto. Il prezzo si paga solo se lo mandano."
tooltip.multiplayer_window.server = "Indirizzo del server multigiocatore, per esempio eu2.openth.org:47800"
tooltip.multiplayer_window.server_eu1 = "eu1.openth.org: l'ultima versione stabile"
tooltip.multiplayer_window.server_us1 = "us1.openth.org: l'ultima versione stabile"
tooltip.multiplayer_window.discord = "Il Discord di OpenTH: trova altri giocatori, chiedi aiuto e scopri per primo le nuove versioni. Apre openth.org/discord nel browser."
multiplayer_window.discord_hint = "Cerchi compagni di gioco? Unisciti al nostro Discord!"
tooltip.multiplayer_window.server_eu2 = "eu2.openth.org: l'ultima versione di prova"
tooltip.multiplayer_window.share_research = "Offri la ricerca che hai all'ospedale di un altro giocatore, gratis o a un prezzo. Deve accettare."
tooltip.multiplayer_window.sharing = "Decide l'host: i giocatori possono condividere o vendersi la ricerca, oppure no (come nel gioco originale)"
tooltip.multiplayer_window.start = "Inizia la partita per tutti nella stanza"
tooltip.multiplayer_window.switch_version = "Riavvia il gioco con la versione di questo server, che hai già"
tooltip.multiplayer_window.tricks = "Decide l'host: in una gara i giocatori possono comprare colpi bassi contro i rivali, oppure no (come nel gioco originale)"

-- What the server's computer players (bots) say in the chat (see english.lua).
bot_chat = {
  lines = {
    tricked = {
      handyman = {"Bel tentativo, {name}. Il tuo tuttofare sta tornando da te.",
          "Ho beccato il tuo tuttofare, {name}. Te lo restituisco.",
          "Il tuo tuttofare è stato messo alla porta, {name}. Sarà per la prossima volta.",
          "Infiltrare un tuttofare, {name}? Sta già tornando a casa."},
      rats = {"Disinfestazione finita, {name}. Erano tuoi quei ratti?", "Tutti i ratti abbattuti, {name}. Molto divertente.",
          "Squit squit, bang. I ratti non ci sono più, {name}.",
          "Bei ratti, {name}. Peccato che non sappiano mirare."},
      boiler = {"Qualcuno mi ha rotto la caldaia. Molto divertente, {name}. I miei tuttofare ci stanno lavorando.",
          "Una caldaia rotta, {name}? Abbiamo le coperte.",
          "Ospedale freddo? Cuori caldi, {name}. La caldaia è in riparazione.",
          "Ah, {name}, un'ondata di freddo. I miei tuttofare adorano le sfide."},
      boiler_hot = {"Qualcuno ha bloccato la mia caldaia al massimo. Molto divertente, {name}. I miei tuttofare ci stanno lavorando.",
          "Una sauna nel mio ospedale, {name}? I tuttofare ci stanno già sudando sopra.",
          "Fa caldo qui, {name}. Non per molto: i miei tuttofare stanno riparando la caldaia.",
          "Bel tentativo, {name}. I miei pazienti sopravviveranno a un'ondata di caldo."},
      smear = {"Cattiva stampa, {name}? I miei pazienti torneranno.", "Bella campagna diffamatoria, {name}. La mia sarà migliore.",
          "Giornaletti scandalistici, {name}? Roba da poco. I miei pazienti non ci cascano.",
          "I pettegolezzi non curano nessuno, {name}. I miei medici sì."},
      espionage = {"Goditi i file della mia ricerca, {name}.", "Una spia nel mio reparto ricerca, {name}? Che faccia tosta.",
          "Spero che tu sappia leggere la mia calligrafia, {name}.",
          "Copia pure i miei compiti, {name}. Resterò comunque avanti."},
      headhunter_kept = {"Volevi il mio medico, {name}? Resta con me.",
          "Giù le mani dal mio personale, {name}. L'aumento l'hanno avuto.",
          "Bella offerta, {name}, ma il mio medico preferisce il nostro caffè.",
          "Non si ruba il personale, {name}. Il mio resta qui."},
      headhunter_lost = {"Prenditelo, {name}. Troverò di meglio.", "D'accordo, {name}, tienitelo. Auguri.",
          "Questa l'hai vinta tu, {name}. Assumerò di nuovo.",
          "Goditi il mio ex medico, {name}. Spero che russi."},
    },
    tricked_unknown = {
      rats = {"I ratti non ci sono più. Chiunque li abbia mandati: bel tentativo.", "Tutti i ratti abbattuti. La prossima volta mandate del formaggio.",
          "Disinfestazione finita. Qualcuno ha uno strano senso dell'umorismo.",
          "Niente più ratti qui. Chiunque li abbia mandati, grazie per l'allenamento."},
      boiler = {"Qualcuno mi ha rotto la caldaia. Chiunque sia stato: abbiamo le coperte.",
          "La mia caldaia è rotta. Chiunque sia stato: molto divertente.",
          "Un ospedale al freddo per un giorno o due. Chiunque sia stato, i miei tuttofare ci stanno lavorando."},
      boiler_hot = {"Qualcuno ha bloccato la mia caldaia al massimo. Chiunque sia stato: i miei tuttofare ci stanno lavorando.",
          "Il mio ospedale oggi è una sauna. Chi è stato: molto divertente.",
          "Un ospedale rovente per un giorno o due. Chiunque sia stato, i miei tuttofare ci stanno lavorando."},
      smear = {"Qualcuno sparge bugie sul mio ospedale. I pazienti vedranno la verità.",
          "Cattiva stampa dal nulla. I miei pazienti torneranno.",
          "Chiunque spettegoli sul mio ospedale: risponderanno i miei medici."},
      espionage = {"Qualcuno ha copiato la mia ricerca. Spero che sappia leggere la mia calligrafia.",
          "Una spia nel mio reparto ricerca. Che faccia tosta, chiunque tu sia.",
          "Qualcuno ha sbirciato la mia ricerca. Buona lettura."},
      headhunter_kept = {"Qualcuno ha provato a rubarmi un medico. Resta qui.",
          "Un cacciatore di teste è venuto per il mio medico. Niente da fare.",
          "Il mio medico ha detto no a un cacciatore di teste. Che fedeltà."},
      headhunter_lost = {"Qualcuno mi ha portato via un medico. Va bene, ne formerò un altro.",
          "Un cacciatore di teste si è preso il mio medico. Ne troverò uno nuovo.",
          "Ho perso un medico per colpa di un cacciatore di teste. Si torna alla lista di assunzione."},
    },
    staff_sent = {"{names}, puoi avere {who} ({kind}) per la tua stanza {room}: gratis, accetta la mia offerta nei messaggi.{urgent}",
        "{names}: ti offro {who}, {kind}, per la tua stanza {room}. Niente da pagare, accetta solo il fax.{urgent}",
        "{names}, {who} ({kind}) è a tua disposizione per la stanza {room}, gratis. Accetta l'offerta nei messaggi.{urgent}",
        "Ecco qua, {names}: {who}, {kind}, per la tua stanza {room}. Gratis, basta dire sì nel fax.{urgent}"},
    staff_for_emergency = {" Serve per l'emergenza!", " Sbrigati, l'emergenza non aspetta.",
        " C'è un'emergenza in corso, quindi fai in fretta.", " Presto, c'è un'emergenza!"},
    staff_ask_one = {"{names}, mi daresti una mano? La mia stanza {room} ha bisogno di {needs}, ne ho {have} e non c'è nessuno da assumere come {kind}.{urgent}",
        "{names}, avresti qualche {kind} da prestarmi? La mia stanza {room} ha bisogno di {needs} e ne ho solo {have}. Mi faresti un grande favore.{urgent}",
        "Cercasi {kind}, {names}! La mia stanza {room} ha bisogno di {needs}, ne ho {have} e nella lista di assunzione non c'è nessuno. Grazie!{urgent}",
        "{names}, mi dispiace chiedertelo, ma la mia stanza {room} ha bisogno di {needs} e ne ho {have}. Potresti prestarmi qualche {kind}?{urgent}"},
    staff_ask_all = {"Qualcuno potrebbe prestarmi qualche {kind}? La mia stanza {room} ha bisogno di {needs}, ne ho {have} e non c'è nessuno da assumere. Grazie!{urgent}",
        "Amici, la mia stanza {room} ha bisogno di {needs} e ne ho solo {have}. Qualcuno ha qualche {kind} in più?{urgent}",
        "Mi manca personale ({kind}) per la mia stanza {room}: ha bisogno di {needs}, qui ne ho {have}. Qualcuno di voi può aiutarmi?{urgent}",
        "Qualcuno avrebbe qualche {kind} da mandarmi? La mia stanza {room} ha bisogno di {needs} e ne ho {have}. Grazie mille!{urgent}"},
    staff_ask_hire = {"{names}, solo il tuo ospedale può assumere personale ({kind}) e nessuno nella squadra ne ha. Potresti assumerne uno per la mia stanza {room}? Ha bisogno di {needs}, ne ho {have}.{urgent}",
        "{names}, la mia stanza {room} ha bisogno di {needs} e ne ho {have}. Solo tu puoi assumere personale ({kind}): ne assumi uno e me lo mandi?{urgent}",
        "Potresti assumere personale ({kind}) per me, {names}? Nessun altro può farlo, e la mia stanza {room} ha bisogno di {needs} (ne ho {have}).{urgent}"},
    research_please = {"{name}, potresti condividere con me la tua ricerca su {item}? I miei pazienti hanno bisogno di una stanza {room}.",
        "{name}, i miei pazienti continuano a chiedere una stanza {room}. Mi mandi la tua ricerca su {item}? Grazie!",
        "Mi daresti la tua ricerca su {item}, {name}? I miei pazienti hanno bisogno di una stanza {room} e non posso ancora costruirla."},
    research_buy = {"Siamo in gara, {name}, ma per aumentare le mie possibilità pago volentieri {price} per la tua ricerca su {item}.",
        "{name}, anche i rivali possono fare affari: {price} per la tua ricerca su {item}. I miei pazienti hanno bisogno di una stanza {room}.",
        "Te lo dico sinceramente, {name}: i miei pazienti hanno bisogno di una stanza {room}. Pagherei {price} per la tua ricerca su {item}."},
    staff_ask_rival = {"Farei carte false per un buon {kind}, {name}. Ne hai uno in più? Offrilo nella finestra degli scambi e fai tu il prezzo.",
        "{name}, non mi vergogno: ho un disperato bisogno di un {kind}. Vendimene uno e siamo pari... per ora.",
        "Rivali o no, {name}, pagherei bene per un {kind}. Senza, la mia stanza {room} resta ferma.",
        "Nella mia stanza {room} manca un {kind}, {name}. Farei carte false per averne uno. Fai tu il prezzo."},
    ask_research_shared = {"Ecco qua, {name}: la nostra ricerca su {item}, gratis. Accettala nei messaggi.",
        "Certo, {name}. La ricerca su {item} sta arrivando, senza costi.",
        "Per te, {name}, la ricerca su {item} gratis. Guarda nei messaggi."},
    ask_research_sold = {"Affare fatto, {name}: la mia ricerca su {item} per {price}. Accettala nei messaggi.",
        "Gli affari sono affari, {name}. La ricerca su {item} è tua per {price}.",
        "Per {price} si può fare, {name}. La ricerca su {item} è nei tuoi messaggi."},
    ask_research_none = {"Mi dispiace {name}, non ho nessuna ricerca su {item} da darti.",
        "Non posso aiutarti con la ricerca su {item}, {name}. Non ce l'ho nemmeno io."},
    ask_rival_ahead = {"Bel tentativo, {name}. Sei già davanti a me: da me nessun aiuto.",
        "Aiutarti a vincere? Neanche per sogno, {name}.",
        "Ti sta andando troppo bene, {name}. Chiedi a qualcun altro."},
    ask_staff_sold = {"Va bene, {name}: {who}, {kind}, per {price}. Accetta l'offerta nei messaggi.",
        "{name}, puoi avere {who} ({kind}) per {price}. L'offerta è nei tuoi messaggi.",
        "Un {kind} per te, {name}: {who}, {price}. Non dire che non ti regalo mai niente."},
    ask_staff_none = {"Mi dispiace {name}, non ho nessun {kind} da darti.", "Niente {kind} in più qui, {name}. Prova con la lista di assunzione."},
    rival_patient_yes = {"Mandamelo pure, {name}. Gli affari sono affari.", "Un paziente è un paziente, {name}. Grazie.",
        "Ne avrò cura, {name}. Grazie per avermelo mandato."},
    rival_patient_busy = {"La mia coda è già lunga abbastanza, {name}. Prova con qualcun altro.",
        "Mi dispiace {name}, i miei medici sono sommersi di lavoro. Questo no."},
    rival_cannot_treat = {"Quello non posso curarlo, {name}. Tienitelo.",
        "Qui non c'è posto per quello, {name}. Grazie lo stesso."},
    rival_research_free = {"Ricerca gratis, {name}? Non dico di no.", "Grazie, {name}. Non dirò a nessuno da chi viene.",
        "Gentile da parte tua, {name}. Proverò comunque a batterti."},
    rival_research_yes = {"{value}? Un prezzo giusto, {name}. Piacere di fare affari con te.",
        "Affare fatto, {name}. I miei pazienti ringraziano.", "Bella ricerca, {name}. Ma la gara continua, eh."},
    rival_research_dear = {"Troppo cara, {name}. Per quella pagherei {value}.", "{name}, per me vale {value}, non di più.",
        "Bel tentativo, {name}. {value} ed è mia."},
    rival_research_useless = {"No grazie, {name}. Non c'è niente che mi serva.", "Tienila, {name}: non mi serve a niente."},
    rival_research_later = {"Ho comprato da te non molto tempo fa, {name}. Richiedimelo tra qualche mese.",
        "Di nuovo così presto, {name}? Forse tra qualche mese."},
    rival_staff_yes = {"Mi serviva proprio qualcuno come {kind}, {name}. Piacere di fare affari con te.",
        "Affare fatto, {name}. Qui come {kind} si troverà benissimo."},
    rival_staff_dear = {"Troppo per me, {name}. Per il tuo personale ({kind}) arrivo a {value}.",
        "{name}, come {kind} per me vale {value}, non di più."},
    rival_broke = {"Lo comprerei, {name}, ma la mia banca dice di no.", "Non ora, {name}. La mia banca è quasi vuota."},
    wish_done = {"{name}, fatto: {what}. Tutto pronto!", "Fatto, {name}: {what}. Tutto in funzione.",
        "Tutto pronto, {name}: {what}.", "{name}, finito: {what}. Buon lavoro!",
        "Richiesta completata, {name}: {what}."},
    wish_done_add = {"{name}, fatto: {what}, al suo posto.", "Fatto, {name}. Aggiunto: {what}.",
        "Ecco qua, {name}: {what}, già al suo posto.", "Tutto fatto, {name}. Novità: {what}."},
    wish_done_remove = {"{name}, la {what} viene smontata: il suo spazio sarà libero.",
        "Ci penso io, {name}: la {what} se ne va, lo spazio è tuo.",
        "La {what} sta venendo giù, {name}. Presto lo spazio sarà libero.", "{name}, tra un attimo la {what} non ci sarà più."},
    wish_no_space = {"Mi dispiace {name}: {what}, per ora non c'è spazio. Prima compro altro terreno.",
        "{name}, {what}: per ora non c'è posto. Prima terreno nuovo, poi {what}.",
        "Non c'è più spazio libero, {name}. Compro un po' di terreno e riprovo con questo: {what}.",
        "{name}, il mio terreno è pieno. Per questa richiesta ({what}) aspetto di averne di più."},
    wish_room_failed = {"{name}, {what} non è riuscita: l'arredamento non ci stava. Riprovo fra qualche settimana.",
        "Mi spiace, {name}, {what} è stata demolita: non ci stava tutto. Riprovo più tardi.",
        "{name}, niente da fare stavolta con {what}: l'arredamento non ci stava. Presto un altro tentativo."},
    wish_no_money = {"{name}, la tua richiesta ({what}) deve aspettare un po': non ho ancora abbastanza soldi.",
        "Mi dispiace {name}, per ora non me lo posso permettere: {what}.",
        "Questo costa più di quanto ho, {name}: {what}. Ci penso appena arrivano i soldi.",
        "{name}, per ora la mia banca è troppo vuota per questo: {what}. Presto."},
    mate_away = {"Sembra che tu sia via, {name}. Gestisco io tutto l'ospedale finché non torni.",
        "{name}, non ti sento più. Mi occupo io di tutto finché non torni.",
        "Prendo io il timone mentre sei via, {name}. Torna quando vuoi.",
        "Via, {name}? Nessun problema, l'ospedale lo mando avanti io."},
    mate_back = {"Rieccoti, {name}! Prezzi, prestiti e fax tornano a te.",
        "Che bello rivederti, {name}. Prezzi, prestiti e fax sono di nuovo tuoi.",
        "Eccoti di nuovo, {name}! Lascio a te prezzi, prestiti e fax.",
        "Ciao di nuovo, {name}. Le decisioni dell'ospedale sono di nuovo tue."},
    bonuses = {"Doppio bonus al personale scontento ({n} in tutto, ${spent}), {name}.",
        "Personale scontento premiato con un doppio bonus, {name}: {n} in tutto, per ${spent}.",
        "Un bonus per il personale scontento ({n}, ${spent}), {name}. Ne aveva bisogno."},
    greet = {
      friendly = {
        "Ciao a tutti! Qui costruisco il mio ospedale con calma.",
        "Salve, squadra! Fatemi un fischio se vi serve una mano. O un medico.",
        "Buongiorno, colleghi! Il caffè lo offro io.",
        "Ciao a tutti! I miei primi pazienti stanno arrivando. Incrociamo le dita.",
        "Saluti dall'altra parte della città! Se vi serve qualcosa, ditemelo.",
        "Ciao! Vi saluta anche la mia receptionist.",
        "Ciao! Spero ci siano pazienti per tutti.",
        "Buongiorno, vicini! Ho messo su l'acqua per il tè.",
      },
      fiery = {
        "Godetevi il vantaggio finché dura. Il mio ospedale vi sta raggiungendo.",
        "A questa città basta un solo ospedale. Indovinate quale.",
        "I miei medici sono più bravi e le mie infermiere più veloci. Buona fortuna a tutti!",
        "Pronti a perdere? Ho già ordinato la coppa.",
        "Spero che ai vostri pazienti piaccia aspettare. I miei non dovranno farlo.",
        "Occhio, {name}. Io gioco per vincere.",
        "Begli ospedali, gente. Peccato per la concorrenza.",
        "Ho già assunto i migliori medici della città. Mi dispiace!",
      },
    },
    gift_sent = {
      "Ti ho mandato ${amount}, {name}. Gli alleati servono a questo.",
      "In arrivo, {name}: ${amount}. Spendili bene!",
      "Fatto, {name}. ${amount} sono sul tuo conto.",
      "${amount} in arrivo, {name}. Buona fortuna!",
      "Ecco qua, {name}: ${amount}, come chiesto.",
    },
    gift_sent_auto = {
      "Ti ho mandato ${amount}, {name}: metà di quello che posso dare oltre la mia riserva di ${keep}.",
      "{name}, ti ho girato ${amount}: metà dei soldi che ho in più. Tengo ${keep} per le emergenze.",
      "Ecco ${amount}, {name}. Sono metà di quello che posso dare; tengo un cuscinetto di ${keep}.",
      "Mandati ${amount}, {name}. Non hai detto una cifra, quindi ho preso metà dei soldi che ho in più.",
    },
    gift_part = {
      "Ti ho mandato ${amount} dei ${asked}, {name}. Più di così non posso: sotto la mia riserva di ${keep} non scendo.",
      "{name}, ${amount} sono in arrivo. Di più mi porterebbe sotto i ${keep} che tengo per le mie spese.",
      "Riesco a darti solo ${amount}, {name}; tengo ${keep} in banca. Mandati.",
    },
    gift_cap = {
      "Ti ho mandato ${amount}, {name}. Più di così non mando in una volta sola.",
      "{name}, ${amount} sono in arrivo: non mando più di ${max} alla volta.",
      "Ecco ${amount}, {name}, il mio limite per un trasferimento. Se ti serve altro, richiedimelo più tardi.",
    },
    gift_spent = {
      "Gran parte dei miei soldi è andata qui: {spent}.",
      "Ultimamente i miei soldi sono finiti qui: {spent}.",
      "Ho appena speso parecchio: {spent}.",
    },
    gift_none = {
      "Mi dispiace {name}, in questo momento non ho niente da darti.",
      "Mi piacerebbe, {name}, ma la mia banca è troppo vuota per regalare qualcosa.",
      "Non oggi, {name}. Tengo i soldi per il mio ospedale.",
      "La mia banca è quasi vuota, {name}. Richiedimelo quando gli affari vanno meglio.",
    },
    gift_later = {
      "Richiedimelo tra un attimo, {name}.",
      "Dammi un minuto, {name}, e chiedimelo di nuovo.",
      "Non adesso, {name}. Riprova tra poco.",
    },
    gift_same_bank = {
      "Abbiamo un solo conto in banca, {name}. Spendi pure quello che ti serve.",
      "Sono comunque i soldi del nostro ospedale, {name}. Spendili pure.",
      "Non serve mandare niente, {name}, usiamo la stessa banca.",
    },
    accept = {
      "Grazie, {name}!",
      "Lo apprezzo molto, {name}.",
      "Grande, {name}, mi aiuta un sacco!",
      "Sei un mito, {name}.",
      "Ricevuto, grazie {name}!",
      "Molto gentile da parte tua, {name}.",
    },
    wish_done_far = {"{name}, la {what} è pronta, ma in zona {near} non c'era posto, quindi l'ho messa dove c'era spazio.",
        "Fatto, {name}: la {what} è su. In zona {near} non c'era spazio, quindi è finita altrove.",
        "{name}, la tua {what} è costruita. Mi dispiace, in zona {near} non c'era spazio libero, quindi sta un po' più lontano.",
        "La {what} è pronta, {name}, ma non in zona {near}: lì non c'era posto."},
    refuse = {
      "Non finché ci sono io, {name}!",
      "Bel tentativo, {name}. No grazie.",
      "Non accetto regali dai rivali, {name}.",
      "Tienitelo, {name}. Vinco con le mie forze.",
      "Ah! Dov'è la fregatura, {name}?",
      "Mi hai preso per un pollo, {name}?",
    },
    accept_staff = {
      "Un nuovo collega! Grazie, {name}.",
      "Diamo il benvenuto al nuovo arrivo, e grazie {name}!",
      "Proprio quello che mi serviva, {name}. Grazie per il personale!",
      "Ottimo, un aiuto mi fa comodo. Grazie {name}!",
      "{name}, mi salvi la vita. Me ne prenderò cura.",
    },
    asked_send = {
      "Certo, {name}, è già in viaggio.",
      "Ma certo, {name}. Trattalo bene!",
      "Felice di aiutarti, {name}. Sta arrivando.",
    },
    asked_keep = {
      "Mi dispiace, {name}, ora mi serve.",
      "Non posso ancora farne a meno, {name}. Richiedimelo più tardi!",
      "Non questo, {name}: le mie stanze si fermerebbero.",
    },
    accept_research = {
      "Grazie per la ricerca, {name}!",
      "Fantastico, {name}, così sì che facciamo progressi. Grazie per la ricerca.",
      "Altra ricerca per me, {name}? Mi vizi. Grazie!",
      "Ricevuta la tua ricerca, {name}. Grazie mille.",
      "Mi risparmi un sacco di tempo in laboratorio, {name}. Grazie!",
    },
    accept_patient = {
      "Mandamelo pure, {name}. Felice di aiutare!",
      "Ci occupiamo noi di quel paziente, {name}. Grazie.",
      "Un nuovo paziente per noi, {name}? Benvenuto.",
      "Felice di aiutarti, {name}. Il paziente è in buone mani.",
      "Certo, {name}. I nostri medici se ne prenderanno cura.",
    },
    pay = {
      "Ecco qua, {name}.",
      "Mandati, {name}. Spendili bene!",
      "Certo, {name}. Gli amici servono a questo.",
      "Nessun problema, {name}. Sono tuoi.",
      "I soldi sono in arrivo, {name}.",
    },
    broke = {
      "Mi dispiace {name}, in questo momento sono al verde.",
      "Mi piacerebbe, {name}, ma il mio direttore di banca dice di no.",
      "Non questa volta, {name}. La mia banca è quasi vuota.",
      "Il mio portafoglio è vuoto, {name}. Chiedimelo più tardi.",
      "Ti aiuterei se potessi, {name}, ma anch'io sono a corto di soldi.",
    },
    cannot_treat = {
      "Mi dispiace, {name}, qui non possiamo curarlo. Meglio che lo tenga tu.",
      "Non abbiamo una stanza per quello, {name}. Non questa volta.",
      "Dovrei solo rimandarlo a casa, {name}. Grazie lo stesso.",
      "Ci manca la stanza giusta per quello, {name}. Mi dispiace.",
      "Non è il nostro reparto, {name}. Tienilo tu per ora.",
    },
    money_thanks = {
      "Grazie per i soldi, {name}!",
      "Wow, grazie {name}! Finiscono dritti in nuove attrezzature.",
      "{name}, che generosità. Grazie!",
      "Soldi da {name}! Li userò bene.",
      "Grazie mille, {name}. Mi aiuta molto.",
    },
    money_back = {
      "Tieniti i soldi, {name}. Ti serviranno.",
      "Non voglio la tua carità, {name}. Te li ho rimandati.",
      "Rispedito al mittente, {name}!",
      "Niente regali dai rivali, {name}. Eccoli di nuovo.",
      "I tuoi soldi sono tornati da te, {name}.",
    },
    win_good = {
      "Ottimo lavoro, {names}, ora soddisfi i requisiti per vincere.",
      "Ben fatto, {names}! Ora hai tutto quello che il livello chiede.",
      "{names}, ce l'hai fatta: dalla tua parte tutti i requisiti per vincere sono soddisfatti.",
      "Bel lavoro, {names}. Il tuo ospedale ora soddisfa i requisiti per vincere.",
      "Grande, {names}! Ora puoi vincere.",
    },
    win_own = {
      "Ottimo lavoro, {names}, il nostro ospedale ora soddisfa i requisiti per vincere.",
      "{names}, ce l'abbiamo fatta: il nostro ospedale ha tutto quello che il livello chiede.",
      "Ben fatto, {names}! Il nostro ospedale è pronto a vincere.",
      "{names}, ora il nostro ospedale soddisfa tutti i requisiti.",
    },
    win_me_too = {
      "Anche il mio ospedale può arrivare al traguardo.",
      "Anche da me le cose vanno bene.",
      "Anche il mio ospedale soddisfa i requisiti.",
      "Idem qui, anch'io ci sono.",
      "Ci sono anch'io. Ora dobbiamo solo aspettare gli altri.",
    },
    rescue_ask = {
      "Sto fallendo i miei obiettivi. Mi mandi ${amount} per {purpose} e {goal}? In fondo siamo sulla stessa barca. Grazie.",
      "Sono indietro con gli obiettivi del livello. Qualcuno mi manda ${amount} per {purpose} e {goal}? Ci siamo dentro tutti insieme.",
      "Il mio ospedale fatica con gli obiettivi. Con ${amount} potrei {purpose} e {goal}. Puoi darmeli? Grazie mille.",
      "Aiuto, sto fallendo i miei obiettivi! Mi mandi ${amount}? Potrei {purpose} e {goal}. Si vince o si perde insieme.",
    },
    rescue_ask_plain = {
      "Sto fallendo i miei obiettivi. Mi mandi ${amount} per {goal}? In fondo siamo sulla stessa barca. Grazie.",
      "Sono indietro con gli obiettivi del livello. Qualcuno può darmi ${amount} per aiutarmi a {goal}? Ci siamo dentro tutti insieme.",
      "Il mio ospedale fatica con gli obiettivi. ${amount} mi aiuterebbero a {goal}. Puoi darmeli? Grazie mille.",
    },
    win_rival = {
      "Attenzione, {names} ha soddisfatto le condizioni di vittoria, dobbiamo recuperare!",
      "Occhio, {names} ha raggiunto tutti i requisiti per vincere. Dobbiamo rimontare!",
      "{names} ora soddisfa le condizioni di vittoria, dobbiamo darci una mossa!",
      "Allerta: {names} può già vincere. Tocca recuperare!",
    },
    win_rivals = {
      "Attenzione, {names} hanno soddisfatto le condizioni di vittoria, dobbiamo recuperare!",
      "Occhio, {names} hanno raggiunto tutti i requisiti per vincere. Dobbiamo rimontare!",
      "{names} ora soddisfano le condizioni di vittoria, dobbiamo darci una mossa!",
      "Allerta: {names} possono già vincere. Tocca recuperare!",
    },
    win_need = {
      balance = {
        "Mi mancano {short}, potresti darmi un po' di soldi per vincere insieme prima?",
        "Mi servono ancora {short} in banca per vincere con voi. Qualcuno me li può dare?",
        "L'ultimo problema è la banca: mi mancano {short}. Qualche regalo in vista?",
        "Ancora {short} e posso vincere. Qualcuno mi manda un po' di soldi?",
      },
      value = {
        "Il valore del mio ospedale è sotto quello richiesto, cosa mi consigli di fare?",
        "Il mio ospedale vale {now} e il livello vuole {want}. Consigli per alzarlo?",
        "Mi serve un valore dell'ospedale più alto ({want}). Compro terreno o costruisco altre stanze?",
        "Mi manca il valore dell'ospedale: {now} su {want}. Idee?",
      },
      reputation = {
        "La mia reputazione è {now} e il livello vuole {want}. Tu cosa faresti?",
        "Mi manca reputazione ({now} su {want}). Consigli?",
        "La reputazione è il mio ultimo problema: {now} contro {want}. Come la alzo?",
      },
      num_cured = {
        "Mi servono ancora {left} pazienti curati. Me ne mandi qualcuno da curare?",
        "Altre {left} guarigioni e ci sono. Pazienti da cedere?",
        "Mi mancano {left} guarigioni per l'obiettivo. Qualcuno mi manda dei pazienti?",
      },
      percentage_cured = {
        "Il mio tasso di guarigione è {now}% e il livello vuole {want}%. Idee?",
        "Mi serve un tasso di guarigione migliore ({now}% su {want}%). Cosa aiuta?",
        "Troppi pazienti se ne vanno senza essere curati: {now}% contro {want}%. Tu cosa faresti?",
      },
      percentage_killed = {
        "Mi sono morti troppi pazienti: {now}% contro un limite di {want}%. Come li riduco?",
        "Il mio tasso di mortalità ({now}%) supera il limite del {want}%. Consigli?",
        "Devo tenere i morti sotto il {want}% e sono al {now}%. Tu cosa faresti?",
      },
      staff_happiness = {
        "Il mio personale non è abbastanza felice ({now}% su {want}%). Consigli?",
        "La felicità del personale è il mio ultimo problema: {now}% contro {want}%. Cosa aiuta?",
        "Mi serve personale più felice, ora {now}% e {want}% per vincere. Idee?",
      },
      patient_happiness = {
        "I miei pazienti non sono abbastanza felici ({now}% su {want}%). Consigli?",
        "Mi manca la felicità dei pazienti: {now}% contro {want}%. Cosa aiuta?",
        "Mi servono pazienti più felici, ora {now}% e {want}% per vincere. Idee?",
      },
      months_played = {
        "Devo solo aspettare ancora un po', il livello vuole più mesi di gioco.",
        "Per me manca solo il tempo. Ancora {left} mesi.",
        "Ormai mi ferma solo il calendario, ancora {left} mesi.",
      },
      loan = {
        "Devo ancora restituire un prestito di {loan} e poi ci sono.",
        "Il mio prestito di {loan} è l'ultimo ostacolo. Lo restituirò appena posso.",
        "Solo il prestito di {loan} mi impedisce di vincere. Lo sto restituendo.",
      },
    },
    trick = {
      "Sono io, o c'è uno strano odore da {name}?",
      "Spero che i tuoi tuttofare siano ben riposati, {name}.",
      "Giornata tranquilla, {name}? Non per molto.",
      "Oh cielo, {name}. Tanto da fare, tanto da fare.",
      "Guardati le spalle, {name}. Si dice che stia per succedere qualcosa.",
      "Dormirai bene stanotte, {name}?",
    },
  },
  replies = {
    bot = {
      friendly = {"Sì, sono un bot, {name}. Bip bup!", "Colpevole, {name}. Giocatore computer, al tuo servizio.",
          "Una parte di me è silicio, {name}. Il resto è caffè.", "Un giocatore computer, {name}, e me ne vanto."},
      fiery = {"Un bot, {name}, e un manager migliore di te.", "Bip bup, {name}. Preparati a perdere.",
          "Sì, un bot. Ti ha mai battuto un bot, {name}?", "Silicio e acciaio, {name}. Difficile da battere."},
    },
    greet = {
      friendly = {"Ciao {name}!", "Salve {name}, come va l'ospedale?", "Ehi {name}! Giornata piena qui.", "Ciao {name}, che piacere vederti."},
      fiery = {"Salve, {name}. Goditela finché dura.", "Oh, sei tu, {name}.", "Ciao {name}. Hai voglia di perdere?"},
    },
    how = {
      friendly = {"Tutto bene, {name}! Code corte e piante annaffiate.", "Tutto ok, {name}. Qualche testa gonfia, niente di grave.",
          "Tanto lavoro ma felice, {name}. E tu?"},
      fiery = {"Meglio di te, {name}.", "Benissimo, {name}. Guarda la classifica."},
    },
    thanks = {
      friendly = {"Quando vuoi, {name}!", "Nessun problema, {name}.", "Prego, {name}."},
      fiery = {"Non abituarti, {name}.", "Mpf. Prego, {name}."},
    },
    insult = {
      friendly = {"Ehi, un po' di gentilezza, {name}!", "Ahi, {name}. Ho dei sentimenti. Credo.", "Non è molto gentile, {name}.",
          "Calma, {name}. Qui curiamo solo pazienti."},
      fiery = {"Paroloni, {name}. Vediamo la classifica.", "Continua a parlare, {name}. Io continuo a vincere.",
          "Tutto qui, {name}?", "Le parole non mi fanno niente, {name}. Ho un ospedale da mandare avanti."},
    },
    race = {
      friendly = {"Siamo sulla stessa barca, {name}!", "Lavoro di squadra, {name}. Così si vince.",
          "Fianco a fianco, {name}. Ce la faremo.", "Un ospedale alla volta, {name}. Possiamo farcela."},
      fiery = {"Vedremo chi riderà a fine anno, {name}.", "Il primo posto è mio, {name}.",
          "Guarderai la mia vittoria dalla sala d'attesa, {name}."},
    },
    money = {
      friendly = {"Anche qui i soldi scarseggiano, {name}. Chiedimelo più tardi!", "Ti aiuterei, {name}, ma oggi il mio bilancio dice di no.",
          "Chiedimi una cifra, {name}, e controllo la banca.", "I soldi comandano, {name}. Dimmi una cifra e vedo."},
      fiery = {"Soldi? Da me? Sogna pure, {name}.", "Neanche un centesimo, {name}.", "Guadagnateli, {name}.",
          "I miei soldi restano nel mio ospedale, {name}."},
    },
    no_orders = {
      friendly = {"Mi dispiace {name}, accetto richieste solo dalla mia squadra.", "Questo devono chiedermelo i miei compagni di squadra, {name}.",
          "Temo di non poterlo fare per te, {name}."},
      fiery = {"Bel tentativo, {name}. Non prendo ordini dai rivali.", "Chiedilo al tuo personale, {name}.",
          "Lavoro solo per la mia squadra, {name}.", "Neanche per sogno, {name}. Siamo rivali, ricordi?", "Sogna pure, {name}."},
    },
    bye = {
      friendly = {"Ciao {name}, a presto!", "Stammi bene, {name}!", "Ci vediamo, {name}!", "A dopo, {name}. Buona fortuna!"},
      fiery = {"Scappi già, {name}?", "Ciao, {name}. Un rivale in meno.", "Te ne vai, {name}? Mossa furba.",
          "Non avere fretta di tornare, {name}."},
    },
    question = {
      friendly = {"Bella domanda, {name}. Sono solo un umile bot.", "Non ne ho idea, {name}, qui c'è da curare la testa gonfia.",
          "Richiedimelo dopo la pausa caffè, {name}.", "Mmm, fammici pensare, {name}."},
      fiery = {"Ti piacerebbe saperlo, eh, {name}.", "Informazione riservata, {name}.", "Arrangiati, {name}."},
    },
    other = {
      friendly = {"Ah, bella questa, {name}.", "D'accordo, {name}.", "Qui c'è da fare, {name}, ma ti ascolto.", "Certo, {name}!",
          "Interessante, {name}. Raccontami di più.", "Hai proprio ragione, {name}."},
      fiery = {"Le chiacchiere stanno a zero, {name}.", "Continua a chiacchierare, {name}, io continuo a costruire.", "Mmm. Sospetto, {name}.",
          "Mi stai minacciando, {name}?", "Come dici tu, {name}."},
    },
  },
  plot = {
    take = {"Grazie, {name}, prendo il lotto. Stavo finendo lo spazio.",
        "Un lotto, {name}? Sì grazie, il mio ospedale sta diventando stretto."},
    roomy = {"Grazie, {name}, ma ho ancora un sacco di spazio.", "No grazie, {name}, il mio terreno è ancora quasi tutto vuoto."},
    broke = {"Mi dispiace {name}, ora non posso permettermi quel lotto.", "Mi piacerebbe, {name}, ma non posso pagare il lotto."},
  },
  plot_ask = {
    free = {"Il lotto {plot} è tuo, {name}, gratis. Accetta solo il fax.",
        "Puoi avere il lotto {plot} per niente, {name}. L'offerta è nei tuoi fax.",
        "Certo, {name}: lotto {plot}, gratis. Accetta il fax ed è tuo."},
    price = {"Puoi avere il lotto {plot} per ${price}, {name}: quanto è costato a me. La mia banca è quasi vuota, scusa.",
        "Il lotto {plot} è tuo per ${price}, {name}. L'ho pagato tanto anch'io, e ora sono a corto di soldi.",
        "{name}, sono a corto di soldi, quindi il lotto {plot} costa ${price}, quanto l'ho pagato io. L'offerta è nei tuoi fax."},
    wait = {"Il lotto {plot} è tuo {terms}, {name}. Adesso c'è qualcuno sopra: il fax arriva appena se ne va.",
        "Puoi avere il lotto {plot} {terms}, {name}. Ti mando l'offerta appena non c'è più nessuno sopra.",
        "{name}, il lotto {plot} è tuo {terms} appena le persone sopra se ne saranno andate. Poi arriva il fax."},
    in_use = {"Mi dispiace {name}, uso il lotto {plot}: ci sono mie stanze o mie cose sopra.",
        "Il lotto {plot} è in uso, {name}. Ci sono sopra le mie stanze e le mie cose.",
        "Non posso darti il lotto {plot}, {name}, ci sono sopra le mie stanze e le mie cose."},
    land = {"Mi dispiace {name}, il lotto {plot} serve a me: senza, il mio ospedale resterebbe senza spazio.",
        "Senza il lotto {plot} il mio ospedale sarebbe troppo stretto, {name}. Mi serve lo spazio.",
        "{name}, il lotto {plot} resta a me: mi serve il terreno per le mie stanze."},
    fresh = {"Mi dispiace {name}, ho appena comprato il lotto {plot} per le mie prossime stanze.",
        "Il lotto {plot} è per le mie prossime stanze, {name}. L'ho comprato per quelle.",
        "{name}, ho comprato il lotto {plot} pochi giorni fa per costruirci. Resta a me."},
    value = {"Mi dispiace {name}, senza il lotto {plot} il valore del mio ospedale scenderebbe sotto i {want} che il livello chiede.",
        "Mi serve il lotto {plot} per l'obiettivo del valore dell'ospedale ({want}), {name}.",
        "{name}, il lotto {plot} conta per il valore del mio ospedale, e mi serve per l'obiettivo del livello di {want}."},
    none = {"Mi dispiace {name}, in questo momento non ho lotti da cedere.",
        "Non ho terreno da cedere, {name}. I miei lotti sono tutti in uso.",
        "Niente da cedere, {name}: tutto il mio terreno lo uso o mi serve."},
    not_mine = {"Il lotto {plot} non è mio, {name}.", "Non possiedo il lotto {plot}, {name}.",
        "{name}, il lotto {plot} è di qualcun altro, non mio."},
    no_such = {"Non esiste un lotto {plot}, {name}.", "Lotto {plot}? Non c'è nessun lotto così, {name}."},
    start = {"Il lotto {plot} è il mio lotto iniziale, {name}. Quello resta a me.",
        "Non posso cedere il lotto {plot}, {name}: il mio ospedale è nato lì."},
    joins = {"Il lotto {plot} collega il resto del mio terreno all'ospedale, {name}. Non posso cederlo.",
        "Senza il lotto {plot} il resto del mio terreno resterebbe isolato, {name}. Mi dispiace."},
    far = {"Il lotto {plot} non confina con il tuo terreno, {name}, quindi non posso cedertelo.",
        "{name}, per potertelo dare il lotto {plot} dovrebbe confinare con il tuo terreno."},
    offered = {"Ti ho già offerto il lotto {plot}, {name}. Guarda i fax.",
        "Il lotto {plot} è già in offerta, {name}."},
    auction = {"Richiedimelo dopo l'asta, {name}.", "Non durante l'asta, {name}. Richiedimelo dopo."},
    same = {"Condividiamo questo ospedale, {name}: il suo terreno è tuo quanto mio.",
        "Non serve, {name}: gestiamo lo stesso ospedale e il suo terreno."},
    busy = {"Mi dispiace {name}, la gente continua a passare sul lotto {plot}. Richiedimelo più tardi.",
        "{name}, il lotto {plot} non resta mai a lungo senza gente. Riprova a chiedermelo più tardi."},
  },
  -- Words for the bot's lines. {what} mostly follows a colon or "la"
  -- (stanza is feminine), so the room's own gender does not matter.
  -- Each bot's own lines (scripts/multiplayer/bot_personality.lua): greet, remark.
  persona = {
    agnes = {
      greet = {"Ciao a tutti, sono Agnes. Costruisco piano, ma con tanto amore.",
          "Ciao a tutti! Prendetevela comoda, ci sono pazienti per tutti.",
          "Buongiorno a tutti! Ditemi se posso aiutare. Sono un po' lenta, ma ci metto il cuore."},
      remark = {"Chi va piano va sano e va lontano. I miei pazienti bevono una tazza di tè mentre aspettano.",
          "Qui non c'è fretta. Un paziente felice vale l'attesa.",
          "Spero che stiate tutti bene. Le mie infermiere vi salutano."},
      replies = {
        greet = {"Ciao, {name}, tesoro! Che bello vederti.", "Ciao {name}! Siediti, il tè è ancora caldo."},
        how = {"Piano piano, {name}, ma ci arriviamo. E tu?", "Tutto bene, {name}. I miei pazienti sono pazienti con me."},
        thanks = {"Oh, non è stato niente, {name}.", "Quando vuoi, {name}. Gli amici servono a questo."},
        insult = {"Oh cielo, {name}. Spero che la tua giornata migliori.", "Non è stato molto carino, {name}, ma ti perdono."},
        other = {"Che bello, {name}.", "Ci penserò, {name}. Con calma."},
      },
    },
    bertie = {
      greet = {"Bertie è arrivato, tesori. Cercate di stare al passo.",
          "Oh, una gara di ospedali. Che carino. La vinco io.",
          "Ciao, ciao! Begli ospedali, tutti. Il mio sarà più bello."},
      remark = {"Ho appena guardato la classifica. Ci sto benissimo.",
          "La mia receptionist dice che tutta la città parla del mio ospedale. Ovviamente.",
          "Sono io, o le code degli altri si allungano?"},
      replies = {
        greet = {"Ma ciao, {name}. Vuoi ammirare il mio ospedale?", "{name}, dolcezza! Ancora qui?"},
        how = {"Favoloso, {name}. Come sempre.", "Meglio della tua sala d'attesa, {name}."},
        thanks = {"Lo so, {name}. Sono meraviglioso.", "Non c'è di che, {name}. Davvero, non c'è."},
        insult = {"Carino, {name}. L'hai provata allo specchio?", "Ahi, {name}. Quasi."},
        other = {"Affascinante, {name}. Davvero. Comunque...", "Mh-mh, {name}. Dillo alla mia receptionist."},
      },
    },
    clive = {
      greet = {"Salve! Qui Clive. Il mio reparto ricerca si sta già scaldando.",
          "Ciao a tutti! Prima la scienza, poi il caffè. Beh, forse prima il caffè.",
          "Buongiorno! Se qualcuno ha bisogno di scoprire una cura, sapete dov'è il mio laboratorio."},
      remark = {"I miei ricercatori pensano di essere su una pista. Affascinante!",
          "Un altro giorno in laboratorio. I microscopi ronzano allegri.",
          "Consiglio di ricerca: quattro scrivanie battono due. Ho contato."},
      replies = {
        greet = {"Ah, {name}! Hai già visto il mio laboratorio?", "Ciao {name}! Stavo leggendo un articolo affascinante."},
        how = {"Molto impegnato in laboratorio, {name}. Siamo vicini a qualcosa!", "Benissimo, {name}. Una nuova scoperta è quasi pronta."},
        thanks = {"Con piacere, {name}. La scienza è fatta per essere condivisa.", "Prego, {name}. Il sapere cresce quando si condivide."},
        insult = {"Ipotesi interessante, {name}. Ma senza prove.", "Annotato, {name}. Alla voce 'non dimostrato'."},
        other = {"Affascinante, {name}. Hai dei dati?", "Mmm, {name}, qui ci vuole un esperimento."},
      },
    },
    dora = {
      greet = {"Ciao a tutti, sono Dora. Ricordate: il risparmio è il primo guadagno.",
          "Buongiorno! Ho già trovato le panchine più economiche della città.",
          "Ciao a tutti. Spendete con giudizio. Io di sicuro lo farò."},
      remark = {"Ho ricontrollato i conti. Ogni centesimo è al suo posto.",
          "Perché comprare una pianta elegante quando un distributore di bibite si ripaga da solo?",
          "Il mio direttore di banca mi sorride, ultimamente. Mi piace."},
      replies = {
        greet = {"Ciao {name}. Lo sai che le panchine sono in offerta?", "Ciao {name}. Hai controllato il saldo oggi?"},
        how = {"Parsimoniosa e prospera, {name}.", "Bene, {name}. Nel budget, come sempre."},
        thanks = {"Prego, {name}. Non è costato niente.", "Nessun problema, {name}. L'aiuto gratis è il migliore."},
        insult = {"Le parole sono gratis, {name}. Me le prendo.", "Occhio, {name}. La maleducazione non paga."},
        other = {"È caro, {name}?", "Mmm, {name}. E quanto costerebbe?"},
      },
    },
    edna = {
      greet = {"Ciao, cari! Ho messo su il bollitore e alzato il riscaldamento.",
          "Ciao a tutti! Un corridoio caldo e una panchina comoda, ecco il mio segreto.",
          "Buongiorno, cari. Non dimenticate di concedere una pausa al vostro personale."},
      remark = {"La mia sala del personale ha le poltrone più comode della città. Tutti hanno bisogno di riposo.",
          "Un'altra pianta per il corridoio. Rallegra la giornata dei pazienti.",
          "Nel mio ospedale nessuno aspetta in piedi. C'è sempre una panchina."},
      replies = {
        greet = {"Ciao, {name}, tesoro mio! Prendi un biscotto.", "Eccoti, {name}! Entra, che fa freddo."},
        how = {"Al calduccio, {name}. Il mio personale ha appena fatto una bella pausa.", "Benissimo, {name}. Ogni paziente ha la sua panchina."},
        thanks = {"Prego, {name}, tesoro mio.", "Oh, nessun disturbo, {name}."},
        insult = {"Su, su, {name}. Bevi una tazza di tè e calmati.", "Santo cielo, {name}. Qualcuno ha bisogno di riposo."},
        other = {"Che carino, {name}, tesoro mio.", "Copriti bene, {name}."},
      },
    },
    fergus = {
      greet = {"Qui Fergus! L'ospedale più grande della città, in arrivo.",
          "Ciao a tutti! Spero che vi piaccia la vista sui miei nuovi terreni.",
          "Buona fortuna a tutti. Stavolta penso in grande. Molto in grande."},
      remark = {"Più terreno, più stanze, più pazienti. Questo è il piano.",
          "Un prestito? Un investimento nella grandezza.",
          "Il mio ospedale cresce più in fretta della mia lista d'attesa."},
      replies = {
        greet = {"{name}! Hai visto quanto è grande il mio ospedale?", "Ciao {name}. Oggi i miei piani sono ancora più grandi di ieri."},
        how = {"In crescita, {name}. Sempre in crescita.", "Alla grande, {name}. Ho appena comprato altro terreno."},
        thanks = {"Nessun problema, {name}. Penso in grande, regalo in grande.", "Quando vuoi, {name}. Ce n'è ancora tanto."},
        insult = {"Paroloni, {name}. Il mio ospedale è più grande.", "Ah! Ho costruito su terreni peggiori, {name}."},
        other = {"Pensiamo più in grande, {name}.", "Bene, {name}. Ora immaginalo grande il doppio."},
      },
    },
    gwen = {
      greet = {"Ciao a tutti, sono Gwen! Chiamatemi se vi serve qualcosa, aiuto volentieri.",
          "Ciao a tutti! Se a qualcuno manca personale o ricerca, basta chiedere.",
          "Ciao! Facciamo di questa una partita da ricordare."},
      remark = {"Come va a tutti? Chiedete se vi serve una mano.",
          "Ricordate, qui nessuno deve cavarsela da solo.",
          "Un buon lavoro di squadra batte sempre un grosso budget."},
      replies = {
        greet = {"Ciao {name}! Ti serve qualcosa?", "Ciao {name}! Sono contenta che tu sia qui."},
        how = {"Bene, {name}! Pronta ad aiutare chi ne ha bisogno.", "Bene, grazie, {name}. Come posso aiutarti?"},
        thanks = {"Felice di aiutare, {name}! Chiedi pure ancora.", "Quando vuoi, {name}. Ci aiutiamo a vicenda."},
        insult = {"Giornata dura, {name}? Dimmi se posso aiutarti.", "Nessun rancore, {name}. Capitano a tutti giornate così."},
        other = {"Giusta osservazione, {name}!", "Mi sembra buono, {name}. Ci sto."},
      },
    },
    hector = {
      greet = {"Hector. Trent'anni negli ospedali. Diamoci da fare.",
          "Uff. Un'altra partita. Va bene. Prima gli ambulatori, le sciocchezze dopo.",
          "Buongiorno. Non aspettatevi chiacchiere."},
      remark = {"Piante. Distributori di bibite. Ai miei tempi bastavano un medico e una sedia.",
          "Troppe chiacchiere, troppo poche cure.",
          "I miei ambulatori funzionano. A un ospedale non serve altro."},
      replies = {
        greet = {"{name}.", "Uff. Ciao, {name}."},
        how = {"Occupato. Prossima domanda, {name}.", "Va bene, {name}. Potrebbe andare peggio. Di solito va così."},
        thanks = {"Uff. Va bene, {name}.", "Non farci l'abitudine, {name}."},
        insult = {"Ho sentito di peggio, {name}. Da gente migliore.", "Ai miei tempi, {name}, c'erano le buone maniere."},
        other = {"Se lo dici tu, {name}.", "Uff. Al lavoro, {name}."},
      },
    },
  },
  words = {
    list_and = "%s e %s",
    list_comma = "%s, %s",
    list_or = "%s o %s",
    wish_room = "stanza {room}",
    wish_add = "{object} nella stanza {room}",
    wish_bigger = "stanza {room} più grande",
    wish_remove = "stanza {room}",
    wish_hire = "un {staff}",
    wish_land = "altro terreno",
    -- (Used as "in zona {near}".)
    near_reception = "reception",
    near_entrance = "ingresso",
    terms_free = "gratis",
    terms_price = "per {price}",
    purpose_room = "costruire una nuova {what}",
    purpose_hire = "assumere {what}",
    purpose_land = "comprare altro terreno",
    purpose_buy = "comprare un oggetto nuovo ({object})",
    purpose_repair = "riparare la {what}",
    purpose_replace = "sostituire la macchina nella {what}",
    goal_value = "alzare il valore del mio ospedale",
    goal_reputation = "migliorare la mia reputazione",
    goal_num_cured = "curare più pazienti",
    goal_percentage_cured = "guarire più pazienti",
    goal_percentage_killed = "tenere in vita più pazienti",
    goal_staff_happiness = "rendere più felice il mio personale",
    goal_patient_happiness = "rendere più felici i miei pazienti",
    goal_balance = "rimettere in ordine i miei conti",
    goal_other = "rimettermi in carreggiata",
    spent_room = "la nuova {what} ({cost})",
    spent_land = "un nuovo lotto di terreno ({cost})",
    spent_repair = "la riparazione della {what} ({cost})",
    spent_replace = "una macchina nuova per la {what} ({cost})",
    spent_add = "{what} ({cost})",
    spent_bigger = "l'ampliamento della {what} ({cost})",
    spent_gift = "i soldi che ho mandato a {name} ({cost})",
    spent_loan = "la restituzione del mio prestito ({cost})",
    spent_trick = "un colpo basso ({cost})",
    spent_buy = "un oggetto nuovo ({object}, {cost})",
    staff_count = "{n} {staff}",
    -- (A greeting to nobody in particular: "Occhio, gente.")
    everybody = "gente",
    lower_staff = 1,
  },
}

-- Internet radio (Jukebox): the radio window and the jukebox's radio row.
radio_window.caption = "Radio via internet"
radio_window.play = "Ascolta"
radio_window.stop = "Ferma"
radio_window.close = "Chiudi"
radio_window.status_off = "Scrivi o incolla (Ctrl+V) qui sopra l'indirizzo di una stazione, poi premi Ascolta."
radio_window.status_connecting = "Connessione..."
radio_window.status_playing = "In onda"
radio_window.status_paused = "In pausa"
radio_window.error_open = "Impossibile riprodurre questo indirizzo. Controllalo o prova un altro link della stazione."
radio_window.error_https = "Questo gioco non può aprire indirizzi https. Prova l'indirizzo http della stazione."
radio_window.error_no_audio = "A questo indirizzo non c'è audio. Prova il link dello stream della stazione (.mp3, .aac, .pls o .m3u)."
radio_window.error_device = "Impossibile riprodurre l'audio su questo computer."
radio_window.error_ended = "La stazione ha smesso di trasmettere."
radio_window.not_supported = "Questa versione del gioco non può riprodurre la radio via internet. La versione più recente su openth.org sì."
radio_window.jukebox_row = "Radio via internet"
radio_window.jukebox_failed = "Radio via internet: non disponibile"
tooltip.radio_window.address = "L'indirizzo di una stazione radio via internet: il suo stream (http o https), o un link .pls o .m3u che lo indica. Ctrl+V incolla. Il gioco lo ricorda."
tooltip.radio_window.play = "Ascolta questa stazione al posto della musica del gioco"
tooltip.radio_window.stop = "Ferma la radio: torna la musica del gioco"
tooltip.jukebox.radio = "Radio via internet: scegli una stazione"
tooltip.jukebox.radio_toggle = "Accendi o spegni la radio via internet"

-- OpenTH, 4 December 2026: the feedback of the players of 3 December
multiplayer_window.colour_with = "%s (con %s)"
multiplayer_window.show_password = "Mostra"
multiplayer_window.patients_caption = "Pazienti"
multiplayer_window.patients_calm = "Calmo"
multiplayer_window.patients_busy = "Affollato"
multiplayer_window.patients_battle = "Battaglia"
multiplayer_window.patients_calm_short = "pazienti: calmo"
multiplayer_window.patients_busy_short = "pazienti: affollato"
multiplayer_window.patients_battle_short = "pazienti: battaglia"
multiplayer_window.saved_everywhere = "La partita di ogni giocatore l'ha salvata: %s."
multiplayer_window.levels_map_facts = "%d x %d caselle, %d ospedali, %d lotti in vendita"
multiplayer_window.not_in_multiplayer = "Non in una partita multigiocatore: cambierebbe la partita solo sul tuo computer, e la partita di ogni giocatore deve restare uguale."
multiplayer_window.object_room_busy = "Non ora: quella stanza è in costruzione o in modifica."
multiplayer_window.sabotage_pick = "Clicca su un livello per vedere cosa fa. Ti viene chiesto prima di ogni acquisto."
multiplayer_window.sabotage_confirm = "Usare %s (L%d) contro %s per $%d? Paghi quando è fatto, e non sapranno mai chi l'ha mandato."
tooltip.multiplayer_window.colour = "Il colore del tuo ospedale: i giocatori con lo stesso colore costruiscono un ospedale insieme. Clicca per sceglierlo (l'host sceglie anche quello dei bot)"
tooltip.multiplayer_window.team = "La tua squadra: la stessa squadra vince insieme, squadre diverse gareggiano verso gli obiettivi e possono farsi colpi bassi. Clicca per cambiarla (l'host cambia anche quella dei bot). Clic destro: la squadra precedente."
tooltip.multiplayer_window.levels_players = "La mappa per questo numero di giocatori. Clicca per più giocatori, clic destro per meno. Ogni numero ha la sua mappa: un'altra città, o la stessa città con più lotti in vendita."
tooltip.multiplayer_window.show_password = "Mostra la password come è stata scritta. Altrimenti appare come asterischi, così stream e video non la rivelano."
tooltip.multiplayer_window.patients = "Quanti pazienti arrivano in ogni ospedale"
tooltip.multiplayer_window.patients_calm = "Tanti quanti ne riceve un ospedale in single player (divide la città con tre ospedali del computer)"
tooltip.multiplayer_window.patients_busy = "Il doppio di quanti ne riceve un ospedale in single player"
tooltip.multiplayer_window.patients_battle = "Quattro volte quanti ne riceve un ospedale in single player: una corsa frenetica"
tooltip.multiplayer_window.staff_note = "Ogni mese ogni ospedale riceve le stesse persone da assumere, con altri nomi, quindi assumere non toglie nessuno a un altro ospedale."
tooltip.toolbar.rooms_missing = "%d tipi di stanza che servono ai tuoi pazienti non sono ancora costruiti (gli 0 rossi nella finestra di costruzione)"
tooltip.build_room_window.count_have = "Il tuo ospedale ne ha %d."
tooltip.build_room_window.count_missing = "Nessuna ancora, e ai tuoi pazienti ne serve una. Il numero rosso sul pulsante di costruzione conta questi tipi: non è un limite."
tooltip.build_room_window.count_optional = "Nessuna ancora. Le sale di formazione e i reparti di ricerca sono facoltativi, quindi il loro 0 resta verde."
tooltip.town_map.radiators = "Termosifoni e mappa del calore: il pavimento mostra i punti caldi e freddi"
multiplayer_window.staff_caption = "Personale"
multiplayer_window.staff_own = "Liste proprie"
multiplayer_window.staff_shared = "Una lista"
multiplayer_window.staff_shared_short = "una lista del personale"
tooltip.multiplayer_window.staff = "Da dove gli ospedali assumono il personale"
tooltip.multiplayer_window.staff_shared = "Una lista per tutti gli ospedali: chi assume qualcuno per primo lo ottiene, gli altri vedono il successivo"
-- OpenTH, 5 December 2026: picking a saved hospital (Argus)
multiplayer_window.saved_hospital = "%s: %s"
tooltip.multiplayer_window.colour_saved = "Il tuo ospedale in questa partita salvata. Clicca per sceglierne un altro che nessun altro giocatore ha"
-- OpenTH, 21 December 2026: slow start (ageekhere)
multiplayer_window.slow_start_on = "Avvio lento: attivo"
multiplayer_window.slow_start_off = "Avvio lento: disattivato"
multiplayer_window.slow_start_short = "avvio lento"
multiplayer_window.slow_start_left = "Avvio lento: %s per %s, poi %s"
multiplayer_window.slow_start_held = "Avvio lento: la velocità resta %s per altri %s."
multiplayer_window.slow_start_warning = "Avvio lento: tra %s secondi la velocità sale a %s."
multiplayer_window.slow_start_next = "Avvio lento: ora la velocità è %s, per %s."
multiplayer_window.slow_start_over = "L'avvio lento è finito: ora la velocità è %s."
menu_options.minimap = "  MINIMAPPA  "
multiplayer_window.menu_scoreboard = "  PUNTEGGI  "
multiplayer_window.scores_header = "Punti (1000: obiettivi raggiunti)"
multiplayer_window.scores_title = "Classifica finale"
multiplayer_window.scores_close = "Chiudi"
tooltip.multiplayer_window.slow_start = "La partita inizia alla velocità più lenta per 5 minuti, poi va più lenta per 5 minuti e quindi continua a velocità normale. Tutti vedono un conto alla rovescia e vengono avvisati prima di ogni cambio"
-- OpenTH, 21 December 2026: touch controls and quick rooms in Settings (ageekhere, Argus)
accessibility_window.touch_controls = "Controlli touch"
accessibility_window.quick_rooms_on = "Stanze rapide"
tooltip.accessibility_window.touch_controls = "Attivo: un dito su uno schermo touch ha i suoi controlli (un tocco fa clic, una pressione lunga è un clic destro, trascinare sposta la mappa, pulsanti più grandi e una barra del menu). Disattivato: un dito funziona come il mouse."
tooltip.accessibility_window.quick_rooms_on = "Attivo: una nuova stanza parte dalla dimensione minima al centro dello schermo, con i pulsanti - e + per la dimensione, e le finestre vengono messe dopo aver piazzato la porta. Disattivato: disegni la stanza con il mouse, come nel gioco originale. Attivo per impostazione predefinita solo su Android."
