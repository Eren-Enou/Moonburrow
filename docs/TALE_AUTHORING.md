# Writing a Familiar Tale

A **Familiar Tale** is a short story shared with one familiar: a few parts in order, a beginning and an ending, told in that familiar's voice. It sits beside the Moon Journal, which holds the household's open-ended projects.

**No code is needed to write a tale.** Everything is in `content/tales.json`: the tale, its conversations, its arrangement scenes, its memory and its afterwords. A reward also needs its own entry in the file that owns it (see Rewards). This guide describes what the game supports **today** (December 9, 2026). Anything beyond it is listed under "Current limitations".

**Status of the content:** the framework is implemented and tested. Button's "A Place at the Table" is the reference tale. **Its words and its table art are provisional**: the developer's final narrative and approved artwork will replace them. Hex's and Velvet's tales are unchanged since December 9 (proposals: TALE_REVIEW_HEX_VELVET.md).

## Design rules (from the developer, December 9)

- A tale is about **its familiar and the Keeper**. Other familiars may appear when they live here, but a tale never requires them.
- Keep each familiar recognisable with the name covered (WORLD_GUIDE.md).
- Choices **express** something: a preference, curiosity, affection, playfulness. There are no relationship scores, morality, wrong personal preferences, bad outcomes or exclusive rewards. Different answers change **what is said**, never what the player can do or earn.
- An **inference** (a real puzzle, like Hex's ingredient) is allowed, with free, gentle misses. A matter of taste always moves on.
- Each tale should, in time, have one **distinctive interactive moment**: Button's is setting the table. How much mechanism each tale gets is decided tale by tale with the developer.
- Everything stays optional and comfortable. Nothing expires, nothing is timed, nothing is lost by stopping.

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
| `stages` | yes | The parts, in order (Stage types) |
| `ending` | yes | Lines shown when it finishes. At least one line must have no condition |
| `ending_scene` | no | A scene id: the arrangement is shown with the ending and in the memory |
| `ending_picture` | no | A picture path shown with the ending and memory (when there is no scene) |
| `practice` | no | `{"scene", "button", "prompt"}`: once the tale is finished, its card offers this scene to play with freely (below). The scene must not be one the tale keeps |
| `ending_keeper` | no | A `keeper` stage id: the Keeper chosen there is shown, framed, with the ending and in the memory |
| `memory` | no | Lines shown first when the player chooses **Remember it** |
| `afterwards` | no | Lines the familiar (or a friend, with `by`) says now and then after the tale |
| `reward` | yes | What is kept (Rewards) |
| `status` | no | A note for writers (provisional, approved...). The game ignores it |

**Identifiers.** Tale, stage, question, option, scene, category and colour ids are permanent once a build has shipped: saves store them, and a save naming a missing one is refused. Text, conditions, hints, pictures and the order of **later** stages can change freely.

**Adding a stage to a tale already in players' saves** is safe: anyone already past it simply carries on. Write later lines so the tale still reads well for them: every line that mentions an earlier answer must be conditional on it.

## Lines

Everywhere a tale has lines (opening, stage lines, replies, ending, memory, afterwards), a line is either text or an object:

```json
"Button sits down. Stands up to straighten a napkin. Sits down again, and this time stays.",
{"text": "Hex arrives late with a candle that was not on the list.", "if": {"home": "hex"}}
```

A line with `if` is said only when its test holds. **One test per line:**

| Test | True when |
|---|---|
| `{"home": "hex"}` | Hex lives here (a cameo) |
| `{"away": "hex"}` | Hex does not live here (yet) |
| `{"tale_done": "hex_spell"}` | That tale is finished |
| `{"choice": "table_for", "is": "tea"}` | The player answered `tea` to that question in this tale. `is` may be a list: `["talking", "tea"]` |
| `{"scene": "button_table_setting", "category": "cloth", "is": "lace"}` | The player put the lace cloth on the table in this tale. `is` may be a list |

Add `"tale": "<other tale id>"` to a `choice` or `scene` test to read **another** tale's record (for example, a later tale remembering Button's table).

