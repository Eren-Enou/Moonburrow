# Morel — approved outcomes, modular preparation v2

Published review/preparation checkpoints:game-art ada7ce4;central [396b805](https://github.com/Eren-Enou/moonburrow-art/tree/technical/morel-modular-v2/technical/morel-modular-v2). Exact central/runtime mapping is in publication.json.346 files verified against the central index;remote SHA confirmed. Source originals/main/inventory remain unchanged.

December17,2026. **Moonbloom, Wildsong and Crystalroot are approved for development**, and the requested modular preparation/tray registration/all27 habitat checks are complete. Final release approval and live application/Android acceptance remain separate. Start with the [offline gallery](index.html), [Claude handoff](CLAUDE_HANDOFF.md), [runtime allowlist](integration-manifest.json), [validation](validation.json) and [Godot evidence](godot-check.json).

## Delivered artwork

27 independent PNG textures:the canonical tray;7 habitat pieces;3 early growth states;3 mature outcomes;11 separate contact shadows;Moonbloom's separate localized ground light;and1 shared transparent renderer sentinel. All non-base paintings have genuine alpha,transparent padding,cleared hidden RGB and documented cropped frames/top-left placements. The trimmed resources total6.002MiB of decoded base RGBA pixels;one selected scene needs approximately3.974–4.731MiB before engine/GPU overhead. These are calculated pixel sizes,not measured device residency.

Sources and approvals remain explicit:

- Original approved tray:central `approved/morel/MOREL-04_v2.png` at b4ef710,1585×992. All generated room backgrounds were discarded;every composition uses this one canonical painting.
- Revised mature outcomes:exact PNGs at central review e993d2c,with the developer's development approval retained verbatim in `art-source/morel-modular-v2/approval.json`. Original and revised source paintings are unchanged. Approval does not become final-release approval.
- Existing habitat/early-growth components:verified b4ef710 candidate/proof sources. Their existing pigment/alpha was reused,with source role retained in the manifest rather than inventing a new per-asset artistic approval. The broad leaf exists as an earlier proof component,not in the six-part habitat atlas. That provenance gap is disclosed;no source was attributed to the wrong atlas or regenerated.
- Every input has a pinned source revision,path,SHA256 and role in `art-source/morel-modular-v2/inputs.json`. No reference/archive sources were promoted. New file identifiers are technical asset names,not renamed saved gameplay IDs.

## Extraction and rendering

The three mature subjects were extracted from their flattened approved studies with deterministic seeded GrabCut and documented contour/foreground masks. An initial pass removed attached moss;explicit source-moss seeds corrected that before validation. Native masks and native cutouts are retained. Fully opaque subject RGB remains exact to the approved source. Partial edge pigment comes from the nearest opaque interior to avoid dark-soil contamination;1px antialiasing and uniform downsampling are recorded. No new image generation,repainting,cap redesign or background regeneration occurred.

Older component proof WebPs contain saturated hidden RGB under alpha0. It is zeroed **before** resampling. Only negligible disconnected alpha specks are removed;there is no global hard-alpha erosion or blanket removal of painterly partial alpha. The final PNGs contain no hidden coloured RGB. All three native cutouts were inspected on light/dark fields and every mature/growth contact sheet was reviewed.

Contact shadows are separate,restrained procedural projected footprints derived from source-alpha extents. Fine painted contact shading within attached roots/moss remains part of the approved pigment;the package does not claim to remove every baked shadow. Moonbloom's small lilac ground reflection is an independent low-alpha procedural ellipse matched to the approved study,not copied soil/background. Its maximum alpha is24/255 and it can be replaced/disabled independently.

## Definitive registration

Canvas **1280×801**,source tray1585×992;uniform width scale1280/1585 with integer-rounded height. No generic16:10 stretch or crop. Origin is top-left,x right,y down. `at` is the **top-left of the cropped texture**,matching the current renderer. All source crops,scales,padding andpositions are in [assets.json](assets.json).

All growth states/mature outcomes share logical ground **(640,505)**. Mature source feet are measured separately and transformed to that point within0.5px rounding. Cropped texture origins are therefore different;do not centre every PNG in an arbitrary box. Contact shadows/light use their own `at` offsets and need no hidden sprite pivot.

| Layer | Order | Placement / convention |
|---|---:|---|
| Canonical tray | 0 | (0,0),1280×801 |
| Foundation patch | 10 | Soil/lichen centred onx640,lower supporty545;unchanged moss/base is an empty state |
| Shelter contact / shelter | 29 / 30 | Leaf foot445,414;bark foot444,424;open is an empty state |
| Growth contact | 40 for mature,49 for early | Independent cropped footprint at measured placement |
| Moonbloom ground light | 45 | Optional cropped low-alpha texture |
| Growth / outcome | 50 | Shared ground640,505 |
| Companion contact / companion | 69 / 70 | Stones850,503;flowers846,501;amethyst850,501 |

The current scene validator refuses options with no image layers. A shared fully transparent1×1 `empty.png` represents “keep the existing moss” and“open shelter”;it adds no artwork and requires no renderer change. This is a documented resource contract accommodation,not a new choice or a solid placeholder.

Protected front rim/foregroundy≥555,top160px,left180px andright160px remain **exactly equal to the canonical tray export in every composition**. Plants/shelters intentionally rise over the back rim;that is ordinary foreground occlusion,not a modified tray. All registered texture rectangles remain within the canvas. No clipped front-rim spill or wholly missing option was seen in the exhaustive sheets.

## Exhaustive coverage

3 foundations(moss/base,soil,lichen) ×3 shelters(open,leaf,bark) ×3 companions(stones,flowers,amethyst) = **27 habitats**. Each was rendered with all3 approved outcomes andall3 early growth states: **162 compositions**. No unattractive case was removed. Deliverables include81 full-resolution mature JPEG previews,162 nominal363px/533px mobile JPEG previews,and6 complete27-case sheets. JPEGs are review evidence only;runtime artwork is lossless PNG.

The test deliberately ignores any pending narrative mapping and tests every outcome in every habitat. The older prototype's open→Moonbloom,leaf→Wildsong,bark→Crystalroot mapping is not silently promoted to a gameplay rule. Moss/base leaves the original tray's soil/moss visible;it does not promise a newly painted full moss carpet. Soil and base are intentionally subtle alternatives;lichen is much more distinct. Flowers/early dormant growth are small at363px:do not make their painted pixels the sole touch target.

## Actual validation and limits

**4,198 checks pass**,including3,204 historical images unchanged against game-art49f950a;source/input hashes;native opaque pigment;transparent pixels/padding;shared ground;bounds;protected tray regions;all162 raw composite hashes;81 full/162 mobile preview hashes;andfrozen import settings.

Godot4.5.2 standard headless imports **27 exact RGBA texture readbacks**. The current application scene validator andplaced-layer selector at appad00d75 compose all162 synthetic arrangements in an isolated project;independent Pillow source-over agrees within6/255 channel rounding. No shipping main scene,autoloads orshipping user-data directory are used. This verifies the actual current domain contract andCPU composition,**not live UI/GPU/Android**.

The first isolated editor import crashed during shutdown after importing textures(StyleBox signal disconnect/native signal11). A clean cached rerun passed. The first domain fixture then exposed the existing no-empty-option rule;the transparent sentinel corrected it. These failed attempts are not counted as passing runs. The final clean import/domain chain passes. Logs remain in ignored.tools/morel-modular-v2;no unrelated app ordevice process was stopped.

The reproducibility report records byte-identical regeneration of final masks,cutouts,textures andpreviews. No model seed reproducibility is claimed;the already approved generated inputs are retained exact bytes. Source scripts/masks/parameters accompany this package.

Not performed:this tale's narrative implementation,production save migration/redesign wiring,phone touch/keyboard/Back/lifecycle tests,GPU filtering,residency/frame profiling,human gameplay quality orfinal release acceptance. Claude's checkout/device,saves andsigning infrastructure are untouched. The integration handoff lists these remaining application responsibilities without mislabelling them art failures.
