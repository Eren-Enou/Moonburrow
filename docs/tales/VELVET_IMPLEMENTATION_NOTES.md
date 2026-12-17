# Velvet: how "An Occasion of Our Own" became the game

The source is [VELVET_AN_OCCASION_OF_OUR_OWN.md](VELVET_AN_OCCASION_OF_OUR_OWN.md), kept exactly as the developer sent it on December 13, 2026. Its status is **narrative production candidate**: built as written, not approved as final. This page says where each part lives, what was decided while building it, and what still needs a person. Art: [VELVET_ART_SPEC.md](VELVET_ART_SPEC.md).

> **December 17, 2026:** the ornaments were raised 64 px, to (560, 312), with their shadows, onto the bridge every mask shares (Codex measured it in Phase II; the earlier placement hung below it). The developer kept these masks rather than Phase II's rebuild.

**State, December 13, 2026:** the whole adventure can be played, with placeholder pictures. Automated checks pass; **nobody has played it yet**, on a phone or otherwise. It is in no build: the next playtest build needs the developer's yes.

## Seeing it

```powershell
python tools/agent_session.py run --agent claude -- python tools/tale_preview.py read velvet_masquerade --answers meant_for=no_invitation
```

`shots velvet_masquerade` takes every screen at phone size, including all 72 masks (nine pages of eight). `open velvet_masquerade` opens it in a window for a person.

## Where everything is

| In the document | In the game |
|---|---|
| Adventure offer, Accept, Decline | the tale's `offer`, `opening`, `accept` and `decline` |
| Act I, An Invitation Without a Date | `the_invitation`, a conversation; the question is `meant_for` |
| Act II, A Table of Possibilities | `possibilities`, an `arrange` stage of the scene `velvet_mask` |
| Silhouette, fabric colour, ornament | `velvet_mask` in `scenes`: the category `silhouette` (three masks, each with its six fabric colours) and `ornament` (four, `none` drawing nothing) |
| Optional contextual dialogue | the scene's `occasional` remarks and its reactions |
| Act III, The Mirror | `the_mirror`; the question is `mirror` |
| Act IV, An Occasion of Our Own | `our_occasion`; the question is `another_time`; the closing scene is its last beat |
| Persistent Journal memory | the ending (description and caption), `ending_scene`, and the `memory` line naming the mask |
| Referencing the shared memory | the tale's `afterwards` |
| When the Keeper changes appearance | `looks.velvet` in `content/household.json` |
| Everyday greetings, quieter observations | `everyday.velvet` in `content/household.json`, each with `"if": [{"kind": "tale", "id": "velvet_masquerade"}]` |
| The pictures | `assets/tales/velvet_mask/` and `assets/familiars/poses/velvet_*.png`, prepared art taken in December 15 (docs/art_integration); provisional, not final. The placeholders are gone |

`tests/velvet_occasion_test.gd` compares every spoken line, button and choice with the document, so a line changed in one place only is noticed. To change a line after playtesting: change both.

## Decisions made while building

- **Fabric colour is the mask category's colour.** At first each mask had a light-grey fabric layer that the chosen colour multiplied, and an untinted layer of trim. The prepared art is instead one painting per mask and colour, so a mask layer now names a picture for each colour (`by_color`); the swatches keep their values. (December 15.) A colour stays when the shape changes, and the shape when the colour changes; the ornament is its own category.
- **One point for every ornament.** Each ornament is one layer, drawn on the same spot between the eyes, which every mask covers with fabric. A painter keeps that point (VELVET_ART_SPEC.md).
- **The mask starts as a moth in mulberry, with no ornament.** A preview needs something to show; "No ornament" first makes adding one a choice, and taking one off is "Sometimes the shape says quite enough."
- **Velvet remarks now and then.** Never on two choices running, each remark at most once a visit to the table. Her lines, by priority:
  - the line for what was just chosen: each mask's response, the colour line, "Such a little detail…" for the pearl or the amethyst, or "Sometimes the shape…" for taking one off;
  - "Oh, you've changed your mind…" for going back to an idea tried earlier;
  - "I do enjoy watching…" from the fourth choice;
  - "The first thing I made today…" from the ninth.

  The decorative rose has no line of its own in the document, so it gets one of the others. None of this is saved.
- **The prompt is said once,** on arriving at the table. After a choice, only Velvet's remark (if any) is shown, so the picture and the choices stay in view.
- **The mask is on the table in the mirror and at the masquerade.** Act IV allows the worktable. The invitation lies on the worktable from Act II on, since Act I ends with Velvet putting it there, so the closing scene's "beside the completed mask" is already true in the picture.
- **"Keep our memory." finishes the tale.** The ending dialog then shows the Journal description, the caption and the mask; the card in Memories shows the caption, as Button's does.
- **The appearance lines** come when Velvet is tapped after a Keeper in the sketchbook has changed since she last saw them this visit. "Ah, an old favorite" is for a Keeper changed back to a look she has already seen them in this visit. A new Keeper, or one unchanged, is not remarked on. Once for each change; nothing is saved or judged.
- **Section 4 comes after the adventure.** Greetings, quieter observations and appearance lines start once the tale is finished, in either telling. Velvet's older everyday lines stay as they were.
- **Pronoun.** The document says "she". The two older lines that said "their" and "them" now say "her" (`companions.json`), which settles the open question in VELVET.md.
- **Rewards are unchanged:** the colour Masquerade wine, the look Masquerade and Velvet's story note, given once. The look is the existing wardrobe look, not a wearable custom mask (out of scope).

