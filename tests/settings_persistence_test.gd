extends SceneTree

# Sound and comfort settings chosen in Settings come back after the game is
# backgrounded, closed and opened again: the saved values, the three audio
# levels as heard, and the toggles. Nothing else in the save is touched.

const SAVE := "user://test-settings-persistence.json"
var checks := 0
var failures := 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _initialize() -> void:
	call_deferred("run")

func settle(frames: int = 4) -> void:
	for frame in frames: await process_frame

func open_app() -> Control:
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	root.add_child(app)
	await settle()
	return app

func close_app(app: Control) -> void:
	app.audio.stop_all()
	app.queue_free()
	await create_timer(0.4).timeout

func saved() -> Dictionary:
	var text := FileAccess.get_file_as_string(SAVE)
	var parsed = JSON.parse_string(text)
	return parsed.value.settings if parsed is Dictionary and parsed.has("value") else (parsed.settings if parsed is Dictionary and parsed.has("settings") else {})

func heard(app: Control, key: String) -> float:
	var player: AudioStreamPlayer = {"music": app.audio.music, "ambience": app.audio.ambience, "sfx": app.audio.effects}[key]
	return db_to_linear(player.volume_db)

func run() -> void:
	for suffix in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(SAVE + suffix)
	var app := await open_app()
	app.close_overlay()
	app.show_settings()
	await settle()
	var chosen := {"music": 0.2, "ambience": 0.7, "sfx": 0.0}
	for key in chosen:
		var slider := app.overlay.find_child("Volume_" + key, true, false) as HSlider
		check(slider != null, "Settings has a %s slider" % key)
		if slider: slider.value = chosen[key]
	var motion := app.overlay.find_child("Toggle_reduced_motion", true, false) as CheckButton
	check(motion != null, "Settings has Less movement")
	if motion: motion.button_pressed = not motion.button_pressed
	var wanted_motion: bool = app.state.value.settings.reduced_motion
	for key in chosen:
		check(absf(heard(app, key) - chosen[key]) < 0.0001, "%s is heard at once at the chosen level" % key)
	# Backgrounded with Settings still open, before any slider was let go.
	app.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	var after_pause := saved()
	for key in chosen:
		check(absf(float(after_pause.get(key, -1.0)) - chosen[key]) < 0.0001, "%s is saved when the game is backgrounded mid-Settings" % key)
	check(after_pause.get("reduced_motion") == wanted_motion, "Less movement is saved when backgrounded")
	app.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	app.close_overlay()
	await settle()
	await close_app(app)

	app = await open_app()
	for key in chosen:
		check(absf(float(app.state.value.settings[key]) - chosen[key]) < 0.0001, "%s comes back after the game is opened again" % key)
		check(absf(heard(app, key) - chosen[key]) < 0.0001, "%s is heard at the kept level after opening again" % key)
	check(app.state.value.settings.reduced_motion == wanted_motion, "Less movement comes back after opening again")
	app.close_overlay()
	app.show_settings()
	await settle()
	var slider := app.overlay.find_child("Volume_music", true, false) as HSlider
	check(slider != null and absf(slider.value - chosen.music) < 0.0001, "the music slider opens where it was left")
	# Silence stays silent: sound effects at nothing play nothing after reopening.
	app.audio.heard.clear()
	var before: AudioStream = app.audio.effects.stream
	app.audio.play_cue("craft")
	check(app.audio.effects.stream == before, "sound effects kept at nothing stay silent after reopening")
	app.close_overlay()
	await settle()
	await close_app(app)
	for suffix in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(SAVE + suffix)
	print("SETTINGS PERSISTENCE: %d checks; %d failures; sliders, Less movement, backgrounding and reopening" % [checks, failures])
	quit(1 if failures > 0 else 0)
