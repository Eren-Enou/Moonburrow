# Player journey and economy audit (December 8, 2026)

Evidence sources:
- the content files (`content/*.json`);
- the journey bot `tests/player_journey_review.gd`, which plays a fresh save through the real button handlers;
- the QA24 phone walk (ANDROID_QA.md);
- a code read of every first-session screen.

Tap counts are minimum effort for an efficient player. Reading, designing and arranging are not counted and cannot be measured by a bot. Whether any of this is *enjoyable* still needs a person.

## 1. The journey as it is (fresh save, journey bot)

| Step | Taps | What the player sees | Assessment |
|---|---|---|---|
| Opening story | 1 | Logo, island, six lines of story | Good tone; one dialog |
| First Keeper look | 2 | Four free looks on portraits, or "Decide later" | Good. The first creative act is in minute one, and the portrait hangs at home |
| Field guide | 3 | A five-step text list in a modal | **Too much too early.** It repeats what the board hints already say one step at a time |
| Board: forage, merge, store | 4–9 | Board with a one-line hint in the status bar | Clear; contextual hints exist |
| First offering, first friend | 10–12 | Craft, brew, altar, then Button's arrival dialog | Strong moment |
| First journal project | 15 | "A Keeper of Your Own", met by the first-look choice plus Button | Arrives almost for free; a welcome early reward |
| First treasure | 19 | Decor, keep, nook | The welcome gift covers it; reached only if the player thinks to open Decor |
| First find | 23 | Meadow glimmers | Reached only via the Wander tab; nothing on Home points there |
| Four friends | 117 | — | Steady rhythm |
| All eight friends | 267 | Home says "Every little soul. One place to belong." | **Dead end.** No next objective anywhere on Home |
| All finds / projects / looks | 285 / 333 / ~333 | — | Everything is complete in about 350 taps |

**Reward rhythm.**
- The bot logs a reward moment whenever a friend, find, note, project, look or treasure is gained: 69 moments in 351 taps, about one every 5 taps.
- Longest stretches without anything new: 55 taps (Velvet → Nyx, the Eclipse Charm), 30, 24, 15 and 12.
- No stretch is a grind. The problem is the opposite: the game runs out.

## 2. Economy

| Resource | Supply | Demand | Finding |
|---|---|---|---|
| Tier-1 forages | Unlimited, one tap each | 49 for all eight offerings (+33 merges) | **After Nyx the board and the cauldron have no purpose.** Ingredients are only for offerings and the one keepsake |
| Moon Dust | Friend gifts 330, milestones 435, finds 80 | All 18 treasures cost 750 | The journey ends with 80 Dust spare and never needs Harvest. **After every treasure is kept, Dust has no use** |
| Finds (25) | Open as friends arrive (meadow 0, ruins 1, Mosswild 2, Moonwater 3, Starfall 5) | — | Only 2 points chain ("after"). All other glimmers are visible at once, so it is **tapping a list of reward points** rather than a discovery sequence |
| Familiar notes (16) | Finds and time with contented friends | Two journal projects | Fine; notes are the best character writing in the game |
| Looks (16) and palettes (20) | Starter, finds, projects, friends, keepsake | Collections | Every collection can be completed. Two collections (Neon Menagerie, Patchwork Atelier) have no treasures |
| Journal (10) | Flexible criteria | — | Good design. The final one needs creative play, as intended |

**Overly generous:** the first project and the first look both arrive in the first 15 taps. That is intended: it is the first creative reward.

**Too slow:** nothing.

**Poorly communicated:**
- where to go for a wanted look or colour: the route exists in Collections, but nothing takes you there;
- that a glimmer is waiting;
- that a nook has an owned treasure for it.

## 3. Problems to fix, in priority order

