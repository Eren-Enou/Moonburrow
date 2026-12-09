"""Controlled ADDITIVE proportion options from current painted components.

Existing heads/parts/files stay byte-identical. Only new candidate files/IDs
and a separate experiment catalogue are written. No live editor sliders.
"""
from pathlib import Path
import copy,hashlib,importlib.util,json,shutil,subprocess

HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('production',HERE.parent/'build_pack.py')
p=importlib.util.module_from_spec(spec);spec.loader.exec_module(p)
ROOT=p.ROOT;ASSET=ROOT/'assets/keepers/pilot-v3/proportion-experiment'
np=p.np;Image=p.Image
def res(file):return p.res(file)
def digest(file):return hashlib.sha256(file.read_bytes()).hexdigest()
def snapshot(c):
 paths=[HERE.parent/'catalog.json',HERE.parent/'manifest.json',HERE.parent/'mask_manifest.json']
 paths.extend(p.path(l['art'])for group in ['bases','parts']for item in c[group]for l in item['layers'])
 paths.extend(p.path(e['file'])for e in p.read(HERE.parent/'mask_manifest.json')['files'])
 # Include historical/current sources, logical exports and Godot resources,
 # not only active layers. Exclude only this new experiment's own subtree.
 paths.extend(x for x in (ROOT/'assets/keepers/pilot-v3').rglob('*')if x.is_file()and ASSET not in x.parents)
 return {x.relative_to(ROOT).as_posix():digest(x)for x in set(paths)}
def scale_about(im,sx,sy,cx,cy):
 return im.transform(p.SIZE,Image.Transform.AFFINE,(1/sx,0,cx-cx/sx,0,1/sy,cy-cy/sy),Image.Resampling.BICUBIC)

