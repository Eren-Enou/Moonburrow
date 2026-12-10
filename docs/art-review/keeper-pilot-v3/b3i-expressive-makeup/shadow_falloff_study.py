"""Isolated source-derived pigment falloff study; canonical assets untouched."""
from pathlib import Path
import copy,importlib.util
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('r',HERE/'run_review.py');r=importlib.util.module_from_spec(spec);spec.loader.exec_module(r)
spec=importlib.util.spec_from_file_location('b',HERE/'build_pass.py');b=importlib.util.module_from_spec(spec);spec.loader.exec_module(b)
p=b.p;np=p.np;c=p.read(HERE/'catalog.json');geometry=p.read(HERE.parent/'b3h-cosmetic-refinement/eye_geometry.json')['eyes'];folder=p.ROOT/'.tools/art-work/v3/b3i-falloff';folder.mkdir(exist_ok=True)
def falloff(im,g,soft=False):
 a=np.array(im)
 for side,geo in enumerate(g):
  xx=np.array(geo['x']);gy=np.array(geo['upper'])
  for j,(x,y)in enumerate(zip(xx,gy)):
   u=j/(len(xx)-1)if side==0 else 1-j/(len(xx)-1)
   height=(12*(.9-.3*u))if soft else(36*(.9-.5*u))
   d=np.maximum(0,y-np.arange(1280));weight=np.clip(1-d/height,0,1)**1.2
   a[:,x,3]=np.clip(a[:,x,3]*weight*(1. if soft else 2.),0,255).astype('uint8')
 return p.Image.fromarray(a)
for style in c['cosmetics']['shadow']['styles'][:2]:
 first=copy.deepcopy(style);first['id']=style['id']+'__first';c['cosmetics']['shadow']['styles'].append(first)
 for eye,g in geometry.items():
  file=folder/(style['id']+'__'+eye+'.png');falloff(p.Image.open(p.path(style['art_by_eyes'][eye])).convert('RGBA'),g,style['id']=='shadow_soft_b3h').save(file);style['art_by_eyes'][eye]=p.res(file)
c['selected_looks']=[]
for eye in ['eyes_almond_larger_exp','eyes_round_taller_exp','eyes_dreamy_taller_exp']:
 for id in ['shadow_smoky_b3h__before','shadow_smoky_b3h__first','shadow_smoky_b3h']:
  a=copy.deepcopy(c['comparison_looks'][0]['appearance']);a['parts']['eyes']=eye;a['cosmetics']={'shadow':{'style':id,'amount':1.,'color':[.28,.16,.31,1.]}};c['selected_looks'].append({'name':eye+'/'+id,'appearance':a})
temp=folder/'study.json';p.dump(temp,c)
r.r.godot(p.res(r.OLD/'contract_review.gd'),[HERE/'shadow-falloff-study.png',p.res(temp),'selected_looks',2,3,'eyes'])
