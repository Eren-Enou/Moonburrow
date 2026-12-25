"""Make the Firebase Hosting folder for the gift, on this computer. It uploads nothing.

  python tools/gift_hosting.py --package build/gift --url https://christmas-keepsake.web.app/<secret>/ --out build/gift-hosting
  python tools/gift_hosting.py --test-page --out build/gift-hosting-test

The folder it writes is what `firebase deploy` reads, and nothing else:

  firebase.json   headers: noindex, no-referrer, nosniff; the APK as a download
  .firebaserc     the approved project, christmas-keepsake
  public/robots.txt, public/404.html     the bare site shows nothing
  public/<secret>/                       the package's page/ folder, unchanged

Only page/ is taken from the package: never archive/, the cards, logs or keys.
The card's QR must be this --url.

The APK is never in the folder: Firebase on the free plan refuses .apk files.
The page must link the Google Drive copy (gift_package.py --apk-url) and show
its SHA-256, with the .sha256 file beside it.

--test-page writes the same layout with a neutral page whose download points at
--test-link: no letter, no names, no game. It is safe for a preview channel.
"""
import argparse
import html
import pathlib
import re
import secrets
import shutil
import sys

ROOT = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import gift_package  # noqa: E402
import qr  # noqa: E402

HOSTING = ROOT / "tools/gift/hosting"
PROJECT = "christmas-keepsake"
SITE = PROJECT + ".web.app"
# What a hosted page may contain; anything else (a log, a key, a script, a stray file) stops the folder being made.
ALLOWED = {".html", ".webp", ".png", ".svg", ".ttf", ".txt", ".sha256"}
NEVER = re.compile(r"(\.(apk|exe|dll|bat|ipa|keystore|jks|p12|pfx|dpapi|key|log|cfg|json|py|gd|md)$)|(^|/)\.", re.I)


def secret_of(url):
    host, _, path = url.split("://", 1)[1].partition("/")
    if host.lower() != SITE:
        raise SystemExit(f"The gift lives at https://{SITE}/<secret>/; this address is on {host}.")
    problem = gift_package.address_problem(url)
    if problem:
        raise SystemExit(problem)
    parts = [part for part in path.split("/") if part]
    if len(parts) != 1 or not gift_package.SECRET_PART.fullmatch(parts[0]):
        raise SystemExit("The address must be exactly https://" + SITE + "/<one long random part>/")
    return parts[0]


def check_page(page, url):
    files = sorted(p for p in page.rglob("*") if p.is_file())
    for path in files:
        name = path.relative_to(page).as_posix()
        if NEVER.search(name) or path.suffix.lower() not in ALLOWED:
            raise SystemExit(f"page/{name} does not belong on a public page. Nothing was made.")
    # The APK is never on this host (Spark refuses it): the page links the Google Drive copy, with its checksum beside it.
    sums = [p for p in files if p.name.endswith(".apk.sha256")]
    if len(sums) != 1:
        raise SystemExit("page/ must hold exactly one APK checksum; make the package with --apk-url.")
    expected, name = sums[0].read_text(encoding="utf-8").split()[:2]
    if "DRAFT" in name:
        raise SystemExit("This is a draft package; only the final package is hosted.")
    index = (page / "index.html").read_text(encoding="utf-8")
    link = re.search(r'<a class="get" href="([^"]+)"', index)
    if not link or gift_package.apk_url_problem(html.unescape(link[1]), draft=False):
        raise SystemExit("index.html does not link a Google Drive copy of the APK.")
    if expected not in index:
        raise SystemExit("index.html does not show the APK's SHA-256.")
    card = page.parent / "card/qr.svg"
    if not card.exists() or card.read_text(encoding="utf-8") != qr.svg(url):
        raise SystemExit("The package's card QR is not this address; make the package again with --url " + url)
    return html.unescape(link[1]), expected


def scaffold(out):
    if out.exists():
        raise SystemExit(f"{out} exists; choose a new folder. Nothing was overwritten.")
    (out / "public").mkdir(parents=True)
    shutil.copyfile(HOSTING / "firebase.json", out / "firebase.json")
    shutil.copyfile(HOSTING / ".firebaserc", out / ".firebaserc")
    for name in ("robots.txt", "404.html"):
        shutil.copyfile(HOSTING / name, out / "public" / name)


TEST_PAGE = """<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex, nofollow, noarchive"><meta name="referrer" content="no-referrer"><title>Test</title></head>
<body style="font:16px/1.5 sans-serif;margin:2rem;background:#140c12;color:#eee">
<p>Hosting test page. Nothing here is the gift.</p>
<p><a href="{LINK}" rel="noopener noreferrer" style="color:#e6c27a">Download (outside link)</a></p>
</body></html>
"""


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--package", type=pathlib.Path, help="the folder gift_package.py made (final, not --draft)")
    parser.add_argument("--url", help=f"https://{SITE}/<secret>/, the address on the card")
    parser.add_argument("--out", type=pathlib.Path, required=True)
    parser.add_argument("--test-page", action="store_true", help="a neutral page for a preview channel")
    parser.add_argument("--test-link", default="https://drive.google.com/", help="where the test page's download points")
    args = parser.parse_args()
    if args.test_page:
        part = secrets.token_urlsafe(24)
        scaffold(args.out)
        target = args.out / "public" / part
        target.mkdir()
        (target / "index.html").write_text(TEST_PAGE.replace("{LINK}", html.escape(args.test_link, quote=True)), encoding="utf-8")
        print(f"{args.out}: neutral test page at /{part}/")
    else:
        if not (args.package and args.url):
            raise SystemExit("Give --package and --url, or --test-page.")
        part = secret_of(args.url)
        download, sha = check_page(args.package / "page", args.url)
        scaffold(args.out)
        shutil.copytree(args.package / "page", args.out / "public" / part)
        print(f"{args.out}: the gift at /{part}/; the download is {download} (SHA-256 {sha})")
    print("Nothing was uploaded. From that folder:")
    print(f"  preview:  firebase hosting:channel:deploy <name> --expires 7d --project {PROJECT}")
    print(f"  the gift: firebase deploy --only hosting --project {PROJECT}   (only after Eren says so)")


if __name__ == "__main__":
    main()
