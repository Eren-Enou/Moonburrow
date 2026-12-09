"""Supplement the shared pack sheets with a measured Phase B review, no art edits.
Run keeper_pack_review.py first. Requires Pillow13/numpy2.5; run under lease.
"""
from pathlib import Path
import hashlib
import json
import subprocess
import sys

ROOT=Path(__file__).resolve().parents[3]
OUT=Path(__file__).resolve().parent
sys.path.insert(0,str(ROOT/'.tools/art-work/v3/python'))
from PIL import Image, ImageDraw, ImageFont, ImageOps
import numpy as np

def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()

def main():
    common=Path(subprocess.check_output(['git','rev-parse','--path-format=absolute','--git-common-dir'],cwd=ROOT,text=True).strip())
    godot=common.parent/'.tools/godot/Godot_v4.5.2-stable_win64_console.exe'
    commands=[]
    def run(args):
        result=subprocess.run([str(godot),'--headless','--audio-driver','Dummy','--path',str(ROOT),*args],
                              cwd=ROOT,capture_output=True,text=True)
        if result.returncode or 'SCRIPT ERROR' in result.stdout+result.stderr:
            raise RuntimeError(result.stdout+result.stderr)
        commands.append({'arguments':args,'exit_code':result.returncode,
                         'summary':[line for line in result.stdout.splitlines() if 'PHASE B' in line or 'RASTER:' in line]})
    run(['--script','docs/art-review/keeper-pilot-v3/validate_phase_b.gd'])
    run(['--script','tools/keeper_review_raster.gd','--',str(OUT/'combinations.png'),'0.5','4',
         'catalog=res://content/keeper_portraits_v3_pilot.json','section=combination_looks'])
    catalog=json.loads((ROOT/'content/keeper_portraits_v3_pilot.json').read_text())
    manifest=json.loads((ROOT/'content/keeper_portraits_v3_manifest.json').read_text())
    audited=[]
    for entry in manifest['files']:
        path=ROOT/entry['file'].removeprefix('res://')
        with Image.open(path) as im:
            assert im.size==(1024,1280) and im.mode=='RGBA', path
            assert sha(path)==entry['sha256'],path
            a=np.array(im);opaque=a[:,:,3]>128
            assert (a[:,:,3]>0).any(),path
            if entry['channel']:
                assert np.max(np.ptp(a[:,:,:3][a[:,:,3]>0].astype(int),axis=1))==0,path
            logical=path.parent/'logical'/path.name
            with Image.open(logical) as small:assert small.size==(512,640)
            audited.append({'file':entry['file'],'source_sha256':sha(path),'logical_sha256':sha(logical),
                            'alpha_bounds':list(im.getchannel('A').getbbox()),'review':'candidate'})
    masks=[]
    for name in ['keeper_bust_v1','keeper_bust_strong']:
        im=Image.open(ROOT/f'assets/keepers/pilot-v3/templates/{name}_master.png').convert('RGBA')
        a=np.array(im)[:,:,3]>128
        rows,cols=np.where(a[:515,:])
        eye=np.where(a[534])[0]
        masks.append({'base':name,'upper_cranium_bounds':[int(cols.min()),int(rows.min()),int(cols.max()),514],
                      'eye_line_silhouette_x':[int(eye.min()),int(eye.max())]})
    sheet=Image.new('RGB',(1800,1900),'#201c2c');draw=ImageDraw.Draw(sheet)
    def font(n):
        for p in ['C:/Windows/Fonts/segoeui.ttf','/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf']:
            if Path(p).is_file():return ImageFont.truetype(p,n)
        return ImageFont.load_default(size=n)
    def text(x,y,s,n=22):draw.text((x,y),s,font=font(n),fill='#e9dfd0')
    def put(im,xy,box):
        im=ImageOps.contain(im.convert('RGBA'),box,Image.Resampling.LANCZOS)
        sheet.paste(im,(xy[0]+(box[0]-im.width)//2,xy[1]+(box[1]-im.height)//2),im)
    text(32,22,'MOONBURROW / Keeper v3 Phase B / real interchangeable painted pilot',30)
    text(32,70,'Candidate components. Shared headless compositor. No live switch, device proof or final artistic approval.',21)
    text(32,120,'Approved Phase A direction',23)
    put(Image.open(OUT/'01-mature-alt.png'),(32,162),(270,338))
    text(350,120,'Aligned adult masters / grayscale ramp inputs',23)
    for i,name in enumerate(['keeper_bust_v1','keeper_bust_strong']):
        put(Image.open(ROOT/f'assets/keepers/pilot-v3/templates/{name}_master.png'),(350+i*300,162),(270,338))
        text(350+i*300,510,'Soft adult' if i==0 else 'Strong jaw / neck',19)
    text(980,120,'What is actually modular',23)
    for y,line in enumerate(['2 related adult bases / shared eye registration','2 hair units / rear and front contributions',
       '2 garments / 2 eyes, brows, noses, mouths','Glasses, hoops, pendant / 2 backgrounds',
       '24 grayscale ramp layers + 19 untinted layers','No stretched faces or flattened portrait substitutes']):
        text(980,170+y*48,line,21)
    looks=Image.open(OUT/'looks.png')
    text(32,575,'Assembled from the actual catalogue / same assets across bases and looks',26)
    crops=[]
    for i in range(4):
        x=12+i*524
        im=looks.crop((x,12,x+512,652));crops.append(im)
        put(im,(32+i*438,625),(410,512))
        text(32+i*438,1150,catalog['review_looks'][i]['name'],21)
        text(32+i*438,1198,'128 x 160',18)
        put(im,(32+i*438,1230),(128,160))
        text(222+i*438,1198,'84 x 106',18)
        put(im,(222+i*438,1230),(84,106))
    text(32,1435,'Expression change on one face',23)
    put(Image.open(OUT/'expressions.png'),(32,1480),(620,290))
    text(710,1435,'Room frame preview / shared compositor, not an app screenshot',23)
    room=Image.open(OUT/'room.png')
    put(room.crop((12,12,552,612)),(710,1480),(300,334))
    text(1060,1490,'Technical structure and artistic quality are separate.',22)
    text(1060,1540,'Next recommendation: refine this template family.',22)
    text(1060,1590,'Softer feature integration; clearer nose/eye planes;',21)
    text(1060,1624,'less shared facial language; collar and hair joins.',21)
    text(32,1850,'Reference: Phase A image generation. Pilot: generated component pixels + deterministic masks + existing ramp shader.',20)
    sheet.save(OUT/'phase-b-review.png')
    record={'date':'2026-12-08','catalog_sha256':sha(ROOT/'content/keeper_portraits_v3_pilot.json'),
       'manifest_sha256':sha(ROOT/'content/keeper_portraits_v3_manifest.json'),
       'commands':commands,'layers_audited':len(audited),'layers':audited,'cranium_measurements':masks,
       'sheets':{p.name:sha(p) for p in [OUT/'phase-b-review.png',OUT/'combinations.png']},
       'limits':['silhouette measurements do not prove artistic fit','candidate bases are not developer-approved templates',
                 'software composite only; no Android performance/visual verification','nonzero replacement gap blocks live switch']}
    (OUT/'phase-b-evidence.json').write_text(json.dumps(record,indent=2)+'\n',encoding='utf-8')
    print('PHASE B ART AUDIT:',len(audited),'source/logical PNG pairs, exact grayscale ramps, hashes; 16 recipe checks')

if __name__=='__main__':main()
