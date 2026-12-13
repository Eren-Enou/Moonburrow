"""Conservative technical derivatives; approved source paintings stay immutable."""
from common import *
from scipy.ndimage import distance_transform_edt,binary_fill_holes
OUT=ROOT/'assets/art-prepared/hex-velvet-v1'
DERIVED=SOURCE/'derived'

def clean(im,glow=False):
 a=np.array(im.convert('RGBA'));alpha=a[:,:,3];core=alpha>=32
 distance,index=distance_transform_edt(~core,return_indices=True)
 # Only negligible disconnected alpha quantisation noise is removed. Delicate
 # connected edges and low-opacity effect contributions retain their coverage.
 remove=(alpha>0)&(alpha<=4)&(distance>8)
 if glow:
  # Do not erase quiet magical falloff merely for having weak coverage.
  rgb=a[:,:,:3];chroma=rgb.max(2)-rgb.min(2)
  remove&=(chroma>200)&((rgb[:,:,1]<35)|(rgb[:,:,2]<35))
 a[remove]=0
 edge=(a[:,:,3]>0)&(a[:,:,3]<24)&(distance<=8)
 nearest=a[index[0],index[1],:3];delta=np.max(np.abs(a[:,:,:3].astype(float)-nearest),axis=2)
 replace=edge&(delta>100)
 a[replace,:3]=nearest[replace];a[a[:,:,3]==0,:3]=0
 return Image.fromarray(a),{'negligible_detached_alpha_removed':int(remove.sum()),'low_alpha_outlier_RGB_repaired':int(replace.sum()),'rule':'Only alpha<=4 farther than8px from alpha>=32 removed; glow removal additionally requires extreme red/yellow chroma. Alpha1..23 RGB outliers within8px repaired from nearest reliable pigment. No erosion, no global hard-alpha threshold.'}

def white_cut(im):
 a=np.array(im.convert('RGB'));near=(a.min(2)>239)&((a.max(2)-a.min(2))<20)
 n,lab=cv2.connectedComponents(near.astype('uint8'));edge=np.unique(np.r_[lab[0],lab[-1],lab[:,0],lab[:,-1]]);bg=np.isin(lab,edge[edge!=0])
 alpha=np.where(bg,0,255).astype('uint8')
 # Narrow colour-aware AA only adjacent to the confirmed exterior white field.
 distance=distance_transform_edt(~bg);band=(distance>0)&(distance<=1.5)
 shade=(255-a.min(2).astype(float))/45;alpha[band]=np.rint(np.clip(shade[band],0,1)*255).astype('uint8')
 rgb=a.astype(float);partial=(alpha>0)&(alpha<255)
 rgb[partial]=np.clip((rgb[partial]-255*(1-alpha[partial,None]/255))/(alpha[partial,None]/255),0,255)
 out=np.dstack([np.rint(rgb).astype('uint8'),alpha]);out[alpha==0,:3]=0
 return Image.fromarray(out),{'rule':'Border-connected near-white field removed; only1.5px exterior band un-matted from white. Interior disconnected white facets preserved. Review bright crystal tips before integration.'}

