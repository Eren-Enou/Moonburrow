extends SceneTree

# Every tale, played from its offer to its memory with real touches on the
# real pages, at three phones' shapes. It checks that
# - a hurried double tap does what one tap does, and no page goes by unread;
# - what a page is waiting for is on the screen when the page opens;
# - nothing is cut off at the sides, and everything is large enough to tap.
# It cannot say whether any of it is a pleasure to read.
#
# With a picture folder (through tools/viewport_review.py --script, which keeps
# the window hidden) it draws every page instead, at the one size given:
#   ... --script tests/tale_walk_test.gd -- WIDTH HEIGHT OUT_DIR [CUTOUT [TALE,...]]

const SAVE := "user://tale-walk.json"
# Width and height in pixels, and what the camera keeps.
const PHONES := {"moto-g": [720, 1600, 64], "s26-ultra": [1440, 3120, 130], "short": [720, 1280, 0]}
# A name as long as a name may be.
const LONG := "Wwwwwwww Mmmmmmmm Wwwwwwww Mmmmmmmm Wwww"
# What each tale is answered, where the first answer will not do.
const WANTED := ["TaleOption_button_table_dreamcap_tea", "TaleAnswer_hex_spell_what_to_call_it_own"]

var app: Control
var checks := 0
var failures := 0
var out := ""
var phone := ""
var pages: Array = []

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _initialize() -> void:
	call_deferred("run")

func settle(frames: int = 4) -> void:
	for index in frames: await process_frame

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var only: Array = []
	if args.size() >= 3:
		out = args[2]
		if args.size() > 4 and not args[4].is_empty(): only = Array(args[4].split(","))
		phone = "%sx%s" % [args[0], args[1]]
		await fit(int(args[0]), int(args[1]), int(args[3]) if args.size() > 3 else 0)
		for tale in MoonTales.shared_data().tales:
			if only.is_empty() or tale.id in only: await walk(str(tale.id), 1)
		var done := FileAccess.open(out.path_join("report.json"), FileAccess.WRITE)
		done.store_string(JSON.stringify(pages, "  "))
		done.close()
		await create_timer(0.4).timeout
		quit()
		return
	else:
		await fit(720, 1600, 64)
		await opening()
		for name in PHONES:
			phone = name
			await fit(PHONES[name][0], PHONES[name][1], PHONES[name][2])
			for tale in MoonTales.shared_data().tales:
				var once := await walk(str(tale.id), 1)
				if name != "moto-g": continue
				var twice := await walk(str(tale.id), 2)
				check(once == twice, "%s: tapped twice, it reads as it does tapped once.\n  once:  %s\n  twice: %s" % [tale.id, "\n         ".join(once), "\n         ".join(twice)])
	print("TALE WALK: %d checks, %d failures" % [checks, failures])
	# Let the mixer finish before the engine is taken down.
	await create_timer(0.4).timeout
	quit(1 if failures else 0)

func fit(width: int, height: int, cutout: int) -> void:
	root.borderless = true
	root.size = Vector2i(width, height)
	MoonSafeArea.trial = Rect2i(0, cutout, width, height - cutout) if cutout > 0 else Rect2i()
	await settle()

# The very first pages, for somebody whose finger bounces: the way on and
# "Decide later" are in one place, and so are it and the buttons beneath.
func opening() -> void:
	for suffix in ["", ".bak", ".tmp", ".keeper-draft"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE + suffix))
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	root.add_child(app)
	await settle(8)
	await press_at(app.overlay.find_child("DialogAction", true, false), 2)
	check(is_instance_valid(app.overlay) and app.overlay.find_child("FirstKeeper", true, false) != null, "Opened with a double tap, the island still asks who keeps it")
	await press_at(app.overlay.find_child("FirstLook_*", true, false), 2)
	check(app.state.value.atelier.keeper_designs.size() == 1 and app.page == "Home" and not is_instance_valid(app.overlay), "One Keeper is made, and it ends at home")
	# Outside dialogs, quick taps are as many taps.
	app.show_page("Forage")
	await settle()
	for time in 2: await press_at(app.content.find_child("ForageButton", true, false) if app.content.find_child("ForageButton", true, false) != null else texted("Forage +1"), 1, 0.05)
	check(app.state.value.board.filter(func(id: String) -> bool: return not id.is_empty()).size() == 2, "Foraging quickly forages twice")
	app.show_settings()
	await settle()
	await press_at(app.overlay.find_child("DialogAction", true, false), 2)
	check(app.page == "Forage" and not is_instance_valid(app.overlay), "Closing a page does not press what was beneath it: " + app.page)
	app.audio.stop_all()
	app.queue_free()
	app = null
	await settle(6)

