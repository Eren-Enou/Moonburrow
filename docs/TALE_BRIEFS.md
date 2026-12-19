# Familiar Tale briefs: the next five

**Briefs, not scripts. None of these is implemented.** Each follows TALE_AUTHORING.md and the familiar voices in WORLD_GUIDE.md. Each leans on a different part of the game, so the eight tales together don't repeat one activity. Rewards marked *(new)* need a content entry (and, for a painted piece, art approval). Before writing one, re-read the familiar's lines in `content/companions.json`, so the tale doesn't contradict something they already say.

**Already shipped:** Button (Decor, a treat, a choice of taste), Hex (clues, an inference, a brew), Velvet (ruins finds, dressing the room, the Keeper creator).

## Morel — The Garden That Dreamed

> Superseded December 19, 2026 by the authorized script, [The Garden That Dreamed](tales/MOREL_THE_GARDEN_THAT_DREAMED.md), which is in the game. Kept as history.

- **Premise:** Morel is certain the grove's mushrooms have been dreaming, because they look "rested". Morel would like to plant a dream garden in the burrow, to see what grows. Probably fine.
- **Voice:** cheerful, generous, confidently wrong. Every theory is announced; none is checked.
- **Draws on:** growing and merging (the Forage board) and the grove. A **condition on the board itself** is new: "grow a fungal 3" (`inventory` or board ownership). This would be the one new condition kind, and worth adding: no tale uses the board yet.
- **Parts:**
  1. Any 2 grove finds (`moss_patch`, `moss_sprouts`, `moss_log`, `moss_frogs`).
  2. A *wrong-theory* choice. Morel offers three explanations for why mushrooms dream. All advance; each reply is Morel being delighted with your theory and then immediately replacing it with Morel's own.
  3. Grow or keep something: a fungal ingredient of tier 3, a Woodland treasure placed, or a Mushroom Terrarium. Any 2.
  4. Give a Dreamcap Tea, "for the mushrooms".
- **Ending:** the dream garden grows overnight into exactly one very proud mushroom. Morel names it.
- **Reward:** a Mosswild look for any Keeper (*new*; existing pieces plus Fern shadow), plus a story.
- **Avoid:** anything about eating unknown mushrooms as advice. It's a joke about Morel, not a recommendation.

## Wisp — Where the Lanterns Go

- **Premise:** Wisp has noticed that lanterns, once lit, sometimes are somewhere else in the morning. Wisp would like to follow one, gently, to see where lanterns go when nobody is looking.
- **Voice:** quiet, drifting, half-present. Gentle non-sequiturs about time and doors. Wisp is never precise about when anything happened.
- **Draws on:** Wander (Moonwater), lights and *time away* (it uses no timer; see the parts).
- **Parts:**
  1. A conversation (`talk`).
  2. Light the burrow: a lighting treasure placed and an evening light chosen (`candlelit`, `lantern_festival`), any 1 of 2.
  3. Follow the lantern: any 2 of the Moonwater finds (`water_door`, `water_mirror`, `water_glass`, `water_pearl`).
  4. A choice: "Where do lanterns go?" Four dreamy answers, all advance. Wisp quietly agrees with all of them.
- **Ending:** the lanterns go to the other side of Wisp's door, where someone is keeping them lit for the next Keeper and the one after. They come back by morning; they always have. Keep this a **feeling**, never a character or an explanation.
- **Reward:** a light, *Lanterns elsewhere* (*new*), plus a story.
- **Avoid:** making the door a portal, or the "someone" a person. Leave it unexplained, as WORLD_GUIDE.md asks.

## Selene — A Moon of Many Faces

