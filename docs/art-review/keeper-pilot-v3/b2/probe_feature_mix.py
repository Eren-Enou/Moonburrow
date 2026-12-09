"""Isolated A cross-identity feature-fit probe; does not promote compatibility."""
from pathlib import Path
import copy
import json
import subprocess
import sys

HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE));import build_experiments as art

def main():
    p=HERE/'modular/catalog.json';data=copy.deepcopy(json.loads(p.read_text()))
    for part in data['parts']:
        if part['slot'] in ['eyes','brows','nose','mouth']:part['compatible_bases']=art.BASES
    looks=[]
    for i in range(2):
        base=copy.deepcopy(data['review_looks'][i]['appearance']);other=f'identity0{2-i}'
        for slot,changes in [('nose',{'nose':other+'_nose'}),
                             ('eyes',{'eyes':other+'_calm_eyes','brows':other+'_calm_brows'}),
                             ('mouth',{'mouth':other+'_smile_mouth'})]:
            app=copy.deepcopy(base);app['parts'].update(changes)
            looks.append({'name':f'Identity{i+1} / other {slot}','appearance':app})
    data['review_looks']=looks
    # Avoid counting unrelated matrix sections as cross-fit proof.
    for section in ['expression_looks','customization_looks','mixed_expression_looks']:data[section]=[]
    target=HERE/'modular/feature_mix_probe_catalog.json';art.dump(target,data)
    common=Path(subprocess.check_output(['git','rev-parse','--path-format=absolute','--git-common-dir'],cwd=art.ROOT,text=True).strip())
    godot=common.parent/'.tools/godot/Godot_v4.5.2-stable_win64_console.exe'
    res='res://'+target.relative_to(art.ROOT).as_posix();results=[]
    for script,args in [('tests/keeper_component_pack_test.gd',[res]),
       ('docs/art-review/keeper-pilot-v3/b2/validate_recipes.gd',[res]),
       ('tools/keeper_review_raster.gd',[str(HERE/'modular/feature-mix-probe.png'),'1','3','catalog='+res])]:
        result=subprocess.run([str(godot),'--headless','--audio-driver','Dummy','--path',str(art.ROOT),'--script',script,'--',*args],
                              cwd=art.ROOT,capture_output=True,text=True)
        text=result.stdout+result.stderr
        if result.returncode or 'SCRIPT ERROR' in text or 'ERROR:' in text:raise RuntimeError(text[-5000:])
        results.append({'script':script,'arguments':args,'exit_code':result.returncode,
                        'summary':[line for line in result.stdout.splitlines() if 'CHECKS:' in line or 'RECIPES:' in line or 'PACKS:' in line]})
    art.dump(HERE/'feature-mix-evidence.json',{'source_catalog_sha256':art.sha(p),'probe_sha256':art.sha(target),
       'sheet_sha256':art.sha(HERE/'modular/feature-mix-probe.png'),'commands':results,
       'note':'Compatibility broadened only in this probe. Primary A keeps identity-family constraints pending artistic review.'})
    print('Six actual cross-identity feature probes rendered; primary compatibility unchanged')

if __name__=='__main__':main()
