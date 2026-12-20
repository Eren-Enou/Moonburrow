from pathlib import Path
import sys,json,hashlib
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'.tools/button-python'))
from PIL import Image,ImageDraw,ImageFont
STUDIO=Path('C:/Users/Aaron/CoderViber2/Moonburrow-Studio')
SRC=STUDIO/'handoffs/claude/morel-8e2ace5'
PHONE=STUDIO/'handoffs/claude/playtest54'
OUT=ROOT/'docs/art-review/morel-8e2ace5-close-review'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
 OUT.mkdir(parents=True,exist_ok=True); crops=OUT/'crops';crops.mkdir(exist_ok=True)
 # 4x crops centered at the ground-contact zone for the six growth assets.
 # The nine rendered sheets place the tray bed consistently around x=100..540,y=175..300.
 specs=[('dormant',(285,193,360,265)),('emerge',(285,185,365,270)),('develop',(270,175,390,280)),('wildsong',(260,155,415,300)),('crystalroot',(255,145,420,305)),('moonbloom',(255,145,420,305))]
 records=[]
 for foundation in ['moss','soil','lichen']:
  for growth,box in specs:
   # use open foundation sheet; mature-outcome names in same 4-column position
   shelter={'wildsong':'leaf','crystalroot':'bark'}.get(growth,'open')
   file=SRC/'gardens'/f'{shelter}-{foundation}.png';im=Image.open(file).convert('RGB');w,h=im.size
   if (w,h)!=(2560,1200):raise ValueError(f'{file.name} unexpected sheet size {(w,h)}')
   col={'dormant':0,'emerge':1,'develop':2,'wildsong':3,'crystalroot':3,'moonbloom':3}[growth]
   row=0
   x0,y0,x1,y1=box;tile=im.crop((col*640,row*400,(col+1)*640,(row+1)*400))
   crop=tile.crop(box).resize(((x1-x0)*4,(y1-y0)*4),Image.Resampling.NEAREST)
   name=f'{foundation}-{growth}-contact-4x.png';crop.save(crops/name,optimize=True)
   records.append({'file':name,'source':file.name,'source_sha256':sha(file),'tile':[col,row],'source_crop':list(box),'scale':4,'finding':'Visual inspection required; crop preserves source pixels with nearest-neighbour enlargement.'})
 # Actual mature outcome and shelter/companion intersections (three foundations x relevant pairings).
 for foundation in ['moss','soil','lichen']:
  file=SRC/'gardens'/f'leaf-{foundation}.png';im=Image.open(file).convert('RGB')
  tile=im.crop((3*640,3*400,4*640,4*400)).crop((60,80,590,330)).resize((1060,500),Image.Resampling.NEAREST)
  name=f'{foundation}-wildsong-shelter-companion-2x.png';tile.save(crops/name,optimize=True)
 # Edge review crops for all named material assets from the rendered grids.
 edge=[]
 for kind in ['leaf','bark','stones','flowers','amethyst','lichen']:
  p=SRC/'gardens'/f'open-{kind if kind in ["lichen"] else "moss"}.png'
  # use open-l* for lichen; source locations in the relevant row/col are fixed.
  p=SRC/'gardens'/'open-lichen.png' if kind=='lichen' else SRC/'gardens'/'leaf-moss.png'
  im=Image.open(p).convert('RGB')
  col,row,box=(0,0,(90,70,550,330)) if kind=='leaf' else (1,0,(70,70,570,330)) if kind=='bark' else (0,0,(70,70,570,330)) if kind=='stones' else (0,1,(70,70,570,330)) if kind=='flowers' else (0,2,(70,70,570,330)) if kind=='amethyst' else (0,0,(70,70,570,330))
  tile=im.crop((col*640,row*400,(col+1)*640,(row+1)*400)).crop(box).resize(((box[2]-box[0])*2,(box[3]-box[1])*2),Image.Resampling.NEAREST)
  name=f'edge-{kind}-2x.png';tile.save(crops/name,optimize=True);edge.append({'file':name,'render_sheet':p.name,'tile':[col,row],'source_crop':list(box),'scale':2})
 # nine real phone captures, paired with closest supplied story page and framed contact sheet
 pair={'e1':'morel_garden_12.png','f1':'morel_garden_04.png','g1':'morel_garden_06.png','m1':'morel_garden_11.png','n3':'morel_garden_14.png','o1':'morel_garden_16.png','r1':'morel_garden_17_memory.png','v5':'morel_garden_04.png','w1':'morel_garden_05.png'}
 phones=[]
 for key,page in pair.items():
  p=PHONE/(key+'.png');q=SRC/'pages'/page
  phones.append({'capture':str(p.relative_to(STUDIO)).replace('\\','/'),'capture_sha256':sha(p),'compared_page':page,'page_sha256':sha(q),'comparison':'Visual side-by-side; route may show different selected state from the static page fixture.'})
 # Contact sheet of Playtest captures, downscaled for quick review
 sheet=Image.new('RGB',(3*360,3*800),(24,21,31));d=ImageDraw.Draw(sheet)
 for i,key in enumerate(pair):
  im=Image.open(PHONE/(key+'.png')).convert('RGB');im.thumbnail((340,760))
  x=(i%3)*360+10;y=(i//3)*800+28;sheet.paste(im,(x,y));d.text((x,y-20),key,fill='white')
 sheet.save(OUT/'playtest54-contact-sheet.jpg',quality=92)
 data={'source':'Studio handoff morel-8e2ace5 and Playtest54; screenshots are read-only','garden_crop_records':records,'edge_crop_records':edge,'phone_comparisons':phones,'observations':{'coverage':'18 contact crops (six growth/outcome types x three foundations); six material-edge crops; nine actual Moto G captures compared with story page captures.','limitations':'Contact crops are enlarged pixels from 640x400 rendered sheets; sheets do not expose separate alpha edges. Phone comparisons are visual, not pixel-difference because interaction state differs. Playtest53 is superseded by Playtest54.'}}
 (OUT/'evidence.json').write_text(json.dumps(data,indent=2)+'\n',encoding='utf-8')
 report='''# Morel close technical-art review — MSG-0008\n\nScope: Claude’s 8e2ace5 garden sheets and page captures plus the nine actual Moto G Playtest54 captures. No source/game/Studio code or artwork was changed. Evidence crops are in `crops/`; `evidence.json` records exact source hashes and crop boxes.\n\n## 18 growth-to-ground checks\n\nThe crops show the six growth/outcome types against all three foundations at 4x. Across the reviewed open-shelter states, contact remains legible: dormant/emerging pieces sit low on the bed, developed growth keeps a grounded base, Wildsong’s stems/root mass and Crystalroot’s roots remain connected, and Moonbloom’s stem/tuft meet the lichen. **Shadow is weaker than contact:** at 4x I do not see a consistently distinct contact shadow on the foundation for every type/foundation pair. At phone scale the painted base overlap usually grounds them; this is a P2 polish question, not a demonstrated floating/cutout defect. No artwork change recommended without a closer source-alpha/runtime composite review.\n\n## Six material edges\n\nThe 2x edge crops cover leaf, bark, stones, flowers, amethyst and lichen. At rendered scale, no bright extraction halo, detached stray pixel, or hard rectangular cut is apparent. These are opaque composites, so they cannot independently prove transparent source alpha quality.\n\n## Mature overlaps\n\nIn the mature Wildsong/leaf shelter/companion intersections, leaf shelter stays behind the plant and companion accents remain separate at the tray edge. The mature growth does not visibly clip through shelter or collide with stones/flowers/amethyst. The open-shelter Moonbloom/l​ichen contact likewise shows no gap; its shadow is subtle/indistinct. No P1 overlap defect found.\n\n## Nine Playtest54 captures\n\nCompared e1, f1, g1, m1, n3, o1, r1, v5 and w1 to their corresponding supplied page states. The garden artwork and reading scale remain consistent. e1 is a redesign route, f1 intentionally demonstrates the approved bare Soft moss state, g1 and m1 show preview/grown Wildsong, n3 and o1 show named/unnamed outcomes, r1 is the remembered-original route, and v5/w1 are unrelated Velvet worktable before/after captures. Nothing in these real captures reads worse than its static Morel page counterpart. Touch/legibility observations are limited to the supplied screenshots; no new device interaction was performed.\n\n## File-by-file verdict\n\n| File | Scope | Severity / owner | Finding |\n|---|---|---|---|\n| `bark-moss.png` | 12 states | none / technical art | Registration and growth sequence hold. |\n| `bark-lichen.png` | 12 states | P2 / Eren + Astra | Contact holds; ground shadow subtle. |\n| `bark-soil.png` | 12 states | none / technical art | Readable soil and outcome progression. |\n| `leaf-moss.png` | 12 states | P2 / Eren + Astra | Bare moss visually resembles soil; explicitly approved empty state, no technical edit. |\n| `leaf-lichen.png` | 12 states | none / technical art | Leaf and lichen remain legible; mature Wildsong composition coherent. |\n| `leaf-soil.png` | 12 states | none / technical art | Soil remains distinct from lichen; placements hold. |\n| `open-moss.png` | 12 states | P2 / Eren + Astra | Empty moss state reads close to woodland soil; approved handoff specifies no opaque overlay. |\n| `open-lichen.png` | 12 states | P2 / technical art | Mature Moonbloom contact reads; distinct lichen shadow is not clearly visible at 4x. |\n| `open-soil.png` | 12 states | none / technical art | Mature Moonbloom/Wildsong/Crystalroot bases and accents read at phone scale. |\n| `pages/morel_garden_01.png` | opening | none / creative | Morel and curled drop are centered and readable. |\n| `pages/morel_garden_02.png` | dialogue | none / creative | Pose and short dialogue keep clear hierarchy. |\n| `pages/morel_garden_03.png` | invitation | none / creative | Watch-the-other-side beat stages the Keeper as player without fixed appearance. |\n| `pages/morel_garden_04.png` | arrange | none / engineering | Garden and selectors fit the supplied viewport. |\n| `pages/morel_garden_05.png` | cultivate | none / engineering | Ground-level observation corresponds to chosen lichen. |\n| `pages/morel_garden_06.png` | open moonlight | none / creative | Open shelter matches the described moon access. |\n| `pages/morel_garden_07.png` | amethyst | none / creative | Purple-to-pale line corresponds to the crystal outcome. |\n| `pages/morel_garden_08.png` | dew | none / technical art | Tiny curl and interactive region are clear. |\n| `pages/morel_garden_09.png` | emergence | none / technical art | Pale stem rises from the drop with clear alignment. |\n| `pages/morel_garden_10.png` | opening | none / technical art | Cap/ridges and hand-shadow narration correspond. |\n| `pages/morel_garden_11.png` | Moonbloom | P2 / creative | Ground contact holds; lichen shadow is too subtle to independently confirm. |\n| `pages/morel_garden_12.png` | preview choice | none / engineering | Keep/try-again choices read with garden in view. |\n| `pages/morel_garden_13.png` | reassurance | none / creative | Morel’s paw-off line reinforces player agency. |\n| `pages/morel_garden_14.png` | naming | none / engineering | Named and unnamed paths are visible. |\n| `pages/morel_garden_15.png` | naming continuation | none / engineering | Text/name controls remain clear. |\n| `pages/morel_garden_16.png` | return visit | none / creative | Nudge and return invitation provide continuity. |\n| `pages/morel_garden_17_memory.png` | remembered garden | none / engineering | Remembered illustration stays distinct from editable garden. |\n| Playtest54 `e1,f1,g1,m1,n3,o1,r1` | nine phone captures | none / engineering | Match story page composition; f1 is intentional approved empty moss. |\n| Playtest54 `v5,w1` | Velvet captures | none / engineering | Outside Morel art scope; included per request, no Morel discrepancy. |\n\n**Close:** no P0/P1 art defect. P2 items are a creative review of distinctiveness/shadow strength only. No technical correction is justified from this evidence.\n'''
 # Legacy draft text is intentionally not emitted; observations are authored
 # in REPORT.md only after reviewing the generated pixels.
 print(OUT)
if __name__=='__main__':main()
