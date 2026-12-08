# Alpha 0.1.11 build verification — December 8, 2026

Development alpha, Android code 12; not the Christmas release. Initial physical-device evidence now exists; full-content QA and permanent release signing remain open. Historical milestones are preserved in DEVELOPMENT_LOG.md and Git history.

| Artifact | Bytes | SHA-256 |
|---|---:|---|
| `build/moonburrow-debug.apk` | 71,327,903 | `b68100bf396ac2d32b3038dad5f7339684fcd670011aeab787ad1e7bfd32db23` |
| `build/Moonburrow.exe` | 109,115,664 | `ab2a41cf2d67c00b42f3d131c4fc0b44b324ced2e230aa0fb8dc23f2312ce4c2` |
| `build/moonburrow-emulator-debug.apk` | 45,662,202 | `2655de23e02f3db7219367052ecc212183199f386d767ffa2e75502f034de3e3` |
| `build/update-fixture/moonburrow-0.1.10-debug.apk` | 71,114,686 | `b86051c0a8aafa22c3b219b59f489f4ae03268de16490e5a70993de4e45a595b` |
| `build/update-fixture/moonburrow-0.1.0-debug.apk` | 62,292,528 | `060bff76dec93314adc2234b7e06d5203d40127267257cd382d3e04f6e8ced37` |
| `build/review/Moonburrow-0.1.8.exe` | 108,897,352 | `dfcc3f3897a48b9639111ab90b9bf1c80581556455214e1008f13635db6d3454` |

Local ignored outputs; rebuilding can change hashes. The 0.1.10 physical-update fixture, original 0.1.0 ARM baseline and stable 0.1.8 human pacing copy remain separate. No release publication.

## Current verification

- Headless import/regression wrapper passes with no Godot errors: domain, saves, adversarial cases, full eight-familiar/18-decor progression, assets/input, 58 audio checks, 22 legacy-audio compatibility checks, six Back-policy checks and separate-process restoration.
- Source native audio58 and ambience UI60 pass. Exported Windows, launched outside source resources, passes audio58, Back6, ambienceUI60/four sizes, 52-texture/version audit and first-loop/20-layout smoke with clean final logs. The first exported UI smoke attempt failed because its capture path targeted read-only res://; corrected the harness to user:// and verified the rerun. No production rebuild required for that excluded external test change.
- ARM, x86_64 QA and Windows exports completed. Both APK signatures verify v2/v3 with certificate SHA-256 `776f7a8de892623cbbdb36661c16cff032ad0745d76a5051ef3c55b8826b2085`. Package `org.moonburrow.sanctuary`, version0.1.11/code12, minAPI24/target35, ARM64+ARMv7 for phone and x86_64 only for QA. VIBRATE is the only permission: no INTERNET, storage, microphone or personal-data access.
- Both APKs contain exact current catalogue/personalization/notices, new ambience import/sample, silhouette shader and compiled app/audio/save modules, excluding tests/tools/.tools. Native Windows loads all 52 textures.
- Actual Moto G ARM install/launch, first Button loop, decor workflow, Grimoire, force-stop retention, three-channel setting retention, Home/resume, six fixed Back events and same-signature 0.1.10→0.1.11 update pass. Ten-minute one-familiar/full-board probe completed with unchanged save and one PID. Detailed scope/measurements: ANDROID_QA.md and android_device_results.json.

## Retained baseline and limitations

The broader unchanged art/guidance/effects rendered baseline is the complete 0.1.9 run; 0.1.10 additionally passed 1068 Grimoire checks/64 profile views, UI smoke and 150 effects checks. Those are historical scoped results, not a claim that every render suite ran again on 0.1.11. Current additions and changed save/audio behavior have the checks above.

Physical full roster/all decorations, maximum-room sustained performance, human readability/listening/haptics/enjoyment, external audio interruption, radio-off testing and permanent-release-key installation/update are pending. Activity startup timing is not full game-ready time. Recent SurfaceFlinger samples are not a continuous trace. Custom headless editor-configuration exit warnings remain editor-only; final game/build checks have no GDScript/fatal errors.
