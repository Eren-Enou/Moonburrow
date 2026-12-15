extends RefCounted

# Checks a set of stacked, interchangeable picture layers, such as Button's
# table: one frame, real transparency, nothing cut off, nothing hidden, every
# combination. Reads the art; never writes to it. What it finds about looks
# (faint, crowded, drifting) are questions for a person, not judgements.

const ALPHA_SEEN := 26       # of 255: less than this is not really there
const SMALL := 4             # combinations are weighed at a quarter size
const PHONES := [["Galaxy S26 Ultra, in the tale", 1067], ["Moto G, in the tale", 533], ["Moto G, on the journal card", 363]]
# Set against the placeholder table, whose two known faults they find (the
# celestial cups on midnight blue, the lantern against the teapot) while
# leaving the other combinations alone. A guide, not a rule.
const FAINT := 0.10
const CROWDED := 0.97
const BEHIND := Color("0a0812")   # the dialog behind a tale's picture

var kit := {}
var folder := ""
var canvas := Vector2i.ZERO
var errors: Array = []
var warnings: Array = []
var notes: Array = []
# Per layer: {"entry", "image", "small", "sha256", "box", "seen", "centre", "status"}
var layers: Array = []
var missing: Array = []

# --- Kits ------------------------------------------------------------------

# A kit that describes a scene the game already has, as it is.
#
# Only scenes whose every layer fills the frame are kits. A scene with a
# `canvas` places its pieces (Velvet's masks), which is not what a kit
# describes: its own tests check those (tests/painted_scenes_test.gd).
static func of_scene(scene_id: String) -> Dictionary:
	var scene := MoonTales.scene_def(scene_id)
	if scene.is_empty() or scene.has("canvas"): return {}
	var result := {"kit": scene_id, "scene": scene_id, "canvas": [1280, 800], "defaults": {}, "layers": []}
	var lowest := 1 << 30
	for layer in scene.base: lowest = mini(lowest, int(layer.order))
	for layer in scene.base:
		var entry := described(layer, "base")
		if int(layer.order) == lowest: entry.opaque = true
		result.layers.append(entry)
	for category in scene.categories:
		result.defaults[category.id] = category.options[0].id
		for option in category.options:
			for layer in option.layers: result.layers.append(described(layer, str(category.id), str(option.id)))
	return result

static func described(layer: Dictionary, group: String, option: String = "") -> Dictionary:
	var entry := {"file": str(layer.art), "group": group}
	if not option.is_empty(): entry.option = option
	entry.order = int(layer.order)
	entry.status = "placeholder" if str(layer.art).contains("/placeholder/") else "draft"
	return entry

# The same scene as a list of files somebody is about to paint.
static func to_paint(scene_id: String) -> Dictionary:
	var result := of_scene(scene_id)
	var used := {}
	for entry in result.get("layers", []):
		var name: String = "base_%s" % str(entry.file).get_file().get_basename() if entry.group == "base" else "%s_%s" % [entry.group, entry.option]
		used[name] = int(used.get(name, 0)) + 1
		entry.file = name + ("_%d" % used[name] if used[name] > 1 else "") + ".png"
		entry.status = "draft"
	if not result.is_empty(): result.reference = "reference_default.png"
	return result

func groups() -> Array:
	var result: Array = []
	for entry in kit.layers:
		if entry.group != "base" and entry.group not in result: result.append(entry.group)
	return result

func options(group: String) -> Array:
	var result: Array = []
	for entry in kit.layers:
		if entry.group == group and entry.option not in result: result.append(entry.option)
	return result

# Every supported combination, in the kit's order: [{group: option}].
func combinations() -> Array:
	var result: Array = [{}]
	for group in groups():
		var grown: Array = []
		for combo in result:
			for option in options(group):
				var next: Dictionary = combo.duplicate()
				next[group] = option
				grown.append(next)
		result = grown
	return result

# The same order the game uses: by number, ties as written.
static func in_order(items: Array) -> Array:
	var rows: Array = []
	for index in items.size(): rows.append([int(items[index].entry.order), index, items[index]])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	return rows.map(func(row: Array) -> Dictionary: return row[2])

func stacked(combo: Dictionary) -> Array:
	return in_order(layers.filter(func(layer: Dictionary) -> bool: return layer.entry.group == "base" or combo.get(layer.entry.group) == layer.entry.option))

