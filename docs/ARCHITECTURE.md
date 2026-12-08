# Architecture

- `scripts/content/catalog.gd`: reads JSON definitions, resolves stable IDs and validates references.
- `scripts/domain/game_state.gd`: sole persistent state schema and defaults.
- `scripts/domain/foraging.gd`: board spawning, movement, merge, pantry transfer and harvesting.
- `scripts/domain/progression.gd`: crafting, deterministic attraction, one-time milestones, economy and decor placement.
- `scripts/persistence/save_store.gd`: untrusted save validation, version gate, recovery, safe writes.
- `scripts/ui/app.gd`: lifecycle, navigation and screen composition. Requests domain operations; saves successes; owns no independent persistent inventory. This presentation script is a starting point; split screens when extending them, rather than adding domain rules here.
- `scripts/ui/ui_kit.gd`: shared native Control presentation and theme.
- `scripts/ui/effects.gd`: passive native geometry, bounded transient groups, short transitions and target-bound reveal/bounce tweens. No domain state or save access. A generation token cancels stale layout callbacks after rebuild/navigation.
- `scripts/ui/audio.gd`: original synthesized feedback and independent music/effects players.

Catalogue content is read once. Screens rebuild only on navigation/actions; no filesystem polling or per-frame game simulation. The board has fixed dimensions for the release but its rules are isolated from the rest of progression. No physics or network services. Save after each meaningful action, setting change, pause/focus loss and exit; persistence never depends on a timer. `user://` is platform-local private storage.

Version 1 is the first schema; no older shipped migration exists. Any future migration must be explicit, tested against committed fixtures, preserve original bytes, and run before strict schema validation. Future versions are opened read-only with a clear warning, never downgraded. Unknown content IDs currently trigger backup recovery or read-only protection instead of being silently removed.

Tests instantiate RefCounted domain classes without presentation. Rendered smoke tests use the actual main scene and separate test save names. No test should use the live `moonburrow.json` path.

Visual feedback runs after actions resolve and save. New layouts invalidate pending callbacks; targets are looked up within their own recipe/decor cards after layout and scroll settle. The effects layer ignores input and stops transient work for reduced motion. Familiar bounce uses the recorded layout origin and replaces an active interaction tween, preventing repeated taps from drifting its position.

## Replaceable artwork and mystery rendering

MoonUI.image has an optional presentation-only silhouette flag. Unknown journal/profile art gets a native ShaderMaterial using scripts/ui/silhouette.gdshader; it substitutes a uniform RGB color while retaining the incoming fragment alpha (source coverage plus inherited opacity). Discovered art receives no material. The shader does not participate in discovery rules, state or saves and adds no raster texture. Source art/portrait paths remain independent catalogue fields, currently sharing each familiar's PNG. See ART_DIRECTION.md for dimensions, center pivots, slot attachment boxes and rendering conventions. Audio owns three independent players and centralized music/ambience paths; see AUDIO_DIRECTION.md. Schema 1 accepts missing ambience only as an additive legacy field, normalizes it to silent in memory, and defers writing until the next meaningful save. Present malformed settings remain invalid. Both loops pause/resume with the app. Android Back disables SceneTree's automatic go-back quit so existing overlay/Home/exit-confirm routing receives the event.

## Touch scrolling convention — 0.1.12

Scrollable cards and buttons use MOUSE_FILTER_PASS; sanctuary room/TextureButtons and Settings CheckButtons follow the same convention. Sliders retain their input handling, and overlay roots still stop input reaching underlying pages. Set gui/common/default_scroll_deadzone=12 logical pixels to permit small tap jitter. Page resets already set scroll_vertical, which cancels kinetic drag. No domain/state/asset contract changes.

This follows the tested engine implementation: [Godot 4.5.2 ScrollContainer](https://github.com/godotengine/godot/blob/4.5.2-stable/scene/gui/scroll_container.cpp) receives propagated press/motion, defaults its deadzone to zero and sends SCROLL_BEGIN after crossing it; [BaseButton](https://github.com/godotengine/godot/blob/4.5.2-stable/scene/gui/base_button.cpp) cancels the pending action on that notification. The193-case regression verifies visible movement within available bounds, no accidental domain actions/save writes/dialog changes and real ordinary taps. It explicitly positions the emulated pointer; physical ADB evidence remains separate.
