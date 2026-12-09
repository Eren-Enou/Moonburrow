"""Build additive candidate from the accepted B3f catalogue; never mutate it.

Illustrations are generated raster sources. Preparation, source-derived alpha
shadows, registration, numerical dye extraction and manifests are deterministic.
"""
from pathlib import Path
import copy,hashlib,importlib.util,json,subprocess,random

HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('b3f',HERE.parent/'b3f/build_pilot.py')
b=importlib.util.module_from_spec(spec);spec.loader.exec_module(b)
io=b.io;np=b.np;Image=b.Image;ImageOps=b.ImageOps;ImageFilter=b.ImageFilter
ROOT=b.ROOT;ASSET=ROOT/'assets/keepers/pilot-v3/production-v1';SOURCE=ASSET/'source'
BASES=b.BASES;SIZE=b.SIZE;YY,XX=b.YY,b.XX
HAIRSTYLES=[('moonwater_waves','Moonwater Waves'),('copper_reverie','Copper Reverie'),('rose_tousle','Rose Tousle'),
 ('velvet_sweep','Velvet Sweep'),('hearth_layers','Hearth Layers'),('carnival_buns','Carnival Buns'),
 ('dreamtide_half_up','Dreamtide Half-Up'),('wildflower_shag','Wildflower Shag'),('ribbon_waves','Ribbon Waves'),('astral_cascade','Astral Cascade')]
def read(p):return json.loads(p.read_text(encoding='utf-8'))
def dump(p,d):io.dump(p,d)
def res(p):return 'res://'+p.relative_to(ROOT).as_posix()
def source(name):return io.normalized(Image.open(SOURCE/(name+'.png')))
def path(s):return ROOT/s.removeprefix('res://')

def clean_component(im):
 # Remove only isolated source debris. Keep the actual largest connected
 # alpha painting and a2px neighborhood, not a synthetic eye/mouth outline.
 a=np.array(im);binary=a[:,:,3]>30;seen=np.zeros(binary.shape,dtype=bool);best=[]
 for y,x in zip(*np.where(binary)):
  if seen[y,x]:continue
  stack=[(int(y),int(x))];seen[y,x]=True;component=[]
  while stack:
   cy,cx=stack.pop();component.append((cy,cx))
   for dy,dx in [(0,1),(0,-1),(1,0),(-1,0)]:
    ny,nx=cy+dy,cx+dx
    if 0<=ny<binary.shape[0]and 0<=nx<binary.shape[1]and binary[ny,nx]and not seen[ny,nx]:
     seen[ny,nx]=True;stack.append((ny,nx))
  if len(component)>len(best):best=component
 if not best:raise ValueError('No painted component')
 mask=np.zeros(binary.shape,dtype='uint8');ys,xs=zip(*best);mask[ys,xs]=255
 mask=np.asarray(Image.fromarray(mask).filter(ImageFilter.MaxFilter(5)))/255
 return io.masked(im,mask)

def layer(im,folder,name,order,channel='',role='color',prompt='none',bases=None):
 l=io.layer(im,folder,name,order,channel,role,prompt,bases or BASES)
 l['hair_pattern']=False
 e=io.FILES[l['art']];e.update(version='b3f-production-v1',template='res://assets/keepers/pilot-v3/b3f/templates/template_oval_source.png',
  source='original built-in image_gen; documented source-pixel registration/masks; shared fit/clean')
 return l

def hair_image(p):
 out=np.zeros((1280,1024,4),dtype=float)
 for l in p['layers']:
  if l['channel']not in ['hair_primary','hair_secondary']:continue
  a=np.array(Image.open(path(l['art'])).convert('RGBA')).astype(float)/255
  out[:,:,:3]+=a[:,:,:3]*a[:,:,3,None];out[:,:,3]+=a[:,:,3]
 out[:,:,:3]/=np.maximum(out[:,:,3,None],1e-8);out[:,:,3]=np.clip(out[:,:,3],0,1)
 return b.rgba(out*255)