static func label(combo: Dictionary) -> String:
	return " · ".join(combo.values().map(func(option: String) -> String: return option.replace("_", " ")))

func defaults() -> Dictionary:
	var result := {}
	for group in groups():
		var named: Variant = kit.get("defaults", {}).get(group)
		result[group] = named if named in options(group) else options(group)[0]
	return result

# --- Reading ---------------------------------------------------------------

func place(file: String) -> String:
	return file if file.begins_with("res://") else folder.path_join(file)

# Whether the kit itself makes sense; nothing else can be said until it does.
func read_kit(value: Variant) -> bool:
	if not value is Dictionary or not value.get("layers") is Array or not value.get("canvas") is Array or value.canvas.size() != 2:
		errors.append("The kit needs a canvas of two numbers and a list of layers.")
		return false
	kit = value
	canvas = Vector2i(int(kit.canvas[0]), int(kit.canvas[1]))
	if canvas.x < 16 or canvas.y < 16 or canvas.x > 4096 or canvas.y > 4096: errors.append("A canvas of %d × %d cannot be right." % [canvas.x, canvas.y])
	var files := {}
	for index in kit.layers.size():
		var entry: Variant = kit.layers[index]
		if not entry is Dictionary or not entry.get("file") is String or not entry.get("group") is String or not (entry.get("order") is float or entry.get("order") is int) or (entry.get("group") != "base" and not entry.get("option") is String):
			errors.append("Layer %d needs a file, a group, an order, and (unless it is the base) an option." % (index + 1))
			continue
		if files.has(entry.file): errors.append("%s is listed twice." % entry.file)
		files[entry.file] = true
	if not errors.is_empty(): return false
	for group in groups():
		if kit.get("defaults", {}).get(group) not in options(group): warnings.append("No default is named for %s, so the first one is used." % group)
	match_scene()
	return true

# The kit and the game must mean the same options, or painted art would have
# nowhere to go.
func match_scene() -> void:
	if not kit.has("scene"): return
	var scene := MoonTales.scene_def(str(kit.scene))
	if scene.is_empty():
		errors.append("The game has no scene called %s." % kit.scene)
		return
	for category in scene.categories:
		for option in category.options:
			# A choice to add nothing ("No ornament") has nothing to paint.
			if option.get("bare", false): continue
			if category.id not in groups() or option.id not in options(category.id): errors.append("The game offers %s / %s, and the kit has nothing for it." % [category.id, option.id])
	for group in groups():
		for option in options(group):
			if MoonTales.scene_option(scene, group, option).is_empty(): errors.append("The kit has %s / %s, and the game does not offer it." % [group, option])

func read_image(path: String) -> Image:
	if not FileAccess.file_exists(path): return null
	var image := Image.new()
	var bytes := FileAccess.get_file_as_bytes(path)
	var problem := ERR_FILE_UNRECOGNIZED
	match path.get_extension().to_lower():
		"png": problem = image.load_png_from_buffer(bytes)
		"webp": problem = image.load_webp_from_buffer(bytes)
		"svg":
			problem = image.load_svg_from_buffer(bytes)
			if problem == OK and image.get_width() != canvas.x: problem = image.load_svg_from_buffer(bytes, canvas.x / float(image.get_width()))
	return image if problem == OK else null

func load_layers() -> void:
	var known := {}
	for entry in kit.layers:
		var path := place(entry.file)
		if not FileAccess.file_exists(path):
			missing.append(entry.file)
			continue
		var image := read_image(path)
		if image == null:
			errors.append("%s cannot be read as a picture." % entry.file)
			continue
		if image.get_size() != canvas:
			errors.append("%s is %d × %d; every layer is the whole %d × %d frame." % [entry.file, image.get_width(), image.get_height(), canvas.x, canvas.y])
			continue
		var layer := {"entry": entry, "sha256": FileAccess.get_sha256(path)}
		if image.detect_alpha() == Image.ALPHA_NONE and not entry.get("opaque", false): errors.append("%s has no transparency at all, so it would cover everything beneath it." % entry.file.get_file())
		if known.has(layer.sha256): warnings.append("%s is the same picture as %s." % [entry.file.get_file(), known[layer.sha256]])
		known[layer.sha256] = entry.file.get_file()
		image.convert(Image.FORMAT_RGBA8)
		layer.image = image
		# Premultiplied before it is made smaller, so that the colour of
		# see-through parts does not bleed in.
		var small: Image = image.duplicate()
		small.premultiply_alpha()
		small.resize(canvas.x / SMALL, canvas.y / SMALL, Image.INTERPOLATE_BILINEAR)
		layer.small = small.get_data()
		layers.append(layer)
		look_at_one(layer)
		approval(layer)
	if not missing.is_empty(): warnings.append("Not delivered yet (%d): %s" % [missing.size(), ", ".join(missing)])

