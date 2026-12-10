# B3i — bounded expressive makeup refinement

December9,2026. Art-only candidate starting from bc04989 on art/keeper-pilot-v3. The experimental source checkpoint is5b00d3f. The bounded review package is complete; artistic approval is still pending. Final current evidence is checks.json, audit.json, rebuild-verification.json and DELIVERY_AUDIT.json; a running/failed file is not a completed result.

## Result and scope

This pass refines the existing seven eye styles. It does not add categories, replace the head system, repaint faces, change proportions or expand lips/noses. All prior heads, eye paintings, hair, clothing, skin palettes, feature definitions and appearance recipes remain unchanged. The same independent color/amount and eye-specific-mask architecture remains. All stable style IDs are retained.

Open [the offline review gallery](index.html). Dramatic wing and gothic fork now have deliberately stronger connected silhouettes. The fan has more lift and separation; smoky pigment is concentrated nearer the lid with a soft upward falloff. Classic remains byte-identical. Wispy geometry/alpha is exact, with a darker root value to anchor tint. Soft wash remains everyday makeup, with a diffuse connected field rather than a sharp extra arc.

The production-candidate export is cosmetics-library.json. It contains the same kinds and IDs as B3h; before aliases exist only in catalog.json for comparison. The review catalogue is not a drop-in application replacement. No live app, save, signing, shared renderer or device work occurred. Artistic/integration and final-release approval remain separate gates.

## Style decisions

| Style | Refinement |
|---|---|
| Classic wing | Original source, fit and colors retained. Actual before/after mobile equality is checked. |
| Dramatic wing | New original source edit plus contact-relative fitting: longer swept outer wing and thicker body. On Larger, source-alpha coverage2.15×B3h; full pair extent403×50→434×68source pixels. |
| Gothic fork | More legible negative space and a broader attached fork. On Larger, coverage2.03× and extent391×42→411×59. No floating decorative crease line. |
| Smoky outer V | New pigment source, source-derived connected coverage, stronger near-root density and distance-based upward falloff. On Larger, weighted coverage1.57×B3h. It is a diffuse lid/outer-corner treatment, not a colored lash silhouette. |
| Soft wash | Existing source reused with restrained density and a slightly broader diffuse field. Intentionally subtle; not another dramatic style. |
| Wispy lashes | Exact original alpha/silhouette. Darker source-value root joins tinted added strands to the original lid. |
| Dramatic fan | Original source edit with finer, separated tapered tips, greater lift and flare. Larger extent323×43→332×51. Greater height/separation is more relevant than its nearly unchanged total alpha area; it is not a filled wedge. |

Those metrics describe source pixels on one geometry, not a beauty or phone-readability score. Every supported eye is shown separately. Full intensity is intentionally theatrical; the light/medium controls remain available.

## Colored accents and painterly integration

The gallery isolates plum/teal liner, shadow and both lash treatments across all nine eyes. Liner is a smooth attached band/wing. Shadow has no strand spikes and fades through the lid region. Lash tint colors added strands rising from one dark contact root. The original eyes already contain natural lash/line ink; it remains in makeup-off and is not silently repainted. Tint is an extension treatment, not a claim that every baked natural lash pixel changes color.

Two source-value choices support clarity without new runtime fields: lash roots ramp from gray.10at contact to.50three source pixels above; shadow coverage uses neutral gray127even where feathering expands alpha, preventing black transparent-border contamination. Shadows bind to the existing eye contour and are clipped above the opening. Alpha fades and grayscale pigment follow the existing shared ramp/blend behavior.

The first stronger shadow produced an isolated peak and the first fan was too webbed/curled. Those attempts and source prompts remain in history/ and source-receipts.json. An isolated falloff study selected the current near-lid gradient; its source-derived distance attenuation and all parameters are in recipes.json. It changes cosmetic coverage, never the underlying eye geometry. The full gallery is refreshed after that correction; historical checks-before-falloff.json is not the current result.

## Review evidence

