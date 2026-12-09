"""Verify production preparation reproduces committed active outputs exactly."""
from pathlib import Path
import hashlib,json,subprocess,sys
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[3]
def read(p):return json.loads(p.read_text(encoding='utf-8'))
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
 paths=[HERE/x for x in ['catalog.json','manifest.json','mask_manifest.json','additional-hair-recipes.json']]
 for manifest in ['manifest.json','mask_manifest.json']:
  paths.extend(ROOT/e['file'].removeprefix('res://')for e in read(HERE/manifest)['files'])
 before={p.relative_to(ROOT).as_posix():sha(p)for p in set(paths)}
 subprocess.run([sys.executable,str(HERE/'build_pack.py')],cwd=ROOT,check=True)
 changed=[name for name,digest in before.items()if sha(ROOT/name)!=digest]
 result={'passed':not changed,'checked_files':len(before),'changed':changed,'scope':'deterministic preparation from preserved generated originals; generation itself is not seed-reproducible'}
 (HERE/'rebuild-verification.json').write_text(json.dumps(result,indent=2)+'\n',encoding='utf-8')
 assert not changed,changed
 print('Production repeat preparation:',len(before),'files byte-identical')
if __name__=='__main__':main()