# --- One layer -------------------------------------------------------------

func look_at_one(layer: Dictionary) -> void:
	var entry: Dictionary = layer.entry
	var data: PackedByteArray = layer.image.get_data()
	var wide := canvas.x
	var high := canvas.y
	var name: String = entry.file.get_file()
	# The frame's own edge, at full size: what touches it is cut off, or is a
	# background nobody meant to keep.
	var touching := {"top": 0, "bottom": 0, "left": 0, "right": 0}
	for x in wide:
		if data[x * 4 + 3] >= ALPHA_SEEN: touching.top += 1
		if data[((high - 1) * wide + x) * 4 + 3] >= ALPHA_SEEN: touching.bottom += 1
	for y in high:
		if data[y * wide * 4 + 3] >= ALPHA_SEEN: touching.left += 1
		if data[(y * wide + wide - 1) * 4 + 3] >= ALPHA_SEEN: touching.right += 1
	var edge: int = touching.top + touching.bottom + touching.left + touching.right
	# Everything else on every second pixel, which is plenty.
	var left := wide
	var right := -1
	var top := high
	var bottom := -1
	var faint_pixels := 0
	var seen := 0
	var partial := 0
	var pale := 0
	var solid_pale := 0
	var dark := 0
	var weight := Vector2.ZERO
	for y in range(0, high, 2):
		var row := y * wide * 4
		for x in range(0, wide, 2):
			var at := row + x * 4
			var alpha := data[at + 3]
			if alpha == 0: continue
			if alpha < ALPHA_SEEN:
				faint_pixels += 1
				continue
			left = mini(left, x)
			right = maxi(right, x)
			top = mini(top, y)
			bottom = maxi(bottom, y)
			seen += 1
			weight += Vector2(x, y)
			var bright := (data[at] + data[at + 1] + data[at + 2]) / 3
			if alpha >= 160:
				if bright > 238: solid_pale += 1
			else:
				partial += 1
				if bright > 238: pale += 1
				elif bright < 10: dark += 1
	var all := ceili(wide / 2.0) * ceili(high / 2.0)
	layer.seen = seen / float(all)
	layer.box = Rect2i(left, top, right - left + 2, bottom - top + 2) if seen > 0 else Rect2i()
	layer.centre = weight / maxf(seen, 1)
	if seen == 0:
		errors.append("%s is empty." % name)
		return
	if entry.get("opaque", false):
		if layer.seen < 0.999: notes.append("%s may fill the frame and does not, so what is behind the picture shows around it." % name)
		return
	if edge > (wide + high) * 2 * 0.6: errors.append("%s fills the frame out to its edges: a background was left in." % name)
	elif edge > 0:
		var sides: Array = touching.keys().filter(func(side: String) -> bool: return touching[side] > 0)
		warnings.append("%s reaches the %s edge of the frame, so it may be cut off there." % [name, " and ".join(sides)])
	if checkered(data): errors.append("%s seems to have a checkerboard painted into it where it should be see-through." % name)
	if faint_pixels > all * 0.25: notes.append("%s has a very faint haze over %d%% of the frame. Invisible alone, it can show as a patch on a dark cloth." % [name, roundi(faint_pixels * 100.0 / all)])
	# White china and white sparkles have pale edges of their own.
	var solid := seen - partial
	if partial > 100 and pale > partial * 0.5 and solid > partial and solid_pale < solid * 0.3: warnings.append("%s has a pale edge, as if it was cut from a white page." % name)
	elif partial > 100 and dark > partial * 0.6: notes.append("%s has a nearly black soft edge. That is right for a shadow and wrong for a cut-out." % name)

