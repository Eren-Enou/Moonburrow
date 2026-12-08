extends SceneTree

var app: Control
var checks := 0
var failures := 0
var capture_base := "res://test-results"

func _initialize() -> void:
	call_deferred("run")

func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		printerr("FAIL: ",message)
		failures += 1

func settle() -> void:
	for frame in 5: await process_frame

func touch_slider(slider: HSlider, fraction: float) -> void:
	var scroller := slider.get_parent().get_parent() as ScrollContainer
	scroller.ensure_control_visible(slider)
	await settle()
	check(scroller.get_global_rect().grow(1).encloses(slider.get_global_rect()),"volume slider is reachable without clipping")
	var point := root.get_stretch_transform()*(slider.global_position+Vector2(slider.size.x*fraction,slider.size.y*0.5))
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
	app.save_path = "user://test-ambience-ui.json"
	for suffix in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(app.save_path+suffix)
	root.add_child(app)
	await process_frame
	app.close_overlay()
	if not FileAccess.file_exists("res://tests/test_runner.gd"):
		capture_base = "user://test-ambience-captures"
	DirAccess.make_dir_recursive_absolute(capture_base)
	FileAccess.open(capture_base.path_join(".gdignore"),FileAccess.WRITE).close()
	for dimensions in [Vector2i(540,960),Vector2i(360,640),Vector2i(432,960),Vector2i(600,800)]:
		root.size = dimensions
		app.state.value = MoonState.new().value
		app.state.value.tutorial = 6
		app.state.value.settings.reduced_motion = true
		app.state.value.settings.music = 0.4
		app.state.value.settings.ambience = 0.2
		app.state.value.settings.sfx = 0.6
		app.audio.apply_settings(app.state.value.settings)
		var before: Dictionary = app.state.value.duplicate(true)
		app.show_settings()
		await settle()
		var music := app.overlay.find_child("Volume_music",true,false) as HSlider
		var ambience := app.overlay.find_child("Volume_ambience",true,false) as HSlider
		var sfx := app.overlay.find_child("Volume_sfx",true,false) as HSlider
		check(music != null and ambience != null and sfx != null,"settings exposes three separate channels")
		await touch_slider(ambience,0.75)
		check(ambience.value >= 0.65 and ambience.value <= 0.85,"actual touch changes ambience volume")
		check(music.value == 0.4 and sfx.value == 0.6,"ambience touch leaves music/SFX controls unchanged")
		var chosen := ambience.value
		check(absf(db_to_linear(app.audio.ambience.volume_db)-chosen)<0.001,"ambient playback responds immediately")
		await touch_slider(music,0.1)
		check(music.value < 0.3 and ambience.value == chosen and sfx.value == 0.6,"music touch cannot alter ambience or SFX")
		await touch_slider(sfx,0.4)
		check(sfx.value < 0.5 and ambience.value == chosen,"SFX touch cannot alter ambience")
		var saved: MoonState = app.store.load_state()
		check(saved.value.settings == JSON.parse_string(JSON.stringify(app.state.value.settings)),"all three touched levels persist")
		before.settings = app.state.value.settings.duplicate(true)
		check(app.state.value == before,"volume interaction leaves all gameplay progress unchanged")
		app.notification(NOTIFICATION_APPLICATION_PAUSED)
		check(app.audio.music.stream_paused and app.audio.ambience.stream_paused,"app pause handler pauses both loops")
		app.notification(NOTIFICATION_APPLICATION_RESUMED)
		check(not app.audio.music.stream_paused and not app.audio.ambience.stream_paused,"app resume handler resumes both loops")
		var footer := app.overlay.find_child("DialogAction",true,false) as Button
		check(app.get_global_rect().encloses(footer.get_global_rect()),"settings close action remains pinned")
		var scroller := ambience.get_parent().get_parent() as ScrollContainer
		scroller.scroll_vertical = 0
		await settle()
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			var capture := root.get_texture().get_image()
			check(capture.get_size() == dimensions,"settings capture fills native window")
			capture.save_png(capture_base.path_join("Ambience-settings-%dx%d.png" % [dimensions.x,dimensions.y]))
		footer.pressed.emit()
		await settle()
	print("AMBIENCE UI REVIEW: %d checks; %d failures; four sizes, real injected touch, independent saved levels and simulated app notifications" % [checks,failures])
	app.audio.stop_all()
	await create_timer(0.12).timeout
	app.queue_free()
	await process_frame
	quit(1 if failures else 0)
