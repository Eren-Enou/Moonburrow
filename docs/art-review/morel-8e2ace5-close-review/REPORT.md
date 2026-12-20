# Morel render close review — MSG-0008

Reviewed after generating and opening the [18 contact crops](contacts-review-index.png), [six tight edge crops](edges-review-index.png), [18 mature overlap crops](overlap-review-index.png), and [nine Playtest 54 captures](playtest54-contact-sheet.jpg). Individual enlarged PNGs are in `crops/`; [evidence.json](evidence.json) and [retake-manifest.json](retake-manifest.json) give source files, hashes or tile coordinates, and crop bounds. The original nine 640×400 garden sheets and 17 story pages are in `Moonburrow-Studio/handoffs/claude/morel-8e2ace5`. No game, art source, or Studio code changed.

## Contact and shadow: 18 places (4×)

| Foundation | Dormant | Emerge | Develop | Wildsong (leaf) | Crystalroot (bark) | Moonbloom (open) |
|---|---|---|---|---|---|---|
| Moss | [touches soil; small dark base](crops/moss-dormant-contact-4x.png) | [stem/root touches; dark base](crops/moss-emerge-contact-4x.png) | [stem and tuft touch; shadow merges with dark bed](crops/moss-develop-contact-4x.png) | [cluster roots and moss bed join; separate shadow is hard to isolate](crops/moss-wildsong-contact-4x.png) | [roots/crystal touch; dark contact underneath](crops/moss-crystalroot-contact-4x.png) | [stem/tuft touch; shadow blends into soil](crops/moss-moonbloom-contact-4x.png) |
| Soil | [touches; small dark base](crops/soil-dormant-contact-4x.png) | [stem touches; shaded base](crops/soil-emerge-contact-4x.png) | [stem/tuft touch; shaded base](crops/soil-develop-contact-4x.png) | [cluster roots join bed; shaded base](crops/soil-wildsong-contact-4x.png) | [roots/crystal join bed; dark base](crops/soil-crystalroot-contact-4x.png) | [stem/tuft join bed; dark base](crops/soil-moonbloom-contact-4x.png) |
| Lichen | [touches; dark base partly obscured by lichen](crops/lichen-dormant-contact-4x.png) | [stem touches; dark base partly obscured](crops/lichen-emerge-contact-4x.png) | [stem/tuft touch; darkening partly obscured](crops/lichen-develop-contact-4x.png) | [cluster joins bed; darkening merges into lichen](crops/lichen-wildsong-contact-4x.png) | [roots/crystal sit in lichen; darkening merges](crops/lichen-crystalroot-contact-4x.png) | [stem/tuft touch; distinct shadow **on lichen** cannot be confirmed](crops/lichen-moonbloom-contact-4x.png) |

All 18 contacts read as grounded at phone scale. This is an assessment of composite pixels, not proof of separate alpha or shadow-layer coverage. I retract the earlier general claim of a visible lichen shadow; particularly Moonbloom’s lichen shadow is indistinct at 4×. The plant’s tuft and stem overlap still communicate contact.

## Material edges: six places (6×)

| Crop | Observed edge |
|---|---|
| [Leaf](crops/edge-leaf-6x.png) | Textured pale rim and veins taper into the backdrop; no rectangular cut or bright halo. |
| [Bark](crops/edge-bark-6x.png) | Bark/moss silhouette is irregular and painted; no flat box edge. This crop is from **bark-moss.png**, correcting the previous misidentified leaf crop. |
| [Stones](crops/edge-stones-6x.png) | Stone contours stay soft against soil; no isolated stray pixel seen. |
| [Flowers](crops/edge-flowers-6x.png) | Leaves and petals remain distinct at enlarged rendered pixels; no bright extraction fringe. |
| [Amethyst](crops/edge-amethyst-6x.png) | Facets meet dark earth without a hard rectangular boundary. |
| [Lichen](crops/edge-lichen-6x.png) | Lacy edge is uneven by design; no box seam or detached pixel seen. |

These are rendered composites. Source PNG transparency and all subpixel filtering cases need the package’s separate import/alpha evidence.

## Mature shelter and companion overlaps: 18 places (4×)

The valid outcome mapping is leaf → Wildsong, bark → Crystalroot, open moonlight → Moonbloom. The [overlap index](overlap-review-index.png) shows **leaf/Wildsong** and **bark/Crystalroot** on moss, soil and lichen with stones, flowers and amethyst in each row. The corrected crops use column 3 and rows 0–2 of each six source sheets; the previous black crops used nonexistent row 3 and were removed. Wildsong’s lower caps/flowers occupy the tray center and stay clear of the broad leaf at the left. Crystalroot’s main stem and crystal cluster sit to the right of the curved bark and remain clear of the three selectable companion accents. No incorrect occlusion or component collision appears in these 18 rendered areas. Moonbloom has no shelter overlay by design; its open-sky mature contact/companion spacing is shown by the [lichen](crops/lichen-moonbloom-contact-4x.png), [moss](crops/moss-moonbloom-contact-4x.png) and [soil](crops/soil-moonbloom-contact-4x.png) crops and the nine original sheets. No P0/P1 intersection defect found.

## Playtest 54

The real Moto G [contact sheet](playtest54-contact-sheet.jpg) contains e1, f1, g1, m1, n3, o1, r1, v5 and w1. **Seven are Morel**: e1 redesign, f1 approved bare Soft moss, g1 Wildsong preview, m1 grown Wildsong, n3 naming, o1 unnamed route, r1 remembered garden. Compared with the corresponding supplied 720×1600 pages, garden framing, Morel scale and legibility are consistent. The phone image is smaller than the page fixture but the mature garden remains readable. f1 shows why bare Soft moss and Woodland soil are visually close; the approved handoff explicitly requires an empty moss overlay. v5 and w1 are Velvet worktable captures and are **not counted as Morel comparisons**. No new touch or Android performance claim is made from the screenshots.

## Per-file disposition

The nine garden sheets (`bark-moss`, `bark-soil`, `bark-lichen`, `leaf-moss`, `leaf-soil`, `leaf-lichen`, `open-moss`, `open-soil`, `open-lichen`) each contain 12 states; 108 distinct render hashes are recorded by Claude’s `gardens/report.json`. File-specific contact and overlap evidence is linked in the tables above. No sheet shows a demonstrated registration, hard-cut or occlusion failure. The 17 `pages/morel_garden_01.png` through `morel_garden_17_memory.png` were checked against the stage sequence: curled drop, habitat construction, dew, growth, revelation, naming and remembered garden remain visually coherent, with no fixed Keeper appearance. `open-lichen` has a P2 **technical-art polish observation** for indistinct lichen shadow; `open-moss` and `leaf-moss` have a P2 **creative distinction question** because Soft moss intentionally uses the bare tray. All other sheet/page findings are **none** at this evidence level. Claude owns any runtime layout changes; Astra/Eren own a changed moss artistic treatment. No technical derivative or new painting is recommended from this review.
