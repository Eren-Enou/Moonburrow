# Hex — A Most Remarkable Accident

> **Second dialogue pass, December 23, 2026:** the developer approved a second editorial pass, which changed 28 lines of this tale (four of them in the singing stone). This document is kept as it was first approved. The game's words are in `content/tales.json`; what changed, and why, is in [DIALOGUE_PASS_2.md](DIALOGUE_PASS_2.md).

Moonburrow · Familiar Tale production reference · December 11, 2026

**Approval:** The developer approved the character voice, story, beats and production direction. Dialogue remains open to later refinements. This document preserves the approved draft; technical details below are implementation proposals, not evidence of implementation. Replace neither the core story nor its interaction without discussion.

## Character bible

Hex is a curious scholar with an inventor's imagination: usually composed, observant and thoughtful, becoming animated when something genuinely interesting happens. Hex studies magic because it is fascinating, invents things because it is enjoyable, and shares discoveries because excitement is better with company. Discovery is more rewarding than certainty. Hex experiments intuitively, observes carefully, and sometimes forms theories prematurely or follows tangents. Enjoys solitude and curious company. Keeps unexplained objects and beautiful unexpected results. Humor comes from serious observations about ridiculous phenomena. Affection is expressed by sharing specimens, discoveries and unfinished ideas.

Habits: labels collections descriptively; leaves blank pages between notebook entries; occasionally stops mid-conversation to examine something; keeps failed experiments if beautiful or peculiar; favors a writing instrument whose ink changes color unpredictably. Describing accidents as intentional remains a recognizable occasional joke, not the foundation of the personality.

Voice examples:
- Ordinary: “I've been comparing the crystals from the ruins. They're quite alike, until you listen to them.”
- Excited: “Wait. Did you see that? Oh, wonderful. Do it again.”
- Incorrect theory: “Well, that complicates things rather pleasantly.”
- Affection: “Here, have a look. You're the first person I've shown this to.”

Boundaries: not stupid, malicious, destructive, frantic, indifferent to others, or desperate to demonstrate competence. Hex's theories are not necessarily facts about Moonburrow. No need to resolve every mystery. No character flaw must be corrected by the Keeper.

## Act I — The Stone That Sang

Hex is sitting beside a small collection of stones. Most are neatly arranged, but one rests on a folded piece of cloth.

**Hex:** “Would you sit here a moment? There's something I'd like you to hear.”

For a little while, nothing happens.

**Hex:** “It usually does it when I'm not paying attention.”

Hex deliberately looks in the opposite direction. A small, clear note rings from the stone. Hex turns around immediately.

**Hex:** “There!”

The stone is unremarkable in appearance. Smooth, dark, and crossed by a thin mineral vein that catches the moonlight.

**Hex:** “I found it among the ruins. I thought it was rather pretty, so I brought it home.”

**Hex:** “It wasn't until I set it beside my other things that it began doing that.”

Keeper choice (all advance):

- “Perhaps it's trying to say something.” — “Possibly. Though its vocabulary appears to be rather limited. We mustn't hold that against it.”
- “Maybe it likes making music.” — “I hadn't considered that it might simply enjoy the sound. That's a lovely thought.”
- “Have you tried making a noise back?” — “I have, actually. But perhaps it would appreciate a different voice.” The Keeper and Hex imitate the sound. The stone remains perfectly quiet. “A discerning conversationalist, apparently.”

Hex opens a notebook to a page containing several small sketches of the stone.

**Hex:** “I've noticed it behaves differently depending on what I leave beside it.”

**Hex:** “I'd quite like to find out what else it can do. Would you help me?”

Journal objective: Investigate the unusual stone with Hex.

## Act II — A Few Curious Things

Hex leads the Keeper to a little workbench, where several collected objects have been laid out. Unlike Button's carefully coordinated tableware, Hex's collection is organized according to associations that aren't immediately apparent to anyone else.

**Hex:** “I've chosen four things that might interest our little friend.”

