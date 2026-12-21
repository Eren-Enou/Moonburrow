"""Registered Review 03 Nyx illumination progression; no narrative or runtime IDs."""
from pathlib import Path
import hashlib
import json
import math
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / ".tools/button-python"))
from PIL import Image, ImageDraw
import numpy as np

from nyx_starfall_visibility import (
    BASE, W, H, NODES, SEGMENTS, TREATMENTS, line_segment, star_layer,
)

OUT = ROOT / "docs/art-review/phase-v-2026-12-21/nyx-starfall-approved-progression"
PREPARED = ROOT / "assets/art-prepared/nyx-starfall-progression-v1"
GROUPS = ((0, 1), (2, 3, 4, 5), (6, 7, 8, 9))
STAGES = (("unselected", 0), ("awakening-1", 1),
          ("awakening-2", 2), ("completed", 3))
STARFALL_SHA = "0cbaeb02c92b0991a92705e97db4298fc30e05c94971210c2e209876536456cd"


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def save(name, im):
    path = OUT / name
    im.save(path, optimize=True)
    record = {"path": name, "sha256": sha(path), "size": list(im.size)}
    if im.mode == "RGBA":
        alpha = np.asarray(im.getchannel("A"))
        record["alpha"] = {
            "zero": int(np.count_nonzero(alpha == 0)),
            "partial": int(np.count_nonzero((alpha > 0) & (alpha < 255))),
            "opaque": int(np.count_nonzero(alpha == 255)),
        }
    return record


