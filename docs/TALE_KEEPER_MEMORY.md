# Keepers in Familiar Tales: how a memory keeps them

A tale can ask the player to bring a Keeper (a `keeper` stage), name them in its lines (`{keeper:STAGE}`) and show their portrait with the ending and in **Remember it** (`ending_keeper`). Velvet's masquerade is the reference: "Come as someone" (make or change a Keeper), then **Choose who comes**, then the mask. The guest stage, its line and the remembered portrait are a provisional technical reference; Velvet's narrative is not final. Schema: TALE_AUTHORING.md. Tests: `tests/tale_keeper_test.gd` (45 checks).

## The question

Keepers can be edited, duplicated and removed at any time. What should a finished tale's memory show when the Keeper who came has since changed, or gone?

## Options considered

| Strategy | What the memory shows after an edit | After removal | Costs and risks |
|---|---|---|---|
| **A. Remember only the id** | The Keeper as they are now | Nothing (or a placeholder) | Smallest save. But the memory silently changes: a Keeper restyled for a later tale "was at" the masquerade in clothes they never wore. A removed Keeper vanishes from the memory |
| **B. Copy the Keeper (snapshot)** | The Keeper as they came | Still there | The memory is fixed, like a photograph. About 1 KB per remembered Keeper. The copy holds part ids, so any future retirement of art ids must migrate it too |
| **C. Both: snapshot plus id (implemented)** | The Keeper as they came, with a caption: "They have changed since; this is how they were." | Still there: "They are no longer in your sketchbook; the memory keeps them." | As B, plus the id, so the memory can tell the player how they compare today. No link back to editing: a memory is not a way to change a Keeper |

## Why C

- **It matches what a memory is.** Velvet's masquerade happened with that Keeper, dressed that way. A memory that redraws itself from today's sketchbook would quietly rewrite the past.
- **It is honest about change.** The caption says when the Keeper has changed or left, rather than pretending nothing happened.
- **It is comfortable.** Nothing breaks, and nothing asks the player to restore anything, when they tidy their sketchbook.
- **It is bounded.** One snapshot per `keeper` stage; three tales use none today, and the eight-tale plan needs at most a few. Each is checked exactly as a Keeper's own appearance is, so a damaged save is refused rather than misread.

## Tradeoffs to accept or revisit

1. **Removal does not remove the snapshot.** A player who deletes a Keeper still sees them in that memory. That is the point of a memory, but someone deleting a Keeper *because* they no longer want to see them would find them there. A possible later addition: "Let this memory forget them" on the memory (asks once, then shows the tale without a portrait). Not built; it is a product decision.
2. **Art-id retirements must migrate snapshots.** KEEPER_ID_MIGRATION_PLAN.md §4 now lists `tales.*.keepers[*].appearance` beside Keeper designs and outfits. Missing it would make a save with a snapshot invalid after the retirement.
3. **Entitlements.** A snapshot's pieces are checked against the pieces the save has unlocked, as a Keeper's are. Unlocks are never taken away today; if that ever changes, snapshots need the same treatment as Keepers.
4. **The portrait is drawn live** from the snapshot by the same renderer as the Atelier (MoonKeeperPortrait). Painted Pilot v3 art, when it lands, will redraw old memories in the new style, as it redraws every Keeper. That is the intended behaviour for a style change; the snapshot keeps *which* pieces, not pixels.
5. **No pixels are stored.** Storing a rendered image would freeze the art style too, but costs far more space, needs file storage outside the save, and would not survive a reinstall in the same way.

## What a "Keeper inside an illustrated ending" can mean next

Today the ending shows the arranged scene or picture, then the Keeper framed below it. Drawing the Keeper *inside* the scene, wearing the chosen mask for example, is possible with the same parts:

- the portrait renderer already draws a Keeper in its 0.8 frame;
- a mask is then one more layer, drawn in the same frame, chosen by the `mask` answer.

That needs mask art made for the portrait frame (ART_REQUIREMENTS_TALES.md, Velvet). It is a content task with a small code change (a list of overlay layers keyed by an answer), not a new system.
