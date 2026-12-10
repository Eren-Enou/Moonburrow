# Keeper's Atelier: where the painted art stands

**December 9, 2026. Audit and plan only.** No branch was merged, the live catalogue and saves were not changed, and the art branch was only read.

**Compared:** app `feat/keepers-atelier` at `b368fcd`, art `art/keeper-pilot-v3` at `47359be` (B3j), and Playtest 38 on the Moto G.

## Summary

- **None of Codex's painted Keeper art is in the app.** Every Keeper a player can see still uses the first flat placeholder set (Pilot v1).
- **The app can already draw the painted art correctly.** In a throwaway copy, the app's own renderer matched Codex's four finished portraits almost exactly.
- **It cannot be switched on yet.** There is no clean production package, 12 pieces players can use today have no painted version, and the editor lacks a face-shape picker and picture choices.
- **No painted piece has final approval.** All 403 files in B3j's manifest are marked "candidate".
- **Recommendation:** approve a 61-piece package taken from B3j, ask Codex for one clean export of it plus five missing pieces, and prepare the editor meanwhile. Painted Keepers then go into the playtest app first.

## 1. What the app has today

The app uses `content/keeper_portraits.json` (Pilot v1): 1 head, 42 pieces, 20 colours, 4 hair dye patterns. Playtest 38 contains only this set. Screens from the phone:

![Sketchbook, Hair, Colours, Face](art-review/atelier-audit/phone-1.png)
![Outfit, Extras, Backdrop, Looks, Viewer](art-review/atelier-audit/phone-2.png)

| Area | What a player can choose |
|---|---|
| Hair | 4 back, 3 side locks, 3 fringes; solid, split, streaks or ombré dye in two colours |
| Face | 4 eyes, 4 expressions, 3 brows, 2 noses, 2 ears, 2 markings; separate left and right eye colours |
| Outfit and extras | 4 outfits, 2 fantasy features, one each of glasses, hair clip, earrings, choker, piercing; the keepsake necklace is earned |
| Backdrop | 3 |
| Looks | 22 authored looks, plus saved outfits |
| Makeup | **None.** The feature is built, but the live set has no makeup, so the section stays hidden. Stand-in samples appear only in the playtest "Art swap rehearsal" |
| Face shape | **None.** One head and no picker |

Not pictured: the Name tab, and the lower part of Extras and Looks.

## 2. What the art branch has

The branch holds 1,487 pictures (235 MB) across about ten stages of work. The latest, `docs/art-review/keeper-pilot-v3/b3j-contact-correction/`, has 4 heads, 87 pieces and a separate makeup library. Many of those are older attempts kept for comparison.

![Four painted looks, drawn by the app](art-review/atelier-audit/painted-looks.png)
![Every option in the proposed package, plus the old placeholders for missing pieces](art-review/atelier-audit/painted-options.png)

| Area | Art branch | Proposed for the package |
|---|---|---|
| Heads | oval, rounded, heart, tapered | all 4 |
| Proportions | Current, Balanced, Larger | all 3 |
| Eyes | 9 | 9 |
| Noses | 10 | 7 |
| Mouths | 12 | 9 |
| Brows | 3 | 3 |
| Hairstyles | 14, plus one side lock and one fringe | all |
| Hair dye | 48 painted masks for split, streaks and ombré | all |
| Skin | shading that follows any skin colour (B3h), older fixed warm shading | skin-following only |
| Outfits | knit, velvet and lace, patchwork cardigan | 3 |
| Accessories | glasses, hoops, 2 necklaces, clip, horns, cat ears, choker | 8 |
| Markings | 5 | 2 (freckles, beauty marks) |
| Backdrops | plum paper, sanctuary painting | 2 |
| Makeup | 2 shadows, 3 liners, 2 lashes, 1 blush, 1 lipstick, each with its own colour and strength | all, with B3j's placement |

![Makeup styles at full strength](art-review/atelier-audit/painted-makeup.png)

## 3. The gap

| Area | In the app | Only on the art branch | Missing from the painted set |
|---|---|---|---|
| Heads | 1 placeholder | 4 | none |
| Proportions | none | 3 presets | none |
| Eyes | 4 | 9 | none |
| Noses | 2 | 7 | `nose_angular` |
| Mouths | 4 | 9 | `mouth_fangs` |
| Brows | 3 | 3 repainted | none |
| Ears | 2 | 1 | `ears_elf` |
| Hair | 4 + 3 + 3 pieces | 14 whole hairstyles | `front_swept`, `front_short`, `fringe_wisps`, `fringe_curl` |
| Dye | calculated pattern | painted masks | none |
| Outfits | 4 | 3 | `mosswild_collar`, `celestial_drape` |
| Accessories | 8 | 8 | `crescent_piercing` |
| Markings | 2 | 2 | `star_marks` |
| Backdrops | 3 | 2 | `back_prism` |
| Makeup | built, no art | 9 styles in 5 kinds | none |

