"""All27 habitats,all3 outcomes andall3 early phases;no filtering of results."""
from common import *
import itertools
PHASES=['dormant','emerge','develop','moonbloom','wildsong','crystalroot']
FOUNDATIONS=['moss','soil','lichen'];SHELTERS=['open','leaf','bark'];COMPANIONS=['stones','flowers','amethyst']
def main():
 data=json.loads((REVIEW/'assets.json').read_text(encoding='utf-8'));assets={r['id']:r for r in data['records']};records=[];fixtures=[]
 def layer(id):
  r=assets[id];return{'art':'res://'+r['file'],'at':r['at'],'order':r['layer']}
 def ids(f,s,c,p):
  selected=['tray']+(['empty']if f=='moss'else[f])
  if s!='open':selected.extend([s+'-shadow',s])
  else:selected.append('empty')
  selected.append(p+'-shadow')
  if p=='moonbloom':selected.append('moonbloom-ground-light')
  selected.extend([p,c+'-shadow',c]);return sorted(selected,key=lambda id:assets[id]['layer'])
 for phase in PHASES:
  base=[layer('tray'),layer(phase+'-shadow'),layer(phase)]
  if phase=='moonbloom':base.append(layer('moonbloom-ground-light'))
  scene={'id':'morel_art_'+phase,'name':'Morel art validation '+phase,'canvas':list(FRAME),'status':'nonshipping validation fixture;not narrative orsaved-ID approval','base':base,'categories':[]}
  for category,choices in[('foundation',FOUNDATIONS),('shelter',SHELTERS),('companion',COMPANIONS)]:
   options=[]
   for choice in choices:
    layers=[]
    if choice not in['moss','open']:
     if choice+'-shadow'in assets:layers.append(layer(choice+'-shadow'))
     layers.append(layer(choice))
    else:layers.append(layer('empty'))
    options.append({'id':choice,'name':choice.title(),'word':choice,'layers':layers})
   scene['categories'].append({'id':category,'name':category.title(),'options':options})
  fixtures.append(scene)
  sheet=Image.new('RGB',(3*363,9*252),'#211b29');d=ImageDraw.Draw(sheet)
  for n,(f,s,c)in enumerate(itertools.product(FOUNDATIONS,SHELTERS,COMPANIONS)):
   selected=ids(f,s,c,phase);im=Image.new('RGBA',FRAME)
   for id in selected:
    r=assets[id];im.alpha_composite(Image.open(ROOT/r['file']),tuple(r['at']))
   name=f+'__'+s+'__'+c+'__'+phase;path='combinations/'+name+'.jpg'
   if phase in PHASES[3:]:save(REVIEW/path,im.convert('RGB'))
   thumb=im.convert('RGB').resize((363,227),Image.Resampling.LANCZOS);sheet.paste(thumb,(n%3*363,n//3*252));d.text((n%3*363+3,n//3*252+231),f+' / '+s+' / '+c,fill='#eee')
   mobile=[]
   if phase in PHASES[3:]:
    for width in[363,533]:
     p='mobile/'+name+'-'+str(width)+'.jpg';save(REVIEW/p,im.convert('RGB').resize((width,round(width*FRAME[1]/FRAME[0])),Image.Resampling.LANCZOS));mobile.append({'path':p,'sha256':sha(REVIEW/p),'width':width})
   records.append({'id':name,'foundation':f,'shelter':s,'companion':c,'phase':phase,'selected':selected,'raw_RGBA_sha256':hashlib.sha256(im.tobytes()).hexdigest(),'path':path if phase in PHASES[3:]else None,'sha256':sha(REVIEW/path)if phase in PHASES[3:]else None,'mobile':mobile,'canvas':list(FRAME)})
  save(REVIEW/('all27-'+phase+'.jpg'),sheet)
 dump(REVIEW/'combinations.json',{'habitat_combinations':27,'mature_outcome_checks':81,'early_phase_checks':81,'total_compositions':len(records),'records':records,'coverage':'Unfiltered exhaustive27 habitats x6 visible plant states. All3 mature outcomes tested in every habitat independently of any proposed story mapping.'})
 dump(REVIEW/'scene-fixtures.json',{'scenes':fixtures,'policy':'art-only validation fixtures against existing scene renderer;do not copy test IDs into production orsave files.','candidate_semantics':{'foundation':['moss(base remains)','soil','lichen'],'shelter':['open(no layer)','leaf','bark'],'companion':COMPANIONS},'narrative_mapping':'Not finalized. Existing older proof suggested open/Moonbloom,leaf/Wildsong,bark/Crystalroot;allcross-cases tested regardless.'})
 # One large representative per outcome;same habitat demonstrates interchangeability.
 for phase in PHASES[3:]:
  r=next(r for r in records if r['phase']==phase and r['foundation']=='lichen'and r['shelter']=='bark'and r['companion']=='amethyst')
  # Same encoded bytes as the full-resolution combination,no extra JPEG pass.
  (REVIEW/('hero-'+phase+'.jpg')).write_bytes((REVIEW/r['path']).read_bytes())
 print('Rendered162 exhaustive compositions;81 full outcome previews,162 mobile previews,6 unfiltered27-case sheets')
if __name__=='__main__':main()
