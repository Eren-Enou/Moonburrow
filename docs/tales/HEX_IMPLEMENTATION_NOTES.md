# Hex: how the approved story became the game

> **December 15, 2026:** the prepared paintings are in. The bench is 1280×960, with the stone at (675, 650) and the specimens at (405, 582) and (930, 546). The six phenomena move their paintings, with the drawn shapes as fallback (`bench.painted`, `bench.mouths`, `bench.canvas`; TALE_AUTHORING.md). Hex's poses are shown in the conversations. HEX-03 and the notebook page (HEX-17) are still blocked, so the placeholder page stays. Where every file came from: [docs/art_integration](../art_integration/README.md). Provisional, not final.

> **December 17, 2026:** HEX-03 (paw fur), HEX-17-V2 (text-safe page) and the softened HEX-14A are in, from Codex's Phase II. The notebook page (`scripts/ui/notebook_page.gd`) now fits its writing to the painted page's clear parchment: first a smaller picture, then, only if needed, smaller writing (never below about 9 px). Checked for a 40-letter name and a Cyrillic one at 300–500 px wide (tests/painted_scenes_test.gd).

The authority is [HEX_A_MOST_REMARKABLE_ACCIDENT.md](HEX_A_MOST_REMARKABLE_ACCIDENT.md), kept exactly as the developer sent it. This page says where each part of it lives, what was decided while building it, and what still needs a person. Art: [HEX_ART_SPEC.md](HEX_ART_SPEC.md).

**State, December 11, 2026:** the whole adventure can be played, with temporary pictures. Automated checks pass; **nobody has played it yet**, on a phone or otherwise.

## Seeing it

```powershell
python tools/agent_session.py run --agent claude -- python tools/tale_preview.py read hex_spell --answers the_experiment=hearthbloom/call
```

`open hex_spell` opens it in a window for a person (any act, anyone home or away); `shots hex_spell` takes every screen; `frames` shows how each phenomenon moves. Pictures: [the adventure](../art-review/hex/hex-adventure-moto-g.png) · [all eighteen](../art-review/hex/).

## Where everything is

| In the document | In the game |
|---|---|
| Act I, The Stone That Sang | `the_stone`, a conversation; the stone's note is a beat's `cue` |
| Act II, A Few Curious Things | `curious_things`, titled with the approved journal objective; `specimens` shows the four with Hex's explanations |
| Act III, The Remarkable Experiment | `the_experiment`, a new stage type, `experiment` |
| Act IV, An Entry in the Notebook | `the_notebook`; the naming question has `names`, the page is a beat's `page` |
| Act V, Another Little Question | `another_question`, then the ending; `fading` lets the phenomenon go |
| Phenomena, methods, remarks | `experiments` in `content/tales.json`, one entry, `singing_stone` |
| Rules of the bench and of a name | `scripts/domain/tale_experiments.gd`, and "Experiments" in `scripts/domain/tales.gd` |
| The picture, the bench, the page | `scripts/ui/workbench_picture.gd`, `workbench_view.gd`, `notebook_page.gd` |
| Sounds | `assets/audio/tales/`, made by `tools/create_tale_sounds.py` from sine waves alone |

`tests/hex_stone_test.gd` compares every spoken line with the document, so a line changed in one place only is noticed. To change a line after playtesting: change both.

## Decisions made while building

- **The stone is asked three ways, and each looks different.** Whisper: fewer, smaller, slow to come, and the vein in the stone brightens. Hum: everything sways in one slow rhythm, with rings about the stone. Call: more, at once, with a flourish that settles. Method also makes the sound a little quieter or fuller. No microphone.
- **The first specimen placed gives way to a third.** A tap on one already there takes it back. Any change lets the last result fade; what was chosen to remember stays in sight below ("For the notebook: …").
- **"Remember this discovery" is the only thing that chooses.** "Open the notebook" appears once something is chosen, so the last thing tried is never taken by mistake.
- **Nothing is counted in sight.** The game knows how many times the stone was observed only to place two remarks (the first, and the third). There is no list of what has been seen.
- **Button's patience is remembered only if Button lives there;** otherwise it is the document's proposed "I had to use a different spoon." The same for "Unlike Button's carefully coordinated tableware".
- **A name is shown exactly as written:** 1 to 40 letters after trimming, any script or punctuation, never read as markup or as one of the game's own placeholders. Refused, kindly, with the other names one tap back: nothing written, more than one line, and invisible marks that turn writing around.
- **A finished story always has a name.** If the naming were ever passed by, the phenomenon's own name is kept; a record without one would be refused by the save rules.
- **Coming back afterwards** ("Visit Hex's workbench") sets out what was remembered, and neither saves nor offers to replace anything. Replacing the memory is what "Tell it again" is for, as in every tale.

## Older saves

The tale keeps its id, `hex_spell`, and its keepsakes. The story before this one, *An Unfinished Spell*, is now an **edition** of it: whole, in `editions`, and never offered to anybody new.

| The save holds | What happens |
|---|---|
| Never begun | The new story |
| Begun, at `clues`, `ingredient`, `brew` or `cast` | The story they began, to its own end, with the same keepsakes |
| Finished, without a discovery | That memory, its own name and ending, and the practice cauldron. "Hear the new story" tells the new one on paper; only choosing it at the end replaces the memory, and gives nothing again |
| Finished, with a discovery | The notebook page |

No version number changed: two optional entries were added (`benches` while it is under way, `discoveries` from the first choice on), and a save without them is as sound as before. Opening an older file writes nothing. An older **game** does not know the new entries and would refuse such a save, as with every addition; the store then keeps the file untouched.

## Words that are mine, for review

Everything spoken is the document's. These labels and links are not:

- The offer ("Hex is sitting beside a small collection of stones. One of them rests on a folded piece of cloth.") and "Sit with Hex".
- The parts' titles other than the approved objective: "Listen to the stone", "Try something with the stone", "Write it in Hex's notebook", "Another little question"; and the one-line hints.
- "What would you like to ask Hex?", above the three questions.
- On the page: "A little flame and a little cushion of moss." and "We whispered to it." / "We hummed to it, softly." / "We called to it."
- "Visit Hex's workbench" and the two lines that greet you there; "Join Hex at the workbench"; "For the notebook:"; the buttons about writing a name; "Hear the new story".

## For the developer

- **The keepsake note** still says the finished spell is kept under a cushion and hums. It was kept as instructed, and belongs to the older story. A suggestion only: "Hex keeps the stone on a folded piece of cloth, beside a page with room left underneath. It rings when nobody is listening."
- **The catalogue** still says "Chaotic apprentice magician"; a few Home lines match it. See [HEX.md](../characters/HEX.md), decisions.
- **Morel's line about watching the spell from behind a cushion** is now said only to people who remember that story.
- **On a real phone:** how the moving pictures perform, and how the seven sounds carry, have not been tried.

## Questions for a first human playtest

1. Is it clear, without being told, that two things go beside the stone?
2. Do people try more than one pair? Do any feel they got it wrong, or look for the best one?
3. Do whisper, hum and call look different enough to be worth choosing?
4. Is the moment of choosing what to remember clear, and does the name matter to them?
5. Does Hex read as curious and composed, and where does a line not sound right aloud?
6. Is Act I too slow, or pleasantly slow?
