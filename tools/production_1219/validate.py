from prepare import *
from render import compose
import re

def main():
 checks=[]
 def check(condition,label):
  assert condition,label
  checks.append(label)
 preserved=[]
 paths=list((OLD/'velvet-colors').glob('*.png'))+[OLD/f'VELVET-06{k}.png'for k in 'ABC']+[ROOT/f'art-source/cohesion-2026-12-13/derived/VELVET-06{k}-fabric-mask.png'for k in 'ABC']
 for path in paths:
  rel=path.relative_to(ROOT).as_posix();check(path.read_bytes()==git('show','04f8a10:'+rel),'historical bytes '+rel);preserved.append({'file':rel,'sha256':sha(path)})
 inventory=json.loads((ROOT/'docs/art-review/familiar-phase-ii/prepared-assets.json').read_text())['records'];central=ROOT/'.tools/central-art-repository'
 for row in inventory:
  if not row['asset_id'].startswith(('CINDER','SELENE','NYX')):continue
  check(sha(ROOT/row['output'])==row['sha256'],'inherited derivative '+row['asset_id'])
  check(sha(central/row['source_path'])==row['source_sha256'],'approved original '+row['source_path'])
 csv=__import__('csv')
 for r in csv.DictReader((central/'ART_INVENTORY.csv').open(encoding='utf-8-sig')):
  if r['file'].startswith('approved/Velvet/VELVET-06'):check(sha(central/r['file'])==r['sha256'],'approved Velvet original '+r['file'])
 for k in 'ABC':
  source=np.array(Image.open(OLD/f'VELVET-06{k}.png').convert('RGBA'));native=np.array(Image.open(SOURCE/f'native/{k}-ivory.png').convert('RGBA'))
  masks={role:np.array(Image.open(SOURCE/f'masks/{k}-{role}.png'))for role in ['fabric','metallic','embroidery']}
  alpha=source[:,:,3];total=sum(m.astype(int)for m in masks.values())
  check(all(m.shape==(320,640)and m.dtype==np.uint8 for m in masks.values()),'native numeric masks '+k)
  check(np.all(total[alpha>0]==255)and np.all(total[alpha==0]==0),'complementary partition '+k)
  check(np.array_equal(native[:,:,3],alpha),'native alpha exact '+k)
  keep=masks['fabric']==0;check(np.array_equal(native[keep],source[keep]),'defined protected pigment exact '+k)
  check(np.array_equal(native[masks['metallic']==255],source[masks['metallic']==255]),'full metal cores exact '+k)
  check(np.array_equal(native[masks['embroidery']==255],source[masks['embroidery']==255]),'full botanical cores exact '+k)
  candidate=np.array(Image.open(SOURCE/f'candidates/VELVET-06{k}-ivory-v3.png'))
  old=np.array(Image.open(OLD/f'velvet-colors/VELVET-06{k}-ivory.png'))
  check(np.array_equal(candidate[:,:,3],old[:,:,3]),'projected silhouette/eye holes alpha exact '+k)
  check(np.all(candidate[candidate[:,:,3]==0,:3]==0),'transparent RGB clean '+k)
  check(np.std(native[masks['fabric']>=250,:3].astype(float))>4,'fabric retains value variation '+k)
 manifest=json.loads((REVIEW/'integration-manifest.json').read_text());check(manifest['runtime_allowlist']==[],'no unapproved runtime allowlist')
 scene=json.loads((REVIEW/'velvet-scene-candidate.json').read_text());actual=next(s for s in json.loads(git('show',REV+':content/tales.json'))['scenes']if s['id']=='velvet_mask');check(scene==actual,'all scene data, IDs, anchors, order unchanged')
 for name in ['moth','rose','crescent']:
  option=next(o for o in scene['categories'][0]['options']if o['id']==name)
  for layer in option['layers']:
   for color,path in layer.get('by_color',{}).items():
    if color!='ivory':check((STAGE/'application'/path.removeprefix('res://')).read_bytes()==git('show',REV+':'+path.removeprefix('res://')),'non-ivory current app texture exact '+name+'/'+color)
 cases=json.loads((REVIEW/'compositions.json').read_text())['cases'];check(len(cases)==72,'72 cases present');check(sum(r['color']=='ivory'for r in cases)==12,'all 12 ivory ornament cases')
 for r in cases:
  im=compose(scene,r['silhouette'],r['color'],r['ornament']);check(hashlib.sha256(im.tobytes()).hexdigest()==r['RGBA_sha256'],'RGBA composition '+r['id'])
  if r['color']!='ivory':check(im.tobytes()==compose(scene,r['silhouette'],r['color'],r['ornament'],True).tobytes(),'non-ivory composition unchanged '+r['id'])
  else:
   check(sha(REVIEW/r['file'])==r['sha256'],'native review file '+r['id'])
   for width in [363,533]:check(Image.open(REVIEW/'velvet/mobile'/f'{r["id"]}-{width}.png').size==(width,round(720*width/1280)),'mobile dimensions '+r['id']+'/'+str(width))
 godot=json.loads((REVIEW/'godot-check.json').read_text());check(godot['passed']and len(godot['cases'])==72 and len(godot['exact_imports'])==3,'three exact imports and 72 Godot current-domain cases')
 cinder=json.loads((REVIEW/'cinder-registration.json').read_text());check(len(cinder['resources'])==2,'one shared Cinder quilt and shadow, no duplicate pixels')
 for case in cinder['placements']:
  im=Image.open(ROOT/cinder['background']).convert('RGBA');im.alpha_composite(Image.open(ROOT/case['shadow']),tuple(case['shadow_at']));im.alpha_composite(Image.open(ROOT/cinder['quilt']),tuple(case['quilt_at']))
  check(np.array_equal(np.array(im),np.array(Image.open(ROOT/case['existing_proof']).convert('RGBA'))),'Cinder proof reconstructs '+case['review_label'])
 check(json.loads((REVIEW/'cinder-import-check.json').read_text())['passed'],'Cinder exact Godot imports')
 atelier=json.loads((REVIEW/'atelier-intake.json').read_text());check(len(atelier['dye_mask_paths'])==48,'48 Atelier dye masks retained');check(len(atelier['preserved_personalized_hairstyles'])==10,'ten personal hairstyles retained');check(len(atelier['makeup_eye_mappings'])==7,'seven existing makeup styles with nine-eye mappings');check(len(atelier['missing'])==6,'six genuine replacement blockers listed')
 link_count=0
 for path in REVIEW.rglob('*.md'):
  for link in re.findall(r'\]\(([^)]+)\)',path.read_text(encoding='utf-8')):
   if '://'in link:continue
   check((path.parent/link.split('#')[0]).exists(),'Markdown link '+str(path.relative_to(REVIEW))+': '+link);link_count+=1
 html=(REVIEW/'index.html').read_text(encoding='utf-8')
 for link in re.findall(r'(?:src|href)="([^"]+)"',html):
  if link.startswith('#'):continue
  check((REVIEW/link.split('#')[0]).exists(),'gallery link '+link);link_count+=1
 image_paths=sorted(list(REVIEW.rglob('*.png'))+list(SOURCE.rglob('*.png'))+list((ROOT/'art-source/cinder-registration-v1').glob('*.png')))
 image_hashes={p.relative_to(ROOT).as_posix():sha(p)for p in image_paths}
 image_inventory=[]
 for path in image_paths:
  image=Image.open(path);image_inventory.append({'path':path.relative_to(ROOT).as_posix(),'sha256':sha(path),'frame':list(image.size),'mode':image.mode,'alpha_bbox':list(image.getchannel('A').getbbox())if image.mode=='RGBA'and image.getchannel('A').getbbox()else None,'calculated_base_RGBA_MiB':image.width*image.height*4/1048576,'runtime_allowed':False})
 dump(REVIEW/'image-inventory.json',{'images':image_inventory,'note':'All review/source inputs are excluded from runtime; RGBA estimate is hypothetical full decoding, not measured residency.'})
 check(not git('diff','04f8a10','--name-only','--','assets','content','art-source/cohesion-2026-12-13','art-source/familiar-phase-ii').strip(),'historical production/source trees unchanged')
 if '--rebuild'in sys.argv:
  metadata=[SOURCE/'tracing.json',REVIEW/'integration-manifest.json',REVIEW/'compositions.json',REVIEW/'cinder-registration.json',REVIEW/'engineering-reconciliation.json',REVIEW/'atelier-intake.json']
  before={p.relative_to(ROOT).as_posix():sha(p)for p in metadata}
  for script in ['prepare.py','render.py','support.py','gallery.py']:subprocess.run([sys.executable,str(Path(__file__).with_name(script))],cwd=ROOT,check=True)
  after={p.relative_to(ROOT).as_posix():sha(p)for p in image_paths};check(after==image_hashes,'all new/reused review PNGs byte-identical after full rebuild')
  check(before=={p.relative_to(ROOT).as_posix():sha(p)for p in metadata},'six key metadata files deterministic')
  dump(REVIEW/'reproducibility.json',{'passed':True,'byte_identical_images':len(image_hashes),'metadata_files':before,'image_hashes':image_hashes,'scope':'Full bounded recipes rerun without image generation; engine is not rerun because source bytes are unchanged.'})
 dump(REVIEW/'validation.json',{'passed':True,'count':len(checks),'checks':checks,'preserved_inputs':preserved,'image_hashes':image_hashes,'checked_links':link_count,'scope':'Static/source/registration/rebuild checks plus independently recorded Godot evidence. Not creative approval, GPU or Android acceptance.'})
 print(len(checks),'checks;',len(image_hashes),'review/source PNGs;',link_count,'links.')

if __name__=='__main__':main()
