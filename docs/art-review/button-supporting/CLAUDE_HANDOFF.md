# Claude handoff — Button supporting art

Resume artwork from `origin/art/button-table-technical` in Moonburrow-Art, not main or the old Keeper branch. Application development remains on Claude's separately owned checkout/branch. Preserve table baseline `86d16438805581b8afcb115ad69a1e86aa2dcb68` and its312 protected files. No experimental-art merge or live integration was performed. Review [REPORT.md](REPORT.md), [offline gallery](index.html), [inventory](asset-manifest.json), [validation](validation.json) and [Godot evidence](godot-import-check.json).

## Stable mapping and rendering contract

All paths below are relative to `assets/tales/button_table_supporting/`. Existing recipe IDs remain unchanged; new asset names are not save IDs.

| Confirmed recipe | PNG | Porcelain condition |
|---|---|---|
| `clover_biscuit` | `treat_clover_biscuit.png` | any |
| `ember_truffle` | `treat_ember_truffle.png` | any |
| `midnight_macaron` | `treat_midnight_macaron.png` | any |
| `dreamcap_tea` | `treat_dreamcap_tea.png` | `tea_wildflower` |
| `dreamcap_tea` | `treat_dreamcap_tea_mismatched.png` | `tea_mismatched` |
| `dreamcap_tea` | `treat_dreamcap_tea_celestial.png` | `tea_celestial` |

Use the **existing** table-kit choice→asset mapping to resolve the selected porcelain; these names identify technical artwork, not a new customization category. Unknown/missing legacy offering: do not invent a treat or silently choose a default. Developer-approved Dreamcap approach is one logical brew fitted to existing cups; never show all three fits together or add a dish.

Treat order25, after porcelain20 and before center30. Ordinary alpha source-over, full1280×800 frame, top-left(0,0); no additional scale/offset/pivot within the scene. Food dish center(670,480),112px wide, within the established reserved area. Dreamcap spans the existing two cup mouths and intentionally does not occupy the central food region. Use only the matching porcelain variant. Import lossless, RGBA8/sRGB straight alpha, no mipmaps, size_limit0, detect3d disabled, alpha-border fix=false, premult=false. Match existing table rendering filters, then test actual GPU edges. PNG hashes/dimensions/bytes are in asset-manifest.json.

Editable sources and recipes: `art-source/button_supporting/derived/food-recipes.json`, three food folders with pigment/contact-shadow, `dreamcap_tea/recipe.json` with material, masks, three pigments and empty shadows. Food and dish are painted together; do not promise detached servings. Table contact is independent. Do not re-extract or overwrite old table sources. The complete set adds six treat textures; load the selected layer when possible. Five selected table layers total20,480,000 raw RGBA8 bytes before engine overhead; this is arithmetic, not measured phone memory.

## Narrative and saved memory

Read-only contract inspection used app revision `563eb3907d8c36a20c7aef47e9caec613034d413`; recheck current implementation before integration. The early `treat` choice and actual `on_the_table` give are distinct. The confirmed successful offering is stored in `record().active[id].picks[current.id]` at tales.gd:278, therefore **`picks["on_the_table"]`** for this tale; `picks["treat"]` can differ if the player changes their mind. Completed records preserve picks.

The narrative selects/prepares in ActII, arranges in ActIII, and brings the treat in **ActIV / `moment`**. Resolve the successful offering automatically when the gathered treat is actually brought, then retain it in ending/saved-memory composition. Do not add another menu, consume another item, require another craft, infer a nonexistent old-record value, or show the initial menu selection as if already shared. Arrange view should remain narratively set-aside unless a separately agreed narrative change says otherwise. No state/schema/domain change has been implemented here.

## Optional narrative artwork

`button_recipe_page-concept-v1.png` and `button_cupboard-concept-v1.png`:1200×8003:2 opaque RGBA. Both remain optional concepts; no writing baked in. Existing choose-stage `picture` / conversation-beat picture use a220-high frame and KEEP_ASPECT_CENTERED in the inspected UI. Recipe-page placement could use the existing ActII choice picture; do not modify Craft UI or shrink real recipe text into the painting. Cupboard could be a suitable transition/conversation/journal illustration, but `arrange()` does not consume independent stage.picture, so simply adding it to the_table will not display it. Placement is not implemented or approved as a new feature. Two slot studies show aspect fit only, not actual UI screenshots.

## Reproduction and evidence

Python3.12 with Pillow13.0.0/numpy2.5.5/opencv-python-headless5.1.0.95/scipy1.18.1 in ignored `.tools/button-python`; exact dependency versions follow the Phase I tools environment. Godot4.5.2 standard console lives in the shared repository parent's `.tools/godot`. No SDK/device is necessary for these checks. Run under the correct writer lease; **do not request Claude's device lease**:

```powershell
python tools/agent_session.py status
python tools/agent_session.py hold --agent codex
# Separate terminal in the same artwork worktree:
python tools/agent_session.py run --agent codex -- python tools/button_supporting/verify_rebuild.py
python tools/agent_session.py run --agent codex -- python tools/button_supporting/render_review.py
python tools/agent_session.py run --agent codex -- python tools/button_supporting/review_tea.py
python tools/agent_session.py run --agent codex -- python tools/button_supporting/validate.py
python tools/agent_session.py run --agent codex -- python tools/button_supporting/check_godot.py
python tools/agent_session.py run --agent codex -- python tools/button_supporting/make_gallery.py
python tools/agent_session.py run --agent codex -- python tools/agent_session.py release --agent codex
python tools/agent_session.py status
```

Do not run freeze_phase_i.py to accept changed old files; its committed protected hash list is the preservation authority. Native generated PNGs and prompts are retained; generation is nondeterministic and not needed to rebuild these exact candidate files.43 files reproduce byte-for-byte,687 checks pass,18 imported textures read back exactly and108 CPU composites agree within4/255. Final delivery link checks are recorded separately. Nominal previews do not equal physical acceptance.

## Remaining gates

Developer review of final food/fill pixels and optional concepts; then authorized application integration on Claude's branch, regression tests and actual phone/GPU/size/memory/memory-scene verification. At363px dish width is about32px; keep real recipe identification in UI. Dreamcap's repeated leaf is deliberately subtle. No final release approval, merge, device work, personal data or signing material is part of this package. Production saves and authored IDs remain untouched.
