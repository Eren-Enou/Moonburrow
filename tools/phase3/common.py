from pathlib import Path
import sys,json,hashlib,subprocess,zipfile,io
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'.tools/button-python'))
from PIL import Image,ImageDraw,ImageFilter,ImageOps,ImageFont
import numpy as np
OUT=ROOT/'docs/art-review/production-phase-iii'
STAGE=ROOT/'.tools/phase3'
APP=STAGE/'application'
ENGINEERING=Path('C:/Users/Aaron/CoderViber2/Moonburrow-worktrees/wisp-morel')
ZIP=Path('C:/Users/Aaron/CoderViber2/Moonburrow-Studio/zips/MB-0002-Morel-Production-Handoff.zip')
ZIP_SHA='c5be46efd02c909dbcddfc7315d9bc8cd494c4ec81a040bd14c850ed78e3cd07'
CENTRAL=ROOT/'.tools/central-art-repository'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def digest(b):return hashlib.sha256(b).hexdigest()
def dump(p,d):p.parent.mkdir(parents=True,exist_ok=True);p.write_text(json.dumps(d,indent=2,ensure_ascii=True)+'\n',encoding='utf-8',newline='\n')
def save(p,im):p.parent.mkdir(parents=True,exist_ok=True);im.save(p,optimize=True)
def git(*a,cwd=ROOT):return subprocess.check_output(['git',*a],cwd=cwd)
def package():
 assert sha(ZIP)==ZIP_SHA,'Official delivery ZIP checksum mismatch'
 return zipfile.ZipFile(ZIP)
def member(z,name):return z.read('MB-0002/'+name)
def engine():return Path(git('rev-parse','--path-format=absolute','--git-common-dir').decode().strip()).parent/'.tools/godot/Godot_v4.5.2-stable_win64_console.exe'

def snapshot():
 STAGE.mkdir(parents=True,exist_ok=True);OUT.mkdir(parents=True,exist_ok=True)
 head=git('rev-parse','HEAD',cwd=ENGINEERING).decode().strip()
 if not (APP/'snapshot-base.txt').exists():
  archive=git('archive','--format=zip',head,'scripts','content','assets','scenes','tests','tools','project.godot')
  with zipfile.ZipFile(io.BytesIO(archive))as z:z.extractall(APP)
  (APP/'snapshot-base.txt').write_text(head,encoding='utf-8')
 assert(APP/'snapshot-base.txt').read_text()==head,'New committed engineering checkpoint; stage into a new isolated snapshot instead of overwriting'
 dirty=git('ls-files','-m','-o','--exclude-standard',cwd=ENGINEERING).decode().splitlines()
 observed=[]
 for rel in dirty:
  p=ENGINEERING/rel
  if not p.is_file()or p.suffix not in ['.gd','.json','.png','.import','.md']:continue
  if not rel.startswith(('scripts/','content/','assets/')):continue
  before=p.read_bytes();q=APP/rel;q.parent.mkdir(parents=True,exist_ok=True);q.write_bytes(before)
  assert before==p.read_bytes(),'Engineering file changed during snapshot: '+rel
  observed.append({'path':rel,'sha256':digest(before),'state':'uncommitted; provisional read-only snapshot'})
 for record in observed:assert sha(ENGINEERING/record['path'])==record['sha256'],'Retry snapshot; concurrent edits detected'
 config=(APP/'project.godot').read_text(encoding='utf-8')
 config=config.replace('[application]','[application]\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name="Moonburrow-Technical-Art-PhaseIII"',1)
 (APP/'project.godot').write_text(config,encoding='utf-8',newline='\n')
 dump(OUT/'snapshot.json',{'branch':'feat/wisp-morel-integration','head':head,'source_worktree':str(ENGINEERING),'dirty_sources':observed,'scope':'Read-only captured resources/code, not a committed or Android-validated build. No source worktree/device writes. All Godot runs use isolated custom user data.'})
 return head
