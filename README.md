<div align="center">

<img src="static/img/logo.svg" alt="Void OS logo" width="96">

# Void OS

**Your home server in one browser tab.** Files, apps, a terminal, remote access, cloud sync and an intercom — on a Raspberry Pi, any Linux box, macOS or Windows.

<img src="docs/screenshots/dashboard.png" alt="Void OS dashboard" width="900">

<sub>The Architect &mdash; <a href="https://github.com/Ishaan1313">corruptedarc</a></sub>

</div>

> This repository holds the **releases and installers** of Void OS. Installs update themselves from here; the source is private.

---

## ⚡ Install in one line

One file per system. It downloads Void OS, installs everything it needs and sets it up (service, `voidos` command, first-run wizard).

**🐧 Linux · 🍓 Raspberry Pi · 🍎 macOS**
```bash
curl -fsSL https://raw.githubusercontent.com/Ishaan1313/voidos-releases/main/install.sh | bash
```

**🪟 Windows 10 / 11** (PowerShell)
```powershell
irm https://raw.githubusercontent.com/Ishaan1313/voidos-releases/main/install.ps1 | iex
```

When it finishes it prints the address to open (`http://localhost:7777`). Create your account there: **the first account becomes the Super User, so do it right away.**
Run the same line again any time to refresh the program files; your `.env` and data are kept.

<details>
<summary>⚙️ Options (port, folders, unattended, another install folder)</summary>

```bash
# Linux / macOS: options go after "bash -s --"
curl -fsSL https://raw.githubusercontent.com/Ishaan1313/voidos-releases/main/install.sh | bash -s -- --yes --port 8080
VOIDOS_DIR=/opt/voidos curl -fsSL https://raw.githubusercontent.com/Ishaan1313/voidos-releases/main/install.sh | bash
```
```powershell
# Windows: set variables first
$env:VOIDOS_YES = '1'               # no questions
$env:VOIDOS_DIR = 'D:\voidos'       # another install folder
irm https://raw.githubusercontent.com/Ishaan1313/voidos-releases/main/install.ps1 | iex
```
Every option is listed by `bash "scripts/install.sh" --help` / `.\install.ps1 -Help`.
</details>

---

## 📸 A look around

<table>
<tr>
<td width="50%"><img src="docs/screenshots/files.png" alt="Files"><br><sub>📁 <b>Files</b> — resumable uploads, share links, Recycle Bin, WebDAV, drives</sub></td>
</tr>
<tr>
<td><img src="docs/screenshots/appstore.png" alt="App Store"><br><sub>🛍️ <b>App Store</b> — 180 apps, one click each, previewed before install</sub></td>
<td><img src="docs/screenshots/terminal.png" alt="Terminal"><br><sub>💻 <b>Terminal</b> — real shells in the browser, several tabs, kept running between pages</sub></td>
</tr>
<tr>
<td><img src="docs/screenshots/access-control.png" alt="Access control"><br><sub>👥 <b>People</b> — Super User, Admin and Guest ranks, switches that act instantly</sub></td>
<td><img src="docs/screenshots/intercom.png" alt="Intercom"><br><sub>🎙️ <b>Intercom</b> — talk to speakers and microphones on the server, Bluetooth too</sub></td>
</tr>
</table>

### 🎨 Five themes

<table>
<tr>
<td><img src="docs/screenshots/theme-void.png" alt="Void"><br><sub>Void</sub></td>
<td><img src="docs/screenshots/theme-emerald.png" alt="Emerald"><br><sub>Emerald</sub></td>
</tr>
<tr>
<td><img src="docs/screenshots/theme-crimson.png" alt="Crimson"><br><sub>Crimson</sub></td>
<td><img src="docs/screenshots/theme-light.png" alt="Light"><br><sub>Light</sub></td>
</tr>
</table>

<sub>Plus <b>Horizon</b> (blue); <b>Void</b> (purple) is the default. Pick yours in <i>Settings → Appearance</i>.</sub>

<img src="docs/screenshots/settings-appearance.png" alt="Settings: appearance" width="700">

---

## ✨ What you get

| | |
|---|---|
| 📁 **Files** | Browse, upload any size (resumable), share links with PINs, Recycle Bin, search, WebDAV network drive, USB drives and SMB/NFS shares |
| 🪟 **PC and phone sync** | The Windows and Android apps keep a folder on your PC or phone the same as one in Files, sending only what changed |
| 🛍️ **Apps** | A 180-app Docker App Store (refreshable without updating Void OS), dashboard tiles, container management |
| 🌍 **Remote access** | A built-in Cloudflare Quick Tunnel (no account, no open ports), a separate tunnel per app, a PIN gate in front of tunneled apps |
| 💻 **Terminal** | Real shells in the browser, as many tabs as you like |
| ☁️ **Cloud** | Dropbox and Google Drive: browse, import, export, continuous two-way sync |
| 🎙️ **Intercom** | Talk to, or listen through, named rooms (speakers and microphones on the server, Bluetooth or not) from anywhere |
| 👥 **People** | Super User, Admin and Guest ranks, per-permission switches that take effect instantly, sessions, activity log, guest quotas, optional two-factor sign-in |
| 🎨 **Interface** | Classic sidebar layout (Modern Fluid coming), themes |
| 🔔 **Notifications** | An in-app bell plus email, Discord and Telegram |
| 🔄 **Updates** | One click from GitHub releases; app list refreshable on its own |

---

## 📑 Contents

