# Human playtest guide

Automated runs show that everything is reachable. They cannot show whether it is enjoyable. This build is for finding that out with a real person.

## The app

- **Moonburrow Playtest** (`org.moonburrow.sanctuary.playtest`) is a third app on the phone, next to Moonburrow and Moonburrow QA. It has its own app data, so it cannot read or change the real game's save or the QA app's save. `tools/android_playtest.py` refuses any other package. It also checks that the main save bytes and the QA app's installed version are unchanged around every action.
- It is the same release engine and content as the QA build, signed with the permanent identity, non-debuggable and offline.
- It opens on a chooser of separate sanctuaries, each with its own save file:
  - **Painted Atelier** (from 46): trial artwork, marked as such. A finished sanctuary with Keepers and outfits made before the paintings.
  - **Painted Atelier, new player** (from 46): the same art, from the first scene.
  - **Fresh start**: a brand-new player, from the opening scene.
  - **Established sanctuary**: a finished original game (all eight friends home, every original decoration). On first open it migrates, exactly as the gift recipient's real save will, then meets the Creative Sanctuary features for the first time.
- Close the app (swipe it away) to return to the chooser. "Restart the … sanctuary" (from 46 behind "Begin again, and developer checks") asks first: the first tap only arms it ("Tap again to erase it"), and the second deletes only that playtest save, inside this app.
- **Art swap rehearsal** (from playtest 21) is a developer check, not part of the game. It draws every wardrobe look through a stand-in repaint and shows how drawing errors look. It saves nothing. From playtest 23 it also shows three dye-mask samples (mask, no mask, solid); from playtest 24, four makeup samples drawn with stand-ins (no real makeup is in the game yet).
- **Large catalogue rehearsal (×10)** (from playtest 23) is a developer measurement, not part of the game. It opens a fresh copy of the established sanctuary with ten times the Keeper pieces, made up in memory. Use the normal sanctuaries for a human session.

## Building and installing (agent or developer)

Playtest code 47 is installed on the Moto G now (Dec 11), and is the one for the next human session. All four sanctuaries are unused. To rebuild, use the next code (the example below shows 20). Run under the lease, with the signing directory as in AGENT_HANDOFF.md:

```powershell
python tools/agent_session.py run --agent claude -- powershell -NoProfile -File tools/release_signing.ps1 -Action BuildPlaytest -SigningDirectory $sd -JavaHome 'C:\Program Files\Eclipse Adoptium\jdk-17.0.4.8-hotspot' -QaVersionCode 20
```

```powershell
python tools/agent_session.py run --agent claude -- python tools/android_playtest.py --output .tools/android-playtest/p20 install build/release-qa/moonburrow-0.3.0-playtest-20.apk
```

Other commands: `launch`, `stop`, `capture LABEL`, `tap X Y`, `swipe X1 Y1 X2 Y2`, `back`, `memory`, `logcat`. Evidence stays in the ignored `.tools/` folder.

## Running a session

Hand the tester the phone with the Playtest app open on the chooser. Say as little as possible: "It's a cosy game, do whatever you like, think out loud if you want." Don't explain the controls. Sit where you can see the screen; note times.

Suggested order: **Fresh start** for 20–30 minutes, then a break, then **Established** for 15–20 minutes. A different person, or a later day, can do the other one first.

## What to watch for

Write down what happens, not what you think it means. These questions are prompts, not a script.

**First minutes (Fresh)**
- How long until the first deliberate tap? Do they read the opening, or skip it?
- Do they pick a first Keeper look, or "Decide later"? Do they look confused by either?
- After the opening, do they know what to do at Home? Do they notice the ideas card, and use it?

**The painted Atelier** (PAINTED_ATELIER_PLAYTEST.md; the art is on trial, so opinions about it are what we need)
- Make three Keepers who are nothing alike. Was anything you wanted missing, or hard to find?
- Do the four face shapes look different enough to matter? Is Larger the right place to start?
- Is light makeup too light? Does each dye look as you expected?
- What looks wrong beside the paintings? (Pieces named "old art" are known.)

**The middle**
- Do they find the merge board on their own? Do they understand merging? Do they enjoy it, or rush it?
- When a friend arrives, do they smile, read, or tap straight past it?
- Do they wander to a place unprompted? Do they tap glimmers? Do they read the find text?
- Do they open the Atelier? How long do they spend making a Keeper? Do they come back to it?
- Any moment where they say "what now?" or put the phone down. What was on screen?

