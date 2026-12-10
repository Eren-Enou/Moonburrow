# Button — A Place at the Table: answers to the artwork questionnaire

December 9, 2026. Read from the code on `feat/keepers-atelier` and the approved narrative. Nothing about the tale was changed to write this.

**Labels.** *Established*: the game or the approved narrative says so today. *Not established*: nobody has decided; the answer is a suggestion. *Needs code*: not possible today without a small change.

**Read with:** the complete approved narrative, [BUTTON_A_PLACE_AT_THE_TABLE.md](BUTTON_A_PLACE_AT_THE_TABLE.md) (in the reference pack as `01-NARRATIVE.md`). It is the authority; nothing here replaces it. This file supersedes BUTTON_ART_SPEC.md wherever the two differ (production size and background colour).

## The short version

- The picture is **one 16:10 frame built from four stacked full-frame layers**: base, tablecloth, tea set, centerpiece. The player changes the last three with buttons under the picture. All 27 combinations are allowed.
- **Master and production size: 1280 × 800.** On the Galaxy S26 Ultra it is drawn at about 1067 × 667 pixels, on the Moto G at 533 × 333.
- **Ten files are required.** Everything else is optional.
- **Button and the Keeper are not in the picture.** Button's approved portrait is shown just above it.
- **Two things the painting must solve** that the placeholder does not: the teapot must not crowd the centerpiece, and celestial porcelain must stay visible on midnight blue.
- **Start with one flattened painting** of the default table (rose velvet, wildflower porcelain, little lantern). Separate layers only after that is approved.

---

## 1. Narrative and character

**Complete narrative:** `01-NARRATIVE.md`, all five acts, every choice and reply, the conclusion and Button's later lines. The game uses its words as written. The few words added for the interface (button labels, short titles, memory lines) are listed in [BUTTON_IMPLEMENTATION_NOTES.md](BUTTON_IMPLEMENTATION_NOTES.md) and still await review; none affects the art.

**Button**

| | |
|---|---|
| Who | A small cream rabbit. "The little curator of ordinary pleasures" |
| Appearance (*established*, painted) | Plush round body; very large upright ears with dusty-rose insides; warm brown eyes; rosy cheeks; a stitched dusty-rose bow with a brass button at the neck; two buttons on one ear; a stitched rose patch with a button on the flank |
| Personality | Meticulous, hospitable, sentimental about ordinary objects, gently humorous, quietly affectionate |
| Habits | Counts things more than necessary. Has preferred spoons. Tells good cups from particularly good cups. Straightens corners and cushions. Saves buttons |
| Not | Anxious, compulsive, lonely, submissive or desperate for approval. Tidiness is a pleasure, not a worry |
| With the Keeper | A friend who seeks the Keeper's company, and likes doing things beside them as much as for them |
| Physical size | *Not established in words.* In the room painting Button is about a fifth of the room's width, sits on the floor, and uses a cushion as a seat. So: a small-animal size, for whom a low table is table height |
| Pronouns | The narrative never uses one for Button. Please keep "Button" in captions and notes |

**Artwork:** `assets/familiars/button-painted-v1.png` (1254 × 1254, transparent). It is the only painting of Button, used everywhere. Approved for development on December 7; final release approval is still open, as for all art in the game.

**Where:** inside the burrow, the Keeper's own home ("you already live here"). Button "pulls a small table into place"; moonlight crosses the floor and "the lanterns glow". The narrative names no particular corner.

**What Button has collected or prepared**

