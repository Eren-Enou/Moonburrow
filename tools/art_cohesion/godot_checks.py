"""Isolated prepared-art imports and current app's Keeper acceptance check."""
from common import *
from prepare import OUT
from visual_audit import engine
import shutil,re

def run(root,args,allowed=(0,)):
 r=subprocess.run([str(engine()),'--headless','--audio-driver','Dummy','--path',str(root)]+list(map(str,args)),capture_output=True,text=True,encoding='utf-8',errors='replace',timeout=400)
 assert r.returncode in allowed and 'SCRIPT ERROR'not in r.stdout+r.stderr,(r.stdout+r.stderr)[-3000:]
 return r.stdout+r.stderr

def main():
 fixture=STAGE/'prepared-import';fixture.mkdir(parents=True,exist_ok=True)
 (fixture/'project.godot').write_text('[application]\nconfig/name="Prepared art import fixture"\n',encoding='utf-8');shutil.copyfile(Path(__file__).with_name('check_assets.gd'),fixture/'check.gd')
 files=sorted(OUT.rglob('*.png'));jobs=[]
 for i,p in enumerate(files):
  rel=p.relative_to(ROOT);q=fixture/rel;q.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,q);jobs.append({'path':rel.as_posix(),'name':str(i).zfill(3)+'.png'})
 dump(fixture/'jobs.json',jobs)
 for step in range(2):
  run(fixture,['--editor','--import'])
  if step==0:
   for p in files:
    q=fixture/(p.relative_to(ROOT).as_posix()+'.import');text=q.read_text(encoding="utf-8");mips='true'if p.name.startswith('HEX-')else'false'
    for key,value in [('compress/mode','0'),('mipmaps/generate',mips),('process/size_limit','0'),('detect_3d/compress_to','0'),('process/fix_alpha_border','false'),('process/premult_alpha','false')]:text=re.sub('^'+re.escape(key)+'=.*$',key+'='+value,text,flags=re.M)
    q.write_text(text,encoding='utf-8',newline='\n');shutil.copyfile(q,Path(str(p)+'.import'))
 readbacks=fixture/'readbacks';readbacks.mkdir(exist_ok=True);run(fixture,['--script','res://check.gd','--',fixture/'jobs.json',readbacks,fixture/'readbacks.json'])
 checks=[]
 for p,job in zip(files,jobs):
  a=np.array(Image.open(p).convert('RGBA'));b=np.array(Image.open(readbacks/job['name']).convert('RGBA'));assert a.shape==b.shape
  assert np.array_equal(a[:,:,3],b[:,:,3]),p.name
  visible=a[:,:,3]>0;maximum=int(np.max(np.abs(a[visible,:3].astype(int)-b[visible,:3].astype(int))))if np.any(visible)else 0
  assert maximum==0,(p.name,maximum)
  checks.append({'file':p.relative_to(ROOT).as_posix(),'sha256':sha(p),'alpha_exact':True,'visible_RGB_exact':True,'import_sha256':sha(Path(str(p)+'.import'))})
 dump(REVIEW/'godot-import-check.json',{'passed':True,'textures':checks,'engine':'Godot4.5.2 standard headless','scope':'Isolated imported Texture2D CPU readback. Alpha and all nonzero-alpha RGB exact. Alpha-border processing disabled: the first pass altered low-alpha painted edges. This differs from the older Hex spec and is an explicit coordination request, not a live application change. Hex mipmaps retained. Not GPU/Android acceptance.'})
 if (REVIEW/'atelier-acceptance.json').exists():
  print('Imported',len(files),'prepared PNGs; prior frozen application acceptance/composites retained unchanged')
  return
 # Current application source is already isolated under .tools, not Claude's checkout.
 text=run(SNAPSHOT,['--editor','--import']);(STAGE/'app-import.log').write_text(text,encoding='utf-8')
 output=REVIEW/'atelier-acceptance.json';text=run(SNAPSHOT,['--script','res://tools/keeper_candidate_check.gd','--','--catalog',SNAPSHOT/'content/keeper_portraits_painted.json','--json',output],allowed=(0,1));(REVIEW/'atelier-acceptance.txt').write_text(text,encoding='utf-8')
 for name,catalog in [('live','keeper_portraits.json'),('painted-playtest','keeper_portraits_painted.json')]:
  run(SNAPSHOT,['--script','res://tools/keeper_review_raster.gd','--',REVIEW/('atelier-'+name+'.png'),'0.5','4','catalog=res://content/'+catalog])
 print('Imported',len(files),'prepared PNGs; evaluated current Atelier and rendered actual catalogue portraits')

if __name__=='__main__':main()
