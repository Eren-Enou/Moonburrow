"""Keeper portrait pilot v2: painted-finish redraw for coordinated review.

Developer review (Dec 8) asked for a softer painted finish closer to the
sanctuary, bigger expressive eyes and expressions, and strand-textured hair;
priorities long flowing hair, updos, Velvet, Carnival and the drafted four.

Original AI-assisted procedural SVG. No external images, Picrew parts,
private artwork or photographs. Same 512x640 frame, base ID and slot model as
v1, so approved parts can replace v1 files by stable ID without save changes.

Technique (Godot's ThorVG has gradients/clip paths/masks but no blur):
- Tinted layers are grayscale. The shader multiplies by the chosen color, so
  shading, strands and line work drawn in gray become darker/lighter shades
  of that color (colored line art, as in the painted familiars).
- Untinted "shine"/"shade" layers add highlights that read on dark colors
  and soft cast shadows on any skin.
- Softness comes from clipped gradients with fading stop-opacity and stacked
  translucent strokes.

Writes assets/keepers/pilot-v2/*.svg and content/keeper_portraits_v2_pilot.json
(review catalog; the live catalog is unchanged until approval).
"""
from pathlib import Path
import json
import math
import random

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'assets/keepers/pilot-v2'
RES = 'res://assets/keepers/pilot-v2/'
PARTS = []

# Grayscale values for tinted layers (white = exactly the chosen color).
BASE = '#e9e4ea'
MID = '#cbc3cf'
SHADE = '#a69dac'
DEEP = '#7f7586'
LINE = '#463c4e'
# Untinted.
INK = '#2e2236'
CREAM = '#fbf3e8'
SHADOW = '#3b2140'

_ids = [0]


def uid(prefix):
    _ids[0] += 1
    return f'{prefix}{_ids[0]}'


def p(d, fill='none', stroke='none', width=0, extra=''):
    s = f' stroke="{stroke}" stroke-width="{width}" stroke-linecap="round" stroke-linejoin="round"' if stroke != 'none' else ''
    return f'<path d="{d}" fill="{fill}"{s} {extra}/>'


def svg(name, body, defs=''):
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / (name + '.svg')).write_text(
        '<svg xmlns="http://www.w3.org/2000/svg" width="512" height="640" viewBox="0 0 512 640">'
        f'<defs>{defs}</defs>{body}</svg>\n', encoding='utf-8', newline='\n')
    return RES + name + '.svg'


def lin(id_, x1, y1, x2, y2, stops):
    s = ''.join(f'<stop offset="{o}" stop-color="{c}" stop-opacity="{a}"/>' for o, c, a in stops)
    return f'<linearGradient id="{id_}" x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" gradientUnits="userSpaceOnUse">{s}</linearGradient>'


def rad(id_, cx, cy, r, stops, fx=None, fy=None):
    f = f' fx="{fx}" fy="{fy}"' if fx is not None else ''
    s = ''.join(f'<stop offset="{o}" stop-color="{c}" stop-opacity="{a}"/>' for o, c, a in stops)
    return f'<radialGradient id="{id_}" cx="{cx}" cy="{cy}" r="{r}"{f} gradientUnits="userSpaceOnUse">{s}</radialGradient>'


def clip(id_, d):
    return f'<clipPath id="{id_}"><path d="{d}"/></clipPath>'


def layer(art, order, channel='', pattern=False):
    return dict(art=art, order=order, channel=channel, hair_pattern=pattern)


def part(id_, name, slot, layers, starter=True, entitlement='', collection=''):
    PARTS.append(dict(id=id_, name=name, slot=slot, layers=layers, starter=starter, frame_version=1,
                      entitlement=entitlement, compatible_bases=['keeper_bust_v1'], excludes=[],
                      **({'collection': collection} if collection else {})))


def rgba(hex_):
    return [round(int(hex_[i:i + 2], 16) / 255, 4) for i in [0, 2, 4]] + [1.0]


# ---------------------------------------------------------------- geometry
def bez(p0, p1, p2, p3, t):
    u = 1 - t
    return tuple(u ** 3 * a + 3 * u * u * t * b + 3 * u * t * t * c + t ** 3 * d for a, b, c, d in zip(p0, p1, p2, p3))


def bez_d(p0, p1, p2, p3, t):
    u = 1 - t
    return tuple(3 * u * u * (b - a) + 6 * u * t * (c - b) + 3 * t * t * (d - c) for a, b, c, d in zip(p0, p1, p2, p3))


def fmt(pt):
    return f'{pt[0]:.1f} {pt[1]:.1f}'


def ribbon(c, w0, tip=0.0, n=32, bulge=0.0, rw=1.0, peak=0.3):
    """Lock along cubic centerline c=(p0,p1,p2,p3). Width starts at rw*w0
    (small rw = a root that converges at the parting), swells to w0 at
    `peak`, then tapers to `tip` (0 = a sharp point)."""
    left, right = [], []
    for i in range(n + 1):
        t = i / n
        x, y = bez(*c, t)
        dx, dy = bez_d(*c, t)
        length = math.hypot(dx, dy) or 1
        nx, ny = -dy / length, dx / length
        if t < peak:
            env = rw + (1 - rw) * math.sin(math.pi / 2 * t / peak)
        else:
            env = 1 - ((t - peak) / (1 - peak)) ** 1.5
        w = max((w0 - tip) * env * (1 + bulge * math.sin(math.pi * t)) + tip, 0.6) / 2
        left.append((x + nx * w, y + ny * w))
        right.append((x - nx * w, y - ny * w))
    pts = left + right[::-1]
    return 'M' + ' L'.join(fmt(q) for q in pts) + ' Z'


def stroke_along(c, offset, t0, t1, n=18):
    """Open curve following centerline c, shifted by `offset` (fraction of
    local half-width is applied by the caller via absolute px)."""
    pts = []
    for i in range(n + 1):
        t = t0 + (t1 - t0) * i / n
        x, y = bez(*c, t)
        dx, dy = bez_d(*c, t)
        length = math.hypot(dx, dy) or 1
        pts.append((x - dy / length * offset, y + dx / length * offset))
    return 'M' + ' L'.join(fmt(q) for q in pts)


