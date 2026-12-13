"""Placeholder stand-ins for Velvet's tale, "An Occasion of Our Own".

Simple vector shapes, written by Claude so the maskmaking can be built and
played before any painting exists. They are not artwork and not approved:
every file is replaced by the painted asset at the same path (or the scene's
layers are pointed at new paths). docs/tales/VELVET_ART_SPEC.md says what is
to be painted.

One frame for every layer: 640 x 400, so layers stack with no offsets. The
mask's fabric layers are light greys and white, because the game multiplies
them by the chosen fabric colour; trim and embroidery are separate, untinted
layers. Every ornament sits on the same point, ORNAMENT, which every mask
covers with fabric.

    python tools/create_velvet_placeholders.py
"""
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "assets" / "tales" / "placeholder" / "velvet_mask"
W, H = 640, 400
CENTRE_X = 320
EYES = [(268, 196), (372, 196)]
EYE = (31, 17)
ORNAMENT = (320, 160)
GOLD = "#c9a55a"


def svg(body: str, defs: str = "") -> str:
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">'
            f'<defs>{defs}</defs>{body}</svg>\n')


def mirror(x: float) -> float:
    return 2 * CENTRE_X - x


def half_to_path(start, curves):
    """A shape symmetric about the centre line: the right half as cubic
    curves from `start` (on the centre line) to a point on the centre line;
    the left half is the same, mirrored and walked back."""
    d = [f"M{start[0]},{start[1]}"]
    for c1, c2, end in curves:
        d.append(f"C{c1[0]},{c1[1]} {c2[0]},{c2[1]} {end[0]},{end[1]}")
    points = [start] + [end for _, _, end in curves]
    for index in range(len(curves) - 1, -1, -1):
        c1, c2, _ = curves[index]
        back = points[index]
        d.append(f"C{mirror(c2[0])},{c2[1]} {mirror(c1[0])},{c1[1]} {mirror(back[0])},{back[1]}")
    d.append("Z")
    return " ".join(d)


def eyes_path() -> str:
    rx, ry = EYE
    return " ".join(f"M{x - rx},{y} a{rx},{ry} 0 1,0 {2 * rx},0 a{rx},{ry} 0 1,0 {-2 * rx},0 Z" for x, y in EYES)


FABRIC = ('<linearGradient id="fabric" x1="0" y1="0" x2="0" y2="1">'
          '<stop offset="0" stop-color="#ffffff"/><stop offset="0.55" stop-color="#ececec"/>'
          '<stop offset="1" stop-color="#bdbdbd"/></linearGradient>')

SHAPES = {
    # Sweeping, delicate, like moth wings.
    "moth": half_to_path((320, 150), [
        ((352, 132), (404, 104), (470, 100)),
        ((524, 97), (552, 118), (548, 142)),
        ((543, 170), (505, 184), (474, 192)),
        ((514, 206), (524, 236), (492, 250)),
        ((452, 264), (382, 242), (346, 224)),
        ((336, 220), (326, 230), (320, 234)),
    ]),
    # Softly scalloped, like overlapping petals.
    "rose": None,
    # An evening moon, its horns raised at either side.
    "crescent": "M126,104 C148,232 250,264 320,264 C390,264 492,232 514,104 C470,162 400,144 320,144 C240,144 170,162 126,104 Z",
}


def rose_path() -> str:
    import math
    cx, cy, rx, ry, petals = 320, 194, 178, 80, 16
    points = []
    for index in range(petals):
        angle = -math.pi / 2 + index * 2 * math.pi / petals
        points.append((cx + rx * math.cos(angle), cy + ry * math.sin(angle)))
    d = [f"M{points[0][0]:.1f},{points[0][1]:.1f}"]
    for index in range(petals):
        a, b = points[index], points[(index + 1) % petals]
        mid_angle = -math.pi / 2 + (index + 0.5) * 2 * math.pi / petals
        bulge = 1.16
        control = (cx + rx * bulge * math.cos(mid_angle), cy + ry * bulge * 1.12 * math.sin(mid_angle))
        d.append(f"Q{control[0]:.1f},{control[1]:.1f} {b[0]:.1f},{b[1]:.1f}")
    d.append("Z")
    return " ".join(d)


SHAPES["rose"] = rose_path()

