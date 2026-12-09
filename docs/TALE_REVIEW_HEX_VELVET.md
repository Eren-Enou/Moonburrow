# Hex and Velvet: review and proposals (December 9, 2026)

**Status:** proposals only. Neither tale has been changed. Their stories, gameplay and saved ids are preserved until the developer gives the final narrative. Each proposal says whether the framework supports it **today** (content only) or needs a **small code addition** (needs approval).

The design rules are the developer's (TALE_AUTHORING.md, "Design rules"): choices express something; no wrong personal preferences; different answers change what is said, not what is earned; one distinctive interactive moment per tale.

## Hex: "An Unfinished Spell"

**Today:**
1. Any 2 of 4 clues (ruins finds or an Arcane treasure).
2. A **single-answer inference**: "something that shines, but was never lit". The candle and the truffle are gentle misses; the elixir advances.
3. Give a ghostlight elixir.
4. Choose how to cast it (whisper, sung or shouted; every option advances).

**What works:** the inference is fair (the clue points to one answer), the misses are funny and free, and the casting choice is pure taste.

**What could be better:** a miss is forgotten the moment it happens. Experimenting is the fun of Hex, but the tale only rewards being right. The goal asks for ingredient experiments that produce different amusing results without a single correct response.

### Proposal H1 — every experiment counts (content only, recommended)

Turn the inference into **Hex's experiments**: a `conversation` stage with two questions.
- **First:** "What shall we try first?" Candle, truffle, elixir, or a fourth idea such as moonwater. **Every answer moves on**, each with its own small disaster or delight. The candle makes the cushion hum. The truffle makes everything smell faintly of toast.
- **Then:** "And to finish it?" The same choices, minus the first.

The ending and memory remember both (`{"choice": "first_try", "is": …}`):
- "The cushion is still humming"
- "The burrow smells slightly of toast, which Hex insists was intentional"

**Different pairs give a different spell, and every spell works.** The clue's answer, the elixir, can still be honoured: if either try was the elixir, Hex says "of course, it shines but was never lit" (a callback).

- **Saves:** keep a question with id `ingredient` and an option `elixir`. Hex's finished records (`"ingredient": "elixir"`) then stay valid. The `brew` give stage can stay, or accept any of the tried treats.
- **No code needed.** Everything above uses conversation questions, `choice` tests and `{choice:}` placeholders.

### Proposal H2 — Hex's cauldron (content only, with art)

An `arrange` scene for the distinctive moment: **Hex's cauldron**.
- **Categories:** what goes in (three ingredients), what it is stirred with (a spoon, a wand or a feather) and the colour of the smoke.
- **Reactions:** every option gets one from Hex ("The feather is too excited. Hex stirs anyway").
- **Ending:** describes the spell by its parts: "a {scene:hex_cauldron.smoke} puff, smelling of {scene:hex_cauldron.ingredient}".

This needs cauldron art layers (a frame plus 9 option layers) and fits the scene system as built. It could replace or follow H1's experiments. **Recommended only if the developer wants a second arranging tale**: Button's table already shows the mechanic, and Hex's distinctive moment might better stay a conversation.

## Velvet: "The Forgotten Masquerade"

**Today:**
1. Any 2 of 4 ruins finds.
2. Any 2 of 4 room ideas (Gothic or Dream treasures, lamps, an evening light).
3. Create or change any Keeper.
4. Choose a mask (moth, rose, stars or none; all advance).

The ending is two lines: everyone comes, and Velvet announces them.

**What works:** the tale uses the Keeper creator without judging it, and every mask is accepted.

**What could be better:**
- The masquerade itself happens off-stage, in one sentence.
- The Keeper the player dressed up is never shown.
- The mask chosen is never mentioned again.

### Proposal V1 — the announcements (content only, recommended)

Rewrite the ending as **Velvet at the door**: one conditional line per friend who lives here, each in Velvet's voice.
- "Hex, in a hat that is mostly ambition."
- "Cinder, who came as a cushion."

Then the Keeper last, in the chosen mask (`{choice:mask}` with a `word` on each option): "And our Keeper, in moth-wing silk." Add a `memory`, and `afterwards` lines for Velvet and a friend or two ("Velvet is still announcing people at the door, out of habit").

All supported now: `home` tests, `{choice:}`, `by`.

### Proposal V2 — show the Keeper at the ball (small code addition, needs approval)

Two small additions would let the masquerade show the player's own creation:
- **A `{keeper}` placeholder:** the name of the Keeper saved during the "Come as someone" stage. The stage already remembers which Keepers existed, so this is a small domain function.
- **A Keeper portrait as an ending picture** (`"ending_keeper": true`): the ending and memory draw that Keeper with the existing portrait renderer, inside a masquerade frame illustration.

Nothing about the Keeper is graded; the tale shows what the player made. Estimated size: about a day, with tests. It needs a frame illustration (or reuses the sanctuary portrait frame).

### Proposal V3 — dress the ballroom (content only, with art)

An `arrange` scene for the room stage, replacing or following the "any 2 of 4" room ideas:
- **Categories:** drapes, candles and the music (a gramophone, a moth quartet, or Wisp humming).
- **Reactions** from Velvet on each.
- **Ending:** describes the room.

This needs ballroom art. It overlaps with Button's table as a mechanic, so it is offered only if the developer wants the masquerade to be Velvet's distinctive moment instead of the Keeper's costume.

## Recommendation

1. **H1 and V1 first.** They are content-only, keep every saved id, need no art and fit the new rules directly. They can be written as soon as the developer has the final narrative.
2. **V2 if approved.** It is the most satisfying way to reflect the Keeper's creative decisions, for a small, testable code change.
3. **H2 and V3 only with art,** and only if the developer wants more arranging moments. Keep each tale's distinctive moment different:
   - Button: arranging;
   - Hex: experimenting;
   - Velvet: dressing up and being announced.
