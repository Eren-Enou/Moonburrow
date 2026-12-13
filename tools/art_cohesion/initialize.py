"""Freeze read-only application snapshot and preserve the supplied inbox."""
from common import *
import shutil,csv,zipfile,io
def main():
 REVIEW.mkdir(parents=True,exist_ok=True);SOURCE.mkdir(parents=True,exist_ok=True)
 for p in [REVIEW,SOURCE]:(p/'.gdignore').write_text('',encoding='utf-8')
 app=git('rev-parse','origin/feat/keepers-atelier').decode().strip();art=git('rev-parse','origin/art/keeper-pilot-v3').decode().strip();baseline=git('rev-parse','HEAD').decode().strip()
 snapshot_record=REVIEW/'snapshots.json'
 if snapshot_record.exists():
  old=json.loads(snapshot_record.read_text(encoding="utf-8"));assert old['application']==app,'Remote advanced; use existing frozen snapshot or explicitly version a new audit'
 else:dump(snapshot_record,{'application':app,'keeper_art':art,'artwork_start':baseline,'source_inbox':'Moonburrow-Art-Inbox/Moonburrow_Hex_Velvet_Art_Inbox','date':'2026-12-13','scope':'Git objects read only; no sibling checkout/device access'})
 if not(SNAPSHOT/'content/catalog.json').exists():
  data=git('archive','--format=zip',app,'content','docs','scripts','assets','tools','tests','project.godot','export_presets.cfg')
  SNAPSHOT.mkdir(parents=True,exist_ok=True)
  with zipfile.ZipFile(io.BytesIO(data))as z:z.extractall(SNAPSHOT)
 rows=list(csv.DictReader((COLLECTION/'manifest.csv').open(encoding='utf-8-sig',newline='')));records=[]
 for r in rows:
  src=COLLECTION/r['archive_path'];assert sha(src)==r['sha256'],r['asset_id'];im=Image.open(src);assert im.size==(int(r['width']),int(r['height']))
  dst=SOURCE/'inbox'/r['archive_path'];dst.parent.mkdir(parents=True,exist_ok=True)
  if dst.exists():assert sha(dst)==r['sha256']
  else:shutil.copyfile(src,dst)
  a=np.array(im.convert('RGBA'))[:,:,3];records.append({**r,'preserved':dst.relative_to(ROOT).as_posix(),'mode':im.mode,'alpha_zero':int(np.count_nonzero(a==0)),'alpha_partial':int(np.count_nonzero((a>0)&(a<255))),'alpha_bbox':im.convert('RGBA').getchannel('A').getbbox(),'runtime_eligible':r['category']=='approved_source'and r['asset_id']not in ['HEX-00','HEX-04','VELVET-00']})
 for rel in ['README_Codex.md','manifest.csv','documentation/Hex_A_Most_Remarkable_Accident.md','review/Hex_contact_sheet.jpg','review/Velvet_contact_sheet.jpg']:
  p=SOURCE/'inbox'/rel;p.parent.mkdir(parents=True,exist_ok=True)
  if p.exists():assert sha(p)==sha(COLLECTION/rel)
  else:shutil.copyfile(COLLECTION/rel,p)
 brief=Path('C:/Users/Aaron/.codex/attachments/1451367c-04a3-440f-8eca-1b4908891a60/Pasted text.txt');shutil.copyfile(brief,SOURCE/'DEVELOPER_BRIEF.txt')
 dump(REVIEW/'inbox-inventory.json',{'verified_sources':len(rows),'records':records})
 print('Frozen app',app,'; preserved',len(rows),'verified source originals')
 for r in records:print(r['asset_id'],r['mode'],'partial',r['alpha_partial'],'zero',r['alpha_zero'],'bbox',r['alpha_bbox'])
if __name__=='__main__':main()