def main():
 original=p.read(HERE.parent/'catalog.json');before=snapshot(original);c=copy.deepcopy(original)
 p.io.ASSET=ASSET;p.io.PREP=ROOT/'.tools/art-work/v3/proportions';p.io.FILES={};p.io.COMMANDS=[]
 common=Path(subprocess.check_output(['git','rev-parse','--path-format=absolute','--git-common-dir'],cwd=ROOT,text=True).strip())
 p.io.GODOT=common.parent/'.tools/godot/Godot_v4.5.2-stable_win64_console.exe'
 old={x['id']:x for x in c['parts']};new=[];params=[]
 manifest={e['file']:e for e in p.read(HERE.parent/'manifest.json')['files']}
 def variant(source_id,id,sx=1,sy=1,alpha_gain=1):
  part=copy.deepcopy(old[source_id]);part['id']=id;part['name']=part['name']+' / proportion experiment';part['layers']=[]
  for index,l in enumerate(old[source_id]['layers']):
   im=Image.open(p.path(l['art'])).convert('RGBA')
   if part['slot']=='eyes':cx=411 if '_0_'in l['art']else 613;cy=548
   elif part['slot']=='mouth':cx,cy=512,790
   else:cx,cy=512,682
   im=scale_about(im,sx,sy,cx,cy)
   if alpha_gain!=1:
    a=np.array(im);a[:,:,3]=np.clip(a[:,:,3].astype(float)*alpha_gain,0,255).astype('uint8');im=Image.fromarray(a)
   e=manifest[l['art']]
   layer=p.layer(im,part['slot'],id+'_'+str(index),l['order'],l['channel'],e['role'],e.get('prompt_id','none'))
   p.io.FILES[layer['art']]['source']='controlled source-pixel registration/proportion preparation from '+l['art']+'; original generated painting, no head redesign'
   part['layers'].append(layer)
  new.append(part);params.append({'id':id,'source_part':source_id,'scale_xy':[sx,sy],'alpha_gain':alpha_gain,'registration':'existing iris/mouth/nose anchor fixed'})
 for id in ['eyes_almond','eyes_round','eyes_dreamy']:variant(id,id+'_taller_exp',1.04,1.14)
 variant('eyes_almond','eyes_almond_larger_exp',1.06,1.22)
 for id in ['nose_soft','nose_broad_b3']:variant(id,id+'_defined_exp',alpha_gain=1.25)
 for id in ['mouth_smile','mouth_calm']:variant(id,id+'_fuller_exp',1.10,1.12)
 dest=ASSET/'source/local_shading_original.png';dest.parent.mkdir(parents=True,exist_ok=True)
 inbox=ROOT/'.tools/art-work/v3/proportion_source.json'
 if inbox.exists():
  source_meta=p.read(inbox)
  raw=Path.home()/'.codex/generated_images/01a25276-5c27-7111-8e5f-048f4683ca19'/source_meta['file']
 else:
  # Reproduce from the committed original without requiring a generation inbox.
  source_meta={'prompt':p.read(ROOT/'docs/keeper_v3_art_prompts.json')['proportion_local_shading']}
  raw=dest
 if dest.exists()and digest(dest)!=digest(raw):raise ValueError('Version shading source instead of overwriting it')
 if raw.resolve()!=dest.resolve():shutil.copy2(raw,dest)
 prompt_file=ROOT/'docs/keeper_v3_art_prompts.json';prompts=p.read(prompt_file);prompts['proportion_local_shading']=source_meta['prompt'];p.dump(prompt_file,prompts)
 source=p.io.normalized(Image.open(dest));shade=Image.new('RGBA',p.SIZE)
 for side,cx in [(0,354),(1,670)]:
  cut=source.crop((side*512,0,(side+1)*512,1280));shade.alpha_composite(p.b.place(cut,145,(cx,655)))
 shade=p.io.masked(shade,.20)
 l=p.layer(shade,'markings','localized_planes_exp',62,role='shade',prompt='proportion_local_shading')
 new.append({'id':'localized_planes_exp','name':'Localized painted planes / experiment','slot':'markings','frame_version':1,'starter':True,'entitlement':'',
  'compatible_bases':p.BASES,'excludes':[],'requires_anchors':[],'layers':[l]})
 c['parts'].extend(new);c['manifest']=res(HERE/'manifest.json');c['provenance']='additive-proportion-experiment'
 current=copy.deepcopy(c['default_appearance']);current['parts']['rear_hair']='hair_moonwater_waves'
 def recipe(base,eye='eyes_almond',preset='current'):
  a=copy.deepcopy(current);a['base']=base;a['parts']['eyes']=eye
  if preset in ['eyes','balanced','larger']:a['parts']['eyes']=eye+'_taller_exp'
  if preset=='larger':a['parts']['eyes']='eyes_almond_larger_exp'
  if preset in ['nose','balanced','larger']:a['parts']['nose']='nose_soft_defined_exp'
  if preset in ['lips','balanced','larger']:a['parts']['mouth']='mouth_smile_fuller_exp'
  if preset in ['shade','balanced','larger']:a['parts']['markings']='localized_planes_exp'
  return a
 presets=['current','eyes','nose','lips','shade','balanced','larger']
 c['review_looks']=[{'name':base+'/'+preset,'appearance':recipe(base,preset=preset)}for base in p.BASES for preset in presets]
 c['expression_looks']=[{'name':base+'/'+eye+'/'+preset,'appearance':recipe(base,eye,preset)}for base in p.BASES for eye in ['eyes_almond','eyes_round','eyes_dreamy']for preset in ['current','balanced']]
 # These two sections remain the ORIGINAL frozen baseline recipes, untouched.
 assert c['random_looks']==original['random_looks']and c['controlled_looks']==original['controlled_looks']
 used={l['art']for group in ['bases','parts']for item in c[group]for l in item['layers']}
 entries=[copy.deepcopy(p.io.FILES[x]if x in p.io.FILES else manifest[x])for x in sorted(used)]
 for e in entries:e['parts']=[x['id']for x in c['parts']if any(l['art']==e['file']for l in x['layers'])];e['review']='candidate'
 p.dump(HERE/'catalog.json',c);p.dump(HERE/'manifest.json',{'files':entries})
 p.dump(HERE/'parameters.json',{'variants':params,'presets':presets,'new_parts':len(new),
  'head_policy':'all four heads/anchors unchanged; no baseline part replaced; current remains default',
  'shade':'new generated source, two localized145px cheek glazes at20% source alpha; existing markings slot so not stackable',
  'source_provenance':{'file':res(dest),'sha256':digest(dest),'tool':'built-in image_gen','prompt_id':'proportion_local_shading','model_seed':'not exposed'}})
 after=snapshot(original);p.dump(HERE/'preservation.json',{'passed':before==after,'checked_files':len(before),'before':before,'after':after})
 if before!=after:raise AssertionError('Production assets changed during additive experiment')
 print('Additive proportion experiment:',len(new),'new parts,',len(c['review_looks']),'single-change/combined looks,',len(c['expression_looks']),'cross-eye/base comparisons; preserved',len(before),'existing files')

if __name__=='__main__':main()
