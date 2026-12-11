extends SceneTree

# Headless Keeper portrait review renderer: no window, no audio, no GPU.
# Rasterizes each SVG layer with Godot's own SVG loader (ThorVG, the same
# rasterizer the importer uses) and composes it like MoonKeeperPortrait and
# portrait_tint.gdshader: ascending layer order, RGB multiply tint, UV-based
# split/streak/gradient masks. Review evidence only, not device proof.
#
# Usage (from the repo root):
#   godot --headless --audio-driver Dummy --path . --script tools/keeper_review_raster.gd -- OUTPUT.png [scale] [columns] [catalog=res://….json] [section=review_looks] [look names…]
# scale 0.5 renders 256×320 cells. With no names, every look in the section is drawn.
# catalog= renders a review catalog (e.g. a pilot) instead of the live one.
# section=slot:<slot> or section=bases renders component studies.
# makeup=<amount> puts the playtest's synthetic makeup (all five kinds, vivid
# colours) on every look, for comparing with the phone's makeup rehearsal.

var registry := MoonKeeperCatalog.new()
var cache := {}

func _initialize() -> void:
	call_deferred("run")

func raster(path: String, scale: float, frame := Vector2i(512, 640)) -> Image:
	var key := "%s@%s" % [path, scale]
	if cache.has(key): return cache[key]
	var image := Image.new()
	var error := OK
	if path.begins_with("synthetic://"):
		image = load("res://tests/android_playtest_entry.gd").synthetic_makeup_image(path)
		image.resize(int(frame.x * scale), int(frame.y * scale), Image.INTERPOLATE_LANCZOS)
	elif path.get_extension().to_lower() == "svg":
		error = image.load_svg_from_string(FileAccess.get_file_as_string(path), scale)
	else:
		# Raster components (PNG/WebP) may be drawn at any multiple of the frame.
		image = Image.load_from_file(path)
		error = OK if image != null and not image.is_empty() else FAILED
		if error == OK: image.resize(int(frame.x * scale), int(frame.y * scale), Image.INTERPOLATE_LANCZOS)
	if error != OK:
		push_error("Could not rasterize " + path)
		return null
	image.convert(Image.FORMAT_RGBA8)
	cache[key] = image
	return image

func color_of(value: Array) -> Color:
	return Color(value[0], value[1], value[2], value[3])

# An authored dye mask, read as numbers (red = weight), scaled to the layer.
func mask_image(path: String, size: Vector2i) -> Image:
	var key := "mask:%s@%s" % [path, size]
	if cache.has(key): return cache[key]
	var image := Image.load_from_file(path)
	if image == null or image.is_empty():
		push_error("Could not read dye mask " + path)
		return null
	image.convert(Image.FORMAT_RGBA8)
	image.resize(size.x, size.y, Image.INTERPOLATE_BILINEAR)
	cache[key] = image
	return image