def hair_locks(name, locks, seed, defs_extra='', under='', over='', line_opacity=0.62, ring=None):
    """Paint locks back to front into one tinted layer: fill, shading, sparse
    strand texture and colored outline per lock, so hidden lines stay hidden.
    `ring` = (cx, cy, r1, r2, a0, a1) adds an anime "angel ring" highlight of
    short streaks radiating from (cx, cy), clipped to the hair.
    Returns (color_svg_body, defs, shine_strokes, shine_defs)."""
    rng = random.Random(seed)
    defs, body, shine = defs_extra, under, ''
    union = ''
    for lk in locks:
        c, w0 = lk['c'], lk['w']
        d = ribbon(c, w0, lk.get('tip', 0), bulge=lk.get('bulge', 0), rw=lk.get('rw', 1.0), peak=lk.get('peak', .3))
        union += f'<path d="{d}"/>'
        cid, gid = uid('lk'), uid('lg')
        defs += clip(cid, d)
        (x0, y0), (x3, y3) = c[0], c[3]
        dark = lk.get('dark', 0.4)
        defs += lin(gid, x0, y0, x3, y3, [(0, DEEP, dark), (0.3, SHADE, 0.1), (0.75, BASE, 0), (1, SHADE, 0.3)])
        body += p(d, lk.get('fill', BASE))
        body += f'<g clip-path="url(#{cid})"><path d="{d}" fill="url(#{gid})"/>'
        # One soft shadow edge gives each lock roundness.
        side = rng.choice([-1, 1])
        body += p(stroke_along(c, side * w0 * .32, .05, .95), stroke=SHADE, width=w0 * .28, extra='opacity=".35"')
        for _ in range(lk.get('strands', 4)):
            off = rng.uniform(-0.3, 0.3) * w0
            t0, t1 = rng.uniform(0.08, 0.3), rng.uniform(0.55, 0.85)
            body += p(stroke_along(c, off, t0, t1), stroke=DEEP, width=rng.uniform(0.7, 1.2), extra=f'opacity="{rng.uniform(.25, .45):.2f}"')
        if rng.random() < .6:
            off = rng.uniform(-0.15, 0.2) * w0
            body += p(stroke_along(c, off, .18, .42, 8), stroke='#ffffff', width=rng.uniform(1.2, 2.0), extra=f'opacity="{rng.uniform(.35, .55):.2f}"')
        body += '</g>'
        body += p(d, stroke=LINE, width=lk.get('line', 1.8), extra=f'opacity="{line_opacity}"')
    shine_defs = ''
    if ring:
        cx, cy, r1, r2, a0, a1 = ring
        hid = uid('hu')
        shine_defs = f'<clipPath id="{hid}">{union}</clipPath>'
        streaks = ''
        a = a0
        while a <= a1:
            ca, sa = math.cos(math.radians(a)), math.sin(math.radians(a))
            ra, rb = r1 + rng.uniform(-4, 6), r2 + rng.uniform(-8, 6)
            mid = (ra + rb) / 2
            w = rng.uniform(3.5, 6.5)
            px, py = -sa * w / 2, ca * w / 2
            streaks += p(f'M{cx + ca * ra:.1f} {cy + sa * ra:.1f} L{cx + ca * mid + px:.1f} {cy + sa * mid + py:.1f} '
                         f'L{cx + ca * rb:.1f} {cy + sa * rb:.1f} L{cx + ca * mid - px:.1f} {cy + sa * mid - py:.1f} Z', '#ffffff')
            a += rng.uniform(4.5, 7.5)
        body += f'<g clip-path="url(#{hid})" opacity=".55">{streaks}</g>'
        defs += shine_defs
        shine = f'<g clip-path="url(#{hid})" opacity=".3">{streaks}</g>'
    body += over
    return body, defs, shine, shine_defs


def hair_part(id_, name, slot, locks, order, seed, under='', over='', defs='', shade_layer=None, ring=None):
    body, d, shine, shine_defs = hair_locks(id_, locks, seed, defs, under, over, ring=ring)
    layers = [layer(svg(id_ + '_color', body, d), order, 'hair_primary', True)]
    if shine:
        layers.append(layer(svg(id_ + '_shine', shine, shine_defs), order + 1))
    if shade_layer:
        layers.insert(0, layer(svg(id_ + '_shade', shade_layer[0], shade_layer[1]), 52))
    part(id_, name, slot, layers)


# ---------------------------------------------------------------- anatomy
FACE = ('M171 236 C169 172 210 134 256 134 C302 134 343 172 341 236 C341 284 336 320 320 351 '
        'C302 385 279 404 256 409 C233 404 210 385 192 351 C176 320 171 284 171 236 Z')
BODY = ('M226 376 L226 440 Q219 458 190 466 Q124 478 96 528 Q80 580 70 640 H442 Q432 580 416 528 '
        'Q388 478 322 466 Q293 458 286 440 L286 376 Z')
EYE_L, EYE_R, EYE_Y = 212, 300, 292
EYE_SCALE = 1.15


def eye_group(cx, body):
    return f'<g transform="translate({cx} {EYE_Y}) scale({EYE_SCALE}) translate({-cx} {-EYE_Y})">{body}</g>'


def base():
    defs = clip('face', FACE) + clip('body', BODY)
    defs += rad('faceshade', 256, 262, 128, [(0, SHADE, 0), (0.72, SHADE, 0), (1, DEEP, .55)])
    defs += lin('jaw', 0, 330, 0, 410, [(0, SHADE, 0), (1, SHADE, .45)])
    defs += lin('neck', 0, 392, 0, 470, [(0, DEEP, .75), (0.55, SHADE, .35), (1, SHADE, 0)])
    defs += lin('chest', 0, 470, 0, 640, [(0, BASE, 0), (1, SHADE, .35)])
    head = p(FACE, BASE) + '<g clip-path="url(#face)">' + p(FACE, 'url(#faceshade)') + p(FACE, 'url(#jaw)')
    head += '<ellipse cx="256" cy="300" rx="70" ry="80" fill="#ffffff" opacity=".18"/></g>'
    head += p(FACE, stroke=LINE, width=2.4)
    body = p(BODY, BASE) + '<g clip-path="url(#body)">' + p(BODY, 'url(#neck)') + p(BODY, 'url(#chest)')
    body += p('M222 392 Q256 418 290 392 L290 404 Q256 436 222 404 Z', DEEP, extra='opacity=".45"')
    body += p('M196 488 Q222 494 240 486 M316 488 Q290 494 272 486', stroke=SHADE, width=2.2, extra='opacity=".7"') + '</g>'
    body += p(BODY, stroke=LINE, width=2.4)
    blush_defs = rad('bl', 196, 330, 30, [(0, '#e07a95', .42), (1, '#e07a95', 0)]) + rad('br', 316, 330, 30, [(0, '#e07a95', .42), (1, '#e07a95', 0)])
    blush = '<ellipse cx="196" cy="330" rx="30" ry="17" fill="url(#bl)"/><ellipse cx="316" cy="330" rx="30" ry="17" fill="url(#br)"/>'
    blush += ''.join(p(f'M{x} 322 l-4 9', stroke='#d0617f', width=1.6, extra='opacity=".45"') for x in [190, 197, 204, 310, 317, 324])
    return dict(id='keeper_bust_v1', name='Keeper portrait', frame_version=1, canvas=[512, 640],
                anchors=dict(frame=[0, 0], crown=[256, 118], eye_left=[EYE_L, EYE_Y], eye_right=[EYE_R, EYE_Y], nose=[256, 334],
                             cheek_left=[196, 330], cheek_right=[316, 330], mouth=[256, 366], ear_left=[166, 306],
                             ear_right=[346, 306], neck=[256, 440], shoulders=[256, 512]),
                layers=[layer(svg('body_color', body, defs), 20, 'skin'), layer(svg('head_color', head, defs), 50, 'skin'),
                        layer(svg('face_blush', blush, blush_defs), 59)])


def ears():
    for id_, name, (l, r) in [
        ('ears_human', 'Round ears', ('M176 286 Q150 270 152 304 Q154 336 180 338 Z', 'M336 286 Q362 270 360 304 Q358 336 332 338 Z')),
        ('ears_elf', 'Woodland ears', ('M178 290 Q140 262 104 236 Q114 300 150 326 Q166 338 182 336 Z',
                                       'M334 290 Q372 262 408 236 Q398 300 362 326 Q346 338 330 336 Z'))]:
        body = ''
        for d, inner in [(l, 'M170 296 Q160 304 166 322' if id_ == 'ears_human' else 'M168 300 Q140 284 122 262 Q136 300 166 322'),
                         (r, 'M342 296 Q352 304 346 322' if id_ == 'ears_human' else 'M344 300 Q372 284 390 262 Q376 300 346 322')]:
            body += p(d, BASE) + p(inner, stroke=SHADE, width=3.2, extra='opacity=".8"') + p(d, stroke=LINE, width=2.3)
        part(id_, name, 'ears', [layer(svg(id_ + '_color', body), 40, 'skin')])


