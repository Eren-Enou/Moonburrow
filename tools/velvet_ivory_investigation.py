"""Rejected Velvet material-separation study; never an integration recipe."""
from pathlib import Path
import sys
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'.tools/button-python'))
from PIL import Image,ImageDraw
import numpy as np,cv2
import csv,hashlib,json,subprocess
OUT=ROOT/'art-source/velvet-ivory-investigation/rejected';OUT.mkdir(parents=True,exist_ok=True)
H=cv2.getPerspectiveTransform(np.float32([[0,0],[640,0],[640,320],[0,320]]),np.float32([[28,25],[612,25],[640,280],[0,280]]))
for letter in 'ABC':
 a=np.array(Image.open(ROOT/f'assets/art-prepared/hex-velvet-v1/VELVET-06{letter}.png').convert('RGBA'))
 hsv=cv2.cvtColor(a[:,:,:3],cv2.COLOR_RGB2HSV).astype(float)
 h,s=hsv[:,:,0],hsv[:,:,1]
 m=np.maximum(np.clip((h-166)/6,0,1),np.clip((6-h)/3,0,1))*np.clip((s-40)/30,0,1)*(a[:,:,3]>0)
 protect=Image.new('L',(640,320));d=ImageDraw.Draw(protect)
 if letter=='B':
  for box in [(65,145,154,226),(486,145,575,226),(157,44,199,90),(441,44,483,90),(172,207,208,251),(432,207,468,251)]:d.ellipse(box,fill=255)
 m[np.array(protect)>0]=0
 rgb=a[:,:,:3].astype(float)/255;value=np.dot(rgb,[.2126,.7152,.0722]);median=np.median(value[(m>.99)&(a[:,:,3]>240)])
 shade=np.clip(value/median,0,1/.96)
 target=shade[:,:,None]*np.array([.96,.93,.85]);paint=a.copy();paint[:,:,:3]=np.rint(np.clip(rgb*(1-m[:,:,None])+target*m[:,:,None],0,1)*255).astype('uint8')
 projected=cv2.warpPerspective(paint,H,(640,320),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_CONSTANT)
 projected[:,:,3]=np.array(Image.open(ROOT/f'assets/art-prepared/hex-velvet-v1/velvet-colors/VELVET-06{letter}-ivory.png'))[:,:,3]
 projected[projected[:,:,3]==0,:3]=0
 Image.fromarray(projected).save(OUT/f'{letter}.png')
 Image.fromarray(np.rint(m*255).astype('uint8')).save(OUT/f'{letter}-mask.png')

def sha(data):return hashlib.sha256(data).hexdigest()

preserved=[]
paths=list((ROOT/'assets/art-prepared/hex-velvet-v1/velvet-colors').glob('*.png'))
paths += [ROOT/f'assets/art-prepared/hex-velvet-v1/VELVET-06{k}.png' for k in 'ABC']
paths += [ROOT/f'art-source/cohesion-2026-12-13/derived/VELVET-06{k}-fabric-mask.png' for k in 'ABC']
assert len(paths)==24
for path in paths:
 rel=path.relative_to(ROOT).as_posix();expected=subprocess.check_output(['git','show','fa2ea9d:'+rel],cwd=ROOT)
 assert path.read_bytes()==expected,rel
 preserved.append({'path':rel,'sha256':sha(expected)})
sources=[]
inventory=list(csv.DictReader((ROOT/'.tools/central-art-repository/ART_INVENTORY.csv').open(encoding='utf-8-sig')))
for row in inventory:
 if row['file'].startswith('approved/Velvet/VELVET-06'):
  path=ROOT/'.tools/central-art-repository'/row['file'];assert sha(path.read_bytes())==row['sha256']
  sources.append({'path':row['file'],'sha256':row['sha256']})
assert len(sources)==3
for k in 'ABC':
 result=np.array(Image.open(OUT/f'{k}.png'))
 legacy=np.array(Image.open(ROOT/f'assets/art-prepared/hex-velvet-v1/velvet-colors/VELVET-06{k}-ivory.png'))
 assert result.shape==(320,640,4) and np.array_equal(result[:,:,3],legacy[:,:,3])
images={p.name:sha(p.read_bytes()) for p in sorted(OUT.glob('*.png'))}
assert len(images)==6
record={'status':'rejected; creative/source input required','runtime_allowlist':[],
 'checks_passed':{'historical_inputs_byte_exact':len(preserved),'approved_sources_hash_exact':len(sources),'prototype_frames_and_alpha_exact':3},
 'preserved_inputs':preserved,'approved_sources':sources,'rejected_images':images,
 'visual_failures':['Moth: the wider cloth hue selection whitens parts of approved pink leaf/petal infills.','Rose: coarse protection of pink flowers/buds preserves unwanted mulberry fabric halos.','Crescent: improved ivory appearance alone does not prove exact painted-trim preservation across the full set.'],
 'scope':'Rejected CPU material-separation diagnostic; not corrected runtime textures, import/GPU/Android validation or creative approval.'}
target=ROOT/'docs/art-review/velvet-ivory-correction';target.mkdir(parents=True,exist_ok=True)
(target/'investigation.json').write_text(json.dumps(record,indent=2)+'\n',encoding='utf-8')
if '--repeat' in sys.argv:
 subprocess.run([sys.executable,str(Path(__file__).resolve())],cwd=ROOT,check=True)
 repeated=json.loads((target/'investigation.json').read_text(encoding='utf-8'))
 assert record==repeated,'Non-deterministic rejected-study reproduction'
 (target/'reproducibility.json').write_text(json.dumps({'passed':True,'byte_identical_rejected_images':6,'investigation_metadata_exact':True,'images':images,'scope':'Reproducible rejected tests; not acceptance of corrected artwork.'},indent=2)+'\n',encoding='utf-8')
print('Rejected study retained: 24 historical inputs and 3 approved sources exact; all 3 prototype frames/alpha exact. No runtime allowlist.')
