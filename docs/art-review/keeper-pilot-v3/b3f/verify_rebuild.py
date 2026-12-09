"""Verify committed-source preparation/deck reproducibility, not AI generation."""
from pathlib import Path
import hashlib,json,subprocess,sys

HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[3]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def snapshot():
 manifest=json.loads((HERE/'manifest.json').read_text())
 paths=[HERE/'catalog.json',HERE/'manifest.json',HERE/'random-recipes.json']
 for entry in manifest['files']:
  p=ROOT/entry['file'].removeprefix('res://');paths.extend([p,p.parent/'logical'/p.name])
 return {p.relative_to(ROOT).as_posix():sha(p)for p in paths}
def main():
 before=snapshot()
 subprocess.run([sys.executable,str(HERE/'build_pilot.py')],cwd=ROOT,check=True)
 after=snapshot();changed=[p for p in before if before[p]!=after.get(p)]
 result={'passed':before==after,'checked_files':len(before),'changed':changed,
  'seed':2026120804,'scope':'repeat deterministic preparation from preserved source bytes and frozen inventory; ingest cache requires exact input/output SHA agreement',
  'not_claimed':'AI image generation bit reproducibility, GPU/device or artistic approval'}
 (HERE/'rebuild-verification.json').write_text(json.dumps(result,indent=2)+'\n',encoding='utf-8')
 print('B3f repeat build:',result)
 if before!=after:raise SystemExit(1)
if __name__=='__main__':main()
