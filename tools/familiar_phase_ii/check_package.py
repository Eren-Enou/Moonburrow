"""Check final review links, candidate allowlist and exact archive membership."""
from common import *
import re,zipfile
def main():
 manifest=json.loads((REVIEW/'integration-manifest.json').read_text(encoding='utf-8'));files=manifest['files'];assert len(files)==42
 expected=set()
 for r in files:
  assert sha(ROOT/r['file'])==r['sha256']
  assert sha(ROOT/(r['file']+'.import'))==r['import_sha256']
  expected.update([r['file'],r['file']+'.import'])
 expected.update('review/'+n for n in['integration-manifest.json','velvet-scene-candidate.json','hex-solutions.json'])
 archive=STAGE/'phase-ii-candidates.zip';meta=json.loads((REVIEW/'package-evidence.json').read_text(encoding='utf-8'));assert sha(archive)==meta['sha256']
 with zipfile.ZipFile(archive)as z:
  assert set(z.namelist())==expected and len(z.namelist())==87
  for r in files:assert hashlib.sha256(z.read(r['file'])).hexdigest()==r['sha256']
 links=re.findall(r'(?:src|href)="([^"]+)"',(REVIEW/'index.html').read_text(encoding='utf-8'))
 for link in links:assert (REVIEW/link).resolve().is_file(),link
 assert len(list((REVIEW/'mobile').glob('*.png')))==50
 dump(REVIEW/'package-validation.json',{'passed':True,'candidate_files':42,'archive_members':87,'local_gallery_links_checked':len(links),'mobile_previews':50,'scope':'Hashes, archive allowlist and local HTML file links; not browser rendering or application integration.'})
 print('Package passes:',len(links),'local links,42 textures,87 allowed archive members')
if __name__=='__main__':main()
