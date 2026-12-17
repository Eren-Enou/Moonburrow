"""Pin technical inputs and explicit development approval without changing history."""
from common import *
import csv,io
def main():
 for folder in[SOURCE,REVIEW,STAGE]:folder.mkdir(parents=True,exist_ok=True)
 for folder in[SOURCE,REVIEW]:(folder/'.gdignore').write_text('',encoding='utf-8')
 inventory=list(csv.DictReader(io.StringIO(git('show',BASE_REV+':ART_INVENTORY.csv',cwd=CENTRAL).decode('utf-8-sig'))));records=[]
 paths={'tray':'approved/morel/MOREL-04_v2.png','habitat_atlas':'review/living-dream-garden/candidate-originals/MOREL-DG-HAB_atlas-v1.png','growth_atlas':'review/living-dream-garden/candidate-originals/MOREL-DG-GROW_atlas-v1.png'}
 for name in['soil','lichen','leaf','bark','stones','flowers','amethyst','dormant','emerge','develop']:paths[name]='proofs/living-dream-garden/proofs/assets/tales/morel_dream/'+name+'.webp'
 for name,path in paths.items():
  data=git('show',BASE_REV+':'+path,cwd=CENTRAL);r=next(r for r in inventory if r['file']==path);assert hashlib.sha256(data).hexdigest()==r['sha256'];p=STAGE/'inputs'/(name+Path(path).suffix);p.parent.mkdir(exist_ok=True);p.write_bytes(data)
  records.append({'id':name,'source_revision':BASE_REV,'source_path':path,'sha256':sha(p),'local':p.relative_to(ROOT).as_posix(),'source_role':path.split('/')[0],'approval':'approved original tray'if name=='tray'else'candidate/proof habitat or growth component reused for this authorized technical preparation;not newly artistically approved','frame':list(Image.open(p).size)})
 for name in['moonbloom','wildsong','crystalroot']:
  path='review/living-dream-garden/refinement-v2/MOREL-DG-'+name+'-review-v2.png';data=git('show',REVISED_REV+':'+path,cwd=CENTRAL);local=ROOT/'art-source/morel-refinement-v2/revisions'/Path(path).name;assert data==local.read_bytes();records.append({'id':name,'source_revision':REVISED_REV,'source_path':path,'sha256':sha(local),'local':local.relative_to(ROOT).as_posix(),'source_role':'development-approved refined outcome','approval':'developer approved all three revised outcomes for development in this session;not final release approval','frame':list(Image.open(local).size)})
 dump(SOURCE/'inputs.json',{'records':records,'source_repository':'https://github.com/Eren-Enou/moonburrow-art'})
 dump(SOURCE/'approval.json',{'date':'2026-12-17','developer_text':"I approve all three revised outcomes for development. Proceed with modular preparation, tray registration and all 27 combination checks, then push the validated artwork and Claude handoff to moonburrow-art.",'scope':['moonbloom','wildsong','crystalroot'],'authorized_work':'modular preparation,tray registration,27 habitat combination checks,publish validated artwork/handoff','final_release_approval':False,'historical_review_records':'unchanged'})
 dump(REVIEW/'snapshots.json',{'date':'2026-12-17','game_art_baseline':git('rev-parse',ART_BASELINE).decode().strip(),'application':git('rev-parse','origin/feat/keepers-atelier').decode().strip(),'central_source':BASE_REV,'central_revised_outcomes':REVISED_REV,'game_art_branch':'art/morel-modular-v2','central_branch':'technical/morel-modular-v2','no_device_or_live_application_changes':True})
 # A source-only contact sheet makes the reused proof layers inspectable.
 sheet=Image.new('RGB',(4*320,4*230),'#312839');d=ImageDraw.Draw(sheet)
 for i,r in enumerate(records[:13]):
  im=Image.open(ROOT/r['local']).convert('RGBA');a=np.array(im);a[a[:,:,3]==0,:3]=0;im=Image.fromarray(a);box=im.getchannel('A').point(lambda x:255 if x>12 else 0).getbbox();im=im.crop(box)if box else im;im.thumbnail((300,195),Image.Resampling.LANCZOS);x=i%4*320;y=i//4*230;sheet.paste(im,(x+(320-im.width)//2,y),im);d.text((x+5,y+203),r['id'],fill='white')
 save(REVIEW/'source-components.jpg',sheet);print('Pinned',len(records),'sources;explicit development approval recorded')
if __name__=='__main__':main()
