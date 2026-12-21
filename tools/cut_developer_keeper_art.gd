extends SceneTree

# Cuts the developer's December 21 paintings of the six missing Keeper pieces
# into layers for the provisional painted Atelier (Playtest only).
#
#   godot --headless --audio-driver Dummy --path . --script tools/cut_developer_keeper_art.gd
#
# The paintings are in docs/art-review/keeper_template_updates: each was made
# with ChatGPT on one of the paint templates (docs/KEEPER_ART_REQUESTS.md,
# section 3), so it is the template plus one new piece, in the place where that
# piece belongs. Over the template's flat gray, the piece is everything the
# gray does not reach from the frame's edges. Over the template's skin, it is
# what differs from the template; ChatGPT redraws the whole picture, so faint
# differences (the jaw, the neck's shading) are left out by a threshold and by
# dropping small islands.
# Nothing is repainted: every kept pixel is the developer's, except that
# recolourable parts become gray for the player's colour (the same mapping as
# MoonKeeperIngest.ramp), and the mouth is moved down to where every other
# mouth sits.
# Writes assets/keepers/pilot-v3/developer-b4/; then run
# tools/build_painted_candidate.py, which lists them in the catalogue.

const SOURCE := "res://docs/art-review/keeper_template_updates/"
const TEMPLATES := "res://docs/art-review/keeper-painted/paint-templates/"
const OUT := "res://assets/keepers/pilot-v3/developer-b4/"
const FRAME := Vector2i(1024, 1280)
# Where every painted mouth sits (mouth_smile_lip.png: x 441-582, y 768-811).
const MOUTH_CENTRE := Vector2(511.5, 789.5)

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	# Gold thread and the crescent clasp keep their colour.
	clothing("celestial_drape", "celestial_drape.png", func(h: float, s: float, v: float) -> bool: return h >= 20.0 and h <= 65.0 and s > 0.25 and v > 0.40)
	# Moss, leaves, the brass pin and the leather strap keep theirs.
	clothing("mosswild_collar", "mosswild_collar.png", func(h: float, s: float, v: float) -> bool: return (h >= 25.0 and h <= 170.0 and s > 0.15) or (h >= 5.0 and h < 40.0 and s > 0.45))
	ears()
	mouth()
	backdrop("back_prism3.png", "back_prismatic_daydream.png")
	backdrop("back_moss.png", "back_woodland_dusk.png")
	quit()

func picture(path: String) -> Image:
	var image := Image.load_from_file(ProjectSettings.globalize_path(path))
	image.convert(Image.FORMAT_RGBA8)
	if image.get_size() != FRAME: image.resize(FRAME.x, FRAME.y, Image.INTERPOLATE_LANCZOS)
	return image

func save(image: Image, name: String) -> void:
	var cleaned := MoonKeeperIngest.clean(image)
	cleaned.save_png(ProjectSettings.globalize_path(OUT + name))
	print("%s: %s" % [name, describe(cleaned)])

func describe(image: Image) -> String:
	var bytes := image.get_data()
	var low := Vector2i(FRAME); var high := Vector2i(-1, -1); var seen := 0
	for y in FRAME.y:
		for x in FRAME.x:
			if bytes[(y * FRAME.x + x) * 4 + 3] > 12:
				seen += 1
				low = Vector2i(mini(low.x, x), mini(low.y, y)); high = Vector2i(maxi(high.x, x), maxi(high.y, y))
	return "%d pixels, x %d-%d, y %d-%d" % [seen, low.x, high.x, low.y, high.y]

func hsv(bytes: PackedByteArray, i: int) -> Vector3:
	var colour := Color8(bytes[i * 4], bytes[i * 4 + 1], bytes[i * 4 + 2])
	return Vector3(colour.h * 360.0, colour.s, colour.v)

func gray_at(bytes: PackedByteArray, i: int, tolerance: int) -> bool:
	var k := i * 4
	return maxi(bytes[k], maxi(bytes[k + 1], bytes[k + 2])) - mini(bytes[k], mini(bytes[k + 1], bytes[k + 2])) <= tolerance

func distance(a: PackedByteArray, i: int, colour: Vector3i) -> float:
	var k := i * 4
	return maxi(absi(a[k] - colour.x), maxi(absi(a[k + 1] - colour.y), absi(a[k + 2] - colour.z))) / 255.0

