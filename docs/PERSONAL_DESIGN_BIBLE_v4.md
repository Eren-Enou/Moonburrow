# Moonburrow — Personal Design Bible & Development Specification v4

**Date:** 2026-12-08  
**Status:** Proposed implementation direction; individual systems, art and release scope remain subject to human review.  
**Repository destination:** `docs/PERSONAL_DESIGN_BIBLE_v4.md`  
**Companion documents:** Existing personal art direction versions 1–3, game design, architecture, content, balancing, testing and Android release documents. Discover actual filenames in the repository.  
**Release:** Private Christmas gift, target December 25, 2026; protect a tested release candidate before that date.  
**Audience:** Codex and other Moonburrow development agents.

---

## 1. Executive direction

Moonburrow is a magical animal sanctuary and creative playground, built on the existing offline, portrait-oriented Godot merge/crafting game. The player is the Keeper of a small world of rabbit familiars, affectionate animal residents, expressive fashions, collectible art and customizable habitats.

**Design for creative intent, not merely completion.** The player should be able to decide what character, outfit, room, collection or discovery they want next, and use the game to make it happen. Merging is a resource engine that supports those goals, not the only reason to play.

The intended experience is cute, alternative, colorful, spooky, theatrical, nature-inspired, affectionate and occasionally absurd. A calm celestial sanctuary anchors the game; additional themes give the player creative freedom. Do not collapse the entire aesthetic into muted cottagecore or monochrome gothic styling.

This is a personal gift, not a commercial release. Optimize for genuine enjoyment, reliable saves, expressive choices and a finished presentation. Do not build monetization, analytics, retention incentives, accounts, multiplayer or online services. No advertisements, energy systems, real-time gates, daily obligations, penalties for absence, friendship decay, randomized paid rewards or artificial grinding. The game must work offline.

### 1.1 Document authority and current state

- Preserve prior art-direction documents as a historical record; this v4 specification is the proposed governing direction for the next expansion. Where earlier documents conflict, prefer this specification for design intent, but do not silently override an explicit developer decision, shipped data contract or release requirement. Record conflicts in the decision log.
- The developer reports that Codex is currently testing on a physical Android phone. The result of that session is not yet known in this document. Finish or safely checkpoint active tests before changing the app or its test fixtures. Read the latest code, tests, Git status, AGENTS instructions and logs before selecting work. Never infer implementation status from this document alone.
- The earlier reported alpha contained eight authored rabbit familiars, three ingredient families, eight offering recipes, eighteen decorations and a slot-based sanctuary. This is historical context, not a fresh repository audit. Inspect the actual baseline and preserve improvements already made.
- Keep the existing engine, stable Android package ID, versioned saves and signing/update compatibility. Do not restart the project to implement this vision. Favor small, reversible extensions with regression tests.

## 2. Evidence, interpretation and personal boundaries

| Evidence available to the developer | Design implication | Confidence / boundary |
|---|---|---|
| Intended player loves rabbits and animals; animal photography spans cats, dogs, birds, wild rabbits, aquatic creatures and wildlife. | Rabbit familiars remain primary; other animals become ambient residents and habitat discoveries. | Strong thematic fit; species counts and mechanics are proposals. |
| The intended player creates her own drawings, paintings and character art. She enjoys Picrew-style creators, including designing versions of herself and people she knows. | A layered character creator, reusable wardrobe and saved creations are flagship systems, not decorative afterthoughts. | Directly reported activity; rabbit-specific implementation still requires playtesting. |
| Photos show split-color hair, teal/pink/purple/orange/blue, dark clothes, stripes, glasses, jewelry, dramatic makeup, and varied styles. | Asymmetric coats, broad palettes, multiple accessory slots and distinct style families. | Visual observations, not inferred identity or personality traits. |
| Artwork includes animals, fantasy creatures, winged rabbits, plush-like designs, colorful doodles and character studies. | Varied silhouettes, magical wings, handmade-themed content and an illustrated sketchbook. | Authorship confirmed for her uploaded artwork; no permission to copy it into the game assumed. |
| Woodland, water, fungi, moonlit skies, illuminated animals, colorful installations and aquarium images. | Natural, celestial, luminous and aquatic regions and habitats. | Repeated visual motifs; do not infer precise gameplay preferences. |
| Handwritten poetry and quotations. | Short original poems, playful journal entries and collectible illustrated pages. | Optional tone experiment, not a claim about private emotions. |
| Frequent Fortnite play; music recaps and animated media interests. | Explore saved outfits, cosmetics, optional projects, playful theatrical music and memorable characters. | Which parts of Fortnite or media she enjoys remain unknown. Do not add competitive modes on this evidence alone. |
| Wishlist screenshots show alt costumes, dark accessories, collectible dragons/creatures, crystals, stickers, stationery, colorful peripherals, novelty lights and iridescent/tactile objects. | Themed decor, wardrobe sets, collection displays, scrapbook styling and optional sensory interactions. | Objects are visible; purchase intent and favorite rankings are unknown. No need to retain product links, brands, prices or private information. |
| Developer describes cats as affectionate and adventurous, dog as affectionate and baby-like, bird as bubbly and social. | Original companion behavior profiles. | Direct descriptions; exact pet names, counts, markings and other details require confirmation where relevant. |

Do not create a personal dossier. Production documents should retain design-relevant observations only. Do not commit raw photos, social media links, wishlist URLs, identifying information or personal correspondence. Public availability does not grant permission to republish photographs or artwork. Keep any sensitive reference material outside version control, with appropriate permission and restricted access. Use original character designs rather than copying recognizable franchise characters, outfits, logos, songs or products.

