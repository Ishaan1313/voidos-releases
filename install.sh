#!/usr/bin/env bash
# ══════════════════════════════════════════════════════════════════════
#  Void OS installer — Linux (Debian/Ubuntu/Raspberry Pi OS, Fedora/RHEL,
#  Arch, openSUSE, Alpine) and macOS.        Windows: use install.ps1
#
#  ONE FILE does everything: downloads Void OS, installs it and sets it up.
#
#    curl -fsSL https://raw.githubusercontent.com/Ishaan1313/voidos-releases/main/install.sh | bash
#    curl -fsSL .../install.sh | bash -s -- --yes --port 8080     options after "--"
#
#  Or from a downloaded copy of the repository:
#    bash "scripts/install.sh"           interactive
#    bash "scripts/install.sh" --yes     accept all defaults (unattended)
#    bash "scripts/install.sh" --help    every option
#
#  It can set the machine up as a normal server (Standalone), as the Nexus of a
#  Hive Network, or as a node that only works for a Nexus (--role node).
#
#  Run from the web it first downloads the newest release (the main branch when
#  there is none yet) into ~/voidos (VOIDOS_DIR=/opt/voidos picks another folder).
#  Safe to re-run: it updates the Python packages, keeps your .env and data,
#  and refreshes the service. On Linux it needs administrator rights (it
#  installs packages and a system service): it re-runs itself with sudo, or
#  start it that way:  sudo bash "scripts/install.sh". Void OS itself still runs as the
#  account that started the installer, not as root.
# ══════════════════════════════════════════════════════════════════════
set -Eeuo pipefail

# ── step 0: get Void OS onto this machine (only when run from the web) ──
# Piped from curl there is no file next to this script, so download first, then run the downloaded
# copy of this same file. Started from inside a Void OS folder this does nothing.
_SELF="${BASH_SOURCE[0]:-}"
_HERE=""
[[ -n $_SELF && -f $_SELF ]] && _HERE="$(cd "$(dirname "$_SELF")" && pwd)"
if [[ -z $_HERE || ! -f "$_HERE/../voidos.py" ]]; then
  _REPO="Ishaan1313/voidos-releases"      # public: it holds the releases and these installers (the source can be private)
  _die() { printf '\n  ✗ %s\n\n' "$*" >&2; exit 1; }
  command -v tar >/dev/null 2>&1 || _die "tar is needed to unpack Void OS. Install it with your package manager and run this again."
  if   command -v curl >/dev/null 2>&1; then _fetch() { curl -fsSL "$1"; };  _fetch_to() { curl -fsSL -o "$2" "$1"; }
  elif command -v wget >/dev/null 2>&1; then _fetch() { wget -qO- "$1"; };   _fetch_to() { wget -qO "$2" "$1"; }
  else _die "curl (or wget) is needed to download Void OS. Install it and run this again."; fi
  # Started with sudo: install for the person who typed it, not for root.
  _OWNER=""
  if [[ ${EUID:-$(id -u)} == 0 && -n ${SUDO_USER:-} && $SUDO_USER != root ]]; then
    _OWNER="$SUDO_USER"
    _H="$(getent passwd "$_OWNER" 2>/dev/null | cut -d: -f6 || true)"; _H="${_H:-/home/$_OWNER}"
  else
    _H="$HOME"
  fi
  _DIR="${VOIDOS_DIR:-$_H/voidos}"
  _TAG="$(_fetch "https://api.github.com/repos/$_REPO/releases/latest" 2>/dev/null \
          | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n1 || true)"
  [[ -n $_TAG && $_TAG =~ ^[A-Za-z0-9._-]+$ ]] || _die "Couldn't find the latest Void OS release (is github.com reachable?)."
  _URL="https://github.com/$_REPO/releases/download/$_TAG/voidos-${_TAG#v}-py312.tar.gz"; _WHAT="release $_TAG"   # built for Python 3.12 (the installer sets that up by itself)
  printf '\n  Downloading Void OS (%s)…\n' "$_WHAT"
  _TMP="$(mktemp -d)"; trap 'rm -rf "$_TMP"' EXIT
  _fetch_to "$_URL" "$_TMP/voidos.tar.gz" || _die "Couldn't download $_URL. Check your internet connection."
  mkdir -p "$_DIR"
  if [[ -f "$_DIR/voidos.py" ]]; then printf '  Updating the existing install in %s (your .env and data are kept)…\n' "$_DIR"
  else printf '  Installing into %s …\n' "$_DIR"; fi
  tar -xzf "$_TMP/voidos.tar.gz" -C "$_DIR" --strip-components=1 || _die "The download couldn't be unpacked."
  [[ -f "$_DIR/scripts/install.sh" && -f "$_DIR/voidos.py" ]] || _die "The download doesn't look like Void OS (scripts/install.sh is missing)."
  [[ -n $_OWNER ]] && chown -R "$_OWNER" "$_DIR" 2>/dev/null || true
  trap - EXIT; rm -rf "$_TMP"
  # Piped from curl, stdin is this script: hand the keyboard back for the installer's questions.
  if [[ ! -t 0 ]] && ( : </dev/tty ) 2>/dev/null; then exec bash "$_DIR/scripts/install.sh" "$@" </dev/tty; fi
  [[ -t 0 ]] || set -- --yes "$@"      # no terminal to ask on (unattended): take the defaults
  exec bash "$_DIR/scripts/install.sh" "$@"
fi

SETUP_DIR="$_HERE"                                               # <app>/scripts
VOIDOS_DIR="$(cd "$SETUP_DIR/.." && pwd)"                        # <app>
LOG="$VOIDOS_DIR/install.log"
VENV="$VOIDOS_DIR/.venv"
TOOLS="$VOIDOS_DIR/.tools"
HELPER="$SETUP_DIR/helper.py"
SERVICE=voidos
PY_WANT="3.12"            # version fetched when the system has nothing new enough
MIN_PY_TEXT="3.10"

# ── administrator rights (Linux) ──────────────────────────────────────
# The installer installs system packages and a system service, so on Linux it must run as root.
# Started as a normal user, it re-runs itself through sudo (which asks for the password once).
ORIG_ARGS=("$@")
SELF="${BASH_SOURCE[0]:-$0}"
if [[ "$(uname -s)" == Linux && $EUID != 0 ]]; then
  case " ${ORIG_ARGS[*]-} " in
    *" -h "*|*" --help "*) ;;                      # help needs nothing
    *)
      if command -v sudo >/dev/null 2>&1; then
        printf '\n  Void OS needs administrator rights to install packages and its service.\n'
        printf '  Running again with sudo (it asks for your password once)...\n\n'
        exec sudo -E bash "$SELF" ${ORIG_ARGS[@]+"${ORIG_ARGS[@]}"}
      fi
      printf '\n  This installer needs administrator rights, and sudo isn'"'"'t installed.\n'
      printf '  Run it as root instead:   su -c '"'"'bash "%s"'"'"'\n\n' "$SELF"
      exit 1 ;;
  esac
fi

# ── options ───────────────────────────────────────────────────────────
ASSUME_YES=0; NO_SERVICE=0; NO_START=0; UNINSTALL=0; PRIVATE_PY=0
OPT_PORT=""; OPT_ROOT=""; WITH=""; WITHOUT=""; ROLE=""; OPT_JOIN=""; OPT_TSKEY="${VOIDOS_TAILSCALE_KEY:-}"; STANDBY=0
usage() {
  cat <<EOF
Void OS installer

  bash "scripts/install.sh" [options]

  -y, --yes              Don't ask questions; use defaults (or the options below)
      --role ROLE        standalone (default), nexus (other devices can join it) or
                         node (only works for a Nexus; installs just the node program)
      --join CODE        With --role node: the join code from the Nexus's Nodes page
      --tailscale-key K  With --role node, --role nexus or --standby: install Tailscale here and join your
                         Tailscale network with this auth key, so a Nexus at home and its nodes elsewhere
                         reach each other with no port forwarding (or set VOIDOS_TAILSCALE_KEY, which
                         keeps the key out of the process list)
      --standby          This server stands by for a Nexus: open the Hive port,
                         so devices can reach it when it takes over
      --port N           Web port (default 7777)
      --file-root DIR    Folder shown in the Files tab (default ~/voidos-files)
      --with LIST        Also install these features (comma-separated)
      --without LIST     Skip these features
      --private-python   Use a private Python $PY_WANT in .tools/ even if the
                         system has a suitable one (fully isolated install)
      --no-service       Don't set up start-on-boot
      --no-start         Don't start Void OS at the end
      --uninstall        Remove the service, the 'voidos' command and the Python
                         environment (keeps .env, your files and all Void OS data)
  -h, --help             This help

  Everything Void OS can use is installed by default, so nothing is missing later:
  Features: docker   (App Store & Containers)        default: on
            storage  (USB drives, SMB/NFS shares)     default: on
            tunnel   (cloudflared + Node for Cloudflare remote access;
                      installing it does not switch the tunnel on)
                                                      default: on
            sync     (rclone continuous cloud sync)   default: on
            intercom (Bluetooth + PipeWire audio)     default: on
            office   (LibreOffice: PowerPoint/Word/Excel previews
                      with their real layout)           default: on
            media    (FFmpeg: video conversion, Discord bot voice)
                                                      default: on
            mount    (let Void OS mount network shares without a
                      password — adds a sudo rule)    default: off

  After installing, control it with:  voidos start | stop | restart | status | logs
EOF
}
while [[ $# -gt 0 ]]; do
  case "$1" in
    -y|--yes) ASSUME_YES=1 ;;
    --role) ROLE="${2:?--role needs standalone, nexus or node}"; shift ;;
    --join) OPT_JOIN="${2:?--join needs the code from the Nexus}"; shift ;;
    --tailscale-key) OPT_TSKEY="${2:?--tailscale-key needs an auth key from your Tailscale admin page}"; shift ;;
    --standby) STANDBY=1 ;;
    --port) OPT_PORT="${2:?--port needs a number}"; shift ;;
    --file-root) OPT_ROOT="${2:?--file-root needs a folder}"; shift ;;
    --with) WITH="${2:?--with needs a list}"; shift ;;
    --without) WITHOUT="${2:?--without needs a list}"; shift ;;
    --no-service) NO_SERVICE=1 ;;
    --private-python) PRIVATE_PY=1 ;;
    --no-start) NO_START=1 ;;
    --uninstall) UNINSTALL=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1 (see --help)"; exit 2 ;;
  esac
  shift
done
case "$ROLE" in ""|standalone|nexus|node) ;; *) echo "--role must be standalone, nexus or node"; exit 2 ;; esac
[[ -n $OPT_JOIN && -z $ROLE ]] && ROLE=node
NODE_DIR=/opt/voidos-node; NODE_SERVICE=voidos-node; NODE_USER=voidnode

# ── look ──────────────────────────────────────────────────────────────
UTF8=0; [[ "${LC_ALL:-${LC_CTYPE:-${LANG:-}}}" =~ [Uu][Tt][Ff]-?8 ]] && UTF8=1
if [[ -t 1 && -z "${NO_COLOR:-}" && "${TERM:-}" != "dumb" ]]; then
  TTY=1
  B=$'\e[1m'; D=$'\e[2m'; R=$'\e[0m'
  P=$'\e[38;5;141m'; P2=$'\e[38;5;99m'; G=$'\e[38;5;114m'; Y=$'\e[38;5;221m'; RD=$'\e[38;5;203m'; C=$'\e[38;5;117m'
else
  TTY=0; B=""; D=""; R=""; P=""; P2=""; G=""; Y=""; RD=""; C=""
fi
if [[ $UTF8 == 1 ]]; then OK="✓"; NO="✗"; WARN="!"; DOT="•"; else OK="ok"; NO="x"; WARN="!"; DOT="*"; fi
COLS=$( (tput cols 2>/dev/null || echo 72) | tail -1 ); (( COLS > 78 )) && COLS=78

