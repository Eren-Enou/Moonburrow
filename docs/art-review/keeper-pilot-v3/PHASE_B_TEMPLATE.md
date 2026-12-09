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

## Acceptance still to prove

Decode/dimensions/grayscale/alpha/manifest/import caps; complete valid recipes; same hair and garments on both bases; reversible expression/accessory swaps; dark/pale/saturated palettes; visible quality at 410×512,128×160,84×106. Automated checks cannot judge organic anatomy or halo quality. No physical-device claim is made by this desktop-only art workstream.
