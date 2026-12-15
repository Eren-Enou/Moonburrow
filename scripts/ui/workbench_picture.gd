class_name MoonWorkbenchPicture
extends Control

# Hex's workbench: the painted bench, the stone on its cloth, whatever has
# been set beside it, and what they are doing together. The pictures come from
# an experiment's `bench` (content/tales.json) and everything is measured in
# the painting's own pixels, so painted art can take the place of the
# temporary art without a word here changing. A phenomenon with paintings
# (`bench.painted`) moves its painted pieces along the paths below; one
# without is drawn with lines, small shapes and one soft glow. Either way
# there is no shader and no second viewport. How the stone was asked changes
# how a phenomenon arrives and moves, never what it is.

const SHAPES := ["lanterns", "sparks", "bloom", "echo", "islands", "meadow"]
# The moment shown when motion is reduced: everything there, nothing moving.
const STILL_MOMENT := 7.0
const WAYS := {
	"whisper": {"reach": 0.78, "pace": 0.5, "count": 0.65, "light": 0.8},
	"hum": {"reach": 0.95, "pace": 0.8, "count": 0.85, "light": 0.95},
	"call": {"reach": 1.12, "pace": 1.2, "count": 1.3, "light": 1.1},
}

class Layer extends Control:
	var painter: Callable
	var host: Control
	func _init(of: Control, paint: Callable) -> void:
		host = of
		painter = paint
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	func _draw() -> void:
		draw_set_transform_matrix(host.fit())
		painter.call(self)
		draw_set_transform_matrix(Transform2D.IDENTITY)

static var soft: GradientTexture2D

var experiment: Dictionary
var bench: Dictionary
var beside: Array = ["", ""]
var shape := ""
var manner := ""
var still := false
# Whether empty places are shown, for somebody choosing what goes there.
var placing := false
var fixed_height := 0.0
var clock := 0.0
var begun := 0.0
var art := {}
# The painted pieces of the phenomenon on the bench now, and nothing else:
# let go of when another takes its place.
var pieces := {}
var behind: Layer
var things: Layer
var front: Layer

func _init(of: Dictionary, held: bool = false, height: float = 0.0) -> void:
	experiment = of
	bench = of.bench
	still = held
	fixed_height = height
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	# Painted files come with smaller copies of themselves, for small phones
	# and the notebook.
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if height > 0.0: custom_minimum_size = Vector2(height * bench.canvas[0] / bench.canvas[1], height)
	for path in [bench.art, bench.stone]: art[path] = MoonUI.texture(path)
	behind = Layer.new(self, paint_behind)
	things = Layer.new(self, paint_things)
	front = Layer.new(self, paint_front)
	for layer in [behind, things, front]: add_child(layer)

func _notification(what: int) -> void:
	if what != NOTIFICATION_RESIZED: return
	# As tall as its width asks for, so there is never an empty edge.
	if fixed_height <= 0.0: custom_minimum_size.y = roundf(size.x * bench.canvas[1] / bench.canvas[0])
	redraw()

func _process(delta: float) -> void:
	if still or not is_visible_in_tree(): return
	clock += delta
	behind.queue_redraw()
	front.queue_redraw()

func redraw() -> void:
	for layer in [behind, things, front]: if layer != null: layer.queue_redraw()
	queue_redraw()

func fit() -> Transform2D:
	var whole := Vector2(bench.canvas[0], bench.canvas[1])
	var k := minf(size.x / whole.x, size.y / whole.y)
	return Transform2D(0.0, Vector2(k, k), 0.0, (size - whole * k) * 0.5)

func since() -> float:
	return STILL_MOMENT if still else clock - begun

# What stands on the bench now, and nothing happening.
func set_out(specimens: Array) -> void:
	beside = specimens.duplicate()
	for id in beside:
		if id == "": continue
		var path := str(MoonExperiments.specimen(experiment, id).art)
		if not art.has(path): art[path] = MoonUI.texture(path)
	quiet()

func quiet() -> void:
	shape = ""
	manner = ""
	redraw()

# What the two of them do, asked like this, from its beginning.
func answer(method_id: String) -> void:
	shape = str(MoonExperiments.together(experiment, beside).get("shape", ""))
	manner = str(MoonExperiments.method(experiment, method_id).get("manner", ""))
	begun = clock
	pieces = painted_pieces(shape)
	for layer in [behind, front]: layer.modulate.a = 1.0
	redraw()

func show_discovery(discovery: Dictionary) -> void:
	set_out(discovery.beside)
	answer(str(discovery.method))

# The phenomenon goes as it came, and the stone is only a stone again.
func fade_away(wait: float = 2.0, over: float = 4.0) -> void:
	if still:
		quiet()
		return
	var leaving := create_tween().set_parallel(true)
	for layer in [behind, front]: leaving.tween_property(layer, "modulate:a", 0.0, over).set_delay(wait).set_trans(Tween.TRANS_SINE)
	leaving.chain().tween_callback(func() -> void:
		quiet()
		for layer in [behind, front]: layer.modulate.a = 1.0)

