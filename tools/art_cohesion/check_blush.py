"""Current compositor before/after on four skin tones, off and full amount."""
from common import *
from godot_checks import run
import shutil,re,copy

def main():
 fix=json.loads((REVIEW/'blush-correction.json').read_text(encoding='utf-8'));p=ROOT/fix['output'];dest=SNAPSHOT/fix['output'];dest.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,dest)
 run(SNAPSHOT,['--editor','--import']);meta=Path(str(dest)+'.import');text=meta.read_text(encoding='utf-8')
 for key,value in [('compress/mode','0'),('mipmaps/generate','false'),('process/size_limit','512'),('detect_3d/compress_to','0'),('process/fix_alpha_border','false'),('process/premult_alpha','false')]:text=re.sub('^'+re.escape(key)+'=.*$',key+'='+value,text,flags=re.M)
 meta.write_text(text,encoding='utf-8',newline='\n');shutil.copyfile(meta,Path(str(p)+'.import'));run(SNAPSHOT,['--editor','--import'])
 original=json.loads((SNAPSHOT/'content/keeper_portraits_painted.json').read_text(encoding='utf-8'));catalog=copy.deepcopy(original)
 skins=[[.76,.55,.45,1],[.94,.78,.66,1],[.48,.31,.25,1],[.61,.45,.76,1]];looks=[]
 for amount in [0,1]:
  for i,skin in enumerate(skins):
   appearance=copy.deepcopy(original['default_appearance']);appearance['colors']['skin']=skin;appearance['cosmetics']={'blush':{'style':'blush_soft_b3h','color':[.66,.25,.32,1],'amount':amount}};looks.append({'name':str(i)+' amount '+str(amount),'appearance':appearance})
 catalog['review_looks']=looks
 for state in ['before','after']:
  if state=='after':catalog['cosmetics']['blush']['styles'][0]['art']='res://'+fix['output']
  path=STAGE/('blush-'+state+'.json');dump(path,catalog);run(SNAPSHOT,['--script','res://tools/keeper_review_raster.gd','--',REVIEW/('blush-compositor-'+state+'.png'),'0.5','4','catalog='+path.as_posix()])
 a=np.array(Image.open(REVIEW/'blush-compositor-before.png'));b=np.array(Image.open(REVIEW/'blush-compositor-after.png'));checks=[]
 for row in [0,1]:
  for col in range(4):
   x=12+col*268;y=12+row*332;before=a[y:y+320,x:x+256];after=b[y:y+320,x:x+256];changed=np.any(before!=after,axis=2)
   if row==0:assert not np.any(changed)
   else:
    allowed=np.zeros((320,256),bool);allowed[151:170,96:111]=True;assert np.any(changed)and not np.any(changed&~allowed)
   checks.append({'skin':col,'amount':row,'changed_pixels':int(changed.sum()),'off_exact_or_changes_confined_to_documented_patch':True})
 dump(REVIEW/'blush-correction-check.json',{'passed':True,'source_sha256':fix['source_sha256'],'candidate_sha256':sha(p),'checks':checks,'import_sha256':sha(Path(str(p)+'.import')),'scope':'Actual current Godot CPU portrait compositor with isolated candidate catalogues. No app catalogue change, save use or physical/GPU acceptance. Both cheek patches and all pixels outside the source rectangle remain exact; zero-amount portraits byte-identical.'});print('Blush:8 current-compositor comparisons pass; zero amount exact; full-strength changes only in stray patch')

if __name__=='__main__':main()
