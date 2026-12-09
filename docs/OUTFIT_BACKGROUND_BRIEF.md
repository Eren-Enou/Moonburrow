# Keeper outfits and backgrounds: painting brief

**For:** Codex (art worktree) or ChatGPT. This file is self-contained and can be attached as is. **Written:** December 9, 2026.

## Why this is needed

The painted Keeper set (B3f) has three outfits and two backgrounds:
- outfits: *Soft collared knit* `hearth_sweater`, *Velvet and antique lace* `midnight_lace`, *Botanical patchwork cardigan* `patchwork_cardigan_b3`;
- backgrounds: *Plum paper* `back_midnight`, *Sanctuary painting* `back_moss`.

The game has **8 fashion collections and 16 wardrobe looks**. With three outfits, many looks would wear the same clothes in different colours. Two of the four free starting looks would lose their outfit entirely.

**Goal:** one signature outfit per collection, plus enough backgrounds that looks don't all share the same two.

Hair, faces and makeup are covered by work already in progress and are **not** part of this brief.

## The list

### Tier 1: necessary for the gift

Each item replaces a piece the game already ships. **Keep the ID exactly**, so the existing looks and saves keep working with no code change.

| ID (keep) | Name | Collection | What it is |
|---|---|---|---|
| `celestial_drape` | Celestial drape | Astral Reverie | A soft draped mantle or wrap over a simple top, with a constellation embroidered along one edge and a small crescent clasp. Serene and elegant. Free starting look *Celestial*; also used by *Starfall* |
| `mosswild_collar` | Mosswild collar | Mosswild Grove | A practical forager's layer: a moss-woven collar or short capelet over a loose shirt, with a leaf or mushroom pin and perhaps a satchel strap across the chest. Earthy and gently odd. Free starting look *Moss wanderer*; also *Frog-lantern keeper* |
| `back_prism` | Prismatic daydream | Astral, Dreamtide, Neon, Hearth | A luminous, dreamy backdrop: soft pastel light breaking into colour, with bokeh or star-specks. Bright but low contrast, so the face stays the focus. Used by 7 looks |

### Tier 2: strongly recommended

One signature outfit for each collection that has none. New IDs; I'll rewire the looks to them.

| Suggested ID | Name | Collection | What it is |
|---|---|---|---|
| `hollowveil_coat` | Moth-wing coat | Hollowveil | A long dark coat with an asymmetric open collar, over a high-neck or mesh layer. Moth-wing shapes in the lapels or a short cape, ink-stained cuffs, a small key or star charm. Friendly witchcraft: clever and cosy, not scary |
| `carnival_ruff` | Carnival ruff | Dreamtide Carnival | A blouse with a soft layered ruff collar and ribbon ties; puffed shoulders, perhaps a striped panel. Playful, soft and sweet, a dream of a circus, not clowns |
| `neon_iridescent_jacket` | Sea-glass jacket | Neon Menagerie | A cropped jacket or bomber with iridescent panels and glowing trim, like bioluminescence or comet ribbons. Bright, odd and joyful on dark |

That gives **8 outfits, one per collection**. Hearth, Velvet Reverie and Patchwork Atelier are already covered by the B3f outfits.

### Tier 3: backgrounds, in priority order

Two or three of these are plenty. One per collection is not needed.

| Suggested ID | Name | Fits | What it is |
|---|---|---|---|
| `back_starfield` | Quiet sky | Astral, Hollowveil | A deep night sky with a soft moon glow and scattered stars, cool and calm |
| `back_hearth` | Lantern kitchen | Hearth, Patchwork | A warm interior blur: lanterns, shelves, wood tones, candlelight gold |
| `back_rose_window` | Rose window | Velvet Reverie | A ruined chapel at dusk, a softly glowing rose window, deep rose and charcoal |

If Tier 3 is skipped, the five backgrounds already planned (two B3f plus `back_prism`) are enough to ship.

### Not needed now

These are nice later; they are listed so nobody paints them first:
- extra accessories: hats, gloves, capes as separate pieces;
- a second outfit per collection;
- new piercings: the old crescent piercing is being dropped.

## The aesthetic to aim for

**Overall:** original indie fantasy illustration that sits beside the painted gouache familiars and burrow rooms. Stylized, not photoreal; organic, varied line work and soft painterly shading. Match B3f's existing outfits for line weight, brush texture and light direction, so a swapped outfit looks painted together with the face, not pasted on.

