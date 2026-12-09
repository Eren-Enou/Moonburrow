# The five remaining Familiar Tales: readiness, authoring and art requirements

Reviewed December 9, 2026 against the briefs in [TALE_BRIEFS.md](../TALE_BRIEFS.md) and the engine on `feat/keepers-atelier`. **The narratives are not written or finalised here**; this says what each brief can use today, what needs a small extension, and what the writer and the art workspace need to supply. Format and rules: [TALE_AUTHORING.md](../TALE_AUTHORING.md). Reference implementation: Button ([approved](BUTTON_A_PLACE_AT_THE_TABLE.md), [notes](BUTTON_IMPLEMENTATION_NOTES.md)).

## What every tale can now use

| Feature | Use it for |
|---|---|
| `conversation` with questions (one may end the stage) | Dialogue, choices that are remembered |
| `choose` (several-line prompt; optional gentle misses) | One question; inferences |
| `gather` (any N of M conditions) | Doing things in the rest of the game |
| `give` (`remembers`, `chosen_by`) | Sharing a treat; the one really shared is remembered |
| `arrange` scenes (layers, reactions, combination `effects`) | Making something together; shown in the ending and memory |
| `keeper` stage, `{keeper:…}`, `ending_keeper` | Bringing a Keeper; their portrait in the ending and memory, as they were |
| `practice` scene | A no-stakes toy after the tale (Hex's cauldron) |
| `picture` on stages and beats, `ending_picture` | Illustrations (16:10, full width) |
| Conditional lines, cameos (`home`), `by` afterwords | Who lives here, what was chosen |
| `retired` ids | Rewriting a tale already in saves |

All five ids lists in the briefs were checked: every find, treasure, collection, light and count they name exists.

## Support matrix

| Brief element | Morel | Wisp | Selene | Cinder | Nyx |
|---|---|---|---|---|---|
| Opening, conversation, choice of taste | ✓ | ✓ | ✓ | ✓ | ✓ |
| Wander finds | ✓ grove (`moss_*`) | ✓ Moonwater (`water_*`) | ✓ `water_mirror` / `meadow_starglass` | — | — |
| Room, lights, collections | ✓ Woodland, Mushroom Terrarium | ✓ lighting, `candlelit` / `lantern_festival` | ✓ hung portraits, Midnight | ✓ placed ×3, collections ×2, Hearth or cushion | ✓ Midnight, hung, `deep_night`, friends ×8 |
| Keepers | — | — | ✓ `keepers` ×2 or `keeper_changed`; **new:** a `keeper` stage puts a chosen portrait in the ending | — | — |
| Forage board | ✓ **`grown` (added Dec 9)** | — | — | — | — |
| Treat given | ✓ Dreamcap Tea | — | — | ◐ "optional" Ember Truffle | — |
| Requires more than the familiar | — | — | — | — | ✓ `story` ×5, optional `tale` |
| Reward | look (new entry) | light (new entry) | look (new entry) | light (new entry) | colour (new entry) |

✓ supported today · ◐ needs a small decision or extension · — not used

## Per tale

### Morel — The Garden That Dreamed
- **Supported:** grove finds (any 2), the wrong-theory `choose` (all advance), "grow or keep" as a `gather` of `grown` (fungal, tier 3), a Woodland treasure placed and the Mushroom Terrarium placed (any 2), a `give` of Dreamcap Tea.
- **Implemented for this brief:** the `grown` condition (board or basket, family and minimum tier; nothing spent). Tests in `tests/tales_test.gd`.
- **Out of reach, keep as words:** "grows overnight" (there is no passage of time); write it as having happened.
- **Writer supplies:** opening, three theories with Morel's replies, stage titles and hints, Dreamcap lines, the ending (one proud mushroom, named), memory and afterwords.
- **Art:** none required. Optional: an `ending_picture` of the proud mushroom (16:10, 1280×800 master). Reward look: existing pieces + `fern_shadow` (data only).
- **Watch:** "Avoid anything about eating unknown mushrooms as advice."

### Wisp — Where the Lanterns Go
- **Supported:** conversation; lighting placed or an evening light (any 1 of 2); Moonwater finds (any 2); the four-answer choice (all advance).
- **Out of reach, keep as words:** lanterns "somewhere else in the morning", "back by morning" (no day cycle). It suits Wisp's vagueness.
- **Writer supplies:** all lines; keep the door and the "someone" unexplained (WORLD_GUIDE.md).
- **Art:** none required. Optional: one stage `picture` (a lantern drifting over the water), or an `ending_picture`. Reward light *Lanterns elsewhere*: an atmosphere entry (name, light colour, description); no art.
- **Note:** `water_otherside` (Wisp's door, painted Dec 9) already shows "stone steps… a warm round window"; the tale's ending should agree with it, not explain it.

### Selene — A Moon of Many Faces
- **Supported:** the moon found twice (any 1 of 2 finds); 2 Keepers or a Keeper changed; portraits hung plus a Midnight treasure (any 2 of 3); the reveal choice.
- **New fit (Milestone 2):** a `keeper` stage ("Whose face goes in the middle of the gallery?") and `ending_keeper` frame **one chosen Keeper's portrait** in the ending and memory, kept as they were. This is the "portraits, not fashion" focus the brief asks for, with no new system. Optional; the brief works without it.
- **Writer supplies:** all lines; Selene's reveal per option.
- **Art:** none required (the portrait renderer draws the Keeper). Optional: a gallery-wall `picture`. Reward look *Astral*: existing pieces + `astral` or `nebula` (both exist) — note "every colour has exactly one source", so a new colour entry if those are already given elsewhere.
- **Watch:** never grade the portraits or ask for one exact appearance (the keeper stage accepts any Keeper).

### Cinder — Something Worth Keeping
- **Supported:** inspecting the room (3 treasures placed or 2 collections); the warmest spot (Hearth treasure or a cushion); the verdict choice (all advance, one-word replies).
- **Needs a decision:** "Optional depth: give an Ember Truffle". The engine has no optional stages. Choices:
  1. **Leave it out** (recommended: simplest, no new objective);
  2. make it required (adds an objective, against the brief's tone);
  3. a small extension: a `give` stage with a "Not this time" button that moves on without spending (half a day, with tests).
- **Writer supplies:** all lines; keep Cinder terse ("Adequate.").
- **Art:** none required. Optional: an `arrange` scene would turn "what is worth keeping" into a choice of objects, but that changes the brief's shape; not recommended. Reward light *Banked embers*: an atmosphere entry. A painted keepsake later is P3 and needs approval.

### Nyx — When the Stars Remember
- **Supported:** requires Nyx and 5 story pages (optionally two tales finished); conversation; the four-answer choice; any 2 of Midnight placed, a portrait hung, `deep_night`, all 8 friends.
- **Watch:** "every friend home" (8) is late-game; as one of "any 2 of 4" it never gates the tale.
- **Out of reach, keep as words:** the door "open a crack" (Home does not show doors).
- **Writer supplies:** all lines, one at a time (Nyx's voice).
- **Art:** Optional but valuable: an `ending_picture` of the new constellation over Starfall (16:10; it could reuse a crop of `starfall-painted-v1.png` plus stars). Reward colour *Remembered sky*: a palette entry (name, rgba); no art.
- **Watch:** not about the earlier Keeper's story.

## Common art rules (for any optional picture)

- `picture` and `ending_picture`: one image, 16:10, shown at the dialog's width and about 250 units tall (≈ 533 × 333 pixels on the test phone). Master 1280 × 800, production 960 × 600 PNG. Opaque is fine.
- Scenes: see [BUTTON_ART_SPEC.md](BUTTON_ART_SPEC.md) (one shared frame, layer orders, transparency, validation).
- No picture is required for any of the five to be complete.

## Effort (after the narrative is written)

| Tale | Engineering | Content entry and tests |
|---|---|---|
| Morel | none further | ~½ day |
| Wisp | none | ~½ day |
| Selene | none (keeper stage optional) | ~½ day |
| Cinder | none, or ~½ day for the skippable give | ~½ day |
| Nyx | none | ~½ day |

Each also needs its rewards added to the wardrobe/sanctuary/wanderings data, a pass of the journey bot, and a phone check. **The December 20 freeze:** all five fit if the narratives arrive by about December 16; after that, ship the finished ones and keep the rest for an update.
