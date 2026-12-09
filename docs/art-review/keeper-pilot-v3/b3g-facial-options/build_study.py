"""Small additive adult facial/makeup study. Existing components are read-only."""
from pathlib import Path
import copy,hashlib,importlib.util,random,subprocess
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('p',HERE.parent/'b3f-production/build_pack.py');p=importlib.util.module_from_spec(spec);spec.loader.exec_module(p)
np=p.np;Image=p.Image;ROOT=p.ROOT;ASSET=ROOT/'assets/keepers/pilot-v3/facial-options-v1'
COLORS={'makeup_liner':[.12,.075,.16,1.],'makeup_shadow':[.43,.24,.40,1.],'makeup_lashes':[.10,.065,.12,1.],'makeup_blush':[.70,.28,.36,1.]}
def sha(f):return hashlib.sha256(f.read_bytes()).hexdigest()
def snapshot():return{x.relative_to(ROOT).as_posix():sha(x)for x in(ROOT/'assets/keepers/pilot-v3').rglob('*')if x.is_file()and ASSET not in x.parents}
def main():
 before=snapshot();previous=HERE.parent/'b3f-production/proportions';c=p.read(previous/'catalog.json');old_manifest={e['file']:e for e in p.read(previous/'manifest.json')['files']}
 p.io.ASSET=ASSET;p.io.PREP=ROOT/'.tools/art-work/v3/facial-options';p.io.FILES={};p.io.COMMANDS=[]
 common=Path(subprocess.check_output(['git','rev-parse','--path-format=absolute','--git-common-dir'],cwd=ROOT,text=True).strip());p.io.GODOT=common.parent/'.tools/godot/Godot_v4.5.2-stable_win64_console.exe'
 for slot in ['makeup_liner','makeup_shadow','makeup_lashes','makeup_blush','facial_shading']:c['slots'][slot]={'required':False}
 c['default_appearance']['colors'].update(copy.deepcopy(COLORS))
 for section in c:
  if section.endswith('_looks'):
   for look in c[section]:look['appearance']['colors'].update(copy.deepcopy(COLORS))
 def part(id,name,slot,layers):
  obj={'id':id,'name':name,'slot':slot,'frame_version':1,'starter':True,'entitlement':'','compatible_bases':p.BASES,'excludes':[],'requires_anchors':[],'layers':layers};c['parts'].append(obj);return obj
 raw=Image.open(ASSET/'source/feature-study.png').convert('RGBA');w,h=raw.size
 noses=['nose_straight_b3g','nose_round_b3g','nose_sculpted_b3g'];mouths=['mouth_cupid_b3g','mouth_plush_b3g','mouth_asymmetric_b3g']
 for i,id in enumerate(noses):
  cut=raw.crop((int(i*w/3+50),120,int((i+1)*w/3-50),570));im=p.b.place(cut,150,(512,635));vis=np.asarray(im)[:,:,3]>80
  layer=p.layer(p.io.tone(im,float(np.median(p.io.lum(im)[vis]))),'nose',id,80,'skin',prompt='b3g_features')
  part(id,['Defined straight nose','Soft rounded nose','Sculpted tapered nose'][i],'nose',[layer])
 for i,id in enumerate(mouths):
  cut=raw.crop((int(i*w/3),600,int((i+1)*w/3),h));a=np.asarray(cut).astype(float)/255
  pigment=np.clip((a[:,:,2]-a[:,:,1]+.01)/.04,0,1);cut=p.io.masked(cut,pigment)
  im=p.b.place(cut,174,(512,790));vis=np.asarray(im)[:,:,3]>80
  layer=p.layer(p.io.tone(im,float(np.median(p.io.lum(im)[vis]))),'mouth',id,84,'lip',prompt='b3g_features')
  part(id,['Plush cupid bow','Confident full lips','Asymmetric full smile'][i],'mouth',[layer])
 cosmetic=Image.open(ASSET/'source/cosmetic-study.png').convert('RGBA');cw,ch=cosmetic.size
 for row,slot,order,width,cy in [(0,'makeup_shadow',68,176,516),(1,'makeup_liner',72,177,539),(2,'makeup_lashes',73,178,533)]:
  combined=Image.new('RGBA',p.SIZE)
  for side,cx in [(0,411),(1,613)]:
   cut=cosmetic.crop((round(side*cw/2),round(row*ch/3),round((side+1)*cw/2),round((row+1)*ch/3)))
   # Register visible pigment, not near-transparent generation debris that can
   # shift the alpha bounding-box center and leave lashes floating above lids.
   pixels=np.array(cut);bad=(pixels[:,:,0]>225)&(pixels[:,:,1]<60)&(pixels[:,:,2]<60)
   pixels[(pixels[:,:,3]<10)|bad,3]=0;pixels[pixels[:,:,3]==0,:3]=0;cut=Image.fromarray(pixels)
   combined.alpha_composite(p.b.place(cut,width,(cx,cy)))
  visible=np.asarray(combined)[:,:,3]>80;med=float(np.median(p.io.lum(combined)[visible]));color=p.io.tone(combined,med)
  for strength in [.25,.55,1.]:
   id=slot+'_'+str(round(strength*100))+'_b3g';layer=p.layer(p.io.masked(color,strength),slot,id,order,slot,prompt='b3g_cosmetics');part(id,slot.replace('_',' ').title()+' '+str(round(strength*100))+'%',slot,[layer])
 # Reuse the approved local glaze; no new blush/shading source generation.
 existing=next(x for x in c['parts']if x['id']=='localized_planes_exp')
 part('shading_local_b3g','Localized planes, independent slot','facial_shading',copy.deepcopy(existing['layers']))
 glaze=Image.open(p.path(existing['layers'][0]['art'])).convert('RGBA');vis=np.asarray(glaze)[:,:,3]>4;glaze=p.io.tone(glaze,float(np.median(p.io.lum(glaze)[vis])))
 for strength in [.25,.55,1.]:
  id='makeup_blush_'+str(round(strength*100))+'_b3g';layer=p.layer(p.io.masked(glaze,strength),'makeup_blush',id,63,'makeup_blush',prompt='proportion_local_shading');part(id,'Independent blush '+str(round(strength*100))+'%','makeup_blush',[layer])
 preferred=p.read(previous/'approved-presets.json')['presets'];base=copy.deepcopy(next(x['appearance']for x in preferred if x['id']==p.BASES[0]+'_larger'));base['colors'].update(copy.deepcopy(COLORS));base['parts'].pop('markings',None);base['parts']['facial_shading']='shading_local_b3g'
 def look(name,base_id=p.BASES[0],nose=None,mouth=None,cosmetics=None,lipstick=None,eye=None,freckles=False):
  a=copy.deepcopy(base);a['base']=base_id
  if nose:a['parts']['nose']=nose
  if mouth:a['parts']['mouth']=mouth
  if eye:a['parts']['eyes']=eye
  for slot,strength in(cosmetics or {}).items():
   if strength:a['parts'][slot]=slot+'_'+str(round(strength*100))+'_b3g'
  if lipstick:
   color,amount=lipstick;a['colors']['lip']=[a['colors']['lip'][i]*(1-amount)+color[i]*amount for i in range(3)]+[1.]
  if freckles:a['parts']['markings']='freckles'
  return{'name':name,'appearance':a,'review_controls':{'cosmetics':cosmetics or {},'lipstick':lipstick,'note':'proof recipes bake discrete source alpha / lip color blend; not a shipping save contract'}}
 c['nose_looks']=[look(b+'/'+id,b,nose=id)for b in p.BASES for id in ['nose_soft_defined_exp']+noses]
 c['lip_looks']=[look(b+'/'+id,b,mouth=id)for b in p.BASES for id in ['mouth_smile_fuller_exp']+mouths]
 c['makeup_looks']=[look('No additional makeup')]
 for slot in COLORS:
  for strength in [.25,.55,1.]:c['makeup_looks'].append(look(slot+'/'+str(strength),cosmetics={slot:strength}))
 for amount in [.25,.55,1.]:c['makeup_looks'].append(look('Lipstick/'+str(amount),lipstick=([.38,.09,.23],amount)))
 for strength in [.25,.55,1.]:c['makeup_looks'].append(look('Combined/'+str(strength),cosmetics={slot:strength for slot in COLORS},lipstick=([.38,.09,.23],strength)))
 c['makeup_looks'].append(look('Freckles with independent makeup',cosmetics={slot:.55 for slot in COLORS},freckles=True))
 c['cosmetic_cross_looks']=[look(b+'/'+eye+'/'+str(strength),b,nose=noses[0],mouth=mouths[0],eye=eye,cosmetics={slot:strength for slot in COLORS})for b in p.BASES for eye in ['eyes_almond_larger_exp','eyes_round_taller_exp','eyes_dreamy_taller_exp']for strength in [.25,.55,1.]]
 rng=random.Random(2026120806);c['facial_random_looks']=[]
 for i in range(24):
  a=look('Seed2026120806 draw%02d'%(i+1),rng.choice(p.BASES),nose=rng.choice(noses),mouth=rng.choice(mouths),cosmetics={slot:rng.choice([0,.25,.55,1.])for slot in COLORS})
  c['facial_random_looks'].append(a)
 c['recolor_looks']=[]
 for base_id in p.BASES:
  for name,colors in [('Mauve rose',COLORS),('Forest bronze',{'makeup_liner':[.13,.24,.15,1.],'makeup_shadow':[.36,.44,.25,1.],'makeup_lashes':[.15,.08,.08,1.],'makeup_blush':[.74,.43,.30,1.]})]:
   item=look(base_id+'/'+name,base_id,cosmetics={slot:.55 for slot in COLORS});item['appearance']['colors'].update(copy.deepcopy(colors));c['recolor_looks'].append(item)
 c['preset_looks']=[]
 for preset in preferred:
  a=copy.deepcopy(preset['appearance']);a['colors'].update(copy.deepcopy(COLORS));c['preset_looks'].append({'name':preset['id'],'appearance':a})
 c['review_looks']=[look('Adult option '+str(i+1),p.BASES[i%4],nose=noses[i%3],mouth=mouths[i%3],cosmetics={slot:.55 for slot in COLORS},lipstick=([.38,.09,.23],.55))for i in range(6)]
 c['manifest']=p.res(HERE/'manifest.json');c['provenance']='b3g-additive-adult-features-and-cosmetics-proof'
 active={l['art']for group in ['bases','parts']for item in c[group]for l in item['layers']};entries=[copy.deepcopy(p.io.FILES[x]if x in p.io.FILES else old_manifest[x])for x in sorted(active)]
 for e in entries:
  e['parts']=[item['id']for item in c['parts']if any(l['art']==e['file']for l in item['layers'])]
  if e['file']in p.io.FILES:e['version']='b3g-adult-facial-study-v1'
 p.dump(HERE/'catalog.json',c);p.dump(HERE/'manifest.json',{'files':entries})
 after=snapshot();assert before==after,'Existing assets changed'
 p.dump(HERE/'preservation.json',{'passed':before==after,'files':len(before),'sha256':before})
 p.dump(HERE/'parameters.json',{'nose_crop_xy':[50,120,-50,570],'nose_width_center':[150,512,635],'mouth_crop_y':[600,h],'mouth_width_center':[174,512,790],'lip_pigment':'clamp((B-G+.01)/.04)','cosmetic_rows':'shadow / liner / lashes; source pair combined before tint','strengths':[0,.25,.55,1.],'seed':2026120806,'sources':{f.name:sha(f)for f in(ASSET/'source').glob('*.png')},'policy':'new study only; no approved head/hair/clothing regenerated'})
 prompts=p.read(ROOT/'docs/keeper_v3_art_prompts.json')
 for file,key in [('source-receipt.json','b3g_features'),('cosmetic-source-receipt.json','b3g_cosmetics')]:prompts[key]=p.read(HERE/file)['prompt']
 p.dump(ROOT/'docs/keeper_v3_art_prompts.json',prompts)
 print('B3g study:',len(c['parts']),'parts,',len(entries),'active layers; preserved',len(before),'existing asset files')
if __name__=='__main__':main()