func texted(text: String) -> Button:
	for node in app.find_children("*", "Button", true, false):
		if node.is_visible_in_tree() and node.text == text: return node
	return null

# A home with everyone in it and something of each kind brewed.
func begin() -> void:
	for suffix in ["", ".bak", ".tmp", ".keeper-draft"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE + suffix))
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	root.add_child(app)
	await settle()
	app.close_overlay()
	var value: Dictionary = app.state.value
	value.tutorial = 6
	value.settings.reduced_motion = true
	for key in ["music", "ambience", "sfx"]: value.settings[key] = 0.0
	value.familiars = app.catalog.section("familiars").map(func(entry: Dictionary) -> String: return str(entry.id))
	for id in ["clover_biscuit", "dreamcap_tea", "ember_truffle", "midnight_macaron"]: value.offerings[id] = 3
	# The island's five story pages, which Nyx's tale waits for.
	for page in ["meadow_story", "ruins_story", "moss_story", "water_story", "star_story"]:
		if page not in value.wander.found: value.wander.found.append(page)
	app.store.save(app.state)
	app.show_page("Home")

func scroller() -> ScrollContainer:
	return app.overlay.find_children("*", "ScrollContainer", true, false)[0]

func buttons() -> Array:
	return scroller().find_children("*", "Button", true, false).filter(func(node: Button) -> bool: return node.is_visible_in_tree() and not node.disabled)

func named(prefix: String) -> Button:
	for node in buttons():
		if str(node.name).begins_with(prefix): return node
	return null

func words() -> String:
	return " / ".join(app.overlay.find_children("*", "Label", true, false).filter(func(label: Label) -> bool: return label.is_visible_in_tree() and not label.text.is_empty()).map(func(label: Label) -> String: return label.text))

# A finger, down and up, `times` over, as quickly as fingers go.
func tap(target: Control, times: int) -> void:
	scroller().ensure_control_visible(target)
	await settle(2)
	await press_at(target, times)
	while Time.get_ticks_msec() < app.tales_view.quiet_until: await process_frame

func press_at(target: Control, times: int, pause: float = 0.4) -> void:
	var point := root.get_stretch_transform() * target.get_global_rect().get_center()
	for time in times:
		for down in [true, false]:
			var touch := InputEventScreenTouch.new()
			touch.index = 0
			touch.position = point
			touch.pressed = down
			Input.parse_input_event(touch)
			await process_frame
		if time < times - 1: await create_timer(0.09).timeout
	await settle(4)
	# A person reads before the next tap.
	await create_timer(pause).timeout

# The one thing this page is waiting for.
func next_thing(chosen: Dictionary) -> Button:
	for wanted in WANTED:
		if named(wanted) != null and not chosen.has(wanted):
			chosen[wanted] = true
			return named(wanted)
	# A workbench: two things, a way, look, keep, go on.
	if app.overlay.find_child("Workbench", true, false) != null:
		for step in ["Specimen_crystal", "Specimen_moss", "Method_whisper", "ObserveStone", "RememberDiscovery", "OpenNotebook"]:
			if not chosen.has(step) and named(step) != null:
				chosen[step] = true
				return named(step)
	# An arrangement: the last of each category, then done.
	if named("TaleSceneOption_") != null:
		for grid in scroller().find_children("TaleSceneOptions_*", "GridContainer", true, false):
			if not chosen.has(grid.name):
				chosen[grid.name] = true
				return grid.get_child(-1)
		return named("TaleArrangeDone_")
	for prefix in ["TaleNameDone_", "DiscoveryNameDone", "TaleAccept_", "TaleBeatNext_", "TaleAnswer_", "TaleOption_", "TaleSkyShape_", "TaleSkyWake_", "TaleSkyDone_", "TaleCast_", "TaleGive_", "TaleOnward_", "TaleListen_", "TalePass_"]:
		if named(prefix) != null: return named(prefix)
	return null

