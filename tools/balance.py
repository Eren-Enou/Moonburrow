"""Exact costs for chosen-family deterministic spawning; not human playtime."""
import json
from pathlib import Path

data = json.loads(Path('content/catalog.json').read_text(encoding='utf8'))
ingredients = {item['id']: item for item in data['ingredients']}
rows = []
for recipe in data['recipes']:
    units = sum(2 ** (ingredients[key]['tier'] - 1) * amount for key, amount in recipe['requirements'].items())
    stored = sum(recipe['requirements'].values())
    merges = units - stored
    rows.append((recipe['name'], units, merges, stored, 3 * units + 2))
print('| Offering | Forages | Merges | Stored tiles | Core UI taps incl. summon |')
print('|---|---:|---:|---:|---:|')
for row in rows:
    print('| %s | %d | %d | %d | %d |' % row)
print('\nTotal core taps:', sum(row[-1] for row in rows))
print('Discovery rewards:', sum(item['reward'] for item in data['familiars']))
print('Milestone rewards:', sum(item['reward'] for item in data['milestones']))
print('Full decor catalogue:', sum(item['price'] for item in data['decorations']))
