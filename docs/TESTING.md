# Verification evidence

Use the commands in README.md. Import before testing after adding scripts/assets. Tests use isolated `user://test-*` paths; never the live player save. All test-result screenshots/logs are ignored.

## Domain rules

`tests/test_runner.gd`: initial 24 checks for fresh forage/merge/store/craft/Button/discovery rewards/decor, invalid operations, full-board recovery, tier ceiling, complete save restore and corrupted-primary backup recovery. Passed at initial checkpoint in Godot 4.5.2.

Expanded suite: 44 checks, adding exact rewards for all twelve ingredients, valid empty-slot movement, bounds/empty-source rejection, insufficient/duplicate purchases, unowned placement, locked recipe and unsatisfied discovery consumption safety. Latest execution: zero failures.

`tests/progression_test.gd`: normal gameplay, no granted resources, obtains eight familiars, awards five stages once, funds all 18 decorations, places/removes each and saves/restores the completed collection. Passed: 0 failures, 114 actions through final discovery and 584 total actions including catalogue funding. Domain actions are not touch counts or human timing.

`tests/save_safety_test.gd`: malformed schema/currency/inventory/content, duplicate/unowned placements, future saves, damaged versions, missing references/cyclic merge chains/impossible conditions. Run after save/content changes. Unsupported saves must retain exact source bytes and never silently reset.

Latest safety run: 41 checks, zero failures. It exposed a string-version comparison error, which was fixed with explicit numeric validation. The check wrapper inspects Godot logs, since GDScript errors can otherwise coexist with process exit code 0.

## Separate process restoration

Run two independent Godot processes:

```powershell
.tools/godot/Godot_v4.5.2-stable_win64_console.exe --headless --path . --script tests/persistence_process.gd -- write
.tools/godot/Godot_v4.5.2-stable_win64_console.exe --headless --path . --script tests/persistence_process.gd -- read
```

Read phase compares all persistent fields against a committed expected fixture, including mixed board positions, inventory, collection, placements, milestones, tutorial and settings. This checks actual process restart, not just JSON serialization in memory. It does not simulate force-kill during an Android filesystem write.

## Presentation

`tests/ui_smoke.gd` executes the main scene's first-loop handlers and renders all five destinations at 540×960, 360×640 and 432×960. First run: no horizontal overflow or runtime errors. It opens a temporary native game window; screenshots saved in `test-results`. This is automated UI-handler coverage, not a human touch test. Inspect captures after art/layout changes; test long text, profiles/settings, all familiar/decor positions and reduced-motion behavior as separate checks.

`tests/input_test.gd` injects pointer and screen-touch events through Godot Input, navigating intro/guide, foraging exactly two ingredients, merging, storing, crafting and discovering Button. Passed with clean logs. This exposed an immediate remove_child during button event propagation; replaced screen cleanup with hide plus deferred queue_free. It remains synthetic desktop input, not physical Android touch verification.

`tests/asset_audit.gd`: all twenty painted source PNGs (eight familiars and twelve ingredients) are 1254×1254 with transparent corners; familiar imports are 512×512 and ingredient imports 256×256. The audit rejects empty/opaque-background sprites and over-budget imports. Latest run: zero failures, 11 MiB estimated uncompressed imported RGBA pixels, not a GPU profiler result. Final art edge cleanup/physical phone readability remains outstanding. Screenshots with the full roster use an isolated presentation fixture; the separate progression test proves ordinary gameplay reachability without granted resources.

`tests/ingredient_art_review.gd`: a separate populated-board presentation fixture renders at 540×960, 360×640 and 432×960. Checks all 90 displayed tile rectangles fit within the scroll area and each numeric tier label matches content. Zero failures. Captures `test-results/Ingredients-*.png` allow human silhouette/readability review. This test runs with `tools/run_checks.ps1 -Render`. The input test now taps directly on a tier label to verify it does not intercept ingredient touch selection.

`tests/packaged_assets.gd`: external audit executed by the exported Windows EXE from an empty working directory. Verifies it is not using development resources, reads the packaged catalogue, checks the requested build version and loads all 47 referenced environment/familiar/ingredient/offering/decoration textures. Alpha 0.1.1 passed with zero failures. This script is excluded from the package; invoke the exported EXE with `--headless --script <absolute-path-to-tests/packaged_assets.gd> -- 0.1.1`. It proves actual exported texture loading, not phone GPU behavior.

## Android artifact

Debug export, apksigner v2/v3 verification and aapt manifest inspection passed; APK initially about 59 MB before full painted character integration. No attached device during setup. No physical installation, offline-device, back/haptics, suspension, real frame-rate, thermal/battery, or update-save claim yet.

Debug package smoke flag: `--headless -- --smoke-test` uses `user://test-packaged-smoke.json`, loads the real main scene/resources, then saves and closes through the normal graceful audio shutdown path. Do not use forced `--quit-after` as evidence for this path; it bypasses application shutdown and can report mixer resources still in use. No live player save is touched by smoke mode.

## Required human QA

Fresh install unassisted tutorial; first familiar under a few minutes without frustration; short interruption/resume; repeated rapid taps; full-board recovery; all recipes and collection hints; affordable first decor; scrolling purchases/placements; no text clipped by cutouts; settings persist; all familiar taps target the right creature; music mute; reduced motion; Android Back; airplane-mode full loop; pause/force-close; corrupted primary recovery; same-signer upgrade with progress; 10-minute idle/performance observation on intended device. Record device/model/OS/build/check result and defects, never infer these from desktop tests.

## Save recovery

Main save `user://moonburrow.json`, backup `.bak`; temporary `.tmp` writes are validated before replacement. A damaged primary is copied with a `.damaged-<timestamp>` suffix before fallback recovery. If both main/backup are invalid or schema is newer, saving is disabled with an on-screen explanation. Copy all files before manual repair. On Windows, user data is under `%APPDATA%/Godot/app_userdata/Moonburrow/`; Android uses the app's private data directory. New sanctuary reset requires explicit confirmation and preserves the previous main file. Unknown IDs must be repaired or migrated deliberately, not deleted from user state.