# --- Places ------------------------------------------------------------------

static func point(pair: Array) -> Vector2:
	return Vector2(pair[0], pair[1])

func stone_at() -> Vector2:
	return point(bench.stone_at)

# A place given for the first bench (1280 by 1024), on this one.
func on_bench(x: float, y: float) -> Vector2:
	return Vector2(x * bench.canvas[0] / 1280.0, y * bench.canvas[1] / 1024.0)

# Where a specimen's own light leaves it: its painted mouth, if it has one.
func spout(specimen_id: String, otherwise: Vector2) -> Vector2:
	var local: Variant = bench.get("mouths", {}).get(specimen_id)
	if local == null: return where(specimen_id) + otherwise
	return where(specimen_id) - point(bench.specimen_size) * 0.5 + point(local)

# The paintings for a phenomenon, loaded now (not kept for the whole game):
# {"at": [three], "reflection", "drop"}. Empty if it has none, or one is
# missing, and then it is drawn instead.
func painted_pieces(of_shape: String) -> Dictionary:
	var paths: Variant = bench.get("painted", {}).get(of_shape)
	if not paths is Array or paths.size() != 3 or not paths.all(func(path: Variant) -> bool: return ResourceLoader.exists(str(path))): return {}
	var result := {"at": paths.map(func(path: Variant) -> Texture2D: return load(str(path)) as Texture2D)}
	for extra in [["echo", "echo_reflection", "reflection"], ["islands", "island_drop", "drop"]]:
		var path := str(bench.painted.get(extra[1], ""))
		if of_shape == extra[0] and ResourceLoader.exists(path): result[extra[2]] = load(path) as Texture2D
	return result

# One painted piece: its `anchor` (in its own pixels) at `at`, scaled and
# turned about that point.
func sprite(c: Layer, texture: Texture2D, at: Vector2, anchor: Vector2, scale: float, alpha: float, turn: float = 0.0) -> void:
	if texture == null or alpha <= 0.003 or scale <= 0.001: return
	c.draw_set_transform_matrix(fit() * Transform2D(turn, Vector2(scale, scale), 0.0, at))
	c.draw_texture(texture, -anchor, Color(1, 1, 1, minf(alpha, 1.0)))
	c.draw_set_transform_matrix(fit())

# Where the piece of a growing thing meets the ground, and the middle of a
# floating one, in the 320 by 384 frames the paintings share.
const GROUND := Vector2(160, 372)
const MIDDLE := Vector2(160, 192)

# Where this specimen stands, on whichever side it was put.
func where(specimen_id: String) -> Vector2:
	return point(bench.places[maxi(beside.find(specimen_id), 0)])

func _draw() -> void:
	draw_set_transform_matrix(fit())
	draw_texture_rect(art[bench.art], Rect2(Vector2.ZERO, point(bench.canvas)), false)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func paint_things(c: Layer) -> void:
	for at in 2:
		var place := point(bench.places[at])
		if beside[at] == "":
			if placing:
				var foot := place + Vector2(0, bench.specimen_size[1] * 0.4)
				for dash in 14:
					var from := TAU * dash / 14.0
					var ring := PackedVector2Array()
					for step in 5: ring.append(foot + Vector2(cos(from + step * 0.06), sin(from + step * 0.06) * 0.26) * 118.0)
					c.draw_polyline(ring, Color(Color("d6ba85"), 0.55), 4.0, true)
			continue
		var big := point(bench.specimen_size)
		c.draw_texture_rect(art[str(MoonExperiments.specimen(experiment, beside[at]).art)], Rect2(place - big * 0.5, big), false)
	var whole := point(bench.stone_size)
	c.draw_texture_rect(art[bench.stone], Rect2(stone_at() - whole * 0.5, whole), false)

# --- How it was asked ----------------------------------------------------------

func way() -> Dictionary:
	return WAYS.get(manner, WAYS.hum)

# How much of it is there yet. A whisper takes its time; a call arrives all
# at once, a little too much of it, and settles.
func arrived(s: float, delay: float = 0.0) -> float:
	s = maxf(s - delay, 0.0)
	match manner:
		"whisper": return 1.0 - exp(-s * 0.6)
		"call": return (1.0 - exp(-s * 5.0)) * (1.0 + 0.4 * exp(-s * 1.3))
	return 1.0 - exp(-s * 1.4)

# Between 0 and 1, in time with the humming; otherwise steadily 1.
func beat(s: float) -> float:
	return 0.5 + 0.5 * sin(s * 2.4) if manner == "hum" else 1.0

func sway(s: float) -> float:
	return sin(s * 1.2) if manner == "hum" else 0.0

