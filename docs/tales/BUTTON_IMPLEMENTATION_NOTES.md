# Button — A Place at the Table: implementation notes

> **December 15, 2026:** the painted table (10 files, 1280×800) replaced the placeholders for every current choice. A table set with a retired cloth is still drawn whole in the older sketches (`legacy_base`/`legacy_layers`). The narrative and the activity are unchanged. See [docs/art_integration](../art_integration/README.md). Provisional, not final.

> **December 17, 2026:** the conversations show Button's poses (`pose` on each stage; in "moment", a beat's own `pose` seats Button at "Oh. Yes. Sitting down."). No line of the narrative changed.

The approved narrative is [BUTTON_A_PLACE_AT_THE_TABLE.md](BUTTON_A_PLACE_AT_THE_TABLE.md) (authoritative, preserved byte for byte). This file records how it was mapped onto the Familiar Tale framework on December 9, 2026 (branch `feat/keepers-atelier`). Data: `button_table` and `button_table_setting` in `content/tales.json`. Art: [BUTTON_ART_SPEC.md](BUTTON_ART_SPEC.md).

## Structure

| Act | Stage id | Type | What happens |
|---|---|---|---|
| I | (opening) + `invitation` | conversation | Napkin lines; Button asks "Would you care to join me…" (`join`: `love`, `occasion`, `sit_with_me`); the list |
| II | `treat` | choose | The recipe page (a 6-line prompt); "What shall we prepare?" (option ids are the recipe ids). Choosing spends nothing |
| II | `on_the_table` | give | Make the treat in Craft and share it. Any of the four may be shared ("change your mind"); exactly one is spent; **the treat actually shared is recorded**. "Upon returning" lines |
| III | `the_table` | arrange | The cupboard (a 5-line prompt); 3 cloths × 3 tea sets × 3 centrepieces, Button's reaction to each; confirmation lines |
| IV | `moment` | conversation | Button brings the treat and sits; "I've rather been looking forward to this." (`together`: `cupboard`, `adventure`, `quiet`), each reply in full |
| V | (ending) | — | The closing lines, the arranged table, and "Button leaves the second cushion where it is." (the last line also shows on the finished journal card; second dialogue pass, December 23, replacing "An ordinary moment, made into an occasion.") |

Requires only Button. No decoration, familiar count, timer or score. Rewards unchanged: `supper_lamps` (light) and `button_supper` (note), granted once.

## Shared treat: how it is persisted

- A `give` stage may now say `"remembers": true`. When the player shares a treat, its recipe id is stored in the tale's `picks` under the stage id (`picks.on_the_table`), in the same save write that spends it. The save schema is unchanged (v5; `picks` already existed).
- `"chosen_by": "treat"` links the earlier choice: that treat is offered first, and the hint names it. Any of the four may be shared instead; what is recorded is what was shared, not what was planned (`picks.treat` keeps the plan, which no line uses).
- Afterwords and memory lines test `{"choice": "on_the_table", "is": "<recipe>"}`, so they can only mention a treat that was really shared. Records from before this change have no `on_the_table` pick and get no treat lines.
- **Reachability:** Clover Biscuit is in Craft from the start; Dreamcap Tea and Ember Truffle with 1 friend; Midnight Macaron with 2 friends. With Button alone, choosing the macaron is still allowed; the share hint then says "Craft offers the Midnight Macaron once 2 friends live here. Any of the other treats will do just as well, if you change your mind." Nothing is gated behind it.

## ID compatibility mapping (nothing removed)

Records from the provisional version (playtest profiles) must keep loading. Every shipped id is either kept with the same meaning or **retired**: kept valid for old records, never offered again, never relabelled.

