from pathlib import Path
import sys,json,hashlib
sys.path.insert(0,str(Path(__file__).resolve().parents[2]/'.tools/button-python'))
from PIL import Image
ROOT=Path(__file__).resolve().parents[2]
SRC=Path('C:/Users/Aaron/CoderViber2/Moonburrow-Studio/handoffs/claude/wisp-8c0e0d0')
OUT=ROOT/'docs/art-review/wisp-8c0e0d0-render-review'
def main():
 OUT.mkdir(parents=True,exist_ok=True)
 rows=[]
 for name,x in [('left',154),('centre',309),('right',462)]:
  p=SRC/f'moonwater-{name}.png';im=Image.open(p).convert('RGB');assert im.size==(640,711)
  for kind,box in [('lantern-edge',(x-38,310,x+38,406)),('reflection-glow',(x-48,376,x+48,492))]:
   q=OUT/f'{name}-{kind}-6x.png';im.crop(box).resize(((box[2]-box[0])*6,(box[3]-box[1])*6),Image.Resampling.NEAREST).save(q,optimize=True)
   rows.append({'position':name,'kind':kind,'source':str(p),'source_sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'crop':list(box),'scale':6,'file':q.name})
 (OUT/'crops.json').write_text(json.dumps(rows,indent=2)+'\n',encoding='utf-8')
 print('six 6x crops from actual 640x711 Godot composites')
if __name__=='__main__':main()
