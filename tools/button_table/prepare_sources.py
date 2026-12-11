"""Verify and archive supplied Button references; no illustration generation."""
from pathlib import Path
import sys,hashlib,json,shutil
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'.tools/button-python'))
from PIL import Image,ImageDraw,ImageFont
SOURCE=ROOT/'art-source/button_table'
REVIEW=ROOT/'docs/art-review/button-table'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def dump(p,data):p.parent.mkdir(parents=True,exist_ok=True);p.write_text(json.dumps(data,indent=2)+'\n',encoding='utf-8')
def main():
 inbox=Path(sys.argv[1])if len(sys.argv)>1 else ROOT.parent/'Moonburrow-Art-Inbox/button-table'
 manifest=json.loads((inbox/'manifest.json').read_text());records=[]
 SOURCE.mkdir(parents=True,exist_ok=True);REVIEW.mkdir(parents=True,exist_ok=True)
 (SOURCE/'.gdignore').write_text('');(REVIEW/'.gdignore').write_text('')
 for r in manifest:
  source=inbox/r['path'];im=Image.open(source)
  assert sha(source)==r['sha256'] and list(im.size)==r['dimensions'] and im.mode==r['mode'],r['path']
  dest=SOURCE/r['path'];dest.parent.mkdir(parents=True,exist_ok=True)
  if dest.exists():assert sha(dest)==sha(source)
  else:shutil.copyfile(source,dest)
  records.append({**r,'preserved_sha256':sha(dest)})
 for name in ['CODEX_WORK_ORDER.md','manifest.json','06-technical-context/00-ANSWERS.md','06-technical-context/01-NARRATIVE.md']:
  dest=SOURCE/name;dest.parent.mkdir(parents=True,exist_ok=True)
  if dest.exists():assert sha(dest)==sha(inbox/name)
  else:shutil.copyfile(inbox/name,dest)
 dump(REVIEW/'source-verification.json',{'passed':True,'sources':records,'provenance':'Developer-supplied flattened reference paintings. Original model/tool/prompts not supplied; no new generation or external source used.','baseline':'47359be','branch':'art/button-table-technical'})
 font=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',16)
 sheet=Image.new('RGB',(4*400,4*280),'#211a29');draw=ImageDraw.Draw(sheet)
 for i,r in enumerate(records):
  im=Image.open(SOURCE/r['path']).convert('RGB');im.thumbnail((396,248))
  x=(i%4)*400;y=(i//4)*280;sheet.paste(im,(x,y));draw.text((x+3,y+248),r['path'].split('/')[-1],font=font,fill='white')
 sheet.save(REVIEW/'source-contact-sheet.jpg',quality=94)
 print('Verified and archived',len(records),'references')
if __name__=='__main__':main()
