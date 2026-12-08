class_name MoonKeeperPackCheck
extends RefCounted

# Production-method-neutral contract check for Keeper portrait component
# packs (procedural SVG, hand-drawn vector, painted PNG/WebP or hybrids).
# Every layer is a full-frame transparent image aligned to the base canvas
# (512×640 frame; raster layers may be any exact multiple, e.g. 1024×1280).
# Layers with a color channel must be grayscale so recoloring stays exact:
#   tint "multiply" (default): white = the chosen color.
#   tint "ramp": black = deep shade, mid-gray = the chosen color, white = highlight.
# Untinted layers (ink, eye whites, metals, lace, backgrounds) keep their colors.

const FORMATS := ["svg", "png", "webp"]
const GRAY_TOLERANCE := 0.09

var errors := PackedStringArray()
var layers_checked := 0

func load_layer(path: String) -> Image:
	if path.get_extension().to_lower() == "svg":
		var image := Image.new()
		if image.load_svg_from_string(FileAccess.get_file_as_string(path), 0.5) != OK: return null
		return image
	var raster := Image.load_from_file(path)
	return raster if raster != null and not raster.is_empty() else null

func check(data: Dictionary) -> PackedStringArray:
	errors.clear()
	layers_checked = 0
	var seen := {}
	for section in ["bases", "parts"]:
		for item in data.get(section, []):
			var canvas: Array = [512, 640]
			if section == "bases": canvas = item.canvas
			var background: bool = section == "parts" and item.slot == "background"
			for contribution in item.layers:
				var path: String = contribution.art
				if seen.has(path): continue
				seen[path] = true
				check_layer(item.id, path, contribution.channel != "", background, canvas)
	return errors

func check_layer(owner: String, path: String, tinted: bool, background: bool, canvas: Array) -> void:
	layers_checked += 1
	var label := owner + " " + path.get_file()
	if path.get_extension().to_lower() not in FORMATS:
		errors.append("Unsupported layer format: " + label)
		return
	if not FileAccess.file_exists(path):
		errors.append("Missing layer: " + label)
		return
	var image := load_layer(path)
	if image == null:
		errors.append("Layer does not decode: " + label)
		return
	image.convert(Image.FORMAT_RGBA8)
	var width := image.get_width()
	var height := image.get_height()
	if width * int(canvas[1]) != height * int(canvas[0]):
		errors.append("Layer is not aligned to the %dx%d frame (%dx%d): %s" % [canvas[0], canvas[1], width, height, label])
	if path.get_extension().to_lower() != "svg" and width < int(canvas[0]):
		errors.append("Raster layer is smaller than the frame: " + label)
	var bytes := image.get_data()
	var visible := 0
	var transparent := 0
	var colored := 0
	var step := maxi(1, (width * height) / 20000)
	var i := 0
	while i < width * height:
		var a := bytes[i * 4 + 3]
		if a == 0: transparent += 1
		else: visible += 1
		if tinted and a > 128:
			var r := bytes[i * 4]
			var g := bytes[i * 4 + 1]
			var b := bytes[i * 4 + 2]
			if (maxi(r, maxi(g, b)) - mini(r, mini(g, b))) / 255.0 > GRAY_TOLERANCE: colored += 1
		i += step
	if visible == 0: errors.append("Layer is empty: " + label)
	if not background and transparent == 0: errors.append("Non-background layer has no transparency: " + label)
	if tinted and colored > 0: errors.append("Recolorable layer is not grayscale (%d sampled colored pixels): %s" % [colored, label])
