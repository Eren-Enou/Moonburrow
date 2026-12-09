# Additive facial proportion experiment

December 8, 2026. Following the ten-hairstyle checkpoint d303089, the developer reviewed these comparisons and **prefers Larger** as the continued facial direction: romanticized, expressive adult fantasy rather than strict realism or youthful anime exaggeration. Preserve Current, Balanced and Larger as options. This is provisional development direction, not final release approval. Nothing in this experiment replaces a head, existing part, default appearance, live catalogue or saved choice.

## Review

- [Labeled single changes and combinations](labeled-comparison.png): four base rows, seven columns. Current, taller eyes, stronger nose marks, fuller lips, localized shading, balanced combination, larger-eye combination.
- [Full-source facial details](facial-detail-review.png): current / balanced / larger, across all four unchanged heads. Cropped from actual 1024×1280 compositor outputs, not separately authored portraits.
- [Three eye treatments across four bases](labeled-eye-comparison.png): current/balanced pairs for almond, round and relaxed eyes. All 24 are shown.
- [Individual full-size composites](portraits/): twelve current/balanced/larger source-size results in row-major order; four bases × three presets.
- [Supported facial feature inventory](../FACIAL_FEATURE_INVENTORY.md): describes existing independently selectable controls and coupled details before any makeup expansion.

## Nine additional candidate parts

| Option | Preparation | Retained controls |
|---|---|---|
|Almond, round and relaxed taller eyes|104% width, 114% height about each existing iris anchor|Paired shape, independent left/right iris colors, original lids/details|
|Larger almond eyes|106% width, 122% height|Same anchors/colors; deliberately stronger comparison, not a new default|
|Defined soft and broader-soft noses|125% source alpha, clamped|Original geometry and skin channel; visibility experiment, not a new nose painting|
|Fuller smile and calm lips|110% width, 112% height about the existing mouth anchor|Independent lip color, original source paint/expression|
|Localized painted planes|Two small original image-generated peach/mauve cheek glazes, 20% source alpha|Optional existing markings slot; cannot stack with freckles/blush/moles|

Source-pixel scaling is controlled asset preparation, not a runtime slider or a claim of nine new hand-painted expressions. Original generated paintings and all exact preparation parameters are preserved. The new glaze's original, prompt, hash and provenance are recorded in parameters.json and the central prompt archive. No private photographs or artwork were used.

## Assessment

The restrained combined version gives the eyes and mouth more presence while preserving the adult feminine anatomical family. The larger-eye comparison remains plausible, but moves toward a more overt anime treatment and should remain an option rather than become universal. The round eye treatment is already open; it benefits less from further enlargement than the relaxed eye treatment. All heads retain their existing outline and expression compatibility.

Nose improvement is deliberately modest: this strengthens existing bridge/underside marks. It does not resolve every flat plane or introduce a more fully painted nose tip. If more definition is desired after review, the useful next step is a small additional authored nose treatment, not another head redesign. The cheek glaze is subtle and warm; its fixed pigment may be less useful on saturated fantasy skin. It is not an independent universal contour/blush system.

Larger features help proportion, but do not create a broader expression vocabulary by themselves. Existing lip/fullness and eyeliner/eye-shape coupling should be reviewed before producing many makeup pieces. No existing anatomical or cosmetic options were removed, no default changed, no compatibility restrictions added.

## Actual evidence and limits

- Shared pack validation: 35 checks passed; source manifest: 163 layers, zero source-contract failures.
- Experiment catalogue: 510 valid recipes, zero failures. This includes copied production stress sections; it does not mean 510 independently designed proportion comparisons.
- 28 controlled comparisons and 24 eye/base comparisons rendered by the unchanged shared CPU compositor. Twelve source-size results rendered through the same composition path with solid hair.
- final-audit.json checks all 163 layer hashes/frames and exact grayscale on 96 recolorable contributions.
- preservation.json and final-audit.json confirm all 1,837 existing historical/current asset files and relevant production catalogues stayed byte-identical, including all four heads and their anchors. Separate new files/IDs live under proportion-experiment and this directory.

This is desktop source/CPU evidence. No live option registration, runtime UI, GPU shader, Android rendering, human phone readability or final release acceptance is claimed. The developer has now authorized a subsequent bounded nose/lip/shading/independent-makeup phase, after this review package and regressions are completed. Existing approved assets should be reused. Presets are recorded separately in approved-presets.json; availability in the shipping UI remains app integration work.
