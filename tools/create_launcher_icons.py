"""Author the native SVG launcher family from the project's original emblem.

Keep icon.svg as the archived v1 prototype. No raster generation or fonts used.
The adaptive mark is centered inside Android's 66/108 safe area.
"""
from pathlib import Path
from math import sin, cos, radians

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'assets/ui'
INK = '#201C2C'
PLUM = '#362C44'
GOLD = '#D6BA85'
IVORY = '#E9DFD0'


def ellipse_path(cx, cy, rx, ry, angle=0):
    dx, dy = rx * cos(radians(angle)), rx * sin(radians(angle))
    return f'M {cx-dx:.4f} {cy-dy:.4f} A {rx} {ry} {angle} 1 0 {cx+dx:.4f} {cy+dy:.4f} A {rx} {ry} {angle} 1 0 {cx-dx:.4f} {cy-dy:.4f} Z'


def mark(mono=False):
    moon = '#FFFFFF' if mono else GOLD
    fur = '#FFFFFF' if mono else IVORY
    shapes = f'''<path d="M164 25 A84 84 0 1 0 192 178 A70 70 0 0 1 164 25" fill="{moon}"/>
<path d="M205 57 L208 65 L216 68 L208 71 L205 79 L202 71 L194 68 L202 65 Z" fill="{moon}"/>
<ellipse cx="113" cy="123" rx="13" ry="40" transform="rotate(-12 113 123)" fill="{fur}"/>
<ellipse cx="154" cy="123" rx="13" ry="40" transform="rotate(12 154 123)" fill="{fur}"/>
<ellipse cx="133" cy="180" rx="45" ry="36" fill="{fur}"/>'''
    if not mono:
        return shapes + f'''
<ellipse cx="113" cy="116" rx="6" ry="26" transform="rotate(-12 113 123)" fill="{PLUM}"/>
<ellipse cx="154" cy="116" rx="6" ry="26" transform="rotate(12 154 123)" fill="{PLUM}"/>
<circle cx="120" cy="176" r="4.5" fill="{PLUM}"/><circle cx="148" cy="176" r="4.5" fill="{PLUM}"/>
<path d="M129 187 L137 187 L133 192 Z" fill="#AC829E"/>'''
    # Inverse clip cuts facial details through every overlapping white shape.
    # Rotate inner-ear centers with their outer ears, matching the color mark.
    holes = ''
    for cx, angle in [(113,-12),(154,12)]:
        inner_x = cx + 7 * sin(radians(angle))
        inner_y = 123 - 7 * cos(radians(angle))
        holes += ellipse_path(inner_x,inner_y,6,26,angle)
    holes += ellipse_path(120,176,4.5,4.5) + ellipse_path(148,176,4.5,4.5)
    holes += ' M129 187 L137 187 L133 192 Z'
    return f'''<defs><clipPath id="details"><path d="M0 0 H256 V256 H0 Z {holes}" fill-rule="evenodd" clip-rule="evenodd"/></clipPath></defs>
<g clip-path="url(#details)">{shapes}</g>'''


def write(name, width, viewbox, body):
    (OUT / name).write_bytes(f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{width}" viewBox="0 0 {viewbox} {viewbox}">\n{body}\n</svg>\n'.encode('utf-8'))


if __name__ == '__main__':
    write('icon-main-v2.svg',512,256,f'''<rect width="256" height="256" rx="52" fill="{INK}"/>
<rect x="7" y="7" width="242" height="242" rx="47" fill="none" stroke="#493B58" stroke-width="2"/>
<g transform="translate(-23.2 -0.52) scale(1.08)">{mark()}</g>''')
    write('icon-foreground-v2.svg',432,432,f'<g transform="translate(36.8 63.68) scale(1.28)">{mark()}</g>')
    write('icon-background-v2.svg',432,432,f'''<rect width="432" height="432" fill="{INK}"/>
<path d="M66 366 V190 C66 135 126 78 216 35 C306 78 366 135 366 190 V366" fill="none" stroke="{PLUM}" stroke-width="4"/>''')
    write('icon-monochrome-v2.svg',432,432,f'<g transform="translate(36.8 63.68) scale(1.28)">{mark(True)}</g>')
    print('Wrote four original versioned SVG launcher candidates; final approval pending.')
