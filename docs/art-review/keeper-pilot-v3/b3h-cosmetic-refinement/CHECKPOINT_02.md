# Phase2 checkpoint — painterly cohesion and skin-aware treatment

December9,2026. Phase1 was pushed at7e665ad. The full [developer brief](DEVELOPER_BRIEF.md) remains the active goal; this checkpoint does not finish Phase3 or the requested final mobile-size/curated/unfiltered review package. No final cosmetic or app integration approval is claimed.

## Artwork and rendering

The unapproved B3g feature atlas received a targeted original image_gen edit: matte lips and gentler nose paint, using the original Keeper only as a style reference. No head, eye, hair or garment was generated again. The new lips use a spatial pigment matte instead of stippled per-pixel B-G coverage. Their registered visual core widths match the original166/165/165px within the audit tolerance; mouth center remains512,790 source. Original sources, options, IDs and Current/Balanced/Larger recipes remain intact.

Nose iteration exposed a real modular problem: a solid painted skin patch can look pasted on even with a matching palette. The final candidate extracts signed value accents from the matte generated nose painting: neutral fill has no coverage, negative values carry the bridge/alar/underside form, and highlights are restrained. It uses ordinary grayscale skin tint and source-derived alpha, not a parametric nose outline or a face warp. The three original forms remain separately selectable, with optional refined variants. A separate generated “sparse nose” attempt returned filled tonal noses and was not selected; its original and exact prompt are retained and labeled honestly.

Skin tests also exposed fixed peach washes already present in the preserved base art. The optional review_skin_aware treatment derives grayscale alternatives for those eight washes, preserving their source coverage exactly, and tints them with the chosen skin color. New localized planes likewise follow skin rather than a fixed RGB pigment. The original default base contributions and source bytes remain unchanged. Current/Balanced/Larger stay available with legacy rendering; the new treatment is reversible in the art proof. It can be resolved offline into ordinary skin-channel contributions for an eventual approved export—no review-only flag needs to enter saved data.

See [large comparison gallery](polish/index.html), [all24adaptive head/skin examples](polish/adaptive-skin-overview.png), source-receipt/parameters/recipes in polish/, and the original/fallback assets in their existing directories. Each large comparison tile is an actual484×430source-pixel facial crop from the shared CPU composition plus isolated input adapter.

## Actual evidence

- Shared pack35checks,879valid recipes,1,002skin/polish adapter assertions; no failures.
- All48feature comparisons and48legacy/adaptive skin comparisons rendered across four heads. Skin cases: porcelain, olive, deep, blue, lilac, moss. Eye makeup is absent in the skin deck to isolate facial paint.
-2,540source/preservation/grain assertions pass. All2,139prior asset/catalogue files are unchanged. Existing parts/default/preset recipes are retained; bases gain only optional adaptive resource metadata.
- All eight derived head washes preserve original alpha coverage exactly. New local planes are grayscale skin-channel input, not fixed complexion pigment.
- Actual assembled lower-lip interior high-frequency residual ratios after/before:0.236,0.300,0.504. This supports reduced grain, not a universal beauty score; the side-by-side native-size images remain the artistic evidence.
- Repeat preparation reproduces227registered outputs/metadata files byte-for-byte on the documented Windows/Python/Godot environment. Original image generation itself has no exposed seed/model version and is not promised bit-reproducible.
- The final capture records every input hash and confirms no source/renderer changes during the run. This prevents mixing old/new assets in a long render. Fresh worktrees should run the documented build/audit chain; historical text-file hashes reflect the Windows generation environment/Git text normalization, while PNG hashes are authoritative asset bytes.

The earlier headless application host suite passed atbdae262. Current evidence concerns art/source/CPU/imported resources, not the latest parallel gameplay branch, GPU shading, physical Android or human phone comfort. Claude's device lease remains untouched.

## Coordination update

Claude's Dec9ART_COORDINATION.md confirms independent cosmetics/schema-v5 controls are already implemented with stand-ins, including art_by_eyes and per-mouth lipstick masks. Hair dye masks and draw-order reconciliation are implemented too. The [interface note](INTERFACE_REQUEST.md) records this update: use the existing contract for the eventual art library, not a competing saved format. The eye_variants/opacity_control/review_skin_aware fields here are isolated review inputs; no painted art was integrated into the live app. The developer's compatibility approval gate remains closed.

## Next work / internal gate

Source contact, zero-opacity parity, painterly lip grain and palette-aware shading now have direct tests and large render evidence. Inspection shows round/relaxed lids retaining their contour, matte lips with clearer forms, and removal of fixed-color cheek patches on deep/fantasy complexions. Noses read as softer form accents rather than inserted opaque skin pieces. Strong eye intensity remains deliberately bold, not a final production judgment.

This supports proceeding to the explicitly requested **bounded** distinct style exploration: classic/dramatic/gothic liner, soft/smoky shadow, wispy/dramatic lashes and natural/alternative lip colors. It does not authorize mass catalogue growth or app integration. Remaining deliverables include the distinct source designs, fitted masks for every supported eye, makeup-off/low-medium-high comparisons, literal mobile-size full-frame portraits, four intentional natural/romantic/gothic/alternative appearances and unfiltered technical stress results beside them. Finish these and audit the full brief before marking the B3h goal complete.

Reproduce under the art writer lease: polish/build_polish.py → polish/run_polish.py → polish/audit_polish.py → polish/verify_rebuild.py → polish/assemble_polish.py. All use the existing headless/Dummy Godot4.5.2 and Python3.12/Pillow13/numpy2.5 environment. Original sources/exact prompts are committed; caches and temporary render catalogues stay ignored.
