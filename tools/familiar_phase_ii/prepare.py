"""Reuse proven cleanup/fitting; produce source-pinned Phase II derivatives."""
from common import *
# The prior functions are pure pixel operations. They write nothing to their
# historical directories; main() in that module is never invoked here.
sys.path.insert(0,str(ROOT/'tools/art_cohesion'))
from tools.art_cohesion.prepare import clean,fitted

def emit(records,id,path,im,registration,role='prepared-review-candidate',notes=None):
 p=OUT/(id+'.png');save(p,im)
 records.append({'asset_id':id,'source_repository':'https://github.com/Eren-Enou/moonburrow-art','source_revision':json.loads((REVIEW/'snapshots.json').read_text(encoding='utf-8'))['source_revision'],'source_path':path,'source_sha256':sha(source(path)),'source_approval':'approved-source','technical_status':role,'output':p.relative_to(ROOT).as_posix(),'sha256':sha(p),'frame':list(im.size),'registration':registration,'limitations':notes or[],'application_integration':'not integrated','application_destination':'proposed res://'+p.relative_to(ROOT).as_posix()})

def main():
 records=[]
 characters=[('BUTTON-01','approved/Button/BUTTON-01.png',False),('BUTTON-02-V2','approved/Button/BUTTON-02-V2.png',False),('BUTTON-03','approved/Button/BUTTON-03.png',True),('MOREL-01-v1','approved/morel/MOREL-01_v1.png',False),('MOREL-02-v1','approved/morel/MOREL-02_v1.png',False),('WISP-00-H5','approved/masters/WISP-00_h5.png',False),('WISP-01-FP2','approved/wisp/WISP-01_fp2.png',False),('SELENE-00-H4','approved/masters/SELENE-00_h4.png',False),('SELENE-03-FP2','approved/selene/SELENE-03_fp2.png',False),('CINDER-00-H3','approved/masters/CINDER-00_h3.png',False),('CINDER-01-FP1','approved/cinder/CINDER-01_fp1.png',True),('NYX-00-H5','approved/masters/NYX-00_h5.png',False),('NYX-01-FP2','approved/nyx/NYX-01_fp2.png',False)]
 for id,path,seated in characters:
  im,cleanup=clean(Image.open(source(path)));save(SOURCE/'derived'/(id+'-clean-native.png'),im);im,fit=fitted(im,(512,640),(460,440 if seated else 590),610)
  fit['cleanup']=cleanup;notes=['Proposed ground(256,610); current Home centres a118px aspect-fit box, so final app grounding/optical scale must be reviewed.']
  if id in ['WISP-01-FP2','NYX-01-FP2']:notes.append('Approved FP2 story pose remains distinct from newly approved H5 master. Forehead motif consistency is an owner decision; FP3 has not been promoted.')
  emit(records,id,path,im,fit,notes=notes)
 for id,path in [('WISP-02-v1','approved/wisp/WISP-02_v1.png'),('SELENE-04-v1','approved/selene/SELENE-04_v1.png'),('CINDER-02-v1','approved/cinder/CINDER-02_v1.png'),('NYX-02-v1','approved/nyx/NYX-02_v1.png')]:
  raw=Image.open(source(path)).convert('RGBA');height=round(raw.height*1280/raw.width);im=raw.resize((1280,height),Image.Resampling.LANCZOS);emit(records,id,path,im,{'frame':[1280,height],'uniform_scale':1280/raw.width,'canvas_note':'Native aspect retained within integer pixel rounding; do not stretch source to a generic tale frame.'})
 for id,path,frame,target in [('WISP-03-v1','approved/wisp/WISP-03_v1.png',(256,384),(210,340)),('SELENE-05-v2','approved/selene/SELENE-05_v2.png',(320,240),(280,200)),('CINDER-03-v1','approved/cinder/CINDER-03_v1.png',(512,384),(450,320))]:
  im,cleanup=clean(Image.open(source(path)));save(SOURCE/'derived'/(id+'-clean-native.png'),im);im,fit=fitted(im,frame,target);fit['cleanup']=cleanup;emit(records,id,path,im,fit)
 dump(REVIEW/'prepared-assets.json',{'records':records,'source_policy':'Pinned approved sources only. No FP3, garden mature outcomes, archive/reference or previous prepared Hex/Velvet bytes re-exported. Stable supplied version identifiers retained in source_path; filenames are technical destinations, not new saved gameplay IDs.'})
 print('Prepared',len(records),'new approved-source derivatives; no mature garden or FP3 runtime exports')

if __name__=='__main__':main()
