"""Reproduce ALL draws/controlled swaps with the actual shared compositor.

Run after keeper_pack_review.py completes import/caps; at most two read-only
headless CPU renderers run at once. No application UI, audio, saves or ADB.
"""
from pathlib import Path
import concurrent.futures,hashlib,importlib.util,json,subprocess

HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('builder',HERE/'build_pilot.py')
b=importlib.util.module_from_spec(spec);spec.loader.exec_module(b)
ROOT=b.ROOT;RES='res://'+(HERE/'catalog.json').relative_to(ROOT).as_posix()
COMMON=Path(subprocess.check_output(['git','rev-parse','--path-format=absolute','--git-common-dir'],cwd=ROOT,text=True).strip())
GODOT=COMMON.parent/'.tools/godot/Godot_v4.5.2-stable_win64_console.exe'

def run(script,args):
 result=subprocess.run([str(GODOT),'--headless','--audio-driver','Dummy','--path',str(ROOT),'--script',script,'--',*map(str,args)],cwd=ROOT,capture_output=True,text=True,timeout=600)
 output=result.stdout+result.stderr
 if result.returncode or 'SCRIPT ERROR' in output:raise RuntimeError(output[-5000:])
 return output

def main():
 (HERE/'portraits').mkdir(exist_ok=True)
 validation=run('docs/art-review/keeper-pilot-v3/b3f/validate_recipes.gd',[RES])
 (HERE/'recipe-validation.txt').write_text(validation,encoding='utf-8')
 jobs=[]
 for name,scale,columns,section in [
  ('controlled.png',.5,6,'controlled_looks'),('random-final.png',.5,6,'random_looks'),
  ('random-logical.png',1,6,'random_looks'),('random-128.png',.25,6,'random_looks'),
  ('makeup.png',.5,6,'makeup_looks'),('anatomy.png',1,4,'anatomy_looks')]:
  jobs.append(('tools/keeper_review_raster.gd',[HERE/name,scale,columns,'catalog='+RES,'section='+section]))
 jobs.append(('docs/art-review/keeper-pilot-v3/b2/imported_review.gd',[HERE/'random-imported.png',.5,6,'catalog='+RES,'section=random_looks']))
 jobs.append(('docs/art-review/keeper-pilot-v3/b3f/source_portraits.gd',[RES,HERE/'portraits']))
 with concurrent.futures.ThreadPoolExecutor(max_workers=2)as pool:
  for output in pool.map(lambda job:run(*job),jobs):
   print('\n'.join(line for line in output.splitlines()if line.startswith(('KEEPER REVIEW','SOURCE PORTRAIT'))))
 images={str(p.relative_to(HERE)):{'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'size':list(b.Image.open(p).size)}for p in [*HERE.glob('*.png'),*HERE.glob('portraits/*.png')]}
 b.dump(HERE/'compositor-evidence.json',{'catalog_sha256':hashlib.sha256((HERE/'catalog.json').read_bytes()).hexdigest(),
  'images':images,'compositor':'unchanged tools/keeper_review_raster.gd; Texture2D input adapter for imported sheet only',
  'not_verified':['GPU shader','physical Android','exported APK','human quality acceptance']})
 print('B3 evidence complete:',len(images),'images; all24 retained')

if __name__=='__main__':main()
