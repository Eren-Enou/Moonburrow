"""Validate and render the bounded facial/makeup study on desktop only."""
from pathlib import Path
import importlib.util,subprocess,sys
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('r',HERE.parent/'b3f-production/run_checks.py');r=importlib.util.module_from_spec(spec);spec.loader.exec_module(r)
p=r.p
def main():
 result=subprocess.run([sys.executable,'tools/keeper_pack_review.py',str(HERE/'catalog.json'),str(HERE)],cwd=p.ROOT,capture_output=True,text=True,timeout=600)
 assert result.returncode==0,(result.stdout+result.stderr)[-4000:]
 outcomes=[x for x in(result.stdout+result.stderr).splitlines()if 'checks;'in x or 'SOURCE CONTRACT'in x]
 outcomes+=r.godot(p.res(HERE.parent/'b3f-production/validate_recipes.gd'),[p.res(HERE/'catalog.json')])
 for file,section,columns in [('nose-comparison.png','nose_looks',4),('lip-comparison.png','lip_looks',4),('makeup-comparison.png','makeup_looks',5),('makeup-cross.png','cosmetic_cross_looks',9),('random-faces.png','facial_random_looks',6),('makeup-recolors.png','recolor_looks',2),('preserved-presets.png','preset_looks',3)]:
  outcomes+=r.godot('res://tools/keeper_review_raster.gd',[HERE/file,.5,columns,'catalog='+p.res(HERE/'catalog.json'),'section='+section])
 (HERE/'portraits').mkdir(exist_ok=True)
 r.godot(p.res(HERE.parent/'b3f-production/source_looks.gd'),[p.res(HERE/'catalog.json'),HERE/'portraits','review_looks'])
 p.dump(HERE/'checks.json',{'passed':True,'outcomes':outcomes,'scope':'isolated source/CPU proof; added slots/colors/discrete intensity are not live save or UI integration'})
 print('\n'.join(outcomes))
if __name__=='__main__':main()
