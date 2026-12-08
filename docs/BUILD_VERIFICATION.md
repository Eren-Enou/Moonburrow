# Alpha 0.1.3 local review build verification — December 7, 2026

These are **development alpha** artifacts. No release signing or physical Android verification is implied.

| Artifact | Bytes | SHA-256 |
|---|---:|---|
| `build/moonburrow-debug.apk` | 66,680,496 | `c5ead9ca52c367786df0b3ecf38137bc46431773c437130f63af78ba6455cd39` |
| `build/Moonburrow.exe` | 104,421,680 | `0874ce7de8010bc749a5808ee463755707b706ada78aaaeb266ef237ba233da1` |
| `build/update-fixture/moonburrow-0.1.0-debug.apk` (baseline) | 62,292,528 | `060bff76dec93314adc2234b7e06d5203d40127267257cd382d3e04f6e8ced37` |

Artifacts are ignored local outputs, not committed. Rebuilding may change checksums. Sources and this record are preserved together in Git; no remote publication occurred.

## Executed checks

- Godot 4.5.2 standard imports project and launches the main scene.
- Combined `tools/run_checks.ps1 -Render` and the subsequent complete headless rerun pass with clean Godot logs: 44 gameplay/persistence checks, 47 adversarial save/content checks, full eight-familiar/18-decoration progression, 46 painted-sprite alpha/coverage/import-budget audits (28.7 MiB estimated RGBA pixels, not profiled GPU memory), mouse/touch injected first loop at three window shapes, separate-process exact restoration, 20 rendered destination/layout combinations, 120 populated-board tile checks and 32 brew/auto-focus/altar workflows and 72 purchase/place/replace/visit/remove decoration workflows across four window sizes. The final additional required-description check was run in the complete headless suite after the rendered run; both suites passed.
- Progression now needs 114 domain actions for all familiars and enough currency for all decor; no granted inventory in this test. Earlier 584-action result preceded final-milestone tuning.
- Rendered Forage at 360×640 shows all 30 board tiles, pantry wish and the complete one-row action bar. Inspected Home's full-roster composition with a separate presentation fixture; no actual player save used.
- Android debug export succeeds; apksigner verifies v2/v3, one signer. AAPT confirms code 4/name 0.1.3, package org.moonburrow.sanctuary, API24 minimum/API35 target and ARMv7+ARM64. Only VIBRATE permission is declared; portrait configuration is retained.
- ZIP inspection confirms all 38 ingredient/offering/decoration PNG import mappings and their corresponding `.ctex` textures, the actual eight-familiar/18-decoration catalogue with 350-Dust final milestone, personalization JSON, bundled font/engine license notices and exclusion of docs/tests/tools/.tools from the APK. PNG resource mappings use Godot `.png.import` metadata, not GDScript-style `.remap` files.
- Windows debug export succeeds. Launched the exported EXE (not editor source) with `--headless -- --smoke-test`: main scene, catalogue, schema, fonts, art and audio load; isolated test save writes; graceful shutdown exits 0 with no errors or stderr warnings.
- Executed external `tests/packaged_assets.gd` with the exported EXE from an empty working directory: no development resources visible, expected version 0.1.3 matched, all 47 catalogue/environment textures loaded, zero failures. This proves resource loading from the built Windows package.
- `adb devices` returns no attached devices. No APK install/launch claim, phone touch/haptics/cutout claim, real GPU/frame-rate claim, suspension/force-kill claim or update-preservation claim.

The four rendered sizes are 540×960, 360×640, 432×960 and 600×800. Each test now asserts actual rendered pixel dimensions. Previous 432×960-named captures were letterboxed 432×768 content: prior bounds checks did not establish full-window coverage. Setting stretch aspect to expand fixes this; current captures and pixel-transformed input checks cover tall and wider portrait windows. Phone safe areas remain untested.

## Update artifact compatibility

The exact prior 0.1.0 debug APK is retained locally at the baseline path above. Both APKs have one signing certificate with SHA-256 fingerprint `776f7a8de892623cbbdb36661c16cff032ad0745d76a5051ef3c55b8826b2085`. This is the development identity, not a permanent gift-release key. New version code 4 is greater than baseline code 1; package identifier remains fixed.

Compared the catalogues extracted from both actual APKs: only ingredient/offering/decoration artwork paths, decoration flavor descriptions and slot presentation fields (`size`, two positions and keepsake drawing order) changed. Prices, compatible categories, all saved IDs, recipe requirements, discovery conditions, rewards, milestones and other gameplay fields remain identical. The current APK catalogue exactly matches the working source. Domain state/persistence/foraging/progression source is unchanged from baseline commit 688ca68, and save schema stays at version 1. Slot pixel coordinates are content, not saved state. This is artifact/schema compatibility evidence, **not** an installed-update save-retention result. Phone test steps are in ANDROID_BUILD.md.

## Open gates

Physical Android phone testing, permanent release signing identity and update test, final-art approval, supporting environment/logo/splash artwork and faint halo review on four decoration candidates, final soundtrack/audio listening review, unassisted new-player testing and release pacing decision. All ingredient, offering and decoration art is now integrated as unapproved painted candidates. The original 2–5 hour provisional collection duration is not achieved by the compressed alpha and has not been silently redefined. See RELEASE_CHECKLIST.md for remaining gates.
