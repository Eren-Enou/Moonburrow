"""Preserve imagegen review studies and build a non-integrating review index.

Copies original bytes only. No image editing, cropping, scaling or runtime export.
"""
from pathlib import Path
import sys,json,csv,io,subprocess,hashlib,shutil,html
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'.tools/button-python'))
from PIL import Image
CENTRAL=ROOT/'.tools/central-art-repository'
SOURCE=ROOT/'art-source/morel-refinement-v2'
REVIEW=ROOT/'docs/art-review/morel-dream-garden/refinement-v2'
REV='b4ef7109b47a780e8b32f5ea19939dc84cc1e268'

def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def write(p,text):
 p.parent.mkdir(parents=True,exist_ok=True);p.write_text(text,encoding='utf-8',newline='\n')
def preserve(p,data):
 p.parent.mkdir(parents=True,exist_ok=True)
 if p.exists():assert p.read_bytes()==data,'Refusing to replace existing '+str(p)
 else:p.write_bytes(data)
def main():
 jobs=json.loads(Path(sys.argv[1]).read_text(encoding='utf-8'));records=[]
 inventory=list(csv.DictReader(io.StringIO(subprocess.check_output(['git','show',REV+':ART_INVENTORY.csv'],cwd=CENTRAL).decode('utf-8-sig'))))
 prompts=json.loads((SOURCE/'prompts.json').read_text(encoding='utf-8'))
 assert set(jobs)==set(prompts['prompts'])=={'moonbloom','wildsong','crystalroot'}
 for name,filename in jobs.items():
  source_path='proofs/living-dream-garden/proofs/assets/tales/morel_dream/study_'+name+'.webp'
  data=subprocess.check_output(['git','show',REV+':'+source_path],cwd=CENTRAL)
  expected=next(r['sha256']for r in inventory if r['file']==source_path)
  assert hashlib.sha256(data).hexdigest()==expected
  original=SOURCE/'originals'/('study_'+name+'.webp');preserve(original,data)
  generated=Path(filename);assert generated.is_file()
  output=SOURCE/'revisions'/('MOREL-DG-'+name+'-review-v2.png');preserve(output,generated.read_bytes())
  with Image.open(output)as im:
   im.verify()
  with Image.open(output)as im:
   size=list(im.size);mode=im.mode;assert im.format=='PNG'and mode in['RGB','RGBA']and min(im.size)>=800
  records.append({'name':name,'source_repository':'https://github.com/Eren-Enou/moonburrow-art','source_revision':REV,'source_path':source_path,'source_sha256':expected,'preserved_original':original.relative_to(ROOT).as_posix(),'original_frame':list(Image.open(original).size),'revision':output.relative_to(ROOT).as_posix(),'revision_sha256':sha(output),'revision_frame':size,'mode':mode,'origin_filename':generated.name,'tool':'built-in image_gen','model_and_seed':'not exposed','prompt':prompts['prompts'][name],'approval':'unapproved artistic review candidate','technical_status':'full-scene review image; no extracted/recolored/registered integration asset','tray_status':'Original tray/source files retained unchanged; visual continuity inspected. Generated scene is not certified pixel-identical to the original environment.'})
 assert len(records)==3
 manifest={'date':'2026-12-17','source_revision':REV,'records':records,'policy':'Current versions preserved. Exactly three revised complete composition candidates. No runtime manifests, saved IDs, gameplay, device or signing changes; no integration preparation before artistic review.'}
 write(REVIEW/'manifest.json',json.dumps(manifest,indent=2,ensure_ascii=False)+'\n')
 write(SOURCE/'.gdignore','');write(REVIEW/'.gdignore','')
 parts=['<!doctype html><meta charset="utf-8"><title>Morel outcome refinement v2</title><style>body{background:#211b29;color:#eee;font:17px system-ui;max-width:1600px;margin:24px auto}img{width:100%;height:auto}article{margin-bottom:60px}.pair{display:grid;grid-template-columns:1fr 1fr;gap:16px}a{color:#e8bbdc}</style><h1>Morel — revised outcomes for review</h1><p>Built-in imagegen edits; originals preserved. Candidate paintings only; no integration assets prepared. Click an image for native resolution.</p>']
 import os
 for r in records:
  parts.append('<article><h2>'+r['name'].title()+'</h2><div class="pair">')
  for label,key in[('Current preserved version','preserved_original'),('Revised candidate v2','revision')]:
   link=os.path.relpath(ROOT/r[key],REVIEW).replace('\\','/');parts.append('<div><p>'+label+'</p><a href="'+html.escape(link,quote=True)+'"><img src="'+html.escape(link,quote=True)+'"></a></div>')
  parts.append('</div></article>')
 write(REVIEW/'index.html','\n'.join(parts)+'\n')
 validation={'passed':True,'originals_preserved':3,'revised_images_verified':3,'copy_policy':'Every original matches pinned central inventory SHA256; every revision is byte-identical to built-in imagegen output. PNG decode/mode/dimensions checked. No image pixels edited by this script.','visual_acceptance':'pending developer review','integration_prepared':False,'device_tests':False}
 write(REVIEW/'validation.json',json.dumps(validation,indent=2)+'\n')
 print('Preserved3 original studies and3 exact generated PNGs; review index ready')

if __name__=='__main__':main()
