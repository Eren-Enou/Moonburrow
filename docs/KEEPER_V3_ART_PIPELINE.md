# Keeper Pilot v3 — painted modular art production package

The technical contract between the art workstream (Codex) and the game (Claude) for painted, modular Keeper portraits built on coordinated master templates. Read [CODEX_PILOT_V3_BRIEF.md](CODEX_PILOT_V3_BRIEF.md) for the workflow and acceptance criteria. Read [KEEPER_ART_PRODUCTION.md](KEEPER_ART_PRODUCTION.md) for why this route was chosen.

**Status (Dec 8, 2026):**
- The developer approved the production method: painted modular raster on master templates, made with Codex image generation.
- v1 (procedural SVG) stays the functional art in the live game.
- v2 is a historical technical fallback.
- Neither v1 nor v2 is the approved direction.
- v3 art does not exist yet. Nothing here fixes anatomy or coordinates for art that has not been drawn.

Each rule below is labelled:

- **[Required]**: the engine, saves or validation depend on it. Breaking it breaks the game or the swap. Changing it needs coordination with Claude, recorded in DECISIONS.md.
- **[Convention]**: needed for components to combine consistently. The specific value is chosen once, in the template phase, and then frozen for the whole pack.
- **[Open]**: an artistic decision. Experiment freely.

## 1. Master portrait canvas

| Rule | Spec |
|---|---|
| [Required] Logical frame | 512×640 (portrait 4:5), `frame_version` 1. Every base declares `"canvas": [512, 640]`. All coordinates in catalogs and anchors are in these logical pixels, origin top-left. |
| [Required] Raster source size | Every raster layer is **1024×1280** (exactly 2× the frame). Other exact multiples are accepted by the validator, but use 1024×1280 for the whole pack. Never smaller than 512×640. |
| [Required] Full-frame layers | Every layer covers the whole frame at the same registration. Never trim, crop or offset a layer; position comes from where it is painted. |
| [Required] File format | PNG, 8-bit RGBA, sRGB, straight (non-premultiplied) alpha. Lossless WebP is accepted. No JPEG, no indexed colour, no embedded colour profiles other than sRGB. |
| [Required] In-game resolution | Imports are capped at 512 px on the longest side, so the game shows about 410×512. The 1024 source is kept for future quality and review. Paint at 1024, but judge readability at 410×512 and at the Sketchbook's 128×160. |
| [Required] Transparency | Everything except `background` parts has a transparent surround. Backgrounds are fully opaque, full-frame paintings. |
| [Convention] Safe area | Keep faces, eyes, jewelry and accessories at least 32 px (source) inside the left, right and top edges. Hair volume and horns may reach the top and sides but should not be cut by them. Shoulders and clothing deliberately bleed off the bottom edge. The room frame (84×106) and the Sketchbook (128×160) show the whole frame, scaled. |
| [Convention] Edge quality | Anti-aliased alpha with no halo. The ingest tool's `clean` drops alpha below 10/255. Avoid soft glows spreading across the whole frame: they make every layer look full-frame opaque. |

## 2. Anatomy, alignment and bases

**[Required] The base ID `keeper_bust_v1` must exist in every catalog.** Every saved Keeper references it today. In v3 it becomes the default master template, redrawn and keeping the same ID. Additional bases are new IDs, added alongside it.

**[Required] Alignment.** One pose for every base: frontal or very slight three-quarter head-and-shoulders bust. All bases share:
- the same skull top and hairline;
- the same eye line, eye spacing and ear position, within a few source pixels;
- the same head tilt.

This is what lets one hairstyle, fringe, brows, glasses or earrings fit every base. Bases differ below the eyes and from the neck down.

**[Convention] Proposed base variations** (a proposal to test, not final anatomy):

