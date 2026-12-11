# Verification evidence and procedures

- `tests/page_width_test.gd` covers every page, the opening, the first-Keeper dialog, the place scene, the nook dialog and each Keeper editor tab. It checks that no visible control extends past 540 px. It is registered in run_checks.
- `tools/android_sanctuary_qa.py` is the real-tap phone walk of M1–M6 on the QA package. Results are in ANDROID_QA.md.

- `tests/merge_flow_test.gd` covers Tidy order, single-pass Pair up (no chains, nothing spent, top tiers left alone, a full basket half freed), wish wants, the UI wish marks, merge-partner edges, the buttons and saving, recipe routes and the Gather shortcut, and the first session: the first-Keeper choice creating and hanging a Keeper, and Decide later.

- `tests/wardrobe_test.gd` covers content rules (the eight named collections, each colour in one collection, starter looks with starter pieces only), sources and how-to text, and that looks keep the face, skin, eyes and hair shape. It checks every look is saveable once earned, outfit capture and dress across Keepers, collection progress, and outfit save validation (slots, locked pieces, colours, names, ids, duplicates, the 12 limit, early v4). The UI part covers the Looks tab, free and locked looks, wear and Undo, saving and removing outfits, the collections dialog that keeps the sketch, the Collections page and Back.

- `tests/sanctuary_test.gd` covers nook coverage (a choice of nook for every category except the single big wall and rug pieces), moves, atmosphere availability, fallback and save validation, early-v4 loading, and the UI: the Arrange card, the nook preview changing nothing, the move note, Place it here, saving, Undo, locked lights explained, and the candlelit tint and glow on Home.
- `tools/room_review_raster.gd OUT.png [scale] [atmosphere]` renders the room for composition review.

- `tests/journal_test.gd` covers content rules (each project finishable more than one way, each colour with one source), visibility by friends, colour families (skin excluded), readiness, one-time permanent rewards, save validation and early-v4 loading, and the UI: the Home entry and ready count, the ready announcement on placement, idea marks, Finish only when ready, the reward dialog, the colour in Keeper swatches, the remembered reward, and Back.

- `tests/companions_test.gd` covers content validation, contextual lines and hints, one-time notes, favourite matching, Keeper companion links (validation, reload, clearing, early v4 documents, removal) and the UI: hearts, the bubble's in-room placement, Grimoire "Loves", the Sketchbook companion choice and the portrait badge.

Player journeys:

- `tests/player_journey_review.gd` plays a fresh save through the button handlers, counts taps and prints a progression report. It checks that every familiar and every Wanderings find is reachable through normal play. It measures effort and structure, not enjoyment.
- `tests/wander_test.gd` covers content rules, the v4 record and its migration (v3 and the genuine v1 phone save), one-time rewards, colours in the Keeper swatches, map → place → find, Back, and notes in the Grimoire.

Component-pack contract: tests/keeper_component_pack_test.gd (in run_checks.ps1) checks every Keeper catalog's layers. Each must decode, align to the 512×640 frame (raster at exact multiples, never smaller), be non-empty, have transparency unless it is a background, and keep recolorable layers grayscale. It also checks ramp tint math and validation, and synthetic 1024×1280 PNG accept/refuse cases. To check a new pack: `--script tests/keeper_component_pack_test.gd -- res://content/<pack>.json`.

Painted pilot v2: tests/keeper_pilot_v2_test.gd (375 checks, in run_checks.ps1) validates every v2 look with the real catalog rules, rasterizes all 70 layers and guards the swap contract against the live v1 catalog; full suite passes. Review renders: `godot --headless --audio-driver Dummy --path . --script tools/keeper_review_raster.gd -- OUT.png SCALE COLUMNS catalog=res://content/keeper_portraits_v2_pilot.json section=review_looks|expression_looks [room=res://assets/environments/burrow-painted-v2.png]`. Host evidence and art review material only; v2 is not on the phone.

