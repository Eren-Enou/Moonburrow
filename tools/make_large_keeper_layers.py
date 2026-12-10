"""Add the larger copies of a painted Keeper pack, for portraits drawn big.

    python tools/make_large_keeper_layers.py [content/keeper_portraits.json]
    (import)
    python tools/make_large_keeper_layers.py [content/keeper_portraits.json]
    (import)

Copies every layer the catalogue names into a "large" folder beside it: the
same file, so Git stores it once and an approval still holds. The second run
limits the copies to 1024 px on the long side; the ordinary ones stay at 512.
Dye masks are numbers rather than pictures and need no copy. Only for painted
packs: an SVG pack is refused. Use it in the change that brings approved art in.
"""
from pathlib import Path
import json
import re
import shutil
import sys

ROOT = Path(__file__).resolve().parents[1]
CAP = 1024


def layers(catalogue):
    found = set()
    for section in ('bases', 'parts'):
        for item in catalogue.get(section, []):
            found.update(layer['art'] for layer in item['layers'])
    for kind in catalogue.get('cosmetics', {}).values():
        for style in kind.get('styles', []):
            if isinstance(style.get('art'), str):
                found.add(style['art'])
            for field in ('art_by_eyes', 'masks'):
                found.update(style.get(field, {}).values())
    return sorted(path for path in found if path.startswith('res://'))


def main():
    name = sys.argv[1] if len(sys.argv) > 1 else 'content/keeper_portraits.json'
    catalogue = json.loads((ROOT / name).read_text(encoding='utf-8'))
    sources = [(ROOT / path.removeprefix('res://')).resolve() for path in layers(catalogue)]
    for source in sources:
        source.relative_to(ROOT / 'assets/keepers')
        if source.suffix.lower() not in ('.png', '.webp'):
            raise SystemExit(f'Not a painted layer: {source.name}. Nothing was copied.')
        if not source.is_file():
            raise SystemExit(f'Missing layer: {source.name}. Nothing was copied.')
    copied = capped = waiting = 0
    for source in sources:
        target = source.parent / 'large' / source.name
        target.parent.mkdir(exist_ok=True)
        if not target.is_file() or target.read_bytes() != source.read_bytes():
            shutil.copyfile(source, target)
            copied += 1
        imported = target.with_name(target.name + '.import')
        if not imported.is_file():
            waiting += 1
            continue
        text = imported.read_text(encoding='utf-8')
        updated = re.sub(r'process/size_limit=\d+', f'process/size_limit={CAP}', text)
        if updated != text:
            imported.write_text(updated, encoding='utf-8', newline='\n')
            capped += 1
    print(f'{len(sources)} layers: {copied} copied, {capped} limited to {CAP} px, {waiting} waiting for an import (then run this again)')


if __name__ == '__main__':
    main()
