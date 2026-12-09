extends "res://tools/keeper_review_raster.gd"

# Art-only input adapter. Composition, ramp and patterns inherit the shared CPU
# renderer unchanged; decode actual imported Texture2D pixels instead of raw PNG.
# Still no GPU/shader/device proof. Headless Dummy only.
var imported_sizes := {}

func raster(path: String, scale: float, frame := Vector2i(512, 640)) -> Image:
	var key := "imported:%s@%s" % [path, scale]
	if cache.has(key): return cache[key]
	var texture := load(path) as Texture2D
	if texture == null:
		push_error("Cannot decode imported texture: " + path)
		return null
	var im: Image = texture.get_image()
	if im == null or im.is_empty():
		push_error("Headless imported pixels unavailable: " + path)
		return null
	imported_sizes[path] = [im.get_width(), im.get_height()]
	im.convert(Image.FORMAT_RGBA8)
	im.resize(int(frame.x * scale), int(frame.y * scale), Image.INTERPOLATE_LANCZOS)
	cache[key] = im
	return im

func run() -> void:
	super.run()
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if not args.is_empty():
		var f := FileAccess.open(args[0] + ".imports.json", FileAccess.WRITE)
		f.store_string(JSON.stringify({"imported_sizes": imported_sizes,
			"note": "Imported pixels + shared CPU composition, not GPU/device proof"}, "  "))
		f.close()
