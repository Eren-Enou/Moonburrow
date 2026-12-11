"""Render every valid selection from actual staged PNGs, ordinary alpha only."""
from prepare_sources import *
import itertools,numpy as np
from PIL import ImageOps
ASSETS=ROOT/'assets/tales/button_table'
CLOTHS=['cloth_rose_velvet','cloth_moss_linen','cloth_midnight_blue']
TEAS=['tea_wildflower','tea_mismatched','tea_celestial']
CENTRES=['centre_lantern','centre_flowers','centre_fallen_star']
SIZES=[(1067,667),(800,500),(533,333),(363,227)]
def main():
 before={p.name:sha(p)for p in ASSETS.glob('*.png')};records=[]
 font=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',17)
 sheets={c:Image.new('RGB',(3*533,3*363),'#211a29')for c in CLOTHS}
 for i,(c,t,z)in enumerate(itertools.product(CLOTHS,TEAS,CENTRES)):
  im=Image.open(ASSETS/'table_base.png').convert('RGBA')
  for a in [c,t,z]:im.alpha_composite(Image.open(ASSETS/(a+'.png')))
  name=f'{i+1:02d}__{c}__{t}__{z}'
  full=REVIEW/'composites'/(name+'.png');full.parent.mkdir(parents=True,exist_ok=True);im.save(full,optimize=True)
  previews=[]
  for w,h in SIZES:
   path=REVIEW/'previews'/f'{w}x{h}'/(name+'.jpg');path.parent.mkdir(parents=True,exist_ok=True)
   fitted=ImageOps.contain(im.convert('RGB'),(w,h),Image.Resampling.LANCZOS)
   canvas=Image.new('RGB',(w,h),'#0A0812');canvas.paste(fitted,((w-fitted.width)//2,(h-fitted.height)//2));canvas.save(path,quality=95,subsampling=0)
   previews.append({'path':path.relative_to(REVIEW).as_posix(),'dimensions':[w,h],'sha256':sha(path)})
  tile=im.convert('RGB').resize((533,333),Image.Resampling.LANCZOS)
  x=CENTRES.index(z)*533;y=TEAS.index(t)*363
  sheets[c].paste(tile,(x,y));d=ImageDraw.Draw(sheets[c]);d.text((x+5,y+335),f'{i+1:02d} {t[4:]} / {z[7:]}',font=font,fill='white')
  records.append({'id':i+1,'cloth':c,'tea':t,'centre':z,'path':full.relative_to(REVIEW).as_posix(),'sha256':sha(full),'previews':previews})
 for c,im in sheets.items():im.save(REVIEW/('sheet-'+c+'.jpg'),quality=96,subsampling=0)
 default=Image.open(REVIEW/records[0]['path']);default.save(REVIEW/'default-composition.png')
 # Centers enlarged against neutral light/dark fields reveal contamination,
 # real alpha holes, thin stems and ring/glass behavior.
 plate=Image.new('RGB',(1200,720),'#211a29');d=ImageDraw.Draw(plate)
 for j,z in enumerate(CENTRES):
  subject=Image.open(ASSETS/(z+'.png')).crop((450,180,710,400)).resize((400,338),Image.Resampling.LANCZOS)
  for row,bg in enumerate(['#e6e5e3','#181922']):
   tile=Image.new('RGBA',subject.size,bg);tile.alpha_composite(subject);plate.paste(tile,(j*400,row*360));d.text((j*400+4,row*360+339),z,font=font,fill='white')
 plate.save(REVIEW/'centerpiece-alpha-inspection.png')
 # Tea color/handle edges against a neutral field, independent of rose cloth.
 plate=Image.new('RGB',(1280,3*430),'#747b7d')
 for row,t in enumerate(TEAS):
  subject=Image.open(ASSETS/(t+'.png')).crop((160,175,1050,550)).resize((1020,430),Image.Resampling.LANCZOS)
  tile=Image.new('RGBA',subject.size,'#747b7d');tile.alpha_composite(subject);plate.paste(tile,(220,row*430));ImageDraw.Draw(plate).text((5,row*430+15),t,font=font,fill='white')
 plate.save(REVIEW/'porcelain-alpha-inspection.png')
 # Compare identity withV4 without pretending the old geometry is authority.
 compare=Image.new('RGB',(1280,3*430),'#211a29');d=ImageDraw.Draw(compare)
 for row,(label,path)in enumerate([('Revised base: geometry authority',ASSETS/'table_base.png'),('Prepared default: actual staged layers',REVIEW/'default-composition.png'),('V4: appearance reference, old legs/cushion not copied',SOURCE/'01-foundation/reference_default-v4.png')]):
  im=Image.open(path).resize((1280,800)).resize((640,400),Image.Resampling.LANCZOS);compare.paste(im,(320,row*430+30));d.text((15,row*430+5),label,font=font,fill='white')
 compare.save(REVIEW/'authority-comparison.jpg',quality=95)
 assert before=={p.name:sha(p)for p in ASSETS.glob('*.png')}
 dump(REVIEW/'render-manifest.json',{'renderer':'Pillow Image.alpha_composite, straight RGBA source-over; zero offsets','staged_input_sha256':before,'count':27,'rejected_combinations':0,'records':records,'mobile_sizes':SIZES,'scope':'Desktop composites and nominal-resolution previews, not app/device screenshots'})
 print('Rendered27complete combinations and108nominal-resolution previews')
if __name__=='__main__':main()
