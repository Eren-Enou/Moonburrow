"""Rebuild existing recipes without image generation or source updates."""
from common import *
def frozen():
 return {p.relative_to(ROOT).as_posix():sha(p)for folder in[OUT,SOURCE/'derived',SOURCE/'proof-components',REVIEW/'proofs',REVIEW/'mobile',REVIEW/'velvet72']for p in sorted(folder.rglob('*'))if p.is_file()and p.suffix.lower()in['.png','.jpg']}
def main():
 before=frozen()
 for name in['prepare','hex_solutions','velvet','proofs','scene_candidate']:
  subprocess.run([sys.executable,str(Path(__file__).with_name(name+'.py'))],cwd=ROOT,check=True)
 after=frozen();assert before==after,'Non-deterministic or changed candidate/proof bytes'
 dump(REVIEW/'reproducibility.json',{'passed':True,'byte_identical_images':len(before),'source_revision':json.loads((REVIEW/'snapshots.json').read_text(encoding='utf-8'))['source_revision'],'method':'Re-execute five deterministic recipes against pinned original bytes and retained image-generation output; compare every candidate, native intermediate, proof and mobile image SHA256. No remote refresh or new image generation.'})
 print('Byte-identical rebuild:',len(before),'images')
if __name__=='__main__':main()
