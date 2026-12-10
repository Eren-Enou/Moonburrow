extends "res://prototypes/prototype.gd"

# Selene: a small picture of the moon. A sky, a phase, a frame, and things to
# put in it wherever you like. Selene has opinions about the moon and none
# about the picture. Exploratory; the words are placeholders.

const SKIES := [
	{"id": "midnight", "name": "Midnight", "colour": "2b3566", "low": "171a34"},
	{"id": "plum", "name": "Plum", "colour": "5a3a68", "low": "2a1c38"},
	{"id": "rose", "name": "Rose dusk", "colour": "8c5a70", "low": "3c2740"},
	{"id": "seaglass", "name": "Sea-glass", "colour": "3c6b70", "low": "1c3440"},
]
const PHASES := [
	{"id": "sliver", "name": "Sliver", "full": 0.16},
	{"id": "quarter", "name": "Half", "full": 0.5},
	{"id": "gibbous", "name": "Nearly", "full": 0.78},
	{"id": "full", "name": "Full", "full": 1.0},
]
const PIECES := [
	{"id": "star", "name": "Star", "colour": "fff0c2"},
	{"id": "cloud", "name": "Cloud", "colour": "cdbfe0"},
	{"id": "moth", "name": "Moth", "colour": "e9d7c4"},
	{"id": "branch", "name": "Branch", "colour": "8a7aa0"},
	{"id": "lilies", "name": "Moonflowers", "colour": "f2eaff"},
]
const FRAMES := [
	{"id": "gold", "name": "Gilt", "colour": "d6ba85"},
	{"id": "silver", "name": "Silver", "colour": "c3cbe0"},
	{"id": "ink", "name": "Ink", "colour": "57496a"},
]
const MOST := 16
const SAYINGS := [
	"“The moon has seen this,” says Selene. “It has asked for a copy.”",
	"Selene holds very still beside it, in case anybody is comparing.",
	"“I know that moon,” Selene says. “We are close.”",
]

var holding := "star"
var said_count := 0

func _init() -> void:
	id = "selene"
	friend = "selene"
	title = "A picture of the moon"
	intro = "Choose a sky and a moon, then tap the picture to put things in it. Selene is holding the pencils."
	keep_text = "Hang this one"

func fresh() -> Dictionary:
	return {"sky": "midnight", "phase": "sliver", "frame": "gold", "pieces": []}

func plain_name(value: Dictionary) -> String:
	return "%s moon, %s" % [find(PHASES, value.phase).name, str(find(SKIES, value.sky).name).to_lower()]

func valid(value: Dictionary) -> bool:
	if value.size() != 4: return false
	for part in [["sky", SKIES], ["phase", PHASES], ["frame", FRAMES]]:
		if not value.get(part[0]) is String or find(part[1], value[part[0]]).is_empty(): return false
	if not value.get("pieces") is Array or value.pieces.size() > MOST: return false
	return value.pieces.all(func(piece: Variant) -> bool: return piece is Dictionary and piece.size() == 3 and piece.get("kind") is String and not find(PIECES, piece.kind).is_empty() and within(piece.get("x"), 0, 480) and within(piece.get("y"), 0, 420))

func build(box: VBoxContainer) -> void:
	choices(box, "Put in", PIECES, "Piece", func(kind: String) -> bool: return kind == holding, func(kind: String) -> void:
		holding = kind
		changed(said, false))
	tool(box, [["Take the last one out", "SeleneUndo", func() -> void:
		state.pieces.pop_back()
		changed(said), not state.pieces.is_empty()]])
	for part in [["The moon", PHASES, "Phase", "phase"], ["The sky", SKIES, "Sky", "sky"], ["The frame", FRAMES, "Frame", "frame"]]:
		var key: String = part[3]
		choices(box, part[0], part[1], part[2], func(option: String) -> bool: return option == state[key], func(option: String) -> void:
			state[key] = option
			speak())

func speak() -> void:
	said_count += 1
	changed(SAYINGS[said_count % SAYINGS.size()])

