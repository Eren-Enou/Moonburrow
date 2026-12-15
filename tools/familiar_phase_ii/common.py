"""Versioned Phase II art-only inputs and outputs; never app/device state."""
from pathlib import Path
import sys,json,hashlib,subprocess
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT))
sys.path.insert(0,str(ROOT/'.tools/button-python'))
from PIL import Image,ImageDraw,ImageOps,ImageFilter,ImageFont
import numpy as np,cv2
from scipy.ndimage import distance_transform_edt
CENTRAL=ROOT/'.tools/central-art-repository'
STAGE=ROOT/'.tools/familiar-phase-ii'
APP=STAGE/'application'
SOURCE=ROOT/'art-source/familiar-phase-ii'
REVIEW=ROOT/'docs/art-review/familiar-phase-ii'
OUT=ROOT/'assets/art-prepared/familiar-phase-ii-v1'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def dump(p,v):
 p.parent.mkdir(parents=True,exist_ok=True);p.write_text(json.dumps(v,indent=2,ensure_ascii=False)+'\n',encoding='utf-8',newline='\n')
def git(*args,cwd=ROOT):return subprocess.check_output(['git',*args],cwd=cwd)
def save(p,im):
 p.parent.mkdir(parents=True,exist_ok=True);im.save(p,optimize=True)
def source(path):return CENTRAL/path
def engine():
 common=Path(git('rev-parse','--path-format=absolute','--git-common-dir').decode().strip())
 return common.parent/'.tools/godot/Godot_v4.5.2-stable_win64_console.exe'
