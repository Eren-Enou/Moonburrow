# Prepared art in the game (December 15 and 17, 2026)

Under the Application Integration milestone, Claude took the prepared art for Button's table, Velvet's maskmaking and Hex's workbench into `feat/keepers-atelier`. It copied 70 named files and merged nothing.

**December 17:** from Codex's Phase II (`art/technical-preparation-phase-ii@92383f4`, also published to the central repository's `technical/codex-phase-ii` branch), the developer chose six more: Hex's three candidates (the paw-fur quiet study, the text-safe notebook page, the softened slender ribbon) and Button's three poses. Velvet's Phase II rebuild was not chosen; its measured bridge was used to raise the ornaments. 75 files in all. Later that day, after Playtest 50 showed each tale opening on the old companion portrait, **the developer chose the newer paintings everywhere**: the catalogue's picture for Button, Hex and Velvet is now their everyday pose (Home, Wander, the journal, the Grimoire, profiles, tale openings and endings). So every pose is imported at most 512 pixels tall, the familiar budget the older portraits kept (`imports` in selection.json; tests/asset_audit.gd). The older `*-painted-v1.png` portraits are kept, unused. Then the developer chose the same for **all eight**: Wisp, Selene, Cinder and Nyx now use their prepared Phase II masters, and Morel uses MOREL-01, the prepared painting nearest its master (Phase II did not prepare Morel's master). 80 files in all.

- **[selection.json](selection.json)** lists every file taken in. For each it gives the asset ID, its path on the art commit it came from (`art/cohesion-preparation@b55636e`, or Phase II's `92383f4` for that group) and where it goes in the game. It also lists what was left out, and why, the game's import rules (`imports`), and the three files moved within their frames (`derived`).
- **[provenance.json](provenance.json)** gives, for each file:
  - the runtime path and its sha256;
  - the technical derivative (branch, commit and path);
  - the approved source in the central art repository (`Eren-Enou/moonburrow-art@b4ef710`), found by its sha256 in `ART_INVENTORY.csv`;
  - the manifest it was checked against;
  - the import settings: Codex's (lossless, straight alpha, no border processing), with the game's mipmap rule (none, except Hex's bench pieces);
  - for the three ornament shadows, the prepared file's sha and the shift that raised them.
- **`tools/integrate_prepared_art.py`** copies the files from git objects. It never reads the art worktree. It refuses a file whose sha differs from the art branch's manifest, and one it cannot trace to the central inventory. It then applies `imports` and `derived` (moving a picture with `tools/authoring/shift_picture.gd`, which keeps every pixel). An import file whose settings are unchanged is left as Godot completed it. `--check` only verifies. Re-run it whenever Codex moves the art branch.
- **Status of every file: integrated for development, provisional.** None of this is release approval or production-final. `docs/art_approvals.json` records the developer's own answers, so nothing is added there until the developer answers.

## Taken in

| Group | Files | Where | Notes |
|---|---|---|---|
| Button's table | 10: the table, 3 cloths, 3 porcelain sets, 3 centrepieces (BUTTON source set, `reference/Button/` "Previous Approved Support") | `assets/tales/button_table/` | 1280×800, full frame, each with its contact shadow painted in. All 27 tables draw painted (tests/painted_scenes_test.gd). Tables set before the painting, which hold the retired lace or linen cloth, are drawn whole in the older sketches (`legacy_base`/`legacy_layers`), so no table ever mixes the two styles |
| Velvet | the worktable (VELVET-05), the invitation (04-V2), 18 masks (06A/B/C × 6 fabrics), 3 mask shadows, 3 ornaments (07A/B/C) and their shadows, 3 poses (01/02/03) | `assets/tales/velvet_mask/`, `assets/familiars/poses/velvet_*.png` | The 1280×720 worktable. Masks are 640×320 at (320, 240), ornaments 160×160 at (560, 312) (raised 64 px on December 17, onto the bridge Codex measured in Phase II; their shadows moved with them). All 72 combinations draw. Gold embroidery is painted into each colour |
| Hex | the bench (HEX-05), the stone (06), 4 specimens (07–10), 3 lanterns, 3 sparks, 3 bloom stages, 3 echo ribbons and the reflection, 3 islands and the drop, 3 meadow flowers (11–16), 2 poses (01, 02-V2) | `assets/tales/hex_workbench/`, `assets/familiars/poses/hex_*.png` | Bench 1280×960 (4:3, not stretched). Stone at (675, 650), 320×240. Specimens at (405, 582) and (930, 546), 288×336, as Codex proposed. The phenomena move these paintings (`painted` in the bench) |
| Hex, Phase II (Dec 17) | HEX-03 with fur painted over the hind pads, HEX-17-V2 reflowed to keep its decoration out of the writing, HEX-14A with a 28-pixel edge falloff | `assets/familiars/poses/hex_studying.png`, `assets/tales/hex_workbench/notebook_page.png`, `…/echo_slender.png` (replacing the cohesion version) | The quiet study is Hex's pose for "Investigate the unusual stone with Hex". The notebook page is 1280×1600, the shape the notebook lays out; its clear parchment (165, 104, 1008, 1346) is exactly the notebook's writing area. The notebook now shrinks its picture, and then its writing, to keep inside it (tests/painted_scenes_test.gd: a 40-letter name and a Cyrillic one, at 300–500 px). The placeholder page was removed |
| Button, Phase II (Dec 17) | BUTTON-01 (standing), BUTTON-02-V2 (welcoming), BUTTON-03 (seated, with tea) | `assets/familiars/poses/button_everyday.png`, `button_welcoming.png`, `button_tea.png` | 512×640. Welcoming at the invitation; standing for the treat and the table; in "Sit down with Button" standing until "Oh. Yes. Sitting down.", then seated to the end (a beat's own `pose`, TALE_AUTHORING.md). The narrative is unchanged |

## Left out, on purpose

| What | Why | Fallback in the game |
|---|---|---|
| HEX-03 and HEX-17-V2 as first prepared | Blocked (pads showing; no room for the writing). Superseded on December 17 by the Phase II corrections above | — |
| Velvet's Phase II rebuild (tintable fabric, 1280×800 frame with 40 px bands, new ornament frames, invitation on the table) | Not chosen by the developer (December 17); its ivory still reads mint, with pink at the bridge | The earlier prepared masks stay. Only the measured bridge point was used |
| Wisp, Selene, Cinder, Nyx and Morel (Phase II) | Each one's catalogue picture is used; the scene and pose art waits for their tales | docs/tales/FAMILIAR_FEASIBILITY.md and MOREL_ARCHITECTURE.md |
| VELVET-06 unprojected sources | Technical sources only | The projected colour variants are used |
| Button's treats | Codex-generated candidates; not in the central approved set | Nothing. The tale has no treat choice; none was added |
| `blush_soft_b3h` | An Atelier correction: it goes in with the painted catalogue, under its existing ID | Atelier unchanged |
| The six Atelier paintings (`celestial_drape`, `mosswild_collar`, `back_prism`, `back_moss`, `ears_elf`, `mouth_fangs`) | **Not painted anywhere yet.** On `art/keeper-pilot-v3@47359be`, `art/cohesion-preparation@b55636e` and the central repository they exist only as the pilot-v1 SVGs. Codex's acceptance stays NOT READY (C11) | The live catalogue is unchanged and nothing is removed. The painted catalogue is not switched on |

## For Codex: findings from the game

1. **Velvet ivory (all three masks).** At phone size, ivory reads grey-green rather than ivory. Each mask also keeps a pink patch at the bridge, carried over from the mulberry source. The moth has pink near its eyes too. Please recheck the ivory projection. **Still so in Phase II** (`velvet72/moth__ivory__none.jpg`: mint, with pink at the bridge), although the scene's ivory value is a warm (0.96, 0.93, …). **Seen on the Moto G (Playtest 50):** ivory beside sage reads as a paler sage ([phone-50.jpg](phone-50.jpg), last panel).
2. **Velvet dusty rose with the silk rose**, the weakest pair the milestone named. The fabric reads mauve and the rose stays visible on it. Acceptable, but worth a look.
3. **HEX-14 echo ribbons:** a faint rectangular edge shows when the ribbon is large, the known source-edge warning. In motion it is softened by the alpha fade, but not gone. **December 17:** the slender ribbon is now the Phase II falloff; the broad and secondary ribbons are unchanged. Whether the edge is gone needs the phone.
4. **Button's cloths:** the layer-kit check flags rose velvet and midnight blue as close in colour to the table. At Moto G size both read clearly. Recorded, not a fault.
5. **Hex's poses (HEX-01, HEX-02-V2) were prepared with mipmaps on.** The game imports every picture without mipmaps, except the bench pieces that are drawn at many sizes. The poses are 512×640 and drawn by the same portrait code as Velvet's, which were prepared without them, so on December 17 they were imported like Velvet's (`mipmaps/generate=false`, recorded in provenance.json). The picture files are unchanged. The release preflight found the difference before Playtest 49.
6. **The Phase II notebook check Codex asked for**, done in the game: with its 222 px picture and unscaled writing, the notebook did overflow the clear parchment at phone widths (the longest name, at every width up to 500 px). The notebook now fits itself; see the table above. The ornament bridge (640, 432 in the Phase II frame) was confirmed on the current masks: the old ornaments hung 64 px below it.
7. **Still waiting:** the six Atelier paintings, a decision on Button's treats, and a look at the ivory projection.

## How the phenomena move (Hex)

The paintings are moved by code, cheaply. The drawn shapes are the fallback whenever a shape's paintings are missing. Reduced motion shows one still moment.

- Lanterns rise and sway.
- Sparks wander and twinkle.
- A Hearthbloom grows from bud to opening to open.
- The echo ribbons drift, with a faint reflection on the bench.
- Islands float and drip.
- Meadow flowers rise, sway and ring.

Review frames were rendered with the real renderer: `.tools/scratch/run_hex_big.py`, two moments × three methods per phenomenon. After that review the blooms, meadow and islands were enlarged. **Static frames are not evidence that it feels alive.** That needs the phone, and a person.
