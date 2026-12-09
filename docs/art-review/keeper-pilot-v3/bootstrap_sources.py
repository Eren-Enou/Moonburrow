"""Archive selected built-in generations and exact prompts; run under art lease."""
from pathlib import Path
import hashlib
import json
import shutil
import sys

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0,str(ROOT/'.tools/art-work/v3/python'))
from PIL import Image

SOURCES = {
 'base':'exec-282c1f31-39a2-4970-8632-c7b61d5c304b.png',
 'strong':'exec-68893dc3-b425-48f1-8706-1649b59c29ed.png',
 'waves':'exec-a1c944ea-ad41-429c-97f9-64e1806341c8.png',
 'puff':'exec-8a59ad7b-f7ee-4d3d-a70c-3f953b87da0c.png',
 'faces':'exec-96bd5893-eeef-46ee-9c6e-ef058be485e4.png',
 'coat':'exec-bda8cc52-afd0-4dbb-93eb-53199a935116.png',
 'knit':'exec-2b953ba4-2ba1-48e3-91cc-e7b16c26eee6.png',
 'accessories':'exec-f4e2571a-6c8f-4ce8-a678-e88de2d8203f.png',
 'paper':'exec-a223b131-9d63-4673-ac6d-025573274dfe.png',
}

def main():
    source_dir=Path(sys.argv[1])
    out=ROOT/'assets/keepers/pilot-v3/templates'
    out.mkdir(parents=True,exist_ok=True)
    records=[]
    for name,file in SOURCES.items():
        dest=out/('source_'+name+'.png')
        shutil.copy2(source_dir/file,dest)
        with Image.open(dest) as im:
            im.load()
            records.append({'name':name,'file':str(dest.relative_to(ROOT)).replace('\\','/'),
              'sha256':hashlib.sha256(dest.read_bytes()).hexdigest(),'native_size':list(im.size),
              'mode':im.mode,'prompt_id':'phase_b_'+name,'generator_file':file,
              'references': ['source_base.png'] if name in ['strong','waves','puff','coat','knit'] else
                (['Phase A 01-mature-alt.png','Phase A 03-wolfcut-androg.png'] if name=='base' else
                 (['Phase A 01-mature-alt.png'] if name=='paper' else []))})
    (out/'source_provenance.json').write_text(json.dumps({'tool':'built-in image_gen',
      'sources':records,'note':'Original generated cutouts, not personal art. No seed exposed. Candidate only.'},indent=2)+'\n',encoding='utf-8')
    prompts=ROOT/'docs/keeper_v3_art_prompts.json'
    data=json.loads(prompts.read_text(encoding='utf-8'))
    pending=ROOT/'.tools/art-work/v3/phase_b_prompts.json'
    if pending.exists():data['prompts'].update(json.loads(pending.read_text(encoding='utf-8')))
    data['approval']='Phase A painted direction approved for Phase B exploration; component art candidate, no live switch or final release approval.'
    prompts.write_text(json.dumps(data,indent=2)+'\n',encoding='utf-8')
    print('Archived',len(records),'source outputs and exact prompts')

if __name__=='__main__':main()