| Specimen | Hex's explanation |
|---|---|
| A little flame | “Fire is particularly responsive to its surroundings. I suspect it's quite curious itself.” |
| A vial of moonwater | “It reflects things even when there isn't quite enough light. I haven't worked out how.” |
| A curious crystal | “This one hums when certain other crystals are nearby. They seem to get along.” |
| A little cushion of moss | “It grows toward things I wouldn't expect it to. I wonder what it notices that we don't.” |

Keeper question (any advances):
- “How do you know what will happen?” — “I don't. I have some ideas, but I'd rather not spoil them by becoming too attached.”
- “What if nothing happens?” — “Then we'll know something we didn't know before. Though I might fetch a different stone.”
- “Which one is your favorite?” — “Today? The moss. Yesterday it was the crystal. I try not to make promises.”

**Hex:** “Let's see how the stone responds when we bring two things close to it.”

**Hex:** “Choose whichever you find most interesting.”

Hex supplies all four specimens. No gathering, crafting, unlock requirement beyond Hex's arrival, or resource expenditure. This is an invitation, not an errand.

## Act III — The Remarkable Experiment

The stone remains at the center of the workbench. The Keeper places two distinct specimens beside it, chooses how to encourage a response, and observes. Nothing is brewed, destroyed or consumed. The same unordered pair has the same phenomenon regardless of left/right placement. All six pairs succeed. Three methods change presentation, not value. Unlimited attempts, no score, timer, collection checklist, failure, or exclusive reward. One observed experiment is selected to remember; the player can keep experimenting until ready.

### Phenomena and exact reactions

| Pair | Name | Description | Hex's reaction | Sound |
|---|---|---|---|---|
| Flame + Moonwater | The Rain of Little Lanterns | Drops of moonwater rise from their vessel, each carrying a tiny golden light. | “Oh! They aren't putting one another out. Look, that one's floating higher than the others.” | A soft, hollow bell. |
| Flame + Crystal | The Wandering Sparks | Small crystalline stars emerge from the stone and drift around the flame. | “They're ringing when they meet! Wait, wait. I think they're answering one another.” | Several delicate chimes. |
| Flame + Moss | The Hearthbloom | Tiny amber flowers unfold across the moss, glowing like candle flames. | “They're warm! Not hot, just warm. Imagine a whole garden of these.” | A warm, low note. |
| Moonwater + Crystal | The Moon's Echo | Ribbons of reflected moonlight unfurl around the stone, passing gently through one another. | “That's extraordinary. The reflection is moving before the light does.” | A clear note with a distant echo. |
| Moonwater + Moss | The Floating Garden | Little islands of moss lift into the air, carrying suspended droplets beneath them. | “Oh, look at their roots! I wonder whether they even know they're floating.” | A gentle, watery trill. |
| Crystal + Moss | The Singing Meadow | Translucent crystal flowers grow from the moss and ring in a delicate, irregular melody. | “A botanical instrument! This raises several entirely new questions.” | A series of soft musical notes. |

### Methods

- Whisper to it: The phenomenon appears slowly and gently.
- Hum softly: The phenomenon moves in a soft, rhythmic pattern.
- Call to it: The phenomenon appears in an exuberant little flourish.

These are UI choices, not microphone input. No actual vocal performance is required. Use distinct silhouettes and motions rather than merely recoloring one effect. No explosions or combat magic; use modest, readable, gentle effects and existing audio settings.

Suggested UI: two specimen slots, three methods, “Observe the stone”, result description, Hex's reaction, “Remember this discovery” and option to try again. Selecting a new configuration must not silently change the saved favorite; only an explicit selection replaces it.

Repeated experimentation lines:
- First discovery: “Oh, I wasn't expecting that at all.”
- Try again: “Yes, let's. Leave the notebook open.”
- Several experiments: “I'd intended to write a little description of each one. I'm going to need another page.”
- Finish: “That one? Good. I'd quite like to remember it too.”

## Act IV — An Entry in the Notebook

