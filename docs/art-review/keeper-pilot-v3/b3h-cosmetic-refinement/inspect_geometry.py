"""Measure existing eye-opening geometry; diagnostics only, never draw facial art."""
from pathlib import Path
import importlib.util,hashlib
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('p',HERE.parent/'b3f-production/build_pack.py');p=importlib.util.module_from_spec(spec);spec.loader.exec_module(p)
np=p.np;Image=p.Image
def read(pth):return p.read(pth)
def largest(mask):
 seen=np.zeros(mask.shape,dtype=bool);best=[]
 for y,x in zip(*np.where(mask)):
  if seen[y,x]:continue
  todo=[(int(y),int(x))];seen[y,x]=True;component=[]
  while todo:
   cy,cx=todo.pop();component.append((cy,cx))
   for dy,dx in [(0,1),(0,-1),(1,0),(-1,0)]:
    ny,nx=cy+dy,cx+dx
    if 0<=ny<mask.shape[0]and 0<=nx<mask.shape[1]and mask[ny,nx]and not seen[ny,nx]:seen[ny,nx]=True;todo.append((ny,nx))
  if len(component)>len(best):best=component
 out=np.zeros(mask.shape,dtype=bool)
 if best:ys,xs=zip(*best);out[ys,xs]=True
 return out
def opening_hull(mask):
 # Pupil/ink pixels are not iris pigment. Fill their notches before measuring
 # the outer opening; otherwise a naive top-pixel trace follows the pupil.
 from PIL import ImageDraw
 points=sorted({(int(x),int(y))for y,x in zip(*np.where(mask))})
 def cross(o,a,b):return(a[0]-o[0])*(b[1]-o[1])-(a[1]-o[1])*(b[0]-o[0])
 lower=[];upper=[]
 for pt in points:
  while len(lower)>=2 and cross(lower[-2],lower[-1],pt)<=0:lower.pop()
  lower.append(pt)
 for pt in reversed(points):
  while len(upper)>=2 and cross(upper[-2],upper[-1],pt)<=0:upper.pop()
  upper.append(pt)
 im=Image.new('L',(mask.shape[1],mask.shape[0]));ImageDraw.Draw(im).polygon(lower[:-1]+upper[:-1],fill=255)
 return np.asarray(im)>0
def eye_opening(part,side):
 x0,x1=(270,510)if side==0 else(514,754);y0,y1=480,610
 mask=np.zeros((y1-y0,x1-x0),dtype=bool);ink=np.zeros(mask.shape,dtype=bool)
 for l in part['layers']:
  a=np.asarray(Image.open(p.path(l['art'])).convert('RGBA'))[y0:y1,x0:x1];rgb=a[:,:,:3].astype(float)/255;alpha=a[:,:,3]/255
  if l['channel']in ['eye_left','eye_right']:
   if l['channel']==['eye_left','eye_right'][side]:mask|=alpha>.30
  elif l['channel']=='':
   # Sclera/catchlights only: exclude dark anatomical ink and warm lid paint.
   white=(rgb.min(axis=2)>.60)&((rgb.max(axis=2)-rgb.min(axis=2))<.22)
   mask|=white&(alpha>.35)
   ink|=(rgb.mean(axis=2)<.48)&(alpha>.40)
 # Connect tiny per-pixel breaks at pigment/white borders, not distant lashes.
 closed=Image.fromarray(mask.astype('uint8')*255).filter(p.ImageFilter.MaxFilter(3)).filter(p.ImageFilter.MinFilter(3))
 mask=opening_hull(largest(np.asarray(closed)>0))
 ys,xs=np.where(mask)
 if len(xs)<100:raise ValueError('Insufficient measured eye opening '+part['id'])
 lo,hi=int(xs.min()),int(xs.max());xx=np.arange(lo,hi+1);top=[];bottom=[]
 for x in xx:
  yy=np.where(mask[:,x])[0]
  top.append(float(yy.min())if len(yy)else np.nan);bottom.append(float(yy.max())if len(yy)else np.nan)
 def smooth(values):
  v=np.array(values);valid=np.isfinite(v);v=np.interp(xx,xx[valid],v[valid]);v=np.convolve(np.pad(v,2,mode='edge'),[.1,.2,.4,.2,.1],mode='valid');return v+y0
 opening=smooth(top);contact=[]
 for x,y in zip(xx,opening):
  a=max(0,int(y-y0-25));b=min(ink.shape[0],int(y-y0))
  yy=np.where(ink[a:b,x])[0];contact.append(float(a+yy[-1]+y0)if len(yy)else float(y-2))
 # Follow the painted liner's inner edge, not pupil notches or individual
 # outward lash tips. Median cleanup + a low-order fit keeps the smooth lid.
 measured=np.array(contact);median=np.array([np.median(measured[max(0,i-3):min(len(measured),i+4)])for i in range(len(measured))]);u=np.linspace(-1,1,len(xx));fit=np.polyval(np.polyfit(u,median,4),u)
 return {'x':(xx+x0).tolist(),'upper':fit.tolist(),'opening_upper':opening.tolist(),'lower':smooth(bottom).tolist(),'source':'source sclera/iris envelope then painted ink contact edge; no eye pixel modification','thresholds':{'sclera_min_rgb':.60,'sclera_chroma_max':.22,'sclera_alpha':.35,'iris_alpha':.30,'ink_luminance':.48,'ink_alpha':.40,'ink_search_above':25}},mask,(x0,y0)
def main():
 from PIL import ImageDraw,ImageFont
 c=read(HERE.parent/'b3g-facial-options/catalog.json');eyes=[x for x in c['parts']if x['slot']=='eyes'];curves={}
 canvas=Image.new('RGB',(1024,len(eyes)*210+64),'#211a29');d=ImageDraw.Draw(canvas);font=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',18)
 d.text((16,10),'Existing eye paintings + measured opening contact (cyan upper / gold lower)',font=font,fill='white')
 for row,part in enumerate(eyes):
  art=Image.new('RGBA',p.SIZE)
  for l in part['layers']:
   if l['channel']!='skin':art.alpha_composite(Image.open(p.path(l['art'])).convert('RGBA'))
  cut=art.crop((270,475,754,610));cut=cut.resize((968,270),Image.Resampling.LANCZOS)
  # Lower diagnostic cell clips only blank padding, never used as production.
  y=64+row*210;canvas.paste(cut,(28,y),cut);d.text((30,y+170),part['id'],font=font,fill='white');curves[part['id']]=[]
  for side in [0,1]:
   curve,mask,origin=eye_opening(part,side);curves[part['id']].append(curve)
   for field,color in [('upper','#68eee3'),('lower','#f2c47f')]:
    points=[(28+(x-270)*2,y+(v-475)*2)for x,v in zip(curve['x'],curve[field])];d.line(points,fill=color,width=2)
 p.dump(HERE/'eye_geometry.json',{'frame':[1024,1280],'eyes':curves,'method':'source-derived per-column opening; nonlinear contact map, not global position/scale'})
 canvas.save(HERE/'geometry-diagnostics.png');print('Measured',len(eyes),'existing paired eye geometries')
if __name__=='__main__':main()