# Every pixel the flat gray reaches from the frame's edges.
func flood(bytes: PackedByteArray, grey: Vector3i, tolerance: float) -> PackedByteArray:
	var reached := PackedByteArray(); reached.resize(FRAME.x * FRAME.y)
	var stack := PackedInt32Array()
	for x in FRAME.x:
		stack.append(x); stack.append((FRAME.y - 1) * FRAME.x + x)
	for y in FRAME.y:
		stack.append(y * FRAME.x); stack.append(y * FRAME.x + FRAME.x - 1)
	while not stack.is_empty():
		var i := stack[stack.size() - 1]
		stack.remove_at(stack.size() - 1)
		if reached[i] == 1 or distance(bytes, i, grey) > tolerance: continue
		reached[i] = 1
		var x := i % FRAME.x
		if x > 0: stack.append(i - 1)
		if x < FRAME.x - 1: stack.append(i + 1)
		if i >= FRAME.x: stack.append(i - FRAME.x)
		if i + FRAME.x < reached.size(): stack.append(i + FRAME.x)
	return reached

# Islands smaller than `smallest` pixels are drift, not paint: drop them.
func islands(weight: PackedFloat32Array, smallest: int) -> PackedFloat32Array:
	var label := PackedInt32Array(); label.resize(weight.size())
	var stack := PackedInt32Array()
	var next := 0
	for start in weight.size():
		if weight[start] < 0.5 or label[start] != 0: continue
		next += 1
		var members := PackedInt32Array([start])
		label[start] = next
		stack.append(start)
		while not stack.is_empty():
			var i := stack[stack.size() - 1]
			stack.remove_at(stack.size() - 1)
			var x := i % FRAME.x
			for j in [i - 1 if x > 0 else -1, i + 1 if x < FRAME.x - 1 else -1, i - FRAME.x, i + FRAME.x]:
				if j < 0 or j >= weight.size() or label[j] != 0 or weight[j] < 0.5: continue
				label[j] = next
				members.append(j)
				stack.append(j)
		if members.size() < smallest:
			for i in members: label[i] = -1
	# Soft edge pixels go with the island beside them, if it was kept.
	var out := weight.duplicate()
	for i in out.size():
		if label[i] == -1: out[i] = 0.0
		elif label[i] == 0 and out[i] > 0.0:
			var x := i % FRAME.x
			var near := false
			for j in [i - 1 if x > 0 else -1, i + 1 if x < FRAME.x - 1 else -1, i - FRAME.x, i + FRAME.x, i - 2 * FRAME.x, i + 2 * FRAME.x]:
				if j >= 0 and j < out.size() and label[j] > 0: near = true
			if not near: out[i] = 0.0
	return out

# Small gaps inside a piece (where its paint came close to the skin's colour)
# are part of it.
func holes(weight: PackedFloat32Array, largest: int) -> PackedFloat32Array:
	var inverse := PackedFloat32Array(); inverse.resize(weight.size())
	for i in weight.size(): inverse[i] = 1.0 if weight[i] < 0.5 else 0.0
	var kept := islands(inverse, largest + 1)
	var out := weight.duplicate()
	for i in out.size():
		if inverse[i] > 0.5 and kept[i] < 0.5: out[i] = 1.0
	return out

# Pixels that the frame's edges cannot reach without crossing the piece or a
# wall (the head) belong to the piece.
func enclosed(weight: PackedFloat32Array, wall: PackedByteArray) -> PackedFloat32Array:
	var reached := PackedByteArray(); reached.resize(weight.size())
	var stack := PackedInt32Array()
	for x in FRAME.x:
		stack.append(x); stack.append((FRAME.y - 1) * FRAME.x + x)
	for y in FRAME.y:
		stack.append(y * FRAME.x); stack.append(y * FRAME.x + FRAME.x - 1)
	while not stack.is_empty():
		var i := stack[stack.size() - 1]
		stack.remove_at(stack.size() - 1)
		if reached[i] == 1 or wall[i] == 1 or weight[i] >= 0.5: continue
		reached[i] = 1
		var x := i % FRAME.x
		if x > 0: stack.append(i - 1)
		if x < FRAME.x - 1: stack.append(i + 1)
		if i >= FRAME.x: stack.append(i - FRAME.x)
		if i + FRAME.x < reached.size(): stack.append(i + FRAME.x)
	var out := weight.duplicate()
	var filled := 0
	for i in out.size():
		if reached[i] == 0 and wall[i] == 0 and out[i] < 0.5:
			out[i] = 1.0
			filled += 1
	print("  %d enclosed pixels filled" % filled)
	return out

