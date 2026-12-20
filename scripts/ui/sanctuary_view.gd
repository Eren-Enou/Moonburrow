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
func preview_room(placements: Dictionary, height: float = 300.0, friends: bool = true, portraits: Dictionary = {}) -> Control:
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
	for familiar in app.catalog.section("familiars") if friends else []:
		if familiar.id not in app.state.value.familiars: continue
		var friend := MoonUI.image(familiar.art, Vector2.ZERO)
		# Where they are sitting at home today, if they are.
		var stands := MoonHousehold.standing(app.seating.get(familiar.id, Vector2(float(familiar.sanctuary_position[0]), float(familiar.sanctuary_position[1]))))
		friend.set_meta("room_position", stands.get_center())
		friend.set_meta("friend", true)
		friend.set_meta("room_size", stands.size)
		friend.z_index = 3 + index
		room.add_child(friend)
		index += 1
	for frame in app.store.frames:
		var record: Dictionary = app.atelier.keeper(str(portraits.get(frame.id, "")))
		if record.is_empty(): continue
		var hung: Button = app.portrait_frame(frame, record)
		hung.disabled = true
		hung.add_theme_stylebox_override("disabled", hung.get_theme_stylebox("normal"))
		hung.mouse_filter = Control.MOUSE_FILTER_IGNORE
		room.add_child(hung)
	room.resized.connect(app.layout_room.bind(room))
	apply_atmosphere(room)
	return room

func small(text: String, node_name: String, action: Callable, enabled: bool = true) -> Button:
	var button := MoonUI.button(text, action, enabled)
	button.name = node_name
	button.custom_minimum_size = Vector2(0, 56)
	button.add_theme_font_size_override("font_size", 20)
	return button

# The three things the page is for, one at a time: the room itself, the
# treasures, and the light.
const SECTIONS := {"room": "Room", "treasures": "Treasures", "lights": "Lights"}
const SHOWING := {"all": "All", "out": "In the room", "away": "Put away", "find": "Still to find"}
# What was last looked at, this session. "" until the player chooses.
var section := ""
var showing := "all"

func current_section() -> String:
	if not section.is_empty(): return section
	return "treasures" if app.state.value.owned_decor.is_empty() else "room"

func open_section(key: String) -> void:
	section = key
	app.show_page("Decor", app.page == "Decor")
	app.scroll.scroll_vertical = 0

func show_only(key: String) -> void:
	showing = key
	app.show_page("Decor", true)

func chip(text: String, node_name: String, action: Callable, chosen: bool) -> Button:
	var button := small(text, node_name, action)
	button.custom_minimum_size.y = 56
	button.add_theme_font_size_override("font_size", 18)
	if chosen:
		button.add_theme_color_override("font_color", MoonUI.GOLD)
		for state in ["normal", "hover", "pressed"]: button.add_theme_stylebox_override(state, MoonUI.style(Color("493b58"), MoonUI.GOLD))
	return button

func screen() -> void:
	app.heading("Treasures & trinkets", "A home that feels like you.")
	var tabs := HBoxContainer.new()
	tabs.name = "DecorSections"
	app.content.add_child(tabs)
	for key in SECTIONS: tabs.add_child(chip(SECTIONS[key], "Section_" + key, open_section.bind(key), key == current_section()))
	match current_section():
		"treasures": treasures()
		"lights": lights()
		_: arrange_card()

func undo_button(parent: Node) -> void:
	if not app.placement_history.is_empty():
		parent.add_child(small("↶ Undo last change", "UndoPlacement", app.undo_placement, app.store.writable))

# --- The room ---------------------------------------------------------------

func arrange_card() -> void:
	var box := MoonUI.card(app.content)
	box.get_parent().name = "ArrangeRoom"
	box.add_child(MoonUI.label("Arrange your room", 24, MoonUI.GOLD))
	box.add_child(MoonUI.label("Tap a treasure, or a ✧ where there is room for one, to try things there. Nothing changes until you choose.", 17, Color("bfb0cc")))
	var room := preview_room(app.state.value.placements, 420.0)
	room.name = "ArrangingRoom"
	box.add_child(room)
	nook_buttons(room)
	var kept: int = app.state.value.owned_decor.size()
	var out: int = app.state.value.placements.size()
	if kept > 0:
		var tally := MoonUI.label("%d %s kept · %d out in the room · %d put away for now" % [kept, "treasure" if kept == 1 else "treasures", out, kept - out], 16, Color("d8cce4"))
		tally.name = "TreasureTally"
		box.add_child(tally)
	undo_button(box)
	arrangements()

