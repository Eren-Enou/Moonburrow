"""Observe repeated passive Moonburrow input without changing the main save.

Supply a JSON plan of freshly observed app controls. This is not an
automatic UI locator: screenshots still need visual review. Save inequality,
process loss, wrong build/layout or a failed foreground/keyguard guard stops
the run. No fixtures, grants, uninstall, data clear or device-wide settings.
"""
from datetime import datetime, timezone
from pathlib import Path
import argparse
import hashlib
import json
import re
import statistics
import time

from android_device_qa import ACTIVITY, PACKAGE, ROOT, Device


def validate_plan(plan):
    if not isinstance(plan, dict) or set(plan) != {'version', 'screen', 'phases'}:
        raise ValueError('Plan requires only version, screen and phases')
    if not isinstance(plan['version'], str) or not re.fullmatch(r'\d+\.\d+\.\d+', plan['version']):
        raise ValueError('Plan version must identify the observed build')
    size = plan['screen']
    if not isinstance(size, list) or len(size) != 2 or any(type(n) is not int or not 320 <= n <= 4000 for n in size):
        raise ValueError('Invalid observed screen size')
    phases = plan['phases']
    if not isinstance(phases, list) or not 1 <= len(phases) <= 16:
        raise ValueError('Use 1–16 bounded phases')
    labels = set()
    for phase in phases:
        if not isinstance(phase, dict) or set(phase) != {'label', 'taps'}:
            raise ValueError('Each phase requires only label and taps')
        label = phase['label']
        if not isinstance(label, str) or not re.fullmatch(r'[a-z0-9-]{1,64}', label) or label in labels:
            raise ValueError('Use distinct plain phase labels')
        labels.add(label)
        taps = phase['taps']
        if not isinstance(taps, list) or not 1 <= len(taps) <= 40:
            raise ValueError('Use 1–40 passive taps per phase')
        for point in taps:
            if not isinstance(point, list) or len(point) != 2 or any(type(n) is not int for n in point):
                raise ValueError('Tap coordinates must be integer pairs')
            if not (0 <= point[0] < size[0] and 0 <= point[1] < size[1]):
                raise ValueError('Tap lies outside the observed screen')
    return plan


