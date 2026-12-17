# Claude handoff — Morel modular artwork v2

**Approved for development integration — December17,2026.** The developer approved the registered Moonbloom,Wildsong andCrystalroot outcomes andall27 habitat combinations as presented. **Claude can proceed with selective integration of this prepared artwork now;no further art-review approval is required for this reviewed package.** [Exact approval andreviewed hashes](../../../art-source/morel-modular-v2/integration-approval.json). Asset bytes,registration andvalidated evidence remain unchanged. Continue app/GPU/Android,save/redesign andfinal release acceptance as implementation checks;this is not final gift-release approval.

The developer approved all3 revised mature outcomes **for development** andauthorized this preparation. Read [REPORT.md](REPORT.md),[gallery](index.html),[integration-manifest.json](integration-manifest.json) and[assets.json](assets.json). Current art branch **art/morel-modular-v2**,from49f950a;central publication branch **technical/morel-modular-v2**. Final commit/central links are recorded in [Morel modular status](../../MOREL_MODULAR_STATUS.md).

## Selective integration contract

Only27 runtime PNGs andtheir `.import` settings under `assets/art-prepared/morel-modular-v2/` are candidate resources. Proposed app destination is `res://assets/tales/morel_dream/<id>.png`;the manifest maps each path/hash/source/placement. Reimport under its final path rather than assuming `.import` cache paths are portable. Do not copy masks,native cutouts,source atlases,whole-scene studies,review/mobile JPEGs orvalidation fixture IDs into the runtime package. Never merge this entire art branch/history into the app.

**Canvas1280×801;ground640,505;at=top-left.** Current appad00d75's placed-layer renderer handles arbitrary canvas aspect andcropped resources;no architecture rewrite is needed. Reconcile later app changes before integrating. Avoid a1280×800 forced stretch;let the existing aspect container preserve the documented canvas. All exact offsets,source crops/scales,layer orders andshadow/light references are in assets.json. Keep the canonical tray as the only room/background image.

Each habitat has3 categories ×3 options. “Moss/base” and“open shelter” use the shared invisible1px sentinel because current `validate_scenes()` requires a referenced layer even for empty visual states. These options should not draw an extra moss carpet ordummy shelter. For a transparent neutral texture,use the supplied resource rather than altering domain validation silently.

The6 `morel_art_*` scenes in scene-fixtures.json are **nonshipping technical fixtures**,not narrative data orapproved saved IDs. They contain correct resource/placement/order syntax andprove compatibility with the current selector. Adopt selected layer data in the approved tale's own scene/IDs. Do not copy the synthetic tale name or invent historical selections. No saved ID was renamed here.

Mature body+contact shadow are independent. Moonbloom also has a small independently replaceable ground-light layer. Do not apply a second character shadow over these by default. Fine painted root/moss contact remains baked in subject pigment. Historical habitat source roles remain in the provenance record;the subsequent developer review now approves the presented registered outcomes andall27 combinations for development integration. This does not retroactively approve unrelated archive/reference art orconstitute final release approval.

## Application work still required

1. Use the approved revised narrative to decide actual garden scene/category/option IDs,cultivation sequence,outcome mapping andoptional naming. The prototype shelter→outcome mapping is documented only as history;art testing covers allcross-cases.
2. Wire the existing `redesign` draft/confirm/cancel without changing the original remembered garden. Keep repeat rewards disabled andavoid timers,decay/consumption orwatering obligations. Preserve any existing progress/memory;no save change was made by this art work.
3. Integrate selected resource paths/import rules through your existing provenance/selection tooling. New refined sources still reside in central review/e993d2c;approval.json records the explicit subsequent development approval,so do not infer current approval solely from the historical folder name. No source painting needs to be moved/overwritten.
4. Check actual UI framing/filtering on desktop/GPU andthe Moto G. Nominal previews are not Android evidence. Use labelled buttons/large controls;the dormant bud/flower pixels are not adequate hit targets. Verify long/Unicode names,scroll/Back/rapid changes,cancel/reopen,original memory,current garden,lifecycle andno repeat rewards.
5. Profile actual texture residency andframe performance. All27 base RGBA textures total6.002MiB;one selected state3.974–4.731MiB calculated. This omits GPU/engine overhead andis not measured shipping performance. Review imports are lossless,straight alpha,no border processing,size limit0,mipmaps off;reconcile category rules/preflight rather than silently overriding them.

## Evidence and reproduction

4,198 checks;3,204 prior images unchanged;27 exact Godot RGBA readbacks;162 current-domain CPU composites within6/255;all27 habitats checked across6 states;81 full mature previews/162 mobile previews/6 unfiltered sheets. Native masks/cutouts preserve opaque approved RGB exactly;only partial edge pigment is cleaned. An early import shutdown crash andempty-option fixture failure were diagnosed;final clean chain passes. No live UI/GPU/Android result is claimed.

Python3.12 andthe existing ignored.tools/button-python Pillow/numpy/OpenCV/scipy packages;Godot4.5.2 standard located through the shared Git directory. Isolated stage:.tools/morel-modular-v2/application,synthetic projectname/user-data folder,no shipping autoload/main scene. Existing source/prompt originals remain unchanged.

After acquiring this art worktree's writer lease,run through `agent_session.py run --agent codex --`:

```powershell
python tools/morel_modular/prepare.py
python tools/morel_modular/render.py
python tools/morel_modular/godot_check.py
python tools/morel_modular/validate.py
python tools/morel_modular/reproduce.py
python tools/morel_modular/gallery.py
```

`intake.py` pins b4ef710/e993d2c andcopies only required source bytes into ignored.inputs staging;it records the current app remote,so do not refresh snapshots casually while reproducing frozen evidence. Use the recorded app revision in the isolated project. Central technical publication includes exact source snapshots/recipes/masks;the canonical executable pipeline is this pinned game-art branch,not an unverified standalone script layout in the art repository.

Only Codex's local writer lease is used/released;Claude retains app/device ownership. At handoff the art branch andcentral technical branch are pushed andclean;confirm held=false before writing this checkout. No merge into main orthe app branch is authorized.
