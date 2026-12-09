# B3h bounded style candidate — art only

This directory is the current cosmetic library/review adapter. It does not activate artwork in the live application. The developer must approve cosmetic compatibility before Claude integrates it. Keep the original Pilot v1/v2 and all earlier raster catalogues intact.

## Source and catalogue

Seven genuine eye designs: classic/dramatic/gothic liner, soft/smoky shadow, wispy/dramatic lashes. Six selected designs have original B3h generated sources; the dramatic fan reuses B3g pigment through the immutable Phase1 fit. Soft blush reuses its original paint. Lip pigment reuses each selected mouth's own value/coverage. Colors and continuous amounts remain independent. Intensity is not counted as another design or stored as duplicate PNGs.

The final source inventory and exact built-in image_gen prompts are in source-receipts.json. Model version/seed were not exposed. No personal photographs or artwork were uploaded. Generated originals, including the rejected dense lash and filled-lid shadow attempt, are preserved under assets/keepers/pilot-v3/b3h-cosmetics/styles/source. A generic game-generated original is not a licensed external artist asset; final release acceptance remains outstanding.

Source preparation is deterministic given these originals: build_styles.py records per-eye registrations in fit-recipes.json. It creates54new full-frame1024×1280RGBA masks plus512×640logical copies. The existing nine dramatic-fan masks are reused, yielding63resolved eye-style resources. Imported longest side512 produces409×512Texture2D input. Colorable fields are grayscale and use the shared paint ramp. No head, eye, hair or garment source changes.

## Contact and material rules

The source contact envelope maps column-by-column to the measured painted lid of each of nine eye IDs. Source body fractions are authored registration parameters. Outside corners retain their designed wing shapes. Output bounds derive from source support, preventing the old fixed-window wing clipping. The review crop604×240contains the complete pigment union. Lid-body clipping protects the actual eye opening.

Fine wispy roots initially vanished after fitting. An11native-pixel max filter expands **source alpha**, retaining the generated root at the registered resolution; it does not draw a new parametric eyelid or alter eye paintings. New shadow alpha is feathered16native pixels before fitting. The original filled-lid shadow attempt produced unattractive triangular patches even after an isolated order study; it is archived, not selected. New pigment-only sources replace that unapproved material candidate. Shadow order71.5keeps its safe fitted coverage above preserved eye detail70/iris71and below liner72/lashes73. Phase1sources/catalogues remain unchanged.

contract_review.gd inherits the shared source raster, tint/ramp, hair-mask behavior and alpha blending. It resolves the app's existing cosmetics {kind:{style,color,amount}}, art_by_eyes and per-mouth masks. It applies color/opacity **per contribution**, never through an art-path-only override. The base mouth and lipstick may intentionally use the same PNG with different materials; none/zero and removal restore the original pixels. review_skin_aware is an isolated comparison/offline export flag, not a proposed saved field.

cosmetics-library.json uses the current app definition contract, but the larger review catalogue still contains historical/prototype slots and colors. It is not a drop-in shipping replacement. No live content, renderer, saves, signing or Android work is performed here. Existing12replacement gaps and unrelated hair-mask import metadata remain separate integration work.

## Reproduction and evidence

Acquire the art-worktree writer lease under codex, then run each command through python tools/agent_session.py run --agent codex --. Godot4.5.2must stay headless with Dummy audio. Python3.12uses existing ignored Pillow13/numpy2.5 dependencies loaded by the historical preparation helpers.

1. python docs/art-review/keeper-pilot-v3/b3h-cosmetic-refinement/styles/build_styles.py
2. python docs/art-review/keeper-pilot-v3/b3h-cosmetic-refinement/styles/audit_styles.py
3. python docs/art-review/keeper-pilot-v3/b3h-cosmetic-refinement/styles/run_styles.py
4. python docs/art-review/keeper-pilot-v3/b3h-cosmetic-refinement/styles/verify_rebuild.py
5. python docs/art-review/keeper-pilot-v3/b3h-cosmetic-refinement/styles/assemble_gallery.py

Do not edit renderer/catalogue/source inputs during capture; checks.json freezes their hashes. Rebuild verification checks capture hashes again. A historical Windows text hash may differ after Git line-ending normalization; rebuild in the documented environment before a fresh audit. PNG hashes are authoritative image bytes.

The source audit currently passes2,812checks including126left/right contact cases and2,200preserved prior asset files. The initial source-corrected preview passed35shared pack checks and544contract checks; extra invalid-color/removal checks were then added for the full run. Final capture evidence is checks.json, not this interim count. All252eye/style/intensity cells, makeup-off counterparts,24seeded unfiltered draws,24head/skin cases,12preserved proportion recipes and40lip/blush intensity cases are required before final review. No failed capture or old shadow sheet should be represented as the final deck.

Desktop CPU output and imported Texture2D pixels are identified separately. Nominal188×235editor previews derive from MOBILE_SIZE_REFERENCE.md, not a measured phone screenshot. GPU appearance, Android readability, tactile/audio quality and live save migration remain unverified by this art-only workstream.
