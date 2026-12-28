# Ranked Scrolling: server setup guide

A Ranked Scrolling server holds the accounts, friends, messages, reactions and leaderboard
of its players. It never downloads or stores videos (only links), so it runs fine on
almost anything: an old PC, a Raspberry Pi-class machine, a small VPS (about 30 MB of RAM
when idle).

- [1. Download](#1-download)
- [2. Quick start: Windows](#2-quick-start-windows)
- [3. Quick start: Linux](#3-quick-start-linux)
- [4. Letting players connect](#4-letting-players-connect)
- [5. Secure connection over the internet (recommended)](#5-secure-connection-over-the-internet-recommended)
- [6. Run it in the background](#6-run-it-in-the-background)
- [7. Updating](#7-updating)
- [8. Backups](#8-backups)
- [9. Command-line options](#9-command-line-options)
- [10. Troubleshooting](#10-troubleshooting)

---

## 1. Download

From the [latest release](https://github.com/Nexucss/RankedScrolling-Releases/releases/latest):

| System | File |
|---|---|
| Windows 10/11, 64-bit | `rs-server-<version>-windows-x64.zip` |
| Linux, 64-bit (glibc 2.35+: Ubuntu 22.04+, Debian 12+, Fedora 36+…) | `rs-server-<version>-linux-x64.tar.gz` |

Each package is self-contained: nothing else to install.

```
rs-server-<version>-…/
├── bin/                 the server (rs-server / rs-server.exe) and its libraries
├── start-server.bat     Windows: double-click to start
├── start-server.sh      Linux: ./start-server.sh to start
├── rs-server.service    Linux: systemd service (section 6)
├── Caddyfile            HTTPS reverse proxy example (section 5)
└── SERVER-GUIDE.md      this guide
```

## 2. Quick start: Windows

1. Extract the zip somewhere permanent, for example `C:\RankedScrolling`.
2. Double-click **`start-server.bat`**. A window opens with:
   ```
   Ranked Scrolling server listening on 0.0.0.0:7777
   ```
3. If Windows Firewall asks, allow access on **private networks** (and public networks
   only if you know you need it).

Keep the window open: closing it (or Ctrl+C) stops the server. The database is created in
`data\ranked.db`, next to `start-server.bat`.

## 3. Quick start: Linux

```bash
tar xzf rs-server-<version>-linux-x64.tar.gz
cd rs-server-<version>-linux-x64
./start-server.sh
```

The database is created in `data/ranked.db`, next to `start-server.sh`. Ctrl+C stops the
server. To keep it running for good, see [section 6](#6-run-it-in-the-background).

## 4. Letting players connect

Players type the server address in the **▸ Server** field of the app's login screen.

| Players are… | Address to give them |
|---|---|
| On the same PC (testing) | `127.0.0.1` |
| On the same home network | the server's local IP, e.g. `192.168.1.20` |
| Anywhere on the internet | see below, ideally `wss://your-domain` (section 5) |

The app adds the default port (`:7777`) automatically, so `192.168.1.20` is enough.

**Finding the local IP**: Windows: run `ipconfig` and look for *IPv4 Address*.
Linux: run `hostname -I`.

**Opening the firewall** (if players on your network can't connect):

- Windows (PowerShell as administrator):
  ```powershell
  New-NetFirewallRule -DisplayName "Ranked Scrolling" -Direction Inbound -Protocol TCP -LocalPort 7777 -Action Allow
  ```
- Linux: `sudo ufw allow 7777/tcp` (Ubuntu/Debian) or
  `sudo firewall-cmd --permanent --add-port=7777/tcp && sudo firewall-cmd --reload` (Fedora).

**Over the internet without a domain**: forward TCP port 7777 on your router to the
server's local IP, then give players your public IP (e.g. `ws://203.0.113.7`). This works,
but the connection is **not encrypted**: prefer section 5 as soon as you can.

## 5. Secure connection over the internet (recommended)

Put [Caddy](https://caddyserver.com) in front of the server: it gets a free HTTPS
certificate automatically, and players connect with `wss://your-domain` (encrypted).

You need a domain name (or a free subdomain from a dynamic DNS service) pointing to your
server's public IP, and ports 80 and 443 open/forwarded to it.

1. Start the server so it only listens locally: add `--host 127.0.0.1`
   (in `start-server.bat`/`.sh`, or it's already the case in `rs-server.service`).
2. Install Caddy ([download](https://caddyserver.com/download), or your Linux package manager).
3. Edit the provided `Caddyfile`: replace `ranked.example.com` with your domain.
4. Run `caddy run --config Caddyfile` (or install it as a service, see Caddy's docs).
5. Players use `wss://your-domain` as the server address.

Port 7777 no longer needs to be open to the internet: only 80 and 443 are.

### Videos for phones (port 7778)

Phones can't download TikTok / Instagram / YouTube videos themselves. The server does it
for them, **only for the videos players send each other**: it keeps an MP4 copy for 3 days
(5 GB max, oldest deleted first) and serves it on port **7778** (`/media/…`). Phones then
play the video natively, like in the platforms' own apps. Without a copy (or with an
older server), phones fall back to the platforms' embedded players.

- It needs **yt-dlp** (downloaded automatically next to the database, updated daily) and
  **ffmpeg** (`sudo apt install ffmpeg` on Ubuntu/Debian; on Windows, put `ffmpeg.exe`
  next to `rs-server.exe` or pass `--ffmpeg`).
- Behind Caddy, the provided `Caddyfile` already sends `/media/` to port 7778.
- Behind **Nginx**, add this to the server block that proxies `wss://` to port 7777:
  ```nginx
  location /media/ {
      proxy_pass http://127.0.0.1:7778;
      proxy_buffering off;
  }
  ```
- Without a proxy (local network), players' apps use `http://<server>:7778` directly:
  open port 7778 in the firewall like 7777.
- YouTube sometimes refuses servers ("Sign in to confirm you're not a bot"): those
  videos simply use YouTube's player on phones. `--cookies cookies.txt` (exported from a
  browser where you're logged in, ideally with a spare account) fixes it.
- Don't want it? `--no-media`: phones use the embedded players, as before.

### Notifications (ntfy)

Players can get a notification on their phone when a friend sends a video or a message,
even with the app closed, through the free [ntfy](https://ntfy.sh) app (Profile →
Notifications). Each player gets a private random topic; the server only pushes when none
of their apps is open, at most a few per minute. Pushes go to `https://ntfy.sh` by default;
`--ntfy https://ntfy.your-domain` uses your own ntfy server, `--ntfy off` disables them.

## 6. Run it in the background

### Linux: systemd service (starts on boot, restarts on crash)

```bash
sudo cp -r rs-server-<version>-linux-x64 /opt/ranked-scrolling
sudo useradd --system --home /var/lib/ranked-scrolling --create-home rs
sudo cp /opt/ranked-scrolling/rs-server.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now rs-server
sudo install -m755 /opt/ranked-scrolling/update-server.sh /usr/local/bin/rs-update   # for updates (section 7)
```

- Status and logs: `systemctl status rs-server` and `journalctl -u rs-server -f`
- Database: `/var/lib/ranked-scrolling/ranked.db`
- The service listens on `127.0.0.1` only (meant to be used with Caddy, section 5). For
  local network play without Caddy, edit `/etc/systemd/system/rs-server.service`, replace
  `--host 127.0.0.1` with `--host 0.0.0.0`, then
  `sudo systemctl daemon-reload && sudo systemctl restart rs-server`.

### Windows: start with Windows

The simplest way: press `Win+R`, type `shell:startup`, and put a **shortcut** to
`start-server.bat` in that folder. The server starts (in a window) every time you log in.

To run it without anyone logged in, use Task Scheduler (PowerShell as administrator,
adapt the path):

```powershell
$dir = "C:\RankedScrolling"
$action = New-ScheduledTaskAction -Execute "$dir\bin\rs-server.exe" -Argument "--port 7777 --db `"$dir\data\ranked.db`"" -WorkingDirectory $dir
$trigger = New-ScheduledTaskTrigger -AtStartup
$settings = New-ScheduledTaskSettingsSet -RestartCount 3 -RestartInterval (New-TimeSpan -Minutes 1) -ExecutionTimeLimit 0
Register-ScheduledTask -TaskName "Ranked Scrolling server" -Action $action -Trigger $trigger -Settings $settings -User "SYSTEM" -RunLevel Highest
```

Stop/start it from the Task Scheduler app, or with
`Stop-ScheduledTask "Ranked Scrolling server"` / `Start-ScheduledTask "Ranked Scrolling server"`.

## 7. Updating

The server checks for new versions at startup and once a day, and writes a line in its
log when one is out:

```
New server version available: 1.1.0 (installed: 1.0.0) → https://…
```

Players' apps also tell them when your server is too old for their version ("Let its
host know").

### Linux with systemd: one command

```bash
sudo rs-update            # asks before updating
sudo rs-update --check    # only tells whether a new version is out
```

It downloads the new version and checks that it runs, stops the server, **backs up the
database** (`/var/lib/ranked-scrolling/backups/`, the last 10 are kept), swaps the program
folder, starts the server and checks that it stays up. If the new version doesn't start, it puts
the previous version and the database back by itself. Players are disconnected for a few
seconds; their apps reconnect on their own.

The previous version stays in `/opt/ranked-scrolling.old`. To go back to it by hand:
`sudo systemctl stop rs-server`, `sudo rm -rf /opt/ranked-scrolling`,
`sudo mv /opt/ranked-scrolling.old /opt/ranked-scrolling`, put the backup from `backups/` back
as `ranked.db` (the new version may have upgraded it), then `sudo systemctl start rs-server`.

Package downloaded by hand: `sudo rs-update --file rs-server-<version>-linux-x64.tar.gz`.

### By hand (Windows, or without systemd)

1. **Back up** the database (section 8).
2. Stop the server.
3. Replace the `bin` folder with the one from the new package (keep your `data` folder,
   and your edited `start-server` script or `Caddyfile` if you changed them).
4. Start the server. The database is upgraded automatically on the first start.


## 8. Backups

Everything is in **one file**: `ranked.db` (plus `ranked.db-wal` and `ranked.db-shm` while
the server runs).

- Simplest: stop the server, copy `ranked.db`, start it again.
- Without stopping (Linux, `sqlite3` installed):
  `sqlite3 /var/lib/ranked-scrolling/ranked.db ".backup '/backups/ranked-$(date +%F).db'"`

To restore, stop the server and put the backup back as `ranked.db` (delete the `-wal` and
`-shm` files next to it first).

## 9. Command-line options

| Option | Default | Description |
|---|---|---|
| `--host <address>` | `0.0.0.0` | Address to listen on. `127.0.0.1` = this machine only (behind Caddy). |
| `--port <port>` | `7777` | Port to listen on. |
| `--db <file>` | `ranked.db` | Database file (its folder is created if needed). |
| `--no-update-check` | | Don't check for new versions. |
| `--no-media` | | No video copies for phones (they use the platforms' players). |
| `--media-port <port>` | `7778` | Port of the video copies (`/media/…`). |
| `--media-dir <folder>` | `<database folder>/media` | Where the copies are kept. |
| `--media-url <url>` | | Public address of `/media/` if it isn't on the same host as `wss://`. |
| `--media-max-gb <n>` | `5` | Disk space for the copies. |
| `--media-days <n>` | `3` | How long a copy is kept. |
| `--ytdlp <file>` / `--ffmpeg <file>` | auto | Paths of yt-dlp / ffmpeg. |
| `--cookies <file>` | | Cookies (Netscape format) for yt-dlp, e.g. for YouTube. |
| `--ntfy <url>` \| `off` | `https://ntfy.sh` | Phone notifications server. |
| `--version` | | Print the version. |
| `--help` | | List the options. |

## 10. Troubleshooting

| Problem | Fix |
|---|---|
| `Cannot listen: …` (port already in use) | Another program (or another copy of the server) uses port 7777. Stop it, or use `--port 7778` and give players `address:7778`. |
| Players get "Cannot reach the server" | Check the address, that the server is running, the firewall (section 4) and, over the internet, the router port forwarding. |
| Players see "This server is too old for your app" | Update the server (section 7). |
| Players see "Your app is too old for this server" | They must update their app (the banner offers the download). |
| Linux: `GLIBC_2.xx not found` | Your distribution is too old: use a more recent one (Ubuntu 22.04+, Debian 12+). |
| Windows: "Windows protected your PC" | Click **More info → Run anyway** (the files are not code-signed yet). |
| Phones play videos in the platform's player instead of natively | The server can't make a copy: check `journalctl -u rs-server` (ffmpeg missing? YouTube asking to sign in? `/media/` not proxied?). |
| A player forgot their password | There is no password reset yet: they need a new account. |

Security notes: passwords are hashed (PBKDF2-SHA256) and never stored in clear; sessions
expire after 90 days; requests are rate-limited per connection. Over the internet, always
prefer `wss://` (section 5).
