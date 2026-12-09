"""Isolated source-reused occlusion study, no current capture input edits."""
from pathlib import Path
import copy,importlib.util
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('r',HERE/'run_styles.py');r=importlib.util.module_from_spec(spec);spec.loader.exec_module(r)
p=r.p
def main():
 c=p.read(HERE/'catalog.json');c['cosmetics']['shadow']['order']=71.5
 c['selected_looks']=[copy.deepcopy(x)for x in c['style_looks']if x['name'].startswith('shadow_')and x['appearance']['parts']['eyes']in ['eyes_round_taller_exp','eyes_almond_larger_exp']and x['name'].endswith('/1.0')]
 temp=p.ROOT/'.tools/art-work/v3/b3h/shadow-order-study.json';p.dump(temp,c)
 r.godot(p.res(HERE/'contract_review.gd'),[HERE/'shadow-order-study.png',p.res(temp),'selected_looks',2,2,'eyes'])
if __name__=='__main__':main()
