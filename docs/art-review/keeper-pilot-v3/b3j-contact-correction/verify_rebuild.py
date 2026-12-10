"""Rebuild the correction without changing captured inputs or historical art."""
import importlib.util,subprocess
from pathlib import Path
HERE=Path(__file__).resolve().parent
s=importlib.util.spec_from_file_location('r',HERE/'run_correction.py');r=importlib.util.module_from_spec(s);s.loader.exec_module(r)
if __name__=='__main__':
 before=r.hashes()
 for script in ['measure_contact.py','build_correction.py','audit_contact.py']:
  subprocess.run(['python',str(HERE/script)],cwd=r.p.ROOT,check=True)
 after=r.hashes();changed=[x for x,d in before.items()if after.get(x)!=d]
 r.p.dump(HERE/'rebuild-verification.json',{'passed':not changed,'files':len(before),'changed':changed,'scope':'Deterministic derived mask/registration preparation from preserved original paints; no image-model determinism claim.'})
 assert not changed,changed
 print('B3J REBUILD:',len(before),'inputs reproduced byte-for-byte')
