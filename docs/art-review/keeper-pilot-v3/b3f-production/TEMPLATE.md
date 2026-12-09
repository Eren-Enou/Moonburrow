# B3f production template and reproduction

Continue the accepted four-head family; do not restart anatomy. Existing measured anchors/pose are inherited unchanged from ../b3f/TEMPLATE.md and assets/keepers/pilot-v3/b3f/templates/registration.json. The catalogue is the authoritative per-base anchor record. Source canvas 1024×1280, logical canvas 512×640, frontal shoulder-up pose, full-frame transparent registration. All layers share top-left origin and scale; pivot is the frame origin, not each opaque bounding box. Long locks may extend across shoulders without cropping the crown or bottom.

## Layering and recolor

Ascending: background0, rear hair10, garment back18, glasses arms19, body20, ears40, head50/soft ink51, front garment54, warmth58, optional blush59, experimental local planes62, eyes69–71, brows75, nose80, lips84/detail85, markings88, front jewelry95 (new keepsake95.3), contact98, hair100, horns120, clips130. Existing base IDs and anchors are unchanged. Candidate jewelry95 is accepted by the app's arbitrary-order contract; the older pipeline140/145/150 table still needs reconciliation, not an unannounced live renderer change.

Recolor channels remain skin, hair_primary, hair_secondary, eye_left, eye_right, cloth_primary, lip. Recolor layers are exact grayscale. Shared ramp/untinted detail retain painted value and line/embroidery/metal detail independently of chosen color. Source-RGB warmth is a separate replaceable contribution. Head polish strengthens values slightly; the later proportions experiment leaves all production files untouched.

Whole-hair source paintings are feature-free wigs generated against the approved registered head envelope. The source alpha and projected head silhouette divide rear/foreground regions: documented 121px dilation and 300/600/900px downward projection preserve inner long lengths above clothes. This is deterministic compositing preparation, not another drawn portrait. Contact is source-alpha-derived. Actual hair/head pixels are not warped to fit a different face. Shared front_parted and fringe_blunt are separate interchangeable pieces; whole wigs are still complete rear_hair choices, not a promise that all their front contributions are independently selectable.

## Dye mask contract

See HAIR_DYE_INTERFACE.md. Full-frame1024×1280 lossless opaque grayscale PNG, R0 primary / R1 secondary; same UV as hair, original hair alpha retains coverage. Source-painted split/streak/gradient guides follow each hairstyle's locks. Guide-only bounding-box registration may resize the numerical mask to the source hair envelope; this is not a hairstyle or face warp. Guide lighting is normalized using explicit extraction floors (.46 split/streak, .22 gradient). Review source/preview boundaries instead of treating this approximation as artist-perfect segmentation. Solid requires no mask. Optional dye_masks fields are art-proof-only until Claude integrates shader/import/validation support; old no-mask UV fallback is unchanged.

PNG import size_limit512 gives actual409×512 portrait/mask pixels. Numerical mask sampling must avoid source_color sRGB conversion. The CPU proof resizes masks to the exact source raster dimensions at fractional review scales, including the final row; mask_math_test.gd covers this previously found edge case. Imported-input evidence includes42 of48 masks (whole-hair patterns); six additional front/fringe masks currently have source checks only. Source/CPU tests do not establish GPU or Android acceptance.

## Organization / provenance

- assets/keepers/pilot-v3/production-v1/source: preserved generation originals, selected/rejected alternatives, exact prompts and provenance.json; no personal references.
- production-v1/<slot>: registered source components, corresponding logical/ exports; dye_masks/ stores numerical weights separately.
- This review directory: catalog.json (4bases/48parts), manifest.json (134 layers), mask_manifest.json (48 masks), recipes, reproducible scripts and evidence. All are candidates, not production approval.
- proportion-experiment asset subtree + proportions/ review subtree: nine additive feature options with their own catalogue/manifest/parameters; no default switch.
- B3f582fdbd and older v1/v2/B2/B3 files remain historical, independently recoverable. Current source reference is not a permission to alter them.

Use stable semantic snake_case IDs, descriptive source names and separate color/detail/contact contributions. Generated illustrations are original built-in image_gen outputs, with registration/masking/ramp conversion documented. Generation seed/model version were not exposed; do not claim the original generation is reproducible bit-for-bit. Preparation is deterministic from archived originals. No source is represented as hand painted, recipient artwork or a likeness. Preserve source/license/provenance distinctions when replacing later.

## Reproduction

Work only in Moonburrow-Art / art/keeper-pilot-v3; acquire tools/agent_session.py hold --agent codex first. Never request the device while Claude owns it. Prefix every command below with `python tools/agent_session.py run --agent codex --`:

1. `python docs/art-review/keeper-pilot-v3/b3f-production/build_pack.py` (preserved source originals; no new generation required).
2. `python tools/keeper_pack_review.py docs/art-review/keeper-pilot-v3/b3f-production/catalog.json docs/art-review/keeper-pilot-v3/b3f-production`.
3. `python docs/art-review/keeper-pilot-v3/b3f-production/run_checks.py` (recipes, CPU masks, unfiltered stress renders, source/continuity audit).
4. `python docs/art-review/keeper-pilot-v3/b3f-production/verify_rebuild.py` (186 selected outputs must remain byte-identical).
5. `python docs/art-review/keeper-pilot-v3/b3f-production/finish_review.py`, then `finish_renders.py`, then `finish_review.py` from the same directory (layouts, fixed-color/source/frame renders, final layouts/preservation).
6. Stage owned files, then `python docs/art-review/keeper-pilot-v3/b3f-production/run_regressions.py` (copied tracked application inputs, isolated user data, no ADB).

Godot4.5.2 standard is discovered beside the shared Git directory under .tools/godot; always headless/Dummy. Python3.12/Pillow13/numpy2.5 dependencies are in ignored .tools/art-work/v3/python. No engine binary, cache, credential or APK is committed. Shared source ingestion/ramp/composition code is unchanged; mask_review.gd is an isolated input/tint extension under art-owned docs.

proportions/build_experiment.py preserves existing files and reuses its committed original/central prompt when no ignored generation inbox exists. Do not regenerate a source merely to reproduce the review. Original extraction does not require uploading any personal material. Temporary full review catalogues are assembled under ignored .tools; only the fixed-color recipes are committed, avoiding repeated copies of the production catalogue.

Gallery generation uses Segoe UI installed on Windows; other fonts can change labels, never artwork. Source-size portraits are actual compositor outputs. Random baseline seed2026120804 stays frozen; additional hairstyle deck seed2026120805 is separately versioned and unfiltered. See additional-hair-recipes.json and audit.json for exact inventory/coverage. No shared tool, live asset catalogue, gameplay, save, signing or Android modification belongs in this art checkpoint.
