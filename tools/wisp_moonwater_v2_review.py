"""Review-only registration on approved Moonwater V2; no handoff mutation."""
from pathlib import Path
import sys, json, hashlib, subprocess
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / '.tools/button-python'))
from PIL import Image, ImageDraw
import numpy as np

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def main():
    source = ROOT / '.tools/central-art-repository/approved/environments/Moonburrow_Moonwater_V2.png'
    assert sha(source) == '98f0b6aff5bad2691c174d064e9c2ac5a03409280fe6a9936524f8e08d2b6c7c'
    out = ROOT / 'docs/art-review/wisp-moonwater-v2-review'
    out.mkdir(parents=True, exist_ok=True)
    old = ROOT / 'assets/art-prepared/wisp-three-position-v1'
    handoff = ROOT / 'docs/art-review/wisp-three-position-v1/CLAUDE_HANDOFF.md'
    handoff_hash = sha(handoff)
    original = Image.open(source).convert('RGBA')
    assert original.size == (1188, 1320)
    records = []
    sheet = Image.new('RGB', (1089, 428), '#211b29')
    draw = ImageDraw.Draw(sheet)
    for i, (name, contact) in enumerate([('left', (285, 730)), ('centre', (570, 730)), ('right', (855, 730))]):
        im = original.copy()
        support = np.zeros((1320, 1188), dtype=bool)
        layers = []
        for resource, prior_at, order in [('reflection', (573,455),10), ('glow',(573,437),20), ('lantern',(601,309),30)]:
            path = old / (resource + '.png')
            texture = Image.open(path).convert('RGBA')
            at = (prior_at[0] + contact[0]-640, prior_at[1] + contact[1]-460)
            im.alpha_composite(texture, at)
            x,y = at
            support[y:y+texture.height,x:x+texture.width] |= np.array(texture)[:,:,3] > 0
            layers.append({'resource':str(path.relative_to(ROOT)).replace('\\','/'),'sha256':sha(path),'at':list(at),'order':order,'scale':1})
        assert np.array_equal(np.array(im)[~support], np.array(original)[~support])
        assert np.array_equal(np.array(im)[:500], np.array(original)[:500])
        p = out / ('WISP-V2-' + name + '.png')
        im.save(p, optimize=True)
        mobile = []
        for width in (533,363):
            q = out / ('WISP-V2-' + name + '-' + str(width) + '.png')
            im.resize((width, round(1320*width/1188)), Image.Resampling.LANCZOS).save(q, optimize=True)
            mobile.append({'file':q.name,'sha256':sha(q),'width':width})
        thumb = im.convert('RGB').resize((363,403), Image.Resampling.LANCZOS)
        sheet.paste(thumb,(i*363,0))
        draw.text((i*363+8,409), name + ' / contact ' + str(contact), fill='#eeeeee')
        records.append({'position':name,'contact':list(contact),'file':p.name,'sha256':sha(p),'layers':layers,'mobile':mobile,'background_outside_overlays_exact':True})
    sheet.save(out/'three-positions.jpg',quality=95)
    assert sha(handoff) == handoff_hash
    evidence = {'status':'review only; do not update Claude handoff before developer review','canvas':[1188,1320],'source_path':'approved/environments/Moonburrow_Moonwater_V2.png','source_sha256':sha(source),'source_revision':subprocess.check_output(['git','-C',str(ROOT/'.tools/central-art-repository'),'rev-parse','origin/main'],text=True).strip(),'registration':'top-left texture coordinates; contact = visible lantern base; original scale retained','records':records,'old_handoff_unchanged_sha256':handoff_hash,'preservation':'V2 source untouched, old package untouched; no generation, cropping, stretching or repainting','verification':'Pillow static RGBA composition and outside-overlay pixel equality; no new Godot/Android checks'}
    (out/'registration.json').write_text(json.dumps(evidence,indent=2)+'\n',encoding='utf-8')
    (out/'.gdignore').touch()
    print('Verified V2 source; all 3 positions; 6 mobile previews; untouched backdrop outside overlays; old handoff unchanged.')

if __name__ == '__main__':
    main()
