# Architecture

- `scripts/content/catalog.gd`: reads JSON definitions, resolves stable IDs and validates references.
- `scripts/domain/game_state.gd`: sole persistent state schema and defaults.
- `scripts/domain/foraging.gd`: board spawning, movement, merge, pantry transfer and harvesting.
- `scripts/domain/progression.gd`: crafting, deterministic attraction, one-time milestones, economy and decor placement.
- `scripts/persistence/save_store.gd`: untrusted save validation, version gate, recovery, safe writes.
- `scripts/ui/app.gd`: lifecycle, navigation and screen composition. Requests domain operations; saves successes; owns no independent persistent inventory. This presentation script is a starting point; split screens when extending them, rather than adding domain rules here.
- `scripts/ui/ui_kit.gd`: shared native Control presentation and theme.
- `scripts/ui/audio.gd`: original synthesized feedback and independent music/effects players.

Catalogue content is read once. Screens rebuild only on navigation/actions; no filesystem polling or per-frame game simulation. The board has fixed dimensions for the release but its rules are isolated from the rest of progression. No physics or network services. Save after each meaningful action, setting change, pause/focus loss and exit; persistence never depends on a timer. `user://` is platform-local private storage.

Version 1 is the first schema; no older shipped migration exists. Any future migration must be explicit, tested against committed fixtures, preserve original bytes, and run before strict schema validation. Future versions are opened read-only with a clear warning, never downgraded. Unknown content IDs currently trigger backup recovery or read-only protection instead of being silently removed.

Tests instantiate RefCounted domain classes without presentation. Rendered smoke tests use the actual main scene and separate test save names. No test should use the live `moonburrow.json` path.
