"""Record bounded checkpoint evidence and developer-selected candidate presets."""
from pathlib import Path
import copy,importlib.util,subprocess
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('checks',HERE/'run_checks.py');r=importlib.util.module_from_spec(spec);spec.loader.exec_module(r)
p=r.p
def main():
 prop=HERE/'proportions';c=p.read(prop/'catalog.json');presets=[]
 for row,base in enumerate(p.BASES):
  for name,col in [('current',0),('balanced',5),('larger',6)]:
   presets.append({'id':base+'_'+name,'name':name.title(),'appearance':copy.deepcopy(c['review_looks'][row*7+col]['appearance'])})
 p.dump(prop/'approved-presets.json',{'scope':'developer-preferred candidate options; no live registration/default change','preferred_direction':'larger','approval':'provisional development/integration, not final release','presets':presets})
 outcomes=[]
 for catalog in [HERE/'catalog.json',prop/'catalog.json']:
  result=subprocess.run([str(r.GODOT),'--headless','--audio-driver','Dummy','--path',str(p.ROOT),'--script','tests/keeper_component_pack_test.gd','--',p.res(catalog)],cwd=p.ROOT,capture_output=True,text=True,timeout=180)
  output=result.stdout+result.stderr
  assert result.returncode==0 and 'SCRIPT ERROR'not in output,output[-3000:]
  outcomes.extend(x for x in output.splitlines()if 'checks;'in x or 'SOURCE CONTRACT'in x)
 outcomes+=r.godot(p.res(HERE/'validate_recipes.gd'),[p.res(prop/'catalog.json')])
 for name in ['audit.json','rebuild-verification.json','import-audit.json','host-checks.json']:
  assert p.read(HERE/name)['passed'],name
 assert p.read(prop/'final-audit.json')['passed']
 # Review hash evidence must still describe the current catalogues and sheets.
 for directory in [HERE,prop]:
  review=p.read(directory/'review.json');assert review['catalog_sha256']==p.io.sha(directory/'catalog.json')
  for name,digest in review['sheets'].items():assert p.io.sha(directory/name)==digest,name
 artifacts=[x for x in HERE.rglob('*.png')]+[HERE/'catalog.json',prop/'catalog.json']
 p.dump(HERE/'checkpoint-evidence.json',{'passed':True,'date':'2026-12-08','direct_check_outcomes':outcomes,
  'reports':['audit.json','check-results.json','host-checks.json','rebuild-verification.json','import-audit.json','proportions/final-audit.json'],
  'artifacts':{x.relative_to(HERE).as_posix():p.io.sha(x)for x in sorted(artifacts)},
  'limits':['no live catalogue switch','no shader/GPU verification','no Android control or testing','not final release art approval']})
 print('\n'.join(outcomes));print('Checkpoint report and twelve named candidate presets recorded')
if __name__=='__main__':main()
