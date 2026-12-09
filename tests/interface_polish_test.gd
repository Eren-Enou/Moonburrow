extends SceneTree

# A systematic pass over every page and the main dialogs at the phone's
# shape (540×1200 design pixels; the Moto G is 720×1600): touch targets,
# text contrast against the darkest-and-lightest surfaces text sits on,
# and reward moments that sit in the middle instead of leaving a tall gap.

# 56 design px is about 75 px on the Moto G: the smallest compact button.
const MIN_TARGET := 56.0
# Text sits on cards (INK at 92%) over the near-black page; buttons use PLUM.
const SURFACE := Color("201c2c")
const BUTTON := Color("362c44")

var checks := 0
var failures := 0
var app: Control
var worst := {}

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _initialize() -> void:
	call_deferred("run")

func settle() -> void:
	for frame in 5:
		await process_frame

static func luminance(c: Color) -> float:
	var channel := func(v: float) -> float: return v / 12.92 if v <= 0.03928 else pow((v + 0.055) / 1.055, 2.4)
	return 0.2126 * channel.call(c.r) + 0.7152 * channel.call(c.g) + 0.0722 * channel.call(c.b)

static func contrast(a: Color, b: Color) -> float:
	var la := luminance(a)
	var lb := luminance(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)

func visible_controls(under: Node) -> Array:
	return under.find_children("*", "Control", true, false).filter(func(node: Node) -> bool: return (node as Control).is_visible_in_tree())

# Buttons tall enough to tap, and every label readable on its surface.
func sweep(label: String, under: Node = null) -> void:
	await settle()
	if under == null: under = app.overlay if is_instance_valid(app.overlay) else app
	var small: Array = []
	var faint: Array = []
	for node in visible_controls(under):
		if node is Button and not (node as Button).flat:
			var button := node as Button
			if button.size.y < MIN_TARGET and button.size.x > 0.0: small.append("%s '%s' %dpx" % [button.name, button.text.left(30), int(button.size.y)])
			var ink: Color = button.get_theme_color("font_disabled_color" if button.disabled else "font_color")
			var ratio := contrast(ink, BUTTON)
			if ratio < 4.5: faint.append("button %s %.1f" % [button.name, ratio])
		elif node is Label:
			var text := node as Label
			if text.text.strip_edges().is_empty(): continue
			var ink: Color = text.get_theme_color("font_color")
			ink.a *= text.modulate.a
			var mixed := SURFACE.lerp(Color(ink.r, ink.g, ink.b), ink.a)
			var large := text.get_theme_font_size("font_size") >= 24
			var ratio := contrast(mixed, SURFACE)
			if ratio < (3.0 if large else 4.5): faint.append("'%s' %.1f" % [text.text.left(30), ratio])
			if text.size.x < 1.0 and text.autowrap_mode != TextServer.AUTOWRAP_OFF: faint.append("'%s' squeezed to zero width" % text.text.left(30))
	check(small.is_empty(), "%s: every button at least %d px tall %s" % [label, int(MIN_TARGET), str(small.slice(0, 4))])
	check(faint.is_empty(), "%s: readable text %s" % [label, str(faint.slice(0, 4))])

# A short reward moment sits in the middle: the space above its content and
# the space below it differ by less than a fifth of the free space.
func centred(label: String) -> void:
	await settle()
	var box: VBoxContainer = null
	for node in app.overlay.find_children("*", "VBoxContainer", true, false):
		if node.has_meta("moment"): box = node
	check(box != null, label + ": marked as a moment")
	if box == null: return
	var scroller := box.get_parent() as ScrollContainer
	var children: Array = box.get_children().filter(func(node: Node) -> bool: return (node as Control).visible)
	var top: float = (children[0] as Control).position.y
	var bottom: float = box.size.y - ((children[-1] as Control).position.y + (children[-1] as Control).size.y)
	var free := top + bottom
	if (children[-1] as Control).get_rect().end.y > scroller.size.y:
		check(true, label + ": long enough to scroll")
		return
	check(free < 8.0 or absf(top - bottom) < maxf(free * 0.2, 8.0), "%s: content centred (above %d px, below %d px)" % [label, int(top), int(bottom)])

func run() -> void:
	root.size = Vector2i(540, 1200)
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = "user://test-interface-polish.json"
	for suffix in ["", ".bak", ".tmp", ".keeper-draft"]: DirAccess.remove_absolute(app.save_path + suffix)
	root.add_child(app)
	await settle()
	for key in ["music", "ambience", "sfx"]: app.state.value.settings[key] = 0.0
	app.audio.apply_settings(app.state.value.settings)
	app.audio.stop_all()
	await sweep("Opening")
	app.begin_tutorial()
	await sweep("First Keeper choice")
	app.choose_first_keeper("celestial")
	app.close_overlay()
	var value: Dictionary = app.state.value
	value.tutorial = 6
	for familiar in app.catalog.section("familiars"): value.familiars.append(familiar.id)
	value.owned_decor = ["velvet_cushion", "cozy_lantern"]
	for page in ["Home", "Wander", "Forage", "Craft", "Grimoire", "Decor", "Journal", "Collections", "Atelier"]:
		app.show_page(page, true)
		await sweep(page, app.content)
	app.wander_view.visit("meadow")
	await sweep("Place", app.content)
	# Reward and story moments.
	app.show_message("A small thing", "Something short and kind.")
	await centred("A message")
	app.wander_view.look("meadow_lantern")
	await centred("A find")
	await sweep("A find")
	app.wander_view.look("meadow_lantern")
	await centred("A find seen again")
	value.journal = {"done": [], "follow": ""}
	value.placements = {"shelf": "cozy_lantern", "cushion": "velvet_cushion"}
	var ready: Array = app.journal.visible_projects().filter(func(item: Dictionary) -> bool: return app.journal.progress(item).ready)
	if not ready.is_empty():
		app.journal_view.finish_project(ready[0].id)
		await centred("A finished project")
		await sweep("A finished project")
	app.show_intro()
	await sweep("Intro")
	app.show_settings()
	await sweep("Settings")
	app.show_page("Decor", true)
	app.sanctuary_view.preview_lights("moonlit")
	await sweep("Compare lights")
	app.sanctuary_view.open_nook("wall", "")
	await sweep("Nook")
	app.close_overlay()
	app.show_discovery("velvet")
	await centred("A new familiar")
	await sweep("A new familiar")
	app.show_profile("velvet")
	await centred("A familiar's page")
	app.collections_view.show_dialog()
	await sweep("Collections dialog")
	app.wander_view.show_story()
	await sweep("The island's story")
	app.close_overlay()
	app.show_page("Atelier", true)
	app.atelier_view.open_design("")
	await sweep("Familiar editor", app.content)
	app.atelier_view.flush()
	app.show_page("Atelier", true)
	app.atelier_view.keeper_view.open_keeper("")
	for key in MoonKeeperView.CATEGORIES:
		app.atelier_view.keeper_view.category(key)
		await sweep("Keeper editor · " + key, app.content)
	app.atelier_view.keeper_view.preview_look("moth_salon")
	await centred("A look preview")
	await sweep("A look preview")
	app.close_overlay()
	app.atelier_view.keeper_view.flush()
	print("INTERFACE POLISH: %d checks; %d failures" % [checks, failures])
	app.audio.stop_all()
	app.queue_free()
	await settle()
	for suffix in ["", ".bak", ".tmp", ".keeper-draft"]: DirAccess.remove_absolute("user://test-interface-polish.json" + suffix)
	quit(1 if failures > 0 else 0)
