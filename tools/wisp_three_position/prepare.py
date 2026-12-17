"""Approved source pixels,exact review transforms,shared three-position resources."""
from common import *

def trim(im):
 box=im.getchannel('A').getbbox();assert box
 box=(max(0,box[0]-2),max(0,box[1]-2),min(im.width,box[2]+2),min(im.height,box[3]+2));return clean_hidden(im.crop(box)),box

def main():
 for p in[SOURCE,REVIEW,OUT,STAGE]:p.mkdir(parents=True,exist_ok=True)
 for p in[SOURCE,REVIEW]:(p/'.gdignore').write_text('',encoding='utf-8')
 old_recipe=json.loads((REVIEW_SOURCE/'composite-recipe.json').read_text(encoding='utf-8'));source_info=json.loads((REVIEW_SOURCE/'sources.json').read_text(encoding='utf-8'))
 for r in source_info['records']:
  data=git('show',r['source_revision']+':'+r['source_path'],cwd=CENTRAL);assert hashlib.sha256(data).hexdigest()==r['sha256']
 native=REVIEW_SOURCE/'generated/reflection-glow-v2.png';assert sha(native)==old_recipe['generated_native_sha256']
 approved_scene=ROOT/'docs/art-review/wisp-reflection-v2/WISP-centre-reflection-review-v2.png';assert sha(approved_scene)==old_recipe['output_sha256']
 records=[]
 def emit(id,im,at,order,source,metadata,destination=None):
  im=clean_hidden(im);path=OUT/(id+'.png');save(path,im)
  records.append({'id':id,'file':path.relative_to(ROOT).as_posix(),'sha256':sha(path),'frame':list(im.size),'centre_at':list(at)if at is not None else None,'order':order,'source':source,'registration':metadata,'application_destination':destination or'res://assets/tales/wisp_lanterns/'+id+'.png','application_integration':'not performed by this art workstream'})
 old=ROOT/'assets/art-prepared/familiar-phase-ii-v1'
 base=Image.open(old/'WISP-02-v1.png').convert('RGBA');assert sha(old/'WISP-02-v1.png')==old_recipe['background_sha256']
 emit('moonwater',base,(0,0),0,next(r for r in source_info['records']if r['id']=='moonwater'),{'canonical':True,'frame':list(FRAME),'original_painting_preserved':True})
 assert np.array_equal(np.array(Image.open(OUT/'moonwater.png')),np.array(base))
 lamp=Image.open(old/'WISP-03-v1.png').convert('RGBA');lamp.thumbnail(tuple(old_recipe['lamp_frame']),Image.Resampling.LANCZOS);lamp=clean_hidden(lamp);cut,box=trim(lamp)
 at=[old_recipe['lamp_at'][0]+box[0],old_recipe['lamp_at'][1]+box[1]]
 emit('lantern',cut,at,30,next(r for r in source_info['records']if r['id']=='lantern'),{'review_frame':old_recipe['lamp_frame'],'crop':list(box),'painted_contact':[640,460],'old_visible_bbox':old_recipe['lamp_visible_bbox'],'note':'Contact follows visible painted base,not transparent frame edge.'})
 # Recreate the approved combined display layer byte-for-byte before alpha factoring.
 generated=clean_hidden(Image.open(native));effect=generated.crop(tuple(old_recipe['effect_crop'])).resize(tuple(old_recipe['effect_size']),Image.Resampling.LANCZOS);a=np.array(effect);a[:,:,3]=np.rint(a[:,:,3]*old_recipe['effect_opacity']).astype('uint8');a[a[:,:,3]==0,:3]=0
 save(SOURCE/'derived/approved-combined-display.png',Image.fromarray(a))
 alpha=a[:,:,3].astype(float)/255;yy=np.indices(alpha.shape)[0].astype(float);t=np.clip((yy-18)/32,0,1);weight=1-t*t*(3-2*t)
 glow_alpha=alpha*weight;reflection_alpha=np.divide(alpha-glow_alpha,1-glow_alpha,out=np.zeros_like(alpha),where=(1-glow_alpha)>1e-8)
 save(SOURCE/'masks/glow-weight.png',Image.fromarray(np.rint(weight*255).astype('uint8')))
 for id,coverage,order in[('reflection',reflection_alpha,10),('glow',glow_alpha,20)]:
  layer=a.copy();layer[:,:,3]=np.rint(coverage*255).astype('uint8');layer[layer[:,:,3]==0,:3]=0;im=Image.fromarray(layer);piece,b=trim(im);at=[old_recipe['effect_at'][0]+b[0],old_recipe['effect_at'][1]+b[1]]
  emit(id,piece,at,order,{'central_revision':'9c1310f4b85df058e7dd8541c7eb2d11bcde137b','central_path':'review/wisp-lanterns/reflection-v2/source/generated/reflection-glow-v2.png','sha256':sha(native),'approval':'developer approved refined reflection/glow for development in this session'}, {'crop_within_approved_effect':list(b),'shared_contact':[640,460],'alpha_factor':'G=A*w;R=(A-G)/(1-G);same RGB,static source-over retained within rounding','weight_smoothstep_rows':[18,50],'note':'Technical factorization,not independently repainted photometric lighting. Initially move both layers together.'})
 # The approved FP3 is a story pose. H5 is already integrated by Claude;do not duplicate it.
 fp3=next(r for r in source_info['records']if r['id']=='fp3');raw_bytes=git('show',fp3['source_revision']+':'+fp3['source_path'],cwd=CENTRAL);path=STAGE/'fp3-source.png';path.write_bytes(raw_bytes);raw=np.array(Image.open(path).convert('RGBA'));clean=raw.copy();alpha=raw[:,:,3];distance,indices=distance_transform_edt(alpha<32,return_indices=True);remove=(alpha>0)&(alpha<=4)&(distance>8);clean[remove]=0;edge=(clean[:,:,3]>0)&(clean[:,:,3]<24)&(distance<=8);near=raw[indices[0],indices[1],:3];delta=np.max(np.abs(raw[:,:,:3].astype(float)-near),axis=2);replace=edge&(delta>100);clean[replace,:3]=near[replace];clean[clean[:,:,3]==0,:3]=0
 save(SOURCE/'derived/fp3-clean-native.png',Image.fromarray(clean));im=Image.fromarray(clean);bbox=im.getchannel('A').point(lambda x:255 if x>=8 else 0).getbbox();bbox=(max(0,bbox[0]-4),max(0,bbox[1]-4),min(im.width,bbox[2]+4),min(im.height,bbox[3]+4));piece=im.crop(bbox);piece.thumbnail((366,472),Image.Resampling.LANCZOS);portrait=Image.new('RGBA',(410,512));pos=((410-piece.width)//2,488-piece.height);portrait.alpha_composite(piece,pos)
 emit('wisp_fp3',portrait,None,None,fp3,{'native':list(im.size),'crop':list(bbox),'uniform_size':list(piece.size),'at':list(pos),'frame':[410,512],'ground':[205,488],'alpha_cleanup':'Only negligible disconnected alpha<=4 andlow-alpha RGB outliers;native reliable pixels preserved.','budget':'512px maximum dimension,mipmaps off. H5 already integrated;retain existing catalogue reference.'},'res://assets/familiars/poses/wisp_lantern.png')
 receipt={'date':'2026-12-17','developer_text':'I approve the refined reflection and glow for development. Prepare all three lantern positions, preserve the original Moonwater painting, validate the composites, and push the artwork and Claude handoff to moonburrow-art.','decision':'refined reflection/glow approved for development;three-position preparation authorized','reviewed_centre_sha256':sha(approved_scene),'approved_generated_sha256':sha(native),'prior_FP3_approval':{'file':'art-source/wisp-reflection-v2/approval.json','sha256':sha(REVIEW_SOURCE/'approval.json')},'positions':['left','centre','right'],'final_release_approval':False}
 dump(SOURCE/'approval.json',receipt);dump(SOURCE/'inputs.json',{'originals':source_info['records'],'review_recipe_sha256':sha(REVIEW_SOURCE/'composite-recipe.json'),'generated_source_sha256':sha(native),'existing_lantern_prepared_sha256':sha(old/'WISP-03-v1.png'),'existing_moonwater_prepared_sha256':sha(old/'WISP-02-v1.png')})
 dump(REVIEW/'assets.json',{'canvas':list(FRAME),'positions':{id:list(pos)for id,pos in POSITIONS.items()},'coordinate_convention':'origin top-left,x right,y down;at is top-left ofcropped texture;position anchor is visible lantern base.','records':records,'water_policy':'Original WISP-02 intact. No new water shader orwhole-scene distortion.','master_policy':'H5 already integrated by Claude atlatest app snapshot;FP2 retained unchanged;FP3 is approved story pose.'})
 if not(REVIEW/'snapshots.json').exists():dump(REVIEW/'snapshots.json',{'date':'2026-12-17','game_art_baseline':git('rev-parse',BASELINE).decode().strip(),'application':git('rev-parse','origin/feat/keepers-atelier').decode().strip(),'central_review':'9c1310f4b85df058e7dd8541c7eb2d11bcde137b','central_main_observed':git('rev-parse','origin/main',cwd=CENTRAL).decode().strip(),'central_main_note':'Latest main adds source-chat/archive/review reconciliation,not substituted for the approved WISP-02 painting/effect.','game_branch':'art/wisp-three-position-v1','central_branch':'technical/wisp-three-position-v1'})
 print('Prepared5 shared textures;FP3 fits512px budget;reviewed source retained;no regeneration')
if __name__=='__main__':main()
