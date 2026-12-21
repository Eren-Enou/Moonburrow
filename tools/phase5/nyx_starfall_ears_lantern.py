"""Reversible Starfall Ears/Lantern constellation layers for artistic review.

Uses the established Review 03 B/C painterly treatment. No source painting,
story identifier, or runtime allowlist is changed by this generator.
"""
from pathlib import Path
import hashlib
import json
import math
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / ".tools/button-python"))
from PIL import Image, ImageDraw
import numpy as np

from nyx_starfall_visibility import BASE, W, H, TREATMENTS, line_segment, star_layer

OUT = ROOT / "docs/art-review/phase-v-2026-12-21/nyx-starfall-ears-lantern"
PREPARED = ROOT / "assets/art-prepared/nyx-starfall-ears-lantern-study-v1"
SOURCE_SHA = "0cbaeb02c92b0991a92705e97db4298fc30e05c94971210c2e209876536456cd"

# Top-left Starfall source pixels. Every group adds a recognizable part of
# the remembered object, without reusing Cup coordinates or the NYX-02 sky.
ROUTES = {
    "ears": {
        "nodes": [(430, 490), (475, 365), (510, 330), (575, 475),
                  (645, 470), (715, 345), (755, 360), (820, 495),
                  (515, 525), (620, 540), (730, 525)],
        "groups": [
            [(0, 1), (1, 2), (2, 3)],
            [(4, 5), (5, 6), (6, 7)],
            [(0, 8), (8, 9), (9, 10), (10, 7), (3, 4)],
        ],
        "assessment": "Two slightly uneven leaning ears emerge first; the last group connects their lower silhouette. Their exact character likeness is for Eren/Astra to review.",
    },
    "lantern": {
        "nodes": [(430, 395), (510, 350), (610, 335), (710, 350), (790, 395),
                  (780, 510), (610, 535), (440, 510),
                  (550, 335), (555, 290), (610, 265), (665, 290),
                  (670, 335), (610, 450)],
        "groups": [
            [(0, 1), (1, 2), (2, 3), (3, 4)],
            [(4, 5), (5, 6), (6, 7), (7, 0), (2, 13), (13, 6)],
            [(8, 9), (9, 10), (10, 11), (11, 12)],
        ],
        "assessment": "Roof, illuminated chamber and hanging loop appear in the story's three-step order. Straight material edges are softened by the approved irregular trail method.",
    },
}


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def save(path, image):
    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path, optimize=True)
    result = {"path": path.name, "sha256": digest(path), "size": list(image.size)}
    if image.mode == "RGBA":
        a = np.asarray(image.getchannel("A"))
        result["alpha"] = {"zero": int(np.count_nonzero(a == 0)),
                           "partial": int(np.count_nonzero((a > 0) & (a < 255))),
                           "opaque": int(np.count_nonzero(a == 255))}
    return result


def cropped(name, full, prepared=PREPARED):
    box = full.getchannel("A").getbbox()
    assert box is not None
    box = (max(0, box[0] - 2), max(0, box[1] - 2),
           min(W, box[2] + 2), min(H, box[3] + 2))
    part = full.crop(box)
    result = save(prepared / name, part)
    result["origin"] = list(box[:2])
    result["full_canvas"] = [W, H]
    restored = Image.new("RGBA", (W, H))
    restored.paste(part, box[:2])
    original = np.asarray(full)
    rebuilt = np.asarray(restored)
    assert np.array_equal(rebuilt[:, :, 3], original[:, :, 3])
    assert np.array_equal(rebuilt[original[:, :, 3] > 0], original[original[:, :, 3] > 0])
    return result


