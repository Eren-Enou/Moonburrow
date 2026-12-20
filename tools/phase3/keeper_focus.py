"""Focused crops of existing synthetic Keeper probes, no source modification."""
from pathlib import Path
import hashlib,json,sys
ROOT=Path(__file__).resolve().parents[2];sys.path.insert(0,str(ROOT/'.tools/button-python'))
from PIL import Image
SRC=ROOT/'docs/art-review/production-phase-iii/keeper/portraits'
OUT=ROOT/'docs/art-review/keeper-current-audit/crops'
CASES={'49':(78,125,180,214),'58':(22,90,236,225),'59':(6,170,250,320),'60':(6,170,250,320),'105':(48,105,214,210),'109':(85,38,235,130),'110':(45,12,220,120),'111':(45,8,220,125)}
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
 OUT.mkdir(parents=True,exist_ok=True);records=[]
 for id,box in CASES.items():
  src=SRC/(id+'.png');im=Image.open(src).convert('RGBA');assert im.size==(256,320)
  crop=im.crop(box);p=OUT/(id+'-detail-3x.png');crop.resize((crop.width*3,crop.height*3),Image.Resampling.NEAREST).save(p)
  records.append({'id':id,'source':str(src.relative_to(ROOT)),'source_sha256':sha(src),'crop_xyxy':list(box),'output':str(p.relative_to(ROOT)),'output_sha256':sha(p),'output_size':list(Image.open(p).size)})
 (OUT.parent/'crop-manifest.json').write_text(json.dumps(records,indent=2)+'\n',encoding='utf-8')
if __name__=='__main__':main()
