"""Package approved Wisp E and Cinder quilt art without altering sources."""
from pathlib import Path
import hashlib
import json
import shutil
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / ".tools/button-python"))
from PIL import Image
import numpy as np

OUT = ROOT / "assets/art-prepared"
PROOFS = ROOT / "docs/art-review/phase-v-2026-12-21"


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def record(path, top_left=None, order=None):
    with Image.open(path) as image:
        rgba = image.convert("RGBA")
        a = np.asarray(rgba.getchannel("A"))
        result = {"path": str(path.relative_to(ROOT)).replace("\\", "/"),
                  "sha256": sha(path), "size": list(image.size),
                  "alpha": {"zero": int(np.count_nonzero(a == 0)),
                            "partial": int(np.count_nonzero((a > 0) & (a < 255))),
                            "opaque": int(np.count_nonzero(a == 255))}}
    if top_left is not None:
        result["top_left"] = list(top_left)
    if order is not None:
        result["order"] = order
    return result


def save(path, image):
    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path, optimize=True)
    return record(path)


def copy_exact(src, dst):
    dst.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(src, dst)
    assert sha(src) == sha(dst)
    return record(dst)


def wisp():
    candidate = ROOT / "docs/art-review/wisp-light-candidates/E-visible-halo"
    prior = ROOT / "docs/art-review/wisp-light-candidates/manifest.json"
    data = json.loads(prior.read_text(encoding="utf-8"))
    selected = next(x for x in data["candidates"] if x["candidate"] == "E-visible-halo")
    out = OUT / "wisp-luminosity-e-v1"
    base = ROOT / "assets/art-prepared/wisp-moonwater-v2/moonwater.png"
    fp3 = ROOT / "assets/art-prepared/wisp-moonwater-v2/wisp_fp3.png"
    assert sha(base) == data["source"]["moonwater"]
    pieces = {}
    for piece in selected["pieces"]:
        name = piece["id"]
        source = candidate / (name + ".png")
        assert sha(source) == piece["sha256"]
        target = out / (name + ".png")
        pieces[name] = copy_exact(source, target)
        assert pieces[name]["size"] == piece["size"]
        assert pieces[name]["alpha"]["zero"] > 0 and pieces[name]["alpha"]["partial"] > 0
    originals = {name: Image.open(out / (name + ".png")).convert("RGBA") for name in pieces}
    backdrop = Image.open(base).convert("RGBA")
    assert backdrop.size == (1188, 1320)
    rendered = []
    for position in ("left", "centre", "right"):
        place = selected["positions"][position]
        canvas = backdrop.copy()
        for name in ("reflection", "glow", "air-halo", "lantern"):
            canvas.alpha_composite(originals[name], tuple(place[name]))
        native = save(PROOFS / "wisp" / f"E-{position}-native.png", canvas)
        mobile_image = canvas.resize((640, 711), Image.Resampling.LANCZOS).convert("RGB")
        mobile = save(PROOFS / "wisp" / f"E-{position}-640.png", mobile_image)
        previous = candidate / f"{position}-640.png"
        assert sha(previous) == mobile["sha256"], f"E {position} differs from approved review"
        centers = {name: place[name][0] + originals[name].width / 2 for name in pieces}
        assert max(centers.values()) - min(centers.values()) <= 1.0
        rendered.append({"position": position, "top_left": place,
                         "native": native, "mobile": mobile, "horizontal_centers": centers})
    manifest = {"status": "Eren-approved for development integration; narrative route remains gated",
                "approval": "Moonburrow Studio Creative Approval and Production Phase V directive",
                "canvas": [1188, 1320], "background": record(base), "wisp_fp3_unchanged": record(fp3),
                "pieces": pieces,
                "draw_order": ["moonwater", "reflection", "glow", "air-halo", "lantern"],
                "positions": rendered,
                "import": {"format": "lossless PNG RGBA straight alpha", "premultiply_alpha": False,
                           "fix_alpha_border": False, "mipmaps": False, "size_limit": 0},
                "selected_art_assets": [v["path"] for v in pieces.values()],
                "not_selected": ["B-warm-window", "C-water-light", "D-combined"],
                "review_originals_preserved": True}
    path = PROOFS / "wisp" / "manifest.json"
    path.write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    return manifest


def cinder():
    prior = json.loads((ROOT / "docs/art-review/cinder-nook-study/manifest.json").read_text(encoding="utf-8"))
    out = OUT / "cinder-dual-quilt-v1"
    background = ROOT / prior["placements"][0]["background"]
    quilt_source = ROOT / prior["placements"][0]["quilt"]
    shadow_source = ROOT / "art-source/cinder-registration-v1/shadow.png"
    assert sha(background) == prior["placements"][0]["background_sha256"]
    assert sha(quilt_source) == prior["placements"][0]["quilt_sha256"]
    assert sha(shadow_source) == prior["placements"][0]["shadow_sha256"]
    quilt = copy_exact(quilt_source, out / "quilt.png")
    shadow = copy_exact(shadow_source, out / "contact-shadow.png")
    assert quilt["size"] == [293, 220] and shadow["size"] == [277, 182]
    assert quilt["alpha"]["zero"] > 0 and quilt["alpha"]["partial"] > 0
    assert shadow["alpha"]["zero"] > 0 and shadow["alpha"]["partial"] > 0
    base = Image.open(background).convert("RGBA")
    q = Image.open(out / "quilt.png").convert("RGBA")
    s = Image.open(out / "contact-shadow.png").convert("RGBA")
    rendered = []
    for previous in prior["placements"]:
        label = previous["id"]
        composition = base.copy()
        composition.alpha_composite(s, tuple(previous["shadow_at"]))
        composition.alpha_composite(q, tuple(previous["quilt_at"]))
        native = save(PROOFS / "cinder" / f"{label}-native.png", composition)
        assert native["sha256"] == previous["composite_sha256"], f"{label} approved proof changed"
        mobile = save(PROOFS / "cinder" / f"{label}-640.png",
                      composition.resize((640, 400), Image.Resampling.LANCZOS))
        rendered.append({"technical_position": label, "quilt_at": previous["quilt_at"],
                         "shadow_at": previous["shadow_at"], "native": native, "mobile": mobile})
    manifest = {"status": "both placements Eren-approved for continued production",
                "approval": "Moonburrow Studio Creative Approval and Production Phase V directive",
                "canvas": [1280, 801], "background": record(background),
                "quilt": quilt, "contact_shadow": shadow,
                "draw_order": ["approved resting nook", "contact shadow", "folded quilt"],
                "positions": rendered,
                "technical_labels_only": ["hearth", "shade"],
                "meaning": {"hearth": "warmth", "shade": "quiet comfort", "neither": "failure or inferior care"},
                "sleeping_fp1": record(ROOT / "assets/art-prepared/familiar-phase-ii-v1/CINDER-01-FP1.png"),
                "sleeping_pose_separate": True,
                "import": {"format": "lossless PNG RGBA straight alpha", "premultiply_alpha": False,
                           "fix_alpha_border": False, "mipmaps": False, "size_limit": 0},
                "selected_art_assets": [quilt["path"], shadow["path"]],
                "narrative_ids_and_rewards_pending": True}
    path = PROOFS / "cinder" / "manifest.json"
    path.write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    return manifest


def main():
    PROOFS.mkdir(parents=True, exist_ok=True)
    print(json.dumps({"wisp": wisp(), "cinder": cinder()}, indent=2))


if __name__ == "__main__":
    main()
