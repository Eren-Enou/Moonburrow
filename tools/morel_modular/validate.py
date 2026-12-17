"""Check preservation,alpha,registration,all27x6 compositions andGodot evidence."""
from common import *
import itertools

def main():
 checks=[]
 def check(ok,label):assert bool(ok),label;checks.append(label)
 inputs={r['id']:r for r in json.loads((SOURCE/'inputs.json').read_text(encoding='utf-8'))['records']}
 for id,r in inputs.items():check(sha(ROOT/r['local'])==r['sha256'],'source preserved '+id)
 approval=json.loads((SOURCE/'approval.json').read_text(encoding='utf-8'));check(set(approval['scope'])=={'moonbloom','wildsong','crystalroot'}and not approval['final_release_approval'],'explicit development approval scope')
 data=json.loads((REVIEW/'assets.json').read_text(encoding='utf-8'));assets={r['id']:r for r in data['records']};check(len(assets)==27,'27 independent textures including1px sentinel')
 for id,r in assets.items():
  im=Image.open(ROOT/r['file']);a=np.array(im);check(sha(ROOT/r['file'])==r['sha256'],'texture hash '+id);check(im.mode=='RGBA'and list(im.size)==r['frame'],'RGBA/frame '+id);check(not np.any(a[a[:,:,3]==0,:3]),'hidden RGB zero '+id)
  x,y=r['at'];check(x>=0 and y>=0 and x+im.width<=FRAME[0]and y+im.height<=FRAME[1],'no canvas clipping '+id)
  if id not in['tray','empty']:
   check(a[:,:,3].min()==0 and a[:,:,3].max()>0,'genuine nonempty alpha '+id);check(not np.any(np.r_[a[0,:,3],a[-1,:,3],a[:,0,3],a[:,-1,3]]>8),'transparent padding '+id)
  if r['role']=='contact shadow':check(a[:,:,3].max()<=57,'restrained independent contact '+id)
 check(not np.any(np.array(Image.open(OUT/'empty.png'))),'sentinel wholly transparent,no invented material')
 canonical=Image.open(ROOT/inputs['tray']['local']).convert('RGBA').resize(FRAME,Image.Resampling.LANCZOS);base=np.array(Image.open(OUT/'tray.png'));check(np.array_equal(base,np.array(canonical)),'canonical tray exact documented uniform export')
 for name in['moonbloom','wildsong','crystalroot']:
  raw=np.array(Image.open(ROOT/inputs[name]['local']).convert('RGB'));native=np.array(Image.open(SOURCE/'derived'/(name+'-native.png')));mask=np.array(Image.open(SOURCE/'masks'/(name+'-native-mask.png')))
  check(np.array_equal(native[:,:,3],mask),'retained native mask '+name);check(np.array_equal(native[mask==255,:3],raw[mask==255]),'opaque approved pigment exact '+name);check(not np.any(native[native[:,:,3]==0,:3]),'native background cleared '+name)
  r=assets[name];fit=r['registration'];box=fit['source_crop'];foot=fit['source_foot'];scale=fit['uniform_scale'];where=np.array(r['at'])+(np.array(foot)-np.array(box[:2]))*scale;check(np.max(np.abs(where-np.array(data['ground'])))<=.51,'shared ground within rounding '+name)
 coverage=json.loads((REVIEW/'combinations.json').read_text(encoding='utf-8'));records=coverage['records'];check(len(records)==162,'all162 compositions')
 check(len({(r['foundation'],r['shelter'],r['companion'])for r in records})==27,'all27 habitats')
 phases=['dormant','emerge','develop','moonbloom','wildsong','crystalroot'];check(all(sum(r['phase']==p for r in records)==27 for p in phases),'27 cases perphase,none excluded')
 # Exact front rim/foreground andouter scene preservation;plants may legitimately
 # rise above the back rim,so this does not forbid intended rear occlusion.
 protected=np.zeros((FRAME[1],FRAME[0]),bool);protected[555:]=True;protected[:160]=True;protected[:,:180]=True;protected[:,1120:]=True
 max_memory=0;min_memory=10**20
 for r in records:
  im=Image.new('RGBA',FRAME)
  for id in r['selected']:
   a=assets[id];im.alpha_composite(Image.open(ROOT/a['file']),tuple(a['at']))
  arr=np.array(im);check(hashlib.sha256(im.tobytes()).hexdigest()==r['raw_RGBA_sha256'],'composition hash '+r['id']);check(np.array_equal(arr[protected],base[protected]),'front rim/outer-frame exact '+r['id']);check(np.all(arr[:,:,3]==255),'opaque final canvas '+r['id'])
  if r['path']:check(sha(REVIEW/r['path'])==r['sha256'],'full preview '+r['id'])
  for mobile in r['mobile']:check(sha(REVIEW/mobile['path'])==mobile['sha256'],'mobile '+r['id']+' '+str(mobile['width']))
  memory=sum(assets[id]['frame'][0]*assets[id]['frame'][1]*4 for id in set(r['selected']));max_memory=max(max_memory,memory);min_memory=min(min_memory,memory)
 for phase in phases:check((REVIEW/('all27-'+phase+'.jpg')).is_file(),'all27 sheet '+phase)
 engine_report=json.loads((REVIEW/'godot-check.json').read_text(encoding='utf-8'));check(engine_report['passed']and len(engine_report['textures'])==27 and len(engine_report['compositions'])==162,'actual Godot coverage')
 for r in engine_report['textures']:
  check(sha(ROOT/assets[r['id']]['file'])==r['sha256'],'Godot input frozen '+r['id']);check(sha(Path(str(ROOT/assets[r['id']]['file'])+'.import'))==r['import_sha256'],'Godot settings frozen '+r['id'])
 historical=0
 for row in git('ls-tree','-r',ART_BASELINE,'assets','art-source','docs/art-review').decode().splitlines():
  meta,path=row.split('\t',1)
  if Path(path).suffix.lower()not in['.png','.jpg','.jpeg','.webp']:continue
  data_bytes=(ROOT/path).read_bytes();digest=hashlib.sha1(('blob '+str(len(data_bytes))+'\0').encode()+data_bytes).hexdigest();check(digest==meta.split()[2],'historical image unchanged '+path);historical+=1
 dump(REVIEW/'validation.json',{'passed':True,'checks':len(checks),'historical_images_unchanged':historical,'prepared_textures':len(assets),'habitats':27,'mature_compositions':81,'early_compositions':81,'total_compositions':162,'full_outcome_previews':81,'mobile_previews':162,'all_textures_base_RGBA_MiB':sum(r['frame'][0]*r['frame'][1]*4 for r in assets.values())/1048576,'selected_base_RGBA_MiB_range':[min_memory/1048576,max_memory/1048576],'memory_scope':'Calculated decoded base pixels only,not measured runtime/GPU residency. Mipmaps disabled in review import settings.','protected_region':'all y>=555,all y<160,left180px,right160px equal canonical tray in every composition;intended plants/shelters may occlude the rear rim','scope':'Source preservation,alpha,registration,all27x6 Pillow compositions andcurrent-domain Godot CPU evidence. Not live app,Android,touch,save,performance,human final release acceptance.'})
 print('MOREL:',len(checks),'checks pass;',historical,'historical images unchanged;all162 compositions validated')
if __name__=='__main__':main()