| Object | Where the story mentions it | In the art? |
|---|---|---|
| **The small table** | Act III, "pulls a small table into place" | **Required** (base) |
| **Cloths, tea sets, centerpieces** | Act III, from the little cupboard | **Required** (the nine options) |
| **Two cups**, handles turned "toward their respective seats" | Act IV | **Required**: every tea set needs two settings with the handles turned that way |
| **A slightly crooked moon** on a cup | Button's line for celestial porcelain | **Required** in that set |
| Flowers turned so "you can see the prettiest ones" | Button's line for the wildflowers | **Required**: best blooms face the viewer |
| Two folded napkins | Acts I and III. Button reaches for one "and leaves it exactly where it is" | Recommended, one by each setting (Decision 4) |
| Button's cushion | Acts I and IV, "I've even put aside a cushion for myself" | Recommended, empty, part of the base (Decision 3) |
| The blue cup, found "sitting on a stone all by itself"; a saucer from beneath a fern; a teaspoon from tree roots | Act IV, the cupboard story | Recommended in **mismatched china**, where they belong most naturally (Decision 5) |
| The little cupboard | Acts III and IV | Optional picture |
| Old recipe page, curled corners, a small floury pawprint; two very different spoons | Act II | Optional picture |
| The list; the teapot "with the good handle"; "the little plates" | Acts I and II | Words only |

## 2. Existing environment references

The pack holds the actual files (`references/`). The burrow painting is the one the game uses; its final approval, like all art here, is still open. Repository paths:

| Reference | File | Why |
|---|---|---|
| **Burrow interior, in use** | `assets/environments/burrow-painted-v2.png` (1189 × 1323) | The room the table stands in |
| Wooden shelves, small cabinet shape | `assets/decorations/potion_shelf-painted-v1.png` | The nearest thing to Button's cupboard |
| Lantern | `assets/decorations/cozy_lantern-painted-v1.png`, `star_lantern-painted-v1.png` | Button tends the cozy lantern in the game. The little lantern should look related, and smaller |
| Textiles | `assets/decorations/patchwork_rug-painted-v1.png`, `velvet_cushion-painted-v1.png`, `moss_cushion-painted-v1.png`, `black_lace_curtain-painted-v1.png` | How velvet, stitching, fringe and lace are painted |
| Handmade quality | `assets/decorations/rabbit_plush-painted-v1.png` | Button's own collection, Hearth |
| Porcelain | `assets/offerings/dreamcap_tea-painted-v1.png` | **The only cup and saucer in the game**: plum porcelain, ivory rim, gold stars |

- **No kitchen, dining, table or cupboard art exists.** This will be the first.
- **Existing room or new corner?** *Not established.* Suggested: a close view of the existing burrow, so the moonlit window or panelled wall is recognisable but soft behind the table. It need not match a spot in the room painting.
- **Do not paint the player's own treasures** (patchwork rug, velvet cushion, lanterns on the wall) as fixed scenery. Players choose those, and may not own them.
- **Preserve:** pointed Gothic arches and tracery; old dark wood in deep plum-brown; aged stone with ivy; black lace curtains with small gold stars and crescents; small pools of candlelight at the edges with cool silver moonlight in the middle; mushrooms and purple crystals only as small accents; fine dark plum ink contours over gouache texture.
- **Palette:** midnight `#201C2C`, deep plum `#362C44`, amethyst `#927BBF`, moss `#819B83`, dusty rose `#AC829E`, moon gold `#D6BA85`, ivory `#E9DFD0`.

**Orange, in the existing references.** Some lean orange: the clover biscuit, the ember truffle's gems, the tea, the candle flames and the cozy lantern's glow. Follow their brushwork, not their warmth. Light the table in champagne gold and ivory.

The style prompts used for Button and the burrow are in the pack (`references/ORIGINAL_PROMPTS.txt`).

## 3. Interactive tabletop composition

| Question | Answer |
|---|---|
| Button visible in the illustration? | *Established:* **no.** Button's portrait is shown just above it in the same dialog |
| The Keeper? | *Established:* **absent**; the view is implied to be theirs |
| Button's setting smaller? | *Not established* (Decision 2). Suggested: slightly smaller cup, same set, on the far side or to one side, with the Keeper's setting nearest the viewer |
| Button's seat? | *Established in words:* a cushion. Not drawn today. Suggested: an empty cushion at Button's side, in the base (Decision 3) |
| Viewpoint | *Established in the narrative's art handoff:* **slightly elevated three-quarter view**, not straight down |
| Restrictions on position | None in the code: an object appears where it is painted. But nothing may depend on which other options are chosen, so the three zones below should not collide |
| Hotspots on the picture? | **None.** The picture does not respond to touch. All choices are buttons below it |

