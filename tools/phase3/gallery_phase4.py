"""Rebuild Phase III base then prepend current, offline Phase IV decisions."""
from pathlib import Path
from html import escape
from gallery import main as baseline
ROOT=Path(__file__).resolve().parents[2]
INDEX=ROOT/'docs/art-review/production-phase-iii/index.html'
def fig(path,label):
 assert (INDEX.parent/path).exists(),path
 return f'<figure><a href="{escape(path)}"><img loading="lazy" src="{escape(path)}" alt="{escape(label)}"></a><figcaption>{escape(label)}</figcaption></figure>'
def section(id,title,status,recommend,otherwise,imgs,report):
 assert (INDEX.parent/report).exists(),report
 return f'<section id="decision-{id}"><h2>{escape(title)}</h2><p><strong>{escape(status)}</strong> · {escape(recommend)}</p><p>If left alone: {escape(otherwise)} <a href="{escape(report)}">Evidence and exact request</a>.</p><div class="grid">'+''.join(fig(*x) for x in imgs)+'</div></section>'
def main():
 baseline();s=INDEX.read_text(encoding='utf-8')
 s=s.replace('href="REPORT.md"','href="../production-2026-12-19/REPORT.md"')
 s=s.replace('href="DECISIONS.md"','href="#current-decisions"')
 s=s.replace('href="validation.json"','href="../production-2026-12-19/validation.json"')
 s=s.replace('href="../selene-gallery-review/index.html"','href="../selene-gallery-review/README.md"')
 intro='<section id="current-decisions"><h2>Current decisions · 20 December</h2><p class="note">Side-by-side review proofs below are proposals unless explicitly labelled unchanged. Eren has not approved new art here. Open images at their original pixels for edge detail. Desktop and CPU previews do not establish Android acceptance.</p><nav>'+''.join(f'<a href="#decision-{x}">{x.title()}</a>' for x in ['wisp','morel','velvet','cinder','selene','nyx','atelier','application'])+'</nav></section>'
 entries=[]
 entries.append(section('wisp','Wisp · lantern visibility','Exploratory E; approved Moonwater V2 unchanged','E provides the clearest 640px lantern/glow relationship, though its visible air halo needs Eren review. Compare the current A and brighter E at centre, then inspect left/right in the report.','The already prepared three positions remain technically usable; the lantern stays quiet in the water scene.',[
 ('../wisp-light-candidates/A-current/centre-640.png','Current A · centre, 640px'),('../wisp-light-candidates/E-visible-halo/centre-640.png','Candidate E · centre, 640px')],'../wisp-light-candidates/REPORT.md'))
 entries.append(section('morel','Morel · soft moss','Existing A unchanged; B/C/D exploratory and rejected','Retain A, the approved bare foundation. B/C introduce rim artifacts; D is too faint to read. Request a painter-authored moss alternative only if Eren wants one.','The integrated garden remains complete and readable across its validated 108 states.',[
 ('../morel-moss-candidates/mature-A-bare-base-640.png','Current A · mature, 640px'),('../morel-moss-candidates/mature-B-rim-moss-base-640.png','B · rim study, rejected'),('../morel-moss-candidates/mature-D-moss-only-D-review-640.png','D · subtle patch study, rejected')],'../morel-moss-candidates/REPORT.md'))
 entries.append(section('velvet','Velvet · ivory depth','v3 material separation awaits Eren; fold test rejected','Retain runtime ivory until Eren accepts material boundaries and Astra supplies a 640×320 fold/value map. The source-luminance-only test produces too little visible depth at display size.','Ivory stays pale sage/grey and its painted cloth folds remain weak; other dyes are unaffected.',[
 ('../velvet-fold-study/moth-display-320-each.png','Moth · v3 ivory / fold test / sage / dusty rose, each 320px'),('../velvet-fold-study/rose-display-320-each.png','Rose · same comparison'),('../velvet-fold-study/crescent-display-320-each.png','Crescent · same comparison')],'../velvet-fold-study/REPORT.md'))
 entries.append(section('cinder','Cinder · quilt location','Review only; approved nook/quilt/FP1 preserved','Prefer hearth for grounding and room lighting. Shade is a distinct second choice but warm quilt highlight needs artistic judgment. Sleeping-on-quilt would need contact/occlusion painting; keep FP1 as separate conversation pose.','The story can retain its currently approved art; no quilt scene is promoted.',[
 ('../cinder-nook-study/quilt-hearth-640.png','Hearth · 640px'),('../cinder-nook-study/quilt-shade-640.png','Shade · 640px'),('../cinder-nook-study/sleeping-nook-640.png','Separate sleeping pose study · not approved')],'../cinder-nook-study/REPORT.md'))
 entries.append(section('selene','Selene · remembered Keeper in frame','Exploratory composite; saved Keeper remains customizable','Use fixed approved gallery with a live saved snapshot in the right arch. Eren decides whether one occupied/right frame with left empty is intended; keep empty route.','The gallery remains an empty painted setting and no canonical player portrait is assumed.',[
 ('../selene-frame-study/empty-480.png','Empty route · 480px'),('../selene-frame-study/snapshot-480.png','Synthetic saved-Keeper example · 480px')],'../selene-frame-study/REPORT.md'))
 entries.append(section('nyx','Nyx · touch constellation presentation','Placeholder interaction studies, no named constellation','For Claude’s isolated tap prototype use widely spaced stars-only points; waking state offers feedback. Connected-lines proof reads too geometrically for final painted art. Eren/Astra decide identity and final mark-making.','No approved constellation overlay enters gameplay; NYX-02 remains an unchanged environment.',[
 ('../nyx-presentation-study/stars-only-640.png','Stars only · 640px'),('../nyx-presentation-study/connected-640.png','Lines · 640px, not final art'),('../nyx-presentation-study/waking-3-of-5-640.png','Waking 3 of 5 · 640px')],'../nyx-presentation-study/REPORT.md'))
 entries.append(section('atelier','Keeper Atelier · complete painted catalogue','Shipping pilot-v1 unchanged; painted catalogue provisional','Painted candidate better fits the game, but six flat stand-ins still require Astra. Eren reviews the complete set before Claude switches catalogues. Existing blush correction is ready for that candidate review.','The creator continues to look flatter than the painted familiars and rooms.',[
 ('../keeper-current-audit/shipping/keeper-editor.png','Current shipping pilot-v1 editor · 720px'),('application/painted/keeper-editor.png','Provisional painted editor · 720px'),('../keeper-current-audit/crops/58-detail-3x.png','Elf ear material mismatch · enlarged')],'../keeper-current-audit/QUALITY.md'))
 entries.append(section('application','Application · post-fix presentation','Current desktop captures; Android pending','The named Velvet color sample, painted Collections treasures, and Atelier loading crescents are visibly corrected. Claude still needs to move the Home quote away from back-row faces in the eight-friend room.','Two familiar faces remain partially hidden in the current eight-friend Home capture.',[
 ('../current-screen-audit/after-f797765/home.png','Current eight-friend Home · quote covers back-row faces'),('../current-screen-audit/after-f797765/velvet_masquerade_14.png','Corrected Velvet reward sample'),('../current-screen-audit/after-f797765/keeper_editor.png','Cold thumbnails now show loading crescents')],'../current-screen-audit/AFTER_FIX_REVIEW.md'))
 block=intro+''.join(entries)+'<hr><h2>Earlier detailed review</h2>'
 needle='<section id="velvet">';assert needle in s
 s=s.replace(needle,block+needle,1)
 s=s.replace('Moonburrow · Phase III review','Moonburrow · current art decisions',1)
 INDEX.write_text(s,encoding='utf-8')
if __name__=='__main__':main()
