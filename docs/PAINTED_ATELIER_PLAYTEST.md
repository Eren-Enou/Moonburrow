# The painted Atelier playtest

**December 11, 2026.** Trial artwork in the playtest app only. The live game, its catalogue and its saves are unchanged. Nothing here is final art approval, and no person has played it yet.

**On the Moto G now:** Playtest 48, source `7159e0b` (47, `cbf2ac1`, before it; 48 adds the changes below). Open **Moonburrow Playtest**:
- **Painted Atelier**: a finished sanctuary with four Keepers and three outfits made before the paintings.
- **Painted Atelier, new player**: from the first scene, through choosing a first Keeper.

Both are unused. Each has its own save, and "trial art" is written at the top of the screen. *Fresh start* and *Established sanctuary* still show the present art.

![The chooser, hairstyles, makeup, a finished Keeper](art-review/keeper-painted/phone-editor.png)
![The sketchbook, Compare, Surprise me, a portrait at home](art-review/keeper-painted/phone-keepers.png)
![All fourteen hairstyles](art-review/keeper-painted/phone-hairstyles.png)

**December 21: the six old drawings are painted.** The developer painted Celestial drape, Mosswild collar, Prismatic daydream, Woodland dusk, Woodland ears and Playful fangs with ChatGPT on the paint templates ([KEEPER_ART_REQUESTS.md](KEEPER_ART_REQUESTS.md), section 3), and asked for them to be cut in. `tools/cut_developer_keeper_art.gd` cuts each painting into layers (`assets/keepers/pilot-v3/developer-b4/`). It repaints nothing; it only removes the template and moves the mouth into place. `tools/build_painted_candidate.py` puts them in the painted catalogue under the same IDs. No piece is "(old art)" any more. **In the project, ten of eleven acceptance criteria pass; C10 fails there only as it always has, because the game's own exports leave this art out** (section 2). The playtest package, which carries it, is checked by `tools/preflight.py` when it is built; no build has been made since. They were drawn on all four heads in several colours, with and without hair and lipstick (`tools/keeper_review_raster.gd`), but **not yet on the phone**: that needs a new playtest build, and the developer's yes to it. The developer's request is not final art approval, and the live switch still waits on section 5. Below, the December 11 account stands as it was, with the inventory and acceptance updated.

## In short

- **Every approved piece is in and can be used:** 74 of 74. Six of the pieces on offer are still the old drawings, named "(old art)".
- **Where it came from:** Codex's consolidated package has not arrived, locally or remotely. This was rebuilt from B3j (`47359be`) through Git, with each file checked against Codex's own hashes. The art branch was only read, and nothing was painted.
- **It is not ready to go live.** Ten of eleven acceptance criteria pass. C11 fails because of the six old drawings.
- **It runs well on the Moto G,** but uses more memory than the present art.

**After the developer's look (December 11, afternoon; in Playtest 48, checked on the phone).** Gathered coils left skin bare at the temples, and Curtain locks grew out of the forehead under higher hairlines. The app now places both so they fit every head and hairstyle, without changing the paintings. Five more brows, made from the three painted ones, give eight. The developer is generating new art for the old drawings and new brow shapes: [KEEPER_ART_REQUESTS.md](KEEPER_ART_REQUESTS.md), with templates to paint on.

## 1. Inventory

"Reached" means a test pressed the piece's own button in the real editor and the piece was drawn (`tests/painted_atelier_test.gd`; record in [access.json](art-review/keeper-painted/access.json)).

