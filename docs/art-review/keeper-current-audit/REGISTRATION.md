# Keeper Atelier registration · MSG-0030

The **shipping pilot-v1** is shown in [Claude's fresh editor capture](shipping/keeper-editor.png). The **provisional painted candidate** is the separate [113-probe catalogue](../production-phase-iii/keeper/recipes.json). I opened the face, hair, complexion/makeup boards and the eight focused full portraits and enlarged crops below. This is exact probe coverage, not an exhaustive combinatorial check or Android acceptance.

| Probe IDs | Exact checked set |
| --- | --- |
| 00–03 | Four head shapes with the preferred Larger face |
| 04–08 | Five complexion samples with one hairstyle |
| 09–22 | All 14 listed hairstyles on the default Oval head |
| 23–31 / 32–39 | Nine eye and eight brow variants on the default head |
| 40–49 | Ten mouth variants, including `mouth_fangs` |
| 50–56 | Seven eye makeup/lash style probes; not every style × eye × complexion permutation |
| 57–60 | One front-hair fit, `ears_elf`, `celestial_drape`, `mosswild_collar` |
| 61–102 | All 14 listed hairstyles × each of Rounded, Heart and Tapered heads; with IDs 09–22 this covers 14 × 4 hairstyles/head compositions |
| 103–104 | The two flat backdrop holdouts |
| 105–112 | Eight accessory categories with one head/hair/complexion; not every accessory × hairstyle intersection |

The default nose `nose_round_polished_b3h` was present throughout; no other nose variants were individually probed. The elf ear and both head features were sampled once each. Full recipe records and exact asset IDs are in `../production-phase-iii/keeper/recipes.json`. These 113 CPU renders do **not** establish all possible mixed combinations, GPU blending, saved appearance migration, or phone behavior.

| Severity | Piece / combination | Opened crop | Smallest remedy / decision |
| --- | --- | --- | --- |
| P1 | `mouth_fangs` on Oval/Larger, 49 | [3× mouth](crops/49-detail-3x.png), [256px appearance](../production-phase-iii/keeper/portraits/49.png) | Purple/white flat fangs replace the painted mouth. Astra must paint the existing ID in the established lip material; Eren approves. Moving cannot solve the finish. |
| P1 | `ears_elf` with Wildflower Shag, 58 | [3× ears](crops/58-detail-3x.png), [appearance](../production-phase-iii/keeper/portraits/58.png) | Flat purple ear interiors differ from skin/hair. Astra source replacement; preserve the ear ID and occlusion. |
| P1 | `celestial_drape` and `mosswild_collar` with Wildflower Shag, 59–60 | [drape](crops/59-detail-3x.png), [collar](crops/60-detail-3x.png) | Neck registration is coherent; flat clothing material needs Astra paintings, not a translation. |
| P2 | `blush_soft_b3h` local third patch, painted candidate | [old alpha](../production-phase-iii/keeper/blush-before.png), [existing correction](../production-phase-iii/keeper/blush-corrected-existing.png) | Reuse the **already prepared** `assets/art-prepared/atelier-corrections-v1/blush_soft_b3h.png`; 1024×1280, SHA-256 `860d5e9d3c9d974d8b5bcfb5f0458d50421eb899611831e6e4e07b747e39e80f`, only documented local patch removed. Eren reviews the full painted candidate before switch. |
| P3 / watch | `round_glasses`, `evening_clip`, `little_horns`, `cat_ears` with Wildflower Shag, 105,109–111 | [glasses](crops/105-detail-3x.png), [clip](crops/109-detail-3x.png), [horns](crops/110-detail-3x.png), [ears](crops/111-detail-3x.png) | These sampled placements register acceptably. Do not shift them globally. Other hair/accessory combinations remain unproven. |

The full 256px appearances and 3× nearest-neighbor crops were opened before these findings. [Crop manifest](crop-manifest.json) records original/output hashes and exact crop coordinates. Hairlines in the 14×4 matrix are within their painted fits; some front pieces intentionally occlude one eye. No new move or mask derivative is justified beyond the existing blush correction. The six painted source briefs, including the other flat stand-ins, remain in [Astra briefs](../production-phase-iii/astra-briefs/). Claude owns any live fit change; preserve stable saved IDs.
