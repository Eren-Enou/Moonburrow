extends SceneTree

var app: Control
var failures := 0
var capture_base := "res://test-results"

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	root.size = Vector2i(540, 960)
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = "user://test-ui.json"
	for suffix in ["", ".bak", ".tmp"]:
		DirAccess.remove_absolute(app.save_path + suffix)
	root.add_child(app)
	await process_frame
	app.close_overlay()
	app.state.value.tutorial = 2
	app.show_page("Forage")
	app.do_forage()
	app.do_forage()
	app.tile_pressed(0)
	app.tile_pressed(1)
	app.tile_pressed(1)
	app.collect_selected(false)
	app.show_page("Craft")
	app.craft("clover_biscuit")
	app.summon("button")
	if "button" not in app.state.value.familiars:
		failures += 1
	app.close_overlay()
	app.buy("crescent_mirror")
	app.place("wall", "crescent_mirror")
	if not FileAccess.file_exists("res://tests/test_runner.gd"):
		capture_base = "user://test-ui-captures"
	DirAccess.make_dir_recursive_absolute(capture_base)
	var ignore_file := FileAccess.open(capture_base.path_join(".gdignore"), FileAccess.WRITE)
	ignore_file.close()
	var layouts := 0
	for dimensions in [Vector2i(540, 960), Vector2i(360, 640), Vector2i(432, 960), Vector2i(600, 800)]:
		root.size = dimensions
		for destination in ["Home", "Forage", "Craft", "Grimoire", "Decor"]:
			app.show_page(destination)
			await process_frame
			await process_frame
			await create_timer(0.16).timeout
			if app.content.modulate.a < 0.99:
				printerr("FAIL: menu transition did not settle ", destination, dimensions)
				failures += 1
			if app.body.size.x > app.size.x + 1:
				printerr("FAIL: horizontal overflow ", destination, dimensions)
				failures += 1
			if absf(app.size.x / app.size.y - float(dimensions.x) / dimensions.y) > 0.002:
				printerr("FAIL: logical layout does not match window aspect ", destination, dimensions)
				failures += 1
			layouts += 1
			if DisplayServer.get_name() != "headless":
				await RenderingServer.frame_post_draw
				var capture := root.get_texture().get_image()
				if capture.get_size() != dimensions:
					printerr("FAIL: rendered frame does not fill requested window ", destination, capture.get_size(), dimensions)
					failures += 1
				capture.save_png(capture_base.path_join("%s-%dx%d.png" % [destination, dimensions.x, dimensions.y]))
	app.show_profile("button")
	await process_frame
	app.close_overlay()
	app.show_settings()
	await process_frame
	app.close_overlay()
	app.show_page("Home")
	# Review the complete composition using a separate test state; do not grant
	# resources to the domain reachability test or the real player's save.
	for familiar in app.catalog.section("familiars"):
		if familiar.id not in app.state.value.familiars:
			app.state.value.familiars.append(familiar.id)
	app.state.value.settings.reduced_motion = true
	app.state.value.placements = {"wall": "crescent_mirror", "shelf": "crystal_ball", "lighting": "star_lantern", "botanical": "hanging_ivy", "rug": "midnight_rug", "cushion": "velvet_cushion", "floor": "rabbit_plush"}
	app.state.value.owned_decor = app.state.value.placements.values()
	app.show_page("Home")
	root.size = Vector2i(540, 960)
	await process_frame
	await process_frame
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(capture_base.path_join("Home-full-collection.png"))
	print("UI SMOKE: %d failures; first loop and %d page/layout combinations executed" % [failures, layouts])
	app.audio.stop_all()
	await create_timer(0.1).timeout
	app.queue_free()
	await process_frame
	quit(1 if failures else 0)