**Where things sit in the placeholder** (1280 × 800 coordinates). These may be changed for the painted version, once, before any variants are made:

| Thing | Placeholder position | Advice |
|---|---|---|
| Table top | Ellipse centred on (640, 484), 800 wide × 248 high | A painted table can fill more of the frame; there is empty space above and at both sides |
| Teapot | Centred on (500, 444) | Overlaps the centerpiece. Move further left or make it smaller |
| Two cups | (784, 474) and (904, 494), side by side | Place them at two *seats* instead: one near, one far or to the side |
| Centerpiece | Standing at (640, 488), up to 120 tall | Keep a clear circle about 200 wide for all three |
| Treat (if chosen) | Not drawn today | Reserve a plate-sized space between the two settings |

Keep important objects inside the central 90% of the frame. On the journal card the whole picture is only 363 pixels wide on the Moto G, so large clear silhouettes matter more than fine pattern.

## 4. Technical specifications

| | |
|---|---|
| Aspect | **16:10** |
| Placeholder | Drawn at 640 × 400; imported at 1280 × 800 since today |
| **Production** | **1280 × 800** per layer (this replaces the earlier 960 × 600) |
| **Master** | **1280 × 800**, or 1536 × 960 if your tools prefer it. Both are exactly 16:10. The larger one is kept as the source and reduced once for the game. The extra detail would not be visible on either phone |
| Drawn size in the tale, the ending and the memory | **S26 Ultra: 1067 × 667 pixels** at full resolution, 800 × 500 at Samsung's 1080 × 2340 setting. **Moto G: 533 × 333** |
| Drawn size on the journal card | S26 Ultra 725 × 453. Moto G 363 × 227 |
| Cropped or stretched? | **Neither.** Scaled evenly and centred |
| Does the interface cover it? | No. Title and portrait above, reaction and buttons below. On first opening, the cupboard's text stands above the picture, so its lower part may need a small scroll |
| What is behind it | Near-black `#0A0812` in the tale; plum `#362C44` on the journal card. An opaque base with its own surroundings hides both, and is recommended |
| Format | PNG, 8-bit RGBA, sRGB, straight alpha (not premultiplied). The base may be opaque |
| Compression | Lossless. No GPU texture compression: it bands soft gouache gradients |
| File size | Aim under 1 MB for a transparent layer, under 2.5 MB for an opaque base |
| Memory | 1280 × 800 is 3.9 MiB per layer; about 16 MiB for a table of four, 20 with a treat. Only the chosen layers are loaded. Comfortable on both phones by calculation; to be measured on the Moto G |
| Same full frame for every layer? | **Yes, exactly.** Layers have no offsets: a smaller or trimmed file would be stretched out of place |

## 5. Layer compositing

```
order 0    base           table and surroundings          always
order 10   tablecloth     one of three
order 20   tea set        one of three
(order 25  shared treat   one of four                     optional, needs a small code change)
order 30   centerpiece    one of three
```

Each file is drawn over the last with ordinary transparency, same frame, same place.

| Question | Answer |
|---|---|
| Base with the whole room and a bare wooden table? | **Yes**, recommended |
| Cloths that cover the top and hang over the edges? | **Yes.** Paint the hanging part in the cloth layer, over the base's table edge and legs |
| One tea-set layer with both settings? | **Yes**, this is how it works: pot, both cups and saucers, plates |
| A separate treat layer? | **Possible, needs a small code change** (Decision 1) |
| An independent Button layer? | **Possible without code** as an always-present layer, at any order. Not recommended: Button would appear twice on one screen, and it would need a new pose |
| Contact shadows inside object layers? | **Yes.** Soft, translucent, close to the object, so they suit every cloth |
| Localised glow from the lantern? | **Yes**, painted into its own layer as a soft translucent champagne tint. It tints what is beneath; it does not brighten it |
| Limits | Ordinary blending only. No masks, no clipping, no additive light, no shadows that change with the cloth. An option may use **more than one file** at different orders (for example a cup in front of the centerpiece), if you say so |

