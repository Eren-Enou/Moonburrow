extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.save_path = "user://test-ingredient-art.json"
	root.add_child(app)
	await process_frame
	app.close_overlay()
	app.audio.stop_all()
	# A presentation fixture, separate from progression reachability tests.
	app.state.value.tutorial = 3
	app.state.value.settings.reduced_motion = true
	var ingredients: Array = app.catalog.section("ingredients")
	for index in 30:
		app.state.value.board[index] = ingredients[index % ingredients.size()].id
	DirAccess.make_dir_recursive_absolute("res://test-results")
	var ignore_file := FileAccess.open("res://test-results/.gdignore", FileAccess.WRITE)
	ignore_file.close()
	var failures := 0
	var tile_checks := 0
	for dimensions in [Vector2i(540, 960), Vector2i(360, 640), Vector2i(432, 960), Vector2i(600, 800)]:
		root.size = dimensions
		app.show_page("Forage")
		await process_frame
		await process_frame
		for index in 30:
			tile_checks += 1
			var tile: Button = app.content.find_child("Tile%d" % index, true, false)
			var badge: Label = tile.get_node("Tier")
			if badge.text != str(int(ingredients[index % ingredients.size()].tier)):
				failures += 1
			if not app.scroll.get_global_rect().encloses(tile.get_global_rect()):
				printerr("FAIL: ingredient tile clipped at ", dimensions, ": ", index)
				failures += 1
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			var capture := root.get_texture().get_image()
			if capture.get_size() != dimensions:
				printerr("FAIL: ingredient review does not fill requested window: ", dimensions)
				failures += 1
			capture.save_png("res://test-results/Ingredients-%dx%d.png" % [dimensions.x, dimensions.y])
	print("INGREDIENT REVIEW: %d failures; %d populated tiles checked for visibility and tier labels" % [failures, tile_checks])
	app.queue_free()
	await process_frame
	quit(1 if failures else 0)
