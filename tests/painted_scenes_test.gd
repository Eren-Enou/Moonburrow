extends SceneTree

# The prepared art taken into the game on December 15 (docs/art_integration):
# Button's painted table, Velvet's worktable and masks, Hex's bench and its
# six phenomena; and on December 17, from Codex's Phase II, the developer's
# choice: Hex's paw-fur pose, notebook page and softened ribbon, and Button's
# three poses. What it checks: every file is the one the art branch made,
# every arrangement draws only painted files (or, if it holds a retired
# choice, only the older ones), the sizes are those the art was prepared at,
# a missing picture is left out rather than standing in for the rest, and the
# new fields refuse what they should.
#
#   Godot --headless --path . --script tests/painted_scenes_test.gd

const SAVE := "user://painted-scenes.json"
const BUTTON := "button_table_setting"
const VELVET := "velvet_mask"

var checks := 0
var failures := 0
var catalog := MoonCatalog.new()

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		print("FAIL: " + label)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	provenance()
	button_table()
	velvet_sizes()
	hex_bench()
	refusals()
	await on_screen()
	print("PAINTED SCENES: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)

func fresh() -> MoonTales:
	var state := MoonState.new()
	state.value.tutorial = 6
	state.value.familiars = ["button", "hex", "velvet"]
	return MoonTales.new(state, catalog)

func size_of(path: String) -> Vector2i:
	var texture := load(path) as Texture2D
	return Vector2i(texture.get_width(), texture.get_height()) if texture != null else Vector2i.ZERO

# --- Where each file came from ----------------------------------------------------

func provenance() -> void:
	var record: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://docs/art_integration/provenance.json"))
	check(record.files.size() == 80, "Eighty files taken in: " + str(record.files.size()))
	# All eight familiars' catalogue pictures; five of them from Phase II masters.
	for id in ["MOREL-01-v1", "WISP-00-H5", "SELENE-00-H4", "CINDER-00-H3", "NYX-00-H5"]:
		var from: Array = record.files.filter(func(entry: Dictionary) -> bool: return entry.asset_id == id)
		check(from.size() == 1 and str(from[0].derivative.commit).begins_with("92383f4") and str(from[0].runtime).ends_with("_everyday.png"), "%s is a familiar's Phase II picture" % id)
	for entry in record.files:
		var path := str(entry.runtime)
		check(FileAccess.get_sha256(path) == entry.sha256, "%s is the file the art branch made" % path.get_file())
		check(str(entry.approved_source.path).begins_with("approved/") or str(entry.approved_source.path).begins_with("reference/Button/"), "%s traced to its source in the central repository" % path.get_file())
		check(str(entry.import.get("process/fix_alpha_border", "")) == "false" and str(entry.import.get("process/premult_alpha", "")) == "false", "%s imported as prepared: straight alpha, no border processing" % path.get_file())
		check(ResourceLoader.exists(path), "%s imports" % path.get_file())
	var excluded: Array = record.files.map(func(entry: Dictionary) -> String: return str(entry.asset_id))
	# The two that were blocked come only from Phase II, as corrected.
	for id in ["HEX-03", "HEX-17-V2", "HEX-14A", "BUTTON-01", "BUTTON-02-V2", "BUTTON-03"]:
		var from: Array = record.files.filter(func(entry: Dictionary) -> bool: return entry.asset_id == id)
		check(from.size() == 1 and str(from[0].derivative.branch) == "art/technical-preparation-phase-ii" and str(from[0].derivative.commit).begins_with("92383f4"), "%s is the Phase II file" % id)
	check(record.files.filter(func(entry: Dictionary) -> bool: return entry.asset_id == "HEX-03")[0].derivative.path.contains("paw-fur"), "Hex's quiet study is the paw-fur correction")
	# The ornament shadows were moved with their ornaments; nothing else was changed.
	var moved: Array = record.files.filter(func(entry: Dictionary) -> bool: return entry.has("derived"))
	check(moved.map(func(entry: Dictionary) -> String: return str(entry.runtime).get_file()) == ["shadow_pearl.png", "shadow_amethyst.png", "shadow_rose_ornament.png"], "Only the three ornament shadows are derived: " + str(moved.map(func(entry: Dictionary) -> String: return str(entry.runtime).get_file())))
	for entry in moved: check(entry.derived.shift == [0.0, -64.0] and entry.prepared_sha256 != entry.sha256, "%s: raised 64 px, its prepared file recorded" % str(entry.runtime).get_file())
	# Pictures are imported by the game's rule: smoothed only on Hex's bench.
	for entry in record.files:
		check(str(entry.import["mipmaps/generate"]) == ("true" if str(entry.runtime).contains("/hex_workbench/") else "false"), "%s: mipmaps only on the bench" % str(entry.runtime).get_file())

# --- Button -------------------------------------------------------------------------

func button_table() -> void:
	# Button's poses (Phase II), in the conversations; the narrative is as it was.
	var poses := {"invitation": "button_welcoming.png", "treat": "button_everyday.png", "on_the_table": "button_everyday.png", "the_table": "button_everyday.png", "moment": "button_everyday.png"}
	var tale: Dictionary = MoonTales.shared_data().tales.filter(func(item: Dictionary) -> bool: return item.id == "button_table")[0]
	for stage in tale.stages:
		# 512 by 640 painted, imported at most 512 tall like every familiar picture.
		check(str(stage.get("pose", "")).get_file() == poses.get(stage.id, "") and size_of(stage.pose).y == 512 and absi(size_of(stage.pose).x - 410) <= 1, "Button's %s shows %s, 4 by 5 and 512 tall" % [stage.id, poses.get(stage.id, "")])
	# Button stands until "Oh. Yes. Sitting down.", then is seated with tea, to the end.
	var moment: Array = tale.stages.filter(func(stage: Dictionary) -> bool: return stage.id == "moment")[0].beats
	check(MoonTalesView.pose_at(moment, 0) == "" and str(MoonTalesView.pose_at(moment, 1)).ends_with("button_tea.png") and str(MoonTalesView.pose_at(moment, moment.size() - 1)).ends_with("button_tea.png") and str(moment[1].lines[0]).begins_with("“Oh. Yes. Sitting down."), "Button sits down when the words say so")
	var hex: Dictionary = MoonTales.shared_data().tales.filter(func(item: Dictionary) -> bool: return item.id == "hex_spell")[0]
	check(str(hex.stages.filter(func(stage: Dictionary) -> bool: return stage.id == "curious_things")[0].pose).ends_with("hex_studying.png"), "Hex studies the stone in the quiet-study pose")
	# Found on the Moto G (Playtest 50): a stage with no pose falls back to the
	# companion portrait, so Hex changed design for one screen mid-tale.
	for stage in hex.stages:
		check(str(stage.get("pose", "")).begins_with("res://assets/familiars/poses/hex_"), "Hex has a painted pose in every stage: " + str(stage.id))
	# December 17: the developer chose the newer paintings everywhere, so the
	# catalogue's picture is the everyday pose (Home, journal, Grimoire, profiles).
	var catalog := MoonCatalog.new()
	for id in ["button", "morel", "hex", "wisp", "selene", "cinder", "velvet", "nyx"]:
		var entry: Dictionary = catalog.find_entry("familiars", id)
		var everyday := "res://assets/familiars/poses/%s_everyday.png" % id
		check(entry.art == everyday and entry.portrait == everyday and ResourceLoader.exists(everyday), "%s is the newer painting everywhere" % id)
	var velvet: Dictionary = MoonTales.shared_data().tales.filter(func(item: Dictionary) -> bool: return item.id == "velvet_masquerade")[0]
	for stage in velvet.stages:
		check(str(stage.get("pose", "")).begins_with("res://assets/familiars/poses/velvet_"), "Velvet has a painted pose in every stage: " + str(stage.id))
	var scene := MoonTales.scene_def(BUTTON)
	check(size_of(scene.base[0].art) == Vector2i(1280, 800), "Button's table is 1280 by 800")
	var tales := fresh()
	var done: Dictionary = tales.record().done
	var combinations := 0
	for cloth in ["rose_velvet", "moss_linen", "midnight_blue"]:
		for tea in ["wildflower", "mismatched", "celestial"]:
			for centre in ["lantern", "flowers", "fallen_star"]:
				done["button_table"] = {"picks": {}, "scenes": {BUTTON: {"cloth": {"option": cloth, "color": ""}, "tea": {"option": tea, "color": ""}, "centre": {"option": centre, "color": ""}}}}
				var drawn: Array = tales.scene_layers("button_table", BUTTON).map(func(layer: Dictionary) -> String: return str(layer.art))
				var wanted := ["table_base", "cloth_" + cloth, "tea_" + tea, "centre_" + centre].map(func(name: String) -> String: return "res://assets/tales/button_table/%s.png" % name)
				combinations += 1 if drawn == wanted else 0
				check(drawn.all(func(path: String) -> bool: return size_of(path) == Vector2i(1280, 800)), "Every layer of %s/%s/%s fills the frame" % [cloth, tea, centre])
	check(combinations == 27, "All 27 tables are drawn painted, in order: " + str(combinations))
	# A table set before the painting, with a cloth no longer offered, is drawn
	# whole in the older pictures, its current choices too.
	done["button_table"] = {"picks": {}, "scenes": {BUTTON: {"cloth": {"option": "lace", "color": "rose"}, "tea": {"option": "celestial", "color": ""}, "centre": {"option": "lantern", "color": ""}}}}
	var older: Array = tales.scene_layers("button_table", BUTTON)
	check(older.all(func(layer: Dictionary) -> bool: return str(layer.art).contains("/placeholder/button_table/")), "An older table is drawn in the older pictures: " + str(older.map(func(layer: Dictionary) -> String: return str(layer.art).get_file())))
	check(older.map(func(layer: Dictionary) -> String: return str(layer.art).get_file()) == ["table.svg", "cloth_lace.svg", "tea_celestial.svg", "centre_lantern.svg"], "Its own cloth, tinted as it was, with the same tea and centre")
	check(older[1].tint != Color.WHITE, "The retired cloth keeps its colour")
	check(JSON.stringify(done["button_table"].scenes[BUTTON].cloth) == JSON.stringify({"option": "lace", "color": "rose"}), "And nothing in the record is changed by drawing it")

# --- Velvet ---------------------------------------------------------------------------

func velvet_sizes() -> void:
	var scene := MoonTales.scene_def(VELVET)
	check(size_of(scene.base[0].art) == Vector2i(1280, 720), "Velvet's worktable is 1280 by 720")
	for option in scene.categories[0].options:
		check(size_of(option.layers[0].art) == Vector2i(1280, 720), "%s's contact shadow fills the table" % option.id)
		for color in option.layers[1].by_color:
			check(size_of(option.layers[1].by_color[color]) == Vector2i(640, 320), "%s in %s is 640 by 320" % [option.id, color])
	for option in scene.categories[1].options:
		if option.get("bare", false): continue
		check(size_of(option.layers[0].art) == Vector2i(1280, 720) and size_of(option.layers[1].art) == Vector2i(160, 160), "The %s and its shadow are the prepared sizes" % option.id)
	# Every one of the 72 is drawn from files that are there, and nothing tinted.
	var tales := fresh()
	var whole := 0
	for shape in ["moth", "rose", "crescent"]:
		for fabric in ["mulberry", "dusty_rose", "midnight_blue", "sage", "ivory", "charcoal"]:
			for ornament in ["pearl", "amethyst", "rose", "none"]:
				tales.record().done["velvet_masquerade"] = {"picks": {}, "scenes": {VELVET: {"silhouette": {"option": shape, "color": fabric}, "ornament": {"option": ornament, "color": ""}}}}
				var layers := tales.scene_layers("velvet_masquerade", VELVET)
				if layers.all(func(layer: Dictionary) -> bool: return ResourceLoader.exists(str(layer.art)) and layer.tint == Color.WHITE) and layers.size() == (3 if ornament == "none" else 5): whole += 1
	check(whole == 72, "All 72 masks are drawn from prepared files: " + str(whole))

# --- Hex ------------------------------------------------------------------------------

func hex_bench() -> void:
	var experiment := MoonExperiments.def("singing_stone")
	var bench: Dictionary = experiment.bench
	check(size_of(bench.art) == Vector2i(1280, 960) and bench.canvas == [1280.0, 960.0], "The painted bench, four by three, not stretched")
	check(size_of(bench.stone) == Vector2i(320, 240), "The stone on its cushion")
	for thing in experiment.specimens: check(size_of(thing.art) == Vector2i(288, 336), "%s is 288 by 336" % thing.id)
	# The painted page: the shape the notebook expects, its writing area
	# where Codex measured it (165, 104, 1008, 1346 on 1280 by 1600).
	check(bench.page == "res://assets/tales/hex_workbench/notebook_page.png" and size_of(bench.page) == Vector2i(1280, 1600), "The notebook page is the painted one, 1280 by 1600")
	var scale := 1280.0 / MoonNotebookPage.PAPER.x
	check(is_equal_approx(1600.0 / 1280.0, MoonNotebookPage.PAPER.y / MoonNotebookPage.PAPER.x), "The same shape as the page the notebook lays out")
	check(Rect2(MoonNotebookPage.SAFE.position * scale, MoonNotebookPage.SAFE.size * scale).grow(1).encloses(Rect2(165, 104, 1008, 1346).grow(-1)) and Rect2(165, 104, 1008, 1346).grow(1).encloses(Rect2(MoonNotebookPage.SAFE.position * scale, MoonNotebookPage.SAFE.size * scale)), "And the writing keeps to the painted page's clear parchment")
	for found in experiment.phenomena:
		var picture := MoonWorkbenchPicture.new(experiment, true, 300)
		root.add_child(picture)
		picture.set_out(found.of)
		picture.answer("hum")
		check(picture.pieces.get("at", []).size() == 3 and picture.pieces.at.all(func(texture: Variant) -> bool: return texture is Texture2D), "%s is painted" % found.id)
		check(picture.since() == MoonWorkbenchPicture.STILL_MOMENT, "%s: with motion reduced, a still moment" % found.id)
		picture.queue_free()
	# The moonwater's light leaves above its cork, not through it.
	var at := MoonWorkbenchPicture.new(experiment, true, 300)
	at.set_out(["moonwater", "flame"])
	check(at.spout("moonwater", Vector2(0, -90)) == Vector2(405 - 144 + 144, 582 - 168 + 30), "Moonwater rises from above the cork: " + str(at.spout("moonwater", Vector2(0, -90))))
	at.free()
	# A painting that cannot be found: that phenomenon is drawn instead.
	var missing: Dictionary = experiment.duplicate(true)
	missing.bench.painted.bloom[1] = "res://assets/tales/hex_workbench/not_there.png"
	var fallback := MoonWorkbenchPicture.new(missing, true, 300)
	root.add_child(fallback)
	fallback.set_out(["flame", "moss"])
	fallback.answer("call")
	check(fallback.pieces.is_empty() and fallback.shape == "bloom", "One missing painting: the Hearthbloom is drawn as before")
	fallback.queue_free()
	var plain: Dictionary = experiment.duplicate(true)
	plain.bench.erase("painted")
	var drawn := MoonWorkbenchPicture.new(plain, true, 300)
	drawn.set_out(["crystal", "moss"])
	drawn.answer("whisper")
	check(drawn.pieces.is_empty(), "With no paintings at all, every phenomenon is drawn")
	drawn.free()

# --- What the new fields refuse ----------------------------------------------------------

func refusals() -> void:
	var cases := {
		"by_color needs exactly one picture for each colour": func(data: Dictionary) -> void: scene_in(data, VELVET).categories[0].options[0].layers[1].by_color.erase("sage"),
		"by_color is a picture for each of its category's colours": func(data: Dictionary) -> void: scene_in(data, VELVET).categories[0].options[0].layers[1]["tint"] = true,
		"at is a place [x, y] in the scene's canvas": func(data: Dictionary) -> void: scene_in(data, VELVET).erase("canvas"),
		"canvas is [width, height]": func(data: Dictionary) -> void: scene_in(data, VELVET).canvas = [1280],
		"legacy_layers need the scene's legacy_base": func(data: Dictionary) -> void: scene_in(data, BUTTON).erase("legacy_base"),
		"legacy_base is only for scenes with retired choices": func(data: Dictionary) -> void: scene_in(data, VELVET)["legacy_base"] = [{"art": "res://assets/tales/velvet_mask/worktable.png"}],
		"pose is a picture of the familiar that exists": func(data: Dictionary) -> void: data.tales.filter(func(tale: Dictionary) -> bool: return tale.id == "velvet_masquerade")[0].stages[1].pose = "res://assets/familiars/poses/nobody.png",
		"missing layer art res://assets/tales/velvet_mask/mask_moth_teal.png": func(data: Dictionary) -> void: scene_in(data, VELVET).categories[0].options[0].layers[1].by_color.sage = "res://assets/tales/velvet_mask/mask_moth_teal.png",
	}
	for expected in cases:
		var data: Dictionary = MoonTales.shared_data().duplicate(true)
		cases[expected].call(data)
		var tales := fresh()
		tales.data = data
		var errors := " ".join(tales.validate(catalog, MoonWandering.new()))
		check(errors.contains(expected), "Refused: %s (%s)" % [expected, errors.left(160)])
	var bench_cases := {
		"painted lanterns needs three pictures": func(bench: Dictionary) -> void: bench.painted.lanterns.pop_back(),
		"missing picture res://nowhere.png": func(bench: Dictionary) -> void: bench.painted.echo_reflection = "res://nowhere.png",
		"mouths are {specimen: [x, y]}": func(bench: Dictionary) -> void: bench.mouths.moonwater = [1],
	}
	for expected in bench_cases:
		var bench: Dictionary = MoonExperiments.def("singing_stone").bench.duplicate(true)
		bench_cases[expected].call(bench)
		var errors := " ".join(MoonExperiments.check_bench(bench, "Bench"))
		check(errors.contains(expected), "Refused: %s (%s)" % [expected, errors.left(160)])
	var sound := " ".join(MoonExperiments.check_bench(MoonExperiments.def("singing_stone").bench, "Bench"))
	check(sound.is_empty(), "The bench as shipped is sound: " + sound)

func scene_in(data: Dictionary, id: String) -> Dictionary:
	return data.scenes.filter(func(scene: Dictionary) -> bool: return scene.id == id)[0]

# --- On screen ------------------------------------------------------------------------

func on_screen() -> void:
	root.size = Vector2i(540, 1200)
	for file in DirAccess.get_files_at("user://"):
		if file.begins_with(SAVE.get_file()): DirAccess.remove_absolute(ProjectSettings.globalize_path("user://" + file))
	var app: Node = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	root.add_child(app)
	for frame in 3: await process_frame
	app.close_overlay()
	app.state.value.tutorial = 6
	app.state.value.familiars = ["velvet"]
	# Placed pieces keep their places as the picture is scaled.
	app.tales.record().done["velvet_masquerade"] = {"picks": {}, "scenes": {VELVET: {"silhouette": {"option": "rose", "color": "ivory"}, "ornament": {"option": "amethyst", "color": ""}}}}
	var holder := Control.new()
	holder.size = Vector2(640, 360)
	root.add_child(holder)
	var picture: Control = app.tales_view.picture("velvet_masquerade", VELVET, 360)
	holder.add_child(picture)
	picture.size = Vector2(640, 360)
	for frame in 3: await process_frame
	var images: Array = picture.find_children("*", "TextureRect", true, false)
	var mask: Control = images.filter(func(image: Node) -> bool: return str(image.get_meta("art")).ends_with("mask_rose_ivory.png"))[0]
	var ornament: Control = images.filter(func(image: Node) -> bool: return str(image.get_meta("art")).ends_with("ornament_amethyst.png"))[0]
	check(mask.get_rect().position.distance_to(Vector2(160, 120)) < 1.5 and mask.get_rect().size.distance_to(Vector2(320, 160)) < 1.5, "At half size the mask is at (160, 120), 320 by 160: " + str(mask.get_rect()))
	check(ornament.get_rect().position.distance_to(Vector2(280, 156)) < 1.5, "And the ornament on the bridge: " + str(ornament.get_rect()))
	holder.queue_free()
	# A missing layer is left out, never drawn as a stand-in over the rest.
	var scene := MoonTales.scene_def(VELVET)
	var kept: String = scene.categories[1].options[1].layers[1].art
	scene.categories[1].options[1].layers[1].art = "res://assets/tales/velvet_mask/lost_ornament.png"
	var without: Control = app.tales_view.picture("velvet_masquerade", VELVET, 220)
	var shown: Array = without.find_children("*", "TextureRect", true, false).map(func(image: Node) -> String: return str(image.get_meta("art")).get_file())
	check(shown == ["worktable.png", "shadow_rose.png", "mask_rose_ivory.png", "shadow_amethyst.png"], "A lost ornament is left out, the rest drawn: " + str(shown))
	scene.categories[1].options[1].layers[1].art = kept
	without.free()
	# The writing stays on the painted page's clear parchment, clear of its
	# decorated border, with the longest name a player can give, in another
	# alphabet too, at every width a phone gives the notebook.
	var experiment := MoonExperiments.def("singing_stone")
	var longest := "W".repeat(MoonExperiments.MAX_NAME)
	for name in [longest, "Очень длинное название чуда"]:
		for width in [300.0, 360.0, 440.0, 500.0]:
			var page := MoonNotebookPage.new(experiment, {"phenomenon": "hearthbloom", "beside": ["flame", "moss"], "method": "whisper", "name": name}, true)
			var box := VBoxContainer.new()
			box.size = Vector2(width, 10)
			root.add_child(box)
			box.add_child(page)
			for frame in 4: await process_frame
			var k := minf(page.size.x / MoonNotebookPage.PAPER.x, page.size.y / MoonNotebookPage.PAPER.y)
			var paper := Rect2((page.size - MoonNotebookPage.PAPER * k) * 0.5, MoonNotebookPage.PAPER * k)
			var safe := Rect2(paper.position + MoonNotebookPage.SAFE.position * k, MoonNotebookPage.SAFE.size * k).grow(1)
			# Where each line really is on screen, its scale included.
			var drawn := func(line: Control) -> Rect2: return Rect2(line.get_global_transform().origin - page.get_global_position(), line.size * line.get_global_transform().get_scale())
			var outside: Array = page.writing.get_children().filter(func(line: Control) -> bool: return not safe.encloses(drawn.call(line)))
			check(outside.is_empty(), "%s at %d wide: every line on the clear parchment %s (outside: %s)" % [name.left(12), width, safe, outside.map(func(line: Control) -> String: return "%s %s" % [line.name, drawn.call(line)])])
			# Written as large as it can be: not shrunk where it already fits.
			if name != longest and width >= 500: check(page.writing.scale.x > 0.99, "%s at %d wide is written at full size: %s" % [name.left(12), width, page.writing.scale])
			var smallest: float = page.writing.scale.x * 16 * 1.2
			check(smallest >= 9.0, "%s at %d wide: the smallest writing is still %.1f px" % [name.left(12), width, smallest])
			box.free()
	app.audio.stop_all()
	app.queue_free()
	await create_timer(0.3).timeout
