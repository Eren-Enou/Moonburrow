# Verification evidence

## 0.1.12 current scrolling/full-collection evidence

Final headless wrapper passes with 193 touch-scroll checks. Source native and exported Windows193-case tests pass at four sizes: enabled/disabled purchase, painted card, journal, ready brew, sanctuary room/portrait, settings toggle, no unexpected actions/dialog/save writes and ordinary jitter taps. Controlled old STOP policy fails 25 checks; zero deadzone fails 11. The full -Render checkpoint used the initial 151-case test; final portrait/toggle additions have 193 plus rerun 150 effects/60 ambience UI evidence. Exported 52-texture/version and main smoke pass. Android update/button/card swipes, all 8 familiars/all 18decor and complete-state lifecycle retention are actual phone results, not desktop simulation. Full-room probe is still running at this checkpoint.

`python tools/android_collection_probe.py RECIPE` prepares pantry using real input and exact saved-state assertions. `--brew X Y` / `--altar X Y` / `--buy X Y` / `--place SLOT X Y` / `--remove SLOT X Y` use observed controls; prepare/altar targets differ by recipe/familiar ID. Close overlays first, use the measured720×1600 layout only, allow swipe inertia to settle and halt shell sequences on nonzero exits. Pairing/transport remains dynamic. The PID helper treats Android pidof exit 1 with empty output as expected app absence; other failures remain errors.

## December 8 physical and three-channel checkpoint

Actual Moto G results, device specs and limits are in ANDROID_QA.md and machine-readable android_device_results.json. Current headless wrapper passes, including 58 audio checks, 22 legacy-audio save checks, six Back-policy checks and separate-process restoration. Source native audio (58) and ambience UI (60 across four sizes) pass. Exported Windows independently passes 58 audio, six Back-policy, 60 ambience UI, 52 texture/version checks and first-loop/20-layout smoke. The external smoke capture path was corrected to user:// after its initial failed run. These simulated notifications/touches are distinct from the phone's actual first loop, six Back events, update/save retention and ten-minute probe.

Reusable commands: `python tools/android_device_qa.py discover`, `devices`, `inspect`, `install build/moonburrow-debug.apk`, `launch`, `save`, `capture checkpoint`, `memory`, `logcat`; `python tools/android_idle_probe.py --seconds 600 --interval 30 --label full-board-one-familiar`. Use global `--serial`/MOONBURROW_ADB_SERIAL for ambiguity. `pair IP:PORT` privately prompts for the temporary code; connection endpoint can differ. Raw outputs are ignored, public summaries omit identifiers. No uninstall/data clear. All-render baseline remains the prior 0.1.9 suite; do not relabel it as a full 0.1.11 render rerun.

Use the commands in README.md. Import before testing after adding scripts/assets. Tests use isolated `user://test-*` paths; never the live player save. All test-result screenshots/logs are ignored.

## Domain rules

`tests/test_runner.gd`: initial 24 checks for fresh forage/merge/store/craft/Button/discovery rewards/decor, invalid operations, full-board recovery, tier ceiling, complete save restore and corrupted-primary backup recovery. Passed at initial checkpoint in Godot 4.5.2.

Expanded suite: 44 checks, adding exact rewards for all twelve ingredients, valid empty-slot movement, bounds/empty-source rejection, insufficient/duplicate purchases, unowned placement, locked recipe and unsatisfied discovery consumption safety. Latest execution: zero failures.

`tests/progression_test.gd`: normal gameplay, no granted resources, obtains eight familiars, awards five stages once, funds all 18 decorations, places/removes each and saves/restores the completed collection. Passed: 0 failures, 114 actions through final discovery and 584 total actions including catalogue funding. Domain actions are not touch counts or human timing.

`tests/save_safety_test.gd`: malformed schema/currency/inventory/content, duplicate/unowned placements, future saves, damaged versions, missing references/cyclic merge chains/impossible conditions. Run after save/content changes. Unsupported saves must retain exact source bytes and never silently reset.

Latest safety run: 51 checks, zero failures. It exposed a string-version comparison error, which was fixed with explicit numeric validation. The check wrapper inspects Godot logs, since GDScript errors can otherwise coexist with process exit code 0.

## Separate process restoration

Run two independent Godot processes:

