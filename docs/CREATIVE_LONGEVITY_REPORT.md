# Creative play beyond completion, and a pipeline for the remaining tales

December 10, 2026 · `feat/keepers-atelier`, after Playtest 41 (`991022c`)

Made and checked on the desktop, then walked through by machine on the Moto G
as Playtests 42 to 44 the same day (ANDROID_QA.md). **Nobody has played any of
this yet**, so nothing below claims that it is enjoyable.

## 1. What a finished player can now do

| In the game | What it is |
|---|---|
| **Pages & ideas** (Atelier) | 24 sketchbook pages that gather Keepers under any heading. 28 ideas to begin one, from colours, the island and its friends. They are prompts: nothing is judged, ticked off or rewarded |
| **Several looks for one Keeper** | Up to six each, 96 in all, seen side by side and worn again without losing the one being worn |
| **A larger rail, and rooms with their portrait** | 24 outfits (was 12). 12 kept rooms (was 6), each remembering its light *and* who hung on the wall |
| **Tell it again** (Memories) | A finished tale can be told another way. Nothing is spent, nothing is given twice, and the first memory stays unless the player chooses the new one |
| **Sit with a friend a while** | Any friend, any place, any light. No goal and no timer |

There is no daily task, streak, prestige or new currency. Old saves open as
they were; nothing owned by a player changed or moved.

Fixed on the way: Keepers' names could not be seen in the picture library of
Playtest 41.

Pictures (desktop simulation): [creative play](art-review/creative/creative-play.png).

## 2. Long creative evenings, played by machine

Two new tests play the game the way different people might.

**`tests/idle_hands_review.gd`** lets seven players loose on the game's own
visible buttons: one makes Keepers, one changes clothes, one rearranges, one
begins every tale, one revisits memories, one ignores progress, one is new.
They type odd names, go back, put the phone away mid-sentence and come back.
After every press it checks that the save is sound, nothing owned has been
lost, there is something to press, and no words or buttons have gone missing.

**`tests/creative_evenings_test.gd`** plays evenings with a purpose: three
tales told at once in scraps, with the game closed between sentences; 64
Keepers; somebody removed while they hang on the wall, sit on a page and are
remembered in a tale; 300 evenings of only dressing up.

Forty-two of the first kind (seven players, six seeds, 900 presses each):
37,800 presses, 4.9 million checks, no failure and no script error. The
second kind passes its 243 checks.

| Found | What was done |
|---|---|
| With all 64 places taken, "Create a Keeper" still opened the editor and refused only at the end | It now says so first, and what else is possible |
| Choosing whom to bring to a tale drew every Keeper at once (64 portraits, 109 ms on the desktop) | Only those on the screen are drawn (30 ms) |
| Closing the game in the instant after "Save as a picture" was a script error | It stops quietly. Nothing was ever half-written |
| Saving a picture measured the screen instead of the picture, with an engine warning | It uses the picture's own size |

Limits nobody should meet in a normal evening, and what is said at each: 64
Keepers, 24 outfits, 24 pages, 96 looks, 12 rooms. All were reached on
purpose; each refuses kindly and keeps what is there. None was raised further,
because no player came near one by wandering.

## 3. Workshop: six prototypes outside the game

[PROTOTYPES.md](PROTOTYPES.md) has what each showed, its limits and its cost.
They have their own save and are excluded from every build. **None is a story
and none is approved.**

- Hex: four elements, two at a time, and what they do together
  ([pictures](art-review/prototypes/hex-experiments.png)).
- Morel's garden, Wisp's reflections, Selene's moon, Cinder's nook, Nyx's
  constellation ([pictures](art-review/prototypes/five-adventures.png)).

Worth taking further first, in my judgement: **Nyx**, then **Hex**. None is
needed before December 20. How they feel under a finger, and how they run on
the Moto G, is unknown.

## 4. Tools for whoever makes the next tale

