"""Asset/continuity evidence only; does not grade art or contact a device."""
from pathlib import Path
import hashlib,importlib.util,json,subprocess

HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('builder',HERE/'build_pilot.py')
b=importlib.util.module_from_spec(spec);spec.loader.exec_module(b)
ROOT=b.ROOT
def read(p):return json.loads(p.read_text(encoding='utf-8'))
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()

def main():
 c=read(HERE/'catalog.json');m=read(HERE/'manifest.json');r=read(HERE/'random-recipes.json')
 first=read(HERE/'random-first-recipes.json');live=read(ROOT/'content/keeper_portraits.json')
 checks=[]
 def check(value,label):
  checks.append({'check':label,'passed':bool(value)})
  if not value:raise AssertionError(label)
 check(r['draws']==first['draws'],'all24 first/final recipes and colors unchanged')
 check(r['count']==24 and r['seed']==2026120804 and not r['invalid_attempts'],'24 draws, recorded seed, zero rejections')
 check(len({json.dumps(x['appearance'],sort_keys=True)for x in r['draws']})==24,'all draws distinct')
 check(c['palettes']==live['palettes'] and c['hair_patterns']==live['hair_patterns'] and c['slots']==live['slots'],'live palette, pattern, slot semantics preserved')
 old={p['id']:p for p in live['parts']};new={p['id']:p for p in c['parts']}
 check(all(all(p[k]==old[id][k]for k in ['slot','starter','entitlement'])for id,p in new.items()if id in old),'reused shipped IDs preserve slot and ownership')
 check(all(p['compatible_bases']==b.BASES and not p['excludes']for p in new.values()),'all29 parts shared by all4 soft adult bases; no exclusions')
 for entry in m['files']:
  p=ROOT/entry['file'].removeprefix('res://');im=b.Image.open(p).convert('RGBA');im.load()
  check(im.size==(1024,1280) and sha(p)==entry['sha256'],'source frame and hash '+p.name)
  check(b.Image.open(p.parent/'logical'/p.name).size==(512,640),'logical frame '+p.name)
  if entry.get('channel'):
   a=b.np.array(im);visible=a[:,:,3]>10
   check(bool(b.np.all(a[:,:,:3][visible].max(axis=1)==a[:,:,:3][visible].min(axis=1))),'exact grayscale '+p.name)
 for provenance in [HERE.parent/'b3/concepts/provenance.json',b.T/'provenance.json']:
  for entry in read(provenance)['files']:
   p=ROOT/entry['file'];im=b.Image.open(p);im.load()
   check(sha(p)==entry['sha256'],'untouched generated source '+p.name)
 wardrobe=json.loads(subprocess.check_output(['git','show','origin/feat/keepers-atelier:content/wardrobe.json'],cwd=ROOT,text=True,encoding='utf-8'))
 app_commit=subprocess.check_output(['git','rev-parse','origin/feat/keepers-atelier'],cwd=ROOT,text=True).strip()
 gaps={look['id']:sorted(set(look.get('parts',{}).values())-set(new))for look in wardrobe['looks']}
 report={'passed':True,'checks':checks,'counts':{'bases':len(c['bases']),'parts':len(new),'layers':len(m['files']),'recipes':sum(len(c[x])for x in ['review_looks','expression_looks','controlled_looks','random_looks','makeup_looks','anatomy_looks'])},
  'random_seed':r['seed'],'random_recipes_sha256':sha(HERE/'random-recipes.json'),
  'historical_b3_checkpoint':'5315e8e','deck_version':'feminine-first family,4 bases/29parts; a new seed, not claimed equal to B3',
  'wardrobe_snapshot':app_commit,'wardrobe_looks':len(wardrobe['looks']),
  'wardrobe_missing_parts_by_look':gaps,'not_a_drop_in_replacement':True,
  'limits':['asset/data assertions only','no GPU or physical Android test','no artistic acceptance','earned palettes remain app-owned; no live catalogue change']}
 b.dump(HERE/'audit.json',report)
 print('B3 audit:',len(checks),'checks passed;',sum(bool(x)for x in gaps.values()),'wardrobe looks need missing pilot parts')

if __name__=='__main__':main()
