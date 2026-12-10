extends "res://prototypes/prototype.gd"

# Hex's experiments, a technical demonstration. Any two of four elements do
# something; how it is said changes how it is shown, never whether it works.
# Nothing is spent and no result is better than another. Provisional: not
# part of Hex's story until the developer approves one.

const ELEMENTS := [
	{"id": "flame", "name": "Flame", "colour": "f0a24c"},
	{"id": "moonwater", "name": "Moonwater", "colour": "8fc6e8"},
	{"id": "crystal", "name": "Crystal", "colour": "c9a2ee"},
	{"id": "moss", "name": "Moss", "colour": "94c27c"},
]
const MANNERS := [
	{"id": "whisper", "name": "Whisper"},
	{"id": "hum", "name": "Hum"},
	{"id": "exclaim", "name": "Exclaim"},
]
# The six things that can happen, by their two elements in ELEMENTS' order.
const PHENOMENA := {
	"flame+moonwater": {"name": "Warm rain, going up", "line": "“It's raining from the cup.” Hex holds out a paw. “It's warm. Why is it warm?”"},
	"flame+crystal": {"name": "Firelight in slices", "line": "“There are more colours in it than I put in!” Hex counts them again, to be fair."},
	"flame+moss": {"name": "Slow sparks", "line": "“They aren't burning anything. They're just… looking around.” Hex keeps very still for them."},
	"moonwater+crystal": {"name": "A ripple that stays", "line": "“It's a splash, and it hasn't finished.” Hex walks all the way round it."},
	"moonwater+moss": {"name": "A very small weather", "line": "“We've made a cloud. It's about the size of a hat.” Hex checks the hat."},
	"crystal+moss": {"name": "Flowers that ring", "line": "“I know what rocks do, and I know what plants do. What does this do?”"},
}
const MANNER_LINES := {
	"whisper": "It happens quietly, close to the cauldron.",
	"hum": "It keeps time with you.",
	"exclaim": "It happens all at once, in every direction.",
}

func _init() -> void:
	id = "hex"
	friend = "hex"
	title = "Hex's experiments"
	intro = "Two things go in. Something comes out. Nobody knows what, including Hex."
	keep_text = "Remember this one"

func fresh() -> Dictionary:
	return {"elements": [], "manner": ""}

func pair(value: Dictionary) -> String:
	var order: Array = ELEMENTS.map(func(element: Dictionary) -> String: return str(element.id)).filter(func(element: String) -> bool: return element in value.elements)
	return "+".join(order) if order.size() == 2 else ""

func something() -> bool:
	return not pair(state).is_empty() and not str(state.manner).is_empty()

func plain_name(value: Dictionary) -> String:
	return str(PHENOMENA[pair(value)].name)

func valid(value: Dictionary) -> bool:
	if value.size() != 2 or not value.get("elements") is Array or value.elements.size() != 2 or value.elements[0] == value.elements[1]: return false
	return value.elements.all(func(element: Variant) -> bool: return element is String and not find(ELEMENTS, element).is_empty()) and value.get("manner") is String and not find(MANNERS, value.manner).is_empty()

func build(box: VBoxContainer) -> void:
	choices(box, "Put in any two", ELEMENTS, "Element", func(element: String) -> bool: return element in state.elements, put_in)
	if state.elements.size() == 2:
		choices(box, "Say it how?", MANNERS, "Manner", func(manner: String) -> bool: return manner == state.manner, say_it)
	else:
		box.add_child(MoonUI.label("One more, and then you say it." if state.elements.size() == 1 else "Any two will do. They all do.", 17, Color("bfb0cc")))

# A third element takes the place of the first one put in.
func put_in(element: String) -> void:
	if element in state.elements: state.elements.erase(element)
	else:
		state.elements.append(element)
		if state.elements.size() > 2: state.elements.pop_front()
	state.manner = ""
	changed()

func say_it(manner: String) -> void:
	state.manner = manner
	changed(str(PHENOMENA[pair(state)].line) + " " + str(MANNER_LINES[manner]))

# --- The picture -----------------------------------------------------------

func paint(canvas: Control, t: float) -> void:
	canvas.night(Color("1d1530"), Color("2b1f3d"), 11, 26, t)
	canvas.draw_texture_rect(art("res://assets/tales/placeholder/hex_cauldron/cauldron.svg"), Rect2(-16, 106, 512, 320), false)
	var mouth := Vector2(240, 284)
	for index in state.elements.size():
		var colour := Color(str(find(ELEMENTS, state.elements[index]).colour))
		canvas.glow(mouth + Vector2(-44 + index * 88, 4), 62, Color(colour, 0.34))
		token(canvas, str(state.elements[index]), Vector2(86 + index * 308, 332 + 4.0 * sin(t * 1.3 + index * 2.0)), colour)
	if something(): happen(canvas, canvas.since(), mouth)
	canvas.draw_texture_rect(art("res://assets/tales/placeholder/hex_cauldron/rim.svg"), Rect2(-16, 106, 512, 320), false)

