extends "res://prototypes/prototype.gd"

# Nyx's Starfall, waking in three parts. A study of the touch contract agreed in
# Studio MSG-0068 and MSG-0078 (art/technical-production-phase-v@be0421e):
# only the next group listens; a tap anywhere near its stars, or a finger drawn
# across them, wakes the whole group; nothing can be missed or done wrong.
# Codex's registered layers over the approved 1190 x 1322 painting. Exploratory:
# no constellation identity, outcome, reward or saved field; the words are
# placeholders.

const ART := "res://prototypes/nyx_starfall/%s.png"
const CANVAS := Vector2(1190, 1322)
# The whole painting, fitted to the 480 x 420 picture.
const K := 420.0 / 1322.0
const ORIGIN := Vector2((480.0 - 1190.0 * 420.0 / 1322.0) * 0.5, 0.0)
# Source pixels. On a Moto G a tall scene is 480 logical px wide, so 84 source
# px are the game's 34 logical px tap reach.
const REACH := 84.0
# The nine visual stars, by Codex's index, and the ones each group wakes.
const STARS := [Vector2(420, 360), Vector2(535, 375), Vector2(705, 345), Vector2(715, 475), Vector2(610, 520), Vector2(465, 480), Vector2(805, 365), Vector2(850, 425), Vector2(795, 485)]
const GROUPS := [[0, 1, 2], [3, 4, 5], [6, 7, 8]]
# Registered crops: [file, top-left in source pixels].
const TRAILS := [["group_1_trail", Vector2(411, 334)], ["group_2_trail", Vector2(409, 336)], ["group_3_trail", Vector2(696, 333)]]
const STAGE_STARS := [["unselected_stars", Vector2(395, 320)], ["awakening_1_stars", Vector2(372, 297)], ["awakening_2_stars", Vector2(372, 297)], ["completed_stars", Vector2(372, 297)]]
const WAKE_SECONDS := 1.1
const SAYINGS := ["“There,” says Nyx. “The rim.”", "Nyx breathes out. “And the bowl.”", "“All of it,” says Nyx, very quietly."]

# A review aid, not part of the activity: shows where a touch is heard.
var show_regions := false

func _init() -> void:
	id = "starfall"
	friend = "nyx"
	title = "The Starfall, waking"
	intro = "Touch the stars Nyx is watching, or draw across them. They wake a few at a time."
	keep_text = "Keep this study (a prototype)"

func fresh() -> Dictionary:
	return {"awake": 0}

func something() -> bool:
	return int(state.awake) > 0

func plain_name(value: Dictionary) -> String:
	return "The Starfall, %d of %d awake" % [int(value.awake), GROUPS.size()]

func valid(value: Dictionary) -> bool:
	return value.size() == 1 and whole(value.get("awake"), 1, GROUPS.size())

func build(box: VBoxContainer) -> void:
	var done := int(state.awake) >= GROUPS.size()
	# The same as touching the sky, for anyone who would rather not aim.
	tool(box, [["Wake the next stars", "StarfallWake", wake, not done], ["Look away", "StarfallReset", func() -> void:
		state = fresh()
		changed("The sky goes quiet again."), something()]])
	tool(box, [["Hide where a touch is heard" if show_regions else "Show where a touch is heard", "StarfallRegions", func() -> void:
		show_regions = not show_regions
		changed(said, false)]])
	box.add_child(MoonUI.label("All of it is awake." if done else "Nothing here can be done wrong.", 17, Color("bfb0cc")))

static func to_picture(source: Vector2) -> Vector2:
	return ORIGIN + source * K

static func to_source(point: Vector2) -> Vector2:
	return (point - ORIGIN) / K

# The group that is listening now; -1 once every star is awake.
func live() -> int:
	return int(state.awake) if int(state.awake) < GROUPS.size() else -1

# Whether a point, in source pixels, is within the live group's reach: near
# one of its stars, or on the way between two of them.
func hears(source: Vector2) -> bool:
	var group := live()
	if group < 0: return false
	var stars: Array = GROUPS[group].map(func(index: int) -> Vector2: return STARS[index])
	for a in stars:
		if source.distance_to(a) <= REACH: return true
		for b in stars:
			if a != b and source.distance_to(Geometry2D.get_closest_point_to_segment(source, a, b)) <= REACH: return true
	return false

func wake() -> void:
	if live() < 0: return
	state = {"awake": int(state.awake) + 1}
	changed(SAYINGS[int(state.awake) - 1])

func touched(point: Vector2) -> void:
	if hears(to_source(point)): wake()

func grabs(point: Vector2) -> bool:
	return hears(to_source(point))

# A finger drawn across the stars wakes them as a tap does, once.
func drawn(start: Vector2, to: Vector2) -> void:
	var before := int(state.awake)
	var steps := maxi(1, ceili(start.distance_to(to) / 6.0))
	for step in steps + 1:
		if int(state.awake) == before and hears(to_source(start.lerp(to, float(step) / steps))): return wake()

func lifted() -> void:
	pass

# --- The picture -----------------------------------------------------------

func layer(canvas: Control, file: String, at: Vector2, alpha: float = 1.0) -> void:
	var texture := art(ART % file)
	canvas.draw_texture_rect(texture, Rect2(to_picture(at), texture.get_size() * K), false, Color(1, 1, 1, alpha))

func paint(canvas: Control, _t: float) -> void:
	canvas.draw_texture_rect(art(ART % "starfall"), Rect2(ORIGIN, CANVAS * K), false)
	var awake := int(state.awake)
	# The newest group fades in; under reduced motion it is simply there.
	var arriving := 1.0 if canvas.still else clampf(canvas.since() / WAKE_SECONDS, 0.0, 1.0)
	for group in awake: layer(canvas, TRAILS[group][0], TRAILS[group][1], arriving if group == awake - 1 else 1.0)
	# Exactly one star layer: the one before, giving way to this one.
	if awake > 0 and arriving < 1.0: layer(canvas, STAGE_STARS[awake - 1][0], STAGE_STARS[awake - 1][1], 1.0 - arriving)
	layer(canvas, STAGE_STARS[awake][0], STAGE_STARS[awake][1], arriving if awake > 0 else 1.0)
	if show_regions: paint_regions(canvas)

func paint_regions(canvas: Control) -> void:
	var group := live()
	for index in STARS.size():
		var listening: bool = group >= 0 and index in GROUPS[group]
		canvas.draw_arc(to_picture(STARS[index]), REACH * K, 0, TAU, 40, Color(Color("9fe0c8") if listening else Color("8a8299"), 0.8 if listening else 0.25), 1.5, true)
	if group < 0: return
	var stars: Array = GROUPS[group]
	for a in stars:
		for b in stars:
			if a < b: canvas.draw_line(to_picture(STARS[a]), to_picture(STARS[b]), Color(Color("9fe0c8"), 0.35), REACH * K * 2.0, false)
