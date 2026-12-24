"""Render local artwork proofs against Claude's gift-letter-draft-4 (a33fa27)."""
from pathlib import Path
from tempfile import TemporaryDirectory
from PIL import Image, ImageDraw
import shutil,subprocess,time,sys
base=Path(__file__).resolve().parent
draft=Path(sys.argv[1])
edge=sys.argv[2]
proof=base/'proofs'
with TemporaryDirectory(ignore_cleanup_errors=True) as temp:
    tmp=Path(temp)
    for sub in ('page','card'):
        for f in (draft/sub).iterdir():
            if f.suffix in ('.html','.ttf','.svg','.png'):
                shutil.copy(f,tmp/f.name)
    for f in (base/'slots').glob('*.webp'):
        shutil.copy(f,tmp/f.name)
    for name in ('index.html','card.html'):
        f=tmp/name
        html=f.read_text(encoding='utf-8')
        for art in (base/'slots').glob('*.webp'):
            html=html.replace('art-'+art.stem+'.svg',art.name)
        f.write_text(html,encoding='utf-8')
    # Reuse the envelope study's CDP connection and viewport setup.
    connection=(base/'capture.mjs').read_text().split('const metrics=')[0]
    script=tmp/'capture.mjs'
    script.write_text(connection+(base/'completion_capture.mjs').read_text(),encoding='utf-8')
    for device,w,h in [('mobile',412,915),('desktop',1440,900)]:
        portfile=tmp/(device+'-profile')/'DevToolsActivePort'
        browser=subprocess.Popen([edge,'--headless','--disable-gpu','--no-first-run','--remote-debugging-port=0','--user-data-dir='+str(portfile.parent),'about:blank'],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
        try:
            for i in range(180):
                if portfile.exists() and portfile.read_text().strip():break
                time.sleep(.1)
            subprocess.run(['node',str(script),portfile.read_text().splitlines()[0],(tmp/'index.html').as_uri(),device,str(w),str(h),str(proof)],check=True,timeout=60)
            names=['letter','middle','foot','key','card']
            frames=[]
            for name in names:
                img=Image.open(proof/f'{device}-{name}.jpg')
                assert img.size==(w,h)
                img.thumbnail((440,480))
                frames.append(img)
            width,height=frames[0].size
            board=Image.new('RGB',(width*len(names),height+24),'#281d25')
            draw=ImageDraw.Draw(board)
            for i,(name,img) in enumerate(zip(names,frames)):
                draw.text((i*width+8,5),name.title(),fill='ivory')
                board.paste(img,(i*width,24))
            board.save(proof/f'{device}-complete.jpg',quality=91)
        finally:
            browser.terminate()
            browser.wait(timeout=15)
