"""Reversible garment extraction study from flattened template paintings.

Outputs are review candidates only. They are not a replacement for artist-supplied
material masks or editable layers.
"""

from pathlib import Path
import hashlib
import json

import numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "art-source/atelier-phase-vi/intake"
BASE = ROOT / "docs/art-review/production-2026-12-19/atelier/paint_clothing.png"
OUT = ROOT / "docs/art-review/phase-vi-2026-12-21/atelier-clothing-study"
OUT.mkdir(parents=True, exist_ok=True)

base = np.asarray(Image.open(BASE).convert("RGB"), dtype=np.int16)
entries = []
def sha(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()

for name in ("celestial_drape", "mosswild_collar"):
    painted = Image.open(SRC / f"{name}.png").convert("RGB").resize((1024, 1280), Image.Resampling.LANCZOS)
    pixels = np.asarray(painted, dtype=np.int16)
    delta = np.max(np.abs(pixels - base), axis=2)
    foreground = delta > 28
    foreground[:910, :] = False
    # Reject gray template exterior; garment pixels are chromatic or darker.
    foreground &= np.max(pixels, axis=2) - np.min(pixels, axis=2) > 10
    foreground = ndimage.binary_fill_holes(foreground)
    labels, count = ndimage.label(foreground)
    if count:
        areas = np.bincount(labels.ravel())
        areas[0] = 0
        foreground = labels == np.argmax(areas)
    # The shirt continues beyond the bottom of the canvas. Its texture can
    # match the gray guide locally, creating openings to the exterior that a
    # generic hole fill cannot close. Fill only the bottom hem's row span.
    if name == "mosswild_collar":
        for y in range(1210, 1280):
            xs = np.flatnonzero(foreground[y])
            if len(xs):
                foreground[y, xs[0] : xs[-1] + 1] = True
    mask = Image.fromarray(np.uint8(foreground) * 255, "L")
    mask = mask.filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.MinFilter(3))
    mask.save(OUT / f"{name}-coverage-study.png")
    rgba = painted.convert("RGBA")
    rgba.putalpha(mask)
    # Hidden RGB must not carry the full template's face or gray matte.
    clean = np.asarray(rgba).copy()
    clean[clean[:, :, 3] == 0, :3] = 0
    rgba = Image.fromarray(clean, "RGBA")
    rgba.save(OUT / f"{name}-transparent-study.png")
    proof = Image.open(BASE).convert("RGBA")
    proof.alpha_composite(rgba)
    proof.convert("RGB").save(OUT / f"{name}-on-approved-template.png")
    proof.convert("RGB").resize((256, 320), Image.Resampling.LANCZOS).save(OUT / f"{name}-mobile-256.png")
    entries.append({
        "source": str((SRC / f"{name}.png").relative_to(ROOT)).replace("\\", "/"),
        "source_sha256": sha(SRC / f"{name}.png"),
        "registered_size": [1024, 1280],
        "coverage_pixels": int(np.count_nonzero(np.asarray(mask))),
        "outputs": {suffix: sha(OUT / f"{name}-{suffix}.png") for suffix in (
            "coverage-study", "transparent-study", "on-approved-template", "mobile-256")},
        "status": "exploratory review; NOT a dye-safe component or runtime asset",
    })
    print(name, int(np.count_nonzero(np.asarray(mask))))

(OUT / "manifest.json").write_text(json.dumps({
    "approved_template": str(BASE.relative_to(ROOT)).replace("\\", "/"),
    "approved_template_sha256": sha(BASE),
    "method": "resize flattened source, compare with template, fill interior and lower hem",
    "status": "review only; missing artist material separation and edge cleanup",
    "components": entries,
}, indent=2) + "\n", encoding="utf-8")
