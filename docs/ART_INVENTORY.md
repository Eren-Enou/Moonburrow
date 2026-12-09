# Production art inventory

Every piece of art the game still needs, by stable ID. Code reads art only through these IDs and the content files, so finished art can replace a stand-in without code changes. This is an inventory, not a commission: priority is the developer's, and **nothing listed here is approved art**. Keeper portrait art follows the Pilot v3 review gate. Everything else follows [ART_REQUESTS.md](ART_REQUESTS.md). Hand-over rules for any artist, inside or outside Codex, are in [ART_CONTRIBUTOR_GUIDE.md](ART_CONTRIBUTOR_GUIDE.md).

Generated from `content/keeper_portraits.json`, `content/wardrobe.json` and `content/wanderings.json` at the stabilisation checkpoint (Dec 8, 2026). Re-check counts against those files before relying on them.

## Summary

| Group | Pieces | Status today | Blocks release? |
|---|---|---|---|
| Keeper portrait base `keeper_bust_v1` | 1 base, 5 layers | Pilot v1 placeholder | No (v1 is playable); it blocks the painted-art swap |
| Keeper portrait parts | 42 live IDs | Pilot v1 placeholders. The B3f candidate covers 24 of them; 18 are missing | Same |
| Keeper palettes | 20 IDs | Colour data, no art | No |
| Location paintings | 3 of 5 (`mosswild`, `moonwater`, `starfall`) | Tinted crops of the meadow painting | No; `moonwater` matters most |
| Island story finds | 5 | Reuse decoration paintings | No |
| Island secrets | 5 | Reuse decoration paintings | No |
| Find icons (other points) | 25 points; all 35 points share 22 distinct paintings | Reuse ingredient, offering and decoration paintings | No (optional polish) |
| Longer-dream icons | 6 | Reuse decoration paintings | No (optional) |
| Collection treasures | 2–4 (Neon Menagerie, Patchwork Atelier) | None | No (proposal only) |
| Playtest app icon | 1 | Same icon as the main and QA apps | No (developer tool) |
| Cockatiel familiar and personal tribute | — | Absent | **Gated on individual approval**; not part of this inventory's work |

## 1. Keeper portraits

**Registration (all pieces):** full-frame layers aligned to the 512×640 logical frame. Raster source **1024×1280**, 8-bit RGBA, sRGB, straight alpha, PNG or lossless WebP. Never cropped or offset; position comes from where it is painted. Imports are capped at 512 px. The contract is [KEEPER_V3_ART_PIPELINE.md](KEEPER_V3_ART_PIPELINE.md) on the art branch.

**Recolouring:** a layer with a `channel` is grayscale. `multiply` (white = chosen colour) or `ramp` (black = shade, mid-gray = colour, white = highlight). Untinted layers (ink, eye whites, metal, lace) keep their own colours. Hair layers with `hair_pattern` also take the second hair colour through the saved pattern (`solid`, `split`, `streaks`, `gradient`).

**Must keep** (the replacement check refuses a pack otherwise): the ID, slot, ownership, compatible bases, every colour channel, and the hair-pattern layer. Layer files, layer count and order may change. Details are in [KEEPER_ART_INTEGRATION.md](KEEPER_ART_INTEGRATION.md) §1.

**Base:** `keeper_bust_v1` with a skin layer (`skin`, grayscale), ink and shading. Every saved Keeper names it. Additional bases are new IDs.

| Part ID | Slot | Recolour channels | Ownership | Wardrobe collections using it | In B3f |
|---|---|---|---|---|---|
| `rear_waves` | rear_hair | hair_primary + hair pattern | free | —; default Keeper | yes |
| `rear_bob` | rear_hair | hair_primary + hair pattern | free | — | **missing** |
| `rear_crop` | rear_hair | hair_primary + hair pattern | free | — | yes |
| `rear_curls` | rear_hair | hair_primary + hair pattern | free | — | yes |
| `front_parted` | front_hair | hair_primary + hair pattern | free | —; default Keeper | **missing** |
| `front_swept` | front_hair | hair_primary + hair pattern | free | — | **missing** |
| `front_short` | front_hair | hair_primary + hair pattern | free | — | **missing** |
| `fringe_blunt` | fringe | hair_primary + hair pattern | free | — | **missing** |
| `fringe_wisps` | fringe | hair_primary + hair pattern | free | —; default Keeper | **missing** |
| `fringe_curl` | fringe | hair_primary + hair pattern | free | — | **missing** |
| `ears_human` | ears | skin | free | —; default Keeper | yes |
| `ears_elf` | ears | skin | free | — | **missing** |
| `eyes_soft` | eyes | eye_left, eye_right | free | —; default Keeper | yes |
| `eyes_almond` | eyes | eye_left, eye_right | free | — | yes |
| `eyes_round` | eyes | eye_left, eye_right | free | — | yes |
| `eyes_dreamy` | eyes | eye_left, eye_right | free | — | yes |
| `brows_soft` | brows | hair_primary | free | —; default Keeper | yes |
| `brows_bold` | brows | hair_primary | free | — | yes |
| `brows_playful` | brows | hair_primary | free | — | yes |
| `nose_soft` | nose | none | free | —; default Keeper | yes |
| `nose_angular` | nose | none | free | — | **missing** |
| `mouth_smile` | mouth | lip | free | —; default Keeper | yes |
| `mouth_calm` | mouth | none | free | — | yes |
| `mouth_smirk` | mouth | none | free | — | yes |
| `mouth_fangs` | mouth | lip | free | — | **missing** |
| `freckles` | markings | none | free | — | yes |
| `star_marks` | markings | none | free | — | **missing** |
| `midnight_lace` | clothing | cloth_primary | free | Hollowveil, Velvet Reverie; default Keeper | yes |
| `hearth_sweater` | clothing | cloth_primary | free | Dreamtide Carnival, Hearth, Patchwork Atelier | yes |
| `mosswild_collar` | clothing | cloth_primary | free | Mosswild Grove, Neon Menagerie | **missing** |
| `celestial_drape` | clothing | cloth_primary | free | Astral Reverie, Dreamtide Carnival, Hollowveil, Neon Menagerie | **missing** |
| `cat_ears` | head_feature | none | free | Dreamtide Carnival, Hollowveil, Neon Menagerie | **missing** |
| `little_horns` | head_feature | none | free | Astral Reverie, Hollowveil | yes |
| `round_glasses` | glasses | none | free | Hearth, Hollowveil, Mosswild Grove, Neon Menagerie, Patchwork Atelier | yes |
| `evening_clip` | hair_clip | none | free | Dreamtide Carnival, Hearth, Patchwork Atelier, Velvet Reverie | yes |
| `hoop_earrings` | earrings | none | free | Dreamtide Carnival, Hearth, Mosswild Grove, Neon Menagerie, Velvet Reverie | yes |
| `velvet_choker` | choker | none | free | Hollowveil, Velvet Reverie | **missing** |
| `crescent_piercing` | piercing | none | free | Astral Reverie, Neon Menagerie | **missing** |
| `keeper_keepsake` | necklace | none | locked (`moon_pendant`) | Patchwork Atelier | **missing** |
| `back_midnight` | background | none | free | Hollowveil, Patchwork Atelier, Velvet Reverie; default Keeper | yes |
| `back_moss` | background | none | free | Hearth, Mosswild Grove, Patchwork Atelier | yes |
| `back_prism` | background | none | free | Astral Reverie, Dreamtide Carnival, Hearth, Neon Menagerie | **missing** |