Hex brings over a well-used notebook, opening it to a fresh page. The previous pages contain little diagrams, pressed leaves, scraps of fabric and observations written at varying angles.

Hex briefly stops at an older entry.

**Hex:** “Oh, I'd forgotten about this.”

A small drawing depicts a spoon floating above an overturned cup.

**Hex:** “It stayed there for nearly an entire evening. Button was very patient about it.”

Hex turns the page.

**Hex:** “Now, what shall we call ours?”

Keeper choice:
- Suggested name for the selected phenomenon — “Yes, that describes it rather nicely.”
- Our Little Wonder — “Our little wonder. I shall put that at the top.”
- The Extremely Intentional Accident — “Extremely intentional. Yes. I think that's an important distinction.”
- Write a name of your own — “Oh? What did you have in mind?” After a valid name: “{name}. How lovely. That's what we'll call it, then.”

Notebook caption: “Observed in the company of the Keeper.”

Hex adds a little drawing beside the entry.

**Hex:** “We should leave some room underneath.”

**Hex:** “In case we discover something else about it someday.”

Custom name proposed limit: 40 characters, trim whitespace, allow normal Unicode and punctuation, treat as literal text, never interpret markup. Empty input should allow suggested name or editing, not block progress. Preserve the selected phenomenon, method, specimens and name together.

## Act V — Another Little Question

The magical phenomenon gradually fades, leaving the stone resting quietly on its cloth. Hex examines it once more.

**Hex:** “Well. I still don't know why it sings.”

A brief silence.

**Hex:** “Although I know considerably more about what happens when it does.”

Hex closes the notebook and sets it beside the stone.

**Hex:** “I'm glad you came. I don't think I would have tried things in quite the same way on my own.”

Keeper choice (all advance):
- “We'll have to investigate some more sometime.” — “I've already thought of something else we could try.”
- “I rather like that we don't know everything about it.” — “Mm. It would be a shame if there were nothing left to wonder about.”
- “I'm glad you showed me.” — “Of course. I'll come and find you when the next interesting thing happens.”

As the Keeper prepares to leave, the stone rings once again. Hex looks back.

**Hex:** “Oh, now what?”

Completion: A Most Remarkable Accident. “A little wonder, discovered together.”

Memory: A page in Hex's notebook, with chosen specimens, phenomenon, method, and discovery name. Retain existing Spellspark and existing Hex note rewards, exactly once. Do not add new reward types merely for this tale.

## Life afterward

General:
- “The stone was particularly musical earlier. I thought you ought to know.”
- “I've left another page blank beside ours. Just in case.”
- “I found something interesting today. Naturally, I thought of you.”

Conditional on remembered phenomenon:
- Rain of Little Lanterns: “I wonder whether those little lights would follow us if we took them outside.”
- Wandering Sparks: “I've been listening to ordinary crystals. Ours were considerably more sociable.”
- Hearthbloom: “Imagine giving someone flowers that keep their paws warm.”
- Moon's Echo: “I still find myself watching reflections rather more closely.”
- Floating Garden: “I've been wondering whether a floating garden needs watering from above or below.”
- Singing Meadow: “I've tried teaching a mushroom to sing. It remains rather reserved.”

Revisit the workbench freely after completion, without spending resources or receiving duplicate rewards. Preserve the original memory unless the player explicitly chooses to replace it, following existing Tell it again semantics.

## Emerging relationships (provisional, not established for the other characters)

Button: appreciates care for objects; occasionally borrows one for experiments. Morel: shared interest in unexpected growth. Wisp: unusual observations even when not investigable. Selene: magical properties of moonlight. Cinder: respects quiet, occasionally invents something pleasantly warm. Velvet: unusual fabrics, colors and decorative effects. Nyx: observations about things appearing when nobody is looking.

No other familiar is required. The Button anecdote in Act IV can refer to a past encounter, but if existing world continuity makes that inappropriate when Button is absent, use a conditional alternate (proposed: “It stayed there for nearly an entire evening. I had to use a different spoon.”). This is a production continuity adjustment, not a change to the approved story beats.

