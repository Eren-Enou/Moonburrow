"""Bounded, nonshipping production-review derivatives. No approved input edits."""
from pathlib import Path
import hashlib,json,sys,subprocess,io,zipfile,copy
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'.tools/button-python'))
from PIL import Image,ImageDraw,ImageFilter,ImageOps
import numpy as np,cv2
REVIEW=ROOT/'docs/art-review/production-2026-12-19'
SOURCE=ROOT/'art-source/velvet-material-v3'
STAGE=ROOT/'.tools/production-1219'
REV='ce249a8796864cd3a9e442170808c7eebd9aa6a1'
OLD=ROOT/'assets/art-prepared/hex-velvet-v1'

def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def dump(p,d):p.parent.mkdir(parents=True,exist_ok=True);p.write_text(json.dumps(d,indent=2)+'\n',encoding='utf-8')
def save(p,im):p.parent.mkdir(parents=True,exist_ok=True);im.save(p,optimize=True)
def git(*a):return subprocess.check_output(['git',*a],cwd=ROOT)
def polygon(points):
 im=Image.new('L',(2560,1280));ImageDraw.Draw(im).polygon([(round(x*4),round(y*4))for x,y in points],fill=255)
 return np.array(im.resize((640,320),Image.Resampling.LANCZOS)).astype(float)/255

# Explicit spatial contours in the inherited 640x320 unprojected source frame.
# These identify pink botanical infills; metallic strokes remain separately protected.
MOTH=[[(68,131),(75,116),(87,105),(101,103),(119,108),(141,112),(130,121),(119,130),(103,136),(86,136),(77,133)],
 [(140,113),(129,129),(124,142),(125,153),(130,165),(119,162),(109,152),(105,142),(111,128),(122,118)],
 [(154,100),(168,95),(183,98),(200,109),(190,110),(178,116),(166,124),(158,118)],
 [(149,126),(164,125),(181,130),(198,138),(221,146),(208,150),(192,153),(173,152),(159,146),(151,139)]]
ROSE=[[(77,166),(87,164),(91,157),(99,153),(107,155),(111,152),(120,157),(127,166),(137,166),(141,176),(148,180),(146,190),(139,197),(146,202),(142,209),(132,213),(123,214),(120,220),(108,222),(98,218),(90,218),(87,212),(85,205),(89,198),(80,193),(76,182),(75,173)],
 [(166,65),(171,56),(181,53),(187,51),(189,59),(193,62),(190,70),(184,76),(173,79)],
 [(180,226),(187,219),(194,215),(201,214),(201,223),(199,231),(192,238),(184,239),(178,234)]]

def intake():
 STAGE.mkdir(parents=True,exist_ok=True)
 app=STAGE/'application'
 if not (app/'complete-inputs.txt').exists():
  archive=git('archive','--format=zip',REV,'scripts','content','assets','scenes')
  with zipfile.ZipFile(io.BytesIO(archive))as z:z.extractall(app)
  (app/'complete-inputs.txt').write_text(REV,encoding='utf-8')
 (app/'project.godot').write_text('config_version=5\n[application]\nconfig/name="TechnicalArtProductionReview"\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name="TechnicalArtProductionReview-1219"\n[rendering]\nrenderer/rendering_method="gl_compatibility"\n',encoding='utf-8')
 return json.loads((app/'content/tales.json').read_text(encoding='utf-8'))

