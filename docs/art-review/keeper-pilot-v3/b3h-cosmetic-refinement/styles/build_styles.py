"""Bounded, original cosmetic designs; nonlinear fitting to existing painted lids.

This is an art-only catalogue, not a replacement for the app's content or saves.
"""
from pathlib import Path
import copy, importlib.util, random, subprocess
HERE=Path(__file__).resolve().parent; PARENT=HERE.parent
spec=importlib.util.spec_from_file_location('fit',PARENT/'build_fit.py'); fit=importlib.util.module_from_spec(spec);spec.loader.exec_module(fit)
p=fit.p; np=p.np; Image=p.Image
ASSET=p.ROOT/'assets/keepers/pilot-v3/b3h-cosmetics/styles'
# Body fractions describe source paint registration, not a generic eye scale.
# Left half outer->inner; right mirrored. Vertical factors act on source paint.
DESIGNS=[('classic','liner','liner_classic_b3h','Classic wing',.15,.995,.80),
 ('dramatic','liner','liner_dramatic_b3h','Dramatic wing',.37,.995,.55),
 ('gothic','liner','liner_gothic_b3h','Gothic fork',.35,.995,.65),
 ('smoky-refined','shadow','shadow_smoky_b3h','Smoky outer V',.12,.99,.55),
 ('soft','shadow','shadow_soft_b3h','Soft wash',.025,.975,.65),
 ('wispy','lashes','lashes_wispy_b3h','Wispy lashes',.13,.995,.80)]