# What was on each page, in order.
func walk(id: String, times: int) -> Array:
	await begin()
	var read: Array = []
	var chosen := {}
	app.tales_view.open(id)
	await settle(6)
	for step in 60:
		if not is_instance_valid(app.overlay):
			# Parts that happen elsewhere are carried on from the journal.
			if app.tales.done(id) or not app.tales.active(id): break
			var stage: Dictionary = app.tales.stage(id)
			if stage.type == "give": app.tales_view.advance(id, app.tales.offerings_ready(id)[0])
			# A gather is the Journal card's: tell them, or (optional) pass it by.
			elif stage.type == "gather" and app.tales.ready(id): app.tales_view.advance(id, "")
			elif stage.type == "gather" and stage.get("optional", false): app.tales_view.after(id, app.tales.pass_by(id), false)
			else: app.tales_view.open(id)
			await settle(6)
			continue
		read.append(words())
		look(id, read.size())
		for field in app.overlay.find_children("*", "LineEdit", true, false): field.text = LONG.left(field.max_length)
		if not out.is_empty(): await picture("%s_%02d" % [id, read.size()])
		if app.tales.done(id): break
		var target := next_thing(chosen)
		if target == null:
			app.close_overlay()
			continue
		await tap(target, times)
	check(app.tales.done(id), "%s, %s: told to its end in %d pages" % [phone, id, read.size()])
	if not app.tales.done(id): return read
	app.close_overlay()
	app.tales_view.remember(id)
	await settle(6)
	read.append(words())
	look(id, read.size())
	if not out.is_empty(): await picture("%s_%02d_memory" % [id, read.size()])
	if times == 1: print("WALK %s %s: %d pages" % [phone, id, read.size()])
	app.audio.stop_all()
	app.queue_free()
	app = null
	await settle(6)
	return read

func look(id: String, number: int) -> void:
	var page := scroller()
	var area := page.get_global_rect()
	var where := "%s, %s, page %d" % [phone, id, number]
	var waiting := named("TaleBeatNext_")
	if waiting == null: waiting = named("TaleAnswer_")
	if waiting == null: waiting = named("TaleAccept_")
	if waiting == null: waiting = named("TaleArrangeDone_")
	if waiting == null: waiting = named("TaleNameDone_")
	var over := 0.0
	if waiting != null and page.scroll_vertical == 0:
		var last := waiting
		if str(waiting.name).begins_with("TaleAnswer_"):
			for node in buttons():
				if str(node.name).begins_with("TaleAnswer_"): last = node
		over = last.get_global_rect().end.y - area.end.y
		# A page may be longer than the screen, where a tale opens its
		# cupboard and says so; then it must say that there is more.
		var arriving: bool = last.name.begins_with("TaleArrangeDone_") and app.overlay.find_child("TaleReaction", true, false) == null
		if over > 0.5: check(app.overlay.find_child("MoreBelow", true, false).visible, "%s: it says there is more below" % where)
		if phone != "short" and not phone.contains("x") and not arriving and not words().contains(LONG): check(over <= 0.5, "%s: %s is on the screen without scrolling (%d past it)" % [where, last.name, over])
	var carrying: Array = app.overlay.find_children("*", "Button", true, false).filter(func(node: Button) -> bool: return node.is_visible_in_tree() and node.text.begins_with("Carry on"))
	check(carrying.size() <= 1, "%s: one button carries on, not %d" % [where, carrying.size()])
	var width := app.size.x
	for node in app.overlay.find_children("*", "Control", true, false):
		if not node.is_visible_in_tree() or not (node is Label or node is Button or node is LineEdit): continue
		var rect: Rect2 = node.get_global_rect()
		if rect.size.x > 1: check(rect.position.x >= -0.5 and rect.end.x <= width + 0.5, "%s: %s is inside the page: %s" % [where, node.name, rect])
		if node is Button: check(rect.size.y >= 55.5, "%s: %s can be tapped: %s high" % [where, node.name, rect.size.y])
	if over > 0.5 or not out.is_empty(): pages.append({"page": where, "past_the_screen": snappedf(over, 0.1), "words": words().left(160)})

func picture(name: String) -> void:
	await settle(10)
	var shown := root.get_texture().get_image()
	if shown == null or shown.is_empty(): return
	shown.convert(Image.FORMAT_RGB8)
	shown.save_png(out.path_join(name + ".png"))
	print("SHOT ", name)
