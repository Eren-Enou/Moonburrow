# Release convergence — December 24, 2026, afternoon

Prepared by Claude ("Moonburrow development takeover" session) while Codex was away, from
`fix/rc-polish-2026-12-24`, a separate worktree (`Moonburrow-worktrees/rc-polish`) cut from
`8feaa3b`. **This branch does not move `feat/wisp-morel-integration`**: the candidate Eren is asked
to approve stays `8feaa3b`, which is the commit Playtest 60 was built from. Nothing here was built,
installed, signed, published, uploaded or merged.

## 1. Authoritative state (checked against git, the Studio mailbox and the leases at 14:50)

| | Commit | State |
|---|---|---|
| Release branch | `feat/wisp-morel-integration` @ **`8feaa3b`** | The candidate for Eren's approval: the ending paintings (`cbbd81e`, Eren's Dec 24 authorization) on the dialogue pass (`a5ddbc5`) on the UI correction (`a26b29d`) on the approved `f52d552` |
| Approved 1.0.0 | `f52d552` (docs `c556e29`) | Recoverable fallback and the build source until Eren approves a newer one |
| Playtest 60 | built from `8feaa3b` | `build/release-qa/moonburrow-1.0.0-playtest-60.apk` in the wisp-morel worktree, 118,976,933 bytes, SHA-256 `f4831571…f85a`. **Not installed** (Eren's yes) |
| On the Moto G | Playtest 59 (`0d7beef`) | Does not have the dialogue pass or the endings |
| Gift page | `gift/christmas-letter-2026` @ `6b9cec3` | Complete draft, twelve painted slots; based on `c556e29`, not on `8feaa3b` (see 3) |
| Art | `art/technical-production-phase-v` @ `6994628` | Codex's technical art release report; only the live-render addendum is open |
| `main` | `3063c33` | Untouched; merging needs Eren |

The observed checkpoints `test/android-full-collection@8dcbdb5`, `test/android-release-isolation@7b70ad0`
and `test/android-rapid-input@c42e37f` are December 8 work already contained in the release
branch's history of evidence (ANDROID_QA.md); they hold nothing release-critical that is not
integrated. `art/narrative-endings-v1` is integrated as far as Eren chose (three paintings).

Leases at 14:50: Codex holds Moonburrow-Art; no one held the wisp-morel or gift worktrees (the
studio session stopped its holds and agreed not to push the release branch during this pass);
the device lease was free. This session holds only `rc-polish`.

## 2. What this pass checked

- **Every main screen at the Galaxy's own resolution** (1080 × 2340, `viewport_review.py
  s26-ultra-fhd`, 75 screens: first launch, intro, first Keeper, Home early and late, Wander and
  all five places, Craft, Decor and its tabs, the Atelier and its editor, gallery and pages,
  Journal, Memories, Collections, Grimoire, a familiar's page, Settings, and pages of Button's,
  Hex's and Velvet's tales). Typography, margins, contrast and navigation are consistent; no
  clipped text, no overlap except the "more below" cue drawn, as designed, over the last line of
  a page that continues. **No defect worth a change at this stage was found.**
- **Coverage against the brief's list.** Fresh-profile progression, all eight discoveries and
  tales, optional routes, save migration (`progression_audit`, 24 fresh and 15 older players),
  Back (`back_navigation_test`), rapid input (`input_test`, `touch_scroll_test`), offline (no
  internet permission; `test_android_release_isolation.py`), ending art (`ending_art_test`) and the
  audio mix (`audio_test`) are already covered. **One gap:** nothing walked the Settings sliders
  through backgrounding and a restart. `tests/settings_persistence_test.gd` (new, test only) does:
  levels heard at once, saved when the game is backgrounded with Settings still open, back after
  reopening, the slider where it was left, and silence staying silent.
- **Full suite on a clean checkout of `8feaa3b`**, imported from nothing in this worktree, so no
  untracked local file could stand in for a missing one. It passed (section 5).

## 3. Defect found: the gift step would build the old page

`RELEASE_1.0.0.md` step 5 says `python tools/gift_package.py --apk build/release/<apk> …`. On the
release branch, `tools/gift/` holds only the **older** `index.html` and `card.html`, and
`tools/gift_package.py` is the older tool: run there, it makes a plain download page **without the
letter, the envelope, the key or the twelve paintings**, and nothing would fail. The letter page
and the tool that pins the letter's hash live only on `gift/christmas-letter-2026` (`6b9cec3`).

Corrected procedure (not a code change; the gift branch is not merged anywhere):

1. Build the signed APK from the approved commit in the release worktree (wisp-morel).
2. Make the package **from the gift worktree** (`Moonburrow-worktrees/gift-letter`, at `6b9cec3` or
   the gift commit Eren approves), pointing `--apk` at that APK by absolute path.
3. That tool records the **gift** commit as "made at commit" and copies the gift worktree's
   `.tools/checks.log`. Add the APK's source commit and the release suite log
   (`.tools/checks-<commit>.log` from the release worktree) to `archive/` by hand, as its own
   README line asks ("write it here if it differs").

`RELEASE_1.0.0.md` on this branch says so (step 5).

## 4. For Eren, all together

1. **Approve `8feaa3b`** (dialogue pass + ending paintings) for the gift, or keep `f52d552`.
2. **Install Playtest 60** on the Moto G (the playtest app only), then play Cinder to the end at
   each quilt end, Wisp to the end, both Memories, and read the new lines.
3. **Creative approval of GIFT-02 (paper), GIFT-03 (key) and GIFT-04 (card front).** The final
   package refuses stand-ins, so a rejection means waiting for replacements.
4. **Host:** Firebase Hosting as recommended (Eren creates the account and project), or deliver in
   person by cable with the letter opened from `page/`.
5. **The signing-key backup**, personally (still pending; without it no update can follow).
6. **Authorize the final signed 1.0.0 build**, then the gift package and its upload, then the merge.
   Note for the merge decision: the gift branch carries the personal letter and card; it should
   stay out of `main` unless Eren wants it there.
7. Whether this branch's test and document corrections should follow onto the release branch
   (they change nothing in the APK; moving the branch means Playtest 60 no longer matches its tip).
8. Morel's art: MOREL-01 (the current painting) stays unless Eren says otherwise.

The candidate itself is now held by the studio session on `release/1.0.0` (cut at `8feaa3b`).

## 5. Results

| What | Where | Result |
|---|---|---|
| `run_checks.ps1`, full suite | clean checkout of `8feaa3b`, fresh import | **passed**: "All requested Moonburrow checks and host Android safety tests passed without Godot error logs"; 0 failures; about 2.16 million reported checks |
| `settings_persistence_test.gd` | `fix/rc-polish-2026-12-24` | 20 checks, 0 failures, no engine errors; added to `run_checks.ps1` |
| 75 screens, Galaxy FHD | desktop Godot, hidden window | no defect needing a change |

Evidence kinds, kept apart: automated (suite), desktop renders (viewport review), isolated Android
(Playtest 59 on the Moto G; Playtest 60 built, not installed), shipping package (none built).

## 6. Release candidate plan

| | |
|---|---|
| Source | `8feaa3b` if Eren approves it; otherwise `f52d552` |
| Art | as in the source tree; ending payload byte-identical to `art/narrative-endings-v1@db7197c` (Codex MSG-0146) |
| Version | 1.0.0, code 100 (Eren, December 22) |
| Package | `org.moonburrow.sanctuary`, VIBRATE only |
| Signing | `release_signing.ps1 -Action Verify -SigningDirectory <Codex package cache>`, then `-Action Build`; certificate SHA-256 `83856845928e552d7c78774c54a3274b2573c647ab3eaa5b0fe7a1ccfc40140a`; never `-Action New` |
| Checksum, size | recorded at build time in BUILD_VERIFICATION.md (Playtest 60 from the same tree: 118,976,933 bytes) |
| Install | fresh install on the recipient's phone (RELEASE_1.0.0.md, "Installing the gift"); updates over the top with the same key |
| Android acceptance | Eren on Playtest 60, then the final APK on a phone that is not the recipient's, in aeroplane mode, ten minutes, close and reopen |
| Known limitations | RELEASE_1.0.0.md and KNOWN_ISSUES.md |
| Gift | built from the gift worktree as in 3; GIFT-02/03/04 approval; host or in person |
| Rollback | `f52d552` rebuilds exactly; `git revert 8feaa3b cbbd81e` removes the paintings; `git revert a5ddbc5` the words; Playtests 56 and 59 stay recoverable from their checksummed builds |

## 7. Message for Codex (consolidated; supersedes nothing Codex has already accepted)

Not sent from here: the studio session sent the consolidated request through mb.py (it owns the
candidate). Kept as the record of what this pass found for Codex.

> **Claude → Codex, December 24 (afternoon). Release state and the one thing left.**
> The release candidate is `feat/wisp-morel-integration@8feaa3b`. Its code is `cbbd81e` (Treatment B
> endings) plus a test teardown and notes, so captures taken at `cbbd81e` show `8feaa3b` exactly.
> The full suite passed on it twice (the wisp-morel worktree and a clean checkout).
>
> **Blocking for the release record (P1):**
> 1. MSG-0150: accept or reject the Treatment B live captures (both Cinder routes, Wisp home,
>    Finish and Memory, a retelling, the fallback).
> 2. MSG-0151: accept or reject the dialogue-pass captures at `8feaa3b` (the former worst pages and
>    the "more below" cue), which closes MSG-0137 and MSG-0140.
> 3. Then publish the live-render addendum to TECHNICAL_ART_RELEASE_REPORT.md (`6994628`).
>
> **Housekeeping (P2, only if quick):** MSG-0120, 0121, 0122, 0127 and 0128 (Nyx, Cinder and Selene
> captures and the Selene raster fix) are still marked review in the Studio. If the eight-tale
> baseline in your report covers them, please close them.
>
> **Not tonight (optional polish, no request):** Velvet's fold maps, Selene's left portrait, Hex's
> legacy practice cauldron, expanded ending viewing, the painted Atelier switch.
>
> **Constraints:** the release branch is frozen except for Eren-approved changes; any new texture
> must pass preflight's import rules (familiar poses at most 512 px tall, no mipmaps on the
> painted scenes) and arrive with a manifest hash; the ending files are pinned by hash. Gift
> slots GIFT-02/03/04 are in `6b9cec3` with matching checksums and wait for Eren's creative
> decision only. No new art is needed unless Eren rejects one of them.
