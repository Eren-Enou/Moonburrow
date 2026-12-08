"""Host-only safety regressions; never contact ADB or a physical device."""
import copy
import json
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]/'tools'))
import android_passive_input_probe as probe


def valid_plan():
    return {'version': '0.1.12', 'screen': [720, 1600],
        'phases': [{'label': 'observed-home', 'taps': [[90, 1515]]}]}


class FakeDevice:
    def __init__(self, screen=(720, 1600), version='0.1.12', mutate=False):
        self.screen = screen
        self.version = version
        self.mutate = mutate
        self.taps = []
        self.reads = 0
        self.captures = 0

    def screen_size(self): return self.screen
    def shell(self, *args):
        assert args[:2] == ('dumpsys', 'package'), 'Unexpected device operation'
        return 'versionName='+self.version
    def foreground(self): pass
    def pid(self): return 123
    def adb(self, *args):
        assert args[:2] == ('logcat', '--pid=123'), 'Log must be scoped to app PID'
        return 'I godot: harmless scoped fixture log'
    def save_bytes(self):
        self.reads += 1
        return json.dumps({'new_familiars': [],
            'dust': 17 if self.mutate and self.reads > 1 else 16}).encode()
    def input(self, kind, point):
        assert kind == 'tap'
        self.taps.append(point)
    def capture(self, path): self.captures += 1


class PassiveProbeSafetyTests(unittest.TestCase):
    def test_valid_observed_plan(self):
        self.assertEqual(probe.validate_plan(valid_plan()), valid_plan())

    def test_invalid_coordinate_types_and_bounds(self):
        for point in [[True, 1], [2.5, 4], [-1, 4], [720, 4], [2, 1600], [2], '90,1515']:
            with self.subTest(point=point):
                plan = valid_plan(); plan['phases'][0]['taps'] = [point]
                with self.assertRaises(ValueError): probe.validate_plan(plan)

    def test_bounded_unique_plain_labels_and_tap_counts(self):
        for label in ['../capture', 'touch;exit', '']:
            plan = valid_plan(); plan['phases'][0]['label'] = label
            with self.assertRaises(ValueError): probe.validate_plan(plan)
        for count in [0, 41]:
            plan = valid_plan(); plan['phases'][0]['taps'] *= count
            with self.assertRaises(ValueError): probe.validate_plan(plan)
        plan = valid_plan(); plan['phases'] *= 2
        with self.assertRaises(ValueError): probe.validate_plan(plan)

    def test_rejects_arbitrary_actions_and_build_commands(self):
        plan = valid_plan(); plan['phases'][0]['shell'] = 'anything'
        with self.assertRaises(ValueError): probe.validate_plan(plan)
        plan = valid_plan(); plan['version'] = '0.1.12;anything'
        with self.assertRaises(ValueError): probe.validate_plan(plan)

    def test_wrong_layout_or_build_never_injects_input(self):
        for device in [FakeDevice(screen=(1080, 2400)), FakeDevice(version='0.1.13')]:
            with tempfile.TemporaryDirectory() as temp:
                with self.assertRaises(RuntimeError):
                    probe.run(valid_plan(), device, Path(temp)/'run', 1, 0)
                self.assertEqual(device.taps, [])
                self.assertEqual(device.reads, 0)

    def test_foreground_refusal_never_reads_or_injects(self):
        device = FakeDevice()
        with tempfile.TemporaryDirectory() as temp:
            with patch.object(device, 'foreground', side_effect=RuntimeError('locked')):
                with self.assertRaisesRegex(RuntimeError, 'locked'):
                    probe.run(valid_plan(), device, Path(temp)/'run', 1, 0)
            self.assertEqual(device.taps, [])
            self.assertEqual(device.reads, 0)

    def test_changed_save_stops_without_second_phase_or_restore(self):
        plan = valid_plan()
        second = copy.deepcopy(plan['phases'][0]); second['label'] = 'must-not-run'
        plan['phases'].append(second)
        device = FakeDevice(mutate=True)
        with tempfile.TemporaryDirectory() as temp, patch.object(probe.time, 'sleep'):
            output = Path(temp)/'run'
            with self.assertRaisesRegex(RuntimeError, 'Complete save changed'):
                probe.run(plan, device, output, 1, 0)
            self.assertEqual(device.taps, [[90, 1515]])
            self.assertEqual(device.captures, 0)
            self.assertEqual(json.loads((output/'before-save.json').read_bytes())['dust'], 16)
            self.assertEqual(json.loads((output/'report.json').read_text())['status'], 'FAIL')

    def test_pass_retains_visual_review_gate(self):
        device = FakeDevice()
        with tempfile.TemporaryDirectory() as temp, patch.object(probe.time, 'sleep'):
            report = probe.run(valid_plan(), device, Path(temp)/'run', 1, 0)
            self.assertEqual(report['status'], 'PASS_PENDING_VISUAL_REVIEW')
            self.assertTrue(report['visual_review_required'])
            self.assertEqual(device.captures, 1)

    def test_script_error_preserves_failure_instead_of_passing(self):
        device = FakeDevice()
        with tempfile.TemporaryDirectory() as temp, patch.object(probe.time, 'sleep'):
            with patch.object(device, 'adb', return_value='E godot: SCRIPT ERROR: fixture'):
                output = Path(temp)/'run'
                with self.assertRaisesRegex(RuntimeError, 'script/fatal marker'):
                    probe.run(valid_plan(), device, output, 1, 0)
                report = json.loads((output/'report.json').read_text())
                self.assertEqual(report['status'], 'FAIL')
                self.assertTrue(report['app_logs'][0]['fatal_pattern_found'])


if __name__ == '__main__':
    unittest.main()
