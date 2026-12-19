# Architecture

December19 art production uses existing fixed`by_color` textures and placed-layer registration;no material shader,portrait editor,gallery renderer,domain/save schema or coordination infrastructure is introduced. Separate Selene snapshots reuse current rendering/memory contracts. Role masks are source-edit data only. [Engineering handoff](art-review/production-2026-12-19/CLAUDE_HANDOFF.md).

Technical art checkpoint (December 17): [department report](TECHNICAL_ART_DEPARTMENT_STATUS.md). Current Selene work uses the existing isolated CPU compositor and numeric arch masks; no runtime renderer, coordination infrastructure, schema or save contract changed. Engineering `ce249a8` is the audited application snapshot.

**Wisp art-only contract:**noapp/state/savecodechanges. Existingplacedlayers support1280x801 with3visiblecontactanchors330/640/950 aty460.5sharedtextures;alpha-factoredreflection/glow andtrimmedlantern;FP3within512pxbudget. One3optionfixture validatescurrentselector,notshippingnarrative/IDs. [Handoff](art-review/wisp-three-position-v1/CLAUDE_HANDOFF.md).

**Morel art contract:**no app architecture/state/save code changed. Existing arbitrary scene canvas/top-left placed layers support27 cropped resources at1280×801,ground640,505. Transparent1px resource represents empty choices under current validator without a code change. Six art-only fixtures validate current scene selector/CPU composition;theirIDs must not ship. [Handoff](art-review/morel-modular-v2/CLAUDE_HANDOFF.md).

**Artwork-only Phase II, December15:** no gameplay,state,saves,renderer or catalogue architecture changed. Data-driven candidate manifest records central source revision/SHA,derivative frames/registration/imports/proofs and proposed destinations. Current scene selector tested in an isolated Git snapshot; proposed Hex anchors and Velvet layer fragment are documented integration inputs,not activated changes. [Handoff](art-review/familiar-phase-ii/CLAUDE_HANDOFF.md) lists renderer dependencies and texture-residency concerns.

Keeper pilot implementation: MoonKeeperCatalog provides distinct appearance/part/frame/ownership validation and sorted data-defined layer contributions, including optional per-base order overrides. MoonKeeperPortrait preserves independent RGBA/material state and shares immutable textures; portrait_tint.gdshader supports solid/split/streak/gradient hair while fixed ink/details and separate irises stay intact. It does not alter MoonState VERSION2, MoonAtelier's animal library or room map. The isolated QA entry has a clearly labeled art-only viewer and color comparison; the normal main scene has no saved Keeper editor yet. This is a focused addition, not a rewrite of the game.

## Governing humanoid extension

ATELIER_CREATIVE_AMENDMENT.md/HUMANOID_ATELIER_PLAN.md supersede the earlier rabbit-first scope. Current saves remain the preserved animal profile/schema2. The new portrait compositor is described above; no saved humanoid editor/library is claimed. Add a focused Keeper registry/appearance validator and data-driven portrait compositor beside MoonAtelierCatalog/MoonLayeredActor. Reuse only common durable record operations, draft/history/revision behavior, permanent ownership and shared immutable-texture practices. Keep anatomical frames/anchors/render ordering independent. Independent rear/front/fringe hair, per-channel masks, left/right iris colors and explicit compatibility are required; clothing/fantasy options have no gender restriction. Implement explicit next-version migration before extending saved Keeper library/framed display state. Do not replace original room placements or cast portrait heads into animal guest sprites. Human art pilot/review and bounded visible thumbnail performance precede catalogue growth.

Connected source now delegates Atelier rendering/library to MoonAtelierView and isolated recovery/Undo to MoonAtelierDraft. Recovery uses a separate bounded JSON file with committed revision checks; it cannot grant ownership or replace the main save. Name writes debounce 0.45s and lifecycle flushes; committed appearance remains unchanged until durable Save. Home and Grimoire link to the editor while the original five tabs remain. Existing authored guests resolve unchanged unless the player explicitly chooses a linked custom display. MoonResident owns only transient bounded pose/tween state; settings and visibility persist in Atelier state, with no absence simulation. QA entry adds read-only visible-control geometry for actual ADB input; it remains excluded from gift exports.

