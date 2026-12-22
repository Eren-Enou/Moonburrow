"""Reproduce review-only registered backdrop candidates from preserved Astra PNGs."""

from __future__ import annotations

import hashlib
import json
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "art-source/atelier-phase-vi/intake"
OUTPUT = ROOT / "assets/art-prepared/atelier-phase-vi-review/background"
EXPECTED = {
    "back_prism3.png": "3c0dac99382fedadf3f26541e578444ccb8243de78a63c46e2c238b9a2f2e884",
    "back_moss.png": "ecc9e0b5000818b5ddc858bc9fdbb61f3aad9eb319860ebf69d678ed2c92d17c",
}


def sha(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main() -> None:
    OUTPUT.mkdir(parents=True, exist_ok=True)
    entries = []
    for name, wanted in EXPECTED.items():
        src = SOURCE / name
        assert sha(src) == wanted, f"source changed: {src}"
        with Image.open(src) as image:
            assert image.size == (1122, 1402) and image.mode == "RGB"
            registered = image.resize((1024, 1280), Image.Resampling.LANCZOS)
        out = OUTPUT / ("back_prism_v3.png" if name == "back_prism3.png" else name)
        registered.save(out, format="PNG", optimize=False, compress_level=9)
        entries.append({
            "source": str(src.relative_to(ROOT)).replace("\\", "/"),
            "source_sha256": wanted,
            "source_size": [1122, 1402],
            "output": str(out.relative_to(ROOT)).replace("\\", "/"),
            "output_sha256": sha(out),
            "output_size": [1024, 1280],
            "method": "Pillow LANCZOS full-canvas resize; no content reconstruction",
            "status": "technical review only; outside runtime allowlist",
        })
    manifest = OUTPUT.parent / "manifest.json"
    manifest.write_text(json.dumps({"backdrops": entries}, indent=2) + "\n", encoding="utf-8")
    print(manifest)
    for e in entries:
        print(e["output"], e["output_sha256"])


if __name__ == "__main__":
    main()
