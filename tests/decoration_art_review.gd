extends SceneTree

var failures := 0
var captures := 0

func _initialize() -> void:
	call_deferred("run")

func settle() -> void:
	for frame in 5:
		await process_frame

func check(condition: bool, message: String) -> void:
	if not condition:
		printerr("FAIL: ", message)
		failures += 1

func capture(id: String, dimensions: Vector2i) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	check(image.get_size() == dimensions, "decoration capture must fill window")
	image.save_png("res://test-results/Decor-%s-%dx%d.png" % [id, dimensions.x, dimensions.y])
	captures += 1

func run() -> void:
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.save_path = "user://test-decoration-art.json"
	for suffix in ["", ".bak", ".tmp"]:
		DirAccess.remove_absolute(app.save_path + suffix)
	root.add_child(app)
	await process_frame
	app.close_overlay()
	app.audio.stop_all()
	DirAccess.make_dir_recursive_absolute("res://test-results")
	FileAccess.open("res://test-results/.gdignore", FileAccess.WRITE).close()
	var workflows := 0
	# Granted funds/roster isolate presentation. Normal-action economic reachability
	# and save restoration remain independently covered by progression_test.gd.
	for dimensions in [Vector2i(540, 960), Vector2i(360, 640), Vector2i(432, 960), Vector2i(600, 800)]:
		root.size = dimensions
		for decor in app.catalog.section("decorations"):
			app.state.value = MoonState.new().value
			app.state.value.settings.reduced_motion = true
			app.state.value.settings.music = 0.0
			app.state.value.settings.ambience = 0.0
			app.state.value.settings.sfx = 0.0
			app.audio.apply_settings(app.state.value.settings)
			app.state.value.tutorial = 6
			app.state.value.dust = int(decor.price)
			for familiar in app.catalog.section("familiars"):
				app.state.value.familiars.append(familiar.id)
			var slot: Dictionary = {}
			for candidate in app.catalog.section("slots"):
				if decor.category in candidate.categories:
					slot = candidate
					break
			# Put a different owned piece in the same slot where one exists.
			var previous := ""
			for other in app.catalog.section("decorations"):
				if other.id != decor.id and other.category == decor.category:
					previous = other.id
					app.state.value.owned_decor.append(previous)
					app.state.value.placements[slot.id] = previous
					break
			app.sanctuary_view.section = "treasures"
			app.show_page("Decor")
			await settle()
			var card: Control = app.content.find_child("Decor_" + decor.id, true, false)
			var purchase: Button = card.find_child("Buy", true, false)
			check(purchase != null and not purchase.disabled, "buy enabled: " + decor.id)
			if purchase == null: continue
			app.scroll.ensure_control_visible(purchase)
			await process_frame
			purchase.pressed.emit()
			await settle()
			check(decor.id in app.state.value.owned_decor and app.state.value.dust == 0, "exact purchase price: " + decor.id)
			card = app.content.find_child("Decor_" + decor.id, true, false)
			var placement: Button = card.find_child("Try", true, false)
			check(placement != null, "compatible placement action: " + decor.id)
			if placement == null: continue
			check(app.scroll.get_global_rect().encloses(card.get_parent().get_global_rect()), "purchased card auto-focus: " + decor.id)
			await capture(decor.id + "-shop", dimensions)
			placement.pressed.emit()
			await settle()
			var there: Button = app.overlay.find_child("TryAt_" + slot.id, true, false)
			if there != null:
				there.pressed.emit()
				await settle()
			(app.overlay.find_child("ConfirmTry", true, false) as Button).pressed.emit()
			await settle()
			check(app.state.value.placements.get(slot.id) == decor.id, "slot replacement: " + decor.id)
			check(previous.is_empty() or previous in app.state.value.owned_decor, "replacement keeps prior treasure: " + decor.id)
			check(app.state.value.dust == 0, "placement has no hidden cost: " + decor.id)
			card = app.content.find_child("Decor_" + decor.id, true, false)
			check(app.scroll.get_global_rect().encloses(card.get_parent().get_global_rect()), "placed card auto-focus: " + decor.id)
			var visit: Button = card.find_child("Visit", true, false)
			check(visit != null, "sanctuary visit action: " + decor.id)
			if visit == null: continue
			visit.pressed.emit()
			await settle()
			var placed: TextureRect = app.content.find_child("Placed_" + decor.id, true, false)
			check(placed != null and placed.texture == load(decor.art), "correct painted room art: " + decor.id)
			if placed:
				check(placed.get_parent().get_global_rect().encloses(placed.get_global_rect()), "room bounds: " + decor.id)
			await capture(decor.id + "-room", dimensions)
			app.show_page("Decor")
			await settle()
			card = app.content.find_child("Decor_" + decor.id, true, false)
			var remove: Button = card.find_child("Remove", true, false)
			check(remove != null, "tuck-away action: " + decor.id)
			if remove:
				remove.pressed.emit()
				await settle()
				check(not app.state.value.placements.has(slot.id) and decor.id in app.state.value.owned_decor, "removal keeps ownership: " + decor.id)
				check(app.state.value.dust == 0, "no resale or repeated reward: " + decor.id)
			workflows += 1
		# Composition fixture uses all seven slots and all eight familiars.
		for slot in app.catalog.section("slots"):
			for decor in app.catalog.section("decorations"):
				if decor.category in slot.categories:
					if decor.id not in app.state.value.owned_decor:
						app.state.value.owned_decor.append(decor.id)
					app.state.value.placements[slot.id] = decor.id
					break
		app.show_page("Home")
		await settle()
		await capture("full-room", dimensions)
	print("DECORATION REVIEW: %d failures; %d purchase/place/replace/visit/remove workflows; %d captures" % [failures, workflows, captures])
	app.audio.stop_all()
	await create_timer(0.1).timeout
	app.queue_free()
	await process_frame
	quit(1 if failures else 0)
