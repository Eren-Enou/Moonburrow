class_name MoonAtelierView
extends RefCounted

var app: Control
var domain: MoonAtelier
var draft: MoonAtelierDraft
var tab := "Shape"
var recovery_offered := false
var actor: MoonLayeredActor
var write_timer: Timer
var keeper_view: MoonKeeperView
# The Atelier opens on the primary Keeper Sketchbook; familiar designs are a
# companion section with their own unchanged library and draft.
var section := "keepers"

func _init(host: Control, rules: MoonAtelier) -> void:
	app = host
	domain = rules
	draft = MoonAtelierDraft.new(domain, app.save_path + ".atelier-draft")
	write_timer = Timer.new()
	write_timer.one_shot = true
	write_timer.wait_time = 0.45
	write_timer.timeout.connect(flush)
	app.add_child(write_timer)
	keeper_view = MoonKeeperView.new(host, rules)

func flush() -> void:
	write_timer.stop()
	keeper_view.flush()
	if not draft.flush(): app.toast.text = "Your sketch recovery copy could not be saved. Keep the editor open or save your character."

func editing() -> bool:
	return not draft.value.is_empty() or keeper_view.editing()

func render() -> void:
	if not recovery_offered:
		recovery_offered = true
		if keeper_view.offer_recovery(): pass
		elif FileAccess.file_exists(draft.path):
			var valid := draft.recover()
			var box: VBoxContainer = app.dialog("A sketch was left open", "Keep it for later", defer_recovery)
			box.add_child(MoonUI.label("Resume your unfinished character. Your saved designs and materials have not changed." if valid else "This sketch no longer matches the current library. Your saved characters are safe; you may discard this recovery copy."))
			if valid: box.add_child(button("Resume sketch", "ResumeSketch", refresh))
			box.add_child(button("Discard sketch", "DiscardSketch", discard_recovery))
	if keeper_view.editing(): keeper_view.editor()
	elif not draft.value.is_empty(): editor()
	elif section == "familiars": library()
	else: hub()

func hub() -> void:
	app.heading("Keeper’s Atelier", "Your sketchbook of original characters.")
	keeper_view.library(app.content)
	var familiars := MoonUI.card(app.content)
	familiars.get_parent().name = "FamiliarDesignsCard"
	familiars.add_child(MoonUI.label("Familiar designs", 26, MoonUI.GOLD))
	familiars.add_child(MoonUI.label("Dress and recolour little animal companions. Your original familiars keep their own stories.", 18))
	familiars.add_child(button("Open familiar designs", "OpenFamiliarDesigns", show_section.bind("familiars")))
	project_card(app.content)

func show_section(key: String) -> void:
	section = key
	app.show_page("Atelier")

func button(text: String, node_name: String, action: Callable, enabled: bool = true) -> Button:
	var result := MoonUI.button(text, action, enabled)
	result.name = node_name
	return result

func refresh() -> void:
	app.close_overlay()
	app.show_page("Atelier", true)

func discard_recovery() -> void:
	draft.discard()
	refresh()

func defer_recovery() -> void:
	# Keep the recovery file, but do not present it as an active editing session.
	draft.value = {}
	recovery_offered = false
	app.close_overlay()
	app.show_page("Home")

func library() -> void:
	app.heading("Familiar designs", "Little animal companions, made your own.")
	app.content.add_child(button("Back to your Keeper sketchbook", "BackToSketchbook", show_section.bind("keepers")))
	app.content.add_child(button("Create a character", "CreateCharacter", open_design.bind("")))
	if domain.state.value.atelier.designs.is_empty():
		app.content.add_child(MoonUI.label("Choose a silhouette, mix a coat and dress a new companion. Your original familiars keep their own stories."))
	for design in domain.state.value.atelier.designs:
		var card := MoonUI.card(app.content)
		card.name = "Design_" + design.id
		var preview := MoonLayeredActor.new()
		preview.custom_minimum_size.y = 180
		card.add_child(preview)
		preview.set_appearance(design.appearance)
		card.add_child(MoonUI.label(title(design), 26, MoonUI.GOLD))
		card.add_child(button("Edit", "Edit_" + design.id, open_design.bind(design.id)))
		var row := HBoxContainer.new()
		card.add_child(row)
		row.add_child(button("Duplicate", "Duplicate_" + design.id, duplicate_design.bind(design.id)))
		row.add_child(button("Display", "Display_" + design.id, display_picker.bind(design.id)))
		card.add_child(button("Remove sketch…", "Delete_" + design.id, confirm_delete.bind(design.id)))
	project_card(app.content)

func title(design: Dictionary) -> String:
	return design.name if not str(design.name).is_empty() else "Untitled companion"

func open_design(id: String) -> void:
	draft.open(id)
	tab = "Shape"
	flush()
	app.show_page("Atelier")