## Artistic direction

Thoughtful little rabbit with attentive ears, comfortable clothing, alert posture; slight asymmetry without disorganization. Soft magician's mantle or short cloak visibly worn from use; thoughtful stitching, practical pockets, subtle celestial embroidery. Palette: ink plum #33283F, amethyst #65547E, dusty lilac #A49ABF, antique brass #B79A66, parchment #DED4BE. Signature notebook, unusual crystal, specimen pouches and chiming stone. Expressions: quiet concentration, thoughtful curiosity, sudden delight, affectionate amusement. Not a sinister sorcerer, generic Halloween witch or frantic mad scientist. Existing art remains until replacements approved.

Required production art: workbench master/base illustration, separate chiming stone (or fixed base element if approved), four specimen illustrations, notebook memory background. Six distinct magical effects preferably procedural or reusable transparent sprites; avoid six separately painted animated scenes. Primary Hex redesign high priority but separate approval; expressive portraits optional. Gothic window, antique wooden shelves, notebooks, small glass vessels and collected objects; ample clear work surface and space above stone for effects. Consistent camera, scale, lighting and Moonburrow gouache style. Notebook uses runtime text, not generated writing. Establish flattened master composition before layer extraction; agree exact canvas, anchor coordinates, alpha, import limits, effect bounds with Claude and art workspace. Prefer reusable local sprites at two anchors rather than duplicating paintings unless perspective requires distinct variants.

## Engineering handoff (proposed implementation details)

- Work on feat/keepers-atelier; preserve this file at docs/tales/HEX_A_MOST_REMARKABLE_ACCIDENT.md and update docs/characters/hex.md (confirm exact existing filename) with approved characterization and status. Retain old narrative in history.
- Start with existing six-pair isolated prototype and existing tale framework, not a second game engine. The stone replaces cauldron as the focal point. Keep placeholder assets until actual art is approved. Do not include unrelated workshop prototypes in release.
- Inspect live content/tales.json, TALE_AUTHORING.md, shipped ledger and current replay mechanics before modifying. Preserve tale ID hex_spell, existing reward IDs, legacy stage/question/option IDs and completed rewards. Old records may contain ingredient=elixir and cast=sung, etc. Do not fabricate a new experiment for an old completed memory; retain historical presentation or offer optional new telling. Explicitly map active legacy stages or preserve their original flow; never silently lose progress. Record any migration strategy and test it before install.
- Save active specimen selections, method, observed result, selected favorite, naming and dialogue progress atomically using bounded validated data; save completed snapshot separately. Prefer backward-compatible optional fields where safe; if schema change necessary explain and preserve original bytes. Custom text is literal, bounded and safe to render. Respect existing replay/cancel semantics.
- Validate all 6 unordered pairs × 3 methods (18 combinations), reverse order, repeat, interruption at each act, changing favorite, custom names including blank/Unicode/markup-like text, no duplicate rewards, no resource changes, no missing optional familiar, legacy completed and active saves, replay cancellation and explicit memory replacement. Check reduced motion/audio settings and mobile readability. Run full exact-file preflight and tests. Android install only with developer approval, isolated Playtest package, protect main and QA saves. Report actual physical testing separately from simulation and human enjoyment.
- Keep release scope bounded. If six polished effects or custom naming cannot be finished safely, report the specific blocker and use the existing working prototype or provisional art for review; do not silently rewrite approved content. December 20 freeze remains target.

## Approval record

Developer approved the full refined draft on December 11, 2026: “I like the voice you have given to Hex. A wonderful familiar and curious inventor. This all looks great, and we should push towards that development. We can adjust and tweak dialogue later as needed, but the actual story and beats are great and I would like this for production.”

Story and character direction approved; individual art assets, engineering strategy, optional relationship interpretations and final in-game presentation remain subject to review. This document does not certify implementation or device testing.
