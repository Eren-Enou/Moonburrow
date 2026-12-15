"""Adapt existing prepared art to the current fabric/trim scene contract."""
from common import *
import itertools

def put(local,at,frame=(1280,800)):
 canvas=Image.new('RGBA',frame);canvas.alpha_composite(local,at);return canvas

def shadow(layer,offset=(0,6),amount=.2):
 a=layer.getchannel('A').filter(ImageFilter.GaussianBlur(5));m=Image.new('L',layer.size);m.paste(a,offset);m=m.point(lambda x:round(x*amount));s=Image.new('RGBA',layer.size,(20,15,26,0));s.putalpha(m);return s

def main():
 old=ROOT/'assets/art-prepared/hex-velvet-v1';der=ROOT/'art-source/cohesion-2026-12-13/derived';records=[]
 scene=next(s for s in json.loads((APP/'content/tales.json').read_text(encoding='utf-8'))['scenes']if s['id']=='velvet_mask');colors={c['id']:c['rgba']for c in scene['categories'][0]['colors']};mapping={'A':'moth','B':'rose','C':'crescent'}
 base=Image.new('RGBA',(1280,800),'#211b29');base.alpha_composite(Image.open(old/'VELVET-05.png'),(0,40));save(OUT/'VELVET-05-framed-v2.png',base)
 # The approved story now requires the invitation beside the completed mask.
 invitation=Image.open(old/'VELVET-04-V2.png').convert('RGBA');invitation.thumbnail((230,172),Image.Resampling.LANCZOS);invite=put(invitation,(790,600));invite_shadow=shadow(invite,(1,3),.18);save(OUT/'VELVET-04-table-layer-v2.png',invite);save(OUT/'VELVET-04-table-shadow-v2.png',invite_shadow)
 picture=Image.new('RGBA',(1280,800),'#211b29');art=Image.open(old/'VELVET-04-V2.png');art.thumbnail((1200,750),Image.Resampling.LANCZOS);picture.alpha_composite(art,((1280-art.width)//2,(800-art.height)//2));save(OUT/'VELVET-04-picture-v2.png',picture)
 H=cv2.getPerspectiveTransform(np.float32([[0,0],[640,0],[640,320],[0,320]]),np.float32([[28,25],[612,25],[640,280],[0,280]]));ornaments={};ornament_shadows={}
 for letter,name in [('A','pearl'),('B','amethyst'),('C','rose')]:
  local=Image.open(old/('VELVET-07'+letter+'.png')).resize((128,128),Image.Resampling.LANCZOS);piece=put(local,(576,368));save(OUT/('VELVET-07'+letter+'-registered-v2.png'),piece);contact=shadow(piece,(1,3),.16);save(OUT/('VELVET-07'+letter+'-shadow-v2.png'),contact);ornaments[name]=piece;ornament_shadows[name]=contact
 for letter,mask_id in mapping.items():
  id='VELVET-06'+letter;original=np.array(Image.open(old/(id+'.png')).convert('RGBA'));weights=np.array(Image.open(der/(id+'-fabric-mask.png'))).astype(float)/255
  paint=cv2.warpPerspective(original,H,(640,320),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_CONSTANT);m=cv2.warpPerspective(weights.astype('float32'),H,(640,320),flags=cv2.INTER_LINEAR,borderMode=cv2.BORDER_CONSTANT);alpha=paint[:,:,3].astype(float)/255;m=np.clip(m,0,1)
  trim_alpha=alpha*(1-m);fabric_alpha=np.divide(alpha-trim_alpha,1-trim_alpha,out=np.zeros_like(alpha),where=(1-trim_alpha)>1e-8)
  value=np.dot(paint[:,:,:3],[.2126,.7152,.0722])/255;gray=np.rint(np.clip(value*1.9+.25,0,1)*255).astype('uint8')
  fabric=np.dstack([gray,gray,gray,np.rint(fabric_alpha*255).astype('uint8')]);trim=paint.copy();trim[:,:,3]=np.rint(trim_alpha*255).astype('uint8');fabric[fabric[:,:,3]==0,:3]=0;trim[trim[:,:,3]==0,:3]=0
  fabric=put(Image.fromarray(fabric),(320,280));trim=put(Image.fromarray(trim),(320,280));paint_layer=put(Image.fromarray(paint),(320,280));contact=shadow(paint_layer)
  save(OUT/(id+'-fabric-v2.png'),fabric);save(OUT/(id+'-trim-v2.png'),trim);save(OUT/(id+'-shadow-v2.png'),contact)
  # Untinted pigment reconstruction is an independent factoring proof.
  reference_fabric=paint.copy();reference_fabric[:,:,3]=np.rint(fabric_alpha*255).astype('uint8');rebuilt=Image.alpha_composite(Image.fromarray(reference_fabric),Image.fromarray(np.array(trim)[280:600,320:960]));reconstructed=np.array(rebuilt)
  assert np.max(np.abs(reconstructed[:,:,3].astype(int)-paint[:,:,3].astype(int)))<=1
  sheet=Image.new('RGB',(4*400,6*270),'#211b29');d=ImageDraw.Draw(sheet)
  for row,(color,rgba)in enumerate(colors.items()):
   tinted=np.array(fabric);tinted[:,:,:3]=np.rint(tinted[:,:,:3].astype(float)*np.array(rgba[:3])).astype('uint8');tinted=Image.fromarray(tinted)
   for col,ornament in enumerate(['none','pearl','amethyst','rose']):
    im=base.copy();im.alpha_composite(invite_shadow);im.alpha_composite(invite);im.alpha_composite(contact);im.alpha_composite(tinted);im.alpha_composite(trim)
    if ornament!='none':im.alpha_composite(ornament_shadows[ornament]);im.alpha_composite(ornaments[ornament])
    key=mask_id+'__'+color+'__'+ornament;p=REVIEW/'velvet72'/(key+'.jpg');p.parent.mkdir(exist_ok=True);im.convert('RGB').save(p,quality=95,subsampling=0);records.append({'id':key,'silhouette':mask_id,'color':color,'ornament':ornament,'path':p.relative_to(REVIEW).as_posix(),'raw_RGBA_sha256':hashlib.sha256(im.tobytes()).hexdigest(),'sha256':sha(p)});sheet.paste(im.convert('RGB').resize((400,250)),(col*400,row*270));d.text((col*400+3,row*270+251),color+' / '+ornament,fill='white')
    if color in ['dusty_rose','ivory']and ornament in ['none','rose']:
     for size in [(533,333),(363,227)]:save(REVIEW/'mobile'/(key+'-'+str(size[0])+'.png'),im.resize(size,Image.Resampling.LANCZOS))
  sheet.save(REVIEW/('velvet-'+mask_id+'-all24.jpg'),quality=95,subsampling=0)
 dump(REVIEW/'velvet-contract.json',{'scene_id':'velvet_mask','frame':[1280,800],'native_source_frame':[1672,941],'base_fit':'Unchanged1280x720 prepared painting, offset0,40 on opaque plum matte. No crop or stretch. Forty-pixel framing bands require review.','mask_position':[320,280],'ornament_position':[576,368],'ornament_local_frame':[128,128],'ornament_anchor':[640,432],'bridge_source_mask_point':[320,160],'placeholder_anchor':[640,320],'anchor_note':'Measured shared bridge, not the earlier too-low496px point. Art-aligned alternative to placeholder position, baked full-frame into all layers; owner review required, not a silent contract rewrite.','layers':{'background':0,'invitation_shadow':3,'invitation':5,'mask_shadow':10,'fabric_tinted':20,'trim_untinted':30,'ornament_shadow':39,'ornament':40},'colors':colors,'tint':'Existing app RGB multiply on exactly grayscale fabric, trim untouched. No shader/new IDs/extra options.','source_reuse':'All pixels derived from the completed Phase I prepared package; all original/prepared historical files unchanged.','refinements':['Runtime-contract fabric/trim separation is justified by the newly implemented scene.','Independent small neutral ornament shadow improves dusty-rose/silk-rose edge definition without recoloring embroidery or adding an outline.','All three ornaments are uniformly reduced to80percent of prior normalized size; amethyst remains taller. Shared point measured in opaque material across all three masks.','Invitation sits beside the finished mask as the current story requires; this is an additive composition candidate, not a changed source painting.'],'review_status':'technical candidate; framing and additive invitation composition require review','rendered':len(records),'records':records})
 print('Velvet:72 current-contract fabric/trim composites; no new choices')

if __name__=='__main__':main()
