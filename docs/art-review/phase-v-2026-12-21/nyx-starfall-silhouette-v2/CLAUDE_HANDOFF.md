# Nyx V2 technical handoff

**Status:** Ears and Lantern V2 shape candidates for Eren/Astra review. Keep V1, V2 and Cup outside the production runtime allowlist until the relevant shape and story gates are resolved. Do not change the approved Starfall painting or saved identifiers.

Art branch: `art/technical-production-phase-v` at the commit provided in Studio delivery. V2 manifest: `assets/art-prepared/nyx-starfall-silhouette-v2/manifest.json`; V1 manifest: `assets/art-prepared/nyx-starfall-ears-lantern-study-v1/manifest.json`. Review: this directory's `README.md` and four V1/V2 comparison sheets.

The 1190 × 1322 source coordinate system and draw rule are unchanged: display Starfall, active group trails 1..N, then exactly one stage replacement star layer. Use the manifest's top-left origin for each alpha-tight crop, scaled with the same transform as Starfall. The three group activation sequence and visual node counts are unchanged from V1, so the existing whole-group touch implementation can be evaluated with updated group hulls. Keep generous touch regions and the accessible button alternative; no precision tap should depend on individual stars. The story unlock, immutable memory, Grimoire title and interruption behavior remain application responsibilities under the user-supplied interaction contract; story-text approval was being clarified separately.

Technical validation passed for source integrity, exact V1 preservation, genuine transparent edges, crop registration, output hashes and deterministic regeneration. The 363/480 px comparisons are CPU proofs. Claude should confirm actual Starfall alignment, group hit regions, dialogue-safe framing, import behavior and phone readability only after Eren approves the silhouettes for selective integration.
