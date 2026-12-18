# Velvet ivory: material-separation source request

**Status: blocked; correction not delivered.** December 17, 2026. Branch `art/velvet-ivory-correction`, from department checkpoint `fa2ea9d`. No approved source, existing derivative, shipping catalogue or engineering file changed. Rejected tests are not integration assets.

Published investigation: **`c1b2560`**, pushed to `origin/art/velvet-ivory-correction`; subsequent documentation records this publication only. Worktree lease is released at final handoff; verify `status` before resuming.

## What is already decided

Ivory applies to the primary fabric. Gold embroidery, eye rims, pink botanical decoration and ornaments retain their painted colors. Keep the current fixed-variant contract: three 640×320 mask PNGs at `(320,240)` on the unchanged 1280×720 worktable; ornaments remain 160×160 at `(560,312)`. No new art style, colors, ornament choices, geometry, saved IDs or Phase II framing is proposed.

## Why this investigation stopped

The previous numerical mask selects dark saturated pink. Its brightness cutoff misses bright mulberry cloth, including the central bridge. It also contains no authoritative material labels. Source hues overlap between cloth, pink painted petals and some dark embroidery edges.

A bounded test removed the dark-value cutoff, mapped fabric value toward the existing scene ivory `(0.96,0.93,0.85)` and protected rose decorations with spatial regions. It improved the ivory appearance and removed much of the source stain, but **failed the approved-art preservation requirement**:

- [Moth rejected test](../../../art-source/velvet-ivory-investigation/rejected/A.png): parts of the pink leaf/petal interiors became ivory. Those are decoration, not permission to recolor more fabric.
- [Rose rejected test](../../../art-source/velvet-ivory-investigation/rejected/B.png): broad protection regions keep mulberry textile halos around the flower and buds.
- [Crescent test](../../../art-source/velvet-ivory-investigation/rejected/C.png): the simpler decoration separates more cleanly, but this does not establish a valid correction for all three masks.

These failures show that this color-threshold method is insufficient. They do not prove an exact manual separation is impossible or justify replacing the approved painting. No claim is made that cream brightness or the perceived mint cast has received creative approval.

## Specific source deliverable needed

Please supply **artist-confirmed primary-fabric masks for VELVET-06A, 06B and 06C**, or equivalent separated fabric/trim layers from the approved illustrations. No new illustration is requested.

For each mask:

1. Register to the existing **unprojected prepared source, 640×320** (`assets/art-prepared/hex-velvet-v1/VELVET-06A.png`, B and C likewise). Do not crop, stretch or change silhouettes.
2. Use 8-bit grayscale: white = recolorable textile; black = preserved decoration, outer/eye rims and transparent eye holes. Use intermediate values only at actual mixed-pigment boundaries.
3. Include bright mulberry textile and the central bridge as fabric. Explicitly separate the moth's pink leaf/petal interiors and the rose's flower/bud silhouettes from adjacent fabric; preserve their painted color.
4. Preserve the crescent's gold stars, moons, scrollwork and rims. Resolve mixed cloth/trim boundary pixels in the mask rather than inventing new paint.

The source deliverable confirms the precise semantic boundary that the flattened colors alone do not encode. If the intended treatment instead recolors any botanical infill, that is a new artistic instruction and must be stated explicitly; no such change is assumed.

## Engineering handoff

**Copy no files from this investigation into runtime.** [Integration status](integration-status.json) has an empty runtime allowlist. Existing 18 variants, imports, scene IDs/positions, shadows, ornaments and historical manifests remain authoritative and unchanged. The ivory issue remains open.

Once the separation is supplied, technical art can replace only the three ivory derivatives, preserve the existing alpha and registration, retain brush-value texture with an explicitly documented ivory mapping, and rebuild all 12 ivory/ornament states beside sage/source comparisons. Then validate exact import readbacks, current-domain composition, other-color and source preservation, reproducibility and actual phone appearance. No engineering integration or new creative approval is implied by these rejected images.

Actual checks here: 24 historical prepared/mask inputs are byte-identical to `fa2ea9d`; three approved central source hashes match inventory; all three rejected prototypes retain 640×320 dimensions and the existing alpha exactly. Rejected image hashes reproduce byte-identically. These are CPU/source checks only; no new Godot import, GPU, Android, save, memory or human acceptance tests were performed.

Reproduce under the exclusive art lease with `python tools/agent_session.py run --agent codex -- python tools/velvet_ivory_investigation.py`. Recipe: existing ignored Pillow/numpy/OpenCV environment; frozen approved central source bytes; no image generation or external reference uploads.