banner() {
  printf '\n'
  if [[ $UTF8 == 1 ]]; then
    local shades=(93 99 105 141 147 183) i=0 line
    while IFS= read -r line; do
      if [[ $TTY == 1 ]]; then printf '  \e[38;5;%sm%s\e[0m\n' "${shades[i]}" "$line"; else printf '  %s\n' "$line"; fi
      i=$((i+1))
    done <<'ART'
██╗   ██╗ ██████╗ ██╗██████╗      ██████╗ ███████╗
██║   ██║██╔═══██╗██║██╔══██╗    ██╔═══██╗██╔════╝
██║   ██║██║   ██║██║██║  ██║    ██║   ██║███████╗
╚██╗ ██╔╝██║   ██║██║██║  ██║    ██║   ██║╚════██║
 ╚████╔╝ ╚██████╔╝██║██████╔╝    ╚██████╔╝███████║
  ╚═══╝   ╚═════╝ ╚═╝╚═════╝      ╚═════╝ ╚══════╝
ART
  else
    printf '  %s\n' "${P}${B}V O I D   O S${R}"
  fi
  printf '  %s\n\n' "${D}Self-hosted home server  ${DOT}  installer${R}"
}
STEP=0; STEPS=7
step()  { STEP=$((STEP+1)); printf '\n%s\n' "${P}${B}[$STEP/$STEPS]${R} ${B}$*${R}"; echo "=== [$STEP/$STEPS] $*" >>"$LOG"; }
ok()    { printf '  %s %s\n' "${G}${OK}${R}" "$*"; echo "  ok: $*" >>"$LOG"; }
info()  { printf '  %s %s\n' "${D}${DOT}${R}" "$*"; echo "  info: $*" >>"$LOG"; }
warn()  { printf '  %s %s\n' "${Y}${WARN}${R}" "$*"; echo "  WARN: $*" >>"$LOG"; WARNINGS+=("$*"); }
fail()  { printf '\n  %s %s\n' "${RD}${NO}${R}" "${B}$*${R}" >&2; echo "  FAIL: $*" >>"$LOG"; exit 1; }
WARNINGS=()

# Runs a command with a spinner; output goes to install.log, and the last
# lines are shown only if it fails.
run() {
  local msg=$1; shift
  printf '\n$ %s\n' "$*" >>"$LOG"
  local rc=0
  if [[ $TTY == 1 ]]; then
    ( "$@" ) >>"$LOG" 2>&1 &
    local pid=$! i=0
    local frames=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')
    [[ $UTF8 == 1 ]] || frames=('-' '\' '|' '/')
    while kill -0 "$pid" 2>/dev/null; do
      printf '\r  %s %s' "${P}${frames[i % ${#frames[@]}]}${R}" "$msg"
      i=$((i+1)); sleep 0.1
    done
    if wait "$pid"; then rc=0; else rc=$?; fi
    printf '\r\e[K'
  else
    if ( "$@" ) >>"$LOG" 2>&1; then rc=0; else rc=$?; fi
  fi
  if [[ $rc == 0 ]]; then ok "$msg"; else
    printf '  %s %s\n' "${RD}${NO}${R}" "$msg ${D}(exit $rc)${R}"
    printf '%s\n' "${D}$(tail -n 12 "$LOG" | sed 's/^/      /')${R}"
  fi
  return $rc
}

ask_yn() { # ask_yn "Question" default(y/n) → 0 for yes
  local q=$1 def=$2 a
  if [[ $ASSUME_YES == 1 || ! -t 0 ]]; then [[ $def == y ]]; return; fi
  local hint="[y/N]"; [[ $def == y ]] && hint="[Y/n]"
  printf '  %s %s %s ' "${C}?${R}" "$q" "${D}$hint${R}"
  read -r a || a=""
  a=${a:-$def}; [[ $a =~ ^[Yy] ]]
}
ask_val() { # ask_val "Question" default → echoes the answer
  local q=$1 def=$2 a
  if [[ $ASSUME_YES == 1 || ! -t 0 ]]; then echo "$def"; return; fi
  printf '  %s %s %s ' "${C}?${R}" "$q" "${D}[$def]${R}" >&2
  read -r a || a=""
  echo "${a:-$def}"
}

trap 'rc=$?; [[ $rc != 0 ]] && printf "\n  %s\n  %s\n\n" "${RD}Installation stopped (exit $rc).${R}" "${D}Full details: $LOG${R}" >&2' EXIT
trap 'printf "\n"; exit 130' INT

# ── privileges ───────────────────────────────────────────────────────
# Linux always arrives here as root (see above); Void OS runs as whoever started the installer.
if [[ $EUID == 0 ]]; then
  SUDO=""
  RUN_USER="${SUDO_USER:-root}"
else
  SUDO="sudo"
  RUN_USER="$(id -un)"
fi
RUN_HOME="$(getent passwd "$RUN_USER" 2>/dev/null | cut -d: -f6 || true)"; RUN_HOME="${RUN_HOME:-$HOME}"
RUN_GROUP="$(id -gn "$RUN_USER" 2>/dev/null || echo "$RUN_USER")"
as_root() { if [[ -z $SUDO ]]; then "$@"; else sudo "$@"; fi; }
# A router that is still starting (after a power cut, say) hands out no address. NetworkManager stops asking after 45 seconds and counts
# the connection as made all the same, so the machine stays unreachable until someone restarts it. This has it keep asking for as long as it takes.
NM_KEEP=/etc/NetworkManager/conf.d/50-voidos-keep-asking.conf
keep_asking_for_address() {
  [[ $OS == Linux && -d /etc/NetworkManager && $HAVE_ROOT == 1 ]] || return 0
  as_root mkdir -p "${NM_KEEP%/*}" >>"$LOG" 2>&1 || return 0
  if printf '%s\n' "# Written by the Void OS installer: keep asking the router for an address instead of giving up after 45 seconds." \
       "# Delete this file to go back to Linux's own behaviour." "[connection]" "ipv4.dhcp-timeout=2147483647" | as_root tee "$NM_KEEP" >/dev/null; then
    if command -v nmcli >/dev/null 2>&1; then as_root nmcli general reload conf >>"$LOG" 2>&1 || true; fi   # (read again, nothing is disconnected)
    ok "If the router gives no address, this machine keeps asking"
  else warn "Couldn't set the network to keep asking for an address"; fi
}
as_node() {  # a node's folder belongs to the node's user, so nothing in it is ever run as root once it is theirs
  if command -v runuser >/dev/null 2>&1; then as_root runuser -u "$NODE_USER" -- "$@"
  elif command -v sudo >/dev/null 2>&1; then sudo -u "$NODE_USER" "$@"
  else su -s /bin/sh "$NODE_USER" -c 'exec "$0" "$@"' "$@"; fi          # Alpine as it comes: only su
}
as_user() {  # files Void OS writes must belong to the account it runs as
  if [[ $EUID == 0 && $RUN_USER != root ]]; then sudo -u "$RUN_USER" -H "$@"; else "$@"; fi
}
HAVE_ROOT=1
need_root() {
  [[ -z $SUDO ]] && return 0
  if ! command -v sudo >/dev/null; then HAVE_ROOT=0; return 1; fi
  if sudo -n true 2>/dev/null; then return 0; fi
  if [[ ! -t 0 ]]; then HAVE_ROOT=0; return 1; fi
  info "Some steps need administrator rights — sudo will ask for ${B}your${R} password."
  sudo -v || { HAVE_ROOT=0; return 1; }
  ( while true; do sudo -n true; sleep 50; kill -0 "$$" 2>/dev/null || exit; done ) 2>/dev/null &
}

# ── system detection ─────────────────────────────────────────────────
OS="$(uname -s)"; ARCH="$(uname -m)"
DISTRO="unknown"; DISTRO_NAME="$OS"
if [[ -r /etc/os-release ]]; then
  # shellcheck disable=SC1091
  . /etc/os-release
  DISTRO="${ID:-unknown}"; DISTRO_NAME="${PRETTY_NAME:-$DISTRO}"
elif [[ $OS == Darwin ]]; then
  DISTRO="macos"; DISTRO_NAME="macOS $(sw_vers -productVersion 2>/dev/null)"
fi
PM=""
for c in apt-get dnf yum pacman zypper apk brew; do command -v "$c" >/dev/null 2>&1 && { PM=$c; break; }; done
HAS_SYSTEMD=0; [[ -d /run/systemd/system ]] && HAS_SYSTEMD=1
IS_PI=0; grep -qi "raspberry" /proc/device-tree/model 2>/dev/null && IS_PI=1
IS_WSL=0; grep -qi microsoft /proc/version 2>/dev/null && IS_WSL=1
case "$ARCH" in
  x86_64|amd64) CF_ARCH=amd64 ;; aarch64|arm64) CF_ARCH=arm64 ;; armv7l|armv6l|armhf) CF_ARCH=arm ;; i386|i686) CF_ARCH=386 ;; *) CF_ARCH="" ;;
esac

