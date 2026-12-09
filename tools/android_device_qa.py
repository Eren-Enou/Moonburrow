"""Moonburrow-only physical-device QA over dynamic USB or wireless ADB.

Pairing codes are prompted privately, never command-line arguments or reports.
Outputs default to ignored .tools/android-qa. No uninstall, data clear, global
setting changes, root, personal-file access or unrelated-app operations.
"""
from pathlib import Path
from datetime import datetime, timezone
import argparse
import getpass
import hashlib
import json
import os
import re
import subprocess
import time
from agent_session import assert_active

ROOT = Path(__file__).resolve().parents[1]
PACKAGE = 'org.moonburrow.sanctuary'
QA_PACKAGE = 'org.moonburrow.sanctuary.qa'
PLAYTEST_PACKAGE = 'org.moonburrow.sanctuary.playtest'
ACTIVITY = PACKAGE+'/com.godot.game.GodotApp'
ADB = ROOT/'.tools/android-sdk/platform-tools/adb.exe'


def host(*args, binary=False, input_text=None):
    assert_active(device=True)
    result = subprocess.run([str(ADB),*args],input=input_text,
        capture_output=True,text=not binary,check=False)
    if result.returncode:
        message = result.stderr.decode(errors='replace') if binary else result.stderr
        raise RuntimeError(message.strip() or f'ADB command failed: {args[0]}')
    return result.stdout


