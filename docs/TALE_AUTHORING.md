# Writing a Familiar Tale

A **Familiar Tale** is a short story shared with one familiar: a few parts in order, a beginning and an ending, told in that familiar's voice. It sits beside the Moon Journal, which holds the household's open-ended projects.

**No code is needed to write a tale.** Everything is in `content/tales.json`: the tale, its conversations, its arrangement scenes, its memory and its afterwords. A reward also needs its own entry in the file that owns it (see Rewards). This guide describes what the game supports **today** (December 10, 2026). Anything beyond it is listed under "Current limitations".

**Status of the content:** the framework is implemented and tested. Button's "A Place at the Table" is the reference tale; its narrative is approved and its table art is a placeholder. Hex's story is approved (December 11). Velvet's "An Occasion of Our Own" is the developer's production candidate (December 13), built as written with placeholder art (docs/tales/VELVET_IMPLEMENTATION_NOTES.md).

## Design rules (from the developer, December 9)

- A tale is about **its familiar and the Keeper**. Other familiars may appear when they live here, but a tale never requires them.
- Keep each familiar recognisable with the name covered (WORLD_GUIDE.md).
- Choices **express** something: a preference, curiosity, affection, playfulness. There are no relationship scores, morality, wrong personal preferences, bad outcomes or exclusive rewards. Different answers change **what is said**, never what the player can do or earn.
- An **inference** (a real puzzle, like Hex's ingredient) is allowed, with free, gentle misses. A matter of taste always moves on.
- Each tale should, in time, have one **distinctive interactive moment**: Button's is setting the table. How much mechanism each tale gets is decided tale by tale with the developer.
- Everything stays optional and comfortable. Nothing expires, nothing is timed, nothing is lost by stopping.

## Previewing a tale (start here when reviewing)

Nothing has to be played first. All of this runs on the PC, in a throwaway save, and none of it is in the game a player gets.

| Command | What it gives |
|---|---|
| `python tools/tale_preview.py list` | Every tale, its parts, its questions and the ids of their answers |
| `python tools/tale_preview.py open [TALE]` | **The writer's desk**: a window with the real app. Choose a tale, begin at any part, change who lives here and which tales have been told, look at the memory and at every arrangement |
| `python tools/tale_preview.py script TALE --out FILE.md` | The whole tale on paper: every line with its condition in words, every answer and its reply. The best way to proofread |
| `python tools/tale_preview.py read TALE` | One telling, start to end. `--answers treat=dreamcap_tea`, `--home alone` or `--home button,hex`, `--done hex_spell`, `--stage the_table` |
| `python tools/tale_preview.py report [TALE]` | What a machine can find: unreachable parts and lines, answers without replies, callbacks with nothing to say, friends mentioned who may be away, missing or placeholder art, rewards given twice, parts that cannot be finished alone, long passages, errands without directions |
| `python tools/tale_preview.py shots [TALE]` | A picture of every part, every answer, the memory and every arrangement, at phone size (`--phone moto-g`, `s26-ultra`…), with no window shown. The same names every time, so two versions can be laid side by side |

**A tale that is not in the game yet:** put it in a file of its own, `{"tales": [...], "scenes": [...]}`, and add `--draft FILE.json` to any command. Rewards and pictures that do not exist yet get a stand-in, and the command says which are still to make. [docs/tales/EXAMPLE_DRAFT.json](tales/EXAMPLE_DRAFT.json) is a pattern to copy. A draft with the id of a tale in the game takes its place for that run only, which is how to compare a rewrite.

Agents put the command behind `python tools/agent_session.py run --agent NAME -- ` as usual, and use `shots`, never `open` (no visible windows).

`report` has three levels. **ERROR** would break the story for a player; the full test run fails on it (`tests/tale_lint_test.gd`). **look at** may be right as it is. **note** is a fact. It cannot tell whether a story is good, kind or in character; only reading can.

## Where players meet tales

- **Moon Journal page**, section "Familiar Tales", above the projects. One card per tale: begun, ready to begin, or finished. A finished card has **Remember it**.
- **Home:** tapping the familiar opens its tale when it can begin, or when its current part is something to do with them (a conversation, a choice, an arrangement). "Not now" changes nothing.
- **Home ideas card** and the journal entry on Home show the next step.
- After a tale, the familiar (and sometimes a friend) **mentions it now and then**: every third tap, each line once per session.

## The file

`content/tales.json` has `version`, `provenance`, `tales` (a list) and `scenes` (a list of arrangement scenes, which tales refer to by id).

### A tale

| Field | Required | Meaning |
|---|---|---|
| `id` | yes | Permanent once shipped. Lowercase letters, digits, underscores |
| `familiar` | yes | Whose tale it is (`button`, `morel`, `hex`, `wisp`, `selene`, `cinder`, `velvet`, `nyx`) |
| `name` | yes | The title |
| `offer` | yes | One line on the journal card before the tale begins |
| `requires` | yes | Conditions that must all hold to offer it. Must include `{"kind": "familiar", "id": <its familiar>}`. Prefer nothing else |
| `opening` | yes | Lines shown when the player hears the familiar out |
| `accept` | yes | The button that begins the tale ("Help Button") |
| `locked` | no | The Journal's line for a tale whose friend is home but whose other `requires` are not yet met ("Find all five island story pages."): shown on a card with the tale's name. Without it, such a tale is only counted among those still to come. Needs a requirement besides the familiar |
| `decline` | no | The offer's other button, which sets it aside and changes nothing ("Perhaps later."); otherwise "Not now" |
| `stages` | yes | The parts, in order (Stage types) |
| `ending` | yes | Lines shown when it finishes. At least one line must have no condition |
| `ending_scene` | no | A scene id: the arrangement is shown with the ending and in the memory |
| `ending_picture` | no | A picture path shown with the ending and memory (when there is no scene) |
| `ending_discovery` | no | An experiment id: what was found is shown, as a page of the notebook, with the ending and in the memory |
| `ending_cue` | no | The sound it ends on (a name in `scripts/ui/audio.gd`); otherwise the usual one |
| `editions` | no | Earlier tellings of a tale that has been rewritten (below) |
| `practice` | no | `{"scene", "button", "prompt"}`, or `"experiment"` in place of `"scene"`: once the tale is finished, its card offers this scene to play with freely (below). The scene must not be one the tale keeps |
| `ending_keeper` | no | A `keeper` stage id: the Keeper chosen there is shown, framed, with the ending and in the memory |
| `ending_pose` | no | A picture of the familiar shown on the ending page, as the ending finds them (Cinder asleep); otherwise the everyday portrait |
| `memory` | no | Lines shown first when the player chooses **Remember it** |
| `afterwards` | no | Lines the familiar (or a friend, with `by`) says now and then after the tale |
| `reward` | yes | What is kept (Rewards) |
| `status` | no | A note for writers (provisional, approved...). The game ignores it |

**Identifiers.** Tale, stage, question, option, scene, category and colour ids are permanent once a build has shipped: saves store them, and a save naming a missing one is refused. Text, conditions, hints, pictures and the order of **later** stages can change freely.

**Adding a stage to a tale already in players' saves** is safe: anyone already past it simply carries on. Write later lines so the tale still reads well for them: every line that mentions an earlier answer must be conditional on it.

**Retiring ids** (rewriting a tale that is already in saves). Never delete an id a save may hold; retire it:
- tale `"retired": {"stages": {"<old stage>": "<current stage to resume at>"}, "questions": [{"id", "options": [{"id", "text", "word", "remember"}]}]}`. A record saved at a retired stage resumes at the mapped stage (the record is rewritten only when it moves on); a retired answer stays valid, and its `remember` line still appears in the memory, but nothing new is recorded against it and no current line may depend on it;
- scene category `"retired_options"` (full options, with layers, so an old arrangement still draws) and `"retired_colors"`. They are never offered; choosing anew drops a retired colour;
- `"retired": {"names": [{"id", "unsaid", "remember"}]}` for a `name` stage that is gone.
- For a tale that became **another story**, keep the old one whole instead: `"editions": [{"edition": "<id>", "unless": "discoveries", "name", "opening", "stages", "ending", …}]`, everything but `id`, `familiar`, `requires` and `reward`. A record part-way through one of its stages, or finished without what `unless` names, is still that story: it can be finished, remembered and practised. Nobody new is offered it, and "Hear the new story" tells the newest. Its stage ids must not be used by the newest telling. `unless` is what every finished newest telling keeps and the older one never did: `discoveries` (an experiment; Hex, docs/tales/HEX_IMPLEMENTATION_NOTES.md) or `scenes` (the newest has an `ending_scene` and the older arranged nothing; Velvet, docs/tales/VELVET_IMPLEMENTATION_NOTES.md).
- Do not reuse an id with a different meaning. Button's mapping: `docs/tales/BUTTON_IMPLEMENTATION_NOTES.md`.

## Lines

Everywhere a tale has lines (opening, stage lines, replies, ending, memory, afterwards), a line is either text or an object:

```json
"Button sits down. Stands up to straighten a napkin. Sits down again, and this time stays.",
{"text": "Hex arrives late with a candle that was not on the list.", "if": {"home": "hex"}}
```

A line with `if` is said only when its test holds. The same tests decide whether a **stage** or a conversation **beat** is part of this telling (Paths and optional parts):

| Test | True when |
|---|---|
| `{"home": "hex"}` | Hex lives here (a cameo) |
| `{"away": "hex"}` | Hex does not live here (yet) |
| `{"tale_done": "hex_spell"}` | That tale is finished |
| `{"choice": "table_for", "is": "tea"}` | The player answered `tea` to that question in this tale. `is` may be a list: `["talking", "tea"]` |
| `{"scene": "button_table_setting", "category": "cloth", "is": "lace"}` | The player put the lace cloth on the table in this tale. `is` may be a list |
| `{"named": "island"}` | The player named something at that `name` stage |
| `{"discovered": "singing_stone", "is": "hearthbloom"}` | That is what the player chose to remember from the experiment. `is` may be a list, or left out for anything at all |
| `{"brought": "guest"}` | A Keeper was chosen at that `keeper` stage (it may be optional) |
| `{"all": [test, test, …]}` | Every one of them holds |
| `{"not": test}` | That test does not hold |

Add `"tale": "<other tale id>"` to a `choice`, `scene`, `named` or `brought` test to read **another** tale's record (for example, a later tale remembering Button's table).

