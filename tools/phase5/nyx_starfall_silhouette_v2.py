"""Astra-requested Ears/Lantern V2 silhouettes and direct V1 comparisons."""
from pathlib import Path
import hashlib
import json
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / ".tools/button-python"))
from PIL import Image, ImageDraw

from nyx_starfall_ears_lantern import OUT as V1, render, save

OUT = ROOT / "docs/art-review/phase-v-2026-12-21/nyx-starfall-silhouette-v2"
PREPARED = ROOT / "assets/art-prepared/nyx-starfall-silhouette-v2"
STAGES = ("unselected", "awakening-1", "awakening-2", "completed")

# The three established activation groups and node counts are preserved.
# These are shape studies, not changes to the Starfall source or illumination.
ROUTES = {
    "ears": {
        "nodes": [(455, 495), (480, 350), (500, 305), (550, 480),
                  (640, 475), (735, 315), (770, 335), (845, 510),
                  (515, 520), (620, 525), (740, 520)],
        "groups": [
            [(0, 1), (1, 2), (2, 3)],
            [(4, 5), (5, 6), (6, 7)],
            [(0, 8), (8, 9), (9, 10), (10, 7), (3, 4)],
        ],
        "assessment": "Left ear is taller and narrower; right ear leans farther outward. The lower connector is shallower, reducing the crown-like reading while retaining asymmetry.",
    },
    "lantern": {
        "nodes": [(465, 395), (525, 350), (610, 320), (695, 350), (755, 395),
                  (750, 545), (610, 555), (470, 545),
                  (550, 320), (555, 275), (610, 250), (665, 275),
                  (670, 320), (610, 450)],
        "groups": [
            [(0, 1), (1, 2), (2, 3), (3, 4)],
            [(4, 5), (5, 6), (6, 7), (7, 0), (2, 13), (13, 6)],
            [(8, 9), (9, 10), (10, 11), (11, 12)],
        ],
        "assessment": "Chamber spans 290 source px versus V1's 360 (19.4% narrower), and rises 160 px versus 140 (14.3% taller). The roof peak is 15 px higher; the wide arched handle and central lit star remain.",
    },
}


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def comparisons():
    records = {}
    for route in ROUTES:
        records[route] = {}
        for width, height in ((363, 403), (480, 533)):
            row_height = height + 32
            sheet = Image.new("RGB", (width * 2, row_height * 4), (27, 22, 42))
            draw = ImageDraw.Draw(sheet)
            pairs = []
            for row, stage in enumerate(STAGES):
                for col, (version, folder) in enumerate((("V1", V1), ("V2", OUT))):
                    path = folder / f"{route}-{stage}-{width}.png"
                    with Image.open(path) as im:
                        assert im.size == (width, height)
                        sheet.paste(im.convert("RGB"), (col * width, row * row_height + 32))
                    draw.text((col * width + 10, row * row_height + 10),
                              f"{route} {version} / {stage}", fill=(243, 222, 184))
                    pairs.append({"version": version, "stage": stage,
                                  "path": path.relative_to(ROOT).as_posix(),
                                  "sha256": digest(path)})
            name = f"{route}-v1-v2-four-stages-{width}.png"
            records[route][str(width)] = {"comparison": save(OUT / name, sheet),
                                          "sources": pairs}
    return records


def main():
    assert [len(ROUTES[r]["nodes"]) for r in ROUTES] == [11, 14]
    render(ROUTES, OUT, PREPARED)
    record = comparisons()
    prepared_manifest = PREPARED / "manifest.json"
    data = json.loads(prepared_manifest.read_text(encoding="utf-8"))
    for route in ROUTES:
        assert data[route]["runtime_allowlist"] == []
    (OUT / "v1-v2-comparisons.json").write_text(json.dumps({
        "status": "exploratory V2 for Eren/Astra review; no runtime approval",
        "v1_reference_commit": "af835e45bca5af61db2d6a19c010c7aa707cf91f",
        "v1_review_manifest_sha256": digest(V1 / "manifest.json"),
        "v2_prepared_manifest_sha256": digest(prepared_manifest),
        "assessments": {r: ROUTES[r]["assessment"] for r in ROUTES},
        "comparisons": record,
    }, indent=2) + "\n", encoding="utf-8")
    print(OUT)


if __name__ == "__main__":
    main()
