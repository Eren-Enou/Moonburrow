"""Semantic extraction and local registration of supplied paintings only.

No generative model, object redraw or simple scene subtraction. Coordinates
below refer to a single1280x800 resampling of the archived reference image.
"""
from prepare_sources import *
import numpy as np,cv2
from scipy.ndimage import distance_transform_edt,binary_fill_holes,median_filter
from PIL import ImageCms
SIZE=(1280,800); OUT=ROOT/'assets/tales/button_table'; EDIT=SOURCE/'derived'
PROFILE=Image.open(SOURCE/'02-tablecloths/cloth_moss_linen.webp').info['icc_profile']
YY,XX=np.indices((800,1280));RECORDS=[]
cv2.setNumThreads(1);cv2.setRNGSeed(20261211)
TABLE=[(560,270),(630,270),(700,274),(770,281),(842,291),(908,307),(962,327),(1004,350),(1031,378),(1043,404),(1039,432),(1025,459),(1003,481),(974,501),(928,519),(881,534),(826,545),(764,555),(693,561),(620,565),(549,568),(478,563),(405,556),(339,546),(280,533),(223,516),(176,499),(138,478),(110,458),(90,434),(78,413),(77,391),(88,370),(105,351),(134,333),(178,315),(232,301),(293,289),(357,281),(423,274),(492,271)]
ROSE=[(55,485),(66,444),(77,393),(90,357),(114,334),(151,316),(214,298),(291,286),(375,278),(462,271),(558,269),(655,272),(751,281),(847,296),(920,313),(978,339),(1009,361),(1032,399),(1040,430),(1065,479),(1046,499),(1041,516),(1025,524),(1004,519),(1001,530),(989,518),(955,542),(918,550),(891,556),(864,552),(831,561),(797,570),(776,588),(753,596),(739,591),(718,594),(692,610),(668,616),(642,620),(621,618),(598,607),(589,626),(581,637),(566,633),(553,645),(541,638),(540,620),(520,626),(496,625),(471,618),(448,614),(424,607),(403,607),(384,609),(358,599),(333,600),(309,589),(287,577),(265,572),(236,564),(212,556),(190,547),(161,536),(148,531),(143,537),(130,532),(129,516),(109,524),(91,525),(74,516),(75,500),(57,492)]
BACK=[(65,472),(75,425),(81,391),(96,359),(124,335),(160,317),(219,298),(296,285),(377,277),(465,271),(558,268),(654,272),(754,282),(847,295),(925,316),(984,342),(1015,369),(1036,402)]
MOSS=BACK+[(1044,435),(1060,459),(1041,472),(1038,492),(1011,504),(990,514),(986,525),(971,530),(947,527),(929,529),(902,540),(873,548),(848,557),(822,565),(796,573),(768,579),(741,590),(719,593),(695,586),(675,589),(642,601),(609,606),(578,608),(545,607),(513,602),(481,591),(451,589),(421,596),(400,595),(372,587),(347,580),(325,576),(303,572),(284,569),(264,566),(243,565),(219,561),(200,553),(184,543),(164,537),(144,539),(128,536),(112,527),(100,519),(86,523),(76,521),(65,509)]
BLUE=BACK+[(1046,436),(1070,471),(1053,483),(1052,500),(1035,514),(1017,521),(1011,529),(993,533),(976,534),(957,532),(940,536),(914,544),(893,556),(868,564),(844,567),(817,574),(792,585),(773,591),(749,591),(727,597),(702,606),(677,614),(650,620),(621,621),(597,619),(573,616),(547,615),(520,616),(492,614),(465,608),(439,609),(412,608),(383,605),(354,603),(330,598),(307,590),(280,584),(253,578),(231,570),(213,564),(192,561),(172,552),(152,545),(128,546),(108,541),(91,534),(78,527),(65,514),(66,502),(52,487)]
POT=[(292,181),(306,185),(310,196),(300,206),(305,212),(325,218),(340,226),(338,238),(347,252),(358,253),(367,232),(380,228),(392,236),(375,244),(367,277),(355,302),(344,318),(330,332),(311,340),(274,341),(252,332),(239,315),(229,318),(222,308),(208,299),(196,283),(190,263),(194,242),(207,230),(222,228),(237,235),(247,248),(249,236),(245,229),(253,220),(278,212),(282,205),(279,197),(283,189)]
POTH=[(212,244),(225,241),(235,246),(239,252),(231,257),(227,266),(228,286),(229,295),(217,284),(209,271),(204,257),(207,248)]
LCUP=[(362,335),(394,333),(420,337),(433,345),(428,367),(423,381),(431,385),(448,391),(458,401),(449,413),(426,421),(395,426),(361,422),(337,414),(323,405),(324,394),(332,387),(320,378),(313,365),(315,354),(325,348),(337,352),(345,346)]
LCUPH=[(326,357),(333,358),(340,365),(340,378),(330,375),(323,366)]
RCUP=[(822,297),(847,294),(869,296),(880,302),(880,311),(891,307),(900,313),(899,326),(889,337),(880,340),(880,345),(891,348),(898,356),(891,367),(872,373),(840,375),(809,371),(790,363),(788,354),(797,347),(812,344),(808,329),(808,311),(810,301)]
RCUPH=[(882,316),(890,315),(894,320),(890,328),(882,331)]
LNAP=[(207,418),(212,410),(253,396),(266,396),(279,412),(290,423),(302,439),(322,458),(339,472),(360,486),(367,499),(353,507),(326,512),(312,519),(298,511),(281,492),(266,478),(247,458),(230,440),(213,431)]
RNAP=[(905,366),(911,359),(931,355),(944,351),(957,351),(968,364),(975,380),(987,395),(1009,409),(1024,422),(1024,429),(1007,437),(982,442),(963,439),(953,426),(942,411),(926,397),(913,382)]
def load(rel):return np.asarray(Image.open(SOURCE/rel).convert('RGB').resize(SIZE,Image.Resampling.LANCZOS)).copy()
def poly(points):
 a=np.zeros((800,1280),np.uint8);cv2.fillPoly(a,[np.array(points,np.int32)],255);return a
