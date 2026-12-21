"""Rebuild the provisional painted Atelier package from Codex's committed B3j art.

    python tools/build_painted_candidate.py
    (import)
    python tools/build_painted_candidate.py
    (import)

For the isolated Playtest app only, until Codex's own package arrives
(docs/CODEX_ATELIER_PACKAGE_BRIEF.md). Reads the art branch at one exact commit
through Git; its checkout is never opened or changed. Every picture is copied
byte for byte and must match the hash in Codex's own manifests. Nothing is painted,
edited or invented here: pieces that are not painted yet keep the live game's
Pilot v1 drawing and say so in their name. Two paintings are placed differently
(FITS) and five brows are existing brows drawn finer, higher or fuller
(VARIANTS), each by a layer's `fit`; their files are still Codex's, unchanged.

Writes
  assets/keepers/pilot-v3/**             only the files the catalogue names
  content/keeper_portraits_painted.json  the candidate catalogue
  docs/art-review/keeper-painted/manifest.json and inventory.json
Never writes content/keeper_portraits.json. The second run sets the import
limits, which Godot creates on the first import.
"""
from pathlib import Path
import copy
import hashlib
import json
import re
import subprocess

ROOT = Path(__file__).resolve().parents[1]
COMMIT = '47359be'  # art/keeper-pilot-v3, B3j
REVIEW = 'docs/art-review/keeper-pilot-v3/b3j-contact-correction/'
MASKS = 'docs/art-review/keeper-pilot-v3/b3f-production/mask_manifest.json'
OUT = ROOT / 'docs/art-review/keeper-painted'
CATALOGUE = ROOT / 'content/keeper_portraits_painted.json'
ART = 'assets/keepers/pilot-v3'
EYES = ['eyes_almond', 'eyes_round', 'eyes_dreamy', 'eyes_soft', 'eyes_liner_prod',
    'eyes_almond_taller_exp', 'eyes_round_taller_exp', 'eyes_dreamy_taller_exp', 'eyes_almond_larger_exp']

# The brief's 61 pieces, each with the name a player reads (section 5.8: short,
# no "experiment", "polish" or version words).
PIECES = {
    # Hair: fourteen complete hairstyles, one side lock, one fringe.
    'rear_waves': 'Flowing waves', 'rear_curls': 'Gathered coils', 'rear_crop': 'Shaggy crop', 'rear_bob': 'Soft bob',
    'hair_moonwater_waves': 'Moonwater Waves', 'hair_copper_reverie': 'Copper Reverie', 'hair_rose_tousle': 'Rose Tousle',
    'hair_velvet_sweep': 'Velvet Sweep', 'hair_hearth_layers': 'Hearth Layers', 'hair_carnival_buns': 'Carnival Buns',
    'hair_dreamtide_half_up': 'Dreamtide Half-Up', 'hair_wildflower_shag': 'Wildflower Shag',
    'hair_ribbon_waves': 'Ribbon Waves', 'hair_astral_cascade': 'Astral Cascade',
    'front_parted': 'Curtain locks', 'fringe_blunt': 'Blunt fringe',
    # Eyes, noses and mouths. Where one shape has several sizes, the name says which.
    'eyes_almond': 'Almond, delicate', 'eyes_almond_taller_exp': 'Almond, balanced', 'eyes_almond_larger_exp': 'Almond, larger',
    'eyes_round': 'Round, delicate', 'eyes_round_taller_exp': 'Round, larger',
    'eyes_dreamy': 'Dreamy, delicate', 'eyes_dreamy_taller_exp': 'Dreamy, larger',
    'eyes_soft': 'Soft gaze', 'eyes_liner_prod': 'Winged gaze',
    'nose_soft': 'Soft, delicate', 'nose_soft_defined_exp': 'Soft, larger',
    'nose_broad_b3': 'Broad, delicate', 'nose_broad_b3_defined_exp': 'Broad, larger',
    'nose_straight_polished_b3h': 'Straight', 'nose_round_polished_b3h': 'Rounded', 'nose_sculpted_polished_b3h': 'Sculpted',
    'mouth_smile': 'Smile, delicate', 'mouth_smile_fuller_exp': 'Smile, larger',
    'mouth_calm': 'Quiet, delicate', 'mouth_calm_fuller_exp': 'Quiet, larger',
    'mouth_beam_b3': 'Open smile', 'mouth_smirk': 'Wry smile',
    'mouth_cupid_polished_b3h': 'Cupid bow', 'mouth_plush_polished_b3h': 'Full lips', 'mouth_asymmetric_polished_b3h': 'Crooked smile',
    'brows_soft': 'Soft arch', 'brows_bold': 'Straight brows', 'brows_playful': 'Quizzical brows',
    'ears_human': 'Round ears', 'freckles': 'Scattered freckles', 'beauty_marks_b3f': 'Beauty marks',
    'skin_aware_planes_b3h': 'Soft shading',
    # Clothing, accessories, backdrops.
    'hearth_sweater': 'Hearth sweater', 'midnight_lace': 'Midnight lace', 'patchwork_cardigan_b3': 'Patchwork cardigan',
    'round_glasses': 'Round glasses', 'hoop_earrings': 'Little hoops', 'smoky_pendant_v3': 'Smoky pendant',
    'keeper_keepsake': 'Crescent keepsake', 'evening_clip': 'Antique moth clip', 'little_horns': 'Crescent horns',
    'cat_ears': 'Mooncat ears', 'velvet_choker': 'Velvet choker',
    'back_midnight': 'Plum paper', 'back_sanctuary': 'Candlelit sanctuary'}
