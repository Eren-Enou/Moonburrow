# Gameplay polish, December 2026

What changed for the player, milestone by milestone, with the evidence. Nothing
here claims that the game is enjoyable: that needs people (see the playtest
priorities at the end).

## 1. Player experience

Reviewed from six points of view: a new player, someone making a character,
a collector, an explorer, a player who has finished everything, and one coming
back after a break.

| Before | Now |
|---|---|
| A new player's one task, the first wish, was below the empty room and off the screen | The wish is the first thing on Home until the first friend arrives |
| Atelier and Journal took two full rows above the sanctuary | One row; the whole room fits on a Moto G screen |
| A message ("+6 Moon Dust") followed the player from page to page | News is said once, where it happened |
| Ten finds were ten taps; each finished ingredient needed two taps to store | **Handful** forages five; **Store ✦** stores exactly what the wish needs. Both only do what tapping could, and appear after the first friend |
| With everyone home, the board did not say what it was for | One line says so |
| The cauldron listed finished recipes first and at full size | What can happen now comes first; a recipe with nothing new folds to one line |
| After a discovery the only way on was "Carry on" | "See Button at home" goes to the new friend |
| **An unfinished Keeper sketch kept for later was silently overwritten when another Keeper was opened** | The sketch is listed in the Sketchbook and on Home, and opening another Keeper asks first |
| A Keeper merely looked at in the editor was later "recovered" | Only changed sketches are kept |
| The next step of a collection could be cut off mid-word | It wraps |

Evidence: `tests/player_experience_test.gd`, and the pictures `new_home`,
`early_home`, `early_forage`, `early_craft` in `tools/viewport_review.gd`.

## 2. A more inhabited sanctuary

| Before | Now |
|---|---|
| Eight fixed seats, the same every visit | The same eight places, shared out differently each visit; a friend often sits beside a treasure they love. Nobody moves while the player only looks at another page |
| Everyone breathed the same way | Each has a way of keeping still: Cinder slow, Hex quick, Wisp a little see-through. All off with reduced motion |
| Treasures were scenery | Touch one, and a friend who cares about it answers, or it describes itself |
| Friends spoke only to the player | 28 small exchanges between two friends, 17 of them about something the player placed, found, chose or finished. At most three unprompted lines or exchanges a visit; one bubble at a time; any tap ends it |
| Tapping someone mid-thought started an unrelated line | They carry on from what was just said |
| 3 everyday lines each | 6 each, and 32 things friends notice about the player's choices |
| A bubble among eight friends did not show who was speaking | It points at them, is only as wide as its words, and stays up long enough to read |

Nothing is saved, scored, needed or said about being away. All new writing is
provisional, in one file: docs/HOUSEHOLD_AUTHORING.md. Three older Button lines
that made Button anxious were brought into line with the approved personality.

Evidence: `tests/household_test.gd`; pictures `home_exchange`, `home_treasure`.

## 3. Making the sanctuary yours

| Before | Now |
|---|---|
| Ten nooks by name, ten lights and 18 treasures in one long page | Three short views: **Room**, **Treasures**, **Lights**, and two buttons under the room on Home that go straight to them |
| Nooks were a list; the player had to know where "Moonlit sill" is | Tap the nook itself, in a picture of the room |
| A treasure could be seen in the room only after it was bought | **Try it** shows any treasure in the room first, in each nook it suits, and says what would be put away |
| Treasures in catalogue order, no filter | Grouped by collection with how many are kept, which looks they go with, and whose favourite each is; filters for in the room, put away and still to find |
| "Keep for 75" was grey with no reason | It says how much more is needed |
| Undo covered treasures only | Undo covers treasures, lights and whole arrangements (20 steps, this session) |
| One room at a time | **Up to six arrangements kept**, each with its light, a picture, a name, and a one-tap comparison with the room as it is |

Saved arrangements are one optional list in the save (`arrangements`). There is
no schema change: a save without it is unchanged, an older build ignores it, and
using one never gives a light or a treasure that is not kept.

Evidence: `tests/arrangements_test.gd`; pictures `decor_room`, `decor_treasures`,
`decor_lights`, `decor_try`, `decor_kept`, `decor_compare`.

## 4. The Atelier over a long evening

