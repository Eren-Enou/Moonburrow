"""Verify repeatable extraction and immutable captured asset fingerprints."""
from prepare_sources import *
import subprocess
def snapshot():
 files=list((SOURCE/'derived').rglob('*'))+list((ROOT/'assets/tales/button_table').glob('*'))
 return{p.relative_to(ROOT).as_posix():sha(p)for p in files if p.is_file()}
def main():
 before=snapshot();subprocess.run([sys.executable,str(ROOT/'tools/button_table/build_assets.py')],cwd=ROOT,check=True)
 after=snapshot();changed=[p for p,digest in before.items()if after.get(p)!=digest]
 dump(REVIEW/'rebuild-verification.json',{'passed':before==after,'files':len(before),'changed':changed,'scope':'Deterministic local extraction/registration from immutable supplied sources, fixed seed, pinned Python packages and stable supplied sRGB profile; no model generation.'})
 assert before==after,changed
 print('BUTTON REBUILD:',len(before),'files reproduced byte-for-byte')
if __name__=='__main__':main()
