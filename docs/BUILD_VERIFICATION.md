# Alpha 0.1.8 local review build verification — December 7, 2026

These are **development alpha** artifacts. No release signing or physical Android verification is implied.

| Artifact | Bytes | SHA-256 |
|---|---:|---|
| `build/moonburrow-debug.apk` | 71,110,507 | `a0be4f4007e8fab92952eb22a1b43ddcffbcbaca4d0d0e964ad07def5e730fd7` |
| `build/Moonburrow.exe` | 108,897,352 | `dfcc3f3897a48b9639111ab90b9bf1c80581556455214e1008f13635db6d3454` |
| `build/update-fixture/moonburrow-0.1.0-debug.apk` (baseline) | 62,292,528 | `060bff76dec93314adc2234b7e06d5203d40127267257cd382d3e04f6e8ced37` |

Artifacts are ignored local outputs, not committed. Rebuilding may change checksums. Sources and this record are preserved together in Git; no remote publication occurred.

## Executed checks

- Godot 4.5.2 standard imports project and launches the main scene.
- Prior 0.1.5 baseline `tools/run_checks.ps1 -Render` passed with clean Godot logs (unchanged gameplay/effect/art systems; current checks below): 44 gameplay/persistence checks, 51 adversarial save/content checks, full eight-familiar/18-decoration progression, 46 painted-sprite alpha/coverage/import-budget audits (28.7 MiB estimated RGBA pixels, not profiled GPU memory), mouse/touch injected first loop at three window shapes, separate-process exact restoration, 20 rendered destination/layout combinations, 120 populated-board tile checks and 32 brew/auto-focus/altar workflows and 72 purchase/place/replace/visit/remove decoration workflows across four window sizes. Also passes 44 supporting opening/guide/Forage/discovery views, five background/title texture audits (14.5 MiB estimated RGBA) and four rendered Forage-label backing contrast checks (minima 7.84–8.22:1). Also passes 150 rendered effect/action/cancellation/reduced-motion checks and six distinct original audio-cue format/headroom/independent-mute/shutdown checks. The combined painted-image estimate is 43.2 MiB; it excludes UI/platform launcher resources, fonts, engine and other app memory and is not a measured GPU profile; effects use native geometry with three concurrent groups maximum.
- Progression now needs 114 domain actions for all familiars and enough currency for all decor; no granted inventory in this test. Earlier 584-action result preceded final-milestone tuning.
- Rendered Forage at 360×640 shows all 30 board tiles, pantry wish and the complete one-row action bar. Inspected Home's full-roster composition with a separate presentation fixture; no actual player save used.
- Android debug export succeeds; apksigner verifies v2/v3, one signer. AAPT confirms code 9/name 0.1.8, package org.moonburrow.sanctuary, API24 minimum/API35 target and ARMv7+ARM64. Only VIBRATE permission is declared; portrait configuration is retained.
- ZIP inspection confirms all 52 active environment/title/familiar/ingredient/offering/decoration/application-icon import mappings and their corresponding `.ctex` textures, the compiled native effects module, exact current notices, the actual eight-familiar/18-decoration catalogue with 350-Dust final milestone, personalization JSON, bundled font/engine license notices and exclusion of docs/tests/tools/.tools from the APK. PNG resource mappings use Godot `.png.import` metadata, not GDScript-style `.remap` files.
- Windows debug export succeeds. Launched the exported EXE (not editor source) with `--headless -- --smoke-test`: main scene, catalogue, schema, fonts, art and audio load; isolated test save writes; graceful shutdown exits 0 with no errors or stderr warnings.
- Executed external `tests/packaged_assets.gd` with the exported EXE from an empty working directory: no development resources visible, expected version 0.1.8 matched, all 52 catalogue/presentation/application-icon textures loaded, zero failures. This proves resource loading from the built Windows package.
- `adb devices` returns no attached devices. No APK install/launch claim, phone touch/haptics/cutout claim, real GPU/frame-rate claim, suspension/force-kill claim or update-preservation claim.

APK also contains the exact original raw PNG wordmark required for native boot, in addition to its imported texture. Project boot-image path matches content and minimum display time is zero. The image has not been observed during native Android startup; configured/present does not imply visually verified on device.

