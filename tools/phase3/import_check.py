from common import *
import re,shutil
def main():
 resources=json.loads((OUT/'nyx-cup.json').read_text())['layers'];checks=[]
 folder=APP/'review-nyx';folder.mkdir(exist_ok=True)
 for r in resources:shutil.copyfile(ROOT/r['path'],folder/Path(r['path']).name)
 def run(args):
  p=subprocess.run([str(engine()),'--headless','--audio-driver','Dummy','--path',str(APP)]+args,capture_output=True,text=True,encoding='utf-8',errors='replace',timeout=120)
  text=p.stdout+p.stderr;assert p.returncode==0 and 'ERROR:'not in text,text[-2000:]
 run(['--editor','--import'])
 settings={'compress/mode':'0','mipmaps/generate':'false','process/fix_alpha_border':'false','process/premult_alpha':'false','process/size_limit':'0'}
 for p in folder.glob('*.png.import'):
  t=p.read_text(encoding='utf-8')
  for k,v in settings.items():t=re.sub('^'+re.escape(k)+'=.*$',k+'='+v,t,flags=re.M)
  p.write_text(t,encoding='utf-8')
 run(['--editor','--import'])
 readbacks=STAGE/'nyx-readbacks';readbacks.mkdir(exist_ok=True)
 script='extends SceneTree\nfunc _initialize()->void:\n'
 for r in resources:
  name=Path(r['path']).name;script+='\tassert((load("res://review-nyx/'+name+'") as Texture2D).get_image().save_png("'+(readbacks/name).as_posix()+'") == OK)\n'
 script+='\tquit()\n';(APP/'nyx-import.gd').write_text(script,encoding='utf-8')
 run(['--script','res://nyx-import.gd'])
 for r in resources:
  before=np.array(Image.open(ROOT/r['path']).convert('RGBA'));after=np.array(Image.open(readbacks/Path(r['path']).name).convert('RGBA'));assert np.array_equal(before,after);checks.append({'path':r['path'],'RGBA_exact':True,'sha256':sha(ROOT/r['path'])})
 dump(OUT/'nyx-imports.json',{'passed':True,'settings':settings,'checks':checks,'scope':'Three cropped technical layers, isolated Godot readback; not approved runtime artwork or Android proof.'})
 print('Nyx: three byte-exact RGBA import readbacks.')
if __name__=='__main__':main()
