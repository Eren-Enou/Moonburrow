from prepare import *

def layers(scene,name,color,ornament):
 result=copy.deepcopy(scene['base'])
 for category,option_id in zip(scene['categories'],[name,ornament]):
  option=next(x for x in category['options']if x['id']==option_id)
  for item in copy.deepcopy(option.get('layers',[])):
   if 'by_color'in item:item['art']=item['by_color'][color]
   result.append(item)
 return sorted(result,key=lambda x:x['order'])

def compose(scene,name,color,ornament,legacy=False):
 canvas=Image.new('RGBA',(1280,720))
 for layer in layers(scene,name,color,ornament):
  path=STAGE/'application'/layer['art'].removeprefix('res://')
  if legacy and color=='ivory'and 'mask_'+name+'_ivory.png'in str(path):
   image=Image.open(OLD/f'velvet-colors/VELVET-06{dict(moth="A",rose="B",crescent="C")[name]}-ivory.png').convert('RGBA')
  else:image=Image.open(path).convert('RGBA')
  canvas.alpha_composite(image,tuple(layer.get('at',[0,0])))
 return canvas

def main():
 scene=json.loads((REVIEW/'velvet-scene-candidate.json').read_text());records=[]
 for name in ['moth','rose','crescent']:
  sheet=Image.new('RGB',(1280,6*202),'#211b29');draw=ImageDraw.Draw(sheet)
  colors=[x['id']for x in scene['categories'][0]['colors']]
  for row,color in enumerate(colors):
   for col,ornament in enumerate(['none','pearl','amethyst','rose']):
    im=compose(scene,name,color,ornament);key=f'{name}__{color}__{ornament}'
    legacy=compose(scene,name,color,ornament,True)
    if color!='ivory':assert im.tobytes()==legacy.tobytes()
    record={'id':key,'silhouette':name,'color':color,'ornament':ornament,'RGBA_sha256':hashlib.sha256(im.tobytes()).hexdigest(),'unchanged_non_ivory':color!='ivory'}
    if color=='ivory':
     p=REVIEW/'velvet/native'/f'{key}.png';save(p,im);record['file']=p.relative_to(REVIEW).as_posix();record['sha256']=sha(p)
     for width in [363,533]:save(REVIEW/'velvet/mobile'/f'{key}-{width}.png',im.resize((width,round(720*width/1280)),Image.Resampling.LANCZOS))
    sheet.paste(im.convert('RGB').resize((320,180),Image.Resampling.LANCZOS),(col*320,row*202));draw.text((col*320+5,row*202+182),color+' / '+ornament,fill='white');records.append(record)
  save(REVIEW/'velvet'/f'{name}-all24.png',sheet)
  compare=Image.new('RGB',(1280*3,720),'#211b29')
  for col,(color,old)in enumerate([('ivory',True),('ivory',False),('sage',False)]):compare.paste(compose(scene,name,color,'none',old).convert('RGB'),(1280*col,0))
  save(REVIEW/'velvet'/f'{name}-legacy-candidate-sage.png',compare)
 dump(REVIEW/'compositions.json',{'application_revision':REV,'cases':records,'total':len(records),'unchanged_cases':60,'changed_ivory_cases':12,'scope':'Pinned actual scene/layers/current ornament anchors; Python source-over. Godot selector/readback verification is separate.'})
 print('72 Velvet compositions, 12 native ivory/24 mobile views; three unfiltered sheets and legacy/candidate/sage comparisons.')

if __name__=='__main__':main()
