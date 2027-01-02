# Playing OpenTH

OpenTH adds network multiplayer to CorsixTH: two to eight players run one
game together over the internet, either in **one shared hospital**, in
**a hospital each** as a team (co-op), or in a **competitive race** with a
hospital each, on Theme Hospital's original multiplayer maps.
There are stable releases and test builds with the newest changes (expect
rough edges in those); please report what you find.

## What you need

- **Windows or Linux** (64-bit), or a **Mac with Apple Silicon** (M1 or
  later) on macOS 26 or newer. Players on all three can play together.
- **Your own Theme Hospital game data** (GOG, Steam, EA or the original CD). It is
  not included and must never be shared. Editions differ in their
  multiplayer maps and level settings; OpenTH's servers have the GOG
  edition. With another edition (an old CD, say) you can play there too:
  your game then starts from the server's own copy of the game (it takes a
  moment longer to start).
- **OpenTH**, the same release as everybody you play with. A server with a
  referee only lets in the build it runs; if yours is older, click **Get
  the server's version of the game** and your game downloads it, restarts
  and joins the server again by itself.
- **A server address** (`host:port`, port 47800 by default).
  `eu2.openth.org:47800` runs the newest test build, every other OpenTH
  server the newest stable release; https://openth.org/play lists them.
  Anybody can run one; see [SERVER-SETUP.md](SERVER-SETUP.md).

## Get the game

1. Open OpenTH's [Releases](https://github.com/openth-org/openth/releases)
   and download the newest stable release's `...-win64.zip` (or the newest
   test build's, for EU2; no GitHub account needed). Unzip it into a new
   folder.
2. Start `OpenTH.exe` (`CorsixTH.exe` in downloads from before November
   2026). The first time it asks for your Theme Hospital folder.
3. Any game language works: players in different languages play together
   (from the test build after 174c9927).

**Linux** (x86_64; Linux Mint 22, Ubuntu 24.04 or newer): download the
`...-linux-x86_64.tar.gz` of the same release, unpack it
(`tar xzf OpenTH-*-linux-x86_64.tar.gz`) and start `OpenTH/OpenTH.sh`. Settings and saves stay in
that folder. It brings its own libraries; the usual desktop ones (graphics,
sound) come from your system.

**macOS** (Apple Silicon, macOS 26 or newer): download the
`...-macos-arm64.zip` of the same release, unzip it and move
`OpenTH.app` to Applications. It is signed and notarized by Apple: the
first time, macOS asks whether to open an app downloaded from the
internet; click **Open**. Settings and saves are in the hidden folder
`~/.config/CorsixTH`.

Everybody in a game must use the same release, and the server must run the
matching version. Usually you download OpenTH only once: when a server
runs a newer version, the Multiplayer window offers **Get the server's
version of the game**, which downloads it (checked against OpenTH's signature), restarts
the game and joins the server again. Builds of newer
commits are also on OpenTH's **Actions** tab (a run of the Windows, the
Linux package or the macOS app workflow on `master`, Artifacts; this needs a GitHub account).

## Play

1. Main menu, **Multiplayer**. Click a server's button (EU2 runs test
   builds, the others the stable release), or type another server's
   address; enter your name, then **Connect**.
2. **To host:** type a room name, and a password if you like, choose the
   level and the number of players (or a saved game with **Load MP game**, see
   below), then **Create**. When everybody has pressed **Ready**, press
   **Start game**. You do not need a full room: with a seat still empty
   (somebody could not make it), **Start game** starts a game for the
   players who are there (two or more). If you leave the room (or a game
   ends), your choices are still there for the next room, until you
   **Disconnect**.
3. **To join:** pick the room in the list, type its password, **Join**, then
   **Ready**.
