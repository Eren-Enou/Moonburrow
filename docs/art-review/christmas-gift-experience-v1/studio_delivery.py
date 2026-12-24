import hashlib, subprocess, sys, zipfile
from pathlib import Path
kind,studio,*names=sys.argv[1:]
base=Path('docs/art-review/christmas-gift-experience-v1')
sha=subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip()
dest=Path(studio)/'zips'/f'{kind}-{sha[:7]}-claude.zip'
with zipfile.ZipFile(dest,'x',zipfile.ZIP_DEFLATED) as z:
    sums=[]
    for name in names:
        path=base/'slots'/(name+'.webp')
        z.write(path,'tools/gift/art/'+path.name)
        sums.append(hashlib.sha256(path.read_bytes()).hexdigest()+'  tools/gift/art/'+path.name)
    z.writestr('SHA256SUMS.txt','\n'.join(sums)+'\n')
    z.writestr('HANDOFF.txt',f'Claude — install the listed WebP files by slot name in tools/gift/art/. Technical reference a33fa27. Art branch art/christmas-gift-experience-v1 at {sha}. Keep the existing live letter, controls, focus, motion preferences and generated QR. Art delivery only.')
with zipfile.ZipFile(dest) as z: assert z.testzip() is None
print(dest)
