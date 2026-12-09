"""Source-size comparison and fixed-color review; no production catalogue writes."""
from pathlib import Path
import importlib.util,copy
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('checks',HERE/'run_checks.py');r=importlib.util.module_from_spec(spec);spec.loader.exec_module(r)
p=r.p
def main():
 prop=HERE/'proportions';c=p.read(prop/'catalog.json');c['review_looks']=[c['review_looks'][row*7+col]for row in range(4)for col in [0,5,6]]
 cache=p.ROOT/'.tools/art-work/v3/production';cache.mkdir(parents=True,exist_ok=True)
 p.dump(cache/'source-review-catalog.json',c);(prop/'portraits').mkdir(exist_ok=True)
 r.godot(p.res(HERE/'source_looks.gd'),[p.res(cache/'source-review-catalog.json'),prop/'portraits','review_looks'])
 structure=p.read(HERE/'catalog.json');structure['hair_looks']=p.read(HERE/'structure-review-recipes.json');p.dump(cache/'structure-review-catalog.json',structure)
 r.godot(p.res(HERE/'mask_review.gd'),[HERE/'hair-structure.png',.5,4,'catalog='+p.res(cache/'structure-review-catalog.json'),'section=hair_looks'])
 r.godot(p.res(HERE/'mask_review.gd'),[HERE/'hair-room.png',.5,3,'catalog='+p.res(HERE/'catalog.json'),'section=hair_looks','room=res://assets/environments/burrow-painted-v2.png'])
 print('Final source comparisons and fixed-color hair/room evidence rendered')
if __name__=='__main__':main()
