extends SceneTree

# The prepared art taken into the game on December 15 (docs/art_integration):
# Button's painted table, Velvet's worktable and masks, Hex's bench and its
# six phenomena. What it checks: every file is the one the art branch made,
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
	check(record.files.size() == 70, "Seventy files taken in: " + str(record.files.size()))
	for entry in record.files:
		var path := str(entry.runtime)
		check(FileAccess.get_sha256(path) == entry.sha256, "%s is the file the art branch made" % path.get_file())
		check(str(entry.approved_source.path).begins_with("approved/") or str(entry.approved_source.path).begins_with("reference/Button/"), "%s traced to its source in the central repository" % path.get_file())
		check(str(entry.import.get("process/fix_alpha_border", "")) == "false" and str(entry.import.get("process/premult_alpha", "")) == "false", "%s imported as prepared: straight alpha, no border processing" % path.get_file())
		check(ResourceLoader.exists(path), "%s imports" % path.get_file())
	var excluded: Array = record.files.map(func(entry: Dictionary) -> String: return str(entry.asset_id))
	check("HEX-03" not in excluded and "HEX-17-V2" not in excluded, "The two blocked Hex pictures are not taken in")

# --- Button -------------------------------------------------------------------------

func button_table() -> void:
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
	check(bench.page.contains("/placeholder/"), "The notebook page is still the placeholder (HEX-17 waits for a page that fits the writing)")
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
	check(ornament.get_rect().position.distance_to(Vector2(280, 188)) < 1.5, "And the ornament on the bridge: " + str(ornament.get_rect()))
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
	app.audio.stop_all()
	app.queue_free()
	await create_timer(0.3).timeout
