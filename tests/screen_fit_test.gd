extends SceneTree

# Fitting the phone in hand: clear of the camera, a fuller room on a tall
# screen, and larger Keeper layers only where they show. Every size here is a
# test's own; the game knows none of them.

const SAVE := "user://screen-fit-test.json"
var checks := 0
var failures := 0
var app: Control

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _initialize() -> void:
	call_deferred("run")

func settle(frames: int = 5) -> void:
	for frame in frames: await process_frame

func clean() -> void:
	for suffix in ["", ".bak", ".tmp", ".keeper-draft", ".keeper-draft.tmp", ".animal-draft", ".atelier-draft"]: DirAccess.remove_absolute(SAVE + suffix)

func inset_checks() -> void:
	var window := Vector2i(1440, 3120)
	var logical := Vector2(540, 1170)
	check(MoonSafeArea.insets(window, Rect2i(0, 0, 1440, 3120), logical) == MoonSafeArea.none(), "A phone without a cutout changes nothing")
	var hole := MoonSafeArea.insets(window, Rect2i(0, 120, 1440, 3000), logical)
	check(is_equal_approx(hole.top, 45.0) and hole.bottom == 0.0 and hole.left == 0.0 and hole.right == 0.0, "A hole at the top holds back the top only: " + str(hole))
	check(MoonSafeArea.insets(window, Rect2i(0, 120, 1440, 2000), logical).bottom == 0.0, "An open keyboard is not a cutout")
	check(MoonSafeArea.insets(Vector2i(1440, 3000), Rect2i(0, 120, 1440, 3000), logical) == MoonSafeArea.none(), "A window already placed below the camera needs no more room")
	check(MoonSafeArea.insets(window, Rect2i(), logical) == MoonSafeArea.none() and MoonSafeArea.insets(Vector2i.ZERO, Rect2i(0, 1, 2, 3), logical) == MoonSafeArea.none(), "No answer yet means no change")
	check(MoonSafeArea.margin(24, 0.0) == 24 and MoonSafeArea.margin(24, 10.0) == 24 and MoonSafeArea.margin(24, 45.0) == 53, "The usual margin is kept wherever it already clears the camera")

func shape(size: Vector2i, cutout: int) -> void:
	MoonSafeArea.trial = Rect2i(0, cutout, size.x, size.y - cutout) if cutout else Rect2i()
	root.size = size
	await settle()
	app.check_safe_area()
	app.close_overlay()
	app.show_page("Home")
	await settle()

func room() -> Control:
	return app.content.get_node("Room")

func layout_checks() -> void:
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	root.add_child(app)
	await settle()
	for key in ["music", "ambience", "sfx"]: app.state.value.settings[key] = 0.0
	app.audio.apply_settings(app.state.value.settings)
	await shape(Vector2i(540, 960), 0)
	check(app.body.get_global_rect().position == Vector2(20, 24), "Without a cutout the page starts where it always did")
	check(room().size.y == 440.0, "A short screen keeps the room's original size")
	await shape(Vector2i(540, 1170), 0)
	var painted := room().size.x * 600.0 / 540.0
	check(room().size.y >= painted - 1.0 and room().size.y <= painted + 12.0, "On a tall screen the room fills the column: %s" % str(room().size))
	await shape(Vector2i(540, 1170), 49)
	check(app.body.get_global_rect().position.y >= 49.0 + MoonSafeArea.GAP - 1.0, "The page header is clear of the camera")
	app.show_settings()
	await settle()
	var dialog_top: float = (app.dialog_margin.get_child(0) as Control).get_global_rect().position.y
	check(dialog_top >= 49.0, "A dialog's title is clear of the camera: %.1f" % dialog_top)
	MoonSafeArea.trial = Rect2i()
	app.check_safe_area()
	await settle()
	check((app.dialog_margin.get_child(0) as Control).get_global_rect().position.y == 28.0, "An open dialog follows when the phone changes its answer")
	app.close_overlay()
	await settle()
	app.check_safe_area()
	app.apply_safe_area()
	check(app.body.get_global_rect().position.y == 24.0, "A closed dialog leaves nothing behind")
	app.show_page("Decor")
	await settle()
	var bar: VScrollBar = app.scroll.get_v_scroll_bar()
	check(bar.visible and bar.size.x == 8.0, "The scrollbar takes no more width than before: %s" % str(bar.size))
	await shape(Vector2i(540, 960), 0)

func portrait_checks() -> void:
	var look: Dictionary = MoonKeeperCatalog.new().default_appearance()
	var asked: Array = []
	var emblem := "res://assets/ui/icon-main-v2.svg"
	var make := func(height: float, detailed: bool, patient: bool) -> MoonKeeperPortrait:
		var portrait := MoonKeeperPortrait.new()
		portrait.detailed = detailed
		portrait.patient = patient
		portrait.large_source = func(path: String) -> String:
			asked.append(path)
			return emblem
		portrait.size = Vector2(height * 0.8, height)
		portrait.set_appearance(look)
		root.add_child(portrait)
		return portrait
	var sharpened := func(portrait: MoonKeeperPortrait) -> int:
		return portrait.canvas.get_children().filter(func(image: Node) -> bool: return image.texture.resource_path == emblem).size()
	var small: MoonKeeperPortrait = make.call(700.0, true, false)
	check(asked.is_empty() and sharpened.call(small) == 0, "A portrait drawn near its own size keeps the ordinary layers")
	small.size = Vector2(1120, 1400)
	await settle()
	check(sharpened.call(small) == small.canvas.get_child_count(), "The same portrait drawn much larger takes every larger copy")
	asked.clear()
	var plain: MoonKeeperPortrait = make.call(1400.0, false, false)
	check(asked.is_empty() and sharpened.call(plain) == 0, "Only a portrait shown for its own sake asks for larger copies")
	var waiting: MoonKeeperPortrait = make.call(1400.0, true, true)
	check(not waiting.awaited.is_empty() and sharpened.call(waiting) == 0, "On screen, the ordinary layers show first")
	for frame in 200:
		if waiting.awaited.is_empty(): break
		await process_frame
	check(sharpened.call(waiting) == waiting.canvas.get_child_count(), "Then the whole face sharpens together")
	var left: MoonKeeperPortrait = make.call(1400.0, true, true)
	left.free()
	for portrait in [small, plain, waiting]: portrait.free()
	var live := MoonKeeperPortrait.new()
	live.detailed = true
	live.size = Vector2(1120, 1400)
	live.set_appearance(look)
	root.add_child(live)
	await settle()
	check(not live.has_meta("large") and live.awaited.is_empty() and sharpened.call(live) == 0, "A pack without larger copies draws as before")
	live.free()

func pack_checks() -> void:
	check(MoonKeeperPackCheck.new().check_import_caps(MoonKeeperCatalog.new().data).is_empty(), "The live pack still passes its import limits")
	check(MoonKeeperPortrait.large_copy("res://assets/ui/home.svg") == "", "No larger copy is invented")

func run() -> void:
	clean()
	inset_checks()
	await layout_checks()
	await portrait_checks()
	pack_checks()
	MoonSafeArea.trial = Rect2i()
	app.audio.stop_all()
	app.queue_free()
	await create_timer(0.3).timeout
	clean()
	print("SCREEN FIT: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)
