# Keeper v3 Phase B — modular pilot checkpoint

December 8, 2026. Art worktree `Moonburrow-Art`, branch `art/keeper-pilot-v3`; shared original baseline `1beb8deb960264318cb94deea12afbbfe0a5b897`, approved Phase A checkpoint `57639ea`, Phase B source checkpoint `6fa348c`. The gameplay branch and physical phone remain Claude's responsibility. No merge, live switch, save, signing or device operation occurred.

## Result and recommendation

**A real interchangeable painted pilot now exists. Do one more refinement pass on the template family before scaled production.** The approved medium survives in hair masses, warm ramped skin texture, plum shadows and antique metals. It does not yet retain all of Phase A's facial softness and individual personality. Technical feasibility is demonstrated; production artistic acceptance is not.

This is a focused systemic experiment, not four fully reproduced Phase A characters or a finished release catalogue. Two related adult bases retain different jaw/neck/shoulder anatomy without stretching a face. They intentionally share skull/eye placement. The small source library was generated as removable components against the first master, not cut out of the flattened Phase A people.

## Package

- **2 bases**, `keeper_bust_v1` and `keeper_bust_strong`, with separate skin/ink contributions. The shipped default base identifier remains unchanged.
- **18 component definitions**, including 2 complete hair units, 2 garments, 2 eye/brow/nose/mouth treatments, ears, glasses, hoops, pendant and 2 backgrounds. Front/fringe mixing independent of a hairstyle is not yet demonstrated.
- **43 full-frame source layers**, all 1024×1280 RGBA: 24 exact grayscale ramp inputs and 19 untinted contributions. Paired 512×640 logical PNG exports live in each layer folder's `logical/` directory; the catalogue uses source files and Godot's 512-longest-side cap.
- **9 selected native generated source paintings**, plus normalized masters, region masks, measured anchors, exact prompts and the deterministic preparation recipe. Source portraits are not warped. Uniform component sizing/placement and source-sheet extraction are explicit in the recipe.
- **6 assembled review recipes**, including pale hair/light skin, dark hair, split saturated hair/dark skin and independent eye colors; **2 same-face expressions**; **8 controlled combinations** (2 bases × 2 hair units × 2 garments).
- Full pack/manifest in `content/keeper_portraits_v3_{pilot,manifest}.json`. Every layer remains `candidate`. Eight reused shipped part IDs preserve slots, starter flags and entitlements; the rest are additive pilot IDs. There are **34 missing shipped parts**, so the replacement gap is nonzero and a live switch is blocked.

See `PHASE_B_TEMPLATE.md` and `assets/keepers/pilot-v3/templates/template_anchors.json` for canvas, pose, measured targets, light, safe zones, pivots and order conventions. The source and logical outputs are different deliverables from the approximate 410×512 imported game textures.

## Decisions and lessons

The source master is an adult painted understructure with no baked eyes, brows, nose, mouth, clothes or hair. Its strong variant is a constrained anatomical edit of that master. Measured upper-cranium boundaries differ by 2–4 source pixels, without corrective face transforms. Actual feature anchors are deliberate placements on those masters. Broader/different-age families should not be promised compatible before another measured fitting pass.

The hair is front-dominant, split into a rear crown tip and front cap/locks. This deliberately avoids pretending to prove more complicated behind-shoulder draping. The coat rear arc sits behind skin and the front lapels above it. The open knit shirt collar has no connecting rear panel. Glasses arms/rims are separated; metal/glass-lens transparency remains untinted. Ear anatomy currently reuses the soft master's ear cutouts on both related bases; broader anatomical families need fresh review.

The shared ramp operation runs on the **whole painted component before splitting**. Independent fragment medians produced visible bands. Small overlapping crown/neck masks avoid filtering gaps at reduced size. This is an art-preparation convention, not a renderer modification. Sources have occasional saturated-red alpha-edge contaminants; the documented recipe removes those samples and contracts the matte one source pixel. That is deterministic cleanup of generated pixels, not code-drawn illustration.

An initial enlarged knit fit stopped short of the lower canvas, and its width did not cover the stronger shoulder silhouette. The final whole-garment uniform fit covers both without per-base deformation. The coat's back mask was also corrected after the controlled matrix exposed stray rear-collar points. The final matrix was visually inspected. Fine collar contact and lower hair tips still warrant art refinement; passing data checks cannot certify them.

## Validation and actual issues

Commands below run from the art worktree, prefixed by `python tools/agent_session.py run --agent codex --`. Godot is always headless with Dummy audio. No ADB was used.