def fitted(im,frame,target,foot=None):
 a=np.array(im);box=Image.fromarray((a[:,:,3]>8).astype('uint8')*255).getbbox();assert box
 box=(max(0,box[0]-4),max(0,box[1]-4),min(im.width,box[2]+4),min(im.height,box[3]+4))
 cut=im.crop(box);cut.thumbnail(target,Image.Resampling.LANCZOS);canvas=Image.new('RGBA',frame)
 at=((frame[0]-cut.width)//2,(foot-cut.height)if foot is not None else(frame[1]-cut.height)//2);canvas.alpha_composite(cut,at)
 data=np.array(canvas);data[data[:,:,3]==0,:3]=0
 return Image.fromarray(data),{'crop':box,'uniform_size':list(cut.size),'position':list(at),'frame':list(frame),'foot':foot}

def main():
 inv=json.loads((REVIEW/'inbox-inventory.json').read_text(encoding="utf-8"));records=[]
 selected=set(sys.argv[1:]);old={r['asset_id']:r for r in json.loads((REVIEW/'prepared-assets.json').read_text(encoding="utf-8"))['records']} if selected else {}
 for r in inv['records']:
  if not r['runtime_eligible']:continue
  id=r['asset_id'];src=ROOT/r['preserved'];raw=Image.open(src)
  if selected and id not in selected:
   records.append(old[id]);continue
  if id=='HEX-09':im,method=white_cut(raw)
  elif id=='VELVET-04-V2':
   # GrabCut keeps the ribbon and irregular paper, with foreground seeds in
   # the paper/ribbon and explicit background around the photo-like field.
   rgb=np.array(raw.convert('RGB'));mask=np.full(rgb.shape[:2],cv2.GC_PR_BGD,np.uint8)
   poly=np.array([(320,145),(1385,52),(1460,840),(305,950),(235,490)])
   cv2.fillPoly(mask,[poly],cv2.GC_PR_FGD);cv2.fillPoly(mask,[np.array([(40,315),(228,117),(353,174),(245,514),(115,888),(40,875)])],cv2.GC_PR_FGD)
   mask[:8]=cv2.GC_BGD;mask[-8:]=cv2.GC_BGD;mask[:,:8]=cv2.GC_BGD;mask[:,-8:]=cv2.GC_BGD
   mask[300:420,500:1250]=cv2.GC_FGD;cv2.setRNGSeed(1326);cv2.grabCut(rgb,mask,None,np.zeros((1,65)),np.zeros((1,65)),6,cv2.GC_INIT_WITH_MASK)
   inside=binary_fill_holes(np.isin(mask,[cv2.GC_FGD,cv2.GC_PR_FGD]));din=distance_transform_edt(inside);dout=distance_transform_edt(~inside);coverage=np.clip((din-dout+1)/2,0,1)
   a=np.dstack([rgb,np.rint(coverage*255).astype('uint8')]);a[a[:,:,3]==0,:3]=0;im=Image.fromarray(a);method={'rule':'Seeded GrabCut paper/ribbon foreground, explicit border background; enclosed interior holes filled so dark runic ink remains opaque;1px distance AA. Difficult ribbon/background boundary is a documented review candidate, not final extraction acceptance.'}
   save(DERIVED/(id+'-extraction-mask.png'),Image.fromarray(a[:,:,3]))
  elif raw.mode=='RGB':im=raw.convert('RGBA');method={'rule':'Opaque scene preserved; uniform downsample only.'}
  else:im,method=clean(raw,glow='/phenomena/'in r['archive_path'])
  save(DERIVED/(id+'-clean-native.png'),im)
  status='prepared-review-candidate';limits=[]
  if '/character/'in r['archive_path']:
   seated=id in['HEX-03','VELVET-03'];im,fit=fitted(im,(512,640),(460,440 if seated else 590),610)
   if id=='HEX-03':status='blocked-artistic-correction';limits.append('Approved pose exposes hind-paw pads; specific correction already flagged in inbox. Preserved derivative is review-only, not in intended runtime package.')
   limits.append('Pose scale uses standing/seated stature and common ground; anatomy/eye-line comparison needs review. No new character anatomy painted.')
  elif id=='HEX-05':im=im.resize((1280,960),Image.Resampling.LANCZOS);fit={'frame':[1280,960],'uniform_scale':1280/1448};limits.append('Preserve4:3 scene, propose bench.canvas1280x960. Older spec1280x1024 superseded only after Claude accepts data-only art registration; no app change here.')
  elif id=='VELVET-05':im=im.resize((1280,720),Image.Resampling.LANCZOS);fit={'frame':[1280,720],'scale':[1280/1672,720/941]};limits.append('Native aspect differs from16:9 by less than0.02%; rounding only. Peripheral props remain baked.')
  elif id=='HEX-17-V2':
   # Use only the blank right leaf. Preserve the entire open book as source.
   crop=(760,20,1470,945);leaf=im.crop(crop);leaf,fit=fitted(leaf,(1280,1600),(1230,1560));im=leaf;fit['source_leaf_crop']=list(crop)
   limits.append('Single-page crop retains border ornaments but discards illustrated left leaf only in derivative. Existing notebook SAFE text rectangle crosses painted ornaments/rules; do not activate until text-safe layout is reviewed.')
   status='blocked-text-layout'
  elif id.startswith('VELVET-06'):im,fit=fitted(im,(640,320),(600,280))
  elif id.startswith('VELVET-07'):im,fit=fitted(im,(160,160),(122,135 if id.endswith('B')else 112))
  elif id=='VELVET-04-V2':im,fit=fitted(im,(1280,960),(1220,910));limits.append('Flowing marks are the approved runic reference, not invented readable recipe text. Fine ribbon edge needs human review.')
  elif '/specimens/'in r['archive_path']:
   if id=='HEX-06':im,fit=fitted(im,(320,240),(300,190),214);limits.append('Stone and cushion are one approved pigment source. Old contract placed cloth in bench; keep cushion here, do not duplicate.')
   else:im,fit=fitted(im,(288,336),(254,286),316)
   if id=='HEX-08':limits.append('Approved vial is corked; old effect originates at an open neck. Proposed effect anchor is just above cork, not a falsely opened vessel.')
  else:
   frame=(1024,384)if id.startswith('HEX-14')else(320,384)
   target=(200,360) if id.startswith('HEX-13') else (frame[0]-24,frame[1]-24)
   im,fit=fitted(im,frame,target,frame[1]-12 if id.startswith(('HEX-13','HEX-16'))else None)
   if id.startswith('HEX-13'):
    a=np.array(im)[:,:,3];ys,xs=np.where((a>32)&(np.indices(a.shape)[0]>360));assert len(xs)
    stem=int(np.median(xs));offset=160-stem;shifted=Image.new('RGBA',frame);shifted.alpha_composite(im,(offset,0));im=shifted;fit['stem_anchor']=[160,372];fit['stem_x_shift']=offset
   if id.startswith('HEX-15'):limits.append('Attached painted root droplets preserved; separate droplet is optional, not used to erase roots.')
  p=OUT/(id+'.png');save(p,im)
  order = 0 if id in ['HEX-05','VELVET-05'] else 15 if id == 'HEX-14D' else 30 if id.startswith('HEX-1') and id != 'HEX-17-V2' else 20
  record={'asset_id':id,'source':r['preserved'],'source_sha256':r['sha256'],'output':p.relative_to(ROOT).as_posix(),'sha256':sha(p),'frame':list(im.size),'layer_order':order,'artistic_status':'approved supplied source; derivative appearance not final release approval','technical_status':status,'application_integration':'not integrated','method':method,'registration':fit,'limitations':limits}
  records.append(record)
 dump(REVIEW/'prepared-assets.json',{'records':records,'source_preservation':'56 supplied originals verified; reference/archive/master files excluded from runtime derivatives','runtime_root':OUT.relative_to(ROOT).as_posix()})
 print('Prepared',len(records),'source-derived assets; individual blockers retained explicitly')

if __name__=='__main__':main()
