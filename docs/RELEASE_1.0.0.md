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
