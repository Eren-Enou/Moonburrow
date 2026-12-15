"""Pin central provenance, reuse known bytes, distinguish all approval roles."""
from common import *
import csv,collections,io,zipfile,shutil

def main():
 for p in [SOURCE,REVIEW] :p.mkdir(parents=True,exist_ok=True);(p/'.gdignore').write_text('',encoding='utf-8')
 revision=git('rev-parse','HEAD',cwd=CENTRAL).decode().strip();app=git('rev-parse','origin/feat/keepers-atelier').decode().strip();baseline=git('rev-parse','b55636e').decode().strip()
 records=list(csv.DictReader((CENTRAL/'ART_INVENTORY.csv').open(encoding='utf-8-sig',newline='')));tree=set(git('ls-tree','-r','--name-only',revision,cwd=CENTRAL).decode().splitlines())
 old=json.loads((ROOT/'docs/art-review/cohesion-2026-12-13/inbox-inventory.json').read_text(encoding='utf-8'))['records'];old_by_hash={r['sha256']:r for r in old};inventory=[]
 for r in records:
  path=r['file'];category=path.split('/')[0];exists=(CENTRAL/path).is_file();previous=old_by_hash.get(r['sha256']);verified=False;details={}
  if exists:
   assert sha(CENTRAL/path)==r['sha256'],path;verified=True
   if Path(path).suffix.lower()in['.png','.webp','.jpg']:
    im=Image.open(CENTRAL/path);a=np.array(im.convert('RGBA'))[:,:,3];details={'frame':list(im.size),'mode':im.mode,'transparent_pixels':int(np.count_nonzero(a==0))}
  approval='approved-source'if category=='approved'else'review-candidate'if category=='review'else'proof-only'if category=='proofs'else'reference-only'if category=='reference'else'superseded-or-archive'
  inventory.append({**r,'central_revision':revision,'approval_role':approval,'present_in_git':path in tree,'bytes_verified_here':verified,'previously_prepared_source_id':previous['asset_id']if previous else None,'existing_derivative':('assets/art-prepared/hex-velvet-v1/'+previous['asset_id']+'.png')if previous and(ROOT/'assets/art-prepared/hex-velvet-v1'/(previous['asset_id']+'.png')).exists()else None,'details':details,'action':'reuse prior preparation'if previous else'prepare approved source'if approval=='approved-source'else'do not promote to runtime'})
 # Only one reference required for a bounded constellation proof is read;
 # never copy the whole reference/archive history into the game repository.
 ref='reference/nyx/NYX-03_v1.png';target=STAGE/ref;target.parent.mkdir(parents=True,exist_ok=True);target.write_bytes(git('show',revision+':'+ref,cwd=CENTRAL));assert sha(target)==next(r['sha256']for r in records if r['file']==ref)
 snapshots={'date':'2026-12-15','artwork_baseline':baseline,'application':app,'source_repository':'https://github.com/Eren-Enou/moonburrow-art','source_revision':revision,'source_branch':'technical/codex-phase-ii','game_artwork_branch':'art/technical-preparation-phase-ii','source_policy':'Source originals remain in central repository; preserve pinned paths/hashes, reuse existing local preserved bytes; do not recopy history.'}
 dump(REVIEW/'snapshots.json',snapshots);dump(REVIEW/'central-reconciliation.json',{'records':inventory,'rows':len(records),'published':sum(r['kind']=='published file'for r in records),'aliases':sum(r['kind']=='identical source alias'for r in records),'prior_sources_found':len({r['sha256']for r in inventory if r['previously_prepared_source_id']}),'approval_findings':['WISP-00 H5 and NYX-00 H5 are approved masters; previous H4 masters are archived.','WISP-01 FP2 and NYX-01 FP2 remain approved story sources; FP3 is review-only. Their older forehead motifs may differ from H5: record, do not silently harmonize.','Morel mature Living Dream Garden remains under refinement. No mature-outcome exports authorized.','approved/ denotes artistic source selection, not technical or application readiness.','Aliases do not create additional assets; archive/reference/proof entries never become runtime sources automatically.']})
 if not(APP/'content/catalog.json').exists():
  data=git('archive','--format=zip',app,'content','docs','scripts','assets','tools','tests','project.godot','export_presets.cfg')
  APP.mkdir(parents=True,exist_ok=True)
  with zipfile.ZipFile(io.BytesIO(data))as z:z.extractall(APP)
 shutil.copyfile(CENTRAL/'README.md',SOURCE/'CENTRAL_README_SNAPSHOT.md');shutil.copyfile(CENTRAL/'ART_INVENTORY.csv',SOURCE/'CENTRAL_INVENTORY_SNAPSHOT.csv')
 shutil.copyfile(Path('C:/Users/Aaron/.codex/attachments/3eba750f-4b6f-454a-adbc-3b0b8c29fcd5/Pasted text.txt'),SOURCE/'DEVELOPER_BRIEF.txt')
 print('Central revision',revision,'rows',len(records),'prior sources',len({r['sha256']for r in inventory if r['previously_prepared_source_id']}))
 for r in inventory:
  if r['bytes_verified_here']and r['approval_role']=='approved-source'and not r['previously_prepared_source_id']:print(r['file'],r['details'])

if __name__=='__main__':main()
