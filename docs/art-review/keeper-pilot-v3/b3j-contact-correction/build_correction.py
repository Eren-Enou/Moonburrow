"""Re-register existing cosmetics to exterior lids; restore natural eye occlusion."""
from pathlib import Path
import copy,importlib.util,subprocess
HERE=Path(__file__).resolve().parent;OLD=HERE.parent/'b3i-expressive-makeup'
spec=importlib.util.spec_from_file_location('b',OLD/'build_pass.py');b=importlib.util.module_from_spec(spec);spec.loader.exec_module(b)
spec=importlib.util.spec_from_file_location('m',HERE/'measure_contact.py');m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
p=b.p;np=p.np;Image=p.Image;ASSET=p.ROOT/'assets/keepers/pilot-v3/b3j-contact'
from PIL import ImageDraw
ORDERS={'shadow':69.2,'liner':69.4,'lashes':69.6}
DESIGNS=[('liner','liner_classic_b3h','assets/keepers/pilot-v3/b3h-cosmetics/styles/source/classic.png',.15,.995,.80),
 ('liner','liner_dramatic_b3h','assets/keepers/pilot-v3/b3i-makeup/source/dramatic.png',.43,.995,.85),
 ('liner','liner_gothic_b3h','assets/keepers/pilot-v3/b3i-makeup/source/gothic.png',.39,.995,.90),
 ('shadow','shadow_smoky_b3h','assets/keepers/pilot-v3/b3i-makeup/source/smoky.png',.10,.99,.45),
 ('shadow','shadow_soft_b3h','assets/keepers/pilot-v3/b3h-cosmetics/styles/source/soft.png',.025,.975,.84),
 ('lashes','lashes_wispy_b3h','assets/keepers/pilot-v3/b3h-cosmetics/styles/source/wispy.png',.13,.995,.80),
 ('lashes','lashes_dramatic_b3h','assets/keepers/pilot-v3/b3i-makeup/source/fan-final.png',.16,.995,.88)]
def snapshot():
 files=[x for x in(p.ROOT/'assets/keepers/pilot-v3').rglob('*')if x.is_file()and ASSET not in x.parents]
 files.extend(x for x in HERE.parent.rglob('*')if x.is_file()and HERE not in x.parents and x.suffix in ['.json','.gd','.py','.png'])
 return{x.relative_to(p.ROOT).as_posix():p.io.sha(x)for x in files}
def aperture(part,side,geometry):
 """Separate raw-paint protection; includes warm whites and opaque upper iris.

 The earlier bright-white/lower-iris hull missed pupil/top-iris paint. Never
 use this aperture to search DOWN for ink; exterior contact is independent.
 """
 fixed,iris=m.eye_paint(part,side);rgb=fixed[:,:,:3].astype(float)/255;a=fixed[:,:,3]/255
 warm_white=(rgb.min(axis=2)>.40)&(np.ptp(rgb,axis=2)<.45)
 upper_iris=(rgb[:,:,2]>=rgb[:,:,0]*.86)&(rgb[:,:,1]>=rgb[:,:,0]*.75)&(rgb.mean(axis=2)>.18)
 seed=((warm_white|upper_iris)&(a>.20))|(iris[:,:,3]>20)
 # Natural lash tips can also contain gray pixels. They are exterior ink,
 # never aperture: discard seeds above the separately measured upper root.
 contact=b.b.fit.extrapolate(np.arange(1024),np.array(geometry['x']),np.array(geometry['upper']))
 seed &= np.arange(1280)[:,None]>=contact[None,:]
 # Fill pupil/texture holes with a source-color hull, now including upper
 # iris pixels, plus a conservative below-exterior-lid body shield.
 spec=importlib.util.spec_from_file_location('hull',HERE.parent/'b3h-cosmetic-refinement/inspect_geometry.py');h=importlib.util.module_from_spec(spec);spec.loader.exec_module(h)
 raw=h.opening_hull(seed)
 im=Image.fromarray((raw*255).astype('uint8'));d=ImageDraw.Draw(im)
 xx=geometry['x'];top=geometry['upper'];lower=geometry['lower']
 d.polygon(list(zip(xx,top))+list(zip(xx[::-1],np.array(lower)[::-1]+2)),fill=255)
 return np.asarray(im)>0,seed
