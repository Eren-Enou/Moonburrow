extends "res://prototypes/prototype.gd"

# Wisp: still water, something standing beside it, and a reflection that is
# not quite the same. Touch either one to change it; go through to see it from
# the other side. There is nothing to spot or solve. Exploratory.

const THINGS := [
	{"id": "lantern", "name": "A lantern", "ways": ["unlit", "lit"], "colour": "f2c877"},
	{"id": "door", "name": "A door", "ways": ["shut", "ajar"], "colour": "b98d72"},
	{"id": "cup", "name": "A cup", "ways": ["empty", "warm"], "colour": "a9c7e8"},
	{"id": "tree", "name": "A small tree", "ways": ["in leaf", "in flower"], "colour": "94c27c"},
]
const SAME := "“Oh. It caught up,” says Wisp."
const DIFFERENT := ["“It's only remembering it differently,” says Wisp.", "“That one is later,” says Wisp. “Or the other one is.”", "Wisp waves. Something waves back, slightly before."]
const THROUGH := ["You go through. It is the same evening, from underneath.", "For a moment there is no water, and both of them are the real one.", "“Mind the surface,” says Wisp, who is on both sides of it."]
const WATER := 214.0

var turns := 0

func _init() -> void:
	id = "wisp"
	friend = "wisp"
	title = "What the water remembers"
	intro = "Touch what stands on the bank, or touch its reflection. They do not have to agree."
	keep_text = "Keep this reflection"

func fresh() -> Dictionary:
	return {"thing": "lantern", "above": 0, "below": 1, "under": false}

func plain_name(value: Dictionary) -> String:
	return str(find(THINGS, value.thing).name) + (", and itself" if int(value.above) == int(value.below) else ", remembered differently")

func valid(value: Dictionary) -> bool:
	return value.size() == 4 and value.get("thing") is String and not find(THINGS, value.thing).is_empty() and whole(value.get("above"), 0, 1) and whole(value.get("below"), 0, 1) and value.get("under") is bool

func build(box: VBoxContainer) -> void:
	choices(box, "On the bank", THINGS, "Thing", func(thing: String) -> bool: return thing == state.thing, func(thing: String) -> void:
		state.thing = thing
		changed(words()))
	tool(box, [["Go through the water" if not state.under else "Come back up", "WispThrough", through]])

func words() -> String:
	turns += 1
	return SAME if int(state.above) == int(state.below) else DIFFERENT[turns % DIFFERENT.size()]

func touched(point: Vector2) -> void:
	var upper: bool = point.y < WATER
	# Seen from underneath, the reflection is the one standing up.
	var which := "above" if upper != bool(state.under) else "below"
	state[which] = 1 - int(state[which])
	changed(words())

func through() -> void:
	state.under = not state.under
	turns += 1
	changed(THROUGH[turns % THROUGH.size()])

# --- The picture -----------------------------------------------------------

func paint(canvas: Control, t: float) -> void:
	var since: float = canvas.since()
	var top := Color("1b2440") if not state.under else Color("12303c")
	var bottom := Color("12303c") if not state.under else Color("1b2440")
	canvas.night(top, top.lightened(0.08), 21 if not state.under else 34, 30, t, WATER)
	canvas.draw_polygon(PackedVector2Array([Vector2(0, WATER), Vector2(480, WATER), Vector2(480, 420), Vector2(0, 420)]), PackedColorArray([bottom.lightened(0.10), bottom.lightened(0.10), bottom, bottom]))
	canvas.crescent(Vector2(390, 62), 22, Color("f4ecd2"), 0.32)
	var upright := int(state.above if not state.under else state.below)
	var mirrored := int(state.below if not state.under else state.above)
	# Just after something changes, both fade in as if surfacing.
	var arrive := clampf(since * 1.6, 0.0, 1.0)
	canvas.draw_rect(Rect2(0, WATER - 7, 480, 7), Color("22303a"))
	thing(canvas, Vector2(240, WATER - 4), 1.0, upright, t, 0.35 + 0.65 * arrive, 0.0)
	var wobble := 3.0 + 12.0 * exp(-since * 1.7)
	thing(canvas, Vector2(240 + sin(t * 0.8) * wobble * 0.4, WATER + 4), -0.92, mirrored, t + 0.7, 0.18 + 0.44 * arrive, sin(t * 0.9) * 0.035 + sin(since * 7.0) * 0.16 * exp(-since * 2.0))
	# The surface: slow bright lines, and a ring from the last touch.
	for line in 13:
		var y := WATER + 12 + line * 15.5
		var drift := sin(t * 0.5 + line * 1.9) * 30
		var wide := 46.0 + 30.0 * sin(line * 2.3)
		canvas.draw_line(Vector2(240 + drift - wide - line * 4, y), Vector2(240 + drift + wide + line * 4, y), Color(Color("cfe6f2"), 0.11 + 0.05 * sin(t + line)), 1.6, true)
	if not canvas.still and since < 2.4:
		var ring := PackedVector2Array()
		for step in 41: ring.append(Vector2(240, WATER + 78) + Vector2(cos(TAU * step / 40.0) * (30 + since * 110), sin(TAU * step / 40.0) * (8 + since * 30)))
		canvas.draw_polyline(ring, Color(Color("e4f2fa"), 0.45 * (1.0 - since / 2.4)), 1.8, true)

