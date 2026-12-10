"""Measure exterior upper-lid ink, never search down into dark pupil detail."""
from pathlib import Path
import copy,importlib.util
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('b',HERE.parent/'b3i-expressive-makeup/build_pass.py');b=importlib.util.module_from_spec(spec);spec.loader.exec_module(b)
p=b.p;np=p.np;Image=p.Image
from PIL import ImageDraw,ImageFont

def quantile_fit(x,y,tau=.82,degree=4):
 u=(x-x.mean())/max(1.,float(np.ptp(x))/2);basis=np.vander(u,degree+1);coef=np.linalg.lstsq(basis,y,rcond=None)[0]
 for _ in range(30):
  residual=y-basis@coef;w=np.where(residual>=0,tau,1-tau)/np.maximum(np.abs(residual),.3)
  coef=np.linalg.lstsq(basis*np.sqrt(w[:,None]),y*np.sqrt(w),rcond=None)[0]
 return basis@coef

def eye_paint(part,side):
 fixed=Image.new('RGBA',(1024,1280));iris=Image.new('RGBA',(1024,1280))
 for l in part['layers']:
  im=Image.open(p.path(l['art'])).convert('RGBA')
  if l['channel']=='':fixed.alpha_composite(im)
  elif l['channel']==['eye_left','eye_right'][side]:iris.alpha_composite(im)
 # Restrict by side; paired fixed layers share the full-frame registration.
 x0,x1=(270,512)if side==0 else(512,754)
 f=np.array(fixed);i=np.array(iris)
 for a in [f,i]:a[:,:x0]=0;a[:,x1:]=0
 return f,i

def main():
 c=p.read(HERE.parent/'b3i-expressive-makeup/catalog.json');old=p.read(HERE.parent/'b3h-cosmetic-refinement/eye_geometry.json')['eyes'];result={};records=[]
 sheet=Image.new('RGB',(1200,9*240+60),'#211a29');draw=ImageDraw.Draw(sheet);font=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',17)
 draw.text((12,10),'Original paint + OLD contact cyan / corrected exterior contact gold',font=font,fill='white')
 for row,part in enumerate(x for x in c['parts']if x['slot']=='eyes'):
  full=Image.new('RGBA',(1024,1280))
  for layer in part['layers']:
   if layer['channel']!='skin':full.alpha_composite(Image.open(p.path(layer['art'])).convert('RGBA'))
  crop=full.crop((270,470,754,610)).resize((968,280),Image.Resampling.NEAREST);bg=Image.new('RGBA',crop.size,'#bd947d');bg.alpha_composite(crop);sheet.paste(bg,(10,60+row*240));draw.text((985,80+row*240),part['id'].replace('eyes_',''),font=font,fill='white')
  curves=[]
  for side,g in enumerate(old[part['id']]):
   f,i=eye_paint(part,side);lum=f[:,:,:3].astype(float).mean(axis=2)/255;ink=(f[:,:,3]>140)&(lum<.50)
   xx=np.array(g['x']);top=[]
   for x in xx:
    yy=np.where(ink[480:610,x])[0];top.append(float(yy[0]+480)if len(yy)else np.nan)
   top=np.array(top);valid=np.isfinite(top);top=np.interp(xx,xx[valid],top[valid])
   # A local lower envelope suppresses narrow upward lash tips, not lid arch.
   local=np.array([np.percentile(top[max(0,j-2):min(len(top),j+3)],80)for j in range(len(top))]);solid=quantile_fit(xx.astype(float),local)
   # Extend roots into the preserved lid's ink instead of stopping above it.
   # The original eye paint renders afterward and supplies final occlusion.
   contact=np.maximum(solid,top)+4.0
   curve=copy.deepcopy(g);curve.update(upper=contact.tolist(),solid_ink_top=solid.tolist(),raw_first_ink=top.tolist(),source='First opaque dark ink from ABOVE the eye; local lash-tip suppression and robust upper-root fit. Root extends4px below the lower of raw/fitted top ink for behind-eye occlusion, never last ink above an incomplete iris/white hull.')
   curves.append(curve)
   for values,color in [(g['upper'],'#5ee9ec'),(contact,'#ffe085')]:draw.line([(10+(x-270)*2,60+row*240+(y-470)*2)for x,y in zip(xx,values)],fill=color,width=2)
   records.append({'eye':part['id'],'side':side,'old_minus_corrected_min_max':[float(np.min(np.array(g['upper'])-contact)),float(np.max(np.array(g['upper'])-contact))],'median_shift_up':float(np.median(np.array(g['upper'])-contact))})
  result[part['id']]=curves
 p.dump(HERE/'contact_geometry.json',{'frame':[1024,1280],'eyes':result,'diagnostics':records,'policy':'Preserved paintings. No convex hull of incomplete iris/sclera used to identify the upper root.'})
 sheet.save(HERE/'contact-diagnostics.png');print('Measured9painted upper lids; old/new contacts recorded')
if __name__=='__main__':main()
