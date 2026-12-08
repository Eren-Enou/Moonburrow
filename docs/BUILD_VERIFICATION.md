# Alpha 0.1.10 local review build verification — December 8, 2026

These are **development alpha** artifacts, not the Christmas release. No permanent release signing or physical Android result is implied. Historical milestone evidence remains in DEVELOPMENT_LOG.md and prior Git revisions of this file.

| Artifact | Bytes | SHA-256 |
|---|---:|---|
| `build/moonburrow-debug.apk` | 71,114,686 | `b86051c0a8aafa22c3b219b59f489f4ae03268de16490e5a70993de4e45a595b` |
| `build/Moonburrow.exe` | 108,899,520 | `7f4dc3df92ad925cb971e37a3150059df59318f74cf193df0a7423586031493a` |
| `build/moonburrow-emulator-debug.apk` | 45,448,985 | `cd87c1a65fc5c0e72dfca377bcb0f800ee1f1ec60b88810aee33b037495fe269` |
| `build/update-fixture/moonburrow-0.1.0-debug.apk` | 62,292,528 | `060bff76dec93314adc2234b7e06d5203d40127267257cd382d3e04f6e8ced37` |
| `build/review/Moonburrow-0.1.8.exe` | 108,897,352 | `dfcc3f3897a48b9639111ab90b9bf1c80581556455214e1008f13635db6d3454` |

Artifacts are ignored local outputs. Rebuilding may change hashes. The stable 0.1.8 Windows copy is preserved for human pacing review; its filename/source/hash remain distinct from ongoing development exports. Validated source history and completed feature commits are pushed to GitHub; no gift release is published.

## Prior full regression baseline

The preceding 0.1.9 `tools/run_checks.ps1 -Render` passed with no Godot errors. Unchanged domain/art/guidance systems retain this broader baseline; current 0.1.10 checks are listed separately below:

- 44 gameplay checks, 51 adversarial save/content checks, full eight-familiar/18-decoration reachability in 114 domain actions and exact restoration in a separate process.
- 46 painted-sprite alpha/import audits; injected mouse/touch first loop at three window shapes; first loop and 20 page/layout combinations.
- New guidance review: 99 checks and 24 readiness views at four sizes. Prepared offerings outrank ready pantry recipes; ties retain catalogue order; locked/discovered visitors are ignored. Home/Forage agree, Home opens and focuses the matching brew/altar action without consuming anything, restored state derives the same suggestion, and stale focus cannot affect a later destination.
- 120 populated board tiles, 32 offering brew/auto-focus/altar workflows, 72 decoration purchase/place/replace/visit/remove workflows and 148 decoration captures.
- 93 decoration alpha/backing checks across 16 native composites. Four decoration designs and eight familiar designs now have provisional development/integration feedback with source hashes in art_approvals.json. All final release and phone approval remains pending. Source preview RGB hidden under alpha zero is not visible glow.
- 44 supporting opening/guide/Forage/discovery views, five supporting texture audits and four actual backing-contrast checks, minima 7.84–8.22:1.
- 150 effects checks: real action handlers, touch passthrough, immediate saves, correct feedback origins, cancellation, reduced motion and burst cap. Six distinct original audio cues, independent mute/shutdown, full 80s music playback/wrap/pause/resume. Launcher source checks: 22 headless and 23 rendered, with 18 small-size mask/theme approximations.

Four rendered sizes are 540×960, 360×640, 432×960 and 600×800. Capture dimensions are asserted. Expand aspect fills tall/wide windows; this is desktop evidence, not phone safe-area certification. Painted-image RGBA estimate remains 43.2 MiB (28.7 + 14.5), excluding UI/platform launcher resources, fonts, engine and other app memory; it is not a measured GPU/app profile.

## Current 0.1.10 silhouette and profile validation

The old unknown portraits retained facial/fur colors under dim modulation. New shared native CanvasItem material replaces RGB with one #62516F tone while preserving source/inherited alpha, adds no raster texture and leaves found artwork unfiltered. Eight familiar designs have provisional integration feedback; no final release approval is inferred. Current manifest has 65 tracked rows, including the shader.

