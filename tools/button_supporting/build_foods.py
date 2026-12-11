"""Uniformly register genuinely repainted sources; never fake perspective."""
from inspect_brief import *
import numpy as np,cv2
from PIL import ImageOps,ImageFilter
OUT=ROOT/'assets/tales/button_table_supporting';EDIT=SRC/'derived';SIZE=(1280,800)
PROFILE=Image.open(ROOT/'assets/tales/button_table/table_base.png').info['icc_profile']
def save(path,im):
 path.parent.mkdir(parents=True,exist_ok=True);im.save(path,optimize=True,icc_profile=PROFILE)
def protected():
 d=json.loads((REVIEW/'protected-phase-i.json').read_text())
 assert all(sha(ROOT/p)==v for p,v in d['sha256'].items()),'Phase I changed'
def register(source):
 im=Image.open(source).convert('RGBA');a=np.array(im);core=(a[:,:,3]>=16).astype('uint8')
 n,labels,stats,_=cv2.connectedComponentsWithStats(core);areas=stats[:,cv2.CC_STAT_AREA];areas[0]=0;main=(labels==int(np.argmax(areas))).astype('uint8')
 support=cv2.dilate(main,np.ones((7,7),np.uint8));a[support==0]=0
 im=Image.fromarray(a);box=Image.fromarray(main*255).getbbox();box=(max(0,box[0]-3),max(0,box[1]-3),min(im.width,box[2]+3),min(im.height,box[3]+3))
 crop=im.crop(box);width=112;height=round(width*crop.height/crop.width)
 crop=crop.resize((width,height),Image.Resampling.LANCZOS);canvas=Image.new('RGBA',SIZE);at=(670-width//2,480-height//2);canvas.alpha_composite(crop,at)
 a=np.array(canvas);a[a[:,:,3]==0,:3]=0;return Image.fromarray(a),{'source_crop':box,'uniform_target_size':[width,height],'position':at,'method':'native alpha; detached fragment cleanup; crop and uniform scale only, no perspective warp'}
def shadow(pigment):
 a=np.array(pigment)[:,:,3];foot=Image.fromarray(a).filter(ImageFilter.MaxFilter(7)).filter(ImageFilter.GaussianBlur(1.))
 yy,xx=np.indices((800,1280));coverage=np.exp(-.5*(((xx-670)/40)**2+((yy-503)/4.5)**2))*.22*(np.asarray(foot)/255)
 # Invariant physical keepout across all existing options, never per-choice art.
 for name in ['tea_wildflower','tea_mismatched','tea_celestial','centre_lantern','centre_flowers','centre_fallen_star']:
  p=np.array(Image.open(ROOT/'art-source/button_table/derived'/name/'pigment.png'))[:,:,3]>0;coverage[p]=0
 out=np.zeros((800,1280,4),np.uint8);out[:,:,:3]=[24,22,29];out[:,:,3]=np.clip(coverage*255,0,255).astype('uint8');out[out[:,:,3]==0,:3]=0
 return Image.fromarray(out)
def main():
 protected();records=[]
 for recipe,source in [('clover_biscuit','biscuit-v2'),('ember_truffle','truffle-v1'),('midnight_macaron','macaron-v1')]:
  path=SRC/'generated'/(source+'.png')
  if not path.exists():continue
  pigment,detail=register(path);contact=shadow(pigment);final=Image.alpha_composite(contact,pigment)
  folder=EDIT/recipe;save(folder/'pigment.png',pigment);save(folder/'contact-shadow.png',contact);save(OUT/('treat_'+recipe+'.png'),final)
  records.append({'recipe':recipe,'source':path.relative_to(ROOT).as_posix(),'source_sha256':sha(path),'output':(OUT/('treat_'+recipe+'.png')).relative_to(ROOT).as_posix(),'order':25,**detail})
 dump(EDIT/'food-recipes.json',{'frame':SIZE,'origin':[0,0],'records':records,'dish':'one shared plain-dish design, each plated source edited from dish-v2; exact painted pixels may differ, not advertised as detachable foods','effects':'painted internal food/dish contact retained; independently reconstructed neutral table contact shadow'})
 protected();print('Prepared',len(records),'food candidates; original table unchanged')
if __name__=='__main__':main()
