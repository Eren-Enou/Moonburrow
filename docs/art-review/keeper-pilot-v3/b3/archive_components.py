"""Preserve intentionally shared template/component source paintings, not decomposed concepts."""
from pathlib import Path
import hashlib,json,shutil,sys
ROOT=Path(__file__).resolve().parents[4]
sys.path.insert(0,str(ROOT/'.tools/art-work/v3/python'))
from PIL import Image
FILES={
 'template_oval':'exec-4a0552f2-7b52-4182-84e1-7b0bad5527e5.png',
 'template_round':'exec-83076a40-300e-4a18-b20a-182537504ed6.png',
 'template_strong':'exec-82ab0320-e362-423c-9cfd-215a5f9dc878.png',
 'eyes':'exec-b7a8e9fa-bba4-44db-832d-cd18415c1af1.png',
 'features':'exec-7626eb14-75bb-46aa-939e-badc00fc41e3.png',
 'hair_short':'exec-32900701-6201-4349-aa5c-bb8fb4b5437b.png',
 'outfit_velvet':'exec-9e892770-0381-449b-aae0-b734a6d02fc0.png',
 'extras':'exec-acbebdf9-f55c-46c9-82f1-2497c7bb2c11.png',
 'outfit_patchwork':'exec-cf2f7ed0-4fd7-4519-a745-cd8603cb2b3d.png'}
def main():
 out=ROOT/'assets/keepers/pilot-v3/b3/templates';out.mkdir(parents=True,exist_ok=True);records=[]
 for name,file in FILES.items():
  path=out/(name+'_source.png');shutil.copy2(Path(sys.argv[1])/file,path)
  with Image.open(path)as im:
   im.load();records.append(dict(file=path.relative_to(ROOT).as_posix(),native_size=list(im.size),mode=im.mode,sha256=hashlib.sha256(path.read_bytes()).hexdigest(),prompt_id='b3_'+name))
 (out/'provenance.json').write_text(json.dumps(dict(tool='built-in image_gen',approval='shared-source experiment only; no artistic/release acceptance',files=records),indent=2)+'\n')
 p=ROOT/'docs/keeper_v3_art_prompts.json';data=json.loads(p.read_text());pending=ROOT/'.tools/art-work/v3/b3_component_prompts.json'
 if pending.exists():data['prompts'].update(json.loads(pending.read_text()))
 p.write_text(json.dumps(data,indent=2)+'\n');print('Archived nine deliberately shared template/component sources')
if __name__=='__main__':main()
