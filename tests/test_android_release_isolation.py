"""Host-only package-boundary, oracle and staging safety; no ADB/signing access."""
import json
import base64
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]/'tools'))
import android_device_qa as transport
import android_release_qa as release
import stage_android_release_qa as staging


class IsolationTests(unittest.TestCase):
    def test_chunk_transport_reassembles_unicode_and_rejects_incomplete_or_conflict(self):
        event = dict(has_save=True, engine_debug=False, semantic_sha256='a'*64, byte_sha256='b'*64,
                     ui=[dict(text='Keeper’s ☾ '+('layer '*400))])
        encoded = base64.b64encode(json.dumps(event, ensure_ascii=False).encode()).decode()
        pieces = [encoded[i:i+700] for i in range(0, len(encoded), 700)]
        lines = ['I godot: MOONBURROW_QA_CHUNK 1 %d %d %s' % (i, len(pieces), p) for i, p in enumerate(pieces)]
        self.assertEqual(release.oracle_from_log('\n'.join(lines)), event)
        self.assertIsNone(release.oracle_from_log('\n'.join(lines[:-1])))
        with self.assertRaises(RuntimeError):
            release.oracle_from_log('\n'.join([lines[0], lines[0][:-1]+'x']))

    def test_qa16_truncated_ui_retains_only_complete_save_hash_prefix(self):
        prefix = dict(has_save=True, engine_debug=False, semantic_sha256='a'*64, byte_sha256='b'*64)
        line = 'MOONBURROW_QA_ORACLE '+json.dumps(prefix, separators=(',', ':'))[:-1]+',"ui":[{"name":"cut'
        parsed = release.oracle_from_log(line)
        self.assertEqual(parsed['byte_sha256'], prefix['byte_sha256'])
        self.assertTrue(parsed['ui_truncated'])
        self.assertNotIn('ui', parsed)
        self.assertNotIn('version', parsed)

    def test_migration_requires_explicit_flag_legacy_projection_and_exact_backup(self):
        before = dict(has_save=True, version=1, semantic_sha256='a'*64, byte_sha256='b'*64)
        after = dict(has_save=True, version=2, semantic_sha256='c'*64, byte_sha256='d'*64,
                     legacy_semantic_sha256='a'*64, v1_original_byte_sha256='b'*64)
        self.assertEqual(release.verify_update(before, after, True), 'v1_migration_with_exact_original')
        with self.assertRaises(RuntimeError): release.verify_update(before, after)
        for field, value in [('version', 3), ('legacy_semantic_sha256', 'c'*64),
                             ('v1_original_byte_sha256', None), ('has_save', False)]:
            changed = dict(after, **{field: value})
            with self.subTest(field=field), self.assertRaises(RuntimeError):
                release.verify_update(before, changed, True)
        self.assertEqual(release.verify_update(before, before), 'exact_hashes')

    def device(self, package):
        device = object.__new__(transport.Device)
        device.package = package
        device.serial = 'host-only-fixture'
        return device

    def test_unrelated_package_refused_before_adb(self):
        with patch.object(transport, 'host', side_effect=AssertionError('ADB contacted')):
            with self.assertRaisesRegex(RuntimeError, 'Only the main'):
                transport.Device(package='org.unrelated.app')

    def test_main_guard_rejects_qa_prefix_collision(self):
        device = self.device(transport.PACKAGE)
        for package in [transport.QA_PACKAGE, 'org.unrelated.'+transport.PACKAGE]:
            activity = 'topResumedActivity: ActivityRecord{ '+package+'/com.godot.game.GodotApp }'
            with patch.object(device, 'shell', return_value=activity):
                with self.assertRaisesRegex(RuntimeError, 'not foreground'):
                    device.foreground()

    def test_qa_guard_rejects_main_activity(self):
        device = self.device(transport.QA_PACKAGE)
        activity = 'mResumedActivity: ActivityRecord{ '+transport.PACKAGE+'/com.godot.game.GodotApp }'
        with patch.object(device, 'shell', return_value=activity):
            with self.assertRaisesRegex(RuntimeError, 'not foreground'):
                device.foreground()

    def test_exact_qa_activity_accepts_unlocked_policy(self):
        device = self.device(transport.QA_PACKAGE)
        activity = 'mResumedActivity: ActivityRecord{ '+transport.QA_PACKAGE+'/com.godot.game.GodotApp }'
        with patch.object(device, 'shell', side_effect=[activity, 'showing=false\ninputRestricted=false']):
            device.foreground()

    def test_exact_activity_still_rejects_keyguard(self):
        device = self.device(transport.QA_PACKAGE)
        activity = 'mResumedActivity: ActivityRecord{ '+transport.QA_PACKAGE+'/com.godot.game.GodotApp }'
        with patch.object(device, 'shell', side_effect=[activity, 'showing=true']):
            with self.assertRaisesRegex(RuntimeError, 'keyguard'):
                device.foreground()

    def test_release_save_cannot_use_run_as(self):
        device = self.device(transport.QA_PACKAGE)
        with patch.object(device, 'shell', side_effect=AssertionError('run-as attempted')):
            with self.assertRaisesRegex(RuntimeError, 'test-only save oracle'):
                device.save_bytes()

    def test_installed_presence_is_exact_with_main_and_qa_both_returned(self):
        device = self.device(transport.PACKAGE)
        for packages, expected in [([transport.PACKAGE, transport.QA_PACKAGE], True),
                ([transport.QA_PACKAGE], False), ([transport.PACKAGE+'.other'], False), ([], False)]:
            reply = '\n'.join('package:'+p for p in packages)
            with patch.object(device, 'shell', return_value=reply):
                self.assertEqual(device.installed(), expected)

    def test_oracle_empty_start_and_complete_hash(self):
        start = {'has_save': False, 'engine_debug': False}
        complete = dict(start, has_save=True, semantic_sha256='a'*64, byte_sha256='b'*64)
        log = '\n'.join('I godot: MOONBURROW_QA_ORACLE '+json.dumps(e) for e in [start, complete])
        self.assertEqual(release.oracle_from_log(log), complete)
        self.assertIsNone(release.oracle_from_log('I godot: unrelated fixture line'))

    def test_oracle_rejects_debug_missing_hash_and_malformed_state(self):
        for event in [{'has_save': False, 'engine_debug': True},
                {'has_save': True, 'engine_debug': False},
                {'has_save': 'yes', 'engine_debug': False}, []]:
            with self.subTest(event=event), self.assertRaises(RuntimeError):
                release.oracle_from_log('MOONBURROW_QA_ORACLE '+json.dumps(event))

    def test_fatal_or_script_error_never_passes(self):
        for marker in ['SCRIPT ERROR:', 'FATAL EXCEPTION', 'Fatal signal', 'E godot: ERROR:']:
            with self.assertRaises(RuntimeError): release.oracle_from_log(marker)

    def test_main_save_change_refuses_further_actions(self):
        qa = object.__new__(release.ReleaseQA)
        qa.original = b'original'
        class Main:
            def save_bytes(self): return b'changed'
        qa.main = Main()
        with self.assertRaisesRegex(RuntimeError, 'Main save bytes changed'):
            qa.guard_main()

    def test_installer_rejects_main_and_debuggable_packages_before_device_action(self):
        for badging in ["package: name='"+transport.PACKAGE+"'", "package: name='"+transport.QA_PACKAGE+"'\napplication-debuggable"]:
            qa = object.__new__(release.ReleaseQA)
            with patch.object(release.subprocess, 'check_output', return_value=badging):
                with self.assertRaisesRegex(RuntimeError, 'Refusing anything'):
                    qa.install(Path('host-only.apk'))

    def test_installer_rejects_foreign_certificate_before_device_action(self):
        qa = object.__new__(release.ReleaseQA)
        badging = "package: name='"+transport.QA_PACKAGE+"'\nuses-permission: name='android.permission.VIBRATE'"
        with patch.object(release.subprocess, 'check_output', side_effect=[badging, 'certificate SHA-256 digest: '+'a'*64]):
            with self.assertRaisesRegex(RuntimeError, 'different permanent identity'):
                qa.install(Path('host-only.apk'))

    def test_installer_rejects_incomplete_signature_schemes(self):
        qa = object.__new__(release.ReleaseQA)
        badging = "package: name='"+transport.QA_PACKAGE+"'\nuses-permission: name='android.permission.VIBRATE'"
        audit = 'certificate SHA-256 digest: '+release.PERMANENT_CERT+'\nVerified using v2 scheme (fixture): true'
        with patch.object(release.subprocess, 'check_output', side_effect=[badging, audit]):
            with self.assertRaisesRegex(RuntimeError, 'v2 and v3'):
                qa.install(Path('host-only.apk'))

    def test_stage_outside_ignored_area_refused(self):
        with patch.object(staging.subprocess, 'check_output', side_effect=AssertionError('Git invoked')):
            with self.assertRaises(ValueError): staging.stage(staging.ROOT/'unsafe-qa-stage', 13)

    def test_invalid_version_refused(self):
        for code in [True, 0, 2_000_000_001]:
            with self.assertRaises(ValueError): staging.stage(staging.ROOT/'.tools/not-created-by-test', code)

    def test_stage_preserves_sources_and_contains_only_isolated_preset(self):
        with tempfile.TemporaryDirectory(dir=staging.ROOT/'.tools', prefix='host-isolation-test-') as temp:
            root = Path(temp).resolve()
            self.assertTrue(root.is_relative_to(staging.ROOT/'.tools'))
            (root/'tests').mkdir(); (root/'assets').mkdir()
            (root/'tests/android_release_qa_entry.gd').write_text('extends Control\n')
            (root/'assets/example.svg').write_text('<svg/>')
            project = 'run/main_scene="res://scenes/main.tscn"\n'
            preset = '''[preset.0]
name="Android"
custom_features=""
[preset.0.options]
version/code=13
version/name="0.1.12"
package/unique_name="org.moonburrow.sanctuary"
package/name="Moonburrow"
[preset.1]
name="Must not be exported"
'''
            (root/'project.godot').write_text(project)
            (root/'export_presets.cfg').write_text(preset)
            def git(args, **kwargs):
                return 'fixture-head\n' if kwargs.get('text') else b'project.godot\0export_presets.cfg\0assets/example.svg\0'
            with patch.object(staging, 'ROOT', root), patch.object(staging.subprocess, 'check_output', side_effect=git):
                output = root/'.tools/stage'
                result = staging.stage(output, 14)
                self.assertEqual(result['package'], transport.QA_PACKAGE)
                self.assertEqual(result['version_name'], '0.1.12')
                self.assertEqual((root/'project.godot').read_text(), project)
                self.assertEqual((root/'export_presets.cfg').read_text(), preset)
                modified = (output/'export_presets.cfg').read_text()
                self.assertIn('version/code=14', modified)
                self.assertIn('custom_features="moonburrow_qa"', modified)
                self.assertNotIn('[preset.1]', modified)
                self.assertNotIn('package/unique_name="'+transport.PACKAGE+'"', modified)
                self.assertEqual((output/'assets/example.svg').read_text(), '<svg/>')
                self.assertFalse((output/'tests').exists())
                with self.assertRaises(ValueError): staging.stage(output, 14)
                auto = staging.stage(root/'.tools/stage-auto')
                self.assertEqual(auto['version_code'], 13)
                self.assertEqual(auto['version_name'], '0.1.12')
                (root/'assets/private.p12').write_bytes(b'synthetic-not-a-real-key')
                with patch.object(staging.subprocess, 'check_output', return_value=b'project.godot\0assets/private.p12\0'):
                    with self.assertRaisesRegex(RuntimeError, 'private signing material'):
                        staging.stage(root/'.tools/rejected-credentials', 14)
                self.assertFalse((root/'.tools/rejected-credentials/assets/private.p12').exists())


    def test_playtest_stage_is_its_own_package_with_seeded_established_save(self):
        with tempfile.TemporaryDirectory(dir=staging.ROOT/'.tools', prefix='host-playtest-test-') as temp:
            root = Path(temp).resolve()
            (root/'tests/fixtures').mkdir(parents=True)
            (root/'tests/android_playtest_entry.gd').write_text('extends Control\n')
            (root/'tests/fixtures/android_complete_v1.json').write_text('{"version": 1.0}')
            (root/'tests/fixtures/keepers_before_painted.json').write_text('{"version": 2.0}')
            project = 'run/main_scene="res://scenes/main.tscn"\n'
            preset = '''[preset.0]
name="Android"
custom_features=""
include_filter="content/*.json,assets/x.txt"
exclude_filter="tests/*,assets/keepers/pilot-v3/*,content/keeper_portraits_painted.json"
[preset.0.options]
version/code=17
version/name="0.3.0"
package/unique_name="org.moonburrow.sanctuary"
package/name="Moonburrow"
[preset.1]
name="Other"
'''
            (root/'project.godot').write_text(project)
            (root/'export_presets.cfg').write_text(preset)
            def git(args, **kwargs):
                return 'fixture-head\n' if kwargs.get('text') else b'project.godot\0export_presets.cfg\0'
            with patch.object(staging, 'ROOT', root), patch.object(staging.subprocess, 'check_output', side_effect=git):
                output = root/'.tools/stage-playtest'
                result = staging.stage(output, None, 'playtest')
                self.assertEqual(result['package'], 'org.moonburrow.sanctuary.playtest')
                self.assertNotIn(result['package'], [transport.PACKAGE, transport.QA_PACKAGE])
                modified = (output/'export_presets.cfg').read_text()
                self.assertIn('package/unique_name="org.moonburrow.sanctuary.playtest"', modified)
                self.assertIn('custom_features="moonburrow_playtest"', modified)
                self.assertIn('include_filter="content/*.json,playtest_runtime/*.json,', modified)
                self.assertIn('res://playtest_runtime/entry.tscn', (output/'project.godot').read_text())
                self.assertEqual((output/'playtest_runtime/established.json').read_text(), '{"version": 1.0}')
                # The provisional painted Atelier reaches this package alone.
                self.assertIn('exclude_filter="tests/*"', modified)
                self.assertEqual((output/'playtest_runtime/earlier_keepers.json').read_text(), '{"version": 2.0}')
                (root/'tests/android_release_qa_entry.gd').write_text('extends Control\n')
                staging.stage(root/'.tools/stage-qa', 18, 'qa')
                self.assertIn('assets/keepers/pilot-v3/*,content/keeper_portraits_painted.json', (root/'.tools/stage-qa/export_presets.cfg').read_text())
                self.assertFalse((output/'qa_runtime').exists())
                self.assertEqual((root/'export_presets.cfg').read_text(), preset)


if __name__ == '__main__':
    unittest.main()
