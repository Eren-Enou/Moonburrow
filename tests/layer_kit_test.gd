extends SceneTree

# The artwork checker says yes to sound layers and finds each fault it claims
# to find, on small pictures made here. It never writes to the art.

const LayerKit := preload("res://tools/authoring/layer_kit.gd")
const ART := "user://layer-kit-test"
const SIZE := Vector2i(320, 200)
var checks := 0
var failures := 0

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", text)

func paint(name: String, boxes: Array, size: Vector2i = SIZE, ground: Color = Color.TRANSPARENT) -> void:
	var image := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	image.fill(ground)
	for box in boxes: image.fill_rect(box[0], box[1])
	image.save_png(ART.path_join(name))

func entry(file: String, group: String, option: String, order: int) -> Dictionary:
	var result := {"file": file, "group": group, "order": order}
	if not option.is_empty(): result.option = option
	if group == "base": result.opaque = true
	return result

func kit() -> Dictionary:
	return {"kit": "test", "canvas": [SIZE.x, SIZE.y], "defaults": {"cloth": "red", "cup": "white"}, "reference": "reference.png", "layers": [
		entry("base.png", "base", "", 0), entry("red.png", "cloth", "red", 10), entry("blue.png", "cloth", "blue", 10),
		entry("white.png", "cup", "white", 20), entry("navy.png", "cup", "navy", 20)]}

# Everything sound, before one thing is spoiled.
func lay() -> void:
	paint("base.png", [[Rect2i(40, 120, 240, 60), Color("6b4a35")]], SIZE, Color("2a2230"))
	paint("red.png", [[Rect2i(50, 90, 220, 60), Color("b5446a")]])
	paint("blue.png", [[Rect2i(50, 90, 220, 60), Color("2e3d86")]])
	paint("white.png", [[Rect2i(90, 70, 40, 40), Color("f4efe6")]])
	paint("navy.png", [[Rect2i(92, 70, 40, 40), Color("d8c25a")]])
	var flat := LayerKit.new()
	var plain := kit()
	plain.erase("reference")
	flat.run(plain, ART)
	flat.picture({"cloth": "red", "cup": "white"}).save_png(ART.path_join("reference.png"))

func look(value: Variant = null) -> RefCounted:
	var desk := LayerKit.new()
	desk.run(kit() if value == null else value, ART)
	return desk

