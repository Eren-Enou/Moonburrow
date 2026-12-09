"""Archive six registered bald identity/expression/underpaint studies and prompts.
No hair, clothes or accessories are baked into these facial masters.
Run under the art lease. Original tool files remain intact.
"""
from pathlib import Path
import hashlib
import json
import shutil
import sys

ROOT=Path(__file__).resolve().parents[4]
sys.path.insert(0,str(ROOT/'.tools/art-work/v3/python'))
from PIL import Image

SOURCES={
 'identity01':'exec-7ac060f8-0356-4d36-86db-9dd316e45880.png',
 'identity02':'exec-7ad005ae-ca09-4926-8079-fd00ae6a210d.png',
 'identity01_smile':'exec-47afe305-d594-4c7a-ac39-5e3d26f30ceb.png',
 'identity02_smile':'exec-c69cea2f-f1d1-4b74-ba7f-2748c321e9fc.png',
 'identity01_blank':'exec-5ec6a8b2-6e33-49df-932c-08618497dd99.png',
 'identity02_blank':'exec-0206ebd1-e5d8-4c71-ac81-c293abcc96db.png',
}

def main():
    folder=Path(sys.argv[1]);out=ROOT/'assets/keepers/pilot-v3/b2/templates'
    out.mkdir(parents=True,exist_ok=True)
    records=[]
    for id,name in SOURCES.items():
        dst=out/(id+'_source.png');shutil.copy2(folder/name,dst)
        with Image.open(dst) as im:
            im.load()
            records.append({'file':dst.relative_to(ROOT).as_posix(),'sha256':hashlib.sha256(dst.read_bytes()).hexdigest(),
              'native_size':list(im.size),'mode':im.mode,'prompt_id':'b2_'+id,'generator_file':name,
              'reference':('identity01_source.png + Phase A 03' if id=='identity02' else
                  'Phase B registered master + Phase A 01' if id=='identity01' else id.split('_')[0]+'_source.png')})
    (out/'provenance.json').write_text(json.dumps({'tool':'built-in image_gen','date':'2026-12-08',
       'approval':'B2 experiment only; not artistically accepted','seed':'not exposed',
       'source_material':'original project-generated art only, no personal or third-party references',
       'sources':records},indent=2)+'\n',encoding='utf-8')
    p=ROOT/'docs/keeper_v3_art_prompts.json';d=json.loads(p.read_text(encoding='utf-8'))
    pending=ROOT/'.tools/art-work/v3/b2_prompts.json'
    if pending.exists():d['prompts'].update(json.loads(pending.read_text(encoding='utf-8')))
    d['approval']='Phase A is visual benchmark; Phase B technical demonstration accepted, not art standard. B2 alternatives experimental, awaiting review.'
    p.write_text(json.dumps(d,indent=2)+'\n',encoding='utf-8')
    print('Archived',len(records),'registered facial sources and exact prompts')

if __name__=='__main__':main()
