"""A reversible, static far-bank glint proof for Eren's approved Wisp tale.

Review only. The approved Moonwater painting and three lantern placements stay untouched.
"""
from pathlib import Path
import hashlib
import json
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / ".tools/button-python"))
from PIL import Image
import numpy as np

SOURCE = ROOT / "assets/art-prepared/wisp-moonwater-v2/moonwater.png"
OUT = ROOT / "docs/art-review/wisp-approved-2026-12-21/glint-study"
PIN = "98f0b6aff5bad2691c174d064e9c2ac5a03409280fe6a9936524f8e08d2b6c7c"
CANVAS = (1188, 1320)
# Far bank reeds, well to the right of the central silver moon path. The glint
# is a point, not a second visible lantern, reflection or animated object.
CENTER = (556, 348)
SIZE = 40
ORIGIN = (CENTER[0] - SIZE // 2, CENTER[1] - SIZE // 2)


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    assert sha(SOURCE) == PIN
    base = Image.open(SOURCE).convert("RGBA")
    assert base.size == CANVAS
    OUT.mkdir(parents=True, exist_ok=True)
    yy, xx = np.mgrid[0:SIZE, 0:SIZE]
    distance2 = (xx - SIZE / 2) ** 2 + (yy - SIZE / 2) ** 2
    # Small warm centre, soft surrounding light. One still image, no pulse.
    halo = 85 * np.exp(-distance2 / (2 * 5.0 ** 2))
    core = 220 * np.exp(-distance2 / (2 * 1.6 ** 2))
    alpha = np.clip(halo + core, 0, 255).astype(np.uint8)
    pixels = np.zeros((SIZE, SIZE, 4), dtype=np.uint8)
    pixels[:, :, :3] = (255, 221, 159)
    pixels[:, :, 3] = alpha
    glint = Image.fromarray(pixels, "RGBA")
    glint.save(OUT / "far-bank-glint-review.png", optimize=True)
    proof = base.copy()
    proof.alpha_composite(glint, ORIGIN)
    source_rgb = np.asarray(base)
    proof_rgb = np.asarray(proof)
    support = np.zeros((CANVAS[1], CANVAS[0]), dtype=bool)
    support[ORIGIN[1]:ORIGIN[1] + SIZE, ORIGIN[0]:ORIGIN[0] + SIZE] = alpha > 0
    assert np.array_equal(proof_rgb[~support], source_rgb[~support])
    base.save(OUT / "before-native.png", optimize=True)
    proof.save(OUT / "glint-native.png", optimize=True)
    base.resize((640, 711), Image.Resampling.LANCZOS).save(OUT / "before-640.png", optimize=True)
    proof.resize((640, 711), Image.Resampling.LANCZOS).save(OUT / "glint-640.png", optimize=True)
    detail = (470, 285, 655, 415)
    proof.crop(detail).resize((740, 520), Image.Resampling.NEAREST).save(OUT / "far-bank-detail-4x.png", optimize=True)
    outputs = []
    for name in ("far-bank-glint-review.png", "before-native.png", "glint-native.png",
                 "before-640.png", "glint-640.png", "far-bank-detail-4x.png"):
        path = OUT / name
        with Image.open(path) as image:
            outputs.append({"path": name, "sha256": sha(path), "size": list(image.size), "mode": image.mode})
    manifest = {
        "status": "review-only static micro-glint; placement and use pending artistic/engineering review",
        "source": {"path": SOURCE.relative_to(ROOT).as_posix(), "sha256": sha(SOURCE), "size": list(CANVAS)},
        "sprite": {"path": "far-bank-glint-review.png", "origin": list(ORIGIN), "size": [SIZE, SIZE],
                   "centre": list(CENTER), "colour_rgb": [255, 221, 159],
                   "alpha_zero": int(np.count_nonzero(alpha == 0)),
                   "alpha_partial": int(np.count_nonzero((alpha > 0) & (alpha < 255))),
                   "alpha_opaque": int(np.count_nonzero(alpha == 255))},
        "display_rule": "Static single glint on approved Moonwater alone for the one far-bank moment; remove it on the blink. Do not draw a second lantern/reflection/glow or animate the glint.",
        "detail_box": list(detail), "outputs": outputs,
        "source_outside_glint_unchanged": True, "runtime_allowlist": [],
    }
    (OUT / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    print(OUT)


if __name__ == "__main__":
    main()