**Art ethics:** The developer reports that the intended player dislikes AI art. Do not disguise generated assets as human-created. Maintain provenance in the asset manifest. Do not trace, reproduce, upload to generation services or train on her artwork without informed permission. Offer a future way for her to add her own creations if she wants. Prefer original human-made, properly licensed or procedural assets where feasible. Any generated production assets remain subject to the developer's review and honest disclosure. Personalization is not a justification to disregard her preferences.

## 3. Design pillars

1. **A world to author.** The player can create, edit, name, save and display their own magical characters; choose their own rooms and outfits; and freely mix themes.
2. **Animals with identity.** Authored familiars have distinct silhouettes, behaviors, personalities and discoveries. Residents make the sanctuary feel inhabited without upkeep obligations.
3. **Progression through possibility.** Earn reusable creative tools and new places, not consumable permission to experiment. Unlocks should create interesting decisions and visible changes.
4. **Aesthetic range within one coherent world.** Natural colors and soft moonlight coexist with theatrical goth, pastel, neon and handmade fantasy. Each collection is coherent, but sets are not mandatory.
5. **A comfortable, respectful experience.** No punishment for leaving, no compulsory daily chores, readable UI, reliable offline saves, accessible controls and adjustable sound/motion.
6. **Personal touches, not a surveillance scrapbook.** Subtle original motifs and optional pet references should feel thoughtful without recreating personal photos or making the gift emotionally coercive.

## 4. Core experience and player-directed progression

```text
Choose a creative goal
  -> Preview the desired character part, decoration or discovery
  -> Explore / forage / merge / craft / discover
  -> Unlock a reusable part, object or companion
  -> Create / equip / arrange / observe
  -> Save the result and choose another goal
```

Keep the existing authored familiar discovery loop intact. Introduce projects as optional signposts, not a quest queue the player must clear. Example: create a pink-and-black lop rabbit, pin a lace collar recipe, collect the necessary fabric, craft the collar, use it on multiple designs, and build a room for them. The player can stop halfway and resume later.

### 4.1 Progression rules

- Show multiple accessible goals and explain how to obtain locked items; include a small number of discoverable secrets with fair hints.
- Unlock an attractive starter character creator and meaningful decoration choices early. Do not place the creative feature behind completion of the initial rabbit roster.
- Unlock cosmetic patterns, palettes and accessories permanently. Re-equipping, previewing, removing and recoloring available parts are free. Furniture uses a clearly explained ownership/placement policy; avoid accidental consumption or duplicate purchase.
- Introduce regional resources and recipe alternatives only if they change decisions rather than repeat the same taps. Prevent deadlocks and provide deterministic recovery from a full merge board.
- Expose a clear route to each pinned goal, required vs owned materials, and a resume summary. Use explicit feedback when crafting cannot proceed.
- Provide reasonable tap efficiency, undo or confirmation for destructive actions, and no cosmetic quality score. No requirement to meet a daily quota or keep a streak alive.
- Evaluate playtime with actual human sessions. Automated actions and content counts do not establish entertainment value. Several enjoyable hours (rough planning aspiration: 3–6 hours plus open-ended creative play) is an objective, not a measured claim. Never inflate recipe costs just to hit a duration target.

## 5. Flagship system: The Keeper's Atelier

### 5.1 Two kinds of characters

**Authored familiars:** existing collectible rabbits with fixed stable species/character IDs, lore, distinct base artwork and discovery conditions. Support naming and compatible cosmetic changes without removing their original identity.

**Custom creations:** independent player-authored rabbits with their own stable instance IDs, visual recipes, optional names and notes. Designs may be edited, duplicated and displayed in the sanctuary. They do not count as discovered authored familiars, replace their definitions or grant unlimited progression rewards. Start with rabbits; humanoid avatars and additional custom species are future experiments, not release requirements.

### 5.2 First usable vertical slice

- Two visibly distinct compatible rabbit silhouettes (upright and lop where art supports them), at least six starter colors, solid and split patterns, a third patchwork pattern if viable, several eye choices, and at least four interchangeable accessories spanning eyewear, headwear and neckwear.
- Live preview with readable full-character silhouette. Color choices and all available layers visibly update; preview a locked item with a clear acquisition hint but do not equip it before unlock.
- Save at least two independent named designs; thumbnail collection, load, edit, duplicate and confirm deletion. Cancel must leave the last committed design intact. Draft persistence is desirable if the app is interrupted.
- One cosmetic part earned through the existing merge/craft loop, usable on both creations without repurchase. Equip and remove it repeatedly without changing inventory counts.
- Display at least one custom creation in a sanctuary resident/display slot; design changes propagate predictably. Preserve authored familiars and their collection progress. Deleting a displayed design must safely clear or reassign its display reference after confirmation.
- Human test: create two characters that look genuinely different and that the player would want to keep, without being told to optimize resource rewards.

### 5.3 Layer and asset contract

Recommended render sequence (adapt to existing scene architecture): back accessories/wings -> body base -> color masks and coat markings -> face/eyes -> ear overlays where needed -> headwear -> eyewear -> neckwear -> front clothing -> optional foreground/aura. Layer order must be data-driven; some silhouettes require overrides. Keep base fur readable without clothing.

Use transparent RGBA layers aligned to a common canvas, consistent scale, pose, pivot, perspective and lighting. A starting canvas such as 512 × 512 is a proposal, not a fixed hardware requirement. Generate or paint grayscale/color masks for reversible palette changes; avoid tinting eye whites, line art or accessories accidentally. Explicit compatibility and alternative art for lop/upright ears are preferable to unlimited broken combinations. Use anchor transforms for glasses, headwear, collars, wings and future ornaments. Preserve front/back split where needed to avoid occlusion. Test thumbnail and room-scale readability.