| Artifact | Cases / purpose |
|---|---|
| *_b3h-large.png |252cells: seven styles × nine eyes × off/.35/.65/1, at604×240native eye crops. |
| dramatic-comparison.png | Four dramatic treatments on Larger: off/B3h/B3i, same facial paint, color and full amount. |
| before-after-large.png |36cells: those four treatments on Larger, taller-round and taller-relaxed eyes. |
| skin-*-large.png |84cases: all seven styles, six natural/fantasy skins and medium/full amount. Same selected pigment across tones; no favorable-only hue substitution. |
| accents-*-large.png |72isolated colored-role cases on every eye, including both lash silhouettes. |
| mobile-comparison.png / mobile-*.png |21literal188×235whole-frame images, off/B3h/B3i at.85. Actual imported Texture2D pixels composed on desktop. |
| curated-large.png | Four existing natural/romantic/gothic/alternative recipes with only the revised cosmetics library. |
| unfiltered-large.png | Exact same24valid B3h seeded appearances, in order, without beauty rejection. |

Large originals and smaller overview sheets are linked together. The mobile target comes from the preserved B3h MOBILE_SIZE_REFERENCE.md; it is nominal output at the documented display dimensions, not an Android screenshot, measured current widget or human phone-comfort verdict. Browser zoom/OS scaling can change physical presentation.

## Actual checks and limits

Source audit:3,798checks pass, including126paired eye/style contacts, no deep opening intrusion, registered grayscale frames/current hashes, exact classic art and wispy alpha, unchanged base/part/default/appearance definitions and3,085preserved prior art/review files. Shared pack checks35and the reused B3h contract/import suite773pass. The same existing-contract suite name appears in logs because its implementation is unchanged.

The complete capture froze every source/catalogue/renderer input before/after. Repeat preparation reproduced all344registered outputs/metadata byte-for-byte;114new import metadata files match lossless/no-mipmap/512-cap/detect_3d=0settings. The complete delivery audit passes3,745checks, including current hashes, every required case/image, offline links, literal mobile dimensions and stable exported IDs. Every style differs from makeup off in the imported-input mobile eye pixels; classic before/after is identical. Pixel differences are technical evidence, not proof of human discernibility.

Visual inspection covered all revised dramatic style/eye matrices, the soft-wash matrix, colored lash roles, complexion sheets and literal mobile-size comparisons. Large native sheets remain linked alongside overviews. Bold wings read most clearly at the small target; subtle wash/root refinements deliberately have much smaller visual differences.

No broader game-domain implementation changed, so this is not a claim about Claude's latest gameplay branch or a new application host-suite run. GPU appearance, native Android readability, memory/performance, app save retention and human visual/play-quality assessment remain outside this desktop art pass. All previous source assets remain independently replaceable.

The bold wings are much more distinct at a glance. Smoky coverage is intentionally blended rather than another crisp wing; its silhouette is subtler at the smallest sizes. Fine lash tips and fork gaps still deserve human phone review after artistic approval. Dark/saturated pigments can be low contrast on deep or fantasy complexions; the sheets retain the identical swatch so those limitations remain visible. Independent coloration allows deliberate contrast choices; no undocumented automatic skin recolor or compatibility exclusion is introduced.

## Provenance and next gate

Four selected original built-in image_gen edits, two rejected fan sources, exact prompts/input roles and native originals are preserved. No personal photographs/art were used. Image generation exposed no reproducible seed/model version; deterministic preparation and the preserved sources are the reproducibility boundary. All numeric masks/registration recipes and software environment are documented in HANDOFF.md. Random appearance selection uses the previous seed20261209; none of its24draws was replaced.

Stop at this bounded review. After developer approval, Claude can stage the selected library/resources using the existing independent cosmetic controls and schema-v5save contract. No new persistence migration is proposed here. Historical reused import metadata and the separate full-catalogue replacement gaps remain app-staging work; no main/app merge or live activation is authorized by a passing art audit.
