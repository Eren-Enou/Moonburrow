extends SceneTree

var failures := 0
var views := 0

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, message: String) -> void:
	if not condition:
		printerr("FAIL: ", message)
		failures += 1

func settle() -> void:
	for frame in 4:
		await process_frame

func capture(id: String, dimensions: Vector2i) -> void:
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	var picture := root.get_texture().get_image()
	check(picture.get_size() == dimensions, "supporting scene fills requested window: " + id)
	picture.save_png("res://test-results/Scene-%s-%dx%d.png" % [id, dimensions.x, dimensions.y])

func luminance(color: Color) -> float:
	var linear := color.srgb_to_linear()
	return 0.2126 * linear.r + 0.7152 * linear.g + 0.0722 * linear.b

func check_forage_contrast(app: Control, dimensions: Vector2i) -> void:
	if DisplayServer.get_name() == "headless": return
	var labels: Array = [app.dust_label, app.action_bar.get_child(0)]
	var wish: Label = app.content.find_child("PantryWish", true, false)
	if wish: labels.append(wish)
	# Remove only glyph color, retaining native label panels/layout, to sample
	# actual backing pixels for gold text over the illustrated environment.
	for label in labels: label.add_theme_color_override("font_color", Color.TRANSPARENT)
	await settle()
	await RenderingServer.frame_post_draw
	var backing := root.get_texture().get_image()
	backing.save_png("res://test-results/Scene-backing-%dx%d.png" % [dimensions.x,dimensions.y])
	var foreground := luminance(MoonUI.GOLD)
	var lowest := 100.0
	var transform := root.get_stretch_transform()
	for label in labels:
		var rect: Rect2 = label.get_global_rect()
		# Sample fully covered pixels inside fractional scaled control bounds.
		var start := Vector2i((transform * rect.position).ceil())
		var end := Vector2i((transform * rect.end).floor())
		for y in range(maxi(0,start.y), mini(backing.get_height(),end.y)):
			for x in range(maxi(0,start.x), mini(backing.get_width(),end.x)):
				var background := luminance(backing.get_pixel(x,y))
				lowest = minf(lowest, (maxf(foreground,background)+0.05)/(minf(foreground,background)+0.05))
	for label in labels: label.add_theme_color_override("font_color", MoonUI.GOLD)
	check(lowest >= 4.5, "Forage gold-label backing contrast >=4.5:1 at " + str(dimensions))
	print("FORAGE BACKING CONTRAST ", dimensions, ": ", snappedf(lowest,0.01), ":1 minimum over label rectangles")
	await settle()

