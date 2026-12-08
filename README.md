# Moonburrow

A cozy, gothic-cute offline creature collection and sanctuary game for portrait Android phones. Christmas target: December 25, 2026.

**Current build: 0.1.12 playable alpha, not the Christmas release.** Forage, move, merge, store and harvest on a persistent 5×6 board; craft eight offerings; discover eight deterministic rabbit familiars; browse the Grimoire; buy and place 18 decorations; earn five sanctuary milestones. Intro, contextual first-loop guidance, a letter, settings, save recovery and synthesized interaction sounds are integrated. The sanctuary, eight familiars, twelve ingredients, eight offerings and all 18 decorations use painted candidates. Decor cards retain focus after buying/placing and link directly to the sanctuary. An illustrated island introduction, painted discovery stage and Astral Wilds background are integrated; intro/guide actions stay pinned. Merge/craft/placement feedback, floating Dust totals and short menu transitions respect reduced motion; interaction sounds are distinct, and feedback never delays saving. Home’s small wish now prefers prepared offerings or pantry-ready recipes and opens the matching altar/brew action; Forage reminders agree. The cauldron prioritizes available recipes and brings prepared offerings into view; portrait layouts expand to fill tall and wide windows. Versioned legacy/adaptive/themed launcher candidates now pass desktop small-size and exported-resource checks. An original 80-second sanctuary waltz replaces the short music sketch; its darker musical direction is provisionally approved for integration, while final mix/device listening remains open. Unknown Grimoire portraits now use true outline silhouettes; found portraits retain the original art. All art/audio approvals are provisional for development and integration; routine creative iteration continues autonomously. Independent music, ambience and SFX controls now persist separately. Physical eight-familiar/18-decoration collection, touch scrolling, Back navigation, save retention and same-signature debug update checks pass on a Moto G 5G (2022); full-content device QA, permanent signing, final creative approval and human playtesting remain outstanding.

## Run

Use **Godot 4.5.2 standard** with the Compatibility renderer. Open `project.godot`, then press F5 to run the game. No addons, accounts or runtime internet needed. Godot is downloaded locally in `.tools/godot/` on this workstation, excluded from Git.

```powershell
.tools/godot/Godot_v4.5.2-stable_win64_console.exe --path .
```

Start with Leaves: forage twice, tap the first sprout and then the second, select the resulting Moonleaf and tap Store. Visit Craft, brew Clover Biscuit, then place it at the altar. Button's welcome rewards cover your first decoration.

For a portable desktop review, launch the local `build/Moonburrow.exe`. A stable `build/review/Moonburrow-0.1.8.exe` is retained for the requested pacing playtest; see [playtest guide](docs/PLAYTEST_GUIDE.md). Both desktop and Android builds are development alphas.

## Verify

```powershell
.tools/godot/Godot_v4.5.2-stable_win64_console.exe --headless --editor --path . --import
.tools/godot/Godot_v4.5.2-stable_win64_console.exe --headless --path . --script tests/test_runner.gd
.tools/godot/Godot_v4.5.2-stable_win64_console.exe --headless --path . --script tests/progression_test.gd
.tools/godot/Godot_v4.5.2-stable_win64_console.exe --path . --script tests/ui_smoke.gd
```

The UI smoke test opens a temporary game window and uses isolated test saves. Captures go into ignored `test-results/`. It exercises UI handlers and layout; it does not replace touch or physical-device playtesting.

Run the complete checked suite, including injected mouse/touch input and asset alpha audits, with `powershell -File tools/run_checks.ps1 -Render`. The wrapper fails on Godot error logs as well as nonzero exit codes. Debug packages support `--headless -- --smoke-test`, which loads the packaged main scene using an isolated test save and exits gracefully.

## Android

`build/moonburrow-debug.apk` is the local development APK (ignored by Git). Its Android signature and manifest have been inspected. Initial setup had no device; paired wireless ADB now supports actual Moto G testing. See [Android build and update instructions](docs/ANDROID_BUILD.md) for exporting, signing and installing without losing saves. Never distribute the debug identity as the permanent gift release. An isolated x86_64 QA update pair and hardware preflight are prepared; software-emulator startup failed on this host, and physical Moto G testing now supplies initial native evidence; full-content validation remains open. See [Android runtime QA evidence](docs/ANDROID_QA.md).

## Project guide

- [Roadmap and next work](docs/DEVELOPMENT_PLAN.md)
- [Development evidence](docs/DEVELOPMENT_LOG.md), [testing](docs/TESTING.md), [known issues](docs/KNOWN_ISSUES.md)
- [Game design](docs/GAME_DESIGN.md), [architecture](docs/ARCHITECTURE.md), [decisions](docs/DECISIONS.md)
- [Content guide](docs/CONTENT_GUIDE.md), [asset manifest](docs/ASSET_MANIFEST.md), [balancing](docs/BALANCING.md)
- [Art/rendering conventions](docs/ART_DIRECTION.md), [audio direction and outstanding ambience control](docs/AUDIO_DIRECTION.md)
- [Release checklist](docs/RELEASE_CHECKLIST.md)
- [Review build verification and checksums](docs/BUILD_VERIFICATION.md), [alpha release notes](docs/RELEASE_NOTES.md)

The two full user specifications are preserved in `docs/ORIGINAL_REQUEST_PART_1.txt` and `docs/ORIGINAL_REQUEST_PART_2.txt`. No source was present before this work. [GitHub is the central development repository](https://github.com/Eren-Enou/Moonburrow). Validated history is pushed incrementally; feature work is reviewed separately from main. Local review builds remain ignored artifacts, and no gift release has been published. Persistent workflow and documentation rules are in [AGENTS.md](AGENTS.md).
