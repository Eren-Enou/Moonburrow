# B3h — cosmetic compatibility and painterly refinement

December 9, 2026 · art/keeper-pilot-v3 · Moonburrow-Art only.

**Review candidate, not production-final approval.** The full developer brief is preserved in DEVELOPER_BRIEF.md. The application, its saves, shared renderer, signing and physical phone were not modified or controlled. Claude retains the application/device workstream.

The final capture completed with frozen inputs, repeat preparation reproduced all 292 registered outputs/metadata byte-for-byte, and the complete delivery audit passes **2,744 checks**. A running/failed evidence file must never be interpreted as a completed result.

## What changed

Eye cosmetics now use actual eye-specific pigment masks. The preparation measures each original eye's upper painted contact contour and nonlinearly maps the source pigment onto it. It preserves the original eye opening, iris and facial proportions. Designed wings remain intact outside the corners; output bounds derive from source support. One selected style automatically resolves the appropriate mask for all nine eye IDs. Four heads share the registration family; no character/gender restriction was introduced.

Facial cohesion was addressed before style expansion. Three refined lip materials use a spatial pigment matte with visibly reduced grain. Three nose variants use transparent source-value form accents rather than an opaque skin patch. Eight optional head-wash derivatives preserve original alpha and follow the selected skin color, as do the new localized planes. Existing head anatomy, hair, clothes and eye paintings were never regenerated. Original files and Current/Balanced/Larger recipes remain intact; Larger remains the preferred direction.

The bounded style set contains **seven distinct eye designs**: classic/dramatic/gothic liner, soft/smoky shadow and wispy/dramatic lashes. Six selected new source paintings produce 54 fitted masks; nine existing dramatic-fan masks are reused. Blush reuses its source. Lip pigment follows each selected mouth, with independent natural or alternative color and continuous amount. There are no low/medium/high texture copies or claims that color swatches are new designs.

Nine cosmetic-only lip masks also close tiny source-alpha gaps exposed by very dark lipstick on older mouths. New coverage stays within the original source-derived two-pixel neighborhood and retains original coverage/bounds. Filled crease pixels use a dark value. Original mouth PNGs and makeup-off output remain untouched; the three matte B3h mouths reuse their source directly. The before/after study is retained rather than hiding the original failed appearance.

## Review package

Open [the offline gallery](styles/index.html). Each large deck links its original-size image and every exact appearance is recorded in styles/catalog.json.

