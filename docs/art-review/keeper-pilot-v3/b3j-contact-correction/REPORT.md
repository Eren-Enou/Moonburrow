# B3j — makeup contact and occlusion correction

December 9, 2026. Art-only correction on art/keeper-pilot-v3, source checkpoint0983afc. The developer's reported lines through eyes/lashes were real defects. The prior B3i contact checks gave insufficient confidence; this report supersedes that contact-readiness claim without rewriting historical evidence.

## Confirmed cause and correction

The previous detector inferred an opening from bright neutral whites plus tintable iris coverage. The original fixed eye layer also contains warm whites, the upper iris, pupil and natural lashes. Omitting those pixels let dark iris/pupil detail be selected as upper-lid ink. Fitted makeup roots consequently ran diagonally through the eye. Drawing shadow/liner/lashes above the original eye made those mistakes visible over its paint.

The corrected detector approaches dark upper ink from above, suppresses narrow natural lash tips and records raw/fitted contact traces. Existing pigment is warped to that exterior arch. Cosmetic roots overlap the natural lid rather than stopping above it; preserved eye paint supplies final occlusion. Shadow69.2, liner69.4 and lashes69.6 render after skin69 and before unchanged fixed eye70/iris71. This is an existing data-order contract, not a renderer or save-schema change. See INTEGRATION_NOTES.md: both masks and orders are necessary.

All seven eye styles are refitted for all nine existing eye geometries: 63 replaceable source masks, with the same stable IDs, independent colors and amounts. Original paintings, heads, eye sources, hair, clothing, noses, lips, palettes, facial presets and the 24 unfiltered random recipes remain unchanged. Blush/lipstick definitions are unchanged. No new image generation or personal references were used. Recipes preserve original source hashes and numerical parameters.

The first correction removed crossings but left visibly detached lash tips because roots stopped above solid ink. That unsuccessful study is retained as study-detached-roots.png. Extending roots into the preserved ink and narrowing the exterior aperture feather corrected that gap. No intensity reduction or new compatibility restriction hides a failing combination.

## Actual verification

| Evidence | Result |
|---|---|
| source-audit.json | 3,690 assertions pass; 3,476 historical asset/review files preserved |
| Entire protected aperture, all63 masks | Zero corrected alpha overlap; no deep-only margin or corner trimming |
| Historical negative control | 47,191 old overlapping pixels; every old style triggers the new aperture checks |
| Independent opaque eye/iris/lash pixel samples | All126 source/imported style-eye cases preserve original sampled pixels exactly; every historical case changes sampled pixels |
| occlusion-checks.json | 275 actual CPU compositing checks pass, including zero-amount restoration |
| Shared component contract | 35 checks pass |
| Existing cosmetic contract/import tests | 697 checks pass, including actual409×512 textures and all-eye resolution |
| Frozen capture | 419 cells across16 sheets; all579 recorded inputs unchanged during capture |
| Repeat preparation | All579 inputs reproduced byte-for-byte |
| DELIVERY_AUDIT.json | 1,223 checks pass, including capture hashes, stable exported IDs, import settings and gallery links |

The full protected aperture is derived from warm source colors, upper iris and a conservative filled body. It does not rely on the old incomplete opening/deep-intrusion criterion. Independent opaque-paint tests sample original fixed eye resources rather than the fitted mask curve. They validate source PNG and Godot Texture2D.get_image composition. Preserved antialiased edges intentionally blend with pigment behind them; they are not claimed to be opaque invariance samples. Corrected masks retain42–92% of pre-protection alpha mass, remaining nonempty and visibly distinct; tests do not pass by erasing makeup.

The gallery includes all189 off/before/corrected eye comparisons,72 independently colored role comparisons,21 preferred-Larger comparisons,21 imported whole-portrait comparisons, four existing curated looks as both face/imported-full previews, the same24 unfiltered seeded looks and84 original skin-palette recipes. Actual CPU capture counts/input hashes are recorded in checks.json and PNG.proof.json, rather than inferred from planned catalog entries. Full-size sheets are linked from index.html.

## Artistic assessment and limits

The corrected exterior contour follows the original eye arch. The fan now grows from the lid rather than cutting across iris/pupil; wispy lashes remain lighter. Classic/gothic liner and soft/smoky shadow remain distinct, independently recolorable additions. Dramatic liner deliberately remains bold; the correction does not tone down its source design. The natural painted lashes remain present when additional lashes are off.

Desktop visual inspection covered the preferred-Larger seven-style comparison and the all63 corrected overview, with full-size all-nine fan comparison. No combinations were removed from the review. This inspection is separate from the automated pixel assertions and is not developer artistic approval.

This pass addresses contact and occlusion, not catalogue expansion or a replacement for artistic review. The smoky outer-V silhouette and stronger wing proportions can still be judged stylistically. Very fine wisps, dark-on-dark pigment, and makeup color behind natural charcoal lashes need human phone assessment. Desktop/imported CPU evidence does not establish app shader/GPU filtering, Android layout/readability/performance or final release acceptance. No ADB/device/app/save/signing operation was performed. Existing whole-pack replacement-ID and historical import-normalization issues remain separate app-staging concerns.

Next: review the corrected comparisons, then have Claude stage approved resources and numeric orders on its application branch using the existing save-safe contract. Preserve existing assets and progress; do not merge the experimental art catalog wholesale or scale the catalogue before that review.