4. **Who plays where, and with whom:** each player's line in the room has
   two buttons. The **colour** is your hospital: players with the same
   colour build one hospital together. The **team** is who you win with:
   the same team wins together, different teams race each other (and may
   play dirty tricks on each other). Click yours for the next team, right
   click for the one before; the host can change anybody's, bots' too. A
   newcomer gets a colour of their own and the team after the player above,
   so everybody starts on a team of their own (a race): put players on one
   team to play co-op. The line under the players says what the colours and
   teams make:

   | Colours and teams | The game |
   |---|---|
   | Everybody one colour | **One shared hospital** |
   | Different colours, all one team | **Co-op**: a hospital each (or shared by some), everybody wins together |
   | Different colours, different teams | **Race**: everyone for themselves |
   | Different colours, two teams | **Race of two teams**: a hospital each, team mates help each other |
   | Two colours, two teams | **Race of team hospitals**: each team builds one hospital |
   | Anything else | **Race of teams**: 2 against 1 against 1, three or four teams, ... |

   A hospital never holds rivals: picking a colour somebody has puts you on
   their team, and changing the team changes it for everybody of that
   colour. With several hospitals the game seats team mates next to each
   other on the map and names each hospital after its players ("JAN + ABI").
   One shared hospital plays the campaign's levels (1 to 12); several
   hospitals play the multiplayer levels (1 to 10; a higher number plays
   level 10, as the room says). A saved game keeps its colours and teams.
   **How many players:** a room has as many places as its level has
   hospitals. Theme Hospital's maps have room for 4; TEAM TOWN (level 9) also
   has a map for 5 to 8 hospitals: four more hospitals north and south of the
   middle (the empty ones' plots are for sale), and CROSSROADS (level 10) is
   made for 8, so their rooms have up to 8 places. MOUNT EVEREST (level 8)
   is made for 6: three districts north of the town square and three south
   of it, all laid out alike, each a start hospital with five buildings for
   sale round it (and four big ones beside the square), with climbing
   seasons that bring about a hundred patients to every hospital each April
   and October, an earthquake every four months for four years, and only
   junior doctors to hire in years 2 and 3.
5. **Sharing a hospital:** team mates build, hire and answer faxes in the
   same hospital. A bot can share yours too: it builds in your hospital along
   with you (a desk, rooms, staff), and whatever you have already built it
   leaves alone. Ask it in the chat for a room or staff and it tells you
   when it is done, or that it needs land or money first. Once a game week
   it gives every member of staff under half happiness two bonuses (while
   the balance stays above $2,000) and tells you what that cost; a pay rise
   you leave unanswered it answers before they quit. Once a month it gives
   your allies the research they lack, for free, without asking. A kind of
   room you take away it does not build again for a year, unless you ask
   for it in the chat; it builds no research room once everything is
   researched, and leaves litter bombs on your floor to you.

**The host's room settings:** before the start the host may remove a person
from the room (double-click or right-click their line, then "Remove <name>
from the room"; they cannot come back to that room for 5 minutes). **Game
options** (everybody may look, the host switches them) bring the game closer
to the original if you like: **Land auctions** (Contested, the default: the
plots described under Land auctions below; Every plot: every plot goes to
auction among all the hospitals that may buy it; Off: whoever asks for a plot
first buys it), **Dirty tricks** in a race (off: no tricks for anybody, bots
included), **Research sharing** (off: nobody gives or sells research) and
**Allied bots build** (off: a bot sharing a person's hospital builds no rooms
and puts nothing in the corridors, unless that person asks it to in the
chat; it still hires staff, pays bonuses, shares research, bids at auctions
and buys land) and **Rat attack** (off by default: the rat attack is not
among the dirty tricks; the host may allow it). What differs from the
defaults shows in the room.

**Nobody to play with?** As the host, click an empty place in your room
("click: add a bot") and a computer player takes it; click the bot to take it
away again. A room for four can have up to three bots. Bots never keep a person
out: somebody who joins a full room takes the place of the bot that joined
last, and that bot leaves (not an assistant, nor in a continued game). A new bot is a normal
one; a right click on a bot opens a small menu to pick how good it is:
**Easy** (plays simply), **Normal** (plays as the expert players do, and
gets nothing extra: it does not cheat) or **Hard** (as normal, with the
language model's weekly plans where the server has it, and cheats: $3,000 and 3
reputation a month the others do not see, its hospital's value counts a fifth
more towards the goals, only every second death counts, and it bids higher at
auctions).
The room, the places of a running game and the Players window say which:
"Bot Agnes (hard bot)". Whatever helps a bot stops once a person plays its
hospital.

Each bot has a character of its own, whatever its level: Agnes is kind but a
bit slow, Bertie sassy (and quick with dirty tricks), Clive loves research,
Dora counts every penny, Edna makes her hospital cosy, Fergus thinks big and
borrows for it, Gwen helps her team mates first, and Hector is a grumpy old
hand who builds GP's offices before plants. They greet you and talk in
character.

**An assistant for your hospital.** In a new game's room, the **Assistants**
column beside the places has "+ Add assistant" beside your own line (the menu
on your line, a right or double click, offers it too): a bot joins your
hospital to help you, as any bot that shares a person's hospital does (it
builds, hires and looks after staff, pays bonuses, shares research; with
**Allied bots build** off it does all but the building). It takes none of the
room's places,
so on a map for four, four people can each have one. It shows beside your
line, keeps your colour and team (it moves with you), and leaves the room
with you; in a game it plays on in your hospital if you leave, and no other
bot comes for your place. One each; the host may add one for anybody. A
click on it (yours, or the host's on any) sends it away again; the host's
right click picks how good it is. Assistants come on top of the room's 8
places: alone against 7 bots, you can still have one (a game has up to 16
players, the 8 places and an assistant beside each person).

**What your assistant does.** In the game, **Multiplayer > Assistant** has a
tick for each of its jobs, for the bots in your hospital: **Builds
departments** (and furnishes the corridors), **Hires staff** (doctors, nurses
and handymen above 75% skill only; hire weaker ones yourself if you want
them), **Replaces staff with better ones** (from the 4th month, when someone
better is on the list), **Answers faxes** (emergencies, questions, offers
from other players; it also opens the hospital from mid-January if you have
not), **Repays the loan** (in the last days of each month, with
more than $10,000 in the bank, as much as leaves at least $5,000), **Bids
at auctions** (up to what the plot is worth to your hospital; it never drops
out for you), **Buys plots** (land for the rooms it wants, outside auctions),
**Sets research priorities** (aims research at the rooms it wants) and
**Adjusts the heating** (warmer when patients are cold, cooler when they are
hot). A new game starts with building, hiring, the loan, plots, research and
heating on, the others off. A click switches a job
for everybody's game at once; the tick changes a moment later. The ticks
hold while you are in the game, also while you are not clicking; if you leave
the game, the assistant runs your hospital fully. With **Allied bots build**
off in the room's game options, no player's bots build and the tick cannot
be switched on: everybody plays under the same rules. Dirty tricks are yours
to deal with while you are in the game: your assistant does not pick up
litter bombs, throw out evil handymen or shoot rats; once you leave, it does.

A bot builds its
hospital slowly, as a beginner would (a desk, a GP's office, then one room
after the other), hires staff, opens, and chats a little. In co-op it accepts
whatever you offer it and thanks you; in a competitive race it plays a dirty
trick on you now and then (the first some time in months 7 to 12) and takes
only a good deal from a rival: a patient it can treat (when its queue is short), research
its patients need (it pays up to $4,000, more for a big machine such as the
X-ray than for a small clinic, and says what it would pay if you ask too
much), a specialist it lacks (up to $3,000). In a race of two teams it is a
good team mate and a hard rival: it trades only with its team mate and plays
its tricks on the other team. From the fourth month a bot asks for what it
needs, once a month at most and the same player once in three months: an
ally for research (free) or a specialist nobody can be hired for; in a race
where everyone plays alone, a rival for research for a price, or "I would
kill for a good surgeon". Bots are there for trying the game
out: after the first year they do not do much more. The test server runs a
few at most.

The lobby measures everybody's connection and shows the fastest speed that
stays smooth, and how long a click takes to happen ("actions take 108 ms").

## In the game

- **Rooms to build:** a red number on the build button's top left corner
  counts the kinds of room your hospital may build and has none of yet (not
  the training room or the research department); when research finds a new
  kind it goes up, and with one of each it is gone. The build window shows
  beside each kind how many of it you have (rooms being built count too):
  green for what you have, a red 0 for a kind you still lack. Long names
  are shortened there to leave room for the number ("General Diag.").
- **Everything is shared:** every action happens on every player's game a
  moment after the click. If one player is slower or pauses, the others wait
  ("Waiting for the other player...").
- **The briefing, the year end and winning:** the game stands still for
  everybody while the briefing of a new game or the annual report is open:
  it goes on once every hospital's player has clicked its X (at most 3
  minutes). A strip at the top shows who is ready and who still reads. After
  your own X the window stays open, so you can read on while you wait; it
  closes by itself when the game goes on, or at a second X. The
  game also waits when a win fax comes, until it is
  answered (at most 5 minutes).
- **Speed and pause** are shared too; the room's connection limits the top
  speed. Any player can pause or unpause, at once (the chat works while
  paused). A different speed is a vote: you are asked first (the number
  keys are easy to hit by mistake; OK or Enter starts it), then the other
  players get a purple fax
  with a fast-forward sign (Agree or Decline); it does not pause the game.
  The speed changes once more than half of the players agree, the asker
  included (with two players the other one must agree; with three, one of
  the other two). Bots do not vote: alone with bots you change the speed
  at once, and two people with a bot must both agree. A vote nobody
  decides lapses after 30 seconds. Scripted test players agree by
  themselves. If the room lets only its owner set the
  speed, the owner changes it without a vote. A click takes effect a moment
  later at every speed, Slowest and pause included (about a tenth of a
  second on a good connection). A window that pauses your own game makes
  the others wait and tells them why.
- **Rooms:** after the walls, door and windows, you place the furniture as
  usual; the other players see the room fill up. While you draw a room, the
  others see its outline in blue (the space is reserved; in a race your
  rivals do not). After the checkmark the blue floor and the walls, door
  and windows you drew stay until the walls go up, also while people first
  walk out of the area; the room window stays open meanwhile (it cannot be
  cancelled then: cancel the room once it stands). While furnishing
  you can buy extra objects and pick up and move the ones you placed.
- **Editing rooms:** the edit room button, then click one of your rooms.
  Everybody inside walks out first (the adviser says so); then the editor
  opens as in single player: pick up and move objects, buy or sell extras,
  confirm. Cancel takes the walls down to move or resize the room (draw it
  again, door, windows, then place the furniture); cancel once more to
  remove the room. If you leave the game meanwhile, the room is finished
  for you (or removed if its walls are down).
- **Objects** in corridors can be bought, picked up, moved and sold.
- **Staff:** hire, fire, answer pay rises, and pick up and move them (right
  click, or the pick up button in their window), as usual.
- **A hospital each (co-op):** each player runs their own hospital and can
  look at, but not act on, the others' patients, staff and machines.
  **Player colours:** every hospital has a colour (hospital 1 mustard, 2
  salmon, 3 lavender, 4 white; in a game of more, 5 green, 6 blue, 7 teal,
  8 black): its patients wear shirts of it (as in the original game's
  multiplayer; a patient sent to another hospital changes to that one's), its patients and staff have a small bar
  of it at their feet, and its player's chat lines are a darker shade of it.
  **Other hospitals:** press **N** to look at the next hospital's starting
  place (each press the next one, your own among them), or click a player or
  their hospital in the **PLAYERS** window. The
  **PLAYERS** window has a tab of each player's colour before their row,
  and the windows that send, offer or ask something have tabs of the other
  player's colour on both sides of their title. The
  **MULTIPLAYER** menu, **PLAYER COLOURS** shows the bars only for the
  other players' people (the default), for everybody, or not at all.
  **BOT CHAT** (same menu, for you only, kept for the next games) shows
  everything bots say (the default), **no small talk** (their answers and
  what a team mate bot tells you, without greetings and taunts), or nothing
  from bots but their answers to you. A bot that wants to buy research or a
  member of staff from you sends a fax, not a chat line. **CHAT HISTORY**
  (same menu) lists what was written since you joined the room, as far as
  you could see it; **Players only** leaves out the bots. On the town map, land on
  another player's side shows that player's name and "not for sale". The
  **MULTIPLAYER** menu, **TRADE WITH OTHER PLAYERS** deals with one player at
  a time: their name, on their colour and with "your ally" or "your rival", is
  at the top between **Previous** and **Next**, and every button names them.
  It sends money (to an ally
  only), or offers a member of staff, free or for a price up to $10,000 (the
  -$500 and +$500 buttons; to a rival in a race where everyone plays alone it
  starts at $1,000; the other player
  pays it on accepting, if they can afford it); patients are offered with the
  purple **Refer** icon in the patient window or the "refer" answer on a "no
  treatment" fax (in a race of teams only to a team mate). The other player gets a purple icon at
  the bottom and accepts or declines; an accepted person walks over (it takes
  a few game days). A referred patient who is cured there gives the hospital
  that referred them 3 reputation points (sending them home costs 3), and the
  one that cured them 1 more than the usual point. Land: a plot on your side of the map (nearest
  to your hospital) that no other hospital borders, you just buy. One on another player's side, or
  one that borders another hospital's land, goes to auction (see Land auctions below); if nobody else
  may bid for it (that player is away, say), you just buy it. As in the original game, you can only buy
  a plot that touches your land or the town's own (roads, parks): the others behind it come later.
  On the town map (**T**) the plots you can buy now are red and the other plots for sale red-striped; your
  own land is dark blue, as in the original game, and every other hospital's land a dark shade of its
  colour. Faxes, emergencies and VIP visits come to the hospital they
  are for.
- **Land auctions (every game with more than one hospital):** click a
  plot on the town map as usual. If it is on another player's side, or
  borders another hospital's land, the auction room opens for everybody
  and the game stands still until the auction ends. The town map shows
  this before you click: a plot that would go to auction has gold
  stripes over its red and a gavel badge in its top right corner (plain
  red: you buy it at once), and the line under the map says, for the
  plot under the mouse, whether it goes to auction or you buy it
  straight away. A click asks first: "Do you really want to start an
  auction for this plot?" or "Do you really want to buy this plot for
  $X?". At most four hospitals bid: the one that asks and the three
  whose hospitals are nearest the plot; when only bots bid, they settle
  it among themselves at once (the adviser says who won). It starts at the
  plot's price, with you in the lead. The players whose side it is on or
  whose land borders it may bid: the tick bids the sum next to it (10%
  of the price more each time), the cross drops out. The others can only
  watch, and close the screen with the cross. (If the host chose **Every
  plot** in the game options, every plot goes to auction, and every
  hospital that may buy it bids.) The clock starts at 15 seconds and
  counts down one by one; a bid puts it back up to 10 if fewer are left,
  never down (a bid with 13 left leaves 13). The gavel sinks while nobody
  bids and every bid raises it again; when the time runs out it is down:
  "going once", "going twice", sold to the highest bid. The result stays
  on the screen for 4 seconds (the cross closes it sooner). The seconds left show in big digits next to the
  gavel, red for the last three. The small map shows the plot for
  sale in red, the other plots still for sale in sand, and every plot's
  number (as on the town map) with a thin line between the plots; who
  leads has a thick yellow frame round their bar. Bots bid too, up to what the plot is worth to
  them: a little over the price while they have room, up to two and a half
  times the price once their rooms fill most of their floor. They keep
  $5,000; a bot whose rooms take 60% of its floor or more also borrows
  from the bank to outbid you (when it wins). From 70% a bot looks for a
  plot to buy on its own (borrowing for it too), not only when a room no
  longer fits. A bot that
  shares your hospital bids for it while you are away (no commands for a
  game week), and a bot whose side of the map is bought up asks for plots
  on other sides when it runs out of room.
  Short of money? Under the bars your balance and loan are shown: **+**
  borrows $5,000 from the bank (up to the bank's limit), **-** pays $5,000
  back, without leaving the auction.
- **Selling or handing over a plot:** on the town map each plot you bought
  has a red X (sell it back to the bank for 80% of its price; only when it
  is empty) and a blue arrow (hand it to an ally, as a gift or for up to
  $50,000). A plot with rooms or corridor objects on it can be handed over:
  the window says how many, and the ally's fax says they come empty. When
  the ally accepts, the price is paid, the rooms close (the people in them
  leave, as for an edit), and once nobody is inside the rooms and objects
  are sold to you (half a room's price back, as when you delete it; objects
  at their price) and the plot is the ally's. A plot with a room still
  being built or changed, or a destroyed room, cannot be handed over yet.
- **Sharing research:** **Share research** on the research
  blackboard (left of the total), or **MULTIPLAYER**, **SHARE RESEARCH**
  (no research room needed). Pick what to share (equipment you have found,
  better drugs, improved machines; only what the other hospital lacks) or
  **All**, set a price on the bar ($0 to $20,000 in $500 steps; a rival, in
  a race where everyone plays alone, pays $1,000 at least) and **Offer**. The other player gets a purple icon with a flask: a fax lists
  the research and the price, and they accept or reject it. On acceptance
  they pay you and get what they still lack; you keep your research. No
  answer within 20 game days counts as a rejection.
- **Chat:** press **Y** (with or without Shift or Caps Lock; or
  **MULTIPLAYER**, **SEND A MESSAGE**) and
  type; **Tab** (or a click on the **To ...** box left of the text)
  chooses who it is for (all players; your team in a race of teams, or
  **To allies** in co-op: every other hospital, people and bots, with a
  green mark; or one player), and the game
  remembers it for next time; **Enter** sends, **Escape** cancels. Enter
  keeps its usual jobs (finish a room, OK in a dialog, hire). To use
  another key for the chat: **OPTIONS**, **Hotkeys**, **General In-Game
  Keys**, **Multiplayer Chat** (or `ingame_mp_chat` in `hotkeys.txt`).
  Messages show at the top left for 30 seconds on a bar in the sender's
  colour (each player has one; computer
  players are grey); private ones have a purple mark at the start, team
  ones a green mark. Players
  on an older server get private lines as public ones.
- **Asking for money (allies):** **MULTIPLAYER**, **TRADE WITH OTHER
  PLAYERS**, under sending money: set the amount on the slider next to
  **Request** ($1,000 to $50,000) and click **Request $X**.
  The other player gets a coin icon; its fax shows the amount and your
  balance, and they pay or decline. No answer within 20 game days counts
  as no.
- **Players:** the **MULTIPLAYER** menu, **PLAYERS** lists everybody in the
  game: their hospital and team, their ping (average of the last 10
  seconds), whether they are still connected (or have not answered for a
  while, or are behind), and their hospital's value, balance and
  reputation (Rep). When a player leaves, the
  announcer says "Warning! A player has left the game." (with the
  announcements on).
- **Destroyed rooms** (an earthquake, or a machine used until it blew up):
  click the room. The game asks whether to **repair** it: it is built again
  where it was, with the same door and windows and everything that stood in
  it, for the price of a new one (and of the extras you had bought for it; a
  hospital short of money gets as many of those as it can pay). Say No and it offers to **clear it away** (for the
  removal cost) so the space is free for something else.
- **The mini-map** can go into any corner: **OPTIONS**, **MINI-MAP**. Or
  drag it by the bar on its top edge to any place on the screen.
- **Loans** count for nothing but your bank balance: goals, scores, the
  progress report and the annual report use your balance less what you owe.
- **Emergencies and epidemics:** a click on the white face of the watch
  shows one of the patients (a right-click goes on to the next one).
- **Epidemics:** declaring one (the first fax) costs less than in single
  player with a hospital each: $1,000 per infected patient (at most
  $10,000) and 2 reputation per patient (at most 25). An epidemic only
  spreads to its own hospital's patients (not to other hospitals' patients
  walking through), and you see the epidemic icons over your own patients
  only. If you cover one up
  instead, a watch appears at the bottom left.
  Its syringe button starts **vaccination mode**: click the infected patients
  and a nurse vaccinates them. While it is on, other patients cannot be
  clicked; end it with the syringe button again, **Esc** or a right-click.
- If an action cannot be done (somebody stands in the way, a candidate is
  gone), the adviser tells you why.

## Levels

**One shared hospital** plays the campaign levels 1 to 12, as in single
player. **A hospital each** (co-op and the race) has ten levels of its own,
on Theme Hospital's multiplayer maps (levels 6 and 7 are scenarios, below; level 8 is Mount Everest, a scenario too; levels 9 and 10 are Matroftt's Team Town and Crossroads). Each takes its diseases, rooms and
research from a campaign level, so level 1 is the smallest. From level 2 on
the training room is there from the start (there are few staff to hire, so
training should begin early). Every hospital hires from its own list: each
month the same people for everybody (skills, abilities, wages), under other
names, so nobody hires away the doctor another hospital wanted. Players who
share a hospital share its list.

| Level | Money | Diseases | Rooms (research or later in brackets) |
|---|---|---|---|
| 1 | $40,000 | 6 | GP, general diagnosis, ward, psychiatry, pharmacy, inflation |
| 2 | $50,000 | 12 | as level 1, research, training (cardiogram, operating theatre, slack tongue, X-ray) |
| 3 | $50,000 | 15 | as level 2, operating theatre (scanner, fracture clinic) |
| 4 | $60,000 | 26 | as level 3, cardiogram, fracture clinic (ultrascan, hair restoration, electrolysis, blood machine, decontamination) |
| 5 | $70,000 | 33 | as level 4 (also DNA fixer, jelly vat) |
| 6 | $60,000 | 15 | as level 3, on the map EMERGENCY! |
| 7 | $50,000 | 26 | as level 4, on map 3 (with four players on Matroftt's map): Cutthroat, made for the race |
| 8 | $50,000 | 15 | as level 3; with four players on Team Town, Matroftt's map made for two against two (team mates' hospitals side by side); with two or three on map 0 |
| 9 | $60,000 | 26 | as level 4, on Crossroads, Matroftt's map for 8 (192 x 192): eight walled hospitals with a helipad each, in three rows of three around four plots for sale; with 2 to 4 players the corners |

To win, a hospital needs all of these at once, and no bank loan (when it
meets the goals but still owes the bank, the adviser says so: pay off the
loan by clicking your money in the bottom bar):

| Level | Reputation | Balance | Hospital value | Cured | Cure rate |
|---|---|---|---|---|---|
| 1 | 550 | $20,000 | plot + $40,000 | 40 | 40% |
| 2 | 600 | $50,000 | plot + $70,000 | 100 | 45% |
| 3 | 650 | $100,000 | plot + $110,000 | 200 | 50% |
| 4 | 700 | $200,000 | plot + $150,000 | 350 | 55% |
| 5 | 750 | $350,000 | plot + $200,000 | 500 | 60% |
| 6 | 550 | $60,000 | plot + $80,000 | 150 | 40% |
| 7 | 650 | $150,000 | plot + $150,000 | 300 | 55% |
| 8 | 650 | $100,000 | plot + $110,000 | 200 | 50% |
| 9 | 650 | $150,000 | plot + $150,000 | 300 | 55% |

**Level 6, Emergency!** (2 to 4 players). In the first year (months 2 to
12) an emergency comes four times a month, to each hospital in turn (a
hospital busy with an emergency or epidemic, or not open yet, is skipped):
inflation and psychiatry cases from February (a few for the pharmacy, the
easy ones), operating theatre cases from May (then the most common kind),
slack tongues and broken bones (both need research) from
June. In May every hospital gets slack tongue patients (announced in
March), so research the Slack Tongue Clinic early. An emergency's disease
counts as discovered for the hospital it comes to. Emergency patients can be
referred to another player's hospital (the patient's Refer button): they
still count for the emergency of the hospital that accepted it. Refusing an
emergency, or leaving its fax unanswered, costs 15 reputation; bots accept
the ones they can cure, or can build the rooms for at once (they build them
first), and refuse the others. A patient a bot cannot treat goes to an ally
who can (one every two weeks or so; say no once and that bot asks you no
more). Fewer patients walk in during
that year; more come from month 13. From month 14 an epidemic starts in every
hospital every two to three months. Rats are more frequent, and every month
or two a swarm moves into one of the hospitals (only when the host allowed
rat attacks in the game options). Staff for hire: 6 doctors
each month, many of them consultants at first; from month 9
every doctor for hire is a junior. A hospital fails a year end only when more
than 70% of its patients died (the other levels: half).

