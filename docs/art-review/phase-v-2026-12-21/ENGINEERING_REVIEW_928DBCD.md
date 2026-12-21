# MSG-0066 — Wisp E and Cinder art integration review

**Decision: accept the technical artwork integration at `feat/wisp-morel-integration@928dbcd` for the existing inaccessible drafts.** No artwork correction is requested. This is visual and source/import acceptance of the selected pieces, not tale, device, final release or human play-quality acceptance.

Evidence: all five desktop Godot captures in `C:/Users/Aaron/CoderViber2/Moonburrow-Studio/handoffs/claude/phase-v-928dbcd` were opened and inspected individually. Wisp left/centre/right are each 640 × 711; Cinder hearth/shade are 736 × 1639 portrait UI captures. The selected art manifests are `wisp/manifest.json` and `cinder/manifest.json` in this directory.

## Wisp E

- The imported Moonwater, FP3 and all four E pieces have exact SHA-256 identity with the art manifests (6/6 files). `air-halo.png` was renamed `air_halo.png` only. The registered reflection/glow/halo/lantern coordinates for all three positions match the selected manifest. Draw order is background 0, reflection 10, glow 20, halo 25, lantern 30.
- All four E `.import` records use lossless mode 0, no mipmaps, no alpha-border fix, no premultiplication and no size cap. The individually prepared pieces retain their verified transparency and registered dimensions.
- In all three captures the warm lantern is legible against the cool water, the reflection sits immediately below it, and the halo stays centred without a visible hard edge or overlap defect. Left remains clear of nearby reeds; centre is over open water; right remains visible beside the doorway reflection. No clipping was observed.
- A pixel comparison to the CPU 640 × 711 selected proofs yielded mean absolute RGB difference **1.56–1.57 / 255** across the full frame. Renderer capture and CPU proof are therefore not byte-identical; direct visual inspection found no displaced component or color/material regression.

## Cinder

- Nook, quilt and contact shadow have exact SHA-256 identity with the selected art manifest (3/3 files). Both fixture positions match the approved offsets: hearth quilt `(289,325)`, shadow `(297,349)`; shade quilt `(784,325)`, shadow `(792,349)`. Background precedes shadow, which precedes quilt.
- Nook/quilt/shadow imports use lossless mode 0, no mipmaps, no alpha-border fix, no premultiplication and no size cap. The art remains on the original 1280 × 801 registration canvas.
- Both captures show the quilt grounded on the bench with its contact treatment, without clipping or incorrect occlusion. The hearth and shade placements remain visibly distinct at the shown UI scale. Cinder appears in a separate supporting portrait above the nook, not composited onto the quilt, as required.
- The shade screenshot still displays `[Stand-in: shade.]`; this is draft fixture text and should remain player-inaccessible until Astra's narrative contract. It is **not** an artwork defect. There is substantial unused vertical space around the draft presentation; any eventual layout adjustment belongs to Claude's UI work and does not block art staging acceptance.

Claude reported 73 passing suite steps; Codex did not rerun them or use the Android device. The five captures are desktop renders at Moto G-like dimensions, not phone captures. Current Wisp and Cinder narratives remain gated. The next technical-art check is a live player-facing and Android review after Claude integrates the approved story contracts.
