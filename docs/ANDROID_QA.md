# Physical Android QA — closed original-alpha cycle

## December 21 — Playtest 56 on the Moto G

Built from `ce32856` after the official checks (preflight source 9500, stage 8142, apk 2437 checks; 0 problems). APK SHA-256 `1dd02ca94a33b90487626fd9334cf6366e5e3013757ce9b5eed9e2d616bb8c95`, versionCode 56, the same certificate. Installed over 55 as an update; the main save stayed byte-equal and the QA app unchanged.

| Checked | Result |
| --- | --- |
| Launch and the sanctuary list | **Pass.** All five entries present |
| Home in "Established sanctuary", Button's longest line | **Pass.** The bubble sits above the friends, hides no face and points to the speaker. The first time on a phone |
| Memory, logcat | 195 MiB PSS at Home. No Moonburrow errors (four system lines from the phone's own libraries) |

Not checked: sound, and the growth turn's pause (unchanged code; needs a trace). Wisp E and Cinder's pieces are in the APK but no player can reach them. The Starfall prototype is not in the APK.

## December 20, evening — Playtest 55 on Moto G: the day's changes

**Build:** 55 (source `f797765`, SHA-256 `11609da4…6418329c99`) over 54, a same-key update the developer asked for ("build playtest"). The full official suite passed on this exact code first; the build's three preflights found 0 problems. **55 is installed now.** Main save byte-equal and QA app unchanged at install and after every step. Played in Established sanctuary only; "Painted Atelier · continue" and "Fresh start" were not opened. Captures: `.tools/android-playtest/p55` (ignored). Automated taps and screenshots, not human acceptance.

| Check, with real taps | Result |
|---|---|
| Update over 54, Established sanctuary opens | **Pass.** 8 of 8 friends, 16 Moon Dust, as before |
| Friends' sizes at home | **Pass.** All eight on and around the rug, none overlapping the speech card |
| The arrow on main pages | **Pass.** On Home, the Journal, the Grimoire and Wander while there is more below. It is a hint: tapping it does nothing |
| Morel told again from Morel's page in the Grimoire ("Remember", then "Tell it again") | **Pass** |
| First growth turn ("Place the dew") | Worst frame **246 ms** (452 ms in 54), p95 22 ms, 73 fps. Still one visible pause |
| Second growth turn ("Clear the rim") | **Pass.** Worst 22 ms, 85 fps |
| Wildsong grown, kept "just like that", left unnamed | **Pass** |
| The first garden after telling it again | **Pass.** Still Crystalroot, "Moss and Moon" |
| Moonwater's glimmers | **Pass.** Five gold-ringed glimmers, clear against the water |
| Memory after the tale and Wander | 295 MiB PSS (304 in 54) |
| Log of the last launch | No errors |
| Sounds when a friend arrives, Morel's growth sounds, Collections' treasures, a person's reading | Not checked: no friend arrives in this save, and sound cannot be heard through these tools |

The app is stopped.

## December 20 — Playtest 54 on Moto G: what 53 left open, and double taps

**Build:** 54 (source `d8c4562`, game code `cfe4b4f`, SHA-256 `762ef7aa…6ddad535`) over 53, a same-key update with the developer's yes. **54 is installed now.** Main save byte-equal and QA app unchanged at install and after every step. Played in Established sanctuary only; "Painted Atelier · continue" and "Fresh start" were not opened. Captures: `.tools/android-playtest/p54` (ignored). Automated taps and screenshots, not human acceptance.

| Check, with real taps | Result |
|---|---|
| Yesterday's first garden and living garden after the update | **Pass.** Crystalroot and Moonbloom |
| The arranging page whole on first view (cut off in 53) | **Pass**, first telling's page and redesign |
| Wildsong, previewed in a redesign and grown in the tale | **Pass** |
| "Leave it as it was" after a preview, then force-stop and reopen | **Pass.** Still Moonbloom |
| Morel told again with a double tap on every page but the two growth turns, which were single taps | **Pass.** One step each, nothing skipped |
| Left unnamed | **Pass.** "I'll know it anyway." |
| The first garden, its name and choices after telling it again | **Pass.** Unchanged |
| Button's first three pages with double taps (skipped lines before) | **Pass.** "Not now" keeps the place |
| Velvet to the worktable with double taps; the worktable after one choice | **Pass.** All of it fits, with "I think it's finished." |
| The arrow on pages that go on | **Pass.** Gone at the bottom |
| Frames on a page turn with a picture | Two growth turns and one mask: 95% within 11.3 ms. Worst 34 and 45 ms, but **452 ms once**, on the first growth turn measured; not seen again and not explained |
| Memory after three tales | 304 MiB PSS |
| Log of the last launch | No errors |
| "Soft moss" | Draws nothing, as specified, and reads as soil on the phone too |
| Sound, a failed save, the first Keeper's double tap, Hex, a person's reading | Not checked |

The app is stopped. Button's and Velvet's tales are part-way through in Established sanctuary.

## December 19, night — Playtest 53 on Moto G: Morel's tale

**Build:** 53 (source `7f8593e`, SHA-256 `35f38a6e…9a7e3659`) over 52, a same-key update with the developer's yes. 53 was installed until December 20. Main save byte-equal and QA app unchanged at install and after every step. Played in Established sanctuary; the developer's "Painted Atelier · continue" was not opened. Captures: `.tools/android-playtest/p53` in the wisp-morel worktree (ignored). Automated taps and screenshots, not human acceptance.

| Check, with real taps | Result |
|---|---|
| The older save opens; Morel's card in the Journal | **Pass** |
| Lichen, bark, amethyst: each drawn at once, with its remark | **Pass** |
| First view of the arranging page | **Fault.** The bottom of "Set the habitat" was cut off by the space kept for the camera; still tappable. Fixed after the run (`9e23e1c`) and measured by `garden_test`; not in 53 |
| Four phases to Crystalroot | **Pass** |
| Two quick taps on "Place the dew" and on "That's its name" | **Pass.** One step each |
| Force-stop at the second phase, reopen | **Pass.** Part 4 of 8, same picture and words |
| A name on the phone's own keyboard; Back closes it | **Pass.** The field stays above the keyboard and keeps the name |
| Ending, Memories, Remember it | **Pass** |
| Redesign to open moonlight, preview, keep | **Pass.** Moonbloom |
| Force-stop, reopen: first garden and living garden | **Pass.** Memory still Crystalroot, living garden still Moonbloom |
| Home and back | **Pass.** Same page |
| Memory | 239 MiB PSS |
| Log of the last launch | No errors. Earlier launches' logs were not read |
| Wildsong, leaving it unnamed, Cancel, sound, frame rate, a person's reading of it | Not checked |

The app is stopped.

## December 17, late — Playtest 52 on Moto G: all eight in their newer paintings

**Build:** 52 (source `6d5ac12`, SHA-256 `1db3c035…ec7393698`) over 51, a same-key update with the developer's yes. **52 is installed now.** Main save byte-equal and QA app unchanged at install. Same rehearsal copy. Captures: `.tools/android-playtest/p52` (ignored). Automated taps and screenshots, not human acceptance.

| Check, with real taps | Result |
|---|---|
| Home | **Pass.** All eight in the newer style, one look. In this arrangement Velvet stands partly behind Cinder |
| Grimoire, all eight tiles | **Pass** |
| Nyx's page | **Pass.** New painting and description |
| Log | No script errors |
| Memory, Grimoire | 243 MiB PSS (51: 269 MiB) |
| Wander, company scenes, discovery, treat stories; rapid input, cancel, audio, the Atelier | Not checked in the first pass; Wander and the Atelier walked the same evening (below) |

The app is stopped.

**Same evening, Wander and the Atelier on 52** (real taps, same rehearsal copy):

| Check | Result |
|---|---|
| Wander: Moonlit Meadow, Moon Altar Ruins, Moonwater Shallows, Starfall Clearing | **Pass.** Button, Hex, Velvet, Wisp, Selene and Nyx stand in their newer paintings; Morel and Cinder were seen at Home only |
| A glimmer (sporecaps) | **Pass.** Discovery card, Duskmushroom to the pantry |
| Tapping Hex in the meadow | **Pass.** Hex's line appears below the scene |
| Keeper creator: hair choice, Undo, Redo | **Pass** |
| One tap on Surprise me, then 12 quick captures (`burst` taps once; first recorded here wrongly as 12 taps) | **Pass.** It opened its chooser of four and stayed responsive |
| Cancel with edits | **Pass.** "Keep this Keeper?" offers save, discard or keep editing; discard returned to the Atelier with nothing saved |
| Animal creator (familiar designs): opens, Coat tab, Cancel | **Pass.** Still the original drawn style, kept as the separate companion system; beside the painted familiars it now looks plainer |
| Log | No errors |
| Memory | 254 MiB PSS |
| Audio, Morel's and Cinder's Wander spots, company scenes and treat stories | Not checked in that pass; audio and company scenes walked next (below) |

The Keeper creator is the live (drawn) catalogue; the painted Atelier stays off, as instructed. The app is stopped.

**Then company scenes and audio on 52** (real taps, same rehearsal copy):

| Check | Result |
|---|---|
| Sit with Morel (Mosswild Grove), touch, "Somewhere else" (Moonwater Shallows), Back, Carry on | **Pass.** Newer painting in both places; a line each touch; Back returns to the page, Carry on to the Grimoire |
| Rapid input, really: 10 taps on Morel in under a second (`adb shell input tap` in a loop) | **Pass.** One new line, steady, no error |
| Sit with Cinder, touch | **Pass.** "Adequate," says Cinder |
| Sit with Velvet (Moon Altar Ruins) | **Pass.** Reads well on the stage, unlike at Home |
| Audio, as the phone reports it (`dumpsys audio`, `media.audio_flinger`, read only) | The game holds one started media track on the speaker, 0 underruns, ~81 ms latency; media volume 11 of 15, not muted; in game music 20%, ambience 35%, effects 55% |
| Audio, as heard | **The developer listened on the phone and reported the sound is fine** (December 17). Their report, not an automated check |
| Log; memory | No errors; 252 MiB PSS |
| Treat stories ("Share a Dreamcap Tea") | Walked next (below) |

The app is stopped.

**Then treat stories on 52** (fresh rehearsal copy, which stocks at least one of each of four treats):

| Check | Result |
|---|---|
| Morel: Share a Dreamcap Tea | **Pass.** Story with the newer painting and Morel's note (the steam called Gerald); "Kept in the Grimoire" |
| Morel's page afterwards | **Pass.** 1 of 3 noticed, the note shown, the share button gone |
| Cinder: Share an Ember Truffle, tapped twice quickly | **Pass.** One story, with the newer painting and Cinder's note; page shows 1 of 2 noticed, no share button. With one truffle stocked this does not prove a second share would be refused |
| Craft (the cauldron) afterwards | Opens; "Share one with Button" still offered |
| Log; memory | No errors; 252 MiB PSS |

Audio by ear: the developer reported it fine (above). The app is stopped.

## December 17, evening — Playtest 51 on Moto G: the newer paintings everywhere

**Build:** 51 (source `6fd8196`, SHA-256 `fb6ff672…b65affb8a`) over 50, a same-key update with the developer's yes. **51 is installed now.** Main save byte-equal and QA app unchanged at install. Same rehearsal copy as 50; its progress (Velvet at part 3) survived the update. Captures: `.tools/android-playtest/p51` (ignored). Automated taps and screenshots, not human acceptance.

| Check, with real taps | Result |
|---|---|
| Home | **Pass.** The newer Button, Hex and Velvet sit among the other five. Velvet, a slim standing figure in the same square, reads a little smaller than the seated friends |
| Journal cards, Grimoire | **Pass.** The newer paintings |
| Hex: "Try something with the stone" | **Pass.** The study pose, no longer the old portrait |
| Log | No script errors |
| Memory, Grimoire | 269 MiB PSS |
| Wander, company scenes, discovery, treat stories | Not opened on the phone; checked at phone size in `viewport_review.py` (Home, journal, profile, Grimoire) |
| Rapid input, cancel, audio, the Atelier | **Not checked** |

**Still the older style in 51:** Morel, Wisp, Selene, Cinder and Nyx. The developer then chose the newer paintings for them too (after 51; not yet on the phone). The app is stopped.

## December 17 — Playtest 50 on Moto G: the Phase II art in the tales

**Build:** 50 (source `1f9545c`, SHA-256 `1f42e0e0…a892e94b17`) over 48, a same-key update with the developer's yes. **50 is installed now.** Main save byte-equal and QA app unchanged at install. The phone was re-paired over wireless debugging by the developer; the pairing code was entered by them. Captures: `.tools/android-playtest/p50` (ignored). Automated taps and screenshots by Claude, not human acceptance.

**Where:** the chooser's "Tale rehearsal · Button's table" (its own copy of the established sanctuary). Button's, Hex's and Velvet's tales were played there. "Painted Atelier · continue", Fresh and Established were not opened.

| Check, with real taps | Result |
|---|---|
| Button: welcoming, standing, seated with tea | **Pass.** Welcoming at the invitation, standing through the treat and table, seated from "Oh. Yes. Sitting down." to the end |
| Hex: paw-fur study pose (HEX-03) | **Pass.** Shown in "Investigate the unusual stone". At about 190 px the pads are too small to judge the fur |
| Hex: Moon's Echo ribbon (HEX-14A) | **Pass.** No hard edges, enlarged from the capture |
| Hex: notebook page (HEX-17) with a 40-letter name | **Pass.** Picture, name and notes all inside the clear parchment |
| Velvet: ornaments on the bridge | **Pass.** The pearl sits on the bridge |
| Velvet: ivory | **Fail (art).** Ivory paints as a pale sage, with pink leaves; the swatch is cream. For Codex (docs/art_integration) |
| Hex: "Try something with the stone" | **Fixed after the run.** The stage had no pose, so for one screen Hex became the old companion portrait. It now uses the study pose; tested for every Hex and Velvet stage. Needs Playtest 51 to be seen on the phone |
| Return and reopen mid-tale | **Pass.** Closed during Velvet's part 1; Home offered "See what Velvet found" and the journal said Part 1 of 4 |
| Name field with the keyboard up | **Pass.** The field and its button move above the keyboard |
| Memory, Velvet's worktable after all three tales | 285 to 300 MiB PSS |
| Frames, sampled while idle on a tale | 84 to 87 fps, p95 interval 11 ms, worst 67 ms |
| Rapid input, cancel, audio, the Atelier, log | **Not checked** this run. The app was stopped before the log was read |

![Button, Hex and Velvet on the Moto G](art_integration/phone-50.jpg)

**For the developer: two designs of each familiar.** The tale poses are the newer approved paintings (for Button, the central `approved/masters/BUTTON-00_v3.png`: a tan lop in a green cardigan). The offer screen, the closing scene, the journal card and Home still use the older companion portraits (a cream rabbit with a pink bow for Button, a lilac witch for Hex, a pink lop for Velvet). On the phone each tale opens and closes on the old design and shows the new one in between. This predates Phase II for Hex and Velvet. **Decided the same day: the newer paintings everywhere** (art_integration/README.md). Not yet seen on the phone.

**Left as found:** the rehearsal copy holds a finished Button tale and Velvet at part 3; it begins again from the chooser. The app is stopped.

## December 11, afternoon — Playtest 48 on Moto G: hair fitted, eight brows

**Build:** 48 (source `7159e0b`, SHA-256 `d02c9c62…685ddbe`) over 47, a same-key update with the developer's yes. **48 is installed now.** Main save byte-equal and QA app unchanged at install.

**Found at the chooser:** "Painted Atelier · continue". The developer had played that sanctuary since 47 was installed, so it was left alone. The check used "Painted Atelier, new player": a first Keeper (Midnight lace) was made, then edited without saving.

| Check, with real taps | Result |
|---|---|
| Gathered coils | **Pass.** No skin at the temples |
| Curtain locks with Ribbon Waves and Astral Cascade | **Pass.** Roots tucked under the hairline |
| Brows | **Pass.** All eight offered with pictures; Full brows worn and drawn |
| Editor memory | 290 MiB, wearing Full brows |
| Log | No script errors |

![Gathered coils, Curtain locks with Ribbon Waves and Astral Cascade, Full brows](art-review/keeper-painted/phone-48-fixes.png)

**Left as found:** the edit was discarded and the "new painted" sanctuary restarted from the chooser, so it is unused again. The developer's painted sanctuary was not opened. The app is stopped.

## December 11 — Playtests 46 and 47 on Moto G: the painted Atelier

**Builds:** 46 (source `57e860b`, SHA-256 `0ec96b37…965afe`) over 45, then 47 (source `cbf2ac1`, SHA-256 `3e902717…5efa97d`) over 46, same-key updates. 48 has replaced 47 since. Main save byte-equal and QA app unchanged both times. Captures: `.tools/android-playtest/p46` and `p47` (ignored). Automated taps and screenshots by Claude, not human acceptance.

PAINTED_ATELIER_PLAYTEST.md, section 3, has the results and the comparison; section 4, what the artwork still needs.

| Memory (PSS, MiB, single samples) | 46 | 47 |
|---|---|---|
| Painted Atelier, Home | 291 to 302 | 275 |
| Sketchbook | 336 with four Keepers, **435 with 13 (fail)** | **303 with 14**, 307 scrolled |
| Editor, after rounds of ten pages | 324 to 329 over five rounds | 351, 351 |
| Surprise me | 371 | 417; 292 back in the sketchbook |

The 435 was every layer of every Keeper near the screen. Corrected in 47. Surprise me and Compare still hold whole portraits.

Frames: `tapprobe` on six editor taps in 47, worst 11 to 56 ms (the 56 is choosing Split dye), 95% within 11.3 ms. No errors in either log.

Afterwards the two painted sanctuaries were restarted. Fresh and Established were not opened. All four are unused and the app is stopped. **Not done:** Hex's adventure on the phone, "Save as a picture" with the paintings, the S26 Ultra.

## December 10, night — Playtest 45 on Moto G: the first portraits answer a tap

**Build:** 45 (source `26d4024`, SHA-256 `cd57ae5e…17598d`), same-key update over 44; main save byte-equal, QA app unchanged. In a new game a tap on the Celestial portrait chose it, and it hangs at home: **Pass.** Established opens as it was left, 262 MiB. No errors in the log. Fresh was restarted afterwards and opens on the first scene.

Established was then restarted too, with the developer's yes, and opened once: eight friends, 16 Moon Dust, no Keepers, three tales and the ideas below the room. It was restarted again, so **both sanctuaries are clean for a person.** One engine line in the log (`can_process`, not inside the tree) comes from the chooser's own Restart button, not the game; mended for the next build. Automated taps by Claude, not human acceptance.

## December 10, night — Playtest 44 on Moto G: the two editor corrections

**Build:** 44 (source `a963ac0`, SHA-256 `879c55de…820963`), same-key update over 43, **installed now**; main save byte-equal, QA app unchanged. Captures: `.tools/android-playtest/44` (ignored). Automated taps and screenshots by Claude, not human acceptance.

| Area | Result |
|---|---|
| The editor's tabs | **Pass.** In the same place on Hair and Face; a second tap on Face stays on Face |
| Choices, real catalogue | Worst frame 11 to 45 ms, as on 43 |
| **Choices, ten times the pieces** | Better: 22 to 45 ms in four of six hair choices, **123 ms in the other two** (43: up to 202) |
| **Memory (PSS, MiB, single samples)** | Home 262, 275 after two rounds of the pages; sketchbook 298; **editor 282 to 296** (43: about 305); **Surprise me 320** (43: 329), 299 after it closes. Ten times the pieces: editor 290 to 307 (43: 317 to 340), Surprise me 342 (43: 356) |
| The first start after the install | Home 293 once; 262 after a restart |
| **A new game, from the first scene to Button** | **Pass.** Fresh was restarted with the developer's yes. The opening, a first look, Home with the wish first and the portrait hung; two sprouts, a Moonleaf, the biscuit, the altar, "A new soul finds you". Each step's hint shows where it is needed, and the next button is the gold one |
| Closed by force with the Moonleaf on the board, and again the moment Button arrived | **Pass.** The leaf and its hint were there; then Button was home with 25 Moon Dust and the tale ready |
| **The portraits in "Who keeps this island?"** | **Fail, fixed after 44.** A tap on a portrait did nothing; only the name below it answered |
| Log | No errors |

Fresh was restarted once more afterwards: it opens on the first scene for whoever plays next. Established still holds test data.

## December 10, evening — Playtest 43 on Moto G: the six corrections, and the rest of the list

**Build:** 43 (source `7fca6c1`, SHA-256 `487bc625…ff51e05`), same-key update over 42, **installed now**; main save byte-equal, QA app unchanged. Captures: `.tools/android-playtest/43` (ignored). Charging throughout.

**Automated taps and screenshots by Claude, not human usability or enjoyment acceptance.** The art is still Pilot v1.

| Area | Result |
|---|---|
| **The six corrections** | **All pass on the phone:** no lit nook after swipes ending on the window; the room kept again "with" its portrait; names beside the picture in Details; whole gold frames; no empty page in Button's tale told again; the editor lets go of pictures |
| **Memory (PSS, MiB, single samples)** | Home 267 with a portrait hung, level over three rounds of the pages; sketchbook 297; **editor about 305 and level over three rounds of all its tabs** (42: up to 313); **Surprise me 329** (42: 345 to 348), back to 309 when it closes. The aim was 320: the editor is under it, Surprise me just over while open |
| Kept rooms | **Pass.** Light changed, the kept room compared and used, Undo brings back the changed light |
| Three looks for one Keeper | **Pass.** Kept, turned through in the editor, changed into from the Keeper's page; the others stay |
| 14 outfits on the rail | **Pass.** Scrolling at 86 to 89 frames a second, worst frame 34 ms, 289 MiB |
| Save as a picture, leaving at once | **Pass.** The file is in Downloads |
| Two tales at once | **Pass.** Button's put away between two sentences, Hex's begun, then a force-stop: both are kept, and Button's goes on after the answer given |
| A tale told again and remembered the new way | **Pass** (Hex's, on Established). Hex's practice cauldron opens |
| An early game from an older build (Fresh) | **Pass.** Opens as it was left; every page opens; Home 257 MiB |
| Editor choices, real catalogue | Worst frame 11 to 45 ms, 95% within 11.3 ms |
| **Ten times the pieces** (rehearsal) | **Slower than before:** a hair choice holds the screen 22 to 202 ms (39: 78; 23: 45, before the choices had pictures). Editor 317 to 340 MiB, Surprise me 356. Not the real game; see LARGE_CATALOG_READINESS.md |
| 15 minutes idle at Home | **Pass.** 83 to 88 frames a second, worst frame 67 ms, memory 261 to 268 and back to 261 |
| Warmth | 34.0 °C before the idle, 34.1 °C after |
| **The editor's tabs** | **Found here, fixed after 43.** Leaving Hair moved all nine tabs up, so a second tap could land on the wrong one |
| Log | No errors |

**Not done:** the opening of a new game. It needs Fresh restarted, which erases that playtest save; that is the developer's to press. More test data is on Established now (14 outfits, three looks for Juniper, a second kept room), and four test pictures of Keepers are in the phone's Downloads (`moonburrow-…png`, December 9 and 10).

## December 10 — Playtest 42 on Moto G: pages, looks, rooms, a tale told again

**Build:** 42 (source `e508d1d`, SHA-256 `476b878c…b75a0c`), same-key update over 39; main save byte-equal, QA app unchanged. Captures: `.tools/android-playtest/42` (ignored). The phone was charging throughout.

**Automated taps and screenshots by Claude, not human usability or enjoyment acceptance.** On Established, one Keeper (Juniper), an unnamed Keeper, a page, a look and a kept room were added, and a portrait hung. Restart both sanctuaries from the chooser before a human session.

| Area | Result |
|---|---|
| Established opened as it was left on 39 | **Pass** |
| Cold start to the chooser | 391 to 482 ms, three tries |
| Pages & ideas | **Pass.** A page begun from an idea; two Keepers brought in; a third drawn for it and found there |
| Looks | **Pass** for keeping one. Changing between several was not tried |
| Keyboard | **Pass** for a Keeper's name and, in a dialog, a page's heading: the field and its button stay in sight. Tapping the old heading selects it |
| Put away 20 s; force-stopped from a page | **Pass.** The page was still open after the first; everything was there after the second |
| Sitting with Nyx | **Pass.** 84 to 87 frames a second over 90 s, memory level |
| Button's tale, begun to end, force-stopped at Part 3 | **Pass.** It went on from Part 3 |
| Tell it again | **Pass.** Other answers; left at the table and taken up there with the same cloth; the first memory is unchanged. **One page without words, fixed after 42** |
| A room kept, then a portrait hung | **Fail, fixed after 42.** The game said the room was already kept, so it could not be kept with the portrait |
| A swipe that ends on the room in Decor | **Fail, fixed after 42.** The nook under the finger stayed lit, a plum box over the window |
| Details in the sketchbook | **Fail, fixed after 42.** The Keeper's name stood far to the right |
| Gold frame around a chosen Keeper | Cut at the left edge; **fixed after 42** |
| Smoothness | Editor taps: worst frame 22 to 56 ms, 95% within 11.3 ms |
| **Memory (PSS, MiB, single samples)** | Home 231, after five rounds of the pages 248 and level; sketchbook 277; **editor 293 to 320, and 345 to 348 with Surprise me open**. Over the 320 set as a limit: friends and treasures were held in memory there too. **After 42 the editor lets go of them; measure again** |
| Warmth | 26.7 °C before, 39.0 °C after about an hour of tests while charging |
| Log | No errors |

**Not done on 42:** the Fresh sanctuary; more than 12 outfits on the rail; several looks; two tales at once; leaving while a picture is saved; the ten-times catalogue; the 15-minute idle.

## December 9, late — the prepared Keeper editor on Moto G (playtest 39)

**Build:** 39 (source `0eb72b2`, SHA-256 `68a44c26…64fabaf`), **installed now**. Permanent certificate, same-key update; main save byte-equal, QA app unchanged. Captures: `.tools/android-playtest/p39` (ignored) and `docs/art-review/atelier-audit/editor-phone-p39.png`.

**Automated taps and screenshots by Claude, not human usability or enjoyment acceptance. The art is still Pilot v1; painted art has not been on this phone.**

| Area | Result |
|---|---|
| Picture choices | **Pass.** Hair, Face (Eyes, Mouth, Nose, Markings opened), Outfit, Extras and Backdrop show this Keeper wearing each piece. Brows and Ears were not opened |
| **Time to fill** | **Pass.** First opening after a restart: two pictures in the first capture, every visible one in the second, begun about 0.4 s after the tap returned |
| Scrolling from a picture | **Pass.** The page scrolls and nothing is chosen |
| Choosing | **Pass.** The page keeps its place; preview and tick change; Undo restores |
| Preview | **Pass.** Close up on Face, the whole portrait after a tap |
| Surprise me (two tries) | **Pass.** Every picture follows the new Keeper |
| **Interruption** | **Pass.** After a force-stop the sketch is offered back; Discard restores the saved Keeper |
| Smoothness | Worst frame 34 ms opening the Hair, Face and Extras tabs and after scrolling; 95% within 11.3 ms |
| **Memory (PSS, single samples)** | Home 217–220 MiB; Sketchbook 264; editor 268–283, level over two rounds of the tabs; Home again 258. About 14 MiB is the editor, 44 the first portrait. Above the earlier 235–265 MiB, so measure again with painted art |
| Ten times the pieces (Large catalogue rehearsal) | **Pass.** Visible pictures within 0.4 s; worst frame 78 ms on a hair choice; up to 318 MiB |
| Log | No errors |

Established is as it was: every edit was discarded. Not checked: the "an Ember Truffle" wording; face shapes, proportions, shading and makeup, which appear only with painted art. `android_playtest.py burst X Y` (tap, then timed captures) is new and measures the fill.

## December 9, evening — S26 adjustments, Button's whole tale, saved pictures on Moto G (playtest 33, 36–38)

**Builds:** 33 was already installed; 36 (source `07d0091`), 37 (`49ec3f3`) and **38 (`517932f`, SHA-256 `b225aecc…4f2c3`), installed now**. Permanent certificate, same-key updates; the tool reported the main save byte-equal and the QA app unchanged every time. Captures are in `.tools/android-playtest/p33`, `p36`–`p38` (ignored); three table captures are in `docs/art-review/button-table-phone-*.png`.

**Automated taps and screenshots by Claude, not human usability or enjoyment acceptance.**

| Area | Result |
|---|---|
| **Old tale record across an update** | **Pass.** The retired record opened at Part 4 on 33. Left mid-conversation, it continued on 36 and finished with its midnight-blue table. It says "the treat", because that record never named one |
| **Button's approved tale, Act I to the end** (36) | **Pass.** Tea was chosen, an Ember Truffle given: one spent, and the memory names the truffle. A force-stop before "That's it" kept the moss, mismatched and wildflower table exactly. Rewards, memory and "You asked Button about the little cupboard" all show |
| Camera cutout | **Pass.** The phone reports a cutout of about 77 pixels (the previews had assumed 64). Pages and dialogs start below it |
| Keyboard with the new safe area | **Pass.** Notes, the lowest field, sits whole above the keyboard, and the page settles back after Back |
| **Save as a picture** | **Fail on 36, fixed in `49ec3f3`.** The file was correct, but in Downloads and missing from Android's media index, so a gallery would not show it. On 37 it is listed as an image. Nothing was asked of the player. Pictures is always refused through Godot on Android 11 and later, so the game goes straight to Downloads |
| **Hearts over content friends** | **Fail on 36, fixed in `49ec3f3`.** Android showed a red emoji; the heart is now drawn in the game's pink |
| Outline after a scroll | **Fixed in `49ec3f3`.** A button a swipe began on stayed outlined in gold, as if chosen |
| **Swiping on a picture** | **Fail on 37, fixed in `517932f`.** Exploration paintings, framed portraits, find pictures and colour bars swallowed the swipe. On 38 the Meadow painting scrolls the page, and a tap on a find still opens it |
| Hint in a tale begun before the treat question | **Fixed in `517932f`.** It said "Make the  in Craft"; now "Make the treat in Craft" |
| **Hex's tale and practice cauldron** (37) | **Pass.** Foraged, merged, stored, brewed and given with taps; the cauldron changes colour, stirring and steam |
| **Velvet's tale and guest** (37) | **Pass.** The changed Keeper is offered, brought, and framed in the ending |
| Memory (process, single samples) | 219–258 MiB from the board to Home to a finished tale: within the earlier 235–265 MiB, with the larger paintings |
| Log | No script errors |

**Not done on the phone:** opening a saved picture in a gallery app (that would have shown personal pictures); Button's afterwords (every third tap at Home); the larger Keeper layers (no painted Keepers are in the game); frame times with the larger paintings. The test saved two pictures of "Wren" in the phone's Downloads; they may be deleted. **Restart Fresh and Established from the chooser before a human session.**

## December 9 — Keeper gallery and the new Wanderings art on Moto G (playtest 28–31)

**Builds:** playtest 28 (source `b47c302`, SHA-256 `58ee0e0c…bf3d6d1c`), 29 (`cb41492`, `4937e2e1…8397b5bf`), 30 (see below) and 31 (`e3d4d72`, `104093a9…2ced5b85`, 74,555,171 bytes). Each has the permanent certificate and installed as a same-key update; the tool reported the main save byte-equal and the QA app unchanged every time. Captures are in `.tools/android-playtest/p28`–`p31` (ignored).

**Automated taps and screenshots by Claude, not human usability or enjoyment acceptance. The new paintings are integrated, not approved.**

| Area | Result |
|---|---|
| Old Keeper draft without identity (Fresh, from playtest 27) | **Pass.** "Wren" recovers and saves; the record gains no identity until one is typed |
| Identity fields | **Pass, after a fix.** On 28 the captions sat beside the fields and cut the placeholder; 29 stacks them. A title ("Lantern bearers") and pronouns ("any") typed with the on-screen keyboard are saved, shown under the name on the card, and kept by Duplicate |
| **Interruption** | **Pass.** After a force-stop, both Keepers keep their titles and pronouns |
| Gallery and viewer | **Pass, after a fix.** "View the gallery · 2 Keepers" and View open the full-screen viewer. On 28 it sat high with "n of N" off-centre; 29 centres the content. Next and Previous wrap; Edit this Keeper opens the editor |
| **Scrolling from a thumbnail** | **Fail on 29, fixed in `1ff6cf3`.** A swipe that began on a portrait opened the viewer. On 31 the same swipe scrolls the sketchbook and opens nothing; a plain tap still opens the viewer |
| **Mosswild, Moonwater, Starfall** (31, established profile) | **Pass.** The list thumbnails and the scenes show the new paintings, uncropped and untinted; every glimmer sits on its feature (door, pool, moon glade, sea-glass shore; frog lanterns, loom, hollow; comet tail, watch-stone, lilies) and the visitors stand on ground |
| Find icon ("Two reflections") | **Pass.** The new pond icon reads cleanly over the dimmed scene, with no edge halo |
| Log | No errors in the app's logcat (29: 86 lines; 31: last launch) |
| Memory | PSS 241,293 KiB (28), 227,793 KiB (29), 235,835 KiB (31, after visiting all three places); single samples |

**Playtest 30 is invalid; do not install it.** The build stages Git-tracked files only. 30 was built with the new `content/wanderings.json` edited in the working tree but the new image files not yet added to Git. Choosing a sanctuary showed a blank screen, and the log read "Invalid Wanderings content: Missing point icon…": the game refused the content rather than misusing it. The main app was untouched. 31 is the same work committed.

**Playtest 32** (source `cbf5012`, SHA-256 `d77ca3b6…2fe25fb`), the keyboard fix, same install checks:

| Area | Result |
|---|---|
| **Keyboard and the Title field** (Fresh, editing Wren, Name tab) | **Pass.** Tapping Title near the bottom raises the page: the field sits just above the keyboard, with its text and caret visible |
| Keyboard closed (Back) | **Pass.** The keyboard hides, the added room goes, and the page settles without a jump |
| **Notes, the lowest field** | **Pass.** Tapping it raises the whole box above the keyboard; "Keeps a lantern lit" typed with the keyboard shows as it is typed. Then discarded with Cancel → Discard these edits |
| Log and memory | No errors; PSS 239,875 KiB |

**Not done on the phone:** the identity fields with a long title; text fields in dialogs (outfit rename), which use the same code and are not checked; the other seven new find icons (checked in a headless composite on dark and mid-tone ground).

## December 9 — Expressive Familiar Tales on Moto G (playtest 25–27)

**Builds:** playtest 25 (source `f0a319c`, SHA-256 `6ce7dac0…46dfc648`), 26 (`5f7ac8f`, `31b3de25…cdd20e79`) and 27 (`33c8169`, `450baec9…3ab2637`). Each has the permanent certificate and installed as a same-key update. The tool reported the main save byte-equal and the QA app unchanged every time. Captures are in `.tools/android-playtest/p25`–`p27` (ignored).

**Automated taps and screenshots by Claude, not human usability or enjoyment acceptance. The text and the table art are provisional placeholders.**

| Area | Result |
|---|---|
| Playtest 24 record on the new build (established profile) | **Pass.** Button's tale, begun under the old three-part version, continues as "Part 4 of 5 · Put something on the table" |
| Button alone is enough (Fresh profile) | **Pass.** After calling Button with the first biscuit, Home reads "Moon Journal · 1 ready, 1 tale". Tapping Button offers the tale with the new opening; no second friend needed |
| Beginning | On 25 the begin screen's hint said "carry on here" with no button. **Fixed** in 5f7ac8f ("Carry on" when the first part happens with the familiar), tested headless; not re-walked on the phone |
| Conversation and question | **Pass.** Beats with "Carry on"; the question shows three answers that wrap at 720 px; "tea" gives Button's reply in pink, then the next lines |
| **Interruption mid-conversation** | **Pass.** Force-stop after answering, relaunch, the Fresh profile: "Talk to Button" resumes after the answer, without asking again |
| Tale rehearsal (playtest chooser, 26+) | **Pass.** Opens a copy of the established sanctuary with Button's tale at the table; the journal card draws the default table |
| **Arrangement** | **Pass.** Three categories of three options and four cloth colours fit at 720 px with ✓ marks. Lace adds the lace layer, with Button's reaction. Midnight tints the cloth (the colour reaction). Mismatched cups and wildflowers each redraw the picture, with a reaction |
| **Restoration** | **Pass.** After a force-stop and an update from 26 to 27: lace, midnight, mismatched cups and wildflowers are restored, in the journal card and the dialog |
| Conditional stage line | **Pass.** "That's it" gives "Button touches the lace edge once…" (only with lace) |
| Give and seat | **Pass.** A biscuit brewed from the board and given; "Carry on talking" to the seat question; "By the moon window" |
| **Ending** | **Pass.** It names the lace-edged cloth, mismatched tea things, a jar of wildflowers and the moon window. Cameos: Hex, Velvet (naming the lace), Cinder, Wisp. Then the "tea" line, the closing line, the final table picture, and the light and story rewards |
| **Remember it** | **Pass.** The kept table picture, the memory line, the "tea" remember line, then the ending as told |
| **Afterwords** | **Pass, with one fix.** Taps 1–2 at Home give ordinary lines; tap 3 gives a table afterword. It read "move the a jar of wildflowers", **fixed** in the content, and a new check reads every option in every line with everyone home |
| Log | No errors in the app's logcat (88 lines, last launch) |
| Memory | PSS 267,018 KiB after the session (single sample) |

**Placeholder art note:** on the midnight cloth, the moon-glazed pot is nearly the same colour as the cloth. Final art should keep the tea set readable on every cloth colour.

**Not done on the phone:**
- the gather part, which the rehearsal skips; Fresh would need two Decor purchases;
- the Hex and Velvet tales, which are unchanged;
- every answer and seat. All are covered headless (tale_expression_test 128 checks).

## December 9 — Familiar Tales and makeup on Moto G (playtest 24)

**Build:** playtest 24 (source `0667041`, SHA-256 `dcb9be9a…d9bcaac`, permanent certificate), installed over 23 as a same-key update. The tool reported the main save byte-equal and the QA app unchanged. Captures are in `.tools/android-playtest/p24/` (ignored). **Automated taps and screenshots, not human usability or enjoyment acceptance.**

| Area | Result |
|---|---|
| **Makeup on the GPU** (Art swap rehearsal → Makeup, synthetic stand-ins) | **Pass.** None matches the legacy face. Full shows cyan lids, pink cheeks, black liner, yellow lashes and red lips. Light is visibly fainter. Round eyes with fangs: shadow, blush and lashes only, no liner, no lipstick. Matches the headless review raster (`makeup=1.0`) |
| Established save (v4 → v5) | **Pass.** Opened from the continued established profile; Home reads "Moon Journal · 5 ready, 3 tales"; the ideas card leads with Button's tale |
| Tale cards in the journal | **Pass.** A Place at the Table and An Unfinished Spell (and Velvet's below) show with their portraits, a one-line hook and "Hear … out"; the text fits at 720 px |
| Offer → begin | **Pass.** The offer reads in Button's voice with "Help Button" and "Not now"; beginning shows "First: Make a place to sit together" and where to go |
| **Interruption** | **Pass.** After a stop and relaunch, the card shows "Part 1 of 3" with all four ideas ticked (the established room already has them) and "Tell Button" |
| Advance | **Pass.** Button's reaction lines, then "Next: Put something on the table", with "Go to Craft" on the card |
| Log | No errors in the app's logcat (87 lines, last launch) |
| Memory | PSS 252,457 KiB after the session (single sample; playtest 19 measured 216–221 MiB on a smaller walk) |

**Not done on the phone:** brewing and giving the treat, finishing a tale, the reward moment, Hex's choice, Velvet's Keeper change, outfit renaming with the on-screen keyboard. All are covered headless (tales_test 114 checks, wardrobe_test 99, journey bot).

## December 9 — Creative Atelier refinement on Moto G (playtest 22 and 23)

**Builds.**
- Playtest 22 (source `37f5961`) for the creator walkthrough.
- Playtest 23 (source `64eb52e`, SHA-256 `c07e73f3…cdde1fe`, permanent certificate), installed over 22 as a same-key update.

The tool's guard reported the main save byte-equal and the QA app unchanged after every action. Captures are in `.tools/android-playtest/p22/` and `p23/` (ignored). **Automated taps and screenshots, not human usability or enjoyment acceptance.**

| Area | Result |
|---|---|
| First session (fresh) | Intro, then "Who keeps this island?" (4 looks and "Decide later"), Celestial, then Home with the portrait hung |
| Keeper creator | Every tab; colour and dye changes; Undo; the name updates the title live; Back with unsaved edits gives the save/discard/keep prompt. Findings and fixes: KEEPER_CREATOR_AUDIT.md (the outfit rail was broken, now fixed) |
| Wardrobe | Saved an outfit to the rail; previewed a locked look on the player's Keeper; Back closed it with the draft unchanged |
| Interruption | Home for 20 s, then relaunch: the draft, name and keyboard state kept, same process |
| Process death | Force-stop mid-edit, then relaunch: "A Keeper sketch was left open". Resume restored the name and colours; Save updated the sanctuary portrait |
| Playtest 23 fixes | The centred leave dialog with new wording, and "recolour", seen on the device |
| **Dye masks on the GPU** | Rehearsal samples, pure red and blue. Masked middle band at the crown: R/B 120–125 / 121–125 against ends of about 246, an exact 0.50 weight. Numbers, not sRGB (sRGB would give about 193/53). No mask: a red/blue split. Solid: all red |
| Large catalogue ×10 | Opened on its own fresh copy of the established sanctuary. Tap timings in LARGE_CATALOG_READINESS.md: worst frame 22–56 ms, against 11–34 ms at ×1; p95 11.2 ms |
| Offline | By construction: VIBRATE is the only permission, verified at install. No network path to test |
| Long session | Established Home, 15 min, 15 samples, one process. PSS 252,782 at first, 249,111–256,806, 251,073 at last (KiB): flat. 80.3–87.9 fps; p95 interval at most 22.4 ms; worst 67.2 ms |
| Logs | 0 `SCRIPT ERROR` / `ERROR:` lines afterwards |

**Not covered on the phone this cycle:**
- a human session;
- lock-screen or call interruption, and audio focus;
- rapid multitouch;
- the B3f art (not integrable: KEEPER_ART_INTEGRATION.md §8).

## December 8 — Living World cycle on Moto G (playtest 20)

**Build.** Playtest 20 (`org.moonburrow.sanctuary.playtest`, 0.3.0 code 20) from source `8c62274`, SHA-256 `e719a0c5…dd54`, permanent certificate. Installed over playtest 19 as a same-key update. The tool reported the main save byte-equal and the QA app unchanged. The established playtest save from 19 survived the update.

**Verified with real taps** (captures in `.tools/android-playtest/p20/`, ignored):

| Feature | Result |
|---|---|
| Welcome home | Button's all-friends line appears inside the room, about 0.6 s after Home opens. |
| Ambient line | Wisp spoke unprompted after resume, inside the room. |
| Longer dreams | Own section at the end of the journal; ideas readable at phone width. |
| Reward moment | Finishing A Cosy Corner: content centred. The title was still stranded at the top; fixed after this build (title now in the centred group). |
| Decor tally | Showed 18 kept, 7 out, 11 put away, then updated to 8 out and 10 put away after placing. |
| Nook admirers and delight | "♥ A favourite of Velvet." Placing it: "Velvet is delighted." A double space and the "X and Y and Z" lists were fixed after this build. |
| Compare the lights | Moonlit, then Deep night, with who loves each. "Use this light" saved; Home re-lit; deep night survived restart. |
| Ideas tap-through | "5 glimmers are waiting at Moon Altar Ruins" opened the ruins; the secret's clue shows. |
| Find moment | Candle stubs: centred, colour swatch shown. |
| Treat share and story | Gathered and merged on the board, stored, brewed, shared with Button. The story dialog showed the note. After a full restart the note is on Button's Grimoire page. (Repeat sharing gives no second note: domain-tested, not repeated on the phone, as it needs another brew.) |
| Follow and unfollow | Velvet Reverie: "✓ Following", then "No longer following". Collection identity lines show. **Defect found:** "Next" suggested the farthest colour. Fixed in 16318c5. |
| Locked-look preview on an existing Keeper | Created and saved a Keeper, then previewed Moth salon (locked). The preview shows how to earn it and offers Follow. Back left the Keeper unchanged (Undo still disabled, scroll position kept). |
| Fresh start | Intro, then "Who keeps this island?", Celestial, then Home with the portrait hung, a small wish and no welcome (no friends yet), as designed. |
| Established transition | Migrated complete v1 save: 8/8 friends, journal 4 ready. |

**Not verified on the phone this cycle:** the full five-page story dialog and its ending (headless-tested; it needs all 35 finds by hand), secret discovery by light (headless-tested), and playtest 21's fixes (built after this run).

**Performance (playtest 20, established save, motion on).** These are measurements, not a leak certification.

| Measure | Result |
|---|---|
| Cold start to first frame (`am start -W`, three runs) | 382, 386, 355 ms (chooser frame; the game itself loads after the choice) |
| Established Home after cold start | PSS 232,374 KiB |
| Five full tab cycles (Wander, Craft, Grimoire, Decor, Home), PSS after each | 263,517 / 260,726 / 263,084 / 261,200 / 261,376 KiB: rises on the first cycle as each page's art loads, then flat |
| Background 10 s, then resume | State intact (light, curtain, journal count); PSS 264,640 KiB; same process |
| Idle at Home, 120 s, 9 samples | 82.6–85.8 fps presented; p95 interval at most 22.4 ms; worst 56.0 ms; PSS 260,403–264,583 KiB |
| Logcat after the session | 0 `SCRIPT ERROR` / `ERROR:` lines |

No caching change was made: nothing measured called for one. Editor, large-Sketchbook and outfit-switching timings were not re-measured this cycle; the QA24 Sketchbook run remains the latest for those.

## December 8 — creative sanctuary M1–M6 on Moto G (QA23/QA24)

**Builds.** Both are 0.3.0 isolated permanent-key QA builds, installed over wireless ADB. Throughout, the main debug package keeps its complete 0.1.13 v1 save.
- QA23 (SHA-256 307a1d620cafac6e2ff3d250bbca5797a2d33c2f9a22dc32426dba0bf20bb9b9, source ab7d0c0 plus the oracle change) installed over QA22 with exact QA save hashes.
- QA24 (SHA-256 480a2ba4cab961ebf03535f388e929cd309e702f74fa8e3cc88759c8886bd6f6, source with the device fixes below) installed over QA23 with exact QA save hashes.
- The QA oracle now also reports `wander`, `journal` and `atmosphere`.

**Real v3→v4 migration.** The first device commit (run 1, a Wanderings find) migrated the real v3 save to schema v4. `.v3-original` equals the pre-update v3 bytes, ae85243d…f8496. The v1 backup (3b814e…2d34) and v2 backup (793aa3…9bc5) are unchanged.

**Driver.** `tools/android_sanctuary_qa.py` uses real taps, Back and Home only, from the existing QA save (one friend, synthetic Keepers).
- Final run 5 on QA24 passed 20/20.
- Run 1 on QA23 also finished "A Keeper of Your Own" on device: the reward dialog and saved `journal.done`.
- A separate tap confirmed Gather from Dreamcap Tea opens the board.

What run 5 covered:
- the Wander map, the meadow, a new find saved as schema v4;
- Journal, then Collections, and Back to the Journal and then Home;
- trying each empty nook until one suits an owned treasure (the mirror on the curtain hook), placing it, and Undo;
- choosing candlelight, then restoring the original light;
- wearing the Celestial look in the Looks tab, then leaving without saving, with the Keeper unchanged;
- the board from the map: Forage, select and its partner, Pair up, Tidy;
- Craft;
- a force-stop and relaunch restoring the exact state;
- the app stopped at the end.

Final semantic SHA-256 fe48390d…c1d9. Sampled PSS: 245 MiB home → 224 wander → 258 sanctuary → 274 atelier → 244 board → 253 restored, over 406 s. These are sparse samples, not GPU, thermal or leak certification.

**Device findings, fixed in QA24 and verified by run 5 screenshots:**
1. The Journal was wider than the screen. The "Collections · looks, colours, treasures and lights" button (545 px; button text doesn't wrap) pushed the page, the settings button and the Decor tab past the right edge. The label is shortened, and the new `tests/page_width_test.gd` checks 23 pages and dialogs at 540 px. It reproduced the bug before the fix.
2. The atmosphere glow covered the whole room box and spilled onto the margins beside the painting. It is now laid out in painting units; sanctuary_test checks this.
3. The selected tile looked identical to its gold-edged merge partners. It now has a lighter fill and an ivory edge.
4. Craft showed routes and Gather for Button's biscuit after Button was home. Routes now appear only for offerings that still call someone. They read "Merge two Sporecaps…", and the wrapped line no longer loses its indent.

**Reviewed, not changed:** find and project-reward dialogs leave much empty space below short text. Acceptable, but candidates for polish.

**Limits:**
- Instrumented QA package, not the shipping one.
- The first-session Keeper choice needs a fresh save, which would mean clearing app data, so it is covered headless only.
- No human enjoyment or art acceptance.

Raw evidence (ignored): .tools/android-release-qa/sanctuary-v1-run1…run5, sanctuary-v1-run5-gather, qa23-update and qa24-update.

## December 8 — saved Keeper Sketchbook on Moto G (QA21/QA22)

0.3.0 isolated permanent-key QA package over wireless ADB; main debug package remains the complete 0.1.13 v1 save, byte-equal throughout. QA21 (SHA-256 a61b8f4ed84882d350cc42ffc311c4612469e510c2d36fdfcf50dfe253b72e9a) installed over QA20 with exact save-hash retention. Device run 1 tapped a first Keeper into existence and committed the real v2 save (byte SHA-256 793aa37d113b3e1a31831a7922ca6c4ef01e7a3b08695c1173453142c3a19bc5) to schema v3; `.v2-original` reports exactly those bytes and animal designs/guest links were unchanged. Runs 1–3 stopped on driver bugs, which were fixed; no app defect was found.

QA22 (SHA-256 7e471b44d15552755eebea5bcc4eb78c543dc26615adcd800ed883615ef13efe) installed over QA21: exact QA raw/semantic hashes, v1 backup 3b814e…2d34 and v2 backup 793aa3…9bc5 unchanged, main byte-equal. Run 4 (`android_keeper_sketchbook_qa.py`, real taps/text/Back/Home, synthetic names) passed 27/27 from the existing v3 save: create/name/colors/independent eyes, schema v3 with unchanged source backup and animal data, draft cleared on save, locked keepsake previews but cannot be saved, second independent Keeper, Cancel, dirty Back save/discard prompt, process death with separate draft survival then recover and discard, duplicate, delete confirmation, framed portrait in the room granting nothing, whole-state restore after force-stop, both Moonburrow processes stopped. Final semantic SHA-256 ae85243da92f6a290dfa72063109a6c7d638f72509a9d7cd50736972ba9f8496. Sampled PSS 227.5 MiB before → 251.5 editor → 243.9 room portrait → 236.2 restored over 428 s (sparse samples, not GPU/thermal/leak certification). Limits: instrumented QA, not the shipping package; the keepsake was earned via host tests, not on device; no human art or enjoyment acceptance. Raw evidence .tools/android-release-qa/keeper-sketchbook-v1-run4/ and qa22-update/ (ignored).

## December 8 — primary Keeper portrait art pilot on Moto G

0.2.1 isolated permanent-key QA19/QA20, production input bytes verified against 50bd2d7 (art source/compositor51d2d08 plus serialized-import workaround). Main remains complete0.1.13/schema1, byte-identical4ec175b5931cc4342bbb684ed9164de0cfc1217b1481a5f397243dbf87ed0c76. QA retains the two synthetic schema2 animal designs, linked custom guest and mirror. This is a portrait art study, **not a playable saved Keeper editor or human art acceptance**.

Guarded real taps opened the QA-only viewer, cycled all six coordinated looks, captured a simultaneous pair with independently different hair/iris colors, repeated12 paired look transitions, returned Home and exercised Home/force-stop/cold launch. Codex inspected all six actual phone images and the color pair: layers/backgrounds/hair/eyes/clothing/fantasy elements are visible, with distinct colors and fixed ink/whites. The committed whole-game semantic SHA remained793aa37d113b3e1a31831a7922ca6c4ef01e7a3b08695c1173453142c3a19bc5; original-v1 backup3b814e362aa712a0d0a8fa12153038436b00d9eae5a226e55822f6827a032d34 and main bytes were unchanged. App-PID oracle log checks found no script/fatal markers. Both apps were stopped at checkpoint.

The112.844s instrumented run kept one process until deliberate lifecycle testing. Five sampled PSS values were184783KiB before viewing,249936 paired,252208 after six repeated transitions,255272 after twelve,221816 returned Home; corresponding RSS287288/355392/357664/360728/327272KiB. Peak sampled PSS≈249.3MiB, returned-Home≈216.6MiB. This fixture has one custom guest, not the full main eight-familiar room. These are sparse samples with diagnostic overhead, not GPU memory, frame/input latency, thermal or leak certification. No shipping-performance claim or human enjoyment/quality approval follows.

Same-permanent-key QA18→19 and19→20 installs passed exact raw/semantic save-hash retention. QA20 reopened the portrait preview afterward with unchanged state/immutable backup, then both apps were verified stopped. Raw evidence remains .tools/android-release-qa/keeper-pilot-v1/. Selected visually inspected app-only images with no textual/EXIF metadata are published in docs/art-review; source/artifact/sampling identities are in keeper-native-pilot-v1.json. tools/android_keeper_pilot_qa.py repeats the bounded real-input study without direct gameplay calls, resets, grants or fixed endpoints.

Synthetic source fixtures native_partial_v1.json/native_animal_atelier_v2.json now reproduce device bytes3b814e…/9b8a46… and full v2 semantic793aa3…. They were reconstructed from read-only reported fields/known synthetic NEW flag and verified against both whole-save hashes; no run-as access to non-debuggable QA occurred. Their provenance metadata and19 host assertions preserve this distinction. They support the next explicit migration; no schema3, saved Keeper or portrait acquisition/display workflow is implemented yet.

## December 8 — reusable animal Atelier engineering checkpoint

Source e80cf46, 0.2.1 QA18, permanent-key non-debuggable isolated package, Moto G 5G (2022)/Android13/720×1600/Mali-G57 MC2 over discovered wireless ADB. The main debug package remains 0.1.13 with its complete original save byte-identical (SHA-256 4ec175b5931cc4342bbb684ed9164de0cfc1217b1481a5f397243dbf87ed0c76). No reset, clear or uninstall occurred.

Real guarded ADB taps entered a synthetic name, changed lop/split coat/colors/head accessory, and dismissed the keyboard with Back while retaining the editor. QA17 exposed unstable replacement control names; source 0.2.1 fixed them. QA17→QA18 preserved the committed v1 file and separate unfinished draft. Native QA18 then resumed that draft, previewed a locked pendant (Save disabled), removed it, saved the recovered character, duplicated it, changed the duplicate to upright without changing the original, and explicitly linked the original to Button's room spot. Authored Button ownership, original resources/rewards and mirror placement were retained.

Eleven checkpoint assertions passed using read-only committed-file hashes/summary and actual inputs, not direct gameplay method calls. The first natural v2 commit has unchanged full legacy semantic projection and an exact .v1-original hash, both 3b814e362aa712a0d0a8fa12153038436b00d9eae5a226e55822f6827a032d34. All committed v2 state survived Home → force-stop → cold launch: semantic SHA-256 793aa37d113b3e1a31831a7922ca6c4ef01e7a3b08695c1173453142c3a19bc5. The immutable v1 backup survived subsequent edits/restart. Both app processes were verified stopped at the end. Codex inspected actual phone screenshots of the editor/library/room; this is not human creative-quality approval.

Raw evidence stays ignored at .tools/android-release-qa/atelier-v2/ (safe-checkpoint checks/console, numbered input record, QA18 screenshots and committed-state oracles). tools/android_atelier_qa.py provides reusable dynamic selectors, bounded scrolling, synthetic text entry, captures and lifecycle controls without fixed endpoints or direct state writes. A failed earlier automatic selector run is retained; do not claim it completed the full cycle.

The new humanoid-primary amendment changes the next priority. This is a safe reusable engineering checkpoint, **not completed animal-slice or humanoid acceptance**. Native earned-part acquisition/reuse, delete/cancel/Undo breadth, resident behavior/motion/audio and matched memory/frame sampling remain unverified for this build. No main-package v2 migration was performed; its v1 state is intentionally preserved for the eventual portrait update. These remaining cases follow the amended roadmap rather than delaying its primary portrait pilot.

Before automated device/build commands, claim the exclusive session described in [AGENT_HANDOFF.md](AGENT_HANDOFF.md). Examples use the codex owner; substitute claude/manual for your actual owner. Never overlap agents.

December 8, 2026; original alpha 0.1.12/code 13. Tag baseline/original-alpha-0.1.12 protects source/tooling/evidence; known-good physical-debug and inspected signed artifacts are identified in original_alpha_baseline.json. This cycle is closed and the own app is stopped with progress retained. No expanded Atelier/room/resident feature has been tested or implemented.

Current installed main is now 0.1.13/code14 and isolated QA is 0.1.13/code15. The closed original-cycle evidence below remains scoped to its recorded versions; the new unlock-guidance follow-up is separate. Both apps are stopped with their prior progress retained.

## Device and transport

| Property | Observed value |
|---|---|
| Device | Motorola Moto G 5G (2022), device austin/hardware mt6833 |
| OS | Android 13/API 33, security patch 2025-02-01 |
| ABI | arm64-v8a,armeabi-v7a,armeabi |
| Renderer | Godot Compatibility, ARM Mali-G57 MC2/OpenGL ES 3.2 |
| Display |720×1600, 280 dpi, nominal 90 Hz (11111111 ns period) |
| Physical memory |3748440 KiB; available 1267864 KiB at recorded inspection |
| Data storage |52074464 KiB total;31211880 KiB available at inspection |
| Transport | Authorized paired wireless ADB; USB cable currently charge-only |

Free-memory/storage values fluctuate. mDNS/explicit serial discovers the current connect endpoint; pair/connect ports differ and are not hardcoded or committed. Godot editor shutdown_adb_on_exit=false preserves the ADB server across builds. No device-wide wake/brightness/radio setting was modified by this cycle. No factory reset/root/bootloader/unrelated-app/personal-file/account operation was performed.

## Executed physical cases

| Case | Actual result and scope |
|---|---|
| Install/start | Fresh ARM0.1.10 install then install-r 0.1.11/code 12 and 0.1.12/code 13 succeed; actual Mali renderer starts |
| Intro/guide | Captured/inspected story and field guide with pinned actions at 720×1600; not a human comfort verdict |
| First loop | Real taps forage two leaves, merge/store Moonleaf, brew Clover Biscuit and discover Button;25 Dust/two milestone IDs/tutorial 6 saved |
| Full roster | Prepared Dreamcap Tea brings Morel, then actual gathering/merging/storage/brew/altar reaches Hex/Wisp/Selene/Cinder/Velvet/Nyx; all 8 recipes/5 milestones |
| Full board |30 slots filled; extra forage rejected without mutation; harvest gives 1 Dust/refill succeeds; complete state survives stop/relaunch |
| Decor | All 18 bought and placed through observed buttons; exact prices/ownership/slot replacement verified; mirror/Star Lantern removal/re-placement preserve ownership |
| Profiles | All eight found pages opened/captured/visually inspected; only each requested NEW acknowledgement changes; Android Back returns to journal. Unknown Morel flat silhouette observed before discovery |
| Update retention | Full semantic main-save equality before/after both compatible debug upgrades;0.1.11→0.1.12 already contains eight familiars |
| Audio settings | Legacy music 0.2/SFX 0.55/haptics/motion retained; missing ambience silent without load rewrite; native ambience 0.35 changes only that field. Listening/haptic feel unverified |
| Back fix |0.1.10 first Back terminated app.0.1.11 disables engine go-back auto-quit; six actual routing events retain PID/save across profiles/Home/exit prompt |
| Scroll fix |0.1.11 card/button swipes can stall.0.1.12 PASS propagation +12 logical-pixel slop gives real card/button scroll without save mutation; ordinary subsequent taps work |
| Full-state lifecycle |8 familiars/18 decor/7 slots/16 Dust retain exact full JSON across force-stop/absent PID/fresh launch and Home/resume. Only explicit motion toggle changed for the animated test |
| Final closure | All NEW markers acknowledged, app-only final save preserved, own app stopped, absence/save retention rechecked |
| Logs/hierarchy | Godot View/Surface hierarchy lacks native Control labels. Used screenshots and save assertions; final app-PID log has no GDScript/fatal errors, with nonfatal OEM diagnostics separately recognized |
| Offline boundary | No INTERNET permission/runtime services; Wi-Fi retained for ADB. Explicit radio-off test not performed |

The full roster continuation was not a fresh-run human timing measurement. No resource grants, direct main-save writes, uninstall or data clear were used. Candidate source/economy remains unchanged by the later design documents.

Two tool-coordinate misses stopped safely on unchanged state: Star Lantern re-placement after a card shrank, and Terrarium purchase before swipe inertia settled. Fresh observed coordinates succeeded. The first lifecycle verifier treated pidof's expected exit 1 as failure; the helper was corrected and the saved stopped-process checkpoint verified before continuing. These are distinct from game defects. Apparent leading-letter omissions in repeated visual previews were disproved by identical actual glyph pixel patches; no font correction was made.

## December 8 follow-up: repeated passive input and lifecycle

On unchanged 0.1.12, completed two runs of 74 serialized ADB taps (50 navigation, 24 Button interactions each), plus three Home/resume and force-stop/restart cycles per run. Every input phase retained the same process and complete semantic save; each Home/resume retained its process, each stop verified absence, and every restart retained progress. The second run captured four app-PID logs before planned stops/after restart; no script/fatal markers were found. Final post-modal app log also has no such markers; nonfatal OEM messages are not called clean application diagnostics.

Second-run tap-start intervals were 0.203–0.547 s, with phase medians 0.289–0.359 s. Restart Activity TotalTime values were 778/806/806 ms, not interactive-ready measurements. Another 12 guarded taps at the underlying Morel read-button and Settings header positions left Button's profile open; one Back returned to Grimoire. The modal footer was avoided because it legitimately closes the profile.

Agent inspected all nine first-run endpoints, three representative logged-run endpoints and modal before/after/Back captures. Sampled settled compositions show no visible familiar drift; this is not human aesthetic/readability approval. Final own-app stop verified absent PID and byte-identical original save. No grants, main-save injection, restoration/clear/uninstall or unrelated device operations occurred.

Reusable probe: `python tools/android_passive_input_probe.py tests/fixtures/android_passive_0_1_12_720x1600.json --cycles 2 --lifecycle-cycles 3`. Launch and visually confirm the ready game and passive targets first; the supplied coordinate profile is observed only for this exact version/layout and must be rechecked before reuse. Version/screen mismatch refuses input. `--serial` selects a current transport; no fixed endpoint is stored. `--validate-only` checks a plan without contacting ADB. Raw reports/screens/save/logs default to ignored .tools/android-qa and remain pending visual review by design.

The probe permits only bounded tap plans, uses foreground/keyguard/bounds guards before every tap, checks complete save equality after each phase and stops on unexpected state/process/log errors without restoring or overwriting progress. A caller must choose passive controls, not economic actions. Nine host-only safety tests cover malformed plans, boundaries, wrong build/layout/foreground, changed-save stop, script-error rejection and the retained visual-review gate.

Limits: serialized input does not prove simultaneous multitouch, human response latency, purchase/craft double-submit, lock/external interruptions or sustained interactive thermal quality. A historical phase label leave-during-feedback overstated its timing: the navigation followed a settle, so the committed profile now calls it return-navigation. Existing native effects tests cover callback cancellation; this follow-up does not invent physical interruption evidence.

## Isolated release-engine follow-up

A separate non-debuggable permanent-key QA package now passes native intro/first familiar/mirror purchase-placement and an actual code 13→14 update retaining both committed-save hashes. Main save bytes remain unchanged, and both apps are stopped. Read [ANDROID_RELEASE_QA.md](ANDROID_RELEASE_QA.md) for the staged read-only reporter, reproducible commands, actual artifacts, lifecycle/host failures and limits. This does not establish the shipping-package transition or expanded-feature acceptance.

## Timing and sampled performance

Activity start-W: first COLD 1703 ms, later warm-cache COLD 808 ms,0.1.12 COLD 809 ms/HOT 43 ms. These are Activity timings, not interactive-ready/full-game latency.

| Scenario | Duration / samples | PSS / RSS KiB | Recent frame windows | State/process |
|---|---|---|---|---|
| One familiar/full 30-slot board, reduced motion |600.875 s/21 | PSS 223070–230754; RSS 327752–336920 |82.668–86.513/s, worst sampled interval 55.996 ms | One PID, full save unchanged |
| Eight familiars/18 owned decor/seven placed slots, motion enabled |600.922 s/21 | PSS 223521–233947(first 233947,last 225755); RSS 333344–341568 |84.508–89.279/s, worst 44.810 ms | One PID, full save unchanged |

Full-room fixture also has 14 occupied board cells; music 0.2/ambience 0.35/SFX 0.55/haptics enabled. All 21 windows remained fresh. The collector reads only Moonburrow's surface actual-present timestamps, excluding zero/INT64_MAX pending fences. Windows cover roughly 1.4 s each, sampled every 30 s; this is not a continuous ten-minute frame trace. Queries may perturb frames. No crash/unbounded growth was observed in these scenarios; no general leak, thermal/battery or interaction-stall guarantee follows. Preserve this distinction when comparing future layered characters.

## Reusable pipeline

```powershell
python tools/agent_session.py run --agent codex -- python tools/android_device_qa.py discover
python tools/agent_session.py run --agent codex -- python tools/android_device_qa.py devices
python tools/agent_session.py run --agent codex -- python tools/android_device_qa.py pair IP:PAIR_PORT
# Code is privately prompted; never put it in a command/tracked file.
python tools/agent_session.py run --agent codex -- python tools/android_device_qa.py connect IP:CONNECT_PORT
python tools/agent_session.py run --agent codex -- python tools/android_device_qa.py inspect
python tools/agent_session.py run --agent codex -- python tools/android_device_qa.py install build/moonburrow-debug.apk
python tools/agent_session.py run --agent codex -- python tools/android_device_qa.py launch
python tools/agent_session.py run --agent codex -- python tools/android_device_qa.py capture checkpoint
python tools/agent_session.py run --agent codex -- python tools/android_device_qa.py save
python tools/agent_session.py run --agent codex -- python tools/android_device_qa.py logcat
python tools/agent_session.py run --agent codex -- python tools/android_idle_probe.py --seconds 600 --interval 30 --label scenario
```

Main CLI accepts --serial or MOONBURROW_ADB_SERIAL; collection/idle probes accept --serial and default unique mDNS transport. Model/package/foreground/keyguard/coordinate guards restrict operations to Moonburrow. Install-r snapshots/compares the complete main save and refuses mismatches without restoring/clearing. Captures wait briefly for deferred layout; allow additional inertia settling before observing button positions. Raw app-only screenshots/saves/logs/samples remain ignored under .tools/android-qa. Tracked summaries omit serials/endpoints/codes/private data.

Collection helper prepares actual recipe ingredients and verifies saved brew/altar/decor/profile actions using observed controls. Its 720×1600 Forage profile deliberately refuses other dimensions. A profile screenshot still needs visual identity inspection; marker equality alone is not navigation proof. Stop shell sequences on nonzero child exits. Pair wrapper is implemented; initial successful pairing used direct ADB, not a second wrapper-pair run.

## Remaining physical/human gates

Broader rapid/multitouch, lock/external audio interruption, native launcher/cutout/human readability, real speaker/headphone/haptic quality, explicit radio-off and sustained interactive thermal/battery cases; isolated corrupt-write device recovery; portable key recovery and actual permanent-signature install/update. Current permanent candidate is not installed because its signer differs from debug. Never erase main progress to manufacture update acceptance. Future fresh Atelier profiles/packages must be explicitly isolated.

## Historical host limitation

The earlier x86_64 emulator path did not reach a usable guest: hardware virtualization/hypervisor unavailable, modern/archived software attempts crashed/stalled. No emulator game runtime result is claimed. API 35 x86_64 fixtures/preflight remain available, with historical details in DEVELOPMENT_LOG.md and the baseline tag. This does not block the current physical resource or prove any new expanded feature.

## Alpha 0.1.13: accurate remaining unlock guidance

Before the patch, actual one-familiar QA Morel profile said “Welcome 1 friends” although Button already met the requirement. After the same-key QA 14→15 update, Morel says the way is open; unknown Hex says one more friend is needed. Craft scrolling shows remaining counts 1, 2 and 6 with correct singular/plural. Agent inspected the corresponding phone captures; identity/lore remain hidden and complete QA save hashes are unchanged. This is functional/agent visual evidence, not human quality approval.

Main debug install-r 0.1.12/code13→0.1.13/code14 now correctly detects the existing app even with QA installed, retaining its pre-update snapshot and full semantic save. All eight familiars, eighteen decor, seven placements, sixteen Dust, board/pantry/offerings/settings/milestones/acknowledgements persist. Actual found Button page/Back, Home/resume and force-stop/relaunch retain state; final save bytes match the original checkpoint. Both processes are absent at closure. App-PID logs in the checked processes have no script/fatal markers; no new thermal/performance/radio-off or human play result is claimed.

An initial post-install capture showed the boot splash, not Home. Later found-profile and restarted full-room captures were inspected. Use actual ready content to select controls; am start-W and the capture helper's short layout delay do not prove startup readiness. Current hashes/test scope are in BUILD_VERIFICATION.md; sanitized results are in android_device_results.json. Source/assets/baseline preservation and the no-clear/no-uninstall boundaries remain intact.