def ellipse(cx,cy,rx,ry):return (((XX-cx)/rx)**2+((YY-cy)/ry)**2<=1).astype(np.uint8)*255
def segment(rgb,points,holes=(),band=5,solid=False):
 region=poly(points);m=np.where(region>0,cv2.GC_PR_FGD,cv2.GC_PR_BGD).astype('uint8')
 k=np.ones((band*2+1,band*2+1),np.uint8)
 m[cv2.dilate(region,k)==0]=cv2.GC_BGD;m[cv2.erode(region,k)>0]=cv2.GC_FGD
 for h in holes:m[poly(h)>0]=cv2.GC_BGD
 cv2.grabCut(rgb,m,None,np.zeros((1,65),np.float64),np.zeros((1,65),np.float64),3,cv2.GC_INIT_WITH_MASK)
 a=((m==cv2.GC_FGD)|(m==cv2.GC_PR_FGD))
 if solid:a=binary_fill_holes(a)
 for h in holes:a[poly(h)>0]=False
 return a.astype(np.uint8)*255
def rgba(rgb,mask):
 # Clean matte-edge RGB using nearby definite subject pixels rather than
 # retaining rose/room color from the background side of antialiased edges.
 a=cv2.GaussianBlur(mask,(0,0),.5).astype(float)/255
 inside=cv2.erode(mask,np.ones((3,3),np.uint8))>0
 distance,ix=distance_transform_edt(~inside,return_indices=True)
 f=rgb[ix[0],ix[1]].astype(float)
 # Erosion can remove an entire thin stem or filigree strand. Never borrow
 # a distant flower/jug color for it: fall back to its own un-eroded paint.
 _,thin=distance_transform_edt(mask==0,return_indices=True)
 f[distance>3]=rgb[thin[0][distance>3],thin[1][distance>3]]
 color=rgb.astype(float);edge=(a>0)&(a<1)
 color[edge]=f[edge]*.85+color[edge]*.15
 a[a<1/255]=0;out=np.dstack((color,a*255)).clip(0,255).astype('uint8');out[a==0,:3]=0
 return out
def image(a):return Image.fromarray(a.astype('uint8'),'RGBA')
def save(path,a):
 path.parent.mkdir(parents=True,exist_ok=True)
 # Preserve the supplied stable sRGB profile. Creating a fresh CMS profile
 # embeds a new timestamp, needlessly making deterministic rebuilds differ.
 image(a).save(path,optimize=True,icc_profile=PROFILE)
def blank():return np.zeros((800,1280,4),np.uint8)
def blend(*arrays):
 im=Image.new('RGBA',SIZE)
 for a in arrays:im.alpha_composite(image(a))
 return np.array(im)
def shadow(cx,cy,rx,ry,opacity=.22):
 a=blank();v=np.exp(-.5*(((XX-cx)/rx)**2+((YY-cy)/ry)**2))*opacity;v[v<.002]=0
 a[:,:,:3]=[24,22,29];a[:,:,3]=(v*255).astype('uint8');a[a[:,:,3]==0,:3]=0;return a
def translate(a,dx,dy):return cv2.warpAffine(a,np.float32([[1,0,dx],[0,1,dy]]),SIZE,flags=cv2.INTER_LINEAR)
def register(a,src,dst,scale=1.):
 prem=a.astype('float32')/255;prem[:,:,:3]*=prem[:,:,3,None]
 matrix=np.float32([[scale,0,dst[0]-src[0]*scale],[0,scale,dst[1]-src[1]*scale]])
 out=cv2.warpAffine(prem,matrix,SIZE,flags=cv2.INTER_LINEAR)
 out[:,:,:3]/=np.maximum(out[:,:,3,None],1e-8);out=np.clip(out*255,0,255).astype('uint8');out[out[:,:,3]==0,:3]=0
 return out
