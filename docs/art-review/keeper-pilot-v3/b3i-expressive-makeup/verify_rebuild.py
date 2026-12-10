"""Repeat source preparation; verify current captured inputs and import flags."""
from pathlib import Path
import importlib.util,subprocess,sys,re
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('b',HERE/'build_pass.py');b=importlib.util.module_from_spec(spec);spec.loader.exec_module(b)
p=b.p
def main():
 files=[p.path(x['file'])for x in p.read(HERE/'manifest.json')['files']]+[HERE/x for x in ['catalog.json','manifest.json','cosmetics-library.json','recipes.json']]
 before={x:p.io.sha(x)for x in files};subprocess.run([sys.executable,str(HERE/'build_pass.py')],cwd=p.ROOT,check=True)
 changed=[p.res(x)for x,h in before.items()if p.io.sha(x)!=h]
 capture=p.read(HERE/'checks.json');epoch=[name for name,h in capture['input_sha256'].items()if p.io.sha(p.ROOT/name)!=h]
 settings={'compress/mode':'0','mipmaps/generate':'false','process/size_limit':'512','detect_3d/compress_to':'0'};imports={};bad=[]
 for file in b.ASSET.rglob('*.png.import'):
  text=file.read_text(encoding='utf-8');imports[file.relative_to(p.ROOT).as_posix()]=p.io.sha(file)
  if not all(re.search('^'+re.escape(k)+'='+v+'$',text,re.M)for k,v in settings.items()):bad.append(str(file))
 p.dump(HERE/'rebuild-verification.json',{'passed':not changed and not epoch and not bad,'registered_outputs':len(before),'changed_outputs':changed,'capture_inputs_changed':epoch,'import_settings':settings,'import_metadata_sha256':imports,'invalid_imports':bad,'scope':'Preserved generated originals -> deterministic preparation on documented Windows/Python/Godot. CPU imported-resource checks, not Android/GPU acceptance.'})
 print('B3i rebuild:',len(before),'outputs;',len(imports),'import metadata;',len(changed+epoch+bad),'failures');assert not changed and not epoch and not bad
if __name__=='__main__':main()
