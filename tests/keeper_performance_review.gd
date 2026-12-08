extends SceneTree

# Native desktop timing/resource review for the Keeper Sketchbook and editor.
# Measures this workstation only; it is not phone, GPU-memory or thermal proof.
# Run under the agent lease with a renderer (no --headless) for real draws.

var app: Control
var report := {}

func frame() -> void:
	await process_frame
	await process_frame

func _initialize() -> void:
	call_deferred("run")

func usec(start: int) -> float:
	return (Time.get_ticks_usec() - start) / 1000.0

func run() -> void:
	root.size = Vector2i(540, 960)
	var path := "user://test-keeper-performance.json"
	for suffix in ["", ".bak", ".tmp", ".keeper-draft", ".keeper-draft.tmp"]: DirAccess.remove_absolute(path + suffix)
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = path
	root.add_child(app)
	app.close_overlay()
	await frame()
	var keepers: MoonKeeperCatalog = app.atelier.keepers
	var looks: Array = []
	for look in keepers.data.review_looks:
		if app.atelier.keeper_owned(look.appearance): looks.append(look)
	report.owned_review_looks = looks.size()
	report.renderer = RenderingServer.get_video_adapter_name()
	report.texture_mib_home = Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0
	# Single portrait assembly cost.
	var probe := MoonKeeperPortrait.new()
	root.add_child(probe)
	var samples: Array = []
	for i in 30:
		var start := Time.get_ticks_usec()
		probe.set_appearance(looks[i % looks.size()].appearance)
		samples.append(usec(start))
	samples.sort()
	report.portrait_set_ms_median = samples[samples.size() / 2]
	report.portrait_layers = probe.canvas.get_child_count()
	probe.queue_free()
	await frame()
	# Sketchbook build time with growing libraries.
	for count in [1, 12, 32, 64]:
		while app.state.value.atelier.keeper_designs.size() < count:
			var n: int = app.state.value.atelier.keeper_designs.size()
			var saved: Dictionary = app.atelier.save_keeper("", "Perf %d" % n, "", looks[n % looks.size()].appearance)
			if not saved.ok:
				push_error("perf save refused: " + str(saved.message))
				quit(1)
				return
		var start := Time.get_ticks_usec()
		app.show_page("Atelier")
		var build := usec(start)
		await frame()
		var with_draw := usec(start)
		print("progress sketchbook ", count)
		report["sketchbook_%d_build_ms" % count] = build
		report["sketchbook_%d_first_frames_ms" % count] = with_draw
		report["sketchbook_%d_nodes" % count] = Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
		report["sketchbook_%d_texture_mib" % count] = Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0
	# Editor tap: one choice rebuilds the page and both previews.
	var view: MoonKeeperView = app.atelier_view.keeper_view
	view.open_keeper("")
	await frame()
	var taps: Array = []
	var options := ["rear_waves", "rear_bob", "rear_crop", "rear_curls"]
	for i in 24:
		var start := Time.get_ticks_usec()
		view.choose_part("rear_hair", options[i % options.size()])
		await process_frame
		taps.append(usec(start))
	taps.sort()
	report.editor_tap_ms_median = taps[taps.size() / 2]
	report.editor_tap_ms_max = taps[-1]
	report.editor_nodes = Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	view.leave("Home")
	await frame()
	report.home_nodes_after = Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	report.texture_mib_after = Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0
	report.static_memory_mib = Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0
	print("KEEPER PERFORMANCE: " + JSON.stringify(report))
	app.audio.stop_all()
	await create_timer(0.15).timeout
	app.queue_free()
	await frame()
	for suffix in ["", ".bak", ".tmp", ".keeper-draft", ".keeper-draft.tmp"]: DirAccess.remove_absolute(path + suffix)
	quit(0)
