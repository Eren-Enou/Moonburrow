# Consequential decisions

## 2026-12-08 — Depth without obligation (Claude, depth /goal)

- **Treat stories are one-time and optional.** Sharing a friend's favourite offering reveals one note the first time. Later shares are just a nice moment. This gives gathering a purpose after the last friend without decay, schedules or grinding.
- **Familiar reactions are per session and never saved.** Nothing is owed and nothing is lost by being away.
- **Exploration grows by sequence, not by map.** One finale per place (five, telling the island's story) before any new location.
- **Previews never change anything.** A look still to find and a reward colour are shown on the player's Keeper in a dialog only. Ownership is unchanged.
- **The playtest is a separate Android package** (`.playtest`), not a mode of the QA or main app. Separate app data is the strongest guarantee that neither real save can be touched. Same permanent key, non-debuggable, VIBRATE only.
- **Art prep stops short of integration.** The replacement check now also refuses missing palettes and new exclusions between shipped parts, both of which could invalidate saved outfits or looks. This is additive to the shared contract and does not change it for the art branch; recorded in KEEPER_ART_INTEGRATION.md.

## 2026-12-08 — Merge helpers and the first creative choice (Claude, creative-sanctuary /goal)

- **Tidy** only sorts.
- **Pair up** merges each matching pair exactly once at its current tier, never in a chain, so lower tiers a recipe needs are not swept away. It only does what tapping each pair would do: nothing is spent, skipped or timed, and there is no cost.
- **Wish markers** (✦) cover the wished ingredients and every lower tier that makes them, unless the pantry already holds enough.
- **First Keeper:** after the intro, a fresh save offers the free looks on the default Keeper. Choosing one saves the Keeper (unnamed) and hangs the portrait. "Decide later" goes straight to the unchanged field guide. Existing saves never see it.
- **Side effect:** saving and hanging that first Keeper meets two ideas of "A Keeper of Your Own", so a player can finish their first journal project within about 15 taps. This is intended: an early creative reward.

## 2026-12-08 — Wardrobe without re-locking pieces (Claude, creative-sanctuary /goal)

The goal asks for earned cosmetics with a generous starter wardrobe and no mass-produced Keeper art. The current wardrobe has only four outfits and three backdrops, and new humanoid art belongs to Codex's Pilot v3, so locking existing pieces would shrink the starter wardrobe. Instead:

- **Authored looks:** coordinated combinations of existing pieces and colours, some with a suggested hair colour, in content/wardrobe.json. Each is earned once from a find, a friend, a journal project or the crafted keepsake. Availability is read from those records, so no unlock is stored or can be lost.
- **Scope of a look:** it changes only the outfit slots and the outfit and lip colours, plus the hair colour where it suggests one. It never changes the face, skin, eyes or hair shape. It is undoable like any edit.
- **Collections:** the eight named collections (Velvet Reverie, Mosswild Grove, Astral Reverie, Hollowveil, Dreamtide Carnival, Neon Menagerie, Patchwork Atelier, Hearth) group looks, Keeper colours (each colour in exactly one), treasures (by decor collection) and lights.
- **Saved outfits:** stored as the additive v4 `atelier.keeper_outfits` (up to 12, owned pieces only, raw RGBA). Removing one never changes a Keeper.
- **Art contract:** part ownership is unchanged, and the art workstream is notified in AGENT_HANDOFF.md that looks refer to part IDs.

## 2026-12-08 — Sanctuary expression (Claude, creative-sanctuary /goal)

Placement stays slot-based, as the goal allows; free placement would need new art bounds and touch dragging and would put the Dec 20 freeze at risk.

- **Nooks:** three new ones (curtain_hook, sill_left, sill_right). The shelf, botanical, floor and cushion nooks each accept a second category. Positions were checked against the painting with tools/room_review_raster.gd. Existing placements stay valid because categories only widen.
- **Nook picker:** shows a preview of the room, offers every owned piece that suits the nook, says when a piece would move from another nook, and changes nothing until "Place it here". `MoonProgression.place(..., move)` moves a piece instead of refusing.
- **Undo:** keeps the last 20 placements in the session only.
- **Atmospheres:** content/sanctuary.json gives a light tint on the room's children and an optional additive gradient glow. Three are free; five come from journal projects and are derived from `journal.done`, so there is no second unlock record.
- **Save:** the chosen id is the additive v4 top-level `atmosphere`, optional for early v4 documents. An atmosphere that is not yet available falls back to moonlit.

## 2026-12-08 — Moon Journal projects (Claude, creative-sanctuary /goal)

- Projects live in content/projects.json. Each lists ideas of generic kinds: placed decor by category or collection, Keepers, hung portraits, companions, finds, Keeper colour families, animal designs, guests, contented friends, notes, friends and finished projects.
- A project is ready when `need` of its ideas are true at once, and `need` is always fewer than the number of ideas, so each can be finished more than one way.
- Ideas show ✓ or ○ with no scores or failure wording.
- Finishing is a tap. The reward is a Keeper colour from the shared palette registry, and the content validator requires every colour to have exactly one source (a find or a project).
- Colour families are broad HSV bands over every Keeper colour except skin. Skin is never treated as a costume choice, and no realistic skin tone is gated; the only earned skin colours are fantasy ones.
- The `journal` record (`{done: []}`) is additive within v4, like `keeper_companions`. It is optional at validation, added in memory on load, and finished projects stay finished whatever changes later.

## 2026-12-08 — Familiar companionship without upkeep (Claude, creative-sanctuary /goal)

- Each familiar loves one collection, category or piece, in content/companions.json.
- While it is placed they show a heart and say so. Without it they are wistful and drop a gentle hint; nothing decays, is owed or is lost.
- The first visit to a contented friend reveals their Grimoire note. This makes rearranging decor a reason to explore their tastes, and makes all 16 notes reachable.
- Lines cycle in order per session, which is not saved.
- A Keeper may have one companion familiar who lives here, stored as `atelier.keeper_companions` (Keeper id → familiar id). It is validated against saved Keepers and resident familiars, and cleared when the Keeper is removed.
- It is an additive v4 field, not a schema bump. The earliest v4 documents without it stay valid and gain an empty record in memory.

## 2026-12-08 — Wanderings and schema v4 (Claude, under the developer's creative-sanctuary /goal)

Exploration is a map of authored places (meadow, ruins, Mosswild, Moonwater, Starfall). Each place has one-time, free points of interest. A find gives pantry ingredients, a little Moon Dust, a Keeper colour, a familiar note or a new path.

- No timers, energy or repeat obligations.
- Places open by friend count, or earlier through an in-world find: the ruins signpost and the star chart.
- Keeper colours live in content/wanderings.json, not the portrait catalog, so the Pilot v3 art contract is unchanged. Saves store colour values, so swatch availability never invalidates a Keeper.
- Schema v4 adds a validated `wander` record. v1, v2 and v3 sources migrate in memory, with an exact `.v3-original` backup.
- The Forage tab became Wander. During the first-friend guide it still leads straight to the meadow board; afterwards it opens the map, and Back from a place or the board returns to the map.
- Scenes reuse existing paintings with per-place crop and tint. They are labelled functional; dedicated paintings are requested in ART_REQUESTS.md.

## 2026-12-08 — Painted modular raster approved; parallel worktrees authorized (developer)

The developer approved the recommended production method: painted modular raster components on coordinated master templates, made with Codex image generation once usage returns. v1 remains the functional art; v2 is the historical fallback; neither is the final direction. The developer also authorized two simultaneous workstreams: Claude (game/app, this checkout, feat/keepers-atelier, phone) and Codex (Pilot v3 art, worktree ../Moonburrow-Art, art/keeper-pilot-v3). The single-owner lease is deliberately adapted, not disabled: one exclusive lease per working directory plus one shared Android device lease. Locks moved from %LOCALAPPDATA% (which MSIX redirected per app, so they never excluded each other) into the shared git directory. Lease tests cover parallel worktrees, device exclusivity and lease location. Contract: KEEPER_V3_ART_PIPELINE.md. Brief: CODEX_PILOT_V3_BRIEF.md.

## 2026-12-08 — v2 not approved; art production route re-evaluated (developer + Claude)

The developer rejected v2 as the artistic direction: rigid, symmetrical, mechanical and childish, and fixing it needs better character design, not more detail. The modular engineering is kept and v2 stays as a technical fallback. Claude's honest assessment: it has no image generation and draws only by code, and procedural SVG cannot reach expressive indie illustration. The recommended Pilot v3 route is hybrid raster components on master templates, from Codex image generation (which made the painted sanctuary art) and/or a human illustrator. Recoloring uses grayscale value layers with the new ramp tint. The compositor stays independent of how art is produced: any SVG/PNG/WebP layer that passes MoonKeeperPackCheck drops in. Details and the four-character v3 brief: KEEPER_ART_PRODUCTION.md.

## 2026-12-08 — Painted pilot v2 as a review-only catalog with the same IDs (Claude)

v2 lives beside v1 (assets/keepers/pilot-v2, content/keeper_portraits_v2_pilot.json) instead of replacing it, so the developer can compare and reject without a rollback. It keeps base keeper_bust_v1, the 512×640 frame, slots, channels and every shared part ID/slot/ownership, so approval becomes a single catalog switch with no save migration once the remaining v1 parts are redrawn. Line art lives in the tinted layers (shades of each color) and brows draw above the fringe so expressions are never hidden. Review images are rasterized headless through Godot's own SVG loader to avoid visible windows and audio on the developer's PC.

## 2026-12-08 — Keeper art review: revise pilot before expansion (developer)

Developer's answers (Dec 8, after trying QA22 on the phone):
1. **Direction: revise the pilot first.** Do not expand in the current flat vector style. Redraw a small revised pilot (2–3 looks) with a softer painted finish closer to the sanctuary, bigger expressive eyes and strand-textured hair; then review again before mass production.
2. **Faces: need more expression.** Larger anime-influenced eyes, more eye shapes, brows and blush, and expressions beyond mouth swaps.
3. **Hair priorities:** long flowing styles (very long, layered, wavy rear hair) and updos/buns (buns, braided crowns, ponytails, pigtails) first.
4. **Fashion priorities:** Velvet (vintage gothic: velvet, lace, corsets, chokers), Carnival (stripes, ruffles, masks, harlequin), and deepening the drafted Midnight/Hearth/Mosswild/Celestial. Iridescence is not prioritized.
5. **Room fit:** answered through 1 — the portrait style moves toward the painting.

Next art work is a revised pilot v2 of 2–3 looks, reviewed before any mass production. Recorded in KEEPER_PORTRAIT_PILOT.md.

## 2026-12-08 — Keeper schema v3, pinned preview and procedural frame (Claude)

Keepers are a separate atelier.keeper_designs library with a separate draft file rather than a generalized record table: the animal contract keeps working unchanged and the second profile shares only the commit boundary, ownership and draft adapter. Migrations go directly from any validated source to v3 in memory with exact per-version backups. The editor pins its live preview in the sticky action bar because a top preview pushed options off-screen at 540×960. The sanctuary frame is a procedural gold border at a data-defined room position (content/sanctuary_frames.json) so it stays independent of decor slots and guest positions; replaceable by authored frame art later. Version bumped to 0.3.0/code 17 for the schema change.

## 2026-12-08 — Serialize fresh resource imports and preserve failed streams

Repeated fresh Windows Godot imports failed around font loading (including access violation), while warm imports/runtime checks passed. Disable project editor/import/use_multiple_threads as a conservative build workaround; [Godot's 4.5 ProjectSettings reference](https://docs.godotengine.org/en/4.5/classes/class_projectsettings.html#class-projectsettings-property-editor-import-use-multiple-threads) confirms that this controls parallel resource import. Two separate fresh serialized QA19/QA20 import/export runs completed cleanly. This is observed mitigation, not a proven engine root-cause fix or runtime threading change. The signing helper now writes redacted import/export streams before throwing on nonzero native exits, with concise failure paths; two synthetic-secret tests cover success/failure logs without accessing real credentials. Documentation review PNGs are excluded from Godot import via .gdignore.

## 2026-12-08 — Bounded editable portrait pilot before art scaling

Use original AI-assisted SVG paths/neutral shading with separately rendered ink, iris and fabric/hair channels for one coordinated pilot; preserve generator, central recipes, actual human frame and rendered source identities. This establishes replaceable composition contracts without personal imagery, copied Picrew art, a bitmap for each combination or a game rewrite. It is not human-made artwork or final suitability approval. Four outfits and six study compositions demonstrate range without producing all proposed collections. All layers import at a 512px cap; actual phone behavior/memory and coordinated developer art review precede further asset growth. Keeper saves/editor/next migration remain separate implementation work.

## 2026-12-08 — Humanoid Keeper Creation becomes primary

The developer's archived ATELIER_CREATIVE_AMENDMENT.md supersedes v4's rabbit-first/deferred-human assumptions. Primary Keeper Creation is an original expressive shoulder-up illustrated creator/Sketchbook; Familiar Creation remains separate and valuable. Safely checkpointed active native animal work at 0fedc62 with fixed branch checkpoint/atelier-reusable-foundation-0.2.1 before structural changes. Preserve IDs, schema2 animal records/drafts/ownership and untouched main v1 progress. Reuse proven lifecycle/atomic/ownership infrastructure, with distinct portrait registry/anatomy/composition and a future explicit migration. Avoid a project rewrite or forcing rabbit pivots onto humans. Generous ungendered expression, hair/facial/fashion range and framed portrait integration outrank more animal assets. Coordinated humanoid pilot/contact sheet/phone art review is an explicit gate before mass production; routine engineering does not need another general approval. HUMANOID_ATELIER_PLAN.md records scope, sequence, risks and deferred systems. No humanoid art or implementation is claimed by this decision.

## 2026-12-08 — Explicit Atelier state and failure-safe commands

Keep all original save fields and add one bounded Atelier group: independent 32-hex random design IDs, names up to 40 Unicode characters, versioned appearances, permanent earned unlocks, display links, optional project and resident preferences. Free content ownership resolves from definitions. Appearance colors persist opaque RGBA values rather than being reapplied from mutable palette presets. Whole-state validation rejects malformed ownership/compatibility/references; unsupported visual IDs currently protect the save through read-only recovery rather than silently deleting choices. Preserve exact v1 bytes in an independent immutable backup, alongside normal rolling backups. New commands copy, validate and persist before installing state.value, so rejected writes do not spend resources. This is incremental infrastructure; original domain algorithms are preserved.

## 2026-12-07 — Engine and renderer

Context: empty repository, Android and local Windows iteration. Decision: Godot 4.5.2 standard, Compatibility rendering, native Control UI, portrait 540×960 design canvas. Rationale: stable documented Android support and simple 2D needs. Alternatives: experimental releases, .NET, web wrappers. Consequences: Android SDK 35/JDK 17 tooling, matching export templates, GLES compatibility. Reversible before release with full regression tests. Official references: https://godotengine.org/download/archive/4.5.2-stable/ and https://docs.godotengine.org/en/4.5/tutorials/export/exporting_for_android.html.

## 2026-12-07 — Pantry boundary and chosen trails

Context: unlimited foraging risks randomness and repetitive board clearing. Decision: explicit Store transfer and selectable ingredient families; recipes consume pantry ingredients only. Rationale: understandable ownership, testable crafting, guaranteed progress without timers. Alternatives: direct board consumption, random family drops. Consequences: less board pressure and fewer hard decisions; human playtest required. Reversible domain implementation; stable existing ingredient/save IDs must remain.

## 2026-12-07 — Small data model

Context: release deadline and future content growth. Decision: JSON catalogue and separate domain/persistence/presentation classes rather than a generic framework. Rationale: inspectable content and simple extensions. Alternatives: dozens of Resource subclasses, a single global manager. Consequences: validation must be strengthened alongside schema growth; screen presenter is deliberately simple. Reversible using content conversion without renaming IDs.

## 2026-12-07 — Safe failure for saves

Context: gift progress should never disappear silently. Decision: validated temporary write, verified previous-file backup, damaged-file preservation before recovery, future/corrupt unrecoverable saves locked against writing. Alternatives: discard unknown content, silently reset. Consequences: developer recovery needed for unsupported IDs/corruption; demo session may remain playable but is clearly unsaved. Safe-write tests pass on this Windows filesystem, mobile interruption tests remain required.

## 2026-12-07 — Distribution identity

Context: private installable APK needed early. Decision: `org.moonburrow.sanctuary`, version 0.1.0/code 1, ARM32+ARM64, min API 24, target API 35, vibration only. Debug key lives in ignored `.tools/`. No release key invented or committed. Consequences: permanent release signing must be supplied/backed up before gifting, and future builds must keep package and signer. Package choice becomes difficult to change after release.

## 2026-12-07 — Remove demonstrated decoration grind

Context: full-collection simulation showed a 235-Dust shortfall, requiring 470 repetitive forage/harvest domain actions after 114 actions to collect the familiars. Decision: final eight-familiar milestone awards 350 rather than 100 Dust. Rationale: finishing the familiar constellation should fund the complete initial decoration catalogue, a meaningful completion reward rather than a new grind. Alternatives: batch harvesting, cheaper decor, new reward systems. Consequences: total discovery/stage Dust 765 versus 750 catalogue cost; early prices and recipe costs unchanged. Reversible before release. After shipping, never silently re-award or revoke a claimed milestone; use an explicit migration/compensation policy if necessary.

## 2026-12-07 — Darker Gothic artwork and bounded texture imports

Context: user reviewed first painted sanctuary and requested darker/more Gothic. Decision: preserve v1, generate a v2 with deeper charcoal/plum, pointed Gothic tracery, dark lace and restrained warm candle pools; keep floor readable. Integrate eight transparent storybook familiar candidates. Rationale: follow explicit art steering while keeping customizable layers independent. Consequences: every generated candidate still needs approval and in-game review, existing SVGs remain prototypes. Familiar textures capped at 512px in Godot imports; environment capped at 1024px, source PNGs preserved. Reversible by changing content references/import settings; no save changes.

## 2026-12-07 — Cauldron prepared-action hierarchy

Context: shared cup placeholders obscured offering identities, ready stock was embedded in the brew button and newly available pages could sit below sealed pages. Decision: eight distinct painted candidates; available pages first in content order; larger art and pantry icons/counts; prepared count and highlighted altar action above requirements. Bring the prepared card into view after brewing, with a smaller prepared-group fallback when a full card cannot fit. Rationale: make the next meaningful action clear without remembering a previous screen or adding progression rules. Alternatives: a separate altar screen or additional navigation. Consequences: display order changes as recipes unlock; state, recipe costs, discovery conditions and save schema are unchanged. Reversible presentation change. Verified by 32 brew/auto-focus/altar workflows; human usability review is still required.

## 2026-12-07 — Expanding portrait viewport and stronger layout evidence

Context: default `keep` stretch aspect rendered a 432×768 image inside a requested 432×960 window. Existing content-bound checks missed the letterboxing, and filenames overstated actual capture resolution. Decision: `canvas_items` with `expand` aspect; native Control layouts fill the resulting logical viewport. Assert logical aspect and rendered pixel dimensions at 540×960, 360×640, 432×960 and 600×800. Convert synthetic input coordinates to window pixels using `Viewport.get_stretch_transform()` and run tall/wide input loops. Rationale: place navigation at the usable window edge and use actual phone-shaped space. Alternative: retain letterboxing. Consequences: logical canvas can grow taller or wider than the 540×960 base; scroll/card layout must remain responsive. Reversible configuration change, no save impact. Current four-size matrix passes; physical safe-area/cutout behavior remains unverified. API reference: https://docs.godotengine.org/en/4.5/classes/class_viewport.html#class-viewport-method-get-stretch-transform.

## Rectangular decoration slots and shop continuity

The painted set exposed the square prototype box as too small for rugs and wide wall ornaments. Optional finite positive `slots[].size` controls the design-space box while retaining the original scale fallback and stable slot IDs. Enlarged shelf/lighting pieces and moved the keepsake into foreground space so the rabbit plush remains visible with all eight familiars. Texture aspect is preserved, and four-size room-bound checks plus inspected compositions cover the change on desktop. No placement-coordinate data is stored in saves.

Decor purchases and placement previously rebuilt the page at the top, losing a scrolled treasure. The page now refocuses its card after the layout settles and offers a direct Home action when placed. Added actual handler workflows for every decoration/size, separately from economy reachability. Descriptions are required validated content because the presentation now displays them.

## Supporting scenes and startup continuity

Forage scenery is a noninteractive full-window layer under existing controls, so it adds no vertical space and preserves all thirty tiles and pinned actions. Bright foliage failed a rendered background-contrast check; native dark label panels now provide consistent backing for HUD, pantry wish and selection guidance. The check samples actual rendered backing pixels with glyph colors hidden and inward-rounded scaled bounds; partially covered edge pixels are excluded. These are specific desktop checks, not blanket mobile/accessibility certification.

The island and wordmark are part of the existing introduction, with an explicit pinned Become the Keeper action. The guide similarly pins Into the wilds. Discovery adds an illustrated stage within the original scrollable dialog and honors reduced motion. No new game system or forced waiting was added. The PNG wordmark replaces the default engine boot image with minimum_display_time zero, using [Godot 4.5 ProjectSettings boot-splash properties](https://docs.godotengine.org/en/4.5/classes/class_projectsettings.html#class-projectsettings-property-application-boot-splash-image). Native boot rendering still needs direct platform review.

## Separate Android emulator artifacts

The physical-phone review APK remains ARM32/ARM64. A separate x86_64-only preset enables native-ABI emulator testing without overwriting either preserved ARM update artifact. Rebuilt the baseline in an isolated ignored checkout, preserving source/catalogue/save IDs and signer; label the resulting pair as rebuilt ABI variants, not original binaries. Software CPU emulation proved unusable on this workstation. Use the verified acceleration preflight or a phone rather than changing firmware/Windows features automatically or asserting a desktop test proves Android behavior. Independent game polish continues while hardware is unavailable.

## Nonblocking magic feedback

Native stars/rings and short Dust badges provide merge/craft/placement/reward feedback without introducing texture assets or a gameplay wait. Actions and saves finish first; a generation token and scoped target lookup prevent queued effects from following a stale screen or the wrong recipe. Three concurrent groups are admitted, excess bursts dropped, and every effect is passive to input. Reduced motion bypasses transient effects and menu/reveal fades. The first reward capture overlapped HUD and milestone text; moved it to the harvested tile or an open corner of the summoning dais, with a dark text backing.

Repeated familiar taps previously started bounces from the already displaced position, allowing upward drift. Target-bound replacement tweens now return to the layout's recorded resting position; resize cancels that bounce before recording a new origin. Navigation fades only on actual destination changes, not every board action. Milestone award logic is unchanged; only the starting zero-reward stage's unnecessary discovery notice is omitted. Placement and familiar interaction now have distinct original synthesized sounds; human listening remains separate from sample/headroom checks.

## Original launcher family

Extended the project's original crescent-and-rabbit SVG emblem with midnight/plum backing, ivory/gold details, a small star and an alpha-only monochrome variant. This is a repo-native vector system, so no raster generation was needed. Followed [Android adaptive icon guidance](https://developer.android.com/develop/ui/compose/system/icon_design_adaptive): 108dp full layers, essential mark within the conservative 66dp safe circle, at least 48dp dimensions. Source raster ink measures 196×248px at 4px/dp with no pixels outside the safe circle. Background fills the complete layer; foreground carries no outer launcher mask. Desktop mask previews and compiled APK/pixel checks establish configuration and source fidelity, not native launcher quality or human approval. No gameplay, economy, content IDs or saves changed.

## Music loop boundaries use decoded samples

Godot's WAV importer compresses the song as QOA. Encoded bytes cannot be divided by two to infer decoded PCM frame count. Compute loop_end from get_length() × mix_rate, rounded to an integer. [Godot 4.5 AudioStreamWAV documentation](https://docs.godotengine.org/en/4.5/classes/class_audiostreamwav.html) defines loop boundaries in samples and QOA data as a complete encoded file. The regression test exercises real later-section playback, wrapping and pause/resume, including the built Windows package. Keep music composition/listening approval separate from playback correctness.

## Sanctuary music arrangement and direction

Replaced the 32-second sketch with an original 80-second minor-key sanctuary waltz candidate: 72 BPM, 3/4, A / A-variation / B / A-return over 32 bars. Music-box melody, soft organ, sparse plucks and bass keep the darker Gothic mood gentle. Explicit original score and additive synthesis use no samples/services. Circular accumulation retains note releases and quiet delays across the end/start, with no global fade or silent ending. Start is rotated less than 10ms toward a zero crossing. Source headroom/continuity checks and real imported playback are independent from musical judgment. Developer selected “Continue with this musical direction” after the audio preview; record this precisely as direction approval, leaving final mix and phone listening open. Retained v1 unchanged for comparison. No gameplay, saved IDs, economy or schema changes.

## Inspect alpha composites before requesting cutout replacement

Earlier source previews suggested broad auras around four decorations. Actual source alpha reveals 0.50–0.68 million colored exterior pixels per asset are fully transparent. Native imported-texture composites show clean outlines over four contrasting backings; 16 alpha probes and 64 rendered backing samples confirm the backdrop remains visible at inspected exterior locations. Retained originals instead of replacing approved designs to correct hidden RGB that is not rendered. A built-in velvet cutout comparison was not selected; exact prompt and disposition remain recorded. Developer approved those four designs after seeing the composites; approval is scoped to hashed source files, with phone readability still pending. Remaining antialiasing/phone edge quality is not inferred from corner or sparse-probe checks.

## Suggestions follow saved readiness rather than always asking for more forage

Home previously sent every small wish to Forage, including an already prepared offering. Prefer an eligible prepared offering, then an eligible pantry-ready recipe using the existing domain can_craft query, then the first eligible missing-ingredient recipe. Stable catalogue order breaks ties; already found and locked visitors are excluded. Forage's reminder uses the same suggestion. Navigation re-reads state and opens/focuses the matching brew/altar action without crafting, consuming or summoning. Derived suggestions require no save fields or new system and survive restoration. Focus callbacks retain generation cancellation, and only a real craft triggers preparation effects. This addresses returning-player clarity independently of the unresolved pacing target. Developer chose to play the alpha before deciding pacing; no economic tuning follows from that answer.

## True silhouettes and provisional creative policy

Native profile captures exposed facial detail in the former dimmed unknown portraits. Added a shared flat-color alpha mask to preserve outlines while keeping undiscovered identities mysterious. Found artwork remains unfiltered; no source art, catalogue, state, economy or save change is needed. Used the [Godot 4.5 CanvasItem COLOR contract](https://docs.godotengine.org/en/4.5/tutorials/shaders/shader_reference/canvas_item_shader.html): incoming fragment alpha already includes texture coverage and inherited modulation, so it must not be multiplied by the texture alpha again. Native rendered-pixel checks detect the original dimmed presentation and pass the new shader. Android GPU behavior remains unverified.

Developer clarified that all previous artwork/music/SFX/direction approvals are provisional for development/integration, not final release approval; ordinary creative choices need no individual signoff. Preserve exact historic responses, label their scope accurately, keep replaceable sources/generators and document asset pivots/attachment/rendering conventions. Eight-familiar and four-decoration provisional records now include source hashes; manifest generation checks unchanged bytes rather than inheriting their interpretation across replacements. Final acceptance remains a whole-game/device review, not dozens of routine per-asset permission gates.

## December 8 — additive ambience and physical Back routing

Keep schema 1 for the single optional ambience field: missing means silent for existing progress, while malformed present values remain invalid. Do not rewrite on load; preserve the original backup on the next meaningful write. Fresh games use 25%. Centralize the source path and keep original deterministic synthesis parameters. Physical testing found SceneTree quit_on_go_back bypassed the existing handler; explicitly disable it and retain the app's overlay/Home/exit-confirm policy. Disable Godot editor shutdown_adb_on_exit so normal builds preserve the authorized wireless connection. These routine decisions stay within the established aesthetic and device boundaries.

## December 8 — scroll propagation and gesture slop

Physical0.1.11 testing exposed blocked content/button swipes. Use inherited Godot scroll handling rather than a custom gesture engine: pass eligible child events to the parent scroller, retain modal blocking and slider handling, and set12 logical pixels of drag slop. Controlled STOP and zero-deadzone variants fail25 and11 regression checks respectively. No economy/pacing/artwork changes were made to make the QA route pass. Preserve the existing eight-familiar phone save during the0.1.12 update and retain both earlier APK fixtures.

## December 8 — permanent signing preparation

The developer answered “A new keystore is needed.” Created a new private RSA-3072 PKCS12 identity, random password protected by current-user Windows DPAPI and a restricted local ACL, outside the repository. Preserve its public fingerprint in RELEASE_SIGNING.md and never auto-regenerate. Keytool uses password environment names; Godot receives documented process-local release overrides; captured output is redacted and caller environment restored. A portable copy uses a separately chosen recovery password and still requires human separate-storage/recovery verification. The inspected permanent candidate is not installed over the existing different-signer debug app, and no data is erased.

## 2026-12-08 — Creative sanctuary direction and protected foundation

Context: full personal art v2/v3 and Bible v4 expand the player's creative interests beyond authored rabbit collection. Decision: preserve the original engine, merge loop, eight familiar identities and save progress; make the connected Keeper's Atelier the next proposed flagship. Tag baseline/original-alpha-0.1.12 protects the implemented original alpha and closed physical cycle, not final Christmas acceptance. Consequence: old blanket deferral of a creator is superseded by this strategic direction, but major implementation/content scaling awaits the explicitly requested roadmap review. Canonical supplied sources remain complete archives; reconciliation distinguishes their aspirational counts from chosen scope.

## 2026-12-08 — Hybrid characters and durable independent creations

Decision: keep authored raster sprites alongside a new layered renderer with stable base/part definitions, per-base anchors and separate custom instance IDs. Do not retrofit every baked accessory or merge custom designs into discovery/reward counts. Preview/Cancel/Undo are draft operations; duplication deep-copies; earned parts are permanent reusable unlocks. Alternative: replace all familiar art or save flattened pictures. Rationale: preserve validated content, editable choices and small replaceable assets. Consequence: a two-base compatible art pilot and independence tests must pass before scaling; exact anchors come from real assets, not invented specifications. See ATELIER_CONTRACTS.md.

Current actions mutate RAM before save. New multi-field commands will instead validate/persist a candidate before installing it. Explicit version migration must retain validated source bytes before first target write because the old backup condition only recognizes current-version data. Keep original burrow placements as one canonical legacy map behind a room adapter; avoid dual writes. These are proposed improvements, not implemented fixes. See SAVE_MIGRATION_PLAN.md.

## 2026-12-08 — Christmas scope follows a complete creative slice

Decision: propose two real rabbit bases, six starter colors, solid/split coats, four starter accessories plus one earned part, independent named creations, display and one small cat behavior before more breadth. Conditional additions are a modular studio, one meaningful acquisition path and a limited wardrobe/decor set; keep existing eight familiars with at most two additions if higher-value gates pass. Rationale: character making has stronger evidence of personal value than a large authored roster; counts and repetitive costs cannot prove several hours of play. Consequence: human creative review precedes scaling, optional content yields to December 20 freeze/QA, and unmet core gates require an explicit scope decision rather than silently substituting the old alpha. This remains a recommendation for review, not a guarantee of capacity.

## 2026-12-08 — Art-method suitability and private sources

v3 confirms authorship of referenced artwork; it does not authorize copying, tracing, uploading, training on or incorporating it. The reported dislike of AI art remains a suitability concern despite provisional integration approvals for existing generated candidates. Decision: preserve current assets/provenance, propose a small coherent human/licensed/original procedural production pilot, disclose AI assistance honestly, and review method as well as appearance before a batch. No claim that AI-assisted SVG is human-made. Generalized supplied briefs are tracked in the public repository; private photographs, identifying material and account research are not introduced. Existing dark gothic Home remains the calm default with optional broader palettes, not a compulsory monochrome theme.

## 2026-12-08 — Cockatiel priority and individual release gate

Decision: treat the cheerful ordinary-grey cockatiel candidate as high personal priority, with the v4 section 7 markings/anatomy and neutral optional invitation. Its actual art, movement and introduction require individual developer approval before gift inclusion. No assumed name/private story, memorial/ghost framing, forced reveal, predatory chase or copied voice. Approval unavailable means disabled/absent bird content, not a blocked whole gift. Routine non-sensitive creative decisions remain autonomous within the reviewed direction. See EXPANSION_ACCEPTANCE.md for the release guard and opt-in cases.


## 2026-12-08 — Isolated permanent-key release-engine verification

Context: the protected main installation uses a different debug signer, and non-debuggable private saves cannot be read by the existing debug-sandbox helper. Decision: stage unchanged production code under a separately named QA package and add a read-only committed-file hash reporter only in that temporary project. Reuse the permanent key, original real controls and existing app-only device guards; never clear/uninstall main progress. Rationale: prove release-engine first-loop and a same-key update chain without adding a shipping export/debug surface or rotating signers. Consequences: diagnostic polling affects this fixture, and its passing hashes do not prove final shipping-package transition/performance or expanded migration. Actual APK audits verify QA resources/feature absent from normal output. Exact package/activity foreground boundaries are essential because main and QA share a prefix. See ANDROID_RELEASE_QA.md.

BuildQA separates fresh import from export after a host access violation during initial code-14 font import; the subsequent path passes, but underlying host cause remains open. A lifecycle byte-equality assumption was too strong across a normal save rewrite; semantic equality is the appropriate state oracle there, while the actual APK update retains both hashes. Preserve these distinctions and failed evidence. Standard run_checks now includes host-only safety tests; Windows PowerShell 5 handles normal unittest stderr using exit status rather than treating it as game failure.


## 2026-12-08 — Approved Atelier era and cross-agent continuity

The developer reviewed the protected baseline, 0.1.13 results and seven expanded plans, approving their general architecture and sequence. Proceed with the complete connected Atelier slice after agent-independent infrastructure. Content counts are conservative initial targets, not hard ceilings; validated creative value/quality/save compatibility/schedule govern autonomous growth. The cockatiel actual art/animations/introduction and final release acceptance remain separate approvals.

Codex and Claude Code will alternate on the same project. CLAUDE.md, CURRENT_GOAL.md and AGENT_HANDOFF.md provide conversation-independent resumption. A per-computer OS file lock plus scoped command capability prevents simultaneous automated ADB/build work; stale metadata/PIDs are not authority. Keep one writer/device controller and release only after a validated pushed checkpoint. Recommend reviewed baseline/preparation/handoff consolidation into main when authorized, then the complete validated/creatively reviewed slice; do not merge unfinished schema/editor work or resume from stale main.


## 2026-12-09 — Painted Atelier package approved as the integration candidate

The developer accepted all eight recommendations of ATELIER_INTEGRATION_AUDIT.md:
1. B3j's faces, hair and makeup are the integration candidate. Final art approval follows a phone review.
2. Superseded duplicates stay on the art branch, out of the package.
3. Of the 12 shipped pieces without a painting, five are painted (`celestial_drape`, `mosswild_collar`, `back_prism`, `ears_elf`, `mouth_fangs`) and seven retired (`front_swept`, `front_short`, `fringe_wisps`, `fringe_curl`, `star_marks`, `crescent_piercing` draw nothing; `nose_angular` draws `nose_soft`).
4. A playtest may use the old versions of unpainted pieces. The live switch may not.
5. Larger is the default proportion; Balanced and Current stay selectable.
6. All four face shapes stay, to be judged on the phone.
7. The sanctuary painting becomes `back_sanctuary`; `back_moss` is repainted as Woodland dusk (a sixth piece to paint).
8. The limit stays 40 MiB of layers for one Keeper, counting the imported picture size rather than the source size.

Retired pieces keep their IDs in the catalogue, hidden from the menus, so every save still loads. Consequence: no save version bump; KEEPER_ID_MIGRATION_PLAN.md is superseded. The live catalogue is unchanged until the switch is approved separately.

## 2026-12-24 — The painted Atelier goes live in 1.0.0

Shown the first-look chooser in the review gallery, Eren said the vector Keeper "is not the art style for the atelier" and chose, at 19:23, to switch the gift to the painted Atelier with no cutoff ("Switch, no cutoff"). Eren waived Codex's re-review of the painted screens and accepts them personally ("I'll accept them myself").

- `content/keeper_portraits.json` is the painted catalogue (B3j and Eren's six paintings of Dec 21), the same as its working copy `keeper_portraits_painted.json`. Every live ID is kept; the seven retired pieces load and draw nothing (2026-12-09 above).
- Every export carries `assets/keepers/pilot-v3/` and leaves out the retired vector art (`pilot-v1`) and the working copy.
- `tools/keeper_candidate_check.gd`, judged as for a live switch (against the vector catalogue, no `--also-ships`, two saves): 11 of 11, READY.
- Tests that proved editor and pilot rules on the vector catalogue now read it from `tests/fixtures/keeper_portraits_vector.json`; `painted_atelier_test` presses every painted piece and asserts that the game opens with it.
- efd81fe (vector Keeper) stays the fallback, pinned as `release/1.0.0-vector`.
- Eren, later the same evening: **higher-resolution derivatives are deferred until after release** (no established defect needs them; the 512 px cap stands); and **the visual changes to existing Keepers are accepted for this release**, recorded as an appearance migration limitation, not as perfect backward compatibility (KNOWN_ISSUES.md). Saves stay functional; the gift starts with the painted catalogue.