def mask_guide(name,p,mask_files,alignment,grid_row=None):
 guide=Image.open(SOURCE/(name+'.png')).convert('RGB')
 if grid_row is not None:guide=guide.crop((0,round(guide.height*grid_row/2),guide.width,round(guide.height*(grid_row+1)/2)))
 hair=hair_image(p);target=hair.getchannel('A').point(lambda v:255 if v>30 else 0).getbbox()
 result={}
 for index,mode in enumerate(['split','streaks','gradient']):
  crop=guide.crop((round(index*guide.width/3),0,round((index+1)*guide.width/3),guide.height))
  g=np.asarray(ImageOps.grayscale(crop));support=g>20
  box=Image.fromarray((support*255).astype('uint8')).getbbox()
  if not box:raise ValueError('No numerical hair guide: '+name)
  # Only mask coordinates are registered to source silhouette bounds. Actual
  # hairstyle pixels and facial anatomy never stretch or move.
  crop=crop.crop(box).resize((target[2]-target[0],target[3]-target[1]),Image.Resampling.BICUBIC)
  value=np.asarray(ImageOps.grayscale(crop)).astype(float)/255
  lo,hi=(.22,.86)if mode=='gradient'else(.46,.86)
  weights=np.clip((value-lo)/(hi-lo),0,1)
  out=Image.new('L',SIZE);out.paste(Image.fromarray((weights*255).astype('uint8')),target[:2])
  a=np.asarray(out).copy();a[np.asarray(hair.getchannel('A'))==0]=0
  rgba=np.zeros((1280,1024,4),dtype='uint8');rgba[:,:,:3]=a[:,:,None];rgba[:,:,3]=255
  dest=ASSET/'dye_masks'/(p['id']+'_'+mode+'.png');dest.parent.mkdir(parents=True,exist_ok=True)
  Image.fromarray(rgba).save(dest)
  logical=dest.parent/'logical'/dest.name;logical.parent.mkdir(exist_ok=True)
  Image.fromarray(rgba).resize((512,640),Image.Resampling.BICUBIC).save(logical)
  result[mode]=res(dest)
  mask_files.append({'file':res(dest),'sha256':io.sha(dest),'style':p['id'],'pattern':mode,'source':res(SOURCE/(name+'.png')),
   'source_panel':index,'source_row':grid_row,'crop':list(box),'target_bounds':list(target),'weight_calibration':[lo,hi],'channel':'r','alpha':'opaque; does not alter hair coverage'})
  alignment.append({'style':p['id'],'pattern':mode,'guide_bbox':list(box),'target_bbox':list(target),'operation':'mask-only bounds registration, then clip outside actual painted hair alpha'})
 return result

