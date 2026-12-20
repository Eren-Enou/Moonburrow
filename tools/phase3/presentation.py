from common import *

def font(size):return ImageFont.truetype(str(STAGE/'visual-application/assets/fonts/nunitosans.ttf'),size)
def panel(title):
 im=Image.new('RGBA',(720,1280),'#201c2c');d=ImageDraw.Draw(im);d.text((30,24),'TECHNICAL RECONSTRUCTION / REVIEW ONLY',font=font(19),fill='#b3a4bf');d.text((30,62),title,font=font(34),fill='#d6ba85');return im
def place(im,path,box):
 art=Image.open(path).convert('RGBA');art.thumbnail((box[2]-box[0],box[3]-box[1]),Image.Resampling.LANCZOS)
 im.alpha_composite(art,(box[0]+(box[2]-box[0]-art.width)//2,box[1]+(box[3]-box[1]-art.height)//2))

def main():
 old=ROOT/'docs/art-review/production-2026-12-19'
 for which,label in [('left','By the hearth'),('right','In the shade')]:
  im=panel('Cinder / '+label);place(im,ROOT/'assets/art-prepared/familiar-phase-ii-v1/CINDER-01-FP1.png',(195,115,525,445))
  d=ImageDraw.Draw(im);d.text((40,465),'Conversation illustration remains independent.',font=font(24),fill='#eee4d4')
  place(im,ROOT/f'docs/art-review/familiar-phase-ii/proofs/CINDER-quilt-{which}.png',(25,525,695,945))
  d.text((35,990),'Conversation text area / no new script proposed',font=font(23),fill='#b9adc5');d.rounded_rectangle((35,1130,685,1215),18,fill='#362c44');d.text((305,1153),'Return',font=font(27),fill='#eee4d4')
  save(OUT/'decisions'/f'cinder-{which}-conversation.png',im)
  save(OUT/'decisions'/f'cinder-{which}-363.png',im.resize((363,645),Image.Resampling.LANCZOS))
 for which in ['snapshot','empty']:
  im=panel('Selene / '+('separate Keeper snapshot'if which=='snapshot'else'empty-frame route'))
  place(im,ROOT/'assets/art-prepared/familiar-phase-ii-v1/SELENE-03-FP2.png',(25,115,300,425))
  if which=='snapshot':place(im,ROOT/'docs/art-review/selene-gallery-review/portraits/natural.png',(395,115,695,445))
  d=ImageDraw.Draw(im);d.text((315,450),'Synthetic Keeper sample'if which=='snapshot'else'No Keeper selected',font=font(23),fill='#b9adc5')
  place(im,ROOT/'assets/art-prepared/familiar-phase-ii-v1/SELENE-04-v1.png',(25,510,695,935))
  d.text((35,980),'Gallery painting unchanged / no baked player art',font=font(24),fill='#eee4d4')
  d.text((35,1030),'Remembered appearance stays as originally chosen.',font=font(22),fill='#b9adc5');d.rounded_rectangle((35,1130,685,1215),18,fill='#362c44');d.text((305,1153),'Return',font=font(27),fill='#eee4d4')
  save(OUT/'decisions'/f'selene-{which}-conversation.png',im);save(OUT/'decisions'/f'selene-{which}-363.png',im.resize((363,645),Image.Resampling.LANCZOS))
 # Explicit metal-edge inspection extends the earlier bridge/botanical views.
 for k,name in zip('ABC',['moth','rose','crescent']):
  original=Image.open(ROOT/f'assets/art-prepared/hex-velvet-v1/VELVET-06{k}.png').convert('RGBA')
  candidate=Image.open(ROOT/f'art-source/velvet-material-v3/native/{k}-ivory.png').convert('RGBA')
  box=(90,25,250,80)if k=='A'else(150,24,265,90)if k=='B'else(70,100,205,160)
  board=Image.new('RGBA',(960,360))
  for col,src in enumerate([original,candidate]):board.alpha_composite(src.crop(box).resize((480,330),Image.Resampling.NEAREST),(col*480,30))
  d=ImageDraw.Draw(board);d.text((8,2),'Prepared source',font=font(18),fill='#e7dfcd');d.text((488,2),'Ivory candidate / defined metal cores unchanged',font=font(18),fill='#e7dfcd');save(OUT/'decisions'/f'velvet-{name}-metal.png',board)
 # Group the actual renderer probes by question rather than presenting a count.
 recipes=json.loads((OUT/'keeper/recipes.json').read_text())['looks']
 for group,predicate in [('hair',lambda n:n.startswith('HAIR')),('face',lambda n:n.startswith(('HEAD','EYES','BROWS','MOUTH'))),('skin-makeup',lambda n:n.startswith(('SKIN','MAKEUP','COMPAT')))]:
  picks=[(i,r)for i,r in enumerate(recipes)if predicate(r['name'])];cols=4;rows=(len(picks)+cols-1)//cols
  sheet=Image.new('RGB',(cols*256,rows*352),'#201c2c');d=ImageDraw.Draw(sheet)
  for cell,(i,r)in enumerate(picks):
   sheet.paste(Image.open(OUT/f'keeper/portraits/{i:02}.png').convert('RGB'),((cell%cols)*256,(cell//cols)*352))
   d.text(((cell%cols)*256+5,(cell//cols)*352+322),f'{i:02} '+r['name'][:34],font=font(12),fill='#eee4d4')
  save(OUT/'keeper'/f'{group}-board.png',sheet)
 dump(OUT/'review-policy.json',{'runtime_allowlist':[],'synthetic_examples':['Cinder conversation layout','Selene snapshot and empty-route layout','Keeper probes and synthetic UI fixtures'],'source_reuse':'Velvet source/legacy/candidate/sage/all72 and Cinder native/mobile proofs remain at production-2026-12-19 and familiar-phase-ii. No duplication or new approval implied.','individual_comparison_paths':[p.relative_to(ROOT).as_posix()for p in sorted((OUT/'decisions').glob('*.png'))]})
 print('Reused art assembled into labelled conversation/route mocks, metal inspections and targeted audit boards.')

if __name__=='__main__':main()
