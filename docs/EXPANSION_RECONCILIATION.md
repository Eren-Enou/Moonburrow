# Moonburrow: expanded design reconciliation

**Superseding amendment:** the developer now requires humanoid shoulder-up Keeper Creation as the primary creative system. See ATELIER_CREATIVE_AMENDMENT.md and HUMANOID_ATELIER_PLAN.md for the current assessment/sequence. Animal creator/source and authored progression are preserved as complementary/reusable work; old rabbit-first and deferred-human scope below is historical. Source 0.2.1/QA18 is safely checkpointed at 0fedc62, with scoped actual native evidence. No humanoid implementation or art approval is implied by that checkpoint.

December 8, 2026. **General architecture/sequence approved December 8; expansion not implemented yet.** The developer reviewed all seven plans and authorized the connected Atelier cycle, with cross-agent handoff/exclusive ownership first. Counts are initial targets, not ceilings; validated creative value and quality/schedule govern growth. No Atelier architecture rewrite or bulk content production has begun.

Recommendation: protect the tested game, make the Keeper's Atelier the next complete playable slice, connect it to one earned reusable part and sanctuary display, then prove one small resident behavior. Scale rooms, regions and content only after that slice works on the Moto G and is worth using by hand. The core reward should be greater creative possibility, with merging supplying useful materials.

Subsequent original-system maintenance is now alpha 0.1.13 (unlock guidance and guarded update retention). See BUILD_VERIFICATION.md/TESTING.md for current evidence; this report’s protected baseline and performance figures remain the original 0.1.12 checkpoint. The expanded roadmap is now approved; CURRENT_GOAL.md and AGENT_HANDOFF.md track implementation and ownership.

## 1. Current validated state

The original implemented feature baseline is tagged **baseline/original-alpha-0.1.12**, commit 8dcbdb5. It records a playable alpha, not completed final release acceptance. Production game code in the preserved APK is 3b0466c; later baseline commits add QA evidence, fixtures and signing tooling. [Baseline record](ORIGINAL_ALPHA_BASELINE.md), [artifact identities](original_alpha_baseline.json), [build verification](BUILD_VERIFICATION.md).

| Area | Authoritative current result | Limit |
|---|---|---|
| Engine/platform | Godot 4.5.2 typed GDScript, native 2D/Control, Compatibility renderer; portrait, offline | No engine or template rewrite needed |
| Core play | Persistent 5×6 board, three selected-family trails, 12 ingredients/four tiers, pantry/harvest, eight deterministic offerings/familiars | Action reachability is not enjoyable-duration evidence |
| Collection/decor | Eight familiars, eight recipes, five milestones, 18 owned decorations, seven placed slots demonstrated through actual phone input | No layered creator, wearable inventory, extra room or regional exploration system exists |
| Presentation | Painted candidate art, real mystery silhouettes, eight found profiles, optional provisional letter, original waltz/ambience and six cues | All creative approvals remain provisional; no recipient playtest is claimed |
| Input/lifecycle | Actual intro/guide/first loop, Back/Home/force-stop, per-profile NEW acknowledgement, two non-destructive debug upgrades | Broader rapid/multitouch, external interruption, physical cutout and radio-off cases remain open |
| Device | Moto G 5G (2022), 4 GB nominal RAM, Android 13/API 33, 720×1600/280 dpi, Mali-G57 MC2 | This is one physical device, not an Android compatibility matrix |
| Performance | Animated full room:600.922 s, 21 samples, one PID, unchanged save; PSS 223521–233947 KiB; recent frame windows 84.508–89.279/s | Short sampled ring windows, not continuous tracing, input latency, thermal/battery acceptance or a leak guarantee |
| Persistence | Validated temp/backup/rename, corrupt/future protection, schema 1 and stable IDs; complete physical-v1 fixture has 11 passing oracle checks | No general version migration implementation; current unknown IDs protect the save rather than disappearing |
| Signing | Permanent RSA 3072 identity created privately; non-debuggable signed candidate inspected | Portable recovery backup and permanent-signature device/update acceptance pending; installed debug signer differs |

