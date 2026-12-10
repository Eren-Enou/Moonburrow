"""Every familiar has a complete character file (docs/characters). Shape only, not content."""
import json
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]
DOCS = ROOT / 'docs/characters'
SECTIONS = ['Personality', 'Motivations', 'Interests', 'Voice and speech patterns', 'Daily activities', 'Relationships',
            'Personal eccentricities', 'Narrative boundaries', 'Visual identity', 'Approved shared memories',
            'Outstanding creative decisions']
MARKS = ('**[approved]**', '**[in the game]**', '**[provisional]**', '**[undecided]**')


class CharacterDocs(unittest.TestCase):
    def test_every_familiar_has_every_section_and_every_statement_a_mark(self):
        familiars = json.loads((ROOT / 'content/catalog.json').read_text(encoding='utf-8'))['familiars']
        index = (DOCS / 'README.md').read_text(encoding='utf-8')
        for familiar in familiars:
            with self.subTest(familiar=familiar['name']):
                file = DOCS / f"{familiar['name'].upper()}.md"
                text = file.read_text(encoding='utf-8')
                self.assertIn(f'({file.name})', index)
                self.assertEqual(re.findall(r'^## (.+)$', text, re.M), SECTIONS)
                for part in re.split(r'^## .+$', text, flags=re.M)[1:]:
                    self.assertTrue(part.strip(), 'an empty section: say it is undecided')
                    for line in part.strip().splitlines():
                        self.assertTrue(line.startswith(tuple(f'- {mark} ' for mark in MARKS)), line)

    def test_links_lead_somewhere(self):
        for file in DOCS.glob('*.md'):
            for target in re.findall(r'\]\(([^)#]+)\)', file.read_text(encoding='utf-8')):
                if not target.startswith('http'):
                    self.assertTrue((file.parent / target).exists(), f'{file.name}: {target}')


if __name__ == '__main__':
    unittest.main()
