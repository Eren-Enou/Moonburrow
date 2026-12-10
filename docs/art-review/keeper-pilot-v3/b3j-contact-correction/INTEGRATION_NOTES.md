# B3j integration handoff — art/data correction

Development candidate, not final-release artwork approval. Use this correction instead of B3i eye masks when staging an approved cosmetic package. Do not replace live content with the experimental catalog. No application changes or merge were performed by Codex.

## Required ordering

| Layer | Order |
|---|---:|
| Existing eye skin/lid | 69 |
| Eyeshadow | **69.2** |
| Eyeliner | **69.4** |
| Additional lashes | **69.6** |
| Existing fixed eye paint, lid/lashes, upper iris/pupil | **70 — unchanged** |
| Existing tintable iris | **71 — unchanged** |

Both corrected masks **and** this numeric ordering are required. Copying masks while retaining B3i shadow71.5/liner72/lashes73 defeats the occlusion correction. The app branch's ART_COORDINATION.md allows numeric order0..1024; no schema, compositor, anchor, pivot or renderer extension is proposed. Explicit art-data staging and regression on Claude's branch remain necessary.

Use cosmetics-library.json for canonical definitions. Existing stable kinds/style IDs and per-eye art_by_eyes selection are retained. Blush/lipstick definitions are exactly unchanged. Each of the seven eye styles has nine full-frame1024×1280RGBA painted-mask derivatives,512×640logical copies and lossless longest-side512imports (actual409×512). Full-frame origin/pivot remains top-left; no runtime offsets or scale adjustments. References are centralized in the library/manifest; no new saved fields or ID retirement. Preserve original head, natural eye paint, hair, clothing, nose, lips and all Current/Balanced/Larger choices.

`review_before_orders` and `__before` aliases exist **only** in catalog.json/contact_review.gd to reproduce the old failure honestly. Never ship them. New canonical layers use the ordinary existing cosmetic contract. Protection PNGs are diagnostic masks, excluded from runtime manifest contributions. Historical340 plus new63 source entries yield403 manifest resources; deduplicate according to the staged app catalog, rather than shipping every historical experiment.

All sources are previous original generated pigment paintings. This pass uses numerical registration/alpha protection only; it makes no new image-generation, personal-reference or hand-painted-source claim. Existing prompts, receipts, unselected sources and prior art remain untouched. Recipes record source hashes, geometry and guard parameters. No per-character cosmetic special case or gender restriction was added.

Actual source/imported CPU tests and all-nine-eye comparisons are in REPORT.md. They do not prove shader blending, GPU filtering, Android layout/readability, phone performance or final artistic acceptance. After developer review, Claude should stage isolated app data using the existing save-safe cosmetics contract, verify exact makeup-off parity, all eye choices, dark/light colored pigment and resource imports, then run Android checks under its own device lease. No device/signing/save access was used here.
