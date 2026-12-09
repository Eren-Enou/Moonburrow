"""Art-owned import normalization; never modify shared tools/old asset metadata.

The art baseline's set_import_cap.py predates Claude's --masks option. Match the
current agreed lossless settings only for this new bounded styles subtree.
"""
from pathlib import Path
import re
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[4]
ASSET=ROOT/'assets/keepers/pilot-v3/b3h-cosmetics/styles'
SETTINGS={'compress/mode':'0','mipmaps/generate':'false','process/size_limit':'512','detect_3d/compress_to':'0'}
def main():
 count=0
 for file in sorted(ASSET.rglob('*.png.import')):
  text=file.read_text(encoding='utf-8');updated=text
  for key,value in SETTINGS.items():
   assert re.search('^'+re.escape(key)+'=',updated,re.M),str(file)+' missing '+key
   updated=re.sub('^'+re.escape(key)+'=.*$',key+'='+value,updated,flags=re.M)
  if updated!=text:file.write_text(updated,encoding='utf-8',newline='\n');count+=1
 print('B3H import metadata:',count,'new-style files normalized; original assets untouched')
if __name__=='__main__':main()
