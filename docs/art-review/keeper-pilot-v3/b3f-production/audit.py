"""Mask/source/frame/ID continuity evidence, separate from artistic review."""
import copy,hashlib,importlib.util,json,subprocess
from pathlib import Path
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('pack',HERE/'build_pack.py');p=importlib.util.module_from_spec(spec);spec.loader.exec_module(p)
def main():
 c=p.read(HERE/'catalog.json');old=p.read(HERE.parent/'b3f/catalog.json');checks=[]
 def check(value,label):
  checks.append({'check':label,'passed':bool(value)})
  if not value:raise AssertionError(label)
 for section in ['random_looks','controlled_looks']:
  check(c[section]==old[section],section+' exactly preserves B3f appearances/colors/order')
 for a,b in zip(c['bases'],old['bases']):
  check(all(a[k]==b[k]for k in ['id','frame_version','canvas','anchors']),'registered anatomy '+a['id'])
  aa=next(x for x in a['layers']if x['channel']=='skin'and x['order']==50)
  bb=next(x for x in b['layers']if x['channel']=='skin'and x['order']==50)
  check(p.Image.open(p.path(aa['art'])).getchannel('A').tobytes()==p.Image.open(p.path(bb['art'])).getchannel('A').tobytes(),'unchanged head silhouette '+a['id'])
 for key in ['palettes','slots','hair_patterns']:check(c[key]==old[key],'preserved '+key)
 for e in p.read(HERE/'manifest.json')['files']:
  file=p.path(e['file']);im=p.Image.open(file).convert('RGBA');a=p.np.array(im)
  check(im.size==(1024,1280)and p.io.sha(file)==e['sha256'],'layer frame/hash '+file.name)
  if e['channel']:
   visible=a[:,:,3]>10;rgb=a[:,:,:3][visible]
   check(bool(p.np.all(rgb.max(axis=1)==rgb.min(axis=1))),'exact grayscale '+file.name)
 masks=p.read(HERE/'mask_manifest.json')['files'];byfile={e['file']:e for e in masks}
 for e in masks:
  file=p.path(e['file']);im=p.Image.open(file).convert('RGBA');a=p.np.array(im)
  check(im.size==(1024,1280)and p.io.sha(file)==e['sha256'],'mask frame/hash '+file.name)
  check(bool(p.np.all(a[:,:,3]==255)and p.np.all(a[:,:,0]==a[:,:,1])and p.np.all(a[:,:,1]==a[:,:,2])),'opaque numerical grayscale '+file.name)
  check(int(a[:,:,0].max())>180 and int(a[:,:,0].min())==0,'nonempty dye range '+file.name)
 for part in c['parts']:
  for l in part['layers']:
   for mode,file in l.get('dye_masks',{}).items():check(mode in ['split','streaks','gradient']and file in byfile,'mask reference '+part['id']+'/'+mode)
 for e in p.read(p.SOURCE/'provenance.json')['files']:check(p.io.sha(p.ROOT/e['file'])==e['sha256'],'source preserved '+e['id'])
 live=p.read(p.ROOT/'content/keeper_portraits.json');new={x['id']:x for x in c['parts']};missing=[]
 for part in live['parts']:
  if part['id']not in new:missing.append(part['id']);continue
  b=new[part['id']]
  check(all(part[k]==b[k]for k in ['slot','starter','entitlement']),'shipped semantic ownership '+part['id'])
  check(set(part['compatible_bases'])<=set(b['compatible_bases'])and not(set(b['excludes'])-set(part['excludes'])),'preserved shipped combinations '+part['id'])
 wardrobe=json.loads(subprocess.check_output(['git','show','origin/feat/keepers-atelier:content/wardrobe.json'],cwd=p.ROOT,text=True,encoding='utf-8'))
 gaps={x['id']:sorted(set(x['parts'].values())-set(new))for x in wardrobe['looks']}
 report={'passed':True,'checks':checks,'counts':{'bases':len(c['bases']),'parts':len(c['parts']),'layers':len(p.read(HERE/'manifest.json')['files']),'masks':len(masks)},
  'missing_shipped_parts':missing,'wardrobe_missing_by_look':gaps,'mask_scope':'art-owned proposed CPU interface, not live/GPU/Android support'}
 p.dump(HERE/'audit.json',report);print('Production audit:',len(checks),'checks passed;',len(missing),'shipped gaps,',sum(bool(x)for x in gaps.values()),'wardrobe gaps')
if __name__=='__main__':main()
