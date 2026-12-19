extends RefCounted

# The writer's desk: the real app over a throwaway save, with a page in front
# for choosing a tale, where to begin, who lives here and which tales have
# been told. Also takes the review pictures. Started by tools/tale_preview.gd.

const Walker := preload("res://tools/authoring/tale_walker.gd")
const SAVE := "user://tale-preview.json"

var tree: SceneTree
var options: Dictionary
var walker := Walker.new()
var app: Control
var chosen := ""
var telling: MoonTellingView
# Pictures already taken, so names stay in order.
var taken := 0
var out := ""

func _init(host: SceneTree, asked: Dictionary) -> void:
	tree = host
	options = asked

func settle(frames: int = 8) -> void:
	for index in frames: await tree.process_frame

func start() -> bool:
	for suffix in ["", ".bak", ".tmp", ".keeper-draft"]:
		if FileAccess.file_exists(SAVE + suffix): DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE + suffix))
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	tree.root.add_child(app)
	await settle()
	if app.content == null:
		printerr("The content does not validate, so the app did not start; `report` says why.")
		tree.quit(1)
		return false
	app.close_overlay()
	var home: Array = Array(str(options.home).split(",", false)) if options.has("home") else walker.friends()
	var finished: Array = Array(str(options.get("done", "")).split(",", false))
	var ready := walker.household(home, finished)
	for key in ["familiars", "tales", "atelier", "tutorial"]: app.state.value[key] = ready.state.value[key]
	app.state.value.settings.reduced_motion = out != ""
	for key in ["music", "ambience"]: app.state.value.settings[key] = 0.0
	app.audio.apply_settings(app.state.value.settings)
	app.store.save(app.state)
	return true

# --- At the desk ------------------------------------------------------------

func open(id: String, stage_id: String) -> void:
	if not await start(): return
	chosen = id if not id.is_empty() else str(app.tales.data.tales[0].id)
	desk()
	if not stage_id.is_empty(): begin(stage_id)
	elif not id.is_empty(): begin("")

func button(parent: Node, text: String, action: Callable, gold: bool = false) -> Button:
	var made := MoonUI.button(text, action)
	made.add_theme_font_size_override("font_size", 18)
	made.custom_minimum_size.y = 50
	if gold: made.add_theme_color_override("font_color", MoonUI.GOLD)
	parent.add_child(made)
	return made

func flow(title: String) -> HFlowContainer:
	var card := MoonUI.card(app.content)
	card.add_child(MoonUI.label(title, 20, MoonUI.GOLD))
	var row := HFlowContainer.new()
	card.add_child(row)
	return row

func desk() -> void:
	app.close_overlay()
	app.clear_content()
	app.heading("The writer’s desk", "A throwaway sanctuary. Nothing here touches a real save.")
	var tales := flow("Tale")
	for item in app.tales.data.tales: button(tales, item.name, pick.bind(str(item.id)), item.id == chosen)
	var item: Dictionary = app.tales.tale(chosen)
	var from := flow("Begin at")
	button(from, "The beginning", begin.bind(""))
	for stage in item.stages: button(from, "%s" % stage.title, begin.bind(str(stage.id)))
	var look := flow("Look at")
	button(look, "The memory", memory)
	for scene_id in scenes(item): button(look, "Every arrangement: " + str(MoonTales.scene_def(scene_id).name), gallery.bind(scene_id))
	if item.has("practice"): button(look, str(item.practice.button), func() -> void:
		remember_as_finished()
		app.tales_view.practise_with(chosen))
	var home := flow("Who lives here (tap to change)")
	for friend in walker.friends(): button(home, str(app.catalog.find_entry("familiars", friend).name), toggle_home.bind(friend), friend in app.state.value.familiars)
	var told := flow("Tales already told")
	for other in app.tales.data.tales: button(told, other.name, toggle_told.bind(str(other.id)), app.tales.done(str(other.id)))
	app.content.add_child(MoonUI.label("Gold is on. Earlier answers are the first ones; tell it from the beginning to choose your own.", 16, Color("bfb0cc")))

static func scenes(item: Dictionary) -> Array:
	var result: Array = []
	for stage in item.stages:
		if stage.has("scene") and str(stage.scene) not in result: result.append(str(stage.scene))
	if item.get("practice", {}).has("scene"): result.append(str(item.practice.scene))
	return result

func pick(id: String) -> void:
	chosen = id
	desk()

func toggle_home(friend: String) -> void:
	if friend in app.state.value.familiars: app.state.value.familiars.erase(friend)
	else: app.state.value.familiars.append(friend)
	desk()

func toggle_told(id: String) -> void:
	if app.tales.done(id): app.tales.record().done.erase(id)
	else: app.tales.record().done[id] = Walker.finished_record(app.tales.tale(id))
	desk()

func begin(stage_id: String) -> void:
	telling = MoonTellingView.new(app, app.tales, chosen, desk)
	if stage_id.is_empty():
		telling.begin_telling()
		return
	(telling.domain as MoonTelling).begin_at(stage_id, Walker.before(app.tales.tale(chosen), stage_id))
	telling.open(chosen)

func remember_as_finished() -> void:
	if not app.tales.done(chosen): app.tales.record().done[chosen] = Walker.finished_record(app.tales.tale(chosen))

func memory() -> void:
	remember_as_finished()
	app.tales_view.remember(chosen, desk)