RENAMED = {'back_sanctuary': 'back_moss'}  # the painting's ID on the art branch
HEADS = {'keeper_bust_v1': 'Oval', 'keeper_bust_b3_round': 'Rounded', 'keeper_bust_b3f_heart': 'Heart', 'keeper_bust_b3f_tapered': 'Tapered'}
WHOLE = [piece for piece in PIECES if piece.startswith(('rear_', 'hair_'))]
# Section 3: not painted yet. The live game's drawing stands in, marked.
FALLBACKS = []
MARK = ' (old art)'
# Section 3's six, painted by the developer on December 21, 2026 (ChatGPT, on
# the paint templates) and cut into layers by tools/cut_developer_keeper_art.gd.
# They keep the live game's ID, slot, ownership and anchors; only the layers
# are new. Not Codex's: their hashes are recorded from the files here.
DEVELOPER = ART + '/developer-b4/'
PAINTED_BY_DEVELOPER = {
    'celestial_drape': [('celestial_drape_color.png', 54, 'cloth_primary'), ('celestial_drape_detail.png', 54.1, '')],
    'mosswild_collar': [('mosswild_collar_color.png', 54, 'cloth_primary'), ('mosswild_collar_detail.png', 54.1, '')],
    'back_prism': [('back_prismatic_daydream.png', 0, '')],
    'back_moss': [('back_woodland_dusk.png', 0, '')],
    'ears_elf': [('ears_elf_color.png', 40, 'skin')],
    'mouth_fangs': [('mouth_fangs_lip.png', 84, 'lip'), ('mouth_fangs_detail.png', 85, '')]}
# Every lipstick mask is its mouth's own lip layer; so is the fangs'.
FANGS_LIPSTICK = DEVELOPER + 'mouth_fangs_pigment_coverage.png'
DEVELOPER_SOURCE = ('The developer, December 21, 2026: ChatGPT image generation on the paint templates '
    '(docs/art-review/keeper_template_updates), cut by tools/cut_developer_keeper_art.gd')
# Section 4, approved December 9.
RETIRED = {'front_swept': '', 'front_short': '', 'fringe_wisps': '', 'fringe_curl': '', 'star_marks': '', 'crescent_piercing': '', 'nose_angular': 'nose_soft'}
# Everything else in B3j's catalogue, and why it stays on the art branch.
EXCLUDED = {
    'nose_straight_b3g': 'Unpolished first version; its polished form is included', 'nose_round_b3g': 'Unpolished first version; its polished form is included',
    'nose_sculpted_b3g': 'Unpolished first version; its polished form is included', 'mouth_cupid_b3g': 'Unpolished first version; its polished form is included',
    'mouth_plush_b3g': 'Unpolished first version; its polished form is included', 'mouth_asymmetric_b3g': 'Unpolished first version; its polished form is included',
    'shading_local_b3g': 'Fixed warm shading, replaced by the shading that follows the skin', 'localized_planes_exp': 'Fixed warm shading, replaced by the shading that follows the skin',
    'rose_blush_b3': 'Painted-on blush at one strength, replaced by the makeup library', 'freckles_b3f': 'A second copy of the freckles'}