**Placeholders** in any line:

| Placeholder | Becomes |
|---|---|
| `{friends}` | Everyone who lives here: "Button, Hex and Cinder" |
| `{others}` | Everyone but this tale's familiar |
| `{choice:seats}` | The chosen option's `word` (or its button text): "by the lantern" |
| `{scene:button_table_setting.cloth}` | The chosen scene option's `word` (or its name, lower case): "lace-edged" |
| `{keeper:guest}` | The name of the Keeper chosen at that `keeper` stage, as it was then ("your Keeper" if unnamed) |

The validator checks every test and placeholder against real familiars, tales, questions, options and scene categories.

## Stage types

Every stage has `id`, `type` and `title` (shown on the card). Optional: `hint` (one sentence), `go` (a page button: `Home`, `Wander`, `Craft`, `Decor`, `Atelier`, `Grimoire`, `Journal`, `Collections`), `lines` (said when the stage is done) and `picture` (an illustration).

| Type | Fields | How it continues |
|---|---|---|
| `conversation` | `beats` | Beats are shown one at a time. A beat is `{"lines": [...]}` (with "Carry on"), or a **question**: `{"id", "ask", "options"}`. Each option has `id`, `text` (the button), `reply` (a line or a list), optional `word` (for `{choice:}`) and `remember` (shown in the memory). **Every answer moves on.** Answers are saved as they are given; leaving mid-way resumes after the last answer. A beat may have `picture` |
| `arrange` | `scene`, `prompt` | The player arranges a scene with the familiar (below). "That's it" moves on; untouched categories keep their defaults. `lines` may test the arrangement |
| `choose` | `prompt`, `options` | One question on its own. Options as above, plus `advance`: `false` is a gentle miss (reply shown, nothing changes or is spent, the question stays open). Use `false` only for real inferences; at least one option must advance |
| `gather` | `conditions` (each with `text`), `need` | When any `need` of the conditions hold, "Tell Button" continues |
| `give` | `offerings` (recipe ids) | A button per listed treat the player has brewed. Giving spends one; treats can always be brewed again |
| `talk` | `lines` | A single line of conversation with "Listen". Prefer `conversation` |
| `keeper` | `prompt` | The player brings one of their Keepers: every Keeper is offered with its portrait, and any choice moves on. With no Keepers yet, the card points to the Atelier and the stage waits. The tale **remembers that Keeper as they were then** (TALE_KEEPER_MEMORY.md). Precede it with a `gather` stage using `keeper_changed` to have the player make or change one for the occasion |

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
| category `options` | At least two. Each: `id`, `name` (button text), optional `word` (for `{scene:}`), `reaction` (the familiar's line when chosen), `layers` |
| category `default` | Optional starting option (otherwise the first) |
| category `colors` | Optional list of `{"id", "name", "rgba": [r, g, b, 1]}`. The first is the default. Layers with `"tint": true` are multiplied by the chosen colour |
| category `color_reaction` | Optional line when only the colour changes |
| layer | `{"art": "res://…", "order": 0..1024, "tint": false}`. Lower orders are drawn first |
| `effects` | Optional combination effects: `{"id", "when": {"<category>": "<option>" or ["<option>", …]}, "layers", "reaction"}`. When every listed category holds, the effect's layers are drawn too, and the moment it comes together the familiar says its `reaction` instead of the option's own line. Needs layers or a reaction (or both). Works in tale arrangements and in practice |

### Practice scenes: experimenting with no stakes

A finished tale can offer a **practice** scene (Hex's cauldron is the provisional reference: what goes in, how it is stirred, the last word; 27 combinations, four effects). The card gets a button; the scene opens at its defaults every time; any choice is one tap; **Done** closes it. Nothing is saved, spent, scored, timed or given, so there is nothing to get wrong and nothing to grind. Every combination draws all its choices; `effects` add surprises, not rewards. Review sheet: `tools/tale_scene_review_raster.gd -- <tale> OUT.png` (docs/art-review/hex-practice-cauldron-v1.png). Tests: `tests/hex_practice_test.gd`.

### Image layer requirements

- **One frame for the whole scene.** Every layer (base and options) is a full-frame image at the same size, transparent except for its object, so layers line up with no offsets. Button's placeholder frame is 640×400; any frame works if every layer in the scene shares it.
- **PNG, WebP or SVG** under `res://assets/tales/<tale or scene>/`. Import settings as for other illustrations (lossless, no mipmaps). Keep each file under about 1 MB.
- **Tinted layers** are painted in light greys and white: they are *multiplied* by the chosen colour (white becomes exactly the colour, darker greys give shading). Leave untinted details (lace holes, glaze, flames) on separate, untinted layers.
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
  "done":   {"hex_spell": {"picks": {"ingredient": "elixir", "cast": "sung"}}}
}
```

`picks` holds answers by question id; `scenes` holds arrangements; `keepers` holds, by `keeper` stage id, the Keeper chosen there: `{"id", "name", "appearance"}`, copied when chosen. The appearance is checked exactly as a Keeper's own. Both are optional for older records. Playtest 24 saves (no answers, no scenes) stay valid. A tale finished before its scene existed is remembered with the scene's defaults. Unknown ids, options and colours make a save invalid, and it is refused rather than misread.

## Conditions

Used in `requires` (all must hold) and in gather stages (any `need` of them).

**Tale-only kinds:**

| Kind | Fields | True when |
|---|---|---|
| `familiar` | `id` | That familiar lives here |
| `found` | `ids`, optional `count` (default 1) | That many of these wander finds are found |
| `tale` | `id` | That tale is finished (tales may follow each other; loops are refused) |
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

## A complete example: Button's tale (provisional)

This is the shipped tale, word for word. It shows:
- a conversation with a question;
- conditional cameos (`home`);
- callbacks to an answer (`choice`) and to the arrangement (`scene`);
- placeholders;
- an arrangement stage;
- an ending scene, a memory and afterwords, including friends' (`by`).

```json
    {
      "id": "button_table",
      "familiar": "button",
      "name": "A Place at the Table",
      "status": "provisional: the developer's final narrative will replace this text",
      "offer": "Button has been counting something, and keeps losing count.",
      "requires": [
        {"kind": "familiar", "id": "button"}
      ],
      "opening": [
        "Button has counted everything in the burrow. Twice. Then once more, in case anything moved.",
        "There is a place for the lantern, a place for the moon window and a place for the good spoon. There is no place for you to sit.",
        "Button would like to fix that. Nothing grand: a small table, and you at it."
      ],
      "accept": "Help Button",
      "stages": [
        {
          "id": "invitation",
          "type": "conversation",
          "title": "Hear Button's plan",
          "hint": "Tap Button at Home, or carry on here.",
          "beats": [
            {"lines": [
              "Button produces a list. It is written very small, and the crossings-out are so neat they still look like a list."
            ]},
            {
              "id": "table_for",
              "ask": "Before anything else, Button would like to know: what is a table for?",
              "options": [
                {"id": "talking", "text": "For talking with someone", "word": "talking",
                 "reply": ["Button writes “talking” at the top and underlines it. Then adds, smaller: “and listening”."],
                 "remember": "You said a table is for talking, and Button listened to every word."},
                {"id": "tea", "text": "For tea, obviously", "word": "tea",
                 "reply": ["Button nods, as if you have passed a test that did not exist. “Tea” goes on the list twice."],
                 "remember": "You said a table is for tea, and Button made sure there was plenty."},
                {"id": "sitting", "text": "For sitting together and doing nothing much", "word": "sitting together",
                 "reply": ["Button considers this for a long time. It seems to be a new idea, and a slightly alarming one. It goes on the list anyway."],
                 "remember": "You said a table is for sitting together, and Button learned how."}
              ]
            },
            {"lines": [
              "“It will be a very small gathering,” Button says. “Very small. You, mostly.”",
              {"text": "Hex is already asking whether there will be candles. Button writes “candles?” in the margin, question mark and all.", "if": {"home": "hex"}},
              {"text": "Cinder has lain down where the table will go, to keep the place warm.", "if": {"home": "cinder"}},
              "First, somewhere soft to sit."
            ]}
          ]
        },
        {
          "id": "a_place",
          "type": "gather",
          "title": "Make a place to sit together",
          "hint": "Treasures are kept in Decor. Anything soft on the floor will do.",
          "go": "Decor",
          "need": 2,
          "conditions": [
            {"kind": "placed", "category": "rug", "text": "Lay a rug down"},
            {"kind": "placed", "category": "cushion", "text": "Put out a cushion"},
            {"kind": "placed", "collection": "Hearth", "text": "Bring a Hearth treasure home"},
            {"kind": "placed", "category": "lighting", "text": "Light a lamp nearby"}
          ],
          "lines": [
            "Button walks around it three times and straightens a corner that was already straight.",
            "It will do. It will more than do. Button sits down very briefly, to check."
          ]
        },
        {
          "id": "the_table",
          "type": "arrange",
          "title": "Set the table with Button",
          "hint": "Tap Button at Home, or carry on here.",
          "scene": "button_table_setting",
          "prompt": "Button has laid out everything it owns that could possibly go on a table, in rows. Choose whatever you like. Button will pretend not to have a favourite.",
          "lines": [
            "Button steps back. Steps forward. Adjusts nothing. “Yes,” Button says. “That is a table someone would like to sit at.”",
            {"text": "Button touches the lace edge once, to make sure it is real.", "if": {"scene": "button_table_setting", "category": "cloth", "is": "lace"}},
            {"text": "Button checks the candles are exactly the same height, and they are, because Button cut them.", "if": {"scene": "button_table_setting", "category": "centre", "is": "candles"}}
          ]
        },
        {
          "id": "on_the_table",
          "type": "give",
          "title": "Put something on the table",
          "hint": "Any treat from Craft will do: a biscuit, a tea, a truffle or a macaron.",
          "go": "Craft",
          "offerings": ["clover_biscuit", "dreamcap_tea", "ember_truffle", "midnight_macaron"],
          "lines": [
            "Button places it in the exact centre. Then a little to the left. Then back to the exact centre, which was correct the first time."
          ]
        },
        {
          "id": "seats",
          "type": "choose",
          "title": "Decide where you sit",
          "prompt": "Button has set a place for you and a place for Button, and is quietly agonising about where they go. Where would you like to sit?",
          "options": [
            {"id": "lantern", "text": "Nearest the lantern", "word": "by the lantern",
             "reply": "The lantern seat is the best seat. Button has been saving it, and is relieved somebody finally asked.", "advance": true},
            {"id": "window", "text": "By the moon window", "word": "by the moon window",
             "reply": "Button moves your cushion so the moon can see you properly. Then moves it back one whisker.", "advance": true},
            {"id": "anywhere", "text": "Wherever Button thinks best", "word": "right beside Button",
             "reply": "Button goes pink to the ears, which is a sort of thank you, and puts you right beside Button's own cushion.", "advance": true}
          ]
        }
      ],
      "ending": [
        "The table is laid with the {scene:button_table_setting.cloth} cloth, the {scene:button_table_setting.tea} tea things and {scene:button_table_setting.centre} in the middle. You sit {choice:seats}.",
        "Button sits down. Stands up to straighten a napkin. Sits down again, and this time stays.",
        {"text": "Hex arrives late with a candle that was not on the list. Button allows it.", "if": {"home": "hex"}},
        {"text": "Velvet drifts in, admires the {scene:button_table_setting.cloth} cloth at length, and leaves before anyone can offer a chair.", "if": {"home": "velvet"}},
        {"text": "Cinder is asleep underneath the table, which Button decides counts as attending.", "if": {"home": "cinder"}},
        {"text": "Wisp turns up halfway through, not sure how, and is given a biscuit without questions.", "if": {"home": "wisp"}},
        {"text": "For a while nobody does anything much. Button discovers that this is allowed.", "if": {"choice": "table_for", "is": "sitting"}},
        {"text": "You talk about small things. Button listens to all of them, and remembers the spoon.", "if": {"choice": "table_for", "is": "talking"}},
        {"text": "The tea is exactly right. Button says so twice.", "if": {"choice": "table_for", "is": "tea"}},
        "Button counts again. Everyone who matters is here. Button does not say anything for a while, which is how you know."
      ],
      "ending_scene": "button_table_setting",
      "memory": [
        "The evening Button set a table for you."
      ],
      "afterwards": [
        "Button has kept the table just as you left it. Nobody is allowed to move the {scene:button_table_setting.centre}.",
        "“We could sit at the table again,” Button says. “Not for any reason. Just to sit.”",
        {"text": "Button has started a second list. It is titled “Next time”.", "if": {"choice": "table_for", "is": ["talking", "tea"]}},
        {"text": "Button sat down for a whole minute today, on purpose, and did nothing at all.", "if": {"choice": "table_for", "is": "sitting"}},
        {"by": "hex", "text": "Hex says the candle at Button's table was the best spell Hex has cast all month, and nobody argues."},
        {"by": "velvet", "text": "Velvet says Button's table was the best-dressed thing in the burrow, after Velvet."}
      ],
      "reward": {"light": "supper_lamps", "note": "button_supper"}
    }
```

And its scene, from the `scenes` list (placeholder art, `assets/tales/placeholder/button_table/`):

```json
  "scenes": [
    {
      "id": "button_table_setting",
      "name": "Button's table",
      "status": "placeholder art: assets/tales/placeholder/button_table/README.md",
      "base": [{"art": "res://assets/tales/placeholder/button_table/table.svg", "order": 0}],
      "categories": [
        {
          "id": "cloth",
          "name": "Tablecloth",
          "color_reaction": "Button holds the colour up to the lantern, and nods.",
          "colors": [
            {"id": "oat", "name": "Oat", "rgba": [0.93, 0.86, 0.72, 1]},
            {"id": "rose", "name": "Rose", "rgba": [0.9, 0.66, 0.72, 1]},
            {"id": "moss", "name": "Moss", "rgba": [0.62, 0.74, 0.56, 1]},
            {"id": "midnight", "name": "Midnight", "rgba": [0.42, 0.44, 0.68, 1]}
          ],
          "options": [
            {"id": "linen", "name": "Plain linen", "word": "plain linen", "reaction": "Button smooths it flat. “Plain is honest,” Button says, approvingly.",
             "layers": [{"art": "res://assets/tales/placeholder/button_table/cloth_plain.svg", "order": 10, "tint": true}]},
            {"id": "gingham", "name": "Gingham", "word": "gingham", "reaction": "Button counts the squares. There are the right number.",
             "layers": [{"art": "res://assets/tales/placeholder/button_table/cloth_gingham.svg", "order": 10, "tint": true}]},
            {"id": "lace", "name": "Lace-edged", "word": "lace-edged", "reaction": "Button lifts a corner to check that the lace underneath is just as good. It is.",
             "layers": [{"art": "res://assets/tales/placeholder/button_table/cloth_lace.svg", "order": 10, "tint": true}]}
          ]
        },
        {
          "id": "tea",
          "name": "Tea set",
          "options": [
            {"id": "moon", "name": "Moon-glazed pot", "word": "moon-glazed", "reaction": "Button turns the teapot so the moon on it faces you.",
             "layers": [{"art": "res://assets/tales/placeholder/button_table/tea_moon.svg", "order": 20}]},
            {"id": "mismatched", "name": "Mismatched cups", "word": "mismatched", "reaction": "None of the cups match. Button says this is on purpose, and lines them up by height.",
             "layers": [{"art": "res://assets/tales/placeholder/button_table/tea_mismatched.svg", "order": 20}]},
            {"id": "thimbles", "name": "Thimble cups", "word": "thimble-sized", "reaction": "The cups are very small. Button says this means more tea, more often.",
             "layers": [{"art": "res://assets/tales/placeholder/button_table/tea_thimble.svg", "order": 20}]}
          ]
        },
        {
          "id": "centre",
          "name": "Centrepiece",
          "options": [
            {"id": "candles", "name": "Three candles", "word": "three short candles", "reaction": "Three candles: one for you, one for Button, and one in case.",
             "layers": [{"art": "res://assets/tales/placeholder/button_table/centre_candles.svg", "order": 30}]},
            {"id": "flowers", "name": "Wildflowers", "word": "a jar of wildflowers", "reaction": "Button arranges the wildflowers so that none of them is at the back.",
             "layers": [{"art": "res://assets/tales/placeholder/button_table/centre_flowers.svg", "order": 30}]},
            {"id": "moss", "name": "Glowing moss", "word": "a bowl of glowing moss", "reaction": "The moss glows a little brighter when Button pats it.",
             "layers": [{"art": "res://assets/tales/placeholder/button_table/centre_moss.svg", "order": 30}]}
          ]
        }
      ]
    }
  ]
```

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

- **One question per beat**, and answers do not branch into different stages: every path goes through the same parts. Different answers change lines, not structure.
- **Tests are single**: a line has one test. Combine by writing two lines, or by testing a list of answers with `is`.
- **Scenes** have fixed categories and full-frame layers only: no dragging, positions, scaling or free placement (deliberately not a decoration editor). Up to 4 scenes per tale.
- **Colours** are per category, from the scene's own list, not the Keeper colours.
- **Keepers in tales**: one Keeper per `keeper` stage, shown as their own framed portrait. Drawing a Keeper *inside* a scene (wearing the chosen mask, say) needs layers made for the portrait frame; not built.
- **Afterwords** are said every third tap at Home; there is no per-line frequency.
- **Pictures** are static images. There is no animation or sound per beat (the tale uses the existing "discovery" cue).
- **Rewards** are colours, looks, lights and stories. Painted pieces as rewards need art approval first.
- Words and art marked `status: provisional` must be reviewed by the developer before the gift.

## Writing and pacing

Follow WORLD_GUIDE.md: short, concrete, the joke in the last clause, no obligation words ("needs", "must", "hurry"), and a familiar recognisable with the name covered.

- **Three to five parts.** Each part asks for one kind of thing. Mix them: a find, a treasure, a treat, a Keeper, a choice. Two tales should not lean on the same activity.
- **Ask for what the player probably has, or nearly has.** The tales currently reuse existing finds, Decor treasures, treats and Keepers. Never raise a cost to make a tale longer.
- **A choice should be either a real inference** (the clues point to one answer; a wrong guess teaches, costs nothing) **or a matter of taste** (every option moves on, each with its own warm reply). Never grade beauty or a Keeper.
- **The ending is the payoff:** a small scene with the familiar and the Keeper, with cameos from friends who live here, and a reward the player can use.
- **Stay in the established story.** No curses, danger, tragedy, real people or memorials. The Keeper before you stays a warmth to inherit, never a mystery.

## The tales so far (December 9, 2026)

| Tale | Requires | Parts | What the player does | Status |
|---|---|---|---|---|
| A Place at the Table (Button) | Button | 5 | A conversation with one question; any 2 of 4 placements; set the table (3 categories, 9 options, 4 cloth colours); give 1 treat; choose a seat | Reference tale. **Text and art provisional** |
| An Unfinished Spell (Hex) | Hex | 4 | Any 2 of 4 clues; 1 inference (free misses); give 1 ghostlight elixir; 1 choice of 3 | Unchanged; see TALE_REVIEW_HEX_VELVET.md |
| The Forgotten Masquerade (Velvet) | Velvet | 4 | Any 2 of 4 ruins finds; any 2 of 4 room ideas; change any Keeper; 1 choice of 4 | Unchanged; see TALE_REVIEW_HEX_VELVET.md |

Rewards: Button gives a light and a story; Hex a colour, a light and a story; Velvet a colour, a whole look and a story. **Human playtime is not measured.**