```powershell
.tools/godot/Godot_v4.5.2-stable_win64_console.exe --headless --path . --script tests/persistence_process.gd -- write
.tools/godot/Godot_v4.5.2-stable_win64_console.exe --headless --path . --script tests/persistence_process.gd -- read
```

Read phase compares all persistent fields against a committed expected fixture, including mixed board positions, inventory, collection, placements, milestones, tutorial and settings. This checks actual process restart, not just JSON serialization in memory. It does not simulate force-kill during an Android filesystem write.

## Presentation

`tests/ui_smoke.gd` executes the main scene's first-loop handlers and renders all five destinations at 540×960, 360×640, 432×960 and 600×800. Current run: 20 combinations pass with no horizontal overflow/runtime errors; logical aspect and actual captured pixel dimensions match each requested window. It opens a temporary native game window; screenshots are saved in `test-results`. This is automated desktop UI coverage, not physical Android verification. Inspect captures after art/layout changes; profiles/settings, all familiar/decor positions and reduced motion remain separate checks.

The initial tests used the default `keep` aspect and checked only content bounds. Investigation during 0.1.2 found the file named `Craft-432x960.png` actually measured 432×768: the game was letterboxed within the taller window. Those earlier results did not prove full-window use. Changed project aspect to `expand` and added pixel-size/aspect assertions; all four current captures now match the actual requested dimensions. Filenames alone are never sufficient evidence of resolution coverage.

`tests/input_test.gd` injects pointer and screen-touch events through Godot Input, navigating intro/guide, foraging exactly two ingredients, merging, storing, crafting and discovering Button. Passed with clean logs. This exposed an immediate remove_child during button event propagation; replaced screen cleanup with hide plus deferred queue_free. It remains synthetic desktop input, not physical Android touch verification. Default run uses 540×960; `-- --tall` and `-- --wide` use 432×960 and 600×800. Coordinates are transformed from logical controls to window pixels with the viewport stretch transform. Both additional configurations run with real rendering under `-Render` and pass the complete first loop.

`tests/asset_audit.gd`: all twenty-eight painted source PNGs (eight familiars, twelve ingredients and eight offerings) are 1254×1254 with transparent corners; familiar imports are 512×512, ingredients/offerings 256×256. The audit rejects empty/opaque-background sprites and over-budget imports. Latest run: zero failures, 28.7 MiB estimated uncompressed imported RGBA pixels, not a GPU profiler result. Final art edge cleanup/physical phone readability remains outstanding. Screenshots with the full roster use an isolated presentation fixture; the separate progression test proves ordinary gameplay reachability without granted resources.

`tests/ingredient_art_review.gd`: a separate populated-board presentation fixture renders at the four sizes above. Checks all 120 displayed tile rectangles fit within the scroll area, each numeric tier label matches content, and captured dimensions match the requested window. Zero failures. Captures `test-results/Ingredients-*.png` allow silhouette/readability review. Runs with `tools/run_checks.ps1 -Render`. The input test taps directly on a tier label to verify it does not intercept ingredient touch selection.

`tests/offering_art_review.gd`: 32 recipe/size workflows stock each recipe's requirements in an isolated presentation fixture, activate its actual brew button from a scrolled position, verify automatic visibility of the prepared art/altar action, verify exact pantry consumption, activate the correct altar action and verify intended familiar/one-offering consumption. Also checks available pages precede sealed pages, whole cards are visible when they fit, and captures have the requested pixel size. Latest run: zero failures. These fixtures are separate from normal-resource reachability; screenshots are `test-results/Offering-<id>-<width>x<height>.png`.

`tests/decoration_art_review.gd`: 72 decoration/size workflows at the same four portrait sizes. Isolated funds/roster fixtures buy each treasure through its actual UI button, check the exact cost and retained card focus, replace an owned same-category decoration where one exists, visit Home through the new action, check the correct painted texture and room bounds, and tuck the treasure away while preserving ownership and currency. The run captures 144 individual shop/room views plus four full-roster/seven-slot compositions. It is synthetic desktop handler/layout coverage, not physical phone interaction or normal-resource progression. Run with rendering and inspect `test-results/Decor-*.png`. Faint glow on four original candidates remains an explicit visual review issue. Slot dimensions and required descriptions now have adversarial content validation coverage.

