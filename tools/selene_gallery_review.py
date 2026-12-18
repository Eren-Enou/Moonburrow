"""Fresh current-catalogue portraits in preserved Selene paintings; review only."""
from pathlib import Path
import sys, subprocess, json, hashlib, io, zipfile, re, shutil
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'.tools/button-python'))
from PIL import Image,ImageDraw,ImageFilter,ImageOps
import numpy as np
from scipy.ndimage import label
STAGE=ROOT/'.tools/selene-gallery-review'
APP=STAGE/'application'
OUT=ROOT/'docs/art-review/selene-gallery-review'
CENTRAL=ROOT/'.tools/central-art-repository'
REV='ce249a8796864cd3a9e442170808c7eebd9aa6a1'

def git(*args): return subprocess.check_output(['git',*args],cwd=ROOT)
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def dump(p,d): p.parent.mkdir(parents=True,exist_ok=True);p.write_text(json.dumps(d,indent=2)+'\n',encoding='utf-8')
def save(p,im):p.parent.mkdir(parents=True,exist_ok=True);im.save(p,optimize=True)
def run_engine(args):
    common=Path(git('rev-parse','--path-format=absolute','--git-common-dir').decode().strip())
    engine=common.parent/'.tools/godot/Godot_v4.5.2-stable_win64_console.exe'
    log=STAGE/('engine-'+str(len(list(STAGE.glob('engine-*.log'))))+'.log')
    with log.open('w',encoding='utf-8') as stream:
        p=subprocess.run([str(engine),'--headless','--audio-driver','Dummy','--path',str(APP)]+args,stdout=stream,stderr=subprocess.STDOUT,timeout=180)
    text=log.read_text(encoding='utf-8',errors='replace')
    assert p.returncode==0 and not any(x in text for x in ['SCRIPT ERROR','Parse Error','Could not rasterize','Could not read dye mask']),text[-5000:]

def portraits():
    catalog=git('show',REV+':content/keeper_portraits_painted.json')
    data=json.loads(catalog)
    refs=sorted(set(re.findall(r'res://([^"\s]+\.(?:png|webp|svg))',catalog.decode())))
    archive=git('archive','--format=zip',REV,'scripts','content','tools/keeper_review_raster.gd',*refs)
    APP.mkdir(parents=True,exist_ok=True)
    with zipfile.ZipFile(io.BytesIO(archive)) as z:z.extractall(APP)
    (APP/'project.godot').write_text('config_version=5\n[application]\nconfig/name="SeleneGalleryArtReview"\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name="Selene-Gallery-ArtReview"\n[rendering]\nrenderer/rendering_method="gl_compatibility"\n',encoding='utf-8')
    names=['Natural','Romantic','Gothic','Alternative']
    run_engine(['--editor','--import'])
    run_engine(['--script','res://tools/keeper_review_raster.gd','--',str(STAGE/'keeper-sheet.png'),'1','4','catalog=res://content/keeper_portraits_painted.json',*names])
    sheet=Image.open(STAGE/'keeper-sheet.png').convert('RGBA')
    assert sheet.size==(2108,664),sheet.size
    results=[]
    for i,name in enumerate(names):
        im=sheet.crop((12+i*524,12,12+i*524+512,652))
        path=OUT/'portraits'/(name.lower()+'.png');save(path,im)
        look=next(x for x in data['review_looks'] if x['name']==name)
        results.append({'name':name,'file':path.relative_to(OUT).as_posix(),'sha256':sha(path),'appearance':look['appearance']})
    return results,refs

