extends SceneTree

# Headless review sheet for Wanderings scenes (no window, no audio, no GPU):
# each place's painting cover-cropped into the 540×600 scene space with its
# tint, glimmer rings with icons, and visiting familiars, as laid out by
# MoonWanderView. Approximates the UI for composition review only.
#   godot --headless --audio-driver Dummy --path . --script tools/wander_review_raster.gd -- OUT.png [scale]

func _initialize() -> void:
	call_deferred("run")

func load_image(path: String) -> Image:
	var image := Image.load_from_file(path)
	image.convert(Image.FORMAT_RGBA8)
	return image

func cover(image: Image, size: Vector2i) -> Image:
	var factor := maxf(float(size.x) / image.get_width(), float(size.y) / image.get_height())
	var scaled := image.duplicate() as Image
	scaled.resize(int(ceil(image.get_width() * factor)), int(ceil(image.get_height() * factor)), Image.INTERPOLATE_BILINEAR)
	var offset := (scaled.get_size() - size) / 2
	return scaled.get_region(Rect2i(offset, size))

func tint(image: Image, color: Color) -> void:
	for y in image.get_height():
		for x in image.get_width():
			image.set_pixel(x, y, image.get_pixel(x, y) * Color(color.r, color.g, color.b, 1.0))

func paste(target: Image, source_path: String, center: Vector2, box: Vector2, alpha := 1.0) -> void:
	var art := load_image(source_path)
	var factor := minf(box.x / art.get_width(), box.y / art.get_height())
	art.resize(maxi(1, int(art.get_width() * factor)), maxi(1, int(art.get_height() * factor)), Image.INTERPOLATE_BILINEAR)
	if alpha < 1.0:
		for y in art.get_height():
			for x in art.get_width():
				var c := art.get_pixel(x, y)
				art.set_pixel(x, y, Color(c.r, c.g, c.b, c.a * alpha))
	target.blend_rect(art, Rect2i(Vector2i.ZERO, art.get_size()), Vector2i(center - Vector2(art.get_size()) * 0.5))

func ring(target: Image, center: Vector2, radius: float, color: Color) -> void:
	for y in range(int(center.y - radius), int(center.y + radius) + 1):
		for x in range(int(center.x - radius), int(center.x + radius) + 1):
			if x < 0 or y < 0 or x >= target.get_width() or y >= target.get_height(): continue
			var d := Vector2(x, y).distance_to(center)
			if d <= radius:
				var fill := Color(0.13, 0.11, 0.18, 0.72) if d < radius - 3 else color
				target.set_pixel(x, y, target.get_pixel(x, y).blend(fill))

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var scale := float(args[1]) if args.size() > 1 else 0.5
	var wander := MoonWandering.new()
	var catalog := MoonCatalog.new()
	var cell := Vector2i(int(540 * scale), int(600 * scale))
	var places: Array = wander.data.locations
	var sheet := Image.create_empty(places.size() * (cell.x + 10) + 10, cell.y + 20, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("1c1724"))
	for index in places.size():
		var item: Dictionary = places[index]
		var source := load_image(item.art)
		if item.has("region"): source = source.get_region(Rect2i(item.region[0], item.region[1], item.region[2], item.region[3]))
		var scene := cover(source, cell)
		tint(scene, Color(item.tint))
		for guest in item.get("visitors", []):
			paste(scene, catalog.find_entry("familiars", guest.familiar).art, Vector2(guest.at[0], guest.at[1]) * scale, Vector2(104, 104) * scale)
		for entry in item.points:
			var center := Vector2(entry.at[0], entry.at[1]) * scale
			ring(scene, center, 44 * scale, MoonUI.GOLD)
			paste(scene, entry.icon, center, Vector2(68, 68) * scale)
		sheet.blend_rect(scene, Rect2i(Vector2i.ZERO, cell), Vector2i(10 + index * (cell.x + 10), 10))
	var error := sheet.save_png(args[0])
	print("WANDER REVIEW: ", args[0], " ", sheet.get_size(), " error ", error)
	quit(0 if error == OK else 1)