Example metadata (illustrative, adapt to actual GDScript/resources/JSON conventions):

```text
PartDefinition:
  id, category, display_name, texture_id, optional_mask_id
  compatible_base_ids, anchor_id, offset, scale, draw_order
  palette_channels, unlock_condition_id, fallback_id, provenance_id
BaseDefinition:
  id, silhouette_texture_id, mask_ids, anchors, layer_overrides
DesignInstance:
  instance_id, name, base_id, palette_by_channel, part_by_slot
  pattern_id, optional_note, schema_version
```

Store stable IDs and parameters, not rendered bitmap paths as the sole source of truth. Missing or retired assets fall back gracefully; do not erase saved choices unnecessarily. Cache rendered thumbnails, avoid rebuilding all textures each frame, and load only active previews/visible rooms where practical. No need to refactor all authored illustrations into modular art immediately; allow legacy authored sprites and layered custom characters to coexist behind a shared display interface.

### 5.4 Expanded Atelier (after the slice)

Candidate categories: solid/gradient/split/patchwork/tuxedo coats; natural and fantasy palettes; ear shapes; different expressions; round and heart glasses; ribbons, hats, bandanas, crowns; chains, chokers, pendants; lace capes, striped sweaters; optional wings, horns and harmless magical effects. Add saved outfit presets and a clear wardrobe browser. Keep accessories distinct at actual phone size; prefer meaningful variety to thousands of near-identical permutations.

Future optional features: pose selection, character biographies, original stencil/pattern editor, local photo booth with share/export under user control, original art imports into frames. No unrestricted freehand art editor, generative AI service or human character builder required for Christmas.

## 6. Animals and companionship

### 6.1 Authored familiar roster

Retain Button, Morel, Hex, Wisp, Selene, Cinder, Velvet and Nyx unless the repository shows an explicitly approved change. Do not erase current collection IDs or rewards. Expansion candidates below are original concepts, not approved names/assets. Resolve collisions with earlier concepts (e.g. Patch vs Thimble) before shipping.

| Candidate | Visual direction | Signature behavior / theme |
|---|---|---|
| Thimble | Soft dark textile rabbit, contrasting stitching and decorative button motif; original pattern | Collects fabric scraps; nestles into cushions |
| Fable | Natural brown rabbit, translucent colored fairy wings | Watches firefly lanterns |
| Mottle | Calico-inspired black/cream/orange rabbit | Inspects new props, then rests |
| Domino | Black fur, white chest and paws | Naps in inconvenient locations |
| Doodle | Colorful paint-splash markings | Leaves temporary magical paw-print doodles |
| Misfit | Split black/rose, asymmetry | Curious about shiny decor |
| Prism | Teal/violet iridescence | Watches colored light |
| Spectacle | Dark fluffy coat, optional round glasses | Sleeps beside books |
| Bramble | Natural woodland coat, distinctive silhouette | Brings a decorative leaf |
| Echo | Spectral navy or midnight lavender | Watches constellations |
| Trick | Charcoal/pumpkin autumn coat | Playfully startles itself |
| Heartbreak | Romantic rose and dark lace accents | Poses dramatically beside a cushion |
| Riff | Striped or theatrical style | Hops to music |
| Glimmer | Jewel-toned luminous markings | Attracts tiny magical lights |
| Dewdrop | Blue-green waterside markings | Observes bubbles |

Use original art. Thimble and Fable evoke broad handmade and winged-animal motifs; do not duplicate the pictured creations. Build a mix of natural, fantasy, cute and peculiar silhouettes. One new authored rabbit with clear behavior is worth more than multiple redundant recolors.

### 6.2 Ambient residents

Residents are distinct from the collectible rabbit roster. Use a data-driven behavior profile with idle states, preferred safe anchors, movement bounds, tap response, optional sounds, animation IDs and cooldowns. No needs meter or care debt. Animals cannot become sick, die, disappear permanently or lose affection because the app was closed.

| Resident | Personality | Behaviors to prototype | Art direction |
|---|---|---|---|
| Curious cat | Affectionate, adventurous | Inspect a placed object, hop to a safe shelf, curl up beside a cushion, peek from behind decor | Tuxedo and tortoiseshell/calico inspired variants; exact pet identity/markings optional and not assumed |
| Gentle dog | Affectionate, baby-like | Seek company, settle on a large bed, slow tail wag, sleepy stretch, head tilt | Original cuddly dog silhouette; exact pet coat not confirmed |
| Cheerful cockatiel | Bubbly, social | Perch, crest lift, head tilt, hop, gentle chirp | See separately approved tribute direction in §7 |

Start with one cat behavior prototype; prove reuse for a dog and bird through species-specific animations and anchors. Use bounded ambient movement or waypoint selection, not an unbounded simulation. Handle occupied/missing anchors and room transitions safely. Player interactions should be delightful but never required for unlock maintenance. Allow hide/show and sound controls.

## 7. Special cockatiel resident — subtle tribute brief

**Developer-approved intent:** a small tribute with recognizable markings, nothing excessive. This authorizes the concept and broad visual match, not public use of source photographs, an exact name, a scripted personal message or an unavoidable emotional reveal. Use discretion in the final release.

### 7.1 Visual reference distilled from supplied photographs

The bird is a cockatiel with an approximately normal-grey appearance. Preserve the visible color distribution and silhouette rather than turning the bird into a generic fantasy parrot.