def write_parts(name,pigment,contact=None,glow=None):
 contact=blank()if contact is None else contact;glow=blank()if glow is None else glow
 for label,a in [('pigment',pigment),('contact-shadow',contact),('illumination',glow)]:save(EDIT/name/(label+'.png'),a)
 final=blend(contact,glow,pigment);save(OUT/(name+'.png'),final)
 return final
def cloth(name,rel,points,cy,ry):
 rgb=load(rel);mask=segment(rgb,points,band=4,solid=True);raw=rgba(rgb,mask)
 save(EDIT/name/'unregistered-pigment.png',raw);Image.fromarray(mask).save(EDIT/name/'source-mask.png')
 # Columnwise piecewise registration: fit the actual top ellipse; keep hem
 # at its source height instead of moving it down over legs/cushion.
 sx=(XX-560)*479/483+558;u=np.clip((sx-558)/479,-1,1);root=np.sqrt(np.maximum(0,1-u*u))
 first=np.array([np.where(mask[:,x]>0)[0].min()if np.any(mask[:,x]>0)else cy-ry for x in range(1280)])
 # Use actual extracted back-edge pixels, not an idealized source ellipse.
 # Otherwise small source silhouette differences expose a jagged wood crescent.
 sb=np.interp(sx,np.arange(1280),first)+3;sf=np.maximum(cy+ry*root,sb+8)
 targetmask=poly(TABLE)
 targettop=np.array([np.where(targetmask[:,x]>0)[0].min()if np.any(targetmask[:,x]>0)else 414 for x in range(1280)])
 targetfront=np.array([np.where(targetmask[:,x]>0)[0].max()if np.any(targetmask[:,x]>0)else 414 for x in range(1280)])
 tb=targettop[XX]+2;tf=targetfront[XX]
 bottom=np.array([np.where(mask[:,x]>0)[0].max()if np.any(mask[:,x]>0)else cy+ry+90 for x in range(1280)])
 bot=np.interp(sx,np.arange(1280),bottom);targetbottom=np.maximum(bot+12,tf+22)
 sy=np.where(YY<=tf,sb+(YY-tb)*(sf-sb)/np.maximum(tf-tb,1),sf+(YY-tf)*(bot-sf)/np.maximum(targetbottom-tf,1))
 outside=np.abs((XX-560)/483)>=1
 sy=np.where(outside,YY-12,sy)
 # Preserve original upper silhouette outside surface rather than stretch room.
 prem=raw.astype(np.float32)/255;prem[:,:,:3]*=prem[:,:,3,None]
 out=cv2.remap(prem,sx.astype('float32'),sy.astype('float32'),cv2.INTER_LINEAR,borderMode=cv2.BORDER_CONSTANT)
 out[:,:,:3]/=np.maximum(out[:,:,3,None],1e-8);out=np.clip(out*255,0,255).astype('uint8');out[out[:,:,3]==0,:3]=0
 final=write_parts(name,out)
 RECORDS.append({'asset':name,'source':rel,'mask_polygon':points,'registration':{'source_front_fold_ellipse':[558,cy,479,ry],'target':'hand-traced revised-base tabletop polygon in coordinate-system.json','back_edge':'actual extracted source boundary to traced base edge, 2px sampling allowance','hem':'source hem plus12px; drape compressed independently','method':'piecewise per-column surface expansion / drape compression'},'source_background_used':False})
 return final
def _historical_rejected_material_mask(rgb,box,handle=None,bow=None):
 """Rejected study: broad chroma selection loses dark painted motifs.

 Color is not scene subtraction. Hole filling preserves painted motifs;
 handle cavities explicitly retain their original background classification.
 """
 hsv=cv2.cvtColor(rgb,cv2.COLOR_RGB2HSV);h,s,v=hsv.transpose(2,0,1)
 region=np.zeros((800,1280),np.uint8);x0,y0,x1,y1=box;region[y0:y1,x0:x1]=255
 raw=((h<132)&(v>43)&(region>0)).astype('uint8')*255
 if bow is not None:raw|=poly(bow)
 raw=cv2.morphologyEx(raw,cv2.MORPH_CLOSE,np.ones((3,3),np.uint8))
 n,labels,stats,_=cv2.connectedComponentsWithStats((raw>0).astype('uint8'))
 sizes=stats[:,cv2.CC_STAT_AREA];sizes[0]=0
 if bow is None:mask=labels==int(np.argmax(sizes))
 else:mask=np.isin(labels,np.where(sizes>100)[0])
 filled=binary_fill_holes(mask)
 if handle:
  x0,y0,x1,y1=handle;filled[y0:y1,x0:x1]=mask[y0:y1,x0:x1]
 return (filled*255).astype('uint8')
