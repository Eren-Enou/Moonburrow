"""Offline review index and measured inventory, no external resources."""
from build_foods import *
from html import escape

def main():
 render=json.loads((REVIEW/'render-manifest.json').read_text());validation=json.loads((REVIEW/'validation.json').read_text())
 generated=[]
 for p in sorted((SRC/'generated').glob('*.json')):
  r=json.loads(p.read_text());generated.append({'id':p.stem,'file':p.with_suffix('.png').relative_to(ROOT).as_posix(),'receipt':p.relative_to(ROOT).as_posix(),'sha256':r['source_sha256'],'status':r['status'],'dimensions':r['dimensions']})
 dump(REVIEW/'asset-manifest.json',{'version':1,'status':'artistic review candidates; not integrated; no final release approval','baseline':'86d16438805581b8afcb115ad69a1e86aa2dcb68','candidate_assets':validation['assets'],'generated_sources':generated,'source_ownership':'New sources generated through built-in image_gen from fictional project art and generated dish references. No private photographs/personal artwork used. No independent third-party license asserted. Existing item art retains project provenance; this pass does not relicense it. Exact prompts, tool metadata, reference names and original output hashes are in receipts; model/seed not exposed.','renders':108,'nominal_previews':sum(len(r['previews'])for r in render['records']),'production_layer_contract':'1280x800 RGBA8 sRGB straight alpha top-left full-frame order25. Optional narrative concepts1200x800 opaque RGBA. No runtime changes.'})
 def fig(src,label,width=None):return '<figure><a href="'+escape(src)+'"><img loading="lazy" src="'+escape(src)+'"'+(' width="'+str(width)+'"'if width else'')+'></a><figcaption>'+escape(label)+'</figcaption></figure>'
 h=['<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Button supporting artwork review</title><style>body{background:#201927;color:#efe7da;font:16px/1.5 system-ui;margin:24px auto;max-width:1280px;padding:0 16px}a{color:#d1b8ea}img{max-width:100%;height:auto}figure{margin:20px 0}figcaption{color:#cfc1d6}nav{display:flex;gap:18px;flex-wrap:wrap}.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(300px,1fr));gap:16px}details{padding:12px;border:1px solid #59435e}h2{margin-top:50px}</style><h1>Button: A Place at the Table — supporting art</h1><p>Review candidates, not live integration. All108 gatherings included without curation. Six treat PNGs implement four recipe choices: three foods and three automatically fitted Dreamcap cup-fill variants. Dreamcap representation approved for development; resulting pixels await review.</p><nav><a href="REPORT.md">Report</a><a href="CLAUDE_HANDOFF.md">Claude handoff</a><a href="asset-manifest.json">Inventory</a><a href="validation.json">Checks</a><a href="godot-import-check.json">Godot evidence</a></nav><h2>Identity and edge inspection</h2>']
 h+=[fig('food-identities.jpg','Existing item identity / genuinely repainted plated perspectives'),fig('food-alpha.png','Actual registered food pixels enlarged on light/dark backgrounds'),fig('tea-fill-review.png','All six actual cup mouths, before / after; source liquid registration, not new vessels')]
 h.append('<h2>All108 gatherings — twelve contact sheets</h2><p>Each sheet: porcelain rows wildflower/mismatched/celestial; centerpiece columns lantern/flowers/fallen star. Click for full sheet. No outcomes omitted.</p>')
 for key,path in render['sheets'].items():h.append(fig(path,key))
 h.append('<h2>Literal-size previews</h2><p>These are nominal desktop images, not phone screenshots. Open an image at100% for its exact size; browser scaling is not a physical readability test.</p>')
 for size in ['1067x667','800x500','533x333','363x227']:
  h.append('<details><summary>'+size+' — all four treats on all three cloths</summary>')
  for r in render['records']:
   for p in r['previews']:
    if str(p['frame'][0])+'x'+str(p['frame'][1])==size:h.append(fig(p['path'],r['recipe']+' / '+r['cloth'],p['frame'][0]))
  h.append('</details>')
 h.append('<h2>Optional narrative concepts</h2><p>1200×800 opaque candidates. No generated writing. Placement is a future application decision. Frame studies use the existing220-high picture affordance; they are not app screenshots.</p>')
 for name in ['button_recipe_page-concept-v1','button_cupboard-concept-v1']:
  h.append(fig('../../../assets/tales/button_table_supporting/'+name+'.png',name))
  h.append(fig(name+'-slot-study.jpg','Existing picture-frame fit study'))
 h.append('<h2>Original generation sources and rejected studies</h2>')
 for r in generated:h.append('<details><summary>'+escape(r['id']+' — '+r['status'])+'</summary>'+fig('../../../'+r['file'],r['id'])+'<a href="../../../'+r['receipt']+'">Exact prompt and source receipt</a></details>')
 h.append('<h2>Individual full-resolution gatherings</h2><p>JPEG presentation copies; lossless layer PNGs and pre-encoding raw RGBA fingerprints are retained separately.</p><div class="grid">')
 for r in render['records']:h.append(fig(r['path'],str(r['id']).zfill(3)+' '+r['recipe']+' / '+r['cloth']+' / '+r['tea']+' / '+r['centre']))
 h.append('</div></html>');(REVIEW/'index.html').write_text('\n'.join(h),encoding='utf-8',newline='\n');print('Gallery:108 gatherings,48 nominal previews,12 sheets,8 source studies')

if __name__=='__main__':main()
