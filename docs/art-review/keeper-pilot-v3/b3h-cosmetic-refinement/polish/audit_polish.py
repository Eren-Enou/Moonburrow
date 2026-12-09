"""Preservation, coverage and actual-render lip-grain evidence for Phase2."""
from pathlib import Path
import copy,hashlib,importlib.util
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('b',HERE/'build_polish.py');b=importlib.util.module_from_spec(spec);spec.loader.exec_module(b)
p=b.p;np=p.np
def sha(file):return hashlib.sha256(file.read_bytes()).hexdigest()
def main():
 c=p.read(HERE/'catalog.json');old=p.read(HERE.parent/'catalog.json');checks=[];grain=[]
 def check(ok,label):
  checks.append({'check':label,'passed':bool(ok)});assert ok,label
 legacy_bases=copy.deepcopy(c['bases'])
 for base in legacy_bases:
  for layer in base['layers']:layer.pop('adaptive_art',None)
 check(legacy_bases==old['bases'],'unchanged base identities/geometry/default layers; adaptive treatment opt-in only')
 index={x['id']:x for x in c['parts']};check(all(index[x['id']]==x for x in old['parts']),'every prior facial/other part definition unchanged')
 check(c['default_appearance']==old['default_appearance'],'default unchanged')
 check(c['preset_looks']==old['preset_looks'],'Current/Balanced/Larger twelve recipes unchanged')
 for name,digest in p.read(HERE/'preservation.json')['sha256'].items():check(sha(p.ROOT/name)==digest,'preserved '+name)
 for e in p.read(HERE/'manifest.json')['files']:
  im=p.Image.open(p.path(e['file'])).convert('RGBA');a=np.asarray(im);check(im.size==(1024,1280)and sha(p.path(e['file']))==e['sha256'],'registered source/hash '+e['file'])
  if e['channel']:
   visible=a[:,:,3]>10;rgb=a[:,:,:3][visible];check(np.all(rgb.max(axis=1)==rgb.min(axis=1)),'exact grayscale '+e['file'])
 for rec in p.read(HERE/'adaptive_base_recipes.json')['records']:
  a=np.asarray(p.Image.open(p.path(rec['source'])))[:,:,3];d=np.asarray(p.Image.open(p.path(rec['derived'])))[:,:,3]
  check(np.array_equal(a,d),'exact original head-shading coverage '+rec['base']+'/'+str(rec['order']))
 for rec in p.read(HERE/'parameters.json')['mouth_registration']:
  a=np.asarray(p.Image.open(p.path(index[rec['id']]['layers'][0]['art'])))[:,:,3];ys,xs=np.where(a>96);width=int(xs.max()-xs.min()+1)
  check(abs(width-rec['reference_core_width'])<=2,'lip core registration '+rec['id'])
 # Native-size assembled pixels: compare lower-lip interior, where gloss/grain
 # was objectionable, while holding all other appearance fields identical.
 sheet=p.Image.open(HERE/'features-keeper_bust_v1.png').convert('RGB');old_ids=['mouth_cupid_b3g','mouth_plush_b3g','mouth_asymmetric_b3g']
 for row,id in enumerate(old_ids):
  arrays=[]
  for col in [0,1]:
   tile=sheet.crop((12+col*496,12+row*442,496+col*496,442+row*442));gray=p.ImageOps.grayscale(tile);v=np.asarray(gray).astype(float)/255;soft=np.asarray(gray.filter(p.ImageFilter.GaussianBlur(1.0))).astype(float)/255;arrays.append(v-soft)
  before=np.asarray(p.Image.open(p.path(index[id]['layers'][0]['art'])))[:,:,3];new_id=id.replace('_b3g','_polished_b3h');after=np.asarray(p.Image.open(p.path(index[new_id]['layers'][0]['art'])))[:,:,3]
  yy,xx=np.mgrid[:1280,:1024];mask=(before>96)&(after>96)&(yy>=796)&(yy<=812)&(xx>=472)&(xx<=552);mask=mask[435:865,270:754]
  check(mask.sum()>100,'shared lower-lip interior '+id)
  rms=[float(np.sqrt(np.mean(a[mask]**2)))for a in arrays];grain.append({'mouth':id,'before_rms':rms[0],'after_rms':rms[1],'ratio':rms[1]/rms[0],'pixels':int(mask.sum()),'scope':'actual source-size CPU composite lower-lip interior high-frequency residual, not universal aesthetic score'})
  check(rms[1]<rms[0],'reduced assembled lip grain '+id)
 shade=index['skin_aware_planes_b3h']['layers'][0];check(shade['channel']=='skin'and shade['tint']=='ramp','local planes inherit chosen skin rather than fixed RGB pigment')
 p.dump(HERE/'audit.json',{'passed':True,'checks':checks,'lip_grain':grain,'previous_files_preserved':p.read(HERE/'preservation.json')['files'],'adaptive_base_coverages_checked':8,'scope':'source/CPU art evidence; no app/GPU/Android or artistic-final approval'})
 print('B3h polish audit:',len(checks),'checks pass; lip grain ratios',[round(x['ratio'],3)for x in grain])
if __name__=='__main__':main()
