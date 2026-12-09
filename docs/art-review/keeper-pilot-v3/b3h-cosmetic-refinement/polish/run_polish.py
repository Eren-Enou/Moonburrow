"""Import/validate additive polish, then actual large facial/skin comparisons."""
from pathlib import Path
import copy,importlib.util,subprocess,sys
HERE=Path(__file__).resolve().parent;PARENT=HERE.parent
spec=importlib.util.spec_from_file_location('r',PARENT/'run_phase1.py');r=importlib.util.module_from_spec(spec);spec.loader.exec_module(r)
p=r.p
def input_hashes():
 files=[p.path(e['file'])for e in p.read(HERE/'manifest.json')['files']]
 files.extend([HERE/'catalog.json',HERE/'manifest.json',PARENT/'fit_review.gd',PARENT.parent/'b3f-production/mask_review.gd',p.ROOT/'tools/keeper_review_raster.gd',p.ROOT/'scripts/content/keeper_catalog.gd'])
 return{x.relative_to(p.ROOT).as_posix():p.io.sha(x)for x in files}
def import_sources():
 for step in range(2):
  result=subprocess.run([str(r.r.GODOT),'--headless','--audio-driver','Dummy','--path',str(p.ROOT),'--editor','--import'],cwd=p.ROOT,capture_output=True,text=True,timeout=300)
  assert result.returncode==0 and 'SCRIPT ERROR'not in result.stdout+result.stderr,(result.stdout+result.stderr)[-4000:]
  if step==0:
   # The shared cap helper handles one folder, not recursive descendants.
   folders=sorted({x.parent for x in(p.ROOT/'assets/keepers/pilot-v3/b3h-cosmetics/polish').rglob('*.png')})
   for folder in folders:subprocess.run([sys.executable,'tools/set_import_cap.py',str(folder)],cwd=p.ROOT,check=True,capture_output=True,text=True)
def main():
 report=HERE/('preview-checks.json'if'--preview'in sys.argv else'checks.json');p.dump(report,{'passed':False,'stage':'running'})
 before=input_hashes()
 import_sources();outcomes=r.godot('res://tests/keeper_component_pack_test.gd',[p.res(HERE/'catalog.json')]);outcomes+=r.godot(p.res(PARENT.parent/'b3f-production/validate_recipes.gd'),[p.res(HERE/'catalog.json')]);outcomes+=r.godot(p.res(HERE/'skin_test.gd'),[p.res(HERE/'catalog.json')])
 c=p.read(HERE/'catalog.json');temp=p.ROOT/'.tools/art-work/v3/b3h/polish-render.json'
 bases=p.BASES[:1]if'--preview'in sys.argv else p.BASES
 for base in bases:
  for section,prefix,cols in [('polish_looks','features',4),('skin_looks','skins',2)]:
   view=copy.deepcopy(c);view['selected_looks']=[x for x in c[section]if x['appearance']['base']==base];p.dump(temp,view)
   outcomes+=r.godot(p.res(PARENT/'fit_review.gd'),[HERE/(prefix+'-'+base+'.png'),p.res(temp),'selected_looks',2,cols,'face'])
 after=input_hashes();changed=[name for name,digest in before.items()if after.get(name)!=digest]
 p.dump(report,{'passed':not changed,'outcomes':outcomes,'bases_rendered':bases,'input_sha256':before,'inputs_unchanged_during_run':not changed,'changed_inputs':changed,'scope':'source CPU art + isolated variant/opacity adapter; no live/GPU/phone verification'})
 assert not changed,'Source/renderer changed during evidence capture: '+str(changed)
if __name__=='__main__':main()