**The 12 missing pieces matter.** The game refuses to load a save that names a piece it doesn't know. With the painted set alone, the standard first Keeper and 13 of the 22 authored looks would break. That includes the free *Celestial* and *Moss wanderer* looks.

## 4. Dependencies and compatibility

### What the package is made of

B3j is not self-contained. The 61 pieces need 286 files from six packages:

| Package | Files | Supplies |
|---|---|---|
| `production-v1` | 133 | hair, outfits, accessories, the oval and rounded heads |
| `b3j-contact` | 63 | corrected eye makeup |
| `b3f` | 40 | the heart and tapered heads, more options |
| `proportion-experiment` | 28 | larger eyes, noses and mouths |
| `b3h-cosmetics` | 21 | lipstick, polished noses and mouths, skin shading |
| `facial-options-v1` | 1 | blush |

B3j's makeup pictures and their drawing order must travel together. Mixing in the B3h or B3i order brings back lines across the eyes.

### What to leave out

- The B2 and B3 sets, the first Pilot v3 files, B3i's makeup placement and all "before" copies.
- The fixed-strength makeup pieces from B3g. The makeup library replaces them.
- The three unpolished noses and three unpolished mouths. B3h has polished versions of each.
- Two older shading overlays, the painted-on rose blush, and a second copy of the freckles.

### Does the renderer support it?

**Yes.** I rebuilt the package in a throwaway copy and drew 107 Keepers with the app's renderer. All drew without errors. Against Codex's four finished portraits, at most 0.6% of pixels differed visibly, all along fine edges.

![Review picture, app renderer, difference times four](art-review/atelier-audit/renderer-parity.png)

Codex's review tool differs in three ways:
- It applies skin-following shading with code the app lacks. This can be baked into ordinary layers; the trial did so.
- It uses some extra review-only fields. They must be stripped from the production export.
- It scales pictures slightly differently, which causes the edge differences above.

**One app defect:** when two layers share the same drawing order, the winner depends on the order they were chosen. A separate side lock over a whole hairstyle came out differently in two drawings of the same Keeper. Codex should give such layers distinct orders, and the app should settle ties predictably.

### Player saves

- **No save change is needed if all 12 IDs stay in the catalogue.** New heads, pieces and makeup fit the current save format.
- An existing Keeper keeps every choice but is redrawn in the new style. That is a big visual change:

![Saved Keepers: today, with old pieces kept, with unpainted hair pieces hidden](art-review/atelier-audit/saved-keepers.png)

- **The old hair placeholders cannot be mixed with painted hair** (middle row). Their flat outlines sit on top of it.
- **Recommended:** keep every ID, but let retired pieces draw nothing and hide them from the menus (bottom row). All five test saves loaded this way in the trial. This replaces the save migration in KEEPER_ID_MIGRATION_PLAN.md.
- Older builds cannot open a save that uses new pieces, so rolling back after the switch needs the backup.
- The gift recipient's save and the main install contain no Keepers.

### Size and memory

| | Result |
|---|---|
| Added download size | about 4.6 MB |
| Layers in memory, most decorated existing look | about 33 MiB actual. The acceptance check reports 51 MiB against a limit of 40 because it assumes uncapped pictures |
| Layers in memory, every slot filled at once | about 38 MiB actual, painted pieces only |
| Sharper copies for the S26 Ultra viewer | not measured on a phone |

These are PC calculations from the imported files. The phone must confirm them.

### What the editor needs

The trial also ran in today's editor, unchanged:

