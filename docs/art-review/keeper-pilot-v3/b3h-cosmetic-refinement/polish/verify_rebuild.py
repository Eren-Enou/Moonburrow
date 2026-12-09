"""Reproduce every registered source plus candidate metadata without changes."""
from pathlib import Path
import hashlib,json,subprocess,sys
HERE=Path(__file__).resolve().parent;ROOT=HERE.parents[4]
def read(path):return json.loads(path.read_text(encoding='utf-8'))
def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def main():
 paths=[ROOT/e['file'].removeprefix('res://')for e in read(HERE/'manifest.json')['files']]
 paths.extend(HERE/x for x in ['catalog.json','manifest.json','parameters.json','adaptive_base_recipes.json'])
 before={p.relative_to(ROOT).as_posix():sha(p)for p in paths}
 subprocess.run([sys.executable,str(HERE/'build_polish.py')],cwd=ROOT,check=True)
 changed=[name for name,digest in before.items()if sha(ROOT/name)!=digest]
 result={'passed':not changed,'checked_files':len(before),'changed':changed,'scope':'repeatable preparation from preserved PNG originals on documented Windows/Python/Godot environment; generation seed not exposed'}
 (HERE/'rebuild-verification.json').write_text(json.dumps(result,indent=2)+'\n',encoding='utf-8');assert not changed,changed
 print('B3h polish repeat preparation:',len(before),'registered outputs/metadata byte-identical')
if __name__=='__main__':main()
