"""Check repeat preparation and preserve a frozen capture's input epoch."""
from pathlib import Path
import importlib.util,subprocess,sys
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('b',HERE/'build_styles.py');b=importlib.util.module_from_spec(spec);spec.loader.exec_module(b)
p=b.p
def main():
 paths=[p.path(e['file'])for e in p.read(HERE/'manifest.json')['files']]
 paths += [HERE/x for x in ['catalog.json','cosmetics-library.json','manifest.json','fit-recipes.json','random-recipe.json','lip-mask-recipes.json']]
 before={x:p.io.sha(x)for x in paths}
 subprocess.run([sys.executable,str(HERE/'build_styles.py')],cwd=p.ROOT,check=True)
 changed=[p.res(x)for x,h in before.items()if p.io.sha(x)!=h]
 capture=p.read(HERE/'checks.json');epoch_changed=[x for x,h in capture['input_sha256'].items()if p.io.sha(p.ROOT/x)!=h]
 p.dump(HERE/'rebuild-verification.json',{'passed':not changed and not epoch_changed,'registered_files':len(before),'changed_outputs':changed,'capture_inputs_changed':epoch_changed,'scope':'Repeat preparation of preserved generated sources on documented Windows/Python/Pillow/Godot environment. Image generation seed/model version not exposed.'})
 print('B3H rebuild:',len(before),'outputs; changed',changed,'capture changes',epoch_changed);assert not changed and not epoch_changed
if __name__=='__main__':main()
