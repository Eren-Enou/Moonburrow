extends SceneTree

# A long evening, quickly: two hours' worth of creating, reading, arranging
# and wandering with a full sketchbook, in a few rounds. After the first
# round everything that is kept on purpose (pictures, sounds) has been made;
# after that nothing may pile up: objects, nodes, resources or memory.
# Desktop and headless: counts and CPU, not a phone's memory or frames.

const SAVE := "user://long-session.json"
const ROUNDS := 5
var held_count := 0
var held_size := 0.0
var checks := 0
var failures := 0
var app: Control
var times := {}

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func clean() -> void:
	for file in DirAccess.get_files_at("user://"):
		if file.begins_with(SAVE.get_file()): DirAccess.remove_absolute(ProjectSettings.globalize_path("user://" + file))

func settle(frames: int = 3) -> void:
	for frame in frames: await process_frame

# How long the step itself holds up the game, in this process.
func timed(label: String, action: Callable) -> void:
	var started := Time.get_ticks_usec()
	action.call()
	var spent := (Time.get_ticks_usec() - started) / 1000.0
	if not times.has(label): times[label] = []
	times[label].append(spent)
	await settle()

func _initialize() -> void:
	call_deferred("run")

func counts() -> Dictionary:
	return {"objects": int(Performance.get_monitor(Performance.OBJECT_COUNT)), "nodes": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), "resources": int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
		"orphans": int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)), "kib": int(Performance.get_monitor(Performance.MEMORY_STATIC) / 1024.0)}

func evening(round: int) -> void:
	for page in ["Home", "Forage", "Craft", "Grimoire", "Decor", "Wander", "Journal", "Atelier"]: await timed("page " + page, app.show_page.bind(page))
	held_count = MoonUI.kept.size()
	held_size = 0.0
	for path in MoonUI.kept: held_size = held_size + MoonUI.kept[path].get_width() * MoonUI.kept[path].get_height() * 4 / 1048576.0
	var view: MoonKeeperView = app.atelier_view.keeper_view
	var keepers: Array = app.state.value.atelier.keeper_designs
	await timed("open a Keeper", view.open_keeper.bind(str(keepers[round % keepers.size()].id)))
	check(MoonUI.kept.is_empty(), "The editor holds no friend or treasure")
	var palette: Array = app.atelier.keepers.data.palettes.values()
	for index in 60: await timed("choose a colour", view.choose_color.bind("hair_primary" if index % 2 else "cloth_primary", palette[(index * 7 + round) % palette.size()]))
	var parts: Array = app.atelier.keepers.data.parts.filter(func(part: Dictionary) -> bool: return part.starter)
	for index in 60:
		var part: Dictionary = parts[(index * 5 + round) % parts.size()]
		await timed("choose a piece", view.choose_part.bind(part.slot, part.id))
	for index in 20: await timed("undo", view.undo)
	for index in 10: await timed("redo", view.redo)
	view.discard_and_leave("Atelier") if view.has_method("discard_and_leave") else view.draft.discard()
	app.close_overlay()
	await timed("the full sketchbook", app.show_page.bind("Atelier"))
	var scroll := app.find_children("*", "ScrollContainer", true, false).filter(func(node: Node) -> bool: return (node as ScrollContainer).is_visible_in_tree() and (node as ScrollContainer).get_v_scroll_bar().max_value > 2000.0)
	var drawn := func() -> Array: return app.content.find_children("KeeperThumb_*", "", true, false)
	check(scroll.size() == 1 and drawn.call().size() >= 9, "The first Keepers are there at once: %d" % drawn.call().size())
	var most := 0
	var met := {}
	for step in 40:
		for item in scroll: item.scroll_vertical = step * 300
		await settle(2)
		most = maxi(most, drawn.call().size())
		for picture in drawn.call(): met[str(picture.name)] = true
		for place in app.content.find_children("KeeperThumbOpen_*", "", true, false):
			var seen: bool = (place as Control).get_global_rect().intersects(scroll[0].get_global_rect()) if not scroll.is_empty() else false
			if seen and place.get_child_count() == 0: check(false, "No empty place is ever on the screen")
	check(met.size() == 64 and most <= 36, "Every Keeper is met on the way down, and never more than %d are drawn" % most)
	for familiar in app.catalog.section("familiars"):
		await timed("a friend's page", app.show_profile.bind(familiar.id))
		app.close_overlay()
	for item in app.tales.data.tales:
		await timed("a tale's memory", app.tales_view.remember.bind(item.id))
		app.close_overlay()
	app.show_page("Decor")
	for index in 12:
		await timed("place a treasure", app.place.bind("wall", "crescent_mirror" if index % 2 else "", true))
	for light in app.sanctuary.data.atmospheres: await timed("change the light", app.choose_atmosphere.bind(light.id))
	app.show_page("Home")
	for familiar in app.catalog.section("familiars"):
		var heart: Node = app.content.find_child("Content_" + familiar.id, true, false)
		if heart: await timed("speak to a friend", app.interact.bind(familiar.id, heart.get_parent()))
	app.close_overlay()
	await settle(20)