def fit_paint(source, geometry, kind, lo, hi, vertical):
 out=np.zeros((1280,1024,4),dtype='uint8'); records=[]
 for side,g in enumerate(geometry):
  half=source.crop((0 if side==0 else source.width//2,0,source.width//2 if side==0 else source.width,source.height))
  a=np.array(half).astype(float)/255
  if kind=='shadow':
   # Refined sources are pigment-only. Keep their alpha as coverage and use a
   # neutral value for independent color; feather before the contact warp.
   coverage=Image.fromarray((a[:,:,3]*255).astype('uint8')).filter(p.ImageFilter.GaussianBlur(16))
   a[:,:,3]=np.asarray(coverage)/255; a[:,:,:3]=.50
  else:
   # Preserve generated alpha/texture, recenter charcoal value for tint ramp.
   lum=.299*a[:,:,0]+.587*a[:,:,1]+.114*a[:,:,2]; visible=a[:,:,3]>.1
   value=np.clip(.5+(lum-float(np.median(lum[visible])))*.6,.30,.70)
   a[:,:,:3]=value[:,:,None]
   if kind=='lashes':
    # A generated 1px root becomes subpixel at the registered frame and would
    # vanish in clean/import. Expand source-derived coverage (not a new drawn
    # root) enough to retain the authored continuous contact arc.
    original_alpha=a[:,:,3].copy()
    a[:,:,3]=np.asarray(Image.fromarray((original_alpha*255).astype('uint8')).filter(p.ImageFilter.MaxFilter(11)))/255
    a[:,:,:3]=np.where((original_alpha>.02)[:,:,None],a[:,:,:3],.50)
  ys,xs=np.where(a[:,:,3]>.047); xmin,xmax=int(xs.min()),int(xs.max()); xcols=np.arange(xmin,xmax+1)
  root=np.array([float(np.where(a[:,x,3]>.047)[0].max()) if np.any(a[:,x,3]>.047) else np.nan for x in xcols])
  good=np.isfinite(root);root=np.interp(xcols,xcols[good],root[good])
  sl,sh=(lo,hi) if side==0 else (1-hi,1-lo)
  b0=xmin+(xmax-xmin)*sl;b1=xmin+(xmax-xmin)*sh
  gx=np.array(g['x']);gy=np.array(g['upper']);kx=(gx[-1]-gx[0])/(b1-b0);ky=kx*vertical
  # Forward source support determines bounds; no fixed +/-45 wing clipping.
  tx=gx[0]+(xs-b0)*kx
  corner_root=np.interp(np.clip(xs,b0,b1),xcols,root)
  ty=np.interp(tx,gx,gy)+(ys-corner_root)*ky
  dx=np.arange(max(0,int(np.floor(tx.min()))-3),min(1024,int(np.ceil(tx.max()))+4))
  dy=np.arange(max(0,int(np.floor(ty.min()))-4),min(1280,int(np.ceil(ty.max()))+5))
  xx,yy=np.meshgrid(dx,dy);sx=b0+(xx-gx[0])/kx
  contact=np.interp(xx,gx,gy);sy=np.interp(np.clip(sx,b0,b1),xcols,root)+(yy-contact)/ky
  ix=np.floor(sx).astype(int);iy=np.floor(sy).astype(int);fx=sx-ix;fy=sy-iy;acc=np.zeros((*sx.shape,4),float)
  for ox,oy,w in [(0,0,(1-fx)*(1-fy)),(1,0,fx*(1-fy)),(0,1,(1-fx)*fy),(1,1,fx*fy)]:
   vx=ix+ox;vy=iy+oy;inside=(vx>=0)&(vx<half.width)&(vy>=0)&(vy<half.height)
   sample=a[np.clip(vy,0,half.height-1),np.clip(vx,0,half.width-1)].copy();sample[:,:,:3]*=sample[:,:,3,None];acc+=sample*(inside*w)[:,:,None]
  limit=-1 if kind=='shadow' else .75
  # Contact clipping applies to lid body only. Outer wings keep their authored
  # silhouette and cannot intrude into the opening outside its x support.
  body=(xx>=gx[0])&(xx<=gx[-1]);fade=np.where(body,np.clip((contact+limit-yy+1)/2,0,1),1)
  acc*=fade[:,:,None];rgba=np.concatenate([acc[:,:,:3]/np.maximum(acc[:,:,3,None],1e-9),acc[:,:,3,None]],axis=2)
  tile=np.clip(rgba*255,0,255).astype('uint8');out[dy[0]:dy[-1]+1,dx[0]:dx[-1]+1]=tile
  records.append({'side':side,'source_body_x':[b0,b1],'target_x':[int(gx[0]),int(gx[-1])],'source_y_scale':ky,'output_support_window':[int(dx[0]),int(dy[0]),len(dx),len(dy)],'method':'per-column pigment contact bound to measured original lid; outside corners preserve painted wings; premultiplied bilinear sampling'})
 return Image.fromarray(out),records

def main():
 protected={x.relative_to(p.ROOT).as_posix():fit.sha(x) for x in (p.ROOT/'assets/keepers/pilot-v3').rglob('*') if x.is_file() and ASSET not in x.parents}
 c=p.read(PARENT/'polish/catalog.json');old={x['id']:x for x in c['parts']};geometry=p.read(PARENT/'eye_geometry.json')['eyes'];eyes=list(geometry)
 p.io.ASSET=ASSET;p.io.PREP=p.ROOT/'.tools/art-work/v3/b3h/styles';p.io.FILES={};p.io.COMMANDS=[]
 common=Path(subprocess.check_output(['git','rev-parse','--path-format=absolute','--git-common-dir'],cwd=p.ROOT,text=True).strip());p.io.GODOT=common.parent/'.tools/godot/Godot_v4.5.2-stable_win64_console.exe'
 library={'shadow':{'name':'Eyeshadow','order':71.5,'tint':'ramp','default_color':[.28,.16,.31,1.],'styles':[]},'blush':{'name':'Blush','order':63,'tint':'ramp','default_color':[.66,.25,.32,1.],'styles':[]},'liner':{'name':'Eyeliner','order':72,'tint':'ramp','default_color':[.09,.06,.12,1.],'styles':[]},'lashes':{'name':'Lashes','order':73,'tint':'ramp','default_color':[.09,.06,.12,1.],'styles':[]},'lipstick':{'name':'Lip pigment','order':84.5,'tint':'ramp','default_color':[.55,.22,.29,1.],'styles':[]}}
 records=[]
 for source,kind,id,name,lo,hi,vertical in DESIGNS:
  file=ASSET/'source'/(source+'.png');im=Image.open(file).convert('RGBA');variants={}
  for eye,g in geometry.items():
   rendered,details=fit_paint(im,g,kind,lo,hi,vertical);layer=p.layer(rendered,kind,id+'__'+eye,library[kind]['order'],'',prompt='b3h_'+source)
   variants[eye]=layer['art'];records.append({'style':id,'eye':eye,'source':p.res(file),'sha256':fit.sha(file),'body_fractions':[lo,hi],'vertical_factor':vertical,'output':layer['art'],'sides':details})
  library[kind]['styles'].append({'id':id,'name':name,'art':variants['eyes_almond_larger_exp'],'eyes':eyes,'art_by_eyes':variants})
 for kind,part_id,id,name in [('lashes','lashes_contact_b3h','lashes_dramatic_b3h','Dramatic fan')]:
  l=old[part_id]['layers'][0];library[kind]['styles'].append({'id':id,'name':name,'art':l['art'],'eyes':eyes,'art_by_eyes':copy.deepcopy(l['eye_variants'])})
 library['blush']['styles']=[{'id':'blush_soft_b3h','name':'Soft blush','art':old['blush_soft_b3h']['layers'][0]['art']}]
 # One material treatment uses each actual mouth's own value/coverage, not a
 # lipstick silhouette designed for one face. Color and amount are independent.
 mouth_masks={};lip_recipes=[]
 for obj in c['parts']:
  if obj['slot']!='mouth':continue
  original=obj['layers'][0]['art'];mouth_masks[obj['id']]=original
  if obj['id'].endswith('_polished_b3h'):continue
  im=Image.open(p.path(original)).convert('RGBA');a=np.array(im)
  # Legacy crease alpha contains tiny isolated holes which expose pale face
  # pixels under dark lipstick. Close only <=4px gaps in the cosmetic mask;
  # originals and makeup-off pixels stay intact. A dark source-value fill
  # preserves the closed-mouth crease rather than creating a bright flat lip.
  alpha=im.getchannel('A');closed=alpha.filter(p.ImageFilter.MaxFilter(5)).filter(p.ImageFilter.MinFilter(5))
  new_alpha=np.maximum(a[:,:,3],np.asarray(closed));filled=(a[:,:,3]<32)&(new_alpha>a[:,:,3])
  a[filled,:3]=58;a[:,:,3]=new_alpha
  layer=p.layer(Image.fromarray(a),'lipstick',obj['id']+'_pigment_coverage',84.5,'',prompt='none')
  mouth_masks[obj['id']]=layer['art'];lip_recipes.append({'mouth':obj['id'],'source':original,'sha256':fit.sha(p.path(original)),'output':layer['art'],'method':'alpha max5/min5 close; retain original alpha where greater; newly filled low-coverage pixels receive grayscale58/255 crease value','pixels_filled':int(filled.sum()),'original_mouth_changed':False})
 library['lipstick']['styles']=[{'id':'lip_pigment_b3h','name':'Lip pigment','masks':mouth_masks}]
 c['cosmetics']=library;c['manifest']=p.res(HERE/'manifest.json');c['provenance']='b3h-bounded-styles-review-only'
 off=copy.deepcopy(c['polish_looks'][3]['appearance'])
 for slot in ['makeup_liner','makeup_shadow','makeup_lashes','makeup_blush']:off['parts'].pop(slot,None)
 off.pop('cosmetic_intensity',None);off['parts']['facial_shading']='skin_aware_planes_b3h';off['review_skin_aware']=True
 def apply(a,kind,style,amount,color=None):a.setdefault('cosmetics',{})[kind]={'style':style,'amount':amount,'color':color or library[kind]['default_color']}
 c['style_looks']=[]
 for kind in ['liner','shadow','lashes']:
  for style in library[kind]['styles']:
   for eye in eyes:
    for amount in [0,.35,.65,1.]:
     a=copy.deepcopy(off);a['parts']['eyes']=eye;apply(a,kind,style['id'],amount)
     c['style_looks'].append({'name':style['id']+'/'+eye+'/'+str(amount),'appearance':a})
 c['curated_looks']=[]
 for i,(name,eye,hair,skin,liner,shadow,lashes,lip) in enumerate([
  ('Natural','eyes_almond_larger_exp','wildflower_shag',[.60,.48,.32,1.],'liner_classic_b3h','shadow_soft_b3h','lashes_wispy_b3h',[.48,.23,.22,1.]),
  ('Romantic','eyes_round_taller_exp','ribbon_waves',[.92,.77,.68,1.],'liner_classic_b3h','shadow_soft_b3h','lashes_dramatic_b3h',[.65,.25,.35,1.]),
  ('Gothic','eyes_dreamy_taller_exp','velvet_sweep',[.64,.48,.72,1.],'liner_gothic_b3h','shadow_smoky_b3h','lashes_dramatic_b3h',[.18,.07,.23,1.]),
  ('Alternative','eyes_almond_larger_exp','rose_tousle',[.28,.16,.12,1.],'liner_dramatic_b3h','shadow_smoky_b3h','lashes_wispy_b3h',[.09,.35,.34,1.])]):
  a=copy.deepcopy(off);a['base']=p.BASES[i];a['parts']['eyes']=eye;a['colors']['skin']=skin
  # Use the actual existing hair part ID, never invent a character-bound set.
  matches=[x['id']for x in c['parts']if x['slot']=='rear_hair' and hair in x['id']]
  if matches:a['parts'][old[matches[0]]['slot']]=matches[0]
  a['parts']['clothing']=['hearth_sweater','midnight_lace','midnight_lace','patchwork_cardigan_b3'][i]
  a['parts']['brows']=['brows_soft','brows_playful','brows_bold','brows_bold'][i]
  a['parts']['nose']=['nose_round_polished_b3h','nose_straight_polished_b3h','nose_sculpted_polished_b3h','nose_straight_polished_b3h'][i]
  a['parts']['mouth']=['mouth_plush_polished_b3h','mouth_cupid_polished_b3h','mouth_asymmetric_polished_b3h','mouth_plush_polished_b3h'][i]
  a['colors']['hair_primary']=[[.21,.13,.09,1.],[.57,.25,.26,1.],[.11,.08,.18,1.],[.14,.42,.38,1.]][i]
  for kind,style,amount in [('liner',liner,.35 if i==0 else .8),('shadow',shadow,.20 if i==0 else .65),('lashes',lashes,.40 if i==0 else .8),('blush','blush_soft_b3h',.25),('lipstick','lip_pigment_b3h',.45 if i==0 else .85)]:apply(a,kind,style,amount,lip if kind=='lipstick'else None)
  c['curated_looks'].append({'name':name,'appearance':a})
 rng=random.Random(20261209);c['random_looks']=[]
 slots=['eyes','nose','mouth','brows','clothing','rear_hair']
 # Only deliberately exclude historical material versions of the same source
 # forms. Preserve them in catalogue; the current refined variants are active.
 inventories={s:[x['id']for x in c['parts']if x['slot']==s and not(s in ['nose','mouth']and x['id'].endswith('_b3g'))]for s in slots}
 skins=p.read(PARENT/'polish/parameters.json')['skin_cases']
 for i in range(24):
  a=copy.deepcopy(off);a['base']=rng.choice(p.BASES);a['colors']['skin']=rng.choice(skins)[1]
  for slot,ids in inventories.items():
   if ids:a['parts'][slot]=rng.choice(ids)
  for kind,definition in library.items():
   if rng.random()<.2:continue
   apply(a,kind,rng.choice(definition['styles'])['id'],rng.choice([.35,.65,1.]),rng.choice([[.1,.07,.14,1.],[.55,.18,.29,1.],[.16,.36,.34,1.],[.46,.26,.62,1.]]))
  c['random_looks'].append({'name':'Seed20261209/'+str(i+1).zfill(2),'appearance':a})
 c['palette_looks']=[]
 for base in p.BASES:
  for skin_name,color in skins:
   a=copy.deepcopy(c['curated_looks'][2]['appearance']);a['base']=base;a['colors']['skin']=color
   c['palette_looks'].append({'name':base+'/'+skin_name,'appearance':a})
 c['review_looks']=copy.deepcopy(c['curated_looks'])
 c['curated_off_looks']=copy.deepcopy(c['curated_looks'])
 for look in c['curated_off_looks']:look['appearance'].pop('cosmetics',None);look['name']+=' / makeup off'
 c['proportion_looks']=[]
 for preset in p.read(PARENT.parent/'b3f-production/proportions/approved-presets.json')['presets']:
  a=copy.deepcopy(off);a['base']=preset['appearance']['base'];a['parts']=copy.deepcopy(preset['appearance']['parts']);a['colors'].update(copy.deepcopy(preset['appearance']['colors']));a.pop('review_skin_aware',None)
  c['proportion_looks'].append({'name':preset['id']+' / original recipe','appearance':a})
 c['pigment_looks']=[]
 for name,color in [('Natural rose',[.55,.24,.29,1.]),('Warm nude',[.45,.27,.22,1.]),('Dark plum',[.18,.07,.23,1.]),('Teal',[.09,.35,.34,1.])]:
  for amount in [0,.35,.65,1.]:
   a=copy.deepcopy(off);apply(a,'lipstick','lip_pigment_b3h',amount,color);c['pigment_looks'].append({'name':name+'/'+str(amount),'appearance':a})
 for name,color in skins:
  for amount in [0,.35,.65,1.]:
   a=copy.deepcopy(off);a['colors']['skin']=color;apply(a,'blush','blush_soft_b3h',amount);c['pigment_looks'].append({'name':'Blush/'+name+'/'+str(amount),'appearance':a})
 entries=copy.deepcopy(p.read(PARENT/'polish/manifest.json')['files'])
 for e in p.io.FILES.values():e.update(version='b3h-distinct-styles-v1',source='Original generated cosmetic pigment; geometry-aware contact mapping; no eye/head regeneration');entries.append(e)
 p.dump(HERE/'catalog.json',c);p.dump(HERE/'cosmetics-library.json',{'cosmetics':library});p.dump(HERE/'manifest.json',{'files':entries});p.dump(HERE/'fit-recipes.json',{'records':records})
 p.dump(HERE/'lip-mask-recipes.json',{'records':lip_recipes,'policy':'Cosmetic-only coverage refinement; all source mouth art and makeup-off behavior preserved. Three matte B3h mouths reuse their source mask directly.'})
 p.dump(HERE/'random-recipe.json',{'seed':20261209,'count':24,'valid_draws_rejected_for_beauty':0,'inventory':inventories,'policy':'All generated looks retained. Historical B3g material versions are not separate forms in the random inventory; refined additions are used instead. All original definitions remain available.'})
 assert all(fit.sha(p.ROOT/f)==digest for f,digest in protected.items())
 p.dump(HERE/'preservation.json',{'passed':True,'files':len(protected),'sha256':protected})
 prompts=p.read(p.ROOT/'docs/keeper_v3_art_prompts.json')
 for name,receipt in p.read(HERE/'source-receipts.json').items():prompts['b3h_'+name]=receipt['prompt']
 p.dump(p.ROOT/'docs/keeper_v3_art_prompts.json',prompts)
 print('B3H styles:',len(records),'new fitted masks;',len(c['style_looks']),'eye/style/intensity cases;',len(protected),'prior files preserved')
if __name__=='__main__':main()
