"""Bounded B3i cosmetics-only refinement. All B3h files remain immutable."""
from pathlib import Path
import copy,importlib.util,subprocess
HERE=Path(__file__).resolve().parent;PREVIOUS=HERE.parent/'b3h-cosmetic-refinement/styles'
spec=importlib.util.spec_from_file_location('b',PREVIOUS/'build_styles.py');b=importlib.util.module_from_spec(spec);spec.loader.exec_module(b)
p=b.p;np=p.np;Image=p.Image;ASSET=p.ROOT/'assets/keepers/pilot-v3/b3i-makeup'
DESIGNS=[('dramatic','liner','liner_dramatic_b3h',.43,.995,.85),('gothic','liner','liner_gothic_b3h',.39,.995,.90),('smoky','shadow','shadow_smoky_b3h',.10,.99,.45),('fan-final','lashes','lashes_dramatic_b3h',.16,.995,.88)]
def connected_shadow(im,geometry,soft=False):
 """Carry generated pigment down to the lid instead of leaving a floating blob.

 Retain the painted upper silhouette; source-derived cumulative coverage only
 fills toward the measured contact, then softens/clips above the opening.
 """
 a=np.array(im);coverage=a[:,:,3].copy()
 for geo in geometry:
  for x,y in zip(geo['x'],geo['upper']):
   end=int(np.floor(y))-2
   coverage[:end+1,x]=np.maximum.accumulate(coverage[:end+1,x])
 coverage=np.asarray(Image.fromarray(coverage).filter(p.ImageFilter.GaussianBlur(2.5))).astype(float)
 for geo in geometry:
  for x,y in zip(geo['x'],geo['upper']):coverage[:,x]*=np.clip((y-np.arange(1280))/2.,0,1)
 if not soft:
  # A distance falloff makes the selected outer pigment strongest near the
  # lash line and feather upward, instead of displaying a detached dark peak.
  # Only the source-derived field is attenuated; no new face/eye is drawn.
  for side,geo in enumerate(geometry):
   xx=geo['x']
   for j,(x,y)in enumerate(zip(xx,geo['upper'])):
    u=j/(len(xx)-1)if side==0 else 1-j/(len(xx)-1)
    height=36*(.9-.5*u);d=np.maximum(0,y-np.arange(1280))
    coverage[:,x]*=2.*np.clip(1-d/height,0,1)**1.2
 a[:,:,3]=np.clip(coverage*(.65 if soft else 1.),0,255).astype('uint8')
 # Blur creates coverage beyond the original RGB support. Keep that pigment
 # neutral gray too, rather than revealing black transparent-border pixels.
 a[:,:,:3]=127
 return Image.fromarray(a)
def snapshot():
 files=[x for x in(p.ROOT/'assets/keepers/pilot-v3').rglob('*')if x.is_file()and ASSET not in x.parents]
 files.extend(x for x in HERE.parent.rglob('*')if x.is_file()and HERE not in x.parents and x.suffix in ['.json','.gd','.py','.png'])
 return{x.relative_to(p.ROOT).as_posix():p.io.sha(x)for x in files}
def root_value(im,geometry):
 """Retain original alpha; darken only the attached lash-root value field."""
 a=np.array(im)
 for geo in geometry:
  for x,y in zip(geo['x'],geo['upper']):
   d=np.clip((y-np.arange(1280))/3.,0,1);v=(.10+.40*d)*255
   a[:,x,:3]=np.minimum(a[:,x,:3],v[:,None]).astype('uint8')
 return Image.fromarray(a)
