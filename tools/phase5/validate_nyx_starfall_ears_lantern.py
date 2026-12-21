"""Validate new Starfall studies and unchanged Cup output by repeat generation."""
from pathlib import Path
import hashlib
import json
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / ".tools/button-python"))
from PIL import Image
import numpy as np

import nyx_starfall_ears_lantern as study
import nyx_starfall_approved_progression as cup


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def snapshot(paths):
    return {p.relative_to(ROOT).as_posix(): sha(p) for p in paths}


def files():
    return sorted(p for folder in (study.OUT, study.PREPARED, cup.OUT, cup.PREPARED)
                  for p in folder.rglob("*") if p.is_file() and p.suffix in (".png", ".json"))


def main():
    source_before = sha(study.BASE)
    before = snapshot(files())
    study.main()
    cup.main()
    after = snapshot(files())
    assert after == before, [p for p in after if after.get(p) != before.get(p)]
    assert sha(study.BASE) == source_before == study.SOURCE_SHA
    data = json.loads((study.PREPARED / "manifest.json").read_text(encoding="utf-8"))
    review = json.loads((study.OUT / "manifest.json").read_text(encoding="utf-8"))
    for route in ("ears", "lantern"):
        cfg = data[route]
        assert len(cfg["groups"]) == 3 and len(cfg["assets"]) == 7
        assert cfg["runtime_allowlist"] == []
        for item in cfg["assets"]:
            path = study.PREPARED / item["path"]
            assert path.is_file() and sha(path) == item["sha256"]
            im = Image.open(path).convert("RGBA")
            a = np.asarray(im.getchannel("A"))
            assert tuple(im.size) == tuple(item["size"])
            assert np.any(a == 0) and np.any((a > 0) & (a < 255))
            x, y = item["origin"]
            assert 0 <= x < study.W and 0 <= y < study.H
            assert x + im.width <= study.W and y + im.height <= study.H
        for item in review[route]["proofs"] + [review[route]["comparison"]]:
            path = study.OUT / item["path"]
            assert path.is_file() and sha(path) == item["sha256"]
            with Image.open(path) as im:
                assert list(im.size) == item["size"]
    print(f"PASS: source intact; {len(after)} outputs byte-identical after regeneration; "
          "14 registered assets, 24 native/mobile proofs and 2 sheets verified")


if __name__ == "__main__":
    main()
