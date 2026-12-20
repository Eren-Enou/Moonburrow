from common import *
from html import escape as e

def main():
 old='../production-2026-12-19/'
 chunks=['''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Moonburrow · Phase III review</title><style>body{background:#191620;color:#eee4d4;margin:0;font:17px/1.6 system-ui}main{max-width:1280px;margin:auto;padding:28px}h1,h2,h3{font-family:Georgia;color:#e8d2a3}h1{font-size:42px}h2{margin-top:60px}a{color:#dfc8a3}.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(280px,1fr));gap:18px}figure{margin:12px 0;padding:12px;border:1px solid #61516c;border-radius:12px;background:#2d2635}img{display:block;width:100%;height:auto;background:repeating-conic-gradient(#292530 0 25%,#3b3543 0 50%) 0/16px 16px}figcaption{font-size:14px}nav{display:flex;flex-wrap:wrap;gap:20px}.note{padding:18px;border-left:3px solid #e8d2a3;background:#302735}.phone{max-width:363px}code{overflow-wrap:anywhere}summary{cursor:pointer;color:#e8d2a3}</style><main><h1>Moonburrow · Phase III</h1><p>Technical art review · 19 December 2026</p><p class="note">Eren’s artistic decisions are pending. Technical studies and reconstructed examples are labelled. No candidate was added to a runtime allowlist. Native application captures use isolated synthetic saves; Windows results do not establish Android acceptance.</p><p><a href="REPORT.md">Production report</a> · <a href="DECISIONS.md">Exact decisions</a> · <a href="CLAUDE_HANDOFF.md">Claude handoff</a> · <a href="KEEPER_AUDIT.md">Keeper audit</a> · <a href="VISUAL_CONSISTENCY.md">Visual audit</a> · <a href="validation.json">Validation</a></p><nav>''']
 for id in ['velvet','cinder','selene','nyx','keeper','application','morel']:chunks.append(f'<a href="#{id}">{id.title()}</a>')
 chunks.append('</nav>')
 def text(t):chunks.append(t)
 def fig(src,label,cls=''):
  text(f'<figure class="{cls}"><a href="{e(src)}"><img loading="lazy" src="{e(src)}" alt="{e(label)}"></a><figcaption>{e(label)} · click for original pixels</figcaption></figure>')
 text('<section id="velvet"><h2>Velvet · approve each ivory treatment</h2><p>Read each comparison left to right: previous ivory, corrected candidate, unchanged sage. Original source, bridge, botanical boundary and metal inspections follow. Established source silhouettes, texture, eyes and ornament anchors are retained.</p>')
 recommendations={'moth':'Recommend this ivory direction for review. The bridge fabric correction is necessary; exact mixed botanical contours remain the decision. Additional feathering is optional.', 'rose':'Recommend the protected-flower ivory candidate. Correcting fabric around the bridge is necessary; retain intentional pink embroidery. Further contour refinement is optional.', 'crescent':'Strongest candidate for acceptance: the ivory reads most clearly and keeps metallic cores. Correct the old fabric cast; further rim softening is optional.'}
 for name in recommendations:
  text(f'<h3>{name.title()}</h3><p>{recommendations[name]} No approval is inferred.</p>')
  fig(old+f'velvet/{name}-legacy-candidate-sage.png','Previous ivory / candidate ivory / unchanged sage')
  text('<div class="grid">')
  for end,label in [('original','Approved-source prepared illustration'),('bridge-inspection','Enlarged bridge: source and candidate'),('decoration-inspection','Enlarged botanical boundaries: source and candidate')]:fig(old+f'velvet/{name}-{end}.png',label)
  fig(f'decisions/velvet-{name}-metal.png','Defined metal cores: source / candidate; mixed edges need review');text('</div>')
  with_full=old+f'velvet/{name}-all24.png';fig(with_full,'All 24 combinations for this silhouette; 72 across three masks')
 text('<details><summary>All 12 ivory and ornament combinations, native and mobile</summary><div class="grid">')
 for name in recommendations:
  for ornament in ['none','pearl','amethyst','rose']:
   stem=f'{name}__ivory__{ornament}'
   fig(old+f'velvet/mobile/{stem}-363.png',stem,'phone');text(f'<p><a href="{old}velvet/native/{stem}.png">Native {stem}</a> · <a href="{old}velvet/mobile/{stem}-533.png">533px</a></p>')
 text('</div></details></section>')
 text('<section id="cinder"><h2>Cinder · hearth or shade</h2><p>Both reuse the same approved quilt, scale and contact-shadow derivative. Hearth is the stronger grounding/light match. Shade is meaningfully distinct, but its existing warm highlight is the specific artistic question. Do not recolor it without Eren’s decision. H3, resting nook and folded quilt remain intact.</p><div class="grid">')
 for side,label in [('left','By the hearth'),('right','In the shade')]:
  fig(f'../familiar-phase-ii/proofs/CINDER-quilt-{side}.png',label+' · native approved-source proposal')
  fig(f'../familiar-phase-ii/mobile/CINDER-quilt-{side}-363.png',label+' · mobile proof','phone')
 text('</div><h3>Sleeping Loaf remains separate</h3><p>The following are technical reconstructed conversation layouts with placeholder text, not application screenshots or approved narrative.</p><div class="grid">')
 for side in ['left','right']:fig(f'decisions/cinder-{side}-363.png','Separate FP1 Sleeping Loaf, gallery picture and conversation layout','phone');text(f'<p><a href="decisions/cinder-{side}-conversation.png">720px layout</a></p>')
 text('</div></section><section id="selene"><h2>Selene · separate remembered portrait</h2><p>Recommend the existing gallery, independent seated pose and existing Keeper snapshot renderer. Empty-frame route needs no canonical player painting. A selected portrait is remembered independently of future Atelier changes. These synthetic route examples are technical reconstructions.</p><div class="grid">')
 fig('../../../assets/art-prepared/familiar-phase-ii-v1/SELENE-04-v1.png','Unchanged empty gallery / establishing illustration')
 fig('../../../assets/art-prepared/familiar-phase-ii-v1/SELENE-03-FP2.png','Independent seated appreciation pose')
 for route in ['snapshot','empty']:fig(f'decisions/selene-{route}-363.png',route+' route · synthetic separate presentation','phone');text(f'<p><a href="decisions/selene-{route}-conversation.png">720px layout</a></p>')
 text('</div><p><a href="../selene-gallery-review/index.html">Existing gallery composition review</a>. Optional decorative addition remains optional; no permanent player portrait is baked into the painting.</p></section>')
 text('<section id="nyx"><h2>Nyx · one Cup exploration</h2><p>Approved NYX-02 v1 is 1586 × 992. It is distinct from the current portrait exploration Starfall. These restrained technical overlays preserve the original environment. Review Cup recognition, stroke character and mobile visibility before any Ears/Lamp treatment. My recommendation: review the default at native size and the brighter variant at 363px; the quiet variant risks being missed. The small constellation remains a study, not final artwork.</p>')
 fig('nyx/background-reference.png','Exact approved NYX-02 background, no overlay')
 text('<div class="grid">')
 for variant in ['quiet','default','accessible']:
  fig(f'nyx/cup-{variant}-363.png',variant+' luminosity · 363px','phone');text(f'<p><a href="nyx/cup-{variant}.png">Native {variant}</a> · <a href="nyx/cup-{variant}-533.png">533px</a></p>')
 text('</div><p><a href="nyx-cup.json">Layer registration, source hashes, luminosity and accessible interaction notes</a>. Transparent paths, stars and local glow are separate cropped layers with top-left offsets. Never make tiny stars mandatory touch targets.</p></section>')
 text('<section id="keeper"><h2>Keeper · actual catalogue probes</h2><p>113 synthetic recipes through the existing compositor, including 56 hair/head combinations. Preferred Larger face and all personalized hairstyles are retained. These are prepared-pixel inspections, not new source paintings. The live catalogue is distinguished from the provisional painted trial.</p><p><a href="keeper-defects.json">Severity and exact sources</a> · <a href="keeper/contracts.json">Recipe/resource/nonmutation checks</a></p>')
 for group in ['face','hair','skin-makeup']:fig(f'keeper/{group}-board.png',group+' · labelled actual catalogue samples')
 text('<details><summary>All individual probes and six missing source briefs</summary><div class="grid">')
 recipes=json.loads((OUT/'keeper/recipes.json').read_text())['looks']
 for i,r in enumerate(recipes):fig(f'keeper/portraits/{i:02}.png',f'{i:02} '+r['name'])
 text('</div>')
 for p in sorted((OUT/'astra-briefs').glob('*.md')):text(f'<p><a href="astra-briefs/{p.name}">{p.stem}</a></p>')
 text('</details><p><a href="keeper/correction-proposal.json">Existing localized blush correction</a>: reuse after review; no new face or hairstyle is requested.</p></section>')
 text('<section id="application"><h2>Native application visual baseline</h2><p>Actual Windows Godot UI, committed 81cd9aa, synthetic complete-v1 state. These are deliberately an older committed baseline. Newer Morel 7f8593e is independently validated in the engineering section; these images do not claim to show its new narrative. Early versus settled thumbnails are intentionally retained.</p>')
 for mode in ['live','painted']:
  text(f'<details><summary>{mode}: actual native captures (720 × 1600)</summary><div class="grid">')
  for p in sorted((OUT/'application'/mode).glob('*.png')):fig(p.relative_to(OUT).as_posix(),mode+' catalogue · '+p.stem,'phone')
  text('</div></details>')
 text('</section><section id="morel"><h2>Morel · current implementation reconciliation</h2><p>The official ZIP was verified in place and Claude’s extraction matches. Latest committed 7f8593e passes all 108 habitat/phase layer selections, seven stage bindings and memory/current/cancel isolation probes, with zero startup scene errors. The earlier provisional metadata failures are resolved. All 26 paintings and the seated pose match. No sentinel repaint or duplicate preparation is needed.</p><p><a href="latest-engineering.json">Latest checkpoint</a> · <a href="latest-morel/morel-selectors.json">Exact selection checks</a> · <a href="morel-intake.json">Delivery provenance and resource comparison</a></p><div class="grid">')
 for p in sorted((OUT/'latest-morel/morel').glob('*-363.png')):fig(p.relative_to(OUT).as_posix(),'Source-check composition '+p.stem,'phone')
 text('</div></section></main></html>')
 (OUT/'index.html').write_text('\n'.join(chunks)+'\n',encoding='utf-8',newline='\n')
 print('Consolidated local gallery generated; earlier validated art reused by relative links.')

if __name__=='__main__':main()
