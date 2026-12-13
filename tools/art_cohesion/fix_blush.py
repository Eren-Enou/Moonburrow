"""Remove only the documented third blush patch, leaving cheek paint exact."""
from common import *

def main():
 relative='assets/keepers/pilot-v3/facial-options-v1/makeup_blush/makeup_blush_100_b3g.png';src=SNAPSHOT/relative;im=Image.open(src).convert('RGBA');a=np.array(im);before=a.copy()
 n,labels,stats,centers=cv2.connectedComponentsWithStats((a[:,:,3]>4).astype('uint8'));found=[i for i in range(1,n)if 400<centers[i,0]<430 and 620<centers[i,1]<665 and stats[i,cv2.CC_STAT_AREA]<500];assert len(found)==1
 region=(398,617,430,667);x0,y0,x1,y1=region;a[y0:y1,x0:x1]=0
 outside=np.ones(a.shape[:2],bool);outside[y0:y1,x0:x1]=False;assert np.array_equal(a[outside],before[outside])
 for cheek in [1,3]:assert np.array_equal(a[labels==cheek],before[labels==cheek])
 p=ROOT/'assets/art-prepared/atelier-corrections-v1/blush_soft_b3h.png';save(p,Image.fromarray(a))
 recipe={'source':relative,'source_snapshot':json.loads((REVIEW/'snapshots.json').read_text(encoding='utf-8'))['application'],'source_sha256':sha(src),'output':p.relative_to(ROOT).as_posix(),'output_sha256':sha(p),'frame':list(im.size),'cleared_rectangle':region,'removed_documented_component_pixels_above_alpha4':int(stats[found[0],cv2.CC_STAT_AREA]),'outside_region_exact':True,'two_cheek_patches_exact':True,'method':'Clear the identified stray cosmetic-only patch and its local faint tail; no new paint, smoothing, eye/head or complexion changes. Original source preserved. Keep style ID blush_soft_b3h, order63, intensity and tint semantics.'}
 dump(REVIEW/'blush-correction.json',recipe)
 # Diagnostic shows actual alpha, without pretending that raw mask is a face.
 sheet=Image.new('RGB',(1000,320),'#d7d1c8');d=ImageDraw.Draw(sheet)
 for i,array in enumerate([before,a]):
  alpha=Image.fromarray(array[:,:,3]).crop((240,580,780,720)).resize((490,250));tile=Image.new('RGBA',alpha.size,'#e5dbce');paint=Image.new('RGBA',alpha.size,'#8f3650');paint.putalpha(alpha);tile.alpha_composite(paint);sheet.paste(tile,(i*500,30));d.text((i*500+8,8),'before'if i==0 else'corrected: cheek patches unchanged',fill='#33283f')
 save(REVIEW/'blush-mask-before-after.png',sheet);print('Removed documented419-pixel stray blush component; both cheek patches exact')

if __name__=='__main__':main()