def tea(name,rel):
 rgb=load(rel);pigment=blank();contacts=blank();components=[]
 # Separate cup+saucer from plate; canonical foot-point translation only.
 definitions=[('pot',POT,[POTH],(292,340),(282,349),(49,8)),('keeper_cup',LCUP,[LCUPH],(389,425),(385,435),(46,7)),('keeper_plate',None,[],(487,516),(500,536),(68,7)),('keeper_napkin',LNAP,[],(287,458),(275,474),(38,9)),('button_cup',RCUP,[RCUPH],(845,375),(846,398),(38,6)),('button_plate',None,[],(826,442),(822,485),(52,7)),('button_napkin',RNAP,[],(967,400),(959,448),(32,8))]
 boxes={'pot':(182,178,400,348),'keeper_cup':(308,330,464,429),'keeper_plate':(379,417,599,521),'keeper_napkin':(204,390,373,522),'button_cup':(783,290,905,379),'button_plate':(740,375,908,447),'button_napkin':(899,344,1030,446)}
 if name=='tea_mismatched':boxes.update(pot=(179,187,413,352),keeper_cup=(307,329,480,441),keeper_plate=(382,426,630,549),keeper_napkin=(185,387,374,529),button_cup=(787,289,929,388),button_plate=(747,383,929,465),button_napkin=(916,347,1068,474))
 for label,points,holes,src,dst,rad in definitions:
  if name=='tea_mismatched':
   src={'pot':(296,348),'keeper_cup':(398,438),'keeper_plate':(506,545),'keeper_napkin':(280,461),'button_cup':(858,385),'button_plate':(839,462),'button_napkin':(992,411)}[label]
  if name=='tea_celestial'and label=='button_cup':src=(844,380)
  if points is None:
   cx,cy,rx,ry=(487,468,107,49)if label=='keeper_plate'else(824,410,81,34)
   if name=='tea_mismatched':
    if label=='keeper_plate':cx,cy,rx,ry=507,487,118,57
    else:cx,cy,rx,ry=837,422,83,37
   points=[(cx+rx*np.cos(t),cy+ry*np.sin(t))for t in np.linspace(0,2*np.pi,80,endpoint=False)]
  handle={'pot':(194,236,246,305),'keeper_cup':(311,347,349,390),'button_cup':(878,305,928,343)}.get(label)
  bow=None
  if label=='keeper_napkin':bow=[(265,429),(286,418),(308,439),(290,455)]
  if label=='button_napkin':
   bx,by=(992,400)if name=='tea_mismatched'else(966,386)
   bow=[(bx-23,by-4),(bx-5,by-17),(bx+23,by+3),(bx+7,by+19)]
  if label=='keeper_napkin' and name!='tea_mismatched':
   crop_trace=[(27,72),(49,64),(164,26),(247,7),(292,10),(331,42),(383,113),(410,139),(442,168),(483,205),(541,238),(571,255),(583,275),(568,293),(535,298),(504,306),(457,318),(418,326),(378,335),(347,343),(317,348),(295,343),(277,323),(264,309),(246,287),(231,265),(214,258),(193,254),(179,238),(162,219),(142,201),(123,189),(109,174),(82,157),(69,141),(52,128),(43,115),(31,104),(27,89)]
   points=[(200+x*175/600,390+y*140/400)for x,y in crop_trace]
  if label=='button_napkin'and name!='tea_mismatched':
   points=[(905,369),(909,364),(939,354),(953,351),(966,360),(973,376),(987,396),(1007,410),(1023,421),(1023,427),(1005,433),(983,437),(967,435),(949,412),(932,396),(916,380)]
  if name=='tea_mismatched':
   if label=='pot':points=[(297,191),(310,198),(311,206),(300,213),(315,219),(336,225),(347,232),(345,243),(353,256),(365,263),(373,245),(380,234),(394,233),(406,240),(395,246),(389,268),(381,289),(370,304),(360,316),(353,329),(343,339),(327,345),(299,349),(270,346),(249,340),(237,331),(227,315),(218,318),(210,312),(214,304),(207,297),(195,282),(187,268),(184,249),(191,235),(202,225),(215,222),(230,222),(243,231),(246,244),(240,252),(231,254),(229,263),(231,280),(233,286),(237,266),(246,248),(247,235),(252,227),(272,218),(285,213),(285,205)]
   if label=='keeper_cup':points=[(348,340),(360,333),(395,331),(430,333),(447,340),(441,373),(433,398),(447,395),(465,402),(475,412),(471,423),(450,432),(423,437),(387,439),(356,433),(331,424),(318,414),(318,404),(325,394),(337,389),(324,384),(316,375),(313,363),(319,353),(330,351),(342,357)]
   if label=='button_cup':points=[(846+(x-846)*1.08+11,297+(y-297)*1.12)for x,y in RCUP]
   if label=='button_napkin':points=[(922,372),(930,365),(958,359),(974,357),(995,374),(1006,396),(1029,418),(1057,441),(1062,449),(1049,459),(1022,465),(984,467),(973,456),(962,434),(944,411),(930,389)]
  if name=='tea_celestial'and label=='button_cup':
   trace=[(113,50),(130,33),(176,22),(240,17),(300,21),(357,32),(401,47),(411,68),(410,93),(413,108),(422,88),(439,72),(458,66),(479,70),(495,86),(503,105),(505,126),(499,149),(487,170),(469,188),(444,204),(419,217),(420,219),(447,232),(469,248),(483,269),(481,286),(467,303),(439,321),(401,335),(356,347),(306,356),(251,358),(197,354),(146,345),(99,332),(62,316),(37,300),(27,281),(30,261),(44,244),(69,228),(105,217),(133,210),(130,194),(122,157),(116,110)]
   points=[(780+x/4,290+y/4)for x,y in trace]
   holetrace=[(424,106),(433,94),(448,89),(463,94),(476,108),(479,125),(475,143),(464,159),(449,170),(430,181),(411,189),(393,193),(400,169),(405,148),(408,129),(417,130)]
   holes=[[(780+x/4,290+y/4)for x,y in holetrace]]
  elif name=='tea_celestial'and label=='keeper_cup':
   trace=[(128,48),(144,35),(188,22),(253,13),(323,14),(386,24),(426,41),(440,67),(438,108),(432,155),(421,213),(455,221),(480,232),(507,248),(522,268),(520,284),(492,309),(443,334),(365,352),(278,364),(198,360),(136,350),(87,332),(55,314),(40,294),(44,274),(62,255),(98,244),(63,230),(42,213),(20,185),(10,153),(10,116),(21,88),(44,69),(72,66),(110,93),(126,111),(134,100),(116,66)]
   points=[(300+x*165/600,330+y*100/400)for x,y in trace]
   holetrace=[(48,108),(62,100),(78,102),(93,115),(105,133),(116,140),(130,131),(132,171),(143,205),(120,206),(95,196),(73,184),(57,167),(46,147),(41,128),(42,115)]
   holes=[[(300+x*165/600,330+y*100/400)for x,y in holetrace]]
  elif name=='tea_celestial'and label=='keeper_napkin':
   trace=[(7,91),(16,79),(39,68),(49,58),(118,44),(186,22),(217,12),(247,15),(270,31),(305,64),(332,90),(367,121),(389,135),(422,151),(451,164),(475,181),(507,207),(542,236),(562,257),(568,273),(555,291),(528,298),(493,306),(449,317),(405,326),(362,336),(327,345),(299,346),(278,339),(264,324),(249,306),(234,285),(213,268),(202,265),(180,252),(162,236),(144,224),(122,208),(99,193),(79,176),(60,162),(40,146),(27,136),(15,118),(8,105)]
   points=[(200+x*175/600,390+y*140/400)for x,y in trace]
  elif name=='tea_mismatched':
   if label=='pot':holes=[[(205,241),(215,234),(229,235),(236,242),(232,249),(225,251),(220,259),(218,272),(219,287),(210,279),(201,263),(199,251)]]
   if label=='keeper_cup':holes=[[(325,359),(334,358),(343,365),(345,380),(334,379),(325,372),(321,365)]]
   if label=='button_cup':
    trace=[(157,62),(177,42),(223,29),(285,25),(349,32),(405,48),(442,69),(444,91),(447,108),(454,90),(474,78),(495,78),(514,89),(527,108),(534,132),(531,157),(520,181),(501,202),(478,219),(456,234),(476,241),(500,254),(520,273),(531,295),(528,316),(514,334),(491,350),(456,362),(414,376),(366,384),(309,388),(250,385),(193,379),(139,369),(94,354),(62,335),(44,314),(43,291),(54,268),(78,249),(108,235),(139,226),(166,220),(161,193),(157,157),(154,111)]
    points=[(780+x*160/600,290+y*100/400)for x,y in trace]
    holetrace=[(457,120),(468,106),(484,103),(498,109),(509,122),(511,140),(506,159),(496,178),(479,194),(458,207),(436,217),(443,192),(447,164),(450,140)]
    holes=[[(780+x*160/600,290+y*100/400)for x,y in holetrace]]
  # Shape-specific trimaps preserve dark painted motifs. Source-traced handle
  # openings are the only interior erasures; no broad hue-based removal.
  mask=segment(rgb,points,holes,band=2)
  if label!='pot':
   # Original object contact shadows are painted into rose fabric. Do not
   # export their opaque under-foot rectangles alongside the neutral shadow.
   # Follow the source's bright porcelain/linen boundary, retaining1px ink.
   r,g,b=rgb.astype(float).transpose(2,0,1);luma=.299*r+.587*g+.114*b
   boundary=(luma>90)&(g>r*.56)&(b<g*1.05)&(mask>0)
   lower={};upper={}
   for x in np.where(np.any(mask>0,axis=0))[0]:
    ys=np.where(boundary[:,x])[0]
    # Under-foot cleanup must never trim a dark handle or ribbon above it.
    if label.endswith('cup'):ys=ys[ys>=src[1]-35]
    elif label.endswith('napkin'):ys=ys[ys>=src[1]+25]
    if not len(ys):continue
    lower[int(x)]=int(ys[-1]);upper[int(x)]=int(ys[0])
   if lower:
    columns=np.arange(min(lower),max(lower)+1)
    low=median_filter(np.interp(columns,list(lower),list(lower.values())),size=5)
    high=median_filter(np.interp(columns,list(upper),list(upper.values())),size=5)
    for x,bottom,top in zip(columns,low,high):
     mask[int(round(bottom))+2:,x]=0
     if label.endswith('plate'):mask[:max(0,int(round(top))),x]=0
  # Remove detached islands, while retaining the one entire subject.
  n,labels,stats,_=cv2.connectedComponentsWithStats((mask>0).astype('uint8'));sizes=stats[:,cv2.CC_STAT_AREA];sizes[0]=0
  mask=(labels==int(np.argmax(sizes))).astype('uint8')*255
  scale={'keeper_plate':.90,'keeper_cup':.93,'button_cup':.87}.get(label,1.)if name=='tea_mismatched'else 1.
  a=rgba(rgb,mask);dx,dy=dst[0]-src[0],dst[1]-src[1];a=register(a,src,dst,scale)
  pigment=blend(pigment,a);sh=shadow(dst[0],dst[1]-2,rad[0],rad[1]);contacts=blend(contacts,sh)
  save(EDIT/name/(label+'.png'),a);Image.fromarray(mask).save(EDIT/name/(label+'-source-mask.png'))
  components.append({'name':label,'source_foot':src,'target_foot':dst,'translation':[dx,dy],'uniform_scale':scale,'mask_polygon':points,'method':'individually fitted semantic trimap; source-color edge cleanup; explicit source-traced handle cavity; source bright-boundary plus1px ink excludes embedded cloth contact shadows; largest subject component','holes':holes,'shadow_radii':rad})
 RECORDS.append({'asset':name,'source':rel,'components':components,'contact_shadow':'reconstructed neutral translucent ellipses, independently editable; original rose-fabric shadows excluded'})
 return write_parts(name,pigment,contacts)
