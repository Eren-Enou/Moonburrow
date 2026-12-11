"""Offline review index; every composite and all nominal sizes are retained."""
from prepare_sources import *
import html
def main():
 data=json.loads((REVIEW/'render-manifest.json').read_text());validation=json.loads((REVIEW/'validation.json').read_text())
 assert validation['passed']and len(data['records'])==27
 page='''<!doctype html><meta charset="utf-8"><title>Button — technical artwork review</title>
<style>body{margin:30px auto;padding:20px;max-width:1650px;background:#211a29;color:#eee2d9;font:17px system-ui}a{color:#dfc4ec}p{max-width:1050px;line-height:1.5}img{max-width:100%;height:auto}section{margin:45px 0}.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(340px,1fr));gap:20px}.card{background:#302538;padding:10px}.card p{font-size:14px}select,button{font:inherit;padding:6px;background:#453249;color:#f5e6da;margin:6px}.asset{background:repeating-conic-gradient(#777 0% 25%,#999 0% 50%) 0/20px 20px}table{border-collapse:collapse}td,th{text-align:left;padding:8px;border-bottom:1px solid #654f69}</style>
<h1>Button — A Place at the Table</h1><p>December11,2026. Ten modular artwork candidates prepared from supplied paintings. Revised bare table governs geometry; V4 guides appearance. Technical preparation is complete for artistic review; no live integration or Android acceptance. All27 valid combinations are included.</p>
<p><a href="REPORT.md">Detailed report and limitations</a> · <a href="CLAUDE_HANDOFF.md">Claude handoff</a> · <a href="asset-manifest.json">Asset fingerprints</a> · <a href="validation.json">Asset/spatial checks</a> · <a href="godot-import-check.json">Godot readback/composites</a> · <a href="rebuild-verification.json">Repeat preparation</a> · <a href="delivery-audit.json">Delivery audit</a></p>
<p>Review the cloth plane/drape warp, approximate translucent glass and reconstructed shadow/light components. No object is regenerated. A tiny source-stem seam repair is documented. No optional treats or tea-fill layers are included. Preview sizes are desktop nominal canvases, not phone captures.</p>
<h2>Default composition</h2><img src="default-composition.png"><h2>Interactive selection of the pre-rendered evidence</h2><p>These controls select actual completed composite files. They do not regenerate or retouch a result.</p><select id="cloth"></select><select id="tea"></select><select id="centre"></select><select id="size"><option value="full">1280×800 master composite</option><option>1067x667</option><option>800x500</option><option>533x333</option><option>363x227</option></select><p id="selection"></p><img id="chosen" src="default-composition.png">
'''
 for name in ['cloth_rose_velvet','cloth_moss_linen','cloth_midnight_blue']:
  page+='<section><h2>'+html.escape(name)+'</h2><a href="sheet-'+name+'.jpg"><img src="sheet-'+name+'.jpg"></a></section>'
 page+='<h2>All27 full composites and all108 presentation previews</h2><div class="grid">'
 for r in data['records']:
  title=f"{r['id']:02d} · {r['cloth']} / {r['tea']} / {r['centre']}"
  thumb=next(x['path']for x in r['previews']if x['dimensions']==[533,333])
  page+='<article class="card"><a href="'+r['path']+'"><img loading="lazy" src="'+thumb+'"></a><p>'+html.escape(title)+'</p><p><a href="'+r['path']+'">Full1280×800 PNG</a> · '
  page+=' · '.join('<a href="'+p['path']+'">'+'×'.join(map(str,p['dimensions']))+'</a>'for p in r['previews'])+'</p></article>'
 page+='</div><h2>Individual game layers</h2><p>The nine overlays are genuine transparent PNGs. Masks, neutral shadows and illumination are separately editable in the source package.</p><table><tr><th>File</th><th>Bytes</th><th>SHA-256</th></tr>'
 for a in validation['assets']:
  page+='<tr><td><a href="../../../assets/tales/button_table/'+a['file']+'">'+a['file']+'</a></td><td>'+str(a['bytes'])+'</td><td><small>'+a['sha256']+'</small></td></tr>'
 page+='</table>'
 for label,file in [('Centerpiece light/dark alpha inspection','centerpiece-alpha-inspection.png'),('Porcelain on neutral background','porcelain-alpha-inspection.png'),('Prepared default versus geometry/appearance authorities','authority-comparison.jpg'),('Original source collection','source-contact-sheet.jpg')]:
  page+='<section><h2>'+label+'</h2><a href="'+file+'"><img loading="lazy" src="'+file+'"></a></section>'
 page+='<h2>Retained unsuccessful studies — not final assets</h2><p>These show the initial exposed back wood, clipped porcelain/stray fabric and incomplete star/stems. Broad color masking was rejected. Final results above replace them.</p>'
 for file in ['initial-registration.png','failed-first-porcelain.png','failed-first-centers.png','failed-residual-contact-shadow.png']:page+='<details><summary>'+file+'</summary><img loading="lazy" src="'+file+'"></details>'
 page+='<script>const records='+json.dumps(data['records'])+''';for(const k of ['cloth','tea','centre']){const e=document.getElementById(k);for(const value of [...new Set(records.map(r=>r[k]))]){const o=document.createElement('option');o.value=value;o.textContent=value;e.appendChild(o)}e.onchange=show}document.getElementById('size').onchange=show;function show(){const r=records.find(r=>['cloth','tea','centre'].every(k=>r[k]===document.getElementById(k).value));const size=document.getElementById('size').value;document.getElementById('chosen').src=size==='full'?r.path:r.previews.find(p=>p.dimensions.join('x')===size).path;document.getElementById('selection').textContent='Composite '+r.id+' — '+r.cloth+' / '+r.tea+' / '+r.centre}show();</script>'''
 (REVIEW/'index.html').write_text(page,encoding='utf-8')
 print('Published complete offline review index')
if __name__=='__main__':main()
