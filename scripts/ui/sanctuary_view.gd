class_name MoonSanctuaryView
extends RefCounted

# Arranging the burrow: atmosphere, a nook-by-nook picker with a live preview
# before anything changes, and Undo for every placement this session.

var app
var domain: MoonSanctuary

func _init(host, sanctuary: MoonSanctuary) -> void:
	app = host
	domain = sanctuary

# Light tint on everything in the room, plus an optional soft glow.
func apply_atmosphere(room: Control, item: Dictionary = {}) -> void:
	if item.is_empty(): item = domain.current()
	var light := Color(item.light)
	for child in room.get_children():
		if child is CanvasItem and child.name not in ["SpeechBubble", "AtmosphereGlow"]:
			child.modulate = Color(light.r, light.g, light.b, child.modulate.a)
	var old := room.get_node_or_null("AtmosphereGlow")
	if old != null:
		room.remove_child(old)
		old.queue_free()
	if not item.has("glow"): return
	var gradient := Gradient.new()
	var tone := Color(item.glow.color)
	gradient.set_color(0, Color(tone.r, tone.g, tone.b, float(item.glow.alpha)))
	gradient.set_color(1, Color(tone.r, tone.g, tone.b, 0.0))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill_from = Vector2(0.5, 1.0 if item.glow.shape == "low" else 0.0)
	texture.fill_to = Vector2(0.5, 0.35 if item.glow.shape == "low" else 0.65)
	var glow := TextureRect.new()
	glow.name = "AtmosphereGlow"
	glow.texture = texture
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.stretch_mode = TextureRect.STRETCH_SCALE
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glow.z_index = 14
	var additive := CanvasItemMaterial.new()
	additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = additive
	# Laid out like the painting itself (540×600 room units, centred), so the
	# glow never spills onto the margins beside a narrower painting.
	glow.set_meta("room_position", Vector2(270, 300))
	glow.set_meta("room_size", Vector2(540, 600))
	room.add_child(glow)
	if room.size.x > 0.0: app.layout_room(room)

# A non-interactive copy of the room for previews.
func preview_room(placements: Dictionary, height: float = 300.0) -> Control:
	var room := Control.new()
	room.name = "PreviewRoom"
	room.custom_minimum_size.y = height
	room.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	room.mouse_filter = Control.MOUSE_FILTER_IGNORE
	room.clip_contents = true
	var environment := MoonUI.image(app.catalog.data.presentation.environment, Vector2.ZERO)
	environment.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	room.add_child(environment)
	for slot in app.catalog.section("slots"):
		if not placements.has(slot.id): continue
		var decor: Dictionary = app.catalog.find_entry("decorations", placements[slot.id])
		var art := MoonUI.image(decor.art, Vector2.ZERO)
		art.name = "Preview_" + decor.id
		art.set_meta("room_position", Vector2(float(slot.position[0]), float(slot.position[1])))
		art.set_meta("room_size", Vector2(float(slot.size[0]), float(slot.size[1])))
		art.z_index = int(slot.z)
		room.add_child(art)
	var index := 0
	for familiar in app.catalog.section("familiars"):
		if familiar.id not in app.state.value.familiars: continue
		var friend := MoonUI.image(familiar.art, Vector2.ZERO)
		friend.set_meta("room_position", Vector2(float(familiar.sanctuary_position[0]), float(familiar.sanctuary_position[1])))
		friend.set_meta("room_size", Vector2(118, 118))
		friend.z_index = 3 + index
		room.add_child(friend)
		index += 1
	room.resized.connect(app.layout_room.bind(room))
	apply_atmosphere(room)
	return room

func small(text: String, node_name: String, action: Callable, enabled: bool = true) -> Button:
	var button := MoonUI.button(text, action, enabled)
	button.name = node_name
	button.custom_minimum_size = Vector2(0, 56)
	button.add_theme_font_size_override("font_size", 20)
	return button

