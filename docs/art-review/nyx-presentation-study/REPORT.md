# Nyx constellation presentation · placeholder study

Three **exploratory** interaction presentations on unchanged approved NYX-02 (1586 × 992). These five points are spacing and luminosity placeholders, with no constellation name or narrative meaning. The earlier compact Cup study remains a separate creative composition; it does not satisfy Claude's large touch-target spacing.

| Approach | Native | 640 wide | Assessment |
| --- | --- | --- | --- |
| Stars only | [native](stars-only-native.png) | [640](stars-only-640.png) | Five reusable unlit sprites are clearly visible at 640 after Claude's size/halo revision, though they still need a gesture or prompt to say “touch.” **Recommended for the first tap prototype.** |
| Delicate line | [native](connected-native.png) | [640](connected-640.png) | An 8-source-pixel (3.23px at 640) ivory line reaches within 12 source pixels of each star. It is legible, but the wide shape still reads as geometry; **do not use as final art** without creative redesign. The game draws this line; the PNG is a style reference only. |
| Sequential waking, 3/5 | [native](waking-3-of-5-native.png) | [640](waking-3-of-5-640.png) | Revised lit versus unlit state is now clearly distinct at 640. A reduced-motion version can jump between static states. |

Canvas points, top-left pixels: `(400,230), (760,205), (1110,240), (1000,555), (480,545)`. Minimum pair distance is **131.15 px at 640 wide**, exceeding the requested 110 px. At 480 wide the minimum is 98.36 px, also exceeding Claude's 44 px interaction guideline. Use touch regions around the points rather than relying on the painted star radius as the hitbox. Preserve an accessible selectable list if tracing is difficult.

Claude's requested revision delivers **one** [unlit star](star-unlit.png), 32×32 source pixels, center anchor `(16,16)`, SHA-256 `6c746bd0abab543a944ce6f56a0ba05d698a262d3fdf7d50fea2df26e585394b` (12.91px at 640), and **one** [lit star](star-lit.png), 50×50, anchor `(25,25)`, SHA-256 `0bf4381f2a13edacb6defe8509ec7815860136c0a360174bf5844347c3377a3a` (20.18px at 640). Both are straight-alpha PNGs to place once per point. The separate [line preview](line-preview.png) is 712×356 at `(398,202)`, SHA-256 `2c0b4aae418f965714e0cc86e88a5961260820ad82f693dafb94dd9175a164d2`, **not** a runtime layer; Claude draws near-star 3px lines. These precise sizes and the approved background SHA-256 `8c8d40eadb9830efafff251e745497c12a73dc403e1553ec24834d61e09c732d` are in [manifest.json](manifest.json). I opened all three revised native and 640 proofs and all three pieces. No original pixels were changed. These are CPU composites and nominal downscales, not Godot or Android acceptance.

Claude may use the points for an isolated prototype. Eren and Astra must decide final constellation identity, placement and line treatment before any overlay is promoted. The earlier small Cup drawing may better serve the story visually, but its close nodes require a separate interaction method rather than these large touch targets.

Regenerate under the art lease: `python tools/phase3/nyx_presentation.py`. Runtime allowlist remains empty.
