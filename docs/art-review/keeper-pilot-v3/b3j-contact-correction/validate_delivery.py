"""Validate frozen capture, repeatability, exports/imports and review links."""
import importlib.util,json,re
from pathlib import Path
HERE=Path(__file__).resolve().parent
s=importlib.util.spec_from_file_location('r',HERE/'run_correction.py');r=importlib.util.module_from_spec(s);s.loader.exec_module(r)
p=r.p
def main():
 count=0
 def check(value,label):
  nonlocal count
  count+=1
  assert value,label
 capture=p.read(HERE/'checks.json')
 for name in ['checks.json','source-audit.json','occlusion-checks.json','rebuild-verification.json']:
  check(p.read(HERE/name)['passed'],name)
 for file,digest in capture['input_sha256'].items():check(p.io.sha(p.ROOT/file)==digest,'frozen '+file)
 prior=p.read(r.b.OLD/'cosmetics-library.json')['cosmetics'];lib=p.read(HERE/'cosmetics-library.json')['cosmetics']
 for kind in lib:
  check([x['id']for x in lib[kind]['styles']]==[x['id']for x in prior[kind]['styles']],'canonical IDs '+kind)
 for kind in ['blush','lipstick']:check(lib[kind]==prior[kind],'untouched '+kind)
 for file in r.b.ASSET.rglob('*.png.import'):
  text=file.read_text()
  for literal in ['compress/mode=0','mipmaps/generate=false','process/size_limit=512','detect_3d/compress_to=0']:check(literal in text,'import '+str(file)+' '+literal)
 proofs=[p.read(x)for x in HERE.glob('*.png.proof.json')if not x.name.startswith('preview-')]
 check(sum(x['count']for x in proofs)==419,'419 captured cells')
 check(len(proofs)==16,'16 capture sheets')
 for link in re.findall(r'(?:href|src)="([^"]+)"',(HERE/'index.html').read_text(encoding='utf-8')):check((HERE/link).is_file(),'local link '+link)
 p.dump(HERE/'DELIVERY_AUDIT.json',{'passed':True,'checks':count,'capture_cells':419,'capture_sheets':16,'frozen_input_files':len(capture['input_sha256']),'scope':'Art-only source/imported CPU correction; no live/GPU/device acceptance.'})
 print('B3J DELIVERY:',count,'checks pass')
if __name__=='__main__':main()
