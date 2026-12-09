class_name MoonKeeperIngest
extends RefCounted

# Turns generated or painted images into Keeper component layers that pass
# MoonKeeperPackCheck. Production-method neutral: works on any PNG/WebP.
#
#   fit:      crop (same rect for everything generated on one template) and
#             resize to the frame, e.g. 1024×1280.
#   extract:  layer = pixels of an edited image that differ from its master
#             template, optionally limited to a slot-region mask (white = keep).
#   ramp:     recolorable layer → grayscale value map whose median visible
#             tone is mid-gray, i.e. exactly the player's chosen color under
#             "tint": "ramp"; darker/lighter paint becomes shade/highlight.
#   clean:    drop near-invisible alpha fringe.

static func fit(source: Image, frame: Vector2i, crop := Rect2i()) -> Image:
	var image := source.duplicate() as Image
	image.convert(Image.FORMAT_RGBA8)
	if crop.size != Vector2i.ZERO: image = image.get_region(crop)
	if image.get_size() != frame: image.resize(frame.x, frame.y, Image.INTERPOLATE_LANCZOS)
	return image

static func extract(edited: Image, template: Image, threshold := 0.08, region: Image = null) -> Image:
	var width := edited.get_width()
	var height := edited.get_height()
	var a := edited.get_data()
	var b := template.get_data()
	var mask := PackedByteArray()
	if region != null:
		var fitted := fit(region, Vector2i(width, height))
		mask = fitted.get_data()
	var out := a.duplicate()
	for i in width * height:
		var k := i * 4
		var difference := maxi(absi(a[k] - b[k]), maxi(absi(a[k + 1] - b[k + 1]), maxi(absi(a[k + 2] - b[k + 2]), absi(a[k + 3] - b[k + 3])))) / 255.0
		var keep := smoothstep(threshold, threshold * 2.0, difference)
		if region != null: keep *= mask[k] / 255.0
		out[k + 3] = int(a[k + 3] * keep)
	return Image.create_from_data(width, height, false, Image.FORMAT_RGBA8, out)

static func median_value(image: Image) -> float:
	var bytes := image.get_data()
	var histogram := PackedInt32Array()
	histogram.resize(256)
	var count := 0
	for i in image.get_width() * image.get_height():
		var k := i * 4
		if bytes[k + 3] <= 128: continue
		histogram[int(0.299 * bytes[k] + 0.587 * bytes[k + 1] + 0.114 * bytes[k + 2])] += 1
		count += 1
	if count == 0: return 0.5
	var seen := 0
	for value in 256:
		seen += histogram[value]
		if seen * 2 >= count: return value / 255.0
	return 0.5

static func ramp(image: Image) -> Image:
	var median := clampf(median_value(image), 0.05, 0.95)
	var bytes := image.get_data()
	var out := bytes.duplicate()
	for i in image.get_width() * image.get_height():
		var k := i * 4
		var value := (0.299 * bytes[k] + 0.587 * bytes[k + 1] + 0.114 * bytes[k + 2]) / 255.0
		var mapped := value * 0.5 / median if value <= median else 0.5 + (value - median) * 0.5 / (1.0 - median)
		var gray := int(clampf(mapped, 0.0, 1.0) * 255.0)
		out[k] = gray
		out[k + 1] = gray
		out[k + 2] = gray
	return Image.create_from_data(image.get_width(), image.get_height(), false, Image.FORMAT_RGBA8, out)

static func clean(image: Image, floor_alpha := 10) -> Image:
	var bytes := image.get_data()
	for i in image.get_width() * image.get_height():
		if bytes[i * 4 + 3] < floor_alpha: bytes[i * 4 + 3] = 0
	return Image.create_from_data(image.get_width(), image.get_height(), false, Image.FORMAT_RGBA8, bytes)