Keeper Sketchbook on the Moto G (QA22, 0.3.0): `tools/android_keeper_sketchbook_qa.py` run 4 passed 27/27 real-tap checks end to end from an existing v3 save (create/name/colors/independent eyes, schema v3 with unchanged source backup and animal data, draft cleared on save, locked keepsake previews but cannot be saved, second independent Keeper, Cancel, dirty Back save/discard prompt, process death with separate draft survival then recover and discard, duplicate, delete confirmation, framed portrait in the room granting nothing, whole-state restore after force-stop, both Moonburrow processes stopped). Report .tools/android-release-qa/keeper-sketchbook-v1-run4/sketchbook-report.json (ignored). Sampled PSS 227.5 MiB before → 251.5 editor → 243.9 room portrait → 236.2 restored over 428 s (sparse samples, not GPU/thermal/leak certification). Same-key QA21→QA22 update kept exact QA hashes and v1/v2 backups; main save byte-equal. QA21 run 1 verified actual device v2→v3 with exact `.v2-original`. Host: full `run_checks.ps1` passes with keeper_sketchbook_test 80 checks. Host timing (tests/keeper_performance_review.gd, headless, CPU-side only): 64-Keeper Sketchbook build 147 ms (was 253 ms before the shared catalog parse), editor choice 21 ms median; not phone or GPU evidence.

Keeper Sketchbook checkpoint (0.3.0): .tools/keeper-sketchbook-checks.log full headless pass including tests/keeper_sketchbook_test.gd 77 checks — v1→v3 and actual native v2→v3 with exact .v1/.v2-original, conflicting-backup fail-closed, record isolation/deep copies, name/notes bounds, revision conflict, locked keepsake refusal, earned keepsake reuse at zero cost, frame hang/edit/delete cleanup, failure injection, separate draft profiles, future-version protection, UI create/colors/locked/undo/notes/dirty-leave/save/duplicate/cancel/hang/visit/delete, restart and draft resume. Native desktop render (.tools/keeper-sketchbook-render.log, screenshots ignored) inspected by Claude. No phone result yet.

Final portrait checkpoint: .tools/keeper-pilot-final-checks.log full headless pass includes41 host safety/logging tests, portrait192 and native-source-fixture19 plus prior suites; native renderer196 remains scoped desktop evidence. Real Moto G QA19 exercised six looks, independent color pair,12 repeated transitions and lifecycle/whole-state retention; QA18→19→20 exact-hash updates and reopened viewer pass. Five sampled memory points over112.844s peak249.3MiB PSS and return216.6MiB, with no shipping/thermal/leak certification. All six captures inspected by Codex, not developer art approval. ANDROID_QA.md and keeper-native-pilot-v1.json record actual methods/limits. New fixtures reproduce synthetic native source bytes by matching both full byte/semantic oracles; they do not claim a raw run-as release-file extraction or schema3 migration.

Coordinated Keeper pilot: .tools/keeper-pilot-checks.log full headless pass includes 192 new portrait checks/39 host guards and all prior suites. Native Compatibility run .tools/keeper-pilot-render.log passes 196 and exports actual contact sheet, layer, thumbnail and illustrative room studies. Actual resource decode/import caps, frame/anchor compatibility, free/locked ownership distinction, invalid choices/colors and private materials/shared textures are covered. Codex inspected assembled output and corrected paired-eye orientation before the published pilot revision. No saved Keeper, native phone portrait, human art-quality or enjoyment acceptance is implied. KEEPER_PORTRAIT_PILOT.md records the exact source/artifact boundary.

Physical safe checkpoint: 0.2.1 QA18 passes eleven recorded assertions covering actual v1→v2 commit/exact original backup, APK-retained draft recovery, locked Save, independent duplication/edit, linked room display and whole-state force-stop restore. Both apps stopped/main bytes unchanged. Detailed scope and unrun animal acquisition/resident/performance cases are in ANDROID_QA.md. This safely checkpoints reusable infrastructure before the humanoid-primary amendment; it does not satisfy portrait or human-quality acceptance.

0.2.1 refresh fix: .tools/atelier-refresh-checks.log full headless pass (39 host; UI19 now checks repeated stable names). Native UI19 and effects150 also pass after shader/label/lifecycle correction; desktop editor capture inspected. QA17 real taps reached naming, lop/split/color/head selection; a later selector failure exposed the refresh naming defect. Dirty draft is preserved for QA18 continuation. Main/QA committed files were still original v1 at that point; opening/previewing alone correctly did not force migration writes.