| Before | Now |
|---|---|
| Undo only, 20 steps | Undo and **Redo**, 40 steps |
| No way to weigh two looks but memory | **Compare**: the sketch beside the Keeper as last saved, or beside a look set aside on purpose. Going back is itself undoable |
| Surprise me replaced everything at once | Four looks to choose from, for everything, or only the hair, face, outfit or colours. Nothing changes until one is tapped |
| Every colour was a fresh search through the list | Colours already on the Keeper and those chosen lately sit in one row at the top |
| A large sketchbook was one tall card each | Pictures, three to a row, with a switch to details. Everything that can be done with a Keeper is also in their portrait view |
| A first save returned to the top of a list | It opens the finished portrait, with hang, export, duplicate and companion beside it |
| A variation meant duplicate, find, open | **Save as a new Keeper** from the editor; the original is untouched |
| Removing named the Keeper | It shows them too |

The catalogue, its IDs, the saved recipe and the package brief are unchanged.
Evidence: `tests/keeper_session_test.gd`; pictures `keeper_colours`,
`keeper_compare`, `keeper_surprise`, `keeper_library`.

## 5. The Moon Journal and memories

| Before | Now |
|---|---|
| Finished tales and projects sat below the open ones, on one long page | Two sides of the same page: **Now** (tales under way, open projects) and **Memories**. No new navigation destination |
| Discoveries could be seen again only by finding the same glimmer in the same place | An album for each place, with before and after. What is not found yet is a number, never a name |
| A tale's memory listed the choices and the ending in one run of text | The scene as it was arranged, the Keeper who came (as they were), "As you told it" for the choices, then the ending |
| Pages were dead ends | Links from a tale to its friend, from the friend to their favourite place, its album and their tales, and to the Keeper as they are now. Back and Android's Back retrace the same steps |
| A friend's page named the Keeper beside them | It shows them |
| Links to a project or tale opened the top of the journal | They open the right side of it, at that card |
| Every collection listed all its members at once | Folded to what is yours and what comes next; the followed one is open |
| Long passages were set as tightly as labels | Story text has its own, airier setting |
| Empty sections were missing | Each says kindly what will be kept there |

Memories only read: the test compares the whole save before and after opening
every one of them. Evidence: `tests/memories_test.gd`; pictures
`journal_memories`, `memory_album`, `memory_find`, `memory_story`,
`memory_tale`, `familiar_page`.

## 6. The tale framework, ready for the remaining five

No shipped story was changed. Button's, Hex's and Velvet's tales read exactly
as before; Hex's practice cauldron (provisional, outside the story) grew.

| Before | Now |
|---|---|
| Every telling went through the same parts | Parts and beats can depend on an earlier answer, who lives here, or another tale. "Part 2 of 5" counts only this way |
| Every part was required | `gather`, `give`, `keeper` and `name` parts can be optional, with their own words for leaving them |
| The player could choose, but never name | A `name` part: a suggestion or up to 24 characters of their own, checked on entry and on load, usable in any line as `{name:…}` |
| One test per line | `all`, `not`, `named` and `brought` combine |
| Choosing in an arrangement jumped back to the top | It stays where it was |
| The cauldron reacted only to a change | **Cast it** and **Surprise me**; eight named moments and four ordinary lines; whispered, sung and backwards each move the picture differently (not with reduced motion). Still free, unsaved and endless |

Evidence: `tests/tale_framework_test.gd` plays 24 tellings of a fixture,
closing and reopening the save after every step; authoring:
`docs/TALE_AUTHORING.md`.

## 7. Sound, movement and touch

| Before | Now |
|---|---|
| One plain tone per kind of event, made again on every tap | Soft chimes, made once and kept. Choosing and page turns are the quietest; an arrival is the fullest |
| The same tap, identical, every time | Each sound steps through small variations, and steps back (to 8 dB) when it repeats quickly, so a long Atelier evening is not a drumroll |
| A second sound cut off the first | Three voices; the same sound twice in one instant is one sound |
| Choosing in the Atelier was silent | A very quiet touch of sound |
| A friend's arrival sounded like any other find | It has its own |
| Buttons changed colour when pressed | They also give a little under the finger |
| Dialogs and story beats appeared at once | They arrive over an eighth of a second; a choice redrawn in place does not flicker |
| Lamps and candles were still | A slow, shallow glow, each in its own time |
| Vibration was one strength for everything | Barely there for the everyday, a little more for what is rare. Still off unless chosen |
| Sound sliders had no reading and wrote the save at every step | Each says its level; effects are heard as they are set; the save is written once, on letting go |
| "Reduced Motion", "Haptics" | "Less movement", "Gentle vibration", each with a sentence about what it does |

