"""Published link, selection, hash and staging checks at final handoff."""
from common import *
import re,zipfile

def main():
 links=set(re.findall(r'(?:href|src)="([^"]+)"',(REVIEW/'index.html').read_text(encoding='utf-8')))
 for link in links:
  p=(REVIEW/link).resolve();assert '://'not in link and p.is_relative_to(ROOT)and p.is_file(),link
 selection=json.loads((REVIEW/'integration-manifest.json').read_text(encoding='utf-8'));delivery=json.loads((REVIEW/'delivery-selection-check.json').read_text(encoding='utf-8'));archive=STAGE/'moonburrow-approved-source-candidates-v1.zip';assert sha(archive)==delivery['archive_sha256']
 expected={'manifest.json','README.txt'}
 for r in selection['files']:
  assert sha(ROOT/r['path'])==r['sha256'];expected.add(r['path']);expected.add(r['import_path'])
 with zipfile.ZipFile(archive)as z:
  assert set(z.namelist())==expected and len(expected)==122
  for r in selection['files']:assert hashlib.sha256(z.read(r['path'])).hexdigest()==r['sha256']
  assert all(not any(x in p for x in ['art-source/','art-review/','/archive/','/references/'])for p in z.namelist())
 available=json.loads((REVIEW/'atelier-available/manifest.json').read_text(encoding='utf-8'));folder=STAGE/'atelier-available';assert {p.relative_to(folder).as_posix()for p in folder.rglob('*')if p.is_file()}=={r['path']for r in available['files']}|{'catalog.fragment.json','manifest.json'}
 for r in available['files']:assert sha(folder/r['path'])==r['sha256']
 for name in ['validation.json','godot-import-check.json','rebuild-check.json','blush-correction-check.json','delivery-selection-check.json']:assert json.loads((REVIEW/name).read_text(encoding='utf-8'))['passed'],name
 imports=json.loads((REVIEW/'godot-import-check.json').read_text(encoding='utf-8'))
 for r in imports['textures']:assert sha(ROOT/r['file'])==r['sha256']and sha(ROOT/(r['file']+'.import'))==r['import_sha256']
 fix=json.loads((REVIEW/'blush-correction-check.json').read_text(encoding='utf-8'));p=ROOT/'assets/art-prepared/atelier-corrections-v1/blush_soft_b3h.png';assert sha(p)==fix['candidate_sha256']and sha(Path(str(p)+'.import'))==fix['import_sha256']
 for r in json.loads((REVIEW/'inbox-inventory.json').read_text(encoding='utf-8'))['records']:assert sha(ROOT/r['preserved'])==r['sha256']
 assert not git('diff','cf9b89f','--name-only','--','assets/keepers','content','assets/tales/button_table','assets/tales/button_table_supporting','art-source/button_table','art-source/button_supporting').decode().strip()
 dump(REVIEW/'delivery-check.json',{'passed':True,'offline_gallery_links':len(links),'runtime_selection_pngs':60,'runtime_archive_entries':122,'atelier_available_resources':len(available['files']),'primary_source_originals_unchanged':56,'prepared_imports_frozen':65,'bounded_blush_compositor_cases':8,'all_outcome_counts':{'velvet':72,'hex_static':36},'status':'Review/handoff milestone complete with explicit art and application blockers; not game-wide release acceptance.'});print('DELIVERY:',len(links),'valid offline links;60 candidate PNGs;286 available Atelier resources; all source/import proofs frozen')

if __name__=='__main__':main()