Connected native desktop regression: .tools/atelier-render-checks.log completes successfully, including full headless suites and native first-loop input, 20 layouts, guidance99, Grimoire1136, ambience60, ingredients120, offerings32, decoration/edge checks, supporting44 and effects150. Recipe-order regression now scopes recipe panels and keeps projects below available offerings. Subsequent QA reporter parse check, UI18 and audio58 pass after adding a shared 600ms resident-cue burst limit. These are workstation results; Android and human evidence remain separate.

Connected source 0.2.0 checkpoint: full headless wrapper passes in .tools/atelier-pre-device-checks.log (37 host safety tests, asset32/state44/UI18/resident10 plus prior suites). Desktop Compatibility UI18 also passed and captures were inspected. Original touch suite now executes 204 passing checks due to longer connected pages. Regression initially caught duplicate guest signal wiring, removed; rerun has no error markers. Android QA update verifier has an explicit v1 migration option requiring unchanged legacy projection plus exact original-byte backup; default remains exact hash comparison. Actual native migration is upcoming, not implied by these host checks.

December 8 v2/domain checkpoint: full headless wrapper passes in .tools/atelier-state-checks.log, including 36 host guards, 32 asset and 44 new Atelier state checks. Complete physical-v1 migration, exact immutable source backup, subsequent-write retention, independent duplication/editing, linked deletion, reusable once-only craft, malformed sections and failed writes/backup conflicts are covered. Legacy audio and separate-process restore assertions now expect explicit v2 additions; original v1 fixtures are retained. Native migration, editor, draft recovery and resident behavior are not yet verified.

December 8 approved Atelier pilot: full headless wrapper (36 host safety tests plus existing Godot suites and new 32-check atelier_assets_test.gd) passed in .tools/atelier-assets-checks.log. Desktop Compatibility pair rendered/inspected at .tools/atelier-pilot.png. Definitions, both-base accessory support, locked-preview distinction, invalid RGBA and material isolation are covered. No phone or human creative-quality claim; see ATELIER_ASSETS.md. Complete expanded acceptance remains pending.

Current runtime: alpha 0.1.13; protected original baseline tag baseline/original-alpha-0.1.12. Expanded source and its scoped host evidence are recorded above. EXPANSION_ACCEPTANCE.md defines remaining native/human gates; do not treat every proposed case as passing. Detailed historical test evolution remains in DEVELOPMENT_LOG.md and the tagged prior TESTING.md.

## Current headless checks

Added Dec 8 (depth /goal), all in `run_checks.ps1`:

| Suite | Scope |
|---|---|
| ideas_test.gd | 25 checks: Home ideas, order, tap-through destinations, Follow |
| familiar_depth_test.gd | 34 checks: light and explored-place lines, per-session, treat sharing (domain and UI), save |
| exploration_depth_test.gd | 20 checks: finale visibility, the island's story, Feeds lines, find stage and swatch |
| collection_preview_test.gd | 11 checks: preview of a look still to find changes nothing, follow from preview, reward colour on the Keeper |
| keeper_integration_test.gd | 13 checks: swap rehearsal behind IDs, refusals, export exclusion of unused Keeper art |
| playtest_entry_test.gd | 5 checks: the playtest chooser fits 540 px |
| test_android_release_isolation.py | adds the playtest staging test (own package, seeded established save, QA runtime absent) |

Claim the exclusive session in AGENT_HANDOFF.md, then run `python tools/agent_session.py run --agent codex -- powershell -File tools/run_checks.ps1`; it imports the project and fails on Godot error logs as well as nonzero process exits. Tests use isolated user://test-* files, never live moonburrow.json. The final baseline run passes:

