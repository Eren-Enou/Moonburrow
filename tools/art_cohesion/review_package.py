"""Offline gallery, all-outcome sheets and literal edge evidence."""
from common import *
from prepare import OUT
from html import escape
import math

def main():
 prepared=json.loads((REVIEW/'prepared-assets.json').read_text(encoding='utf-8'))['records'];edge_sheets=[];room=Image.open(SNAPSHOT/'assets/environments/burrow-painted-v2.png').convert('RGBA')
 for page in range(math.ceil(len(prepared)/8)):
  rows=prepared[page*8:(page+1)*8];s=Image.new('RGB',(1000,len(rows)*220),'#211b29');d=ImageDraw.Draw(s)
  for i,r in enumerate(rows):
   src=Image.open(ROOT/r['source']).convert('RGBA');src.thumbnail((230,190));s.paste(src,(0,i*220+22),src)
   part=Image.open(ROOT/r['output']).convert('RGBA');part.thumbnail((230,190))
   for j,bg in enumerate(['#ece7df','#17121e','room']):
    tile=room.resize((230,190))if bg=='room'else Image.new('RGBA',(230,190),bg);tile.alpha_composite(part,((230-part.width)//2,(190-part.height)//2));s.paste(tile,(250+j*250,i*220+22))
   d.text((5,i*220+3),r['asset_id']+' original / prepared-light / dark / actual room painting',fill='white')
  p=REVIEW/('edge-review-'+str(page+1).zfill(2)+'.jpg');s.save(p,quality=96,subsampling=0);edge_sheets.append(p.name)
 hexes=json.loads((REVIEW/'hex-composites.json').read_text(encoding='utf-8'))['records'];hex_sheets=[]
 for rev in [False,True]:
  rows=[r for r in hexes if r['id'].endswith('-reverse')==rev];s=Image.new('RGB',(1200,6*324),'#211b29');d=ImageDraw.Draw(s)
  for i,r in enumerate(rows):s.paste(Image.open(REVIEW/r['path']).resize((400,300)),((i%3)*400,(i//3)*324));d.text(((i%3)*400+3,(i//3)*324+302),r['id'],fill='white')
  p=REVIEW/('hex-all-'+('reversed'if rev else'normal')+'.jpg');s.save(p,quality=95,subsampling=0);hex_sheets.append(p.name)
 # Literal portrait box proof, plus mask-color close-ups for technical review.
 s=Image.new('RGB',(8*140,160),'#211b29');d=ImageDraw.Draw(s)
 portraits=[r for r in prepared if'/character/'in r['source']]
 for i,r in enumerate(portraits):
  im=Image.open(ROOT/r['output']);im.thumbnail((118,118));s.paste(im,(i*140,0),im);d.text((i*140,125),r['asset_id'],fill='white')
 save(REVIEW/'portraits-literal-118.png',s)
 def fig(path,label):return'<figure><a href="'+escape(path)+'"><img loading="lazy" src="'+escape(path)+'"></a><figcaption>'+escape(label)+'</figcaption></figure>'
 h=['<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Moonburrow art cohesion and familiar preparation</title><style>body{max-width:1280px;margin:24px auto;padding:0 16px;background:#201927;color:#efe7dd;font:16px/1.5 system-ui}a{color:#d3b8ed}img{max-width:100%;height:auto}figure{margin:24px 0}figcaption{color:#c5b3ce}details{padding:14px;border:1px solid #59465f}nav{display:flex;gap:18px;flex-wrap:wrap}</style><h1>Moonburrow: art cohesion and familiar preparation</h1><p>December13,2026. Approved originals are preserved; prepared derivatives remain review candidates. No game integration, saves, signing or phone work. All72 Velvet combinations and36 Hex static registration tests are shown without filtering.</p><nav><a href="REPORT.md">Report</a><a href="CLAUDE_HANDOFF.md">Claude handoff</a><a href="ITEM_STANDARDS.md">Item standards</a><a href="assessments.csv">Per-asset audit</a><a href="familiar-production-inventory.json">Eight familiar inventories</a><a href="integration-manifest.json">Clean candidate selection</a><a href="validation.json">Validation</a><a href="atelier-acceptance.json">Actual Atelier verdict</a></nav><h2>Velvet: all72</h2>']
 for letter in 'ABC':h.append(fig('velvet-'+letter+'-72-review.jpg','VELVET-06'+letter+' — all6 colours x4 ornaments'))
 h.append('<h2>Hex: all36 static art-registration outcomes</h2><p>These source-derived CPU arrangements are not the live animation. Art-aligned registration differs from the old placeholder scene. Reflection is below objects, and source root droplets remain intact.</p>')
 for p in hex_sheets:h.append(fig(p,p))
 h.append('<h2>Prepared-source and edge review</h2><p>The first column shows supplied source art. Other columns show genuine prepared alpha on light, dark and the actual sanctuary painting. Padding cannot recover detail already clipped in an original. Source-edge warnings remain explicit.</p>')
 h.append(fig('portraits-literal-118.png','Literal118px boxes; no Android claim'))
 for p in edge_sheets:h.append(fig(p,p))
 h.append('<h2>Atelier: actual frozen catalogue composites</h2><p>Current live vector fallback versus the reconstructed B3j playtest. All10 personal hairstyles remain available. Six old-art pieces still block final integration; current fits and brows already exist. The available-art fragment is not a complete replacement catalogue.</p>')
 for p in ['atelier-live.png','atelier-painted-playtest.png']:h.append(fig(p,p))
 if (REVIEW/'blush-correction-check.json').exists():
  h.append('<h3>Confirmed blush patch correction</h3><p>Only the documented third patch is cleared. Both cheek patches and zero-amount portraits stay exact. Separate correction candidate, not activated in the app.</p>')
  for p in ['blush-mask-before-after.png','blush-compositor-before.png','blush-compositor-after.png']:h.append(fig(p,p))
 h.append('<h2>Game-wide referenced-art sheets</h2><p>568 distinct image paths, grouped by live/shared, isolated playtest and history. Category source-size sheets may fit large boxes; separate literal sheets retain actual nominal icon sizes. Static references do not prove that every condition was reached at runtime.</p>')
 sheets=json.loads((REVIEW/'audit-sheets.json').read_text(encoding='utf-8'))['sheets']
 for r in sheets:h.append('<details><summary>'+escape(r['group']+' / '+r.get('stage','literal size'))+'</summary>'+fig(r['path'],r['path'])+'</details>')
 h.append('<h2>All full composites</h2>')
 for group in ['velvet','hex']:
  rows=json.loads((REVIEW/(group+'-composites.json')).read_text(encoding='utf-8'))['records'];h.append('<details><summary>'+group+' — every outcome</summary>')
  for r in rows:h.append(fig(r['path'],r['id']))
  h.append('</details>')
 h.append('<h2>Literal mobile-size art previews</h2><p>Open at100% for exact pixels. Not physical screenshots or actual UI layout.</p>')
 for p in sorted((REVIEW/'mobile').glob('*.png')):h.append('<details><summary>'+escape(p.name)+'</summary>'+fig('mobile/'+p.name,p.name)+'</details>')
 h.append('</html>');(REVIEW/'index.html').write_text('\n'.join(h),encoding='utf-8',newline='\n');dump(REVIEW/'review-index.json',{'edge_sheets':edge_sheets,'hex_sheets':hex_sheets,'audit_sheets':len(sheets),'mobile_previews':len(list((REVIEW/'mobile').glob('*.png'))),'scope':'All displayed outcomes preserved; no beauty filtering or phone acceptance.'});print('Review gallery, edge boards and all-outcome sheets created')

if __name__=='__main__':main()
