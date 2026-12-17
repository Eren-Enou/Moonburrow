# Hex: the workbench and the notebook, art specification

> **December 15, 2026:** the prepared art (HEX-01, 02-V2, 05–16) is in the game. HEX-03 and HEX-17 are not, because they are blocked. See [docs/art_integration](../art_integration/README.md). Codex's registration (a 1280×960 bench) replaced the 1280×1024 frame described below.

> **December 17, 2026:** from Codex's Phase II, chosen by the developer: HEX-03 with fur over the hind pads (Hex's pose for "Investigate the unusual stone"), HEX-17-V2 reflowed so its decoration stays out of the writing (the notebook page, 1280×1600), and HEX-14A with a softened edge. The placeholder page is gone. Provisional, not final; see docs/art_integration.

For whoever paints *A Most Remarkable Accident*. The story and the direction are approved ([the document](HEX_A_MOST_REMARKABLE_ACCIDENT.md), "Artistic direction"); every picture still needs its own approval. Everything in the game now is a temporary shape, made to be replaced file by file, in any order.

**Paint eight files.** The six phenomena, all light that moves and all writing are drawn by the game.

![The temporary workbench](../art-review/hex/hex-adventure-moto-g.png)

## The files

Folder: `assets/tales/hex_workbench/`. PNG, sRGB, 8 bits a channel, straight (unpremultiplied) alpha, no colour profile needed. Sizes are exact.

| File | Size | Background | What it is | Priority |
|---|---|---|---|---|
| `workbench.png` | **1280 × 1024** | Solid, whole canvas | The empty bench, window, shelves, and the folded cloth with nothing on it | 1 |
| `stone.png` | **320 × 240** | Clear | The stone as it lies on the cloth, with its own contact shadow | 1 |
| `flame.png` | **288 × 336** | Clear | A little flame in its dish | 1 |
| `moonwater.png` | **288 × 336** | Clear | A vial of moonwater | 1 |
| `crystal.png` | **288 × 336** | Clear | A curious crystal | 1 |
| `moss.png` | **288 × 336** | Clear | A little cushion of moss | 1 |
| `notebook_page.png` | **1280 × 1600** | Solid, whole canvas | One open page, with nothing written on it | 1 |
| `stone_close.png` | **1280 × 960** | Clear | The same stone, near, for Act I | 2 (until then `stone.png` is used) |

Please also send one **flattened master** of the bench with the stone, the flame on the left and the moss on the right, at 1280 × 1024 or any exact multiple. It is never shipped; it is how we check that the layers land where they were painted. Agree on that picture first, and cut the layers from it afterwards.

## The bench

![Where everything goes](../art-review/hex/hex-workbench-guide.png)

Measured in the 1280 × 1024 canvas, from the top left.

| | Where |
|---|---|
| Stone | centred on **(640, 742)**: the file covers x 480 to 800, y 622 to 862 |
| Left place | centred on **(290, 722)**: x 146 to 434, y 554 to 890 |
| Right place | centred on **(990, 722)**: x 846 to 1134, y 554 to 890 |
| Where things stand | the foot of every specimen at about y **870** (y 316 in its own file); the stone's at y **836** (y 214 in its file) |
| The bench's back edge | about y **610**. Everything below it is clear work surface |
| Room for the effects | x **60 to 1220**, y **50 to 900**. They pass in front of the window and the shelves |
| Kept quiet | x 390 to 890, y 120 to 600: nothing bright or busy here but the window itself, or the lights will be lost against it. The shelves to either side may be full, but low in contrast |
| Edges | the whole picture is always shown, never cropped; on the smallest phone it is 485 units wide, about a third of a page |

- **The view:** level, very slightly from above, as if sitting at the bench with Hex. The same for every file.
- **A specimen stands on either side,** as the player likes, so one picture serves both places: paint it facing straight ahead, with its shadow directly beneath it, not to one side.
- **The cloth belongs to the bench.** The stone belongs to its own file, and sits on the cloth with a soft contact shadow.
- **No Hex in the picture.** Hex's portrait is beside the words. Their things are: shelves, notebooks, small glass vessels, collected objects labelled in ways only Hex follows. No readable writing.
- **Nothing that changes during the story:** no second notebook page, no signs of an earlier experiment on the work surface.

## The four specimens

Each must be told from the others by its outline alone, at **66 × 77 units** beside Hex's explanation and about 50 units on its button. Keep 10 clear pixels on every side.

| | Must have | Leave to the game |
|---|---|---|
| Flame | A small live flame, centred, its tip at about y 90, in an open brass dish | The warm light around it, and its flicker |
| Moonwater | A round vial with an open neck, its **mouth at about y 80**; water a little brighter than the room; a hint of a moon in it | Drops leaving the mouth, the cool light |
| Crystal | A cluster with one tall point and facets that catch light; amethyst to dusty lilac | Its faint glow |
| Moss | A low, round cushion on a small dish, its top at about y 150 and **a clear, soft surface** for things to grow out of | Every flower, stem and island |

## The stone

Unremarkable: smooth, dark, about as big as two paws, crossed by **one thin mineral vein that catches the moonlight**. Not glowing, no runes, no face. The game brightens it from its centre when it is whispered to, and draws rings around it when it is hummed to.

## The notebook page

