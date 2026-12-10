extends "res://prototypes/prototype.gd"

# Cinder: somewhere to lie down. The seat, the lamp, what is underneath and
# what is beside it are the sanctuary's own decorations, and the light is one
# of its own atmospheres; nothing here has its own art. Exploratory.

const PLACES := {
	"rug": {"title": "Underneath", "categories": ["rug"], "at": Vector2(240, 352), "size": Vector2(350, 350)},
	"lamp": {"title": "Something warm", "categories": ["lighting"], "at": Vector2(84, 268), "size": Vector2(130, 130)},
	"beside": {"title": "Within reach", "categories": ["shelf", "botanical", "floor"], "at": Vector2(400, 276), "size": Vector2(126, 126)},
	"seat": {"title": "To lie on", "categories": ["cushion"], "at": Vector2(242, 318), "size": Vector2(220, 220)},
}
# What Cinder says about where the lying down happens. Never a score.
const VERDICTS := {
	"moss_cushion": "Cinder lies down. “Mossy,” says Cinder, which is not a complaint.",
	"velvet_cushion": "Cinder lies down. “Fancy,” says Cinder, already asleep on it.",
	"cloud_pillow": "Cinder sinks, until only the ears are left. “Adequate,” say the ears.",
}

var catalog: MoonCatalog

func _init() -> void:
	id = "cinder"
	friend = "cinder"
	title = "Somewhere to lie down"
	intro = "Cinder needs a nook, and will be asleep in it whichever nook it is."
	keep_text = "Keep this nook"

func fresh() -> Dictionary:
	return {"seat": "moss_cushion", "lamp": "cozy_lantern", "rug": "patchwork_rug", "beside": "", "light": "candlelit"}

func things(place: String) -> Array:
	if catalog == null: catalog = MoonCatalog.new()
	return catalog.data.decorations.filter(func(entry: Dictionary) -> bool: return entry.category in PLACES[place].categories)

func lights() -> Array:
	return MoonSanctuary.shared_data().atmospheres

func plain_name(value: Dictionary) -> String:
	return "A nook, %s" % str(find(lights(), value.light).name).to_lower()

func valid(value: Dictionary) -> bool:
	if value.size() != PLACES.size() + 1 or not value.get("light") is String or find(lights(), value.light).is_empty(): return false
	for place in PLACES:
		if not value.get(place) is String: return false
		if value[place].is_empty():
			if place == "seat": return false
		elif find(things(place), value[place]).is_empty(): return false
	return true

func build(box: VBoxContainer) -> void:
	for place in ["seat", "lamp", "beside", "rug"]:
		choices(box, PLACES[place].title, things(place), "Nook_" + place, func(option: String) -> bool: return state[place] == option, set_down.bind(place))
	choices(box, "The light", lights(), "NookLight", func(option: String) -> bool: return state.light == option, func(option: String) -> void:
		state.light = option
		changed("Cinder opens one eye, looks at the light, and closes it again."))

# Tapping what is already there takes it away again, except the seat.
func set_down(thing: String, place: String) -> void:
	if place == "seat": state.seat = thing
	else: state[place] = "" if state[place] == thing else thing
	changed(VERDICTS.get(state.seat, "Cinder lies down. “Adequate.”") if place == "seat" else "Cinder moves one ear, to make room for it.")

# --- The picture -----------------------------------------------------------

func paint(canvas: Control, t: float) -> void:
	var light := find(lights(), state.light)
	var tint := Color(str(light.light))
	# A corner of the burrow, close to.
	canvas.draw_texture_rect_region(art("res://assets/environments/burrow-painted-v2.png"), Rect2(0, 0, 480, 420), region(), tint.darkened(0.28))
	for place in ["rug", "beside", "lamp", "seat"]: stand(canvas, place, tint)
	var drawn_art := art("res://assets/familiars/cinder-painted-v1.png")
	var breath := 1.0 + 0.012 * sin(t * 1.1)
	var across := 178.0
	canvas.draw_texture_rect(drawn_art, Rect2(242 - across * 0.5, 296 - across * breath, across, across * breath), false, tint)
	if not str(state.lamp).is_empty():
		canvas.glow(PLACES.lamp.at + Vector2(0, -16), 190, Color(Color("ffbe73"), 0.30 + 0.035 * sin(t * 2.3)))
	if light.has("glow"): canvas.glow(Vector2(240, 360 if light.glow.shape == "low" else 60), 330, Color(Color(str(light.glow.color)), float(light.glow.alpha) * 1.6))

func region() -> Rect2:
	var whole_size := art("res://assets/environments/burrow-painted-v2.png").get_size()
	var wide := whole_size.x * 0.82
	return Rect2(whole_size.x * 0.09, whole_size.y - wide * 420.0 / 480.0, wide, wide * 420.0 / 480.0)

func stand(canvas: Control, place: String, tint: Color) -> void:
	if str(state[place]).is_empty(): return
	var drawn_art := art(str(find(things(place), state[place]).art))
	var space: Vector2 = PLACES[place].size
	var scale := minf(space.x / drawn_art.get_width(), space.y / drawn_art.get_height())
	var drawn := drawn_art.get_size() * scale
	canvas.draw_texture_rect(drawn_art, Rect2(PLACES[place].at - drawn * 0.5, drawn), false, tint)