`tests/supporting_art_review.gd`: validates source corner alpha (opaque for scenes, transparent for wordmark), 1024px import caps for three backgrounds plus logo/opening illustration (14.5 MiB estimated imported RGBA pixels), matching engine boot-logo configuration and zero forced splash display time. It checks/captures 44 opening/guide/Forage/eight-discovery views at four sizes: pinned actions fit the viewport, tutorial actions lead into Forage, scenery cannot intercept input, correct familiar/backdrop bindings fit the stage, reduced-motion characters appear immediately and close actions work. It is a presentation fixture, separate from actual discovery rewards and normal-resource tests.

The supporting review also samples rendered pixels behind the three gold Forage labels after making only their glyph colors transparent, retaining native label backing panels and layout. Uses the sRGB relative-luminance contrast formula over fully covered pixels inside the scaled label rectangles. Current minimum is 7.84:1 across the four sizes (the taller portrait result is 8.22:1). Initial unbacked scenery failed; native dark panels corrected it. This is desktop rendering evidence for these labels, not a general accessibility or phone-display certification. Combined active sprite/background/title RGBA estimate is 43.2 MiB, not measured GPU memory. Final wordmark spelling and scene composition were inspected visually; final human approval is pending.

`tests/packaged_assets.gd`: external audit executed by the exported Windows EXE from an empty working directory. Verifies it is not using development resources, reads the packaged catalogue, checks the requested build version and loads all 52 referenced environment/title/familiar/ingredient/offering/decoration/application-icon textures. Repeat for each review build with its matching version argument. This script is excluded from the package; invoke the exported EXE with `--headless --script <absolute-path-to-tests/packaged_assets.gd> -- 0.1.10`. It proves actual exported texture loading, not phone GPU behavior. Current build-specific results are recorded in BUILD_VERIFICATION.md.

## Android artifact

Debug export, apksigner v2/v3 verification and aapt manifest inspection passed; APK initially about 59 MB before full painted character integration. No attached device during setup. No physical installation, offline-device, back/haptics, suspension, real frame-rate, thermal/battery, or update-save claim yet.

Debug package smoke flag: `--headless -- --smoke-test` uses `user://test-packaged-smoke.json`, loads the real main scene/resources, then saves and closes through the normal graceful audio shutdown path. Do not use forced `--quit-after` as evidence for this path; it bypasses application shutdown and can report mixer resources still in use. No live player save is touched by smoke mode.

## Required human QA

Fresh install unassisted tutorial; first familiar under a few minutes without frustration; short interruption/resume; repeated rapid taps; full-board recovery; all recipes and collection hints; affordable first decor; scrolling purchases/placements; no text clipped by cutouts; settings persist; all familiar taps target the right creature; music mute; reduced motion; Android Back; airplane-mode full loop; pause/force-close; corrupted primary recovery; same-signer upgrade with progress; 10-minute idle/performance observation on intended device. Record device/model/OS/build/check result and defects, never infer these from desktop tests.

## Save recovery

Main save `user://moonburrow.json`, backup `.bak`; temporary `.tmp` writes are validated before replacement. A damaged primary is copied with a `.damaged-<timestamp>` suffix before fallback recovery. If both main/backup are invalid or schema is newer, saving is disabled with an on-screen explanation. Copy all files before manual repair. On Windows, user data is under `%APPDATA%/Godot/app_userdata/Moonburrow/`; Android uses the app's private data directory. New sanctuary reset requires explicit confirmation and preserves the previous main file. Unknown IDs must be repaired or migrated deliberately, not deleted from user state.

## Android host preflight and QA exports

The additional Android Emulator QA preset preserves all primary Android platform options except ABI, and its extracted current/baseline catalogues match their source revisions and preserved baseline. Both APK signatures and increasing versions verify; ARM artifact hashes remain unchanged. The bootstrap installer ran successfully and its matching-revision rerun is idempotent. The PowerShell launcher parses and its real acceleration guard refuses this unsupported host as expected. Its later create/start branch is not yet exercised. Modern and archived software emulator attempts did not reach a usable guest, so no app input/save/lifecycle/update test ran. See ANDROID_QA.md for exact evidence and remaining commands. Game source did not change during this QA preparation; the previously passing rendered suite was not rerun unnecessarily.

