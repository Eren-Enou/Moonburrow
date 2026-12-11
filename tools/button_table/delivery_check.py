"""Freeze delivery fingerprints and verify local review/reference links."""
from prepare_sources import *
from html.parser import HTMLParser
class Links(HTMLParser):
 def __init__(self):super().__init__();self.links=[]
 def handle_starttag(self,tag,attrs):
  for key,value in attrs:
   if key in ['src','href']and value:self.links.append(value)
def main():
 checks=0
 def check(v,label):
  nonlocal checks
  checks+=1;assert v,label
 for file in ['validation.json','godot-import-check.json','rebuild-verification.json','source-verification.json']:check(json.loads((REVIEW/file).read_text())['passed'],file)
 r=json.loads((REVIEW/'render-manifest.json').read_text());check(r['count']==27,'27 composites')
 for name,digest in r['staged_input_sha256'].items():check(sha(ROOT/'assets/tales/button_table'/name)==digest,'frozen asset '+name)
 for case in r['records']:
  check(sha(REVIEW/case['path'])==case['sha256'],'full '+str(case['id']))
  for p in case['previews']:check(sha(REVIEW/p['path'])==p['sha256'],'preview '+p['path'])
 parser=Links();parser.feed((REVIEW/'index.html').read_text(encoding='utf-8'))
 for link in parser.links:
  if link=='delivery-audit.json':continue
  check((REVIEW/link).is_file(),'link '+link)
 godot=json.loads((REVIEW/'godot-import-check.json').read_text())
 for name,digest in godot['imports_sha256'].items():check(sha(ROOT/'assets/tales/button_table'/name)==digest,'import '+name)
 for t in godot['texture_pixel_checks']:check(t['pixels_exact'],'texture '+t['file'])
 files=[]
 for root in [SOURCE,ROOT/'assets/tales/button_table',ROOT/'tools/button_table',REVIEW]:
  files += [p for p in root.rglob('*')if p.is_file()and '__pycache__'not in p.parts and p.name!='delivery-audit.json']
 files += [ROOT/'docs/BUTTON_TABLE_ART_STATUS.md']
 fingerprints={p.relative_to(ROOT).as_posix():sha(p)for p in sorted(set(files))}
 dump(REVIEW/'delivery-audit.json',{'passed':True,'checks':checks,'files':len(fingerprints),'sha256':fingerprints,'art_approval':'pending exact-file composite review','integration':'not performed','device':'not accessed','scope':'Source/asset/component/render/import/documentation delivery fingerprint; no release acceptance.'})
 print('BUTTON DELIVERY:',checks,'checks;',len(fingerprints),'files fingerprinted')
if __name__=='__main__':main()