1. **No compelling next objective on Home.** This is especially true after the last friend, and before that the only suggestion is the merge wish. Players who don't think to open the Journal, Wander or Collections miss most of the game.
2. **Gathering and brewing become irrelevant after the last friend.** Do not inflate costs. Give a lasting, optional, non-maintenance reason to brew: sharing a friend's favourite offering with them reveals something about them (one story each, never needed again, no decay).
3. **Exploration is a list.**
   - Most glimmers are visible at once and none reward coming back.
   - Each place needs a short discovery sequence and a reason to return once its friend lives at home.
4. **Collections are passive.**
   - You can read the routes, but you cannot pick one as *your* aim, preview a locked look, or jump to where it is earned.
5. **Opening friction.**
   - The five-step field guide modal comes before any play.
   - After choosing a look, the player is sent to the board, not home where the portrait just went up.
6. **Reward pop-ups.**
   - Find and project dialogs leave half the phone screen empty (QA24 screenshots).
   - Earned colours are named but not shown.
7. **Familiars repeat.**
   - Lines cycle per session from one fixed list. They ignore the light, the Keeper they keep company with, and finds at their favourite place.

## 4. What changes (this cycle) and what still needs a person

Implemented changes are recorded below as they land, with their tests.

| Problem | Change | Test |
|---|---|---|
| 1. No next objective on Home | "Ideas for now": one suggestion per kind (followed collection, ready project, glimmer, nook, treasure, treat, collection, project in progress), each a tap to the place. Follow one collection. | ideas_test |
| 2. Gathering pointless after the last friend | Share a friend's favourite: one story each (8 new notes), then just a nice moment. Craft keeps routes while a story is untold. | familiar_depth_test, journey |
| 3. Exploration is a list | A finale glimmer per place, appearing once everything else there is found. The five form the island's story, readable from the map. Map cards name the collections each place feeds. | exploration_depth_test |
| 4. Collections are passive | Follow; "Next:" jumps; previews of looks still to find on your own Keeper; the followed collection leads the Looks tab. | ideas_test, collection_preview_test |
| 5. Opening friction | The opening ends at Home; the field guide moved to Settings. | merge_flow_test, input_test |
| 6. Half-empty reward pop-ups | Finds stand on the place's painting with a colour swatch; projects show the colour on your Keeper. | exploration_depth_test, collection_preview_test |
| 7. Familiars repeat | Lines for the lights they love and their explored favourite place, said once per session. | familiar_depth_test |

**Economy after the changes:** no cost, price or reward was inflated, and no timer, energy or daily was added. The journey takes 558 taps to finish every find, note and project (was 351 taps before the treats and finales). The extra 190 taps are optional gathering, brewing and sharing. Reward moments rose from 69 to 82; the longest gap without anything new is 54 taps (was 55). Two collections (Neon Menagerie, Patchwork Atelier) still have no treasures; that is a content gap, not an economy one.

The following need human play to judge:
- whether gathering stays pleasant for an hour;
- whether the opening's pace is right;
- whether collections create *personal* aims;
- whether familiars feel like individuals;
- whether she wants to return tomorrow.

## 5. Routes through the game (December 8, 2026, Living World cycle)

Measured by `tests/route_probe.gd` (registered in run_checks) and the journey bot. These numbers are technical evidence, not evidence of enjoyment.

| Route | What it reaches | Finding |
|---|---|---|
| Familiars first (journey bot) | first friend at 12 taps, all eight at 320, all 35 finds at 337, all 16 projects at 623 taps; 93 reward moments; longest gap 56 taps | No defect. The five secrets and six longer dreams add about 40 taps and 11 reward moments. |
| Creation first | 4 looks and 41 starter parts at once; no earned colours until a find or project | Fine: the first friend (12 taps) opens the journal. |
| Exploration first | Meadow at once, Ruins with one friend, Mosswild 2, Moonwater 3, Starfall 5 (or by a find that opens it) | Fine: never stuck. Secrets point across places and to lights at home, which sends an explorer back to Decor. |
| Fashion first | 16 looks: 4 starter, 2 familiar, 3 find, 6 project, 1 crafted part | Neon Menagerie has no starter or familiar look, so a fashion player reaches it last (proposal P1). |
| Decorating first | all treasures cost 750 Dust; finds give 220 | The rest comes from the board and crafting, as designed. No change. |
| Established original-game save | 8 friends, 18 treasures, 0/35 finds, 16 journal pages shown, 4 ready at once, 6 longer dreams with none ready, 5 secrets waiting | Good: an established player has real new goals and nothing is taken away. Four pages ready at once was recorded earlier and is unchanged. |

