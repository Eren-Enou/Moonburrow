"""Review a Familiar Tale without playing up to it.

    python tools/tale_preview.py list
    python tools/tale_preview.py report [TALE]
    python tools/tale_preview.py script TALE [--out FILE.md]
    python tools/tale_preview.py read TALE [--home alone | button,hex] [--done hex_spell]
                                     [--answers treat=dreamcap_tea] [--stage the_table]
    python tools/tale_preview.py open [TALE] [--stage the_table] [--home ...] [--done ...]
    python tools/tale_preview.py shots [TALE] [--phone moto-g] [--out DIR]
    python tools/tale_preview.py frames [--out DIR] [--art DIR]

list    every tale, its parts, its questions and the names of their answers
report  everything a machine can find wrong or worth a look, with the art still missing
script  the whole tale on paper: every line with its condition, and every answer
read    one telling, start to end, with the answers and household you choose
open    a window (for a person at the desk): choose a tale, where it begins, who lives
        here and what has been told; every screen is the game's own
shots   a picture of every part, answer, memory and arrangement, with no window shown
frames  how each thing an experiment does looks from its first moment on, asked each way;
        --art tries painted files from a folder, and measures them, without changing the game

Add --draft FILE.json to any of them to review a tale that is not in the game yet
({"tales": [...], "scenes": [...]}). Nothing here can touch a real save.
When an agent works in this folder, put the command behind
`python tools/agent_session.py run --agent NAME -- `.
"""
import argparse
from pathlib import Path
import subprocess
import sys

from viewport_review import GODOT, PHONES, ROOT, run_hidden


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('command', choices=['list', 'report', 'script', 'read', 'open', 'shots', 'frames'])
    parser.add_argument('tale', nargs='?', default='')
    for name in ('home', 'done', 'answers', 'stage', 'draft'):
        parser.add_argument('--' + name)
    parser.add_argument('--out', type=Path)
    parser.add_argument('--art', type=Path, help='frames: a folder of painted files to try')
    parser.add_argument('--phone', default='moto-g', help='one of %s, or WIDTHxHEIGHT' % ', '.join(PHONES))
    parser.add_argument('--seconds', type=int, default=600)
    args = parser.parse_args()
    asked = [args.command] + ([args.tale] if args.tale else [])
    for name in ('home', 'done', 'answers', 'stage'):
        if getattr(args, name):
            asked += ['--' + name, getattr(args, name)]
    if args.draft:
        asked += ['--draft', Path(args.draft).resolve().as_posix()]
    script = ['--script', 'tools/tale_preview.gd', '--']
    if args.command == 'open':
        return subprocess.run([GODOT, '--path', ROOT, '--resolution', '540x1080', *script, *asked], check=False).returncode
    if args.command not in ('shots', 'frames'):
        if args.out:
            asked += ['--out', args.out.resolve().as_posix()]
        return subprocess.run([GODOT, '--headless', '--no-header', '--path', ROOT, *script, *asked], check=False).returncode
    if sys.platform != 'win32':
        raise SystemExit('Pictures are taken on a hidden Windows desktop.')
    size = PHONES.get(args.phone) or tuple(int(part) for part in args.phone.split('x'))
    out = (args.out or ROOT / '.tools/tale-preview' / (args.tale or ('frames' if args.command == 'frames' else 'all'))).resolve()
    out.mkdir(parents=True, exist_ok=True)
    for old in [*out.glob('*.png'), out / 'report.json']:
        old.unlink(missing_ok=True)
    log = out / 'godot.log'
    if args.command == 'frames':
        code = run_hidden([GODOT, '--path', ROOT, '--rendering-driver', 'opengl3', '--audio-driver', 'Dummy', '--resolution', '320x320',
                           '--log-file', log, '--script', 'tools/authoring/workbench_frames.gd', '--', out.as_posix(),
                           *([args.art.resolve().as_posix()] if args.art else [])], args.seconds)
        for line in log.read_text(encoding='utf-8', errors='replace').splitlines():
            if line.startswith(('  ', 'Painted')) or 'to look at' in line or 'ERROR' in line:
                print(line)
        print(f'{len(list(out.glob("*.png")))} sheets in {out}')
        return code
    code = run_hidden([GODOT, '--path', ROOT, '--rendering-driver', 'opengl3', '--audio-driver', 'Dummy', '--resolution', '320x320',
                       '--log-file', log, *script, *asked, '--out', out.as_posix(), '--size', '%dx%d' % size], args.seconds)
    errors = [line for line in log.read_text(encoding='utf-8', errors='replace').splitlines() if 'ERROR' in line] if log.is_file() else ['no log']
    done = (out / 'report.json').is_file()
    print(f'{"finished" if done else "NOT finished"}; {len(list(out.glob("*.png")))} pictures in {out}')
    for line in errors:
        print(line)
    return 0 if code == 0 and done and not errors else 1


if __name__ == '__main__':
    sys.exit(main())
