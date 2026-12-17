"""Reversible extraction and registration; never redraw approved subject pixels."""
from common import *

POLYGONS={
 'moonbloom':[(615,502),(655,473),(685,437),(692,367),(702,328),(735,295),(774,278),(810,281),(850,302),(878,333),(915,358),(953,370),(989,365),(1010,370),(1008,401),(984,440),(949,469),(901,491),(864,503),(850,526),(858,566),(884,585),(905,614),(899,644),(868,655),(820,649),(784,638),(755,628),(742,610),(741,581),(751,544),(755,508),(727,513),(703,540),(672,544),(642,531),(620,520)],
 'wildsong':[(605,571),(620,555),(653,550),(667,531),(661,512),(674,493),(705,479),(709,462),(672,462),(637,470),(630,450),(647,418),(681,387),(715,376),(748,377),(777,390),(792,407),(772,432),(750,446),(755,486),(770,526),(796,532),(812,475),(834,397),(830,379),(793,373),(768,359),(764,342),(786,320),(816,301),(852,282),(888,274),(919,279),(947,297),(970,329),(998,349),(1007,368),(984,385),(953,385),(912,380),(895,419),(890,449),(911,444),(942,434),(973,443),(1000,466),(1024,489),(1034,505),(1026,514),(1004,510),(981,502),(961,499),(948,538),(940,576),(972,594),(979,620),(959,641),(919,649),(882,640),(844,654),(810,652),(776,644),(749,650),(710,635),(676,646),(645,634),(618,627),(613,608),(626,593)],
 'crystalroot':[(646,437),(658,415),(689,391),(726,372),(760,347),(793,322),(822,308),(856,307),(893,315),(926,335),(948,359),(970,389),(977,411),(969,433),(951,444),(916,450),(883,449),(872,481),(876,514),(892,521),(926,493),(949,479),(965,475),(961,498),(949,545),(939,575),(920,598),(900,615),(879,632),(849,637),(822,634),(797,641),(770,628),(746,616),(724,602),(734,585),(768,567),(787,535),(791,499),(788,475),(764,476),(729,483),(691,477),(666,463),(650,451)]}
SOURCE_FEET={'moonbloom':(810,630),'wildsong':(817,628),'crystalroot':(818,626)}
GROUND=(640,505)
ATTACHED_BEDS={
 'moonbloom':[(786,624),(804,601),(822,588),(837,575),(853,569),(868,580),(879,601),(894,613),(897,631),(880,644),(853,652),(828,648),(809,640)],
 'crystalroot':[(731,593),(751,575),(773,576),(806,600),(850,601),(883,595),(919,582),(940,593),(943,615),(921,633),(887,644),(851,645),(810,647),(775,634),(749,617)]}

def entries():return{r['id']:r for r in json.loads((SOURCE/'inputs.json').read_text(encoding='utf-8'))['records']}
def crop_alpha(im,threshold=2,pad=3):
 box=im.getchannel('A').point(lambda x:255 if x>=threshold else 0).getbbox();assert box
 box=(max(0,box[0]-pad),max(0,box[1]-pad),min(im.width,box[2]+pad),min(im.height,box[3]+pad));return im.crop(box),box
def zero_hidden(im):
 a=np.array(im.convert('RGBA'));a[a[:,:,3]==0,:3]=0;return Image.fromarray(a)

