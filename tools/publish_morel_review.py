"""Stage/check review-only paintings in the isolated central art checkout."""
from pathlib import Path
import json,hashlib,subprocess,csv,io,shutil,argparse
ROOT=Path(__file__).resolve().parents[1]
CENTRAL=ROOT/'.tools/central-art-repository'
REVIEW=ROOT/'docs/art-review/morel-dream-garden/refinement-v2'
PREFIX='review/living-dream-garden/refinement-v2'
GAME_COMMIT='c9281becf457d5a4c201a47f882e65fb2ef72bca'
def git(*args):return subprocess.check_output(['git',*args],cwd=CENTRAL)
def sha(data):return hashlib.sha256(data).hexdigest()
def main():
 parser=argparse.ArgumentParser();parser.add_argument('--stage',action='store_true');parser.add_argument('--index',action='store_true');args=parser.parse_args()
 assert git('branch','--show-current').decode().strip()=='art/morel-outcome-refinement-v2'
 manifest=json.loads((REVIEW/'manifest.json').read_text(encoding='utf-8'));payload={};exports=[]
 for r in manifest['records']:
  data=(ROOT/r['revision']).read_bytes();assert sha(data)==r['revision_sha256'];filename=Path(r['revision']).name;payload[filename]=data
  exports.append({'name':r['name'],'file':PREFIX+'/'+filename,'sha256':sha(data),'source_revision':r['source_revision'],'source_path':r['source_path'],'source_sha256':r['source_sha256'],'status':'unapproved artistic review composition;not integration-ready'})
 assert len(exports)==3
 for name,path in [('prompts.json',ROOT/'art-source/morel-refinement-v2/prompts.json'),('manifest.json',REVIEW/'manifest.json'),('validation.json',REVIEW/'validation.json')]:payload[name]=path.read_bytes()
 payload['.gitattributes']=b'* text=auto eol=lf\n*.png binary\n'
 publication={'date':'2026-12-17','game_art_commit':GAME_COMMIT,'game_art_branch':'art/morel-outcome-refinement-v2','exports':exports,'approval':'pending individual developer review','integration_prepared':False}
 payload['publication.json']=(json.dumps(publication,indent=2)+'\n').encode()
 readme=f'''# Morel outcome refinement v2 — artistic review only

Three revised complete compositions created with built-in imagegen at the developer's request. Current versions and the approved tray remain unchanged. These are **unapproved review paintings**,not extracted/registered integration assets. No gameplay or saved IDs changed.

**Moonbloom:**luminous folded rim and moon pearls. **Wildsong:**irregular five-mushroom colony with readable ivory flowers. **Crystalroot:**organic roots connecting the stem to amethyst facets. Painterly woodland identity and tray composition retained visually;whole-scene generations are not certified pixel-identical background replacements.

![Moonbloom](MOREL-DG-moonbloom-review-v2.png)
![Wildsong](MOREL-DG-wildsong-review-v2.png)
![Crystalroot](MOREL-DG-crystalroot-review-v2.png)

Exact prompts are in prompts.json;source/output checksums in manifest.json and publication.json. Original1280x800 studies remain at proofs/living-dream-garden/proofs/assets/tales/morel_dream/study_*.webp,pinned source b4ef710. The three revised PNGs are native1586x992 and copied byte-for-byte from the tool output. Original studies were also preserved in the game-art review package.

[Complete review and original/revised comparison](https://github.com/Eren-Enou/Moonburrow/tree/{GAME_COMMIT}/docs/art-review/morel-dream-garden/refinement-v2). Game-art branch art/morel-outcome-refinement-v2. No runtime layers,imports,recolor masks,registration,27-case/GPU/Android orsave validation performed. Review/select these images before preparing integration assets. Earlier technical fixes stay on technical/codex-phase-ii;no main merge authorized.
'''
 payload['README.md']=readme.encode()
 base_inventory=git('show','b4ef710:ART_INVENTORY.csv');inventory=base_inventory
 newrows=io.StringIO(newline='');writer=csv.writer(newrows,lineterminator='\n')
 for r in exports:
  writer.writerow([r['file'],'Codex built-in imagegen Morel refinement v2;artistic review candidate,not runtime',r['sha256'],len(payload[Path(r['file']).name]),'published file'])
 inventory+=(b''if inventory.endswith(b'\n')else b'\n')+newrows.getvalue().encode()
 # Only the previously unchanged inventory or this exact bounded append is accepted.
 assert(CENTRAL/'ART_INVENTORY.csv').read_bytes()in[base_inventory,inventory]
 if args.stage:
  for name,data in payload.items():
   p=CENTRAL/PREFIX/name;p.parent.mkdir(parents=True,exist_ok=True)
   if p.exists():assert p.read_bytes()==data,'Refusing different existing '+name
   else:p.write_bytes(data)
  (CENTRAL/'ART_INVENTORY.csv').write_bytes(inventory)
 for name,data in payload.items():assert(CENTRAL/PREFIX/name).read_bytes()==data
 assert(CENTRAL/'ART_INVENTORY.csv').read_bytes()==inventory
 changed=git('status','--porcelain','--untracked-files=all').decode().splitlines()
 assert all(line[3:]=='ART_INVENTORY.csv'or line[3:].startswith(PREFIX+'/')for line in changed),changed
 if args.index:
  indexed={}
  for row in git('ls-files','--stage','-z',PREFIX,'ART_INVENTORY.csv').split(b'\0'):
   if row:
    meta,path=row.decode().split('\t',1);indexed[path]=meta.split()[1]
  expected={PREFIX+'/'+name:data for name,data in payload.items()};expected['ART_INVENTORY.csv']=inventory
  assert set(indexed)==set(expected)
  for path,data in expected.items():assert indexed[path]==hashlib.sha1(('blob '+str(len(data))+'\0').encode()+data).hexdigest(),path
 print('Central review publication:',len(payload),'new files;three inventory rows appended;source originals unchanged')

if __name__=='__main__':main()
