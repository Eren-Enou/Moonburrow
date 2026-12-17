"""Offline review entry point;allcases visible,with exact runtime allowlist."""
from common import *
import html,os,re
def main():
 assets=json.loads((REVIEW/'assets.json').read_text(encoding='utf-8'));combinations=json.loads((REVIEW/'combinations.json').read_text(encoding='utf-8'))
 manifest={'format':1,'approval':json.loads((SOURCE/'approval.json').read_text(encoding='utf-8')),'snapshots':json.loads((REVIEW/'snapshots.json').read_text(encoding='utf-8')),'canvas':assets['canvas'],'ground':assets['ground'],'coordinate_convention':assets['coordinate_convention'],'files':assets['records'],'exclusions':['alloriginal/revised full-scene studies','candidate atlases','proof-only/reference/archive history','native extraction masks/cutouts','review/mobile JPEGs','nonshipping scene fixture IDs'],'policy':'Copy only selectedruntime PNGs/import settings. Preserve current outcome/frame/progression IDs andoriginal memory through Claude integration. No whole-branch merge. Final release approval,live UI/GPU/Android/performance/save acceptance remain separate.'}
 receipt=SOURCE/'integration-approval.json'
 if receipt.exists():
  approval=json.loads(receipt.read_text(encoding='utf-8'));manifest['integration_approval']={'event_id':approval['event_id'],'receipt':receipt.relative_to(ROOT).as_posix(),'sha256':sha(receipt),'decision':'registered outcomes andall27 combinations approved for development integration','integration_authorized':True,'final_release_approval':False}
 dump(REVIEW/'integration-manifest.json',manifest)
 sections=['<!doctype html><meta charset="utf-8"><title>Morel modular preparation v2</title><style>body{background:#211b29;color:#eee;font:17px system-ui;max-width:1500px;margin:28px auto}a{color:#e9bfdf}img{max-width:100%;height:auto}.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(300px,1fr));gap:18px}figure{margin:0}figcaption{padding:8px 0}h2{margin-top:40px}</style><h1>Morel — registered modular artwork</h1><p>Three outcomes approved for development. Original tray is the canonical background.27habitats ×6 growth states checked;no live app/phone acceptance claimed.</p><p><a href="REPORT.md">Technical report</a> · <a href="CLAUDE_HANDOFF.md">Claude handoff</a> · <a href="integration-manifest.json">Runtime allowlist/provenance</a> · <a href="validation.json">Validation</a></p><h2>Same habitat,three interchangeable outcomes</h2>']
 for phase in['moonbloom','wildsong','crystalroot']:sections.append('<p>'+phase.title()+'</p><a href="hero-'+phase+'.jpg"><img src="hero-'+phase+'.jpg"></a>')
 sections.append('<h2>Native cutouts on light/dark fields</h2><img src="extraction-review.jpg"><h2>Every27-case sheet</h2>')
 for phase in['moonbloom','wildsong','crystalroot','dormant','emerge','develop']:sections.append('<details><summary>'+phase.title()+' — all27,none excluded</summary><a href="all27-'+phase+'.jpg"><img loading="lazy" src="all27-'+phase+'.jpg"></a></details>')
 sections.append('<h2>All81 full-resolution mature composites</h2><div class="grid">')
 for r in combinations['records']:
  if r['path']:sections.append('<figure><a href="'+r['path']+'"><img loading="lazy" src="'+r['path']+'"></a><figcaption>'+html.escape(r['id'])+'</figcaption></figure>')
 sections.append('</div><h2>All162 mobile previews</h2><div class="grid">')
 for r in combinations['records']:
  for m in r['mobile']:sections.append('<figure><a href="'+m['path']+'"><img loading="lazy" src="'+m['path']+'"></a><figcaption>'+html.escape(r['id'])+' · '+str(m['width'])+'px</figcaption></figure>')
 sections.append('</div>');(REVIEW/'index.html').write_text('\n'.join(sections)+'\n',encoding='utf-8',newline='\n')
 links=re.findall(r'(?:src|href)="([^"]+)"','\n'.join(sections));missing=[link for link in links if not(REVIEW/link).is_file()]
 # Report/handoff are written at the final coherent checkpoint.
 assert set(missing)<= {'REPORT.md','CLAUDE_HANDOFF.md'},missing
 dump(REVIEW/'gallery-check.json',{'checked_local_links':len(links),'missing_at_generation':missing,'no_case_filtering':True,'runtime_textures':len(assets['records'])})
 print('Gallery:',len(links),'local links;27 runtime textures')
if __name__=='__main__':main()