## Feedback animation and audio

`tests/effects_review.gd`: 150 checks pass with rendering at 540×960, 360×640, 432×960 and 600×800. Real action handlers verify immediate saved merge/craft/place/harvest/discovery results before visual completion; correct destination/recipe/decor effect origins after layout/scroll; actual touch selection through an active effect; stale callback cancellation during rapid merges/navigation/reduced-motion changes; invalid-merge and ordinary-move suppression; one-time sanctuary placement highlight; exact +8 harvest/+25 welcome-milestone feedback; no duplicated resources on expiry; immediate discovery dismissal; reduced-motion bypass; bounded burst flood cleanup; rapid familiar taps returning to their layout origin; and settled, passive menu transitions. Captures are `test-results/Effect-*.png`. Fixture resources are isolated from normal-resource reachability and player saves. The +0-Dust initial-stage banner is suppressed while all milestone IDs/rewards still advance normally.

`tests/audio_test.gd`: six distinct original PCM cues (interface, merge, craft, discovery, placement, familiar) pass format/rate, short duration, nonempty/distinct samples and peak-headroom checks. Separate music/SFX mute behavior and playback/stream release pass. Numeric/sample checks are not human mix/listening approval. The rendered UI smoke now waits for the brief navigation fade to settle and asserts full opacity before captures.

The transient effects module uses no new bitmap textures and admits at most three concurrent groups; excess bursts are dropped. Its native geometry has no frame-loop simulation when idle. This bounds the added work but is not a device memory or frame-rate measurement. The connected Moto G now passes first-loop/full-board input, ten-minute one-familiar idle, pause/resume, force-stop and debug update retention. Full-roster/decor and maximum-room performance remain pending; see ANDROID_QA.md for actual scope.

## Launcher candidate review

`tests/launcher_icon_review.gd` scans imported native SVG dimensions, essential foreground ink within the conservative 66dp safe circle, minimum mark dimensions, opaque background, white-alpha monochrome eye holes and both export preset bindings. Headless: 22 checks. Rendered: 23 checks plus `test-results/Launcher-icons-v2.png`, 18 desktop mask approximations at literal 48/64/96 pixels. This is not an Android launcher screenshot or final art approval.

`python tools/audit_launcher_apk.py build/moonburrow-debug.apk --output .tools/icon-audit-arm` verifies the compiled manifest/adaptive resource references and 20 density PNG sizes, then extracts four highest-density PNGs. Repeat for the x86_64 APK into a separate directory. Pass those directories after `--` to the headless launcher test to compare all three adaptive layers pixel-for-pixel with current imported SVGs (34 checks for both APKs). Native launcher masks, themed tint and startup presentation still require device observation.

## Decoded music playback regression

The audio test now checks the imported song's forward loop covers its decoded duration × sample rate, regardless of WAV compression. The archived v1 QOA has 285560 encoded bytes but 705600 decoded samples; byte-count arithmetic previously truncated the 32s track to approximately 6.48s. Verified the new endpoint assertion fails on the prior implementation. Playback tests seek into the later section, pause/resume, seek near the real end and confirm wrapping playback continues. Run headless, native Windows and externally against the exported Windows EXE from an empty directory. These checks prove sample bounds and advancing playback, not listening quality or Android behavior.

## Sanctuary music candidate source review

Generate with `python tools/create_sanctuary_music.py`; it writes only the versioned v2 WAV, retaining v1. Audit with `python tools/audit_music.py assets/audio/music/moonlit-refuge-v2.wav`: PCM format, peak headroom, DC offset, non-silent one-second windows, startup near zero and seam jump relative to ordinary waveform slope. Numerical source analysis does not replace ear review, especially after QOA import and on phone speakers/headphones. Current score has 1764000 decoded frames/80s; the audio test exercises its later section and complete boundary automatically. Direction feedback, source hash, instrumentation and final approval status live in audio_candidates.json. Listen at default and changed music/SFX volumes, with frequent merge/craft cues, through several loops and after pause/resume before final approval.

## Decoration transparency and design review

