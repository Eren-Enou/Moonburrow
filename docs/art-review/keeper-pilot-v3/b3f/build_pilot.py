"""Feminine-first B3f: shared source parts, no predetermined portraits.

Reuses only B2's PNG/ingest writer utilities, never its facial artwork or anatomy.
No application changes. Compatibility spans four soft adult facial bases.
The random deck is a deterministic ordinary-choice sample, never beauty-filtered.
"""
from pathlib import Path
import copy,hashlib,importlib.util,json,random,subprocess,sys

HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('paint_io',HERE.parent/'b2/build_experiments.py')
io=importlib.util.module_from_spec(spec);spec.loader.exec_module(io)
np=io.np;Image=io.Image;ImageOps=io.ImageOps;ImageFilter=io.ImageFilter
ROOT=io.ROOT;ASSET=ROOT/'assets/keepers/pilot-v3/b3f';T=ASSET/'templates'
SIZE=(1024,1280);YY,XX=np.mgrid[:1280,:1024]
BASES=['keeper_bust_v1','keeper_bust_b3_round','keeper_bust_b3f_heart','keeper_bust_b3f_tapered']
SEED=2026120804

def dump(p,d):io.dump(p,d)
def rgba(a):return io.rgba(a)
def gray(im):
 a=np.array(im).copy();a[:,:,:3]=np.asarray(ImageOps.grayscale(im))[:,:,None];return rgba(a)
def source(name):
 p=T/(name+'_source.png')
 if not p.exists():p=ROOT/'assets/keepers/pilot-v3/b3/templates'/(name+'_source.png')
 return io.normalized(Image.open(p))
def masked(im,mask):return io.masked(im,mask)
def tone(im,median=.5,mask=None):return io.tone(im,median,mask)

def place(im,width,center,register_blue=False):
 bbox=im.getchannel('A').getbbox()
 if bbox is None:raise ValueError('Empty component source')
 crop=im.crop(bbox);height=round(crop.height*width/crop.width)
 if register_blue:
  rgb=np.array(crop).astype(float)/255
  blue=np.clip((rgb[:,:,2]-rgb[:,:,0]-.004)/.015,0,1)*np.clip((rgb[:,:,2]-rgb[:,:,1]-.004)/.03,0,1)*rgb[:,:,3]
  ys,xs=np.mgrid[:crop.height,:crop.width]
  if blue.sum()<1:raise ValueError('Iris registration pigment not found')
  point=(float((xs*blue).sum()/blue.sum()),float((ys*blue).sum()/blue.sum()))
 else:point=(crop.width/2,crop.height/2)
 scale=width/crop.width;crop=crop.resize((width,height),Image.Resampling.LANCZOS)
 out=Image.new('RGBA',SIZE);out.paste(crop,(round(center[0]-point[0]*scale),round(center[1]-point[1]*scale)))
 return out

def translated(im,x=0,y=0):
 out=Image.new('RGBA',SIZE);out.paste(im,(x,y));return out

def asset(im,folder,name,order,channel='',role='color',prompt='none',bases=None,pattern=False):
 l=io.layer(im,folder,name,order,channel,role,prompt,bases or BASES)
 l['hair_pattern']=pattern
 e=io.FILES[l['art']];e['version']='v3-b3f-feminine';e['template']='res://assets/keepers/pilot-v3/b3f/templates/template_oval_source.png'
 e['source']='built-in image_gen shared component sources; documented extraction/registration; shared ingest fit/clean'
 return l

