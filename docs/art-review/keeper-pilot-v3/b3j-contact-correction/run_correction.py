"""Frozen-input import, source audit, real compositor tests and review sheets."""
from pathlib import Path
import copy,importlib.util,subprocess,re
HERE=Path(__file__).resolve().parent
s=importlib.util.spec_from_file_location('b',HERE/'build_correction.py');b=importlib.util.module_from_spec(s);s.loader.exec_module(b)
s=importlib.util.spec_from_file_location('r',b.OLD/'run_review.py');r=importlib.util.module_from_spec(s);s.loader.exec_module(r)
p=b.p
def hashes():
 files=[p.path(x['file'])for x in p.read(HERE/'manifest.json')['files']]
 files+=list(b.ASSET.rglob('*.png.import'))+list((b.ASSET/'protection').glob('*.png'))
 files+=[HERE/x for x in ['catalog.json','cosmetics-library.json','manifest.json','contact_review.gd','occlusion_test.gd','build_correction.py','measure_contact.py','audit_contact.py','run_correction.py','contact_geometry.json','recipes.json']]
 files+=[p.ROOT/'tools/keeper_review_raster.gd',HERE.parent/'b3f-production/mask_review.gd',HERE.parent/'b3h-cosmetic-refinement/styles/contract_review.gd']
 return{x.relative_to(p.ROOT).as_posix():p.io.sha(x)for x in files}
def main():
 p.dump(HERE/'checks.json',{'passed':False,'stage':'running'})
 godot=r.r.r.r.GODOT
 for step in range(2):
  result=subprocess.run([str(godot),'--headless','--audio-driver','Dummy','--path',str(p.ROOT),'--editor','--import'],cwd=p.ROOT,capture_output=True,text=True,timeout=300)
  assert result.returncode==0 and 'SCRIPT ERROR'not in result.stdout+result.stderr,(result.stdout+result.stderr)[-5000:]
  if step==0:
   for file in b.ASSET.rglob('*.png.import'):
    text=file.read_text(encoding='utf-8');updated=text
    for key,value in [('compress/mode','0'),('mipmaps/generate','false'),('process/size_limit','512'),('detect_3d/compress_to','0')]:updated=re.sub('^'+re.escape(key)+'=.*$',key+'='+value,updated,flags=re.M)
    if updated!=text:file.write_text(updated,encoding='utf-8',newline='\n')
 before=hashes()
 subprocess.run(['python',str(HERE/'audit_contact.py')],cwd=p.ROOT,check=True)
 outcomes=r.r.godot('res://tests/keeper_component_pack_test.gd',[p.res(HERE/'catalog.json')])
 outcomes+=r.r.godot(p.res(HERE.parent/'b3h-cosmetic-refinement/styles/contract_test.gd'),[p.res(HERE/'catalog.json')])
 outcomes+=r.r.godot(p.res(HERE/'occlusion_test.gd'),[p.res(HERE/'catalog.json'),HERE/'occlusion-checks.json'])
 c=p.read(HERE/'catalog.json');temp=p.ROOT/'.tools/art-work/v3/b3j-render.json'
 def capture(looks,name,scale,cols,mode,imported=False):
  view=copy.deepcopy(c);view['selected_looks']=looks;p.dump(temp,view)
  outcomes.extend(r.r.godot(p.res(HERE/'contact_review.gd'),[HERE/(name+'.png'),p.res(temp),'selected_looks',scale,cols,mode]+(['imported']if imported else[])))
 for kind in ['liner','shadow','lashes']:
  for style in p.read(HERE/'cosmetics-library.json')['cosmetics'][kind]['styles']:
   capture([x for x in c['contact_looks']if x['name'].startswith(style['id']+'/')],'contact-'+style['id'],2,3,'eyes')
 for kind in ['liner','shadow','lashes']:
  capture([x for x in c['accent_looks']if x['appearance']['cosmetics'].get(kind)],'accents-'+kind,2,2,'eyes')
 capture([x for x in c['contact_looks']if x['appearance']['parts']['eyes']=='eyes_almond_larger_exp'],'preferred-before-after',2,3,'eyes')
 capture(c['mobile_looks'],'mobile-imported',1,3,'full',True)
 capture(c['curated_looks'],'curated-faces',2,4,'face')
 capture(c['curated_looks'],'curated-imported',1,4,'full',True)
 capture(c['random_looks'],'unfiltered-faces',2,4,'face')
 capture(c['complexion_looks'],'complexions',1,4,'eyes')
 # Small labelled presentation, derived only from the actual Godot render.
 from PIL import ImageDraw,ImageFont
 im=p.Image.open(HERE/'preferred-before-after.png');im.thumbnail((1140,1120))
 sheet=p.Image.new('RGB',(im.width,im.height+42),'#211a29');sheet.paste(im,(0,42))
 draw=ImageDraw.Draw(sheet);font=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',19)
 for x,label in [(12,'MAKEUP OFF'),(im.width//3+12,'B3i BEFORE'),(im.width*2//3+12,'B3j CORRECTED')]:draw.text((x,10),label,font=font,fill='white')
 sheet.save(HERE/'comparison-small.png')
 after=hashes();changed=[x for x,d in before.items()if after.get(x)!=d]
 p.dump(HERE/'checks.json',{'passed':not changed,'outcomes':outcomes,'input_sha256':before,'inputs_unchanged_during_run':not changed,'changed_inputs':changed,'scope':'Shared CPU composition, existing app-contract adapter, source and imported textures. No app/GPU/Android acceptance.'})
 assert not changed,changed
 print('B3J CAPTURE complete; frozen inputs',len(before))
if __name__=='__main__':main()