Gameplay purpose by slot:
- **Hair** (rear, front, fringe) is combined freely by players in the Atelier.
- **Face** (eyes, brows, nose, mouth, ears, markings) gives each Keeper an identity.
- **Clothing and accessories** carry the eight wardrobe collections: each look is a clothing piece, a background and accessories in the collection's colours.
- **`keeper_keepsake`** is the one earned part (the crescent keepsake from the pantry craft). It must stay locked behind `moon_pendant`.

Every face and hair part is currently free.

## 2. Location paintings (`content/wanderings.json`)

Shown at 540×600 logical, cover-cropped. Paint about **1080×1200** or larger, opaque, in the sanctuary's gouache style. Points of interest (88 px) and visitors (104 px) stand at coordinates listed in the JSON in 540×600 space, so leave open ground there. After a painting lands, re-check them with `tools/wander_review_raster.gd`. No recolouring.

| Place ID | Today | Purpose | Collections fed |
|---|---|---|---|
| `meadow` | `wilds-painted-v1` | First place; gathering | Astral Reverie, Hearth |
| `ruins` | `altar-painted-v1` | Opens with one friend | Velvet Reverie, Hearth |
| `mosswild` | Crop of the wilds painting, green tint | **Needs its own painting** | Mosswild Grove |
| `moonwater` | Crop of the wilds painting, teal tint (no water) | **Most needed** | Hollowveil, Dreamtide Carnival, Neon Menagerie |
| `starfall` | Sky crop of the wilds painting, violet tint | **Needs its own painting** | Astral Reverie, Hollowveil, Neon Menagerie |

Scene content wanted for each place is in ART_REQUESTS.md.

## 3. Find icons (points of interest)

**512×512**, transparent, decoration gouache. Each must read on dark and mid-tone ground: the find moment shows it over a dimmed 300 px slice of the place's painting. No clear human figure (the earlier Keeper stays implied). No recolouring.

| Group | IDs | Purpose |
|---|---|---|
| Story finds | `meadow_story`, `ruins_story`, `moss_story`, `water_story`, `star_story` | The five pages of the island's story; each appears once a place is fully explored |
| Secrets | `meadow_arrow`, `ruins_candles_lit`, `moss_choir`, `water_otherside`, `star_second_stone` | Optional clue-led finds; each gives a Keeper colour or Moon Dust |
| Other points | the remaining 25 in `wanderings.json` | Ordinary finds: ingredients, notes about friends, colours, paths |

Briefs for the story and secret icons are in ART_REQUESTS.md. All 35 points share 22 distinct paintings, so 12 paintings appear more than once. The most visible clash: Moonwater's mirror, story page and secret all use the crescent mirror. In the same place, a find, a page and a secret look identical. Four of the five secrets share their icon with an ordinary find on the same map, for example the candle stubs and the lit candles, or the ivy loom and the frog choir. Unique story and secret icons are the most useful of this group.

## 4. Moon Journal icons

Project icons are **512×512**, transparent, in the style of the shorter projects' icons. The six longer dreams (`celestial_sanctuary`, `many_places`, `island_memory`, `complete_wardrobe`, `every_story`, `every_mood`) reuse decoration paintings today. They are optional.

## 5. Collection treasures

**Neon Menagerie** and **Patchwork Atelier** have no decorations of their own (COLLECTIONS.md, "Content gaps"). One or two each, to the decoration spec, would be new decoration IDs in `content/catalog.json`: 512×512 transparent, an existing nook category, and a `collection` field. This is a proposal for after the Pilot v3 review, not a request to start.

## 6. Not in scope here

- The cockatiel and the personal tribute need the developer's individual approval of the artwork, animation and introduction before any production.
- Store listing art and a final launcher icon wait for a release decision (RELEASE_PREPARATION.md).
