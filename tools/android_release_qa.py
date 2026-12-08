"""Non-debuggable isolated QA controls; preserve the main app's exact save bytes.

Only org.moonburrow.sanctuary.qa can be installed/launched/controlled here.
The staged read-only reporter supplies committed-save hashes via app-PID logs.
This never uninstalls, clears, grants, injects a save or reads unrelated apps.
"""
from datetime import datetime, timezone
from pathlib import Path
import argparse
import base64
import hashlib
import json
import os
import re
import subprocess
import time

from android_device_qa import ROOT, QA_PACKAGE, Device

PERMANENT_CERT = '83856845928e552d7c78774c54a3274b2573c647ab3eaa5b0fe7a1ccfc40140a'
FATAL = r'SCRIPT ERROR:|FATAL EXCEPTION|Fatal signal|godot\s*:\s*ERROR:'


def verify_update(before, after, allow_v1_migration=False):
    """Default exact hashes; explicit v1→v2 requires unchanged legacy + exact backup."""
    if before.get('has_save') != after.get('has_save'):
        raise RuntimeError('Isolated QA save presence changed during update')
    if not before.get('has_save'):
        return 'no_save'
    if all(before[k] == after[k] for k in ['semantic_sha256', 'byte_sha256']):
        return 'exact_hashes'
    if (allow_v1_migration and before.get('version') == 1 and after.get('version') == 2
            and after.get('legacy_semantic_sha256') == before['semantic_sha256']
            and after.get('v1_original_byte_sha256') == before['byte_sha256']):
        return 'v1_migration_with_exact_original'
    raise RuntimeError('Isolated QA update changed save without matching migration evidence; no restore/clear attempted')


def oracle_from_log(log):
    events = []
    chunks = {}
    for line in log.splitlines():
        if 'MOONBURROW_QA_CHUNK ' in line:
            frame = line.split('MOONBURROW_QA_CHUNK ', 1)[1].split(' ', 3)
            if len(frame) != 4: raise RuntimeError('Malformed QA chunk header')
            seq, index, count = map(int, frame[:3])
            if not (1 <= count <= 512 and 0 <= index < count and len(frame[3]) <= 700):
                raise RuntimeError('QA chunk is outside bounded transport limits')
            record = chunks.setdefault(seq, {'count': count, 'parts': {}})
            if record['count'] != count or (index in record['parts'] and record['parts'][index] != frame[3]):
                raise RuntimeError('Conflicting QA chunk sequence')
            record['parts'][index] = frame[3]
            if len(record['parts']) != count: continue
            payload = base64.b64decode(''.join(record['parts'][i] for i in range(count)), validate=True).decode('utf-8')
            line = 'MOONBURROW_QA_ORACLE '+payload
        if 'MOONBURROW_QA_ORACLE ' in line:
            payload = line.split('MOONBURROW_QA_ORACLE ', 1)[1]
            try:
                event = json.loads(payload)
            except json.JSONDecodeError:
                # QA16's UI suffix exceeded Android's per-line cap. Retain only
                # its complete hash-bearing prefix for non-destructive update;
                # never expose fabricated controls or infer a migration version.
                if ',"ui":[' not in payload: raise RuntimeError('Malformed QA oracle')
                try: event = json.loads(payload.split(',"ui":[', 1)[0]+'}')
                except json.JSONDecodeError as error: raise RuntimeError('Malformed QA oracle prefix') from error
                event['ui_truncated'] = True
            if not isinstance(event, dict) or event.get('engine_debug') is not False or type(event.get('has_save')) is not bool:
                raise RuntimeError('QA oracle does not identify the release engine')
            if event.get('has_save'):
                for key in ['semantic_sha256', 'byte_sha256']:
                    if not re.fullmatch(r'[a-f0-9]{64}', event.get(key, '')):
                        raise RuntimeError('QA oracle has no valid committed-save hash')
            events.append(event)
    if re.search(FATAL, log):
        raise RuntimeError('QA app log has a script/fatal marker')
    return events[-1] if events else None


