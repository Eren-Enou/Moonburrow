"""Actual asset sheets, nominal boxes, perceptual duplicate suggestions."""
from common import *
import collections,shutil,math

def engine():
 common=Path(git('rev-parse','--path-format=absolute','--git-common-dir').decode().strip())
 return common.parent/'.tools/godot/Godot_v4.5.2-stable_win64_console.exe'

def main():
 records=json.loads((REVIEW/'game-art-inventory.json').read_text(encoding="utf-8"))['records'];fixture=STAGE/'svg-fixture';fixture.mkdir(parents=True,exist_ok=True)
 if (REVIEW/'assessments.json').exists():
  decisions={r['path']:r['assessment']for r in json.loads((REVIEW/'assessments.json').read_text(encoding='utf-8'))['records']}
  for r in records:r['assessment']=decisions[r['path']]
 (fixture/'project.godot').write_text('[application]\nconfig/name="Art audit SVG fixture"\n',encoding='utf-8');shutil.copyfile(Path(__file__).with_name('raster_assets.gd'),fixture/'raster.gd')
 jobs=[];svg={};raster=STAGE/'raster';raster.mkdir(exist_ok=True)
 for r in records:
  p=SNAPSHOT/r['path']
  if p.exists()and p.suffix=='.svg':
   q=raster/(hashlib.sha256(r['path'].encode()).hexdigest()[:20]+'.png');svg[r['path']]=q;jobs.append({'source':p.as_posix(),'output':q.as_posix()})
 dump(fixture/'jobs.json',jobs)
 run=subprocess.run([str(engine()),'--headless','--audio-driver','Dummy','--path',str(fixture),'--script',str(fixture/'raster.gd'),'--',str(fixture/'jobs.json')],capture_output=True,text=True,timeout=180)
 assert run.returncode==0 and 'SCRIPT ERROR'not in run.stdout+run.stderr,(run.stdout+run.stderr)[-2000:]
 groups=collections.defaultdict(list)
 for r in records:groups[(r['group'],'historical'if r['stages']==['historical']else'playtest'if r['stages']==['playtest-only']else'live-and-shared')].append(r)
 sheets=[]
 for (group,stage),rows in groups.items():
  slug=''.join(c.lower()if c.isalnum()else'-'for c in group).strip('-')+'-'+stage
  for page in range(math.ceil(len(rows)/18)):
   subset=rows[page*18:(page+1)*18];canvas=Image.new('RGB',(3*384,math.ceil(len(subset)/3)*290),'#211b29');d=ImageDraw.Draw(canvas)
   for i,r in enumerate(subset):
    x=(i%3)*384;y=(i//3)*290;p=svg.get(r['path'],SNAPSHOT/r['path'])
    if p.exists():
     im=Image.open(p).convert('RGBA');im.thumbnail((225,225));tile=Image.new('RGBA',(235,235),'#b3a9ae');tile.alpha_composite(im,((235-im.width)//2,(235-im.height)//2));canvas.paste(tile,(x,y))
     nominal=min(r['nominal_box'],128);sm=Image.open(p).convert('RGBA');sm.thumbnail((nominal,nominal));canvas.paste(sm,(x+244,y+20),sm);d.text((x+242,y+157),'nominal '+str(r['nominal_box'])+'px',fill='#d5c5d9')
     if r['nominal_box']>128:d.text((x+242,y+174),'(fit for sheet)',fill='#d5c5d9')
    d.text((x+5,y+239),r['assessment']+' / '+Path(r['path']).name[:47],fill='white');d.text((x+5,y+257),r['path'][-54:],fill='#c8b5cf')
   p=REVIEW/'audit-sheets'/(slug+'-'+str(page+1).zfill(2)+'.jpg');p.parent.mkdir(exist_ok=True);canvas.save(p,quality=94,subsampling=0);sheets.append({'group':group,'stage':stage,'path':p.relative_to(REVIEW).as_posix(),'assets':[r['path']for r in subset]})
 # True literal icons, without inflating them to fill their source canvas.
 for group,box in [('Gathering ingredients',64),('Crafted offerings',112),('Familiar portraits and Grimoire',118),('Sanctuary decorations',96),('Discoveries and secrets',88)]:
  rows=[r for r in records if r['group']==group and'live-content'in r['stages']];w=8*(box+24);canvas=Image.new('RGB',(w,max(1,math.ceil(len(rows)/8))*(box+42)),'#262032');d=ImageDraw.Draw(canvas)
  for i,r in enumerate(rows):
   p=SNAPSHOT/r['path'];im=Image.open(p).convert('RGBA');im.thumbnail((box,box));x=(i%8)*(box+24);y=(i//8)*(box+42);canvas.paste(im,(x,y),im);d.text((x,y+box+4),Path(r['path']).stem[:16],fill='white')
  p=REVIEW/'audit-sheets'/('literal-'+group.split()[0].lower()+'.png');save(p,canvas);sheets.append({'group':group,'literal_box':box,'path':p.relative_to(REVIEW).as_posix(),'assets':[r['path']for r in rows]})
 dump(REVIEW/'audit-sheets.json',{'sheets':sheets,'svg_rasterized':len(jobs),'note':'All referenced assets represented, including labelled historical/playtest inputs. Nominal boxes inferred from current UI/art contracts; larger cells may be fitted on sheets. Separate literal sheets keep exact boxes. No device acceptance.'})
 # Perceptual near-match suggestions catch re-encoded copies; never auto-approve.
 def phash(p):
  gray=np.array(Image.open(p).convert('RGB').resize((32,32)).convert('L'),dtype=np.float32);dct=cv2.dct(gray)[:8,:8];return(dct>np.median(dct[1:])).flatten()
 candidates=[r for r in records if r['exists']and Path(r['path']).suffix in['.png','.webp','.jpg']and r['group']!='Keeper Atelier'];hashes=[phash(SNAPSHOT/r['path'])for r in candidates]
 rec=json.loads((REVIEW/'source-reconciliation.json').read_text(encoding="utf-8"))
 for r in rec['other_inbox']:
  if r['exact_application_matches']:continue
  h=phash(INBOX/r['source']);dist=[int(np.count_nonzero(h!=v))for v in hashes];i=int(np.argmin(dist));r['closest_perceptual_candidate']={'path':candidates[i]['path'],'hash_distance_64':dist[i],'status':'likely same illustration; compare visually before duplicate import'if dist[i]<=8 else'no close automated match'}
 dump(REVIEW/'source-reconciliation.json',rec);print('Visual audit:',len(sheets),'sheets;',len(records),'referenced assets;',len(jobs),'native SVG rasterizations')

if __name__=='__main__':main()
