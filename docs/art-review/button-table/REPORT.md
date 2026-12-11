# Button — A Place at the Table: technical artwork review

December 11, 2026. **Ten interchangeable artwork candidates are prepared for artistic review. They are not production-final or integrated into the game.** Work is isolated to Moonburrow-Art on art/button-table-technical, starting at 47359be. Source-preservation checkpoint: 3bfa8e2; registration checkpoint: 2f9ecf8; final matte correction: cd73e68. Claude's application checkout, Atelier work, saves, signing and Android device were not modified or controlled.

Open [the complete gallery](index.html) for all27 combinations, full1280×800 composites and all108 requested-size previews. The default is rose velvet / wildflower porcelain / lantern. The three contact sheets retain every combination, including celestial porcelain on midnight blue. There are no optional treats, tea-fill overlays, characters or additional tales.

## Sources and authority

All14 supplied paintings match the source manifest's SHA-256, dimensions and RGB mode. Originals, alternates, work order, questionnaire and narrative are archived under art-source/button_table. The inbox itself is unchanged. All sources are flattened RGB paintings; there were no hidden alpha/shadow layers to recover. Existing WebP profiles identify sRGB; untagged foundation PNGs are interpreted as sRGB. Final PNGs embed the stable supplied sRGB profile.

The revised bare table is the definitive geometry. Its output is exactly the original full image resampled to1280×800, with no retouching, local warp, furniture replacement or V4 cushion/leg pixels. V4 is retained only as an appearance/composition reference. Original generation tool, prompts and licensing terms were not supplied; provenance is recorded as developer-supplied paintings, without invented authorship or license claims. No new artwork was generated.

## Spatial registration

One full-frame coordinate system is documented in derived/coordinate-system.json:1280×800, origin/pivot top-left, x right and y down. The hand-traced tabletop polygon follows the revised base, approximately centered at(560,414). All registration is baked into the PNGs. Runtime offsets, per-option scaling, clipping masks or additive lighting are unnecessary.

| Subject | Canonical source-frame anchor |
|---|---|
| Teapot foot | (282,349) |
| Keeper cup and saucer foot | (385,435) |
| Keeper separate plate foot | (500,536) |
| Keeper napkin anchor | (275,474) |
| Smaller right cup and saucer foot | (846,398) |
| Right separate plate foot | (822,485) |
| Right napkin anchor | (959,448) |
| Centerpiece foot zone | approximately(610,365) |
| Future shared-treat space, no artwork produced | ellipse center(670,480), radii(60,32) |

**Substantial adjustment requiring review:** the cloth references have shallower tabletop planes than the revised base. A per-column local warp expands their top surfaces to the traced bare tabletop while compressing the hanging band. The extracted back edge is registered directly; source hems are retained with a12px downward allowance. Rose front-fold registration uses source center/radii(558,369,479,100), moss(558,385,479,116), blue(558,382,479,113). This changes fold/embroidery proportions, especially on rose velvet; it is not a literal cut-and-paste reproduction. Review the prepared default against both references in authority-comparison.jpg.

Porcelain is extracted as seven groups per set: one pot, two cup-and-saucer groups, two independent dining plates and two napkins. The oversized mismatched Keeper plate is uniformly scaled90%, Keeper cup93% and right cup87% into the common placement scheme. Other groups use translation only. The smaller right setting remains on the cushion side. Early overlap checks prompted additional spacing; final opaque component masks have no cup/plate/napkin collisions. All nine tea/centerpiece pairings are clear, the future-treat region is clear of objects, and the cushion's protected core is untouched.

## Extraction, edges and lighting

Cloths and porcelain use separately fitted semantic polygons and foreground/background trimaps with seeded GrabCut refinement. Explicit source-traced holes preserve handles. A broad color-only porcelain experiment was rejected because it removed legitimate motifs and retained stray background; it is not the delivered extraction method. Simple background subtraction was not used as the sole mask.

Antialiased edges use nearby definite subject colors to remove room/fabric fringe. Thin structures fall back to their own nearby un-eroded source paint, avoiding remote flower/jug colors. Source masks and registered pigment are retained independently. Exterior transparent RGB is zero. The nine overlays have genuine alpha, not painted checkerboards or opaque scene patches.

The final neutral-field inspection exposed residual opaque source-shadow pixels beneath saucers and at plate edges. A restricted under-foot boundary pass now follows bright porcelain/linen edges with a1px ink allowance, removing those embedded fabric-shadow pixels before the independent neutral shadow is applied. It does not perform broad hue removal across motifs, handles or ribbons. Source-pixel regression samples retain the real rims while rejecting the identified shadow locations. The unsuccessful pre-cleanup edge plate is retained separately.