# ---------------------------------------------------------------- eyes
def eye_shapes(style, cx, s):
    """Opening path, iris center/radii, upper lid path, lower lash path."""
    X = lambda dx: cx + dx * s
    if style == 'soft':
        upper = f'M{X(-27)} 294 C{X(-20)} 268 {X(14)} 258 {X(32)} 283'
        lower = f'M{X(29)} 300 C{X(20)} 318 {X(-14)} 320 {X(-25)} 302'
        iris = (X(1), 294, 19, 23)
    elif style == 'almond':
        upper = f'M{X(-27)} 298 C{X(-18)} 276 {X(12)} 266 {X(33)} 276'
        lower = f'M{X(30)} 288 C{X(18)} 312 {X(-12)} 316 {X(-25)} 304'
        iris = (X(2), 292, 17, 21)
    elif style == 'dreamy':
        upper = f'M{X(-27)} 296 C{X(-16)} 282 {X(14)} 278 {X(32)} 290'
        lower = f'M{X(29)} 300 C{X(20)} 316 {X(-14)} 318 {X(-25)} 303'
        iris = (X(0), 300, 18, 21)
    else:  # round: wide-eyed
        upper = f'M{X(-27)} 294 C{X(-22)} 262 {X(16)} 252 {X(31)} 285'
        lower = f'M{X(29)} 298 C{X(22)} 324 {X(-16)} 326 {X(-25)} 302'
        iris = (X(1), 292, 17, 21)
    # Closed opening: upper lid, then the lower lash back to the start.
    opening = upper + ' L' + lower[1:] + ' Z'
    return opening, iris, upper, lower


def open_eye(id_, style, cx, s, side, whites, irises, details, defs):
    opening, (ix, iy, rx, ry), upper, lower = eye_shapes(style, cx, s)
    cid, g1, g2 = uid('eye'), uid('wt'), uid('ir')
    eye_clip = clip(cid, opening)
    defs += eye_clip + lin(g1, 0, iy - 30, 0, iy + 10, [(0, '#8c7aa0', .55), (1, '#8c7aa0', 0)])
    whites += eye_group(cx, p(opening, CREAM) + f'<g clip-path="url(#{cid})">' + p(opening, f'url(#{g1})') + '</g>')
    iris_defs = eye_clip + lin(g2, 0, iy - ry, 0, iy + ry, [(0, DEEP, 1), (0.45, SHADE, 1), (0.85, '#f6f3f7', 1), (1, '#ffffff', 1)])
    iris_body = (f'<g clip-path="url(#{cid})"><ellipse cx="{ix}" cy="{iy}" rx="{rx}" ry="{ry}" fill="url(#{g2})"/>'
                 f'<ellipse cx="{ix}" cy="{iy + 4}" rx="{rx - 6}" ry="{ry - 7}" fill="none" stroke="#ffffff" stroke-width="2" opacity=".55"/></g>')
    irises.append(layer(svg(f'{id_}_{side}', eye_group(cx, iris_body), iris_defs), 71, 'eye_' + side))
    # Details: iris ring, pupil, lid shadow, sparkles, lashes.
    mine = ''
    mine += f'<g clip-path="url(#{cid})">'
    mine += f'<ellipse cx="{ix}" cy="{iy}" rx="{rx}" ry="{ry}" fill="none" stroke="{INK}" stroke-width="2.2" opacity=".75"/>'
    mine += f'<ellipse cx="{ix}" cy="{iy + 1}" rx="{rx * .42:.1f}" ry="{ry * .5:.1f}" fill="{INK}" opacity=".85"/>'
    mine += p(upper + f' L{cx + 40} 240 L{cx - 40} 240 Z', '#3a2246', extra='opacity=".28"')
    mine += f'<ellipse cx="{ix - 7 * s}" cy="{iy - 8}" rx="6.5" ry="7.5" fill="#ffffff"/>'
    mine += f'<circle cx="{ix + 8 * s}" cy="{iy + 10}" r="3.2" fill="#ffffff" opacity=".9"/>'
    mine += f'<circle cx="{ix - 2 * s}" cy="{iy + 13}" r="1.6" fill="#ffffff" opacity=".7"/></g>'
    # Upper lash line: thick, with a flick at the outer corner.
    mine += p(upper, stroke=INK, width=5.2)
    (ox, oy) = [float(v) for v in upper.split(' ')[-2:]]
    mine += p(f'M{ox:.1f} {oy:.1f} q{7 * s} -3 {12 * s} -10', stroke=INK, width=3.2)
    mine += p(f'M{ox - 8 * s:.1f} {oy - 7:.1f} q{6 * s} -4 {9 * s} -12', stroke=INK, width=2.4)
    mine += p(lower, stroke=INK, width=1.8, extra='opacity=".55"')
    details += eye_group(cx, mine)
    return whites, details, defs


def closed_eye(cx, s, details, happy=True):
    X = lambda dx: cx + dx * s
    if happy:
        mine = p(f'M{X(-25)} 300 C{X(-14)} 278 {X(16)} 276 {X(28)} 298', stroke=INK, width=5)
    else:
        mine = p(f'M{X(-25)} 294 C{X(-12)} 304 {X(14)} 304 {X(28)} 292', stroke=INK, width=5)
    mine += p(f'M{X(28)} 296 q{6 * s} 0 {10 * s} -6', stroke=INK, width=2.8)
    return details + eye_group(cx, mine)


def eyes():
    for id_, name, styles in [('eyes_soft', 'Sparkling gaze', ('soft', 'soft')),
                              ('eyes_almond', 'Cat-eye gaze', ('almond', 'almond')),
                              ('eyes_dreamy', 'Dreamy gaze', ('dreamy', 'dreamy')),
                              ('eyes_round', 'Wide-eyed', ('round', 'round')),
                              ('eyes_wink', 'Wink', ('soft', 'wink')),
                              ('eyes_happy', 'Happy closed eyes', ('happy', 'happy'))]:
        whites, details, defs = '', '', ''
        irises = []
        for (cx, s, side), style in zip([(EYE_L, -1, 'left'), (EYE_R, 1, 'right')], styles):
            if style in ('happy', 'wink'):
                details = closed_eye(cx, s, details, happy=True)
            else:
                whites, details, defs = open_eye(id_, style, cx, s, side, whites, irises, details, defs)
        layers = []
        if whites: layers.append(layer(svg(id_ + '_whites', whites, defs), 70))
        layers += irises
        layers.append(layer(svg(id_ + '_details', details, defs), 72))
        part(id_, name, 'eyes', layers)


def brows():
    def brow(points, w):
        (a, b, c) = points
        d = ribbon((a, (a[0] + (b[0] - a[0]) * .7, b[1]), (c[0] + (b[0] - c[0]) * .5, b[1]), c), w, 1.2, bulge=0.1)
        return p(d, DEEP) + p(d, stroke=LINE, width=1.4, extra='opacity=".85"')
    for id_, name, l, r, w in [
        ('brows_soft', 'Gentle brows', ((236, 244), (214, 234), (182, 242)), ((276, 244), (298, 234), (330, 242)), 7),
        ('brows_playful', 'Raised brows', ((236, 238), (212, 222), (182, 234)), ((276, 244), (300, 236), (330, 240)), 7),
        ('brows_bold', 'Determined brows', ((236, 246), (214, 240), (182, 234)), ((276, 246), (298, 240), (330, 234)), 9),
        ('brows_worried', 'Worried brows', ((236, 234), (214, 240), (184, 246)), ((276, 234), (298, 240), (328, 246)), 7)]:
        part(id_, name, 'brows', [layer(svg(id_, brow(l, w) + brow(r, w)), 112, 'hair_primary')])


