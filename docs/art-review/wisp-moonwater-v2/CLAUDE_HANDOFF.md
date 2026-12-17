# Claude handoff — Wisp on approved Moonwater V2

**Current development-integration package: `technical/wisp-moonwater-v2`.** The developer explicitly approved all three V2 lantern positions. `approval.json` preserves the exact approval and reviewed image hashes. Final release approval remains separate.

This supersedes the original WISP-02 backdrop choice for *Where the Lanterns Go*. The older `technical/wisp-three-position-v1` package remains intact as history/fallback. Do not mix its 1280 × 801 canvas or anchors with this package. Preserve original sources and existing saved IDs.

## Selective integration

Use only the five PNGs and their `.import` settings listed in `integration-manifest.json`. The central package puts them in `prepared/`. Do not merge the whole art branch or ship preview images, masks, recipes, approval documents or fixtures.

| Resource | Proposed application destination | Notes |
|---|---|---|
| moonwater | `res://assets/tales/wisp_lanterns/moonwater.png` | Approved Moonwater V2, native 1188 × 1320; exact original PNG bytes |
| lantern | `res://assets/tales/wisp_lanterns/lantern.png` | Same approved 79 × 155 prop |
| reflection | `res://assets/tales/wisp_lanterns/reflection.png` | Same approved 134 × 142 reflection |
| glow | `res://assets/tales/wisp_lanterns/glow.png` | Same approved 134 × 52 local glow |
| wisp_fp3 | `res://assets/familiars/poses/wisp_lantern.png` | Same approved 410 × 512 story pose; FP2 retained |

Current H5 everyday art remains unchanged and must not be replaced by FP3. Source backdrop: `approved/environments/Moonburrow_Moonwater_V2.png` at central commit `575af5c40fd39859c3252777301e5ddd738eea3b`, SHA-256 `98f0b6aff5bad2691c174d064e9c2ac5a03409280fe6a9936524f8e08d2b6c7c`.

**Canvas 1188 × 1320.** Origin top-left; x right, y down; all `at` values mean cropped-texture top-left, not sprite centres. Preserve aspect ratio. The painting is not cropped or stretched. All props retain scale 1. Contacts are left (285,730), centre (570,730), right (855,730).

| Position | Reflection at / order 10 | Glow at / order 20 | Lantern at / order 30 |
|---|---|---|---|
| Left | (218,725) | (218,707) | (246,579) |
| Centre | (503,725) | (503,707) | (531,579) |
| Right | (788,725) | (788,707) | (816,579) |

Moonwater remains fixed at (0,0), order 0. Reuse shared textures across positions, rather than prebaking three backgrounds. The reflection and glow are the previously approved complementary alpha split; move both together initially. No regeneration or repainting occurred in this update.

The import settings are lossless, straight alpha, no border processing or mipmaps; FP3 has a 512px import cap. Reimport at final application paths; cached destinations and generated UIDs from the isolated art fixture are not portable identities.

## Validation and outstanding checks

See `static-check.json`, `godot-check.json` and `reproducibility.json` for actual evidence. All three full composites match the approved review exactly. Background pixels outside the overlays remain exact. The V2 source file and four inherited textures are byte-preserved. Existing V1 resources and review images remain unchanged.

The Godot checks use an isolated nonshipping project and the pinned prior application domain snapshot, not the live application. Actual UI framing, GPU rendering/motion, Android touch, lifecycle, saves, measured memory/FPS and human acceptance still require integration testing. The full native portrait backdrop has a different aspect ratio and memory cost from V1; do not silently crop it to the old landscape frame.

Use the approved narrative and real saved IDs. The `wisp_art_positions` fixture and `placement`/left/centre/right test options are not shipping story or migration contracts. No dialogue or position-selection gameplay was introduced by this package.

Keep the painting static. Any initial motion should affect only the small reflection/glow layers, with reduced-motion stills. A later water shader requires a bounded water mask and device proof; never distort the entire opaque scene. The right lantern sits in the door-reflection area, as explicitly approved in the review.

No app checkout, device, saves or signing files were touched. Preserve progress and established signing/test boundaries. Integrate selectively, then verify portrait framing, all three positions, controls, offline behavior, Back/cancel/reopen and any implemented tale-state persistence on the physical phone.

## Reproduction

Canonical scripts live in `tools/wisp_moonwater_v2` on the game-art branch `art/wisp-moonwater-v2`. Run `prepare.py`, then `godot_check.py`, then `finalize.py` through the worktree's `agent_session.py run --agent codex --` wrapper while holding its writer lease. Python uses the existing ignored `.tools/button-python` dependencies; Godot is the existing 4.5.2 standard console. Central `recipes/` are preserved snapshots and expect that worktree layout.
