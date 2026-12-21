"""Three reversible visibility treatments on approved portrait Starfall.

This is a Cup-like technical placement study, not an outcome or runtime asset.
"""
from pathlib import Path
import hashlib,json,math,sys
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'.tools/button-python'))
from PIL import Image,ImageDraw,ImageFilter
import numpy as np

BASE=ROOT/'docs/art-review/production-2026-12-19/nyx/starfall-current-reference.png'
OUT=ROOT/'docs/art-review/phase-v-2026-12-21/nyx-starfall-visibility'
W,H=1190,1322
# Authored for Starfall's open middle sky. This is NOT a scale/translation of
# the earlier NYX-02 prototype points, and has no approved story identifier.
NODES=[(420,360),(535,375),(705,345),(715,475),(610,520),(465,480),
       (805,365),(850,425),(795,485)]
BRANCHES=[[0,1,2],[2,3,4,5,0],[2,6,7,8,3]]
SEGMENTS=[(a,b) for branch in BRANCHES for a,b in zip(branch,branch[1:])]
TREATMENTS={
 'A-baseline':{'line_width':2.0,'line_alpha':118,'air_radius':3.0,'air_fraction':.24,
               'star_radius':3.0,'star_alpha':200,'halo_radius':11,'halo_alpha':75,'halo_blur':4.5},
 'B-moderate':{'line_width':2.6,'line_alpha':185,'air_radius':3.8,'air_fraction':.34,
               'star_radius':4.5,'star_alpha':235,'halo_radius':14,'halo_alpha':100,'halo_blur':5.4},
 'C-diffused':{'line_width':2.5,'line_alpha':168,'air_radius':4.3,'air_fraction':.34,
               'star_radius':5.9,'star_alpha':248,'halo_radius':23,'halo_alpha':125,'halo_blur':10.0},
}

def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def save(image,name):
    path=OUT/name;image.save(path,optimize=True)
    record={'path':name,'sha256':sha(path),'size':list(image.size)}
    if image.mode=='RGBA':
        alpha=np.asarray(image.getchannel('A'))
        record['alpha']={'zero':int(np.count_nonzero(alpha==0)),
                         'partial':int(np.count_nonzero((alpha>0)&(alpha<255))),
                         'opaque':int(np.count_nonzero(alpha==255))}
    return record

def path_points(a,b,seed,nodes=NODES):
    ax,ay=nodes[a];bx,by=nodes[b];length=math.hypot(bx-ax,by-ay)
    count=max(25,round(length/1.4));points=[]
    for i in range(count+1):
        t=i/count
        # Gentle low-frequency bends and directional brush jitter taper to
        # the stars. Deterministic; no modern perfect polygon connector.
        bend=math.sin(math.pi*t)*(3.5*math.sin(2*math.pi*t+seed*.59)+1.25*math.sin(6*math.pi*t+seed*.27))
        points.append((ax+(bx-ax)*t-(by-ay)/length*bend,
                       ay+(by-ay)*t+(bx-ax)/length*bend))
    return points

def line_segment(a,b,seed,p,nodes=NODES):
    scale=3;ink=Image.new('L',(W*scale,H*scale));draw=ImageDraw.Draw(ink)
    points=[(round(x*scale),round(y*scale)) for x,y in path_points(a,b,seed,nodes)]
    # Tiny deterministic gaps keep the stroke from reading as a UI ruler.
    for j,(start,end) in enumerate(zip(points,points[1:])):
        if j%43 not in (12,13):
            alpha=round(p['line_alpha']*(.84+.16*math.sin(j*.19+seed)**2))
            draw.line((start,end),fill=alpha,width=round(p['line_width']*scale))
    ink=ink.resize((W,H),Image.Resampling.LANCZOS)
    air=Image.new('RGBA',(W,H),(223,188,135,0))
    air.putalpha(ink.filter(ImageFilter.GaussianBlur(p['air_radius'])).point(
        lambda v:round(v*p['air_fraction'])))
    core=Image.new('RGBA',(W,H),(244,222,180,0));core.putalpha(ink)
    return Image.alpha_composite(air,core)

def star_layer(lit,p,nodes=NODES):
    scale=3;ink=Image.new('L',(W*scale,H*scale));draw=ImageDraw.Draw(ink)
    halo_mask=Image.new('L',(W,H));halo_draw=ImageDraw.Draw(halo_mask)
    for index in range(len(nodes)):
        cx,cy=nodes[index];x=cx*scale;y=cy*scale
        active=index in lit
        radius=(p['star_radius'] if active else 2.6)*scale
        opacity=p['star_alpha'] if active else 160
        draw.ellipse((x-radius,y-radius,x+radius,y+radius),fill=opacity)
        halo_radius=p['halo_radius'] if active else 11
        halo_alpha=p['halo_alpha'] if active else 58
        halo_draw.ellipse((cx-halo_radius,cy-halo_radius,cx+halo_radius,cy+halo_radius),fill=halo_alpha)
        if active:
            # Softly directional small painted glints, never an eight-point UI icon.
            draw.line((x-7*scale,y,x+7*scale,y),fill=round(opacity*.38),width=scale)
            draw.line((x,y-5*scale,x,y+5*scale),fill=round(opacity*.30),width=scale)
    ink=ink.resize((W,H),Image.Resampling.LANCZOS)
    glow=Image.new('RGBA',(W,H),(229,189,132,0))
    glow.putalpha(halo_mask.filter(ImageFilter.GaussianBlur(p['halo_blur'])))
    core=Image.new('RGBA',(W,H),(255,233,190,0));core.putalpha(ink)
    return Image.alpha_composite(glow,core)

