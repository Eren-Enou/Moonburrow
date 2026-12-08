# Alpha 0.1.4 local review build verification — December 7, 2026

These are **development alpha** artifacts. No release signing or physical Android verification is implied.

| Artifact | Bytes | SHA-256 |
|---|---:|---|
| `build/moonburrow-debug.apk` | 70,400,634 | `ecb7782da2d9a15dc6d44a1fedc9ad9de3a83f8a6f364a1134c1a4a7b8b255c5` |
| `build/Moonburrow.exe` | 108,140,360 | `6178c1965a7bf5d6efbe0d5fb8f068262b4edd94c84ac677a31444225ecf155c` |
| `build/update-fixture/moonburrow-0.1.0-debug.apk` (baseline) | 62,292,528 | `060bff76dec93314adc2234b7e06d5203d40127267257cd382d3e04f6e8ced37` |

Artifacts are ignored local outputs, not committed. Rebuilding may change checksums. Sources and this record are preserved together in Git; no remote publication occurred.

## Executed checks

- Godot 4.5.2 standard imports project and launches the main scene.
- `tools/run_checks.ps1 -Render` passes with clean Godot logs: 44 gameplay/persistence checks, 51 adversarial save/content checks, full eight-familiar/18-decoration progression, 46 painted-sprite alpha/coverage/import-budget audits (28.7 MiB estimated RGBA pixels, not profiled GPU memory), mouse/touch injected first loop at three window shapes, separate-process exact restoration, 20 rendered destination/layout combinations, 120 populated-board tile checks and 32 brew/auto-focus/altar workflows and 72 purchase/place/replace/visit/remove decoration workflows across four window sizes. Also passes 44 supporting opening/guide/Forage/discovery views, five background/title texture audits (14.5 MiB estimated RGBA) and four rendered Forage-label backing contrast checks (minima 7.84–8.22:1). The combined active texture estimate is 43.2 MiB, not a measured GPU profile.
- Progression now needs 114 domain actions for all familiars and enough currency for all decor; no granted inventory in this test. Earlier 584-action result preceded final-milestone tuning.
- Rendered Forage at 360×640 shows all 30 board tiles, pantry wish and the complete one-row action bar. Inspected Home's full-roster composition with a separate presentation fixture; no actual player save used.
- Android debug export succeeds; apksigner verifies v2/v3, one signer. AAPT confirms code 5/name 0.1.4, package org.moonburrow.sanctuary, API24 minimum/API35 target and ARMv7+ARM64. Only VIBRATE permission is declared; portrait configuration is retained.
- ZIP inspection confirms all 51 active environment/title/familiar/ingredient/offering/decoration PNG import mappings and their corresponding `.ctex` textures, the actual eight-familiar/18-decoration catalogue with 350-Dust final milestone, personalization JSON, bundled font/engine license notices and exclusion of docs/tests/tools/.tools from the APK. PNG resource mappings use Godot `.png.import` metadata, not GDScript-style `.remap` files.
- Windows debug export succeeds. Launched the exported EXE (not editor source) with `--headless -- --smoke-test`: main scene, catalogue, schema, fonts, art and audio load; isolated test save writes; graceful shutdown exits 0 with no errors or stderr warnings.
- Executed external `tests/packaged_assets.gd` with the exported EXE from an empty working directory: no development resources visible, expected version 0.1.4 matched, all 51 catalogue/presentation textures loaded, zero failures. This proves resource loading from the built Windows package.
- `adb devices` returns no attached devices. No APK install/launch claim, phone touch/haptics/cutout claim, real GPU/frame-rate claim, suspension/force-kill claim or update-preservation claim.

APK also contains the exact original raw PNG wordmark required for native boot, in addition to its imported texture. Project boot-image path matches content and minimum display time is zero. The image has not been observed during native Android startup; configured/present does not imply visually verified on device.

The four rendered sizes are 540×960, 360×640, 432×960 and 600×800. Each test now asserts actual rendered pixel dimensions. Previous 432×960-named captures were letterboxed 432×768 content: prior bounds checks did not establish full-window coverage. Setting stretch aspect to expand fixes this; current captures and pixel-transformed input checks cover tall and wider portrait windows. Phone safe areas remain untested.

## Update artifact compatibility

The exact prior 0.1.0 debug APK is retained locally at the baseline path above. Both APKs have one signing certificate with SHA-256 fingerprint `776f7a8de892623cbbdb36661c16cff032ad0745d76a5051ef3c55b8826b2085`. This is the development identity, not a permanent gift-release key. New version code 5 is greater than baseline code 1; package identifier remains fixed.

Compared the catalogues extracted from both actual APKs: only ingredient/offering/decoration artwork paths, decoration flavor descriptions slot presentation fields (`size`, two positions and keepsake drawing order) and four supporting scene/title paths changed. Prices, compatible categories, all saved IDs, recipe requirements, discovery conditions, rewards, milestones and other gameplay fields remain identical. The current APK catalogue exactly matches the working source. Domain state/persistence/foraging/progression source is unchanged from baseline commit 688ca68, and save schema stays at version 1. Slot pixel coordinates are content, not saved state. This is artifact/schema compatibility evidence, **not** an installed-update save-retention result. Phone test steps are in ANDROID_BUILD.md.

## Open gates

Physical Android phone testing, permanent release signing identity and update test, final-art/launcher-icon approval and faint halo review on four decoration candidates, final soundtrack/audio listening review, unassisted new-player testing and release pacing decision. All ingredient, offering and decoration art is now integrated as unapproved painted candidates. The original 2–5 hour provisional collection duration is not achieved by the compressed alpha and has not been silently redefined. See RELEASE_CHECKLIST.md for remaining gates.

## Prepared emulator QA pair

Additional x86_64-only debug APKs from the 0.1.0 baseline and 0.1.4 game source verify with the same development signer and their expected versions/catalogues. They are separate from the ARM artifacts above, whose checksums remain unchanged. Native software-emulator startup failed/stalled before any app install. Exact QA hashes, setup and the unexecuted installed-update procedure are in [ANDROID_QA.md](ANDROID_QA.md); no Android runtime acceptance gate is promoted to passed.