func token(canvas: Control, element: String, at: Vector2, colour: Color) -> void:
	canvas.glow(at, 36, Color(colour, 0.3))
	match element:
		"flame":
			canvas.leaf(at + Vector2(0, 16), at + Vector2(2, -22), 12, colour)
			canvas.leaf(at + Vector2(0, 14), at + Vector2(0, -6), 6, Color("ffe3a8"))
		"moonwater":
			canvas.leaf(at + Vector2(0, -22), at + Vector2(0, 16), 11, colour)
			canvas.crescent(at + Vector2(-1, 4), 6, Color("eef7ff"), 0.3)
		"crystal":
			canvas.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -22), at + Vector2(11, -6), at + Vector2(6, 16), at + Vector2(-6, 16), at + Vector2(-11, -6)]), colour)
			canvas.draw_line(at + Vector2(0, -22), at + Vector2(0, 16), Color("f3e6ff"), 1.5, true)
		"moss":
			for puff in [Vector2(-10, 6), Vector2(8, 7), Vector2(0, -3)]: canvas.draw_circle(at + puff, 10, colour)
			canvas.draw_circle(at + Vector2(-3, -6), 3, Color("d3eabf"))

# How each manner would have it: how far it goes, how quickly, how many of
# it there are and how bright. The phenomenon itself is the same.
const WAYS := {
	"whisper": {"reach": 0.55, "pace": 0.55, "count": 0.6, "light": 0.75, "sway": 0.0},
	"hum": {"reach": 0.85, "pace": 0.8, "count": 0.85, "light": 0.9, "sway": 1.0},
	"exclaim": {"reach": 1.25, "pace": 1.5, "count": 1.4, "light": 1.2, "sway": 0.0},
}

