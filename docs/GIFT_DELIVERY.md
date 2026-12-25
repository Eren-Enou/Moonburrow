# Giving Moonburrow (proposal, nothing published)

How the game could reach the recipient's phone, what the phone will say, and
what must be settled first. Written December 10, 2026. **Publishing the page,
choosing the host, the final version and the final build are the developer's
decisions.** Related: RELEASE_PREPARATION.md, RELEASE_SIGNING.md,
SAVE_PORTABILITY.md.

## The pieces

```
python tools/gift_package.py --apk APK --url https://WHERE-THE-PAGE-WILL-BE --out build/gift
```

| Folder | What is in it | Where it goes |
|---|---|---|
| `page/` | The Christmas letter, then the download: a sealed envelope, Eren's letter, a key, and the Moonburrow page (four steps for a Galaxy phone, what it says if something refuses, the checksum, a way back to the letter). Plain HTML, CSS and a short script; no tracking, nothing fetched from elsewhere, hidden from search engines. See GIFT_EXPERIENCE.md | The host, if the developer chooses one |
| `card/` | An A6 postcard with a QR code for the page | Printed, in the parcel |
| `archive/` | APK, checksum, signer, commit, notices, guides, test log | Kept privately, beside the key backup |

The tool refuses anything but the game itself, signed with the permanent key,
not debuggable, asking only for vibration. `--draft` accepts a playtest
package so the page can be rehearsed, and marks everything as a draft. It
uploads nothing. The sources are `tools/gift/index.html`, `card.html` and
`letter.txt`.

Since December 22 the page also carries the letter (`tools/gift/letter.txt`,
approved at commit 595574e). The tool renders it word for word and refuses any
other text: the letter's SHA-256 is pinned in `gift_package.py`, so changing a
word needs Eren's approval and a new hash. The painted art goes in
`tools/gift/art/` (GIFT_ART_REQUIREMENTS.md). Until each painting arrives its
slot uses a stand-in from `tools/gift/placeholder/`, and **only `--draft`
accepts stand-ins**: the final package refuses to build while any remains.

Try it here, with nothing online:

```
python tools/gift_package.py --apk build/release-qa/moonburrow-0.3.0-playtest-39.apk --url https://example.com/moonburrow --out .tools/gift-draft --draft
```

then open `.tools/gift-draft/page/index.html`.

**Before printing the card:** scan `card/qr.svg` with a real phone. The code is
checked here against published values and by a separate reader
(`tests/test_android_gift.py`), never yet by a camera.

## What a Galaxy phone will say

Checked against public guides on December 10, not on a Galaxy phone. **Walk it
once on any recent Galaxy before Christmas.**

1. **Auto Blocker** is on by default on recent Galaxy phones and blocks every
   app from outside a store. It is under Settings › Security and privacy ›
   Auto Blocker. Samsung's own advice for an app you trust is to switch it off
   for a moment and try again.[^1] On One UI 8.5 it is reported to switch
   itself back on after 30 minutes.[^2]
