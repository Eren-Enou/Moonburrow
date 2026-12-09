"""Label actual source/CPU composites; never hide weak valid combinations."""
from pathlib import Path
import importlib.util
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('layout',HERE.parent/'b3f-production/finish_review.py');layout=importlib.util.module_from_spec(spec);spec.loader.exec_module(layout)
p=layout.p
def main():
 c=p.read(HERE/'catalog.json')
 for file,section,cols in [('nose-comparison.png','nose_looks',4),('lip-comparison.png','lip_looks',4),('makeup-comparison.png','makeup_looks',5)]:
  looks=c[section];images=layout.cells(HERE/file,cols,256,320,len(looks));cards=[]
  for image,look in zip(images,looks):
   name=look['name'].split('/')[-1]if section!='makeup_looks'else look['name'].replace('makeup_','')
   names={'nose_soft_defined_exp':'Existing Larger nose','nose_straight_b3g':'Defined straight','nose_round_b3g':'Soft rounded','nose_sculpted_b3g':'Sculpted tapered','mouth_smile_fuller_exp':'Existing Larger lips','mouth_cupid_b3g':'Plush cupid bow','mouth_plush_b3g':'Confident full lips','mouth_asymmetric_b3g':'Asymmetric full smile'}
   cards.append((image,names.get(name,name).replace('Freckles with independent makeup','Freckles + cosmetics')))
  layout.sheet(cards,HERE/('labeled-'+file),cols,title='Moonburrow — '+section.replace('_looks','')+' study',note='Actual shared compositor. Existing heads, hair and clothing preserved. All valid comparisons shown.')
 portraits=[layout.Image.open(HERE/'portraits'/('portrait-%02d.png'%(i+1)))for i in range(6)]
 layout.sheet([(im,'Adult option '+str(i+1))for i,im in enumerate(portraits)],HERE/'adult-options.png',3,title='Romanticized adult fantasy — additive feature study',note='Larger eye direction; new noses/lips with independent overlay additions. Not final release or live UI.')
 layout.sheet([(im.crop((280,460,750,840)).resize((376,304),layout.Image.Resampling.LANCZOS),'Adult option '+str(i+1))for i,im in enumerate(portraits)],HERE/'feature-details.png',3,size=(376,304),title='Source-size facial detail',note='Crops from actual composites. Review nose planes, lip shape and cosmetic contact; no separately painted faces.')
 links=[('labeled-nose-comparison.png','All sixteen nose/base comparisons'),('labeled-lip-comparison.png','All sixteen mouth/base comparisons'),('labeled-makeup-comparison.png','All twenty off/intensity/combined/freckle tests'),('makeup-cross.png','All thirty-six eye/base/intensity tests'),('makeup-recolors.png','Eight independently recolored makeup tests'),('preserved-presets.png','All twelve Current/Balanced/Larger presets'),('random-faces.png','All twenty-four seeded feature/cosmetic draws')]
 html='<!doctype html><meta charset="utf-8"><title>Moonburrow adult facial study</title><style>body{background:#1d1822;color:#eadce8;font:17px system-ui;max-width:1300px;margin:32px auto}a{color:#dfb8e4}img{max-width:100%;height:auto}</style><h1>Romanticized adult fantasy — bounded study</h1><p>Candidate source/CPU evidence only. Existing assets and Current/Balanced/Larger are preserved.</p><p><a href="REPORT.md">Assessment and evidence</a> · <a href="MAKEUP_INTERFACE.md">Independent makeup proposal</a> · <a href="../b3f-production/index.html">Completed hairstyle/proportion checkpoint</a></p>'
 for i in range(6):html+=f'<a href="portraits/portrait-{i+1:02d}.png"><img width="400" loading="lazy" src="portraits/portrait-{i+1:02d}.png" alt="Actual option {i+1}"></a>'
 for file,label in links:html+=f'<h2>{label}</h2><a href="{file}"><img loading="lazy" src="{file}" alt="{label}"></a>'
 (HERE/'index.html').write_text(html,encoding='utf-8')
 print('B3g labeled gallery assembled without filtering')
if __name__=='__main__':main()
