# B2 research checkpoint — superseded artistic target

The developer subsequently selected **Direction B: Stylized Painterly Characters**. Semi-realistic Phase A anatomy is no longer the strict production target. B2 is retained as research, not the approved direction and not a completed artistic acceptance claim. Continue with B3; do not expand these heads.

Preserved Phase A at57639ea and Phase B atd7887ed. Six new registered bald source studies were archived in a0b127b. Two isolated candidate profiles reconstruct those studies through real layers: contextual modular (69 layers,25 parts) and hybrid (57 layers,23 parts), each with two distinct identities and calm/amused expressions. Hair, outfits, accessories, complexions and iris colors remain separate. No full costumed portrait was used as a modular substitute.

The current results and probes are under modular/ and hybrid/: large1024×1280 cells,512×640 logical cells,128×160 thumbnails, room previews,16 customization recipes,8 mixed expressions, actual imported409×512 pixel composites and ramp-only ablations. Six cross-identity feature probes broaden compatibility only in a separate probe catalogue; primary family constraints were not silently promoted. render-evidence.json records140 valid recipes across the main and ablation profiles; feature-mix-evidence.json records the additional six.

Both shared pack checks pass with zero contract errors and38 replacement gaps. No live switch is safe. The unchanged full host suite passes (43 Python safety tests plus all requested Godot regressions) via the isolated B2 wrapper; see host-checks.json. B2 adds no physical Android/GPU evidence. Original B catalogue, layer bytes and comparison images are unchanged.

Useful findings for the new stylized direction:

- B's feature-free foundation and isolated nostril/eye/lip sources lacked much of the desired anatomy before recoloring. Context-bearing painted regions preserve volume better than isolated marks. Both new alternatives noticeably improve this technical weakness.
- Median-normalized texture values are not inverse-calibrated to the ramp's output luminance. In sampled cheek/forehead regions at reference RGB188,128,99, inverse encoding lowered luminance MAE from0.0678/0.0773 to0.0014/0.0015. This measures a CPU value response, not beauty, native shader parity or arbitrary-palette color fidelity. value-calibration.png and value-measurements.json preserve evidence.
- Neutral grayscale cannot encode independent spatial warm/cool variation. An amplified neutral-centered chroma overlay produced cyan bands and was rejected. Low-alpha actual authored RGB (capped16%) avoids those invented colors but introduces source-complexion bias. Light/dark sweeps are necessary.
- Modularity with broad soft context can approach the unified-face result for these mild expressions. Arbitrary feature mixing, extreme expressions and complexion-wide quality are not certified. Highlights can still look chalky on light skin, lips remain palette-sensitive, and the photographic/anatomical density is now off-target for B3.
- The hybrid fixture makes the nose slot optional **only in its own catalogue** because its anatomy is painted into the identity. It is not a drop-in production contract: shipped nose choices/wardrobe IDs must not be discarded. No runtime/schema or live slot rule was edited. No such adjustment is requested for the simpler B3 direction at this point.
- A small hair-matte contact shadow and uniform garment fit reduce floating contact/long exposed neck. True multi-depth shoulder draping is not proven.

Recipes: archive_sources.py, build_experiments.py, investigate_values.py, render_evidence.py, probe_feature_mix.py. Shared ingestion fit/clean is used through the previously documented typed art-only launcher. imported_review.gd overrides only input decoding and inherits the shared CPU compositor; actual Texture2D dimensions are409×512. The original four Phase A pictures remain references for atmosphere/fashion/personality, not mandatory facial anatomy.

Stop further B2 artistic refinement. Keep all assets candidate and isolated. Apply the value/mask lessons selectively to B3 rather than carrying forward a costly semi-realistic face system merely because it passed technical checks.
