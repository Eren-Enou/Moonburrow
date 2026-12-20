"""Preview the real app at a phone's shape and pixel count, without a visible window.

    python tools/agent_session.py run --agent claude -- \
        python tools/viewport_review.py s26-ultra [--screens home,keeper_view] [--out DIR]

Godot needs a window to draw with the graphics card, so this gives it one on a
separate, hidden Windows desktop that is never shown. The phones below are
only for reviewing: nothing in the game reads them, and the game lays itself
out from whatever window it is given.

This is a stand-in for an emulator (the PC has no hypervisor driver). It shows
layout, cropping and art sharpness faithfully. It cannot show the panel's
colour, brightness, speed, the camera hole's exact place or Android itself.
"""
import argparse
import ctypes
from ctypes import wintypes
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
GODOT = ROOT / '.tools/godot/Godot_v4.5.2-stable_win64_console.exe'
if not GODOT.exists():
    # A linked worktree uses the main checkout's Godot, as run_checks.ps1 does.
    GODOT = Path(subprocess.run(['git', 'rev-parse', '--path-format=absolute', '--git-common-dir'], cwd=ROOT, capture_output=True, text=True, check=True).stdout.strip()).parent / GODOT.relative_to(ROOT)
PHONES = {
    's26-ultra': (1440, 3120),      # primary presentation target, full resolution
    's26-ultra-fhd': (1080, 2340),  # the same phone at Samsung's lower screen setting
    'moto-g': (720, 1600),          # compatibility and performance target
    'short-16x9': (1080, 1920),     # the shortest shape still supported
}
# Pixels the camera hole takes from the top. A guess until the phones say so
# themselves; --cutout overrides it.
CUTOUTS = {'s26-ultra': 130, 's26-ultra-fhd': 98, 'moto-g': 64}
DESKTOP = 'MoonburrowReview'
GENERIC_ALL = 0x10000000
CREATE_NO_WINDOW = 0x08000000
WAIT_TIMEOUT = 0x102


class STARTUPINFO(ctypes.Structure):
    _fields_ = [('cb', wintypes.DWORD), ('lpReserved', wintypes.LPWSTR), ('lpDesktop', wintypes.LPWSTR),
                ('lpTitle', wintypes.LPWSTR), ('dwX', wintypes.DWORD), ('dwY', wintypes.DWORD),
                ('dwXSize', wintypes.DWORD), ('dwYSize', wintypes.DWORD), ('dwXCountChars', wintypes.DWORD),
                ('dwYCountChars', wintypes.DWORD), ('dwFillAttribute', wintypes.DWORD), ('dwFlags', wintypes.DWORD),
                ('wShowWindow', wintypes.WORD), ('cbReserved2', wintypes.WORD), ('lpReserved2', ctypes.c_void_p),
                ('hStdInput', wintypes.HANDLE), ('hStdOutput', wintypes.HANDLE), ('hStdError', wintypes.HANDLE)]


class PROCESS_INFORMATION(ctypes.Structure):
    _fields_ = [('hProcess', wintypes.HANDLE), ('hThread', wintypes.HANDLE),
                ('dwProcessId', wintypes.DWORD), ('dwThreadId', wintypes.DWORD)]


def run_hidden(command, seconds):
    """Runs a program whose windows live on a desktop that is never shown."""
    user = ctypes.WinDLL('user32', use_last_error=True)
    kernel = ctypes.WinDLL('kernel32', use_last_error=True)
    user.CreateDesktopW.restype = wintypes.HANDLE
    user.CreateDesktopW.argtypes = [wintypes.LPCWSTR, wintypes.LPCWSTR, ctypes.c_void_p, wintypes.DWORD, wintypes.DWORD, ctypes.c_void_p]
    user.CloseDesktop.argtypes = [wintypes.HANDLE]
    kernel.WaitForSingleObject.argtypes = [wintypes.HANDLE, wintypes.DWORD]
    kernel.GetExitCodeProcess.argtypes = [wintypes.HANDLE, ctypes.POINTER(wintypes.DWORD)]
    kernel.CloseHandle.argtypes = [wintypes.HANDLE]
    desktop = user.CreateDesktopW(DESKTOP, None, None, 0, GENERIC_ALL, None)
    if not desktop:
        # Never fall back to the visible desktop.
        raise SystemExit(f'No hidden desktop could be made (error {ctypes.get_last_error()}). Nothing was run.')
    try:
        start = STARTUPINFO()
        start.cb = ctypes.sizeof(start)
        start.lpDesktop = DESKTOP
        child = PROCESS_INFORMATION()
        line = ctypes.create_unicode_buffer(subprocess.list2cmdline([str(part) for part in command]))
        if not kernel.CreateProcessW(None, line, None, None, False, CREATE_NO_WINDOW, None, str(ROOT), ctypes.byref(start), ctypes.byref(child)):
            raise SystemExit(f'Godot did not start (error {ctypes.get_last_error()}).')
        try:
            if kernel.WaitForSingleObject(child.hProcess, seconds * 1000) == WAIT_TIMEOUT:
                subprocess.run(['taskkill', '/PID', str(child.dwProcessId), '/T', '/F'], capture_output=True, check=False)
                return None
            code = wintypes.DWORD()
            kernel.GetExitCodeProcess(child.hProcess, ctypes.byref(code))
            return code.value
        finally:
            kernel.CloseHandle(child.hThread)
            kernel.CloseHandle(child.hProcess)
    finally:
        user.CloseDesktop(desktop)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('phone', help='one of %s, or WIDTHxHEIGHT' % ', '.join(PHONES))
    parser.add_argument('--screens', default='', help='only these, separated by commas')
    parser.add_argument('--out', type=Path, default=None)
    parser.add_argument('--cutout', type=int, default=None, help='pixels held back at the top for the camera')
    parser.add_argument('--script', default='tools/viewport_review.gd', help='tests/tale_walk_test.gd draws every page of every tale (--screens names tales)')
    parser.add_argument('--seconds', type=int, default=240)
    args = parser.parse_args()
    if sys.platform != 'win32':
        raise SystemExit('This uses a hidden Windows desktop; elsewhere, run viewport_review.gd under a virtual display.')
    size = PHONES.get(args.phone) or tuple(int(part) for part in args.phone.split('x'))
    out = (args.out or ROOT / '.tools/viewport-review' / args.phone).resolve()
    out.mkdir(parents=True, exist_ok=True)
    (out / 'report.json').unlink(missing_ok=True)
    log = out / 'godot.log'
    command = [GODOT, '--path', ROOT, '--rendering-driver', 'opengl3', '--audio-driver', 'Dummy', '--resolution', '320x320',
               '--log-file', log, '--script', args.script, '--', size[0], size[1], out.as_posix(),
               CUTOUTS.get(args.phone, 0) if args.cutout is None else args.cutout, args.screens]
    code = run_hidden(command, args.seconds)
    if code is None:
        print(f'Stopped after {args.seconds} s; see {log}')
        return 1
    done = (out / 'report.json').is_file()
    # A script error can leave an earlier screen's picture under the wrong name.
    errors = [line for line in log.read_text(encoding='utf-8', errors='replace').splitlines() if 'ERROR' in line] if log.is_file() else ['no log']
    print(f'exit {code}; {"finished" if done else "NOT finished"}; {len(list(out.glob("*.png")))} pictures in {out}')
    for line in errors:
        print(line)
    return 0 if code == 0 and done and not errors else 1


if __name__ == '__main__':
    sys.exit(main())
