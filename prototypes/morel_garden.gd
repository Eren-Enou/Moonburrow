extends "res://prototypes/prototype.gd"

# Morel: a garden the size of a tray. Seven places, six things to grow, and
# some of them behave differently beside each other. Exploratory; the words
# are placeholders, not Morel's story.

const PLANTS := [
	{"id": "sporecap", "name": "Sporecap", "colour": "c77a9d"},
	{"id": "lantern", "name": "Lantern fungus", "colour": "f2c877"},
	{"id": "fern", "name": "Fern", "colour": "7fb07a"},
	{"id": "moonbell", "name": "Moonbell", "colour": "a9b8ee"},
	{"id": "moss", "name": "Moss cushion", "colour": "94c27c"},
	{"id": "clover", "name": "Star clover", "colour": "d8e6a4"},
]
const PLACES := [Vector2(112, 298), Vector2(196, 270), Vector2(288, 268), Vector2(372, 296), Vector2(156, 344), Vector2(244, 330), Vector2(332, 346)]
const REACH := 100.0   # nearer than this is "beside"
# What two neighbours do. Both orders count; none is a goal, and nothing
# says they exist until one happens.
const NEIGHBOURS := {
	"lantern+moonbell": "The moonbells have opened toward the light. “They're listening,” says Morel.",
	"fern+sporecap": "The fern is leaning over the sporecap, like an umbrella. Morel says ferns are very polite.",
	"clover+moss": "Something in the moss has started to twinkle. “Probably fine,” says Morel.",
	"lantern+sporecap": "The sporecaps are glowing a bit, around the edges. Morel is trying not to look proud.",
}

var holding := "sporecap"

func _init() -> void:
	id = "morel"
	friend = "morel"
	title = "A garden on a tray"
	intro = "Choose something, then tap the soil. Tap it again to take it out. Morel has theories about where things go, and they are all different."
	keep_text = "Keep this garden"

func fresh() -> Dictionary:
	return {"beds": ["", "", "", "", "", "", ""]}

func something() -> bool:
	return state.beds.any(func(plant: String) -> bool: return not plant.is_empty())

func plain_name(value: Dictionary) -> String:
	var grown: Array = value.beds.filter(func(plant: String) -> bool: return not plant.is_empty())
	return "A garden of %d" % grown.size()

func valid(value: Dictionary) -> bool:
	if value.size() != 1 or not value.get("beds") is Array or value.beds.size() != PLACES.size(): return false
	return value.beds.all(func(plant: Variant) -> bool: return plant is String and (plant.is_empty() or not find(PLANTS, plant).is_empty())) and value.beds.any(func(plant: String) -> bool: return not plant.is_empty())

func build(box: VBoxContainer) -> void:
	choices(box, "In your paws", PLANTS, "Plant", func(plant: String) -> bool: return plant == holding, func(plant: String) -> void:
		holding = plant
		changed(said, false))

func touched(point: Vector2) -> void:
	for index in PLACES.size():
		if point.distance_to(PLACES[index] + Vector2(0, -16)) > 46: continue
		var before := happenings()
		state.beds[index] = "" if state.beds[index] == holding else holding
		var line := ""
		for pair in happenings():
			if pair not in before: line = NEIGHBOURS[pair]
		if line.is_empty(): line = "Morel pats the soil down, and then pats Morel down." if not state.beds[index].is_empty() else "Morel puts it back in a pocket. The pocket has several."
		changed(line)
		return

func beside(index: int) -> Array:
	var result: Array = []
	for other in PLACES.size():
		if other != index and not str(state.beds[other]).is_empty() and PLACES[other].distance_to(PLACES[index]) < REACH: result.append(state.beds[other])
	return result

func happenings() -> Array:
	var result: Array = []
	for index in PLACES.size():
		for other in beside(index):
			var pair := "+".join([state.beds[index], other] if str(state.beds[index]) < str(other) else [other, state.beds[index]])
			if NEIGHBOURS.has(pair) and pair not in result: result.append(pair)
	return result

# --- The picture -----------------------------------------------------------

func paint(canvas: Control, t: float) -> void:
	canvas.night(Color("16202a"), Color("24332f"), 5, 18, t, 300)
	canvas.glow(Vector2(240, 120), 210, Color(Color("bcd9c4"), 0.10))
	# The tray, and the soil in it.
	canvas.draw_colored_polygon(oval(Vector2(240, 324), 226, 82), Color("4a3038"))
	canvas.draw_colored_polygon(oval(Vector2(240, 314), 214, 74), Color("2e2024"))
	canvas.draw_colored_polygon(oval(Vector2(240, 310), 200, 64), Color("3b2a2a"))
	for index in PLACES.size():
		canvas.draw_colored_polygon(oval(PLACES[index], 30, 9), Color("2a1d1f"))
		if str(state.beds[index]).is_empty(): canvas.draw_arc(PLACES[index], 22, 0, TAU, 28, Color(Color("e7d7c2"), 0.16 + 0.06 * sin(t * 1.6 + index)), 1.4, true)
	# Back to front, so nearer ones overlap.
	for index in [2, 1, 3, 0, 5, 4, 6]:
		if not str(state.beds[index]).is_empty(): plant(canvas, str(state.beds[index]), PLACES[index], beside(index), t + index * 0.9)