def main():
 io.ASSET=ASSET;io.PREP=ROOT/'.tools/art-work/v3/b3f';io.FILES={};io.COMMANDS=[]
 common=Path(subprocess.check_output(['git','rev-parse','--path-format=absolute','--git-common-dir'],cwd=ROOT,text=True).strip())
 io.GODOT=common.parent/'.tools/godot/Godot_v4.5.2-stable_win64_console.exe'
 live=json.loads((ROOT/'content/keeper_portraits.json').read_text());old={p['id']:p for p in live['parts']}
 parts=[]
 def part(id,name,slot,layers):
  p={'id':id,'name':name,'slot':slot,'frame_version':1,'starter':True,'entitlement':'',
     'compatible_bases':BASES,'excludes':[],'requires_anchors':[],'layers':layers}
  if id in old:
   assert old[id]['slot']==slot
   p['starter']=old[id]['starter'];p['entitlement']=old[id]['entitlement']
  parts.append(p);return p
 anchors={'frame':[0,0],'crown':[256,100],'eye_left':[205.5,274],'eye_right':[306.5,274],
  'nose':[256,341],'mouth':[256,395],'cheek_left':[177,344],'cheek_right':[335,344],
  'ear_left':[132,325],'ear_right':[377,325],'neck':[256,500],'shoulders':[256,555]}
 ear_region=np.maximum(io.ellipse(254,650,58,114,.16),io.ellipse(768,650,58,114,.16))
 ear_cut=np.maximum(io.ellipse(254,650,49,103,.10),io.ellipse(768,650,49,103,.10))
 # Only exposed neck/chest belongs to skin. Garments define shoulder silhouette;
 # clothing is required. This prevents naked shoulder strips when fabrics differ.
 body_region=(YY>=956)*io.ellipse(512,1090,260,370,.08)
 bases=[];masters=[];medians=[]
 for name in ['template_oval','template_round','template_heart','template_tapered']:
  im=source(name);masters.append(im)
  medians.append(float(np.median(io.lum(im)[440:870,350:675])))
 median=float(np.mean(medians))
 # Read the jaw edge from the paintings. This mask only separates occluding
 # garment pixels; it never draws, stretches or replaces facial anatomy.
 jaw_edges=[]
 for im in masters:
  soft=im.filter(ImageFilter.GaussianBlur(4));v=io.lum(soft)
  jaw_edges.append(np.argmin(np.diff(v,axis=0)[760:1010],axis=0)+760)
 jaw=np.max(np.stack(jaw_edges),axis=0).astype('float32')
 kernel=np.exp(-np.arange(-15,16,dtype=float)**2/(2*5**2));kernel/=kernel.sum()
 jaw=np.convolve(np.pad(jaw,15,mode='edge'),kernel,mode='valid')
 union_alpha=np.max(np.stack([np.array(im)[:,:,3]/255 for im in masters]),axis=0)
 face_occlusion=(YY<(jaw[None,:]+8))*union_alpha*(XX>275)*(XX<750)
 garment_front=1-face_occlusion
 garment_back=np.asarray(Image.fromarray((face_occlusion*255).astype('uint8')).filter(ImageFilter.MaxFilter(9)))/255
 Image.fromarray((face_occlusion*255).astype('uint8')).save(T/'garment_face_occlusion_mask.png')
 dump(T/'jaw_occlusion.json',{'method':'max source-painted lower-edge gradient across three bases; Gaussian radius5; overlap4px', 'jaw_y_source':jaw.tolist()})
 for index,(name,id,im)in enumerate(zip(['template_oval','template_round','template_heart','template_tapered'],BASES,masters)):
  head=(YY<964)*(1-ear_cut);skin=np.maximum(head,body_region)
  prompt='b3f_'+name.removeprefix('template_')
  layers=[asset(tone(im,median,body_region),'base',id+'_body_skin',20,'skin','base',prompt,[id]),
          asset(tone(im,median,head),'base',id+'_head_skin',50,'skin','base',prompt,[id])]
  v=io.lum(im);ink=np.zeros((1280,1024,4));ink[:,:,:3]=(53,40,62)
  ink[:,:,3]=np.array(im)[:,:,3]*np.clip((.47-v)/.20,0,.20)*np.maximum(skin,ear_region)
  layers.append(asset(rgba(ink),'base',id+'_soft_ink',51,role='ink',prompt=prompt,bases=[id]))
  # Preserve a low-opacity glaze from the actual warm source painting. The
  # recolorable skin/value layers remain neutral gray; source RGB is separate.
  layers.append(asset(masked(im,skin*.10),'base',id+'_source_warmth',58,role='shade',prompt=prompt,bases=[id]))
  bases.append(dict(id=id,name=['Soft oval adult','Rounded adult','Heart-shaped adult','Elegantly tapered adult'][index],frame_version=1,canvas=[512,640],anchors=anchors,layers=layers))
  im.save(T/(id+'_registered.png'))
 Image.fromarray((ear_region*255).astype('uint8')).save(T/'ear_mask.png')
 part('ears_human','Painted ears','ears',[asset(tone(masters[0],median,ear_region),'ears','ears_human_color',40,'skin',prompt='b3f_oval')])
 # Source-sheet rows were designed for a common registration, never one face.
 eyes=source('eyes')
 for row,id in enumerate(['eyes_almond','eyes_round','eyes_dreamy']):
  layers=[]
  for side,cx in [(0,411),(1,613)]:
   cut=eyes.crop((side*512,round(row*1280/3),(side+1)*512,round((row+1)*1280/3)))
   im=place(cut,146,(cx,548),True);a=np.array(im).astype(float)/255;v=io.lum(im)
   iris=np.clip((a[:,:,2]-a[:,:,0]-.004)/.015,0,1)*np.clip((a[:,:,2]-a[:,:,1]-.004)/.03,0,1)
   lid=(1-iris)*(v>.32)*(v<.73)*(a[:,:,0]>a[:,:,1]+.035)
   detail=(1-iris)*(1-lid)
   layers.append(asset(tone(im,median,lid),'eyes',id+f'_{side}_lid',69,'skin',prompt='b3_eyes'))
   layers.append(asset(masked(im,detail),'eyes',id+f'_{side}_detail',70,role='detail',prompt='b3_eyes'))
   selected=(iris>.5)&(a[:,:,3]>.5)
   if selected.sum()<20:raise ValueError('Insufficient actual iris pigment for stable independent recoloring')
   med=float(np.median(v[selected]))
   layers.append(asset(tone(im,med,iris),'eyes',id+f'_{side}_iris',71,'eye_left' if side==0 else 'eye_right',prompt='b3_eyes'))
  part(id,['Soft almond','Warm rounded','Relaxed narrow'][row],'eyes',layers)
 features=source('features')
 for col,id in enumerate(['brows_soft','brows_bold','brows_playful']):
  pair=Image.new('RGBA',SIZE)
  for side,cx in [(0,411),(1,613)]:
   x0=round(col*1024/3+side*1024/6);x1=round(col*1024/3+(side+1)*1024/6)
   pair.alpha_composite(place(features.crop((x0,0,x1,320)),130,(cx,485)))
  alpha=np.array(pair)[:,:,3]>128;med=float(np.median(io.lum(pair)[alpha]))
  part(id,['Soft arch','Steady straight','Asymmetric lift'][col],'brows',[
   asset(tone(pair,med),'brows',id+'_color',75,'hair_primary',prompt='b3_features')])
 for col,id in enumerate(['nose_soft','nose_broad_b3']):
  sheet=source('noses_v2');cut=sheet.crop((0,col*640,1024,(col+1)*640))
  im=place(cut,66 if col==0 else 84,(512,640))
  # Independently painted open bridge/underside marks replace hemisphere dabs.
  # Source alpha leaves the lit tip transparent; no synthetic anatomy.
  im=masked(gray(im),.72)
  part(id,'Soft nose' if col==0 else 'Broad soft nose','nose',[
   asset(tone(im,.85),'nose',id+'_color',80,'skin',prompt='b3_noses_v2')])
 mouths=[('mouth_smile',0,2),('mouth_beam_b3',1,2),('mouth_calm',2,2),('mouth_smirk',0,3)]
 for id,col,row in mouths:
  cut=features.crop((round(col*1024/3),row*320,round((col+1)*1024/3),(row+1)*320))
  im=place(cut,152,(512,790));v=io.lum(im)
  # Preserve actual teeth and deepest painted crease; the rest is lip pigment.
  fixed=((v>.67)&(YY<805))|(v<.25)
  vis=(np.array(im)[:,:,3]>128)&~fixed
  med=float(np.median(v[vis]))
  layers=[asset(tone(im,med,~fixed),'mouth',id+'_lip',84,'lip',prompt='b3_features')]
  detail=masked(im,fixed)
  if detail.getchannel('A').getbbox():layers.append(asset(detail,'mouth',id+'_detail',85,role='detail',prompt='b3_features'))
  part(id,{'mouth_smile':'Warm smile','mouth_beam_b3':'Cheerful open smile','mouth_calm':'Reserved','mouth_smirk':'Playful crooked smile'}[id],'mouth',layers)
 blush=features.crop((round(2*1024/3),320,1024,640));paint=Image.new('RGBA',SIZE)
 for side,cx in [(0,354),(1,670)]:
  cut=blush.crop((round(side*blush.width/2),0,round((side+1)*blush.width/2),blush.height))
  paint.alpha_composite(place(cut,108,(cx,689)))
 paint=masked(paint,.10)
 for base in bases:
  base['layers'].append(asset(masked(paint,.45),'base',base['id']+'_painted_warmth',59,role='shade',prompt='b3_features',bases=[base['id']]))
 part('rose_blush_b3','Soft painted blush','markings',[asset(paint,'markings','rose_blush_detail',59,role='shade',prompt='b3_features')])
 marks=source('marks')
 for row,id,name in [(0,'freckles_b3f','Soft scattered freckles'),(1,'beauty_marks_b3f','Quiet beauty marks')]:
  painting=Image.new('RGBA',SIZE)
  for side,cx in [(0,354),(1,670)]:
   cut=marks.crop((side*512,row*640,(side+1)*512,(row+1)*640))
   painting.alpha_composite(place(cut,105 if row==0 else 9,(cx,650 if row==0 else 714+side*12)))
  painting=masked(painting,.50 if row==0 else .70)
  part(id,name,'markings',[asset(painting,'markings',id+'_paint',88,role='detail',prompt='b3f_marks')])
 # Hair units share the same frame. No identity-specific complete portrait.
 old_pack=json.loads((ROOT/'content/keeper_portraits_v3_pilot.json').read_text());old_parts={p['id']:p for p in old_pack['parts']}
 for id,source_id in [('rear_waves','rear_waves'),('rear_curls','rear_puff_v3')]:
  p=old_parts[source_id];layers=[]
  for j,l in enumerate(p['layers']):
   im=Image.open(ROOT/l['art'].removeprefix('res://')).convert('RGBA')
   layers.append(asset(im,'hair',id+f'_piece{j}',l['order'],'hair_primary',prompt='phase_b_waves' if id=='rear_waves' else 'phase_b_puff',pattern=True))
  part(id,'Flowing waves' if id=='rear_waves' else 'Gathered coils','rear_hair',layers)
 hair=source('hair_short');a=np.array(hair).astype(float)/255
 secondary=np.clip((a[:,:,1]-a[:,:,0]-.015)/.06,0,1)*np.clip((a[:,:,2]-a[:,:,0]-.015)/.06,0,1)
 primary=1-secondary;back=YY<184;front=YY>=176
 hair_med=float(np.median(io.lum(hair)[np.array(hair)[:,:,3]>128]))
 layers=[]
 for label,mask,order in [('rear',back,10),('front',front,100)]:
  layers.append(asset(tone(hair,hair_med,mask*primary),'hair','rear_crop_'+label+'_primary',order,'hair_primary',prompt='b3_hair_short',pattern=True))
  layers.append(asset(tone(hair,hair_med,mask*secondary),'hair','rear_crop_'+label+'_secondary',order+.1,'hair_secondary',prompt='b3_hair_short'))
 part('rear_crop','Shaggy asymmetric crop','rear_hair',layers)
 # Existing painted knit, plus independently generated shared velvet/patchwork.
 knit=Image.open(ROOT/'assets/keepers/pilot-v3/clothing/knit_collar_v3_front_color.png').convert('RGBA')
 part('hearth_sweater','Soft collared knit','clothing',[
  asset(masked(knit,garment_back),'clothing','hearth_sweater_back',18,'cloth_primary',prompt='phase_b_knit'),
  asset(masked(knit,garment_front),'clothing','hearth_sweater_color',54,'cloth_primary',prompt='phase_b_knit')])
 for name,id,dy in [('outfit_velvet','midnight_lace',130),('outfit_patchwork','patchwork_cardigan_b3',160)]:
  im=translated(source(name),0,dy);a=np.array(im).astype(float)/255
  chroma=np.max(a[:,:,:3],axis=2)-np.min(a[:,:,:3],axis=2)
  detail=np.clip((chroma-.045)/.075,0,1)
  # Fixed warm lace/gold and colored patchwork stay out of the dye layer.
  med=float(np.median(io.lum(im)[(a[:,:,3]>.5)&(detail<.5)]))
  back=garment_back;front=garment_front;layers=[]
  for label,mask,order in [('back',back,18),('front',front,54)]:
   piece=masked(im,mask*(1-detail))
   if piece.getchannel('A').getbbox():layers.append(asset(tone(piece,med),'clothing',id+'_'+label+'_color',order,'cloth_primary',prompt='b3_'+name))
   fixed=masked(im,mask*detail)
   if fixed.getchannel('A').getbbox():layers.append(asset(fixed,'clothing',id+'_'+label+'_detail',order+.1,role='detail',prompt='b3_'+name))
  part(id,'Velvet and antique lace' if id=='midnight_lace' else 'Botanical patchwork cardigan','clothing',layers)
 for id,slot,dx,dy in [('round_glasses','glasses',0,14),('hoop_earrings','earrings',0,48),('smoky_pendant_v3','necklace',0,25)]:
  p=old_parts[id];layers=[]
  for j,l in enumerate(p['layers']):
   im=translated(Image.open(ROOT/l['art'].removeprefix('res://')).convert('RGBA'),dx,dy)
   # Candidate-only order95 lets foreground hair naturally cover jewelry and
   # glasses; preserve arms behind the face. See DIRECTION.md contract request.
   order=95 if l['order']>=100 else l['order']
   layers.append(asset(im,slot,id+f'_piece{j}',order,role='detail',prompt='phase_b_accessories'))
  part(id,p['name'],slot,layers)
 extras=source('extras');clip=place(extras.crop((0,0,1024,640)),110,(710,400))
 part('evening_clip','Antique moth clip','hair_clip',[asset(clip,'hair_clip','evening_clip_detail',130,role='detail',prompt='b3_extras')])
 horns=Image.new('RGBA',SIZE)
 for side,cx in [(0,350),(1,685)]:
  horns.alpha_composite(place(extras.crop((side*512,640,(side+1)*512,1280)),98,(cx,225)))
 part('little_horns','Soft crescent horns','head_feature',[asset(horns,'head_feature','little_horns_detail',120,role='detail',prompt='b3_extras')])
 for id,source_id in [('back_midnight','back_midnight'),('back_moss','back_sanctuary_v3')]:
  l=old_parts[source_id]['layers'][0];im=Image.open(ROOT/l['art'].removeprefix('res://')).convert('RGBA')
  part(id,'Plum paper' if id=='back_midnight' else 'Sanctuary painting','background',[
   asset(im,'background',id+'_painting',0,role='background',prompt='phase_b_paper' if id=='back_midnight' else 'none')])
 palettes=copy.deepcopy(live['palettes'])
 colors={'skin':palettes['tan_skin'],'hair_primary':palettes['ink'],'hair_secondary':palettes['rose'],
  'eye_left':palettes['forest'],'eye_right':palettes['forest'],'cloth_primary':palettes['plum'],'lip':[.59,.32,.36,1.]}
 default={'version':1,'base':BASES[0],'hair_pattern':'solid','colors':colors,'parts':{
  'ears':'ears_human','eyes':'eyes_almond','brows':'brows_soft','nose':'nose_soft','mouth':'mouth_smile',
  'rear_hair':'rear_waves','clothing':'midnight_lace','background':'back_midnight'}}
 def look(name,base=0,changes=None,colors=None,pattern='solid'):
  a=copy.deepcopy(default);a['base']=BASES[base];a['parts'].update(changes or {});a['colors'].update(colors or {});a['hair_pattern']=pattern
  return {'name':name,'appearance':a}
 review=[look('Shared pieces / soft oval'),look('Shared pieces / rounded',1),look('Shared pieces / heart',2),look('Shared pieces / tapered',3),
  look('Warm woodland / open smile',1,{'eyes':'eyes_round','mouth':'mouth_beam_b3','rear_hair':'rear_curls','clothing':'hearth_sweater','glasses':'round_glasses','markings':'freckles_b3f'}, {'skin':palettes['deep_skin'],'cloth_primary':palettes['moss']}),
  look('Reserved / shaggy alternative',3,{'eyes':'eyes_dreamy','brows':'brows_bold','nose':'nose_broad_b3','mouth':'mouth_calm','rear_hair':'rear_crop','clothing':'patchwork_cardigan_b3','head_feature':'little_horns'}, {'hair_secondary':palettes['teal']},'solid'),
  look('Mischievous / carnival',2,{'eyes':'eyes_round','brows':'brows_playful','mouth':'mouth_smirk','rear_hair':'rear_curls','clothing':'patchwork_cardigan_b3','hair_clip':'evening_clip','markings':'rose_blush_b3'}, {'hair_primary':palettes['teal'],'hair_secondary':palettes['rose'],'cloth_primary':palettes['lilac']},'split'),
  look('Confident / strong brow',0,{'eyes':'eyes_dreamy','brows':'brows_bold','mouth':'mouth_smirk','rear_hair':'rear_crop','clothing':'midnight_lace','markings':'beauty_marks_b3f'}, {'hair_primary':palettes['copper'],'cloth_primary':palettes['ink']})]
 controls=[]
 for i,b in enumerate(BASES):
  for h in ['rear_waves','rear_curls','rear_crop']:controls.append(look(f'{b} / shared {h}',i,{'rear_hair':h}))
 for g in ['midnight_lace','hearth_sweater','patchwork_cardigan_b3']:
  for i in range(len(BASES)):controls.append(look(f'Same outfit {g} / base{i+1}',i,{'clothing':g}))
 for e,b,n,m in [('eyes_almond','brows_soft','nose_soft','mouth_smile'),('eyes_round','brows_playful','nose_broad_b3','mouth_beam_b3'),('eyes_dreamy','brows_bold','nose_soft','mouth_calm'),('eyes_almond','brows_playful','nose_broad_b3','mouth_smirk')]:
  controls.append(look('Face parts only / '+m,changes={'eyes':e,'brows':b,'nose':n,'mouth':m}))
 expressions=controls[-4:]
 anatomy=[look('Shared updo / '+base,i,{'rear_hair':'rear_curls','clothing':'hearth_sweater'})for i,base in enumerate(BASES)]
 makeup=[look('Bare painted skin'),look('Soft blush',changes={'markings':'rose_blush_b3'}),
  look('Freckles',changes={'markings':'freckles_b3f'}),look('Beauty marks',changes={'markings':'beauty_marks_b3f'}),
  look('Berry lipstick',colors={'lip':[.45,.19,.27,1.]}),look('Soft peach lips',colors={'lip':[.69,.41,.37,1.]})]
 # Mirror the existing editor's Surprise policy: required/hair always; extras
 # 30%; actual UI skin swatches, other named palette colors,70% matched irises.
 rng=random.Random(SEED);random_looks=[];draws=[]
 skin_ids=['cream_skin','tan_skin','deep_skin','violet_skin','blue_skin','ivory','snow','moss','teal','lilac','rose','cobalt']
 other_ids=[id for id in palettes if not id.endswith('_skin')]
 for i in range(24):
  a=copy.deepcopy(default);a['base']=rng.choice(BASES);a['parts']={};selected={}
  for slot,rule in live['slots'].items():
   choices=sorted([p['id']for p in parts if p['slot']==slot and p['starter'] and a['base']in p['compatible_bases']])
   if not choices:continue
   chance=1 if rule['required']or slot in ['rear_hair','front_hair']else .3
   if rng.random()<chance:a['parts'][slot]=rng.choice(choices)
  a['hair_pattern']=rng.choice(live['hair_patterns'])
  for channel in colors:
   id=rng.choice(skin_ids if channel=='skin'else other_ids);a['colors'][channel]=palettes[id];selected[channel]=id
  if rng.random()<.7:a['colors']['eye_right']=copy.deepcopy(a['colors']['eye_left']);selected['eye_right']=selected['eye_left']
  random_looks.append({'name':f'Random {i+1:02d}','appearance':a})
  draws.append({'index':i+1,'palette_ids':selected,'appearance':a})
 catalog={'version':1,'provenance':'keeper-feminine-first-b3f','manifest':'res://'+(HERE/'manifest.json').relative_to(ROOT).as_posix(),
  'bases':bases,'parts':parts,'slots':copy.deepcopy(live['slots']),'hair_patterns':copy.deepcopy(live['hair_patterns']),
  'palettes':palettes,'default_appearance':default,'review_looks':review,'expression_looks':expressions,
  'controlled_looks':controls,'random_looks':random_looks,'makeup_looks':makeup,'anatomy_looks':anatomy}
 # Color extraction can leave only stray alpha pixels in a nominal sublayer
 # (e.g. a closed mouth has no actual teeth). Match the shared validator's
 # sample, record the omitted debris, and keep every selectable PART/draw.
 omitted=[]
 for item in bases+parts:
  kept=[]
  for layer in item['layers']:
   p=ROOT/layer['art'].removeprefix('res://');alpha=np.array(Image.open(p))[:,:,3].reshape(-1)
   if not np.any(alpha[::max(1,len(alpha)//20000)]):
    omitted.append({'file':layer['art'],'nonzero_pixels':int(np.count_nonzero(alpha)),
      'reason':'empty at shared contract sample after fit/clean; no component/recipe removed'})
   else:kept.append(layer)
  if not kept:raise ValueError('Cannot omit a complete selectable component: '+item['id'])
  item['layers']=kept
 dump(HERE/'omitted-empty-sublayers.json',omitted)
 used={l['art']for section in ['bases','parts']for p in catalog[section]for l in p['layers']}
 manifest=[]
 for path in sorted(used):
  e=copy.deepcopy(io.FILES[path]);e['parts']=[p['id']for p in parts if any(l['art']==path for l in p['layers'])];manifest.append(e)
 dump(HERE/'catalog.json',catalog);dump(HERE/'manifest.json',{'files':manifest})
 random_record={'seed':SEED,'count':24,'policy':'ordinary editor Surprise-style sampling; zero aesthetic rejection/resampling',
  'invalid_attempts':[],'draws':draws,'inventory_ids':sorted(p['id']for p in parts),'bases':BASES}
 dump(HERE/'random-recipes.json',random_record)
 frozen=HERE/'random-first-recipes.json'
 if not frozen.exists():dump(frozen,random_record)
 elif json.loads(frozen.read_text())['draws']!=draws:
  raise ValueError('Frozen feminine-first deck changed; explicitly version any new inventory/seed')
 dump(T/'registration.json',{'source_canvas':[1024,1280],'logical_canvas':[512,640],'anchors_logical':anchors,
  'skin_median':median,'skin_body':'exposed neck/chest only; required garments supply shoulder silhouette',
  'eye_registration':'source blue-gray iris pigment centroid; each eye uniformly scaled then translated to shared anchor',
  'face_policy':'all options shared across four feminine adult bases; no gender locks or face-specific exclusions',
  'source_policy':'templates/components painted separately; concept portraits never decomposed',
  'layers':len(manifest),'parts':len(parts)})
 dump(HERE/'preparation.json',{'operations':io.COMMANDS,'seed':SEED,'limits':['no face warps','no runtime/save/device changes','candidate only'],
  'body_mask':'feathered ear separation and exposed neck ellipse; source-gradient jaw occlusion for garments',
  'accessory_order_proposal':'front glasses/earrings/necklace95 before foreground hair100; candidate only, not yet an app contract',
  'nose':'separately generated open bridge/underside marks; source alpha*.72; shared placement512,640; widths66/84; ramp reference.85',
  'garment_translation':{'velvet_y':130,'patchwork_y':160},
  'eyes':'iris centroid registration and source-color masks; lid shadows use skin, actual sclera/lashes/pupils stay untinted'})
 print('B3 built:',len(bases),'bases,',len(parts),'parts,',len(manifest),'layers,24 unfiltered seeded draws')

if __name__=='__main__':main()