PROTOTYPES = {'makeup_shadow', 'makeup_liner', 'makeup_lashes', 'makeup_blush'}
MAKEUP = {'shadow': ('Eyeshadow', 69.2, {'shadow_smoky_b3h': 'Smoky', 'shadow_soft_b3h': 'Soft wash'}),
    'liner': ('Eyeliner', 69.4, {'liner_classic_b3h': 'Classic wing', 'liner_dramatic_b3h': 'Dramatic wing', 'liner_gothic_b3h': 'Gothic fork'}),
    'lashes': ('Lashes', 69.6, {'lashes_wispy_b3h': 'Wispy', 'lashes_dramatic_b3h': 'Dramatic fan'}),
    'blush': ('Blush', 63, {'blush_soft_b3h': 'Soft blush'}),
    'lipstick': ('Lipstick', 84.5, {'lip_pigment_b3h': 'Lip colour'})}
SIZES = [('current', 'Delicate'), ('balanced', 'Balanced'), ('larger', 'Larger')]
FAMILIES = [
    {'current': 'eyes_almond', 'balanced': 'eyes_almond_taller_exp', 'larger': 'eyes_almond_larger_exp'},
    {'current': 'eyes_round', 'balanced': 'eyes_round_taller_exp'},
    {'current': 'eyes_dreamy', 'balanced': 'eyes_dreamy_taller_exp'},
    {'current': 'nose_soft', 'balanced': 'nose_soft_defined_exp'},
    {'current': 'nose_broad_b3', 'balanced': 'nose_broad_b3_defined_exp'},
    {'current': 'mouth_smile', 'balanced': 'mouth_smile_fuller_exp'},
    {'current': 'mouth_calm', 'balanced': 'mouth_calm_fuller_exp'}]
LARGER = {'eyes': 'eyes_almond_larger_exp', 'nose': 'nose_soft_defined_exp', 'mouth': 'mouth_smile_fuller_exp', 'facial_shading': 'skin_aware_planes_b3h'}
# Section 5.4: pieces of different slots that shared an order and can overlap.
# The new orders follow the catalogue's slot order, which already settled them.
ORDERS = {'front_parted': {100: 99.5, 98: 98.1}, 'fringe_blunt': {98: 98.2}, 'velvet_choker': {95: 95.2, 95.1: 95.25},
    'hoop_earrings': {95: 95.1}, 'smoky_pendant_v3': {95: 95.3}}


def fit(x, y, wide, tall):
    """A picture scaled about (x, y) of the 512 x 640 frame: [left, top, width, height]."""
    return [round(x - x * wide, 2), round(y - y * tall, 2), round(512 * wide, 2), round(640 * tall, 2)]


# Placed where they fit every head and hairstyle (developer's phone review,
# December 11). Gathered coils is painted narrower than all four heads and
# showed bare skin at the temples: it is widened about the head's centre.
# Curtain locks' roots were painted on the forehead and floated under any
# higher hairline: it is lengthened upwards from the tips and drawn just
# behind a hairstyle's front (99.5, under its 100), so the roots tuck under.
FITS = {'rear_curls': fit(247, 205, 1.22, 1.08), 'front_parted': fit(256, 340, 1.12, 1.25)}
# More brows until new ones are painted: the three painted brows drawn finer,
# higher or fuller about the brow line. Provisional IDs, Playtest only.
BROW_LINE = (256, 243)
VARIANTS = {
    'brows_soft_fine': ('brows_soft', 'Fine arch', 1, 0.62, -1), 'brows_soft_high': ('brows_soft', 'High arch', 1, 1.25, -5),
    'brows_bold_fine': ('brows_bold', 'Fine straight', 1, 0.55, 0), 'brows_bold_full': ('brows_bold', 'Full brows', 1.04, 1.3, 0),
    'brows_playful_fine': ('brows_playful', 'Fine quizzical', 1, 0.65, 0)}
