# Feminine-first shared portrait template

Experimental art contract, December 8, 2026. Governing direction: [DIRECTION.md](DIRECTION.md). This does not amend the app contract or authorize catalogue replacement. Four adult feminine bases share all 29 candidate parts, with no gender locks or anatomy exclusions. B3 broad/square anatomy is historical at5315e8e.

## Canvas, registration and preparation

- Logical frame512x640, frame_version1; every active layer is a full-frame1024x1280 RGBA PNG with a512x640 logical copy. Native generated originals are1122x1402 and are preserved unmodified, then uniformly contained/centered. No nonuniform face warps, component rotation or identity-specific offsets.
- Frontal bald shoulder-up pose, shared skull/ear/eye registration; lower cheek, jaw/chin and graceful neck vary. Oval, rounded, heart and tapered forms remain within one compatible adult family. Hair and garment silhouettes supply most shoulder/head-volume variety.
- Full-frame origin and pivot: top-left(0,0), no trimmed sprite pivots. Layers are positioned by their painted pixels, not moved at runtime. Sources/logical exports share the same normalized coordinates.
- Logical anchors: crown(256,100), eyeL(205.5,274), eyeR(306.5,274), nose(256,341), mouth(256,395), cheeks(177,344)/(335,344), ears(132,325)/(377,325), neck(256,500), shoulders(256,555). See the machine-readable [registration](../../../../assets/keepers/pilot-v3/b3f/templates/registration.json). Nose bridge artwork extends above the tip anchor; its prepared bounding center is source(512,640).
- Eye rows split into actual left/right paintings; the original blue-gray iris pigment centroid registers each eye at its anchor after uniform scaling. Source-derived iris/lid masks preserve untinted sclera/lashes/pupils. Independent iris colors use existing eye_left/right channels.
- Feathered ear extraction and exposed neck/chest mask use actual source pixels. Garment back/front masks follow a lower-edge gradient measured in the four painted jaws, with4px overlap; source masks and jaw curve are committed. Velvet/patchwork sources are translated down130/160 source pixels, without resizing faces to fit collars.
- The original nose hemisphere source is preserved in B3 history. The active shared noses use independently generated open bridge/underside marks at widths66/84 source pixels, source alpha72%, ramp reference0.85. No code-drawn facial anatomy.
- Shared warm skin planes are neutral-grayscale ramp layers; a separate10% source-RGB glaze retains a little painted warmth. Base warmth and optional blush use separate replaceable layers. This glaze slightly warms fantasy complexions too; review that tradeoff rather than claiming perfect hue fidelity.

## Layers and color

Ascending order: background0; back hair10; garment back18; glasses arms19; body skin20; ears40; head skin50, soft ink51; front garment54; source warmth58, subtle base blush59; eye lid69/detail70/independent irises71; brows75; nose80; lip84/detail85; freckles/moles88; front jewelry95; foreground hair100; horns120; hair clip130. Blush makeup occupies59. Base/part layers are merged by the unchanged shared compositor.

**Candidate-only deviation requiring Claude coordination:** front glasses/earrings/necklace95 before front hair100, rather than pipeline140/145/150. This prevents jewelry drawing over opaque locks. The proposal is explicit in B3/B3f direction/status and is not an adopted app convention. No renderer/schema code was changed.

All recolorable images are exactly grayscale. Ramp0 maps to cool shadow,0.5 to the chosen color,1 to a60%-white highlight using the existing shader/CPU formula. Untinted layers retain actual paint for lace, embroidery, metal, eye whites and makeup. Channels remain skin, hair_primary/secondary, eye_left/right, cloth_primary, lip. The live19 palette entries and all four hair-pattern names are unchanged. Default natural rose lips use an existing free color channel value, not a renamed palette ID. Optional lip colors remain fully reversible.

Masks are source-derived color/alpha selections or documented soft preparation masks, not another vector illustration system. Rich hair, clothes and accessories come from generated paintings. Existing UV split/streak/gradient behavior remains unchanged; obvious straight stripes are a recorded artistic limitation.

## Files, identities and provenance

Active catalogue/manifest: `catalog.json`, `manifest.json` in this directory. Layers: `assets/keepers/pilot-v3/b3f/<slot-or-base>/<stable-id>_<piece>.png`; logical copies in each `logical/` subdirectory. Source paintings/masks/registration live under `b3f/templates/`. Five generated source originals are recorded in its provenance.json; shared component sources remain under B3 templates and PhaseB with exact prompts in docs/keeper_v3_art_prompts.json. Sources are original AI generations using the built-in image_gen tool, not claimed hand painting or licensed third-party art. No personal photographs/artwork were used. Tool model version/seed were not exposed; image generation itself is not promised bit-reproducible.

Keep `keeper_bust_v1`, `keeper_bust_b3_round` and reused shipped part IDs/slots/ownership. Additive heart/tapered base IDs are `keeper_bust_b3f_heart`, `keeper_bust_b3f_tapered`. Never remap historical strong-base IDs silently. New makeup IDs use `_b3f`. New parts are free only within the isolated review candidate; no production entitlements were granted. Historical omitted/debris sublayers remain documented in omitted-empty-sublayers.json; the manifest lists active layers only.

The single existing `markings` slot means blush/freckles/moles are alternatives. Independently stacking makeup would need a separate reviewed data/UI design; no such infrastructure is claimed here. All hair and outfit options remain free of gender restrictions.

## Reproduction and review

Run from the dedicated artwork worktree after acquiring its Codex writer lease, without a device lease. All commands below run through `python tools/agent_session.py run --agent codex --`:

1. `python docs/art-review/keeper-pilot-v3/b3f/build_pilot.py`
2. `python tools/keeper_pack_review.py docs/art-review/keeper-pilot-v3/b3f/catalog.json docs/art-review/keeper-pilot-v3/b3f`
3. `python docs/art-review/keeper-pilot-v3/b3f/run_evidence.py`
4. `python docs/art-review/keeper-pilot-v3/b3f/audit.py`
5. `python docs/art-review/keeper-pilot-v3/b3f/assemble_review.py`

Builder uses Python3.12 plus Pillow13/numpy2.5 from ignored `.tools/art-work/v3/python`, shared Godot4.5.2 standard, headless Dummy. Shared `MoonKeeperIngest.fit/clean` is called by the isolated typed art CLI; the baseline shared CLI inference issue is reported to Claude, not edited here. Optional `run_regressions.py` runs the unchanged host suite in copied tracked inputs with a separate user directory, never production saves or ADB.

Seed2026120804, Python Random, stable inventory/slot order,24 draws. Required slots/hair always selected, extras30%, actual UI skin swatches, broad other palette colors,70% matched irises. This mirrors the UI choice policy, not Godot RNG byte-for-byte. Every valid draw is published; no beauty filtering. Frozen first recipes enforce unchanged draws/colors across fit iterations. A new inventory needs an explicitly versioned deck, never silent resampling.

Review complete1024x1280 portraits,512x640 logical compositions, actual409x512 imported Texture2D pixels fed to the shared CPU compositor,128x160/84x106 whole-frame fits and actual sanctuary-frame layout. Desktop CPU/source/import evidence is distinct from GPU shader/export/device/human assessment. Do not control Android while Claude owns it.
