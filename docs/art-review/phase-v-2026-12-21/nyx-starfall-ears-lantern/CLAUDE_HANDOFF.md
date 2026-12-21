# Nyx Ears/Lantern engineering handoff

**Status:** registered technical candidates only. Eren/Astra shape review precedes runtime use. Do not promote the candidate layers to a production allowlist yet.

**Art branch:** `art/technical-production-phase-v` (commit in Studio delivery). **Manifest:** `assets/art-prepared/nyx-starfall-ears-lantern-study-v1/manifest.json`. **Visual review:** this directory's `README.md` and two four-stage 363 px sheets. All paths are relative to the art checkout.

Starfall source canvas is **1190 × 1322**, origin at upper left, x right and y down. Source SHA-256 is `0cbaeb02c92b0991a92705e97db4298fc30e05c94971210c2e209876536456cd`. Each candidate has three alpha-tight group trail PNGs and four stage replacement star PNGs, with exact source-pixel origins/sizes/hashes in the manifest. At a displayed image width of 480 logical px, multiply source coordinates by `480/1190`. Scale and offset layers with the same transform as Starfall. Draw only completed group trails 1..N and exactly one stage star texture. The unselected stage has no trails.

Suggested activation regions follow the previously discussed MSG-0068 pattern: only the next group is active; union 84-source-px circles around its new visual nodes plus their hull. The alternative **Wake the stars** button should advance the same whole group. These visual nodes are not individual precision targets. For Ears, new node indices by group are `[0,1,2,3]`, `[4,5,6,7]`, `[8,9,10]`. For Lantern, `[0,1,2,3,4]`, `[5,6,7,13]`, `[8,9,10,11,12]`. Use the manifest for coordinates; do not reuse Cup's points. Reduced motion can swap stages instantly. Existing tale interruption and save behavior remain Claude-owned.

Use lossless straight-alpha RGBA, no premultiplication, no alpha-border fix, no mipmaps or size cap unless the existing Starfall path requires a documented exception. The actual game still needs import readback, visual alignment in the live renderer, Android-scale text and touch evaluation, and saved-memory regression. The proofs here establish only deterministic CPU art composition.

The user-supplied story contract is: unlock after Nyx arrives and all five island story pages are discovered; do not require completion of other familiar stories. Present one of Cup/Ears/Lantern routes, three sequential awakenings, immutable selected memory, and Grimoire title **Out of Earshot**. Permanent route IDs and detailed narrative integration depend on story approval confirmation and Claude's authored contract.
