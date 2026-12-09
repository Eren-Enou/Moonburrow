# B3h next steps — developer artistic review

All three phases and the complete review package are now delivered. Read REPORT.md, styles/index.html, REQUIREMENTS_AUDIT.json and ART_HANDOFF.md. The delivery audit passes2,744checks; current source/contract/shared checks pass2,866/564/35. All252eye/style/amount cells,24unfiltered draws, palettes, preserved presets, large facial crops and nominal mobile-size full frames are retained. No app integration or production-final approval is implied.

**Next action:** developer cosmetic-compatibility review. Stop catalogue expansion here. After approval, coordinate approved art staging, historical import normalization, separate replacement gaps and physical app/GPU QA with Claude. Do not change saves, take the device, merge into the app/main, or repeat completed Phase3production as if this were still a pending plan.

## Historical Phase3execution guide (completed; retained for rationale)

The full goal is in DEVELOPER_BRIEF.md. Do not mark it complete after the Phase 1/2 checkpoints. The art writer must check/fetch Git and authoritative ownership before edits. Work only in Moonburrow-Art on art/keeper-pilot-v3, no device lease. Claude owns the application and phone. All writing/test/render commands go through agent_session.py run; Godot headless/Dummy only.

## Bounded source set, after foundation verification

Create genuine distinct canonical source designs using built-in image_gen, not code-drawn liner/lashes or intensity copies:

- Classic wing: fine tapered body, short graceful outer flick.
- Dramatic wing: deliberate elongated sweeping single wing, stronger shape than classic.
- Gothic liner: connected split/forked upper outer wing, graphic adult alternative design. Keep its decorative points intentional and attached; avoid an accidental floating crease line.
- Soft shadow: reuse the B3g painted soft wash through the verified fit pipeline.
- Smoky shadow: a new concentrated outer-corner/crease treatment, not the soft source at higher opacity.
- Wispy lashes: a new light, separated, hairlike source with a fine continuous root arc for reliable contact.
- Dramatic lashes: reuse the fuller B3g painted fan; compare full-strength silhouettes against wispy to prove real design variety.
- Blush: reuse its existing source; independent color/amount.
- Lip pigment: source-reused per-mouth coverage/value, supporting natural/alternative colors independently of mouth shape and original lip color. Do not invent multiple finishes without real artwork.

Five new source calls are sufficient if their art is good: three liner designs, smoky shadow, wispy lashes. Keep originals/exact prompts/selection notes and register each once per eye geometry. No new heads, hair, clothing or whole finished character portraits. All existing original assets remain.

## Fit and renderer precautions

Use all nine measured eye geometries, same style ID across them, and continuous opacity. Existing27contact textures are immutable checkpoint evidence; put new styles/derivatives in their own subtree. Source-body corner fractions are art registration parameters, not generic global scaling. The nonlinear source-contact map remains essential.

For longer new wings/fans, derive output sampling bounds from the actual source extent; do not silently clip to the Phase 1 ±45px working window. Preserve designed outer shapes rather than dragging every outside column onto the eyelid. Widen the eye-review crop to include the full new style extents. Keep all source canvases full-frame1024×1280.

**Important material hazard:** fit_review.gd's prototype opacity map is keyed by art path. If lipstick reuses the same PNG as the base mouth, that key cannot distinguish the base material from the cosmetic pass. The Phase 3 adapter must apply color/amount **per contribution**, with material-aware caching, while inheriting the same raster/ramp/blend behavior. Prove none/amount0 equals the no-makeup baseline and changes stay inside lip coverage. Never tint/fade the underlying mouth as an incidental side effect.

Use the existing app's actual cosmetic definition/appearance contract (ART_COORDINATION.md), not a new saved format: cosmetics kinds shadow/blush/liner/lashes/lipstick, styles.art_by_eyes, lipstick styles.masks, appearance.cosmetics {style,color,amount}. Current UI levels are Light.35/Medium.65/Full1; render those alongside off and fractional tests. review_skin_aware remains a review-only/offline export choice; no persisted profile key is needed.

If a current review catalogue maps the three B3g nose/mouth form IDs to their corresponding refined source resources, preserve their semantic IDs/ownership/forms and document that material update explicitly. Keep the old catalogue/source files as history. Do not silently alias unrelated missing shipped IDs (angular nose/fangs etc.). Do not inflate counts by treating old/new material versions or intensity variants as distinct new designs.

## Required final evidence

All named eye styles across all9eye geometries with off/low/medium/high large crops; independent-kind tests; natural/fantasy skin samples; all4heads; source/imported input checks; literal188×235nominal editor full frames tied to MOBILE_SIZE_REFERENCE.md; logical/thumbnail whole-frame fits; a natural/romantic/gothic/alternative curated modular gallery; reproducible unfiltered technical/random results alongside it. All supported combinations remain visible, including weak ones. Publish the inventory/seed and never reject a valid draw for beauty.

Use per-layer app-style cosmetics in the review adapter without modifying the live app or shared engine. An art-owned cosmetics-library JSON may prepare the current contract for eventual approval; it must not activate data on the app branch. Current extra-color/extra-slot prototype catalogues are not drop-in shipping catalogues. The12replacement gaps and unrelated hair-mask import metadata remain separate integration gates.

## Completion discipline

Run the actual source/fit/alpha/grayscale/hash/preservation checks and inspect all new renders. Record defects honestly and fix consistent anatomical/artistic failures before calling a style ready for review. Build a requirement-by-requirement audit against the full developer brief, including every requested artifact. Artistic release approval and app integration remain external gates; no device/GPU acceptance can be inferred from desktop CPU renders. Commit/push coherent milestones, update KEEPER_V3_ART_STATUS.md and release only Codex's writer lease before a handoff.
