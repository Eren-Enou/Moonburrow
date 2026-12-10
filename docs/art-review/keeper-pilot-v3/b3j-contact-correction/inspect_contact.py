"""Diagnostic crops of unmodified paints/masks, not new illustration."""
from pathlib import Path
import importlib.util
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('b',HERE.parent/'b3i-expressive-makeup/build_pass.py');b=importlib.util.module_from_spec(spec);spec.loader.exec_module(b)
p=b.p;np=p.np;Image=p.Image
from PIL import ImageDraw,ImageFont
c=p.read(HERE.parent/'b3i-expressive-makeup/catalog.json');part=next(x for x in c['parts']if x['id']=='eyes_almond_larger_exp')
box=(330,475,495,580);cards=[]
for label,path in [('Fixed eye70',part['layers'][1]['art']),('Iris71',part['layers'][2]['art']),('B3i fan',next(x for x in c['cosmetics']['lashes']['styles']if x['id']=='lashes_dramatic_b3h')['art_by_eyes'][part['id']])]:
 im=Image.open(p.path(path)).convert('RGBA');crop=im.crop(box).resize((990,630),Image.Resampling.NEAREST);bg=Image.new('RGBA',crop.size,'#bd947d');bg.alpha_composite(crop);cards.append((label,bg))
out=Image.new('RGB',(1000,3*680),'#211a29');d=ImageDraw.Draw(out);font=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',24)
for i,(label,im)in enumerate(cards):d.text((10,i*680+8),label,fill='white',font=font);out.paste(im,(5,i*680+45))
out.save(HERE/'paint-components.png')
for y in range(505,546,5):
 print('y',y,'fixed400',np.asarray(Image.open(p.path(part['layers'][1]['art'])))[y,400].tolist(),'iris400',np.asarray(Image.open(p.path(part['layers'][2]['art'])))[y,400].tolist())
