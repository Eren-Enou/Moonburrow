"""Isolated current-code import and scene-layer selection/compositing."""
from common import *
import shutil,re

def run(args):
 r=subprocess.run([str(engine()),'--headless','--audio-driver','Dummy','--path',str(APP)]+list(map(str,args)),capture_output=True,text=True,encoding='utf-8',errors='replace',timeout=400)
 assert r.returncode==0 and not any(s in r.stdout+r.stderr for s in ['SCRIPT ERROR','Parse Error','Assertion failed']),(r.stdout+r.stderr)[-4000:]
 return r.stdout+r.stderr

def main():
 files=sorted(OUT.glob('*.png'));jobs=[]
 for i,p in enumerate(files):
  q=APP/p.relative_to(ROOT);q.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,q);jobs.append({'path':p.relative_to(ROOT).as_posix(),'name':str(i).zfill(3)+'.png'})
 shutil.copyfile(Path(__file__).with_name('verify_godot.gd'),APP/'phase_ii_verify.gd');manifest=json.loads((REVIEW/'velvet-contract.json').read_text(encoding='utf-8'));dump(STAGE/'jobs.json',{'textures':jobs,'scenes':manifest['records']})
 for step in range(2):
  run(['--editor','--import'])
  if step==0:
   for p in files:
    q=Path(str(APP/p.relative_to(ROOT))+'.import');text=q.read_text(encoding='utf-8')
    for key,value in [('compress/mode','0'),('mipmaps/generate','true'if p.name.startswith('HEX-17')else'false'),('process/size_limit','0'),('detect_3d/compress_to','0'),('process/fix_alpha_border','false'),('process/premult_alpha','false')]:text=re.sub('^'+re.escape(key)+'=.*$',key+'='+value,text,flags=re.M)
    q.write_text(text,encoding='utf-8',newline='\n');shutil.copyfile(q,Path(str(p)+'.import'))
 readbacks=STAGE/'readbacks';readbacks.mkdir(exist_ok=True);run(['--script','res://phase_ii_verify.gd','--',STAGE/'jobs.json',readbacks,REVIEW/'velvet-scene-candidate.json',STAGE/'engine.json'])
 textures=[]
 for p,job in zip(files,jobs):
  a=np.array(Image.open(p).convert('RGBA'));b=np.array(Image.open(readbacks/job['name']).convert('RGBA'));assert np.array_equal(a,b),p.name;textures.append({'file':p.relative_to(ROOT).as_posix(),'sha256':sha(p),'import_sha256':sha(Path(str(p)+'.import')),'RGBA_exact':True})
 comparisons=[]
 # Reconstruct the same prepared layers independently; never compare JPEG
 # compression noise to actual source-over rounding.
 from velvet import put
 contract=manifest;colors=contract['colors']
 for r in manifest['records']:
  base=Image.open(OUT/'VELVET-05-framed-v2.png').convert('RGBA');letter={'moth':'A','rose':'B','crescent':'C'}[r['silhouette']]
  for name in ['VELVET-04-table-shadow-v2','VELVET-04-table-layer-v2','VELVET-06'+letter+'-shadow-v2']:base.alpha_composite(Image.open(OUT/(name+'.png')))
  fabric=np.array(Image.open(OUT/('VELVET-06'+letter+'-fabric-v2.png')));fabric[:,:,:3]=np.rint(fabric[:,:,:3].astype(float)*np.array(colors[r['color']][:3])).astype('uint8');base.alpha_composite(Image.fromarray(fabric));base.alpha_composite(Image.open(OUT/('VELVET-06'+letter+'-trim-v2.png')))
  if r['ornament']!='none':
   o={'pearl':'A','amethyst':'B','rose':'C'}[r['ornament']]
   for suffix in ['shadow-v2','registered-v2']:base.alpha_composite(Image.open(OUT/('VELVET-07'+o+'-'+suffix+'.png')))
  actual=np.array(Image.open(readbacks/('scene-'+r['id']+'.png')).convert('RGBA'));diff=np.abs(actual.astype(int)-np.array(base).astype(int));maximum=int(diff.max());assert maximum<=6,(r['id'],maximum);comparisons.append({'id':r['id'],'max_channel_difference':maximum})
 dump(REVIEW/'godot-check.json',{'passed':True,'engine':'Godot4.5.2 standard headless','textures':textures,'scene_comparisons':comparisons,'scope':'All prepared RGBA readbacks exact; current MoonTales validates candidate scene and selects layers/colours for72 in-memory synthetic cases. CPU source-over agrees within6/255. No application catalogue edits, file saves, GPU, Android or release acceptance. Import caps are full-resolution art-review settings; final category caps/memory remain integration validation.'});print('Godot:',len(textures),'exact imports and72 current-domain CPU compositions')

if __name__=='__main__':main()