def nose_mouth():
    part('nose_soft', 'Soft nose', 'nose', [layer(svg('nose_soft', p('M253 328 Q260 336 255 341', stroke='#8d5f72', width=2.2, extra='opacity=".8"') + '<circle cx="250" cy="328" r="2" fill="#ffffff" opacity=".6"/>'), 80)])
    part('nose_angular', 'Angular nose', 'nose', [layer(svg('nose_angular', p('M259 318 L251 339 L262 340', stroke='#8d5f72', width=2.2, extra='opacity=".85"')), 80)])
    mouths = [
        ('mouth_smile', 'Bright smile', 'M240 360 Q256 369 272 360 Q268 382 256 383 Q244 382 240 360 Z', 'M246 376 Q256 371 266 376 Q261 383 256 383 Q251 383 246 376 Z'),
        ('mouth_fangs', 'Playful fangs', 'M238 359 Q256 369 274 359 Q268 383 256 384 Q244 383 238 359 Z', 'M246 377 Q256 372 266 377 Q261 384 256 384 Q251 384 246 377 Z'),
        ('mouth_calm', 'Quiet', None, None), ('mouth_smirk', 'Wry smile', None, None), ('mouth_cat', 'Cat smile', None, None)]
    for id_, name, shape, tongue in mouths:
        layers = []
        if shape:
            layers.append(layer(svg(id_ + '_color', p(shape, DEEP) + p(tongue, '#ffffff')), 84, 'lip'))
            detail = p(shape, stroke='#5e2f45', width=2.2)
            if id_ == 'mouth_fangs':
                detail += p('M243 362 l3 8 4 -6 Z M269 362 l-3 8 -4 -6 Z', '#fffaf2', '#5e2f45', 1)
            else:
                detail += p('M244 362 Q256 368 268 362 L266 366 Q256 370 246 366 Z', '#fffaf2', extra='opacity=".9"')
        elif id_ == 'mouth_calm':
            detail = p('M247 365 Q256 369 265 365', stroke='#6e3a52', width=2.4) + p('M251 372 Q256 374 261 372', stroke='#b07b8e', width=1.6, extra='opacity=".7"')
        elif id_ == 'mouth_smirk':
            detail = p('M243 367 Q257 372 270 360', stroke='#6e3a52', width=2.4) + p('M270 360 l3 -2', stroke='#6e3a52', width=2)
        else:
            detail = p('M241 362 Q248 371 256 363 Q264 371 271 362', stroke='#6e3a52', width=2.4)
        layers.append(layer(svg(id_, detail), 85))
        part(id_, name, 'mouth', layers)
    freck = ''.join(f'<circle cx="{x}" cy="{y}" r="{r}" fill="#9a5f63" opacity=".55"/>' for x, y, r in
                    [(182, 318, 1.9), (192, 313, 1.5), (201, 320, 1.8), (211, 315, 1.4), (190, 326, 1.3), (301, 315, 1.4), (311, 320, 1.8), (320, 313, 1.5), (330, 318, 1.9), (322, 326, 1.3)])
    part('freckles', 'Scattered freckles', 'markings', [layer(svg('freckles', freck), 88)])
    star = lambda x, y, r: f'M{x} {y - r} Q{x + r * .2} {y - r * .2} {x + r} {y} Q{x + r * .2} {y + r * .2} {x} {y + r} Q{x - r * .2} {y + r * .2} {x - r} {y} Q{x - r * .2} {y - r * .2} {x} {y - r} Z'
    marks = p(star(186, 330, 9), '#f2d79b', '#8a6a86', 1.2) + p(star(326, 330, 9), '#f2d79b', '#8a6a86', 1.2) + p(star(200, 342, 4), '#f2d79b') + p(star(312, 342, 4), '#f2d79b')
    part('star_marks', 'Starlit cheeks', 'markings', [layer(svg('star_marks', marks), 88)])


# ---------------------------------------------------------------- hair
def mirror_lock(lk, jitter=0):
    out = dict(lk)
    out['c'] = tuple((512 - x + jitter, y) for x, y in lk['c'])
    return out


def both(locks, jitter=4):
    """Left-side locks plus a slightly varied mirror for the right side."""
    return locks + [mirror_lock(lk, jitter) for lk in locks]


def forehead_shadow(points):
    """Untinted cast shadow under the hairline; darkens any skin color."""
    d = 'M' + ' L'.join(f'{x} {y}' for x, y in points) + ' Z'
    g = uid('fs')
    top, bottom = min(y for _, y in points), max(y for _, y in points)
    return (f'<g clip-path="url(#fx)">' + p(d, f'url(#{g})') + '</g>',
            clip('fx', FACE) + lin(g, 0, top, 0, bottom, [(0, SHADOW, .34), (1, SHADOW, 0)]))


PART = (264, 112)
CAP = 'M166 252 C158 160 204 102 264 102 C322 102 358 160 348 252 C332 206 300 178 264 150 C228 178 194 206 166 252 Z'


def radiating(tips, origin=PART, rw=.08, peak=.45, pull=.25):
    """Locks fanning from the parting to (x, y, width) tips; outer locks first."""
    ox, oy = origin
    out = []
    for x, y, w, *bend in tips:
        b = bend[0] if bend else 0
        out.append(dict(c=((ox, oy), (ox + (x - ox) * pull, oy + (y - oy) * .25 - 8),
                           (x + (ox - x) * .12 + b, oy + (y - oy) * .65), (x + b * .6, y)),
                        w=w, rw=rw, peak=peak, strands=3))
    return out


def interleave(a, b):
    out = []
    for i in range(max(len(a), len(b))):
        out += a[i:i + 1] + b[i:i + 1]
    return out


def cap_mass():
    g = uid('cap')
    return (p(CAP, BASE) + p(CAP, f'url(#{g})'),
            lin(g, 0, 100, 0, 250, [(0, '#ffffff', 0), (1, DEEP, .35)]))