def extract(name,path):
 rgb=np.array(Image.open(path).convert('RGB'));h,w=rgb.shape[:2]
 poly=np.zeros((h,w),np.uint8);cv2.fillPoly(poly,[np.array(POLYGONS[name])],255)
 area=cv2.dilate(poly,np.ones((17,17),np.uint8))>0
 mask=np.full((h,w),cv2.GC_BGD,np.uint8);mask[area]=cv2.GC_PR_BGD;mask[poly>0]=cv2.GC_PR_FGD
 core=cv2.erode(poly,np.ones((13,13),np.uint8))>0
 R,G,B=[rgb[:,:,i].astype(float)for i in range(3)]
 certain=(np.mean(rgb,axis=2)>137)|((R>G*1.10)&(B>G*.98)&(G>65))
 mask[core&certain]=cv2.GC_FGD
 if name in ATTACHED_BEDS:
  bed=np.zeros((h,w),np.uint8);cv2.fillPoly(bed,[np.array(ATTACHED_BEDS[name])],255)
  mask[bed>0]=cv2.GC_PR_FGD;mask[cv2.erode(bed,np.ones((5,5),np.uint8))>0]=cv2.GC_FGD
 if name=='moonbloom':mask[398:432,1003:1030]=cv2.GC_BGD
 cv2.setRNGSeed(20261217);cv2.setNumThreads(1)
 cv2.grabCut(rgb,mask,None,np.zeros((1,65)),np.zeros((1,65)),8,cv2.GC_INIT_WITH_MASK)
 inside=np.isin(mask,[cv2.GC_FGD,cv2.GC_PR_FGD]);inside&=area
 # Only tiny enclosed segmentation pinholes; real gaps between stems remain.
 holes=binary_fill_holes(inside)&~inside;n,labels,stats,_=cv2.connectedComponentsWithStats(holes.astype('uint8'))
 for i in range(1,n):
  if stats[i,cv2.CC_STAT_AREA]<=24:inside[labels==i]=True
 n,labels,stats,_=cv2.connectedComponentsWithStats(inside.astype('uint8'))
 for i in range(1,n):
  if stats[i,cv2.CC_STAT_AREA]<12:inside[labels==i]=False
 din=distance_transform_edt(inside);dout=distance_transform_edt(~inside);alpha=np.rint(np.clip((din-dout+.6)/2.0,0,1)*255).astype('uint8')
 # Subpixel edge pigment comes from the nearest opaque interior, not dark soil.
 reliable=din>=2;_,indices=distance_transform_edt(~reliable,return_indices=True);clean=rgb.copy();edge=(alpha>0)&(alpha<255);clean[edge]=rgb[indices[0][edge],indices[1][edge]]
 a=np.dstack([clean,alpha]);a[alpha==0,:3]=0
 save(SOURCE/'masks'/(name+'-native-mask.png'),Image.fromarray(alpha));save(SOURCE/'derived'/(name+'-native.png'),Image.fromarray(a))
 return Image.fromarray(a),{'method':'Deterministic seeded GrabCut within hand-documented contour and attached moss-bed seeds;<=24px pinholes filled;1px distance AA. Only partial edge RGB from nearest opaque interior;opaque subject pigment exact. No image generation or repaint.','polygon':POLYGONS[name],'attached_bed':ATTACHED_BEDS.get(name),'source_foot':SOURCE_FEET[name],'native_frame':[w,h]}

def shadow_for(im,at,amount=.20,offset=(0,5),blur=4):
 full=Image.new('RGBA',FRAME);full.alpha_composite(im,tuple(at));a=full.getchannel('A');ys=np.indices((FRAME[1],FRAME[0]))[0];arr=np.array(a);# ground contact only: a projected footprint,not a full silhouette shadow
 coords=np.argwhere(arr>64);assert len(coords)
 minx,maxx=int(coords[:,1].min()),int(coords[:,1].max());bottom=int(coords[:,0].max());width=maxx-minx
 result=Image.new('RGBA',FRAME);d=ImageDraw.Draw(result);d.ellipse((minx+width*.12,bottom-7,maxx-width*.12,bottom+8),fill=(27,18,34,round(255*amount)));result=result.filter(ImageFilter.GaussianBlur(blur));cut,box=crop_alpha(result,1,2);return zero_hidden(cut),[box[0],box[1]]