| | Approved in the brief | Imported | Reached and drawn in the editor | Old art standing in | Which |
|---|---|---|---|---|---|
| Heads | 4 | 4 | 4 | 0 | Oval, Rounded, Heart, Tapered |
| Complete hairstyles | 14 | 14 | 14 | 0 | Flowing waves; Gathered coils; Shaggy crop; Soft bob; Moonwater Waves; Copper Reverie; Rose Tousle; Velvet Sweep; Hearth Layers; Carnival Buns; Dreamtide Half-Up; Wildflower Shag; Ribbon Waves; Astral Cascade |
| Side locks | 1 | 1 | 1 | 0 | Curtain locks |
| Fringe | 1 | 1 | 1 | 0 | Blunt fringe |
| Eyes | 9 | 9 | 9 | 0 | Almond, delicate; Almond, balanced; Almond, larger; Round, delicate; Round, larger; Dreamy, delicate; Dreamy, larger; Soft gaze; Winged gaze |
| Noses | 7 | 7 | 7 | 0 | Soft, delicate; Soft, larger; Broad, delicate; Broad, larger; Straight; Rounded; Sculpted |
| Mouths | 9 | 9 | 9 | 0 | Smile, delicate; Smile, larger; Quiet, delicate; Quiet, larger; Open smile; Wry smile; Cupid bow; Full lips; Crooked smile · **painted by the developer (Dec 21):** Playful fangs |
| Brows | 3 | 3 | 3 | 0 | Soft arch; Straight brows; Quizzical brows · **and five drawn from them:** Fine arch, High arch, Fine straight, Full brows, Fine quizzical |
| Ears | 1 | 1 | 1 | 0 | Round ears · **painted by the developer:** Woodland ears |
| Markings | 2 | 2 | 2 | 0 | Scattered freckles; Beauty marks |
| Shading | 1 | 1 | 1 | 0 | Soft shading |
| Outfits | 3 | 3 | 3 | 0 | Hearth sweater; Midnight lace; Patchwork cardigan · **painted by the developer:** Celestial drape, Mosswild collar |
| Glasses | 1 | 1 | 1 | 0 | Round glasses |
| Earrings | 1 | 1 | 1 | 0 | Little hoops |
| Necklaces | 2 | 2 | 2 | 0 | Smoky pendant; Crescent keepsake |
| Hair clips | 1 | 1 | 1 | 0 | Antique moth clip |
| Fantasy features | 2 | 2 | 2 | 0 | Crescent horns; Mooncat ears |
| Chokers | 1 | 1 | 1 | 0 | Velvet choker |
| Backdrops | 2 | 2 | 2 | 0 | Plum paper; Candlelit sanctuary · **painted by the developer:** Prismatic daydream, Woodland dusk |
| Makeup styles | 9 | 9 | 9 | 0 | Eyeshadow · Smoky; Eyeshadow · Soft wash; Eyeliner · Classic wing; Eyeliner · Dramatic wing; Eyeliner · Gothic fork; Lashes · Wispy; Lashes · Dramatic fan; Blush · Soft blush; Lipstick · Lip colour |
| **Total** | **74** | **74** | **74** | **6** | |

The six the developer painted are counted apart from the 74 that were approved in the brief. Also in the editor: three proportions (Delicate, Balanced, **Larger by default**), four hair dyes (Solid, Split dye, Streaks, Ombré) on every hairstyle through 48 authored masks, and all 20 colours. Ownership is as in the present game: every painted piece is free except the Crescent keepsake, which is crafted once, and the colours and looks that are earned stay earned. Only the almond eyes were painted in three sizes. The other features with sizes have two, so for those Balanced and Larger look the same.

**Retired, as approved:** Side swept, Tousled fringe frame, Face-framing wisps, Little curl, Starlit cheeks, Crescent piercing (these draw nothing) and Angular nose (shows the soft nose). They are hidden from the menus. Keepers who wear them still load, unchanged.

**Left out, with reasons**

