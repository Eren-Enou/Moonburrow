"""Structural intake gate for Astra's three registered painted ivory value maps.

Usage: python tools/phase5/validate_velvet_maps.py DIRECTORY [REPORT.json]
The gate deliberately does not decide whether painted folds are artistically good.
"""
from pathlib import Path
import hashlib, json, sys
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'.tools/button-python'))
from PIL import Image
import numpy as np

def sha(path): return hashlib.sha256(path.read_bytes()).hexdigest()

def inspect(path,coverage):
    im=Image.open(path)
    if im.size!=(640,320): raise ValueError(f'{path.name}: expected 640x320, got {im.size}')
    if im.mode not in ('L','LA','RGBA'):
        raise ValueError(f'{path.name}: expected L, LA or grayscale RGBA, got {im.mode}')
    arr=np.asarray(im)
    if im.mode=='L': value=arr; alpha=None
    elif im.mode=='LA': value=arr[:,:,0]; alpha=arr[:,:,1]
    else:
        if not (np.array_equal(arr[:,:,0],arr[:,:,1]) and np.array_equal(arr[:,:,0],arr[:,:,2])):
            raise ValueError(f'{path.name}: RGBA channels are not grayscale')
        value=arr[:,:,0]; alpha=arr[:,:,3]
    fabric=np.asarray(Image.open(coverage).convert('L'))>0
    exterior=~fabric
    if alpha is None:
        outside_bad=np.count_nonzero(value[exterior]!=255)
        if outside_bad: raise ValueError(f'{path.name}: {outside_bad} nonfabric pixels are not neutral white')
    else:
        outside_bad=np.count_nonzero(alpha[exterior]!=0)
        if outside_bad: raise ValueError(f'{path.name}: {outside_bad} nonfabric pixels have nonzero alpha')
        missing=np.count_nonzero((alpha==0)&fabric)
        if missing: raise ValueError(f'{path.name}: {missing} fabric pixels lack map coverage')
    if not np.any(fabric): raise ValueError(f'{path.name}: empty fabric coverage')
    values=value[fabric]
    spread=float(np.percentile(values,95)-np.percentile(values,5))
    if int(values.max())-int(values.min())<16 or spread<8:
        raise ValueError(f'{path.name}: insufficient painted value range for intake (range {int(values.max())-int(values.min())}, P95-P05 {spread:.1f}); visual review still determines fold quality')
    highlight_share=float(np.count_nonzero(values>=245)/len(values))
    return {'file':str(path),'sha256':sha(path),'mode':im.mode,'size':[640,320],
            'fabric_pixels':int(np.count_nonzero(fabric)),
            'fabric_value_min':int(values.min()),'fabric_value_p05':float(np.percentile(values,5)),
            'fabric_value_median':float(np.median(values)),'fabric_value_p95':float(np.percentile(values,95)),
            'fabric_value_max':int(values.max()),
            'fabric_value_range':int(values.max())-int(values.min()),
            'fabric_p95_minus_p05':spread,
            'fabric_highlight_fraction_ge_245':highlight_share,
            'highlight_review_warning':highlight_share<0.05,
            'protected_nonfabric_neutral':True,'registration':'640x320 top-left, no resampling',
            'artistic_fold_depth_approved':False}

def main():
    if len(sys.argv) not in (2,3):
        raise SystemExit('Usage: python tools/phase5/validate_velvet_maps.py DIRECTORY [REPORT.json]')
    directory=Path(sys.argv[1]); results={}
    for suffix,letter in [('06A','A'),('06B','B'),('06C','C')]:
        path=directory/f'VELVET-{suffix}-fold-value.png'
        coverage=ROOT/f'art-source/velvet-material-v3/masks/{letter}-fabric.png'
        if not path.is_file(): raise SystemExit(f'Missing painted map: {path}')
        results[f'VELVET-{suffix}']=inspect(path,coverage)
    report={'status':'structural intake passed; creative and composite review still required',
            'coverage_sources':{letter:sha(ROOT/f'art-source/velvet-material-v3/masks/{letter}-fabric.png') for letter in 'ABC'},
            'maps':results}
    rendered=json.dumps(report,indent=2)+'\n'
    if len(sys.argv)==3: Path(sys.argv[2]).write_text(rendered,encoding='utf-8')
    print(rendered)
if __name__=='__main__': main()
