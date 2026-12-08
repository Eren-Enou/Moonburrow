# Moonburrow

Build a cozy, gothic-cute offline Android sanctuary game as a Christmas gift for December 25, 2026. Read docs/DEVELOPMENT_PLAN.md and docs/DEVELOPMENT_LOG.md before continuing. Original requirements are preserved in docs/ORIGINAL_REQUEST_PART_*.txt.

- Godot 4.5.2 standard, typed GDScript, native 2D and Control UI, portrait. No runtime network dependencies.
- Keep authoritative state and gameplay rules outside presentation. Content uses stable JSON identifiers. Do not rename saved IDs casually.
- Work in runnable vertical slices; run Godot headless import and tests after domain changes. Verify UI separately; never equate tests with physical Android verification.
- Save every successful meaningful action. Validate loaded data, retain backups, refuse unsupported future saves, never silently overwrite damaged progress.
- Content and artwork must be replaceable independently. Mark procedural/placeholder art honestly. See asset manifest before replacing assets.
- No ads, purchases, energy, punitive absence, timers gating progress, daily pressure, or runtime AI. No personal facts invented for the recipient.
- Prioritize complete loop, save safety, usable mobile UI, all release content, artwork, QA, Android distribution; defer speculative expansion.
- Do not commit credentials, keystores, engine binaries, caches, or unnecessary build artifacts. Preserve unrelated work. Push validated development commits regularly to the appropriate GitHub branch; publishing a release remains separate.
- Maintain roadmap, decisions, known issues, tests, and actual verification evidence. The overall goal stays incomplete until release acceptance criteria pass.
- All current art/audio/direction approvals are provisional for development and integration, not final release approval. Make routine creative decisions autonomously within the established aesthetic; seek input only for a fundamental direction change. Preserve exact historical feedback without promoting it to final acceptance.
- Keep assets independently replaceable and references centralized/data-driven; retain source art, generators and parameters. Document dimensions, pivots, attachment points and rendering conventions. Music, ambience and SFX require independent volume controls. Iterate after physical Android playtesting.

## Persistent Git workflow

- GitHub is the central development source of truth: https://github.com/Eren-Enou/Moonburrow. At each session start check the current branch, working tree and remote state; fetch regularly and account for parallel development before integration.
- Preserve user and other-agent changes. Never force-push, rewrite shared history or destructively resolve conflicts without explicit approval. Do not merge into main unless authorized or allowed by the established workflow. Continue feature work on a branch when that authorization is absent.
- Commit each coherent validated feature, improvement, fix or asset integration incrementally; do not wait for the whole goal. Push completed commits regularly so GitHub reflects development. A missing remote/authentication is a synchronization issue to resolve, not a reason to discard local progress or invent a successful push.
- Use descriptive consistent prefixes: feat:, art:, audio:, fix:, test:, balance:, docs:, refactor:, perf:. Substantial commits need a body describing implementation, rationale, validation and known limits.
- Commit production art/audio/Godot resources and their relevant generators, prompts, parameters, sources and licenses with implementation. Keep caches, temporary files, credentials, signing keys and unnecessary builds excluded.

## Synchronized development documentation

Keep README.md, AGENTS.md and docs/DEVELOPMENT_LOG.md, DEVELOPMENT_PLAN.md, GAME_DESIGN.md, ARCHITECTURE.md, DECISIONS.md, ASSET_MANIFEST.md, ART_DIRECTION.md, AUDIO_DIRECTION.md, TESTING.md and KNOWN_ISSUES.md accurate. Create missing documents where needed; link shared conventions rather than duplicating them.

At meaningful checkpoints document what changed, what was implemented and actually tested, what remains unverified, autonomous decisions, physical Android needs and next work. Never call untested behavior verified or incomplete work finished. Provisional integration approval is distinct from final release approval. These requirements are normal autonomous development work, not recurring approval gates.

## Dedicated physical Android testing

The developer authorizes Moonburrow-only ADB installs/updates, launch/stop, injected touch/Back/Home, app screenshots/logs, memory/performance and lifecycle/save testing on the Motorola Moto G 5G (2022). Wireless ADB is the current transport; discover changing endpoints or accept an explicit serial, never hardcode IP/ports. Keep pairing codes, unique identifiers and raw private captures out of Git. Never factory reset, root, unlock bootloader, inspect personal files/accounts, modify unrelated apps or device-wide settings. Do not uninstall or clear Moonburrow data to test update retention. Preserve progress; use isolated fixtures for destructive recovery checks. Distinguish automated ADB observations from human visual/audio/tactile/play-quality assessment. See docs/ANDROID_QA.md.

## Permanent signing identity

A developer-authorized permanent local identity now exists outside Git. Use tools/release_signing.ps1 Verify/Build and docs/RELEASE_SIGNING.md; never regenerate or rotate it to resolve a build issue. New refuses existing material. Portable backup/recovery and actual permanent-signature device/update acceptance remain gates. Never print passwords, commit signing material or overwrite the existing debug-installed phone progress to test a different signer.
