"""Check additive preservation, real layer contracts and discrete makeup alpha."""
from pathlib import Path
import hashlib,importlib.util
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('p',HERE.parent/'b3f-production/build_pack.py');p=importlib.util.module_from_spec(spec);spec.loader.exec_module(p)
def sha(f):return hashlib.sha256(f.read_bytes()).hexdigest()
def main():
 c=p.read(HERE/'catalog.json');old=p.read(HERE.parent/'b3f-production/proportions/catalog.json');checks=[]
 def check(value,label):
  checks.append({'check':label,'passed':bool(value)})
  assert value,label
 check(c['bases']==old['bases'],'all four heads/layers/anchors unchanged')
 index={x['id']:x for x in c['parts']}
 check(all(index[x['id']]==x for x in old['parts']),'every existing part definition unchanged')
 for key,color in old['default_appearance']['colors'].items():check(c['default_appearance']['colors'][key]==color,'existing natural color '+key)
 for name,digest in p.read(HERE/'preservation.json')['sha256'].items():check(sha(p.ROOT/name)==digest,'preserved '+name)
 for e in p.read(HERE/'manifest.json')['files']:
  im=p.Image.open(p.path(e['file'])).convert('RGBA');a=p.np.asarray(im)
  check(im.size==(1024,1280)and sha(p.path(e['file']))==e['sha256'],'source frame/hash '+e['file'])
  if e['channel']:
   rgb=a[:,:,:3][a[:,:,3]>10];check(bool(p.np.all(rgb.max(axis=1)==rgb.min(axis=1))),'grayscale '+e['file'])
 for slot in ['makeup_liner','makeup_shadow','makeup_lashes','makeup_blush']:
  images=[p.np.asarray(p.Image.open(p.path(index[slot+'_'+str(n)+'_b3g']['layers'][0]['art'])))for n in [25,55,100]]
  for i in [0,1]:
   check(bool(p.np.all(images[i][:,:,:3]==images[2][:,:,:3])),'pigment invariant '+slot+'/'+str(i))
   expected=(images[2][:,:,3].astype(float)*[.25,.55][i]).astype('uint8');difference=p.np.abs(images[i][:,:,3].astype(int)-expected.astype(int))
   # Shared ingest deliberately drops alpha<10. Check visible pigment exactly;
   # permit only that documented sub-10 edge cleanup, not arbitrary drift.
   check(bool(p.np.all(difference[expected>=10]<=1)and p.np.all(difference[expected<10]<=9)),'source-alpha intensity with shared alpha<10 cleanup '+slot+'/'+str(i))
 p.dump(HERE/'audit.json',{'passed':True,'checks':checks,'new_parts':len(c['parts'])-len(old['parts']),'layers':len(p.read(HERE/'manifest.json')['files']),'preserved_assets':p.read(HERE/'preservation.json')['files'],'scope':'existing data-driven compositor, isolated enlarged color/slot contract; not live save compatibility'})
 print('B3g audit:',len(checks),'checks pass;',len(c['parts'])-len(old['parts']),'additive parts')
if __name__=='__main__':main()