Two physical defects were resolved before this checkpoint: Android Back bypassed application navigation, and card/button input blocked touch scrolling. The latter now passes 193 injected-touch checks, actual phone swipes and normal taps; controlled former policies fail. All 18 decorations and all eight found profiles were exercised on the phone. The original test cycle is closed, its complete state is preserved, and the own app was stopped without changing unrelated phone data.

The current catalogue needs 114 domain actions/163 core taps for the roster; navigation/reading/decor add work. Its earlier 6–15-minute estimate was not human timing. It does **not** establish several hours of meaningful play. The new 3–6-hour aspiration remains an evaluation goal; adding permutations or multiplying recipe costs would not prove it.

### Sources and precedence

Read in full: supplied art-direction v2/v3 and all 414 lines of v4; canonical copies and source hashes are indexed in [PERSONAL_ART_DIRECTION.md](PERSONAL_ART_DIRECTION.md). No standalone v1 file was found. Existing game design, architecture, balancing, asset/audio conventions, AGENTS, development history and actual QA results were read against source/state, not assumed from the bible's historical snapshot. No private photos, artwork or account/wishlist pages were imported or independently researched.

v4 governs direction. The preparation request required roadmap review; the developer has now completed that review and authorized the connected Atelier cycle after cross-agent infrastructure. Existing tested IDs/saves are protected. The bird's concept authorization is distinct from individual approval to enable it in the gift. Content counts are initial targets rather than ceilings; additional meaningful content follows validated systems, quality, compatibility and schedule constraints.

## 2. Fit with the existing game

| System | Reuse directly | Incremental change/new infrastructure |
|---|---|---|
| Forage/merge/pantry | Keep deterministic rules, unlimited family choice, recovery by Store/Harvest and all saved IDs | New material recipes only when they support a clear creative project; no second merge engine |
| Familiar collection | Keep eight identities, offerings, lore, rewards and discovery prerequisites | Optional aliases/compatible overlays later; custom designs/residents never count as discoveries |
| Craft/economy | Reuse ingredient requirements, ownership checks and one-time reward concepts | Add permanent cosmetic unlocks and an atomic persist-before-commit path; duplicate unlock cannot charge twice |
| Next-step guidance | Keep saved-readiness logic and focused craft navigation | One optional pinned creative project should take priority by player choice; retain useful familiar hints |
| Creator | No existing layered creator can simply be enabled | New base/part/appearance definitions, compatibility, draft editor, independent instance library and renderer |
| Authored art | Keep original PNG characters and replaceable catalogue references | Hats/bows are baked in. Do not pretend these are detachable layers; overlay only explicitly compatible parts |
| Sanctuary | Keep seven stable slots, room coordinate system, ownership and working remove/replace | Extract room composition locally; add display references and later room-specific state/skins behind an adapter |
| Residents | Reuse passive feedback, pause/resume and data-driven positions | Bounded state/anchor controller and species-specific poses; no needs simulation or care debt |
| Grimoire | Keep profiles, hints, silhouettes and NEW acknowledgements | Add a separate creations/sketchbook library; avoid mixing authored completion with user-created counts |
| Content | Keep JSON IDs and validators | Add small dedicated Atelier/room/resident registries; indexed lookups as counts grow, not a new universal framework |
| Saves | Keep safe write/backup/future-version protection and actual v1 oracles | Explicit v1→v2 migration and validation for instances/unlocks/display references; preserve original bytes |
| Audio/tooling | Keep three separate levels, original score/ambience, guarded dynamic ADB pipeline | Optional resident sound toggle/budget, new equip cue only if useful, new fixtures and repeated-preview measurements |

Existing .friendship/.variants content fields are empty placeholders, not implemented companionship or wardrobe systems. The letter is configured outside player state; there is no current persistent letter-read flag to claim migrated. Catalogue lookup is a small linear search today; it is adequate for eight familiars but can gain indexes inside the new registries without rewriting existing rules.