| Suite | Actual scope/result |
|---|---|
| test_runner.gd |44 gameplay checks, 0 failures: forage/move/merge/store/harvest, crafting/discovery/currency, invalid actions, decor, save/recovery |
| progression_test.gd | Eight discoveries/five milestones, all 18 decor funding/place/remove/restore in 114 domain actions; no grants |
| save_safety_test.gd |51 adversarial save/content checks; corrupt/future/duplicate/unknown/impossible references protected |
| baseline_save_test.gd |11 checks of actual complete physical-v1 fixture: all legacy fields, no load rewrite/reward replay, original-byte backup and reload |
| asset_audit.gd |46 painted sprites/import/alpha checks, 28.7 MiB estimated RGBA; not measured GPU/app memory |
| input_test.gd | First loop via actual injected mouse/touch events; default 540×960, additional tall/wide under -Render |
| touch_scroll_test.gd |193 checks/four sizes: button/card/room/familiar/toggle drags, no accidental actions/dialog/save writes, ordinary jitter taps |
| audio_test.gd |58 checks: two decoded loops, six distinct cues, eight independent mix combinations, pause/resume/release |
| audio_compatibility_test.gd |22 checks: old missing ambience, exact preservation/no load rewrite, silent default, invalid-present values, backup/future protection |
| back_navigation_test.gd | Six engine-policy/routing checks; real phone keys are separate evidence |
| launcher_icon_review.gd |22 headless icon/preset/safe-shape checks; not native launcher appearance |
| persistence_process.gd | Separate write/read Godot processes restore exact committed expected state |

Current catalogue totals are 114 domain actions/163 core taps for collection, not 584 actions or measured human minutes. The earlier extra-funding route was removed by the final milestone adjustment documented in BALANCING.md. Numeric bounds and JSON types remain validated.

### December 10 additions

- `tests/long_session_review.gd`: an evening of 970 actions with 64 Keepers; nothing piles up, no Keeper is missing while scrolling, and how long each action holds the game (desktop, headless: not phone times).
- `tools/small_scenes.gd -- --check`: the small pictures on the map are made from today's paintings. After changing a painting, run it without `--check`, import, and add to Git.
- `tests/progression_audit.gd`, `tests/save_resilience_test.gd`, `tests/content_ledger_test.gd`, `tests/test_android_preflight.py`, `tests/test_android_gift.py`: see GAMEPLAY_POLISH_REPORT.md, sections 8 to 12.
- `tests/creative_evenings_test.gd`: three tales told at once in scraps, 64 Keepers, somebody dear let go, 300 evenings of dressing up.
- `tests/idle_hands_review.gd -- STEPS [PLAYER [SEED]]`: seven players press the game's own buttons. The suite runs 120 steps each; try 900 with several seeds after changing a page. Each player and seed has its own save, so different ones can run together, but never the same one twice.
- `tests/sketchbook_pages_test.gd`, `tests/tale_retelling_test.gd`, `tests/tale_lint_test.gd`, `tests/workshop_test.gd`, `tests/layer_kit_test.gd`, `tests/test_character_docs.py`: see CREATIVE_LONGEVITY_REPORT.md.
- `tests/hex_stone_test.gd` (December 11): Hex's adventure. Every spoken line against the approved document; 18 combinations both ways round; names; a second favourite; put away and reopened at every step; saves from before the story was rewritten; telling it again; the visit afterwards.
- `python tools/save_kill_review.py` (by hand, not in the suite): kills a real process while it saves.
- A full pass of `tools/run_checks.ps1` stamps exactly these files as tested; `tools/preflight.py` asks for that stamp before a build.

## Native rendering and packaged evidence

**Any phone's shape, without a visible window:** `python tools/viewport_review.py s26-ultra` (or `moto-g`, `s26-ultra-fhd`, `short-16x9`, `WIDTHxHEIGHT`). Windows only. It also plays Button's tale through (screens `button_1_offer` to `button_6_memory`), and assumes a camera cutout (`--cutout PIXELS`; the defaults are guesses). Review evidence, not a pass/fail test; limits in S26_ULTRA_REVIEW.md. `tests/screen_fit_test.gd` is the pass/fail test for safe areas, the room's size and the larger Keeper layers.

`powershell -File tools/run_checks.ps1 -Render` runs the broader visual/input suites. The complete 0.1.12 rendered checkpoint passed with the initial 151-case touch test. The subsequent portrait/toggle additions have final 193-case headless/native/exported-Windows coverage, plus rerun 150 effects and 60 ambience UI checks. Do not describe that as a blanket rerun of the full rendered wrapper with 193 cases.

