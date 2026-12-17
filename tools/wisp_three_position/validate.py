"""Source preservation,registration,approved-render agreement andGodot evidence."""
from common import *
def main():
 checks=[]
 def check(ok,label):assert bool(ok),label;checks.append(label)
 data=json.loads((REVIEW/'assets.json').read_text(encoding='utf-8'));assets={r['id']:r for r in data['records']};check(len(assets)==5,'five shared textures,no duplicate perposition paint')
 inputs=json.loads((SOURCE/'inputs.json').read_text(encoding='utf-8'))
 for r in inputs['originals']:check(hashlib.sha256(git('show',r['source_revision']+':'+r['source_path'],cwd=CENTRAL)).hexdigest()==r['sha256'],'original preserved '+r['id'])
 check(sha(REVIEW_SOURCE/'generated/reflection-glow-v2.png')==inputs['generated_source_sha256'],'approved native effect untouched')
 for id,r in assets.items():
  p=ROOT/r['file'];im=Image.open(p);a=np.array(im);check(im.mode=='RGBA'and list(im.size)==r['frame'],'RGBA/frame '+id);check(sha(p)==r['sha256'],'export hash '+id);check(not np.any(a[a[:,:,3]==0,:3]),'transparent RGB clean '+id)
  if id!='moonwater':
   check(np.any(a[:,:,3]==0)and np.any(a[:,:,3]>0),'genuine usable alpha '+id);check(not np.any(np.r_[a[0,:,3],a[-1,:,3],a[:,0,3],a[:,-1,3]]>8),'soft transparent edge '+id)
  if id=='wisp_fp3':check(max(im.size)<=512,'familiar texture budget512')
 original_base=Image.open(ROOT/'assets/art-prepared/familiar-phase-ii-v1/WISP-02-v1.png').convert('RGBA');base=np.array(Image.open(OUT/'moonwater.png'));check(np.array_equal(base,np.array(original_base)),'original Moonwater canonical pixels exact')
 raw=np.array(Image.open(STAGE/'fp3-source.png').convert('RGBA'));clean=np.array(Image.open(SOURCE/'derived/fp3-clean-native.png'));reliable=raw[:,:,3]>=24;check(np.array_equal(raw[reliable],clean[reliable]),'FP3 reliable native pigment/alpha exact')
 approval=json.loads((SOURCE/'approval.json').read_text(encoding='utf-8'));check(approval['positions']==['left','centre','right']and not approval['final_release_approval'],'exact development scope')
 scene=json.loads((REVIEW/'scene-fixture.json').read_text(encoding='utf-8'));check([r['id']for r in scene['categories'][0]['options']]==['left','centre','right'],'three nonshipping option identities')
 records=json.loads((REVIEW/'composites.json').read_text(encoding='utf-8'))['records'];check(len(records)==3,'three outputcomposites')
 visible=Image.open(OUT/'lantern.png').getchannel('A').point(lambda x:255 if x>=16 else 0).getbbox();recipe=json.loads((REVIEW_SOURCE/'composite-recipe.json').read_text(encoding='utf-8'));combined=Image.open(SOURCE/'derived/approved-combined-display.png')
 comparisons=[];scene_bytes=sum(r['frame'][0]*r['frame'][1]*4 for id,r in assets.items()if id!='wisp_fp3')
 for r in records:
  im=Image.new('RGBA',FRAME);support=np.zeros(base.shape[:2],bool);dx=r['foot'][0]-640
  for l in r['layers']:
   path=ROOT/l['art'].removeprefix('res://');tex=Image.open(path).convert('RGBA');x,y=l['at'];check(x>=0 and y>=0 and x+tex.width<=FRAME[0]and y+tex.height<=FRAME[1],'bounds '+r['id']+' '+path.name);im.alpha_composite(tex,(x,y))
   if l['order']>0:
    a=np.array(tex)[:,:,3];support[y:y+tex.height,x:x+tex.width]|=a>0
  lamp=next(l for l in r['layers']if l['art'].endswith('/lantern.png'));contact=(lamp['at'][0]+(visible[0]+visible[2])/2,lamp['at'][1]+visible[3]);check(abs(contact[0]-r['foot'][0])<=.51 and contact[1]==r['foot'][1],'visible contact exact '+r['id'])
  arr=np.array(im);check(hashlib.sha256(im.tobytes()).hexdigest()==r['raw_RGBA_sha256'],'composite pixels '+r['id']);check(np.array_equal(arr[~support],base[~support]),'painting outside overlay exact '+r['id']);check(np.array_equal(arr[:300],base[:300]),'sky/moon unchanged '+r['id']);check(np.all(arr[:,:,3]==255),'opaque finalcanvas '+r['id']);check(sha(REVIEW/r['file'])==r['sha256'],'fullpreview '+r['id'])
  # Independent approved-effect reconstruction verifies factoring at every location,
  # without shifting orregenerating the background painting.
  reference=original_base.copy();reference.alpha_composite(combined,(recipe['effect_at'][0]+dx,recipe['effect_at'][1]));reference.alpha_composite(Image.open(OUT/'lantern.png'),tuple(lamp['at']));maximum=int(np.abs(arr.astype(int)-np.array(reference).astype(int)).max());check(maximum<=2,'approved appearance within rounding '+r['id']);comparisons.append({'id':r['id'],'maximum_channel_difference':maximum})
  for mobile in r['mobile']:check(sha(REVIEW/mobile['path'])==mobile['sha256'],'mobile '+mobile['path'])
  check(sha(REVIEW/r['detail'])==r['detail_sha256'],'detail '+r['id'])
 engine_report=json.loads((REVIEW/'godot-check.json').read_text(encoding='utf-8'));check(engine_report['passed']and len(engine_report['textures'])==5 and len(engine_report['composites'])==3,'actual Godot coverage');check(engine_report['application_revision']==json.loads((REVIEW/'snapshots.json').read_text(encoding='utf-8'))['application'],'frozen current app source')
 for r in engine_report['textures']:
  check(sha(ROOT/assets[r['id']]['file'])==r['sha256'],'engine input frozen '+r['id']);check(sha(Path(str(ROOT/assets[r['id']]['file'])+'.import'))==r['import_sha256'],'engine settings frozen '+r['id'])
 historical=0
 for line in git('ls-tree','-r',BASELINE,'assets','art-source','docs/art-review').decode().splitlines():
  meta,path=line.split('\t',1)
  if Path(path).suffix.lower()not in['.png','.webp','.jpg','.jpeg']:continue
  data_bytes=(ROOT/path).read_bytes();check(hashlib.sha1(('blob '+str(len(data_bytes))+'\0').encode()+data_bytes).hexdigest()==meta.split()[2],'historical image preserved '+path);historical+=1
 dump(REVIEW/'validation.json',{'passed':True,'checks':len(checks),'historical_images_unchanged':historical,'runtime_textures':5,'positions':3,'mobile_previews':6,'approved_effect_recomposition':comparisons,'all_base_RGBA_MiB':sum(r['frame'][0]*r['frame'][1]*4 for r in assets.values())/1048576,'scene_base_RGBA_MiB':scene_bytes/1048576,'memory_scope':'Calculated decoded base pixels,not measured GPU/runtime residency. Optional FP3 adds toscene total when shown.','source_background_preserved':True,'fp2_preserved':True,'H5_policy':'Already integrated by Claude;not replaced here.','no_new_generation':True,'scope':'Static artifact/source/alpha/placement andheadless current-domain CPU evidence. No live UI,GPU/motion,Android,touch,save orfinal release verification.'})
 print('Wisp:',len(checks),'checks pass;',historical,'historical images preserved;all3 composites validated')
if __name__=='__main__':main()
