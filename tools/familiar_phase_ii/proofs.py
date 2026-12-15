"""Source-pixel placement proofs, not new gameplay or approved final layouts."""
from common import *

def record(rows,id,im,kind,details):
 p=REVIEW/'proofs'/(id+'.png');save(p,im);rows.append({'id':id,'path':p.relative_to(REVIEW).as_posix(),'kind':kind,'frame':list(im.size),'sha256':sha(p),'details':details,'status':'technical demonstration; not application integration'})
 for width in [533,363]:save(REVIEW/'mobile'/(id+'-'+str(width)+'.png'),im.resize((width,round(im.height*width/im.width)),Image.Resampling.LANCZOS))

def centered(im,size):
 im=im.copy();im.thumbnail(size,Image.Resampling.LANCZOS);return im

def main():
 rows=[];scene=Image.open(OUT/'WISP-02-v1.png').convert('RGBA');lantern=centered(Image.open(OUT/'WISP-03-v1.png'),(110,165));reflection=ImageOps.flip(lantern).resize((lantern.width,95),Image.Resampling.LANCZOS);a=np.array(reflection);yy,xx=np.indices(a.shape[:2]);a[:,:,3]=np.rint(a[:,:,3]*.30*(1-yy/a.shape[0])**1.7).astype('uint8');rgb=a[:,:,:3].astype(float);a[:,:,:3]=np.rint(rgb*.68+np.array([145,159,183])*.32).astype('uint8');a[a[:,:,3]==0,:3]=0
 rippled=np.zeros_like(a)
 for y in range(a.shape[0]):rippled[y]=np.roll(a[y],round(np.sin(y*.23)*2),axis=0)
 reflection=Image.fromarray(rippled);save(SOURCE/'proof-components/WISP-lantern-reflection.png',reflection)
 for name,cx in [('left',330),('centre',640),('right',950)]:
  im=scene.copy();foot=460;im.alpha_composite(reflection,(cx-lantern.width//2,foot));im.alpha_composite(lantern,(cx-lantern.width//2,foot-lantern.height));record(rows,'WISP-reflection-'+name,im,'reflection registration',{'lantern_foot':[cx,foot],'reflection_origin':[cx-lantern.width//2,foot],'opacity':.30,'source':'approved/wisp/WISP-03_v1.png','note':'One source-derived reflection reused at three proposed water positions; no new gameplay position IDs.'})
 # These are synthetic Keepers rendered by the actual prior compositor,
 # not private player designs, photographs or new portrait paintings.
 portrait_source=ROOT/'docs/art-review/cohesion-2026-12-13/atelier-painted-playtest.png';sheet=Image.open(portrait_source);portraits=[sheet.crop((12,12,268,332)),sheet.crop((280,12,536,332))];gallery=Image.open(OUT/'SELENE-04-v1.png').convert('RGBA');masks=[]
 for cx in [445,914]:
  points=[(cx+187*np.cos(t),250+142*np.sin(t))for t in np.linspace(np.pi,2*np.pi,100)]+[(cx+187,597),(cx-187,597)];mask=Image.new('L',gallery.size);ImageDraw.Draw(mask).polygon(points,fill=255);masks.append(mask);save(SOURCE/'proof-components'/('SELENE-window-'+str(cx)+'.png'),mask)
 for case,picks in [('left_only',[0,None]),('two_portraits',[0,1]),('swapped',[1,0])]:
  im=gallery.copy();support=np.zeros(gallery.size[::-1],bool)
  for index,pick in enumerate(picks):
   if pick is None:continue
   cx=[445,914][index];part=ImageOps.fit(portraits[pick],(374,490),Image.Resampling.LANCZOS);layer=Image.new('RGBA',gallery.size);layer.alpha_composite(part,(cx-187,108));layer.putalpha(masks[index]);im.alpha_composite(layer);support|=np.array(masks[index])>0
  assert np.array_equal(np.array(im)[~support],np.array(gallery)[~support]);record(rows,'SELENE-gallery-'+case,im,'portrait clipping',{'window_centres':[445,914],'window_interior':'half-ellipse top centered(c,250),rx187,ry142; bottom597','gold_frame_outside_masks_exact':True,'portrait_source_sha256':sha(portrait_source),'note':'Synthetic rendered Keeper samples; existing gold frame is not overwritten. Not a new saved gallery system.'})
 bench=Image.open(OUT/'CINDER-02-v1.png').convert('RGBA');quilt=centered(Image.open(OUT/'CINDER-03-v1.png'),(310,220))
 for name,cx in [('left',435),('right',930)]:
  im=bench.copy();at=(cx-quilt.width//2,545-quilt.height);layer=Image.new('RGBA',bench.size);layer.alpha_composite(quilt,at);alpha=layer.getchannel('A').filter(ImageFilter.GaussianBlur(5));contact=Image.new('RGBA',bench.size,(20,15,25,0));shift=Image.new('L',bench.size);shift.paste(alpha,(0,5));contact.putalpha(shift.point(lambda v:round(v*.2)));im.alpha_composite(contact);im.alpha_composite(layer);save(SOURCE/'proof-components'/('CINDER-quilt-contact-'+name+'.png'),contact);record(rows,'CINDER-quilt-'+name,im,'quilt registration',{'quilt_foot':[cx,545],'top_left':list(at),'shadow':'independent neutral20percent,5px down','note':'Two proposed bench placements only. Narrative placement choice remains pending; no new furniture IDs.'})
 # No approved constellation overlay exists. Neutral diagnostic marks test
 # alpha/registration only and stay outside the runtime candidate directory.
 sky=Image.open(OUT/'NYX-02-v1.png').convert('RGBA')
 layouts={'a':[(190,175),(345,126),(470,222),(660,146),(820,233)],'b':[(220,290),(365,192),(520,120),(610,264),(770,178),(925,285)]}
 for name,points in layouts.items():
  overlay=Image.new('RGBA',sky.size);draw=ImageDraw.Draw(overlay);draw.line(points,fill=(204,207,229,90),width=2)
  for x,y in points:draw.ellipse((x-4,y-4,x+4,y+4),fill=(234,225,199,220));draw.line((x-9,y,x+9,y),fill=(234,225,199,150),width=1);draw.line((x,y-9,x,y+9),fill=(234,225,199,150),width=1)
  save(SOURCE/'proof-components'/('NYX-layout-'+name+'-DIAGNOSTIC.png'),overlay);im=sky.copy();im.alpha_composite(overlay);record(rows,'NYX-constellation-layout-'+name,im,'diagnostic overlay, not artwork',{'points':points,'alpha_independent':True,'runtime_eligible':False,'note':'No approved constellation painting was found. Code-native diagnostic marks are layout diagrams only; do not ship or treat as approved narrative constellations. NYX-03 remains reference-only.'})
 # Concrete text-safe layout at the pre-existing paper rectangle. This is
 # a measured drawing-layout proof, not a screenshot of the application UI.
 paper=Image.open(OUT/'HEX-17-text-safe-candidate-v2.png').convert('RGBA');font=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',42);small=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',31);ink='#33283f';safe=(165,104,1173,1450);bench_preview=Image.open(ROOT/'docs/art-review/cohesion-2026-12-13/hex-composites/HEX-11-whisper.jpg').resize((730,548))
 for index,name in enumerate(['Our Little Wonder','W'*40,'Наше маленькое чудо']):
  im=paper.copy();draw=ImageDraw.Draw(im);im.alpha_composite(bench_preview.convert('RGBA'),(304,160));y=760;line='';lines=[]
  for char in name:
   if draw.textlength(line+char,font=font)>950:lines.append(line);line=char
   else:line+=char
  lines.append(line)
  for line in lines:draw.text((669-draw.textlength(line,font=font)/2,y),line,font=font,fill=ink);y+=58
  for line in ['A little flame and a vial of moonwater.','We whispered to it.','Observed in the company of the Keeper.']:draw.text((669-draw.textlength(line,font=small)/2,y+25),line,font=small,fill=ink);y+=62
  assert y+45<safe[3];draw.rectangle(safe,outline='#637f62',width=2);record(rows,'HEX-notebook-text-proof-'+str(index+1),im,'measured layout diagnostic',{'safe_rect':list(safe),'name_length':len(name),'name_lines':len(lines),'last_text_y':y,'note':'Source-derived reflow candidate; exact UI font sizing/wrapping and device layout remain application validation.'})
 dump(REVIEW/'technical-proofs.json',{'records':rows,'runtime_policy':'Proof textures under art-source are excluded from runtime exports; proposed coordinates require story/layout agreement. No mature garden result, FP3 promotion, new gameplay or personal player data.'});print('Prepared',len(rows),'source-pixel and diagnostic technical proofs')

if __name__=='__main__':main()
