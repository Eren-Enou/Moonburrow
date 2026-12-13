# Claude handoff — approved source preparation and cohesion audit

Art worktree only: `Moonburrow-Art`, branch **`art/cohesion-preparation`**, based on `cf9b89f`. Source-preservation commit `dcc8715`; technical checkpoint `e2b25de`; later commits contain the blush correction and final documentation. Use the latest pushed tip and this manifest, not an entire history merge. Application snapshot reviewed: `369a4d4`; Keeper source: `47359be`. Recheck current application changes before integration. No app, phone, save or signing work was performed.

## Start here

[Report](REPORT.md), [offline gallery](index.html), [candidate selection](integration-manifest.json), [all prepared records](prepared-assets.json), [eight familiar inventories](familiar-production-inventory.json), [validation](validation.json), [imports](godot-import-check.json), [rebuild proof](rebuild-check.json), [clean selection proof](delivery-selection-check.json).

Approved source identity is distinct from prepared-derivative review, runtime contract acceptance, application integration and final release approval. Do not activate an excluded file because its original was approved. No new generated artwork was needed. Original WebPs and supplied classifications remain under `art-source/cohesion-2026-12-13/inbox`; its reference/archive/master files are **not runtime assets**. Sources may be available conversation exports rather than original generator-resolution files; prompts not supplied are not invented.

## Clean local materialization

Under the correct artwork writer lease:

```powershell
python tools/agent_session.py run --agent codex -- python tools/art_cohesion/stage_delivery.py
```

This produces ignored local artifacts:

- `.tools/art-cohesion/moonburrow-approved-source-candidates-v1.zip`: exactly60 selected PNGs,60 import files,manifest and README. About14.9MB. No source/archive/contact-sheet/debug/history images. The file hash is in delivery-selection-check.json; the committed tool and selection reproduce it.
- `.tools/art-cohesion/claude-runtime-candidates/`: the same inspectable folder.
- `.tools/art-cohesion/atelier-available/`: separate286-resource partial Atelier consolidation, with a clearly labelled `catalog.fragment.json` and manifest. **Not a complete replacement catalogue.** Never activate it alone or remove the six existing saved IDs.

The original41 prepared primary derivatives,18 projected fabric colour variants and six independent shadows stay in `assets/art-prepared/hex-velvet-v1`. Five are excluded from the intended runtime selection: the two blocked Hex derivatives and the three local unprojected mask technical sources. Numerical fabric masks/value references/recipes remain under art-source for reproducibility. They are not needed to ship the18 prebaked variants. These paths are candidate destinations, not an instruction to copy all art-source files into the app.

## Hex mapping and proposed data contract

Keep tale `hex_spell`, experiment `singing_stone`, specimen/method/phenomenon IDs and saved records unchanged. Current source-to-role mapping:

| Approved identifier | Intended role | Candidate frame |
|---|---|---:|
| HEX-01 / HEX-02-V2 | Everyday / excited pose beside dialogue or Home |512×640 |
| HEX-03 | Quiet study pose; **blocked by flagged paw pads** |512×640 |
| HEX-05 | Authoritative clean bench |1280×960 |
| HEX-06 | Stone **and its cushion together** |320×240 |
| HEX-07 / HEX-08 / HEX-09 / HEX-10 | `flame` / `moonwater` / `crystal` / `moss` |288×336 |
| HEX-11A–C | Rain of Little Lanterns components |320×384 |
| HEX-12A–C | Wandering Sparks components |320×384 |
| HEX-13A–C | Hearthbloom stages; common stem(160,372) |320×384 |
| HEX-14A–C | Moon's Echo ribbons |1024×384 |
| HEX-14D | Independent tabletop reflection; recommended alpha0.24, below objects |1024×384 |
| HEX-15A–C / HEX-15D | Floating Garden islands / optional separate drop |320×384 |
| HEX-16A–C | Singing Meadow contributions |320×384 |
| HEX-17-V2 | Single-page memory study; **blocked by current text-safe layout** |1280×1600 |

