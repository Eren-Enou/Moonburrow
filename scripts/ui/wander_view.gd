class_name MoonWanderView
extends RefCounted

# Wanderings UI: a map of places around the island, and each place as a
# painted scene with tappable points of interest and visiting familiars.

var app: Control
var domain: MoonWandering
var place := ""

func _init(owner: Control, wandering: MoonWandering) -> void:
	app = owner
	domain = wandering

func map() -> void:
	app.heading("Wanderings", "Places around the island. Go wherever you like; nothing here runs out or hurries you.")
	for item in domain.data.locations:
		var card := MoonUI.card(app.content)
		card.name = "Place_" + item.id
		var opened := domain.open(item.id)
		var row := HBoxContainer.new()
		card.add_child(row)
		var art := MoonUI.image(item.art, Vector2(96, 96), not opened)
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		art.self_modulate = Color(item.tint)
		row.add_child(art)
		var text := VBoxContainer.new()
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(text)
		text.add_child(MoonUI.label(item.name if opened else "An unexplored path", 23, MoonUI.GOLD))
		if not opened:
			text.add_child(MoonUI.label(domain.unlock_hint(item.id), 17))
			continue
		var count: Vector2i = domain.progress(item.id)
		text.add_child(MoonUI.label(item.blurb, 17))
		var waiting: int = domain.visible_points(item.id).filter(func(entry: Dictionary) -> bool: return not domain.found(entry.id)).size()
		var status := "%d of %d discoveries" % [count.x, count.y]
		if waiting > 0: status += " · %d waiting" % waiting
		var guests: Array = domain.visitors(item.id)
		if not guests.is_empty():
			status += " · " + " & ".join(guests.map(func(entry: Dictionary) -> String: return app.catalog.find_entry("familiars", entry.familiar).name)) + " visiting"
		card.add_child(MoonUI.label(status, 16, Color("bfb0cc")))
		var buttons := HBoxContainer.new()
		card.add_child(buttons)
		var go := MoonUI.button("Wander here", visit.bind(item.id))
		go.name = "Visit_" + item.id
		go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		buttons.add_child(go)
		if item.get("forage", false):
			var forage := MoonUI.button("Forage & merge", app.show_page.bind("Forage"))
			forage.name = "ForageFromMap"
			forage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			buttons.add_child(forage)

func visit(id: String) -> void:
	if not domain.open(id): return
	place = id
	app.show_page("Place")

func scene() -> void:
	var item := domain.location(place)
	if item.is_empty() or not domain.open(place):
		app.show_page("Wander")
		return
	var count: Vector2i = domain.progress(place)
	app.heading(item.name, "%d of %d discoveries · tap a glimmer to look closer" % [count.x, count.y])
	var stage := Control.new()
	stage.name = "PlaceScene"
	stage.custom_minimum_size.y = 520
	stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage.clip_contents = true
	app.content.add_child(stage)
	var backdrop := MoonUI.image(item.art, Vector2.ZERO)
	backdrop.texture = scene_texture(item)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	backdrop.self_modulate = Color(item.tint)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(backdrop)
	stage.resized.connect(app.layout_room.bind(stage))
	for entry in domain.visible_points(place):
		stage.add_child(marker(entry))
	var index := 0
	for guest in domain.visitors(place):
		var familiar: Dictionary = app.catalog.find_entry("familiars", guest.familiar)
		var friend := TextureButton.new()
		friend.name = "Visitor_" + guest.familiar
		friend.texture_normal = MoonUI.texture(familiar.art)
		friend.ignore_texture_size = true
		friend.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		friend.tooltip_text = familiar.name
		friend.set_meta("room_position", Vector2(float(guest.at[0]), float(guest.at[1])))
		friend.set_meta("room_size", Vector2(104, 104))
		friend.z_index = 4 + index
		friend.pressed.connect(greet.bind(guest, friend))
		stage.add_child(friend)
		index += 1
	var hidden: int = count.y - domain.visible_points(place).size()
	if hidden > 0:
		app.content.add_child(MoonUI.label("%d more %s here, waiting for the right friend or the right moment." % [hidden, "secret" if hidden == 1 else "secrets"], 17, Color("bfb0cc")))
	var back := MoonUI.button("Back to the map", app.show_page.bind("Wander"))
	back.name = "BackToMap"
	app.content.add_child(back)
	if item.get("forage", false):
		var forage := MoonUI.button("Forage & merge here", app.show_page.bind("Forage"))
		forage.name = "ForageFromPlace"
		app.content.add_child(forage)

