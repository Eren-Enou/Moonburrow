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
| **New (Dec 8, Living World cycle):** a part loses a colour channel it could be recoloured on | Players recolour each piece independently. Their chosen colour is saved per channel, and on that piece it would silently disappear. |
| **New (Dec 8):** a part loses its hair-pattern layer | Saved two-tone and streaked hair would draw plain. |

Names, layer files and layer order may change freely: art is replaced behind IDs. A repaint may **add** layers or channels.

**Coordination note for the art workstream.** The last two rows tighten the contract. Pilot v3 pieces that replace a shipped ID must keep at least the colour channels and hair-pattern layers of the piece they replace. New IDs are unaffected. Why: independent recolouring and hair patterns are saved player choices (ATELIER_CONTRACTS.md). This was added without changing any shipped content and is recorded in AGENT_HANDOFF.md for Codex to read before the next pack.

## 2. Coverage today

The rejected Pilot v2 pack already covers 28 of the 42 live IDs. Its test reports the 14 still to paint before any full swap: `rear_bob`, `rear_crop`, `rear_curls`, `front_swept`, `fringe_curl`, `midnight_lace`, `hearth_sweater`, `mosswild_collar`, `cat_ears`, `round_glasses`, `hoop_earrings`, `crescent_piercing`, `back_moss`, `back_prism`. Pilot v3 (four characters, focused set) is not expected to cover all 42; coverage of the remainder is a post-approval production task (pipeline §11).

## 3. Rehearsal test

`tests/keeper_integration_test.gd` (in `run_checks.ps1`) rehearses a swap without any candidate art. It repaints every live part behind its ID (renamed, layers reordered), then proves:

- the replacement check reports 0 gaps and the catalogue validates;
- the default look, every wardrobe look and every review look stay valid;
- a portrait still composes;
- each breaking change in the table above is refused, including a dropped colour channel, a dropped hair-pattern layer and a renamed entitlement;
- every wardrobe look, recoloured in unusual colours, stays a valid saved Keeper, and saved outfits stay valid under the repainted catalogue;
- errors are visible but safe. A recipe the catalogue cannot draw shows the default Keeper, marked `fallback` and with a warning, instead of a blank frame. A missing layer file draws the fallback emblem instead of a hole or a crash.

**On the phone:** the isolated playtest app's chooser has an "Art swap rehearsal" screen (`tests/android_playtest_entry.gd`, never in the gift). It draws every look through the same stand-in repaint on the Moto G's own renderer, shows the replacement-check verdict and both error cases, and writes nothing. A candidate catalogue is checked on the host with `tools/keeper_candidate_check.gd` (§8). The phone screen shows only the stand-in.

It also checks that every folder under `assets/keepers/` is either used by the live catalogue or excluded from exports.

## 4. Exports

Exports now exclude `assets/keepers/pilot-v2/*` (70 files, about 1 MB) and `content/keeper_portraits_v2_pilot.json`. They stay in the repository as review history. When v3 is approved and becomes live, pilot-v1 becomes unused: exclude it in the same change, and the integration test will fail until that is done. Candidate v3 files live only on `art/keeper-pilot-v3` and are never on this branch.

## 5. Texture memory and composition

- Layers import with lossless compression and a 512 px size limit (`process/size_limit=512`, enforced by `tools/set_import_cap.py`). A 512×640 RGBA layer is about 1.3 MB of texture memory.
- A composed Keeper uses roughly 20–25 layers. Godot caches each texture once, so a screen with several Keepers that share parts costs far less than the sum of their layers. Worst case, a fully distinct Keeper is about 30 MB.
- The phone's measured process memory during QA24 was 224–274 MiB with pilot v1 (SVG layers rasterised to the same cap), so the painted set is expected to be the same order of size. **Measure on the Moto G before approving a swap**: `tools/android_keeper_pilot_qa.py` records memory around the Sketchbook and editor.
- **Larger copies for large portraits (optional, painted packs only).** A pack may hold a second copy of every layer in a `large/` folder beside it: the same file, imported at up to 1024 px. `MoonKeeperPortrait` uses them only where a portrait is shown for its own sake (the viewer, a visited frame, a saved picture) **and** is drawn at least 1.6 times larger than its ordinary layers. So the S26 Ultra's viewer uses them and the Moto G's does not; a saved picture uses them on both. On screen the ordinary layers show first and the face sharpens all at once. `check_import_caps` refuses a partial set or a copy whose bytes differ. Make them with `tools/make_large_keeper_layers.py`. Cost: about 3.2 MiB per layer while shown.
  - Tried on the v3 pilot pack in a throwaway copy (43 layers, 22 in the portrait): sharp after 67 ms on this PC, about 71 MiB more while open, released on closing. **Not measured on a phone.**