The four rendered sizes are 540×960, 360×640, 432×960 and 600×800. Each test now asserts actual rendered pixel dimensions. Previous 432×960-named captures were letterboxed 432×768 content: prior bounds checks did not establish full-window coverage. Setting stretch aspect to expand fixes this; current captures and pixel-transformed input checks cover tall and wider portrait windows. Phone safe areas remain untested.

## Update artifact compatibility

The exact prior 0.1.0 debug APK is retained locally at the baseline path above. Both APKs have one signing certificate with SHA-256 fingerprint `776f7a8de892623cbbdb36661c16cff032ad0745d76a5051ef3c55b8826b2085`. This is the development identity, not a permanent gift-release key. New version code 9 is greater than baseline code 1; package identifier remains fixed.

Compared the catalogues extracted from both actual APKs: only ingredient/offering/decoration artwork paths, decoration flavor descriptions, slot presentation fields (`size`, two positions and keepsake drawing order) and four supporting scene/title paths changed. Prices, compatible categories, all saved IDs, recipe requirements, discovery conditions, rewards, milestones and other gameplay fields remain identical. The current APK catalogue exactly matches the working source. State/persistence/foraging source is unchanged from baseline commit 688ca68. Progression source differs only in formatting milestone notices: it still records every earned ID and awards the same Dust, while omitting the starting zero-reward banner and avoiding +0 text. Save schema stays at version 1. Slot pixel coordinates are content, not saved state. This is artifact/schema compatibility evidence, **not** an installed-update save-retention result. Phone test steps are in ANDROID_BUILD.md.

## Open gates

Physical Android phone testing, permanent release signing identity and update test, remaining final-art/launcher-icon approval and phone edge/readability review, final soundtrack/audio listening review, unassisted new-player testing and release pacing decision. All ingredient, offering and decoration art is integrated; four decoration designs are approved, other painted candidates remain pending. The original 2–5 hour provisional collection duration is not achieved by the compressed alpha and has not been silently redefined. See RELEASE_CHECKLIST.md for remaining gates.

## Prepared emulator QA pair

Additional x86_64-only debug APKs from the 0.1.0 baseline and 0.1.8 game source verify with the same development signer and their expected versions/catalogues. They are separate from the ARM artifacts above, with the original ARM baseline unchanged and the current ARM build refreshed as recorded above. Native software-emulator startup failed/stalled before any app install. Exact QA hashes, setup and the unexecuted installed-update procedure are in [ANDROID_QA.md](ANDROID_QA.md); no Android runtime acceptance gate is promoted to passed.

## Prior 0.1.6 icon milestone checks

Ran `tools/run_checks.ps1` successfully: import, gameplay, full progression, adversarial saves/content, painted-sprite audit, input, six-cue audio, separate-process persistence and 22 headless launcher checks. Rendered launcher review passes 23 checks and captures 18 legacy/circle/squircle/rounded/themed cases at exact 48/64/96 pixels. Re-ran UI smoke: first loop and 20 destination/layout combinations pass. Other unchanged four-size art/effects reviews retain the preceding 0.1.5 evidence above; they were not rerun for this icon-only presentation change.

Both actual APKs pass `tools/audit_launcher_apk.py`: all 20 density-specific PNG dimensions, manifest application icon and three adaptive XML/resource-ID references. Extracted highest-density foreground/background/monochrome PNG pixels match Godot's SVG raster exactly; the combined source/export review passes 34 headless checks. Both APKs contain the exact current catalogue, personalization, notices and raw boot PNG, all 52 active import mappings/textures, with development directories excluded. Packaged Windows audit loads 52 textures at version 0.1.6; main scene/save/audio smoke exits cleanly. Export/check logs contain no Godot errors. Baseline ARM hash remains unchanged. Domain/save/catalogue files are unchanged from 00c5477.

ADB reports no attached device. The identified 4 GB / 64 GB phone remains a future test target. No native launcher/startup, input, memory or installed-update acceptance is claimed. Four SVG icon candidates are tracked separately in the 64-row asset manifest, pending human/device approval. Archived v1 artwork stays in the repository and package; package pruning was not part of this milestone.

## Prior 0.1.7 compressed music fix

Runtime inspection found imported QOA format 3, duration 32 seconds, mix rate 22050 and 285560 encoded bytes. The prior PCM-only `data.size()/2` loop endpoint was 142780 samples (about 6.48 seconds), instead of the actual 705600 decoded samples. Added a regression assertion and observed the original implementation fail with exit 1. Corrected endpoint calculation to decoded duration × sample rate.

