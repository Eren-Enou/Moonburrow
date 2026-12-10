"""Index actual compositor evidence without filtering unflattering results."""
import json,html
from pathlib import Path
HERE=Path(__file__).resolve().parent
def main():
 assert json.loads((HERE/'checks.json').read_text())['passed']
 groups=[('All 63 corrected combinations, no exclusions','corrected-overview.png'),('Preferred Larger eye: off / B3i before / B3j corrected','preferred-before-after.png'),('Original paint and old cyan / new gold contact traces','contact-diagnostics.png')]
 for style in ['liner_classic_b3h','liner_dramatic_b3h','liner_gothic_b3h','shadow_smoky_b3h','shadow_soft_b3h','lashes_wispy_b3h','lashes_dramatic_b3h']:
  groups.append((style+': nine eyes, each row OFF / BEFORE / CORRECTED','contact-'+style+'.png'))
 groups += [('Independent teal liner: before / corrected','accents-liner.png'),('Independent teal shadow: before / corrected','accents-shadow.png'),('Independent teal lashes: before / corrected','accents-lashes.png'),('Six skin palettes; unchanged recipes','complexions.png'),('Four existing complete looks','curated-faces.png'),('24 unfiltered seeded combinations; same appearances','unfiltered-faces.png'),('Imported-input whole portraits; off / before / corrected','mobile-imported.png')]
 import importlib.util
 s=importlib.util.spec_from_file_location('b',HERE/'build_correction.py');b=importlib.util.module_from_spec(s);s.loader.exec_module(b)
 from PIL import ImageDraw,ImageFont
 overview=b.Image.new('RGB',(1540,9*110+35),'#211a29');draw=ImageDraw.Draw(overview);font=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',13)
 for col,style in enumerate(['liner_classic_b3h','liner_dramatic_b3h','liner_gothic_b3h','shadow_smoky_b3h','shadow_soft_b3h','lashes_wispy_b3h','lashes_dramatic_b3h']):
  draw.text((col*220+4,8),style.replace('_b3h',''),fill='white',font=font)
  im=b.Image.open(HERE/('contact-'+style+'.png'))
  for row,eye in enumerate(json.loads((HERE/'contact_geometry.json').read_text())['eyes']):
   tile=im.crop((1244,12+row*252,1848,252+row*252)).resize((220,87),b.Image.Resampling.LANCZOS)
   overview.paste(tile,(col*220,35+row*110));draw.text((col*220+4,122+row*110),eye.replace('eyes_',''),fill='white',font=font)
 overview.save(HERE/'corrected-overview.png')
 sections=[]
 for title,file in groups:
  assert(HERE/file).exists(),file
  sections.append('<section><h2>'+html.escape(title)+'</h2><a href="'+file+'"><img loading="lazy" src="'+file+'"></a>' + ('<p><a href="'+file+'.proof.json">Capture metadata</a></p>'if(HERE/(file+'.proof.json')).exists()else'')+'</section>')
 page='''<!doctype html><meta charset="utf-8"><title>Moonburrow B3j contact correction</title><style>body{background:#211a29;color:#eee0de;font:17px system-ui;max-width:1500px;margin:30px auto;padding:20px}a{color:#dbc0ef}img{max-width:100%;height:auto}section{margin:50px 0}p{max-width:1000px}</style><h1>B3j — contact and occlusion correction</h1><p>December 9, 2026. Actual modular CPU composites, original paintings preserved. No live app, GPU or Android acceptance. Each comparison uses the same color and amount; no beauty filtering. Click images for full resolution.</p><p>Rows follow catalog order: almond, round, dreamy, liner, almond taller, round taller, dreamy taller, almond larger, round larger. Lashes/liner/shadow each remain independently selectable and tintable. Natural painted lashes remain part of the eye.</p><p><a href="REPORT.md">Assessment and evidence</a> · <a href="INTEGRATION_NOTES.md">Integration handoff</a> · <a href="source-audit.json">Source checks</a> · <a href="occlusion-checks.json">Actual occlusion checks</a> · <a href="checks.json">Frozen capture inputs</a></p>'''
 eye_order=', '.join(json.loads((HERE/'contact_geometry.json').read_text())['eyes'])
 page=page.replace('Rows follow catalog order: almond, round, dreamy, liner, almond taller, round taller, dreamy taller, almond larger, round larger.','Rows follow catalog order: '+html.escape(eye_order)+'.')
 page+=''.join(sections)
 page+='<section><h2>Retained unsuccessful contact study</h2><p>The first exterior-contact correction stopped roots too high, leaving detached tips. This is historical diagnostic evidence, not the corrected deliverable.</p><img src="study-detached-roots.png"></section>'
 (HERE/'index.html').write_text(page,encoding='utf-8')
if __name__=='__main__':main()
