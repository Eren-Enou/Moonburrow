# Item artwork consistency standards

These standards preserve the current illustrated world; they are not an instruction to regenerate every item. Inspect [the category sheets](index.html), [per-path assessment](assessments.csv) and actual content references before making a replacement. Existing approved artwork remains authoritative.

## Shared material and camera family

Use textured storybook gouache, soft directional moonlight, delicate plum contours and readable material highlights. Preserve cork grain, glass facets/translucency, baked crumb, fabric weave, parchment wear and restrained brass reflections. The world palette is plum/amethyst/midnight/moss/rose/ivory/champagne. Natural warm food and fire colours are appropriate; avoid making the whole scene orange. One narrow highlight is more useful than a large artificial glow around every icon.

Objects should use a calm front or modest elevated three-quarter view appropriate to their category. Containers show a readable opening or lip; pastries lie naturally on their support. Do not numerically tilt a frontal icon and describe it as a newly painted perspective. Register modular scene objects against their scene's actual camera and table plane. Preserve the source if a scene differs from an older spec; propose coordinates or a bounded correction instead of silently stretching the painting.

| Category | Representative existing display | Framing and readability |
|---|---:|---|
| Gathering ingredients |64px board,32px recipe icon | Main tier silhouette first; compact botanical/mineral/fungal forms, no extra particle cloud. Preserve tier distinctions and native badge space. |
| Crafted offerings |112px crafting | Similar optical weight, not identical bounding-box height. A tall vial and a round biscuit may occupy different widths. Preserve established motifs and recipe identity. |
| Discovery/secret finds |88px point icon; larger vignette | Broad narrative motif must survive the small icon. Detailed marks are atmospheric, never required reading; retain genuine UI labels. |
| Decoration shop icons |96px; room uses slot-specific box | Keep category silhouette readable. Fine lace, chains and small flowers may soften; do not compensate with heavy black outlines. |
| Familiar portraits |118px Home box; larger profile | Register anatomy and ground by pose. Keep seated figures naturally lower; test the actual aspect fit and anchoring, not equal full-image heights. |
| Tale specimens |66×77 explanation box; about50px option | Tell the four objects apart by outline. Their local ground/baseline is explicit; a common scale does not require identical object height. |

Keep a practical transparent safety margin after registration (at least about4 source pixels for source-derived full-frame layers; local specimen frames here keep more). Avoid clipping meaningful paint at the texture edge. Padding cannot restore missing source content. Optical-scale exceptions belong in metadata, not hidden per-screen code. Do not crop registered portrait, mask or effect inputs independently after approval.

## Transparency and recoloring

Preserve source alpha unless a measured defect requires correction. Do not hard-threshold fur, stems, glass, lace or magical falloff. Remove disconnected negligible extraction noise separately from real painted detail. Clean colour contamination under weak alpha and zero hidden RGB at alpha zero where the chosen pipeline requires it. Judge on light, dark and the actual room painting; a black transparent-image viewer can exaggerate nearly invisible RGB noise.

White-background extraction is appropriate only for a known opaque source such as HEX-09. Flooding all bright pixels indiscriminately would erase glass, pale fur and crystal facets. The supplied glass opacity is painted illustration, not proof of physically accurate transmission. Preserve it rather than inventing transparency. If the separate painted potion-bottle reference is supplied later, use its material quality as a reference only; its identity is not established here and it must not silently become a gameplay offering.

Recolor only semantic material regions. Velvet's editable numerical fabric masks exclude gold and pale embroidery, retain brush-value texture and preserve alpha. Six projected prebaked colours avoid requiring an unimplemented runtime shader; the numerical masks remain available for future independent tint/intensity controls. They do not add new approved gameplay colour IDs. Keep ornament pigment and contact shadow separate. Contact shadows should be small, neutral and attached; independent magical reflection stays below objects with restrained opacity.

PNG runtime derivatives use RGBA8 straight alpha and the supplied sRGB colour interpretation. No new grading, generative repaint or upscaling is performed. Version sources, transforms, masks and output fingerprints. Use exact import metadata: the prepared-art readback showed automatic alpha-border processing alters cleaned weak edges, so this package disables it explicitly. Hex retains mipmaps per its small/large-use contract; Velvet candidates have no mipmaps pending their app-specific import agreement. Confirm actual GPU sampling on a phone before release.

## Replace only for a concrete reason

Keep the current ingredients, offerings, room paintings, decorations and delivered finds. Their literal-size sheets show a coherent material family. Prioritize approved adventure replacements and the six known Atelier gaps. Preserve old-story art for legacy memories. Flat interface symbols intentionally serve a different readability purpose; that alone does not justify repainting them. No game-wide mass-generation request is created by these standards.
