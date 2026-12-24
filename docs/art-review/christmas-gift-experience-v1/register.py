"""Register GIFT-01 to the seven existing CSS slots; sources are original paintings."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageOps, ImageFilter
HERE=Path(__file__).resolve().parent
OUT=HERE/"slots"
OUT.mkdir(exist_ok=True)
R=Image.Resampling.LANCZOS
def write(im,name,size):
    im.resize(size,R).save(OUT/(name+".webp"),quality=90,method=6)
def matte(size,points):
    m=Image.new("L",size)
    ImageDraw.Draw(m).polygon(points,fill=255)
    return m.filter(ImageFilter.GaussianBlur(.6))
master=Image.open(HERE/"source/GIFT-01.png").convert("RGB")
desk=Image.open(HERE/"source/desk.png")
clean=Image.open(HERE/"source/no-seal.png").convert("RGB")
write(desk.crop((0,0,1536,864)),"desk-landscape",(3200,1800))
write(desk.crop((35,0,496,1024)),"desk-portrait",(1440,3200))
box=(278,225,1252,830)
W,H=974,605
paper=clean.crop(box)
# Restore the paper hidden by the physical flap with clean grain from the pocket.
base=paper.copy()
plain=paper.crop((230,435,755,565)).resize((W,370),R)
base.paste(plain,(0,0))
# Retain visible side panels and specimens outside the sloped edge.
flap_points=[(3,0),(970,0),(967,29),(954,55),(491,362),(481,360),(35,65),(11,37)]
outside=matte((W,H),flap_points).filter(ImageFilter.MaxFilter(31))
base=Image.composite(base,paper,outside)
pocket=base.convert("RGBA")
opening=matte((W,H),[(0,0),(W,0),(W//2,308)])
pocket.putalpha(ImageOps.invert(opening))
write(pocket,"envelope-pocket",(1600,1100))
flap=paper.convert("RGBA")
flap.putalpha(matte((W,H),flap_points))
flap=flap.crop((0,0,W,385))
write(flap,"envelope-flap",(1600,700))
lining=ImageOps.colorize(ImageOps.grayscale(flap), "#27152f","#69435d").convert("RGBA")
lining.putalpha(flap.getchannel("A"))
write(ImageOps.flip(lining),"envelope-lining",(1600,700))
write(ImageOps.colorize(ImageOps.grayscale(base),"#231325","#55354a"),"envelope-back",(1600,1100))
# Threshold row boundaries of the isolated dark wax against the ivory paper.
wax=master.crop((680,457,855,646)).convert("RGBA")
mask=Image.new("L",wax.size)
draw=ImageDraw.Draw(mask)
for y in range(wax.height):
    xs=[x for x in range(wax.width) if wax.getpixel((x,y))[0]<139 and wax.getpixel((x,y))[1]<87]
    if xs: draw.line((min(xs),y,max(xs),y),fill=255)
wax.putalpha(mask.filter(ImageFilter.GaussianBlur(.65)))
frame=Image.new("RGBA",(202,202))
frame.paste(wax,((202-wax.width)//2,(202-wax.height)//2))
write(frame,"seal",(400,400))
