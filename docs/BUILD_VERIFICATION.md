# Local review build verification — December 7, 2026

These are **development alpha** artifacts. No release signing or physical Android verification is implied.

| Artifact | Bytes | SHA-256 |
|---|---:|---|
| `build/moonburrow-debug.apk` | 62,292,528 | `060bff76dec93314adc2234b7e06d5203d40127267257cd382d3e04f6e8ced37` |
| `build/Moonburrow.exe` | 100,054,424 | `b298f0eda1062d273622d45f65ca83f1a1f3c2555d406e8cc348b51c24671cb6` |

Artifacts are ignored local outputs, not committed. Rebuilding may change checksums. Sources and this record are preserved together in Git; no remote publication occurred.

## Executed checks

- Godot 4.5.2 standard imports project and launches the main scene.
- `tools/run_checks.ps1 -Render` passes with clean Godot logs: 44 gameplay/persistence checks, 41 adversarial save/content checks, full eight-familiar/18-decoration progression, eight transparent-corner asset audits, mouse/touch injected first loop, separate-process exact restoration, and 15 rendered destination/aspect-ratio combinations.
- Progression now needs 114 domain actions for all familiars and enough currency for all decor; no granted inventory in this test. Earlier 584-action result preceded final-milestone tuning.
- Rendered Forage at 360×640 shows all 30 board tiles, pantry wish and the complete one-row action bar. Inspected Home's full-roster composition with a separate presentation fixture; no actual player save used.
- Android debug export succeeds; apksigner verifies v2/v3, one signer. AAPT reports only VIBRATE permission, package org.moonburrow.sanctuary. Earlier full manifest inspection confirms code 1/name 0.1.0, API24 minimum/API35 target, portrait, ARMv7+ARM64; presets unchanged afterward.
- ZIP inspection confirms the actual eight-familiar/18-decoration catalogue with 350-Dust final milestone, personalization JSON, all bundled font/engine license notices and exclusion of docs/tests/tools/.tools from the APK.
- Windows debug export succeeds. Launched the exported EXE (not editor source) with `--headless -- --smoke-test`: main scene, catalogue, schema, fonts, art and audio load; isolated test save writes; graceful shutdown exits 0 with no errors or stderr warnings.
- `adb devices` returns no attached devices. No APK install/launch claim, phone touch/haptics/cutout claim, real GPU/frame-rate claim, suspension/force-kill claim or update-preservation claim.

## Open gates

Physical Android phone testing, permanent release signing identity and update test, final-art approval and replacement of SVG ingredient/offering/decor prototypes, final soundtrack/audio listening review, unassisted new-player testing and release pacing decision. The original 2–5 hour provisional collection duration is not achieved by the compressed alpha and has not been silently redefined. See RELEASE_CHECKLIST.md for remaining gates.