# Time as the phenomenon feels it: even, or leaning into every beat.
func moving(s: float) -> float:
	return s * way().pace + (0.3 * sin(s * 2.4) if manner == "hum" else 0.0)

static func eased(value: float) -> float:
	value = clampf(value, 0.0, 1.0)
	return value * value * (3.0 - 2.0 * value)

func paint_behind(c: Layer) -> void:
	var s := since()
	# The light each specimen gives of itself.
	var breath := 0.5 + 0.5 * sin(clock * 1.7)
	for id in beside:
		match str(id):
			"flame": glow(c, where(id) + Vector2(0, -20), 210 + 12 * sin(clock * 7.0) * sin(clock * 3.1), Color("f0a24c", 0.30))
			"moonwater": glow(c, where(id) + Vector2(0, 40), 170, Color("8fc6e8", 0.16 + 0.05 * breath))
			"crystal": glow(c, where(id), 170, Color("c9a2ee", 0.15 + 0.05 * breath))
	if shape == "": return
	var tint: Color = {"lanterns": Color("f2cf8a"), "sparks": Color("d8c2ff"), "bloom": Color("f3a95c"), "echo": Color("b9d6ff"), "islands": Color("b7dcc0"), "meadow": Color("e3d0ff")}[shape]
	var here := {"lanterns": on_bench(640, 420), "echo": stone_at() + Vector2(0, -60), "islands": on_bench(640, 380)}.get(shape, Vector2.ZERO) as Vector2
	if here == Vector2.ZERO: here = where({"sparks": "flame", "bloom": "moss", "meadow": "moss"}[shape]) + Vector2(0, -80)
	glow(c, here, 430 * way().reach, Color(tint, 0.16 * way().light * minf(arrived(s), 1.0) * (0.65 + 0.35 * beat(s))))
	# Moon's Echo also lies on the table, faintly, under everything on it.
	if shape == "echo" and pieces.has("reflection"):
		sprite(c, pieces.reflection, stone_at() + Vector2(0, 30), Vector2(512, 192), 0.95 * way().reach, 0.24 * minf(arrived(s), 1.0))

func paint_front(c: Layer) -> void:
	if shape == "": return
	var s := since()
	asked(c, s)
	var chance := RandomNumberGenerator.new()
	chance.seed = 11
	if not pieces.is_empty():
		match shape:
			"lanterns": painted_lanterns(c, s, chance)
			"sparks": painted_sparks(c, s, chance)
			"bloom": painted_bloom(c, s, chance)
			"echo": painted_echo(c, s)
			"islands": painted_islands(c, s, chance)
			"meadow": painted_meadow(c, s, chance)
		return
	match shape:
		"lanterns": lanterns(c, s, chance)
		"sparks": sparks(c, s, chance)
		"bloom": bloom(c, s, chance)
		"echo": echo(c, s)
		"islands": islands(c, s, chance)
		"meadow": meadow(c, s, chance)

# The stone's own answer. Whispered to, its vein brightens; hummed to, it
# gives rings in time; called to, it throws up a little flourish.
func asked(c: Layer, s: float) -> void:
	var heart := stone_at() + Vector2(0, -20)
	match manner:
		"whisper": glow(c, heart, 120, Color("eaf0ff", 0.34 * (0.7 + 0.3 * sin(s * 1.1))))
		"hum":
			for ring in 2:
				var life := fposmod(s * 2.4 / TAU + ring * 0.5, 1.0)
				oval(c, heart, (110 + life * 150) * Vector2(1.0, 0.42), Color("e9ddff", 0.42 * sin(life * PI)), 4.0)
		"call":
			glow(c, heart, 170, Color("fff0cf", 0.5 * exp(-s * 1.2)))
			if s < 1.7 and not still:
				var out := 1.0 - exp(-s * 2.6)
				for mote in 14:
					var along := Vector2.from_angle(-PI * (0.04 + 0.92 * mote / 13.0))
					star(c, heart + along * out * (250 + 70 * (mote % 3)), 15 * (1.0 - s / 1.7), Color("ffe9b8", 1.0 - s / 1.7), s + mote)

