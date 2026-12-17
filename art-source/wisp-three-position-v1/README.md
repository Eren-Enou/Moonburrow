# Wisp approved-source technical preparation

The exact latest approval in approval.json authorizes allthree positions using the refined reflection/glow. Earlier FP3 approval andoriginal source references are retained in art-source/wisp-reflection-v2 andcentral review9c1310f. Source paintings/FP2 are unchanged;no image generation occurred inthis preparation.

`derived/approved-combined-display.png` is the exact scaled/opacity-adjusted effect used in the approved centre review. `masks/glow-weight.png` records the complementary alpha factor. `derived/fp3-clean-native.png` retains cleaned source alpha while preserving reliable native pigment. Cropping/resampling/centred display transforms andsource hashes are in the review assets/inputs records. These files are technical source material, not runtime resources.

Canonical executable pipeline:tools/wisp_three_position in the game-art worktree. Five runtime resources only:original Moonwater, lantern, reflection, glow, FP3. The existing H5 master is already integrated byClaude. The alpha split preserves the reviewed static appearance within1/255, not a new lighting/painting design. Raw generated source andprompt remain unchanged in the prior review package.