**Level 7, Cutthroat** (2 to 4 players, made for a competitive race; in
co-op the same events run without the dirty tricks). Level 4's diseases,
rooms and research on map 3; with four players on a map of its own, made by
Matroftt on 2026-10-31 (`CorsixTH/Levels/cutthroat4.map`).
- **Dirty tricks month by month:** a truce until March; then rat attacks,
  smear campaigns and broken boilers; evil handymen, epidemics, espionage and
  litter bombs from June; forced emergencies and headhunters from September; level 3 of
  every trick only from the second year. The Dirty Tricks window shows the
  price for you now; a locked trick says from which month it can be bought.
- **Prices:** each month one trick is the trick of the month at half price
  (announced on the 1st; rats in March, then smear campaign, broken boiler,
  evil handyman, epidemic, espionage, emergency, headhunter, and round
  again). The hospital furthest from the goals at the start of the month
  pays half for every trick, the one closest pays half as much again (both
  stack with the trick of the month).
- **Job fairs** in months 4, 10, 16 and 22 (announced on the 25th before):
  surgeons, psychiatrists, researchers and consultants on the shared hiring
  list, first come first served. Otherwise few specialists, and half the
  doctors junior: worth a headhunter.
- **Emergencies:** in the first year one a month for each hospital, in turn
  (pharmacy, inflation and psychiatry cases; operating theatre and clinics
  from June). **Race emergencies** on the 3rd of months 8, 14 and 20: the
  same disease and number of patients for every hospital (a busy one gets it
  when it is free, that month); the first to save every patient earns
  $10,000 and 20 reputation.
