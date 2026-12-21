"""Reversible painterly Cup trail study; no runtime allowlist changes."""
from pathlib import Path
import hashlib, json, math, sys
ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / '.tools/button-python'))
from PIL import Image, ImageDraw, ImageFilter
import numpy as np

BASE = ROOT / '.tools/central-art-repository/approved/nyx/NYX-02_v1.png'
OUT = ROOT / 'docs/art-review/phase-v-2026-12-21/nyx'
W,H = 1586,992
REFERENCE_NODES = [(570,265),(650,280),(755,260),(740,355),(670,390),(600,355),(813,282),(818,325),(775,351)]
# Enlarge the earlier Cup shape 1.45x around its visual centre. At 480 px the
# rim and handle then remain separate from ordinary painted background stars.
NODES = [(round(694+(x-694)*1.45),round(325+(y-325)*1.45)) for x,y in REFERENCE_NODES]
BRANCHES = [[0,1,2],[2,3,4,5,0],[2,6,7,8,3]]

def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def save(im, name):
    p=OUT/name; im.save(p, optimize=True)
    return {'path':name,'sha256':sha(p),'size':list(im.size)}

def trail_segment(a,b,seed):
    ax,ay=NODES[a]; bx,by=NODES[b]
    length=math.hypot(bx-ax,by-ay)
    samples=max(16,round(length/2))
    points=[]
    for j in range(samples+1):
        t=j/samples
        # Endpoint-tapered, slow bends and small brush irregularity. No straight chord.
        offset=math.sin(math.pi*t)*(2.7*math.sin(2*math.pi*t+seed*.7)+1.2*math.sin(5*math.pi*t+seed))
        points.append((round(ax+(bx-ax)*t-(by-ay)/length*offset),
                       round(ay+(by-ay)*t+(bx-ax)/length*offset)))
    return points

def segment_layer(a,b,seed):
    mask=Image.new('L',(W,H)); draw=ImageDraw.Draw(mask)
    points=trail_segment(a,b,seed)
    draw.line(points,fill=122,width=2,joint='curve')
    for j,(x,y) in enumerate(points[2:-2:3]):
        if (j*7+seed)%11<4:
            draw.ellipse((x,y,x+1,y+1),fill=156)
    soft=mask.filter(ImageFilter.GaussianBlur(3.0)).point(lambda v:round(v*.27))
    air=Image.new('RGBA',(W,H),(220,188,133,0)); air.putalpha(soft)
    core=Image.new('RGBA',(W,H),(238,218,177,0)); core.putalpha(mask)
    return Image.alpha_composite(air,core)

def stars(active):
    large=Image.new('RGBA',(W*2,H*2)); d=ImageDraw.Draw(large)
    for index,(cx,cy) in enumerate(NODES):
        x,y=cx*2,cy*2
        lit=index in active
        radius=5 if lit else 2.5
        color=(250,231,190,226) if lit else (215,201,175,125)
        d.ellipse((x-radius,y-radius,x+radius,y+radius),fill=color)
        if lit:
            d.line((x-8,y,x+8,y),fill=(244,223,182,95),width=2)
            d.line((x,y-8,x,y+8),fill=(244,223,182,95),width=2)
    small=large.resize((W,H),Image.Resampling.LANCZOS)
    glow=Image.new('RGBA',(W,H),(222,185,126,0))
    glow.putalpha(small.getchannel('A').filter(ImageFilter.GaussianBlur(4)).point(lambda v:round(v*.27)))
    return Image.alpha_composite(glow,small)

def main():
    OUT.mkdir(parents=True,exist_ok=True)
    base=Image.open(BASE).convert('RGBA'); assert base.size==(W,H)
    segments=[(a,b) for branch in BRANCHES for a,b in zip(branch,branch[1:])]
    trail=Image.new('RGBA',(W,H))
    for k,(a,b) in enumerate(segments): trail=Image.alpha_composite(trail,segment_layer(a,b,k+1))
    records=[save(trail,'cup-trail-layer.png'),save(stars(set(range(9))),'cup-lit-stars-layer.png')]
    states=[]
    for label,count in [('unselected',0),('awakening',5),('complete',len(segments))]:
        background=base.copy(); activated=Image.new('RGBA',(W,H))
        for k,(a,b) in enumerate(segments[:count]): activated=Image.alpha_composite(activated,segment_layer(a,b,k+1))
        lit=set()
        for a,b in segments[:count]: lit.update((a,b))
        background.alpha_composite(activated); background.alpha_composite(stars(lit))
        support=(np.asarray(activated.getchannel('A'))>0)|(np.asarray(stars(lit).getchannel('A'))>0)
        assert np.array_equal(np.asarray(background)[~support],np.asarray(base)[~support])
        states.extend([save(background,f'cup-{label}-native.png'),
                       save(background.resize((640,400),Image.Resampling.LANCZOS),f'cup-{label}-640.png'),
                       save(background.resize((480,300),Image.Resampling.LANCZOS),f'cup-{label}-480.png')])
    old=ROOT/'docs/art-review/production-phase-iii/nyx/cup-default.png'
    manifest={'status':'exploratory Cup trail; Eren review required; current rigid lines rejected',
              'base':{'path':str(BASE.relative_to(ROOT)),'sha256':sha(BASE),'size':[W,H]},
              'previous_cup':{'path':str(old.relative_to(ROOT)),'sha256':sha(old)},
              'nodes':NODES,'source_study_nodes':REFERENCE_NODES,'scale_from_source_study':1.45,
              'segments':segments,'technical_layers':records,'proofs':states,
              'recipe':{'core_width_px':2,'core_alpha':122,'air_blur_px':3,'air_alpha_fraction':0.27,
                        'palette':'ivory/champagne gold','progressive_segments':True},
              'runtime_allowlist':[],'interaction_note':'Nine visual stars are an art study; keep separately accessible touch targets or larger invisible hit regions. Do not adopt earlier five-point placeholder coordinates as the Cup silhouette.'}
    (OUT/'manifest.json').write_text(json.dumps(manifest,indent=2)+'\n',encoding='utf-8')
    print(OUT)
if __name__=='__main__': main()
