"""Independent preservation checks for the inherited Selene gallery study."""
from pathlib import Path
import hashlib
import json
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / '.tools/button-python'))
from PIL import Image
import numpy as np

OUT = ROOT / 'docs/art-review/selene-gallery-review'
CENTRAL = ROOT / '.tools/central-art-repository'


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    checks = []
    if '--rebuild' in sys.argv:
        before = {p.relative_to(OUT).as_posix(): sha(p) for p in OUT.rglob('*.png')}
        subprocess.run([sys.executable, str(ROOT / 'tools/selene_gallery_review.py')], cwd=ROOT, check=True)
        after = {p.relative_to(OUT).as_posix(): sha(p) for p in OUT.rglob('*.png')}
        assert before == after and len(after) == 17, 'review rebuild changed image bytes'
        (OUT / 'reproducibility.json').write_text(json.dumps({
            'status': 'pass', 'byte_identical_images': len(after), 'images': after,
            'scope': 'Full isolated Godot CPU portrait rendering and gallery composition repeated; no generation or personal saves.'
        }, indent=2) + '\n', encoding='utf-8')

    def check(condition, label):
        if not condition:
            raise AssertionError(label)
        checks.append(label)

    registration = json.loads((OUT / 'registration.json').read_text())
    provenance = json.loads((OUT / 'portrait-provenance.json').read_text())
    sources = {
        'approved/selene/SELENE-04_v1.png': '69dac90c9b243360ee9baa7daeabb0d18b6996c580e1a3ab0d121a9661cd881a',
        'approved/selene/SELENE-05_v2.png': '4933ae2d36b9bab2623226239db225b61129f49b3c7076f3d9c38fca35eb5027',
    }
    for path, expected in sources.items():
        check(sha(CENTRAL / path) == expected, 'approved source exact: ' + path)
    revision = provenance['application_revision']
    for key, hash_key in [('catalog', 'catalog_sha256'), ('renderer', 'renderer_sha256')]:
        blob = subprocess.check_output(['git', 'show', revision + ':' + provenance[key]], cwd=ROOT)
        check(hashlib.sha256(blob).hexdigest() == provenance[hash_key], 'pinned ' + key)
    base = np.array(Image.open(CENTRAL / 'approved/selene/SELENE-04_v1.png').convert('RGBA'))
    support = np.zeros(base.shape[:2], dtype=bool)
    for center, box in zip([445, 914], registration['arch_boxes']):
        mask = Image.open(OUT / f'components/arch-{center}.png')
        check(mask.mode == 'L' and mask.size == (1586, 992), f'native numeric mask {center}')
        check(list(mask.getbbox()) == box, f'mask bounds {center}')
        support |= np.array(mask) > 0
    shadow = np.array(Image.open(OUT / 'components/crescent-contact-shadow.png').convert('RGBA'))
    support |= shadow[:, :, 3] > 0
    crescent = Image.open(OUT / 'components/crescent.png').convert('RGBA')
    x, y = registration['crescent_at']
    support[y:y+crescent.height, x:x+crescent.width] |= np.array(crescent)[:, :, 3] > 0
    check(y + crescent.height == registration['crescent_contact_y'], 'crescent contact')
    for look in provenance['looks']:
        path = OUT / look['file']
        check(sha(path) == look['sha256'], 'portrait hash ' + look['name'])
        check(Image.open(path).size == (512, 640), 'portrait frame ' + look['name'])
    for record in registration['records']:
        path = OUT / record['file']
        check(sha(path) == record['sha256'], 'composite hash ' + record['id'])
        pixels = np.array(Image.open(path).convert('RGBA'))
        check(pixels.shape == base.shape, 'native canvas ' + record['id'])
        check(np.array_equal(pixels[~support], base[~support]), 'outside overlays exact ' + record['id'])
        check(np.all(pixels[:, :, 3] == 255), 'opaque composite ' + record['id'])
        for width in [363, 533]:
            mobile = OUT / 'mobile' / f"{record['id']}-{width}.png"
            check(Image.open(mobile).size == (width, round(992 * width / 1586)), 'mobile frame ' + mobile.name)
    images = sorted(OUT.rglob('*.png'))
    check(len(images) == 17, '17 review images, no runtime exports')
    result = {'status': 'pass', 'checks': checks, 'count': len(checks),
              'sources': sources, 'application_revision': revision,
              'images': {p.relative_to(OUT).as_posix(): sha(p) for p in images},
              'scope': 'Static preservation and provenance; not creative approval, live UI, GPU, Android or save testing.'}
    (OUT / 'validation.json').write_text(json.dumps(result, indent=2) + '\n', encoding='utf-8')
    print(f'Selene: {len(checks)} checks passed; 17 review images.')


if __name__ == '__main__':
    main()