| Feature | Required direction | Example art palette (proposed, not sampled) |
|---|---|---|
| Body | Soft medium grey, slightly darker wings/back | #88858B, #62616C |
| Face and crest | Warm pale yellow; swept, expressive crest | #E4D995 |
| Cheeks | Two prominent warm orange cheek patches | #E9844B |
| Wings | Visible white wing panels contrasted against grey | #E8E6E2 |
| Tail | Long, slender tapered grey tail | #55545F |
| Beak and feet | Small curved grey beak; muted pale grey/pink feet | #A39A9F, #B7A4A2 |
| Eyes | Dark, small, alert eyes with restrained highlight | #27252B |

Reference images show the bird perched on a head/shoulder and a wooden perch. Its crest varies with posture. Match a recognizable compact upright cockatiel silhouette, not the color of backgrounds, clothing or lighting in the photos. No halo, ghost transparency, celestial death motif or exaggerated magical markings by default. Keep the same ordinary, recognizable appearance in its neutral pose.

### 7.2 Behavior and animation acceptance

- Calm idle: subtle breathing, blink, occasional head tilt.
- Social idle: crest raises, small hop toward an eligible perch or companion area, brief feather fluff.
- Tap: short cheerful chirp plus head tilt/crest response; repeated taps are throttled and optional sound respects mute.
- Movement: hop or brief flutter between valid perches; optional later interaction on a custom avatar's head only if it looks natural and does not obstruct controls. No need to recreate a human likeness.
- Ambient behavior is friendly and infrequent enough not to interrupt decorating. Do not continuously demand attention. Do not place the bird in a shared scene with predator-like chase behavior from cats or dogs.

### 7.3 Introduction and tone

Proposed neutral title: **Sunlit Perch** (a decoration/project, not a confirmed pet name). Let the player preview a small bird resident and choose whether to invite it into the sanctuary after an accessible perch is placed. No rare reward gate, forced cutscene or difficult hidden unlock. Provide the ability to decline, hide or revisit this invitation without loss of progress. A possible original journal line, only if developer approves: “A bright little friend who always has something to say.” Do not include references to loss or memorial language in gameplay. Keep it a cheerful ordinary companion, not the focus of the ending.

No real name has been provided; use an internal neutral ID such as `resident_cockatiel_01` and a generic display label until the developer explicitly approves a name. Do not guess gender, life history, exact sounds or behavior beyond the supplied description. Original soft chirps or properly licensed audio only; do not simulate the individual pet's voice from personal recordings without permission. Do not commit the photos or explain the personal circumstances in public logs. The developer should review the neutral portrait, animation and invitation wording before this content is included in the gift. If review is unavailable, leave this resident disabled in the release rather than force a reveal.

## 8. Sanctuary architecture and room expression

Preserve existing sanctuary and decorations. Extend to layered rooms using consistent perspective and transforms. Suggested layer model: backdrop -> wallpaper/floor -> architecture/windows -> rear props -> furniture -> creature layer(s) -> front props -> optional light/atmosphere. Use explicit placement zones and draw order; permit mixing across sets. Initial slot/anchor-based system with multiple choices per zone is acceptable; free placement can follow only if touch controls, collision/overlap and undo are reliable.

Requirements: wallpaper/floor independently changeable, decor preview before committing, easy remove/replace, room-specific state, no lost ownership on rearrange, and obvious return to a previous configuration. Add saved room presets after basic placement is proven. Do not make decorating require managing precise pixel positions on a phone. Design with large touch targets and non-destructive drag or select/place alternatives. Add a plain lighting option and reduced effects for readability.

### 8.1 Collection catalogue and art briefs

The earlier collections remain viable. The wishlist and new references add the following families. Names are working labels; consolidate overlapping IDs rather than create duplicate collections.

| Collection | Direction | Candidate production assets |
|---|---|---|
| Celestial Hearth | Moon cream, warm gold, dusty lavender, sage | Star lantern, cozy cushion, spellbook, moon rug, moon window |
| Pastel Hex / Velvet Reverie | Rose, charcoal, silver, lace, velvet | Heart pillow, lace curtain, ornate mirror, romantic rose vase, velvet bed |
| October Forever / Spooky Stage | Black, burnt orange, stripes, theatrical silhouettes | Pumpkin lantern, ghost plush, striped curtain, original theatrical mask, costume chest, lace vanity |
| Poison Garden / Mosswild | Emerald, moss, natural bark, smoked glass | Mushroom terrarium, vine wall, potion bottles, botanical seat, frog ornament |
| Neon Menagerie | Teal, magenta, blue, amber, dark backdrop | Original luminous frog, fish, duck and mushroom wall lights; star tube, jelly lamp, iridescent shelf |
| Pastel Tech | Soft pink, lilac, aqua, clean modern magical shapes | Cat-ear headset ornament, pastel desk mat, glowing rune keyboard, holo charm, sticker organizer |
| Artisan / Patchwork Atelier | Ink, thread, pigment, paper, warm wood | Sketchbook, paint jars, plush scraps, fabric rolls, paint-splatter rug, bunny memo board |
| Midnight Carnival | Checkerboard, theatrical red/violet, absurd stars | Jester plush, stage curtain, peculiar clock, tiny dragon figure, rainbow trinket |
| Pet Corner | Soft fabrics, gentle natural light, playful toys | Cat cushion tower, bird perch, large dog bed, toy basket, lookout ledge, bead/bell toy |
| Moonwater | Blue/violet reflections, aquatic plants, translucent glass | Aquarium frame, bubble lamp, aquatic plant, snail figurine, jellyfish light |

