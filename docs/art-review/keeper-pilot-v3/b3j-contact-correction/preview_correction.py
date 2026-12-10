"""Source CPU off/before/corrected comparisons before full import regression."""
from pathlib import Path
import copy,importlib.util
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('r',HERE.parent/'b3i-expressive-makeup/run_review.py');r=importlib.util.module_from_spec(spec);spec.loader.exec_module(r)
p=r.p;c=p.read(HERE/'catalog.json');c['selected_looks']=[x for x in c['contact_looks']if x['appearance']['parts']['eyes']=='eyes_almond_larger_exp']
temp=p.ROOT/'.tools/art-work/v3/b3j-preview.json';p.dump(temp,c)
r.r.godot(p.res(HERE/'contact_review.gd'),[HERE/'preview-contact.png',p.res(temp),'selected_looks',2,3,'eyes'])