## 3. Recommended architecture and contracts

Detailed proposals: [Atelier contracts](ATELIER_CONTRACTS.md), [migration plan](SAVE_MIGRATION_PLAN.md), [current/proposed architecture](ARCHITECTURE.md).

### Separate ownership, identity and appearance

Keep authored familiar IDs immutable. A custom creation has a fresh instance ID, an optional player name and an appearance recipe; duplicating it does not unlock a familiar, pay Dust or duplicate inventory. Residents have separate content/ownership/preferences. Keep each domain's validation explicit rather than relying on a single ambiguous creature count.

First slice: two compatible silhouettes(upright/lop), at least six starter colors, solid/split coats, several eyes and four free interchangeable accessories across head/eye/neck slots. Earn one additional reusable part through the current game. These are real distinct shapes/choices, not two recolors presented as two bases. All available experimentation, recoloring and equip/unequip remain free.

Preview is a draft. Save commits a whole valid design; Cancel preserves the last saved design; Duplicate deep-copies appearance under a new ID; confirmed Delete clears only references to that design. Undo/reset operate inside the editor. A bounded private draft file can recover interrupted editing without granting unlocks or overwriting the committed library. A displayed design is linked to its instance and updates only after Save.

### Keep rendering hybrid

Introduce a small composition interface accepting either a legacy authored sprite or a layered appearance. Retain the original art/room mathematics. New bases define their own pivots and named anchors, compatible part variants, color channels and draw order. Share immutable textures; keep per-character color/material state separate so editing A cannot recolor B. Generate thumbnails on change, never every frame or into the main save.

Extract the room block and new Atelier/library views from app.gd as needed. Keep the existing navigation/lifecycle owner and domain modules. Do not introduce ECS, a physics furniture engine, global event-bus framework, cloud backend or runtime generation service. First slice should be reviewable as a few new focused modules and narrow adapters.

### Preserve room semantics deliberately

Start with the existing slot/select/place model, preview and Cancel. First custom display uses an explicit player-selected guest anchor, with the previous authored guest recoverable; collection ownership is untouched. Default migrated rooms look exactly as before. Do not automatically hide collected rabbits to make room.

For additional rooms, recommend permanent decor ownership reusable across rooms, with one copy of a given treasure per room. This extends the current one-room rule without requiring repurchase for a second room; make the policy explicit in UI and tests. Preserve original-room placements as their single existing canonical map behind the room adapter; avoid two writable copies of the same layout. Independent wallpaper/floor changes require a new separated room shell—current painted scenery cannot be decomposed by changing a filename.

### Make new transactions durable

Current successful domain actions mutate memory before app.gd calls store.save; a failed write warns but does not roll back that RAM mutation. Keep the working baseline, but do not inherit this limitation for combined cosmetic acquisition/deletion/display operations. For new commands, stage a copied state, validate, persist safely, then install the committed value and show feedback. Failed validation/write leaves resource counts, unlocks and designs unchanged. Reuse existing acquisition algorithms on the candidate where practical.

## 4. Proposed implementation sequence

| Phase / proposed date | Deliverable | Exit gate |
|---|---|---|
| A / Dec 8–9 | Baseline preserved; sources reconciled; contracts/roadmap reviewed | This report reviewed; no unresolved known critical defect in exercised original flows; release limitations explicit |
| B / Dec 9–10 | Tiny art pilot, two bases/compatible parts, preview and migration foundation | Two readable distinct rabbits, masks/anchors validated, original complete v1 fixture preserved |
| C / Dec 10–12 | Library create/name/edit/duplicate/delete, earned reusable part, sanctuary display, one cat behavior | Complete acquire→create→display loop on desktop and phone; two independent designs survive update/restart |
| Review / by Dec 12 | Developer creative-session trial | Can make two wanted characters without optimizing rewards; discover next goal; identify friction; adjust before scaling |
| D / Dec 13–16, conditional | Selected wardrobe/decor, modular studio room, one meaningful acquisition path; bird preview/review | Each addition has purpose and phone evidence; no unconditional count quota |
| E / Dec 17–19 | Complete chosen content, economy/UX/migration, stable candidate | All chosen routes reachable; no placeholder promises or unreviewed sensitive content |
| Freeze / Dec 20 | Feature freeze | Only fixes/polish; cut optional breadth before cutting QA |
| QA / Dec 21–23 | Human play, physical regression, offline/signed update/recovery | Final acceptance matrix, actual findings and release checklist |
| Release / Dec 24–25 | Backup verified, final signed APK/archive/instructions; gift | Stable permanent identity, actual artifact/device evidence, final human/creative approval |

