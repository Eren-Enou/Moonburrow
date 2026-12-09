"""Apply current lossless metadata to new assets, recapture imported-input proof.

Run only after the full capture terminates. Do not touch historical metadata.
"""
from pathlib import Path
import importlib.util,re,subprocess,sys
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('r',HERE/'run_styles.py');r=importlib.util.module_from_spec(spec);spec.loader.exec_module(r)
p=r.p
def main():
 before={x.name:p.io.sha(x)for x in(HERE/'curated-imported-individual').glob('*.png')}
 subprocess.run([sys.executable,str(HERE/'configure_imports.py')],cwd=p.ROOT,check=True)
 result=subprocess.run([str(r.r.r.GODOT),'--headless','--audio-driver','Dummy','--path',str(p.ROOT),'--editor','--import'],cwd=p.ROOT,capture_output=True,text=True,timeout=300)
 assert result.returncode==0 and 'SCRIPT ERROR'not in result.stdout+result.stderr,(result.stdout+result.stderr)[-3000:]
 settings={'compress/mode':'0','mipmaps/generate':'false','process/size_limit':'512','detect_3d/compress_to':'0'}
 files={}
 for file in(p.ROOT/'assets/keepers/pilot-v3/b3h-cosmetics/styles').rglob('*.png.import'):
  text=file.read_text(encoding='utf-8')
  assert all(re.search('^'+re.escape(k)+'='+v+'$',text,re.M)for k,v in settings.items()),str(file)
  files[file.relative_to(p.ROOT).as_posix()]=p.io.sha(file)
 c=p.read(HERE/'catalog.json');c['selected_looks']=c['curated_looks'];temp=p.ROOT/'.tools/art-work/v3/b3h/import-recheck.json';p.dump(temp,c)
 outcomes=r.godot(p.res(HERE/'contract_review.gd'),[HERE/'curated-imported.png',p.res(temp),'selected_looks',1,4,'full','imported'])
 after={x.name:p.io.sha(x)for x in(HERE/'curated-imported-individual').glob('*.png')}
 assert before==after,'Import normalization changed pixels; regenerate full final evidence before acceptance'
 p.dump(HERE/'import-verification.json',{'passed':True,'import_settings':settings,'metadata_files':files,'imported_portrait_pixels_unchanged':True,'portrait_sha256':after,'outcomes':outcomes,'scope':'New styles subtree only; unchanged historical masks require staged import normalization at eventual approved integration. CPU imported-input proof, not GPU/Android.'})
 print('B3H import verification:',len(files),'metadata files; four imported-input portraits byte-identical')
if __name__=='__main__':main()
