"""Large-target placeholder constellation; single reusable star sprites."""
from pathlib import Path
import hashlib,json,math,sys
ROOT=Path(__file__).resolve().parents[2];sys.path.insert(0,str(ROOT/'.tools/button-python'))
from PIL import Image,ImageDraw,ImageFilter
import numpy as np
OUT=ROOT/'docs/art-review/nyx-presentation-study'
BG=ROOT/'.tools/central-art-repository/approved/nyx/NYX-02_v1.png'
NODES=[(400,230),(760,205),(1110,240),(1000,555),(480,545)]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def save(im,name):
 p=OUT/name;p.parent.mkdir(parents=True,exist_ok=True);im.save(p);return {'path':name,'size':list(im.size),'sha256':sha(p)}
def star(lit):
 # Total sprite widths at 640 are 12.9 and 20.2 px. Full alpha pixels at
 # the edges are avoided so the small star sits in a soft local air halo.
 side=32 if not lit else 50;c=side//2
 glow=Image.new('L',(side,side));d=ImageDraw.Draw(glow)
 radius=8 if not lit else 13
 d.ellipse((c-radius,c-radius,c+radius,c+radius),fill=105 if not lit else 185)
 glow=glow.filter(ImageFilter.GaussianBlur(4 if not lit else 6))
 im=Image.new('RGBA',(side,side),(218,195,157,0));im.putalpha(glow)
 core=Image.new('RGBA',(side,side));d=ImageDraw.Draw(core)
 if lit:
  d.ellipse((c-5,c-5,c+5,c+5),fill=(255,231,183,235))
  d.line((c-10,c,c+10,c),fill=(246,224,179,140),width=2)
  d.line((c,c-10,c,c+10),fill=(246,224,179,140),width=2)
 else:d.ellipse((c-3,c-3,c+3,c+3),fill=(223,209,185,165))
 return Image.alpha_composite(im,core)
def line_layer():
 im=Image.new('RGBA',(1586,992));d=ImageDraw.Draw(im)
 for a,b in zip(NODES,NODES[1:]+NODES[:1]):
  ax,ay=a;bx,by=b;dx,dy=bx-ax,by-ay;length=math.hypot(dx,dy)
  points=[]
  for j in range(51):
   t=(12+j*(length-24)/50)/length
   wiggle=2.2*math.sin(t*math.pi)+.9*math.sin(t*18)
   points.append((round(ax+dx*t-dy/length*wiggle),round(ay+dy*t+dx/length*wiggle)))
  d.line(points,fill=(220,194,149,110),width=8,joint='curve')
 return im
def place(base,sprite,points):
 im=base.copy();c=sprite.width//2
 for x,y in points:im.alpha_composite(sprite,(x-c,y-c))
 return im
def main():
 base=Image.open(BG).convert('RGBA');assert base.size==(1586,992)
 unlit=star(False);lit=star(True);line=line_layer()
 layers={}
 for key,im in [('star-unlit',unlit),('star-lit',lit)]:
  rec=save(im,key+'.png');rec.update({'anchor':[im.width//2,im.height//2],'alpha':'straight','pixel_width_at_640':round(im.width*640/1586,2)})
  layers[key]=rec
 box=line.getbbox();rec=save(line.crop(box),'line-preview.png');rec.update({'at':list(box[:2]),'alpha':'straight','width_canvas_px':8,'width_at_640':round(8*640/1586,2),'runtime_piece':False});layers['line-preview']=rec
 modes={'stars-only':place(base,unlit,NODES),'connected':place(Image.alpha_composite(base,line),lit,NODES),'waking-3-of-5':place(place(base,unlit,NODES),lit,NODES[:3])}
 proofs=[]
 for name,im in modes.items():
  proofs.append(save(im,name+'-native.png'))
  proofs.append(save(im.resize((640,400),Image.Resampling.LANCZOS),name+'-640.png'))
 distances=[math.hypot(a[0]-b[0],a[1]-b[1])*640/1586 for i,a in enumerate(NODES) for b in NODES[i+1:]]
 assert min(distances)>110
 (OUT/'manifest.json').write_text(json.dumps({'status':'exploratory placeholder, no creative approval','background':{'path':str(BG.relative_to(ROOT)),'sha256':sha(BG),'size':[1586,992]},'canvas':[1586,992],'points':NODES,'min_pair_distance_at_640':min(distances),'layers':layers,'proofs':proofs,'draw_order':['approved NYX-02','engine-drawn line if selected','individual dim or lit star sprites centred at points'],'runtime_allowlist':[]},indent=2)+'\n',encoding='utf-8')
if __name__=='__main__':main()
