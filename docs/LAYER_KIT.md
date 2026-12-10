# Layer kit: checking stacked, interchangeable artwork

For pictures built from layers the player can swap, such as [Button's table](tales/BUTTON_ART_SPEC.md). It answers the questions that used to take an afternoon with an image editor: does everything line up, is anything cut off, does every combination work, can it be read on the phone, and which exact files were approved.

It **reads** the art and never changes it. It does not decide whether a picture is good. (Keeper portraits have their own contract and their own checks: [ART_CONTRIBUTOR_GUIDE.md](ART_CONTRIBUTOR_GUIDE.md).)

## For the artist

When the layers are exported, put them in one folder and run:

```powershell
python tools/agent_session.py run --agent claude -- python tools/layer_kit.py check FOLDER --kit docs/tales/kits/button_table.json
```

Then open `.tools/layer-kit/index.html` in a browser. On one page it shows:

- what must be **mended**, and what a person should **look** at;
- a table to lay yourself, at the exact pixel sizes of the Galaxy S26 Ultra, the Moto G and the Moto G's journal card, with the safe area on request;
- every layer by name, on a checkerboard and on the game's own dark background;
- every combination, labelled (27 for the table).

Half a delivery is fine. It checks what is there and lists what is missing.

## What it checks

| Must be mended | Look at it |
|---|---|
| The wrong canvas size | Touches the edge of the frame, so may be cut off |
| No transparency, or a background left in | Close in colour to what is beneath it, and in which combinations |
| A checkerboard painted in | Mostly covered, or with something standing in front of it |
| An empty layer, or a file that is not a picture | A pale edge, as if cut from a white page |
| All layers shifted from the flattened reference | Does not add up to the flattened reference |
| An option the game has and the kit lacks, or the reverse | Options that stand in different places and would seem to jump |
| A file listed twice | The same picture delivered twice; a faint haze; changed since it was approved |

The right-hand column is measured, not judged. The limits were set against the placeholder table, whose two known faults it finds (celestial porcelain on midnight blue, the centrepiece against the teapot). Painted art may need them moved; they are named at the top of `tools/authoring/layer_kit.gd`.

## The kit

A small JSON file: the canvas, the flattened reference, the defaults, and each layer with its file, group, option, order and status. A group `base` is always drawn. An option may have several files with different orders. With `scene`, the kit is held against the game's own scene, so an id cannot drift.

```
python tools/layer_kit.py new SCENE docs/tales/kits/NAME.json    a list of files to paint, from a scene in content/tales.json
python tools/layer_kit.py scene SCENE                            the pictures the game has now
```

[`docs/tales/kits/button_table.json`](tales/kits/button_table.json) is ready: the ten files of the specification, under the specification's names. Nothing in it is approved, because nothing has been delivered.

## Approval

```
python tools/layer_kit.py approve KIT.json FOLDER FILE... --date 2026-12-14 --words "the developer's own words"
```

This writes the date, the words and the file's SHA-256 into the kit. **Only the developer approves; the command only records it.** If the file changes by one pixel, the next check says it needs approving again. A kit is READY only when it is sound and every picture in it is approved.

## From READY to the game

1. Copy the files to `assets/tales/<name>/` and point the scene's layers at them, in one commit. Ids stay the same.
2. `python tools/layer_kit.py scene SCENE` again, now on the game's own copy.
3. `python tools/tale_preview.py shots TALE` for the picture inside the tale.
4. On the phone: memory, and whether it reads at arm's length.

## What it does not do

- Extra layers that appear only for certain combinations (Hex's practice cauldron has five such effects) are not stacked. `tools/tale_scene_review_raster.gd` draws those.
- It does not know whether a shadow falls the right way, whether a cup stands *on* the cloth, or whether the light agrees. The page is there so that a person can see it quickly.
