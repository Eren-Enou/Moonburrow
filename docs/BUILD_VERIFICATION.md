# Alpha 0.1.9 local review build verification — December 7, 2026

These are **development alpha** artifacts, not the Christmas release. No permanent release signing or physical Android result is implied. Historical milestone evidence remains in DEVELOPMENT_LOG.md and prior Git revisions of this file.

| Artifact | Bytes | SHA-256 |
|---|---:|---|
| `build/moonburrow-debug.apk` | 71,114,603 | `bab6b448471ac16c2b671d7dc971f06dccaba8c608f3c9bf5da2320b5e713163` |
| `build/Moonburrow.exe` | 108,898,872 | `dae2edb953da20db2ea62bb13faad7c50fba788879ef3ec94d4b210b9cac0e81` |
| `build/moonburrow-emulator-debug.apk` | 45,444,806 | `5bd668a82f7cc2e61dd41e25274ab2ec6c752eca05c608b190218439e0955ad1` |
| `build/update-fixture/moonburrow-0.1.0-debug.apk` | 62,292,528 | `060bff76dec93314adc2234b7e06d5203d40127267257cd382d3e04f6e8ced37` |
| `build/review/Moonburrow-0.1.8.exe` | 108,897,352 | `dfcc3f3897a48b9639111ab90b9bf1c80581556455214e1008f13635db6d3454` |

Artifacts are ignored local outputs. Rebuilding may change hashes. The stable 0.1.8 Windows copy is preserved for human pacing review; its filename/source/hash remain distinct from ongoing development exports. No remote publication occurred.

## Current full regression evidence

`tools/run_checks.ps1 -Render` passes with no Godot errors against current 0.1.9 production code:

- 44 gameplay checks, 51 adversarial save/content checks, full eight-familiar/18-decoration reachability in 114 domain actions and exact restoration in a separate process.
- 46 painted-sprite alpha/import audits; injected mouse/touch first loop at three window shapes; first loop and 20 page/layout combinations.
- New guidance review: 99 checks and 24 readiness views at four sizes. Prepared offerings outrank ready pantry recipes; ties retain catalogue order; locked/discovered visitors are ignored. Home/Forage agree, Home opens and focuses the matching brew/altar action without consuming anything, restored state derives the same suggestion, and stale focus cannot affect a later destination.
- 120 populated board tiles, 32 offering brew/auto-focus/altar workflows, 72 decoration purchase/place/replace/visit/remove workflows and 148 decoration captures.
- 93 decoration alpha/backing checks across 16 native composites. Four designs are explicitly approved with source hashes in art_approvals.json; their phone readability remains pending. Source preview RGB hidden under alpha zero is not visible glow.
- 44 supporting opening/guide/Forage/discovery views, five supporting texture audits and four actual backing-contrast checks, minima 7.84–8.22:1.
- 150 effects checks: real action handlers, touch passthrough, immediate saves, correct feedback origins, cancellation, reduced motion and burst cap. Six distinct original audio cues, independent mute/shutdown, full 80s music playback/wrap/pause/resume. Launcher source checks: 22 headless and 23 rendered, with 18 small-size mask/theme approximations.

Four rendered sizes are 540×960, 360×640, 432×960 and 600×800. Capture dimensions are asserted. Expand aspect fills tall/wide windows; this is desktop evidence, not phone safe-area certification. Painted-image RGBA estimate remains 43.2 MiB (28.7 + 14.5), excluding UI/platform launcher resources, fonts, engine and other app memory; it is not a measured GPU/app profile.

## Actual exported packages

All three exports complete with clean Godot logs. Both APKs verify v2/v3, one unchanged development signer, certificate SHA-256 `776f7a8de892623cbbdb36661c16cff032ad0745d76a5051ef3c55b8826b2085`. AAPT confirms package org.moonburrow.sanctuary, code 10/name 0.1.9, API24 minimum/API35 target, VIBRATE only. Primary APK has ARMv7+ARM64; isolated QA APK has x86_64 only.

ZIP inspection of both verifies all 52 active environment/title/sprite/application-icon import mappings and textures; compiled app/audio/effects; active music import; exact current catalogue, personalization, notices and raw boot PNG; development directories excluded. Native boot PNG is present/configured with no forced display wait, but Android startup has not been observed. Prior launcher XML/density/pixel audits are recorded in DEVELOPMENT_LOG.md; launcher resources are unchanged by this milestone.

Exported Windows EXE was launched from an empty directory with external test scripts. Packaged asset audit verifies no development resources visible, version 0.1.9 and all 52 textures. Main/save/audio startup smoke exits cleanly. Guidance review passes 75 headless checks and 99 native checks/24 rendered readiness views against the actual compiled main scene. Initial headless teardown reported an audio resource still in use; the external test now lets the mixer release streams before freeing its app. Both final headless/native package runs have clean shutdown logs. No production audio change was needed.

## State and update compatibility

Only UI suggestion/navigation/focus logic and version metadata changed. Catalogue, costs/rewards, domain logic, schema, persistence, artwork and music are unchanged from fce6229. Guidance is derived from saved ingredients/offerings/collection, adds no save fields and performs no gameplay action. State/foraging/save source remains unchanged from the original baseline; progression's earlier change only formats milestone notices. Save schema is 1. Baseline source catalogue differs only in previously documented presentation fields; current gameplay values are unchanged by this milestone.

Original ARM baseline hash above remains intact. Package/signer match and code 10 exceeds baseline code 1. ABI-only QA baseline details and the unexecuted update procedure are in ANDROID_QA.md. This is artifact/schema compatibility evidence, not an installed-update save-retention result. Never uninstall between update fixtures.

## Human review and open gates

Developer chose “Play the current alpha before deciding” on collection pacing. Preserved 0.1.8 playtest copy and prompts are in PLAYTEST_GUIDE.md; exact response is in playtest_feedback.json. No human timing/enjoyment result or approval of the compressed route is recorded. The original provisional 2–5 hour target remains open; no grind or timers were added.

ADB reports no attached device. The identified 4 GB RAM / 64 GB storage phone remains a future test target. Still open: physical install/offline loop/touch/Back/cutouts/haptics/lifecycle/performance/update retention, permanent release key and signed release, remaining final-art/launcher approvals, final audio mix/loop listening, unassisted new-player feedback and pacing decision. See RELEASE_CHECKLIST.md. Overall goal remains incomplete.