class Device:
    def __init__(self, serial=None, package=PACKAGE):
        if package not in (PACKAGE, QA_PACKAGE, PLAYTEST_PACKAGE):
            raise RuntimeError('Only the main and explicitly isolated Moonburrow QA/playtest packages are authorized')
        self.package = package
        self.activity = package+'/com.godot.game.GodotApp'
        if not serial:
            ready = []
            for attempt in range(4):
                ready = [line.split()[0] for line in host('devices').splitlines()[1:]
                    if len(line.split()) >= 2 and line.split()[1] == 'device']
                if ready: break
                time.sleep(.5)
            # mDNS and explicit connect can expose the same phone twice.
            # Prefer the single advertised paired transport, never a fixed IP.
            mdns = [s for s in ready if s.endswith('._adb-tls-connect._tcp')]
            candidates = mdns if len(mdns) == 1 else ready
            if len(candidates) != 1:
                raise RuntimeError('Select the authorized phone with --serial; no unique ready transport.')
            serial = candidates[0]
        self.serial = serial
        model = self.shell('getprop','ro.product.model').strip()
        if model != 'moto g 5G (2022)':
            raise RuntimeError(f'Target is not the authorized Moto G 5G (2022): {model}')

    def adb(self,*args,binary=False):
        return host('-s',self.serial,*args,binary=binary)

    def shell(self,*args):
        return self.adb('shell',*args)

    def pid(self):
        assert_active(device=True)
        result = subprocess.run([str(ADB),'-s',self.serial,'shell','pidof',self.package],capture_output=True,text=True)
        value = result.stdout.strip()
        if result.returncode == 1 and not value:
            return None # Android pidof uses exit 1 for an absent app process.
        if result.returncode != 0 or not value.isdigit():
            raise RuntimeError('Cannot identify a unique Moonburrow process: '+result.stderr.strip())
        return int(value)

    def installed(self):
        # Android's package query is a substring filter: main and .qa can both
        # be returned. Presence must use an exact line, not whole-output equality.
        return 'package:'+self.package in self.shell('pm','list','packages',self.package).splitlines()

    def foreground(self):
        text = self.shell('dumpsys','activity','activities')
        activity_pattern = r'(?<![\w.])'+re.escape(self.package)+r'/'
        if not any(re.search(activity_pattern,line) and re.search(r'(?:topResumedActivity|mResumedActivity|ResumedActivity)\s*[:=]',line)
                for line in text.splitlines()):
            raise RuntimeError('Moonburrow is not foreground; refusing capture/input of another app.')
        policy = self.shell('dumpsys','window','policy')
        if re.search(r'(?m)^\s*showing=true\s*$|\binputRestricted=true\b',policy):
            raise RuntimeError('Device keyguard/input restriction is active; no capture/input attempted.')

    def save_bytes(self):
        # Only the named Moonburrow save inside its own debuggable sandbox.
        if self.package != PACKAGE:
            raise RuntimeError('Non-debuggable isolated QA uses its test-only save oracle, not run-as')
        found = self.shell('run-as',self.package,'find','files','-maxdepth','4','-name','moonburrow.json').splitlines()
        if not found: return None
        if len(found) != 1 or not re.fullmatch(r'files/[\w./-]*moonburrow\.json',found[0]):
            raise RuntimeError('Unexpected Moonburrow save path; inspect app-specific sandbox before proceeding.')
        return self.adb('exec-out','run-as',self.package,'cat',found[0],binary=True)

    def inspect(self):
        props = {key:self.shell('getprop',key).strip() for key in [
            'ro.product.model','ro.product.device','ro.build.version.release',
            'ro.build.version.sdk','ro.build.version.security_patch',
            'ro.product.cpu.abilist','ro.hardware']}
        return {'timestamp_utc':datetime.now(timezone.utc).isoformat(),
            'properties':props,'screen':self.shell('wm','size').strip(),
            'density':self.shell('wm','density').strip(),
            'storage':self.shell('df','-k','/data').strip(),
            'memory':'\n'.join(line for line in self.shell('cat','/proc/meminfo').splitlines()
                if line.startswith(('MemTotal:','MemAvailable:'))),
            'scope':'Device/system specs only; identifiers/endpoints omitted from this report'}

    def screen_size(self):
        values = re.findall(r'(\d+)x(\d+)',self.shell('wm','size'))
        return tuple(map(int,values[-1]))

    def capture(self,path):
        # Input/save completion can precede Godot's deferred layout and focus.
        # Capture after a short settle, then recheck the foreground/keyguard.
        time.sleep(.25)
        self.foreground()
        path.write_bytes(self.adb('exec-out','screencap','-p',binary=True))
        if not path.read_bytes().startswith(b'\x89PNG\r\n\x1a\n'):
            raise RuntimeError('Screenshot is not a valid PNG')

    def input(self,kind,values):
        self.foreground()
        width,height = self.screen_size()
        points = [values[:2]] if kind == 'tap' else [values[:2],values[2:4]]
        if any(not (0 <= x < width and 0 <= y < height) for x,y in points):
            raise RuntimeError('Input lies outside the reported display')
        return self.shell('input',kind,*map(str,values))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--serial',default=os.environ.get('MOONBURROW_ADB_SERIAL'))
    parser.add_argument('--output',type=Path,default=ROOT/'.tools/android-qa')
    commands = parser.add_subparsers(dest='action',required=True)
    commands.add_parser('devices')
    commands.add_parser('discover')
    for action in ['pair','connect']:
        commands.add_parser(action).add_argument('endpoint')
    for action in ['inspect','launch','stop','save','memory','logcat','back','home','hierarchy']:
        commands.add_parser(action)
    commands.add_parser('install').add_argument('apk',type=Path)
    commands.add_parser('capture').add_argument('name')
    commands.add_parser('tap').add_argument('values',type=int,nargs=2)
    commands.add_parser('swipe').add_argument('values',type=int,nargs=5)
    args = parser.parse_args()
    args.output.mkdir(parents=True,exist_ok=True)
    timestamp = datetime.now(timezone.utc).strftime('%Y%m%d-%H%M%S-%f')
    def record(name,text):
        path = args.output/(timestamp+'-'+name)
        path.write_text(text,encoding='utf-8',newline='\n')
        print(path)
    if args.action == 'devices': print(host('devices','-l')); return
    if args.action == 'discover': print(host('mdns','services')); return
    if args.action in ['pair','connect']:
        if not re.fullmatch(r'[\w.:-]+',args.endpoint): raise RuntimeError('Invalid endpoint')
        if args.action == 'pair':
            code = getpass.getpass('Temporary pairing code (not saved): ')
            if not re.fullmatch(r'\d{6}',code): raise RuntimeError('Expected six-digit pairing code')
            print(host('pair',args.endpoint,input_text=code+'\n'))
        else: print(host('connect',args.endpoint))
        return
    device = Device(args.serial)
    if args.action == 'inspect': record('device.json',json.dumps(device.inspect(),indent=2))
    elif args.action == 'launch': record('launch.txt',device.shell('am','start','-W','-n',ACTIVITY))
    elif args.action == 'stop': device.shell('am','force-stop',PACKAGE)
    elif args.action == 'capture':
        if not re.fullmatch(r'[\w-]+',args.name): raise RuntimeError('Use a plain capture name')
        path = args.output/(timestamp+'-'+args.name+'.png')
        device.capture(path); print(path)
    elif args.action in ['tap','swipe']: device.input(args.action,args.values)
    elif args.action in ['back','home']:
        device.foreground()
        device.shell('input','keyevent','KEYCODE_BACK' if args.action == 'back' else 'KEYCODE_HOME')
    elif args.action == 'save':
        data = device.save_bytes()
        if data is None: print('No main save exists yet')
        else:
            record('save.json',data.decode('utf-8'))
            print('Save SHA256:',hashlib.sha256(data).hexdigest())
    elif args.action == 'memory': record('memory.txt',device.shell('dumpsys','meminfo',PACKAGE))
    elif args.action == 'logcat':
        pid = device.pid()
        if pid is None: raise RuntimeError('Moonburrow is not running; no app-PID log capture attempted')
        record('app-logcat.txt',device.adb('logcat','--pid='+str(pid),'-d','-t','2000'))
    elif args.action == 'hierarchy':
        device.foreground()
        device.shell('uiautomator','dump','/data/local/tmp/moonburrow-qa-ui.xml')
        record('hierarchy.xml',device.shell('cat','/data/local/tmp/moonburrow-qa-ui.xml'))
    elif args.action == 'install':
        aapt = ROOT/'.tools/android-sdk/build-tools/35.0.0/aapt.exe'
        badging = subprocess.check_output([str(aapt),'dump','badging',str(args.apk)],text=True)
        if not badging.startswith("package: name='"+PACKAGE+"'"):
            raise RuntimeError('APK package is not Moonburrow; refusing install')
        installed = device.installed()
        before = device.save_bytes() if installed else None
        if before is not None: record('pre-update-save.json',before.decode('utf-8'))
        print(device.adb('install','-r',str(args.apk)))
        after = device.save_bytes()
        if before is not None:
            if after is None or json.loads(before) != json.loads(after):
                raise RuntimeError('Main save changed during package update; original snapshot retained; no restore/clear attempted')
            print('Main save retained exactly in semantic JSON comparison')


if __name__ == '__main__':
    main()