Wishlist evidence particularly supports novelty luminous animals, cat-ear headphones, pastel stationery, stickers, iridescent objects, crystals and theatrical accessories. Translate into original fantasy objects; do not recreate branded designs or product images. Modern-inspired objects should look intentionally adapted to a magical sanctuary, not pasted photographs.

### 8.2 Palette and rendering direction

Retain base colors: #201C2C midnight, #362C44 deep plum, #927BBF muted lavender, #819B83 sage, #AC829E dusty rose, #D6BA85 gold, #E9DFD0 cream. Extended accents: #D96D9E candy rose, #7651B5 violet, #3BAA9C teal, #DF672E pumpkin, #3866BD cobalt, #C7AFDB lilac. These are proposed design values. Use neon as a deliberate accent or optional room theme; no constant flashing, harsh bloom or unreadable saturated UI. Reserve glow to emission layers or cheap pre-rendered effects on low-end Android. Use visual texture and shape, not just hue, to distinguish elements.

### 8.3 Asset production gates

Pilot assets before a large batch: a neutral room shell, a wallpaper/floor pair, one luminous wall light, one textile accessory, a natural rabbit and a layered alternative rabbit. Check them against actual existing art, actual touch-size render and shared composition. Approve silhouette, alignment, alpha edges, resolution, pivots, texture budget and color contrast. Each asset requires a stable ID, source/provenance, intended use, dimensions, anchors/masks where needed, review status and license/permission record. Keep reusable source files only where appropriate; do not commit sensitive reference images. Mark provisional assets honestly. Replace art by stable ID without breaking saves.

## 9. Exploration, Grimoire and other creative activities

| Location / feature | Distinct proposed activity | Rewards / aesthetic |
|---|---|---|
| Existing Astral Wilds / Moonlit Meadow | Existing forage, merge and discovery loop | Preserve base progression and atmosphere |
| Mosswild Grove | Discover botanical materials, small critters and habitat props | Nature, mushrooms, frog motifs, leaf and fabric dyes |
| Patchwork Atelier | Craft reusable fashion parts and design characters | Original patterns, fabrics, pigment, sketchbook |
| Moonwater Grotto | Optional aquarium/habitat discoveries | Fish, snail, jellyfish motifs, glass and blue-green light |
| Starfall Observatory | Optional clue-based constellation patterns, no real-time gates | Celestial decorations and original journal discoveries |
| Hollowveil Woods | Spooky offerings and friendly ghost discoveries | Halloween props and dramatic coats |
| Lanternwild Festival / Dreamtide | Optional arrangement/pattern activity | Luminous animals, iridescent colors, whimsical carnival decor |

Only add a region if it has a purpose beyond recoloring the forage screen. Prioritize one new acquisition path for Atelier materials and one different environment before scaling. Keep existing recipe definitions and migration compatibility. Optional puzzles must not block core access unless the developer explicitly approves their role; offer a non-punitive alternative where reasonable.

### 9.1 Grimoire and creative library

Turn the collection UI into a legible illustrated scrapbook: creature silhouettes and fair discovery hints; short descriptions; favorites and behavior observations; original poetic lines and humorous notes; unlocked sticker motifs; thumbnail gallery for custom creations. Keep authored collection progress and custom library separate but navigable. Use a consistent typography hierarchy and clear navigation; decoration around text must not reduce contrast or touch targets. No copying poetry, fan art or recognizable media characters without rights. Original sample tone: “I have consulted the ancient texts. We need more pillows.” Use humor sparingly and give characters different voices.

### 9.2 Audio and sensory polish

Keep the current approved/available waltz and working audio paths. Additional proposed musical identities: cozy music box, woodland acoustic, gothic chamber, restrained dream synth, festival instrumental, ethereal aquatic ambience. Original compositions only; no imitation of specific songs or performers. Provide independent music, ambience, effects and bird/resident sound controls if appropriate; avoid overlapping sound bursts; persist settings. A local music-box selection is optional after basic audio polish. Satisfying merge/craft/equip/placement feedback should be short, varied and interruptible. Reduced motion/low effects must disable repetitive or intense visual stimuli without hiding state feedback.

## 10. Implementation architecture and persistence

Read existing architecture and tests first. These are interface responsibilities, not a demand for particular filenames or a wholesale rewrite. Use the existing domain/state patterns where suitable; separate gameplay logic from presentation and keep changes incremental.

| Responsibility | Required capability |
|---|---|
| Content registry | Stable, validated IDs; typed definitions for familiars, parts, rooms, residents, materials, recipes and unlocks; meaningful errors for invalid references |
| Acquisition domain | Atomic, deterministic craft/discovery transactions; reusable unlocks; existing save/economy compatibility |
| Atelier domain | Independent design instances, compatibility checks, preview vs commit, create/edit/duplicate/delete, ownership validation |
| Composition renderer | Shared asset lookup, legacy sprites and layered designs, anchors, z-order, bounded texture caching |
| Sanctuary domain | Room-specific placements, ownership rules, safe display references, preview/undo, reversible layouts |
| Ambient resident controller | Bounded behavior states, eligible anchors, tap response and species-specific animation; pause on scene exit/background |
| Save service | Versioned migrations, validation, atomic writes, backup/recovery, stable IDs and durable committed changes |
| UI/navigation | Discoverable Atelier, collection and room controls; clear return path; no input behind overlays; readable phone layouts |
| Test tooling | Deterministic fixtures, headless domain tests, packaged desktop smoke tests and opt-in physical Android automation |

### 10.1 Save schema and invariants

