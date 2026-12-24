"""Rebuild non-runtime proofs from the checked-in painting, baseline frames and game assets."""
import hashlib
import io
import json
import subprocess
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont, ImageOps

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
OUT = HERE / "proofs"
BASE = "c556e29"
ART = "7b67317"
MASTER = HERE / "archive/superseded/CINDER-ENDING-01A.png"
TALES = json.loads((ROOT / "content/tales.json").read_text(encoding="utf-8"))
CINDER = next(t for t in TALES["tales"] if t["id"] == "cinder_keeping")
INK, PAPER, GOLD, IVORY = "#211d2d", "#0b0813", "#d6ba85", "#e9dfd0"
LANCZOS = Image.Resampling.LANCZOS

def font(size, heading=False):
    name = "cormorantgaramond" if heading else "nunitosans"
    face = ImageFont.truetype(str(ROOT / f"assets/fonts/{name}.ttf"), size)
    axes = face.get_variation_axes()
    values = [a["default"] for a in axes]
    for index, axis in enumerate(axes):
        if axis["name"].lower() == b"weight":
            values[index] = 600 if heading else 450
    face.set_variation_by_axes(values)
    return face

def scaled(image, width):
    return image.resize((width, round(width * image.height / image.width)), LANCZOS)

def paragraph(canvas, words, x, y, width, size, color=IVORY):
    draw = ImageDraw.Draw(canvas)
    face = font(size)
    line = ""
    for word in words.split():
        attempt = (line + " " + word).strip()
        if line and draw.textlength(attempt, font=face) > width:
            draw.text((x, y), line, font=face, fill=color, anchor="lt")
            y += size + 7
            line = word
        else:
            line = attempt
    draw.text((x, y), line, font=face, fill=color, anchor="lt")
    return y + size + 16

def button(canvas, x, y, width, text, height=72):
    draw = ImageDraw.Draw(canvas)
    draw.rounded_rectangle((x, y, x+width-1, y+height-1), radius=15,
                           fill="#362c44", outline="#574763", width=1)
    draw.text((x+width/2, y+height/2), text, font=font(24), fill=IVORY, anchor="mm")

