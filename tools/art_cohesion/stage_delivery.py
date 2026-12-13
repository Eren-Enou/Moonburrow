"""Materialize exactly the reviewed selection, never the entire art history."""
from common import *
import shutil,zipfile

def main():
 selection=json.loads((REVIEW/'integration-manifest.json').read_text(encoding='utf-8'));folder=STAGE/'claude-runtime-candidates';folder.mkdir(parents=True,exist_ok=True);copied=[]
 for r in selection['files']:
  p=ROOT/r['path'];assert sha(p)==r['sha256'];q=folder/r['path'];q.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,q);copied.append(r['path'])
  if'import_path'in r:
   source=ROOT/r['import_path'];assert source.exists();target=folder/r['import_path'];shutil.copyfile(source,target);copied.append(r['import_path'])
 # Refuse extras from an old selection rather than silently shipping them.
 allowed=set(copied)|{'manifest.json','README.txt'};actual={p.relative_to(folder).as_posix()for p in folder.rglob('*')if p.is_file()};assert actual<=allowed,sorted(actual-allowed)
 dump(folder/'manifest.json',selection)
 (folder/'README.txt').write_text('Review candidates only. No application integration or final release approval. Includes only selected prepared textures, imports and necessary metadata. Excludes blocked Hex pose/page, master/reference/archive sources, diagnostics, local unprojected masks and unrelated work. Only the selected60 PNGs are in this archive. Read the committed REPORT.md and CLAUDE_HANDOFF.md. Do not merge whole artwork history.\n',encoding='utf-8')
 archive=STAGE/'moonburrow-approved-source-candidates-v1.zip'
 with zipfile.ZipFile(archive,'w',zipfile.ZIP_DEFLATED,compresslevel=6)as z:
  for p in sorted(folder.rglob('*')):
   if p.is_file():
    info=zipfile.ZipInfo(p.relative_to(folder).as_posix(),(2026,12,13,0,0,0));info.compress_type=zipfile.ZIP_DEFLATED;z.writestr(info,p.read_bytes())
 available=json.loads((REVIEW/'atelier-available/manifest.json').read_text(encoding='utf-8'));target=STAGE/'atelier-available';target.mkdir(exist_ok=True)
 for r in available['files']:
  p=ROOT/r['path']if r['origin_snapshot']=='artwork-derivative'else SNAPSHOT/r['path'];assert sha(p)==r['sha256'];q=target/r['path'];q.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,q)
 shutil.copyfile(REVIEW/'atelier-available/catalog.fragment.json',target/'catalog.fragment.json');shutil.copyfile(REVIEW/'atelier-available/manifest.json',target/'manifest.json')
 allowed={r['path']for r in available['files']}|{'catalog.fragment.json','manifest.json'}
 for p in target.rglob('*'):
  if p.is_file()and p.relative_to(target).as_posix()not in allowed:
   # Only the one known generated scratch copy made obsolete by the bounded
   # blush correction may be removed; never recursively clean a computed path.
   fix=json.loads((REVIEW/'blush-correction.json').read_text(encoding='utf-8'))
   assert target.resolve().is_relative_to((ROOT/'.tools').resolve())
   assert p.relative_to(target).as_posix()==fix['source']and sha(p)==fix['source_sha256'],p
   p.unlink()
 dump(REVIEW/'delivery-selection-check.json',{'passed':True,'selected_candidate_pngs':len(selection['files']),'prepared_archive_entries':len(copied)+2,'archive_sha256':sha(archive),'archive_bytes':archive.stat().st_size,'available_atelier_resources':len(available['files']),'six_existing_ids_still_missing':available['missing_existing_ids'],'scope':'Clean local candidate archive and partial available-art folder; neither approved for activation. No source references/archive/history/diagnostic images in proposed runtime archive. Local artifacts under ignored.tools; committed generators/manifests reproduce them.'})
 print('Clean candidate archive:',len(selection['files']),'PNGs;',len(copied)+2,'entries. Atelier:',len(available['files']),'available resources; six gaps explicit.')

if __name__=='__main__':main()