- **Breakthroughs:** the first hospital to discover the X-ray, the scanner
  or the blood machine earns $10,000 and 15 reputation (not by espionage).
- **Health Ministry rankings:** every quarter the hospital that cured the
  most patients gains 15 reputation (a smear campaign takes patients away).
- **Rat bounty:** $100 for every rat a rival sent that you shoot.
- **Harder:** machines wear out in three quarters of the usual uses, and
  four earthquakes shake every hospital (strength 2 to 5: months 7-9, 13-16,
  19-22, 26-30).

The value goal is what the biggest starting plot on the map is worth plus
the amount above, rounded up to $5,000; the Progress Report (F8) shows the
exact figure. A hospital fails a year end if it is more than $20,000 in debt,
more than half of its patients have died, or its reputation is below 100
(warnings from $15,000 in debt, 40% died, a reputation below 200).

## Pregnancy (a game option)

The host can switch on **Pregnancy** in the room's game options (off at
first). Then expectant mothers come to the hospitals, and a new room can be
built: the **Nursery**. It needs two Midwives (nurses with a baby's bottle
among their skills; every month at least two are for hire) and sometimes, for
a complicated birth, a Surgeon. A hospital with an open Nursery gets more
mothers than others. A hospital without one can refer them to an ally.
- **SPECIALISTS:** only the Body hospital can build a Nursery, because only it
  hires Surgeons. Mind and Lab refer their mothers to it.
