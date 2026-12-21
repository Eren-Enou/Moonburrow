extends SceneTree

# Morel's tale, The Garden That Dreamed (MB-0002), against its own acceptance
# matrix (tests/fixtures/morel_27_arrangements.txt), through the real domain,
# saves and dialogs; and the portrait scene Wisp's lanterns need, on a
# technical draft with stand-in words, since Wisp's are not written.
#
#   Godot --headless --path . --script tests/garden_test.gd

const Walker := preload("res://tools/authoring/tale_walker.gd")
const ID := "morel_garden"
const SCENE := "morel_dream_habitat"
const NAMING := "dream_v3_name"
const MATRIX := "res://tests/fixtures/morel_27_arrangements.txt"
const STAGES := ["dream_v3_discovery", "dream_v3_arrange", "dream_v3_cultivate", "dream_v3_emerging", "dream_v3_developing", "dream_v3_reveal", "dream_v3_name", "dream_v3_keep"]
const WISP := "wisp_lanterns_technical"
const SAVE := "user://garden-test.json"
const ART := "res://assets/tales/morel_dream/"
const PHASES := ["dormant", "emerge", "develop", "mature"]
const OUTCOMES := {"open": "moonbloom", "leaf": "wildsong", "bark": "crystalroot"}
# art/morel-modular-v2 @ 096307d (central technical/morel-modular-v2 @ 0bae08e):
# sha256, top-left on the 1280 x 801 canvas, drawing order.
const PINS := {
	"tray": ["27dafd9a33f822d9b0a4a9ff76e0507f9ab1aff7915460a175d51f8b6904ea03", Vector2(0, 0), 0],
	"soil": ["cc6e112b079bd33e6b8967cc171bd764c61f3f024138433b45a0983be4febe54", Vector2(442, 437), 10],
	"lichen": ["ad94b207781d0c50b4fd1d335d69890d6749d7a6ffd072041d3070472d83a78a", Vector2(490, 451), 10],
	"leaf": ["effa11972a86c6d3460ded19daabb8ae7ad63c935d34956d4e99a7c9c7ee8a44", Vector2(335, 303), 30],
	"leaf-shadow": ["0c4efdc658ccf9c43ee9d71ba76c2ccfbf36af1d0e9402cdbca2ab8caab5faa0", Vector2(353, 375), 29],
	"bark": ["d691f0a6068236bf7c094d11b39bba60ce17ed078286215584f421f68a1599e3", Vector2(326, 292), 30],
	"bark-shadow": ["4867e4ea32f1ca2eaea1a013d2f46b029556a5c56b6e1813eb95ba9a27405d52", Vector2(346, 387), 29],
	"stones": ["99efd276c315ce2520007860f494468623f0c04c91b4cbd81a40e33d3c99be0d", Vector2(800, 427), 70],
	"stones-shadow": ["2685ebf54bc90940f0cbcd1a62ae0c24840f1ded4f069f2771be26ebe791ba34", Vector2(803, 470), 69],
	"flowers": ["b3db00c1b519c99afb46e019c25f15082bf4d16006f542c56a17caa13169a998", Vector2(790, 416), 70],
	"flowers-shadow": ["e32d1f5c2261994d70547b888fc5ecd3d0334208e09e204a9d29357a012e0850", Vector2(794, 466), 69],
	"amethyst": ["e8172215175cb55ee49d146198154b752eb3f4e6a72ae4637501d88cfd70ce9c", Vector2(798, 423), 70],
	"amethyst-shadow": ["abd61499da6c61dd6afe851747f6846675a93479c006494bdb7c4825890ac907", Vector2(802, 465), 69],
	"dormant": ["d5fa05d7796ed5a676c79eb769e4da84958e8418c7f942a980672535ba0158b7", Vector2(610, 455), 50],
	"dormant-shadow": ["569b08cf79ceffc10a3a14a2a5f232d145c50a2468b1095fd936cc6aa785ab37", Vector2(607, 474), 49],
	"emerge": ["456f1a3968550e550fdbbe6680187b7e6c105c6db1bd6b8a9b087d1b2131abbd", Vector2(594, 378), 50],
	"emerge-shadow": ["ef3475ff2f4533139d0550ea151f86ca838d82a9abe1b38400e8d56768f4a55e", Vector2(597, 471), 49],
	"develop": ["b22f03ef36f709317aecd689b5e92b00cefd6a0473d309e928202d340d25d476", Vector2(565, 332), 50],
	"develop-shadow": ["9adc7ff1405163531051325ddd9fd8c312b5f6722713e9a76d4fce8b63328c5d", Vector2(574, 469), 49],
	"moonbloom": ["5aafddf0b78239b176bd400aa7bbba6afa6c9a78809bd2c154a0bd14762d841c", Vector2(476, 218), 50],
	"moonbloom-shadow": ["15c1bd8fb79fc63896cdfbbcd926a50667a29ec79be5f46c885d0bdf9f72323e", Vector2(506, 503), 40],
	"wildsong": ["09fc5abf1731bb09d993f20976de2c8fae83fe71b1c0590d534879d07ccef2d6", Vector2(468, 218), 50],
	"wildsong-shadow": ["04b9e82e63f1ec4d4b270fd831737adf8428af764d57e8955dead4a651d335f0", Vector2(500, 505), 40],
	"crystalroot": ["4e1206a6c9c3e2c1760cb7619873ac46755993939ef8ea0767d02ea0e33c0417", Vector2(504, 245), 50],
	"crystalroot-shadow": ["dc3a8be0d32d9faf02003e074fe052cc1d2272a2718e126f5e23e2db4565a0dc", Vector2(527, 504), 40],
	"moonbloom-ground-light": ["cf1330002c2fb8ec9a223d6b858f130c01fa6a404489f83666e2bdee11301646", Vector2(600, 483), 45],
}

