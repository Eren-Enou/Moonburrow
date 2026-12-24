"""Build lossless derivatives of the three accepted images and record provenance."""
from hashlib import sha256
from pathlib import Path
import json

import PIL
from PIL import Image, features

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
OUT = HERE / "payload/assets/tales/endings"
MASTER_SIZES = ROOT / "continuation/master-inventory.json"
SELECTION = {
    "cinder_hearth": "CINDER-ENDING-01A-hem",
    "cinder_shade": "CINDER-ENDING-01B",
    "wisp_windowsill": "WISP-ENDING-01",
}


def digest(path):
    return sha256(path.read_bytes()).hexdigest()


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    approved = json.loads(MASTER_SIZES.read_text(encoding="utf-8"))
    records = {}
    for name, selection in SELECTION.items():
        source = ROOT / "candidates" / (selection+".png")
        assert digest(source) == approved[selection]["sha256"], selection
        with Image.open(source) as master:
            assert master.size == (1536,1024) and master.mode == "RGB"
            reduced = master.resize((1152,768),Image.Resampling.LANCZOS)
        target = OUT / (name+".webp")
        reduced.save(target, "WEBP", lossless=True, method=6)
        with Image.open(target) as restored:
            assert restored.mode == "RGB" and restored.tobytes() == reduced.tobytes()
        records[name] = dict(selection=selection,master_sha256=digest(source),
                             file="assets/tales/endings/"+target.name,sha256=digest(target),
                             bytes=target.stat().st_size, size=[1152,768],mode="RGB")
    manifest = dict(artistic_selection="7a68d86",pillow=PIL.__version__,
                    libwebp=features.version("webp"),process="Lanczos, lossless WebP method 6",
                    textures=records)
    (HERE/"manifest.json").write_text(json.dumps(manifest,indent=2)+"\n",encoding="utf-8")


if __name__ == "__main__":
    main()