class ReleaseQA:
    def __init__(self, serial, output):
        self.output = output.resolve()
        if not self.output.is_relative_to(ROOT/'.tools'):
            raise ValueError('Keep raw device evidence in the ignored repository .tools directory')
        self.device = Device(serial, package=QA_PACKAGE)
        self.main = Device(self.device.serial)
        self.output.mkdir(parents=True, exist_ok=True)
        guard = self.output/'main-before.json'
        current = self.main.save_bytes()
        if current is None:
            raise RuntimeError('The protected main save is missing; no QA action attempted')
        if not guard.exists():
            with guard.open('xb') as stream:
                stream.write(current)
        self.original = guard.read_bytes()
        self.guard_main()

    def guard_main(self):
        if self.main.save_bytes() != self.original:
            raise RuntimeError('Main save bytes changed; stopped without restoration or further QA input')

    def log(self):
        pid = self.device.pid()
        if pid is None:
            raise RuntimeError('Isolated QA app is not running')
        return self.device.adb('logcat', '--pid='+str(pid), '-d', '-t', '2000')

    def oracle(self):
        self.device.foreground()
        for _ in range(15):
            log = self.log()
            event = oracle_from_log(log)
            if event is not None:
                self.guard_main()
                return event
            time.sleep(.3)
        raise RuntimeError('No test-only save oracle in this isolated QA process')

    def install(self, apk, allow_v1_migration=False):
        sdk = ROOT/'.tools/android-sdk/build-tools/35.0.0'
        badging = subprocess.check_output([str(sdk/'aapt.exe'), 'dump', 'badging', str(apk)], text=True)
        if not badging.startswith("package: name='"+QA_PACKAGE+"'") or 'application-debuggable' in badging:
            raise RuntimeError('Refusing anything except the non-debuggable isolated QA package')
        permissions = re.findall(r"uses-permission: name='([^']+)'", badging)
        if permissions != ['android.permission.VIBRATE']:
            raise RuntimeError('Unexpected QA permissions')
        env = dict(os.environ)
        env.setdefault('JAVA_HOME', r'C:\Program Files\Eclipse Adoptium\jdk-17.0.4.8-hotspot')
        audit = subprocess.check_output([str(sdk/'apksigner.bat'), 'verify', '--verbose', '--print-certs', str(apk)], text=True, env=env)
        cert = re.search(r'certificate SHA-256 digest:\s*([a-fA-F0-9]+)', audit)
        if not cert or cert[1].lower() != PERMANENT_CERT:
            raise RuntimeError('QA APK has a different permanent identity')
        if not all(re.search(r'Verified using '+scheme+r' scheme .*: true', audit) for scheme in ['v2', 'v3']):
            raise RuntimeError('QA APK requires verified v2 and v3 signatures')
        self.guard_main()
        installed = self.device.installed()
        before = self.oracle() if installed else None
        if before is not None:
            (self.output/'pre-update-oracle.json').write_text(json.dumps(before, indent=2)+'\n', encoding='utf-8')
        result = self.device.adb('install', '-r', str(apk))
        self.guard_main()
        receipt = {'package': QA_PACKAGE, 'apk_sha256': hashlib.sha256(apk.read_bytes()).hexdigest(),
            'certificate_sha256': PERMANENT_CERT, 'update': installed, 'adb_result': result.strip(),
            'pre_update_oracle': before, 'main_save_byte_equal': True}
        if installed:
            self.device.shell('am', 'start', '-W', '-n', self.device.activity)
            time.sleep(2)
            after = self.oracle()
            receipt['retention_verification'] = verify_update(before, after, allow_v1_migration)
            receipt['post_update_oracle'] = after
            receipt['qa_save_hashes_equal'] = receipt['retention_verification'] == 'exact_hashes'
        self.guard_main()
        stamp = datetime.now(timezone.utc).strftime('%Y%m%d-%H%M%S-%f')
        (self.output/(stamp+'-install.json')).write_text(json.dumps(receipt, indent=2)+'\n', encoding='utf-8')
        return receipt


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--serial')
    parser.add_argument('--output', type=Path, default=ROOT/'.tools/android-release-qa/device')
    commands = parser.add_subparsers(dest='action', required=True)
    install = commands.add_parser('install')
    install.add_argument('apk', type=Path)
    install.add_argument('--allow-v1-migration', action='store_true')
    for action in ['launch', 'stop', 'oracle', 'back', 'home', 'logcat']:
        commands.add_parser(action)
    commands.add_parser('capture').add_argument('label')
    commands.add_parser('tap').add_argument('point', type=int, nargs=2)
    args = parser.parse_args()
    qa = ReleaseQA(args.serial, args.output)
    if args.action == 'install':
        print(json.dumps(qa.install(args.apk, args.allow_v1_migration), indent=2))
    elif args.action == 'launch':
        print(qa.device.shell('am', 'start', '-W', '-n', qa.device.activity))
    elif args.action == 'stop':
        qa.device.shell('am', 'force-stop', QA_PACKAGE)
        if qa.device.pid() is not None:
            raise RuntimeError('Isolated QA process remained after stop')
    elif args.action == 'oracle':
        print(json.dumps(qa.oracle(), indent=2))
    elif args.action == 'tap':
        qa.device.input('tap', args.point)
    elif args.action in ['back', 'home']:
        qa.device.foreground()
        qa.device.shell('input', 'keyevent', 'KEYCODE_BACK' if args.action == 'back' else 'KEYCODE_HOME')
    elif args.action == 'capture':
        if not re.fullmatch(r'[a-z0-9-]{1,64}', args.label):
            raise ValueError('Use a plain capture label')
        qa.device.capture(qa.output/(args.label+'.png'))
    elif args.action == 'logcat':
        log = qa.log()
        path = qa.output/'latest-app-logcat.txt'
        path.write_text(log, encoding='utf-8')
        print(path)
    qa.guard_main()


if __name__ == '__main__':
    main()
