extends SceneTree

# Large-catalogue readiness (M4): how the Keeper creator scales when the
# catalogue grows to 5x, 10x and 20x the shipped number of parts, using an
# in-memory synthetic fixture (MoonLargeCatalogFixture). Nothing is written
# to content/; the save is an isolated user:// test file.
#
# Headless: these are CPU timings for parsing, validation, page building,
# layout and lookups on this workstation. They are not GPU, phone or thermal
# measurements, and the fixture reuses shipped layer files, so texture memory
# here is not painted-catalogue memory.

const FACTORS := [1, 5, 10, 20]
const SAVE := "user://test-large-catalog.json"

var report := {}
var failures := 0

func check(ok: bool, text: String) -> void:
	if not ok:
		failures += 1
		print("FAIL: " + text)

func _initialize() -> void:
	call_deferred("run")

func usec(start: int) -> float:
	return (Time.get_ticks_usec() - start) / 1000.0

func median(values: Array) -> float:
	var sorted := values.duplicate()
	sorted.sort()
	return sorted[sorted.size() / 2]

func clean() -> void:
	for suffix in ["", ".bak", ".tmp", ".keeper-draft", ".keeper-draft.tmp", ".draft", ".draft.tmp"]:
		DirAccess.remove_absolute(SAVE + suffix)

func run() -> void:
	root.size = Vector2i(540, 960)
	for factor in FACTORS:
		var row := await measure(factor)
		report["x%d" % factor] = row
		print("progress x%d %s" % [factor, JSON.stringify(row)])
	MoonKeeperCatalog.shared = {}
	clean()
	# Growth from 1x to 20x, per measurement: what dominates at scale.
	var first: Dictionary = report.x1
	var last: Dictionary = report["x%d" % FACTORS[-1]]
	check(last.hair_tap_ms_median < 250.0, "A hair choice at 20x stays under 250 ms on this workstation (got %.1f)" % last.hair_tap_ms_median)
	check(last.cycle_nodes_growth <= 2, "Twenty create/edit/save cycles leak no nodes (growth %d)" % last.cycle_nodes_growth)
	print("LARGE CATALOG: ", JSON.stringify(report))
	print("LARGE CATALOG: parts %d -> %d; hair tap %.1f -> %.1f ms; validate %.1f -> %.1f ms; %d failures; host CPU only, not phone/GPU" % [first.parts, last.parts, first.hair_tap_ms_median, last.hair_tap_ms_median, first.validate_ms, last.validate_ms, failures])
	# The audio server releases the last app's stream playbacks on its own
	# thread; quitting the same frame intermittently reported them as leaked.
	await create_timer(0.3).timeout
	quit(1 if failures else 0)

