"""Deterministic left-frame registration guide. No portrait is generated."""
from pathlib import Path
import hashlib, json, sys
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'.tools/button-python'))
from PIL import Image, ImageDraw, ImageFilter
import numpy as np

BASE=ROOT/'.tools/central-art-repository/approved/selene/SELENE-04_v1.png'
MASK=ROOT/'docs/art-review/selene-gallery-review/components/arch-445.png'
OUT=ROOT/'docs/art-review/phase-v-2026-12-21/selene-portrait-intake'

def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def save(name,image):
    path=OUT/name;image.save(path,optimize=True)
    return {'path':name,'sha256':sha(path),'dimensions':list(image.size)}

def main():
    OUT.mkdir(parents=True,exist_ok=True)
    assert sha(BASE)=='69dac90c9b243360ee9baa7daeabb0d18b6996c580e1a3ab0d121a9661cd881a'
    assert sha(MASK)=='c05fab7a7865a206d73ccaccdcf56f032c0fbc92592de60f60fb732dd875a669'
    base=Image.open(BASE).convert('RGBA')
    mask=Image.open(MASK).convert('L')
    assert base.size==mask.size==(1586,992)
    binary=mask.point(lambda v:255 if v>=250 else 0)
    safe=binary.filter(ImageFilter.MinFilter(33)) # 16 source-pixel interior inset
    outer_box=list(mask.getbbox());safe_box=list(safe.getbbox())
    assert outer_box==[319,133,784,740]
    # The guide is a review overlay only. The actual safe boundary is supplied
    # as an aligned L mask; painted ears must follow the arched apex, not a box.
    tint=Image.new('RGBA',base.size,(70,165,116,0))
    tint.putalpha(safe.point(lambda v:round(v*.18)))
    guide=Image.alpha_composite(base,tint)
    draw=ImageDraw.Draw(guide)
    draw.rectangle((410,245,690,520),outline=(245,212,128,255),width=3)
    draw.rectangle((365,515,735,710),outline=(180,218,239,255),width=3)
    draw.line((550,166,550,716),fill=(246,228,191,185),width=2)
    draw.text((20,18),'SELENE LEFT PORTRAIT — REGISTRATION ONLY',fill=(255,235,198,255))
    draw.text((20,44),'Gold: face/head target  |  Blue: shoulders  |  Green: 16 px safe mask',fill=(255,235,198,255))
    proofs=[save('left-safe-16px.png',safe),save('left-registration-guide-native.png',guide),
            save('left-registration-guide-480.png',guide.resize((480,300),Image.Resampling.LANCZOS))]
    manifest={'status':'creative source intake guide; no replacement portrait created',
              'canvas':[1586,992],'origin':'top-left, x right, y down',
              'approved_gallery':{'path':BASE.relative_to(ROOT).as_posix(),'sha256':sha(BASE)},
              'left_arch':{'path':MASK.relative_to(ROOT).as_posix(),'sha256':sha(MASK),'outer_bbox':outer_box,
                           'safe_inset_px':16,'safe_bbox':safe_box,
                           'mask_rule':'threshold >=250 then 33x33 minimum filter; use supplied exact safe mask'},
              'face_head_target':[410,245,690,520], 'shoulders_target':[365,515,735,710],
              'center_x':550,'right_arch_reference':[900,133,1365,740],
              'painted_source_required':True,'proofs':proofs}
    (OUT/'manifest.json').write_text(json.dumps(manifest,indent=2)+'\n',encoding='utf-8')
    print(OUT)
if __name__=='__main__':main()
