# Phase III engineering reconciliation

## P0 — provisional MB-0002 import does not pass startup validation

The read-only captured working copy at HEAD `81cd9aa` includes uncommitted MB-0002 data/code. It is not a released-build claim. An isolated native startup with that captured copy reports:

- `Scene morel_dream_habitat: option moss draws nothing`
- `Scene morel_dream_habitat: option open draws nothing`
- Three `effect ids must be unique and present` errors.

The invalid-content guard aborts `app._ready`; later null-overlay errors are consequences, not independent artwork defects. Preserve empty moss/open semantics, but express them through the existing explicit empty-option convention (rather than adding painted moss/sky or restoring the sentinel unnecessarily). Give each effect the IDs required by the actual scene validator. Keep the authoritative outcome mapping and artwork registration unchanged. Claude owns the implementation and should rerun the actual content validators after completing the import.

Evidence: captured file SHA256s in `snapshot.json`; registration/pose comparison in `morel-intake.json`. Source ZIP is verified in place at `C:/Users/Aaron/CoderViber2/Moonburrow-Studio/zips/MB-0002-Morel-Production-Handoff.zip`, expected SHA256 `c5be46efd02c909dbcddfc7315d9bc8cd494c4ec81a040bd14c850ed78e3cd07`. No duplicate ZIP/extraction/Studio record was created. That directory is now Eren's canonical shared Astra delivery location; Claude owns intake and objective registration.

All26 painted resources and the seated Morel illustration already match the supplied technical contract. No new garden painting or restaging is requested. The native visual audit uses committed `81cd9aa` separately because this uncommitted content cannot currently initialize the UI; it must not be mislabelled as a successful working-copy capture.
