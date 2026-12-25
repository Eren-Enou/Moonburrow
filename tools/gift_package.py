#!/usr/bin/env python3
"""Put the gift together on this computer: the page, the card and the archive.

  python tools/gift_package.py --apk build/Moonburrow.apk --url https://… --out build/gift

Writes three folders into a new --out and nothing anywhere else:

  page/     what would be uploaded: index.html (envelope, letter, key, then the
            download), the APK, its checksum
  card/     a postcard (A6) to print, with a QR code for --url, that keeps the
            secret: no name of the game, no island
  card-moonburrow/  the earlier postcard, island and name, as an alternative
  archive/  what to keep privately: the APK, checksum, signer, source commit,
            notices, the install guide and the suite's last log

With --apk-url (a Google Drive link to the same signed APK) the page links that
copy instead and page/ holds only its checksum; archive/ still keeps the APK,
which is the file to upload there. A host that refuses .apk files (Firebase on
the free plan) then serves only the page.

It publishes nothing and uploads nothing. The APK is inspected first: the
game's own package, the permanent signature, not debuggable, no internet
permission. --draft accepts a playtest package, to rehearse the page; every
file it makes then says so.

The letter is tools/gift/letter.txt exactly as Eren approved it; any other
text is refused. The painted art goes in tools/gift/art/ under the names in
ART (docs/GIFT_ART_REQUIREMENTS.md); a slot without its painting uses the
stand-in from tools/gift/placeholder/, which only --draft accepts.
"""
from __future__ import annotations

import argparse
import hashlib
import html
import pathlib
import re
import shutil
import subprocess
import sys

import qr

ROOT = pathlib.Path(__file__).resolve().parents[1]
TOOLS = ROOT / ".tools/android-sdk/build-tools/35.0.0"
SIGNER = "83856845928e552d7c78774c54a3274b2573c647ab3eaa5b0fe7a1ccfc40140a"
PACKAGE = "org.moonburrow.sanctuary"
PICTURES = {"island.png": "assets/ui/splash-painted-v1.png", "logo.png": "assets/ui/logo-painted-v1.png", "icon.svg": "assets/ui/icon-main-v2.svg",
            "cormorantgaramond.ttf": "assets/fonts/cormorantgaramond.ttf", "nunitosans.ttf": "assets/fonts/nunitosans.ttf",
            "cormorantgaramond-OFL.txt": "assets/fonts/cormorantgaramond-OFL.txt", "nunitosans-OFL.txt": "assets/fonts/nunitosans-OFL.txt",
            "pinyonscript.ttf": "tools/gift/fonts/pinyonscript.ttf", "pinyonscript-OFL.txt": "tools/gift/fonts/pinyonscript-OFL.txt"}
# Eren's letter as approved (commit 595574e). Changing a word means a new approval and a new hash.
LETTER_SHA = "1ec6b25b7519132037da3b0d84d96e3179a2e754d0e269bc6ad40d4db73180ab"
# Astra's paintings, by slot; each becomes {ART_<slot>} in index.html.
ART = ("desk-portrait", "desk-landscape", "envelope-back", "envelope-pocket", "envelope-flap", "envelope-lining", "seal",
       "paper-top", "paper-middle", "paper-bottom", "key", "card-front")
# Optional handwriting, transparent, in place of the script font; without them the font is used, also in the final package.
HAND = {"hand-address": "For Daelyn", "hand-greeting": None, "hand-signature": None}
# A final address must be unlisted: one long random part, and nothing that names the game or the people.
SECRET_PART = re.compile(r"[A-Za-z0-9_-]{24,}")
TELLING = ("moonburrow", "daelyn", "eren", "christmas", "gift")
# Eren's exception (December 24): this exact host may contain these words. Its path, and every
# other host, are still checked against every word in TELLING.
HOST_ALLOWS = {"christmas-keepsake.web.app": ("christmas",)}
# The APK may live elsewhere (the gift's host refuses .apk files): only Google Drive, for the final gift.
APK_HOSTS = ("drive.google.com", "drive.usercontent.google.com")
DRIVE_NOTE = (" Google Drive may say that this file is too large to scan for viruses."
              " If you see that message, select <em>Download anyway</em> to continue downloading Moonburrow.")


