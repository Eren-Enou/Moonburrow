"""Copy tracked production inputs into a new ignored, isolated release-QA project.

Never edits the production project/presets. Adds only a QA entry scene and
read-only committed-save reporter, then fixes package, label, feature and code.
No signing secrets, builds, caches, personal source docs or test fixtures copied.
"""
from pathlib import Path
import argparse
import hashlib
import json
import re
import subprocess

ROOT = Path(__file__).resolve().parents[1]
# The provisional painted Atelier (tools/build_painted_candidate.py): left out
# of every export of the game, and let back in only here, for the playtest.
PAINTED = ',assets/keepers/pilot-v3/*,content/keeper_portraits_painted.json'
QA_PACKAGE = 'org.moonburrow.sanctuary.qa'
PLAYTEST_PACKAGE = 'org.moonburrow.sanctuary.playtest'
# Each variant is its own Android package (own app data), so neither can see
# or change the main app's save, nor each other's.
VARIANTS = {
    'qa': {'package': QA_PACKAGE, 'preset': 'Android Physical QA', 'label': 'Moonburrow QA',
        'feature': 'moonburrow_qa', 'folder': 'qa_runtime', 'entry': 'tests/android_release_qa_entry.gd',
        'node': 'MoonburrowReleaseQA', 'seed': None, 'painted': None,
        'scope': 'Isolated non-debuggable release engine with read-only test oracle; not the shipping package'},
    'playtest': {'package': PLAYTEST_PACKAGE, 'preset': 'Android Playtest', 'label': 'Moonburrow Playtest',
        'feature': 'moonburrow_playtest', 'folder': 'playtest_runtime', 'entry': 'tests/android_playtest_entry.gd',
        'node': 'MoonburrowPlaytest', 'seed': 'tests/fixtures/android_complete_v1.json',
        'painted': 'tests/fixtures/keepers_before_painted.json',
        'scope': 'Isolated human playtest package: fresh-start and established sanctuaries with their own saves; not the shipping package'},
}


def replace_once(text, before, after):
    if text.count(before) != 1:
        raise RuntimeError('Expected exactly one staging field: '+before)
    return text.replace(before, after)


