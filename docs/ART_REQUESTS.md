# Art requests from the app workstream

**Delivered 2026-12-09 (provisional, integrated; see ASSET_MANIFEST.md, "Wanderings paintings"):** the Mosswild, Moonwater and Starfall paintings and all ten find icons (the last two in a second delivery). Still open: only the optional Meadow variant. Review page: ART_REVIEW_WANDERINGS.md.

The game uses existing painted art as functional stand-ins until these exist. Nothing here blocks code. The developer decides priority against Keeper Pilot v3. Add finished art by the stable IDs below, record its provenance in ASSET_MANIFEST.md, and the game picks it up through the content file without code changes.

## Wanderings location paintings (content/wanderings.json `art` / `region` / `tint`)

Every scene is a 540×600 portrait-ish view, cover-cropped. Paint at about 1080×1200 or larger, in the sanctuary's gouache style and palette. Leave open ground where the points of interest and familiars stand: the coordinates are listed in the JSON, in 540×600 space. After a painting lands, re-check those coordinates against it with `tools/wander_review_raster.gd`.

| Place ID | Stand-in today | Wanted |
|---|---|---|
| `meadow` | wilds-painted-v1 | Fine as is. An optional variant with a visible burrow door at the edge. |
| `ruins` | altar-painted-v1 | Fine as is. |
| `mosswild` | **Delivered:** mosswild-painted-v1 | A deep mossy grove: huge mushrooms, frog lanterns on branches, a hollow log, a woven moss "loom" between branches. |
| `moonwater` | **Delivered:** moonwater-painted-v1 | **Most needed:** shallow moonlit water with reflections, reeds, a freestanding door in the reeds, a still mirror pool, sea-glass shore. The current stand-in shows no water at all. |
| `starfall` | **Delivered:** starfall-painted-v1 | A high clearing near the island's edge: fallen star shapes in the grass, a comet ribbon, a flat watch-stone, moonblooms. |

Point-of-interest icons currently reuse ingredient, offering and decoration paintings. Dedicated small icons per find are optional polish.

## Island story finales (content/wanderings.json, points with `"finale": true`)

Each place ends with one story find that glimmers only after everything else there is found. Together the five are pages of one quiet story: a Keeper before you who "left the lights on". Today each reuses a decoration painting as its icon. Wanted: one small painting per find, 512×512, transparent background, the same gouache style as the decorations. Nothing should show a human figure clearly; the earlier Keeper stays implied.

| Point ID | Stand-in today | Wanted |
|---|---|---|
| `meadow_story` | **Delivered:** discoveries/meadow_story-painted-v1 | A thimble-sized brass lantern half-buried among roots, still faintly lit. |
| `ruins_story` | **Delivered:** discoveries/ruins_story-painted-v1 | A carved stone with a column of small names and paw prints, the last line blank. |
| `moss_story` | **Delivered:** discoveries/moss_story-painted-v1 | A spiral path trimmed into moss, seen from above, closing back on itself. |
| `water_story` | **Delivered:** discoveries/water_story-painted-v1 | Still water with two reflections: a small one in a cloak, waving, and an empty space. |
| `star_story` | **Delivered:** discoveries/star_story-painted-v1 | A faded handwritten page pinned beneath a small fallen star, signed with a crescent. |

The find vignette shows the icon over a dimmed slice of the place's painting (300 px high), so the icon should read on dark and mid-tone ground.

## Island secrets (content/wanderings.json, points with `"secret": true`)

One optional secret per place, found by following a clue: a find elsewhere, or a light chosen at home. Like the finales, each reuses an existing painting today. Wanted: the same spec (512×512, transparent, decoration gouache, readable on dark and mid-tone ground, no clear human figure).

| Point ID | Stand-in today | Wanted |
|---|---|---|
| `meadow_arrow` | **Delivered:** discoveries/meadow_arrow-painted-v1 | A third little arrow scratched into a root, pointing down at a burrow door hidden under grass, lamplight in the crack. |
| `ruins_candles_lit` | **Delivered:** discoveries/ruins_candles_lit-painted-v1 | The ruins' candle stubs all lit at once, small flames in a row along a broken ledge. |
| `moss_choir` | **Delivered:** discoveries/moss_choir-painted-v1 | Frogs on mushroom caps at deep night, throats glowing blue-green, singing; a few music-like light dots. |
| `water_otherside` | **Delivered:** discoveries/water_otherside-painted-v1 | The reed door seen from behind, open, with the burrow's warm window visible through it on the far side. |
| `star_second_stone` | **Delivered:** discoveries/star_second_stone-painted-v1 | A second flat watch-stone with two worn hollows, as if two people used to sit there. |

## Moon Journal: longer dreams (content/projects.json, `"aspiration": true`)

Six long-term projects reuse decoration paintings as icons (star lantern, crescent mirror, spellbook stack, velvet cushion, rabbit plush, dreamcatcher). Dedicated icons are optional polish, in the project-icon style used for the shorter projects. No art is blocked on them.

## Collections without treasures

Neon Menagerie and Patchwork Atelier have no decorations of their own (docs/COLLECTIONS.md, "Content gaps"). One or two each, to the decoration spec and using existing nook categories, would give them a presence in the room. These are proposals for after Pilot v3 review, not requests to start now.