# Two alternating flat grays in the corner, where there should be nothing.
func checkered(data: PackedByteArray) -> bool:
	var grays := {}
	var counted := 0
	for y in range(0, mini(canvas.y, 96), 3):
		for x in range(0, mini(canvas.x, 96), 3):
			var at := (y * canvas.x + x) * 4
			if data[at + 3] < 250 or absi(data[at] - data[at + 1]) > 3 or absi(data[at + 1] - data[at + 2]) > 3: return false
			grays[data[at] / 8] = int(grays.get(data[at] / 8, 0)) + 1
			counted += 1
	if grays.size() < 2 or grays.size() > 4: return false
	var most: Array = grays.values()
	most.sort()
	return most[-1] < counted * 0.7 and most[-1] + most[-2] > counted * 0.9

# An approval belongs to exact bytes, not to a file name.
func approval(layer: Dictionary) -> void:
	var name: String = layer.entry.file.get_file()
	var given: Variant = layer.entry.get("approval")
	layer.status = str(layer.entry.get("status", "draft"))
	if given is Dictionary:
		if given.get("sha256") == layer.sha256:
			layer.status = "approved"
			return
		layer.status = "changed since approval"
		warnings.append("%s was approved on %s and has changed since, so it needs approving again." % [name, given.get("date", "?")])
	elif layer.status == "approved":
		layer.status = "draft"
		warnings.append("%s says it is approved, but nothing records who said so, or of which picture." % name)

# --- Together --------------------------------------------------------------

func look_together() -> void:
	# Options that stand in different places move about as one chooses.
	for group in groups():
		var first: Dictionary = {}
		for layer in layers:
			if layer.entry.group != group or layer.seen <= 0.0: continue
			if first.is_empty(): first = layer
			var off: Vector2 = (layer.centre - first.centre) / Vector2(canvas)
			if off.length() > 0.07: notes.append("%s stands %d%% of the frame away from %s, so it will seem to jump when chosen." % [layer.entry.file.get_file(), roundi(off.length() * 100), first.entry.file.get_file()])
	var orders := {}
	for layer in in_order(layers):
		var order := int(layer.entry.order)
		if orders.has(order) and orders[order] != layer.entry.group: notes.append("%s and %s share the order %d; the one listed first goes beneath." % [orders[order], layer.entry.group, order])
		orders[order] = layer.entry.group
	if not complete(): return
	var faint := {}
	var hidden := {}
	var crowded := {}
	for combo in combinations():
		var found_here := weigh(stacked(combo))
		for index in found_here.size():
			var found: Dictionary = found_here[index]
			var name: String = found.layer.entry.file.get_file()
			if found.shown < 0.45: hidden.get_or_add(name, []).append("%s (%d%% showing)" % [label(combo), roundi(found.shown * 100)])
			# The lowest, a cloth, is there to have things put on it.
			elif index > 0 and found.shown < CROWDED: crowded.get_or_add(name, []).append("%s (%d%%)" % [label(combo), roundi((1.0 - found.shown) * 100)])
			if found.contrast < FAINT: faint.get_or_add(name, []).append(label(combo))
	for name in hidden: warnings.append("%s is mostly covered in %s." % [name, few(hidden[name])])
	for name in crowded: notes.append("Something stands in front of part of %s in %s." % [name, few(crowded[name])])
	for name in faint: warnings.append("%s is close in colour to what is beneath it in %s. Look at it at phone size." % [name, few(faint[name])])
	compare()

# Whether every combination can be drawn.
func complete() -> bool:
	return missing.is_empty() and layers.size() == kit.layers.size()

static func few(items: Array) -> String:
	return "; ".join(items.slice(0, 4)) + ("; and %d more" % (items.size() - 4) if items.size() > 4 else "")