def hair():
    # Long flowing layers to the waist (roots hidden behind the head).
    back = [dict(c=((256, 140), (256, 300), (256, 470), (256, 660)), w=176, tip=110, peak=.5, strands=6, dark=.75)]
    flowing = back + both([
        dict(c=((226, 146), (130, 170), (96, 380), (76, 632)), w=84, rw=.45, peak=.4, strands=4, dark=.5),
        dict(c=((214, 150), (122, 262), (178, 440), (110, 652)), w=66, peak=.4, strands=4),
        dict(c=((206, 182), (150, 300), (200, 470), (150, 622)), w=54, peak=.4, strands=3),
        dict(c=((198, 300), (158, 400), (160, 500), (130, 604)), w=34, peak=.3, strands=2),
        dict(c=((204, 220), (172, 330), (216, 470), (188, 582)), w=40, peak=.35, strands=3),
    ], 7)
    hair_part('rear_flowing', 'Long flowing layers', 'rear_hair', flowing, 10, 11)
    back = [dict(c=((256, 140), (256, 280), (256, 420), (256, 566)), w=164, tip=90, peak=.5, strands=6, dark=.75)]
    waves = back + both([
        dict(c=((222, 146), (112, 210), (190, 340), (108, 486)), w=76, rw=.45, peak=.4, strands=4, dark=.5),
        dict(c=((212, 158), (124, 286), (212, 400), (132, 548)), w=60, peak=.4, strands=4),
        dict(c=((206, 198), (148, 304), (226, 420), (168, 506)), w=46, peak=.35, strands=3),
    ], 8)
    hair_part('rear_waves', 'Long waves', 'rear_hair', waves, 10, 12)
    # Twin buns with tails: short nape plus two coiled buns.
    nape = [dict(c=((256, 140), (256, 220), (256, 300), (256, 362)), w=196, tip=130, peak=.5, strands=5, dark=.65)]
    tails = both([dict(c=((176, 166), (146, 230), (174, 326), (138, 430)), w=30, rw=.45, peak=.3, strands=3)])
    body, defs, shine, shine_defs = hair_locks('updo', nape + tails, 13)
    for cx in [170, 342]:
        cid, gid = uid('bun'), uid('bg')
        circle = f'M{cx - 46} 140 A46 44 0 1 1 {cx + 46} 140 A46 44 0 1 1 {cx - 46} 140 Z'
        defs += clip(cid, circle) + rad(gid, cx - 12, 124, 62, [(0, '#ffffff', .0), (0.6, SHADE, .2), (1, DEEP, .7)])
        body += p(circle, BASE) + f'<g clip-path="url(#{cid})">' + p(circle, f'url(#{gid})')
        for k in range(6):
            r = 14 + k * 6
            a0 = k * 53
            x1, y1 = cx + r * math.cos(math.radians(a0)), 140 + r * .95 * math.sin(math.radians(a0))
            x2, y2 = cx + r * math.cos(math.radians(a0 + 240)), 140 + r * .95 * math.sin(math.radians(a0 + 240))
            body += p(f'M{x1:.1f} {y1:.1f} A{r} {r * .95:.1f} 0 1 1 {x2:.1f} {y2:.1f}', stroke=DEEP if k % 2 else '#ffffff',
                      width=1.4 if k % 2 else 2.0, extra=f'opacity="{.45 if k % 2 else .55}"')
        body += '</g>' + p(circle, stroke=LINE, width=2.0, extra='opacity=".85"')
        shine += p(f'M{cx - 30} 122 A34 32 0 0 1 {cx + 6} 106', stroke='#fff8fb', width=4.5, extra='opacity=".3"')
    part('updo_buns', 'Twin buns with tails', 'rear_hair',
         [layer(svg('updo_buns_color', body, defs), 10, 'hair_primary', True), layer(svg('updo_buns_shine', shine, shine_defs), 11)])

    cap_body, cap_defs = cap_mass()
    left = radiating([(160, 246, 52, -6), (172, 256, 44, -4), (194, 244, 38), (214, 222, 32, 4)])
    right = radiating([(354, 246, 50, 6), (342, 256, 42, 4), (320, 242, 36), (302, 218, 30, -4)])
    crown = interleave(left, right)
    # Curtain front: long side locks in front of the shoulders, under the crown.
    sides = both([
        dict(c=((182, 192), (148, 262), (152, 386), (138, 522)), w=42, rw=.35, peak=.5, strands=3),
        dict(c=((186, 222), (156, 302), (170, 402), (158, 484)), w=26, rw=.4, peak=.5, strands=2),
    ], 6)
    body, defs, shine, shine_defs = hair_locks('curtain', sides, 21)
    cbody, cdefs, cshine, cshine_defs = hair_locks('crown', crown, 22, ring=(PART[0], PART[1], 54, 82, 15, 165))
    sh = forehead_shadow([(176, 214), (230, 180), (264, 162), (296, 180), (336, 214), (336, 264), (176, 264)])
    part('front_parted', 'Curtain locks', 'front_hair',
         [layer(svg('front_parted_shade', sh[0], sh[1]), 52),
          layer(svg('front_parted_color', body + cap_body + cbody, defs + cap_defs + cdefs), 100, 'hair_primary', True),
          layer(svg('front_parted_shine', cshine, cshine_defs), 101)])
    # Tucked crown: neat cap with short sideburn wisps, for updos.
    cap_body, cap_defs = cap_mass()
    tuck_l = radiating([(166, 244, 50, -4), (182, 252, 42), (200, 238, 36, 4), (216, 220, 30, 6)])
    tuck_r = radiating([(348, 244, 48, 4), (334, 252, 40), (316, 236, 34, -4), (300, 218, 28, -6)])
    wisps = both([dict(c=((180, 230), (168, 268), (178, 300), (164, 334)), w=16, rw=.5, peak=.3, strands=1)], 4)
    body, defs, _, _ = hair_locks('wisp', wisps, 23)
    cbody, cdefs, cshine, cshine_defs = hair_locks('tuck', interleave(tuck_l, tuck_r), 24, ring=(PART[0], PART[1], 54, 80, 15, 165))
    sh = forehead_shadow([(176, 214), (230, 182), (264, 164), (296, 182), (336, 214), (336, 260), (176, 260)])
    part('front_short', 'Tucked crown', 'front_hair',
         [layer(svg('front_short_shade', sh[0], sh[1]), 52),
          layer(svg('front_short_color', body + cap_body + cbody, defs + cap_defs + cdefs), 100, 'hair_primary', True),
          layer(svg('front_short_shine', cshine, cshine_defs), 101)])
    # Wispy fringe: clumps radiating from the crown, varied lengths.
    origin = (258, 118)
    tips = [(198, 232, 34, -6), (318, 228, 32, 6), (214, 244, 40, -4), (302, 242, 38, 4), (236, 250, 42, -2), (280, 248, 40, 3), (258, 244, 38)]
    hair_part('fringe_wisps', 'Face-framing wisps', 'fringe', radiating(tips, origin, rw=.06, peak=.55, pull=.2), 110, 31,
              shade_layer=forehead_shadow([(196, 226), (258, 244), (320, 226), (320, 286), (196, 286)]), ring=(258, 118, 48, 72, 20, 160))
    # Blunt hime fringe: one solid mass with a crisp, slightly notched edge.
    edge = [(326, 250), (316, 256), (304, 251), (290, 257), (274, 252), (258, 258), (242, 252), (226, 257), (212, 251), (198, 256), (188, 250)]
    mass = 'M188 250 C184 174 216 128 258 126 C300 128 330 174 326 250 ' + ' '.join(f'L{x} {y}' for x, y in edge) + ' Z'
    g, cid = uid('fb'), uid('fc')
    defs = lin(g, 0, 126, 0, 258, [(0, '#ffffff', 0), (.55, BASE, 0), (1, DEEP, .45)]) + clip(cid, mass)
    body = p(mass, BASE) + f'<g clip-path="url(#{cid})">' + p(mass, f'url(#{g})')
    rng = random.Random(33)
    for x in range(192, 326, 7):
        body += p(f'M258 118 Q{(x + 258) / 2 + rng.uniform(-3, 3):.0f} 190 {x} 256', stroke=DEEP, width=rng.uniform(.7, 1.2), extra=f'opacity="{rng.uniform(.2, .4):.2f}"')
    ring_streaks = ''
    for a in range(30, 151, 6):
        ca, sa = math.cos(math.radians(a)), math.sin(math.radians(a))
        r1, r2 = 50 + rng.uniform(-3, 4), 76 + rng.uniform(-6, 4)
        ring_streaks += p(f'M{258 + ca * r1:.1f} {118 + sa * r1:.1f} L{258 + ca * (r1 + r2) / 2 + 2:.1f} {118 + sa * (r1 + r2) / 2:.1f} L{258 + ca * r2:.1f} {118 + sa * r2:.1f} L{258 + ca * (r1 + r2) / 2 - 2:.1f} {118 + sa * (r1 + r2) / 2:.1f} Z', '#ffffff')
    body += f'<g opacity=".55">{ring_streaks}</g></g>'
    body += p('M188 250 C184 174 216 128 258 126 C300 128 330 174 326 250', stroke=LINE, width=1.6, extra='opacity=".35"')
    body += p('M188 250 ' + ' '.join(f'L{x} {y}' for x, y in edge[::-1]) + ' M326 250 L326 250', stroke=LINE, width=2.0, extra='opacity=".85"')
    sh = forehead_shadow([(186, 246), (326, 246), (326, 290), (186, 290)])
    part('fringe_blunt', 'Blunt fringe', 'fringe',
         [layer(svg('fringe_blunt_shade', sh[0], sh[1]), 52), layer(svg('fringe_blunt_color', body, defs), 110, 'hair_primary', True),
          layer(svg('fringe_blunt_shine', f'<g clip-path="url(#{cid})" opacity=".3">{ring_streaks}</g>', clip(cid, mass)), 111)])


# ---------------------------------------------------------------- clothing
def star_path(x, y, r, k=.22):
    return (f'M{x} {y - r} Q{x + r * k} {y - r * k} {x + r} {y} Q{x + r * k} {y + r * k} {x} {y + r} '
            f'Q{x - r * k} {y + r * k} {x - r} {y} Q{x - r * k} {y - r * k} {x} {y - r} Z')


