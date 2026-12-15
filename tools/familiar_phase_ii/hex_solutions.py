"""Bounded Hex candidates with exact preservation outside declared regions."""
from common import *
sys.path.insert(0,str(ROOT/'tools/art_cohesion'))
from tools.art_cohesion.prepare import clean,fitted

def main():
 source_path='approved/Hex/HEX-03__Quiet_Study.webp';raw=Image.open(source(source_path)).convert('RGBA');original=np.array(raw);crop=(380,800,1000,1280);generated=SOURCE/'generated/hex-paw-fur-v1.png';patch=Image.open(generated).convert('RGBA').resize((620,480),Image.Resampling.LANCZOS)
 yy,xx=np.indices((480,620),dtype=float);coverage=np.zeros((480,620),float)
 for cx,cy,rx,ry,angle in [(240,380,80,94,-25),(425,355,80,100,35)]:
  angle=np.deg2rad(angle);x=(xx-cx)*np.cos(angle)+(yy-cy)*np.sin(angle);y=-(xx-cx)*np.sin(angle)+(yy-cy)*np.cos(angle);radius=np.sqrt((x/rx)**2+(y/ry)**2);coverage=np.maximum(coverage,np.clip((1-radius)*9,0,1))
 mask=np.zeros(raw.size[::-1],float);mask[crop[1]:crop[3],crop[0]:crop[2]]=coverage;a=original.copy();region=a[crop[1]:crop[3],crop[0]:crop[2],:3].astype(float);rgb=np.array(patch)[:,:,:3];a[crop[1]:crop[3],crop[0]:crop[2],:3]=np.rint(region*(1-coverage[:,:,None])+rgb*coverage[:,:,None]).astype('uint8')
 assert np.array_equal(a[mask==0],original[mask==0]);assert np.array_equal(a[:,:,3],original[:,:,3]);save(SOURCE/'derived/HEX-03-paw-edit-mask.png',Image.fromarray(np.rint(mask*255).astype('uint8')));save(SOURCE/'derived/HEX-03-paw-fur-native-candidate.png',Image.fromarray(a))
 candidate,cleanup=clean(Image.fromarray(a));candidate,fit=fitted(candidate,(512,640),(460,440),610);save(OUT/'HEX-03-paw-fur-candidate-v2.png',candidate)
 receipt=json.loads((SOURCE/'generated/hex-paw-fur-v1.json').read_text(encoding='utf-8'));receipt.update(generated_sha256=sha(generated),generated_frame=list(Image.open(generated).size));dump(SOURCE/'generated/hex-paw-fur-v1.json',receipt)
 # Right blank leaf adapted with explicit nine-slice margins. The centre is
 # the original blank parchment, not painted-over or generated writing.
 page_source='approved/Hex/HEX-17-V2__Experimental_Notebook.webp';book=Image.open(source(page_source)).convert('RGBA');leaf=book.crop((760,20,1470,945));srcx=[0,100,610,710];srcy=[0,210,560,925];dstx=[0,150,1180,1280];dsty=[0,90,1475,1600]
 paper=leaf.crop((100,210,610,560)).resize((1280,1600),Image.Resampling.LANCZOS)
 for row in range(3):
  for col in range(3):
   piece=leaf.crop((srcx[col],srcy[row],srcx[col+1],srcy[row+1])).resize((dstx[col+1]-dstx[col],dsty[row+1]-dsty[row]),Image.Resampling.LANCZOS);paper.alpha_composite(piece,(dstx[col],dsty[row]))
 paper.putalpha(255);save(OUT/'HEX-17-text-safe-candidate-v2.png',paper)
 # Minimal taper only where the original source's ribbon/glow was cut by
 # its image boundary; keep the current registration and interior unchanged.
 ribbon_path='approved/Hex/HEX-14A__Moons_Echo_Slender_Ribbon.webp';ribbon=Image.open(source(ribbon_path)).convert('RGBA');r=np.array(ribbon);yy,xx=np.indices(r.shape[:2]);distance=np.minimum.reduce([xx,yy,r.shape[1]-1-xx,r.shape[0]-1-yy]);fade=np.clip(distance/28,0,1);fade=fade*fade*(3-2*fade);r[:,:,3]=np.rint(r[:,:,3]*fade).astype('uint8');r[r[:,:,3]==0,:3]=0
 finished,cleanup=clean(Image.fromarray(r),glow=True);finished,reg=fitted(finished,(1024,384),(1000,360));save(OUT/'HEX-14A-edge-falloff-candidate-v2.png',finished)
 dump(REVIEW/'hex-solutions.json',{'source_revision':json.loads((REVIEW/'snapshots.json').read_text(encoding='utf-8'))['source_revision'],'candidates':[{'asset_id':'HEX-03','output':'assets/art-prepared/familiar-phase-ii-v1/HEX-03-paw-fur-candidate-v2.png','source_path':source_path,'source_sha256':sha(source(source_path)),'native_outside_mask_exact':True,'native_alpha_exact':True,'edit':'Generated fur only within two documented sole-pad masks; book, face, clothing, silhouette and alpha untouched outside masks. Further inherited cleanup/fitting documented separately.','approval':'owner review required; original unchanged','registration':fit},{'asset_id':'HEX-17-V2','output':'assets/art-prepared/familiar-phase-ii-v1/HEX-17-text-safe-candidate-v2.png','source_path':page_source,'source_sha256':sha(source(page_source)),'frame':[1280,1600],'source_leaf_crop':[760,20,1470,945],'source_grid':[srcx,srcy],'destination_grid':[dstx,dsty],'safe_rect':[165,104,1008,1346],'edit':'Nine-slice reflow keeps decorative bands outside the existing text-safe rectangle and expands only original blank parchment. This changes decorative layout/scale, not the original source.','approval':'owner review required for reflow; app text layout still needs actual checking'},{'asset_id':'HEX-14A','output':'assets/art-prepared/familiar-phase-ii-v1/HEX-14A-edge-falloff-candidate-v2.png','source_path':ribbon_path,'source_sha256':sha(source(ribbon_path)),'edge_falloff_source_pixels':28,'interior_alpha_exact_outside_falloff':True,'edit':'Smooth alpha taper at original source boundary; no invented extension or repaired-detail claim. Reuses same component registration.','approval':'owner review required for restrained falloff'}],'registration':{'native_clean_bench':[1448,1086],'export_canvas':[1280,960],'stone_at':[675,650],'stone_size':[320,240],'places':[[405,582],[930,546]],'specimen_size':[288,336],'specimen_foot_local':[144,316],'world_specimen_feet':[[405,730],[930,694]],'stone_foot_local':[160,214],'world_stone_foot':[675,744],'flame_origin_local':[144,90],'moonwater_origin_local':[144,30],'growth_origin_local':[144,150],'effect_space':[60,50,1160,750],'note':'Proposed art-aligned data; current hard-coded effect coordinates must be reconciled by Claude, not silently changed here.'}})
 document=json.loads((REVIEW/'hex-solutions.json').read_text(encoding='utf-8'));document['candidates'][-1]['registration']=reg;document['candidates'][-1]['edit']='Smooth alpha taper at original source boundary; no invented extension or repaired-detail claim. Fitted to the same1024x384 component frame; exact crop/scale/position are recorded for review.';dump(REVIEW/'hex-solutions.json',document)
 print('Prepared three bounded Hex candidates; all originals preserved')

if __name__=='__main__':main()
