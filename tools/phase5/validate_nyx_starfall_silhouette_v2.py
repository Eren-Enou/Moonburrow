"""Repeat V2 generation and verify V1/source preservation and review links."""
import hashlib
import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / ".tools/button-python"))
from PIL import Image
import numpy as np

import nyx_starfall_silhouette_v2 as v2
from nyx_starfall_ears_lantern import OUT as V1, PREPARED as V1_PREPARED
from nyx_starfall_visibility import BASE


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def snap(folders):
    return {p.relative_to(ROOT).as_posix(): sha(p)
            for folder in folders for p in folder.rglob("*") if p.is_file()}


def main():
    original = sha(BASE)
    v1_before = snap((V1, V1_PREPARED))
    v2_before = snap((v2.OUT, v2.PREPARED))
    assert v1_before and v2_before
    v2.main()
    assert sha(BASE) == original == "0cbaeb02c92b0991a92705e97db4298fc30e05c94971210c2e209876536456cd"
    assert snap((V1, V1_PREPARED)) == v1_before
    assert snap((v2.OUT, v2.PREPARED)) == v2_before
    prepared = json.loads((v2.PREPARED / "manifest.json").read_text(encoding="utf-8"))
    review = json.loads((v2.OUT / "manifest.json").read_text(encoding="utf-8"))
    comparisons = json.loads((v2.OUT / "v1-v2-comparisons.json").read_text(encoding="utf-8"))
    assert comparisons["v1_review_manifest_sha256"] == sha(V1 / "manifest.json")
    for route in ("ears", "lantern"):
        cfg = prepared[route]
        assert len(cfg["assets"]) == 7 and len(cfg["groups"]) == 3
        assert cfg["runtime_allowlist"] == []
        assert len(cfg["nodes"]) == len(v2.ROUTES[route]["nodes"])
        for asset in cfg["assets"]:
            path = v2.PREPARED / asset["path"]
            assert sha(path) == asset["sha256"]
            with Image.open(path) as im:
                assert list(im.size) == asset["size"]
                a = np.asarray(im.convert("RGBA").getchannel("A"))
                assert np.any(a == 0) and np.any((a > 0) & (a < 255))
                x, y = asset["origin"]
                assert x >= 0 and y >= 0 and x + im.width <= 1190 and y + im.height <= 1322
        for item in review[route]["proofs"] + [review[route]["comparison"]]:
            path = v2.OUT / item["path"]
            assert sha(path) == item["sha256"]
        for width in (363, 480):
            item = comparisons["comparisons"][route][str(width)]
            path = v2.OUT / item["comparison"]["path"]
            assert sha(path) == item["comparison"]["sha256"]
            with Image.open(path) as im:
                assert im.width == width * 2 and im.height == (403 if width == 363 else 533) * 4 + 128
            for source in item["sources"]:
                assert sha(ROOT / source["path"]) == source["sha256"]
    print("PASS: Starfall and all V1 files unchanged; V2 byte-identical after regeneration; "
          "14 registered alpha crops, 24 stage proofs, 2 V2 sheets and 4 V1/V2 sheets verified")


if __name__ == "__main__":
    main()
