# Current game design

## Vision

Keeper of a floating sanctuary in the Astral Wilds. Collect expressive familiars, restore a welcoming burrow and decorate at your own pace. Offline, no ads, purchases, energy, neglect penalties, expiring content or pressure to return. Original intellectual property. Portrait Android, 30-second to several-minute sessions. The original specification remains the release contract; this document describes implementation reality.

## Implemented alpha

Forage → merge → store in pantry → craft offering → attract familiar → buy/arrange decor. The 30 board positions store stable ingredient IDs. Three selectable trails yield one basic ingredient per action. Matching IDs merge using the content `next` reference; terminal ingredients do not merge. Moving never swaps occupied unmatched cells. Tap a selected cell again to deselect. Any tile can be stored or harvested, so full boards are recoverable without destroying resources. No drag-and-drop yet.

Store transfers one tile intact into the ingredient inventory. Harvest consumes one tile for 1/2/4/8 Moon Dust by tier. Crafting consumes only pantry ingredients, atomically and immediately. Invalid/locked recipes consume nothing. Offerings stay in inventory until used. Every offering guarantees its associated familiar once collection prerequisites are met; known familiars cannot be summoned twice. No gambling or duplicate rewards.

Eight rabbits: Button, Morel, Hex, Wisp, Selene, Cinder, Velvet and Nyx. Species is a content field, not a domain restriction. Six named initial offerings plus Ember Truffle and Rose Curio. Nyx requires seven friends, making the eighth discovery a clear collection goal. All progression dependencies and rewards live in the catalogue.

Eighteen decorations in six collections; compatible slots on wall, shelf, lighting nook, garden corner, rug area, cushion corner and keepsake floor. Ownership is permanent. Placement replaces a slot's previous selection without discarding it; a treasure cannot appear in multiple slots simultaneously. Purchase prices 15/35/75, with special 150-price assets supported as future content. No active restoration purchase mechanic: the five sanctuary stages currently follow familiar collection counts 0/1/3/5/8 and award 0/10/25/50/100 Dust.

Grimoire has profiles, silhouettes, hints, favorites, affinity, rarity, lore and new-entry flags. Familiar taps give dialogue, original sound cues and a brief bounce, disabled by reduced motion. Intro and field guide teach Button's loop; contextual hints advance from actual actions and persist. Settings control music/SFX, motion and optional haptics. Local version-1 saves include everything, with a validated temporary write and previous-save backup.

## Provisional assumptions

Chosen trails replace random family spawns to reduce frustration. This makes the merge puzzle highly solvable; measured human engagement remains unknown. Pantry storage removes board pressure deliberately. Do not add timers or energy to compensate. Investigate clearer goals or batch actions only after observing repetitive play. See BALANCING.md.

Generated painted art is candidate artwork until approved and checked in game. Prototype vectors must not ship under a final-art claim. The provisional letter is optional and contains no invented recipient details. Secret personalized familiar is disabled configuration, not an implemented collectible.

Alpha 0.1.1 integrates all twelve painted ingredient candidates, replacing their active SVG references without changing saved ingredient IDs. Each tier has a distinct silhouette plus a visible numeric badge. Tile padding is tuned for these sprites while preserving touch dimensions and full-board visibility at the tested portrait sizes.

Alpha 0.1.2 adds all eight painted offering candidates and clearer cauldron presentation. Available recipes precede sealed pages in content order. Recipe cards show larger offering art and pantry ingredient icons/quantities. A prepared count and highlighted altar action precede requirements; after brewing, the card is brought into view (or its prepared group on a shorter viewport). Additional valid brewing is still allowed, and known familiars still cannot consume offerings for duplicate discovery. Portrait aspect behavior now expands to use tall/wide windows, with full rendered pixel dimensions verified instead of assuming a filename describes the actual capture size.

## Release work still required

Complete cohesive artwork for ingredients, offerings, decorations and all familiar/background assets; audio and environmental polish; real new-player testing and tuning; save lifecycle/device performance checks; release signing and installation/update verification. See roadmap and checklist for exact evidence. No P0 requirement is waived.

## Deferred scope

Friendship, secret familiar, variants, extra species/regions/rooms, freeform placement, gardens and exploration remain deferred until essential release requirements are verified. No plans for retention pressure or monetization.

Alpha 0.1.3 decoration presentation: all 18 existing treasures have distinct painted candidates and short flavor descriptions. Buy/place/remove retains card focus; placed cards link to Home. Optional positive rectangular slot sizes override the legacy 100×100 times scale box. Rug scale and foreground keepsake position/order are presentation-only changes; saved placement IDs and economic rules are unchanged. All art is pending final approval.

Alpha 0.1.4 supporting presentation: three painted environment candidates are active (Home, Forage and discovery), with separate original wordmark/island opening art. Intro and guide actions stay pinned; discovery uses the stage without moving text onto the artwork. Forage text uses native dark backing panels. The engine boot wordmark has no forced minimum display timer. All artwork remains pending final approval.

Alpha 0.1.5 feedback: gentle native merge/craft/placement bursts, one-time placed-treasure highlight on Home, actual Dust totals floating at the harvested tile or discovery dais, 0.12s destination fades and target-bound familiar/discovery animations. No action is delayed, no effect changes state/rewards, reduced motion bypasses motion and all effects ignore touch. Six distinct original cues include soft placement and familiar greeting variants. Initial zero-reward milestone notification is omitted, while IDs/rewards remain unchanged. Human tactile/audio review and phone profiling are still required.

## Mystery views and creative iteration

Undiscovered familiars appear as uniform outline silhouettes in the Grimoire and hint pages, without revealing facial/fur colors or their names/lore. Found pages show the original artwork, identity/personality and favorite offering. Reading a new page acknowledges only that familiar's NEW marker and saves immediately. All art/audio/direction approvals are provisional for development and integration; routine creative iteration is autonomous within the established aesthetic. Final release judgment follows cohesive gameplay and physical Android evaluation. Music, ambience and SFX have independent saved controls. Fresh ambience defaults to 25%; existing saves start the added channel silent. Android Back closes a profile, returns to Home or requests exit confirmation.

Touch scrolling now works when a gesture starts on a card, action button, familiar portrait or settings toggle. A12-logical-pixel deadzone preserves ordinary small-movement taps; sliders own their input. Board merging remains tap-to-select/tap-to-merge. Full initial collection/decor reachability is now also demonstrated through physical input; it is still not a human pacing or enjoyment verdict.