The dates are planning gates, not capacity guarantees. If the creative slice is still unusable, escalate scope/delivery choices rather than declare the old alpha satisfies the new goal. Protect the tagged fallback while fixing the slice. The requested roadmap review is complete. Proceed with incremental implementation after handoff infrastructure; preserve the original working fallback.

## 5. Realistic Christmas scope

The strongest personal value is a useful creator and inhabited room, supported by a small coherent acquisition loop. Treat the bible's 12–20 rabbits/30–50 decorations/2–3 regions as conditional envelopes; they are not a prerequisite to a worthwhile gift or proof of hours.

| Category | Protected/core target | Conditional content after slice review |
|---|---|---|
| Authored familiars | Existing 8, unchanged identities/progress | Up to 2 genuinely distinct additions, e.g. Thimble/Fable; more only if all higher-value gates already pass |
| Custom rabbit creator | Two real silhouettes, six starter colors, solid/split, several eyes, four starter accessories, one earned reusable part | Patchwork pattern;8–12 curated palettes; about 12–16 total wearable choices |
| Saved creations | At least two independent named/editable/duplicable designs, gallery and safe deletion | Bounded larger library, outfits and notes; no resource cost to experiment |
| Rooms | Existing sanctuary plus custom-display integration, safe preview/remove/replace | One modular Atelier studio, independent wallpaper/floor, simple presets;2 rooms total |
| Residents | One small curious-cat behavior pilot | Cockatiel is a high-priority separately reviewed candidate; include only after individual approval. Dog can wait |
| Acquisition | Existing trails/recipes plus one part recipe and optional pinned goal | One distinct Mosswild/material/sketch activity with an alternative crafting route; not a recolored forage board |
| Decor | Existing 18 usable items |8–12 useful additions across Artisan and one bright/natural theme; about 26–30 total |
| Audio | Existing original waltz/ambience/cues, independent levels and polished mix | One additional coherent room theme if it improves play; no five-track quota |
| Creative library | Existing Grimoire plus separate saved-design gallery | A few original scrapbook/sticker/behavior entries if they add character |

The first complete slice should contain all core functionality above even with few parts. Do not substitute a recoloring-only toy or menu mockup for independent saved characters. Conversely, do not spend the schedule on many rabbits before the artist can make her own.

Several hours of meaningful play is currently the largest design uncertainty. New cosmetics alone could still be exhausted quickly. Use player-chosen projects, distinctive discoveries, animal responses and room/design making; test for interest and repetition. Do not turn a short resource route into hours by price inflation, timers or forced requests. Conduct an early 15–20-minute creative trial, then longer voluntary developer/proxy sessions; record actual time choosing/creating versus repeating. The intended player's enjoyment stays unknown until she chooses to play; do not spoil the gift by requiring her pre-release participation.

## 6. Production strategy and personal content

[Asset production plan](ASSET_PRODUCTION_PLAN.md) defines the pilot, provenance, bounds and growth gate. The current painterly raster art is not a layered source library. Preserve it; prove a compatible modular art language before commissioning/generating dozens of pieces. Consider original human-made or licensed work first where feasible. An original SVG/procedural pilot can be useful, but AI-assisted code/art must be disclosed and not labeled human-made. The reported dislike of AI art is unresolved by the earlier provisional approvals.

