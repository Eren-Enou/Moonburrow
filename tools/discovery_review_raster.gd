extends SceneTree

# Headless review sheet of every painted find (no window, GPU or audio): each
# icon over a dimmed 540x300 cover-crop of its place's painting, as in
# MoonWanderView.find_stage. Approximates the UI for art review only; the
# phone screenshots in ART_REVIEW_WANDERINGS.md show the real thing.
#   godot --headless --path . --script tools/discovery_review_raster.gd -- OUT.png

func cover(image: Image, size: Vector2i) -> Image:
	var factor := maxf(float(size.x) / image.get_width(), float(size.y) / image.get_height())
	var scaled := image.duplicate() as Image
	scaled.resize(int(ceil(image.get_width() * factor)), int(ceil(image.get_height() * factor)), Image.INTERPOLATE_BILINEAR)
	return scaled.get_region(Rect2i((scaled.get_size() - size) / 2, size))

func _initialize() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	var wander := MoonWandering.new()
	var finds: Array = []
	for place in wander.data.locations:
		for point in place.points:
			if str(point.icon).begins_with("res://assets/discoveries/"): finds.append([place, point])
	var cell := Vector2i(540, 300)
	var columns := 2
	var rows := int(ceil(finds.size() / float(columns)))
	var sheet := Image.create_empty(columns * (cell.x + 12) + 12, rows * (cell.y + 12) + 12, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("17131f"))
	for index in finds.size():
		var place: Dictionary = finds[index][0]
		var point: Dictionary = finds[index][1]
		var painting := Image.load_from_file(ProjectSettings.globalize_path(place.art))
		painting.convert(Image.FORMAT_RGBA8)
		if place.has("region"): painting = painting.get_region(Rect2i(place.region[0], place.region[1], place.region[2], place.region[3]))
		var stage := cover(painting, cell)
		var dim := Color(place.tint) * Color(0.8, 0.8, 0.85, 1.0)
		for y in stage.get_height():
			for x in stage.get_width():
				var c := stage.get_pixel(x, y)
				stage.set_pixel(x, y, Color(c.r * dim.r, c.g * dim.g, c.b * dim.b, 1.0))
		var icon := Image.load_from_file(ProjectSettings.globalize_path(point.icon))
		icon.convert(Image.FORMAT_RGBA8)
		icon.resize(cell.y - 80, cell.y - 80, Image.INTERPOLATE_LANCZOS)
		stage.blend_rect(icon, Rect2i(Vector2i.ZERO, icon.get_size()), Vector2i((cell.x - icon.get_width()) / 2, 40))
		var at := Vector2i(12 + (index % columns) * (cell.x + 12), 12 + (index / columns) * (cell.y + 12))
		sheet.blit_rect(stage, Rect2i(Vector2i.ZERO, cell), at)
		print("%d %s (%s)" % [index + 1, point.id, place.id])
	var error := sheet.save_png(out)
	print("DISCOVERY REVIEW: ", out, " ", sheet.get_size(), " error ", error)
	quit(0 if error == OK else 1)
