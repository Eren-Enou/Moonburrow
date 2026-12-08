# Keeper portrait pilot v1 — coordinated art review

**Status: v1 and v2 reviewed Dec 8; neither is approved as the art direction. v2 is kept as a technical fallback. Next is a Pilot v3 visual benchmark per [KEEPER_ART_PRODUCTION.md](KEEPER_ART_PRODUCTION.md). No mass production before v3 is approved.** This implements portrait definitions/composition, not the saved Keeper editor/Sketchbook or final release art. Animal gameplay and save VERSION2 remain unchanged. The QA-only art viewer cannot save a Keeper, spend resources or unlock cosmetics. The [amendment](ATELIER_CREATIVE_AMENDMENT.md) requires review of the actual coordinated direction before mass production; generic past approvals do not close that gate.

![Six assembled source compositions](art-review/keeper-portrait-pilot-v1.png)

Additional evidence: [aligned layer breakdown](art-review/keeper-layers-v1.png), [literal 128×160 thumbnails](art-review/keeper-thumbnails-v1.png), [illustrative room frame](art-review/keeper-room-study-v1.png), [source/output identities](art-review/keeper-pilot-v1.json). The room study is a composition mockup, not implemented sanctuary placement. The look labels are original thematic study labels, not representations/names of real people.

Actual Moto G evidence: [phone portrait](art-review/keeper-phone-pilot-v1.png), [independent color pair](art-review/keeper-phone-colors-v1.png), [native artifact/sampling record](art-review/keeper-native-pilot-v1.json). Six actual looks, repeated transitions and same-key updates now pass the scoped technical study described in ANDROID_QA.md. Human coordinated art-direction review is still pending; the prototype viewer does not create/save Keeper records.

Saved workflow now exists (0.3.0): the pilot parts are the starter wardrobe of the Keeper Sketchbook/editor; see AGENT_HANDOFF.md. The review revision's art and source hashes are unchanged.

## Painted pilot v2 — December 8 (reviewed: not approved; technical fallback)

Answers the review: redrawn with a painted finish, larger anime-influenced eyes with sparkle highlights, expressions beyond mouth swaps, and strand-textured hair built from tapered locks that radiate from the parting, with an angel-ring highlight. Three looks cover the priorities: **Velvet reverie** (long flowing layers, curtain locks, wispy fringe, velvet bodice, cameo choker, rose), **Carnival star** (twin buns with tails, tucked crown, blunt hime fringe, harlequin top with pleated ruff, wink with fangs) and **Celestial dusk** (long waves with streaks, redrawn Celestial drape, elf ears, horns, heterochromia). An expression sheet shows six face combinations on one Keeper: new wink, happy-closed eyes, worried brows and cat smile.

![Pilot v2 looks](art-review/keeper-pilot-v2-looks.png)

Evidence: [expressions](art-review/keeper-pilot-v2-expressions.png), [full-size detail](art-review/keeper-pilot-v2-detail.png), [128×160 card thumbnails](art-review/keeper-pilot-v2-thumbnails.png) and [looks](art-review/keeper-pilot-v2-thumbnails-looks.png), [framed in the painted burrow](art-review/keeper-pilot-v2-room.png), [identities](art-review/keeper-pilot-v2.json).

How it is built: `tools/create_keeper_portrait_art_v2.py` writes `assets/keepers/pilot-v2/` and the review catalog `content/keeper_portraits_v2_pilot.json`. Tinted layers are grayscale so shading and line work become shades of the chosen color (colored line art); untinted shine/shadow layers add highlights on dark hair and cast shadows on any skin. Brows draw above the fringe so expressions always read. Godot's SVG rasterizer has no blur, so softness comes from clipped fading gradients.

Swap contract: same base `keeper_bust_v1`, 512×640 frame, slots, channels and dye modes; every shared part keeps its ID, slot and ownership (`tests/keeper_pilot_v2_test.gd`). **The live game still uses v1.** Before a swap, the 14 remaining v1 parts must be redrawn (rear_bob, rear_crop, rear_curls, front_swept, fringe_curl, midnight_lace, hearth_sweater, mosswild_collar, cat_ears, round_glasses, hoop_earrings, crescent_piercing, back_moss, back_prism), then the catalog switches in one change with no save migration. Review images come from `tools/keeper_review_raster.gd` (headless, no window/audio); room images approximate the Home layout and are not phone captures.

## Review outcome — December 8

Developer's answers (Dec 8, after trying QA22 on the phone):
1. **Direction: revise the pilot first.** Do not expand in the current flat vector style. Redraw a small revised pilot (2–3 looks) with a softer painted finish closer to the sanctuary, bigger expressive eyes and strand-textured hair; then review again before mass production.
2. **Faces: need more expression.** Larger anime-influenced eyes, more eye shapes, brows and blush, and expressions beyond mouth swaps.
3. **Hair priorities:** long flowing styles (very long, layered, wavy rear hair) and updos/buns (buns, braided crowns, ponytails, pigtails) first.
4. **Fashion priorities:** Velvet (vintage gothic: velvet, lace, corsets, chokers), Carnival (stripes, ruffles, masks, harlequin), and deepening the drafted Midnight/Hearth/Mosswild/Celestial. Iridescence is not prioritized.
5. **Room fit:** answered through 1 — the portrait style moves toward the painting.

