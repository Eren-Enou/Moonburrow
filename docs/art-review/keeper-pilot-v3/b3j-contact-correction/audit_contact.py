"""Strict aperture regression, including historical failing negative controls."""
import importlib.util
from pathlib import Path
HERE=Path(__file__).resolve().parent
s=importlib.util.spec_from_file_location('b',HERE/'build_correction.py');b=importlib.util.module_from_spec(s);s.loader.exec_module(b)
p=b.p;np=b.np
def main():
 c=p.read(HERE/'catalog.json');old=p.read(b.OLD/'cosmetics-library.json')['cosmetics'];lib=p.read(HERE/'cosmetics-library.json')['cosmetics'];recipes=p.read(HERE/'recipes.json')['records'];checks=0;rows=[]
 def check(value,label):
  nonlocal checks
  checks+=1
  assert value,label
 prior=p.read(b.OLD/'catalog.json')
 for key in ['bases','parts','defaults','random_looks','curated_looks','proportion_looks','palette_looks']:
  check(c.get(key)==prior.get(key),'unchanged '+key)
 for f,d in p.read(HERE/'preservation.json')['sha256'].items():check(p.io.sha(p.ROOT/f)==d,'historical '+f)
 for kind,order in b.ORDERS.items():check(lib[kind]['order']==order and 69<order<70,'behind-eye '+kind)
 for r in recipes:
  eye=r['eye'];kind=r['kind'];style=r['style'];mask=np.array(p.Image.open(p.path(r['output'])))[:,:,3]
  core=np.array(p.Image.open(b.ASSET/'protection'/(eye+'_aperture.png')))>0
  check(not np.any(mask[core]),'entire protected aperture '+style+'/'+eye)
  check(mask.sum()>0,'nonempty '+style+'/'+eye)
  retained=float(mask.sum()/r['pre_guard_alpha_sum'])
  check(retained>.35,'pigment not erased '+style+'/'+eye)
  previous=next(x for x in old[kind]['styles']if x['id']==style)
  oldmask=np.array(p.Image.open(p.path(previous['art_by_eyes'][eye])))[:,:,3]
  intrusion=int(np.count_nonzero(oldmask[core]))
  rows.append({'style':style,'eye':eye,'protected_pixels':int(core.sum()),'corrected_aperture_overlap':int(np.count_nonzero(mask[core])),'historical_aperture_overlap':intrusion,'retained_alpha_fraction':retained})
 for kind in ['liner','shadow','lashes']:
  for style in lib[kind]['styles']:
   check(set(style['art_by_eyes'])==set(p.read(HERE/'contact_geometry.json')['eyes']),'nine variants '+style['id'])
   check(any(x['historical_aperture_overlap']>0 for x in rows if x['style']==style['id']),'negative control detects old '+style['id'])
 check(len(rows)==63,'63 variants')
 p.dump(HERE/'source-audit.json',{'passed':True,'checks':checks,'variants':rows,'negative_control':'Old B3i must overlap the new full aperture for every style; no deep-only threshold or corner trimming. Original eye/head/hair bytes unchanged.'})
 print('B3J SOURCE:',checks,'checks;',sum(x['historical_aperture_overlap']for x in rows),'old overlap pixels; corrected0')
if __name__=='__main__':main()