**Placeholders** in any line:

| Placeholder | Becomes |
|---|---|
| `{friends}` | Everyone who lives here: "Button, Hex and Cinder" |
| `{others}` | Everyone but this tale's familiar |
| `{choice:seats}` | The chosen option's `word` (or its button text): "by the lantern". If a save from before the question existed has no answer, the question's optional `unsaid` is used ("Make the **treat** in Craft"); without it there would be a gap |
| `{scene:button_table_setting.cloth}` | The chosen scene option's `word` (or its name, lower case): "lace-edged" |
| `{scene:velvet_mask.silhouette.color}` | The colour chosen for that part: its `word`, or its name in lower case ("dusty rose") |
| `{keeper:guest}` | The name of the Keeper chosen at that `keeper` stage, as it was then ("your Keeper" if unnamed) |
| `{name:island}` | What the player named at that `name` stage, or the stage's `unsaid` |

| `{discovery:singing_stone.name}` | What the player called it. Also `.phenomenon`, `.specimens` ("a little flame and a little cushion of moss") and `.method` ("We whispered to it.") |

Placeholders are filled in once, from left to right. What a player wrote is never read again, so braces in a name are only braces.

The validator checks every test and placeholder against real familiars, tales, questions, options and scene categories. Placeholders work in lines, replies, prompts, questions (`ask`), hints and reactions. Tale names, offers, stage titles, button texts and idea texts are shown exactly as written, so a placeholder there is refused.

