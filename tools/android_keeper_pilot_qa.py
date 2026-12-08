"""Exercise the QA-only Keeper art viewer through real ADB taps.

This validates a composition pilot, never claims a playable Keeper editor or
human art approval. Preserves both committed game states; no direct game calls,
fixture grants, reset, uninstall, fixed endpoint or personal-data access.
"""
import argparse
import hashlib
import json
import re
import time
from pathlib import Path

from android_atelier_qa import AtelierQA
from android_release_qa import ROOT


def run(output, serial=None, cycles=12):
    if not 0 <= cycles <= 36: raise ValueError('Use a bounded 0–36 repeated-view count')
    runner = AtelierQA(output, serial)
    qa = runner.qa
    before = runner.snapshot('before-pilot')
    if not before.get('has_save'): raise RuntimeError('Use an existing isolated QA save; no fixture will be created here')
    original_pid = qa.device.pid()
    checks, samples = [], []

    def check(ok, label):
        if not ok: raise RuntimeError(label)
        checks.append(label)
        print('PASS:', label, flush=True)

    def unchanged(event):
        check(event.get('semantic_sha256') == before['semantic_sha256'], 'Full committed game meaning unchanged')
        if before.get('v1_original_byte_sha256'):
            check(event.get('v1_original_byte_sha256') == before['v1_original_byte_sha256'], 'Immutable original-v1 backup unchanged')
        qa.guard_main()

    def memory(label):
        raw = qa.device.shell('dumpsys', 'meminfo', qa.device.package)
        (qa.output/(label+'-memory.txt')).write_text(raw, encoding='utf-8')
        pss = re.search(r'TOTAL PSS:\s*(\d+)', raw)
        rss = re.search(r'TOTAL RSS:\s*(\d+)', raw)
        sample = dict(label=label, elapsed_seconds=round(time.monotonic()-started, 3),
                      same_process=qa.device.pid() == original_pid,
                      pss_kib=int(pss[1]) if pss else None, rss_kib=int(rss[1]) if rss else None)
        samples.append(sample)
        print('MEMORY:', json.dumps(sample), flush=True)

    started = time.monotonic()
    memory('before')
    runner.click(name='ReviewKeeperArt')
    image_hashes = []
    for index in range(6):
        event = runner.snapshot('look-'+str(index+1))
        unchanged(event)
        image_hashes.append(hashlib.sha256((qa.output/('look-'+str(index+1)+'.png')).read_bytes()).hexdigest())
        print('CAPTURED LOOK:', index+1, flush=True)
        runner.click(name='KeeperPilotNext')
    check(len(set(image_hashes)) == 6, 'Six captured viewer frames differ; screenshots still require visual assessment')
    runner.click(name='KeeperPilotCompare')
    unchanged(runner.snapshot('color-isolation-pair'))
    memory('paired')
    for index in range(cycles):
        runner.click(name='KeeperPilotNext')
        if (index+1) % 6 == 0: memory('cycle-'+str(index+1))
    unchanged(runner.snapshot('after-repeated-views'))
    runner.click(name='DialogAction')
    after = runner.snapshot('after-pilot')
    unchanged(after)
    memory('returned-home')
    check(qa.device.pid() == original_pid, 'No process restart during repeated art views')
    restarted = runner.restart()
    unchanged(restarted)
    runner.snapshot('restored-game')
    qa.device.shell('am', 'force-stop', qa.device.package)
    check(qa.device.pid() is None and qa.main.pid() is None, 'Both Moonburrow processes stopped at checkpoint')
    qa.guard_main()
    report = dict(scope='isolated release-engine art viewer; real taps; no Keeper editor/save or human approval',
                  checks=checks, view_cycles=cycles, total_seconds=round(time.monotonic()-started,3),
                  samples=samples, committed_semantic_sha256=before['semantic_sha256'], main_save_byte_equal=True,
                  limitations=['No human artistic or enjoyment acceptance','Sampled PSS/RSS, not GPU/thermal/leak certification',
                               'Instrumented QA, not shipping performance','No new Keeper record migration/editor/acquisition tested'])
    (qa.output/'pilot-report.json').write_text(json.dumps(report, indent=2)+'\n', encoding='utf-8')
    runner.record_steps()
    print('Report:', qa.output/'pilot-report.json', flush=True)
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--serial')
    parser.add_argument('--output', type=Path, default=ROOT/'.tools/android-release-qa/keeper-pilot-v1')
    parser.add_argument('--cycles', type=int, default=12)
    args = parser.parse_args()
    run(args.output, args.serial, args.cycles)


if __name__ == '__main__': main()
