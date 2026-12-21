# Wisp — Where the Lanterns Go: technical art contract

Eren approved the [exact supplied creative-review text](EREN_APPROVED_TEXT.md) on December 21. This document interprets **visual staging only**. Claude owns gameplay, page flow, saved IDs, runtime rendering and Android; Astra remains the creative source owner. Existing Wisp design, Moonwater V2 painting and luminosity E are unchanged.

| Tale beat | Current artwork and visual rule | Art dependency |
| --- | --- | --- |
| Invitation / Sanctuary windowsill | Existing Sanctuary and WISP-00 H5 can support the text. WISP FP3 holds the lantern in **both paws**; it is a supporting portrait, not a literal painting of the lantern tucked under one arm or the dust rings. Avoid presenting it as an exact action diagram. | None for a text-led scene. New painted windowsill/dust-ring art was not requested. |
| Walk to Moonwater / Wisp's conversation | Approved 1188 × 1320 Moonwater V2 with approved WISP-03 FP3 supporting pose where it does not obscure water and dialogue. The FP3 artwork is 410 × 512 RGBA, SHA-256 `4767c2771973fbd2b004fb53c9a9a7cdd50c40c68b67507a2f07aead7c7033e3`. | None. Runtime crop and pose placement require a live capture. |
| Set it afloat: left, centre or right | Use exactly one selected luminosity E lantern plus its **registered reflection, glow and air halo**. Draw order: Moonwater, reflection, glow, air halo, lantern. Keep all four pieces moving together during free preview and confirmation. Display only the matching passage after confirmation; do not composite alternatives simultaneously. | Prepared assets and exact hashes in [E manifest](../phase-v-2026-12-21/wisp/manifest.json); Claude owns scene state and interaction. |
| Other bank | Leave activity view first. The passage asks for a momentary gold pinprick **between far-bank reeds** and then darkness. Do not draw a second lantern, a second water reflection or a new motion sequence. Technical art prepared a separate [40 × 40 RGBA micro-glint study](glint-study/manifest.json) at Moonwater source origin `(536,328)` (centre `(556,348)`), plus native, 640 × 711 and enlarged proofs. The dot is a review derivative and stays off the runtime allowlist pending visual acceptance. One static still on the first sentence, followed by plain Moonwater on the blink, is enough if used. | No new original painting is demonstrated as necessary. Engineering may keep the beat text-led until the optional glint is reviewed. |
| Return and Grimoire | The dust circles, cloth and a possible future lantern are **narrative details**, not an instruction to generate or bake a second lantern. A saved placement memory can use the existing selected composition if a painting is shown. | None from technical art. |

### Moonwater registration

All source positions below use top-left coordinates on the unchanged **1188 × 1320** Moonwater canvas. No individual piece may be scaled or offset independently. The environment SHA-256 is `98f0b6aff5bad2691c174d064e9c2ac5a03409280fe6a9936524f8e08d2b6c7c`.

| Position | Reflection | Glow | Air halo | Lantern |
| --- | --- | --- | --- | --- |
| Left | `(218,725)` | `(218,707)` | `(206,546)` | `(246,579)` |
| Centre | `(503,725)` | `(503,707)` | `(491,546)` | `(531,579)` |
| Right | `(788,725)` | `(788,707)` | `(776,546)` | `(816,579)` |

Prepared cropped RGBA pieces: `assets/art-prepared/wisp-luminosity-e-v1/` (`lantern.png` 79 × 155; `reflection.png` 134 × 142; `glow.png` 134 × 52; `air-halo.png` 160 × 220). Keep lossless straight alpha, no premultiplication, alpha-border fix, mipmaps or size cap. Approved E native and 640 × 711 composites remain in `docs/art-review/phase-v-2026-12-21/wisp/` and were previously independently reviewed against engineering's technical fixture. CPU comps and desktop captures do not prove a final player path or Android acceptance.

### Acceptance on the integrated tale

Technical art will inspect: (1) FP3/H5 appropriate to each beat without implying a fixed Keeper appearance; (2) all three free-preview positions and exact reflection/glow/halo/lantern registration; (3) confirmed passage matching the chosen placement and enough uninterrupted viewing time; (4) transition to the far bank without a second lantern or lingering placement layers; (5) optional glint visible as a **tiny** far-bank cue, absent on the following dark sentence; (6) Journal/Grimoire framing and portrait phone readability; (7) source hashes and import settings. Claude supplies desktop Moto G and S26 captures and tale-walk pictures after integration. Eren separately conducts human phone/audio acceptance. No final release claim follows from technical-art review alone.

The micro-glint is intentionally reversible and **not included in production allowlists**. Its generator `tools/phase5/wisp_far_bank_glint.py` pins the Moonwater source and asserts exact pixels outside the sprite's alpha support. Rerun manifest SHA-256: `07bffd766b76cb1dcf5a42482983dc375e613775a78f0d1ef11fc86f0220b2c9`.
