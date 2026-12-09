# Phase B aligned painted pilot — working contract

The developer approved the four Phase A paintings as the stylistic basis and requested a small real modular pilot. This approval authorizes template/component experiments, not final release or a live catalogue switch.

Preserve warm painted skin planes, matte gouache texture, plum/mauve shadows, antique metals, adult anatomy, distinct personalities and cohesion with the sanctuary. Improve hair clearance, facial value hierarchy, expression readability, quiet space and alignment. Avoid generic matching faces and detail that disappears at 84×106.

Scope: two related adult jaw/neck bases from one master, two hair silhouettes, two garments, two eye/brow/nose/mouth treatments and a few metal accessories. Shared eye/cranium registration is intentional; the stronger jaw is a painted anatomical edit, never a stretched portrait. This is not a full catalogue or four finished production characters. No runtime or save changes.

## Frame and coordinate convention

All final layers are full 1024×1280 straight-alpha PNG, sRGB/neutral grayscale as appropriate. Logical coordinates are exactly source / 2, 512×640. Top-left origin; full-frame pivot (0,0), no trimming or runtime offsets. Source generation sizes are retained separately; a **uniform contain** normalization places them in the production frame without changing facial aspect ratio. No nonlinear transformation or independent x/y scaling is allowed.

The measured registration is recorded in `template_anchors.json` and in each pilot base. The source crown, ear, neck and jaw measurements come from the underpainting; feature anchors are deliberate placements on that underpainting, not measurements copied from v1. Slight anatomical asymmetry is retained. A second base is compatible only where the same component visibly fits it; metadata alone is not evidence of fit.

## Compositing conventions

Soft light upper-left; cool/plum shadow lower-right. Ramps carry broad values and texture. Untinted deep-plum contour pixels, whites, catchlights and metals remain separate. Body order20, head50, base contour51; hair behind10 and in front100; clothes behind18 and front54; eyes70–72, brows75, nose80, mouth84–86; glasses arms19/rims140, earrings145, pendant150. Hair silhouettes are split from actual painted source pixels; collar backs/fronts likewise. No anatomy is drawn by the preparation script.

Transparent masks are deterministic region/colour selections of generated artwork. Mask geometry is extraction metadata, not replacement illustration. Keep sources, selections, parameters, logical exports and resulting hashes reproducible. The shared Godot ingestion tool performs ramp normalization and alpha cleaning; the shared pack/compositor tools remain authoritative for their existing checks.

## Acceptance criteria and status

Decode/dimensions/grayscale/alpha/manifest/import caps; complete valid recipes; same hair and garments on both bases; reversible expression/accessory swaps; dark/pale/saturated palettes; visible quality at 410×512,128×160,84×106. Automated checks cannot judge organic anatomy or halo quality. No physical-device claim is made by this desktop-only art workstream.

At the Phase B checkpoint, technical pack/recipe/file checks pass and the controlled matrix has been inspected. Artistic refinement and developer acceptance of these candidate templates, complex hair draping and physical-device verification remain open; see PHASE_B_REPORT.md.

## Measured candidate registration

| Anchor | Logical (512×640) | Source (1024×1280) |
|---|---|---|
| Crown | (256,108) | (512,216) |
| Left / right eye placement | (208,267) / (304,267) | (416,534) / (608,534) |
| Nose | (256,330) | (512,660) |
| Mouth | (256,387) | (512,774) |
| Ears | (143,306) / (369,306) | (286,612) / (738,612) |
| Neck | (256,480) | (512,960) |
| Shoulder line | (256,554) | (512,1108) |

The opaque upper-cranium mask begins at source y216 (soft) / y213 (strong). Upper-cranium x bounds through y514 are 273–741 / 271–744. At the chosen eye line, silhouette bounds including upper ears are 257–766 / 254–770. Thus the anatomical edit drifts 2–4 source pixels at these sampled boundaries; it is not claimed pixel-identical. Canonical anchors are shared part-placement targets, with the crown set to the soft master's measured top. No corrective facial transform was applied. `phase-b-evidence.json` holds the measurements.

Main head envelope excluding ears is approximately x270–750, y213–875; chin remains about y875. Keep hair inside source x60–964 and y50–1230 where possible; the long wave tips approach the bottom and need further silhouette review. Reserve source x335–690,y465–830 for face features. Glasses fit the eye region x270–755,y455–625, hoops the lobes around (286,705)/(738,705), necklace x330–695,y925–1170. These are source-level safe zones, not runtime attachment offsets.

The hair is currently **two hairstyle units**, each contributing a rear crown tip and a front cap/locks. Independent front/fringe mixing is not proven. The front-dominant waves are not a proof of complicated over/under-shoulder draping. Ramp-normalize the entire painted hair/garment **before** splitting it; independent medians create color seams. Rear/front crown masks overlap by 8 source pixels, outside the head silhouette, to avoid downsampling gaps. Bodies and heads similarly overlap across the neck seam. Masks and final full-frame alpha carry position; the renderer stays unchanged.

The coat's rear arc is placed behind skin, front lapels above it. The knit has an open two-point shirt collar and no connected rear panel; do not manufacture an empty back layer. Garments are uniformly fitted as whole cutouts, never stretched per base. Final components remain candidates: finer collar contact, lower hair tips and broader anatomy variation still require review before freezing a production family.