func touched(point: Vector2) -> void:
	if not Rect2(34, 34, 412, 352).has_point(point): return
	if state.pieces.size() >= MOST: return changed("“Leave the moon somewhere to stand,” says Selene. There is room for sixteen.")
	state.pieces.append({"kind": holding, "x": roundf(point.x), "y": roundf(point.y)})
	speak()

# --- The picture -----------------------------------------------------------

func paint(canvas: Control, t: float) -> void:
	var sky := find(SKIES, state.sky)
	canvas.draw_rect(Rect2(0, 0, 480, 420), Color("14101e"))
	var top := Color(str(sky.colour))
	var low := Color(str(sky.low))
	canvas.draw_polygon(PackedVector2Array([Vector2(26, 26), Vector2(454, 26), Vector2(454, 394), Vector2(26, 394)]), PackedColorArray([low, low, top, top]))
	canvas.glow(Vector2(240, 180), 210, Color(Color("fff3d6"), 0.26 + 0.03 * sin(t * 0.8)))
	canvas.draw_circle(Vector2(240, 180), 84, Color(Color("fff3d6"), 0.07))
	canvas.crescent(Vector2(240, 180), 82, Color("f6ecd0"), float(find(PHASES, state.phase).full), -0.25)
	for index in state.pieces.size():
		var piece: Dictionary = state.pieces[index]
		draw_piece(canvas, str(piece.kind), Vector2(piece.x, piece.y), t + index * 1.3)
	var edge := Color(str(find(FRAMES, state.frame).colour))
	for border in [[8.0, 18.0, edge.darkened(0.25)], [13.0, 6.0, edge.lightened(0.18)]]: canvas.draw_rect(Rect2(border[0] + 5, border[0] + 5, 470 - border[0] * 2, 410 - border[0] * 2), border[2], false, border[1])
	for corner in [Vector2(20, 20), Vector2(460, 20), Vector2(20, 400), Vector2(460, 400)]: canvas.star(corner, 15, edge.lightened(0.35))

func draw_piece(canvas: Control, kind: String, at: Vector2, t: float) -> void:
	match kind:
		"star":
			canvas.glow(at, 24, Color(Color("fff0c2"), 0.35 + 0.15 * sin(t * 1.4)))
			canvas.star(at, 11, Color("fff0c2"))
		"cloud":
			for puff in [[-26, 4, 13], [-8, -5, 18], [14, -2, 15], [30, 5, 10]]: canvas.draw_circle(at + Vector2(puff[0] + 2.0 * sin(t * 0.5), puff[1]), puff[2], Color("cdbfe0"))
			canvas.draw_rect(Rect2(at.x - 30 + 2.0 * sin(t * 0.5), at.y + 4, 62, 12), Color("cdbfe0"))
		"moth":
			var beat := 0.75 + 0.25 * sin(t * 3.0)
			for side in [-1.0, 1.0]:
				canvas.leaf(at, at + Vector2(side * 25 * beat, -15), 9, Color("e9d7c4"))
				canvas.leaf(at, at + Vector2(side * 17 * beat, 14), 6, Color("cdb39d"))
				canvas.draw_circle(at + Vector2(side * 14 * beat, -9), 2.6, Color("7a5d6c"))
			canvas.draw_line(at + Vector2(0, -8), at + Vector2(0, 10), Color("6b5360"), 4, true)
		"branch":
			# Grows inward from whichever side it is nearer.
			var side := 1.0 if at.x < 240 else -1.0
			canvas.draw_polyline(PackedVector2Array([at + Vector2(-34 * side, 12), at, at + Vector2(38 * side, -14)]), Color("4d4060"), 4, true)
			for twig in 4: canvas.leaf(at + Vector2((-24 + twig * 18) * side, 8 - twig * 6), at + Vector2((-18 + twig * 18) * side, (-14 if twig % 2 == 0 else 26) - twig * 6), 5, Color("8a7aa0"))
		"lilies":
			for flower in [Vector2(-15, 4), Vector2(14, 8), Vector2(0, -10)]:
				for petal in 5: canvas.leaf(at + flower, at + flower + Vector2.from_angle(TAU * petal / 5.0 + 0.3) * 14, 4.5, Color("f2eaff"))
				canvas.draw_circle(at + flower, 3, Color("f3d48e"))
