"""The developer's second dialogue pass (December 23, docs/tales/DIALOGUE_PASS_2.md) is in the game's words.

docs/tales/DIALOGUE_PASS_2.patch.json is the approved RFC 6902 patch, kept byte for byte. Each of its
107 replacements must be what content/tales.json holds at that place. A later edit to one of those
lines is a new decision: change this record with it, never this test alone.
"""
import json
from collections import Counter
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]
PASS = ROOT / 'docs/tales/DIALOGUE_PASS_2.patch.json'
TALES = ROOT / 'content/tales.json'
# Owners as the developer counted them: a scene or an experiment belongs to its familiar.
APPROVED = {'button': 25, 'hex': 28, 'velvet': 36, 'morel': 2, 'wisp': 2, 'cinder': 7, 'nyx': 4, 'selene': 3}
SCENE_OWNERS = {'button_table_setting': 'button', 'hex_practice_cauldron': 'hex', 'velvet_mask': 'velvet',
                'morel_dream_habitat': 'morel', 'wisp_moonwater': 'wisp', 'cinder_resting_nook': 'cinder',
                'selene_gallery': 'selene'}
EXPERIMENT_OWNERS = {'singing_stone': 'hex'}


def at(document, pointer):
    for part in pointer.split('/')[1:]:
        part = part.replace('~1', '/').replace('~0', '~')
        document = document[int(part)] if isinstance(document, list) else document[part]
    return document


class DialoguePass(unittest.TestCase):
    def setUp(self):
        self.patch = json.loads(PASS.read_text(encoding='utf-8'))
        self.tales = json.loads(TALES.read_text(encoding='utf-8'))

    def owner(self, pointer):
        kind, index = pointer.split('/')[1:3]
        entry = self.tales[kind][int(index)]
        if kind == 'tales': return entry['familiar']
        return (SCENE_OWNERS if kind == 'scenes' else EXPERIMENT_OWNERS)[entry['id']]

    def test_the_pass_is_test_and_replace_pairs_of_strings(self):
        self.assertEqual(len(self.patch), 214)
        for test, replace in zip(self.patch[::2], self.patch[1::2]):
            self.assertEqual((test['op'], replace['op']), ('test', 'replace'))
            self.assertEqual(test['path'], replace['path'])
            self.assertIsInstance(test['value'], str)
            self.assertIsInstance(replace['value'], str)
            self.assertNotEqual(test['value'], replace['value'])
        self.assertEqual(len({op['path'] for op in self.patch}), 107, 'each line is replaced once')

    def test_every_replacement_is_in_the_game(self):
        for replace in self.patch[1::2]:
            with self.subTest(path=replace['path']):
                self.assertEqual(at(self.tales, replace['path']), replace['value'])

    def test_counted_per_familiar_as_approved(self):
        self.assertEqual(Counter(self.owner(op['path']) for op in self.patch[1::2]), Counter(APPROVED))

    def test_no_token_was_lost(self):
        # None of the approved lines carries a {token}; a replacement must not add or drop one.
        for test, replace in zip(self.patch[::2], self.patch[1::2]):
            with self.subTest(path=test['path']):
                self.assertEqual(test['value'].count('{'), replace['value'].count('{'))


if __name__ == '__main__':
    unittest.main()