def clothing():
    # Velvet bodice: sweetheart neckline, puff sleeves, lace and ribbon lacing.
    bodice = 'M150 506 Q200 520 236 528 Q256 548 276 528 Q312 520 362 506 L392 640 H120 Z'
    puff_l = 'M82 572 C70 506 122 466 184 470 C210 494 206 548 176 578 C146 600 98 602 82 572 Z'
    puff_r = 'M430 572 C442 506 390 466 328 470 C302 494 306 548 336 578 C366 600 414 602 430 572 Z'
    arm_l, arm_r = 'M86 560 L66 640 H150 L166 572 Z', 'M426 560 L446 640 H362 L346 572 Z'
    defs = lin('vb', 0, 500, 0, 640, [(0, '#ffffff', .0), (1, DEEP, .45)])
    color = ''
    for d in [arm_l, arm_r, bodice]:
        color += p(d, BASE) + p(d, 'url(#vb)')
    for x in [178, 214, 298, 334]:
        color += p(f'M{x} 540 Q{x + 6} 590 {x + (8 if x < 256 else -8)} 640', stroke=DEEP, width=7, extra='opacity=".28"')
        color += p(f'M{x + 10} 548 Q{x + 14} 590 {x + 14} 640', stroke='#ffffff', width=3, extra='opacity=".35"')
    color += p(bodice, stroke=LINE, width=2.2)
    for d, cx in [(puff_l, 140), (puff_r, 372)]:
        g = uid('pf')
        defs += rad(g, cx - 10, 500, 90, [(0, '#ffffff', .25), (0.6, BASE, 0), (1, DEEP, .55)])
        color += p(d, BASE) + p(d, f'url(#{g})')
        for k in range(5):
            a = math.radians(-150 + k * 28)
            color += p(f'M{cx} 586 Q{cx + 40 * math.cos(a):.0f} {540 + 40 * math.sin(a):.0f} {cx + 62 * math.cos(a):.0f} {536 + 58 * math.sin(a):.0f}',
                       stroke=DEEP, width=2, extra='opacity=".45"')
        color += p(d, stroke=LINE, width=2.2)
    details = ''
    for i in range(16):
        t = i / 15
        if t < .5:
            x, y = 150 + (236 - 150) * t * 2, 506 + (528 - 506) * t * 2
        else:
            x, y = 276 + (362 - 276) * (t - .5) * 2, 528 + (506 - 528) * (t - .5) * 2
        details += (f'<circle cx="{x:.1f}" cy="{y + 4:.1f}" r="6.5" fill="{CREAM}" stroke="#b9a6b8" stroke-width="1"/>'
                    f'<circle cx="{x:.1f}" cy="{y + 5:.1f}" r="1.8" fill="#9c8aa0" opacity=".7"/>')
    for y in range(556, 640, 20):
        details += p(f'M244 {y} L268 {y + 14} M268 {y} L244 {y + 14}', stroke='#e9cf9a', width=3)
        details += f'<circle cx="242" cy="{y}" r="2.4" fill="#d4b77f"/><circle cx="270" cy="{y}" r="2.4" fill="#d4b77f"/>'
    details += p('M256 544 q-22 -16 -26 2 q8 12 26 -2 q22 -16 26 2 q-8 12 -26 -2 Z', '#e9cf9a', '#8f6f5d', 1.2)
    details += p('M252 548 l-8 22 M260 548 l8 22', stroke='#e9cf9a', width=3)
    for cx in [116, 396]:
        details += ''.join(f'<circle cx="{cx + (k - 3) * 9}" cy="{588 + abs(k - 3) * 2}" r="5" fill="{CREAM}" stroke="#b9a6b8" stroke-width="1"/>' for k in range(7))
    part('velvet_bodice', 'Velvet reverie bodice', 'clothing',
         [layer(svg('velvet_bodice_color', color, defs), 30, 'cloth_primary'), layer(svg('velvet_bodice_details', details), 32)], collection='Velvet')

    # Carnival: harlequin top with a pleated ruff.
    top = 'M96 528 Q124 478 190 466 L226 470 Q256 488 286 470 L322 466 Q388 478 416 528 Q432 580 442 640 H70 Q80 580 96 528 Z'
    defs = clip('ct', top) + lin('cs', 0, 470, 0, 640, [(0, '#ffffff', 0), (1, DEEP, .4)])
    color = p(top, BASE) + '<g clip-path="url(#ct)">'
    for row in range(-1, 6):
        for col in range(-1, 10):
            x, y = 40 + col * 52 + (26 if row % 2 else 0), 470 + row * 40
            color += p(f'M{x} {y - 20} L{x + 26} {y} L{x} {y + 20} L{x - 26} {y} Z', SHADE if (row + col) % 2 else '#ffffff')
    color += p(top, 'url(#cs)') + '</g>' + p(top, stroke=LINE, width=2.2)
    details = ''
    n = 22
    outer, inner = [], []
    for k in range(n + 1):
        a = math.pi * k / n
        outer.append((256 - math.cos(a) * 132, 470 + math.sin(a) * 40 - 18))
        inner.append((256 - math.cos(a) * 46, 452 + math.sin(a) * 16))
    edge = f'M{outer[0][0]:.1f} {outer[0][1]:.1f}'
    for k in range(n):
        (x1, y1), (x2, y2) = outer[k], outer[k + 1]
        mx, my = (x1 + x2) / 2, (y1 + y2) / 2
        dx, dy = x2 - x1, y2 - y1
        edge += f' Q{mx + dy * .55:.1f} {my - dx * .55 + 10:.1f} {x2:.1f} {y2:.1f}'
    ring = edge + ' ' + ' '.join(f'L{x:.1f} {y:.1f}' for x, y in inner[::-1]) + ' Z'
    rg = uid('rf')
    details += f'<defs>{clip(rg, ring)}</defs>' + p(ring, CREAM)
    details += f'<g clip-path="url(#{rg})">'
    for k in range(n):
        (ox1, oy1), (ox2, oy2) = outer[k], outer[k + 1]
        (ix1, iy1), (ix2, iy2) = inner[k], inner[k + 1]
        details += p(f'M{ix1:.1f} {iy1:.1f} L{ox1:.1f} {oy1 + 14:.1f} L{(ox1 + ox2) / 2:.1f} {(oy1 + oy2) / 2 + 14:.1f} L{(ix1 + ix2) / 2:.1f} {(iy1 + iy2) / 2:.1f} Z',
                     '#b7a3c4', extra='opacity=".45"')
        details += p(f'M{ix1:.1f} {iy1:.1f} L{ox1:.1f} {oy1 + 16:.1f}', stroke='#8e7aa0', width=1.2, extra='opacity=".6"')
    details += '</g>' + p(ring, stroke='#6f5b80', width=1.8)
    for y in [528, 570, 612]:
        details += f'<circle cx="256" cy="{y}" r="9" fill="#e9c77f" stroke="#8a6a52" stroke-width="1.4"/><circle cx="253" cy="{y - 3}" r="3" fill="#fff6d8"/>'
    part('carnival_ruff', 'Midnight carnival ruff', 'clothing',
         [layer(svg('carnival_ruff_color', color, defs), 30, 'cloth_primary'), layer(svg('carnival_ruff_details', details), 32)], collection='Carnival')

    # Celestial drape, redrawn with folds and embroidery.
    drape = 'M96 528 Q124 478 184 466 L214 456 Q238 520 256 560 Q274 520 298 456 L328 466 Q388 478 416 528 Q432 580 442 640 H70 Q80 580 96 528 Z'
    defs = clip('cd', drape) + lin('cg', 0, 460, 0, 640, [(0, '#ffffff', .1), (1, DEEP, .45)])
    color = p(drape, BASE) + '<g clip-path="url(#cd)">' + p(drape, 'url(#cg)')
    for x, bend in [(130, -20), (176, -8), (336, 8), (382, 20), (226, -4), (286, 4)]:
        color += p(f'M{x} 500 Q{x + bend} 570 {x + bend * 1.6} 640', stroke=DEEP, width=8, extra='opacity=".25"')
        color += p(f'M{x + 9} 506 Q{x + 9 + bend} 570 {x + 9 + bend * 1.6} 640', stroke='#ffffff', width=3, extra='opacity=".3"')
    color += '</g>' + p(drape, stroke=LINE, width=2.2)
    neck = 'M214 456 Q238 520 256 560 Q274 520 298 456'
    details = p(neck, stroke='#e6c886', width=5) + p(neck, stroke='#8a6a52', width=1.2, extra='opacity=".6"')
    for x, y, r in [(150, 560, 9), (178, 610, 6), (352, 548, 7), (380, 600, 10), (120, 620, 5)]:
        details += p(star_path(x, y, r), '#efd28f', extra='opacity=".9"')
    details += p('M266 556 A14 14 0 1 0 270 580 A11 11 0 0 1 266 556 Z', '#efd28f', '#8a6a52', 1.4)
    part('celestial_drape', 'Celestial drape', 'clothing',
         [layer(svg('celestial_drape_color', color, defs), 30, 'cloth_primary'), layer(svg('celestial_drape_details', details), 32)], collection='Celestial')


