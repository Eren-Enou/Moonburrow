"""Phase A contact sheet composition only. Never alters the selected paintings.

Run under agent_session.py run. Requires Pillow 13.0.0 (a local install may live
in .tools/art-work/v3/python). Supply four --sources only for first ingestion.
This is NOT the modular pack renderer or a component validation result.
"""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import sys

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / '.tools/art-work/v3/python'))
from PIL import Image, ImageDraw, ImageFont, ImageOps

OUT = Path(__file__).resolve().parent
IDS = ['01-mature-alt', '02-colourful-fae', '03-wolfcut-androg', '04-natural-coils']
LABELS = ['01 / Mature alternative', '02 / Colourful expressive fae',
          '03 / Androgynous / masculine', '04 / Natural contemporary']
BG = '#201c2c'
TEXT = '#e9dfd0'

def font(size):
    for candidate in ['C:/Windows/Fonts/segoeui.ttf', '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf']:
        if Path(candidate).is_file():
            return ImageFont.truetype(candidate, size)
    return ImageFont.load_default(size=size)

def fitted(im, size):
    # Contain without stretching/cropping. Paintings remain at native dimensions.
    return ImageOps.contain(im.convert('RGBA'), size, Image.Resampling.LANCZOS)

def put(canvas, im, xy, size):
    im = fitted(im, size)
    canvas.paste(im, (xy[0] + (size[0]-im.width)//2, xy[1] + (size[1]-im.height)//2), im)

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--sources', nargs=4, type=Path)
    args = parser.parse_args()
    if args.sources:
        raw = ROOT / '.tools/art-work/v3/raw'
        raw.mkdir(parents=True, exist_ok=True)
        for name, source in zip(IDS, args.sources):
            with Image.open(source) as im:
                im.verify()
            shutil.copy2(source, raw / (name+'.png'))
            shutil.copy2(source, OUT / (name+'.png'))
    images = [Image.open(OUT / (name+'.png')).convert('RGBA') for name in IDS]
    sheet = Image.new('RGB', (1800, 1560), BG)
    draw = ImageDraw.Draw(sheet)
    def text(x, y, value, size=22, color=TEXT):
        draw.text((x,y), value, font=font(size), fill=color)
    text(36, 22, 'MOONBURROW / Keeper Pilot v3 / Phase A painted style frames', 32)
    text(36, 70, 'Experimental AI-generated complete portraits. Awaiting art approval. No live catalogue change.', 22)
    for i, (im, label) in enumerate(zip(images, LABELS)):
        x = 36 + i*438
        text(x, 116, label, 21)
        put(sheet, im, (x,152), (414,518))
        text(x, 692, 'Sketchbook 128 x 160', 17)
        put(sheet, im, (x,728), (128,160))
        text(x+220, 692, 'Frame 84 x 106', 17)
        put(sheet, im, (x+220,728), (84,106))
    text(36, 920, 'Painted quality bar and room context / desktop compositing mockup only', 26)
    room_path = ROOT / 'assets/environments/burrow-painted-v2.png'
    familiar_path = ROOT / 'assets/familiars/button-painted-v1.png'
    room = Image.open(room_path).convert('RGBA')
    familiar = Image.open(familiar_path).convert('RGBA')
    # Two room windows with whole flattened paintings as framed pictures.
    for i in range(2):
        x = 36 + i*430
        context = ImageOps.fit(room, (400,500), method=Image.Resampling.LANCZOS)
        cd = ImageDraw.Draw(context)
        for j in range(2):
            fx, fy = 82+j*144, 142
            cd.rectangle((fx-4,fy-4,fx+87,fy+109), fill='#d6ba85')
            put(context, images[i*2+j], (fx,fy), (84,106))
        put(context, familiar, (22,326), (145,145))
        sheet.paste(context.convert('RGB'), (x,970))
    text(914, 974, 'Painted familiar / Button', 18)
    put(sheet, familiar, (914,1014), (230,230))
    text(1190, 974, 'Baseline v1 art (live functional fallback)', 20)
    v1 = ROOT / 'docs/art-review/keeper-portrait-pilot-v1.png'
    put(sheet, Image.open(v1), (1190,1014), (560,360))
    text(914, 1390, 'Room mockups use opaque paintings, not transparent sprites.', 20)
    text(914, 1420, 'No anchors, component swaps, ramps or device fit are proven.', 20)
    text(36, 1512, 'Native paintings preserved. Contain scaling only; no crop, stretch, retouch or generated expression variants.', 21)
    sheet.save(OUT / 'style-frames.png')
    records = []
    for name, im in zip(IDS, images):
        p = OUT / (name+'.png')
        records.append({'file':p.name, 'sha256':sha(p), 'native_size':list(im.size),
                        'opaque': im.getextrema()[3] == (255,255),
                        'aspect_error_from_4_5':round(abs(im.width/im.height-0.8),7)})
    record = {'phase':'A / complete style frames; NOT modular pack validation',
              'date':'2026-12-08', 'baseline':'1beb8deb960264318cb94deea12afbbfe0a5b897',
              'tool':'built-in image_gen', 'approval':'pending developer artistic review',
              'composition':'Pillow 13.0.0, Lanczos contain; no portrait pixel changes',
              'paintings':records, 'sheet':{'file':'style-frames.png','sha256':sha(OUT/'style-frames.png')},
              'comparison_inputs':{str(p.relative_to(ROOT)).replace('\\','/'):sha(p)
                                   for p in [room_path, familiar_path, v1]},
              'not_validated':['modular alignment','recolor masks','replacement coverage',
                               'expressions on the same character','Android runtime','human artistic acceptance']}
    (OUT/'style-review.json').write_text(json.dumps(record,indent=2)+'\n',encoding='utf-8')
    print(json.dumps({'paintings':records,'sheet':'style-frames.png'},indent=2))

if __name__ == '__main__':
    main()
