# Claude handoff — Wisp approved three-position artwork

The developer approved **FP3 and the refined reflection/glow for development** and authorized the three-position package. Exact latest receipt is art-source/wisp-three-position-v1/approval.json(orcentral source/approval.json). No further review hold remains for reusing that approved artwork at these3 registered positions. Final release approval and actual app/GPU/Android acceptance remain separate.

Use [REPORT.md](REPORT.md),[gallery](index.html),[assets.json](assets.json),[composites.json](composites.json),[runtime allowlist](integration-manifest.json) and[validation](validation.json). Game-art branch **art/wisp-three-position-v1**;central **technical/wisp-three-position-v1**. [Current status/publication commits](../../WISP_THREE_POSITION_STATUS.md). Frozen app snapshota7a5672 was read via Git only. Your H5 everyday painting is already integrated/phone-tested inyour own record;this package does not replace it orclaim those tests asours.

## Selective resource integration

Five runtime PNGs and their `.import` settings only:

| Resource | Proposed destination | Role |
|---|---|---|
| moonwater | assets/tales/wisp_lanterns/moonwater.png | Original WISP-02, 1280×801, unchanged |
| lantern | assets/tales/wisp_lanterns/lantern.png | Trimmed existing approved lantern |
| reflection | assets/tales/wisp_lanterns/reflection.png | Approved reflected pigment, alpha-factored |
| glow | assets/tales/wisp_lanterns/glow.png | Approved uppercontact light, alpha-factored |
| wisp_fp3 | assets/familiars/poses/wisp_lantern.png | Approved story pose, 410×512 |

Use the exact manifest hashes/import rules;reimport underfinal paths rather than assuming cache destinations are portable. Lossless, straight alpha, border processingoff, mipmapsoff. FP3 has512px import cap;scene resources no size limit. Current existing H5 catalogue reference andFP2 historical source remain intact. Do notcopy source masks, generated native art, review/mobile/detail images, code snapshots orvalidation fixture IDs into runtime exports. Do notmerge the entire art branch/history.

**Canvas1280×801;at=top-left;contacts330/640/950 aty460.** Base fixedat0, 0. Reflection10, glow20, lantern30. Use perposition offsets directly fromcomposites.json. The painted base, not padded frame edge, is anchored towater. The same three small textures are reused;do not prebake three copies ofthe room. This needs no new genericrenderer:current scene validator/layer selection passes.

The separate reflection/glow are a mathematically complementary alpha split ofthe approved combined effect. Static appearance differs byatmost1/255 fromreviewed rendering. RGB isshared where bands overlap;move both onthe same transform initially. Independently changing opacity, colour oroffset canchange the approved look andneeds visual checking, particularly underanimated water.

## What toimplement/test in the app

1. Reconcile the approved narrative/activity and actual saved IDs. `wisp_art_positions` andplacement left/centre/right are technical test identifiers, not production tale data. Art approval does notapprove new dialogue orforce a position-selection minigame. No save IDs were changed here.
2. Integrate selected resources/provenance through your existing helper. Source FP3/effect stilllive underhistorical review paths;the explicit receipts record subsequent approval. Do notinfer present approval solelyfromfoldernames ormove/overwrite FP2/original Moonwater. New explorationMoonwaterV2 is separate andwas not substituted.
3. Check actual UIframing/filtering and all 3 positions onthe phone, including the bright left moonlight andright door overlap. Use generous labelled controls ifthese become interactive;do notrequire tiny lantern-pixel hit targets. Validate Back, cancel/reopen, rapid changes, offline behavior andsave persistence forwhatever tale state isimplemented.
4. Start withsmall sprite-only reflection/glow motion anda static reduced-motion state. Never ripple the entire opaque painting:door/reeds/sky muststayfixed. Ifa water shader iswanted later, itneeds a bounded surface mask andGPU/MotoG measurement. No shader ormotion proof isprovided here.
5. Profile actual residency/FPS. Scene textures total4.057MiB base RGBA;withFP3 all 5total4.858MiB calculated, not measured. Preserve anyexisting progress and the shared stable signing/release workflow;no device operation wasdone here.

## Actual evidence/reproduction

3586 checks;3497 historical images unchanged;5 exact Godot RGBA imports;3 current-domain CPU composites within4/255;approved effect recomposition within1/255 inall 3;22 byte-identical rebuilt images. The first isolated import stopped during unused font processing;fonts were excluded fromthis non-UI fixture and the finalchain passed. No actual UI, GPU/motion, Android, save, performance orfinal release claim.

Canonical recipes:tools/wisp_three_position in the game-art worktree. Python3.12, ignored.tools/button-python Pillow/numpy/scipy, andGodot4.5.2 console foundvia sharedGit metadata. Isolated application:.tools/wisp-three-position-v1/application, unique nonshipping project/user-data folder, no main scene/autoloads. Under this worktree writer lease/run wrapper:

```powershell
python tools/wisp_three_position/prepare.py
python tools/wisp_three_position/render.py
python tools/wisp_three_position/godot_check.py
python tools/wisp_three_position/validate.py
python tools/wisp_three_position/reproduce.py
python tools/wisp_three_position/gallery.py
```

Preparation retains existing snapshots instead ofsilently refreshing app contracts onrerun. Use the recorded app commit whenrebuilding the isolated project;refresh deliberately onlywith newvalidation. No imagegen call isneeded. At handoff bothdedicated branches are pushed/clean;Codex releases onlyits localwriter lease. Confirm held=false beforewriting here;Claude retains app/device ownership. No main/app branch merge authorized.