| For | Use | Read |
|---|---|---|
| Seeing a tale from any part, with any save | `python tools/tale_preview.py` | [TALE_AUTHORING.md](TALE_AUTHORING.md) |
| Finding dead ends, forgotten answers, lines for the wrong friend | `tests/tale_lint_test.gd`, or `tale_preview.py report` | the same |
| Writing in a friend's voice | [docs/characters](characters/README.md): eight friends and how they know each other, each statement marked approved, in the game, provisional or undecided | [WORLD_GUIDE.md](WORLD_GUIDE.md) |
| Checking layered artwork before it is installed | `python tools/layer_kit.py check FOLDER --kit KIT` | [LAYER_KIT.md](LAYER_KIT.md) |
| Button's table, piece by piece | `docs/tales/kits/button_table.json`, ten files | [BUTTON_ART_SPEC.md](tales/BUTTON_ART_SPEC.md) |

Consistency today: the three tales have no errors and no warnings. Button can
be told 3,888 ways, Hex 3 and Velvet 4.

## 5. Approved, provisional, proposed

**Approved by the developer**
- Button's whole narrative (*A Table for Two*), unchanged here.
- The eight recommendations of the Atelier audit, and the S26 Ultra adjustments.
- The painted raster direction for Keepers (the paintings themselves still
  need approval).

**Provisional: in the game, not yet judged by the developer**
- The 28 sketchbook ideas, and the words of Pages, Looks, Tell it again and
  Sit with a friend.
- Hex's and Velvet's present tales.
- All portrait art (v1), the Wanderings paintings, and Button's table as
  shown today, which is a placeholder.
- Friends' everyday lines, and their feelings about each other where the
  character documents say *provisional*.

**Proposed: not in the game**
- All six prototypes.
- Rewrites H1, H2 (Hex) and V1 to V3 (Velvet); the five tale briefs.
- Progression proposals P1, P2 and P5.
- Version 1.0.0, code 100, and the way the gift is handed over.

**Deliberately absent:** the tribute and the cockatiel, until each is approved
on its own.

## 6. Decisions for the developer, most important first

1. **Back up the signing key** to a separate medium. Without it one lost
   computer means no update can ever reach the gift.
2. **Are the five other tales wanted before December 20?** My advice is no:
   finish Codex's art, the phone checks and one human evening first.
3. **Button's table composition**, so its ten pieces can be painted. The check
   for them is ready.
4. **Hex:** does curiosity replace "entirely intentional", or sit beside it?
   Every other Hex decision waits for this one.
5. **Velvet:** proposals V1 to V3, and one word: is it "she" everywhere? Two
   old lines say *their* and *them*. (One line calls Wisp "they".)
6. **The sketchbook ideas:** read the 28 (`content/prompts.json`) and strike
   any that do not sound right. Each is one line to change.
7. **Which prototype goes on**, if any.
8. The Wanderings paintings.
9. How the gift is handed over, and the version it ships as.
10. Registering as an Android developer (free, limited) before updates in
    2027, and one installation on a real Galaxy before Christmas.
11. Smaller: may anything but Keepers hang in a frame; a sleeping Cinder
    picture; P1, P2, P5.

## 7. Validation

| Evidence | Result |
|---|---|
| Full suite (`tools/run_checks.ps1`) on `6fd0071` | Passed, with no engine error in the log. The pass is stamped for exactly these files |
| Long creative evenings | Section 2 |
| The three tales, read by the checker | No errors, no warnings |
| The layered artwork check | Finds both known faults of the placeholder table |
| Screens looked at | Desktop simulation at the Moto G's size, some at the S26 Ultra's |
| On the Moto G, Playtests 42 to 44 | The new features work by touch and survive a forced close. Six small faults found and fixed. All six corrections confirmed on the phone. The Keeper editor now takes 282 to 296 MiB, and 320 with Surprise me open (the limit set is 320) |
| Full suite on `a963ac0`, with two later editor fixes | Passed. Playtest 44 is built from it and is on the phone |
| By a person | **Nothing** |

## 8. Still missing

- **Phone:** nothing of the list; memory again when the painted art arrives.
- **People:** whether somebody who has finished everything wants to come back.
  No test here can say.