var checks := 0
var failures := 0
var catalog := MoonCatalog.new()
var app: Control

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _initialize() -> void:
	call_deferred("run")

func clean() -> void:
	for path in [SAVE, SAVE + ".ui"]:
		for suffix in ["", ".bak", ".tmp", ".keeper-draft", ".keeper-draft.tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(path + suffix))

func settle(frames: int = 4) -> void:
	for frame in frames: await process_frame

func run() -> void:
	clean()
	var live: Dictionary = MoonTales.shared_data()
	check(MoonTales.find(WISP).is_empty(), "Wisp's draft is not in the game")
	matrix()
	art()
	validation()
	pictures()
	every_garden()
	living()
	records()
	await on_screen()
	check(Walker.use_draft("res://tests/fixtures/wisp_moonwater_technical.json").is_empty(), "Wisp's draft loads")
	check(not Walker.standing_in.any(func(line: String) -> bool: return line.begins_with("picture")), "with its real pictures: " + str(Walker.standing_in))
	await lanterns()
	MoonTales.shared = live
	clean()
	print("GARDEN: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)

# --- The acceptance matrix ----------------------------------------------------

var rows: Array = []

func matrix() -> void:
	var file := FileAccess.open(MATRIX, FileAccess.READ)
	var keys := file.get_csv_line()
	while not file.eof_reached():
		var line := file.get_csv_line()
		if line.size() < keys.size(): continue
		var row := {}
		for at in keys.size(): row[keys[at]] = line[at]
		rows.append(row)
	check(rows.size() == 27, "27 rows")

func pick(option: String) -> Dictionary:
	return {"option": option, "color": ""}

func garden_of(row: Dictionary) -> Dictionary:
	return {"foundation": pick(row.foundation), "shelter": pick(row.shelter), "companion": pick(row.companion)}

# --- The approved art ---------------------------------------------------------

func art() -> void:
	var there: Array = Array(DirAccess.get_files_at(ART)).filter(func(file: String) -> bool: return file.ends_with(".png")).map(func(file: String) -> String: return file.get_basename())
	check(there.size() == PINS.size() and there.all(func(id: String) -> bool: return PINS.has(id)), "Only the runtime pictures came in: " + str(there))
	for id in PINS:
		check(FileAccess.get_sha256(ART + id + ".png") == PINS[id][0], id + " is the approved file")
		var size: Vector2 = (load(ART + id + ".png") as Texture2D).get_size()
		check(Rect2(0, 0, 1280, 801).encloses(Rect2(PINS[id][1], size)), id + " sits within the canvas")
		var rules := FileAccess.get_file_as_string(ART + id + ".png.import")
		check(rules.contains("compress/mode=0") and rules.contains("process/fix_alpha_border=false") and rules.contains("mipmaps/generate=false"), id + " imported as prepared")

# --- What the validator refuses -------------------------------------------------

func errors_of(change: Callable) -> String:
	var kept := MoonTales.shared
	var copy: Dictionary = kept.duplicate(true)
	change.call(copy.tales.filter(func(entry: Dictionary) -> bool: return entry.id == ID)[0], copy.scenes.filter(func(entry: Dictionary) -> bool: return entry.id == SCENE)[0])
	MoonTales.shared = copy
	var found := " | ".join(MoonTales.new(MoonState.new(), catalog).validate(catalog, MoonWandering.new()))
	MoonTales.shared = kept
	return found

func validation() -> void:
	var sound := errors_of(func(_item: Dictionary, _scene: Dictionary) -> void: pass)
	check(sound.is_empty(), "The tale is valid: " + sound)
	var item := MoonTales.find(ID)
	check(item.stages.map(func(entry: Dictionary) -> String: return entry.id) == STAGES, "The parts and their saved ids, as handed over")
	check(item.requires == [{"kind": "familiar", "id": "morel"}] and item.reward == {"note": "morel_dream_garden"}, "It asks only that Morel is home, and gives one note")
	for mistake in [
		["must grow to the very next phase", func(tale: Dictionary, _scene: Dictionary) -> void: tale.stages[3].grown.phase = "develop"],
		["not full grown by the end", func(tale: Dictionary, _scene: Dictionary) -> void: tale.stages[5].erase("grown")],
		["must grow to the very next phase", func(tale: Dictionary, _scene: Dictionary) -> void: tale.stages[4].grown.phase = "bloom"],
		["grown needs a scene", func(tale: Dictionary, _scene: Dictionary) -> void: tale.stages[3].grown.scene = "velvet_mask"],
		["arranged in an earlier part", func(tale: Dictionary, _scene: Dictionary) -> void: tale.stages.push_back(tale.stages.pop_at(1))],
		["cannot have an if", func(tale: Dictionary, _scene: Dictionary) -> void: tale.stages[3]["if"] = {"home": "hex"}],
		["some arrangements would show nothing", func(_tale: Dictionary, scene: Dictionary) -> void: scene.effects.pop_back()],
		["draws nothing", func(_tale: Dictionary, scene: Dictionary) -> void: scene.growth[1].erase("layers")],
		["named twice", func(_tale: Dictionary, scene: Dictionary) -> void: scene.growth[1].id = "dormant"],
		["redesign is", func(tale: Dictionary, _scene: Dictionary) -> void: tale.redesign["cost"] = 3]]:
		var found := errors_of(mistake[1])
		check(found.contains(mistake[0]), "Refused: %s; got: %s" % [mistake[0], found])

# --- Every garden, in every phase -------------------------------------------------

func wanted(row: Dictionary, phase: String) -> Array:
	var names: Array = ["tray"]
	if row.foundation != "moss": names.append(row.foundation)
	if row.shelter != "open": names.append_array([row.shelter + "-shadow", row.shelter])
	names.append_array([row.companion + "-shadow", row.companion])
	var body: String = row.mature if phase == "mature" else phase
	names.append_array([body + "-shadow", body])
	if body == "moonbloom": names.append("moonbloom-ground-light")
	names.sort_custom(func(a: String, b: String) -> bool: return PINS[a][2] < PINS[b][2])
	return names

func pictures() -> void:
	var tales := told(fresh())
	var seen := {}
	for row in rows:
		for phase in PHASES:
			var drawn: Array = tales.scene_layers(ID, SCENE, garden_of(row), phase)
			var names: Array = drawn.map(func(layer: Dictionary) -> String: return str(layer.art).get_file().get_basename())
			check(names == wanted(row, phase), "%s %s: %s" % [row.case, phase, names])
			check(drawn.all(func(layer: Dictionary) -> bool: return layer.at == PINS[str(layer.art).get_file().get_basename()][1]), "each piece at its registered place")
			seen[names] = true
	check(seen.size() == 108, "27 gardens in 4 phases, all different: %d" % seen.size())

func fresh() -> MoonState:
	var state := MoonState.new()
	state.value.tutorial = 6
	state.value.familiars = ["morel"]
	return state

func told(state: MoonState) -> MoonTales:
	return MoonTales.new(state, catalog)

# Written and read back, as if the game were closed here.
func reopened(tales: MoonTales, where: String) -> MoonTales:
	var store := MoonSaveStore.new(catalog, SAVE)
	check(store.valid(tales.state.value) and store.save(tales.state), "Saves at " + where)
	var again := told(MoonSaveStore.new(catalog, SAVE).load_state())
	check(JSON.stringify(again.record(), "", true) == JSON.stringify(JSON.parse_string(JSON.stringify(tales.record())), "", true), "Reads back the same at " + where)
	return again

func spoken(tales: MoonTales) -> String:
	return " ".join(tales.say(ID, tales.stage(ID).beats[0].lines))

# Told to its end, closed and opened again after every step.
func grow(row: Dictionary, seen: String, after: String, name: String) -> MoonTales:
	var garden := garden_of(row)
	var tales := told(fresh())
	check(tales.start(ID).ok, "It begins")
	check(tales.answer(ID, "dream_v3_observe", seen).ok, "Answered")
	tales = reopened(tales, "the first answer")
	check(tales.resume_beat(ID) == 1, "It resumes after the answer")
	tales.advance(ID)
	for category in garden:
		# Away and back: the last choice is the one that counts.
		for option in MoonTales.scene_category(MoonTales.scene_def(SCENE), category).options: tales.arrange(ID, category, option.id)
		var result := tales.arrange(ID, category, garden[category].option)
		check(result.ok and (result.reaction.is_empty() or result.reaction == MoonTales.scene_option(MoonTales.scene_def(SCENE), category, garden[category].option).reaction), "Only what was just chosen is remarked on")
	tales = reopened(tales, "the arranging")
	check(tales.grown_to(ID, SCENE) == "dormant", "Nothing grows while it is arranged")
	tales.advance(ID)
	for step in 4:
		tales = reopened(tales, PHASES[step])
		check(tales.stage(ID).id == STAGES[step + 2] and tales.grown_to(ID, SCENE) == PHASES[step] and tales.selection(ID, SCENE) == garden, "%s: back at %s, as it was arranged" % [row.case, PHASES[step]])
		if step < 3: check(tales.advance(ID).lines.is_empty(), "On to the next, with no page between")
	var reveal := spoken(tales)
	check(reveal.contains(row.reveal_line), "It says what grew: " + reveal)
	for other in OUTCOMES.values(): check(reveal.to_lower().contains(other) == (other == row.mature), "and only that")
	check(tales.answer(ID, "dream_v3_end_response", after).ok, "Answered again")
	tales = reopened(tales, "the last answer")
	tales.advance(ID)
	tales = reopened(tales, "the naming")
	check(tales.stage(ID).id == NAMING and tales.grown_to(ID, SCENE) == "mature", "Full grown before it is named")
	var result: Dictionary = tales.advance(ID, name) if not name.is_empty() else tales.pass_by(ID)
	check(result.ok and not result.get("finished", false) and result.lines.size() == (1 if name.is_empty() else 2), "Named or not, it goes on")
	tales = reopened(tales, "the last look")
	var end := tales.advance(ID)
	check(end.ok and end.get("finished", false) and end.rewards.size() == 1 and end.lines.back() == "“Look.”", "It ends on “Look.”, with one note")
	check(not tales.advance(ID).ok and not tales.start(ID).ok and tales.state.value.wander.notes.count("morel_dream_garden") == 1, "and only once")
	return reopened(tales, "the end")

func expected_memory(row: Dictionary, seen: String, after: String, name: String) -> Array:
	var said: Array = ["It began with a raindrop that went up in Mosswild Grove. We watched from opposite sides of the tray.", row.journal_line]
	if not name.is_empty(): said.append("We called it “%s”." % name)
	said.append("You asked how far up the drop went." if seen == "up" else "You felt the cool spot beside Morel’s paw.")
	said.append("You liked the garden just as it grew." if after == "leave" else "You were already wondering what else might grow.")
	return said

func all_that_is_said(tales: MoonTales) -> String:
	return JSON.stringify([tales.memory(ID), tales.afterwords("morel"), tales.kept_arrangement(ID, SCENE)])

# Every row, both first answers, both last ones, and unnamed, suggested and
# the player's own: 324 tellings. Then each row's own redesign.
func every_garden() -> void:
	var own := ["Ночной сад", "夢の庭", "Ж".repeat(24), "It's 3 o'clock & <b>we</b>", "Little Flowers"]
	var tellings := 0
	for index in rows.size():
		var row: Dictionary = rows[index]
		for seen in ["up", "show"]:
			for after in ["leave", "again"]:
				for name in ["", MoonTales.find(ID).stages[6].suggestions[index % 3], own[index % own.size()].left(24).strip_edges()]:
					var tales := grow(row, seen, after, name)
					tellings += 1
					check(tales.memory(ID).lines == expected_memory(row, seen, after, name), "%s: remembered as it was: %s" % [row.case, tales.memory(ID).lines])
					check(tales.record().done[ID].get("names", {}) == ({} if name.is_empty() else {NAMING: name}), "Named only if the player named it")
					if seen == "up" and after == "leave": redesigned(row, tales)
	check(tellings == 324, "324 tellings: %d" % tellings)
	var tales := told(fresh())
	tales.start(ID)
	tales.answer(ID, "dream_v3_observe", "up")
	tales.advance(ID)
	tales.advance(ID)
	check(JSON.stringify(tales.record().active[ID].scenes[SCENE], "", true) == JSON.stringify(garden_of({"foundation": "moss", "shelter": "leaf", "companion": "stones"}), "", true), "Untouched, the first choices are written down")
	for step in 4:
		if step == 3: tales.answer(ID, "dream_v3_end_response", "leave")
		tales.advance(ID)
	for bad in ["", "   ", "Ж".repeat(25), "two\nlines", "{scene:x}"]: check(not tales.advance(ID, bad).ok and tales.stage(ID).id == NAMING and tales.given_name(ID, NAMING).is_empty(), "Not a name: " + JSON.stringify(bad))

func after_redesign(tales: MoonTales) -> String:
	return OUTCOMES[tales.current_arrangement(ID).shelter.option]

func redesigned(row: Dictionary, tales: MoonTales) -> void:
	var garden := garden_of(row)
	var memory := all_that_is_said(tales)
	var rest_before := tales.state.value.duplicate(true)
	rest_before.erase("tales")
	var first := JSON.stringify(tales.record().done[ID], "", true)
	tales.begin_redesign(ID)
	tales.arrange(ID, "shelter", row.redesign_to)
	check(not tales.confirm_redesign(ID).ok and tales.redesigning(ID), "What has not been looked at cannot be kept")
	tales.preview_redesign(ID)
	check(all_that_is_said(tales) == memory, "No word of the memory follows the draft")
	check(after_redesign(reopened(tales, "an open draft")) == row.after_cancel, "Closing the game forgets the draft")
	tales.arrange(ID, "companion", "stones" if row.companion != "stones" else "flowers")
	check(not tales.confirm_redesign(ID).ok, "A change after looking has to be looked at again")
	tales.cancel_redesign(ID)
	check(after_redesign(tales) == row.after_cancel and JSON.stringify(tales.record().done[ID], "", true) == first, "Cancelled, all as it was")
	for step in [[row.redesign_to, "changed", row.after_keep], [row.redesign_to, "unchanged", row.after_keep], [row.shelter, "restored", row.after_restore], [row.shelter, "unchanged", row.after_restore]]:
		tales.begin_redesign(ID)
		tales.arrange(ID, "shelter", step[0])
		tales.preview_redesign(ID)
		check(tales.confirm_redesign(ID).kept == step[1], "Kept as " + step[1])
		check(not tales.confirm_redesign(ID).ok, "once")
		tales = reopened(tales, step[1])
		check(after_redesign(tales) == step[2] and tales.remembered_arrangement(ID) == garden and all_that_is_said(tales) == memory, "%s: %s stands, and the first is remembered" % [row.case, step[2]])
	var now := tales.state.value.duplicate(true)
	now.erase("tales")
	check(JSON.stringify(now, "", true) == JSON.stringify(JSON.parse_string(JSON.stringify(rest_before)), "", true), "Nothing was given or taken")
	var entry: Dictionary = tales.record().done[ID].duplicate(true)
	entry.erase("current")
	check(JSON.stringify(entry, "", true) == first, "Only the current garden was ever written")

# --- The garden afterwards --------------------------------------------------------

func living() -> void:
	var tales := grow(rows[0], "up", "leave", "Ночной сад")
	var saved := JSON.stringify(tales.record())
	var memory := all_that_is_said(tales)
	for row in rows:
		tales.begin_redesign(ID)
		for category in garden_of(row): tales.arrange(ID, category, row[category])
		check(tales.selection(ID, SCENE) == garden_of(row) and all_that_is_said(tales) == memory and JSON.stringify(tales.record()) == saved, "%s as a draft is seen, and nothing else" % row.case)
	tales.cancel_redesign(ID)
	# Told again: for its own sake only.
	var telling := MoonTelling.new(tales, ID)
	var steps := 0
	while not telling.done(ID) and steps < 12:
		steps += 1
		if telling.stage(ID).id == NAMING: telling.pass_by(ID)
		else: telling.advance(ID)
	check(telling.done(ID), "It can be told again")
	check(not telling.replace_memory(tales).ok and JSON.stringify(tales.record()) == saved, "but never in place of the first garden")

func records() -> void:
	var store := MoonSaveStore.new(catalog, SAVE)
	var old := MoonState.new()
	old.value.tutorial = 6
	check(store.valid(old.value) and told(old).status(ID) != "available", "An older save is as valid as it was, and without Morel nothing is offered")
	old.value.familiars = ["morel"]
	check(told(old).status(ID) == "available" and old.value.wander.found.is_empty(), "With Morel home it is, whatever else has been found")
	var tales := grow(rows[5], "up", "leave", "")
	for damage in [
		["an unknown part", func(entry: Dictionary) -> void: entry.scenes[SCENE].shelter.option = "umbrella"],
		["a garden with no beginning", func(entry: Dictionary) -> void:
			entry["current"] = entry.scenes.duplicate(true)
			entry.erase("scenes")],
		["a name too long", func(entry: Dictionary) -> void: entry["names"] = {NAMING: "x".repeat(25)}]]:
		var copy: Dictionary = tales.state.value.duplicate(true)
		damage[1].call(copy.tales.done[ID])
		check(not store.valid(copy), "Refused: " + damage[0])
	# A record that lost what it first made: nothing is made up in its place.
	for loss in [func(entry: Dictionary) -> void: entry.erase("scenes"), func(entry: Dictionary) -> void: entry.scenes[SCENE].erase("shelter")]:
		var state := MoonState.new()
		state.value = tales.state.value.duplicate(true)
		loss.call(state.value.tales.done[ID])
		var left := told(state)
		check(store.valid(state.value) and left.kept_arrangement(ID, SCENE).is_empty() and not left.begin_redesign(ID), "No garden is guessed at")
		check(not " ".join(left.memory(ID).lines).contains("Our first garden grew") and left.memory(ID).lines.size() == 3, "nor spoken of: " + str(left.memory(ID).lines))

# --- On the screen ----------------------------------------------------------------

func button(prefix: String) -> Button:
	var places: Array = [app.overlay] if is_instance_valid(app.overlay) else [app.content]
	for place in places:
		for node in place.find_children(prefix + "*", "Button", true, false):
			if node.is_visible_in_tree() and not node.disabled: return node
	return null

# The moment after something grows, when a tap is the tail of the one before.
func rest() -> void:
	while Time.get_ticks_msec() < app.tales_view.quiet_until: await process_frame

func press(prefix: String) -> void:
	await rest()
	var found := button(prefix)
	check(found != null, "There is a button " + prefix)
	if found != null: found.pressed.emit()
	await settle()

func shown(root: Control = null) -> Array:
	var from: Control = app.overlay if root == null else root
	return from.find_children("*", "TextureRect", true, false).filter(func(node: Control) -> bool: return str(node.get_meta("art", "")).contains("/morel_dream/") or str(node.get_meta("art", "")).contains("/wisp_lanterns/")).map(func(node: Control) -> String: return str(node.get_meta("art")).get_file().get_basename())

func back() -> void:
	app._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await settle()

# Drawn whole, in its own proportions, inside the page.
func framed(ratio: float, where: String) -> void:
	await settle()
	for fit in app.overlay.find_children("SceneCanvas", "AspectRatioContainer", true, false):
		var canvas: Control = fit.get_child(0)
		check(absf(canvas.size.x / canvas.size.y - ratio) < 0.01, "%s keeps its proportions: %s" % [where, canvas.size])
		check(canvas.size.x >= 300 and canvas.get_global_rect().position.x >= 0 and canvas.get_global_rect().end.x <= app.size.x, "%s is large and on the page: %s" % [where, canvas.get_global_rect()])
	for node in app.overlay.find_children("*", "Button", true, false): check(node.size.y >= 56, "%s is large enough to tap: %s" % [node.name, node.size.y])

# The way on is whole on the Moto G, which keeps 64 pixels for its camera,
# before anything is scrolled.
func in_reach(where: String) -> void:
	var before := root.size
	root.size = Vector2i(720, 1600)
	MoonSafeArea.trial = Rect2i(0, 64, 720, 1536)
	app.check_safe_area()
	await settle(8)
	var done := button("TaleArrangeDone_")
	var page := app.overlay.find_children("*", "ScrollContainer", true, false)[0] as ScrollContainer
	check(app.safe.top > 0.0 and page.scroll_vertical == 0, "%s: the camera's space is kept" % where)
	check(done.get_global_rect().end.y <= page.get_global_rect().end.y + 0.5, "%s, the way on is whole: %s in %s" % [where, done.get_global_rect(), page.get_global_rect()])
	MoonSafeArea.trial = Rect2i()
	root.size = before
	app.check_safe_area()
	await settle(8)

func on_disk() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(SAVE + ".ui"))

func find_tales(value: Variant) -> Dictionary:
	if value is Dictionary:
		if value.has("tales") and value.tales is Dictionary and value.tales.has("done"): return value.tales
		for key in value:
			var found := find_tales(value[key])
			if not found.is_empty(): return found
	return {}

func words() -> String:
	return "\n".join(app.overlay.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text))

