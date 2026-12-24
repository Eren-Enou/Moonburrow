"""Build static review evidence. Run from any directory with Python and Pillow."""
import hashlib
import json
from pathlib import Path
import sys

from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
from make_proofs import GOLD, IVORY, PAPER, TALES, button, expanded, font, page, paragraph, scaled, sheet

OUT = HERE / "proofs"
CANDIDATES = HERE.parent / "candidates"
WISP = next(tale for tale in TALES["tales"] if tale["id"] == "wisp_lanterns")


def wisp_page(painting, width, state):
    height = round(width * 1600 / 720)
    canvas = Image.new("RGB", (width,height), PAPER)
    scroll = Image.new("RGB", (width,2000), PAPER)
    ImageDraw.Draw(scroll).text((width/2,20), WISP["name"], anchor="mt", fill=GOLD,
                                font=font(32 if width == 363 else 36, True))
    content = scaled(painting, width-36)
    scroll.paste(content, (18,72))
    y = 88 + content.height
    home = next(stage for stage in WISP["stages"] if stage["id"] == "home_again")
    if state == "Memory":
        button(scroll,28,y,width-56,"View illustration")
        y += 86
        y = paragraph(scroll,"As you told it",28,y,width-56,22,"#e7a3c0")
        # A fully specified telling: mystery / centre / reflection.
        # Keep the live order: factual memory, placement, then dialogue callbacks.
        remembered = [WISP["memory"][0], WISP["memory"][2]["text"]]
        for stage in WISP["stages"]:
            for beat in stage.get("beats", []):
                for option in beat.get("options", []):
                    if option.get("text") in ("We could leave it a mystery.", "It might have been our light."):
                        remembered.append(option["remember"])
        assert len(remembered) == 4
        for line in remembered:
            y = paragraph(scroll,line,28,y,width-56,24,GOLD)
    for line in home["beats"][0]["lines"] if state=="Home" else WISP["ending"]:
        y = paragraph(scroll,line,28,y,width-56,25,IVORY)
    if state == "Home":
        button(scroll,28,y,width-56,home["beats"][0]["next"])
        y += 88
    limit = height-115
    top = max(0,(limit-y)//2)
    canvas.paste(scroll.crop((0,0,width,min(y,limit))), (0,top))
    if y>limit:
        ImageDraw.Draw(canvas).line([(width//2-7,limit+1),(width//2,limit+6),(width//2+7,limit+1)],fill=GOLD,width=2)
    button(canvas,28,height-100,width-56,{"Home":"Not now","Ending":"See it in Memories","Memory":"Close"}[state])
    return canvas


def main():
    stems = ["CINDER-ENDING-01A", "CINDER-ENDING-01A-hem", "CINDER-ENDING-01B", "WISP-ENDING-01"]
    images = []
    manifest = {}
    for stem in stems:
        folder = HERE.parent / "archive/superseded" if stem == "CINDER-ENDING-01A" else CANDIDATES
        path = folder / (stem + ".png")
        with Image.open(path) as image:
            assert image.size == (1536,1024) and image.mode == "RGB"
            images.append(image.copy())
        manifest[stem] = {"pixels":[1536,1024],"mode":"RGB","bytes":path.stat().st_size,
                          "sha256":hashlib.sha256(path.read_bytes()).hexdigest()}
    before, hearth, shade, wisp = images
    for width in (1536,480,363):
        sheet([("Original hearth", "Composition reviewed at 14ec39d", scaled(before,width)),
               ("Offered hem", "Foreground revision", scaled(hearth,width))]).save(OUT/f"hem-{width}.png")
    for width in (480,363):
        sheet([("Treatment B","28 px art inset",page(hearth,width,"B")),
               ("Wider Treatment B","18 px art inset · 28 px prose",page(hearth,width,"B",art_inset=18))
               ]).save(OUT/f"treatment-b-{width}.jpg",quality=94,subsampling=0)
        art_width = width-36
        sheet([("By the hearth",f"{art_width} px inset illustration",scaled(hearth,art_width)),
               ("In the shade","Right bench end",scaled(shade,art_width)),
               ("Sanctuary windowsill","One lantern · one empty place",scaled(wisp,art_width))
               ]).save(OUT/f"endings-{width}.jpg",quality=95,subsampling=0)
    sheet([("Home again","The windowsill, before Finish",wisp_page(wisp,363,"Home")),
           ("Finished ending","The last line",wisp_page(wisp,363,"Ending")),
           ("Completed memory","Optional viewer access",wisp_page(wisp,363,"Memory")),
           ("Expanded memory","Fit the entire illustration",expanded(wisp,363))
           ]).save(OUT/"wisp-memory-363.jpg",quality=94,subsampling=0)
    (HERE/"master-inventory.json").write_text(json.dumps(manifest,indent=2)+"\n",encoding="utf-8")


if __name__ == "__main__":
    main()
