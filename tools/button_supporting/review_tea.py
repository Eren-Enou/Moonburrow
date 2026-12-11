"""Both actual cup mouths before/after, without hiding any fit."""
from build_tea import *

def main():
 r=json.loads((EDIT/'dreamcap_tea/recipe.json').read_text())
 canvas=Image.new('RGB',(1000,6*180),'#292232');d=ImageDraw.Draw(canvas)
 for j,v in enumerate(r['variants']):
  old=Image.open(ROOT/'assets/tales/button_table'/(v['tea']+'.png')).convert('RGBA')
  new=Image.alpha_composite(old,Image.open(ROOT/v['output']))
  for i,(cx,cy,rx,ry)in enumerate(v['mouths_cx_cy_rx_ry']):
   row=j*2+i;box=(int(cx)-55,int(cy)-22,int(cx)+55,int(cy)+22)
   for k,im in enumerate([old,new]):
    tile=Image.new('RGBA',(110,44),'#c8c1b6');tile.alpha_composite(im.crop(box));canvas.paste(tile.resize((400,160)),(k*500,row*180+20))
   d.text((5,row*180+3),v['tea']+(' keeper'if i==0 else' Button')+' before / after',fill='white')
 canvas.save(REVIEW/'tea-fill-review.png')

if __name__=='__main__':main()
