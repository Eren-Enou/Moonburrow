"""Real-render legacy/off parity and fractional-opacity isolation."""
from pathlib import Path
import copy,importlib.util
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('r',HERE/'run_phase1.py');r=importlib.util.module_from_spec(spec);spec.loader.exec_module(r)
p=r.p
def main():
 c=p.read(HERE/'catalog.json');base=copy.deepcopy(c['alignment_looks'][0]['appearance']);zero=copy.deepcopy(base)
 fitted=[x for x in c['parts']if any('eye_variants'in l for l in x['layers'])]
 for part in fitted:zero['parts'][part['slot']]=part['id'];zero['cosmetic_intensity'][part['slot']]=0.
 samples=[base,zero]
 for strength in [.13,.73]:
  a=copy.deepcopy(zero);a['cosmetic_intensity']={part['slot']:strength for part in fitted};samples.append(a)
 c['parity_looks']=[{'name':str(i),'appearance':a}for i,a in enumerate(samples)];c['review_looks']=[c['parity_looks'][0]]
 temp=p.ROOT/'.tools/art-work/v3/b3h/parity';temp.mkdir(parents=True,exist_ok=True);p.dump(temp/'catalog.json',c)
 r.godot('res://tools/keeper_review_raster.gd',[temp/'plain.png',1,1,'catalog='+p.res(temp/'catalog.json'),'section=review_looks'])
 r.godot(p.res(HERE/'fit_review.gd'),[temp/'fitted.png',p.res(temp/'catalog.json'),'parity_looks',1,4,'full'])
 plain=p.Image.open(temp/'plain.png').convert('RGBA').crop((12,12,524,652));sheet=p.Image.open(temp/'fitted.png').convert('RGBA')
 crops=[sheet.crop((12+i*524,12,524+i*524,652))for i in range(4)]
 assert plain.tobytes()==crops[0].tobytes()==crops[1].tobytes(),'legacy/off/selected-zero mismatch'
 # New pigment may only affect its registered support; color and alpha inputs
 # are untouched elsewhere, including the underlying eye/head/hair paintings.
 union=p.np.zeros((640,512),dtype=bool)
 for part in fitted:
  path=part['layers'][0]['eye_variants'][base['parts']['eyes']];im=p.Image.open(p.path(path)).convert('RGBA').resize((512,640),p.Image.Resampling.LANCZOS);union|=p.np.asarray(im)[:,:,3]>0
 baseline=p.np.asarray(plain);changed=[]
 for crop in crops[2:]:
  delta=p.np.any(p.np.asarray(crop)!=baseline,axis=2);assert not p.np.any(delta&~union),'opacity/color changed outside cosmetic support';assert delta.sum()>0,'fractional intensity invisible';changed.append(int(delta.sum()))
 p.dump(HERE/'adapter-parity.json',{'passed':True,'legacy_plain_equals_adapter_off':True,'selected_styles_zero_equals_legacy':True,'fractional_intensities':[.13,.73],'changed_pixel_counts':changed,'outside_cosmetic_support_changes':0,'scope':'actual source CPU outputs; not GPU/live save evidence'})
 print('B3h actual-render parity: plain/off/selected-zero byte-identical; fractional changes confined to cosmetic support')
if __name__=='__main__':main()
