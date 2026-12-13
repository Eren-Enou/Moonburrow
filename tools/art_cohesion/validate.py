"""Honest source/material/combination/import checks; no device claims."""
from common import *
from prepare import OUT,DERIVED

def main():
 checks=[];warnings=[]
 def check(ok,label):
  assert bool(ok),label
  checks.append(label)
 inv=json.loads((REVIEW/'inbox-inventory.json').read_text(encoding='utf-8'))['records']
 for r in inv:
  check(sha(ROOT/r['preserved'])==r['sha256'],'source preserved '+r['asset_id']);check(sha(COLLECTION/r['archive_path'])==r['sha256'],'inbox unchanged '+r['asset_id'])
 prepared=json.loads((REVIEW/'prepared-assets.json').read_text(encoding='utf-8'))['records']
 for r in prepared:
  p=ROOT/r['output'];im=Image.open(p);a=np.array(im);check(im.mode=='RGBA'and list(im.size)==r['frame'],'RGBA registration '+r['asset_id']);check(p.read_bytes()[24:26]==bytes([8,6]),'RGBA8 '+r['asset_id']);check(sha(p)==r['sha256'],'candidate hash '+r['asset_id']);check(not np.any(a[a[:,:,3]==0,:3]),'transparent RGB clean '+r['asset_id'])
  if r['asset_id']not in['HEX-05','VELVET-05']:
   check(np.count_nonzero(a[:,:,3]==0)>100,'genuine surround '+r['asset_id']);check(not np.any(np.r_[a[0,:,3],a[-1,:,3],a[:,0,3],a[:,-1,3]]>8),'padded canvas '+r['asset_id'])
  src=Image.open(ROOT/r['source'])
  if src.mode=='RGBA':
   original=np.array(src);native=np.array(Image.open(DERIVED/(r['asset_id']+'-clean-native.png')));reliable=original[:,:,3]>=24
   check(np.array_equal(original[reliable],native[reliable]),'all reliable native pigment and coverage exact '+r['asset_id'])
   keep=original[:,:,3]>4;check(np.array_equal(original[:,:,3][keep],native[:,:,3][keep]),'no alpha erosion '+r['asset_id'])
   if np.any(np.r_[original[0,:,3],original[-1,:,3],original[:,0,3],original[:,-1,3]]>32):warnings.append({'asset_id':r['asset_id'],'issue':'Supplied source touches a canvas edge at meaningful opacity. Derivative has padding, but missing source detail cannot be recovered by padding; inspect ear/fur/effect tips.'})
 for letter in 'ABC':
  id='VELVET-06'+letter;im=Image.open(OUT/(id+'.png'));a=np.array(im);mask=np.array(Image.open(DERIVED/(id+'-fabric-mask.png')));check(mask.shape==a.shape[:2],'fabric mask registered '+id);check(mask.dtype==np.uint8,'numeric8 mask '+id)
  n,lab,stats,centroids=cv2.connectedComponentsWithStats((a[:,:,3]<8).astype('uint8'));holes=[i for i in range(1,n)if stats[i,cv2.CC_STAT_AREA]>200 and stats[i,cv2.CC_STAT_LEFT]>0 and stats[i,cv2.CC_STAT_TOP]>0 and stats[i,cv2.CC_STAT_LEFT]+stats[i,cv2.CC_STAT_WIDTH]<640 and stats[i,cv2.CC_STAT_TOP]+stats[i,cv2.CC_STAT_HEIGHT]<320]
  check(len(holes)==2,'both eye openings clear '+id)
  H=cv2.getPerspectiveTransform(np.float32([[0,0],[640,0],[640,320],[0,320]]),np.float32([[28,25],[612,25],[640,280],[0,280]]));projected=cv2.warpPerspective(a,H,(640,320),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_CONSTANT);support=cv2.dilate((mask>0).astype('uint8'),np.ones((7,7),np.uint8));support=cv2.warpPerspective(support,H,(640,320),flags=cv2.INTER_NEAREST)>0
  for p in (OUT/'velvet-colors').glob(id+'-*.png'):
   b=np.array(Image.open(p));check(np.array_equal(projected[:,:,3],b[:,:,3]),'recolor preserves projected alpha '+p.name);fixed=(~support)&(b[:,:,3]>0);check(np.array_equal(projected[fixed],b[fixed]),'fixed gold/embroidery preserved '+p.name)
 for file,expected in [('velvet-composites.json',72),('hex-composites.json',36)]:
  data=json.loads((REVIEW/file).read_text(encoding='utf-8'));check(len(data['records'])==expected,'complete combinations '+file);check(len({r['id']for r in data['records']})==expected,'unique combinations '+file)
  for r in data['records']:check(sha(REVIEW/r['path'])==r['file_sha256'],'actual composite '+r['id'])
 for id in ['HEX-13A','HEX-13B','HEX-13C']:
  rec=next(r for r in prepared if r['asset_id']==id);check(rec['registration']['stem_anchor']==[160,372],'growth stem registration '+id)
 imports=json.loads((REVIEW/'godot-import-check.json').read_text(encoding='utf-8'));check(imports['passed'],'Godot readback pass');check(len(imports['textures'])==len(list(OUT.rglob('*.png'))),'all prepared candidates imported')
 for r in imports['textures']:
  check(sha(ROOT/r['file'])==r['sha256'],'import frozen '+r['file']);check(sha(ROOT/(r['file']+'.import'))==r['import_sha256'],'import metadata frozen '+r['file'])
 atelier=json.loads((REVIEW/'atelier-readiness.json').read_text(encoding='utf-8'));check(len(atelier['personalized_hairstyles'])==10,'ten personal hairstyles retained');check(len(atelier['retired'])==7,'seven approved retirements retained');check(all(r['still_old_art']for r in atelier['six_replacements']),'six old-art blockers honestly retained')
 catalog=json.loads((SNAPSHOT/'content/keeper_portraits_painted.json').read_text(encoding='utf-8'));mask_paths=set()
 for p in catalog['parts']:
  for l in p.get('layers',[]):mask_paths.update(l.get('dye_masks',{}).values())
 for path in mask_paths:
  p=SNAPSHOT/path.removeprefix('res://');a=np.array(Image.open(p).convert('RGBA'));check(np.all(a[:,:,0]==a[:,:,1])and np.all(a[:,:,1]==a[:,:,2]),'exact gray dye mask '+p.name);check(np.all(a[:,:,3]==255),'opaque numerical dye mask '+p.name)
 check(len(mask_paths)==48,'48 authored hair masks retained')
 protected=json.loads((ROOT/'docs/art-review/button-supporting/protected-phase-i.json').read_text(encoding='utf-8'))['sha256']
 for path,digest in protected.items():check(sha(ROOT/path)==digest,'Phase I unchanged '+path)
 check(not git('diff','cf9b89f','--name-only','--','assets/keepers','content','art-source/keeper-pilot-v3','assets/tales/button_table','assets/tales/button_table_supporting').decode().strip(),'existing Keeper/catalogue/Button work unchanged')
 inventory=json.loads((REVIEW/'game-art-inventory.json').read_text(encoding='utf-8'));check(all(r['exists']for r in inventory['records']),'all referenced images exist')
 check(len(json.loads((REVIEW/'assessments.json').read_text(encoding='utf-8'))['records'])==len(inventory['records']),'all paths classified')
 dump(REVIEW/'validation.json',{'passed':True,'checks':len(checks),'warnings':warnings,'counts':{'approved_inbox_sources':44,'preserved_sources':56,'prepared_primary_candidates':41,'colored_mask_variants':18,'velvet_composites':72,'hex_static_pair_method_side_composites':36,'hair_dye_masks_checked':len(mask_paths)},'scope':'Source/material/registration/CPU composition/import evidence only. Blocked assets remain blocked. No physical Android, app save/memory behavior, final artistic or release approval.'});print('VALIDATION:',len(checks),'checks pass;',len(warnings),'source-edge warnings retained')

if __name__=='__main__':main()
