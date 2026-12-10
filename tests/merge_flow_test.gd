extends SceneTree

# Merge quality of life and the first session: Tidy, Pair up, wish and
# partner highlights, recipe routes, and a first creative choice in minute
# one. Nothing here spends, skips or times anything.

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
	await ui_checks()
	await first_session_checks()
	print("MERGE FLOW: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func board(ids: Array) -> Array:
	var result := ids.duplicate()
	while result.size() < 30: result.append("")
	return result

func domain_checks() -> void:
	var catalog := MoonCatalog.new()
	var state := MoonState.new()
	var foraging := MoonForaging.new(state, catalog)
	state.value.board = board(["", "mineral_1", "botanical_1", "", "botanical_2", "mineral_1", "botanical_1", "botanical_1"])
	var dust := int(state.value.dust)
	var inventory: Dictionary = state.value.inventory.duplicate()
	check(foraging.tidy().ok, "Tidy sorts the basket")
	check(state.value.board.slice(0, 6) == ["botanical_2", "botanical_1", "botanical_1", "botanical_1", "mineral_1", "mineral_1"] and state.value.board.slice(6).all(func(id: String) -> bool: return id.is_empty()), "Like ingredients side by side, highest tier first, spaces at the end")
	check(not foraging.tidy().ok, "A tidy basket says so")
	var paired := foraging.pair_up()
	var after: Array = state.value.board.filter(func(id: String) -> bool: return not id.is_empty())
	after.sort()
	check(paired.ok and paired.pairs == 2, "Two pairs merge: three sprouts make one pair, two crystals make another")
	check(after == ["botanical_1", "botanical_2", "botanical_2", "mineral_2"], "One pass only: a new Moonleaf does not merge again: " + str(after))
	check(int(state.value.dust) == dust and state.value.inventory == inventory, "Nothing is spent or stored")
	state.value.board = board(["botanical_1", "fungal_1", "mineral_1", "botanical_4", "botanical_4"])
	check(not foraging.pair_up().ok, "Top-tier pairs and singles are left alone")
	state.value.board = board([])
	for i in 30: state.value.board[i] = "fungal_1" if i % 2 == 0 else "mineral_1"
	var full := foraging.forage("botanical")
	check(not full.ok and full.message.contains("Pair up"), "A full basket suggests Pair up")
	check(foraging.pair_up().ok and state.value.board.count("") == 14, "Pair up frees nearly half a full basket (fifteen of each: seven pairs each)")
	var wanted := foraging.wanted({"botanical_3": 1, "fungal_2": 1})
	check("botanical_3" in wanted and "botanical_2" in wanted and "botanical_1" in wanted and "fungal_1" in wanted and "mineral_1" not in wanted, "A wish wants its ingredients and every tier that makes them")
	state.value.inventory["fungal_2"] = 1
	check("fungal_1" not in foraging.wanted({"fungal_2": 1}), "Ingredients already in the pantry are not wanted again")

func settle() -> void:
	for frame in 4:
		await process_frame

func fresh_app(path: String) -> Control:
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.save_path = path
	clean(path)
	root.add_child(app)
	await settle()
	app.state.value.settings.reduced_motion = true
	for key in ["music", "ambience", "sfx"]: app.state.value.settings[key] = 0.0
	app.audio.apply_settings(app.state.value.settings)
	app.audio.stop_all()
	return app

func close(app: Control) -> void:
	var saved: String = app.save_path
	app.audio.stop_all()
	app.queue_free()
	await settle()
	clean(saved)

func ui_checks() -> void:
	var app := await fresh_app("user://test-merge-ui.json")
	app.close_overlay()
	app.state.value.tutorial = 6
	app.state.value.familiars = ["button"]
	app.state.value.board = board(["botanical_1", "fungal_1", "botanical_1", "mineral_1", "fungal_1"])
	app.show_page("Forage", true)
	await settle()
	var wish: Dictionary = app.catalog.find_entry("recipes", app.next_familiar().offering)
	var wanted: Array = app.foraging.wanted(wish.requirements)
	var marked := 0
	for i in 5:
		var tile: Node = app.content.find_child("Tile%d" % i, true, false)
		if tile.find_child("WishMark", false, false) != null:
			marked += 1
			check(app.state.value.board[i] in wanted, "Only wanted tiles carry ✦")
	check(marked > 0, "Tiles the wish can use carry ✦")
	app.tile_pressed(0)
	await settle()
	check(app.content.find_child("Tile2", true, false).has_meta("merge_partner") and not app.content.find_child("Tile1", true, false).has_meta("merge_partner"), "Selecting a sprout edges its merge partner in gold")
	var chosen := (app.content.find_child("Tile0", true, false) as Button).get_theme_stylebox("normal") as StyleBoxFlat
	var partner := (app.content.find_child("Tile2", true, false) as Button).get_theme_stylebox("normal") as StyleBoxFlat
	check(chosen.bg_color != partner.bg_color and chosen.border_color != partner.border_color, "The selected tile looks different from its partners (device finding)")
	app.tile_pressed(0)
	(app.action_bar.find_child("PairUp", true, false) as Button).pressed.emit()
	await settle()
	check(app.state.value.board.count("botanical_2") == 1 and app.state.value.board.count("fungal_2") == 1, "Pair up merges both pairs on the board")
	(app.action_bar.find_child("TidyBoard", true, false) as Button).pressed.emit()
	await settle()
	check(app.state.value.board[0] != "" and app.state.value.board.find("") == 3, "Tidy gathers everything to the front")
	check(MoonSaveStore.new(app.catalog, app.save_path).load_state().value.board == app.state.value.board, "The tidied board is saved")
	app.state.value.familiars = ["button", "cinder"]
	app.state.value.inventory = {}
	# Button's shared-treat story already told: the biscuit calls nobody now.
	app.state.value.wander.notes.append("button_biscuit")
	app.show_page("Craft", true)
	await settle()
	var route := app.content.find_child("Route_fungal_2", true, false) as Label
	check(route != null and route.text.contains("Merge two") and route.text.contains("Mushrooms"), "A missing ingredient says how to make it: " + (route.text if route else "none"))
	var gather := app.content.find_child("GatherFor_dreamcap_tea", true, false) as Button
	check(gather != null, "A recipe you cannot brew yet offers Gather on the board")
	var biscuit: Node = app.content.find_child("Recipe_clover_biscuit", true, false)
	check(biscuit.find_child("GatherFor_clover_biscuit", true, false) == null and biscuit.find_child("Route_*", true, false) == null, "No route or Gather for an offering whose friend is already home (device finding)")
	check(route != null and route.text.contains("Sporecaps"), "Route names the plural: " + (route.text if route else "none"))
	gather.pressed.emit()
	await settle()
	check(app.page == "Forage" and app.trail == "fungal", "Gather opens the board on the right trail")
	await close(app)

func first_session_checks() -> void:
	var app := await fresh_app("user://test-first-session.json")
	check(int(app.state.value.tutorial) == 0 and is_instance_valid(app.overlay), "A new game opens on the intro")
	app.begin_tutorial()
	await settle()
	check(app.overlay.find_child("FirstKeeper", true, false) != null, "Then a first creative choice: who keeps this island?")
	var choices: Array = app.overlay.find_children("FirstLook_*", "Button", true, false)
	check(choices.size() >= 4, "Several first looks, each with a portrait")
	(app.overlay.find_child("FirstLook_celestial", true, false) as Button).pressed.emit()
	await settle()
	var keepers: Array = app.state.value.atelier.keeper_designs
	check(keepers.size() == 1 and keepers[0].appearance.parts.clothing == "celestial_drape", "The chosen look becomes the first Keeper")
	check(app.state.value.atelier.portrait_displays.values().has(keepers[0].id), "Their portrait hangs at home")
	check(app.page == "Home" and not is_instance_valid(app.overlay), "Then home, where the portrait hangs, not a manual")
	var wish: Node = app.content.find_child("SmallWish", true, false)
	check(wish != null and wish.find_child("WishAction", true, false) != null, "The small wish says what is at the door and leads on")
	await close(app)
	# A finger on the portrait itself, not on the name beneath it.
	var touched := await fresh_app("user://test-first-picture.json")
	touched.begin_tutorial()
	await settle()
	var portrait := touched.overlay.find_child("FirstPicture_moss_wanderer", true, false) as Control
	check(portrait != null and portrait.size.y >= 250.0, "Each first look's portrait is as large as it was")
	for down in [true, false]:
		var touch := InputEventMouseButton.new()
		touch.button_index = MOUSE_BUTTON_LEFT
		touch.pressed = down
		touch.position = portrait.get_global_transform_with_canvas() * (portrait.size / 2.0)
		touch.global_position = touch.position
		root.push_input(touch, true)
		await process_frame
	await settle()
	var chosen: Array = touched.state.value.atelier.keeper_designs
	check(chosen.size() == 1 and chosen[0].appearance.parts.clothing == "mosswild_collar" and touched.page == "Home", "A tap on a portrait chooses that look, once")
	await close(touched)
	var later := await fresh_app("user://test-first-later.json")
	later.begin_tutorial()
	await settle()
	(later.overlay.find_child("DialogAction", true, false) as Button).pressed.emit()
	await settle()
	check(later.state.value.atelier.keeper_designs.is_empty() and later.page == "Home" and not is_instance_valid(later.overlay) and int(later.state.value.tutorial) == 1, "Decide later goes home too; the guided loop has begun")
	await close(later)