| Native suite | Verified coverage |
|---|---|
| ui_smoke.gd | First-loop handlers and 20 destination/layout combinations across 540×960, 360×640, 432×960, 600×800; actual captured pixel sizes/aspect |
| guidance_review.gd |99 checks/24 views (75 headless), readiness priority, real routing/focus/save/live-state cancellation |
| grimoire_review.gd |1136 checks/72 found/unknown profile views plus four partial-roster locked-card views, real NEW acknowledgements, lore/hints, flat silhouette pixels, scrolling/pinned close |
| ingredient_art_review.gd |120 populated tile rectangles/tier badges fit and remain readable in rendered captures |
| offering_art_review.gd |32 actual brew/auto-focus/altar workflows with exact consumption and available/locked ordering |
| decoration_art_review.gd |72 purchase/place/replace/visit/remove workflows, 148 shop/room/full-composition captures |
| decoration_edge_review.gd |93 checks/16 contrasting native composites; inspected exterior alpha probes distinguish transparent RGB from visible glow |
| supporting_art_review.gd |44 intro/guide/Forage/discovery views; five supporting textures 14.5 MiB estimated RGBA; gold backing contrast minimum 7.84:1 at sampled rectangles |
| effects_review.gd |150 checks: saved actions precede effects, passive touch, stale callbacks, reduced motion, bounded bursts and settled interactions |
| ambience_review.gd |60 checks/four sizes: injected slider touches, independent saved levels and simulated application notifications |
| touch_scroll_test.gd |193 native and actual exported-Windows checks. Former STOP policy fails 25; zero deadzone fails 11, proving regressions detected |

Total active sprite/support image estimate is 43.2 MiB RGBA, not app/GPU profiling. All art/audio approvals remain provisional. Native source audio 58 also passed at 0.1.11 with unchanged audio implementation; final 0.1.12 headless 58 and main smoke verify current packaging/lifecycle.

External `tests/packaged_assets.gd` runs against build/Moonburrow.exe outside source resources with matching version argument;0.1.12 loads 52 textures and passes version/exclusion checks. Exported 193 native touch checks and main/save/font/art/audio smoke pass. The external UI smoke capture-path defect was corrected to user:// and its 20-layout rerun passed at 0.1.11; current broader source visual checks are recorded above. Never use forced --quit-after as graceful shutdown evidence.

Both debug APKs pass v2/v3/same-debug-fingerprint, package/version/API/ABI/VIBRATE-only manifest and exact catalogue/personalization/notices/current module/resource audits. A separately signed non-debuggable permanent candidate passes its own signature/fingerprint/minimal-permission audit but is not installed. Exact artifacts and scope are in BUILD_VERIFICATION.md and RELEASE_SIGNING.md.

## Physical Android evidence

The current Moto G cycle is closed: actual intro/guide/first discovery, all 8 familiars/8 recipes/5 milestones, all 18 decor purchases/placements, seven slots, all eight found profiles/NEW acknowledgements, Back/Home/force-stop, full-board recovery and two same-signer debug upgrades. Complete state retained; final own-app stop and saved checkpoint verified. Unknown Morel silhouette was seen before discovery. App-PID logs have no GDScript/fatal errors in the final measured run; nonfatal OEM diagnostics are distinguished.

Two ten-minute scenarios are separate: one familiar/full board/reduced motion, and eight familiars/seven furnished slots/motion enabled. Full-room run 600.922 s/21 samples retains one PID/save, PSS 218–228 MiB, recent frame windows 84.5–89.3/s. Those short sampled windows do not prove continuous frame pacing, input latency, thermal/battery quality or leak freedom. ANDROID_QA.md and android_device_results.json contain exact specs, methods and limits.

Reusable main CLI: `python tools/android_device_qa.py discover|devices|inspect|install APK|launch|stop|capture NAME|save|memory|logcat|back|home|tap X Y|swipe X1 Y1 X2 Y2 MS`. Pair privately via `pair IP:PAIR_PORT`, then discover/connect the different current endpoint. No fixed address or stored code. Main CLI accepts --serial/MOONBURROW_ADB_SERIAL; other probes accept explicit --serial and unique mDNS transport. Foreground/keyguard/model/package guards restrict operations to Moonburrow.

