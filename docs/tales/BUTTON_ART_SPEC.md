# Button — A Place at the Table: tabletop art specification

> **December 15, 2026:** the painted table is in the game ([docs/art_integration](../art_integration/README.md)). The treats and Button's poses are not: the treats are unapproved candidates, and the poses are not yet prepared.

> **December 17, 2026:** Button's three poses are in (Codex's Phase II, from approved sources): welcoming at the invitation, standing for the treat and the table, and seated with tea from "Oh. Yes. Sitting down." to the end of "Sit down with Button". The treats are still not.

Answers to the art workspace's pre-production questions (December 9, 2026), from the code as it is on `feat/keepers-atelier`. **Established** means the game does this today. **Optional** means it would need approval (and sometimes a small code change). Narrative: BUTTON_A_PLACE_AT_THE_TABLE.md; mapping: BUTTON_IMPLEMENTATION_NOTES.md.

> **Updated December 9, evening.** The fuller [questionnaire answers](BUTTON_ART_ANSWERS.md) win wherever the two differ. Production size is now **1280 × 800**, not 960 × 600, because the primary phone draws the picture 1067 pixels wide.

## 1. Technical specification (summary)

| | |
|---|---|
| Frame | **16:10**, every layer the same full frame, no offsets. Placeholder: 640 × 400 |
| Master | **1280 × 800** recommended (kept in the art workspace, not shipped) |
| Production | **1280 × 800** PNG per layer, in `assets/tales/button_table/` (1.2× the largest on-screen size, on the S26 Ultra) |
| On screen (Moto G, 720 × 1600) | Tale dialog, ending, memory: **400 × 250 game units ≈ 533 × 333 pixels**. Journal card: 272 × 170 units ≈ 363 × 227 pixels |
| Scaling | Uniform, aspect kept, centred (letterboxed inside its row). **Never cropped or stretched.** The row is the dialog's full width; the picture is limited by its height |
| Overlap | None. The picture is a block in a scrolling dialog: Button's portrait and lines above, choice buttons below. Nothing is drawn over it |
| Format | PNG, RGBA, straight (unpremultiplied) alpha, sRGB. Lossless import, no mipmaps. Under ~1 MB per file |
| Layers today | Base (order 0) → tablecloth (10) → tea set (20) → centrepiece (30) |
| Button / Keeper | Not drawn in the scene. Button's painted portrait is shown above it in the dialog |

## 2. Existing visual references

Paths in the repository (attach these files to the art workspace; they are not reproduced here):

| Reference | File | Size |
|---|---|---|
| Button (approved painted portrait, used in every dialog) | `assets/familiars/button-painted-v1.png` | 1254 × 1254 |
| Burrow interior (live) | `assets/environments/burrow-painted-v2.png` | 1189 × 1323 |
| Burrow interior (earlier) | `assets/environments/burrow-painted-v1.png` | 1190 × 1322 |
| The four treats (painted, used in Craft) | `assets/offerings/{clover_biscuit,dreamcap_tea,ember_truffle,midnight_macaron}-painted-v1.png` | 1254 × 1254 each |
| Current placeholder table, all 27 compositions | `docs/art-review/button-table-27-placeholder.png` | |
| Phone screenshots of the tale | PC renders at both phones' sizes are in the reference pack (BUTTON_ART_ANSWERS.md §12). Real captures from the Moto G: `docs/art-review/button-table-phone-rose.png`, `-moss.png`, `-midnight.png` | 720 × 1600 |

- **Where:** the narrative says only "Button pulls a small table into place", inside the burrow. The scene is a close view of that table; it does not need to match a spot in the room painting. The room's floor treasures (rug, cushion) are the player's own and vary, so **do not paint a specific rug or cushion into the base**.
- **The table:** there is no table among the burrow's treasures. It is Button's own small table, brought out for the occasion ("pulls a small table into place"). Its look is an art decision.

## 3. Canvas and display

