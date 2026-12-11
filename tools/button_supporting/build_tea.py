"""Approved existing-cup fills: source liquid material, never warped tableware."""
from build_foods import *

MOUTHS = {
 'wildflower': [(383.5,356,39.2,7.2),(844.5,327,30,5.2)],
 'mismatched': [(383,347,42,7),(847.5,330,29,5)],
 'celestial': [(374,354.3,40,7.5),(847,321.5,32.5,5.8)],
}

def main():
 protected();source=SRC/'existing-items/dreamcap_tea-painted-v1.png'
 # Inset liquid swatch excludes the painted vessel/rim and steam. The leaf
 # is part of the existing item identity. Only this material is registered.
 crop=(420,480,770,545);material=Image.open(source).convert('RGB').crop(crop)
 folder=EDIT/'dreamcap_tea';save(folder/'liquid-material.png',material)
 records=[];yy,xx=np.indices((800,1280),dtype=float)
 for name,mouths in MOUTHS.items():
  layer=np.zeros((800,1280,4),np.uint8);masks=[]
  for cx,cy,rx,ry in mouths:
   # Elliptical UV mapping of the painted surface, coverage AA supersampled.
   u=(xx-(cx-rx))/(2*rx);v=(yy-(cy-ry))/(2*ry)
   texture=cv2.remap(np.array(material),np.clip(u*(material.width-1),0,material.width-1).astype('float32'),np.clip(v*(material.height-1),0,material.height-1).astype('float32'),cv2.INTER_CUBIC)
   coverage=np.zeros((800,1280),float)
   for dy in [-.375,-.125,.125,.375]:
    for dx in [-.375,-.125,.125,.375]:coverage+=(((xx+dx-cx)/rx)**2+((yy+dy-cy)/ry)**2<=1)/16
   a=np.rint(coverage*255).astype('uint8');visible=a>0
   layer[visible,:3]=texture[visible];layer[visible,3]=a[visible]
   mask=Image.fromarray(a);save(folder/(name+'-'+str(len(masks))+'-mask.png'),mask);masks.append(mask)
  filename='treat_dreamcap_tea'+(''if name=='wildflower'else'_'+name)+'.png'
  im=Image.fromarray(layer);save(folder/(name+'-pigment.png'),im);save(folder/(name+'-contact-shadow.png'),Image.new('RGBA',SIZE));save(OUT/filename,im)
  records.append({'tea':'tea_'+name,'output':(OUT/filename).relative_to(ROOT).as_posix(),'mouths_cx_cy_rx_ry':mouths,'sha256':sha(OUT/filename)})
 dump(folder/'recipe.json',{'recipe':'dreamcap_tea','source':source.relative_to(ROOT).as_posix(),'source_sha256':sha(source),'source_crop':crop,'method':'existing painted liquid/leaf material UV registered into six measured inset mouth masks; no vessel or steam copied','order':25,'contact_shadow':'empty: existing porcelain supplies physical contact; no new object','variants':records})
 protected();print('Built three approved Dreamcap cup-fill fits')

if __name__=='__main__':main()
