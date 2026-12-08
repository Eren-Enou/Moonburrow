"""Exclusive Moonburrow writer/device session for Codex, Claude Code or a human.

An OS file lock is authoritative, not the metadata file or an old PID. The
lock is shared across checkouts on this Windows account. No device endpoints,
pairing codes or signing credentials are stored. Keep hold alive in a terminal;
run commands through run so ADB/build helpers can verify the session capability.
"""
from datetime import datetime, timezone
from pathlib import Path
import argparse
import errno
import json
import os
import subprocess
import sys
import time
import uuid

ROOT = Path(__file__).resolve().parents[1]
SESSION_DIR = Path(os.environ.get('LOCALAPPDATA', str(Path.home()/'.local/share')))/'Moonburrow/AgentSession'
AGENTS = ('codex', 'claude', 'manual')


class LockBusy(RuntimeError):
    pass


class FileLease:
    def __init__(self, path):
        self.path = Path(path)
        self.stream = None

    def acquire(self):
        self.path.parent.mkdir(parents=True, exist_ok=True)
        self.stream = self.path.open('a+b')
        if self.stream.tell() == 0:
            self.stream.write(b'0'); self.stream.flush()
        self.stream.seek(0)
        try:
            if os.name == 'nt':
                import msvcrt
                msvcrt.locking(self.stream.fileno(), msvcrt.LK_NBLCK, 1)
            else:
                import fcntl
                fcntl.flock(self.stream.fileno(), fcntl.LOCK_EX | fcntl.LOCK_NB)
        except OSError as error:
            self.stream.close(); self.stream = None
            if error.errno in (errno.EACCES, errno.EAGAIN, errno.EDEADLK):
                raise LockBusy('Another Moonburrow session owns the workspace/device lease') from None
            raise
        return self

    def close(self):
        if self.stream is None:
            return
        self.stream.seek(0)
        try:
            if os.name == 'nt':
                import msvcrt
                msvcrt.locking(self.stream.fileno(), msvcrt.LK_UNLCK, 1)
            else:
                import fcntl
                fcntl.flock(self.stream.fileno(), fcntl.LOCK_UN)
        finally:
            self.stream.close(); self.stream = None

    def __enter__(self): return self.acquire()
    def __exit__(self, *args): self.close()


def read_record(name):
    path = SESSION_DIR/name
    try:
        result = json.loads(path.read_text(encoding='utf-8'))
        return result if isinstance(result, dict) else {}
    except (FileNotFoundError, ValueError):
        return {}


def write_record(name, value):
    SESSION_DIR.mkdir(parents=True, exist_ok=True)
    temporary = SESSION_DIR/(name+'.'+uuid.uuid4().hex+'.tmp')
    temporary.write_text(json.dumps(value, indent=2)+'\n', encoding='utf-8')
    temporary.replace(SESSION_DIR/name)


def status():
    lock = SESSION_DIR/'exclusive.lock'
    if not lock.exists():
        return {'held': False, 'owner': {}}
    try:
        with FileLease(lock):
            return {'held': False, 'owner': read_record('owner.json')}
    except LockBusy:
        return {'held': True, 'owner': read_record('owner.json')}


def branch():
    return subprocess.check_output(['git', 'branch', '--show-current'], cwd=ROOT, text=True).strip()


def check_checkout():
    name = branch()
    if not name:
        raise RuntimeError('Detached checkout: choose the documented development branch before writing')
    goal = ROOT/'docs/CURRENT_GOAL.md'
    expected = None
    if goal.exists():
        for line in goal.read_text(encoding='utf-8').splitlines():
            if line.startswith('development_branch: '): expected = line.split(': ', 1)[1].strip()
    if name in ('main', 'master') and expected != name:
        raise RuntimeError('Main is not the active development branch. Read docs/CURRENT_GOAL.md; do not resume from outdated main.')
    return name