- **1280 × 800 as master:** yes. The game only needs every layer in one frame of one size; any 16:10 size works. Production is the same size; a larger 16:10 master would be reduced once.
- **Safe area:** the whole frame is always visible. But it is small: 533 × 333 pixels in the dialog, 363 × 227 on the journal card. Keep each object's silhouette readable at that size, keep important objects inside the central ~90% (the frame's edge meets the dialog background), and avoid detail finer than about 3 master pixels.
- **Background:** the dialog behind the picture is near-black (`#0A0812`), and plum (`#362C44`) on the journal card. An opaque base with its own surroundings is allowed and recommended, so the picture has one consistent light.

## 4. Layer compositing

```
row in the dialog (full width × 250 units)
└─ frame (16:10, scaled to fit, centred)
   ├─ order 0   base           table_base.png          (opaque allowed)
   ├─ order 10  tablecloth     cloth_<id>.png          (one of 3)
   ├─ order 20  tea set        tea_<id>.png            (one of 3)
   └─ order 30  centrepiece    centre_<id>.png         (one of 3)
   (optional) order 25 shared treat   treat_<recipe>.png (one of 4; see §6)
```

- **Identical frames and absolute positioning:** yes. Every file is the full frame; position comes from where the object is painted.
- **Several objects in one layer:** yes (both place settings, the pot and cups, in one tea-set file).
- **Interleaving:** an option may have **more than one file**, each with its own order. For example, a tea set at 20 with a saucer rim that should pass in front of the centrepiece at 35. Ask for this per object; the default is one file per option.
- **Shadows:** translucent contact shadows are fine inside each object's own layer (normal alpha blending). Keep them local to the object, so they are right on every cloth.
- **Glow:** a lantern or star may include its own soft, translucent glow in its layer. It is **normal blending**: it tints what is beneath, it does not add light. Additive light would be a small code change (not planned). A glow must not depend on what is beneath it, since there are 9 cloth/tea-set combinations under it.
- **Limits:** no masks or clipping between layers; no per-layer colour change in this tale (the approved cloths are their own colours). Memory: each 1280 × 800 layer is 3.9 MiB in memory; four drawn at once is about 16 MiB, to be measured on the test phone. Avoid partly transparent "matte" fringes: export straight alpha without a background colour.

## 5. Button's presence, and the Keeper's

- **Established:** Button is **not** drawn in the table scene; the dialog shows Button's painted portrait above it. There are no sitting, eating or drinking poses, and the narrative needs none ("Button's actions can be narration").
- The Keeper is **absent** from the picture; the view is implied to be theirs.
- **Scale:** the narrative has two cups "toward their respective seats", so the tea set should show **two place settings**: one for Button (a small rabbit-sized familiar) and one for the Keeper. Whether Button's is smaller is an art decision (Decision 3). The table should read as low and cosy, at a height a rabbit on a cushion can reach.
- **Optional, not planned:** Button seated at the table (a fourth character layer) would add art for every pose and is outside the approved scope.

## 6. Table customisation and treats

