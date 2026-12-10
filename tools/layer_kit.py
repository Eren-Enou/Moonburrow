"""Check layered, interchangeable artwork (docs/LAYER_KIT.md). Reads the art; never changes it.

    python tools/agent_session.py run --agent claude -- python tools/layer_kit.py check FOLDER --kit docs/tales/kits/button_table.json
    ... layer_kit.py scene button_table_setting      what the game has now, checked the same way
    ... layer_kit.py new SCENE KIT.json              a list of the files somebody should paint
    ... layer_kit.py approve KIT.json FOLDER FILE... --date 2026-12-14 --words "what the developer said"

`approve` only writes down an approval the developer has really given, with the
exact bytes it was given for. Nobody else can give one.
"""
import argparse
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
GODOT = ROOT / '.tools/godot/Godot_v4.5.2-stable_win64_console.exe'
PAGES = ROOT / '.tools/layer-kit'


def run(*args):
    return subprocess.run([str(GODOT), '--headless', '--no-header', '--path', str(ROOT), '--script', 'tools/layer_kit.gd', '--',
                           *map(str, args)], check=False).returncode


def empty(out):
    """A folder for our own pages. It must not be one with anybody's art in it."""
    out = out.resolve()
    out.mkdir(parents=True, exist_ok=True)
    strangers = [item.name for item in out.iterdir() if not re.fullmatch(r'(layer|combination)-.*\.png|report\.json|index\.html', item.name)]
    if strangers:
        raise SystemExit(f'{out} has other things in it ({strangers[0]}); choose an empty folder for the pages.')
    for item in out.iterdir():
        item.unlink()
    return out


def approve(kit_path, folder, files, date, words):
    if not words.strip() or not re.fullmatch(r'\d{4}-\d\d-\d\d', date):
        raise SystemExit('An approval needs its date and the words it was given in.')
    kit = json.loads(kit_path.read_text(encoding='utf-8'))
    entries = {entry['file']: entry for entry in kit['layers']}
    unknown = [name for name in files if name not in entries]
    if unknown:
        raise SystemExit(f'Not in the kit: {", ".join(unknown)}')
    for name in files:
        entries[name]['approval'] = {'date': date, 'words': words.strip(),
                                     'sha256': hashlib.sha256((folder / name).read_bytes()).hexdigest()}
    kit_path.write_text(json.dumps(kit, ensure_ascii=False, indent=2) + '\n', encoding='utf-8', newline='\n')
    print(f'{len(files)} written down.')
    return 0


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    commands = parser.add_subparsers(dest='command', required=True)
    part = commands.add_parser('check')
    part.add_argument('folder', type=Path)
    part.add_argument('--kit', type=Path, help='default: kit.json in the folder')
    part.add_argument('--out', type=Path, default=PAGES)
    part = commands.add_parser('scene')
    part.add_argument('scene')
    part.add_argument('--out', type=Path, default=PAGES)
    part = commands.add_parser('new')
    part.add_argument('scene')
    part.add_argument('kit', type=Path)
    part = commands.add_parser('approve')
    part.add_argument('kit', type=Path)
    part.add_argument('folder', type=Path)
    part.add_argument('files', nargs='+')
    part.add_argument('--date', required=True)
    part.add_argument('--words', required=True)
    args = parser.parse_args()
    if args.command == 'new':
        return run('new', args.scene, args.kit.resolve().as_posix())
    if args.command == 'approve':
        return approve(args.kit, args.folder, args.files, args.date, args.words)
    if args.command == 'scene':
        return run('scene', args.scene, empty(args.out).as_posix())
    kit = (args.kit or args.folder / 'kit.json').resolve()
    if not kit.is_file():
        raise SystemExit(f'There is no kit at {kit}.')
    return run('check', args.folder.resolve().as_posix(), kit.as_posix(), empty(args.out).as_posix())


if __name__ == '__main__':
    sys.exit(main())
