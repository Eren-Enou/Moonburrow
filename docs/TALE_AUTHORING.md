# Writing a Familiar Tale

A **Familiar Tale** is a short authored story with one familiar, told in a few parts. It is the game's second kind of goal, beside the Moon Journal:

| | Moon Journal project | Familiar Tale |
|---|---|---|
| Shape | Any two of several ideas, in any order | Parts in order, with a beginning and an ending |
| Voice | The household's | One familiar's |
| Asks for | Whatever the player already likes doing | A particular mix: a find, a treasure, a treat, a choice |
| Ends with | A colour (sometimes a light) | Any of: a colour, a look, a light, a Grimoire story |

Both are optional. Both read the live game: nothing is tracked twice, and both can be true at once (a placed rug can count for a project and a tale).

**No code is needed to add a tale.** Everything is in `content/tales.json`, plus the reward's own entry in the content file that owns it.

## Where players meet tales

- **Moon Journal page**, section "Familiar Tales", above the projects. One card per tale: begun, ready to begin or finished. Tales whose familiar has not arrived are only counted ("2 more tales begin as friends arrive").
- **Home**: tapping the familiar opens its tale when the tale can begin, or when its current part is a conversation or a choice. "Not now" changes nothing and makes later taps ordinary conversation for that session.
- **Home ideas card**: the most useful next step of any tale comes first.
- **Home journal entry**: "Moon Journal · 1 tale to tell".

There is no extra navigation tab.

## The file

```json
{
  "id": "button_table",                 // permanent once shipped
  "familiar": "button",                 // whose tale it is
  "name": "A Place at the Table",
  "offer": "Button has been counting something, and keeps losing count.",
  "requires": [                         // all must be true to offer the tale
    {"kind": "familiar", "id": "button"},   // required: its own familiar lives here
    {"kind": "friends", "count": 2}
  ],
  "opening": ["line", "line", "line"],  // shown when the player hears them out
  "accept": "Help Button",              // the button that begins the tale
  "stages": [ ... ],                    // one or more parts, in order
  "ending": ["line", "line"],           // {friends} becomes "Button, Morel and Cinder"
  "reward": {"light": "supper_lamps", "note": "button_supper"}
}
```

**Identifiers.** Tale ids and stage ids are lowercase letters, digits and underscores. **Once a build with a tale has shipped, never rename or remove its id, its stage ids or its option ids.** Saves store them, and a save naming a missing one is refused. You can still edit text, conditions, hints and order of later stages freely.

## Stage types

Every stage has `id`, `type` and `title` (the short goal shown on the card). Optional: `hint` (one sentence of guidance) and `go` (a page the card offers a button for: `Home`, `Wander`, `Craft`, `Decor`, `Atelier`, `Grimoire`, `Journal`, `Collections`).

| Type | Fields | How it continues |
|---|---|---|
| `gather` | `conditions` (each with `text`), `need`, optional `lines` | When any `need` of the conditions are true at once, the card offers "Tell Button". The familiar's `lines` follow |
| `give` | `offerings` (recipe ids), optional `lines` | A button per listed treat the player has brewed. Giving spends exactly one. Treats can always be brewed again |
| `choose` | `prompt`, `options` | Each option has `id`, `text`, `reply`, `advance`. `"advance": false` is a gentle miss: the reply is shown, nothing changes, nothing is spent, the question stays open. At least one option must advance. The option chosen is kept in the finished record |
| `talk` | `lines` | A plain conversation; "Listen" moves on |

**Make every gather stage finishable in more than one way** (`need` smaller than the number of conditions) unless the single condition is itself flexible, as with `keeper_changed`.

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

## Checking your tale

```powershell
python tools/agent_session.py run --agent claude -- .tools/godot/Godot_v4.5.2-stable_win64_console.exe --headless --audio-driver Dummy --path . --script tests/tales_test.gd
```

The game also refuses to start with invalid tales and prints every problem. The checks catch:
- duplicate tale, stage or option ids;
- unknown familiars, finds, treats, treasures, lights, collections and condition kinds;
- a gather stage that asks for more than it lists, or a choice with no way forward (both unfinishable);
- a tale that does not wait for its own familiar;
- requirement loops between tales;
- a reward that is missing, given twice, or already given by a find, project or treat.

`tests/tales_test.gd` also plays every shipped tale through.

## Writing and pacing

Follow WORLD_GUIDE.md: short, concrete, the joke in the last clause, no obligation words ("needs", "must", "hurry"), and a familiar recognisable with the name covered.

- **Three to five parts.** Each part asks for one kind of thing. Mix them: a find, a treasure, a treat, a Keeper, a choice. Two tales should not lean on the same activity.
- **Ask for what the player probably has, or nearly has.** The tales currently reuse existing finds, Decor treasures, treats and Keepers. Never raise a cost to make a tale longer.
- **A choice should be either a real inference** (the clues point to one answer; a wrong guess teaches, costs nothing) **or a matter of taste** (every option moves on, each with its own warm reply). Never grade beauty or a Keeper.
- **The ending is the payoff:** a small scene with everyone who lives here (`{friends}`), and a reward the player can use.
- **Stay in the established story.** No curses, danger, tragedy, real people or memorials. The Keeper before you stays a warmth to inherit, never a mystery.

## The three tales so far (December 9, 2026)

Counts are from the content, measured by `tests/tales_test.gd`. **Human playtime is not measured.**

| Tale | Requires | Parts | Player actions inside the tale | What it draws on |
|---|---|---|---|---|
| A Place at the Table (Button) | Button and one other friend | 3 | Any 2 of 4 placements; give 1 treat (4 accepted); 1 choice of 3 | Decor, Craft, conversation |
| An Unfinished Spell (Hex) | Hex | 4 | Any 2 of 4 clues (finds or a treasure); 1 inference (wrong guesses free); give 1 ghostlight elixir; 1 choice of 3 | Wander, Decor, inference, Craft |
| The Forgotten Masquerade (Velvet) | Velvet | 4 | Any 2 of 4 ruins finds; any 2 of 4 room ideas (treasures or a light); create or change any Keeper; 1 choice of 4 | Wander, Decor, lights, the Keeper creator |

Rewards: Button gives a light and a story; Hex a colour, a light and a story; Velvet a colour, a whole look and a story.
