"""Compare actual Godot output at each physical raster size, preserving 1:1 samples."""
from pathlib import Path
import json
import math
import sys

from PIL import Image, ImageChops, ImageDraw, ImageFont, ImageStat

HERE = Path(__file__).resolve().parent.parent
OUT = HERE/"proofs"
FONT = HERE.parents[3]/"assets/fonts/nunitosans.ttf"
WIDTHS = (327,444,504,540,672,720,1344,1440)
REGIONS = {"cinder_hearth":[("face and fur",(0.47,0.28)),("forepaw and mend",(0.62,0.68)),("hind paw and oak",(0.14,0.69)),("free hem",(0.90,0.92))],
           "cinder_shade":[("face and fur",(0.60,0.36)),("forepaw and mend",(0.60,0.65)),("hind paw and oak",(0.12,0.69)),("free hem",(0.90,0.88))],
           "wisp_windowsill":[("eyes and fur",(0.34,0.38)),("cloth and paws",(0.34,0.67)),("flame and glass",(0.60,0.66)),("occupied and empty rims",(0.69,0.78))]}


def label(canvas,xy,string):
    f = ImageFont.truetype(str(FONT),16)
    axes = f.get_variation_axes()
    f.set_variation_by_axes([450 if axis["name"].lower()==b"weight" else axis["default"] for axis in axes])
    ImageDraw.Draw(canvas).text(xy,string,font=f,fill="#f0dec5",anchor="lt")


def main(captures):
    report = json.loads((captures/"imports.json").read_text())
    results = {}
    for width in WIDTHS:
        h = round(width*2/3)
        if width in (327,444,504):
            plate = Image.new("RGB",(width*2+36,(h+35)*3+12),"#241f2b")
        if width == 1440:
            detail = Image.new("RGB",(4*270+12,3*259+10),"#241f2b")
        for row,(name,regions) in enumerate(REGIONS.items()):
            pair = [Image.open(captures/f"{name}-{kind}-{width}.png").convert("RGB") for kind in ("master","runtime")]
            assert all(img.size==(width,h) and img.getextrema()[0][1]-img.getextrema()[0][0]>80 for img in pair)
            diff = ImageChops.difference(*pair)
            stats = ImageStat.Stat(diff)
            rms = math.sqrt(sum(r*r for r in stats.rms)/3)
            results[f"{name}/{width}"] = {"mae_rgb8":round(sum(stats.mean)/3,3),"psnr_dB":round(20*math.log10(255/rms),2)}
            if width in (327,444,504):
                y = row*(h+35)+8
                for col,img in enumerate(pair):
                    x = 12+col*(width+12)
                    label(plate,(x,y), f"{name.replace('_',' ')}   /   "+("master" if col==0 else "1152 derivative"))
                    plate.paste(img,(x,y+23))
            if width == 1440:
                for col,(title,(fx,fy)) in enumerate(regions):
                    x = max(0,min(width-260,round(fx*width)-130))
                    y = max(0,min(h-110,round(fy*h)-55))
                    target=(col*270+8,row*259+7)
                    label(detail,target,title)
                    for i,img in enumerate(pair):
                        detail.paste(img.crop((x,y,x+260,y+110)),(target[0],target[1]+23+i*113))
        if width in (327,444,504):
            plate.save(OUT/f"godot-pairs-{width}.png",optimize=True)
        if width==1440:
            detail.save(OUT/"memory-detail-1440.png",optimize=True)
    report["rendered_pairs"]=results
    (HERE/"host-results.json").write_text(json.dumps(report,indent=2,sort_keys=True)+"\n",encoding="utf-8")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
