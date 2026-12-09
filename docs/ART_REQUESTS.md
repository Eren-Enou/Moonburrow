# Art requests from the app workstream

The game uses existing painted art as functional stand-ins until these exist. Nothing here blocks code. The developer decides priority against Keeper Pilot v3. Add finished art by the stable IDs below, record its provenance in ASSET_MANIFEST.md, and the game picks it up through the content file without code changes.

## Wanderings location paintings (content/wanderings.json `art` / `region` / `tint`)

Every scene is a 540×600 portrait-ish view, cover-cropped. Paint at about 1080×1200 or larger, in the sanctuary's gouache style and palette. Leave open ground where the points of interest and familiars stand: the coordinates are listed in the JSON, in 540×600 space. After a painting lands, re-check those coordinates against it with `tools/wander_review_raster.gd`.

| Place ID | Stand-in today | Wanted |
|---|---|---|
| `meadow` | wilds-painted-v1 | Fine as is. An optional variant with a visible burrow door at the edge. |
| `ruins` | altar-painted-v1 | Fine as is. |
| `mosswild` | crop of the wilds painting, green tint | A deep mossy grove: huge mushrooms, frog lanterns on branches, a hollow log, a woven moss "loom" between branches. |
| `moonwater` | crop of the wilds painting, teal tint | **Most needed:** shallow moonlit water with reflections, reeds, a freestanding door in the reeds, a still mirror pool, sea-glass shore. The current stand-in shows no water at all. |
| `starfall` | sky crop of the wilds painting, violet tint | A high clearing near the island's edge: fallen star shapes in the grass, a comet ribbon, a flat watch-stone, moonblooms. |

Point-of-interest icons currently reuse ingredient, offering and decoration paintings. Dedicated small icons per find are optional polish.

## Island story finales (content/wanderings.json, points with `"finale": true`)

Each place ends with one story find that glimmers only after everything else there is found. Together the five are pages of one quiet story: a Keeper before you who "left the lights on". Today each reuses a decoration painting as its icon. Wanted: one small painting per find, 512×512, transparent background, the same gouache style as the decorations. Nothing should show a human figure clearly; the earlier Keeper stays implied.

| Point ID | Stand-in today | Wanted |
|---|---|---|
| `meadow_story` | cozy_lantern | A thimble-sized brass lantern half-buried among roots, still faintly lit. |
| `ruins_story` | spellbook_stack | A carved stone with a column of small names and paw prints, the last line blank. |
| `moss_story` | star_lantern | A spiral path trimmed into moss, seen from above, closing back on itself. |
| `water_story` | crescent_mirror | Still water with two reflections: a small one in a cloak, waving, and an empty space. |
| `star_story` | star_garland | A faded handwritten page pinned beneath a small fallen star, signed with a crescent. |

The find vignette shows the icon over a dimmed slice of the place's painting (300 px high), so the icon should read on dark and mid-tone ground.
