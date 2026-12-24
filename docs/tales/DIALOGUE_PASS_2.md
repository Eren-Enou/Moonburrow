# The second dialogue pass — integration record (December 23, 2026)

**What it is.** Astra's second editorial pass over the tales, approved by the developer for 1.0's
narrative polish as a bounded exception to the feature freeze. The developer approved **107
replacements**: Button 25, Hex 28, Velvet 36, Morel 2, Wisp 2, Cinder 7, Nyx 4, Selene 3. That
selection supersedes the editorial proposal's 147 numbered suggestions (with additional edits
148–165, each marked Adopt, Revise, Keep or Additional). Personalities and outcomes are unchanged; no
other line was rewritten.

**Authority.** [DIALOGUE_PASS_2.patch.json](DIALOGUE_PASS_2.patch.json) is the approved RFC 6902
patch, kept byte for byte: 107 `test` and `replace` pairs, all string values. The proposal document
(`Moonburrow-Editorial-Pass.md`, with every suggestion's reasoning) was delivered outside Git and is
not in the repository. The tale documents beside this one are kept as first approved, each with a
note pointing here.

## How it was applied

- Reviewed against `content/tales.json` blob `28a4e48`, which is the file at `f52d552` and `c556e29`
  on `feat/wisp-morel-integration`. The file had not changed since review (the art and gift branches
  hold the same blob), so there was nothing to reconcile. **All 107 test operations passed** before
  anything was written. No conflict was found and no line was invented.
- Counted by owner, the patch matches the approved counts exactly. Button's figure includes one table
  reaction (`/scenes/0`), Hex's the singing stone's four lines (`/experiments/0`) and Velvet's five
  worktable lines (`/scenes/2`).
- Only the 107 string tokens were rewritten in place (raw UTF-8, as the file is written), so the diff
  is 107 changed lines and nothing else. The result was checked to equal a standard RFC 6902
  application. Curly quotes and apostrophes are as the patch has them; lines the pass did not touch
  keep their straight apostrophes, so the file now mixes the two (as it already did).
- No edited line carried a `{token}`; identifiers, conditions, branches, retired and legacy content,
  and saved IDs are untouched. Saves keep choices, not words, so every older save reads the new
  lines.

## Continuity, read after applying

- **Button:** the invitation, the list, the recipe, the set table and the closing; Button gathers the
  cups, is glad the table wasn't ready, asks to come again and leaves the second cushion out.
- **Hex:** the notebook closes in Act IV; the stone rings as you leave, and Hex opens the notebook
  again. The workbench line still has its Button-home and Button-away forms.
- **Velvet:** invitation, ribbon, "two guests" and the masquerade's "Attendance: two" agree with the
  ending "Two guests. One mask." The pearl and the amethyst now have lines of their own (both were
  "Such a little detail…").
- **Morel:** "Will you watch this side?" agrees with the afterword about your side; the named and
  unnamed routes (name stage, memory) were not changed.
- **Wisp:** "I only caught the end of it." is answered by "I saw it start, I think." and "We might
  have seen a whole one between us."
- **Cinder:** the bare-wood ending answers the opening's foot on the bare floor; the fetched-quilt
  memory now says what happened.
- **Nyx:** the ordinary-evening memory stays in Nyx's first person, like the other memories.
- **Selene:** the reflection, the hourly label and "Give it a minute" fit the gallery's moving light.

## Tests changed with it

Expected text was changed only where the approved wording changed, each time to the new line at
the same place: Button in `tales_test` and `tale_expression_test`, Morel in `garden_test`, and
Cinder, Nyx, Selene and Velvet in their own tests. Negative checks were moved to the new wording
rather than left to pass on words that no longer exist: "the prompt is not said again" for Velvet,
and "no truffle afterword without a truffle" for Button.

`hex_stone_test` and `velvet_occasion_test` require every line to be the developer's approved words.
They now accept the original document **or** a replacement in the approved patch, and they first
check that the patch is present with all 107 lines. The new host test `tests/test_dialogue_pass.py`
holds the pass in place: 107 pairs of strings, every replacement exactly where the patch puts it,
counted per familiar as approved, and no token lost.

## Results

Headless on Windows, December 23, on the patched file. Before the new expectations, the unpatched
baseline passed every affected test.

- Tale framework 1193/0 and tale lint 254/0. Retelling 121/0, Keeper 46/0, Hex practice 25/0 and
  Journal 76/0. `tales_test`, `tale_expression_test`, `hex_stone_test` and `velvet_occasion_test`
  pass.
- Every route: Cinder 1921/0, Nyx 1494/0, Selene 1698/0, Wisp 1545/0, garden 17600/0.
- `test_dialogue_pass.py`: 4 tests pass, and all 63 host tests pass.
- Saves and progression: older and legacy saves (`baseline_save_test`, `audio_compatibility_test`,
  `save_safety_test`, persistence write/read) and progression and rewards (`progression_test`,
  `test_runner`) pass.
- Every other headless step of `run_checks.ps1` passed, one by one, except `tale_walk_test`; see
  below. The official run of `run_checks.ps1` and the preflight stamp wait for the layout decision.

**Layout: five checks in `tale_walk_test` failed on the new wording.** They pass on the baseline. No
line got longer on those pages; the shorter wording moved where the pages begin and end.
- **S26 Ultra, Button's table after a choice:** "That's it" ends 5 px below the screen. The old,
  longer prompt made the player scroll before choosing, which kept the button in view afterwards.
- **5 to 9 px of overflow:** on S26 (Button, two pages) and the short 720×1280 shape (Velvet's
  first page), the way on is cut by a few pixels. This is under the 12 px at which the "more below"
  fade appears, so the page shows no cue.

A diagnostic over every walked page found only these three pages with a hidden remainder between 0
and 12 px. A two-line fix was made and tested in the working tree:
- `more_below.gd`: `ENOUGH` 12→1;
- `tales_view.gd`: the familiar's portrait on arrange pages without colours 120→112.

With it, `tale_walk_test` passes 7246/0, and screen fit, painted scenes, touch scroll, interface
polish, player experience, page width and every tale test pass. **It is not committed:** it changes
the frozen release candidate's game code, so it waits for the developer's decision.

**Desktop pictures** (`tools/viewport_review.py` on a hidden desktop, every page of every tale, at
S26 Ultra 1440×3120, Moto G 720×1600 and 720×1280): the longest revised passages wrap cleanly.
Examples are Button's cup handles, Button's closing, Hex's notebook, Velvet's masquerade and memory,
Cinder's ending and Nyx's memory. Nothing is cut at the sides, and every control is at least 56 px
tall. The only clipping is the three pages above. No human has read the new lines in the game, and
no phone has shown them.

## Illustrated endings: deferred

The narrative-ending art under review on `art/narrative-endings-v1` @ `7a68d86` (CINDER-ENDING-01A-hem,
CINDER-ENDING-01B, WISP-ENDING-01) was not regenerated, replaced or integrated. The game keeps its
existing ending pictures; for example, Cinder's ending still shows the empty nook. Integrating them is a
separate step, after their review and the developer's choice.
