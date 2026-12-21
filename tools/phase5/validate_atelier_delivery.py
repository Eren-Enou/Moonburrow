"""Read-only structural audit of a six-component painted Keeper source delivery.

Usage: python tools/phase5/validate_atelier_delivery.py DIRECTORY [REPORT.json]
Each stable ID must appear in a PNG filename; filenames beyond that are Astra's choice.
"""
from pathlib import Path
import hashlib,json,sys
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'.tools/button-python'))
from PIL import Image
import numpy as np
IDS=('celestial_drape','mosswild_collar','ears_elf','mouth_fangs','back_prism','back_moss')
BACKS={'back_prism','back_moss'}
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
    if len(sys.argv) not in (2,3):raise SystemExit('Usage: python tools/phase5/validate_atelier_delivery.py DIRECTORY [REPORT.json]')
    root=Path(sys.argv[1]); files=list(root.rglob('*.png'))
    result={}; errors=[]
    for id in IDS:
        matches=[p for p in files if id in p.stem]
        if not matches:errors.append(f'{id}: no PNG found');continue
        entries=[]
        for p in sorted(matches):
            im=Image.open(p)
            if im.size!=(1024,1280):errors.append(f'{p.name}: expected 1024x1280, got {im.size}')
            if id in BACKS:
                if im.mode not in ('RGB','RGBA'):
                    errors.append(f'{p.name}: backdrop expected RGB or RGBA, got {im.mode}')
            elif im.mode!='RGBA':
                errors.append(f'{p.name}: component expected RGBA, got {im.mode}')
            alpha=np.asarray(im.convert('RGBA').getchannel('A'))
            if id not in BACKS and np.count_nonzero(alpha==0)==0:errors.append(f'{p.name}: no transparent exterior')
            if np.count_nonzero(alpha>0)==0:errors.append(f'{p.name}: empty painting')
            entries.append({'path':str(p),'sha256':sha(p),'size':list(im.size),'mode':im.mode,
                            'transparent_pixels':int(np.count_nonzero(alpha==0)),
                            'partial_alpha_pixels':int(np.count_nonzero((alpha>0)&(alpha<255))),
                            'content_box':list(im.getbbox() or (0,0,0,0))})
        result[id]=entries
    report={'status':'structural intake passed' if not errors else 'structural intake failed',
            'errors':errors,'components':result,'logical_catalogue_size':[512,640],
            'artistic_and_compatibility_review_required':True,
            'straight_alpha_requires_visual_or_source_review':True,
            'runtime_allowlist':[]}
    rendered=json.dumps(report,indent=2)+'\n'
    if len(sys.argv)==3:Path(sys.argv[2]).write_text(rendered,encoding='utf-8')
    print(rendered)
    if errors:raise SystemExit(1)
if __name__=='__main__':main()
