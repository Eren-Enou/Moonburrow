from common import *

def main():
 src=ROOT/'assets/art-prepared/morel-modular-v2';out=ROOT/'docs/art-review/morel-moss-candidates';out.mkdir(parents=True,exist_ok=True)
 tray=Image.open(src/'tray.png').convert('RGBA');assert tray.size==(1280,801)
 # Reuse the approved moss around the tray rim. These are deliberately labelled collage studies.
 patch=tray.crop((252,353,440,425));patch2=tray.crop((842,356,1028,426))
 candidates={'B-rim-moss':(patch,(451,445)),'C-rim-moss-wide':(patch2.resize((270,100),Image.Resampling.LANCZOS),(433,430))}
 layers=[]
 for name,(paint,at) in candidates.items():
  mask=Image.new('L',paint.size);d=ImageDraw.Draw(mask);d.ellipse((3,2,paint.width-3,paint.height-2),fill=235)
  mask=mask.filter(ImageFilter.GaussianBlur(9));a=np.array(mask);rgba=np.array(paint);rgba[:,:,3]=np.minimum(rgba[:,:,3],a);piece=Image.fromarray(rgba)
  p=out/(name+'.png');save(p,piece);layers.append({'id':name,'path':p.relative_to(ROOT).as_posix(),'sha256':sha(p),'size':list(piece.size),'at':list(at),'order':10,'straight_alpha':True,'source_crop':'tray.png moss at rim; review collage, not approved painted ground'})
 # Open moonlight + stones is a readable baseline; source-space order follows current tale contract.
 actual=json.loads((Path('C:/Users/Aaron/CoderViber2/Moonburrow-worktrees/wisp-morel/content/tales.json')).read_text(encoding='utf-8'))
 scene=next(s for s in actual['scenes']if s['id']=='morel_dream_habitat')
 def get_layers(id):
  for category in scene['categories']:
   for option in category['options']:
    if option['id']==id:return option.get('layers',[])
  raise KeyError(id)
 def draw(base,items):
  for item in sorted(items,key=lambda x:x['order']):
   if item['art'].endswith('/empty.png'):continue
   p=src/Path(item['art']).name;im=Image.open(p).convert('RGBA');base.alpha_composite(im,tuple(item.get('at',[0,0])))
 result=[]
 for phase in ['dormant','mature']:
  for name,foundation in [('A-bare',None),('B-rim-moss',layers[0]),('C-rim-moss-wide',layers[1]),('Woodland-soil','soil'),('Silvery-lichen','lichen')]:
   base=tray.copy()
   if isinstance(foundation,dict):base.alpha_composite(Image.open(out/(name+'.png')).convert('RGBA'),tuple(foundation['at']))
   elif foundation:draw(base,get_layers(foundation))
   growth=next(g['layers']for g in scene['growth']if g['id']==phase) if phase!='mature' else next(e['layers']for e in scene['effects']if e['id']=='moonbloom')
   draw(base,growth)
   p=out/f'{phase}-{name}-base-640.png';save(p,base.resize((640,400),Image.Resampling.LANCZOS));result.append(p)
   display=Image.open(p);detail=display.crop((215,170,390,305));save(out/f'{phase}-{name}-detail-4x.png',detail.resize((700,540),Image.Resampling.NEAREST))
 sheet=Image.new('RGB',(640*5,400*2),'#15121c')
 for i,p in enumerate(result):sheet.paste(Image.open(p).convert('RGB'),((i%5)*640,(i//5)*400))
 save(out/'ground-comparison-640.png',sheet)
 dump(out/'manifest.json',{'source_tray_sha256':sha(src/'tray.png'),'canvas':[1280,801],'runtime_allowlist':[],'candidate_pieces':layers,'growth':'Authoritative scene growth/effect placements; open moonlight, dormant and mature Moonbloom; shadows above order-10 candidate ground','comparison_labels':['A-bare','B-rim-moss','C-rim-moss-wide','Woodland-soil','Silvery-lichen']})
if __name__=='__main__':main()
