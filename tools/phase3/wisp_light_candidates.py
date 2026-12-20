from common import *

def main():
 src=ROOT/'assets/art-prepared/wisp-moonwater-v2';out=ROOT/'docs/art-review/wisp-light-candidates';out.mkdir(parents=True,exist_ok=True)
 backdrop=Image.open(src/'moonwater.png').convert('RGBA');lantern=Image.open(src/'lantern.png').convert('RGBA');reflection=Image.open(src/'reflection.png').convert('RGBA');glow=Image.open(src/'glow.png').convert('RGBA')
 assert backdrop.size==(1188,1320) and lantern.size==(79,155) and reflection.size==(134,142) and glow.size==(134,52)
 names=[('A-current',False,False,False),('B-warm-window',True,False,False),('C-water-light',False,True,False),('D-combined',True,True,False),('E-visible-halo',True,True,True)]
 manifest=[];previews=[]
 for name,warm,water,strong in names:
  folder=out/name;folder.mkdir(exist_ok=True)
  l=lantern.copy();r=reflection.copy();g=glow.copy()
  if warm:
   # Soft local candle glow stays behind the existing frame and painted glass.
   ink=Image.new('RGBA',l.size);d=ImageDraw.Draw(ink);d.ellipse((17,68,62,139),fill=(243,164,82,40));ink=ink.filter(ImageFilter.GaussianBlur(8))
   la=np.array(l);ia=np.array(ink);allowed=np.zeros((155,79),bool);allowed[73:138,16:64]=True
   ia[~allowed,3]=0;ink=Image.fromarray(ia);l=Image.alpha_composite(l,ink)
  halo=None
  if strong:
   # Deliberately visible review limit: soft, localized air light behind prop.
   halo=Image.new('RGBA',(160,220));mask=Image.new('L',halo.size);md=ImageDraw.Draw(mask)
   md.ellipse((35,43,125,171),fill=170);mask=mask.filter(ImageFilter.GaussianBlur(28))
   halo.paste((243,183,97), (0,0,160,220));halo.putalpha(mask)
   bright=Image.new('RGBA',l.size);bd=ImageDraw.Draw(bright)
   bd.ellipse((26,91,53,125),fill=(255,205,112,165));bright=bright.filter(ImageFilter.GaussianBlur(9))
   l=Image.alpha_composite(l,bright)
  if water:
   for part,factor in [('r',1.32),('g',1.55)]:
    im=r if part=='r' else g;arr=np.array(im);arr[:,:,3]=np.minimum(255,np.rint(arr[:,:,3].astype(float)*factor)).astype('uint8');new=Image.fromarray(arr)
    if part=='r':r=new
    else:g=new
  pieces=[]
  for typ,im in [('lantern',l),('reflection',r),('glow',g)]:
   p=folder/(typ+'.png');save(p,im);pieces.append({'id':typ,'path':p.relative_to(ROOT).as_posix(),'sha256':sha(p),'size':list(im.size),'straight_alpha':True})
  if halo is not None:
   p=folder/'air-halo.png';save(p,halo);pieces.append({'id':'air-halo','path':p.relative_to(ROOT).as_posix(),'sha256':sha(p),'size':list(halo.size),'straight_alpha':True})
  for label,shift in [('left',0),('centre',285),('right',570)]:
   im=backdrop.copy();im.alpha_composite(r,(218+shift,725));im.alpha_composite(g,(218+shift,707))
   if halo is not None:im.alpha_composite(halo,(206+shift,546))
   im.alpha_composite(l,(246+shift,579))
   display=im.resize((640,711),Image.Resampling.LANCZOS).convert('RGB');p=folder/(label+'-640.png');save(p,display);previews.append((name,label,p))
   cx=round((285+shift)*640/1188);box=(cx-42,306,cx+42,466)
   crop=display.crop(box);save(folder/(label+'-detail-640.png'),crop)
   save(folder/(label+'-detail-4x.png'),crop.resize((336,640),Image.Resampling.NEAREST))
  manifest.append({'candidate':name,'approval':'review only','pieces':pieces,'positions':{k:{'reflection':[218+s,725],'glow':[218+s,707],'air-halo':[206+s,546] if halo is not None else None,'lantern':[246+s,579]}for k,s in [('left',0),('centre',285),('right',570)]},'draw_order':['moonwater','reflection','glow']+(['air-halo']if halo is not None else[])+['lantern']})
 sheet=Image.new('RGB',(640*3,711*5),'#161321')
 for index,(name,label,p) in enumerate(previews):sheet.paste(Image.open(p),(index%3*640,index//3*711))
 save(out/'all-candidates-640.png',sheet)
 dump(out/'manifest.json',{'source':{x:sha(src/(x+'.png'))for x in ['moonwater','lantern','reflection','glow']},'canvas':[1188,1320],'review_only':True,'runtime_allowlist':[],'candidates':manifest,'method':'B adds local soft warm glass light to approved lantern; C adjusts reflection/glow alpha in place; D combines. Cropped pieces keep approved sizes, anchors and draw order.'})
 print(out)
if __name__=='__main__':main()
