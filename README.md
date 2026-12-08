# Moonburrow

**Development source: 0.2.0 Atelier candidate (schema2).** The connected editor/library, recoverable drafts, earned reusable accessory/project, linked sanctuary display and optional curious cat are implemented and host-tested. APK/native acceptance is in progress; the last known-good installed artifacts described below remain 0.1.13 until the next build-verification checkpoint. Follow docs/CURRENT_GOAL.md and AGENT_HANDOFF.md on feat/keepers-atelier; main remains outdated.

An offline, gothic-cute magical sanctuary and personal Christmas gift for December 25, 2026. The expanded direction connects familiar companionship, character creation, expressive fashion, decorating, crafting and discovery. It builds on the existing merge game.

**Current playable build: alpha 0.1.13, not the Christmas release.** Unknown profiles now distinguish met prerequisites from remaining discoveries, and sealed recipes use the remaining count with correct singular/plural wording. It contains a persistent 5×6 merge board, three gathering trails, twelve ingredients, eight offerings/eight rabbit familiars, a Grimoire, eighteen decorations/seven placement slots, five milestones, opening story/guide, save recovery, independent music/ambience/SFX, haptics and reduced motion. Painted artwork and original procedural audio are integrated candidates; all creative approvals remain provisional.

The Moto G physical cycle exercised all eight discoveries, all eighteen decoration purchases/placements, all found profiles, touch scrolling, Back/lifecycle and two same-signature debug updates. A ten-minute animated full-room sample retained progress and one process. This establishes scoped runtime evidence, not human enjoyment, final audiovisual quality or release acceptance. See [physical evidence](docs/ANDROID_QA.md) and [test scope and limits](docs/TESTING.md).

**The expanded roadmap is approved and the connected Atelier slice is active.** Source now contains the connected Atelier/editor/display/cat candidate described above; native and human acceptance remain in progress; the installed/playable artifacts above remain 0.1.13/schema1. See [current goal](docs/CURRENT_GOAL.md) and [handoff](docs/AGENT_HANDOFF.md). Complete playable slices and creative value precede broad content production. Cockatiel gift inclusion has a separate individual approval requirement.

- [Comprehensive assessment and Christmas recommendation](docs/EXPANSION_RECONCILIATION.md)
- [Proposed roadmap](docs/DEVELOPMENT_PLAN.md) and [substantial proposed next /goal](docs/NEXT_DEVELOPMENT_GOAL.md)
- [Canonical personal design sources and precedence](docs/PERSONAL_ART_DIRECTION.md)
- [Atelier contracts](docs/ATELIER_CONTRACTS.md), [save migration plan](docs/SAVE_MIGRATION_PLAN.md), [asset production plan](docs/ASSET_PRODUCTION_PLAN.md), [future acceptance gates](docs/EXPANSION_ACCEPTANCE.md)

## Run

Use **Godot 4.5.2 standard**, Compatibility renderer. Open `project.godot` and press F5. No addons, accounts or runtime internet are needed. This workstation's ignored engine is in `.tools/godot/`.

```powershell
.tools/godot/Godot_v4.5.2-stable_win64_console.exe --path .
```

For the first familiar: choose Leaves, forage twice, tap the first sprout then the second, select the resulting Moonleaf and Store. In Craft, brew Clover Biscuit and place it at the altar. Button's welcome rewards cover a first decoration.

Local portable review: `build/Moonburrow.exe`. The separately retained `build/review/Moonburrow-0.1.8.exe` is the earlier pacing-review copy; use the [playtest guide](docs/PLAYTEST_GUIDE.md). Builds are ignored local artifacts, not GitHub release downloads.

## Verify

```powershell
python tools/agent_session.py run --agent codex -- powershell -File tools/run_checks.ps1
python tools/agent_session.py run --agent codex -- powershell -File tools/run_checks.ps1 -Render
```

Python 3.9+ is required for the host-only Android safety tests. The wrapper runs those tests, then imports and runs isolated domain/save/input/asset checks, failing on Godot errors or nonzero exits. `-Render` opens native visual/input windows. Captures go into ignored test-results directories. It does not replace physical Android or human testing. See [testing procedures and actual results](docs/TESTING.md).

## Android and protected baseline

The known-good debug APK is `build/moonburrow-debug.apk`. Wireless ADB is the current physical transport; endpoints are discovered dynamically. [Android build/update instructions](docs/ANDROID_BUILD.md) and [reusable device QA pipeline](docs/ANDROID_QA.md) cover non-destructive installation, app-only testing and evidence.

Git tag [`baseline/original-alpha-0.1.12`](https://github.com/Eren-Enou/Moonburrow/tree/baseline/original-alpha-0.1.12) protects the original implemented alpha and closed current QA cycle. [Baseline record](docs/ORIGINAL_ALPHA_BASELINE.md) and [artifact hashes](docs/original_alpha_baseline.json) identify preserved local builds and the complete v1 save fixture. It is not final release acceptance.

A permanent signing identity now exists privately and an inspected non-debuggable candidate has been exported. A separate non-debuggable permanent-signature QA package now passes the first familiar/decor loop and same-key update retention; see [isolated release QA](docs/ANDROID_RELEASE_QA.md). Portable recovery backup and actual shipping-package device/update acceptance remain pending. Its signer differs from the installed debug build: never uninstall or clear progress to force an update. Follow [signing procedures](docs/RELEASE_SIGNING.md). No gift release has been published.

## Continue development with either agent

Read [CURRENT_GOAL.md](docs/CURRENT_GOAL.md), [AGENT_HANDOFF.md](docs/AGENT_HANDOFF.md), [AGENTS.md](AGENTS.md) and [CLAUDE.md](CLAUDE.md). Resume from the documented development branch, not outdated main. Claim `python tools/agent_session.py hold --agent codex` (or claude/manual) in a live terminal; run commands through `python tools/agent_session.py run --agent codex -- COMMAND`. Only one writer/device controller is allowed. The handoff records validated artifacts, current work and safe ownership transfer.

## Project guide

- [Development log](docs/DEVELOPMENT_LOG.md), [known issues](docs/KNOWN_ISSUES.md), [release checklist](docs/RELEASE_CHECKLIST.md)
- [Game design](docs/GAME_DESIGN.md), [architecture](docs/ARCHITECTURE.md), [decisions](docs/DECISIONS.md), [balancing](docs/BALANCING.md)
- [Content guide](docs/CONTENT_GUIDE.md), [asset manifest](docs/ASSET_MANIFEST.md), [art conventions](docs/ART_DIRECTION.md), [audio conventions](docs/AUDIO_DIRECTION.md)
- [Build verification](docs/BUILD_VERIFICATION.md), [alpha release notes](docs/RELEASE_NOTES.md)

[GitHub is the central development repository](https://github.com/Eren-Enou/Moonburrow). Validated commits are pushed incrementally on development branches; main integration and release publication remain separate. Original requests are preserved in `docs/ORIGINAL_REQUEST_PART_1.txt` and `docs/ORIGINAL_REQUEST_PART_2.txt`. Persistent instructions are in [AGENTS.md](AGENTS.md).
