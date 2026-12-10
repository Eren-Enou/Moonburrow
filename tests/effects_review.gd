extends SceneTree

var checks := 0
var failures := 0
var app: Control
var events: Array[Dictionary] = []

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		printerr("FAIL: ", message)
		failures += 1

func settle(frames: int = 5) -> void:
	for frame in frames: await process_frame

func count(kind: String) -> int:
	var result := 0
	for event in events:
		if event.kind == kind: result += 1
	return result

func last_origin(kind: String) -> Vector2:
	for i in range(events.size()-1,-1,-1):
		if events[i].kind == kind: return events[i].origin
	return Vector2(-999,-999)

func save_matches() -> bool:
	return app.store.read_file(app.save_path) == JSON.parse_string(JSON.stringify(app.state.value))

func fixture(reduced: bool = false) -> void:
	app.close_overlay()
	app.state.value = MoonState.new().value
	app.state.value.settings.reduced_motion = reduced
	app.state.value.settings.music = 0.0
	app.state.value.settings.ambience = 0.0
	app.state.value.settings.sfx = 0.0
	app.audio.apply_settings(app.state.value.settings)
	app.state.value.tutorial = 6
	app.selected = -1
	app.pending_placement = ""
	events.clear()

func capture(kind: String, dimensions: Vector2i) -> void:
	if DisplayServer.get_name() == "headless": return
	await create_timer(0.12).timeout
	await RenderingServer.frame_post_draw
	var picture := root.get_texture().get_image()
	check(picture.get_size() == dimensions, "effect capture fills window")
	picture.save_png("res://test-results/Effect-%s-%dx%d.png" % [kind,dimensions.x,dimensions.y])

func tap(control: Control) -> void:
	var point := root.get_stretch_transform() * control.get_global_rect().get_center()
	var press := InputEventScreenTouch.new()
	press.index = 0
	press.position = point
	press.pressed = true
	Input.parse_input_event(press)
	await process_frame
	var release := InputEventScreenTouch.new()
	release.index = 0
	release.position = point
	release.pressed = false
	Input.parse_input_event(release)
	await settle()

