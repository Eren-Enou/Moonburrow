"""Eye-specific source-pigment remapping; no eye/head/hair/clothing edits."""
from pathlib import Path
import copy,hashlib,importlib.util,subprocess
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('p',HERE.parent/'b3f-production/build_pack.py');p=importlib.util.module_from_spec(spec);spec.loader.exec_module(p)
np=p.np;Image=p.Image;ASSET=p.ROOT/'assets/keepers/pilot-v3/b3h-cosmetics'
STYLES=[('makeup_liner','liner_contact_b3h',72,.16,.99,1.),('makeup_lashes','lashes_contact_b3h',73,.12,.98,.8),('makeup_shadow','shadow_contact_b3h',69.5,.08,.92,.55)]
def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def snapshot():
 files=[x for x in(p.ROOT/'assets/keepers/pilot-v3').rglob('*')if x.is_file()and ASSET not in x.parents]
 files.extend(x for folder in ['b3f-production','b3f-production/proportions','b3g-facial-options']for x in(HERE.parent/folder).glob('*.json'))
 return{x.relative_to(p.ROOT).as_posix():sha(x)for x in files}
def extrapolate(x,xx,yy):
 out=np.interp(x,xx,yy);n=min(10,len(xx)-1)
 left=np.clip((yy[n]-yy[0])/(xx[n]-xx[0]),-.6,.6);right=np.clip((yy[-1]-yy[-1-n])/(xx[-1]-xx[-1-n]),-.6,.6)
 return np.where(x<xx[0],yy[0]+(x-xx[0])*left,np.where(x>xx[-1],yy[-1]+(x-xx[-1])*right,out))
def fit_source(source,geometry,slot,lo,hi,vertical):
 out=np.zeros((1280,1024,4),dtype='uint8');details=[]
 for side,g in enumerate(geometry):
  x0,x1=(270,512)if side==0 else(512,754);a=np.asarray(source).copy();a[:,:x0,3]=0;a[:,x1:,3]=0
  ys,xs=np.where(a[:,:,3]>12);xmin,xmax=int(xs.min()),int(xs.max());xcols=np.arange(xmin,xmax+1);root=[]
  for x in xcols:
   yy=np.where(a[:,:,3][...,x]>12)[0];root.append(float(yy.max())if len(yy)else np.nan)
  root=np.array(root);valid=np.isfinite(root);root=np.interp(xcols,xcols[valid],root[valid])
  # The optional outward wing/fan is outside the eye-opening body span.
  sl,sh=(lo,hi)if side==0 else(1-hi,1-lo)
  body0=xmin+(xmax-xmin)*sl;body1=xmin+(xmax-xmin)*sh
  gx=np.array(g['x']);gy=np.array(g['upper']);dx=np.arange(max(0,int(gx[0]-45)),min(1024,int(gx[-1]+46)))
  dy=np.arange(440,620);xx,yy=np.meshgrid(dx,dy)
  sx=body0+(xx-gx[0])/(gx[-1]-gx[0])*(body1-body0)
  # Bind only the lid body. Outside its corners keep the source wing/fan's
  # own rise relative to the corner; remapping every wing column to the lid
  # would flatten a deliberate pointed wing into a thick strip.
  contact=np.interp(xx,gx,gy)
  source_contact=np.interp(np.clip(sx,body0,body1),xcols,root)
  sy=source_contact+(yy-contact)/vertical
  # Premultiplied bilinear sampling prevents pale transparent-edge halos.
  ix=np.floor(sx).astype(int);iy=np.floor(sy).astype(int);fx=sx-ix;fy=sy-iy
  accum=np.zeros((*sx.shape,4),float)
  for ox,oy,weight in [(0,0,(1-fx)*(1-fy)),(1,0,fx*(1-fy)),(0,1,(1-fx)*fy),(1,1,fx*fy)]:
   vx=ix+ox;vy=iy+oy;inside=(vx>=x0)&(vx<x1)&(vy>=0)&(vy<1280)
   sample=a[np.clip(vy,0,1279),np.clip(vx,0,1023)].astype(float)/255;sample[:,:,:3]*=sample[:,:,3,None];accum+=sample*(weight*inside)[:,:,None]
  # Do not let cosmetic pigment cross the lid and flatten the visible eye.
  limit=-1.0 if slot=='makeup_shadow'else .75
  fade=np.clip((contact+limit-yy+1.0)/2.,0,1);accum*=fade[:,:,None]
  rgb=accum[:,:,:3]/np.maximum(accum[:,:,3,None],1e-9);rgba=np.concatenate([rgb,accum[:,:,3,None]],axis=2)
  out[dy[0]:dy[-1]+1,dx[0]:dx[-1]+1]=np.clip(rgba*255,0,255).astype('uint8')
  details.append({'side':side,'source_body_x':[body0,body1],'target_eye_x':[int(gx[0]),int(gx[-1])],'source_contact':'per-column alpha>12 lower pigment envelope within lid body; fixed corner reference outside to preserve authored wings','vertical_source_scale':vertical,'target':'measured painted upper-lid inner edge','below_contact_limit':limit})
 return Image.fromarray(out),details