# Every nook where it really is. The friends are drawn faintly, so nothing
# they sit on is hidden.
func nook_buttons(room: Control) -> void:
	for child in room.get_children():
		if child.has_meta("friend"): child.modulate.a = 0.4
	for slot in app.catalog.section("slots"):
		var placed: String = app.state.value.placements.get(slot.id, "")
		var nook := MoonUI.button("" if not placed.is_empty() else "✧", open_nook.bind(slot.id, placed), app.store.writable)
		nook.name = "Nook_" + slot.id
		nook.custom_minimum_size = Vector2.ZERO
		nook.tooltip_text = "%s · %s" % [slot.name, "empty" if placed.is_empty() else str(app.catalog.find_entry("decorations", placed).name)]
		nook.add_theme_color_override("font_color", MoonUI.GOLD)
		var edge := MoonUI.style(Color(MoonUI.INK, 0.35) if placed.is_empty() else Color.TRANSPARENT, Color(MoonUI.GOLD, 0.7 if placed.is_empty() else 0.35), 14)
		edge.set_content_margin_all(2)
		for state in ["normal", "disabled"]: nook.add_theme_stylebox_override(state, edge)
		# Never filled in: the largest lies over the whole window.
		var touched := edge.duplicate() as StyleBoxFlat
		touched.border_color = MoonUI.GOLD
		for state in ["hover", "pressed"]: nook.add_theme_stylebox_override(state, touched)
		nook.set_meta("room_position", Vector2(float(slot.position[0]), float(slot.position[1])))
		# An empty nook is a small mark; a treasure is as large as it looks.
		var across := Vector2(float(slot.size[0]), float(slot.size[1]))
		nook.set_meta("room_size", across if not placed.is_empty() else Vector2(84, 84))
		nook.z_index = 16 if slot.id != "rug" else 15
		room.add_child(nook)
		# The rug lies under everything, so it is the last to answer a tap.
		if slot.id == "rug": room.move_child(nook, 1)

# --- Arrangements kept for later ---------------------------------------------

func arrangements() -> void:
	var kept := domain.arrangements()
	var box := MoonUI.card(app.content)
	box.get_parent().name = "Arrangements"
	box.add_child(MoonUI.label("Arrangements you like", 24, MoonUI.GOLD))
	box.add_child(MoonUI.label("Keep the room as it is now, with its light, and come back to it whenever you like." if kept.is_empty() else "%d of %d kept. Tap one to see it beside the room as it is." % [kept.size(), MoonSanctuary.MAX_ARRANGEMENTS], 17, Color("bfb0cc")))
	var same := domain.matching_arrangement()
	for index in kept.size():
		var item: Dictionary = kept[index]
		var row := HBoxContainer.new()
		box.add_child(row)
		var opener := MoonUI.button("", compare.bind(index, true))
		opener.name = "Arrangement_%d" % index
		opener.custom_minimum_size = Vector2(124, 124)
		opener.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		var picture := preview_room(item.placements, 116.0, false)
		picture.name = "ArrangementPicture"
		picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 4)
		apply_atmosphere(picture, domain.kept_light(item))
		opener.add_child(picture)
		row.add_child(opener)
		var words := VBoxContainer.new()
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(words)
		words.add_child(MoonUI.label(("✓ " if index == same else "") + str(item.name), 20, MoonUI.GOLD))
		var who: Array = item.get("portraits", {}).values().map(func(id: String) -> String: return app.atelier_view.keeper_view.title(app.atelier.keeper(id)))
		words.add_child(MoonUI.label("%d %s · %s%s" % [item.placements.size(), "treasure" if item.placements.size() == 1 else "treasures", domain.kept_light(item).name, " · with " + MoonUI.names(who) if not who.is_empty() else ""], 16, Color("d8cce4")))
		var tools := HBoxContainer.new()
		words.add_child(tools)
		tools.add_child(chip("Rename", "RenameArrangement_%d" % index, rename_arrangement.bind(index), false))
		tools.add_child(chip("Let go", "RemoveArrangement_%d" % index, remove_arrangement.bind(index), false))
	var room_left: bool = kept.size() < MoonSanctuary.MAX_ARRANGEMENTS
	var exactly := domain.matching_arrangement(true) != -1
	var keep := small("Keep this arrangement", "KeepArrangement", keep_arrangement, app.store.writable and not exactly and room_left and not app.state.value.placements.is_empty())
	box.add_child(keep)
	if same != -1 and not exactly: box.add_child(MoonUI.label("“%s” says nothing about the wall. Keep the room again to remember who hangs there too." % kept[same].name, 16, Color("bfb0cc")))
	elif same != -1: box.add_child(MoonUI.label("The room is just as you kept it in “%s”." % kept[same].name, 16, Color("bfb0cc")))
	elif not room_left: box.add_child(MoonUI.label("Let one go to make room for another.", 16, Color("bfb0cc")))

