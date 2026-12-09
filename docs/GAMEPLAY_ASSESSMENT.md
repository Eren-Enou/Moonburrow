# Gameplay assessment — December 8, 2026 baseline

**Scope.** What a player can actually do from a fresh save on `feat/keepers-atelier` at `dd0a5fd`.

**Evidence:**
- Code and content review.
- `tests/player_journey_review.gd`: a deterministic "reasonable player" that drives the same handlers the on-screen buttons call and counts every tap from the intro to the end of content.
- Previous phone runs (ANDROID_QA.md).

This measures structure and effort, not enjoyment. No human has played the integrated game since the Keeper Atelier landed.

## Measured fresh-save journey

| Moment | Taps from start | Moon Dust held |
|---|---:|---:|
| Button arrives (tutorial complete) | 12 | 25 |
| Morel | 28 | 40 |
| Hex | 52 | 115 |
| Wisp | 76 | 165 |
| Selene | 100 | 265 |
| Cinder | 119 | 290 |
| Velvet | 144 | 315 |
| Nyx (last familiar) | 199 | 765 |
| Every decoration kept (18/18), 7 placed | 226 | 15 |

- About 200 taps is roughly 7–15 minutes for a human: the whole collection game.
- At that point the player can afford every decoration at once.
- After that, nothing new can be discovered, earned or unlocked. The Atelier offers 41 of its 42 Keeper pieces from the first minute; the only earned piece is the moon keepsake.

## What exists and works (implemented + automated + phone-checked where noted)

- **Merge board.** A 5×6 board with three trails: Leaves, Mushrooms, Crystals.
  - 12 ingredients across 4 tiers.
  - Store tiles to the pantry, or harvest them for Dust.
  - Deterministic, with no timers.
- **Recipes and familiars.** Eight offerings call eight authored rabbit familiars, gated by how many friends are home. Each familiar gets a discovery reveal, a Grimoire page, a portrait and a breathing idle animation in the room.
- **Decoration.** 18 painted decorations in 6 loose collections. Each has one fixed nook (7 nooks), and you can place or tuck items away freely.
- **Atelier.**
  - Animal designs: 2 bases, 5 parts, palettes.
  - The humanoid Keeper Sketchbook: 42 parts, independent colours and eyes, name, notes, duplicate, delete, drafts, Undo/Cancel.
  - Portrait frames in the room.
  - Phone-verified 27/27 on QA22.
- **Companion cat.** An optional ambient resident that inspects placed decor.
- **Save safety.** Validated atomic saves, `.bak`, immutable `.vN-original` migrations, and v1→v3 proven on the device.
- **Presentation.** Painted art and audio cues, plus reduced motion, settings, Back handling and a letter.

## Where it stops being meaningful

1. **Content runs out at about 200 taps.** Milestones only count familiars. There are no goals after Nyx.
2. **No creative progression.** Keeper and animal cosmetics are nearly all free from the start, so crafting and exploration never feed character creation. The pinned "project" covers one craftable keepsake.
3. **Exploration does not exist.** "Forage" is one painted backdrop behind the merge board. No place to discover, nothing to find.
4. **Familiars are collectibles once home.** Each has one line of dialogue, which repeats on every tap. No preferences, no reaction to the room, no link to Keepers.
5. **Decoration is shallow.** One item per nook and 7 nooks, so 11 of the 18 treasures can never be shown together. No atmosphere or lighting choice. Dust has no use once everything is bought.
6. **Systems are disconnected.**
   - Keepers connect to the room only through frames.
   - Familiars connect to nothing after arrival.
   - Decor connects only to Dust.
   - Exploration connects to nothing because it isn't there.
7. **Repetition.** 49 forage taps plus about 45 merges make up most of the playtime. That is fine as a tactile toy, but it is the only path to anything.

## Friction and usability notes (code review; confirm on device)

- The Atelier is reachable from Home immediately. That's good: early creativity is not gated.
- The tutorial walks the merge loop first; the "small wish" card then always points back to merging.
- The Decor page is a long list of 18 large cards. Placing an item means scrolling to the card and choosing a nook by name.
- Harvest versus Store on the board is clear. A congested board has no tidy or sort action (the greedy player had to harvest 10+ times late game).

## Priorities (Dec 8 → Dec 20 freeze)

Each milestone must connect at least two of exploration, crafting, Keepers, familiars and decoration. Every milestone uses existing painted art where possible and labels placeholders. Art requests go to the art workstream, never block the code, and never mass-produce Keeper art.

