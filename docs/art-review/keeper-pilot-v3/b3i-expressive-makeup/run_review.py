"""Reuse unchanged B3h compositor/contract; capture bounded B3i eye evidence."""
from pathlib import Path
import copy,importlib.util,subprocess,sys,re
HERE=Path(__file__).resolve().parent;OLD=HERE.parent/'b3h-cosmetic-refinement/styles'
spec=importlib.util.spec_from_file_location('r',OLD/'run_styles.py');r=importlib.util.module_from_spec(spec);spec.loader.exec_module(r)
p=r.p;ASSET=p.ROOT/'assets/keepers/pilot-v3/b3i-makeup'
def hashes():
 files=[p.path(x['file'])for x in p.read(HERE/'manifest.json')['files']]+[HERE/'catalog.json',HERE/'manifest.json',OLD/'contract_review.gd',p.ROOT/'tools/keeper_review_raster.gd',OLD.parent.parent/'b3f-production/mask_review.gd']
 return{x.relative_to(p.ROOT).as_posix():p.io.sha(x)for x in files}
def configure():
 for file in ASSET.rglob('*.png.import'):
  text=file.read_text(encoding='utf-8');updated=text
  for key,value in [('compress/mode','0'),('mipmaps/generate','false'),('process/size_limit','512'),('detect_3d/compress_to','0')]:updated=re.sub('^'+re.escape(key)+'=.*$',key+'='+value,updated,flags=re.M)
  if updated!=text:file.write_text(updated,encoding='utf-8',newline='\n')
def main():
 preview='--preview'in sys.argv;report=HERE/('preview-checks.json'if preview else'checks.json');p.dump(report,{'passed':False,'stage':'running'})
 for step in range(2):
  result=subprocess.run([str(r.r.r.GODOT),'--headless','--audio-driver','Dummy','--path',str(p.ROOT),'--editor','--import'],cwd=p.ROOT,capture_output=True,text=True,timeout=300)
  assert result.returncode==0 and 'SCRIPT ERROR'not in result.stdout+result.stderr,(result.stdout+result.stderr)[-5000:]
  if step==0:configure()
 before=hashes();c=p.read(HERE/'catalog.json');outcomes=r.godot('res://tests/keeper_component_pack_test.gd',[p.res(HERE/'catalog.json')]);outcomes+=r.godot(p.res(OLD/'contract_test.gd'),[p.res(HERE/'catalog.json')])
 temp=p.ROOT/'.tools/art-work/v3/b3i-render.json'
 def capture(looks,name,scale,cols,mode,imported=False):
  view=copy.deepcopy(c);view['selected_looks']=looks;p.dump(temp,view)
  outcomes.extend(r.godot(p.res(OLD/'contract_review.gd'),[HERE/(name+'.png'),p.res(temp),'selected_looks',scale,cols,mode]+(['imported']if imported else[])))
 if preview:
  capture([x for x in c['style_looks']if x['appearance']['parts']['eyes']=='eyes_almond_larger_exp'],'preview-styles',2,4,'eyes')
  capture(c['comparison_looks'][:3]+c['comparison_looks'][9:12]+c['comparison_looks'][18:21]+c['comparison_looks'][27:30],'preview-changes',2,3,'eyes')
 else:
  lib=p.read(HERE/'cosmetics-library.json')['cosmetics']
  for kind in ['liner','shadow','lashes']:
   for s in lib[kind]['styles']:capture([x for x in c['style_looks']if x['name'].startswith(s['id']+'/')],s['id'],2,4,'eyes')
  capture(c['comparison_looks'],'before-after',2,3,'eyes')
  for kind in ['liner','shadow','lashes']:capture([x for x in c['accent_looks']if x['appearance']['cosmetics'].get(kind)],'accents-'+kind,2,4 if kind=='lashes'else 2,'eyes')
  for kind in ['liner','shadow','lashes']:
   for s in lib[kind]['styles']:capture([x for x in c['complexion_looks']if x['name'].startswith(s['id']+'/')],'skin-'+s['id'],2,2,'eyes')
  capture(c['mobile_looks'],'mobile-imported',1,3,'full',True)
  capture(c['curated_looks'],'curated-faces',2,4,'face')
  capture(c['curated_looks'],'curated-imported',1,4,'full',True)
  capture(c['random_looks'],'unfiltered-faces',2,4,'face')
 after=hashes();changed=[x for x,digest in before.items()if after.get(x)!=digest]
 p.dump(report,{'passed':not changed,'outcomes':outcomes,'input_sha256':before,'inputs_unchanged_during_run':not changed,'changed_inputs':changed,'scope':'Unchanged shared CPU composition + B3h existing-contract art adapter; explicit imported-input mobile renders. No app/GPU/Android acceptance.'})
 assert not changed,str(changed)
if __name__=='__main__':main()
