# Development log


## December 22 — Playtest 57; Wisp before Hex

- **Release candidate 1.0.0 (code 100), feature freeze** (Eren, December 22). The four tale notes whose handoffs give a title now begin with it: "A second ring · …", "Something Worth Keeping · …", "Out of Earshot · …", "An Open Gallery · …"; Button, Hex, Velvet and Morel give none. The vector Keeper ships; the painted Atelier stays on its branch; Moonwater's clue keeps Wisp. RELEASE_1.0.0.md holds the build steps, install instructions and limitations. No final build made.
- **Release QA.** The Journal now shows Nyx's tale while pages are missing, with the approved line "Find all five island story pages." (the contract asks it to list what is unmet), instead of counting it among tales for friends to come. Five project endings no longer speak of a friend who may not be home yet: the same words without that friend, or none, until they arrive. A scan of every tale line naming another familiar found all of them already gated on that friend being home. Selene's hung Keeper is drawn at twice the screen's pixels and smoothed to size, so its edges no longer step against the painted stone (Codex, MSG-0125); the saved snapshot, mask and recipe are unchanged. The gift package tool, rehearsed as a draft on Playtest 58, still works; the APK holds no development files (art 62 MB, engine for two CPU kinds 49 MB).
- **Selene's tale**, *A Moon of Many Faces* (approved by Eren, December 22), is `selene_moon_gallery`, the last of the eight. The gallery is a fixed scene: the saved Keeper hangs in the right-hand arch, drawn by the Atelier's own code into an off-screen view and shown through Codex's surface recipe; the rim is drawn only over a portrait, and an empty frame is the painting alone. The walker now brings a Keeper with no name too, so the unnamed lines are checked. Cinder now sleeps on her ending page (`ending_pose`).
- **Nyx's tale**, *When the Stars Remember* (approved by Eren, December 22, with Ears V2 and Lantern V2), is `nyx_stars`: a new `stars` stage. A shape is chosen (and may be changed until its first stars wake), then three groups are woken in order by touch near them or by the button; the finished sky is shown in the evening and the memory. It needs Nyx and all five story pages. NYX-00-H5 at home, NYX-01-FP2 at Starfall; every sky piece byte-identical to Codex's prepared art (b84914c). The tests that play the game learned the new part; the route probe now expects this one tale to wait for story pages.
- **Cinder's tale**, *Something Worth Keeping* (approved by Eren, December 22), is `cinder_keeping`: scene `cinder_resting_nook` (the approved nook, quilt by the hearth or in the shade), an optional Ember Truffle that is spent only when shared, CINDER-01 FP1 as the Sleeping Loaf pose (byte-exact from art b84914c), the note `cinder_kept_quilt`. `tests/cinder_tale_test.gd`: 36 tellings, saved and reopened after every step (1,921 checks).

- Playtest 57 built from d679701 after the full suite passed on it, and installed over 56 on the Moto G (same signer; main save byte-equal; QA app unchanged). It opens. Eren does the phone and sound acceptance; 56 stays the fallback.
- Wisp names Hex only when Hex lives here (Eren, December 22). Otherwise the windowsill says “I asked a very old book once.” … “I don’t think the book understood them either.”, and the diagram visit is “I’ve drawn a diagram. This one has us in it.” Claude's words, approved by Eren. Existing `home`/`not` line conditions; nothing new in saves. wisp_tale_test plays 9 of its 27 tellings with Hex home and checks that the visit switches once Hex arrives.
- Morel stays as built: Eren confirmed the December 19 MB-0002 text as definitive.

## December 21 (evening) — Wisp's tale, Where the Lanterns Go

- Astra's text, approved by Eren, is `wisp_lanterns`: invitation, the windowsill, Moonwater with the first reply, the lantern set left, centre or right (previewed freely, nothing said until chosen), only the chosen passage over its painting, the far bank (text-led; Codex's glint study stays outside the game), home to the windowsill. Journal steps are the part hints; memory, the Grimoire note `wisp_second_ring` and three return visits as written.
- `tests/wisp_tale_test.gd` (in the suite): all 27 tellings, saved and reopened after every step, the right passage and memory each time, the note given once, older saves able to begin it, the approved words and E's registration pinned. 1,497 checks.
- 20 new lines in the content ledger: these ids are now permanent.
- Codex's review (MSG-0097): at the far bank the only lantern is on the water, so Wisp is drawn without one (H5) until it is lifted out. A tall painting that does not grow is now shown large on its page (up to 40% of the height; Morel's garden keeps 46%).
## December 21 (afternoon) — release readiness

- Starfall compared at the tale view's 480 x 533 against the workshop's 378 x 420 (desktop, Moto G density). Registration and feedback hold; reach is 34 logical px only at full width. Codex accepted it (MSG-0083).
- Screen review now photographs the title and its invitation (`intro`). Current captures for Codex's release audit: no new defect (art e5146e3).
- Hex's flat practice cauldron is confined to saves from Playtests 24–45 (edition `an_unfinished_spell`, `unless: discoveries`); Codex agreed.
- The progression audit now checks that a finished life loads back exactly and re-saves unchanged: 1,566,770 checks, 0 failures.
- RELEASE_CHECKLIST.md opens with the December 24 candidate's state.

## December 21, 2026 — Nyx's Starfall, waking in three parts (prototype)

Eren's Review 03 choice, as recorded by Codex (art `be0421e`): the Starfall is Nyx's sky, waking in three groups, each made easy to touch. Engineering's touch contract (Studio MSG-0068) was accepted in MSG-0078.

- **`prototypes/nyx_starfall.gd`**, in the workshop only, kept out of every export. Codex's eight images are byte-identical to its manifest and imported lossless with straight alpha. No mipmaps, alpha-border fix or size limit.
- `workshop_test`: 911 checks. They cover later groups not answering, open sky doing nothing, the near-enough edge, between-stars and drawn wakes, the button, looking away, and what may be kept.
- **The first growth turn's pause is not the game's own work.** Desktop timing of all three turns is equal (about 30 ms). The rest needs the phone.

## December 20, 2026 (night, later) — Wisp's light E and Cinder's quilt, as approved

Eren's Phase V directive chose Wisp candidate E and both of Cinder's quilt places; Codex prepared them at `c23be3a`. Both tales stay drafts no player can reach, waiting for Astra's words.

- **Wisp.** Four new pieces in `assets/tales/wisp_lanterns/luminosity_e/`: a brighter lantern, reflection and glow, and an air halo drawn between the glow and the lantern. `registration.json` and the draft use them; A's pieces stay beside them, unused. `wisp_moonwater_assets_test` checks every byte, import and position; `garden_test` the drawing order on the page.
- **Cinder.** The nook, quilt and shadow, already the approved bytes, moved from `tests/fixtures/studies/` to `assets/tales/cinder_nook/`; `familiar_drafts_test` now checks their bytes and imports.
- Drawn at the Moto G's size (desktop, not a phone): the lantern reads as lit in all three places; the quilt sits on its shadow in both.
- **What friends say at home no longer hides the faces behind them** (Codex, MSG-0051). `MoonApp.bubble_spot` tries above the speaker, a little to either side, and above each face in the way, and takes the nearest place that hides the least. With eight friends each speaking Button's longest line, faces hidden went from about 53,000 px² to none (`household_test`). Lifted bubbles point down to the speaker only when the point crosses no other face; otherwise a short point leans their way. A bubble asked for before the room had a size was given a negative width; it is now at least 120 px.
- **Nyx's prototype line** has the accepted study's weight and gap: 2.4 px wide, 3.6 px short of each star (Codex, MSG-0055). Prototype only.

## December 20, 2026 (night) — Playtest 55 on the Moto G

`f797765`; the official suite passed on it first, the build's preflights found 0 problems. Installed over 54 with the saves kept. The day's changes behaved on the phone (ANDROID_QA.md); the first growth turn still pauses once, at about half its old length.

## December 20, 2026 (later) — the whole game looked at as a player sees it

On `feat/wisp-morel-integration`, after `8c0e0d0`. In no build; desktop only, not on a phone. All 74 pages were drawn at Moto G size and read in order.