No evidence-backed defect needed a code change in this cycle. Proposals are in `docs/PROGRESSION_PROPOSALS.md` and are not implemented.

## 6. Six player paths with Familiar Tales and the new rewards (December 9, 2026, Tales cycle)

**Measured** (host, by `tests/player_journey_review.gd` and `tests/route_probe.gd`, both in run_checks) is kept apart from **estimated** (reasoning, no measurement). Nothing here is evidence that a person enjoys it.

| Path | Measured | Estimated / judgement |
|---|---|---|
| **1. Familiars and story first** (the journey bot: efficient, plays every tale when it can) | First tale at tap 145. Button's tale finishes 70 taps after it begins, Hex's 56, Velvet's 292 (it waits on a Keeper change and two more lights or rooms). All 3 tales by tap 623. 99 reward moments (was 93); total 704 taps. Longest gaps: 59 taps at tap 333, 57 at 623, 54 at 558 | The Velvet gap is mostly the bot waiting for its own unrelated progress. A person who changes their Keeper when asked finishes sooner. The tales add reading and choosing time that taps do not measure |
| **2. Creation first** | 4 looks, 41 starter parts at once; 0 earned colours until a find or project. Makeup: the editor is ready, but no styles are live yet (shows nothing) | Velvet's tale asks for a Keeper change. That is the first story beat that *uses* the creator rather than rewarding it |
| **3. Exploration first** | Meadow at once; Ruins with one friend; Starfall needs five. Hex's clues are three finds (scorch marks, crystals, the star moth) or an Arcane treasure placed | Hex's tale gives an explorer a reason to read finds rather than just collect them |
| **4. Fashion first** | 22 looks (was 16): starter 4, familiar 7, find 3, project 6, tale 1, part 1. Only `neon_menagerie` has no starter or familiar look | Neon's late arrival is now the one remaining fashion gap (needs a new look or a painted Neon outfit, OUTFIT_BACKGROUND_BRIEF.md tier 2) |
| **5. Decorating first** | Treasures cost 750 Dust in total; finds give 220. Button's tale wants 2 of: a rug, a cushion, a Hearth treasure, a lighting change. Velvet's room wants a Gothic or Dream treasure, a light change or a named light | Both tales reward arranging the sanctuary without asking for anything new to be bought |
| **6. Established original-game save** (the gift recipient's shape) | All 3 tales offered at once; Button's first part already done from their existing room; 4 journal pages ready, 0 of 6 longer dreams ready, 5 secrets waiting, 0/35 finds. Nothing taken away; v4 → v5 keeps an exact `.v4-original` | Three tales at once could feel like a list. Each is offered only when its familiar is tapped, and "Not now" begins nothing, so it reads as invitations rather than tasks |

**Gaps found and handled this cycle:**
- **A real regression, fixed:** tapping a familiar opened its tale before it could tell its favourite story. A familiar about to reveal a story now does so first (`MoonTalesView.wants_to_talk`).
- **A friend's look named as a collection's next step before it could be earned:** now listed only once that friend's offering can be brewed.

**Gaps still open:**
- No tale for the other five familiars yet. The briefs are in TALE_BRIEFS.md; Morel's needs a new condition kind.
- Tale pacing is untested with a person.
- Makeup shows nothing until painted styles are approved.