func arrange_card() -> void:
	var box := MoonUI.card(app.content)
	box.get_parent().name = "ArrangeRoom"
	box.add_child(MoonUI.label("Arrange your room", 24, MoonUI.GOLD))
	box.add_child(MoonUI.label("Tap a nook to try things there first. Nothing changes until you choose.", 17, Color("bfb0cc")))
	var treasures: int = app.state.value.owned_decor.size()
	var out: int = app.state.value.placements.size()
	if treasures > 0:
		var tally := MoonUI.label("%d %s kept · %d out in the room · %d put away for now" % [treasures, "treasure" if treasures == 1 else "treasures", out, treasures - out], 16, Color("d8cce4"))
		tally.name = "TreasureTally"
		box.add_child(tally)
	if not app.placement_history.is_empty():
		box.add_child(small("↶ Undo last change", "UndoPlacement", app.undo_placement, app.store.writable))
	for slot in app.catalog.section("slots"):
		var placed: String = app.state.value.placements.get(slot.id, "")
		var holding: String = app.catalog.find_entry("decorations", placed).name if not placed.is_empty() else "empty"
		box.add_child(small(str(slot.name) + " · " + holding, "Nook_" + slot.id, open_nook.bind(slot.id, placed), app.store.writable))
	box.add_child(MoonUI.label("Atmosphere", 22, MoonUI.GOLD))
	var lights := HFlowContainer.new()
	lights.name = "Atmospheres"
	box.add_child(lights)
	var current: String = domain.current().id
	var waiting := 0
	for item in domain.data.atmospheres:
		var kept := domain.available(item.id)
		if not kept: waiting += 1
		var button := small(("✓ " if item.id == current else ("" if kept else "○ ")) + str(item.name), "Atmosphere_" + item.id, app.choose_atmosphere.bind(item.id), kept and app.store.writable)
		button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		button.tooltip_text = item.description
		if not kept and item.has("project"): button.tooltip_text = "From the Moon Journal: " + str(app.journal.project(item.project).name)
		elif not kept and item.has("tale"): button.tooltip_text = "From a Familiar Tale: " + str(MoonTales.find(item.tale).name)
		lights.add_child(button)
	box.add_child(MoonUI.label(str(domain.current().description), 17, Color("d8cce4")))
	var compare := small("Compare the lights", "CompareLights", preview_lights.bind(domain.current().id))
	box.add_child(compare)
	if waiting > 0:
		var hint := MoonUI.label("○ %d more %s arrive with Moon Journal projects and Familiar Tales." % [waiting, "light" if waiting == 1 else "lights"], 17, Color("bfb0cc"))
		hint.name = "AtmosphereHint"
		box.add_child(hint)

# Who loves a treasure, by name, so placing things has a person in it.
func admirers(decor_id: String) -> PackedStringArray:
	var names := PackedStringArray()
	var decor: Dictionary = app.catalog.find_entry("decorations", decor_id)
	for id in app.state.value.familiars:
		if app.companions.matches(app.companions.profile(id).get("favorite", {}), decor): names.append(app.catalog.find_entry("familiars", id).name)
	return names

# Friends who have a line for this light (they love it).
func light_lovers(light_id: String) -> PackedStringArray:
	var names := PackedStringArray()
	for id in app.state.value.familiars:
		if app.companions.profile(id).get("lights", {}).has(light_id): names.append(app.catalog.find_entry("familiars", id).name)
	return names