func editor() -> void:
	app.heading("A little soul in ink", "Mix a coat. Dress a companion.")
	actor = MoonLayeredActor.new()
	actor.name = "AtelierPreview"
	actor.custom_minimum_size.y = 210
	app.content.add_child(actor)
	actor.set_appearance(draft.value.appearance)
	var field := LineEdit.new()
	field.name = "CharacterName"
	field.placeholder_text = "A name, if you like"
	field.max_length = 40
	field.text = draft.value.name
	field.custom_minimum_size.y = 66
	field.add_theme_font_size_override("font_size", 25)
	field.text_changed.connect(func(text: String) -> void:
		draft.value.name = text
		write_timer.start())
	field.text_submitted.connect(func(_text: String) -> void:
		field.release_focus()
		DisplayServer.virtual_keyboard_hide()
		flush())
	app.content.add_child(field)
	var tabs := GridContainer.new()
	tabs.columns = 2
	app.content.add_child(tabs)
	for key in ["Shape", "Coat", "Eyes", "Accessories"]:
		tabs.add_child(button(("• " if tab == key else "") + key, "Category" + key, category.bind(key)))
	var appearance: Dictionary = draft.value.appearance
	match tab:
		"Shape":
			for base in domain.registry.data.bases:
				app.content.add_child(button(("✓ " if appearance.base == base.id else "") + base.name, "Base_" + base.id, choose.bind("base", base.id)))
		"Coat":
			var patterns := HBoxContainer.new()
			app.content.add_child(patterns)
			for pattern in ["solid", "split"]:
				patterns.add_child(button(("✓ " if appearance.pattern == pattern else "") + pattern.capitalize(), "Pattern_" + pattern, choose.bind("pattern", pattern)))
			for channel in ["primary", "secondary"]:
				app.content.add_child(MoonUI.label(channel.capitalize() + " colour", 22, MoonUI.GOLD))
				var colors := GridContainer.new()
				colors.columns = 2
				app.content.add_child(colors)
				for palette in domain.registry.data.palettes:
					var selected: bool = JSON.stringify(appearance[channel]) == JSON.stringify(palette.rgba)
					var swatch := button(("✓ " if selected else "") + palette.name, channel + "_" + palette.id, choose.bind(channel, palette.rgba))
					var chip := ColorRect.new()
					chip.color = Color(palette.rgba[0], palette.rgba[1], palette.rgba[2])
					chip.position = Vector2(12, 27)
					chip.size = Vector2(18, 18)
					chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
					swatch.add_child(chip)
					colors.add_child(swatch)
		"Eyes":
			for eyes in domain.registry.data.eyes:
				app.content.add_child(button(("✓ " if appearance.eyes == eyes.id else "") + eyes.name, "Eyes_" + eyes.id, choose.bind("eyes", eyes.id)))
		"Accessories":
			for slot in ["head", "eyes", "neck"]:
				app.content.add_child(MoonUI.label(slot.capitalize(), 24, MoonUI.GOLD))
				app.content.add_child(button("Remove " + slot + " piece", "Remove_" + slot, choose_part.bind(slot, "")))
				for part in domain.registry.data.parts:
					if part.slot != slot: continue
					var owned := domain.registry.owned(part.id, domain.state.value.atelier.unlocked)
					app.content.add_child(button(("✓ " if appearance.parts.get(slot) == part.id else "") + part.name + ("" if owned else " · preview"), "Part_" + part.id, choose_part.bind(slot, part.id)))
					if not owned: app.content.add_child(MoonUI.label("Craft once in the Atelier projects to keep it for every character.", 17))
	var row := HBoxContainer.new()
	app.action_bar.add_child(row)
	row.add_child(button("Undo", "AtelierUndo", undo, not draft.history.is_empty()))
	row.add_child(button("Reset", "AtelierReset", reset_appearance))
	var save_row := HBoxContainer.new()
	app.action_bar.add_child(save_row)
	var owned := domain.registry.valid_appearance(appearance, domain.state.value.atelier.unlocked)
	save_row.add_child(button("Save character", "SaveCharacter", save, owned and app.store.writable))
	save_row.add_child(button("Cancel", "CancelCharacter", request_leave.bind("Atelier")))
	if not owned: app.content.add_child(MoonUI.label("This preview includes a locked piece. Craft it or remove it before saving.", 20, MoonUI.GOLD))

func category(key: String) -> void:
	tab = key
	app.show_page("Atelier", true)

func choose(key: String, value: Variant) -> void:
	var appearance: Dictionary = draft.value.appearance.duplicate(true)
	appearance[key] = value.duplicate(true) if value is Array else value
	draft.change(appearance)
	flush()
	refresh()