# ---------------------------------------------------------------- accessories
def accessories():
    choker = p('M218 430 Q256 446 294 430 L294 444 Q256 460 218 444 Z', '#2d2033', '#5b4560', 1.4)
    choker += ''.join(f'<circle cx="{x}" cy="{447 + 8 * (1 - ((x - 256) / 40) ** 2):.1f}" r="3.2" fill="{CREAM}" opacity=".9"/>' for x in range(222, 292, 8))
    choker += ('<ellipse cx="256" cy="452" rx="10" ry="12" fill="#e9c77f" stroke="#7b5a4a" stroke-width="1.4"/>'
               '<ellipse cx="256" cy="452" rx="6" ry="8" fill="#c4506c"/><ellipse cx="254" cy="449" rx="2" ry="2.6" fill="#ffd9e2"/>')
    part('velvet_choker', 'Velvet cameo choker', 'choker', [layer(svg('velvet_choker', choker), 146)], collection='Velvet')
    rose = ''
    for k, (dx, dy, r) in enumerate([(0, 0, 22), (-8, -4, 15), (7, -6, 12), (0, -2, 7)]):
        rose += f'<circle cx="{326 + dx}" cy="{170 + dy}" r="{r}" fill="{["#7d1f3c", "#a8304f", "#c2405e", "#e06a83"][k]}" stroke="#4a1426" stroke-width="1.3"/>'
    rose += p('M318 170 q8 -10 16 0 q-8 8 -16 0 M312 178 q12 6 24 -4', stroke='#4a1426', width=1.4, extra='opacity=".7"')
    rose += p('M300 186 q-22 4 -30 -10 q16 -8 30 10 Z M350 184 q22 6 28 -8 q-16 -8 -28 8 Z', '#5c7a52', '#2f3f2c', 1.2)
    rose += p('M330 190 q-6 30 -18 44 M334 190 q10 28 4 48', stroke='#2d2033', width=4)
    part('rose_clip', 'Velvet rose', 'hair_clip', [layer(svg('rose_clip', rose), 130)], collection='Velvet')
    clip_art = p(star_path(318, 168, 17), '#f1d48f', '#7b5a4a', 1.6) + p(star_path(340, 190, 8), '#f1d48f', '#7b5a4a', 1.2) + '<circle cx="314" cy="163" r="3" fill="#fff6d8"/>'
    clip_art += p(star_path(196, 166, 12), '#f1d48f', '#7b5a4a', 1.4)
    part('evening_clip', 'Evening star clips', 'hair_clip', [layer(svg('evening_clip', clip_art), 130)])
    defs = lin('hn', 0, 100, 0, 180, [(0, '#fff8ea', 1), (1, '#bfa98d', 1)])
    horns = ''
    for side in [-1, 1]:
        x = 256 + side * 76
        d = f'M{x - side * 14} 170 Q{x + side * 26} 150 {x + side * 22} 92 Q{x + side * 4} 132 {x - side * 26} 150 Z'
        horns += p(d, 'url(#hn)', INK, 2.2) + ''.join(p(f'M{x - side * (12 - k * 6)} {152 - k * 14} q{side * 10} -2 {side * 16} 4', stroke='#a48f78', width=1.4) for k in range(3))
    part('little_horns', 'Crescent horns', 'head_feature', [layer(svg('little_horns', horns, defs), 120)])
    pendant = (p('M218 446 Q256 492 294 446', stroke='#e6c886', width=2.2) + p('M262 488 A13 13 0 1 0 268 508 A11 11 0 0 1 262 488 Z', '#efd28f', '#7b5a4a', 1.4)
               + '<circle cx="257" cy="497" r="2" fill="#fff6d8"/>')
    part('keeper_keepsake', 'Crescent keepsake', 'necklace', [layer(svg('keeper_keepsake', pendant), 150)], False, 'moon_pendant')


# ---------------------------------------------------------------- backgrounds
def backgrounds():
    frame = '<rect x="18" y="18" width="476" height="604" rx="24" fill="none" stroke="#e2c48c" stroke-width="2" opacity=".45"/>'
    rng = random.Random(7)
    defs = rad('mg', 256, 170, 330, [(0, '#5a4a78', 1), (0.55, '#33294a', 1), (1, '#1d1729', 1)])
    defs += rad('moon', 256, 122, 120, [(0, '#fff3d6', .55), (1, '#fff3d6', 0)])
    defs += lin('win', 0, 40, 0, 520, [(0, '#3d3a6a', 1), (1, '#2a2445', 1)])
    art = '<rect width="512" height="640" rx="34" fill="url(#mg)"/>'
    art += p('M78 600 V230 Q78 52 256 40 Q434 52 434 230 V600 Z', 'url(#win)', '#120e1a', 6, 'opacity=".9"')
    art += ('<circle cx="256" cy="122" r="120" fill="url(#moon)"/><circle cx="256" cy="122" r="36" fill="#f4e6c8"/>'
            '<circle cx="246" cy="114" r="8" fill="#dccdb0" opacity=".6"/><circle cx="268" cy="132" r="5" fill="#dccdb0" opacity=".5"/>')
    art += p('M256 40 V600 M78 300 H434', stroke='#120e1a', width=6, extra='opacity=".8"')
    for _ in range(40):
        x, y = rng.uniform(90, 422), rng.uniform(60, 560)
        art += f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{rng.uniform(.8, 2.2):.1f}" fill="#fff4dc" opacity="{rng.uniform(.3, .9):.2f}"/>'
    for x in [40, 472]:
        art += p(f'M{x} 640 V200', stroke='#2a2034', width=40, extra='opacity=".7"')
    part('back_midnight', 'Midnight window', 'background', [layer(svg('back_midnight', art + frame, defs), 0)])
    defs = rad('vg', 256, 260, 300, [(0, '#8c4a63', 1), (0.6, '#4e2639', 1), (1, '#25131d', 1)])
    art = '<rect width="512" height="640" rx="34" fill="url(#vg)"/>'
    for i, x in enumerate(range(-10, 540, 46)):
        art += p(f'M{x} 0 Q{x + 14} 320 {x - 6} 640', stroke='#1c0d15' if i % 2 else '#c46b8a', width=22 if i % 2 else 10, extra=f'opacity="{.35 if i % 2 else .18}"')
    art += '<ellipse cx="256" cy="300" rx="170" ry="210" fill="#ffd9c4" opacity=".08"/>'
    art += p('M40 0 Q120 130 52 260 Q30 300 40 640 H0 V0 Z M472 0 Q392 130 460 260 Q482 300 472 640 H512 V0 Z', '#3a1828', extra='opacity=".85"')
    part('back_velvet', 'Velvet curtain', 'background', [layer(svg('back_velvet', art + frame, defs), 0)], collection='Velvet')
    defs = rad('cg2', 256, 220, 360, [(0, '#5d3f7c', 1), (1, '#241634', 1)])
    art = '<rect width="512" height="640" rx="34" fill="url(#cg2)"/>'
    for k in range(-6, 7):
        art += p(f'M256 -20 L{256 + k * 90} 660 L{256 + k * 90 + 45} 660 Z', '#f3dfe8' if k % 2 else '#b0335a', extra='opacity=".14"')
    for row, y0 in enumerate([90, 150]):
        pts = [(x, y0 + 26 * math.sin(math.pi * (x - 30) / 452)) for x in range(30, 490, 38)]
        art += p('M' + ' L'.join(f'{x:.0f} {y:.0f}' for x, y in pts), stroke='#1a1022', width=1.6)
        for i, (x, y) in enumerate(pts):
            g = uid('lt')
            color = ['#ffd27a', '#ff8fb0', '#8fe0d6'][(i + row) % 3]
            defs += rad(g, x, y + 8, 18, [(0, color, .55), (1, color, 0)])
            art += f'<circle cx="{x:.0f}" cy="{y + 8:.0f}" r="18" fill="url(#{g})"/><circle cx="{x:.0f}" cy="{y + 8:.0f}" r="4.5" fill="{color}"/>'
    for _ in range(26):
        x, y, r = rng.uniform(40, 472), rng.uniform(200, 600), rng.uniform(3, 7)
        art += p(star_path(round(x), round(y), round(r, 1), .3), rng.choice(['#ffd27a', '#ff8fb0', '#c7afdb']), extra=f'opacity="{rng.uniform(.25, .6):.2f}"')
    part('back_carnival', 'Carnival tent', 'background', [layer(svg('back_carnival', art + frame, defs), 0)], collection='Carnival')


