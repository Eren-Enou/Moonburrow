"""Additive painterly feature edit and source-reused skin-tinted local planes."""
from pathlib import Path
import copy,hashlib,importlib.util,subprocess
HERE=Path(__file__).resolve().parent;PARENT=HERE.parent
spec=importlib.util.spec_from_file_location('b',PARENT/'build_fit.py');b=importlib.util.module_from_spec(spec);spec.loader.exec_module(b)
p=b.p;np=p.np;Image=p.Image;ASSET=p.ROOT/'assets/keepers/pilot-v3/b3h-cosmetics/polish'
SKINS=[('Porcelain',[.92,.77,.68,1.]),('Olive',[.60,.48,.32,1.]),('Deep',[.28,.16,.12,1.]),('Moon blue',[.30,.48,.72,1.]),('Lilac',[.64,.48,.72,1.]),('Moss',[.36,.55,.40,1.])]
def sha(file):return hashlib.sha256(file.read_bytes()).hexdigest()
def snapshot():
 files=[x for x in(p.ROOT/'assets/keepers/pilot-v3').rglob('*')if x.is_file()and ASSET not in x.parents]
 files.extend([PARENT/'catalog.json',PARENT/'manifest.json',PARENT/'eye_geometry.json'])
 return{x.relative_to(p.ROOT).as_posix():sha(x)for x in files}