`android_collection_probe.py RECIPE` prepares pantry through actual touches at the measured 720×1600 layout. Observed `--brew X Y`, `--altar X Y`, `--buy X Y`, `--place SLOT X Y`, `--remove SLOT X Y`, `--profile X Y` perform saved-state assertions and captures. Profile navigation identity requires visual inspection in addition to marker checks. Allow inertia to settle and re-observe positions after card-height changes; stop shell sequences on nonzero child exits. Two caught coordinate misses left progress unchanged and were rerun with fresh positions.

`python tools/android_idle_probe.py --seconds 600 --interval 30 --label SCENARIO` records own-app memory/PID and recent app-surface actual-present ring windows, excluding pending/zero fences. Foreground must remain unchanged during a run. Raw evidence stays ignored under .tools/android-qa; tracked summaries omit identifiers/endpoints/private content. It compares complete semantic save state afterward. An absent app pidof exit 1 is expected, not a transport error; other failures remain errors.

## Save and signing procedures

Main user://moonburrow.json, rolling .bak and validated .tmp; damaged primary is preserved before fallback. Unsupported future/both-invalid saves become read-only with notice. Copy files before repair; never delete unknown IDs to make validation pass. Windows data lives under %APPDATA%/Godot/app_userdata/Moonburrow; Android uses its own private sandbox. New migration must retain original-byte backup explicitly; see SAVE_MIGRATION_PLAN.md.

Actual permanent-key creation/private-key verification, guarded no-overwrite/rotation, repository rejection, ACL/environment restoration, redacted log/decompressed-APK checks and candidate builds pass. Verify works in PowerShell 5/7. Interactive portable backup/separate-media recovery and permanent-signature device/update acceptance are not run. Existing debug installation is preserved; see RELEASE_SIGNING.md.

## Outstanding acceptance

Human unassisted flow, enjoyment/pacing, speaker/headphone mix/haptics, physical cutout/launcher judgement; broader rapid/multitouch, lock/external interruption, explicit radio-off and sustained interactive thermal/battery checks; isolated corrupt-write device recovery; portable signing recovery and final accepted permanent-signature APK installation/update. The app has no INTERNET permission and no runtime services, but this does not mean radio-off testing occurred. No final release acceptance is claimed from automation.

## December 8 expanded-design preparation validation

Documentation consistency checks passed: 50 local Markdown links resolve, all three canonical supplied archives retain their complete normalized text and original-source hashes, the baseline tag resolves to the recorded commit, and all three preserved artifact sizes/SHA-256 values match. Catalogue counts, the complete physical-v1 fixture, milestone reward and recorded device results remain unchanged. The manifest still has 66 records with unchanged asset IDs/paths/approval statuses; its generator compiles and regenerates identical output. Persistent review instructions occur once, and proposed contracts/acceptance cases are labeled accordingly. Git whitespace checks pass.

These are documentation/archive/artifact checks, not newly executed gameplay or physical-device cases. No production code or assets changed in this milestone, so existing runtime evidence remains scoped to the original alpha; no new export or broad gameplay rerun is claimed. The local inspection helper first compared repository LF against checkout CRLF bytes; normalized newline comparison corrected that harness mismatch without changing authoritative data.

## Repeated passive-input follow-up

`python -m unittest discover -s tests -p test_android_passive_input_probe.py` passes nine host-only safety tests without contacting ADB. The new passive-input probe compiles, its observed profile validates offline, and the actual physical route passes twice: 74 taps plus three Home/resume and force-stop/restart cycles per run, preserving the complete save. A further 12 modal-shield taps and Back retain the profile/journal route and state. The logged repeat and final modal process have no captured script/fatal markers. Final save is byte-identical and own app stopped.

See ANDROID_QA.md and android_device_results.json for timing, screenshots reviewed, exact limits and reuse commands. The raw reports deliberately retain a separate visual-review requirement. No production game source/assets changed, no APK rebuild was needed and no expanded-feature test is implied. Simultaneous multitouch/economic-action bursts and external interruptions remain untested.

## Isolated release-engine QA and standard host checks

