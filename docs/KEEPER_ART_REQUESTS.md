# Keeper art requests

**December 11, 2026.** These requests come from the developer's look at Playtest 47 on the Moto G. The developer is generating the replacements for the old drawings. Codex can take any of these instead; the specifications are the same.

**What the app fixed on its own:** Gathered coils and Curtain locks (section 4). Five extra brows also come from the three painted ones (section 2). None of these need new art to be playable, but they are stopgaps.

## 1. How to make a piece

1. **Paint on the template.** Start from the matching picture in [paint-templates/](art-review/keeper-painted/paint-templates/), and paint the new piece in place, at its size. Don't move, resize or repaint the head, the face or the frame. Each template is the Oval head on flat grey, at **1024 × 1280**, the size of every layer in the game:

   | Template | For |
   |---|---|
   | `paint_clothing.png` | Outfits (no clothing, no hair) |
   | `paint_ears.png` | Ears (no ears, no hair; the grey shapes show where ears join) |
   | `paint_brows.png` | Brows (no brows, no hair) |
   | `paint_mouth.png` | Mouths (no mouth, no hair) |
   | `paint_hair.png` | Hairstyles (no hair) |
   | `heads.png` | The outlines of all four heads over one another: Oval white, Rounded yellow, Heart blue, Tapered pink. **Hair must cover every outline at the hairline and temples.** |
   | `placement.png` | Where each piece being replaced sits now, small |

   A backdrop needs no template: paint the whole 1024 × 1280 frame.
2. **Match the painted pieces:** the soft painted finish, with light from the upper left.
3. **Colour:** paint recolourable things in their natural colour; it doesn't matter which. The app turns them grey so the player's chosen colour shows. Recolourable things are the fabric of an outfit, ears (skin), mouths (lips) and brows (hair). Gold, embroidery, pins and other trim keep their own colour: say which parts those are.
4. **Hand over** the finished pictures, named by the IDs below, and say which folder they are in. Claude cuts each piece from its template (`tools/keeper_ingest.gd`), makes the grey version for recolouring, and adds it to the playtest catalogue under the same ID, so saved Keepers wear it at once.

## 2. More brows

There are three painted brows. The app now also draws each of them finer, higher or fuller, which gives eight in the playtest:

| Name | ID | Made from |
|---|---|---|
| Soft arch | `brows_soft` | painted |
| Straight brows | `brows_bold` | painted |
| Quizzical brows | `brows_playful` | painted |
| Fine arch | `brows_soft_fine` | Soft arch, thinner |
| High arch | `brows_soft_high` | Soft arch, taller |
| Fine straight | `brows_bold_fine` | Straight, thinner |
| Full brows | `brows_bold_full` | Straight, thicker and a little wider |
| Fine quizzical | `brows_playful_fine` | Quizzical, thinner |

These can only change size, not shape. **New shapes need painting.** Each request below is one picture with both brows, on `paint_brows.png`, in the brows' place and at about their present size. They are listed in priority order; the first four matter most.

| ID | Name | What it is |
|---|---|---|
| `brows_feathered` | Feathered | Soft, brushed-up hairs with a visible hair texture; natural and youthful |
| `brows_bushy` | Bushy | Thick, untamed and slightly uneven: a characterful, outdoorsy brow |
| `brows_angled` | Sharp arch | A defined angle at the peak, a tapered tail: elegant and a little dramatic |
| `brows_worried` | Gentle slant | Inner ends raised, sloping down outwards: soft, kind, a touch wistful |
| `brows_rounded` | Rounded | A smooth, even curve with no peak: open and friendly |
| `brows_slit` | Notched | Straight brows with one small shaved notch in one brow |
| `brows_tapered` | Tapered | Fuller at the inner end, fading to a fine tail |
| `brows_sparse` | Faint | Very light and sparse: for pale hair or a delicate face |

## 3. The six old drawings

**Done on December 21.** The developer painted all six on these templates (`docs/art-review/keeper_template_updates/`; `back_prism3.png` is the Prismatic daydream used, after two tries) and `tools/cut_developer_keeper_art.gd` cut them into the painted Atelier: [PAINTED_ATELIER_PLAYTEST.md](PAINTED_ATELIER_PLAYTEST.md). The separate lips-only painting was not needed: every lipstick mask in the set is its mouth's own lip layer, so Playful fangs' is too. The request stands below as it was made.

Paint them in this order; three of a new player's four first looks use at least one of them. Keep each ID exactly. `placement.png` shows them as they are now.

| | ID | Name | Template | What it is |
|---|---|---|---|---|
| 1 | `celestial_drape` | Celestial drape | `paint_clothing.png` | A soft draped mantle over a simple top, with a constellation embroidered along one edge and a small crescent clasp. Serene and elegant. Fabric recolours; embroidery and clasp keep their gold |
| 2 | `back_prism` | Prismatic daydream | none, whole frame | Soft pastel light breaking into colour, with bokeh or star specks. Bright but low in contrast, and quiet behind the head, so the face stays the focus |
| 3 | `mosswild_collar` | Mosswild collar | `paint_clothing.png` | A forager's moss-woven collar or short capelet over a loose shirt, with a leaf or mushroom pin and perhaps a satchel strap. Earthy, gently odd. Fabric recolours; moss, pin and strap keep their own colour |
| 4 | `back_moss` | Woodland dusk | none, whole frame | A quiet mossy wood at dusk: green, low contrast, nothing busy behind the face |
| 5 | `ears_elf` | Woodland ears | `paint_ears.png` | Long pointed ears, in the place of the round ones, sweeping up and back. Skin recolours. They must stay clear of the hair, so not too long: about as tall as the brow-to-chin distance at most |
| 6 | `mouth_fangs` | Playful fangs | `paint_mouth.png` | A friendly small smile showing two small points. Lips recolour; the teeth stay white. Also, separately: the lips alone as if wearing lipstick, with nothing else in the picture; Claude makes the lipstick layer from it |

## 4. Hair that did not fit, now placed by the app

A layer can now carry a `fit`, `[left, top, width, height]` in the frame's 512 × 640 units, which draws its picture in another place or size. The painting's file stays Codex's, byte for byte. Everything outside the frame is cut off.

- **Gathered coils** was painted narrower than all four heads, so skin showed at both temples. It is now drawn 22% wider and 8% taller about the head's centre.
- **Curtain locks** had their roots painted on the forehead, so they floated under any hairline higher than that: Moonwater, Copper Reverie, Rose Tousle, Hearth Layers, Dreamtide, Ribbon and Astral. They are now drawn 25% taller upwards from the tips, and behind a hairstyle's own front hair (order 99.5), so the roots tuck under it. They sit right with all 14 hairstyles. On a Keeper with no back hair they still float, which is expected.

**For the final package:** Codex can repaint these two to fit, or keep the same `fit` values (`tools/build_painted_candidate.py`, `FITS`). Either works; repainting the coils would keep them from looking slightly stretched.

**For future hair:** check against `heads.png` before handing over. Side locks and fringes need their roots tucked under the hairline of every hairstyle, not painted onto the forehead.
