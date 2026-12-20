from common import *
def main():
 src=ROOT/'assets/art-prepared/morel-modular-v2';out=ROOT/'docs/art-review/morel-moss-candidates';out.mkdir(exist_ok=True)
 tray=Image.open(src/'tray.png').convert('RGBA');target=Image.new('RGBA',(360,128))
 crops=[((175,360,340,425),(0,35),False),((330,345,505,420),(95,18),True),((750,344,945,426),(168,24),False),((900,365,1090,440),(200,43),True)]
 for box,at,mirror in crops:
  im=tray.crop(box);arr=np.array(im);r,g,b=[arr[:,:,k].astype(float)for k in range(3)]
  # Green/yellow moss only: reject brown wood/soil by hue and value.
  score=np.clip((g-r+8)/19,0,1)*np.clip((g-b+12)/35,0,1)*np.clip((g-32)/36,0,1)
  alpha=Image.fromarray(np.uint8(score*255)).filter(ImageFilter.GaussianBlur(2.5));im.putalpha(alpha)
  if mirror:im=ImageOps.mirror(im)
  target.alpha_composite(im,at)
 p=out/'D-moss-only.png';save(p,target);at=(459,427)
 current=json.loads(Path('C:/Users/Aaron/CoderViber2/Moonburrow-worktrees/wisp-morel/content/tales.json').read_text(encoding='utf-8'));scene=next(s for s in current['scenes']if s['id']=='morel_dream_habitat')
 def draw(base,layers):
  for l in sorted(layers,key=lambda x:x['order']):
   im=Image.open(src/Path(l['art']).name).convert('RGBA');base.alpha_composite(im,tuple(l['at']))
 options=next(c for c in scene['categories']if c['id']=='foundation')['options']
 views=[]
 for phase in ['dormant','mature']:
  for name in ['A-bare','D-moss-only','Woodland-soil','Silvery-lichen']:
   base=tray.copy()
   if name=='D-moss-only':base.alpha_composite(target,at)
   elif name!='A-bare':draw(base,next(o['layers']for o in options if o['id']=={'Woodland-soil':'soil','Silvery-lichen':'lichen'}[name]))
   draw(base,next(g['layers']for g in scene['growth']if g['id']=='dormant')if phase=='dormant'else next(e['layers']for e in scene['effects']if e['id']=='moonbloom'))
   display=base.resize((640,400),Image.Resampling.LANCZOS);q=out/f'{phase}-{name}-D-review-640.png';save(q,display);views.append(q)
   if name=='D-moss-only':save(out/f'{phase}-D-detail-4x.png',display.crop((215,170,410,305)).resize((780,540),Image.Resampling.NEAREST))
 board=Image.new('RGB',(640*4,400*2),'#15121b')
 for i,q in enumerate(views):board.paste(Image.open(q).convert('RGB'),((i%4)*640,(i//4)*400))
 save(out/'D-comparison-640.png',board)
 dump(out/'D-manifest.json',{'status':'review only','runtime_allowlist':[],'source_tray_sha256':sha(src/'tray.png'),'piece':{'path':p.relative_to(ROOT).as_posix(),'sha256':sha(p),'size':list(target.size),'at':list(at),'order':10,'straight_alpha':True},'method':'Four tray-rim moss patches; green/lightness mask and 2.5px feather; mirrored patches retain painted pixels.'})
 print('D prepared')
if __name__=='__main__':main()