EMBROIDERY = {
    "moth": ('<path d="M352,170 C400,150 450,128 520,124 M352,214 C400,214 450,228 488,240 '
             'M288,170 C240,150 190,128 120,124 M288,214 C240,214 190,228 152,240" '
             f'fill="none" stroke="{GOLD}" stroke-width="2" stroke-dasharray="6 5" opacity="0.85"/>'
             f'<circle cx="512" cy="140" r="5" fill="{GOLD}"/><circle cx="128" cy="140" r="5" fill="{GOLD}"/>'),
    "rose": ('<path d="M220,150 Q250,130 280,150 M360,150 Q390,130 420,150 M200,232 Q240,252 280,236 '
             'M360,236 Q400,252 440,232 M170,194 Q190,176 210,194 M430,194 Q450,176 470,194" '
             f'fill="none" stroke="{GOLD}" stroke-width="2.2" opacity="0.85"/>'),
    "crescent": "".join(f'<path d="M{x},{y - 7} L{x + 2.2},{y - 2.2} L{x + 7},{y} L{x + 2.2},{y + 2.2} L{x},{y + 7} '
                        f'L{x - 2.2},{y + 2.2} L{x - 7},{y} L{x - 2.2},{y - 2.2} Z" fill="{GOLD}"/>'
                        for x, y in [(170, 168), (470, 168), (214, 236), (426, 236), (320, 244)]),
}


def fabric(shape: str) -> str:
    body = (f'<path d="{SHAPES[shape]} {eyes_path()}" fill="url(#fabric)" fill-rule="evenodd"/>'
            # Soft folds, still grey, so the colour carries them.
            f'<path d="{SHAPES[shape]}" fill="none" stroke="#d2d2d2" stroke-width="10" opacity="0.6"/>')
    return svg(body, FABRIC)