| Base ID (proposed) | Intent |
|---|---|
| `keeper_bust_v1` | Default. Soft oval face, slender neck, gentle shoulders. |
| `keeper_bust_strong` | Defined jaw and cheekbones, broader neck and shoulders, stronger brow ridge: masculine-presenting and androgynous range. |
| `keeper_bust_round` | Rounder, fuller cheeks, softer chin, petite shoulders: youthful and expressive. |
| `keeper_bust_mature` (optional) | Longer face, higher cheekbones, slimmer neck: mature and elegant. |

Fewer bases with excellent shared alignment beat many loosely aligned ones. If a hair or clothing piece cannot fit a base, leave that base out of the part's `compatible_bases`; never force a fit.

**[Required] Each base contributes:**
- a skin colour layer (`channel: "skin"`, grayscale);
- an untinted line/ink layer;
- an optional untinted blush/shading layer.

Facial features are separate parts, not painted on the base. Measure each base's `anchors` from the approved template: frame, crown, eye_left, eye_right, nose, cheek_left, cheek_right, mouth, ear_left, ear_right, neck, shoulders.

**Do not copy v1's coordinates.** The v1 anchors (eyes at about (211, 278) and (301, 278), mouth at (256, 359)) belong to v1 art. Record v3 anchors only after the template is approved, and keep them identical across bases where alignment requires it.

**[Open]:**
- exact face shapes and proportions (stylized, organic, not chibi, not realistic);
- the degree of three-quarter turn;
- neck length;
- how much bust and shoulder is visible;
- whether ears are part of the base or always a separate part (today they are a separate `ears` part).

## 3. Layer ordering

Layers from the base and all chosen parts are drawn in ascending `order` (0–1024). Gaps are intentional, so new layers can slot in. A part may contribute any number of layers.

**[Required]** only this: every layer has a numeric `order` from 0 to 1024 (fractions such as 100.1 are fine), and the order is consistent within one pack. Saves, outfits and looks store part IDs, never orders, and a pack replaces the catalogue as a whole. A painted pack may therefore re-band its layers.

**[Convention]** The v1 bands below are the starting point. **Reconciled Dec 9 (B3f):** glasses arms 19, front glasses, earrings and necklace at 95 under front hair at 100, horns 120 and clips 130 are accepted, because the app draws any order (KEEPER_ART_INTEGRATION.md §1). Document a pack's own bands in its template.

| Order (v1) | Slot / content |
|---|---|
| 0 | `background` (opaque) |
| 10–11 | `rear_hair`: mass behind head and shoulders, plus ink |
| 20–21 | base body/neck skin, plus ink |
| 30–32 | `clothing`: main garment, ink, untinted detail |
| 40–41 | `ears` (skin), plus ink |
| 50–51, 59 | base head skin, ink, blush |
| 70–72 | `eyes`: whites and lashes / iris left and right / ink and shine |
| 75 | `brows` (hair_primary, no pattern) |
| 80 | `nose` |
| 84–86 | `mouth`: lip colour, ink, teeth/detail |
| 88 | `markings` (freckles, moles, beauty marks) |
| 100–101 | `front_hair` (side locks in front of the face) |
| 110–111 | `fringe` (bangs) |
| 120 | `head_feature` (horns, fae ears, halos) |
| 130 | `hair_clip` |
| 140, 142 | `glasses`, `piercing` |
| 145, 146, 150 | `earrings`, `choker`, `necklace` |

**[Required] Front/back separation.** Anything that wraps around the head or body is split into a behind layer and an in-front layer, in the same part:
- hoods and high collars: back panel around order 15–19, front collar 52–58, above the neck skin;
- horns or fae ears that pass behind hair;
- the half of an earring hidden behind the hair;
- glasses arms;
- scarves;
- long hair falling in front of the shoulders.

The front piece of a collar must sit above base skin (orders 50–51) where it covers the neck.

**[Open]:**
- Brows under the fringe at 75 (v1), or above it as in v2 (112, overridable per part through its own layer order). Decide from the art.
- Whether a part uses `order_by_base` to shift a layer on a specific base.

## 4. Attachment and compatibility contract

Each part declares:

```json
{"id": "rear_waves", "name": "Long waves", "slot": "rear_hair", "starter": true, "entitlement": "",
 "frame_version": 1, "compatible_bases": ["keeper_bust_v1", "keeper_bust_strong"],
 "excludes": [], "requires_anchors": ["crown"],
 "layers": [{"art": "res://assets/keepers/pilot-v3/rear_hair/rear_waves_color.png", "order": 10,
             "channel": "hair_primary", "tint": "ramp", "hair_pattern": true},
            {"art": "res://assets/keepers/pilot-v3/rear_hair/rear_waves_ink.png", "order": 11, "channel": ""}]}
```

- **[Required]** `slot` is one of the 18 slots listed in section 3, and `frame_version` is 1.
- **[Required]** Each base listed in `compatible_bases` exists and has every anchor in `requires_anchors`.
- **[Required]** `excludes` names real parts. Use it for combinations that cannot work, such as a hood with a high bun. Use it rarely.
- **[Required]** A locked part has a non-empty `entitlement`. Ownership flags of shipped IDs never change (see section 11).
- Anchors are for validation and future placement. Art is still painted in place on the full frame; nothing is moved at runtime.

## 5. Colour: grayscale ramps and untinted detail

The player picks these colours independently: skin, hair_primary, hair_secondary, eye_left, eye_right, cloth_primary, lip. Shipped parts never need new channels.

**[Required] Recolourable layers are grayscale.** A layer with a `channel` must be neutral gray. The validator rejects sampled pixels with chroma above 0.09. Use `"tint": "ramp"` for painted layers:

| Painted value | Result in game |
|---|---|
| Black (0.0) | Deep shade: the chosen colour × (0.32, 0.28, 0.42), a cool plum shadow |
| **Mid-gray (0.5)** | **Exactly the chosen colour** |
| White (1.0) | Highlight: the chosen colour blended 60% toward white |

Paint the main lit surface around mid-gray, form shadows darker and highlights lighter. `tools/keeper_ingest.gd ramp` normalizes a painted region so its median visible value becomes 0.5 automatically.

`"tint": "multiply"` (the default, used by v1/v2) maps white to the colour and is meant only for flat vector fills.

**[Required] Untinted layers keep their painted colours.** Use them for:
- line art and ink;
- eye whites and catchlights;
- metals, gems and jewelry;
- lace, prints and embroidery;
- makeup that should not follow skin;
- second garment colours;
- backgrounds.

Split each recolourable area away from everything that must keep its own colour.

**[Required] Hair colour masks.** Hair colour can be independent in two ways, and both are supported now:
1. **Global hair patterns.** Every `hair_primary` layer with `"hair_pattern": true` is recoloured by the shader using the player's hair pattern: `solid`, `split` (left/right halves), `streaks` or `gradient` (vertical, crown to tips), all mixing hair_primary and hair_secondary. Paint each hairstyle's hair value on its own grayscale layer so the patterns read across the entire silhouette.
2. **Style-specific two-tone regions.** A hairstyle with a designed secondary area (for example dyed tips, an underlayer or a single streak) adds another grayscale layer with `"channel": "hair_secondary"`. This lets painted art carry its own mask without any engine change.

Brows use `hair_primary` without a pattern. Eyes use eye_left and eye_right on separate layers, so heterochromia is always possible.

**[Open]:**
- How many recolourable areas a garment has (today one: cloth_primary).
- Which details stay fixed-colour.
- Palette choices for untinted details within the design bible.

## 6. Shading and lighting

- **[Convention]** One key light direction and one value structure for the whole pack, chosen on the first approved template and then frozen. Recommendation: soft warm moonlight from upper left, cool plum bounce from lower right, matching the sanctuary's gouache familiars. A hairstyle lit from the right on a face lit from the left breaks the illusion.
- **[Convention]** Shading inside recolourable layers lives in the grayscale values. Do not bake coloured light into a ramp layer. A separate untinted `shine` or `shade` layer, using alpha only, is acceptable for effects that must not follow the chosen colour.
- **[Convention]** Line work goes on its own untinted ink layer, in deep plum ink rather than pure black. Line weight may vary organically, which is desirable. Keep the same ink colour and weight family across the pack.
- **[Open]:**
  - the amount of texture;
  - brush character;
  - softness of shading;
  - whether some parts are lineless;
  - eye style;
  - how stylized noses and mouths are.

  The review asks for organic, expressive and tasteful work, not detail for its own sake.