**Differences between today and the proposed structure**

| Proposed | Today |
|---|---|
| Whole room in the base | Placeholder is a bare table on transparency. Swap only, no code |
| Treat layer | Not supported yet. Small change |
| Napkins and cushion | Not drawn. They fit in the tea sets and the base, no code |
| 1280 × 800 | Already in place for the placeholder |

## 6. Customisation

**The nine options are confirmed**, exactly as you list them:

| Tablecloth | Tea set | Centerpiece |
|---|---|---|
| **Rose velvet** (default) | **Wildflower porcelain** (default) | **Little lantern** (default) |
| Moss linen | Mismatched china | Wildflowers |
| Midnight blue | Celestial porcelain | Fallen star |

- **All 27 combinations:** supported and tested. **Independent:** yes. **Unlocks:** none.
- **Changes at once?** Yes, with Button's line for that option. There is no animation.
- **Kept?** Yes. Each tap is saved, an interrupted tale resumes with the same table, and the finished table stays in the ending and in "Remember it". "Remember it" is for looking; it does not offer rearranging.
- **Other requirements:** older test saves may hold retired options (gingham, lace, candles and others). They keep their placeholder drawings and need **no** new art. But they would be drawn over the new painted base, so the new table top should stay roughly where the old one is, or those few old tables will look misplaced. This affects test profiles only.

## 7. Recipes, treats and cupboard

- **Recipes:** the game's four existing treats. Button's old recipe page never names its dish; Button sets it aside and asks what to make.

| Treat | Made from | Finished art (exists) |
|---|---|---|
| Clover Biscuit | 1 Moonleaf | `assets/offerings/clover_biscuit-painted-v1.png` |
| Dreamcap Tea | 1 Duskmushroom, 1 Moonleaf Sprout | `assets/offerings/dreamcap_tea-painted-v1.png` |
| Ember Truffle | 1 Duskmushroom, 1 Crystal Shard | `assets/offerings/ember_truffle-painted-v1.png` |
| Midnight Macaron | 1 Silverleaf, 1 Duskmushroom | `assets/offerings/midnight_macaron-painted-v1.png` |

- **New ingredient or preparation art:** none needed. All ingredients are painted, and cooking happens on the existing Craft page.
- **Does the choice change the food on the table?** *Today, no.* The treat shared is remembered in words only. With Decision 1, yes.
- **Serving dish:** should be **independent of the tea set**. One plate used in all four treat files means four files instead of twelve. A quiet ivory plate with a thin champagne rim would suit all three sets. For Dreamcap Tea, a small covered pot or tin on the same plate avoids a third cup.
- **Recipe page:** purely illustrative. Today it is words only.
- **Cupboard:** not an interaction. Button opens it in the text, then the arranging begins. It needs **no** art. An optional single 16:10 painting could be shown: no layers, objects or icons.
- **Preparation and finished food both?** No.

## 8. Story progression

| Act | On screen today | Player does | Art needed | Reuse | New Button pose | Changes with choices |
|---|---|---|---|---|---|---|
| I. A Proper Invitation | Portrait and words | Picks one of three replies | None | Portrait | No | No |
| II. A Little Something | Portrait and words; Craft page; journal card | Picks a treat, makes it, gives it | None. *Optional:* recipe page | Portrait, treat paintings | No | Words only |
| **III. Making Things Lovely** | Portrait, **the table**, buttons | Chooses cloth, tea set, centerpiece | **Base + 9 options** | Portrait | No | **Yes, at once** |
| IV. A Cup for Two | Portrait and words in the conversation. The table is on the journal card behind it | Picks one of three moments | None new | Act III's table | No | Card shows the player's table |
| **V. The Good Cups** | Portrait, words, **the player's table** | Reads; returns | None new | Act III's table | No | Yes, their own table |
| Remember it | Portrait, **the table**, memories | Looks back | None new | Act III's table | No | Yes, their own table |

