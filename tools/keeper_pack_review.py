"""One-command validation and contact sheets for a Keeper component pack.

Run under the agent lease, from the repo root (headless, no window, no audio):
    python tools/agent_session.py run --agent codex -- python tools/keeper_pack_review.py \
        content/keeper_portraits_v3_pilot.json docs/art-review/keeper-pilot-v3

Steps:
  1. Import, cap the pack's layer imports at 512 px, then re-import.
  2. Run the component-pack contract on the pack: frame, alpha, grayscale
     recolor layers, catalog rules, import caps, manifest hashes, and the
     replacement report against the live catalog.
  3. Render contact sheets into OUT_DIR:
     - looks.png: full-size review looks (512×640 cells);
     - thumbnails.png: Sketchbook size (128×160);
     - room.png: in the burrow sanctuary frame;
     - expressions.png (if the pack has expression_looks);
     - bases.png;
     - slot-<slot>.png: one component study per slot with more than one part.
  4. Write review.json with SHA-256 hashes of the catalog, its layers and the
     sheets.

It exits non-zero on any failed check, so it is safe to run from automation.
"""
from pathlib import Path
import hashlib
import json
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
GODOT_RELATIVE = '.tools/godot/Godot_v4.5.2-stable_win64_console.exe'


def find_godot():
    # A linked worktree has no untracked .tools; fall back to the main checkout.
    if (ROOT / GODOT_RELATIVE).exists():
        return ROOT / GODOT_RELATIVE
    common = subprocess.check_output(['git', 'rev-parse', '--path-format=absolute', '--git-common-dir'], cwd=ROOT, text=True).strip()
    return Path(common).parent / GODOT_RELATIVE


GODOT = find_godot()
ROOM = 'res://assets/environments/burrow-painted-v2.png'


def godot(*args, check=True):
    command = [str(GODOT), '--headless', '--audio-driver', 'Dummy', '--path', str(ROOT), *args]
    result = subprocess.run(command, cwd=ROOT, capture_output=True, text=True, timeout=900)
    output = result.stdout + result.stderr
    if check and (result.returncode != 0 or 'SCRIPT ERROR' in output):
        print(output[-4000:])
        raise SystemExit(f'Godot step failed: {" ".join(args[:4])}')
    return output


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def main():
    if len(sys.argv) < 3:
        raise SystemExit(__doc__)
    catalog = (ROOT / sys.argv[1]).resolve()
    catalog.relative_to(ROOT)
    out = (ROOT / sys.argv[2]).resolve()
    out.relative_to(ROOT)
    out.mkdir(parents=True, exist_ok=True)
    res = 'res://' + catalog.relative_to(ROOT).as_posix()
    data = json.loads(catalog.read_text(encoding='utf-8'))
    folders = sorted({Path(layer['art'].removeprefix('res://')).parent.as_posix()
                      for section in ('bases', 'parts') for item in data[section] for layer in item['layers']})

    godot('--editor', '--import', check=False)
    for folder in folders:
        subprocess.run([sys.executable, str(ROOT / 'tools/set_import_cap.py'), folder], cwd=ROOT, check=True)
    godot('--editor', '--import', check=False)

    report = godot('--script', 'tests/keeper_component_pack_test.gd', '--', res)
    print('\n'.join(line for line in report.splitlines() if 'pack ' in line or 'gaps' in line or 'FAIL' in line or 'KEEPER COMP' in line))

    sheets = {}

    def render(name, scale, columns, *extra):
        target = out / name
        godot('--script', 'tools/keeper_review_raster.gd', '--', str(target), str(scale), str(columns), f'catalog={res}', *extra)
        sheets[name] = sha(target)
        print('sheet', target.relative_to(ROOT).as_posix())

    render('looks.png', 1.0, 4)
    render('thumbnails.png', 0.25, 6)
    render('room.png', 0.5, 4, f'room={ROOM}')
    if data.get('expression_looks'):
        render('expressions.png', 0.5, 6, 'section=expression_looks')
    if len(data['bases']) > 1:
        render('bases.png', 0.5, 4, 'section=bases')
    counts = {}
    for part in data['parts']:
        counts[part['slot']] = counts.get(part['slot'], 0) + 1
    for slot, count in sorted(counts.items()):
        if count > 1 and slot != 'background':
            render(f'slot-{slot}.png', 0.3, 6, f'section=slot:{slot}')

    layers = sorted({layer['art'] for section in ('bases', 'parts') for item in data[section] for layer in item['layers']})
    review = {
        'catalog': res,
        'catalog_sha256': sha(catalog),
        'provenance': data.get('provenance', ''),
        'layers': {path: sha(ROOT / path.removeprefix('res://')) for path in layers},
        'sheets': sheets,
        'note': 'Review evidence only: headless software composite, not device proof; approval is recorded separately.',
    }
    (out / 'review.json').write_text(json.dumps(review, indent=2) + '\n', encoding='utf-8', newline='\n')
    print(f'KEEPER PACK REVIEW: {len(layers)} layers, {len(sheets)} sheets -> {out.relative_to(ROOT).as_posix()}')


if __name__ == '__main__':
    main()