# Drops of moonwater climb out of the vial, each with a small gold light.
func lanterns(c: Layer, s: float, chance: RandomNumberGenerator) -> void:
	var mouth := spout("moonwater", Vector2(0, -90))
	var t := moving(s)
	for index in int(17 * way().count):
		var across: float = chance.randf_range(-430, 430)
		var climb: float = chance.randf_range(250, 420)
		# One of them always floats higher than the others.
		if index == 0:
			across = -70.0
			climb = 500.0
		# One after another, and then for as long as anybody watches.
		var age := t * (1.3 if manner == "whisper" else 1.0) - index * 0.42
		if age <= 0.0: continue
		var life := fposmod(age * 0.14, 1.0)
		var x := lerpf(mouth.x, clampf(bench.canvas[0] * 0.5 + across * way().reach, 90, bench.canvas[0] - 90), eased(life * 1.5)) + 26 * sway(s + index) * life
		var at := Vector2(x, maxf(mouth.y - climb * way().reach * life, 70))
		var seen: float = minf(sin(minf(life, 0.999) * PI) * 2.6, 1.0)
		var lit: float = seen * way().light * (0.7 + 0.3 * beat(s + index))
		var big := 15.0 + 5.0 * (index % 3) + (5.0 if index == 0 else 0.0)
		glow(c, at, big * 3.6, Color("f8c66a", 0.46 * lit))
		drop(c, at, big, Color("a8d4f0", 0.62 * seen))
		c.draw_circle(at + Vector2(0, big * 0.2), big * 0.36, Color("fff0bd", minf(lit, 1.0)))

# Crystalline stars leave the stone and drift about the flame. Where two of
# them meet, they ring.
func sparks(c: Layer, s: float, chance: RandomNumberGenerator) -> void:
	var fire := where("flame") + Vector2(0, -70)
	var t := moving(s)
	var places: Array = []
	for index in int(9 * way().count):
		var wide: float = chance.randf_range(125, 250) * way().reach
		var turn: float = chance.randf() * TAU + t * (0.55 + 0.05 * index) * (1 if index % 3 != 0 else -1)
		var out := eased((s * way().pace * (3.0 if manner == "call" else 1.0) - index * 0.32) / 1.7)
		if out <= 0.0: continue
		var home := fire + Vector2(cos(turn) * minf(wide, 225), sin(turn) * wide * 0.72)
		var at := (stone_at() + Vector2(0, -50)).lerp(home, out) + Vector2(0, -120 * sin(out * PI))
		places.append(at)
		var big := 17.0 + 5.0 * (index % 3) + 4.0 * beat(s)
		glow(c, at, big * 2.4, Color("cdb4ff", 0.34 * way().light))
		star(c, at, big, Color("efe4ff"), turn * 0.6, 6)
		star(c, at, big * 0.55, Color("ffdf9e") if index % 2 == 0 else Color("c3a3f2"), -turn * 0.6, 6)
	for first in places.size():
		for second in range(first + 1, places.size()):
			var apart: float = places[first].distance_to(places[second])
			if apart < 62.0: c.draw_arc((places[first] + places[second]) * 0.5, 30 + (62.0 - apart), 0, TAU, 30, Color("fff4d6", 0.75 * (1.0 - apart / 62.0)), 3.0, true)

# Amber flowers open on the moss one after another, like candles being lit.
func bloom(c: Layer, s: float, chance: RandomNumberGenerator) -> void:
	var bed := where("moss")
	var spots := [Vector2(6, -66), Vector2(-62, -34), Vector2(66, -38), Vector2(-24, -6), Vector2(34, 0), Vector2(-98, 8), Vector2(100, 4), Vector2(-58, 36), Vector2(62, 38), Vector2(4, 44), Vector2(-120, 42), Vector2(122, 40)]
	for index in mini(int(9 * way().count), spots.size()):
		var tall: float = chance.randf_range(44, 92) * way().reach
		var open := eased((s * way().pace * (3.2 if manner == "call" else 1.0) - index * 0.30) / 1.6)
		if open <= 0.0: continue
		var foot: Vector2 = bed + spots[index]
		var head := foot + Vector2((spots[index].x * 0.22 + 14 * sway(s + index * 0.4)) * open, -tall * open)
		var flicker := 0.82 + 0.18 * sin(clock * (5.0 + index % 3) + index * 2.0)
		c.draw_line(foot, head, Color("6f8f4d"), 5.0, true)
		glow(c, head, 78 * open, Color("f5a04a", 0.5 * way().light * flicker * (0.6 + 0.4 * beat(s))))
		var petals := 6
		for ring in 2:
			for petal in petals:
				var angle := TAU * (petal + ring * 0.5) / petals - PI * 0.5
				leaf(c, head, head + Vector2.from_angle(angle) * (34.0 - ring * 12.0) * open * (1.0 + 0.06 * beat(s)), 9.0 - ring * 2.0, Color("f1a247") if ring == 0 else Color("ffcf7d"))
		c.draw_circle(head, 6.5 * open, Color("fff3cc"))
	# Called to, a few petals are let go.
	if manner == "call":
		for petal in 7:
			var life := fposmod(s * 0.16 + petal * 0.143, 1.0)
			var at := bed + Vector2(sin(petal * 2.3 + s * 0.7) * 130, -120 - life * 330)
			leaf(c, at, at + Vector2.from_angle(s + petal) * 22, 6, Color("ffc56f", sin(life * PI) * 0.9))