The v1 parts stay the working starter wardrobe until revised parts replace them file-for-file on the same 512×640 frame; the engine, save format and slots do not change.

## Actual pilot contents

One original front-facing, shoulder-up base; four rear hair silhouettes, three front sections and three fringes (independently selectable or omitted); four eyes; three brows; two noses; four mouths; human/elf ears; cat ears/horns; two facial markings; four ungendered outfits; six accessories; three backgrounds. The six assembled studies mix goth, woodland, cozy, vivid and fantasy choices. These are a bounded coordinated pilot, not completed production collections or meaningful-variety certification.

Seven stored RGBA channels: skin, primary/secondary hair, left/right eyes, cloth and lip. Hair modes are solid, split, streaks and gradient; fixed ink/shading/whites/details remain separate. Independent eyes can show heterochromia. The crescent portrait pendant maps to the existing moon_pendant entitlement for future connected acquisition; previewing it here grants nothing. The other pilot components are free starter definitions. No gender filter, rarity/quality score or per-equip cost exists.

Source generator: tools/create_keeper_portrait_art.py; central definitions/recipes/palettes/review looks: content/keeper_portraits.json; validator: scripts/content/keeper_catalog.gd; renderer: scripts/ui/keeper_portrait.gd and portrait_tint.gdshader. All paths and ordered contributions resolve through definitions; no complete bitmap per color/character combination is produced. Optional per-base order overrides are supported. Existing animal anatomy/renderer remains separate.

## Production method and source boundary

SVG paths, gradients and illustrations were authored with AI assistance in the preserved Python source. No raster generator, personal photographs/artwork, Picrew parts or franchise inputs were used. Do not describe these as human-made art. No external asset license is required by those drawing inputs; this record grants no separate public redistribution license. Contact-sheet labels use the project's already documented licensed fonts. The intended player's reported art-method preference remains part of suitability review; technical correctness does not settle it.

Regenerate under the exclusive agent session, import with Godot 4.5.2, then run tests/keeper_portrait_test.gd with --render to produce the four studies. Generator defaults and the actual assembled recipes are retained, along with LF-normalized source hashes and raw rendered PNG hashes. Do not silently replace a published review revision; use a new named revision if the artwork changes after presentation/approval.

## Frame and layer contract from this actual pilot

All 83 source SVG layers use an untrimmed 512×640 frame, top-left origin, +x right/+y down and transparent padding except intended backdrop/bust crop. The face looks forward. All layers use the same frame alignment and zero additional translation; anchor metadata is a compatibility/authoring reference, not an instruction to translate already aligned full-frame textures again. Frame version1 remains a pilot until review.

| Reference | Authored coordinates |
|---|---|
| Frame / crown | (0,0) / (256,136) |
| Left / right eye | (211,278) / (301,278) |
| Nose / mouth | (256,319) / (256,359) |
| Left / right cheek | (195,324) / (317,324) |
| Left / right ear | (162,306) / (350,306) |
| Neck / shoulders | (256,442) / (256,510) |

These references correspond to the generated drawings and desktop-aligned layer study, not borrowed rabbit coordinates or a claim of human approval. Keep identical padding/pose/lighting for replacement parts; a different anatomical frame needs explicit compatibility/art variants.

Current data orders: background0, rear hair10/ink11, body20/21, clothes30–32, ears40/41, head50/51/blush59, eye whites70/iris71/details72, brows75, nose80, lip84/mouth85/details86, markings88, front hair100/101, fringe110/111, fantasy120, hair ornament130, glasses140/piercing142/earrings145/choker146/necklace150. The renderer sorts these contributions from data; it does not hardcode every combination. Parts declare compatible base/frame and required anatomical anchors/exclusions. All pilot options are validated for this one actual base; this does not promise arbitrary new anatomy support.

Neutral colorable layers preserve gradient shading. Hair/skin/fabric/lip masks are separate from fixed ink/details; eye whites/pupils/highlights are separate from the two iris colors. Each tinted layer gets a private material; immutable imported textures are shared. Renderer creates layers only on a selected appearance change, with no per-frame raster composition.

## Actual tests and open review

Full headless wrapper passes in .tools/keeper-pilot-checks.log, including 39 host safety tests and 192 portrait checks plus all prior suites. Native Compatibility portrait run passes 196 checks and exports the four actual studies; Codex inspected them. Self-review corrected paired-eye orientation before this published review revision. Resources, masks/material independence, entitlement preview vs ownership, malformed colors/slots, actual imported size caps and all six compositions are covered. This is not artistic-quality/enjoyment approval.

All imported layers are capped at512px on the largest axis (authored frame stays512×640). The83-layer upper estimate is66.3MiB RGBA if every source texture is loaded, **not measured GPU memory/PSS**. A live preview uses only its selected contributions. The separate actual Moto G112.844s study peaked near249.3MiB sampled app PSS and returned near216.6MiB after closing the view; it is an instrumented small-room fixture, not the full eight-familiar room, GPU/thermal/leak proof or shipping performance. See native evidence for all five points and limits.

Review should address assembled attractiveness/proportions, expression/hair/fashion range, compatibility, line/shading quality, how the illustrated portraits fit the painted sanctuary, phone-scale readability and production-method suitability. Proposed refinements are welcome; no particular positive answer is assumed. Full saved Keeper A/B workflow, optional notes, explicit v1/v2 next migration, ordinary acquisition, actual framed room integration and human creative-session evaluation remain subsequent work.
