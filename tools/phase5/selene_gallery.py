"""Reversible gallery portrait-surface and paired-frame studies."""
from pathlib import Path
import hashlib
import json
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / ".tools/button-python"))
from PIL import Image, ImageFilter, ImageOps
import numpy as np

OLD = ROOT / "docs/art-review/selene-gallery-review"
OUT = ROOT / "docs/art-review/phase-v-2026-12-21/selene"
BASE = ROOT / ".tools/central-art-repository/approved/selene/SELENE-04_v1.png"
POSE = ROOT / "assets/art-prepared/familiar-phase-ii-v1/SELENE-03-FP2.png"
KEEPER = OLD / "portraits/natural.png"
RIGHT = OLD / "components/arch-914.png"
LEFT = OLD / "components/arch-445.png"


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def save(path, im):
    im.save(path, optimize=True)
    return {"path": str(path.relative_to(ROOT)).replace("\\", "/"),
            "sha256": sha(path), "size": list(im.size)}


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    base = Image.open(BASE).convert("RGBA")
    right_mask = Image.open(RIGHT).convert("L")
    left_mask = Image.open(LEFT).convert("L")
    assert base.size == right_mask.size == left_mask.size == (1586, 992)
    right_box = right_mask.getbbox()
    left_box = left_mask.getbbox()
    assert right_box == (900, 133, 1365, 740)
    assert left_box == (319, 133, 784, 740)
    portrait = ImageOps.fit(Image.open(KEEPER).convert("RGBA"),
                            (right_box[2]-right_box[0], right_box[3]-right_box[1]),
                            Image.Resampling.LANCZOS)
    right_layer = Image.new("RGBA", base.size)
    right_layer.alpha_composite(portrait, right_box[:2])
    neutral = Image.composite(right_layer, base, right_mask)

    # The existing painted wall contributes a small amount of its canvas
    # texture. A restrained left-window warmth and right-side coolness place
    # the snapshot under the established gallery light without changing shape.
    wall = np.asarray(base.crop(right_box).convert("RGB"), dtype=np.float32)
    paint = np.asarray(portrait.convert("RGB"), dtype=np.float32)
    height, width = paint.shape[:2]
    x = np.linspace(0, 1, width, dtype=np.float32)[None, :, None]
    y = np.linspace(0, 1, height, dtype=np.float32)[:, None, None]
    warm = (1-x) * (1-y) * np.array([6, 4, 0], dtype=np.float32)
    cool = x * y * np.array([-2, -2, 2], dtype=np.float32)
    result = np.clip(paint * 0.92 + wall * 0.08 + warm + cool, 0, 255).astype("uint8")
    treated = Image.fromarray(result, "RGB").convert("RGBA")
    treated_layer = Image.new("RGBA", base.size)
    treated_layer.alpha_composite(treated, right_box[:2])
    softened = right_mask.filter(ImageFilter.GaussianBlur(1.2))
    softened = Image.fromarray(np.minimum(np.asarray(right_mask), np.asarray(softened)).astype("uint8"), "L")
    surface = Image.composite(treated_layer, base, softened)

    pose = Image.open(POSE).convert("RGBA")
    bbox = pose.getbbox()
    cut = pose.crop(bbox)
    cut.thumbnail((390, 540), Image.Resampling.LANCZOS)
    pose_at = (int((left_box[0]+left_box[2]-cut.width)/2), left_box[3]-cut.height-34)
    pose_layer = base.copy()
    pose_layer.alpha_composite(cut, pose_at)
    # Same 8% wall material through the pose only, retaining FP2 alpha shape.
    pose_pixels = np.asarray(pose_layer.convert("RGB"), dtype=np.float32)
    base_pixels = np.asarray(base.convert("RGB"), dtype=np.float32)
    integrated = Image.fromarray(np.clip(pose_pixels*.92 + base_pixels*.08, 0, 255).astype("uint8"), "RGB").convert("RGBA")
    paired = Image.composite(integrated, surface, left_mask)

    support = (np.asarray(right_mask) > 0) | (np.asarray(left_mask) > 0)
    for output in (neutral, surface, paired):
        assert np.array_equal(np.asarray(output)[~support], np.asarray(base)[~support])
    assert np.array_equal(np.asarray(surface)[np.asarray(right_mask) == 0], np.asarray(base)[np.asarray(right_mask) == 0])
    proofs = []
    for name, image in (("right-neutral", neutral), ("right-surface", surface), ("paired-surface", paired)):
        proofs.append(save(OUT / f"{name}-native.png", image))
        proofs.append(save(OUT / f"{name}-480.png", image.resize((480, 300), Image.Resampling.LANCZOS)))
    detail_box = (878, 112, 1395, 770)
    for name, image in (("right-neutral", neutral), ("right-surface", surface)):
        proofs.append(save(OUT / f"{name}-edge-2x.png",
                           image.crop(detail_box).resize((1034, 1316), Image.Resampling.NEAREST)))
    manifest = {"status": "right portrait direction approved; surface recipe review; paired frame exploratory",
                "canvas": [1586, 992], "approved_gallery": {"path": str(BASE.relative_to(ROOT)), "sha256": sha(BASE)},
                "synthetic_keeper": {"path": str(KEEPER.relative_to(ROOT)), "sha256": sha(KEEPER)},
                "selene_fp2": {"path": str(POSE.relative_to(ROOT)), "sha256": sha(POSE)},
                "right_mask": {"path": str(RIGHT.relative_to(ROOT)), "sha256": sha(RIGHT), "box": list(right_box)},
                "left_mask": {"path": str(LEFT.relative_to(ROOT)), "sha256": sha(LEFT), "box": list(left_box)},
                "right_recipe": {"fit": "aspect fill center", "portrait_weight": 0.92,
                                 "painted_wall_weight": 0.08, "warm_left_top_rgb_max": [6,4,0],
                                 "cool_right_bottom_rgb_max": [-2,-2,2], "mask_softening_px": 1.2,
                                 "source_appearance_ids_unchanged": True},
                "edge_detail_box": list(detail_box),
                "paired_study": {"selene_pose_crop": list(bbox), "selene_pose_at": list(pose_at),
                                 "selene_pose_size": list(cut.size), "approval": "separate Eren review required"},
                "draw_order": ["approved gallery", "immutable saved Keeper snapshot in right mask",
                               "optional Selene FP2 study in left mask", "approved painted frame rim"],
                "proofs": proofs, "outside_frame_pixels_exact": True,
                "runtime_allowlist": [], "saved_snapshot_pixels_not_modified_on_disk": True}
    (OUT / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    print(OUT)


if __name__ == "__main__":
    main()