Source IDs stay authoritative even if final app filenames are mapped to `stone.png`, etc. Map paths in content, not save IDs. No separate stone_close painting is generated here; a crop/derivative can use the same approved stone after review, as allowed by the existing spec. Masters HEX-00/HEX-04, concept scenes, placement references and superseded candidates are not included.

Approved source art differs from the older5:4 placeholder specification. The preparation preserves the4:3 bench without stretching/cropping: proposed `bench.canvas=[1280,960]`, `stone_at=[675,650]`, `stone_size=[320,240]`, `places=[[405,582],[930,546]]`, `specimen_size=[288,336]`. The proposed coordinates are in hex-composites.json/integration-manifest.json, with ordinary local image placement. The approved stone already includes its cushion, so do not add a second cloth. The moonwater source is corked; proposed emission point is local(144,30), above the cork. An open-neck requirement is a source-contract question, not permission to erase approved paint silently.

The current bench renderer reads its canvas and object coordinates from content, but some effect positions remain fixed. Review them with the new framing before accepting the data proposal. Painted phenomenon textures need deliberate renderer wiring if selected in place of current procedural effects; this package does not claim that wiring exists. Preserve existing method semantics: presentation changes, no better outcome/reward. Keep attached island droplets. Reflection must draw below specimens/stone. Do not replace old-edition cauldron art: existing memories need it.

The36 static compositions verify six pairs, three presentation recipes and reversed sides. They are not actual app animation/time-step tests. After the contract is agreed, run the existing `tale_preview.py frames --art ...`/native preview tools against the real renderer and all18 method outcomes; fix any hard-coded positions explicitly rather than calling these CPU stills phone acceptance. The supplied master and clean bench are not exactly identical paintings with removable pixels; **no pixel-exact reconstruction of that separate master is claimed**. An approved flattened composite at the agreed geometry remains a review gate if required by the older checklist.

## Velvet mapping and modular placement

| Approved identifier | Intended role | Candidate frame |
|---|---|---:|
| VELVET-01/02/03 | Everyday / creative enthusiasm / admiring own prop |512×640 |
| VELVET-04-V2 | Extracted invitation, including approved flowing marks |1280×960 |
| VELVET-05 | One clean worktable, peripheral props baked |1280×720 |
| VELVET-06A/B/C | Moth / Rose / Crescent local source mask |640×320 |
| VELVET-07A/B/C | Pearl / Amethyst / Silk rose ornament |160×160 |

The18 intended colour PNGs in `velvet-colors` already have the documented table-plane projection baked in. Do **not** apply it twice. Place selected640×320 mask at(320,240) over1280×720 table; selected160×160 ornament at(560,376). Central bridge anchor(640,456). Full-frame shadows are at origin(0,0): table0 → matching mask contact10 → coloured mask20 → optional ornament contact29 → ornament30. `none` draws neither ornament nor its shadow. Six colours: mulberry,dusty_rose,midnight_blue,sage,ivory,charcoal. These are art review choices, not newly approved player-save IDs.

Independent fabric masks/value references and exact projection are recorded in per-silhouette recolor JSON under art-source. Gold and pale embroidery are protected. All72 outcomes—including weak dusty-rose/silk-rose contrast—are retained. A future dynamic dye shader is optional; prebaked choices require no new shader. No wearable custom mask, new ribbon system or separate environment is part of the contract. The existing application Velvet story is provisional and Keeper-focused; agree the maskmaking narrative/interaction before implementing a new scene. VELVET-03's held mask is Velvet's own prop, not the player-created selection.

## Import agreement and character placement

PNG derivatives interpret supplied colour as sRGB, RGBA8 straight alpha. Imports: lossless, full size, no premultiplication/3D conversion. Hex mipmaps on; Velvet off pending scene-specific agreement. **Alpha-border fix=false**: the first true-setting import altered actual weak painted RGB. See IMPORT_CORRECTION.md and exact readback evidence. Carry the matching metadata and check actual phone filtering; do not silently revert the flag to the older Hex spec.