func on_screen() -> void:
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE + ".ui"
	root.add_child(app)
	await settle()
	app.close_overlay()
	app.state.value.tutorial = 6
	app.state.value.familiars = ["morel", "wisp"]
	for key in ["music", "ambience", "effects", "sfx"]:
		if app.state.value.settings.has(key): app.state.value.settings[key] = 0.0
	app.state.value.settings.reduced_motion = false
	app.store.save(app.state)
	var ratio := 1280.0 / 801.0
	app.show_page("Home")
	app.tales_view.open(ID)
	await settle()
	check(words().contains("Then it fell back up.") and button("TaleAccept_").text == "Show me", "The offer, in Morel's words")
	await press("DialogAction")
	check(not app.tales.active(ID), "Not now changes nothing")
	app.tales_view.open(ID)
	await settle()
	await press("TaleAccept_")
	await press("TaleAnswer_morel_garden_dream_v3_observe_show")
	check(words().contains("Put your hand beside my paw") and words().contains("Will you watch the other one?"), "The answer, and what Morel asks")
	await press("TaleBeatNext_")
	await framed(ratio, "The garden")
	check(button("TaleArrangeDone_").text == "Set the habitat" and words().contains("You choose. I’ll hold the edge."), "The worktable")
	await in_reach("On arriving, under the Moto G's camera")
	await press("TaleSceneOption_foundation_lichen")
	check(words().contains("Look at those little frills"), "A remark on the lichen")
	await press("TaleSceneOption_shelter_bark")
	check(words().contains("A roof with a way out at both ends") and not words().contains("little frills"), "then on the bark alone")
	await press("TaleSceneOption_companion_amethyst")
	check(shown() == ["tray", "lichen", "bark-shadow", "bark", "dormant-shadow", "dormant", "amethyst-shadow", "amethyst"], "What is chosen is drawn at once: " + str(shown()))
	await press("TaleArrangeDone_")
	var earlier := ["dormant", "emerge", "develop"]
	for step in 3:
		await rest()
		var action := button("TaleBeatNext_")
		check(action != null and action.text == ["Place the dew", "Clear the rim", "Open the gap"][step], "One plain action: " + str(action.text if action != null else "none"))
		check(str(app.overlay.find_child("TalePortrait", true, false).get_meta("art")).ends_with("morel_garden.png"), "Morel, seated")
		await framed(ratio, PHASES[step])
		app.audio.heard.clear()
		var sfx: float = app.audio.sfx_db
		app.audio.sfx_db = -20.0
		# Three quick taps, and one on whatever took its place, are one action.
		for tap in 3: action.pressed.emit()
		var next := button("TaleBeatNext_")
		if next != null: next.pressed.emit()
		await settle(2)
		check(app.tales.stage(ID).id == STAGES[step + 3] and app.tales.grown_to(ID, SCENE) == PHASES[step + 1], "Quick taps grow it once: " + app.tales.stage(ID).id)
		app.audio.sfx_db = sfx
		check(app.audio.heard.has("discovery" if step == 2 else "craft"), "Growing is heard: " + str(app.audio.heard.keys()))
		var before: Control = app.overlay.find_child("TaleGrewFrom", true, false)
		check(before != null and "bark" in shown(before) and earlier[step] in shown(before), "The change is seen happening")
		check(find_tales(on_disk()).active[ID].stage == STAGES[step + 3], "and is already saved")
		await back()
		app.show_page("Journal")
		await settle()
		app.tales_view.open(ID)
		await settle()
		check(["emerge", "develop", "crystalroot"][step] in shown() and app.overlay.find_child("TaleGrewFrom", true, false) == null, "Picked up where it was left, without growing again")
	# The phone will not write: the tale goes on, says so where it can be seen,
	# and the next step that can be saved saves everything.
	var place: String = app.store.base_path
	var until_now := JSON.stringify(find_tales(on_disk()))
	app.store.base_path = "user://no-such-folder/save.json"
	await press("TaleBeatNext_")
	await press("TaleAnswer_morel_garden_dream_v3_end_response_leave")
	check(app.overlay.find_child("TaleUnsaved", true, false) != null and app.tales.stage(ID).id == "dream_v3_reveal", "A page that could not be saved says so: " + words())
	check(JSON.stringify(find_tales(on_disk())) == until_now, "and the save before it is as it was")
	app.store.base_path = place
	app.show_page("Home")
	app.act({"ok": true, "message": ""})
	app.close_overlay()
	check(not app.store.unsaved and find_tales(on_disk()).active[ID].picks.has("dream_v3_end_response"), "The next step saves it, and nothing is lost")
	# Back to before the answer, for the rest of the telling.
	app.tales.record().active[ID].picks.erase("dream_v3_end_response")
	app.tales_view.open(ID)
	await settle()
	check(app.overlay.find_child("TaleUnsaved", true, false) == null, "and no more is said of it")
	check(words().contains("Crystalroot. See how it’s tucked") and not words().contains("Moonbloom") and not words().contains("Wildsong"), "What grew, and only that")
	await press("TaleBeatNext_")
	await press("TaleAnswer_morel_garden_dream_v3_end_response_again")
	check(words().contains("respectable while") and "crystalroot" in shown(), "The reply, beside the garden")
	await press("TaleBeatNext_")
	check("crystalroot" in shown() and words().contains("Shall we give this first one a name?") and button("TalePass_").text == "Leave unnamed", "A name, if they like, under the garden itself")
	await framed(ratio, "The naming")
	await press("TaleNameDone_")
	check(app.tales.stage(ID).id == NAMING and (app.overlay.find_child("TaleNameRefused", true, false) as Label).visible, "Nothing written is not a name")
	await press("TaleNameIdea_0")
	check((app.overlay.find_child("TaleNameField", true, false) as LineEdit).text == "The Crooked Drop", "A suggestion fills the field")
	var named := button("TaleNameDone_")
	for tap in 3: named.pressed.emit()
	await settle()
	check(app.tales.stage(ID).id == "dream_v3_keep" and words().contains("Morel whispers the name.") and words().contains("Same sides next time?"), "The name, whispered, and straight on: " + words())
	await rest()
	var keep := button("TaleBeatNext_")
	check(keep.text == "Keep our first garden", "Keep our first garden")
	for tap in 3: keep.pressed.emit()
	await settle()
	check(app.tales.done(ID) and "crystalroot" in shown() and words().contains("“Look.”") and app.state.value.wander.notes.count("morel_dream_garden") == 1, "It ends on the garden")
	app.state.value.settings.reduced_motion = true

	# The card: the memory, and the garden.
	app.close_overlay()
	app.journal_view.open_at(ID)
	await settle()
	check(button("TaleVisit_").text == "Visit garden", "Visit garden")
	await press("TaleVisit_")
	await framed(ratio, "The visit")
	check(words().contains("Our living garden") and words().contains("Have a look from your side.") and not words().contains("The Crooked Drop"), "The living garden, greeted, without the first one's name")
	var kept := JSON.stringify(find_tales(on_disk()))

	# Arranged, then left by Cancel, by Back, and from the preview.
	for way in ["cancel", "back", "preview"]:
		await press("TaleRedesign_")
		check("dormant" in shown() and not "crystalroot" in shown() and words().contains("Our first garden’s safe in the Journal."), "A draft starts small, from the garden as it stands")
		await press("TaleSceneOption_shelter_open")
		check("dormant" in shown() and not "bark" in shown() and words().contains("Nothing between it and the moon."), "with the same remarks")
		app._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		app._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
		check(JSON.stringify(find_tales(on_disk())) == kept, "Nothing is saved by arranging, nor by leaving the app")
		match way:
			"cancel": await press("DialogAction")
			"back": await back()
			"preview":
				await press("TaleRedesignPreview_")
				await framed(ratio, "The preview")
				check("moonbloom" in shown() and words().contains("Shall we keep it this way?") and button("TaleRedesignConfirm_").text == "Keep this garden", "Previewed full grown in one step")
				await press("TaleRedesignKeepArranging")
				check("dormant" in shown() and app.tales.redesigning(ID) and app.tales.selection(ID, SCENE).shelter.option == "open", "Keep arranging goes back to the draft")
				await press("TaleRedesignPreview_")
				await back()
		check(not app.tales.redesigning(ID) and app.overlay.find_child("TaleVisit", true, false) != null and "crystalroot" in shown() and not words().contains("I thought I recognised"), "Left by %s: back in the garden, unchanged, and nothing said to be kept" % way)
		check(JSON.stringify(find_tales(on_disk())) == kept, "and on disk")

	# A draft left open does not reach a memory opened over it.
	await press("TaleRedesign_")
	await press("TaleSceneOption_shelter_leaf")
	app.tales_view.remember(ID)
	await settle()
	check("crystalroot" in shown() and words().contains("Our first garden grew Crystalroot.") and not words().contains("Wildsong"), "The memory is of the first garden, whatever is being tried")
	app.close_overlay()
	app.tales_view.visit(ID)
	await settle()

	# It cannot be saved: nothing is said to be kept, and nothing is.
	await press("TaleRedesign_")
	await press("TaleSceneOption_shelter_open")
	await press("TaleRedesignPreview_")
	await rest()
	var keeping := button("TaleRedesignConfirm_")
	app.store.writable = false
	keeping.pressed.emit()
	await settle()
	check("crystalroot" in shown() and app.tales.current_arrangement(ID).shelter.option == "bark" and not words().contains("I’ll start over here") and words().contains("could not be saved"), "A save that fails keeps the garden as it was, and says so")
	app.store.writable = true
	app.tales_view.visit(ID)
	await settle()

	# Kept, kept again, and brought back by hand.
	for step in [["open", "moonbloom", "I’ll start over here."], ["open", "moonbloom", "I thought I recognised that view."], ["bark", "crystalroot", "You were just there."]]:
		await press("TaleRedesign_")
		await press("TaleSceneOption_shelter_" + step[0])
		await press("TaleRedesignPreview_")
		app.tales_view.quiet_until = Time.get_ticks_msec() + 450
		# The tail of a double tap does not keep what was only just shown.
		button("TaleRedesignConfirm_").pressed.emit()
		check(app.tales.redesigning(ID), "Looking is not keeping")
		await rest()
		var confirm := button("TaleRedesignConfirm_")
		for tap in 3: confirm.pressed.emit()
		await settle()
		check(step[1] in shown() and words().contains(step[2]) and find_tales(on_disk()).done[ID].current[SCENE].shelter.option == step[0], "%s: %s" % [step[1], words()])
		await press("TaleVisitMemory")
		check("crystalroot" in shown() and not "moonbloom" in shown() and words().contains("We called it “The Crooked Drop”."), "The memory stays the first garden, with its name")
		await back()
		check(step[1] in shown(), "and leads back to the garden")
	check(app.state.value.wander.notes.count("morel_dream_garden") == 1, "No reward came twice")

	# Morel's page in the Grimoire leads to the same memory.
	app.close_overlay()
	app.show_profile("morel")
	await settle()
	check(words().contains("provided the Keeper watches one of them"), "The note is on Morel's page")
	await press("ProfileTale")
	check("crystalroot" in shown() and app.overlay.find_child("TaleMemory", true, false) != null, "and so is the first garden")
	app.close_overlay()

