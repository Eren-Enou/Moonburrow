"""Actual compositor renders for all B2 comparisons and controlled ablations.
No portrait is synthesized by this script. Preserves Phase B images/catalogue.
"""
from pathlib import Path
import copy
import json
import subprocess
import sys

HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE))
import build_experiments as art

def main():
    common=Path(subprocess.check_output(['git','rev-parse','--path-format=absolute','--git-common-dir'],cwd=art.ROOT,text=True).strip())
    godot=common.parent/'.tools/godot/Godot_v4.5.2-stable_win64_console.exe'
    evidence=[]
    def run(script,args):
        cmd=[str(godot),'--headless','--audio-driver','Dummy','--path',str(art.ROOT),'--script',script,'--',*args]
        result=subprocess.run(cmd,cwd=art.ROOT,capture_output=True,text=True)
        log=result.stdout+result.stderr
        if result.returncode or 'SCRIPT ERROR' in log or 'ERROR:' in log:
            raise RuntimeError(log[-5000:])
        evidence.append({'script':script,'arguments':args,'exit_code':result.returncode,
           'result':[line for line in result.stdout.splitlines() if 'RASTER:' in line or 'B2 RECIPES:' in line]})
    def render(catalog,path,scale,columns,section='review_looks',imported=False,names=None):
        res='res://'+catalog.relative_to(art.ROOT).as_posix()
        run('docs/art-review/keeper-pilot-v3/b2/imported_review.gd' if imported else 'tools/keeper_review_raster.gd',
            [str(path),str(scale),str(columns),'catalog='+res,'section='+section,*(names or [])])
    paths=[]
    for approach in ['modular','hybrid']:
        folder=HERE/approach;catalog=folder/'catalog.json';paths.append(catalog)
        render(catalog,folder/'customization.png',.5,4,'customization_looks')
        render(catalog,folder/'mixed-expressions.png',.5,4,'mixed_expression_looks')
        render(catalog,folder/'imported-game.png',.8,3,imported=True)
        render(catalog,folder/'large.png',2,2,names=['identity01 / calm','identity02 / calm','identity01 / smile','identity02 / smile'])
        # Same recipes and palettes, removing only authored chromatic detail.
        render(folder/'ramp_only_catalog.json',folder/'ramp-only-customization.png',.5,4,'customization_looks')
        paths.append(folder/'ramp_only_catalog.json')
    legacy=copy.deepcopy(json.loads((art.ROOT/'content/keeper_portraits_v3_pilot.json').read_text()))
    legacy['review_looks']=[]
    for i,base in enumerate(['keeper_bust_v1','keeper_bust_strong']):
        look=copy.deepcopy(legacy['default_appearance']);look['base']=base;look['colors']=art.palette()
        legacy['review_looks'].append({'name':'Phase B / controlled palette / '+str(i+1),'appearance':look})
    legacy_path=HERE/'phase_b_palette_probe.json';art.dump(legacy_path,legacy);paths.append(legacy_path)
    render(legacy_path,HERE/'phase-b-controlled.png',1,2)
    run('docs/art-review/keeper-pilot-v3/b2/validate_recipes.gd',
        ['res://'+p.relative_to(art.ROOT).as_posix()for p in paths])
    # Record original B artefacts so future sessions can verify preservation.
    preserved=[art.ROOT/'content/keeper_portraits_v3_pilot.json',art.ROOT/'content/keeper_portraits_v3_manifest.json',
               HERE.parent/'looks.png',HERE.parent/'phase-b-review.png',HERE.parent/'review.json']
    art.dump(HERE/'render-evidence.json',{'commands':evidence,'phase_b_baseline_commit':'d7887ed7354e00699ee3af80794fabfd02f3a81f',
      'preserved_phase_b':{p.relative_to(art.ROOT).as_posix():art.sha(p)for p in preserved},
      'sheets':{p.relative_to(HERE).as_posix():art.sha(p)for p in HERE.rglob('*.png')},
      'limits':['All portrait results are actual shared CPU-compositor outputs',
                'Imported adapter changes only input decoding; no GPU/device proof',
                'Phase B palette probe is separately labeled; original B is unchanged']})
    print('B2 actual source/imported/comparison/ablation renders complete')

if __name__=='__main__':main()
