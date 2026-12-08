"""Original AI-assisted SVG cat poses; no external/personal source material."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'assets/residents'


def generate():
    OUT.mkdir(parents=True, exist_ok=True)
    for pose in ['idle', 'inspect', 'settle']:
        low = pose == 'settle'
        body = '<ellipse cx="255" cy="362" rx="128" ry="65"/>' if low else '<path d="M161 397 Q137 257 218 269 Q316 263 337 397 Z"/>'
        head_y = 281 if low else 215
        eyes = f'<path d="M200 {head_y+18} q13 10 26 0 M263 {head_y+18} q13 10 26 0"/>' if low else f'<g fill="#a6b69c"><ellipse cx="213" cy="{head_y+17}" rx="11" ry="16"/><ellipse cx="276" cy="{head_y+17}" rx="11" ry="16"/></g>'
        lean = ' transform="rotate(-4 256 360)"' if pose == 'inspect' else ''
        svg = '<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512"><g' + lean + ' stroke="#342939" stroke-width="7" stroke-linejoin="round" stroke-linecap="round">'
        svg += '<path d="M322 395 Q431 427 403 311 Q389 274 372 295" fill="none" stroke="#807382" stroke-width="32"/>'
        svg += '<g fill="#807382">' + body + f'<path d="M166 {head_y+38} L163 {head_y-66} L214 {head_y-29} Q248 {head_y-42} 280 {head_y-27} L325 {head_y-65} L324 {head_y+42} Q248 {head_y+101} 166 {head_y+38} Z"/></g>'
        svg += f'<path d="M182 {head_y-37} l24 20 -23 10 M306 {head_y-35} l-19 18 19 10" fill="#b993a2" stroke="none"/>'
        svg += eyes + f'<path d="M238 {head_y+43} l9 6 9 -6 M247 {head_y+50} q-12 15 -20 5 M247 {head_y+50} q12 15 20 5" fill="none" stroke-width="4"/>'
        svg += f'<path d="M151 {head_y+42} l46 3 M155 {head_y+58} l42 -3 M340 {head_y+42} l-46 3 M336 {head_y+58} l-42 -3" fill="none" stroke="#cdbfca" stroke-width="3"/></g></svg>\n'
        (OUT / (pose + '.svg')).write_text(svg, encoding='utf-8')
    data = dict(id='curious_cat', provenance='resident-vector-pilot-v1', frame=[512, 512], feet=[256, 427],
                poses={p: f'res://assets/residents/{p}.svg' for p in ['idle', 'inspect', 'settle']},
                home=[330, 470], fallback=[300, 490], room_size=[105, 105],
                prop_targets={'rug': [270, 475], 'cushion': [405, 520], 'floor': [95, 520]},
                interval_seconds=5.0, move_seconds=2.0)
    (ROOT / 'content/resident.json').write_text(json.dumps(data, indent=2) + '\n', encoding='utf-8')


if __name__ == '__main__':
    generate()
