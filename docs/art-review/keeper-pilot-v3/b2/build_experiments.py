"""B2: extract actual generated skin/feature context, no procedural illustration.

Run under the art lease. Pillow13/numpy2.5; shared Godot4.5.2 headless Dummy.
Preserves A/B checkpoints. Outputs TWO separate candidate catalogues under b2.
Both use existing multi-layer/ramp behavior; hybrid alone makes nose optional
in its experimental data profile. No live/schema/runtime/saved-ID edits.
"""
from pathlib import Path
import copy
import hashlib
import json
import subprocess
import sys

ROOT=Path(__file__).resolve().parents[4]
sys.path.insert(0,str(ROOT/'.tools/art-work/v3/python'))
import numpy as np
from PIL import Image, ImageOps, ImageFilter

OUT=Path(__file__).resolve().parent
ASSET=ROOT/'assets/keepers/pilot-v3/b2'
PREP=ROOT/'.tools/art-work/v3/b2'
SIZE=(1024,1280)
YY,XX=np.mgrid[:1280,:1024]
BASES=['keeper_bust_v1','keeper_bust_b2_broad']
FILES={};COMMANDS=[];GODOT=None

def dump(p,d):
    p.parent.mkdir(parents=True,exist_ok=True)
    p.write_text(json.dumps(d,indent=2)+'\n',encoding='utf-8')

def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()

def rgba(a):return Image.fromarray(np.clip(a,0,255).astype('uint8'))