PART_FIELDS = ['id', 'name', 'slot', 'frame_version', 'starter', 'entitlement', 'compatible_bases', 'requires_anchors', 'excludes', 'layers']
LAYER_FIELDS = ['art', 'order', 'channel', 'hair_pattern', 'tint', 'order_by_base', 'dye_masks']


def git(path, text=True):
    data = subprocess.check_output(['git', 'show', f'{COMMIT}:{path}'], cwd=ROOT)
    return data.decode('utf-8') if text else data


def clean_layer(layer):
    layer = copy.deepcopy(layer)
    if 'adaptive_art' in layer:  # section 5.2: shading that follows the skin, as an ordinary layer
        layer.update(art=layer.pop('adaptive_art'), channel='skin', tint='ramp')
    return {key: layer[key] for key in LAYER_FIELDS if key in layer}


def clean_look(look, channels, name):
    wear = {key: copy.deepcopy(look[key]) for key in ('version', 'base', 'hair_pattern', 'colors', 'parts', 'cosmetics') if key in look}
    wear['colors'] = {key: value for key, value in wear['colors'].items() if key in channels}
    if wear['parts'].get('markings') == 'localized_planes_exp':
        del wear['parts']['markings']
        wear['parts']['facial_shading'] = 'skin_aware_planes_b3h'
    return {'name': name, 'appearance': wear}


def build():
    source = json.loads(git(REVIEW + 'catalog.json'))
    library = json.loads(git(REVIEW + 'cosmetics-library.json'))['cosmetics']
    live = json.loads((ROOT / 'content/keeper_portraits.json').read_text(encoding='utf-8'))
    theirs = {part['id']: part for part in source['parts']}
    ours = {part['id']: part for part in live['parts']}
    heads = list(HEADS)
    # Nothing may go missing quietly: every piece of B3j has a place or a reason.
    unexplained = [part['id'] for part in source['parts'] if part['id'] not in PIECES and part['id'] not in EXCLUDED
        and part['slot'] not in PROTOTYPES and part['id'] not in RENAMED.values()]
    if unexplained or len(PIECES) != 61:
        raise SystemExit(f'Not accounted for: {unexplained}; {len(PIECES)} pieces of 61')

    parts = []
    for piece, name in PIECES.items():
        part = copy.deepcopy(theirs[RENAMED.get(piece, piece)])
        part = {key: part[key] for key in PART_FIELDS if key in part}
        part.update(id=piece, name=name, layers=[clean_layer(layer) for layer in part['layers']])
        for layer in part['layers']:
            layer['order'] = ORDERS.get(piece, {}).get(layer['order'], layer['order'])
            if piece in FITS:
                layer['fit'] = FITS[piece]
        if piece == 'keeper_keepsake':
            for layer in part['layers']:
                layer['order'] = 95.4
        if piece in WHOLE:
            part['whole_hairstyle'] = True
        parts.append(part)
    # In the menu straight after the painted brows.
    after = max(index for index, item in enumerate(parts) if item['slot'] == 'brows') + 1
    for piece, (source_piece, name, wide, tall, lift) in VARIANTS.items():
        part = copy.deepcopy(next(item for item in parts if item['id'] == source_piece))
        placed = fit(*BROW_LINE, wide, tall)
        placed[1] = round(placed[1] + lift, 2)
        part.update(id=piece, name=name)
        for layer in part['layers']:
            layer['fit'] = placed
        parts.insert(after, part)
        after += 1
    for piece in FALLBACKS + list(RETIRED):
        part = copy.deepcopy(ours[piece])
        part['compatible_bases'] = heads
        if piece in RETIRED:
            part.update(layers=[], retired_to=RETIRED[piece])
        else:
            part['name'] += MARK
        parts.append(part)
    for piece, layers in PAINTED_BY_DEVELOPER.items():
        part = copy.deepcopy(ours[piece])
        part['compatible_bases'] = heads
        part['layers'] = [{'art': 'res://' + DEVELOPER + file, 'order': order, 'channel': channel, 'hair_pattern': False, **({'tint': 'ramp'} if channel else {})}
            for file, order, channel in layers]
        parts.append(part)

    slots = {key: value for key, value in live['slots'].items()}
    slots['facial_shading'] = {'required': False}
    channels = live['default_appearance']['colors']
    bases = copy.deepcopy(source['bases'])
    for base in bases:
        base['name'] = HEADS[base['id']]
        base['layers'] = [clean_layer(layer) for layer in base['layers']]
    cosmetics = {}
    for kind, (name, order, styles) in MAKEUP.items():
        entry = copy.deepcopy(library[kind])
        if entry['order'] != order or [style['id'] for style in entry['styles']] != list(styles):
            raise SystemExit(f'B3j makeup is not what the brief describes: {kind}')
        entry['name'] = name
        for style in entry['styles']:
            style['name'] = styles[style['id']]
            if 'masks' in style:
                style['masks'] = {mouth: art for mouth, art in style['masks'].items() if mouth in PIECES}
                if kind == 'lipstick':
                    style['masks']['mouth_fangs'] = 'res://' + FANGS_LIPSTICK
            if kind in ('shadow', 'liner', 'lashes') and sorted(style['art_by_eyes']) != sorted(EYES):
                raise SystemExit(f"{style['id']} does not fit every pair of eyes")
        cosmetics[kind] = entry
    default = clean_look(source['default_appearance'], channels, '')['appearance']
    default['parts'].update(LARGER)
    looks = [clean_look(look['appearance'], channels, look['name']) for look in source['curated_looks']]
    looks += [clean_look(look['appearance'], channels, look['name'].replace('keeper_bust_', '')) for look in source['preset_looks']]
    result = {'version': live['version'], 'provenance': f'Provisional, Playtest only: rebuilt from art/keeper-pilot-v3 {COMMIT} (B3j) by tools/build_painted_candidate.py. Not approved as final art.',
        'bases': bases, 'parts': parts, 'slots': slots, 'hair_patterns': live['hair_patterns'], 'palettes': live['palettes'], 'default_appearance': default,
        'cosmetics': cosmetics, 'proportions': {'sizes': [{'id': key, 'name': name} for key, name in SIZES], 'families': FAMILIES}, 'review_looks': looks}
    if any(source['palettes'].get(key) != value for key, value in live['palettes'].items()):
        raise SystemExit('A colour differs between the art branch and the live game')
    return source, live, result