def run(plan, device, output, cycles, lifecycle_cycles):
    if device.screen_size() != tuple(plan['screen']):
        raise RuntimeError('Observed plan does not match current screen; no input attempted')
    package = device.shell('dumpsys', 'package', PACKAGE)
    version = re.search(r'\bversionName=([^\s]+)', package)
    if not version or version[1] != plan['version']:
        raise RuntimeError('Observed plan does not match installed version; no input attempted')
    device.foreground()
    initial_pid = device.pid()
    if initial_pid is None:
        raise RuntimeError('Launch Moonburrow and observe its ready UI before this probe')
    original = device.save_bytes()
    if original is None:
        raise RuntimeError('A committed main save is required')
    baseline = json.loads(original)
    if baseline.get('new_familiars'):
        raise RuntimeError('Unread profiles can mutate this save; acknowledge normally before passive testing')
    output.mkdir(parents=True, exist_ok=False)
    (output/'before-save.json').write_bytes(original)
    report = {'timestamp_utc': datetime.now(timezone.utc).isoformat(),
        'version': plan['version'], 'screen': plan['screen'],
        'save_sha256': hashlib.sha256(original).hexdigest(), 'phases': [], 'app_logs': [],
        'visual_review_required': True, 'status': 'RUNNING',
        'scope': 'Serialized guarded ADB taps and lifecycle; not simultaneous multitouch, human latency or enjoyment'}

    def record():
        (output/'report.json').write_text(json.dumps(report, indent=2)+'\n', encoding='utf-8')

    def unchanged():
        current = device.save_bytes()
        if current is None or json.loads(current) != baseline:
            raise RuntimeError('Complete save changed; stopped without restoring or overwriting progress')

    def capture_log(label):
        pid = device.pid()
        if pid is None:
            raise RuntimeError('No Moonburrow process for app-specific log capture')
        log = device.adb('logcat', '--pid='+str(pid), '-d', '-t', '2000')
        (output/(label+'-app-logcat.txt')).write_text(log, encoding='utf-8')
        fatal = bool(re.search(r'SCRIPT ERROR:|FATAL EXCEPTION|Fatal signal|godot\s*:\s*ERROR:', log))
        report['app_logs'].append({'label': label, 'fatal_pattern_found': fatal})
        if fatal:
            raise RuntimeError('App-specific log has a script/fatal marker; inspect preserved log')

    record()
    try:
        for cycle in range(cycles):
            for phase in plan['phases']:
                starts = []
                start = time.monotonic()
                for point in phase['taps']:
                    starts.append(time.monotonic())
                    device.input('tap', point)  # Foreground/keyguard/bounds guard before every tap.
                duration = time.monotonic()-start
                time.sleep(.8)
                device.foreground()
                if device.pid() != initial_pid:
                    raise RuntimeError('Moonburrow process changed during passive input')
                unchanged()
                name = f'{cycle+1:02}-{phase["label"]}'
                device.capture(output/(name+'.png'))
                intervals = [b-a for a,b in zip(starts, starts[1:])]
                report['phases'].append({'label': name, 'taps': len(starts),
                    'duration_s': round(duration, 3), 'tap_start_intervals_s': {
                        'min': round(min(intervals), 3), 'median': round(statistics.median(intervals), 3),
                        'max': round(max(intervals), 3)} if intervals else None,
                    'same_pid': True, 'complete_save_equal': True})
                record()
                print(name+': save/process retained; '+str(len(starts))+' taps', flush=True)

        for cycle in range(lifecycle_cycles):
            device.foreground()
            device.shell('input', 'keyevent', 'KEYCODE_HOME')
            time.sleep(.4)
            unchanged()
            device.shell('am', 'start', '-W', '-n', ACTIVITY)
            time.sleep(1)
            device.foreground()
            if device.pid() != initial_pid:
                raise RuntimeError('Home/resume unexpectedly replaced the process')
            unchanged()
            capture_log(f'before-stop-{cycle+1:02}')
            device.shell('am', 'force-stop', PACKAGE)
            if device.pid() is not None:
                raise RuntimeError('App process still present after force-stop')
            unchanged()
            launch = device.shell('am', 'start', '-W', '-n', ACTIVITY)
            time.sleep(2)
            device.foreground()
            initial_pid = device.pid()
            if initial_pid is None:
                raise RuntimeError('No new app process after restart')
            unchanged()
            name = f'lifecycle-{cycle+1:02}'
            device.capture(output/(name+'.png'))
            activity_time = re.search(r'\bTotalTime: (\d+)', launch)
            report['phases'].append({'label': name, 'home_resume_same_pid': True,
                'force_stop_absent_pid': True, 'restart_process_present': True,
                'activity_total_ms': int(activity_time[1]) if activity_time else None,
                'complete_save_equal': True})
            record()
            print(name+': Home/resume and force-stop/restart retained complete save', flush=True)
        capture_log('final')
        report['status'] = 'PASS_PENDING_VISUAL_REVIEW'
    except Exception as error:
        report['status'] = 'FAIL'
        report['error'] = str(error)
        raise
    finally:
        record()
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('plan', type=Path, help='JSON of freshly observed passive controls; recheck before reuse')
    parser.add_argument('--serial', help='Current authorized transport; otherwise discover dynamically')
    parser.add_argument('--cycles', type=int, choices=range(1, 9), default=1)
    parser.add_argument('--lifecycle-cycles', type=int, choices=range(0, 6), default=0)
    parser.add_argument('--validate-only', action='store_true', help='Validate the plan without contacting ADB')
    parser.add_argument('--output', type=Path)
    args = parser.parse_args()
    plan = validate_plan(json.loads(args.plan.read_text(encoding='utf-8-sig')))
    if args.validate_only:
        print('Plan valid; no device contacted')
        return
    output = args.output or ROOT/'.tools/android-qa'/(
        datetime.now(timezone.utc).strftime('%Y%m%d-%H%M%S-%f')+'-passive-input')
    run(plan, Device(args.serial), output, args.cycles, args.lifecycle_cycles)
    print(output/'report.json')


if __name__ == '__main__':
    main()