Approved Atelier implementation now adds MoonAtelierCatalog (central JSON definitions and ownership-aware appearance validation), MoonLayeredActor (shared textures, private fur material), and MoonAtelier (candidate-state durable commands for library, reusable unlock, project, display and resident preferences). MoonState source is schema 2; MoonSaveStore accepts validated v1 as migration input, adds empty Atelier defaults in memory and retains exact source bytes at .v1-original before the first successful write. The existing state object is retained when a candidate commits. Old placements remain the sole original-room map. Installed phone builds remain 0.1.13/schema1 until an explicitly tested update. The connected source runtime is described above.

- `scripts/content/catalog.gd`: reads JSON definitions, resolves stable IDs and validates references.
- `scripts/domain/game_state.gd`: sole persistent state schema and defaults.
- `scripts/domain/foraging.gd`: board spawning, movement, merge, pantry transfer and harvesting.
- `scripts/domain/progression.gd`: crafting, deterministic attraction, one-time milestones, economy and decor placement.
- `scripts/persistence/save_store.gd`: untrusted save validation, version gate, recovery, safe writes.
- `scripts/ui/app.gd`: lifecycle, navigation and screen composition. Requests domain operations; saves successes; owns no independent persistent inventory. This presentation script is a starting point; split screens when extending them, rather than adding domain rules here.
- `scripts/ui/ui_kit.gd`: shared native Control presentation and theme.
- `scripts/ui/effects.gd`: passive native geometry, bounded transient groups, short transitions and target-bound reveal/bounce tweens. No domain state or save access. A generation token cancels stale layout callbacks after rebuild/navigation.
- `scripts/ui/audio.gd`: original synthesized feedback and independent music/ambience/effects players.

Catalogue content is read once. Screens rebuild only on navigation/actions; no filesystem polling or per-frame game simulation. The board has fixed dimensions for the release but its rules are isolated from the rest of progression. No physics or network services. Save after each meaningful action, setting change, pause/focus loss and exit; persistence never depends on a timer. `user://` is platform-local private storage.

Version 1 is the first schema; no older shipped migration exists. Any future migration must be explicit, tested against committed fixtures, preserve original bytes, and run before strict schema validation. Future versions are opened read-only with a clear warning, never downgraded. Unknown content IDs currently trigger backup recovery or read-only protection instead of being silently removed.

Tests instantiate RefCounted domain classes without presentation. Rendered smoke tests use the actual main scene and separate test save names. No test should use the live `moonburrow.json` path.

Visual feedback runs after actions resolve and save. New layouts invalidate pending callbacks; targets are looked up within their own recipe/decor cards after layout and scroll settle. The effects layer ignores input and stops transient work for reduced motion. Familiar bounce uses the recorded layout origin and replaces an active interaction tween, preventing repeated taps from drifting its position.

## Replaceable artwork and mystery rendering

MoonUI.image has an optional presentation-only silhouette flag. Unknown journal/profile art gets a native ShaderMaterial using scripts/ui/silhouette.gdshader; it substitutes a uniform RGB color while retaining the incoming fragment alpha (source coverage plus inherited opacity). Discovered art receives no material. The shader does not participate in discovery rules, state or saves and adds no raster texture. Source art/portrait paths remain independent catalogue fields, currently sharing each familiar's PNG. See ART_DIRECTION.md for dimensions, center pivots, slot attachment boxes and rendering conventions. Audio owns three independent players and centralized music/ambience paths; see AUDIO_DIRECTION.md. Schema 1 accepts missing ambience only as an additive legacy field, normalizes it to silent in memory, and defers writing until the next meaningful save. Present malformed settings remain invalid. Both loops pause/resume with the app. Android Back disables SceneTree's automatic go-back quit so existing overlay/Home/exit-confirm routing receives the event.