func choose_part(slot: String, id: String) -> void:
	var appearance: Dictionary = draft.value.appearance.duplicate(true)
	if id.is_empty(): appearance.parts.erase(slot)
	else: appearance.parts[slot] = id
	draft.change(appearance)
	flush()
	refresh()

func undo() -> void:
	draft.undo()
	flush()
	refresh()

func reset_appearance() -> void:
	draft.change(domain.registry.default_appearance())
	flush()
	refresh()

func feedback(result: Dictionary) -> bool:
	app.status = result.message
	if result.ok: app.audio.play_cue("tap")
	else: app.show_message("A note from the Atelier", result.message)
	return result.ok

func save(destination: String = "Atelier") -> void:
	var result := domain.save_design(draft.value.id, draft.value.name, draft.value.appearance)
	if feedback(result):
		draft.discard()
		app.close_overlay()
		app.show_page(destination)

func request_leave(destination: String) -> void:
	if keeper_view.editing():
		keeper_view.request_leave(destination)
		return
	flush()
	if not draft.dirty():
		leave(destination)
		return
	var box: VBoxContainer = app.dialog("Keep this little soul?", "Keep editing")
	box.add_child(MoonUI.label("Your last saved character has not changed."))
	box.add_child(button("Save and leave", "SaveAndLeave", save.bind(destination), domain.registry.valid_appearance(draft.value.appearance, domain.state.value.atelier.unlocked) and app.store.writable))
	box.add_child(button("Discard these edits", "DiscardEdits", leave.bind(destination)))

func leave(destination: String) -> void:
	draft.discard()
	app.close_overlay()
	app.show_page(destination)

func duplicate_design(id: String) -> void:
	if feedback(domain.duplicate_design(id)): refresh()

func confirm_delete(id: String) -> void:
	var box: VBoxContainer = app.dialog("Remove this sketch?", "Keep character")
	box.add_child(MoonUI.label("This removes " + title(domain.design(id)) + " and clears its linked room spots. Your other characters, unlocked pieces and original familiar collection stay yours."))
	box.add_child(button("Remove character", "ConfirmDeleteCharacter", delete_design.bind(id)))

func delete_design(id: String) -> void:
	if feedback(domain.delete_design(id)): refresh()

func display_picker(id: String) -> void:
	var box: VBoxContainer = app.dialog("Choose a guest spot")
	box.add_child(MoonUI.label("Choose which room spot this character occupies. You can restore the original guest at any time; collection ownership is retained."))
	var index := 0
	for familiar in app.catalog.section("familiars"):
		index += 1
		var caption: String = familiar.name if familiar.id in domain.state.value.familiars else "Guest spot %d" % index
		box.add_child(button(caption, "Guest_" + familiar.id, set_display.bind(id, familiar.id)))
		if domain.state.value.atelier.displays.has(familiar.id): box.add_child(button("Restore " + caption, "Restore_" + familiar.id, set_display.bind("", familiar.id)))

func set_display(id: String, anchor: String) -> void:
	if feedback(domain.display(id, anchor)):
		app.close_overlay()
		app.show_page("Home")

func project_card(parent: Node) -> void:
	var card := MoonUI.card(parent)
	card.name = "AtelierProjects"
	card.add_child(MoonUI.label("A keepsake to make", 26, MoonUI.GOLD))
	for part in domain.registry.data.parts:
		if part.starter: continue
		var owned := domain.registry.owned(part.id, domain.state.value.atelier.unlocked)
		card.add_child(MoonUI.label(part.name + (" · yours to reuse" if owned else ""), 22))
		var keeper_names: Array = []
		for keeper_part in domain.keepers.data.parts:
			if keeper_part.entitlement == part.id: keeper_names.append(keeper_part.name)
		if not keeper_names.is_empty(): card.add_child(MoonUI.label("Made once, worn by every Keeper and familiar you create.", 18))
		if owned: continue
		for id in part.requirements:
			card.add_child(MoonUI.label("%s: %d / %d in pantry" % [app.catalog.ingredient(id).name, domain.state.value.inventory.get(id, 0), part.requirements[id]], 18))
		if domain.state.value.familiars.size() < int(part.unlock_familiars): card.add_child(MoonUI.label("Welcome your first familiar to learn this keepsake.", 18))
		card.add_child(button("Craft " + part.name, "CraftPart_" + part.id, craft.bind(part.id), app.store.writable))
		var pinned: bool = domain.state.value.atelier.project == part.id
		card.add_child(button("Unpin project" if pinned else "Pin project", "PinPart_" + part.id, pin.bind("" if pinned else part.id)))
	card.add_child(button("Gather ingredients", "ProjectForage", app.show_page.bind("Forage")))

func craft(id: String) -> void:
	if feedback(domain.craft(id)): app.show_page(app.page, true)

func pin(id: String) -> void:
	if feedback(domain.pin(id)): app.show_page(app.page, true)