def main():
 before=snapshot();old=HERE.parent/'b3g-facial-options';c=p.read(old/'catalog.json');original={x['id']:x for x in c['parts']};geometry=p.read(HERE/'eye_geometry.json')['eyes']
 p.io.ASSET=ASSET;p.io.PREP=p.ROOT/'.tools/art-work/v3/b3h';p.io.FILES={};p.io.COMMANDS=[]
 common=Path(subprocess.check_output(['git','rev-parse','--path-format=absolute','--git-common-dir'],cwd=p.ROOT,text=True).strip());p.io.GODOT=common.parent/'.tools/godot/Godot_v4.5.2-stable_win64_console.exe'
 records=[];added=[]
 for slot,id,order,lo,hi,vertical in STYLES:
  source_layer=original[slot+'_100_b3g']['layers'][0];source=Image.open(p.path(source_layer['art'])).convert('RGBA');variants={}
  for eye,g in geometry.items():
   im,details=fit_source(source,g,slot,lo,hi,vertical);l=p.layer(im,slot,id+'__'+eye,order,slot,prompt='b3g_cosmetics');variants[eye]=l['art']
   p.io.FILES[l['art']]['version']='b3h-eye-specific-fit-v1';p.io.FILES[l['art']]['source']='B3g generated pigment; nonlinear source-contact/painted-lid map; no eye pixels changed'
   records.append({'style':id,'eye':eye,'source':source_layer['art'],'source_sha256':sha(p.path(source_layer['art'])),'output':l['art'],'sides':details})
  layer=copy.deepcopy(l);layer.update(art=variants['eyes_almond_larger_exp'],eye_variants=variants,opacity_control=slot)
  part={'id':id,'name':slot.replace('_',' ').title()+' / eye-specific fit','slot':slot,'frame_version':1,'starter':True,'entitlement':'','compatible_bases':p.BASES,'excludes':[],'requires_anchors':[],'layers':[layer]};c['parts'].append(part);added.append(part)
 # Keep historic definitions and decks intact. New review controls are isolated.
 off=copy.deepcopy(p.read(old/'catalog.json')['makeup_looks'][0]['appearance'])
 def appearance(base,eye,strength,only=None):
  a=copy.deepcopy(off);a['base']=base;a['parts']['eyes']=eye;a['cosmetic_intensity']={}
  if strength:
   for part in added:
    if only is None or part['slot']==only:a['parts'][part['slot']]=part['id'];a['cosmetic_intensity'][part['slot']]=strength
  return a
 eyes=list(geometry);strengths=[0,.25,.55,1.]
 c['alignment_looks']=[{'name':base+'/'+eye+'/'+str(strength),'appearance':appearance(base,eye,strength)}for base in p.BASES for eye in eyes for strength in strengths]
 c['single_layer_looks']=[{'name':eye+'/'+part['slot'],'appearance':appearance(p.BASES[0],eye,1.,part['slot'])}for eye in eyes for part in added]
 c['review_looks']=[{'name':eye+'/'+str(strength),'appearance':appearance(p.BASES[0],eye,strength)}for eye in eyes for strength in strengths]
 c['manifest']=p.res(HERE/'manifest.json');c['provenance']='b3h-eye-specific-cosmetic-proof'
 old_manifest=p.read(old/'manifest.json')['files'];entries=copy.deepcopy(old_manifest)
 for file,e in p.io.FILES.items():e['parts']=[x['id']for x in added if file in x['layers'][0]['eye_variants'].values()];entries.append(copy.deepcopy(e))
 p.dump(HERE/'catalog.json',c);p.dump(HERE/'manifest.json',{'files':entries});p.dump(HERE/'fit_recipes.json',{'method':'per-column source contact -> measured target lid; premultiplied inverse bilinear warp; original geometry untouched','records':records})
 after=snapshot();assert before==after,'Existing asset/catalogue changed';p.dump(HERE/'preservation.json',{'passed':True,'files':len(before),'sha256':before})
 print('B3h phase1:',len(geometry),'eye geometries,',len(records),'registered cosmetic masks;',len(c['alignment_looks']),'eye/base/intensity cases;',len(before),'existing files preserved')
if __name__=='__main__':main()
