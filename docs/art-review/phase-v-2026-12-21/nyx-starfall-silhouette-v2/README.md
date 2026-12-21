# Nyx Ears and Lantern V2 silhouette review

December 21, 2026. Astra requested one further exploratory silhouette pass after reviewing V1 at `af835e4`. **V2 is not artistically approved and has an empty runtime allowlist.** Starfall, Cup, the B/C illumination recipe, three awakening groups and painterly trail treatment are preserved.

## Direct comparisons

| Decision | 363 px V1/V2 progression | 480 px V1/V2 progression | Original-size V2 completion | Technical recommendation |
|---|---|---|---|---|
| Ears | [Four stages](ears-v1-v2-four-stages-363.png) | [Four stages](ears-v1-v2-four-stages-480.png) | [Native proof](ears-completed-native.png) | **Prefer V2 for review.** Both ears are taller; the left is more slender and upright, the right leans outward, and the bottom connection is shallower. This reads closer to rabbit ears than V1 at both phone widths, although Eren should judge whether the completed contour still suggests a crown. |
| Lantern | [Four stages](lantern-v1-v2-four-stages-363.png) | [Four stages](lantern-v1-v2-four-stages-480.png) | [Native proof](lantern-completed-native.png) | **Prefer V2 for review.** The chamber is narrower and taller, roof peak is clearer, and the wide loop and central star remain. It reads less like a handbag or chest; Eren should confirm the final lantern character at actual phone size. |

Each sheet places **V1 left, V2 right** for unselected, awakening 1, awakening 2 and completed. Individual V2 native, 480 px and 363 px images are present for every stage. These are full-color CPU composites over the unchanged approved 1190 × 1322 Starfall source, not live application or Android captures.

## Measured changes and preservation

- Ears uses the same **11 visual nodes** and three group steps. The left ear's outer base span is 95 source px rather than 145; its tip rises from y=330 to 305. The right tip rises from y=345 to 315 and shifts 20 source px outward. The deepest lower contour moves from y=540 to 525. Nyx's line about the second ear leaning remains visually supported.
- Lantern uses the same **14 visual nodes** and three group steps. The outer chamber width goes from 360 to 290 source px (**19.4% narrower**); roof-side to bottom-center height goes from 140 to 160 (**14.3% taller**). The roof center is 15 source px higher. The arched handle remains wide, with the central illuminated star in the chamber.
- The painting's SHA-256 remains `0cbaeb02c92b0991a92705e97db4298fc30e05c94971210c2e209876536456cd`. All V1 files were unchanged by V2 generation. V2 uses the same restrained B unselected points, localized C awakened trails/stars and full C completion. No new stars, route identifiers, outcomes or production assets were adopted.
- Technical layers: `assets/art-prepared/nyx-starfall-silhouette-v2/manifest.json`. Exact top-left crop origins, dimensions, source coordinates, group edges, output hashes and draw order are recorded there. `v1-v2-comparisons.json` pins every comparison input and output hash.

`tools/phase5/validate_nyx_starfall_silhouette_v2.py` passed: Starfall and every V1 file unchanged; all V2 files byte-identical after regeneration; 14 alpha-tight registered crops with zero/partial alpha; 24 stage proofs, two V2 sheets and four V1/V2 sheets with intact image references. Final artistic approval, live Godot import, touch and Android checks remain separate.