def tool(*command):
    return subprocess.run([str(part) for part in command], capture_output=True, text=True, encoding="utf-8", errors="replace", check=True).stdout


def inspect(path):
    badging = tool(TOOLS / "aapt.exe", "dump", "badging", path)
    found = re.search(r"^package: name='([^']+)' versionCode='(\d+)' versionName='([^']+)'", badging, re.M)
    signature = tool(TOOLS / "apksigner.bat", "verify", "--print-certs", path)
    return {"package": found[1], "code": int(found[2]), "version": found[3], "debuggable": "application-debuggable" in badging,
            "permissions": re.findall(r"uses-permission: name='([^']+)'", badging),
            "signer": re.search(r"certificate SHA-256 digest:\s*([0-9a-f]+)", signature)[1],
            "sha": hashlib.sha256(path.read_bytes()).hexdigest(), "size": path.stat().st_size}


def problems(facts, draft):
    found = []
    if facts["signer"] != SIGNER:
        found.append("It is not signed with the permanent key; it could never be updated.")
    if facts["debuggable"]:
        found.append("It is a debug build.")
    if facts["permissions"] != ["android.permission.VIBRATE"]:
        found.append("It asks for more than vibration: " + ", ".join(facts["permissions"]))
    if facts["package"] != PACKAGE and not draft:
        found.append(f"It is {facts['package']}, not the game itself. Use --draft to rehearse with it.")
    return found


def letter():
    """Greeting, paragraphs, signature: the approved text, every character kept."""
    raw = (ROOT / "tools/gift/letter.txt").read_bytes()
    if hashlib.sha256(raw).hexdigest() != LETTER_SHA:
        raise SystemExit("tools/gift/letter.txt is not the letter Eren approved. Nothing was made.")
    # Presentation only (Eren, December 23): typographic apostrophes. The source keeps its own.
    text = raw.decode("utf-8").replace("\r\n", "\n").replace("'", "\u2019")
    parts = text.strip("\n").split("\n\n")
    body = "\n".join(f"<p>{html.escape(part, quote=False)}</p>" for part in parts[1:-1])
    return html.escape(parts[0], quote=False), body, html.escape(parts[-1], quote=False)


def hand(slot, words):
    """Astra's handwriting for these words if it is there, otherwise the words in the script font."""
    for kind in (".webp", ".png"):
        path = ROOT / "tools/gift/art" / f"{slot}{kind}"
        if path.exists():
            return path, f'<img class="hand" src="art-{slot}{kind}" alt="{html.escape(words)}">'
    return None, html.escape(words, quote=False)


def address_problem(url):
    """Why a final address would not be unlisted, or None."""
    host, _, path = url.split("://", 1)[1].lower().partition("/")
    allowed = HOST_ALLOWS.get(host, ())
    if any(word in path for word in TELLING) or any(word in host for word in TELLING if word not in allowed):
        return "The address must not name the game or the people in it."
    if not SECRET_PART.search(path):
        return "The address needs one long random part (24 or more letters, digits, - or _); --new-address makes one."
    return None


def apk_url_problem(url, draft):
    """Why an outside download address would not do, or None. A draft may use any https placeholder."""
    if not re.fullmatch(r"https://[^\s\"'<>]+", url):
        return "The APK address must start with https://"
    host = url.split("://", 1)[1].split("/", 1)[0].lower()
    if not draft and host not in APK_HOSTS:
        return "The final APK address must be a Google Drive link (" + ", ".join(APK_HOSTS) + ")."
    return None


