# Creative intake — December 19

These are source/decision requests, not new approvals or commissions. Eren reviews artwork; Astra owns direction and production specifications. No Studio state or outbound message was written. [Visual review](index.html).

## Velvet

New technical masks are now authored here under Eren's explicit authorization. The earlier request for someone else to supply all three masks is superseded for this review pass; no replacement illustration is needed. Review the moth/rose/crescent candidate alongside the source, old ivory and unchanged sage.

Eren's precise decisions: accept/revise the ivory material-value mapping; inspect the small mixed-pigment transition above the bridge rim; inspect the pink botanical contours (especially mirrored right-side moth panels and rose/bud boundaries) in the enlarged comparisons and RGB role maps. Red = fabric, green = metal, blue = pink embroidery. The role masks partition coverage, not final artistic truth. All three contours and parameters are in `art-source/velvet-material-v3/tracing.json`.

No geometry, eye openings, palette identifiers or ornament positions changed. Numeric tests prove the defined protected cores and alpha, not that every boundary has been artistically accepted. The runtime allowlist stays empty pending Eren's review. Do not repaint the three approved mask illustrations.

## Cinder

Review the two existing proofs as **By the hearth** and **In the shade**, now the established two-placement activity. Both preserve the approved folded quilt exactly after the existing one-time technical scaling. Decide whether the shared scale/contact treatment is suitable, and whether the same painted highlight is acceptable in the darker right-hand placement. No relighting is assumed. Sleeping Loaf remains a separate conversation illustration.

## Active engineering input — Morel and Wisp

Claude now has both packages on local `feat/wisp-morel-integration@81cd9aa`; do not commission another set of garden/lantern artwork. Its current source request is **`MB-0002-Morel-Production-Handoff.zip`**, expected in `Moonburrow-Art-Inbox/morel-story/`, but absent from the documented project inbox. Return the authoritative V3 `content/morel.draft.json`, corresponding `registration.json` and `qa/Acceptance.md`, including the approved words, IDs, defaults and reward. Preserve open moonlight→Moonbloom, broad leaf→Wildsong, curved bark→Crystalroot;27 habitats,four phases and original memory versus editable living garden. Do not reconstruct narrative from this art summary or promote the branch's technical fixture IDs to final content.

Wisp still needs its approved narrative, meaning (if any) of the three lantern positions, actual tale ID/name and reward. The approved Moonwater V2 art/FP3/anchors need no replacement. These are precise missing engineering inputs from Astra/Eren, not new technical art blockers or permission to change gameplay here.

## Selene

The preferred separate-snapshot presentation removes the need to approve a portrait baked into a painted arch. Keep the approved gallery unchanged as the establishing illustration and empty-frame route; use FP2 independently for appreciation. No canonical player portrait is requested.

Only if an additional crescent prop is desired on the gallery ledge does its proposed scale/contact-shadow placement require Eren's review. That decision does not block the unchanged establishing illustration or the existing separate Keeper snapshot renderer. The older paired/arch-filled proofs are archived alternatives.

## Nyx

Supply **Cup, Ears and Lamp** constellation outcome artwork and ordered placement/tracing guides. These names are creative outcome labels, not newly authorized saved identifiers.

The authoritative composition reference for this request is `ce249a8:assets/environments/starfall-painted-v1.png`, copied byte-exact to [the review](nyx/starfall-current-reference.png): **1190×1322**, SHA256 `0cbaeb02c92b0991a92705e97db4298fc30e05c94971210c2e209876536456cd`. Preserve this existing portrait Starfall and its comet/horizon/foreground. Do not silently substitute the older 1280×801 `NYX-02-v1` night backdrop or a newer environment variant.

Required deliverables:

| Asset | Technical contract |
|---|---|
| Cup outcome | Transparent RGBA PNG, 1190×1322 registration canvas; approved stars/connecting illustration only, no copied background |
| Ears outcome | Same canvas/origin; distinct readable silhouette, original approved motifs |
| Lamp outcome | Same canvas/origin; distinct readable silhouette, original approved motifs |
| Shared star/glow components, if useful | Independently replaceable transparent PNGs with native crop dimensions and their top-left offsets on that canvas; reuse repeated stars rather than commission duplicates |
| Ordered guides | For each outcome, a labelled list of `[x,y]` star centres and ordered path points, origin top-left, x right/y down, matching supplied artwork. Include branch/pen-lift structure if needed. No tracing path is inferred from diagnostic diagrams |