Add new fields through explicit migration steps. Existing authored familiars, resource inventory, board positions, recipes, milestones, currencies, decor ownership/placement, settings and personal letter flags must survive. New players and migrated players should have a valid initial Atelier state, without duplicate rewards or automatically spending resources. Persist unlocked part IDs, custom designs, equipped cosmetics, selected rooms/placements, optional residents, settings and any project progress that is actually implemented. Store authored familiar ownership separately from custom design instances. Display references must point to valid entities or a safe fallback.

- Validate each state mutation; if crafting, unlocking or deletion fails, all affected state remains unchanged.
- Migration must be idempotent at the service boundary; do not re-award initial or milestone rewards on repeated load. Keep a known previous-version fixture and validate the update route.
- A missing asset should not invalidate an entire save. Use a placeholder/fallback while preserving valid IDs where possible.
- Avoid unbounded save growth, resident simulation logs or serialized rendered thumbnails. Cache or regenerate thumbnails from appearance data.
- Separate local-only debug fixtures from player-facing content. Do not ship debug currency, test menus or sample personal names in the gift build.
- Maintain the current package/signature chain for same-signer testing. Signing credentials, device IP addresses, pairing codes and keystore passwords must not appear in commits, logs or prompts.

### 10.2 Mobile usability

Maintain portrait layout, readable type, safe insets and comfortable touch targets (aim around 48 dp for primary controls, then verify on the real display). Use simple category tabs or a horizontally scrollable picker with clear selection, not an enormous grid of tiny assets. Keep preview visible while choosing parts. Prevent swipe/scroll from accidentally committing taps or dragging decor. Confirm destructive actions, provide cancel/back, handle Android Back predictably and prevent hidden screens from receiving input. Support the existing reduced-motion, sound, haptic and accessibility settings; do not require color discrimination alone. A session interrupted by a call, lock or background transition must return to a valid state without a surprise purchase or lost committed design.

## 11. Roadmap: gates before scope

Use the gates in order; parallelize only work that does not compromise the current build or active physical-device tests. The target is a complete gift, not a completed feature spreadsheet. Do not consume time merely to exhaust an agent usage quota.

| Phase | Main deliverable | Exit gate |
|---|---|---|
| A. Baseline | Finish active Android session; audit current repository, test results, economy, art and save fixtures. Capture a known-good APK/build. | Documented baseline, unresolved defects prioritized, working install/launch and persistence evidence (or explicitly reported blocker). |
| B. Atelier foundation | Content schema, layered preview, compatible parts and separate custom instances. | Two distinct designs can be made, saved, edited, duplicated and restored; existing authored collection unchanged. |
| C. Connected creative slice | One earned reusable accessory; display a custom design in a room; improve preview/placement; one curious resident behavior. | Complete acquisition-to-creation-to-display loop passes desktop and physical Android tests, and developer can evaluate it by hand. |
| D. Personal content pilot | Representative natural, spooky, pastel/neon and artisan assets; approved cockatiel candidate; art and audio review. | Shared art language and compatible assets proven at phone size; tribute independently approved or disabled. |
| E. Meaningful expansion | Additional authored familiars, wardrobe parts, room choices and one distinct regional acquisition path; optional extra residents. | Every added route has a discoverable purpose; stable performance and economy; human review finds genuine value. |
| F. Polish and release | Content freeze, UX/accessibility, migration/update tests, offline reliability, signed release candidate, installation instructions. | Human approval and release checklist; no critical defects, no unreviewed tribute, tested artifact and safe update/backup plan. |

### 11.1 Priority and scope control

**P0 — required next expansion:** preserve baseline; functional layered Atelier and saved creations; earned reusable parts; sanctuary display and reversible decoration; core familiar identity and basic interactions; physical Android regression coverage; coherent audio/visual presentation. A small, approved cockatiel resident is a strong personal priority, but remains opt-in and conditional on review. Do not make the whole release depend on it.

**P1 — expand after the core slice:** more silhouettes, patterns and clothing, saved outfits, second room, wallpaper/floor mixing, meaningful regional materials, cat and dog residents, scrapbook polish, Neon Menagerie and Artisan collections, room presets and local photo mode if time permits.

**P2 — post-release or stretch only:** aquarium room and multiple aquatic species, lantern festival mini-games, more rooms, extensive music collections, user-art import, stencil editor, humanoid avatars, additional custom species and free-placement editor. No P2 system may jeopardize the signed release.

### 11.2 Provisional content envelope

Use counts for planning only. The lower end is sufficient if the quality is high. Do not produce duplicates or grind to satisfy totals. Counts include existing content where applicable.

| Category | Candidate Christmas scope | Notes |
|---|---:|---|
| Authored rabbit familiars | 12–20 | Existing eight protected; up to 24 only if validated and genuinely distinct |
| Custom rabbit silhouettes | 2–3 | Prove reusable art/anchors first |
| Starter and earned palettes | 8–12 | Natural, pastel, vivid and dark choices |
| Patterns | 3–6 | Solid, split, patchwork and further distinctive options |
| Wearable parts | 12–24 | A few meaningful options per category |
| Non-rabbit resident types | 1–3 | Cat, dog and optional approved cockatiel |
| Rooms | 2–3 | One well-developed extra room beats several empty backgrounds |
| Forage regions | 2–3 | Distinct acquisition purpose, including current region |
| Decorations | 30–50 | Existing catalogue plus tested coherent collections |
| Music tracks | 2–5 | Reliable looping and mix more important than quantity |

These ranges are intentionally conditional and narrower than some earlier brainstorms. Physical-device access improves validation; it does not remove design, performance, art consistency or human review bottlenecks. Re-estimate using actual progress and developer feedback. Do not claim the game offers a certain number of hours until measured with people.

