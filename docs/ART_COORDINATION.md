# App ↔ art coordination: interfaces, open questions, ownership

The app workstream's (Claude's) answer to the art workstream's (Codex's) requests on `art/keeper-pilot-v3`. Read alongside KEEPER_ART_INTEGRATION.md (what a swap must keep) and the art branch's KEEPER_V3_ART_STATUS.md. Last reconciled **December 9, 2026** against art commit `378b88f` (read only; never merged, and the art worktree was not touched).

## Ownership

| Area | Owner |
|---|---|
| Source paintings, layers, masks, recipes, art review evidence, the art branch and its worktree | Codex |
| Renderer (portrait, shader, review renderer), catalogue and pack validation, saves and migrations, UI, playtest/QA apps, Android | Claude |
| The live catalogue `content/keeper_portraits.json` | Claude changes it, and **only** after the developer approves a candidate with 0 replacement gaps (KEEPER_ART_INTEGRATION.md §6) |
| `KEEPER_V3_ART_PIPELINE.md` (the shared contract) | Joint: a change is agreed here first, then recorded on both branches |
| Approval of art, of any save-schema change, and of the swap | The developer |

## Agreed and implemented

| Request (art branch) | App answer | Where |
|---|---|---|
| **Numerical dye masks** (`HAIR_DYE_INTERFACE.md`) | **Implemented as proposed** (`85a3942`) | portrait_tint.gdshader, MoonKeeperPortrait, MoonPortraitTint, keeper_catalog.gd, keeper_pack_check.gd |
| Jewellery under front hair (95/100), arms 19, horns 120, clips 130 | **Accepted.** The app draws any order from 0 to 1024; the pipeline table is now a convention | KEEPER_V3_ART_PIPELINE.md §3 |
| `keeper_ingest.gd` parse error at `options.frame.split` | **Already fixed** on the app branch at `3d0ce9a`, after the art baseline `1beb8de`. The launcher runs (prints its usage) under Godot 4.5.2 | tools/keeper_ingest.gd |
| **Independent makeup** (`b3g-facial-options/MAKEUP_INTERFACE.md`) | **Implemented** with synthetic stand-ins, Dec 9 (the developer's Tales goal, M4). No painted makeup is in the live catalogue, so players see nothing new yet | keeper_catalog.gd, keeper_portrait.gd, portrait_tint.gd, keeper_view.gd, save_store.gd, keeper_review_raster.gd; tests/makeup_test.gd |
| Palette preservation and no new exclusions between shipped parts | In the replacement check since the Living World cycle; also refuses dropped colour channels and hair-pattern layers | KEEPER_ART_INTEGRATION.md §1 |

### The dye-mask contract as implemented

- **Field:** an optional `"dye_masks": {"split": path, "streaks": path, "gradient": path}` on a layer with `"hair_pattern": true`. Any subset of the three is allowed. One mask file may be shared by a hairstyle's rear, front and fringe layers.
- **Selection rule,** the same in the runtime renderer and the review renderer (`MoonKeeperCatalog.dye_mask_path`):
  - a mask is used only for a non-solid saved pattern that the layer has a mask for;
  - solid never uses one;
  - layers without masks, and patterns a layer has no mask for, keep the old UV formula exactly.
- **Rendering:** `tint = mix(hair_primary, hair_secondary, mask.r)`, then the existing ramp or multiply on the original grayscale value, with the source alpha unchanged. The sampler has no `source_color` hint, so the weights are read as numbers.
- **Validation** (the game and the pack check refuse, rather than drawing blank hair):
  - keys other than split, streaks or gradient;
  - non-PNG/WebP paths and missing files;
  - masks on a layer that is not a hair-pattern layer;
  - masks that are not registered to the 512×640 frame (an exact multiple, at least 512 wide);
  - masks with any non-gray pixel;
  - masks with any non-opaque pixel.
- **Import settings,** checked from the `.import` file: `compress/mode=0`, `mipmaps/generate=false`, `process/size_limit` from 1 to 512, `detect_3d/compress_to=0`. To apply them: `python tools/set_import_cap.py <mask folder> 512 --masks`.
- **Not added:** new saved patterns (underlayer/peekaboo), new appearance fields, or a schema change.

### The makeup contract as implemented

The proposal's semantics are accepted. Painted makeup plugs in as catalogue data only:

- **Kinds:** `shadow`, `blush`, `liner`, `lashes`, `lipstick`. `facial_shading` is not a player cosmetic in this contract. It stays a part slot or base detail if painted.
- **Catalogue:** an optional top-level `"cosmetics"` object, one entry per kind:
  `{"name", "order", "tint": "ramp" (default) | "multiply", "default_color": [r,g,b,1], "styles": [...]}`.
  - **Eye kinds and blush:** each style is `{"id", "name", "art"}`. It may also carry `"eyes": [eye part ids it fits]` and `"art_by_eyes": {eye id: path}` for per-eye shapes.
  - **Lipstick:** each style is `{"id", "name", "masks": {mouth part id: path}}`. A mouth without a mask draws no lipstick.
- **Art:** one grayscale source per style, on the 512×640 frame, mid-grey where the chosen colour should be (ramp). The app tints by the colour and fades by the amount at runtime. **Don't paint 25/55/100 variants:** one full-strength source per style is enough. Same import settings as the layers.
- **Suggested orders** (any 0–1024 works):
  - blush 63;
  - shadow 68;
  - liner 72.5, so it sits over the eye details at 72;
  - lashes 73;
  - lipstick 84.5, so it sits over the lip colour at 84 and under the mouth's line art at 85;
  - freckles 88.
- **Saved appearance** (schema v5): an optional `appearance.cosmetics = {kind: {"style", "color": [r,g,b,1], "amount": 0..1}}`.
  - Missing means none, and so does every kind being off: the key is removed and the recipe is the legacy one.
  - Amount 0 draws nothing.
  - A style without a shape for the chosen eyes or mouth stays saved and draws nothing; the editor says so.
  - A v4 document carrying makeup is refused.
  - Outfits never capture makeup; wearing an outfit keeps the Keeper's own.
- **Validation** (game and tests): unknown kinds and styles, duplicate style ids, missing or non-`res://` art, masks for unknown mouths, fits for unknown eyes, out-of-range orders, and the free Keeper wearing makeup. In appearances: bad colours (not four numbers, alpha other than 1, NaN, over 1) and bad amounts (NaN, infinite, outside 0..1, text).
- **Editor:** the Face tab gains a Makeup section only when the catalogue has styles. It works one kind at a time, with None or a style, Light / Medium / Full (0.35 / 0.65 / 1.0), and the lip swatches plus found colours.
- **Stand-ins:** `synthetic://` paths, used only by tests and the playtest app's Art swap rehearsal (section "Makeup"). The review raster accepts `makeup=<amount>` to draw the same stand-ins on every review look.
- **What the art branch needs to do:**
  1. Add the `cosmetics` section to a candidate catalogue, with one source per style.
  2. Run the candidate check; the game validates the new section.
  3. Ask for approval.

  The live catalogue gains makeup only after approval.

### Checked against the art branch at `378b88f`

| Check | Result |
|---|---|
| Replacement check on `b3f-production/catalog.json` | **12 gaps, all missing shipped part IDs:** front_swept, front_short, fringe_wisps, fringe_curl, ears_elf, nose_angular, mouth_fangs, star_marks, mosswild_collar, celestial_drape, crescent_piercing, back_prism. The 30 shared parts keep slot, ownership, bases, channels and hair-pattern layers; no palette, slot or pattern gaps |
| New mask validator on all 48 committed masks (extracted read only) | **0 content failures:** registered, exactly gray, opaque |
| Full candidate check (`tools/keeper_candidate_check.gd`, KEEPER_ART_INTEGRATION.md §8) on the catalogue and all 182 extracted files | **NOT READY**. C2 fails (the 12 IDs). C6 fails: the **live default**, which every existing Keeper started from (it wears `fringe_wisps`), and 10 of 16 wardrobe looks. Everything else that can run outside the project passes |
| Their committed mask `.import` files | **48 need `detect_3d/compress_to=0`** (Godot's default is 1). Everything else passes. **Action for Codex:** run `set_import_cap.py --masks` on the mask folders |

**On the phone:** the playtest app's Art swap rehearsal now shows three dye samples (mask/split, no mask/split, solid) in pure red and blue. Their measured colours are in ANDROID_QA.md, which records whether the phone's GPU reads the weights as numbers.

### Checked against the art branch at `bc04989` (B3h, December 9)

Codex's handoff says B3h is a review package, **not** a drop-in catalogue, and that the next step is the developer's cosmetic-compatibility review. Checked read only: `styles/catalog.json` with its `cosmetics` replaced by `styles/cosmetics-library.json`, and every file extracted outside the project.

| Criterion | Result |
|---|---|
| **Makeup library against the live contract** | **Fits.** 5 kinds, orders, colours, the nine eye fits and twelve lipstick masks validate (C3); every makeup file is present, registered and grayscale (C4) |
| C1 Fields the app reads | Fail: `adaptive_art` (8 layers), `eye_variants` (3), `opacity_control` (5). These are the prototype fields Codex's note describes. They must be resolved offline before an integration export |
| C2 Replacement | Fail: the same 12 shipped IDs are missing |
| C6 Saved looks | Fail: the live default, 13 wardrobe looks and 6 review looks, all because of those IDs |
| C9 Memory | Pass: at most 32 files for one Keeper, including one of every makeup kind |
| C5, C7, C8, C10 | Not run: they need the art inside the project |

An early run listed 83 missing makeup files. That was an error in the app's checker, now fixed; **no action for Codex**. Shadow at order 71.5 is accepted: orders are data.

**Open:** the developer's approval of the painted makeup. After it, the makeup alone still cannot go live: it is fitted to B3h's eyes and mouths, so it ships with the painted faces, not onto the Pilot v1 placeholders.

## Status at B3j (`47359be`), December 9

ATELIER_INTEGRATION_AUDIT.md is the full comparison. In short: the app's renderer reproduces B3j's four curated portraits, but **an integration-ready package does not exist yet**. **The developer approved all eight recommendations on December 9. Codex's next task is [CODEX_ATELIER_PACKAGE_BRIEF.md](CODEX_ATELIER_PACKAGE_BRIEF.md).** It supersedes the open items below on the 12 missing IDs, proportions and the four heads.

B3j's makeup orders (69.2, 69.4, 69.6) replace the 71.5 to 73 orders mentioned below, and must be used with B3j's masks.

## Tried on the phone (December 11)

`47359be` is still the newest art commit, and the consolidated package has not arrived. The app rebuilt the brief's selection from B3j and put it in the playtest app: PAINTED_ATELIER_PLAYTEST.md. Nothing on the art branch was changed.

**For Codex,** section 4 of that document: the six paintings in order, and eight corrections seen on the phone. The first is the most visible: small holes in the paint of most eyes and four mouths, with a count for each piece. The package still comes as the brief describes and will replace the rebuilt one; same IDs, same paths.

**Later on December 11:** the developer saw it and is generating the old drawings' replacements and new brow shapes themself: KEEPER_ART_REQUESTS.md. The app now places Gathered coils and Curtain locks with a layer's new `fit` field; the package may carry the same values or repaint the two (section 4 there).

## Open: needs the developer or a joint decision

1. **The 12 missing IDs.** The front and fringe IDs matter most: every saved Keeper made from the default wears `fringe_wisps` (and the default `front_parted`, which B3f now has). Options:
   - **(a)** Codex paints the missing IDs. This is the preferred option and needs no save change.
   - **(b)** The developer approves retiring some IDs with a save migration that maps each to a named replacement. That needs explicit approval per ID, a save version bump with an exact `.vN-original` backup, and a test on the gift recipient's actual save shape.

   The app will not silently substitute an unrelated piece (KEEPER_ART_INTEGRATION.md).

   **Planned Dec 9:** KEEPER_ID_MIGRATION_PLAN.md recommends a hybrid. Retire 7 small pieces (the four front and fringe pieces, `nose_angular`, `crescent_piercing` and `star_marks`) with explicit approved mappings and a v5 save migration. Ask Codex to paint the 5 that define looks or fantasy features: `mosswild_collar`, `celestial_drape`, `back_prism`, `ears_elf` and `mouth_fangs`. Each row awaits the developer's approval.

   **Update Dec 9:** the developer is having outfits and backgrounds painted. OUTFIT_BACKGROUND_BRIEF.md covers:
   - Tier 1: repaint `celestial_drape`, `mosswild_collar` and `back_prism` under the same IDs;
   - Tier 2: Hollowveil, Dreamtide and Neon signature outfits;
   - Tier 3: optional backgrounds.

   The hair and face gaps are expected to be covered by Codex's new hairstyles and features. Because no real save holds Keepers, the migration plan is likely unnecessary if the painted set ships before the gift.
2. **Independent cosmetics:** ~~decision pending~~ **resolved Dec 9.** The developer's Tales goal asked for it (M4), and it is implemented with stand-ins; see "The makeup contract as implemented" above. What remains is approval of painted makeup and the four-base picker (item 4). The earlier note, kept for history: the app agrees with the proposal's safety rules: the v1 appearance stays valid, cosmetics are absent by default, and intensity 0 must equal legacy rendering. Building it, though, is a save-schema change (an optional versioned `cosmetics` map) plus new UI, renderer support and migration tests. That makes it a **developer decision**, and with the Dec 20 feature freeze it is recommended **after the gift**, unless the developer prioritises it. Until then, cosmetics proofs stay on the art branch. The app's preferred shape when approved: `appearance.cosmetics = {slot: {"style": id, "color": [r,g,b,1], "amount": 0..1}}`, missing means off, one reusable source per style tinted at render time, and an alpha uniform for the amount.
3. **Mask manifest.** The pack's per-file manifest (`check_manifest`) covers layer files. Masks are validated directly, so a separate mask manifest is optional. If Codex wants approvals pinned to mask bytes, list masks in the main manifest with role `detail`. Joint decision.
4. **Four bases.** B3f adds `keeper_bust_b3_round`, `keeper_bust_b3f_heart` and `keeper_bust_b3f_tapered` beside the required `keeper_bust_v1`. The app supports extra bases as new IDs. The Atelier has no base picker yet: adding one is UI work after approval, not a contract change.

## How to keep this current

When the art branch publishes a new catalogue:
1. `git fetch`.
2. Extract the catalogue read only.
3. Run the replacement check and the mask checks as above. The commands are in KEEPER_ART_INTEGRATION.md §6 and §8.
4. Update the table and the date here.