func closed(weight: PackedFloat32Array, by: int) -> PackedFloat32Array:
	var inverse := PackedFloat32Array(); inverse.resize(weight.size())
	var big := grown(weight, by)
	for i in big.size(): inverse[i] = 1.0 if big[i] < 0.5 else 0.0
	inverse = grown(inverse, by)
	var out := weight.duplicate()
	var filled := 0
	for i in out.size():
		if inverse[i] < 0.5 and out[i] < 0.5:
			out[i] = 1.0
			filled += 1
	print("  %d cracked pixels sealed" % filled)
	return out

func grown(weight: PackedFloat32Array, by: int) -> PackedFloat32Array:
	var out := weight.duplicate()
	for step in by:
		var source := out.duplicate()
		for i in source.size():
			if source[i] >= 0.5: continue
			var x := i % FRAME.x
			for j in [i - 1 if x > 0 else -1, i + 1 if x < FRAME.x - 1 else -1, i - FRAME.x, i + FRAME.x]:
				if j >= 0 and j < source.size() and source[j] >= 0.5:
					out[i] = 1.0
					break
	return out

# The painting's pixels, seen through a weight, as a transparent layer.
func layer(painted: Image, weight: PackedFloat32Array) -> Image:
	var a := painted.get_data()
	var out := PackedByteArray(); out.resize(a.size())
	for i in weight.size():
		if weight[i] <= 0.0: continue
		var k := i * 4
		out[k] = a[k]; out[k + 1] = a[k + 1]; out[k + 2] = a[k + 2]
		out[k + 3] = int(round(255.0 * clampf(weight[i], 0.0, 1.0)))
	return Image.create_from_data(FRAME.x, FRAME.y, false, Image.FORMAT_RGBA8, out)

# Gray for the player's colour, as MoonKeeperIngest.ramp makes it, with the
# middle tone taken from `measured` (the fabric alone, not its trim).
func ramp(image: Image, measured: Image) -> Image:
	var median := clampf(MoonKeeperIngest.median_value(measured), 0.05, 0.95)
	var bytes := image.get_data()
	var out := bytes.duplicate()
	for i in FRAME.x * FRAME.y:
		var k := i * 4
		var value := (0.299 * bytes[k] + 0.587 * bytes[k + 1] + 0.114 * bytes[k + 2]) / 255.0
		var mapped := value * 0.5 / median if value <= median else 0.5 + (value - median) * 0.5 / (1.0 - median)
		var gray := int(clampf(mapped, 0.0, 1.0) * 255.0)
		out[k] = gray; out[k + 1] = gray; out[k + 2] = gray
	return Image.create_from_data(FRAME.x, FRAME.y, false, Image.FORMAT_RGBA8, out)

func clothing(id: String, file: String, trim: Callable) -> void:
	var painted := picture(SOURCE + file)
	var template := picture(TEMPLATES + "paint_clothing.png")
	var a := painted.get_data()
	var b := template.get_data()
	var grey := Vector3i(b[0], b[1], b[2])
	var outside := flood(a, grey, 0.06)
	var weight := PackedFloat32Array(); weight.resize(FRAME.x * FRAME.y)
	# Below the chin only: the chin and neck were redrawn a little.
	for i in range(905 * FRAME.x, weight.size()):
		if distance(b, i, grey) <= 4.0 / 255.0:
			weight[i] = 0.0 if outside[i] else smoothstep(0.02, 0.08, distance(a, i, grey))
		else:
			var k := i * 4
			var d := maxi(absi(a[k] - b[k]), maxi(absi(a[k + 1] - b[k + 1]), absi(a[k + 2] - b[k + 2]))) / 255.0
			weight[i] = smoothstep(0.10, 0.20, d)
	# Where the fabric's colour comes close to the skin it covers (the pink
	# shirt's collar), what is kept is speckled: a closing joins the speckles,
	# and gaps the fabric then surrounds are fabric.
	weight = holes(closed(islands(weight, 400), 4), 3000)
	# Trim: what keeps its own colour, without stray specks, a pixel wider so
	# that its edge lies over fabric rather than beside it.
	var picked := PackedFloat32Array(); picked.resize(weight.size())
	for i in weight.size():
		if weight[i] > 0.0:
			var c := hsv(a, i)
			if trim.call(c.x, c.y, c.z): picked[i] = 1.0
	picked = grown(islands(picked, 40), 1)
	var fabric := PackedFloat32Array(); fabric.resize(weight.size())
	var detail := PackedFloat32Array(); detail.resize(weight.size())
	for i in weight.size():
		detail[i] = weight[i] * picked[i]
		fabric[i] = weight[i] * (1.0 - picked[i])
	# The fabric runs on under the trim, so no gap shows at the trim's edge.
	save(ramp(layer(painted, weight), layer(painted, fabric)), id + "_color.png")
	save(layer(painted, detail), id + "_detail.png")

