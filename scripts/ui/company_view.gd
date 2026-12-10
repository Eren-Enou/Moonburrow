class_name MoonCompanyView
extends RefCounted

# Sitting somewhere with one friend. A picture, the two of you, and now and
# then a word if the player touches them. It earns nothing, counts nothing,
# ends when the player gets up, and says only lines the friend already has.

var app
var friend := ""
var where := ""       # a place on the island, or "" for the burrow
var light := ""
var unsaid: Array = []
var back := Callable()

func _init(host) -> void:
	app = host

# Their own favourite spot first; anywhere else the island has opened after.
func places() -> Array:
	var open: Array = app.wandering.data.locations.map(func(item: Dictionary) -> String: return str(item.id)).filter(app.wandering.open)
	open.append("")
	return open

func sit(id: String, return_to: Callable) -> void:
	friend = id
	back = return_to
	unsaid = []
	var haunt := str(app.companions.profile(id).place)
	where = haunt if haunt in places() else ""
	light = str(app.sanctuary.current().id)
	draw()

func draw() -> void:
	var entry: Dictionary = app.catalog.find_entry("familiars", friend)
	var spot: Dictionary = app.wandering.location(where)
	var box: VBoxContainer = app.linked("With %s" % entry.name, back)
	box.name = "Company"
	var stage := Control.new()
	stage.name = "CompanyStage"
	stage.clip_contents = true
	stage.mouse_filter = Control.MOUSE_FILTER_PASS
	stage.custom_minimum_size.y = clampf(app.get_viewport_rect().size.y - 440.0, 400.0, 620.0)
	box.add_child(stage)
	var backdrop := MoonUI.image(app.catalog.data.presentation.environment if where.is_empty() else spot.art, Vector2.ZERO)
	if not where.is_empty(): backdrop.texture = app.wander_view.scene_texture(spot)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(backdrop)
	var sitter := TextureButton.new()
	sitter.name = "CompanyFriend"
	sitter.texture_normal = MoonUI.texture(entry.art)
	sitter.ignore_texture_size = true
	sitter.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	sitter.mouse_filter = Control.MOUSE_FILTER_PASS
	sitter.tooltip_text = str(entry.name)
	sitter.pressed.connect(touched)
	stage.add_child(sitter)
	stage.resized.connect(func() -> void:
		var size := minf(stage.size.x * 0.58, 290.0)
		sitter.size = Vector2(size, size)
		sitter.position = Vector2((stage.size.x - size) * 0.5, stage.size.y - size - 26.0)
		sitter.set_meta("rest_position", sitter.position)
		sitter.pivot_offset = Vector2(size * 0.5, size))
	if not app.state.value.settings.reduced_motion: app.breathe(sitter, app.household.manner(friend))
	# The room's own lights, only over the burrow; the island keeps its moon.
	if where.is_empty(): app.sanctuary_view.apply_atmosphere(stage, app.sanctuary.atmosphere(light))
	var words := MoonUI.passage("You sit down together. Nobody needs anything.", 20, Color("e4d9ee"))
	words.name = "CompanyWords"
	words.custom_minimum_size.y = 96
	box.add_child(words)
	var choices := HBoxContainer.new()
	box.add_child(choices)
	var lights: Array = app.sanctuary.data.atmospheres.filter(func(item: Dictionary) -> bool: return app.sanctuary.available(str(item.id)))
	app.memories_view.link(choices, "Somewhere else", "CompanyPlace", func() -> void:
		var all := places()
		where = all[(all.find(where) + 1) % all.size()]
		draw())
	if where.is_empty() and lights.size() > 1:
		app.memories_view.link(choices, "Another light", "CompanyLight", func() -> void:
			var at := 0
			for index in lights.size():
				if lights[index].id == light: at = index
			light = str(lights[(at + 1) % lights.size()].id)
			draw())

# Something they might say, each once before any comes round again.
func touched() -> void:
	if unsaid.is_empty():
		unsaid = app.companions.everyday_lines(friend) + app.companions.context_lines(friend)
		unsaid.shuffle()
	var words := app.overlay.find_child("CompanyWords", true, false) as Label
	if words == null or unsaid.is_empty(): return
	words.text = str(unsaid.pop_back())
	app.audio.play_cue("familiar")
	var sitter := app.overlay.find_child("CompanyFriend", true, false) as Control
	if sitter != null: app.effects.bounce(sitter)
