"""Render every available logical treat, never invent a missing candidate."""
from build_foods import *
import itertools,hashlib
def main():
 protected();foods=json.loads((EDIT/'food-recipes.json').read_text())['records'];records=[];sheet_rows={};before={p.name:sha(p)for p in OUT.glob('*.png')};index=0
 tea_recipe=json.loads((EDIT/'dreamcap_tea/recipe.json').read_text());fills={r['tea']:r['output']for r in tea_recipe['variants']}
 choices=foods+[{'recipe':'dreamcap_tea','art_by_tea':fills}]
 for food in choices:
  for cloth in ['cloth_rose_velvet','cloth_moss_linen','cloth_midnight_blue']:
   sheet=Image.new('RGB',(3*400,3*280),'#211a29');draw=ImageDraw.Draw(sheet)
   for tea,center in itertools.product(['tea_wildflower','tea_mismatched','tea_celestial'],['centre_lantern','centre_flowers','centre_fallen_star']):
    index+=1;im=Image.open(ROOT/'assets/tales/button_table/table_base.png').convert('RGBA')
    treat=food['art_by_tea'][tea]if'art_by_tea'in food else food['output']
    for p in [ROOT/'assets/tales/button_table'/(cloth+'.png'),ROOT/'assets/tales/button_table'/(tea+'.png'),ROOT/treat,ROOT/'assets/tales/button_table'/(center+'.png')]:im.alpha_composite(Image.open(p))
    name=f"{index:03d}__{food['recipe']}__{cloth}__{tea}__{center}";path=REVIEW/'combinations'/(name+'.jpg');path.parent.mkdir(parents=True,exist_ok=True);im.convert('RGB').save(path,quality=96,subsampling=0)
    # Exact raw composition fingerprint before JPEG presentation compression.
    record={'id':index,'recipe':food['recipe'],'cloth':cloth,'tea':tea,'centre':center,'treat_asset':treat,'path':path.relative_to(REVIEW).as_posix(),'frame':[1280,800],'RGBA_sha256':hashlib.sha256(im.tobytes()).hexdigest(),'file_sha256':sha(path),'previews':[]}
    if tea=='tea_wildflower'and center=='centre_lantern':
     for size in [(1067,667),(800,500),(533,333),(363,227)]:
      q=REVIEW/'mobile'/f'{size[0]}x{size[1]}'/(name+'.jpg');q.parent.mkdir(parents=True,exist_ok=True);fitted=ImageOps.contain(im.convert('RGB'),size,Image.Resampling.LANCZOS);canvas=Image.new('RGB',size,'#0a0812');canvas.paste(fitted,((size[0]-fitted.width)//2,(size[1]-fitted.height)//2));canvas.save(q,quality=95,subsampling=0);record['previews'].append({'path':q.relative_to(REVIEW).as_posix(),'frame':size,'sha256':sha(q)})
    col=['centre_lantern','centre_flowers','centre_fallen_star'].index(center);row=['tea_wildflower','tea_mismatched','tea_celestial'].index(tea);sheet.paste(im.convert('RGB').resize((400,250),Image.Resampling.LANCZOS),(col*400,row*280));draw.text((col*400+5,row*280+253),f'{index:03d} {tea[4:]} / {center[7:]}',fill='white')
    # Compare against the original baseline before encoding, proving changes
    # outside the treat mask did not creep into any old painting.
    baseline=Image.open(ROOT/'assets/tales/button_table/table_base.png').convert('RGBA')
    for old in [cloth,tea,center]:baseline.alpha_composite(Image.open(ROOT/'assets/tales/button_table'/(old+'.png')))
    mask=np.asarray(Image.open(ROOT/treat))[:,:,3]>0;diff=np.any(np.asarray(im)!=np.asarray(baseline),axis=2);assert not np.any(diff&~mask),name
    records.append(record)
   sheetfile=REVIEW/('sheet-'+food['recipe']+'-'+cloth+'.jpg');sheet.save(sheetfile,quality=96,subsampling=0);sheet_rows[food['recipe']+'/'+cloth]=sheetfile.name
 # Compare identities and isolated full-frame production candidates.
 identities=Image.new('RGB',(1200,len(foods)*330),'#39303f');draw=ImageDraw.Draw(identities)
 for i,food in enumerate(foods):
  icon=Image.open(SRC/'existing-items'/(food['recipe']+'-painted-v1.png')).convert('RGBA');icon.thumbnail((280,280));identities.paste(icon,(10,i*330+30),icon)
  src=Image.open(ROOT/food['source']).convert('RGBA');src.thumbnail((700,280));identities.paste(src,(400,i*330+30),src);draw.text((8,i*330+6),food['recipe']+' — existing item / newly painted perspective',fill='white')
 identities.save(REVIEW/'food-identities.jpg',quality=95)
 # Full-resolution source alpha vs actual registered output alpha, no scene
 # behind either, exposes halos without claiming native-resolution new detail.
 alpha=Image.new('RGB',(1200,len(foods)*240),'#211a29');draw=ImageDraw.Draw(alpha)
 for i,food in enumerate(foods):
  final=Image.open(ROOT/food['output']).crop((605,440,735,520)).resize((600,200),Image.Resampling.NEAREST)
  for x,bg in [(0,'#e8e7e2'),(600,'#17151d')]:
   tile=Image.new('RGBA',final.size,bg);tile.alpha_composite(final);alpha.paste(tile,(x,i*240+25))
  draw.text((5,i*240+5),food['recipe']+' — actual registered pixels enlarged, light/dark',fill='white')
 alpha.save(REVIEW/'food-alpha.png')
 assert before=={p.name:sha(p)for p in OUT.glob('*.png')};protected()
 dump(REVIEW/'render-manifest.json',{'rendered':len(records),'full_system_expected':108,'logical_treats_available':[x['recipe']for x in choices],'pending':[],'records':records,'sheets':sheet_rows,'new_asset_sha256':before,'compression':'Full1280x800 renders stored as high-quality JPEG for review; exact pre-encoding RGBA fingerprints retained. Production layers remain lossless PNG.','scope':'Actual layered desktop compositions; nominal previews, no app/GPU/Android acceptance.'})
 print('Rendered',len(records),'gatherings, all four logical recipes')
if __name__=='__main__':main()