# Ribbons of moonlight about the stone. A bright line goes first, and the
# light it is a reflection of comes after.
func echo(c: Layer, s: float) -> void:
	var middle := stone_at() + Vector2(0, -70)
	var t := moving(s)
	var ribbons := 4 if manner == "call" else 3
	var there := minf(arrived(s), 1.0)
	for index in ribbons:
		var wide: float = (200.0 + 44.0 * index) * way().reach * (0.75 + 0.25 * arrived(s)) + 12.0 * beat(s)
		var tilt := -0.44 + (0.5 if ribbons == 3 else 0.3) * index + 0.14 * sin(t * 0.5 + index) + 0.12 * sway(s)
		var flat := 0.34 + 0.07 * sin(t * 0.6 + index * 1.9)
		for pass_at in 2:
			# The wide light trails the line by a little less each ribbon.
			var lag := 0.55 if pass_at == 0 else 0.0
			var line := PackedVector2Array()
			var tints := PackedColorArray()
			var steps := 60
			for step in steps + 1:
				var along := float(step) / steps
				var turn := TAU * along * there + t * 0.7 - lag + index * 2.1
				var ripple := 1.0 + 0.07 * sin(turn * 3.0 + t * 1.4)
				line.append(middle + (Vector2(cos(turn) * wide, sin(turn) * wide * flat) * ripple).rotated(tilt))
				var fade := sin(PI * along) if pass_at == 1 else 0.25 + 0.75 * sin(PI * along)
				tints.append(Color(Color("bcdcff").lerp(Color("dcc4ff"), index / 3.0), (0.26 if pass_at == 0 else 0.95) * fade * way().light))
			c.draw_polyline_colors(line, tints, 30.0 if pass_at == 0 else 4.5, true)
			if pass_at == 1:
				var lead := line[int(steps * 0.5)]
				glow(c, lead, 34, Color("f2f8ff", 0.7 * there))
				star(c, lead, 11, Color("ffffff", there), t, 4)

# Little islands come away from the moss and hang in the air, with their
# roots still holding a few drops of water.
func islands(c: Layer, s: float, chance: RandomNumberGenerator) -> void:
	var bed := where("moss") + Vector2(0, -20)
	var t := moving(s)
	var homes := [on_bench(430, 330), on_bench(760, 250), on_bench(950, 400), on_bench(250, 440), on_bench(620, 470), on_bench(1110, 270), on_bench(150, 250)]
	var count := clampi(roundi(5 * way().count), 3, homes.size())
	for index in count:
		var big: float = chance.randf_range(52, 78)
		var up := eased((s * way().pace * (2.6 if manner == "call" else 1.0) - index * 0.45) / 2.6)
		if up <= 0.01: continue
		var home: Vector2 = homes[index]
		home.y = lerpf(on_bench(0, 620).y, home.y, way().reach * 0.95)
		var at := bed.lerp(home, up) + Vector2(16 * sway(s + index * 0.5), 13 * sin(t * 1.2 + index * 1.8) * up)
		big *= 0.5 + 0.5 * up
		# Roots, and what they carry.
		for root in 4:
			var from := at + Vector2((root - 1.5) * big * 0.42, big * 0.28)
			var length := big * (0.85 + 0.3 * ((root + index) % 3)) * up
			var line := PackedVector2Array()
			for step in 7: line.append(from + Vector2(5.0 * sin(step * 1.1 + t * 1.6 + root), length * step / 6.0))
			c.draw_polyline(line, Color("8d7a63"), 3.5, true)
			if (root + index) % 2 == 0 or manner == "call":
				var tip := line[6] + Vector2(0, 11 * up)
				glow(c, tip, 30 * up, Color("a9dcf5", 0.42 * way().light))
				drop(c, tip, (10.0 + 2.0 * beat(s + root)) * up, Color("b9e2f7", 0.92))
				c.draw_circle(tip + Vector2(-2.5, 2) * up, 2.6 * up, Color.WHITE)
		c.draw_colored_polygon(PackedVector2Array([at + Vector2(-big, 0), at + Vector2(big, 0), at + Vector2(big * 0.5, big * 0.42), at + Vector2(-big * 0.1, big * 0.56), at + Vector2(-big * 0.6, big * 0.36)]), Color("5b463f"))
		for puff in [Vector2(-0.62, -0.04), Vector2(0.62, -0.05), Vector2(-0.22, -0.24), Vector2(0.28, -0.22)]: c.draw_circle(at + puff * big, big * 0.42, Color("6f9357"))
		for puff in [Vector2(-0.3, -0.34), Vector2(0.2, -0.36), Vector2(0.55, -0.18)]: c.draw_circle(at + puff * big, big * 0.24, Color("93b873"))

