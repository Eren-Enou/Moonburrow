from common import *
def main():
 out=ROOT/'docs/art-review/cinder-nook-study';out.mkdir(parents=True,exist_ok=True)
 bg=Image.open(ROOT/'assets/art-prepared/familiar-phase-ii-v1/CINDER-02-v1.png').convert('RGBA');pose=Image.open(ROOT/'assets/art-prepared/familiar-phase-ii-v1/CINDER-01-FP1.png').convert('RGBA')
 assert bg.size==(1280,801)
 # Keep pose independent and generate only a reversible scale/registration study.
 box=pose.getbbox();cut=pose.crop(box);cut.thumbnail((365,280),Image.Resampling.LANCZOS)
 p=out/'sleeping-study-piece.png';save(p,cut);at=(690,295)
 scene=bg.copy();scene.alpha_composite(cut,at);save(out/'sleeping-nook-native.png',scene);save(out/'sleeping-nook-640.png',scene.resize((640,400),Image.Resampling.LANCZOS))
 for label,stem in [('hearth','left'),('shade','right')]:
  source=ROOT/f'docs/art-review/familiar-phase-ii/proofs/CINDER-quilt-{stem}.png';assert Image.open(source).size==bg.size
  (out/f'quilt-{label}-native.png').write_bytes(source.read_bytes());save(out/f'quilt-{label}-640.png',Image.open(source).resize((640,400),Image.Resampling.LANCZOS))
  shadow=ROOT/'art-source/cinder-registration-v1/shadow.png';(out/f'contact-shadow-{label}.png').write_bytes(shadow.read_bytes())
 old=json.loads((ROOT/'docs/art-review/production-2026-12-19/cinder-registration.json').read_text());places=[]
 for label,entry in zip(['hearth','shade'],old['placements']):
  places.append({'id':label,'background':old['background'],'background_sha256':old['background_sha256'],'quilt':old['quilt'],'quilt_sha256':sha(ROOT/old['quilt']),'quilt_size':entry['quilt_frame'],'quilt_at':entry['quilt_at'],'quilt_order':20,'shadow':f'contact-shadow-{label}.png','shadow_sha256':sha(out/f'contact-shadow-{label}.png'),'shadow_size':entry['shadow_frame'],'shadow_at':entry['shadow_at'],'shadow_order':10,'composite':f'quilt-{label}-native.png','composite_sha256':sha(out/f'quilt-{label}-native.png'),'straight_alpha':True})
 dump(out/'manifest.json',{'canvas':[1280,801],'review_only':True,'runtime_allowlist':[],'approved_sources':[{'path':'assets/art-prepared/familiar-phase-ii-v1/CINDER-02-v1.png','sha256':sha(ROOT/'assets/art-prepared/familiar-phase-ii-v1/CINDER-02-v1.png')},{'path':'assets/art-prepared/familiar-phase-ii-v1/CINDER-01-FP1.png','sha256':sha(ROOT/'assets/art-prepared/familiar-phase-ii-v1/CINDER-01-FP1.png')}],'sleeping_study':{'piece':p.relative_to(ROOT).as_posix(),'sha256':sha(p),'size':list(cut.size),'at':list(at),'draw_order':20,'straight_alpha':True,'source_crop':list(box),'scope':'technical proof only; contact/occlusion and costume context require creative review'},'placements':places,'shadow_note':'Two position-specific files are byte-identical copies of the approved shared shadow; distinct filenames permit independent scene registration without repainting.'})
if __name__=='__main__':main()
