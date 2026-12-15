"""Source preservation, gates, masks, layout and actual compositor evidence."""
from common import *

def main():
 checks=[]
 def check(ok,label):assert bool(ok),label;checks.append(label)
 reconciliation=json.loads((REVIEW/'central-reconciliation.json').read_text(encoding='utf-8'));check(reconciliation['prior_sources_found']==56,'all prior source bytes reconciled')
 for r in reconciliation['records']:
  if r['bytes_verified_here']:check(sha(CENTRAL/r['file'])==r['sha256'],'central original '+r['file'])
 records=json.loads((REVIEW/'prepared-assets.json').read_text(encoding='utf-8'))['records'];check(len(records)==20,'20 newly prepared approved-source assets')
 for r in records:
  check(r['source_path'].startswith('approved/'),'approved source gate '+r['asset_id']);check('fp3'not in r['source_path'],'no FP3 promotion '+r['asset_id']);check('MOREL-05'not in r['source_path'],'no mature garden export')
  p=ROOT/r['output'];im=Image.open(p);a=np.array(im);check(im.mode=='RGBA'and list(im.size)==r['frame'],'frame '+r['asset_id']);check(sha(p)==r['sha256'],'prepared hash '+r['asset_id']);check(sha(source(r['source_path']))==r['source_sha256'],'source hash '+r['asset_id']);check(not np.any(a[a[:,:,3]==0,:3]),'clean transparent RGB '+r['asset_id'])
  native=SOURCE/'derived'/(r['asset_id']+'-clean-native.png')
  if native.exists():
   src=np.array(Image.open(source(r['source_path'])).convert('RGBA'));cleaned=np.array(Image.open(native));reliable=src[:,:,3]>=24;check(np.array_equal(src[reliable],cleaned[reliable]),'reliable pigment and alpha preserved '+r['asset_id']);check(np.any(a[:,:,3]==0),'true alpha '+r['asset_id']);check(not np.any(np.r_[a[0,:,3],a[-1,:,3],a[:,0,3],a[:,-1,3]]>8),'padding '+r['asset_id'])
 candidates=json.loads((REVIEW/'hex-solutions.json').read_text(encoding='utf-8'));raw=np.array(Image.open(source(candidates['candidates'][0]['source_path'])).convert('RGBA'));edited=np.array(Image.open(SOURCE/'derived/HEX-03-paw-fur-native-candidate.png'));mask=np.array(Image.open(SOURCE/'derived/HEX-03-paw-edit-mask.png'));check(np.array_equal(raw[:,:,3],edited[:,:,3]),'Hex paw native alpha exact');check(np.array_equal(raw[mask==0],edited[mask==0]),'Hex paw outside masks exact');check(np.count_nonzero(np.any(raw!=edited,axis=2))>1000,'actual fur edit present')
 page=np.array(Image.open(OUT/'HEX-17-text-safe-candidate-v2.png'));check(page.shape==(1600,1280,4)and np.all(page[:,:,3]==255),'opaque1280x1600 notebook')
 rgb=page[104:1450,165:1173,:3].astype(float)/255;linear=np.where(rgb<=.04045,rgb/12.92,((rgb+.055)/1.055)**2.4);lum=np.dot(linear,[.2126,.7152,.0722]);ink=np.array([51,40,63])/255;ink=np.where(ink<=.04045,ink/12.92,((ink+.055)/1.055)**2.4);contrast=(lum+.05)/(float(np.dot(ink,[.2126,.7152,.0722]))+.05);check(float(np.percentile(contrast,1))>4.5,'notebook text-field first-percentile contrast>4.5')
 contract=json.loads((REVIEW/'velvet-contract.json').read_text(encoding='utf-8'));check(contract['rendered']==72 and len({r['id']for r in contract['records']})==72,'all72 Velvet cases')
 original_scene=next(s for s in json.loads((APP/'content/tales.json').read_text(encoding='utf-8'))['scenes']if s['id']=='velvet_mask');candidate=json.loads((REVIEW/'velvet-scene-candidate.json').read_text(encoding='utf-8'));check([c['id']for c in candidate['categories']]==[c['id']for c in original_scene['categories']],'category IDs unchanged')
 for before,after in zip(original_scene['categories'],candidate['categories']):check([o['id']for o in before['options']]==[o['id']for o in after['options']],'option IDs unchanged '+before['id']);check(before.get('colors')==after.get('colors'),'colors unchanged '+before['id'])
 for letter in 'ABC':
  fabric=np.array(Image.open(OUT/('VELVET-06'+letter+'-fabric-v2.png')));trim=np.array(Image.open(OUT/('VELVET-06'+letter+'-trim-v2.png')));check(np.all(fabric[:,:,0]==fabric[:,:,1])and np.all(fabric[:,:,1]==fabric[:,:,2]),'fabric grayscale '+letter);check(trim.shape==fabric.shape==(800,1280,4),'full-frame fabric/trim '+letter)
  check(int(trim[432,640,3])+int(fabric[432,640,3])>240,'shared bridge actually painted '+letter)
  combined=Image.alpha_composite(Image.fromarray(fabric),Image.fromarray(trim));a=np.array(combined)[:,:,3];n,labels,stats,_=cv2.connectedComponentsWithStats((a<8).astype('uint8'));holes=[i for i in range(1,n)if stats[i,cv2.CC_STAT_AREA]>200 and stats[i,cv2.CC_STAT_LEFT]>0 and stats[i,cv2.CC_STAT_TOP]>0 and stats[i,cv2.CC_STAT_LEFT]+stats[i,cv2.CC_STAT_WIDTH]<1280 and stats[i,cv2.CC_STAT_TOP]+stats[i,cv2.CC_STAT_HEIGHT]<800];check(len(holes)==2,'both mask eyeholes '+letter)
 for r in contract['records']:check(sha(REVIEW/r['path'])==r['sha256'],'render artifact '+r['id'])
 proofs=json.loads((REVIEW/'technical-proofs.json').read_text(encoding='utf-8'))['records'];check(len(proofs)==13,'all13 position/layout proofs')
 for r in proofs:check(sha(REVIEW/r['path'])==r['sha256'],'proof '+r['id'])
 atelier=json.loads((REVIEW/'atelier-readiness.json').read_text(encoding='utf-8'));check(len(atelier['personal_hairstyles'])==10,'ten personal styles retained');check(len(atelier['dye_mask_paths'])==48,'48 masks retained');check(all(r['still_old_art']and not r['matching_central_paths']for r in atelier['replacement_status']),'six gaps not silently substituted');check(sha(ROOT/atelier['corrected_blush']['path'])==atelier['corrected_blush']['sha256'],'blush correction preserved')
 engine_report=json.loads((REVIEW/'godot-check.json').read_text(encoding='utf-8'));check(engine_report['passed'],'actual Godot checks');check(len(engine_report['textures'])==42,'all42 prepared textures imported');check(len(engine_report['scene_comparisons'])==72,'72 current-domain comparisons')
 for r in engine_report['textures']:check(sha(ROOT/r['file'])==r['sha256'],'import input frozen '+r['file']);check(sha(ROOT/(r['file']+'.import'))==r['import_sha256'],'import settings frozen '+r['file'])
 # All previous binary assets/sources/review images stay intact, including
 # old rejected/candidate checkpoints; no rebaselining their evidence.
 baseline=git('ls-tree','-r','b55636e','assets','art-source','docs/art-review').decode().splitlines();preserved=0
 for line in baseline:
  info,path=line.split('\t',1)
  if Path(path).suffix.lower()not in['.png','.webp','.jpg','.jpeg']:continue
  p=ROOT/path;data=p.read_bytes();digest=hashlib.sha1(('blob '+str(len(data))+'\0').encode()+data).hexdigest();check(digest==info.split()[2],'historical image unchanged '+path);preserved+=1
 dump(REVIEW/'validation.json',{'passed':True,'checks':len(checks),'historical_images_preserved':preserved,'new_prepared_textures':42,'velvet_current_contract_cases':72,'other_technical_proofs':13,'notebook_safe_contrast_first_percentile':float(np.percentile(contrast,1)),'notebook_safe_contrast_minimum':float(contrast.min()),'scope':'Source/alpha/layout/mask/registration/import/current-domain CPU evidence. Candidate artistic decisions, actual UI wrapping, GPU/Android acceptance and gameplay implementation remain separate.'});print('PHASE II:',len(checks),'checks pass;',preserved,'historical images unchanged')

if __name__=='__main__':main()