- **Premise:** Selene has decided the moon has many faces (it looks different every night) and would like a gallery of them. Naturally the gallery will also include Selene. Prominently.
- **Voice:** dramatic, moon-vain, secretly kind. Everything is a tribute to Selene, until the end, when it isn't.
- **Draws on:** **the Keeper creator and portrait frames.** This is the second Keeper-focused tale, so it should be about *portraits*, not fashion (Velvet covers fashion).
- **Parts:**
  1. Find the moon twice: the Moonwater mirror (`water_mirror`) or the star-glass in the meadow (`meadow_starglass`), any 1.
  2. Make faces: at least 2 Keepers (`keepers`, count 2), or any Keeper changed since Selene asked (`keeper_changed`). Any 1.
  3. Hang them: Keeper portraits in frames (`hung`, count 1), plus a mirror or Midnight treasure placed. Any 2 of 3.
  4. A choice: "Which face is the moon's favourite?" Every option advances, and Selene's reply reveals Selene was never talking about the moon.
- **Ending:** Selene admits, very briefly, that the best faces in the gallery are the household's, then recovers and adjusts the frame so the moonlight falls on Selene.
- **Reward:** an Astral look (*new*, existing pieces plus Nebula or a new colour), plus a story.
- **Avoid:** grading the portraits, or asking for one exact appearance.

## Cinder — Something Worth Keeping

- **Premise:** Cinder has been asked, by nobody, to judge what in the burrow is worth keeping. Cinder takes this extremely seriously and very slowly, between naps.
- **Voice:** grumpy, sleepy, warm-hearted. Speaks in verdicts. "Adequate." Cinder is never effusive, even at the end.
- **Draws on:** **arranging the sanctuary** (moving and placing treasures, choosing where things go) and the crafted keepsake.
- **Parts:**
  1. Cinder inspects the room: any 3 treasures placed (`placed`, count 3), or any 2 collections displayed (`placed_collections`, count 2).
  2. The warmest spot: a Hearth treasure or a cushion placed, any 1. Cinder naps on it as a test.
  3. A choice of taste: "What is worth keeping?" (a warm spot, the people in it, the good spoon, nothing; Cinder is tired). All advance, each with a one-word verdict.
  4. Optional depth: give an Ember Truffle.
- **Ending:** Cinder announces the verdict: the burrow is "worth keeping", then falls asleep before anyone can make a fuss about it.
- **Reward:** a Hearth light, *Banked embers* (*new*), plus a story. Possibly a painted keepsake later (P3, needs art approval).
- **Avoid:** making the keepsake or the "something" belong to the earlier Keeper. What is worth keeping is the household **now**.

## Nyx — When the Stars Remember

- **Premise:** Nyx says, briefly, that the stars over Starfall remember the households they have watched. Nyx would like this household to be remembered too.
- **Voice:** elusive, terse, tender. Nyx is somewhere the moment you look away, and never seen arriving. One line at a time.
- **Draws on:** **the island story and the whole household**. It should be the last tale, a gentle capstone, without being required for anything.
- **Requires:** Nyx, plus the five story pages found (`story`, count 5), so it begins after the main story closes. Optionally also two other tales finished (`tale` conditions).
- **Parts:**
  1. A conversation (`talk`): Nyx asks what the stars should remember.
  2. A choice (taste; all advance): the household's suppers, its friends, its Keepers or its lights.
  3. Show it to the sky: any 2 of: a Midnight treasure placed, a portrait hung, the Deep night light chosen, every friend home (`friends`, count 8).
- **Ending:** a new constellation appears over Starfall, shaped a little like the burrow. Nyx has already gone, but the door is open a crack, the way Nyx leaves it.
- **Reward:** a Keeper colour, *Remembered sky* (*new*), plus a story.
- **Avoid:** reopening the earlier Keeper's story. Their page already gave the player the blank line, and this tale doesn't add to it. It is about the household the player made.

## Suggested order and spread

| Tale | Opens around | Leans on |
|---|---|---|
| Button | 2 friends | Decor, a treat |
| Morel | Morel | Forage board, grove |
| Hex | Hex | Clues and inference |
| Velvet | Velvet | Ruins, room, Keeper creator |
| Wisp | Wisp | Lights, Moonwater |
| Cinder | Cinder | Arranging the room |
| Selene | Selene | Portraits and frames |
| Nyx | Story complete | The whole household |

Implement Morel next: it is the only one that needs a new condition kind (board or inventory), and that kind is useful to later tales.
