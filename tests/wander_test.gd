extends SceneTree

# Wanderings: content rules, the v4 discovery record and its migration, finds
# and their rewards, and the player-facing map/place/find/Back flow.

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
	migration_checks()
	await ui_checks()
	print("WANDER: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func domain_checks() -> void:
	var catalog := MoonCatalog.new()
	var state := MoonState.new()
	var wander := MoonWandering.new(state, catalog)
	check(wander.validate(catalog).is_empty(), "Wanderings content is valid: " + str(wander.validate(catalog)))
	check(wander.data.locations.size() >= 5, "At least five authored places")
	check(wander.open("meadow") and not wander.open("ruins"), "Fresh save: only the meadow is open")
	check(not wander.visible("meadow_hollow"), "A familiar's secret waits for that familiar")
	check(not wander.investigate("ruins_window").ok, "A closed place cannot be investigated")
	var dust := int(state.value.dust)
	var sign := wander.investigate("meadow_signpost")
	check(sign.ok and int(state.value.dust) == dust + 10 and wander.open("ruins"), "The signpost gives Dust and opens the ruins before any friend")
	check(not wander.investigate("meadow_signpost").ok and int(state.value.dust) == dust + 10, "A find is given exactly once")
	var ring := wander.investigate("meadow_sporering")
	check(ring.ok and int(state.value.inventory.get("fungal_2", 0)) == 1, "Ingredients go to the pantry")
	check(wander.investigate("meadow_starglass").ok and "starglass" in state.value.wander.palettes, "A colour is kept for Keepers")
	check(not wander.visible("ruins_chart"), "A sequenced point waits for the one before it")
	check(wander.investigate("ruins_window").ok and wander.visible("ruins_chart"), "Finding the window reveals the chart")
	check(wander.investigate("ruins_chart").ok and wander.open("starfall"), "The chart opens Starfall early (two routes to a place)")
	state.value.familiars = ["button"]
	check(wander.visible("meadow_hollow") and wander.investigate("meadow_hollow").ok and "button_sweeping" in state.value.wander.notes, "Button's note is found once Button lives here")
	var store := MoonSaveStore.new(catalog, "user://test-wander-domain.json")
	check(store.valid(state.value), "A record with finds validates")
	for bad in [{"found": ["nowhere"]}, {"palettes": ["neon_void"]}, {"notes": ["made_up"]}, {"opened": ["moon"]}, {"found": ["meadow_signpost", "meadow_signpost"]}]:
		var copy: Dictionary = state.value.duplicate(true)
		for key in bad: copy.wander[key] = bad[key]
		check(not store.valid(copy), "Invalid discovery record refused: " + str(bad))
	var missing: Dictionary = state.value.duplicate(true)
	missing.erase("wander")
	check(not store.valid(missing), "A v4 save must carry its discovery record")
	# Every point is reachable once every friend lives in the burrow.
	state.value.familiars = catalog.section("familiars").map(func(f: Dictionary) -> String: return f.id)
	var all := 0
	for item in wander.data.locations: all += item.points.size()
	# Keep wandering until nothing new appears; a secret may ask for a light.
	for sweep in 8:
		for item in wander.data.locations:
			for entry in item.points:
				if wander.found(entry.id): continue
				if entry.has("after_light"): state.value["atmosphere"] = entry.after_light
				if wander.visible(entry.id): wander.investigate(entry.id)
	check(state.value.wander.found.size() == all, "Every discovery is reachable with every friend home")
	var from_finds: Array = []
	for item in wander.data.locations:
		for entry in item.points:
			if entry.reward.has("palette"): from_finds.append(entry.reward.palette)
	from_finds.sort()
	var earned: Array = state.value.wander.palettes.duplicate()
	earned.sort()
	check(earned == from_finds and from_finds.size() >= 10, "Every colour given by a find is findable (the rest come from the Moon Journal)")
	check(store.valid(state.value), "A complete record validates")

func migration_checks() -> void:
	var catalog := MoonCatalog.new()
	var path := "user://test-wander-v3.json"
	clean(path)
	# A v3-shaped document: the v4 schema minus the discovery record.
	var v3: Dictionary = MoonState.new().value
	v3.erase("wander")
	v3.erase("tales")
	v3.version = 3
	v3.familiars = ["button", "morel"]
	v3.dust = 42
	var text := JSON.stringify(v3)
	FileAccess.open(path, FileAccess.WRITE).store_string(text)
	var store := MoonSaveStore.new(catalog, path)
	var state := store.load_state()
	check(store.writable and state.value.version == MoonState.VERSION and state.value.wander == MoonWandering.empty_record(), "v3 loads into the current schema with an empty discovery record")
	check(FileAccess.get_file_as_string(path) == text, "Loading v3 does not rewrite it")
	check(state.value.familiars == ["button", "morel"] and int(state.value.dust) == 42, "Existing progress is unchanged")
	var wander := MoonWandering.new(state, catalog)
	check(wander.open("ruins") and wander.open("mosswild") and not wander.open("moonwater"), "Returning players find places matching their friends")
	wander.investigate("meadow_signpost")
	check(store.save(state), "First v4 save succeeds")
	check(FileAccess.get_file_as_string(path + ".v3-original") == text, "Exact immutable .v3-original")
	var reloaded := MoonSaveStore.new(catalog, path).load_state()
	check(reloaded.value.wander.found == ["meadow_signpost"] and reloaded.value.version == MoonState.VERSION, "Finds reload")
	# The genuine schema-1 phone save migrates straight to v4.
	clean(path)
	var original := FileAccess.get_file_as_string("res://tests/fixtures/android_complete_v1.json")
	FileAccess.open(path, FileAccess.WRITE).store_string(original)
	var v1_store := MoonSaveStore.new(catalog, path)
	var v1 := v1_store.load_state()
	check(v1_store.writable and v1.value.version == MoonState.VERSION and v1.value.wander.found.is_empty(), "Complete v1 phone save migrates directly to the current schema")
	clean(path)

func settle() -> void:
	for frame in 4:
		await process_frame

func ui_checks() -> void:
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.save_path = "user://test-wander-ui.json"
	clean(app.save_path)
	root.add_child(app)
	await settle()
	app.close_overlay()
	app.state.value.settings.reduced_motion = true
	for key in ["music", "ambience", "sfx"]: app.state.value.settings[key] = 0.0
	app.audio.apply_settings(app.state.value.settings)
	app.audio.stop_all()
	app.navigate("Wander")
	check(app.page == "Forage", "During the first-friend guide, Wander leads straight to the meadow board")
	app.state.value.tutorial = 6
	app.state.value.familiars = ["button"]
	app.navigate("Wander")
	await settle()
	check(app.page == "Wander" and app.content.find_child("Place_ruins", true, false) != null, "After the guide, Wander opens the map of places")
	check(app.content.find_child("Visit_moonwater", true, false) == null, "A closed place shows a hint, not a door")
	(app.content.find_child("Visit_meadow", true, false) as Button).pressed.emit()
	await settle()
	check(app.page == "Place" and app.content.find_child("Point_meadow_signpost", true, false) != null, "Wander here shows the painted place with glimmers")
	check(app.content.find_child("Visitor_button", true, false) != null, "Button visits the meadow")
	(app.content.find_child("Point_meadow_signpost", true, false) as Button).pressed.emit()
	await settle()
	check(is_instance_valid(app.overlay) and app.overlay.find_child("FindReward", true, false) != null, "Investigating shows the vignette and what was found")
	check("meadow_signpost" in app.state.value.wander.found and FileAccess.file_exists(app.save_path), "The find is saved")
	app.close_overlay()
	(app.content.find_child("Point_meadow_starglass", true, false) as Button).pressed.emit()
	await settle()
	app.close_overlay()
	check("starglass" in app.atelier_view.keeper_view.swatch_ids("hair_primary") and "starglass" not in app.atelier_view.keeper_view.swatch_ids("skin"), "A found colour joins the Keeper swatches")
	var before := int(app.state.value.dust)
	(app.content.find_child("Point_meadow_signpost", true, false) as Button).pressed.emit()
	await settle()
	check(is_instance_valid(app.overlay) and int(app.state.value.dust) == before, "Revisiting a find is a memory, not a second reward")
	app.close_overlay()
	app.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await settle()
	check(app.page == "Wander", "Back from a place returns to the map")
	app.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await settle()
	check(app.page == "Home", "Back from the map returns home")
	app.show_page("Forage")
	app.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await settle()
	check(app.page == "Wander", "Back from the meadow board returns to the map after the guide")
	app.state.value.wander.notes = ["button_sweeping"]
	app.show_profile("button")
	await settle()
	check(app.overlay.find_child("FamiliarNote", true, false) != null, "Found notes appear on the familiar's Grimoire page")
	app.close_overlay()
	var saved: String = app.save_path
	app.audio.stop_all()
	app.queue_free()
	await settle()
	clean(saved)