def main():
 before=snapshot();c=p.read(PARENT/'catalog.json');old={x['id']:x for x in c['parts']};source=Image.open(ASSET/'source/feature-polish.png').convert('RGBA');w,h=source.size
 p.io.ASSET=ASSET;p.io.PREP=p.ROOT/'.tools/art-work/v3/b3h/polish';p.io.FILES={};p.io.COMMANDS=[]
 common=Path(subprocess.check_output(['git','rev-parse','--path-format=absolute','--git-common-dir'],cwd=p.ROOT,text=True).strip());p.io.GODOT=common.parent/'.tools/godot/Godot_v4.5.2-stable_win64_console.exe'
 def part(id,name,slot,layers):
  obj={'id':id,'name':name,'slot':slot,'frame_version':1,'starter':True,'entitlement':'','compatible_bases':p.BASES,'excludes':[],'requires_anchors':[],'layers':layers};c['parts'].append(obj);return obj
 adaptive_base_records=[]
 for base_definition in c['bases']:
  for contribution in base_definition['layers']:
   if contribution['order']not in [58,59]or contribution['channel']!='':continue
   original_path=contribution['art'];im=Image.open(p.path(original_path)).convert('RGBA');a=np.array(im);lum=p.io.lum(im);visible=a[:,:,3]>6
   middle=float(np.median(lum[visible]));value=np.clip(.50+(lum-middle)*.30,.43,.57);a[:,:,:3]=(value*255).astype('uint8')[:,:,None]
   layer=p.layer(Image.fromarray(a),'base_tones',base_definition['id']+'_'+str(contribution['order'])+'_adaptive',contribution['order'],'skin',role='shade',prompt='none',bases=[base_definition['id']])
   contribution['adaptive_art']=layer['art']
   adaptive_base_records.append({'base':base_definition['id'],'order':contribution['order'],'source':original_path,'source_sha256':sha(p.path(original_path)),'derived':layer['art'],'alpha_policy':'same source coverage, shared sub-10 cleanup only','value':'clamp(.5 + (source_luminance - visible_median)*.30, .43, .57)','mode':'review-only optional; original contribution remains default'})
 noses=['nose_straight_b3g','nose_round_b3g','nose_sculpted_b3g'];mouths=['mouth_cupid_b3g','mouth_plush_b3g','mouth_asymmetric_b3g'];new_noses=[];new_mouths=[];registration=[]
 nose_records=[]
 for i,id in enumerate(noses):
  cut=source.crop((round(i*w/3+50*w/1536),round(120*h/1024),round((i+1)*w/3-50*w/1536),round(570*h/1024)));yy,xx=np.mgrid[:cut.height,:cut.width]
  top=np.clip(yy/(80*h/1024),0,1);side=np.clip(np.minimum(xx,cut.width-1-xx)/(18*w/1536),0,1);cut=p.io.masked(cut,top*top*(3-2*top)*side*side*(3-2*side))
  im=p.b.place(cut,150,(512,635));a=np.array(im);visible=a[:,:,3]>80;im=p.io.tone(im,float(np.median(p.io.lum(im)[visible])))
  # Extract painted form instead of repainting the skin surface: neutral
  # source value contributes nothing, side/underside shadows retain coverage,
  # and highlights are restrained. Form is from the generated paint, not a
  # parameterized outline. This preserves bridge planes without a skin block.
  v=np.asarray(p.ImageOps.grayscale(im).filter(p.ImageFilter.GaussianBlur(.7))).astype(float)/255;alpha=np.asarray(im)[:,:,3]/255
  dark=np.clip((.50-v)*4.0,0,1);light=np.clip((v-.52)*.45,0,.08);coverage=alpha*(dark+light)
  pixels=np.array(im);pixels[:,:,:3]=(np.where(dark>0,.30,.60)*255).astype('uint8')[:,:,None];pixels[:,:,3]=(coverage*255).astype('uint8');im=Image.fromarray(pixels)
  id2=id.replace('_b3g','_polished_b3h');layer=p.layer(im,'nose',id2,80,'skin',prompt='b3h_feature_polish');part(id2,old[id]['name']+' / painterly form accents','nose',[layer]);new_noses.append(id2)
  nose_records.append({'id':id2,'registered_width':150,'center':[512,635],'source':'feature-polish.png top-row painting','alpha':'source_alpha * (clamp((.5-v)*4,0,1) + clamp((v-.52)*.45,0,.08)); v is registered source value, .7px low-pass','value':'shadow .30 / restrained highlight .60; neutral skin fill has no coverage','no_parameterized_nose_outline':True})
 for i,id in enumerate(mouths):
  cut=source.crop((round(i*w/3),round(600*h/1024),round((i+1)*w/3),h));a=np.asarray(cut).astype(float)/255
  # Select lip pigment as a spatial field, not noisy per-pixel B-G opacity.
  score=np.clip((a[:,:,2]-a[:,:,1]+.025)/.045,0,1)*np.clip((a[:,:,0]-a[:,:,1]-.02)/.04,0,1)
  matte=Image.fromarray((score*255).astype('uint8')).filter(p.ImageFilter.MaxFilter(5)).filter(p.ImageFilter.MinFilter(5)).filter(p.ImageFilter.GaussianBlur(1.2))
  coverage=np.clip((a[:,:,3]-.18)/.72,0,1);cut=p.io.masked(cut,np.asarray(matte)/255*coverage)
  # Preserve registered visual core width, not an arbitrary new face scale.
  reference=np.asarray(Image.open(p.path(old[id]['layers'][0]['art'])))[:,:,3];ys,xs=np.where(reference>96);target_width=int(xs.max()-xs.min()+1)
  srca=np.asarray(cut)[:,:,3];sy,sx=np.where(srca>96);core_width=int(sx.max()-sx.min()+1);bbox=cut.getchannel('A').getbbox();width=round((bbox[2]-bbox[0])*target_width/core_width)
  im=p.b.place(cut,width,(512,790));vis=np.asarray(im)[:,:,3]>80;im=p.io.tone(im,float(np.median(p.io.lum(im)[vis])))
  id2=id.replace('_b3g','_polished_b3h');layer=p.layer(im,'mouth',id2,84,'lip',prompt='b3h_feature_polish');part(id2,old[id]['name']+' / matte painterly polish','mouth',[layer]);new_mouths.append(id2);registration.append({'id':id2,'reference_core_width':target_width,'registered_width':width,'mask':'spatially closed/soft hue field + alpha coverage; no stippled B-G alpha'})
 # Use an existing source glaze as a value/coverage field, now tinted by skin.
 old_glaze=old['shading_local_b3g']['layers'][0];glaze=Image.open(p.path(old_glaze['art'])).convert('RGBA');a=np.array(glaze);lum=p.io.lum(glaze);visible=a[:,:,3]>6;lo,hi=np.percentile(lum[visible],[10,90]);values=.38+.20*np.clip((lum-lo)/max(.01,hi-lo),0,1);a[:,:,:3]=(values*255).astype('uint8')[:,:,None]
  # Source alpha is already a restrained20% glaze; preserve the painterly field.
 skin_layer=p.layer(Image.fromarray(a),'facial_shading','skin_aware_planes_b3h',62,'skin',role='shade',prompt='proportion_local_shading');skin_layer['opacity_control']='facial_shading';part('skin_aware_planes_b3h','Skin-aware localized planes','facial_shading',[skin_layer])
 blush=copy.deepcopy(old['makeup_blush_100_b3g']['layers']);blush[0]['opacity_control']='makeup_blush';part('blush_soft_b3h','Soft source blush / continuous opacity','makeup_blush',blush)
 base=copy.deepcopy(next(x['appearance']for x in c['alignment_looks']if x['appearance']['base']==p.BASES[0]and x['appearance']['parts']['eyes']=='eyes_almond_larger_exp'and x['name'].endswith('/0.55')))
 def appearance(base_id,nose,mouth,adaptive=False,cosmetics=True):
  a=copy.deepcopy(base);a['base']=base_id;a['parts']['nose']=nose;a['parts']['mouth']=mouth
  if adaptive:a['parts']['facial_shading']='skin_aware_planes_b3h';a['cosmetic_intensity']['facial_shading']=1.;a['review_skin_aware']=True
  if not cosmetics:
   for slot in ['makeup_liner','makeup_shadow','makeup_lashes']:a['parts'].pop(slot,None);a['cosmetic_intensity'].pop(slot,None)
  return a
 c['polish_looks']=[]
 for base_id in p.BASES:
  for i in range(3):
   for label,nose,mouth,adaptive in [('B3g source',noses[i],mouths[i],False),('Lips only',noses[i],new_mouths[i],False),('Nose only',new_noses[i],mouths[i],False),('Cohesive + adaptive',new_noses[i],new_mouths[i],True)]:
    c['polish_looks'].append({'name':base_id+'/'+str(i)+'/'+label,'appearance':appearance(base_id,nose,mouth,adaptive)})
 c['skin_looks']=[]
 for base_id in p.BASES:
  for name,color in SKINS:
   for on in [False,True]:
    a=appearance(base_id,new_noses[0],new_mouths[0],on,False);a['colors']['skin']=color
    if not on:a['parts'].pop('facial_shading',None)
    c['skin_looks'].append({'name':base_id+'/'+name+('/adaptive'if on else'/no added planes'),'appearance':a})
 c['review_looks']=[x for x in c['polish_looks']if x['name'].endswith('Cohesive + adaptive')][:4]
 c['manifest']=p.res(HERE/'manifest.json');c['provenance']='b3h-painterly-polish-and-skin-aware-planes'
 entries=copy.deepcopy(p.read(PARENT/'manifest.json')['files'])+list(copy.deepcopy(p.io.FILES).values())
 for e in entries:
  e['parts']=[obj['id']for obj in c['parts']if any(e['file']in[l['art'],*l.get('eye_variants',{}).values()]for l in obj['layers'])]
  if e['file']in p.io.FILES:e['version']='b3h-painterly-polish-v1';e['source']='original image_gen edit for features; existing source glaze reused as skin-tinted value/alpha field'
 p.dump(HERE/'catalog.json',c);p.dump(HERE/'manifest.json',{'files':entries});p.dump(HERE/'parameters.json',{'feature_source_sha256':sha(ASSET/'source/feature-polish.png'),'archived_unselected_nose_source_sha256':sha(ASSET/'source/nose-tonal-study.png'),'nose_registration':nose_records,'mouth_registration':registration,'mouth_center':[512,790],'shade_source':old_glaze['art'],'shade_source_sha256':sha(p.path(old_glaze['art'])),'shade_value_range':[.38,.58],'shade_channel':'skin','skin_cases':SKINS,'existing_base_warmth':'Original bytes/default legacy treatment preserved; review_skin_aware opts into source-derived skin-tinted alternatives.'})
 p.dump(HERE/'adaptive_base_recipes.json',{'records':adaptive_base_records,'policy':'No source head regenerated or overwritten. Optional render treatment changes pigment to follow skin, not anatomy or coverage. Export can resolve the chosen treatment offline into ordinary existing skin-channel contributions; no review flag need enter saved data.'})
 after=snapshot();assert before==after,'Existing source changed';p.dump(HERE/'preservation.json',{'passed':True,'files':len(before),'sha256':before})
 prompts=p.read(p.ROOT/'docs/keeper_v3_art_prompts.json');prompts['b3h_feature_polish']=p.read(HERE/'source-receipt.json')['prompt'];prompts['b3h_nose_accents']=p.read(HERE/'nose-source-receipt.json')['prompt'];p.dump(p.ROOT/'docs/keeper_v3_art_prompts.json',prompts)
 print('B3h polish:',len(c['parts']),'parts;',len(entries),'source layers;',len(c['polish_looks']),'feature comparisons;',len(c['skin_looks']),'skin comparisons;',len(before),'prior files preserved')
if __name__=='__main__':main()