- **Opening, transition or closing paintings:** none required. The ending must show the player's own arrangement, so a fixed closing painting would be wrong for 26 tables in 27.
- **Crumbs, gathered cups and moved moonlight** in Act V are words only. The table is shown as the player set it.
- **Optional, for later:** the shared treat, the recipe page, the cupboard, other Button expressions.

## 9. Definitive asset inventory

Directory for all shipped files: `assets/tales/button_table/`. Master and production are both 1280 × 800 (or master 1536 × 960, reduced). **Nothing below exists yet as painted art;** the ten P1 files have placeholder drawings.

| Asset ID | Description | Narrative purpose | Act | Transparency | Order | Filename | Priority | Status |
|---|---|---|---|---|---|---|---|---|
| `table_composition` | One flattened painting of the default table | Approve the look before any layers | III | Opaque | not shipped | `reference_default.png` | **P0, first** | Missing |
| `table_base` | Bare wooden table, burrow surroundings, Button's empty cushion | "Pulls a small table into place" | III, V, memory | Opaque | 0 | `table_base.png` | **P1** | Placeholder |
| `cloth_rose_velvet` | Deep dusty-rose velvet, soft sheen, hand-finished edge | "Rather grand" | same | Transparent outside the cloth | 10 | `cloth_rose_velvet.png` | **P1** | Placeholder |
| `cloth_moss_linen` | Moss-green woven linen, folded creases | "Very forgiving of crumbs" | same | same | 10 | `cloth_moss_linen.png` | **P1** | Placeholder |
| `cloth_midnight_blue` | Midnight blue with tiny pale stars | "A little piece of the sky" | same | same | 10 | `cloth_midnight_blue.png` | **P1** | Placeholder |
| `tea_wildflower` | Ivory porcelain with painted wildflowers; pot, two settings, napkins | "These flowers never wilt" | same | Transparent, contact shadows | 20 | `tea_wildflower.png` | **P1** | Placeholder |
| `tea_mismatched` | Odd pieces that get along, one blue cup | "Very different adventures" | same | same | 20 | `tea_mismatched.png` | **P1** | Placeholder |
| `tea_celestial` | Celestial porcelain with a slightly crooked moon. **Pale or gold-rimmed enough to read on midnight blue** | "I've grown rather fond of it" | same | same | 20 | `tea_celestial.png` | **P1** | Placeholder |
| `centre_lantern` | Small antique lantern, champagne glow | "A little light makes everything feel more intentional" | same | Transparent, soft glow | 30 | `centre_lantern.png` | **P1** | Placeholder |
| `centre_flowers` | Wildflowers in a small found jug, best blooms forward | "So you can see the prettiest ones" | same | Transparent, contact shadow | 30 | `centre_flowers.png` | **P1** | Placeholder |
| `centre_fallen_star` | A small fallen star, resting like a guest | "Having a star over for tea" | same | Transparent, soft glow | 30 | `centre_fallen_star.png` | **P1** | Placeholder |
| `treat_clover_biscuit` | On the shared plate | The treat really shared | III, V, memory | Transparent, contact shadow | 25 | `treat_clover_biscuit.png` | P2, Decision 1 | Missing |
| `treat_dreamcap_tea` | same plate | same | same | same | 25 | `treat_dreamcap_tea.png` | P2, Decision 1 | Missing |
| `treat_ember_truffle` | same plate; garnet or rose gems rather than orange | same | same | same | 25 | `treat_ember_truffle.png` | P2, Decision 1 | Missing |
| `treat_midnight_macaron` | same plate | same | same | same | 25 | `treat_midnight_macaron.png` | P2, Decision 1 | Missing |
| `recipe_page` | Curled old page, floury pawprint, two different spoons | Act II's opening | II | Opaque | single picture | `recipe_page.png` | P3, Decision 6 | Missing |
| `cupboard` | Little cupboard, open: fabrics, chipped porcelain, candles | Act III's opening | III | Opaque | single picture | `cupboard.png` | P3, Decision 6 | Missing |
| `familiar_button` | Button's portrait | Every act | All | Transparent | above the picture | `assets/familiars/button-painted-v1.png` | — | **Exists** |