- Thumbnail caching is **not** implemented: there is no measurement showing composition is slow. Add it only if the Sketchbook with the maximum number of Keepers measures badly on the device.

## 6. Order of a swap (after developer approval)

1. The art branch reports 0 gaps against the live catalogue and passes `keeper_component_pack_test.gd`.
2. On `feat/keepers-atelier`, copy the approved catalogue to `content/keeper_portraits.json` and the art into its folder. Exclude the retired folder from exports. Run `tools/make_large_keeper_layers.py` (§5), import, and run it again.
3. Run `run_checks.ps1`, including `keeper_integration_test.gd`.
4. Build a QA APK, update the QA app non-destructively and check an existing Keeper, a saved outfit and a wardrobe look on the phone, plus memory.
5. Record the decision in DECISIONS.md.

## 7. B3f against the live contract (Dec 8 stabilisation)

`check_replacement` was run on the committed B3f catalogue (`origin/art/keeper-pilot-v3` 23667f9, read only):
- **18 gaps, all missing shipped part IDs:** rear_bob, front_parted, front_swept, front_short, fringe_blunt, fringe_wisps, fringe_curl, ears_elf, nose_angular, mouth_fangs, star_marks, mosswild_collar, celestial_drape, cat_ears, velvet_choker, crescent_piercing, keeper_keepsake and back_prism.
- **No other gaps.** The 24 shared parts keep their slot, ownership, bases, colour channels and hair-pattern layers. Every palette, slot and hair pattern is present.

