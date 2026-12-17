# Claude handoff — Phase II technical artwork

**December17 update:** actual prepared art is now in [moonburrow-art/technical/codex-phase-ii](https://github.com/Eren-Enou/moonburrow-art/tree/technical/codex-phase-ii/technical/codex-phase-ii) at **791d27ac7ab18b345d513e40ec7f534dadd68bda**.42 PNGs/imports plus retained Hex edit material,manifests and review sheets;108 files verified against the Git index and remote SHA. `publication.json` maps central paths to existing game-art paths/hashes. Do not interpret the historical unpublished/rejected note below as current: the developer explicitly requested publication and it succeeded. No approved originals,main branch,live app or phone changes. The original source snapshot remains b4ef710. Morel selected next; see [readiness](../morel-dream-garden/READINESS.md). Your latest application3fe9e58 was read from Git,not your checkout; it uses older prepared art and does not automatically adopt this package.

Worktree `C:\Users\Aaron\CoderViber2\Moonburrow-Art`; branch `art/technical-preparation-phase-ii`, baseline `b55636e`; first art checkpoint `6e02270`, full review/package checkpoint `92383f42d58e0a714be6616aea7fd156bdaef628` (pushed). Read [REPORT.md](REPORT.md), [gallery](index.html) and [integration-manifest.json](integration-manifest.json). Source revision `b4ef7109b47a780e8b32f5ea19939dc84cc1e268` in `Eren-Enou/moonburrow-art`. Its local `technical/codex-phase-ii` branch remains unchanged and unpublished: automatic approval review rejected the central-index publication command without a specific reason. No central source files changed. Use the fully published game-art mapping rather than assuming a central index exists. Final synchronization notes are in [../../ART_PHASE_II_STATUS.md](../../ART_PHASE_II_STATUS.md).

This is an **art review handoff, not an automatic installation**. Do not merge the entire art branch: it contains source recipes, experimental alternatives and review evidence. Your app snapshot used here is `b6e9f0ca8b7d36a8e4ed44e717273eb26df2c180`; fetch/reconcile your current code before selecting files. No live application assets/content/catalogue, device, save or signing changes were made.

## Candidate selection

42 textures under `assets/art-prepared/familiar-phase-ii-v1/`:20 approved-source derivatives,19 current-contract Velvet adaptations and3 separately gated Hex edits. Each has explicit `.import` settings and manifest SHA256. Temporary ignored `.tools/familiar-phase-ii/phase-ii-candidates.zip` is an exact review bundle, not an installer; [package evidence](package-evidence.json) records its hash/allowlist. Preserve existing art fallback; source IDs/file versions are not new saved IDs.

Use `prepared-assets.json` for every central source path/revision/SHA, proposed frame/crop/uniform size/placement and destination. Use `central-reconciliation.json` plus the manifest's preserved-input checksums for previous Hex/Velvet lineage; reuse previous Button/Hex/Velvet components, rather than recopying sources/history. No runtime file should come from reference/archive/review/proof folders. All painting authority remains in the central repository; approved-source preparation is separate from application acceptance.

## Application changes to consider only after review

1. Select approved-source character/background/prop textures. Characters512×640, shared ground256,610; seated poses deliberately shorter. Current Home aspect-fit/centring does not implement that ground convention automatically. Backgrounds1280×801 preserve native aspect. Avoid generic aspect stretching; measure actual screen crop/optical scale.
2. Hex: accept/reject each alternative independently. Read `hex-solutions.json` before changing bench positions. Clean native bench4:3; proposal1280×960. Current renderer effects contain fixed coordinates: reconcile flame/moonwater/growth and test all methods/phenomena, no duplicate cushion, cork retained. Notebook reflow solves decoration intrusion only; measure actual long-name/Unicode widget bounds and phone typography. Ribbon falloff does not restore absent painted ends.
3. Velvet: `velvet-scene-candidate.json` retains scene/category/option/color IDs and current narrative. Copy only chosen layer changes, not an entire stale tales file. Explicit decisions:40px matte bands, measured bridge640,432 versus placeholder640,320,128px ornament normalization and additive invitation overlay. Fabric order20 is tintable grayscale; trim30 untinted; independent shadows precede contact layers. All72 current-domain cases passed in isolation; verify live scene tinting/filtering/scroll and especially dusty-rose/rose on phone.
4. Wisp reflections: proposed water positions only, no new saved position IDs. Source-derived reflection is a technical proof, not an animation specification. H5 masters approved; FP2 approved older story art may use earlier motifs; FP3 stays review-only.
5. Selene masks/proof components use synthetic previous-compositor Keeper images, not personal saves. Build real portrait selection/rendering through your existing saved Keeper system only when appropriate. Preserve arched-frame pixels and separate source art from generated portrait texture.
6. Cinder: two folded-quilt static proposals, not new gameplay state. Nyx: diagnostic constellation diagrams must **not** be copied as runtime painting assets. Approved overlay source/gameplay spec is still missing.
7. Morel mature Dream Garden stays held. Six Atelier replacements still missing; preserve all ten hairstyles,48 masks,fits,blush,proportions,IDs/retirements. Do not activate another partial fragment or regenerate artwork being produced elsewhere.

## Local reproduction and safety

Python3.12 with existing ignored `.tools/button-python` packages (Pillow,numpy,OpenCV,scipy). Godot4.5.2 standard console is located by `common.engine()` from shared Git metadata; isolated app snapshot lives under ignored `.tools/familiar-phase-ii/application`. No SDK/signing/device helper needed.

Acquire the worktree writer lease before writes; do not request the device lease for this artwork task. Check `python tools/agent_session.py status`; after the previous holder releases, use `python tools/agent_session.py hold --agent codex` in a persistent process. Run under the wrapper:

```powershell
python tools/agent_session.py run --agent codex -- python tools/familiar_phase_ii/reproduce.py
python tools/agent_session.py run --agent codex -- python tools/familiar_phase_ii/godot_check.py
python tools/agent_session.py run --agent codex -- python tools/familiar_phase_ii/validate.py
python tools/agent_session.py run --agent codex -- python tools/familiar_phase_ii/package.py
```

`reconcile.py` is **intake**, not frozen reproduction: it refreshes source/app snapshots from current checkout/remotes. Do not run it blindly after central technical-index commits. For frozen reproduction, checkout/fetch original source commit b4ef710 in the isolated source clone, materialize approved paths, and use the recorded app revision; it must not be the live checkout. The one reference Nyx source is used only to establish its role, not to create runtime painting. Existing original generation output is retained; no new image generation is required.

42 exact RGBA imports,72 current-domain CPU cases,3,469 validation checks,202 byte-identical rebuild images and2,991 unchanged historical images passed. GPU/UI/Android/human acceptance remain open; do not report these as device tests. No save or ID migrations were introduced. Codex releases only its local writer lease after the final push; verify `held=false` before resuming here. Claude's independent app/device lease is not released or altered.
