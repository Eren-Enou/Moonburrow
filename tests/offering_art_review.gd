extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func find_altar(node: Node, familiar_id: String) -> Button:
	if node is Button and node.get_meta("summon_id", "") == familiar_id:
		return node
	for child in node.get_children():
		var result := find_altar(child, familiar_id)
		if result:
			return result
	return null

func run() -> void:
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.save_path = "user://test-offering-art.json"
	for suffix in ["", ".bak", ".tmp"]:
		DirAccess.remove_absolute(app.save_path + suffix)
	root.add_child(app)
	await process_frame
	app.close_overlay()
	app.audio.stop_all()
	DirAccess.make_dir_recursive_absolute("res://test-results")
	var ignore_file := FileAccess.open("res://test-results/.gdignore", FileAccess.WRITE)
	ignore_file.close()
	var failures := 0
	var views := 0
	# Presentation/action-binding fixtures; ordinary resource reachability is
	# independently proved by progression_test.gd without granted resources.
	for dimensions in [Vector2i(540, 960), Vector2i(360, 640), Vector2i(432, 960), Vector2i(600, 800)]:
		root.size = dimensions
		for recipe in app.catalog.section("recipes"):
			var target: Dictionary = {}
			for familiar in app.catalog.section("familiars"):
				if familiar.offering == recipe.id:
					target = familiar
					break
			app.state.value = MoonState.new().value
			app.state.value.settings.reduced_motion = true
			app.state.value.settings.music = 0.0
			app.state.value.settings.ambience = 0.0
			app.state.value.settings.sfx = 0.0
			app.audio.apply_settings(app.state.value.settings)
			app.state.value.tutorial = 6
			app.state.value.inventory = recipe.requirements.duplicate(true)
			app.status = "Ingredients gathered for " + recipe.name + "."
			for familiar in app.catalog.section("familiars"):
				if familiar.id != target.id:
					app.state.value.familiars.append(familiar.id)
			app.show_page("Craft")
			await process_frame
			await process_frame
			var card: Control = app.content.find_child("Recipe_" + recipe.id, true, false)
			var brew: Button
			for child in card.get_children():
				if child is Button and child.get_meta("recipe_id", "") == recipe.id:
					brew = child
			if not brew or brew.disabled:
				printerr("FAIL: stocked recipe cannot be brewed: ", recipe.id)
				failures += 1
				continue
			# Start with the brew action near the top of the scroll area. Brewing
			# must reveal its prepared art/action without a manual scroll back.
			app.scroll.scroll_vertical = roundi(brew.get_global_rect().position.y - app.content.get_global_rect().position.y)
			await process_frame
			brew.pressed.emit()
			for frame in 5:
				await process_frame
			card = app.content.find_child("Recipe_" + recipe.id, true, false)
			var art: TextureRect = card.find_child("OfferingArt", true, false)
			var altar := find_altar(card, target.id)
			if not altar or altar.disabled or art.texture != load(recipe.art):
				printerr("FAIL: prepared offering presentation/action missing: ", recipe.id)
				failures += 1
				continue
			for id in recipe.requirements:
				if int(app.state.value.inventory.get(id, -1)) != 0:
					printerr("FAIL: recipe action consumed incorrect pantry quantities: ", recipe.id)
					failures += 1
			var viewport: Rect2 = app.scroll.get_global_rect()
			if not viewport.encloses(altar.get_global_rect()) or not viewport.encloses(art.get_global_rect()):
				printerr("FAIL: offering art and altar action not visible together: ", recipe.id, dimensions)
				failures += 1
			var panel: Control = card.get_parent()
			if panel.size.y <= viewport.size.y and not viewport.encloses(panel.get_global_rect()):
				printerr("FAIL: offering card clipped despite fitting the viewport: ", recipe.id, dimensions)
				failures += 1
			if DisplayServer.get_name() != "headless":
				await RenderingServer.frame_post_draw
				var capture := root.get_texture().get_image()
				if capture.get_size() != dimensions:
					printerr("FAIL: offering review does not fill requested window: ", recipe.id, dimensions)
					failures += 1
				capture.save_png("res://test-results/Offering-%s-%dx%d.png" % [recipe.id, dimensions.x, dimensions.y])
			altar.pressed.emit()
			if target.id not in app.state.value.familiars or int(app.state.value.offerings.get(recipe.id, -1)) != 0:
				printerr("FAIL: altar action did not consume/discover the intended offering/familiar: ", recipe.id)
				failures += 1
			app.close_overlay()
			views += 1
	# Newly available pages must precede sealed pages without changing their
	# original content order within either group.
	app.state.value = MoonState.new().value
	app.state.value.familiars = ["button"]
	app.show_page("Craft")
	await process_frame
	await process_frame
	var sealed_seen := false
	for panel in app.content.get_children():
		if not panel is PanelContainer:
			continue
		var card: Control = panel.get_child(0)
		if not str(card.name).begins_with("Recipe_"): continue
		var id := str(card.name).trim_prefix("Recipe_")
		var recipe: Dictionary = app.catalog.find_entry("recipes", id)
		if not app.progression.available(recipe):
			sealed_seen = true
		elif sealed_seen:
			printerr("FAIL: available recipe hidden below sealed pages: ", id)
			failures += 1
	print("OFFERING REVIEW: %d failures; %d brew/auto-focus/altar workflows; available-page ordering checked" % [failures, views])
	app.audio.stop_all()
	await create_timer(0.1).timeout
	app.queue_free()
	await process_frame
	quit(1 if failures else 0)
