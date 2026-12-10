"""Source-only rapid artistic inspection. Not the final import/check pipeline."""
from pathlib import Path
import copy,importlib.util
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('r',HERE/'run_review.py');r=importlib.util.module_from_spec(spec);spec.loader.exec_module(r)
p=r.p
c=p.read(HERE/'catalog.json');c['selected_looks']=[x for x in c['comparison_looks']if x['appearance']['parts']['eyes']=='eyes_almond_larger_exp']
temp=p.ROOT/'.tools/art-work/v3/b3i-quick.json';p.dump(temp,c)
r.r.godot(p.res(r.OLD/'contract_review.gd'),[HERE/'preview-changes.png',p.res(temp),'selected_looks',2,3,'eyes'])
