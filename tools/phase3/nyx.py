"""Single reversible Cup study. No reference/diagnostic texture enters runtime."""
from common import *
import math

def main():
 path=CENTRAL/'approved/nyx/NYX-02_v1.png';base=Image.open(path).convert('RGBA');assert base.size==(1586,992)
 target=ROOT/'art-source/nyx-cup-study-v1';target.mkdir(parents=True,exist_ok=True);(target/'.gdignore').touch()
 # A quiet bowl and handle, not a perfect polygon: authoring positions only.
 nodes=[(570,265),(650,280),(755,260),(740,355),(670,390),(600,355),(813,282),(818,325),(775,351)]
 paths=[[0,1,2],[2,3,4,5,0],[2,6,7,8,3]]
 w,h=base.size;scale=4
 ink=Image.new('L',(w*scale,h*scale));d=ImageDraw.Draw(ink)
 for branch in paths:
  for n,(a,b) in enumerate(zip(branch,branch[1:])):
   p=np.array(nodes[a],float);q=np.array(nodes[b],float);length=float(np.linalg.norm(q-p));normal=np.array([-(q-p)[1],(q-p)[0]])/length
   for j in range(3,int(length)-3):
    t=j/length;at=p*(1-t)+q*t+normal*((8 if n%2 else -6)*math.sin(t*math.pi)+.65*math.sin(j*.43))
    opacity=round(58*(.72+.28*math.sin(j*.71)**2));x,y=at*scale;r=1.12*scale
    d.ellipse((round(x-r),round(y-r),round(x+r),round(y+r)),fill=opacity)
 alpha=ink.resize((w,h),Image.Resampling.LANCZOS);lines=Image.new('RGBA',(w,h),(211,201,170,0));lines.putalpha(alpha)
 star=Image.new('RGBA',(w*scale,h*scale));d=ImageDraw.Draw(star)
 for i,(x,y)in enumerate(nodes):
  x*=scale;y*=scale;r=(2.7+.6*(i%3))*scale;bright=180+(i*13)%65
  d.ellipse((x-r*.55,y-r*.55,x+r*.55,y+r*.55),fill=(246,229,190,bright))
  d.polygon([(x,y-r*1.65),(x+r*.22,y-r*.2),(x+r*1.2,y),(x+r*.2,y+r*.2),(x,y+r*1.4),(x-r*.22,y+r*.2),(x-r*1.1,y),(x-r*.2,y-r*.2)],fill=(245,224,177,round(bright*.65)))
 stars=star.resize((w,h),Image.Resampling.LANCZOS)
 glow=Image.new('RGBA',(w,h),(230,208,166,0));glow.putalpha(stars.getchannel('A').filter(ImageFilter.GaussianBlur(3.2)).point(lambda x:round(x*.32)))
 layer_records=[]
 for name,image in [('paths',lines),('stars',stars),('local-glow',glow)]:
  a=np.array(image);a[a[:,:,3]==0,:3]=0;clean=Image.fromarray(a);box=clean.getbbox();cropped=clean.crop(box);file=target/(name+'.png');save(file,cropped)
  layer_records.append({'path':file.relative_to(ROOT).as_posix(),'sha256':sha(file),'at':list(box[:2]),'frame':list(cropped.size),'base_RGBA_MiB':cropped.width*cropped.height*4/1048576})
 records=[]
 for name,lum in [('quiet',.75),('default',1.0),('accessible',1.55)]:
  im=base.copy();support=np.zeros((h,w),bool)
  for layer in [glow,lines,stars]:
   layer=layer.copy();layer.putalpha(layer.getchannel('A').point(lambda a:round(min(255,a*lum))));im.alpha_composite(layer);support|=np.array(layer)[:,:,3]>0
  assert np.array_equal(np.array(im)[~support],np.array(base)[~support])
  file=OUT/'nyx'/f'cup-{name}.png';save(file,im)
  for width in [363,533]:save(OUT/'nyx'/f'cup-{name}-{width}.png',im.resize((width,round(h*width/w)),Image.Resampling.LANCZOS))
  records.append({'name':name,'luminosity':lum,'file':file.relative_to(OUT).as_posix(),'sha256':sha(file),'outside_layers_exact':True})
 reference=OUT/'nyx/background-reference.png';reference.write_bytes(path.read_bytes())
 dump(OUT/'nyx-cup.json',{'status':'exploratory technical composition, Eren approval pending','runtime_allowlist':[],'background':{'path':str(path.relative_to(ROOT)),'sha256':sha(path),'frame':[w,h],'source':'approved NYX-02 v1; distinct from the current exploration Starfall'},'nodes':nodes,'paths':paths,'origin':'top-left source pixels; cropped technical layers retain explicit at offsets','layers':layer_records,'composites':records,'accessibility':'Large labelled choice of outcome; no star-sized touch requirement. Sequential tap alternative if tracing is retained. Static stills under reduced motion. Accessible luminosity is a separate review setting, not a sound-only cue.','next':'Review Cup shape, quiet luminosity and mobile legibility before producing Ears or Lamp. NYX-03 remains material reference; no pixels from reference/earlier diagnostics used.'})
 print('One Cup study, three luminosities, separate paths/stars/local glow; original NYX-02 exact outside overlays.')

if __name__=='__main__':main()
