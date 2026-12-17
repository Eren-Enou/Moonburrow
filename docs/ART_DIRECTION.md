# Moonburrow art direction and rendering conventions

**Morel approved-outcome preparation:**3 revised paintings approved for development. Deterministic masks preserve opaque subject pigment;edge cleanup,uniform scaling andattached-moss extraction are documented. All generated backgrounds discarded in favour of unchanged canonical tray. Independent restrained shadows/local light preserve painterly identity. [Report](art-review/morel-modular-v2/REPORT.md). No new image generation orfinal release approval.

**Morel refinement,December17:**bounded built-in imagegen edits preserve painted woodland identity andoval-tray composition visually:Moonbloom luminous folded rim,Wildsong asymmetric mushroom family,Crystalroot organic/mineral junction. [Review](art-review/morel-dream-garden/refinement-v2/README.md) retains originals/prompts andhonest full-scene generation provenance. Not a pixel-locked production-layer claim;no integration preparation before developer review.

**Technical-art boundary, December15:** Phase II preserves approved paintings; no mass redesign. One bounded image-generated Hex paw-fur alternative retains native alpha/outside-mask pixels and exact provenance. Notebook border reflow,ribbon taper,Velvet framing/bridge/invitation remain explicit review decisions. H5 master approval does not approve FP3 or silently harmonize older FP2 motifs. See [report](art-review/familiar-phase-ii/REPORT.md). All general approvals remain provisional integration approvals.

**December13 technical-art conventions:** [item standards](art-review/cohesion-2026-12-13/ITEM_STANDARDS.md) and [Hex/Velvet handoff](art-review/cohesion-2026-12-13/CLAUDE_HANDOFF.md) preserve the approved painted sources, masks, poses and source-contract exceptions. Recolor fabric independently of gold/embroidery; never promote reference/archive art to runtime. The prepared import's alpha-border correction is an explicit coordination request, not a silent app-renderer change. No broader creative direction or new painted catalogue was introduced.

The coordinated v1 portrait pilot now has actual Moto G previews/color comparison as well as desktop contact sheet/layer/thumbnail/framing studies (KEEPER_PORTRAIT_PILOT.md). Codex checked visibility/alignment on the captured app images; human aesthetic/method suitability is still pending. Preserve this review revision/source hashes; no mass wardrobe/face/hair batches before actual feedback.

Coordinated source pilot v1 now exists: KEEPER_PORTRAIT_PILOT.md and docs/art-review/ show actual assembled looks, alignment, thumbnails and illustrative framing. Original AI-assisted SVG line/gradient art is explicitly disclosed. Human approval and artistic suitability remain pending; do not scale production from the passing renderer tests. Actual human frame references are documented from these drawings; the animal frame remains independent.

**Primary Keeper portrait direction:** ATELIER_CREATIVE_AMENDMENT.md governs original expressive stylized/anime-influenced shoulder-up illustration, with alt/goth/pastel, witchy/celestial, woodland, theatrical and vivid/iridescent choices. Do not constrain every character to one witch/goth identity or gender-lock parts. Picrew describes modular creative experience, not permitted source art. Establish one coordinated base/hair/face/outfit/accessory/fantasy/background pilot and actual assembled contact sheet/phone previews before large production. Determine human anchors/proportions from the real pilot; animal frame measurements are not transferable. Preserve mask-separated shading/ink, compatible layers and honest AI-assisted/procedural provenance. The coordinated humanoid art direction requires actual developer review before mass production; no human portrait approval exists yet. No personal-art/photo derivatives are authorized.

December 8 Atelier integration: original AI-assisted procedural SVG pilot and cat sources are preserved with measured full-frame conventions in ATELIER_ASSETS.md. These are replaceable integration candidates; the desktop editor/room were inspected, while aesthetic cohesion and phone readability remain review requirements. No new human-made provenance or final asset approval is claimed.

All current artwork, audio and direction approvals are **provisional for development/integration**, not final release approval. Routine creative decisions proceed autonomously within the established aesthetic; request input for a fundamental direction change. Revisit assets through actual gameplay and physical Android testing. Exact historical feedback and reviewed source hashes remain in art_approvals.json; later provisional policy governs their interpretation.

Moonburrow combines a dark gothic-cute celestial sanctuary with original expressive rabbit familiars. This remains the calm base, while the proposed creative sanctuary adds optional natural, handmade, pastel, vivid, luminous and theatrical themes; cozy is an emotional quality rather than a muted-color restriction. The sanctuary should feel dark, intimate and inviting: pointed arches, moonlight, warm candles, lace, antique metal, mushrooms, crystals and soft fabric. Keep characters appealing and a little strange. Avoid copied characters, modern product branding, harsh horror, clutter and lighting that obscures interaction targets.

| Role | Color |
|---|---|
| Midnight | #201C2C |
| Deep Plum | #362C44 |
| Amethyst | #927BBF |
| Moss | #819B83 |
| Dusty Rose | #AC829E |
| Moon Gold | #D6BA85 |
| Ivory | #E9DFD0 |

Painted art uses storybook gouache texture and delicate plum contours. Native UI uses the same palette, readable typography, dark text backing where needed and restrained gold highlights. Prefer clean silhouettes and attached details over floating particles baked into PNGs. Preserve transparency and inspect real composites; hidden colored RGB under alpha zero is not visible glow.

## Source and reference ownership

`content/catalog.json` owns familiar art/portrait, ingredient, offering, decoration and environment/title paths. Changing an image must not change saved IDs or gameplay logic. Current art/portrait for each familiar reference the same PNG; separate paths are supported. `project.godot` owns native boot/application icon, Android presets own launcher layers, and MoonUI owns the fallback emblem and mystery shader. Keep duplicated platform-specific references synchronized when changing those assets.