| # | Milestone | Connects | Why first |
|---|---|---|---|
| 1 | **Wanderings: exploration and discoveries.** A map of authored places around the island. Each place has points of interest to investigate, with small vignettes and one-time finds: ingredients, Keeper palettes, familiar notes and new paths. Familiars visit their favourite places. Schema v4 adds a discovery record. | exploration → crafting, Keepers, familiars | Gives the world a "beyond the merge board" and the reward channel later milestones use |
| 2 | **Familiar companionship.** Authored preferences (favourite place, decor collection, offering), contextual lines (room, decor, time spent), discoverable notes in the Grimoire, and a Keeper companion association shown with portraits. | familiars ↔ decor, Keepers, exploration | Makes residents individuals |
| 3 | **Creative projects.** Several optional aspirations at once, judged by flexible criteria (any piece of a theme, any colour family, any placed item of a category), never exact outfits. Permanent rewards: palettes, Keeper pieces, decor finds, places. | all five | The connective tissue |
| 4 | **Sanctuary expression.** More nooks with several valid choices each, atmosphere/lighting choices, preview before placing, and keeping existing placements. | decor ↔ projects, familiars | Lets 18+ treasures actually be used |
| 5 | **Cosmetic acquisition.** A generous starter wardrobe. Distinctive pieces and palettes earned through places, projects and familiars, reusable on every Keeper. Saved Keepers keep every piece they already use. | Keepers ↔ everything | Gives crafting and exploration creative purpose |
| 6 | **Merge quality of life and first-session flow.** Tidy board, clearer recipe routes, a first creative decision in minute one. Journey tests to 1–2 hours of content. | crafting | Removes the remaining friction |

Not planned before freeze (P2): free placement, a second fully painted room, new familiar species art, mini-games.

**Art dependencies, requested from the art workstream:** paintings for new locations and new decorations. Until they exist, locations use the existing wilds, altar and island paintings with per-place grading, and are labelled functional.

## After M1–M6: measured journey, progression targets and usability review (Dec 8)

### What the journey bot now measures

`tests/player_journey_review.gd` plays a fresh save through the real button handlers. It plays as a reasonable player would:

- picks a first look;
- follows the wish;
- wanders when a glimmer is waiting;
- buys decor as Dust arrives;
- finishes ready journal projects;
- draws and hangs a Keeper with a companion;
- designs a familiar guest;
- crafts the keepsake;
- visits contented friends;
- rearranges for the rest.

It reaches everything in 351 taps. The first time each moment happens:

| Moment | Taps |
|---|---|
| First Keeper (first-look choice) | 2 |
| First friend (Button) | 12 |
| First journal project, first earned look | 15 |
| First treasure placed | 19 |
| First Wanderings find | 23 |
| Four friends | 117 |
| All eight friends | 267 |
| All 25 finds | 285 |
| All 10 projects (the final one needs creative play) | 333 |

At the end: all 16 looks, all 16 notes, every collection, and all ten nooks filled.

Taps are only the minimum effort. They do not count reading 25 find vignettes, 16 notes and 10 project endings, designing Keepers and outfits, choosing lights, or arranging the room. Those are most of a relaxed player's time and cannot be measured by a bot.

### Progression targets (estimates, to confirm with a real player)

- **First 10 minutes:** the intro, choosing a Keeper's first look (her portrait hangs at home), Button, a finished journal project with a new colour and look, a first treasure, and the meadow with its first finds and a path to the ruins. ✓ in structure: all of this is reached within about 25 taps.
- **30 minutes:** three or four friends; the ruins, Mosswild and Moonwater open; first notes from contented friends; two or three journal projects; the first atmosphere choice; a second Keeper or a saved outfit. Plausible: four friends come at about 117 taps, plus reading and creating.
- **1–2 hours:** all friends and places, most projects, most looks and colours, a fully arranged room with a chosen light. The guided content alone is likely around an hour for a relaxed player. The rest depends on how much she enjoys creating. **Not verified with a person.**
- **Long term (no pressure, nothing expires):**
  - designing more Keepers, outfits and familiar looks;
  - rearranging the room and changing its light;
  - completing collections;
  - re-reading notes.
  - There are no dailies, timers, energy or streaks. Returning is motivated only by things she wants to make.

### Usability review (code and headless tests; confirm on the phone)

- **First session.** The intro, an optional first-look choice ("Decide later" is the footer button) and the field guide. The guided loop is unchanged. Wander leads straight to the board until Button arrives.
- **Navigation.**
  - Five bottom tabs: Home, Wander, Craft, Grimoire, Decor.
  - The Journal and Atelier are entered from Home; Collections from the Journal.
  - Back always steps toward Home: Place → Wander, Forage → Wander after the guide, Collections → Journal, everything else → Home.
- **Locked-item clarity.**
  - Journal ideas show ✓/○.
  - Locked lights, looks and collection members each give one plain sentence on how to get them.
  - Locked places show a hint, not a door.
- **Board.**
  - ✦ marks tiles the wish can use, and a gold edge shows merge partners.
  - Tidy and Pair up recover a full basket, and the full-basket message points to Pair up.
  - Recipe cards give a gathering route for each missing ingredient and a "Gather on the board" shortcut.
- **Decor.** The Arrange card at the top previews before placing and has Undo. The 18 treasure cards below are still long; acceptable because they are now mainly for buying.
- **Needs a device check.**
  - The Forage action bar is now taller (a second row for Tidy and Pair up), which may crowd small screens.
  - The Looks tab is a long list of buttons.
  - Speech bubble placement in portrait.
  - The atmosphere glow.
  - Journal and Collections text sizes.