Discrepancies to resolve before a swap (none changes Codex's branch):
1. **Hair structure.** B3f paints each hairstyle as one `rear_hair` part (rear layer at order 10, front at 100). Live saves combine separate `rear_hair`, `front_hair` and `fringe` IDs, and the default Keeper wears `front_parted` and `fringe_wisps`. Either B3f keeps the six front and fringe IDs as painted pieces that fit its hairstyles, or the app adds a coordinated save migration. That migration does not exist yet and needs the developer's approval.
2. **Dye masks.** B3f layers carry `dye_masks` (HAIR_DYE_INTERFACE.md). **Implemented Dec 9** (`85a3942`): drawn by the game and the review renderer, validated by the pack check, and verified on the phone's GPU (ART_COORDINATION.md, ANDROID_QA.md).
3. **Draw order.** B3f puts front glasses, earrings and necklace at 95, under front hair at 100. **Reconciled Dec 9:** the pipeline doc now requires only a numeric order and treats its bands as a convention.
4. **Validation hardened.** The catalogue now refuses a layer without `art`, `channel` or `hair_pattern` (the portrait reads all three), and a hair-pattern layer without a colour channel.

## 7a. Optional catalogue fields for the painted package (Dec 9)

All are optional; the live catalogue uses none. `validate()` checks them and `tests/keeper_editor_test.gd` covers them.

| Field | Where | Meaning |
|---|---|---|
| `retired_to` | part | The ID stays so saves load, but the piece is not offered. `""` draws nothing; an ID draws that piece. `layers` must be empty. Only the developer's approved list passes C2 (`MoonKeeperPackCheck.APPROVED_RETIREMENTS`) |
| `whole_hairstyle` | `rear_hair` part | Paints its own front hair; "Surprise me" adds no side locks or fringe |
| `proportions` | top level | `sizes` and `families`: the same feature drawn at several sizes |
| `facial_shading` | slot | Optional shading, shown as "Shading" in the Face tab |
| `name` | base | Shown in the face-shape picker, which appears with two or more bases |
| `fit` | layer | `[left, top, width, height]` in frame units: the picture is drawn there instead of over the whole frame, and cut off at the frame's edge. Drawn by the portrait and the review renderer; added Dec 11 for Gathered coils, Curtain locks and five brow variants (KEEPER_ART_REQUESTS.md) |

Layers with equal orders are drawn in the catalogue's slot order, never in the order the player chose them.

**C10 does not notice old stand-ins.** A playtest may still use Pilot v1 files for pieces not painted yet. The live switch may not: exclude `assets/keepers/pilot-v1/*` first, which makes C10 fail if anything still uses them.

## 8. Candidate acceptance check and swap procedure (Dec 9)

`tools/keeper_candidate_check.gd` gives a candidate catalogue an objective verdict. It reads only: no content, save or art is written. Each criterion is PASS, FAIL or NOT RUN. The verdict is **READY for developer approval review** only when every criterion passed. A criterion that could not run never counts as a pass, and no gap is waived.

| # | Criterion |
|---|---|
| C1 | Uses only fields the app reads (`unsupported_fields` empty) |
| C2 | Replacement check: 0 gaps (§1: IDs, slots, ownership, bases, palettes, patterns, channels, hair-pattern layers, exclusions) |
| C3 | The catalogue validates (structure, layers, dye-mask references) |
| C4 | Every layer and mask file is present, decodable and registered; tinted layers are grayscale; masks are exact gray and opaque |
| C5 | Import settings: 512 px cap; masks lossless, no mipmaps, never VRAM *(art inside the project only)* |
| C6 | The **live** default (what every existing Keeper started from), the candidate default, every wardrobe look and every review look stay valid |
| C7 | Every given player save (copies, never originals) loads under the live catalogue **and** under the candidate |
| C8 | Every look composes through `MoonKeeperPortrait` with no fallback and no missing art *(art inside the project only)* |
| C9 | Worst single Keeper is at most 40 MiB of layers, counting each distinct file at its **imported** size (or at the 512 px cap for art outside the project) |
| C10 | Exports ship exactly the Keeper art folders in use *(art inside the project only)* |
| C11 | No piece still borrows the live game's older drawing. A catalogue that brings no new art borrows nothing (Dec 11) |

`tests/keeper_candidate_check_test.gd` (in the suite) proves:
- the live catalogue with a real save is READY;
- a repaint behind the same IDs is READY;
- a missing piece fails C2, C6 and C7 and is named;
- new art beside pieces still drawn with the live set is never READY, and each of them is named;
- art outside the project, or no saves given, is never READY.

**Procedure** (the developer approves each numbered gate):

1. **Fetch and extract read only.**
   ```
   git fetch
   git show origin/art/keeper-pilot-v3:<path>/catalog.json > <scratch>/catalog.json
   ```
   Extract each referenced file the same way into `<scratch>/root/<path>`. Never check out or modify the art branch or its worktree.
2. **Pre-check outside the project.**
   ```
   godot --headless --path . --script tools/keeper_candidate_check.gd -- --catalog <scratch>/catalog.json --art-root <scratch>/root --save <copy of a save> --json <scratch>/report.json
   ```
   C1–C4, C6, C7 and C9 must pass. Fix gaps on the art branch (Codex), not by substitution here.
3. **After developer approval of the art:** on a branch from `feat/keepers-atelier`, copy the art into `assets/keepers/<pack>/`, run `python tools/set_import_cap.py assets/keepers/<pack> 512` (add `--masks` for mask folders), and run `--headless --editor --import`. Then run the check with the in-project catalogue and no `--art-root`. **Every criterion must pass.**
4. Replace `content/keeper_portraits.json`. Exclude the retired pilot folder from every export preset, which C10 then confirms. Run `run_checks.ps1`.
5. Build a playtest APK and update the isolated playtest app.
   - On the phone: the established and fresh sanctuaries, an existing Keeper, a saved outfit, three wardrobe looks, each hair pattern, and the dye-mask samples in the rehearsal.
   - Measure memory at the editor and a full Sketchbook (`android_playtest.py memory`, `tapprobe`).
   - Main and QA saves are guarded throughout.
6. Record the decision in DECISIONS.md. The gift build follows the release checklist; the original debug installation is never replaced without the developer.

**Current candidate** (B3f, art `378b88f`, Dec 9, outside the project):
- C1, C3, C4 and C9 pass. All 182 files pass the content checks; the worst Keeper is an estimated 33.8 MiB.
- **C2 fails:** the 12 missing IDs (ART_COORDINATION.md).
- **C6 fails:** the live default and 10 of the 16 wardrobe looks wear a missing piece.
- C5, C7, C8 and C10 not run.
- **Verdict: NOT READY.**

## 9. The provisional painted Atelier (Dec 11)

[PAINTED_ATELIER_PLAYTEST.md](PAINTED_ATELIER_PLAYTEST.md) has the inventory, the results and what is missing. How it is put together:

- `python tools/build_painted_candidate.py` rebuilds everything from the art branch at one commit, through Git alone. It refuses a file that does not match Codex's own hashes, and a B3j piece that has neither a place nor a reason to be left out. Run it, import, run it again, import.
- It writes `assets/keepers/pilot-v3/` (the art branch's own paths), `content/keeper_portraits_painted.json` and `docs/art-review/keeper-painted/`.
- **The game never carries it.** Every preset in `export_presets.cfg` leaves both out; only the playtest stage takes that exclusion away. `keeper_integration_test` and `test_android_release_isolation` hold this.
- Preflight runs the whole acceptance check inside the playtest stage. `--playtest` accepts exactly the six known stand-ins and nothing else; the verdict still reads NOT READY.
- `tests/painted_atelier_test.gd` presses every piece's button in the real editor. With `-- --write` it records what it reached in `access.json`.

**When Codex's package arrives:** put its art and catalogue in place of these, delete `build_painted_candidate.py`, its fallbacks and the exclusions, and follow section 8 from step 3. The paths are the same, so most pictures will not change.