**Familiar Tales** (Button's approved narrative from playtest 33; the table art is still a placeholder)

- Do they notice the tale offer when tapping a familiar, or the cards in the Moon Journal? Do they read the story text, or skip it?
- Do "Not now" and returning later feel natural, or like a nag?
- **Button's invitation and the treat**: do they pause over the choices as a matter of taste, or tap the first one? If they choose a treat they have not made, is it clear where to make it, and that any of the four will do?
- **The quiet moment after the table** (Act IV): does it land, or do they tap through it?
- **Hex's stone** (from 46): is it clear that two things go beside it? Do they try more than one pair, and does anyone feel they got it wrong or look for the best one? Do whisper, hum and call look different to them? Do they write a name of their own, and does it matter to them afterwards? More: docs/tales/HEX_IMPLEMENTATION_NOTES.md.
- **Visiting the workbench** (on the finished tale): do they find it? Do they stay?
- **Velvet's guest**: do they enjoy choosing which Keeper to bring, and notice that Keeper in the ending?
- **Setting the table**: do they try several options and colours, or accept the defaults? Do they read Button's reactions? Do they look pleased with the picture? How long do they spend there?
- Does the ending feel like *their* table and *their* answers? Do they notice friends turning up?
- Do they find "Remember it" on the finished card? Do they notice Button mentioning the table later at Home?
- (Build 45 and earlier) At Hex's guess, do they reason from the clues, or try every option? Does a wrong guess feel safe?
- Does Velvet's "change your Keeper" step feel like an invitation, or a chore?
- Is a tale's ending, and its reward, worth the time? Which tale do they talk about afterwards?

For a quick look at the table without playing up to it, the chooser's **Tale rehearsal · Button's table** opens a copy of the established sanctuary with Button's tale ready to begin and one of each treat made (from playtest 34; earlier builds start at the table). It continues until the tale is finished, then begins again. Use the real sanctuaries for a human session.

**Keepers' gallery and details** (playtest 28+)
- Do they find "About them" in the Name tab? Do they fill in a title or pronouns, or skip it? Does "only for you" reassure them?
- Do they open a portrait full screen, and page through with Next? Does the gallery feel like a collection worth looking at?
- In the Keeper editor, do they choose from the pictures easily, and find the facial features under Face (playtest 39)?
- Do they find "Save as a picture" in the full-screen viewer (playtest 38)? Do they know where the picture went?
- Can they always see what they are typing? (The keyboard fix is in playtest 32.)

**The new places** (playtest 31): do Mosswild, Moonwater and Starfall feel like different places now? Do the glimmers sit where they would expect to look?

**Established sanctuary**
- Does the migration feel like *their* sanctuary continuing, or like a new game?
- Which new thing do they find first: ideas, wanderings, the journal, the Atelier or Decor?
- Do they share a treat with a friend? Do they find the island's story pages?
- Do they follow a collection? Do they open a look preview?

**New on December 10** (playtest 41; what changed is in GAMEPLAY_POLISH_REPORT.md)
- **A new player's first minute**: the wish is now the first thing on Home. Do they follow it without help?
- **Handful and Store ✦** on the board: do they notice them once they appear, and do they feel like a kindness or like skipping the game?
- **Friends talking to each other, and treasures that answer a tap**: do they notice on their own? Do they laugh, or does a line come back too often?
- **Keeping an arrangement, and comparing it** in Decor: do they keep a second room, or never think of it?
- **Compare and "Surprise me" in the Atelier**: do they use Compare before saving? Do they keep making Keepers once the first one is done?
- **Memories**: do they open them at all? Do they read a tale again?
- **Sound on the phone's own speaker, and the vibration**: too much, too little, or not noticed? Does anyone turn it off, and which part?
- **Speed**: any page or tap that makes them wait or tap twice?
- **Friend seven and eight, and the shared treats**: the longest gathering (54 to 59 taps). Slow, or restful?

**After Playtest 41** (needs Playtest 42 or later; CREATIVE_LONGEVITY_REPORT.md)
- **Pages & ideas**: does an idea start a Keeper, or feel like homework? (It must not.)
- **Several looks for one Keeper**: do they find it, and is it different enough from an outfit?
- **Tell it again, and sitting with a friend**: does anybody do either twice?
- **Somebody who has everything**: what do they open first the next evening?

**Overall**
- What did they come back to without being asked?
- Anything they tried to tap that didn't respond? Any text too small, cut off or confusing?
- Did anything feel like a chore, a wait or an obligation? (Nothing should.)
- At the end, ask: "What was your favourite moment?" and "Was there a moment you were bored or lost?"

## Known limitations of this build

- In Fresh start and Established, Keeper portraits use the Pilot v1 placeholder components; only the two Painted entries show the trial paintings. The wardrobe "looks" are combinations of existing components, not new painted clothing.
- Mosswild, Moonwater and Starfall have their own paintings, and eight finds have their own icons (playtest 31); all are provisional. Two secret finds still use decoration icons (ART_REQUESTS.md).
- The personal tribute and the cockatiel are absent pending approval.
- The established sanctuary is a synthetic complete original-game save, not the recipient's actual save, and it has no Keepers yet. A real recipient's sanctuary may differ in decorations and settings.
- The Playtest app shows "Moonburrow Playtest" as its name and has the same icon as the other two.
- **Playtest 50 is installed now** (ANDROID_QA.md, December 17): Button's, Hex's and Velvet's tales with the Phase II art. One Hex screen ("Try something with the stone") still shows the old portrait until Playtest 51. Playtest 48 before it (December 11). 47 before that. Earlier, 45, and 39: It adds pictures for every Keeper choice. Restart Fresh and Established from the chooser first. Playtest 32: It adds the Keeper gallery and details, the new Wanderings paintings and the keyboard fix to playtest 27. Do not install playtest 30 (an invalid build).
- Earlier: **Playtest 27 was the build for a human session.** Playtest 25–27 were walked on the phone for Button's rebuilt tale (ANDROID_QA.md, Dec 9). Its words and the table art are placeholders to be replaced, so judge the *shape* (choosing, arranging, the ending reflecting it), not the writing or the drawing.
- Earlier: **Playtest 23 was the build for a human session.** Phone validation (playtest 20–23) covered the welcome, longer dreams, rewards, decor tools, lights, ideas, a find, a treat story, follow and unfollow, a look preview, the fresh opening and the rehearsal screen (ANDROID_QA.md). It did not cover a full human session; that is what this build is for. Worth watching: whether the welcome and ambient lines feel warm or intrusive, whether secrets' clues are findable, and whether the longer dreams feel like aims or chores.

## Earlier: the 0.1.8 Windows alpha playtest (historical)

Kept for the record; superseded by the Android playtest app above.

The developer chose **“Play the current alpha before deciding”** when asked about the compressed collection route versus the original provisional 2–5 hour target. Pacing remains undecided. No quantity, reward, price or timer change follows from this response.

The stable Windows review copy is `build/review/Moonburrow-0.1.8.exe`, SHA-256 `dfcc3f3897a48b9639111ab90b9bf1c80581556455214e1008f13635db6d3454`. It is a byte-identical copy of the verified embedded-package 0.1.8 executable. Later development exports use a different path. This copy uses the normal Moonburrow player save; automated checks use isolated test saves. Do not reset existing progress merely to complete a checklist. Record whether this was a first session or a return visit.

Try the game at your own pace, preferably before reading any solution or automation scripts. Useful observations are:

- Where did you first feel unsure what to do? Was Store versus Harvest clear?
- Did the first discovery and first decoration feel rewarding? Was there an obvious next thing you wanted to try?
- Did merging feel satisfying, repetitive or too brief? Which offering, if any, felt like busywork?
- After leaving and returning, could you understand what was ready without remembering your last actions?
- Did you want to continue collecting or arranging the room? What prompted you to stop?

Approximate elapsed time is useful if convenient, but this is not a timed challenge. Note the version, which friends you met, what you decorated, and any specific confusing screen. Enjoyment and clarity matter more than completing the roster quickly.

The 0.1.9 development change makes the Home wish and Forage reminder aware of prepared offerings and stocked recipes. The stable 0.1.8 pacing copy predates this guidance fix; keep that distinction when reporting confusion. Neither version changes the collection costs or rewards.

This Windows review does not replace the physical Android test: touch/scroll/Back, cutouts, haptics, suspension/force-close, offline use, update retention and memory/performance remain separate gates on the identified 4 GB / 64 GB phone.
