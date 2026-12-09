"""Source preservation, registered-contact and complete-variant evidence."""
from pathlib import Path
import hashlib,importlib.util
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('p',HERE/'build_fit.py');b=importlib.util.module_from_spec(spec);spec.loader.exec_module(b)
p=b.p;np=p.np
def sha(file):return hashlib.sha256(file.read_bytes()).hexdigest()
def main():
 c=p.read(HERE/'catalog.json');old=p.read(HERE.parent/'b3g-facial-options/catalog.json');geometry=p.read(HERE/'eye_geometry.json')['eyes'];checks=[];metrics=[]
 def check(value,label):
  checks.append({'check':label,'passed':bool(value)});assert value,label
 check(c['bases']==old['bases'],'unchanged bases/anchors/layers')
 parts={x['id']:x for x in c['parts']};check(all(parts[x['id']]==x for x in old['parts']),'every existing part definition preserved')
 for name,digest in p.read(HERE/'preservation.json')['sha256'].items():check(sha(p.ROOT/name)==digest,'preserved '+name)
 for e in p.read(HERE/'manifest.json')['files']:
  im=p.Image.open(p.path(e['file'])).convert('RGBA');a=np.asarray(im);check(im.size==(1024,1280)and sha(p.path(e['file']))==e['sha256'],'source frame/hash '+e['file'])
  if e['channel']:
   rgb=a[:,:,:3][a[:,:,3]>10];check(np.all(rgb.max(axis=1)==rgb.min(axis=1)),'grayscale '+e['file'])
 for part in c['parts']:
  for layer in part['layers']:
   if 'eye_variants'not in layer:continue
   check(set(layer['eye_variants'])==set(geometry),'all supported eye geometries '+part['id'])
   for eye,path in layer['eye_variants'].items():
    a=np.asarray(p.Image.open(p.path(path)).convert('RGBA'))[:,:,3]
    for side,g in enumerate(geometry[eye]):
     xx=np.array(g['x']);upper=np.array(g['upper']);opening=np.array(g['opening_upper']);lower=np.array(g['lower']);n=len(xx);trim=max(3,int(n*.07));deep=0;roots=[];covered=0
     for j in range(trim,n-trim):
      x=xx[j];visible=np.where(a[:,x]>12)[0]
      if len(visible):
       roots.append(float(visible.max()-upper[j]));covered+=1
      start=max(0,int(np.ceil(opening[j]+3)));end=min(1280,int(np.floor(lower[j]-2)))
      if end>=start:deep+=int(np.count_nonzero(a[start:end+1,x]>12))
     metrics.append({'part':part['id'],'eye':eye,'side':side,'deep_opening_pixels':deep,'body_columns':n-2*trim,'covered_columns':covered,'root_offsets':[min(roots),max(roots)]if roots else[]})
     check(deep==0,'no deep eye-opening intrusion '+part['id']+'/'+eye+'/'+str(side))
     if layer['opacity_control']!='makeup_shadow':check(covered/(n-2*trim)>.90 and max(abs(x)for x in roots)<4.,'attached pigment contact '+part['id']+'/'+eye+'/'+str(side))
 p.dump(HERE/'fit-audit.json',{'passed':True,'checks':checks,'metrics':metrics,'variant_textures':sum(len(l.get('eye_variants',{}))for part in c['parts']for l in part['layers']),'scope':'source/contact evidence; visual deck required separately; no artistic/live/GPU acceptance'})
 print('B3h fit audit:',len(checks),'checks pass;',len(metrics),'paired style/geometry contacts')
if __name__=='__main__':main()