![Today's editor with the painted package](art-review/atelier-audit/trial-in-todays-editor.png)

- **Choices are words only.** Fourteen hairstyles and nine similar eyes cannot be judged by name. The Face tab grows to about 4½ screens.
- There is no face-shape picker, no Current / Balanced / Larger choice, and no control for the shading layer.
- Names such as "Rounded approachable / proportion experiment" need player wording.
- "Surprise me" put a side lock over the whole hairstyle in 60 of 60 tries. It also ignores face shape and makeup.
- The small preview hides eye and nose differences. Face choices need a closer view.

### Art observations for Codex

- **Face shapes are very subtle:** under 1% of the portrait changes between them at phone size.

![Four face shapes, then three proportions](art-review/atelier-audit/face-shapes-and-proportions.png)

- **Backdrop shows beside narrow jaws.** On the heart and tapered faces, several hairstyles leave a thin strip between jaw and hair. The bob, Hearth Layers and Velvet Sweep show it most. It is in Codex's own Gothic portrait too.

![Backdrop beside the jaw](art-review/atelier-audit/jaw-gap.png)

- **The blush has a small stray mark** left of the nose.

![Stray blush mark](art-review/atelier-audit/blush-mark.png)

- **`back_moss` changes meaning:** today it is green "Woodland dusk"; the painting is a candlelit sanctuary. Looks that use it will change mood.
- Skin-following shading is cleaner on blue, green and violet skin than the fixed warm version:

![Fixed warm shading above, skin-following below](art-review/atelier-audit/skin-washes.png)

## 5. Proposed milestones

| | Milestone | Who | Done when |
|---|---|---|---|
| 0 | **Review and decide** (section 6) | Developer | Package contents and missing pieces are settled |
| 1 | **Production package** | Codex | One clean catalogue and manifest; the five priority pieces; the small fixes above; passes the acceptance check |
| 2 | **Editor preparation**, on today's art | Claude | Picture choices, closer face view, face-shape and proportion controls, clear names, better "Surprise me", hidden retired pieces, predictable layer ties |
| 3 | **Painted Keepers in the playtest app only** | Claude | All ten acceptance checks and the full test suite pass; the live game still uses Pilot v1 |
| 4 | **Android validation** | Claude, then the developer | See below |
| 5 | **Live switch** | Claude, after approval | Painted set live, placeholders left out of the build, decision recorded, backups kept |

Milestones 1 and 2 can run together. To meet the December 20 freeze, milestone 1 should arrive by about **December 14** and the live decision by about **December 18**. If it slips, the gift can ship with the current Atelier and receive the painted set as an update.

**Android validation on the Moto G, with the S26 Ultra when available:**
- Keepers, drafts and saved outfits made in Playtest 38 survive the update exactly.
- Every look, face shape, hairstyle, dye pattern and eye-and-makeup pairing draws correctly.
- Create, edit, undo, cancel, force-stop and recovery work; "Save as a picture" matches the Atelier.
- Memory, opening time and scrolling are measured with a full Sketchbook.
- Choices are readable and easy to tap at both screen sizes.
- The main installation and its save stay byte-identical.

## 6. Decisions for the developer

| | Decision | Recommendation |
|---|---|---|
| 1 | Approve the B3j faces, hair and makeup as the package to integrate? | Yes, as the integration candidate. Final approval comes after seeing it on the phone |
| 2 | Leave out the older duplicates in section 4? You asked for all facial options to be preserved | Yes. They stay on the art branch, and every shape remains in its polished form |
| 3 | The 12 missing pieces | Paint five: `celestial_drape`, `mosswild_collar`, `back_prism`, `ears_elf`, `mouth_fangs`. Retire seven by hiding them; saves keep loading. `nose_angular` would show the soft nose |
| 4 | Wait for those five, or start the playtest without them? | Start the playtest with the old versions of those five. Require the painted ones before the live switch |
| 5 | Default proportions | Larger, your stated preference, with Balanced and Current selectable |
| 6 | Keep the four subtle face shapes? | Yes for now, labelled clearly. Ask Codex to strengthen them later if they disappoint on the phone |
| 7 | `back_moss` becomes the candlelit sanctuary? | Give the sanctuary a new ID and repaint Woodland dusk. If that is too much art now, accept the change |
| 8 | Memory limit | Keep 40 MiB but count the real imported size, confirmed on the phone |

Nothing further starts until these are reviewed.

## 7. Request to Codex, once the decisions are made

**An integration-ready package is missing.** B3j has a catalogue, a manifest and a makeup library, but they contain review-only fields and older attempts. Needed:

1. One `catalog.json` with only the approved pieces and the makeup library included.
2. Skin-following shading baked into ordinary `ramp` layers on the `skin` channel. Remove `adaptive_art`, `review_skin_aware`, `eye_variants`, `opacity_control` and the four makeup prototype slots and colours.
3. Exactly the seven existing colour channels, all 20 existing palettes, and unchanged IDs.
4. Distinct orders for layers that can overlap: hairstyle front and side lock (both 100), their contact layers (98), and glasses, earrings, necklace and choker (95).
5. Import settings kept exact for the 48 dye masks (`detect_3d/compress_to=0`).
6. A manifest listing every shipped file with its hash and approval state, and nothing else.
7. Player-facing names for every piece.
8. The five missing pieces under their existing IDs.
9. The jaw gap and blush mark corrected, or noted as intended.

## How this was checked

- Acceptance check (`tools/keeper_candidate_check.gd`), trial package:

| Check | Painted only | Plus old versions of the 12 | Seven hidden, five old |
|---|---|---|---|
| Fields, structure, files (C1, C3, C4) | pass | pass | pass |
| Replaces everything live (C2) | **fail** | pass | **fail**: the check needs an approved way to retire hair pieces |
| The default and every look, 30 in all (C6) | **fail** | pass | pass |
| Five test saves (C7) | **fail** | pass | pass |
| Imports, drawing, exports (C5, C8, C10) | not run | pass | pass |
| Memory, as the check counts it (C9) | pass, 40.0 | **fail**, 51.3 | **fail**, 50.0 |

- The painted pictures here were drawn on a PC, not a phone. Only the two phone strips in section 1 come from the Moto G.
- The trial package lives outside the repository and is evidence, not a deliverable.
