extends SceneTree

var app: Control
var checks := 0
var failures := 0
var captures := 0
var capture_base := "res://test-results"

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: ",message)

func settle() -> void:
	for frame in 6:
		await process_frame

func reset() -> void:
	app.state.value = MoonState.new().value
	app.state.value.tutorial = 6
	app.state.value.settings.reduced_motion = true
	app.state.value.settings.music = 0.0
	app.state.value.settings.ambience = 0.0
	app.state.value.settings.sfx = 0.0
	app.state.value.familiars = ["button"]
	app.audio.apply_settings(app.state.value.settings)

func fill_pantry(recipe_id: String) -> void:
	var recipe: Dictionary = app.catalog.find_entry("recipes",recipe_id)
	for id in recipe.requirements:
		app.state.value.inventory[id] = int(recipe.requirements[id])

func visible(target: Control) -> bool:
	return target != null and target.is_visible_in_tree() and app.scroll.get_global_rect().grow(1).encloses(target.get_global_rect())

func capture(id: String, dimensions: Vector2i) -> void:
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	var picture := root.get_texture().get_image()
	check(picture.get_size() == dimensions,"capture fills actual window")
	picture.save_png(capture_base.path_join("Guidance-%s-%dx%d.png" % [id,dimensions.x,dimensions.y]))
	captures += 1

func run() -> void:
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = "user://test-guidance.json"
	for suffix in ["", ".bak", ".tmp"]:
		DirAccess.remove_absolute(app.save_path+suffix)
	root.add_child(app)
	await process_frame
	app.close_overlay()
	if not FileAccess.file_exists("res://tests/test_runner.gd"):
		capture_base = "user://test-guidance-captures"
	DirAccess.make_dir_recursive_absolute(capture_base)
	FileAccess.open(capture_base.path_join(".gdignore"),FileAccess.WRITE).close()
	reset()
	app.state.value.familiars = []
	check(app.next_familiar().id == "button","fresh keeper starts with Button's offering")
	app.follow_wish()
	check(app.page == "Forage","missing ingredients lead to Forage")
	reset()
	app.state.value.offerings = {"eclipse_charm":1,"clover_biscuit":1}
	check(app.next_familiar().id == "morel","ignore locked and already-discovered prepared visitors")
	app.state.value.offerings = {"ember_truffle":1,"dreamcap_tea":1}
	check(app.next_familiar().id == "morel","prepared ties keep stable catalogue order")
	reset()
	fill_pantry("ember_truffle")
	check(app.next_familiar().id == "cinder","pantry-ready later visitor takes priority over missing earlier recipe")
	fill_pantry("dreamcap_tea")
	app.state.value.offerings = {"ember_truffle":1}
	check(app.next_familiar().id == "cinder","prepared offering takes priority over another ready-to-brew recipe")
	var saved: Dictionary = app.state.value.duplicate(true)
	check(app.store.save(app.state),"guidance fixture saves through real store")
	app.state.value = MoonState.new().value
	app.state.value = app.store.load_state().value
	check(app.state.value == JSON.parse_string(JSON.stringify(saved)) and app.next_familiar().id == "cinder","restored state derives same actionable wish without new save fields")
	for dimensions in [Vector2i(540,960),Vector2i(360,640),Vector2i(432,960),Vector2i(600,800)]:
		root.size = dimensions
		for phase in ["brew","altar"]:
			reset()
			if phase == "brew": fill_pantry("ember_truffle")
			else:
				fill_pantry("dreamcap_tea")
				app.state.value.offerings = {"ember_truffle":1}
			var before: Dictionary = app.state.value.duplicate(true)
			app.show_page("Home")
			await settle()
			var action := app.content.find_child("WishAction",true,false) as Button
			check(action != null and action.text == ("Visit the cauldron" if phase == "brew" else "Visit the altar"),"Home action matches live readiness")
			app.scroll.ensure_control_visible(action)
			await settle()
			check(visible(action),"Home wish action can be reached without clipping")
			await capture(phase+"-home",dimensions)
			action.pressed.emit()
			await settle()
			check(app.page == "Craft","actual wish button opens Craft")
			var card := app.content.find_child("Recipe_ember_truffle",true,false) as Control
			var target := card.find_child("BrewAction" if phase == "brew" else "OfferingPreview",true,false) as Control
			check(visible(target),"matching brew/altar action is brought fully into view")
			check(app.effects.get_child_count() == 0,"navigation does not falsely play a crafting reward")
			check(app.state.value == before,"guidance navigation never consumes, crafts or summons")
			await capture(phase+"-craft",dimensions)
			app.show_page("Forage")
			await settle()
			var wish := app.content.find_child("PantryWish",true,false) as Label
			check(wish != null and "Ember Truffle" in wish.text and ("Ready to brew" in wish.text if phase == "brew" else "is prepared" in wish.text),"Forage reminder agrees with Home and offering state")
			var last_tile := app.content.find_child("Tile29",true,false) as Control
			check(visible(last_tile),"ready reminders preserve all thirty visible tiles")
			await capture(phase+"-forage",dimensions)
	# Simulate a state change after Home built its button, then rapid navigation.
	reset()
	fill_pantry("ember_truffle")
	app.show_page("Home")
	await settle()
	app.state.value.inventory.clear()
	app.follow_wish()
	check(app.page == "Forage","wish action re-reads changed live state")
	reset()
	app.state.value.offerings = {"ember_truffle":1}
	app.follow_wish()
	app.show_page("Grimoire")
	await settle()
	check(app.page == "Grimoire" and app.scroll.scroll_vertical == 0,"stale Craft focus cannot follow a later navigation")
	for familiar in app.catalog.section("familiars"):
		if familiar.id not in app.state.value.familiars: app.state.value.familiars.append(familiar.id)
	app.show_page("Home")
	await settle()
	check(app.next_familiar().is_empty() and app.content.find_child("WishAction",true,false) == null,"complete collection has no stale discovery wish")
	print("GUIDANCE REVIEW: %d checks; %d failures; %d readiness views; state restoration, live routing and cancellation" % [checks,failures,captures])
	app.audio.stop_all()
	await create_timer(0.12).timeout
	app.queue_free()
	await process_frame
	quit(1 if failures else 0)