# A place may show only a region of a shared painting (source pixels), so
# places that reuse an environment still read as different views.
func scene_texture(item: Dictionary) -> Texture2D:
	var source := MoonUI.texture(item.art)
	if not item.has("region"): return source
	var view := AtlasTexture.new()
	view.atlas = source
	var r: Array = item.region
	var scale := Vector2(source.get_width(), source.get_height()) / Vector2(item.get("source_size", [1122, 1402])[0], item.get("source_size", [1122, 1402])[1])
	view.region = Rect2(Vector2(r[0], r[1]) * scale, Vector2(r[2], r[3]) * scale)
	return view

func marker(entry: Dictionary) -> Button:
	var found := domain.found(entry.id)
	var button := Button.new()
	button.name = "Point_" + entry.id
	button.tooltip_text = entry.name
	var ring := MoonUI.style(Color(0.13, 0.11, 0.18, 0.55 if found else 0.72), MoonUI.GOLD if not found else Color("7d6f8c"), 44)
	ring.set_border_width_all(3 if not found else 2)
	for style_name in ["normal", "hover", "pressed", "focus"]: button.add_theme_stylebox_override(style_name, ring)
	var icon := MoonUI.image(entry.icon, Vector2.ZERO)
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top"]: icon.set("offset_" + side, 10)
	for side in ["right", "bottom"]: icon.set("offset_" + side, -10)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.modulate.a = 0.55 if found else 1.0
	button.add_child(icon)
	if not found:
		var glint := MoonUI.label("✧", 20, MoonUI.GOLD)
		glint.position = Vector2(-4, -10)
		glint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(glint)
		if not app.state.value.settings.reduced_motion:
			var shimmer := glint.create_tween().set_loops()
			shimmer.tween_property(glint, "modulate:a", 0.25, 1.4).set_trans(Tween.TRANS_SINE)
			shimmer.tween_property(glint, "modulate:a", 1.0, 1.4).set_trans(Tween.TRANS_SINE)
	button.set_meta("room_position", Vector2(float(entry.at[0]), float(entry.at[1])))
	button.set_meta("room_size", Vector2(88, 88))
	button.z_index = 2
	button.pressed.connect(look.bind(entry.id))
	return button

func look(point_id: String) -> void:
	var entry := domain.point(point_id)
	if domain.found(point_id):
		var memory: VBoxContainer = app.dialog(entry.name, "Keep wandering")
		memory.add_child(MoonUI.image(entry.icon, Vector2(0, 140)))
		memory.add_child(MoonUI.label(entry.text, 21))
		memory.add_child(MoonUI.label("You found this already. It is still lovely.", 17, Color("bfb0cc")))
		return
	var result: Dictionary = domain.investigate(point_id)
	if not result.ok:
		app.status = result.message
		app.toast.text = result.message
		return
	app.act(result)
	var box: VBoxContainer = app.dialog(entry.name, "Keep wandering")
	box.name = "FindDialog"
	var art := MoonUI.image(entry.icon, Vector2(0, 160))
	art.name = "FindArt"
	box.add_child(art)
	box.add_child(MoonUI.label(entry.text, 21))
	for line in result.rewards:
		var reward := MoonUI.label("✦ " + line, 19, MoonUI.GOLD)
		reward.name = "FindReward"
		box.add_child(reward)
	app.effects.reveal(art)

func greet(guest: Dictionary, friend: Control) -> void:
	var familiar: Dictionary = app.catalog.find_entry("familiars", guest.familiar)
	app.status = guest.line
	app.toast.text = guest.line
	app.audio.play_cue("familiar")
	app.effects.bounce(friend)
	if not app.toast.visible: app.show_message(familiar.name, guest.line)

# Earned Keeper colours, in discovery order, for the swatch pickers.
func palettes(skin: bool) -> Array:
	return app.state.value.wander.palettes.filter(func(id: String) -> bool: return not skin or domain.data.palettes[id].skin)
