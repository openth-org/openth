# Setting up your own multiplayer server (with the referee)

This guide sets up a server like OpenTH's own (`eu1.openth.org`,
`us1.openth.org`, ...): the lobby where players make and join rooms, plus
the **referee**, a copy of every game that runs on the server. The referee
repairs games that get out of sync within a moment, lets a player whose game
crashed join again, and runs the computer players (bots). One script does
the whole installation.

You need to be comfortable with typing commands into an SSH session. It
takes about 15 minutes.

Contents: [1. What you need](#1-what-you-need) ·
[2. Firewall and security](#2-firewall-and-security) ·
[3. Theme Hospital files](#3-copy-your-theme-hospital-files-to-the-server) ·
[4. Game version](#4-pick-the-game-version) ·
[5. Install](#5-install-the-server) ·
[6. Memory](#6-memory-swap-and-a-crash-guard) ·
[7. Check](#7-check-that-it-works) ·
[8. Update](#8-updating-to-a-new-release) ·
[9. Everyday commands](#9-everyday-commands) ·
[10. Settings](#10-settings) ·
[11. Bot advice and Discord](#11-optional-advice-for-the-bots-and-discord-messages) ·
[12. When something goes wrong](#12-when-something-goes-wrong) ·
[13. Good to know](#13-good-to-know) ·
[14. Bots that learn](#14-optional-bots-that-learn-from-your-best-players)

## 1. What you need

- **A Linux server (VPS)** with a public IPv4 address, from any provider
  (Hetzner, OVH, DigitalOcean, ...):
  - **Ubuntu 24.04 or newer**, or **Debian 13**, on a normal **x86_64** (Intel or
    AMD) machine. ARM servers do not work: the referee is the game's Linux
    x86_64 build.
  - **2 CPU cores and 4 GB of memory**, plus 4 GB of swap (step 6).
    Every running game has a referee, and the bots of a room share one
    more game. Each of these takes about 150 MB at first and 300 to 450 MB
    late on a big map such as Mount Everest. So count about 1 GB for a room
    with bots; a room of people without bots needs only its referee.
  - How many rooms with six bots fit at the highest speed: about one on
    1 core, three on 2 cores and six on 4 cores with 8 GB; more at slower
    speeds. The server adds a bot only while the machine has the CPU and
    memory for it. OpenTH's servers have 1, 2 and 4 cores.
  - **20 GB of disk** is plenty (the installation takes under 1 GB).
- **SSH access** with sudo rights (the provider tells you how; use an SSH key,
  not a password).
- **Your own copy of Theme Hospital** (the full game, not the demo). The
  referee plays the game too, so the server needs the game files. They are not
  part of any download here and must not be shared publicly.
  Any edition works; OpenTH's servers use the **GOG** one. Players with
  another edition (other multiplayer maps and level settings) can play too:
  their game starts from the referee's level files instead of their own.

## 2. Firewall and security

### Open only SSH and the game port

Players connect on **TCP port 47800** (you can pick another one, see step 5).

- If your provider has a firewall in its web control panel (Hetzner, OVH,
  ...), allow incoming **TCP 22** (SSH) and **TCP 47800** there. This is the
  most reliable way.
- Or, on the server itself with `ufw` (check that SSH stays open, or you lock
  yourself out):

```bash
sudo ufw allow 22/tcp
sudo ufw allow 47800/tcp
sudo ufw enable
```

### Block repeated failed SSH logins (fail2ban)

Any server on the internet gets hundreds of password guesses on SSH (port
22) a day, often thousands. **fail2ban** watches the SSH log and blocks an address on port 22
for an hour after 5 failed logins within 10 minutes. OpenTH's servers run
it too.

Install it and write its settings:

```bash
sudo apt-get update
sudo apt-get install -y fail2ban
sudo tee /etc/fail2ban/jail.local > /dev/null <<'EOF'
[DEFAULT]
bantime = 1h
findtime = 10m
maxretry = 5
backend = systemd
# Never block these (optional): your own address, e.g. 203.0.113.7
# ignoreip = 127.0.0.1/8 ::1 203.0.113.7

[sshd]
enabled = true
port = ssh
EOF
sudo systemctl enable fail2ban
sudo systemctl restart fail2ban
```

If your SSH runs on another port than 22, write that number instead of `ssh`
in `port = ssh`.

Check that it watches SSH (it may take a few seconds after the restart):

```bash
sudo fail2ban-client status sshd
```

It shows `Currently failed`, `Total banned` and the blocked addresses. On a
new server the numbers grow within hours. It works together with `ufw` and
with the provider's firewall.

If you block yourself (5 wrong passwords or keys in 10 minutes), wait an hour,
or log in from another network or through the provider's web console and
unblock your address:

```bash
sudo fail2ban-client set sshd unbanip 203.0.113.7
```

Two more good habits:

- **Log in with an SSH key**, not a password.
- **Keep the server updated.** Ubuntu installs security updates by itself
  every day. On Debian, switch that on with
  `sudo apt-get install -y unattended-upgrades` and
  `sudo dpkg-reconfigure -plow unattended-upgrades`. Some updates need a
  reboot (the file `/run/reboot-required` is there then). Do it with
  `sudo reboot` while nobody plays (step 8 shows how to check); the game
  server starts again by itself.

## 3. Copy your Theme Hospital files to the server

Find the folder with the game files: it has the folders **DATA**, **QDATA**,
**LEVELS** and **SOUND** inside. It is the folder you chose when the game first
asked where Theme Hospital is.

- GOG on a Mac: `/Applications/Theme Hospital.app/Contents/Resources/game`
- GOG on Windows: inside the folder GOG installed the game into (for example
  `C:\GOG Games\Theme Hospital`); look for the folder with DATA and QDATA in it.

Copy that whole folder to your home folder on the server and call it
`themehos`. (If a `~/themehos` from an earlier time is still there, delete it
on the server first with `rm -rf ~/themehos`, or the new copy lands inside
it.) Replace the folder and the server address with yours.

From a Mac (Terminal):

```bash
scp -r "/Applications/Theme Hospital.app/Contents/Resources/game" you@your.server:themehos
```

From Windows (PowerShell):

```powershell
scp -r "C:\GOG Games\Theme Hospital" you@your.server:themehos
```

Check on the server that it arrived (you should see DATA, QDATA, LEVELS, ...):

```bash
ls ~/themehos
```

## 4. Pick the game version

Every player and the server must run **the same release**. Open the releases
page: <https://github.com/openth-org/openth/releases>

- **Stable** releases have a version number, such as *OpenTH 1.9.0*; the
  newest is marked *Latest*. The script needs the release's **tag**, shown
  next to the title: `mp-stable-e10d761a` for 1.9.0. OpenTH's own servers
  run the newest stable release, except eu2.
- **Test** releases have tags like `mp-test-6e88bc59` and are marked
  *Pre-release*. eu2 runs the newest one.

Pick the newest stable release unless you want to try something new. Your
players download the same release for Windows, Mac, Linux or Android. (A
player whose game is too old or too new for your server is offered your
server's version in the game; see step 8.)

The script needs OpenTH 1.3.0 (27 November 2026) or newer. An older release
reads its settings under other names, so the script stops and says so (add
`--code master` to run an older release anyway).

## 5. Install the server

Log in to the server with SSH and run these two commands. Replace the
release name, and the welcome text (`--motd`, shown to players when they
connect) with your own:

```bash
curl -fsSLO https://raw.githubusercontent.com/openth-org/openth/master/mp_server/deploy/setup-referee-host.sh
sudo bash setup-referee-host.sh --release mp-stable-e10d761a --data ~/themehos --motd "Welcome to my OpenTH server"
```

Two more options, if you want them:

- `--port 47900`: another port than 47800 (then open that one in step 2
  instead).
- `--name myserver`: the server's name in the daily report (section 11).

The script installs what the server needs, makes a service account
`openth`, copies your game files to `/opt/openth/thdata` (readable only
by that account), downloads the server code, the game for the referee and
the release's game pack (step 8), and starts the server as a system service
that also starts by itself after a reboot. It ends with:

```
== Done: the server runs mp-stable-e10d761a with the referee on port 47800
```

Once it says Done, you can delete your copy in `~/themehos` if you like
(`rm -rf ~/themehos`); the server keeps its own.

## 6. Memory: swap and a crash guard

The script does not do this part; do it once, right after step 5.

When the memory runs out, Linux stops one program to free some: usually a
bot. Without the guard below, the whole server stops with it and every game
on it ends. With it, only that one program stops and the other games go on.
The swap gives the server room before it comes to that.

Make 4 GB of swap (if `swapon --show` already lists some, make only the
rest: `-l 3G` next to 1 GB that is there):

```bash
sudo fallocate -l 4G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
echo 'vm.swappiness=10' | sudo tee /etc/sysctl.d/99-openth-swap.conf
sudo sysctl -p /etc/sysctl.d/99-openth-swap.conf
```

(`swappiness=10` keeps the games in memory and uses the swap only when
memory is short.)

The crash guard:

```bash
sudo mkdir -p /etc/systemd/system/openth.service.d
printf '[Service]\nOOMPolicy=continue\n' | sudo tee /etc/systemd/system/openth.service.d/oom.conf
sudo systemctl daemon-reload
```

Both stay after a reboot and after every update with the script. Check with
`free -m`: the line `Swap:` shows 4095 in total.

## 7. Check that it works

Look at the server's log:

```bash
sudo journalctl -u openth -n 30
```

You should see these lines (the numbers differ):

```
headless referee enabled: /opt/openth/referee/e10d761a/game/openth
players must have build 659ace56 (mp-stable-e10d761a)
players must have Theme Hospital data 899c66d0
listening on 0.0.0.0:47800
```

`899c66d0` means the GOG edition. Players with another edition get the
referee's game at the start of each game (the log says `has Theme Hospital
data ... gets the referee's game`).

Then try it from the game: main menu, **Multiplayer**, type your server's
address with the port into the address box (for example
`203.0.113.25:47800`, or a name like `play.example.com:47800` if you have a
domain pointing at the server), your name, **Connect**. Make a room, click an
empty place to add a bot, and start: if the bot plays along, the referee
works.

To watch the log live while people play: `sudo journalctl -u openth -f`
(Ctrl+C to stop watching).

## 8. Updating to a new release

**Updating restarts the server and drops everybody who is playing.** Check
first that nobody is:

```bash
curl http://127.0.0.1:47800/health
```

`players=0 rooms=0` means the server is empty. (`players` counts bots and
referees too. If you chose another port, use it here instead of 47800.)

Then run the script again with the new release's tag, **without `--data`**
(the server keeps the game files from the first time):

```bash
curl -fsSLO https://raw.githubusercontent.com/openth-org/openth/master/mp_server/deploy/setup-referee-host.sh
sudo bash setup-referee-host.sh --release mp-stable-NEWNUMBER --motd "Welcome to my OpenTH server"
```

- **Give `--motd` and `--port` every time.** The script does not remember
  them: without `--port` a server on another port moves back to 47800, and
  without `--motd` the welcome text is the script's own again. It does
  remember `--name` and `--experts`.
- **To go back** to the release you had before, run the script with that
  release's tag.
- **Servers set up before 27 November 2026** have the first names: the
  service `corsixth-mp` (and `corsixth-mp-learn`, `corsixth-mp-report`),
  `/opt/corsixth-mp`, `/etc/corsixth-mp.env` and `-secrets.env`, the account
  `corsixth` and `/var/lib/corsixth`. The next run of the script moves them
  all to the `openth` names in this guide, with your secrets, the bots'
  learning and any drop-ins (like the crash guard of step 6). Settings with
  their first names (`CORSIXTH_MP_...`) still work.
- After the update, players with another version are offered **"Get the
  server's version of the game"** when they connect: the game downloads it
  (about 8 MB), restarts as that version and joins your server again. This
  works for players whose game is OpenTH 1.1.0 (22 November 2026) or newer,
  and only if the release has a game pack (all OpenTH releases do; the script
  says `no game pack` if not). Now and then a release also changes the game's
  engine, as 1.1.0 did: games from before it cannot fetch it this way.
  Players who cannot switch are told which release to download, with a link;
  they do that once.
- **Never** pass `--data /opt/openth/thdata/...`: the script empties that
  folder first, and your game files would be gone. To change the game files,
  copy them to `~/themehos` again as in step 3 and pass `--data ~/themehos`.

## 9. Everyday commands

| What | Command |
|---|---|
| Is it running? | `systemctl status openth` |
| Who is on it, and how busy it is | `curl http://127.0.0.1:47800/health` |
| Last 50 log lines | `sudo journalctl -u openth -n 50` |
| Watch the log | `sudo journalctl -u openth -f` |
| Restart (drops players) | `sudo systemctl restart openth` |
| Stop | `sudo systemctl stop openth` |
| Memory and swap in use | `free -m` |
| Addresses blocked by fail2ban | `sudo fail2ban-client status sshd` |
| Is a reboot due after updates? | `ls /run/reboot-required` (no such file: no) |
| The games' own logs | the folders in `/var/lib/openth/referee-work` (`sudo ls` to see them) |

The games' logs are deleted after 14 days, every night at 5:00 (Prague
time).

The `/health` line also works from outside
(`http://your.server:47800/health`), so a monitor such as Uptime Kuma can
watch your server; see "Monitoring" in
[`mp_server/README.md`](../../mp_server/README.md#monitoring).

## 10. Settings

The script writes `/etc/openth.env` and the service file **new on every
run**, so changes you make there are lost with the next update. Put your own
settings into a file next to the crash guard of step 6 instead, which the
script leaves alone. For example, for up to 16 connections from one address
and 12 bots at most:

```bash
sudo mkdir -p /etc/systemd/system/openth.service.d
sudo tee /etc/systemd/system/openth.service.d/settings.conf > /dev/null <<'EOF'
[Service]
Environment=OPENTH_MAX_PER_ADDRESS=16
Environment=OPENTH_MAX_BOTS=12
EOF
sudo systemctl daemon-reload
sudo systemctl restart openth
```

(The restart drops everybody who is playing.)

| Setting | Default | What it does |
|---|---|---|
| `OPENTH_MAX_PER_ADDRESS` | 8 | Connections from one internet address. Raise it if many people play from one home or club: they share one address |
| `OPENTH_MAX_CONNECTIONS` | 256 | Connections in all |
| `OPENTH_MAX_BOTS` | 24 | Bots in all rooms together. Below it, the next two decide |
| `OPENTH_BOT_CPU_MAX` | 85 | No new bot once the cores would be this busy, in percent |
| `OPENTH_BOT_MEM_SPARE_MB` | 400 | No new bot that would leave less free memory than this, in MB |

All settings are in
[`mp_server/README.md`](../../mp_server/README.md#settings). The ones the
script itself writes to `/etc/openth.env` (the welcome text, the release, the
referee's folders) cannot be changed this way: use the script's options.

## 11. Optional: advice for the bots, and Discord messages

Both read their secrets from `/etc/openth-secrets.env`, a file the script
never writes. Make it yourself, readable only by root and the service:

```bash
sudo touch /etc/openth-secrets.env
sudo chown root:openth /etc/openth-secrets.env
sudo chmod 640 /etc/openth-secrets.env
sudo nano /etc/openth-secrets.env
```

- **Advice for the bots:** hard bots ask a language model (Claude Haiku,
  through the Anthropic API) for a plan once a game week; hard and normal
  bots use it to answer players who speak to them in the chat and to do what
  they ask. Add a line `ANTHROPIC_API_KEY=...` with your key. Optional in the same file: `OPENTH_AI_MODEL` (default
  `claude-haiku-5-5`) and `OPENTH_AI_DAILY_USD`, the most it may cost a
  day (default 3 dollars). Without a key, or over the budget, the bots play on
  their own rules; easy bots never ask.
- **Daily report to Discord** at 7:00 (Europe/Prague): yesterday's games, how
  long, people and bots, and what the advice cost. Add a line
  `DISCORD_WEBHOOK_URL=https://discord.com/api/webhooks/...`. To name the
  server in the report, add `--name myserver` when you run the script (step 5
  or 8; default: the computer's name). Without the webhook nothing is posted.
- **A line when the server gets a new release** ("A new release,
  mp-stable-..., is now on server myserver. Details:" and a link to it):
  add a line `DISCORD_DEV_WEBHOOK_URL=https://discord.com/api/webhooks/...`
  with the webhook of the channel it should go to. It is posted when the
  script installs another release than the one before.

Restart the service after changing the file:
`sudo systemctl restart openth` (this drops everybody who is playing).

## 12. When something goes wrong

- **The game cannot connect at all:** the port is closed. Check the
  provider's firewall and `ufw` (step 2), and that the service runs
  (`systemctl status openth`).
- **"Other game version: get ... on GitHub":** the player's game is not the
  release the server runs, and it cannot fetch it by itself (too old, or the
  server's release has another engine; step 8). They download the release
  it names, once.
- **"Your Theme Hospital files differ from this server's":** only on a
  server without the referee (`OPENTH_DATA` set): the player's edition
  differs from the server's. With the referee such players are let in.
- **The script stops with "the game binary misses libraries":** the server
  is not Ubuntu 24.04+/Debian 13, or not x86_64.
- **The log says "referee build ... differs":** the server code and the
  referee are from different releases; run the script again with one
  `--release`.
- **A game got out of sync:** the referee repairs it by itself within a
  moment; the log shows `state of ...` lines about it. If you want the cause
  found, send those log lines to us, in an
  [issue on GitHub](https://github.com/openth-org/openth/issues) or on
  [Discord](https://openth.org/discord).
- **A bot left its game, or the whole server stopped, during a big game:**
  the memory ran out. `sudo journalctl -k | grep -i "out of memory"` shows
  it. Add the swap and the crash guard (step 6), or play with fewer bots.
- **"This server is too busy for more bots right now"**, or **"has no memory
  to spare"**: the machine is full. Wait until another game ends, play
  slower, or take a bigger server (step 1; the limits are in section 10).
- **"Too many connections" when several people play from one place:** they
  share one internet address, which may have 8 connections. Raise
  `OPENTH_MAX_PER_ADDRESS` (section 10).

## 13. Good to know

- Passwords and game traffic are **not encrypted**. Room passwords only keep
  strangers out of a room; do not use a password you use anywhere else.
- Keep the server updated, log in with SSH keys only, and keep fail2ban on
  (step 2).
- Without a referee, a lighter server without game files exists too (Docker,
  [`vps-guide.md`](vps-guide.md), or plain Python on any computer), but there
  a game that gets out of sync ends, a player who left cannot come back, and
  there are no bots.
  The technical details of the referee are in [`referee.md`](referee.md).
- **On a LAN without the internet:** the plain server runs on any computer on
  your network, Windows included; see "Playing on a LAN" in
  [`mp_server/README.md`](../../mp_server/README.md). This setup with the
  referee works on a LAN too (a Linux x86-64 computer); it needs the internet
  only while the script downloads the release.

## 14. Optional: bots that learn from your best players

Off unless you name players, and you do not need it: OpenTH's own servers
stopped using it in December 2026, as the bots build well enough without.

With it, normal and hard bots learn to build like the players you name: the
size of each room, where the furniture goes, and, on a map and starting
place such a player has played, their whole hospital. Name the players
(their names in the game, any case, separated by commas) when you install
or update:

```bash
sudo bash setup-referee-host.sh --release mp-stable-NEWNUMBER --motd "Welcome to my OpenTH server" --experts "Argus,Matroftt"
```

The names are kept for later updates; `--experts none` stops it.

- **What is saved:** while one of them plays, the game is saved at the end of
  every game year and when it ends, into `/var/lib/openth/learn/saves` (a few
  MB each). Tell the players you name about it. In a shared hospital only
  what they built themselves counts, and a hospital a bot played for a while
  is left out.
- **When the bots learn:** every morning at 6:30 (Prague time). Games started
  after that use it. To learn at once: `sudo systemctl start openth-learn`.
- **What they learnt:** `sudo journalctl -u openth-learn -n 20`. The daily
  Discord report (section 11) names it too.
- **To start over:** stop the service and delete `layouts.jsonl` and
  `learned.lua` in `/var/lib/openth/learn` (the saves stay; delete
  `state.json` too to learn from them again).
- **For another server:** copy `layouts.jsonl` into the same folder there
  (owned by `openth`) and run `sudo systemctl start openth-learn` on it.