# Crystal flowers grow out of the moss, and now one rings, now another.
func meadow(c: Layer, s: float, chance: RandomNumberGenerator) -> void:
	var bed := where("moss")
	var t := moving(s)
	var stems := clampi(roundi(7 * way().count), 5, 8)
	# Neither even nor in order: the melody is a little irregular.
	var turns := [0.0, 0.37, 0.11, 0.62, 0.48, 0.85, 0.23, 0.71, 0.95]
	for index in stems:
		var side := (index - (stems - 1) * 0.5) / ((stems - 1) * 0.5)
		var tall: float = (360 - absf(side) * 130 + chance.randf_range(-95, 45)) * way().reach
		var grown := eased((s * way().pace * (3.0 if manner == "call" else 1.0) - absf(side) * 1.1) / 1.9)
		if grown <= 0.0: continue
		var foot := bed + Vector2(side * 92, -26 + absf(side) * 34)
		var head := foot + Vector2((side * 112 + 24 * sway(s + index * 0.35) + 7 * sin(t + index)) * grown, -tall * grown)
		var stem := PackedVector2Array()
		for step in 9:
			var along := step / 8.0
			stem.append(foot.lerp(head, along) + Vector2(side * 26 * sin(along * PI) * grown, 0))
		c.draw_polyline(stem, Color("7fa58a"), 5.0, true)
		var ring := fposmod(t * 0.42 + turns[index], 1.0)
		var rung := (1.0 - ring) * grown
		glow(c, head, 64, Color("d9c2ff", (0.22 + 0.34 * rung) * way().light))
		var lean := (head - stem[7]).angle() + PI * 0.5
		for shard in [[-0.62, 46.0, Color("b99be8", 0.72)], [0.62, 46.0, Color("cdb5f5", 0.72)], [0.0, 60.0, Color("efe5ff", 0.82)]]:
			var tip: Vector2 = head + Vector2.from_angle(lean + shard[0] - PI * 0.5) * shard[1] * grown
			facet(c, head + Vector2(0, 6), tip, 15.0 * grown, shard[2])
		c.draw_arc(head + Vector2(0, -20), 34 + ring * 64, 0, TAU, 34, Color("f3eaff", rung * 0.75 * way().light), 3.5, true)

# --- Painted ---------------------------------------------------------------------
# The same journeys as the drawn phenomena, carrying the paintings: fewer of
# them, as each is a whole small picture.

# Moonwater lanterns rise from the vial's mouth, glowing as they go.
func painted_lanterns(c: Layer, s: float, chance: RandomNumberGenerator) -> void:
	var from := spout("moonwater", Vector2(0, -90))
	var t := moving(s)
	for index in int(7 * way().count):
		var aside: float = chance.randf_range(-430, 430)
		var climb: float = chance.randf_range(260, 430)
		if index == 0:
			aside = -70.0
			climb = 500.0
		var age := t * (1.3 if manner == "whisper" else 1.0) - index * 0.7
		if age <= 0.0: continue
		var life := fposmod(age * 0.12, 1.0)
		var x := lerpf(from.x, clampf(bench.canvas[0] * 0.5 + aside * way().reach, 110, bench.canvas[0] - 110), eased(life * 1.5)) + 26 * sway(s + index) * life
		var at := Vector2(x, maxf(from.y - climb * way().reach * life, 110))
		var seen: float = minf(sin(minf(life, 0.999) * PI) * 2.6, 1.0)
		var lit: float = seen * way().light * (0.7 + 0.3 * beat(s + index))
		var big := (0.26 + 0.05 * (index % 3)) * (1.0 + 0.04 * beat(s + index))
		glow(c, at, 150 * big * 3.0, Color("f8c66a", 0.36 * lit))
		sprite(c, pieces.at[index % 3], at, MIDDLE, big * minf(life * 6.0, 1.0), seen, 0.08 * sin(t + index))

# Crystal sparks leave the stone and circle the flame; where two meet, they ring.
func painted_sparks(c: Layer, s: float, chance: RandomNumberGenerator) -> void:
	var fire := where("flame") + Vector2(0, -70)
	var t := moving(s)
	var places: Array = []
	for index in int(7 * way().count):
		var wide: float = chance.randf_range(125, 250) * way().reach
		var turn: float = chance.randf() * TAU + t * (0.55 + 0.05 * index) * (1 if index % 3 != 0 else -1)
		var out := eased((s * way().pace * (3.0 if manner == "call" else 1.0) - index * 0.32) / 1.7)
		if out <= 0.0: continue
		var home := fire + Vector2(cos(turn) * minf(wide, 225), sin(turn) * wide * 0.72)
		var at := (stone_at() + Vector2(0, -50)).lerp(home, out) + Vector2(0, -120 * sin(out * PI))
		places.append(at)
		glow(c, at, 60 + 10 * beat(s), Color("cdb4ff", 0.30 * way().light))
		sprite(c, pieces.at[index % 3], at, MIDDLE, (0.2 + 0.04 * (index % 3)) * (0.6 + 0.4 * out) * (1.0 + 0.08 * beat(s)), minf(out * 2.0, 1.0), turn * 0.3)
	for first in places.size():
		for second in range(first + 1, places.size()):
			var apart: float = places[first].distance_to(places[second])
			if apart < 70.0: c.draw_arc((places[first] + places[second]) * 0.5, 34 + (70.0 - apart), 0, TAU, 30, Color("fff4d6", 0.75 * (1.0 - apart / 70.0)), 3.0, true)

