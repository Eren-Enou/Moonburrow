from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

HERE = Path(__file__).resolve().parent
image = Image.open(HERE / "source/shade-generated.png").convert("RGB")
crop = (0,546,448,850)
detail = Image.open(HERE / "source/shade-seat-generated.png").convert("RGB")
detail = detail.resize((448,304), Image.Resampling.LANCZOS)
# The cushion meets the original quilt just to the right of this crop.
# Recede the exposed top plane gradually into the existing contact line.
mask = Image.new("L", detail.size)
ImageDraw.Draw(mask).polygon([(0,109),(125,102),(213,97),(291,118),
                             (366,137),(424,184),(439,206),(410,231),
                             (304,244),(0,247)], fill=255)
mask = mask.filter(ImageFilter.GaussianBlur(5))
image.paste(detail, crop, mask)
image.save(HERE.parent / "candidates/CINDER-ENDING-01B.png")
