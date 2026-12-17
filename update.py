#!/usr/bin/env python3
# Void OS - Copyright (c) 2026 Ishaan Patil | corruptedarc. All rights reserved.
# Free to use as-is for personal, educational and non-commercial purposes. No modification and no redistribution of modified copies. See the LICENSE file.
"""
Void OS: update an install from the command line, without the in-app updater.

For installs whose own updater is broken (1.0.0 to 1.0.3 fail with "HTTP Error 415: Unsupported Media
Type" when you press Install). Safe to run on any version; it only touches Void OS's program files and
never your .env, accounts, files or any other data.

  Linux / macOS / Raspberry Pi:
    curl -fsSL https://raw.githubusercontent.com/Ishaan1313/voidos-releases/main/update.py | ~/voidos/.venv/bin/python -

  Windows (PowerShell):
    irm https://raw.githubusercontent.com/Ishaan1313/voidos-releases/main/update.py | & "$env:USERPROFILE\\voidos\\.venv\\Scripts\\python.exe" -

  Another folder:  set VOIDOS_DIR first (the folder that contains voidos.py).
  Options (after "-"):  --check  only say what is available      --yes  don't ask      --version X  that release

What it does: finds the install, downloads the newest GitHub release, checks its SHA-256 and that the
VERSION inside matches the tag, backs up the current program files, swaps in the new ones, installs the
new Python packages, and tells you how to restart. If anything fails it puts the old files back.
"""
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.parse
import urllib.request
import zipfile
from pathlib import Path

