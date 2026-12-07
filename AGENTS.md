# Moonburrow

Build a cozy, gothic-cute offline Android sanctuary game as a Christmas gift for December 25, 2026. Read docs/DEVELOPMENT_PLAN.md and docs/DEVELOPMENT_LOG.md before continuing. Original requirements are preserved in docs/ORIGINAL_REQUEST_PART_*.txt.

- Godot 4.5.2 standard, typed GDScript, native 2D and Control UI, portrait. No runtime network dependencies.
- Keep authoritative state and gameplay rules outside presentation. Content uses stable JSON identifiers. Do not rename saved IDs casually.
- Work in runnable vertical slices; run Godot headless import and tests after domain changes. Verify UI separately; never equate tests with physical Android verification.
- Save every successful meaningful action. Validate loaded data, retain backups, refuse unsupported future saves, never silently overwrite damaged progress.
- Content and artwork must be replaceable independently. Mark procedural/placeholder art honestly. See asset manifest before replacing assets.
- No ads, purchases, energy, punitive absence, timers gating progress, daily pressure, or runtime AI. No personal facts invented for the recipient.
- Prioritize complete loop, save safety, usable mobile UI, all release content, artwork, QA, Android distribution; defer speculative expansion.
- Do not commit credentials, keystores, engine binaries, caches, or build artifacts. Preserve unrelated work. Do not push or publish.
- Maintain roadmap, decisions, known issues, tests, and actual verification evidence. The overall goal stays incomplete until release acceptance criteria pass.