| Check | Actual outcome / meaning |
|---|---|
| `python docs/art-review/keeper-pilot-v3/build_phase_b.py` | Produces 43 final layers using the unchanged shared ingestion class via a typed art-only launcher; records each invocation in ingestion-evidence.json. |
| `python tools/keeper_pack_review.py content/keeper_portraits_v3_pilot.json docs/art-review/keeper-pilot-v3` | **Passed**, 35 component checks across live/v2/v3, zero contract errors for 43 v3 layers. Import caps, catalogue rules and manifest verified; 11 shared compositor sheets and review.json written. Replacement gap34 is reported, not waived for integration. |
| `python docs/art-review/keeper-pilot-v3/review_phase_b.py` | **Passed**, 16 explicit valid recipes, 43 source/logical PNG pairs, exact grayscale channel pixels, matching SHA-256s; controlled 8-combination sheet, template silhouette measurements and overview sheet. |
| `python docs/art-review/keeper-pilot-v3/run_isolated_checks.py` | **Passed**:43 Python host safety tests, Godot import and every requested baseline regression, including portrait/Sketchbook/component/ingestion, touch/UI, domain, save/content/legacy retention, audio and separate-process persistence. Uses copied production inputs and a separate host fixture save directory; actual outcomes in host-checks.json. Not Android or artistic acceptance. |

Actionable failures encountered:

1. **Pipeline launcher mismatch:** baseline `tools/keeper_ingest.gd` cannot infer `size` from a Variant dictionary value at line21 under Godot4.5.2, even after class-cache import. The existing `MoonKeeperIngest` implementation itself runs. An isolated typed art CLI calls its fit/ramp/clean methods; request to Claude is in KEEPER_V3_ART_STATUS.md. No shared file was changed.
2. **Art structure:** the attempted knit rear arc was empty. The pack validator correctly refused it. It was removed rather than filled with fake pixels. Final layers are nonempty.
3. **Art preparation/readability:** crown bands, cut long locks, exposed shoulder strips and collar points were found in real composites and corrected. These were not fixed by relaxing the shared contract.
4. **Supplemental audit assumption:** an early art-only audit required alpha>128 in every file; soft translucent ink legitimately stays below that. The audit was corrected to require visible nonzero pixels, while still checking every visible recolorable pixel for exact grayscale. Shared checks stayed unchanged.

Godot host image-loading warnings concern the review tools reading raw PNG source pixels; they are not shipping runtime proof. Headless virtual-keyboard warnings in the baseline Back checks are likewise not phone verification. No claim is made about GPU parity, Android texture memory, startup, frame rate, tactile quality or perceived phone readability.

## Artistic assessment and remaining risks

The hair silhouettes and two main expression reads remain distinct in 128×160 and 84×106 software windows; simplified clothing is clearer than micro-lace. Adult jaw and neck differences survive. Recoloring handles dark/pale hair, several skin tones and heterochromia without baking skin colors into a whole portrait.

However, features look more assembled and ink-edged than Phase A's warm integrated facial painting. The minimal noses lose their bridge/cheek plane relationship. The grin's teeth and lash-heavy eyes are too assertive in some combinations; the slit brow is tiny at room size. The two bases still share too much of one attractive face construction to claim a broad masculine/androgynous/feminine range. Updo looks expose an overly long, quiet neck in some outfits. A brighter fae pigtail family and a true wolf cut are deliberately absent from this small pilot.

Large pale/saturated hair regions can flatten the painted values; dark ink on very light skin can become too hard. Glasses and small hoops remain delicate in the frame preview. Grayscale ramps necessarily simplify the warm/cool variation of a fully authored face. These are reasons to refine this family, not add a catalogue of equally compromised parts or abandon the painted direction.

All room sheets are desktop software compositions, not screenshots from the phone or proof of live integration. Physical comparison, imported-texture/shader fidelity and memory/lifecycle testing remain Claude/developer tasks after a deliberately approved integration fixture. The 43 capped full-frame textures represent about **34.4MiB** of uncompressed RGBA if all unique layers are resident together (410×512×4×43); this is an estimate, not measured GPU use, and excludes existing scene assets and caches.

Masters, native source archives, logical duplicates and review sheets are development material. Their inclusion in a shipping APK has not been measured; the app workstream should exclude them explicitly before integrating a production-approved pack. No export preset was modified on the art branch.

## Next highest-value goal

**Refine this same modular family; do not scale content yet.** Preserve IDs, anchors, archived sources and mask/ramp conventions. Repaint two eye/nose/mouth sets on the registered master so skin transitions and nose planes feel painted rather than pasted. Reduce lash/teeth emphasis, strengthen contrasting expressions, and make the strong-jaw presentation more distinct without geometric caricature. Refine the exposed neck/collar relationship and demonstrate one honest front/back hair-over-shoulder treatment. Re-run the same eight combinations and dark/pale/saturated palettes at all three review sizes, keeping the shared pack tests green and the live catalogue unchanged.

Accept refinement when the modular composites retain Phase A's warmth/personality and no longer read as feature stickers, both anatomical variants fit the same selected hair/outfits without warps, and the developer can approve the actual component composites. Then expand the approved parts in small coherent batches and close replacement coverage before a live switch. No mass production, app rewrite or uncoordinated Android use is proposed.
