extends SceneTree

# Sanctuary expression: shared nooks with several valid choices, atmospheres
# earned through the Moon Journal, previews that change nothing until chosen,
# moving treasures between nooks, and Undo.

var checks := 0
var failures := 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func clean(path: String) -> void:
	for suffix in ["", ".bak", ".tmp", ".v1-original", ".v2-original", ".v3-original", ".keeper-draft", ".animal-draft"]:
		DirAccess.remove_absolute(path + suffix)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	domain_checks()
	save_checks()
	await ui_checks()
	print("SANCTUARY: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func domain_checks() -> void:
	var catalog := MoonCatalog.new()
	check(catalog.validate().is_empty(), "Catalog with the new nooks is valid")
	var state := MoonState.new()
	var sanctuary := MoonSanctuary.new(state)
	var journal := MoonJournal.new(state, catalog, MoonCompanions.new(state, catalog))
	check(sanctuary.validate(journal).is_empty(), "Atmosphere content is valid: " + str(sanctuary.validate(journal)))
	var starters: Array = sanctuary.data.atmospheres.filter(func(item: Dictionary) -> bool: return not item.has("project"))
	check(starters.size() >= 3, "Several atmospheres are free from the start")
	check(sanctuary.current().id == "moonlit", "A new burrow is moonlit")
	check(sanctuary.choose("candlelit").ok and sanctuary.current().id == "candlelit", "A free atmosphere can be chosen")
	check(not sanctuary.choose("aurora").ok and sanctuary.current().id == "candlelit", "An unearned atmosphere waits, without changing anything")
	state.value.journal.done = ["naturalists_notebook"]
	check(sanctuary.available("aurora") and sanctuary.choose("aurora").ok, "Finishing its project keeps the aurora for good")
	state.value.atmosphere = "rose_dawn"
	check(sanctuary.current().id == "moonlit", "An atmosphere that is not (yet) kept falls back to moonlight")
	# Every category of treasure has at least two nooks it can go in, and
	# some nooks take several kinds of treasure.
	var shared := 0
	for slot in catalog.section("slots"):
		if slot.categories.size() > 1: shared += 1
	check(catalog.section("slots").size() >= 10 and shared >= 5, "At least ten nooks, five of them shared")
	for decor in catalog.section("decorations"):
		var homes := catalog.section("slots").filter(func(slot: Dictionary) -> bool: return decor.category in slot.categories)
		check(homes.size() >= 2 or decor.category in ["wall", "rug"], "%s has a choice of nooks" % decor.name)
	# Moving a treasure between nooks.
	var progression := MoonProgression.new(state, catalog)
	state.value.owned_decor = ["crystal_ball", "cozy_lantern"]
	check(progression.place("shelf", "crystal_ball").ok, "The crystal ball goes on the shelf")
	check(not progression.place("sill_right", "crystal_ball").ok, "Placing it twice is refused without a move")
	check(progression.place("sill_right", "crystal_ball", true).ok and state.value.placements == {"sill_right": "crystal_ball"}, "A move takes it from the shelf to the sill")
	check(not progression.place("rug", "crystal_ball", true).ok, "A move still respects what the nook suits")
	var finish_state := MoonState.new()
	finish_state.value.familiars = catalog.section("familiars").map(func(f: Dictionary) -> String: return f.id)
	finish_state.value.wander.notes = ["a", "b", "c", "d"]
	var finishing := MoonJournal.new(finish_state, catalog, MoonCompanions.new(finish_state, catalog))
	var done := finishing.finish("delighted_household")
	check(done.ok and " ".join(done.rewards).contains("Rose dawn"), "Finishing a project names the atmosphere it brings")

func save_checks() -> void:
	var catalog := MoonCatalog.new()
	var path := "user://test-sanctuary.json"
	clean(path)
	var store := MoonSaveStore.new(catalog, path)
	var state := store.load_state()
	check(state.value.atmosphere == "moonlit", "A new save is moonlit")
	state.value.atmosphere = "deep_night"
	state.value.owned_decor = ["crystal_ball"]
	state.value.placements = {"sill_left": "crystal_ball"}
	check(store.save(state), "An atmosphere and a sill placement save")
	var reloaded := MoonSaveStore.new(catalog, path).load_state()
	check(reloaded.value.atmosphere == "deep_night" and reloaded.value.placements == {"sill_left": "crystal_ball"}, "They reload")
	for bad in ["neon", 3, null]:
		var copy: Dictionary = state.value.duplicate(true)
		copy.atmosphere = bad
		check(not store.valid(copy), "Invalid atmosphere refused: " + str(bad))
	var wrong: Dictionary = state.value.duplicate(true)
	wrong.placements = {"curtain_hook": "crystal_ball"}
	check(not store.valid(wrong), "A treasure in a nook that does not suit it is refused")
	var early: Dictionary = state.value.duplicate(true)
	early.erase("atmosphere")
	check(store.valid(early), "An early v4 document without an atmosphere is valid")
	FileAccess.open(path, FileAccess.WRITE).store_string(JSON.stringify(early))
	check(MoonSaveStore.new(catalog, path).load_state().value.atmosphere == "moonlit", "Loading it starts moonlit")
	clean(path)

func settle() -> void:
	for frame in 4:
		await process_frame

func ui_checks() -> void:
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.save_path = "user://test-sanctuary-ui.json"
	clean(app.save_path)
	root.add_child(app)
	await settle()
	app.close_overlay()
	app.state.value.settings.reduced_motion = true
	for key in ["music", "ambience", "sfx"]: app.state.value.settings[key] = 0.0
	app.audio.apply_settings(app.state.value.settings)
	app.audio.stop_all()
	app.state.value.tutorial = 6
	app.state.value.familiars = ["button", "hex"]
	app.state.value.owned_decor = ["crystal_ball", "spellbook_stack", "cozy_lantern"]
	app.state.value.placements = {"shelf": "crystal_ball"}
	app.show_page("Decor", true)
	await settle()
	check(app.content.find_child("ArrangeRoom", true, false) != null, "Decor opens with Arrange your room")
	check(app.content.find_child("Nook_sill_left", true, false) != null and app.content.find_child("UndoPlacement", true, false) == null, "Every nook is listed; no Undo before a change")
	(app.content.find_child("Nook_sill_right", true, false) as Button).pressed.emit()
	await settle()
	check(app.overlay.find_child("NookDialog", true, false) != null and app.overlay.find_child("PreviewRoom", true, false) != null, "A nook opens with a preview of the room")
	check(app.overlay.find_child("Choose_crystal_ball", true, false) != null and app.overlay.find_child("Choose_cozy_lantern", true, false) != null, "Every treasure you keep that suits it is offered")
	check(app.overlay.find_child("Choose_spellbook_stack", true, false) != null and (app.overlay.find_child("ConfirmNook", true, false) as Button).disabled, "Nothing to confirm before trying something")
	(app.overlay.find_child("Choose_crystal_ball", true, false) as Button).pressed.emit()
	await settle()
	var preview: Node = app.overlay.find_child("PreviewRoom", true, false)
	check((app.overlay.find_child("NookShowing", true, false) as Label).text.contains("Crystal Ball") and preview.find_child("Preview_crystal_ball", true, false) != null, "Trying a treasure shows it in the preview")
	check((app.overlay.find_child("Choose_crystal_ball", true, false) as Button).text.contains("moves from"), "It says it would move from the shelf")
	check(app.state.value.placements == {"shelf": "crystal_ball"}, "Trying changes nothing in the real room")
	app.close_overlay()
	check(app.state.value.placements == {"shelf": "crystal_ball"}, "Keeping it as it is changes nothing")
	(app.content.find_child("Nook_sill_right", true, false) as Button).pressed.emit()
	await settle()
	(app.overlay.find_child("Choose_crystal_ball", true, false) as Button).pressed.emit()
	await settle()
	(app.overlay.find_child("ConfirmNook", true, false) as Button).pressed.emit()
	await settle()
	check(app.state.value.placements == {"sill_right": "crystal_ball"} and not is_instance_valid(app.overlay), "Place it here moves the crystal ball to the sill")
	check(MoonSaveStore.new(app.catalog, app.save_path).load_state().value.placements == {"sill_right": "crystal_ball"}, "The move is saved")
	var undo := app.content.find_child("UndoPlacement", true, false) as Button
	check(undo != null, "Undo appears after a change")
	undo.pressed.emit()
	await settle()
	check(app.state.value.placements == {"shelf": "crystal_ball"} and MoonSaveStore.new(app.catalog, app.save_path).load_state().value.placements == {"shelf": "crystal_ball"}, "Undo puts it back, and saves")
	check(app.content.find_child("UndoPlacement", true, false) == null, "Nothing left to undo")
	# Atmospheres, in their own part of the page.
	(app.content.find_child("Section_lights", true, false) as Button).pressed.emit()
	await settle()
	check(app.content.find_child("Atmosphere_aurora", true, false) == null and app.content.find_child("AtmosphereHint", true, false) != null, "Unearned lights are shown, marked, and explained")
	(app.content.find_child("Atmosphere_candlelit", true, false) as Button).pressed.emit()
	await settle()
	check(app.state.value.atmosphere == "candlelit" and (app.content.find_child("Atmosphere_candlelit", true, false) as Button).text.begins_with("✓"), "Choosing candlelight takes effect and is marked")
	app.show_page("Home", true)
	await settle()
	var room := app.content.find_child("Room", true, false) as Control
	var tint := Color(app.sanctuary.atmosphere("candlelit").light)
	var environment := room.get_child(0) as CanvasItem
	check(environment.modulate.is_equal_approx(Color(tint.r, tint.g, tint.b, 1.0)) and room.find_child("AtmosphereGlow", false, false) != null, "The room is candlelit, with a soft glow")
	var glow := room.find_child("AtmosphereGlow", false, false) as Control
	var painting := minf(room.size.x / 540.0, room.size.y / 600.0) * Vector2(540, 600)
	check(glow.size.is_equal_approx(painting) and glow.position.is_equal_approx((room.size - painting) * 0.5), "The glow covers the painting only, not the margins beside it (device finding)")
	check(MoonSaveStore.new(app.catalog, app.save_path).load_state().value.atmosphere == "candlelit", "The atmosphere is saved")
	var saved: String = app.save_path
	app.audio.stop_all()
	app.queue_free()
	await settle()
	clean(saved)
