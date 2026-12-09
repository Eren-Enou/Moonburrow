"""Large, labeled eye-region review from actual composites, no portrait redraws."""
from pathlib import Path
import importlib.util
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('p',HERE/'build_fit.py');b=importlib.util.module_from_spec(spec);spec.loader.exec_module(b)
p=b.p;Image=p.Image
from PIL import ImageDraw,ImageFont
FONT='C:/Windows/Fonts/segoeui.ttf'
def font(n):return ImageFont.truetype(FONT,n)
def cells(file,cols,w,h,n):
 im=Image.open(file).convert('RGB');return[im.crop((12+i%cols*(w+12),12+i//cols*(h+12),12+i%cols*(w+12)+w,12+i//cols*(h+12)+h))for i in range(n)]
def main():
 c=p.read(HERE/'catalog.json');eyes=list(p.read(HERE/'eye_geometry.json')['eyes']);names=['Almond','Round','Relaxed','Soft gaze','Baked wing eye','Almond taller','Round taller','Relaxed taller','Almond Larger']
 for base in p.BASES:
  tiles=cells(HERE/('alignment-'+base+'.png'),4,484,165,36)
  out=Image.new('RGB',(220+4*500,120+9*190),'#211a29');d=ImageDraw.Draw(out)
  d.text((20,14),'B3h — eye-specific cosmetic contact / '+base,font=font(25),fill='#efe2ed')
  d.text((20,53),'Same styles and colors; source-derived nonlinear lid fit. Existing eye paintings unchanged.',font=font(18),fill='#cbbbce')
  for col,name in enumerate(['No added cosmetics','Low 25%','Medium 55%','High 100%']):d.text((220+col*500,86),name,font=font(18),fill='#efe2ed')
  for row,name in enumerate(names):
   y=120+row*190;d.text((20,y+65),name,font=font(20),fill='#e1c8e4')
   for col in range(4):out.paste(tiles[row*4+col],(220+col*500,y))
  out.save(HERE/('large-eyes-'+base+'.png'))
 print('Labeled four complete 9-eye / 4-intensity decks at source-pixel facial scale')
if __name__=='__main__':main()
