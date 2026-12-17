"""Check historical preservation/rebuild and write a selective runtime manifest."""
from prepare import *
import subprocess

def main():
    review = ROOT/'docs/art-review/wisp-moonwater-v2'
    out = ROOT/'assets/art-prepared/wisp-moonwater-v2'
    images = [p for base in (review,out) for p in base.rglob('*') if p.suffix.lower() in ('.png','.jpg')]
    before = {p:sha(p) for p in images}
    subprocess.run([sys.executable,str(Path(__file__).with_name('prepare.py'))],check=True)
    assert all(sha(p)==digest for p,digest in before.items())
    historical = 0
    tree = subprocess.check_output(['git','ls-tree','-r','-z','f98036c'],cwd=ROOT)
    for record in tree.split(b'\0'):
        if not record: continue
        info, relative = record.split(b'\t',1)
        if Path(relative.decode()).suffix.lower() not in ('.png','.jpg','.webp'): continue
        path = ROOT/relative.decode()
        assert path.is_file(), str(path)
        data = path.read_bytes()
        digest = hashlib.sha1(('blob '+str(len(data))+'\0').encode()+data).hexdigest()
        assert digest == info.decode().split()[2], str(path)
        historical += 1
    dump(review/'reproducibility.json',{'passed':True,'images_rebuilt_byte_identically':len(before),'historical_images_unchanged':historical,'historical_baseline':'f98036c','new_generation':False})
    assets = json.loads((review/'assets.json').read_text())['records']
    engine = json.loads((review/'godot-check.json').read_text())
    assert engine['passed'] and len(engine['textures'])==5
    for r in assets:
        p=ROOT/r['file']
        assert sha(p)==r['sha256']
        r['import_sha256']=sha(Path(str(p)+'.import'))
        checked=next(t for t in engine['textures'] if t['id']==r['id'])
        assert checked['sha256']==r['sha256'] and checked['import_sha256']==r['import_sha256'] and checked['RGBA_exact']
    dump(review/'integration-manifest.json',{'format':1,'canvas':[1188,1320],'approval':json.loads((review/'approval.json').read_text()),'files':assets,'registration':'composites.json','only_runtime_resources':5,'exclusions':['review images','technical fixture IDs','recipes','approval/evidence files','original V1 backdrop'],'final_release_approved':False})
    total=sum(Image.open(ROOT/r['file']).width*Image.open(ROOT/r['file']).height*4 for r in assets)
    dump(review/'package-check.json',{'passed':True,'runtime_pngs':5,'positions':3,'base_RGBA_bytes':total,'base_RGBA_MiB':total/1048576,'memory_scope':'Calculated base pixel storage only, not measured runtime/GPU residency','source_V2_bytes_exact':True,'historical_images_unchanged':historical,'rebuild_images_exact':len(before),'Godot_exact_RGBA_imports':5,'actual_app_Android_motion_tests':False})
    print('Validated manifest,',historical,'historical images unchanged;',len(before),'images rebuilt exactly.')

if __name__=='__main__':
    main()