# Hearthblooms open on the moss one after another, bud to flower.
func painted_bloom(c: Layer, s: float, chance: RandomNumberGenerator) -> void:
	# The top of the painted mound, which sits low in its frame.
	var bed := where("moss") + Vector2(0, 40)
	var spots := [Vector2(-8, -14), Vector2(-86, 0), Vector2(82, -4), Vector2(-40, 18), Vector2(44, 20), Vector2(-110, 24)]
	for index in mini(int(4 * way().count) + 1, spots.size()):
		var open := eased((s * way().pace * (3.2 if manner == "call" else 1.0) - index * 0.30) / 1.6)
		if open <= 0.0: continue
		var foot: Vector2 = bed + spots[index]
		var big: float = chance.randf_range(0.55, 0.7) * way().reach
		var lean: float = 0.14 * spots[index].x / 110.0 + 0.05 * sway(s + index * 0.4)
		var flicker := 0.82 + 0.18 * sin(clock * (5.0 + index % 3) + index * 2.0)
		glow(c, foot + Vector2(0, -190 * big), 110 * open, Color("f5a04a", 0.42 * way().light * flicker * (0.6 + 0.4 * beat(s))))
		# Bud, opening, open: each fades into the next.
		var stage := minf(open * 2.0, 2.0)
		var low := mini(int(stage), 1)
		var over := clampf(stage - low, 0.0, 1.0)
		sprite(c, pieces.at[low], foot, GROUND, big * (0.6 + 0.4 * open), (1.0 - over) * minf(open * 3.0, 1.0), lean)
		sprite(c, pieces.at[low + 1], foot, GROUND, big * (0.6 + 0.4 * open), over, lean)
	if manner == "call":
		for petal in 7:
			var life := fposmod(s * 0.16 + petal * 0.143, 1.0)
			var at := bed + Vector2(sin(petal * 2.3 + s * 0.7) * 130, -140 - life * 330)
			leaf(c, at, at + Vector2.from_angle(s + petal) * 22, 6, Color("ffc56f", sin(life * PI) * 0.9))

# Ribbons of moonlight turn slowly about the stone; a bright point leads.
func painted_echo(c: Layer, s: float) -> void:
	var middle := stone_at() + Vector2(0, -90)
	var t := moving(s)
	var there := minf(arrived(s), 1.0)
	for index in (4 if manner == "call" else 3):
		var tilt := -0.3 + 0.3 * index + 0.12 * sin(t * 0.5 + index) + 0.1 * sway(s)
		var big: float = (0.62 + 0.07 * index) * way().reach * (0.75 + 0.25 * arrived(s)) * (1.0 + 0.03 * beat(s))
		var drift := Vector2(30 * sin(t * 0.45 + index * 2.1), 14 * sin(t * 0.6 + index))
		sprite(c, pieces.at[index % 3], middle + drift, Vector2(512, 192), big, there * way().light * (0.75 + 0.25 * sin(t * 0.8 + index * 1.7)), tilt)
	var lead: Vector2 = middle + Vector2(cos(t * 0.7) * 260, sin(t * 0.7) * 80) * way().reach
	glow(c, lead, 34, Color("f2f8ff", 0.7 * there))
	star(c, lead, 11, Color("ffffff", there), t, 4)

# Little islands come away from the moss and float, holding their water.
func painted_islands(c: Layer, s: float, chance: RandomNumberGenerator) -> void:
	var bed := where("moss") + Vector2(0, -20)
	var t := moving(s)
	var homes := [on_bench(470, 400), on_bench(780, 330), on_bench(1000, 440), on_bench(300, 470), on_bench(640, 300), on_bench(1100, 330)]
	for index in clampi(roundi(4 * way().count), 3, homes.size()):
		var up := eased((s * way().pace * (2.6 if manner == "call" else 1.0) - index * 0.45) / 2.6)
		if up <= 0.01: continue
		var home: Vector2 = homes[index]
		home.y = lerpf(on_bench(0, 620).y, home.y, way().reach * 0.95)
		var at := bed.lerp(home, up) + Vector2(16 * sway(s + index * 0.5), 13 * sin(t * 1.2 + index * 1.8) * up)
		var big: float = chance.randf_range(0.5, 0.62) * (0.5 + 0.5 * up)
		glow(c, at + Vector2(0, 40), 90 * up, Color("a9dcf5", 0.24 * way().light))
		sprite(c, pieces.at[index % 3], at, MIDDLE, big, minf(up * 3.0, 1.0), 0.05 * sin(t + index))
		# Called to, a drop lets go of the largest and falls back to the moss.
		if index == 0 and manner == "call" and pieces.has("drop"):
			var fall := fposmod(s * 0.35, 1.0)
			sprite(c, pieces.drop, at.lerp(bed, fall) + Vector2(0, 50), MIDDLE, 0.16, sin(fall * PI) * up)