def files(catalogue):
    """{path: [every catalogue entry that draws it]}, masks and makeup included."""
    found = {}
    def add(path, owner):
        found.setdefault(path, []).append(owner)
    for section in ('bases', 'parts'):
        for item in catalogue[section]:
            for layer in item['layers']:
                add(layer['art'], (item['id'], 'layer', layer))
                for mask in layer.get('dye_masks', {}).values():
                    add(mask, (item['id'], 'mask', {}))
    for kind, entry in catalogue['cosmetics'].items():
        for style in entry['styles']:
            for path in [style.get('art'), *style.get('art_by_eyes', {}).values(), *style.get('masks', {}).values()]:
                if path:
                    add(path, (style['id'], 'makeup', {}))
    return found


def manifest(catalogue, used):
    theirs = {entry['file']: entry for path in (MASKS, REVIEW + 'manifest.json') for entry in json.loads(git(path))['files']}
    entries = []
    for path, owners in sorted(used.items()):
        relative = path.removeprefix('res://')
        developer = relative.startswith(DEVELOPER)
        painted = relative.startswith(ART + '/') and not developer
        data = git(relative, text=False) if painted else (ROOT / relative).read_bytes()
        digest = hashlib.sha256(data).hexdigest()
        known = theirs.get(path, {})
        if developer:
            known = {'source': DEVELOPER_SOURCE, 'template': 'docs/art-review/keeper-painted/paint-templates'}
        if painted and known.get('sha256') != digest:
            raise SystemExit(f'{relative} is not the file B3j describes')
        if painted:
            target = ROOT / relative
            target.parent.mkdir(parents=True, exist_ok=True)
            if not target.is_file() or target.read_bytes() != data:
                target.write_bytes(data)
        layer = owners[0][2]
        channel = layer.get('channel', '')
        entries.append({'file': path, 'sha256': digest, 'parts': sorted({owner[0] for owner in owners}),
            'role': 'mask' if owners[0][1] == 'mask' else known.get('role') or ('detail' if owners[0][1] != 'layer' else 'color' if channel else 'ink'),
            'tint': layer.get('tint', 'multiply') if channel else 'none', 'channel': channel,
            'bases': list(HEADS), 'version': known.get('version', 1),
            'source': known.get('source', 'Pilot v1, the live game' if not painted else 'See B3j'), 'prompt_id': known.get('prompt_id', ''),
            'template': known.get('template', ''), 'review': 'candidate' if painted or developer else 'fallback'})
    return {'package': 'keeper-painted, provisional, Playtest only', 'source_commit': COMMIT, 'files': entries}