def main():
 before=snapshot();c=p.read(PREVIOUS/'catalog.json');old=copy.deepcopy(c);eyes=p.read(HERE.parent/'b3h-cosmetic-refinement/eye_geometry.json')['eyes']
 p.io.ASSET=ASSET;p.io.PREP=p.ROOT/'.tools/art-work/v3/b3i';p.io.FILES={};p.io.COMMANDS=[]
 common=Path(subprocess.check_output(['git','rev-parse','--path-format=absolute','--git-common-dir'],cwd=p.ROOT,text=True).strip());p.io.GODOT=common.parent/'.tools/godot/Godot_v4.5.2-stable_win64_console.exe'
 def style(kind,id,catalog=c):return next(x for x in catalog['cosmetics'][kind]['styles']if x['id']==id)
 recipes=[]
 for source,kind,id,lo,hi,vertical in DESIGNS:
  file=ASSET/'source'/(source+'.png');im=Image.open(file).convert('RGBA')
  if kind=='shadow':
   # Encode the painted outer/inner pigment gradient in alpha. The inherited
   # fitter intentionally uses neutral gray for color-independent shadows.
   a=np.array(im).astype(float)/255;lum=.299*a[:,:,0]+.587*a[:,:,1]+.114*a[:,:,2]
   a[:,:,3]*=np.clip((.60-lum)/.48,.35,.80);im=Image.fromarray(np.clip(a*255,0,255).astype('uint8'))
  for eye,g in eyes.items():
   fitted,details=b.fit_paint(im,g,kind,lo,hi,vertical)
   if kind=='shadow':fitted=connected_shadow(fitted,g)
   if kind=='lashes':fitted=root_value(fitted,g)
   layer=p.layer(fitted,kind,id+'__'+eye, c['cosmetics'][kind]['order'],'',prompt='b3i_'+source)
   style(kind,id)['art_by_eyes'][eye]=layer['art'];recipes.append({'style':id,'eye':eye,'source':p.res(file),'source_sha256':p.io.sha(file),'body_fractions':[lo,hi],'vertical_factor':vertical,'output':layer['art'],'sides':details})
  style(kind,id)['art']=style(kind,id)['art_by_eyes']['eyes_almond_larger_exp']
 # Everyday wash remains restrained but spans a little more lid area, so
 # colored shadow reads as diffuse pigment rather than a second thin lash arc.
 source=p.ROOT/'assets/keepers/pilot-v3/b3h-cosmetics/styles/source/soft.png';im=Image.open(source).convert('RGBA')
 for eye,g in eyes.items():
  fitted,details=b.fit_paint(im,g,'shadow',.025,.975,.84)
  fitted=connected_shadow(fitted,g,True)
  layer=p.layer(fitted,'shadow','shadow_soft_b3h__'+eye,71.5,'',prompt='b3h_soft');style('shadow','shadow_soft_b3h')['art_by_eyes'][eye]=layer['art'];recipes.append({'style':'shadow_soft_b3h','eye':eye,'source':p.res(source),'source_sha256':p.io.sha(source),'vertical_factor':.84,'body_fractions':[.025,.975],'output':layer['art'],'sides':details,'intent':'slightly broader diffuse wash, no new illustration'})
 style('shadow','shadow_soft_b3h')['art']=style('shadow','shadow_soft_b3h')['art_by_eyes']['eyes_almond_larger_exp']
 # Keep delicate wispy geometry/alpha exactly; just anchor tinted strands to a
 # dark root. This is a grayscale material field, not a second saved color.
 for eye,g in eyes.items():
  source=style('lashes','lashes_wispy_b3h',old)['art_by_eyes'][eye];im=Image.open(p.path(source)).convert('RGBA')
  layer=p.layer(root_value(im,g),'lashes','lashes_wispy_b3h__'+eye,73,'',prompt='b3h_wispy');style('lashes','lashes_wispy_b3h')['art_by_eyes'][eye]=layer['art'];recipes.append({'style':'lashes_wispy_b3h','eye':eye,'source':source,'source_sha256':p.io.sha(p.path(source)),'output':layer['art'],'intent':'alpha and silhouette unchanged; dark root value .10 -> .50 within 3 source px above measured contact'})
 style('lashes','lashes_wispy_b3h')['art']=style('lashes','lashes_wispy_b3h')['art_by_eyes']['eyes_almond_larger_exp']
 library=copy.deepcopy(c['cosmetics'])
 # Before aliases exist only in review input, never in the deliverable library.
 dramatic=[(kind,id)for _,kind,id,*_ in DESIGNS]
 for kind,id in dramatic:c['cosmetics'][kind]['styles'].append({**copy.deepcopy(style(kind,id,old)),'id':id+'__before','name':style(kind,id,old)['name']+' / B3h before'})
 off=copy.deepcopy(c['curated_off_looks'][1]['appearance']);off['base']=p.BASES[0];off['parts']['eyes']='eyes_almond_larger_exp'
 def appearance(eye,kind=None,id=None,amount=1.,color=None):
  a=copy.deepcopy(off);a['parts']['eyes']=eye
  if kind:a['cosmetics']={kind:{'style':id,'amount':amount,'color':color or library[kind]['default_color']}}
  return a
 c['style_looks']=[{'name':s['id']+'/'+eye+'/'+str(amount),'appearance':appearance(eye,kind,s['id'],amount)}for kind in ['liner','shadow','lashes']for s in library[kind]['styles']for eye in eyes for amount in [0,.35,.65,1.]]
 c['comparison_looks']=[]
 for kind,id in dramatic:
  for eye in ['eyes_almond_larger_exp','eyes_round_taller_exp','eyes_dreamy_taller_exp']:
   for label,choice,amount in [('Off',id,0.),('B3h before',id+'__before',1.),('B3i after',id,1.)]:c['comparison_looks'].append({'name':id+'/'+eye+'/'+label,'appearance':appearance(eye,kind,choice,amount)})
 skins=p.read(HERE.parent/'b3h-cosmetic-refinement/polish/parameters.json')['skin_cases']
 c['complexion_looks']=[]
 for kind in ['liner','shadow','lashes']:
  for s in library[kind]['styles']:
   for name,color in skins:
    for amount in [.65,1.]:
     a=appearance('eyes_almond_larger_exp',kind,s['id'],amount);a['colors']['skin']=color;c['complexion_looks'].append({'name':s['id']+'/'+name+'/'+str(amount),'appearance':a})
 c['accent_looks']=[]
 for eye in eyes:
  for kind,id in [('liner','liner_dramatic_b3h'),('shadow','shadow_smoky_b3h'),('lashes','lashes_dramatic_b3h'),('lashes','lashes_wispy_b3h')]:
   for name,color in [('Plum',[.57,.26,.54,1.]),('Teal',[.10,.52,.45,1.])]:c['accent_looks'].append({'name':eye+'/'+kind+'/'+name,'appearance':appearance(eye,kind,id,.80,color)})
 c['mobile_looks']=[]
 for kind in ['liner','shadow','lashes']:
  for s in library[kind]['styles']:
   alias=s['id']+'__mobile_before';c['cosmetics'][kind]['styles'].append({**copy.deepcopy(style(kind,s['id'],old)),'id':alias})
   for label,id,amount in [('Off',s['id'],0.),('B3h',alias,.85),('B3i',s['id'],.85)]:c['mobile_looks'].append({'name':s['id']+'/'+label,'appearance':appearance('eyes_almond_larger_exp',kind,id,amount)})
 c['review_looks']=copy.deepcopy(c['curated_looks']);c['provenance']='b3i-bounded-expressive-makeup';c['manifest']=p.res(HERE/'manifest.json')
 entries=copy.deepcopy(p.read(PREVIOUS/'manifest.json')['files'])
 for e in p.io.FILES.values():e.update(version='b3i-expressive-makeup-v1',source='Original image_gen cosmetic source refinement / source-derived contact and value fields');entries.append(e)
 p.dump(HERE/'catalog.json',c);p.dump(HERE/'cosmetics-library.json',{'cosmetics':library});p.dump(HERE/'manifest.json',{'files':entries});p.dump(HERE/'recipes.json',{'records':recipes,'root_value':'lash value .10 at contact -> .50 at 3px above; alpha unchanged by value treatment','smoky_density':'source_alpha * clamp((.60-source_luminance)/.48,.35,.80), then existing 16-native-px feather','shadow_connection':'source-alpha cumulative maximum downward to measured lid minus2px; Gaussian2.5source px; clamp above contact with 2px fade; neutral gray127 throughout expanded support; soft-wash density .65','smoky_falloff':'inside measured lid span, 2*clamp(1-distance_above_contact/(36*(.9-.5*u)),0,1)^1.2; u is outer->inner normalized eye x; final alpha clamped255','no_new_saved_fields':True})
 after=snapshot();assert before==after,'Historical artwork or review changed';p.dump(HERE/'preservation.json',{'passed':True,'files':len(before),'sha256':before})
 prompts=p.read(p.ROOT/'docs/keeper_v3_art_prompts.json')
 for name,receipt in p.read(HERE/'source-receipts.json').items():prompts['b3i_'+name]=receipt['prompt']
 p.dump(p.ROOT/'docs/keeper_v3_art_prompts.json',prompts)
 print('B3i:',len(recipes),'cosmetic masks;',len(c['style_looks']),'style/eye/amount cases;',len(before),'prior files preserved')
if __name__=='__main__':main()