func keep_arrangement() -> void:
	app.act(domain.keep_arrangement(suggested_name()))

# Named for its light and for what there is most of, so it is recognisable
# before the player has called it anything.
func suggested_name() -> String:
	var counts := {}
	for slot in app.state.value.placements:
		var group: String = app.catalog.find_entry("decorations", app.state.value.placements[slot]).collection
		counts[group] = int(counts.get(group, 0)) + 1
	var most := ""
	for group in counts:
		if most.is_empty() or counts[group] > counts[most]: most = group
	var base := "%s %s" % [domain.current().name, most.to_lower()]
	var taken: Array = domain.arrangements().map(func(item: Dictionary) -> String: return str(item.name))
	var result := base
	var number := 2
	while result in taken:
		result = "%s %d" % [base, number]
		number += 1
	return result

func rename_arrangement(index: int) -> void:
	app.ask_name("Name this arrangement", str(domain.arrangements()[index].name), func(text: String) -> Dictionary: return domain.rename_arrangement(index, text))

func remove_arrangement(index: int) -> void:
	var item: Dictionary = domain.arrangements()[index]
	var box: VBoxContainer = app.moment(app.dialog("Let this arrangement go?", "Keep it"))
	box.add_child(MoonUI.label("“%s” will no longer be kept. Your treasures, and the room as it is now, stay exactly as they are." % item.name))
	var sure := MoonUI.button("Let it go", func() -> void:
		app.close_overlay()
		app.act(domain.remove_arrangement(index)), app.store.writable)
	sure.name = "ConfirmRemoveArrangement"
	box.add_child(sure)

# The kept arrangement and the room as it is now, one tap apart.
func compare(index: int, kept_one: bool) -> void:
	var item: Dictionary = domain.arrangements()[index]
	var box: VBoxContainer = app.dialog(str(item.name), "Keep the room as it is")
	box.name = "CompareDialog"
	var tabs := HBoxContainer.new()
	box.add_child(tabs)
	tabs.add_child(chip("The room now", "CompareNow", compare.bind(index, false), not kept_one))
	tabs.add_child(chip(str(item.name), "CompareKept", compare.bind(index, true), kept_one))
	# Portraits are shown where this arrangement has something to say of them.
	var hung: Dictionary = item.get("portraits", domain.hanging()) if kept_one else domain.hanging()
	var room := preview_room(item.placements if kept_one else app.state.value.placements, 440.0, true, hung)
	apply_atmosphere(room, domain.kept_light(item) if kept_one else domain.current())
	box.add_child(room)
	var use := MoonUI.button("Arrange it like this", use_arrangement.bind(index), kept_one and index != domain.matching_arrangement() and app.store.writable)
	use.name = "UseArrangement"
	box.add_child(use)
	box.add_child(MoonUI.label("Undo brings the room back as it was.", 16, Color("bfb0cc")))

func use_arrangement(index: int) -> void:
	app.close_overlay()
	var before: Dictionary = app.room_snapshot(domain.arrangements()[index].has("portraits"))
	var outcome := domain.use_arrangement(index)
	if outcome.ok: app.remember_room(before)
	app.act(outcome)

# --- Treasures ------------------------------------------------------------