def flowers():
 name='centre_flowers';rel='04-centerpieces/centre_flowers-v1.webp';rgb=load(rel)
 jug=[(487,273),(511,273),(520,280),(519,289),(527,299),(535,313),(534,326),(524,337),(510,343),(492,343),(477,338),(468,328),(465,314),(461,305),(457,294),(459,284),(465,278),(474,279),(481,287),(483,277)]
 hole=[(469,285),(475,286),(479,292),(474,301),(470,306),(465,298),(464,292)]
 mask=segment(rgb,jug,[hole],band=3)
 # Source-color green separation only within hand-defined botanical region.
 botanical=poly([(407,225),(420,214),(425,192),(441,158),(465,161),(483,192),(502,200),(517,203),(529,173),(550,169),(567,179),(575,201),(609,190),(612,201),(595,222),(583,242),(558,258),(540,268),(519,282),(479,285),(461,270),(438,271),(429,251),(415,248)])>0
 r,g,bl=rgb.astype(float).transpose(2,0,1)
 green=(g>r*.89)&(g>bl*1.13)&(g>35)
 for points in [[(435,203),(440,191),(449,188),(458,198),(459,209),(465,217),(456,221),(449,215),(440,218),(432,214)],[(415,231),(418,218),(426,216),(432,225),(432,237),(427,244),(418,242),(410,239)],[(443,255),(447,244),(455,240),(464,249),(464,261),(458,268),(452,264),(443,268),(438,263)]]:
  mask|=segment(rgb,points,band=2)
 for cx,cy,rx,ry in [(496,226,24,25),(530,262,19,19),(549,192,22,23)]:
  region=ellipse(cx,cy,rx,ry)>0
  # Petal color/luminance against dark wall, preserving internal painted detail.
  petal=binary_fill_holes(region&((r+g+bl)>220))
  mask[petal]=255
 stems=np.zeros((800,1280),np.uint8)
 paths=[[(448,171),(454,169),(459,174),(469,193),(476,209),(483,226),(489,247),(494,279)],[(446,200),(452,186),(460,184),(467,187),(473,195)],[(422,228),(425,220),(420,214),(413,209)],[(414,210),(427,219),(440,223),(455,229),(470,243),(482,260),(490,278)],[(455,251),(459,239),(464,235),(470,236),(476,242),(481,252),(485,265),(488,279)],[(497,240),(498,279)],[(545,202),(534,223),(522,248),(516,279)],[(596,197),(579,213),(563,232),(547,246),(532,259),(518,279)],[(471,209),(474,205),(477,198),(482,185)],[(443,243),(434,241),(428,247),(422,256)]]
 routed=[]
 score=g-.45*r-.55*bl
 for path in paths:
  if all(path[i+1][1]>path[i][1]for i in range(len(path)-1)):
   ys=np.arange(path[0][1],path[-1][1]+1);hint=np.interp(ys,[a[1]for a in path],[a[0]for a in path]);xmin=int(min(hint))-11;xmax=int(max(hint))+12;xs=np.arange(xmin,xmax)
   costs=np.full((len(ys),len(xs)),1e9);parents=np.zeros_like(costs,dtype=int)
   costs[0]=np.where(abs(xs-hint[0])<=3,0,1e9)
   for j in range(1,len(ys)):
    for k,x in enumerate(xs):
     if abs(x-hint[j])>10:continue
     left=max(0,k-3);right=min(len(xs),k+4);penalty=costs[j-1,left:right]+abs(xs[left:right]-x)*.2
     prev=left+int(np.argmin(penalty));parents[j,k]=prev;costs[j,k]=penalty[prev-left]+.015*(x-hint[j])**2-np.clip(score[ys[j],x],-20,40)*.12
   end=int(np.argmin(costs[-1]+np.where(abs(xs-hint[-1])<=5,0,1e9)));route=[]
   for j in range(len(ys)-1,-1,-1):route.append((int(xs[end]),int(ys[j])));end=parents[j,end]
   route=route[::-1]
  else:route=path
  routed.append(route);cv2.polylines(stems,[np.array(route,np.int32)],False,255,2)
 stem_color=(g>r*.74)&(g>bl*.95)&(g>25)
 _,nearest=distance_transform_edt(~(botanical&stem_color),return_indices=True)
 distance=distance_transform_edt(~(botanical&stem_color))
 traced=(stems>0)&(distance<=3)
 # Up to3px source-color registration bridges at thin traced stem edges;
 # retain the actual nearest botanical paint, not purple wall contamination.
 rgb[traced]=rgb[nearest[0][traced],nearest[1][traced]]
 mask[botanical&green]=255;mask[traced]=255
 # The faint source stem disappears for5px where it crosses window trim.
 # Explicit reviewable seam reconstruction, not a silently invented branch.
 bridge=np.zeros_like(mask);cv2.line(bridge,(437,224),(442,224),255,1)
 for x in range(437,443):rgb[224,x]=rgb[224,437]*(442-x)/5+rgb[224,442]*(x-437)/5
 mask|=bridge
 # Remove isolated color specks; real botanical clusters/stems retained.
 labels,n=cv2.connectedComponents((mask>0).astype('uint8'))[1],None
 count=np.bincount(labels.ravel());keep=count>=3;keep[0]=False;mask=(keep[labels]*255).astype('uint8')
 a=translate(rgba(rgb,mask),110,23);save(EDIT/name/'source-pigment.png',rgba(rgb,mask));Image.fromarray(mask).save(EDIT/name/'source-mask.png')
 RECORDS.append({'asset':name,'source':rel,'translation':[110,23],'method':'jug semantic trimap with handle hole; bounded botanical chroma; source-color-guided paths within10px hint corridors; up-to3px thin-edge source-color registration; individually bounded bellflowers/petals; no scene difference','explicit_reconstruction':{'stem_seam':[[437,224],[442,224]],'width':1,'color':'interpolation between source-derived endpoints;5px faint window-trim crossing'},'source_stem_hints':paths,'routed_source_stem_masks':routed})
 return write_parts(name,a,shadow(610,365,31,7,.23))