## 7. Naming and versioning

- **[Required] Layout:**
  - layers: `assets/keepers/pilot-v3/<slot or base>/<part_id>_<role>[_<detail>].png`, for example `rear_hair/rear_waves_color.png`, `rear_hair/rear_waves_ink.png`, `eyes/eyes_almond_iris_left.png`, `base/keeper_bust_strong_skin.png`;
  - catalog: `content/keeper_portraits_v3_pilot.json`, provenance `keeper-painted-pilot-v3`;
  - manifest: `content/keeper_portraits_v3_manifest.json`, referenced by the catalog key `"manifest"`.

  Lowercase, `[a-z0-9_]`, no spaces.
- **[Required] Roles** (manifest `role`): `base`, `color`, `ink`, `detail`, `shine`, `shade`, `background`.
- **[Required] Re-review on change.** Editing a file changes its SHA-256, and the manifest check then fails until the manifest is updated and `review` is set back to `candidate`. An approval never silently carries over to changed bytes.
- **[Convention] Raw material stays out of Git:** generations, templates in progress and masks go in the ignored `.tools/art-work/v3/`. Commit only the final layers, the master templates (`assets/keepers/pilot-v3/templates/`, for reference and future redraws) and the region masks reused by ingestion.
- Part IDs are permanent once shipped (section 11). Art revisions keep the ID and replace the file.

## 8. Required metadata

1. **Manifest.** `content/keeper_portraits_v3_manifest.json` has the form `{"files": [...]}`, with one entry per layer file. All fields are required and enforced by `MoonKeeperPackCheck.check_manifest`:

   | Field | Meaning |
   |---|---|
   | `file` | `res://` path exactly as in the catalog |
   | `sha256` | Hex hash of the committed bytes |
   | `parts` | Part IDs using this file (empty list for bases) |
   | `role` | One of the roles in section 7 |
   | `tint` | `ramp`, `multiply`, or `none` for untinted layers; must agree with the catalog |
   | `channel` | Colour channel, or `""`; must agree with the catalog |
   | `bases` | Bases the file was painted against |
   | `version` | For example `v3.0` |
   | `source` | For example `codex image_gen + keeper_ingest`, or `hand-painted cleanup` |
   | `prompt_id` | Key in the prompt record, or `none` |
   | `template` | Master template file it was painted on |
   | `review` | `candidate`, `approved`, `rejected` or `fallback` |

2. **Prompt record.** `docs/keeper_v3_art_prompts.json` uses the same shape as the existing `docs/art_generation_prompts.json`: `tool`, `date`, `approval`, and `prompts` keyed by `prompt_id`, holding the exact text sent. Record edits and inpainting passes as their own IDs.
3. **Review record.** `docs/art-review/keeper-pilot-v3/review.json` is written by the review tool, with the catalog, layer and sheet hashes.

## 9. Automated validation

Run from the worktree root under the agent lease (`python tools/agent_session.py run --agent codex -- …`):

| Command | Checks |
|---|---|
| `python tools/keeper_pack_review.py content/keeper_portraits_v3_pilot.json docs/art-review/keeper-pilot-v3` | All-in-one: import, 512 px import caps (`tools/set_import_cap.py`), the full pack contract, contact sheets and review.json. Exits non-zero on any failure. |
| `<godot> --headless --audio-driver Dummy --path . --script tests/keeper_component_pack_test.gd -- res://content/keeper_portraits_v3_pilot.json` | The pack contract on its own: decoding, frame alignment, size, transparency, grayscale recolour layers, catalog rules (slots, bases, anchors, exclusions, entitlements, review looks), import caps, manifest, and the replacement report versus the live catalog. |
| `<godot> … --script tools/keeper_ingest.gd -- in=… out=… [template=… extract] [mask=…] [crop=x,y,w,h] [ramp]` | Prepares a layer: fit to 1024×1280, extract the edit from its template, limit to a region mask, normalize the ramp, clean the alpha fringe. |
| `powershell -File tools/run_checks.ps1` | Full project suite, run before every push. Shared engine regressions must stay green. |