**Mood:** cute, alternative, colourful, spooky, theatrical, nature-inspired, affectionate and occasionally absurd.
- **Do not collapse into muted cottagecore or monochrome goth.** Each collection is its own way of dressing, and they should look different from each other at a glance.
- **Contemporary and alternative fashion:** layering, interesting necklines, asymmetry, stripes, dark clothes with bright accents. The player likes jewellery, glasses and dramatic styling.
- **Every outfit should work for any presentation.** Feminine, masculine and androgynous Keepers all wear them, on all four body bases (soft oval, rounded, heart, tapered). Avoid cuts that only read on one body.
- **Original designs only:** no recognisable franchise costumes, logos or real brands.

**Palette:** the design bible's base colours are #201C2C, #362C44, #927BBF, #819B83, #AC829E, #D6BA85 and #E9DFD0, widened as fashion needs. Fixed-colour details (embroidery, metal, gems, trims) should come from this family, so they look right whatever colour the player picks for the fabric.

**Readability at phone size:** a Keeper appears as small as 96 px tall (the outfit rail) and as large as 260 px (the starting-look cards).
- Each outfit needs a **distinct silhouette or neckline**, not only a different texture: collar shape, shoulder line, a strap or a cape edge.
- Test against the existing three at 96 px: a stranger should be able to tell all eight apart.

## Technical requirements (must match B3f)

Full contract: KEEPER_V3_ART_PIPELINE.md. The essentials:

**Canvas:** 512×640 RGBA, the same bust pose and anchors as the B3f bases (neck at 256,500; shoulders at 256,555). Transparent everywhere except the garment.

**Fit:** each outfit must sit correctly on all four bases: `keeper_bust_v1`, `keeper_bust_b3_round`, `keeper_bust_b3f_heart`, `keeper_bust_b3f_tapered`. Check each one.

**Outfit layers**, following B3f's own clothing:

| Layer | Order | Content |
|---|---|---|
| `<id>_back_color` | 18 | Garment behind the neck and shoulders (inside a collar, the back of a cape). Grayscale, recolourable |
| `<id>_back_detail` | 18.1 | Fixed-colour detail on the back piece (optional) |
| `<id>_front_color` | 54 | The main garment in front, above the neck skin. Grayscale, recolourable |
| `<id>_front_detail` | 54.1 | Fixed-colour ink, trims, embroidery, metal, prints |

**Recolouring:** the main fabric is recoloured by the player (`cloth_primary`, `"tint": "ramp"`).
- Paint it as **neutral grey only** (chroma under 0.09). Mid-grey (0.5) becomes exactly the chosen colour; darker greys become plum-tinted shadow; lighter greys become highlight. Paint the lit surface around mid-grey.
- **Everything that must keep its own colour goes on the detail layer:** line art, embroidery, lace, buttons, metal, a second fabric colour.
- **Make sure the outfit reads in any colour.** Looks dress it in colours as different as frog-glow green, tidepool teal, rose quartz, midnight ink and candlelight gold.

**Leave room for jewellery:** chokers, necklaces and earrings draw above the outfit, around order 95. Keep the throat and collarbone area readable rather than covered by a high, busy collar, or make sure a choker still sits on top sensibly.

**Long hair** draws in front of the shoulders. Avoid putting a key detail exactly where long front hair falls.

**Backgrounds:** one opaque layer `<id>_painting.png` at order 0, untinted, filling the whole 512×640 canvas.
- Keep the centre third quieter and lower in contrast, so the face reads.
- Most detail and light should sit around the edges and behind the shoulders.

**File layout:** layers go in `assets/keepers/pilot-v3/b3f/<slot>/` (or the art branch's current production folder), with manifest entries, role `color`, `detail` or `background`, and review status `candidate`. IDs are lowercase `[a-z0-9_]`.

## Review before handing over

- A contact sheet with each new outfit on all four bases, plus a 96 px strip showing all eight outfits side by side.
- Each outfit recoloured in at least three very different colours (for example frog-glow green, rose quartz and midnight ink).
- Each background behind a default Keeper at full size and at 96 px.
- The art validator passes (`tools/keeper_pack_check.gd`).

The developer reviews and approves the art. Nothing ships in the game until it has been approved and the candidate check says READY (KEEPER_ART_INTEGRATION.md §8).

## What happens on the game side

When the art arrives, the game side (Claude) will:
- point each collection's two wardrobe looks at its signature outfit;
- spread the looks across the backgrounds;
- update the default Keeper;
- reset the test profiles (playtest and QA only; the main save has no Keepers);
- run the candidate check and a phone pass.

No save migration is needed, as long as the painted set ships before the gift (KEEPER_ID_MIGRATION_PLAN.md, December 9 update).