2. The browser or Files app then needs permission to install ("Install unknown
   apps"). The page has the person take it back afterwards.
3. Play Protect may offer to scan the app. That is fine, and needs a
   connection; the game itself never does.

None of these protections has to stay off, and the page never asks for that.

**The gentlest way is in person:** plug the phone in, or sit together for the
two minutes it takes, and there are no warnings to read alone on Christmas
morning.

## Android's new developer rules: a decision with a date

From 2026 Google asks that apps on certified phones come from a verified
developer. It took effect on September 30, 2026 in Brazil, Indonesia,
Singapore and Thailand, and is due in the rest of the world during 2027,
reportedly from January.[^3][^4]

- **At Christmas 2026**, elsewhere, installing should work as described above.
- **Later updates may not.** Without registration, an app would need `adb`, or
  Google's "advanced flow", which involves developer options, a restart and a
  day's wait.[^5] Google's pages do not say clearly what happens to updates of
  an app that is already installed.
- **There is a free "limited distribution" account** for hobbyists, for a small
  number of devices, with an email address and no government ID. Google's own
  pages give the limit as 20 in one place and 50 in another.[^6]

Recommendation: register that account, with the existing package name and the
permanent certificate, before any update is sent in 2027. It needs the
developer's own Google account and acceptance of terms, so only the developer
can do it. Nothing has been registered.

## Where the page could live

| Choice | For | Against |
|---|---|---|
| In person, no page | No hosting, no warnings from a browser | Both people in one place |
| An unlisted address on the developer's own site or a static host | The QR code works; updates at the same address | Anyone with the address can open it. "Hidden from search" is not "private" |
| A share link from cloud storage | Can be limited to one account | The host wraps the page in its own; large APKs get a "can't scan" warning |

Recommendation: in person, with the card as the keepsake, and the page as the
way updates arrive.

**The page is now personal.** Until December 22 it named nobody. With the letter
it carries Daelyn's name and Eren's words, so anyone who has the address can
read them. `noindex` keeps search engines away, but it doesn't make the page
private. Eren chose (December 23) an unlisted, long, unguessable address. The
final package enforces this: it refuses an address without a random part of 24
or more characters, or one that names the game or the people.
`python tools/gift_package.py --new-address` prints one. If the page goes
online:
- use that address, and share it only through the card;
- don't use a host that shows a preview of the page to others;
- take it down, or replace the letter, after the gift has been opened, if Eren
  prefers.

The `page/` folder also works with no host at all: copied to her phone or
opened from a computer, everything it needs is beside it.

**Two cards.** `card/` keeps the secret: "For Daelyn", the QR code and one line,
on the painted A6 front (GIFT_ART_REQUIREMENTS.md §5, delivered December 24,
Codex a7b7bb5). `card-moonburrow/` is the earlier card with the island
and the name, kept as an alternative for after the letter has been read
(Eren, December 23).

## Hosting: the recommendation (December 24)

**Recommended: Firebase Hosting, free Spark plan, at an unlisted address.**
Nothing has been set up or uploaded.

| | |
|---|---|
| Address | `https://<neutral-project-id>.web.app/<24+ random characters>/`. The project id must not name the game or the people (for example `quiet-lantern-4821`). `gift_package.py --new-address` makes the random part, and the final package checks the whole address |
| Why this host | Up to 2 GB per file, so the 115 MB APK goes beside the page; 10 GB storage and 10 GB transfer a month free (about 85 full downloads); HTTPS; the folder's `index.html` is served at the bare address; headers can be set |
| Ruled out | Cloudflare Pages (25 MiB a file), Netlify (files over about 10 MB not well supported), GitHub Pages (100 MB a file, and a page from a private repository needs a paid plan; a public one would publish the letter), cloud-storage share links (the host wraps the page and warns about large files) |
| Download behaviour | The button is a plain same-folder link with `download`. `tools/gift/hosting/firebase.json` serves the APK as `application/vnd.android.package-archive`, as an attachment, so Samsung Internet and Chrome save it and offer to open it. Every response says noindex and no-referrer |
| Privacy | Nothing in the page fetches from elsewhere; the host sees requests, as any host does. The root of the site shows only a quiet 404 and robots.txt disallows everything. Anyone with the address can read the letter: share it only through the card |
| Updates | A newer APK replaces the old one in the same folder; the address and the card stay valid. `#moonburrow` opens the download directly |
| Afterwards | Eren may take the site down or remove the letter after Christmas; the game keeps working, since it never connects |

**What Eren must do (an account only Eren can hold):**

1. With Eren's own Google account, create a Firebase project with a neutral id, on the Spark plan (no card), and accept the terms.
2. Install the Firebase CLI (`npm install -g firebase-tools`) and run `firebase login` once.
3. Authorize the final signed build, then `gift_package.py` without `--draft`, with the address above.
4. Authorize the upload. Then, in a new folder: `public/<random part>/` = the `page/` folder, plus `public/robots.txt`, `public/404.html` and `firebase.json` from `tools/gift/hosting/`, then `firebase deploy --only hosting --project <id>`.
5. Open the address on a phone, download, compare the SHA-256 with the page, and scan the printed card's QR with a camera.

**Fallback with no host at all (offline):**

- **In person, by cable (best):** copy the APK to her phone over USB (Files › Downloads), open it there and install with the four steps on the page; then show her the letter on your phone or a laptop from the `page/` folder, which needs nothing online.
- **A USB-C stick or SD card** holding the `page/` folder and the APK: on a computer, open `page/index.html` and the whole experience works offline. On the phone itself, install the APK from Files. Opening the page from Files on Android has not been tested: some browsers open a local file without the pictures beside it. Use a computer for the letter, or test it first.
- The card is then a keepsake. `card-moonburrow/` (after the letter) or `card/` with the QR are both still fine to print, but the QR leads nowhere without a host.

## Firebase Hosting and Google Drive: configured (December 24, evening)

Eren's decision: the page on Firebase Hosting, project `christmas-keepsake` (Spark, free; created
without the game's name), and the signed APK on Google Drive. Spark refuses `.apk` files on
projects created after September 28, 2023, so the APK is never uploaded to Firebase. The project
had Google Analytics and Gemini switched on at creation; the site uses neither: no SDK, no
script, no tag. The address check is unchanged except for Eren's one exception: the exact host
`christmas-keepsake.web.app` may contain "christmas" (`HOST_ALLOWS`); its path, and every other host,
keep every rule (long random part; no game, people or gift words).

| | |
|---|---|
| Gift address | `https://christmas-keepsake.web.app/<secret>/`; the secret part (`gift_package.py --new-address`) is only on the card |
| APK | Google Drive, link shared as "Anyone with the link"; the page's button points there (`gift_package.py --apk-url <link>`). Version, size, SHA-256 and the install steps stay on the page, and `page/<apk>.sha256` stays beside it. Step 1 adds Eren's approved sentence: "Google Drive may say that this file is too large to scan for viruses. If you see that message, select Download anyway to continue downloading Moonburrow." |
| Config | `tools/gift/hosting/`: `firebase.json` (hosting only; noindex, no-referrer, nosniff, no-cache; ignores `.apk`, `.exe`, `.ipa`, dotfiles, logs and key files), `.firebaserc` (`christmas-keepsake`), `robots.txt`, `404.html` |
| Deploy folder | `python tools/gift_hosting.py --package <final package> --url <address> --out build/<folder>`: copies only `page/`; refuses any APK, draft, log, key, script or dotfile; requires the Drive link and the SHA-256 on the page; checks the card QR against the address |
| Preview (neutral page, no letter) | `python tools/gift_hosting.py --test-page --test-link <link> --out build/<folder>`, then `firebase hosting:channel:deploy <name> --expires 7d --project christmas-keepsake` |

**Final steps (each only after Eren's yes):**

1. `python tools/gift_package.py --apk <signed apk> --url https://christmas-keepsake.web.app/<secret>/ --apk-url <Drive link> --out build/gift`
   (Drive first: upload `archive/<apk>` there, share as "Anyone with the link", and use the direct form
   `https://drive.google.com/uc?export=download&id=<FILE ID>`; then make the package with it.)
2. `python tools/gift_hosting.py --package build/gift --url <same address> --out build/gift-site`
3. Preview it privately: `firebase hosting:channel:deploy gift-check --expires 1d --project christmas-keepsake` from `build/gift-site`; open on a phone; download from Drive; compare the SHA-256.
4. The gift: `firebase deploy --only hosting --project christmas-keepsake` from `build/gift-site`.
5. Scan the printed card's QR with a camera.

**Updates later:** in Drive, *Manage versions › Upload new version* with the newer signed APK keeps
the same link and file, so the card and the button stay valid. **Replacing the APK also requires
updating the website:** the page shows the APK's version, file size and SHA-256, so make the package
again with the new APK and the same `--url` and `--apk-url`, rebuild the deploy folder, and deploy
the page; otherwise the page describes the old file and the checksum no longer matches. Same key:
it installs over the top and keeps everything.

## On the day

1. The final APK passes RELEASE_PREPARATION.md §9 and the developer says yes.
2. `gift_package.py` without `--draft`, to a new folder. Compare the checksum it
   prints with BUILD_VERIFICATION.md.
3. Upload `page/` if a host was chosen; open it on a phone; download; compare.
4. Install on a phone that is not the recipient's. Turn on aeroplane mode. Play
   ten minutes. Close it, open it: everything is there.
5. Copy `archive/` and the key backup to two places that are not this computer.

## Updating, and keeping progress

- An update is a newer APK with the same key and a higher version code,
  installed over the top. Progress stays. This has been proven on the isolated
  packages, and needs proving once more with the shipping one.
- **Uninstalling clears everything**, and Android's cloud backup is off. The
  page says so in bold.
- The game keeps its own second copy, and recovers from it by itself. If both
  are damaged it touches neither and pauses saving; see SAVE_PORTABILITY.md.
- There is no way yet to carry a sanctuary to another phone
  (SAVE_PORTABILITY.md, a decision for after the freeze).

## Still open (developer)

1. The portable backup of the signing key. Without it, no update can ever
   follow the gift. Still the most important item.
2. In person, or a page; and if a page, where.
3. The version (proposal: 1.0.0, code 100).
4. The developer registration above.
5. One install on a real Galaxy phone.
6. The letter page: all twelve paintings are in (December 24, a7b7bb5) and
   await Eren's creative approval; opening it on a real Galaxy phone; and
   whether the page goes online at all (above).

[^1]: [Samsung: Protect your Galaxy device with the Auto Blocker feature](https://www.samsung.com/au/support/mobile-devices/protect-your-galaxy-device-with-the-new-auto-blocker-feature/)
[^2]: [Android Authority: One UI 9 Auto Blocker update](https://androidauthority.com/samsung-one-ui-9-auto-blocker-update-3666893/)
[^3]: [Android Developers: developer verification rolling out to all developers](https://developer.android.com/blog/posts/android-developer-verification-rolling-out-to-all-developers-on-play-console-and-android-developer-console)
[^4]: [heise: worldwide from January 2027](https://www.heise.de/en/news/Starting-January-2027-Google-expands-Android-developer-verification-worldwide-11534186.html)
[^5]: [Android Authority: the advanced flow for sideloading](https://www.androidauthority.com/google-android-advanced-flow-sideloading-rollout-begins-3700073/)
[^6]: [Android developer verification FAQ](https://developer.android.com/developer-verification/guides/faq?hl=en), [Android Developer Console Help](https://support.google.com/android-developer-console/answer/16561738?hl=en)