- **TRIAGE:** the Nursery belongs to the surgery side. The front hospital gets
  the mothers and they go on by themselves, as its other patients do.
- Emergencies, the dirty trick too, never bring mothers.
- Bots build a Nursery and hire its Midwives too.

## Winning and losing

The level's goals are checked at the end of every month (single player:
only at the end of March, June, September and December), so a hospital that
reaches them hears it within a month. Failing them is checked at the year
end. When the game ends and you go back to the lobby, the original win or
lose video plays first (if your Theme Hospital data has the videos and
they are switched on).

- **One shared hospital:** the single-player rules. When the hospital meets
  the level's goals, everybody gets the win fax: **Back to the lobby** ends
  the game for everybody (whoever answers first decides), **Keep playing**
  carries on. Moving on to the next level is not available in multiplayer.
  Losing at a year end ends the game for everybody.
- **A hospital each (co-op) is a team game:** a hospital that reaches the
  level's goals is told so, and everybody hears who is still missing (the
  Goals column in MULTIPLAYER > PLAYERS shows it too). When the last
  hospital gets there, everybody gets the win fax (back to the lobby or keep
  playing). If a player leaves the game, their hospital stops counting for
  the team's goals (everybody is told), so the others can still win; it
  counts again when somebody plays it again (see "Joining a game that is
  already running").
  A hospital that fails the goals at a year end is not thrown
  out: it and the others are told, and they can help it with money or
  staff. If it still fails them at the next year end, the team loses and
  the game ends for everybody.
- **Competitive race:** a hospital each, but every player for themselves.
  The first hospital to reach the level's goals takes 1st place, the next
  one 2nd, and so on. A placed player gets a fax: **Back to the lobby**
  (only that player leaves; the others play on) or **Play on**: patients
  keep coming to a winner who stays. A hospital that fails the goals at two
  year ends in a row is out, at the bottom of the standings, and gets no
  more patients (its player may **Watch**). When only one
  hospital is still racing, it takes the place left and everybody gets the
  final standings. MULTIPLAYER > PLAYERS shows each place. In the Progress
  Report, click another player's name to see how their hospital is doing.
  You cannot look into a rival's hospital: clicking their staff, patients,
  machines or doors does nothing, and you do not see the outlines of the
  rooms they draw, nor the blue floor of a room they are furnishing (its
  walls you do see).

- **Race of team hospitals:** like a race of two teams, but each team has
  one hospital that all its players run together; there is nobody to trade
  with, and dirty tricks go to the other team's hospital. The hospital
  counts as playing while at least one of its players is still in the game.

- **Race of two teams:** team mates help each other as in co-op (money,
  staff, patients, research; only with each other) and race the other team.
  A hospital that reaches the goals is told so and plays on, so it can still
  help its team mate. The team whose hospitals have all reached the goals
  takes 1st place, and the race is over. A hospital that fails the goals at
  two year ends in a row is out (no more patients), but its team races on;
  a team with all its hospitals out loses. If a player leaves, their
  hospital does not count for their team until a person plays it again. You can look
  into your team mate's hospital, not into the other team's. Dirty tricks
  work on the other team only. In the chat, **Tab** once (or a click on
  **To all**) picks **To team** (only your team mates read it).

- **Race of teams** (three or four teams, or teams of different shapes,
  such as two players sharing a hospital against two who each have one):
  the same rules as a race of two teams, with places for every team. The
  first team whose hospitals have all reached the goals takes 1st place and
  everybody is told; the others race on for 2nd, and so on. A team with all
  its hospitals out takes the lowest place left. When only one team is still
  racing, it takes the place left and everybody gets the final standings.

## Dirty tricks (competitive race)

MULTIPLAYER > **DIRTY TRICKS** sells tricks to play on a rival, each at three
levels; **Next rival** picks whom. Click a level to see what it does, and
click it again to buy it. You pay when the trick is done. The rival
is not told who sent a trick (only an evil handyman they throw out goes back
to whoever sent him). Each trick hits something else: reputation (rats),
money (the handyman), readiness (emergency), disease control (epidemic),
staff (headhunter), comfort (boiler), patient numbers (smear campaign),
research (espionage) and cleanliness (litter bomb).

The tricks unlock during the first year, the mild ones first: a level not
unlocked yet is greyed out in the window with the month it unlocks (month 1
is the first January, 12 the first December). No emergency in the first two
months; by December every trick at every level can be bought. The litter
bomb can be bought at every level from the start. Level 7,
Cutthroat, has its own, later months (below).

| Trick | L1 | L2 | L3 |
|---|---|---|---|
| Rat attack, broken boiler | February | April | July |
| Smear campaign | March | May | August |
| Evil handyman | March | May | September |
| Espionage | March | June | September |
| Headhunter | April | June | October |
| Emergency | March | June | November |
| Epidemic | April | July | December |
| Litter bomb | from the start | from the start | from the start |

| Trick | L1 | L2 | L3 |
|---|---|---|---|
| **Evil handyman**: looks like one of their handymen and strolls their corridors; stays 4, 3 or 2 months (L1, L2, L3), then goes home; you are told whether they caught him | $4,000: does no work | $9,500: also drops litter | $15,000: also "repairs" a machine about every three days, and walks away leaving it nearly broken |
| **Epidemic**: contagious patients of one disease arrive at their hospital; you are told whether they declared it, covered it up or were caught by the inspector | $4,500: 2 patients | $9,000: 4 | $15,000: 7 |
| **Emergency** they cannot refuse: patients arrive by helicopter | $4,000: 3 patients | $7,500: 6 | $13,500: 10, maybe of a disease they have not discovered |
| **Rat attack** (only when the host allowed it in the game options): rats come out of new holes in their walls; while they run about they cost them a reputation point a day for every 5 rats, at most 3 a day (for 30 days at most) | $3,000: 5 rats | $7,000: 10 | $11,500: 20 |
| **Headhunter**: a list shows their staff of the level's kind (skill, specialisms, pay), you pick one, then press Send; that person gets a better offer from you and asks for a pay rise; if they do not agree within 10 days, the person walks over to your hospital and works for you at the pay they asked for (you are told either way) | $3,000: a junior doctor or nurse, +50% | $7,000: a doctor, +75% | $12,000: a consultant or specialist, double the wage |
| **Broken boiler**: their heating fails (too cold in winter, too hot in summer) until their handymen repair it; more handymen repair it sooner | $2,500: short | $5,500: about twice as long | $9,000: long |
| **Smear campaign**: bad press sends some of their new patients to the other hospitals (nobody already there leaves); when it ends you are told how many | $4,000: 1 month, 3 in 10 | $7,500: 2 months, 4 in 10 | $13,500: 3 months, half |
| **Espionage**: copy research results they have and you do not; a list shows what there is, you pick, then press Steal | $4,500: one drug or machine improvement | $9,000: one discovery | $15,000: two of either, and their current research set back by half |
| **Litter bomb** (from the original game's network play): placed like an object, its blueprint on the tile under the mouse (blue floor where it can go, red where not); click a corridor in a rival's hospital to plant it there (right-click puts it away, unpaid). Its fuse burns for 16 days (about 45 seconds at Normal speed), then it throws litter about | $1,000: 15 pieces | $2,000: 25, further | $3,000: 40, all over the place |

**Found a handyman who is not on your staff list?** Click him and press the
sack button: he is thrown out (no severance pay) and walks back to whoever
sent him, who has to employ him from then on. **Rats?** Click them to shoot
them (it counts for the rat-catching award too). **"Litterbomb warning!"?**
Somebody planted a litter bomb on one of your corridors: find the small black
bomb and click it to pick it up. You cannot put it away, and its fuse burns
on: click a corridor in another rival's hospital (or the sender's) to throw
it there, or it goes off in your own hospital. (Whoever planted it is told that
it was found. A bomb cannot be thrown into a hospital that has not opened yet.) **A member of staff wants a
big rise because of a better offer?** Pay it in the pay rise window, or they
leave without severance. **Boiler broken?** Hire handymen. A trick is refused
while it cannot work, for example while their emergency is still on.

Trading staff and money and sharing research work as in co-op.

## Saving and continuing

- **File > Save** saves the game on every player's computer at the same
  moment (folder `Multiplayer` in your saves folder). The game also saves
  itself at the end of every month ("<room> autosave").
- To continue, the host clicks **Load MP game** when creating a room and
  picks the save in the list (the same window as the single-player Load
  Game, with only the multiplayer saves, newest first). The room then says
  **Continue: <save>** and takes its level, players, colours and teams; the
  **x** next to it makes it a new game again. In a game with several
  hospitals, every player gets their own hospital back if they use the same
  name as before.
- The normal Load menu does not load multiplayer saves.

## If the games go out of sync

Servers that run the headless referee repair this automatically, within a
second: everybody loads the server's copy of the game and plays on, each
player's view stays where it was, and the adviser says "Your game got out of
sync and was recovered successfully." (People may jump a little.) All of
OpenTH's servers run the referee.

## Joining a game that is already running

On a server with the referee (all of OpenTH's servers) a running game stays
open. The room list shows it as "playing, 2 free": two places somebody may
take. Join it (with its password, if it has one):

- **Your connection dropped:** join the same room under the same name and
  you are back in your own hospital at once (also while the server still
  counts your old connection in: one it has not heard from for 5 seconds is
  yours, and it closes it). The server notices a connection that died
  without closing after 20 seconds; until then your place shows as yours.
- **Anybody else** gets the room's places: each hospital with its colour,
  team and who plays it. Click a place a bot plays, or one whose player has
  left, and you play that hospital from now on. Its colour, team and the
  game's options stay as they are. The hidden bot money stops once a person
  plays the hospital.
- **A player who leaves:** after 20 seconds a bot plays their hospital under
  their name until they (or somebody else) take the place again. It says
  nothing in the chat, asks nobody for anything and plays no dirty tricks.
  In co-op the hospital still counts as away for the team's goals, as before.
- **Everybody leaves:** the bots stop and the room closes (save the game
  first if you want to go on with it later: Load MP game). If the last
  player's connection dropped instead, the game waits 5 minutes for them
  (or anybody) to come back; the bots start again then.

Every time somebody takes a place, everybody's game loads the server's copy
for a few seconds, as after a repair.

Without a referee the game says so a moment later ("Multiplayer games are
out of sync"); then continue from the last save or autosave. Either way,
please report it (below).

## Not there yet

- Passwords and traffic are not encrypted.

## Reporting a problem

Please tell us, in an [issue on GitHub](https://github.com/openth-org/openth/issues)
or on [Discord](https://openth.org/discord): the server address, the room
name, roughly when it happened, and what you were doing, and attach the
newest file from the game's `Logs` folder (in
`%APPDATA%\CorsixTH`, or next to `OpenTH.exe` if `config.txt` is there).
After an out-of-sync, a game error or a game that stopped, the server's log
also says what happened, which helps a lot.