# Crystal flowers grow out of the moss, and now one rings, now another.
func painted_meadow(c: Layer, s: float, chance: RandomNumberGenerator) -> void:
	var bed := where("moss") + Vector2(0, 46)
	var t := moving(s)
	var stems := clampi(roundi(4 * way().count), 3, 6)
	var turns := [0.0, 0.37, 0.11, 0.62, 0.48, 0.85, 0.23]
	for index in stems:
		var side := (index - (stems - 1) * 0.5) / ((stems - 1) * 0.5)
		var grown := eased((s * way().pace * (3.0 if manner == "call" else 1.0) - absf(side) * 1.1) / 1.9)
		if grown <= 0.0: continue
		var foot := bed + Vector2(side * 100, -10 + absf(side) * 20)
		var big: float = (0.78 - absf(side) * 0.2 + chance.randf_range(-0.06, 0.03)) * way().reach
		var lean := side * 0.28 + 0.05 * sway(s + index * 0.35)
		var head := foot + Vector2(0, -280 * big * grown).rotated(lean)
		var ring := fposmod(t * 0.42 + turns[index], 1.0)
		var rung := (1.0 - ring) * grown
		glow(c, head, 64, Color("d9c2ff", (0.2 + 0.3 * rung) * way().light))
		sprite(c, pieces.at[index % 3], foot, GROUND, big * grown, minf(grown * 3.0, 1.0), lean)
		c.draw_arc(head, 22 + ring * 46, 0, TAU, 34, Color("f3eaff", rung * 0.45 * way().light), 2.5, true)

# --- Small shapes ---------------------------------------------------------------

static func glow(c: Control, at: Vector2, radius: float, colour: Color) -> void:
	if soft == null:
		var fade := Gradient.new()
		fade.set_color(0, Color.WHITE)
		fade.set_color(1, Color(1, 1, 1, 0))
		soft = GradientTexture2D.new()
		soft.gradient = fade
		soft.fill = GradientTexture2D.FILL_RADIAL
		soft.fill_from = Vector2(0.5, 0.5)
		soft.fill_to = Vector2(1.0, 0.5)
		soft.width = 128
		soft.height = 128
	c.draw_texture_rect(soft, Rect2(at - Vector2(radius, radius), Vector2(radius, radius) * 2.0), false, colour)

static func star(c: Control, at: Vector2, radius: float, colour: Color, turn: float = 0.0, points: int = 4) -> void:
	if radius < 0.5: return
	var line := PackedVector2Array()
	for index in points * 2: line.append(at + Vector2.from_angle(turn + PI * index / points) * (radius if index % 2 == 0 else radius * 0.4))
	c.draw_colored_polygon(line, colour)

static func drop(c: Control, at: Vector2, radius: float, colour: Color) -> void:
	if radius < 1.0: return
	var line := PackedVector2Array([at + Vector2(0, -radius * 1.75)])
	for index in 13: line.append(at + Vector2.from_angle(-0.45 + (PI + 0.9) * index / 12.0) * radius)
	c.draw_colored_polygon(line, colour)
	line.append(line[0])
	c.draw_polyline(line, Color("eef8ff", colour.a * 0.8), 2.0, true)

static func leaf(c: Control, from: Vector2, to: Vector2, wide: float, colour: Color) -> void:
	if from.distance_squared_to(to) < 1.0: return
	var across := (to - from).orthogonal().normalized() * wide
	var middle := from.lerp(to, 0.55)
	c.draw_colored_polygon(PackedVector2Array([from, middle + across, to, middle - across]), colour)

static func facet(c: Control, from: Vector2, to: Vector2, wide: float, colour: Color) -> void:
	if from.distance_squared_to(to) < 1.0 or wide < 0.5: return
	var across := (to - from).orthogonal().normalized() * wide
	var shoulder := from.lerp(to, 0.6)
	c.draw_colored_polygon(PackedVector2Array([from, shoulder + across, to, shoulder - across]), colour)
	c.draw_colored_polygon(PackedVector2Array([from, shoulder + across, to]), Color(Color.WHITE, 0.22))
	c.draw_line(from, to, Color(Color.WHITE, 0.6), 2.0, true)

static func oval(c: Control, at: Vector2, reach: Vector2, colour: Color, wide: float) -> void:
	var line := PackedVector2Array()
	for step in 41: line.append(at + Vector2(cos(TAU * step / 40.0) * reach.x, sin(TAU * step / 40.0) * reach.y))
	c.draw_polyline(line, colour, wide, true)
