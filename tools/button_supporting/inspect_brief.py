"""Archive the Phase II brief and inspect current game facts read-only."""
from pathlib import Path
import sys,json,hashlib,subprocess,shutil
ROOT=Path(__file__).resolve().parents[2];sys.path.insert(0,str(ROOT/'.tools/button-python'))
from PIL import Image,ImageDraw
SRC=ROOT/'art-source/button_supporting';REVIEW=ROOT/'docs/art-review/button-supporting'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def dump(p,v):p.parent.mkdir(parents=True,exist_ok=True);p.write_text(json.dumps(v,indent=2)+'\n',encoding='utf-8',newline='\n')
def main():
 SRC.mkdir(parents=True,exist_ok=True);REVIEW.mkdir(parents=True,exist_ok=True)
 (SRC/'.gdignore').write_text('');(REVIEW/'.gdignore').write_text('')
 brief=Path(sys.argv[1]);dest=SRC/'DEVELOPER_BRIEF.txt'
 if dest.exists():assert sha(dest)==sha(brief)
 else:shutil.copyfile(brief,dest)
 revision=subprocess.check_output(['git','rev-parse','origin/feat/keepers-atelier'],text=True,cwd=ROOT).strip()
 catalog=json.loads(subprocess.check_output(['git','show',revision+':content/catalog.json'],cwd=ROOT))
 ids=['clover_biscuit','dreamcap_tea','ember_truffle','midnight_macaron'];recipes=[]
 for r in catalog['recipes']:
  if r['id']not in ids:continue
  r['ingredient_names']={next(x['name']for x in catalog['ingredients']if x['id']==id):n for id,n in r['requirements'].items()}
  path=r['art'].removeprefix('res://');data=subprocess.check_output(['git','show',revision+':'+path],cwd=ROOT)
  file=SRC/'existing-items'/Path(path).name;file.parent.mkdir(parents=True,exist_ok=True);file.write_bytes(data)
  r['source_art_sha256']=sha(file);r['local_art_matches_current_game']=sha(ROOT/path)==sha(file);recipes.append(r)
 dump(REVIEW/'established-recipes.json',{'read_only_application_revision':revision,'recipes':recipes,'rule':'No changes to IDs, ingredients, unlocks or quantity consumption.'})
 kit=subprocess.check_output(['git','show',revision+':docs/tales/kits/button_table.json'],cwd=ROOT);(SRC/'current-game-table-kit.json').write_bytes(kit)
 hashes={p.relative_to(ROOT).as_posix():sha(p)for p in (ROOT/'assets/tales/button_table').glob('*.png')}
 hashes.update({('art-source/button_table/'+r['path']):sha(ROOT/'art-source/button_table'/r['path'])for r in json.loads((ROOT/'art-source/button_table/manifest.json').read_text())})
 dump(REVIEW/'protected-phase-i.json',{'baseline':'86d16438805581b8afcb115ad69a1e86aa2dcb68','sha256':hashes})
 print('Archived Phase II brief; inspected four recipes; protected ten layers and fourteen masters')
if __name__=='__main__':main()
