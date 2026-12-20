"""Reversible Selene frame geometry proof from approved gallery pixels."""
from pathlib import Path
import hashlib, json, sys
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'.tools/button-python'))
from PIL import Image, ImageOps

OUT=ROOT/'docs/art-review/selene-frame-study'
OLD=ROOT/'docs/art-review/selene-gallery-review'
BASE=ROOT/'.tools/central-art-repository/approved/selene/SELENE-04_v1.png'
PORTRAIT=OLD/'portraits/natural.png'
MASK=OLD/'components/arch-914.png'
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def save(im,name):
    p=OUT/name; p.parent.mkdir(parents=True,exist_ok=True); im.save(p); return {'path':name,'size':list(im.size),'sha256':sha(p)}
def main():
    OUT.mkdir(parents=True,exist_ok=True)
    base=Image.open(BASE).convert('RGBA'); mask=Image.open(MASK).convert('L')
    assert base.size==mask.size==(1586,992)
    box=mask.getbbox(); assert box==(900,133,1365,740)
    # Rim includes approved gallery pixels outside the arched interior. It sits
    # above a game-rendered portrait clipped to box, including the curved top.
    rim_box=(880,100,1385,765)
    inv=mask.crop(rim_box).point(lambda a:255-a)
    rim=base.crop(rim_box); rim.putalpha(inv)
    rim_info=save(rim,'right-frame-rim.png')
    sample=Image.open(PORTRAIT).convert('RGBA')
    fitted=ImageOps.fit(sample,(box[2]-box[0],box[3]-box[1]),method=Image.Resampling.LANCZOS,centering=(.5,.5))
    layer=Image.new('RGBA',base.size);layer.alpha_composite(fitted,box[:2])
    proof=Image.alpha_composite(base,layer)
    cover=Image.new('RGBA',base.size);cover.alpha_composite(rim,rim_box[:2]);proof=Image.alpha_composite(proof,cover)
    empty_info=save(base,'empty-native.png'); snap_info=save(proof,'snapshot-native.png')
    phone_empty=save(base.resize((480,300),Image.Resampling.LANCZOS),'empty-480.png')
    phone_snap=save(proof.resize((480,300),Image.Resampling.LANCZOS),'snapshot-480.png')
    # Confirm gallery stays byte-exact outside the opening after all layers.
    import numpy as np
    diff=np.any(np.asarray(proof)!=np.asarray(base),axis=2)
    support=np.asarray(mask)>0
    assert not np.any(diff & ~support)
    record={'status':'exploratory; Eren approval pending','canvas':[1586,992],
      'opening_xywh':[900,133,465,607], 'arch_mask':{'path':str(MASK.relative_to(ROOT)),'sha256':sha(MASK),'size':[1586,992]},
      'frame_rim':{**rim_info,'top_left':[880,100],'alpha':'straight'},
      'rotation_degrees':0,'perspective':'frontal painted arches; curved upper rim',
      'draw_order':['approved fixed gallery','saved Keeper portrait clipped to opening rectangle','right-frame-rim'],
      'glass_light':'none; approved gallery supplies painted light and shadow',
      'approved_source':{'path':str(BASE.relative_to(ROOT)),'sha256':sha(BASE)},
      'synthetic_portrait':{'path':str(PORTRAIT.relative_to(ROOT)),'sha256':sha(PORTRAIT)},
      'proofs':[empty_info,snap_info,phone_empty,phone_snap], 'outside_opening_pixels_exact':True,
      'runtime_allowlist':[]}
    (OUT/'manifest.json').write_text(json.dumps(record,indent=2)+'\n',encoding='utf-8')
if __name__=='__main__': main()
