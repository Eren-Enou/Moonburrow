# Velvet's tale: what is to be painted

For "An Occasion of Our Own" ([the document](VELVET_AN_OCCASION_OF_OUR_OWN.md), section 5; [how it is built](VELVET_IMPLEMENTATION_NOTES.md)). The document lists the assets and says not to generate or commission art from the gameplay work. This page only says what the game needs from each file.

> **December 15, 2026: the prepared art is in the game** (`assets/tales/velvet_mask/`, `assets/familiars/poses/velvet_*.png`; where each came from: [docs/art_integration](../art_integration/README.md)). Codex prepared the masks as **one picture per mask and colour** (18), each 640 × 320, placed at (320, 240) on a 1280 × 720 worktable, with gold embroidery painted in; ornaments are 160 × 160 at (560, 312) (raised on December 17 from 376, onto the bridge); every piece has its own contact shadow, full-frame. That is the fallback this page allowed ("fixed variants"), and the game now draws it (`by_color`, `at`, `canvas`: docs/tales/TALE_AUTHORING.md). The placeholders and their generator were removed. What follows is the original request, kept for the record; the sizes below are no longer the game's.

Each asset is approved by itself before it replaces its placeholder. Velvet's own portrait (`assets/familiars/velvet-painted-v1.png`, approved December 7 for development) stays until a replacement is approved.

## The worktable and the masks: one frame

Every layer of the scene `velvet_mask` shares one frame and is drawn full-frame, one on top of another, with no offsets.

- **Frame:** 1280 × 800 master, 16:10. The placeholders are 640 × 400 SVG; a painting at twice that size, in the same proportions, lines up.
- **Shown:** about 533 × 333 pixels at the dialog's width on the Moto G (250 units tall), and 220 units tall in the mirror and the masquerade. Small details, such as the ornament, must read at that size.
- **Format:** PNG (or WebP), transparent except for the object, under about 1 MB each. Import: lossless, no mipmaps, like the other tale pictures.

| Asset | File (keep the path, or point the layer at a new one) | Order | Notes |
|---|---|---|---|
| VELVET-05 Maskmaking worktable | `worktable.svg` (base) | 0 | Opaque. Fabrics, supplies, and a stand for the mask in the middle. **The invitation lies on the table** (Act I ends with Velvet putting it there; the closing scene puts it "beside the completed mask"). Leave the middle clear for the mask |
| VELVET-06A Moth mask | `mask_moth_fabric.svg` + `mask_moth_trim.svg` | 20, 30 | See "Fabric and trim" |
| VELVET-06B Rose mask | `mask_rose_fabric.svg` + `mask_rose_trim.svg` | 20, 30 | |
| VELVET-06C Crescent mask | `mask_crescent_fabric.svg` + `mask_crescent_trim.svg` | 20, 30 | |
| VELVET-07A Pearl ornament | `ornament_pearl.svg` | 40 | See "Ornaments" |
| VELVET-07B Amethyst ornament | `ornament_amethyst.svg` | 40 | |
| VELVET-07C Decorative rose ornament | `ornament_rose.svg` | 40 | |

### Fabric and trim

- **The fabric layer is painted in light greys and white.** The game *multiplies* it by the chosen colour: white becomes exactly the colour, darker greys give folds and shading. Anything that must keep its own colour (gold embroidery, lace, the eye rims) goes on the trim layer, which is never tinted. The document: "The selected color affects the primary fabric only. Decorative embroidery and trim remain part of the established mask artwork."
- **The six colours** are in `content/tales.json` (`velvet_mask`, `silhouette.colors`): Mulberry, Dusty rose, Midnight blue, Sage, Ivory, Charcoal. The painter may suggest new values; they are data, not art. Check the fabric against Ivory (lightest) and Charcoal (darkest): folds must still read.
- **Eye holes** are transparent in the fabric layer, so the worktable shows through.
- **The mask sits in the middle of the frame,** on the stand, at the same place and size in all three (the placeholders span about x 95 to 545 and y 100 to 265 in the 640 × 400 frame).

### Ornaments

- **One attachment point for all three masks:** the centre of the ornament is at **(320, 160)** in the 640 × 400 frame, **(640, 320)** in the 1280 × 800 master, between and just above the eyes. Every mask must have fabric there, at least 30 units around it, so any ornament sits on any mask. The document: "compatible ornament attachment points".
- About 30 to 50 units across (in 640 × 400), with its own small setting or leaves; untinted.
- "No ornament" draws nothing; there is no file for it.

## Pictures in the conversation

| Asset | Where | Size |
|---|---|---|
| VELVET-04 Forgotten masquerade invitation | `invitation.svg`, the first two beats of Act I | One opaque picture, 16:10, 1280 × 800 master, shown at the dialog's width, 220 units tall. Faded ribbons, botanical ornament, painted masquerade masks; the date, the place and the name are missing (no readable words are needed) |

## Velvet's portraits (VELVET-00 to 03)

The tale shows Velvet's familiar portrait at the top of each dialog, as every tale does. VELVET-00 (master reference), 01 (everyday companion), 02 (creative enthusiasm) and 03 (admiring the finished creation) need **no new place in the game** to be useful: 01 can replace the portrait when approved. Showing 02 at the worktable and 03 in the mirror would need a small addition (a picture of the familiar per stage), not built. Ask before it is.

## Checklist for each file

1. Approved by itself (art_approvals.json).
2. Same frame and placement as the layer it replaces; fabric in greys, trim and ornaments not.
3. Put at the placeholder's path (or the layer pointed at it), imported once (`Godot --headless --editor --quit`).
4. `python tools/tale_preview.py shots velvet_masquerade` and look at all 72 masks (`95_velvet_mask_01` to `09`).
5. `tests/velvet_occasion_test.gd` and the full suite.
