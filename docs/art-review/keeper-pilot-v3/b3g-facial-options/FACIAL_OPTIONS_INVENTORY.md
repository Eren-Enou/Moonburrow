# Facial options — live, preserved candidate and B3g proof

Live v1 is still procedural/SVG; no painted catalogue switch occurred. The earlier [inventory](../b3f-production/FACIAL_FEATURE_INVENTORY.md) records the baseline and coupling. This table describes the separate B3g proof; counts of IDs are not counts of independently painted designs.

| Area | B3g selectable IDs / source variety | Independence and limits |
|---|---|---|
|Heads|4 existing B3f heads|Unchanged shape/layers/anchors. No geometry sliders.|
|Eyes|9 IDs:5 painted treatments +4 proportion variants|Paired eye shape, separate iris colors; lids/whites/natural lash ink remain part of eye painting.|
|Brows|3 paired shapes|Color follows hair_primary; no new brow controls.|
|Noses|7 IDs:2 previous sources +2 definition variants +3 new paintings|Skin color follows the existing channel. New source contours are modestly different frontal noses; angular shipped replacement remains missing.|
|Mouths|9 IDs:4 previous paintings +2 fuller variants +3 new paintings|Lip color independent; mouth expression/opening/fullness coupled to painting. New cupid/full/asymmetric shapes are additive. Fangs still missing.|
|Presets|Current, Balanced, Larger ×4heads|All12 preserved and rendered. Larger preferred, others remain options. No live default switch.|
|Markings|Existing freckles/blush/beauty-mark IDs +localized glaze|Original one-slot alternatives preserved. The separate shading/blush proof slots can coexist with freckles.|
|Localized shading|1 reused glaze in an independent proof slot|Fixed warm pigment; not a universal skin-aware contour system.|
|Eyeliner|1 new paired painting,3 source-alpha levels +off|Independently colored/selected in proof; needs round-eye contour refinement. Existing baked liner treatment remains an optional eye painting, not removable makeup.|
|Eyeshadow|1 paired pigment painting,3 levels +off|Independent color/selection. No glitter/finish catalogue.|
|Lash additions|1 paired source,3 levels +off|Independent tint/selection, not a lash-free replacement of existing eyes. Round-eye fit requires refinement.|
|Blush|1 reused painted glaze,3 levels +off|Independent proof color/selection, coexists with freckles and shading. Not three newly illustrated styles.|
|Lipstick|Pigment/color blend at3 levels +off|Follows selected mouth; proof records pigment/strength and derives the rendered lip color. No persistent live control or multiple finish assets yet.|

The isolated catalogue has four additional makeup color channels and five optional slots. Copying these defaults directly into v1 would reject old exact-key-count colors. [MAKEUP_INTERFACE.md](MAKEUP_INTERFACE.md) explains the migration/renderer/UI coordination needed. Current proof uses fixed alpha variants; a continuous intensity slider is not implemented. No Android or GPU acceptance is claimed.
