"""Layout actual composite evidence; audit additive preservation. No illustration."""
from pathlib import Path
import copy,hashlib,importlib.util,json
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('p',HERE/'build_pack.py');p=importlib.util.module_from_spec(spec);spec.loader.exec_module(p)
from PIL import Image,ImageDraw,ImageFont
FONT=Path('C:/Windows/Fonts/segoeui.ttf')
def font(n):return ImageFont.truetype(str(FONT),n)
def sha(f):return hashlib.sha256(f.read_bytes()).hexdigest()
def sheet(cards,target,cols,size=(256,320),title='',note=''):
 w,h=size;gap=16;header=88;label=44;rows=(len(cards)+cols-1)//cols
 out=Image.new('RGB',(gap+(w+gap)*cols,header+gap+(h+label+gap)*rows),(29,24,34));d=ImageDraw.Draw(out)
 d.text((16,10),title,font=font(25),fill='#eadce8');d.text((16,49),note,font=font(15),fill='#c3b3c4')
 for i,(im,name)in enumerate(cards):
  x=gap+(i%cols)*(w+gap);y=header+gap+(i//cols)*(h+label+gap)
  # Whole portrait fit unless caller explicitly supplies a labeled detail crop.
  pic=im.copy();pic.thumbnail((w,h),Image.Resampling.LANCZOS);out.paste(pic,(x+(w-pic.width)//2,y+(h-pic.height)//2))
  d.text((x,y+h+8),name,font=font(16),fill='#e3d5e2')
 out.save(target)
def cells(file,cols,w,h,n):
 im=Image.open(file);return[im.crop((12+(i%cols)*(w+12),12+(i//cols)*(h+12),12+(i%cols)*(w+12)+w,12+(i//cols)*(h+12)+h))for i in range(n)]
def main():
 names=[name for key,name in p.HAIRSTYLES]+['General-purpose soft bob']
 sheet([(Image.open(HERE/'portraits'/('portrait-%02d.png'%(i+1))),name)for i,name in enumerate(names)],HERE/'hairstyle-review.png',4,title='Moonburrow — modular hairstyle checkpoint',note='Ten personal styles + one general-purpose bob. Actual compositor; source-size portraits linked separately.')
 prop=HERE/'proportions';cat=p.read(prop/'catalog.json');looks=cat['review_looks'];pictures=cells(prop/'comparison.png',7,256,320,28)
 labels=['Current','Eyes +14% height','Nose definition','Lips +10% width','Localized shading','Balanced combined','Eyes +22% combined']
 sheet([(im,labels[i%7])for i,im in enumerate(pictures)],prop/'labeled-comparison.png',7,title='Facial proportions — additive experiment',note='Rows: oval / rounded / heart / tapered. Same head, hair, clothes, colors and anchors in every column.')
 cards=[];full=prop/'portraits'
 for row,base in enumerate(['Oval','Rounded','Heart','Tapered']):
  for col in [0,5,6]:
   index=row*3+[0,5,6].index(col)+1
   im=Image.open(full/('portrait-%02d.png'%index)).crop((256,400,780,924)) if full.exists() else pictures[row*7+col].crop((64,100,195,231))
   im=im.resize((314,314),Image.Resampling.LANCZOS)
   cards.append((im,base+' / '+['Current','Balanced','Larger'][[0,5,6].index(col)]))
 sheet(cards,prop/'facial-detail-review.png',3,size=(314,314),title='Facial detail — unchanged heads',note='Enlarged detail crops of actual composites, not additional paintings. Full-frame tests remain available.')
 eyes=cells(prop/'eye-base-comparison.png',6,256,320,24)
 elabels=['Almond current','Almond balanced','Round current','Round balanced','Relaxed current','Relaxed balanced']
 sheet([(im,elabels[i%6])for i,im in enumerate(eyes)],prop/'labeled-eye-comparison.png',6,title='Shared feature combinations across four bases',note='Rows: oval / rounded / heart / tapered. Paired current and restrained combined presets; no filtered samples.')
 # Separate review catalogue: fixed colors/features to expose actual hair construction.
 c=p.read(HERE/'catalog.json');review=copy.deepcopy(c);base=c['hair_looks'][0]['appearance']
 review['hair_looks']=[{'name':name,'appearance':copy.deepcopy(base)}for name in names]
 for a,original in zip(review['hair_looks'],c['hair_looks']):a['appearance']['parts']['rear_hair']=original['appearance']['parts']['rear_hair']
 p.dump(HERE/'structure-review-recipes.json',review['hair_looks'])
 if (HERE/'hair-structure.png').exists():
  sheet(list(zip(cells(HERE/'hair-structure.png',4,256,320,11),names)),HERE/'hair-structure-review.png',4,title='Hairstyle construction — fixed appearance and colors',note='Same head, face, outfit and hair colors. Only the rear_hair part changes; no curated face-specific redraws.')
 old=Image.open(HERE.parent/'b3f/random-final.png') if (HERE.parent/'b3f/random-final.png').exists() else Image.open(HERE.parent/'b3f/random-review.png')
 sheet([(old,'B3f accepted foundation — all 24'),(Image.open(HERE/'random-mask.png'),'Current production — same 24 recipes')],HERE/'frozen-before-after.png',2,size=(810,670),title='Frozen randomized deck — before and after',note='Every draw retained in original order. Linked originals preserve full-size inspection; no aesthetic filtering.')
 sheet([(Image.open(HERE/'portraits/portrait-01.png'),'Current modular Keeper'),(Image.open(HERE/'portraits/portrait-06.png'),'Shared face, alternate hairstyle'),(Image.open(p.ROOT/'assets/environments/burrow-painted-v2.png'),'Established painted sanctuary'),(Image.open(p.ROOT/'assets/familiars/hex-painted-v1.png'),'Established painted familiar')],HERE/'painted-quality-context.png',4,title='Painted Moonburrow context',note='Whole-image fits of existing paintings and actual modular composites; different original illustration scales.')
 # Check preserved files again AFTER imports and rendering, not only at build time.
 previous=p.read(prop/'preservation.json')['before'];changed=[name for name,digest in previous.items()if sha(p.ROOT/name)!=digest]
 assert not changed,changed
 entries=p.read(prop/'manifest.json')['files'];grayscale=0
 for e in entries:
  im=Image.open(p.path(e['file'])).convert('RGBA');a=p.np.asarray(im)
  assert im.size==(1024,1280)and sha(p.path(e['file']))==e['sha256'],e['file']
  if e['channel']:
   rgb=a[:,:,:3][a[:,:,3]>10];assert p.np.all(rgb.max(axis=1)==rgb.min(axis=1)),e['file'];grayscale+=1
 p.dump(prop/'final-audit.json',{'passed':True,'existing_files_preserved':len(previous),'changed_existing_files':changed,'manifest_layers':len(entries),'grayscale_layers':grayscale,'new_parts':9,'single_change_and_combined_comparisons':28,'eye_base_comparisons':24,'scope':'source/CPU desktop only; no runtime sliders or default replacement'})
 imported=p.read(HERE/'dyes-imported.png.imports.json')['imported_sizes'];masks=[x for x in imported if '/dye_masks/'in x]
 p.dump(HERE/'import-audit.json',{'passed':all(size==[409,512]for size in imported.values()),'textures_observed':len(imported),'mask_textures_observed':len(masks),'sizes':sorted({tuple(x)for x in imported.values()}),'scope':'actual imported Texture2D pixels composed on CPU; no shader/GPU/export/Android proof'})
 links=[('hairstyle-review.png','Eleven hairstyle portraits'),('hair-structure-review.png','Same appearance, different hair'),('hair-dyes.png','All 56 dye tests'),('dyes-imported.png','56 tests from actual imported texture pixels'),('frozen-before-after.png','Frozen 24 before/after'),('random-mask.png','All 24 frozen results'),('controls-mask.png','All 28 original controls'),('random-hair.png','All 24 additional seeded hair draws'),('hair-cross.png','All 132 hair/base/outfit combinations'),('fringe-cross.png','All 112 fringe/base/hair combinations'),('accessory-cross.png','All 56 accessory/base/hair combinations'),('hair-128.png','Whole-frame 128px tests'),('hair-room.png','All eleven in sanctuary frames'),('painted-quality-context.png','Existing painted quality context'),('proportions/labeled-comparison.png','All facial proportion changes'),('proportions/facial-detail-review.png','Full-source facial details'),('proportions/labeled-eye-comparison.png','All eye/base comparisons')]
 html='<!doctype html><meta charset="utf-8"><title>Moonburrow B3f review</title><style>body{background:#1d1822;color:#eadce8;font:17px system-ui;max-width:1400px;margin:32px auto;padding:0 20px}a{color:#e2b7e8}img{max-width:100%;height:auto}.portraits{display:grid;grid-template-columns:repeat(auto-fit,minmax(260px,1fr));gap:16px}figure{margin:20px 0}figcaption{padding:8px}h1,h2{font-weight:500}</style><h1>Modular hair and additive facial review</h1><p>Candidate art only. Existing heads/defaults preserved. No live switch, GPU or Android acceptance.</p><p><a href="REPORT.md">Production report</a> · <a href="TEMPLATE.md">Template/reproduction</a> · <a href="FACIAL_FEATURE_INVENTORY.md">Facial controls</a> · <a href="proportions/REPORT.md">Proportion assessment</a> · <a href="HAIR_DYE_INTERFACE.md">Requested mask interface</a></p><h2>Individual full-size actual composites</h2><div class="portraits">'
 for i,name in enumerate(names):html+=f'<figure><a href="portraits/portrait-{i+1:02d}.png"><img loading="lazy" src="portraits/portrait-{i+1:02d}.png" alt="{name}"></a><figcaption>{name} — 1024×1280</figcaption></figure>'
 html+='</div><h2>Evidence and comparisons</h2>'
 for file,label in links:html+=f'<figure><a href="{file}"><img loading="lazy" src="{file}" alt="{label}"></a><figcaption>{label} — click for original</figcaption></figure>'
 (HERE/'index.html').write_text(html,encoding='utf-8')
 print('Review layouts built; preserved',len(previous),'existing files;',len(entries),'experiment layers validated;',len(imported),'imported inputs observed')
if __name__=='__main__':main()