def main():
    OUT.mkdir(parents=True,exist_ok=True)
    assert sha(BASE)=='0cbaeb02c92b0991a92705e97db4298fc30e05c94971210c2e209876536456cd'
    base=Image.open(BASE).convert('RGBA');assert base.size==(W,H)
    proof=[];layers=[]
    for treatment,p in TREATMENTS.items():
        segments=[line_segment(a,b,i+1,p) for i,(a,b) in enumerate(SEGMENTS)]
        all_trails=Image.new('RGBA',(W,H))
        for segment in segments:all_trails=Image.alpha_composite(all_trails,segment)
        layers.extend([save(all_trails,f'{treatment}-trails.png'),
                       save(star_layer(set(range(9)),p),f'{treatment}-stars-lit.png')])
        for state,count in [('unselected',0),('awakening',5),('complete',len(SEGMENTS))]:
            trails=Image.new('RGBA',(W,H));lit=set()
            for i,(a,b) in enumerate(SEGMENTS[:count]):
                trails=Image.alpha_composite(trails,segments[i]);lit.update((a,b))
            stars=star_layer(lit,p)
            composite=base.copy();composite.alpha_composite(trails);composite.alpha_composite(stars)
            support=(np.asarray(trails.getchannel('A'))>0)|(np.asarray(stars.getchannel('A'))>0)
            assert np.array_equal(np.asarray(composite)[~support],np.asarray(base)[~support])
            proof.extend([save(composite,f'{treatment}-{state}-native.png'),
                          save(composite.resize((480,533),Image.Resampling.LANCZOS),f'{treatment}-{state}-480.png'),
                          save(composite.resize((363,403),Image.Resampling.LANCZOS),f'{treatment}-{state}-363.png')])
    bounds=[min(x for x,y in NODES),min(y for x,y in NODES),
            max(x for x,y in NODES),max(y for x,y in NODES)]
    assert bounds==[420,345,850,520] and bounds[3]<600
    grid=Image.new('RGB',(363*3,435*3),(27,22,42));labels=ImageDraw.Draw(grid)
    for row,state in enumerate(('unselected','awakening','complete')):
        for col,treatment in enumerate(TREATMENTS):
            left=col*363;top=row*435
            labels.text((left+10,top+10),f'{treatment} / {state}',fill=(243,222,184))
            grid.paste(Image.open(OUT/f'{treatment}-{state}-363.png').convert('RGB'),(left,top+32))
    comparison=save(grid,'A-B-C-states-comparison-363.png')
    nearest=min((math.dist(a,b),i,j) for i,a in enumerate(NODES) for j,b in enumerate(NODES) if i<j)
    manifest={'status':'Starfall visibility comparison; no final constellation identity or runtime selection',
              'source':{'path':BASE.relative_to(ROOT).as_posix(),'sha256':sha(BASE),'size':[W,H]},
              'canvas':[W,H],'origin':'top-left source pixels, x right/y down',
              'nodes':NODES,'branches':BRANCHES,'ordered_segments':SEGMENTS,
              'technical_bounds':bounds,
              'nearest_visual_nodes':{'indices':[nearest[1],nearest[2]],'source_px':nearest[0],
                                      'at_363_width_px':round(nearest[0]*363/W,2),
                                      'direct_nine_target_warning':'Too close for separate conventional phone touch targets; Claude must define grouped or sequential accessible interaction independently.'},
              'composition_note':'Upper-middle sky; below the main comet trail, above the horizon and dialogue/foreground zone. NYX-02 uses independent coordinates.',
              'treatments':TREATMENTS,'draw_order':['approved Starfall','activated trails','dim or lit stars'],
              'states':{'unselected':0,'awakening':5,'complete':len(SEGMENTS)},
              'transparent_layers':layers,'proofs':proof,'comparison_sheet':comparison,'runtime_allowlist':[],
              'touch_regions':'not defined by these visual nodes; Claude interaction contract requested in Studio MSG-0068'}
    (OUT/'manifest.json').write_text(json.dumps(manifest,indent=2)+'\n',encoding='utf-8')
    print(OUT)
if __name__=='__main__':main()