Keep guides and finished artwork separable. Proposed composition order: existing Starfall 0, faint guide 10, stars 20, finished connections/illustration 30, optional local glow 40. Astra/Eren establish the actual placement in the sky and avoidance of comet/horizon; the request deliberately contains no invented star positions or arbitrary star-count quota. Technical art can crop the approved full-frame overlays later while preserving these coordinates. Straight alpha, transparent exterior, no opaque matte, no detached bright padding specks. Provide an RGB reference composite and a nominal 363px-wide preview with each transparent outcome so approval concerns the actual context.

Full-frame base RGBA is 6.001 MiB per overlay (calculated, not resident GPU memory); three full-frame copies would be 18.004 MiB. Prefer shared small stars/cropped finished layers once their composition is approved. Engineer tracing should reuse these exact guides with a generous hit corridor, a sequential-tap alternative and a reduced-motion still; hit tolerance is an engineering/control decision, not painted into the stars. No background warp, new Nyx character painting, H5 replacement, FP3 promotion or runtime use of old diagnostics is requested. Preserve approved H5 and FP2.

## Atelier

Current requirements were checked against the actual painted catalogue at `ce249a8`, not just the older art-worktree list. The exact original engineering request is preserved [verbatim as source text](atelier/current-engineering-request.txt); its original location is `docs/KEEPER_ART_REQUESTS.md` at that commit. [Machine-readable references](atelier-intake.json) list every current layer. **Six painted replacements remain genuinely absent.**

| Stable ID / intended use | Authoritative current reference filenames | Production input |
|---|---|---|
| `celestial_drape` · outfit | `assets/keepers/pilot-v1/celestial_drape_color.svg`, `_ink.svg`, `_details.svg` | [paint_clothing.png](atelier/paint_clothing.png); recolorable draped fabric, preserved gold constellation/clasp |
| `back_prism` · portrait backdrop | `assets/keepers/pilot-v1/back_prism.svg` | Full 1024×1280, quiet pastel prismatic light; no face/hair/character baked in |
| `mosswild_collar` · outfit | `assets/keepers/pilot-v1/mosswild_collar_color.svg`, `_ink.svg`, `_details.svg` | Same clothing template; independent fabric versus moss/pin/strap materials |
| `back_moss` · portrait backdrop | `assets/keepers/pilot-v1/back_moss.svg` | Full 1024×1280, low-contrast woodland dusk, quiet behind the head |
| `ears_elf` · skin-tinted ears | `assets/keepers/pilot-v1/ears_elf_color.svg`, `_ink.svg` | [paint_ears.png](atelier/paint_ears.png); preserve attachment positions and established four-head proportions |
| `mouth_fangs` · expression/lips | `assets/keepers/pilot-v1/mouth_fangs_color.svg`, `mouth_fangs.svg`, `mouth_fangs_detail.svg` | [paint_mouth.png](atelier/paint_mouth.png); friendly smile/two small points; skin/teeth/lips separated, plus lips-only lipstick input |

All templates are 1024×1280. Paint in place; no head/face/frame resizing. Existing catalogue coordinates use 512×640 logical units. Preserve the IDs exactly and return source/layer/material notes. Do not replace all faces to solve a missing mouth or elf-ear layer. [heads.png](atelier/heads.png) and [placement.png](atelier/placement.png) are authoritative comparisons.

Already present, not new requests: all ten personalized hairstyles and 48 dye masks; four heads, nine eye choices; current B3j eye-contact masks for seven styles across nine eyes; existing expressions other than fangs. Gathered coils has the current `rear_curls` fit `[-54.34,-16.4,624.64,691.2]`; Curtain locks has `front_parted` fit `[-30.72,-85,573.44,800]`, front paint order 99.5. Preserve these engineering corrections. No evidence here justifies redesigning the hair; bare roots without rear hair remain a known compatibility caveat.

The optional eight genuinely new brow shapes are documented in the existing engineering request; they are lower priority than the six replacement blockers. Five derived brows already provide playable interim variety. Do not describe them as missing engine functionality.

The corrected blush (`assets/art-prepared/atelier-corrections-v1/blush_soft_b3h.png`, SHA256 `860d5e9d3c9d974d8b5bcfb5f0458d50421eb899611831e6e4e07b747e39e80f`) differs from the current painted catalogue's old `makeup_blush_100_b3g.png` (`3751e816…58f`). It remains available for the final compatibility-preserving candidate; no new blush painting is requested. Do not activate a partial replacement catalogue. A complete source set, masks, fits, makeup ordering and saved-ID compatibility must be validated together.