# Every arrangement of a scene, drawn by the game itself, a page at a time.
func gallery(scene_id: String, page: int = 0, each: int = 8) -> void:
	var scene := MoonTales.scene_def(scene_id)
	var all := Walker.arrangements(scene, true)
	var pages := ceili(all.size() / float(each))
	var box: VBoxContainer = app.linked("%s · %d of %d" % [scene.name, page + 1, pages], desk)
	if pages > 1: button(box, "More", gallery.bind(scene_id, (page + 1) % pages, each))
	var grid := GridContainer.new()
	grid.columns = 2
	box.add_child(grid)
	for arrangement in all.slice(page * each, (page + 1) * each):
		var cell := VBoxContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(cell)
		cell.add_child(drawn(scene_id, arrangement, 150))
		cell.add_child(MoonUI.label(" · ".join(arrangement.keys().map(func(category: String) -> String:
			var part: Dictionary = arrangement[category]
			return str(MoonTales.scene_option(scene, category, part.option).name) + (" (%s)" % part.color if not str(part.color).is_empty() else ""))), 14, Color("bfb0cc")))

# One arrangement, as the tale that owns the scene would show it.
func drawn(scene_id: String, arrangement: Dictionary, height: float) -> Control:
	var owner := ""
	for item in app.tales.data.tales:
		if scene_id in scenes(item): owner = str(item.id)
	var paper := MoonTelling.new(app.tales, owner)
	paper.record().active[owner] = {"stage": paper.tale(owner).stages[0].id, "picks": {}, "scenes": {scene_id: arrangement}}
	var phases: Array = MoonTales.scene_def(scene_id).get("growth", [])
	return MoonTalesView.new(app, paper).picture(owner, scene_id, height, "", {}, str(phases.back().id) if not phases.is_empty() else "")

# --- Review pictures ----------------------------------------------------------

func shots(id: String) -> void:
	out = str(options.out)
	var size := str(options.get("size", "720x1600")).split("x")
	tree.root.borderless = true
	tree.root.size = Vector2i(int(size[0]), int(size[1]))
	await settle()
	if not await start(): return
	for item in app.tales.data.tales:
		if id.is_empty() or item.id == id: await tale_shots(str(item.id))
	var summary := FileAccess.open(out.path_join("report.json"), FileAccess.WRITE)
	summary.store_string(JSON.stringify({"pictures": taken, "size": options.get("size", "")}))
	summary.close()
	app.audio.stop_all()
	app.queue_free()
	await tree.create_timer(0.3).timeout
	tree.quit()

func shot(label: String) -> void:
	await settle(10)
	# Whatever is below the fold gets a second picture.
	for part in 4:
		taken += 1
		await RenderingServer.frame_post_draw
		tree.root.get_texture().get_image().save_png(out.path_join("%s%s.png" % [label, "" if part == 0 else "_below%d" % part]))
		if not is_instance_valid(app.overlay): return
		var found: Array = app.overlay.find_children("*", "ScrollContainer", true, false)
		if found.is_empty(): return
		var before: int = found[0].scroll_vertical
		found[0].scroll_vertical += int(found[0].size.y * 0.85)
		await settle(4)
		if found[0].scroll_vertical - before < 8: return

func tale_shots(id: String) -> void:
	chosen = id
	var item: Dictionary = app.tales.tale(id)
	begin("")
	await shot("%s_00_opening" % id)
	for index in item.stages.size():
		var stage: Dictionary = item.stages[index]
		var label := "%s_%02d_%s" % [id, index + 1, stage.id]
		begin(str(stage.id))
		await shot(label)
		for beat_index in stage.get("beats", []).size():
			var beat: Dictionary = stage.beats[beat_index]
			if beat_index > 0:
				begin(str(stage.id))
				telling.converse(id, beat_index)
				await shot("%s_%s" % [label, beat.get("id", "beat%d" % beat_index)])
			for option in beat.get("options", []):
				begin(str(stage.id))
				if option.get("write", false):
					telling.write_name(id, beat_index, str(option.id))
					await shot("%s_%s_%s_writing" % [label, beat.id, option.id])
				telling.answer_beat(id, beat_index, str(option.id), Walker.OWN_NAME)
				await shot("%s_%s_%s" % [label, beat.id, option.id])
		if stage.type == "tend":
			begin(str(stage.id))
			telling.tended(id, str(stage.id))
			await shot("%s_grown" % label)
		if stage.type == "experiment":
			for way in Walker.experiments(str(stage.experiment)):
				begin(str(stage.id))
				Walker.try_out(telling.domain, id, way)
				telling.open(id)
				await shot("%s_%s_%s" % [label, way.phenomenon, way.method])
		if stage.type in ["choose", "give"]:
			for value in stage.get("options", []).map(func(option: Dictionary) -> String: return str(option.id)) + stage.get("offerings", []):
				begin(str(stage.id))
				telling.pick(id, value)
				await shot("%s_%s" % [label, value])
	begin(str(item.stages.back().id))
	(telling.domain as MoonTelling).finish(id, [])
	memory()
	await shot("%s_90_memory" % id)
	if item.has("redesign"):
		app.tales_view.visit(id)
		await shot("%s_91_visit" % id)
		app.tales_view.redesign(id)
		await shot("%s_92_redesign" % id)
		app.tales_view.preview_redesign(id)
		await shot("%s_93_preview" % id)
		app.tales_view.leave_redesign(id)
	for scene_id in scenes(item):
		var count := ceili(Walker.arrangements(MoonTales.scene_def(scene_id), true).size() / 8.0)
		for page in count:
			gallery(scene_id, page)
			await shot("%s_95_%s_%02d" % [id, scene_id, page + 1])
	app.close_overlay()
