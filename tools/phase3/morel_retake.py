from pathlib import Path
import sys,json
sys.path.insert(0,str(Path(__file__).resolve().parents[2]/'.tools/button-python'))
from PIL import Image,ImageDraw
ROOT=Path(__file__).resolve().parents[2]
SRC=Path('C:/Users/Aaron/CoderViber2/Moonburrow-Studio/handoffs/claude/morel-8e2ace5/gardens')
OUT=ROOT/'docs/art-review/morel-8e2ace5-close-review/crops'
def main():
 OUT.mkdir(parents=True,exist_ok=True)
 records=[]
 for shelter in ['leaf','bark']:
  for foundation in ['moss','soil','lichen']:
   im=Image.open(SRC/f'{shelter}-{foundation}.png').convert('RGB')
   assert im.size==(2560,1200)
   for row,accent in enumerate(['stones','flowers','amethyst']):
    tile=im.crop((1920,row*400,2560,(row+1)*400))
    box=(130,100,530,315)
    path=OUT/f'overlap-{shelter}-{foundation}-{accent}-4x.png'
    tile.crop(box).resize((1600,860),Image.Resampling.NEAREST).save(path,optimize=True)
    records.append({'file':path.name,'source':f'{shelter}-{foundation}.png','column':3,'row':row,'tile_crop':list(box),'scale':4})
 # Tiny material-specific regions in the 640x400 tiles, enlarged 6x.
 edges=[
  ('leaf','leaf-moss.png',0,0,(150,125,280,210)),
  ('bark','bark-moss.png',0,0,(145,135,285,225)),
  ('stones','open-moss.png',0,0,(375,180,485,255)),
  ('flowers','open-moss.png',0,1,(355,185,465,265)),
  ('amethyst','open-moss.png',0,2,(365,185,485,270)),
  ('lichen','open-lichen.png',0,0,(240,205,410,290))]
 for material,sheet,col,row,box in edges:
  im=Image.open(SRC/sheet).convert('RGB');tile=im.crop((col*640,row*400,(col+1)*640,(row+1)*400))
  p=OUT/f'edge-{material}-6x.png';tile.crop(box).resize(((box[2]-box[0])*6,(box[3]-box[1])*6),Image.Resampling.NEAREST).save(p,optimize=True)
  records.append({'file':p.name,'source':sheet,'column':col,'row':row,'tile_crop':list(box),'scale':6})
 (OUT.parent/'retake-manifest.json').write_text(json.dumps(records,indent=2)+'\n',encoding='utf-8')
 # Review sheets are indexes, preserving labelled individual crops alongside.
 for group,files,thumb in [('overlap',list(sorted(OUT.glob('overlap-*-4x.png'))),(400,215)),('edges',list(sorted(OUT.glob('edge-*-6x.png'))),(400,270)),('contacts',list(sorted(OUT.glob('*-contact-4x.png'))),(400,250))]:
  w,h=thumb;board=Image.new('RGB',(w*3,(h+25)*((len(files)+2)//3)),(25,21,31));d=ImageDraw.Draw(board)
  for n,p in enumerate(files):
   im=Image.open(p);im.thumbnail(thumb);x=(n%3)*w;y=(n//3)*(h+25)+25;board.paste(im,(x,y));d.text((x+3,y-21),p.stem,fill='white')
  board.save(OUT.parent/f'{group}-review-index.png',optimize=True)
 print(len(records),'corrected crops')
if __name__=='__main__':main()
