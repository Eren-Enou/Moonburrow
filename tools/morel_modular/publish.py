"""Stage/check the validated Morel package in its own central technical branch."""
from common import *
import argparse,shutil
PREFIX='technical/morel-modular-v2'
def main():
 parser=argparse.ArgumentParser();parser.add_argument('--game-commit',required=True);parser.add_argument('--stage',action='store_true');parser.add_argument('--index',action='store_true');args=parser.parse_args()
 assert git('branch','--show-current',cwd=CENTRAL).decode().strip()=='technical/morel-modular-v2'
 revision=git('rev-parse',args.game_commit).decode().strip();assert len(revision)==40
 manifest=json.loads((REVIEW/'integration-manifest.json').read_text(encoding='utf-8'));payload={};exports=[]
 def add(relative,path):
  # Publication is frozen to the selected commit,including docs/recipe snapshots.
  # Later handoff notes in this checkout must not invalidate the published index.
  data=git('show',revision+':'+path.relative_to(ROOT).as_posix());target=CENTRAL/PREFIX/relative;assert target.resolve().is_relative_to((CENTRAL/PREFIX).resolve())
  if target.exists():assert target.read_bytes()==data,'Refusing different existing central file '+relative
  payload[relative]=data
 for r in manifest['files']:
  p=ROOT/r['file'];assert sha(p)==r['sha256'];central='prepared/'+p.name;add(central,p);add(central+'.import',Path(str(p)+'.import'));exports.append({'id':r['id'],'central_path':PREFIX+'/'+central,'game_art_path':r['file'],'sha256':r['sha256'],'application_destination':r['application_destination'],'at':r['at'],'frame':r['frame'],'layer':r['layer'],'source':r['source'],'role':r['role']})
 assert len(exports)==27
 for path in SOURCE.rglob('*'):
  if path.is_file():add('source/'+path.relative_to(SOURCE).as_posix(),path)
 for path in Path(__file__).parent.glob('*'):
  if path.suffix in['.py','.gd']:add('recipes/'+path.name,path)
 for path in REVIEW.rglob('*'):
  if path.is_file():
   relative='preview/'+path.relative_to(REVIEW).as_posix()
   if path.name=='CLAUDE_HANDOFF.md':payload[relative]=git('show',revision+':'+path.relative_to(ROOT).as_posix()).decode('utf-8').replace('../../MOREL_MODULAR_STATUS.md','../PUBLICATION.md').encode()
   else:add(relative,path)
 # Assert the validated source/allowlist is actually present in the pinned game commit.
 for relative in['docs/art-review/morel-modular-v2/validation.json','docs/art-review/morel-modular-v2/integration-manifest.json','art-source/morel-modular-v2/approval.json']:
  assert git('show',revision+':'+relative)==(ROOT/relative).read_bytes(),relative
 publication={'date':'2026-12-17','game_repository':'https://github.com/Eren-Enou/Moonburrow','game_art_commit':revision,'game_art_branch':'art/morel-modular-v2','central_branch':'technical/morel-modular-v2','exports':exports,'files':[{'path':PREFIX+'/'+relative,'sha256':hashlib.sha256(data).hexdigest()}for relative,data in sorted(payload.items())],'approval':'Three refined outcomes approved for development;technical preparation validated;final release andactual app/GPU/Android acceptance separate. Habitat/early sources retain disclosed candidate/proof lineage.','coverage':{'habitats':27,'visible_states':6,'composites':162,'runtime_textures':27,'full_mature_previews':81,'mobile_previews':162},'no_originals_or_shared_branches_modified':True}
 payload['publication.json']=(json.dumps(publication,indent=2,ensure_ascii=False)+'\n').encode()
 summary=f'''# Morel modular artwork — validated technical package

The developer approved all3 revised outcomes for development andauthorized this preparation/publication. **27 registered textures;all27 habitats×6 growth states checked.** Actual app/GPU/Android acceptance andfinal release approval remain separate.

- [Claude handoff](preview/CLAUDE_HANDOFF.md)
- [Technical report](preview/REPORT.md)
- [Offline gallery](preview/index.html) (download/clone to open locally)
- [Exact runtime allowlist](preview/integration-manifest.json)
- [Central export mapping/checksums](publication.json)
- [Validation](preview/validation.json) / [Godot](preview/godot-check.json) / [Rebuild](preview/reproducibility.json)
- [Source approval receipt](source/approval.json)

`prepared/`:27 lossless PNGs andimport settings only. Canvas1280×801;ground640,505;`at` is cropped top-left. Independent contact shadows andMoonbloom ground light;shared transparent1px resource for empty states. Source backgrounds are discarded;canonical approved tray is unchanged. No whole-scene painting is a runtime replacement.

`source/`:native masks/cutouts,recipes/input lineage andapproval. `preview/`:81 full mature previews,162 mobile previews,6 complete27-case sheets,metadata andhandoff. These are evidence,not runtime assets. `recipes/`:exact pipeline source snapshots;the canonical runnable layout is game-art commit [{revision[:7]}](https://github.com/Eren-Enou/Moonburrow/tree/{revision}/tools/morel_modular),which locates source Git snapshots/dependencies/isolated Godot stage. Do not claim this relocated snapshot alone is standalone runnable.

4198 checks;3204 historical images unchanged;27 exact Godot RGBA imports;162 current-domain CPU composites within6/255;287 byte-identical rebuild images. Original sources,previous outcomes,approved tray,main andClaude's app/device remain unchanged. Derived technical resources are indexed in publication.json;ART_INVENTORY.csv remains the original-source inventory. Preserve saved IDs andthe distinction between remembered/current garden when integrating. No automatic tale data orlive integration is included.
'''
 payload['README.md']=summary.encode();payload['PUBLICATION.md']=summary.encode();payload['.gitattributes']=b'* text=auto eol=lf\n*.png binary\n*.jpg binary\n'
 if args.stage:
  for relative,data in payload.items():
   target=CENTRAL/PREFIX/relative;target.parent.mkdir(parents=True,exist_ok=True)
   if target.exists():assert target.read_bytes()==data,'Refusing different existing '+relative
   else:target.write_bytes(data)
 for relative,data in payload.items():assert(CENTRAL/PREFIX/relative).read_bytes()==data
 status=git('status','--porcelain','--untracked-files=all',cwd=CENTRAL).decode().splitlines();assert all(line[3:].startswith(PREFIX+'/')for line in status),status
 if args.index:
  indexed={}
  for row in git('ls-files','--stage','-z',PREFIX,cwd=CENTRAL).split(b'\0'):
   if row:
    meta,path=row.decode().split('\t',1);indexed[path]=meta.split()[1]
  assert set(indexed)=={PREFIX+'/'+p for p in payload}
  for relative,data in payload.items():assert indexed[PREFIX+'/'+relative]==hashlib.sha1(('blob '+str(len(data))+'\0').encode()+data).hexdigest(),relative
 print('Central package verified:',len(payload),'files;',len(exports),'runtime textures;all scoped under'+PREFIX)
if __name__=='__main__':main()