## Older saves

The tale keeps its id, `velvet_masquerade`, and its keepsakes. The story before this one, *The Forgotten Masquerade* (December 9, never approved), is now an **edition** of it, whole, in `editions`, never offered to anyone new. Every finished telling of the new story keeps its mask (`scenes`), which the old story never had, so `"unless": "scenes"` tells them apart.

| The save holds | What happens |
|---|---|
| Never begun | The new story |
| Begun, at `inspiration`, `the_room`, `costume`, `guest` or `mask` | The story they began, to its own end, with the same keepsakes |
| Finished, without a mask | That memory, with its guest and its own ending. "Hear the new story" tells the new one on paper; only choosing it at the end replaces the memory, and gives nothing again |
| Finished, with a mask | The mask, as made |

The new parts, answers, shapes, ornaments and colours are in `content/shipped_ledger.txt`, so they cannot be removed later without a way to read saves that hold them. The ledger check now also lists what an older telling remembers (the old story's guest Keeper), which it had only listed for the newest.

No version number changed. Opening an older file writes nothing. An older game does not know the new optional fields and would refuse such a save, as with every addition; the store then keeps the file untouched.

## New in the engine (general, for any tale)

TALE_AUTHORING.md describes each of these:

- **Wording and pictures:**
  - a tale's `decline` (the offer's other button);
  - a beat's `next` (its button);
  - an arrange stage's `done`;
  - a beat's `scene`, which shows the arrangement as it stands;
  - a category's `colors_name`, a heading over its colours;
  - `{scene:ID.CATEGORY.color}`.
- **Choices and remarks:**
  - an option may be `bare`, a choice that draws nothing;
  - a scene's `occasional` remarks.
- **Saves:** editions may be told apart by `scenes` as well as `discoveries`.
- **Household:** everyday lines may have conditions, and `looks` lines notice a Keeper's new appearance.

## Words that are mine, for review

Everything Velvet says, every Keeper answer and every button the document names is the document's own. These are not:

- **Titles and hints:**
  - the part titles: "See what Velvet found" (the accept text, without its full stop), "Make a mask with Velvet", "Look at the mask together", "Our little masquerade" (the continue button's words);
  - the hints: "Tap Velvet at Home, or carry on here."
- **At the worktable:**
  - the category headings "Mask" and "Fabric colour" (the document has "Mask silhouette" and "Fabric color"; the game writes "colour");
  - "Finishing ornament" is the document's.
- **The memory:**
  - the line naming the mask: "A rose mask in dusty rose, finished with a pearl.";
  - the words "finished with a pearl", "finished with an amethyst crystal", "finished with a decorative rose" and "with no ornament".
- **The Keeper's answers, as remembered:** "You wondered whether the invitation was meant for the two of you." and the eight like it.
- **The opening:** the offer line is said again in the opening, because the offer dialog needs a line.
- **Stage directions:** the italic directions are said as plain narration, as in Button's and Hex's tales: "Velvet turns the invitation over."

## For the developer

- **Story note.** The keepsake note (`velvet_masquerade` in `content/wanderings.json`) still describes the old story's dance card. It is kept as written. If you want one for the new story, a suggestion: "Velvet keeps the old invitation in a drawer, beside a mask that did not exist until somebody decided it should."
- **The older story's notice.** The household notice "Velvet keeps a mask beside the door, in case an evening arrives without warning." suits both tellings and is kept.
- **Spelling.** "Ah, an old favorite" keeps the document's spelling; the rest of the game writes "favourite". Say which you prefer.
- **Velvet's character file.** VELVET.md still lists the world guide's "Never plain, never unsure". The document's "Playfully opinionated without being judgmental" now governs her tale and later lines; her older Home lines were not rewritten.
- **Phone.** Not tried on the phone yet. The next playtest build needs your yes.

## Questions for a first human playtest

1. Is it clear that the shape, the fabric and the ornament can be changed in any order, as often as you like?
2. Does Velvet speak often enough to feel present, and rarely enough not to be in the way?
3. Does anyone look for a "right" mask, or feel the ornament is expected?
4. Is the mask in the Journal recognisably the one they made?
5. Does Velvet read as theatrical, warm and never judging? Which lines do not sound right aloud?
6. Five to eight minutes is the document's estimate; how long does it take?