After correction, the expanded audio test passes headless and native Windows: seek/play beyond 19 seconds, pause without advancement, resume, cross the actual song endpoint and keep playing from the beginning. Existing six-cue uniqueness/headroom, independent mute and graceful shutdown checks also pass. Executed the same external test against the exported Windows package from an empty directory: format 3, 705600 frames, later section 19.39s, wrap 0.37s, zero failures. Package texture audit loads 52 textures at 0.1.7; main/save/audio startup smoke passes.

All three 0.1.7 review exports succeeded with no Godot errors. Both APKs verified signatures v2/v3 and the same certificate, code 8/name 0.1.7, expected ABI/API/VIBRATE-only settings. ZIP checks verify compiled audio, imported music, all 52 texture mappings and exact current catalogue/personalization/notices/raw boot PNG; development paths remain excluded. Catalogue matches 39a6fb1 after Git/worktree line-ending normalization; domain/save/content source and all artwork/music files are unchanged. Unrelated rendered art/effects/domain suites retain their previous evidence and were not rerun for this isolated audio calculation. Music quality/seam listening approval and physical Android playback/lifecycle checks remain open.

## Current 0.1.8 sanctuary music candidate

Integrated the original 80-second Moonlit Refuge waltz candidate, 32 bars of 3/4 at 72 BPM, 285 original note events with music-box melody, soft organ, plucked accompaniment and bass. Circular note-release/delay accumulation carries tails across the loop without a global fade. PCM source: 1764000 frames at 22050Hz mono16, 3528044 bytes, SHA-256 `abea1be4a11a03f4644f3471d4c425910aca502319554fe00c1af0d956314223`. Original 32s sketch remains unchanged for comparison.

`tools/audit_music.py` passes source checks: peak −13.151dBFS, RMS −25.934dBFS, mean PCM 0, loop join delta 59 versus ordinary adjacent-step RMS 234.07, weakest one-second RMS −30.08dBFS. These are signal/headroom/coverage observations, not listening-quality certification. The developer received the audio preview and answered “Continue with this musical direction”; recorded exact feedback as direction approval in audio_candidates.json, with final mix/device listening pending.

Godot imports QOA and plays all 1764000 decoded frames. Audio checks pass headless, native Windows and against the exported Windows package: later section ~48.19s, pause/resume and full 80s wrapping (~0.28s after seek), six distinct cues, independent mute and shutdown. Rendered first-loop/20-layout smoke passes after title credit update. Windows package loads all 52 textures at 0.1.8 and main/save/audio smoke exits cleanly. All three exports have clean Godot logs. Both APKs verify v2/v3 signatures, unchanged debug certificate, code 9/name 0.1.8, expected ABI/API/VIBRATE-only settings; both contain new/archived music import mappings, compiled audio, 52 texture mappings, exact current catalogue/personalization/notices/raw boot PNG and development exclusions. Domain/save/catalogue sources are unchanged from 1af799a, as are artwork and the v1 song. Unchanged full domain/art/effects suites retain prior evidence. ADB reports no device; no Android audio, loop listening, memory or lifecycle claim.

## Decoration design/alpha review after 0.1.8

No production asset/code/catalogue/version changes and no rebuild: current 0.1.8 artifact hashes above remain authoritative. Retained the four original files after inspecting actual alpha and native imported-texture composites on Midnight, Ivory, Moss and Amethyst. Each source contains approximately 0.50–0.68 million colored RGB pixels whose alpha is exactly zero; their color in a source preview is not proof of visible glow. New rendered edge review passes 93 checks, including 16 unique known-exterior alpha probes and 64 rendered backing-color probes. Visually inspected all 16 composites: no broad exterior aura visible. This does not prove every antialiased contour pixel is ideal on every device.

Developer explicitly approved the four designs (lace curtain, velvet cushion, cloud pillow, patchwork rug) after seeing native composites. Exact response and source hashes are in art_approvals.json. Final physical-phone readability is separate, and no other designs inherit this approval. A built-in image_gen comparison attempt was not selected; its exact prompt/result disposition is recorded in decoration_art_prompts.json. Current in-game four-size decoration workflow results are recorded in DEVELOPMENT_LOG.md.