REPO = "Ishaan1313/voidos-releases"                # the public releases repository the in-app updater uses
# Releases are signed (tools/sign_release.py); the in-app updater checks the same signature against the same public key (modules/updater.py).
# The check is written out here (RFC 8032, pure Python) so this script needs no package that an old, broken install might not have.
RELEASE_PUBKEY = bytes.fromhex("5627a60b70d4aad31e9f9a834844f9cbf1497cafbad3ca5814aa980192752ce1")
_SIG_PREFIX = b"voidos-release-v1:"
_P = 2 ** 255 - 19
_Q = 2 ** 252 + 27742317777372353535851937790883648493
_D = -121665 * pow(121666, _P - 2, _P) % _P
_I = pow(2, (_P - 1) // 4, _P)


def _inv(x):
    return pow(x, _P - 2, _P)


def _xrecover(y):
    xx = (y * y - 1) * _inv(_D * y * y + 1) % _P
    x = pow(xx, (_P + 3) // 8, _P)
    if (x * x - xx) % _P:
        x = x * _I % _P
    return _P - x if x % 2 else x


_BY = 4 * _inv(5) % _P
_B = (_xrecover(_BY) % _P, _BY)


def _padd(a, b):
    t = _D * a[0] * b[0] * a[1] * b[1]
    return ((a[0] * b[1] + b[0] * a[1]) * _inv(1 + t) % _P, (a[1] * b[1] + a[0] * b[0]) * _inv(1 - t) % _P)


def _pmul(pt, e):
    out = (0, 1)
    while e:
        if e & 1:
            out = _padd(out, pt)
        pt = _padd(pt, pt)
        e >>= 1
    return out


def _pdecode(s):
    y = int.from_bytes(s, "little")
    sign, y = y >> 255, y & ((1 << 255) - 1)
    if y >= _P:
        raise ValueError("bad point")
    x = _xrecover(y)
    if x & 1 != sign:
        x = _P - x
    if (-x * x + y * y - 1 - _D * x * x * y * y) % _P != 0:
        raise ValueError("not on the curve")
    return (x, y)


def ed25519_verify(pub, msg, sig):
    if len(pub) != 32 or len(sig) != 64:
        return False
    try:
        a, r = _pdecode(pub), _pdecode(sig[:32])
    except ValueError:
        return False
    s = int.from_bytes(sig[32:], "little")
    if s >= _Q:
        return False
    h = int.from_bytes(hashlib.sha512(sig[:32] + pub + msg).digest(), "little") % _Q
    return _pmul(_B, s) == _padd(r, _pmul(a, h))


def verify_release_signature(sha256_hex, sig_b64):
    import base64
    try:
        sig = base64.b64decode(sig_b64.strip(), validate=True)
    except Exception:
        return False
    return ed25519_verify(RELEASE_PUBKEY, _SIG_PREFIX + sha256_hex.lower().encode("ascii"), sig)
# What a release may replace. Everything else (your .env, data, .venv, tmp...) is never touched.
PROGRAM_ENTRIES = {"voidos.py", "VERSION", "requirements.txt", "modules", "templates",
                   "static", "scripts", "first setup", "downloads", "LICENSE", "pyarmor_runtime_000000", "PYTHON_TAG", "app_catalog.zip"}
# A Hive node install (the installer leaves a file named .node-only) runs only the node program, so it takes only these.
NODE_ENTRIES = {"voidos.py", "VERSION", "requirements.txt", "modules", "scripts", "LICENSE", "pyarmor_runtime_000000", "PYTHON_TAG"}
MAX_BYTES = 300 * 1024 * 1024
UA = {"User-Agent": "VoidOS-update-script", "X-GitHub-Api-Version": "2022-11-28"}


# The look of the installer (this file runs on its own, so a copy of modules/termstyle.py is kept here): the purple palette, its marks,
# its spinner and its banner. Plain text when the output is not a terminal, NO_COLOR is set, or the terminal is not UTF-8.
_TTY = sys.stdout.isatty() and not os.environ.get("NO_COLOR") and os.environ.get("TERM") != "dumb"
_enc = (getattr(sys.stdout, "encoding", "") or "").lower()
_UTF8 = "utf" in _enc
_OK, _NO, _WARN, _DOT = ("\u2713", "\u2717", "!", "\u2022") if _UTF8 else ("ok", "x", "!", "*")


def _fg(n, t):
    return f"\033[38;5;{n}m{t}\033[0m" if _TTY else str(t)


def _bold(t):
    return f"\033[1m{t}\033[0m" if _TTY else str(t)


def _dim(t):
    return f"\033[2m{t}\033[0m" if _TTY else str(t)


def say(msg=""):
    print(msg, flush=True)


def banner(subtitle):
    say()
    if _UTF8:
        art = ("\u2588\u2588\u2557   \u2588\u2588\u2557 \u2588\u2588\u2588\u2588\u2588\u2588\u2557 \u2588\u2588\u2557\u2588\u2588\u2588\u2588\u2588\u2588\u2557      \u2588\u2588\u2588\u2588\u2588\u2588\u2557 \u2588\u2588\u2588\u2588\u2588\u2588\u2588\u2557",
               "\u2588\u2588\u2551   \u2588\u2588\u2551\u2588\u2588\u2554\u2550\u2550\u2550\u2588\u2588\u2557\u2588\u2588\u2551\u2588\u2588\u2554\u2550\u2550\u2588\u2588\u2557    \u2588\u2588\u2554\u2550\u2550\u2550\u2588\u2588\u2557\u2588\u2588\u2554\u2550\u2550\u2550\u2550\u255d",
               "\u2588\u2588\u2551   \u2588\u2588\u2551\u2588\u2588\u2551   \u2588\u2588\u2551\u2588\u2588\u2551\u2588\u2588\u2551  \u2588\u2588\u2551    \u2588\u2588\u2551   \u2588\u2588\u2551\u2588\u2588\u2588\u2588\u2588\u2588\u2588\u2557",
               "\u255a\u2588\u2588\u2557 \u2588\u2588\u2554\u255d\u2588\u2588\u2551   \u2588\u2588\u2551\u2588\u2588\u2551\u2588\u2588\u2551  \u2588\u2588\u2551    \u2588\u2588\u2551   \u2588\u2588\u2551\u255a\u2550\u2550\u2550\u2550\u2588\u2588\u2551",
               " \u255a\u2588\u2588\u2588\u2588\u2554\u255d \u255a\u2588\u2588\u2588\u2588\u2588\u2588\u2554\u255d\u2588\u2588\u2551\u2588\u2588\u2588\u2588\u2588\u2588\u2554\u255d    \u255a\u2588\u2588\u2588\u2588\u2588\u2588\u2554\u255d\u2588\u2588\u2588\u2588\u2588\u2588\u2588\u2551",
               "  \u255a\u2550\u2550\u2550\u255d   \u255a\u2550\u2550\u2550\u2550\u2550\u255d \u255a\u2550\u255d\u255a\u2550\u2550\u2550\u2550\u2550\u255d      \u255a\u2550\u2550\u2550\u2550\u2550\u255d \u255a\u2550\u2550\u2550\u2550\u2550\u2550\u255d")
        for i, line in enumerate(art):
            say("  " + _fg((93, 99, 105, 141, 147, 183)[i], line))
    else:
        say("  " + _fg(141, _bold("V O I D   O S")))
    say("  " + _dim(f"Self-hosted home server  {_DOT}  {subtitle}"))
    say()


def ok(msg):
    say(f"  {_fg(114, _OK)} {msg}")


def info(msg):
    say(f"  {_dim(_DOT)} {msg}")


def warn(msg):
    say(f"  {_fg(221, _WARN)} {msg}")


def kv(label, value):
    say(f"  {_dim(label.ljust(11))}{value}")


class spin:
    """The installer's spinner around a slow step, then a mark: ok when the block finished, x when it raised."""

    def __init__(self, msg, done=""):
        self.msg, self.done, self._stop, self._t = msg, done, None, None

    def __enter__(self):
        if _TTY:
            import threading
            self._stop = threading.Event()
            frames = "\u280b\u2819\u2839\u2838\u283c\u2834\u2826\u2827\u2807\u280f" if _UTF8 else "-\\|/"

            def go():
                i = 0
                while not self._stop.is_set():
                    sys.stdout.write(f"\r  {_fg(141, frames[i % len(frames)])} {self.msg}")
                    sys.stdout.flush()
                    i += 1
                    time.sleep(0.1)
            self._t = threading.Thread(target=go, daemon=True)
            self._t.start()
        return self

    def __exit__(self, et, ev, tb):
        if self._t:
            self._stop.set()
            self._t.join()
            sys.stdout.write("\r\033[K")
        if et is None:
            ok(self.done or self.msg)
        return False


def die(msg, code=1):
    print(f"\n  {_fg(203, _NO)} {_bold(msg)}\n", file=sys.stderr, flush=True)
    sys.exit(code)


class _HttpsOnly(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        if not newurl.lower().startswith("https://"):
            raise ValueError("GitHub redirected the download to a non-https address; stopped.")
        return super().redirect_request(req, fp, code, msg, headers, newurl)


_opener = urllib.request.build_opener(_HttpsOnly)


def get(url, accept="application/vnd.github+json", timeout=30):
    return _opener.open(urllib.request.Request(url, headers={**UA, "Accept": accept}), timeout=timeout)


def find_root() -> Path:
    cands = []
    if os.environ.get("VOIDOS_DIR"):
        cands.append(Path(os.environ["VOIDOS_DIR"]).expanduser())
    exe = Path(sys.executable).resolve()
    for p in exe.parents:                                  # <app>/.venv/bin/python or <app>/.venv/Scripts/python.exe
        if p.name == ".venv":
            cands.append(p.parent)
    cands += [Path.cwd(), Path.cwd().parent, Path.home() / "voidos"]
    for c in cands:
        if (c / "voidos.py").is_file() and (c / "modules").is_dir():
            return c
    die("Couldn't find the Void OS folder. Set VOIDOS_DIR to the folder that contains voidos.py, then run this again.")


def vtuple(v):
    return tuple(int(n) for n in re.findall(r"\d+", str(v).split("-")[0])[:4]) or (0,)


def latest_release(want=""):
    """The newest release, or the one with the version number `want`."""
    try:
        for which in ([f"tags/v{want}", f"tags/{want}"] if want else ["latest"]):
            try:
                with get(f"https://api.github.com/repos/{REPO}/releases/{which}") as r:
                    data = json.loads(r.read(2 * 1024 * 1024).decode("utf-8"))
                break
            except urllib.error.HTTPError as e:
                if e.code != 404 or which in ("latest", f"tags/{want}"):
                    raise
    except urllib.error.HTTPError as e:
        die(f"GitHub has no release {want}." if want and e.code == 404 else "GitHub has no published release yet." if e.code == 404 else f"GitHub answered HTTP {e.code}.")
    except Exception as e:
        die(f"Couldn't reach GitHub: {e}")
    tag = str(data.get("tag_name") or "")
    version = tag.lstrip("vV")
    if not re.fullmatch(r"\d+(\.\d+){1,3}", version):
        die(f"The newest release's tag ({tag or 'none'}) isn't a version number.")
    url, sha, kind, chosen = f"https://api.github.com/repos/{REPO}/zipball/{tag}", None, "source", ""
    # protected releases come as one zip per Python version (voidos-<version>-py312.zip): take the one for this Python
    py_tag = f"py{sys.version_info[0]}{sys.version_info[1]}"
    names = [str(a.get("name") or "") for a in data.get("assets") or []]
    tagged = sorted({m.group(1).lower() for n in names if (m := re.fullmatch(r"voidos-.*-(py3\d+)\.zip", n, re.I))})
    if tagged and py_tag not in tagged:
        die(f"Version {version} is built for Python {', '.join(t[2] + '.' + t[3:] for t in tagged)}, and this is Python "
            f"{sys.version_info[0]}.{sys.version_info[1]}. Run the installer again (scripts/install.sh, or install.cmd on Windows): "
            "it sets up a matching Python and keeps your files and settings.")
    for a in data.get("assets") or []:
        name = str(a.get("name") or "")
        dl = str(a.get("browser_download_url") or "")
        u = urllib.parse.urlparse(dl)
        if tagged and not name.lower().endswith(f"-{py_tag}.zip"):
            continue
        if (re.fullmatch(r"voidos[-_.\w]*\.zip", name, re.I) and u.scheme == "https" and u.netloc == "github.com"
                and u.path.startswith(f"/{REPO}/releases/download/")):
            m = re.fullmatch(r"sha256:([0-9a-fA-F]{64})", str(a.get("digest") or ""))
            url, sha, kind, chosen = dl, (m.group(1).lower() if m else None), "asset", name
            if sha:
                break
    sig_url = ""
    for a in data.get("assets") or []:
        if chosen and str(a.get("name") or "") == chosen + ".sig":
            sdl = str(a.get("browser_download_url") or "")
            su = urllib.parse.urlparse(sdl)
            if su.scheme == "https" and su.netloc == "github.com" and su.path.startswith(f"/{REPO}/releases/download/"):
                sig_url = sdl
    return {"version": version, "tag": tag, "url": url, "sha256": sha, "kind": kind, "sig_url": sig_url}


def main():
    args = sys.argv[1:]
    check_only, assume_yes = "--check" in args, "--yes" in args or "-y" in args
    root = find_root()
    cur = (root / "VERSION").read_text(encoding="utf-8").strip() if (root / "VERSION").exists() else "0"
    banner("update")
    kv("Folder", root)
    kv("Installed", _bold(cur))
    want = args[args.index("--version") + 1] if "--version" in args[:-1] else ""
    if want and not re.fullmatch(r"\d+(\.\d+){1,3}", want):
        die("--version takes a version number, like 1.2.0.")
    rel = latest_release(want)
    kv("Asked for" if want else "Newest", f"{_bold(rel['version'])}  {_dim('(' + ('checksummed zip' if rel['sha256'] else rel['kind'] + ' zip') + ')')}")
    say()
    if vtuple(rel["version"]) <= vtuple(cur):
        ok("Already up to date. Nothing to do.")
        say()
        return
    if check_only:
        info(f"{_bold(rel['version'])} is available. Run again without --check to install it.")
        say()
        return
    if not assume_yes and sys.stdin and sys.stdin.isatty():
        if input(f"\n  Update {cur} -> {rel['version']}? Your data and settings are not touched. [Y/n] ").strip().lower() in ("n", "no"):
            return

    work = Path(tempfile.mkdtemp(prefix="voidos-update-"))
    backup = root / "tmp" / "update" / f"backup-{cur}"
    swapped = []
    try:
        # 1. download (the right Accept header for each kind: assets want octet-stream, source zips do not)
        say(f"  {_fg(141, _bold('[1/3]'))} {_bold('Downloading and checking')}")
        zpath = work / "release.zip"
        accept = "application/octet-stream" if rel["kind"] == "asset" else "application/vnd.github+json"
        h, got = hashlib.sha256(), 0
        with get(rel["url"], accept=accept, timeout=60) as r, open(zpath, "wb") as out:
            while True:
                chunk = r.read(1024 * 1024)
                if not chunk:
                    break
                got += len(chunk)
                if got > MAX_BYTES:
                    raise RuntimeError("The download is far larger than any Void OS release; stopped.")
                h.update(chunk)
                out.write(chunk)
        ok(f"Downloaded {got // 1024} KB")
        # 2. verify
        if rel["sha256"] and h.hexdigest().lower() != rel["sha256"]:
            raise RuntimeError("The download doesn't match the release's SHA-256. Nothing was changed.")
        ok("Checksum matches") if rel["sha256"] else warn("GitHub gave no checksum for this zip; relying on HTTPS")
        # the checksum comes from the same place as the zip; the signature is what proves the release was made by Void OS's own key
        if rel.get("sig_url"):
            try:
                with get(rel["sig_url"], accept="application/octet-stream", timeout=45) as sr:
                    sig_text = sr.read(4096).decode("ascii", "replace")
            except Exception as e:
                raise RuntimeError(f"The release's signature couldn't be downloaded ({e}). Nothing was changed.")
            if not verify_release_signature(h.hexdigest(), sig_text):
                raise RuntimeError("This release's signature is not valid: it was not made with Void OS's release key. Nothing was changed.")
            ok("Signature is from the Void OS release key")
        elif os.environ.get("VOIDOS_ALLOW_UNSIGNED", "").strip().lower() in ("1", "true", "yes"):
            warn("This release is not signed; installing it because VOIDOS_ALLOW_UNSIGNED is set")
        else:
            raise RuntimeError("This release is not signed, so it was not installed. Nothing was changed. "
                               "(Set VOIDOS_ALLOW_UNSIGNED=1 to install an unsigned release anyway.)")
        # 3. unpack safely
        dest = work / "new"
        with zipfile.ZipFile(zpath) as zf:
            for name in zf.namelist():
                try:
                    (dest / name).resolve().relative_to(dest.resolve())
                except ValueError:
                    raise RuntimeError(f"The release contains an unsafe path ({name}). Nothing was changed.")
            zf.extractall(dest)
        roots = sorted((p.parent for p in dest.rglob("voidos.py") if len(p.relative_to(dest).parts) <= 2),
                       key=lambda q: len(q.relative_to(dest).parts))
        if not roots:
            raise RuntimeError("That download isn't a Void OS release (no voidos.py). Nothing was changed.")
        new = roots[0]
        new_ver = (new / "VERSION").read_text(encoding="utf-8").strip() if (new / "VERSION").exists() else ""
        if new_ver != rel["version"]:
            raise RuntimeError(f"The release is tagged {rel['version']} but its files say {new_ver or '?'}. Nothing was changed.")
        for must in ("modules", "templates", "requirements.txt"):
            if not (new / must).exists():
                raise RuntimeError(f"The release is incomplete (no {must}). Nothing was changed.")
        # 4. packages first: if this fails nothing has been touched
        say(f"\n  {_fg(141, _bold('[2/3]'))} {_bold('Python packages')}")
        node_only = (root / ".node-only").exists() and (new / "scripts" / "requirements-node.txt").is_file()
        wanted = new / "scripts" / "requirements-node.txt" if node_only else new / "requirements.txt"
        with spin("Installing the new Python packages", "Python packages are ready"):
            r = subprocess.run([sys.executable, "-m", "pip", "install", "--disable-pip-version-check", "-q",
                                "-r", str(wanted)], capture_output=True, text=True, timeout=1800)
            if r.returncode != 0:
                tail = " ".join((r.stderr or r.stdout or "").strip().splitlines()[-3:])[:300]
                raise RuntimeError(f"Couldn't install the new Python packages, so nothing was changed. {tail}")
        # 5. back up, then swap
        say(f"\n  {_fg(141, _bold('[3/3]'))} {_bold('Installing files')}")
        if backup.exists():
            shutil.rmtree(backup)
        backup.mkdir(parents=True)
        for src in [p for p in new.iterdir() if p.name in (NODE_ENTRIES if node_only else PROGRAM_ENTRIES)]:
            live = root / src.name
            if live.exists():
                shutil.move(str(live), str(backup / src.name))
            swapped.append(src.name)
            shutil.move(str(src), str(live))
        # keep the owner's optional local clip (static/rick.mp4): an update replaces the whole static folder
        try:
            kept = backup / "static" / "rick.mp4"
            if kept.is_file() and not (root / "static" / "rick.mp4").exists():
                shutil.copy2(str(kept), str(root / "static" / "rick.mp4"))
        except OSError:
            pass
        (root / "tmp").mkdir(exist_ok=True)
        try:
            if not node_only:                               # a node has not installed the full list
                (root / "tmp" / ".requirements.sha256").write_text(
                    hashlib.sha256((root / "requirements.txt").read_bytes()).hexdigest(), encoding="utf-8")
        except OSError:
            pass
    except Exception as e:
        for name in reversed(swapped):                      # put the old files back
            live, saved = root / name, backup / name
            try:
                if live.is_dir():
                    shutil.rmtree(live)
                elif live.exists():
                    live.unlink()
                if saved.exists():
                    shutil.move(str(saved), str(live))
            except Exception:
                pass
        die(f"{e}\n  Your install was left as it was.")
    finally:
        shutil.rmtree(work, ignore_errors=True)

    ok("Files installed")
    say()
    arrow = "\u2192" if _UTF8 else "->"
    ok(_bold(f"Updated {cur} {arrow} {rel['version']}"))
    info(_dim(f"The old files are kept in {backup}"))
    if not os.environ.get("VOIDOS_CTL"):                 # (`voidos update` restarts it itself)
        say()
        info("Restart Void OS to use it:")
        say("      Linux/macOS:  voidos restart        (or: sudo systemctl restart voidos)")
        say("      Windows:      close the Void OS window, then Start menu > Void OS > Start Void OS")
        say("                    (or use Restart in Settings > Updates once it shows the new version)")
    say()


if __name__ == "__main__":
    main()