| Evidence | Contents |
|---|---|
| styles/curated-comparison.png | Natural, romantic, gothic and alternative appearances, makeup off versus selected cosmetics; actual 534×470 facial crops. |
| styles/*_b3h-large.png | Each of seven eye designs on all nine geometries at off/.35/.65/1; actual 604×240 crops. |
| styles/palette-large.png | Six natural/fantasy tones across all four heads, grouped for direct comparison. |
| styles/pigment-large.png | Natural rose/nude, dark plum and teal lips plus blush on six tones, at four amounts. |
| styles/lip-coverage-large.png | Actual original/refined dark-lip coverage on smile, fuller smile and fuller calm. |
| styles/proportions-large.png | All twelve original Current/Balanced/Larger recipes. |
| styles/unfiltered-large.png | All 24 valid seeded random results in generated order, without beauty rejection. |
| styles/curated-full-individual/ | Whole source-input portraits at 512×640. |
| styles/curated-imported-individual/ | Whole portraits composed from actual imported Texture2D pixels, separately labeled. |
| styles/mobile-*.png | Literal 188×235 whole-frame targets from imported-input captures; 128×160 thumbnails and 84×105 miniature fits are also retained. |
| polish/index.html | Full earlier nose/lip/material and original/adaptive skin comparisons across four heads. |

The mobile target derives from the current pinned preview dimensions and the documented Moto/viewport ratio; see MOBILE_SIZE_REFERENCE.md. It is **desktop output at nominal mobile pixel dimensions**, not an Android screenshot or a measured live layout. The 84×105 miniature is an illustrative fit, not a claim about a particular room-frame widget. Browser zoom/OS scaling may alter physical presentation.

## Honest artistic assessment

The corrected liner and lashes follow round, taller and relaxed eyes without the earlier floating/flattened contact problem. The classic flick, broad dramatic wing and forked gothic silhouette remain distinct. Wispy strands now survive source fitting and retain their root contact. Reused full fans are intentionally stronger; low/medium amounts usually suit the soft painterly face better than full theatrical makeup.

Shadow inspection revealed that correct numeric contact alone was insufficient: the first source created lumpy triangular pigment, partly occluded by preserved eye detail. A separate order study and new pigment-only soft/smoky sources corrected that presentation. Current shadow order71.5 sits above preserved eye detail and below liner/lashes, with fitted coverage protecting the opening. The rejected source/decks remain labeled history. The refined soft wash is narrow and restrained; smoky is broader and weighted outward. Their subtle differences can diminish at the smallest display sizes, which should be judged on the phone after approval.

The matte lips and source-value noses are more cohesive with the stylized eyes than the earlier photographic-looking skin inserts. Skin-tinted washes remove the fixed peach patches exposed by deep/fantasy palettes. This remains romanticized adult fantasy, not a promise of anatomical realism or identical beauty across every facial option.

The unfiltered distribution is structurally compatible but deliberately includes difficult colors and older feature shapes. Highly saturated or dark blush can look muddy, very round eyes can read younger than Larger, and full dark liner/fans can dominate relaxed eyes. These are visible styling/legacy limitations, not reasons to hide valid results or gender-lock options. The conspicuous dotted legacy lip crease was a technical mask issue and was corrected. No beauty score or universal aesthetic success is inferred from numerical checks. Makeup off retains natural lid/lash ink already baked into the original eye paintings.

## Actual validation

| Check | Evidence / scope |
|---|---|
| Phase1 contact foundation | 35 shared checks, 815 valid recipes, 503 adapter/import assertions and 2,519 source/preservation/contact assertions; all144eye/base/amount and27single-layer cases captured. CHECKPOINT_01.md. |
| Phase2 cohesion | 879 recipes, 1,002 adapter assertions, 2,540 source/preservation/grain checks;48feature and48skin comparisons.227registered outputs/metadata reproduced byte-for-byte. CHECKPOINT_02.md. |
| Current style source audit | **2,866 checks pass**, including126left/right eye-style contacts,286source-layer frame/hashes, preserved prior assets and nine lip-mask coverage/bounds checks. styles/audit.json. |
| Current adapter/import contract | **564 checks pass** plus35shared checks. Actual imported masks409×512; styles resolve all nine eyes; invalid amounts/colors/kinds/styles rejected; all twelve mouths at zero equal their baselines; same-PNG base/cosmetic materials remain independent. styles/checks.json. |
| Full capture |252eye/style/intensity cells plus the exact gallery sets above. All inputs hashed before/after with no changes. styles/checks.json. |
| Repeat preparation |292registered outputs/metadata reproduced byte-for-byte; captured inputs still match. styles/rebuild-verification.json. This is the documented Windows environment, not deterministic regeneration by the illustration model. |
| Import normalization |134new-style metadata files verified; four imported-input portraits remain byte-identical. styles/import-verification.json. Historical resource metadata is deliberately unchanged. |
| Delivery audit | REQUIREMENTS_AUDIT.json checks the complete brief against actual files/current hashes, not merely the best four portraits. |

All 2,200 prior asset files outside this new styles subtree remain unchanged. Original part/base/default definitions are retained. Earlier phase counts concern their actual checkpoints, not tests of Claude's latest application branch. The last broader host suite was at bdae262; this work did not change engine/domain code. GPU shading, Android readability/memory/performance and human visual/play-quality acceptance remain unverified here.

Final visual inspection covered every eye/style grid, all24unfiltered facial crops, the full24case skin overview, curated off/on faces and literal mobile-size whole frames. Large originals remain available beside smaller overview images. The reported styling weaknesses remain visible; none were removed from the random gallery.

## Reproduction, provenance and contract

Run the sequences in styles/README.md under the Codex artwork writer lease: build_styles → audit_styles → run_styles → verify_rebuild → verify_import_settings → assemble_gallery → validate_delivery. Godot4.5.2 headless/Dummy, Python3.12 with the existing ignored Pillow13/numpy2.5 dependencies. Never alter source/renderer inputs during capture. Exact built-in image_gen prompts, selected/rejected native sources, source SHA256 and per-eye fitting parameters are retained; image generation did not expose a seed/model version. Seed20261209 applies to the **random appearance selection**, not image generation.

New sources are original generated game artwork, not personal-photo/art reproductions. No identifying personal reference material is committed. Preparation/masks are source-derived; no new code-drawn portrait anatomy was substituted. All candidates remain independently replaceable. Historical Windows JSON hashes can reflect local line endings; rebuild before a fresh audit after checkout. PNG hashes are authoritative image bytes.

Claude's existing schema-v5 cosmetic controls/save migration use appearance.cosmetics with style/color/amount, art_by_eyes and per-mouth masks. The art-only adapter uses that contract and per-contribution materials. No new saved geometry IDs, review flags or migration are proposed. See INTERFACE_REQUEST.md and FACIAL_OPTIONS_INVENTORY.md. The larger experimental catalogue contains historical prototype colors/slots and is **not** a drop-in app replacement.

## Next gate

Stop bounded catalogue expansion here for the developer's cosmetic compatibility review. Approval of this review would remain provisional integration approval, not production-final/release approval. No app integration, main/app merge, live-save testing or device work occurs before that gate. Claude can later stage approved art, normalize historical reused import metadata, resolve the separate12replacement/default/wardrobe gaps, and run the app/GPU/physical-phone regression pipeline. No unrelated saved IDs are silently aliased or retired.