# The room as it is, in any light you keep, side by side with nothing
# changing until "Use this light".
func preview_lights(selected: String) -> void:
	var item := domain.atmosphere(selected)
	var box: VBoxContainer = app.dialog("Compare the lights", "Keep the current light")
	box.name = "LightsDialog"
	# Larger than the nook preview: the whole point is seeing the light.
	var room := preview_room(app.state.value.placements, 420.0)
	box.add_child(room)
	apply_atmosphere(room, item)
	var name_line := MoonUI.label(str(item.name) + " · " + str(item.description), 19, MoonUI.IVORY)
	name_line.name = "LightShowing"
	box.add_child(name_line)
	var lovers := light_lovers(selected)
	if not lovers.is_empty(): box.add_child(MoonUI.label("♥ " + MoonUI.names(Array(lovers)) + (" loves" if lovers.size() == 1 else " love") + " this light.", 17, Color("e7a3c0")))
	var lights := HFlowContainer.new()
	box.add_child(lights)
	for other in domain.data.atmospheres:
		if not domain.available(other.id): continue
		var option := small(("✓ " if other.id == selected else "") + str(other.name), "PreviewLight_" + other.id, preview_lights.bind(other.id))
		option.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		lights.add_child(option)
	var use := MoonUI.button("Use this light", use_light.bind(selected), selected != domain.current().id and app.store.writable)
	use.name = "UseLight"
	box.add_child(use)

func use_light(id: String) -> void:
	app.close_overlay()
	app.choose_atmosphere(id)

func fits(slot: Dictionary) -> Array:
	return app.state.value.owned_decor.filter(func(id: String) -> bool: return app.catalog.find_entry("decorations", id).category in slot.categories)

func where(decor_id: String) -> String:
	for slot_id in app.state.value.placements:
		if app.state.value.placements[slot_id] == decor_id: return slot_id
	return ""

# Shows the room as it would look with `selected` in this nook; the real
# room is untouched until "Place it here".
func open_nook(slot_id: String, selected: String) -> void:
	var slot: Dictionary = app.catalog.find_entry("slots", slot_id)
	var current: String = app.state.value.placements.get(slot_id, "")
	var box: VBoxContainer = app.dialog(slot.name, "Keep it as it is")
	box.name = "NookDialog"
	var trial: Dictionary = app.state.value.placements.duplicate()
	if not selected.is_empty():
		var elsewhere := where(selected)
		if not elsewhere.is_empty(): trial.erase(elsewhere)
		trial[slot_id] = selected
	else:
		trial.erase(slot_id)
	box.add_child(preview_room(trial))
	var showing := MoonUI.label("Trying: " + (app.catalog.find_entry("decorations", selected).name if not selected.is_empty() else "an empty nook"), 19, MoonUI.IVORY)
	showing.name = "NookShowing"
	box.add_child(showing)
	if not selected.is_empty():
		var fans := admirers(selected)
		if not fans.is_empty():
			var loved := MoonUI.label("♥ A favourite of " + MoonUI.names(Array(fans)) + ".", 17, Color("e7a3c0"))
			loved.name = "NookAdmirers"
			box.add_child(loved)
	var options := fits(slot)
	if options.is_empty():
		box.add_child(MoonUI.label("Nothing you keep fits here yet. This nook suits: " + ", ".join(slot.categories), 18, Color("bfb0cc")))
	for id in options:
		var decor: Dictionary = app.catalog.find_entry("decorations", id)
		var elsewhere := where(id)
		var note := ""
		if not elsewhere.is_empty() and elsewhere != slot_id: note = " · moves from " + str(app.catalog.find_entry("slots", elsewhere).name)
		var option := small(("✓ " if id == selected else "") + str(decor.name) + note, "Choose_" + id, open_nook.bind(slot_id, id))
		option.icon = MoonUI.texture(decor.art)
		option.expand_icon = true
		option.add_theme_constant_override("icon_max_width", 44)
		option.alignment = HORIZONTAL_ALIGNMENT_LEFT
		box.add_child(option)
	if not current.is_empty() or not selected.is_empty():
		box.add_child(small(("✓ " if selected.is_empty() else "") + "Leave it empty", "Choose_none", open_nook.bind(slot_id, "")))
	var confirm := MoonUI.button("Place it here" if not selected.is_empty() else "Clear this nook", app.arrange.bind(slot_id, selected), selected != current and app.store.writable)
	confirm.name = "ConfirmNook"
	box.add_child(confirm)
