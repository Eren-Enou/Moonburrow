"""Isolated project: import candidates and compare actual CPU source-over."""
from build_foods import *
import subprocess,re,shutil

def main():
 protected();stage=ROOT/'.tools/button-supporting-godot';stage.mkdir(parents=True,exist_ok=True)
 (stage/'project.godot').write_text('[application]\nconfig/name="Button supporting import fixture"\n[rendering]\nrenderer/rendering_method="gl_compatibility"\n',encoding='utf-8')
 assets=list((ROOT/'assets/tales/button_table').glob('*.png'))+list(OUT.glob('*.png'))
 for p in assets:
  q=stage/p.relative_to(ROOT);q.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,q)
 shutil.copyfile(Path(__file__).with_name('verify_imports.gd'),stage/'verify_imports.gd')
 manifest=json.loads((REVIEW/'render-manifest.json').read_text());manifest['assets']=[p.relative_to(ROOT).as_posix()for p in assets];dump(stage/'input.json',manifest)
 common=Path(subprocess.check_output(['git','rev-parse','--path-format=absolute','--git-common-dir'],cwd=ROOT,text=True).strip());godot=common.parent/'.tools/godot/Godot_v4.5.2-stable_win64_console.exe'
 def run(args):
  r=subprocess.run([str(godot),'--headless','--audio-driver','Dummy','--path',str(stage)]+list(map(str,args)),capture_output=True,text=True,timeout=300)
  assert r.returncode==0 and not any(x in r.stdout+r.stderr for x in ['SCRIPT ERROR','Parse Error','Assertion failed']), (r.stdout+r.stderr)[-4000:]
  return r.stdout+r.stderr
 for step in range(2):
  run(['--editor','--import'])
  if step==0:
   for p in assets:
    q=stage/(p.relative_to(ROOT).as_posix()+'.import');s=q.read_text()
    for key,value in [('compress/mode','0'),('mipmaps/generate','false'),('process/size_limit','0'),('detect_3d/compress_to','0'),('process/fix_alpha_border','false'),('process/premult_alpha','false')]:s=re.sub('^'+re.escape(key)+'=.*$',key+'='+value,s,flags=re.M)
    q.write_text(s,encoding='utf-8',newline='\n')
 result=stage/'readbacks';result.mkdir(exist_ok=True)
 run(['--script','res://verify_imports.gd','--',stage/'input.json',result,stage/'readback.json'])
 textures=[];comparisons=[]
 for p in assets:
  assert np.array_equal(np.array(Image.open(p)),np.array(Image.open(result/p.name))),p.name
  textures.append({'file':p.relative_to(ROOT).as_posix(),'source_sha256':sha(p),'pixels_exact':True})
 for r in manifest['records']:
  expected=Image.open(ROOT/'assets/tales/button_table/table_base.png').convert('RGBA')
  for p in [ROOT/'assets/tales/button_table'/(r['cloth']+'.png'),ROOT/'assets/tales/button_table'/(r['tea']+'.png'),ROOT/r['treat_asset'],ROOT/'assets/tales/button_table'/(r['centre']+'.png')]:expected.alpha_composite(Image.open(p))
  actual=Image.open(result/(str(r['id']).zfill(3)+'.png')).convert('RGBA');diff=np.abs(np.array(actual).astype(int)-np.array(expected).astype(int));maximum=int(diff.max());assert maximum<=4,(r['id'],maximum)
  comparisons.append({'id':r['id'],'maximum_channel_difference':maximum})
 protected();dump(REVIEW/'godot-import-check.json',{'passed':True,'engine':'Godot 4.5.2 standard headless Dummy audio','isolated_project':True,'textures':textures,'composites':comparisons,'scope':'Imported texture readback and CPU Image.blend_rect; not GPU/application/Android validation. Source-over rounding tolerance4/255. Import settings lossless, no mipmaps, full resolution, alpha-border fix disabled, straight alpha.','memory_arithmetic':'One 1280x800 RGBA8 texture = 4096000 bytes; five selected table layers = 20480000 bytes, not a device measurement.'})
 print('GODOT:18 exact texture readbacks;108 composites within4/255')

if __name__=='__main__':main()
