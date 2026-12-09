"""Cap imported Keeper portrait textures at one 512-px side (phone budget).

Godot writes .import files on first import with process/size_limit=0; run this
after importing a new pack, then import again:
    python tools/set_import_cap.py assets/keepers/pilot-v3 [512]
Touches only .import files of svg/png/webp layers inside the given folder.
"""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]


def main():
    folder = (ROOT / sys.argv[1]).resolve()
    folder.relative_to(ROOT)
    cap = int(sys.argv[2]) if len(sys.argv) > 2 else 512
    changed = 0
    for imported in sorted(folder.glob('*.import')):
        if imported.name.rsplit('.', 2)[-2].lower() not in ('svg', 'png', 'webp'):
            continue
        text = imported.read_text(encoding='utf-8')
        updated = re.sub(r'process/size_limit=\d+', f'process/size_limit={cap}', text)
        if updated != text:
            imported.write_text(updated, encoding='utf-8', newline='\n')
            changed += 1
    print(f'import cap {cap}: {changed} files updated in {folder.relative_to(ROOT).as_posix()}')


if __name__ == '__main__':
    main()