# --- Wisp's lanterns: a tall painting ------------------------------------------------

func lanterns() -> void:
	var places: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/tales/wisp_lanterns/registration.json")).positions
	app.tales_view.open(WISP)
	await settle()
	await press("TaleAccept_")
	for place in ["left", "centre", "right", "left"]:
		await press("TaleSceneOption_position_" + place)
		check(shown() == ["moonwater", "reflection", "glow", "air_halo", "lantern"], "Moonwater, then reflection, glow, halo and lantern: " + str(shown()))
		await framed(1188.0 / 1320.0, "Moonwater")
		var canvas: Control = app.overlay.find_child("SceneCanvas", true, false).get_child(0)
		var scale := canvas.size.x / 1188.0
		for node in canvas.get_children():
			var layer := str(node.get_meta("art")).get_file().get_basename()
			var at := Vector2.ZERO if layer == "moonwater" else Vector2(places[place][layer][0], places[place][layer][1])
			var size: Vector2 = node.texture.get_size()
			check(node.position.distance_to(at * scale) < 0.6 and node.size.distance_to(size * scale) < 0.6, "%s at its registered place, %s: %s" % [layer, place, node.position / scale])
	var portrait: Control = app.overlay.find_child("TalePortrait", true, false)
	check(str(portrait.get_meta("art")).ends_with("wisp_lantern.png") and str(catalog.find_entry("familiars", "wisp").portrait).ends_with("wisp_everyday.png"), "The story pose here, and the everyday Wisp everywhere else")
	# Left and come back to.
	await back()
	var again := told(MoonSaveStore.new(catalog, SAVE + ".ui").load_state())
	check(again.selection(WISP, "wisp_moonwater").position.option == "left", "The lantern is where it was left")
	app.tales_view.open(WISP)
	await settle()
	check(app.overlay.find_child("TaleGrewFrom", true, false) == null and app.overlay.find_child("TaleSceneOption_position_left", true, false).text.begins_with("✓"), "still and marked")
	await press("TaleArrangeDone_")
	check(app.tales.done(WISP), "and it ends")
	app.close_overlay()
	app.audio.stop_all()
	app.queue_free()
	await create_timer(0.4).timeout
