# Technical Artwork Preparation Phase II — December15,2026

**December17 publication addendum:** after the developer explicitly requested pushing the art fixes to the central repository,42 prepared PNGs/imports and their provenance/review materials were successfully published at [moonburrow-art commit791d27a](https://github.com/Eren-Enou/moonburrow-art/commit/791d27ac7ab18b345d513e40ec7f534dadd68bda) on `technical/codex-phase-ii`. All108 indexed files checked byte-for-byte; remote SHA confirmed; original-source trees unchanged. Historical failed-publication notes below remain a record of December15,not a current blocker. This publication does not change artistic approval or application integration.

The bounded technical preparation is delivered for review. **No application integration or final artistic acceptance is claimed.** Start with the [offline gallery](index.html), [42-texture sheet](candidate-contact-sheet.jpg), [exact integration allowlist](integration-manifest.json) and [Claude handoff](CLAUDE_HANDOFF.md). Old Button, Keeper, Hex and Velvet work remains intact.

## Source reconciliation

Artwork branch `art/technical-preparation-phase-ii` starts at `b55636efcace349ba7e462592da216f72e209742`; first source/preparation checkpoint `6e02270`. The app was inspected read-only through an isolated Git snapshot at `b6e9f0ca8b7d36a8e4ed44e717273eb26df2c180`. Claude's checkout/device were not used.

Persistent original artwork is [moonburrow-art](https://github.com/Eren-Enou/moonburrow-art), pinned to `b4ef7109b47a780e8b32f5ea19939dc84cc1e268`. [Reconciliation](central-reconciliation.json) covers372 inventory rows:347 published paths plus25 identical-source aliases. All56 earlier source checksums occur in this inventory; existing derivatives are reused. Local materialized sources have verified SHA256; reference/archive files not materialized are explicitly marked `bytes_verified_here: false`, rather than claiming all347 files were read. No history collection was copied into the game repository.

Full review/package checkpoint **92383f42d58e0a714be6616aea7fd156bdaef628** is pushed to the game-art branch. A proposed supplemental index publication in the central repository was rejected by automatic approval review without a specific reason. Its local technical/codex-phase-ii branch remains unchanged/unpublished; no central files or shared branches changed. The complete checksum mapping is already committed/pushed here in integration-manifest.json, linking persistent central sources to prepared exports and proof recipes. No successful central push is claimed.

The central README resolves the celestial ambiguity: Wisp/Nyx **H5 masters are approved**, old H4s archived; **FP2 supporting poses remain approved, FP3 remains review-only**. FP2's earlier forehead motifs may differ from H5. No silent motif harmonization or FP3 promotion occurred. Morel mature-garden review sources remain excluded. Source approval means artistic selection, not technical or application acceptance.

## Per-familiar result

| Familiar | Prepared or reused | Evidence and outstanding dependencies |
|---|---|---|
| Button | Three supporting character derivatives: BUTTON-01,02-V2,03. Existing table and approved existing-cup support package reused. | Genuine alpha; 512×640 registered frames, ground256,610. Seated pose retains lower stature. Actual app placement and phone optical scale remain unverified. No optional treats or other content added. |
| Morel | Two existing approved character poses,512×640. | No mature Dream Garden outcome exports; evolving garden gameplay/art spec still required. Existing garden base/prop sources remain source-only in this phase. |
| Wisp | Approved H5 master, approved FP2 pose, water backdrop and lantern. | Three source-derived lantern reflections at proposed left/centre/right positions; single reflection recipe reused. FP3 withheld. Developer must resolve whether FP2/H5 motif difference is acceptable for integration. Positions are proposals, not new saved IDs. |
| Selene | H4 master, FP2 pose, gallery backdrop and crescent prop. | Three gallery proofs: left only, paired, swapped. Two synthetic existing-compositor Keeper images fit arched interiors; painting outside masks is preserved. Actual saved-character display selection remains application work. |
| Cinder | H3 master, FP1 sleeping pose, window-seat backdrop and folded quilt. | Two quilt placements with independent shadows. Both are static composition proposals; no new furniture choices or gameplay rules. |
| Nyx | Approved H5 master, approved FP2 pose and night backdrop. | Two **diagnostic** constellation layouts, no approved constellation overlay texture found. NYX-03 is a reference gold-star object, not an approved star-field overlay. No reference pixels used in runtime exports; final constellation visuals/gameplay remain a dependency. FP3 withheld. |
| Hex | Prior finished preparation reused. Three bounded alternatives and concrete bench/effect registration. | New paw-fur, notebook reflow and ribbon falloff require review; see below. No production originals overwritten. |
| Velvet | Prior source/extraction reused;19 new current-contract derivatives, no new choices. | All72 combinations composed using current scene IDs/colors. Review framing bands, measured bridge placement and weakest dusty-rose/rose contrast; actual app/GPU/phone still pending. |

## Hex bounded solutions

**Paws:** only the exposed hind-sole areas were edited into fur. One image-generation crop/output, exact prompt, source checksum, native candidate and two feathered edit masks are retained in `art-source/familiar-phase-ii`. Native source alpha is exact and every pixel outside those masks is exact; subsequent inherited cleanup/downsampling is separately recorded. This is a new artistic candidate, not inherited source approval. The previous pad-bearing pose is untouched.

**Notebook:** the right-hand source leaf is reflowed to1280×1600 using a documented nine-slice mapping. Only original blank parchment fills the writing area; decorative bands move outside the existing safe field. Text field165,104,1008,1346; ink#33283f has first-percentile contrast8.77:1 and minimum7.40:1. Three measured desktop proofs cover a short name,40-character unbroken name and Cyrillic. These proofs use Pillow font metrics; **actual MoonNotebookPage wrapping, keyboard-created names, widget height and phone readability are not verified**. Its current fixed222px bench and unscaled text can still require UI adjustments independently of paper art. See [candidate transforms](hex-solutions.json).

**Workbench:** clean native1448×1086 is4:3. Proposed export space1280×960, not a stretched16:10 image. Stone centre675,650/frame320×240, ground local160,214→world675,744. Specimen centres405,582 and930,546/frame288×336; ground local144,316→405,730 and930,694. Flame origin144,90; moonwater144,30 above the cork; growth144,150. Effect rectangle60,50,1160,750. These are y-down pixel coordinates, centres unless explicitly local. Stone includes its cloth/cushion: no duplicate cloth. Preserve cork. Claude must reconcile renderer hard-coded effects and test animated extremes before adopting this data.

**Moon's Echo:** a28-source-pixel alpha falloff reduces the rectangular edge without inventing missing ribbon paint. Original source and interior alpha beyond the taper are preserved. This mitigates the boundary; it does not reconstruct lost detail. Exact crop/scale/position is recorded; same1024×384 component frame does not imply identical previous registration. Review in motion/against both light and dark backgrounds.

## Velvet review and current-contract adaptation

The newly implemented app scene requires1280×800 full-frame layers, grayscale multiply-tinted fabric and fixed-color trim. Previous prebaked colors cannot simply be substituted for that contract. Reused source mask pigments are factored with complementary alpha; eye openings stay genuinely transparent, embroidery stays untinted and six **existing** scene color values are used. No option/category/color IDs changed. All72 combinations remain visible, without suppressing the weaker results.

All three ornaments use128×128 local frames and the measured shared painted bridge at640,432. This corrects the earlier too-low prepared placement, but differs from the placeholder contract's640,320: **an explicit proposed anchor change**, not a silent renderer modification. Soft independent mask/ornament/invitation shadows are exported. Rose is broad/low, amethyst tall, pearl compact; natural optical differences remain. Dusty-rose fabric with silk rose remains the lowest-separation composition: readable at full size but subtle on small previews. It needs owner/phone judgment rather than an unsupported claim that the contrast issue is solved.

The untouched1280×720 backdrop sits at0,40 in an opaque1280×800 matte. Forty-pixel top/bottom bands require framing approval. The story's existing invitation is reused both as a full-frame picture and a small table overlay with its own shadow; extraction was not regenerated. Addition of that overlay is a composition candidate. [Scene fragment](velvet-scene-candidate.json) preserves existing narrative/reaction/choice data and changes only asset layers; it is **not activated**.

## Atelier consolidation gate

Six approved replacement paintings were not found in the checked central inventory or known inbox listing: `celestial_drape`, `mosswild_collar`, `back_prism`, `back_moss`, `ears_elf`, `mouth_fangs`. The app snapshot still references the old drawings. No substitute art, catalogue fragment or premature complete-replacement claim was produced. [Machine-readable readiness](atelier-readiness.json) retains all ten personal hairstyles,48 dye-mask paths, established fits, proportion definitions, retirements/IDs and corrected blush checksum. The earlier corrected blush is preserved; this phase does not activate it in Claude's app.

## Validation actually performed

- [3,469 passing checks](validation.json), including all2,991 historical image files unchanged against the previous Git checkpoint; exact reliable pigment/alpha preservation, genuine transparency, eye holes, grayscale fabrics, registration frames, stable scene choices and proof hashes.
- [42 exact RGBA Godot4.5.2 import readbacks](godot-check.json), with explicit lossless/unpremultiplied/full-resolution review settings and alpha-border fixing disabled. Notebook mipmaps enabled. These full-resolution settings are review settings, not a mobile texture-memory recommendation.
- Current app `MoonTales.validate_scenes()` and `scene_layers()` used for all72 synthetic in-memory Velvet cases in an isolated project. CPU source-over reconstruction agrees within6/255 channel rounding. No SaveStore/user progress writes and no domain/gameplay changes.
- [202 images reproduced byte-identically](reproducibility.json) by rerunning five recipes against pinned source bytes and retained generation output. No fresh image generation during reproduction.
-13 technical proofs and50 nominal mobile previews; three24-case Velvet sheets and the42-texture sheet visually inspected, with full-size spot checks for paws, gallery and quilt placement. This is desktop inspection, not complete human artistic acceptance.

Not performed: live app integration, GPU renderer screenshots, actual notebook widget wrapping, animated effect/contact stress tests, texture-memory profiling, APK building, Android/ADB actions, device saves, signing, human touch/audio/enjoyment testing. Existing baseline and production content remain unchanged. Review-source source bytes were preserved, not declared runtime-ready.

All42 uncompressed base RGBA images total118.09MiB before mipmaps/engine overhead. This is a byte-count estimate, **not measured runtime residency**. Nineteen Velvet adaptations use sparse full-frame images for the existing contract; load only needed resources, consider category-specific import caps and profile actual residency on the4GB phone. Do not preload the complete review bundle into every scene. Eighty-eight central inventory rows were locally checksum-verified; other source rows retain explicit verification flags.

## Next actions before December20

Review the three Hex candidates and Velvet's explicit framing/anchor decisions; choose H5/FP2 consistency policy. Claude can then integrate only the selected checked paths, reconcile registration with his latest code and perform real UI/GPU/Android validation. Keep Morel mature outcomes, FP3 and unapproved Nyx constellation art held. Obtain all six approved Atelier paintings, then create one complete compatibility-preserving candidate. No whole-branch merge, new gameplay scope or mass art production is proposed.
