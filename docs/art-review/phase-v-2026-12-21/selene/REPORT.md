# Selene Phase V gallery study

**Superseded decision:** Eren approved this right-hand surface treatment and the paired concept for further development. The scaled FP2 paired proof remains exploratory pending Astra's [dedicated Selene portrait](../selene-portrait-intake/ASTRA_BRIEF.md). The assessment below records the earlier comparison evidence.

The right-hand saved Keeper snapshot direction is approved for further production. These are review proofs, not runtime textures. `natural.png` is a synthetic representative Keeper; a real saved appearance must be rendered from the player's immutable snapshot.

The approved SELENE-04 V1 environment remains the 1586 × 992 base. The existing right arch mask bounds are `(900,133)–(1365,740)`; left arch bounds are `(319,133)–(784,740)`. The 480 × 300 proofs represent a realistic small landscape presentation. Native, small and enlarged edge proofs are in this directory; source and output hashes and the complete recipe are in `manifest.json`.

## Technical assessment

- `right-neutral`: exact center-fill portrait behind the established frame. The face and hair are clear, but its flat surface reads slightly more like a live insert than a painting.
- `right-surface`: 92% snapshot plus 8% of the painted wall surface, a small upper-left warm and lower-right cool gradient, and 1.2 px constrained mask softening. At native and 480 px size it remains legible and retains the selected appearance. The painted frame hides the image boundary; the enlarged inspection shows no protrusion beyond its inner edge. Recommend this restrained surface treatment for Eren's review, with the right-side snapshot concept already approved.
- `paired-surface`: Selene FP2 appears in the left frame with the Keeper on the right. It reads clearly at 480 px and does not cover the established frame. **Exploratory: requires separate Eren approval** before production adoption. The pose still reads as a character placed in a frame, so a dedicated portrait painting may ultimately be preferred.

The generator asserts every pixel outside the two arch masks is unchanged from SELENE-04 V1 and every pixel outside the right mask is unchanged in `right-surface`. No source image or saved snapshot was modified. Re-running the generator produced the identical manifest SHA-256 `f56f869b6d5a3f076cc2531f5c12a6a882f973d58bb4446bc172ff676776e9c2`.

Claude's implementation should keep empty and right-snapshot routes, use an immutable saved Keeper render, apply the right mask and painted frame after the portrait, and keep the surface weights adjustable. No paired-route save field is justified until narrative and artistic review. No Android observation is claimed.