- **Established:** each category is chosen independently; all **27 combinations** are allowed and each is drawn at once when tapped. A tea set is a **complete set** (pot, two cups and saucers, any plates). No unlocks. Defaults (shown from the first moment): **rose velvet, wildflower porcelain, little lantern**.
- **Objects must not move between choices:** every tea set must sit in the same place on every cloth, and every centrepiece must fit with every tea set. Reserve zones (suggested): tea set on the left-centre and the right place setting; centrepiece in the middle; leave the front edge of the cloth visible for its fabric. The placeholder's teapot crowds the centrepiece, and its celestial set nearly disappears on midnight blue: the painted set must avoid both (§9 checks this).
- **Treats (narrative):** Clover Biscuit, Dreamcap Tea, Ember Truffle, Midnight Macaron (existing recipes; painted icons exist). **Established:** no treat is drawn on the table today.
- **Optional (Decision 4):** a treat layer (order 25) showing **the treat actually shared**. The shared treat is recorded before the table is set, so the mapping is safe; it is a small code change and four extra files. A separate treat selector is not allowed (it could contradict what was shared). If chosen: one shared serving plate, the same across tea sets, painted with the treat in each file. Tea, steam, jam or cream are part of that file, not separate layers. No before/after-eating variants (the crumbs are in the ending's text only).

## 7. Narrative progression

- **Where the picture appears (established):** Act III (the arrangement dialog, and the journal card while the table is being set); Act V (the ending, showing the final table); and **Remember it** afterwards. Acts I, II and IV have no picture.
- The table is never empty: it starts at the defaults and changes as the player chooses. There is no progressive decoration and no difference between preparation, customisation and the gathering.
- Button reacts **in words**, a line per choice, not visually. No animations or transitions: the picture redraws immediately.
- **Optional (Decision 5):** a recipe-page picture (Act II) and a cupboard picture (Act III), single 16:10 images in the existing `picture` field: no code needed, lower priority, not required.

## 8. Art inventory

| Priority | Asset id / file | Use | Size (master → production) | Transparency | Order |
|---|---|---|---|---|---|
| P1 | `table_base.png` | The table and close surroundings, no cloth | 1280×800 | Opaque allowed | 0 |
| P1 | `cloth_rose_velvet.png` | Tablecloth option `rose_velvet` | same | Transparent outside the cloth | 10 |
| P1 | `cloth_moss_linen.png` | `moss_linen` | same | same | 10 |
| P1 | `cloth_midnight_blue.png` | `midnight_blue` | same | same | 10 |
| P1 | `tea_wildflower.png` | Tea set `wildflower` (both settings) | same | same | 20 |
| P1 | `tea_mismatched.png` | `mismatched` | same | same | 20 |
| P1 | `tea_celestial.png` | `celestial` | same | same | 20 |
| P1 | `centre_lantern.png` | Centrepiece `lantern` | same | same, glow allowed | 30 |
| P1 | `centre_flowers.png` | `flowers` (Wildflowers) | same | same | 30 |
| P1 | `centre_fallen_star.png` | `fallen_star` | same | same, glow allowed | 30 |
| P1 | `reference_default.png` | **Flattened** default composition, for checking alignment (not shipped) | 1280×800 | Opaque | — |
| P3 (Decision 4) | `treat_clover_biscuit.png`, `treat_dreamcap_tea.png`, `treat_ember_truffle.png`, `treat_midnight_macaron.png` | The treat actually shared, on one serving plate | 1280×800 | Transparent | 25 |
| P3 (Decision 5) | `recipe_page.png`, `cupboard.png` | Supporting pictures | 1280×800 | Opaque | — |
| — | Button character art and expressions | None needed: the existing portrait is used | | | |
| — | Interface icons, decorative elements | None needed | | | |

Option ids (the part after `cloth_`, `tea_`, `centre_`) are permanent and match the data; filenames are free, but these names keep it obvious.

## 9. Production handoff

- **Directories:** masters stay in the art workspace (or the art inbox). Production files go to `res://assets/tales/button_table/` (new folder; the placeholders in `assets/tales/placeholder/button_table/` stay until the swap, then the scene's layer paths are pointed at the new files in one change).
- **Delivery:** the ten P1 layers plus the flattened `reference_default.png`, all at exactly the same size.
- **Checking it yourself:** [LAYER_KIT.md](../LAYER_KIT.md) does points 1 to 4 below in one command, and makes a page to try all 27 tables.
- **How Claude validates (before integrating):**
  1. Every file: PNG, RGBA, identical dimensions, 16:10.
  2. Every non-base layer has real transparency (checked from the alpha channel, not by eye), no opaque background or "checkerboard" painted in, and no partly transparent matte fringe.
  3. Stacking the default layers reproduces `reference_default.png` (alignment).
  4. All 27 compositions are rendered (`tools/tale_scene_review_raster.gd -- button_table OUT.png`) for overlap, clipping, contrast and readability. Any combination that fails is reported, not hidden.
  5. Phone screenshots of the arrangement, the ending and the memory at real size, and phone memory measured.
- **Decisions needing your approval:**
  1. Master and production 1280 × 800 (**settled** December 9 with the S26 Ultra adjustments).
  2. Opaque base with its own surroundings (recommended) or a transparent table on the dialog.
  3. Two place settings, and whether Button's is smaller.
  4. The shared-treat layer (four files and a small code change), or no treat on the table.
  5. The recipe-page and cupboard pictures, or none.
  6. The reserve zones in §6, or the art team's own layout (stated before painting variants).