Keep dark celestial Home as the calm default, with optional natural/plush/pastel/teal/pumpkin/neon/theatrical themes sharing outlines, lighting and UI grammar. No literal personal-photo or artwork reproduction. Do not mistake reference brands or Fortnite play for permission or evidence supporting copied characters, combat, monetization or multiplayer.

The cockatiel is a distinct personal approval gate, not routine asset approval. Follow v4 §7: ordinary medium-grey body/darker wings, pale-yellow face/swept crest, prominent orange cheeks, white wing panels, long grey tail, dark eyes and small grey beak/muted feet. Preserve compact cockatiel anatomy; no halo, spectral transparency or memorial framing. Neutral optional Sunlit Perch invitation, decline/hide/revisit without loss; social head tilt/crest/hop/soft original chirp, no predator-like chase. Preview art, motion and wording for the developer. Keep release inclusion disabled/absent unless individually approved; lack of approval must not block the rest of the gift. No real name or private backstory is assumed.

## 7. Major risks, dependencies and acceptance

| Risk | Why it matters | Proposed control/dependency |
|---|---|---|
| Creator asset fit | Two silhouettes/accessories must look intentional at phone size | Small complete pilot, per-base variants/anchors, real-side-by-side review before scaling |
| Art-method suitability | Current generated candidates may conflict with reported preference | Honest provenance, review asset approach, prefer suitable human/licensed/original procedural routes; no disguised authorship |
| Save loss/aliasing | New instances, displays, unlocks and old progress interact | Explicit migration/original-byte backup; candidate transactions; independence/deletion tests; actual non-destructive update |
| Short/busywork progression | Existing roster is compressed; counts do not establish enjoyment | Early human creative trials, meaningful projects/activity choice, no artificial grind |
| Deadline breadth | Many rooms/residents/regions multiply art, controls and QA | Atelier-first gates, limited conditional envelope, freeze and explicit scope escalation |
| Android memory/input | Layer stacks, thumbnails, keyboard, gestures and animation add work | Shared textures, bounded visible parts/actors/cache, current touch conventions, repeated-preview/full-room measurement |
| Bird inclusion | Sensitive personal content requires explicit individual approval | Neutral opt-in preview and release-disable guard; no private circumstances in content/logs |
| Signing/recovery | Permanent signer differs from on-phone debug signer | Private key exists; portable backup/recovery and a non-destructive release-QA/approved transition plan still required |
| Human evidence | Automation proves behavior, not delight/audio/haptics | Developer review route and recorded findings; final whole-game creative approval |

The repository is currently public, as checked through GitHub CLI. Only generalized design briefs and sanitized QA summaries are tracked; no personal reference images/accounts or signing material are added. Visibility was not changed.

Detailed future cases/status are in [EXPANSION_ACCEPTANCE.md](EXPANSION_ACCEPTANCE.md). None of its Atelier/room/resident tests are represented as already run. Preserve offline operation, stable package IDs and compatible signing for each update chain. A different-signer debug→permanent installation is not an ordinary update; do not wipe the existing test game to claim success.

## 8. Post-Christmas and next cycle

Defer humanoid creators, additional custom species, unrestricted freehand/stencil editors, user-art import, free-placement/physics furnishing, large aquarium ecosystems, festival mini-games, many regions, extensive soundtracks and large rabbit/resident counts. Room presets/outfits can move to this list if the core slice needs the time. No future expansion should introduce upkeep punishment, random paid rewards, online dependence or copied media.

The substantial proposed next cycle is in [NEXT_DEVELOPMENT_GOAL.md](NEXT_DEVELOPMENT_GOAL.md): a complete two-silhouette Atelier, durable separate creations, earned reusable cosmetic, sanctuary display, one bounded companion behavior, explicit migration, device evidence and a human review build. It is now approved for execution, following the cross-agent infrastructure requirement. Bird release approval remains separate even after roadmap approval.