![Where the writing goes](../art-review/hex/hex-notebook-guide.png)

- One page of warm parchment (near #DED4BE), seen flat and straight on, with its binding on the left.
- **Writing and picture go here:** x **165 to 1173**, y **104 to 1450**. Keep this area pale and nearly even: text in ink plum (#33283F) and amethyst (#5D4D70) is set on it, and must stay easy to read.
- Pressed leaves, scraps of fabric, pins, a little diagram: only outside that area, or very faint.
- **No lettering of any kind,** not even invented scribbles that look like words. What the player calls their discovery is written here by the game, in any language.
- The game places a small picture of their own bench near the top, about 730 pixels wide in the file's measure. A faint pinned corner or frame line for it is welcome only if it looks right without the picture too, since its height shifts a little with the length of the name.

## Light, and how things are layered

From back to front:

1. `workbench.png`
2. Soft light from what is on the bench (warm from the flame, cool from the moonwater, lilac from the crystal), and a wide glow for what is happening
3. Two specimens, then `stone.png`
4. The phenomenon itself
5. Nothing else; the words are below the picture, never on it

Painted light should be **moonlight only**: from the window, high and a little to the right, cool and low. Please do not paint the flame's light onto the bench or the shelves, because the flame is not always there. Overall the bench is a dim, warm-dark room (the temporary one averages about 22% brightness, and `--art` prints yours); if it is much lighter, the lights will not show.

### What the game draws

| | Silhouette | Where it begins and goes |
|---|---|---|
| The Rain of Little Lanterns | Blue drops, each with a gold light | From the vial's mouth, rising across the window. One floats higher |
| The Wandering Sparks | Six-pointed crystal stars; a ring when two meet | Out of the stone, then about the flame |
| The Hearthbloom | Open amber flowers on short stems | Out of the moss, one after another |
| The Moon's Echo | Thin bright ribbons with a wide, late reflection | Around the stone |
| The Floating Garden | Moss islands with roots and hanging drops | Up out of the moss, into the room |
| The Singing Meadow | Tall stems with three-bladed crystal flowers; rings as they sound | Out of the moss, up to about y 330 |

How each one moves, asked each of the three ways: [docs/art-review/hex](../art-review/hex/). With motion reduced in the settings, one still moment is shown.

**Optional later:** small painted sprites for a lantern drop (96 × 144), a spark (96 × 96), an amber flower (160 × 160), a moss island with roots (256 × 288) and a crystal flower (128 × 192), on clear backgrounds, centred. The game would move them as it moves the drawn ones. Not needed, and nothing waits for them.

## Importing

For every file (the same for all; Godot writes these into the `.import` file beside it):

| Setting | Value |
|---|---|
| Compress mode | Lossless |
| Mipmaps | **On** (the same picture is drawn small in the notebook and on buttons) |
| Fix alpha border | On |
| Premultiplied alpha | Off |
| Size limit | 0 |

(`tools/preflight.py` refuses a build where a file in this folder has no mipmaps, or where any other picture has them.)

In memory the bench and the page are about 7 and 11 MB with mipmaps, and the rest 2 MB together. The page is loaded only when it is shown.

## Trying your files

Put any of them, with the names above, in a folder of your own. This measures them and shows all six phenomena over them, and changes nothing in the game:

```powershell
python tools/tale_preview.py frames --art C:\path\to\your\folder --out C:\path\to\results
```

(An agent puts `python tools/agent_session.py run --agent NAME -- ` in front.)

## Integration checklist

Claude does these, once a file is approved.

- [ ] The developer has approved the file by name, and it is recorded here and in ASSET_MANIFEST.md
- [ ] `frames --art` finds nothing to look at
- [ ] The layers over `workbench.png` match the flattened master to the pixel
- [ ] The file is in `assets/tales/hex_workbench/`, with the import settings above and its `.import` committed
- [ ] Its path replaces the temporary one in `content/tales.json`: `experiments[singing_stone].bench.art`, `.stone`, `.page`, the four specimens' `art`; and the picture in Act I (`the_stone`, third beat) for `stone_close.png`
- [ ] If the painting puts the stone or a place somewhere slightly different, `stone_at`, `places` or the sizes are changed **there**, never in code
- [ ] `python tools/tale_preview.py report hex_spell` no longer counts it as a placeholder
- [ ] `tests/hex_stone_test.gd`, `tale_lint_test.gd` and the full suite pass
- [ ] All eighteen looked at on the Moto G's size and the S26 Ultra's: lights readable against the window and shelves, nothing cut off
- [ ] The notebook looked at with a short name, a 40-letter one, and one in another script
- [ ] The temporary file is kept until every file is replaced, then the folder is removed in one commit
- [ ] Looked at on the real phone by a person, in the Playtest app

| File | Painted | Approved | In the game |
|---|---|---|---|
| `workbench.png` | – | – | temporary |
| `stone.png` | – | – | temporary |
| `flame.png` | – | – | temporary |
| `moonwater.png` | – | – | temporary |
| `crystal.png` | – | – | temporary |
| `moss.png` | – | – | temporary |
| `notebook_page.png` | – | – | temporary |
| `stone_close.png` | – | – | `stone` is used |

Not in this list, and not started: Hex's own new portrait. It is approved by itself, later, and the story does not wait for it.
