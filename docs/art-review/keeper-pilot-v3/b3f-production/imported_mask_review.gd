extends "res://docs/art-review/keeper-pilot-v3/b3f-production/mask_review.gd"

# Input-only adapter: actual imported Texture2D pixels for BOTH hair and masks.
# Composition/ramp/proposed-mask behavior inherited; still CPU, not GPU proof.
var imported_sizes := {}

func pixels(path: String, scale: float, frame: Vector2i) -> Image:
	var key := "imported:" + path + "@" + str(scale)
	if cache.has(key): return cache[key]
	var texture := load(path) as Texture2D
	if texture == null:
		push_error("Imported texture missing: " + path)
		return null
	var im: Image = texture.get_image()
	if im == null or im.is_empty():
		push_error("Imported pixels unavailable: " + path)
		return null
	imported_sizes[path] = [im.get_width(), im.get_height()]
	im.convert(Image.FORMAT_RGBA8)
	im.resize(int(frame.x * scale), int(frame.y * scale), Image.INTERPOLATE_LANCZOS)
	cache[key] = im
	return im

func run() -> void:
	super.run()
	var args := OS.get_cmdline_user_args()
	var file := FileAccess.open(args[0] + ".imports.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"imported_sizes": imported_sizes,
		"scope": "Actual imported texture inputs + proposed CPU masks; no shader/GPU/export/Android acceptance"}, "  "))
