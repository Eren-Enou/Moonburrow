"""Deterministic extraction of generated paintings, NOT a portrait generator.

Requires Pillow13 and numpy2.5 (local .tools/art-work/v3/python supported).
Sources: archived built-in image_gen PNGs and existing project-painted backdrop.
No facial warps, vector anatomy, runtime edits or hidden composite substitutes.
Run under art lease. Calls the unchanged Godot ingest tool for every layer.
"""
from pathlib import Path
import hashlib
import json
import subprocess
import sys

ROOT=Path(__file__).resolve().parents[3]
sys.path.insert(0,str(ROOT/'.tools/art-work/v3/python'))
import numpy as np
from PIL import Image, ImageOps, ImageFilter, ImageDraw

OUT=ROOT/'assets/keepers/pilot-v3'
T=OUT/'templates'
PREP=ROOT/'.tools/art-work/v3/prepared'
SIZE=(1024,1280)
BASES=['keeper_bust_v1','keeper_bust_strong']
entries=[]
commands=[]
godot=None

def write_json(path,data):
    path.parent.mkdir(parents=True,exist_ok=True)
    path.write_text(json.dumps(data,indent=2)+'\n',encoding='utf-8')

def normalize(im):
    im=im.convert('RGBA')
    fitted=ImageOps.contain(im,SIZE,Image.Resampling.LANCZOS)
    canvas=Image.new('RGBA',SIZE)
    canvas.paste(fitted,((1024-fitted.width)//2,(1280-fitted.height)//2))
    return canvas

def clean(im):
    a=np.array(im.convert('RGBA')).copy()
    # Generated alpha has occasional bright red fringe contaminants. Remove
    # only saturated-red samples, then contract the matte by one source pixel.
    red=(a[:,:,0].astype(int)>a[:,:,1].astype(int)+60)&(a[:,:,0].astype(int)>a[:,:,2].astype(int)+50)
    a[red,3]=0
    mask=Image.fromarray(a[:,:,3]).filter(ImageFilter.MinFilter(3))
    a[:,:,3]=np.minimum(a[:,:,3],np.asarray(mask))
    a[a[:,:,3]<10,3]=0
    a[a[:,:,3]==0,:3]=0
    return Image.fromarray(a)

def source(name):
    return clean(normalize(Image.open(T/('source_'+name+'.png'))))

def masked(im,mask):
    a=np.array(im).copy()
    a[:,:,3]=(a[:,:,3].astype(float)*np.asarray(mask)).clip(0,255).astype('uint8')
    return Image.fromarray(a)

def gray(im):
    alpha=im.getchannel('A')
    out=ImageOps.grayscale(im).convert('RGBA');out.putalpha(alpha)
    return out

def ink(im):
    a=np.array(im)
    lum=np.asarray(ImageOps.grayscale(im))/255.
    weight=np.clip((.43-lum)/.24,0,.8)
    out=np.zeros_like(a);out[:,:,:3]=(42,31,49)
    out[:,:,3]=(a[:,:,3]*weight).astype('uint8')
    return Image.fromarray(out)

def place(im,width,center):
    box=im.getchannel('A').getbbox()
    if box is None:raise ValueError('Empty source component')
    crop=im.crop(box)
    height=round(crop.height*width/crop.width)
    crop=crop.resize((width,height),Image.Resampling.LANCZOS)
    out=Image.new('RGBA',SIZE)
    out.paste(crop,(round(center[0]-width/2),round(center[1]-height/2)))
    return out

def normalized_ramp(im,name):
    original=PREP/(name+'_whole.png');target=PREP/(name+'_whole_ramp.png')
    im.save(original)
    cmd=[str(godot),'--headless','--audio-driver','Dummy','--path',str(ROOT),'--script',
       'docs/art-review/keeper-pilot-v3/ingest_phase_b.gd','--',str(original),str(target),'ramp']
    result=subprocess.run(cmd,cwd=ROOT,capture_output=True,text=True)
    if result.returncode or 'SCRIPT ERROR' in result.stderr:raise RuntimeError(result.stdout+result.stderr)
    commands.append({'whole_ramp_before_split':name,'result':result.stdout.splitlines()[-1]})
    return Image.open(target).convert('RGBA')

def save_layer(im,folder,name,order,channel='',prompt='none',role='color',pattern=False,normalized=False):
    folder_path=OUT/folder;folder_path.mkdir(parents=True,exist_ok=True)
    path=folder_path/(name+'.png')
    prepared=PREP/(folder+'_'+name+'.png');prepared.parent.mkdir(parents=True,exist_ok=True)
    im.save(prepared)
    cmd=[str(godot),'--headless','--audio-driver','Dummy','--path',str(ROOT),'--script',
         'docs/art-review/keeper-pilot-v3/ingest_phase_b.gd','--',str(prepared),str(path)]
    if channel and not normalized:cmd.append('ramp')
    result=subprocess.run(cmd,cwd=ROOT,capture_output=True,text=True)
    if result.returncode or 'SCRIPT ERROR' in result.stderr:raise RuntimeError(result.stdout+result.stderr)
    commands.append({'tool':'scripts/content/keeper_ingest.gd via art-local typed CLI','input':str(prepared.relative_to(ROOT)).replace('\\','/'),
                     'output':str(path.relative_to(ROOT)).replace('\\','/'),'ramp':bool(channel and not normalized),
                     'whole_ramp_preserved':normalized,
                     'result':result.stdout.splitlines()[-1]})
    final=Image.open(path).convert('RGBA')
    logical=folder_path/'logical';logical.mkdir(exist_ok=True)
    final.resize((512,640),Image.Resampling.LANCZOS).save(logical/path.name)
    resource='res://'+path.relative_to(ROOT).as_posix()
    entries.append({'file':resource,'sha256':hashlib.sha256(path.read_bytes()).hexdigest(),
      'parts':[],'role':role,'tint':'ramp' if channel else 'none','channel':channel,'bases':BASES,
      'version':'v3.1-phase-b','source':'built-in image_gen; deterministic masks/placement; keeper_ingest ramp/clean',
      'prompt_id':prompt,'template':'res://assets/keepers/pilot-v3/templates/keeper_bust_v1_master.png',
      'review':'candidate'})
    layer={'art':resource,'order':order,'channel':channel,'hair_pattern':pattern}
    if channel:layer['tint']='ramp'
    return layer

def part(id,name,slot,layers,anchors):
    for layer in layers:
        next(e for e in entries if e['file']==layer['art'])['parts'].append(id)
    return {'id':id,'name':name,'slot':slot,'layers':layers,'starter':True,'entitlement':'',
            'frame_version':1,'compatible_bases':BASES,'excludes':[],'requires_anchors':anchors}

def main():
    global godot
    common=Path(subprocess.check_output(['git','rev-parse','--path-format=absolute','--git-common-dir'],cwd=ROOT,text=True).strip())
    godot=common.parent/'.tools/godot/Godot_v4.5.2-stable_win64_console.exe'
    PREP.mkdir(parents=True,exist_ok=True)
    yy,xx=np.mgrid[:1280,:1024]
    # Measured on the normalized generated master; feature targets are placed
    # relative to its skull and adult chin, not inherited from the SVG pilot.
    anchors={'frame':[0,0],'crown':[256,108],'eye_left':[208,267],'eye_right':[304,267],
       'nose':[256,330],'cheek_left':[184,327],'cheek_right':[328,327],
       'mouth':[256,387],'ear_left':[143,306],'ear_right':[369,306],
       'neck':[256,480],'shoulders':[256,554]}
    write_json(T/'template_anchors.json',{'source_canvas':[1024,1280],'logical_canvas':[512,640],
       'anchors_logical':anchors,'safe_hair_bounds_source':[60,50,964,1230],
       'adult_head_bounds_source':[270,210,750,875],'shoulder_line_source':1108,
       'registration':'uniform contain only; strong base generated as edit of soft master',
       'feature_zone_source':[335,465,690,830],
       'accessory_zones_source':{'glasses':[270,455,755,625],'earrings':[260,650,765,750],
                                'necklace':[330,925,695,1170]}})
    parts=[];bases=[]
    ear_mask=((xx<311)|(xx>713))&(yy>515)&(yy<715)
    Image.fromarray((ear_mask*255).astype('uint8')).save(T/'ear_region_mask.png')
    for name,id in zip(['base','strong'],BASES):
        im=normalized_ramp(source(name),name);im.save(T/(id+'_master.png'))
        head=(yy<904)&~ear_mask;body=yy>=896
        layers=[]
        for label,mask,order in [('body',body,20),('head',head,50)]:
            piece=masked(im,mask)
            layers.append(save_layer(gray(piece),'base',id+'_'+label+'_skin',order,'skin','phase_b_'+name,'base',normalized=True))
            layers.append(save_layer(ink(piece),'base',id+'_'+label+'_ink',order+1,'','phase_b_'+name,'ink'))
        bases.append({'id':id,'name':'Soft adult' if name=='base' else 'Strong adult',
           'frame_version':1,'canvas':[512,640],'anchors':anchors,'layers':layers})
        for layer in layers:
            entry=next(e for e in entries if e['file']==layer['art'])
            entry['bases']=[id]
            entry['template']='res://assets/keepers/pilot-v3/templates/'+id+'_master.png'
    ears=masked(Image.open(T/'keeper_bust_v1_master.png').convert('RGBA'),ear_mask)
    parts.append(part('ears_human','Painted ears','ears',[
       save_layer(gray(ears),'ears','ears_human_color',40,'skin','phase_b_base',normalized=True),
       save_layer(ink(ears),'ears','ears_human_ink',41,'','phase_b_base','ink')],['ear_left','ear_right']))
    for name,id in [('waves','rear_waves'),('puff','rear_puff_v3')]:
        im=normalized_ramp(source(name),name)
        if name=='puff':im=place(im,680,(512,340))
        # These silhouettes are intentionally front-dominant wigs. Only the
        # crown tip sits behind the skull; arbitrary cuts through long locks
        # would make rectangular holes when body/clothing occludes the rear.
        back=yy<194
        front=yy>=186
        Image.fromarray((back*255).astype('uint8')).save(T/(name+'_back_mask.png'))
        layers=[]
        for label,mask,order in [('rear',back,10),('front',front,100)]:
            piece=masked(im,mask)
            layers.append(save_layer(gray(piece),'rear_hair',id+'_'+label+'_color',order,'hair_primary','phase_b_'+name,pattern=True,normalized=True))
        parts.append(part(id,'Flowing waves' if name=='waves' else 'Gathered coils','rear_hair',layers,['crown']))
    for name,id in [('coat','coat_open_v3'),('knit','knit_collar_v3')]:
        im=place(normalized_ramp(source(name),name),1300 if name=='knit' else 1220,(512,1050))
        # Back collar arc before skin, front lapels/collar above neck. No face is
        # painted into either garment and neither is resized per base.
        back=(yy<930) if name=='coat' else np.zeros_like(yy,dtype=bool)
        Image.fromarray((back*255).astype('uint8')).save(T/(name+'_back_mask.png'))
        layers=[]
        if masked(im,back).getchannel('A').getbbox():
            layers.append(save_layer(gray(masked(im,back)),'clothing',id+'_back_color',18,'cloth_primary','phase_b_'+name,normalized=True))
        # The open shirt collar has no connecting rear arc at this anatomy.
        # Do not create an empty layer to pretend it has a back panel.
        layers.append(save_layer(gray(masked(im,~back)),'clothing',id+'_front_color',54,'cloth_primary','phase_b_'+name,normalized=True))
        parts.append(part(id,'Open lapel coat' if name=='coat' else 'Soft knit collar','clothing',layers,['neck','shoulders']))
    face=source('faces')
    # Crop source-sheet cells; every relocation is uniform scale + translation.
    for variant in range(2):
        left=variant*512
        eyes=[]
        for side,cx in [(0,416),(1,608)]:
            cropped=face.crop((left+side*256,0,left+(side+1)*256,320))
            eye=place(cropped,132,(cx,534))
            a=np.array(eye);lum=np.asarray(ImageOps.grayscale(eye))/255.
            # Masks select existing painted pixels, never synthesize eye marks.
            iris=((xx-cx)**2/23**2+(yy-532)**2/22**2)<1
            whites=(lum>.71)&(yy>525)&(yy<558)&~iris
            dark=lum<.43
            skin=~(iris|whites|dark)
            eyes.append(save_layer(gray(masked(eye,skin)),'eyes',f'eyes_{variant}_{side}_lid',69,'skin','phase_b_faces'))
            eyes.append(save_layer(masked(eye,whites|dark),'eyes',f'eyes_{variant}_{side}_detail',70,'','phase_b_faces','detail'))
            eyes.append(save_layer(gray(masked(eye,iris)),'eyes',f'eyes_{variant}_{side}_iris',71,'eye_left' if side==0 else 'eye_right','phase_b_faces'))
        parts.append(part('eyes_knowing_v3' if variant==0 else 'eyes_bright_v3','Knowing eyes' if variant==0 else 'Bright eyes','eyes',eyes,['eye_left','eye_right']))
        for row,slot,width,center,id in [
           (1,'brows',330,(512,486),'brows_soft' if variant==0 else 'brows_slit_v3'),
           (2,'nose',110 if variant==0 else 128,(512,658),'nose_soft' if variant==0 else 'nose_broad_v3'),
           (3,'mouth',175 if variant==0 else 190,(512,774),'mouth_smirk' if variant==0 else 'mouth_grin_v3')]:
            crop=face.crop((left,row*320,left+512,(row+1)*320))
            im=place(crop,width,center)
            if slot=='brows':
                layers=[save_layer(gray(im),slot,id+'_color',75,'hair_primary','phase_b_faces')]
            elif slot=='nose':
                layers=[save_layer(ink(im),slot,id+'_ink',80,'','phase_b_faces','ink')]
            else:
                lum=np.asarray(ImageOps.grayscale(im))/255.
                # Keep painted teeth/mouth cavity/contours independent of lip.
                detail=(lum<.30)|((lum>.71)&(yy>745)&(yy<790)&(abs(xx-512)<75))
                layers=[save_layer(gray(masked(im,~detail)),slot,id+'_color',84,'lip','phase_b_faces'),
                        save_layer(masked(im,detail),slot,id+'_detail',85,'','phase_b_faces','detail')]
            parts.append(part(id,id.replace('_',' ').title(),slot,layers,[slot if slot!='brows' else 'eye_left']))
    accessories=source('accessories')
    glasses=place(accessories.crop((0,0,1024,400)),470,(512,538))
    arms=(xx<315)|(xx>710)
    parts.append(part('round_glasses','Antique round glasses','glasses',[
      save_layer(masked(glasses,arms),'glasses','round_glasses_arms',19,'','phase_b_accessories','detail'),
      save_layer(masked(glasses,~arms),'glasses','round_glasses_rims',140,'','phase_b_accessories','detail')],['eye_left','eye_right']))
    pendant=place(accessories.crop((0,400,1024,1010)),350,(512,1045))
    parts.append(part('smoky_pendant_v3','Smoky stone pendant','necklace',[
      save_layer(pendant,'necklace','smoky_pendant_detail',150,'','phase_b_accessories','detail')],['neck']))
    hoops=Image.new('RGBA',SIZE)
    for side,cx in [(0,286),(1,738)]:
        piece=place(accessories.crop((side*512,1010,(side+1)*512,1280)),44,(cx,705))
        hoops.alpha_composite(piece)
    parts.append(part('hoop_earrings','Painted gold hoops','earrings',[
      save_layer(hoops,'earrings','hoop_earrings_detail',145,'','phase_b_accessories','detail')],['ear_left','ear_right']))
    # Reuse existing project artwork, never an uncredited external texture.
    paper=ImageOps.fit(Image.open(T/'source_paper.png').convert('RGBA'),SIZE,method=Image.Resampling.LANCZOS)
    room=ImageOps.fit(Image.open(ROOT/'assets/environments/burrow-painted-v2.png').convert('RGBA'),SIZE,method=Image.Resampling.LANCZOS)
    for id,im in [('back_midnight',paper),('back_sanctuary_v3',room)]:
        parts.append(part(id,'Plum paper' if id=='back_midnight' else 'Sanctuary painting','background',[
          save_layer(im,'background',id+'_background',0,'','phase_b_paper' if id=='back_midnight' else 'none','background')],[]))
    live=json.loads((ROOT/'content/keeper_portraits.json').read_text())
    default={'version':1,'base':BASES[0],'hair_pattern':'solid','parts':{
      'background':'back_midnight','rear_hair':'rear_waves','clothing':'coat_open_v3','ears':'ears_human',
      'eyes':'eyes_knowing_v3','brows':'brows_soft','nose':'nose_soft','mouth':'mouth_smirk',
      'necklace':'smoky_pendant_v3'},'colors':live['default_appearance']['colors']}
    def palette(**values):
        colors=json.loads(json.dumps(default['colors']))
        for channel,hex in values.items():colors[channel]=[int(hex[i:i+2],16)/255 for i in (0,2,4)]+[1.]
        return colors
    default['colors']=palette(skin='c79378',hair_primary='29212f',cloth_primary='3e304a',lip='854858',eye_left='917746',eye_right='917746')
    looks=[]
    def look(name,base=BASES[0],choices=None,colors=None,pattern='solid'):
        appearance=json.loads(json.dumps(default));appearance['base']=base
        appearance['parts'].update(choices or {})
        if colors:appearance['colors']=colors
        appearance['hair_pattern']=pattern
        looks.append({'name':name,'appearance':appearance})
    look('Velvet / knowing')
    look('Warmth / bright',choices={'rear_hair':'rear_puff_v3','clothing':'knit_collar_v3','eyes':'eyes_bright_v3',
        'mouth':'mouth_grin_v3','nose':'nose_broad_v3','glasses':'round_glasses','earrings':'hoop_earrings'},
        colors=palette(skin='8c573d',hair_primary='36251e',cloth_primary='819b83',lip='8e534c'))
    look('Strong / quiet',BASES[1],{'brows':'brows_slit_v3','nose':'nose_broad_v3'},palette(skin='b77c59',hair_primary='3c2928',cloth_primary='382f43',lip='99675c'))
    look('Strong / gathered',BASES[1],{'rear_hair':'rear_puff_v3','clothing':'knit_collar_v3','glasses':'round_glasses','mouth':'mouth_grin_v3','eyes':'eyes_bright_v3'},palette(skin='99674f',hair_primary='1e1827',cloth_primary='829a89',lip='965f65'))
    look('Pale hair / light skin',colors=palette(skin='eed2b5',hair_primary='e3dccf',cloth_primary='3a344b',lip='a55c74'))
    look('Saturated split / dark skin',choices={'rear_hair':'rear_puff_v3','mouth':'mouth_grin_v3'},colors=palette(skin='674032',hair_primary='35968a',hair_secondary='d77da0',cloth_primary='75559a',lip='a56b7a',eye_left='8b944a',eye_right='659ca9'),pattern='split')
    expressions=[json.loads(json.dumps(looks[0])) for _ in range(2)]
    expressions[0]['name']='Knowing half-smile';expressions[1]['name']='Bright grin'
    expressions[1]['appearance']['parts'].update(eyes='eyes_bright_v3',mouth='mouth_grin_v3',brows='brows_slit_v3')
    combinations=[]
    for base in BASES:
        for hair in ['rear_waves','rear_puff_v3']:
            for garment in ['coat_open_v3','knit_collar_v3']:
                app=json.loads(json.dumps(default));app['base']=base
                app['parts'].update(rear_hair=hair,clothing=garment)
                combinations.append({'name':base+' / '+hair+' / '+garment,'appearance':app})
    catalog={'version':1,'provenance':'keeper-painted-pilot-v3','manifest':'res://content/keeper_portraits_v3_manifest.json',
      'bases':bases,'parts':parts,'slots':live['slots'],'hair_patterns':live['hair_patterns'],
      'default_appearance':default,'review_looks':looks,'expression_looks':expressions,'combination_looks':combinations}
    write_json(ROOT/'content/keeper_portraits_v3_pilot.json',catalog)
    write_json(ROOT/'content/keeper_portraits_v3_manifest.json',{'files':entries})
    write_json(Path(__file__).parent/'ingestion-evidence.json',{'layers':len(entries),'commands':commands,
       'transform_rule':'Only uniform component scale/translation, no face warps; extraction masks documented in recipe.',
       'dependencies':{'Pillow':'13.0.0','numpy':'2.5.5'}})
    print('Built',len(bases),'bases,',len(parts),'parts,',len(entries),'layers')

if __name__=='__main__':main()