def prepare():
 SOURCE.mkdir(parents=True,exist_ok=True);(SOURCE/'.gdignore').touch()
 data=intake();scene=next(x for x in data['scenes']if x['id']=='velvet_mask');original_scene=copy.deepcopy(scene)
 records=[];annotations={};mask_records=[]
 H=cv2.getPerspectiveTransform(np.float32([[0,0],[640,0],[640,320],[0,320]]),np.float32([[28,25],[612,25],[640,280],[0,280]]))
 for letter,name in zip('ABC',['moth','rose','crescent']):
  path=OLD/f'VELVET-06{letter}.png';pixels=np.array(Image.open(path).convert('RGBA'));rgb=pixels[:,:,:3].astype(float)/255
  motifs=copy.deepcopy(MOTH if letter=='A'else ROSE if letter=='B'else [])
  motifs += [[(640-x,y)for x,y in reversed(p)]for p in copy.deepcopy(motifs)]
  embroidery=np.zeros((320,640))
  for p in motifs:embroidery=np.maximum(embroidery,polygon(p))
  # A local metallic contribution from the source's warm G-B paint separation.
  # No HSV gate or source-brightness exclusion: bright bridge fabric remains textile.
  metallic=np.clip((rgb[:,:,1]-rgb[:,:,2]-.008)/.025,0,1)*(1-embroidery)
  bridge=[(310,150),(330,150),(333,180),(327,199),(312,199),(307,180)] if letter!='C'else[(310,160),(330,160),(333,200),(327,223),(312,223),(307,200)]
  certainty=polygon(bridge)
  metallic*=1-certainty
  embroidery8=np.rint(embroidery*255).astype('uint8');metal8=np.minimum(255-embroidery8,np.rint(metallic*255).astype('uint8'))
  fabric8=255-embroidery8-metal8
  transparent=pixels[:,:,3]==0
  for mask in [fabric8,metal8,embroidery8]:mask[transparent]=0
  fabric=fabric8.astype(float)/255
  luminance=rgb@np.array([.2126,.7152,.0722]);reference=float(np.percentile(luminance[(fabric>.98)&(pixels[:,:,3]>240)],80))
  raw=.45+.55*luminance/reference
  # Continuous highlight shoulder retains variation instead of hard-clipping
  # bright painted fibres to a single ivory value.
  shade=np.where(raw<=.84,raw,1.04-.20*np.exp(-np.maximum(raw-.84,0)/.20))
  target=shade[:,:,None]*np.array([.96,.93,.85])
  changed=pixels.copy();changed[:,:,:3]=np.rint(np.clip(rgb*(1-fabric[:,:,None])+target*fabric[:,:,None],0,1)*255).astype('uint8')
  changed[transparent,:3]=0
  projected=cv2.warpPerspective(changed,H,(640,320),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_CONSTANT)
  previous=Image.open(OLD/f'velvet-colors/VELVET-06{letter}-ivory.png').convert('RGBA')
  projected[:,:,3]=np.array(previous)[:,:,3];projected[projected[:,:,3]==0,:3]=0
  candidate=SOURCE/'candidates'/f'VELVET-06{letter}-ivory-v3.png';save(candidate,Image.fromarray(projected))
  save(SOURCE/'native'/f'{letter}-ivory.png',Image.fromarray(changed))
  for role,mask in [('fabric',fabric8),('metallic',metal8),('embroidery',embroidery8)]:save(SOURCE/'masks'/f'{letter}-{role}.png',Image.fromarray(mask))
  overlay=pixels.copy();roles=np.dstack([fabric8,metal8,embroidery8]);overlay[:,:,:3]=np.rint(.35*rgb*255+.65*roles).astype('uint8');save(REVIEW/'velvet'/f'{name}-roles.png',Image.fromarray(overlay))
  for label,image in [('original',Image.open(path)),('legacy-ivory',previous),('candidate-ivory',Image.fromarray(projected)),('sage',Image.open(OLD/f'velvet-colors/VELVET-06{letter}-sage.png'))]:save(REVIEW/'velvet'/f'{name}-{label}.png',image)
  # Enlarged native-space bridge and decorative infill checks remain explicitly labelled.
  for label,box in [('bridge',(274,135,366,220)),('decoration',(63,92,207,166)if letter=='A'else(65,140,160,230)if letter=='B'else(29,90,161,155))]:
   left=Image.open(path).crop(box).resize((432,360),Image.Resampling.NEAREST);right=Image.fromarray(changed).crop(box).resize((432,360),Image.Resampling.NEAREST)
   sheet=Image.new('RGBA',(864,360));sheet.alpha_composite(left);sheet.alpha_composite(right,(432,0));save(REVIEW/'velvet'/f'{name}-{label}-inspection.png',sheet)
  option=next(x for x in scene['categories'][0]['options']if x['id']==name)
  for layer in option['layers']:
   if 'by_color'in layer:
    destination=layer['by_color']['ivory'];relative=Path(destination.removeprefix('res://'));(STAGE/'application'/relative).write_bytes(candidate.read_bytes())
  annotations[name]={'contours':motifs,'bridge_fabric_contour':bridge,'frame':[640,320],'mirrored_right_contours_are_review_candidates':letter!='C','uncertain_regions':['pink botanical contour boundaries','mixed textile/metal transition pixels'],'value_reference_P80':reference}
  original=next(x for x in __import__('csv').DictReader((ROOT/'.tools/central-art-repository/ART_INVENTORY.csv').open(encoding='utf-8-sig'))if x['file'].startswith(f'approved/Velvet/VELVET-06{letter}__'))
  mask_records.append({'asset':f'VELVET-06{letter}','input':path.relative_to(ROOT).as_posix(),'input_sha256':sha(path),'approved_source':{'repository':'Eren-Enou/moonburrow-art','revision':'b4ef7109b47a780e8b32f5ea19939dc84cc1e268','path':original['file'],'sha256':original['sha256'],'approval':'inherited source approval; new material separation/value mapping still requires review'},'candidate':candidate.relative_to(ROOT).as_posix(),'sha256':sha(candidate),'proposed_destination':destination,'frame':[640,320],'at':[320,240],'original_alpha_exact':bool(np.array_equal(projected[:,:,3],np.array(previous)[:,:,3])),'base_RGBA_MiB':640*320*4/1048576})
 dump(SOURCE/'tracing.json',{'status':'technical review candidate; contours and mixed pixels need Eren review','method':'Spatial botanical contours plus complementary fabric/metal weights; no broad hue selection or painting generation','metal_mixed_pixel_mapping':'clip((G-B-.008)/.025,0,1) within inherited silhouette and outside traced embroidery; traced bridge certainty overrides mixed-pixel mapping','material_palette':[.96,.93,.85],'value_mapping':'raw=.45+.55*luminance/P80; raw<=.84 unchanged, else 1.04-.20*exp(-(raw-.84)/.20); continuous monotonic shoulder, no hard highlight clipping','records':annotations})
 dump(REVIEW/'velvet-scene-candidate.json',scene)
 assert scene==original_scene,'The isolated recipe replaces bytes at existing paths; it must not change scene data'
 dump(REVIEW/'integration-manifest.json',{'status':'review only; not approved for runtime','runtime_allowlist':[],'proposed_resources':mask_records,'application_revision':REV,'registration':{'canvas':[1280,720],'mask_at':[320,240],'ornament_at':[560,312],'ornament_frame':[160,160]},'preservation':'Original sources, prior variants, scene identifiers and layer data untouched; only isolated fixture ivory bytes replaced.'})
 return data

if __name__=='__main__':prepare();print('Three spatially separated ivory review candidates; no runtime allowlist.')
