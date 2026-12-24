from pathlib import Path
from PIL import Image, ImageChops, ImageDraw, ImageFilter

HERE = Path(__file__).resolve().parent
CANDIDATES = HERE.parent / "candidates"
original = Image.open(HERE.parent / "archive/superseded/CINDER-ENDING-01A.png").convert("RGB")
crop = (512, 576, 1536, 1024)
detail = Image.open(HERE / "source/quilt-detail-generated.png").convert("RGB")
detail = detail.resize((1024, 448), Image.Resampling.LANCZOS)
mask = Image.new("L", detail.size)
# Pixel coordinates in the cropped textile, from lower border to right selvage.
ImageDraw.Draw(mask).polygon([(618,448),(726,398),(788,345),(852,306),
                             (936,282),(1024,236),(1024,448)], fill=255)
mask = mask.filter(ImageFilter.GaussianBlur(11))
refined = original.copy()
refined.paste(detail, crop, mask)
delta = ImageChops.difference(original,refined)
protected = delta.crop((0,0,1536,758))
assert protected.getbbox() is None
assert delta.crop((0,0,1080,1024)).getbbox() is None
red, green, blue = delta.split()
different = ImageChops.lighter(ImageChops.lighter(red, green), blue)
changed = sum(different.histogram()[1:])
print("Changed RGB pixels:", changed, "of", original.width*original.height, "bounds", delta.getbbox())
refined.save(CANDIDATES / "CINDER-ENDING-01A-hem.png")
