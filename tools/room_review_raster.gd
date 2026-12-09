extends SceneTree

# Headless review sheet for the sanctuary room (no window, no audio, no GPU).
# Panel 1: every nook filled with the first treasure that fits, familiars at
# their spots and the portrait frame. Panel 2: the same with each nook's box
# outlined (gold for single-category nooks, rose for shared nooks).
# Approximates MoonUI layout (keep-aspect, 540×600 reference) for composition
# review only.
#   godot --headless --audio-driver Dummy --path . --script tools/room_review_raster.gd -- OUT.png [scale] [atmosphere]

func _initialize() -> void:
	call_deferred("run")

func load_image(path: String) -> Image:
	var image := Image.load_from_file(path)
	image.convert(Image.FORMAT_RGBA8)
	return image

func contain(image: Image, box: Vector2) -> Image:
	var factor := minf(box.x / image.get_width(), box.y / image.get_height())
	var scaled := image.duplicate() as Image
	scaled.resize(maxi(1, int(image.get_width() * factor)), maxi(1, int(image.get_height() * factor)), Image.INTERPOLATE_BILINEAR)
	return scaled

func paste(target: Image, source_path: String, center: Vector2, box: Vector2) -> void:
	var art := contain(load_image(source_path), box)
	target.blend_rect(art, Rect2i(Vector2i.ZERO, art.get_size()), Vector2i(center - Vector2(art.get_size()) * 0.5))

func outline(target: Image, rect: Rect2, color: Color) -> void:
	for x in range(int(rect.position.x), int(rect.end.x)):
		for y in [int(rect.position.y), int(rect.position.y) + 1, int(rect.end.y) - 1, int(rect.end.y) - 2]:
			if x >= 0 and y >= 0 and x < target.get_width() and y < target.get_height(): target.set_pixel(x, y, color)
	for y in range(int(rect.position.y), int(rect.end.y)):
		for x in [int(rect.position.x), int(rect.position.x) + 1, int(rect.end.x) - 1, int(rect.end.x) - 2]:
			if x >= 0 and y >= 0 and x < target.get_width() and y < target.get_height(): target.set_pixel(x, y, color)

func light(image: Image, color: Color) -> void:
	for y in image.get_height():
		for x in image.get_width():
			image.set_pixel(x, y, image.get_pixel(x, y) * Color(color.r, color.g, color.b, 1.0))

func room(scale: float, boxes: bool, atmosphere: Dictionary) -> Image:
	var catalog := MoonCatalog.new()
	var size := Vector2(540, 600) * scale
	var scene := Image.create_empty(int(size.x), int(size.y), false, Image.FORMAT_RGBA8)
	scene.fill(Color("201c2c"))
	var environment := contain(load_image(catalog.data.presentation.environment), size)
	scene.blend_rect(environment, Rect2i(Vector2i.ZERO, environment.get_size()), Vector2i((size - Vector2(environment.get_size())) * 0.5))
	var used: Array = []
	var slots: Array = catalog.section("slots").duplicate()
	slots.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.z) < int(b.z))
	for slot in slots:
		for decor in catalog.section("decorations"):
			if decor.category in slot.categories and decor.id not in used:
				used.append(decor.id)
				paste(scene, decor.art, Vector2(slot.position[0], slot.position[1]) * scale, Vector2(slot.size[0], slot.size[1]) * scale)
				break
	for familiar in catalog.section("familiars"):
		var at: Array = familiar.sanctuary_position
		paste(scene, familiar.art, Vector2(at[0], at[1]) * scale, Vector2(118, 118) * scale)
	var frames: Array = JSON.parse_string(FileAccess.get_file_as_string("res://content/sanctuary_frames.json")).frames
	for frame in frames:
		var rect := Rect2((Vector2(frame.position[0], frame.position[1]) - Vector2(frame.size[0], frame.size[1]) * 0.5) * scale, Vector2(frame.size[0], frame.size[1]) * scale)
		scene.fill_rect(Rect2i(rect), Color("241d2e"))
		outline(scene, rect, MoonUI.GOLD)
	if not atmosphere.is_empty(): light(scene, Color(atmosphere.light))
	if boxes:
		for slot in slots:
			var box := Vector2(slot.size[0], slot.size[1]) * scale
			outline(scene, Rect2(Vector2(slot.position[0], slot.position[1]) * scale - box * 0.5, box), Color("e7a3c0") if slot.categories.size() > 1 else MoonUI.GOLD)
	return scene

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var out: String = args[0] if args.size() > 0 else "user://room-review.png"
	var scale: float = float(args[1]) if args.size() > 1 else 0.8
	var atmosphere: Dictionary = {}
	if args.size() > 2:
		for item in JSON.parse_string(FileAccess.get_file_as_string("res://content/sanctuary.json")).atmospheres:
			if item.id == args[2]: atmosphere = item
	var left := room(scale, false, atmosphere)
	var right := room(scale, true, atmosphere)
	var sheet := Image.create_empty(left.get_width() * 2 + 30, left.get_height() + 20, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("1c1724"))
	sheet.blend_rect(left, Rect2i(Vector2i.ZERO, left.get_size()), Vector2i(10, 10))
	sheet.blend_rect(right, Rect2i(Vector2i.ZERO, right.get_size()), Vector2i(left.get_width() + 20, 10))
	var error := sheet.save_png(out)
	print("ROOM REVIEW: %s %s error %d" % [out, sheet.get_size(), error])
	quit(0 if error == OK else 1)
