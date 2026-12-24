from pathlib import Path
from PIL import Image,ImageOps,ImageDraw
import sys,math
root=Path(__file__).resolve().parent
kind=sys.argv[1]
im=Image.open(root/'source'/(kind+'.png'))
slots=root/'slots'
L=Image.Resampling.LANCZOS
def save(name,img):
    img.save(slots/(name+'.webp'),lossless=True,method=5)
if kind=='GIFT-02':
    # Encode a shared indexed grain at the viewing scale. A common palette
    # and integer expansion preserve exact decoded seam colours.
    sheet=im.convert('RGB').resize((507,700),L).quantize(colors=128).convert('RGB')
    sheet=sheet.resize((1520,2100),Image.Resampling.NEAREST)
    half=sheet.crop((0,820,1520,1220))
    middle=Image.new('RGB',(1520,800))
    middle.paste(half)
    middle.paste(ImageOps.flip(half),(0,400))
    top=sheet.crop((0,0,1520,720))
    bottom=sheet.crop((0,1380,1520,2100))
    for y in range(96):
        row=half.crop((0,95-y,1520,96-y))
        for target,index in [(top,624+y),(bottom,95-y)]:
            native=target.crop((0,index,1520,index+1))
            target.paste(Image.blend(native,row,y/95),(0,index))
    for name,piece in [('paper-top',top),('paper-middle',middle),('paper-bottom',bottom)]:
        framed=Image.new('RGBA',(1600,piece.height))
        framed.paste(piece,(40,0))
        if name=='paper-bottom':
            mask=framed.getchannel('A')
            draw=ImageDraw.Draw(mask)
            for x in range(40,1560):
                depth=round(5+2*math.sin(x/29)+math.sin(x/3.7)+math.cos(x/9))
                draw.line((x,720-depth,x,719),fill=0)
            framed.putalpha(mask)
        save(name,framed)
    def row(name,y):
        with Image.open(slots/(name+'.webp')) as img:
            strip=img.crop((0,y,1600,y+1))
            return Image.alpha_composite(Image.new('RGBA',strip.size),strip).tobytes()
    assert row('paper-top',719)==row('paper-middle',0)==row('paper-middle',799)==row('paper-bottom',0)
elif kind=='GIFT-03':
    assert im.mode=='RGBA'
    key=im.resize((round(im.width*.71),round(im.height*.71)),L)
    canvas=Image.new('RGBA',(480,1200))
    canvas.alpha_composite(key,(240-round(469*.71),216-round(288*.71)))
    assert canvas.getpixel((240,216))[3]==0
    canvas.save(slots/'key.webp',quality=91,method=6,alpha_quality=100)
elif kind=='GIFT-04':
    card=ImageOps.fit(im.convert('RGB'),(1240,1748),method=L)
    card.save(slots/'card-front.webp',quality=92,method=6)

