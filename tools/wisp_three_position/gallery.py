"""Offline inspection page andselective runtime resource manifest."""
from common import *
import re
def main():
 assets=json.loads((REVIEW/'assets.json').read_text(encoding='utf-8'));records=json.loads((REVIEW/'composites.json').read_text(encoding='utf-8'))['records']
 manifest={'format':1,'approval':json.loads((SOURCE/'approval.json').read_text(encoding='utf-8')),'snapshots':json.loads((REVIEW/'snapshots.json').read_text(encoding='utf-8')),'canvas':assets['canvas'],'positions':assets['positions'],'coordinate_convention':assets['coordinate_convention'],'files':assets['records'],'exclusions':['original full-size source paintings','generated native effect source','native FP3 cleanup source','technical masks/combined-display reference','review/mobile/detail/contact-sheet images','nonshipping scene fixture IDs'],'policy':'Select only5runtime PNGs/import settings. Existing H5 master remains integrated;FP2 preserved. Do not merge wholebranch orreplace the original Moonwater painting witha flattened composite. No new narrative,outcome rules,save IDs orwater shader supplied.'}
 dump(REVIEW/'integration-manifest.json',manifest)
 parts=['<!doctype html><meta charset="utf-8"><title>Wisp three-position artwork</title><style>body{background:#211b29;color:#eee;font:17px system-ui;max-width:1280px;margin:25px auto}img{max-width:100%;height:auto}a{color:#e8bedc}</style><h1>Wisp — approved three-position preparation</h1><p>Approved reflection/glow reused at the same scale/contact. Original Moonwater,FP2 andcurrent H5 master preserved. Static host evidence,not app/Android acceptance.</p><p><a href="REPORT.md">Report</a> · <a href="CLAUDE_HANDOFF.md">Claude handoff</a> · <a href="integration-manifest.json">Runtime allowlist</a> · <a href="validation.json">Validation</a></p>']
 for r in records:
  parts.append('<h2>'+r['id'].title()+'</h2><a href="'+r['file']+'"><img src="'+r['file']+'"></a><details><summary>Enlarged inspection crop</summary><img src="'+r['detail']+'"></details>')
  for m in r['mobile']:parts.append('<details><summary>'+str(m['width'])+'px nominal preview</summary><img src="'+m['path']+'"></details>')
 parts.append('<h2>FP3 story pose — light/dark inspection</h2><img src="fp3-light-dark.png">');text='\n'.join(parts)+'\n';(REVIEW/'index.html').write_text(text,encoding='utf-8',newline='\n')
 links=re.findall(r'(?:src|href)="([^"]+)"',text);missing=[p for p in links if not(REVIEW/p).is_file()];assert set(missing)<={'REPORT.md','CLAUDE_HANDOFF.md'},missing;dump(REVIEW/'gallery-check.json',{'local_links_checked':len(links),'missing':missing,'positions':3,'runtime_resources':5});print('Wisp gallery:',len(links),'local links')
if __name__=='__main__':main()
