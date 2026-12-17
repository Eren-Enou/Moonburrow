"""Static three-position composites andnonshipping current-renderer fixture."""
from common import *
def main():
 data=json.loads((REVIEW/'assets.json').read_text(encoding='utf-8'));assets={r['id']:r for r in data['records']};records=[];options=[]
 def layer(id,at=None):
  r=assets[id];return{'art':'res://'+r['file'],'at':at if at is not None else r['centre_at'],'order':r['order']}
 sheet=Image.new('RGB',(533,3*358),'#211b29');draw=ImageDraw.Draw(sheet)
 for i,(name,foot)in enumerate(POSITIONS.items()):
  dx=foot[0]-640;layers=[layer('moonwater')]
  for id in['reflection','glow','lantern']:layers.append(layer(id,[assets[id]['centre_at'][0]+dx,assets[id]['centre_at'][1]]))
  im=Image.new('RGBA',FRAME);support=np.zeros((FRAME[1],FRAME[0]),bool)
  for l in layers:
   texture=Image.open(ROOT/l['art'].removeprefix('res://')).convert('RGBA');at=l['at'];im.alpha_composite(texture,tuple(at))
   if l['order']>0:
    a=np.array(texture)[:,:,3];x,y=at;support[y:y+texture.height,x:x+texture.width]|=a>0
  base=np.array(Image.open(OUT/'moonwater.png'));arr=np.array(im);assert np.array_equal(arr[~support],base[~support]);assert np.array_equal(arr[:300],base[:300])
  path=REVIEW/('WISP-'+name+'.png');save(path,im);mobile=[]
  for width in[533,363]:
   p=REVIEW/'mobile'/('WISP-'+name+'-'+str(width)+'.png');save(p,im.resize((width,round(im.height*width/im.width)),Image.Resampling.LANCZOS));mobile.append({'path':p.relative_to(REVIEW).as_posix(),'sha256':sha(p),'width':width})
  crop=(foot[0]-105,285,foot[0]+105,625);p=REVIEW/('detail-'+name+'.png');save(p,im.crop(crop).resize((630,1020),Image.Resampling.LANCZOS))
  thumb=im.convert('RGB').resize((533,334),Image.Resampling.LANCZOS);sheet.paste(thumb,(0,i*358));draw.text((6,i*358+337),name+' · visible contact '+str(foot),fill='#eee')
  reference=None
  if name=='centre':
   approved=np.array(Image.open(ROOT/'docs/art-review/wisp-reflection-v2/WISP-centre-reflection-review-v2.png').convert('RGBA'));difference=np.abs(arr.astype(int)-approved.astype(int));reference={'maximum_channel_difference':int(difference.max()),'changed_pixels':int(np.any(difference>0,axis=2).sum()),'scope':'Only8bit alpha-factor rounding;no artwork redesign'};assert reference['maximum_channel_difference']<=2,reference
  records.append({'id':name,'foot':list(foot),'layers':layers,'file':path.name,'sha256':sha(path),'raw_RGBA_sha256':hashlib.sha256(im.tobytes()).hexdigest(),'mobile':mobile,'detail':p.name,'detail_sha256':sha(p),'background_outside_overlay_exact':True,'sky_moon_exact':True,'approved_reference':reference})
  options.append({'id':name,'name':name.title(),'word':name,'layers':layers[1:]})
 save(REVIEW/'three-positions.jpg',sheet)
 portrait=Image.open(OUT/'wisp_fp3.png');chars=Image.new('RGBA',(820,512),'#342b40');chars.alpha_composite(portrait,(0,0));light=Image.new('RGBA',(410,512),'#e2d8e5');light.alpha_composite(portrait);chars.alpha_composite(light,(410,0));save(REVIEW/'fp3-light-dark.png',chars)
 fixture={'id':'wisp_art_positions','name':'Wisp art validation','canvas':list(FRAME),'status':'nonshipping art-only fixture;no narrative orsaved-ID approval','base':[layer('moonwater')],'categories':[{'id':'placement','name':'Placement','options':options}]}
 dump(REVIEW/'composites.json',{'records':records,'positions':3,'no_motion_or_runtime_gameplay_claim':True});dump(REVIEW/'scene-fixture.json',fixture)
 print('Rendered all3 positions;6 nominal mobile previews;centre matches approved study within2/255')
if __name__=='__main__':main()