| Left on the art branch | Why |
|---|---|
| `nose_straight_b3g`, `nose_round_b3g`, `nose_sculpted_b3g`, `mouth_cupid_b3g`, `mouth_plush_b3g`, `mouth_asymmetric_b3g` | Unpolished first version; its polished form is included |
| `shading_local_b3g`, `localized_planes_exp` | Fixed warm shading, replaced by the shading that follows the skin |
| `rose_blush_b3` | Painted-on blush at one strength, replaced by the makeup library |
| `freckles_b3f` | A second copy of the freckles |
| `makeup_shadow_25_b3g`, `makeup_shadow_55_b3g`, `makeup_shadow_100_b3g`, `makeup_liner_25_b3g`, `makeup_liner_55_b3g`, `makeup_liner_100_b3g`, `makeup_lashes_25_b3g`, `makeup_lashes_55_b3g`, `makeup_lashes_100_b3g`, `makeup_blush_25_b3g`, `makeup_blush_55_b3g`, `makeup_blush_100_b3g`, `liner_contact_b3h`, `lashes_contact_b3h`, `shadow_contact_b3h`, `blush_soft_b3h` | Fixed-strength makeup prototype, replaced by the makeup library |

Older experiments, "before" copies, atlases and diagnostic pictures were not considered: the brief excludes them.

## 2. Acceptance

| | Result |
|---|---|
| C1 to C9: fields, IDs, saves, files, masks, looks, drawing, memory of one Keeper | **Pass.** C2 has 0 gaps; the heaviest Keeper takes 32.0 of 40 MiB |
| C10: exports ship exactly the art in use | **Pass** inside the playtest package. It fails in the project itself, on purpose: the game's own exports leave this art out |
| C11: no piece still borrows the older drawing | **Pass** since December 21: the developer's paintings replaced the six old drawings |
| **Verdict** | Expected to be **READY for the developer's approval review** inside the playtest package, confirmed at its next build; that is not approval, and not a live switch |

C11 is new and makes the check stricter; nothing was relaxed.

**One addition to the check (December 21), not a relaxation.** The playtest package carries the live game beside the painted Atelier, so the live game's own art (`pilot-v1`) ships in it and is in use. Until the old drawings were replaced, the painted catalogue used that folder itself, so this never showed. `tools/keeper_candidate_check.gd` now takes `--also-ships CATALOG`, the catalogue exported beside the candidate, whose art then counts as in use; `tools/preflight.py` passes the live catalogue when it checks the playtest package. Judging a live switch never passes it, so there C10 is exactly as strict as before. `tests/keeper_candidate_check_test.gd` covers both cases.

## 3. On the phone

Real taps and screenshots on the Moto G by Claude, with 46 and then 47 (the same candidate with one memory correction).

| | Result |
|---|---|
| Earlier Keepers and outfits | **Pass.** They load, draw painted and stay worn; an earlier outfit was worn by a new Keeper and saved as a new one |
| Face shapes and proportions | **Pass.** All 12 combinations |
| Hairstyles and dye | **Pass.** All 14 styles; the three mixed dyes on four of them |
| Eyes, mouths, makeup | **Pass.** Each kind and style of makeup, with its own colour and strength |
| Outfits, extras, backdrops | **Pass.** All five outfits and the extras and backdrop pages |
| Save, edit, duplicate, Undo, Redo, Compare, Cancel | **Pass.** Cancel asks first when something changed |
| Closed by force with a sketch open | **Pass.** The sketch was offered again, exactly as it was |
| Full-screen portrait; portrait hung at home | **Pass** |
| A new player's first Keeper | **Pass** |
| 46 to 47 as an update | **Pass.** All 14 Keepers kept. The main save is byte-identical and the QA app unchanged, both times |
| Errors in the log | None |

**Not checked on the phone:** "Save as a picture" with painted art, the S26 Ultra, dye on the other ten hairstyles, and each small extra one by one (a test did those). Nobody has judged whether it is enjoyable.

### Compared with the present art

| Memory (PSS, MiB, single samples) | Present art, 39 | Present art, 44 | Painted, 46 | **Painted, 47** |
|---|---|---|---|---|
| Home | 217 to 220 | 262 to 275 | 291 to 302 | **275** |
| Sketchbook | 264 | 298 | **435** with 13 Keepers | **303** with 14 |
| Editor, over repeated rounds of its pages | 268 to 283 | 282 to 296 | 324 to 329, level | **351, level** |
| Surprise me (four portraits at once) | | 320 | 371 | **417**, then 292 back in the sketchbook |

