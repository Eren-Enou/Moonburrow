"""Package the approved V2 registration without changing prior artwork."""
from pathlib import Path
import sys, json, shutil, hashlib
ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / '.tools/button-python'))
from PIL import Image
import numpy as np

def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()

def dump(p, value):
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(json.dumps(value, indent=2) + '\n', encoding='utf-8', newline='\n')

def main():
    review = ROOT / 'docs/art-review/wisp-moonwater-v2-review'
    registration = json.loads((review/'registration.json').read_text())
    old = ROOT / 'assets/art-prepared/wisp-three-position-v1'
    out = ROOT / 'assets/art-prepared/wisp-moonwater-v2'
    evidence = ROOT / 'docs/art-review/wisp-moonwater-v2'
    out.mkdir(parents=True, exist_ok=True)
    evidence.mkdir(parents=True, exist_ok=True)
    source = ROOT / '.tools/central-art-repository' / registration['source_path']
    assert sha(source) == registration['source_sha256']
    baseline = json.loads((ROOT/'docs/art-review/wisp-three-position-v1/assets.json').read_text())
    assets = []
    for previous in baseline['records']:
        r = dict(previous)
        name = r['id']
        target = out/(name+'.png')
        shutil.copyfile(source if name == 'moonwater' else old/(name+'.png'), target)
        r.update(file=target.relative_to(ROOT).as_posix(),sha256=sha(target),frame=list(Image.open(target).size))
        if name == 'moonwater':
            r.update(source={'source_path':registration['source_path'],'source_revision':registration['source_revision'],'sha256':sha(source)},centre_at=[0,0],registration={'canonical':True,'original_painting_preserved':True,'native_portrait':True})
        elif name in ['lantern','reflection','glow']:
            r['centre_at'] = next(x['at'] for x in registration['records'][1]['layers'] if Path(x['resource']).stem == name)
            r['registration'] = {'inherited_pigment_unchanged':True,'positions':'composites.json','texture_scale':1}
        assets.append(r)
    by_id = {r['id']:r for r in assets}
    records, options = [], []
    checks = 0
    base = Image.open(source).convert('RGBA')
    for original in registration['records']:
        layers = [{'art':'res://'+by_id['moonwater']['file'],'at':[0,0],'order':0}]
        layers += [{'art':'res://'+by_id[Path(l['resource']).stem]['file'],'at':l['at'],'order':l['order']} for l in original['layers']]
        im = base.copy()
        support = np.zeros((1320,1188),dtype=bool)
        for l in layers[1:]:
            texture = Image.open(ROOT/l['art'].removeprefix('res://')).convert('RGBA')
            x,y = l['at']
            assert x>=0 and y>=0 and x+texture.width<=1188 and y+texture.height<=1320
            im.alpha_composite(texture,(x,y))
            support[y:y+texture.height,x:x+texture.width] |= np.array(texture)[:,:,3]>0
            checks += 1
        expected = review/original['file']
        assert sha(expected) == original['sha256']
        assert np.array_equal(np.array(im),np.array(Image.open(expected).convert('RGBA')))
        assert np.array_equal(np.array(im)[~support],np.array(base)[~support])
        shutil.copyfile(expected,evidence/expected.name)
        for m in original['mobile']:
            assert sha(review/m['file']) == m['sha256']
            shutil.copyfile(review/m['file'],evidence/m['file'])
        checks += 5
        records.append({'id':original['position'],'file':original['file'],'sha256':original['sha256'],'foot':original['contact'],'layers':layers,'mobile':original['mobile']})
        options.append({'id':original['position'],'name':original['position'].title(),'word':original['position'],'layers':layers[1:]})
    shutil.copyfile(review/'three-positions.jpg',evidence/'three-positions.jpg')
    dump(evidence/'assets.json',{'canvas':[1188,1320],'records':assets})
    dump(evidence/'composites.json',{'records':records,'positions':3})
    dump(evidence/'scene-fixture.json',{'id':'wisp_art_positions','name':'Wisp V2 art fixture','canvas':[1188,1320],'base':[{'art':'res://'+by_id['moonwater']['file'],'at':[0,0],'order':0}],'categories':[{'id':'placement','name':'Placement','options':options}],'status':'nonshipping fixture; not a narrative/save-ID contract'})
    snapshots=json.loads((ROOT/'docs/art-review/wisp-three-position-v1/snapshots.json').read_text())
    dump(evidence/'snapshots.json',snapshots)
    dump(evidence/'approval.json',{'date':'2026-12-17','developer_text':'I approve all three lantern positions on Moonwater V2 for development integration. Update Claude’s handoff and push the revised artwork package to moonburrow-art, preserving the previous version.','approved_for_development_integration':True,'final_release_approval':False,'review_registration_sha256':sha(review/'registration.json'),'reviewed_composites':[{k:r[k] for k in ['position','file','sha256']} for r in registration['records']]})
    dump(evidence/'static-check.json',{'passed':True,'checks':checks,'positions':3,'full_composites_exact_to_review':True,'source_bytes_exact':sha(out/'moonwater.png')==sha(source),'background_outside_overlay_exact':True,'previous_package_and_review_untouched':True,'scope':'Static Pillow/pixel/hash validation only; Godot results separate'})
    (evidence/'.gdignore').touch()
    print('V2 package:',checks,'static checks; all three composites exactly match the approved review.')

if __name__ == '__main__':
    main()
