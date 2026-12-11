"""Optional narrative concepts, using current picture-slot fit conventions."""
from build_foods import *
def main():
 protected();records=[]
 for source,name in [('recipe-page-v1','button_recipe_page-concept-v1'),('cupboard-v1','button_cupboard-concept-v1')]:
  path=SRC/'generated'/(source+'.png');im=Image.open(path).convert('RGBA')
  assert im.width*2==im.height*3,'Keep proposed3:2canvas; do not stretch source'
  im=im.resize((1200,800),Image.Resampling.LANCZOS);save(OUT/(name+'.png'),im)
  mock=Image.new('RGB',(533,270),'#0a0812');fit=ImageOps.contain(im.convert('RGB'),(533,220),Image.Resampling.LANCZOS);mock.paste(fit,((533-fit.width)//2,0));ImageDraw.Draw(mock).text((8,230),'220-high aspect-fit study, not an app screenshot',fill='white');mock.save(REVIEW/(name+'-slot-study.jpg'),quality=95)
  records.append({'id':name,'source':path.relative_to(ROOT).as_posix(),'source_sha256':sha(path),'output':(OUT/(name+'.png')).relative_to(ROOT).as_posix(),'frame':[1200,800],'status':'optional concept; not integrated','transform':'uniform downsample only'})
 dump(EDIT/'narrative-recipes.json',{'records':records,'recipe_page':'no generated words/functional recipe; actual game text remains outside art','cupboard':'arrangement has no independent stage picture support; placement needs Claude decision'})
 protected();print('Prepared two optional1200x800concepts and220-high fit studies')
if __name__=='__main__':main()