static func oval(at: Vector2, wide: float, high: float) -> PackedVector2Array:
	var result := PackedVector2Array()
	for step in 40: result.append(at + Vector2(cos(TAU * step / 40.0) * wide, sin(TAU * step / 40.0) * high))
	return result

func plant(canvas: Control, kind: String, foot: Vector2, near: Array, t: float) -> void:
	var sway := sin(t * 1.1) * 2.2
	match kind:
		"sporecap":
			var lit := "lantern" in near
			for cap in [[Vector2(-13, 0), 26.0, 14.0], [Vector2(11, 2), 38.0, 19.0]]:
				var base: Vector2 = foot + cap[0]
				var top := base + Vector2(sway * 0.5, -cap[1])
				canvas.draw_line(base, top, Color("efe0d2"), 6, true)
				if lit: canvas.glow(top, cap[2] * 2.1, Color(Color("ffd9a0"), 0.4))
				canvas.draw_colored_polygon(dome(top, cap[2]), Color("c77a9d"))
				for dot in [Vector2(-0.45, -0.3), Vector2(0.1, -0.62), Vector2(0.5, -0.25)]: canvas.draw_circle(top + dot * cap[2], 2.3, Color("f7e2ea"))
		"lantern":
			for stalk in [[-12.0, 24.0], [2.0, 40.0], [15.0, 20.0]]:
				var top := foot + Vector2(stalk[0] + sway, -stalk[1])
				canvas.draw_line(foot + Vector2(stalk[0], 0), top, Color("a98f6c"), 3, true)
				canvas.glow(top, 34, Color(Color("f8cf83"), 0.5 + 0.12 * sin(t * 2.1 + stalk[0])))
				canvas.draw_circle(top, 7.5, Color("ffe7b3"))
		"fern":
			var bow := 14.0 if "sporecap" in near else 0.0
			for frond in 5:
				var tip := foot + Vector2((frond - 2) * 18.0 + sway + bow, -56.0 + absf(frond - 2) * 13.0)
				var middle := foot.lerp(tip, 0.55) + Vector2(0, -10)
				canvas.draw_polyline(PackedVector2Array([foot, middle, tip]), Color("5f9160"), 2.4, true)
				for step in 4:
					var at := foot.lerp(tip, 0.35 + step * 0.17) + Vector2(0, -8 + step * 2)
					canvas.leaf(at, at + Vector2(9, 5), 2.8, Color("7fb07a"))
					canvas.leaf(at, at + Vector2(-9, 5), 2.8, Color("8fbe86"))
		"moonbell":
			var open := "lantern" in near
			for stalk in [[-11.0, 46.0], [10.0, 58.0]]:
				var top := foot + Vector2(stalk[0] + sway, -stalk[1])
				canvas.draw_line(foot + Vector2(stalk[0] * 0.4, 0), top, Color("6f9a76"), 2.4, true)
				if open:
					for petal in 6: canvas.leaf(top, top + Vector2.from_angle(TAU * petal / 6.0 + 0.2) * 17, 5, Color("c3ccf8"))
					canvas.draw_circle(top, 4, Color("fff2c6"))
				else:
					canvas.draw_colored_polygon(PackedVector2Array([top + Vector2(-4, 0), top + Vector2(4, 0), top + Vector2(10, 18), top + Vector2(0, 14), top + Vector2(-10, 18)]), Color("a9b8ee"))
		"moss":
			for puff in [Vector2(-20, -3), Vector2(18, -3), Vector2(0, -11), Vector2(-9, -6), Vector2(10, -7)]: canvas.draw_circle(foot + puff, 12.5, Color("7da867").lightened(puff.y * -0.012))
			if "clover" in near:
				for glint in 4: canvas.star(foot + Vector2(-18 + glint * 12, -14 - (glint % 2) * 8), 4.5 * (0.5 + 0.5 * absf(sin(t * 1.7 + glint))), Color("fff4c4"))
		"clover":
			for stem in [-15.0, 0.0, 14.0]:
				var top := foot + Vector2(stem + sway * 0.6, -24 - absf(stem) * 0.4)
				canvas.draw_line(foot + Vector2(stem * 0.4, 0), top, Color("7fa869"), 2, true)
				canvas.star(top, 11, Color("d8e6a4"), t * 0.1 + stem, 4)

static func dome(at: Vector2, radius: float) -> PackedVector2Array:
	var result := PackedVector2Array()
	for step in 19: result.append(at + Vector2(-cos(PI * step / 18.0) * radius, -sin(PI * step / 18.0) * radius * 0.86))
	return result
