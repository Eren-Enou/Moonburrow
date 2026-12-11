"""Preservation, material, clearance and actual artifact checks."""
from build_foods import *
import io
from PIL import ImageCms
def main():
 checks=0
 def check(value,label):
  nonlocal checks
  checks+=1;assert value,label
 for p,digest in json.loads((REVIEW/'protected-phase-i.json').read_text())['sha256'].items():check(sha(ROOT/p)==digest,'Phase I '+p)
 facts=json.loads((REVIEW/'established-recipes.json').read_text())
 for r in facts['recipes']:check(sha(SRC/'existing-items'/Path(r['art']).name)==r['source_art_sha256'],'item identity '+r['id'])
 records=json.loads((EDIT/'food-recipes.json').read_text())['records'];assets=[];yy,xx=np.indices((800,1280));table=json.loads((ROOT/'art-source/button_table/derived/coordinate-system.json').read_text());surface=np.zeros((800,1280),np.uint8);cv2.fillPoly(surface,[np.array(table['tabletop_polygon'])],255)
 for r in records:
  p=ROOT/r['output'];im=Image.open(p);a=np.array(im);check(im.size==(1280,800)and im.mode=='RGBA',r['recipe']+' full RGBA frame');check(p.read_bytes()[24:26]==bytes([8,6]),'RGBA8');check('sRGB'in ImageCms.getProfileDescription(ImageCms.ImageCmsProfile(io.BytesIO(im.info['icc_profile']))),'sRGB')
  check(np.count_nonzero(a[:,:,3]==0)>1_000_000,'true transparent surround');check(not np.any(a[a[:,:,3]==0,:3]),'clean transparent RGB');check(p.stat().st_size<1_000_000,'practical PNG size')
  pigment=Image.open(EDIT/r['recipe']/'pigment.png').convert('RGBA');contact=Image.open(EDIT/r['recipe']/'contact-shadow.png').convert('RGBA');check(np.array_equal(np.array(Image.alpha_composite(contact,pigment)),a),'component recomposition')
  sh=np.array(contact);visible=sh[:,:,3]>0;check(np.ptp(sh[visible,:3],axis=1).max()<=10,'neutral shadow');check(not np.any((a[:,:,3]>8)&(surface==0)),'entire treat on table')
  for n in ['tea_wildflower','tea_mismatched','tea_celestial','centre_lantern','centre_flowers','centre_fallen_star']:
   old=np.array(Image.open(ROOT/'art-source/button_table/derived'/n/'pigment.png'))[:,:,3]>8;check(not np.any(old&(a[:,:,3]>8)),r['recipe']+' clearance '+n)
  check(not np.any(a[565:,:,3]),'cushion/floor clear');check(sha(ROOT/r['source'])==r['source_sha256'],'source unchanged')
  nz=a[:,:,3]>8;y,x=np.where(nz);assets.append({'recipe':r['recipe'],'file':p.relative_to(ROOT).as_posix(),'frame':list(im.size),'bytes':p.stat().st_size,'sha256':sha(p),'bbox':[int(x.min()),int(y.min()),int(x.max()+1),int(y.max()+1)],'order':25,'status':'development candidate; artistic approval pending'})
 for r in json.loads((EDIT/'narrative-recipes.json').read_text())['records']:
  p=ROOT/r['output'];im=Image.open(p);check(im.size==(1200,800)and im.mode=='RGBA','narrative frame');check(np.all(np.array(im)[:,:,3]==255),'opaque narrative concept');check(sha(ROOT/r['source'])==r['source_sha256'],'narrative source preserved');assets.append({'id':r['id'],'file':r['output'],'frame':list(im.size),'bytes':p.stat().st_size,'sha256':sha(p),'status':'optional concept; placement pending'})
 tea=json.loads((EDIT/'dreamcap_tea/recipe.json').read_text());check(sha(ROOT/tea['source'])==tea['source_sha256'],'tea source unchanged')
 for r in tea['variants']:
  p=ROOT/r['output'];im=Image.open(p);a=np.array(im);check(im.size==(1280,800)and im.mode=='RGBA','tea full frame');check(p.read_bytes()[24:26]==bytes([8,6]),'tea RGBA8');check(sha(p)==r['sha256'],'tea hash')
  check('sRGB'in ImageCms.getProfileDescription(ImageCms.ImageCmsProfile(io.BytesIO(im.info['icc_profile']))),'tea sRGB');check(not np.any(a[a[:,:,3]==0,:3]),'tea transparent RGB clean')
  name=r['tea'][4:];masks=[np.array(Image.open(EDIT/'dreamcap_tea'/(name+'-'+str(i)+'-mask.png')))for i in range(2)];check(np.array_equal(np.maximum(*masks),a[:,:,3]),'fill exactly confined to two saved mouth masks')
  for i,(cx,cy,rx,ry)in enumerate(r['mouths_cx_cy_rx_ry']):
   mask=masks[i]>0;check(np.count_nonzero(mask)>300,'liquid visible in cup '+str(i));check(not np.any(mask&(((xx-cx)/(rx+1))**2+((yy-cy)/(ry+1))**2>1)),'mouth bounds')
  old=np.array(Image.open(ROOT/'art-source/button_table/derived'/r['tea']/'pigment.png'));check(np.all(old[a[:,:,3]>0,3]>240),'liquid lies entirely inside opaque porcelain interior')
  check(np.array_equal(np.array(Image.open(EDIT/'dreamcap_tea'/(name+'-pigment.png'))),a),'editable tea pigment matches');check(not np.any(np.array(Image.open(EDIT/'dreamcap_tea'/(name+'-contact-shadow.png')))),'no redundant table shadow')
  assets.append({'recipe':'dreamcap_tea','tea':r['tea'],'file':r['output'],'frame':[1280,800],'bytes':p.stat().st_size,'sha256':sha(p),'order':25,'status':'approved representation; resulting pixels pending artistic review'})
 render=json.loads((REVIEW/'render-manifest.json').read_text());check(render['rendered']==108,'complete 4x27 Cartesian product');check(len({(r['recipe'],r['cloth'],r['tea'],r['centre'])for r in render['records']})==108,'unique combinations')
 for r in render['records']:
  check(sha(REVIEW/r['path'])==r['file_sha256'],'full render '+str(r['id']));check(Image.open(REVIEW/r['path']).size==(1280,800),'full render size')
  for p in r['previews']:check(sha(REVIEW/p['path'])==p['sha256']and list(Image.open(REVIEW/p['path']).size)==list(p['frame']),'preview')
 for p in (SRC/'generated').glob('*.json'):
  receipt=json.loads(p.read_text());check(sha(p.with_suffix('.png'))==receipt['source_sha256'],'generated original '+p.stem)
 dump(REVIEW/'validation.json',{'passed':True,'checks':checks,'rendered_gatherings':render['rendered'],'full_system_expected':108,'missing':[],'assets':assets,'scope':'Source/component/spatial/desktop artifact checks; no Android/human/final-release approval.'})
 print('BUTTON SUPPORT:',checks,'checks pass;',render['rendered'],'gatherings actually rendered')
if __name__=='__main__':main()
