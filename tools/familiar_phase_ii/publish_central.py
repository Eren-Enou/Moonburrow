"""Stage/check exact Phase II art bytes on an isolated central technical branch.

Never commits, pushes, changes branches, overwrites different files or edits originals.
Git publication remains a separate, reviewable command.
"""
from common import *
import argparse,shutil

GAME_REVISION='92383f42d58e0a714be6616aea7fd156bdaef628'
PREFIX='technical/codex-phase-ii'

def main():
 parser=argparse.ArgumentParser();parser.add_argument('--stage',action='store_true');parser.add_argument('--index',action='store_true');args=parser.parse_args()
 assert git('branch','--show-current',cwd=CENTRAL).decode().strip()=='technical/codex-phase-ii'
 manifest=json.loads((REVIEW/'integration-manifest.json').read_text(encoding='utf-8'))
 records=[];payload={}
 def add(src,relative,expected=None):
  assert src.is_file(),src
  digest=sha(src);assert expected is None or digest==expected,src
  target=CENTRAL/PREFIX/relative
  assert target.resolve().is_relative_to((CENTRAL/PREFIX).resolve())
  if target.exists():assert target.is_file()and sha(target)==digest,'Refusing to overwrite different central bytes: '+str(target)
  payload[relative]=(src,digest)
 for r in manifest['files']:
  src=ROOT/r['file'];relative='prepared/'+src.name
  add(src,relative,r['sha256']);add(Path(str(src)+'.import'),relative+'.import',r['import_sha256'])
  records.append({'central_path':PREFIX+'/'+relative,'game_path':r['file'],'sha256':r['sha256'],'frame':r['frame'],'classification':r['classification'],'source_record':r['source_record'],'approval':'technical review candidate; not release approval','application_integration':'not integrated by this art workstream'})
 assert len(records)==42
 for name in['prepared-assets.json','hex-solutions.json','velvet-contract.json','velvet-scene-candidate.json','integration-manifest.json','central-reconciliation.json','atelier-readiness.json','technical-proofs.json','validation.json','godot-check.json','reproducibility.json','package-validation.json','snapshots.json']:
  add(REVIEW/name,'manifests/'+name)
 for name in['hex-paw-fur-v1.png','hex-paw-fur-v1.json']:add(SOURCE/'generated'/name,'source/hex-paw-fur/'+name)
 for name in['HEX-03-paw-edit-mask.png','HEX-03-paw-fur-native-candidate.png']:add(SOURCE/'derived'/name,'source/hex-paw-fur/'+name)
 for name in['candidate-contact-sheet.jpg','velvet-moth-all24.jpg','velvet-rose-all24.jpg','velvet-crescent-all24.jpg']:add(REVIEW/name,'review/'+name)
 index={'format':1,'date':'2026-12-17','source_revision':manifest['snapshots']['source_revision'],'game_repository':'https://github.com/Eren-Enou/Moonburrow','game_art_branch':'art/technical-preparation-phase-ii','game_art_commit':GAME_REVISION,'exports':records,'files':[{'path':PREFIX+'/'+rel,'sha256':digest}for rel,(_,digest)in sorted(payload.items())],'scope':'Actual prepared PNGs and imports, current-contract adaptations, bounded Hex candidates, retained edit source/masks, provenance and review sheets. No approved originals, Morel mature exports, FP3 promotion, live application integration or final release approval.'}
 readme=f'''# Phase II prepared artwork — December17,2026

These are the actual technical-art files, not merely links to the game repository.
They live on dedicated branch `technical/codex-phase-ii`; approved originals remain untouched.

## Contents

- `prepared/`:42 PNGs with their exact Godot import settings:20 approved-source derivatives,19 Velvet current-contract adaptations,3 separately gated Hex alternatives.
- `source/hex-paw-fur/`:retained image-generation output,exact prompt/receipt,native edit and edit mask. No other artwork was regenerated.
- `manifests/`:source paths/revisions/checksums,registration,recoloring/layer contracts and actual validation evidence.
- `review/`:42-texture contact sheet and all72 Velvet combinations on three sheets.
- `publication.json`:exact central path ↔ game-art path/hash mapping.

Source authority remains the approved paintings at `{index['source_revision']}`.
Game artwork package:[{GAME_REVISION[:7]}](https://github.com/Eren-Enou/Moonburrow/tree/{GAME_REVISION}/docs/art-review/familiar-phase-ii).
Full [report](https://github.com/Eren-Enou/Moonburrow/blob/{GAME_REVISION}/docs/art-review/familiar-phase-ii/REPORT.md) and [Claude handoff](https://github.com/Eren-Enou/Moonburrow/blob/{GAME_REVISION}/docs/art-review/familiar-phase-ii/CLAUDE_HANDOFF.md) remain there,with reproducible recipes,13 placement proofs and50 nominal mobile previews.

## Approval and integration boundaries

Technical preparation is separate from artistic approval and app integration. Hex paw fur,notebook reflow and ribbon falloff need review. Velvet40px framing,measured bridge640,432 and invitation overlay are explicit proposals; dusty-rose/rose remains a weak-contrast pairing. Claude's app may use older prepared art: this package does not imply he adopted these changes. Copy selected files only; do not merge the whole art history.

Wisp/Nyx H5 masters are approved; FP2 remains approved older story art; FP3 remains review-only. No Morel mature Dream Garden exports or incomplete Atelier catalogue fragments are included. No reference/archive/diagnostic proof images are offered as runtime artwork. `prepared/` filenames are technical destinations,not new saved IDs. The `.import` files refer to the game paths in publication.json; this source-art repository is not a runnable Godot project.

3,469 checks,42 exact Godot RGBA imports,72 current-domain CPU compositions,202 byte-identical rebuild images and2,991 unchanged historical images passed at the game-art checkpoint. These are host results,not GPU/Android/human acceptance. Actual notebook wrapping,texture residency,scene motion and phone review remain open. All42 base RGBA textures would total118.09MiB if resident together; load selected assets and profile rather than preloading the review bundle.

No application,saves,device,signing material,personal references or approved-source bytes changed. Original artist provenance and earlier approvals are not rewritten by this publication. Final release approval remains separate.
'''
 folder=CENTRAL/PREFIX
 attributes='* text=auto eol=lf\n*.png binary\n*.jpg binary\n'
 if args.stage:
  for relative,(src,_)in payload.items():
   target=folder/relative;target.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(src,target)
  for name,data in [('publication.json',json.dumps(index,indent=2,ensure_ascii=False)+'\n'),('README.md',readme),('.gitattributes',attributes)]:
   target=folder/name
   if target.exists():assert target.read_text(encoding='utf-8')==data,'Refusing different existing '+name
   target.write_text(data,encoding='utf-8',newline='\n')
 for relative,(_,digest)in payload.items():assert sha(folder/relative)==digest
 actual=json.loads((folder/'publication.json').read_text(encoding='utf-8'));assert actual==index
 assert(folder/'README.md').read_text(encoding='utf-8')==readme
 assert(folder/'.gitattributes').read_text(encoding='utf-8')==attributes
 # No unrelated work may be included in the publication checkout.
 status=git('status','--porcelain','--untracked-files=all',cwd=CENTRAL).decode().splitlines()
 assert all(line[3:].startswith(PREFIX+'/')for line in status),status
 if args.index:
  staged={}
  for item in git('ls-files','--stage','-z',PREFIX,cwd=CENTRAL).split(b'\0'):
   if not item:continue
   meta,path=item.decode().split('\t',1);staged[path]=meta.split()[1]
  expected={PREFIX+'/'+r for r in payload}|{PREFIX+'/'+r for r in['publication.json','README.md','.gitattributes']}
  assert set(staged)==expected,'Unexpected/missing indexed files'
  for path in expected:
   data=(CENTRAL/path).read_bytes();digest=hashlib.sha1(('blob '+str(len(data))+'\0').encode()+data).hexdigest()
   assert staged[path]==digest,'Index bytes differ from checked files: '+path
 print('Central publication verified:',len(records),'PNG exports;',len(payload)+3,'files; no original-source changes')

if __name__=='__main__':main()
