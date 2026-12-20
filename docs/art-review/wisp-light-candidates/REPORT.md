# Wisp luminosity comparison — MSG-0025

Review-only studies from approved Moonwater V2. [Fifteen 640×711 views](all-candidates-640.png) show A/B/C/D/E by row and left/centre/right by column. Each folder has individual phone views, display-pixel crops and 4× details. I opened E in all three positions and its enlarged centre detail before this assessment. [Manifest](manifest.json) records each PNG SHA-256, size, top-left coordinate and draw order on the 1188×1320 canvas. Runtime allowlist is empty.

| Candidate | Change | Phone-size result |
|---|---|---|
| A current | Exact approved pieces. | Candle is visible but subdued. |
| B warm window | Local warmth within the same 79×155 lantern. | Almost indistinguishable from A at 640 wide. |
| C water light | Reflection alpha 1.32×, glow alpha 1.55× in their original frames. | Water contact grows brighter; lantern itself still reads subdued. |
| D combined | B + C. | Similar to C. |
| E visible halo | Brighter candle/window plus a **separate 160×220 air halo** behind the lantern; C's water change retained. | Lantern now reads as lit at 640 wide, especially [centre](E-visible-halo/centre-detail-4x.png). It may be too luminous for the restrained painting. |

E's air-halo top-left positions are left **(206,546)**, centre **(491,546)**, right **(776,546)**. Draw it after reflection and glow, before the lantern. Other frames and anchors stay unchanged. The halo warms nearby reeds at left and the door/moon reflection area at right; the right position also sits beside the strong reflected moon. Those are the artistic costs of making the light unmistakable.

**Recommendation:** compare A and E directly for Eren's desired brightness limit. B–D show that a water-only or glass-only adjustment does not solve the nearly unlit phone impression. E is a deliberate upper-bound study, not a production choice. No approved original, runtime resource, narrative meaning or saved identifier changed; Android and Eren acceptance remain open.