0. [Install in one line](#-install-in-one-line)
1. [Install in detail](#-install-in-detail)
2. [First run](#-first-run)
3. [Using Void OS](#-using-void-os) — interface, files, apps, terminal
4. [PC sync (Windows app)](#-pc-sync-windows-app) and [cloud storage](#-cloud-storage)
5. [External storage](#-external-storage)
6. [Intercom](#-intercom)
7. [Hive Network](#-hive-network), [remote access](#-remote-access), [WordPress](#-wordpress-on-this-server) and [Firewall](#-firewall)
8. [Users and permissions](#-users-and-permissions) — including [two-factor sign-in](#two-factor-sign-in)
9. [Photos](#-photos)
10. [Chat](#-chat)
11. [Notifications](#-notifications)
12. [Configuration](#-configuration)
13. [Updates](#-updates)
14. [Backup and restore](#-backup-and-restore)
15. [Troubleshooting](#-troubleshooting)
16. [Platform notes](#-platform-notes)
17. [Security](#-security)

---

## 📦 Install in detail

**Needs:** Python 3.10 or newer (the installer fetches it if it's missing), about 1 GB of RAM, and Docker only if you want the App Store. Works on Raspberry Pi OS, Debian, Ubuntu, Fedora/RHEL, Arch, openSUSE, Alpine, macOS and Windows 10/11.

### From a downloaded copy

Download or clone the repository, then from inside its folder:

```bash
bash "scripts/install.sh"                 # Linux, Raspberry Pi, macOS
```
On Windows, double-click **`scripts\install.cmd`** (it runs `install.ps1` beside it).

The installer asks a few questions up front (port, files folder, optional features), then runs on its own. It checks the system, finds or installs Python, installs Void OS's packages into a private `.venv/` folder, installs the tools for any optional features you picked, creates your `.env` with a fresh secret key, sets Void OS to start automatically (a systemd service, launchd on macOS, or a Startup shortcut on Windows), starts it, and prints the address to open. It needs administrator rights, because it installs system packages and a service: on Linux it re-runs itself with `sudo` (or start it that way), and on Windows it asks for the UAC prompt and continues in an elevated window. Void OS itself still runs as your own account, not as root. Everything is logged to `install.log`.

Useful options:

```bash
bash "scripts/install.sh" --yes                               # no questions, defaults
bash "scripts/install.sh" --port 8080 --file-root /media/STORAGE
bash "scripts/install.sh" --with tunnel,sync --without docker
bash "scripts/install.sh" --private-python                    # isolated Python even if the system has one
bash "scripts/install.sh" --no-service --no-start
bash "scripts/install.sh" --uninstall
```
```powershell
"scripts\install.cmd" -Yes
"scripts\install.cmd" -Port 8080 -FileRoot D:\VoidFiles -With tunnel,sync
"scripts\install.cmd" -Uninstall
```

On Linux and macOS the installer sets up **everything** Void OS can use by default (Docker, USB and network-share tools, cloudflared and Node for remote access, rclone, and Bluetooth/PipeWire audio), so nothing is missing later; use `--without` to skip any. Installing cloudflared does not switch the public tunnel on. The password-less mount rule is the one thing that stays off unless you ask for it (`--with mount`).

On Linux with NetworkManager it also tells the machine to **keep asking the router for an address**. After a power cut the machine is often up before the router, and
Linux would otherwise give up after 45 seconds and stay unreachable until restarted.

- The setting is `ipv4.dhcp-timeout=2147483647` (no limit) in `/etc/NetworkManager/conf.d/50-voidos-keep-asking.conf`, for every connection that has no timeout of
  its own. It is on by default, for servers and nodes; uninstalling removes it. Deleting the file turns it off until the installer is run again.
- `voidos update` doesn't run the installer, so an existing install gets it from `voidos reinstall`.
- `voidos url` leaves out Docker's internal addresses and says so when there is no address from the network.

It also installs a **`voidos`** command:

```bash
voidos start        # start it           voidos logs        # last 100 lines, then follow live
voidos stop         # stop it            voidos logs 500    # the last 500 lines
voidos restart      # after editing .env voidos status      # running? where?
voidos config       # edit .env          voidos enable|disable   # start at boot or not
voidos update       # download the newest release, check it, install it and restart (keeps your data)
voidos update --check   # only say whether a newer release exists
voidos reinstall    # re-run the whole installer (keeps your data)
```

`voidos logs` tidies the output: a time column, messages lined up, warnings in
yellow, errors and tracebacks in red, systemd's own notes dimmed. `voidos logs
--raw` shows the untouched journal. Use `voidos logs`, not `journalctl` directly:
the journal's own lines carry the date, the host name and the process id on every
line, which is what made the output hard to read.

One request is one line, with the columns lined up and the address last, and the
status number coloured (green 2xx, cyan 3xx, yellow 4xx, red 5xx):

```
14:47:03  200  GET       771 B     3 ms  /api/stats
14:47:03  404  GET       146 B     1 ms  /api/nothing
14:47:04  500  POST         -    12 ms  /api/boom
```

The referrer and the browser's name are no longer written (they made every line wrap
three times over), and each line is printed once (Gunicorn used to print every request
twice). The `voidos` command is copied to `/usr/local/bin` by the installer; Void OS now
renews that copy by itself a little after it starts whenever the one in `scripts/` is
newer, so an update brings the newest `voidos logs` too. If it isn't allowed to write
there (root owns the folder and there is no passwordless `sudo`) it prints the one
`sudo install ...` command to run by hand.

After you create the first account, a **setup wizard** asks for every setting in `.env` (basics first, then one optional step per group of advanced settings, then a review). Anything left alone keeps its default. It ends with a list of what setup doesn't ask about (two-factor,
remote access, the phone app and Google push, calls, the assistant, Discord, Void Pass and more) and where each is switched on.

Re-running the installer is safe: it keeps your `.env` and all data. Uninstalling removes the service and the Python environment but keeps your files, `.env` and Void OS's data. The `scripts` folder holds the installers and `.env.example`; leave it in place.

### First account, and what protects it

The first account becomes the Super User, and it is created by whoever opens the page first.
Create it straight after installing, before the address is shared.

**On a server reached from the internet** (a public IP or a tunnel), setup also asks for a **setup code**, so a stranger
can't claim a new server. Run `voidos setup-code` on the server to see it. From your home network or the server itself
nothing is asked, and the code is deleted once the account exists.

A few rules worth knowing:

- **Void OS's own files are never reachable from Files, WebDAV, share links or search.**
  This matters when the files folder contains the app folder (older installs used the whole
  home folder): without it an Admin could read the secret key and edit `users.json`.
- **Elevated host access is the Super User's call.** An app that wants the Docker socket, a
  privileged container or a host mount (Portainer, Netdata, Home Assistant...) can only be
  approved by the Super User, and new Admins start with the Docker permission off.
- **Terminal access is the Super User's call too.** A terminal is a shell as the account
  Void OS runs as, and that account can read Void OS's settings. Only the Super User can
  grant it. To keep shells away from those files altogether, set `VOID_TERMINAL_USER` to a
  separate low-privilege account (Linux/macOS; needs a sudoers rule for Void OS's user).
- **Sign-in is throttled per account as well as per address** (10 wrong passwords in 15
  minutes pause that account for 5 minutes), and IPv6 visitors are counted by /64.

### Without the installer

```bash
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt       # Windows: .venv\Scripts\pip ...
.venv/bin/python voidos.py                      # creates .env on first start
```

The first start creates `.env` as a full copy of `scripts/.env.example` (every
setting, commented out with its default) with a fresh secret key, and carries on.
Edit `.env` afterwards if you want a different files folder or port.

To start on boot yourself, a systemd unit like this works (adjust the user and
paths):

```ini
[Unit]
Description=Void OS home server
After=network-online.target docker.service
Wants=network-online.target

[Service]
User=pi
WorkingDirectory=/home/pi/voidos
ExecStart=/home/pi/voidos/.venv/bin/python /home/pi/voidos/voidos.py
Restart=always
Environment=PYTHONUNBUFFERED=1

[Install]
WantedBy=multi-user.target
```

Use **`Restart=always`** (not `on-failure`): the in-app *Restart Void OS*
button stops the whole server and relies on the service manager to start it
again. And don't add `EnvironmentFile=`: Void OS reads `.env` itself, and
systemd can't parse the inline `# comments` `.env` uses.

---

## 🚀 First run

Open the address the installer printed (default `http://localhost:7777`). With
no accounts yet, a **setup wizard** appears:

1. **Account** — the first account becomes the **Super User**.
2. **Storage** — server name, where files live, where installed apps keep data.
3. **Access and security** — guest storage quota, maximum upload size, default
   interface, whether the Terminal is on, and an optional Super User Key.
4. **Integrations** (optional) — Dropbox / Google Drive API credentials.
5. **Review** — shows exactly what will be written to `.env`, then saves.

Every step after the account can be skipped and revisited later at `/setup`.
Closing the tab mid-way resumes where you left off. Settings stored in `.env`
take effect after a restart, and the wizard offers **Restart now**.

The setup page shows the black hole with an orbit that fills as you go; the steps beside it can be pressed to move around (**Back** reaches your account again, so a
mistyped username or password can be put right until setup is finished), a changed field is marked and can be undone, and
the review takes you back to whichever change you press. After **Finish setup** a last screen lists the features that are switched on inside Void OS; pick one to have it
opened first. It ends with the logo alone in the middle and a **Restart now** button. That reboots the **whole machine** where Void OS is allowed to (root or passwordless
`sudo` on Linux, or Windows), and otherwise restarts only Void OS; **Not now** (or *I'll restart it myself*) goes straight in. On Windows, Void OS starts at sign-in, so it is
back once you sign in again. *Skip setup* skips all of this.

---

## 🧭 Using Void OS

### The interface

Void OS uses the **Classic** layout, a sidebar with every section. A second
layout, **Modern Fluid**, is coming and will be chosen in **Settings → Appearance**.
(The old Home screen layout was removed; accounts that used it open as Classic.)
Right-click or long-press an app tile for Open / Copy link, and Edit / Remove for admins.

The **Dashboard** opens with a one-line status ("Everything's running…", or the
specific problem), your app tiles, and a **Server** panel with processor and
memory gauges, network speed, and a capacity bar per drive.

**Themes and wallpaper:** six colour themes. Photo wallpapers are switched off for now.

**Settings** has a category list on the left and one page at a time:
*Account*, *Appearance* (theme, background, layout, effects), *Security*
(password, two-factor) and *Storage & cloud* for everyone; *Notifications* and
*Remote access* for Admins; *Updates & backup* for the Super User. On a phone the
list becomes a row of tabs.

**Something went wrong on this page.** If a page really does fail, you get a short
message with a reference code; an Admin finds it under **Access Control → Error Log**, where each entry says
*why* in plain words (the cause, where in the code, and what the page had just been doing). Errors that
come from a page you'd already left, a connection blip, or the terminal closing are logged as
"harmless" and don't interrupt you.

**Install as an app:** most browsers offer *Install* / *Add to Home Screen*,
giving Void OS its own window and icon. Only static files are cached, never
pages or data.

**Connection lost:** if the server stops answering, the page dims and shows
*Trying to Reconnect* with a countdown. Blips under about 1.5 seconds never show
it. When the server is back, the screen disappears and the view refreshes; if
your session didn't survive, you're sent to the sign-in page.

**Your rank updates live.** If an admin promotes, demotes or changes the
permissions of someone who is signed in, that person's open tab updates at
once: the rank badge, the menu, and the page they're on are redrawn, and if
they're on a section they've lost they're taken back to the Dashboard.

### Files

```
VOID_FILE_ROOT/
├── Shared/                everyone can read and write
├── Users/
│   ├── alice/             alice's "My Files" (admins can open everyone's)
│   └── bob/
└── Drives/                USB drives and network shares, one folder each
```

These are created for you, and the folders have the same names in Files, WebDAV
and on disk. **Every account has a My Files folder**, Admins and the Super User
included, with Documents, Downloads, Pictures, Music, Videos and Desktop inside.

The Files sidebar (Drives is last, below Advanced and Cloud; admins and the Super User can hide a drive from the list for everyone with the eye button, and bring it back with *Show hidden drives*; hiding never unmounts anything):

| Entry | What it opens | Who sees it |
|---|---|---|
| **My Files** (and the folders in it) | `Users/<you>` | everyone |
| **Shared** | `Shared` | everyone |
| **Users** | `Users` (everyone's My Files) | Admins and the Super User |
| **Drives** | each connected USB drive or share, listed by name | Admins and the Super User |
| **Server files** | the whole Files root (`Shared`, `Users`, `Drives`) | Admins and the Super User |
| **App data** | the App Store apps' data folders | the Super User |
| **System root (/)** / **System drive (C:)** | the machine's own `/` (Linux, Raspberry Pi, macOS), or the system drive on Windows | the Super User |
| **Trash**, **Cloud** | Recycle Bin, Dropbox / Google Drive | everyone / when set up |

The arrow beside **My Files** folds its folder list away (remembered in your browser).

The **System root** is for looking around and fixing things on the machine itself. Only the Super User can open it. You can browse, open and edit text files, upload, make folders, rename, copy, move and delete there; nothing in it can go to the Recycle Bin, be shared or be synced, and `/`, every top-level system folder, the folders that contain Void OS or your files, and a few critical files (`/etc/passwd`, `/etc/shadow`, `/etc/fstab`, ...) can't be renamed, moved or deleted. Void OS's own files (`.env`, the user list, ...) are visible here too, since the Super User owns the machine; zips and searches still leave them out. On Windows it is the system drive (`C:`, or wherever Windows is installed), and `C:\Windows\System32` and the other top-level folders are protected the same way.

Opening Files lands you in My Files. Guests (and Admins whose "Guest files"
permission is off) only ever see My Files and Shared. The structural folders
(the root, `Shared`, `Users`, each person's folder, `Drives` and each mounted
drive) can't be deleted, moved or renamed by anyone — they don't offer those
actions in the menus either. The Recycle Bin is a hidden `.void-trash/` folder.

**If the storage drive goes missing.** Void OS keeps a small marker file (`.void-root`) in the
Files folder and remembers its id. While that marker isn't readable and matching (the drive was
unplugged and only an empty mount point is left, or a different drive is mounted there), the Files
routes, uploads, trash, share links, WebDAV, USB/network-share mounting and cloud sync all answer
*"The storage drive isn't present"* and do nothing, instead of writing onto the system disk in the
drive's place. A red bar shows across the page and cloud syncs are paused (not deleted) at once. The admins
are only **notified if the drive is still missing after 45 seconds** (`VOID_ROOT_GRACE_S`), so a drive that Void OS
or the system mounts a moment after start-up is not announced at all. If it was announced, that error is taken
down when the drive returns and "The storage drive is back" replaces it. When the drive is back, everything resumes
by itself, with no restart. Accounts,
settings and logs live in the Void OS folder, so Void OS itself keeps running. The folder has to be
writable by the Void OS user for the marker to be created (without one, no check is done).
Docker apps whose data is under the Files folder are not stopped.

**The Super User keeps the server itself.** The system root (`/`, or the system drive on Windows) is not the storage
drive, so Files still opens it: listing, reading, editing, uploading, copying, zipping and deleting all work there, and
opening Files goes straight to it. Admins and everyone else still see "not present". How it works: the pause
(`rootguard._gate`) is lifted only for a Super User request whose every path is in the system root
(`rootguard._system_only`); `_safe()` still asks for the Super User and the Super User Key, and refuses any system path
that leads back into the storage folder (with the drive away that is an empty mount point). The Recycle Bin stays paused.
Temporary files (upload spooling, zips, document previews), which normally live on the storage drive, go to the app's
`tmp/` folder until the drive is back.

**Upgrading from an older version.** Older installs used `home/shared`,
`home/personal` and `external`. On the first start they're renamed to `Shared`,
`Users` and `Drives`, and share links, sync pairs and Recycle Bin records are
updated to match. If a rename can't be done safely (the new name already holds
something, or a drive is busy), that one folder keeps its old name and
everything keeps working.

**Opening files.** Click a file to preview it without downloading it. Pictures,
video, PDFs, ebooks and text open in a larger window (never bigger than 1500 px wide or
96% of the screen). PDFs, ebooks and Office documents also have an **Open in new tab** button, for the whole of the tab:

| Type | What you get |
|---|---|
| Pictures | fit to the window, with the pixel size shown; click to zoom to full size. Pictures over 40 MB are offered as a download instead |
| Audio | a music player with a flowing wave that moves with the sound |
| Video, PDF | the browser's own player and viewer |
| Ebooks (`.epub`, `.mobi`, `.azw`, `.azw3`, `.kf8`, `.fb2`, `.fb2.zip`, `.cbz`) | a reader that looks like a book: two pages side by side with a spine and stacks of pages (one page on a narrow screen), and a page that turns in 3D when you click the edge of a page, press the arrow keys, Page Up/Down or Space, or use the buttons. Contents list, text size, paper (white, sepia, night), typeface, a place-in-the-book slider, and it remembers where you were. Comics (`.cbz`) open page by page without the turning effect |
| PowerPoint, Word, Excel, OpenDocument (`.pptx`, `.ppt`, `.docx`, `.doc`, `.xlsx`, `.xls`, `.odp`, `.odt`, `.ods`) | with **LibreOffice** on the server: the real layout, fonts, colours and shapes, shown like a PDF. Without it, or if it can't open the file: the words, tables and pictures only (PowerPoint: first 150 slides; Excel: a tab per sheet, 8 sheets, 200 rows, 26 columns) |
| JSON | a collapsible tree, or the formatted text |
| CSV / TSV | a table (first 300 rows), or the raw text |
| Markdown, code, text | rendered or highlighted; **Edit** opens the editor |
| ZIP and other archives | the list of what's inside |

**Ebook reader.** Books are read in your browser by [foliate-js](https://github.com/johnfactotum/foliate-js) (MIT licence, kept in `static/vendor/foliate`); nothing is converted or sent anywhere. The reader page lives at `/reader?path=…` and needs a signed-in account. A book can carry pictures, fonts and styles but no script at all: the page's security policy refuses every script inside a book. CBR (RAR comics) and DjVu are not supported.

**FFmpeg.** The installer adds it by default (the `media` feature: `--without media`, or `-Without media` on Windows), with the
Opus library on Linux and macOS. Video conversion and the Discord bot's voice features need it; without it they say it is missing.
The Discord bot downloads its own Java for music.

**LibreOffice previews.** The installer adds LibreOffice by default (Linux: the `office` feature, skip it
with `--without office`; Windows: `-Without office`, installed with winget; on macOS install it yourself).
On an existing Linux install run
`sudo apt install --no-install-recommends libreoffice-impress libreoffice-writer libreoffice-calc fonts-liberation`
(or your distro's equivalent). The first open of a file is converted to a PDF on the server (a few seconds,
one at a time, 2 minutes at most, in a throwaway profile, never with macros) and cached in the temporary folder
until the file changes (newest 30 kept).

For the fallback, office documents are read on the server with hard limits (60 MB per file, 12 MB
per XML part, entity declarations refused), and only the text and pictures are
extracted: nothing in a document is ever run. Without LibreOffice, older `.ppt`, `.doc` and `.xls`
files can't be previewed; the window says so and offers the
download.

**Uploading.** Drag files in or use **Upload**. Everything in flight shows in one
panel at the bottom right (uploads, copies, moves, deletes and app installs): a
row per file with its type, how much has gone up and the time left, a **Cancel**
button, and filters for *All / Completed / Skipped / Failed*. The blue bar at the
bottom summarises it ("Uploading 3 of 7 items, 1 minute left") and collapses the
list when clicked; **Cancel all**, **Clear**, **Add** (more files to the same
folder) and **Show in folder** on finished uploads are there too, and the tab
title carries the progress. Up to three files upload at the same time, and the
panel tidies itself away shortly after everything has finished (failed items
stay until cleared, with **Retry**). Files of 50 MB and up go in pieces
(`VOID_UPLOAD_CHUNK_MB`, 8 MB), so any size gets through proxies that limit
request size (a Cloudflare Quick Tunnel allows 100 MB per request). An
interrupted large upload resumes where it left off if you pick the same file
again. Nothing half-uploaded ever appears: data is written to a hidden staging
file and renamed into place when complete. A chunked upload can't grow past the
size it declared, so it can't get around a guest's storage quota.

**Copy, move and delete** run as background transfers with progress, speed,
time left and Cancel, and carry on if you close the tab. Items appear only when
complete; Cancel removes a partial copy. Name clashes, protected folders, lack
of space or quota are reported *before* anything starts. At most
`VOID_MAX_PARALLEL_TRANSFERS` (2) run at once, and one account can have
`VOID_MAX_FILE_JOBS_PER_USER` (5) waiting or running.

**Selecting and moving around.** Click, <kbd>Ctrl</kbd>/<kbd>⌘</kbd>-click or
<kbd>Shift</kbd>-click to select; drag on empty space to draw a selection box (it
scrolls the page when you reach the top or bottom edge, and <kbd>Ctrl</kbd> adds
to the selection); on a phone, press and hold on empty space first. Opening a
folder keeps the old one on screen, dimmed, and the new items settle in one
after another; switching between grid and list cross-fades. Hover, press and
selection feedback is immediate, and big folders stay quick because the grid
uses one set of listeners and skips drawing what is off-screen.

**Recycle Bin.** Deleting moves items to **Files → Trash**. *Restore* puts an
item back (as `name (restored 1)` if the name is taken), *Delete forever*
removes one, *Empty trash* clears everything you can see. Deleting from a USB
drive or network share is **permanent** (after a confirmation), because copying
the data into the main drive's bin would be slow and could fill it.

**Delete key.** With files selected, **Delete** moves them to the Recycle Bin (it asks first; protected folders can't be deleted). It does nothing while you are typing in a field.

**Delete permanently.** Select files with **Shift** held (or hold Shift on a selection, or right-click while holding it) and an extra **Delete permanently** button and menu entry appear; **Shift+Delete** does the same. It asks first, then skips the Recycle Bin for good.

**Search** matches file names first, then text inside files (up to 512 KB
each), with a snippet. It searches the folder you're in, only within folders you
can access, and is bounded (150 results, 20,000 entries, 8 seconds, 3 searches
per account at once). It never looks inside App Store data.

**Share links.** Right-click a file or folder inside **Shared** or inside your own **My Files** → *Get Share
Link* for a public URL that needs no account. (Not the My Files folder itself, and not another person's folder; the Super User may share from any personal folder. Moving an item out of where it could be shared, or losing the right to share it, ends the link at once.) Options: expiry (1 hour, 1 day,
7 days, 30 days, or never) and a 6-digit PIN or a password. Folders download as
a zip built fresh each time and streamed with a progress ring. Public links are
limited so they can't overload the server: 20,000 files and 10 GiB per zip,
`VOID_SHARE_DL_RATE_LIMIT` downloads per IP per minute, one folder download per
IP at a time, and stalled transfers are dropped. Wrong PIN/password guesses are
limited per visitor **and** per link: after `VOID_SHARE_LINK_MAX_FAILS` (30)
wrong guesses from anyone within 10 minutes, that link refuses unlock attempts
for 5 minutes. Manage links in **Share Links**: **Edit** a link to change its expiry, set, change or remove its
PIN/password (everyone who had unlocked it is locked out at once) or switch it off for a while without revoking it, and
**Revoke** it (effective immediately). Guests see their own links, admins see their own and Guests', the
Super User sees everyone's. Deleting an account removes its links.

**Upload links: let anyone send you files.** In **Share Links** press **+ Upload link** (or **Upload link** in the Files
toolbar), name it, and send the link to someone. They need no account: the page lets them drop or choose several files and
whole folders, shows the same progress ring as a download, and keeps the folder structure. **On a phone** (the browser, or
the Android app) it is a big *Tap to choose files* page that takes **any type of file**, several at once (folders can't be picked
on a phone, so that button is hidden there). You can write **your own one-line message** for the page (up to 140 characters; without one it says
"Send files to <you>"), and change it later in Share Links > Edit. What arrives is stored in
**My Files › Received › the name you gave** and takes space from your own folder (a Guest's quota applies). Options:
expiry, a PIN or password (same lock-out as every share link), and three limits: **total size** (default 2 GB), **each
file** (1 GB) and **number of files** (500), never above what the server allows (`VOID_DROP_MAX_GB` 50,
`VOID_DROP_MAX_FILE_GB` 20, `VOID_DROP_MAX_FILES` 5000). The Share Links page shows how much each link has received, and you
get one bell (and phone) notification per link while files arrive. Visitors see only their own progress, never your folder or
what others sent, and cannot download anything through the link. Safety: names are cleaned (no `..`, drive letters,
hidden Void OS names or Windows device names; at most 8 folders deep), nothing is ever overwritten (a taken name becomes
`name (2).ext`), files go up in pieces of at most 16 MB (a broken connection resumes; a 2 GB file works through a Quick Tunnel),
each visitor may have `VOID_DROP_OPEN_PER_IP` (6) files open at once and start `VOID_DROP_BEGIN_PER_MIN` (240) per minute,
the disk's free-space reserve and the space of uploads still running are checked before each file, a file being received is kept in a
hidden `.voidput-drop-*.part` file in the destination folder (on the same drive, so finishing is instant and nothing lands on the system disk),
unfinished uploads are removed after 15 minutes of silence (at once when the visitor presses *Cancel the upload* or closes the page, and any
leftovers at start-up), two visitors sending the same name get two files, and a revoked, expired, switched-off or re-locked link stops at
once, in the middle of a file too. If you delete the link's folder, nothing breaks: the next file makes it again (and a file that was arriving is simply sent again). Only revoking, expiring or switching off the link stops it.

**WebDAV.** Map Void OS as a network drive at `/webdav/`:

```
Windows:  This PC → Map network drive → https://yourdomain.com/webdav/
macOS:    Finder → Go → Connect to Server → https://yourdomain.com/webdav/
rclone:   type webdav, vendor other, url https://yourdomain.com/webdav/
```

Sign in with your normal username and password. WebDAV sends them with every
request, so **only use it over HTTPS**; wrong passwords count toward the same
lockout as the sign-in page. Permissions match the Files tab. Turn it off with
`VOID_WEBDAV_ENABLED=false`. **Accounts with two-factor sign-in on can't use
WebDAV**: these apps can only send a password, never a one-time code, so allowing
it would bypass the second factor.

**Guest storage quota.** `VOID_GUEST_QUOTA_MB` caps each Guest's personal
folder (0 = unlimited). Shared storage and Admins are never limited. Uploads,
copies, moves and text edits that would exceed it are refused with a clear
message; Guests see their usage in Settings.

**The system disk never fills up with your data.** Everything bulky and disposable is kept on the storage
drive (your SSD, or the mounted storage you chose as the Files folder), never on the SD card or the folder Void OS runs from:
uploads in progress (beside where the file is going), zips being built, upload-link files being received, photo and chat
thumbnails, document previews and Python's own temporary files. They live in a hidden `.voidput-tmp` folder in the storage root
(`VOID_TMP_DIR` overrides it), which Files, WebDAV, share links, search and zips never show or reach. It is only used once that
folder is certainly the real storage drive (its `.void-root` marker matches), so if the drive is missing at start-up Void OS
never creates anything in its place; the Files routes are paused then anyway, and it falls back to the app folder's `tmp/` for
the few bytes it needs. The app folder's own `tmp/` keeps only Void OS's small working state (update backups, cloud-sync
bookkeeping, credential files). The logs that anyone on the internet could make grow (the Access Gate's) are capped.
What is left on the system disk is small and bounded: accounts and settings, the activity log (5,000 entries), the photo and chat
indexes and wallpapers. Docker's own image storage is not Void OS's: keep it off the SD card yourself (see `data-root` in
Docker's `daemon.json`).
On Windows the system temp folder is not used either (Defender's heavy scanning of `%TEMP%` slows things down).

### Apps and containers

**App tiles** on the dashboard link to anything: a service on your network, a
website, an installed app. Admins add them with **Add app** (name, URL, icon).
A tile can have its [own tunnel](#a-separate-tunnel-per-app), a
[PIN gate](#access-gate-for-tunneled-apps), and be hidden from Guests or from
Admins.

**App Store** (Super User, and Admins with Docker access) installs any of **180
apps** — Jellyfin, Immich, Vaultwarden, Home Assistant, Nextcloud, Portainer
and many more. The list ships inside Void OS (`app_catalog.zip`, icons
included), so nothing is fetched to list or install apps other than the Docker
images.

The **Discover** page shows a few popular picks and each category's top apps;
**See all** or a category chip opens a category, and search ranks by name first.
Apps you've installed are marked **✓ Installed** (with *Open*, and *+* to
install a second copy), and the **Installed** tab lists them with Open, Update
and Uninstall. Containers are named after the app (`immich-server`,
`immich-database`, `komga`; a second copy gets `-2`), not a random id.

**Updating the app list.** Apps are added and fixed more often than Void OS is
released, so the list can be refreshed on its own: **↻ New apps** in the App
Store checks the project's GitHub release named `catalog` (the same repository
updates come from; checked once a day too, and Admins get a bell notice). An
admin then presses **Update app list**. The download must match its published
SHA-256, is unpacked in a scratch folder with unsafe paths refused, and every
app in it (manifest, compose template, icon) is validated before the list is
replaced; anything wrong changes nothing. Installed apps are never touched, an
older list can't replace a newer one, and `VOID_UPDATES=off` turns this off
along with program updates. Whoever controls the repository controls the list,
as with program updates; installs are still previewed and risky settings
flagged.

**Newer versions of an installed app.** An app is offered a newer release of the same major version (never a pre-release or an older one). Docker Hub images are
asked for their tags. For `ghcr.io` images the app's GitHub releases are asked, when the image is named after its project; where neither works, the version in the
app list is what counts. Images with no version number (`latest`, `stable`) are compared build for build with the registry's. An app that couldn't be asked about
says **Not checked** rather than "Up to date".

**Install** shows a preview of the exact compose file and the image versions it
will pull, then writes it into the app's own folder under `VOID_APP_DATA_DIR`,
runs `docker compose up -d`, and adds a dashboard tile once it's running.
Generated passwords are shown once and not stored.

**You can close the install window** — it keeps going on the server. Progress
shows in a corner tray, as a live item in the notification bell (it updates in
place and becomes "Installed" or "Couldn't install" when done), on the app's
card, and in the browser tab's title (`42% · Installing Jellyfin — Void OS`, then
a short "✓ Jellyfin installed"). Reloading the page picks it back up. The same
applies to updates, and file copies and moves also show in the tab title. Docker
doesn't report an exact percentage, so it's worked out from the images and
containers it reports; before anything is known the bar just shows it's working.
If you close the window before the generated passwords have been shown, they
appear in a window when the install finishes. A running install can't be
cancelled from the page.

**Safety adjustments** to every app:
- Ports are bound to `127.0.0.1` only, so nothing an install creates is exposed
  on your network by default. Reach apps through their tile, a tunnel, or your
  own reverse proxy.
  Docker chooses the host port, and may choose another after an update or a reboot,
  so Void OS checks every half minute and moves the tile's link (and its tunnel or custom
  address) to the app's new port by itself.
- **A tile for a container of your own follows it too.** The tile remembers which container its port belongs to, so when Docker gives that container another port,
  the link and tunnel move with it within a few seconds (a temporary tunnel gets a new public address then). If another container has taken the old port, the
  tunnel is switched off at once rather than showing that one.
  - What is remembered: the container's name and the port inside it, taken when the tile is saved, from the picker or the
    typed port; older tiles learn it the first time their port is seen published. Picking from the list wins; an unchanged port keeps the remembered container.
  - A tile that was **already** pointing at the wrong container has to be picked again once: nothing records which one it used to be.
  - Containers on the host's network publish no port, so there is nothing to follow. A container made again under a random name is not recognised.
  - Never followed onto a port that can't be published (Void OS's own, SSH, databases). Same code for the check at boot, so a tunnel is not started on a stale number.
- A few apps (Portainer, Crafty, MineOS, UniFi) only serve their web page over HTTPS with a
  self-signed certificate. Their manifest says `"ui_scheme": "https"`, their tile opens
  `https://localhost:<port>` (your browser asks you to accept the certificate once), and tunnels,
  custom domains and the PIN gate talk HTTPS to them too, without checking that certificate
  (it is this machine's own app, reached on `127.0.0.1`). A tile you add yourself with an
  `https://localhost:<port>` address gets the same treatment.
- `/DATA/AppData/<app>` paths are redirected into each install's own folder.
- Apps that ask for more than usual get a warning and need an extra **Install
  anyway** confirmation: privileged mode, host networking or host
  process/IPC/UTS/user namespaces, extra capabilities, turned-off sandboxing
  (`unconfined` security options), direct device access, the Docker socket, and
  bind mounts of system paths (`/`, `/boot`, `/proc`, `/sys`, `/dev`, `/run`
  and anything inside them, or the Windows system folders).
- The install request can only use the install session and credentials that the
  preview step generated; anything else is refused.

**Editing before install:** accounts with both Docker and Terminal access can
edit the compose file in the preview. Mounting your own folders works.
`VOID_BIND_MOUNT_MODE=restricted` asks for confirmation for any mount outside
the app's own data folder.

Some apps mount a shared media path like `/DATA/Media` directly; those
start empty until you edit the compose file to point at your real media folder.
On Raspberry Pi / ARM, Void OS sets `VIPS_NOVECTOR=1` for Immich automatically
and keeps its machine-learning container small (one worker, models unloaded
after two idle minutes).

**Immich on a Raspberry Pi.** The install dialog checks the machine first (RAM,
swap, 32-bit OS, free space, kernel page size) and offers **AI features (smart
search and face recognition)** as a switch. It starts *off* on devices with less
than about 6 GB of RAM: photos still upload and browse, the extra ~2 GB
machine-learning container is simply not installed. Immich needs a 64-bit OS
(`arm64`); a 32-bit Raspberry Pi OS is refused with an explanation. The database
lives in a Docker volume rather than a folder on your drive, so an exFAT/NTFS USB
disk can't break it. If something still crash-loops, the install result and the
**Why?** button on the Containers page name the likely cause (out of memory, the
Raspberry Pi 5's 16 KB kernel pages, an unsupported CPU, a drive that can't hold
Linux permissions, a full disk, ...) with the steps to fix it.
Uninstalling keeps the app's data unless you tick *also delete data* and type
the app's name. On Windows, a few community apps pass through Linux devices
(USB/Zigbee sticks, GPUs) that Docker Desktop can't provide.

**Logos** are each project's own. Take them from the project or from `homarr-labs/dashboard-icons` (SVG), never draw a
stand-in. Check the file has no script, event handler or outside link, and put a dark or transparent logo on a white square
so it shows on the dark theme. Stable Diffusion's web UI has no official logo, so its icon is not one.

**Containers** lists every container with Start, Stop, Restart, Logs, Rebuild and
Remove (optionally deleting the image too, unless another container uses it).
**Rebuild** re-creates a container from its compose file
(`docker compose up -d --build --force-recreate` for that service), so a change
you made to the file takes effect. Its data (volumes and bind-mounted folders) is
kept, and the app is offline for a moment. It's shown only for containers that
came from a compose file, runs in the background, and shows Docker Compose's
output if it fails.
A container that is restarting or exited with an error also gets a **Why?**
button that explains the cause in plain words.
Start/stop/restart/remove are written to the activity log.

### Clipboard and "send to device"

**Clipboard** (in the sidebar) hands text, links and small files from one of your devices to another, or to all of them. Type or paste something,
choose where it goes (all your devices, other browsers, or one phone or PC) and send.

- **On the phone:** share text, a link or one file to Void OS and choose **Send to my other devices**. What arrives on the phone shows as a notification with a
  **Copy** button (text), **Open** (a link) or a download to the Downloads folder (a file).
- **On the PC:** the tray icon's menu has **Send my clipboard to my devices** and **Send a file to my devices**. What arrives shows as a notice; click it to copy,
  open or save. Settings can copy received text straight onto the clipboard.
- **Limits:** text up to 20,000 characters, files up to 25 MB (8 MB from the phone), 40 items per account, gone after a day. An item is only ever seen by the account that sent it; a device
  is not told about what it sent itself; files are only handed out as downloads.

### OpenClaw (optional)

Only while **OpenClaw** is installed from the App Store, **Settings > Assistants** (admins) lets it work with this server. **Connect OpenClaw** writes a small skill called
`voidos` into OpenClaw's workspace, together with an access token, and OpenClaw can then use your files, notes, calendar, clipboard and notifications, and change how Void OS looks for you:

- **Limits you choose:** tick what it may do, and pick the one folder it can use from a list of the folders your account can open (the default is an `Assistant` folder in your own
  files). It acts as the account that connected it, so one person at a time; connecting again takes it over. It can never delete files or change accounts or apps.
- **Event triggers:** "when a file lands in Scans, name it and file it", "call me if an app keeps crashing", "tell me when the city slip is out". Void OS watches files, apps, the drive, devices, news headlines and web pages itself, without using your AI allowance, and wakes the assistant only when something happens. For things on the server it also rings or notifies you at once; for news and pages the assistant reads first and tells you only if it really happened.
- **More it can do, each ticked separately:** read your apps' logs and the server's health (Super User; logs go to your AI company, with passwords and keys blanked where recognised), download a file or a video or song, search your photos, and see and wake your devices.
- **Asked once, not at the worst moment:** downloads, photo searches, seeing pictures and waking a device need your **Approve**. For something that will run while you are away, you approve it when you set it up, and it is listed under **Settings > Assistants** where you can stop it.
- **Your AI allowance:** the defaults suit OpenRouter's free models on an account that has bought $10 of credit once (1,000 requests a day). The assistant is woken at most 100 times a day by watches; you are still told after the limit. Without the credit the cap is 50 a day: set **Wake-ups a day** to 5.
- **Free models only:** when you set up an assistant on a node with OpenRouter, this is ticked and nothing is charged to your credit. An OpenClaw from the App Store chooses its model in its own settings: pick `openrouter/free` there.
  Already connected? Press **Save and reconnect** and tick the new ones. There is no browser or form filling.
- **Standing tasks:** ask it to keep doing something ("call me when the result is published", "brief me every morning") and it sets that up in its own scheduler, checks by reading the sources, and tells or calls you. It needs a web search set up in OpenClaw. Each check uses your AI allowance.
- **Theme and dashboard:** with **Change your theme and how your dashboard looks** ticked, it can set your theme, clock (12 or 24 hour), background animation and its speed, the tab icon colour, whether the sidebar stays open, and the dashboard quote (on or off, where it comes from, its topic). Open pages take the change within about ten seconds. Nothing else in Settings.
  An assistant connected before this existed doesn't have it: connect it again (a node's assistant: remove it and set it up again, which clears its memory).
- **Always under your control:** the token works only on `/api/agent/...`, is stored hashed, is rate limited, and ends when you press **Disconnect**, when OpenClaw is uninstalled, or
  when the account's password is changed or the account removed.
- **OpenClaw installed another way:** the Super User can tick "My OpenClaw is installed another way" in the same page, pick what it may do, its folder and this server's address, and
  download a small zip (the skill, the helper and a config with a token of its own) to unpack into OpenClaw's skills folder (`~/.openclaw/workspace/skills`). Limited mode only. Such an
  OpenClaw already has its own user's access to its computer, so these limits cover only what goes through Void OS.
- **Full control (Super User only):** a separate switch, off unless the Super User turns it on with their password for a day, a week or until they turn it off. The token then acts as the Super
  User on the whole server. It can still never change passwords or two-factor settings, hand over the Super User role, manage access tokens, sign people out, export or restore a backup, clear the
  activity log, open the terminal, make or change accounts, make phone or PC links or sessions, install updates or an app with an edited definition, or use the system drive or Void OS's own files.
  With **Ask me before it deletes or stops anything** (on by default) deleting, stopping, restarting and installing an app wait for the Super User to press **Approve** in the bell, once per call.
  Every change it makes is in the activity log and in a log of its own, and turning it on raises a notice.

Each install of OpenClaw gets its own password for its web page, shown once. An install from before this had the same password as every
other: press **Update** on it to give it a new one, here or on a node.

### Terminal

A full shell in the browser, on the same port as everything else, so it works
through tunnels and proxies.

- **Who:** the Super User always; Admins and Guests only when the Super User (or,
  for Guests, an Admin who has it) grants it. Admins' terminal access is off by
  default.
- **Super User Key:** an optional second password on top of the account login. It is asked before a
  shell opens, before the compose editor, before the Advanced places in Files, before installing or approving an
  app that wants elevated access to the machine (the Docker socket, privileged mode, the host's folders) and before
  running a script on a node. Set it in the wizard or **Access Control → Super User Key** (Super User). One unlock
  lasts 2 hours and covers all of these.
- **The key is changed on the server, not on the page.** The web pages can set the first key. After that, changing or
  removing it takes `voidos reset-super-user-key` (add `--remove` to take it off) in a terminal on the server, then
  `voidos restart`, so someone who gets your password or finds you signed in can't replace it. Set one: without a
  key, the password alone opens the Terminal.
- **Shell:** bash (or `$SHELL`) on Linux/macOS; PowerShell 7 if installed,
  otherwise Windows PowerShell. Change with `VOID_SHELL`, e.g. `wsl.exe`.
- **Limits:** `VOID_MAX_TERMINAL_SESSIONS_PER_USER` (6) and
  `VOID_MAX_TERMINAL_SESSIONS_GLOBAL` (16). Each terminal tab is one session. `VOID_TERMINAL_ENABLED=false` turns
  the Terminal off for everyone, and its sidebar button disappears.
- Revoking someone's terminal access closes their open shell immediately.
- A shell runs as the account Void OS runs as, so terminal access is powerful by
  design. The shell does not inherit Void OS's secret key, API tokens or password
  hashes from the environment.

---

## 🪟 PC sync (Windows app)

A folder on a Windows PC that stays the same as a folder in Files, like Dropbox, with only the parts of a file that changed
travelling. The app is called **Void OS** (it was Void OS Sync) and does more than sync: its taskbar menu and box have **Open Void Pass**, which opens your password manager as an app window in Microsoft Edge or Chrome (or in the default browser if neither is installed). Void Pass is a page of your server, so you are signed in the way your browser is, and the vault still asks for its own password or passkey. Get it from **Settings → Windows app** (or `https://yourserver/pc`): one small program for Windows 10 and 11
that installs for the signed-in Windows user without an administrator. It is not signed with a paid certificate, so Windows
may say it "protected your PC" the first time: **More info → Run anyway**.

**Calls.** With **Void OS notifications** on, a call (from Void OS or from a chat) opens a ringing window with **Answer** and **Decline** (app 1.2.8 or newer).

**Setting it up.** Enter the server's address and press **Connect**. The browser opens, you sign in if needed (two-factor
sign-in works) and press **Allow**; the app never sees your password. Then choose what to sync (**My Files**, **Shared** or
another folder you can open) and where to keep it on the PC.

**How it stays fast.**

- A changed file is described in blocks; the PC finds the blocks the other side already has, wherever they have moved to,
  and sends or fetches only the rest. Inserting a few bytes at the start of a large file costs a few kilobytes, in either
  direction.
- Renaming or moving a file or folder, on the PC or on the server, is one operation: nothing is sent again. A copy of a
  file already in the folder is made on the server.
- Small files travel many to a request, several transfers run at once, text is compressed, and large files go in pieces
  that fit through Cloudflare. An interrupted upload or download carries on where it stopped.
- Changes on the PC are noticed as they happen, and changes on the server (from the web page, a phone or another PC) reach
  the PC within seconds.

**What protects your files.**

- Changed on both sides: both are kept; the PC's version gets *conflicted copy* in its name.
- Removed on one side and changed on the other: the change wins.
- Removed files go to the **Recycle Bin**: the server's, or Windows'. The version a change replaces on the server is kept
  there too (at most once an hour for each file).
- Removing many files at once **asks first**, and "Put them back" restores them.
- A missing drive, a folder that was moved or emptied, a damaged sync record or a server folder that disappears stops
  syncing with a message: it is never read as "everything was deleted".
- A file another program is writing waits until it is finished; a file saved by renaming (as office programs do) isn't
  taken for removed; nothing is half-written at either end, and every transfer is checked.
- Links, mounted drives and folders on external drives aren't synced, and nothing is ever written through a link inside the
  synced folder. Names Windows can't hold, and two names that differ only in capitals, stay on the server and are listed in
  the app.
- A folder you left out stays left out when the folder around it is renamed.

**In Windows.** An icon next to the clock opens a box with the state, what is moving, how much was really sent for each
file, pause, and your folder. File Explorer shows each item as synced, waiting or left out (the same status marks OneDrive
and Dropbox use) and lists the folder in its sidebar. Settings cover starting with Windows, notifications, folders to leave
out, names to ignore and speed limits. The app follows Windows' light or dark theme.

**Void OS notifications on the PC.** What arrives in your bell on the server (reminders from Notes, security notices, finished
jobs and the rest) also appears as a Windows notification while the app is running; clicking one opens that place in the
browser. Switch it off under the app's **Settings → General → Void OS notifications**. When the app starts, it also shows the
unread ones that arrived while it wasn't running (more than three become one line); **Show what you missed** turns that off.

**Uninstalling** (Windows' *Installed apps*, or Settings → About in the app) removes the program, its settings and sign-in,
the startup, Start menu, sidebar and notification entries, the status marks and the hidden helper files in the synced
folder, the downloaded installer, and unlinks the PC on the server (if the server can't be reached, it says so). **Your
files stay**, on the PC and on the server. (Windows
keeps a few logs of its own, such as its program prefetch files, that an app can't remove.)

**Updating.** When the server has a newer app, the app offers it. It installs only a copy signed with the Void OS release
key, so a server or a network in between can't hand it something else; a server run from the source code carries no
signature, and the app is then fetched from its `/pc` page instead.

**On the server.** Each linked PC or phone has its own key that works only for syncing (a linked PC can also read the
account's new notifications, for the above). Remove one under **Settings →
Folder sync**; changing or resetting a password (or restoring a backup that changes one) unlinks every PC and phone of
that account. **Access Control** has a per-person *Folder sync* permission and a feature switch. Syncing stays inside the
folders the account can already open, within storage quotas, and never moves or removes the folders Void OS is built
from.

### Folder sync on Android

The Android app does the same with a folder on the phone. Open **Phone settings → Folder sync** (or the app's *Folder
sync* shortcut), allow it to use the phone's files, and choose a folder on the server, a folder on the phone and any
folders to leave out. The app connects itself with the sign-in it already has; nothing needs to be typed.

Everything under *How it stays fast* and *What protects your files* above holds on the phone too: the same changed-parts
transfer, moves, resumable and batched transfers, conflicted copies, the question before many files are removed, and the
checks that a missing or swapped folder is never read as a deletion. What differs:

- **When to sync.** *When something changes* leaves nothing on screen: the server wakes the phone through **Google push**
  when the folder changes there (if push is set up), and Android's own checks pick up changes on the
  phone. *All the time* keeps watch and moves changes within seconds; Android 13 and newer shows nothing for it, older
  versions insist on a small silent notice while it watches. Android 13 and newer start with *All the time*, older ones
  with *When something changes*. **Sync now**, in the app and on the Phone settings page, syncs at once either way, so
  nothing depends on Google delivering a message. Without push, changes on the server arrive with Android's check (about
  every 15 minutes).
- **Notifications.** There is no standing "synced" or "syncing" notice. When files have been updated, one notification
  says so, and later updates are added to that same one. It also tells you when many files are about to be removed or the
  phone has to be connected again.
- **Wi-Fi and charging.** It can wait for Wi-Fi (on by default) or for the charger. *Sync now* goes anyway.
- **Removed files.** Android has no Recycle Bin for ordinary files, so what a sync removes from the phone is kept for 30
  days inside the synced folder (`.voidsync/removed`) and can be put back from the app. What you remove on the phone goes
  to the server's Recycle Bin.
- **Status of each file.** Android lets no app mark files in its file browser, so the app's **Files** screen shows each
  one as synced, waiting, left out or not synced.
- **Files in use.** Android doesn't say when a program is writing a file, so a file is sent once it has been left alone
  for a moment.
- **Stopping.** *Stop syncing* (and signing out of the app) gives up the phone's key and takes the app's own files out of
  the folder; your files stay on both sides. Uninstalling the app can't run anything, so it leaves the small hidden
  `.voidsync` folder behind in the synced folder: stop syncing first to remove it.

---

## ☁️ Cloud storage

**Settings → Cloud storage** connects your own Dropbox or Google Drive account.
You can then **browse** it, **import** files (a background transfer into a
`Cloud Imports` folder; an existing file is never overwritten), **export** files
to it, and set up **continuous two-way sync** with a folder.

### Setting it up

Each provider needs its own free API app; Void OS never ships shared
credentials.

**Dropbox**
1. [Dropbox App Console](https://www.dropbox.com/developers/apps) → Create app →
   Scoped access → Full Dropbox or App folder.
2. Permissions: `files.metadata.read`, `files.content.read`, `files.content.write`.
3. OAuth 2 → Redirect URIs: `https://yourdomain.com/api/cloud/dropbox/callback`
   (or `http://localhost:7777/api/cloud/dropbox/callback` locally).
4. In `.env`: `VOID_DROPBOX_CLIENT_ID=…` and `VOID_DROPBOX_CLIENT_SECRET=…`

**Google Drive**
1. [Google Cloud Console](https://console.cloud.google.com/) → new project →
   enable the **Google Drive API**.
2. Set up the OAuth consent screen (External is fine; add yourself as a test user).
3. Credentials → OAuth client ID → Web application, redirect URI
   `https://yourdomain.com/api/cloud/gdrive/callback`.
4. In `.env`: `VOID_GDRIVE_CLIENT_ID=…` and `VOID_GDRIVE_CLIENT_SECRET=…`

Behind a reverse proxy, set `VOID_TRUST_PROXY_HEADERS=true` so Void OS builds
`https://` redirect addresses; otherwise providers reject the connection with
*"redirect_uri must start with https://"*. `VOID_CLOUD_REDIRECT_BASE` is the
alternative if you can't trust proxy headers. A provider without credentials
simply shows *Not configured*.

### Uploading a file whose name is taken

When you upload (pick, drag in, paste, or a whole folder) a file with the same name as one already in the
folder, Void OS asks first, with the size and date of both: **Replace**, **Keep both**, **Skip**, or
**Cancel upload**. *Replace* puts the old file in the Recycle Bin first, so a mistake can be undone (from an
external drive, where there is no Recycle Bin, the old file is simply replaced); *Keep both* saves the new
one as `name (1).ext`, `name (2).ext` and so on; *Skip* leaves those files out and uploads the rest. The
answer applies to every clash in that upload, and a dropped folder asks once for the whole tree. A file
can't replace a folder of the same name. A file that turns up between the question and the upload is never
overwritten silently. The phone's "share to Files" always keeps both. Anything that sends no choice
(another client, an older page) replaces, with the old file in the Recycle Bin.

### Sync your whole Dropbox

Under a connected Dropbox, press **Start syncing everything**. Void OS keeps a full
copy of the account in your own Files (`Users/<you>/Dropbox`) and syncs it both
ways, the way the desktop app does:

- a change on this server (a file added, edited, renamed or deleted) is pushed within
  seconds, and a change in Dropbox, from any device, is pulled within seconds, because
  Dropbox notifies Void OS the moment something changes;
- an edited file goes up at once, with no quiet period first. A file written in the last
  couple of seconds is looked at twice, under a second apart, and sent if it did not change;
  a file that is still being written (a big copy, a recording) waits on its own, 3, 10, 30,
  then 60 seconds between tries, and nothing else is held back for it. A changed file is
  sent whole (Dropbox and Google Drive take no partial updates), and the sync list names
  the big file that is uploading right now;
- the files are stored here, so the account has to fit: Void OS checks the free space
  before starting and tells you if it doesn't;
- if both sides change a file, the newer one wins and the other is kept alongside;
- it needs `rclone` (see below), and the `watchdog` package, which is installed with
  Void OS; without it, changes made here sync on the timer instead of at once.

**While it runs.** The first download shows how much has arrived
(*"First sync in progress — 3.0 GB of 12.0 GB (25%)"*, with a bar). The
**Dropbox** entry in the Files sidebar opens that folder directly, and the folder
and the sidebar entry show a small spinner whenever a sync is in progress. The
import browser (pick single files from the account) is under **Settings →
Storage & cloud → Browse**. The first download uses more parallel transfers than
later syncs and may run for hours on a large account.

**If it fails.** The notification names the reason rclone gave (not its routine
start-up messages). A sync that was interrupted by a restart or an update leaves a
lock file that rclone would otherwise refuse to pass; Void OS removes such stale
locks (older than two minutes and not from a sync it is running) before each run,
and rclone 1.66 or newer is told to expire them itself.

Google Drive can be synced the same way, but only changes made on this server are
picked up instantly; changes made in Drive arrive on the timer (a few minutes).

### Continuous sync

Add a **sync pair**: a local folder, an optional cloud folder and an interval
(60 seconds minimum). Void OS uses [rclone](https://rclone.org)'s `bisync`:

- the first run sets a baseline, then it re-syncs on your interval in a
  background loop that restarts with Void OS;
- if both sides change a file, the newer one wins and the older is renamed aside
  rather than lost;
- removing a pair stops it without deleting files anywhere;
- short trouble on the cloud's side (a server error, "slow down", a dropped connection) is tried again after 30 seconds,
  2, 5 and then every 10 minutes at most, and is only announced if it lasts half an hour; what needs you (a sign-in that
  no longer works, a full disk or account, sync stopping to protect your files) is announced at once. Either way it is one
  notice, and one more when the pair recovers;
- disconnecting the account stops its pairs; deleting a user removes theirs;
  demoting someone removes pairs whose folder their new rank can't open.

Needs **rclone 1.58 or newer** on the server (the installers offer it; on
Windows `winget install Rclone.Rclone`). Settings tells you if it's missing.

The login handed to rclone is never written to an rclone config file: Void OS
passes it to each run through the process environment and uses a throwaway
config path that's deleted when the run ends.

---

## 💾 External storage

**Access Control → External storage** (Admins and the Super User) mounts drives
and shares into Files under `Drives/<name>`, where they work like any other
folder (upload, rename, share links, WebDAV).

**USB drives** are detected automatically. When Void OS can use `sudo mount`
(the installer's mount/umount rule), it mounts each drive straight into its own
folder with the drive's files owned by the Void OS user (FAT, exFAT and NTFS; ext4,
Btrfs and XFS keep the permissions stored on the disk). Without it, it falls back
to `udisksctl`, which a background service is often not allowed to use. *Auto-mount
on insert* mounts new drives as they're plugged in (partitions, and whole-disk
file systems too), tries a drive that fails again after 30 seconds, then 2 minutes,
then every 10 minutes, tells the admins once with the reason, and shows that reason
under the drive in Access Control. A drive another program already mounted is just
linked into Files. The drive that holds the Files folder is never attached to itself
or unmounted from here.

**Mount folder.** *Access Control → External storage → Mount folder* chooses where
USB drives are mounted: a folder such as `/mnt/drives`, or empty for the default
`Drives` folder in Files. Each drive gets its own subfolder (named after its label);
a drive mounted outside the Files folder is also linked into `Drives` so it still
shows in Files. The folder must exist and be writable by the Void OS user
(`sudo mkdir -p /mnt/drives && sudo chown $USER /mnt/drives`); system folders and the
Void OS folder are refused. Drives that are already mounted stay where they are.

**Removing a drive.** In the Files sidebar, each USB drive and network share has a
remove button (⏏) when you hover it: a USB drive is unmounted (safe to unplug),
a network share is disconnected and forgotten. It asks first.

**Repair after a power cut.** If the server loses power and a USB drive is left
"dirty" (it won't mount: *structure needs cleaning*, *volume is dirty*, *unclean file
system*), Void OS checks and fixes it before mounting, then mounts it and tells the
admins in the bell. It only ever uses each file system's *safe, automatic* mode and
never answers yes to a risky question:

| File system | Checker | Mode |
|---|---|---|
| ext2 / ext3 / ext4 | `e2fsck` | `-p` (preen: only fixes that are always safe) |
| FAT / FAT32 / vfat | `fsck.vfat` | `-a` (automatic, safe repairs) |
| exFAT | `fsck.exfat` | `-p` |
| NTFS | `ntfsfix` | `-d` (clears the dirty flag and replays the log) |
| Windows drive letters | `chkdsk` | `/f /x` (needs Administrator) |
| Btrfs, XFS, others | none | left alone and reported: repair them by hand |

It runs in the background (a big drive can take a while; the list shows *Repairing…*),
only on removable/USB drives, never on a mounted drive, and a drive that can't be fixed
is retried at most every ten minutes or when you plug it in again. Turn it off with the
*Repair after a power cut* switch next to *Auto-mount on insert*. On Linux the repair
needs root: run Void OS as root, or install with `--with mount`, which also allows the
checkers through sudo. Every step is in the activity log.
Making a mounted drive browsable inside Files needs the same privilege as
network shares; without it the drive still mounts at its normal location.

**SMB / NFS shares.** Add a share with its server, share name (SMB) or export
path (NFS), and credentials for SMB. It mounts at once at `Drives/<name>` and
is remounted on every restart. Removing a share unmounts it and forgets it; data
on the server is never touched. Saved SMB passwords are stored encrypted, and on
Linux they're passed to the mount through a short-lived owner-only credentials
file rather than the command line.

Mounting needs root. If Void OS doesn't run as root it uses password-less
`sudo -n mount` — the Linux installer can set that up (opt-in, off by default,
because it is effectively root access), or add it yourself:

```bash
echo 'voidos ALL=(root) NOPASSWD: /usr/bin/mount, /usr/bin/umount' | sudo tee /etc/sudoers.d/voidos-mount
```

(use the account Void OS runs as). Also needs `cifs-utils` (SMB) or `nfs-common`
/ `nfs-utils` (NFS); the panel reports what's missing.

**On Windows:** USB drives already have a letter — *Link to Files* adds it under
`Drives/` (an NTFS junction, no admin needed) and *Eject* removes it. SMB uses
`net use` and a link; that needs **Developer Mode** or running as Administrator
(the installer can switch it on). NFS needs Windows' optional *Client for NFS*.

A mounted drive can't be deleted from Files (that would wipe it); unmount it
instead. Links are followed only inside their own drive.

---

## 🎙️ Intercom

**Intercom** lets people talk to, and listen through, the audio devices attached to
the server (a Bluetooth speaker in the kitchen, a USB headset in the workshop, the
machine's own speakers and microphone) from a phone or computer anywhere, over the
same connection as everything else (it works through Quick Tunnels).

**Rooms.** Someone with the Intercom permission names a device or two once: *Kitchen* = this speaker (what
people talk to) + that microphone (what they listen to). A room can have just a
speaker (announcements) or just a microphone (a baby monitor). After that anyone
with the Intercom permission simply picks a room.

- **Talk** by holding the big button (or Space), or switch to *Tap* mode to tap
  once to start and again to stop. Select several rooms to make an announcement.
- **Listen** to any room that has a microphone; there is a level meter for each, and
  you can listen to several at once. While you talk into a room, its own microphone
  is muted for you so you don't hear yourself.
- **Many conversations at once.** Different rooms are independent. Within one
  speaker only one person talks at a time; the second person is told who has it,
  and anyone with the Intercom permission can take it over.
- **No "start a call" step.** The page connects when it opens and reconnects by
  itself; the microphone is only requested the first time you talk.

**Setting up** (anyone with the Intercom permission; open *Set up devices and Bluetooth* on the page). The
check at the top lists what is missing and how to fix it, with commands you can copy.
Every speaker and microphone the system offers is listed with a *Play a beep* /
*Check level* test, so you know it is the right one. To add a Bluetooth speaker or
headset, put it in pairing mode and press *Scan for devices*, then *Add*: it is
paired, trusted and connected in one step and then appears under *Speakers*. A scan
listens for 20 seconds in one continuous Bluetooth session (a speaker in pairing mode,
an Echo especially, can take most of a Bluetooth inquiry cycle to answer), shows what it
heard first with its signal strength, and lists unnamed devices last.

**Volume.** On Linux each speaker in the list has a volume slider and a mute button. They
set the system volume of that speaker (through `wpctl`, or `pactl`) and follow it: the
sliders refresh every second or two, so a change made somewhere else (a key on the
server, the Alexa app, another browser) shows up by itself. The Bluetooth card lists the
devices the server already knows (paired or connected) as soon as you open it, with
Disconnect and Forget, so a scan is only needed to find new ones.

**Connecting from the other side.** On Linux, Void OS also accepts inbound Bluetooth:
the server is always discoverable and pairable and has a pairing agent that says yes,
so you can connect a speaker *to* the server from its own screen, for example an Echo
from the Alexa app (**Devices → your Echo → Bluetooth devices → Pair a new device**, then
pick this server). Once paired, a device is trusted (so it can reconnect by itself) and
its audio connection is brought up, and it appears under *Speakers*. Keyboards, mice and
game controllers are always refused, because a paired input device could type into the
server. `VOID_BT_ACCEPT=off` in `.env` turns inbound connections off (and the server stops
being discoverable); `VOID_BT_ACCEPT_ALL=on` lifts the input-device refusal. What it accepted
or refused is recorded in the activity log.

**Quality.** Audio is 24 kHz mono, 20 ms frames, compressed 2:1 (mu-law, about
190 kbit/s each way), with a small adaptive buffer on both ends so a bad network
makes it skip ahead rather than lag. Nothing is recorded or written to disk.
Talking and pairing are in the activity log.

Access is per user and off by default; revoking it ends a live session immediately.
Everything about the intercom (rooms, tests, speakers and microphones, pairing, connecting and forgetting Bluetooth devices, taking over the speaker) is open to whoever has the permission, guests included. Nobody has it until the Super User turns it on. The
microphone needs HTTPS, or `localhost`, in the browser.

**Linux** works best with PipeWire (`sudo apt install pipewire pipewire-audio
wireplumber`; the installer offers it, and Bluetooth needs `bluez`). Without
PipeWire it falls back to PortAudio (`sudo apt install libportaudio2`).
**Windows** needs nothing extra; Windows doesn't let apps disconnect an audio
device, so use *Forget* to unpair.

---

## 🐝 Hive Network

Old computers, Raspberry Pis and Android phones can work for your server. The server becomes the **Nexus**; the other devices are **nodes**. It is off until you switch it on, and only the Super User can see or use it. Nodes are for your home network: they are not reached from outside it.

### Setting it up

1. Open **Nodes** and press **Make this server a Nexus** (or install with `--role nexus`). The Nexus then listens on a second port, 7778 (`VOID_HIVE_PORT`), used by nodes only. The installer opens it in the firewall of a server installed as a Nexus; otherwise run it again with `--role nexus` (`-Role nexus` on Windows), or allow the port yourself.
2. Press **+ Add node**. The page shows one line to paste for a Pi, Linux, Mac or Windows PC, and a QR code for a phone. The code works once, for 10 minutes. You can also type the address and short code.
3. The Nexus shows the device with a 6-digit number. Check it matches, then say yes and tick its jobs. Jobs a device can't do are greyed out with the reason.

On a node, `voidos-node status`, `logs` and `leave` say what it is doing and take it out of the Hive.

### What a node can do

| Job | What it does | Needs |
| --- | --- | --- |
| **Watchdog** | Alerts you when the Nexus or another device stops answering, by itself, and can wake sleeping computers | Its own alert channel, set under **Hive settings** |
| **Apps** | Runs App Store apps, with a tile on your home screen | 64-bit Linux, Docker, 1 GB of memory, and `sudo voidos-node apps on` there |
| **Scripts** | Runs your Python scripts, as a user of their own with limits; the Nexus sends missing libraries | `sudo voidos-node scripts on` there; on Windows and Mac, the script installer in `scripts/`. Running one asks for your password |
| **Heavy work** | Photo thumbnails for big imports, office files to PDF, video conversion when the Nexus is busy | Memory, plus the tools for the job. Phones are not sent video |
| **Storage** | Keeps encrypted copies of folders you choose, holds a drive you see in Files, or (as primary storage) keeps Shared and people's folders | 2 GB free |
| **Intercom** | A phone as an intercom station and camera | Armed on the phone first |

**Apps on a node** can also be opened by anyone on your home network at the node's own address, without the PIN gate. Your server's backups don't include them.

**Backup to nodes:** choose folders under **Backup**. Copies are encrypted with a **recovery key** that is shown once: write it down, because without it nobody can read them. Restore from the same page, or with the **Open my backup** file if the server is gone. A node you trust can instead keep a readable copy in ordinary folders.

#### Node drives (Storage Nodes)

Every node with the **Storage** job also holds a drive. It appears in **Files**, in a **Storage Nodes** section of the side panel, apart from the server's own drives. You can make folders, upload, download, rename, move, and delete to a Recycle Bin and restore from it; deleting inside the bin removes a thing for good.

- **Who sees it:** the Super User, and an Admin given the **Hive storage** permission, see every node drive and choose who else may use each one. Everyone else sees only the drives given to them. A shared drive is one set of folders for all who have it.
- **On the node:** ordinary files in a folder called `Void OS Drive`, so they can be read there without Void OS. Set `VOID_NODE_DRIVE` on the node to keep it on another disk. This is separate from the encrypted backup copies.
- Files travel through your server. A node that is off shows as offline. A phone can hold a drive. Assistants can't open node drives.

#### Primary storage

One node can keep the **Shared** folder and **everyone's personal folders** instead of the server. Paths don't change, so Files, Photos, Notes, search, share links, PC sync and WebDAV work as before.

- **Needs:** a **Linux server** with `cifs-utils` (and root, or `sudo` without a password, to attach the folder; Linux 5.10 and util-linux 2.38 or newer), and a Linux or Windows node **on the same home network**. A phone can't do it.
- **Setting it up:** **Nodes** → **Primary storage**. The Super User presses **Set up** on a node, runs the script shown on that node (with `sudo` on Linux, as administrator on Windows), presses **Connect**, then **Make primary**. Folders move over one by one, and new accounts are created there.
- **Moving is careful:** files are copied while people keep working, the folder is paused, what changed is copied, every file is compared by checksum, and only then is it switched. The old copy stays where it was until someone deletes it under **Old copies**.
- **Changing your mind:** move one person's folder elsewhere under **Where the folders are**, or press **Stop using** to bring everything back. A node with no folders and no old copies can be disconnected.
- **If the node is off, those files are unavailable.** Files, share links, PC sync, cloud sync, Photos, Notes, Draw, Chat and the Hive backup pause for everyone until it is back. Nothing is written in their place meanwhile.
- **Trust:** the node holds these files **unencrypted** and can read or change them. Use only a machine you trust.

#### How much of a device a node uses

- **The node program stays small and comes first.** On a Linux node its service runs at a higher priority than everything else (processor, disk, and last in line for the out-of-memory killer), so it keeps answering however busy the apps are. It mostly sleeps: it uses next to no processor and a few tens of MB.
- **Heavy work uses the spare room.** A device does as many pictures, documents or videos at once as it has cores (half on a phone, which gets warm) and memory for, up to 16. Each extra job starts only while the processor is under 85% busy and memory is not nearly used, the first job always runs, and the work runs at the lowest priority, so apps and whoever uses the device come first. A device that is too warm takes nothing.
- **Live stats can be switched off.** On a node's **Edit** screen, **Live processor, memory and temperature** is on by default. Off, the node stops reading them and the Nexus stops showing them. A job that needs a cool device is still checked on the device itself, when it starts. Switching it takes effect at once.
- Update an existing Linux node by running the node installer on it again: the new priority settings are part of its service file.

#### Terminal and commands on a node

Each node card has **Terminal** (a tab on the Terminal page, beside the server's own shells) and **Run command** (one command and what it prints). Both run with **full rights on that device**: root on Linux, Pi and Mac, SYSTEM on Windows. A phone has no root, so there they run with the node app's own rights.

- **Who:** the Super User only, after entering the **Super User Key** (one must be set).
- **On by default.** Switch it off on the device itself: `sudo voidos-node terminal off` (Linux, Pi), `sudo scripts/node-terminal-mac.sh off` (Mac), `scripts\node-terminal.cmd off` (Windows), or the switch in the node app (phone), which also ends an open session within a minute. The same command with `on` brings it back. The installer remembers that you switched it off.
- **What this means:** whoever gets your Super User account and Key, or takes over the Nexus or a standby Nexus, controls every node that has it on.
- **A node you already have** gets it after you run the node installer on it again (phones: after updating the app). The Update button alone does not add it.
- **Windows** needs Python installed for all users. After a Windows or Mac node leaves and joins another Hive, run the `on` command again.
- Two terminals per node at most. A terminal ends after half an hour with nothing happening; a single command ends after 10 minutes. Opening a terminal and each command are written to the audit log; what is typed and shown inside a terminal is not recorded.
- **Access Control** → **Terminal on nodes** switches it off for every node at once, and **Panic** closes all of them.

**Phones** use node mode in the Void OS app. A phone may be stopped by its own battery saving; the setup screen lists what to allow.

#### Reaching a Nexus at home from a VPS with Tailscale (no port forwarding)

1. Make a free Tailscale account. In its admin page make an **auth key** (single use, expires in a day). Install Void OS on the home server with `VOIDOS_TAILSCALE_KEY=tskey-... sudo -E bash install.sh --role nexus` (or add `--tailscale-key tskey-...`; an existing server can run the installer again). It installs Tailscale and joins the server to your network. Doing it by hand also works: `curl -fsSL https://tailscale.com/install.sh | sh`, then `sudo tailscale up`.
2. Make a second auth key the same way (each key is single use).
3. On the VPS run the node installer with the join code from **Nodes → Add node** and the key:
   `VOIDOS_TAILSCALE_KEY=tskey-... bash install.sh --role node --join hive1-...` (or `--tailscale-key tskey-...`).
   It installs Tailscale on the VPS, joins your network, then joins the Hive. The join code always carries the Nexus's Tailscale address, so the node finds it without anything typed.
- Linux and Mac only; on Windows install Tailscale yourself first. The Nexus must be on Tailscale when the join code is made. The same option works for a standby Nexus (`--standby`).

#### Apps on a node over the internet

A node can be anywhere: a cloud server (a VPS) or a device behind someone else's router, with the Nexus at home or the other way round. The node always calls the Nexus; the Nexus never needs a route to the node.

- **Nexus on a public address, node behind a router** (a Pi at a friend's house): nothing to set up. The node calls out, and the Nexus's connection to the app goes back over a connection the node opens to it.
- **Node on a public address, Nexus behind your router** (a VPS node for a Nexus at home): the node must be able to reach the Nexus's node port (7778). Forward that port on your router, or put both on one VPN (Tailscale, WireGuard), or give the node the Nexus's address through a TCP Cloudflare Tunnel. Once it can, apps on it work through the same connection.
- A node that calls from a public address is treated as **far away** automatically: a new app there listens on that device only (not open to the internet) and is reached through the node's own connection to the Nexus. **Edit node** has **Far away, on the internet** to override this either way. Apps installed before the node was marked keep the way they were set up; reinstall to move them.
- Each page load opens a few connections, and each one costs one extra round trip to the node, so a far node feels slower than one at home. The watchdog's "alive" checks and wake-on-LAN still need a direct route.
- **Both behind routers** needs one of the Nexus's routes above (forward, VPN or Cloudflare), since the two devices have no way to find each other otherwise.

### Keeping it safe

- A node talks only to your Nexus and can't see your files or accounts. A job is one of a fixed list of actions, signed by the Nexus, and runs once. One of those actions opens a terminal or runs a command (see above), which is full control of that device unless you switch it off there.
- Whoever controls the Nexus controls every node. Whoever holds a node, or has root on it, can read what is on it.
- Script limits reduce accidents; they are not a sandbox. Only run scripts you understand.
- **Access Control** can switch the Hive off, or only scripts. **Panic** stops asking nodes for anything and stops apps on them.
- Removing a node ends its access at once. A device that is offline keeps what it already has.
- Under **Hive settings**, **Identity** saves the Hive's keys and node list under a passphrase, so a replacement server can take over. Ordinary backups leave them out.

### Fallbacks (Hive Network)

**Nodes** → **Fallbacks** (Super User only) says what takes over when something stops. Everything there is off until you switch it on, and each takeover or move is written to the audit log and sent as a notification.

#### A standby Nexus

A second computer or Pi with the **full Void OS** can take over when the Nexus is gone.

1. On the Nexus: **Nodes** → **+ Add node**, and copy the join code.
2. On the other server (not a Nexus): **Nodes** → **Stand by for a Nexus**, paste the code, enter your password, and check the number on both.
   Then run the installer on that server once more, so that its firewall lets your devices in if it ever takes over: `voidos reinstall --standby` (Linux, macOS) or `scripts\install.cmd -Standby` (Windows).
3. On the Nexus: **Fallbacks** → **Choose a standby**, pick how long the Nexus must be gone (2 minutes to 1 day), enter your password.

The standby keeps an up-to-date copy of what running the Hive takes: its certificate and signing key, the node list, app and script records, watchdog and fallback settings. Not your files, accounts, backup recovery key or assistant.

- **Know this first:** the standby holds those keys unlocked, so whoever steals it controls every node. If only the network between the two servers fails, there can be two Nexuses for a while.
- **It takes over by itself** when the Nexus has not answered for the chosen time and its own network works (another device or the router answers). It does not when the Nexus was closed on purpose (Hive switched off).
- **Devices follow without pairing again.** A takeover number, signed and only ever going up, tells them which Nexus is current.
- **The old Nexus, when it returns, does not fight:** it gives no orders, sends devices on, and says what happened. **Take the Hive back** there hands the role back with what changed meanwhile. If the standby is gone for good, you can take it back without it.
- **Limits:** jobs running at that moment are lost. Apps keep running on their devices, but their tiles move to the new Nexus. Scripts saved on the standby have no earlier versions. Backups, the assistant and the intercom do not move: set up backup on the new Nexus, or use **Restore from my Hive** with your recovery key. A device that was switched off the whole time finds the new Nexus on the same network. Just after a takeover, the Nexus trusts each device's first call again. Both servers should be on the same network, with the Hive port (7778, TCP and UDP) open on the standby (step 2 above).
- **Switching it off** tells the standby to delete its copy. A standby that is offline keeps it until it next reaches the Nexus. Removing a device does not change the Hive's keys, so if a standby is lost or stolen, make new ones: **Fallbacks** → **Make new keys** (your password). The Nexus gets a new certificate and signing key, and every device stays on the list, blocked, until it has left the Hive and joined again; until then it still obeys whoever has the old keys. On Linux devices switch apps and scripts on again, and make a new identity export.

#### Other fallbacks

| What | When it acts | Good to know |
| --- | --- | --- |
| **Scripts** (per script) | The chosen device is offline when you press Run: the backup runs it | With **Safe to run twice** ticked, it also starts again if the device is lost mid-run (once). You still type your password to run it |
| **Watchdog duty** | A watchdog device is gone for the chosen time | Another device watches until it returns; it gets a copy of your alert passwords |
| **Apps** (per app) | The app's device is gone for the chosen time | A separate spare is set up elsewhere and **starts with empty data**, with new passwords (**Spare's passwords**). It is stopped when the first device returns, and keeps what was added to it |
| **Wake-up** | A device stops answering | Up to three wake-ups; only for computers set up for Wake-on-LAN |
| **Backup copies** | A storage device is away 1 to 5 days | Its copies are made on the others without waiting the usual week |

Heavy work already returns to the Nexus when no device can take it. Cameras, intercom and the assistant stay on their own device.

### An assistant on its own device (Hive Network)

A Pi or computer in your Hive can be given to an assistant instead: the **Nodes** page, **Assistant**, **Set up the assistant** (Super User only, with your password). Void OS installs
a fixed, tested version of OpenClaw there, connects it, and you write to it on that page. It runs from your own API key (Anthropic, OpenAI, Google or OpenRouter); they charge for it and see what it reads. With OpenRouter you can name the model as its site writes it (for example `anthropic/claude-sonnet-4.5`), or leave it to OpenRouter; what the assistant reads then goes to OpenRouter and to the company that runs the model.

- **No AI key?** Choose **No AI key** in the setup and it only listens and speaks, for [Commands without an AI key](#commands-without-an-ai-key).
- **The device:** 64-bit Linux with at least 1 GB of memory and about 4 GB free, apps switched on (Docker), only the Apps and Watchdog jobs and no other apps. One per Hive. Phones can't yet.
- **What it can do:** what you tick there, in one folder, as above, plus **See the Hive** (which devices are online, their readings and recent alerts). It can never run scripts, change jobs,
  add or remove nodes, or press Panic, and it never gets full control.
- **How it connects:** your messages to it and its requests to the Nexus both travel over the device's encrypted Hive connection, and OpenClaw itself listens on that device only,
  not on your network. Only the chosen node is heard, and only for the assistant addresses.
- **Stopping it:** **Stop** or **Remove** on the card. **Panic** and switching **Assistants** off in Access Control refuse its requests at once and stop it.
- **Be careful:** an assistant can be tricked by text it reads into doing what that text says, within what you allowed.

### Speech on this server

The listening and speaking can run on the Void OS server itself, such as a Raspberry Pi, with no node. **Settings → Assistants → Speech on this server** (Super User only). It is off until you switch it on.

- **What runs here:** *Listening only*, or *Listening and speaking*.
- **How it listens:** *Standard* (the server needs about 4 GB of memory), *Accurate* (6 GB) or *Light* (2 GB). A choice the server can't run is greyed out.
- It needs Docker (the App Store needs it too), a 64-bit system, and about 3 to 5 GB of free space. The first start downloads about 1 GB (about 3 GB with Accurate) and can take several minutes; the card says when it is **Ready**.
- Once ready, the microphone works in the assistant panel. With no assistant set up, you can say tasks and reminders (see [Commands without an AI key](#commands-without-an-ai-key)); with one, you can talk to it. It is used instead of the node's own speech.
- No speech company gets your audio, and nothing said is written down. It speaks English.
- **Test voice**, **Restart** and **Logs** are on the card. Switching it **Off** keeps the downloads for next time; **Delete what it downloaded** removes them. Switching *Assistants* off in Access Control stops it too.
- How fast it is on a Pi has **not been measured**. On a small laptop (i3), 10 seconds of speech took about 1 second to read, and speaking a sentence took about as long as saying it or a little longer; expect a Pi to be slower.

### Calling it from anywhere (Ctrl+Shift+Space)

With an assistant set up on a node, or [speech on this server](#speech-on-this-server) switched on (some requests need no assistant: see [Commands without an AI key](#commands-without-an-ai-key)), the Super User can press **Ctrl+Shift+Space** (Cmd+Shift+Space on a Mac) anywhere in Void OS. A panel opens and a glowing border shows that
the assistant can see the page. Speak or type what you want; **Escape** or the shortcut closes it. While it thinks, a light circles the border. The border stays yellow when the assistant
can't be used (none set up, its device offline, stopped or still starting).

The page stays usable underneath: clicks go through the glow. Drag the panel by its top bar to move it (it remembers the spot; double-click the bar to put it back), or press **–** to shrink it to a small round button. Small, it still listens, works and speaks; the ring round it
shows which, and a red dot means it has something for you. The shortcut or a click opens it again.

**On a phone** there is no shortcut, so the Super User has a button with a glowing dot in the top bar. Notes and Draw have no top bar: there the button floats, and you can drag it where it is not in the way. A touch screen wider than a phone gets the floating one. The keyboard stays down until you tap the text box, and in the Android app (1.0.27 or newer) **Back** closes the panel first.

**Speaking.** Tick **Talk with me** when you set the assistant up (the device needs about 4 GB of memory and 6 GB free). The microphone then starts as soon as you call it:

- It stops and sends by itself after a little over a second of quiet, so you don't see the words before they go. The microphone button stops it at once or starts it again; typing cancels it.
- If you say nothing for 8 seconds it stops and sends nothing. One recording is at most 40 seconds.
- Your speech becomes text on your own device (NVIDIA's Parakeet). Pick **How it listens** at setup, or change it later on the assistant's card (a new choice is downloaded first; until then it listens as before):
  - **Standard:** 25 languages. About 1 GB of memory for listening.
  - **Accurate:** English only, better in a noisy room, about twice as slow. Needs a device with 6 GB of memory; downloads 2.6 GB.
  - **Light:** English only, about 0.3 GB of memory, more mistakes.
- Standard understands English, Spanish, French, German, Italian, Portuguese, Dutch, Polish, Czech, Slovak, Slovenian, Croatian, Bulgarian, Romanian, Hungarian, Greek, Russian,
  Ukrainian, Swedish, Danish, Finnish, Estonian, Latvian, Lithuanian and Maltese. **Not Hindi.**
- Noise is reduced as your browser can, but it doesn't pick out your voice: other people talking nearby are written down too, and can keep it listening.
- The microphone needs Void OS opened over https (or on the same computer). The first start after setup downloads about 950 MB before it can hear and speak.

**Hearing the answer.** When you speak a question, the answer is also read aloud in English, in the voice called Bella, made on your own device. Typed questions are answered in writing only.
The speaker button at the top of the panel turns reading aloud off; **Test voice** on the Nodes page (or in Settings → Assistants, for speech on the server) checks that it works.

- It starts reading as soon as the first sentence is written, without waiting for the rest, a few sentences at a time. It can take a sentence slower or faster, softer, lean on a word, or pause before a new subject. Lists, tables and code are not read out in full.
- **Interrupt it** by starting to talk, or press the microphone button. It stops, and your next question tells it how far you heard. If it was still writing, it is stopped there. Say "stop" to just stop it. A cough or its own voice makes it pause and carry on.
- **Stop** (the button while it works, or talking over it) says what was **done** and what was **not done**. Anything already done stays done; nothing is undone.
- A very short word is sometimes missed while it talks; say it again or press the button. Headphones help if your speakers are loud.

It answers in formatted text (lists, tables, code with a copy button, links that show where they go), and can do these things:

- **Point things out** on the page: a box, circle, underline, highlighter stroke or arrow, in one of eight colours, with a short label. **Clear** takes them away.
- **Take you** to another page.
- **Write and draw:** in Notes it writes in the open note, and in Draw it adds shapes, lines and text to the open board or slide. A pointer marked **Void AI** shows where it is working, and one
  **Ctrl+Z** takes back the whole answer. It never removes or moves what is already there on a drawing; in a note it can replace the text you have selected.
- **Where others can see, it asks first.** For a note or board that someone else can open (**Shared**, another account's files, shared notes, a share
  link, a board with members or a link) it shows what it would put there, with **Write it** or **Draw it**. Its own tools don't write in such places at
  all: they are told to have you do it.
- **Type a message** into the open chat. It is never sent for you.
- **Ask before changing anything else.** Starting, stopping or restarting a container, or moving, renaming, trashing or making a folder in the folder you are looking at, appears as a button that says exactly what will
  happen. Nothing happens until you press it, and saying "yes" does not press it.
- **Ask you a question:** with up to four answer buttons (sometimes you can pick several), or in your own words. If you spoke your message, the microphone opens again after a question.
- **Show your files:** a picture, sound, video or any other file, with Download and Show in Files. Nothing plays by itself, and nothing is loaded from other websites.

What to know:

- **What it sees:** the page you are on. On the dashboard, Containers, App Store and Files that is the visible words; in Notes, the text around your cursor; in Draw, what is on the board. On every other page its
  name and the names of its headings, buttons and field labels, not what is in it. That goes to the AI company you chose, with your message.
- **Never:** Void Pass, locked notes and the Photos locked folder. The panel and border are hidden there and nothing is read. It can't open Void Pass or the terminal.
- **Going to another app** doesn't stop it. Changes meant for a note or slide you have left wait until you are back (**Take me there**); if it is in the middle of writing or drawing when you leave, it finishes and saves at once.
- **Not yet:** feelings in the voice (it can't laugh or sound excited), watching it work step by step (you see its answer grow, not what its tools are doing), changing Photos, installing from the App Store (it can point at the button), other accounts,
  and Notes or Draw opened in a tab of their own.

### Commands without an AI key

Void OS carries out three kinds of request itself. No AI company is involved and no key is needed. Type them in the Void AI panel (**Ctrl+Shift+Space**, Super User) or on the
assistant's card, say them, or send them to your Discord bot. A task becomes a note in your calendar's folder, so it shows on the Board and the Calendar.

| What you want | Say or type |
|---|---|
| Add a task | "add milk to my to-do list", "put milk on my tasks", "write milk in my todo list", "note down milk on my task list", "add to my list milk", "add a task to water plants", "create a to-do called water plants", "make a task water plants", "new task water plants" |
| Be reminded | "remind me to stretch", "set a reminder to stretch", "add a reminder…", "create a reminder…", "make a reminder…", "give me a reminder…" |
| Be called | "call me at 5 to leave", "ring me in 20 minutes", "phone me tomorrow at 8 to leave" |

**Saying when.** Put any of these in the sentence:

- today, tonight (9 PM), tomorrow, the day after tomorrow, this or tomorrow morning (9 AM), afternoon (3 PM), evening (7 PM), night (9 PM)
- a weekday ("Friday", "next Friday"), "next week", a date ("5 January", "January 5th", "2027-01-05")
- "in 20 minutes", "in half an hour", "in an hour", "in 2 days", "in a week"
- "at 5", "at 5 pm", "at 17:30", "at five thirty", "noon", "midnight", "at 8 in the morning"
- "every day", "every week", "every month", "every year", "every Monday", "daily", "weekly", "monthly" (give a time or day too)

Without am or pm, 1 to 6 means afternoon, and 7 to 11 means morning unless that has passed. Fillers such as "hey Void", "can you" and "please" are ignored. A time already gone is refused.

- **With an AI assistant set up**, a reminder or call with no time goes to the assistant instead, which can ask or work it out.
- **Voice without a key:** on the Nodes page, choose **No AI key: tasks and reminders only** when you set the assistant up. Only the listening and speaking parts are installed
  (same device needs as **Talk with me**), and it answers aloud, "Added …". Anything that isn't one of these requests gets a short note saying so.
- **Typing needs no setup at all.** With no assistant the border stays yellow, and these requests still work.
- **A call rings** only if **Calls from Void OS** allows it (see [Calls from Void OS](#calls-from-void-os)); if it is set to *Never*, you are told and get the reminder alone.
- **Limits:** English only. There is one to-do list: named lists ("add milk to the shopping list") are not handled. One request at a time, not "add milk and eggs" as two tasks.

## 🌍 Remote access

### Cloudflare Quick Tunnel

A free public `https://xxxx.trycloudflare.com` address with no account, domain or
open ports. Install `cloudflared` (the installers offer it), set
`VOID_CLOUDFLARE_TUNNEL=true`, and restart. The dashboard, API, terminal, WebDAV
and intercom share one port, so one tunnel covers everything.

**Settings → Remote access** (Admins) shows the tunnel's live status. The dashboard's own temporary address is shown
to the **Super User only**; an Admin sees whether the tunnel is up, and the app tunnels:
- *Not enabled* / *cloudflared not found* — with what to do about it;
- *Starting…*, *Reconnecting…* or *Retrying…* while it works;
- the public address once connected (Super User), with a copy button. The panel keeps
  watching, because the address **changes whenever the tunnel restarts**; it
  never leaves a dead address on screen.
- A line under it says whether **the public link actually answers** (Void OS asks
  the address for its own health check every minute). If it doesn't, the panel
  says so and why. A brand-new link can take a minute to start working, and
  your own DNS or firewall can block that check, so open the link from your phone
  to be sure.
- While the tunnel is not connected, a **cloudflared output (for troubleshooting)** box shows whether the process is
  running, Void OS's own notes (which `cloudflared` it started, its exit code, any other `cloudflared` processes on the
  machine) and what `cloudflared` printed.
- Under the dashboard link, **App tunnels** lists every app that has its own tunnel, each with the same tear-open strip and
  copy button, its live status, and its temporary `trycloudflare.com` address (not the fixed `workers.dev` one that
  forwards to it).

Void OS learns the address from `cloudflared`'s output **and** from `cloudflared`'s own local status page (the tunnel
is started with `--metrics` on a free local port), so the status doesn't depend on the output reaching Void OS. After
updating Void OS, restart it once so the tunnel is started that way (an older `cloudflared` left running keeps its old address).

If the tunnel drops it restarts itself after `CF_RESTART_DELAY` seconds. The
tunnel targets `127.0.0.1` (not `localhost`), so it works on machines where
`localhost` resolves to IPv6 first.

### Release signing

Releases are signed, and Void OS checks the signature before it installs an update.

### A stable address (Cloudflare Worker)

Quick Tunnel addresses change on every restart. For a permanent address, use a
free Cloudflare Worker (`<name>.<account>.workers.dev`, no domain needed):

1. Create a Workers KV namespace and put its ID in `.env` as `CF_KV_NAMESPACE`.
   Install `wrangler` and run `wrangler login` once (or set `CLOUDFLARE_API_TOKEN`
   with *Workers KV Storage: Edit*).
2. Deploy [`scripts/cloudflare-worker-example.js`](<./scripts/cloudflare-worker-example.js>)
   as a Worker and bind the namespace to it as **`TUNNEL`**.
3. Optionally set `CF_WORKER_URL` so Settings shows the address.

Every time the tunnel gets a new address, Void OS writes it to the KV key
`current` and the Worker forwards everything there, including WebSockets. If
Void OS is offline (nothing stored, no answer within 2 seconds, a DNS failure, or a 500/502/503/504/52x/530/1016
answer from the tunnel) the Worker shows the animated black-hole offline page, which retries by itself every 10 seconds.
A real 500 from Void OS that is not JSON also shows that page; delete `500` from `SERVER_DOWN` in the Worker if you would rather see
Void OS's own error and its reference code. An error Void OS reports as JSON (every API error) is passed on unchanged. Sync status appears in **Settings → Remote access**.

### A separate tunnel per app

Any app tile can get its **own** Quick Tunnel: tick *Route through its own
Cloudflare Tunnel* in the tile's dialog and give its local port (or pick a
running container). The tile shows *Connecting…* until it's up, restarts it if it
drops and stops it when you turn it off or delete the tile. Each app gets a
whole address of its own, which is why apps that dislike sub-paths (Portainer,
Immich, code-server) work cleanly.

- Up to `VOID_MAX_APP_TUNNELS` (6) at once; only running tunnels count.
- Addresses change on restart. **Void OS can give an app a fixed `name.you.workers.dev` address for you**:
  in *Settings → App addresses → Fixed workers.dev addresses* paste a Cloudflare API token (or the Global API Key with your account's email, see *Token or Global API Key* below)
  (**Account › Workers Scripts › Edit**, **Account › Workers KV Storage › Edit**, **Account › Account Settings › Read**),
  then tick *Give it a fixed address on workers.dev* in the app's Edit dialog. Void OS uploads the
  Worker (the one in `scripts/cloudflare-worker-example.js`, bound to a KV namespace and `KEY_NAME=app_<tile id>`),
  switches its workers.dev address on, and writes the tunnel's current address into KV every time the
  tunnel connects, through the API (no Node.js needed). The tile and Settings then show the fixed address.
  Turning it off, renaming it or deleting the tile deletes the Worker. Void OS only ever replaces or
  deletes Workers it made itself, and refuses a name that one of your own Workers already uses.
  The account needs a workers.dev name (open Workers & Pages in the dashboard once). Doing it by hand still
  works: deploy another copy of the Worker with `KEY_NAME=app_<tile id>`.
- Containers that don't publish a host port can't be tunneled directly.
- Quick Tunnels are best-effort and anonymous; for a fixed address on your own
  domain see the next section.
- **Cloudflare rate limit.** Cloudflare only lets a network start so many temporary tunnels in a short time (error 1015 /
  HTTP 429). When Void OS sees that, it **pauses every temporary tunnel** (the dashboard's and each app's) for about 10
  minutes (15, then 20 if it happens again within the hour; Cloudflare's own limit takes 10–20 minutes to clear) instead of
  asking again every few seconds, which only keeps the limit tripped. Every admin's page shows a bar saying so, with the time
  left; the tiles and Settings → Remote access say "Paused"; the bell and your notification channels get a message when it
  starts and when it ends. The tunnels then come back by themselves, the dashboard first and the apps spread out over a
  minute. Your local address keeps working throughout.
- **The offline page of a per-app Worker** tells the two cases apart. When only the app is down (its tunnel answers 502, or
  the dashboard's own link still answers) it says "*App* isn't available" and that Void OS is running. When Void OS itself
  can't be reached it says "Void OS is offline". Workers made by Void OS know the app's name (`APP_NAME`); the dashboard's own
  Worker always says "Void OS is offline".
- **Memory warning and swap.** When memory stays at 90% or more for a minute, every admin gets a bar on every page, a bell entry (and ntfy/email) naming the
  containers or processes using the most, and a note when it is back to normal.
  On Linux Void OS also asks the kernel to stop itself and `cloudflared` last when memory runs out (`oom_score_adj -500`); that needs root, or
  `OOMScoreAdjust=-500` in the systemd unit. Settings > Updates & backup > *Memory & swap* (Super User, Linux) shows the swap in use and adds or removes a swap
  file: it reserves the space, runs `mkswap` and `swapon`, and adds the line to `/etc/fstab` so it stays after a reboot. It needs root or passwordless `sudo`;
  otherwise the page shows the exact commands to run by hand. Void OS only removes swap files it made. Put the file on an SSD or hard drive, not an SD card.
  Immich in the App Store now has `oom_score_adj` on its containers, so under memory pressure they are stopped before the tunnel or Void OS.
- **Public link that stays down while the machine is fine.** A temporary tunnel can say "connected" while carrying nothing (its connections to Cloudflare
  died in a router reconnect or an outage, but `cloudflared` never exited, so nothing restarted it), and a failed push of the new address to the Worker used to be
  given up on after four tries. Now, if the public link of the dashboard or of an app has not answered for 3 checks in a row (one a minute) while the internet is
  reachable, `cloudflared` is restarted (at most once every 10 minutes, as Cloudflare limits how fast temporary tunnels may start), and Void OS keeps
  pushing the current address to the Worker, waiting longer between tries (2 to 15 minutes), until the Worker has it.
- **Scheduled restart of the machine.** Settings > Updates & backup > *Scheduled restart* (Super User, Linux): once the machine has been running for the hours you
  pick (12 by default, 2 hours to 30 days) it is restarted by `systemctl reboot`, and Void OS comes back with it (it must start with the machine; the installer
  sets that up). The time counted is the machine's uptime, which doesn't jump when the clock is corrected after boot, so it can't restart twice in a row. It writes
  the restart into the Activity Log first, tells the Super User, and waits (at most 30 minutes) while a file is arriving through an upload link. It needs root or
  passwordless `sudo` (`sudo -n systemctl reboot` must work); without it the switch can't be turned on and the page says why.
- **Updating the dashboard's own Worker** (e.g. `voidos.you.workers.dev`): Settings > App addresses > *Void OS's own address*. Enter the Worker's name
  and Void OS uploads the current Worker code to it through the connected token. The Worker's variables (the KV binding, `KEY_NAME`, secrets) are kept;
  only the code changes (and the secret below is added). With *Update it by itself after Void OS updates* on, it is uploaded again shortly after every update. A dashboard Worker you made by hand and never named here is found by itself (it has to run Void OS's Worker code, use the same KV namespace and be the only such one) and kept up to date too, which replaces any edit of yours in it; switch the option off to prevent that. Every other Worker Void OS made (apps, websites, Photos) is refreshed after every update as well, and an upload that fails is tried again.
- **Real visitor addresses behind the Worker**: Cloudflare shows Void OS the Worker's own address and location, so Sessions, the activity log and the sign-in
  lockout would all see Cloudflare. The dashboard and Photos Workers that Void OS uploads therefore get a secret, `PROXY_KEY`, and with it say who the visitor is.
  For a Worker made by hand, add that secret to the Worker and the same text to `.env` as `VOID_PROXY_KEY`.
- **A Photos address**: once Workers are connected, Void OS makes a Worker of its own for Photos by itself (`photos.you.workers.dev`, or `voidos-photos` / `void-photos` if `photos` is
  taken; it never touches a Worker it did not make). It forwards to the dashboard like the dashboard's Worker and sends its bare address to `/photos`, so opening it on a phone starts the Photos app,
  ready to install on the home screen. Settings > App addresses > *Photos address* shows it, renames it, removes it, or turns the automatic part off; the Photos app's menu has *Copy this app's address*.

### Your own domain for an app (jellyfin.example.com)

If your domain is on Cloudflare, a tile can have a fixed address on it instead
of a temporary `trycloudflare.com` link. In the tile's dialog, under the tunnel
options, open *Use your own domain*, enter the domain and a Cloudflare API token,
then type a name for the app (just `jellyfin` is enough). Void OS does the rest:

- creates a named Cloudflare Tunnel for the tile and a proxied DNS record for the
  address, points the tunnel at the app's port, and runs it. HTTPS comes from
  Cloudflare; nothing is port-forwarded.
- keeps working across restarts (the address never changes), and the Access Gate
  still sits in front when it's on.
- tidies up: removing the address, or deleting the tile, deletes the tunnel and
  the DNS record Void OS created.

The token needs three permissions, limited to your domain (create it at
dash.cloudflare.com/profile/api-tokens → *Create Custom Token*):
**Account › Cloudflare Tunnel › Edit**, **Zone › DNS › Edit**, **Zone › Zone › Read**.
It is stored encrypted and never shown again. The domain is connected once and
shared by every tile; *Disconnect domain* removes it (after the tiles using it
drop their address). If `VOID_SECRET_KEY` is changed the stored token
can't be read and the domain has to be connected again.

**Main domain, `www` and other names.** A tile can take the domain itself (`example.com`), `www.example.com` or any other
name one level under it (Cloudflare's free certificate covers no deeper), so a container's port can serve your main site.
One tile has one name: for both `example.com` and `www.example.com`, make two tiles for the same port. Mail and text
records on a name stay as they are.

**Sending `www` to the main domain (or back).** With `example.com` or `www.example.com` as a tile's address, tick
*Also send ... here*. Void OS makes a permanent (301) redirect rule in your Cloudflare, keeping the path, so one tile
serves both names and search engines see one site. The token needs **Zone > Single Redirect > Edit** as well; without it
the address still works and you are told what to add. Unticking, changing the address or deleting the tile removes the
rule. Cloudflare's free plan allows a limited number of such rules. (The WordPress tab's *Publish on your domain* offers
the same box.)

**A name that already has a record.** Void OS shows what is there (type, where it points, whether it goes through
Cloudflare, its note, when it was added and whether Void OS made it) and leaves it alone. The **Super User** can choose to
replace it, with their Void OS password; wrong passwords count towards the sign-in lockout. What was there is written to
the activity log, and if the new record can't be made the old one is put back.

**Token or Global API Key.** Wherever Void OS asks for a Cloudflare token you can give your account's **Global API
Key** instead (My Profile > API Tokens > Global API Key > View), together with the email you sign in to Cloudflare with.
It needs no permissions setting up, and that is the catch: it can do **anything on your whole Cloudflare account**, every
domain in it included, so whoever gets into your server gets all of that too. A token limited to the permissions above
is the safer choice. To stop using a key: *Disconnect* in Void OS, then **Change** the key in Cloudflare.

**Settings → App addresses** (Admins) lists every tile with how it is reached
(your domain, a temporary link, or local only), whether it is online, a lock if
the Access Gate is on, and Open / Copy / Edit buttons. It also shows the
connected domain (or the form to connect one, so it can be done here as well as
in a tile's dialog) and refreshes by itself while a tunnel is still connecting.

### Void OS on your own domain (a server with a public IP)

A VPS, or any server with a static public IP of its own, doesn't need a tunnel. **Settings > App addresses > Void OS on
your domain** (Super User) puts the dashboard on a name such as `home-7f3a.example.com`, with Cloudflare in front. Your
main domain and your other names are not touched, so a website can stay there.

1. Connect your domain under *Your domain* on the same page (see the section above).
2. In Cloudflare, edit that API token and add **Zone > SSL and Certificates > Edit**, **Zone > Origin Rules > Edit** and
   **Zone > Config Rules > Edit**.
3. Open port **8443** (TCP) in your server provider's firewall. With `ufw` on the server: `sudo ufw allow 8443/tcp`.
4. Enter a name and the server's public IP, and press **Set it up**.
5. Once it shows *Working* and you have signed in at the new address, press **Close port 7777 to the outside**.

Void OS makes the DNS record, gets Cloudflare's free certificate, answers HTTPS itself on port 8443 (only Cloudflare is let
in), and tells Cloudflare to send your name there, so the address has no port in it. Nothing needs root and no web server
is installed.

Before you switch an existing install:

- **Passkeys belong to one address.** Those made at the old one, the Void Pass one included, won't work at the new one.
  Make sure your password and recovery key work first.
- Everyone signs in again, and the phone and Windows apps need the new address.
- If *Verify you are human* is on, add the new name to its addresses first.

**If the address stops working** and port 7777 is closed, sign in to the server over SSH and run `voidos address open`,
then `voidos restart`. `voidos address off` removes the address altogether. The **Panic** button with *the dashboard's own
tunnel* ticked shuts this address too; to release it without the address, open a tunnel from your computer
(`ssh -L 7777:127.0.0.1:7777 you@server`) and use `http://localhost:7777`.

Limits: the name is one level under your domain (Cloudflare's free certificate covers no more), it needs an IPv4 address,
and it is not for a home connection whose public IP changes. A hard-to-guess name only hides the address; your password and
two-factor protect it. **Docker apps publish their own ports**: on a public server close them in the provider's firewall,
because `ufw` does not block them.

### Access Gate for tunneled apps

A tunneled app is reachable by anyone with its address, protected only by the
app's own login. The **Access Gate** puts a PIN (exactly 6 digits, on a keypad)
or a password (6–64 characters) in front: tick *Require a PIN or password* in the
tile's dialog and choose how long an unlock is remembered (1 hour to 30 days).
Gated tiles show a lock.

- It sits between `cloudflared` and the app, so it protects the raw tunnel
  address, a Worker address, or anything else that reaches the tunnel. If the
  gate can't start, the tunnel isn't started (it never falls back to the open
  port).
- If the gate process crashes it comes back on the **same port**, so the tunnel
  keeps working.
- The unlock cookie works only for that one app and its current PIN; changing
  the PIN signs everyone out of that app.
- With **Human check on sign-in** on, the PIN page also asks Cloudflare's *Verify you are human* box, at the addresses that
  check lists (your domain, your workers.dev address). A random `trycloudflare.com` link can't be listed, so it isn't asked
  there: someone who knows an app's raw link can reach its PIN page without the box.
- Wrong guesses lock out the visitor, and a gate-wide limit stops guessing from many
  addresses. Unlocks and failures appear in the Activity Log.
- It's an extra layer, not a replacement for the app's own login, and not
  per-person identity.

### Behind your own reverse proxy

With your own domain a reverse proxy gives you HTTPS. **Caddy** does it
automatically:

```
yourdomain.com {
    reverse_proxy localhost:7777
}
```

Then in `.env`: `VOID_COOKIE_SECURE=true` (also enables HSTS) and
`VOID_TRUST_PROXY_HEADERS=true` so Void OS knows visitors use `https://` and sees
their real IPs. **Only enable the second if Void OS can be reached solely through
the proxy**, otherwise someone connecting directly could fake those headers.
WebSockets pass through Caddy with no extra config; with nginx, forward the
`Upgrade` and `Connection` headers.

Hosting other apps on sibling subdomains next to Void OS? Void OS refuses
requests from other sites, including sibling subdomains, so a compromised app
can't act on your behalf. If you deliberately call the API from another site you
control, list it in `VOID_ALLOWED_ORIGINS`. Your own addresses need no listing: the dashboard's tunnel address and the Cloudflare Worker in `CF_WORKER_URL` are recognised automatically.

---

## 📰 WordPress on this server

A tab for a WordPress installed **directly on the server, not in Docker** (Linux, Super User only). Run one of these on
the server, once:

```
sudo voidos wordpress setup                        # install a new site (Debian, Ubuntu, Raspberry Pi OS)
sudo voidos wordpress setup --path /var/www/html   # look after one that is already there
sudo voidos wordpress remove                       # take the tab's access away; the site stays
```

A new site gets Nginx, PHP, MariaDB and WordPress's own command tool (checked against its checksum), with its own user.
The command asks for the site's name, an admin name and your email, and prints the admin password once.

In the tab: start, stop and restart the three services; update WordPress, plugins and themes (a backup is made first);
switch plugins and themes on or off or delete them; back up (by hand, daily or weekly), download and restore; set a
WordPress user's password; read the error logs; publish the site on your domain (a dashboard tile with its own
Cloudflare tunnel). Anything that changes the site or hands out its files asks for the Super User Key, when you set one.

**After updating Void OS, run `sudo voidos wordpress setup` once more.** The two features below need it; the tab says so.

The tab has a switch under **Access Control > Features**. Off, the page and its addresses are refused; the site itself is
left as it is (moved admin pages, a maintenance page and scheduled backups all carry on).

**Admin pages on their own address.** *Move the admin pages* puts `/wp-admin` and the sign-in page on another port, and
takes them off the site, where they then answer 404 (the password box of a protected post keeps working).

- With your domain connected, give them a name of their own (`admin.example.com`): it gets a dashboard tile and its own
  Cloudflare tunnel, and the port answers this computer only.
- Without a name the port answers **your own home or private network only** (Tailscale included), and only when you call
  the server by its own address or name (`http://192.168.1.10:8081`). A server rented on the internet needs a name.

*Put them back* undoes it. While they are moved: XML-RPC is closed on the site (the WordPress phone app and Jetpack use
it), visitors can't register or reset a password on the site, the link in WordPress's "your site has a critical error"
email points at the old address (change the name in it by hand), and if Void OS is down the admin pages are unreachable.
To undo everything by hand, delete `wp-content/mu-plugins/voidos-front.php`. Sign-in forms that plugins put on the site
itself (a shop's *My account*) keep working there. An admin name can be found by others: for more protection put
Cloudflare Access in front of it.

**Maintenance.** Add your own 404 page (one HTML file with its styles inside, up to 512 KB), then *Take the site down*.
Visitors get your page with a 404. You still see the site at the admin address, or, with the admin pages not moved, when
signed in to WordPress as someone who can write. Scheduled tasks keep running and uploaded pictures keep loading. A page
cache plugin may go on showing saved pages (the tab warns about it), and search engines drop pages that answer 404 for
days, so keep it short.

Good to know:

- **Without Docker nothing boxes WordPress in.** A hacked plugin runs on the same system as Void OS. Setup checks that
  the WordPress user can't read Void OS's settings or your files, and asks before closing them to it.
- Backups stay on the server's system disk, in `/var/lib/voidos-wp/backups`. Download the ones you want to keep safe.
- A new site answers on port 80 at the server's address at setup time. If that address changes, set it again in the tab.
- On a server with a public IP, close port 80 in the provider's firewall if the site should only be reached through
  its published name.
- One site per server.

## 🧱 Firewall

**Firewall** in the side bar (Super User, Linux) manages the server's firewall, `ufw`. Set it up once on the server:

```bash
sudo voidos firewall setup
```

It installs `ufw` if needed and does not switch it on. On the page you can:

- turn the firewall on and off, and choose what happens to connections no rule covers;
- add rules (allow, block, refuse or rate-limit a port, a range or an address) with ready-made choices for common services;
- see which programs are listening and who can reach each one, and open or close them from there;
- see what was blocked in the last day.

**You can't easily lock yourself out.** A change that could cut you off shows a countdown and is undone after 60 seconds
unless you press **Keep**. SSH and Void OS's own ports are opened before the firewall goes on, and a rule that would shut
out the device you are using is refused. Changing anything needs the Super User Key, if you have one.

**Two things to know.** Ports published by Docker containers are reachable whatever `ufw` says (the page tells you which).
And anyone who can run commands as the account Void OS runs as, through the Terminal for instance, can change the firewall
without the page. `sudo voidos firewall remove` takes the page's access away and leaves the firewall as it is.

---

## 👥 Users and permissions

There are three ranks: **Super User → Admin → Guest**. There is exactly one
Super User, created during setup.

| | Super User | Admin | Guest |
|---|---|---|---|
| Dashboard, Recycle Bin, search, WebDAV, share links, own cloud accounts | ✓ | ✓ | ✓ (own scope) |
| Files | everything | everything by default¹ | Shared + own folder |
| Files → App data (the App Store apps' own data folders; the Super User can also delete a folder left behind by an uninstalled app, never one an installed app or container is using) | ✓ | ✗ | ✗ |
| App Store, Containers | ✓ | ✓ by default¹ | ✗ |
| App tiles: add, edit, remove, hide from Guests | ✓ | ✓ | view only |
| Hide a tile from Admins | ✓ | ✗ (can't see or change tiles hidden from them) | ✗ |
| External storage, Remote access status | ✓ | ✓ | ✗ |
| Access Control: people, Activity Log, Error Log summaries | ✓ | ✓ | ✗ |
| Create, delete and reset Guests; grant a Guest Terminal / Intercom² | ✓ | ✓ | ✗ |
| Create, delete, promote, demote Admins; change an Admin's permissions | ✓ | ✗ | ✗ |
| Terminal | always | off by default¹ | if granted |
| Intercom | always | off by default¹ | if granted |
| Panic button, notification settings and test messages | ✓ | ✗ (can read settings) | ✗ |
| Error Log traces, clearing logs, Backup and restore, Updates, restarting the server, server-wide settings, Super User Key | ✓ | ✗ | ✗ |
| Transfer the Super User title | ✓ | ✗ | ✗ |
| Sessions | everyone's | own + Guests' | own |

¹ Per-Admin switches the Super User controls: `docker` and `guest_file_view`
(browsing other people's folders) default **on**; `terminal` and `intercom`
default **off**. An Admin whose `guest_file_view` is off sees the same limited
file tree as a Guest.
² An Admin can only grant a Guest something the Admin has themselves.

Every permission is enforced on the server; buttons a rank can't use are hidden
or disabled in the interface, and the server refuses them anyway.

**Transferring Super User** is done from Access Control, on an Admin's row. It's
one step — the Admin becomes Super User and you become an Admin — so there is
never zero or two. The Super User can't be deleted or demoted any other way.

### Access Control

Everyone's accounts: create accounts, reset passwords (which signs that account
out everywhere and closes its terminal and intercom), and grant permissions.
**Deleting an account** also removes its share links and cloud-sync pairs and
signs it out. Access Control also holds:

- the **Activity Log** — sign-ins (and failures), file operations, user and
  permission changes, sessions, shares, installs and more, filterable, capped at
  `VOID_AUDIT_MAX_ENTRIES` (5,000). It scrolls inside its own box, so the Error
  Log below it stays within reach;
- the **Error Log** (see [Troubleshooting](#troubleshooting));
- **App visibility** — hide a tile from Guests (any admin) or from Admins (Super
  User);
- **Panic button** (Super User) — press and hold the big button (about a second and a half, so it can't be hit by
  accident) to take Void OS off the internet: it always stops every app tile's tunnel, and you can also tick the
  dashboard's own tunnel and every running Docker container. While it is on, a bar on every admin's page says so, the card
  lists exactly what was stopped, and it stays on even if Void OS restarts. **Bring everything back online** starts exactly
  what Panic stopped: containers first (databases and caches before the apps), then the tunnels a few seconds apart, and the
  dashboard tunnel is released; anything that couldn't start is listed with the reason. A tile you switched back on by hand
  during the emergency is left as you set it.

### Feature switches

**Access Control > Features** (Super User only) is a small box with a **Manage features** button. It opens a popup that lists every
switchable part of Void OS by category, like attaching and detaching modules. Tick what should be on and untick what should be off:
the popup marks each change and says how many are **unsaved**, and nothing happens until you press **Confirm changes**. A review
step shows what will be detached (with a warning where it matters, for example tunnels), then a short loading, then it is done.
The features, by category: **Communication** (Chat, Intercom), **Media** (Photos, Draw), **Writing and notes** (Notes), **Files and sharing** (Share links, which
include upload links; Websites; Ebook reader and Office preview; PC sync (Windows app); Network drive (WebDAV); Cloud storage and sync; External and network
drives), **Apps and containers** (Containers, App Store), **Remote access** (Tunnels, which include your own domain and the fixed
workers.dev addresses), **System tools** (Server tuning: power mode, swap, stress test and scheduled reboot; Backup and restore;
Terminal) and **Phones** (Android app, Google push).

A feature that is **off** is detached for everybody, you included, right away and without a restart: its buttons, pages and
settings cards disappear in every open tab and in the Android app, every address that belongs to it (pages, the API, live
connections, public `/p/` and `/s/` links) answers "turned off", and what it had running is stopped (open terminals and
intercom connections are closed, cloud sync pauses, tunnels are shut down; a warning says so first). Nothing is deleted: messages,
photos, links and files stay exactly where they are and are back when you switch the feature on. What is off is remembered
across restarts, and switching one off or on is written to the activity log. Switching one back on brings it back just
as quickly, in every open tab, with nothing reloaded. Signing in, Files, Settings, Access Control,
Sessions, updates and Panic have no switch, so there is always a way back. **Turn everything back on** resets all of them.

### Live enforcement

Permission changes apply instantly to people who are signed in: their rank badge
and menu update, the page they're on is redrawn, losing a permission removes that
section and redirects them if they're on it, revoking Terminal or Intercom closes
the live connection, and deleting an account signs it out.

### Two-factor sign-in

Optional, per account. Turn it on in **Settings → Security → Two-factor
authentication** (any rank), the same way Discord does it:

1. Enter your password.
2. Scan the QR code with an authenticator app (Google Authenticator, Aegis, Authy,
   1Password…), or type the key in by hand, then enter the 6-digit code it shows.
3. Save the **10 backup codes** shown once (copy or download them). Each works one
   time in place of an app code.

From then on, signing in asks for your password and then a code. Turning it on
signs out your other devices. To turn it off, or to get or choose backup codes, you
re-enter your password and give a code. Wrong codes count toward the
sign-in lockout, an account pauses for 5 minutes after 5 wrong codes, and a code
can't be used twice.

**Lost your phone and your backup codes?** An Admin can reset a Guest's two-factor
sign-in and the Super User can reset anyone's (**Access Control → Reset 2FA**); the
person is signed out everywhere and signs in with just their password. If the Super
User is locked out, run this on the server:

```
voidos reset-2fa <username>
```

**Forgot the password?** On the server's own terminal the Super User can set a new one
without turning two-factor off:

```
voidos reset-password <username>          # asks for the new password twice (or --generate)
```

If the account has two-factor sign-in, the command also prints a **recovery code**
(built on the same idea as the custom backup code): it works once, for 24 hours
(`--hours N` changes that), and only together with the new password. After signing in
with it the person is asked to make new backup codes, and an unused recovery code
stops working as soon as they get in some other way. Hand both to them in person.
`--no-2fa` turns two-factor off instead, and an account that has its own custom backup
code needs no recovery code. The account is signed out everywhere, and the change is
in the Activity log and in the person's bell.

### The `voidos` command

On Linux and macOS the installer provides `voidos`; on Windows the installer puts the
`scripts` folder on your PATH, so a **new** Command Prompt understands it too (or use
`scripts\voidos.cmd`). Everywhere, `python voidos.py <command>` does the same. These
run on the server itself, so they are no way in for anyone who only has the web
address. The server can keep running; run them as the same user that owns the
`settings` folder (the command does that for you, asking for `sudo` if needed).

| Command | What it does |
|---|---|
| `voidos users` | accounts, ranks, open sessions, two-factor state (also flags a secret that can't be read) |
| `voidos reset-password <user>` | a new password; two-factor stays on with a one-time recovery code (`--no-2fa`, `--generate`, `--hours N`) |
| `voidos reset-2fa <user>` / `--all` | turn two-factor off for one account or everyone |
| `voidos unlock` | lift the pauses after wrong passwords or codes, on a running server too |
| `voidos signout <user>` / `--all` | end sessions and unlink phone, PC and Discord |
| `voidos make-superuser <user>` | hand the Super User title to an Admin (the old one becomes an Admin and is signed out, which also closes their open Terminal) |
| `voidos reset-super-user-key` | set the Super User Key, or `--remove` it (restart to apply; the old name `reset-terminal-password` still works) |
| `voidos setup-code` | the code asked when a new server is set up from the internet |
| `sudo voidos wordpress setup` | WordPress on this server, managed from its own tab |
| `voidos address` | your own address on a public server; `open` lets port 7777 be reached again, `off` removes the address |
| `voidos doctor` | checks Python, folders, free space, `.env`, the secret key, the Super User, unreadable two-factor secrets, the port and helper programs |
| `voidos backup [folder]` | a zip of `settings/` and `.env` (private to you: it holds accounts and the secret key) |
| `voidos start`, `stop`, `restart`, `status`, `logs`, `update` ... | Linux and macOS: run the server (`voidos help`) |

The secret is stored encrypted, so a copy of
`users.json` can't be used to generate codes; if `VOID_SECRET_KEY` changes, those
accounts can't sign in until their two-factor sign-in is reset. Install
`segno` (it's in `requirements.txt`) for the QR code; without it the page shows
the key only.

### Sessions

**Sessions** lists every device signed in to your account — browser, IP, last
activity — with revoke for one device or *sign out everywhere else*. Admins also
see and can revoke every Guest's sessions; the Super User sees everyone's. An
Admin never sees another Admin's or the Super User's IP or location. Changing
your password signs out your other devices.

The country shown next to a session comes from a lookup of the visitor's public IP
at **ip-api.com** (plain HTTP, once per sign-in; private and LAN addresses are
never sent). Set `VOID_GEOLOCATE=off` and no IP ever leaves your server.

---

## 🖼️ Photos

A family photo and video library built into Void OS. Everyone with an account adds to one **Family library**; each person also has a **private library** nobody else sees. The originals are ordinary files in ordinary folders, sorted by year and month, so they can be browsed, backed up and moved like any other file:

- Family library: `void-photos/family/<year>/<month>/` (in the Files root)
- Private library: `void-photos/<your folder>/<year>/<month>/`

The index (dates, places, favorites, albums, links) is one SQLite file, `photos.db`. It can always be rebuilt from the folders; only albums, favorites, stacks, edits and share links exist nowhere else, so they are part of a Void OS backup.

### Where it opens

The *Photos* entry in the sidebar shows the Photos app inside Void OS. The same app lives at **`/photos`**, for a browser tab of its own or to install on a phone (menu, then *Install*), where it gets its own home-screen icon (`/photos/manifest.webmanifest`). *Settings, Appearance, Photos* chooses whether the sidebar entry shows it in place or opens a new tab (remembered per device). Signing in through `/photos` returns to `/photos`.

On a wide screen a sidebar lists Photos, Timeline, Favorites, Videos, Places, your albums, and Tidy up, Archive, Locked folder and Trash. On a phone, tabs along the bottom hold Photos, Albums, Favorites and Library (everything else).

### Arranging your photos

- **Select**: click a photo's tick, then drag across others to take a run of them, or drag from an empty spot to draw a box. The tick beside a day takes the whole day. On a phone, press and hold a photo.
- **Right-click** a photo for its actions; right-click an album in the sidebar to rename, share or delete it.
- **Keyboard**: arrows move, Shift with arrows selects, X selects one, Enter opens, Ctrl+A selects everything loaded, F favorite, A archive, L add to album, Delete moves to the trash, `/` searches, `?` lists them all.
- **Albums**: drag selected photos onto an album in the sidebar, or onto the **+** to make a new one. Inside an album you can remove photos (they stay in the library), choose the cover, and order it *Newest*, *Oldest* or *My order*; press **Rearrange** to drag photos into place.
- **Albums page**: search them, sort by recently added, newest photos, name or your own order (**Rearrange** to set it).
- **Tidy up**: bursts that can be stacked (all at once if you like), videos over 100 MB and screenshots.

Nothing moves just because you clicked and slid a little: a photo can only be dragged once it is selected, and albums only while rearranging.

### Uploading, also through a tunnel

Photos and videos go up from the browser **in small resumable pieces** (4 MB to start, growing or shrinking with the connection, never close to Cloudflare's 100 MB request limit). A 2 GB video works through a Quick Tunnel; if the connection drops, the upload carries on from where the server has it, also after a page reload (pick the same file again). Photos already uploaded are skipped (by name, size and date, and again by content). Thumbnails are made by the phone and uploaded with the file, so a Raspberry Pi does no image work.

### What it does

Timeline with a scrubber; full-screen viewer with swipe, zoom, video, **live and motion photos**; favorites and **archive** (per person); a **trash** (30 days, `VOID_PHOTOS_TRASH_DAYS`); **albums** the family can add to; **stacks** for burst shots; a **Tidy up** page; editing of date and place, and **rotate and crop** (the original file is never changed; thumbnails carry the edit); search by file name, camera, month or year ("march 2025") and date range; **places** grouped from each photo's GPS (names are looked up on OpenStreetMap only when you press the button); download of originals or a **zip** of a selection; a **slideshow**; **share links** for an album or a photo (`/p/<token>`, no account needed, optional password and expiry, downloads can be switched off); a **locked folder** behind a PIN; **import** of folders already on the server (kept in place, or copied in); a bell notification to the family when someone adds photos (`VOID_PHOTOS_NOTIFY_DELAY` seconds of quiet first); storage use per person for admins. Everyone except the Super User can keep up to **40 GB** in Photos (`VOID_PHOTOS_USER_GB`, `0` for no limit); the trash counts until it is emptied.

### Limits worth knowing

- A web page cannot watch the camera folder, so there is **no automatic background backup**: choose photos and upload them. (A native app would be needed for that.)
- A web page cannot delete files from the phone either. The upload list shows what has been backed up, so it can be deleted by hand.
- The **locked folder** is a privacy screen (a PIN stands between the folder and someone using your signed-in phone), not encryption; its files stay in your photo folder on the server.
- A family photo can be changed or deleted by the person who added it and by admins. Photos indexed in place are never moved, changed or deleted by Void OS.
- Selecting by dragging, right-click and dragging onto albums need a mouse; on a phone use press-and-hold and the bar at the bottom.
- Video thumbnails need the browser to decode the video; HEIC pictures show as a placeholder in browsers that cannot decode them unless the optional `Pillow` package makes thumbnails on the server.

## 📝 Notes

A notes app inside Void OS (open it from the sidebar, or go to `/notes`). It can be switched off in Access Control > Features (*Writing and notes*).

- **Vaults.** A vault is a folder anywhere in your Files that holds your notes as plain `.md` files, so they open in any other app too; Void OS keeps no second copy.
  Make one (a new folder somewhere you choose, with the file picker) or open an existing folder. Vaults are private to the account that made them,
  and everything in one goes through the same access rules as the Files page, plus a check that nothing leaves the vault folder (no `..`, no link or junction that leads out).
- **One note on its own.** *Open in Notes* on a `.md` file that is in none of your vaults asks: **Open just this note**, or open its
  folder as a vault. A note on its own can be read and changed, and nothing else: nothing beside it is listed or searched, no
  history or settings folder is made next to it, and it is renamed or deleted in Files. Whoever may open a file in Files may
  open it this way, so a Super User can open another account's note.
- **Three views.** *Live Preview* (formatting appears as you type; the Markdown marks come back where the cursor is), *Source mode* and the *Reading view*. Notes save by themselves; if a note
  was changed somewhere else you choose which version to keep, and earlier versions are kept (at most one every 5 minutes) under *Version history*.
- **Markdown.** Headings, bold, italic, `==highlight==`, `~~strikethrough~~`, task lists, tables, code blocks with highlighting, footnotes, `$maths$` (KaTeX), Mermaid diagrams, callouts
  (`> [!tip] Title`, foldable with `+`/`-`), `%%comments%%`, properties (YAML) at the top of a note, and Discord-style spoilers: `||hidden||`, click to reveal.
- **Linking.** `[[Wikilinks]]` (to a note, a `#heading` or a `#^block`, with aliases) complete as you type; `![[embeds]]` show a note, a section, a picture, audio, video or a canvas;
  renaming or moving a note updates the links to it. Backlinks (with unlinked mentions), outgoing links, `#tags` (nested), an outline and a graph view (global or local to a note).
- **Finding things.** Quick switcher (Ctrl+O), command palette (Ctrl+P), search across the vault (`path:` `file:` `tag:` `line:` `-word` `"phrase"` `/regex/`), bookmarks.
- **Pictures and files** pasted or dropped into a note are saved in the vault wherever the setting says: the vault folder, a fixed folder, next to the note, or in a subfolder next to it.
- **Drawings.** *Create new drawing* makes an `.excalidraw.md` file in the vault, the format of the Excalidraw plugin of Markdown note apps, so the same drawing
  opens there too. Opening one takes over the whole window with the full Draw app (its way back returns to Notes), and it is saved back into that file.
  `![[name.excalidraw]]` shows its picture inside a note (`|400` sets the width); *Open as Markdown* shows the file's text. Plain `.excalidraw` files open the same way.
- **Canvases.** A `.canvas` file that points to a Draw board (made by earlier versions) still opens, and `![[name.canvas]]` shows the board inside a note.
- **Daily notes**, hotkeys you can change, tabs and splits, and a layout that is remembered per vault.
- **Community themes and snippets work.** The interface is built on standard CSS variable and class names, and Void's look is only their default values. Install a theme from the community
  list (Settings > Appearance > Browse: only the theme's `theme.css` and `manifest.json` are downloaded, from the theme's own GitHub repository), add a `theme.css` of your own, or switch on CSS snippets.
  They live in the vault's `.void-notes/themes` and `.void-notes/snippets` folders. Themes can restyle everything but can't send anything out (the page's policy allows
  pictures from the vault and the browser only).

- **Locked notes.** A note's menu has **Lock note…**: it asks for a password (typed twice, at least 8 characters) and the note is encrypted in its file. Opening it shows a card that asks for the password; once entered the note edits and saves like any other, and **Lock now** (in the note's menu), 10 minutes without a key press or click, or 3 minutes in a hidden tab lock it again. **Change lock password…** and **Remove lock…** (the note becomes plain text) are in the same menu. The password is **never stored and can't be recovered**: forget it and the note is gone. Only the owner of a vault can lock or unlock; someone it is shared with can open and edit a locked note if they know the password.
  - **What stays visible:** the file name, where it is, its size and when it changed, and anything attached to it (pictures and files are separate and not locked). **What is hidden:** the text, so also its links, tags, headings, tasks, dates and reminders, the search (a locked note matches by name only), and its earlier versions (deleted when it is locked).
  - A locked note can't be copied (Make a copy) or turned into a drawing. To lock a note, open its folder as a vault: one opened on its own can't be locked. Six wrong passwords in ten minutes for one note pause further tries on it for a few minutes, counted for the file itself: another spelling of its name, another route or another account that can reach it all share the count.

### Calendar

A calendar over the notes of a vault (the calendar button under the command palette, or Alt+C). Nothing is kept anywhere else: what it shows is written in the notes.

- **Items.** A note with a date at its top is an item: `date: 2026-12-05 14:00`, with `end`, `repeat: every 2 weeks on mon, wed until 2027-03-01`, `remind: [1d, 30m]`, `done`,
  `nag: 10m` (remind again until done), `for: name` (remind up to five other accounts, where messaging them is allowed, from a
  vault in your own folders; each person can turn reminders from others off in the calendar's settings), `color` and `tz`. Dated task lines
  (`- [ ] pay rent 📅 2026-12-05 ⏰ 09:00`, or `@due(...)`) and `@remind(2026-12-07 10:00)` marks in any note show up too.
- **Views.** Month, week, hours, list and a habits board, saved per vault with their own filters, colour rules and sorting. Drag to move, drag an edge to make longer, select several.
  *Quick add* takes words (`call mum tomorrow 6pm every sunday remind 1h before`). `?` in the calendar lists the keys.
- **Reminders** are sent by the server, so they arrive with every page closed: in the bell and as a notice on the dashboard (Open, Snooze, Done), and on the phone app, which also sets
  its own alarms so they ring when the server can't be reached. All-day time, quiet hours and morning and evening summaries are in the calendar's settings. The Super User can have their
  own reminders sent to the server's ntfy topic too.
- **In other notes.** A ` ```calendar ` code block shows a month or a list inside a note.
- **Other calendars.** Import an `.ics` file, follow another calendar's address (read-only, fetched hourly, public addresses only), or give a vault a private `.ics` address of its own for
  another calendar app. Anyone who has that address can read the vault's calendar; remove it to end that.
- **Phone app.** Notifications with Snooze and Done, an *Up next* home screen widget, and *Make a reminder* when text is shared to the app. The dashboard has an *Up next* list.

## 🤖 Human check on sign-in

Optional and **off** until the Super User switches it on (**Settings → Security → Human check on sign-in**). Pressing **Sign In** then shrinks the sign-in card down to Cloudflare's *Verify you are human* box (Turnstile), which grows back once passed, so bots can't try passwords from thousands of addresses.

1. Enter the public names your server is reached by, then press **Create it for me** (it uses the Cloudflare account connected under *App addresses*; the token needs **Account → Turnstile → Edit**), or paste the keys of a widget you made yourself.
2. Switch it on from one of those public addresses: you pass the box once, which proves the keys and the address work. Changing keys or addresses switches it off until you pass it again.

It also guards the **PIN pages of websites and app tiles**: there the box is shown at the listed addresses (to anyone who
uses them, at home included), and a PIN isn't looked at until it has passed.

On the sign-in page only visitors from the internet are asked. At home or over Tailscale there is no box, so a problem with Cloudflare can't keep you out; if it ever does, delete `settings/human_check.json` and the check is off. Visitors' browsers contact Cloudflare. It covers password sign-in on the web page; passkeys don't need it, and network drive (WebDAV) sign-ins are not covered (they keep their own limits).

If the box can't finish, the card says so and why, with Cloudflare's error number: it loads blank for a moment (the card shows *Loading* or *Still checking*), gets one fresh try, then gives up and brings the form back with the message. **Esc** or **Back** leaves at any time. A number starting **1102** means the widget doesn't cover the address you used; **4000**/**1101** a wrong site key; **600** that Cloudflare couldn't clear that browser or network (try another).

## 📱 On a phone

The dashboard is laid out as one column: apps, what is up next, the server, then the quote. The clock and date are left to the phone's own status bar. Swipe in from the left edge of the screen to open the sidebar, and swipe left to close it (the menu button works as before). If your phone uses the left edge for *Back*, start the swipe a little way in.

Folders are drawn by Void OS, so they look the same on a phone and a computer (the folder emoji differs between systems). The six number boxes of
two-factor sign-in have the same rounded corners on both.

The small dot in the bottom right corner of the dashboard shows another quote. Quotes come in random order, and this browser sees every one of its list before any comes round again. The dot is not there when you have chosen to keep one particular quote.

## ↕️ Sidebar order

Press **Settings → Appearance → Rearrange** (or right-click a sidebar entry), drag the entries where you want them, then press **Done**. Outside that mode nothing can be dragged, so a click is always a click. Alt with the up or down arrow moves a focused entry at any time. Each account keeps its own order; **Settings → Appearance → Reset order** brings the usual one back.

## 🔐 Void Pass

A password manager inside Void OS, with a private vault for each account. Open it from the **Void Pass** button in the sidebar (or `/pass`).

- **What it holds:** logins (username, password, websites, a 2FA secret, notes), secure notes and cards, with tags, favourites and a trash. Search, a password and passphrase generator, and live 2FA codes (the usual 6-digit codes that change every 30 seconds) are built in.
- **Your passwords are encrypted in your browser** before they are sent. The server keeps only scrambled data: it can't read a title, a note or a password, and neither can whoever runs it. Copying a password clears the clipboard after 30 seconds.
- **Signing in to Void OS does not open the vault.** It opens only with its own **vault password**, a **passkey made for Void Pass** (different from the one you sign in with) or your **recovery key**. The vault locks again after 5 minutes of no use by default (Settings > Locking), when the tab is hidden for a few minutes, or with the Lock button.
- **A forgotten vault password** can be replaced with the recovery key shown once when the vault is made. Lose the password and the recovery key and nothing can open it: there is no reset. (If both are gone, you can delete the vault and start again: on the locked screen choose *Forgot the password?*, then *No recovery key either?*. It asks for your Void OS sign-in password and erases every item for good.)
- **Security check:** weak, reused and old passwords and logins without 2FA are listed. *Check for breaches* compares your passwords with Have I Been Pwned; only the first 5 characters of each password's hash leave this server, never a password.
- **Exporting:** the **Export** button (bottom of the sidebar) saves a CSV that other password managers and browsers can read (your vault password is asked first; it is plain text, so delete it after use; cards are not included), or the encrypted backup.
- **On phones (Android app):** Void Pass is in the sidebar and as a launcher shortcut. Copied secrets are marked sensitive and cleared by the app itself, even in the background, and the screen can't be captured while Void Pass is open. Exports are saved to Downloads (on Android 9 and older, to the app's own folder, `Android/data/app.vessel/files/Download`). Passkeys don't work inside the app: unlock with the password. It needs HTTPS, like any browser.
- **Moving passwords:** import a CSV from Chrome, Firefox, Edge, Safari, Bitwarden, 1Password, LastPass, Dashlane or Proton Pass (logins and notes; cards in an import are skipped), or export to CSV (plain text: delete it after use).
- **To another Void OS:** *Download an encrypted backup* in Settings, then on the other server open Void Pass and choose *Restore from a backup file*. The same password and recovery key open it there. Passkeys don't travel (they belong to the address they were made for): add them again. A backup can also be added to a vault you already have, from Settings > Import a Void Pass backup.
- **Passkeys for Void Pass** need a browser and authenticator that support the WebAuthn "PRF" extension (recent Chrome, Edge or Safari; Windows Hello, a security key or a phone). Settings > Add a passkey.
- **Not included yet:** filling in passwords on other websites (a browser extension) and on phones, sharing items with other people, and storing the passkeys of other websites.

With the list or an item in focus, **C** copies the password (or card number) and **U** the username.

## 🌐 Websites

Publish a folder from Files as a public website, on its own `name.<you>.workers.dev` address or, on a server with a public
IP, on a name of your own domain (see *On your own domain* below). For **Admins and the Super User only** (a guest
has no Websites page and the API refuses them); it can be switched off in Access Control > Features. It needs your Cloudflare account connected once
for Workers (Settings > App addresses), the same as every other fixed address.

1. **Websites > + New website**, choose the folder that holds the site (its start page and what it uses) with the file picker, and pick a name. The **start page** is `index.html` unless you choose another: any `.html` file in the folder (`home.html`, `main.htm` ...); the folder's own pages are offered in the list, and when there is no `index.html` and only one page, that one is picked for you.
2. Void OS makes a small Worker for it and serves the folder's files to that Worker. The page shows the address, a **Preview** (signed in, sandboxed),
   and lets you pause, change the folder or start page, or delete the site (your files are never touched).

Which folder: a folder of your own **My Files** (not My Files itself), a folder on a connected drive, and, for the Super User, any other folder of the
files area. **Shared is refused for Admins** (every account can change files there, so anyone could change what the site shows). It is checked again on
**every visit** against the owner's current account: a folder that moved out of scope, or an owner who lost the rank, stops being served at once.

**On your own domain** (Super User, your own websites, a server with a static public IPv4). Tick **Use my own domain**
in *New website* (no workers.dev address is made then), or press **Your domain** on a
site and type a name: `blog.example.com`, or `example.com` itself. Void OS answers visitors itself, through Cloudflare,
with no tunnel and no workers.dev. It makes a proxied A record, Cloudflare's origin certificate, and the rules that send
the name to port 8443; for the main domain or `www` it can make the other one redirect. Open port **8443** in your server
provider's firewall. The Cloudflare token needs **DNS**, **SSL and Certificates**, **Origin Rules** and **Config Rules**
(Edit), and **Single Redirect** for the `www` box. **Remove** (or deleting the site) takes all of it away again.

The folder must be one only you can write: Shared, other accounts' folders and **Received** (where upload links put files)
are refused, because a page on your domain can leave cookies for the whole domain. Cloudflare may keep a public site's pictures and styles for five minutes after you
change them. The **Panic** button closes port 8443, websites included.

What keeps it safe:

- **Nothing outside the folder is reachable.** Each step of a path is looked at without following links; a symbolic link or a junction inside the folder is never
  followed; `..`, backslashes, hidden names (`.git`, `.env`, anything starting with a dot except `.well-known`), Windows device names (`CON`, `NUL` ...), keys, databases and
  backups (`*.pem`, `*.key`, `*.sqlite`, `*.bak` ...) answer "not found". On Linux and macOS the file is then opened relative to the folder with `O_NOFOLLOW`
  and the system is asked where the open file really is, so a link swapped in while a request is running changes nothing.
- **The Worker is the only door.** It can only ask for `/site/<id>/...` (so no path a visitor types reaches the dashboard, its API or any other folder), allows
  only GET and HEAD (and the PIN form), strips cookies both ways (except the PIN pass), and proves itself with a secret key; Void OS serves a site to nobody else, so the files are never on the dashboard's
  own address, where a script could act with a signed-in person's cookies. A site's own scripts can only ever reach that site's own folder.
- **Website auth (optional).** Switch on *Website auth* when you make or edit a site and give it a PIN of 4 to 6 digits. Anyone opening the address then sees a PIN page until they type it, in the same boxes (with the same spinning ring, shake and check) as the two-factor code of the sign-in, in the same light and dark look as the rest of Void OS; it opens by itself when the last digit is typed. It is modelled on two-factor sign-in: a short code, a few tries (5 wrong ones from one address), then a wait that grows (1, 5, 30, 60 minutes), and an address that is waiting is refused even with the right PIN. If many addresses guess at once, new PIN entries for that site pause for ten minutes. The PIN is kept only as a salted hash (never readable again); a right one gives the visitor a signed pass, kept by the site's Worker as a cookie for that address only (HttpOnly, Secure), for 1 hour, 1 day, 7 days or 30 days as you choose. Setting a new PIN or removing it ends every pass at once. The list says how many visitors are waiting after wrong tries, and **Reset the wait** (in the list, and in the Edit window) lets them try again at once, which also clears the count of wrong tries and any pause for the whole site. Pictures, scripts and every other file are held back too, and are not cached by shared caches. The owner's preview needs no PIN. Wrong guesses are in the Activity log, and the Super User and Admins get a bell notice (and the usual channels, switchable under *Notify me for*) when an address is locked out. The Worker takes only its own cookie, and the one small PIN form, through to Void OS; nothing else a visitor sends.
- **The owner's preview is sandboxed** (`allow-scripts` without `allow-same-origin`): its scripts run as a page with no origin.
- **Overload.** Per address, the Worker's Cloudflare Rate Limiting binding allows 120 requests per 10 seconds (if the account lacks the binding, the site still
  goes up and Void OS limits at its end). Void OS also caps requests per address and per site, bytes per site per hour (4 GB) and per address, streams at the same time
  (never more than a quarter of the server's threads, so the dashboard stays usable), the size of one file (256 MB), and pauses a site for ten minutes, telling its
  owner, when it gets more than 6000 requests a minute. All of it is in memory and bounded. Tunable with `VOID_SITE_IP_RATE`, `VOID_SITE_RATE`, `VOID_SITE_GB_HOUR`,
  `VOID_SITE_IP_MB_10MIN`, `VOID_SITE_TRIP`, `VOID_SITE_MAX_FILE_MB`.
- Cloudflare's Cache API does nothing on `workers.dev`, so sites are not cached at Cloudflare's edge: every visit reaches this machine (the limits above are what protect it).

Clean URLs work (`/about` opens `about.html` or `about/index.html`), a folder without a trailing slash is redirected, `404.html` in the folder is the site's own "not found"
page, and *single-page app* mode opens the start page for addresses that aren't files.

## 📂 The file picker

Void OS has one "open file" window, built after the Windows one: back / forward / up / refresh, an address bar (each `>` lists that folder's sub-folders, click the empty part to
type a path), search, New folder / Rename / Delete (to the Recycle Bin), Details / List / Large icons, a preview pane, a right-click menu, resizable columns, rubber-band
selection, a file name box with suggestions and a file type filter, and the usual keys (arrows, Shift/Ctrl, Enter, Backspace, Alt+Left/Right/Up, F2, F5, Delete,
Ctrl+L, Ctrl+E, Ctrl+Shift+N, Alt+P). It only shows what the server's own listing gives the signed-in account. **Draw** uses it: *Boards > From Void files...* opens boards,
zips of boards, PowerPoint and PDF files from anywhere in your Files. The Websites page uses it to choose a folder. Code: `static/ui/void-picker.js` and `.css`, one function,
`VoidPicker.open({mode: 'file' | 'files' | 'folder', filters, start, ...})`.

## ✏️ Draw

A whiteboard for sketches and diagrams, built on the open-source [Excalidraw](https://github.com/excalidraw/excalidraw) editor (MIT licence,
built from its development source at one pinned commit, which has newer tools than the npm package: lasso, bucket fill, draw to shape; a newer commit is brought in by hand, tested, and shipped as a normal Void OS update). Open **Draw** in the sidebar,
or go to `/draw`; it needs a signed-in account and can be switched off in Access Control > Features.

- **Boards.** Everyone has their own boards. Each is a plain `.excalidraw` file in the **Drawings** folder of your own Files folder, so it
  counts against your space, shows up in Files, can be copied or backed up, and opens in any Excalidraw. Make, rename and delete boards from
  the **Boards** panel (a deleted board goes to the Recycle Bin and can be restored from there).
- **Drawing files anywhere.** Right-click an `.excalidraw.md` or `.excalidraw` file in Files and choose **Open in Draw** (or open it from Notes): you draw on that
  very file. A drawing note keeps the text you wrote above the drawing, its settings and its links; its words are listed in the note, so search finds them;
  pictures you add are saved as files where the vault keeps attachments; and saving without a change leaves the file exactly as it was. Equations, embedded notes
  and PDF pages that the plugin shows are kept untouched and appear as labelled boxes. Graphs, 3D objects and PDF or PowerPoint pages are switched off in these
  files, because the plugin couldn't show them. If the file changes somewhere else while it is open, the newer version is loaded, and anything drawn meanwhile
  is kept beside it as a *conflicted copy*. Such a file is renamed, moved, deleted and shared in Files, not from Draw.
- **Saving.** Automatic, a moment after you stop drawing, and when you leave the page. The corner says *Saved*, *Saving…* or *Not saved*. If a
  save can't go through (your space is full, the connection dropped) the page keeps your work in the browser and tries again. If the same board
  was changed from another tab or phone, the two versions are merged instead of one overwriting the other.
- **Download and restore.** *Download* on a board gives its `.excalidraw` file; *Download all (zip)* gives every board. *Import* takes
  `.excalidraw` files, or that zip, and brings every board back with its name (up to 500 boards per zip, 64 MB each). Export to PNG or SVG is in
  the menu.
- **More shapes.** The **Shapes** button opens a panel with about 70 ready-made shapes in five groups: *Basic* (triangles, pentagon, hexagon, octagon, stars with
  4, 5, 6 or 8 points, a burst, cross, parallelogram, trapezoid, heart, cloud, cylinder, speech bubble, callout, brackets, curly brace, ring, pill), *Arrows* (block
  arrows in four directions, double arrow, chevron, pentagon and notched arrows), *Flowchart* (process, decision, start/end, data, document, predefined process,
  database, connectors and the rest of the standard set), *UML* (actor, class, interface, package, note, component, node, state, lifeline, use case, table) and
  *Screens* (browser window, phone, button, text field, sticky note). **Make** builds a regular polygon with 3 to 24 sides or a star with 3 to 24 points and the
  sharpness you choose. Tap a shape to put it in the middle of the screen, or drag it to where you want it (on a computer). A shape takes the colours, fill, line,
  roughness and edge style currently chosen in the toolbar, shapes that can hold a text get one (switch that off in the panel), several-part shapes arrive grouped, and
  placing a shape is one undoable step that everyone drawing with you sees. Every shape is made of ordinary Excalidraw elements (closed lines, rectangles, ellipses,
  diamonds, text), so you can edit its points, resize, restyle, ungroup and export it like anything else, and a drawing with them opens in official Excalidraw too.
  View-only people don't get the panel.
- **Drawing together.** Share a board with other people of this server from the **Share** button on it (people are found by name; each is an
  *editor* or a *viewer*). It shows up for them under **Shared with me** and they get a notification. Everybody who has a board open sees the
  others draw as it happens: their pointers (with their name and colour), their laser, what they have selected, and a **Follow** option (press
  a person's picture; on a phone the pictures are in the menu) that moves your view with theirs: place, zoom, and in a presentation the slide, also while they present on the whole screen. While you follow, a frame in their colour and
  *Following (name)* with a **Stop** button are shown; Esc, their picture again, or simply moving the view or drawing something yourself end it too. Viewers can look and point but not change anything. Only the owner can share, rename or delete a board, and what
  is drawn counts against the owner's space. While people are connected the server keeps the board and writes it back to its file a couple
  of seconds after every change; if a connection drops (a tunnel restarting, a phone losing signal) the page reconnects by itself, keeps what you
  drew meanwhile and merges it with what the others did. A heartbeat every 20 seconds keeps the tunnel from closing a quiet connection.
- **Link for anyone.** In the Share box of a board, *Link for anyone* makes an address that people **without an account** can open (it needs the
  Share links feature to be on). Each link says whether visitors can **edit** or only **look**, can have a 6-digit **PIN**, and an **expiry**; the
  Share Links page lists it too (as a *drawing board*) where you can also set a password, switch it off for a while, change what it allows, or
  revoke it. A visitor picks the name the others see, and from then on draws live exactly like everyone else, with the same limits. A link reaches
  only that one board: there is no list of boards, no account and no other part of Void OS behind it. Revoking, switching off, expiry, a changed
  PIN or password, or deleting the board closes the visitors' connections within a couple of seconds (at once when you do it from Share Links).
  Up to 20 links per board, 8 visitors per link and 4 per visitor address. A link works from outside your home only if you copy it while you are
  using Void OS through its public address (Settings > Remote access); copied from the address inside your network it only works there.
- **Undo and redo.** Each person's Ctrl+Z / Ctrl+Y (and the phone's buttons) only reverse their own actions, for every kind of change (drawing,
  moving, resizing, styling, grouping, duplicating, deleting, order), and the result reaches everyone else like any other edit. Other people's
  changes never end up on your undo list. Undo history starts empty when you open a board.
- **Touch and pen.** Fingers, a mouse and a stylus all draw (with pressure); two fingers pan and zoom; the toolbar turns into the phone layout on small
  screens, with the Saved and Boards buttons in the bottom bar. In the Android app it is the same page. There the phone's **Back** button first closes whatever
  is open (a menu, options, a window, a side panel, the presentation) and leaves Draw only when nothing is. Tapping beside open options closes them without leaving a dot.
- **Slides stay in view.** With a presentation open, the colour and pen options are a slim column (on a phone a small row) that opens what you tap, and the slide is placed beside it, so no bar lies over the slide. An ordinary board keeps the full panel. On a phone held sideways the slide bar moves to the top and *All slides* takes the place of the strip. New graphs and 3D objects are made to fit the slide they land on.
- **Your own shortcuts.** *Keyboard shortcuts…* in the menu lets you choose another key for each tool (Select, Rectangle, Pen, Eraser, Draw to shape and so on). They are saved to your account, so they follow you to every device. The **Share** button in the top bar opens sharing for the board you are on.
- **Precise eraser.** *Precise eraser* in the tool bar's three-dots list (or **W**, or a double-click on the Eraser tool) rubs out only the part of a pen stroke the circle passes over (the ink it touches, no more); what is left on each side stays as its own stroke, drawn on the very line it was cut from with the thickness it had, so nothing moves or thins, and one rub is one step for Undo. Its size is set in the panel at the bottom (slider, − / +, four ready sizes, or **[** and **]**) and is remembered.
- **Your own tool bar.** *Customise the tool bar…* in the menu shows the bar as a row of icons: drag a tool to put it where you want it, drag it down into the tray (or press its ✕) to take it out, and tap or drag one from the tray to bring it back. The real bar changes as you go; **Cancel** puts it back. The tools of the three-dots menu (insert image, frame, web embed, draw to shape, laser pointer, bucket fill, lasso, precise eraser, Mermaid) can be placed on the bar too, and the keyboard works as well (arrow keys move the focused tool, Delete removes it). It is saved to your account. Inside Void OS, Draw hides the sidebar and the top bar so the whiteboard has the whole window; *Back to Void OS* is in Draw's menu.
- **Zen mode.** *Zen mode* in the menu (or **Z**) hides everything except the drawing, the tool bar and Undo / Redo; two small buttons at the top right fold away the colour and stroke box and leave zen mode. It is remembered in this browser.
- **PowerPoint and PDF.** **Drop a `.pptx` on an open canvas or on the Boards panel** (or use *Open a PowerPoint or PDF as a presentation…* in the menu, or *Import…* in Boards) and it opens as a new presentation. Dropped on a
  presentation that is open, it adds its slides there. **Click animations come along**: what appears on a click in PowerPoint appears on a click here too, also bullet points that come one by one. *Export as PowerPoint…* works on every presentation: slides that came
  from a .pptx go back as the original slides, still editable, with your drawing on top; slides made in Draw go out as pictures. What you set to appear on click is a real "Appear" animation in the file. The old `.ppt` format is refused with a message that says to save it as .pptx.
  Slides look exactly like PowerPoint's when LibreOffice and PyMuPDF are installed on the server (`sudo apt install libreoffice-impress`, `pip install PyMuPDF`); without them a simpler drawing of each slide's text, pictures and plain shapes is used and the page says so.
  Only entrance effects are read, and each shows as a plain "appear": fades, movement, exits and slide transitions are not played. A presentation is sent in pieces of 4 MB (three at a time, each tried again if it fails), so a file larger than a tunnel's 100 MB request limit still arrives;
  up to 600 MB (`VOID_DRAW_PPTX_MAX_MB`). One presentation is turned into pictures at a time (LibreOffice runs at low priority), a slide picture is kept under about 400 KB (less in a long deck, so that all of it fits on one board with about a third of the room left for writing), a presentation or PDF can have up to 300 slides, and the original .pptx is kept hidden next to the boards (`Drawings/.void-decks`).
- **Dropping files on a presentation.** A **PDF or PowerPoint** file adds its pages as slides of their own after the one you are on, and every page keeps its shape (upright pages stay upright). A **picture or a 3D object** goes on the slide you drop it on, made to fit it. Dropped on a slide in the **strip**, a file becomes slides after that slide, pictures too; a 3D object goes onto that slide. While **presenting**, click a 3D object to turn it live; Esc or a click beside it ends that, and how you turned it is not kept.
- **A PDF dropped on an open canvas.** Drag a `.pdf` onto the board and Draw asks: **Make slides** opens a new presentation with a slide for every page, **Put on this board** keeps you where you are. On the board it becomes **one picture on the board that shows one page at a time**: select it and a small bar under it turns the pages (previous / next, Page Up / Page Down) and downloads the original file again. The eraser takes what you drew on it, never the page (delete it by selecting it). A page frame pasted onto another board brings its file along when you turn a page or download it, as long as you can open the board it came from. What you draw on the board stays where it is. Opening a file from **Boards** is different: it makes a presentation of its own.
- **Your pen settings follow you.** Stroke and background colours, fill, stroke width and style, roughness, opacity, font, size, alignment, edges, arrow type and arrowheads, the sticky-note colours and the options of the **Shapes** panel are kept in your account (not the browser), so every board in every browser starts with them. (Guests don't keep settings.)
- **Keep the tool.** The padlock on the tool bar (or **Q**) keeps a tool selected after each shape; it starts on, and switching it off stays off, also after a reload.
- **A box next to what is selected.** Select anything and a small box appears beside it with **Duplicate**, **Copy**, **Cut**, **Paste** and **Delete**. They run the editor's own actions (each is one undo step). The box stays away while you draw, drag, resize or type, while a menu or dialog is open, and for people who can only look. Paste uses the browser's clipboard, which may ask for permission the first time.
- **Two tools in one place.** Pressing a tool that is already selected switches it to its partner: the Lasso goes back to the box selection (and a press on a selected Select goes to the lasso), and the Eraser goes to the precise eraser and back. The tools of the three dots menu that are not on your bar are listed in that menu, and while one of them is selected it takes the place of the dots, as in the standard editor. **Draw to shape** now also shows the Edges (sharp / rounded) control, which its shapes follow.
- **The three dots stay on the right**, and a tool that is on your bar is not drawn a second time inside them.
- **Menus stay on screen.** The right-click menu is kept inside the window and scrolls when it is taller than it.
- **3D objects.** Like the 3D models in PowerPoint: **3D object** in the three dots menu (or *Insert a 3D object…* in the main menu) adds a cube, sphere, cylinder, cone, pyramid or ring, or your own
  `.glb`, `.gltf`, `.stl` or `.obj` file (also by dropping it on the board). **Double-click** the object (or select it and press Enter, or the cube button beside it) to turn it: drag to rotate, scroll or pinch to
  zoom, pick the angled, front, side or top view, and a colour for the solids and `.stl` / `.obj` models; **Done** keeps the view, Esc cancels. On the board the object is an ordinary picture, so you can move,
  resize and draw over it (the eraser takes the ink, not the object; delete it by selecting it), each change is one undo step, it travels in live drawing and board links, and PNG, PDF and PowerPoint exports include it. The model files stay on this server, in a hidden folder
  beside your boards (`Drawings/.void-3d`), and count towards your storage. A downloaded `.excalidraw` file carries the picture only, not the model. A `.gltf` that needs other files next to it is refused (save
  it as one `.glb`); a deleted board's models stay in that folder, so that a board brought back from the Recycle Bin can still be turned. Animations in a model are not played. The 3D library (three.js) is part
  of Void OS and loads only when a 3D object is added or turned; adding and turning need a browser with WebGL 2.
- **Big boards.** Drawing, moving around and syncing stay usable with thousands of things on a board, by keeping the work small:
  *pen strokes* are kept exactly as you drew them (nothing is trimmed or smoothed when you lift the pen), and **Make this board lighter…** in the menu
  stores every stroke already on a board with fewer points (it can change their shape a little; not undoable: download first if you want the original). *Other people's changes* are put on your canvas in groups, with a
  wait that grows with the size of the board, so a person drawing quickly cannot keep your screen busy; a long stroke you are still drawing is sent a few
  times a second, and finished at once when you lift the pen. *The server* keeps each element's text ready, so writing a board with 10 000 elements after a
  small change takes about a tenth of a second instead of one and a half, waits longer between writes the longer a write takes, and leaves out
  erased things more than a day old when a board is opened. *Snapping to other shapes* is on by default (Alt+S switches it off, and Void OS
  remembers that), except on boards of 2 500 or more things, where finding what to snap to costs time at every move.
- **Two modes: Open canvas and Presentation.** When you make a board (Boards panel > New) you choose **Open canvas** (the endless board above) or **Presentation**: slides, 16:9 or 4:3, shown one at a time, with the same pen, eraser, lasso, shapes and text.
  The slide on screen is held in place: zoom in to write small, but you can't lose it. The strip along the bottom shows the slides: press one to show it, drag to reorder, copy, delete, or add one. Page Up / Page Down, the arrow keys, the wheel and a sideways swipe change slides.
  **Present** (or **F5**) shows the slide on the whole screen: right arrow, Space, Enter, Page Down (so clickers work), a click or a swipe go on; left arrow, Backspace, Page Up, a right-click or a click on the left side go back; Home, End, **B** for a black screen, Esc to leave. People with a view-only link can present too.
  **Appear on click**: select something, press the button, and it stays hidden while presenting until its click; the numbers on the slide show the order, and a group moves as one. Older notebooks and PowerPoint boards turn into presentations when they are opened, with everything drawn on them.
  Slides are locked paper (an SVG of the template: blank, lined,
  grid, dotted, Cornell, checklist or music staves, on white, cream, yellow, blue or **dark** paper) inside a frame that cuts what is drawn at
  the page's edge; a mark dragged wholly off a page springs back to where it was, and one made only in the grey between two pages is not kept (a short message says so). The bar at the bottom shows *page / pages* with next, previous, **add a page**,
  **pen only** (a finger then moves the page instead of drawing; a pen turns it on by itself) and **all pages** (pictures of every page: tap to go,
  drag to reorder, copy, delete). **More** has *Paper and template* (template, paper colour and page size, for this page or every page, whenever you like; a page made smaller hides what is past its edge, and making it big again shows it), *Add pages from a PDF or pictures* (each PDF page or picture
  becomes a page to write on; a PDF, a PowerPoint file or a picture dropped on a presentation does the same), **Insert space** (press where the space should open and drag down, as in
  Samsung Notes; drag up to take space away), a **Ruler** (move it, turn it with the round handle, centimetres follow the zoom; a pen stroke started beside its
  edge comes out straight), *Clear this page*, *Delete this page* and *Export as PDF*, which asks whether each page goes onto an **A4 sheet** (fitted, upright or on its side) or is exported **as the page is**, and whether the pages are **light** (to print) or **dark** (as on a dark screen; the thumbnails in *All pages* follow the theme of the screen too). The Dark paper is stored as a PNG picture, because the editor turns every SVG picture in its dark theme. A notebook is an ordinary board
  file (its pages are marked in the scene; the papers' lines are at least 2.3:1 against the paper and the dots 3.2:1, in both themes), so it can be shared, opened by link, downloaded and imported like any board. Page Up and Page Down turn the page. **Pen buttons** (menu, *Pen buttons…*, kept on the device): the pen's side button, held before it touches, and its eraser end can each use another tool while the pen is down (erase, move the canvas, select, lasso, laser pointer, nothing, or the usual right-click menu); the dialog also has a pad that shows what the browser reports for the pen. Pens that report the side button as a click in the air (Samsung's S Pen) are handled too. The same dialog has **Ignore palms on the touch screen** (off until chosen): a touch as wide as a palm, a touch while a pen is at the screen, and a touch that lands well after a finger that is already drawing are dropped; two fingers landing together still pinch and move. **Bucket fill** works on any figure made of pen strokes, shapes, lines and arrows in any mix, also when the strokes do not quite meet (gaps up to about 48 px are closed, trying the smallest first), and in a notebook the fill always lies above the page's paper. **Readable ink:** in Void OS's dark theme the editor's own colour presets read well on every paper (3.7:1 or more). In the light theme the pen and the colour presets follow the paper on screen: light ink and a light set on the Dark paper, a set with a darker orange and green on the light papers; a set you pinned yourself is left alone, and *Match the pen and colour presets to the paper* in the paper dialog switches this off.
- **Nothing leaves the server.** The drawing page loads no script, font, image or frame from any other site (its security policy allows none), and
  the build refuses to publish if a CDN address is left in it.

Limits (environment variables, see `scripts/.env.example`): `VOID_DRAW_MAX_MB` (64, one board), `VOID_DRAW_MAX_BOARDS` (500 per person),
`VOID_DRAW_LIVE_MAX` (12 people drawing live at once on the whole server; each live connection holds one server thread, so raise it together
with `VOID_THREADS` and only on a machine that can take it; the 13th person can still draw and save, only the live view is missing),
`VOID_DRAW_MODEL_MAX_MB` (25, one 3D model file), `VOID_DRAW_MODELS_BOARD_MB` (200, all the models put on one board together).
Saving from the Android app: files the page builds itself (PNG or SVG export, a saved `.excalidraw`) go to the Downloads folder (app 1.0.13 and later).

## 💬 Chat

Everyone with an account can message everyone else: a direct chat with one person, or a group of three or more. Open **Chat**
in the sidebar, tap the pencil, and pick someone. It looks and works like Telegram: your chats on the left (one screen at a time
on a phone), bubbles with tails, ticks that turn blue when the other person has read it, "typing…", unread counts on the
sidebar button, and new messages that arrive by themselves without a refresh.

- **Who can message whom.** By default everyone can message everyone. The Super User can limit it in **Access Control**: the
  **Chat…** button on a person's row sets their rule to *Everyone*, *Only some people* (a ticked list) or *Nobody*. Two people can
  message each other only when **both** of their rules allow it, so a person who has chosen *Nobody* can't be written to either. The
  Super User is never limited and can always be reached. A person can't start a chat, add someone to a group or send in a direct
  chat with someone they may not message; chats that already exist stay readable but can't be written in. The people list in Chat
  only shows the people you may message, and every change is in the audit log.
- **Profile pictures.** Everyone can set one in **Settings > Account > Profile**; it shows in Chat and in the user list. The file you
  send is never kept: it is opened as a picture, cut to a square, shrunk to 256 pixels and saved again as a brand-new small WebP, so
  no hidden data (GPS position, camera, appended code) survives, and anything that is not really a JPEG, PNG, WebP or GIF (an SVG,
  an HTML file renamed .png, a decompression bomb) is refused. Pictures are only shown to signed-in people, never publicly; you
  can remove yours, an admin can remove anyone's, and deleting an account deletes its picture.
- **Voice calls** (direct chats). Sound goes straight between the two devices. While you talk, the card at the top has **Mute**, **Noise filter**, **Silence**
  (stop hearing them), **Chat**, a slider for their volume, **Speaker** on an Android phone (app 1.0.31), and on a computer with more than one, a choice of
  microphone and speaker. The arrow folds it down to mute and hang up. "Weak network" under the name means sound is being lost on the way.
- **If your voice drops out or words are clipped,** turn **Noise filter** off. It is off on phones by default, because a phone's filter takes a quiet or
  distant voice for noise; turn it on in a loud place. It is on by default on computers. The choice is remembered on that device.
- **On an Android phone** (app 1.0.31 or newer) a call keeps the screen on, and goes on if you lock the phone or open another app; a "Call in progress"
  notice shows while it does. With an older app, or in a phone's browser, leaving the page or letting the screen lock can cut your microphone.
- **A long call costs the server nothing:** after the few messages that set it up, nothing goes through it (or through a Cloudflare Tunnel) until you hang up.
  It uses about 650 KB a minute each way on each device. Two networks that can't reach each other directly need a relay (TURN); through one, that data is the
  relay's to carry. Cloudflare's relay is free to 1,000 GB a month, then billed, which is over ten thousand hours of calls.
- **Messages.** Text with the same light formatting as notifications (`**bold**`, `*italic*`, `` `code` ``, lists, quotes,
  links, `:emoji:` codes) and `||spoilers||`, which show the same dissolving noise Sessions uses to hide IP addresses until
  you tap them (previews and notifications never show spoiler text). Reply to a message, react with an emoji, edit your own
  (it says "edited"), or delete it for everyone. **Right-click** a message (or **long-press** it on a phone) for the menu.
- **Pictures, videos and files.** Pick them from your device, paste or drop them, or attach a file from your Void OS files.
  A file that comes from your device is saved in **your own Files folder, under `chats`** (it stays yours; deleting the
  message does not delete the file). A file you pick from Void OS is only referenced, never copied. Either way, only the people
  in that chat can open it through the chat. Pictures open in a viewer you can pinch, drag and swipe. Files waiting to be sent sit in their own **attachment tray**
  above the message box (icon, name, size, upload progress, remove button); in a sent message the attachments are a block of
  their own with a line between them and the text. Dragging a file over the chat shows a **Drop files to send** overlay.
  If the sender has since moved or deleted a file from their `chats` folder, it shows as **No longer available** instead of a
  failed download.
- **Groups.** Anyone in a group can rename it and add people; its owner (or the Super User) can remove people and delete it
  for everyone; anyone can leave. People added later do not see what was said before.
- **Deleting.** *Delete chat* removes it for you only (it comes back, empty, if someone writes again); *Clear history* empties
  it for you; the Super User or a group's owner can *Delete for everyone*.
- **Notifications.** A message nobody has read within about 3 seconds (`VOID_CHAT_NOTIFY_S`; long enough to batch a burst
  and to skip someone who has the chat open) becomes a bell notification (and a phone notification in the Android app) with an
  **Open chat** button. Every new message alerts again. The unread count also shows as a red number on the chat icon when the
  sidebar is narrow. Mute a chat from its menu.
- **Who can read what.** Each person sees only the chats they are in. **The Super User can read every chat on this server**
  (a second tab, *Everyone*, lists them; they open read-only, and opening someone else's chat is recorded in the activity log).
  The Super User can also delete any message. Nobody else, including other admins, can. Tell the people on your server.
- **Limits.** 20 messages per 10 seconds per person, 4,000 characters per message, up to 10 attachments per message.

### The Discord bot's sidebar entry

While the Discord bot is switched on (**Settings → Discord bot**), the sidebar has a **Discord bot** entry that opens the bot's panel. The dot on it is green when the bot is connected, yellow while it is
starting or has lost its connection, and red when it has stopped with a problem. Switch the bot off, or turn the feature off in Access Control, and the entry goes.

### Talking to your assistant over Discord

Turn on **Talk to your assistant here** (**Settings > Discord bot**, under Features). The Super User can then send the bot a **voice message** or write to it
in a **direct message**. It answers in writing, and a voice message is also answered aloud with a sound file.

- **From another Discord account:** in a direct message to the bot, type **/signin**. A form asks for a password or a code; what you type there is not posted
  in the chat. It stays signed in for 2 hours, or until you send **sign out**. Void OS notifies you of each sign-in.
- **The password** is one you set under **Sign in from another account**, at least 10 characters. It is for this form alone: Discord receives it, so it can't be
  your Void OS password or Super User Key, and setting it asks for your Void OS password. The form doesn't hide the letters as you type.
- **Wrong tries:** 5 from one account in an hour, or 10 from everybody in a day, block the password and the authenticator. If strangers used them up, press
  **Clear wrong tries** in the same place.
- **Or a code:** press **Make a code** there (10 minutes, works once), or use the 6 digits from your authenticator app. A code can also be sent as a plain message.
- **See who is in, and put them out:** the same place lists every Discord account that can reach your assistant, signed in or linked, each with its own button.
  On Discord, **/sessions** shows the list and signs accounts out; an account that only signed in can't unlink a linked one.
- **The bot must be able to get a message from that account:** share a server with it, or add the bot's app to the account.
- Anyone who gets into a signed-in account can tell your assistant what to do, and Discord can read what is said. It is off until you turn it on.
- A voice message of up to about half a minute. No live voice calls through Discord.
- [Commands without an AI key](#commands-without-an-ai-key) work here too, with or without an assistant (a voice message needs one, or the no-key voice setup).

## 🔔 Notifications

### The bell

The bell opens as a thin rod out of the button that grows into the panel (about 0.3 s), and closes the same way backwards; with reduced motion on it just appears.
On a computer it grows up and out from the sidebar, on a phone down from the top bar. The three buttons at its top mark everything read, clear all, and open the
notification settings. Changes while it is open are animated: removed items slide out, the rest move up, the panel
shrinks or grows smoothly and new items drop in.

### Who gets what

Everyone gets their own transfers (slow successes and every failure), app
installs and updates, and anything done *to*
their account (password reset, permission or rank change, a session signed out).
Admins also get security events (failed sign-ins, blocked cross-site requests,
Panic, Super User transfer, backup restore, a cleared log), low disk space, and
failing notification channels. Repeated security events collapse to one item per
10 minutes.

**Super User only.** *Server started* and *cloud sync failing / recovered* go to the Super User alone, not to every admin
or to whoever owns the sync (the text says whose sync it is).

**Server started.** Every time Void OS starts (after a power cut, a reboot, an update or a restart from the
dashboard) the Super User gets a "Server started" notice on every channel they turned on, including ntfy, saying how long
the machine itself has been running. A few minutes means the machine just booted, e.g. power came back; a long time
means only Void OS was restarted. It can be switched off like any other event. A server without power can't send
anything, so this arrives when it is back, not while it is out.

### Calls from Void OS

Void OS can ring you like a phone call: the phone app rings with your phone's own ringtone, and open browser tabs with the Void OS one. Slide the handle right to answer or left to
decline, or tap either end. A browser tab plays the sound only once you have clicked somewhere on the page.

- **Who can ring you.** Your own reminders from Notes, your assistant (it needs the permission to notify), and **Test a call**. Nobody else: a reminder
  someone else set for you never rings, and neither does a note someone else can write (shared from Notes with the right to edit, or in a vault under
  **Shared**): you get the notification without the ring.
- **Which reminders.** **Settings > Account > Notifications > Calls from Void OS**: *Those with #call in them* (the default: write `#call` in the task or
  event), *Every reminder of mine*, or *Never*. Quiet hours hold a reminder back, so nothing rings then. A reminder that arrives late because the server
  was off doesn't ring. One that repeats until done rings again each time.
- **It asks first.** With the default, *Those with #call in them*, a reminder you set by voice or in the Void AI panel is followed by **Call me** or
  **Just notify** (buttons, or say it). Nothing is asked if you already said ("…and call me", "…just notify"), or if the setting is *Every reminder of
  mine* or *Never*. The question waits 5 minutes; saying anything else drops it and the reminder only notifies. An assistant with an AI key is told to ask too.
- **Choosing who rings in a test.** Beside **Test a call** pick **All my devices**, the browsers, one phone or one PC. The line under it says when a device
  may not ring. Two devices with the same name (a phone signed in twice) also say when each was last used.
- **A PC rings too** (Windows app 1.2.8 or newer, with **Void OS notifications** on): a window stays on top, rings with *Event Horizon* and has **Answer**
  and **Decline**. **Answer** opens the call in the browser, where you answer it; the window itself can't, so that nothing but your own click ever opens a
  microphone. It does this for chat calls as well. It doesn't take the keyboard, so a key you were typing can't answer by accident. An older app only shows a notification.
- **In the bell**, a call's entry is there only while it rings, with **Answer**. A missed call leaves its own entry.
- **The phone rings like it does for any call** (app 1.0.30 or newer): with the ringtone you have chosen on the phone, on the **ringtone volume**, whatever your notification and media volume are. In
  vibrate mode it only vibrates; in silent mode and in Do Not Disturb it stays quiet. On Android 14 and newer, allow the app to show calls full screen
  (its **Phone** page asks), or a locked phone shows only a small notification.
- **Your own ringtone in browsers.** Browsers ring with *Event Horizon*, the Void OS ringtone. Under **Calls from Void OS**, *Choose a file* (or drop one on the row) puts your own MP3,
  WAV, OGG or M4A, up to 5 MB, in its place for your account only; *Use Event Horizon* removes it. The phone app is not affected: it uses the phone's ringtone.
- **On a locked phone** you see a call screen and nothing else of Void OS. Answering reads the reason aloud and offers **Say again**, **Snooze 10 min**,
  **Done** and **Hang up**. To talk with your assistant, or to answer a chat call, press **Unlock to talk** or answer and unlock the phone. The reason for
  the call shows on the locked screen and is spoken when you answer, so anyone holding the phone can read and hear it.
- **Phone not ringing?** Update the Android app to 1.0.30 or newer and open it once. Versions 1.0.14 to 1.0.28 never registered for Google push.
- **On screen** the call shows the Void OS black hole, and its disc breaks up like a bad signal while something is being said.
- **Answering.** It says why it called. For the Super User with an assistant that has a voice, you then just talk: it listens, answers aloud and listens
  again. Say **done** or **snooze** for the reminder, **bye** to hang up; it hangs up by itself after a minute and a half of quiet. Without an assistant the
  screen reads the reason out with the device's own voice and has **Say again**, **Snooze 10 min**, **Done** and **Hang up**. Spoken aloud, the name is
  given to the voice as "Void Oh Ess", as voices read "OS" as a word; what is written stays "Void OS".
- **A phone rings at once only with Instant delivery on** (the Android app's **Phone** page), or with Google push set up. Without either, the phone looks
  about every 15 minutes, by which time the call has given up. It needs app 1.0.28 or newer to ring as a call.
- **While the app is open on its own Phone page a chat call isn't shown** (that page doesn't load the call screen). A call from Void OS rings there too.
- It rings for 45 seconds. A missed call that wasn't a reminder leaves a notice (a reminder keeps its own). One call at a time, at most 12 an hour.

### Email, Discord, Telegram and ntfy

**Settings → Notifications**: turn on any channel and choose which events send (the channels and the event switches fill the
width of the page, side by side when there is room).
Admins can see the settings; the **Super User** changes them and sends test
messages.

- **ntfy** sends free push notifications to your phone. Install the ntfy app (Android or iPhone), subscribe
  to a topic, and enter the same topic under Settings → Notifications → ntfy. On the public server
  `ntfy.sh` anyone who knows a topic can read it, so press **Generate** for a long random one and keep it private;
  your own ntfy server works too (enter its address), with an optional access token for a protected topic. Urgent
  alerts (🚨 and ⚠️ titles) are sent with high priority. The topic and token are stored encrypted; the token is never
  sent back to the browser and only the Super User sees the topic.
- Each channel shows its **last delivery result** and, if it failed, why in plain
  words (*"Gmail needs an app password"*, *"this Discord webhook was deleted"*,
  *"send the bot a message first"*, *"465 = SSL, 587 = STARTTLS"*).
- A failed send is retried once after 30 seconds; a channel that keeps failing is
  reported in the bell and the Error Log.
- The same event about the same thing from the same IP within 10 minutes is
  counted ("+N similar") instead of sent again.
- The SMTP password, Discord webhook and Telegram bot token are stored encrypted
  and are never sent back to the browser.

Storage problems are among the events that can be sent: *storage drive not present* and *is back*
(see [If the storage drive goes missing](#files)), *a USB drive couldn't be mounted* and *a USB drive
repair failed*. Like the others they are on by default once a channel is on, and each can be switched off.

**Disk space** alerts fire when a drive crosses `VOID_DISK_WARN_PERCENT` (90%) and
`VOID_DISK_CRITICAL_PERCENT` (95%), and again when it recovers.

---

## ⚙️ Configuration

Settings live in **`.env`** next to `voidos.py`. A new `.env` is short: the secret
key, port, name, HTTPS flag and the two update switches. **`scripts/.env.example`
lists every other setting with its default and an explanation** — to use one, add
its line to `.env` without the leading `#`. Restart Void OS after editing.

Format: a comment may follow a value only after a space
(`VOID_PORT=7777   # like this`). Write Windows paths unquoted
(`C:\Users\You\voidos-files`), in single quotes, or with forward slashes — **not
in double quotes**, where `\n` in a path becomes a line break. Keep `.env` private;
it holds your secret key (it's in `.gitignore`).

**The secret key** (`VOID_SECRET_KEY`) signs sign-in cookies and is also the key
that encrypts saved cloud logins, network-share passwords and notification
passwords. It's created for you. If you change it, everyone is signed out and
cloud accounts, network shares and notification channels have to be set up again.

How `.env` is created and changed: the installer (or Void OS itself on first
start) creates it; the setup wizard, *Access Control → Super User Key* and
re-running the installer with `--port` / `--file-root` change it; updates never
touch it. Settings changed inside the app (notifications, theme, default
interface) live in their own data files, not `.env`. Every writer uses one shared
editor that keeps your inline comments and switches a commented-out line on in
place rather than duplicating it.

| Setting | Default | What it does |
|---|---|---|
| `VOID_SECRET_KEY` | — | Signs sign-ins and encrypts saved secrets |
| `VOID_PORT` | `7777` | Web port |
| `VOID_BIND` | every address | Which address the web port listens on; `127.0.0.1` = this computer only |
| `VOID_HTTPS_PORT` | `8443` | HTTPS port for your own address on a public server |
| `VOID_WP_CONFIG` | `/etc/voidos/wordpress.json` | Where the WordPress setup command wrote its settings |
| `VOID_NAME` | `Void OS` | Name in the title and top bar |
| `VOID_FILE_ROOT` | `~/voidos-files` | Root of the Files tab (an older install without it keeps your home folder) |
| `VOID_APP_DATA_DIR` | `<FILE_ROOT>/app-data` | Where App Store apps keep data |
| `VOID_GUEST_QUOTA_MB` | `0` | Guest personal-folder cap (0 = unlimited) |
| `VOID_MAX_UPLOAD_MB` | `500` | Largest single request |
| `VOID_UPLOAD_CHUNK_MB` | `8` | Piece size for large uploads |
| `VOID_SESSION_HOURS` | `24` | How long a sign-in lasts |
| `VOID_COOKIE_SECURE` | `false` | `true` when served over HTTPS |
| `VOID_TRUST_PROXY_HEADERS` | `false` | Behind a reverse proxy |
| `VOID_ALLOWED_ORIGINS` | — | Other sites allowed to call the API |
| `VOID_GEOLOCATE` | `on` | `off` stops visitor-IP country lookups |
| `VOID_CLOUDFLARE_TUNNEL` | `false` | Built-in Quick Tunnel |
| `VOID_ROOT_GRACE_S` | `45` | Seconds the storage drive may be missing before the admins are notified |
| `VOID_CHAT_NOTIFY_S` | `3` | Seconds before an unread chat message becomes a notification |
| `VOID_TERMINAL_ENABLED` | `true` | In-browser terminal |
| `VOID_WEBDAV_ENABLED` | `true` | WebDAV network drive |
| `VOID_UI_MODE_DEFAULT` | `classic` | Default interface |
| `VOID_UPDATES` | `on` | `off` disables updates entirely |
| `VOID_UPDATE_CHECK` | `true` | Daily automatic update check |
| `VOID_TMP_DIR` | `<Files folder>/.voidput-tmp` | Bulky temporary files (uploads, zips, thumbnails). Setting it puts everything, including Void OS's own working state, there |

Everything else (rate limits, Cloudflare Worker settings, share-link and
intercom limits…) is in `scripts/.env.example`.

## 🔄 Updates

**Settings → Updates** (Super User) shows the current version, *Check now*, and *Install* when something newer exists. Void OS also
checks once a day and tells the Super User in the bell. **Nothing installs without the Super User pressing Install.** Your
settings, accounts, files and app data are never touched by an update. **Repair**, on the same page, puts back program files that
were damaged or changed. To switch updates off, set `VOID_UPDATES=off` in `.env`.

From the command line:

```bash
curl -fsSL https://raw.githubusercontent.com/Ishaan1313/voidos-releases/main/update.py | ~/voidos/.venv/bin/python -
```
```powershell
irm https://raw.githubusercontent.com/Ishaan1313/voidos-releases/main/update.py | & "$env:USERPROFILE\voidos\.venv\Scripts\python.exe" -
```

---

## 🗄️ Backup and restore

**Settings → Backup & restore** (Super User) exports one file with accounts, app
tiles, sessions, share links and installed-app records, and restores from one
(validated before anything is replaced; the old files are snapshotted first). It
does **not** include your files, app data, `.env`, or saved secrets, so back those
up separately: your files folder, `.env`, and the data files (`users.json`,
`cloud_tokens.json`, `notify_settings.json`, `external_storage.json`, …). Files
that Void OS sets aside next to them (`*.pre-import-*`, `*.unreadable-*`) hold
password hashes or encrypted logins and are ignored by git.

---

## 🛠️ Troubleshooting

**Error messages** say what went wrong and what to do — *"There isn't enough free
space on the drive"*, *"That file is open in another program"*, *"That port is
already in use by another container"*. Internal details aren't shown to users.
Unexpected errors show a short **reference code** with a copy button; an admin
pastes it into **Access Control → Error Log** to see the route, user, time and
actual error (the Super User also sees the full trace). The log records server
errors, failed background jobs, failed notifications and crashes inside the
browser, keeps the last 500, and survives restarts. When a page can't load a list
(users, sessions, shares, installed apps…) it shows the server's reason instead of
looking empty.

| Problem | Look at |
|---|---|
| Installer failed | `install.log` in the Void OS folder |
| An error with a reference code | Access Control → Error Log, search the code |
| Won't start (Linux service) | `voidos logs 100` (tidy output; `voidos logs --raw 100` for the plain journal) |
| Won't start (Windows) | Start menu → Void OS → **Start Void OS** shows its window |
| A feature says something is missing | the message names the package or tool to install |
| Who did what, when | Access Control → Activity Log |
| Tunnel not working | Settings → Remote access (status, link check, cloudflared output) |
| A cloud sync keeps failing | the bell notification and the line under the pair in Settings name the reason; the Activity Log keeps what the service reported; `rm -f ~/.cache/rclone/bisync/*.lck` clears a stuck lock by hand |

Common issues:

- **"Port … is already in use"** — change `VOID_PORT` in `.env`.
- **Docker errors / App Store unavailable** — Linux: add your user to the `docker`
  group and sign in again; Windows: start Docker Desktop.
- **Dropbox / Google Drive: "redirect_uri must start with https"** — set
  `VOID_TRUST_PROXY_HEADERS=true` behind a proxy.
- **"Cross-site request blocked"** — a page on another site or subdomain called
  Void OS; add it to `VOID_ALLOWED_ORIGINS` if it's yours.
- **Tunnel says connected but the link doesn't open** — wait a minute (new links
  take a moment), then try from another device; check Settings for the link-check
  result.
- **Uploads slow on Windows** — make sure the Defender exclusion for `tmp\` is in
  place (re-run the installer).
- **Everyone signed out, and cloud accounts need reconnecting** — the secret key
  in `.env` changed.
- **The server's console window** prints a short summary (address, files folder,
  terminal, Docker, server) and then plain, indented log lines: the same on every
  OS and in systemd, Docker or a redirected log. There is nothing to press.

---

## 🖥️ Platform notes

**Raspberry Pi.** Use `bash "scripts/install.sh"`. On 64-bit Raspberry Pi OS
everything installs from prebuilt packages; on 32-bit some packages compile during
install. Raspberry Pi OS 11 ships Python 3.9, so the installer fetches a private
Python 3.12. It pre-selects the Bluetooth intercom on a Pi.

**Windows.** Void OS runs natively on Windows 10/11 — use `scripts\install.cmd`.
It uses Flask's threaded server (Gunicorn is Linux/macOS only), which is fine for a
household. The Restart button relaunches Void OS itself; if a service wrapper (NSSM,
Task Scheduler) already restarts it, set `VOID_RESTART_MODE=exit` so two copies
don't compete for the port. Helper programs (cloudflared, the gate, rclone, shells)
close with Void OS. File names follow Windows rules; uploads are renamed to fit
(`a:b.txt` → `a_b.txt`), and renames and new folders are refused with the reason.

**macOS.** `bash "scripts/install.sh"` uses Homebrew for Python and optional
tools and starts Void OS at login with launchd. Install Docker Desktop yourself for
the App Store. USB/SMB/NFS mounting and the Bluetooth intercom are Linux/Windows
features.

**Copying over plain http.** Browsers give pages their clipboard only over https and on `localhost`, so a server opened
by its address on your own network had Copy buttons that did nothing. `static/ui/copy.js`, loaded first on the app, Notes,
Draw and Photos pages, supplies `navigator.clipboard.writeText` there (it does nothing where the browser has its own).
Reading the clipboard and copying pictures still need https, and so does Void Pass as a whole.

**Performance.** On Linux and macOS Void OS runs under **Gunicorn** with one worker
and `VOID_THREADS` (32) threads, sized for a household or small group. Open tabs,
terminals, slow downloads and gated tunnels each hold a thread while open, which is
why they're capped. On Windows the server
isn't limited to a fixed number of threads, but the same caps apply. **Don't raise the worker count:** tunnels, lockouts, transfers and
uploads in progress live in the one process's memory, and a second worker would
get its own disconnected copy. If many people keep terminals open all day, raise
the thread count instead.

**Not built:** a multi-language interface (English only) and a separate
command-line management tool (the Terminal and SSH cover that).

---

## 🔐 Security

Permissions are enforced on the server, and two-factor sign-in is available for every account. Terminal access and Docker are as
powerful as the server's own user, so give them only to people you trust. Use **HTTPS** for anything beyond your own network
(a Cloudflare Tunnel or your own proxy).

---

## License

Copyright (c) 2026, Ishaan Patil | corruptedarc. All rights reserved. You may view, run, download and use Void OS as-is for personal, educational or non-commercial purposes; you may not modify it or distribute modified versions, and every copy must keep the copyright and permission notice. The full terms are in [`LICENSE`](./LICENSE).

## Credits

- Speech to text on an Assistant node: one of NVIDIA's Parakeet models, CC BY 4.0: TDT 0.6B v3 (https://huggingface.co/nvidia/parakeet-tdt-0.6b-v3) or TDT 0.6B v2 (https://huggingface.co/nvidia/parakeet-tdt-0.6b-v2), in the ONNX conversions by istupakov, or TDT-CTC 110M (https://huggingface.co/nvidia/parakeet-tdt_ctc-110m), in the ONNX export by OpenVoiceOS; run with onnx-asr (MIT). It is downloaded by the node, not shipped with Void OS.
- Spoken replies on an Assistant node: Kokoro 82M by hexgrad, Apache 2.0, its ONNX file and voices from kokoro-onnx (MIT), which uses phonemizer and espeak-ng (both GPL 3.0). All are downloaded by the node, not shipped with Void OS.
- Emoji pictures in Chat: Twemoji, copyright Twitter, Inc and other contributors, CC-BY 4.0 (https://github.com/jdecked/twemoji). Licence text is in `static/chat/emoji/LICENSE.txt`.
