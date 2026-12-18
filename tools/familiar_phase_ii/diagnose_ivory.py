"""Measure source pigment retained by the existing Velvet fabric mask; no art edits."""
from pathlib import Path
import hashlib
import json
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / '.tools/button-python'))
from PIL import Image
import numpy as np


def main():
    rows = []
    for letter in 'ABC':
        asset = 'VELVET-06' + letter
        source = ROOT / 'assets/art-prepared/hex-velvet-v1' / (asset + '.png')
        mask = ROOT / 'art-source/cohesion-2026-12-13/derived' / (asset + '-fabric-mask.png')
        pixels = np.array(Image.open(source).convert('RGBA'))
        weights = np.array(Image.open(mask))
        rgb = pixels[:, :, :3].astype(int)
        opaque = pixels[:, :, 3] >= 240
        # Diagnostic channel differences, not semantic fabric/embroidery labels.
        green = opaque & (rgb[:, :, 1] > rgb[:, :, 0] + 8) & (rgb[:, :, 1] > rgb[:, :, 2] + 3)
        pink = opaque & (rgb[:, :, 0] > rgb[:, :, 1] + 20) & (rgb[:, :, 2] > rgb[:, :, 1] + 5)
        rows.append({'asset': asset, 'source_sha256': hashlib.sha256(source.read_bytes()).hexdigest(),
                     'mask_sha256': hashlib.sha256(mask.read_bytes()).hexdigest(),
                     'opaque_green_samples': int(green.sum()),
                     'green_samples_mask_below_half': int((green & (weights < 128)).sum()),
                     'opaque_pink_samples': int(pink.sum()),
                     'pink_samples_mask_below_half': int((pink & (weights < 128)).sum())})
    report = {'scope': 'Diagnostic only; channel thresholds do not distinguish embroidered ornament from fabric.',
              'findings': rows,
              'cause': 'Phase I mask selects dark saturated pink hues. Some pink samples remain below half coverage; Phase II reuses that mask and its complementary trim retains source RGB. This supports a residual-pink investigation but does not semantically identify fabric. No opaque green samples pass the stated thresholds. The perceived mint cast remains unresolved: review fabric value, warm tint, fixed embroidery and surrounding scene together; do not claim green source contamination is proved.',
              'next': 'Review explicit fabric/embroidery segmentation for all three silhouettes. Correct only ivory variants using the currently integrated 640x320 contract; preserve eye holes, alpha, painted gold/embroidery, all other colors and existing IDs. Compare against sage and source at native and phone size; validate 12 ivory ornament cases in the real renderer before engineering adoption.',
              'artwork_modified': False, 'creative_correction_approved': False}
    output = ROOT / 'docs/art-review/familiar-phase-ii/ivory-diagnosis.json'
    output.write_text(json.dumps(report, indent=2) + '\n', encoding='utf-8')
    print(json.dumps(rows, indent=2))


if __name__ == '__main__':
    main()
