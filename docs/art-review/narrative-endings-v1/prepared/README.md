# Approved ending textures • technical handoff

Eren selected CINDER-ENDING-01A-hem, CINDER-ENDING-01B and WISP-ENDING-01 from 7a68d86. The three authoritative PNGs remain byte-identical in [candidates](../candidates/). The earlier hearth original is [archived as superseded](../archive/superseded/CINDER-ENDING-01A.png). The [manifest](manifest.json) pins the approved source and prepared texture digests.

## Claude • intake

Copy only the six files under [payload/assets/tales/endings](payload/assets/tales/endings/) to the identical project-relative path. Each WebP travels with its Godot-generated import sidecar. Use a Texture2D resource with linear filtering, centered aspect containment and a size determined by the available safe width. Import losslessly, no mipmaps, size_limit 0, no premultiplication, alpha-border fixing or 3D auto compression. Keep all review material outside the game export.

Use the existing recorded quilt choice in cinder_keeping. Select cinder_hearth for hearth_end, cinder_shade for shadow_end. Verify the record actually contains the value before consulting a helper that supplies defaults. For wisp_lanterns select wisp_windowsill on home_again, through Finish and in the completed Memory. Keep all three Moonwater placements and the far-bank beat. The selected painting should appear immediately above the closing prose in show_result and above the remembered text in remember. Maintain 18 logical units art inset, 28 narrative inset, accounting for safe areas and scrollbars. Suppress the standalone character portrait only when the integrated illustration resolves. Offer expanded viewing only in completed Memories and restore scroll/focus on Back. Keep the confirmed quilt activity, earlier Sleeping Loaf beat, record-specific text, rewards, retell and existing presentation for missing art or unsupported records. Resolve art at display time without save migration.

**Approved wording for Claude to implement:** “One hind foot slips off the quilt and onto the bare wood.” Verify the ending, memory and retell display the corrected line. This package makes no application edits.

## Codex CLI • independent verification requested

Check source and derivative hashes, import at the payload paths in an isolated Godot 4.5.2 standard project, and compare the full-frame and detail proofs. Return your disposition to Eren and Claude referencing this package, with discrepancies by image and display width. For later authorized integration, check both Cinder placements and Wisp across all placements, narrow scroll behavior, fallback, and Memory-only expand/return. No device action is requested here.

## Local evidence

Pillow Lanczos reduced each 1536 × 1024 RGB master to 1152 × 768. Lossless WebP round-tripped exactly to those reduced pixels. Godot decoded all six imported textures identically to the corresponding source image. A native desktop Compatibility viewport rendered 24 master/derivative pairs at widths 327, 444, 504, 540, 672, 720, 1344 and 1440. The first three model 363/480/540 logical pages. The latter four model inset and expanded views at the earlier Moto G and S26 Ultra desktop-capture resolutions. Actual app safe areas can reduce those widths.

At 327 px both hind feet have visible oak contact, the repair remains traceable from each forepaw, and the free hem reads against its lining. Wisp’s two dust marks remain distinguishable beside the brass and lit glass. In the 1440-wide expanded rendering, the 1152 source is enlarged 1.25×. The smallest fur strands and grains soften slightly. The stitch boundaries, curled hem and candle core survive. Recommend using the derivatives for both views. [Narrow pairs](proofs/godot-pairs-327.png) · [480-page pairs](proofs/godot-pairs-444.png) · [540-page pairs](proofs/godot-pairs-504.png) · [Expanded crops, master above derivative](proofs/memory-detail-1440.png)

Three WebPs total 3,406,112 bytes. The three imported CTEX files total 3,511,770 bytes versus 6,019,022 for imported masters. At four bytes per texel, GPU storage is estimated at 3.375 MiB per derivative versus 6 MiB per master, 43.75% less. All three resident would be 10.125 MiB. Load the selected plate on demand. These figures exclude renderer overhead and are distinct from measured process memory or final APK size. [Measured import sizes and render comparisons](host-results.json)

Reproduce with prepare.py and verification/check.py ENGINE under the worktree lease. The latter creates an isolated project in .tools, imports the original master references and dedicated payload, and regenerates the proof sheets. The direct source reads in the fixture are desktop comparison oracles. The game consumes imported Texture2D resources. Packaging, integrated rendering, Android acceptance and independent technical disposition are separate from this host check.
