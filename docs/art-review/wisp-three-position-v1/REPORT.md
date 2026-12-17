# Wisp — approved three-position artwork preparation

December17, 2026. The developer approved the refined reflection/glow for development and authorized all 3 positions, original Moonwater preservation, validation andcentral publication. **The requested static technical-art package is complete.** It does not implement a tale, water shader orphone acceptance. [Gallery](index.html) · [Claude handoff](CLAUDE_HANDOFF.md) · [runtime allowlist](integration-manifest.json) · [validation](validation.json).

## Prepared resources

Five shared PNGs/import settings:unchanged canonical Moonwater, trimmed existing lantern, separate reflection, separate local glow, and FP3's approved story pose. No new art was generated. No duplicate painting for each position is needed. Current H5 master integration is already in Claude's app, so it is reused rather than replaced. FP2 remains intact.

The approved generated effect andits prompt are retained in art-source/wisp-reflection-v2 andcentral review9c1310f. The new exact developer approval, prior FP3 receipt hash, reviewed centre hash andsource-effect hash are in art-source/wisp-three-position-v1/approval.json. Historical source-folder roles/approval records remain unchanged;the explicit subsequent approvals govern development use. Final release approval is separate.

## Registration andlayering

Canvas **1280×801**, origin top-left, x right, y down. All `at` values are **cropped texture top-left coordinates**, not sprite centres. Contact anchors: **left330, 460;centre640, 460;right950, 460**. Same scale andheight in all 3;left/right translate the reviewed centre overlays by−310/+310px. Base never moves. Exact texture frames, offsets, source crops andorders are in [assets.json](assets.json);perposition layers in [composites.json](composites.json).

Layer order:Moonwater0, reflection10, glow20, lantern30. The lantern contact uses visible alpha≥16 bounds so the painted metal base meetsy460, not the padded source canvas. The raw existing lantern pigment is unchanged;cropping removes empty frame space only.

The approved combined reflection/glow was **alpha-factored**, not repainted. Let original coverage beA andsoft upper-band weightw:glowG=A×w, reflectionR=(A−G)/(1−G). Both retain original RGB. Their source-over composition preserves the reviewed study within1/255 channel rounding in every position. A retained weight mask records the smooth transition between effect rows18–50. This is a technical factorization ofshared pigment, not a claim ofindependently authored photometric light. Initially move both layers onone transform;large independent displacements/colour changes require visual validation.

FP3 is410×512, withlogical frame ground205, 488 anduniform fit fromthe original. Only negligible disconnected alpha noise andlow-alpha RGB outliers were cleaned;native reliable pigment/alpha remain exact. Mipmaps off, 512px import cap, the same maximum dimension asits file. Proposed app pose path:res://assets/familiars/poses/wisp_lantern.png. No catalogue orsaved IDs changed;H5 already lives in the app's existing everyday pose.

## Preservation andcoverage

Original WISP-02 Moonwater is the sole backdrop. The approved native source, existing prepared PNG and all pixels outside the overlaid props remain unchanged. Sky/moon pixels abovey300 are exact in every composition. The lantern may naturally occlude part ofthe bank/door in front;the underlying painting is not repainted. The distinct newer explorationMoonwaterV2 is not substituted.

All3 static full-resolution composites, 6 nominal533px/363px previews, 3 enlarged inspection crops andone position sheet are included. All positions and FP3 light/dark edges were inspected. Left sits over the existing moonlit water;right overlaps the door/bank visually. Their contrast differs naturally, butthe approved effect is not silently recoloured orbrightened between positions. Actual phone readability/motion remains an integration check.

## Evidence actually obtained

- **3586 checks pass;3497 historical images unchanged** against art baselineb41da64. Source hashes, RGBA/alpha, padding, bounds, contact, original painting preservation, approved-effect recomposition andpreview/import hashes checked.
- **5 exact Godot4.5.2 RGBA texture readbacks**. Current MoonTales scene validator/placed-layer selection/CPU composition at applicationa7a5672 passes all 3 cases;independent Pillow comparisons agree within4/255. No shipping main scene, autoloads orshipping user-data directory used.
- **22 images rebuilt byte-identically** without new generation orsource refresh. Frozen app/source snapshots retained. [Rebuild evidence](reproducibility.json).
- Calculated base RGBA total **4.858MiB**, with**4.057MiB** forscene-only resources. These are pixel counts, not measured runtime/GPU residency.

The first isolated cold import terminated while processing unused fonts. The texture/domain-only fixture was corrected to exclude fonts;the final clean import/domain chain passed. This does not validate shipping fonts orchange anyproduction font/engine code. Logs remain in ignored.tools/wisp-three-position-v1.

Not performed:live UI/GPU orshader/motion checks, Android, touch/drag/Back, lifecycle/save tests, actual memory/FPS measurements, human gameplay quality orfinal release acceptance. Claude's checkout/device, production saves andsigning material were untouched. Snapshot a7a5672 already reports H5 in Playtest52;those are Claude's earlier results, not tests performed here.

## Integration boundary

The three-option scene fixture is **nonshipping art validation**, not an approved narrative, player activity orsaved-ID contract. It proves the existing renderer canplace the supplied resources. Adopt the layer geometry into the approved tale's actual IDs/data;do not merge the entire art branch orinstall flattened review images. The developer's effect/FP3 approvals do not invent lines ordecide whether the lantern positions are a choice, sequence orillustration.

Keep the original painting fixed. Cheap motion caninitially affect onlythe small reflection/glow layers, witha still/reduced-motion fallback. A water-surface shader would need a separate bounded water mask and actual GPU/phone proof so the door/reeds/sky cannot distort;none is claimed here. Final gameplay, narrative andruntime acceptance remain Claude's integration responsibilities.