### 11.3 Calendar guidance (December 2026)

- Dec 8–9: finish baseline, identify actual Android issues, establish Atelier implementation and asset contracts.
- Dec 10–12: connected vertical slice, first human creative-session review, fix foundational problems.
- Dec 13–16: selected companion, room and content expansion; review art and cockatiel separately.
- Dec 17–19: complete chosen content, tune progression, remove unfinished features, validate older saves.
- Dec 20: proposed feature freeze. Any slip should reduce scope rather than erase QA time.
- Dec 21–23: human playtesting, Android regression, release and offline checks.
- Dec 24: finalize signed gift APK and backup/install instructions.
- Dec 25: target gift delivery. No promise of future work or feature completion based on this schedule alone.

## 12. Physical Android testing specification

The developer reports a real phone is now available to Codex for testing. Do not interfere with an active session. Use its established ADB connection and scripts if present; wireless and USB are interchangeable transports where possible. Discover ADB through the installed SDK; do not hardcode ephemeral IP addresses or ports. Treat wireless disconnects and application crashes as separate classes of failure. ADB can verify behavior and evidence, not whether the intended player enjoys the game.

### 12.1 Safety and operating boundaries

- Verify the authorized test device and actual package before installing or sending input. Restrict screenshots, logs, commands and interactions to Moonburrow and legitimate app testing. Do not inspect unrelated files, apps, notifications, accounts or personal data. Do not store accidental personal screenshots in the repository.
- Use same-signer non-destructive APK updates (e.g. `adb install -r` when compatible), never uninstall or clear data as a substitute for testing migration. Only use explicit synthetic fixtures and approved app-local resets. Do not root, unlock the bootloader, factory reset or change unrelated device settings.
- Wireless debugging may disconnect during sleep, network changes, reboot or deliberate network-off tests. Do not interpret a transport loss as an app crash. For offline tests that interrupt wireless ADB, use the developer-approved manual procedure or wired connection and verify after reconnecting. Do not claim a test passed if its observation was interrupted.
- Keep any wake/brightness changes scoped and restore temporarily modified settings. The developer has enabled a stay-awake charging option for routine testing; still exercise ordinary sleep, lock, background/resume separately. Use manageable batches and check device thermal behavior when possible; avoid unbounded long loops and repeated full APK installs unnecessarily.
- Never commit pairing codes, device addresses, serial numbers, signing secrets, raw personal logs or screenshots outside the application. Redact identifiers in published evidence.

### 12.2 Automated acceptance matrix

| Test group | Scenario | Required observation |
|---|---|---|
| Baseline | Fresh launch, existing test save, existing progression | Actual device launches; no regression to authored loop or navigational flow |
| Atelier preview | Switch body, ears, coat, eyes, each accessory; preview locked part | Correct rendering, compatibility, clipping and feedback at real phone size |
| Design independence | Save A and B, modify A, duplicate B, cancel edits | No cross-instance changes; thumbnails and labels match; committed state preserved |
| Cosmetic ownership | Craft one part, equip on multiple designs, remove/re-equip | One atomic acquisition; reusable ownership; no duplicate charges or accidental reward |
| Full creative route | Pin goal, acquire materials, craft, customize, display | No unreachable steps; board/economy consistent; sanctuary displays correct design |
| Room controls | Preview, place, swap, remove, change room; undo/cancel | Correct inventory/placement semantics, layer order, no hidden input |
| Companion | Tap, wait, swap props, leave/re-enter room | Safe bounded behavior, no blocking, respects mute/reduced effects |
| Cockatiel | Optional invitation, accept/decline, hide/show, tap and reload | No compulsory encounter, accurate approved appearance, no grief dialogue, safe persistent choice |
| Save | Force-stop after committed action; restart; process-level restore | Correct resource, design, room, resident and settings persistence |
| Migration | Install approved earlier fixture, progress, same-signer upgrade | Older state preserved, no double reward, new schema usable, no need to clear data |
| Lifecycle | Home/background, lock/unlock, app resume, rapid navigation, Back | Valid screen and state; no ghost inputs, crashes, runaway animations or overlapping sounds |
| Offline | Launch and play without internet using safe verified procedure | Core functionality available; no remote assets/accounts required |
| Resource use | Switch previews and rooms repeatedly; repeated warm sessions | No unbounded memory growth, major stalls or sustained overheating attributable to game; record device observations |
| Packaging | Install exported APK, verify version and representative assets | Actual installed artifact matches build; no missing textures or debug menus in release candidate |

### 12.3 Evidence and performance

For each run record date, Git SHA, version/build artifact, device model/OS (non-sensitive), transport, test fixture, steps, expected vs observed, result PASS/FAIL/BLOCKED/NOT RUN, relevant app-only log excerpts and screenshots. Keep a clear distinction between headless tests, desktop packaged tests, physical Android automation and human interaction. Prefer existing test harness; extend it where valuable. Do not manufacture success counts or claim animation, audio quality or usability was verified if only code was inspected.

Measure launch times, approximate frame timing, memory over repeated navigation and touch responsiveness on the actual target device. Establish current baseline before setting strict thresholds. Aim for stable comfortable interaction at 30 FPS or better on the older test phone where possible, but frame-rate targets are provisional; record actual measurements and method. Check a representative worst-case room and layered characters. Use appropriately sized textures, cache limits and optional reduced effects. Do not confuse disk APK size or theoretical RGBA bytes with measured runtime memory.

### 12.4 Human review checklist