def set_imports(used):
    """The brief's import settings, once Godot has written the .import files."""
    waiting = changed = 0
    for path, owners in used.items():
        relative = path.removeprefix('res://')
        if not relative.startswith(ART + '/'):
            continue
        imported = ROOT / (relative + '.import')
        if not imported.is_file():
            waiting += 1
            continue
        text = updated = imported.read_text(encoding='utf-8')
        wanted = {'process/size_limit': '512', 'compress/mode': '0', 'mipmaps/generate': 'false'}
        if any(owner[1] == 'mask' for owner in owners):
            wanted['detect_3d/compress_to'] = '0'
        for key, value in wanted.items():
            updated = re.sub(r'(?m)^%s=.*$' % re.escape(key), f'{key}={value}', updated)
        if updated != text:
            imported.write_text(updated, encoding='utf-8', newline='\n')
            changed += 1
    return waiting, changed


def inventory(source, catalogue):
    kinds = {}
    for part in catalogue['parts']:
        state = 'retired' if part['id'] in RETIRED else 'old art' if part['id'] in FALLBACKS else 'variant' if part['id'] in VARIANTS else 'painted'
        kinds.setdefault(part['slot'], []).append({'id': part['id'], 'name': part['name'], 'state': state, 'owned': 'free' if part['starter'] else 'earned: ' + part['entitlement']})
    return {'source_commit': COMMIT, 'heads': [{'id': base['id'], 'name': base['name']} for base in catalogue['bases']], 'pieces': kinds,
        'makeup': {kind: [style['name'] for style in entry['styles']] for kind, entry in catalogue['cosmetics'].items()},
        'painted_pieces': len(PIECES), 'old_art': FALLBACKS, 'retired': RETIRED,
        'placed': {piece: FITS[piece] for piece in FITS}, 'variants': {piece: VARIANTS[piece][0] for piece in VARIANTS},
        'excluded': EXCLUDED | {part['id']: 'Fixed-strength makeup prototype, replaced by the makeup library' for part in source['parts'] if part['slot'] in PROTOTYPES}}


def write(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, indent=1, ensure_ascii=False) + '\n', encoding='utf-8', newline='\n')


def main():
    source, live, catalogue = build()
    used = files(catalogue)
    described = manifest(catalogue, used)
    wanted = {ROOT / path.removeprefix('res://') for path in used}
    for stale in (ROOT / ART).rglob('*.png'):
        if stale not in wanted:
            raise SystemExit(f'{stale.relative_to(ROOT).as_posix()} is not part of the package; remove it by hand')
    write(CATALOGUE, catalogue)
    write(OUT / 'manifest.json', described)
    write(OUT / 'inventory.json', inventory(source, catalogue))
    waiting, changed = set_imports(used)
    painted = [entry for entry in described['files'] if entry['review'] == 'candidate' and not entry['file'].startswith('res://' + DEVELOPER)]
    theirs_too = [entry for entry in described['files'] if entry['file'].startswith('res://' + DEVELOPER)]
    size = sum((ROOT / entry['file'].removeprefix('res://')).stat().st_size for entry in painted)
    print(f"{len(catalogue['bases'])} heads, {len(PIECES)} painted pieces, {len(VARIANTS)} brow variants, {len(FALLBACKS)} with old art, {len(RETIRED)} retired, "
        f"{sum(len(entry['styles']) for entry in catalogue['cosmetics'].values())} makeup styles")
    print(f'{len(painted)} painted files, {size / 1e6:.1f} MB; each as Codex listed it')
    print(f"{len(theirs_too)} files of the developer's {len(PAINTED_BY_DEVELOPER)} pieces, from {DEVELOPER}")
    print(f'imports: {changed} set, {waiting} waiting (import the project, then run this again)' if waiting or changed else 'imports: as they should be')


if __name__ == '__main__':
    main()