func treasures() -> void:
	var owned: Array = app.state.value.owned_decor
	var filters := GridContainer.new()
	filters.name = "TreasureFilters"
	filters.columns = 4
	app.content.add_child(filters)
	for key in SHOWING: filters.add_child(chip(SHOWING[key], "Show_" + key, show_only.bind(key), key == showing))
	var groups: Array = []
	for decor in app.catalog.section("decorations"):
		if decor.collection not in groups: groups.append(decor.collection)
	var any := false
	for group in groups:
		var members: Array = app.catalog.section("decorations").filter(func(decor: Dictionary) -> bool: return decor.collection == group)
		var shown: Array = members.filter(matches_filter)
		if shown.is_empty(): continue
		any = true
		app.content.add_child(MoonUI.label("%s · %d of %d" % [group, members.filter(func(decor: Dictionary) -> bool: return decor.id in owned).size(), members.size()], 24, MoonUI.GOLD))
		for belonging in belongs_to(group):
			var line := MoonUI.label("Goes with the %s looks and colours." % belonging, 16, Color("bfb0cc"))
			line.name = "Belongs_" + group
			app.content.add_child(line)
		for decor in shown: treasure_card(decor)
	if not any:
		app.content.add_child(MoonUI.label({"out": "Nothing is out in the room yet. Try something in a nook.", "away": "Everything you keep is out in the room.", "find": "You have found every treasure. Every one."}.get(showing, "Nothing here yet."), 19, Color("d8cce4")))

func matches_filter(decor: Dictionary) -> bool:
	match showing:
		"out": return not where(decor.id).is_empty()
		"away": return decor.id in app.state.value.owned_decor and where(decor.id).is_empty()
		"find": return decor.id not in app.state.value.owned_decor
	return true

# The fashion collections that share this set of treasures.
func belongs_to(group: String) -> Array:
	return app.wardrobe.data.collections.filter(func(item: Dictionary) -> bool: return str(item.get("decor", "")) == group).map(func(item: Dictionary) -> String: return str(item.name))

func treasure_card(decor: Dictionary) -> void:
	var card := MoonUI.card(app.content)
	card.name = "Decor_" + decor.id
	var row := HBoxContainer.new()
	card.add_child(row)
	var art := MoonUI.image(decor.art, Vector2(96, 96))
	art.name = "DecorArt"
	row.add_child(art)
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 4)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(words)
	words.add_child(MoonUI.label(decor.name, 22, MoonUI.GOLD))
	words.add_child(MoonUI.label(decor.description, 17, Color("bfb0cc")))
	var fans := admirers(decor.id)
	if not fans.is_empty(): words.add_child(MoonUI.heart_line("A favourite of " + MoonUI.names(Array(fans)), 16))
	var nook := where(decor.id)
	var actions := HBoxContainer.new()
	card.add_child(actions)
	if not nook.is_empty():
		actions.add_child(small("Put away", "Remove", app.place.bind(nook, ""), app.store.writable))
		actions.add_child(small("Move", "Try", try_treasure.bind(decor.id, nook), app.store.writable))
		actions.add_child(small("See it", "Visit", app.show_page.bind("Home")))
	elif decor.id in app.state.value.owned_decor:
		actions.add_child(small("Try it in the room", "Try", try_treasure.bind(decor.id, "")))
	else:
		var short: int = int(decor.price) - int(app.state.value.dust)
		actions.add_child(small("Try it", "Try", try_treasure.bind(decor.id, "")))
		var purchase := small("Keep for %d Dust" % int(decor.price), "Buy", app.buy.bind(decor.id), short <= 0 and app.store.writable)
		actions.add_child(purchase)
		if short > 0: card.add_child(MoonUI.label("%d more Moon Dust. Harvest anything spare on the board." % short, 16, Color("bfb0cc")))

func suits(decor: Dictionary) -> Array:
	return app.catalog.section("slots").filter(func(slot: Dictionary) -> bool: return decor.category in slot.categories)