APT_UPDATED=0
pkg_install() { # pkg_install pkg... — installs what it can, returns 1 if any were unavailable
  [[ $HAVE_ROOT == 1 ]] || return 1
  case "$PM" in
    apt-get)
      if [[ $APT_UPDATED == 0 ]]; then as_root env DEBIAN_FRONTEND=noninteractive apt-get update -qq || true; APT_UPDATED=1; fi
      as_root env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends "$@" ;;
    dnf)    as_root dnf install -y -q "$@" ;;
    yum)    as_root yum install -y -q "$@" ;;
    pacman) as_root pacman -S --noconfirm --needed "$@" ;;
    zypper) as_root zypper --non-interactive install --no-recommends "$@" ;;
    apk)    as_root apk add --no-cache "$@" ;;
    brew)   as_user brew install "$@" ;;
    *) return 1 ;;
  esac
}
# Package names differ per distro: pkgs_for <feature>
pkgs_for() {
  case "$1:$PM" in
    python:apt-get) echo "python3 python3-venv python3-pip ca-certificates curl" ;;
    python:dnf|python:yum) echo "python3 python3-pip ca-certificates curl" ;;
    python:pacman) echo "python python-pip ca-certificates curl" ;;
    python:zypper) echo "python3 python3-pip ca-certificates curl" ;;
    python:apk) echo "python3 py3-pip ca-certificates curl" ;;
    python:brew) echo "python@$PY_WANT" ;;
    build:apt-get) echo "build-essential python3-dev" ;;
    build:dnf|build:yum) echo "gcc python3-devel" ;;
    build:pacman) echo "base-devel" ;;
    build:zypper) echo "gcc python3-devel" ;;
    build:apk) echo "build-base python3-dev linux-headers" ;;
    storage:apt-get) echo "udisks2 cifs-utils nfs-common util-linux e2fsprogs dosfstools exfatprogs ntfs-3g" ;;
    storage:dnf|storage:yum) echo "udisks2 cifs-utils nfs-utils util-linux e2fsprogs dosfstools exfatprogs ntfs-3g" ;;
    storage:pacman) echo "udisks2 cifs-utils nfs-utils util-linux e2fsprogs dosfstools exfatprogs ntfs-3g" ;;
    storage:zypper) echo "udisks2 cifs-utils nfs-client util-linux e2fsprogs dosfstools exfatprogs ntfs-3g" ;;
    storage:apk) echo "udisks2 cifs-utils nfs-utils util-linux e2fsprogs dosfstools exfatprogs ntfs-3g-progs" ;;
    node:apt-get|node:dnf|node:yum|node:pacman|node:zypper|node:apk) echo "nodejs npm" ;;
    intercom:apt-get) echo "bluez pipewire pipewire-bin wireplumber pipewire-audio libportaudio2" ;;
    intercom:dnf|intercom:yum) echo "bluez pipewire pipewire-utils wireplumber portaudio" ;;
    intercom:pacman) echo "bluez bluez-utils pipewire wireplumber portaudio" ;;
    intercom:zypper) echo "bluez pipewire pipewire-tools wireplumber" ;;
    intercom:apk) echo "bluez pipewire pipewire-tools wireplumber" ;;
    office:apt-get) echo "libreoffice-impress libreoffice-writer libreoffice-calc fonts-liberation fonts-dejavu-core" ;;
    office:dnf|office:yum) echo "libreoffice-impress libreoffice-writer libreoffice-calc liberation-fonts" ;;
    office:pacman) echo "libreoffice-fresh ttf-liberation" ;;
    office:zypper) echo "libreoffice-impress libreoffice-writer libreoffice-calc liberation-fonts" ;;
    office:apk) echo "libreoffice font-liberation" ;;
    media:apt-get) echo "ffmpeg libopus0" ;;
    media:dnf|media:yum) echo "ffmpeg-free opus" ;;
    media:pacman|media:apk) echo "ffmpeg opus" ;;
    media:zypper) echo "ffmpeg libopus0" ;;
    media:brew) echo "ffmpeg opus" ;;
    *) echo "" ;;
  esac
}
# Installs a feature's packages all at once, falling back to one at a time
# so one package missing on an older release doesn't block the rest.
install_feature_pkgs() {
  local feature=$1 label=$2 pkgs missing=()
  pkgs=$(pkgs_for "$feature")
  [[ -z $pkgs ]] && { warn "$label: no package list for this system ($PM) — install manually"; return 1; }
  # shellcheck disable=SC2086
  if run "$label" pkg_install $pkgs; then return 0; fi
  for p in $pkgs; do pkg_install "$p" >>"$LOG" 2>&1 || missing+=("$p"); done
  if [[ ${#missing[@]} -gt 0 ]]; then warn "$label: not available here: ${missing[*]}"; return 1; fi
  ok "$label (installed one by one)"
}

node_restore() {  # a re-run that stops half-way (no network, say) must not leave a node that worked until now dead
  [[ -d ${NODE_DIR:?}/.venv.old ]] || return 0
  local e
  for e in .venv .tools; do
    [[ -d $NODE_DIR/$e.old ]] || continue
    rm -rf "${NODE_DIR:?}/$e"; mv "$NODE_DIR/$e.old" "$NODE_DIR/$e"
  done
  chown -R "$NODE_USER:$(id -gn "$NODE_USER")" "$NODE_DIR" && systemctl start "$NODE_SERVICE" >/dev/null 2>&1 && warn "The node was started again as it was"
}

APPS_DIR=/usr/local/lib/voidos-node-apps          # the app helper's own copy, which only root can change
node_apps_install() {  # the root helper that runs Docker for signed app jobs; switched on later with: voidos-node apps on
  if ! command -v docker >/dev/null 2>&1 || [[ $HAS_SYSTEMD == 0 ]]; then
    info "Apps on this node need Docker and systemd: install Docker, then run this installer again"; return 0
  fi
  if [[ $PY == "$NODE_DIR"/* ]]; then warn "Apps on this node need the system's own Python 3.10 or newer"; return 0; fi
  rm -rf "$APPS_DIR"; mkdir -p "$APPS_DIR"
  cp -R "$SOURCE_DIR/modules" "$APPS_DIR/modules"          # from the downloaded copy, never from the node's folder
  [[ -d $SOURCE_DIR/pyarmor_runtime_000000 ]] && cp -R "$SOURCE_DIR/pyarmor_runtime_000000" "$APPS_DIR/"
  if ! { "$PY" -I -m venv "$APPS_DIR/.venv" && "$APPS_DIR/.venv/bin/python" -I -m pip install --disable-pip-version-check -q -r "$SOURCE_DIR/scripts/requirements-node.txt"; } >>"$LOG" 2>&1; then
    rm -rf "$APPS_DIR"; warn "The app helper could not be set up (see $LOG); the rest of the node works"; return 0
  fi
  cat >"$APPS_DIR/run" <<EOF
#!/bin/sh
exec "$APPS_DIR/.venv/bin/python" -I -c "import sys; sys.path.insert(0, '$APPS_DIR'); from modules.hive import apphelper; sys.exit(apphelper.main(sys.argv[1:]))" "\$@"
EOF
  cp "$SOURCE_DIR/VERSION" "$APPS_DIR/VERSION" 2>/dev/null || true            # (the node reports it, so the Nexus can say when it is behind)
  chmod 755 "$APPS_DIR/run"; chown -R root:root "$APPS_DIR"; chmod -R go+rX "$APPS_DIR"
  cat >"/etc/systemd/system/$NODE_SERVICE-apps.service" <<EOF
[Unit]
Description=Void OS node: apps (runs Docker for jobs signed by the Nexus)
After=docker.service

[Service]
ExecStart=$APPS_DIR/run serve $NODE_USER
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF
  systemctl daemon-reload >>"$LOG" 2>&1 || true
  if [[ -f /etc/voidos-node/apps.json ]]; then systemctl restart "$NODE_SERVICE-apps" >>"$LOG" 2>&1 || true; ok "App helper updated"
  else ok "App helper ready. To let your Nexus run apps here: ${B}sudo voidos-node apps on${R}"; fi
}

SCRIPTS_DIR=/usr/local/lib/voidos-node-scripts    # the script runner's copy: root's, so a script can't change it
SCRIPT_USER=voidscript
node_scripts_install() {  # runs your Python scripts as a user of their own; switched on later with: voidos-node scripts on
  if [[ $HAS_SYSTEMD == 0 || $PY == "$NODE_DIR"/* ]]; then info "Scripts on this node need systemd and the system's own Python 3.10 or newer"; return 0; fi
  if ! id "$SCRIPT_USER" >/dev/null 2>&1; then
    useradd --system --user-group --home-dir /var/lib/voidos-node-scripts --no-create-home --shell /usr/sbin/nologin "$SCRIPT_USER" >>"$LOG" 2>&1 \
      || { addgroup -S "$SCRIPT_USER" && adduser -S -D -H -h /var/lib/voidos-node-scripts -s /sbin/nologin -G "$SCRIPT_USER" "$SCRIPT_USER"; } >>"$LOG" 2>&1 \
      || { warn "Couldn't create the $SCRIPT_USER user, so this node can't run scripts"; return 0; }
  fi
  # the node program joins the scripts' group to reach the runner's socket; the scripts' user is in no group of the node's
  usermod -aG "$SCRIPT_USER" "$NODE_USER" >>"$LOG" 2>&1 || addgroup "$NODE_USER" "$SCRIPT_USER" >>"$LOG" 2>&1 \
    || { warn "Couldn't connect the node to the script runner"; return 0; }
  mkdir -p "$SCRIPTS_DIR"; rm -rf "$SCRIPTS_DIR/modules" "$SCRIPTS_DIR/pyarmor_runtime_000000"      # (libraries you added stay)
  cp -R "$SOURCE_DIR/modules" "$SCRIPTS_DIR/modules"
  [[ -d $SOURCE_DIR/pyarmor_runtime_000000 ]] && cp -R "$SOURCE_DIR/pyarmor_runtime_000000" "$SCRIPTS_DIR/"
  if ! { "$PY" -I -m venv "$SCRIPTS_DIR/.venv" && "$SCRIPTS_DIR/.venv/bin/python" -I -m pip install --disable-pip-version-check -q -r "$SOURCE_DIR/scripts/requirements-node.txt"; } >>"$LOG" 2>&1; then
    rm -rf "$SCRIPTS_DIR"; warn "The script runner could not be set up (see $LOG); the rest of the node works"; return 0
  fi
  cat >"$SCRIPTS_DIR/run" <<EOF
#!/bin/sh
exec "$SCRIPTS_DIR/.venv/bin/python" -I -c "import sys; sys.path.insert(0, '$SCRIPTS_DIR'); from modules.hive import script; sys.exit(script.main(sys.argv[1:]))" "\$@"
EOF
  cp "$SOURCE_DIR/VERSION" "$SCRIPTS_DIR/VERSION" 2>/dev/null || true
  chmod 755 "$SCRIPTS_DIR/run"; chown -R root:root "$SCRIPTS_DIR"; chmod -R go+rX,go-w "$SCRIPTS_DIR"
  cat >"/etc/systemd/system/$NODE_SERVICE-scripts.socket" <<EOF
[Unit]
Description=Void OS node: where the node program hands scripts to the runner

[Socket]
ListenStream=/run/voidos-node-scripts.sock
SocketUser=root
SocketGroup=$SCRIPT_USER
SocketMode=0660

[Install]
WantedBy=sockets.target
EOF
  cat >"/etc/systemd/system/$NODE_SERVICE-scripts.service" <<EOF
[Unit]
Description=Void OS node: scripts (signed by the Nexus, run as $SCRIPT_USER)
After=network-online.target
Requires=$NODE_SERVICE-scripts.socket

[Service]
User=$SCRIPT_USER
Group=$SCRIPT_USER
ExecStart=$SCRIPTS_DIR/run serve
StateDirectory=voidos-node-scripts
StateDirectoryMode=0700
NoNewPrivileges=yes
ProtectSystem=strict
ProtectHome=yes
PrivateTmp=yes
PrivateDevices=yes
ProtectProc=invisible
ProtectKernelTunables=yes
ProtectKernelModules=yes
ProtectKernelLogs=yes
ProtectControlGroups=yes
RestrictNamespaces=yes
LockPersonality=yes
CapabilityBoundingSet=
InaccessiblePaths=-$NODE_DIR/settings
LimitNPROC=400
LimitNOFILE=4096
RestrictAddressFamilies=AF_UNIX AF_INET AF_INET6
TasksMax=256
MemoryMax=80%
Nice=5
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF
  systemctl daemon-reload >>"$LOG" 2>&1 || true
  if [[ -f /etc/voidos-node/scripts.json ]]; then
    systemctl enable --now "$NODE_SERVICE-scripts.socket" >>"$LOG" 2>&1 || true
    systemctl restart "$NODE_SERVICE-scripts" >>"$LOG" 2>&1 || true; ok "Script runner updated"
  else ok "Script runner ready. To let your Nexus run scripts here: ${B}sudo voidos-node scripts on${R}"; fi
}

SHELL_DIR=/usr/local/lib/voidos-node-shell        # the terminal service's own copy, which only root can change
SHELL_OFF=/etc/voidos-node/shell.off              # made by "voidos-node terminal off": the installer then leaves it off
node_shell_install() {  # a terminal and commands from the Nexus, as root. On unless switched off: voidos-node terminal off
  if [[ $HAS_SYSTEMD == 0 || $PY == "$NODE_DIR"/* ]]; then info "A terminal from the Nexus needs systemd and the system's own Python"; return 0; fi
  mkdir -p "$SHELL_DIR"; rm -rf "$SHELL_DIR/modules" "$SHELL_DIR/pyarmor_runtime_000000"
  cp -R "$SOURCE_DIR/modules" "$SHELL_DIR/modules"                        # from the downloaded copy, never from the node's folder
  [[ -d $SOURCE_DIR/pyarmor_runtime_000000 ]] && cp -R "$SOURCE_DIR/pyarmor_runtime_000000" "$SHELL_DIR/"
  if ! { "$PY" -I -m venv "$SHELL_DIR/.venv" && "$SHELL_DIR/.venv/bin/python" -I -m pip install --disable-pip-version-check -q -r "$SOURCE_DIR/scripts/requirements-node.txt"; } >>"$LOG" 2>&1; then
    rm -rf "$SHELL_DIR"; warn "The terminal service could not be set up (see $LOG); the rest of the node works"; return 0
  fi
  cat >"$SHELL_DIR/run" <<EOF
#!/bin/sh
exec "$SHELL_DIR/.venv/bin/python" -I -c "import sys; sys.path.insert(0, '$SHELL_DIR'); from modules.hive import shell; sys.exit(shell.main(sys.argv[1:]))" "\$@"
EOF
  cp "$SOURCE_DIR/VERSION" "$SHELL_DIR/VERSION" 2>/dev/null || true
  chmod 755 "$SHELL_DIR/run"; chown -R root:root "$SHELL_DIR"; chmod -R go+rX,go-w "$SHELL_DIR"
  cat >"/etc/systemd/system/$NODE_SERVICE-shell.service" <<EOF
[Unit]
Description=Void OS node: terminal for the Nexus (runs as root, takes only what the Nexus signed)
After=network-online.target

[Service]
ExecStart=$SHELL_DIR/run serve $NODE_USER
StateDirectory=voidos-node-shell
StateDirectoryMode=0700
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF
  systemctl daemon-reload >>"$LOG" 2>&1 || true
}
node_shell_on() {  # after joining: pin the Nexus this device now belongs to
  [[ -x $SHELL_DIR/run && ! -f $SHELL_OFF ]] || return 0
  if "$SHELL_DIR/run" trust "$VOIDOS_DIR/settings/hive-node/node.json" >>"$LOG" 2>&1 \
     && systemctl enable "$NODE_SERVICE-shell" >>"$LOG" 2>&1 && systemctl restart "$NODE_SERVICE-shell" >>"$LOG" 2>&1; then
    ok "Your Nexus can open a terminal here (as root). Switch it off with: ${B}sudo voidos-node terminal off${R}"
  else warn "The terminal service did not start (see $LOG)"; fi
}

UPDATER_DIR=/usr/local/lib/voidos-node-updater    # root's own copy of the program that brings the two helpers up to date
node_updater_install() {  # lets the Nexus update the helpers above; switched on later with: voidos-node helpers on
  if [[ $HAS_SYSTEMD == 0 || $PY == "$NODE_DIR"/* ]]; then return 0; fi
  [[ -d $APPS_DIR || -d $SCRIPTS_DIR || -d $SHELL_DIR ]] || return 0      # no helpers, nothing to update
  mkdir -p "$UPDATER_DIR/scripts"; rm -rf "$UPDATER_DIR/modules" "$UPDATER_DIR/pyarmor_runtime_000000"
  cp -R "$SOURCE_DIR/modules" "$UPDATER_DIR/modules"                      # from the downloaded copy, never from the node's folder
  [[ -d $SOURCE_DIR/pyarmor_runtime_000000 ]] && cp -R "$SOURCE_DIR/pyarmor_runtime_000000" "$UPDATER_DIR/"
  cp "$SOURCE_DIR/scripts/update.py" "$UPDATER_DIR/scripts/update.py"      # it holds the release key the downloads are checked against
  if ! { "$PY" -I -m venv "$UPDATER_DIR/.venv" && "$UPDATER_DIR/.venv/bin/python" -I -m pip install --disable-pip-version-check -q -r "$SOURCE_DIR/scripts/requirements-node.txt"; } >>"$LOG" 2>&1; then
    rm -rf "$UPDATER_DIR"; warn "The helper updater could not be set up (see $LOG); the rest of the node works"; return 0
  fi
  cat >"$UPDATER_DIR/run" <<EOF
#!/bin/sh
exec "$UPDATER_DIR/.venv/bin/python" -I -c "import sys; sys.path.insert(0, '$UPDATER_DIR'); from modules.hive import helperupdate; sys.exit(helperupdate.main(sys.argv[1:]))" "\$@"
EOF
  cp "$SOURCE_DIR/VERSION" "$UPDATER_DIR/VERSION" 2>/dev/null || true
  chmod 755 "$UPDATER_DIR/run"; chown -R root:root "$UPDATER_DIR"; chmod -R go+rX,go-w "$UPDATER_DIR"
  cat >"/etc/systemd/system/$NODE_SERVICE-helpers.service" <<EOF
[Unit]
Description=Void OS node: lets the Nexus update the helpers (runs as root, takes only signed jobs)
After=network-online.target

[Service]
ExecStart=$UPDATER_DIR/run serve $NODE_USER
RuntimeDirectory=voidos-node-helpers
RuntimeDirectoryMode=0755
StateDirectory=voidos-node-helpers
StateDirectoryMode=0700
ProtectSystem=strict
ReadWritePaths=/usr/local/lib
ProtectHome=yes
PrivateTmp=yes
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF
  systemctl daemon-reload >>"$LOG" 2>&1 || true
  if [[ -f /etc/voidos-node/helpers.json ]]; then systemctl restart "$NODE_SERVICE-helpers" >>"$LOG" 2>&1 || true; ok "Helper updater updated"
  else ok "Helper updater ready. To let your Nexus update this node's helpers: ${B}sudo voidos-node helpers on${R}"; fi
}

# ── uninstall ─────────────────────────────────────────────────────────
if [[ $UNINSTALL == 1 && ( $ROLE == node || -f $VOIDOS_DIR/.node-only || ( ( -f /etc/systemd/system/$NODE_SERVICE.service || -f $NODE_DIR/.node-only ) && ! -f $VOIDOS_DIR/.env ) ) ]]; then
  banner
  printf '  %s\n\n' "${B}Removing the Void OS node${R}"
  [[ $OS == Linux && $VOIDOS_DIR == "$NODE_DIR" ]] && fail "Run this from a downloaded copy of Void OS, not from $NODE_DIR (the node can change the files there)."
  DIR="$VOIDOS_DIR"
  if [[ $OS == Darwin ]]; then
    launchctl unload "$HOME/Library/LaunchAgents/com.voidos.node.plist" 2>/dev/null || true
    rm -f "$HOME/Library/LaunchAgents/com.voidos.node.plist"
  else
    [[ -x $NODE_DIR/.venv/bin/python ]] && DIR="$NODE_DIR"
    if [[ -f /etc/systemd/system/$NODE_SERVICE-helpers.service ]]; then
      as_root systemctl disable --now "$NODE_SERVICE-helpers" >>"$LOG" 2>&1 || true
      as_root rm -rf "/etc/systemd/system/$NODE_SERVICE-helpers.service" /usr/local/lib/voidos-node-updater /var/lib/voidos-node-helpers /etc/voidos-node/helpers.json
      ok "Removed the helper updater"
    fi
    if [[ -f /etc/systemd/system/$NODE_SERVICE-shell.service ]]; then
      as_root systemctl disable --now "$NODE_SERVICE-shell" >>"$LOG" 2>&1 || true
      as_root rm -rf "/etc/systemd/system/$NODE_SERVICE-shell.service" /usr/local/lib/voidos-node-shell /var/lib/voidos-node-shell /etc/voidos-node/shell.json /etc/voidos-node/shell.off
      ok "Removed the terminal service"
    fi
    if [[ -f /etc/systemd/system/$NODE_SERVICE-scripts.service ]]; then
      as_root systemctl disable --now "$NODE_SERVICE-scripts.socket" "$NODE_SERVICE-scripts" >>"$LOG" 2>&1 || true
      as_root rm -rf "/etc/systemd/system/$NODE_SERVICE-scripts.service" "/etc/systemd/system/$NODE_SERVICE-scripts.socket" /usr/local/lib/voidos-node-scripts /var/lib/voidos-node-scripts /etc/voidos-node/scripts.json
      if id voidscript >/dev/null 2>&1; then as_root userdel voidscript >/dev/null 2>&1 || as_root deluser voidscript >/dev/null 2>&1 || true; fi
      ok "Removed the script runner"
    fi
    if [[ -f /etc/systemd/system/$NODE_SERVICE-apps.service ]]; then
      as_root systemctl disable --now "$NODE_SERVICE-apps" >>"$LOG" 2>&1 || true
      as_root rm -rf "/etc/systemd/system/$NODE_SERVICE-apps.service" /usr/local/lib/voidos-node-apps /etc/voidos-node
      ok "Removed the app helper ${D}(apps and their data in /var/lib/voidos-node-apps are left)${R}"
    fi
    if [[ -f /etc/systemd/system/$NODE_SERVICE.service ]]; then
      as_root systemctl disable --now "$NODE_SERVICE" >>"$LOG" 2>&1 || true
      as_root rm -f "/etc/systemd/system/$NODE_SERVICE.service"
      as_root systemctl daemon-reload || true
      ok "Removed the $NODE_SERVICE service"
    fi
  fi
  if [[ -x $DIR/.venv/bin/python ]]; then
    if [[ $OS == Linux && $DIR == "$NODE_DIR" ]]; then ( cd "$DIR" && as_node "$DIR/.venv/bin/python" "$DIR/voidos.py" node leave ) || true
    else "$DIR/.venv/bin/python" "$DIR/voidos.py" node leave || true; fi
  fi
  if [[ -e /usr/local/bin/voidos-node ]]; then as_root rm -f /usr/local/bin/voidos-node && ok "Removed the voidos-node command"; fi
  if [[ -e $NM_KEEP ]]; then as_root rm -f "$NM_KEEP" && ok "Removed the keep-asking network setting"; fi
  if [[ $OS == Linux && -d $NODE_DIR ]]; then
    cd /
    as_root rm -rf "$NODE_DIR" && ok "Removed $NODE_DIR"
    if id "$NODE_USER" >/dev/null 2>&1; then as_root userdel "$NODE_USER" >/dev/null 2>&1 || as_root deluser "$NODE_USER" >/dev/null 2>&1 || true; fi
  else
    rm -rf "$VENV" "$TOOLS" "$VOIDOS_DIR/.node-only" && ok "Removed the Python environment"
  fi
  printf '\n  %s\n\n' "This device is no longer a node."
  trap - EXIT; exit 0
fi
if [[ $UNINSTALL == 1 ]]; then
  banner
  printf '  %s\n\n' "${B}Uninstalling Void OS${R} ${D}(your files, .env and Void OS data are kept)${R}"
  if [[ $OS == Darwin ]]; then
    launchctl unload "$HOME/Library/LaunchAgents/com.voidos.server.plist" 2>/dev/null || true
    rm -f "$HOME/Library/LaunchAgents/com.voidos.server.plist" && ok "Removed login item"
  elif [[ -f /etc/systemd/system/$SERVICE.service ]]; then
    need_root || fail "Removing the service needs sudo."
    as_root systemctl disable --now "$SERVICE" >>"$LOG" 2>&1 || true
    as_root rm -f "/etc/systemd/system/$SERVICE.service" "/etc/sudoers.d/voidos-mount" "/etc/sudoers.d/voidos-firewall" /etc/voidos/firewall.json /usr/local/lib/voidos/fw-helper
    as_root systemctl daemon-reload || true
    ok "Removed the $SERVICE service"
    if [[ -f /etc/voidos/wordpress.json ]]; then      # (also gives WordPress its own admin pages back, if they were moved)
      as_root bash "$VOIDOS_DIR/scripts/wordpress-setup.sh" remove >>"$LOG" 2>&1 && ok "Removed the WordPress tab's access" || true
    fi
  fi
  if [[ -e /usr/local/bin/voidos ]]; then as_root rm -f /usr/local/bin/voidos && ok "Removed the voidos command"; fi
  if [[ -f $VOIDOS_DIR/settings/speech/docker-compose.yml ]] && command -v docker >/dev/null 2>&1; then     # speech on this server, and what it downloaded
    as_root docker compose -f "$VOIDOS_DIR/settings/speech/docker-compose.yml" -p voidos-speech down -v --remove-orphans >>"$LOG" 2>&1 &&
      rm -f "$VOIDOS_DIR/settings/speech/docker-compose.yml" && ok "Removed the speech service and its downloads" || true
  fi
  if [[ -e $NM_KEEP ]]; then as_root rm -f "$NM_KEEP" && ok "Removed the keep-asking network setting"; fi
  rm -f "$RUN_HOME/.local/bin/voidos" 2>/dev/null || true
  rm -rf "$VENV" "$TOOLS" && ok "Removed the Python environment (.venv)"
  printf '\n  %s\n  %s\n\n' "Void OS is uninstalled. To remove it completely, delete:" "${C}$VOIDOS_DIR${R}"
  trap - EXIT; exit 0
fi

# ══════════════════════════════════════════════════════════════════════
banner
{ echo; echo "──── install.sh $(date '+%Y-%m-%d %H:%M:%S') ────"; } >>"$LOG"
[[ -f "$VOIDOS_DIR/voidos.py" && -f "$SETUP_DIR/helper.py" ]] || fail "voidos.py isn't in the folder above this script — keep install.sh inside the Void OS \"scripts\" folder."
[[ $OS == Linux || $OS == Darwin ]] || fail "This installer is for Linux and macOS. On Windows, run install.cmd."

# ── 1. System ─────────────────────────────────────────────────────────
[[ $ROLE == node || ( -z $ROLE && -f $NODE_DIR/.node-only ) ]] && STEPS=5
step "Checking this system"
info "System    ${B}$DISTRO_NAME${R} ${D}($ARCH)${R}$([[ $IS_PI == 1 ]] && echo " ${D}— Raspberry Pi${R}")$([[ $IS_WSL == 1 ]] && echo " ${D}— WSL${R}")"
info "Folder    $VOIDOS_DIR"
info "Runs as   ${B}$RUN_USER${R}"
if [[ -n $PM ]]; then info "Packages  $PM"; else warn "No supported package manager found — system packages will be skipped"; fi
MEM_MB=$(awk '/MemTotal/ {printf "%d", $2/1024}' /proc/meminfo 2>/dev/null || echo 0)
[[ $MEM_MB -gt 0 && $MEM_MB -lt 900 ]] && warn "Only ${MEM_MB} MB of RAM — Void OS runs, but App Store apps may struggle"
FREE_MB=$(df -Pm "$VOIDOS_DIR" 2>/dev/null | awk 'NR==2 {print $4}')
[[ -n ${FREE_MB:-} && $FREE_MB -lt 1024 ]] && warn "Less than 1 GB free where Void OS is installed"
if curl -fsS --max-time 8 -o /dev/null https://pypi.org/simple/flask/ 2>/dev/null || \
   python3 -c "import urllib.request;urllib.request.urlopen('https://pypi.org/simple/flask/',timeout=8)" 2>/dev/null; then
  ok "Internet connection"
else
  warn "Couldn't reach pypi.org — downloads may fail (check the connection or a proxy)"
fi
if [[ $PM != brew && $PM != "" ]]; then need_root || warn "No sudo access — skipping system packages; Void OS will run with what's already installed"; fi
[[ $IS_WSL == 1 ]] && info "WSL detected — Windows users can also install natively with install.cmd"

# ── what this machine is for ──────────────────────────────────────────
IS_SERVER=0; [[ -f "$VOIDOS_DIR/.env" || -f /etc/systemd/system/$SERVICE.service ]] && IS_SERVER=1
IS_NODE=0;   [[ -f "$VOIDOS_DIR/.node-only" || -f $NODE_DIR/.node-only || -f /etc/systemd/system/$NODE_SERVICE.service ]] && IS_NODE=1
[[ -z $ROLE && $IS_NODE == 1 && $IS_SERVER == 0 ]] && ROLE=node
if [[ -z $ROLE && $IS_SERVER == 0 && $ASSUME_YES == 0 && -t 0 ]]; then
  printf '\n  %s\n' "${B}What is this computer for?${R}"
  printf '  %s\n' "1) A Void OS server ${D}(the usual choice)${R}"
  printf '  %s\n' "2) A Nexus ${D}- a server that other devices join as nodes (Hive Network)${R}"
  printf '  %s\n' "3) A node ${D}- a Pi or old laptop that only works for your Nexus${R}"
  case "$(ask_val "Choose 1, 2 or 3" "1")" in 2) ROLE=nexus ;; 3) ROLE=node ;; *) ROLE=standalone ;; esac
fi
[[ $ROLE == node && $IS_SERVER == 1 ]] && fail "This computer already has a Void OS server, so it can't be a node as well. Remove the server first: bash \"scripts/install.sh\" --uninstall"

[[ -n $OPT_TSKEY && ( $ROLE == nexus || $STANDBY == 1 ) ]] && STEPS=$((STEPS+1))      # (Tailscale is a step of its own)
if [[ $ROLE == node ]]; then
  STEPS=5; [[ -n $OPT_TSKEY ]] && STEPS=6
  [[ -f "$SETUP_DIR/requirements-node.txt" ]] || fail "This copy of Void OS is too old to be a node. Download the newest release."
  if [[ $OS == Linux ]]; then
    # The node runs as its own user, which can't look inside a home folder, so the program gets its own place.
    umask 022
    SOURCE_DIR="$VOIDOS_DIR"
    if [[ $SOURCE_DIR != "$NODE_DIR" ]]; then
      mkdir -p "$NODE_DIR"
      systemctl stop "$NODE_SERVICE" >/dev/null 2>&1 || true
      # Root's until the work is done (given back below): stopping the service doesn't end every program the node's user may have running,
      # and none of them may add or swap anything here while it is being rebuilt.
      chown root:root "$NODE_DIR"; chmod 755 "$NODE_DIR"
      # the node's user could have changed what is in here, and this installer runs it as root: make those afresh. The old ones are only
      # set aside (never run here) until the new ones work.
      for e in .venv .tools; do
        rm -rf "${NODE_DIR:?}/$e.old"
        if [[ -d $NODE_DIR/$e && ! -L $NODE_DIR/$e ]]; then mv "$NODE_DIR/$e" "$NODE_DIR/$e.old"; else rm -rf "${NODE_DIR:?}/$e"; fi
      done
      trap 'rc=$?; if [[ $rc != 0 ]]; then node_restore || true; printf "\n  %s\n  %s\n\n" "${RD}Installation stopped (exit $rc).${R}" "${D}Full details: $LOG${R}" >&2; fi' EXIT
      for e in voidos.py VERSION LICENSE requirements.txt PYTHON_TAG modules scripts pyarmor_runtime_000000; do
        [[ -e $SOURCE_DIR/$e ]] || continue
        rm -rf "${NODE_DIR:?}/$e"; cp -R "$SOURCE_DIR/$e" "$NODE_DIR/$e"
      done
      VOIDOS_DIR="$NODE_DIR"; SETUP_DIR="$NODE_DIR/scripts"; VENV="$NODE_DIR/.venv"; TOOLS="$NODE_DIR/.tools"
      HELPER="$SETUP_DIR/helper.py"; LOG="/var/log/voidos-node-install.log"     # not in a folder the node can write
      ok "Node program copied to $NODE_DIR"
    else
      fail "Run the installer from a downloaded copy of Void OS, not from $NODE_DIR."
    fi
  fi
  rm -f "$VOIDOS_DIR/.node-only"; : >"$VOIDOS_DIR/.node-only"
  # Asked here, so the rest runs on its own. The whole command from the Nexus can be pasted.
  if [[ -z $OPT_JOIN && $ASSUME_YES == 0 && -t 0 ]]; then
    printf '\n  %s\n' "On the Nexus open ${B}Nodes${R} → ${B}Add node${R} and paste the line it shows here."
    OPT_JOIN="$(ask_val "Join code (Enter to join later)" "")"
  fi
  OPT_JOIN="$(printf '%s' "$OPT_JOIN" | grep -oE 'hive1-[A-Za-z0-9_-]+' | tail -n1 || true)"
fi

# ── features ──────────────────────────────────────────────────────────
# Plain variables, not an associative array: macOS still ships bash 3.2.
FEATURES="docker storage tunnel sync intercom office media mount"
feat()     { local v="F_$1"; [[ ${!v:-0} == 1 ]]; }
feat_set() { printf -v "F_$1" '%s' "$2"; }
# Everything is installed unless you say otherwise: the point of this installer is that nothing is
# missing later. (The password-less mount rule is a privilege, so it stays off.)
F_docker=1; F_storage=1; F_tunnel=1; F_sync=1; F_intercom=1; F_office=1; F_media=1; F_mount=0
[[ $OS == Darwin ]] && { F_storage=0; F_intercom=0; F_office=0; F_mount=0; }
TUNNEL_ENABLE=0       # installing cloudflared never switches the public tunnel on by itself
for spec in "$WITH:1" "$WITHOUT:0"; do
  list=${spec%:*}; val=${spec##*:}
  IFS=',' read -ra _w <<<"$list"
  for f in ${_w[@]+"${_w[@]}"}; do
    [[ -z $f ]] && continue
    [[ " $FEATURES " == *" $f "* ]] || fail "Unknown feature '$f' — choose from: ${FEATURES// /, }"
    feat_set "$f" "$val"
    [[ $f == tunnel && $val == 1 ]] && TUNNEL_ENABLE=1      # asked for by name: switch it on too
  done
done
if [[ $ROLE != node && $ASSUME_YES == 0 && -t 0 ]]; then
  printf '\n  %s\n' "${B}Optional features${R} ${D}— Void OS works without any of these; you can re-run this later.${R}"
  q() { local k=$1 text=$2; if ask_yn "$text" "$(feat "$k" && echo y || echo n)"; then feat_set "$k" 1; else feat_set "$k" 0; fi; }
  q docker   "Docker — App Store & Containers?"
  [[ $OS == Linux ]] && q storage  "USB drives & network shares (udisks2, SMB, NFS)?"
  q tunnel   "Cloudflare Tunnel — install it (cloudflared) so Void OS can be reached from anywhere?"
  q sync     "rclone — continuous Dropbox/Google Drive sync?"
  [[ $OS == Linux ]] && q intercom "Bluetooth audio intercom (BlueZ + PipeWire)?"
  [[ $OS == Linux ]] && q office   "LibreOffice — preview PowerPoint/Word/Excel files with their real layout (about 150-400 MB)?"
  q media    "FFmpeg — convert videos, and voice for the Discord bot?"
  if [[ $OS == Linux && $F_storage == 1 ]]; then
    printf '  %s\n' "${D}Mounting SMB/NFS shares needs root. Void OS can be allowed to run only${R}"
    printf '  %s\n' "${D}mount/umount without a password — convenient, but anyone controlling Void OS${R}"
    printf '  %s\n' "${D}could then mount things over system folders. Leave off if unsure.${R}"
    q mount  "Allow password-less mount for network shares?"
  fi
fi

# All questions are asked here, up front, so the rest runs unattended.
if [[ $ROLE != node && ! -f "$VOIDOS_DIR/.env" && $ASSUME_YES == 0 && -t 0 ]]; then
  printf '\n  %s\n' "${B}Settings${R} ${D}— change any time in .env${R}"
  if [[ -z $OPT_PORT ]]; then
    while true; do
      OPT_PORT=$(ask_val "Web port" "7777")
      [[ $OPT_PORT =~ ^[0-9]+$ ]] && (( OPT_PORT >= 1 && OPT_PORT <= 65535 )) && break
      printf '  %s\n' "${Y}'$OPT_PORT' isn't a port number (1-65535)${R}"
    done
  fi
  [[ -z $OPT_ROOT ]] && OPT_ROOT=$(ask_val "Folder for your files (shown in the Files tab)" "$RUN_HOME/voidos-files")
  printf '\n  %s\n' "${D}That's everything — the rest runs on its own.${R}"
fi
[[ -n $OPT_PORT && ! $OPT_PORT =~ ^[0-9]+$ ]] && fail "--port must be a number"

# ── 2. Python ─────────────────────────────────────────────────────────
step "Python ${MIN_PY_TEXT}+"
# A release whose code is protected (PYTHON_TAG is in the folder) only runs on the Python version it was built for.
PY_PIN=""
if [[ -f "$VOIDOS_DIR/PYTHON_TAG" ]]; then
  PY_PIN="$(tr -d '[:space:]' < "$VOIDOS_DIR/PYTHON_TAG")"
  if [[ $PY_PIN =~ ^3\.[0-9]+$ ]]; then PY_WANT="$PY_PIN"; else PY_PIN=""; fi
fi
py_fits() {   # Python 3.10+, and exactly the pinned version when there is one
  "$1" -c "import sys; v=sys.version_info; pin='$PY_PIN'; sys.exit(0 if v >= (3, 10) and (not pin or '%d.%d' % v[:2] == pin) else 1)" 2>/dev/null
}
find_python() {
  local c p
  for p in "$TOOLS"/python/*/bin/python3; do [[ -x $p ]] && py_fits "$p" && { echo "$p"; return 0; }; done
  [[ $PRIVATE_PY == 1 ]] && return 1
  for c in python3.13 python3.12 python3.11 python3.10 python3 python; do
    p=$(command -v "$c" 2>/dev/null) || continue
    [[ $ROLE == node && $OS == Linux && ( $p == /home/* || $p == /root/* ) ]] && continue     # the node's user couldn't run it
    if py_fits "$p"; then echo "$p"; return 0; fi
  done
  return 1
}
has_venv() { "$1" -c 'import venv, ensurepip' >/dev/null 2>&1; }
PY="$(find_python || true)"
if [[ -z $PY && $PRIVATE_PY == 0 && -n $PM && $HAVE_ROOT == 1 ]]; then
  # shellcheck disable=SC2046
  run "Installing Python from $PM" pkg_install $(pkgs_for python) || true
  PY="$(find_python || true)"
fi
if [[ -z $PY ]]; then
  # The system's own Python is too old (Raspberry Pi OS 11, Debian 11,
  # Ubuntu 20.04 ship 3.8/3.9). Fetch a standalone Python into .tools/ with
  # uv — no system changes, works on x86_64, ARM64 and 32-bit ARM.
  if [[ $PRIVATE_PY == 1 ]]; then info "Fetching a private Python $PY_WANT for Void OS (--private-python)"
  else info "This system's Python is older than ${MIN_PY_TEXT} — fetching a private Python $PY_WANT for Void OS"; fi
  mkdir -p "$TOOLS/uv"
  libc=gnu; [[ $DISTRO == alpine ]] && libc=musl
  case "$OS:$ARCH" in
    Linux:x86_64)  UV_T="x86_64-unknown-linux-$libc" ;;
    Linux:aarch64) UV_T="aarch64-unknown-linux-$libc" ;;
    Linux:armv7l)  UV_T="armv7-unknown-linux-${libc}eabihf" ;;
    Linux:armv6l)  UV_T="arm-unknown-linux-${libc}eabihf" ;;
    Linux:i686)    UV_T="i686-unknown-linux-$libc" ;;
    Darwin:arm64)  UV_T="aarch64-apple-darwin" ;;
    Darwin:x86_64) UV_T="x86_64-apple-darwin" ;;
    *) fail "No standalone Python for $OS/$ARCH. Install Python ${MIN_PY_TEXT}+ yourself, then re-run." ;;
  esac
  # uv's official release archive from GitHub (no `curl | sh`); it then
  # fetches a standalone CPython build, also from GitHub.
  get_uv() { curl -fsSL "https://github.com/astral-sh/uv/releases/latest/download/uv-$UV_T.tar.gz" \
             | tar -xz -C "$TOOLS/uv" --strip-components=1; }
  run "Downloading uv (Python installer)" get_uv || fail "Couldn't download uv. Install Python ${MIN_PY_TEXT}+ yourself, then re-run."
  run "Downloading Python $PY_WANT" env UV_PYTHON_INSTALL_DIR="$TOOLS/python" "$TOOLS/uv/uv" python install "$PY_WANT" \
    || fail "Couldn't download Python $PY_WANT. Install Python ${MIN_PY_TEXT}+ yourself, then re-run."
  PY="$(env UV_PYTHON_INSTALL_DIR="$TOOLS/python" "$TOOLS/uv/uv" python find "$PY_WANT" 2>/dev/null || find_python || true)"
  [[ -n $PY ]] || fail "Python $PY_WANT was downloaded but couldn't be found."
fi
PYV="$("$PY" -c 'import sys;print("%d.%d.%d"%sys.version_info[:3])')"
ok "Python $PYV ${D}($PY)${R}"
if ! has_venv "$PY"; then
  # Debian/Ubuntu split venv/ensurepip into its own package
  short="${PYV%.*}"
  case "$PM" in
    apt-get) run "Installing python$short-venv" pkg_install "python$short-venv" || run "Installing python3-venv" pkg_install python3-venv || true ;;
    apk) run "Installing py3-pip" pkg_install py3-pip || true ;;
    *) # intentional word-split: a space-separated package list
       # shellcheck disable=SC2046
       run "Installing pip/venv support" pkg_install $(pkgs_for python) || true ;;
  esac
  has_venv "$PY" || fail "Python's venv module is missing. Install it (e.g. sudo apt install python$short-venv) and re-run."
fi
case "$ARCH" in armv6l|armv7l|i686) NEED_BUILD=1 ;; *) NEED_BUILD=0 ;; esac
[[ $DISTRO == alpine ]] && NEED_BUILD=1   # musl: some wheels must be compiled
if [[ $NEED_BUILD == 1 && -n $PM && $HAVE_ROOT == 1 ]]; then
  install_feature_pkgs build "Build tools (needed on $ARCH for some packages)" || true
fi

# Installs Tailscale (when it is missing) and joins this device to the person's Tailscale network with an auth key, so a Nexus at home and
# its nodes elsewhere can reach each other without any port forwarding. $1: the name to show in the Tailscale admin page.
tailscale_up() {
  local default_name="$1"
  step "Tailscale"
  if ! command -v tailscale >/dev/null 2>&1; then
    if [[ $OS == Linux ]]; then
      info "Installing Tailscale from its own package repository (tailscale.com)"
      if command -v curl >/dev/null 2>&1; then run "Installing Tailscale" bash -c 'curl -fsSL https://tailscale.com/install.sh | '"${SUDO:+sudo }"'sh' || warn "Tailscale couldn't be installed - see $LOG"
      else warn "curl is needed to install Tailscale"; fi
    else warn "Install Tailscale from tailscale.com/download, then run this again"; fi
  fi
  if command -v tailscale >/dev/null 2>&1; then
    local host file; host="$(hostname -s 2>/dev/null | tr -cd 'A-Za-z0-9-' | cut -c1-40)"
    file="$(mktemp)"; chmod 600 "$file"; printf '%s' "$OPT_TSKEY" >"$file"            # (a file, so the key never shows in the process list)
    if as_root tailscale up --auth-key="file:$file" --hostname="${host:-$default_name}" --accept-dns=false >>"$LOG" 2>&1; then
      ok "This device is on your Tailscale network ($(tailscale ip -4 2>/dev/null | head -n1))"
    else warn "Tailscale didn't accept the key (it may be expired or already used) - make a new one and run this again"; fi
    rm -f "$file"
  fi
  OPT_TSKEY=""
}

# ── a node: packages, joining, the service — and nothing else ─────────
if [[ $ROLE == node ]]; then
  step "Node packages"
  [[ -x "$VENV/bin/python" ]] || run "Creating a private Python environment (.venv)" "$PY" -m venv "$VENV" || fail "Couldn't create .venv"
  VPY="$VENV/bin/python"
  run "Updating pip" "$VPY" -m pip install --disable-pip-version-check -q --upgrade pip || warn "Couldn't update pip — continuing"
  run "Installing the node's packages" "$VPY" -m pip install --disable-pip-version-check -q -r "$SETUP_DIR/requirements-node.txt" \
    || fail "Installing Python packages failed — see $LOG"
  # optional: without it the node does everything except make thumbnails for the Nexus
  run "Installing the picture library" "$VPY" -m pip install --disable-pip-version-check -q "Pillow>=10.0"     || warn "Pillow couldn't be installed, so this node can't do heavy work"
  if [[ $OS == Linux ]]; then
    if ! id "$NODE_USER" >/dev/null 2>&1; then
      useradd --system --user-group --home-dir "$NODE_DIR" --no-create-home --shell /usr/sbin/nologin "$NODE_USER" >>"$LOG" 2>&1 \
        || { addgroup -S "$NODE_USER" && adduser -S -D -H -h "$NODE_DIR" -s /sbin/nologin -G "$NODE_USER" "$NODE_USER"; } >>"$LOG" 2>&1 \
        || fail "Couldn't create the $NODE_USER user"
    fi
    chown -R "$NODE_USER:$(id -gn "$NODE_USER")" "$NODE_DIR"          # its own folder, so it can update itself
    ok "Runs as its own user ${B}$NODE_USER${R}"
    WRAPPER="$(mktemp)"
    cat >"$WRAPPER" <<EOF
#!/bin/sh
# runs as the node's own user, never as root
[ "\$(id -u)" = 0 ] || exec sudo "\$0" "\$@"      # (without sudo: become root first)
if [ "\${1:-}" = apps ]; then          # the one thing here done as root: say which Nexus the app helper obeys
  [ -x "$APPS_DIR/run" ] || { echo "Install Docker, then run the node installer again."; exit 1; }
  case "\${2:-}" in
    files) "$APPS_DIR/run" files; exit ;;
    on)  shift 2; "$APPS_DIR/run" trust "$VOIDOS_DIR/settings/hive-node/node.json" "\$@" && systemctl enable --now $NODE_SERVICE-apps && systemctl restart $NODE_SERVICE; exit ;;
    off) systemctl disable --now $NODE_SERVICE-apps; rm -f /etc/voidos-node/apps.json /run/voidos-node-apps.sock; systemctl restart $NODE_SERVICE; exit ;;
    *)   echo "usage: voidos-node apps on [--key KEY] | off | files"; exit 2 ;;
  esac
fi
if [ "\${1:-}" = scripts ]; then       # as root: say which Nexus the script runner obeys
  [ -x "$SCRIPTS_DIR/run" ] || { echo "This device can't run scripts (it needs systemd and Python 3.10 or newer). Run the node installer again."; exit 1; }
  case "\${2:-}" in
    on)  shift 2; "$SCRIPTS_DIR/run" trust "$VOIDOS_DIR/settings/hive-node/node.json" "\$@" && systemctl enable --now $NODE_SERVICE-scripts.socket && systemctl restart $NODE_SERVICE; exit ;;
    off) systemctl disable --now $NODE_SERVICE-scripts.socket $NODE_SERVICE-scripts; rm -f /etc/voidos-node/scripts.json; systemctl restart $NODE_SERVICE; exit ;;
    *)   echo "usage: voidos-node scripts on [--key KEY] | off"; exit 2 ;;
  esac
fi
if [ "\${1:-}" = terminal ]; then      # as root: whether the Nexus may open a terminal here
  [ -x "$SHELL_DIR/run" ] || { echo "This device can't offer a terminal (it needs systemd). Run the node installer again."; exit 1; }
  case "\${2:-}" in
    on)  rm -f $SHELL_OFF; "$SHELL_DIR/run" trust "$VOIDOS_DIR/settings/hive-node/node.json" && systemctl enable $NODE_SERVICE-shell && systemctl restart $NODE_SERVICE-shell $NODE_SERVICE; exit ;;
    off) mkdir -p /etc/voidos-node; : >$SHELL_OFF; systemctl disable --now $NODE_SERVICE-shell; rm -f /etc/voidos-node/shell.json /run/voidos-node-shell.sock; systemctl restart $NODE_SERVICE; exit ;;
    *)   echo "usage: voidos-node terminal on | off"; exit 2 ;;
  esac
fi
if [ "\${1:-}" = join ] || [ "\${1:-}" = leave ]; then      # which Nexus may open a terminal follows which Hive this is in
  cd "$VOIDOS_DIR" || exit 1
  if command -v runuser >/dev/null 2>&1; then runuser -u $NODE_USER -- "$VPY" voidos.py node "\$@" || exit
  else sudo -u $NODE_USER "$VPY" voidos.py node "\$@" || exit; fi
  if [ "\$1" = leave ]; then rm -f /etc/voidos-node/shell.json
  elif [ -x "$SHELL_DIR/run" ] && [ ! -f $SHELL_OFF ]; then
    "$SHELL_DIR/run" trust "$VOIDOS_DIR/settings/hive-node/node.json" && systemctl enable $NODE_SERVICE-shell && systemctl restart $NODE_SERVICE-shell
  fi
  systemctl restart $NODE_SERVICE; exit
fi
if [ "\${1:-}" = helpers ]; then       # as root: say which Nexus may update this device's helpers
  [ -x "$UPDATER_DIR/run" ] || { echo "This device can't update its helpers remotely (it needs systemd and a helper). Run the node installer again."; exit 1; }
  case "\${2:-}" in
    on)  shift 2; "$UPDATER_DIR/run" trust "$VOIDOS_DIR/settings/hive-node/node.json" "\$@" && systemctl enable $NODE_SERVICE-helpers && systemctl restart $NODE_SERVICE-helpers $NODE_SERVICE; exit ;;
    off) systemctl disable --now $NODE_SERVICE-helpers; rm -f /etc/voidos-node/helpers.json /run/voidos-node-helpers/run.sock; systemctl restart $NODE_SERVICE; exit ;;
    *)   echo "usage: voidos-node helpers on [--key KEY] | off"; exit 2 ;;
  esac
fi
cd "$VOIDOS_DIR" || exit 1
command -v runuser >/dev/null 2>&1 && exec runuser -u $NODE_USER -- "$VPY" voidos.py node "\$@"
command -v sudo >/dev/null 2>&1 && exec sudo -u $NODE_USER "$VPY" voidos.py node "\$@"
exec su -s /bin/sh $NODE_USER -c 'exec "\$0" voidos.py node "\$@"' "$VPY" "\$@"
EOF
    install -m 0755 "$WRAPPER" /usr/local/bin/voidos-node && ok "Installed the ${B}voidos-node${R} command"
    rm -f "$WRAPPER"
  fi
  # a watchdog asks a node "are you alive?" on port 7779 (open only while one is set to)
  if command -v ufw >/dev/null 2>&1 && as_root ufw status 2>/dev/null | grep -q "^Status: active"; then
    if as_root ufw allow 7779/tcp >>"$LOG" 2>&1; then ok "Firewall (ufw): watchdogs can reach this node"
    else warn "Open port 7779 (TCP) in the firewall so watchdogs can reach this node"; fi
  elif command -v firewall-cmd >/dev/null 2>&1 && as_root firewall-cmd --state >/dev/null 2>&1; then
    if { as_root firewall-cmd --permanent --add-port=7779/tcp && as_root firewall-cmd --reload; } >>"$LOG" 2>&1; then ok "Firewall (firewalld): watchdogs can reach this node"
    else warn "Open port 7779 (TCP) in the firewall so watchdogs can reach this node"; fi
  fi
  NODE_AS=""
  if [[ $OS == Linux ]]; then NODE_AS=as_node; cd "$VOIDOS_DIR"; fi
  run "Checking the node program starts" $NODE_AS "$VPY" "$VOIDOS_DIR/voidos.py" node selftest || fail "The node program doesn't start — see $LOG"
  [[ $OS == Linux ]] && cd /      # nothing below runs as root from a folder the node program can write to
  if [[ $OS == Linux ]]; then rm -rf "${NODE_DIR:?}/.venv.old" "${NODE_DIR:?}/.tools.old"; node_apps_install; node_scripts_install; node_shell_install; node_updater_install; fi

  [[ -n $OPT_TSKEY ]] && tailscale_up voidos-node

  step "Joining the Hive"
  JOINED=0
  if $NODE_AS "$VPY" "$VOIDOS_DIR/voidos.py" node status >/dev/null 2>&1; then ok "Already part of a Hive"; JOINED=1
  elif [[ -n $OPT_JOIN ]]; then
    if $NODE_AS "$VPY" "$VOIDOS_DIR/voidos.py" node join "$OPT_JOIN"; then JOINED=1; else warn "Not joined yet — make a new code on the Nexus and join again"; fi
  else info "Not joined yet"; fi
  if [[ $JOINED == 1 && $OS == Linux ]]; then node_shell_on
  elif [[ $JOINED == 1 && $OS == Darwin && ! -f /etc/voidos-node/shell.off ]]; then
    info "A terminal from your Nexus runs as root here: macOS asks for your password"
    sudo bash "$SETUP_DIR/node-terminal-mac.sh" on || warn "The terminal was not set up. Later: sudo scripts/node-terminal-mac.sh on"
  fi

  step "Start on boot"
  if [[ $NO_SERVICE == 1 ]]; then info "Skipped (--no-service)"
  elif [[ $OS == Darwin ]]; then
    PL="$HOME/Library/LaunchAgents/com.voidos.node.plist"; mkdir -p "$(dirname "$PL")"
    cat >"$PL" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>com.voidos.node</string>
  <key>ProgramArguments</key><array><string>$VPY</string><string>$VOIDOS_DIR/voidos.py</string><string>node</string><string>run</string></array>
  <key>WorkingDirectory</key><string>$VOIDOS_DIR</string>
  <key>RunAtLoad</key><true/><key>KeepAlive</key><true/>
  <key>EnvironmentVariables</key><dict><key>VOIDOS_SERVICE</key><string>1</string></dict>
</dict></plist>
EOF
    launchctl unload "$PL" 2>/dev/null || true
    [[ $NO_START == 1 ]] || launchctl load "$PL" 2>>"$LOG" || warn "The node didn't start"
    ok "Starts when you log in"
  elif [[ $HAS_SYSTEMD == 0 ]]; then warn "systemd isn't running here — keep the node running with:  voidos-node run"
  else
    cat >"/etc/systemd/system/$NODE_SERVICE.service" <<EOF
[Unit]
Description=Void OS node (Hive Network)
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=$NODE_USER
WorkingDirectory=$VOIDOS_DIR
ExecStart="$VPY" "$VOIDOS_DIR/voidos.py" node run
Restart=always
RestartSec=5
# The node program is small and must never lag: it gets the processor and the disk ahead of everything else on the device
# (the apps it runs are not slowed by it: it mostly sleeps), and the system's out-of-memory killer picks anything else first.
Nice=-5
CPUWeight=300
IOWeight=300
OOMScoreAdjust=-800
NoNewPrivileges=true
ProtectSystem=full
ProtectHome=true
PrivateTmp=true
Environment=PYTHONUNBUFFERED=1

[Install]
WantedBy=multi-user.target
EOF
    systemctl daemon-reload
    if systemctl enable "$NODE_SERVICE" >>"$LOG" 2>&1; then ok "Installed the ${B}$NODE_SERVICE${R} service ${D}(starts on boot)${R}"; else warn "Couldn't enable the service"; fi
    if [[ $NO_START == 0 ]]; then
      if systemctl restart "$NODE_SERVICE"; then ok "Node is running"; else warn "The node didn't start — see: journalctl -u $NODE_SERVICE"; fi
    fi
  fi

  keep_asking_for_address
  CMD="voidos-node"; [[ $OS == Darwin ]] && CMD="\"$VPY\" \"$VOIDOS_DIR/voidos.py\" node"
  printf '\n'
  if [[ $JOINED == 1 ]]; then printf '  %s\n' "${G}${B}${OK} This device is a node of your Hive${R}"
  else
    printf '  %s\n' "${P}${B}The node is installed but has not joined yet.${R}"
    printf '  %s\n' "On the Nexus: Nodes → Add node, then here:  ${C}$CMD join <code>${R}"
  fi
  printf '  %s\n' "${D}Check it with  ${R}$CMD status${D}   ·   recent messages:  ${R}$CMD logs"
  if [[ -n ${SOURCE_DIR:-} && $SOURCE_DIR != "$VOIDOS_DIR" ]]; then printf '  %s\n' "${D}Keep the copy in $SOURCE_DIR: removing the node later is  sudo bash scripts/install.sh --uninstall  there.${R}"; fi
  if [[ ${#WARNINGS[@]} -gt 0 ]]; then for w in "${WARNINGS[@]}"; do printf '  %s %s\n' "${Y}${WARN}${R}" "$w"; done; fi
  printf '\n'
  trap - EXIT; exit 0
fi

# ── 3. Python packages ────────────────────────────────────────────────
step "Void OS packages"
if [[ -x "$VENV/bin/python" ]] && ! "$VENV/bin/python" -c 'import sys; sys.exit(0 if sys.version_info >= (3,10) else 1)' 2>/dev/null; then
  info "Existing .venv uses an old Python — rebuilding it"; rm -rf "$VENV"
fi
if [[ ! -x "$VENV/bin/python" ]]; then
  run "Creating a private Python environment (.venv)" as_user "$PY" -m venv "$VENV" || fail "Couldn't create .venv"
else
  ok "Python environment (.venv) already exists"
fi
VPY="$VENV/bin/python"
run "Updating pip" as_user "$VPY" -m pip install --disable-pip-version-check -q --upgrade pip setuptools wheel || warn "Couldn't update pip — continuing with the bundled one"
run "Installing requirements (Flask, Docker SDK, Gunicorn...)" \
  as_user "$VPY" -m pip install --disable-pip-version-check -q -r "$VOIDOS_DIR/requirements.txt" \
  || fail "Installing Python packages failed — see $LOG"
as_user "$VPY" -c 'import flask, psutil, docker, yaml, flask_sock, dotenv' 2>>"$LOG" && ok "Packages verified" || fail "Packages installed but can't be imported — see $LOG"
as_user "$VPY" "$HELPER" mark-requirements 2>>"$LOG" || true

# ── 4. System features ───────────────────────────────────────────────
step "System features"
any=0
if [[ $F_docker == 1 ]]; then any=1
  if command -v docker >/dev/null 2>&1; then ok "Docker already installed ${D}($(docker --version 2>/dev/null | cut -d, -f1))${R}"
  elif [[ $OS == Darwin ]]; then warn "Docker: install Docker Desktop from https://docker.com/products/docker-desktop"
  elif [[ $HAVE_ROOT == 1 ]]; then
    case "$PM" in
      pacman) run "Installing Docker" pkg_install docker docker-compose || warn "Docker install failed" ;;
      zypper) run "Installing Docker" pkg_install docker docker-compose || warn "Docker install failed" ;;
      apk)    run "Installing Docker" pkg_install docker docker-cli-compose || warn "Docker install failed" ;;
      *) get_docker() { curl -fsSL https://get.docker.com | as_root sh; }
         run "Installing Docker (official get.docker.com script)" get_docker || warn "Docker install failed — see https://docs.docker.com/engine/install/" ;;
    esac
  else warn "Docker: needs sudo to install"; fi
  if command -v docker >/dev/null 2>&1 && [[ $OS == Linux && $HAVE_ROOT == 1 ]]; then
    if [[ $HAS_SYSTEMD == 1 ]]; then as_root systemctl enable --now docker >>"$LOG" 2>&1 || true; fi
    if [[ $RUN_USER != root ]] && ! id -nG "$RUN_USER" | grep -qw docker; then
      as_root groupadd -f docker >>"$LOG" 2>&1 || true
      as_root usermod -aG docker "$RUN_USER" && ok "Added $RUN_USER to the docker group"
    fi
    docker compose version >/dev/null 2>&1 || as_root docker compose version >/dev/null 2>&1 \
      || warn "Docker Compose v2 ('docker compose') not found — the App Store needs it"
  fi
fi
if [[ $F_storage == 1 && $OS == Linux ]]; then any=1; install_feature_pkgs storage "USB & network-share tools" || true; fi
if [[ $F_office == 1 && $OS == Linux ]]; then any=1; install_feature_pkgs office "LibreOffice (document previews)" || true; fi
if [[ $F_media == 1 ]]; then any=1
  if command -v ffmpeg >/dev/null 2>&1 && [[ $OS == Darwin ]]; then ok "FFmpeg already installed"
  else install_feature_pkgs media "FFmpeg (video conversion, voice)" || true; fi
fi
if [[ $F_intercom == 1 && $OS == Linux ]]; then any=1
  install_feature_pkgs intercom "Bluetooth & PipeWire" || true
  [[ $HAS_SYSTEMD == 1 && $HAVE_ROOT == 1 ]] && as_root systemctl enable --now bluetooth >>"$LOG" 2>&1 || true
  # PipeWire runs in the user's session; without lingering it only exists while someone is logged in,
  # so a headless server would have no audio after a reboot.
  [[ $HAS_SYSTEMD == 1 && $HAVE_ROOT == 1 && $RUN_USER != root ]] && as_root loginctl enable-linger "$RUN_USER" >>"$LOG" 2>&1 || true
fi
if [[ $F_tunnel == 1 ]]; then any=1
  if command -v cloudflared >/dev/null 2>&1; then ok "cloudflared already installed"
  elif [[ $OS == Darwin ]]; then run "Installing cloudflared" pkg_install cloudflared || warn "cloudflared install failed"
  elif [[ -n $CF_ARCH && $HAVE_ROOT == 1 ]]; then
    get_cf() { curl -fsSL -o "$TOOLS/cloudflared" "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-$CF_ARCH" \
               && as_root install -m 0755 "$TOOLS/cloudflared" /usr/local/bin/cloudflared && rm -f "$TOOLS/cloudflared"; }
    mkdir -p "$TOOLS"; run "Installing cloudflared ($CF_ARCH)" get_cf || warn "cloudflared install failed"
  else warn "cloudflared: install it from https://github.com/cloudflare/cloudflared/releases"; fi
  # Node (npx) is only used to keep a Cloudflare Worker pointed at a changing Quick Tunnel address
  if [[ $OS == Linux && $HAVE_ROOT == 1 ]] && ! command -v npx >/dev/null 2>&1; then
    install_feature_pkgs node "Node.js (for the optional Cloudflare Worker sync)" || true
  fi
fi
if [[ $F_sync == 1 ]]; then any=1
  rcv=$(rclone version 2>/dev/null | head -1 | grep -oE '[0-9]+\.[0-9]+' | head -1 || true)
  if [[ -n $rcv ]] && awk -v v="$rcv" 'BEGIN{split(v,a,".");exit !(a[1]>1||(a[1]==1&&a[2]>=58))}'; then ok "rclone $rcv already installed"
  elif [[ $OS == Darwin ]]; then run "Installing rclone" pkg_install rclone || warn "rclone install failed"
  elif [[ $HAVE_ROOT == 1 ]]; then
    # distro packages are often older than 1.58, which bisync needs
    get_rclone() { curl -fsSL https://rclone.org/install.sh | as_root bash; }
    run "Installing rclone (official script)" get_rclone || warn "rclone install failed"
  else warn "rclone: needs sudo to install"; fi
fi
if [[ $F_mount == 1 && $OS == Linux && $RUN_USER != root && $HAVE_ROOT == 1 ]]; then any=1
  MNT=$(command -v mount); UMNT=$(command -v umount)
  # also the drive checkers (safe automatic modes only), so a drive left dirty by a power cut can be repaired
  FSCK_LIST=""
  for t in e2fsck fsck.vfat dosfsck fsck.fat fsck.exfat exfatfsck ntfsfix; do
    p=$(command -v "$t" 2>/dev/null || true); [[ -n $p ]] && FSCK_LIST="$FSCK_LIST, $p"
  done
  rule="$RUN_USER ALL=(root) NOPASSWD: $MNT, $UMNT$FSCK_LIST"
  if echo "$rule" | as_root tee /etc/sudoers.d/voidos-mount >/dev/null && as_root chmod 0440 /etc/sudoers.d/voidos-mount \
     && as_root visudo -cf /etc/sudoers.d/voidos-mount >>"$LOG" 2>&1; then ok "Password-less mount and drive repair allowed for $RUN_USER"
  else as_root rm -f /etc/sudoers.d/voidos-mount; warn "Couldn't add the sudo rule for mounting"; fi
fi
[[ $any == 0 ]] && info "No optional features selected"

# ── 5. Configuration ─────────────────────────────────────────────────
step "Configuration"
H() { as_user "$VPY" "$HELPER" "$@"; }
created=$(H env-init)
if [[ $created == created ]]; then ok "Created .env from .env.example (every setting, with its default)"
else
  ok "Keeping your existing .env"
  added=$(H env-sync 2>>"$LOG" || echo 0)
  [[ ${added:-0} -gt 0 ]] && ok "Added $added new setting(s) to .env, commented out with their defaults"
fi
[[ $(H ensure-secret) == generated ]] && ok "Generated a new secret key" || ok "Secret key already set"
PORT="${OPT_PORT:-$(H env-get VOID_PORT)}"; PORT="${PORT:-7777}"
if [[ $created == created || -n $OPT_PORT ]]; then
  [[ -z $OPT_PORT ]] && PORT=$(ask_val "Web port" "$PORT")
  while ! H port-free "$PORT" && ! (curl -fsS --max-time 2 "http://127.0.0.1:$PORT/api/health" 2>/dev/null | grep -q '"ok"'); do
    warn "Port $PORT is already in use by another program"
    [[ $ASSUME_YES == 1 || ! -t 0 ]] && { PORT=$((PORT+1)); continue; }
    PORT=$(ask_val "Choose another port" "$((PORT+1))")
  done
  H env-set VOID_PORT "$PORT"
fi
ok "Port ${B}$PORT${R}"
ROOT_CUR="$(H env-get VOID_FILE_ROOT)"
if [[ -n $OPT_ROOT ]]; then FILE_ROOT="$OPT_ROOT"
elif [[ $created == created || -z $ROOT_CUR ]]; then
  FILE_ROOT=$(ask_val "Folder for your files (shown in the Files tab)" "$RUN_HOME/voidos-files")
else FILE_ROOT="$ROOT_CUR"; fi
FILE_ROOT="${FILE_ROOT/#\~/$RUN_HOME}"
if [[ ! -d $FILE_ROOT ]]; then
  if mkdir -p "$FILE_ROOT" 2>/dev/null || as_root mkdir -p "$FILE_ROOT"; then ok "Created $FILE_ROOT"; else fail "Couldn't create $FILE_ROOT"; fi
  [[ $RUN_USER != root ]] && as_root chown "$RUN_USER:$RUN_GROUP" "$FILE_ROOT" 2>/dev/null || true
fi
as_user test -w "$FILE_ROOT" || warn "$RUN_USER can't write to $FILE_ROOT — fix its permissions, or Void OS can't save files there"
H env-set VOID_FILE_ROOT "$FILE_ROOT"
ok "Files folder ${B}$FILE_ROOT${R}"
[[ $TUNNEL_ENABLE == 1 && $created == created ]] && H env-set VOID_CLOUDFLARE_TUNNEL true && ok "Cloudflare Tunnel switched on"
if [[ $ROLE == nexus || $ROLE == standalone ]]; then
  H env-set VOID_ROLE "$ROLE"
  rm -f "$VOIDOS_DIR/settings/hive/role.json"      # the choice made now wins over an earlier one on the Nodes page
fi
# a standby is a server that may become the Nexus: its devices must be able to reach it then
[[ -f "$VOIDOS_DIR/settings/hive-node/standby-state.json" ]] && STANDBY=1
if [[ $ROLE == nexus || $STANDBY == 1 ]]; then
  HIVE_PORT="$(H env-get VOID_HIVE_PORT)"; HIVE_PORT="${HIVE_PORT:-7778}"
  if [[ $ROLE == nexus ]]; then ok "Nexus — nodes connect to port ${B}$HIVE_PORT${R}"
  else ok "Standby Nexus — if this server takes over, nodes connect to port ${B}$HIVE_PORT${R}"; fi
  # UDP on the same port lets a node find the Nexus again after its address changes
  if command -v ufw >/dev/null 2>&1 && as_root ufw status 2>/dev/null | grep -q "^Status: active"; then
    if { as_root ufw allow "$HIVE_PORT/tcp" && as_root ufw allow "$HIVE_PORT/udp"; } >>"$LOG" 2>&1; then ok "Firewall (ufw): opened the Hive port"
    else warn "Open port $HIVE_PORT (TCP and UDP) in the firewall"; fi
  elif command -v firewall-cmd >/dev/null 2>&1 && as_root firewall-cmd --state >/dev/null 2>&1; then
    if { as_root firewall-cmd --permanent --add-port="$HIVE_PORT/tcp" && as_root firewall-cmd --permanent --add-port="$HIVE_PORT/udp" \
         && as_root firewall-cmd --reload; } >>"$LOG" 2>&1; then ok "Firewall (firewalld): opened the Hive port"
    else warn "Open port $HIVE_PORT (TCP and UDP) in the firewall"; fi
  fi
fi
# a Nexus (or a standby) on Tailscale: nodes far away reach it by its Tailscale address, which every join code then carries
[[ -n $OPT_TSKEY && ( $ROLE == nexus || $STANDBY == 1 ) ]] && tailscale_up voidos-nexus
# The installing user owns the app folder's runtime data (installs via sudo)
if [[ $EUID == 0 && $RUN_USER != root ]]; then chown -R "$RUN_USER:$RUN_GROUP" "$VENV" "$VOIDOS_DIR/.env" "$LOG" 2>/dev/null || true; fi

# ── 6. Start on boot ─────────────────────────────────────────────────
step "Start on boot"
SERVICE_OK=0
if [[ $NO_SERVICE == 1 ]]; then info "Skipped (--no-service)"
elif [[ $OS == Darwin ]]; then
  PL="$HOME/Library/LaunchAgents/com.voidos.server.plist"; mkdir -p "$(dirname "$PL")"
  cat >"$PL" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>com.voidos.server</string>
  <key>ProgramArguments</key><array><string>$VPY</string><string>$VOIDOS_DIR/voidos.py</string></array>
  <key>WorkingDirectory</key><string>$VOIDOS_DIR</string>
  <key>EnvironmentVariables</key><dict><key>PYTHONUNBUFFERED</key><string>1</string></dict>
  <key>RunAtLoad</key><true/><key>KeepAlive</key><true/>
  <key>StandardOutPath</key><string>$VOIDOS_DIR/voidos.log</string>
  <key>StandardErrorPath</key><string>$VOIDOS_DIR/voidos.log</string>
</dict></plist>
EOF
  launchctl unload "$PL" 2>/dev/null || true
  [[ $NO_START == 1 ]] || launchctl load "$PL" 2>>"$LOG" || true
  ok "Starts when you log in ${D}(launchd: com.voidos.server)${R}"; SERVICE_OK=1
elif [[ $HAS_SYSTEMD == 0 ]]; then warn "systemd isn't running here — start Void OS manually (see below)"
elif [[ $HAVE_ROOT == 0 ]]; then warn "Setting up the service needs sudo — skipped"
else
  # Restart=always (not on-failure): the in-app "Restart Void OS" button
  # exits with code 0 and relies on the service manager to start it again.
  # No EnvironmentFile=: voidos.py reads .env itself, and systemd's parser
  # would mangle the inline "# comments" .env uses (see README).
  UNIT=$(cat <<EOF
[Unit]
Description=Void OS home server
Documentation=https://github.com/Ishaan1313/voidos-releases
After=network-online.target docker.service
Wants=network-online.target

[Service]
Type=simple
User=$RUN_USER
Group=$RUN_GROUP
WorkingDirectory=$VOIDOS_DIR
ExecStart="$VPY" "$VOIDOS_DIR/voidos.py"
Restart=always
RestartSec=3
Environment=PYTHONUNBUFFERED=1

[Install]
WantedBy=multi-user.target
EOF
)
  echo "$UNIT" | as_root tee "/etc/systemd/system/$SERVICE.service" >/dev/null
  as_root systemctl daemon-reload
  if as_root systemctl enable "$SERVICE" >>"$LOG" 2>&1; then ok "Installed the ${B}$SERVICE${R} service ${D}(starts on boot)${R}"; SERVICE_OK=1
  else warn "Couldn't enable the $SERVICE service"; fi
fi

keep_asking_for_address

# The 'voidos' command: start, stop, restart, status, logs. Works with the service (systemd), a login
# item (launchd) or, with neither, a plain background process.
CTL=""
install_ctl() {
  local src="$SETUP_DIR/voidos-ctl.sh" body tmp dest
  [[ -f $src ]] || { warn "voidos-ctl.sh is missing — the 'voidos' command wasn't installed"; return 1; }
  body=$(<"$src")
  body=${body//__VOIDOS_DIR__/"$VOIDOS_DIR"}
  body=${body//__SERVICE__/"$SERVICE"}
  mkdir -p "$TOOLS"; tmp="$TOOLS/voidos.ctl"
  printf '%s\n' "$body" >"$tmp"; chmod 755 "$tmp"
  if [[ $HAVE_ROOT == 1 ]] && as_root install -m 0755 "$tmp" /usr/local/bin/voidos >>"$LOG" 2>&1; then
    CTL=/usr/local/bin/voidos
  else
    dest="$RUN_HOME/.local/bin"
    if as_user mkdir -p "$dest" && as_user install -m 0755 "$tmp" "$dest/voidos" >>"$LOG" 2>&1; then CTL="$dest/voidos"; fi
  fi
  rm -f "$tmp"
  [[ -n $CTL ]]
}
if install_ctl; then ok "Installed the ${B}voidos${R} command ${D}($CTL)${R}"; else warn "Couldn't install the voidos command"; fi

# ── 7. Start ─────────────────────────────────────────────────────────
step "Starting Void OS"
STARTED=0
if [[ $NO_START == 1 ]]; then info "Skipped (--no-start)"
elif [[ $SERVICE_OK == 1 && $OS == Linux ]]; then
  as_root systemctl restart "$SERVICE"
  if run "Waiting for Void OS to answer" H wait-health "$PORT" 60; then STARTED=1
  else warn "Void OS didn't come up — see: ${CTL:-voidos} logs 50"; fi
elif [[ $SERVICE_OK == 1 ]]; then
  run "Waiting for Void OS to answer" H wait-health "$PORT" 60 && STARTED=1 || warn "Void OS didn't come up — see: ${CTL:-voidos} logs 50"
else
  info "Start it with:  ${C}cd \"$VOIDOS_DIR\" && .venv/bin/python voidos.py${R}"
fi

# ── done ──────────────────────────────────────────────────────────────
IPS="$(H lan-ips 2>/dev/null || true)"
line() { printf '  %s\n' "$*"; }
rule() { local n=$((COLS-4)) s=""; local ch="─"; [[ $UTF8 == 1 ]] || ch="-"; for ((i=0;i<n;i++)); do s+="$ch"; done; printf '  %s\n' "${P2}$s${R}"; }
printf '\n'; rule
if [[ $STARTED == 1 ]]; then line "${G}${B}${OK} Void OS is running${R}"; else line "${P}${B}Void OS is installed${R}"; fi
rule
line "Open it in a browser:"
line "   ${C}${B}http://localhost:$PORT${R}"
for ip in $IPS; do line "   ${C}http://$ip:$PORT${R}   ${D}from other devices on your network${R}"; done
printf '\n'
line "${B}First visit:${R} create your account — the first one becomes the Super User."
line "${D}From outside your network (a public server or a tunnel) it asks for a code: ${R}${C}voidos setup-code${R}"
[[ $ROLE == nexus ]] && line "${B}Add nodes:${R} sign in as the Super User and open ${B}Nodes${R} → ${B}Add node${R}."
if [[ $F_docker == 1 && $RUN_USER != root && $OS == Linux ]] && ! id -nG "$(id -un)" | grep -qw docker; then
  line "${D}Docker in your own terminal needs a fresh login (the group was just added).${R}"
fi
printf '\n'
if [[ -n $CTL ]]; then
  line "${B}Control it${R} with the ${C}voidos${R} command:"
  line "   ${C}voidos start${R}  ${C}voidos stop${R}  ${C}voidos restart${R}  ${C}voidos status${R}  ${C}voidos logs${R}"
  [[ $CTL != /usr/local/bin/voidos ]] && line "   ${D}(installed in ${CTL%/*} — add it to your PATH if 'voidos' isn't found)${R}"
elif [[ $SERVICE_OK == 1 && $OS == Linux ]]; then
  line "${D}Status   ${R}sudo systemctl status $SERVICE"
  line "${D}Logs     ${R}${CTL:-voidos} logs"
  line "${D}Restart  ${R}sudo systemctl restart $SERVICE"
fi
line "${D}Settings ${R}$VOIDOS_DIR/.env ${D}(see \"scripts/.env.example\" for every option)${R}"
line "${D}Update   ${R}Settings → Updates in Void OS (or replace the files and re-run this installer)"
line "${D}Remove   ${R}bash \"scripts/install.sh\" --uninstall"
if [[ ${#WARNINGS[@]} -gt 0 ]]; then
  printf '\n  %s\n' "${Y}${B}Worth checking:${R}"
  for w in "${WARNINGS[@]}"; do line "${Y}${WARN}${R} $w"; done
fi
rule; printf '\n'
trap - EXIT