def owned(agent, validate_checkout=True):
    if agent not in AGENTS:
        raise RuntimeError('Choose codex, claude or manual as the session owner')
    result = status(); owner = result['owner']
    if not result['held'] or owner.get('agent') != agent:
        raise RuntimeError('No exclusive session held by '+agent+'; claim hold before writing or controlling ADB')
    if owner.get('released_utc'):
        raise RuntimeError('The owner is releasing this session; wait for the next claim')
    if Path(owner.get('workspace', '')).resolve() != ROOT:
        raise RuntimeError('The active Moonburrow session belongs to another checkout; hand off first')
    if not owner.get('session_id'):
        raise RuntimeError('Bootstrap session must be handed over to the formal session holder')
    if validate_checkout:
        check_checkout()
    return owner


def assert_active(validate_checkout=True):
    agent = os.environ.get('MOONBURROW_AGENT')
    if not agent:
        raise RuntimeError('Use tools/agent_session.py run --agent NAME -- COMMAND under an exclusive hold')
    owner = owned(agent, validate_checkout=validate_checkout)
    if os.environ.get('MOONBURROW_AGENT_SESSION') != owner['session_id']:
        raise RuntimeError('Session capability is absent/stale; restart this command through agent_session run')
    return owner


def hold(agent, stop_event=None, checkout_only=False):
    current_branch = branch() if checkout_only else check_checkout()
    with FileLease(SESSION_DIR/'exclusive.lock'):
        owner = {'format': 1, 'agent': agent, 'pid': os.getpid(), 'workspace': str(ROOT),
            'branch_at_acquisition': current_branch, 'session_id': uuid.uuid4().hex,
            'checkout_only_at_acquisition': checkout_only,
            'started_utc': datetime.now(timezone.utc).isoformat()}
        write_record('owner.json', owner)
        print('Exclusive Moonburrow session held by '+agent+'. Release only after checkpointing and stopping owned app work.', flush=True)
        if checkout_only:
            print('Checkout repair only until the documented development branch is selected; builds/ADB remain guarded.',flush=True)
        try:
            while stop_event is None or not stop_event.is_set():
                request = read_record('release-request.json')
                if request.get('session_id') == owner['session_id'] and request.get('agent') == agent:
                    break
                time.sleep(.25)
        except KeyboardInterrupt:
            pass
        finally:
            owner['released_utc'] = datetime.now(timezone.utc).isoformat()
            write_record('owner.json', owner)
        print('Exclusive Moonburrow session released.', flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest='action', required=True)
    commands.add_parser('status')
    commands.add_parser('assert-owner')
    for action in ['hold', 'run', 'release']:
        command = commands.add_parser(action)
        command.add_argument('--agent', required=True, choices=AGENTS)
        if action == 'hold': command.add_argument('--checkout-only', action='store_true', help='Acquire ownership to repair an outdated/detached checkout; no builds/ADB until branch validation passes')
        if action == 'run': command.add_argument('command', nargs=argparse.REMAINDER)
        if action == 'release': command.add_argument('--owner-confirmed-stopped', action='store_true', help='Human recovery only after confirming the former agent has stopped writing/device work')
    args = parser.parse_args()
    if args.action == 'status':
        result = status()
        result['owner'] = {k:v for k,v in result['owner'].items() if k != 'session_id'}
        print(json.dumps(result, indent=2))
    elif args.action == 'hold':
        hold(args.agent, checkout_only=args.checkout_only)
    elif args.action == 'assert-owner':
        assert_active(); print('Exclusive agent session verified')
    elif args.action == 'run':
        owner = owned(args.agent)
        command = args.command[1:] if args.command[:1] == ['--'] else args.command
        if not command: raise RuntimeError('Supply a command after --')
        env = dict(os.environ, MOONBURROW_AGENT=args.agent, MOONBURROW_AGENT_SESSION=owner['session_id'])
        raise SystemExit(subprocess.run(command, cwd=ROOT, env=env).returncode)
    elif args.action == 'release':
        owner = owned(args.agent, validate_checkout=False)
        if not args.owner_confirmed_stopped:
            assert_active(validate_checkout=False)
        write_record('release-request.json', {'agent': args.agent, 'session_id': owner['session_id']})
        print('Release requested; confirm the holder exits before the next agent claims the session')


if __name__ == '__main__':
    main()
