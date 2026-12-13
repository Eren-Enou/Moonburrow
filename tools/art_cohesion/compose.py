"""Actual prepared-pixel art composites; not application integration."""
from common import *
from prepare import OUT,DERIVED
import itertools
COLORS={'mulberry':'#764353','dusty_rose':'#b58b98','midnight_blue':'#39415f','sage':'#829381','ivory':'#d9cdb6','charcoal':'#48434f'}

def shadow(im,offset=(0,8),opacity=.22):
 a=im.getchannel('A').filter(ImageFilter.GaussianBlur(7));canvas=Image.new('RGBA',im.size);coverage=Image.new('L',im.size);coverage.paste(a,offset);coverage=coverage.point(lambda v:round(v*opacity));canvas.putalpha(coverage);return canvas

def tint(im,mask,color):
 a=np.array(im);rgb=a[:,:,:3].astype(float)/255;weight=np.array(mask).astype(float)/255
 gray=np.dot(rgb,[.2126,.7152,.0722]);# material value/brush grain retained
 base=np.clip(gray/.32,0,2);target=np.array(tuple(bytes.fromhex(color[1:])),float)/255
 dark=target[None,None,:]*base[:,:,None];lit=np.clip((base-1)[:,:,None],0,1)*.15
 changed=np.clip(dark+lit,0,1);rgb=rgb*(1-weight[:,:,None])+changed*weight[:,:,None]
 a[:,:,:3]=np.rint(rgb*255).astype('uint8');a[a[:,:,3]==0,:3]=0
 return Image.fromarray(a)

