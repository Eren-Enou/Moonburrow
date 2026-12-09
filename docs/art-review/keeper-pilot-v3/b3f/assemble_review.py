"""Layout only: never repaint, beautify, omit a draw, or substitute concepts.

Pillow/numpy are read from the ignored art dependency directory by build_pilot.
All image content comes from source paintings or recorded Godot compositions.
"""
from pathlib import Path
import hashlib,importlib.util,json

HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('builder',HERE/'build_pilot.py')
b=importlib.util.module_from_spec(spec);spec.loader.exec_module(b)
from PIL import ImageDraw,ImageFont
I=b.Image;O=b.ImageOps;BG='#1c1724';FG='#e9d9c8';MUTED='#baa6bf'
def font(size):return ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',size)
def text(im,xy,s,size=23,fill=FG):ImageDraw.Draw(im).text(xy,s,font=font(size),fill=fill)
def canvas(w,h,title,subtitle):
 im=I.new('RGB',(w,h),BG);text(im,(24,15),title,34);text(im,(24,62),subtitle,20,MUTED);return im
def fitted(im,box):return O.contain(im.convert('RGBA'),box,I.Resampling.LANCZOS)
def paste(im,p,xy,box):
 q=fitted(I.open(p)if isinstance(p,Path)else p,box)
 im.paste(q,(xy[0]+(box[0]-q.width)//2,xy[1]+(box[1]-q.height)//2),q)
def cell(sheet,index,w,h,columns):
 x=12+(index%columns)*(w+12);y=12+(index//columns)*(h+12)
 return sheet.crop((x,y,x+w,y+h))

def main():
 # All concept levels and personalities are shown, without implying modularity.
 im=canvas(1452,1450,'Moonburrow / historical style exploration','Earlier concept paintings only; feminine-first bases and actual modular results are separate.')
 names=[('b1_elegant','B1 / restrained'),('b2_expressive','B2 / expressive'),('b3_whimsical','B3 / whimsical'),
        ('woodland','Warm woodland'),('carnival','Colorful fantasy'),('androg','Alternative / androgynous')]
 for i,(id,label)in enumerate(names):
  x=24+(i%3)*476;y=110+(i//3)*665
  paste(im,HERE.parent/'b3/concepts'/(id+'.png'),(x,y),(452,565));text(im,(x,y+576),label,27)
 im.save(HERE/'style-levels.png')

 # Label every random draw, retaining source order and all unattractive results.
 recipes=json.loads((HERE/'random-recipes.json').read_text())
 sheet=I.open(HERE/'random-final.png')
 im=canvas(1644,1620,'All 24 random combinations / seed 2026120804','No rejected draws, no beauty filtering, no new exclusions. Left-to-right, then top-to-bottom.')
 small=canvas(1480,1110,'The same 24 / small-size stress test','Each pair: 128x160 and a whole-frame fit inside84x106. Desktop review only.')
 logical=I.open(HERE/'random-logical.png')
 for i,draw in enumerate(recipes['draws']):
  x=24+(i%6)*270;y=112+(i//6)*374
  im.paste(cell(sheet,i,256,320,6),(x,y));text(im,(x,y+324),f'{i+1:02d} / '+draw['appearance']['hair_pattern'],21)
  x=24+(i%6)*240;y=110+(i//6)*242
  portrait=cell(logical,i,512,640,6)
  paste(small,portrait,(x,y),(128,160));paste(small,portrait,(x+136,y+54),(84,106))
  text(small,(x,y+169),f'{i+1:02d}',22)
 im.save(HERE/'random-review.png');small.save(HERE/'random-small.png')

 # Explicitly paired controls. The exact catalog recipes remain inspectable.
 source=I.open(HERE/'controlled.png')
 im=canvas(1644,2010,'Controlled interchangeability tests','01-12: each hair on4 bases.13-24: each outfit on4 bases.25-28: only face features change.')
 c=json.loads((HERE/'catalog.json').read_text())
 for i,look in enumerate(c['controlled_looks']):
  x=24+(i%6)*270;y=112+(i//6)*374
  im.paste(cell(source,i,256,320,6),(x,y));text(im,(x,y+324),f'{i+1:02d} / '+(look['appearance']['base'].split('_')[-1]),20)
 im.save(HERE/'controlled-review.png')

 # Actual modular samples first, then transparent comparison to concept/room.
 im=canvas(1632,1450,'Moonburrow / feminine-first modular pilot','Actual shared components on softer adult bases. Candidate only; no gender locks or live switch.')
 for col,(id,label)in enumerate([(1,'Oval / gothic'),(5,'Rounded / woodland'),(6,'Tapered / reserved'),(7,'Heart / mischievous')]):
  x=24+col*402
  paste(im,HERE/'portraits'/f'keeper-{id:02d}.png',(x,115),(378,473));text(im,(x,598),label,23)
  for j,(w,h)in enumerate([(128,160),(84,106)]):paste(im,HERE/'portraits'/f'keeper-{id:02d}.png',(x+j*145,640),(w,h))
 text(im,(24,818),'Painted quality bar and context / compare the gap honestly',27)
 paste(im,HERE.parent/'b3/concepts/b2_expressive.png',(24,870),(290,362));text(im,(24,1240),'Earlier expressive concept',22)
 paste(im,HERE/'portraits/keeper-01.png',(350,870),(290,362));text(im,(350,1240),'Shared-parts result',22)
 paste(im,b.ROOT/'assets/familiars/button-painted-v1.png',(678,925),(260,260));text(im,(678,1240),'Existing Button painting',22)
 room=I.open(HERE/'room.png').crop((12,12,552,612))
 paste(im,room,(990,870),(600,400));text(im,(990,1280),'Existing sanctuary / real frame layout',22)
 text(im,(24,1370),'Independent parts, exact recipes and all24 draws included. No runtime, save or device changes.',22,MUTED)
 im.save(HERE/'review-overview.png')

 anatomy=I.open(HERE/'anatomy.png')
 im=canvas(1500,1130,'Softer adult facial family / actual shared-piece test','Top: independently painted blank masters. Bottom: identical hair, eyes, clothes, colors and expression.')
 for i,name in enumerate(['oval','round','heart','tapered']):
  x=24+i*370
  paste(im,b.T/('template_'+name+'_source.png'),(x,115),(345,431))
  text(im,(x,553),name.title(),25)
  paste(im,cell(anatomy,i,512,640,4),(x,607),(345,431))
 text(im,(24,1070),'No anatomy-driven exclusions. Differences remain deliberately within one compatible adult family.',22,MUTED)
 im.save(HERE/'anatomy-review.png')

 files=['review-overview.png','anatomy-review.png','controlled-review.png','makeup.png','random-review.png','random-small.png','style-levels.png']
 b.dump(HERE/'layout-evidence.json',{'method':'unaltered Godot portraits/source paintings, fit-only thumbnails and labeled layout',
  'random_order':'all24 exactly as drawn, no exclusions','sha256':{n:hashlib.sha256((HERE/n).read_bytes()).hexdigest()for n in files}})
 links=''.join(f'<p><a href="{n}">{n}</a><br><img src="{n}"></p>'for n in files)
 portraits=''.join(f'<a href="portraits/keeper-{i:02d}.png">Keeper{i:02d},1024x1280</a> &middot; 'for i in range(1,9))
 (HERE/'index.html').write_text('<!doctype html><html lang="en"><meta charset="utf-8"><title>Moonburrow B3 review</title><style>body{background:#1c1724;color:#e9d9c8;font:18px system-ui;max-width:1600px;margin:32px auto;padding:20px}a{color:#d6b2e1}img{max-width:100%;height:auto}p{margin-bottom:50px}</style><h1>Moonburrow / customization-first painterly pilot</h1><p>Experimental, pending artistic review. Concept paintings are labeled separately. No catalogue expansion or live switch.</p><p><a href="REPORT.md">Report</a> / <a href="TEMPLATE.md">Template and reproduction</a> / <a href="random-recipes.json">All24 exact recipes</a></p><p>'+portraits+'</p>'+links+'</html>',encoding='utf-8')
 print('B3f review layouts:7 images and offline index; all24 included')

if __name__=='__main__':main()
