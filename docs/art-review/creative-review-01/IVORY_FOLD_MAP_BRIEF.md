# Velvet ivory cloth fold/value maps — Astra source request

Prepare **three independent maps**, one for each existing 640 × 320 mask silhouette:

| Mask | Approved source in the review ZIP | Existing technical fabric coverage |
| --- | --- | --- |
| Moth, `VELVET-06A` | `familiar/velvet/references/VELVET-06A-approved.png` | `familiar/velvet/references/A-fabric-coverage.png` |
| Rose, `VELVET-06B` | `familiar/velvet/references/VELVET-06B-approved.png` | `familiar/velvet/references/B-fabric-coverage.png` |
| Crescent, `VELVET-06C` | `familiar/velvet/references/VELVET-06C-approved.png` | `familiar/velvet/references/C-fabric-coverage.png` |

Use the **unprojected 640 × 320 source registration**, top-left origin, x right and y down. Supply an 8-bit single-channel grayscale map per silhouette: white preserves the current ivory highlight; darker values define the artist-intended fabric folds and cool shadow. Leave nonfabric areas neutral white; the separate fabric coverage mask defines where the value map may act. An aligned grayscale RGBA file with transparent nonfabric exterior is also acceptable if its grayscale and alpha roles are documented. Do not rescale, translate or blur the registration.

Preserve the approved silhouette and eye openings, metallic highlights and shadows, botanical infill, embroidery, ornament placement, directional brushwork and painted texture. Do not apply fold values to the decorative or metallic roles. No replacement mask illustration is requested.

State whether the map multiplies the existing warm ivory RGB **(0.96, 0.93, 0.85)** or supply a matching artist-painted ivory cloth layer with straight alpha. Return editable painting source, lossless registered PNG maps or layers, a short material-role note and SHA-256 hashes. Technical art will composite the full moth, rose and crescent masks with all four ornament states and compare them against unchanged sage and dusty rose at native and phone size. Eren must approve the full results and mixed botanical/metal boundaries before any runtime replacement.

The prior technical shadow-only test is rejected because it was nearly invisible at display size. Current runtime ivory remains unchanged.