Developer should try a clean or synthetic profile and: create two distinct characters with no coaching; find and craft a desired accessory; return to a half-finished goal; arrange a room; leave and resume after an interruption; try mixing contrasting collections; observe whether animals are pleasant and meaningful; check the bird preview separately before enabling; inspect audio and animations at actual phone size. Note time spent choosing/creating versus time spent waiting or repeating actions. Ask what the player wanted to do next without a tutorial prompt. These observations are more useful than raw tap counts. The intended player's enjoyment remains unknown until they choose to play; do not spoil the gift by demanding their playtest now.

## 13. Release and source-control discipline

Maintain the repository's existing branch/commit policy and AGENTS.md rules. Use incremental validated commits with focused messages, update development log, architecture and content manifests when relevant, and push only to authorized branches under the existing workflow. Do not force-push, silently rewrite history or merge unrelated branches. Preserve the known-good APK and migration fixture outside routine source commits; use appropriate release artifacts. Keep personal reference material and credentials out of repository history, even if repository access is private. Ensure screenshots and logs are sanitized.

Review release blockers: crash or corrupted/missing progress; failed install/update; inaccessible core navigation; required network access; unrecoverable crafting deadlock; misleading unlock behavior; broken or jarring art/audio; unapproved sensitive personal content. Freeze new functionality before final QA. Provide actual signed APK with stable identity, documented version/signature/installation and update procedure, and a backup plan; do not represent a debug-signed APK as final signed gift release. If signing plan is unresolved, escalate to developer in advance. No passwords or secrets in source control.

## 14. Ready-to-use Codex /goal

Copy this section into Codex if the developer wants to initiate the next development cycle. It references this file as a living implementation specification, not as proof that all proposed features already exist.

```text
/goal Expand Moonburrow into a polished, personal creative animal sanctuary using docs/PERSONAL_DESIGN_BIBLE_v4.md as the governing proposed design direction. Read the actual repository, AGENTS instructions, current development/architecture/test logs and earlier personal art direction documents. Reconcile against the current implementation; do not restart, discard validated work, or assume the document's historical baseline is current.

Finish/checkpoint the current physical Android test session first. Preserve a known-good baseline and document concrete findings. Then deliver the smallest complete, playable Atelier vertical slice: reusable layered rabbit appearance parts, live preview, separate custom characters, naming/save/edit/duplicate, one permanently earned cosmetic from the existing crafting loop, and display of a saved design in the sanctuary. Preserve authored familiar collection and existing saves. Improve room layering and reversible decoration only as needed to make the slice enjoyable. Prototype one data-driven ambient resident behavior. Use the documented design/asset contracts, compatibility checks and migration requirements.

Once the slice is validated on desktop and physical Android, prepare it for a human review, including repeatable test fixtures and a concise review route. Continue through independent low-risk improvements while awaiting aesthetic choices; don't make irreversible decisions or generate an enormous asset batch without validation. After the slice passes, expand approved content in the priority order described in the spec, favoring useful creative choices over counts. Build the optional cockatiel resident candidate with the specified ordinary grey/yellow/orange/white markings and social behavior; keep it disabled or preview-only until the developer approves the art and introduction. No private reference images, personal names or sensitive backstory in production commits.

Use authorized Android testing capabilities throughout: install updates non-destructively, validate actual touch paths, screenshots, persistence, lifecycle, performance and migration. Keep device operations app-scoped. Distinguish observed results from estimates and blockers; never claim human enjoyment from automation. Preserve offline operation and no punitive/monetized systems. Maintain small validated commits and documentation under current repo policy. Protect the proposed December 20 feature freeze and December 24 signed artifact target; reduce scope rather than sacrifice stability or review time. Stop expansion at a safe checkpoint if a gate is blocked; report the blocker, evidence, remaining choices and a working build. The objective is a cohesive, fun, reliable gift with open-ended creativity, not maximal content generation or token consumption.
```

## 15. Decision register / outstanding questions

| Decision | Current status | Action |
|---|---|---|
| Creative character maker as flagship | Proposed from direct reported interest; user endorsed broader direction | Prototype early and seek developer review |
| Existing authored rabbits retained | Required compatibility direction | Verify actual registry and save fixtures |
| Custom characters live in rooms | Proposed core requirement | Validate display semantics and controls |
| Cockatiel visual homage | Developer explicitly supports small tribute with matching markings | Produce candidate, obtain final review, keep optional |
| Bird's real name, precise individual details | Not supplied | Use neutral label; do not infer |
| Other pet exact likenesses/names | Not confirmed | Original behavior-inspired residents; exact tribute only on approval |
| Artwork reproduction or import | Not authorized by confirmed authorship alone | Do not reproduce; optional future player-controlled import |
| Asset-generation approach | Player reportedly dislikes AI art; previous assets exist | Review provenance and suitability; no misrepresentation |
| Preferred Fortnite activities and actual creative gameplay preferences | Unknown beyond reported activities | No combat/multiplayer assumption; validate systems independently |
| Exact Android performance, existing defects and current Git state | Current session underway, outcomes not supplied here | Inspect actual results and repository before acting |
| Christmas feature/content totals | Provisional planning envelopes | Re-estimate after human and device-tested slice |

## 16. Definition of success

A player can open Moonburrow, discover an appealing companion, make an original character that feels personally expressive, see an attainable piece of decor or fashion, obtain it through satisfying gameplay, place the result in a living sanctuary, and save/return without friction. The world has enough variety and character that creative projects arise naturally. The game remains coherent, offline, technically reliable, respectful and complete even if optional expansions are deferred.

The ultimate test is voluntary return and enjoyment, not the size of the asset manifest, number of automated taps or length of the development log. Build a small world worth inhabiting.
