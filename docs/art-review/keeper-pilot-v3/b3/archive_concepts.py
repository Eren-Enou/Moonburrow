"""Archive six concept studies; no concept is a modular asset recipe."""
from pathlib import Path
import hashlib,json,shutil,sys
ROOT=Path(__file__).resolve().parents[4]
sys.path.insert(0,str(ROOT/'.tools/art-work/v3/python'))
from PIL import Image
FILES={
 'b1_elegant':'exec-bf7c5146-99e6-4ebc-adb8-893153125d65.png',
 'b2_expressive':'exec-c2b0cbcc-4fe6-48c6-8eeb-a4516e4d4ac3.png',
 'b3_whimsical':'exec-6b6dc6c8-2cca-4413-bb11-29bc06cc14fe.png',
 'woodland':'exec-3938807e-65e8-40db-a625-7c7b3cbe0fd1.png',
 'carnival':'exec-a205669b-32c3-412a-b7a1-a4d4c5fad71b.png',
 'androg':'exec-e3f863e7-dbd7-4468-b2bb-8d741b6dff7a.png'}
def main():
 out=Path(__file__).resolve().parent/'concepts';out.mkdir(parents=True,exist_ok=True);records=[]
 for name,file in FILES.items():
  path=out/(name+'.png');shutil.copy2(Path(sys.argv[1])/file,path)
  with Image.open(path)as im:
   im.load();records.append(dict(file=path.relative_to(ROOT).as_posix(),native_size=list(im.size),sha256=hashlib.sha256(path.read_bytes()).hexdigest()))
 (out/'provenance.json').write_text(json.dumps(dict(tool='built-in image_gen',approval='concept only, pending developer review',files=records),indent=2)+'\n')
 p=ROOT/'docs/keeper_v3_art_prompts.json';data=json.loads(p.read_text());data['prompts'].update(json.loads((ROOT/'.tools/art-work/v3/b3_concept_prompts.json').read_text()))
 data['approval']='Direction B stylized painterly/customization-first selected. Individual B3 concepts and modular results experimental; no release approval.'
 p.write_text(json.dumps(data,indent=2)+'\n');print('Archived six style/personality concepts, not modular outputs')
if __name__=='__main__':main()
