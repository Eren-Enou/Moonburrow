"""Isolated import/readback and all27 Godot CPU composite comparisons."""
from prepare_sources import *
import subprocess,re,numpy as np
def main():
 dump(REVIEW/'godot-import-check.json',{'passed':False,'stage':'running'})
 assets=ROOT/'assets/tales/button_table';before={p.name:sha(p)for p in assets.glob('*.png')}
 common=Path(subprocess.check_output(['git','rev-parse','--path-format=absolute','--git-common-dir'],cwd=ROOT,text=True).strip())
 godot=common.parent/'.tools/godot/Godot_v4.5.2-stable_win64_console.exe'
 def run(args):
  result=subprocess.run([str(godot),'--headless','--audio-driver','Dummy','--path',str(ROOT)]+[str(x)for x in args],cwd=ROOT,capture_output=True,text=True,timeout=300)
  assert result.returncode==0 and 'SCRIPT ERROR'not in result.stdout+result.stderr,(result.stdout+result.stderr)[-4000:]
  return result.stdout+result.stderr
 for step in range(2):
  run(['--editor','--import'])
  if step==0:
   for file in assets.glob('*.png.import'):
    text=file.read_text(encoding='utf-8')
    for key,value in [('compress/mode','0'),('mipmaps/generate','false'),('process/size_limit','0'),('detect_3d/compress_to','0'),('process/fix_alpha_border','false'),('process/premult_alpha','false')]:text=re.sub('^'+re.escape(key)+'=.*$',key+'='+value,text,flags=re.M)
    file.write_text(text,encoding='utf-8',newline='\n')
 temp=ROOT/'.tools/button-godot';temp.mkdir(parents=True,exist_ok=True)
 run(['--script','res://tools/button_table/verify_imports.gd','--',REVIEW/'render-manifest.json',temp,temp/'readback.json'])
 report=json.loads((temp/'readback.json').read_text());comparisons=[]
 texture_checks=[]
 for file in assets.glob('*.png'):
  source=np.asarray(Image.open(file));imported=np.asarray(Image.open(temp/file.name))
  exact=np.array_equal(source,imported);assert exact,'import altered '+file.name
  texture_checks.append({'file':file.name,'pixels_exact':exact,'source_sha256':sha(file)})
 for rec in json.loads((REVIEW/'render-manifest.json').read_text())['records']:
  actual=np.asarray(Image.open(temp/(str(rec['id']).zfill(2)+'.png')).convert('RGBA')).astype(int)
  expected=np.asarray(Image.open(REVIEW/rec['path']).convert('RGBA')).astype(int)
  diff=np.abs(actual-expected);maximum=int(diff.max())
  comparisons.append({'id':rec['id'],'maximum_channel_difference':maximum,'differing_channel_values':int(np.count_nonzero(diff))})
  assert maximum<=3,comparisons[-1]
 assert before=={p.name:sha(p)for p in assets.glob('*.png')}
 report.update(comparisons=comparisons,texture_pixel_checks=texture_checks,staged_source_sha256=before,selected_four_layer_RGBA8_bytes=1280*800*4*4,imports_sha256={p.name:sha(p)for p in assets.glob('*.png.import')},interpretation='Up to3/255 source-over rounding difference allowed. Memory figure is texture-byte arithmetic, not device measurement.')
 dump(REVIEW/'godot-import-check.json',report)
 print('BUTTON GODOT: ten full-resolution imports; all27 CPU composites agree within3/255')
if __name__=='__main__':main()
