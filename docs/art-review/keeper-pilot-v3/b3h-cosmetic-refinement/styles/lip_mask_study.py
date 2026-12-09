"""Actual legacy/refined pigment-mask comparison on unchanged mouth art."""
from pathlib import Path
import copy,importlib.util
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('r',HERE/'run_styles.py');r=importlib.util.module_from_spec(spec);spec.loader.exec_module(r)
p=r.p
def main():
 c=p.read(HERE/'catalog.json');parts={x['id']:x for x in c['parts']}
 legacy={'id':'lip_source_study','name':'Original coverage / study only','masks':{x['id']:x['layers'][0]['art']for x in c['parts']if x['slot']=='mouth'}}
 c['cosmetics']['lipstick']['styles'].append(legacy);c['selected_looks']=[]
 for mouth in ['mouth_smile','mouth_smile_fuller_exp','mouth_calm_fuller_exp']:
  for style in ['lip_source_study','lip_pigment_b3h']:
   a=copy.deepcopy(c['curated_off_looks'][0]['appearance']);a['parts']['mouth']=mouth;a['cosmetics']={'lipstick':{'style':style,'color':[.1,.07,.14,1.],'amount':1.}}
   c['selected_looks'].append({'name':mouth+'/'+style,'appearance':a})
 temp=p.ROOT/'.tools/art-work/v3/b3h/lip-mask-study.json';p.dump(temp,c)
 r.godot(p.res(HERE/'contract_review.gd'),[HERE/'lip-mask-study.png',p.res(temp),'selected_looks',2,2,'face'])
if __name__=='__main__':main()
