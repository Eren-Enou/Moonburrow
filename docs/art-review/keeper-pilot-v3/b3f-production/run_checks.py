"""Candidate checks and repeatable source CPU proof; no app/save/device use."""
from pathlib import Path
import hashlib,importlib.util,json,subprocess,sys
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('p',HERE/'build_pack.py');p=importlib.util.module_from_spec(spec);spec.loader.exec_module(p)
ROOT=p.ROOT
COMMON=Path(subprocess.check_output(['git','rev-parse','--path-format=absolute','--git-common-dir'],cwd=ROOT,text=True).strip())
GODOT=COMMON.parent/'.tools/godot/Godot_v4.5.2-stable_win64_console.exe'
def godot(script,args):
 result=subprocess.run([str(GODOT),'--headless','--audio-driver','Dummy','--path',str(ROOT),'--script',script,'--',*map(str,args)],cwd=ROOT,capture_output=True,text=True,timeout=600)
 text=result.stdout+result.stderr
 if result.returncode or 'SCRIPT ERROR' in text:raise RuntimeError(text[-5000:])
 lines=[x for x in text.splitlines()if x.startswith(('PRODUCTION RECIPES','MASK CPU MATH','KEEPER REVIEW RASTER'))]
 print('\n'.join(lines));return lines
def main():
 res=p.res(HERE/'catalog.json');reports=[]
 for script,args in [('validate_recipes.gd',[res]),('mask_math_test.gd',[])]:reports+=godot(p.res(HERE/script),args)
 for name,section,scale,cols in [('random-mask.png','random_looks',.5,6),('controls-mask.png','controlled_looks',.5,6),
  ('eyes.png','eye_looks',.5,5),('faces-mask.png','review_looks',1,4),
  ('hairstyles.png','hair_looks',1,5),('hair-dyes.png','dye_looks',.35,4),
  ('hair-cross.png','hair_cross_looks',.25,12),('random-hair.png','random_hair_looks',.5,6),
  ('fringe-cross.png','fringe_looks',.25,14),('accessory-cross.png','accessory_looks',.25,14)]:
  reports+=godot(p.res(HERE/'mask_review.gd'),[HERE/name,scale,cols,'catalog='+res,'section='+section])
 subprocess.run([sys.executable,str(HERE/'audit.py')],cwd=ROOT,check=True)
 p.dump(HERE/'check-results.json',{'outcomes':reports,'catalog_sha256':p.io.sha(HERE/'catalog.json'),'scope':'source CPU mask proof; not live/GPU/export/Android'})
if __name__=='__main__':main()