def page(master, width, mode, *, art_inset=None):
    height = round(width * 1600 / 720)
    canvas = Image.new("RGB", (width, height), PAPER)
    # Oversized scroll content is clipped only by the mock viewport.
    scroll = Image.new("RGB", (width, 2400), PAPER)
    draw = ImageDraw.Draw(scroll)
    draw.text((width/2, 20), CINDER["name"], font=font(32 if width==363 else 36, True),
              fill=GOLD, anchor="mt")
    inset = 8 if mode == "C" else 28
    if art_inset is not None: inset = art_inset
    illustration = scaled(master, width-2*inset)
    if mode == "Memory":
        illustration = ImageOps.contain(illustration, (width-56, 250), LANCZOS)
    scroll.paste(illustration, ((width-illustration.width)//2, 72))
    y = 88 + illustration.height
    if mode == "C":
        button(scroll, 28, y, width-56, "View illustration")
        y += 88
    if mode == "Memory":
        stay = next(stage for stage in CINDER["stages"] if stage["id"] == "cinder_stay")
        memory = [CINDER["memory"][0], CINDER["memory"][1]["text"], stay["beats"][0]["options"][0]["remember"]]
        card = Image.new("RGB", (width-56, 900), "#362c44")
        end = paragraph(card, "As you told it", 12, 12, card.width-24, 22, "#e7a3c0")
        for line in memory:
            end = paragraph(card, line, 12, end, card.width-24, 24, GOLD)
        scroll.paste(card.crop((0, 0, card.width, end)), (28, y))
        y += end+14
    for line in CINDER["ending"]:
        y = paragraph(scroll, line, 28, y, width-56, 24 if mode == "Memory" else 25)
    if mode != "Memory":
        y = paragraph(scroll, "Something new about Cinder, in the Grimoire",
                      28, y, width-56, 22, GOLD)
        y = paragraph(scroll, "Read the story in the Grimoire.", 28, y, width-56, 20, "#bfb0cc")
    limit = height-115
    top = max(0, (limit-y)//2)
    canvas.paste(scroll.crop((0, 0, width, min(limit, y))), (0, top))
    if y > limit:
        ImageDraw.Draw(canvas).line([(width//2-7, limit+1),(width//2, limit+6),
                                      (width//2+7, limit+1)], fill=GOLD, width=2)
    button(canvas, 28, height-100, width-56,
           "Close" if mode=="Memory" else "See it in Memories")
    return canvas

def sheet(panels):
    gap, label_h = 14, 56
    height = max(img.height for _, _, img in panels)
    width = sum(img.width for _, _, img in panels) + (len(panels)+1)*gap
    canvas = Image.new("RGB", (width, height+label_h+gap), INK)
    draw = ImageDraw.Draw(canvas)
    x = gap
    for title, caption, img in panels:
        draw.text((x, 7), title, font=font(21), fill=IVORY, anchor="lt")
        draw.text((x, 33), caption, font=font(14), fill=GOLD, anchor="lt")
        canvas.paste(img, (x, label_h))
        x += img.width+gap
    return canvas

def ref(revision, path):
    blob = subprocess.check_output(["git", "show", revision+":"+path], cwd=ROOT)
    im = Image.open(io.BytesIO(blob)).convert("RGBA")
    record = {"revision":revision, "path":path, "pixels":im.size,
              "sha256":hashlib.sha256(blob).hexdigest()}
    return im, record

def reference_sheet():
    poses = "assets/familiars/poses/"
    phase = "docs/art-review/phase-v-2026-12-21/"
    refs = [
        ("Cinder · collection", BASE, "assets/familiars/cinder-painted-v1.png"),
        ("H3 · everyday", BASE, poses+"cinder_everyday.png"),
        ("FP1 · sleeping", BASE, poses+"cinder_sleeping.png"),
        ("Mended quilt", BASE, "assets/tales/cinder_nook/quilt.png"),
        ("Hearth placement", ART, phase+"cinder/hearth-native.png"),
        ("Shade placement", ART, phase+"cinder/shade-native.png"),
        ("Wisp · collection", BASE, "assets/familiars/wisp-painted-v1.png"),
        ("H5 · everyday", BASE, poses+"wisp_everyday.png"),
        ("FP3 · carrying light", BASE, poses+"wisp_lantern.png"),
        ("Brass lantern · E", BASE, "assets/tales/wisp_lanterns/luminosity_e/lantern.png"),
        ("Moonwater · centre", ART, phase+"wisp/E-centre-native.png"),
        ("Nook · architecture", BASE, "assets/tales/cinder_nook/nook.png"),
    ]
    records = []
    board = Image.new("RGB", (1000, 780), INK)
    draw = ImageDraw.Draw(board)
    for i, (label, rev, path) in enumerate(refs):
        im, record = ref(rev, path)
        records.append(record)
        im.thumbnail((240, 209), LANCZOS)
        x, y = i%4*250, i//4*260
        board.paste(im, (x+(250-im.width)//2,y+(216-im.height)//2), im)
        draw.text((x+10,y+224),label,font=font(17),fill=IVORY,anchor="lt")
    for stem in ("CINDER-01-FP1", "CINDER-00-H3", "WISP-00-H5"):
        _, record = ref(ART, f"art-source/familiar-phase-ii/derived/{stem}-clean-native.png")
        records.append(record)
    _, record = ref(ART,"art-source/wisp-three-position-v1/derived/fp3-clean-native.png")
    records.append(record)
    (HERE/"reference-inventory.json").write_text(json.dumps(records, indent=2)+"\n",encoding="utf-8")
    board.save(OUT/"references.jpg", quality=93, subsampling=0)

def main():
    OUT.mkdir(exist_ok=True)
    master = Image.open(MASTER).convert("RGB")
    reference_sheet()
    ending = Image.open(HERE/"evidence/ending.png").convert("RGB")
    memory = Image.open(HERE/"evidence/memory.png").convert("RGB")
    for width in (480, 363):
        columns = [
            ("A   Existing ending", "Godot desktop capture · shade record", scaled(ending, width)),
            ("B   Storybook inset", "Hearth study · same scrolling page", page(master,width,"B")),
            ("C   Dedicated ending", "Hearth study · near-full-width art", page(master,width,"C")),
        ]
        sheet(columns).save(OUT/f"layouts-{width}.jpg", quality=94, subsampling=0)
    sheet([
        ("Existing memory", "Godot desktop · shade and truffle", scaled(memory,363)),
        ("Proposed memory", "363 px · hearth, just sit, stay", page(master,363,"Memory")),
        ("Expanded illustration", "363 px portrait · fit whole painting", expanded(master,363)),
    ]).save(OUT/"memory-expanded-363.jpg",quality=94,subsampling=0)
    sheet([
        ("480 px", "480 × 320 · broad illustration area",scaled(master,480)),
        ("363 px", "363 × 242 · narrow illustration area",scaled(master,363)),
        ("375 px", "375 × 250 · existing slot, 3:2 fit",scaled(master,375)),
    ]).save(OUT/"art-at-size.png")

def expanded(master,width):
    height = round(width*1600/720)
    canvas = Image.new("RGB",(width,height),PAPER)
    artwork = scaled(master,width)
    canvas.paste(artwork,(0,(height-100-artwork.height)//2))
    button(canvas,28,height-100,width-56,"Back")
    return canvas

if __name__ == "__main__":
    main()