func measure(factor: int) -> Dictionary:
	var row := {}
	var fixture := MoonLargeCatalogFixture.build(factor, mini(factor, 4))
	row.parts = fixture.parts.size()
	row.palettes = fixture.palettes.size()
	var text := JSON.stringify(fixture)
	row.json_kib = text.length() / 1024.0
	var start := Time.get_ticks_usec()
	var parsed: Variant = JSON.parse_string(text)
	row.parse_ms = usec(start)
	MoonKeeperCatalog.shared = parsed
	var catalog := MoonKeeperCatalog.new()
	start = Time.get_ticks_usec()
	var errors := catalog.validate()
	row.validate_ms = usec(start)
	check(errors.is_empty(), "x%d fixture validates: %s" % [factor, str(errors.slice(0, 3))])
	clean()
	start = Time.get_ticks_usec()
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	root.add_child(app)
	app.close_overlay()
	await process_frame
	row.app_ready_ms = usec(start)
	var view: MoonKeeperView = app.atelier_view.keeper_view
	app.show_page("Atelier")
	await process_frame
	start = Time.get_ticks_usec()
	view.open_keeper("")
	await process_frame
	row.editor_open_ms = usec(start)
	# Category switches: each rebuilds the editor page.
	var switches := {}
	for key in MoonKeeperView.CATEGORIES:
		start = Time.get_ticks_usec()
		view.category(key)
		await process_frame
		switches[key] = usec(start)
		if key == "Hair": row.hair_nodes = Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
		if key == "Colors": row.colours_nodes = Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	row.tab_ms = switches
	row.tab_ms_max = switches.values().max()
	# A choice at the far end of the longest hair list, then back.
	view.category("Hair")
	await process_frame
	var far := MoonLargeCatalogFixture.far_choice(fixture, "rear_hair")
	var taps: Array = []
	for i in 10:
		start = Time.get_ticks_usec()
		view.choose_part("rear_hair", far if i % 2 == 0 else "rear_waves")
		await process_frame
		taps.append(usec(start))
	row.hair_tap_ms_median = median(taps)
	row.hair_tap_ms_max = taps.max()
	# Scrolling the long Hair page: layout cost per step (no draw headless).
	var scroll: ScrollContainer = app.scroll
	await process_frame
	var bar := scroll.get_v_scroll_bar()
	row.hair_page_px = int(bar.max_value)
	var steps: Array = []
	for i in 20:
		start = Time.get_ticks_usec()
		scroll.scroll_vertical = int(bar.max_value * (i + 1) / 20.0)
		await process_frame
		steps.append(usec(start))
	row.scroll_step_ms_max = steps.max()
	scroll.scroll_vertical = 0
	# Colour changes on the Colours page.
	view.category("Colors")
	await process_frame
	var ids: Array = view.swatch_ids("hair_primary")
	row.hair_swatches = ids.size()
	var paints: Array = []
	for i in 10:
		start = Time.get_ticks_usec()
		view.choose_color("hair_primary", view.swatch_color(ids[(i * 7) % ids.size()]))
		await process_frame
		paints.append(usec(start))
	row.colour_tap_ms_median = median(paints)
	view.leave("Atelier")
	await process_frame
	# Repeated create, edit and save: time per cycle, and whether nodes or
	# memory keep growing once the Sketchbook is warm.
	var cycles: Array = []
	var nodes_before := 0
	var memory_before := 0.0
	for i in 24:
		if i == 4:
			nodes_before = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
			memory_before = Performance.get_monitor(Performance.MEMORY_STATIC)
		start = Time.get_ticks_usec()
		view.open_keeper("")
		await process_frame
		view.choose_part("rear_hair", MoonLargeCatalogFixture.far_choice(fixture, "rear_hair"))
		view.choose_part("clothing", MoonLargeCatalogFixture.far_choice(fixture, "clothing"))
		view.save("Atelier")
		await process_frame
		cycles.append(usec(start))
		# Keep the Sketchbook a constant size, so growth means a leak rather
		# than more saved Keepers on the page.
		if i >= 4:
			var designs: Array = app.state.value.atelier.keeper_designs
			view.delete_keeper(designs[-1].id)
			await process_frame
	await process_frame
	row.cycle_ms_median = median(cycles)
	row.cycle_nodes_growth = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)) - nodes_before
	row.cycle_static_mib_growth = (Performance.get_monitor(Performance.MEMORY_STATIC) - memory_before) / 1048576.0
	# Sketchbook with 32 Keepers built from far-end choices.
	while app.state.value.atelier.keeper_designs.size() < 32:
		var look: Dictionary = catalog.default_appearance()
		look.parts.rear_hair = MoonLargeCatalogFixture.far_choice(fixture, "rear_hair")
		var saved: Dictionary = app.atelier.save_keeper("", "Scale %d" % app.state.value.atelier.keeper_designs.size(), "", look)
		if not saved.ok:
			check(false, "x%d sketchbook save: %s" % [factor, saved.message])
			break
	start = Time.get_ticks_usec()
	app.show_page("Atelier")
	await process_frame
	row.sketchbook_32_ms = usec(start)
	row.static_mib = Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0
	# Stop the music first, so no stream is still playing when the app goes.
	app.audio.stop_all()
	app.queue_free()
	await process_frame
	await process_frame
	return row