## Stage types

Every stage has `id`, `type` and `title` (shown on the card). Optional: `hint` (one sentence), `go` (a page button: `Home`, `Wander`, `Craft`, `Decor`, `Atelier`, `Grimoire`, `Journal`, `Collections`), `lines` (said when the stage is done) and `picture` (an illustration).

| Type | Fields | How it continues |
|---|---|---|
| `conversation` | `beats` | Beats are shown one at a time. A beat is `{"lines": [...]}` (with "Carry on", or its own `next` words: "Let's make something."), or a **question**: `{"id", "ask", "options"}`, which may have `lines` before it. Each option has `id`, `text` (the button), `reply` (a line or a list), optional `word` (for `{choice:}`) and `remember` (shown in the memory). **Every answer moves on.** Answers are saved as they are given; leaving mid-way resumes after the last answer. A beat may have `picture`, or `scene` (an arrangement this tale makes, as it stands: the mask in the mirror) |
| `experiment` | `experiment`, `prompt` | The workbench (below). Goes on when something has been chosen to remember |
| `stars` | `sky`, `prompt`, `ask`, `options`, `instruction`, `wake`, `again`, `done` | A sky (below): one of several shapes, then its groups of stars woken in order. The `done` words move on once every group is awake |
| `arrange` | `scene`, `prompt` | The player arranges a scene with the familiar (below). "That's it" (or the stage's `done` words) moves on; untouched categories keep their defaults. The prompt is said on arriving, not again after each choice. `lines` may test the arrangement |
| `choose` | `prompt`, `options` (optional `scene`, shown above the question) | One question on its own. Options as above, plus `advance`: `false` is a gentle miss (reply shown, nothing changes or is spent, the question stays open). Use `false` only for real inferences; at least one option must advance |
| `gather` | `conditions` (each with `text`), `need` | When any `need` of the conditions hold, "Tell Button" continues |
| `give` | `offerings` (recipe ids) | A button per listed treat the player has brewed. Giving spends one; treats can always be brewed again |
| `talk` | `lines` | A single line of conversation with "Listen". Prefer `conversation` |

**Prompts** (`choose`, `arrange`, `keeper`) may be one line or a list of lines, said in order before the question. **A give stage** may add `"remembers": true` (the offering actually given is kept in `picks` under the stage id, so lines can test `{"choice": "<stage id>", "is": "<recipe id>"}`) and `"chosen_by": "<question id>"` (a question whose answer ids are recipe ids: that treat is offered first and named by `{choice:…}` in the hint; any listed treat may still be given, and if the chosen one is not in Craft yet the hint says when it will be). A **conversation may end on a question**: the reply is shown with "Carry on".
| `keeper` | `prompt` | The player brings one of their Keepers: every Keeper is offered with its portrait, and any choice moves on. With no Keepers yet, the card points to the Atelier and the stage waits. The tale **remembers that Keeper as they were then** (TALE_KEEPER_MEMORY.md). Precede it with a `gather` stage using `keeper_changed` to have the player make or change one for the occasion |

| `name` | `prompt`, `suggestions` (two to six), `unsaid`, optional `remember` | The player names something: a suggestion (one tap) or anything of their own, one line of up to 24 characters. Lines use it as `{name:<stage id>}`. `unsaid` is what lines say if it was never named ("the little island"). It is stored only in this save, and shown only as text |

### Paths and optional parts

- **`"if": <test>`** on a stage or a beat: it is part of this telling only when the test holds. Two stages testing different answers to the same question make a **branch**; the stages after them are shared. "Part 2 of 5" counts only the parts of this way. The first stage cannot have an `if`. Both ways should be equally good, and both lead to the same ending and reward.
- **`"optional": true`** on a `gather`, `give`, `keeper` or `name` stage: the card and the dialog get a button (`"pass": "Go alone"`, otherwise "Skip this part") that moves on without it. `skip_lines` are said instead of `lines`. Nothing is spent or recorded, so later lines must test for it (`brought`, `named`, `choice` for a give stage that `remembers`) or read well either way.
- Leaving at any point, closing the game or losing power resumes at the same part. `tests/tale_framework_test.gd` plays a fixture with all of these, closing and reopening after every step; copy its stages as a starting point.

**Question and option ids** are unique within a tale (a `choose` stage's id is its question id). Make every `gather` stage finishable in more than one way (`need` smaller than the number of conditions).

## Arrangement scenes

A small picture the player arranges with the familiar: a few **categories** (a tablecloth, a tea set, a centrepiece), each a choice of **option**, some with a **colour**. The picture redraws after every choice and the familiar reacts. There is no score, cost, correct combination or failure. Each choice is saved at once; the finished arrangement is kept with the tale and shown in its ending and memory.

A scene lives in the top-level `scenes` list:

| Field | Meaning |
|---|---|
| `id`, `name` | The scene id (permanent once shipped) and a name |
| `base` | Layers always drawn (the table itself) |
| `categories` | 1 to 4 categories, in display order |
| category `id`, `name` | e.g. `cloth`, "Tablecloth" |
| category `options` | At least two. Each: `id`, `name` (button text), optional `word` (for `{scene:}`), `reaction` (the familiar's line when chosen), `layers`. An option that is a choice to add nothing ("No ornament") has `"layers": []` and `"bare": true`; at least one option in a category draws something |
| category `default` | Optional starting option (otherwise the first) |
| category `colors` | Optional list of `{"id", "name", "rgba": [r, g, b, 1]}`. The first is the default. Layers with `"tint": true` are multiplied by the chosen colour |
| category `color_reaction` | Optional line when only the colour changes |
| category `colors_name` | Optional heading over the colours ("Fabric colour"), when they are a choice of their own |
| `occasional` | Optional: the familiar remarks **now and then** instead of after every choice. Never on two choices running; each remark at most once a visit; the choice's own reaction first, then `changed_mind` (a line for going back to something tried earlier this visit), then each of `later` (`[{"after": <choices>, "line"}]`) once that many choices have been made. Nothing of it is saved. Velvet's worktable is the example |
| layer | `{"art": "res://…", "order": 0..1024, "tint": false}`. Lower orders are drawn first. Instead of `art`, `"by_color": {"<colour id>": "res://…"}` names one painting for each of the category's colours (exactly one each, no `tint`): Velvet's masks, painted once per fabric. `"at": [x, y]` places a smaller picture at that point of the scene's `canvas` instead of filling the frame |
| Keeper layer | `{"keeper": "<keeper stage>", "at": [x, y], "size": [w, h], "order": 20}` instead of `art`, in a scene with a `canvas`: the Keeper brought to that stage, as they were then, filling that opening and cut off at its edges. Nobody brought: nothing is drawn. The stage must come before the scene. Put the frame's rim above it with a higher order |
| `canvas` | Optional `[width, height]` of the painting the scene is laid out on. Needed for any layer with `at`; the picture then keeps those proportions, and every placed piece scales with it (Velvet: 1280 × 720) |
| `legacy_base`, option `legacy_layers` | Only in a scene with retired choices: the pictures an arrangement made **before** the scene was repainted is drawn with. An arrangement holding a retired option or colour is drawn whole in these (and the retired option's own layers), so it never mixes two styles; anything else is drawn with the new ones. Button's table keeps its first sketches this way |
| `effects` | Optional combination effects: `{"id", "when": {"<category>": "<option>" or ["<option>", …]}, "layers", "reaction"}`. When every listed category holds, the effect's layers are drawn too, and the moment it comes together the familiar says its `reaction` instead of the option's own line. Needs layers or a reaction (or both). Works in tale arrangements and in practice |

### Growing, and a garden that goes on living

A scene may have `growth`: two or more phases in order, each `{"id", "layers"}`. The last may have no layers; its picture is then the scene's `effects`, which must cover every arrangement. A stage with `"grown": {"scene", "phase"}` is where that phase is reached: the scene is drawn that far from there on, and arriving by a tap cross-fades from the phase before (not under reduced motion, nor on coming back later). Phases come one at a time, in order, never on a conditional stage, and after the scene is arranged; the validator insists it is full grown by the end. Each action is the `next` of a one-beat `conversation`, so each is its own saved checkpoint. Nothing extra is saved and nothing is timed. For 450 ms after something grows a tap is ignored, so a double tap is not two growths.

With `"redesign": {"scene": "<id>"}` the finished tale's card and memory also lead to what was made as it stands now: look, redesign, preview, keep or leave. A draft of something that grows is shown at its first phase, and full grown in the preview; only what has been previewed can be kept, and any further choice has to be previewed again. The words are in `MoonTales.REDESIGN_WORDS`, each replaceable in `redesign`: `visit`, `current_title`, `greeting`, `redesign`, `invite`, `preview`, `preview_line`, `edit`, `cancel`, `confirm`, `changed`, `unchanged`, `restored`, `remember`, `close`. Conditional lines and placeholders always speak of the **first** arrangement, except a remark made while redesigning. A finished record that has lost its first arrangement shows no picture, says no line about it and cannot be redesigned. "Tell it again" never replaces the first telling.

A `name` stage may have a `scene`, shown above the field. Its closing lines are said in the conversation that follows, if one does.

A scene whose `canvas` is taller than wide, or that has `growth`, is drawn the width of the page (`MoonTalesView.roomy`); the rest are 250 tall.

A part that ends with no `lines` goes straight on to the next when that is also with the familiar. Give a part `lines` when there should be a pause.

Examples: Morel's tale in `content/tales.json`, and Wisp's scene, with stand-in words, in `tests/fixtures/wisp_moonwater_technical.json`. Tests: `tests/garden_test.gd`.

### A Keeper in a painted frame

A scene piece `{"keeper": "<keeper stage>", "at", "size", "order"}` draws whoever was brought there, as they were that day, filling the opening and cut off at its edges; with nobody brought it is left out. A piece with `"with_keeper": "<keeper stage>"` (a frame's rim) is drawn only when someone was brought. A keeper piece may have a `surface`: `wall` and `mask` (pictures the size of the painting), `portrait` (how much of the Keeper, the rest the wall's own paint), `warm` and `cool` (a faint cast from the upper left and lower right, in 0–255 steps) and `soften` (the mask's edge, in painting pixels). It changes only what is shown. A scene with `"fixed": true` has no categories: it is shown, never arranged (Selene's gallery). A keeper stage's `shows` draws a scene on the page that closes it, and `"atelier": true` adds a way to the Atelier beside the saved Keepers. The line test `{"keeper_named": "<keeper stage>"}` holds when the Keeper brought there has a name. A tale's `ending_pose` is the familiar on the ending page. Tests: `tests/selene_tale_test.gd`.

### Stars: a shape woken in a sky

A stage of type `stars` (Nyx's) shows a painting from `sky`, a JSON file beside its pictures: `canvas`, `background`, a `reach` in painting pixels (84 if left out), and `routes`, one for each option id, each with `trails` and `stars` (one `[art, [x, y]]` per group count, 1 to 3) and `groups` (`nodes` and the `segments` between them). The player chooses a shape (its `reply` is said; `Choose another` clears it until a first group wakes), then wakes each group, in order, by touching near its stars or between them, or with the `wake` button. Each option's `wakes` are said one per group. Leaving resumes at the same group; a second tap never wakes two. The stage's `waking_hint` replaces its `hint` once a shape is chosen. A later beat may show the finished sky with `"sky": "<stage id>"`, and the tale's `ending_sky` shows it in the memory. Tests: `tests/nyx_tale_test.gd`.

### Experiments: two things, and a way to ask

A stage of type `experiment` (`"experiment": "<id>"`, `prompt`) opens a workbench: two of several specimens beside something curious, a way to encourage it, and something that happens every time. `experiments` in `content/tales.json` describes it; Hex's `singing_stone` is the only one.

| Field | |
|---|---|
| `specimens` | `id`, `name`, `short` (its button), `word` (in a sentence), `about` (what the familiar says of it), `art` |
| `methods` | `id`, `name`, `told` (how it is remembered), `manner`: `whisper`, `hum` or `call`, how it moves and how loud it is |
| `phenomena` | One for **every** pair: `id`, `of` (the two), `name`, `description`, `reaction`, `sound`, and `shape`, one of the things `MoonWorkbenchPicture` can draw |
| `remarks` | `first`, `again`, `several` (at the third, or `several_after`), `chosen` |
| `bench` | The pictures and where things stand, in the painting's own pixels (docs/tales/HEX_ART_SPEC.md) |

Nothing is spent, missed, counted in sight or better than anything else, and which side a specimen is on changes only the picture. Only "Remember this discovery" chooses; the stage goes on once something is chosen. What is on the bench is saved as it stands.

In conversations: a beat may have `"specimens": "<id>"` (shows them with what is known of each), `"page": "<id>"` (the notebook), `"fading": "<id>"` (the phenomenon goes quiet) and `"cue"` (a sound). A question with `"names": "<id>"` names the discovery: each option has `called` (the name, placeholders allowed) or `"write": true` and a `prompt` for a name of the player's own, 1 to 40 letters.

`bench` may also have `canvas` ([w, h] of the bench painting; earlier fixed points are scaled to it), `mouths` (`{"<specimen>": [x, y]}`, where in its own frame a specimen's light leaves it: the moonwater rises from above its cork) and `painted` (for each shape, three pictures in the order the shape grows or multiplies, plus `echo_reflection` and `island_drop`). With `painted`, a phenomenon moves its paintings instead of drawing shapes; if any one of a shape's pictures is missing, that shape is drawn as before. Reduced motion shows one still moment either way.

`python tools/tale_preview.py frames` draws how everything moves. Tests: `tests/hex_stone_test.gd`, `tests/painted_scenes_test.gd`.

### Practice scenes: experimenting with no stakes

A finished tale can offer a **practice** scene (the cauldron of Hex's earlier story is the reference: what goes in, how it is stirred, the last word; 27 combinations, eight named moments). `practice` may also have `cast_button` ("Cast it") and `cast` (ordinary lines for when nothing special happens). Casting answers with the moment a combination makes, or an ordinary line; casting again says something else if there is more to say. An effect with a `name` is listed as seen for as long as the game is open. An option's `manner` (`soft`, `lilting`, `turning`) sets how the picture moves when it is cast; reduced motion turns that off. The card gets a button; the scene opens at its defaults every time; any choice is one tap; **Done** closes it. Nothing is saved, spent, scored, timed or given, so there is nothing to get wrong and nothing to grind. Every combination draws all its choices; `effects` add surprises, not rewards. Review sheet: `tools/tale_scene_review_raster.gd -- <tale> OUT.png` (docs/art-review/hex-practice-cauldron-v1.png). Tests: `tests/hex_practice_test.gd`.

### Redesign: changing what was made, for ever after

A tale with `"redesign": {"scene": "<one of its own arrange scenes>"}` lets the player change that arrangement after the tale is finished, as often as they like.

- The memory keeps the arrangement as it was made.
- What stands now is kept apart, in `done[id].current`.
- A redesign changes only a draft. It is kept only when confirmed, and cancelling (or closing the game) leaves everything as it was.
- Nothing is given or spent.
- A scene is practised or redesigned, not both.

API, plan and what is still to come: [docs/tales/MOREL_ARCHITECTURE.md](tales/MOREL_ARCHITECTURE.md). No tale uses it yet. Tests: `tests/redesign_test.gd`.

### Image layer requirements

- **One frame for the whole scene.** Every layer (base and options) is a full-frame image at the same size, transparent except for its object, so layers line up with no offsets. Button's painted frame is 1280×800; any frame works if every layer in the scene shares it. Or give the scene a `canvas` and place smaller pieces with `at` (Velvet's masks and ornaments), with their contact shadows as full-frame layers just beneath.
- **PNG, WebP or SVG** under `res://assets/tales/<tale or scene>/`. Import settings as for other illustrations (lossless, no mipmaps). Keep each file under about 1 MB.
- **Tinted layers** are painted in light greys and white: they are *multiplied* by the chosen colour (white becomes exactly the colour, darker greys give shading). Leave untinted details (lace holes, glaze, flames) on separate, untinted layers.
- **Poses:** a stage's `"pose": "res://assets/familiars/poses/…png"` shows that painting of the familiar beside its lines instead of the portrait (the file must exist). In a conversation, a beat may carry its own `"pose"`: it shows from that beat on, until a later beat changes it (Button stands at the start of "Sit down with Button" and is seated with tea from "Oh. Yes. Sitting down.").
- **A picture that cannot be found** at run time is left out (with a warning) and the rest is drawn; the validator refuses it before that.
- **Pictures** (`picture`, `ending_picture`) are single images, shown at the full width of the dialog, about 220–250 px tall on the phone. A landscape image around 4:3 to 16:10 reads best.
- Replacing art is a file swap: keep the path, or point the layer at the new path. The validator refuses a missing file.

## Memories and afterwords

- **Remember it** on a finished card shows the arranged scene (or `ending_picture`), then the remembered Keeper (`ending_keeper`) with a caption that says whether they have changed or left the sketchbook since, then the `memory` lines, each chosen option's `remember` line, and the ending as it was told. It gives nothing and changes nothing.
- **Afterwords** (`afterwards`) are said by the tale's familiar, or by `by` (another familiar) when that friend lives here. Lines can test answers and arrangements, and use placeholders. A familiar says one now and then (every third tap at Home), each line once per session. A familiar about to share its favourite story says that first.

## Saved records

The v5 save keeps, per tale:

```json
"tales": {
  "active": {"button_table": {"stage": "the_table", "picks": {"table_for": "tea"},
             "scenes": {"button_table_setting": {"cloth": {"option": "gingham", "color": "moss"}}}}},
  "done":   {"hex_spell": {"picks": {"what_to_call_it": "own"},
             "discoveries": {"singing_stone": {"beside": ["flame", "moss"], "phenomenon": "hearthbloom", "method": "hum", "name": "Ours"}}}}
}
```

`discoveries` holds what was found and chosen, by experiment id, with a name once it is finished; `benches` (only while under way) holds the workbench as it stands. `picks` holds answers by question id; `scenes` holds arrangements; `names` holds what was named, by `name` stage id; `keepers` holds, by `keeper` stage id, the Keeper chosen there: `{"id", "name", "appearance"}`, copied when chosen. The appearance is checked exactly as a Keeper's own. Both are optional for older records. Playtest 24 saves (no answers, no scenes) stay valid. A tale finished before its scene existed is remembered with the scene's defaults. Unknown ids, options and colours make a save invalid, and it is refused rather than misread.

## Conditions

Used in `requires` (all must hold) and in gather stages (any `need` of them).

**Tale-only kinds:**

| Kind | Fields | True when |
|---|---|---|
| `familiar` | `id` | That familiar lives here |
| `found` | `ids`, optional `count` (default 1) | That many of these wander finds are found |
| `tale` | `id` | That tale is finished (tales may follow each other; loops are refused) |
| `grown` | `family` (`botanical`, `fungal`, `mineral`), optional `tier` (default 1) | An ingredient of that family, of that tier or higher, is on the Forage board or in the basket now. Nothing is spent. (Morel's brief) |
| `keeper_changed` | — | A Keeper was created, or saved again, after this stage began. Only inside a stage. Nothing about the Keeper is judged |

**Every Moon Journal idea kind also works** (see `content/projects.json` for examples):
- `placed` with `category` (`rug`, `cushion`, `lighting`, `wall`, `shelf`, `botanical`, `floor`) or `collection` (`Hearth`, `Gothic`, `Arcane`, `Woodland`, `Midnight`, `Dream`);
- `light` with `lights` (atmosphere ids);
- `wearing` with optional `collection` (a saved Keeper wears every piece of one of its looks);
- `keeper_color` with `family` (`violet`, `blue`, `green`, `gold`, `rose`, `ink`, `pale`);
- counts: `keepers`, `hung`, `companions`, `designs`, `guests`, `friends`, `projects`, `outfits`, `looks`, `treats`, `explored`, `lights`, `placed_collections`, `collection_complete`, `notes`, `story`, `secrets`, and `finds` (optional `location`);
- `content`: familiars whose favourite treasure is placed.

## Rewards

A tale gives one or more of these, each **exactly once** and kept for good. Each reward also needs its own entry, and must have no other source:

| Reward | Entry to add | Notes |
|---|---|---|
| `palette` | `content/wanderings.json` → `palettes`, and the id in one collection's `palettes` list (`content/wardrobe.json`) | A Keeper colour, joins every swatch row |
| `look` | `content/wardrobe.json` → `looks`, with `"source": {"tale": "<tale id>"}` | Built from free pieces plus colours. Never a locked piece |
| `light` | `content/sanctuary.json` → `atmospheres`, with `"tale": "<tale id>"` | Add the id to one collection's `atmospheres` |
| `note` | `content/wanderings.json` → `notes`, with `"familiar"` set to the tale's familiar | Appears under "Things you have noticed" in the Grimoire |

Future painted pieces (`part` rewards) need art approval and are not supported yet (WARDROBE_REWARDS.md P3).

## Referencing the world

| What | Where its ids live |
|---|---|
| Familiars | `content/catalog.json` → `familiars` (`button`, `morel`, `hex`, `wisp`, `selene`, `cinder`, `velvet`, `nyx`) |
| Treats (recipes) | `content/catalog.json` → `recipes` (`clover_biscuit`, `ghostlight_elixir`, …) |
| Treasures | `content/catalog.json` → `decorations` (category and collection) |
| Wander finds | `content/wanderings.json` → `locations[].points[]` (`ruins_lace`, `star_moth`, …) |
| Lights | `content/sanctuary.json` → `atmospheres` |
| Wardrobe collections | `content/wardrobe.json` → `collections` |

## The reference tale: Button's "A Place at the Table" (approved)

The approved narrative is `docs/tales/BUTTON_A_PLACE_AT_THE_TABLE.md` (authoritative); the live data is `button_table` and the scene `button_table_setting` in `content/tales.json`. Read them side by side. It shows:
- a conversation that opens on a question, and one that **ends** on a question (the reply is shown, then "Carry on" ends the tale);
- a `choose` stage with a several-line `prompt`;
- a `give` stage that `remembers` the treat actually shared and offers the `chosen_by` treat first (any of the four may be shared instead);
- an arrangement of 3 × 3 × 3 options with no colours, shown in the ending and memory;
- memory and afterword lines conditional on the treat shared, the centrepiece and the moment chosen; a friend's cameo (`by`);
- `retired` ids, so records from the provisional version still load (below).

### Writing a new tale, step by step

1. Copy Button's tale. Give it a new `id`, its `familiar`, and `requires` with only that familiar.
2. Write the opening, then the stages: usually a conversation, one or two things to do in the world (`gather`, `give`), the tale's distinctive moment (an `arrange` scene, or a question), and a last choice.
3. For a scene: add it to `scenes`, put its art under `assets/tales/<scene>/`, and give every option a `reaction`.
4. Write the ending with `{scene:…}` and `{choice:…}` callbacks, a few `home` cameos and one unconditional line. Add `memory` and two or three `afterwards`.
5. Add the reward's own entry (Rewards).
6. Run the checks below. The game also prints every problem at start-up and refuses invalid tales.

## Checking a tale

```powershell
python tools/agent_session.py run --agent claude -- .tools/godot/Godot_v4.5.2-stable_win64_console.exe --headless --audio-driver Dummy --path . --script tests/tales_test.gd
```

```powershell
python tools/agent_session.py run --agent claude -- .tools/godot/Godot_v4.5.2-stable_win64_console.exe --headless --audio-driver Dummy --path . --script tests/tale_expression_test.gd
```

New art must be imported once (`Godot … --headless --editor --quit --path .`). The checks catch:
- duplicate ids: tales, stages, questions, options, scenes, categories, colours;
- unknown familiars, finds, treats, treasures, lights, collections, condition kinds, scenes and line tests;
- a test or placeholder naming a question, option or scene category that does not exist;
- missing art or pictures; a tinted layer in a category with no colours; translucent colours;
- unfinishable stages: a gather asking for more than it lists, a choice with no way forward, a conversation answer marked not to advance;
- an ending or opening with only conditional lines;
- a tale that does not wait for its own familiar; requirement loops;
- a reward that is missing, given twice, or already given elsewhere.

`tests/player_journey_review.gd` plays every shipped tale through the real dialog handlers; `tests/tale_expression_test.gd` plays every answer, seat and table option of Button's.

## Current limitations

- **One question per beat.** Branches are `if` on stages; there is no jumping back, and every way reaches the same ending and reward.
- **Scenes** have fixed categories and full-frame layers only: no dragging, positions, scaling or free placement (deliberately not a decoration editor). Up to 4 scenes per tale.
- **Colours** are per category, from the scene's own list, not the Keeper colours.
- **Keepers in tales**: one Keeper per `keeper` stage, shown as their own framed portrait. Drawing a Keeper *inside* a scene (wearing the chosen mask, say) needs layers made for the portrait frame; not built, and outside the scope of Velvet's tale.
- **Afterwords** are said every third tap at Home; there is no per-line frequency.
- **Pictures** are static images. There is no animation or sound per beat (the tale uses the existing "discovery" cue).
- **Rewards** are colours, looks, lights and stories. Painted pieces as rewards need art approval first.
- Words and art marked `status: provisional` must be reviewed by the developer before the gift.

## Writing and pacing

Read the familiar's own file in [characters](characters/README.md) first, and [COMMUNITY](characters/COMMUNITY.md) for anyone who drops in.

Follow WORLD_GUIDE.md: short, concrete, the joke in the last clause, no obligation words ("needs", "must", "hurry"), and a familiar recognisable with the name covered.

- **Three to five parts.** Each part asks for one kind of thing. Mix them: a find, a treasure, a treat, a Keeper, a choice. Two tales should not lean on the same activity.
- **Ask for what the player probably has, or nearly has.** The tales currently reuse existing finds, Decor treasures, treats and Keepers. Never raise a cost to make a tale longer.
- **A choice should be either a real inference** (the clues point to one answer; a wrong guess teaches, costs nothing) **or a matter of taste** (every option moves on, each with its own warm reply). Never grade beauty or a Keeper.
- **The ending is the payoff:** a small scene with the familiar and the Keeper, with cameos from friends who live here, and a reward the player can use.
- **Stay in the established story.** No curses, danger, tragedy, real people or memorials. The Keeper before you stays a warmth to inherit, never a mystery.

## The tales so far (December 11, 2026)

| Tale | Requires | Parts | What the player does | Status |
|---|---|---|---|---|
| A Place at the Table (Button) | Button | 5 | A conversation with one question; choose a treat (4); share one made in Craft (any of the 4); set the table (3 × 3 × 3); one moment together (3) | **Narrative approved** (Dec 9). Placeholder art; UI labels and memory lines need review |
| A Most Remarkable Accident (Hex) | Hex | 5 | Three conversations with a question each; an experiment (6 pairs × 3 ways, as often as liked); a name for what was found | **Narrative approved** (Dec 11). Placeholder art; labels need review. *An Unfinished Spell* is kept as its earlier edition |
| An Occasion of Our Own (Velvet) | Velvet | 4 | A conversation with one question; make a mask (3 shapes × 6 fabrics × 4 ornaments, Velvet remarking now and then); the mirror (3); the masquerade (3) | **Narrative production candidate** (Dec 13), built as written. Placeholder art; labels and memory lines need review. *The Forgotten Masquerade* is kept as its earlier edition |

| Where the Lanterns Go (Wisp) | Wisp | 6 | A conversation with one question; set the lantern on Moonwater (left, centre or right, previewed freely); the chosen passage; the far bank (3); home to the windowsill. 27 tellings | **Approved by Eren** (Dec 21; Astra's text in docs/tales/WISP_WHERE_THE_LANTERNS_GO.md). Luminosity E art. Two part titles and one button are Claude's |
| A Moon of Many Faces (Selene) | Selene | 5 | A conversation over the empty gallery; a reflection found or the window (optional gather); a Keeper hung in the right-hand arch, or the frame left empty (optional keeper); where to look from; the first visitors and a last question | **Narrative approved** (Dec 22) |
| When the Stars Remember (Nyx) | Nyx | 4 | A conversation with one question; a shape (cup, ears or lantern) woken in Starfall's sky, group by group; the shape's own evening and a last question; home. Needs Nyx and all five story pages | **Narrative approved** (Dec 22) |
| Something Worth Keeping (Cinder) | Cinder | 4 | A conversation with one question; the quilt at the hearth or in the shade (previewed freely); an Ember Truffle shared, or just sitting (optional give); a last question and Cinder asleep. 36 tellings | **Approved by Eren** (Dec 22; docs/tales/CINDER_SOMETHING_WORTH_KEEPING.md). Approved nook and quilt art; Sleeping Loaf pose (CINDER-01 FP1) |

Rewards: Button gives a light and a story; Hex a colour, a light and a story; Velvet a colour, a whole look and a story; Wisp a story (*A second ring*); Cinder a story (*Something Worth Keeping*); Nyx a story (*Out of Earshot*; notes show no titles); Selene a story (*An Open Gallery*). **Human playtime is not measured.**
