# Agent handoff — Moonburrow

## The painted Atelier goes live — December 24, 2026, evening (latest)

Eren approved the review package's decisions, then chose the painted Atelier for the gift with no cutoff, and waived Codex's re-review (DECISIONS.md). Work is on `feat/painted-atelier-live` in the rc-polish worktree, from `efd81fe`:

- `89a8b32`: cherry-pick of 02b46c2 (Eren's six paintings, cut in). AGENT_HANDOFF conflict taken from the release side.
- The switch: `content/keeper_portraits.json` = the painted catalogue; the three export presets exclude `assets/keepers/pilot-v1/*` instead of `pilot-v3`; the playtest stage lifts the painted exclusion only where a preset still has it; the playtest chooser's painted choices open the live catalogue.
- Tests: `keeper_editor_test`, `painted_atelier_test` and `keeper_pilot_v2_test` read the vector catalogue from `tests/fixtures/keeper_portraits_vector.json` for their vector-specific rules; `keeper_candidate_check_test` is general over the live catalogue; `keeper_integration_test` asserts the new export rule.
- `keeper_candidate_check.gd` as for a live switch (vector live, no `--also-ships`, `android_complete_v1` and `keepers_before_painted`): 11/11 READY.

The studio session owns `release/1.0.0`, the signed build and the gift (`gift/firebase-hosting`, page on christmas-keepsake.web.app, APK on Google Drive). Eren's review package, with the earlier findings: `C:/Users/Aaron/CoderViber2/Moonburrow-Review/2026-12-24/` (outside Git; it holds the letter).

## Release convergence pass — December 24, 2026, afternoon

**Branch:** `fix/rc-polish-2026-12-24`, in the worktree `Moonburrow-worktrees/rc-polish`, cut from
`8feaa3b` under `agent_session.py hold --agent claude` (workspace only, never the device). It does
**not** move the release: the studio session cut `release/1.0.0` at `8feaa3b` (Eren made it
responsible for the one candidate) in `Moonburrow-worktrees/release-1.0.0`. Playtest 60 was built
from `8feaa3b` and still matches that candidate. This branch's commits are for cherry-picking.

**Done:** [RELEASE_CONVERGENCE_2026-12-24.md](RELEASE_CONVERGENCE_2026-12-24.md) has the state, what
was checked, the decisions for Eren and the release plan.
- 75 main screens at the Galaxy's resolution: no defect that warrants a change.
- Full suite on a clean checkout of `8feaa3b`, imported from nothing: passed (`.tools/rc-checks-8feaa3b.log`
  in the main checkout).
- New `tests/settings_persistence_test.gd` (in `run_checks.ps1`): Settings levels and Less movement
  saved when backgrounded mid-Settings and back after reopening. 20 checks, 0 failures. Test only.
- **Defect in the release procedure, corrected:** `RELEASE_1.0.0.md` step 5 ran `gift_package.py`
  on this branch, where it is the older tool and would make a plain page without the letter. The
  package is made from the gift worktree; the step now says so.

**Not done, not authorized:** signed build, phone, gift package, upload, merge. The Codex request
went from the studio session through mb.py, not from here.

## The second dialogue pass is applied — December 23, 2026

**Branch:** `feat/wisp-morel-integration`, worked in the worktree `Moonburrow-worktrees/wisp-morel`
under `agent_session.py hold --agent claude` (workspace only, never the device). The approved
candidate `f52d552` is untouched and recoverable (RELEASE_1.0.0.md).

**Done:** Astra's second pass, 107 lines approved by Eren, is in `content/tales.json`. All test
operations passed and only string values changed. The approved patch is kept byte for byte in
`docs/tales/DIALOGUE_PASS_2.patch.json`; the record, continuity read and results are in
[tales/DIALOGUE_PASS_2.md](tales/DIALOGUE_PASS_2.md). Test expectations follow the new words, and
`tests/test_dialogue_pass.py` keeps the pass in place.

**New candidate: `a5ddbc5`** (the words), on `a26b29d` (the two-line UI correction Eren approved as a
bounded freeze exception: `more_below.gd` ENOUGH 12→1; arrange portrait 120→112). Each can be
reverted alone. `run_checks.ps1` passed on `a5ddbc5` and `python tools/preflight.py stamped` says yes.
The cue audit and results are in DIALOGUE_PASS_2.md. Pushed to `origin feat/wisp-morel-integration`.

**Not authorized without Eren:** signed build, Android install or any phone use, gift package,
publication, merge into main. Illustrated endings (`art/narrative-endings-v1` @ `7a68d86`) are
deferred and not integrated.

**Needs Eren:** reading the new lines in the game; approving `a5ddbc5` (until then `f52d552` is the
candidate); then the separate yeses for a signed build, the phone and the gift.

## Wisp E and Cinder's quilt in the game's assets — December 20, 2026, night

Eren's choices from Phase V, prepared by Codex at `c23be3a`: Wisp's light E and both of Cinder's quilt places (DEVELOPMENT_LOG.md). Still drafts no player can reach; both wait for Astra's words. Not in a build; Playtest 55 does not have them.

## Playtest 55 is on the phone — December 20, 2026, night

**Branch:** `feat/wisp-morel-integration` at `f797765`; the full suite passed on it and **Playtest 55 is on the Moto G** (ANDROID_QA.md, December 20, evening). Passed: friends' sizes, the arrow, a tale from a friend's page, Moonwater's glimmers, Morel's garden kept after telling again. **Open:** the first growth turn still pauses once (246 ms, was 452); sounds were not heard.

**Needs the developer:** play 55 with sound (a friend's arrival, Morel's garden growing); the choices in Codex's gallery; a reading of Morel; the merges.

## The whole game looked over; drafts for Selene, Cinder and Nyx — December 20, 2026, evening

**Branch:** `feat/wisp-morel-integration`, after `8c0e0d0`. Every suite step passed on `8f3b6c5`; after it only the Nyx prototype and documents changed. **In no build, not on a phone.** The freeze is postponed and all eight tales are in scope (the developer, December 20).

**Done:** DEVELOPMENT_LOG.md, "the whole game looked at as a player sees it". No save field, id or story changed.

**Ready for a story, all outside the game:** Wisp's lantern (`tests/fixtures/wisp_moonwater_technical.json`), Cinder's quilt and Selene's framed Keeper (`tests/familiar_drafts_test.gd`), Nyx's stars (`python tools/workshop.py open`, Nyx, the fourth part of the sky). What each still needs: [tales/ENGINEERING_CONTRACTS.md](tales/ENGINEERING_CONTRACTS.md).

**Needs the developer:** the choices in Codex's gallery (Moonburrow-Art, `docs/art-review/production-phase-iii/index.html`); a reading of Morel; a yes to the next playtest build; the merges.

**For the next build, look on the phone at:** how the sounds start when a friend arrives (they are made ahead now), the first growth page turn (452 ms once in 54), friends' sizes at home, the arrow on main pages, Moonwater's glimmers.

## Playtest 54 is on the phone; all four tales walked with touches — December 20, 2026

**Branch:** `feat/wisp-morel-integration`. The full suite passed on `cfe4b4f`. **Playtest 54 is on the Moto G** and passed its walk (ANDROID_QA.md).

**Done:** DEVELOPMENT_LOG.md, December 20. Double taps, hidden ways on, Velvet's worktable, the unseen save warning, and the layout fix `9e23e1c` from last time.

**Needs the developer:** a reading of Morel; Wisp's narrative; the merges (MB-0001, this branch).

**Morel, what is shown and what is open:** [tales/MOREL_ACCEPTANCE.md](tales/MOREL_ACCEPTANCE.md). **Messages between Claude and Codex:** Moonburrow-Studio, START_HERE.md.

**For Astra and Codex:** what Wisp, Cinder, Selene and Nyx each still need is in [tales/ENGINEERING_CONTRACTS.md](tales/ENGINEERING_CONTRACTS.md). Codex: `latest-engineering` should move to `cfe4b4f`; the art itself is unchanged. New deliveries: `python mb.py packages` in Moonburrow-Studio lists what is in `zips/`.

**Pictures of every tale page:** `python tools/viewport_review.py moto-g --script tests/tale_walk_test.gd --out DIR` (`--screens` takes tale ids).

## Morel's tale, and Wisp's scene without its words — December 19, 2026

**Branch:** `feat/wisp-morel-integration`, on top of MB-0001 (`be9b95a`). Merging it into `feat/keepers-atelier` needs the developer's approval and brings MB-0001 with it. Morel is in Playtest 53, installed on the Moto G and walked through there (ANDROID_QA.md, December 19). The layout fix `9e23e1c` came after it and is in no build.

**Done:** DEVELOPMENT_LOG.md, December 19 (two entries). Morel's tale is in the game (docs/tales/MOREL_ARCHITECTURE.md). Wisp's scene is a technical draft in `tests/fixtures/`, which no player can reach. Button, Hex and Velvet lost their empty "Next: …" pages.

**Needs the developer:**
- Morel: a reading on the phone. Of the package's A12 and A13, the Moto G and its keyboard are done; other phones and a fresh player are not.
- Wisp: the approved narrative, what (if anything) each lantern place means, the tale's ids and name, its reward.
- A yes to Playtest 54, for the layout fix.

**For Codex:** check Morel's scene in the app against the package (02-Codex-Technical-Art.md, "Art acceptance still needed"). The Studio objective is drafted: Moonburrow-Studio/objectives.

## Phase II art, the newer paintings for all eight; Playtest 52 on the Moto G — December 17, 2026

**Done:**
- **Preflight fix.** The first Playtest 49 build stopped in preflight: Hex's two poses had mipmaps on. They are now imported like Velvet's (`bf5d4f5`).
- **Phase II art.** Codex published Phase II (`art/technical-preparation-phase-ii@92383f4`; central repository branch `technical/codex-phase-ii`). The developer chose, and the game now has:
  - HEX-03 with fur over the pads (`hex_studying.png`, in "Investigate the unusual stone");
  - the HEX-17 text-safe page (`hex_workbench/notebook_page.png`; the placeholder is gone);
  - the softened HEX-14A ribbon;
  - Button's three poses (welcoming, standing, seated with tea).
- **Velvet.** It keeps its masks; the developer did not choose the Phase II rebuild. The ornaments and their shadows were raised 64 px onto the measured bridge, at (560, 312).
- **Code.**
  - The notebook fits its writing inside the painted page's clear parchment: first the picture shrinks, then the writing. It is tested with a 40-letter name and a Cyrillic one at 300–500 px.
  - A conversation beat may carry its own `pose`: Button sits at "Oh. Yes. Sitting down.".
  - `tools/integrate_prepared_art.py` now takes a second art commit, the game's import rule (`imports`) and a recorded shift (`derived`).
- **Not taken:** Velvet's Phase II rebuild, and the Wisp, Selene, Cinder, Nyx and Morel art (their tales are not built).

**Phone: Playtest 50 is installed and walked through** (ANDROID_QA.md, December 17). The developer re-paired wireless debugging. 49 was built before Phase II, never installed, superseded. Main save byte-equal, QA app unchanged; the developer's "Painted Atelier · continue" was not opened.
- Pass: Button's three poses where the words say; Hex's paw-fur pose; the softened ribbon; the notebook page with a 40-letter name; Velvet's pearl on the bridge; reopening mid-tale; the name field above the keyboard. Memory 285–300 MiB, 84–87 fps.
- Fixed after the run: Hex's "Try something with the stone" had no pose, so one screen showed the old companion portrait. It now uses the study pose, and painted_scenes_test checks every Hex and Velvet stage has one. Seen on the phone only after Playtest 51.
- Art, for Codex: Velvet's ivory paints as a pale sage.
- **Decided by the developer: the newer paintings everywhere.** Button, Hex and Velvet's catalogue picture is now their everyday pose, so Home, Wander, the journal, the Grimoire, profiles and the tales' openings and endings match the tales. Descriptions follow the new designs (docs/characters). Poses are imported at most 512 px tall (the familiar budget). The old `*-painted-v1.png` files are kept, unused. Morel, Wisp, Selene, Cinder and Nyx keep their older portraits. `tools/integrate_prepared_art.py` now keeps Godot's header when it changes a file's settings.
- Not checked: rapid input, cancel, audio, the Atelier, the log.

**Playtest 51** (`6fd8196`, the developer's yes) is installed: Home, the journal, the Grimoire and Hex's experiment screen checked on the phone, no script errors, 269 MiB (ANDROID_QA.md). Velvet reads a little small at Home.

**Next:** on the phone, Wander, company scenes and discovery with the new portraits; rapid input, cancel, audio, the Atelier. **Then all eight (the developer's yes, December 17):** Morel, Wisp, Selene, Cinder and Nyx now wear their newer approved paintings everywhere too (Phase II masters; MOREL-01 for Morel). Integrated with provenance (80 files), descriptions and character notes updated, **Playtest 52** (`6d5ac12`, the developer's yes) is installed: Home, the Grimoire and Nyx's page checked on the phone, no script errors, 243 MiB. Note: the suite's fingerprint hashes only the *names* of untracked files, so committing new game files makes `preflight stamped` say no; re-run the suite on the committed tree before building (never write the stamp by hand). Later that evening Wander (four places) and the Atelier (Keeper creator with rapid taps and cancel; animal creator) were walked on 52: all pass, no errors, 254 MiB. Then company scenes (Morel, Cinder, Velvet; 10 real rapid taps) pass, and the game's audio reaches the speaker (one active track, no underruns, nothing muted), but nobody has listened to it. Treat stories (Morel's tea, Cinder's truffle) then pass with the newer paintings and notes kept on their pages. The developer then listened and reported the sound is fine. The Moto G checklist for Playtest 52 is complete. Note: `android_playtest.py burst` taps once and then captures; it is not a rapid-input test. Velvet's ivory waits on Codex.

## Prepared art in the game, and Morel's groundwork — December 15, 2026

The developer's **Application Integration and Familiar Experience Milestone** (delivery December 25, feature freeze December 20) is being worked through in order: A reconcile, B Button/Hex/Velvet/Atelier, C Morel, D playtest and polish, E the other familiars.

**Done (A–C, and the notes for E):**
- **Art.** 70 prepared files are in the game from `art/cohesion-preparation@b55636e`: Button's painted table, Velvet's worktable, masks and poses, and Hex's bench, specimens, phenomena and poses.
  - Each file is copied by name with `tools/integrate_prepared_art.py`, checked against Codex's manifests and traced to the central art repository: docs/art_integration/ (README, selection.json, provenance.json).
  - Nothing was merged. All of it is provisional, not production-final.
- **Renderer.** Scene layers can be placed (`canvas`, `at`) and painted per colour (`by_color`). Button's older tables draw whole in the older sketches (`legacy_base`/`legacy_layers`). Stages can show a familiar's `pose`. Hex's phenomena move the paintings, with the drawn shapes as fallback.
- **Held back:**
  - HEX-03 (paw pads) and HEX-17 (the notebook page; the placeholder page stays);
  - Button's treats (not approved), the BUTTON poses (not prepared) and the blush correction (it goes with the Atelier).
- **Atelier: blocked, unchanged.** The six paintings do not exist on any branch, only the pilot-v1 SVGs. The live catalogue is untouched; nothing removed or switched.
- **Morel.** `redesign` is built: the current arrangement is kept apart from the memory, with draft, confirm and cancel (`tests/redesign_test.gd`). Plan: docs/tales/MOREL_ARCHITECTURE.md. No Morel narrative or art yet.
- **E.** Feasibility notes for Wisp, Selene, Cinder and Nyx: docs/tales/FAMILIAR_FEASIBILITY.md.
- **Removed.** Unreferenced placeholders: Velvet's, and Hex's bench, stone and specimens.

**For Codex** (docs/art_integration/README.md, "For Codex"):
- Velvet's ivory reads grey-green, with pink at the bridge;
- dusty rose with the silk rose is the weakest pair;
- the HEX-14 ribbon edge;
- still waiting: HEX-03, HEX-17 and the six Atelier paintings.

**Phone:** still Playtest 48, untouched. **Playtest 49 needs the developer's yes.** None of this has been seen on Android, and nobody has played it.

**Next:**
1. Playtest 50 on the Moto G (built with the developer's yes; 49 is superseded). Walk through Button, Hex (do the phenomena feel alive?), Velvet, the Atelier, the Journal, return/reopen, rapid input, cancel, audio and memory.
2. Polish from what that shows.
3. Morel's tale once its narrative is approved.
4. Bring in Codex's corrections when they come.

## Velvet's adventure is in the game, with placeholder art — December 13, 2026

**Done:** *An Occasion of Our Own*, all four acts, from the developer's production-candidate document. Read docs/tales/VELVET_IMPLEMENTATION_NOTES.md first. Not in any build; the phone still has Playtest 48, untouched since (see below).

**Good to know**
- The maskmaking is an ordinary arrangement scene (`velvet_mask`): the fabric colour tints one layer of each mask, and every ornament shares one point. No new renderer.
- Velvet remarks only now and then: a scene's `occasional` (TALE_AUTHORING.md). Button's table still answers every choice.
- The old story is an *edition* told apart by `scenes`, as Hex's is by `discoveries`. Do not delete it.
- Spoken lines are compared with the document by `tests/velvet_occasion_test.gd`. After a wording decision, change both.
- Velvet's placeholders were replaced on December 15 by prepared art (docs/art_integration); their generator was removed.

**Next:** the developer's look and a yes for a playtest build; the decisions in the notes; the art (VELVET_ART_SPEC.md).

## The painted Atelier can be tried on the phone — December 11, 2026

**Done:** every approved piece from B3j, in the isolated playtest app only. Read PAINTED_ATELIER_PLAYTEST.md first. `content/keeper_portraits.json` is unchanged and no game build carries the paintings.

**On the Moto G:** Playtest 48 (`7159e0b`), installed with the developer's yes, app stopped. **The developer has played "Painted Atelier" (it says "continue"): leave that save alone.** The other three sanctuaries are unused. **The next build needs its own yes.** The full suite passed on exactly 48's files.

**Good to know**
- `tools/build_painted_candidate.py` rebuilds the set from the art branch through Git, and refuses anything that does not match Codex's hashes (KEEPER_ART_INTEGRATION.md, section 9).
- Anywhere that shows several Keepers should use `MoonKeeperView.miniature`, not `portrait`: one small picture each, instead of every layer. Surprise me and Compare still show whole portraits.
- A screenshot label for `tools/android_playtest.py` takes letters, digits and hyphens only.
- Delete the old log before a full run, and confirm with `python tools/preflight.py stamped`. A stale log was once mistaken for a pass.

**In 48, checked on the phone:** after the developer's look, the app places Gathered coils and Curtain locks to fit (a layer's `fit`), and offers five brows drawn from the painted three. The developer is generating the six paintings and new brow shapes from KEEPER_ART_REQUESTS.md; bring them in with `tools/keeper_ingest.gd`, then extend `build_painted_candidate.py`. Templates: `tools/keeper_paint_templates.gd`.

**Next:** the developer's art. From Codex: six paintings, the corrections in section 4 of the report, and the consolidated package, which then replaces the rebuilt one. The live switch needs separate approval.

## Hex's adventure is in the game, with temporary art — December 11, 2026

**Done:** *A Most Remarkable Accident*, all five acts, from the document the developer approved. Read docs/tales/HEX_IMPLEMENTATION_NOTES.md first. The full suite passed on these files. It is in Playtests 46 and 47; nobody has opened it on the phone yet.

**Good to know**
- The old story is an *edition* of the same tale, for saves that hold it (TALE_AUTHORING.md, "editions"). Do not delete it or its art.
- Spoken lines are compared with the approved document by a test. After a wording decision, change both.
- Painted files can be tried without touching the game: `python tools/tale_preview.py frames --art FOLDER`.

**Next:** the developer's look at it; the art (HEX_ART_SPEC.md, checklist at its end); then HEX_IMPLEMENTATION_NOTES.md, "For the developer".

## Creative play beyond completion — December 10, 2026, midday

**Done:** every milestone of the second December 10 goal. Read CREATIVE_LONGEVITY_REPORT.md first; its section 6 lists the decisions for the developer in order. Branch `feat/keepers-atelier`, pushed.

**Phone:** Playtests 42 to 45 were installed in turn, each with the developer's own yes, and the list was worked through (ANDROID_QA.md). 45 (`26d4024`) held every correction; 47 has replaced it since.

**For whoever writes or paints next**
- A tale: `python tools/tale_preview.py report`, then TALE_AUTHORING.md. `open` shows a window, so it is for a person at the desk.
- A voice: docs/characters. What is marked undecided stays undecided until the developer says so.
- Layered art: `python tools/layer_kit.py check FOLDER --kit docs/tales/kits/button_table.json` (LAYER_KIT.md). It installs nothing.
- `prototypes/` is not the game. It has its own save and no build contains it.

**Careful:** stopping a background batch of tests can leave its loop running, and two copies of one test share a save and fail for no reason of the game's. Look for a leftover process before believing a failure that will not repeat.

**Still to do on the phone** (playtest app only)
Both sanctuaries are clean for a person (ANDROID_QA.md).
1. Memory again with the painted art (44: editor 282 to 296, Surprise me 320 MiB).
Not for the phone yet: the prototypes. They have no phone build; how they feel and run there is unknown.

## Gameplay polish finished on the desktop; Playtest 41 waits for the phone — December 10, 2026

**Done:** all the milestones of the December 10 goal, except everything that needs a phone. What changed, the evidence and the open decisions: GAMEPLAY_POLISH_REPORT.md. Playtest 41 is built from `991022c` with the full suite and the preflight passed (BUILD_VERIFICATION.md).

**New rules of the house**
- A build needs a full pass of `tools/run_checks.ps1` on exactly its files; `tools/preflight.py` checks. Nothing else may run Godot tests meanwhile (shared `user://`).
- What saves rely on is listed in `content/shipped_ledger.txt`. After adding content: `tests/content_ledger_test.gd -- --update`. It never forgets an entry.
- After changing a place's painting: `tools/small_scenes.gd`, import, add to Git.
- Codex's package: `python tools/preflight.py package ../Moonburrow-Art` reads it and installs nothing.

**On the phone, when it is back** (about an hour; playtest app only)
1. Install 41 over 39 as an update. The tool checks that the main save and the QA app are untouched.
2. ANDROID_BENCHMARK.md from the start. Compare with Playtest 39: Home 217–220 MiB, sketchbook 264, editor 268–283, worst frame 34 ms. **Home may be higher:** small pictures are now held between pages (`MoonUI.KEPT_SIZE`). If the total passes about 320 MiB, hold fewer.
3. Walk Fresh to the first friend (the wish first; Handful and Store ✦ afterwards), and Established: an arrangement kept and compared, Surprise me and Compare, a memory, Hex's cauldron.
4. The keyboard in a dialog (naming an arrangement; renaming an outfit).
5. Home for 20 s and back; then have Android close the game mid-sketch and reopen.
6. Record in ANDROID_QA.md, then point PLAYTEST_GUIDE.md at 41.

**Still not authorized:** merging the art branch, the live portrait switch, publishing anything, the gift release itself.

## Atelier editor prepared and checked on the Moto G; package brief with Codex — December 9, 2026, late

**Decided:** the developer approved all eight audit recommendations (DECISIONS.md).

**Waiting on Codex:** CODEX_ATELIER_PACKAGE_BRIEF.md, by about December 14. Nothing painted is in this branch, and `content/keeper_portraits.json` is unchanged.

**Done here (milestone 2):** picture choices, one facial feature at a time, closer preview, face-shape and proportion pickers, a better "Surprise me", retired pieces, stable drawing order, and C9 at imported size. New test: `keeper_editor_test` (56). The full `run_checks.ps1` passed. Fields: KEEPER_ART_INTEGRATION.md §7a.

**Evidence:** a trial package in the brief's format (old versions of the five unpainted pieces) passed all ten acceptance checks in a throwaway copy: 32.0 MiB for the worst look, five test saves. Reviewed on a hidden desktop at Moto G and S26 Ultra sizes. 

**Phone: checked with today's art.** Playtest 39 (`0eb72b2`) is installed, the app stopped, Established unchanged. The pictures fill in about 0.4 s, swipes from a picture scroll, and memory levels off at 268–283 MiB (ANDROID_QA.md). Painted layers are larger and more numerous, so repeat the memory and fill checks in milestone 3.

**Next, when the package arrives (milestone 3):** KEEPER_ART_INTEGRATION.md §8, playtest app only. The live switch needs separate approval.

## Atelier integration audit — December 9, 2026, night

**Audit only; nothing integrated.** ATELIER_INTEGRATION_AUDIT.md compares the live Atelier (Pilot v1) with the art branch at B3j (`47359be`) and proposes milestones. Its section 6 is now answered (above).

- No app code, catalogue or save changed. The art worktree was only read.
- Phone: Playtest 38 was opened on Established for screenshots; the editor was cancelled without saving and the app stopped.
- `0928770` and `b368fcd` ("an Ember Truffle") are newer than Playtest 38.
- A possible way to retire unpainted pieces without a save migration is described there (keep the ID, draw nothing, hide it). KEEPER_ID_MIGRATION_PLAN.md is superseded if it is approved.

## S26 Ultra adjustments and Button art answers — December 9, 2026, evening

**Branch** feat/keepers-atelier, pushed:
- `07d0091`: the six approved S26 Ultra adjustments (S26_ULTRA_REVIEW.md, "What was done");
- `49ec3f3`, `517932f`: fixes for what the Moto G showed (ANDROID_QA.md, first section);
- then these docs.

The full `run_checks.ps1` passed at 517932f's content (screen_fit_test 22, touch_scroll_test 355, tale_expression_test 154).

**Phone: checked.** Playtest 38 was installed on the Moto G (39 since). Every item of the phone list in the checkpoint below is done, except opening a saved picture in a gallery app and Button's afterwords. Restart Fresh and Established from the chooser before a human session.

**Button's table art:** BUTTON_ART_ANSWERS.md answers the developer's questionnaire for ChatGPT, who will make the art. A reference pack was made at `.tools/button-art-pack.zip` (not in Git). **Wait for an approved flattened composition before any layer work; do not change the tale.** Reported but not changed: the Supper lamps glow leans orange. ("Give an Ember Truffle" is corrected in source, after Playtest 38.)

**When painted Keepers are approved:** run `tools/make_large_keeper_layers.py` in the swap (KEEPER_ART_INTEGRATION.md §5–6).

**Careful:** `tools/update_asset_manifest.py` rewrites ASSET_MANIFEST.md at once, whatever its arguments, and drops the sections written by hand. Restore them if you run it.

## Adventure readiness checkpoint — December 9, 2026

**Branch** feat/keepers-atelier, all pushed:
- 0eebdc0: a Familiar Tale can bring a Keeper and remember them (Velvet is the technical reference; TALE_KEEPER_MEMORY.md);
- 93689d1: Hex's practice cauldron, a toy on the finished tale (no scores, nothing saved);
- cc979cd: **Button's approved narrative**, all five acts (docs/tales/);
- daa573e: the `grown` condition for Morel; ADVENTURE_READINESS.md for the last five tales;
- 3fcad1e: "Save as a picture" in the Keeper viewer; the candidate check covers makeup; the tale rehearsal starts at Act I;
- cc55915: fixes from a host review of the new screens (DEVELOPMENT_LOG.md);
- then these docs.

The full `run_checks.ps1` passed at cc55915's content. New tests: tale_keeper_test (45), hex_practice_test (24), portrait_export_test (20). Rewritten: tale_expression_test (153). tales_test 131, keeper_gallery_test 49, keeper_candidate_check_test 24, playtest_entry_test 26.

**Phone: since checked** (the checkpoint above); what follows is as written then. Playtest 33 (daa573e) is installed and opened to its chooser; main save byte-equal, QA app unchanged. Then the phone left the network (no ADB or mDNS). **Playtest 35** (cc55915) is built, not installed; it replaces 34. To do, in this order:
1. On **33**, open "Tale rehearsal": that build still seeds the *retired* record (`the_table`, `table_for`), so it is a real compatibility check. Finish the tale.
2. Install **35**. Open the rehearsal again: Act I to the end, changing the treat once; interrupt it; "Remember it"; afterwords.
3. Keeper viewer → "Save as a picture". Confirm the file is in Pictures (or Downloads), opens in the phone's gallery, matches the Atelier, and asked for nothing. **If it is unreliable, remove the button** (keeper_view.gd, portrait_export.gd): the goal only wants it if it is dependable.
4. Hex's practice cauldron; Velvet's guest portrait; the finds' icons and the three places ("On the phone" in ART_REVIEW_WANDERINGS.md).
5. Screenshots of the table for the art workspace: `docs/art-review/button-table-phone-*.png` (BUTTON_ART_SPEC.md names them; they do not exist yet).

**New primary visual target: Samsung Galaxy S26 Ultra** (1440×3120). S26_ULTRA_REVIEW.md has the findings and the six adjustments, since applied (above). Preview any phone's shape with `tools/viewport_review.py` (real rendering on a hidden desktop, no visible window; needs to run outside the command sandbox). Do not hardcode screen sizes in the game.

**Art branch** (`bc04989`, B3h cosmetics): complete as a *review package*, not a drop-in, and waiting for the developer's cosmetic approval. The makeup library fits the live contract (ART_COORDINATION.md). The 12 missing IDs remain. Nothing was integrated.

**Open, needing the developer:** the eight table-art decisions (BUTTON_ART_ANSWERS.md §11); Button's added interface words (BUTTON_IMPLEMENTATION_NOTES.md); Cinder's optional treat and the five narratives (ADVENTURE_READINESS.md; by about December 16 for the freeze); B3h cosmetic approval; the 12 IDs; approval of the Wanderings paintings; the portable signing backup; a human playtest.

## Keeper gallery and Wanderings art checkpoint — December 9, 2026

**Branch** feat/keepers-atelier, all pushed:
- b47c302: Keeper gallery and optional identity details;
- cb41492: centred viewer, captions above the identity fields;
- 1ff6cf3: a scroll that starts on a Keeper thumbnail no longer opens it;
- e3d4d72: the developer's art inbox delivery (three places, eight find icons);
- 67f8cce: these docs;
- cbf5012: the on-screen keyboard no longer hides the field being typed in (`lift_above_keyboard` in app.gd; keeper_gallery_test 47).

The full `run_checks.ps1` passed at e3d4d72's content (new: keeper_gallery_test, 40 checks; touch_scroll_test now 232 with the thumbnail).

**What exists (implemented and tested):**
- optional Keeper identity: a title (40 characters) and pronouns (24), one line each, in the Name tab under "About them"; saved as `identity` on the Keeper record (save v5, optional; v4 documents carrying it are refused). Duplicate keeps it; old drafts recover;
- the full-screen viewer and gallery: View on each card, the thumbnail (tap, not scroll), or "View the gallery · N Keepers"; Previous/Next wrap; Edit this Keeper;
- export is **not** built (optional and subordinate in the goal);
- Mosswild, Moonwater and Starfall use their own paintings; five finale icons and three secret icons are new (`assets/discoveries/`). Every point and visitor was re-placed on its painting. Provenance and hashes: ASSET_MANIFEST.md, "Wanderings paintings".

**What is provisional (not approved):** all eleven paintings. The developer supplied them in `../Moonburrow-Art-Inbox` (outside Git, no prompts recorded). Two mappings are interpretive: the pond (`water_story`) shows one reflection, not two; the burrow door (`meadow_arrow`) has no carved arrow.

**Phone (Moto G):**
- Playtest 32 (`cbf5012`, SHA-256 d77ca3b6…2fe25fb) is installed, the one to playtest. Playtest 30 is invalid (BUILD_VERIFICATION.md). The main app and QA24 are untouched; the main save was byte-equal at every install.
- The playtest profiles hold test data: Fresh has two Keepers ("Wren", hanging, and "Wren (copy)", both titled "Lantern bearers"); Established and Tale rehearsal are as at the previous checkpoint. **Restart Fresh and Established from the chooser before a human session.**

**Build note:** `BuildPlaytest` stages Git-tracked files only. `git add` new assets before building, or the build mixes new content with missing files (that is what made 30 invalid).

**Open, needing the developer:**
- art approval for the eleven paintings, and icons for `water_otherside` and `star_second_stone` (ART_REQUESTS.md);
- everything under the previous checkpoints (Button's narrative and table art, the Hex and Velvet proposals, signing backup, makeup approval, a human playtest).

**Next for an agent:**
1. Integrate art and narrative as they arrive; re-run the candidate check when Codex publishes.
2. Optionally check a dialog text field (outfit rename) with the real keyboard.
3. Keep scope small before the Dec 20 freeze.

## Expressive Familiar Tales checkpoint — December 9, 2026

**Branch** feat/keepers-atelier, all pushed:
- f0a319c: the expressive tale framework and Button's reference tale;
- 5f7ac8f: "Carry on" and the tale rehearsal;
- 33c8169: the rehearsal continues until finished;
- then the wording fix and these docs.

The full `run_checks.ps1` passed (new: tale_expression_test, 128 checks; tales_test 116; playtest_entry_test 24).

**What exists (implemented and tested):**
- conversations, conditional lines, callbacks and placeholders, arrangement scenes, memories, afterwords and pictures, all data-driven;
- the schema and a full example are in TALE_AUTHORING.md;
- save v5 is unchanged; new record keys (`picks` for questions, `scenes`) are optional, and playtest 24 records stay valid.

**What is provisional (not approved):**
- all of Button's new text;
- the placeholder table art (`assets/tales/placeholder/button_table/`).

**Hex and Velvet:** unchanged. Proposals in TALE_REVIEW_HEX_VELVET.md (H1 and V1 content-only; V2 a small code change, needs approval).

**Phone (Moto G):**
- Playtest 27 (`33c8169`, SHA-256 450baec9…3ab2637) is installed as a same-key update. The main app and QA24 are untouched; the main save was byte-equal at every install.
- Button's tale was played end to end by automated taps (ANDROID_QA.md, Dec 9, Expressive).
- The playtest profiles now hold:
  - Fresh: Button home, tale at part 2;
  - Established: Button's tale at part 4, from playtest 24;
  - Tale rehearsal: Button's tale finished.
- Restart Fresh and Established from the chooser before a human session.
- The afterword wording fix is in content after playtest 27, so the next build carries it.

**Open, needing the developer:**
- the final narrative for Button (and the Hex and Velvet proposals);
- table art;
- everything listed under the previous checkpoint (signing backup, makeup approval, environment and discovery art, a human playtest).

**Next for an agent:**
1. M7, the Keeper identity profile and gallery (optional identity details, full-screen portrait view, a cohesive gallery; export optional and subordinate), within the Dec 20 freeze.
2. When the developer gives text or art, swap it into content/tales.json and the layer files. The validator and tale_expression_test check both.
3. Integrate approved art when it arrives; re-run the candidate check when Codex publishes.

## Tales of Moonburrow checkpoint — December 9, 2026

**Branch** feat/keepers-atelier, all pushed:
- e11d0c1: Familiar Tales, save v5, outfit renaming, five familiar looks;
- f33b901: makeup;
- 0667041: the audit and reward map;
- then the checkpoint docs.

The full `run_checks.ps1` passed at f33b901 ("All requested Moonburrow checks and host Android safety tests passed without Godot error logs"). New tests: tales_test (114), makeup_test (89). route_probe and player_journey_review now cover tales.

**Save schema v5.** It adds `tales` and optional `appearance.cosmetics`. A v4 save migrates on first save with an exact `.v4-original`. v4 documents carrying either field are refused; newer versions are refused and never overwritten.

**Phone (Moto G).** Playtest 24 (SHA-256 dcb9be9a…d9bcaac, source 0667041) is installed as a same-key update. The main app (complete 0.1.13 v1 save, byte-equal at every step) and QA24 are untouched. The established playtest profile now has Button's tale at part 2 of 3. Restart it from the chooser for a clean human session.

**For the art workstream (Codex):** ART_COORDINATION.md now has "The makeup contract as implemented". Add a `cosmetics` section to a candidate catalogue, with one grayscale source per style and no 25/55/100 variants. The candidate check validates it.

**Open, needing the developer:**
- the portable signing backup;
- painted makeup approval (and whether any style is earned);
- the 3 environment paintings and 10 discovery illustrations (ART_REQUESTS.md);
- a human playtest of playtest 24, especially tale writing and pacing.

**Next for an agent:**
1. M6 (Keeper identity profile, gallery with full-screen view, optional export, no storage permission) if time allows before Dec 20.
2. Morel's tale (needs a board/inventory condition kind; TALE_BRIEFS.md).
3. Integrate M7 art when it arrives.
4. Re-run the candidate check when Codex publishes.

## Creative Atelier refinement and integration readiness checkpoint — December 9, 2026

**Branch** feat/keepers-atelier: commits 85a3942 (dye masks), debe213 (creator audit fixes, coordination), 64eb52e (large-catalogue review and ×10 profile), 797cfa1 (candidate check, reward assessment), 6c33a52 (release docs) and the checkpoint docs. All pushed. The full `run_checks.ps1` passed at debe213. New tests since then: dye_mask_test, large_catalog_review, keeper_candidate_check_test. The full suite passed again at 6c33a52 with all three ("All requested Moonburrow checks and host Android safety tests passed without Godot error logs").

**Phone (Moto G).** Playtest 23 (`org.moonburrow.sanctuary.playtest`, SHA-256 c07e73f3…cdde1fe, see BUILD_VERIFICATION.md, source 64eb52e) is installed as a same-key update. The main app (complete 0.1.13 v1 save, byte-equal at every step) and QA24 are untouched. Playtest saves now hold test actions:
- Fresh: Wren, "Outfit 1".
- Established: an unsaved test edit was discarded.
- The large-catalogue profile is rebuilt fresh on every open.

Restart from the chooser for a clean human session.

**For the art workstream (Codex):** read ART_COORDINATION.md. Dye masks are implemented as proposed. Jewellery at 95 is accepted. B3f is NOT READY: 12 missing IDs, and the live default wears `fringe_wisps`. Run `set_import_cap.py --masks` on the mask folders. Check candidates with `tools/keeper_candidate_check.gd` (KEEPER_ART_INTEGRATION.md §8).

**Open, needing the developer:**
- the portable signing backup;
- the Moto G debug-install path (SAVE_PORTABILITY.md);
- missing IDs: paint them, or approve per-ID retirement with a migration;
- WARDROBE_REWARDS P1/P2;
- whether cosmetics (B3g, a schema change) wait until after the gift;
- a human playtest of playtest 23.

**Next for an agent:**
- re-run the candidate check when the art branch publishes;
- polish from the playtest;
- P1/P2 only on approval;
- keep the Dec 20 freeze.

## Living World checkpoint — December 8, 2026

Branch feat/keepers-atelier, commits 2c8b0d4, 8c62274, 16318c5 and the docs commit after them, all pushed. The full `tools/run_checks.ps1` passes. New tests: living_sanctuary, aspirations, sanctuary_expression, interface_polish and route_probe; keeper_integration and playtest_entry were extended. What changed is listed in CURRENT_GOAL.md (third /goal).

**Phone (Moto G).** Playtest 21 is installed (`org.moonburrow.sanctuary.playtest`, SHA-256 1f1acaab…f237, source 16318c5) as a same-key update over 20. The main app (complete 0.1.13 v1 save, byte-equal at every install) and QA24 are untouched. ANDROID_QA.md has the real-tap results and the performance measurements. The playtest saves now hold test actions: Cosy Corner and Violet Hour finished, a Keeper, the curtain placed, deep night, Button's treat story, candle stubs found and a fresh Celestial start. Restart either sanctuary from the chooser for a clean human session.

**For the art workstream (Codex): contract tightened.** `MoonKeeperPackCheck.check_replacement` now also refuses a replacement that drops a colour channel or a hair-pattern layer from a shipped part (KEEPER_ART_INTEGRATION.md §1). Pilot v3 pieces replacing shipped IDs must keep those; new IDs are unaffected. No shipped content changed.

**Open, needing the developer:**
- the portable signing backup (RELEASE_SIGNING.md; never run);
- how the gift reaches the Moto G's debug-signed main install (RELEASE_PREPARATION.md §3);
- Pilot v3 art review;
- a human playtest of playtest 21 (PLAYTEST_GUIDE.md).

**Next for an agent:** polish from the playtest; the art swap once art is approved (KEEPER_ART_INTEGRATION.md §6); ART_REQUESTS for secret icons; proposals in PROGRESSION_PROPOSALS.md only on the developer's word.

## Depth and player experience checkpoint — December 8, 2026

Branch feat/keepers-atelier; see CURRENT_GOAL.md for what changed and PLAYER_JOURNEY_AUDIT.md for why. The full `tools/run_checks.ps1` passes. New tests: ideas_test, familiar_depth_test, exploration_depth_test, collection_preview_test, keeper_integration_test and playtest_entry_test, plus a host test for playtest staging.

**Phone (Moto G).** A third, isolated app is installed: **Moonburrow Playtest** (`org.moonburrow.sanctuary.playtest`), built with `release_signing.ps1 -Action BuildPlaytest` and installed with `tools/android_playtest.py`. Both refuse any other package and check that the main save bytes and the QA app's version are unchanged. Its chooser opens a Fresh or an Established sanctuary (the complete v1 fixture, migrated on first open), each with its own save inside that app. The main app (complete 0.1.13 v1 save) and QA24 were not touched. Two device findings were fixed: the chooser was wider than the screen, and Hex/Wisp covered glimmers (validation now refuses that). See PLAYTEST_GUIDE.md for building, installing and running a human session.

**Next:** a human playtest; nothing else is pending from this goal. Painted Keeper art is not integrated; KEEPER_ART_INTEGRATION.md lists the swap order once Pilot v3 is approved.

## Claude Code takeover checkpoint — December 8, 2026 (latest)

Branch feat/keepers-atelier. Claude validated and committed Codex's uncommitted QA19/20 portrait study (6109a26), then implemented the saved Keeper slice: 2b65169 (schema v3 Keeper Sketchbook/editor/framed display), 99ef26e (real-input device driver + oracle v2 backup hash), a7895ca (version 0.3.0/code 17). Then 8c793e1 (Surprise me randomizer, live name heading, wrapping option labels, rerunnable device driver) and 70a60bb (Keeper catalog parsed once per process; tests/keeper_performance_review.gd). Full `tools/run_checks.ps1` passes, including tests/keeper_sketchbook_test.gd (80 checks).

**Phone-tested on the Moto G (Dec 8).** QA21 (SHA-256 a61b8f4ed84882d350cc42ffc311c4612469e510c2d36fdfcf50dfe253b72e9a) installed over QA20 with exact save-hash retention; device run 1 made the actual v2→v3 commit and `.v2-original` equals the v2 source bytes (793aa37d…19bc5). Runs 1–3 stopped on driver bugs only (no app defects). QA22 (0.3.0, code 22, SHA-256 7e471b44d15552755eebea5bcc4eb78c543dc26615adcd800ed883615ef13efe) installed over QA21 by same-key update: exact QA hashes, unchanged v1/v2 backups, main save byte-equal. Then `python -u tools/android_keeper_sketchbook_qa.py --output .tools/android-release-qa/keeper-sketchbook-v1-run4` passed **27/27 real-tap checks** from the existing v3 save: create/name/colors/independent eyes, schema v3 with unchanged source backup and animal data, draft cleared on save, locked keepsake previews but cannot be saved, second independent Keeper, Cancel, dirty Back save/discard prompt, process death with separate draft survival then recover and discard, duplicate, delete confirmation, framed portrait in the room granting nothing, whole-state restore after force-stop, both Moonburrow processes stopped. Sampled PSS 227.5 MiB before → 251.5 editor → 243.9 room portrait → 236.2 restored over 428 s (sparse samples, not GPU/thermal/leak certification). The phone QA app holds synthetic Keepers and a hung frame; main remains the complete 0.1.13 v1 save. Both apps stopped.

Art review answered Dec 8: **revise the pilot first** (painted finish toward the sanctuary, bigger expressive eyes/expressions, strand-textured hair; priorities long flowing hair, updos/buns, Velvet, Carnival, deepen the drafted four). See DECISIONS.md. **Painted pilot v2 produced** (three looks plus an expression sheet; review-only catalog content/keeper_portraits_v2_pilot.json, art in assets/keepers/pilot-v2, live game still v1; see KEEPER_PORTRAIT_PILOT.md). Review images render headless with `tools/keeper_review_raster.gd` (no window/audio). **v2 reviewed Dec 8: not approved** as the direction (rigid, mechanical; see KEEPER_ART_PRODUCTION.md). Keep v1 live and v2 as a fallback. Claude cannot generate images; the painted sanctuary art came from Codex's built-in image generation. Pilot v3 (four distinct characters, hybrid raster on master templates) waits on the developer's production-route decision. Pipeline ready: per-layer `"tint": "ramp"` for painted grayscale components, PNG/WebP layers in the review renderer, and the MoonKeeperPackCheck contract (tests/keeper_component_pack_test.gd). Meanwhile continue non-art engineering/gameplay; a playable review build for the developer's creative session; Sketchbook thumbnail caching only if phone timing warrants it. To rebuild QA: run outside Claude's sandbox with `-SigningDirectory` (section below), next code 23. Coordinated art review is presented to the developer (private review page + docs/art-review) and still pending; no mass parts.

What exists now: atelier.keeper_designs (stable 32-hex IDs, name ≤40, notes ≤280/12 lines, KeeperAppearance v1, revision) and atelier.portrait_displays (content/sanctuary_frames.json frame → Keeper). Direct v1→v3 and v2→v3 in-memory migration with exact immutable .v1-original/.v2-original before the first replace; conflicting backups fail closed; animal designs/displays untouched. Atelier opens on the Keeper Sketchbook; familiar designs are a companion section. Editor: Hair/Colors/Face/Outfit/Extras/Backdrop/Name tabs, live preview pinned in the action bar, per-eye colors, four dye modes, Undo (appearance), Start over, Cancel/dirty prompt, separate profile-marked `.keeper-draft`. The crescent keepsake (moon_pendant entitlement) is earned once through existing pantry crafting and equips free on all Keepers/familiars. A procedural candlelit frame hangs one Keeper in the room without touching decor or guest spots.

## Cross-agent environment requirement — MSIX app-data redirection (resolved December 8)

Codex desktop and Claude desktop are packaged (MSIX) Windows apps. Windows redirects their child processes' writes under `%LOCALAPPDATA%` into each package's private cache, while both still report the same user, USERPROFILE (C:/Users/Aaron) and LOCALAPPDATA (C:/Users/Aaron/AppData/Local):

| Writer | Where `%LOCALAPPDATA%/Moonburrow` actually landed |
|---|---|
| Codex | `C:/Users/Aaron/AppData/Local/Packages/OpenAI.Codex_2p2nqsd0c76g0/LocalCache/Local/Moonburrow` (holds **Signing/** and Codex's AgentSession) |
| Claude Code (unsandboxed) | real `C:/Users/Aaron/AppData/Local/Moonburrow` (AgentSession only; no Signing) |

Facts verified by Claude on Dec 8 with the developer's approval (folder names/metadata only; no key, password or keystore content read or printed):
- The permanent identity exists only in the Codex package path above. `release_signing.ps1 -Action Verify -SigningDirectory <that path>` reports alias moonburrow-release, RSA-3072, certificate **83856845928e552d7c78774c54a3274b2573c647ab3eaa5b0fe7a1ccfc40140a**, the documented fingerprint. DPAPI unwrap works because the Windows user is the same.
- **Never run -Action New** because the default path looks empty. Never copy the key into the repository or another location without the developer's explicit backup decision.
- The lease lock was therefore **not shared** between Codex and Claude. **Resolved Dec 8:** leases moved into the shared git directory (see Parallel workstreams).

Minimum permissions for Claude Code to use the existing identity: run these specific commands **outside Claude's command sandbox** (the sandbox cannot read the Codex package cache), with explicit `-SigningDirectory`:

```powershell
$sd = 'C:\Users\Aaron\AppData\Local\Packages\OpenAI.Codex_2p2nqsd0c76g0\LocalCache\Local\Moonburrow\Signing'
python tools/agent_session.py run --agent claude -- powershell -NoProfile -File tools/release_signing.ps1 -Action Verify -SigningDirectory $sd
python tools/agent_session.py run --agent claude -- powershell -NoProfile -File tools/release_signing.ps1 -Action BuildQA -SigningDirectory $sd -JavaHome 'C:\Program Files\Eclipse Adoptium\jdk-17.0.4.8-hotspot' -QaVersionCode N
```

Read access to that one directory is the only extra requirement; ADB, Godot and the repository work inside the sandbox. Codex needs no change (its default path resolves to the same folder). A future cleanup (developer decision) could move the identity to one explicit non-virtualized path that both agents pass, after a verified portable backup.

Updated December 8, 2026. This is the cross-agent resumption record; no conversation history is required. Update it at validated checkpoints and before handing control to Codex/Claude Code. Read CURRENT_GOAL.md for the canonical development branch and scope, AGENTS.md for shared rules, and CLAUDE.md for the Claude entry point.

## Checkout and continuity

**Current priority is primary humanoid Keeper portraits**, per ATELIER_CREATIVE_AMENDMENT.md/HUMANOID_ATELIER_PLAN.md and rewritten CURRENT_GOAL.md/NEXT_DEVELOPMENT_GOAL.md. These supersede rabbit-first/deferred-human instructions in historical paragraphs. General engineering/pilot work is authorized; coordinated human art review precedes mass production. Current source 0.2.1 is still the complementary animal creator, not a humanoid implementation. Fixed engineering checkpoint branch checkpoint/atelier-reusable-foundation-0.2.1 is at 0fedc62 and pushed; preserve it and the original tag. Continue feat/keepers-atelier, no main merge. Start with distinct portrait definitions/compositor and an original coordinated pilot; reuse durable record/draft/ownership logic only where common. No new portrait anchors are measured/approved yet. Future schema must preserve genuine v1 and actual QA v2, including animal records/draft/reference state.

- Active implementation branch: **feat/keepers-atelier**, continuing c1f4128 from fix/familiar-unlock-guidance. Fetch and inspect status before switching; preserve user changes. Do not start from outdated main (last inspected at 3063c3).
- Validated playable predecessor: 0.1.13/main Android code 14, isolated release QA code 15. The complete main phone save has eight familiars/eighteen owned decor/seven placements/16 Dust, with all old progress retained. The separate QA save has Button/mirror/10 Dust. Both apps were stopped after the last physical test.
- Protected tag: baseline/original-alpha-0.1.12 at 8dcbdb5; artifact identities in original_alpha_baseline.json and ignored build/baselines/original-alpha-0.1.12/. Do not move the tag or overwrite differing copies.
- Three supplied prefixed personal-direction files remain untracked/untouched; canonical complete copies and hashes are tracked. Do not accidentally stage duplicate originals.

## Parallel workstreams (authorized by the developer, Dec 8 2026)

| Workstream | Agent | Working directory | Branch | Device |
|---|---|---|---|---|
| Game/app development | Claude | `C:\Users\Aaron\CoderViber2\moonburrow` | `feat/keepers-atelier` | Holds the Android device lease |
| Pilot v3 painted art | Codex | `C:\Users\Aaron\CoderViber2\Moonburrow-Art` (git worktree) | `art/keeper-pilot-v3` | None unless the developer coordinates a handoff |

- **App workstream status (Dec 8):** the creative-sanctuary /goal is in progress. M1 to M6 are done: Wanderings, Companionship, Moon Journal, Sanctuary expression, Wardrobe, and Merge QoL with the first session. Schema v4 gained additive `atelier.keeper_companions`, `atelier.keeper_outfits`, `journal` and `atmosphere`. M1–M6 are phone-validated on QA24 (ANDROID_QA.md, "creative sanctuary M1–M6"). Next is a review with the developer; see CURRENT_GOAL.md. To redo the phone walk: launch the QA app (the oracle needs it in the foreground), install with android_release_qa.py, then run `python -u tools/android_sanctuary_qa.py --output .tools/android-release-qa/<run>` and GAMEPLAY_ASSESSMENT.md. Art dependencies are listed in ART_REQUESTS.md.
- **Interface note for the art workstream (M5, Dec 8). Read this, Codex.**
  - Keeper part ownership is **unchanged**: every `starter`/`entitlement` flag in keeper_portraits.json is as at the baseline.
  - The new content/wardrobe.json (authored looks), and saved outfits in players' saves, **refer to Keeper part IDs** (clothing, extras, backgrounds), palette IDs and the `hair_patterns` names.
  - If Pilot v3 keeps every existing part ID (the replacement contract already requires this), nothing is needed.
  - If an ID is renamed or removed, the app refuses to start with "Invalid wardrobe content", and saved outfits naming it fail validation. Keep IDs stable, or tell the app workstream so the looks can be remapped.
  - `tests/wardrobe_test.gd` in run_checks catches this against the live catalog.
- **Shared baseline:** `1beb8deb960264318cb94deea12afbbfe0a5b897`. Both branches started there and both are pushed. The art worktree was created with `git worktree add -b art/keeper-pilot-v3 C:/Users/Aaron/CoderViber2/Moonburrow-Art 1beb8de` and verified clean, tracking origin, with its workspace lease free for Codex. It has no `.tools` folder; its tools use the main checkout's Godot through the shared git directory.
- **One writer per working directory.** The art worktree has its own workspace lease (`hold --agent codex` there); the app checkout has its own (`hold --agent claude --device` here).
- **One Android device lease** is shared by every worktree. ADB helpers require it, and `hold --device` refuses while another session holds it.
- **Lease files live in the shared git directory** (`moonburrow/.git/moonburrow-agent/`), not in `%LOCALAPPDATA%`. That location is reachable from both MSIX apps, so the leases now really exclude across Codex and Claude. The OS file lock is still the authority; metadata alone is not.
- `status` shows this workspace, the device lease and other held workspaces.
- **Art workstream files and the art contract:** [KEEPER_V3_ART_PIPELINE.md](KEEPER_V3_ART_PIPELINE.md) and [CODEX_PILOT_V3_BRIEF.md](CODEX_PILOT_V3_BRIEF.md).
- **Changes to the portrait format or renderer:** Claude must not make incompatible ones while v3 is in production. Any change that touches the art contract is recorded in DECISIONS.md and flagged in `docs/KEEPER_V3_ART_STATUS.md` on the art branch.
- **Unapproved art** never enters the live catalog. After the developer approves v3, Claude merges the art branch and switches the catalog (replacement gap must be 0).

## Exclusive owner protocol

Only one agent may edit a given checkout or worktree, run mutating tests/builds there, or control the Android device. OS file locks under `<git-common-dir>/moonburrow-agent/` (workspaces/<checkout-key> and device/) coordinate every worktree and both MSIX apps; the old `%LOCALAPPDATA%/Moonburrow/AgentSession` location is retired because MSIX redirection made it per-app. Its metadata is not authoritative alone: `status` attempts the OS lock. No signing data, device identifier, address or pairing code belongs there or in tracked handoff text.

```powershell
python tools/agent_session.py status
# Keep this command alive in one terminal (choose codex, claude or manual):
python tools/agent_session.py hold --agent claude --device   # --device only for the phone owner
# In the agent's command terminal:
python tools/agent_session.py run --agent claude -- powershell -NoProfile -File tools/run_checks.ps1
python tools/agent_session.py run --agent claude -- python tools/android_device_qa.py devices
```

Use the corresponding owner name; never borrow/impersonate another agent's session. Run gives child commands a local session capability; ADB/build helpers reject missing/stale ownership. Direct patch edits also require holding the lease. Do not automate from another host concurrently.

If an existing checkout is on main/detached, ordinary hold refuses development there. Use `hold --agent NAME --checkout-only` to acquire exclusive ownership for recovery, then use a plain, non-forced `git switch` to the documented development branch while holding that lease. Preserve dirty work; do not reset it. Build/ADB commands remain blocked until branch validation passes, after which run works normally. In a fresh clone where this tool is absent, first locate the published development ref and coordinate with the existing owner; do not start implementation from main.

Before yielding: finish/stop owned app work, preserve evidence, update these docs/log/plan/issues, validate and commit/push, record the exact checkpoint, then request release through the owner:

```powershell
python tools/agent_session.py run --agent claude -- python tools/agent_session.py release --agent claude
python tools/agent_session.py status
```

Confirm the holder exits and status reports held=false before another agent claims. Ctrl+C in the holder also releases. An orphan holder after quota/crash may be released with `release --agent NAME --owner-confirmed-stopped` **only after the human confirms the previous worker is no longer editing/controlling the device**. Do not kill arbitrary processes or delete the lock file. A stale metadata file with an available OS lock is not an active owner.

## Implemented and tested

Primary Keeper pilot now exists alongside the animal implementation: tools/create_keeper_portrait_art.py, content/keeper_portraits.json, MoonKeeperCatalog/MoonKeeperPortrait/portrait_tint shader and tests/keeper_portrait_test.gd. Forty-two components/83 SVG layers, six actual assembled looks; preserved review images/source hashes in docs/art-review and KEEPER_PORTRAIT_PILOT.md. Headless portrait192/full suite39host pass; native196 + four studies inspected. No VERSION change (2), Keeper records/editor/notes or real portrait-room integration. The QA-only entry now offers an art study/color comparison without spending/saving/unlocking. Next: QA19 build and actual Moto G preview, then present coordinated art review; no mass parts before feedback. The earlier statement "no portrait implementation" now means no saved playable Keeper creator, not absence of the compositor.

**Latest physical safe checkpoint:** e80cf46 / 0.2.1 QA18, SHA-256 961dc29b0ff6a0aa32707d13cfc67f5542bd8f048e99055a71b867aba48cde6b. Eleven native assertions passed: v1 commit/exact backup, retained draft across APK, locked preview, two independent animal designs, linked display and whole-state Home/force-stop restore. QA is now schema2 with two synthetic characters; main remains 0.1.13/complete schema1 byte-identical. Both app processes stopped. Raw evidence .tools/android-release-qa/atelier-v2; scope/remaining cases ANDROID_QA.md. Incoming humanoid-primary amendment supersedes rabbit-first/deferred-human priorities; read ATELIER_CREATIVE_AMENDMENT.md and HUMANOID_ATELIER_PLAN.md before further creative work. No portrait implementation yet, no mass art before coordinated humanoid review. Earlier "QA18 next" paragraphs below are historical.

Current source 0.2.1 follows 7e66090; main code16 / next QA18. Native QA17 reached real keyboard/name, lop/split/color and accessory editing, with the committed v1 QA file still unchanged. The repeated-refresh test then exposed unstable control names: hidden queue-free siblings forced replacement names. Fixed by retiring old sibling names while retaining deferred in-tree deletion for bound animations. Full headless/39 host tests, UI19 native and effects150 native pass. Do not use immediate detachment (that failed existing tween checks). Skip no-op Undo entries, use readable ivory palette labels with chips, and tint fur once using vertex modulation. Dirty QA draft PilotLop is intentionally retained for native recovery continuation; no main update yet. New dynamic test helper now records each input and latest oracle for resumability. Next: QA18 build/update, resume draft and finish actual persistence/crafting/display/resident cycle.

Connected 0.2.0 source checkpoint follows d7ff255: editor/library, dirty navigation, Undo/reset, separate recoverable draft, reusable project/crafting, linked guest displays and optional bounded cat now run together. New desktop UI18/resident10 checks pass, as do full headless regression/37 host guards. Native desktop editor/room inspected. Source schema2; installed main/QA remain 0.1.13/schema1 until next documented APK update. Next: compile/install QA16 and main15 non-destructively, prove v1 retention/backup plus actual controls/lifecycle/performance, then prepare human review. Earlier domain-only statements below are historical.

Atelier first asset checkpoint (after 144e11d): fourteen original AI-assisted SVG layers, two distinct bases, central definitions, independent per-actor fur shader, compatibility/ownership-aware appearance validation. See ATELIER_ASSETS.md. Headless import and 32 asset tests pass; desktop rendered pair inspected. No game UI, acquisition, v2 migration or Android asset validation yet. Continue the connected slice; this checkpoint is not its completion.

Original merge/pantry/craft/collection/decor/Grimoire, story/guide, save protections, three audio levels and touch/Back fixes remain validated. 0.1.13 fixes remaining-friend guidance. Main/QA package detection uses exact membership so main updates always snapshot existing progress even when QA is installed.

Most recent pre-Atelier evidence: full headless suite plus 26 host guards; Grimoire 976 headless/1136 native and packaged-Windows checks, 72 profiles/four locked-card views; offering32/UI20; package52-texture/version/main smoke; real main and permanent-key QA updates/lifecycle/hint inspection. These are scoped results, not human enjoyment/creative approval or a new thermal benchmark. Exact scope/failures: TESTING.md, ANDROID_QA.md, ANDROID_RELEASE_QA.md and BUILD_VERIFICATION.md. The original full-room ten-minute PSS/frame samples remain 0.1.12 evidence.

The foundation passes 36 host-only tests/full headless suite. A real second-agent claim is refused; authorized SDK inspection preserves the main save. Layered pilot is pushed at 0800239. New source now adds explicit schema2 migration and durable Atelier domain commands, with complete-v1/failure/isolation tests; installed APKs are still 0.1.13/schema1. Editor/draft recovery, connected crafting/display and resident behavior are next. Do not call proposed expanded phone acceptance cases passes.

## Local environment and commands

Workspace: `C:/Users/Aaron/CoderViber2/moonburrow`. Godot 4.5.2 standard at `.tools/godot/Godot_v4.5.2-stable_win64_console.exe`, Compatibility renderer, typed GDScript, portrait 540×960 design canvas. Python 3.9+ standard library. SDK `.tools/android-sdk`, platform/build tools 35.0.0, platform API35. JDK17: `C:/Program Files/Eclipse Adoptium/jdk-17.0.4.8-hotspot`. Dependencies/builds/caches are ignored, not downloaded by the game.

Run checks/builds inside `agent_session.py run --agent OWNER -- ...`. `tools/run_checks.ps1` is the headless baseline; `-Render` adds native suites. Stop on nonzero exits/Godot error logs. Tests use isolated user://test-* paths. Production catalogue and schema must not change accidentally; baseline fixtures are tests/fixtures/android_complete_v1.json and legacy_audio_v1.json.

Physical device: authorized Motorola Moto G 5G (2022), Android13/API33, ARM64/ARMv7, 720×1600/280dpi, Mali-G57 MC2, nominal 4GB RAM/64GB storage. Wireless ADB is current transport; never hardcode endpoints. Discover with android_device_qa.py discover/devices; pair privately if necessary. Respect foreground/keyguard/model/package guards; request physical unlocking rather than bypass personal screens. No reset/root/bootloader/unrelated data/settings, uninstall or main data clear.

Debug main package: org.moonburrow.sanctuary. Non-debuggable permanent-key fixture: org.moonburrow.sanctuary.qa. See ANDROID_RELEASE_QA.md for BuildQA/oracle commands and actual fixture limits. It reads committed hashes through app-PID logs; it is absent from normal gift exports and is not a shipping-performance benchmark. Preserve both saves; future migration checks must explicitly distinguish valid legacy projection/additions from whole-file equality.

## Artifacts and signing

Current ignored playable main APK: build/moonburrow-debug.apk, 0.1.13/code14, SHA-256 f044da93583e95bffc9b1c6aa75fd546940af92f92584f9ad3d8782da9d71417. Windows build/Moonburrow.exe SHA-256 58c8ad43424945d4ddb24cfe34bf328ddddd4be384acd000191c05b327579051. Isolated release QA15: build/release-qa/moonburrow-0.1.13-qa-15.apk, SHA-256 27b54144069d70f1cf1548f4739344a8a91f29eeb41fea9ec40be8c89f3dd339. Full sizes/signatures/limits in BUILD_VERIFICATION.md; later checkpoints must update/link the current identities.

Permanent identity exists outside Git in `%LOCALAPPDATA%/Moonburrow/Signing`. Use release_signing.ps1 Verify/Build/BuildQA; never regenerate New or rotate it to fix a build. No passwords/keys in chat/Git. Portable human-chosen backup/separate-media recovery remains pending. The installed main debug signer differs from the permanent one; never wipe it to manufacture update acceptance. Prior stable-package permanent candidates remain uninstalled. RELEASE_SIGNING.md is authoritative for these procedures.

## Next implementation and approvals

Developer approved the seven expanded plan documents on December 8 and explicitly authorized the connected Atelier cycle. Record that approval in shared instructions; do not ask for it again. Begin with the small two-base layered pilot/definitions and explicit migration/durable-command foundation, then connect the editor/library, earned reusable part, room display and one resident. Preserve existing identities/progression and avoid wholesale rewrites. No mass content before the complete slice demonstrates creative value.

Christmas counts are initial targets, not ceilings. Scale validated systems/content when useful and safe; do not manufacture hours through repetitive resource costs. Keep honest AI-assisted/procedural provenance, editable sources and real anchor measurements. No personal-photo/art copying. Individual actual cockatiel art/animation/introduction approval remains outstanding; keep gift inclusion disabled/absent otherwise. Human creative-session review, final art/audio/haptics/readability/pacing, broader device/thermal/offline, portable signing recovery and final shipping-package acceptance remain open.

## Integration recommendation

No main merge is authorized by this handoff. Preserve linear validated commits on the development branch. The validated infrastructure is retained at fixed checkpoint/approved-atelier-foundation for a reviewable baseline/preparation/handoff PR; recommend consolidating that known-good foundation into main now **when the developer authorizes it**, while Atelier implementation continues separately. After the complete slice passes technical/device gates and human creative review, recommend another reviewed consolidation before large content growth. Do not merge unfinished editor/schema work merely to make main look current. Until authorized integration occurs, the documented development branch is the resume source of truth.
