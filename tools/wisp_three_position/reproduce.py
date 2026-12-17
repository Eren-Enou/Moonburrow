"""Rebuild the approved-resource preparation without source refresh orgeneration."""
from common import *
def frozen():return{p.relative_to(ROOT).as_posix():sha(p)for folder in[OUT,SOURCE/'derived',SOURCE/'masks',REVIEW]for p in folder.rglob('*')if p.is_file()and p.suffix.lower()in['.png','.jpg']}
def main():
 before=frozen()
 for name in['prepare','render']:subprocess.run([sys.executable,str(Path(__file__).with_name(name+'.py'))],cwd=ROOT,check=True)
 after=frozen();assert before==after,[p for p in before.keys()|after.keys()if before.get(p)!=after.get(p)]
 dump(REVIEW/'reproducibility.json',{'passed':True,'byte_identical_images':len(before),'scope':'Approved-source reuse,static alpha factorization,cropped textures,FP3 normalization andthree-position/full/mobile/detail previews. No image generation;frozen source snapshot retained.'});print('Wisp byte-identical rebuild:',len(before),'images')
if __name__=='__main__':main()
