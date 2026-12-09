extends SceneTree

# Every page must fit the 540 px portrait design width. Button text does not
# wrap, so one long label widens the whole app; on the phone that pushed the
# Journal, its settings button and the Decor tab past the right edge.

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

func settle() -> void:
	for frame in 4:
		await process_frame

func fits(label: String) -> void:
	await settle()
	# The right edge of every visible control, and the widest leaf, which is
	# usually the cause.
	var right := 0.0
	var widest := ""
	var best := 0.0
	for node in root.find_children("*", "Control", true, false):
		var control := node as Control
		if not control.is_visible_in_tree(): continue
		right = maxf(right, control.get_global_rect().end.x)
		if not control is Container and control.get_combined_minimum_size().x > best:
			best = control.get_combined_minimum_size().x
			widest = "%s '%s' (%d px)" % [control.name, str(control.get("text")).left(60), int(best)]
	check(right <= 541.0, "%s fits 540 px (right edge %d px; widest leaf %s)" % [label, int(right), widest])

func run() -> void:
	root.size = Vector2i(540, 960)
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = "user://test-page-width.json"
	for suffix in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(app.save_path + suffix)
	root.add_child(app)
	await settle()
	for key in ["music", "ambience", "sfx"]: app.state.value.settings[key] = 0.0
	app.audio.apply_settings(app.state.value.settings)
	app.audio.stop_all()
	await fits("Opening")
	app.begin_tutorial()
	await fits("First Keeper choice")
	app.choose_first_keeper("celestial")
	await fits("Home after the opening")
	app.show_tutorial()
	await fits("Field guide")
	app.finish_guide()
	await fits("First board")
	# A household well under way: every page with its fullest content.
	var value: Dictionary = app.state.value
	value.tutorial = 6
	for familiar in app.catalog.section("familiars"): value.familiars.append(familiar.id)
	value.board[0] = "botanical_1"
	value.board[1] = "botanical_1"
	for page in ["Home", "Wander", "Forage", "Craft", "Grimoire", "Decor", "Journal", "Collections", "Atelier"]:
		app.show_page(page, true)
		await fits(page)
	app.wander_view.visit("meadow")
	await fits("Place")
	app.show_page("Decor", true)
	app.sanctuary_view.open_nook("wall", "")
	await fits("Nook dialog")
	app.close_overlay()
	app.show_page("Atelier", true)
	app.atelier_view.keeper_view.open_keeper("")
	for key in MoonKeeperView.CATEGORIES:
		app.atelier_view.keeper_view.category(key)
		await fits("Keeper editor · " + key)
	print("PAGE WIDTH: %d checks; %d failures" % [checks, failures])
	app.atelier_view.keeper_view.flush()
	app.audio.stop_all()
	app.queue_free()
	await settle()
	for suffix in ["", ".bak", ".tmp", ".keeper-draft"]: DirAccess.remove_absolute("user://test-page-width.json" + suffix)
	quit(1 if failures > 0 else 0)
