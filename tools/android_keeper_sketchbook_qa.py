"""Drive the saved Keeper Sketchbook on the isolated QA package with real input.

Covers the actual v2->v3 migration on first commit (exact .v2-original),
create/name/edit two independent Keepers, locked-cosmetic refusal, cancel,
duplicate, confirmed delete, framed sanctuary display, Android Back, draft
recovery after process death and whole-state restore. Uses only taps, text
input and Back/Home through guarded ADB; no direct game calls, grants, resets,
uninstall or fixed endpoints. Raw evidence stays under ignored .tools.
"""
import argparse
import json
import re
import time
from pathlib import Path

from android_atelier_qa import AtelierQA
from android_release_qa import ROOT


def run(output, serial=None):
    runner = AtelierQA(output, serial)
    qa = runner.qa
    checks, samples = [], []
    started = time.monotonic()

    def check(ok, label):
        if not ok: raise RuntimeError('FAILED: ' + label)
        checks.append(label)
        print('PASS:', label, flush=True)

    def memory(label):
        raw = qa.device.shell('dumpsys', 'meminfo', qa.device.package)
        (qa.output/(label+'-memory.txt')).write_text(raw, encoding='utf-8')
        pss = re.search(r'TOTAL PSS:\s*(\d+)', raw)
        rss = re.search(r'TOTAL RSS:\s*(\d+)', raw)
        sample = dict(label=label, elapsed_seconds=round(time.monotonic()-started, 3),
                      pss_kib=int(pss[1]) if pss else None, rss_kib=int(rss[1]) if rss else None)
        samples.append(sample)
        print('MEMORY:', json.dumps(sample), flush=True)

    def keepers(event):
        return (event.get('atelier') or {}).get('keeper_designs', [])

    def type_text(control, text):
        if not re.fullmatch(r'[A-Za-z0-9_-]{1,40}', text): raise ValueError('Use bounded synthetic ASCII text')
        runner.click(name=control)
        qa.device.foreground()
        qa.device.shell('input', 'text', text)
        qa.device.shell('input', 'keyevent', 'KEYCODE_BACK')
        time.sleep(.8)
        event = runner.snapshot()
        check(event.get('page') == 'Atelier' and event.get('keeper_draft_present'), 'Keyboard Back keeps the editor and its recovery draft')
        return event

    # Return to Home through real controls if an earlier run left an editor,
    # recovery prompt or dialog open. Only unsaved QA drafts are discarded.
    for _ in range(4):
        names = [c['name'] for c in runner.snapshot()['ui']]
        if 'DiscardKeeperSketch' in names: runner.click(name='DiscardKeeperSketch')
        elif 'DiscardKeeperEdits' in names: runner.click(name='DiscardKeeperEdits')
        elif 'CancelKeeper' in names: runner.click(name='CancelKeeper')
        elif 'DialogAction' in names: runner.click(name='DialogAction')
        elif 'OpenAtelier' not in names and 'Home' in names: runner.click(name='Home')
        else: break
    before = runner.snapshot('before')
    if not before.get('has_save'): raise RuntimeError('Use the existing isolated QA save; no fixture is created here')
    source_version = int(before.get('version') or 0)
    source_byte = before['byte_sha256']
    animal_before = (before.get('atelier') or {}).get('designs')
    displays_before = (before.get('atelier') or {}).get('displays')
    # Works from a fresh v2 source or a later v3 save that already has Keepers.
    existing = keepers(before)
    existing_ids = [k['id'] for k in existing]

    def added(event):
        return [k for k in keepers(event) if k['id'] not in existing_ids]
    memory('before')
    runner.click(name='OpenAtelier')
    hub = runner.snapshot('sketchbook-empty')
    check(any(c['name'] == 'CreateKeeper' for c in hub['ui']), 'Atelier opens on the Keeper sketchbook')
    # Keeper A: real tab/option/color taps and keyboard naming.
    runner.click(name='CreateKeeper')
    for name in ['KeeperPart_rear_curls', 'KeeperPart_fringe_blunt', 'KeeperTabColors', 'KeeperPattern_split',
                 'KeeperChannel_hair_secondary', 'KeeperSwatch_hair_secondary_teal', 'KeeperChannel_eye_left',
                 'KeeperSwatch_eye_left_cobalt', 'KeeperTabFace', 'KeeperFeature_mouth', 'KeeperPart_mouth_fangs', 'KeeperFeature_ears', 'KeeperPart_ears_elf']:
        runner.click(name=name)
    runner.click(name='KeeperTabName')
    editing = type_text('KeeperName', 'QAKeeperA')
    check(editing['byte_sha256'] == source_byte, 'Previewing and naming never touch the committed file')
    runner.snapshot('editor-a')
    memory('editor-a')
    runner.click(name='SaveKeeper')
    saved = runner.snapshot('saved-a')
    runner.click(name='DialogAction')  # a first save opens the finished portrait
    check(len(added(saved)) == 1 and added(saved)[0]['name'] == 'QAKeeperA' and keepers(saved)[:len(existing)] == existing, 'New Keeper commits with its typed name; earlier Keepers unchanged')
    a = added(saved)[0]
    check(a['appearance']['parts'].get('rear_hair') == 'rear_curls' and a['appearance']['hair_pattern'] == 'split'
          and a['appearance']['parts'].get('mouth') == 'mouth_fangs', 'Committed appearance matches tapped choices')
    check(a['appearance']['colors']['eye_left'] != a['appearance']['colors']['eye_right'], 'Independent eye colors persisted')
    check(int(saved.get('version')) == 4, 'Committed save is schema v4')
    if source_version == 3:
        check(saved.get('v3_original_byte_sha256') == source_byte, 'Exact immutable .v3-original preserves the source bytes')
    if source_version >= 3:
        check(saved.get('v2_original_byte_sha256') == before.get('v2_original_byte_sha256'), 'Existing immutable source backup is untouched by later commits')
    if source_version == 2:
        check(saved.get('v2_original_byte_sha256') == source_byte, 'Exact immutable .v2-original preserves the source bytes')
    check(saved['atelier']['designs'] == animal_before and saved['atelier']['displays'] == displays_before, 'Animal designs and guest links are untouched')
    check(not saved.get('keeper_draft_present'), 'Saving clears the Keeper recovery draft')
    # Keeper B, plus locked keepsake refusal.
    runner.click(name='CreateKeeper')
    for name in ['KeeperTabOutfit', 'KeeperPart_celestial_drape', 'KeeperTabExtras', 'KeeperPart_little_horns', 'KeeperPart_keeper_keepsake']:
        runner.click(name=name)
    locked = runner.snapshot('locked-keepsake')
    save_button = next((c for c in locked['ui'] if c['name'] == 'SaveKeeper'), None)
    check(save_button is not None and not save_button['enabled'], 'Locked keepsake previews but cannot be saved')
    runner.click(name='KeeperNone_necklace')
    runner.click(name='KeeperTabName')
    type_text('KeeperName', 'QAKeeperB')
    runner.click(name='SaveKeeper')
    two = runner.snapshot('saved-b')
    runner.click(name='DialogAction')  # a first save opens the finished portrait
    check(len(added(two)) == 2 and added(two)[0] == a, 'Second Keeper is independent of the first')
    b = added(two)[1]
    # Cancel an edit through the dirty prompt.
    runner.click(name='EditKeeper_' + a['id'])
    runner.click(name='KeeperTabBackdrop')
    runner.click(name='KeeperPart_back_prism')
    runner.click(name='CancelKeeper')
    runner.click(name='DiscardKeeperEdits')
    cancelled = runner.snapshot('cancelled')
    check(cancelled['semantic_sha256'] == two['semantic_sha256'], 'Cancel leaves every committed Keeper unchanged')
    # Android Back from a dirty editor must prompt, not discard or exit.
    runner.click(name='EditKeeper_' + b['id'])
    runner.click(name='KeeperTabHair')
    # Choose a value B does not already have, so the draft is genuinely dirty.
    runner.click(name='KeeperPart_rear_crop' if b['appearance']['parts'].get('rear_hair') != 'rear_crop' else 'KeeperPart_rear_bob')
    qa.device.foreground()
    qa.device.shell('input', 'keyevent', 'KEYCODE_BACK')
    time.sleep(.8)
    prompt = runner.snapshot('back-prompt')
    check(any(c['name'] == 'SaveKeeperAndLeave' for c in prompt['ui']) and prompt['semantic_sha256'] == two['semantic_sha256'], 'Back from a dirty editor offers save/discard')
    runner.click(name='DialogAction')
    # Process death with an open draft, then recovery.
    qa.device.foreground()
    qa.device.shell('input', 'keyevent', 'KEYCODE_HOME')
    time.sleep(1)
    qa.device.shell('am', 'force-stop', qa.device.package)
    check(qa.device.pid() is None, 'QA process stopped with an unsaved draft')
    qa.device.shell('am', 'start', '-W', '-n', qa.device.activity)
    time.sleep(2.5)
    relaunched = runner.snapshot('relaunched-with-draft')
    check(relaunched['semantic_sha256'] == two['semantic_sha256'] and relaunched.get('keeper_draft_present'), 'Committed Keepers and the separate draft survive process death')
    if any(c['name'] == 'DialogAction' for c in relaunched['ui']): runner.click(name='DialogAction')
    runner.click(name='OpenAtelier')
    runner.click(name='ResumeKeeperSketch')
    resumed = runner.snapshot('resumed-draft')
    check(any(c['name'] == 'SaveKeeper' for c in resumed['ui']), 'Recovered Keeper sketch reopens in the editor')
    runner.click(name='CancelKeeper')
    runner.click(name='DiscardKeeperEdits')
    discarded = runner.snapshot()
    check(discarded['semantic_sha256'] == two['semantic_sha256'] and not discarded.get('keeper_draft_present'), 'Discarding the recovered sketch keeps saved Keepers')
    # Duplicate, then confirmed delete of the copy.
    runner.click(name='DuplicateKeeper_' + a['id'])
    three = runner.snapshot('duplicated')
    check(len(added(three)) == 3 and added(three)[2]['appearance'] == a['appearance'] and added(three)[2]['id'] not in (a['id'], b['id']), 'Duplicate is a new independent copy')
    copy_id = added(three)[2]['id']
    runner.click(name='DeleteKeeper_' + copy_id)
    asked = runner.snapshot()
    check(len(added(asked)) == 3 and any(c['name'] == 'ConfirmDeleteKeeper' for c in asked['ui']), 'Delete asks for confirmation first')
    runner.click(name='ConfirmDeleteKeeper')
    deleted = runner.snapshot('deleted-copy')
    check([k['id'] for k in keepers(deleted)] == existing_ids + [a['id'], b['id']], 'Confirmed delete removes only the copy')
    # Framed sanctuary display.
    runner.click(name='HangKeeper_' + a['id'])
    room = runner.snapshot('room-portrait')
    check(room.get('page') == 'Home' and any(c['name'] == 'PortraitFrame_burrow_portrait' for c in room['ui']), 'Hung Keeper appears framed in the room')
    check(room['atelier']['portrait_displays'] == {'burrow_portrait': a['id']} and room['placements'] == before['placements'] and room['familiars'] == before['familiars'], 'Frame grants nothing and leaves decor/collection unchanged')
    memory('room-portrait')
    runner.click(name='PortraitFrame_burrow_portrait')
    runner.snapshot('portrait-visit')
    runner.click(name='DialogAction')
    restarted = runner.restart()
    check(restarted['semantic_sha256'] == room['semantic_sha256'], 'Whole state including Keepers and frame restores after force-stop')
    expected_backup = source_byte if source_version == 2 else before.get('v2_original_byte_sha256')
    check(restarted.get('v2_original_byte_sha256') == expected_backup, 'Immutable source backup is unchanged after later writes')
    runner.snapshot('restored-room')
    memory('restored-room')
    qa.device.shell('am', 'force-stop', qa.device.package)
    check(qa.device.pid() is None and qa.main.pid() is None, 'Both Moonburrow processes stopped at checkpoint')
    qa.guard_main()
    report = dict(scope='isolated release-engine Keeper Sketchbook; real taps/text/Back/Home; synthetic names only',
                  source_version=source_version, checks=checks, total_seconds=round(time.monotonic()-started, 3),
                  samples=samples, final_semantic_sha256=room['semantic_sha256'], main_save_byte_equal=True,
                  limitations=['No human artistic or enjoyment acceptance', 'Sampled PSS/RSS only, not GPU/thermal/leak certification',
                               'Keepsake earned via host test, not this device run', 'Instrumented QA, not the shipping package'])
    (qa.output/'sketchbook-report.json').write_text(json.dumps(report, indent=2)+'\n', encoding='utf-8')
    runner.record_steps()
    print('Report:', qa.output/'sketchbook-report.json', flush=True)
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--serial')
    parser.add_argument('--output', type=Path, default=ROOT/'.tools/android-release-qa/keeper-sketchbook-v1')
    args = parser.parse_args()
    run(args.output, args.serial)


if __name__ == '__main__': main()
