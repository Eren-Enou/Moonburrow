# Content guide

`content/catalog.json` is the authoritative catalogue. Edit it directly; stable IDs are persisted in saves. Never reuse an ID for unrelated content. Display names, descriptions and artwork paths may change safely. Run catalogue, progression and save tests after changes. No engine addons or JSON generation script is required.

## Ingredient family and tier

Example new tier-I ingredient: `{"id":"floral_1","name":"Nightbud","family":"floral","tier":1,"next":"floral_2","harvest":1,"color":"#AC829E","symbol":"BUD","art":"res://assets/ingredients/floral_1.png"}`.

Add `floral_2` with tier 2, its own name, harvest and artwork. Set `next` to the next ID; use an empty string for a terminal tier. The domain follows `next`, not a hardcoded tier ceiling. Every link must stay within a family and increase the tier by one. A new tier does not need merge logic changes. Tier-I family entries populate the trail selector; more than three trails will require a horizontal-scrolling presentation pass before release. Preserve old ingredient definitions when adding tiers so old boards remain valid.

## Recipe and offering

One recipe ID currently also identifies its offering inventory item. Example: `{"id":"nightbud_charm","name":"Nightbud Charm","category":"Charm","description":"A promise that blooms in darkness.","requirements":{"floral_2":1,"mineral_1":2},"unlock":2,"art":"res://assets/offerings/nightbud_charm.png"}`. `unlock` is discovered-familiar count. Requirements refer to **pantry** items and positive whole quantities. Board tiles are never silently consumed. Crafting checks the entire recipe before deducting anything.

## Familiar and species

Copy an existing complete familiar entry. Supply a unique `id`, display `name`, arbitrary `species` (for example `fox`), affinity, rarity, personality, description, offering recipe ID, collection-count unlock, one-time Dust reward, dialogue string array, `art`, `portrait`, animation parameters, `friendship` object and `variants` list. `sanctuary_position: [x,y]` and `sanctuary_scale` configure placement in the 540×600 room reference. Pick readable silhouettes and non-overlapping locations. Domain logic does not branch on rabbit/species. Progress UI uses catalogue collection size.

Example discovery fields: `"offering":"nightbud_charm", "unlock":2, "reward":25`. Count dependencies must be reachable. For the current release a single offering plus count is the supported discovery schema. Additional decoration-specific or special conditions must be introduced with validation and negative-condition tests; do not add unsupported fields and assume they affect gameplay.

## Decoration and slot

Decoration example: `{"id":"nightbud_vase","name":"Nightbud Vase","collection":"Woodland","category":"shelf","price":35,"description":"A quiet splash of color.","art":"res://assets/decorations/nightbud_vase.png"}`. Must have at least one compatible slot. Price is a positive integer; owned ID is permanent after purchase.

Slot example: `{"id":"upper_shelf","name":"Upper shelf","categories":["shelf"],"position":[110,240],"scale":0.7,"size":[95,95],"z":1}`. Positions refer to the fixed room reference, center anchored, not screen pixels; scale multiplies a nominal 100×100 decoration. Drawing order is configured by `z`. A slot holds one compatible owned treasure; replacing or removing it does not revoke ownership. One decoration instance cannot occupy two slots.

## Milestone and dialogue

Milestone example: `{"id":"sanctuary_extra","name":"A Constellation of Friends","count":10,"reward":100}`. Requires at least ten obtainable familiar definitions. Rewards are automatic, saved and cannot repeat. The latest satisfied milestone name appears at Home. Current schema supports collection-count conditions only; do not imply unsupported restoration purchases exist.

Add dialogue strings to a familiar's `dialogue` array; interaction chooses one without rewards or resource changes. Keep it affectionate and never guilt the player for absence. New entries must not invent personal relationship details.

## Personalization and collectible

`content/personalization.json` controls the optional letter (`enabled`, recipient placeholder, `letter`). Blank recipient means no invented identity. Edit the letter only with supplied personal content. `secret_familiar.enabled` remains false and is a documented P2 placeholder, not an implemented runtime discovery system. A normal personalized collectible can be added as a regular decoration with its own stable ID, art, compatible category and price once approved. Permanent holiday content never expires.

## Artwork replacement

Keep candidate files versioned (`button-painted-v1.png`), update the catalogue path and the asset manifest, and retain the prototype until the replacement is reviewed. Transparent PNG for characters/items, opaque PNG for backgrounds, SVG for UI. Use Godot import maximum size/compression to limit runtime memory, never bake a room into a familiar sprite. `presentation.environment` selects Home; `forage_environment`, `discovery_environment`, `logo` and `splash` select the supporting scenes and opening graphics. All are required string paths; none is stored in player saves. Missing images fall back visibly to the current application emblem and generate a warning; missing gameplay definitions fail validation.

