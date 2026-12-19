# Morel's garden: how it will be built (prepared December 15, 2026)

> **December 19: built.** The authorized narrative (MB-0002) is in: [the script](MOREL_THE_GARDEN_THAT_DREAMED.md), `morel_garden` and `morel_dream_habitat` in content/tales.json, the note `morel_dream_garden` in content/wanderings.json. The stage ids, arrangement keys and the rule that shelter alone decides what grows are now in saves: changing any of them needs an edition or a migration. Tests: `tests/garden_test.gd`, on the package's own matrix (`tests/fixtures/morel_27_arrangements.txt`).
>
> Where the package and the game differ: growth is `growth`/`grown` in the content rather than a separate sidecar; options that draw nothing are `bare` rather than `empty.png`; the return copy sits in `redesign`; "Tell it again", which every tale has, is there too and never replaces the first garden. Going back to the first arrangement is choosing its three options again, as the script has it; there is no button for it.
>
> Faults found and fixed on the way: an open redesign leaked into the memory's pictures, lines and afterwords; "Tell it again, remember it this way" would have replaced the first garden and dropped the living one; a changed draft could be kept without being previewed; a double tap on naming ran on and finished the tale.
>
> The art package's `empty.png` was left out: the game has had options that draw nothing (`bare`) since Velvet. The sections below are the December 15 plan.

**Status: architecture prepared and tested; no Morel narrative or art in the game.** The milestone says to wait for the approved narrative before building the full tale, and not to lock provisional art or story. This page sets out what Morel's garden needs and which existing parts provide it. It also covers the one new part already built and tested, and what is still to come.

## What the milestone asks for, and where each part comes from

| Planned | Built from | State |
|---|---|---|
| 3 foundations × 3 shelters × 3 companion elements (about 27 arrangements) | An **arrangement scene** with three categories, as Button's table has (`scenes` in content/tales.json). It works with full-frame layers, or with a `canvas` and placed pieces with contact shadows, as Velvet's masks do | Exists. Needs art and lines |
| A preview of every arrangement | The scene picture (`MoonTalesView.picture`), which redraws after every choice | Exists |
| Redesign at any time, with preview, confirm and cancel; cancelling never overwrites; unlimited | **`redesign`** (new, below) | **Built and tested** (`tests/redesign_test.gd`, 45 checks). The button and dialog wait for Morel's lines |
| The Journal keeps the original memory, whatever the garden becomes | The memory shows `done[id].scenes`, which a redesign never writes. The garden as it stands is stored apart, in `done[id].current` | **Built and tested** |
| 3 cultivation interactions, 3 deterministic outcomes | Hex's workbench pattern: a choice of method that always gives the same named result for the same inputs, with no chance and no better or worse. Alternatively a `choose` stage whose answers lead to `effects` | Exists. A thin choice of which is best once the narrative says what "cultivating" looks like |
| 4 growth phases | Beat `picture`s in a conversation, one per phase (no timer), or scene `effects` | Exists |
| Optional naming | A `names` question ("write": true, 1–40 letters, or offered names), as Hex's discovery has | Exists |
| Permanent access | The finished tale's card. `practice` gives a scene without stakes; `redesign` gives a lasting one | Exists. A card button for `redesign` comes with the dialog |
| No timers, watering, deterioration, consumption, death or farming | Nothing in tales is timed, counted or spent. `redesign` gives and takes nothing | Holds by construction. The tests check that nothing outside `tales` changes |
| No duplicate rewards | Rewards come only from `finish`, once. A redesign never calls it | Tested |
| No invented historical choices | An older record with no `current` shows what was made. Nothing is guessed | Tested |

## The new part: `redesign`

A tale may declare `"redesign": {"scene": "<one of its own arrange scenes>"}`. The validator refuses any other scene, any extra key, and a scene that is also the tale's practice scene. Once the tale is finished, `MoonTales` offers:

- `remembered_arrangement(id)`: as it was made. This is what the memory shows, for ever.
- `current_arrangement(id)`: the last confirmed redesign, or else as it was made.
- `begin_redesign(id)`: a draft, copied from what stands now. While it lasts, `arrange` changes only the draft and `selection` shows it, so the existing arrangement dialog and picture work unchanged.
- `confirm_redesign(id)`: the draft becomes what stands now. The caller saves. Confirming with no change writes nothing.
- `cancel_redesign(id)`: the draft is dropped. Closing the game mid-redesign does the same, because a draft is never saved.
- `scene_layers(id, scene, arrangement)`: draws any arrangement, so the garden and the memory can be shown side by side.

**Saves:** this is the one schema addition. `done[id].current` holds `{<scene>: arrangement}`, and only for a tale that has `redesign`. It must sit beside the remembered arrangement and is validated like it. Records without it, which is every record today, are unchanged and valid. No game content uses `redesign` yet, so no save written today contains `current`.

## Still to do, once the narrative is approved

1. Morel's tale in content/tales.json: lines, stages, the arrangement scene and its `redesign`.
2. A "Tend the garden" button on the finished card that opens the arrangement dialog on `begin_redesign`. Its **Keep it** button calls `confirm_redesign` and saves. **Leave it as it was** calls `cancel_redesign`. Back or closing also cancels. The garden should be drawn from `current_arrangement`, and the Journal's memory from what was made.
3. The art, through `tools/integrate_prepared_art.py` and the selection file, as for Hex and Velvet.
4. Tests in the manner of `tests/velvet_occasion_test.gd`: every line against the approved document, every combination drawn, redesign on screen, reopen, Android.

A general garden engine is deliberately avoided. A garden is an arrangement scene that can be redesigned.