def main():
 io.ASSET=ASSET;io.PREP=ROOT/'.tools/art-work/v3/production';io.FILES={};io.COMMANDS=[]
 common=Path(subprocess.check_output(['git','rev-parse','--path-format=absolute','--git-common-dir'],cwd=ROOT,text=True).strip())
 io.GODOT=common.parent/'.tools/godot/Godot_v4.5.2-stable_win64_console.exe'
 original=read(HERE.parent/'b3f/catalog.json');c=copy.deepcopy(original)
 old_manifest={e['file']:e for e in read(HERE.parent/'b3f/manifest.json')['files']}
 c['manifest']=res(HERE/'manifest.json');c['provenance']='b3f-production-candidate'
 parts={p['id']:p for p in c['parts']};live=read(ROOT/'content/keeper_portraits.json');shipped={p['id']:p for p in live['parts']}
 def part(id,name,slot,layers):
  p=copy.deepcopy(parts.get(id,{'id':id,'slot':slot,'frame_version':1,'starter':True,'entitlement':'','compatible_bases':BASES,'excludes':[],'requires_anchors':[]}))
  p.update(name=name,layers=layers)
  if id in shipped:
   for key in ['slot','starter','entitlement']:p[key]=shipped[id][key]
  parts[id]=p;return p
 # Preserve every base's source silhouette, anchors, pose and identity.
 for base in c['bases']:
  for l in base['layers']:
   im=Image.open(path(l['art'])).convert('RGBA')
   if l['channel']=='skin'and l['order']==50:
    a=np.array(im);v=a[:,:,0].astype(float)/255;v=np.clip(.5+(v-.5)*1.10,0,1)
    a[:,:,:3]=(v*255).astype('uint8')[:,:,None]
    new=layer(Image.fromarray(a),'base',base['id']+'_head_polish',50,'skin','base','b3f_'+('oval'if base['id']=='keeper_bust_v1'else base['id'].split('_')[-1]),[base['id']]);l.update(new)
   elif l['order']==58:
    # Small increase in source-painted warmth, alpha only.
    a=np.array(im);a[:,:,3]=np.clip(a[:,:,3].astype(float)*1.2,0,255).astype('uint8')
    l.update(layer(Image.fromarray(a),'base',base['id']+'_warm_polish',58,role='shade',bases=[base['id']]))
 eyes=source('prod_eyes');edges=[0,295,550,765,1005,1280]
 ids=['eyes_almond','eyes_round','eyes_dreamy','eyes_soft','eyes_liner_prod']
 for row,id in enumerate(ids):
  layers=[]
  for side,cx in [(0,411),(1,613)]:
   cut=clean_component(eyes.crop((side*512,edges[row],(side+1)*512,edges[row+1])))
   im=b.place(cut,146,(cx,548),True);a=np.array(im).astype(float)/255;v=io.lum(im)
   iris=np.clip((a[:,:,1]-a[:,:,0]-.015)/.09,0,1)*np.clip((a[:,:,2]-a[:,:,0]-.015)/.09,0,1)
   lid=(1-iris)*(v>.34)*(v<.77)*(a[:,:,0]>a[:,:,1]+.025)
   layers.append(layer(io.masked(io.tone(im,.6235,lid),.72),'eyes',id+f'_{side}_lid',69,'skin',prompt='prod_eyes'))
   layers.append(layer(io.masked(im,(1-iris)*(1-lid)),'eyes',id+f'_{side}_detail',70,role='detail',prompt='prod_eyes'))
   selected=(iris>.5)&(a[:,:,3]>.5)
   if selected.sum()<20:raise ValueError('Insufficient independently recolorable iris '+id)
   layers.append(layer(io.tone(im,float(np.median(v[selected])),iris),'eyes',id+f'_{side}_iris',71,'eye_left'if side==0 else'eye_right',prompt='prod_eyes'))
  part(id,['Elegant natural almond','Rounded approachable','Relaxed sleepy','Soft expressive gaze','Alternative winged liner'][row],'eyes',layers)
 mouths=source('prod_mouths')
 for row,id in enumerate(['mouth_smile','mouth_beam_b3','mouth_calm','mouth_smirk']):
  im=b.place(clean_component(mouths.crop((0,row*320,1024,(row+1)*320))),142,(512,790));v=io.lum(im);a=np.array(im).astype(float)/255
  teeth=(v>.60)&((a[:,:,0]-a[:,:,1])<.16)&(YY<800)
  oral=(v<.22);fixed=teeth|oral;vis=(a[:,:,3]>.5)&~fixed
  layers=[layer(io.tone(im,float(np.median(v[vis])),~fixed),'mouth',id+'_lip',84,'lip',prompt='prod_mouths')]
  detail=io.masked(im,fixed)
  if np.count_nonzero(np.array(detail)[:,:,3])>120:layers.append(layer(detail,'mouth',id+'_detail',85,role='detail',prompt='prod_mouths'))
  part(id,parts[id]['name'],'mouth',layers)
 # Reuse real painted freckles behind the shipped semantic ID; keep the pilot
 # ID too, so the frozen recipes and historical candidates remain valid.
 part('freckles','Scattered freckles','markings',copy.deepcopy(parts['freckles_b3f']['layers']))
 # Shared head-derived depth separation: crown/inner face-framing locks in
 # front; outer lengths behind head/garments. Extend the actual head silhouette
 # down the bust to keep long INNER locks in front without rectangular cuts.
 head_alpha=np.maximum.reduce([np.array(Image.open(path(l['art'])))[:,:,3]for base in c['bases']for l in base['layers']if l['channel']=='skin'and l['order']==50])
 head_image=Image.fromarray(head_alpha);depth=head_image.copy()
 for shift_y in [300,600,900]:
  moved=Image.new('L',SIZE);moved.paste(head_image,(0,shift_y));depth=Image.fromarray(np.maximum(np.array(depth),np.array(moved)))
 foreground=np.asarray(depth.filter(ImageFilter.MaxFilter(121)))>20
 hairstyles=[]
 for key,name in HAIRSTYLES+[('soft_bob','Soft bob')]:
  file=SOURCE/('prod_hair_'+key+'.png')
  if not file.exists():continue
  im=source('prod_hair_'+key);a=np.array(im);vis=a[:,:,3]>128
  med=float(np.median(io.lum(im)[vis]));im=io.tone(im,med)
  layers=[layer(io.masked(im,~foreground),'hair','hair_'+key+'_rear',10,'hair_primary',prompt='prod_hair_'+key),
   layer(io.masked(im,foreground),'hair','hair_'+key+'_front',100,'hair_primary',prompt='prod_hair_'+key)]
  for l in layers:l['hair_pattern']=True
  new=part('rear_bob'if key=='soft_bob'else'hair_'+key,name,'rear_hair',layers);new['requires_anchors']=['crown']
  hairstyles.append({'id':new['id'],'name':name,'source':res(file),'personalized':key!='soft_bob','depth':'source-head silhouette projection; outer mass rear, inner framing front'})
 if(SOURCE/'prod_fringes.png').exists():
  sheet=source('prod_fringes')
  for id,slot,cut,width,cy in [('fringe_blunt','fringe',(0,0,1024,560),440,392),('front_parted','front_hair',(0,560,1024,1280),420,510)]:
   im=b.place(sheet.crop(cut),width,(512,cy));vis=np.array(im)[:,:,3]>128
   l=layer(io.tone(im,float(np.median(io.lum(im)[vis]))),'hair',id+'_paint',110 if slot=='fringe'else 100,'hair_primary',prompt='prod_fringes');l['hair_pattern']=True
   part(id,'Soft blunt fringe'if slot=='fringe'else'Curtain locks',slot,[l])
 if(SOURCE/'prod_accessories.png').exists():
  sheet=source('prod_accessories')
  cat=b.place(sheet.crop((0,0,1024,510)),440,(512,200));a=np.array(cat).astype(float)/255
  pink=np.clip((a[:,:,0]-a[:,:,1]-.06)/.08,0,1)*np.clip((a[:,:,0]-a[:,:,2]-.02)/.06,0,1)
  vis=(a[:,:,3]>.5)&(pink<.5);med=float(np.median(io.lum(cat)[vis]))
  part('cat_ears','Mooncat ears','head_feature',[
   layer(io.tone(cat,med,1-pink),'head_feature','cat_ears_fur',120,'hair_primary',prompt='prod_accessories'),
   layer(io.masked(cat,pink),'head_feature','cat_ears_inner',120.1,role='detail',prompt='prod_accessories')])
  band=b.place(sheet.crop((0,510,1024,775)),330,(512,1003));a=np.array(band).astype(float)/255
  gold=np.clip((a[:,:,0]-a[:,:,2]-.04)/.12,0,1);vis=(a[:,:,3]>.5)&(gold<.5)
  part('velvet_choker','Velvet choker','choker',[
   layer(io.tone(band,float(np.median(io.lum(band)[vis])),1-gold),'choker','velvet_choker_fabric',95,'cloth_primary',prompt='prod_accessories'),
   layer(io.masked(band,gold),'choker','velvet_choker_clasp',95.1,role='detail',prompt='prod_accessories')])
  necklace=b.place(sheet.crop((0,775,1024,1280)),380,(512,1050))
  part('keeper_keepsake','Crescent keepsake','necklace',[layer(necklace,'necklace','keeper_keepsake_moon',95.3,role='detail',prompt='prod_accessories')])
 mask_files=[];alignment=[]
 mask_targets=[('rear_waves','prod_masks_waves'),('rear_curls','prod_masks_coils'),('rear_crop','prod_masks_shag')]
 mask_targets.extend(('hair_'+key,'prod_masks_'+key)for key,name in HAIRSTYLES)
 mask_targets.append(('rear_bob','prod_masks_soft_bob'))
 for id,name in mask_targets:
  if not(SOURCE/(name+'.png')).exists():continue
  masks=mask_guide(name,parts[id],mask_files,alignment)
  for l in parts[id]['layers']:
   if l['channel']=='hair_primary'and l['hair_pattern']:l['dye_masks']=masks
 if(SOURCE/'prod_masks_fringes.png').exists():
  for row,id in enumerate(['fringe_blunt','front_parted']):
   if id not in parts:continue
   masks=mask_guide('prod_masks_fringes',parts[id],mask_files,alignment,row)
   for l in parts[id]['layers']:
    if l['channel']=='hair_primary'and l['hair_pattern']:l['dye_masks']=masks
 # Alpha-derived contact shadows, never substitute illustrations/anatomy.
 head=np.maximum.reduce([np.array(Image.open(path(l['art'])))[:,:,3]for base in c['bases']for l in base['layers']if l['channel']=='skin'and l['order']==50])/255
 for p in parts.values():
  if p['slot']not in ['rear_hair','front_hair','fringe']:continue
  front=[np.array(Image.open(path(l['art'])))[:,:,3]for l in p['layers']if l['order']>=100 and l['channel']in ['hair_primary','hair_secondary']]
  if not front:continue
  alpha=np.maximum.reduce(front);shift=Image.new('L',SIZE);shift.paste(Image.fromarray(alpha),(2,5))
  shade=np.clip(np.asarray(shift.filter(ImageFilter.GaussianBlur(4))).astype(float)-alpha,0,255)*.20*head
  a=np.zeros((1280,1024,4),dtype='uint8');a[:,:,:3]=(48,32,54);a[:,:,3]=shade.astype('uint8')
  if np.any(a[:,:,3].reshape(-1)[::65]):p['layers'].append(layer(Image.fromarray(a),'hair',p['id']+'_contact',98,role='shade'))
 c['parts']=list(parts.values())
 omitted=[]
 for item in c['bases']+c['parts']:
  keep=[]
  for l in item['layers']:
   alpha=np.array(Image.open(path(l['art'])))[:,:,3].reshape(-1)
   if np.any(alpha[::max(1,len(alpha)//20000)]):keep.append(l)
   else:omitted.append({'file':l['art'],'reason':'no meaningful contribution at shared validator sample; selectable part retained'})
  if not keep:raise ValueError('Empty selectable component '+item['id'])
  item['layers']=keep
 dump(HERE/'omitted-sublayers.json',omitted)
 # Frozen sections are copied exactly, never regenerated from expanded choices.
 for section in ['random_looks','controlled_looks']:
  assert c[section]==original[section]
 c['eye_looks']=[]
 for id in ids:
  a=copy.deepcopy(c['default_appearance']);a['parts']['eyes']=id;c['eye_looks'].append({'name':id,'appearance':a})
 c['hair_looks']=[];c['hair_cross_looks']=[];c['dye_looks']=[]
 for i,style in enumerate(hairstyles):
  a=copy.deepcopy(c['default_appearance']);a['parts']['rear_hair']=style['id']
  a['colors']['hair_primary']=c['palettes'][['rose','copper','lilac','ink','chocolate','rose','teal','plum','moss','cobalt'][i%10]]
  a['colors']['hair_secondary']=c['palettes'][['teal','rose','copper','lilac','rose','plum','lilac','teal','rose','lilac'][i%10]]
  c['hair_looks'].append({'name':style['name'],'appearance':copy.deepcopy(a)})
  for base in BASES:
   for outfit in ['midnight_lace','hearth_sweater','patchwork_cardigan_b3']:
    x=copy.deepcopy(a);x['base']=base;x['parts'].update(clothing=outfit,glasses='round_glasses',earrings='hoop_earrings',head_feature='little_horns')
    c['hair_cross_looks'].append({'name':style['name']+'/'+base+'/'+outfit,'appearance':x})
  for mode in c['hair_patterns']:
   x=copy.deepcopy(a);x['hair_pattern']=mode;c['dye_looks'].append({'name':style['name']+'/'+mode,'appearance':x})
 for id in ['rear_waves','rear_curls','rear_crop']:
  for mode in c['hair_patterns']:
   a=copy.deepcopy(c['default_appearance']);a['parts']['rear_hair']=id;a['hair_pattern']=mode
   a['colors']['hair_primary']=c['palettes']['plum'];a['colors']['hair_secondary']=c['palettes']['teal']
   c['dye_looks'].append({'name':id+'/'+mode,'appearance':a})
 c['fringe_looks']=[];c['accessory_looks']=[]
 for base in BASES:
  for hair in ['rear_waves','rear_curls','rear_crop']+[s['id']for s in hairstyles]:
   for fringe,slot in [('fringe_blunt','fringe'),('front_parted','front_hair')]:
    if fringe not in parts:continue
    a=copy.deepcopy(c['default_appearance']);a['base']=base;a['parts'].update({'rear_hair':hair,slot:fringe,'glasses':'round_glasses'})
    c['fringe_looks'].append({'name':base+'/'+hair+'/'+fringe,'appearance':a})
  for hair in ['rear_waves','rear_curls','rear_crop']+[s['id']for s in hairstyles]:
   a=copy.deepcopy(c['default_appearance']);a['base']=base;a['parts'].update(rear_hair=hair,head_feature='cat_ears',choker='velvet_choker',necklace='keeper_keepsake',glasses='round_glasses',earrings='hoop_earrings')
   c['accessory_looks'].append({'name':base+'/'+hair+'/new accessories','appearance':a})
 rng=random.Random(2026120805);c['random_hair_looks']=[]
 for index,look in enumerate(original['random_looks']):
  if not hairstyles:break
  a=copy.deepcopy(look['appearance']);a['parts']['rear_hair']=rng.choice(hairstyles)['id']
  c['random_hair_looks'].append({'name':f'New hair random {index+1:02d}','appearance':a})
 dump(HERE/'additional-hair-recipes.json',{'seed':2026120805,'policy':'same24 frozen face/clothing/colors/extras, new hair drawn uniformly; no aesthetic rejection',
  'looks':c['random_hair_looks']})
 used={l['art']for group in ['bases','parts']for p in c[group]for l in p['layers']}
 manifest=[copy.deepcopy(io.FILES[p]if p in io.FILES else old_manifest[p])for p in sorted(used)]
 for e in manifest:e['parts']=[p['id']for p in c['parts']if any(l['art']==e['file']for l in p['layers'])];e['review']='candidate'
 dump(HERE/'catalog.json',c);dump(HERE/'manifest.json',{'files':manifest});dump(HERE/'mask_manifest.json',{'files':mask_files,'interface':'proposed dye_masks; no live shader support'})
 dump(HERE/'hairstyle_inventory.json',{'targets':[{'key':key,'name':name}for key,name in HAIRSTYLES],'prepared':hairstyles,
  'pattern_complete':[p['id']for p in parts.values()if any(set(l.get('dye_masks',{}))=={'split','streaks','gradient'}for l in p['layers'])]})
 dump(HERE/'preparation.json',{'operations':io.COMMANDS,'mask_alignment':alignment,'anatomy':'B3f source silhouettes and anchors preserved','frozen_seed':2026120804,'debris_cleanup':'largest connected source alpha region,2px neighborhood'})
 print('Production candidate:',len(c['bases']),'bases,',len(c['parts']),'parts,',len(manifest),'layers,',len(mask_files),'masks; frozen24+28 unchanged')

if __name__=='__main__':main()