def compose(looks):
    gallery_path=CENTRAL/'approved/selene/SELENE-04_v1.png'
    ornament_path=CENTRAL/'approved/selene/SELENE-05_v2.png'
    assert sha(gallery_path)=='69dac90c9b243360ee9baa7daeabb0d18b6996c580e1a3ab0d121a9661cd881a'
    assert sha(ornament_path)=='4933ae2d36b9bab2623226239db225b61129f49b3c7076f3d9c38fca35eb5027'
    base=Image.open(gallery_path).convert('RGBA');assert base.size==(1586,992)
    masks=[];boxes=[]
    for cx in [445,914]:
        # Same bounded arched-interior study as Phase II, at native source size.
        sx,sy=1586/1280,992/801
        points=[((cx+187*np.cos(t))*sx,(250+142*np.sin(t))*sy) for t in np.linspace(np.pi,2*np.pi,160)]
        points += [((cx+187)*sx,597*sy),((cx-187)*sx,597*sy)]
        hi=Image.new('L',(1586*4,992*4));ImageDraw.Draw(hi).polygon([(round(x*4),round(y*4)) for x,y in points],fill=255)
        mask=hi.resize(base.size,Image.Resampling.LANCZOS)
        # Remove resampling support outside the explicitly bounded interior.
        mask=mask.point(lambda a:0 if a<8 else a)
        save(OUT/'components'/('arch-'+str(cx)+'.png'),mask)
        masks.append(mask);boxes.append(mask.getbbox())
    raw=Image.open(ornament_path).convert('RGBA');arr=np.array(raw)
    components,count=label(arr[:,:,3]>=24);sizes=np.bincount(components.ravel());sizes[0]=0;main=sizes.argmax()
    ys,xs=np.where(components==main);crop=(max(0,int(xs.min())-4),max(0,int(ys.min())-4),min(raw.width,int(xs.max())+5),min(raw.height,int(ys.max())+5))
    # Keep only the silhouette connected to the actual crescent; remove source padding specks.
    supported=Image.fromarray((components==main).astype('uint8')*255).filter(ImageFilter.MaxFilter(9))
    arr[np.array(supported)==0]=0
    clean=Image.fromarray(arr).crop(crop);clean.thumbnail((96,82),Image.Resampling.LANCZOS)
    crescent=Image.new('RGBA',base.size);at=(839-clean.width//2,851-clean.height);crescent.alpha_composite(clean,at)
    shadow=Image.new('RGBA',base.size);draw=ImageDraw.Draw(shadow);draw.ellipse((at[0]-5,846,at[0]+clean.width+5,858),fill=(31,20,36,85));shadow=shadow.filter(ImageFilter.GaussianBlur(3))
    save(OUT/'components/crescent.png',clean);save(OUT/'components/crescent-contact-shadow.png',shadow)
    records=[]
    for name,pair in [('natural-romantic',(0,1)),('gothic-alternative',(2,3)),('romantic-natural',(1,0))]:
        im=base.copy();support=np.zeros((992,1586),bool)
        for i,pick in enumerate(pair):
            portrait=Image.open(OUT/looks[pick]['file']).convert('RGBA');box=boxes[i]
            fitted=ImageOps.fit(portrait,(box[2]-box[0],box[3]-box[1]),method=Image.Resampling.LANCZOS,centering=(.5,.5))
            layer=Image.new('RGBA',base.size);layer.paste(fitted,box[:2]);layer.putalpha(masks[i]);im.alpha_composite(layer);support|=np.array(masks[i])>0
        im.alpha_composite(shadow);im.alpha_composite(crescent);support|=np.array(shadow)[:,:,3]>0;support|=np.array(crescent)[:,:,3]>0
        assert np.array_equal(np.array(im)[~support],np.array(base)[~support])
        path=OUT/('SELENE-'+name+'.png');save(path,im)
        for width in [533,363]:save(OUT/'mobile'/(name+'-'+str(width)+'.png'),im.resize((width,round(992*width/1586)),Image.Resampling.LANCZOS))
        records.append({'id':name,'keepers':[looks[x]['name'] for x in pair],'file':path.name,'sha256':sha(path),'outside_overlay_pixels_exact':True})
    dump(OUT/'registration.json',{'canvas':list(base.size),'arch_boxes':boxes,'mask_convention':'native pixels; bounded antialiased interiors; frame painting outside masks preserved','crescent_source_crop':list(crop),'crescent_size':list(clean.size),'crescent_at':list(at),'crescent_contact_y':851,'crescent_shadow':'independent local ellipse, 3px blur; proposed not approved','records':records,'status':'artistic review only; not application integration'})

def main():
    OUT.mkdir(parents=True,exist_ok=True);STAGE.mkdir(parents=True,exist_ok=True)
    looks,refs=portraits();compose(looks)
    dump(OUT/'portrait-provenance.json',{'application_revision':REV,'catalog':'content/keeper_portraits_painted.json','renderer':'tools/keeper_review_raster.gd','catalog_sha256':hashlib.sha256(git('show',REV+':content/keeper_portraits_painted.json')).hexdigest(),'renderer_sha256':hashlib.sha256(git('show',REV+':tools/keeper_review_raster.gd')).hexdigest(),'looks':looks,'asset_paths':refs,'private_save_access':False,'scope':'Fresh actual current application CPU compositor; synthetic catalogue appearances; current painted catalogue remains provisional playtest art, not final release acceptance'})
    (OUT/'.gdignore').touch()
    print('Selene: four fresh current-catalogue portraits; three gallery composites and six mobile previews; source paintings untouched.')

if __name__=='__main__':main()
