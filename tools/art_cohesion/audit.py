"""Content/code reference audit. Presence and approval never imply integration."""
from common import *
import re,collections

def paths(value,pointer='',owner=''):
 if isinstance(value,dict):
  owner=str(value.get('id',owner))
  for k,v in value.items():yield from paths(v,pointer+'/'+str(k),owner)
 elif isinstance(value,list):
  for i,v in enumerate(value):yield from paths(v,pointer+'/'+str(i),owner)
 elif isinstance(value,str)and value.startswith('res://')and re.search(r'\.(png|webp|svg|jpg|jpeg)$',value,re.I):yield value[6:],pointer,owner

def group(path,uses):
 if '/keepers/'in path:return'Keeper Atelier'
 if '/atelier/'in path or '/residents/'in path:return'Familiar Atelier and residents'
 if '/ingredients/'in path:return'Gathering ingredients'
 if '/offerings/'in path:return'Crafted offerings'
 if '/familiars/'in path:return'Familiar portraits and Grimoire'
 if '/decorations/'in path:return'Sanctuary decorations'
 if '/discoveries/'in path:return'Discoveries and secrets'
 if '/tales/'in path:return'Familiar adventures'
 if '/environments/'in path:return'Environments'
 return'Interface, introduction and journal'

def main():
 refs=collections.defaultdict(list)
 for p in sorted((SNAPSHOT/'content').glob('*.json')):
  mode='historical'if'_v2_'in p.name else'playtest-only'if'painted'in p.name else'live-content'
  for asset,pointer,owner in paths(json.loads(p.read_text(encoding='utf-8'))):refs[asset].append({'file':p.relative_to(SNAPSHOT).as_posix(),'pointer':pointer,'owner_id':owner,'stage':mode})
 for folder in ['scripts','project.godot']:
  base=SNAPSHOT/folder;files=list(base.rglob('*.gd'))if base.is_dir()else[base]
  for p in files:
   for m in re.finditer(r'res://[^"\s\)]+?\.(?:png|webp|svg|jpg)',p.read_text(encoding='utf-8')):refs[m.group()[6:]].append({'file':p.relative_to(SNAPSHOT).as_posix(),'pointer':'literal code resource','owner_id':'','stage':'code-reference'})
 inbox=json.loads((REVIEW/'inbox-inventory.json').read_text(encoding="utf-8"));byhash=collections.defaultdict(list)
 for p in (SNAPSHOT/'assets').rglob('*'):
  if p.is_file()and p.suffix.lower()in['.png','.webp','.svg','.jpg']:byhash[sha(p)].append(p.relative_to(SNAPSHOT).as_posix())
 records=[]
 for path,uses in sorted(refs.items()):
  p=SNAPSHOT/path;exists=p.is_file();g=group(path,uses);classification='KEEP';reason='Existing painted collection; preserve identity. Inspect category sheets at nominal size before requesting a bounded correction.'
  if not exists:classification='MISSING';reason='Referenced image absent from the frozen application Git tree.'
  elif '/placeholder/'in path:classification='PREPARE';reason='Live technical stand-in. Approved supplied sources exist for Hex/Button; prepare and review before replacing behind existing gameplay IDs.'
  elif'/pilot-v1/'in path and '/keepers/'in path:classification='PREPARE';reason='Functional live portrait fallback; B3j painted replacement already exists in isolated playtest. Complete the package and six outstanding pieces rather than repainting this fallback.'
  elif'/pilot-v2/'in path:classification='DEFER';reason='Rejected historical portrait pilot; retain archive, exclude from shipping proposal.'
  elif'/atelier/'in path or'/residents/'in path:classification='DEFER';reason='Working complementary vector animal creator/resident. Lower priority than approved adventure preparation and Keeper integration; no blanket redraw justified.'
  stages=sorted({u['stage']for u in uses})
  im=None
  if exists and p.suffix.lower()!='.svg':
   im=Image.open(p);a=np.array(im.convert('RGBA'))[:,:,3]
   detail={'size':list(im.size),'mode':im.mode,'visible_bbox':Image.fromarray((a>8).astype('uint8')*255).getbbox(),'partial_alpha_pixels':int(np.count_nonzero((a>0)&(a<255)))}
  else:detail={}
  nominal=64 if g=='Gathering ingredients' else 112 if g=='Crafted offerings' else 118 if g=='Familiar portraits and Grimoire' else 96 if g=='Sanctuary decorations' else 88 if g=='Discoveries and secrets' else 188 if g=='Keeper Atelier' else 256
  records.append({'path':path,'group':g,'stages':stages,'uses':uses,'exists':exists,'sha256':sha(p)if exists else None,'assessment':classification,'reason':reason,'nominal_box':nominal,'details':detail,'artistic_status':'Existing project approval history applies; not newly promoted to final release approval by this audit.'})
 reconciliation=[]
 for r in inbox['records']:reconciliation.append({'asset_id':r['asset_id'],'sha256':r['sha256'],'byte_identical_application_assets':byhash[r['sha256']],'artistic_status':r['category'],'runtime_eligible':r['runtime_eligible']})
 # Identify prior source deliveries under other names by byte hash and dimensions;
 # a different encoding is not automatically a different illustration.
 all_inbox=[]
 for p in INBOX.rglob('*'):
  if p.is_file()and p.suffix.lower()in['.png','.webp','.jpg']and not p.is_relative_to(COLLECTION):
   digest=sha(p);matches=byhash[digest]
   all_inbox.append({'source':p.relative_to(INBOX).as_posix(),'sha256':digest,'exact_application_matches':matches,'status':'already-in-application'if matches else'not-byte-identical; inspect source/encoding before duplication'})
 dump(REVIEW/'game-art-inventory.json',{'snapshot':json.loads((REVIEW/'snapshots.json').read_text(encoding="utf-8"))['application'],'unique_referenced_images':len(records),'usage_references':sum(len(r['uses'])for r in records),'records':records,'limits':'Static current-content and script literal references, not proof every condition is reached at runtime. Historical and playtest-only catalogues are labelled separately. Exports and UI behavior need Claude validation.'})
 dump(REVIEW/'source-reconciliation.json',{'hex_velvet':reconciliation,'other_inbox':all_inbox,'rule':'No duplicate production art created merely because filenames/encoding differ; reference/archive folders never runtime.'})
 painted=json.loads((SNAPSHOT/'content/keeper_portraits_painted.json').read_text(encoding="utf-8"));live=json.loads((SNAPSHOT/'content/keeper_portraits.json').read_text(encoding="utf-8"));parts=painted['parts'];missing=['celestial_drape','mosswild_collar','back_prism','back_moss','ears_elf','mouth_fangs'];byid={p['id']:p for p in parts}
 dump(REVIEW/'atelier-readiness.json',{'snapshot':json.loads((REVIEW/'snapshots.json').read_text(encoding="utf-8"))['application'],'live_parts':len(live['parts']),'playtest_parts':len(parts),'personalized_hairstyles':[p['id']for p in parts if p['id'].startswith('hair_')],'six_replacements':[{ 'id':id,'present':id in byid,'layer_paths':[l.get('art')for l in byid.get(id,{}).get('layers',[])],'still_old_art':any('pilot-v1'in l.get('art','')for l in byid.get(id,{}).get('layers',[]))}for id in missing],'retired':[{'id':p['id'],'retired_to':p['retired_to']}for p in parts if'retired_to'in p],'palettes':len(painted['palettes']),'bases':[b['id']for b in painted['bases']],'proportions':painted.get('proportions'),'cosmetic_kinds':list(painted.get('cosmetics',{})),'fit_overrides':[{'id':p['id'],'layers':[{'art':l.get('art'),'fit':l['fit']}for l in p.get('layers',[])if'fit'in l]}for p in parts if any('fit'in l for l in p.get('layers',[]))],'status':'Playtest uses reconstructed B3j. Live catalogue remains v1. Six old-art pieces block final switch; source requests may be in progress with developer. No replacement painting duplicated in this audit.'})
 print('Inventory:',len(records),'image references;',len(reconciliation),'Hex/Velvet source comparisons;',len(all_inbox),'other inbox images reconciled')

if __name__=='__main__':main()
