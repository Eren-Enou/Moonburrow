"""Establish the first plated treat before expanding the source set."""
from build_foods import *
def main():
 protected();food=Image.open(OUT/'treat_clover_biscuit.png').convert('RGBA');sheet=Image.new('RGB',(1280,3*430),'#211a29');d=ImageDraw.Draw(sheet)
 for row,cloth in enumerate(['cloth_rose_velvet','cloth_moss_linen','cloth_midnight_blue']):
  scene=Image.open(ROOT/'assets/tales/button_table/table_base.png').convert('RGBA')
  for p in [ROOT/'assets/tales/button_table'/(cloth+'.png'),ROOT/'assets/tales/button_table/tea_wildflower.png',OUT/'treat_clover_biscuit.png',ROOT/'assets/tales/button_table/centre_lantern.png']:scene.alpha_composite(Image.open(p))
  save(REVIEW/('pilot-'+cloth+'.png'),scene);sheet.paste(scene.convert('RGB').resize((640,400),Image.Resampling.LANCZOS),(320,row*430+25));d.text((8,row*430+5),cloth,fill='white')
  for size in [(1067,667),(800,500),(533,333),(363,227)]:
   out=REVIEW/'pilot-mobile'/f'{size[0]}x{size[1]}';out.mkdir(parents=True,exist_ok=True);ImageOps.contain(scene.convert('RGB'),size,Image.Resampling.LANCZOS).save(out/(cloth+'.jpg'),quality=95,subsampling=0)
 sheet.save(REVIEW/'pilot-cloths.jpg',quality=96)
 source=Image.open(SRC/'existing-items/clover_biscuit-painted-v1.png').convert('RGBA');new=Image.open(SRC/'generated/biscuit-v2.png').convert('RGBA')
 plate=Image.new('RGB',(1200,530),'#39303f');d=ImageDraw.Draw(plate)
 for x,im,label in [(0,source,'Existing item identity'),(500,new,'Newly painted plated adaptation')]:
  im.thumbnail((480,460)if x==0 else(700,460));plate.paste(im,(x,35),im);d.text((x+5,8),label,fill='white')
 plate.save(REVIEW/'pilot-identity.jpg',quality=95)
 a=np.array(food);ys,xs=np.where(a[:,:,3]>8);crop=food.crop((605,440,735,520)).resize((650,400),Image.Resampling.NEAREST);inspection=Image.new('RGB',(1300,430),'#211a29');d=ImageDraw.Draw(inspection)
 for x,color in [(0,'#e8e7e2'),(650,'#17151d')]:
  bg=Image.new('RGBA',crop.size,color);bg.alpha_composite(crop);inspection.paste(bg,(x,25));d.text((x+4,4),'Actual registered pixels,5x nearest; alpha inspection',fill='white')
 inspection.save(REVIEW/'pilot-alpha.png')
 overlaps=[];mask=a[:,:,3]>8
 for n in ['tea_wildflower','tea_mismatched','tea_celestial','centre_lantern','centre_flowers','centre_fallen_star']:
  existing=np.asarray(Image.open(ROOT/'art-source/button_table/derived'/n/'pigment.png'))[:,:,3]>8;overlaps.append({'part':n,'pixels':int(np.count_nonzero(mask&existing))})
 assert all(r['pixels']==0 for r in overlaps),overlaps
 dump(REVIEW/'pilot-checks.json',{'passed':True,'frame':list(food.size),'mode':food.mode,'bbox':[int(xs.min()),int(ys.min()),int(xs.max()+1),int(ys.max()+1)],'clearances':overlaps,'scope':'Desktop composition and nominal-size pilot; artistic judgement separate from pixel assertions'})
 print('Pilot: all three cloths, four mobile sizes, original identity and alpha inspection; clear of all existing objects')
if __name__=='__main__':main()