func happen(canvas: Control, since: float, mouth: Vector2) -> void:
	var way: Dictionary = WAYS[state.manner]
	# An exclamation arrives at once and settles; a whisper takes its time.
	var arrive := 1.0 - exp(-since * (4.5 if state.manner == "exclaim" else 1.2))
	var settle: float = 1.0 + (0.5 * exp(-since * 1.6) if state.manner == "exclaim" else 0.0)
	var reach: float = way.reach * arrive * settle
	var beat: float = 0.5 + 0.5 * sin(since * 2.6) if state.manner == "hum" else 1.0
	var lean: float = way.sway * 16.0 * sin(since * 1.3)
	var chance := RandomNumberGenerator.new()
	chance.seed = 7
	canvas.glow(mouth + Vector2(0, -60 * reach), 170 * reach, Color(Color("f4e3ff"), 0.10 * way.light * (0.7 + 0.3 * beat)))
	match pair(state):
		"flame+moonwater":  # warm rain, going up
			for index in int(26 * way.count):
				var x := chance.randf_range(-150, 150) * reach
				var life: float = fposmod(since * 0.35 * way.pace + chance.randf(), 1.0)
				var at := mouth + Vector2(x * (0.35 + life * 0.65) + lean * life, -life * 230 * minf(reach, 1.05))
				var tint := Color("8fc6e8").lerp(Color("f6c27a"), life)
				canvas.draw_line(at, at + Vector2(0, 11), Color(tint, sin(life * PI) * way.light), 2.4, true)
				canvas.draw_circle(at + Vector2(0, 12), 2.6, Color(tint, sin(life * PI) * way.light))
		"flame+crystal":  # firelight in slices
			var slices := 7
			for index in slices:
				var angle := -PI * 0.5 + (index - (slices - 1) * 0.5) * 0.30 * minf(reach + 0.25, 1.35) + lean * 0.004
				var tint := Color.from_hsv(fposmod(0.02 + index * 0.115, 1.0), 0.42, 1.0)
				var far := mouth + Vector2.from_angle(angle) * 215 * reach * (0.9 + 0.1 * sin(since * 2.0 * way.pace + index))
				var width: float = 15.0 * (0.5 + 0.5 * beat)
				var across := (far - mouth).orthogonal().normalized() * width
				canvas.draw_polygon(PackedVector2Array([mouth, far + across, far - across]), PackedColorArray([Color(tint, 0.65 * way.light), Color(tint, 0.0), Color(tint, 0.0)]))
			var gem := mouth + Vector2(0, -34 * arrive)
			canvas.star(gem, 17, Color("fff0d2"), since * 0.6 * way.pace, 4)
		"flame+moss":  # slow sparks
			for index in int(20 * way.count):
				var home := Vector2(chance.randf_range(-170, 170), chance.randf_range(-205, -20)) * reach
				var phase := chance.randf() * TAU
				var at := mouth + home + Vector2(cos(since * 0.7 * way.pace + phase), sin(since * 0.9 * way.pace + phase * 1.7)) * 15.0 + Vector2(lean, 0)
				var blink := 0.45 + 0.55 * (sin(since * 1.8 * way.pace + phase) * 0.5 + 0.5) * beat
				canvas.glow(at, 17, Color(Color("f3b25c"), 0.5 * blink * way.light))
				canvas.draw_circle(at, 2.8, Color(Color("ffeebe"), blink))
		"moonwater+crystal":  # a ripple that stays
			var rings := 3 + int(3 * way.count)
			for ring in rings:
				var across := (26.0 + ring * 34.0) * reach
				var at := mouth + Vector2(lean * ring * 0.2, -38.0 - ring * 19.0 * reach)
				var tint := Color("a9d7f2").lerp(Color("d9b8f7"), ring / float(rings))
				var line := PackedVector2Array()
				for step in 49:
					var angle := TAU * step / 48.0
					line.append(at + Vector2(cos(angle) * across, sin(angle) * across * 0.28 + 2.5 * sin(angle * 6.0 + since * 1.4 * way.pace + ring)))
				canvas.draw_polyline(line, Color(tint, (0.9 - ring * 0.1) * way.light * (0.55 + 0.45 * beat)), 2.4, true)
				for facet in 4 + ring:
					var angle: float = TAU * facet / (4.0 + ring) + since * 0.25 * way.pace
					canvas.star(at + Vector2(cos(angle) * across, sin(angle) * across * 0.28), 5.5, Color("f5ecff"), angle)
		"moonwater+moss":  # a very small weather
			var cloud := mouth + Vector2(lean, -128 * reach)
			for drop in int(16 * way.count):
				var x := chance.randf_range(-62, 62) * minf(reach + 0.2, 1.3)
				var life: float = fposmod(since * 0.7 * way.pace + chance.randf(), 1.0)
				canvas.draw_line(cloud + Vector2(x, 18 + life * 78 * reach), cloud + Vector2(x, 26 + life * 78 * reach), Color(Color("9fd0ee"), (1.0 - life) * way.light), 2.0, true)
			for puff in [Vector2(-46, 6), Vector2(-20, -12), Vector2(14, -16), Vector2(44, 4), Vector2(0, 8)]:
				canvas.draw_circle(cloud + puff * minf(reach + 0.2, 1.3), 25 * minf(arrive + 0.1, 1.0) * minf(reach + 0.25, 1.2), Color("b9c9c4"))
			for puff in [Vector2(-28, -8), Vector2(10, -20), Vector2(36, -4)]:
				canvas.draw_circle(cloud + puff * minf(reach + 0.2, 1.3), 15 * arrive, Color("d7e6d3"))
			for sprout in int(7 * way.count):
				var foot := mouth + Vector2(chance.randf_range(-92, 92), 4)
				var tall := chance.randf_range(16, 34) * arrive * (0.8 + 0.2 * beat)
				canvas.draw_line(foot, foot + Vector2(0, -tall), Color("7fae69"), 2.2, true)
				canvas.leaf(foot + Vector2(0, -tall), foot + Vector2(10, -tall - 9), 4, Color("a7d18b"))
				canvas.leaf(foot + Vector2(0, -tall), foot + Vector2(-10, -tall - 7), 4, Color("94c27c"))
		"crystal+moss":  # flowers that ring
			var stems := int(5 * way.count) + 1
			for stem in stems:
				var side := (stem - (stems - 1) * 0.5) / maxf(stems * 0.5, 1.0)
				var tall := (118 - absf(side) * 48 + chance.randf_range(-12, 12)) * reach
				var head := mouth + Vector2(side * 136 * reach + lean, -tall)
				canvas.draw_line(mouth + Vector2(side * 52, 0), head, Color("7da56d"), 3.0, true)
				for petal in 6:
					var angle: float = TAU * petal / 6.0 + since * 0.15 * way.pace
					canvas.leaf(head, head + Vector2.from_angle(angle) * 23 * arrive, 6, Color(Color("cfaef2").lerp(Color("f2e2ff"), petal % 2), 0.95))
				canvas.draw_circle(head, 4.5, Color("fff1c9"))
				var ring: float = fposmod(since * 0.8 * way.pace + stem * 0.37, 1.0)
				canvas.draw_arc(head, 24 + ring * 30, 0, TAU, 28, Color(Color("ead9ff"), (1.0 - ring) * 0.6 * way.light * beat), 1.6, true)
