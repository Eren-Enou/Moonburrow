"""Shadow-only fold contrast study inside existing traced Velvet fabric masks."""
from pathlib import Path
import hashlib,json,sys
ROOT=Path(__file__).resolve().parents[2];sys.path.insert(0,str(ROOT/'.tools/button-python'))
from PIL import Image,ImageOps
import numpy as np,cv2
OUT=ROOT/'docs/art-review/velvet-fold-study';SRC=ROOT/'art-source/velvet-material-v3';PREP=ROOT/'assets/art-prepared/hex-velvet-v1'
H=cv2.getPerspectiveTransform(np.float32([[0,0],[640,0],[640,320],[0,320]]),np.float32([[28,25],[612,25],[640,280],[0,280]]))
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def save(im,name):
 p=OUT/name;p.parent.mkdir(parents=True,exist_ok=True);im.save(p);return {'path':name,'size':list(im.size),'sha256':sha(p)}
def main():
 OUT.mkdir(parents=True,exist_ok=True);records=[]
 for k,name in zip('ABC',['moth','rose','crescent']):
  raw=np.asarray(Image.open(PREP/f'VELVET-06{k}.png').convert('RGBA'))
  old=np.asarray(Image.open(SRC/f'native/{k}-ivory.png').convert('RGBA'))
  fabric=np.asarray(Image.open(SRC/f'masks/{k}-fabric.png').convert('L')).astype(np.float32)/255
  assert raw.shape==old.shape==(320,640,4)
  lum=(raw[:,:,:3].astype(np.float32)/255)@np.array([.2126,.7152,.0722])
  def weighted(sigma):
   num=cv2.GaussianBlur(lum*fabric,(0,0),sigma);den=cv2.GaussianBlur(fabric,(0,0),sigma)
   return num/np.maximum(den,.03)
  folds=np.clip(weighted(18)-weighted(5),0,.16)
  # Only deepen existing darker source folds. Preserve all highlights and
  # preserve material boundaries with the previously traced fabric alpha.
  factor=1-3.0*folds*fabric
  changed=old.copy();changed[:,:,:3]=np.rint(np.clip(old[:,:,:3].astype(np.float32)*factor[:,:,None],0,255)).astype('uint8')
  assert np.array_equal(changed[:,:,3],old[:,:,3])
  assert np.array_equal(changed[fabric==0],old[fabric==0])
  native=save(Image.fromarray(changed),f'{name}-folds-native.png')
  projected=cv2.warpPerspective(changed,H,(640,320),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_CONSTANT)
  previous=np.asarray(Image.open(SRC/f'candidates/VELVET-06{k}-ivory-v3.png').convert('RGBA'))
  repro=cv2.warpPerspective(old,H,(640,320),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_CONSTANT)
  # Preserve the exact earlier candidate outside newly darkened source pixels.
  projmask=cv2.warpPerspective(((np.any(old!=changed,axis=2)).astype('uint8')*255),H,(640,320),flags=cv2.INTER_NEAREST)>0
  projected[~projmask]=previous[~projmask]
  projected[:,:,3]=previous[:,:,3];projected[projected[:,:,3]==0,:3]=0
  candidate=save(Image.fromarray(projected),f'{name}-folds-projected.png')
  for dye in ['sage','dusty_rose']:
   p=PREP/f'velvet-colors/VELVET-06{k}-{dye}.png';assert p.exists()
  # Left/current versus fold candidate, plus two exact unchanged dyes.
  strip=Image.new('RGBA',(640*4,320));ims=[previous,projected,np.asarray(Image.open(PREP/f'velvet-colors/VELVET-06{k}-sage.png').convert('RGBA')),np.asarray(Image.open(PREP/f'velvet-colors/VELVET-06{k}-dusty_rose.png').convert('RGBA'))]
  for i,arr in enumerate(ims):strip.alpha_composite(Image.fromarray(arr),(i*640,0))
  proof=save(strip,f'{name}-ivory-before-after-sage-rose.png')
  phone=save(strip.resize((1280,160),Image.Resampling.LANCZOS),f'{name}-display-320-each.png')
  box=(280,110,360,225) if k!='C'else(280,115,360,235)
  detail=Image.new('RGBA',(160,box[3]-box[1]));detail.alpha_composite(Image.fromarray(previous).crop(box));detail.alpha_composite(Image.fromarray(projected).crop(box),(80,0))
  detailrec=save(detail.resize((640,(box[3]-box[1])*4),Image.Resampling.NEAREST),f'{name}-bridge-4x.png')
  records.append({'mask':name,'original_source_sha256':sha(PREP/f'VELVET-06{k}.png'),'prior_candidate_sha256':sha(SRC/f'candidates/VELVET-06{k}-ivory-v3.png'),'fabric_mask_sha256':sha(SRC/f'masks/{k}-fabric.png'),'native':native,'projected':candidate,'proofs':[proof,phone,detailrec],'alpha_exact':bool(np.array_equal(projected[:,:,3],previous[:,:,3])),'unchanged_outside_projected_study_region':bool(np.array_equal(projected[~projmask],previous[~projmask])),'other_dyes':{dye:sha(PREP/f'velvet-colors/VELVET-06{k}-{dye}.png') for dye in ['sage','dusty_rose']}})
 (OUT/'manifest.json').write_text(json.dumps({'status':'exploratory shadow-only fabric study, Eren approval pending','method':'existing spatial fabric mask; low-frequency source-luminance fold difference; shadow-only factor 1-3.0*clip(blur18-blur5,0,.16)*fabric; no broad hue selection','canvas':[640,320],'runtime_allowlist':[],'records':records},indent=2)+'\n',encoding='utf-8')
if __name__=='__main__':main()