- **The next thing to do is above the room.** Home said it below the painting, off the first screen. It is now one line over it ("A small wish"), which leads where the wish needs you.
- **Pages that go on say so.** The fade and arrow the dialogs have are on the main pages too.
- **The tab you came through stays lit.** Journal, Collections and Atelier left every tab dark; they light Home.
- **A friend's own page leads to their tale.** It could be told only from Home or the Journal. The Grimoire's list says who has something to tell.
- **Morel's garden is heard growing.** Each growth has the game's own "craft" sound and the last its "discovery" sound, where there was only a page turning. No new sound was made; a beat's own `cue` still comes first.
- **Starting again starts everything again.** A tale half told a second time, and what was "ready", came along from the old sanctuary until the app was closed.
- **A choice still being drawn shows a faint crescent,** in the Atelier and the sketchbook, instead of an empty square (Codex's audit).
- **A new colour is a small sample with its name.** It was a bare band across the page that looked like a fault (Codex's review of all 76 tale pages).
- **Collections show their treasures,** yours painted and the rest as shapes, like the Grimoire's friends. It was the only one of the three books without pictures.
- **Friends at home have depth.** All were one size, so whoever sat in front looked the smallest and was lost against the rug (Codex's review). The front place is 10% larger and the back row 6% smaller, feet where they were, with a little more room beside the front one. No picture changed, and nothing of it is saved.
- **Chimes are made ahead.** Each was worked out when first heard: 52 ms on the desktop for an arrival, several times that on a phone, just as the friend appears. A worker makes them all at launch; they sound the same. Whether this was the 452 ms pause is not known.
- **For Cinder, when there is a story:** the quilt in both places, as a draft in tests.
- **For Selene, when there is a story:** a saved Keeper can be drawn inside a painted frame ([contracts](tales/ENGINEERING_CONTRACTS.md)). Nothing in the game uses it.
- **For Nyx, when there is a story:** stars can be joined by drawing with a finger, without the page scrolling under it. In the workshop prototype only ([contracts](tales/ENGINEERING_CONTRACTS.md)).

## December 20, 2026 — all four tales played with touches: a double tap is one tap

On `feat/wisp-morel-integration`, `cfe4b4f`. In no build; desktop only, not on a phone.

- **Found.** `tests/tale_walk_test.gd` plays Button, Hex, Velvet and Morel from offer to memory with real touch events, once tapped singly and once doubly. Doubly tapped, Button's tale lost a passage, answered a question the player never saw (an answer kept in the save), and finished the table after one choice. "Become the Keeper" ran on into "Decide later", so the first Keeper was never offered.
- **Fixed once, for every dialog** (`MoonburrowApp.tail_of_a_tap`): a second tap in the same spot within 350 ms, or before the new page has been on the screen for 200 ms, counts only if the button it began with is still there. A button marked `toggles` (Hex's specimens) does not undo itself. Pages outside dialogs are untouched, so quick foraging is as quick.
- **The way on.** `MoonMoreBelow` fades the bottom of a dialog that goes on, with an arrow: Hex's notebook page could end exactly at the edge with "Carry on" out of sight. Velvet's worktable now fits its last choice and "I think it's finished." Pages with "Carry on talking" had a second "Carry on" that left the tale; it now says "Not now".
- **A save that fails during a tale** is said on the page itself (it used to be said behind it). `MoonSaveStore.unsaved`; the next step that can be saved saves everything.
- **Next four tales:** [engineering contracts](tales/ENGINEERING_CONTRACTS.md). No code was needed or written for them.
- Checked and left alone: the longest Keeper names, titles and notes fit every page that shows them.

## December 19, 2026 (later) — Morel's tale, The Garden That Dreamed

On `feat/wisp-morel-integration`. The developer's MB-0002 package arrived (sha256 checked) and its narrative is authorized for development. **In the game now:** the whole tale, with 27 gardens, three outcomes, four phases, an optional name, the first garden as a memory, and the living one to visit and redesign. Walked through on the Moto G that night (Playtest 53), where the way on from arranging was partly cut off; fixed after it. Not played by a person, not final.

- The `tend` stage written this morning is gone, replaced by `grown` on ordinary conversation stages, which is what the package's checkpoints ask for and is less code. No build ever had it.
- `tests/garden_test.gd` plays all 324 tellings through the real domain, saving and reopening after every step, then each row's redesign, and the whole tale through the app's dialogs (double taps, Back, failed save, reduced motion, sound off).
- Changed for every tale: "That's its name", the arranging button and the skip button act only on the part they belong to.

## December 19, 2026 — Wisp's scene shown, Morel's garden built without its words, fewer empty pages

Branch `feat/wisp-morel-integration`, on top of `be9b95a`. Not merged; in no build; **not seen on a phone**.

- **Wisp.** Moonwater V2 is shown whole at 1188×1320, the width of the page, with the lantern, reflection and glow at each of the three registered places (within 0.6 px on screen). A tall scene used to be squeezed into a 250-high frame; `MoonTalesView.roomy` gives it room. FP3 is the story pose and the everyday H5 is unchanged. The painting is static, so reduced motion has nothing to change. It is a technical draft (`tests/fixtures/wisp_moonwater_technical.json`): not in content/tales.json, no player can reach it. Missing: the approved narrative, what choosing a place means, saved ids, a reward.
- **Morel.** All but the words (they came later the same day, above). New in the framework: scene `growth` and the screens for `redesign`. The save format is unchanged.
- **Pacing.** Button, Hex and Velvet stopped on an empty page ("Next: …", one button) after being accepted and between parts that end without a word. They now go straight on, as "Tell it again" already did. No line changed. Journal objectives are still on the journal card.
- **Texture memory, calculated and not measured:** Wisp's scene about 6.1 MiB; one garden about 4.0 to 4.7 MiB.
- **Tools.** `tale_preview.py` pictures work from a linked worktree.
- **Cinder, Selene, Nyx, against what exists:** Nyx's five story pages are the condition `{"kind": "story", "count": 5}`, independent of other tales, and the selector is an arrangement scene. Cinder's two quilt places are an arrangement scene, and the truffle is a `give` stage with `optional` and `remembers`, spent only when given. Selene's optional Keeper and lasting snapshot are a `keeper` stage with `optional`; drawing the portrait inside the painted frame is still to write, and needs the frame's registration from Codex. All three wait for approved words and prepared art.

## December 17, 2026 — Wisp's Moonwater V2 art staged (assets only)

- **What came in.** The five resources Eren approved for development integration on December 17 (central package `technical/wisp-moonwater-v2`, art branch `art/wisp-moonwater-v2` @ 9fb798b), taken selectively per that branch's `CLAUDE_HANDOFF.md` and `integration-manifest.json`: Moonwater V2 (1188×1320, the original painting's exact bytes), the lantern, its reflection and glow, under `assets/tales/wisp_lanterns/`, and Wisp's FP3 story pose as `assets/familiars/poses/wisp_lantern.png`. All five are byte-identical to the manifest's sha256. The art branch was not merged; no previews, masks, recipes, approval documents or fixtures were brought in.
- **Import.** The handoff's settings: lossless, straight alpha, no border processing, no mipmaps; FP3 alone capped at 512 px. Reimported at the final paths, so each has a new UID; the art fixture's UIDs and cache paths were not reused.
- **Registration.** `assets/tales/wisp_lanterns/registration.json` writes down the handoff's canvas, the left/centre/right contacts and layer positions (top-left of each cropped texture, scale 1) and the draw order moonwater 0 < reflection 10 < glow 20 < lantern 30. The three keys are art positions, not story, save or migration IDs.
- **Not done (out of scope).** Wisp's tale isn't written yet, so there is no dialogue, story flow or position choice, and nothing loads these files. Wisp's everyday H5 art and catalogue entry stay as they are; FP3 does not replace them. Saves and saved IDs are unchanged.
- **Tested.** `tests/wisp_moonwater_assets_test.gd` (now part of `run_checks.ps1`) checks the hashes, imported sizes, import settings, fresh UIDs, registration values, and a headless composite built from it for each position (draw order, inside the canvas, scale 1, one shared texture per layer, the same offsets in all three positions). No GPU render, portrait framing, memory or phone check was done; those come when the tale uses the art.
- **Approval.** Provisional: approved for development integration, not final release approval.

## December 9, 2026, late — the Keeper editor is ready for painted art

- **Picture choices.** Every piece is shown on the player's own Keeper, close up (`MoonKeeperThumbs`). Pictures are drawn one at a time in a small offscreen viewport and kept, so only one option's full layers are in memory at once and no thumbnail files are needed.
- **The Face tab shows one feature at a time.** The pinned preview moves closer for the face; a tap switches to the whole portrait.
- **New when the catalogue has them:** face shapes, proportions, shading. Today's art has none of these, so none is shown.
- **Equal drawing orders were unstable** (`sort_custom` may reorder equals): the same Keeper could be drawn two ways. Now settled by slot order.
- **A Control's size set before it joins the tree sends no `resized`.** The portrait now lays itself out when it enters.
- A new `class_name` file needs `--headless --editor --import` before tests can see it.

## December 9, 2026, night — the Moto G is back: five fixes

Results: ANDROID_QA.md. What to remember:
- **Characters no bundled font has** fall to the phone's own fonts, and Android has emoji for some (♥). Draw such marks (`MoonUI.heart`); companions_test refuses a typed heart.
- **Saved pictures on Android go to Downloads only.** Godot 4.5 registers a new file in Pictures without an image type, and Android refuses. A file written directly is not listed for galleries until `MediaScannerConnection.scanFile` is called, which `JavaClassWrapper` can do with no plugin or permission.
- **`Control`, `PanelContainer` and `ColorRect` stop touches by default.** Inside a scrolling page they need `MOUSE_FILTER_PASS`, or a swipe that begins there does nothing. touch_scroll_test now looks at every page and dialog.

## December 9, 2026 — S26 Ultra adjustments; answers for Button's table art

- **Six adjustments** (`07d0091`), all from what the phone reports or the window's own size; no device is named in the game. Results: S26_ULTRA_REVIEW.md.
- **Larger Keeper layers** load in the background and swap in together, so a face is never half sharp. Closing early still collects them, or the loader would keep about 70 MiB. The pack check refuses partial or differing copies.
- **Headless runs report a 0×0 window** from the display server; the safe area now uses the root window's size, which is right in both.
- **Button's art questionnaire** answered (BUTTON_ART_ANSWERS.md). `viewport_review.py` can now play the whole tale through and picture each step.

## December 9, 2026 — S26 Ultra named the primary visual target

- **`tools/viewport_review.py`**: the real app drawn at a phone's pixel size, in a window on a hidden Windows desktop; 21 screens plus measurements. The first version drew into a SubViewport, which softened panel borders and put a dark stripe through round markers. Comparing with a real Moto G capture exposed it; a real window matches the phone.
- **Review** (S26_ULTRA_REVIEW.md): layout carries over; the gaps are the unread safe area and Keeper portraits enlarged 2.8×. Report only; no game change.

## December 9, 2026 — Adventure readiness: Button's approved tale, Keepers in tales, Hex's cauldron

- **Keepers in tales** (`0eebdc0`): a `keeper` stage; the Keeper is kept as they were when chosen, so later edits or removal never break a memory. Options and tradeoffs: TALE_KEEPER_MEMORY.md.
- **Hex** (`93689d1`): a practice cauldron on the finished tale; 27 mixtures, 12 with a small extra effect. Data-driven (`practice`, scene `effects`), so other tales can use it.
- **Button** (`cc979cd`): the approved narrative. The treat really shared is recorded, so no line names one that was not. Retired stages, answers, options and colours still load and draw.
- **Morel** (`daa573e`): the `grown` condition. The other four briefs need no engine work, apart from Cinder's optional treat if it is wanted.
- **Portrait export** (`3fcad1e`): Godot's Android file picker was considered and rejected: in 4.5 it turns the chosen document into a path, deletes the document, and fails where no path exists. Writing one new file to Pictures or Downloads needs no permission on Android 11+. The file is read back before it is called saved. Not yet proven on the phone.
- **Candidate check** (`3fcad1e`): it reported 83 missing makeup files for B3h because it never looked for makeup in the extracted folder. Fixed and tested; the real result is 0.
- **Host review while the phone was away** (`cc55915`): every new screen measured at the Moto G's shape (540×1200 logical) and a shorter 540×960. Nothing is clipped or too wide. Found and fixed:
  - the line saying how "Save as a picture" went appeared below the screen edge;
  - a Keeper title with a carriage return was accepted (an edit script in `0eebdc0` had turned that check into a second newline check; write `"\r"`, never the character itself);
  - a gather hint would have shown its placeholders as {braces}; no shipped hint has one;
  - the tale validator did not check placeholders in keeper and practice prompts, conversation questions or arranging reactions, and now refuses them in titles, buttons and ideas.
- **Playtest 33, 34 and 35** built; only 33 is installed, and none has been walked (the phone left the network). 35 replaces 34.

## December 9, 2026 — Keeper gallery, identity details and the Wanderings paintings

- **Identity** (`b47c302`): an optional title and pronouns for each Keeper, in the Name tab under "About them" ("only for you"). Trimmed, one line, 40 and 24 characters; empty fields are dropped. Saved as an optional `identity` on the Keeper record (still save v5). Duplicate keeps it; old drafts recover without it.
- **Viewer and gallery** (`b47c302`, `cb41492`): a full-screen portrait in a gold mount, name, title, facts (pronouns, companion, hanging) and notes; Previous and Next wrap through every Keeper; Edit this Keeper. Opened from View, the thumbnail or "View the gallery". Export is not built.
- **Touch** (`1ff6cf3`): the thumbnail opened on any release, so a scroll that began on a portrait opened the viewer (found on playtest 29). It is now a flat button, which the scroller cancels on a drag like every other button.
- **Art** (`e3d4d72`): the developer's inbox delivery. Mosswild, Moonwater and Starfall have their own paintings instead of tinted crops; five finale icons and three secret icons replace reused decoration paintings. The icons' background-removal halo is recoloured by `tools/import_art_inbox.gd`. Every point and visitor in the three places was moved onto a matching feature. Provisional, not approved.
- **Phone:** playtest 28–31 (ANDROID_QA.md). 30 was an invalid build: the build stages Git-tracked files only, and the new images were not yet added.
- **Keyboard** (`cbf5012`): Godot does not resize the screen for the Android keyboard, so fields near the bottom sat under it. The app now scrolls the focused text field above the keyboard (with room added at the end of the list), only when the keyboard opens or focus moves. Verified on playtest 32.
- **Tests:** keeper_gallery_test (47 checks, including the keyboard lift); touch_scroll_test covers the thumbnail (232). Full suite passes.

## December 9, 2026 — Familiar Tales: expressive interactions and narrative presentation

- **Framework** (`f0a319c`), all in content/tales.json, still save v5:
  - conversations with questions (every answer moves on; saved as given; resumes after the last answer);
  - conditional lines (a friend at home or away, a tale finished, an earlier answer, an arrangement);
  - `{others}`, `{choice:…}` and `{scene:…}` placeholders;
  - arrangement scenes: categories of registered full-frame layers, optional colour tint, a reaction for each choice; no score, cost or failure;
  - optional pictures;
  - "Remember it" (a memory that gives nothing);
  - afterwords, from the familiar or from a friend who lives here.
- **Button's "A Place at the Table"** rebuilt as the reference tale (provisional text and placeholder table art):
  - Button alone suffices; a question, the room, setting the table, a treat, a seat;
  - an ending describing the table and the answers, with cameos from friends who live here;
  - a memory and afterwords; rewards unchanged;
  - a playtest 24 record carries on.
- **Proposals, not rewrites,** for Hex and Velvet (TALE_REVIEW_HEX_VELVET.md). TALE_AUTHORING.md rewritten against the real schema, with the full Button example.
- **Phone:** playtest 25–27, Button's tale end to end by automated taps (ANDROID_QA.md). Found and fixed:
  - the begin screen promised "carry on here" without a button (`5f7ac8f`);
  - an afterword read "move the a jar of wildflowers" (content fix, plus a check that reads every option in every line).
- **Playtest chooser:** "Tale rehearsal · Button's table" (`5f7ac8f`, `33c8169`).
- **Tests:** tale_expression_test (128 checks). The journey bot plays conversations and arrangements. Full suite passes.

## December 9, 2026 — Tales of Moonburrow: Familiar Tales, makeup, creative rewards

- **Familiar Tales** (`e11d0c1`): short authored stories with one familiar.
  - Data-driven (content/tales.json): gather, give, choose and talk stages, reusing every Moon Journal idea kind.
  - Validated (references, unreachable stages, duplicate rewards, cycles); one-time rewards.
  - Shown in the Moon Journal and offered by tapping the familiar; no new tab.
  - Three tales: Button, Hex, Velvet.
  - Save schema v5 with an exact `.v4-original`.
  - TALE_AUTHORING.md, and TALE_BRIEFS.md for the next five familiars.
- **Rewards:** rename a saved outfit (P1); a look for Morel, Selene, Wisp, Button and Cinder (P2); tale colours, lights, a look and stories. The reward-to-source map is in WARDROBE_REWARDS.md.
- **Makeup** (`f33b901`): eyeshadow, blush, liner, lashes, lipstick.
  - Each kind is optional, with its own style, colour and amount; one source per style is tinted and faded at runtime.
  - Validated; rehearsed with synthetic stand-ins on the GPU and in the review raster.
  - No live styles until painted makeup is approved.
- **Audit** (`0667041`): six player paths, measured kept apart from estimated (PLAYER_JOURNEY_AUDIT.md section 6).
- **Fixes:**
  - a familiar's favourite story is told before its tale is offered;
  - a friend's look is a next step only once its offering can be brewed;
  - the large-catalogue review's intermittent audio leak at exit.
- **Build:** playtest 24 (0667041).

## December 9, 2026 — Creative Atelier refinement, art integration readiness, release hardening

- **Coordination:** ART_COORDINATION.md records each art-branch request and the app's answer, the open decisions and who owns what. The pipeline's draw order is now a convention.
- **Dye masks:** optional per-hairstyle masks, with one selection rule shared by the shader and the CPU review renderer. Validated in game and by the pack check, including import settings. The phone's GPU mixes a mid-gray weight exactly 50/50.
- **Creator audit on the phone:**
  - the outfit rail rows were broken; they are fixed and show a picture;
  - first-look portraits enlarged;
  - clearer leave dialog;
  - recovery shows the sketch;
  - British spellings.

  Draft recovery after a process kill works.
- **Scale:** synthetic catalogues up to ×20 on the host and ×10 on the phone. Linear, no leaks, one or two extra frames per tap at ×10.
- **Integration:** a ten-criterion candidate check and the swap procedure. B3f: NOT READY (12 missing IDs).
- **Rewards:** an assessment and proposals for approval; nothing re-locked.
- **Release:** a contributor guide, a repeatable benchmark, save portability, tested content-reproducibility, and candidate and regression procedures.
- **Builds:** playtest 22 (37f5961) and 23 (64eb52e).

## December 8–9, 2026 — Pre-art stabilisation

- Phone: the story ending, the frog-choir light secret and the second-stone secret on playtest 21. The two-tap reset of one playtest profile on playtest 22.
- 31 edge cases (edge_cases_test). Validator hardening for companions and Keeper layers. ART_INVENTORY.md. The B3f contract review (KEEPER_ART_INTEGRATION.md §7).

## December 8, 2026 — Living magical world, creative depth and release foundation

- **Identity:** WORLD_GUIDE.md and COLLECTIONS.md; the island's story now closes by handing the player the blank line in the ruins' stone.
- **Living sanctuary:** a once-per-session welcome that recognises accomplishments; up to three unprompted lines while you linger; each familiar's own reactions to treasures, finds and friends. Words only: nothing saved, owed or timed.
- **Exploration:** five secrets with clues, one per place, gated by finds elsewhere or a light at home. Three colours. "Colours remembered here."
- **Aspirations:** six longer dreams (any two ideas), each with one colour.
- **Expression:** Compare the lights, favourites and delight when placing, and the treasure tally.
- **Interface:** centred reward moments and 56 px compact buttons; a sweep test of every screen.
- **Phone:** playtest 20 and 21; one defect found ("Next" pointed at the farthest colour) and fixed; performance measured (ANDROID_QA.md).
- **Art readiness:** colour-channel and hair-pattern preservation in the replacement check; visible fallbacks; an on-phone rehearsal screen.
- **Release:** RELEASE_PREPARATION.md.

## December 8, 2026 — Depth, progression and player experience

Audit first (PLAYER_JOURNEY_AUDIT.md): the board and Dust lost their purpose after Nyx; Home had no next objective; exploration was a list; collections were passive; the opening had friction; reward pop-ups were half empty; familiar lines repeated.

Changes, each with tests:
- **Opening and Home:** the opening ends at Home; the field guide is in Settings. An ideas card offers one tap-through suggestion per kind. You can follow a collection.
- **Familiars:** lines for the lights they love and their explored place, said once per session. One shared-treat story each.
- **Exploration:** a finale glimmer per place forms the island's story. Feeds lines on the map. Find vignettes on the place's painting, with swatches.
- **Collections:** previews of looks still to find on your own Keeper, followed from the preview. The followed collection leads the Looks tab. Reward colours are shown on your Keeper.
- **Art prep:** the replacement check also covers palettes and new exclusions. A swap rehearsal test. Exports no longer ship the v2 pilot.

The journey bot now shares every treat and reaches all 30 finds, 24 notes and 10 projects in 558 taps, with 82 reward moments. The longest gap without anything new is 54 taps.

Playtest app: a third package with Fresh and Established sanctuaries. The first phone build (code 17) showed the chooser wider than the screen; fixed and caught by a new layout test (checked by reintroducing the long label). On the phone, Hex in the meadow covered a glimmer; Wisp at the moonwater was close to covering one. Both moved; validation now refuses a visitor within 100 px of a glimmer.

## December 8, 2026 — M1–M6 on the phone (QA23/QA24)

QA23 and QA24 were built with the permanent key and installed with exact save retention. The real v3→v4 device migration kept an exact `.v3-original`.

The new `tools/android_sanctuary_qa.py` passed 20/20 real-tap checks on QA24. Driver bugs on the way:
- the first empty nook suited nothing this save owns;
- a find already made was re-read;
- the look buttons were below the fold.

Real findings, all fixed and re-verified on the device:
- the Journal was wider than the screen (a 545 px Collections button label);
- the atmosphere glow spilled onto the room margins;
- the selected tile was indistinguishable from its merge partners;
- Craft guided toward offerings whose friend was already home.

Added tests/page_width_test.gd (23 pages and dialogs at 540 px). Its first version measured the app root's minimum size, which a plain Control never grows, so it passed wrongly; it now measures actual right edges.

## December 8, 2026 — M6 Merge quality of life and first session

Added:
- `MoonForaging.tidy`, `pair_up` and `wanted`.
- Board highlights and Tidy/Pair up buttons.
- Recipe routes and `gather_for`.
- `show_first_keeper` and `choose_first_keeper`.
- The journey shops as Dust arrives, picks a first look and records progression moments (351 taps to everything; first friend at 12, first find at 23).
- GAMEPLAY_ASSESSMENT.md gained the measured journey, progression targets and usability review.

Tests:
- tests/merge_flow_test.gd (30 checks) is in run_checks.
- input_test and supporting_art_review press "Decide later". supporting_art_review runs only with -Render, and no windowed check was run.
- A first suite run hung in input_test on the new dialog. It was stopped, fixed, and rerun green.

## December 8, 2026 — M5 Wardrobe and collections

Added:
- MoonWardrobe (looks, availability, how-to text, apply/capture/dress, collection members and progress, validation).
- MoonCollectionsView: the Collections page, plus a dialog over the Keeper editor so a sketch is never interrupted.
- A Looks tab in the Keeper editor with the outfit rail, wearing and removing outfits, wearable and locked looks with sources, and a collections link.
- `MoonAtelier.save_outfit` and `delete_outfit`.
- content/wardrobe.json.
- A Collections link at the top of the Journal page; Back from Collections returns to the Journal.

Tests:
- tests/wardrobe_test.gd (80 checks) is in run_checks.
- The journey gathers and crafts the crescent keepsake (14 taps) and ends with all 16 looks and every collection complete (340 taps).

## December 8, 2026 — M4 Sanctuary expression

Added:
- MoonSanctuary (atmospheres) and MoonSanctuaryView: the Arrange card, nook picker with preview, Undo, atmosphere buttons and room lighting and glow.
- content/sanctuary.json and three new nooks.
- tools/room_review_raster.gd: headless room composition sheets with nook outlines and optional atmosphere tint.
- Journal finish dialogs and cards name the atmosphere earned.
- One twinkling star moved off the new right sill.

Tests:
- tests/sanctuary_test.gd (59 checks) is in run_checks.
- save_safety and audio_compatibility updated for the optional atmosphere field; the phone QA reporter drops it from the legacy hash.
- The journey places all ten nooks and finishes all ten projects (323 taps).

## December 8, 2026 — M3 Moon Journal

Added:
- MoonJournal (domain and validation), MoonJournalView (Journal page and finish dialog) and content/projects.json: ten projects plus ten more Keeper colours (20 in all).
- A Home entry that shows the ready count, and a one-time status line when an action makes a project ready.
- Back from the Journal returns Home.
- The Keeper colour hint now mentions the journal.

Tests:
- tests/journal_test.gd (54 checks) is in run_checks.
- save_safety_test accepts an absent journal; wander_test's colour check now covers only colours from finds.
- The journey finishes all 10 projects: 5 during ordinary play and decorating, then 5 after drawing a Keeper with a sea-green dress, hanging her, choosing Nyx as companion and designing a familiar guest. 320 taps in total.

## December 8, 2026 — M2 Companionship

Added:
- MoonCompanions and content/companions.json: favourites, idle lines, a loves line, a hint, a companion line and a favourite place for each of the eight familiars.
- Five new notes, for 16 in all.
- Home: speech bubbles above the familiar (the two-line status bar used to cut lines off) and quiet hearts on contented friends.
- Grimoire: "Loves" once noticed, "Often found at", and the Keeper they keep company with.
- Sketchbook: a Companion action and a "With X" line on each card. Portrait visits show a companion button, and hanging portraits show the companion's badge.

Tests:
- tests/companions_test.gd (72 checks) is in run_checks.
- touch_scroll_test now expects the bubble instead of a "Button:" status prefix.
- The journey reaches 16/16 notes: 8 by visiting friends after decorating, plus 3 rearrangements following hints. 271 taps in total.

## December 8, 2026 — Gameplay baseline and M1 Wanderings

Measured a fresh save with tests/player_journey_review.gd, a greedy player driving the button handlers. All eight familiars are home in about 200 taps, every decoration is affordable straight away, and nothing remains to earn. Written up in GAMEPLAY_ASSESSMENT.md.

M1 added:
- MoonWandering (domain and validation), MoonWanderView (map, painted place scenes, finds, visiting familiars) and content/wanderings.json: five places, 25 finds, ten colours and eleven familiar notes.
- Earned colours in the Keeper swatches.
- Familiar notes on Grimoire pages.
- New-path messages on summon.
- The Wander nav, and Back from a place returning to the map.
- Schema v4 migration.
- tools/wander_review_raster.gd for composition review.

The journey now reaches all 25 finds, all ten colours and 8 of 11 notes through normal play (253 taps). The three remaining notes are reserved for M2.

Tests: tests/wander_test.gd (44 checks) and the journey review (both in run_checks). The phone QA reporter now drops `wander` from its legacy hash and reports `.v3-original`; the Sketchbook phone QA expects v4. Not yet phone-tested.

## December 8, 2026 — Pilot v3 production package and parallel worktrees

- Added `MoonKeeperIngest` and `tools/keeper_ingest.gd`: fit, extract an edit from its template, region mask, ramp normalization, alpha clean. 9 synthetic checks.
- Extended MoonKeeperPackCheck with:
  - a per-file manifest: required metadata and SHA-256, so changed bytes need re-review;
  - import caps;
  - catalog validation for any pack;
  - a replacement/save-compatibility report.
- Added `tools/set_import_cap.py`.
- Added component studies to the review renderer (`section=slot:<slot>` and `section=bases`).
- Added `tools/keeper_pack_review.py`, a one-command validation and contact-sheet tool. A dry run on v2 produced 15 sheets.
- Wrote KEEPER_V3_ART_PIPELINE.md (contract) and CODEX_PILOT_V3_BRIEF.md (workflow and acceptance).
- Lease tool: per-worktree workspace leases plus a shared device lease, stored in the git common directory. Linked worktrees find the main checkout's Godot.

## December 8, 2026 — v2 review: method re-evaluation and raster-ready pipeline

The developer did not approve v2. Confirmed from ASSET_MANIFEST/DEVELOPMENT_LOG that the painted sanctuary art came from Codex's built-in image generation; Claude has no such tool. Wrote KEEPER_ART_PRODUCTION.md: an honest comparison of methods, the recommended hybrid raster route and the Pilot v3 brief. Engineering changes, all independent of how the art is made: (1) optional per-layer tint "ramp" (gradient map; dark colors keep painted highlights) in portrait_tint.gdshader, MoonKeeperPortrait, catalog validation and the review renderer; (2) the review renderer accepts PNG/WebP layers at any frame multiple; (3) MoonKeeperPackCheck plus tests/keeper_component_pack_test.gd (frame alignment, transparency, grayscale recolor layers; v1 83 and v2 70 layers pass). Existing art renders unchanged (default tint is multiply).

## December 8, 2026 — Painted Keeper pilot v2

Developer reviewed v1: revise first. Built tools/create_keeper_portrait_art_v2.py: tapered hair locks radiating from the parting with sparse strands and an angel-ring highlight, colored line art in tinted layers, untinted shine and cast shadows, 15% larger sparkling eyes, wink/happy eyes, four brows drawn above the fringe, five mouths. New Velvet bodice/choker/rose, Carnival ruff, twin buns, long flowing hair, painted backgrounds. Three looks plus six expressions. Iterated by eye with a new headless renderer (tools/keeper_review_raster.gd) that composes layers like the game; fixed plank-like locks, visible fringe roots, locks covering eyes and the ruff shape along the way. tests/keeper_pilot_v2_test.gd (375 checks) guards the swap contract. Live game unchanged.

## December 8, 2026 — Keeper Sketchbook passes on the phone

Signing reached from Claude via -SigningDirectory outside the sandbox (fingerprint verified, never regenerated). QA21 installed over QA20 with exact hashes and performed the actual device v2→v3 commit with an exact `.v2-original`. Device-driver fixes (scroll-settle taps, Home preamble, rerunnable from v3, genuine dirty edit, correct backup expectation) were test bugs only. Added Surprise me (random owned look, undoable), live name heading and wrapping labels. Found each portrait re-parsed keeper_portraits.json; sharing the parse cut a 64-Keeper Sketchbook build from 253 to 147 ms on the host. The new timing review previously hung because one review look wears the locked keepsake. QA22 updated over QA21 with exact retention, then passed all 27 real-tap Sketchbook checks end to end. Sampled PSS 227.5 MiB before → 251.5 editor → 243.9 room portrait → 236.2 restored over 428 s (sparse samples, not GPU/thermal/leak certification).

## December 8, 2026 — Claude takeover: saved Keeper Sketchbook (schema v3)

Claude Code took over after Codex's quota ended (developer confirmed Codex stopped). Validated and committed Codex's uncommitted QA19/20 phone study. Implemented schema v3: separate keeper_designs/portrait_displays, explicit v1/v2→v3 in-memory migration with exact .vN-original backups, Keeper save/duplicate/delete/revision-conflict, shared moon_pendant entitlement for the crescent keepsake, data-defined sanctuary frame. New Keeper Sketchbook (primary Atelier landing) and editor with pinned live preview, tabs, per-eye colors, dye modes, notes, Undo/Start over/Cancel and a separate recoverable draft; familiar designs remain a full companion section. Native desktop renders showed the first layout buried options under a large preview; moved the live preview into the sticky action bar (Picrew-style fixed canvas). New keeper_sketchbook_test 77 checks; full suite passes; audio/atelier tests updated for VERSION 3. Version 0.3.0/code 17. QA21 build blocked: Codex-created signing identity is not visible from Claude's sandbox (no regeneration attempted). Art review page prepared for the developer.

## December 8, 2026 — Native humanoid portrait study and reusable source fixtures

QA19/20 production inputs verify against50bd2d7. Both audited permanent-key builds updated non-destructively with exact save-hash retention. Real Moto G inputs viewed all six compositions and a private-material color pair, repeated12 transitions, returned Home and restored whole state after Home/force-stop/cold launch; Codex inspected all six captures. Sampled112.844s PSS peaked255272KiB, returned221816KiB; no continuous frame/GPU/thermal/leak or human-quality claim. Main bytes/original-v1 backup/full committed semantic state remain unchanged; both apps stopped. Published selected app-only metadata-free phone previews and sanitized evidence JSON, retaining raw logs/captures ignored. Added bounded reusable android_keeper_pilot_qa.py and byte-proven synthetic v1/v2 fixtures reconstructed from oracle fields and verified against whole-file hashes;19 new fixture checks pass. Full headless suite now41host/portrait192/fixture19 plus prior checks. Coordinated art gate is ready for actual feedback; no mass parts, Keeper records/editor/schema3 or real portrait-frame display yet.

## December 8, 2026 — Fresh-import mitigation and safe failure evidence

The first QA19 fresh import hit Windows access violation -1073741819 around font loading, before installation. Switched the documented project resource-import setting to serial mode; two independent fresh QA19/20 imports/exports then completed exit0 with signature/package/permission audits. This mitigates observed build instability without claiming the underlying engine defect resolved or changing runtime threading. Failed native tool streams now persist redacted before exceptions instead of being lost to a large console throw. Two AST-isolated synthetic-secret regressions pass (41 host tests total); no real signing material opened by those tests. Review PNGs now have .gdignore and redundant .png.import files are removed. Full headless checks still pass; original main progress/key identity are unchanged.

## December 8, 2026 — Coordinated humanoid portrait source/compositor pilot

Added separate Keeper catalogue/validator and data-driven layered portrait renderer, preserving animal code and schema2. Original AI-assisted editable SVG generator defines one bust base, independent hair sections/colors, eyes/expressions/skin, four outfits, six accessories, three fantasy choices and three backgrounds; six coordinated looks demonstrate the actual assembly. Forty-two components resolve83 source layers. Neutral shading/ink and independent eyes remain separate; all imported layers cap512px. Full headless suite/39 host guards plus portrait192 pass, native portrait196 passes; contact sheet/layer/thumbnails/illustrative room studies are preserved with source hashes. Self-review corrected paired-eye orientation. The 66.3 MiB all-layer RGBA estimate is not a phone/GPU measurement. No Keeper saving/editor/migration3, real portrait-room placement or human art approval yet. Next: actual isolated phone art preview/color isolation and coordinated art review; mass production stays gated.

## December 8, 2026 — Humanoid-primary creative amendment reconciled

Archived the developer's full amendment with supplied-byte hash in PERSONAL_ART_DIRECTION.md. It supersedes rabbit-first creator/deferred-human scope while retaining animals. Updated shared agent instructions/current goal/authorized goal, portrait-specific contracts, architecture/migration strategy, art production/review gate, acceptance and Christmas priorities. Detailed reuse/risks/sequence are in HUMANOID_ATELIER_PLAN.md. Established fixed checkpoint/atelier-reusable-foundation-0.2.1 at 0fedc62 for scoped native/host evidence, retaining the original-alpha tag. Main remains complete schema1 and QA18 retains two synthetic schema2 animal designs; both apps stopped. Next: a small coordinated original humanoid portrait/composition pilot, then shared record/draft integration and explicit v1/v2 migration. No major architecture rewrite, human art generation/approval or mass batch has occurred.

Documentation validation: supplied amendment identity/newline-normalized full archive, 70 local Markdown links, correct active/fixed branches and untouched canonical v2/v3/v4 source archives passed; git diff whitespace check clean. No runtime change in this reconciliation commit, so earlier host/device evidence remains scoped to the animal checkpoint.

## December 8, 2026 — Safe physical checkpoint before humanoid amendment

0.2.1 QA18 built/audited/installed over QA17 with exact committed v1 retention and unfinished draft intact. Real inputs resumed and saved PilotLop, previewed/removed a locked part, duplicated/edited the second silhouette independently, linked the first design to the sanctuary and restored whole committed state after Home/force-stop/cold launch. Eleven assertions pass; exact original v1 backup and full legacy semantic projection match, main complete save remains byte-identical and both apps stopped. Actual phone captures inspected. ANDROID_QA.md/BUILD_VERIFICATION.md record hashes and unverified cases. The incoming humanoid-primary amendment now redirects the next creative milestone; existing animal work remains a reusable complementary system, not discarded or misrepresented as humanoid acceptance.

## December 8, 2026 — Repeated editor refresh correction (0.2.1 source)

Real QA17 taps entered PilotLop and selected lop/split/sage/lilac/star. Automation could not find later stable control names because hidden queue-free sibling names caused automatic replacement names on rerender; the draft/committed v1 remained intact. Retire old direct sibling names before deferred deletion. An initial detach approach triggered existing bound-tween checks and was replaced, not shipped. Repeated-refresh regression and full headless suite pass (39 host, UI19); native UI19/effects150 pass. Repeated selection no longer consumes Undo history. Palette labels keep readable default text with color chips, and fur shader applies source tint/modulation once. Source version0.2.1/code16, next QA18; Android recovery/update validation remains in progress.

## December 8, 2026 — Native QA diagnostics and build reporting fixes

0.2.0 QA16 installed/launched with original QA/main saves intact, but Android truncated the larger diagnostic JSON line. Implemented bounded numbered base64 transport, strict complete-sequence/Unicode handling and a hash-only QA16 compatibility prefix; corrected legacy version numeric normalization. Added two host tests (39 now pass) and reporter parse check. Get-FileHash was unavailable only at the end of an otherwise signed/audited QA16 export; changed final checksum reporting to streamed .NET SHA-256. QA17 build completed exit0, installed and retained exact v1 QA hashes/main bytes. One fresh import had Unicode/font errors and was stopped; fresh retry passed, root cause remains open. Actual input/migration/draft testing is underway; no expanded completion claim yet.

Connected candidate validation: full native desktop render wrapper passed (.tools/atelier-render-checks.log). Offering ordering initially exposed the new project card ahead of available recipes and a test assuming every card was a recipe; moved projects below available offerings and narrowed the ordering assertion to recipe cards. Repeated the suite successfully. Added shared resident cue burst limit; targeted UI18/audio58 and fixture reporter parse check pass afterward. New android_atelier_qa.py uses only oracle-derived visible control coordinates and real guarded ADB input; no direct gameplay commands/state injection. Actual phone execution is next.

## December 8, 2026 — Connected Atelier and optional resident source

Source 0.2.0 connects the reviewed systems: early Home/Grimoire entry, independent named designs, layered editing, free reusable parts, locked previews, Undo/reset, dirty Save/Discard/Keep editing, separate interruption recovery, duplicate/delete confirmation, projects using existing pantry resources and explicit linked sanctuary spots. Optional original cat uses bounded inspect/settle behavior, safe existing-prop/fallback targets and pause/reduced-motion controls; sources/geometry are preserved. No tribute enabled. Full headless regression now passes with 37 host tests and asset32/state44/UI18/resident10; desktop UI rendered/inspected. Duplicate guest signal regression was found/fixed before builds. Installed artifacts are still .13/schema1; native migration/controls/performance and human quality are next. Added read-only fixture control geometry and explicit migration hash/backup verification without changing shipping entry behavior.

## December 8, 2026 — Durable Atelier state and explicit v2 migration

Added bounded independent character definitions, permanent earned ownership, display references, pinned project and optional resident preferences. All new domain commands persist a validated candidate before installing it; deletion clears only its display references, duplication deep-copies appearance and the keepsake consumes its two ingredients once. Source now migrates validated v1 in memory and preserves exact original bytes at .v1-original before replacing the primary; rolling backups remain separate. Full headless suite/36 host tests, 32 asset checks and 44 new state/failure/isolation/migration checks pass (.tools/atelier-state-checks.log). Existing audio/restart assertions were updated for the explicit new schema; genuine v1 fixtures remain unchanged. A first assertion compared unnormalized JSON numeric arrays, corrected to compare serialized meaning; no legacy oracle weakened. Wireless device remains reachable but installed builds remain schema1; no native migration/editor claim. Next: draft/editor/library, crafting and linked sanctuary runtime, then native updates.

## December 8, 2026 — Approved Atelier asset pilot

Following approved roadmap and exclusive-agent foundation 144e11d, added original AI-assisted SVG source generator, fourteen transparent layers, upright/lop silhouettes, six palette colors, three eye sets, four starter accessories and one earned-part definition. Central compatibility/appearance validation and layered renderer share textures but allocate independent tint materials. Existing authored familiars/gameplay/schema remain unchanged. Headless import and 32 tests passed; a desktop Compatibility pair was captured and inspected. JSON numeric array comparison initially rejected frame sizes; fixed component validation and reran successfully. No phone/human-quality verification or acquisition/migration claim. Next: explicit save migration and durable library/unlock commands, then connect editor/crafting/display/resident.

## December 7, 2026 — Initial playable alpha

Repository was empty and not under Git. Initialized Git without remote, preserved both original requests, added concise agent instructions and the release documentation. Selected and executed Godot 4.5.2 standard (6ce3de25a); engine and Android SDK binaries are local ignored tools.

Implemented separated catalogue, state, foraging, progression, persistence, audio and native portrait presentation. The first loop is executable: chosen-family forage → tap merge → explicit pantry storage → Clover Biscuit → Button → discovery/milestone rewards → decoration purchase/placement. Expanded definitions and interfaces to all eight familiars, eight offerings, 18 decorations, seven slots and five milestones. Intro, letter, contextual tutorial, journal profiles, reactions and settings are present.

Verification checkpoint: 24 initial domain/save checks passed. Whole-collection test reached every familiar using ordinary forage/merge/store/craft/summon operations (114 domain actions), then earned enough currency to own all decorations (584 total domain actions including funding). It validated placements, removals, no repeated milestone rewards and full-state restore. Rendered UI smoke executed first loop plus five destinations at 540×960, 360×640 and 432×960, without detected horizontal overflow or runtime errors. Inspected captured Home and Forage screens; identified action reachability and improved Forage with a persistent action bar. Later tests must confirm that change.

Android: found JDK 17 locally; downloaded required platform/build tools and matching Godot Android/Windows templates. Initial export failed due to missing ETC2 import setting; fixed project configuration. Debug APK then exported and verified with APK Signature Schemes v2/v3. aapt reports package org.moonburrow.sanctuary, version 0.1.0/code 1, API24 minimum/API35 target, ARM32/ARM64 and VIBRATE permission only. `adb devices` shows no attached device. Do not equate export with installation or full mobile verification.

Art: generated painted sanctuary and familiar candidates using built-in imagegen; retained original procedural SVG prototypes. Candidate approval, transparent edge cleanup, full art integration and in-game composition remain separate checks. See ASSET_MANIFEST.md for exact status and prompts. No paid runtime API, external assets or personal recipient facts added.

Unresolved: final-art/audio quality, human balancing/new-player testing, Android installation/lifecycle/performance, permanent signing identity, update save compatibility on device. No release-complete claim.

### Integrated polish and verification checkpoint

Applied user direction for a darker/more Gothic sanctuary: v2 deepens charcoal/plum shadows, Gothic window tracery and dark lace while preserving clear foreground space. Integrated all eight transparent familiar candidates and configured their positions independently through content. Verified alpha corners and import caps (512×512 each; 8 MiB estimated RGBA pixels). Reviewed full-roster/slot composition on desktop; final art remains unapproved, and decor/ingredient/offering vectors are prototypes.

Added licensed Cormorant Garamond/Nunito Sans typography with explicit OpenType weight tags, six original native SVG navigation/settings icons, an original 32-second procedural music sketch, breathing/starlight tweens, reduced motion, audio pause/resume and graceful mixer shutdown. Preserved font/engine licenses in the app. Forage now uses a compact HUD and one action row; all 30 board tiles are visible in the 360×640 rendered review, with the next offering's pantry requirements shown below. Other destinations retain the full header. Contextual guidance follows actual available ingredients and completes on Button; repeating the guide does not clear completion.

Expanded gameplay/save checks to 44 and adversarial save/content checks to 41. All passed, plus complete roster/catalogue reachability, exact restoration in a separate Godot process, injected pointer/touch first loop, eight asset alpha checks and 15 rendered page/layout combinations. The input test exposed immediate scene removal during GUI events; fixed with hide and deferred deletion. Save tests exposed a malformed string-version comparison; fixed numeric validation. The runner fails on error logs, not just exit codes. Audio-thread resources need a short graceful release before test/normal exit; normal exit and debug package smoke use this path.

Balance simulation initially required 470 extra forage/harvest actions beyond collection to fund decor. Changed final collection milestone from 100 to 350 Dust: roster/stages now total 765 versus 750 catalogue cost. Re-ran reachability: all familiars and all decorations obtainable in 114 domain actions without extra currency farming. This is action-count evidence, not human enjoyment or timing. Original provisional 2–5 hour collection target is not met by the compressed alpha; asked developer to choose compact pacing, original duration, or review alpha first. Do not treat this question as answered or pad the route with repetitive costs.

Debug Android and portable Windows review builds were refreshed after final UI changes. Exported Windows package launches and shuts down cleanly through isolated smoke mode; APK signatures/content/license checks pass. Exact artifact sizes, checksums and verification boundaries are recorded in BUILD_VERIFICATION.md. Remaining release gates: artwork approval/replacements, human pacing/audio/new-player review, physical Android testing and permanent signing/update verification. No optional P2 systems started and no remote push/publication performed.

## December 7, 2026 — Alpha 0.1.1 painted ingredient integration

Revalidated a clean worktree at 688ca68; preceding goal turn classified as progress because it produced the executable alpha and verification evidence. Continued the P0 presentation gap rather than optional gameplay expansion.

Generated twelve separate original transparent ingredient candidates with built-in image_gen, covering all four botanical, fungal and mineral tiers. Preserved source PNGs under assets/ingredients and exact prompts/recorded statuses in docs/ingredient_art_prompts.json. Active catalogue references now use those PNGs; prior SVGs remain available. No image has been promoted to final approved art. The generator now preserves existing human approvals only for matching asset IDs and paths, so versioned replacements cannot silently inherit approval.

Added native numeric tier badges for identification without color, with pointer input ignored by badges. Initial populated-board review showed small sprites inside standard button padding; introduced a compact tile style and increased icon size while preserving the 72-design-pixel touch targets. Inspected populated 360×640 captures after integration. All 30 tiles, pantry wish and actions remain visible; each tier has a distinct silhouette and number.

Executed verification: 44 gameplay/save checks and 41 adversarial save/content checks passed; full normal-action collection/decor reachability unchanged; 20 painted familiar/ingredient sprites passed alpha-corner, nonempty/transparent coverage and import-limit checks. Familiar textures remain 512px, ingredients 256px; estimated combined RGBA pixels total 11 MiB (not profiled GPU memory). Populated-board review passed 90 tile visibility/tier-label checks across three portrait sizes. Input test passed after touching a badge directly. Restart restoration and 15 destination/layout checks passed without Godot error logs.

Refreshed Android and Windows builds as 0.1.1/code 2. Exported Windows startup/save/audio shutdown smoke passed from an empty working directory. External packaged-resource audit loaded all 47 referenced textures and confirmed 0.1.1, with no development resource fallback. Android ZIP check initially assumed PNG `.remap` files; inspection showed Godot uses `.png.import` mappings, and the corrected check verified all twelve mappings and texture payloads. APK signature v2/v3 and minimal-permission checks passed.

Preserved the exact 0.1.0 APK as an update baseline. Both APKs have matching signing certificates; comparing extracted catalogues and baseline domain/save source proves no saved IDs, schema or gameplay content changed. This does not prove installation or update save retention on Android; the concrete two-APK phone test remains outstanding. Current artifact checksums and evidence are in BUILD_VERIFICATION.md.

Next: finish offering and decoration illustration candidates, improve remaining interaction/presentation polish, gather art/pacing/new-player feedback, and perform Android runtime/lifecycle/update testing when a device or suitable emulator is available. Permanent release signing is still a developer dependency. Goal remains active and release gates remain unfulfilled.


## December 7, 2026 — Alpha 0.1.2 painted offerings and portrait correction

Continued the P0 art/presentation milestone after the verified ingredient integration. Generated eight original transparent offering candidates, retained their source PNGs and 256px import settings, and recorded exact prompts/statuses in docs/offering_art_prompts.json. All remain pending final art approval. Catalogue artwork references changed; gameplay definitions, saved IDs and domain/persistence source remain unchanged.

Reworked the cauldron cards around a larger offering preview, visible prepared count and highlighted altar action before ingredient requirements. Available recipes precede locked cards. Successful brewing scrolls to the prepared offering and altar, keeping the complete card visible when it fits. Requirement rows now include ingredient icons. Added an isolated rendered test that actually brews each of eight recipes and invokes its altar at four sizes: 32 workflows passed, checking exact ingredient consumption, correct art, intended familiar and offering consumption. These presentation fixtures are separate from the normal-action progression test.

The expanded review exposed real portrait letterboxing: earlier 432×960-named captures contained 432×768 rendered content. Prior bounds tests were insufficient to establish full-window layout. Set stretch aspect to expand; reviews now assert actual image dimensions and cover 540×960, 360×640, 432×960 and 600×800. Updated injected input coordinates using the viewport stretch transform; the real first-loop mouse/touch test passes at default, tall and wider portrait sizes. Inspected full-window cauldron captures with artwork and altar together.

Full rendered suite passed without Godot error logs: 44 gameplay/save checks, 41 adversarial checks, unchanged normal-action collection/decor reachability, separate-process restore, 28 sprite alpha/import audits, three injected-input runs, 20 destination/layout combinations, 120 ingredient tiles and 32 offering workflows. Estimated painted texture RGBA pixels total 13 MiB, not measured GPU memory.

Exported Android 0.1.2/code 3 and portable Windows 0.1.2. Windows package startup/save/audio shutdown and external loading of all 47 referenced textures passed from an empty working directory. APK verifies v2/v3 with the same development certificate as the preserved 0.1.0 baseline, expected SDK/architectures and VIBRATE only. ZIP audit verified all twenty ingredient/offering mappings, texture payloads, bundled licenses, exact current notices and excluded development paths. Extracted gameplay catalogues match after removing artwork paths; domain/save code matches baseline. No ADB devices are connected: installed-update retention, lifecycle, safe areas, haptics and actual phone performance remain unverified. See BUILD_VERIFICATION.md for artifact hashes.

Next: decoration/supporting environment/logo/splash art, remaining interaction polish, human art/audio/pacing/new-player review and Android runtime/update QA. Permanent release signing remains outstanding. No optional P2 systems or publication; the full release goal remains active.


## December 7, 2026 — Alpha 0.1.3 painted decoration collection

Revalidated the clean 9d99158 worktree. Prior goal turn was progress: it integrated offerings, corrected portrait letterboxing and verified fresh packages. Continued P0 artwork and sanctuary usability; no optional P2 systems started.

Generated 18 separate original decoration PNG candidates through built-in image_gen for all six existing collections. Kept original SVGs, source PNGs and exact prompts in docs/decoration_art_prompts.json. Five had broad soft halos; tried targeted built-in cutout edits. Selected only the dreamcatcher v2, which clears the mist between threads. Retained original candidates for curtain, velvet/cloud cushions and patchwork rug because their edits were not sufficiently improved; faint halo review remains explicit, not hidden by passing alpha checks. Every image is pending human final approval. Imports preserve aspect and cap the longest edge at 512px; active sprite audit totals 46 candidates and 28.7 MiB estimated RGBA pixels, not measured GPU usage.

Added larger shop previews, individual flavor descriptions and scroll continuity after buying, placing or removing. A placed card now offers a direct sanctuary visit. Data-driven rectangular slot sizes replace the visually inadequate square prototype boxes while retaining the legacy scale fallback. Enlarged the floor rug, shelf/lighting/wall pieces, and placed the rabbit plush visibly in the foreground. Stable slot/decor IDs, prices and compatibility categories are unchanged; presentation coordinates are not stored in saves. Added finite/positive dimension and required-description validation.

New rendered review passed 72 actual UI-handler purchase/place/replace/visit/remove workflows across four window sizes, checking exact charges, ownership, replacement, correct room textures, bounds and retained focus. Saved 148 captures, inspected individual and full-room composition including small/tall/wide portrait views. Fixture funds/roster are separate from normal gameplay reachability. Combined rendered suite passed with clean logs; the final required-description validation check was subsequently included in a full headless rerun: 44 gameplay checks, 47 adversarial save/content checks, 114-action full collection/decor funding, separate-process exact restore and 46 asset audits pass. Rendered coverage also passes three input configurations, 20 destination/layout combinations, 120 board tiles and 32 cauldron workflows.

Exported Android 0.1.3/code 4 and Windows 0.1.3. Windows package passes external 47-texture loading and real main-scene/save/audio-shutdown smoke from an empty working directory. Android verifies v2/v3 with the preserved debug identity, API24/35, ARM32/64 and VIBRATE only. Verified all 38 ingredient/offering/decor texture mappings/payloads, exact current catalogue/notices, licenses and excluded development paths in the APK. Compared the baseline APK after removing only artwork, decor description and slot presentation fields; all gameplay fields match. Domain/save source and schema remain unchanged. Artifact hashes are in BUILD_VERIFICATION.md. ADB still has no devices; no installation/update/runtime/phone performance claim.

Next: supporting Astral Wilds/altar/title/splash art and remaining interaction/audio polish; human art/pacing/new-player feedback; Android runtime/lifecycle/update verification and permanent release signing. The full release goal remains active. No push/publication occurred.

## December 7, 2026 — Alpha 0.1.4 supporting scenes and opening

Revalidated clean commit 159fa7d. Previous goal turn made authoritative progress: all 18 decoration candidates, usable placement review, slot composition and verified packages. Continued remaining P0 supporting illustration/UX work with the darker Gothic direction.

Generated four original assets using built-in image_gen: Astral Wilds, summoning alcove, floating-island opening illustration and transparent Moonburrow wordmark. Exact prompts, active project paths and approval status are in docs/supporting_art_prompts.json. All are unapproved candidates. Imported at 1024px maximum edge; all five active background/title textures (including existing Home) total 14.5 MiB estimated RGBA, bringing the active image estimate to 43.2 MiB with sprites. This is not measured GPU memory.

Forage gets a noninteractive full-window illustrated layer without taking board/action space. Initial rendered gold-label backing contrast failed against bright foliage. Added native dark label panels, then verified actual backing pixels with only glyph colors hidden. Corrected fractional pixel bounds inward to sample fully covered panel pixels. All four portrait sizes pass, minimum 7.84:1 (8.22:1 on tall portrait). Kept all thirty tiles and existing input behavior. Dialogs now have opaque dark veils to remove ghosted underlying UI. Discovery places each familiar on the painted stage; reduced motion shows it immediately. Intro displays the island and wordmark with a pinned Become the Keeper action, and the field guide pins Into the wilds. No forced wait. Configured the original PNG wordmark as native engine boot image with minimum display time zero, per official Godot 4.5 properties; actual Android boot observation is still pending.

Added supporting-art review: five PNG alpha/import audits, 44 opening/guide/Forage/eight-discovery layout/action views at four window sizes, close actions, reduced-motion visibility, passive background input behavior, boot configuration and four contrast measurements. Full rendered suite passes cleanly: 44 gameplay checks, 51 adversarial save/content checks, unchanged 114-action roster/decor funding, process restoration, 46 sprite audits, three native rendered input configurations, 20 page layouts, 120 board tiles, 32 cauldron workflows, 72 decoration workflows and supporting checks. Inspected the opening, discovery and Forage captures. Fixed three documentation files containing isolated Windows-encoded punctuation, preserving their valid UTF-8 text and standardizing new writes explicitly to UTF-8.

Exported Android 0.1.4/code 5 and Windows 0.1.4. Exported EXE loads all 51 active textures from an empty working directory, and main scene/save/audio shutdown smoke exits cleanly. APK v2/v3 signatures, package/API/ARM architecture/VIBRATE-only permissions remain correct. Verified every active texture mapping/payload, exact current catalogue/notices, license payloads, excluded development paths and exact raw boot PNG in the APK. Catalogue comparison with the preserved 0.1.0 artifact allows only known artwork/text/slot/supporting-presentation differences; gameplay rules and stable IDs match. Domain/save source and schema are unchanged. Current hashes in BUILD_VERIFICATION.md. No ADB devices are attached, so no Android runtime/update/lifecycle claim.

Next: Android runtime feasibility using a suitable emulator or phone; remaining animation/audio polish; human art, enjoyment/pacing and new-player review; release identity/update verification. Illustration targets now have integrated candidates, with four decoration halos and final approvals still unresolved. No optional P2 systems, publication or release-complete claim.


## December 7, 2026 — Android runtime feasibility and QA update fixtures

Confirmed clean 1fefc73. Previous goal turn made progress: supporting art/startup/discovery integration, measured contrast correction and verified 0.1.4 packages. Continued the Android release gate. Read-only host checks report AMD Ryzen 3900X, firmware virtualization false and no active hypervisor; emulator accel-check returns 6, no usable driver. No phone was attached.

Downloaded official stable emulator 37.3.10, command-line tools and API35 default x86_64 system image into ignored task-local tools, with archive size/SHA-1 and safe extraction checks. Registered emulator metadata through SDK Manager and created an isolated 540×960 AVD. Modern SwiftShader/TCG attempts exited with native access violation; one-core host-graphics/Vulkan-off TCG remained alive but stopped consuming CPU before ADB became usable, with unresponsive console. Stopped that diagnosed stall explicitly. Retrieved archived stable emulator 35.4.9 through Google's official archive, verified its SHA-256 and tried software mode once; it also exited 0xC0000005. No guest app install or save occurred. Did not change firmware, Windows features, drivers or global PATH. Asked for a phone or accelerated test environment while independent polish remains available.

Added a separate x86_64 Android Emulator QA preset, leaving ARM versions/output artifacts untouched. Exported 0.1.4/code 5 QA and rebuilt 0.1.0/code 1 QA in an ignored detached 688ca68 worktree. A cold baseline font import ended unsuccessfully; verified font source hashes and unchanged import settings, reused matching same-engine imported font cache and completed import/export successfully. Both QA APKs verify with the existing debug signer and expected package/version/x86_64 ABI. Their catalogues match exact source revisions; baseline QA catalogue matches preserved original ARM baseline. Verified primary ARM APK hashes unchanged. No installed-update test is claimed. Exact fixture sizes/hashes and test boundaries are in ANDROID_QA.md.

Added repeatable bootstrap/revision checks and a foreground, task-local AVD launcher with a real hardware-acceleration guard. Bootstrap rerun correctly detects existing matching versions; PowerShell parser accepts the launcher and its preflight refuses this host. Post-guard create/start branch awaits supported hardware. No game scripts or domain/save content changed, so did not repeat previously passing desktop suite. Goal remains active; next available work is mandatory merge/craft animation and audio polish while Android hardware and human review remain pending.


## December 7, 2026 — Alpha 0.1.5 responsive magic and sound feedback

Confirmed clean 7ac62ad. Previous goal turn was progress: prepared verified ABI-specific update fixtures, diagnosed host runtime limitations and added a hardware preflight. Continued mandatory polish rather than waiting on unavailable hardware. Developer identified a 4 GB RAM / 64 GB storage phone, charging after inactivity, and will connect it with USB debugging when ready. Updated physical QA plans for memory/idle, real input, lifecycle and ARM update retention; no device result is inferred.

Added a separate MoonEffects presentation module with native stars/rings, short Dust badges, 0.12s destination fades and target-bound reveal/bounce tweens. No textures, domain state or persistence live in this module. Actions save before effects run. Generation tokens and scoped target lookup prevent stale layout callbacks and wrong-recipe art targeting; three concurrent groups are admitted, excess bursts dropped. Effects are passive to input and bypassed by reduced motion. Placement highlights on its card and once on the next Home visit. Rapid familiar taps replace the active bounce and return to the layout origin, fixing upward drift; layout resize cancels the interaction tween before resetting its baseline.

Early captures showed reward text overlapping HUD/milestone lines. Moved badges to the harvested tile or open dais corner with native dark backing. Enlarged the craft burst to read beyond the cup silhouette. Kept effects under 0.7 seconds and gameplay ungated. Discovery reveal remains immediately dismissible. Removed only the initial zero-reward milestone banner formatting; every milestone ID, count, Dust award, gameplay rule and save schema remains unchanged. Added distinct original placement/familiar synthesis and navigation cues; separate mute settings still apply.

Full tools/run_checks.ps1 -Render passes with no Godot errors: existing 44 gameplay/51 adversarial checks, full collection/decor reachability in 114 domain actions, separate-process restoration, 46 sprite audits, three input configurations, 20 destination layouts, 120 board tiles, 32 cauldron workflows, 72 decoration workflows and 44 supporting views/contrast checks. New rendered effects review passes 150 checks across four sizes: immediate saved action results, true touch passthrough, correct scoped origins, failed-action suppression, rapid-callback cancellation, actual +8/+25 awards without duplicate resources, immediate close/reduced-motion bypass, burst cap/expiry, stable familiar bounce and settled menus. Six original PCM cues pass distinct-format/duration/headroom, independent mute and shutdown checks. Inspected merge/craft/placement/reward/discovery captures. These numerical checks are not listening/enjoyment approval or physical performance evidence. Active image estimate stays 43.2 MiB; no GPU/phone memory profile yet.

Exported ARM Android, x86_64 QA and Windows 0.1.5; both APKs are code 6. Signatures v2/v3, package/API/ABI/VIBRATE-only manifest settings verify. Audited all 51 active texture mappings, compiled effects module, exact catalogue/notices/raw boot PNG and development exclusions in both APKs. Windows package loads all 51 textures and main scene/save/audio shutdown smoke exits cleanly from an empty directory. Source diff confirms game state/foraging/persistence unchanged; progression diff is notice formatting only. Original ARM baseline hash and ABI-only QA settings remain intact. Current hashes are in BUILD_VERIFICATION.md and ANDROID_QA.md. ADB still reports no devices. No push/publication or release-complete claim.

Next: remaining art/launcher-icon review and polish, human pacing/audio/new-player feedback, and physical Android acceptance once the phone is ready. Permanent release signing/update verification remains outstanding. Goal stays active; no optional P2 systems started.

## December 7, 2026 — Alpha 0.1.6 original launcher family

Continued from clean 00c5477 and read roadmap/log. User's 4 GB RAM / 64 GB storage phone remains a future physical target; no wait or new request for hardware. Finished the original native SVG crescent-and-rabbit launcher family in the darker Gothic palette: versioned 512px legacy source, 432px adaptive foreground/background and monochrome alpha-cutout layer. Kept the original emblem archived. Updated application/fallback and both Android preset bindings. No raster generation, domain, catalogue, economy, schema or persistence changes. Added four separately unapproved manifest rows (64 total).

Initial test script had type-inference parse errors on Image.duplicate; explicitly typed Image variables and reran. Imported SVGs pass 22 headless/23 rendered checks: 196×248px mark, all essential ink inside conservative safe circle, opaque full background, white-alpha monochrome and real eye holes. Inspected 18 native desktop previews at 48/64/96px with circle/squircle/rounded/themed approximations. Full headless regression suite, separate-process restoration and rendered first-loop/20-layout smoke pass. Existing unchanged 0.1.5 art/effects review evidence is retained, not represented as freshly rerun.

Exported ARM, x86_64 QA and Windows 0.1.6; Android code 7. Both APK signatures v2/v3, same debug certificate, expected API/ABI/VIBRATE-only manifest verify. New repeatable APK audit verifies application/adaptive resource references and all 20 density-specific PNG dimensions per APK. Both sets of highest-density adaptive pixels match SVG rasters (34 combined headless checks). Audited 52 active texture mappings, exact catalogue/personalization/notices/raw boot PNG and development exclusions in both APKs. Windows external package audit loads all 52 referenced textures and main/save/audio smoke exits cleanly from an empty directory. Original ARM baseline hash unchanged; current hashes recorded in BUILD_VERIFICATION/ANDROID_QA. ADB has no device. No launcher/device/memory/update success inferred. No push/publication; goal remains active.

Next: remaining candidate edge/composition polish and human art/audio/new-player/pacing feedback, with physical Android acceptance on the phone when connected. Permanent signing/update release gate remains open; no P2 systems started.

## December 7, 2026 — Alpha 0.1.7 compressed music playback correction

Revalidated clean 39a6fb1, roadmap/log and original requirements. Previous turn made progress: integrated/audited launcher family and committed 0.1.6. Continued independent audio validation while the identified phone charges. Runtime probe found QOA format 3, 32s at 22050Hz, 285560 compressed bytes. Audio manager incorrectly treated those bytes as PCM16, setting loop_end 142780 instead of 705600 decoded samples and repeating the first ~6.48s. Added endpoint regression, observed failure/exit 1 on the original implementation, then corrected loop_end using decoded duration × sample rate. No composition, sound asset, domain, save, catalogue or artwork changes.

Expanded audio test passes headless/native Windows and exported Windows package: seek into later section (~19.39s), pause stability, resume advancement, wrap at real endpoint and continued playback (~0.37s), plus existing six-cue format/headroom/uniqueness/mute/shutdown checks. All three 0.1.7 review exports succeed. Both APK signatures, same debug certificate, code 8/name 0.1.7, expected ABI/API/VIBRATE-only settings verify. Both contain current exact catalogue/personalization/notices/raw boot PNG, 52 texture mappings and compiled audio/imported track, with development paths excluded. Raw Git/worktree catalogue byte comparison initially failed due CRLF/LF; normalized text and parsed JSON match 39a6fb1. Windows package loads all 52 textures and main/save/audio smoke exits cleanly. Current artifact hashes recorded; unchanged systems retain previous broader test evidence rather than claiming fresh full-suite results.

Music still requires human composition/listening approval; these tests do not establish a seamless-sounding mix or Android playback/lifecycle behavior. Device testing and permanent signing/update acceptance remain open. Next: final soundtrack/ambient and candidate edge polish, human pacing/new-player feedback, and phone validation once connected. Goal active; no publication or P2 scope.

## December 7, 2026 — Alpha 0.1.8 original sanctuary waltz candidate

Confirmed clean 1af799a and read roadmap/log. Previous turn made progress fixing compressed music bounds; continued essential audio polish while the 4 GB / 64 GB phone remains unavailable. Composed original Moonlit Refuge v2: 80 seconds, 32 bars, 3/4 at 72 BPM, 285 explicit note events, minor-key A/A-variation/B/A-return, additive music box/organ/plucks/bass. Added standalone standard-library renderer and source auditor; no external samples or services. Circular accumulation retains finite releases and three quiet delay taps; starts near zero without a global fade. Retained v1 source/WAV unchanged, switched only audio path and title credit, updated provenance/manifest. Previewed WAV to developer, who answered “Continue with this musical direction.” Exact question/answer recorded as direction approval; final mix/device listening remains pending.

PCM source audit passes: 22050Hz mono16, 1764000 frames, peak −13.151dBFS, RMS −25.934dBFS, zero DC, join delta 59 vs ordinary step RMS 234.07, weakest one-second RMS −30.08dBFS. Imported QOA playback test passes headless/native/exported Windows: later section ~48.19s, pause/resume, full-track wrap ~0.28s, six cues, separate mute and clean shutdown. Native first loop and 20 layout views pass. Windows exported package loads 52 textures and main/save/audio smoke exits cleanly. All three 0.1.8 exports, Android code 9, have clean logs. Both APK signatures/same certificate, expected API/ABI/VIBRATE-only manifests, current catalogue/personalization/notices/raw boot PNG, 52 textures, both music imports and compiled audio verify. Current artifact sizes/hashes recorded. Domain/save/catalogue/art unchanged. ADB still lists no phone. Numerical join checks and direction feedback are not final loop listening, phone memory/performance or lifecycle acceptance. No publication; goal active.

Next: remaining art edge/composition cleanup, final soundtrack/mix review and human pacing/new-player feedback; physical Android validation and permanent signing/update gate once dependencies are ready. Continue independent work without waiting on charging hardware.

## December 7, 2026 — Native decoration alpha review and four design approvals

Confirmed clean aeecd5c and read roadmap/log. Previous turn made progress integrating the original sanctuary waltz with developer direction approval. Revisited the four decorations previously described as having faint broad halos. Used the imagegen skill and built-in image_gen for one non-destructive velvet cutout comparison; exact prompt/input/output disposition is in decoration_art_prompts.json. Did not select it after alpha inspection showed the original already composites cleanly. Source previews exposed colored RGB that is fully transparent: each original has approximately 0.50–0.68 million nonblack pixels under alpha zero. Earlier broad-glow diagnosis was too strong; corrected current documentation rather than altering valid originals.

Added a native rendered edge review over Midnight/Ivory/Moss/Amethyst backings. Fixed initial String type inference and label sizing in the review script. An initial cloud probe landed on the real top fabric; inspected its silhouette and moved that probe above the lobe. Final review passes 93 checks: decode/import/clear-solid coverage, 16 unique exterior alpha-zero probes, 64 rendered backing-color probes and exact capture dimensions. Visually inspected all 16 composites and found no broad exterior aura. This is scoped evidence, not proof of every antialiased pixel on every device.

Presented the native composites and asked explicitly about the four designs with phone readability separate. Developer answered “Approve these four designs.” Recorded exact question/answer and SHA-256 of curtain, velvet cushion, cloud pillow and patchwork rug in art_approvals.json; updated exactly those four manifest/status rows. Other art does not inherit approval. Re-ran actual in-game decoration review at four portrait sizes: 72 purchase/place/replace/visit/remove workflows and 148 captures, zero failures. Current logs are clean. Inspected current room views for the reviewed originals. No production source, asset, catalogue, save, version or package change; 0.1.8 artifacts/hashes remain current and were not rebuilt unnecessarily. Added edge review to future -Render wrapper. Phone readability and broader release gates remain open; goal active, no publication.

Next: remaining familiar/environment/ingredient/offering/decoration visual approval and any requested corrections; human progression/new-player review, final audio/device tests and permanent signing/update acceptance. Continue independent work while the phone becomes available.

## December 7, 2026 — Alpha 0.1.9 saved-readiness guidance and pacing review setup

Confirmed clean fce6229 and read roadmap/log/balancing. Previous turn made progress: native alpha review, corrected broad-halo diagnosis, four explicitly approved designs. Continued returning-player clarity. Found Home's small wish always navigated to Forage even with prepared offerings or a stocked pantry. Suggestions now prefer eligible prepared offerings, then pantry-ready recipes via domain can_craft, with catalogue order as tie-breaker. Home opens/focuses the matching altar/brew action; Forage reminders agree. Re-read live state on activation, ignore discovered/locked visitors and cancel stale focus by generation. Navigation never crafts/consumes/summons or shows false crafting feedback. No domain, catalogue, economy, save field, art or music change.

Asked about compressed pacing versus the original target. Developer chose “Play the current alpha before deciding.” Preserved byte-identical verified 0.1.8 Windows copy under build/review and provided its link; exact feedback/hash and optional observation prompts are in playtest_feedback.json/PLAYTEST_GUIDE.md. No actual human timing or enjoyment result claimed and no target redefinition or grind tuning. This copy remains distinct from ongoing exports.

Fixed initial app parse errors (focus indentation and visitor variable name). New guidance test initially referenced a nonexistent effects container and compared integer fixtures directly to JSON-loaded float values; corrected those harness assumptions. Final rendered review passes 99 checks/24 views across four sizes, including saved restoration, priority/ties, true button callbacks, visibility, no state mutation, all tiles, changed live state, stale navigation and completion. Inspected small-screen Home/Craft/Forage captures. Full tools/run_checks.ps1 -Render passes with clean logs, including 44 gameplay, 51 adversarial, full 114-action reachability, separate-process restoration, source/audio/icon/input, 20 page layouts, 120 tiles, 32 offering/72 decor workflows, 93 native edge checks, 44 supporting views/contrast and 150 effects checks.

Exported 0.1.9/code 10 ARM/x86_64 QA and Windows. Both APK signatures/same certificate, expected API/ABI/VIBRATE-only manifest, compiled app/audio/effects, active music, 52 textures, exact catalogue/personalization/notices/raw boot and development exclusions verify. External exported-Windows guidance review passes 75 headless and 99 native/24-view checks from an empty directory; first headless run reported a mixer resource at exit, fixed the external test teardown with a short stream-release wait. Final package guidance, 52-texture/version audit and main/save/audio startup smoke exit cleanly. No production audio change or new export was required for this test-only teardown correction. Current hashes recorded in BUILD_VERIFICATION/ANDROID_QA; baseline and stable review hashes unchanged. ADB lists no device. No publication; goal active. Next: human playtest observations/remaining art and mix approval, physical Android acceptance and permanent signing/update gate; independent development continues meanwhile.

## December 8, 2026 — Persistent GitHub workflow and provisional creative policy

Developer clarified that every art/audio/direction approval is provisional for development and integration, not final release acceptance. Routine creative iteration proceeds autonomously within the established aesthetic. Preserve replaceable sources, generators/parameters and documented dimensions/pivots/attachment/rendering conventions; music, ambience and SFX require separate controls. Ambience is not yet implemented and remains explicit next audio work. Exact historical feedback is retained but its interpretation must follow this global provisional policy.

Developer requested GitHub as the central source of truth, regular fetch/validated incremental commits/pushes, prefixed commit messages with bodies for substantial changes, preservation of parallel work, no force-push/history rewrite/destructive conflict resolution and no unauthorized main merge. Added persistent rules and the complete required documentation set to AGENTS.md, replacing the superseded no-push rule. Initial inspection found local main at ecd0879 with no remote. Connector could not see an installed repository; authenticated GitHub CLI identified Eren-Enou/Moonburrow, which the developer then explicitly supplied with main-push instructions. Configured origin, fetched and confirmed the remote was empty, then pushed the existing validated main history and set tracking. No merge/rewrite or source substitution occurred; local builds, caches and keys remain excluded. Grimoire silhouette work remains uncommitted on feat/grimoire-silhouettes while its validation and documentation finish. No release publication or physical Android claim.

## December 8, 2026 — Alpha 0.1.10 Grimoire silhouettes and replaceable creative sources

Continued the in-progress familiar review from clean ecd0879; earlier goal turn made progress on readiness guidance and a stable human pacing copy. Rendered a native eight-familiar design sheet with large/64px references using a source-only review tool. Developer answered “Approve all eight designs,” then clarified all current art/audio/direction approvals are provisional for development/integration and routine aesthetic decisions should be autonomous. Recorded exact responses with eight additional source hashes, relabeled the four earlier decoration records and audio direction as provisional, and made manifest regeneration check recorded source bytes. It tracks 65 assets including the new native shader. No further routine design signoffs requested.

New all-roster profile review initially passed metadata/state workflows but revealed the prior unknown-portrait modulation still exposed facial details. Added a shared #62516F CanvasItem alpha mask for unknown journal/profile images; found images remain unfiltered. No source art, catalogue, domain, economic or save changes. Pixel testing initially required exact-255 alpha neighborhoods, but imported painted interiors vary by 1–2 alpha codes and no five-probe neighborhoods met that condition. Inspected actual values and used >=99%-opaque interiors with filter margin. Final rendered review passes 1068 checks/64 found/unknown views across four sizes, including real page callbacks, full correct lore/hints, persisted NEW-marker clearing, readable scrolling/pinned closing and uniform visible mystery pixels. A controlled one-size recreation of the former modulation fails 16 flatness/visibility checks, proving the regression is detected. Source and actual exported-Windows profile runs pass with clean logs.

Added ART_DIRECTION.md/AUDIO_DIRECTION.md with palette, sources/import/display dimensions, center-pivot math, seven data-driven attachment boxes/z-order, baked-accessory limitations, alpha/render conventions, original score/cue generators, loop/level checks and provisional review policy. Independent ambience is explicitly required and still missing; documented it as the next audio slice rather than claiming a third control exists. Updated architecture, game design, content guidance, known issues and roadmap accordingly.

Current headless wrapper passes import/domain/progression/save/adversarial/art/input/audio/icon/process restoration. Re-ran first-loop/20-layout smoke and 150 effects checks. Broader unchanged art/guidance suites retain the complete preceding 0.1.9 -Render evidence. Exported ARM/x86_64 QA and Windows 0.1.10/code 11. Both APKs verify same debug certificate/v2/v3, expected API/ABI/VIBRATE-only manifest, exact shader/catalogue/notices/personalization/boot PNG, 52 texture maps, compiled app/UI and development exclusions. Windows package passes 1068 profile checks/64 views, 52-texture/version audit and main/save/audio smoke from an empty directory. Current hashes recorded; ADB still has no device. GitHub initial main sync and workflow instructions were separately committed/pushed as 8f52d79 on the feature branch; no main merge or release publication. Goal active. Next: implement independent ambience with backward-compatible save defaults, then continue real gameplay/Android evaluation and final release preparation.

After validation, pushed feature commit 4aea788 and verified its remote SHA. Interpreted the developer's supplied `git push -u origin main` setup command as authorization for this initial main synchronization. Fetched again, confirmed clean status and unchanged remote main, fast-forwarded local main to the tested feature history, then pushed and verified origin/main at 4aea788. No force-push, rewritten history or merge commit. The default branch now contains the persistent instructions and required direction documents. This initial authorization is not a standing exemption from the rule against unauthorized future main integration. Future coherent feature work should continue on branches with regular validated pushes; physical release acceptance remains open.

## December 8, 2026 — Alpha 0.1.11 soundscape and physical Android milestone

Continued on audio/independent-ambience after checking main/working tree/remotes and fetching. Paired the authorized Moto G over wireless ADB using the temporary code; discovered its separate connect endpoint through mDNS. No endpoints, unique IDs or codes are committed. Device is Android 13/API33, ARM64, 720×1600/280dpi, Mali-G57 MC2, 3748440KiB physical memory. No personal files/accounts/unrelated apps/global phone settings were inspected or changed. Added guarded dynamic-transport ADB tooling and an app-only memory/recent-frame-window probe. Godot exports initially stopped the ADB server; disabling the editor shutdown_adb_on_exit preference preserves it. The custom editor configuration invocation still has editor-only RID/ObjectDB exit warnings; normal exports/imports and final game checks are clean.

Installed baseline 0.1.10 natively and used real ADB touches for opening story/guide, Button forage→merge→store→craft→discovery, Crescent Mirror purchase/place/remove/replace and found/unknown Grimoire profiles. Preserved a mixed board, prepared Dreamcap Tea, Button, mirror, Dust and changed settings across force-stop. Actual Android Back unexpectedly terminated the old app: SceneTree quit_on_go_back remained true despite auto_accept_quit=false. Fixed the native go-back policy; six real Back events now close profiles, return Home, open/dismiss exit confirmation without process death or save mutation.

Added original deterministic 24s ambience source/generator and centralized path, independent third player/slider, shared decoded-duration loop handling and three-channel lifecycle cleanup. Fresh default is 0.25; old schema-1 saves missing it load at 0 without rewriting. Invalid present fields still fail. Physical same-signer install -r from 0.1.10/code11 to 0.1.11/code12 retained the exact semantic full main save. Native settings confirmed old music0.2/SFX0.55 and silent new ambience; setting ambience0.35 changed only that field. Home/resume retained PID/save. A 30-slot board rejected extra forage, allowed harvest/refill, then retained complete progress through force-stop/relaunch. No uninstall or data clear occurred.

Current headless wrapper passes, including 58 audio checks, 22 legacy-save compatibility checks, six Back checks and process restoration. Source native audio58/ambienceUI60 and exported Windows audio58/Back6/ambienceUI60/52-texture-version audit pass. Exported Windows first-loop/20-layout smoke also passes after fixing its test-only capture path from read-only res:// to user://; the initial attempt failed and its process was stopped. The current export logs and both APK signature/manifest/resource checks pass. Full unchanged art suites retain the earlier 0.1.9 rendered baseline rather than being misreported as rerun. The actual 600.875s physical one-familiar/full-board idle run took 21 samples in one process with exact save retention; PSS223070–230754KiB, first223070/last229451. Recent frame windows ranged82.668–86.513presentations/s with a worst sampled interval55.996ms on a nominal90Hz display. This is sampled idle evidence, not continuous tracing, input latency, a maximum-content benchmark or a leak-free guarantee.

Detailed sanitized results are in android_device_results.json and ANDROID_QA.md. Human listening/tactile/readability/enjoyment, full-content physical testing, radio-off testing and permanent-key release/update acceptance remain unverified. Approvals remain provisional. New personal direction v2/v3 and proposed bible v4 files appeared externally during testing; preserved without editing/staging. Next: finish the physical QA pipeline checkpoint, then read the proposed expansion specification against current release scope and plan small reversible work. Goal remains active; no release publication or main integration.

## December 8, 2026 — Physical eight-familiar collection checkpoint

Fetched/checkpointed audio/independent-ambience at0d7fc0b and continued on test/android-full-collection; preserved the three unrelated untracked personal design documents. Current paired Moto G remains authorized. Through actual ADB touches, used prepared Dreamcap Tea for Morel, then gathered/merged/stored all remaining ingredients and brewed/placed offerings for Hex, Wisp, Selene, Cinder, Velvet and Nyx. Tier-four Moonheart, all eight recipes/familiars and five milestones now exist in the phone save; final Nyx/collection rewards produced751Dust after earlier mirror purchase and1Dust harvest. No fixture/save injection, grants, data clear or uninstall. Actual Home screenshot shows all eight and completion message. This continuation is not a fresh-run human pacing measurement.

Added android_collection_probe.py: measured720×1600 Forage touch profile, recursive real merge/store route that reuses existing board items and safely stores spare tiles, separately observed brew/altar/decor coordinates, full semantic JSON verification after every saved action, app-only snapshots and stop-on-unexpected-result. It resolves transport dynamically through the existing authorized-device helper. Started decor purchase/place/removal checks. A repeated Star Lantern placement used an outdated coordinate after card resize; the verifier stopped on unchanged save, retaining both expectations and screenshot. This was a test-coordinate miss, not a successful placement or app data defect. Stop shell sequences on nonzero child exits.

During further scrolling, swipes across some content/buttons leave the list stationary, while the scrollbar moves. Reproduced via injected native touch events; source changes to event propagation are in progress and not yet physically verified. Next: complete targeted scrolling regression, rebuild and non-destructively update the eight-familiar device save, verify content swipes, then continue all-decor/profiles/lifecycle/performance QA. Goal active; no release approval or main merge.

## December 8, 2026 — Alpha 0.1.12 touch-scroll fix and full physical catalogue

Continued authorized physical QA and found card/button drags did not reach ScrollContainer, although the scrollbar moved. Source touch test reproduced it. Set eligible buttons/card panels/room/familiar portraits/settings toggles to PASS; retain sliders and modal blocking. Add 12-logical-pixel deadzone so small movement stays a tap. The initial tap expectation used tutorial 6 with no discovered familiar, causing legitimate tutorial recalculation; corrected the isolated fixture to a completed Button loop. Final 193 checks pass headless/native/exported Windows. Controlled old STOP policy fails 25; zero deadzone fails 11. Full -Render checkpoint passes with initial 151 cases; after portrait/toggle additions, final headless 193 and rerun 150 effects/60 ambience UI pass. A temporary PowerShell 5 checker misread a two-file boolean array and then a missing process exit code; corrected its log matching/cached handle, obtained native exit 0 and completed all three exports. These were local harness errors, not game failures.

Both APK signatures/manifests/resources and exported 52-texture/version/main smoke pass; hashes updated. Non-destructive 0.1.11→0.1.12 update retains all existing eight-familiar progress/settings. Actual button/card swipes now visibly scroll without save mutation; ordinary taps place/buy correctly. Completed all 18 purchase/placement workflows through observed native controls, including slot replacement; initial mirror and Star Lantern removal/re-placement also pass. 16 Dust remains, all 7 slots furnished, all 8 recipes/familiars and 5 milestones. A Terrarium tap from a pre-settled swipe screenshot missed safely with unchanged state; fresh coordinates succeeded after allowing inertia to settle. No grants, direct save writes, uninstall, clear or unrelated device operations.

Changed only reduced_motion to false via the real Settings toggle, force-stopped the complete collection and verified absence. The first verifier interpreted pidof exit 1 as a command failure; added a narrowly handled absent-process result, verified the saved checkpoint, launched a fresh process and confirmed full semantic retention, then Home/resume with the same PID. Activity timings 809 ms cold / 43 ms hot are not full readiness. Animated full-room 600 s probe is running and remains unverified at this commit. Developer confirmed a new permanent signing keystore is needed; prepare it privately with backup instructions, no secrets in Git/chat. Next: finish full-room result, all-profile/rapid-input/interruption checks and human/final-signature acceptance. No main merge or release publication; goal active.

## December 8, 2026 — Closed original Android cycle and protected baseline

Animated full-room run completed600.922s/21samples with8familiars,18owned decor,7occupied slots and reduced motion disabled; one PID and exact full save retained. PSS223521–233947KiB(first233947,last225755), RSS333344–341568KiB; recent frame windows84.508–89.279/s, worst44.810ms, not continuous/thermal or leak-free acceptance. Opened/captured/inspected all eight found profiles using actual journal buttons and Back; exact save assertions permit only each target's NEW acknowledgement. All unread markers cleared. A suspected leading-letter preview artifact was resolved by numerical matching of actual glyph pixels; no game font bug found. Final app-only save retained after own-app stop; no unrelated device data/settings touched.

Preserved hash-checked copies of the known-good debug APK/desktop build and inspected signed candidate under build/baselines/original-alpha-0.1.12 without overwriting a differing baseline. Added original_alpha_baseline.json/ORIGINAL_ALPHA_BASELINE.md. Committed game-only complete physical-v1 oracle and11-check load/backup/preservation/no-repeat-reward test; final headless suite passes. The tag baseline/original-alpha-0.1.12 will identify this implemented-original-feature checkpoint. Original final release acceptance remains open, especially human pacing/art/audio and permanent-signature device/update/backup gates; it is not represented as a completed Christmas release.

Developer supplied explicit expanded creative direction and requested a design-reconciliation milestone after this checkpoint. No Atelier, major rewrite or bulk asset production is begun. Read the supplied personal documents in full; prepare evidence-based contracts, prioritized scope, asset/migration/device acceptance plans and a proposed next /goal for review. Preserve source work and existing saves.

## December 8, 2026 — Private permanent signing identity and inspected candidate

Developer confirmed a new keystore is needed. Added release_signing.ps1 New/Verify/Backup/Build with outside-repository storage, current-user/SYSTEM ACL, random 192-bit password protected using Windows DPAPI, no plaintext password file, no overwrite/rotation, native output redaction and temporary environment restoration. RSA 3072/SHA256withRSA, 10950-day identity created; public fingerprint 83856845928e552d7c78774c54a3274b2573c647ab3eaa5b0fe7a1ccfc40140a. Public certificate/private-key access verified, including PowerShell 5/7. A native wrapper initially shadowed LASTEXITCODE when checking missing exit status; corrected explicit global automatic-variable handling and reverified, without changing any key material. Existing-key refusal/unchanged bytes, repository rejection, ACL and caller-environment sentinel checks pass. Decompressed candidate/log scans find no signing password or private-key files.

Built and audited a non-debuggable permanent 0.1.12/code 13 candidate, 66,047,621 bytes / SHA-256 6e9e222a89cfcacacf1bb6ca51abed192959663b8096906bbf44a82509f28763; v2/v3/new fingerprint/stable package/minimal permissions pass. Preserved first candidate; second final-wrapper export goes to separate signing-verification output, hash 2f96b907ee301288c7b7fffd0d6b6211fc0baf346c43a8995c913f8fe5a491de. No installation or publication. Current physical debug signer differs, so its complete progress remains untouched. Interactive portable backup, off-computer copy/recovery and permanent-signature device/update acceptance remain unverified. Documented commands/limits in RELEASE_SIGNING.md and synchronized build/release records. No major gameplay rewrite or asset batch; next work is the developer-requested expanded design reconciliation.


## December 8, 2026 — Expanded direction reconciled for roadmap review

Completed the requested foundation before expansion: closed the original physical cycle, fixed Back and touch-scroll defects, preserved known-good build copies and the complete phone-derived v1 oracle, pushed validated changes and verified annotated tag baseline/original-alpha-0.1.12 at 8dcbdb5. This is the implemented original alpha baseline, not final release acceptance. Permanent signing exists privately; portable backup/recovery and actual permanent-signature device/update acceptance remain pending. Main and existing phone progress are preserved.

Read supplied personal art direction v2/v3 and all of Bible v4 against game design, architecture, source, balancing, history and actual Android results. No standalone v1 was found. Preserved the complete canonical texts/index in ababeec on docs/expanded-design-reconciliation; original prefixed input files remain untouched locally. No personal reference art/photos or account research was imported. Generalized source briefs are in the existing public repository; visibility was not changed.

Prepared EXPANSION_RECONCILIATION.md and proposed ATELIER_CONTRACTS, SAVE_MIGRATION_PLAN, ASSET_PRODUCTION_PLAN, EXPANSION_ACCEPTANCE and NEXT_DEVELOPMENT_GOAL. Synchronized current design/architecture/roadmap, README, persistent AGENTS instructions, art/audio direction, manifest, balancing, decisions, release gates, known issues and actual QA/build records. Replaced stale current statements that the full-room probe/profile cycle was still running with completed evidence and explicit remaining limits; historical log entries remain chronological.

Autonomous recommendations: Atelier-first complete slice with two real bases, independent saved characters, free reversible customization, one normally earned reusable part, linked room display and one small cat behavior; conditional studio/activity/wardrobe content after human creative review. Keep authored IDs/rewards separate, preserve legacy room placements as one canonical map, add staged durable new commands and explicit source-byte-safe migration. Current art has baked accessories and no detachable layer library. Reported art-method preference remains a production suitability concern; provenance alone is not acceptance. Cockatiel candidate is high priority but gift enablement requires individual approval of actual art/motion/introduction; disabled/absent is the fallback. No major rewrite, schema bump, new runtime feature or content batch began.

Validation: 50 local Markdown links resolve; canonical complete texts/original hashes, baseline commit and all three preserved artifact sizes/hashes match. Catalogue/complete-v1 fixture/device evidence/approval data remain unchanged. Manifest retains 66 IDs/paths/approval statuses, generator compilation and identical regeneration pass, and Git whitespace check passes. An initial local byte comparison encountered checkout CRLF versus repository LF; normalized comparison fixed the harness, not data. These checks validate documentation/artifact consistency, not new gameplay. Runtime evidence stays scoped to the original alpha; no redundant re-export or new expanded test pass is claimed.

Next: developer reviews the concrete proposed roadmap and production route, then the substantial next /goal can begin within that reviewed scope. December 20 freeze, December 21–23 human/physical QA and December 24 preparation are protected. Several-hour meaningful play, final art/audio/haptics/readability, broader physical interruptions/thermal/offline and permanent-key recovery remain unverified. Broad game goal remains active; no main merge or gift publication.


## December 8, 2026 — Independent passive-input Android follow-up

Roadmap review remains pending; no major expansion implementation/content production started. Fetched/checked the synchronized docs branch, preserved the three untracked original source files and continued independent original-alpha QA on test/android-rapid-input. Dynamic wireless transport is ready and the stopped app's complete main save matches the protected checkpoint.

Added android_passive_input_probe.py with bounded observed tap plans, exact build/screen preflight, per-tap foreground/keyguard/bounds checks, phase-level complete-save/process assertions, app-PID log markers, lifecycle loops and a persistent visual-review gate. Its observed coordinate profile contains no device identifiers/endpoints. Nine host-only tests cover rejection/stop behavior without ADB; compilation and offline plan validation pass.

Two actual runs each completed 74 taps (50 navigation, 24 familiar interactions) and three Home/resume plus force-stop/restart cycles without changing full progress. The logged repeat captures all four process-chain logs before stops/finally, with no script/fatal markers. Tap-start intervals 0.203–0.547 s, phase medians 0.289–0.359 s; Activity times 778/806/806 ms are not full readiness. Twelve additional taps at underlying Morel/settings positions leave Button's modal open; Back returns to journal. Modal footer was deliberately avoided as a legitimate close action. Agent inspected all first-run endpoints, representative repeat endpoints and modal captures; no visible drift in those settled images, no human quality claim.

Caught an over-specific phase label: navigation ran after settling, so leave-during-feedback is renamed return-navigation in the tracked profile; historical raw labels are preserved and not treated as proof of live-animation interruption. Final own-app stop verifies absent process and byte-identical save. App-specific final modal log has no script/fatal marker. No save/resource injection, data clear/uninstall, device-wide changes, production source/assets or new APK export. Synchronized actual QA/build/plan/known-limit records. Simultaneous multitouch, broader economic-action/gesture bursts, lock/external interruptions, human audiovisual/play quality, thermal/offline and permanent-signature recovery/acceptance remain open. Expanded roadmap and next /goal remain for developer review; goal active, no main merge or gift publication.


## December 8, 2026 — Isolated permanent-key native release chain

Continued authorized original-alpha validation while expanded roadmap review remains pending. Fetched/status-checked and branched test/android-release-isolation from c42e37f; preserved three original untracked source documents. No Atelier/room/resident implementation or mass asset production began.

Added tracked-input staging with per-file provenance and a read-only QA entry, private-key BuildQA action, guarded isolated-package CLI and host safety coverage. Production project/presets/game code are unchanged. Fixed a transport boundary risk before installing QA: main's shared name prefix must not authorize the QA foreground. Only main/QA IDs are allowlisted; release QA cannot use run-as. Staging copies 262 production files, not private keys/source documents/test saves/caches. A separate label/package and feature gate keep the reporter out of normal exports.

Actual permanently signed non-debuggable ARM QA code 13 installs on the Moto G. Captured/inspected intro/guide; normal taps forage/merge/store/brew/altar discover Button and 25 Dust, then purchase/place mirror leaving 10. Code 13→14 install-r retains exact semantic and raw-file hashes. Back events, Home/resume and force-stop/restart retain state; final app-PID log has no script/fatal markers. Main complete save stays byte-identical throughout; final both-app absence verified. QA fixture remains installed for ongoing development. Full artifact hashes/commands/method limits are in ANDROID_RELEASE_QA.md and sanitized android_device_results.json.

The first fresh code-14 combined import/export crashed in Windows Godot (0xC0000005) during font import; preserved terminal failure stage/log, no failed APK installation. Separate import then export succeeds and is now explicit in BuildQA; root cause remains unresolved. A lifecycle assertion initially expected raw bytes across ordinary focus-loss saving; state hash stayed identical while numeric serialization changed bytes. Recorded that failure and narrowed lifecycle assertion appropriately; the actual update retains both hashes. Windows PowerShell 5 initially stopped on unittest's normal stderr; scoped capture/real exit-code handling corrected the wrapper.

Validation: 25 host-only tests (16 isolation/nine passive), staged/canonical imports and final full headless Godot wrapper pass, with no new full -Render claim. Normal Build regression exports a distinct inspected uninstalled main candidate; actual ZIP/project has no QA entry/feature, while both QA artifacts do. Three decompressed APKs/nine relevant logs contain no actual signing password/private signing filenames. Default production-version derivation, existing QA output refusal/unchanged hash and signing environment restoration pass. Known-good original artifacts/tag and main save remain intact. Added minor locked-recipe singular wording to known issues. Documentation/checklists distinguish isolated permanent-key acceptance from pending final shipping-package, portable recovery, human quality and expanded migration. No main merge or gift publication; broad goal remains active and roadmap review is still required.


## December 8, 2026 — Exact installed-package detection before main updates

During existing-UI polish, found that Android pm list packages uses a substring filter and now returns both main and QA. Whole-output equality therefore incorrectly treated the already-installed main as absent, skipping its pre-update snapshot/comparison. Added Device.installed() using exact line membership and reused it in both installers. No uninstall/clear or data repair. Twenty-six host tests pass, including combined main/QA output and false-prefix cases; an actual app-scoped device query detects both packages. Main has not yet been updated at this guard checkpoint; the subsequent UI patch remains in validation. Protected original artifacts and user source files are preserved.


## December 8, 2026 — Alpha 0.1.13 remaining-friend guidance

Roadmap review remains pending; continued small original-system polish without expansion architecture/content work. Reproduced one-familiar QA Morel profile asking for one friend already welcomed, plus singular wording. Unknown profiles now show an open offering route after their collection threshold is met; locked profiles/recipes show the actual remaining authored-familiar count with correct singular/plural. No identity reveal, discovery grant, reward, recipe, schema, art/audio or pacing change. Added partial-roster/zero-threshold coverage to the existing Grimoire review. Version 0.1.13, main Android code 14 and isolated QA code 15.

Preserved old main code 13 fixture and original baseline before exports. Final headless wrapper passes 26 host tests and all existing Godot checks; added 976 headless Grimoire checks, native and packaged Windows each pass 1136 checks over 72 profiles/four lock-card views. Targeted 32 offering workflows/20 UI layouts source checks, actual Windows 52-texture/version/main smoke and APK signature/manifest/feature audits pass. Debug/release-QA compiled app.gdc hashes match. No blanket full -Render or performance rerun is claimed.

Actual QA 14→15 update retains both file hashes; phone Morel/Hex and recipe remaining 1/2/6 captures confirm the fix without saved-state changes. Main 0.1.12/code 13→0.1.13/code 14 now takes its snapshot with the exact installed-package guard from f3c5752; full eight-familiar/eighteen-decor/seven-slot/16-Dust state survives update, found-profile Back/Home/resume and force-stop/relaunch. Final main bytes match the recorded original checksum; both apps stopped and checked app logs have no script/fatal marker. First post-install capture was still a splash; later actual found profile and full-room captures were inspected, not inferred from Activity completion. Current artifact hashes and precise limits are in BUILD_VERIFICATION.md/android_device_results.json.

Keep the original tagged baseline/source archives intact. The emulator artifact and prior uninstalled stable-package permanent candidates remain historical 0.1.12; current main/Windows and release-QA patch are .13. Final human/pacing/audio/haptic/readability, broader device/thermal/offline, portable signing recovery/shipping-package acceptance and expanded roadmap review remain open. No main merge, sensitive tribute enablement or gift publication; overall goal active.

Documentation/identity validation resolves 49 local links, verifies three preserved and three current artifacts, matches the QA stage to the actual UI source, and preserves catalogue/schema/approval data and all supplied source-archive hashes.


## December 8, 2026 — Expanded roadmap approved; agent-independent era

Developer explicitly reviewed/approved the seven expanded planning documents and instructed the connected Keeper's Atelier cycle, preserving original work and separate cockatiel/final-release approval. Counts are initial targets rather than ceilings; content growth follows validated systems/creative value without grind or schedule/compatibility shortcuts. Closed the roadmap-review gate in shared documentation; no repeated approval request is needed.

Started feat/keepers-atelier from c1f4128 after fetch/status inspection; preserved the three untracked supplied source files. Established CLAUDE.md, CURRENT_GOAL.md and AGENT_HANDOFF.md before substantial implementation. Added a shared OS-backed session holder/run/release protocol with agent/workspace capability checks, stale-owner rejection and outdated-main protection. ADB/build/test helpers require ownership; no device endpoint/identifier, key or pairing code enters tracked coordination documents. Infrastructure validation passes: 36 host-only tests, full existing headless Godot suite, actual cross-process denial, release/stale-capability and checkout-repair cases. Live authorized phone inspection retains the complete main save checksum; no new APK/runtime test is claimed for host-only changes. No Atelier/migration/resident runtime is claimed yet. Original-alpha tag/artifacts and complete phone saves remain protected.