Pose frames512×640 use a common proposed ground(256,610); seated figures have lower stature. Current Home uses118×118 keep-aspect boxes and centre-position data, not an existing foot-anchor API. Confirm optical scale/ground compensation there and at profile/dialogue sizes before switching characters. Do not place the seated pose on Button's cushion or bake a character into a table without separate occlusion/grounding validation.

## Atelier correction and remaining blockers

The current painted trial has all ten personalized styles,48 numeric dye masks,20 palettes,four heads,seven retirements and B3j makeup. Retain current whole-hairstyle semantics, proportions/Larger default, deterministic orders, existing `fit` values for Gathered coils and Curtain locks, and five derived brow variants. Do not recreate already integrated parts. Keep Crescent keepsake locked behind its existing entitlement.

The available fragment excludes six old-art pieces while preserving their names in `missing_existing_ids`: `celestial_drape`, `mosswild_collar`, `back_prism`, `back_moss`, `ears_elf`, `mouth_fangs`. The developer is generating those paintings; no duplicate generation here. Complete them under exact existing IDs. The fragment cannot pass full replacement/default/look checks until assembled into a whole catalogue; it is a resource consolidation, not a release.

One separate correction is ready to review: `assets/art-prepared/atelier-corrections-v1/blush_soft_b3h.png`. Change only the `blush_soft_b3h` style's art path after review; keep order63, tint and amount semantics. Rectangle(398,617,430,667) removes the confirmed third419-pixel patch/tail. Both cheek patches and all outside pixels are exact. Eight actual CPU compositor comparisons cover four skins at off/full; no zero-amount difference and all full-strength changes confined to that patch. Original source remains unchanged. Its512-cap lossless import is included beside it. The partial fragment already references the correction; the live/playtest catalogues do not.

Actual current acceptance: C1–C6,C8,C9 pass; C7 not run without save copies; C10 fails intentionally excluded production trial exports; C11 fails exactly six stand-ins. Worst Keeper32.0MiB by imported-texture accounting. Do not promote this to READY. Narrow jaw/backdrop-strip refinement remains a visual follow-up; no claim that every historical contact issue was corrected.

## Reproduce and validate safely

Python3.12; ignored `.tools/button-python` supplies Pillow13,numpy2.5,OpenCV-headless5.1 and scipy1.18. Godot4.5.2 standard console is located from the shared Git directory, not the Android SDK. All test projects and app snapshots live under ignored `.tools/art-cohesion`. No device lease is needed or requested.

```powershell
python tools/agent_session.py status
python tools/agent_session.py hold --agent codex
# separate terminal, same artwork worktree:
python tools/agent_session.py run --agent codex -- python tools/art_cohesion/verify_rebuild.py
python tools/agent_session.py run --agent codex -- python tools/art_cohesion/validate.py
python tools/agent_session.py run --agent codex -- python tools/art_cohesion/check_blush.py
python tools/agent_session.py run --agent codex -- python tools/art_cohesion/stage_delivery.py
python tools/agent_session.py run --agent codex -- python tools/art_cohesion/delivery_check.py
python tools/agent_session.py run --agent codex -- python tools/agent_session.py release --agent codex
python tools/agent_session.py status
```

`initialize.py` verifies/copies the inbox and freezes a Git snapshot; it refuses a new remote revision over an existing audit instead of silently mixing evidence. Stage/current-commit details are in snapshots.json. Recreate scratch from those exact Git objects if the remote advances. Preparation scripts/masks/receipts reproduce117 PNGs byte-for-byte without generation. Do not rebaseline prior hash manifests to accept an accidental source change. Before the next agent edits, verify the local art lease is released; Claude's independent device ownership must remain untouched.

## Next gates

Review derivative art and explicit source-contract exceptions; resolve Hex pads/page/edge warning and any Velvet contrast refinement. Then integrate selected files on Claude's branch, respecting legacy memories and existing IDs. Run actual application tests, scene/time-step previews, save/update/memory regressions, GPU/phone layouts and human artistic/play assessment. Protect actual phone progress and obtain any device-build approval required by the current app workflow. No new gameplay implementation, main merge, whole-history merge or release approval is implied by this handoff.
