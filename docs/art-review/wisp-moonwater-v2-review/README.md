# Wisp — Moonwater V2 registration review

The developer selected approved `approved/environments/Moonburrow_Moonwater_V2.png` for *Where the Lanterns Go*. This supersedes the older backdrop selection for future integration, while preserving the original package. These new placements await visual review; Claude's existing handoff has deliberately not been changed.

The V2 source is 1188 × 1320 and is retained at native proportions, with no crop, stretching or repainting. The approved lantern, reflection and local glow are reused at their existing pixel scale. Lantern base contacts are left (285,730), centre (570,730), right (855,730). All three sit in water below the far bank; reflection and glow follow the same translation as the lantern. Exact cropped-texture top-left coordinates and hashes are in `registration.json`.

- Full-resolution composites: `WISP-V2-left.png`, `WISP-V2-centre.png`, `WISP-V2-right.png`.
- Each has 533px and 363px-wide previews; `three-positions.jpg` compares all three.
- Verified source SHA-256 against the approved inventory, exact background pixels outside overlays, unchanged upper scene, and unchanged existing Claude handoff.
- Inspected the comparison sheet. The right position shares the door's reflected-water area; this is a visual review consideration, not a change to the source painting.
- These are static Pillow composites, not new Godot, GPU or Android evidence. V2's portrait framing and larger native texture require separate app integration validation after this review.

No new generation or redesign. Original WISP-02, FP2, the prior three-position package and the current integration handoff remain unchanged. Reproduce in the game-art worktree with `python tools/wisp_moonwater_v2_review.py` under its writer lease/run wrapper. The central copy of the recipe is archival and expects that worktree layout.
