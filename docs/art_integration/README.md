# Prepared art in the game (December 15, 2026)

Under the Application Integration milestone, Claude took the prepared art for Button's table, Velvet's maskmaking and Hex's workbench into `feat/keepers-atelier`. It copied 70 named files and merged nothing.

- **[selection.json](selection.json)** lists every file taken in. For each it gives the asset ID, its path on `art/cohesion-preparation@b55636e` and where it goes in the game. It also lists what was left out, and why.
- **[provenance.json](provenance.json)** gives, for each file:
  - the runtime path and its sha256;
  - the technical derivative (branch, commit and path);
  - the approved source in the central art repository (`Eren-Enou/moonburrow-art@b4ef710`), found by its sha256 in `ART_INVENTORY.csv`;
  - the manifest it was checked against;
  - the import settings, which are Codex's: lossless, straight alpha, no border processing.
- **`tools/integrate_prepared_art.py`** copies the files from git objects. It never reads the art worktree. It refuses a file whose sha differs from the art branch's manifest, and one it cannot trace to the central inventory. `--check` only verifies. Re-run it whenever Codex moves the art branch.
- **Status of every file: integrated for development, provisional.** None of this is release approval or production-final. `docs/art_approvals.json` records the developer's own answers, so nothing is added there until the developer answers.

## Taken in

| Group | Files | Where | Notes |
|---|---|---|---|
| Button's table | 10: the table, 3 cloths, 3 porcelain sets, 3 centrepieces (BUTTON source set, `reference/Button/` "Previous Approved Support") | `assets/tales/button_table/` | 1280×800, full frame, each with its contact shadow painted in. All 27 tables draw painted (tests/painted_scenes_test.gd). Tables set before the painting, which hold the retired lace or linen cloth, are drawn whole in the older sketches (`legacy_base`/`legacy_layers`), so no table ever mixes the two styles |
| Velvet | the worktable (VELVET-05), the invitation (04-V2), 18 masks (06A/B/C × 6 fabrics), 3 mask shadows, 3 ornaments (07A/B/C) and their shadows, 3 poses (01/02/03) | `assets/tales/velvet_mask/`, `assets/familiars/poses/velvet_*.png` | The 1280×720 worktable. Masks are 640×320 at (320, 240), ornaments 160×160 at (560, 376). All 72 combinations draw. Gold embroidery is painted into each colour |
| Hex | the bench (HEX-05), the stone (06), 4 specimens (07–10), 3 lanterns, 3 sparks, 3 bloom stages, 3 echo ribbons and the reflection, 3 islands and the drop, 3 meadow flowers (11–16), 2 poses (01, 02-V2) | `assets/tales/hex_workbench/`, `assets/familiars/poses/hex_*.png` | Bench 1280×960 (4:3, not stretched). Stone at (675, 650), 320×240. Specimens at (405, 582) and (930, 546), 288×336, as Codex proposed. The phenomena move these paintings (`painted` in the bench) |

## Left out, on purpose

| What | Why | Fallback in the game |
|---|---|---|
| HEX-03 (Hex, hands at work) | Blocked: exposed hind-paw pads, an art correction | The tale uses the everyday pose there |
| HEX-17-V2 (notebook page) | Blocked: the page does not yet leave room for the notebook's writing | The placeholder page stays (`assets/tales/placeholder/hex_workbench/notebook_page.svg`) |
| VELVET-06 unprojected sources | Technical sources only | The projected colour variants are used |
| Button's treats | Codex-generated candidates; not in the central approved set | Nothing. The tale has no treat choice; none was added |
| BUTTON-01..03 poses | Not technically prepared yet | Button's portrait |
| `blush_soft_b3h` | An Atelier correction: it goes in with the painted catalogue, under its existing ID | Atelier unchanged |
| The six Atelier paintings (`celestial_drape`, `mosswild_collar`, `back_prism`, `back_moss`, `ears_elf`, `mouth_fangs`) | **Not painted anywhere yet.** On `art/keeper-pilot-v3@47359be`, `art/cohesion-preparation@b55636e` and the central repository they exist only as the pilot-v1 SVGs. Codex's acceptance stays NOT READY (C11) | The live catalogue is unchanged and nothing is removed. The painted catalogue is not switched on |

## For Codex: findings from the game

1. **Velvet ivory (all three masks).** At phone size, ivory reads grey-green rather than ivory. Each mask also keeps a pink patch at the bridge, carried over from the mulberry source. The moth has pink near its eyes too. Please recheck the ivory projection.
2. **Velvet dusty rose with the silk rose**, the weakest pair the milestone named. The fabric reads mauve and the rose stays visible on it. Acceptable, but worth a look.
3. **HEX-14 echo ribbons:** a faint rectangular edge shows when the ribbon is large, the known source-edge warning. In motion it is softened by the alpha fade, but not gone.
4. **Button's cloths:** the layer-kit check flags rose velvet and midnight blue as close in colour to the table. At Moto G size both read clearly. Recorded, not a fault.
5. **Hex's poses (HEX-01, HEX-02-V2) were prepared with mipmaps on.** The game imports every picture without mipmaps, except the bench pieces that are drawn at many sizes. The poses are 512×640 and drawn by the same portrait code as Velvet's, which were prepared without them, so on December 17 they were imported like Velvet's (`mipmaps/generate=false`, recorded in provenance.json). The picture files are unchanged. The release preflight found the difference before Playtest 49.
6. **Still waiting:** HEX-03 correction, HEX-17 page layout, the six Atelier paintings, the BUTTON poses (if wanted), and a decision on Button's treats.

## How the phenomena move (Hex)

The paintings are moved by code, cheaply. The drawn shapes are the fallback whenever a shape's paintings are missing. Reduced motion shows one still moment.

- Lanterns rise and sway.
- Sparks wander and twinkle.
- A Hearthbloom grows from bud to opening to open.
- The echo ribbons drift, with a faint reflection on the bench.
- Islands float and drip.
- Meadow flowers rise, sway and ring.

Review frames were rendered with the real renderer: `.tools/scratch/run_hex_big.py`, two moments × three methods per phenomenon. After that review the blooms, meadow and islands were enlarged. **Static frames are not evidence that it feels alive.** That needs the phone, and a person.
