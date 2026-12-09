"""Validate real pigment contact, preservation and complete variant coverage."""
from pathlib import Path
import importlib.util
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('b',HERE/'build_styles.py');b=importlib.util.module_from_spec(spec);spec.loader.exec_module(b)
p=b.p;np=p.np
def main():
 c=p.read(HERE/'catalog.json');g=p.read(HERE.parent/'eye_geometry.json')['eyes'];checks=[];metrics=[]
 def check(ok,label):
  checks.append({'check':label,'passed':bool(ok)})
 for name,digest in p.read(HERE/'preservation.json')['sha256'].items():check(b.fit.sha(p.ROOT/name)==digest,'preserved '+name)
 for e in p.read(HERE/'manifest.json')['files']:
  file=p.path(e['file']);im=p.Image.open(file).convert('RGBA');a=np.array(im)
  check(im.size==(1024,1280)and b.fit.sha(file)==e['sha256'],'frame/hash '+e['file'])
  if '/b3h-cosmetics/styles/'in e['file']:
   vis=a[:,:,3]>10;check(np.all(a[:,:,:3][vis].max(axis=1)==a[:,:,:3][vis].min(axis=1)),'grayscale '+e['file'])
   check(not np.any(a[0,:,3])and not np.any(a[-1,:,3])and not np.any(a[:,0,3])and not np.any(a[:,-1,3]),'no frame clipping '+e['file'])
 for kind in ['liner','shadow','lashes']:
  for style in c['cosmetics'][kind]['styles']:
   check(set(style['art_by_eyes'])==set(g),'complete eye coverage '+style['id'])
   for eye,path in style['art_by_eyes'].items():
    a=np.array(p.Image.open(p.path(path)))[:,:,3]
    for side,geo in enumerate(g[eye]):
     xx=np.array(geo['x']);upper=np.array(geo['upper']);opening=np.array(geo['opening_upper']);lower=np.array(geo['lower']);trim=max(3,int(len(xx)*.07));deep=0;roots=[]
     for j in range(trim,len(xx)-trim):
      visible=np.where(a[:,xx[j]]>12)[0]
      if len(visible):roots.append(float(visible.max()-upper[j]))
      y0=max(0,int(np.ceil(opening[j]+3)));y1=min(1280,int(np.floor(lower[j]-2)))
      if y1>=y0:deep+=int(np.count_nonzero(a[y0:y1+1,xx[j]]>12))
     metrics.append({'style':style['id'],'eye':eye,'side':side,'deep_opening_pixels':deep,'root_offset_range':[min(roots),max(roots)]if roots else[],'coverage':len(roots)/(len(xx)-2*trim)})
     check(deep==0,'no deep opening intrusion '+style['id']+'/'+eye+'/'+str(side))
     if kind!='shadow':check(bool(roots)and max(abs(x)for x in roots)<4 and len(roots)/(len(xx)-2*trim)>.90,'root contact '+style['id']+'/'+eye+'/'+str(side))
 # Proportion recipes are immutable, and no original part disappears.
 old=p.read(HERE.parent/'polish/catalog.json');check(c['parts']==old['parts'],'all existing part definitions retained');check(c['bases']==old['bases'],'all existing head/anchor definitions retained');check(c['default_appearance']==old['default_appearance'],'default retained')
 check(len(c['random_looks'])==24,'all 24 random draws retained')
 lip_metrics=[]
 for recipe in p.read(HERE/'lip-mask-recipes.json')['records']:
  old_im=p.Image.open(p.path(recipe['source'])).convert('RGBA');new_im=p.Image.open(p.path(recipe['output'])).convert('RGBA')
  old_a=np.array(old_im)[:,:,3];new_a=np.array(new_im)[:,:,3]
  maximum=np.asarray(old_im.getchannel('A').filter(p.ImageFilter.MaxFilter(5)))
  check(np.all(new_a>=old_a),'original lip coverage retained '+recipe['mouth'])
  check(np.all(new_a<=maximum),'new pigment confined to source-derived <=2px neighborhood '+recipe['mouth'])
  check(old_im.getchannel('A').getbbox()==new_im.getchannel('A').getbbox(),'mouth bounds unchanged '+recipe['mouth'])
  lip_metrics.append({'mouth':recipe['mouth'],'coverage_pixels_increased':int(np.count_nonzero(new_a>old_a)),'original_file_unchanged':b.fit.sha(p.path(recipe['source']))==recipe['sha256']})
 failures=[x['check']for x in checks if not x['passed']]
 p.dump(HERE/'audit.json',{'passed':not failures,'checks':len(checks),'failures':failures,'contact_metrics':metrics,'lip_mask_metrics':lip_metrics,'source_layers':len(p.read(HERE/'manifest.json')['files']),'scope':'Numerical source/geometry preservation. Inspect full unfiltered artwork separately; not artistic approval.'})
 print('B3H STYLE AUDIT:',len(checks),'checks;',len(metrics),'contact pairs;',len(failures),'failures',failures[:6]);assert not failures
if __name__=='__main__':main()