# For each layer above the base: how much of it still shows under what comes
# later, and how far its colours are from what it lies on.
func weigh(stack: Array) -> Array:
	var count := (canvas.x / SMALL) * (canvas.y / SMALL)
	var result: Array = []
	for position in stack.size():
		if stack[position].entry.group == "base": continue
		var own: PackedByteArray = stack[position].small
		var above: Array = stack.slice(position + 1).map(func(layer: Dictionary) -> PackedByteArray: return layer.small)
		var under: Array = stack.slice(0, position).map(func(layer: Dictionary) -> PackedByteArray: return layer.small)
		var total := 0.0
		var shown := 0.0
		var apart := 0.0
		for pixel in range(0, count, 3):
			var at := pixel * 4
			var alpha := own[at + 3] / 255.0
			if alpha < 0.3: continue
			total += alpha
			var through := alpha
			for layer: PackedByteArray in above: through *= 1.0 - layer[at + 3] / 255.0
			shown += through
			var red := 0.0
			var green := 0.0
			var blue := 0.0
			for layer: PackedByteArray in under:
				var keep := 1.0 - layer[at + 3] / 255.0
				red = layer[at] + red * keep
				green = layer[at + 1] + green * keep
				blue = layer[at + 2] + blue * keep
			apart += alpha * (absf(own[at] / alpha - red) * 0.3 + absf(own[at + 1] / alpha - green) * 0.5 + absf(own[at + 2] / alpha - blue) * 0.2) / 255.0
		if total > 0.0: result.append({"layer": stack[position], "shown": shown / total, "contrast": apart / total})
	return result

# The artist's own flattened picture says how it should look together.
func compare() -> void:
	if not kit.has("reference"): return
	var image := read_image(place(str(kit.reference)))
	if image == null:
		notes.append("No %s yet. With the flattened picture, alignment can be checked against what was meant." % kit.reference)
		return
	if image.get_size() != canvas:
		errors.append("%s is %d × %d, not %d × %d." % [kit.reference, image.get_width(), image.get_height(), canvas.x, canvas.y])
		return
	image.convert(Image.FORMAT_RGBA8)
	var made := picture(defaults())
	for either in [image, made]: either.resize(canvas.x / SMALL, canvas.y / SMALL, Image.INTERPOLATE_BILINEAR)
	var still := difference(image, made, Vector2i.ZERO)
	if still <= 0.012:
		notes.append("The default layers add up to %s (%.1f%% apart)." % [kit.reference, still * 100])
		return
	var best := INF
	var shift := Vector2i.ZERO
	for y in range(-6, 7):
		for x in range(-6, 7):
			var found := difference(image, made, Vector2i(x, y))
			if found < best:
				best = found
				shift = Vector2i(x, y)
	if shift != Vector2i.ZERO and best < still * 0.6: errors.append("The layers are shifted from %s by about (%d, %d) pixels." % [kit.reference, -shift.x * SMALL, -shift.y * SMALL])
	else: warnings.append("The default layers do not add up to %s (%.1f%% apart). Something is missing, moved or recoloured." % [kit.reference, still * 100])

# How far `b` is from `a` moved by `shift`, 0 to 1.
static func difference(a: Image, b: Image, shift: Vector2i) -> float:
	var first := a.get_data()
	var second := b.get_data()
	var size := a.get_size()
	var total := 0
	var count := 0
	for y in range(8, size.y - 8, 3):
		for x in range(8, size.x - 8, 3):
			var p := ((y + shift.y) * size.x + x + shift.x) * 4
			var q := (y * size.x + x) * 4
			total += absi(first[p] - second[q]) + absi(first[p + 1] - second[q + 1]) + absi(first[p + 2] - second[q + 2])
			count += 3
	return total / (count * 255.0)

# --- Pictures and the answer -----------------------------------------------

# Drawn as the game draws it: plain blending, in order, over the dialog.
func picture(combo: Dictionary, across: int = 0) -> Image:
	var result := Image.create_empty(canvas.x, canvas.y, false, Image.FORMAT_RGBA8)
	result.fill(BEHIND)
	for layer in stacked(combo): result.blend_rect(layer.image, Rect2i(Vector2i.ZERO, canvas), Vector2i.ZERO)
	if across > 0: result.resize(across, roundi(across * canvas.y / float(canvas.x)), Image.INTERPOLATE_LANCZOS)
	return result

func run(value: Variant, from: String) -> bool:
	folder = from
	if read_kit(value):
		load_layers()
		look_together()
	return errors.is_empty()

func verdict() -> String:
	if not errors.is_empty(): return "NOT READY: %d to mend" % errors.size()
	if not missing.is_empty(): return "INCOMPLETE: %d of %d delivered, and what is here is sound" % [layers.size(), kit.layers.size()]
	var waiting := layers.filter(func(layer: Dictionary) -> bool: return layer.status != "approved").size()
	return "SOUND, with %d of %d pictures not approved yet" % [waiting, layers.size()] if waiting > 0 else "READY: sound, and every picture approved"
