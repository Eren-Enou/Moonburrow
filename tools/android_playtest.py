"""Install and drive the isolated human-playtest package on the authorized phone.

Only org.moonburrow.sanctuary.playtest is installed, launched or driven here.
It is a separate Android package with its own app data, so it cannot read or
change the main app's save or the QA app's save. This tool still proves it:
the main save bytes and the QA app's installed version must be identical
before and after every action. Never uninstalls, clears or grants anything.
"""
from datetime import datetime, timezone
from pathlib import Path
import argparse
import hashlib
import json
import os
import re
import subprocess
import time

from android_device_qa import ROOT, QA_PACKAGE, PLAYTEST_PACKAGE, Device
from android_release_qa import PERMANENT_CERT


class Playtest:
    def __init__(self, serial, output):
        self.output = output.resolve()
        if not self.output.is_relative_to(ROOT/'.tools'):
            raise ValueError('Keep raw device evidence in the ignored repository .tools directory')
        self.output.mkdir(parents=True, exist_ok=True)
        self.device = Device(serial, package=PLAYTEST_PACKAGE)
        self.main = Device(self.device.serial)
        self.main_before = self.main.save_bytes()
        if self.main_before is None:
            raise RuntimeError('The protected main save is missing; no playtest action attempted')
        self.qa_before = self.qa_version()

    def qa_version(self):
        text = self.device.shell('dumpsys', 'package', QA_PACKAGE)
        found = re.findall(r'versionCode=(\d+)', text)
        stamp = re.findall(r'lastUpdateTime=([^\r\n]+)', text)
        return (found[:1], stamp[:1])

    def guard(self):
        if self.main.save_bytes() != self.main_before:
            raise RuntimeError('Main save bytes changed; stopped')
        if self.qa_version() != self.qa_before:
            raise RuntimeError('The QA app changed; stopped')

    def install(self, apk):
        sdk = ROOT/'.tools/android-sdk/build-tools/35.0.0'
        badging = subprocess.check_output([str(sdk/'aapt.exe'), 'dump', 'badging', str(apk)], text=True)
        if not badging.startswith("package: name='"+PLAYTEST_PACKAGE+"'") or 'application-debuggable' in badging:
            raise RuntimeError('Refusing anything except the non-debuggable isolated playtest package')
        if re.findall(r"uses-permission: name='([^']+)'", badging) != ['android.permission.VIBRATE']:
            raise RuntimeError('Unexpected playtest permissions')
        env = dict(os.environ)
        env.setdefault('JAVA_HOME', r'C:\Program Files\Eclipse Adoptium\jdk-17.0.4.8-hotspot')
        audit = subprocess.check_output([str(sdk/'apksigner.bat'), 'verify', '--verbose', '--print-certs', str(apk)], text=True, env=env)
        cert = re.search(r'certificate SHA-256 digest:\s*([a-fA-F0-9]+)', audit)
        if not cert or cert[1].lower() != PERMANENT_CERT:
            raise RuntimeError('Playtest APK has a different identity')
        self.guard()
        was_installed = self.device.installed()
        result = self.device.adb('install', '-r', str(apk))
        self.guard()
        receipt = {'package': PLAYTEST_PACKAGE, 'apk_sha256': hashlib.sha256(apk.read_bytes()).hexdigest(),
            'certificate_sha256': PERMANENT_CERT, 'update': was_installed, 'adb_result': result.strip(),
            'main_save_byte_equal': True, 'qa_app_unchanged': True}
        stamp = datetime.now(timezone.utc).strftime('%Y%m%d-%H%M%S-%f')
        (self.output/(stamp+'-install.json')).write_text(json.dumps(receipt, indent=2)+'\n', encoding='utf-8')
        return receipt

    def log(self):
        pid = self.device.pid()
        if pid is None:
            raise RuntimeError('The playtest app is not running')
        return self.device.adb('logcat', '--pid='+str(pid), '-d', '-t', '2000')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--serial')
    parser.add_argument('--output', type=Path, default=ROOT/'.tools/android-playtest/device')
    commands = parser.add_subparsers(dest='action', required=True)
    commands.add_parser('install').add_argument('apk', type=Path)
    for action in ['launch', 'stop', 'back', 'home', 'logcat', 'memory']:
        commands.add_parser(action)
    commands.add_parser('capture').add_argument('label')
    commands.add_parser('tap').add_argument('point', type=int, nargs=2)
    burst = commands.add_parser('burst', help='tap, then capture several screens quickly, with the time each was begun')
    burst.add_argument('point', type=int, nargs=2)
    burst.add_argument('--count', type=int, default=6)
    commands.add_parser('tapprobe', help='tap, then read the frames presented since (SurfaceFlinger keeps only ~1.5 s)').add_argument('point', type=int, nargs=2)
    commands.add_parser('text', help='type plain letters, digits and spaces into the focused field').add_argument('words')
    commands.add_parser('swipe').add_argument('points', type=int, nargs='+', help='x1 y1 x2 y2 [milliseconds]; a slow drag does not fling')
    probe = commands.add_parser('probe', help='sample playtest memory and recent frame windows')
    probe.add_argument('--seconds', type=int, default=60)
    probe.add_argument('--interval', type=int, default=10)
    args = parser.parse_args()
    play = Playtest(args.serial, args.output)
    if args.action == 'install':
        print(json.dumps(play.install(args.apk), indent=2))
    elif args.action == 'launch':
        print(play.device.shell('am', 'start', '-W', '-n', play.device.activity))
    elif args.action == 'stop':
        play.device.shell('am', 'force-stop', PLAYTEST_PACKAGE)
    elif args.action == 'tap':
        play.device.input('tap', args.point)
    elif args.action == 'burst':
        if not 1 <= args.count <= 12: raise ValueError('Take 1-12 captures')
        play.device.foreground()
        play.device.input('tap', args.point)
        started, shots = time.monotonic(), []
        for _ in range(args.count):
            begun = time.monotonic() - started
            shots.append((begun, play.device.adb('exec-out', 'screencap', '-p', binary=True)))
        # Kept only if the app was still in front when the last one was taken.
        play.device.foreground()
        for index, (begun, data) in enumerate(shots): (play.output/f'burst-{index}.png').write_bytes(data)
        print(json.dumps({'begun_ms_after_tap_returned': [round(begun * 1000) for begun, _ in shots]}))
    elif args.action == 'tapprobe':
        from android_idle_probe import sample
        play.device.input('tap', args.point)
        time.sleep(0.8)
        row = sample(play.device)
        window = row['frame_window']
        print(json.dumps({'worst_interval_ms': window.get('max_interval_ms'), 'p95_interval_ms': window.get('interval_p95_ms'),
            'present_fps': window.get('present_fps'), 'pss_kib': row['memory']['total_pss_kib']}))
    elif args.action == 'probe':
        from android_idle_probe import sample
        if not (1 <= args.interval <= 60 and 1 <= args.seconds <= 1800): raise ValueError('Use 1-1800 s and a 1-60 s interval')
        rows, started = [], time.monotonic()
        while time.monotonic() - started < args.seconds:
            rows.append(sample(play.device))
            time.sleep(args.interval)
        frames = [row['frame_window'] for row in rows if row['frame_window'].get('available')]
        pss = [row['memory']['total_pss_kib'] for row in rows]
        print(json.dumps({'samples': len(rows), 'pids': sorted({row['pid'] for row in rows}),
            'pss_kib_first_min_max_last': [pss[0], min(pss), max(pss), pss[-1]],
            'fps_min_max': [round(min(f['present_fps'] for f in frames), 1), round(max(f['present_fps'] for f in frames), 1)] if frames else None,
            'worst_interval_ms': round(max(f['max_interval_ms'] for f in frames), 1) if frames else None,
            'p95_interval_ms_max': round(max(f['interval_p95_ms'] for f in frames), 1) if frames else None}, indent=2))
    elif args.action == 'swipe':
        if len(args.points) not in (4, 5): raise ValueError('swipe takes x1 y1 x2 y2 [milliseconds]')
        play.device.input('swipe', args.points)
    elif args.action == 'text':
        # Only plain characters: nothing a shell or the input command could
        # read as an option or a key code. Spaces travel as %s.
        if not re.fullmatch(r"[A-Za-z0-9 ]{1,40}", args.words): raise ValueError('Type 1-40 letters, digits or spaces')
        play.device.foreground()
        play.device.shell('input', 'text', args.words.replace(' ', '%s'))
    elif args.action == 'home':
        # Interruption: the app goes to the background (onPause/onStop) and
        # stays installed and running; 'launch' brings it back.
        play.device.foreground()
        play.device.shell('input', 'keyevent', 'KEYCODE_HOME')
        play.guard()
        return
    elif args.action == 'back':
        play.device.foreground()
        play.device.shell('input', 'keyevent', 'KEYCODE_BACK')
    elif args.action == 'capture':
        if not re.fullmatch(r'[a-z0-9-]{1,64}', args.label):
            raise ValueError('Use a plain capture label')
        play.device.capture(play.output/(args.label+'.png'))
        print(play.output/(args.label+'.png'))
    elif args.action == 'logcat':
        path = play.output/'latest-app-logcat.txt'
        path.write_text(play.log(), encoding='utf-8')
        print(path)
    elif args.action == 'memory':
        text = play.device.shell('dumpsys', 'meminfo', PLAYTEST_PACKAGE)
        total = re.search(r'TOTAL PSS:\s*(\d+)', text) or re.search(r'(?m)^\s*TOTAL\s+(\d+)', text)
        print(json.dumps({'total_pss_kib': int(total[1]) if total else None}))
    play.guard()


if __name__ == '__main__':
    main()