`<godot>` is `.tools/godot/Godot_v4.5.2-stable_win64_console.exe` in the main checkout. Both tools above and `run_checks.ps1` find it automatically from a linked worktree. **Always headless with `--audio-driver Dummy`.** Never open the Godot editor or game windows: they froze the developer's PC before.

## 10. Recipes and contact sheets

- **[Required]** The pilot catalog includes `review_looks`. These are complete assembled appearances: base, parts per slot, all seven colours and a hair pattern. Provide one per Pilot v3 character plus colour variants, and they must validate as preview-able.
- `expression_looks` (optional) hold one face with several eyes, brows and mouth sets.
- `keeper_pack_review.py` writes:
  - `looks.png` (full size);
  - `thumbnails.png` (Sketchbook 128×160);
  - `room.png` (inside the burrow sanctuary frame next to the painted room);
  - `expressions.png`;
  - `bases.png` (the first look on every base);
  - `slot-<slot>.png` (component studies: the first review look with each part of that slot swapped in).

  These sheets are the developer's review material. They are a headless software composite matching the shader, not proof from a device.
- Ramp recolouring can be inspected by adding review looks that differ only in colours (dark, pale and saturated hair; several skin tones).

## 11. Replacement and save compatibility

Saved Keepers store `base`, part IDs per slot, colours and the hair pattern. They do not store art paths. A save that names an unknown ID or a no-longer-compatible combination is **refused at load**. That is why these rules are strict:

- **[Required]** A catalog that replaces the live one contains every shipped base and part ID, in the same slot, with the same `starter` and `entitlement`, still compatible with every base it supported. It also keeps all slots, hair patterns and colour channels. `MoonKeeperPackCheck.check_replacement` enforces this, and the pack test prints the gap count. Before a swap it must be **0**.
- **[Required]** Art is replaced *behind* IDs. A v3 painting of `rear_waves` simply becomes `rear_waves`. Names may change, IDs may not. New IDs are additive. Retiring an ID needs a save migration written and tested by Claude, so avoid it.
- **[Required]** The live catalog switch, copying an approved v3 into `content/keeper_portraits.json`, happens only after developer approval. Claude performs it on the app branch. No save migration is needed when the replacement gap is 0.
- Pilot v3 itself does not need all 42 v1 IDs. It may be a focused set for the four characters, using existing IDs where a component plays the same role (for example `rear_waves`, `eyes_almond`) and new IDs elsewhere. Covering every remaining v1 ID is a post-approval production task.

## 12. Ownership of files in the parallel workflow

| Owned by the art workstream (Codex, `art/keeper-pilot-v3`) | Owned by the app workstream (Claude, `feat/keepers-atelier`) |
|---|---|
| `assets/keepers/pilot-v3/**`, `content/keeper_portraits_v3_pilot.json`, `content/keeper_portraits_v3_manifest.json`, `docs/keeper_v3_art_prompts.json`, `docs/art-review/keeper-pilot-v3/**`, `docs/KEEPER_V3_ART_STATUS.md` | Everything else, including the renderer (`scripts/ui/keeper_portrait.gd`, `portrait_tint.gdshader`), the catalog, validation and ingestion code, the live `content/keeper_portraits.json`, saves, CURRENT_GOAL and AGENT_HANDOFF |

If the art needs a contract or tooling change, describe it in `docs/KEEPER_V3_ART_STATUS.md` under "Requests to the app workstream". Do not edit shared engine files on the art branch. Claude will implement it on the app branch and record it in DECISIONS.md. The art branch then merges `feat/keepers-atelier` to pick it up.
