"""Read-only contacts for Claude's current desktop captures."""
from pathlib import Path
import hashlib,json,sys
ROOT=Path(__file__).resolve().parents[2];sys.path.insert(0,str(ROOT/'.tools/button-python'))
from PIL import Image,ImageDraw,ImageFont
STUDIO=ROOT.parent/'Moonburrow-Studio/handoffs/claude'
OUT=ROOT/'docs/art-review/current-screen-audit'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
 OUT.mkdir(parents=True,exist_ok=True);records=[]
 for group in ['tales-current','screens-current']:
  paths=sorted((STUDIO/group).glob('*.png'))
  for start in range(0,len(paths),12):
   chunk=paths[start:start+12];sheet=Image.new('RGB',(960,1710),(30,25,40));draw=ImageDraw.Draw(sheet)
   for j,p in enumerate(chunk):
    im=Image.open(p).convert('RGB');assert im.size==(720,1600)
    thumb=im.resize((240,533),Image.Resampling.LANCZOS);x=(j%4)*240;y=(j//4)*570
    sheet.paste(thumb,(x,y+27));draw.text((x+4,y+5),p.stem,fill=(245,220,180))
    records.append({'group':group,'name':p.name,'sha256':sha(p),'size':list(im.size),'contact':f'{group}-{start//12+1:02}.jpg'})
   sheet.save(OUT/f'{group}-{start//12+1:02}.jpg',quality=87,subsampling=0)
 (OUT/'source-manifest.json').write_text(json.dumps(records,indent=2)+'\n',encoding='utf-8')
if __name__=='__main__':main()
