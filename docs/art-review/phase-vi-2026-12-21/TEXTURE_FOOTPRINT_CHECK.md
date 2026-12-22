# Release-focused texture footprint check

Read-only inspection of game `feat/wisp-morel-integration@d679701`, December 21. These are file dimensions and **calculated uncompressed RGBA base-level ceilings**, not measured GPU residency, APK contents or Android performance.

| Selected group | PNGs | Compressed disk | Sum of RGBA base levels | Result |
| --- | ---: | ---: | ---: | --- |
| Morel modular garden directory | 26 | 2,579 KiB | 6.00 MiB | Cropped layers are already used; the approved 1 × 1 sentinel is omitted because equivalent empty states are supported. No full-canvas layer regression found. Actual frame uses a subset, so the sum overstates any one arrangement. |
| Wisp approved luminosity E pieces | 4 | 57 KiB | 0.28 MiB | Lantern, reflection, glow and halo are cropped and shared across three placements. Registration does not require three duplicate copies. No further crop warranted. |
| Cinder nook directory | 3 | 2,101 KiB | 4.35 MiB | One 1280 × 801 opaque environment plus small quilt/shadow pieces; full canvas is justified for the environment. |

The Wisp directory also preserves older pre-E `lantern.png`, `reflection.png` and `glow.png` files, about **50 KiB compressed combined**. The current `content/tales.json` references only the four `luminosity_e` effect pieces. Their presence is a possible package-cleanup opportunity for Claude **only after** export membership and older-save/fixture references are checked; the present saving is too small to justify release risk or art deletion. The art department has made no game-file change. There is no demonstrated P0/P1 texture-memory issue in these selected kits. Measure APK residency or actual device memory before changing import compression or resource loading.