| Old id | Now | Why |
|---|---|---|
| tale `button_table`, scene `button_table_setting`, categories `cloth`, `tea`, `centre` | kept | Same meaning |
| stage `invitation` | kept (Act I) | Same role; its old question is retired |
| stage `the_table` | kept (Act III) | Same role |
| stage `on_the_table` | kept (Act II share) | Same meaning: putting a treat on the table. It now comes before the table. An old record saved here carries on to the table, then the moment |
| stage `a_place` (gather) | **retired → resumes at `treat`** | The approved tale has no room requirement |
| stage `seats` (choose) | **retired → resumes at `moment`** | No seat choice in the approved tale |
| question `table_for` (`talking`, `tea`, `sitting`) | **retired question** | Different meaning from `join`. Old answers stay valid; their old `remember` line still appears in that record's memory; no current line depends on them |
| question `seats` (`lantern`, `window`, `anywhere`) | **retired question** | As above |
| tea option `mismatched` | kept, renamed "Mismatched china" | Same meaning (mismatched cups/china); the old placeholder layer is reused |
| centre option `flowers` | kept, renamed "Wildflowers" | Same meaning |
| cloth `linen`, `gingham`, `lace`; colours `oat`, `rose`, `moss`, `midnight` | **retired options and colours** | The approved cloths are three distinct fabrics with no colour choice. Old arrangements still draw (tinted as saved) |
| tea `moon`, `thimbles`; centre `candles`, `moss` | **retired options** | Not in the approved tale. Note: `moon` ("moon-glazed pot") was *not* reused as `celestial` because it is a different object |
| new: `join`, `treat`, `together`, stage `moment`, cloths `rose_velvet`, `moss_linen`, `midnight_blue`, tea `wildflower`, `celestial`, centre `lantern`, `fallen_star` | added | |

Mechanism (validated, read-only; nothing in a save is rewritten until the player moves on): tale `"retired": {"stages": {...}, "questions": [...]}` and scene `"retired_options"`, `"retired_colors"` (TALE_AUTHORING.md, "Retiring ids"). A record at a retired stage resumes at the mapped stage; its old answers and arrangement are kept and shown. Afterwords for old records: only the two general lines, plus the wildflowers line if the old table really had the wildflowers (`flowers` kept its meaning). **No device profile is reset or migrated.**

## Words that are not in the approved document (please review)

Minimal, needed by the interface; none changes the story:
- **Accept button** before Act I: "Listen" (the dialog's button; was "Help Button").
- **Stage titles** on journal cards: "Answer Button's invitation", "Prepare something to share with Button" (the document's journal objective), "Share a little something with Button", "Set the table with Button", "Sit down with Button".
- **Hints**: "Tap Button at Home, or carry on here." (existing); "Make the {treat} in Craft. If you change your mind, any of the four will do; one is shared when you give it."; the macaron hint above.
- **Option labels** for the treat: "Clover Biscuit: something familiar and comforting." (name plus the document's description, one line).
- **Memory lines** ("Remember it"): "You shared a Dreamcap Tea with Button." (one per treat, only for the treat shared); "You asked Button about the little cupboard." / "You told Button about the little traveling merchant." / "You and Button enjoyed the quiet together."
- **Act IV, option B**: the document's narration "The Keeper tells Button about…" is written in the second person as "You tell Button about…", like the rest of the tale's narration.
- **Act IV question**: Button's own line "I've rather been looking forward to this." is used as the question's text, so no new prompt was written.
- **Afterwords** are Button's lines from the document in quotation marks (they appear in Button's speech bubble); Cinder's cameo is said by Cinder, only when Cinder lives here.

## Engine changes made for this tale (general, reusable)

- `give`: `remembers`, `chosen_by`, the chosen treat offered first, the "not in Craft yet" hint.
- Prompts may be several lines (`choose`, `arrange`, `keeper`). Hints may use placeholders and are validated.
- A conversation that ends on a question shows the reply, then "Carry on" (before, the reply was skipped and the tale finished at once).
- Retired stages, questions, scene options and colours, validated.
- Retired options can never be chosen; choosing anew drops a retired colour.

## Tests (actual, host)

- `tests/tale_expression_test.gd`: 153 checks. Every answer, treat and table (27) reaching the same ending and rewards; the treat actually shared (including a change of mind) spent once and remembered; the macaron hint with Button alone; resuming after a reload at every stage; afterwords only for what happened (each treat, wildflowers, fallen star, adventure, quiet, Cinder only when home); memory; records at retired stages with retired answers and colours; bad records refused; colours and cameo lines on a fixture; the whole tale on screen with Button alone.
- `tests/tales_test.gd` (115), the journey bot (finishes the tale in 28 taps), full `run_checks.ps1`: pass.
- Phone: see ANDROID_QA.md (Playtest 33). **Human enjoyment is not measured.**

## Open decisions

1. The interface words above.
2. Painted art, canvas and treat overlays: BUTTON_ART_SPEC.md.
3. Whether the supporting pictures (recipe page, cupboard) are wanted; the recipe page needs only a data entry; the cupboard needs a small change, because an `arrange` stage shows only its scene.
4. Whether a shared-treat layer on the table is wanted (a small extension; the ordering already allows it, since the treat is shared before the table is set).