Rendered `tests/decoration_edge_review.gd` creates 16 native imported-texture composites on contrasting Midnight/Ivory/Moss/Amethyst backings at exact 1280×1000 pixels. It passes 93 checks: source decode/import/background coverage, 16 unique exterior alpha-zero probes, 64 rendered backing-color probes and capture dimensions. Logs distinguish clear/soft/solid alpha from colored RGB hidden under alpha zero. One initial cloud probe sampled its real top fabric; moved it above the lobe after visual inspection. This is a scoped backdrop/silhouette review, not an automated ground-truth mask for every edge. Requires rendering and fails fast under headless. Included in the wrapper's -Render suite. Generated contact sheet is test-results/Decoration-alpha-backings.png; design approvals with exact source hashes live in art_approvals.json. Phone readability remains separate.

## State-aware next-step guidance

`tests/guidance_review.gd` passes 99 rendered checks/24 views across four sizes, or 75 headless checks. Fixtures cover prepared-vs-stocked priority, catalogue-order ties, excluding locked/discovered visitors, real save/reload with JSON numeric normalization, Home button signals, focused matching recipe actions, Forage agreement, all 30 board tiles, no state consumption/false crafting effect, changed live state, stale navigation cancellation and collection completion. Rendered captures use test-results in development; external package runs use isolated user://test-guidance-captures. Test teardown waits for audio mixer release before freeing the app, avoiding the warning found in the first headless package run. Native and headless exported-Windows runs pass from an empty working directory. Tests do not establish unassisted human clarity/enjoyment. Developer's decision to play the alpha before choosing pacing is recorded separately in PLAYTEST_GUIDE.md/playtest_feedback.json.

## Complete Grimoire and real silhouette review

`tests/grimoire_review.gd` passes 1068 rendered checks/64 found/unknown profile views across four portrait sizes. It exercises journal button signals, correct art/lore/personality/affinity/rarity/offering hints, unknown identity hiding, real saved NEW-marker acknowledgements without changing other progress, scrolling and pinned close actions. Rendered unknown interiors must be a flat visible color, not merely dimmed facial artwork. Samples use five >=99%-opaque probes per neighborhood; exact-255 neighborhoods do not exist after painted-alpha resampling. A controlled one-size old-presentation recreation fails 16 flatness/visibility checks, confirming the regression is detected. Source and exported-Windows native runs pass with clean logs. Development captures use test-results; external package captures use isolated user://test-grimoire-captures. Included in future -Render wrapper; not Android GPU/readability evidence.

## Closed original baseline and committed migration oracle

The current original Android cycle is closed: all8familiars/all18decor/all8found profiles and exact acknowledgements, two debug update steps, complete-state lifecycle and the600.922s animated full-room run pass within the scope in ORIGINAL_ALPHA_BASELINE.md. Its performance samples do not prove continuous frame/thermal/battery or human quality acceptance.

`tests/baseline_save_test.gd` passes11 checks against tests/fixtures/android_complete_v1.json, a game-only sanitized actual-phone schema-1 state. It checks all legacy fields, complete collections/room/markers, no load-time overwrite, no duplicated milestone payout, first-write original-byte backup and save/reload. Additive future fields are permitted; changing schema must migrate the oracle deliberately. The final headless wrapper including that test passes with clean logs. `android_collection_probe.py --profile X Y` checks exact marker/state changes and captures each page; visual identity still requires inspection, so its report marks that review requirement explicitly.

Correction to the old progression count above: current catalogue reaches/funds the entire roster and decoration catalogue in114 domain actions, not584. The older470-action extra-funding requirement was removed by the documented final milestone adjustment; no automated count establishes human duration. Older “no phone” and pending-full-room paragraphs are historical setup records, superseded by the closed cycle.

## Permanent signing tooling

Actual New/DPAPI/private-key verification, RSA-3072 candidate signing, v2/v3/permanent-fingerprint, stable-package/non-debuggable/VIBRATE-only checks pass. Verify works under Windows PowerShell 5 and PowerShell 7. Existing-key refusal preserves exact key/password bytes; repository-contained destinations are rejected; restricted ACL, caller-environment restoration and export-log secret scan pass. A decompressed APK scan finds no key-file entries or signing password. A separate repeat candidate build validates the final native-tool wrapper without replacing the preserved first candidate. Interactive portable Backup and permanent-signature installation/update have not run. See RELEASE_SIGNING.md.