func says(lines: Array, part: String) -> bool:
	return lines.any(func(line: String) -> bool: return line.contains(part))

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ART))
	lay()
	var before := hashes()
	var desk := look()
	check(desk.errors.is_empty() and desk.warnings.is_empty(), "Sound layers pass: " + str(desk.errors + desk.warnings))
	check(desk.combinations().size() == 4 and desk.complete(), "Two cloths and two cups are four tables")
	check(says(desk.notes, "add up to reference.png"), "The default layers match the flattened picture")
	check(desk.verdict().begins_with("SOUND, with 5 of 5"), "Sound is not the same as approved")
	check(desk.layers[3].box == Rect2i(90, 70, 40, 40), "It knows where a thing stands")
	var table: Image = desk.picture({"cloth": "blue", "cup": "white"})
	check(table.get_pixel(100, 100).is_equal_approx(Color("f4efe6")) and table.get_pixel(200, 100).is_equal_approx(Color("2e3d86")) and table.get_pixel(5, 5).is_equal_approx(Color("2a2230")), "Layers are drawn in order")
	check(hashes() == before, "Looking changes nothing")

	# Each fault, one at a time.
	paint("white.png", [[Rect2i(90, 70, 40, 40), Color("f4efe6")]], SIZE, Color("ffffff"))
	check(says(look().errors, "no transparency at all"), "A background left in")
	paint("white.png", [[Rect2i(0, 0, 320, 199), Color("ffffff")], [Rect2i(100, 70, 5, 5), Color(1, 1, 1, 0)]])
	check(says(look().errors, "out to its edges"), "A background with one hole in it")
	var board: Array = [[Rect2i(150, 100, 4, 4), Color(0, 0, 0, 0)]]
	for x in 40:
		for y in 25: board.push_front([Rect2i(x * 8, y * 8, 8, 8), Color("cccccc") if (x + y) % 2 == 0 else Color("ffffff")])
	paint("white.png", board)
	check(says(look().errors, "checkerboard"), "A painted checkerboard")
	paint("white.png", [[Rect2i(90, 150, 40, 50), Color("f4efe6")]])
	check(says(look().warnings, "bottom edge"), "Something cut off at the bottom")
	paint("white.png", [])
	check(says(look().errors, "is empty"), "Nothing on it")
	paint("white.png", [[Rect2i(90, 70, 40, 40), Color("f4efe6")]], Vector2i(300, 200))
	check(says(look().errors, "300 × 200"), "The wrong size")
	paint("white.png", [[Rect2i(90, 130, 40, 40), Color("f4efe6")]])
	check(says(look().notes, "seem to jump"), "A cup in another place")
	lay()
	paint("navy.png", [[Rect2i(92, 92, 40, 40), Color("303f88")]])
	check(says(look().warnings, "close in colour"), "A cup nobody can see on the blue cloth")
	lay()
	paint("red.png", [[Rect2i(50, 90, 220, 60), Color("b5446a")]].map(func(box: Array) -> Array: return [Rect2i(box[0].position + Vector2i(12, 8), box[0].size), box[1]]))
	paint("white.png", [[Rect2i(102, 78, 40, 40), Color("f4efe6")]])
	paint("base.png", [[Rect2i(52, 128, 240, 60), Color("6b4a35")]], SIZE, Color("2a2230"))
	desk = look()
	check(says(desk.errors, "shifted from reference.png by about (12, 8)"), "Everything moved: " + str(desk.errors + desk.warnings))
	lay()
	var changed := kit()
	changed.layers[3].order = 5
	desk = look(changed)
	check(says(desk.warnings, "mostly covered") or says(desk.warnings, "do not add up"), "A cup beneath the cloth")
	var glass := Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	glass.fill_rect(Rect2i(60, 50, 120, 60), Color(1, 1, 1, 0.4))
	glass.fill_rect(Rect2i(66, 54, 108, 52), Color("703040"))
	glass.save_png(ART.path_join("white.png"))
	check(says(look().warnings, "pale edge"), "A cup cut out of a white page")
	lay()

	# Missing and duplicate files.
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ART.path_join("navy.png")))
	desk = look()
	check(desk.errors.is_empty() and desk.missing == ["navy.png"] and desk.verdict().begins_with("INCOMPLETE: 4 of 5"), "Half a delivery can be checked")
	lay()
	paint("navy.png", [[Rect2i(90, 70, 40, 40), Color("f4efe6")]])
	check(says(look().warnings, "same picture as"), "The same file twice")
	lay()

	# Approval belongs to the bytes.
	var approved := kit()
	for layer in approved.layers: layer.approval = {"date": "2026-12-10", "words": "test", "sha256": FileAccess.get_sha256(ART.path_join(layer.file))}
	check(look(approved).verdict().begins_with("READY"), "Approved and sound is ready")
	paint("white.png", [[Rect2i(90, 70, 41, 40), Color("f4efe6")]])
	desk = look(approved)
	check(says(desk.warnings, "has changed since") and not desk.verdict().begins_with("READY"), "A changed file needs approving again")
	var claimed := kit()
	claimed.layers[0].status = "approved"
	check(look(claimed).layers[0].status == "draft", "Saying so is not an approval")
	lay()

	# Kits.
	for bad in [null, [], {}, {"canvas": [1, 2], "layers": []}, {"canvas": [320, 200], "layers": [{"file": "a.png"}]}]: check(not look(bad if bad != null else "x").errors.is_empty(), "Refused: " + str(bad))
	var twice := kit()
	twice.layers.append(twice.layers[0])
	check(says(look(twice).errors, "listed twice"), "A file listed twice")
	for scene in MoonTales.shared_data().scenes:
		if scene.has("canvas"):
			check(LayerKit.of_scene(scene.id).is_empty(), "%s places its pieces, so it is not a kit (painted_scenes_test checks it)" % scene.id)
			continue
		var live := LayerKit.new()
		check(live.run(LayerKit.of_scene(scene.id), ""), "The game's own %s is sound: %s" % [scene.id, str(live.errors)])
		check(LayerKit.to_paint(scene.id).layers.size() == live.layers.size(), "And can be listed for an artist")
	var button := LayerKit.new()
	button.run(LayerKit.of_scene("button_table_setting"), "")
	check(button.combinations().size() == 27, "Button's table: 27")
	# The painted table: no faults; the two dark cloths are flagged for a look
	# at phone size (looked at on December 15: they read clearly, the tea sets
	# sit on them with their own shadows).
	check(button.errors.is_empty() and button.notes.is_empty(), "The painted table has no faults: " + str(button.errors))
	check(button.warnings.all(func(warning: String) -> bool: return warning.contains("is close in colour") and (warning.begins_with("cloth_rose_velvet.png") or warning.begins_with("cloth_midnight_blue.png"))), "Only the dark cloths are flagged, for a look: " + str(button.warnings))

	# The kit for the painted table is the specification's.
	var painted: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://docs/tales/kits/button_table.json"))
	var wanted := LayerKit.new()
	wanted.run(painted, ART)
	check(wanted.errors.is_empty() and wanted.missing.size() == painted.layers.size(), "Button's kit fits the game: " + str(wanted.errors))
	var spec := FileAccess.get_file_as_string("res://docs/tales/BUTTON_ART_SPEC.md")
	for layer in painted.layers: check(spec.contains("`%s`" % layer.file), "The specification names " + layer.file)

	for file in DirAccess.get_files_at(ART): DirAccess.remove_absolute(ProjectSettings.globalize_path(ART.path_join(file)))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ART))
	print("%d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func hashes() -> Dictionary:
	var result := {}
	for file in DirAccess.get_files_at(ART): result[file] = FileAccess.get_sha256(ART.path_join(file))
	return result
