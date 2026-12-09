"""Labeled large facial review; layouts only, actual unfiltered source tiles."""
from pathlib import Path
import importlib.util
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('p',HERE/'build_polish.py');b=importlib.util.module_from_spec(spec);spec.loader.exec_module(b)
p=b.p;Image=p.Image
from PIL import ImageDraw,ImageFont
def font(n):return ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',n)
def cells(file,cols,n):
 im=Image.open(file).convert('RGB');return[im.crop((12+(i%cols)*496,12+(i//cols)*442,496+(i%cols)*496,442+(i//cols)*442))for i in range(n)]
def table(cards,target,columns,row_names,title,note):
 out=Image.new('RGB',(200+len(columns)*500,126+len(row_names)*455),'#211a29');d=ImageDraw.Draw(out)
 d.text((20,12),title,font=font(26),fill='#efe3ed');d.text((20,52),note,font=font(17),fill='#cbb7ce')
 for col,name in enumerate(columns):d.text((200+col*500,91),name,font=font(19),fill='#efe3ed')
 for row,name in enumerate(row_names):
  y=126+row*455;d.text((18,y+190),name,font=font(19),fill='#d9b8df')
  for col in range(len(columns)):out.paste(cards[row*len(columns)+col],(200+col*500,y))
 out.save(target)
def main():
 for base in p.BASES:
  table(cells(HERE/('features-'+base+'.png'),4,12),HERE/('large-features-'+base+'.png'),['B3g original paint','Matte lips only','Nose form accents only','Cohesive + adaptive'],['Straight / cupid','Round / full','Taper / asymmetry'],'B3h — facial paint cohesion / '+base,'Actual 484×430 facial pixels. Same head geometry, eye paint, hair, clothes and selected palette within each row.')
  table(cells(HERE/('skins-'+base+'.png'),2,12),HERE/('large-skins-'+base+'.png'),['Legacy washes / no extra planes','Skin-tinted washes + local planes'],[name for name,color in b.SKINS],'B3h — natural and fantasy skin / '+base,'No additional eye makeup. Original base sources remain intact; adaptive rendering is an opt-in review treatment.')
 skin_cards=[]
 for row in range(6):
  for base in p.BASES:skin_cards.append(cells(HERE/('skins-'+base+'.png'),2,12)[row*2+1])
 table(skin_cards,HERE/'adaptive-skin-overview.png',['Oval','Rounded','Heart','Tapered'],[name for name,color in b.SKINS],'B3h — all four preserved heads, adaptive skin shading','All 24 adaptive examples shown. Full legacy/adaptive pairs remain available per head.')
 overview=Image.open(HERE/'adaptive-skin-overview.png');overview.thumbnail((1100,1600),Image.Resampling.LANCZOS);overview.save(HERE/'adaptive-skin-overview-half.png')
 html='<!doctype html><meta charset="utf-8"><title>B3h facial cohesion</title><style>body{background:#211a29;color:#efe3ed;font:17px system-ui;max-width:1600px;margin:32px auto;padding:0 20px}a{color:#e1b8ec}img{max-width:100%;height:auto}h1,h2{font-weight:500}</style><h1>B3h — facial cohesion checkpoint</h1><p>Candidate artwork, not final approval. Original files and Current/Balanced/Larger remain intact.</p><p><a href="../CHECKPOINT_02.md">Assessment / actual evidence</a> · <a href="../INTERFACE_REQUEST.md">Current app coordination</a> · <a href="parameters.json">Source preparation parameters</a> · <a href="audit.json">Preservation / grain evidence</a></p>'
 for base in p.BASES:
  html+=f'<h2>{base}</h2><a href="large-features-{base}.png"><img loading="lazy" src="large-features-{base}.png" alt="All facial comparisons for {base}"></a><a href="large-skins-{base}.png"><img loading="lazy" src="large-skins-{base}.png" alt="All skin comparisons for {base}"></a>'
 (HERE/'index.html').write_text(html,encoding='utf-8');print('Large facial/skin review assembled; all four heads and every comparison retained')
if __name__=='__main__':main()
