from common import *
import copy,shutil

def main():
 visual=STAGE/'visual-application';data=json.loads((visual/'content/keeper_portraits_painted.json').read_text());base=copy.deepcopy(data['review_looks'][0]['appearance']);looks=[]
 def add(label,a):looks.append({'name':label,'appearance':copy.deepcopy(a)})
 face=copy.deepcopy(base)
 for slot in ['rear_hair','front_hair','fringe','glasses','head_feature','earrings','hair_clip','necklace','choker']:face['parts'].pop(slot,None)
 for c in face.get('cosmetics',{}).values():c['amount']=0
 for head in data['bases']:
  a=copy.deepcopy(face);a['base']=head['id'];add('HEAD '+head['name']+' / Larger',a)
 for skin in ['cream_skin','tan_skin','deep_skin','violet_skin','blue_skin']:
  a=copy.deepcopy(base);a['colors']['skin']=data['palettes'][skin];add('SKIN '+skin,a)
 for hair in [p for p in data['parts']if p['slot']=='rear_hair']:
  a=copy.deepcopy(base);a['parts']['rear_hair']=hair['id'];a['hair_pattern']='split';a['colors']['hair_primary']=data['palettes']['teal'];a['colors']['hair_secondary']=data['palettes']['rose'];add('HAIR '+hair['name'],a)
 for slot in ['eyes','brows','mouth']:
  for part in [p for p in data['parts']if p['slot']==slot]:
   a=copy.deepcopy(face);a['parts'][slot]=part['id'];add(slot.upper()+' '+part['name'],a)
 for role in ['shadow','liner','lashes']:
  for style in data['cosmetics'][role]['styles']:
   a=copy.deepcopy(face);a['cosmetics'][role]={'style':style['id'],'amount':1.0,'color':[.20,.10,.30,1.]};add('MAKEUP '+style['id'],a)
 for id in ['front_parted','ears_elf','celestial_drape','mosswild_collar']:
  p=next(x for x in data['parts']if x['id']==id);a=copy.deepcopy(base);a['parts'][p['slot']]=id;add('COMPAT '+id,a)
 for head in data['bases'][1:]:
  for hair in [p for p in data['parts']if p['slot']=='rear_hair']:
   a=copy.deepcopy(base);a['base']=head['id'];a['parts']['rear_hair']=hair['id'];add('HAIR/HEAD '+head['name']+' / '+hair['name'],a)
 for id in ['back_prism','back_moss']:
  a=copy.deepcopy(base);a['parts']['background']=id;add('MISSING BACKDROP '+id,a)
 for part in data['parts']:
  if part['slot']not in ['glasses','earrings','head_feature','necklace','hair_clip','choker']:continue
  a=copy.deepcopy(base)
  for slot,id in list(a['parts'].items()):
   if id in part.get('excludes',[]):a['parts'].pop(slot)
  a['parts'][part['slot']]=part['id'];add('ACCESSORY '+part['name'],a)
 data['phase3_audit']=looks
 catalog=STAGE/'keeper-audit-catalog.json';dump(catalog,data)
 shutil.copyfile(catalog,visual/'content/phase3-keeper-audit.json')
 folder=OUT/'keeper';folder.mkdir(parents=True,exist_ok=True)
 dump(folder/'recipes.json',{'source_catalog_sha256':sha(visual/'content/keeper_portraits_painted.json'),'source_commit':'81cd9aa','synthetic':True,'preferred_face':'Larger is retained in default probe; individual size variants deliberately labelled in component comparisons','looks':looks})
 # Use the exact current catalogue compositor; no image geometry invented here.
 log=STAGE/'keeper-render.log'
 with log.open('w',encoding='utf-8')as f:r=subprocess.run([str(engine()),'--headless','--audio-driver','Dummy','--path',str(visual),'--script','res://tools/keeper_review_raster.gd','--',str(folder/'audit-sheet.png'),'.5','8','catalog=res://content/phase3-keeper-audit.json','section=phase3_audit'],stdout=f,stderr=subprocess.STDOUT,timeout=240)
 text=log.read_text(encoding='utf-8',errors='replace');assert r.returncode==0 and not any(e in text for e in ['SCRIPT ERROR','Could not rasterize','Could not read dye mask']),text[-3000:]
 sheet=Image.open(folder/'audit-sheet.png').convert('RGBA')
 for i,look in enumerate(looks):
  x=12+(i%8)*268;y=12+(i//8)*332;im=sheet.crop((x,y,x+256,y+320));save(folder/'portraits'/f'{i:02}.png',im)
  if i<4 or look['name'].startswith('MAKEUP'):
   crop=im.crop((57,68,200,225)).resize((429,471),Image.Resampling.NEAREST);save(folder/'details'/f'{i:02}.png',crop)
 # Reuse the existing localized blush correction, without activating a catalogue.
 correction=ROOT/'assets/art-prepared/atelier-corrections-v1/blush_soft_b3h.png';old=visual/data['cosmetics']['blush']['styles'][0]['art'].removeprefix('res://')
 assert Image.open(old).size==Image.open(correction).size
 save(folder/'blush-before.png',Image.open(old));save(folder/'blush-corrected-existing.png',Image.open(correction))
 aa=np.array(Image.open(old));bb=np.array(Image.open(correction));changed=np.any(aa!=bb,axis=2);yy,xx=np.where(changed);outside=np.ones(changed.shape,bool);outside[617:667,398:430]=False;assert np.array_equal(aa[outside],bb[outside])
 dump(folder/'correction-proposal.json',{'runtime_allowlist':[],'source_reference':data['cosmetics']['blush']['styles'][0]['art'],'old_sha256':sha(old),'existing_corrected_resource':correction.relative_to(ROOT).as_posix(),'corrected_sha256':sha(correction),'same_frame':list(Image.open(old).size),'changed_RGBA_pixels':int(changed.sum()),'changed_bbox':[int(xx.min()),int(yy.min()),int(xx.max())+1,int(yy.max())+1],'outside_documented_rectangle_exact':True,'prior_evidence':'docs/art-review/cohesion-2026-12-13/blush-correction-check.json; 419 pixels above alpha4 plus faint tail intentionally removed','scope':'Existing localized correction reused for review/future complete candidate. No catalogue activation or repainting.'})
 print(len(looks),'actual-catalogue portraits and detail probes rendered; Larger direction and personalized styles retained.')

if __name__=='__main__':main()