Keep versioned PNG sources, SVG sources, import settings, exact image_gen prompts and discarded-variant decisions. See ASSET_MANIFEST.md and the corresponding *_art_prompts.json files. Original SVGs and earlier candidates remain for comparison. Generation is not final approval. Scoped provisional approval records are checked against source hashes when regenerating the manifest; changed bytes require a new review interpretation rather than inheriting acceptance.

## Dimensions and display boxes

Source dimensions are not gameplay constants. Import caps limit the longest edge, preserving aspect ratio; native display boxes use logical pixels and keep aspect centered. Current representative sources and uses are:

| Asset | Current source | Import cap | Native presentation |
|---|---|---:|---|
| Eight familiars | 1254×1254 PNG | 512 | Home 118×118 × sanctuary_scale; journal 78×90; profile 240×260 |
| Twelve ingredients | 1254×1254 PNG | 256 | Board icon max 64, tier badge separate; recipe icon 32×32 |
| Eight offerings | 1254×1254 PNG | 256 | Cauldron art 112×112 |
| Decorations | Versioned PNG, often 1536×1024; check manifest | 512 | Shop 96×96; room uses category slot box |
| Home interior | 1189×1323 PNG | 1024 | Fitted within a room control using the 540×600 reference |
| Forage scenery | 1122×1402 PNG | 1024 | Passive background beneath native board/UI |
| Discovery altar | 1448×1086 PNG | 1024 | Passive stage behind separate familiar art |
| Wordmark | 1774×887 PNG | 1024 | Intro and native boot, no forced wait |
| Island opening art | 1024×1536 PNG | 1024 | Intro illustration |
| Launcher SVG family | Legacy 512; adaptive 432 | Rasterized per platform density | Independent legacy/foreground/background/monochrome sources |

Use the manifest and current file headers after replacing art. Keep original source pixels and Godot import settings in Git. Runtime image-memory estimates exclude the engine/UI/fonts and are not device profiles.

## Pivots, attachment points and drawing order

The project uses 540×960 logical portrait UI with expanding aspect, and a **540×600 room coordinate space**. `sanctuary_position` is a familiar's center; its actual top-left is room_origin + position × fit_scale − display_size / 2. `sanctuary_scale` adjusts its 118×118 display box. Layout sets the animation pivot to the display-box center and records its rest position. Breathing and bounce are procedural, cancelled/restored correctly on resize; reduced motion bypasses them.

Decoration slots are the current runtime attachment points. Their stable IDs, compatible categories, center position, box size and z-order live in catalogue data. Current values are:

| Slot | Center x,y | Box width,height | z |
|---|---|---|---:|
| wall | 270, 165 | 180, 140 | 0 |
| shelf | 62, 158 | 95, 95 | 1 |
| lighting | 474, 247 | 90, 90 | 1 |
| botanical | 54, 375 | 105, 150 | 1 |
| rug | 270, 500 | 360, 180 | 0 |
| cushion | 437, 546 | 115, 82 | 1 |
| floor | 60, 550 | 90, 90 | 12 |

The catalogue is authoritative if these values change. Slots without an explicit box retain the legacy 100×100 × scale fallback. Familiar z-order is 3 + collection index; the floor keepsake is deliberately in front. Saved placements contain IDs, not pixels. Hats, bows, charms and other familiar accessories are currently painted into the PNG: **no skeletal or detachable accessory attachment points are implemented**. Future cosmetic layers must add documented anchors deliberately; do not infer imaginary bones or rewrite discovery/state for an art change.

Preserve framing and transparent padding when replacing a sprite. Trimming or moving the subject within its canvas changes its apparent anchor. Adjust presentation data when necessary and recheck the complete roster, every compatible decoration slot and the smallest phone-shaped view.

Unknown journal/profile portraits use a native uniform-color alpha mask (#62516F), preserving the existing outline and inherited opacity while hiding facial/fur colors. Discovered artwork is unfiltered. The shader adds no raster asset or gameplay state.

## Review workflow

`tools/create_art_review.gd -- familiars 0` (after Godot --script) renders current imported art and literal 64 px references without player state. It can also show ingredients, recipes or decorations in pages of eight. It does not approve assets. Use rendered board/offering/decor/Grimoire reviews for actual contexts, source alpha audits for import budgets, and Android playtesting for readability, edge quality, composition and performance. Preserve source paths/parameters so iteration after phone testing stays independent from gameplay.

## Expanded production proposal

PERSONAL_DESIGN_BIBLE_v4.md governs the proposed broader direction; PERSONAL_ART_DIRECTION.md indexes the supplied archives. The next modular pilot and resource/review gates are in ASSET_PRODUCTION_PLAN.md and ATELIER_CONTRACTS.md, not an already available layer library. Keep the base palette and readable UI; optional rose/teal/pumpkin/cobalt accents should not force constant neon or obscure controls.

The reported dislike of AI art requires honest suitability/provenance review. Prefer appropriate original human-made/licensed work where feasible; an AI-assisted vector/procedural pilot must be labeled as such. Do not reproduce/trace/upload/train on personal artwork/photos without informed permission. Current generated assets are still provisional. No major asset batch starts before the roadmap and representative pilot gates.

The cockatiel's ordinary grey/yellow/orange/white markings and neutral social presentation follow v4 §7; no personal reference files were imported here. Individual approval of actual art, motion and introduction is required for gift inclusion. No halo/ghost/memorial framing, real name or private backstory by default. Without approval it stays disabled/absent.
