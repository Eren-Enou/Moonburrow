# Proposal to Claude — hairstyle-specific painted dye masks

Status: requested interface, **not implemented in the live app**. Dec8,2026. Existing contribution.hair_pattern=true currently chooses a global UV formula in MoonKeeperPortrait/portrait_tint.gdshader and tools/keeper_review_raster.gd. Straight bands ignore individual locks. The developer authorizes proving painted masks and continuing independent art preparation while Claude coordinates app support.

## Minimal additive interface

Optional per-contribution property on grayscale hair_primary layers:

```json
{"art":"res://.../hair_value.png","order":100,"channel":"hair_primary","tint":"ramp","hair_pattern":true,
 "dye_masks":{"split":"res://.../split.png","streaks":"res://.../streaks.png","gradient":"res://.../gradient.png"}}
```

Each mask is a registered full-frame1024x1280 lossless PNG, identical source/logical registration and512px-longest import cap. RGB are equal; red is a linear numerical weight0..1, with0=primary and1=secondary. Alpha is opaque everywhere and must not control hair coverage. Sample in the same UV as the hair value texture. Pixels outside hair may be0. Solid always weight0. Masks may be shared by the front/rear/fringe contributions of a hairstyle. No new appearance fields, schema revision, palette names or saved pattern names.

For a known non-solid pattern with a mask: tint=lerp(hair_primary,hair_secondary,mask.r), then apply the existing ramp to the original grayscale hair value. Preserve original source alpha. This keeps texture, shading and highlights independent of the dye. For old contributions or absent masks, preserve the current UV behavior exactly. Existing channel=hair_secondary designer regions also keep their existing behavior. Unknown/malformed mask entries should fail content validation, not silently produce blank hair.

Proposed engine change: optional sampler2D dye_mask plus use_dye_mask flag in the existing shader; MoonKeeperPortrait binds the selected resource only when present. Godot import must avoid sRGB-to-linear conversion of numerical mask weights (plain sampler without source_color). Renderer and source CPU review should share the selection/fallback policy. Do not add underlayer as a saved mode yet; a prepared mask can remain a candidate until the UI/appearance contract is reviewed.

## Validation/integration requirements

- Validate keys against the existing non-solid pattern names; paths, source frame, exact grayscale, opaque alpha, file hashes and matching import caps. Put masks in a separate mask manifest until shared pack validation explicitly supports them. Do not claim the old35-check pack test validates ignored mask fields.
- Cover no-mask fallback, solid override, primary/secondary endpoints, mid-weight, dark/pale/saturated colors, alpha invariance, source/imported sampling and invalid references.
- Keep the replacement guard's palette and shipped exclusion checks from current app KEEPER_ART_INTEGRATION.md. Names/files/orders may change, saved IDs/ownership/compatibility may not.
- The art-owned CPU proof adapter may extend the existing shared compositor's tint input while leaving composition/ramp unchanged. Label it a proposed-mask CPU proof, not implemented shader/GPU/export/Android evidence. The current app and all source checkpoints stay untouched.
- Native runtime/memory and old saved-look/outfit/wardrobe acceptance remain Claude's integration work after the developer approves a complete candidate and replacement gaps reach0.

## Draw order request

B3f's candidate front glasses/earrings/necklace95 precedes front hair100; arms19, clips130, horns120. The app integration note permits layer-order changes, while the older pipeline calls140/145/150 required. Please explicitly reconcile that documentation when adopting the candidate. No app file is changed by this request.