- **Found and corrected:** a sketchbook page held every layer of every Keeper on it. It now keeps one small picture of each. They look the same.
- **No leak:** memory stays level over repeated rounds and comes back down afterwards.
- **Frames:** taps in the editor had a worst frame of 22 to 45 ms in 46 and 11 to 56 ms in 47, with 95% within 11.3 ms and 86 to 89 frames a second. Present art: worst 34 ms (39), 45 ms (44).
- **Download:** 86.2 MB; 45 was 80.9 MB.

## 4. Remaining artwork

**Six paintings** (the brief, section 3, in its order). They clash plainly with the painted faces, and **three of a new player's four first looks use one or more of them**, as do 15 of the 22 ready-made looks. They shape the first impression.

| | Piece |
|---|---|
| 1 | Celestial drape |
| 2 | Prismatic daydream |
| 3 | Mosswild collar |
| 4 | Woodland dusk |
| 5 | Woodland ears |
| 6 | Playful fangs, with a lipstick mask |

**Corrections seen on the phone**, most visible first:
1. **Tiny holes in the paint of some eyes and mouths.** Without lipstick they show as pale dots along the lips; on the larger almond eyes, as a speckled ring in the whites. Both are in the source pictures. Pixels to look at, counted by a script (transparent with solid paint close by on both sides, so some may be meant):

   | Piece | Pixels | Piece | Pixels |
   |---|---|---|---|
   | `eyes_round` | 424 | `eyes_dreamy` | 219 |
   | `eyes_round_taller_exp` | 361 | `mouth_calm_fuller_exp` | 207 |
   | `eyes_soft` | 345 | `eyes_almond_taller_exp` | 192 |
   | `eyes_almond` | 278 | `eyes_dreamy_taller_exp` | 180 |
   | `eyes_liner_prod` | 235 | `mouth_calm` | 92 |
   | `eyes_almond_larger_exp` | 232 | `mouth_smile_fuller_exp` | 75 |
   | | | `mouth_smile` | 32 |

   The other mouths have two or fewer; noses and brows none.
2. **The four face shapes are nearly indistinguishable** once there is hair.
3. **Shaggy crop:** some locks always take the second hair colour, even with Solid dye; and a gap by the ear on the right shows the backdrop.
4. ~~**Gathered coils:** bare corners of skin beside the hairline at the temples.~~ Placed wider by the app (KEEPER_ART_REQUESTS.md, section 4), as is Curtain locks.
5. **Backdrop between jaw and hair** on the Heart and Tapered faces (Hearth Layers, Soft bob, Velvet Sweep). Known since December 9.
6. **The velvet choker floats** over the Patchwork cardigan.
7. **Light eyeshadow and blush barely show;** Smoky covers only the outer corner. The blush mask still has its stray mark.
8. "Plum paper" looks burgundy.

## 5. Before the live switch

1. ~~**Codex:** the six paintings~~ painted by the developer on December 21 and cut in; the first two corrections are still open.
2. **Codex's consolidated package**, if it comes, takes the place of this rebuilt one and passes every criterion, C11 included, with no old drawings. The rebuilt one now does.
3. **The developer looks at it on the phone** and approves the art, or says what must change. Worth deciding then: the face shapes (2 above) and whether the makeup strengths are right.
4. **The developer accepts the memory:** roughly 55 to 70 MiB more in the editor than the present art on this phone, and more for a moment in Surprise me. If that is too much, Surprise me can use small pictures as the sketchbook now does.
5. **The swap itself** (KEEPER_ART_INTEGRATION.md, section 8): the sharper copies for the S26 Ultra, the full suite, an update over a real save's copy, and a last look on the phone.
6. **The developer's explicit yes** to switching the live game.

The feature freeze is December 20. If the paintings are late, the game can ship with its present art and receive these as an update.

Rebuilding it: KEEPER_ART_INTEGRATION.md, section 9.