def main():
 before=snapshot();c=p.read(OLD/'catalog.json');previous=p.read(OLD/'cosmetics-library.json')['cosmetics'];geometry=p.read(HERE/'contact_geometry.json')['eyes'];parts={x['id']:x for x in c['parts']}
 c['cosmetics']=copy.deepcopy(previous)
 p.io.ASSET=ASSET;p.io.PREP=p.ROOT/'.tools/art-work/v3/b3j';p.io.FILES={};p.io.COMMANDS=[]
 common=Path(subprocess.check_output(['git','rev-parse','--path-format=absolute','--git-common-dir'],cwd=p.ROOT,text=True).strip());p.io.GODOT=common.parent/'.tools/godot/Godot_v4.5.2-stable_win64_console.exe'
 apertures={};guards={};protection_records=[]
 for eye,g in geometry.items():
  full=np.zeros((1280,1024),bool);seed=np.zeros_like(full)
  for side in [0,1]:ap,sp=aperture(parts[eye],side,g[side]);full|=ap;seed|=sp
  apertures[eye]=full
  # Keep actual opening/corner pixels clear even after 512-side resampling.
  core=Image.fromarray((full*255).astype('uint8'));expanded=core.filter(p.ImageFilter.MaxFilter(3))
  soft=np.maximum(np.asarray(expanded),np.asarray(expanded.filter(p.ImageFilter.GaussianBlur(.5))))/255
  guards[eye]=soft
  folder=ASSET/'protection';folder.mkdir(parents=True,exist_ok=True);file=folder/(eye+'_aperture.png');core.save(file)
  seedfile=folder/(eye+'_raw_paint_seed.png');Image.fromarray((seed*255).astype('uint8')).save(seedfile)
  protection_records.append({'eye':eye,'aperture':p.res(file),'sha256':p.io.sha(file),'raw_seed':p.res(seedfile),'guard':'1source-pixel dilation plus .5px outside feather; core fully protected; no corner/body trimming; preserved eye ink occludes root overlap'})
 recipes=[]
 for kind,id,path,lo,hi,vertical in DESIGNS:
  source=p.ROOT/path;im=Image.open(source).convert('RGBA')
  if id=='shadow_smoky_b3h':
   a=np.array(im).astype(float)/255;lum=.299*a[:,:,0]+.587*a[:,:,1]+.114*a[:,:,2];a[:,:,3]*=np.clip((.60-lum)/.48,.35,.80);im=Image.fromarray(np.clip(a*255,0,255).astype('uint8'))
  style=next(x for x in c['cosmetics'][kind]['styles']if x['id']==id);c['cosmetics'][kind]['order']=ORDERS[kind]
  for eye,g in geometry.items():
   fitted,detail=b.b.fit_paint(im,g,kind,lo,hi,vertical)
   if kind=='shadow':fitted=b.connected_shadow(fitted,g,id=='shadow_soft_b3h')
   if kind=='lashes':fitted=b.root_value(fitted,g)
   a=np.array(fitted);pre_guard=float(a[:,:,3].sum());a[:,:,3]=(a[:,:,3]*(1-guards[eye])).astype('uint8');a[a[:,:,3]==0,:3]=0
   layer=p.layer(Image.fromarray(a),kind,id+'__'+eye,ORDERS[kind],'',prompt='reuse-existing-source')
   style['art_by_eyes'][eye]=layer['art'];recipes.append({'style':id,'kind':kind,'eye':eye,'source':p.res(source),'source_sha256':p.io.sha(source),'output':layer['art'],'body_fractions':[lo,hi],'vertical_factor':vertical,'fit':detail,'order':ORDERS[kind],'aperture_protected_pixels':int(apertures[eye].sum()),'pre_guard_alpha_sum':pre_guard})
  style['art']=style['art_by_eyes']['eyes_almond_larger_exp']
 library=copy.deepcopy(c['cosmetics'])
 for kind in ['liner','shadow','lashes']:
  for style in previous[kind]['styles']:c['cosmetics'][kind]['styles'].append({**copy.deepcopy(style),'id':style['id']+'__before'})
 # Before styles require their former layer order for an honest comparison.
 # The isolated adapter supplies that only for aliases; export has no aliases.
 c['review_before_orders']={'liner':72.,'shadow':71.5,'lashes':73.}
 off=copy.deepcopy(c['curated_off_looks'][1]['appearance']);off['base']=p.BASES[0];off['parts']['eyes']='eyes_almond_larger_exp'
 def appearance(eye,kind=None,id=None,amount=1.,color=None):
  a=copy.deepcopy(off);a['parts']['eyes']=eye
  if kind:a['cosmetics']={kind:{'style':id,'amount':amount,'color':color or library[kind]['default_color']}}
  return a
 c['contact_looks']=[];c['style_looks']=[]
 for kind in ['liner','shadow','lashes']:
  for style in library[kind]['styles']:
   for eye in geometry:
    for label,id,amount in [('Off',style['id'],0.),('B3i before',style['id']+'__before',1.),('B3j corrected',style['id'],1.)]:c['contact_looks'].append({'name':style['id']+'/'+eye+'/'+label,'appearance':appearance(eye,kind,id,amount)})
    for amount in [0,.35,.65,1.]:c['style_looks'].append({'name':style['id']+'/'+eye+'/'+str(amount),'appearance':appearance(eye,kind,style['id'],amount)})
 c['accent_looks']=[]
 for eye in geometry:
  for kind,id in [('liner','liner_dramatic_b3h'),('shadow','shadow_smoky_b3h'),('lashes','lashes_dramatic_b3h'),('lashes','lashes_wispy_b3h')]:
   for label,choice in [('B3i before',id+'__before'),('B3j corrected',id)]:c['accent_looks'].append({'name':eye+'/'+kind+'/'+id+'/'+label,'appearance':appearance(eye,kind,choice,.85,[.10,.65,.50,1.])})
 c['mobile_looks']=[]
 for kind in ['liner','shadow','lashes']:
  for style in library[kind]['styles']:
   for label,id,amount in [('Off',style['id'],0.),('B3i',style['id']+'__before',.85),('B3j',style['id'],.85)]:c['mobile_looks'].append({'name':style['id']+'/'+label,'appearance':appearance('eyes_almond_larger_exp',kind,id,amount)})
 # Existing source appearances/skin swatches stay exactly the same.
 c['review_looks']=copy.deepcopy(c['curated_looks']);c['manifest']=p.res(HERE/'manifest.json');c['provenance']='b3j-contact-occlusion-correction'
 p.dump(HERE/'catalog.json',c);p.dump(HERE/'cosmetics-library.json',{'cosmetics':library})
 entries=copy.deepcopy(p.read(OLD/'manifest.json')['files'])
 for e in p.io.FILES.values():e.update(version='b3j-contact-correction',source='Existing original paint re-registered to exterior lid; aperture protection; cosmetic order behind preserved eye ink');entries.append(e)
 p.dump(HERE/'manifest.json',{'files':entries});p.dump(HERE/'recipes.json',{'records':recipes,'protection':protection_records,'orders':ORDERS,'unchanged_eye_orders':{'skin':69,'fixed_ink_sclera_pupil':70,'iris':71},'new_saved_fields':False})
 assert before==snapshot(),'Prior source/review changed';p.dump(HERE/'preservation.json',{'passed':True,'files':len(before),'sha256':before})
 print('B3j:',len(recipes),'corrected masks;',len(before),'historical files preserved')
if __name__=='__main__':main()