def lantern():
 name='centre_lantern';rel='04-centerpieces/centre_lantern-v2.webp';rgb=load(rel)
 (EDIT/name).mkdir(parents=True,exist_ok=True)
 points=[(478,203),(477,184),(484,168),(497,160),(511,157),(526,160),(538,168),(545,181),(546,199),(555,204),(552,213),(551,219),(560,227),(566,230),(556,239),(556,282),(561,297),(565,305),(559,314),(544,317),(534,319),(496,319),(480,316),(464,311),(464,303),(472,295),(474,240),(465,233),(471,222),(477,215),(472,208)]
 holes=[[(482,199),(483,185),(490,172),(501,165),(515,164),(527,169),(536,179),(540,194),(538,202),(527,204),(526,193),(520,188),(517,175),(510,173),(506,181),(508,192),(498,199),(492,203)],[(477,226),(485,215),(482,231)],[(490,228),(497,217),(497,231)],[(526,216),(533,225),(522,226)],[(540,220),(549,230),(536,231)]]
 mask=segment(rgb,points,holes,band=2)
 source=rgb.astype(float);r,g,bl=source.transpose(2,0,1)
 # Classify background only inside bounded glass areas, never globally erase
 # bronze shadows: its purple-brown ink is part of the supplied illustration.
 background=(r>g*1.28)&(bl>g*.85)
 a=rgba(rgb,mask)
 roof_glass=poly([(475,230),(493,214),(488,233)])|poly([(528,212),(553,230),(540,233)])|poly([(498,232),(512,208),(531,234)])
 transmitted_roof=(roof_glass>0)&background&(mask>0)
 a[transmitted_roof,3]=45;a[transmitted_roof,:3]=[159,143,111]
 # Glass is not an opaque crop of the red cloth behind it. Separate panes
 # carry source-derived warm details over low-alpha neutral champagne glass.
 glass=poly([(483,247),(492,244),(497,248),(499,294),(484,290)])|poly([(535,244),(548,246),(549,289),(537,293)])|poly([(499,245),(533,245),(533,296),(499,296)])
 glass=(glass>0)&(mask>0)
 strength=np.clip((source[:,:,1]-source[:,:,0]*.47)/70,0,1)
 a[glass,3]=(40+strength[glass]*140).astype('uint8');a[glass,:3]=np.clip(source[glass]*[1.,1.15,1.35],0,255).astype('uint8')
 transmitted=glass&background;a[transmitted,3]=42;a[transmitted,:3]=[221,211,184]
 candle=(XX>=501)&(XX<=530)&(YY>=272)&(YY<=298)&(mask>0)
 a[candle,3]=255;a[candle,:3]=rgb[candle]
 # Narrow candle/flame highlight shifts toward champagne without repainting metal.
 hot=(XX>497)&(XX<534)&(YY>250)&(YY<296)&(source[:,:,0]>150)&(source[:,:,1]>90)&(mask>0)
 a[hot,:3]=np.clip(source[hot]*[.98,1.05,1.24],0,255).astype('uint8');a[hot,3]=255
 a=translate(a,96,47)
 light=blank();v=np.exp(-.5*(((XX-610)/41)**2+((YY-363)/13)**2))*.17+np.exp(-.5*(((XX-610)/26)**2+((YY-315)/35)**2))*.06;v[v<.002]=0
 light[:,:,:3]=[235,219,177];light[:,:,3]=np.clip(v*255,0,255).astype('uint8');light[light[:,:,3]==0,:3]=0
 Image.fromarray(mask).save(EDIT/name/'source-mask.png')
 RECORDS.append({'asset':name,'source':rel,'translation':[96,47],'holes':holes,'glass':'independent low-alpha source-value champagne pane approximation; original cloth pixel not made opaque','illumination':'reconstructed two localized ordinary-alpha champagne pools; not additive'})
 return write_parts(name,a,shadow(610,365,37,7,.23),light)