def save_registered_crop(name, full):
    """Export an alpha-tight texture with an exact Starfall top-left offset."""
    box = full.getchannel("A").getbbox()
    assert box is not None
    box = (max(0, box[0] - 2), max(0, box[1] - 2),
           min(W, box[2] + 2), min(H, box[3] + 2))
    cropped = full.crop(box)
    path = PREPARED / name
    cropped.save(path, optimize=True)
    restored = Image.new("RGBA", (W, H))
    restored.paste(cropped, box[:2])
    source_pixels, restored_pixels = np.asarray(full), np.asarray(restored)
    assert np.array_equal(restored_pixels[:, :, 3], source_pixels[:, :, 3])
    visible = source_pixels[:, :, 3] > 0
    assert np.array_equal(restored_pixels[visible], source_pixels[visible])
    return {"path": name, "sha256": sha(path), "size": list(cropped.size),
            "origin": list(box[:2]), "full_canvas": [W, H]}


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    PREPARED.mkdir(parents=True, exist_ok=True)
    assert sha(BASE) == STARFALL_SHA
    base = Image.open(BASE).convert("RGBA")
    assert base.size == (W, H)
    assert tuple(i for group in GROUPS for i in group) == tuple(range(len(SEGMENTS)))

    b = TREATMENTS["B-moderate"]
    c = TREATMENTS["C-diffused"]
    segment_layers = [line_segment(a, z, i + 1, c)
                      for i, (a, z) in enumerate(SEGMENTS)]
    group_layers = []
    registered = []
    records = []
    for n, group in enumerate(GROUPS, 1):
        layer = Image.new("RGBA", (W, H))
        for i in group:
            layer = Image.alpha_composite(layer, segment_layers[i])
        group_layers.append(layer)
        records.append(save(f"group-{n}-trail-delta.png", layer))
        registered.append(save_registered_crop(f"group-{n}-trail.png", layer))

    proofs = []
    stages = []
    for name, count in STAGES:
        lit = set()
        trail = Image.new("RGBA", (W, H))
        for n in range(count):
            trail = Image.alpha_composite(trail, group_layers[n])
            for i in GROUPS[n]:
                lit.update(SEGMENTS[i])
        stars = star_layer(lit, b if count == 0 else c)
        # Star layers are replacements, never cumulative. Unawakened points
        # retain the B treatment; C diffusion applies only to awakened nodes.
        records.extend((save(f"{name}-trails-cumulative.png", trail),
                        save(f"{name}-stars-replace.png", stars)))
        registered.append(save_registered_crop(f"{name}-stars.png", stars))
        composite = base.copy()
        composite.alpha_composite(trail)
        composite.alpha_composite(stars)
        support = (np.asarray(trail.getchannel("A")) > 0) | (np.asarray(stars.getchannel("A")) > 0)
        assert np.array_equal(np.asarray(composite)[~support], np.asarray(base)[~support])
        proofs.extend((save(f"{name}-native.png", composite),
                       save(f"{name}-480.png", composite.resize((480, 533), Image.Resampling.LANCZOS)),
                       save(f"{name}-363.png", composite.resize((363, 403), Image.Resampling.LANCZOS))))
        stages.append({"name": name, "groups_active": count,
                       "lit_visual_node_indices": sorted(lit),
                       "cumulative_segment_indices": [i for group in GROUPS[:count] for i in group],
                       "trail_layer": f"{name}-trails-cumulative.png",
                       "replace_star_layer": f"{name}-stars-replace.png"})

    sheet = Image.new("RGB", (363 * 4, 435), (27, 22, 42))
    draw = ImageDraw.Draw(sheet)
    for col, (name, _) in enumerate(STAGES):
        draw.text((363 * col + 10, 10), name, fill=(243, 222, 184))
        with Image.open(OUT / f"{name}-363.png") as im:
            sheet.paste(im.convert("RGB"), (363 * col, 32))
    comparison = save("approved-progression-363.png", sheet)
    nearest = min(math.dist(NODES[i], NODES[j]) for i in range(len(NODES))
                  for j in range(i + 1, len(NODES)))
    manifest = {
        "status": "Review 03 approved illumination direction; technical groups proposed for engineering",
        "source": {"path": BASE.relative_to(ROOT).as_posix(), "sha256": sha(BASE), "size": [W, H]},
        "origin": "top-left source pixels; x right, y down",
        "visual_nodes": NODES, "ordered_segments": SEGMENTS,
        "groups": [{"number": n, "segment_indices": list(group),
                    "visual_node_indices": sorted({v for i in group for v in SEGMENTS[i]}),
                    "trail_delta": f"group-{n}-trail-delta.png"}
                   for n, group in enumerate(GROUPS, 1)],
        "stages": stages,
        "illumination": {"unselected": "B-moderate dim visual stars; no trails",
                         "awakening": "C-diffused lit stars and irregular trails, localized to activated groups",
                         "completed": "C-diffused full lit stars and irregular trails"},
        "draw_order": ["approved Starfall", "current cumulative trail layer", "current replacement star layer"],
        "transparent_layers": records, "proofs": proofs, "comparison_sheet": comparison,
        "nearest_visual_node_at_363_width_px": round(nearest * 363 / W, 2),
        "touch_contract": "Three comfortable sequential group regions are Claude-owned; these nine points are visual only, not nine precision tap targets.",
        "interruption_recovery": "Render one of the four visual stages from engineering state; no narrative IDs established here.",
        "nyx_02": "separate supporting illustration; no Starfall coordinate reuse",
        "runtime_allowlist": [], "story_identifiers": None, "rewards": None,
    }
    (OUT / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    new_nodes = []
    seen = set()
    for group in GROUPS:
        current = {v for i in group for v in SEGMENTS[i]}
        new_nodes.append(sorted(current - seen))
        seen.update(current)
    assert new_nodes == [[0, 1, 2], [3, 4, 5], [6, 7, 8]]
    prepared = {
        "status": "prepared registered technical layers; integration and narrative gates remain",
        "source_starfall": {"path": BASE.relative_to(ROOT).as_posix(), "sha256": sha(BASE), "size": [W, H]},
        "coordinate_system": "Starfall source pixels, top-left; place each cropped PNG at origin without scaling",
        "assets": registered,
        "groups": [{"number": n, "segment_indices": list(group),
                    "new_visual_node_indices": new_nodes[n - 1],
                    "new_visual_node_source_coordinates": [NODES[i] for i in new_nodes[n - 1]],
                    "trail_asset": f"group-{n}-trail.png"}
                   for n, group in enumerate(GROUPS, 1)],
        "stages": [{"name": name, "groups_active": count,
                    "star_asset": f"{name}-stars.png"}
                   for name, count in STAGES],
        "render_rule": "Draw active group trails in ascending order, then exactly one stage star texture; never stack replacement star textures.",
        "engineering_touch_contract_msg_0068": {
            "source_to_logical_scale_at_720x1600": 480 / 1190,
            "picture_logical_x_bounds": [30, 510],
            "picture_logical_height": 533,
            "proposed_group_region": "For only the next live group, union of 84-source-px circles around its new visual nodes plus their hull; tap or trace wakes whole group. Claude owns final implementation.",
            "minimum_edge_clearance_source_px": 40,
            "alternative": "Wake the next stars button below the picture",
            "interruption": "Background keeps in-memory progress; leaving tale resets to unselected; no saved ID before narrative contract.",
            "reduced_motion": "Swap still stages immediately; normal motion may crossfade about 1.1 seconds.",
        },
        "draw_order": manifest["draw_order"], "runtime_allowlist": [],
        "import": "lossless RGBA straight alpha, no premultiplication, no alpha-border fix, no mipmaps or size cap",
        "validation": "Each registered crop reconstructs its full-canvas source exactly for alpha and all nontransparent RGBA pixels; review proofs are CPU composites, not Godot or Android acceptance.",
    }
    (PREPARED / "manifest.json").write_text(json.dumps(prepared, indent=2) + "\n", encoding="utf-8")
    print(OUT)


if __name__ == "__main__":
    main()
