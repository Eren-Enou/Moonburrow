"""Run source/import checks and capture every unfiltered candidate case."""
from pathlib import Path
import copy,importlib.util,subprocess,sys
HERE=Path(__file__).resolve().parent;PARENT=HERE.parent
spec=importlib.util.spec_from_file_location('r',PARENT/'run_phase1.py');r=importlib.util.module_from_spec(spec);spec.loader.exec_module(r)
p=r.p
def godot(script,args):
 result=subprocess.run([str(r.r.GODOT),'--headless','--audio-driver','Dummy','--path',str(p.ROOT),'--script',script,'--',*map(str,args)],cwd=p.ROOT,capture_output=True,text=True,timeout=900)
 out=result.stdout+result.stderr
 assert result.returncode==0 and 'SCRIPT ERROR'not in out,out[-6000:]
 lines=[s for s in out.splitlines()if s.startswith(('B3H STYLES:','B3H CONTRACT:','KEEPER COMPONENT','PRODUCTION RECIPES'))]
 print('\n'.join(lines),flush=True);return lines
def inputs():
 files=[p.path(e['file'])for e in p.read(HERE/'manifest.json')['files']]+[HERE/x for x in ['catalog.json','manifest.json','contract_review.gd']]
 files += [p.ROOT/'tools/keeper_review_raster.gd',PARENT.parent/'b3f-production/mask_review.gd',p.ROOT/'scripts/content/keeper_catalog.gd']
 return{x.relative_to(p.ROOT).as_posix():p.io.sha(x)for x in files}
def main():
 preview='--preview'in sys.argv;report=HERE/('preview-checks.json'if preview else'checks.json');p.dump(report,{'passed':False,'stage':'running'})
 for step in range(2):
  result=subprocess.run([str(r.r.GODOT),'--headless','--audio-driver','Dummy','--path',str(p.ROOT),'--editor','--import'],cwd=p.ROOT,capture_output=True,text=True,timeout=300)
  assert result.returncode==0 and 'SCRIPT ERROR'not in result.stdout+result.stderr,(result.stdout+result.stderr)[-5000:]
  if step==0:
   for folder in sorted({x.parent for x in(p.ROOT/'assets/keepers/pilot-v3/b3h-cosmetics/styles').rglob('*.png')}):subprocess.run([sys.executable,'tools/set_import_cap.py',str(folder)],cwd=p.ROOT,capture_output=True,text=True,check=True)
   subprocess.run([sys.executable,str(HERE/'configure_imports.py')],cwd=p.ROOT,check=True)
 before=inputs();c=p.read(HERE/'catalog.json');outcomes=godot('res://tests/keeper_component_pack_test.gd',[p.res(HERE/'catalog.json')]);outcomes+=godot(p.res(HERE/'contract_test.gd'),[p.res(HERE/'catalog.json')])
 temp=p.ROOT/'.tools/art-work/v3/b3h/styles-render.json'
 def capture(looks,name,scale,cols,mode,imported=False):
  view=copy.deepcopy(c);view['selected_looks']=looks;p.dump(temp,view)
  outcomes.extend(godot(p.res(HERE/'contract_review.gd'),[HERE/(name+'.png'),p.res(temp),'selected_looks',scale,cols,mode]+(['imported']if imported else[])))
 if preview:
  capture([x for x in c['style_looks']if x['appearance']['parts']['eyes']=='eyes_almond_larger_exp'],'preview-all-styles',2,4,'eyes')
  capture(c['curated_looks'],'preview-curated',1,4,'full')
 else:
  styles=[s['id']for k in ['liner','shadow','lashes']for s in c['cosmetics'][k]['styles']]
  for style in styles:capture([x for x in c['style_looks']if x['name'].startswith(style+'/')],style,2,4,'eyes')
  capture(c['curated_looks'],'curated-faces',2,4,'face')
  capture(c['curated_off_looks'],'curated-off-faces',2,4,'face')
  capture(c['curated_off_looks'],'curated-off-full',1,4,'full')
  capture(c['curated_looks'],'curated-full',1,4,'full')
  capture(c['curated_looks'],'curated-imported',1,4,'full',True)
  capture(c['random_looks'],'unfiltered-faces',2,4,'face')
  capture(c['random_looks'],'unfiltered-full',.5,6,'full')
  capture(c['palette_looks'],'palette-faces',2,4,'face')
  capture(c['proportion_looks'],'proportions',2,3,'face')
  capture(c['pigment_looks'],'pigment-intensity',2,4,'face')
 after=inputs();changed=[x for x,digest in before.items()if after.get(x)!=digest]
 p.dump(report,{'passed':not changed,'outcomes':outcomes,'input_sha256':before,'inputs_unchanged_during_run':not changed,'changed_inputs':changed,'scope':'Desktop CPU source and explicitly labelled imported-input composition. No app/GPU/phone acceptance.'})
 assert not changed,str(changed)
if __name__=='__main__':main()