def stage(output, version_code=None, variant='qa'):
    config = VARIANTS[variant]
    output = output.resolve()
    if not output.is_relative_to(ROOT/'.tools') or not output.is_relative_to(ROOT):
        raise ValueError('QA stage must be a new directory within this repository .tools')
    if output.exists():
        raise ValueError('Refusing to overwrite an existing QA stage')
    if version_code is not None and (type(version_code) is not int or not 1 <= version_code <= 2_000_000_000):
        raise ValueError('Invalid QA Android version code')
    names = subprocess.check_output(['git', 'ls-files', '-z', '--',
        'assets', 'content', 'scenes', 'scripts', 'project.godot', 'export_presets.cfg',
        'THIRD_PARTY_NOTICES.txt'], cwd=ROOT).decode('utf-8').split('\0')
    paths = [Path(name) for name in names if name]
    if not paths or not Path('project.godot') in paths:
        raise RuntimeError('Tracked production source set is missing')
    output.mkdir(parents=True, exist_ok=False)
    inputs = {}
    for relative in paths:
        if relative.suffix.lower() in {'.p12', '.pfx', '.jks', '.keystore', '.dpapi', '.key'} or relative.name == 'export_credentials.cfg':
            raise RuntimeError('Refusing private signing material in tracked staging inputs')
        source = ROOT/relative
        if not source.resolve().is_relative_to(ROOT) or not source.is_file():
            raise RuntimeError('Production source escapes workspace or is missing: '+str(relative))
        data = source.read_bytes()
        destination = output/relative
        destination.parent.mkdir(parents=True, exist_ok=True)
        destination.write_bytes(data)
        inputs[relative.as_posix()] = hashlib.sha256(data).hexdigest()
    project = (output/'project.godot').read_text(encoding='utf-8-sig')
    project = replace_once(project, 'run/main_scene="res://scenes/main.tscn"',
        'run/main_scene="res://%s/entry.tscn"' % config['folder'])
    (output/'project.godot').write_bytes(project.encode('utf-8'))
    presets = (output/'export_presets.cfg').read_text(encoding='utf-8-sig').split('[preset.1]')[0]
    source_code = re.search(r'(?m)^version/code=(\d+)$', presets)
    source_name = re.search(r'(?m)^version/name="([^"\n]+)"$', presets)
    if not source_code or not source_name:
        raise RuntimeError('Production Android version metadata is missing')
    if version_code is None:
        version_code = int(source_code[1])
    version_name = source_name[1]
    for before, after in [('name="Android"', 'name="%s"' % config['preset']),
        ('custom_features=""', 'custom_features="%s"' % config['feature']),
        ('package/unique_name="org.moonburrow.sanctuary"', 'package/unique_name="'+config['package']+'"'),
        ('package/name="Moonburrow"', 'package/name="%s"' % config['label'])]:
        presets = replace_once(presets, before, after)
    if config['seed']:
        presets = replace_once(presets, 'include_filter="content/*.json,', 'include_filter="content/*.json,%s/*.json,' % config['folder'])
    # Since the painted Atelier became the live game (Dec 24) the game ships its
    # art itself and nothing is left to lift; earlier presets still have it.
    if config['painted'] and PAINTED in presets:
        presets = replace_once(presets, PAINTED, '')
    presets, replacements = re.subn(r'(?m)^version/code=\d+$', 'version/code='+str(version_code), presets)
    if replacements != 1:
        raise RuntimeError('Expected one QA export version code')
    (output/'export_presets.cfg').write_bytes(presets.encode('utf-8'))
    runtime = output/config['folder']; runtime.mkdir()
    entry = ROOT/config['entry']
    runtime.joinpath('entry.gd').write_bytes(entry.read_bytes())
    if config['seed']:
        runtime.joinpath('established.json').write_bytes((ROOT/config['seed']).read_bytes())
    if config['painted']:
        runtime.joinpath('earlier_keepers.json').write_bytes((ROOT/config['painted']).read_bytes())
    scene = '\n'.join(['[gd_scene load_steps=2 format=3]',
        '[ext_resource type="Script" path="res://%s/entry.gd" id="1"]' % config['folder'],
        '[node name="%s" type="Control"]' % config['node'],
        'layout_mode = 3', 'anchors_preset = 15', 'anchor_right = 1.0', 'anchor_bottom = 1.0',
        'grow_horizontal = 2', 'grow_vertical = 2', 'script = ExtResource("1")', ''])
    runtime.joinpath('entry.tscn').write_bytes(scene.encode('utf-8'))
    manifest = {'package': config['package'], 'variant': variant, 'version_code': version_code, 'version_name': version_name,
        'source_head': subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT, text=True).strip(),
        'production_input_sha256': inputs, 'qa_entry_sha256': hashlib.sha256(entry.read_bytes()).hexdigest(),
        'scope': config['scope']}
    with (output.parent/(output.name+'-source.json')).open('x', encoding='utf-8', newline='\n') as stream:
        stream.write(json.dumps(manifest, indent=2)+'\n')
    return {'project': str(output), 'package': config['package'], 'variant': variant, 'version_code': version_code, 'version_name': version_name,
        'source_files': len(inputs)}


def main():
    from agent_session import assert_active
    assert_active()
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', required=True, type=Path)
    parser.add_argument('--version-code', type=int, help='Override QA update code; defaults to production Android code')
    parser.add_argument('--variant', choices=sorted(VARIANTS), default='qa')
    args = parser.parse_args()
    print(json.dumps(stage(args.output, args.version_code, args.variant)))


if __name__ == '__main__':
    main()
