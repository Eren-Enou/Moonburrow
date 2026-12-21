"""The workshop of unapproved prototypes (docs/PROTOTYPES.md). Nothing in it ships.

    python tools/agent_session.py run --agent claude -- python tools/workshop.py open
    python tools/agent_session.py run --agent claude -- python tools/workshop.py shots [hex|morel|wisp|selene|cinder|nyx|starfall] [--phone s26-ultra] [--out DIR]

`open` shows a window to play with. `shots` takes pictures on a hidden desktop.
"""
import argparse
from pathlib import Path
import subprocess
import sys

from viewport_review import GODOT, PHONES, ROOT, run_hidden


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('command', choices=['open', 'shots'])
    parser.add_argument('only', nargs='?', default='')
    parser.add_argument('--phone', default='moto-g', choices=sorted(PHONES))
    parser.add_argument('--out', type=Path, default=ROOT / '.tools/workshop')
    args = parser.parse_args()
    script = ['--path', ROOT, '--script', 'tools/workshop.gd']
    if args.command == 'open':
        return subprocess.run([GODOT, *script, '--resolution', '540x1080'], check=False).returncode
    out = args.out.resolve()
    out.mkdir(parents=True, exist_ok=True)
    for old in out.glob('*.png'):
        old.unlink()
    log = out / 'godot.log'
    code = run_hidden([GODOT, '--rendering-driver', 'opengl3', '--audio-driver', 'Dummy', '--resolution', '320x320', '--log-file', log,
                       *script, '--', 'shots', out.as_posix(), '%dx%d' % PHONES[args.phone], *([args.only] if args.only else [])], 300)
    errors = [line for line in log.read_text(encoding='utf-8', errors='replace').splitlines() if 'ERROR' in line] if log.is_file() else ['no log']
    print(f'{len(list(out.glob("*.png")))} pictures in {out}')
    print('\n'.join(errors))
    return 1 if code or errors else 0


if __name__ == '__main__':
    sys.exit(main())