func ears() -> void:
	var painted := picture(SOURCE + "ears_elf.png")
	var template := picture(TEMPLATES + "paint_ears.png")
	var a := painted.get_data()
	var b := template.get_data()
	var grey := Vector3i(b[0], b[1], b[2])
	var outside := flood(a, grey, 0.06)
	# The head is the template's one large coloured shape; its small marks
	# beside the head (where ears join) are places an ear may cover.
	var colour := PackedFloat32Array(); colour.resize(FRAME.x * FRAME.y)
	for i in colour.size(): colour[i] = 0.0 if gray_at(b, i, 14) else 1.0
	var big := islands(colour, 20000)
	var head := PackedByteArray(); head.resize(colour.size())
	for i in head.size(): head[i] = 1 if big[i] >= 0.5 else 0
	# Only outside the head, at the sides and above the jaw: under the head
	# layer, as the round ears are.
	var weight := PackedFloat32Array(); weight.resize(FRAME.x * FRAME.y)
	for y in range(440, 791):
		for x in FRAME.x:
			if x >= 360 and x <= 664: continue
			var i := y * FRAME.x + x
			if head[i] == 1 or outside[i]: continue
			weight[i] = smoothstep(0.02, 0.08, distance(a, i, grey))
	weight = islands(weight, 300)
	# A fold line near the tip is close to the gray and opens to the outside:
	# a closing (grow, then shrink back) seals such thin cracks, and whatever
	# the ear and the head then enclose is ear.
	weight = enclosed(closed(weight, 3), head)
	save(ramp(layer(painted, weight), layer(painted, weight)), "ears_elf_color.png")

func mouth() -> void:
	var painted := picture(SOURCE + "mouth_fangs.png")
	var template := picture(TEMPLATES + "paint_mouth.png")
	var a := painted.get_data()
	var b := template.get_data()
	var weight := PackedFloat32Array(); weight.resize(FRAME.x * FRAME.y)
	for y in range(680, 841):
		for x in range(380, 651):
			var i := y * FRAME.x + x
			var k := i * 4
			var d := maxi(absi(a[k] - b[k]), maxi(absi(a[k + 1] - b[k + 1]), absi(a[k + 2] - b[k + 2]))) / 255.0
			weight[i] = smoothstep(0.08, 0.18, d)
	weight = islands(weight, 60)
	# Moved so that its centre is where every other mouth's centre is.
	var low := Vector2i(FRAME); var high := Vector2i(-1, -1)
	for i in weight.size():
		if weight[i] < 0.5: continue
		var p := Vector2i(i % FRAME.x, i / FRAME.x)
		low = Vector2i(mini(low.x, p.x), mini(low.y, p.y)); high = Vector2i(maxi(high.x, p.x), maxi(high.y, p.y))
	var shift := Vector2i((MOUTH_CENTRE - Vector2(low + high) / 2.0).round())
	print("mouth moved by %s (it was centred at %s)" % [shift, Vector2(low + high) / 2.0])
	var teeth := PackedFloat32Array(); teeth.resize(weight.size())
	var lips := PackedFloat32Array(); lips.resize(weight.size())
	for i in weight.size():
		if weight[i] <= 0.0: continue
		var c := hsv(a, i)
		if c.y < 0.22 and c.z > 0.72: teeth[i] = weight[i]
		else: lips[i] = weight[i]
	var lip_layer := moved(ramp(layer(painted, lips), layer(painted, lips)), shift)
	save(lip_layer, "mouth_fangs_lip.png")
	save(moved(layer(painted, teeth), shift), "mouth_fangs_detail.png")
	# Every lipstick mask in the set is its mouth's own lip layer.
	save(lip_layer, "mouth_fangs_pigment_coverage.png")

func moved(image: Image, shift: Vector2i) -> Image:
	var out := Image.create_empty(FRAME.x, FRAME.y, false, Image.FORMAT_RGBA8)
	out.blit_rect(image, Rect2i(Vector2i.ZERO, FRAME), shift)
	return out

func backdrop(file: String, name: String) -> void:
	var painted := picture(SOURCE + file)
	painted.convert(Image.FORMAT_RGB8)
	painted.convert(Image.FORMAT_RGBA8)
	painted.save_png(ProjectSettings.globalize_path(OUT + name))
	print("%s: %s" % [name, describe(painted)])
