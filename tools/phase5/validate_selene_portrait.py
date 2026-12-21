"""Read-only intake and reversible gallery proof for Astra's future Selene portrait.

Usage: python tools/phase5/validate_selene_portrait.py PORTRAIT.png OUTPUT_DIRECTORY
The portrait must be a registered 1586x992 RGBA painting, not a cropped pose.
"""
from pathlib import Path
import hashlib
import json
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / ".tools/button-python"))
from PIL import Image
import numpy as np

GALLERY = ROOT / ".tools/central-art-repository/approved/selene/SELENE-04_v1.png"
ARCH = ROOT / "docs/art-review/selene-gallery-review/components/arch-445.png"
SAFE = ROOT / "docs/art-review/phase-v-2026-12-21/selene-portrait-intake/left-safe-16px.png"
RIGHT_PROOF = ROOT / "docs/art-review/phase-v-2026-12-21/selene/right-surface-native.png"
PINS = {
    GALLERY: "69dac90c9b243360ee9baa7daeabb0d18b6996c580e1a3ab0d121a9661cd881a",
    ARCH: "c05fab7a7865a206d73ccaccdcf56f032c0fbc92592de60f60fb732dd875a669",
    SAFE: "d117f6cb0a36a1c70fb09a55fbf145d834989bd0fb69cd141b4f896e1082d85d",
}


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    source, out = Path(sys.argv[1]), Path(sys.argv[2])
    for path, expected in PINS.items():
        assert sha(path) == expected, f"registered reference changed: {path}"
    with Image.open(source) as loaded:
        loaded.verify()
    with Image.open(source) as loaded:
        mode, size = loaded.mode, loaded.size
        portrait = loaded.convert("RGBA")
    gallery = Image.open(GALLERY).convert("RGBA")
    arch = Image.open(ARCH).convert("L")
    safe = Image.open(SAFE).convert("L")
    errors = []
    if mode != "RGBA":
        errors.append(f"expected RGBA, got {mode}")
    if size != (1586, 992):
        errors.append(f"expected registered 1586x992, got {size}")
    report = {"source": str(source.resolve()), "source_sha256": sha(source),
              "canvas": list(size), "mode": mode,
              "reference_sha256": {p.name: h for p, h in PINS.items()},
              "errors": errors, "runtime_allowlist": []}
    if not errors:
        alpha = np.asarray(portrait.getchannel("A"))
        a = np.asarray(arch)
        s = np.asarray(safe)
        nonzero = alpha > 0
        border = np.concatenate((alpha[0], alpha[-1], alpha[:, 0], alpha[:, -1]))
        report["alpha"] = {
            "zero": int(np.count_nonzero(alpha == 0)),
            "partial": int(np.count_nonzero((alpha > 0) & (alpha < 255))),
            "opaque": int(np.count_nonzero(alpha == 255)),
            "border_nonzero": int(np.count_nonzero(border)),
            "outside_arch_nonzero": int(np.count_nonzero(nonzero & (a == 0))),
            "outside_safe_nonzero": int(np.count_nonzero(nonzero & (s == 0))),
            "content_bbox": list(portrait.getbbox() or (0, 0, 0, 0)),
        }
        if not np.any(nonzero):
            errors.append("portrait has no painted pixels")
        if not np.any(alpha == 0):
            errors.append("portrait has no genuine transparent exterior")
        if np.any(border):
            errors.append("portrait touches the full-canvas border")
        if np.count_nonzero(nonzero & (a > 0)) == 0:
            errors.append("portrait does not overlap registered left arch")
        report["review_warnings"] = []
        if report["alpha"]["partial"] == 0:
            report["review_warnings"].append("No partial-alpha edges: inspect fur and whiskers")
        if report["alpha"]["outside_arch_nonzero"]:
            report["review_warnings"].append("Some painting is clipped by the left arch: inspect essential details")
        if report["alpha"]["outside_safe_nonzero"]:
            report["review_warnings"].append("Some painting lies outside the 16 px safe mask: inspect ears/face/whiskers")

    out.mkdir(parents=True, exist_ok=True)
    if not errors:
        painted = gallery.copy()
        painted.alpha_composite(portrait)
        single = Image.composite(painted, gallery, arch)
        assert np.array_equal(np.asarray(single)[np.asarray(arch) == 0],
                              np.asarray(gallery)[np.asarray(arch) == 0])
        pair_base = Image.open(RIGHT_PROOF).convert("RGBA")
        assert pair_base.size == gallery.size
        paired = Image.composite(painted, pair_base, arch)
        assert np.array_equal(np.asarray(paired)[np.asarray(arch) == 0],
                              np.asarray(pair_base)[np.asarray(arch) == 0])
        proofs = []
        for label, image in (("selene-left-only", single), ("paired-with-synthetic-keeper", paired)):
            for suffix, frame in (("native", image),
                                  ("480", image.resize((480, 300), Image.Resampling.LANCZOS))):
                path = out / f"{label}-{suffix}.png"
                frame.save(path, optimize=True)
                proofs.append({"path": path.name, "sha256": sha(path), "size": list(frame.size)})
        report["proofs"] = proofs
    report["status"] = "structural intake passed; artistic and live-render review pending" if not errors else "structural intake failed"
    report["paired_proof_warning"] = "Right Keeper is synthetic reference only; no player snapshot was changed."
    report["composite_order"] = ["approved gallery", "Selene RGBA under registered left arch",
                                 "existing frame rim", "separate immutable Keeper snapshot in right arch"]
    (out / "report.json").write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(report, indent=2))
    if errors:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