def star():
 name='centre_fallen_star';rel='04-centerpieces/centre_fallen_star-v3.webp';rgb=load(rel)
 (EDIT/name).mkdir(parents=True,exist_ok=True)
 # Actual appearance-v3, not v1/v2 substituted as if identically registered.
 points=[(504,297),(512,298),(526,307),(552,309),(561,312),(565,318),(552,328),(554,333),(562,342),(563,349),(557,351),(533,347),(521,348),(506,359),(500,360),(496,355),(497,342),(478,340),(466,338),(464,331),(470,324),(486,315),(498,313),(498,303)]
 mask=segment(rgb,points,band=3);a=rgba(rgb,mask)
 a[:,:,:3]=np.clip(a[:,:,:3].astype(float)*[.97,1.05,1.22],0,255).astype('uint8');a[a[:,:,3]==0,:3]=0
 a=translate(a,96,8)
 light=blank();v=np.exp(-.5*(((XX-610)/29)**2+((YY-366)/10)**2))*.14;v[v<.002]=0;light[:,:,:3]=[233,219,180];light[:,:,3]=(v*255).astype('uint8');light[light[:,:,3]==0,:3]=0
 Image.fromarray(mask).save(EDIT/name/'source-mask.png')
 RECORDS.append({'asset':name,'source':rel,'translation':[96,8],'palette_adjustment':'RGB multipliers.97/1.05/1.22 shift supplied warm gold toward champagne, no repaint','illumination':'reconstructed localized ordinary-alpha champagne pool; no additive blend'})
 return write_parts(name,a,shadow(610,367,24,5,.15),light)