# `up` is 1 standing, about -1 hanging below the surface.
func thing(canvas: Control, foot: Vector2, up: float, way: int, t: float, alpha: float, skew: float) -> void:
	canvas.draw_set_transform_matrix(canvas.fit() * Transform2D(Vector2(1, 0), Vector2(skew, up), foot))
	var on := way == 1
	match str(state.thing):
		"lantern":
			if on: canvas.glow(Vector2(0, -66), 120, Color(Color("f8cf83"), 0.55 * alpha * (0.9 + 0.1 * sin(t * 3.0))))
			canvas.draw_rect(Rect2(-5, -30, 10, 30), Color(Color("5a4a52"), alpha))
			canvas.draw_rect(Rect2(-27, -102, 54, 72), Color(Color("3b3140"), alpha))
			canvas.draw_rect(Rect2(-20, -95, 40, 58), Color(Color("ffe2a2") if on else Color("56506a"), alpha))
			canvas.draw_line(Vector2(0, -95), Vector2(0, -37), Color(Color("3b3140"), alpha), 3)
			canvas.draw_colored_polygon(PackedVector2Array([Vector2(-32, -102), Vector2(32, -102), Vector2(14, -122), Vector2(-14, -122)]), Color(Color("4a3d4f"), alpha))
			canvas.draw_arc(Vector2(0, -126), 9, PI, TAU, 14, Color(Color("b99a62"), alpha), 2.5, true)
		"door":
			canvas.draw_rect(Rect2(-50, -146, 100, 146), Color(Color("5b4650"), alpha))
			canvas.draw_rect(Rect2(-41, -137, 82, 137), Color(Color("f3d08c") if on else Color("2a2030"), alpha))
			var wide := 48.0 if on else 82.0
			canvas.draw_colored_polygon(PackedVector2Array([Vector2(-41, -137), Vector2(-41 + wide, -137 + (9 if on else 0)), Vector2(-41 + wide, -9 if on else 0), Vector2(-41, 0)]), Color(Color("8d6a58"), alpha))
			canvas.draw_circle(Vector2(-41 + wide - 10, -66), 4, Color(Color("e6c277"), alpha))
			if on: canvas.glow(Vector2(26, -70), 90, Color(Color("ffdf9e"), 0.4 * alpha))
		"cup":
			canvas.draw_colored_polygon(PackedVector2Array([Vector2(-44, -66), Vector2(44, -66), Vector2(30, -10), Vector2(-30, -10)]), Color(Color("c8d8ec"), alpha))
			canvas.draw_arc(Vector2(47, -42), 17, -PI * 0.5, PI * 0.5, 18, Color(Color("c8d8ec"), alpha), 6, true)
			canvas.draw_rect(Rect2(-54, -10, 108, 7), Color(Color("a9bdd8"), alpha))
			canvas.crescent(Vector2(-6, -38), 11, Color(Color("6f86ac"), alpha), 0.3)
			if on:
				for curl in 3:
					var path := PackedVector2Array()
					for step in 12: path.append(Vector2(-22 + curl * 22 + sin(step * 0.7 + t * 1.6 + curl) * 7, -70 - step * 5.6))
					canvas.draw_polyline(path, Color(Color("f3ead8"), 0.45 * alpha), 3, true)
		"tree":
			canvas.draw_line(Vector2(0, 0), Vector2(-3, -62), Color(Color("6b5147"), alpha), 9, true)
			canvas.draw_line(Vector2(-2, -44), Vector2(26, -78), Color(Color("6b5147"), alpha), 5, true)
			canvas.draw_line(Vector2(-2, -50), Vector2(-30, -82), Color(Color("6b5147"), alpha), 5, true)
			for puff in [Vector2(-32, -90), Vector2(30, -88), Vector2(0, -112), Vector2(-14, -80), Vector2(14, -76)]: canvas.draw_circle(puff, 25, Color(Color("6f9d6e") if not on else Color("a98aa6"), alpha))
			if on:
				for flower in 13: canvas.star(Vector2(sin(flower * 2.4) * 46, -94 + cos(flower * 3.1) * 28), 7, Color(Color("ffe3ee"), alpha), flower, 5)
	canvas.draw_set_transform_matrix(canvas.fit())
