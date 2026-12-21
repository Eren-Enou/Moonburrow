extends "res://prototypes/prototype.gd"

# Nyx: a constellation of your own. Tap a star, then another, or draw from one
# to the next without lifting; the line stays.
# Any shape is a constellation, because somebody drew it. Exploratory; the
# words are placeholders.

# Four patches of sky. Kept constellations point at stars by number, so a
# patch, once anything is kept, must never be reordered.
const SKIES := [
	[Vector2(147, 329), Vector2(304, 92), Vector2(215, 335), Vector2(336, 32), Vector2(454, 266), Vector2(145, 124), Vector2(393, 266), Vector2(302, 307), Vector2(269, 229), Vector2(225, 33), Vector2(47, 180), Vector2(425, 41), Vector2(447, 163), Vector2(44, 95), Vector2(180, 241), Vector2(369, 382), Vector2(109, 383), Vector2(89, 58), Vector2(236, 103), Vector2(146, 44), Vector2(234, 175), Vector2(338, 160)],
	[Vector2(105, 379), Vector2(47, 199), Vector2(186, 210), Vector2(218, 261), Vector2(292, 223), Vector2(355, 330), Vector2(441, 285), Vector2(350, 147), Vector2(158, 292), Vector2(199, 31), Vector2(373, 206), Vector2(37, 327), Vector2(189, 116), Vector2(79, 39), Vector2(317, 376), Vector2(402, 93), Vector2(437, 163), Vector2(248, 358), Vector2(250, 112), Vector2(123, 187), Vector2(92, 241), Vector2(105, 128)],
	[Vector2(28, 270), Vector2(452, 344), Vector2(287, 248), Vector2(312, 139), Vector2(408, 291), Vector2(173, 304), Vector2(200, 142), Vector2(60, 327), Vector2(172, 87), Vector2(440, 151), Vector2(49, 43), Vector2(246, 321), Vector2(272, 87), Vector2(113, 283), Vector2(365, 36), Vector2(113, 148), Vector2(438, 91), Vector2(447, 29), Vector2(51, 164), Vector2(342, 295), Vector2(191, 26), Vector2(276, 187)],
	# Over the approved painting, at the five places Codex proposed for it
	# (docs/art-review/nyx-presentation-study in Moonburrow-Art). A study.
	[Vector2(121, 130), Vector2(230, 122), Vector2(336, 133), Vector2(303, 228), Vector2(145, 225)],
]
const PAINTED := 3
const STUDY := "res://prototypes/nyx_study/%s.png"
const PAINTING := Rect2(0, 60, 480, 300.2)
const MOST := 40
const NEAR := 34.0
const SAYINGS := ["“Yes,” says Nyx.", "“I know that one,” says Nyx. Nobody has drawn it before.", "Nyx looks at it for a long time.", "“It was waiting,” says Nyx."]

# The star the next line starts from; -1 when the paw is lifted.
var from := -1
# Where the drawing finger is; off the picture when there is none.
const NOWHERE := Vector2(-1, -1)
var finger := NOWHERE

func _init() -> void:
	id = "nyx"
	friend = "nyx"
	title = "A constellation of your own"
	intro = "Tap a star, and then another, or draw from star to star. Tap the same star again to lift your paw."
	keep_text = "Name it and keep it"

func fresh() -> Dictionary:
	from = -1
	finger = NOWHERE
	return {"sky": 0, "lines": []}

func something() -> bool:
	return not state.lines.is_empty()

func stars_of(value: Dictionary) -> Array:
	var found := {}
	for line in value.lines:
		for end in line: found[int(end)] = true
	return found.keys()

func plain_name(value: Dictionary) -> String:
	return "A constellation of %d stars" % stars_of(value).size()

func valid(value: Dictionary) -> bool:
	if value.size() != 2 or not whole(value.get("sky"), 0, SKIES.size() - 1) or not value.get("lines") is Array or value.lines.is_empty() or value.lines.size() > MOST: return false
	var stars: int = SKIES[int(value.sky)].size()
	return value.lines.all(func(line: Variant) -> bool: return line is Array and line.size() == 2 and whole(line[0], 0, stars - 1) and whole(line[1], 0, stars - 1) and int(line[0]) != int(line[1]))

func build(box: VBoxContainer) -> void:
	tool(box, [["Take back a line", "NyxUndo", undo, something()], ["Lift your paw", "NyxLift", func() -> void:
		from = -1
		changed(said, false), from >= 0]])
	tool(box, [["Look at another part of the sky", "NyxSky", func() -> void:
		from = -1
		state = {"sky": (int(state.sky) + 1) % SKIES.size(), "lines": []}
		changed("Nyx turns you round, gently, by one sleeve.")]])
	box.add_child(MoonUI.label("This part is empty again if you look away, unless you keep it." if something() else "There is no right shape. There are no wrong ones either.", 17, Color("bfb0cc")))

