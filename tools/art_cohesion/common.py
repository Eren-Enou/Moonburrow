"""Art-only audit/preparation helpers; no application or device mutation."""
from pathlib import Path
import sys,json,hashlib,subprocess
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'.tools/button-python'))
from PIL import Image,ImageDraw,ImageOps,ImageFilter,ImageCms
import numpy as np,cv2
REVIEW=ROOT/'docs/art-review/cohesion-2026-12-13'
SOURCE=ROOT/'art-source/cohesion-2026-12-13'
INBOX=Path('C:/Users/Aaron/CoderViber2/Moonburrow-Art-Inbox')
COLLECTION=INBOX/'Moonburrow_Hex_Velvet_Art_Inbox'
STAGE=ROOT/'.tools/art-cohesion'
SNAPSHOT=STAGE/'application'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def dump(p,v):
 p.parent.mkdir(parents=True,exist_ok=True);p.write_text(json.dumps(v,indent=2,ensure_ascii=False)+'\n',encoding='utf-8',newline='\n')
def git(*args):return subprocess.check_output(['git',*args],cwd=ROOT)
def save(p,im):
 p.parent.mkdir(parents=True,exist_ok=True);im.save(p,optimize=True)
