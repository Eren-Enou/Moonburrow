# The household: how they are together

Shared reference for any scene with more than one familiar in it. Everything here is **[in the game]** unless marked otherwise: it comes from the household conversations, the "friends" lines and the notes in `content/household.json`, `content/companions.json` and `content/wanderings.json`. Except for Button's tale, none of it has been approved as character.

## What holds for everyone

- **[approved]** A Familiar Tale is about one familiar and the Keeper. Others may appear when they live here; none is ever required.
- They like each other. Teasing is affectionate and answered.
- Nobody is ranked, left out or waiting to be chosen. Rivalries (Selene and Velvet, Selene and Nyx) are games both enjoy.
- The Keeper does not command, collect or tame anyone, and nobody is sad when they have been away.
- Any of them may be missing from a player's burrow. A line that names someone needs `{"if": {"home": "…"}}`; `python tools/tale_preview.py report` finds the ones that forgot.

## Pairs already established

| Pair | What there is |
|---|---|
| Button and Cinder | Button counts cushions; Cinder is on one. The fussing happens around Cinder. |
| Button and Hex | The good spoon is under the hat. Button lends another: "It was getting bored in the drawer." |
| Button and Wisp | Doors opened with great courtesy, and not needed. |
| Button and Velvet | A napkin wanted to be a swan. Velvet: "The drama." |
| Button and Morel | The little red mushroom ought to have a label. |
| Button and Nyx | Eight at home, by ears. "Sixteen." |
| Morel and Hex | An enchanted, unbothered mushroom; a secret patch under a spell; "It's by the big log." |
| Morel and Wisp | Snacks Wisp drifts through. "Is it lunchtime?" "It was. It will be again." |
| Morel and Cinder | "Found a truffle!" "That's my foot." |
| Morel and Nyx | A leaf in the fur. "That's lunch." |
| Hex and Nyx | The sneaking up that never works, and that Nyx enjoys. |
| Hex and Selene | The moon may have winked. The figure in the crystal ball is her reflection. |
| Hex and Velvet | Bowing lessons, mostly into things. |
| Hex and Button, in *A Most Remarkable Accident* | A spoon that floated for an evening. "Button was very patient about it." Only when Button lives there. |
| Hex and Button, after either of Hex's tales | Glitter in the good saucepan. "That's evidence." |
| Hex and Wisp | Wisp finished the book. "That's the index." |
| Wisp and Selene | Silence, shared. The calmest she ever is. |
| Wisp and Nyx | Neither uses doors. "I use them last." |
| Wisp and Cinder | "Who's glowing?" "Sorry." "Didn't say stop." |
| Wisp and Velvet | The clothes fall through. A sheer look. |
| Wisp and Button | The door in the reeds. "It likes the squeak." |
| Selene and Velvet | Who suits candlelight better. Everyone watching is winning. |
| Selene and Nyx | The moon, on alternate nights. |
| Cinder and Nyx | The warmest dark corner. Neither admits it. |
| Cinder and Velvet | "Is the party over?" "Darling, a party is over when I sit down." |
| Velvet and Nyx | "You aren't in the mirror." "I'm behind you." |

## Pairs with nothing established

Button and Selene · Morel and Selene · Morel and Velvet · Hex and Cinder · Selene and Cinder. **[undecided]** An empty pair is not a problem to fix; it is a place where a future line can be new.

## How a conversation between them works

These describe the conversations in the game today; they are a pattern to follow, not a law.

1. Two or three lines, one joke, and it stops.
2. The last line is usually the shortest, and often belongs to a quiet one (Nyx, Cinder, Wisp).
3. Cover the names: each line should still belong to its speaker.
4. If the Keeper turns to one of them afterwards, there is one line that carries on from it (`follow`).

## Who notices what

From the "Notices" column of the [world guide](../WORLD_GUIDE.md): food and growing things, Morel; tableware and fabrics, Button; moonlight and mirrors, Selene; warmth, Cinder; lace, candles and outfits, Velvet; anything to enchant, Hex; books, dreams and reflections, Wisp; the door and the dark, Nyx.
