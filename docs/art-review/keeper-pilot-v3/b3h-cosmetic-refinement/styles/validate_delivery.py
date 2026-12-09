"""Audit the full B3h brief against completed artifacts and current inputs."""
from pathlib import Path
import importlib.util,re
HERE=Path(__file__).resolve().parent;PARENT=HERE.parent
spec=importlib.util.spec_from_file_location('b',HERE/'build_styles.py');b=importlib.util.module_from_spec(spec);spec.loader.exec_module(b)
p=b.p;checks=[]
def check(ok,label):checks.append({'requirement':label,'passed':bool(ok)})
def main():
 c=p.read(HERE/'catalog.json');capture=p.read(HERE/'checks.json');audit=p.read(HERE/'audit.json');rebuild=p.read(HERE/'rebuild-verification.json');imports=p.read(HERE/'import-verification.json')
 for label,report in [('capture',capture),('source/contact preservation',audit),('repeat preparation',rebuild),('lossless import verification',imports)]:check(report.get('passed')is True,label+' passes')
 check(capture.get('inputs_unchanged_during_run')is True,'capture inputs frozen')
 for file,digest in capture['input_sha256'].items():check(p.io.sha(p.ROOT/file)==digest,'current captured input '+file)
 for file,digest in imports['metadata_files'].items():check(p.io.sha(p.ROOT/file)==digest,'current import metadata '+file)
 check(len(c['style_looks'])==252,'all seven eye styles / nine eyes / off-low-medium-high')
 for kind,count in [('liner',3),('shadow',2),('lashes',2)]:
  check(len(c['cosmetics'][kind]['styles'])==count,'distinct bounded '+kind+' inventory')
  for style in c['cosmetics'][kind]['styles']:
   file=HERE/(style['id']+'.png');proof=p.read(Path(str(file)+'.proof.json'))
   check(proof['count']==36 and proof['cell']==[604,240],'actual large all-eye capture '+style['id'])
   check((HERE/(style['id']+'-large.png')).is_file(),'labeled native deck '+style['id'])
 check(len(c['curated_looks'])==4 and [x['name']for x in c['curated_looks']]==['Natural','Romantic','Gothic','Alternative'],'four requested intentional appearances')
 check(len(c['curated_off_looks'])==4,'corresponding makeup-off baselines')
 check(len(c['palette_looks'])==24,'six skin tones / all four heads')
 check(len(c['pigment_looks'])==40,'natural-alternative lips and blush / independent amount')
 check(len(c['proportion_looks'])==12,'all Current/Balanced/Larger recipes')
 check(len(c['random_looks'])==24 and p.read(HERE/'random-recipe.json')['valid_draws_rejected_for_beauty']==0,'24 reproducible unfiltered random draws')
 for i,look in enumerate(c['curated_looks']):
  file=HERE/('mobile-'+look['name'].lower()+'.png')
  check(p.Image.open(file).size==(188,235),'literal mobile target '+look['name'])
  check((HERE/'curated-imported-individual'/(str(i+1).zfill(2)+'.png')).is_file(),'whole imported-input portrait '+look['name'])
 for name in ['curated-faces','curated-off-faces','curated-full','curated-off-full','curated-imported','unfiltered-faces','unfiltered-full','palette-faces','proportions','pigment-intensity','lip-mask-study']:
  check((HERE/(name+'.png')).is_file()and(HERE/(name+'.png.proof.json')).is_file(),'actual render/proof '+name)
 for filename in ['REPORT.md','FACIAL_OPTIONS_INVENTORY.md','MOBILE_SIZE_REFERENCE.md','INTERFACE_REQUEST.md','ART_HANDOFF.md']:
  check((PARENT/filename).is_file(),'review documentation '+filename)
 for link in re.findall(r'(?:href|src)="([^"]+)"',(HERE/'index.html').read_text(encoding='utf-8')):
  check((HERE/link).is_file(),'offline gallery link '+link)
 check(p.read(PARENT/'fit-audit.json')['passed']and p.read(PARENT/'polish/audit.json')['passed'],'phase1/phase2 evidence retained')
 for name,digest in p.read(HERE/'preservation.json')['sha256'].items():check(p.io.sha(p.ROOT/name)==digest,'final preserved original '+name)
 # All newly generated raw sources remain present, including rejected attempts.
 for name,receipt in p.read(HERE/'source-receipts.json').items():check((b.ASSET/'source'/(name+'.png')).is_file()and bool(receipt['prompt']),'source/prompt retained '+name)
 failures=[x['requirement']for x in checks if not x['passed']]
 p.dump(PARENT/'REQUIREMENTS_AUDIT.json',{'passed':not failures,'checks':checks,'failures':failures,'brief':p.res(PARENT/'DEVELOPER_BRIEF.md'),'scope':'Complete art-review deliverable / current artifact hashes. Artistic approval, live app/GPU/Android and release acceptance remain external gates.'})
 print('B3H DELIVERY AUDIT:',len(checks),'checks;',len(failures),'failures',failures[:8]);assert not failures
if __name__=='__main__':main()
