"""Prove candidate/source bytes survive deterministic regeneration."""
from build_foods import *
import subprocess,sys

def main():
 protected();paths=list(OUT.glob('*.png'))+list((SRC/'derived').rglob('*.png'))+list((SRC/'generated').glob('*'))
 before={p:sha(p)for p in paths}
 for script in ['build_foods.py','build_tea.py','build_concepts.py']:
  subprocess.run([sys.executable,str(Path(__file__).with_name(script))],check=True,cwd=ROOT)
 assert all(sha(p)==digest for p,digest in before.items()),'rebuild changed bytes'
 protected();dump(REVIEW/'rebuild-check.json',{'passed':True,'files_checked':len(before),'method':'Regenerate all8 candidate PNGs and editable pigment/shadow/mask sources from preserved originals; compare pre/post file SHA256. Original generation files also unchanged. All312 Phase I protected hashes checked before/after.','candidate_sha256':{p.relative_to(ROOT).as_posix():sha(p)for p in OUT.glob('*.png')}});print('Rebuild exact:',len(before),'files')

if __name__=='__main__':main()
