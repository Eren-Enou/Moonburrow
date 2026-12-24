"""Rebuild local Edge studies from Claude's draft page. Does not copy the APK."""
from pathlib import Path
from tempfile import TemporaryDirectory
from PIL import Image,ImageDraw,ImageFont
import argparse,shutil,subprocess,time
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[2]
parser=argparse.ArgumentParser()
parser.add_argument("draft",type=Path)
parser.add_argument("edge",type=Path)
args=parser.parse_args()
out=HERE/"proofs"
with TemporaryDirectory() as scratch:
    tmp=Path(scratch)
    page=tmp/"page"
    page.mkdir()
    for f in (args.draft/"page").iterdir():
        if f.suffix in (".html",".svg",".png",".ttf"): shutil.copyfile(f,page/f.name)
    html=(page/"index.html").read_text(encoding="utf-8")
    base=html
    for f in (HERE/"slots").glob("*.webp"):
        shutil.copyfile(f,page/f.name)
        html=html.replace("art-"+f.stem+".svg",f.name)
    (page/"candidate.html").write_text(html,encoding="utf-8")
    for device,(w,h) in {"mobile":(412,915),"desktop":(1440,900)}.items():
        frames=[]
        for state in ("original","closed","opening"):
            markup=base if state=="original" else html
            path=page/(device+"-"+state+".html")
            path.write_text(markup,encoding="utf-8")
            dest=tmp/(device+"-"+state+".png")
            profile=tmp/(device+"-"+state+"-profile")
            command=[str(args.edge),"--headless","--disable-gpu","--no-first-run","--remote-debugging-port=0","--user-data-dir="+str(profile),"about:blank"]
            browser=subprocess.Popen(command,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
            try:
                portfile=profile/"DevToolsActivePort"
                for attempt in range(180):
                    if portfile.exists() and portfile.read_text().strip(): break
                    time.sleep(.1)
                port=portfile.read_text().splitlines()[0]
                subprocess.run(["node",str(HERE/"capture.mjs"),port,path.as_uri(),str(dest),str(w),str(h)],check=True,timeout=45)
            finally:
                browser.terminate()
                browser.wait(timeout=15)
            im=Image.open(dest).convert("RGB")
            assert im.size==(w,h)
            im.save(out/f"{device}-{state}.jpg",quality=91,subsampling=0)
            im.thumbnail((600,600))
            frames.append(im)
        board=Image.new("RGB",(frames[0].width*3,frames[0].height+32),"#291e29")
        draw=ImageDraw.Draw(board)
        face=ImageFont.truetype(str(ROOT/"assets/fonts/nunitosans.ttf"),18)
        for i,(im,title) in enumerate(zip(frames,["Claude / stand-in","GIFT-01 / closed","GIFT-01 / opening study"])):
            x=i*im.width
            draw.text((x+8,4),title,font=face,fill="#fff2da")
            board.paste(im,(x,32))
        board.save(out/f"{device}-comparison.jpg",quality=93)
