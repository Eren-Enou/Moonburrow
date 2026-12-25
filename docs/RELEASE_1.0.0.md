# Moonburrow 1.0.0 — release candidate (prepared December 22, 2026)

**Status: approved candidate, not released.** Eren approved `f52d552` as the
1.0.0 release candidate, version code 100, on December 22, accepting its narrative,
artwork, Grimoire titles, vector Keeper and gameplay scope. Each of these still
needs its own explicit authorization from Eren: the final signed build
(`-Action Build`), the gift package, any upload, and the merge into `main`.
Feature freeze is in effect: only demonstrated release-critical defects are fixed.
Eren does physical gameplay acceptance and verifies the key backup personally.
Playtest 59 and every existing save are left as they are.

**Candidate commit:** `f52d552` on `feat/wisp-morel-integration` (pushed). `run_checks.ps1`
passed and is recorded on it. The signing identity verifies (alias `moonburrow-release`,
certificate as below). Codex's final technical art disposition accepts every
supplied visual item (art `7b67317`, MSG-0129/0131). Playtest 59 (0d7beef) is on
the Moto G; f52d552 adds only the note titles and the version.

## Narrative polish after approval (December 23)

Eren authorized the second dialogue pass (Astra's editorial, 107 lines) as a bounded exception to
the freeze. The record and its results are in [tales/DIALOGUE_PASS_2.md](tales/DIALOGUE_PASS_2.md).

- **`f52d552` stays the approved, recoverable candidate.** It is unchanged on this branch's history
  and can be rebuilt exactly as approved. The dialogue pass is a new candidate, not yet approved.
- **The new candidate is `a5ddbc5`** (the 107 lines), on top of `a26b29d` (the two-line UI correction
  Eren approved as a bounded freeze exception: the "more below" cue from 1 px, and arrange-page
  portraits 112 px). `run_checks.ps1` passed on it and `preflight.py stamped` says yes. It needs
  Eren's reading of the new lines in the game and approval like any candidate. Until then a build
  comes from `f52d552`.
- Each of the two can be reverted alone: `git revert a5ddbc5` takes the words back,
  `git revert a26b29d` the UI values.
- Unchanged: version 1.0.0 / code 100, saves (the pass changes words, not identifiers), assets.

## Illustrated endings (December 24): integrated, a new candidate

Eren authorized (December 24) the bounded integration of the three approved
ending paintings, CINDER-ENDING-01A-hem, CINDER-ENDING-01B and WISP-ENDING-01
(art/narrative-endings-v1 @ db7197c; Codex's independent review MSG-0138,
presentation contract MSG-0143, Treatment B).

- **Candidate checkpoints, newest first:** the ending-art commit on this branch
  (tests/ending_art_test.gd, this document), on `a5ddbc5` (the dialogue pass),
  on `f52d552` (the approved 1.0.0 candidate). Each is recoverable:
  `git revert` of the ending-art commits takes the paintings out and leaves the
  dialogue pass; a build from `f52d552` is the approved candidate exactly.
- **What it does:** `assets/tales/endings/` holds the six payload files,
  byte-identical to the reviewed package. A tale's `ending_art` names them.
  Cinder's painting follows the quilt end actually saved in the record
  (`hearth_end` or `shadow_end`, never a default); Wisp's windowsill appears
  from `home_again` on. The painting stands above the closing words in the
  ending, the Memory and a retelling, 18 units from the sides with the words at
  28, and the portrait is left out only there. In Memory the nook as arranged
  stays below. Expanded viewing is not built (optional, MSG-0143).
- **Fallback:** an answer without a painting, a record without the quilt, or a
  missing file leaves the page exactly as before. Nothing in a save changes;
  dialogue, choices, rewards and identifiers are unchanged.
- **Evidence:** tests/ending_art_test.gd (104 checks), the full suite, and
  desktop Godot captures at Moto G and S26 Ultra sizes
  (Studio handoffs/claude/ending-art-cbbd81e). Not yet seen on a phone.
- Needs Eren's approval like any candidate. Until then a build comes from
  `f52d552`.

## What ships

| | |
|---|---|
| Version | **1.0.0, version code 100** (Eren, December 22) |
| Package | `org.moonburrow.sanctuary`, name "Moonburrow" |
| Signer | the permanent key, certificate SHA-256 `83856845928e552d7c78774c54a3274b2573c647ab3eaa5b0fe7a1ccfc40140a` |
| Permissions | VIBRATE only; no internet permission, no accounts, analytics or ads |
| Content | all eight familiars and their tales; the painted Atelier (Eren, December 24; DECISIONS.md) |
| Not included | tests, tools, docs, the playtest chooser, the retired vector Keeper art and the pilot v2 art (checked by `tests/test_android_release_isolation.py`, `tests/keeper_integration_test.gd` and `tools/preflight.py`) |
| Size | about 115 MB (Playtest 59: 115,461,891 bytes) |

## How the final build is made (after Eren's approval)

1. The approved commit is pushed on `feat/wisp-morel-integration`; its hash is recorded here.
2. `tools/run_checks.ps1` under the lease, on that exact commit. It must end with
   "All requested Moonburrow checks and host Android safety tests passed without Godot error logs."
3. `tools/release_signing.ps1 -Action Verify -SigningDirectory <the signing folder>`, then
   `-Action Build` to a new path in `build/release/`. Never `-Action New`.
4. Inspect: certificate as above, v2/v3 signatures, not debuggable, VIBRATE only,
   package `org.moonburrow.sanctuary`, versionName 1.0.0, versionCode 100.
5. **From the gift worktree** (`Moonburrow-worktrees/gift-letter`, `gift/christmas-letter-2026`
   at the commit Eren approves), not from this branch:
   `python tools/gift_package.py --apk <absolute path to the APK from step 3> --url <page> --out build/gift`
   (without `--draft`). It refuses anything but the permanent-key, non-debuggable game.
   This branch's `tools/gift/` and `gift_package.py` are the older plain download page, without
   the letter, envelope, key or paintings; run here, nothing would fail and the wrong page would
   be made. The gift tool records the gift commit and the gift worktree's suite log, so add the
   APK's source commit and this branch's `.tools/checks-<commit>.log` to `archive/` by hand
   (RELEASE_CONVERGENCE_2026-12-24.md, section 3).
6. Record the APK SHA-256, size, commit and certificate in BUILD_VERIFICATION.md and
   in `build/gift/archive/`. Keep the archive beside the key backup.
7. The merge into `main` only on Eren's separate go-ahead.

A rebuild of the same commit has identical content but a different APK hash (zip
timestamps and the signing block). Verify a rebuild by commit, certificate and
extracted content, not by APK hash.

## Android acceptance (December 24, evening): playtest on the phone, production APK unverified on a device

Eren has no second Android phone, and the Moto G's main app must keep its save (it is signed with a different, development key, so the production APK cannot install over it, and it is never uninstalled). Eren therefore set this procedure. The two kinds of evidence are **not** the same and are kept apart here.

**1. Physical playtest acceptance (done, Moto G).**
- Playtest 61 built from exactly `63952ca` (local branch `playtest/1.0.0-63952ca`) with `release_signing.ps1 -Action BuildPlaytest -QaVersionCode 61`: `org.moonburrow.sanctuary.playtest`, version 1.0.0 / code 61, permanent signer `8385…140a`, SHA-256 `a7d83d3672f9fde89ae93634b06a1389628658850eb5d67528af479be8dfb73b`, 296 painted files, no vector Keeper art. Preflight source 10254/0, stage 8511/0, apk 2477/0.
- `-AcceptUnverified` was used (allowed for isolated packages only) because the suite stamp lives in the release worktree: this game's fingerprint `369f6c23…9373` equals the stamped `63952ca` (2,232,106 checks, 0 failures), so the suite has passed on exactly this game.
- Installed with `tools/android_playtest.py install` (`install -r`) over Playtest 59 with the same signer. The main app's save stayed byte-identical and the QA app unchanged; nothing was uninstalled or cleared, and the existing playtest profiles were kept.
- **New player, painted Atelier (fresh profile, created for the first time):** intro, the six painted first looks, Hearthside chosen, the painted portrait hangs at Home. In the Atelier: hair changed to Gathered coils, a split dye and Copper applied, the preview followed each change, and saving worked. After closing and reopening the app, the edited Keeper was still at Home.
- **Existing save (the finished "Painted Atelier · continue" sanctuary, Keepers made before the paintings):** it opens with 8/8 friends home and 16 Moon Dust. The earlier Keeper hangs drawn in paint with its hair, dye, glasses and ears kept, and the gallery lists 5 Keepers. It was opened only, not edited.
- App log: 87 lines with 0 errors and 0 warnings. Memory was 307 MiB PSS on the finished sanctuary.
- The playtest differs from the gift only by its chooser, the "trial art" label, its package name and its app data.

**2. The signed production APK `8fbb6ae8…2742` (no device install evidence).**
- Verified statically: package, version, permissions, v2+v3 signature with the permanent certificate, contents, and the preflight on the APK.
- Not installed on any device. There is no second phone, and the installed Android emulator cannot run here ("Android Emulator hypervisor driver is not installed"; firmware virtualization reports off). Enabling it would need a system change, which is outside this release.
- The recipient's own install is the first device install of this exact file. It is the same game, built by the same pipeline with the same key, as Playtest 61, which installed and ran. `Installing the gift` below says what to do if Android refuses it.

## Installing the gift

The recipient's phone has never had Moonburrow, so this is a fresh install.
The gentlest way is in person (GIFT_DELIVERY.md):

1. On the phone, if it is a recent Galaxy: Settings › Security and privacy › Auto
   Blocker, off for the moment of installing.
2. Open the APK (from the page, a cable or Files). Allow "Install unknown apps" for
   that one app when asked, and take the permission back afterwards.
3. Install, then open Moonburrow. No account, no internet, no setup.
4. Turn Auto Blocker back on.

**Updates later:** install a newer APK signed with the same key over the top.
Progress stays. Never uninstall first. Google's developer-verification rules
reach most countries during 2027; see GIFT_DELIVERY.md for the free
limited-distribution registration before any update is sent next year.

**Eren's Moto G:** the main Moonburrow app there is debug-signed, so the gift
cannot install over it as an update. Leave it alone. Playtest 59 lives in its own
package (`org.moonburrow.sanctuary.playtest`) and is unaffected by the gift.

## Known limitations shipped with 1.0.0

- No phone has yet had a human playthrough of all eight tales (Eren's check of 59).
- Compact buttons are about 43 dp on the Moto G, under Android's advised 48.
- The first growth-page turn pauses once (246 ms measured in Playtest 55).
- Makeup has no styles yet; Neon Menagerie has no early look; two Wanderings finds
  use stand-in icons; Moon Dust has no use once every treasure is kept.
- Button's, Hex's, Velvet's and Morel's Grimoire notes have no titles (their
  handoffs give none); the other four begin with theirs.
- "Save as a picture" is unproven on Android.
- KNOWN_ISSUES.md has the full list.

## Delivered (December 24, 2026)

- **Shipped APK:** `moonburrow-1.0.0-painted.apk`, built from `63952ca` (tag `v1.0.0`),
  118,795,967 bytes, SHA-256 `8fbb6ae8f23f9e7cca3176179ba95f23c49e142b8549b554496fd828dab92742`,
  versionCode 100, signer certificate `83856845928e552d7c78774c54a3274b2573c647ab3eaa5b0fe7a1ccfc40140a`.
  Suite on the same game files (44eaf8c): 2,232,106 checks, 0 failures.
- **Recovery checkpoint:** `release/1.0.0-vector` at `efd81fe` (vector Atelier), its signed APK SHA-256
  `58bb8da8b649b79b7452611ee05c7bbf0bb520438ae2346580d3452563c05d64`. Not distributed.
- **Download:** the APK is on Google Drive ("Anyone with the link"). A signed-out download matched the
  size and SHA-256 above.
- **Gift page:** Firebase Hosting, project `christmas-keepsake` (Spark plan, no APK on Firebase), at an
  unguessable path on `christmas-keepsake.web.app`. The path is kept out of the repository; it is on the
  printed card. Deployed 21:30 Pacific on Eren's authorization. Verified after deployment: valid
  `*.web.app` certificate (Google Trust Services), TLS 1.3, HTTP redirects to HTTPS, HSTS, no mixed
  content, served files byte-identical to the build, Download reaches the Drive file.
- **Acceptance:** Eren approved the gift artistically and accepted production hosting after opening it in
  Firefox, on an iPhone and on the Moto G. Physical Android acceptance used Playtest 61 built from
  `63952ca` (the production APK itself has had no device install; Eren accepted this).
- **Replacing the APK later:** Drive's "Manage versions" keeps the link, but the gift page's version, size
  and SHA-256 must be updated and redeployed with it (GIFT_DELIVERY.md).

### Delivery limitations accepted by Eren

- On Eren's desktop Microsoft Edge the gift page showed a certificate transparency error and a "not
  secure" address-bar indicator. Firefox, iPhone Safari, the Moto G and a clean headless Edge all
  reported the connection secure with a valid certificate, so this is isolated to that one browser
  environment (likely its local policy, security software or clock). Not a site fault; no change made.
- The exact signed production APK has not been installed on a physical device (no second phone; the
  emulator needs a hypervisor this PC lacks). Playtest 61 from the same source passed on the Moto G.
- Painted Keeper art is 512 px; seven retired vector appearance pieces drop from older Keepers.
- Signing key portable backup: verified December 24 in Eren's restricted Google Drive folder (RELEASE_SIGNING.md); an offline USB copy is still to come.