def normalized(im):
    fitted=ImageOps.contain(im.convert('RGBA'),SIZE,Image.Resampling.LANCZOS)
    out=Image.new('RGBA',SIZE);out.paste(fitted,((1024-fitted.width)//2,(1280-fitted.height)//2))
    a=np.array(out)
    # Only extreme non-skin edge contaminants; do not apply B's red test to
    # real warm cheeks/lips. Preserve untouched native source archives.
    bad=((a[:,:,0]>225)&(a[:,:,1]<60)&(a[:,:,2]<60))|((a[:,:,0]>225)&(a[:,:,1]>200)&(a[:,:,2]<60))
    a[bad,3]=0
    a[:,:,3]=np.minimum(a[:,:,3],np.asarray(Image.fromarray(a[:,:,3]).filter(ImageFilter.MinFilter(3))))
    a[a[:,:,3]<10,3]=0;a[a[:,:,3]==0,:3]=0
    return rgba(a)

def source(name):return normalized(Image.open(ASSET/'templates'/(name+'_source.png')))

def lum(im):return np.asarray(ImageOps.grayscale(im)).astype(float)/255

def masked(im,mask):
    a=np.array(im).copy();a[:,:,3]=(a[:,:,3]*np.clip(mask,0,1)).astype('uint8')
    return rgba(a)

def ellipse(cx,cy,rx,ry,feather=.28):
    d=np.sqrt(((XX-cx)/rx)**2+((YY-cy)/ry)**2)
    t=np.clip((1-d)/feather,0,1)
    return t*t*(3-2*t)

def box(x0,y0,x1,y1,blur=8):
    a=((XX>=x0)&(XX<x1)&(YY>=y0)&(YY<y1)).astype('uint8')*255
    return np.asarray(Image.fromarray(a).filter(ImageFilter.GaussianBlur(blur)))/255

def tone(im,median,mask=None):
    v=lum(im)
    v=np.where(v<=median,v*.5/median,.5+(v-median)*.5/(1-median))
    a=np.array(im).copy();a[:,:,:3]=(np.clip(v,0,1)*255).astype('uint8')[:,:,None]
    out=rgba(a)
    return masked(out,mask) if mask is not None else out

def skin_tone(im,mask=None):
    # Invert the unchanged shader's luminance response at the controlled
    # medium reference. Median normalization alone raises source shadows and
    # compresses highlights. Other complexions remain recolors, not exact
    # source-luminance reconstructions.
    c=np.array([188,128,99])/255;w=np.array([.299,.587,.114])
    low=float((c*np.array([.32,.28,.42]))@w)
    mid=float(c@w);high=float((c*.4+.6)@w)
    v=lum(im)
    mapped=np.where(v<mid,.5*(v-low)/(mid-low),.5+.5*(v-mid)/(high-mid))
    a=np.array(im).copy();a[:,:,:3]=(np.clip(mapped,0,1)*255).astype('uint8')[:,:,None]
    out=rgba(a)
    return masked(out,mask) if mask is not None else out

def undertone(im,mask,median_chroma):
    a=np.array(im).astype(float);rgb=a[:,:,:3]/255;v=lum(im)
    residue=(rgb-v[:,:,None])-median_chroma
    strength=np.clip(.02+np.max(np.abs(residue),axis=2)*2.2,0,.16)
    # Keep actual authored RGB. Boosted neutral-centered residues produced
    # cyan artifacts that never existed in the source painting.
    a[:,:,:3]=rgb*255;a[:,:,3]*=strength*np.clip(mask,0,1)
    return rgba(a)

def layer(im,folder,name,order,channel='',role='color',prompt='none',base_ids=BASES,chroma=False):
    p=ASSET/folder/(name+'.png');p.parent.mkdir(parents=True,exist_ok=True)
    pre=PREP/(name+'.png');pre.parent.mkdir(parents=True,exist_ok=True);im.save(pre)
    # Fast repeatable builds: reuse only exact prepared input bytes and a
    # matching previously ingested output. Never skip based on a filename alone.
    marker=pre.with_suffix('.cache.json');fingerprint=sha(pre)
    cached=json.loads(marker.read_text()) if marker.exists() else {}
    if not(p.exists() and cached.get('input')==fingerprint and cached.get('output')==sha(p)):
        command=[str(GODOT),'--headless','--audio-driver','Dummy','--path',str(ROOT),'--script',
                 'docs/art-review/keeper-pilot-v3/ingest_phase_b.gd','--',str(pre),str(p)]
        result=subprocess.run(command,cwd=ROOT,capture_output=True,text=True)
        if result.returncode or 'SCRIPT ERROR' in result.stdout+result.stderr:raise RuntimeError(result.stdout+result.stderr)
        dump(marker,{'input':fingerprint,'output':sha(p)})
    final=Image.open(p).convert('RGBA')
    logical=p.parent/'logical';logical.mkdir(exist_ok=True)
    final.resize((512,640),Image.Resampling.LANCZOS).save(logical/p.name)
    res='res://'+p.relative_to(ROOT).as_posix()
    FILES[res]={'file':res,'sha256':sha(p),'parts':[],'role':role,'tint':'ramp' if channel else 'none',
       'channel':channel,'bases':base_ids,'version':'v3-b2','source':'built-in image_gen; documented contextual masks/calibration; shared ingest fit/clean',
       'prompt_id':prompt,'template':'res://assets/keepers/pilot-v3/b2/templates/'+('identity02' if base_ids==[BASES[1]] else 'identity01')+'_source.png','review':'candidate'}
    item={'art':res,'order':order,'channel':channel,'hair_pattern':False}
    if channel:item['tint']='ramp'
    if chroma:item['b2_chroma']=True
    COMMANDS.append({'file':res,'sha256':sha(p),'input_sha256':fingerprint,'operation':'shared fit/clean; identity-wide tone mapping prepared before masks'})
    return item

def part(id,name,slot,layers,bases=BASES,anchors=None):
    return {'id':id,'name':name,'slot':slot,'layers':layers,'starter':True,'entitlement':'','frame_version':1,
            'compatible_bases':bases,'excludes':[],'requires_anchors':anchors or []}

def palette(skin='bc8063',hair='2b2233',cloth='3e304a',lip='985e60',left='887342',right=None):
    def c(h):return [int(h[i:i+2],16)/255 for i in (0,2,4)]+[1.]
    return {'skin':c(skin),'hair_primary':c(hair),'hair_secondary':c('b47b9a'),
            'cloth_primary':c(cloth),'lip':c(lip),'eye_left':c(left),'eye_right':c(right or left)}

def main():
    global GODOT
    common=Path(subprocess.check_output(['git','rev-parse','--path-format=absolute','--git-common-dir'],cwd=ROOT,text=True).strip())
    GODOT=common.parent/'.tools/godot/Godot_v4.5.2-stable_win64_console.exe'
    old=json.loads((ROOT/'content/keeper_portraits_v3_pilot.json').read_text())
    old_manifest={e['file']:e for e in json.loads((ROOT/'content/keeper_portraits_v3_manifest.json').read_text())['files']}
    ear_region=((XX<311)|(XX>713))&(YY>515)&(YY<715)
    Image.fromarray((ear_region*255).astype('uint8')).save(ASSET/'templates/ear_region_mask.png')
    identities=[]
    for i in range(2):
        id=f'identity0{i+1}';base=BASES[i]
        calm=source(id);smile=source(id+'_smile');blank=source(id+'_blank')
        roi=(XX>350)&(XX<675)&(YY>430)&(YY<850)
        median=float(np.median(lum(calm)[roi]));rgb=np.array(calm)[:,:,:3]/255
        chroma=np.median((rgb-lum(calm)[:,:,None])[roi],axis=0)
        cx=[403,608];cy=[530,523] if i==0 else [525,519]
        eye_core=np.maximum(ellipse(cx[0],cy[0]+2,56,16,.20),ellipse(cx[1],cy[1]+2,55,16,.20))
        eyes_context=np.maximum(ellipse(cx[0],cy[0]+3,99,79,.38),ellipse(cx[1],cy[1]+3,99,79,.38))
        brow_zone=np.maximum(box(328,439,476,495),box(535,427,687,486))
        nose_mask=ellipse(508,643 if i==0 else 630,110,146,.32)*(1-eye_core)
        mouth_y=737 if i==0 else 725
        mouth_context=ellipse(510,mouth_y+6,154,115,.40)
        face_context=ellipse(510,644,254,265,.22)*(1-ear_region)
        anchors={'frame':[0,0],'crown':[256,108],'eye_left':[cx[0]/2,cy[0]/2],
          'eye_right':[cx[1]/2,cy[1]/2],'nose':[254,328 if i==0 else 319],
          'mouth':[255,mouth_y/2],'ear_left':[143,306],'ear_right':[369,306],
          'cheek_left':[184,327],'cheek_right':[328,327],'neck':[256,480],'shoulders':[256,554]}
        feature_sets=[]
        for expr,im in [('calm',calm),('smile',smile)]:
            a=np.array(im).astype(float)/255;v=lum(im)
            brow_hair=np.clip((.43-v)/.14,0,1)*brow_zone
            # Source-derived color ratio separates berry/brown lip pigment from
            # orange skin. A soft anatomical ROI prevents selecting cheeks.
            ratio=(a[:,:,0]-a[:,:,1])/np.maximum(.025,a[:,:,0]-a[:,:,2])
            lips=ellipse(510,mouth_y,105,46,.28)*np.clip((ratio-.80)/.13,0,1)
            oral=ellipse(510,mouth_y-3,91,14,.30)
            mouth_fixed=oral*((v>.64)|(v<.23))
            iris_masks=[]
            for x,y in zip(cx,cy):
                iris=ellipse(x,y,20,19,.12)*eye_core
                # Keep pupils and catchlights actual untinted painted pixels.
                iris*=np.clip((v-.20)/.10,0,1)*np.clip((.72-v)/.13,0,1)
                iris_masks.append(iris)
            iris_union=np.maximum(*iris_masks)
            skin_chroma=(1-eye_core)*(1-lips)*(1-brow_hair)
            face_with_clear_brows=np.array(im).copy()
            b=np.array(blank)
            weight=brow_hair[:,:,None]
            face_with_clear_brows[:,:,:3]=(face_with_clear_brows[:,:,:3]*(1-weight)+b[:,:,:3]*weight).astype('uint8')
            clean_face=rgba(face_with_clear_brows)
            features={'expr':expr,'image':im,'clean_face':clean_face,'lips':lips,'mouth_fixed':mouth_fixed,
                      'iris_masks':iris_masks,'iris_union':iris_union,'brows':brow_hair,'skin_chroma':skin_chroma}
            feature_sets.append(features)
        identities.append(dict(id=id,base=base,blank=blank,calm=calm,median=median,chroma=chroma,
          anchors=anchors,eye_core=eye_core,eyes_context=eyes_context,nose=nose_mask,mouth=mouth_context,
          face=face_context,features=feature_sets))
        # Reusable region masks are committed separately from paint.
        for name,mask in [('eyes',eyes_context),('nose',nose_mask),('mouth',mouth_context),('face',face_context)]:
            Image.fromarray((mask*255).astype('uint8')).save(ASSET/'templates'/(id+'_'+name+'_mask.png'))
    common_parts=[]
    wanted=['rear_waves','rear_puff_v3','coat_open_v3','knit_collar_v3','round_glasses',
            'hoop_earrings','smoky_pendant_v3','back_midnight','back_sanctuary_v3']
    for p in old['parts']:
        if p['id'] not in wanted:continue
        p=copy.deepcopy(p);p['compatible_bases']=BASES
        if p['slot']=='clothing':
            # Uniform 4% fit and a modest upward garment move shorten exposed
            # neck. Whole painting moves; no face or separate x/y scaling.
            new=[]
            for j,l in enumerate(p['layers']):
                im=Image.open(ROOT/l['art'].removeprefix('res://')).convert('RGBA')
                im=im.resize((1065,1331),Image.Resampling.LANCZOS)
                fitted=Image.new('RGBA',SIZE);fitted.paste(im,(-20,-47))
                new.append(layer(fitted,'shared',p['id']+f'_fit{j}',l['order'],l['channel'],
                   prompt='phase_b_coat' if p['id']=='coat_open_v3' else 'phase_b_knit'))
            p['layers']=new
        elif p['slot']=='glasses':
            new=[]
            for j,l in enumerate(p['layers']):
                im=Image.open(ROOT/l['art'].removeprefix('res://')).convert('RGBA')
                fitted=Image.new('RGBA',SIZE);fitted.paste(im,(-6,-12))
                new.append(layer(fitted,'shared',p['id']+f'_fit{j}',l['order'],role='detail',prompt='phase_b_accessories'))
            p['layers']=new
        for l in p['layers']:
            if l['art'] not in FILES:
                FILES[l['art']]=copy.deepcopy(old_manifest[l['art']]);FILES[l['art']]['review']='candidate';FILES[l['art']]['bases']=BASES
        if p['slot']=='rear_hair':
            image=Image.new('RGBA',SIZE)
            for l in p['layers']:image.alpha_composite(Image.open(ROOT/l['art'].removeprefix('res://')).convert('RGBA'))
            alpha=image.getchannel('A');shadow=Image.new('L',SIZE);shadow.paste(alpha,(0,14));shadow=shadow.filter(ImageFilter.GaussianBlur(16))
            skin=np.minimum.reduce([np.array(x['blank'])[:,:,3]/255 for x in identities])
            strength=np.asarray(shadow)/255*(1-np.asarray(alpha)/255)*skin*(YY<570)*.28
            shade=np.zeros((1280,1024,4));shade[:,:,3]=strength*255
            p['layers'].append(layer(rgba(shade),'shared',p['id']+'_contact',98,'skin','shade'))
        common_parts.append(p)
    for approach in ['modular','hybrid']:
        folder=OUT/approach;parts=copy.deepcopy(common_parts);bases=[]
        for d in identities:
            id=d['id'];base=d['base'];own=[base];m=d['median'];c=d['chroma']
            base_source=d['blank'] if approach=='modular' else d['features'][0]['clean_face']
            base_layers=[]
            for region,mask,order in [('body',YY>=896,20),('head',(YY<904)&~ear_region,50)]:
                base_layers.append(layer(skin_tone(base_source,mask),'base',approach+'_'+id+'_'+region,order,'skin','base','b2_'+id+'_blank' if approach=='modular' else 'b2_'+id,own))
            # Actual dark ear/neck contour pixels, not a synthetic outline.
            v=lum(base_source);ink=np.zeros((1280,1024,4));ink[:,:,:3]=(50,32,48)
            ink[:,:,3]=np.array(base_source)[:,:,3]*np.clip((.30-v)/.18,0,.25)
            base_layers.append(layer(rgba(ink),'base',approach+'_'+id+'_ink',51,role='ink',prompt='b2_'+id,base_ids=own))
            base_layers.append(layer(undertone(base_source,(YY<880)&~ear_region,c),'base',approach+'_'+id+'_undertone',51.5,
                                     role='shade',prompt='b2_'+id,base_ids=own,chroma=True))
            bases.append({'id':base,'name':'High cheek / knowing' if id=='identity01' else 'Broad soft / calm',
                          'frame_version':1,'canvas':[512,640],'anchors':d['anchors'],'layers':base_layers})
            ear=layer(skin_tone(d['calm'],ear_region),'face',approach+'_'+id+'_ears',40,'skin',prompt='b2_'+id,base_ids=own)
            parts.append(part(id+'_ears','Painted ears','ears',[ear],own,['ear_left','ear_right']))
            nose_layers=[]
            if approach=='modular':
                nose_layers=[layer(skin_tone(d['calm'],d['nose']),'face',id+'_nose_skin',80,'skin',prompt='b2_'+id,base_ids=own),
                  layer(undertone(d['calm'],d['nose'],c),'face',id+'_nose_chroma',81,role='shade',prompt='b2_'+id,base_ids=own,chroma=True)]
                parts.append(part(id+'_nose','Painted bridge and cheeks','nose',nose_layers,own,['nose']))
            for f in d['features']:
                expr=f['expr'];key=id+'_'+expr;prompt='b2_'+id+('_smile' if expr=='smile' else '')
                im=f['image'];clean=f['clean_face']
                eyes=[]
                if approach=='modular':
                    eyes += [layer(skin_tone(clean,d['eyes_context']),'face','a_'+key+'_eye_skin',69,'skin',prompt=prompt,base_ids=own),
                      layer(undertone(im,d['eyes_context']*f['skin_chroma'],c),'face','a_'+key+'_eye_chroma',69.5,role='shade',prompt=prompt,base_ids=own,chroma=True)]
                fixed=np.clip(d['eye_core']-f['iris_union'],0,1)
                eyes.append(layer(masked(im,fixed),'face',key+'_eye_detail',70,role='detail',prompt=prompt,base_ids=own))
                for j,mask in enumerate(f['iris_masks']):
                    med=float(np.median(lum(im)[mask>.5]));eyes.append(layer(tone(im,med,mask),'face',key+f'_iris{j}',71,'eye_left' if j==0 else 'eye_right',prompt=prompt,base_ids=own))
                parts.append(part(key+'_eyes','Contextual '+expr+' eyes','eyes',eyes,own,['eye_left','eye_right']))
                med=float(np.median(lum(im)[f['brows']>.5]));brow=layer(tone(im,med,f['brows']),'face',key+'_brows',75,'hair_primary',prompt=prompt,base_ids=own)
                parts.append(part(key+'_brows','Natural '+expr+' brows','brows',[brow],own,['eye_left']))
                region=d['mouth'] if approach=='modular' else d['face']
                order=83 if approach=='modular' else 52
                mouth=[layer(skin_tone(clean,region),'face',approach+'_'+key+'_expression_skin',order,'skin',prompt=prompt,base_ids=own),
                  layer(undertone(im,region*f['skin_chroma'],c),'face',approach+'_'+key+'_expression_chroma',order+.5,role='shade',prompt=prompt,base_ids=own,chroma=True)]
                lipmed=float(np.median(lum(im)[f['lips']>.5]))
                mouth.append(layer(tone(im,lipmed,f['lips']*(1-f['mouth_fixed'])),'face',key+'_lip_color',84,'lip',prompt=prompt,base_ids=own))
                mouth.append(layer(masked(im,f['mouth_fixed']),'face',key+'_oral_detail',85,role='detail',prompt=prompt,base_ids=own))
                parts.append(part(key+'_mouth','Coordinated '+expr+' expression' if approach=='hybrid' else 'Contextual '+expr+' mouth','mouth',mouth,own,['mouth']))
        default={'version':1,'base':BASES[0],'hair_pattern':'solid','parts':{'background':'back_midnight','rear_hair':'rear_waves',
          'clothing':'coat_open_v3','ears':'identity01_ears','eyes':'identity01_calm_eyes','brows':'identity01_calm_brows',
          'mouth':'identity01_calm_mouth','necklace':'smoky_pendant_v3'},'colors':palette()}
        if approach=='modular':default['parts']['nose']='identity01_nose'
        def look(i,expr='calm',name='',changes=None,colors=None):
            a=copy.deepcopy(default);id=f'identity0{i+1}';a['base']=BASES[i]
            a['parts'].update(ears=id+'_ears',eyes=id+'_'+expr+'_eyes',brows=id+'_'+expr+'_brows',mouth=id+'_'+expr+'_mouth')
            if approach=='modular':a['parts']['nose']=id+'_nose'
            a['parts'].update(changes or {})
            if colors:a['colors']=colors
            return {'name':name or id+' / '+expr,'appearance':a}
        review=[look(0),look(1),look(0,'smile'),look(1,'smile'),
          look(0,changes={'rear_hair':'rear_puff_v3','clothing':'knit_collar_v3','glasses':'round_glasses'},name='Identity1 / shared updo'),
          look(1,'smile',name='Identity2 / light hair',colors=palette(skin='e4b998',hair='d7cabb',cloth='819b83',lip='ae7372'))]
        matrix=[]
        for i in range(2):
            matrix += [look(i,name=f'Identity{i+1} / base'),look(i,'smile',name=f'Identity{i+1} / smile'),
              look(i,name=f'Identity{i+1} / updo and glasses',changes={'rear_hair':'rear_puff_v3','glasses':'round_glasses','earrings':'hoop_earrings'}),
              look(i,name=f'Identity{i+1} / knit',changes={'clothing':'knit_collar_v3'}),
              look(i,name=f'Identity{i+1} / light',colors=palette(skin='e4b998',hair='2b2233',lip='ae7372')),
              look(i,name=f'Identity{i+1} / dark',colors=palette(skin='654233',hair='2b2233',lip='815452')),
              look(i,name=f'Identity{i+1} / independent eyes',colors=palette(left='3e969b',right='9573b5')),
              look(i,name=f'Identity{i+1} / pale hair',colors=palette(hair='ded4c3',cloth='819b83'))]
        expressions=[look(i,e)for i in range(2)for e in ['calm','smile']]
        mixed=[]
        for i in range(2):
            for eye_expr in ['calm','smile']:
                for mouth_expr in ['calm','smile']:
                    mixed.append(look(i,mouth_expr,name=f'Identity{i+1} / eyes {eye_expr} / mouth {mouth_expr}',
                       changes={'eyes':f'identity0{i+1}_{eye_expr}_eyes','brows':f'identity0{i+1}_{eye_expr}_brows'}))
        slots=copy.deepcopy(old['slots'])
        if approach=='hybrid':slots['nose']['required']=False
        data={'version':1,'provenance':'keeper-painted-v3-b2-'+approach,'manifest':'res://'+(folder/'manifest.json').relative_to(ROOT).as_posix(),
          'bases':bases,'parts':parts,'slots':slots,'hair_patterns':old['hair_patterns'],'default_appearance':default,
          'review_looks':review,'expression_looks':expressions,'customization_looks':matrix,'mixed_expression_looks':mixed}
        dump(folder/'catalog.json',data)
        used={l['art']for section in ['bases','parts']for item in data[section]for l in item['layers']}
        manifest=[]
        for path in sorted(used):
            record=copy.deepcopy(FILES[path]);record['parts']=[p['id']for p in parts if any(l['art']==path for l in p['layers'])]
            manifest.append(record)
        dump(folder/'manifest.json',{'files':manifest})
        probe=copy.deepcopy(data)
        for section in ['bases','parts']:
            for item in probe[section]:item['layers']=[l for l in item['layers'] if not l.get('b2_chroma')]
        dump(folder/'ramp_only_catalog.json',probe)
        print(approach,len(bases),'bases',len(parts),'parts',len(used),'layers')
    dump(OUT/'preparation.json',{'sources':'six archived registered source studies, never full costumed portraits',
      'face_calibration':[{'identity':d['id'],'median':d['median'],'chroma':d['chroma'].tolist(),'anchors':d['anchors']}for d in identities],
      'layer_operations':COMMANDS,'chroma_rule':'actual authored RGB selected by chroma-residue magnitude; strength capped16%; no new shader',
      'skin_value_rule':'inverse luminance of existing piecewise ramp at reference RGB188,128,99; no fragment re-normalization',
      'transform_rule':'uniform contain for raw sources; no face warp, no independent-axis face scaling; garments uniform1.04 fit; shared glasses translation(-6,-12)'})

if __name__=='__main__':main()