def art():
    """Each slot's file: the painting when it is there, otherwise its stand-in."""
    found, stand_ins = {}, []
    for slot in ART:
        painted = [ROOT / "tools/gift/art" / f"{slot}{kind}" for kind in (".webp", ".jpg", ".png")]
        painted = [path for path in painted if path.exists()]
        if painted:
            found[slot] = painted[0]
        else:
            found[slot] = ROOT / "tools/gift/placeholder" / f"{slot}.svg"
            stand_ins.append(slot)
    return found, stand_ins


def fill(name, values):
    text = (ROOT / "tools/gift" / name).read_text(encoding="utf-8")
    for key, value in values.items():
        text = text.replace("{" + key + "}", value)
    return text


def build(apk, url, out, draft, facts, apk_url=None):
    if not re.fullmatch(r"https://[^\s\"'<>]+", url):
        raise SystemExit("The address must start with https://")
    if out.exists():
        raise SystemExit(f"{out} exists; choose a new folder. Nothing was overwritten.")
    pictures, stand_ins = art()
    if stand_ins and not draft:
        raise SystemExit("Still placeholder art: " + ", ".join(stand_ins) + ". Only --draft accepts it. Nothing was made.")
    if not draft and address_problem(url):
        raise SystemExit(address_problem(url) + " Nothing was made.")
    if apk_url and apk_url_problem(apk_url, draft):
        raise SystemExit(apk_url_problem(apk_url, draft) + " Nothing was made.")
    greeting, body, signature = letter()
    for name in ("page", "card", "card-moonburrow", "archive"):
        (out / name).mkdir(parents=True)
    name = f"Moonburrow-{facts['version']}{'-DRAFT' if draft else ''}.apk"
    code = qr.svg(url)
    values = {"APK": name, "APK_HREF": html.escape(apk_url, quote=True) if apk_url else name,
              "APK_LINK": ' rel="noopener noreferrer"' if apk_url else " download",
              "DOWNLOAD_NOTE": DRIVE_NOTE if apk_url and "drive" in apk_url.split("/")[2] else "", "SIZE": f"{facts['size'] / 1e6:.0f}", "VERSION": html.escape(facts["version"]) + (" (draft: not the gift)" if draft else ""), "SHA": facts["sha"], "QR": code,
              # On a computer, the code carries on at the download, not back at the envelope.
              "QR_REVEAL": qr.svg(url + "#moonburrow"), "LETTER": body,
              "DRAFT": '<p class="draft">Draft' + (" · stand-in art" if stand_ins else "") + "</p>" if draft else ""}
    for key, slot, words in (("GREETING", "hand-greeting", greeting), ("SIGNATURE", "hand-signature", signature), ("ADDRESS", "hand-address", HAND["hand-address"])):
        path, values[key] = hand(slot, html.unescape(words))
        if path:
            shutil.copyfile(path, out / "page" / path.name.replace(slot, "art-" + slot))
            shutil.copyfile(path, out / "card" / path.name.replace(slot, "art-" + slot))
    for slot, path in pictures.items():
        values["ART_" + slot] = "art-" + slot + path.suffix
        shutil.copyfile(path, out / ("card" if slot == "card-front" else "page") / values["ART_" + slot])
    for target, source in PICTURES.items():
        shutil.copyfile(ROOT / source, out / "page" / target)
        if target in ("island.png", "logo.png", "cormorantgaramond.ttf"):
            shutil.copyfile(ROOT / source, out / "card-moonburrow" / target)
        if target in ("cormorantgaramond.ttf", "pinyonscript.ttf"):
            shutil.copyfile(ROOT / source, out / "card" / target)
    (out / "page/index.html").write_text(fill("index.html", values), encoding="utf-8")
    (out / "page/robots.txt").write_text("User-agent: *\nDisallow: /\n", encoding="utf-8")
    (out / "card/card.html").write_text(fill("card.html", values), encoding="utf-8")
    (out / "card-moonburrow/card.html").write_text(fill("card-moonburrow.html", values), encoding="utf-8")
    for folder in ("card", "card-moonburrow"):
        (out / folder / "qr.svg").write_text(code, encoding="utf-8")
    for folder in ("page", "archive"):
        if folder == "page" and apk_url:
            # The page links the outside copy; its checksum stays beside the page to compare with.
            (out / folder / (name + ".sha256")).write_text(f"{facts['sha']}  {name}\n", encoding="utf-8", newline="\n")
            continue
        shutil.copyfile(apk, out / folder / name)
        (out / folder / (name + ".sha256")).write_text(f"{facts['sha']}  {name}\n", encoding="utf-8", newline="\n")
        if hashlib.sha256((out / folder / name).read_bytes()).hexdigest() != facts["sha"]:
            raise SystemExit("The copy differs from the original")
    commit = tool("git", "-C", ROOT, "rev-parse", "HEAD").strip()
    dirty = bool(tool("git", "-C", ROOT, "status", "--porcelain", "--untracked-files=no").strip())
    (out / "archive/ABOUT.txt").write_text("\n".join([
        "Moonburrow" + (" - DRAFT, not the gift" if draft else ""), f"Package: {facts['package']}", f"Version: {facts['version']} (code {facts['code']})",
        f"APK SHA-256: {facts['sha']}", f"Signer certificate SHA-256: {facts['signer']}",
        f"Download: {apk_url} (outside copy: upload exactly archive/{name})" if apk_url else f"Download: page/{name}",
        f"This folder was made at commit: {commit}{' (with uncommitted changes)' if dirty else ''}",
        "The commit the APK was built from is in docs/BUILD_VERIFICATION.md; write it here if it differs.", "",
        "Keep this with the portable backup of the signing key, on separate media.",
        "Check the file later:  certutil -hashfile " + name + " SHA256", ""]), encoding="utf-8")
    for source in ("THIRD_PARTY_NOTICES.txt", "docs/GIFT_DELIVERY.md", "docs/SAVE_PORTABILITY.md", ".tools/checks.log"):
        if (ROOT / source).exists():
            # A log names folders on this computer; nobody needs those.
            text = (ROOT / source).read_text(encoding="utf-8", errors="replace").replace(str(ROOT), ".").replace(ROOT.as_posix(), ".")
            (out / "archive" / pathlib.Path(source).name).write_text(text, encoding="utf-8")
    return name


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--apk", type=pathlib.Path)
    parser.add_argument("--url", help="where page/index.html would be opened: unlisted, with one long random part")
    parser.add_argument("--out", type=pathlib.Path)
    parser.add_argument("--draft", action="store_true")
    parser.add_argument("--apk-url", help="link the download to this outside copy of the APK (Google Drive) instead of putting it beside the page")
    parser.add_argument("--new-address", action="store_true", help="print a random part for an unlisted address, and stop")
    arguments = parser.parse_args()
    if arguments.new_address:
        import secrets
        print("https://YOUR-HOST/" + secrets.token_urlsafe(24) + "/")
        print("Keep it only on the card. Nothing was made.")
        return 0
    if not (arguments.apk and arguments.url and arguments.out):
        parser.error("--apk, --url and --out are needed")
    if arguments.draft and address_problem(arguments.url):
        print("Note (a draft is allowed it): " + address_problem(arguments.url))
    facts = inspect(arguments.apk)
    found = problems(facts, arguments.draft)
    for line in found:
        print("STOP: " + line)
    if found:
        return 1
    name = build(arguments.apk, arguments.url, arguments.out, arguments.draft, facts, arguments.apk_url)
    print(f"{arguments.out}: {name}, {facts['size'] / 1e6:.1f} MB, SHA-256 {facts['sha']}")
    if arguments.apk_url:
        print(f"The page links {arguments.apk_url}: upload exactly archive/{name} there, then compare its SHA-256.")
    print("Nothing was published. Scan card/qr.svg with a real phone before printing it.")
    return 0


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    raise SystemExit(main())