The flower jug, handle, individual blossoms, botanical gaps and fern are separately bounded. Fine stems use source-color-guided paths within10px hint corridors and up-to3px local source-color registration. **Explicit micro-reconstruction:** a1px-wide stem seam from source(437,224) to(442,224) bridges the faint window-trim crossing using endpoint colors. This repair is recorded in recipes.json. Final source-mask diagnostics connect all six sampled blooms to the jug; this is connectivity evidence, not botanical/artistic acceptance by itself.

Lantern v2 and star v3 are the delivered appearance sources; earlier variants are preserved, not substituted as if identically registered. Lantern handle/tracery openings are real alpha. Glass panes use bounded, low-alpha champagne approximations and source-derived detail instead of opaque red-cloth crops. Candle and metal paint remain source-derived. The star's complete five-point silhouette is preserved, with modest RGB.97/1.05/1.22 adjustment toward champagne.

**Reconstructed effects, not recovered original layers:** tea/centerpiece contact shadows are local, soft, neutral translucent components. Lantern/star illumination uses localized ordinary-alpha champagne pools. Each option keeps separate pigment, contact-shadow and illumination PNGs for editing; the required game overlay flattens those components. No removable light is added to the base or cloth. Intrinsic gouache shading and warm reflected colors in the supplied objects remain part of their paintings. Exact original glass transmission or physical relighting cannot be inferred from a flattened image.

## Actual validation

| Check | Evidence |
|---|---|
|14 source images | Hashes/dimensions/modes verified; originals unchanged |
|10 game assets | Exactly1280×800, PNG RGBA8, embedded sRGB, straight alpha |
|File budgets | Base1,729,015bytes; largest overlay542,746bytes; all overlays below1MB and base below2.5MB. Exact final sizes/hashes are in asset-manifest.json |
|Component/alpha/spatial/review checks |376 pass, zero failures/warnings in validation.json |
|Real transparency | Transparent surround, clean zero-alpha RGB, open sampled handles, translucent lantern pane, no frame clipping |
|Geometry | Exact resampled base; cloth covers the protected inner tabletop; cushion/treat clearance and separate object footprints checked |
|Editable component assembly | Each final overlay exactly recomposes from its saved pigment/shadow/illumination components |
|Review coverage |27 full composites and108 previews:1067×667,800×500,533×333,363×227; no combinations discarded |
|Repeat preparation |101 asset/component/metadata files reproduce byte-for-byte |
|Godot import/readback |Ten 1280×800 textures match source PNG pixels exactly; all 27 Godot CPU composites agree with Pillow source-over, maximum observed difference 2/255 (test tolerance 3/255) |

Use the delivered lossless .import settings for the reviewed pixel reproduction: no mipmaps, size_limit0, no premultiplication, detect_3d/compress_to0 and **process/fix_alpha_border=false**. Godot's automatic border fix initially changed cleaned colors (default comparison maximum9/255); the corrected setting preserves imported pixels exactly. This is an asset-import setting, not a new application compositor. See godot-import-check.json and the retained failed diagnostic. GPU linear filtering at actual draw sizes is still unverified: check thin edges against dark/light fields on the device. If transparent-RGB extrusion is needed to avoid a filtering fringe, prepare it as an explicit revised variant and refresh the review fingerprints rather than silently changing importer behavior.

One selected four-layer RGBA8 table represents16,384,000raw texture bytes (15.625MiB), by arithmetic only. Actual app memory, texture residency, GPU blending/filtering and phone performance have not been measured here.

## Artistic inspection and remaining limits

All27 cases were inspected on the three labeled533px-per-cell sheets. Neutral-background edge plates, the default full frame, the V4/base comparison and nominal mobile previews provide additional review evidence. Celestial porcelain remains visibly distinct on midnight blue in cases25–27. No gross background rectangle, table shift, duplicated room, cup/plate collision or cushion obstruction is visible in the inspected current sheets. Earlier clipped porcelain, truncated star, detached stems and exposed back wood are retained as unsuccessful diagnostic examples, clearly separated from final captures.

Review remains necessary for the cloth warp's compressed drape/embroidery, source-painted warm reflections on cool cloth, fine porcelain/filigree edges, the small botanical repair and approximate glass/shadow/light behavior. The 363–1067px previews are desktop nominal-size images, not actual UI or Android captures. Tiny flowers and motifs naturally lose detail at 363px. No physical Android, human enjoyment, final release or live application acceptance is claimed.

All mask, stem and source-foot coordinates in the recipes refer to the normalized1280×800 reference grid. The original1585/1586×992 masters remain unchanged. Historical passing counts in CHECKPOINT_02.md describe that earlier candidate; final validation and exact assets are identified by the current manifests and delivery audit.

Next: developer artistic review of the exact hashed files and27 compositions. Only after approval should Claude stage the10 resources using the existing tale kit, preserve retired-option behavior and validate actual app/GPU/phone presentation. Do not merge this experimental art branch wholesale into gameplay or overwrite production assets before that review.