# ---------------------------------------------------------------- catalog
def generate():
    PARTS.clear()
    if OUT.exists():
        for old in OUT.glob('*.svg'):
            old.unlink()
    bases = [base()]
    ears(); eyes(); brows(); nose_mouth(); hair(); clothing(); accessories(); backgrounds()
    palettes = {name: rgba(color) for name, color in {
        'ink': '2a2433', 'ivory': 'eaddc6', 'rose': 'd98fae', 'teal': '4fb3ae', 'lilac': 'b79ad6', 'copper': 'cc8058',
        'cobalt': '5c86d6', 'moss': '8daa78', 'cream_skin': 'f2cdbd', 'tan_skin': 'c99079', 'deep_skin': '8a5c50',
        'violet_skin': 'c6a6d6', 'blue_skin': 'a6c4dc', 'amber': 'd69a3e', 'forest': '4f9a7a', 'lip': 'd47b93',
        'blond': 'e8cc92', 'plum': '6b4a85', 'chocolate': '6e4a40', 'snow': 'f1ecf4', 'wine': '8a2c4c',
        'crimson': 'c23a58', 'violet': '7651b5', 'candy': 'e07aa6', 'charcoal': '3a3340', 'gold': 'e0b25a'}.items()}
    slots = {s: dict(required=s in ['background', 'clothing', 'eyes', 'brows', 'nose', 'mouth', 'ears']) for s in dict.fromkeys(q['slot'] for q in PARTS)}
    anchors_by_slot = {'background': ['frame'], 'rear_hair': ['crown'], 'front_hair': ['crown'], 'fringe': ['crown'],
                       'ears': ['ear_left', 'ear_right'], 'eyes': ['eye_left', 'eye_right'], 'brows': ['eye_left', 'eye_right'],
                       'nose': ['nose'], 'mouth': ['mouth'], 'markings': ['cheek_left', 'cheek_right'], 'clothing': ['shoulders'],
                       'head_feature': ['crown'], 'hair_clip': ['crown'], 'choker': ['neck'], 'necklace': ['neck']}
    for component in PARTS:
        component['requires_anchors'] = anchors_by_slot[component['slot']]
    default = dict(version=1, base='keeper_bust_v1', hair_pattern='gradient',
                   parts=dict(background='back_midnight', rear_hair='rear_flowing', front_hair='front_parted', fringe='fringe_wisps',
                              clothing='velvet_bodice', ears='ears_human', eyes='eyes_soft', brows='brows_soft', nose='nose_soft', mouth='mouth_smile'),
                   colors={k: palettes[v] for k, v in dict(skin='cream_skin', hair_primary='ink', hair_secondary='rose', eye_left='amber',
                                                           eye_right='amber', cloth_primary='wine', lip='lip').items()})

    def look(name, choices, colors, pattern):
        result = json.loads(json.dumps(default))
        for slot, id_ in choices.items():
            if id_: result['parts'][slot] = id_
            else: result['parts'].pop(slot, None)
        for channel, color in colors.items():
            result['colors'][channel] = palettes[color]
        result['hair_pattern'] = pattern
        return dict(name=name, appearance=result)

    looks = [
        look('Velvet reverie', dict(eyes='eyes_almond', mouth='mouth_smirk', choker='velvet_choker', hair_clip='rose_clip', background='back_velvet'),
             dict(hair_primary='ink', hair_secondary='wine', cloth_primary='wine', eye_left='crimson', eye_right='crimson'), 'gradient'),
        look('Carnival star', dict(rear_hair='updo_buns', front_hair='front_short', fringe='fringe_blunt', clothing='carnival_ruff', eyes='eyes_wink',
                                   brows='brows_playful', mouth='mouth_fangs', markings='star_marks', hair_clip='evening_clip', background='back_carnival'),
             dict(skin='deep_skin', hair_primary='candy', hair_secondary='teal', cloth_primary='violet', eye_left='gold', eye_right='gold'), 'split'),
        look('Celestial dusk', dict(rear_hair='rear_waves', fringe='', clothing='celestial_drape', ears='ears_elf', head_feature='little_horns',
                                    eyes='eyes_dreamy', mouth='mouth_calm', markings='freckles', necklace='keeper_keepsake'),
             dict(skin='blue_skin', hair_primary='snow', hair_secondary='lilac', cloth_primary='plum', eye_left='cobalt', eye_right='rose'), 'streaks')]
    expressions = [look(name, dict(eyes=e, brows=b, mouth=mo), dict(hair_primary='chocolate', hair_secondary='copper', cloth_primary='plum',
                                                                     eye_left='forest', eye_right='forest'), 'solid')
                   for name, e, b, mo in [('Sparkling smile', 'eyes_soft', 'brows_soft', 'mouth_smile'), ('Cat-eye smirk', 'eyes_almond', 'brows_bold', 'mouth_smirk'),
                                          ('Dreamy calm', 'eyes_dreamy', 'brows_soft', 'mouth_calm'), ('Surprised', 'eyes_round', 'brows_playful', 'mouth_cat'),
                                          ('Wink', 'eyes_wink', 'brows_playful', 'mouth_fangs'), ('Delighted', 'eyes_happy', 'brows_worried', 'mouth_smile')]]
    data = dict(version=1, provenance='keeper-painted-pilot-v2', bases=bases, parts=PARTS, slots=slots, palettes=palettes,
                hair_patterns=['solid', 'split', 'streaks', 'gradient'], default_appearance=default, review_looks=looks, expression_looks=expressions)
    (ROOT / 'content/keeper_portraits_v2_pilot.json').write_text(json.dumps(data, indent=2) + '\n', encoding='utf-8', newline='\n')
    # Same texture cap as v1 once Godot has imported the files.
    for imported in OUT.glob('*.svg.import'):
        text = imported.read_text(encoding='utf-8')
        if 'process/size_limit=0' in text:
            imported.write_text(text.replace('process/size_limit=0', 'process/size_limit=512'), encoding='utf-8', newline='\n')
    print(f'pilot v2: {len(PARTS)} parts, {len(list(OUT.glob("*.svg")))} svg layers')


if __name__ == '__main__':
    generate()


