"""Sample Moonburrow-only memory and SurfaceFlinger presentation over time.

No device settings change. Each FPS window is the app surface's recent ring
buffer, not a continuous frame trace or a claim about input latency.
"""
from pathlib import Path
from datetime import datetime, timezone
import argparse
import json
import re
import shlex
import time
from android_device_qa import Device, PACKAGE, ROOT


def percentile(values,fraction):
    return sorted(values)[round((len(values)-1)*fraction)] if values else None


def sample(device):
    device.foreground()

    pid = device.pid()
    if pid is None: raise RuntimeError('Moonburrow has no running process')
    memory = device.shell('dumpsys','meminfo',device.package)
    values = {}
    for label in ['TOTAL PSS','TOTAL RSS','TOTAL SWAP PSS']:
        match = re.search(re.escape(label)+r':\s*(\d+)',memory)
        values[label.lower().replace(' ','_')+'_kib'] = int(match[1]) if match else None
    surfaces = [name for name in device.shell('dumpsys','SurfaceFlinger','--list').splitlines()
        if name.startswith('SurfaceView['+device.package+'/') and '(BLAST)' in name]
    frame = {'available':False}
    if len(surfaces) == 1:
        data = device.shell('dumpsys','SurfaceFlinger','--latency',shlex.quote(surfaces[0]))
        lines = data.splitlines()
        # Android 13 FrameTracker.cpp: desired, actual-present, frame-ready.
        # INT64_MAX marks a pending fence and must not be counted as a frame.
        actual = sorted(set(int(parts[1]) for line in lines[1:]
            if len(parts:=line.split())==3 and all(p.isdigit() for p in parts)
            and 0 < int(parts[1]) < 2**63-1))
        if len(actual) >= 3:
            intervals = [(b-a)/1e6 for a,b in zip(actual,actual[1:])]
            frame = {'available':True,'display_period_ns':int(lines[0]),
                'frames':len(actual),'latest_present_ns':actual[-1],
                'window_seconds':(actual[-1]-actual[0])/1e9,
                'present_fps':(len(actual)-1)*1e9/(actual[-1]-actual[0]),
                'interval_p50_ms':percentile(intervals,.5),
                'interval_p95_ms':percentile(intervals,.95),
                'max_interval_ms':max(intervals)}
    return {'utc':datetime.now(timezone.utc).isoformat(),'pid':int(pid),'memory':values,'frame_window':frame}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--serial')
    parser.add_argument('--seconds',type=int,default=600)
    parser.add_argument('--interval',type=int,default=30)
    parser.add_argument('--label',default='idle')
    parser.add_argument('--output',type=Path,default=ROOT/'.tools/android-qa')
    args = parser.parse_args()
    if args.seconds < 1 or not 1 <= args.interval <= 60: parser.error('Use positive seconds and 1–60s interval')
    if not re.fullmatch(r'[\w-]+',args.label): parser.error('Use a plain scenario label')
    device = Device(args.serial)
    before = device.save_bytes()
    before_state = json.loads(before) if before else None
    args.output.mkdir(parents=True,exist_ok=True)
    report_path = args.output/(datetime.now(timezone.utc).strftime('%Y%m%d-%H%M%S')+'-'+args.label+'-idle.json')
    report = {'label':args.label,'requested_seconds':args.seconds,'samples':[],
        'scope':'Only Moonburrow foreground memory and recent app-surface frame windows; no continuous trace or full-device benchmark',
        'fixture':{'familiar_count':len(before_state['familiars']),
            'owned_decor_count':len(before_state['owned_decor']),'placement_count':len(before_state['placements']),
            'board_occupied':sum(bool(x) for x in before_state['board']),
            'settings':before_state['settings']} if before_state else None}
    started = time.monotonic()
    elapsed = 0.0
    deadline = started
    while True:
        time.sleep(max(0,deadline-time.monotonic()))
        row = sample(device)
        elapsed = time.monotonic()-started
        row['elapsed_seconds'] = elapsed
        if report['samples'] and row['frame_window']['available']:
            row['frame_window']['fresh_since_previous'] = row['frame_window']['latest_present_ns'] != report['samples'][-1]['frame_window'].get('latest_present_ns')
        report['samples'].append(row)
        report_path.write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8',newline='\n')
        print(json.dumps({'elapsed_s':round(elapsed,1),**row['memory'],'frame_window':row['frame_window']}),flush=True)
        if elapsed >= args.seconds: break
        deadline = min(deadline+args.interval,started+args.seconds)
    after = device.save_bytes()
    report['elapsed_seconds'] = elapsed
    report['save_semantically_unchanged'] = (json.loads(after) if after else None) == before_state
    report['completed'] = True
    report['pids_seen'] = sorted(set(row['pid'] for row in report['samples']))
    report_path.write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8',newline='\n')
    if not report['save_semantically_unchanged']: raise RuntimeError('Progress changed during idle probe; inspect retained report')
    print('Completed:',report_path,flush=True)


if __name__ == '__main__':
    main()