New rendered review passes 1068 checks across 64 found/unknown profiles at four window sizes: real journal callbacks, correct identity/lore/offering hints, mystery masking, readable scrollable text, pinned close actions, exact persisted NEW-marker removal and intact progress. Interior rendered-pixel checks use >=99% opaque neighborhoods because painted import alpha varies by 1–2 codes. A controlled one-size recreation of the old modulation fails 16 relevant flat-color/visibility checks as expected; final native source and package runs pass.

`tools/run_checks.ps1` passes current import/headless gameplay/progression/save/adversarial/asset/input/audio/icon/process-restore checks. Re-ran rendered UI smoke (first loop/20 layouts) and effects review (150 checks) successfully. Unchanged broader offering/decor/supporting reviews retain the preceding full 0.1.9 baseline rather than being represented as freshly rerun. New Grimoire review is included in future -Render runs. ART_DIRECTION.md/AUDIO_DIRECTION.md document source ownership, pivots/attachment boxes/rendering, original generators and remaining independent ambience controls.

## Actual exported packages

All three exports complete with clean Godot logs. Both APKs verify v2/v3, one unchanged development signer, certificate SHA-256 `776f7a8de892623cbbdb36661c16cff032ad0745d76a5051ef3c55b8826b2085`. AAPT confirms package org.moonburrow.sanctuary, code 11/name 0.1.10, API24 minimum/API35 target, VIBRATE only. Primary APK has ARMv7+ARM64; isolated QA APK has x86_64 only.

ZIP inspection of both verifies all 52 active environment/title/sprite/application-icon import mappings and textures; compiled app/audio/effects; active music import and exact silhouette shader source; exact current catalogue, personalization, notices and raw boot PNG; development directories excluded. Native boot PNG is present/configured with no forced display wait, but Android startup has not been observed. Prior launcher XML/density/pixel audits are recorded in DEVELOPMENT_LOG.md; launcher resources are unchanged by this milestone.

Exported Windows EXE was launched from an empty directory with external test scripts. Packaged asset audit verifies no development resources visible, version 0.1.10 and all 52 textures. Main/save/audio startup smoke exits cleanly. Current Grimoire review passes 1068 checks/64 rendered found/unknown profile views against the actual compiled main scene and shader, including saved NEW-marker acknowledgements, lore/hints, uniform silhouette pixels and scroll/close behavior. Final package profile, texture audit and smoke logs are clean.

## State and update compatibility

This milestone changes only unknown-portrait rendering, shared image presentation and version metadata; earlier guidance remains unchanged. Catalogue, costs/rewards, domain logic, schema, persistence, artwork and music are unchanged from ecd0879. Guidance is derived from saved ingredients/offerings/collection, adds no save fields and performs no gameplay action. State/foraging/save source remains unchanged from the original baseline; progression's earlier change only formats milestone notices. Save schema is 1. Baseline source catalogue differs only in previously documented presentation fields; current gameplay values are unchanged by this milestone.

Original ARM baseline hash above remains intact. Package/signer match and code 11 exceeds baseline code 1. ABI-only QA baseline details and the unexecuted update procedure are in ANDROID_QA.md. This is artifact/schema compatibility evidence, not an installed-update save-retention result. Never uninstall between update fixtures.

## Human review and open gates

Developer chose “Play the current alpha before deciding” on collection pacing. Preserved 0.1.8 playtest copy and prompts are in PLAYTEST_GUIDE.md; exact response is in playtest_feedback.json. No human timing/enjoyment result or approval of the compressed route is recorded. The original provisional 2–5 hour target remains open; no grind or timers were added.

ADB reports no attached device. The identified 4 GB RAM / 64 GB storage phone remains a future test target. All current art/audio/direction approvals are provisional for development/integration under the latest user policy. Independent ambience playback/volume is required and not implemented yet. Still open: physical install/offline loop/touch/Back/cutouts/haptics/lifecycle/performance/update retention, permanent release key and signed release, remaining final-art/launcher approvals, final audio mix/loop listening, unassisted new-player feedback and pacing decision. See RELEASE_CHECKLIST.md. Overall goal remains incomplete.
