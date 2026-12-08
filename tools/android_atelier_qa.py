"""Real-input Atelier QA helpers for the isolated release-engine package.

Requires the active agent lease and the staged read-only UI oracle. No direct
game-state mutation, fixture grants, uninstall, clear or fixed wireless endpoint.
Raw results remain under ignored .tools. All taps require exact QA foreground.
"""
import argparse
import json
import re
import time
from pathlib import Path

from android_release_qa import ReleaseQA, ROOT


class AtelierQA:
    def __init__(self, output, serial=None):
        self.qa = ReleaseQA(serial, Path(output))
        self.output = self.qa.output
        self.steps = []

    def snapshot(self, label=None):
        event = self.qa.oracle()
        (self.output/'latest-oracle.json').write_text(json.dumps(event, indent=2)+'\n', encoding='utf-8')
        if label:
            if not re.fullmatch(r'[a-zA-Z0-9_-]+', label): raise ValueError('Plain evidence label required')
            (self.output/(label+'.json')).write_text(json.dumps(event, indent=2)+'\n', encoding='utf-8')
            self.qa.device.capture(self.output/(label+'.png'))
        return event

    def find(self, name=None, text=None):
        return next((c for c in self.snapshot().get('ui', [])
                     if (name is None or c['name'] == name) and (text is None or c['text'] == text)), None)

    def click(self, name=None, text=None, scroll=True):
        # Search the current scroll region in both directions; no offscreen taps.
        control = self.find(name, text)
        if control is None and scroll:
            width, height = self.qa.device.screen_size()
            for direction in [1, -1]:
                for _ in range(10):
                    y1, y2 = (.62, .34) if direction == 1 else (.34, .62)
                    self.qa.device.input('swipe', [width//2, int(height*y1), width//2, int(height*y2), 350])
                    time.sleep(.65)
                    control = self.find(name, text)
                    if control: break
                if control: break
        if not control: raise RuntimeError('Visible control not found: '+str((name, text)))
        # A tap during fling momentum is consumed as a scroll stop. After any
        # swipe, wait until the control's position is stable before tapping.
        for _ in range(6):
            time.sleep(.5)
            settled = self.find(name, text)
            if settled is None: break
            if (settled['x'], settled['y']) == (control['x'], control['y']):
                control = settled
                break
            control = settled
        if not control['enabled']: raise RuntimeError('Control is disabled: '+str((name, text)))
        self.qa.device.input('tap', [control['x'], control['y']])
        time.sleep(.65)
        self.qa.guard_main()
        self.steps.append(dict(name=name, text=text))
        self.record_steps()
        return self.snapshot()

    def name(self, title):
        if not re.fullmatch(r'[A-Za-z0-9_-]{1,40}', title): raise ValueError('Use a bounded synthetic ASCII fixture name')
        self.click(name='CharacterName')
        self.qa.device.foreground()
        self.qa.device.shell('input', 'text', title)
        self.qa.device.shell('input', 'keyevent', 'KEYCODE_BACK')
        time.sleep(.8)
        if self.snapshot().get('page') != 'Atelier': raise RuntimeError('Keyboard Back left the editor')

    def restart(self):
        self.qa.device.foreground()
        self.qa.device.shell('input', 'keyevent', 'KEYCODE_HOME')
        time.sleep(.8)
        self.qa.device.shell('am', 'force-stop', self.qa.device.package)
        if self.qa.device.pid() is not None: raise RuntimeError('QA process remained after stop')
        self.qa.device.shell('am', 'start', '-W', '-n', self.qa.device.activity)
        time.sleep(2)
        return self.snapshot()

    def record_steps(self):
        (self.output/'input-steps.json').write_text(json.dumps(self.steps, indent=2)+'\n', encoding='utf-8')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--serial')
    parser.add_argument('--output', type=Path, default=ROOT/'.tools/android-release-qa/atelier-v2')
    sub = parser.add_subparsers(dest='action', required=True)
    sub.add_parser('snapshot').add_argument('label')
    click = sub.add_parser('click')
    click.add_argument('--name')
    click.add_argument('--text')
    sub.add_parser('name').add_argument('title')
    sub.add_parser('restart')
    args = parser.parse_args()
    runner = AtelierQA(args.output, args.serial)
    if args.action == 'snapshot': event = runner.snapshot(args.label)
    elif args.action == 'click':
        if not args.name and not args.text: parser.error('click requires --name or --text')
        event = runner.click(args.name, args.text)
    elif args.action == 'name': runner.name(args.title); event = runner.snapshot()
    else: event = runner.restart()
    runner.record_steps()
    print(json.dumps(event, indent=2))


if __name__ == '__main__': main()