# The room with this treasure in it, kept or not, before anything is decided.
func try_treasure(decor_id: String, slot_id: String) -> void:
	var decor: Dictionary = app.catalog.find_entry("decorations", decor_id)
	var nooks := suits(decor)
	var placements: Dictionary = app.state.value.placements
	if slot_id.is_empty():
		slot_id = nooks[0].id
		for slot in nooks:
			if not placements.has(slot.id):
				slot_id = slot.id
				break
	var slot: Dictionary = app.catalog.find_entry("slots", slot_id)
	var now := where(decor_id)
	var box: VBoxContainer = app.dialog(str(decor.name), "Leave the room as it is")
	box.name = "TryDialog"
	var trial: Dictionary = placements.duplicate()
	if not now.is_empty(): trial.erase(now)
	trial[slot_id] = decor_id
	box.add_child(preview_room(trial, 400.0))
	var there: String = placements.get(slot_id, "")
	var note := "Shown at the " + str(slot.name).to_lower() + "."
	if not there.is_empty() and there != decor_id: note += " The %s would be put away." % app.catalog.find_entry("decorations", there).name
	var line := MoonUI.label(note, 18, MoonUI.IVORY)
	line.name = "TryNote"
	box.add_child(line)
	if nooks.size() > 1:
		var places := GridContainer.new()
		places.columns = 2
		box.add_child(places)
		for other in nooks: places.add_child(chip(str(other.name), "TryAt_" + other.id, try_treasure.bind(decor_id, other.id), other.id == slot_id))
	var fans := admirers(decor_id)
	if not fans.is_empty(): box.add_child(MoonUI.heart_line("A favourite of " + MoonUI.names(Array(fans)) + ".", 17))
	if decor_id in app.state.value.owned_decor:
		var confirm := MoonUI.button("Place it here", app.arrange.bind(slot_id, decor_id), slot_id != now and app.store.writable)
		confirm.name = "ConfirmTry"
		box.add_child(confirm)
	else:
		var short: int = int(decor.price) - int(app.state.value.dust)
		var purchase := MoonUI.button("Keep it for %d Moon Dust" % int(decor.price), func() -> void:
			app.close_overlay()
			app.buy(decor_id), short <= 0 and app.store.writable)
		purchase.name = "BuyTried"
		box.add_child(purchase)
		if short > 0: box.add_child(MoonUI.label("%d more Moon Dust. Trying it costs nothing." % short, 17, Color("bfb0cc")))

# --- The light --------------------------------------------------------------

func lights() -> void:
	var box := MoonUI.card(app.content)
	box.get_parent().name = "LightsCard"
	var current: Dictionary = domain.current()
	box.add_child(MoonUI.label("The light in the burrow", 24, MoonUI.GOLD))
	var room := preview_room(app.state.value.placements, 360.0)
	box.add_child(room)
	box.add_child(MoonUI.label("%s · %s" % [current.name, current.description], 18, Color("d8cce4")))
	var grid := GridContainer.new()
	grid.name = "Atmospheres"
	grid.columns = 2
	box.add_child(grid)
	var waiting: Array = []
	for item in domain.data.atmospheres:
		var kept := domain.available(item.id)
		if not kept:
			waiting.append(item)
			continue
		var button := small(("✓ " if item.id == current.id else "") + str(item.name), "Atmosphere_" + item.id, app.choose_atmosphere.bind(item.id), app.store.writable)
		button.tooltip_text = item.description
		grid.add_child(button)
	box.add_child(small("Compare the lights", "CompareLights", preview_lights.bind(current.id)))
	undo_button(box)
	if waiting.is_empty(): return
	var hint := MoonUI.label("Still to come", 22, MoonUI.GOLD)
	hint.name = "AtmosphereHint"
	box.add_child(hint)
	for item in waiting:
		var how: String = "finish “%s” in the Moon Journal" % app.journal.project(item.project).name if item.has("project") else "finish the tale “%s”" % MoonTales.find(item.tale).name
		box.add_child(MoonUI.label("○ %s: %s." % [item.name, how], 17, Color("bfb0cc")))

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
	if not lovers.is_empty(): box.add_child(MoonUI.heart_line(MoonUI.names(Array(lovers)) + (" loves" if lovers.size() == 1 else " love") + " this light.", 17))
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
			var loved := MoonUI.heart_line("A favourite of " + MoonUI.names(Array(fans)) + ".", 17)
			loved.get_child(1).name = "NookAdmirers"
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