# `shown`: the slots to draw ("base" included), or empty for everything.
func portrait(appearance: Dictionary, scale: float, shown: Array = []) -> Image:
	var frame: Array = registry.entry("bases", appearance.base).canvas
	var size := Vector2i(int(frame[0] * scale), int(frame[1] * scale))
	var canvas := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	for contribution in registry.layers(appearance):
		if not shown.is_empty() and contribution.slot not in shown: continue
		var layer := raster(contribution.art, scale, Vector2i(int(frame[0]), int(frame[1])))
		if layer == null: continue
		if contribution.has("cosmetic"):
			# Same as the portrait: tint by the makeup colour, fade by amount.
			layer = MoonPortraitTint.tinted(layer, color_of(contribution.color), Color.WHITE, 0, contribution.tint == "ramp", null)
			layer = MoonPortraitTint.faded(layer, float(contribution.amount))
		elif contribution.channel != "":
			var mode := 0
			var secondary := Color.WHITE
			var mask: Image = null
			if contribution.hair_pattern:
				mode = registry.data.hair_patterns.find(appearance.hair_pattern)
				secondary = color_of(appearance.colors.hair_secondary)
				var mask_path := MoonKeeperCatalog.dye_mask_path(contribution, appearance.hair_pattern)
				if not mask_path.is_empty(): mask = mask_image(mask_path, layer.get_size())
			layer = MoonPortraitTint.tinted(layer, color_of(appearance.colors[contribution.channel]), secondary, mode, contribution.get("tint", "multiply") == "ramp", mask)
		var at := Vector2i.ZERO
		if contribution.has("fit"):
			# Placed as the portrait places it; what falls outside is cut off.
			var fit: Array = contribution.fit
			layer = layer.duplicate()
			layer.resize(maxi(1, roundi(fit[2] * scale)), maxi(1, roundi(fit[3] * scale)), Image.INTERPOLATE_LANCZOS)
			at = Vector2i(roundi(fit[0] * scale), roundi(fit[1] * scale))
			var inside := Rect2i(Vector2i.ZERO, size).intersection(Rect2i(at, layer.get_size()))
			layer = layer.get_region(Rect2i(inside.position - at, inside.size))
			at = inside.position
		canvas.blend_rect(layer, Rect2i(Vector2i.ZERO, layer.get_size()), at)
	return canvas

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		printerr("Usage: -- OUTPUT.png [scale] [columns] [look names…]")
		quit(1)
		return
	var output: String = args[0]
	var scale := float(args[1]) if args.size() > 1 else 0.5
	var columns := int(args[2]) if args.size() > 2 else 3
	var wanted: Array = []
	var section := "review_looks"
	var room_path := ""
	var makeup := -1.0
	for arg in args.slice(3):
		if arg.begins_with("catalog="): registry.data = JSON.parse_string(FileAccess.get_file_as_string(arg.trim_prefix("catalog=")))
		elif arg.begins_with("section="): section = arg.trim_prefix("section=")
		elif arg.begins_with("room="): room_path = arg.trim_prefix("room=")
		elif arg.begins_with("makeup="): makeup = float(arg.trim_prefix("makeup="))
		else: wanted.append(arg)
	var looks: Array = []
	if section.begins_with("slot:") or section == "bases":
		looks = studies(section)
	else:
		for look in registry.data.get(section, []):
			if wanted.is_empty() or look.name in wanted: looks.append(look)
	if makeup >= 0.0:
		registry.data = load("res://tests/android_playtest_entry.gd").synthetic_makeup(registry.data)
		var colours := {"shadow": [0.1, 0.75, 0.9, 1.0], "blush": [1.0, 0.2, 0.5, 1.0], "liner": [0.05, 0.05, 0.05, 1.0], "lashes": [0.9, 0.85, 0.1, 1.0], "lipstick": [0.85, 0.0, 0.1, 1.0]}
		var styles := {"shadow": "soft_wash", "blush": "rosy", "liner": "wing", "lashes": "flutter", "lipstick": "satin"}
		for look in looks:
			look.appearance["cosmetics"] = {}
			for kind in styles: look.appearance.cosmetics[kind] = {"style": styles[kind], "color": colours[kind], "amount": makeup}
	if looks.is_empty():
		printerr("No matching review looks")
		quit(1)
		return
	if not room_path.is_empty():
		rooms(output, room_path, looks, scale)
		return
	var frame: Array = registry.entry("bases", looks[0].appearance.base).canvas
	var cell := Vector2i(int(frame[0] * scale), int(frame[1] * scale))
	var gap := 12
	var rows := int(ceil(looks.size() / float(columns)))
	var sheet := Image.create_empty(columns * (cell.x + gap) + gap, rows * (cell.y + gap) + gap, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("1c1724"))
	for index in looks.size():
		var start := Time.get_ticks_msec()
		var image := portrait(looks[index].appearance, scale)
		var at := Vector2i(gap + (index % columns) * (cell.x + gap), gap + (index / columns) * (cell.y + gap))
		sheet.blend_rect(image, Rect2i(Vector2i.ZERO, image.get_size()), at)
		print("rendered ", looks[index].name, " in ", Time.get_ticks_msec() - start, " ms")
	var error := sheet.save_png(output)
	print("KEEPER REVIEW RASTER: ", output, " ", sheet.get_size(), " error ", error)
	quit(0 if error == OK else 1)