**Required to complete the adventure: the ten P1 files.** The ids after `cloth_`, `tea_` and `centre_` are permanent in the game's data.

The recipe page needs only a data entry. The cupboard would sit above the table picture on the same screen; today that screen shows only the table, so it needs a small code change.

## 10. Integration and validation

**Suggested order**
1. ChatGPT paints `reference_default.png`. The developer approves composition, light and scale.
2. ChatGPT paints the base: **the same painting with everything on the table removed**, bare wood showing.
3. ChatGPT paints each option as a **full painting in which only that one object differs** from the approved one. Image tools rarely produce exact alignment or true transparency on their own, and full paintings can be compared and cut out reliably.
4. Codex cuts the layers out, and Claude checks and integrates them.

**Delivery:** PNG files in `Moonburrow-Art-Inbox/button-table/` (the inbox folder beside the project), with the prompt and tool for each. Please never overwrite a delivered file; use `-v2`.

**For Codex:** separating objects from the full paintings; real alpha with clean edges and no coloured fringe; separating contact shadows and glows as translucent pixels; alignment to the base; reducing a larger master; provenance notes. On the art branch, not this one.

**How Claude checks**
1. Every file: PNG, RGBA, exactly 1280 × 800.
2. Every layer but the base has true transparency, with no painted checkerboard, background box or fringe.
3. Base + rose velvet + wildflower + lantern reproduces the approved painting.
4. **All 27 tables are rendered automatically** on one sheet, and the treats too if chosen: overlaps, floating objects, cut edges, and contrast. Celestial porcelain on midnight blue is checked by name. Failures are reported, not hidden.
5. Screens at each phone's real pixel size: possible today for both phones from the PC. Real photographs of the Moto G follow once it is charged.
6. Memory and smoothness measured on the Moto G.

**Before it is called production-final:** all of the above; the developer's approval of the 27-table sheet and the phone screens; the exact files recorded by their fingerprint, so a later change needs a new approval.

## 11. Decisions that need the developer

| # | Decision | Recommendation |
|---|---|---|
| 1 | Show the shared treat on the table (four files and a small code change)? | Yes, after the ten are approved. It makes the player's choice visible in the ending. Reserve its space from the start |
| 2 | Is Button's setting smaller? | Yes, slightly: same set, a smaller cup |
| 3 | Draw Button's empty cushion in the base? | Yes: plain, handmade, clearly Button's own |
| 4 | Napkins? | Yes, one by each setting, in the tea-set layers so they suit each set |
| 5 | Does the blue cup belong to mismatched china? | Yes. Button's line about it appears whichever set is chosen, and still reads well |
| 6 | Recipe page and cupboard pictures? | Later, if time allows before December 20 |
| 7 | Base with burrow surroundings, or the table alone? | With surroundings, softly painted, so every layer shares one light |
| 8 | Is the whole table moved or enlarged from the placeholder's position? | Yes: fill more of the frame, and settle it in the first painting |

**Noticed while preparing this; nothing changed:**
- The tale's reward light, Supper lamps, uses an orange-leaning glow (`#FFB060`). Given the wish to avoid orange, it could move toward champagne gold. One value; needs a yes.
- The give button read "Give a Ember Truffle"; since corrected to "an".

## 12. The reference pack

Made on the PC for handing to the art workspace: `.tools/button-art-pack/` and `.tools/button-art-pack.zip` (not in Git; every file in it is copied or rendered from this repository).

| In the pack | What |
|---|---|
| `00-ANSWERS.md`, `01-NARRATIVE.md` | This file and the approved narrative |
| `sheet-1-character-and-room.png` … `sheet-4-table-at-phone-size.png` | Four sheets that cover the essentials, if the art tool limits uploads |
| `references/` | The original paintings and the prompts behind them |
| `screens/s26-ultra/`, `screens/moto-g/` | Every step of the tale at each phone's real pixel size. **PC renders of the real game, not phone captures**; the space at the top is an estimated camera cutout |
| `placeholder/` | All 27 tables, and the current layers |