func star_at(point: Vector2, near: float = NEAR) -> int:
	var field: Array = SKIES[int(state.sky)]
	var nearest := -1
	for index in field.size():
		if point.distance_to(field[index]) < near and (nearest < 0 or point.distance_to(field[index]) < point.distance_to(field[nearest])): nearest = index
	return nearest

func grabs(point: Vector2) -> bool:
	return star_at(point) >= 0

# A quick finger is reported here and there, so the way between is walked.
# Passing close to a star is not reaching it: drawing has to come nearer than
# a tap does.
func drawn(start: Vector2, to: Vector2) -> void:
	if finger == NOWHERE:
		finger = start
		from = star_at(start)
	var steps := maxi(1, ceili(finger.distance_to(to) / 8.0))
	var began := finger
	finger = to
	for step in range(1, steps + 1):
		var star := star_at(began.lerp(to, float(step) / steps), 18.0)
		if star >= 0 and star != from: touched(SKIES[int(state.sky)][star])
	picture.queue_redraw()

func lifted() -> void:
	finger = NOWHERE
	from = -1
	changed(said, false)

func touched(point: Vector2) -> void:
	var nearest := star_at(point)
	if nearest < 0: return
	if from == nearest: from = -1
	elif from < 0: from = nearest
	else:
		var already: bool = state.lines.any(func(line: Array) -> bool: return (int(line[0]) == from and int(line[1]) == nearest) or (int(line[1]) == from and int(line[0]) == nearest))
		if not already:
			if state.lines.size() >= MOST: return changed("“That is most of the sky,” says Nyx.", false)
			state.lines.append([from, nearest])
			from = nearest
			return changed(SAYINGS[state.lines.size() % SAYINGS.size()])
		from = nearest
	changed(said, false)

func undo() -> void:
	var last: Array = state.lines.pop_back()
	# Carry on from where that line began, if anything is left.
	from = int(last[0]) if something() else -1
	changed(said)

# --- The picture -----------------------------------------------------------

func paint(canvas: Control, t: float) -> void:
	if int(state.sky) == PAINTED: return paint_study(canvas)
	canvas.night(Color("0f0d20"), Color("241c3c"), 40 + int(state.sky), 70, t)
	canvas.glow(Vector2(120 + int(state.sky) * 120, 250), 260, Color(Color("6d5a9c"), 0.20))
	var field: Array = SKIES[int(state.sky)]
	for index in state.lines.size():
		var a: Vector2 = field[int(state.lines[index][0])]
		var b: Vector2 = field[int(state.lines[index][1])]
		# The newest line is drawn across; the others are already there.
		if index == state.lines.size() - 1 and not canvas.still: b = a.lerp(b, clampf(canvas.since() * 2.6, 0.0, 1.0))
		canvas.draw_line(a, b, Color(Color("b9a6e6"), 0.22), 7, true)
		canvas.draw_line(a, b, Color(Color("f0e2b8"), 0.85), 2, true)
	var used := stars_of(state)
	for index in field.size():
		var lit := index in used
		canvas.glow(field[index], 24 if lit else 15, Color(Color("fff0c8"), (0.55 if lit else 0.30) + 0.08 * sin(t * 1.2 + index)))
		canvas.star(field[index], 9.0 if lit else 6.0, Color("fff5da") if lit else Color("d5cbe6"))
	if from >= 0 and finger != NOWHERE: canvas.draw_line(field[from], finger, Color(Color("f0e2b8"), 0.45), 2, true)
	if from >= 0: canvas.draw_arc(field[from], 17, 0, TAU, 30, Color("d6ba85"), 2, true)

# The same, with the painting and the two painted stars.
func paint_study(canvas: Control) -> void:
	canvas.draw_texture_rect(art(STUDY % "sky"), PAINTING, false)
	var field: Array = SKIES[PAINTED]
	for index in state.lines.size():
		var a: Vector2 = field[int(state.lines[index][0])]
		var b: Vector2 = field[int(state.lines[index][1])]
		# Weight and gap of the accepted study (MSG-0029): 3.2 px wide and 4.8 px
		# short of each star at 640 wide, that is 2.4 and 3.6 here.
		var along := (b - a).normalized() * 3.6
		a += along
		b -= along
		if index == state.lines.size() - 1 and not canvas.still: b = a.lerp(b, clampf(canvas.since() * 2.6, 0.0, 1.0))
		canvas.draw_line(a, b, Color(Color("f0e2b8"), 0.10), 4, true)
		canvas.draw_line(a, b, Color(Color("f0e2b8"), 0.60), 2.4, true)
	if from >= 0 and finger != NOWHERE: canvas.draw_line(field[from], finger, Color(Color("f0e2b8"), 0.40), 2.4, true)
	var used := stars_of(state)
	for index in field.size():
		var star: Texture2D = art(STUDY % ("star_lit" if index in used or index == from else "star_unlit"))
		var size := star.get_size() * PAINTING.size.x / 1586.0
		canvas.draw_texture_rect(star, Rect2(field[index] - size * 0.5, size), false)
