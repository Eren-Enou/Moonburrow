"""Check contacts, artistic change metrics, compatibility and immutable art."""
from pathlib import Path
import importlib.util
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('b',HERE/'build_pass.py');b=importlib.util.module_from_spec(spec);spec.loader.exec_module(b)
p=b.p;np=p.np;checks=[]
def check(ok,label):checks.append({'check':label,'passed':bool(ok)})
def main():
 c=p.read(HERE/'catalog.json');old=p.read(b.PREVIOUS/'catalog.json');lib=p.read(HERE/'cosmetics-library.json')['cosmetics'];geometry=p.read(HERE.parent/'b3h-cosmetic-refinement/eye_geometry.json')['eyes'];contacts=[];changes=[]
 for file,digest in p.read(HERE/'preservation.json')['sha256'].items():check(p.io.sha(p.ROOT/file)==digest,'preserved '+file)
 for key in ['bases','parts','default_appearance','hair_patterns','slots']:check(c[key]==old[key],'unchanged '+key)
 for key in ['curated_looks','random_looks','proportion_looks']:check(c[key]==old[key],'unchanged appearance recipes '+key)
 for kind in ['blush','lipstick']:check(lib[kind]==old['cosmetics'][kind],'unchanged '+kind+' source/material contract')
 for kind in lib:check([s['id']for s in lib[kind]['styles']]==[s['id']for s in old['cosmetics'][kind]['styles']],'same style IDs '+kind)
 for e in p.read(HERE/'manifest.json')['files']:
  im=p.Image.open(p.path(e['file'])).convert('RGBA');a=np.asarray(im)
  check(im.size==(1024,1280)and p.io.sha(p.path(e['file']))==e['sha256'],'frame/hash '+e['file'])
  if '/b3i-makeup/'in e['file']:
   v=a[:,:,:3][a[:,:,3]>10];check(np.all(v.max(axis=1)==v.min(axis=1)),'grayscale '+e['file'])
 for kind in ['liner','shadow','lashes']:
  for s in lib[kind]['styles']:
   original=next(x for x in old['cosmetics'][kind]['styles']if x['id']==s['id'])
   check(set(s['art_by_eyes'])==set(geometry),'all nine fits '+s['id'])
   for eye,path in s['art_by_eyes'].items():
    a=np.asarray(p.Image.open(p.path(path)).convert('RGBA'));prior=np.asarray(p.Image.open(p.path(original['art_by_eyes'][eye])).convert('RGBA'))
    alpha=a[:,:,3];prior_alpha=prior[:,:,3];ys,xs=np.where(alpha>12);oy,ox=np.where(prior_alpha>12)
    changes.append({'style':s['id'],'eye':eye,'alpha_area_ratio':float(alpha.sum()/prior_alpha.sum()),'height_before_after':[int(oy.max()-oy.min()+1),int(ys.max()-ys.min()+1)],'width_before_after':[int(ox.max()-ox.min()+1),int(xs.max()-xs.min()+1)]})
    check(xs.min()>=210 and xs.max()<814 and ys.min()>=420 and ys.max()<660,'complete review crop '+s['id']+'/'+eye)
    if s['id']=='liner_classic_b3h':check(np.array_equal(a,prior),'classic source unchanged '+eye)
    if s['id']=='lashes_wispy_b3h':check(np.array_equal(alpha,prior_alpha),'wispy alpha/silhouette unchanged '+eye)
    for side,g in enumerate(geometry[eye]):
     xx=np.array(g['x']);upper=np.array(g['upper']);opening=np.array(g['opening_upper']);lower=np.array(g['lower']);trim=max(3,int(len(xx)*.07));roots=[];deep=0
     for j in range(trim,len(xx)-trim):
      visible=np.where(alpha[:,xx[j]]>12)[0]
      if len(visible):roots.append(float(visible.max()-upper[j]))
      y0=max(0,int(np.ceil(opening[j]+3)));y1=min(1280,int(np.floor(lower[j]-2)))
      if y1>=y0:deep+=int(np.count_nonzero(alpha[y0:y1+1,xx[j]]>12))
     contacts.append({'style':s['id'],'eye':eye,'side':side,'deep_opening_pixels':deep,'coverage':len(roots)/(len(xx)-2*trim),'root_offsets':[min(roots),max(roots)]if roots else[]})
     check(deep==0,'no deep eye intrusion '+s['id']+'/'+eye+'/'+str(side))
     if kind!='shadow':check(bool(roots)and max(abs(v)for v in roots)<4 and len(roots)/(len(xx)-2*trim)>.9,'attached roots '+s['id']+'/'+eye+'/'+str(side))
 failures=[x['check']for x in checks if not x['passed']]
 p.dump(HERE/'audit.json',{'passed':not failures,'checks':len(checks),'failures':failures,'contacts':contacts,'change_metrics':changes,'scope':'Numerical preservation/contact/geometry and area metrics, not a beauty score or physical-device validation.'})
 print('B3i audit:',len(checks),'checks;',len(contacts),'contacts;',len(failures),'failures',failures[:8]);assert not failures
if __name__=='__main__':main()
