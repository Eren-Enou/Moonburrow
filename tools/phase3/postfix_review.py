"""Preserve and crop Claude's post-fix desktop captures for art review."""
from pathlib import Path
import hashlib
import json
import shutil
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / ".tools/button-python"))
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT.parent / "Moonburrow-Studio/handoffs/claude/after-f797765"
OUT = ROOT / "docs/art-review/current-screen-audit/after-f797765"
FILES = {
    "home.png": (27, 868, 683, 1243),
    "early_home.png": (27, 636, 683, 1378),
    "collections.png": (27, 474, 683, 1130),
    "keeper_editor.png": (27, 715, 683, 1121),
    "velvet/velvet_masquerade_14.png": (30, 1250, 690, 1460),
}


def digest(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    records = []
    for source_name, crop_box in FILES.items():
        source = SOURCE / source_name
        target = OUT / source.name
        shutil.copyfile(source, target)
        image = Image.open(target).convert("RGBA")
        assert image.size == (720, 1600)
        assert digest(source) == digest(target)
        crop = image.crop(crop_box)
        crop_path = OUT / (target.stem + "-crop-2x.png")
        crop.resize((crop.width * 2, crop.height * 2), Image.Resampling.NEAREST).save(crop_path)
        records.append({"source": str(source), "source_sha256": digest(source),
                        "copy": str(target.relative_to(ROOT)), "copy_sha256": digest(target),
                        "size": list(image.size), "crop_xyxy": list(crop_box),
                        "crop": str(crop_path.relative_to(ROOT)), "crop_sha256": digest(crop_path)})
    (OUT / "manifest.json").write_text(json.dumps(records, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
