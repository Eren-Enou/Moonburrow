"""Run the unchanged shared suite in an ignored, separate-user-data host fixture.

Usage: agent_session.py run --agent codex -- python <this file>
No ADB, production save access, project mutation, windows or audio output.
Tracked production inputs are copied, never linked or edited in place.
"""
from pathlib import Path
import json
import os
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[3]
OUT = Path(__file__).resolve().parent
STAGE = ROOT / '.tools/art-work/v3/host-regression'

def main():
    common = Path(subprocess.check_output(['git','rev-parse','--path-format=absolute',
                                          '--git-common-dir'],cwd=ROOT,text=True).strip())
    godot = common.parent / '.tools/godot/Godot_v4.5.2-stable_win64_console.exe'
    if not godot.is_file():
        raise SystemExit('Pass setup request to the app workstream: shared Godot not found.')
    STAGE.mkdir(parents=True,exist_ok=True)
    paths = subprocess.check_output(['git','ls-files','-z'],cwd=ROOT).decode().split('\0')
    for name in paths:
        if not name or name.startswith('docs/'):
            continue
        source = ROOT / name
        if source.is_file():
            dest = STAGE / name
            dest.parent.mkdir(parents=True,exist_ok=True)
            shutil.copy2(source,dest)
    project = STAGE / 'project.godot'
    text = project.read_text(encoding='utf-8')
    assert 'config/name="Moonburrow"' in text
    project.write_text(text.replace('config/name="Moonburrow"',
        'config/name="Moonburrow"\nconfig/use_custom_user_dir=true\n'
        'config/custom_user_dir_name="Moonburrow-Art-PilotV3-HostChecks"'),encoding='utf-8')
    shim = STAGE / 'godot_fixture.py'
    shim.write_text('import subprocess, sys\n'
        'args = sys.argv[1:]\n'
        'if "--path" not in args: raise SystemExit("Missing project path")\n'
        'args[args.index("--path")+1] = '+repr(str(STAGE))+'\n'
        'raise SystemExit(subprocess.call(['+repr(str(godot))+', '
        '"--headless", "--audio-driver", "Dummy"] + args))\n',encoding='utf-8')
    wrapper = STAGE / 'dummy-godot.cmd'
    wrapper.write_text('@echo off\n"'+sys.executable+'" "'+str(shim)+'" %*\n',encoding='utf-8')
    command = ['powershell','-NoProfile','-File','tools/run_checks.ps1','-Godot',str(wrapper)]
    # Ownership checks and Python host tests run in the real held worktree.
    # Only Godot's --path is redirected to the copied fixture. Do not change
    # agent_session or fabricate an ownership capability for a staging folder.
    # Windows PowerShell drops inherited empty environment values. The desktop
    # supplies an empty Git command-config value, leaving COUNT without VALUE_0.
    # Host tests only query Git metadata, so omit that optional command-config
    # array for this child. Keep all ownership capabilities and normal config.
    env = {k:v for k,v in os.environ.items() if not k.startswith('GIT_CONFIG_')}
    result = subprocess.run(command,cwd=ROOT,env=env,stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT,text=True)
    log = result.stdout
    (ROOT/'.tools/art-work/v3/host-regression.log').write_text(log,encoding='utf-8')
    passed = result.returncode == 0 and 'All requested Moonburrow checks' in log
    # Keep curated test outcomes only, never an unfiltered device/private log.
    outcomes = [line for line in log.splitlines() if any(token in line for token in
                ['passed','PASS','RESTORE:','PROCESS SAVE:','Ran ','OK','ERROR:','FAIL:', '0 failures'])]
    report = {'suite':'unchanged tools/run_checks.ps1', 'passed':passed,
              'exit_code':result.returncode,'date':'2026-12-08',
              'baseline':subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip(),
              'isolation':'copied tracked inputs; custom host user directory; headless Dummy; no ADB',
              'outcomes':outcomes,
              'not_evidence_of':['Android runtime','new modular components','human art acceptance']}
    (OUT/'host-checks.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8')
    print(log[-16000:])
    if not passed:
        raise SystemExit(result.returncode or 1)

if __name__ == '__main__':
    main()
