"""Selected native desktop screenshots and exact player-visible crops."""
from pathlib import Path
import hashlib,json,sys
ROOT=Path(__file__).resolve().parents[2];sys.path.insert(0,str(ROOT/'.tools/button-python'))
from PIL import Image
STUDIO=ROOT.parent/'Moonburrow-Studio/handoffs/claude'
OUT=ROOT/'docs/art-review/current-screen-audit/evidence'
CASES=[('screens-current','home',(80,870,670,1260)),('screens-current','keeper_editor',(10,690,710,1390)),('screens-current','journal_memories_below',(20,380,700,1110)),('screens-current','collections',(20,455,700,1130)),('screens-current','place_moonwater',(10,240,710,1430)),('screens-current','decor_room',(20,470,700,1390)),('tales-current','velvet_masquerade_14',(20,1030,700,1430)),('tales-current','button_table_01',(10,40,710,1170)),('tales-current','hex_spell_11',(10,70,710,1270)),('tales-current','morel_garden_11',(10,70,710,1380))]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
 OUT.mkdir(parents=True,exist_ok=True);records=[]
 for folder,stem,box in CASES:
  src=STUDIO/folder/(stem+'.png');im=Image.open(src).convert('RGB');assert im.size==(720,1600)
  native=OUT/(stem+'-720.png');im.save(native)
  crop=im.crop(box);cp=OUT/(stem+'-crop.png');crop.save(cp)
  records.append({'source':str(src),'source_sha256':sha(src),'source_size':[720,1600],'native':native.name,'native_sha256':sha(native),'crop_xyxy':list(box),'crop':cp.name,'crop_sha256':sha(cp)})
 (OUT.parent/'evidence-manifest.json').write_text(json.dumps(records,indent=2)+'\n',encoding='utf-8')
if __name__=='__main__':main()