func run() -> void:
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = "user://test-effects.json"
	for suffix in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(app.save_path + suffix)
	root.add_child(app)
	await process_frame
	app.close_overlay()
	app.audio.stop_all()
	app.effects.played.connect(func(kind: String, origin: Vector2): events.append({"kind":kind,"origin":origin}))
	DirAccess.make_dir_recursive_absolute("res://test-results")
	FileAccess.open("res://test-results/.gdignore",FileAccess.WRITE).close()
	for dimensions in [Vector2i(540,960),Vector2i(360,640),Vector2i(432,960),Vector2i(600,800)]:
		root.size = dimensions
		fixture()
		app.state.value.board[0] = "botanical_1"
		app.state.value.board[1] = "botanical_1"
		app.show_page("Forage")
		await settle()
		app.tile_pressed(0)
		app.tile_pressed(1)
		check(app.state.value.board[0] == "" and app.state.value.board[1] == "botanical_2", "merge resolves immediately without an animation gate")
		check(save_matches(), "merge is saved before visual completion")
		await settle()
		var target: Control = app.content.find_child("Tile1",true,false)
		check(count("merge") == 1 and last_origin("merge").distance_to(target.get_global_rect().get_center()) < 1, "merge effect follows the destination tile")
		check(app.effects.active_count() == 1, "successful merge has one bounded effect")
		await capture("merge", dimensions)
		await tap(target)
		check(app.selected == 1, "effect cannot intercept actual touch on the merged tile")
		check(app.effects.active_count() == 0, "next action cancels prior overlay particles")
		# Rapid successful merges must not queue stale effects for removed layouts.
		fixture()
		for index in 4: app.state.value.board[index] = "botanical_1"
		app.show_page("Forage")
		app.tile_pressed(0); app.tile_pressed(1)
		app.tile_pressed(2); app.tile_pressed(3)
		app.tile_pressed(1); app.tile_pressed(3)
		await settle()
		check(app.state.value.board[3] == "botanical_3" and app.state.value.board.count("botanical_1") == 0, "rapid merges preserve exact ingredient progression")
		check(count("merge") == 1 and app.effects.active_count() == 1, "stale merge callbacks are suppressed")
		check(save_matches(), "rapid merges leave the complete correct save")
		# A failed merge and an empty-slot move create no successful-merge effect.
		fixture()
		app.state.value.board[0] = "botanical_1"
		app.state.value.board[1] = "mineral_1"
		app.show_page("Forage")
		app.tile_pressed(0); app.tile_pressed(1)
		await settle()
		check(count("merge") == 0 and app.state.value.board[0] == "botanical_1", "invalid merge has no success animation")
		app.tile_pressed(0); app.tile_pressed(2)
		await settle()
		check(count("merge") == 0 and app.state.value.board[2] == "botanical_1", "ordinary movement is not presented as merging")
		# Use a non-first recipe to catch ambiguous repeated OfferingArt names.
		fixture()
		app.state.value.familiars = ["button"]
		var recipe: Dictionary = app.catalog.find_entry("recipes","dreamcap_tea")
		app.state.value.inventory = recipe.requirements.duplicate(true)
		app.show_page("Craft")
		await settle()
		app.craft(recipe.id)
		check(app.state.value.offerings.get(recipe.id) == 1 and save_matches(), "craft resolves and saves before its effect")
		await settle(7)
		var card: Control = app.content.find_child("Recipe_"+recipe.id,true,false)
		var art: Control = card.find_child("OfferingArt",true,false)
		check(count("craft") == 1 and last_origin("craft").distance_to(art.get_global_rect().get_center()) < 1, "craft effect follows the correct prepared recipe after scroll")
		await capture("craft",dimensions)
		var after_craft: Dictionary = app.state.value.duplicate(true)
		await create_timer(0.8).timeout
		check(app.state.value == after_craft and app.effects.active_count() == 0, "craft effect expires without additional costs or offerings")
		# Cancel a pending delayed craft while changing pages in the same frame.
		app.state.value.inventory = recipe.requirements.duplicate(true)
		app.show_page("Craft")
		events.clear()
		app.craft(recipe.id)
		app.show_page("Home")
		await settle(7)
		check(count("craft") == 0 and app.effects.active_count() == 0, "navigation cancels deferred craft feedback")
		# Placement shines on the correct card and once in the sanctuary.
		fixture()
		app.state.value.owned_decor = ["crescent_mirror"]
		app.show_page("Decor")
		app.place("wall","crescent_mirror")
		check(app.state.value.placements.get("wall") == "crescent_mirror" and save_matches(), "placement saves before feedback")
		await settle(6)
		card = app.content.find_child("ArrangingRoom",true,false)
		art = card.find_child("Preview_crescent_mirror",true,false)
		check(count("place") == 1 and last_origin("place").distance_to(art.get_global_rect().get_center()) < 1, "placement feedback targets the visible treasure preview")
		app.show_page("Home")
		await settle()
		art = app.content.find_child("Placed_crescent_mirror",true,false)
		check(count("place") == 2 and last_origin("place").distance_to(art.get_global_rect().get_center()) < 1, "first Home visit identifies the placed treasure")
		await capture("placement",dimensions)
		app.show_page("Home")
		await settle()
		check(count("place") == 2, "placement highlight does not repeat on later visits")
		# Harvest feedback reflects the actual award, never a new domain reward.
		fixture()
		app.state.value.board[0] = "botanical_4"
		app.show_page("Forage")
		app.tile_pressed(0)
		app.collect_selected(true)
		check(app.state.value.dust == 8 and save_matches(), "harvest award saves immediately")
		await settle()
		var reward: Label = app.effects.find_child("RewardAmount",true,false)
		check(count("reward") == 1 and reward != null and reward.text == "✦ +8", "floating reward matches actual Moon Dust gained")
		await capture("reward",dimensions)
		await create_timer(0.8).timeout
		check(app.state.value.dust == 8 and app.effects.active_count() == 0, "reward expiration cannot duplicate currency")
		# Discovery combines the actual welcome/milestone gain and stays skippable.
		fixture()
		app.state.value.inventory = {"botanical_2":1}
		app.show_page("Craft")
		app.craft("clover_biscuit")
		await settle(7)
		events.clear()
		app.summon("button")
		var gained: int = app.state.value.dust
		check(gained == 25 and save_matches(), "welcome and milestone gains are saved before discovery feedback")
		check(not app.status.contains("+0 Dust") and app.status.contains("+10 Dust"), "discovery highlights earned milestones without a zero-Dust notice")
		await settle()
		reward = app.effects.find_child("RewardAmount",true,false)
		check(count("reward") == 1 and reward != null and reward.text == "✦ +25", "discovery feedback uses the complete actual gain")
		await capture("discovery-reward",dimensions)
		await create_timer(0.7).timeout
		var discovered_art: Control = app.overlay.find_child("DiscoveryFamiliar",true,false)
		check(discovered_art.modulate.a == 1.0 and app.state.value.dust == gained, "discovery settles without changing its award")
		app.show_discovery("button")
		app.close_overlay()
		await settle()
		check(not is_instance_valid(app.overlay) and app.effects.active_count() == 0, "discovery can close immediately during its reveal")
		# Reduced motion preserves all domain actions and suppresses particles/fades.
		fixture(true)
		app.state.value.board[0] = "botanical_1"
		app.state.value.board[1] = "botanical_1"
		app.state.value.inventory = {"botanical_2":1}
		app.state.value.owned_decor = ["crescent_mirror"]
		app.show_page("Forage")
		app.tile_pressed(0); app.tile_pressed(1)
		app.show_page("Craft")
		app.craft("clover_biscuit")
		await settle(7)
		check(app.state.value.board[1] == "botanical_2" and app.state.value.offerings.clover_biscuit == 1, "reduced motion preserves merge/craft results")
		app.show_page("Decor"); app.place("wall","crescent_mirror")
		await settle(6)
		app.show_page("Home")
		await settle()
		app.summon("button")
		await settle()
		check(events.is_empty() and app.effects.active_count() == 0 and app.content.modulate.a == 1.0, "reduced motion suppresses all new feedback and menu fades")
		discovered_art = app.overlay.find_child("DiscoveryFamiliar",true,false)
		check(discovered_art.modulate.a == 1.0, "reduced-motion discovery has no reveal delay")
		fixture()
		app.state.value.board[0] = "botanical_1"
		app.state.value.board[1] = "botanical_1"
		app.show_page("Forage")
		app.tile_pressed(0); app.tile_pressed(1)
		app.set_setting(true,"reduced_motion")
		await settle()
		check(events.is_empty() and app.effects.active_count() == 0 and save_matches(), "enabling reduced motion cancels a queued merge effect")
	# Exercise burst cap/cleanup independently of frame-rate and gameplay actions.
	fixture()
	app.show_page("Home")
	await settle()
	var unchanged: Dictionary = app.state.value.duplicate(true)
	for index in 30: app.effects.burst(Vector2(200,300),"merge")
	check(app.effects.active_count() <= MoonEffects.MAX_BURSTS, "burst flood stays within the configured concurrency cap")
	await create_timer(0.8).timeout
	check(app.effects.active_count() == 0 and app.state.value == unchanged, "burst flood expires without touching game state")
	# Rapid familiar taps must return to the layout baseline, not ratchet upward.
	app.state.value.familiars = ["button"]
	app.show_page("Home")
	await settle()
	var rabbit: TextureButton
	for child in app.content.get_children():
		if child is Control:
			for candidate in child.get_children():
				if candidate is TextureButton: rabbit = candidate
	check(rabbit != null,"familiar interaction target found")
	if rabbit:
		var rest := rabbit.position
		for index in 12:
			app.interact("button",rabbit)
			await process_frame
		await create_timer(0.5).timeout
		check(rabbit.position.distance_to(rest) < 0.1,"rapid familiar interaction returns to its original position")
	# Menu fades also settle after rapid navigation and never block controls.
	app.show_page("Craft"); app.show_page("Home"); app.show_page("Forage")
	await create_timer(0.2).timeout
	check(app.content.modulate.a == 1.0 and app.effects.mouse_filter == Control.MOUSE_FILTER_IGNORE,"rapid menu navigation settles with passive effects")
	app.effects.clear()
	check(app.effects.active_count() == 0,"explicit cancellation clears all transient groups")
	print("EFFECTS REVIEW: %d checks; %d failures; four window sizes, real action handlers and touch passthrough" % [checks,failures])
	app.audio.stop_all()
	await create_timer(0.1).timeout
	app.queue_free()
	await process_frame
	quit(1 if failures else 0)