def render(routes, out, prepared_dir):
    assert digest(BASE) == SOURCE_SHA
    base = Image.open(BASE).convert("RGBA")
    assert base.size == (W, H)
    b, c = TREATMENTS["B-moderate"], TREATMENTS["C-diffused"]
    all_prepared = {}
    all_review = {}
    for route, cfg in routes.items():
        nodes, groups = cfg["nodes"], cfg["groups"]
        assert len(groups) == 3
        assert all(240 <= y < 560 and 400 <= x < 860 for x, y in nodes)
        nearest = min(math.dist(nodes[i], nodes[j]) for i in range(len(nodes))
                      for j in range(i + 1, len(nodes)))
        assert nearest >= 32
        segment_index = 0
        group_layers = []
        for group in groups:
            parts = [line_segment(a, z, 1 + segment_index + j, c, nodes)
                     for j, (a, z) in enumerate(group)]
            segment_index += len(group)
            layer = Image.new("RGBA", (W, H))
            for part in parts:
                layer = Image.alpha_composite(layer, part)
            group_layers.append(layer)
        prepared = []
        proofs = []
        live = []
        seen = set()
        for n, (group, layer) in enumerate(zip(groups, group_layers), 1):
            prepared.append(cropped(f"{route}-group-{n}-trail.png", layer, prepared_dir))
            group_nodes = {v for edge in group for v in edge}
            live.append({"group": n, "new_visual_nodes": sorted(group_nodes - seen),
                         "new_visual_node_coordinates": [list(nodes[i]) for i in sorted(group_nodes - seen)],
                         "segments": [list(edge) for edge in group],
                         "trail_asset": f"{route}-group-{n}-trail.png"})
            seen.update(group_nodes)
        assert seen == set(range(len(nodes)))
        sheet = Image.new("RGB", (363 * 4, 435), (27, 22, 42))
        draw = ImageDraw.Draw(sheet)
        for stage in range(4):
            name = ("unselected", "awakening-1", "awakening-2", "completed")[stage]
            lit = {v for group in groups[:stage] for edge in group for v in edge}
            trail = Image.new("RGBA", (W, H))
            for layer in group_layers[:stage]:
                trail = Image.alpha_composite(trail, layer)
            stars = star_layer(lit, b if stage == 0 else c, nodes)
            prepared.append(cropped(f"{route}-{name}-stars.png", stars, prepared_dir))
            composite = base.copy()
            composite.alpha_composite(trail)
            composite.alpha_composite(stars)
            support = (np.asarray(trail.getchannel("A")) > 0) | (np.asarray(stars.getchannel("A")) > 0)
            assert np.array_equal(np.asarray(composite)[~support], np.asarray(base)[~support])
            proofs.append(save(out / f"{route}-{name}-native.png", composite))
            proofs.append(save(out / f"{route}-{name}-480.png",
                               composite.resize((480, 533), Image.Resampling.LANCZOS)))
            mobile = composite.resize((363, 403), Image.Resampling.LANCZOS)
            proofs.append(save(out / f"{route}-{name}-363.png", mobile))
            draw.text((363 * stage + 10, 10), f"{route} / {name}", fill=(243, 222, 184))
            sheet.paste(mobile.convert("RGB"), (363 * stage, 32))
        comparison = save(out / f"{route}-four-stages-363.png", sheet)
        all_prepared[route] = {
            "source": {"path": BASE.relative_to(ROOT).as_posix(), "sha256": SOURCE_SHA, "size": [W, H]},
            "status": "registered technical candidate; shape approval and engineering integration pending",
            "nodes": [list(v) for v in nodes], "groups": live, "assets": prepared,
            "draw_order": ["approved Starfall", "active trail groups 1..N", "exactly one replacement star layer for stage N"],
            "stages": ["unselected", "awakening-1", "awakening-2", "completed"],
            "illumination": "unselected B; awakened nodes and trails C localized; complete full C",
            "source_to_363_scale": 363 / W, "nearest_node_source_px": round(nearest, 2),
            "interaction": "Visual nodes only. One whole sequential group per activation with comfortable touch region and button alternative; Claude owns hit testing.",
            "import": "lossless straight-alpha RGBA, no premultiplication, alpha-border fix, mipmaps or size cap",
            "runtime_allowlist": [], "story_ids": None,
        }
        all_review[route] = {"proofs": proofs, "comparison": comparison,
                             "assessment": cfg["assessment"]}
    prepared_dir.mkdir(parents=True, exist_ok=True)
    out.mkdir(parents=True, exist_ok=True)
    (prepared_dir / "manifest.json").write_text(json.dumps(all_prepared, indent=2) + "\n", encoding="utf-8")
    (out / "manifest.json").write_text(json.dumps(all_review, indent=2) + "\n", encoding="utf-8")
    print(prepared_dir)
    print(out)


def main():
    render(ROUTES, OUT, PREPARED)


if __name__ == "__main__":
    main()
