"""Host-only: tools/preflight.py stops what it exists to stop. No Godot, no ADB."""
from pathlib import Path
import sys
import tempfile
import unittest
import zipfile
from types import SimpleNamespace
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]/'tools'))
import preflight

GOOD_IMPORT = '''[remap]
importer="texture"
type="CompressedTexture2D"
path="res://.godot/imported/moon.png-1.ctex"
[deps]
source_file="res://assets/moon.png"
[params]
compress/mode=0
mipmaps/generate=false
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
detect_3d/compress_to=1
'''


class PreflightTests(unittest.TestCase):
    def setUp(self):
        self.folder = tempfile.TemporaryDirectory()
        self.root = Path(self.folder.name)
        self.addCleanup(self.folder.cleanup)
        self.put('assets/moon.png', 'x')
        self.put('assets/moon.png.import', GOOD_IMPORT)
        self.put('content/catalog.json', '{"art": "res://assets/moon.png"}')
        self.put('export_presets.cfg', '[preset.0]\nname="Android"\nexclude_filter="docs/*,tests/*,tools/*,assets/old/*"\ninclude_filter="content/*.json"\n')

    def put(self, name, text):
        path = self.root/name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding='utf-8')

    def names(self):
        return [path.relative_to(self.root).as_posix() for path in self.root.rglob('*') if path.is_file()]

    def references(self, names=None, excluded=()):
        report = preflight.Report()
        preflight.check_references(report, self.root, names or self.names(), excluded)
        return report.errors

    def test_playtest_30_art_on_disk_but_not_in_git(self):
        self.assertEqual(self.references(), [])
        tracked = [name for name in self.names() if not name.startswith('assets/moon')]
        self.assertEqual(len(self.references(tracked)), 1)
        self.assertIn('not in Git', self.references(tracked)[0])

    def test_missing_miscapitalised_and_left_out_files(self):
        self.put('content/catalog.json', '{"a": "res://assets/sun.png"}')
        self.assertIn('not there', self.references()[0])
        self.put('content/catalog.json', '{"a": "res://assets/Moon.png"}')
        self.assertIn('capitals', self.references()[0])
        self.put('content/catalog.json', '{"a": "res://assets/moon.png"}')
        self.assertIn('leaves out', self.references(excluded=['assets/*'])[0])

    def imports(self):
        report = preflight.Report()
        preflight.check_imports(report, self.root, self.names())
        return report.errors

    def test_import_settings(self):
        self.assertEqual(self.imports(), [])
        for before, after, word in [('compress/mode=0', 'compress/mode=2', 'compress/mode'), ('generate=false', 'generate=true', 'mipmaps'), ('assets/moon.png"', 'assets/sun.png"', 'another file')]:
            self.put('assets/moon.png.import', GOOD_IMPORT.replace(before, after))
            self.assertIn(word, self.imports()[0])
        (self.root/'assets/moon.png.import').unlink()
        self.assertIn('no import settings', self.imports()[0])
        self.put('assets/moon.png.import', GOOD_IMPORT)
        (self.root/'assets/moon.png').unlink()
        self.assertIn('no file beside it', self.imports()[0])

    def test_a_workbench_picture_is_smoothed(self):
        folder = 'assets/tales/hex_workbench/'
        self.put(folder + 'moss.png', 'png')
        settings = GOOD_IMPORT.replace('assets/moon.png', folder + 'moss.png')
        self.put(folder + 'moss.png.import', settings)
        self.assertIn('mipmaps', self.imports()[0])
        self.put(folder + 'moss.png.import', settings.replace('generate=false', 'generate=true'))
        self.assertEqual(self.imports(), [])

    def test_a_dye_mask_is_never_recompressed(self):
        self.put('content/keeper_portraits.json', '{"parts": [{"layers": [{"dye_masks": {"split": "res://assets/moon.png"}}]}]}')
        self.assertIn('dye mask', self.imports()[0])
        self.put('assets/moon.png.import', GOOD_IMPORT.replace('detect_3d/compress_to=1', 'detect_3d/compress_to=0'))
        self.assertEqual(self.imports(), [])

    def test_identity(self):
        text = (preflight.ROOT/'export_presets.cfg').read_text(encoding='utf-8-sig')
        for before, after in [('', ''), ('"org.moonburrow.sanctuary"', '"org.moonburrow.other"'), ('permissions/internet=false', 'permissions/internet=true'), ('user_data_backup/allow=false', 'user_data_backup/allow=true')]:
            report = preflight.Report()
            preflight.check_identity(report, preflight.ROOT, text.replace(before, after, 1) if before else text)
            self.assertEqual(bool(report.errors), bool(before), report.errors)

    def test_private_things_stop_the_build(self):
        self.put('content/personalization.json', '{"recipient": "", "secret_familiar": {"enabled": false}}')
        report = preflight.Report()
        preflight.check_private(report, self.root, self.names())
        self.assertEqual(report.errors, [])
        self.put('content/personalization.json', '{"recipient": "Somebody", "secret_familiar": {"enabled": true}}')
        self.put('content/key.p12', '')
        report = preflight.Report()
        preflight.check_private(report, self.root, self.names())
        self.assertEqual(len(report.errors), 3)
        self.assertNotIn('Somebody', ' '.join(report.errors))

    def package(self, files):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder)/'game.apk'
            with zipfile.ZipFile(path, 'w') as package:
                for name, text in files.items():
                    package.writestr(name, text)
            with patch('builtins.print') as printed:
                code = preflight.apk(SimpleNamespace(file=path, stage=self.root))
            return code, ' '.join(str(call) for call in printed.call_args_list)

    def test_package_matches_its_sources(self):
        whole = {'assets/content/catalog.json': (self.root/'content/catalog.json').read_text(), 'assets/assets/moon.png.import': 'x', 'assets/.godot/imported/moon.png-1.ctex': 'x'}
        self.assertEqual(self.package(whole)[0], 0)
        for name in whole:
            self.assertEqual(self.package({key: value for key, value in whole.items() if key != name})[0], 1)
        self.assertEqual(self.package({**whole, 'assets/tests/secret_test.gd': ''})[0], 1)
        self.assertEqual(self.package({**whole, 'assets/content/catalog.json': '{}'})[0], 1)

    def test_a_pass_covers_only_the_game_it_was_given_for(self):
        with tempfile.TemporaryDirectory() as folder, patch.object(preflight, 'STAMP', Path(folder)/'stamp.json'):
            self.assertFalse(preflight.stamped())
            with patch.object(preflight, 'fingerprint', return_value='one'):
                preflight.STAMP.write_text('{"fingerprint": "one"}')
                self.assertTrue(preflight.stamped())
            with patch.object(preflight, 'fingerprint', return_value='two'):
                self.assertFalse(preflight.stamped())


if __name__ == '__main__':
    unittest.main()