def main():
 records=[];surfaces={};before={p:sha(p)for p in OUT.glob('*.png')};table=Image.open(OUT/'VELVET-05.png').convert('RGBA')
 H=cv2.getPerspectiveTransform(np.float32([[0,0],[640,0],[640,320],[0,320]]),np.float32([[28,25],[612,25],[640,280],[0,280]]))
 for letter in 'ABC':
  id='VELVET-06'+letter;im=Image.open(OUT/(id+'.png')).convert('RGBA');a=np.array(im);hsv=cv2.cvtColor(a[:,:,:3],cv2.COLOR_RGB2HSV).astype(float)
  # Fabric is dark red/plum; gold and lighter embroidered leaf/flower paint
  # stay fixed. Soft mask avoids posterised edges. Review every colour.
  hue=hsv[:,:,0];pink=(hue>150)|(hue<9);dark=np.clip((176-a[:,:,0].astype(float))/36,0,1);sat=np.clip((hsv[:,:,1]-32)/40,0,1)
  weight=pink*dark*sat*(a[:,:,3]>0);mask=Image.fromarray(np.rint(weight*255).astype('uint8'));save(DERIVED/(id+'-fabric-mask.png'),mask)
  shade=ImageOps.grayscale(im).convert('RGBA');shade.putalpha(im.getchannel('A'));save(DERIVED/(id+'-material-value.png'),shade)
  variants={}
  for name,color in COLORS.items():
   colored=tint(im,mask,color);p=OUT/'velvet-colors'/(id+'-'+name+'.png');variants[name]=p.relative_to(ROOT).as_posix()
   projected=cv2.warpPerspective(np.array(colored),H,(640,320),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_CONSTANT);projected[projected[:,:,3]==0,:3]=0
   save(p,Image.fromarray(projected))
   layer=Image.new('RGBA',table.size);layer.alpha_composite(Image.fromarray(projected),(320,240));contact=shadow(layer)
   save(DERIVED/(id+'-table-contact-shadow.png'),contact)
   save(OUT/'contacts'/(id+'-shadow.png'),contact)
   for ornament in ['none','VELVET-07A','VELVET-07B','VELVET-07C']:
    result=table.copy();result.alpha_composite(contact);result.alpha_composite(layer)
    if ornament!='none':
     piece=Image.open(OUT/(ornament+'.png'));top=Image.new('RGBA',table.size);top.alpha_composite(piece,(560,376));result.alpha_composite(shadow(top,(1,3),.16));result.alpha_composite(top)
     save(OUT/'contacts'/(ornament+'-shadow.png'),shadow(top,(1,3),.16))
    key=id+'__'+name+'__'+ornament;p=REVIEW/'velvet-composites'/(key+'.jpg');p.parent.mkdir(exist_ok=True);result.convert('RGB').save(p,quality=96,subsampling=0)
    rec={'id':key,'mask':id,'color':name,'ornament':ornament,'path':p.relative_to(REVIEW).as_posix(),'frame':list(table.size),'raw_RGBA_sha256':hashlib.sha256(result.tobytes()).hexdigest(),'file_sha256':sha(p)};records.append(rec)
    if name in ['dusty_rose','ivory']and ornament in ['none','VELVET-07C']:
     for size in [(533,300),(363,204)]:save(REVIEW/'mobile'/(key+'-'+str(size[0])+'.png'),result.resize(size,Image.Resampling.LANCZOS))
   surfaces[(id,name)]=result
  dump(DERIVED/(id+'-recolor.json'),{'asset_id':id,'numeric_mask':(DERIVED/(id+'-fabric-mask.png')).relative_to(ROOT).as_posix(),'variants':variants,'formula':'Soft mask mixes original RGB with value-preserving target fabric ramp; alpha unchanged before projection. Gold and pale embroidery stay outside mask. No additional player colour IDs introduced.','table_projection_baked_into_variants':H.tolist(),'local_frame':[640,320],'table_position':[320,240],'bridge_anchor':[640,456]})
 for letter in 'ABC':
  rows=[r for r in records if r['mask']=='VELVET-06'+letter];sheet=Image.new('RGB',(4*320,6*204),'#211b29');d=ImageDraw.Draw(sheet)
  for i,r in enumerate(rows):
   sheet.paste(Image.open(REVIEW/r['path']).resize((320,180)),((i%4)*320,(i//4)*204));d.text(((i%4)*320+4,(i//4)*204+182),r['color']+' / '+r['ornament'],fill='white')
  sheet.save(REVIEW/('velvet-'+letter+'-72-review.jpg'),quality=95,subsampling=0)
 dump(REVIEW/'velvet-composites.json',{'rendered':len(records),'records':records,'colors':COLORS,'layer_order':'worktable0/contact10/recolored mask20/ornament contact29/ornament30','scope':'Actual source-derived perspective/recolor CPU composites, all72 unfiltered; not a finished maskmaking UI or app/GPU/device test.'})
 # Hex: native4:3 composition, local sprites, six unordered pairs both ways.
 bench=Image.open(OUT/'HEX-05.png').convert('RGBA');specimens={'flame':'HEX-07','moonwater':'HEX-08','crystal':'HEX-09','moss':'HEX-10'};pair_effect={('flame','moonwater'):'HEX-11',('flame','crystal'):'HEX-12',('flame','moss'):'HEX-13',('moonwater','crystal'):'HEX-14',('moonwater','moss'):'HEX-15',('crystal','moss'):'HEX-16'};hex_records=[]
 # Positions measured from the approved placement circles, not old placeholders.
 places=[(405,582),(930,546)];stone_at=(675,650)
 for pair,prefix in pair_effect.items():
  for reverse in [False,True]:
   order=pair[::-1]if reverse else pair
   for method in ['whisper','hum','call']:
    im=bench.copy()
    if prefix=='HEX-14':
     reflection=Image.open(OUT/'HEX-14D.png').copy();reflection.putalpha(reflection.getchannel('A').point(lambda v:round(v*.24)));reflection.thumbnail((630,230));im.alpha_composite(reflection,(360,600))
    for id,at in zip(order,places):
     part=Image.open(OUT/(specimens[id]+'.png'));im.alpha_composite(part,(at[0]-144,at[1]-168))
    stone=Image.open(OUT/'HEX-06.png');im.alpha_composite(stone,(stone_at[0]-160,stone_at[1]-120))
    # These are static registration recipes, not claims about implemented motion.
    if prefix=='HEX-14':
     fx=Image.open(OUT/'HEX-14A.png');fx.thumbnail((820,210));im.alpha_composite(fx,(270,390))
    else:
     suffix='C' if prefix in ['HEX-13','HEX-16'] else 'A' if method=='whisper' else 'B' if method=='hum' else 'C';fx=Image.open(OUT/(prefix+suffix+'.png'));fx.thumbnail((200,240));pos=(660,295)if prefix not in ['HEX-13','HEX-16']else(places[order.index('moss')][0]-100,places[order.index('moss')][1]-125)
     im.alpha_composite(fx,pos)
    key=prefix+'-'+method+('-reverse'if reverse else'');p=REVIEW/'hex-composites'/(key+'.jpg');p.parent.mkdir(exist_ok=True);im.convert('RGB').save(p,quality=95,subsampling=0)
    hex_records.append({'id':key,'pair':list(pair),'side_order':list(order),'method':method,'path':p.relative_to(REVIEW).as_posix(),'file_sha256':sha(p),'raw_RGBA_sha256':hashlib.sha256(im.tobytes()).hexdigest()})
    if not reverse:
     for width in [533,363]:save(REVIEW/'mobile'/(key+'-'+str(width)+'.png'),im.resize((width,round(width*.75)),Image.Resampling.LANCZOS))
 dump(REVIEW/'hex-composites.json',{'rendered':len(hex_records),'records':hex_records,'registration':{'canvas':[1280,960],'stone_at':list(stone_at),'stone_size':[320,240],'places':[list(p)for p in places],'specimen_size':[288,336],'vial_emission_local':[144,30]},'scope':'Prepared-pixel static art registration across six pairs, three method recipes and reversed sides. Not the application animation or narrative; old fixed effect positions need Claude alignment review.'})
 # Individual prepared-pixel contact sheets, with real light/dark/room ground.
 prepared=json.loads((REVIEW/'prepared-assets.json').read_text(encoding="utf-8"))['records']
 for familiar in ['HEX','VELVET']:
  rows=[r for r in prepared if r['asset_id'].startswith(familiar)];s=Image.new('RGB',(1000,((len(rows)+2)//3)*280),'#211b29');d=ImageDraw.Draw(s)
  for i,r in enumerate(rows):
   part=Image.open(ROOT/r['output']).convert('RGBA');part.thumbnail((310,240));x=(i%3)*333;y=(i//3)*280;s.paste(part,(x,y),part);d.text((x+4,y+242),r['asset_id']+' '+r['technical_status'][:23],fill='white')
  s.save(REVIEW/(familiar.lower()+'-prepared.jpg'),quality=95)
 assert before=={p:sha(p)for p in OUT.glob('*.png')};print('Composited72 Velvet looks and36 Hex pair/method/side checks')

if __name__=='__main__':main()
