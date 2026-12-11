"""Copy built-in generated originals without altering their native alpha."""
from inspect_brief import *
def main():
 source=Path(sys.argv[1]);name=sys.argv[2];dest=SRC/'generated'/(name+'.png');dest.parent.mkdir(parents=True,exist_ok=True)
 if dest.exists():assert sha(dest)==sha(source),'Versioned source already differs'
 else:shutil.copyfile(source,dest)
 im=Image.open(dest);alpha=im.getchannel('A')if im.mode=='RGBA'else None
 receipt=json.loads((SRC/'generated'/(name+'.json')).read_text())
 receipt.update(source_sha256=sha(dest),dimensions=list(im.size),mode=im.mode,native_alpha_preserved=True,transparent_pixels=alpha.histogram()[0]if alpha else 0,origin_filename=source.name)
 dump(SRC/'generated'/(name+'.json'),receipt)
 print(name,im.size,im.mode,'original preserved')
if __name__=='__main__':main()
