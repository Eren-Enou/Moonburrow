"""Asset, component, spatial, source and full-review regression checks."""
from prepare_sources import *
import io,itertools,numpy as np,cv2
from PIL import ImageCms
OUT=ROOT/'assets/tales/button_table';EDIT=SOURCE/'derived'
def main():
 checks=0;failures=[];warnings=[];stats=[]
 def check(value,label):
  nonlocal checks
  checks+=1
  if not value:failures.append(label)
 refs=json.loads((SOURCE/'manifest.json').read_text())
 for r in refs:check(sha(SOURCE/r['path'])==r['sha256'],'source '+r['path'])
 manifest=json.loads((REVIEW/'render-manifest.json').read_text())
 coordinates=json.loads((EDIT/'coordinate-system.json').read_text())
 yy,xx=np.indices((800,1280));table=np.zeros((800,1280),np.uint8);cv2.fillPoly(table,[np.array(coordinates['tabletop_polygon'])],255);inner=cv2.erode(table,np.ones((13,13),np.uint8))>0
 core=coordinates['cushion_core_keepout'];cushion=((xx-core['center'][0])/core['radii'][0])**2+((yy-core['center'][1])/core['radii'][1])**2<1
 zone=coordinates['reserved_future_treat_zone'];treat=((xx-zone['center'][0])/zone['radii'][0])**2+((yy-zone['center'][1])/zone['radii'][1])**2<1
 arrays={}
 for file in sorted(OUT.glob('*.png')):
  im=Image.open(file);a=np.asarray(im);arrays[file.stem]=a
  check(im.size==(1280,800)and im.mode=='RGBA',file.name+' frame/mode')
  check(file.read_bytes()[24:26]==bytes([8,6]),file.name+' RGBA8 IHDR')
  profile=ImageCms.ImageCmsProfile(io.BytesIO(im.info.get('icc_profile',b'')));check('sRGB'in ImageCms.getProfileDescription(profile),file.name+' sRGB')
  check(not np.any(a[a[:,:,3]==0,:3]),file.name+' clean transparent RGB')
  check(sha(file)==manifest['staged_input_sha256'][file.name],file.name+' frozen render input')
  limit=2_500_000 if file.stem=='table_base'else 1_000_000
  check(file.stat().st_size<limit,file.name+' practical file budget')
  if file.stem=='table_base':
   check(np.all(a[:,:,3]==255),'opaque base')
   original=np.asarray(Image.open(SOURCE/'01-foundation/table_base-revised.png').convert('RGB').resize((1280,800),Image.Resampling.LANCZOS))
   check(np.array_equal(a[:,:,:3],original),'base is exactly revised original resampled, no retouch or warp')
  else:
   check(np.count_nonzero(a[:,:,3]==0)>a.shape[0]*a.shape[1]*.4,file.name+' genuine large transparent surround')
   check(not np.any(a[:8,:,3])and not np.any(a[-8:,:,3])and not np.any(a[:,:8,3])and not np.any(a[:,-8:,3]),file.name+' no frame clipping')
   check(not np.any(a[cushion,3]),file.name+' cushion preserved')
   parts=[Image.open(EDIT/file.stem/(n+'.png')).convert('RGBA')for n in ['contact-shadow','illumination','pigment']]
   rebuilt=Image.new('RGBA',(1280,800))
   for part in parts:rebuilt.alpha_composite(part)
   check(np.array_equal(np.asarray(rebuilt),a),file.name+' independent component recomposition')
   sh=np.asarray(parts[0]);visible=sh[:,:,3]>0
   check(not visible.any()or np.ptp(sh[visible,:3],axis=1).max()<=10,file.name+' neutral shadow color')
   pig=np.asarray(parts[2])
   if not file.stem.startswith('cloth_'):check(not np.any(pig[treat,3]),file.name+' reserved future treat clear of objects')
   if file.stem.startswith('cloth_'):
    missing=int(np.count_nonzero(a[inner,3]<250));check(missing==0,file.name+' no exposed inner tabletop wood')
  nz=a[:,:,3]>0;ys,xs=np.where(nz)
  stats.append({'file':file.name,'sha256':sha(file),'bytes':file.stat().st_size,'bbox':[int(xs.min()),int(ys.min()),int(xs.max()+1),int(ys.max()+1)],'zero_alpha_pixels':int(np.count_nonzero(a[:,:,3]==0)),'translucent_pixels':int(np.count_nonzero((a[:,:,3]>0)&(a[:,:,3]<255)))})
 check(len(arrays)==10,'exactly ten staged game assets')
 # Source-derived feature landmarks catch known clipping/contamination from
 # the early extraction pass; they do not replace visual review of each edge.
 for tea,component,required,clear in [
  ('tea_mismatched','button_cup',[(910,312),(920,322),(910,339)],[]),
  ('tea_celestial','keeper_cup',[(306,363),(315,349)],[(320,365)]),
  ('tea_celestial','keeper_napkin',[(260,440),(325,490)],[(295,405)]),
  ('tea_wildflower','keeper_napkin',[(290,438),(330,490)],[(320,514)]),
  ('tea_wildflower','button_cup',[(846,369)],[(846,375),(846,376)]),
  ('tea_mismatched','button_cup',[(858,380)],[(858,385),(858,387)]),
  ('tea_celestial','button_plate',[(824,380)],[(824,378)]),
  ('tea_celestial','button_cup',[(903,320)],[(890,331)])]:
  mask=np.asarray(Image.open(EDIT/tea/(component+'-source-mask.png')))
  for x,y in required:check(mask[y,x]>0,tea+'/'+component+f' retained source feature{x}/{y}')
  for x,y in clear:check(mask[y,x]==0,tea+'/'+component+f' background cleared{x}/{y}')
 for tea,component,x,y in [('tea_wildflower','pot',219,262),('tea_mismatched','pot',211,260),('tea_celestial','pot',219,262),('tea_wildflower','keeper_cup',330,366),('tea_mismatched','keeper_cup',333,368),('tea_wildflower','button_cup',888,322),('tea_mismatched','button_cup',908,324)]:
  mask=np.asarray(Image.open(EDIT/tea/(component+'-source-mask.png')));check(mask[y,x]==0,tea+'/'+component+' genuine vessel handle aperture')
 names=['pot','keeper_cup','keeper_plate','keeper_napkin','button_cup','button_plate','button_napkin'];overlaps=[]
 for tea in ['tea_wildflower','tea_mismatched','tea_celestial']:
  parts={n:np.asarray(Image.open(EDIT/tea/(n+'.png')))[:,:,3]>192 for n in names}
  for a,b in itertools.combinations(names,2):
   n=int(np.count_nonzero(parts[a]&parts[b]));check(n==0,tea+' no object overlap '+a+'/'+b)
   if n:overlaps.append({'tea':tea,'a':a,'b':b,'pixels':n})
  for center in ['centre_lantern','centre_flowers','centre_fallen_star']:
   cm=np.asarray(Image.open(EDIT/center/'pigment.png'))[:,:,3]>192
   tm=np.asarray(Image.open(EDIT/tea/'pigment.png'))[:,:,3]>192
   check(not np.any(cm&tm),tea+'/'+center+' object clearance')
 check(len(manifest['records'])==27,'all27 combinations')
 for r in manifest['records']:
  check(sha(REVIEW/r['path'])==r['sha256'],'full composite '+str(r['id']))
  for prev in r['previews']:
   file=REVIEW/prev['path'];check(list(Image.open(file).size)==prev['dimensions']and sha(file)==prev['sha256'],'mobile preview '+prev['path'])
 # Five-point star silhouette: catch the initial truncated triangle extraction.
 mask=np.asarray(Image.open(EDIT/'centre_fallen_star/source-mask.png'))
 for x,y in [(505,305),(553,316),(555,345),(502,351),(474,331)]:check(mask[y,x]>0,f'star tip retained {x}/{y}')
 # A source-traced handle cavity must actually be open, not a painted dark hole.
 for name,point in [('centre_lantern',(587,230)),('centre_flowers',(579,315))]:
  a=np.asarray(Image.open(EDIT/name/'pigment.png'));check(a[point[1],point[0],3]==0,name+' genuine handle aperture')
 glass=np.asarray(Image.open(EDIT/'centre_lantern/pigment.png'));check(0<glass[317,585,3]<255,'translucent lantern pane')
 # Botanical connection diagnostics are reported, not equated with human art approval.
 flower=np.asarray(Image.open(EDIT/'centre_flowers/source-mask.png'));_,labels=cv2.connectedComponents((flower>0).astype('uint8'))
 jug=int(labels[320,500]);blooms=[]
 for x,y in [(496,226),(530,262),(549,192),(445,204),(422,232),(455,255)]:
  connected=int(labels[y,x])==jug and jug!=0;blooms.append({'point':[x,y],'connected_to_jug':connected})
  if not connected:warnings.append(f'Botanical source-mask connection unresolved at{x}/{y}; inspect fine stem at full resolution')
 report={'passed':not failures,'checks':checks,'failures':failures,'warnings':warnings,'assets':stats,'object_overlaps':overlaps,'botanical_connections':blooms,'scope':'Desktop source/alpha/spatial/recomposition and preview validation. No live integration/GPU/Android/production-final acceptance.'}
 dump(REVIEW/'validation.json',report)
 dump(REVIEW/'asset-manifest.json',{'status':'technical review candidate; developer composite approval required','frame':[1280,800],'format':'PNG RGBA8 sRGB straight alpha','assets':stats,'source_manifest':'../../../art-source/button_table/manifest.json','recipes':'../../../art-source/button_table/derived/recipes.json','coordinates':'../../../art-source/button_table/derived/coordinate-system.json','layer_orders':coordinates['layer_orders'],'provenance':'Developer-supplied flattened paintings; source tool/prompts not supplied; no new generation. Shadows/glows reconstructed as documented.'})
 print('BUTTON VALIDATION:',checks,'checks;',len(failures),'failures;',len(warnings),'warnings')
 for f in failures:print('FAIL:',f)
 assert not failures
if __name__=='__main__':main()
