"""Frozen-source staging/index check onthe dedicated central technical branch."""
from common import *
import argparse
PREFIX='technical/wisp-three-position-v1'
def main():
 parser=argparse.ArgumentParser();parser.add_argument('--game-commit',required=True);parser.add_argument('--stage',action='store_true');parser.add_argument('--index',action='store_true');args=parser.parse_args()
 assert git('branch','--show-current',cwd=CENTRAL).decode().strip()=='technical/wisp-three-position-v1'
 revision=git('rev-parse',args.game_commit).decode().strip();manifest=json.loads(git('show',revision+':docs/art-review/wisp-three-position-v1/integration-manifest.json').decode('utf-8'));payload={};exports=[]
 def add(relative,path):
  data=git('show',revision+':'+path.relative_to(ROOT).as_posix());target=CENTRAL/PREFIX/relative
  if target.exists():assert target.read_bytes()==data,'Refusing different existing '+relative
  payload[relative]=data
 for r in manifest['files']:
  p=ROOT/r['file'];assert sha(p)==r['sha256'];name='prepared/'+p.name;add(name,p);add(name+'.import',Path(str(p)+'.import'));exports.append({'id':r['id'],'central_path':PREFIX+'/'+name,'sha256':r['sha256'],'game_art_path':r['file'],'application_destination':r['application_destination'],'source':r['source'],'frame':r['frame'],'centre_at':r['centre_at'],'order':r['order']})
 assert len(exports)==5
 for base,destination in[(SOURCE,'source'),(REVIEW,'preview')]:
  for p in base.rglob('*'):
   if p.is_file():
    relative=destination+'/'+p.relative_to(base).as_posix()
    if p.name=='CLAUDE_HANDOFF.md':payload[relative]=git('show',revision+':'+p.relative_to(ROOT).as_posix()).decode('utf-8').replace('../../WISP_THREE_POSITION_STATUS.md','../PUBLICATION.md').encode()
    else:add(relative,p)
 for p in Path(__file__).parent.glob('*'):
  if p.suffix in['.py','.gd']:add('recipes/'+p.name,p)
 summary=f'''# Wisp — approved three-position artwork

The developer approved FP3 andthe refined reflection/glow for development andrequested all3positions. The static preparation isvalidated. Final release andactual app/GPU/motion/Android/save acceptance remain separate.

- [Claude handoff](preview/CLAUDE_HANDOFF.md)
- [Report](preview/REPORT.md) / [offline gallery](preview/index.html)
- [Three-position sheet](preview/three-positions.jpg)
- [Left](preview/WISP-left.png) / [Centre](preview/WISP-centre.png) / [Right](preview/WISP-right.png)
- [Exact runtime allowlist](preview/integration-manifest.json) / [positions andlayers](preview/composites.json)
- [Approval receipt](source/approval.json) / [validation](preview/validation.json) / [Godot](preview/godot-check.json) / [rebuild](preview/reproducibility.json)

Five runtime PNGs/imports in prepared/:originalMoonwater,lantern,separate reflection,separate glow,FP3 storypose. Canvas1280×801;visiblecontacts330/640/950 aty460;at=top-left. Sharedsmalltextures,not flattened scene replacements. FP2/sourcepaintings remain unchanged;H5 already integrated byClaude andnot replaced. No newimagegeneration.

3586 checks;3497 priorimages unchanged;5exact GodotRGBA imports;3current-domain CPUcomposites;approvedeffect appearance within1/255 inallpositions;22byte-identical rebuiltimages. BaseRGBA4.858MiB total/4.057MiB scene-only calculated,not runtimeprofiling. Coldimport stopped duringunusedfontprocessing;fonts excluded fromnon-UI fixture andfinalchainpassed.

Source/masks/recipe snapshots andpreview evidence are notruntime resources. Canonical runnable pipeline is [game-art {revision[:7]}](https://github.com/Eren-Enou/Moonburrow/tree/{revision}/tools/wisp_three_position);relocated recipes here are preserved source snapshots requiring that worktree layout/dependencies. Current scene fixture IDs are nonshipping,not approved narrative orsaves. Preserve originalWISP-02;do not substitute newerexplorationMoonwaterV2 orwarp theentireopaquepainting. Morel approval remainsseparate. No main/app branchmerge authorized.
'''
 payload['README.md']=summary.encode();payload['PUBLICATION.md']=summary.encode();payload['.gitattributes']=b'* text=auto eol=lf\n*.png binary\n*.jpg binary\n'
 publication={'date':'2026-12-17','game_art_commit':revision,'game_art_branch':'art/wisp-three-position-v1','central_branch':'technical/wisp-three-position-v1','exports':exports,'files':[{'path':PREFIX+'/'+path,'sha256':hashlib.sha256(data).hexdigest()}for path,data in sorted(payload.items())],'approval':'FP3 andrefinedreflection/glow approved fordevelopment;3position preparation authorized. Finalrelease andactual app/GPU/Android acceptance separate.','runtime_resources':5,'positions':3,'no_source_painting_or_live_application_changes':True}
 payload['publication.json']=(json.dumps(publication,indent=2,ensure_ascii=False)+'\n').encode()
 if args.stage:
  for relative,data in payload.items():
   target=CENTRAL/PREFIX/relative;target.parent.mkdir(parents=True,exist_ok=True)
   if target.exists():assert target.read_bytes()==data,'Refusing different existing '+relative
   else:target.write_bytes(data)
 for relative,data in payload.items():assert(CENTRAL/PREFIX/relative).read_bytes()==data
 status=git('status','--porcelain','--untracked-files=all',cwd=CENTRAL).decode().splitlines();assert all(r[3:]=='README.md'or r[3:].startswith(PREFIX+'/')for r in status),status
 if args.index:
  indexed={}
  for row in git('ls-files','--stage','-z',PREFIX,cwd=CENTRAL).split(b'\0'):
   if row:
    info,path=row.decode().split('\t',1);indexed[path]=info.split()[1]
  assert set(indexed)=={PREFIX+'/'+p for p in payload}
  for path,data in payload.items():assert indexed[PREFIX+'/'+path]==hashlib.sha1(('blob '+str(len(data))+'\0').encode()+data).hexdigest(),path
 print('Central Wisp package verified:',len(payload),'files;5runtime textures,3positions')
if __name__=='__main__':main()