Less movement turns all of the movement above off. Nothing blocks: the
longest effect is under a second and never waits for the player. Evidence:
`tests/audio_test.gd`, `tests/effects_review.gd`, `tests/ambience_review.gd`.
How it sounds on a phone's own speaker needs human ears.

## 8. Can everything be reached, and kept?

`tests/progression_audit.gd` lives 39 lives: 24 from a fresh save and five
from each of three older ones. Each player picks at random among what the game
offers at that moment, and sometimes just moves things about. The Forage board
is taken as given; Moon Dust is not.

| Question | Answer |
|---|---|
| Is anything unreachable? | No. All 8 friends, 18 treasures, 35 finds, 27 stories, 31 colours, 16 pages, 3 tales, 22 looks, 10 lights, 5 milestones and the keepsake, in every life, in any order |
| How long does it take? | 201 to 448 choices (middle 281) from a fresh save |
| Is grinding for Dust needed? | No. The game hands out 985 along the way; all treasures together cost 750 |
| Is anything ever taken away? | No. Checked after every choice, including looks and lights, which depend on other things |
| Is anything given twice? | No. At the end everything is asked for again; nothing changes |
| Does "what next" ever mislead? | No. Every suggested next step in a collection was open at that moment |

The greedy journey bot still finds its longest quiet stretches while gathering
for Nyx (59 taps) and for the shared treats (54 and 57). Nothing was changed
there: a person has to say whether that is slow or restful.
Two things are left for a decision (PROGRESSION_PROPOSALS.md): Neon Menagerie
has no early look, and Dust has no use once every treasure is kept.

## 9. Saves that survive

| Before | Now |
|---|---|
| A save stopped just before it took its place was ignored if the main file was missing or damaged | The finished copy is used: it is the newest. Only then the older one |
| Retiring or renaming content could make an older save unreadable, noticed only by someone's phone | `content/shipped_ledger.txt` lists 497 things saves rely on. The check fails if one stops being true |
| Every pressed button logged an engine error (new in section 7, found by the full suite) | Fixed |

| Treated badly | Result |
|---|---|
| A real process killed 30 times while saving a large sanctuary (`tools/save_kill_review.py`, desktop) | Nothing announced as saved was lost |
| Stopped at every step of a write (30 states of the three files) | The last thing done, or the one before; then the game goes on |
| 160 truncated or scrambled files | Never overwritten; with a copy, recovered and the damaged file kept; without one, saving pauses and says so |
| 6000 documents with one value replaced | Each judged without a fault |
| The largest possible save (64 Keepers, 64 companions, 24 outfits, 6 rooms) | 110 KB; unchanged after 25 rounds |
| The game closed after brewing, at an arrival, while placing, between two answers, while sketching, at a reward | Each is kept whole, once |

No save format change. Migration from v1 and v2 keeps the original bytes as
before (`tests/save_safety_test.gd`, `tests/baseline_save_test.gd`).

## 10. Quick pages, long evenings, many Keepers

Measured on the **desktop**, headless, with everything earned and 64 Keepers
(`tests/long_session_review.gd`: 970 actions in five rounds). The phone was off
the network while this was done, so these are **not** phone times; the Moto G
is slower. How long the game stands still, middle of several, in ms:

| Action | Before | Now | What it was |
|---|---|---|---|
| Open Wander | 136 | 18 | The map held five whole paintings (31 MB) to show five stamps. It now has its own small copies, made by `tools/small_scenes.gd` |
| Open the Atelier, 64 Keepers | 182 | 24 | Every portrait was built at once, some twenty layers each. Now only those on or near the screen (`keeper_shelf.gd`), never more than 36 |
| The sketchbook again | 142 | 22 | The same |
| Grimoire | 41 | 7 | Friends and treasures were decoded again for every page. Small pictures are now held between pages (about 30 MB at most) and let go of when the game is put away |
| Decor | 41 | 11 | The same |
| Place a treasure, change the light | 56, 54 | 47, 46 | Half of it is the save: written, read back, checked and copied. Left alone on purpose, apart from one check that was done twice |
| A tap in the editor | 15 to 18 | 15 to 18 | Nothing to mend |

