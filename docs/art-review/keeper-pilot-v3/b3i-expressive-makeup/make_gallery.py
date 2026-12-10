"""Label actual compositor captures. No portrait retouching or beauty filtering."""
from pathlib import Path
import importlib.util,html,textwrap
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('b',HERE/'build_pass.py');b=importlib.util.module_from_spec(spec);spec.loader.exec_module(b)
p=b.p;Image=p.Image;np=p.np
from PIL import ImageDraw,ImageFont
def font(n):return ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',n)
def tiles(name,cols):
 im=Image.open(HERE/(name+'.png')).convert('RGB');proof=p.read(HERE/(name+'.png.proof.json'));w,h=proof['cell']
 return[im.crop((12+(i%cols)*(w+12),12+(i//cols)*(h+12),12+(i%cols)*(w+12)+w,12+(i//cols)*(h+12)+h))for i in range(proof['count'])]
def table(cards,file,columns,rows,title,note):
 w,h=cards[0].size;left=290;top=130;gx=14;gy=42
 out=Image.new('RGB',(left+len(columns)*(w+gx)+16,top+len(rows)*(h+gy)),'#211a29');d=ImageDraw.Draw(out)
 d.text((18,10),title,font=font(26),fill='#f0e1ed');d.text((18,52),note,font=font(17),fill='#ceb9d3')
 for i,col in enumerate(columns):d.text((left+i*(w+gx),92),col,font=font(19),fill='#f0e1ed')
 for row,name in enumerate(rows):
  y=top+row*(h+gy);d.multiline_text((12,y+12),'\n'.join(textwrap.wrap(name,29)),font=font(18),fill='#dec1e7',spacing=5)
  for col in range(len(columns)):out.paste(cards[row*len(columns)+col],(left+col*(w+gx),y))
 out.save(HERE/file)
 overview=out.copy();overview.thumbnail((1350,1700),Image.Resampling.LANCZOS);overview.save(HERE/(Path(file).stem+'-overview.png'))
def main():
 c=p.read(HERE/'catalog.json');lib=p.read(HERE/'cosmetics-library.json')['cosmetics'];eyes=list(p.read(HERE.parent/'b3h-cosmetic-refinement/eye_geometry.json')['eyes']);links=[]
 for kind in ['liner','shadow','lashes']:
  for s in lib[kind]['styles']:
   name=s['id'];file=name+'-large.png'
   table(tiles(name,4),file,['Off','Light .35','Medium .65','Full 1.0'],eyes,s['name']+' — every supported eye','Actual 604×240source-pixel crops. Original head/eye/hair paintings unchanged; only cosmetic contributions vary.')
   links.append((s['name'],file))
 cards=tiles('before-after',3);row_names=[x['name'].rsplit('/',1)[0]for x in c['comparison_looks'][::3]]
 table(cards,'before-after-large.png',['Makeup off','B3h before','B3i after'],row_names,'Four dramatic treatments — before and after','Same source features/palette/amount1. All Larger, taller-round and taller-relaxed cases shown.')
 key=[card for row in range(12)if row%3==0 for card in cards[row*3:row*3+3]]
 table(key,'dramatic-comparison.png',['Makeup off','B3h before','B3i after'],[s[2]for s in b.DESIGNS],'B3i — bounded expressive refinement','Preferred Larger eye. Full-strength comparison, unchanged facial proportions and paint.')
 skins=[name for name,color in p.read(HERE.parent/'b3h-cosmetic-refinement/polish/parameters.json')['skin_cases']]
 for kind in ['liner','shadow','lashes']:
  for s in lib[kind]['styles']:
   table(tiles('skin-'+s['id'],2),'skin-'+s['id']+'-large.png',['Medium .65','Full1.0'],skins,s['name']+' — complexion compatibility','Identical selected pigment on every skin; no favorable-only palette substitution.')
 for kind,cols,headers in [('liner',2,['Plum liner','Teal liner']),('shadow',2,['Plum shadow','Teal shadow']),('lashes',4,['Plum fan tint','Teal fan tint','Plum wispy tint','Teal wispy tint'])]:
  table(tiles('accents-'+kind,cols),'accents-'+kind+'-large.png',headers,eyes,'Intentional colored '+kind+' — all eyes','Amount.80. Liner is a smooth band; shadow diffuse coverage; lash tint grows from one dark attached root.')
 table(tiles('curated-faces',4),'curated-large.png',[x['name']for x in c['curated_looks']],['Current B3i'],'Four intentional existing Keepers','Same B3h character recipes; revised eye cosmetics only. No lips/noses/heads/hair/clothing repainted.')
 table(tiles('unfiltered-faces',4),'unfiltered-large.png',['First','Second','Third','Fourth'],['Draws '+str(i*4+1)+'–'+str(i*4+4)for i in range(6)],'Same24unfiltered seeded appearances','Exact B3h appearance selection/seed retained; no unattractive result excluded or substituted.')
 mobile=[];metrics=[];style_names=[]
 for i,look in enumerate(c['mobile_looks']):
  file=HERE/'mobile-imported-individual'/(str(i+1).zfill(2)+'.png');im=Image.open(file).convert('RGBA').resize((188,235),Image.Resampling.LANCZOS)
  im.save(HERE/('mobile-'+str(i+1).zfill(2)+'.png'));mobile.append(im)
 for row in range(7):
  off,before,after=[np.asarray(x.convert('RGB')).astype(int)for x in mobile[row*3:row*3+3]]
  # Whole images share every non-cosmetic input. The eye region is a source-
  # derived nominal display crop, not a device/GPU measurement or beauty score.
  box=(slice(77,122),slice(38,150));delta=np.abs(after-before)[box]
  off_delta=np.abs(after-off)[box]
  metrics.append({'style':c['mobile_looks'][row*3]['name'].split('/')[0],'changed_eye_pixels_rgb_delta_gt3':int((delta.max(axis=2)>3).sum()),'mean_eye_channel_delta':float(delta.mean()),'off_vs_after_changed_eye_pixels_rgb_delta_gt3':int((off_delta.max(axis=2)>3).sum()),'before_after_identical':bool(np.array_equal(before,after))})
  style_names.append(c['mobile_looks'][row*3]['name'].split('/')[0])
 table(mobile,'mobile-comparison.png',['Off','B3h .85','B3i .85'],style_names,'Nominal mobile target —188×235px each','Whole-frame imported-input CPU output, no enlargement. Not an Android capture or human-readability verdict.')
 p.dump(HERE/'mobile-metrics.json',{'target':[188,235],'metrics':metrics,'scope':'Desktop image differences at source-derived nominal phone size; not aesthetic/GPU/Android acceptance.'})
 body='<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>B3i expressive makeup review</title><style>body{background:#211a29;color:#f0e1ed;font:18px system-ui;max-width:1750px;margin:30px auto;padding:0 24px}a{color:#e1b8ee}img.deck{max-width:100%;height:auto}img.mobile{width:188px;height:235px}section{margin:48px 0}h1,h2{font-weight:500}</style><h1>B3i — bounded expressive eye makeup</h1><p>Review candidate; no app integration or production-final approval. <a href="REPORT.md">Assessment and evidence</a> · <a href="HANDOFF.md">Handoff / reproduction</a> · <a href="cosmetics-library.json">Existing-contract library</a> · <a href="source-receipts.json">Exact source prompts</a></p>'
 body+='<section><h2>Literal mobile-size comparison</h2><p>Off / B3h / B3i at188×235image pixels. Browser zoom/OS scaling may differ. Imported-input desktop CPU, not phone screenshots.</p>'
 for row,name in enumerate(style_names):
  body+='<h3>'+html.escape(name)+'</h3>'
  for col in range(3):body+=f'<a href="mobile-imported-individual/{row*3+col+1:02d}.png"><img class="mobile" src="mobile-{row*3+col+1:02d}.png" alt="{html.escape(name)} {col}"></a>'
 body+='</section>'
 decks=[('Dramatic source comparison','dramatic-comparison.png'),('All three eye-family comparisons','before-after-large.png'),*links,('Four intentional existing characters','curated-large.png'),('Same24unfiltered results','unfiltered-large.png')]
 decks += [('Complexion / '+s['name'],'skin-'+s['id']+'-large.png')for kind in ['liner','shadow','lashes']for s in lib[kind]['styles']]
 decks += [('Colored '+kind+' roles','accents-'+kind+'-large.png')for kind in ['liner','shadow','lashes']]
 for name,file in decks:body+=f'<section><h2>{html.escape(name)}</h2><p><a href="{file}">Open native-size image</a></p><a href="{file}"><img class="deck" loading="lazy" src="{file}" alt="{html.escape(name)}"></a></section>'
 (HERE/'index.html').write_text(body,encoding='utf-8');print('B3i gallery assembled; all cases retained;21literal mobile previews')
if __name__=='__main__':main()