func run() -> void:
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.save_path = "user://test-supporting-art.json"
	for suffix in ["", ".bak", ".tmp"]:
		DirAccess.remove_absolute(app.save_path + suffix)
	root.add_child(app)
	await process_frame
	app.close_overlay()
	app.audio.stop_all()
	DirAccess.make_dir_recursive_absolute("res://test-results")
	FileAccess.open("res://test-results/.gdignore", FileAccess.WRITE).close()
	var pixels := 0
	for key in ["environment", "forage_environment", "discovery_environment", "splash", "logo"]:
		var path: String = app.catalog.data.presentation[key]
		var source := Image.new()
		check(source.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) == OK, "source PNG loads: " + key)
		var texture := load(path) as Texture2D
		check(texture != null and texture.get_width() <= 1024 and texture.get_height() <= 1024, "support texture import limit: " + key)
		if texture: pixels += texture.get_width() * texture.get_height()
		for corner in [Vector2i.ZERO, Vector2i(source.get_width()-1, 0), Vector2i(0, source.get_height()-1), source.get_size()-Vector2i.ONE]:
			check(source.get_pixelv(corner).a < 0.01 if key == "logo" else source.get_pixelv(corner).a > 0.99, "expected transparent/opaque source corners: " + key)
	check(ProjectSettings.get_setting("application/boot_splash/image") == app.catalog.data.presentation.logo, "boot uses configured PNG wordmark")
	check(ProjectSettings.get_setting("application/boot_splash/minimum_display_time") == 0, "no forced splash wait")
	for dimensions in [Vector2i(540,960), Vector2i(360,640), Vector2i(432,960), Vector2i(600,800)]:
		root.size = dimensions
		app.state.value.settings.reduced_motion = true
		app.state.value.settings.music = 0.0
		app.state.value.settings.ambience = 0.0
		app.state.value.settings.sfx = 0.0
		app.audio.apply_settings(app.state.value.settings)
		app.state.value.tutorial = 0
		app.show_intro()
		await settle()
		var footer: Button = app.overlay.find_child("DialogAction", true, false)
		check(footer.text == "Become the Keeper" and app.get_global_rect().encloses(footer.get_global_rect()), "opening action pinned within viewport")
		var logo: TextureRect = app.overlay.find_child("OpeningLogo", true, false)
		var island: TextureRect = app.overlay.find_child("OpeningIsland", true, false)
		check(logo.texture == load(app.catalog.data.presentation.logo) and island.texture == load(app.catalog.data.presentation.splash), "opening art bindings")
		check(app.get_global_rect().encloses(island.get_global_rect()), "opening island fits initial viewport")
		await capture("opening", dimensions)
		views += 1
		footer.pressed.emit()
		await settle()
		check(app.state.value.tutorial == 1, "opening action starts tutorial")
		# The optional first-Keeper choice comes next; this review declines it.
		footer = app.overlay.find_child("DialogAction", true, false)
		check(app.overlay.find_child("FirstKeeper", true, false) != null and footer.text == "Decide later", "first Keeper choice follows the opening")
		footer.pressed.emit()
		await settle()
		check(app.page == "Home" and not is_instance_valid(app.overlay), "the opening ends at home")
		# The field guide is now opened from Settings; review it the same way.
		app.show_tutorial()
		await settle()
		footer = app.overlay.find_child("DialogAction", true, false)
		check(footer.text == "Into the wilds" and app.get_global_rect().encloses(footer.get_global_rect()), "guide action pinned within viewport")
		await capture("guide", dimensions)
		views += 1
		footer.pressed.emit()
		await settle()
		check(app.page == "Forage" and not is_instance_valid(app.overlay), "guide action enters Forage")
		check(app.forage_background.visible and app.forage_background.texture == load(app.catalog.data.presentation.forage_environment), "Forage background visible")
		check(app.forage_background.mouse_filter == Control.MOUSE_FILTER_IGNORE, "environment cannot intercept ingredient taps")
		await check_forage_contrast(app, dimensions)
		await capture("wilds", dimensions)
		views += 1
		app.show_page("Home")
		check(not app.forage_background.visible, "Forage scenery hidden outside board")
		for familiar in app.catalog.section("familiars"):
			app.status = "A little soul has found a home."
			app.show_discovery(familiar.id)
			await settle()
			var stage: Control = app.overlay.find_child("DiscoveryStage", true, false)
			var art: TextureRect = stage.find_child("DiscoveryFamiliar", true, false)
			var background: TextureRect = stage.find_child("DiscoveryBackground", true, false)
			footer = app.overlay.find_child("DialogAction", true, false)
			check(background.texture == load(app.catalog.data.presentation.discovery_environment) and art.texture == load(familiar.art), "discovery art bindings: " + familiar.id)
			check(stage.get_global_rect().encloses(art.get_global_rect()), "familiar fits discovery stage: " + familiar.id)
			check(app.get_global_rect().encloses(stage.get_global_rect()) and app.get_global_rect().encloses(footer.get_global_rect()), "discovery stage and close action within viewport")
			check(art.modulate.a == 1.0, "reduced motion discovery immediately visible")
			await capture("discovery-" + familiar.id, dimensions)
			views += 1
			footer.pressed.emit()
			check(not is_instance_valid(app.overlay), "discovery close action")
	print("SUPPORTING ART: %d failures; %d opening/guide/Forage/discovery views; 5 textures %.1f MiB estimated RGBA (not GPU profile)" % [failures, views, pixels * 4.0 / 1048576.0])
	app.audio.stop_all()
	await create_timer(0.1).timeout
	app.queue_free()
	await process_frame
	quit(1 if failures else 0)
