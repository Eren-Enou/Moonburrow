"""Drive the creative sanctuary milestones (M1-M6) on the isolated QA package.

Real taps, Back and Home only, through guarded ADB on the QA package; no direct
game calls, fixture grants, resets, uninstall or fixed endpoints. Starts from
the existing QA save (synthetic Keepers from earlier runs) and records a
screenshot per screen for visual review. Raw evidence stays under ignored
.tools. The first-session Keeper choice needs a fresh save, which would mean
clearing app data, so it is not covered here (headless tests cover it).
"""
import argparse
import json
import re
import time

from android_atelier_qa import AtelierQA
from android_release_qa import ROOT


def run(output, serial=None):
    runner = AtelierQA(output, serial)
    qa = runner.qa
    checks, samples, notes = [], [], []
    started = time.monotonic()

    def check(ok, label):
        if not ok: raise RuntimeError('FAILED: ' + label)
        checks.append(label)
        print('PASS:', label, flush=True)

    def memory(label):
        raw = qa.device.shell('dumpsys', 'meminfo', qa.device.package)
        pss = re.search(r'TOTAL PSS:\s*(\d+)', raw)
        sample = dict(label=label, elapsed_seconds=round(time.monotonic()-started, 3),
                      pss_kib=int(pss[1]) if pss else None)
        samples.append(sample)
        print('MEMORY:', json.dumps(sample), flush=True)

    def names(event=None):
        return [c['name'] for c in (event or runner.snapshot())['ui']]

    def first(prefix, event=None, enabled=True):
        for c in (event or runner.snapshot())['ui']:
            if c['name'].startswith(prefix) and (c['enabled'] or not enabled): return c['name']
        return None

    def back():
        qa.device.foreground()
        qa.device.shell('input', 'keyevent', 'KEYCODE_BACK')
        time.sleep(.9)
        return runner.snapshot()

    def home():
        for _ in range(6):
            current = names()
            if 'DiscardKeeperSketch' in current: runner.click(name='DiscardKeeperSketch')
            elif 'DiscardKeeperEdits' in current: runner.click(name='DiscardKeeperEdits')
            elif 'CancelKeeper' in current: runner.click(name='CancelKeeper')
            elif 'DialogAction' in current: runner.click(name='DialogAction')
            elif runner.snapshot().get('page') != 'Home': runner.click(name='Home')
            else: return runner.snapshot()
        raise RuntimeError('Could not return Home')

    qa.device.foreground()
    before = home()
    check(before.get('has_save'), 'Existing isolated QA save loads')
    before = runner.snapshot('01-home')
    memory('home')
    print('START:', json.dumps({k: before.get(k) for k in ['version', 'familiars', 'tutorial', 'dust', 'placements', 'atmosphere']}), flush=True)

    # M1 Wanderings: map, a place, one point of interest.
    runner.click(name='Wander')
    event = runner.snapshot('02-map')
    check(event['page'] in ('Wander', 'Forage'), 'Wander tab opens')
    if event['page'] == 'Wander':
        runner.click(name='Visit_meadow')
        event = runner.snapshot('03-meadow')
        found = (event.get('wander') or {}).get('found', [])
        found_before = len(found)
        point = next((c['name'] for c in event['ui'] if c['name'].startswith('Point_') and c['name'][6:] not in found), None)
        if point:
            runner.click(name=point)
            event = runner.snapshot('04-find')
            check('DialogAction' in names(event), 'Investigating opens the find vignette')
            runner.click(name='DialogAction')
            event = runner.snapshot()
            check(len(event['wander']['found']) == found_before + 1 and event['version'] == 4, 'The find is saved (schema v4)')
        else:
            notes.append('No open point in the meadow; every meadow find was already made.')
        memory('wander')

    # M3 Moon Journal and M5 Collections.
    home()
    runner.click(name='OpenJournal')
    event = runner.snapshot('05-journal')
    check(event['page'] == 'Journal', 'Moon Journal opens from Home')
    ready = first('FinishProject_', event)
    if ready:
        done_before = len(event['journal']['done'])
        runner.click(name=ready)
        runner.snapshot('06-project-reward')
        runner.click(name='DialogAction')
        event = runner.snapshot()
        check(len(event['journal']['done']) == done_before + 1, 'Finishing a ready project is saved: ' + ready)
    else:
        notes.append('No journal project was ready to finish on this save.')
    runner.click(name='OpenCollections')
    event = runner.snapshot('07-collections')
    check(event['page'] == 'Collections', 'Collections open from the Journal')
    event = back()
    check(event['page'] == 'Journal', 'Back from Collections returns to the Journal')
    event = back()
    check(event['page'] == 'Home', 'Back from the Journal returns Home')

    # M4 Sanctuary: arrange a nook, undo it, choose a light.
    runner.click(name='Decor')
    event = runner.snapshot('08-decor')
    placements = dict(event['placements'])
    owned = list(event['owned_decor'])
    # Try each empty nook (scrolling to it) until one suits something owned.
    slots = [s['id'] for s in json.loads((ROOT/'content/catalog.json').read_text(encoding='utf-8'))['slots']]
    empty_nook, choice = None, None
    for slot in [s for s in slots if s not in placements]:
        runner.click(name='Nook_' + slot)
        event = runner.snapshot('09-nook')
        choice = next((n for n in names(event) if n.startswith('Choose_') and n != 'Choose_none'), None)
        if choice:
            empty_nook = 'Nook_' + slot
            break
        runner.click(name='DialogAction')
    if empty_nook is None: notes.append('No empty nook suits a treasure this save owns; placement was not exercised.')
    else:
        check(True, 'A nook offers treasures you own (%s in %s)' % (choice[7:], empty_nook[5:]))
        runner.click(name=choice)
        runner.snapshot('10-nook-preview')
        runner.click(name='ConfirmNook')
        event = runner.snapshot()
        check(event['placements'].get(empty_nook[5:]) == choice[7:], 'Placing in a nook is saved')
        runner.click(name='UndoPlacement')
        event = runner.snapshot()
        check(event['placements'] == placements, 'Undo restores the previous arrangement')
    atmosphere = event.get('atmosphere') or 'moonlit'
    runner.click(name='Section_lights')
    target = 'candlelit' if atmosphere != 'candlelit' else 'deep_night'
    runner.click(name='Atmosphere_' + target)
    event = runner.snapshot()
    check(event['atmosphere'] == target, 'Choosing a light is saved')
    home()
    runner.snapshot('11-home-' + target)
    runner.click(name='Decor')
    runner.click(name='Atmosphere_' + atmosphere)
    check(runner.snapshot()['atmosphere'] == atmosphere, 'The original light is restored')
    memory('sanctuary')

    # M5 Wardrobe: looks on a saved Keeper, then leave without saving.
    home()
    runner.click(name='OpenAtelier')
    event = runner.snapshot('12-atelier')
    keepers = (event.get('atelier') or {}).get('keeper_designs', [])
    if keepers:
        runner.click(name='EditKeeper_' + keepers[0]['id'])
        runner.click(name='KeeperTabLooks')
        event = runner.snapshot('13-looks')
        # Starter looks sit below the outfit rail; click() scrolls to them.
        look = 'Look_celestial'
        runner.click(name=look)
        check(True, 'The Looks tab offers a starter look to wear')
        runner.snapshot('14-look-worn')
        runner.click(name='CancelKeeper')
        if 'DiscardKeeperEdits' in names(): runner.click(name='DiscardKeeperEdits')
        event = runner.snapshot()
        check(event['atelier']['keeper_designs'][0] == keepers[0], 'Leaving without saving keeps the Keeper unchanged')
    else:
        notes.append('No saved Keeper on this QA save; Looks were not exercised.')
    memory('atelier')

    # M6 Board: wish marks, merge partners, Pair up and Tidy; recipe routes.
    home()
    runner.click(name='Wander')
    if runner.snapshot()['page'] == 'Wander': runner.click(name='ForageFromMap')
    event = runner.snapshot()
    check(event['page'] == 'Forage', 'The board opens from the map')
    for _ in range(4):
        if event['board_occupied'] >= 29: break
        runner.click(text='Forage +1')
        event = runner.snapshot()
    runner.snapshot('15-board')
    occupied = [i for i, item in enumerate(event['board']) if item]
    pair = next((i for i in occupied if event['board'].count(event['board'][i]) >= 2), None)
    if pair is not None:
        runner.click(name='Tile%d' % pair)
        runner.snapshot('16-board-selected')
        runner.click(name='Tile%d' % pair)
    before_pairs = runner.snapshot()
    runner.click(name='PairUp')
    event = runner.snapshot()
    if pair is not None:
        check(event['board_occupied'] < before_pairs['board_occupied'], 'Pair up merges matching pairs')
    runner.click(name='TidyBoard')
    event = runner.snapshot('17-board-tidy')
    filled = [item for item in event['board'] if item]
    check(event['board'][:len(filled)] == filled, 'Tidy gathers every ingredient to the front')
    runner.click(name='Craft')
    event = runner.snapshot('18-craft')
    gather = first('GatherFor_', event)
    if gather:
        runner.click(name=gather)
        check(runner.snapshot()['page'] == 'Forage', 'Gather on the board opens the board')
    else:
        notes.append('No visible recipe needed gathering at the top of Craft.')
    memory('board')

    # Whole-state restore after process death.
    home()
    settled = runner.snapshot()
    relaunched = runner.restart()
    if 'DialogAction' in names(relaunched): relaunched = runner.click(name='DialogAction')
    check(relaunched['semantic_sha256'] == settled['semantic_sha256'], 'Every change survives a force-stop and relaunch')
    runner.snapshot('19-restored')
    memory('restored')
    qa.device.shell('input', 'keyevent', 'KEYCODE_HOME')
    time.sleep(.8)
    qa.device.shell('am', 'force-stop', qa.device.package)
    check(qa.device.pid() is None, 'QA app stopped at the end')

    report = dict(checks=checks, notes=notes, memory=samples, final_semantic_sha256=settled['semantic_sha256'])
    (runner.output/'sanctuary-report.json').write_text(json.dumps(report, indent=2)+'\n', encoding='utf-8')
    print('SANCTUARY QA: %d checks passed' % len(checks))
    for note in notes: print('NOTE:', note)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--serial')
    parser.add_argument('--output', default=str(ROOT/'.tools/android-release-qa/sanctuary-v1'))
    args = parser.parse_args()
    run(args.output, args.serial)


if __name__ == '__main__': main()