def trim(shape: str) -> str:
    rx, ry = EYE
    rims = "".join(f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="none" stroke="{GOLD}" stroke-width="3"/>' for x, y in EYES)
    body = f'<path d="{SHAPES[shape]}" fill="none" stroke="{GOLD}" stroke-width="3"/>{rims}{EMBROIDERY[shape]}'
    return svg(body)


def ornament(kind: str) -> str:
    x, y = ORNAMENT
    setting = f'<circle cx="{x}" cy="{y}" r="15" fill="{GOLD}"/><circle cx="{x}" cy="{y}" r="12" fill="#8a6d36"/>'
    if kind == "pearl":
        defs = ('<radialGradient id="pearl" cx="0.38" cy="0.35" r="0.7"><stop offset="0" stop-color="#ffffff"/>'
                '<stop offset="0.6" stop-color="#ece6f2"/><stop offset="1" stop-color="#b7aec6"/></radialGradient>')
        body = setting + f'<circle cx="{x}" cy="{y}" r="11" fill="url(#pearl)"/>'
    elif kind == "amethyst":
        defs = ('<linearGradient id="amethyst" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#d9b8ff"/>'
                '<stop offset="0.5" stop-color="#8a4fc9"/><stop offset="1" stop-color="#4a2273"/></linearGradient>')
        body = setting + (f'<path d="M{x},{y - 17} L{x + 9},{y - 5} L{x + 9},{y + 6} L{x},{y + 15} L{x - 9},{y + 6} L{x - 9},{y - 5} Z" '
                          f'fill="url(#amethyst)" stroke="#e8d6ff" stroke-width="1"/>'
                          f'<path d="M{x},{y - 17} L{x},{y + 15} M{x - 9},{y - 5} L{x + 9},{y + 6}" stroke="#f1e6ff" stroke-width="0.8" opacity="0.7"/>')
    else:
        defs = ""
        body = (f'<path d="M{x - 26},{y + 6} Q{x - 18},{y - 8} {x - 6},{y + 4} Q{x - 16},{y + 14} {x - 26},{y + 6} Z" fill="#5f7a4e"/>'
                f'<path d="M{x + 26},{y + 6} Q{x + 18},{y - 8} {x + 6},{y + 4} Q{x + 16},{y + 14} {x + 26},{y + 6} Z" fill="#5f7a4e"/>'
                f'<circle cx="{x}" cy="{y}" r="15" fill="#8e2f4a"/>'
                f'<path d="M{x - 9},{y - 3} Q{x},{y - 15} {x + 9},{y - 3} Q{x + 11},{y + 8} {x},{y + 10} Q{x - 11},{y + 8} {x - 9},{y - 3} Z" fill="#b04563"/>'
                f'<path d="M{x - 4},{y} Q{x},{y - 7} {x + 4},{y} Q{x + 3},{y + 4} {x},{y + 4} Q{x - 3},{y + 4} {x - 4},{y} Z" fill="#d76b88"/>')
    return svg(body, defs)


def worktable() -> str:
    defs = ('<linearGradient id="wall" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#2c2236"/>'
            '<stop offset="1" stop-color="#3d2e45"/></linearGradient>'
            '<linearGradient id="wood" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#7a5541"/>'
            '<stop offset="1" stop-color="#4e3428"/></linearGradient>')
    body = (f'<rect width="{W}" height="{H}" fill="url(#wall)"/>'
            '<ellipse cx="320" cy="190" rx="250" ry="130" fill="#4a3a55" opacity="0.55"/>'
            '<path d="M0,300 L640,300 L640,400 L0,400 Z" fill="url(#wood)"/>'
            '<path d="M0,300 L640,300" stroke="#9a6f55" stroke-width="3"/>'
            # The stand the mask rests on.
            '<rect x="314" y="252" width="12" height="62" rx="4" fill="#3a2a22"/>'
            '<ellipse cx="320" cy="316" rx="44" ry="9" fill="#2e211b"/>'
            # Fabrics, folded, at the left; ribbons and pins at the right.
            '<rect x="34" y="306" width="96" height="18" rx="5" fill="#7c4a6e"/>'
            '<rect x="42" y="290" width="86" height="18" rx="5" fill="#8fa08a"/>'
            '<rect x="38" y="274" width="90" height="18" rx="5" fill="#cfc4b4"/>'
            '<circle cx="548" cy="290" r="22" fill="#6c3f5c"/><circle cx="548" cy="290" r="8" fill="#3a2a22"/>'
            '<path d="M560,300 C590,320 600,350 626,352" stroke="#b46a8c" stroke-width="5" fill="none"/>'
            '<ellipse cx="600" cy="318" rx="20" ry="10" fill="#b0606d"/>'
            # The invitation, put down on the table in the first act.
            '<g transform="rotate(-8 470 352)"><rect x="420" y="326" width="104" height="56" rx="3" fill="#efe3c8"/>'
            '<rect x="426" y="332" width="92" height="44" rx="2" fill="none" stroke="#c7a46a" stroke-width="1.5"/>'
            '<path d="M446,346 q8,-8 16,0 q8,-8 16,0" stroke="#7d4c68" stroke-width="2" fill="none"/>'
            '<path d="M440,362 L500,362" stroke="#c9b99a" stroke-width="2" stroke-dasharray="4 3"/></g>')
    return svg(body, defs)


def invitation() -> str:
    defs = ('<linearGradient id="card" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#f4ead2"/>'
            '<stop offset="1" stop-color="#dccdb0"/></linearGradient>')
    mask = ('<path d="M-30,0 C-26,-14 -10,-12 0,-6 C10,-12 26,-14 30,0 C24,12 8,10 0,6 C-8,10 -24,12 -30,0 Z" fill="{c}"/>'
            '<ellipse cx="-12" cy="-1" rx="6" ry="3.5" fill="#efe3c8"/><ellipse cx="12" cy="-1" rx="6" ry="3.5" fill="#efe3c8"/>')
    vines = "".join(f'<path d="M{x},{y} q14,-18 28,0 q14,18 28,0" stroke="#8a9a76" stroke-width="2" fill="none" opacity="0.7"/>'
                    f'<circle cx="{x + 14}" cy="{y - 9}" r="3" fill="#b9849a" opacity="0.7"/>' for x, y in [(186, 96), (402, 96), (186, 316), (402, 316)])
    body = (f'<rect width="{W}" height="{H}" fill="#2c2236"/>'
            '<rect x="150" y="60" width="340" height="280" rx="6" fill="url(#card)"/>'
            '<rect x="164" y="74" width="312" height="252" rx="4" fill="none" stroke="#c7a46a" stroke-width="2"/>'
            + vines +
            f'<g transform="translate(270 150)">{mask.format(c="#7d4c68")}</g>'
            f'<g transform="translate(370 150) rotate(8)">{mask.format(c="#46507a")}</g>'
            # Where the date, the place and the name were: faded to nothing.
            '<path d="M220,210 L420,210 M240,240 L400,240 M260,270 L380,270" stroke="#c9b99a" stroke-width="3" stroke-dasharray="6 5"/>'
            # Faded ribbons at two corners.
            '<path d="M150,90 C120,80 110,120 90,130 M150,90 C130,110 140,140 120,160" stroke="#c89aaa" stroke-width="6" fill="none" opacity="0.7"/>'
            '<path d="M490,310 C520,320 530,280 550,270 M490,310 C510,290 500,260 520,240" stroke="#c89aaa" stroke-width="6" fill="none" opacity="0.7"/>')
    return svg(body, defs)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    files = {"worktable.svg": worktable(), "invitation.svg": invitation()}
    for shape in SHAPES:
        files[f"mask_{shape}_fabric.svg"] = fabric(shape)
        files[f"mask_{shape}_trim.svg"] = trim(shape)
    for kind in ["pearl", "amethyst", "rose"]:
        files[f"ornament_{kind}.svg"] = ornament(kind)
    for name, text in files.items():
        (OUT / name).write_text(text, encoding="utf-8", newline="\n")
    print(f"{len(files)} placeholders in {OUT}")


if __name__ == "__main__":
    main()