## Touch scrolling convention — 0.1.12

Scrollable cards and buttons use MOUSE_FILTER_PASS; sanctuary room/TextureButtons and Settings CheckButtons follow the same convention. Sliders retain their input handling, and overlay roots still stop input reaching underlying pages. Set gui/common/default_scroll_deadzone=12 logical pixels to permit small tap jitter. Page resets already set scroll_vertical, which cancels kinetic drag. No domain/state/asset contract changes.

This follows the tested engine implementation: [Godot 4.5.2 ScrollContainer](https://github.com/godotengine/godot/blob/4.5.2-stable/scene/gui/scroll_container.cpp) receives propagated press/motion, defaults its deadzone to zero and sends SCROLL_BEGIN after crossing it; [BaseButton](https://github.com/godotengine/godot/blob/4.5.2-stable/scene/gui/base_button.cpp) cancels the pending action on that notification. The 193-case regression verifies visible movement within available bounds, no accidental domain actions/save writes/dialog changes and real ordinary taps. It explicitly positions the emulated pointer; physical ADB evidence remains separate.

## Proposed expansion boundaries (not implemented)

The user-authorized strategic direction is in PERSONAL_DESIGN_BIBLE_v4.md; the reconciled plan was reviewed/approved December 8, with cross-agent infrastructure before substantial implementation. Keep this current architecture and add focused boundaries rather than rewrite the project. Contracts and explicit state/migration rules are in ATELIER_CONTRACTS.md and SAVE_MIGRATION_PLAN.md.

| Responsibility | Incremental implementation intent |
|---|---|
| Atelier content registry | Separate validated base/part/pattern/palette definitions and indexes; stable IDs and compatibility, no renderer dependency |
| Atelier domain | Independent appearance instances, ownership checks, create/edit/duplicate/delete; no familiar-count/reward aliasing |
| Draft controller + editor/library views | Ephemeral preview/Undo/dirty state, keyboard/Back handling, separate private draft recovery; no per-slider main-save mutation |
| New command commit boundary | Candidate state → validation → safe persistence → install value → feedback; whole-operation failure leaves committed state unchanged |
| Composition view | Legacy authored sprites and data-driven layers behind one display boundary; shared textures, independent material/color state |
| Sanctuary adapter | Retain canonical original placements; linked custom guest references and later separate room records/skins without duplicate writable layout maps |
| Resident controller | Bounded idle/inspect/settle, eligible anchors, species-specific poses; no per-frame autonomous world simulation or care debt |
| Migration service | Version detection/old validation/pure transform/target validation/original-byte preservation before current save commit |

Existing app.gd mutates domain memory before save(); a failed write warns but does not roll that RAM action back. The new multi-field creator/unlock/delete commands must persist a staged candidate before installing it. Preserve/refit existing algorithms and object references deliberately; do not call a generic future-version guard a completed migration.

Default migrated presentation remains the original room/collection. New render/cache data is derived, not save truth. Missing visual resources need safe fallback without erasing user choices; malformed economic references retain strict protection. No cloud, ECS, new engine, skeletal conversion of all current art or free-physics furniture framework is required.

Host-only release_signing.ps1 uses private local material and creates inspected candidates; it is not an app/runtime dependency. Main Android package/signature chains and app-scoped test boundaries remain protected. Keep future fresh review fixtures isolated from the complete physical baseline.

## Test-only release boundary

BuildQA stages tracked production inputs into a separate ignored project/package and adds tests/android_release_qa_entry.gd only there. The entry instantiates the unchanged main scene and reads committed-file hashes into QA app-PID logs; it has no save-write/grant/reset path. Exact package foreground guards isolate main and QA, with the original main save protected by byte comparisons. Normal Build excludes this entry/feature, verified in actual APK resources/project. This is host/test infrastructure, not an expansion architecture or player save-export feature. See ANDROID_RELEASE_QA.md; diagnostic polling is not a shipping-performance benchmark.