# Component studies: the first review look with every part of one slot
# swapped in ("slot:rear_hair"), or with every base swapped in ("bases").
# Parts incompatible with the look's base are skipped.
func studies(section: String) -> Array:
	var source: Dictionary = registry.data.review_looks[0].appearance if not registry.data.get("review_looks", []).is_empty() else registry.default_appearance()
	var result: Array = []
	if section == "bases":
		for base in registry.data.bases:
			var look: Dictionary = source.duplicate(true)
			look.base = base.id
			for slot in look.parts.keys():
				if base.id not in registry.entry("parts", look.parts[slot]).compatible_bases: look.parts.erase(slot)
			if registry.valid_appearance(look, [], true): result.append({"name": base.name, "appearance": look})
		return result
	var slot := section.trim_prefix("slot:")
	for part in registry.data.parts:
		if part.slot != slot or source.base not in part.compatible_bases: continue
		var look: Dictionary = source.duplicate(true)
		look.parts[slot] = part.id
		for other in look.parts.keys():
			if other != slot and look.parts[other] in part.excludes: look.parts.erase(other)
		if registry.valid_appearance(look, [], true): result.append({"name": part.name, "appearance": look})
	return result

# Room composite in the Home page's 540×600 placement space, using the first
# entry of content/sanctuary_frames.json: gold 3px border, 5px inset, portrait
# fitted like MoonKeeperPortrait. Approximates app.gd's layout; not a capture.
func rooms(output: String, room_path: String, looks: Array, zoom: float) -> void:
	var frames: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/sanctuary_frames.json"))
	var spot: Dictionary = frames.frames[0]
	var k := maxf(zoom, 1.0)
	var room_size := Vector2i(int(540 * k), int(600 * k))
	var gap := 12
	var sheet := Image.create_empty(looks.size() * (room_size.x + gap) + gap, room_size.y + 2 * gap, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("1c1724"))
	var environment := Image.load_from_file(room_path)
	environment.convert(Image.FORMAT_RGBA8)
	var fit := minf(room_size.x / float(environment.get_width()), room_size.y / float(environment.get_height()))
	environment.resize(int(environment.get_width() * fit), int(environment.get_height() * fit), Image.INTERPOLATE_LANCZOS)
	for index in looks.size():
		var room := Image.create_empty(room_size.x, room_size.y, false, Image.FORMAT_RGBA8)
		room.fill(Color("1c1724"))
		room.blend_rect(environment, Rect2i(Vector2i.ZERO, environment.get_size()), (room_size - environment.get_size()) / 2)
		var box_size := Vector2(float(spot.size[0]), float(spot.size[1])) * k
		var box_at := Vector2(float(spot.position[0]), float(spot.position[1])) * k - box_size * 0.5
		room.fill_rect(Rect2i(Vector2i(box_at + Vector2(2, 4) * k), Vector2i(box_size)), Color(0, 0, 0, 0.45))
		room.fill_rect(Rect2i(Vector2i(box_at), Vector2i(box_size)), MoonUI.GOLD)
		room.fill_rect(Rect2i(Vector2i(box_at + Vector2(3, 3) * k), Vector2i(box_size - Vector2(6, 6) * k)), Color("241d2e"))
		var inner := box_size - Vector2(10, 10) * k
		var picture := portrait(looks[index].appearance, 1.0)
		var pfit := minf(inner.x / picture.get_width(), inner.y / picture.get_height())
		picture.resize(int(picture.get_width() * pfit), int(picture.get_height() * pfit), Image.INTERPOLATE_LANCZOS)
		var picture_at := box_at + Vector2(5, 5) * k + (inner - Vector2(picture.get_size())) * 0.5
		room.blend_rect(picture, Rect2i(Vector2i.ZERO, picture.get_size()), Vector2i(picture_at))
		sheet.blend_rect(room, Rect2i(Vector2i.ZERO, room.get_size()), Vector2i(gap + index * (room_size.x + gap), gap))
		print("room ", looks[index].name)
	var error := sheet.save_png(output)
	print("KEEPER REVIEW RASTER: ", output, " ", sheet.get_size(), " error ", error)
	quit(0 if error == OK else 1)
