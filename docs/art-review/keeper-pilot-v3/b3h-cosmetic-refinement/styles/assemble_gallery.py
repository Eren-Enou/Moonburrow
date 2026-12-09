"""Label actual compositor outputs; never retouch or select away weak cases."""
from pathlib import Path
import importlib.util,html
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('b',HERE/'build_styles.py');b=importlib.util.module_from_spec(spec);spec.loader.exec_module(b)
p=b.p;Image=p.Image
from PIL import ImageDraw,ImageFont
def font(n):return ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',n)
def tiles(name,columns=None):
 proof=p.read(HERE/(name+'.png.proof.json'));w,h=proof['cell'];cols=columns or (4 if name!='proportions' else 3)
 im=Image.open(HERE/(name+'.png')).convert('RGB')
 return[im.crop((12+i%cols*(w+12),12+i//cols*(h+12),12+i%cols*(w+12)+w,12+i//cols*(h+12)+h))for i in range(proof['count'])]
def table(cards,path,cols,rows,title,note):
 w,h=cards[0].size;left=230;top=125;gapx=14;gapy=42
 out=Image.new('RGB',(left+len(cols)*(w+gapx)+16,top+len(rows)*(h+gapy)),'#211a29');d=ImageDraw.Draw(out)
 d.text((20,10),title,font=font(28),fill='#f2e5ee');d.text((20,53),note,font=font(18),fill='#cbb8d2')
 for col,name in enumerate(cols):d.text((left+col*(w+gapx),90),name,font=font(20),fill='#f2e5ee')
 for row,name in enumerate(rows):
  y=top+row*(h+gapy);d.text((12,y+12),name,font=font(18),fill='#dfc5e5')
  for col in range(len(cols)):out.paste(cards[row*len(cols)+col],(left+col*(w+gapx),y))
 out.save(path)
def main():
 c=p.read(HERE/'catalog.json');eyes=list(p.read(HERE.parent/'eye_geometry.json')['eyes']);links=[]
 for kind in ['liner','shadow','lashes']:
  for style in c['cosmetics'][kind]['styles']:
   name=style['id'];target=name+'-large.png'
   table(tiles(name),HERE/target,['Off','Light .35','Medium .65','Full 1.0'],eyes,style['name']+' — all supported eye geometries','Actual 604×240 source-pixel crops. Same paint and geometry per row; no beauty filtering.')
   links.append((style['name'],target))
 on=tiles('curated-faces');off=tiles('curated-off-faces')
 table(off+on,HERE/'curated-comparison.png',[x['name']for x in c['curated_looks']],['Makeup off','Selected cosmetics'],'B3h — intentional modular appearances','Actual 534×470 facial crops. Original head/hair/clothes remain unchanged; skin-aware treatment is review-only.')
 table(tiles('unfiltered-faces'),HERE/'unfiltered-large.png',['Draw 1 of row','Draw 2 of row','Draw 3 of row','Draw 4 of row'],['Seed / '+str(1+4*i).zfill(2)+'–'+str(4+4*i).zfill(2)for i in range(6)],'B3h — 24 unfiltered valid random combinations','Seed 20261209. Every generated appearance shown in order, including awkward styling or weak legacy combinations.')
 palette=tiles('palette-faces');palette=[palette[base*6+skin]for skin in range(6)for base in range(4)]
 table(palette,HERE/'palette-large.png',['Oval','Rounded','Heart','Tapered'],['Porcelain','Olive','Deep','Moon blue','Lilac','Moss'],'B3h — six complexions on four preserved heads','Same gothic cosmetic selection. Every original case retained; layout grouped by skin for comparison.')
 table(tiles('proportions'),HERE/'proportions-large.png',['Current','Balanced','Larger (preferred)'],p.BASES,'Preserved proportion options','Original part/color recipes, no additional makeup or adaptive treatment; extra dormant palette channels are schema scaffolding only.')
 table(tiles('pigment-intensity'),HERE/'pigment-large.png',['Off','Light .35','Medium .65','Full 1.0'],['Lip / natural rose','Lip / warm nude','Lip / dark plum','Lip / teal','Blush / porcelain','Blush / olive','Blush / deep','Blush / blue','Blush / lilac','Blush / moss'],'Independent pigment and amount','Lip pigment reuses each mouth’s own paint/coverage. Blush remains independently selected and colored.')
 lip_cards=[im.crop((105,310,429,450))for im in tiles('lip-mask-study',2)]
 table(lip_cards,HERE/'lip-coverage-large.png',['Original source coverage','Refined cosmetic mask'],['Smile','Fuller smile','Fuller calm'],'Dark lipstick — inherited crease gaps','Actual 324×140 source-pixel lip crops. Original mouths unchanged; only the added cosmetic coverage differs.')
 # Literal target dimensions derived in MOBILE_SIZE_REFERENCE.md, not measured
 # on Android. Use imported Texture2D input captures, no geometry warping.
 mobile=[]
 for i,look in enumerate(c['curated_looks']):
  source=Image.open(HERE/'curated-imported-individual'/(str(i+1).zfill(2)+'.png')).convert('RGBA')
  image=source.resize((188,235),Image.Resampling.LANCZOS);file=HERE/('mobile-'+look['name'].lower()+'.png');image.save(file);mobile.append(image)
  source.resize((128,160),Image.Resampling.LANCZOS).save(HERE/('thumb-'+look['name'].lower()+'.png'))
  source.resize((84,105),Image.Resampling.LANCZOS).save(HERE/('frame-'+look['name'].lower()+'.png'))
 table(mobile,HERE/'mobile-overview.png',[x['name']for x in c['curated_looks']],['Imported-input CPU'],'Nominal editor display size — 188×235px each','Actual pixels, no enlargement. Derived target, not a screenshot or phone readability verdict.')
 body='<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>B3h cosmetic compatibility review</title><style>body{background:#211a29;color:#f2e5ee;font:18px system-ui;margin:30px auto;padding:0 24px;max-width:1800px}a{color:#dfb7ed}img.deck{max-width:100%;height:auto}img.mobile{width:188px;height:235px}section{margin:50px 0}h1,h2{font-weight:500}</style><h1>B3h — adult painterly cosmetics / review candidate</h1><p>No production-final approval or app integration. <a href="../REPORT.md">Assessment and evidence</a> · <a href="../DEVELOPER_BRIEF.md">Full brief</a> · <a href="catalog.json">Every exact appearance</a> · <a href="random-recipe.json">Random inventory and seed</a></p>'
 body+='<section><h2>Literal mobile target</h2><p>188×235 image pixels per portrait. Browser zoom/display scaling may vary. Desktop imported-input CPU preview; Android is unverified.</p>'
 for look in c['curated_looks']:
  name=look['name'].lower();body+=f'<a href="curated-imported-individual/{c["curated_looks"].index(look)+1:02d}.png"><img class="mobile" src="mobile-{name}.png" alt="{name}"></a>'
 body+='</section>'
 for name,file in [('Intentional gallery / makeup off versus on','curated-comparison.png'),*links,('All 24 random appearances / no exclusions','unfiltered-large.png'),('All natural/fantasy skin cases','palette-large.png'),('Independent lip pigment / blush amount','pigment-large.png'),('Legacy lipstick coverage refinement','lip-coverage-large.png'),('Preserved proportion choices','proportions-large.png')]:
  body+=f'<section><h2>{html.escape(name)}</h2><p><a href="{file}">Open native-size image</a></p><a href="{file}"><img class="deck" loading="lazy" src="{file}" alt="{html.escape(name)}"></a></section>'
 body+='<p><a href="../polish/index.html">Earlier full nose/lip/skin comparisons</a> · <a href="source-receipts.json">Exact image generation prompts</a> · <a href="fit-recipes.json">Per-eye registration</a> · <a href="audit.json">Numerical audit</a> · <a href="checks.json">Actual capture/test evidence</a></p>'
 (HERE/'index.html').write_text(body,encoding='utf-8')
 for name in ['palette-large','unfiltered-large','curated-comparison']:
  overview=Image.open(HERE/(name+'.png'));overview.thumbnail((1300,1800),Image.Resampling.LANCZOS);overview.save(HERE/(name+'-overview.png'))
 p.dump(HERE/'gallery-evidence.json',{'scope':'Labels/layout only; original compositor tiles retained without retouch or rejection','source_review_count':252,'random_count':24,'random_seed':20261209,'literal_mobile_dimensions':[188,235],'literal_mobile_input':'curated-imported-individual/*.png from Texture2D.get_image CPU review','files':{x.name:p.io.sha(x)for x in HERE.glob('*-large.png')}})
 print('B3H gallery: all style/eye/intensity, palette and 24 random tiles retained; literal 188x235 targets written')
if __name__=='__main__':main()
