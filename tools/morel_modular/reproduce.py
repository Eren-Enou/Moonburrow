"""Regenerate deterministic extraction/registration/previews andcompare all bytes."""
from common import *
def frozen():return{p.relative_to(ROOT).as_posix():sha(p)for folder in[OUT,SOURCE/'masks',SOURCE/'derived',REVIEW]for p in folder.rglob('*')if p.is_file()and p.suffix.lower()in['.png','.jpg']}
def main():
 before=frozen()
 for name in['prepare','render']:subprocess.run([sys.executable,str(Path(__file__).with_name(name+'.py'))],cwd=ROOT,check=True)
 after=frozen();changed=[k for k in before.keys()|after.keys()if before.get(k)!=after.get(k)];assert not changed,changed
 dump(REVIEW/'reproducibility.json',{'passed':True,'byte_identical_images':len(before),'scope':'Deterministic native masks/cutouts,registered PNGs,allfull/mobile previews and27-case sheets. No image generation orfresh sources. Existing imported inputs remain hash-identical.'})
 print('Byte-identical rebuild:',len(before),'images')
if __name__=='__main__':main()