The final `powershell -NoProfile -File tools/run_checks.ps1` run passes 25 host-only tests (16 release isolation, nine passive input), headless import and every existing Godot suite listed above, including 193 touch-scroll cases and process restoration. The wrapper now requires Python 3.9+ and runs host safety tests before Godot. Initial Windows PowerShell 5 execution treated unittest's normal stderr as an error; scoped capture/actual exit-status handling corrected that wrapper. No full -Render rerun is claimed for test-only infrastructure changes.

Two isolated permanent-key ARM QA APKs are non-debuggable and use the release engine. Actual Moto G intro/guide/forage/merge/store/brew/altar discovers Button, then buys/places the mirror. Code 13→14 install-r retains exact committed-file byte and semantic hashes; main debug save stays byte-identical. Back/Home/resume and force-stop/restart retain semantic state. An ordinary post-load save rewrites numeric serialization, so byte equality across that save was an over-strict initial lifecycle assertion; the update itself preserves both hashes. Main/QA foreground boundaries are tested on host and device. Final app log has no script/fatal markers; both own apps stopped.

Normal signed Build also passes after the helper changes, to a distinct uninstalled verification artifact. Actual APK resource/project inspection finds QA entry/feature in QA artifacts and absent in normal output; three decompressed APKs/nine relevant logs contain no actual signing password or private signing filenames. Default source-version derivation, existing-QA-artifact refusal/unchanged hash and caller signing-environment restoration pass. The first code-14 combined import/export crashed on Windows during font import; separate import/export subsequently completes, with root cause still unresolved. Full details/limits: [ANDROID_RELEASE_QA.md](ANDROID_RELEASE_QA.md).

Controlled host-check exit 7 stops the standard wrapper before Godot starts. The final 25 host tests were rerun after tightening the exact activity boundary and refusing credential staging; original catalogue/complete-v1 fixture, three baseline artifacts, source-document hashes and 40 local links also remain valid.


## Exact installed-package presence follow-up

The host suite now passes 26 tests. A new regression covers the Android substring-filter result containing both main and QA, plus absent/false-prefix outputs. Device.installed() uses exact package-line membership; both installers share it. Actual authorized-device queries detect both installed Moonburrow packages. This prevents the main update command from skipping its pre-update save snapshot once QA exists; no application data was modified by this query.

## Alpha 0.1.13 guidance verification

Final full headless wrapper passes 26 host checks and all existing Godot suites. Additional headless Grimoire review passes 976 checks. Native source and actual exported Windows each pass 1136 checks/72 profile views/four lock-card views, including zero/met/remaining prerequisites, partial-roster singular/plural, hidden identities and read-only state. Targeted native offering32 and UI20-layout/first-loop checks pass. Windows outside-source audit loads 52 textures from version 0.1.13 and packaged main smoke exits cleanly; no full -Render rerun is claimed.

Both Android APKs pass scheme/certificate/package/API/permission/feature checks and contain identical compiled app.gdc bytes despite their separate signing/engine variants. Actual QA update/hint inspection and main complete-save update/lifecycle pass with exact state retention. Agent inspected phone unknown/known/room and recipe captures; first early post-update capture was still the splash, so it is not readiness evidence. Both apps finish stopped. Preserved baseline copies and the explicit code-13 main update fixture remain intact. Full scope/artifacts: BUILD_VERIFICATION.md and ANDROID_QA.md. Catalogue/economy/schema/art/audio remain unchanged; human quality, broader physical cases and expanded features remain open.


## Agent-independent foundation

Under an exclusive Codex session, the full headless wrapper passes all existing Godot suites and 36 host-only tests (26 earlier guards plus ten ownership cases). Actual OS locking excludes a child process; controlled release invalidates capabilities; stale metadata, other agent/checkout, outdated main and missing SDK ownership are rejected. Checkout-repair ownership permits branch recovery but not main build/device work. A live second-agent claim against the real holder is refused without changing its owner record. Authorized SDK inspection succeeds and main save hash remains unchanged. No extra phone input/runtime/art change or APK export was needed for this host-only foundation.

All automated test/build/ADB commands now require the session wrapper documented in AGENT_HANDOFF.md. The existing 0.1.13 device/rendered/artifact results remain separately scoped. Roadmap approval is complete, while all expanded runtime acceptance cases remain unimplemented/unrun until their actual milestones.