Ingredient artwork uses `assets/ingredients/<ingredient_id>-painted-v1.png`, capped at 256px during import. Exact prompts and recorded integration/approval statuses live in `docs/ingredient_art_prompts.json`; stable ingredient IDs do not change with artwork. The manifest generator reads those records and preserves provisional feedback only for matching asset IDs **and file paths**, with recorded source hashes checked when available, so a new versioned replacement does not inherit approval automatically. Record review results explicitly; filename presence alone is not approval. Run the alpha/size audit, populated-board review and touch-input test after replacing icons. Numeric tier badges are separate native UI and must remain readable without relying on color.

Offering artwork follows `assets/offerings/<recipe_id>-painted-v1.png`, with a 256px import cap and exact prompts/statuses in `docs/offering_art_prompts.json`. Recipe IDs also identify saved offering inventory; replacing art must not rename those IDs. Update catalogue references and generation records together, then regenerate the manifest and run the asset audit plus `tests/offering_art_review.gd`. That review stocks each recipe in an isolated fixture, brews it through its actual button, checks automatic visibility and consumes it through the intended altar action at four portrait sizes. It is separate from the normal-resource progression test.

Decoration candidates use versioned PNGs in `assets/decorations`, capped at 512px on the longest edge, preserving aspect ratio. Exact generation and cleanup prompts/statuses are recorded in `docs/decoration_art_prompts.json`. Only the dreamcatcher v2 cleanup was selected. Four other originals (curtain, velvet/cloud cushions, patchwork rug) were retained after native alpha composites showed the apparent source glow is hidden RGB at inspected clear-alpha regions. Their designs have provisional development/integration feedback; final release and phone readability remain pending. Original SVGs and v1 candidates remain. Run `tests/decoration_art_review.gd` with rendering after replacement: it buys, places/replaces, visits Home and removes every piece through actual UI handlers at four portrait sizes, with isolated funds/roster. It checks focus, texture binding, slot bounds, ownership and costs, and captures individual and full-room compositions. Human visual approval is still separate. Exact provisionally reviewed file hashes and feedback are tracked in art_approvals.json; do not transfer that approval to a replacement path/file.

Avoid changing a stable ID or deleting a definition used in saves. Such changes require an explicit migration and fixtures, not silent removal of player possessions.

Supporting backgrounds and title art use versioned PNGs with 1024px maximum import edge; exact prompts/statuses are in `docs/supporting_art_prompts.json`. The PNG wordmark is also configured as `application/boot_splash/image` in project.godot; keep both references synchronized. Do not add a forced splash wait. Run the supporting-art review for opaque/transparent corners, imports, pinned intro/guide actions, every discovery and Forage backing contrast at all four portrait sizes. Preserve native dark text backings; illustration brightness alone is not a contrast guarantee.

Launcher candidates are original native SVGs generated by `tools/create_launcher_icons.py`. Keep archived `icon.svg` for comparison. Application/fallback use `icon-main-v2.svg`; both Android presets bind its legacy export plus independent 432px foreground/background/monochrome SVGs. Monochrome facial details are alpha cutouts, not colored strokes. Regenerate, import and run launcher review before export; audit compiled APK resources afterward. Changing paths resets human approval in the manifest. Device launcher and themed-icon review remain separate.

The active music path is `MoonAudio.MUSIC_PATH` in scripts/ui/audio.gd. Current v2 is an original 80-second, 32-bar sanctuary waltz rendered by tools/create_sanctuary_music.py from explicit note/chord events; v1 sketch remains archived. Update the manifest row and audio_candidates.json when replacing it; path changes must not inherit final approval. Keep WAV normalization/trimming disabled and preserve QOA import settings. Loop endpoints use decoded duration × sample rate, not encoded byte size. Run source audit, imported/native audio test and package playback after changes. Music direction approval does not automatically approve the final mix or phone playback.

All current creative approvals are provisional development/integration feedback. Routine iterations within the established aesthetic do not require individual approval; preserve source art/generators and document decisions so gameplay/device review can guide revision. ART_DIRECTION.md owns dimensions/pivots/attachment/rendering conventions; AUDIO_DIRECTION.md owns music/SFX production and the outstanding independent ambience requirement. Unknown Grimoire images reuse source alpha through the shared native silhouette shader; replacing a portrait must not change discovery or save logic.