| Question | Answer |
|---|---|
| Does anything pile up over an evening? | No. Nodes, resources and objects stay level and nothing is orphaned. Memory creeps by about 40 bytes for every node ever made; a loop of empty Controls does the same, so that is the engine |
| Is any Keeper ever missing while scrolling? | No. Checked at 40 places down the page: no empty frame on the screen, all 64 met |
| Anything else seen in the pictures? | Yes: names in a find album were cut to one line ("A door…"). They now take two lines, set a little smaller where needed, and no name is cut |

Pictures of 58 screens at the S26 Ultra's size, with its camera hole, were made
and 28 of them looked at; nothing was cut off or hidden. These are
**desktop simulations**. Compact buttons are 56 units tall, which is about
43 dp on the Moto G and 40 dp on the S26 Ultra; main buttons are 72 units,
about 55 and 51 dp.

From the phone, the last real numbers are Playtest 39's: Home 217 to 220 MiB,
sketchbook 264, editor 268 to 283, worst frame 34 ms. Still to measure there:
the table above, the keyboard, coming back after being closed by Android, and
memory now that pictures are held.

## 11. A build cannot quietly be wrong

Playtest 30 was built before its new art had been imported, and nothing said
so. Now `tools/preflight.py` looks before staging, after import and inside the
finished APK, and stops the build.

| What it stops | How |
|---|---|
| Art named but missing, or not imported | Checked in the source, in the stage and in the APK |
| A game the full suite has not passed | The suite leaves a stamp for exactly these files. `-AcceptUnverified` exists for measuring builds only, and is refused for a release |
| A wrong certificate, package name or version | Read back from the APK |
| Codex's art package with gaps or surprises | `preflight.py package DIR` reads it and installs nothing. At 47359be: 1497 new files, 235 MB, no problems |

Eight tests break a build on purpose, one of them the way Playtest 30 broke.

## 12. Giving it

[GIFT_DELIVERY.md](GIFT_DELIVERY.md) compares the ways of handing it over and
proposes one. `tools/gift_package.py` makes a draft on this computer: a page
that says how to install it, an A6 postcard with a QR code, and a private
archive to keep. Nothing was published, no name is in Git, and the QR code has
not been tried with a real camera.

## 13. The candidate: Playtest 41

Built from `991022c`, signed with the permanent identity (BUILD_VERIFICATION.md).
It is a playtest candidate, not a release.

| Evidence | Result |
|---|---|
| Full suite (`tools/run_checks.ps1`) on exactly these files | Passed; no engine error in the log |
| Preflight: source, stage, finished APK | 0 problems, nothing waived |
| Journeys played by machine, headless | 39 random lives to the very end; the greedy newcomer; a creator-first start; three older saves carried forward; each tale start to finish; an evening of 970 actions |
| Screens looked at (desktop simulation) | Moto G and S26 Ultra sizes, before and after |
| **On a phone** | **Nothing yet.** The phone was off the network; Playtest 39 is still installed there |
| **By a person** | **Nothing.** No claim is made that it is enjoyable |

### What is still missing

- **On the phone:** install 41, walk it, and measure (AGENT_HANDOFF.md, "On the
  phone, when it is back").
- **Artwork:** Codex's painted Atelier (about December 14; until then simple
  stand-in portraits), Button's table, and two secret finds. The Wanderings paintings
  are in, not yet approved.
- **Words:** Morel, Wisp, Selene, Cinder and Nyx have no tale; the framework is
  ready for them. The proposals for Hex and Velvet wait.
- **Defects known:** none that stops play. Small ones are in KNOWN_ISSUES.md.

### Decisions for the developer

1. **Back up the signing key** to separate media. Without it, one lost computer
   means no update can ever reach the gift.
2. How the gift is handed over: in person, or a page, and where
   (GIFT_DELIVERY.md).
3. The version it ships as. Proposed: 1.0.0, code 100.
4. Whether to register as an Android developer (free, limited) before updates
   in 2027.
5. Trying one installation on a real Galaxy before Christmas.
6. Approval of the Wanderings paintings and of Button's table composition.
7. Whether the five other tales are still wanted before the December 20 freeze.
8. Progression proposals P1, P2 and P5.

### What people should be asked first

1. Does a new player follow the first wish without help?
2. Is the gathering for the seventh and eighth friend slow, or restful?
3. Do they keep making Keepers after the first?
4. Do the friends' conversations feel alive, or repeat too soon?
5. Sound and vibration on a real phone: what do they turn off?

The full list is in PLAYTEST_GUIDE.md.
