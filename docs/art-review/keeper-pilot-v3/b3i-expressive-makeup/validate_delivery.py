"""Verify bounded scope, current capture artifacts and offline review links."""
from pathlib import Path
import importlib.util,re
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('b',HERE/'build_pass.py');b=importlib.util.module_from_spec(spec);spec.loader.exec_module(b)
p=b.p;checks=[]
def check(ok,label):checks.append({'requirement':label,'passed':bool(ok)})
def main():
 c=p.read(HERE/'catalog.json');library=p.read(HERE/'cosmetics-library.json')['cosmetics'];old=p.read(b.PREVIOUS/'catalog.json');cap=p.read(HERE/'checks.json');rebuild=p.read(HERE/'rebuild-verification.json');audit=p.read(HERE/'audit.json')
 for name,report in [('all-case capture',cap),('source/contact audit',audit),('repeat preparation/import flags',rebuild)]:check(report['passed']is True,name+' passes')
 check(cap['inputs_unchanged_during_run'],'capture inputs frozen')
 for file,h in cap['input_sha256'].items():check(p.io.sha(p.ROOT/file)==h,'current captured input '+file)
 for file,h in rebuild['import_metadata_sha256'].items():check(p.io.sha(p.ROOT/file)==h,'current import metadata '+file)
 for file,h in p.read(HERE/'preservation.json')['sha256'].items():check(p.io.sha(p.ROOT/file)==h,'all prior art/reviews unchanged '+file)
 for key in ['bases','parts','default_appearance','slots','hair_patterns','curated_looks','random_looks','proportion_looks']:check(c[key]==old[key],'preserved foundation/appearance '+key)
 check(set(library)==set(old['cosmetics']),'no new cosmetic categories')
 for kind in library:check([x['id']for x in library[kind]['styles']]==[x['id']for x in old['cosmetics'][kind]['styles']],'same saved style IDs / no review aliases '+kind)
 for section,count in [('style_looks',252),('comparison_looks',36),('complexion_looks',84),('accent_looks',72),('mobile_looks',21),('random_looks',24),('curated_looks',4)]:check(len(c[section])==count,'complete case section '+section)
 for kind in ['liner','shadow','lashes']:
  for style in library[kind]['styles']:
   for prefix,n in [('',36),('skin-',12)]:
    file=HERE/(prefix+style['id']+'.png');proof=p.read(Path(str(file)+'.proof.json'))
    check(file.is_file()and proof['count']==n and proof['cell']==[604,240],'actual native eye capture '+file.name)
   check((HERE/(style['id']+'-large.png')).is_file(),'labeled all-eye sheet '+style['id'])
 for i in range(21):check(p.Image.open(HERE/('mobile-'+str(i+1).zfill(2)+'.png')).size==(188,235),'literal mobile whole frame '+str(i+1))
 for file in ['before-after.png','dramatic-comparison.png','accents-liner.png','accents-shadow.png','accents-lashes.png','curated-faces.png','unfiltered-faces.png','mobile-imported.png','mobile-metrics.json','REPORT.md','HANDOFF.md','source-receipts.json','recipes.json']:
  check((HERE/file).is_file(),'review artifact '+file)
 for link in re.findall(r'(?:src|href)="([^"]+)"',(HERE/'index.html').read_text(encoding='utf-8')):check((HERE/link).is_file(),'offline gallery link '+link)
 for metric in p.read(HERE/'mobile-metrics.json')['metrics']:
  check(metric['off_vs_after_changed_eye_pixels_rgb_delta_gt3']>0,'actual mobile makeup/off pixel difference '+metric['style'])
  if metric['style']=='liner_classic_b3h':check(metric['before_after_identical'],'classic mobile baseline unchanged')
  elif metric['style']in [x[2]for x in b.DESIGNS]:check(metric['changed_eye_pixels_rgb_delta_gt3']>0,'actual mobile pixel difference '+metric['style'])
 failures=[x['requirement']for x in checks if not x['passed']]
 p.dump(HERE/'DELIVERY_AUDIT.json',{'passed':not failures,'checks':checks,'failures':failures,'scope':'Bounded complete art-review package/current resource bytes. Not artistic approval, live app validation or physical-phone/GPU acceptance.'})
 print('B3i delivery audit:',len(checks),'checks;',len(failures),'failures',failures[:8]);assert not failures
if __name__=='__main__':main()
