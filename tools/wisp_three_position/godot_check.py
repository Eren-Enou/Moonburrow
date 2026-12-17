"""Current scene-domain/PNG validation in an isolated nonshipping Godot project."""
from common import *
import shutil,re,zipfile,io
def run(args):
 number=len(list(STAGE.glob('engine-*.log')))+1;path=STAGE/('engine-'+str(number)+'.log')
 with path.open('w',encoding='utf-8')as stream:r=subprocess.run([str(engine()),'--headless','--audio-driver','Dummy','--path',str(APP)]+list(map(str,args)),stdout=stream,stderr=subprocess.STDOUT,timeout=150)
 log=path.read_text(encoding='utf-8',errors='replace');assert r.returncode==0 and not any(x in log for x in['SCRIPT ERROR','Parse Error','Assertion failed']),log[-6000:]
def main():
 revision=json.loads((REVIEW/'snapshots.json').read_text(encoding='utf-8'))['application']
 if not(APP/'content/catalog.json').exists():
  archive=git('archive','--format=zip',revision,'scripts','content');APP.mkdir(parents=True,exist_ok=True)
  with zipfile.ZipFile(io.BytesIO(archive))as z:z.extractall(APP)
  (APP/'project.godot').write_text('config_version=5\n[application]\nconfig/name="MoonburrowWispArtQA"\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name="Moonburrow-Wisp-ArtQA"\n[rendering]\nrenderer/rendering_method="gl_compatibility"\n',encoding='utf-8')
 # Fonts/UI are not part of this texture/domain-only fixture. Older staging
 # attempts may contain fonts;ignore them without touching production inputs.
 if(APP/'assets/fonts').is_dir():(APP/'assets/fonts/.gdignore').write_text('',encoding='utf-8')
 assets=json.loads((REVIEW/'assets.json').read_text(encoding='utf-8'))['records'];composites=json.loads((REVIEW/'composites.json').read_text(encoding='utf-8'))['records']
 for r in assets:
  p=APP/r['file'];p.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(ROOT/r['file'],p)
 shutil.copyfile(Path(__file__).with_name('verify.gd'),APP/'wisp_verify.gd');dump(STAGE/'jobs.json',{'textures':assets,'composites':composites})
 for step in range(2):
  run(['--editor','--import'])
  if step==0:
   for r in assets:
    p=Path(str(APP/r['file'])+'.import');text=p.read_text(encoding='utf-8')
    for key,value in[('compress/mode','0'),('mipmaps/generate','false'),('process/size_limit','512'if r['id']=='wisp_fp3'else'0'),('detect_3d/compress_to','0'),('process/fix_alpha_border','false'),('process/premult_alpha','false')]:text=re.sub('^'+re.escape(key)+'=.*$',key+'='+value,text,flags=re.M)
    p.write_text(text,encoding='utf-8',newline='\n');shutil.copyfile(p,Path(str(ROOT/r['file'])+'.import'))
 readbacks=STAGE/'readbacks';readbacks.mkdir(exist_ok=True);run(['--script','res://wisp_verify.gd','--',STAGE/'jobs.json',readbacks,REVIEW/'scene-fixture.json'])
 textures=[]
 for r in assets:
  actual=np.array(Image.open(readbacks/('texture-'+r['id']+'.png')).convert('RGBA'));expected=np.array(Image.open(ROOT/r['file']).convert('RGBA'));assert np.array_equal(actual,expected),r['id'];textures.append({'id':r['id'],'sha256':sha(ROOT/r['file']),'import_sha256':sha(Path(str(ROOT/r['file'])+'.import')),'RGBA_exact':True})
 comparisons=[]
 for r in composites:
  expected=np.array(Image.open(REVIEW/r['file']).convert('RGBA'));actual=np.array(Image.open(readbacks/('scene-'+r['id']+'.png')).convert('RGBA'));maximum=int(np.max(np.abs(expected.astype(int)-actual.astype(int))));assert maximum<=4,(r['id'],maximum);comparisons.append({'id':r['id'],'maximum_channel_difference':maximum})
 dump(REVIEW/'godot-check.json',{'passed':True,'engine':'Godot4.5.2 standard headless','application_revision':revision,'textures':textures,'composites':comparisons,'scope':'Isolated exactRGBA import/current MoonTales scene validation,placed-layer selection/order andCPU source-over. No shipping autoload/main scene,save access,live UI/GPU,Android ormotion tests.'})
 print('Godot:5 exact imports;all3 current-domain composites agree within4/255')
if __name__=='__main__':main()