func run() -> void:
	root.size = Vector2i(540, 960)
	clean()
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	root.add_child(app)
	await settle()
	app.close_overlay()
	var value: Dictionary = app.state.value
	value.tutorial = 6
	value.familiars = app.catalog.section("familiars").map(func(entry: Dictionary) -> String: return str(entry.id))
	value.owned_decor = app.catalog.section("decorations").map(func(entry: Dictionary) -> String: return str(entry.id))
	value.journal.done = app.journal.data.projects.map(func(entry: Dictionary) -> String: return str(entry.id))
	for place in app.wandering.data.locations: value.wander.found.append_array(place.points.map(func(entry: Dictionary) -> String: return str(entry.id)))
	value.wander.palettes = app.wandering.data.palettes.keys()
	value.wander.notes = app.wandering.data.notes.map(func(entry: Dictionary) -> String: return str(entry.id))
	for item in app.tales.data.tales: value.tales.done[item.id] = {"picks": {}}
	var looks: Array = app.atelier.keepers.data.review_looks.filter(func(look: Dictionary) -> bool: return app.atelier.keepers.valid_appearance(look.appearance, []))
	for index in 64: value.atelier.keeper_designs.append({"id": "%032x" % (index + 1), "name": "Keeper %d" % index, "notes": "", "appearance": looks[index % looks.size()].appearance.duplicate(true), "revision": 1})
	check(app.store.save(app.state), "A full sanctuary to live in")
	var seen: Array = []
	for round in ROUNDS:
		await evening(round)
		seen.append(counts())
		print("  evening %d: %s" % [round + 1, str(seen.back())])
	var warm: Dictionary = seen[1]
	var last: Dictionary = seen.back()
	var taps := 0
	for label in times: taps += times[label].size()
	check(last.nodes - warm.nodes <= 40, "Nodes do not pile up: %d then %d" % [warm.nodes, last.nodes])
	check(last.orphans <= warm.orphans and last.orphans < 20, "Nothing is left behind: %d orphans" % last.orphans)
	check(last.resources - warm.resources <= 60, "Resources do not pile up: %d then %d" % [warm.resources, last.resources])
	check(last.objects - warm.objects <= 400, "Objects do not pile up: %d then %d" % [warm.objects, last.objects])
	# Godot itself keeps about 40 bytes for every node ever made, taken in ever
	# larger steps; a loop of plain empty Controls shows the same. Anything the
	# game kept would be far more than that.
	check(last.kib - warm.kib < 6 * 1024, "Memory settles: %d KiB then %d KiB" % [warm.kib, last.kib])
	check(held_count >= 20 and held_size < 40.0, "The pictures held between pages stay few: %d, %.0f MB" % [held_count, held_size])
	print("  %d pictures held between pages, %.0f MB" % [held_count, held_size])
	print("  %d actions. Time each holds the game here (middle / worst, ms):" % taps)
	for label in times:
		var list: Array = times[label]
		list.sort()
		print("    %-22s %6.1f / %6.1f   (%d)" % [label, list[list.size() / 2], list.back(), list.size()])
	app.audio.stop_all()
	app.queue_free()
	await create_timer(0.4).timeout
	check(MoonUI.kept.is_empty(), "They are let go of with the game")
	clean()
	print("LONG SESSION: %d checks; %d failures; desktop, headless" % [checks, failures])
	quit(1 if failures else 0)