def main():
 OUT.mkdir(parents=True,exist_ok=True);EDIT.mkdir(parents=True,exist_ok=True)
 base=np.dstack((load('01-foundation/table_base-revised.png'),np.full((800,1280),255,np.uint8)));save(OUT/'table_base.png',base)
 cloth('cloth_rose_velvet','02-tablecloths/cloth_rose_velvet.png',ROSE,369,100)
 cloth('cloth_moss_linen','02-tablecloths/cloth_moss_linen.webp',MOSS,385,116)
 cloth('cloth_midnight_blue','02-tablecloths/cloth_midnight_blue.webp',BLUE,382,113)
 for n in ['wildflower','mismatched','celestial']:tea('tea_'+n,'03-porcelain/tea_'+n+'.webp')
 lantern();flowers();star()
 dump(EDIT/'recipes.json',{'frame':SIZE,'pivot':[0,0],'coordinates':'top-left origin; x right,y down; no runtime offsets','seed':20261211,'records':RECORDS,'shadow_and_illumination':'Reconstructed editing components, not falsely claimed exact recovery of hidden source layers. All source paintings preserved.'})
 dump(EDIT/'coordinate-system.json',{'frame':SIZE,'origin':[0,0],'pivot':[0,0],'tabletop_polygon':TABLE,'pot_foot':[282,349],'keeper_cup_saucer_foot':[385,435],'keeper_plate_foot':[500,536],'keeper_napkin_anchor':[275,474],'button_cup_saucer_foot':[846,398],'button_plate_foot':[822,485],'button_napkin_anchor':[959,448],'centerpiece_foot_zone':[610,365],'reserved_future_treat_zone':{'center':[670,480],'radii':[60,32]},'cushion_core_keepout':{'center':[980,640],'radii':[105,48]},'layer_orders':{'table_base':0,'cloth':10,'tea':20,'future_treat_not_produced':25,'centre':30},'no_runtime_offsets':True})
 print('Prepared ten staged RGBA layers; review required')
if __name__=='__main__':main()