def main():
 es=entries();records=[]
 for p in[OUT,SOURCE/'masks',SOURCE/'derived']:p.mkdir(parents=True,exist_ok=True)
 def emit(id,im,at,source_id,metadata,layer,role='painted component'):
  im=zero_hidden(im);path=OUT/(id+'.png');save(path,im);records.append({'id':id,'file':path.relative_to(ROOT).as_posix(),'sha256':sha(path),'frame':list(im.size),'at':list(map(int,at)),'layer':layer,'source_id':source_id,'source':es.get(source_id),'role':role,'registration':metadata,'application_destination':'res://assets/tales/morel_dream/'+id+'.png','application_integration':'not integrated'})
 base=Image.open(ROOT/es['tray']['local']).convert('RGBA');base=base.resize(FRAME,Image.Resampling.LANCZOS);emit('tray',base,(0,0),'tray',{'native':[1585,992],'uniform_scale':1280/1585,'integer_rounding_height':801,'canonical':True},0)
 emit('empty',Image.new('RGBA',(1,1)),(0,0),'technical sentinel',{'purpose':'Existing scene validator requires every option to name a layer. Transparent1px texture represents unchanged-base/no-shelter without modifying the renderer.'},0,'transparent renderer sentinel')
 # Existing component proof crops provide exact authored pigment and alpha;
 # they remain explicitly marked proof/candidate sources rather than silently approved.
 settings={'soil':((640,545),(540,130),10),'lichen':((640,545),(300,112),10),'leaf':((445,414),(220,120),30),'bark':((444,424),(242,132),30),'stones':((850,503),(110,76),70),'flowers':((846,501),(112,88),70),'amethyst':((850,501),(110,78),70),'dormant':(GROUND,(60,52),50),'emerge':(GROUND,(92,132),50),'develop':(GROUND,(150,179),50)}
 for id,(foot,target,layer)in settings.items():
  raw=Image.open(ROOT/es[id]['local']).convert('RGBA');a=np.array(raw);# Existing proof WebPs contain saturated RGB underalpha0;zero it BEFORE filtering.
  a[a[:,:,3]==0,:3]=0
  # Discard only isolated almost-invisible alpha specks;no aggressive erosion.
  alpha=a[:,:,3];reliable=alpha>=24;distance=distance_transform_edt(~reliable);a[(alpha<=3)&(distance>6)]=0
  raw=Image.fromarray(a);cut,box=crop_alpha(raw,4,3);cut.thumbnail(target,Image.Resampling.LANCZOS);at=(round(foot[0]-cut.width*.5),round(foot[1]-cut.height))
  emit(id,cut,at,id,{'source_crop':box,'target_max':list(target),'foot':list(foot),'uniform_size':list(cut.size),'hidden_rgb_zero_before_filter':True},layer)
  if id not in['soil','lichen']:
   shadow,where=shadow_for(cut,at,.16 if id in['leaf','bark']else.18);emit(id+'-shadow',shadow,where,id,{'independent':True,'procedural':'soft projected source-alpha footprint,not a new painted design'},layer-1,'contact shadow')
 for name in['moonbloom','wildsong','crystalroot']:
  native,method=extract(name,ROOT/es[name]['local']);cut,box=crop_alpha(native,3,3);scale=1280/1586;size=(round(cut.width*scale),round(cut.height*scale));cut=cut.resize(size,Image.Resampling.LANCZOS);foot=SOURCE_FEET[name];at=[round(GROUND[0]-(foot[0]-box[0])*scale),round(GROUND[1]-(foot[1]-box[1])*scale)];method.update({'source_crop':box,'uniform_scale':scale,'target_ground':list(GROUND)})
  emit(name,cut,at,name,method,50);shadow,where=shadow_for(cut,at,.22);emit(name+'-shadow',shadow,where,name,{'independent':True,'procedural':'soft source-alpha ground footprint'},40,'contact shadow')
 # A subtle local pool corresponding to Moonbloom's approved reflected rim light.
 yy,xx=np.indices((65,150));alpha=np.rint(np.exp(-(((xx-75)/42)**2+((yy-32)/12)**2))*24).astype('uint8');rgba=np.zeros((65,150,4),np.uint8);rgba[:,:,:3]=(171,150,204);rgba[:,:,3]=alpha
 emit('moonbloom-ground-light',Image.fromarray(rgba),(GROUND[0]-40,GROUND[1]-22),'moonbloom',{'independent':True,'procedural':'restrained elliptical reflection fitted to approved local lilac pool','maximum_alpha':24},45,'localized illumination')
 dump(REVIEW/'assets.json',{'canvas':list(FRAME),'ground':list(GROUND),'records':records,'empty_states':{'foundation:moss':'unchanged canonical tray moss/soil visible;transparent1px sentinel only','shelter:open':'no shelter artwork;transparent1px sentinel only'},'coordinate_convention':'canvas origin top-left,x right,y down;at is top-left,pixels. No sprite pivots assumed.'})
 dump(SOURCE/'recipe.json',{'rng_seed':20261217,'polygons':POLYGONS,'attached_beds':ATTACHED_BEDS,'source_feet':SOURCE_FEET,'ground':list(GROUND),'component_settings':settings,'background_policy':'Canonical approved tray only;generated background discarded. Opaque source pigment preserved;edge-only cleanup and uniform resampling recorded.','no_regeneration':True})
 # Show native extraction over both dark andlight fields for manual edge review.
 sheet=Image.new('RGB',(3*520,2*490),'#eee');d=ImageDraw.Draw(sheet)
 for i,name in enumerate(['moonbloom','wildsong','crystalroot']):
  im=Image.open(SOURCE/'derived'/(name+'-native.png'));im,_=crop_alpha(im);im.thumbnail((480,445),Image.Resampling.LANCZOS)
  for j,color in enumerate(['#34273e','#ddd4df']):
   tile=Image.new('RGBA',(520,490),color);tile.alpha_composite(im,((520-im.width)//2,20));sheet.paste(tile.convert('RGB'),(i*520,j*490));d.text((i*520+8,j*490+470),name,fill='white'if j==0 else'#33283f')
 save(REVIEW/'extraction-review.jpg',sheet);print('Prepared',len(records),'registered textures;canonical tray retained')
if __name__=='__main__':main()
