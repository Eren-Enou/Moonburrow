"""Phase1 contract/import checks and complete, unfiltered fitted-eye evidence."""
from pathlib import Path
import copy,importlib.util,subprocess,sys
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('r',HERE.parent/'b3f-production/run_checks.py');r=importlib.util.module_from_spec(spec);spec.loader.exec_module(r)
p=r.p
def godot(script,args):
 result=subprocess.run([str(r.GODOT),'--headless','--audio-driver','Dummy','--path',str(p.ROOT),'--script',script,'--',*map(str,args)],cwd=p.ROOT,capture_output=True,text=True,timeout=600)
 out=result.stdout+result.stderr
 if result.returncode or 'SCRIPT ERROR'in out:raise RuntimeError(out[-6000:])
 lines=[x for x in out.splitlines()if x.startswith(('B3H REVIEW','KEEPER COMPONENT','PRODUCTION RECIPES','B3H ADAPTER'))]
 print('\n'.join(lines),flush=True);return lines
def main():
 result=subprocess.run([sys.executable,'tools/keeper_pack_review.py',str(HERE/'catalog.json'),str(HERE/'shared-contract')],cwd=p.ROOT,capture_output=True,text=True,timeout=600)
 assert result.returncode==0,(result.stdout+result.stderr)[-5000:]
 outcomes=[x for x in(result.stdout+result.stderr).splitlines()if 'KEEPER COMPONENT'in x]
 outcomes+=godot(p.res(HERE.parent/'b3f-production/validate_recipes.gd'),[p.res(HERE/'catalog.json')])
 c=p.read(HERE/'catalog.json');temp=p.ROOT/'.tools/art-work/v3/b3h/render-catalog.json'
 for base in p.BASES:
  view=copy.deepcopy(c);view['selected_looks']=[x for x in c['alignment_looks']if x['appearance']['base']==base];p.dump(temp,view)
  outcomes+=godot(p.res(HERE/'fit_review.gd'),[HERE/('alignment-'+base+'.png'),p.res(temp),'selected_looks',2,4,'eyes'])
 outcomes+=godot(p.res(HERE/'fit_review.gd'),[HERE/'single-layer-eyes.png',p.res(HERE/'catalog.json'),'single_layer_looks',2,3,'eyes'])
 p.dump(HERE/'phase1-checks.json',{'passed':True,'outcomes':outcomes,'scope':'shared source contract plus isolated variant/opacity input adapter; no app integration/artistic acceptance'})
if __name__=='__main__':main()
