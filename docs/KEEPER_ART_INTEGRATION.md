# Painted Keeper art: what the app needs before a swap

This is the app workstream's side of the painted-art handoff. The art contract itself (canvas, layers, ramps, metadata, validation commands) is in [KEEPER_V3_ART_PIPELINE.md](KEEPER_V3_ART_PIPELINE.md) and stays owned jointly with the art workstream. Nothing here changes that contract. No candidate art is integrated; the live catalogue is still `content/keeper_portraits.json` (pilot v1, 42 parts, 83 layers).

## 1. What a swap must keep

Saves, saved outfits, wardrobe looks and the first-look choice store **IDs**, never art paths. A replacement catalogue is acceptable only when `MoonKeeperPackCheck.check_replacement(live, pack)` reports **0 gaps**. Since this checkpoint it refuses:

| Change | Why it would break something |
|---|---|
| A shipped base or part ID missing | A saved Keeper naming it is refused at load. |
| A part moved to another slot | Saved appearances and wardrobe looks put it in the wrong slot. |
| `starter` or `entitlement` changed | Ownership changes: a free piece becomes locked, or the reverse. |
| A base compatibility dropped | A saved combination becomes invalid. |
| A slot, hair pattern or colour channel missing | Saved appearances name them. |
| **New:** a Keeper palette ID missing | Wardrobe looks and saved outfits name palettes. |
| **New:** a new exclusion between two shipped parts | A saved Keeper, outfit or look wearing both becomes invalid. |

Names, layer files and layer order may change freely: art is replaced behind IDs.

## 2. Coverage today

The rejected Pilot v2 pack already covers 28 of the 42 live IDs. Its test reports the 14 still to paint before any full swap: `rear_bob`, `rear_crop`, `rear_curls`, `front_swept`, `fringe_curl`, `midnight_lace`, `hearth_sweater`, `mosswild_collar`, `cat_ears`, `round_glasses`, `hoop_earrings`, `crescent_piercing`, `back_moss`, `back_prism`. Pilot v3 (four characters, focused set) is not expected to cover all 42; coverage of the remainder is a post-approval production task (pipeline §11).

## 3. Rehearsal test

`tests/keeper_integration_test.gd` (in `run_checks.ps1`) rehearses a swap without any candidate art. It repaints every live part behind its ID (renamed, layers reordered), then proves:

- the replacement check reports 0 gaps and the catalogue validates;
- the default look, every wardrobe look and every review look stay valid;
- a portrait still composes;
- each breaking change in the table above is refused.

It also checks that every folder under `assets/keepers/` is either used by the live catalogue or excluded from exports.

## 4. Exports

Exports now exclude `assets/keepers/pilot-v2/*` (70 files, about 1 MB) and `content/keeper_portraits_v2_pilot.json`. They stay in the repository as review history. When v3 is approved and becomes live, pilot-v1 becomes unused: exclude it in the same change, and the integration test will fail until that is done. Candidate v3 files live only on `art/keeper-pilot-v3` and are never on this branch.

## 5. Texture memory and composition

- Layers import with lossless compression and a 512 px size limit (`process/size_limit=512`, enforced by `tools/set_import_cap.py`). A 512×640 RGBA layer is about 1.3 MB of texture memory.
- A composed Keeper uses roughly 20–25 layers. Godot caches each texture once, so a screen with several Keepers that share parts costs far less than the sum of their layers. Worst case, a fully distinct Keeper is about 30 MB.
- The phone's measured process memory during QA24 was 224–274 MiB with pilot v1 (SVG layers rasterised to the same cap), so the painted set is expected to be the same order of size. **Measure on the Moto G before approving a swap**: `tools/android_keeper_pilot_qa.py` records memory around the Sketchbook and editor.
- Thumbnail caching is **not** implemented: there is no measurement showing composition is slow. Add it only if the Sketchbook with the maximum number of Keepers measures badly on the device.

## 6. Order of a swap (after developer approval)

1. The art branch reports 0 gaps against the live catalogue and passes `keeper_component_pack_test.gd`.
2. On `feat/keepers-atelier`, copy the approved catalogue to `content/keeper_portraits.json` and the art into its folder. Exclude the retired folder from exports.
3. Run `run_checks.ps1`, including `keeper_integration_test.gd`.
4. Build a QA APK, update the QA app non-destructively and check an existing Keeper, a saved outfit and a wardrobe look on the phone, plus memory.
5. Record the decision in DECISIONS.md.
