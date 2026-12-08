"""Reproduce the original AI-assisted SVG pilot, without external source images.

Full 512px frames; coordinates/paths are source artwork, not traced photographs.
No dependencies. Run from repository root. Integration candidates, not release approval.
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'assets/atelier'


def svg(name, body):
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / (name + '.svg')).write_text(
        '<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">'
        '<defs><radialGradient id="fur" cx="40%" cy="25%" r="80%"><stop stop-color="#fff"/>'
        '<stop offset="1" stop-color="#999"/></radialGradient></defs>' + body + '</svg>\n', encoding='utf-8')


def generate():
    # Poses were authored here first; anchors below correspond to this source geometry.
    ears = {
        'upright': 'M184 241 C142 162 150 48 185 48 C222 48 227 162 225 211 '
                   'M287 211 C285 162 290 48 327 48 C362 48 370 162 328 241',
        'lop': 'M184 225 C128 189 80 232 96 318 C104 352 130 355 145 321 L180 263 '
               'M328 225 C384 189 432 232 416 318 C408 352 382 355 367 321 L332 263',
    }
    base_body = 'M181 327 C157 359 143 412 159 446 C179 469 333 469 353 446 C369 412 355 359 331 327 Z'
    head = 'M166 282 C166 189 346 189 346 282 C346 362 166 362 166 282 Z'
    for base, ear in ears.items():
        shapes = f'<path d="{ear}"/><path d="{base_body}"/><path d="{head}"/>'
        svg(base + '_fur', '<g fill="url(#fur)">' + shapes + '</g>')
        inner = ('M181 92 Q166 156 197 214 M328 92 Q343 156 312 214' if base == 'upright'
                 else 'M157 242 Q108 224 120 314 M355 242 Q404 224 392 314')
        svg(base + '_ink', '<g fill="none" stroke="#302536" stroke-width="6" stroke-linecap="round" stroke-linejoin="round">'
            + shapes + f'<path d="{inner}" stroke="#72556d" stroke-width="8"/>'
            '<path d="M204 389 Q196 415 207 427 M308 389 Q316 415 305 427 M179 450 l29 -4 M304 446 l29 4"/>'
            '<path d="M247 306 Q256 299 265 306 L256 314 Z" fill="#a97989"/>'
            '<path d="M256 315 Q245 326 239 318 M256 315 Q267 326 273 318" stroke-width="4"/>'
            '<path d="M178 303 l27 5 M176 314 l29 0 M334 303 l-27 5 M336 314 l-29 0" stroke-width="2"/></g>')
    for eye, color in [('amber', '#d5b467'), ('moss', '#a5bf9b'), ('violet', '#b89acb')]:
        svg('eyes_' + eye, '<g stroke="#302536" stroke-width="5">' + ''.join(
            f'<ellipse cx="{x}" cy="282" rx="13" ry="17" fill="{color}"/>'
            f'<ellipse cx="{x}" cy="284" rx="6" ry="11" fill="#302536"/>'
            f'<circle cx="{x-4}" cy="276" r="4" fill="#fff7e8" stroke="none"/>' for x in [218, 294]) + '</g>')
    for base in ears:
        # A low lace band on the upright pose; a wider bonnet over the lop crown.
        y = 224 if base == 'upright' else 218
        svg('bonnet_' + base, f'<path d="M169 {y+28} Q256 {y-59} 343 {y+28} L334 {y+42} Q256 {y-26} 178 {y+42} Z" fill="#46364f" stroke="#d7c5b4" stroke-width="4"/>'
            + ''.join(f'<circle cx="{x}" cy="{y-7 + abs(x-256)*0.3}" r="5" fill="#dbcabb"/>' for x in range(196, 320, 20)))
        svg('star_' + base, '<path d="M320 222 l7 16 18 2 -13 12 4 18 -16 -9 -16 9 4 -18 -13 -12 18 -2 Z" fill="#dcc192" stroke="#54405d" stroke-width="4"/>')
    svg('spectacles', '<g fill="none" stroke="#d6ba85" stroke-width="5"><circle cx="218" cy="282" r="24"/><circle cx="294" cy="282" r="24"/><path d="M242 280 Q256 273 270 280 M194 276 l-22 -8 M318 276 l22 -8"/></g>')
    svg('bow', '<g fill="#735174" stroke="#d5bdac" stroke-width="3"><path d="M254 354 Q204 323 216 370 Q232 379 254 359 Q306 323 296 370 Q278 379 254 359"/><circle cx="256" cy="356" r="9"/></g>')
    svg('pendant', '<path d="M207 341 Q256 383 305 341" fill="none" stroke="#cbb38a" stroke-width="4"/><path d="M263 367 A15 15 0 1 0 270 390 A13 13 0 0 1 263 367" fill="#e0c68c" stroke="#6e566f" stroke-width="2"/>')
    bases = []
    for base in ears:
        bases.append(dict(id=base, name='Upright' if base == 'upright' else 'Velvet lop', frame_version=1,
                          canvas=[512, 512], feet=[256, 461], anchors=dict(head=[256, 224 if base == 'upright' else 218], eyes=[256, 282], neck=[256, 350], back=[256, 390]),
                          fur=f'res://assets/atelier/{base}_fur.svg', ink=f'res://assets/atelier/{base}_ink.svg'))
    parts = []
    for id_, name, slot, art in [('lace_bonnet', 'Lace bonnet', 'head', 'bonnet'), ('star_clip', 'Evening star', 'head', 'star'),
                                 ('spectacles', 'Round spectacles', 'eyes', 'spectacles'), ('moon_bow', 'Velvet bow', 'neck', 'bow'),
                                 ('moon_pendant', 'Crescent keepsake', 'neck', 'pendant')]:
        parts.append(dict(id=id_, name=name, slot=slot, anchor=slot, starter=id_ != 'moon_pendant',
                          art_by_base={b: f'res://assets/atelier/{art + "_" + b if art in ["bonnet", "star"] else art}.svg' for b in ears},
                          requirements={'botanical_2': 1, 'mineral_2': 1} if id_ == 'moon_pendant' else {},
                          unlock_familiars=1 if id_ == 'moon_pendant' else 0))
    data = dict(version=1, provenance='atelier-vector-pilot-v1', bases=bases, parts=parts,
                eyes=[dict(id=e, name=e.capitalize(), art=f'res://assets/atelier/eyes_{e}.svg') for e in ['amber', 'moss', 'violet']],
                palettes=[dict(id=i, name=n, rgba=[int(h[k:k+2], 16)/255 for k in [0, 2, 4]] + [1.0]) for i, n, h in [
                    ('ivory', 'Old lace', 'e9dfd0'), ('soot', 'Chimney soot', '635b70'), ('rose', 'Dusty rose', 'b88396'),
                    ('sage', 'Moonlit sage', '9eb7a0'), ('lilac', 'Pressed lilac', 'ad96bf'), ('cocoa', 'Warm cocoa', 'ac8671')]])
    (ROOT / 'content/atelier.json').write_text(json.dumps(data, indent=2) + '\n', encoding='utf-8')


if __name__ == '__main__':
    generate()
