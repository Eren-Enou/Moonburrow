extends SceneTree

# Something that grows, and goes on living after its tale: the mechanics of
# Morel's garden (docs/tales/MOREL_ARCHITECTURE.md) and the portrait scene Wisp's
# lanterns need, played on technical drafts with stand-in words
# (tests/fixtures/*_technical.json). Neither tale is in the game: their words
# are not Claude's to write. Everything else here is real: the approved art,
# the app's own dialogs, and saves written and read back after every step.
#
#   Godot --headless --path . --script tests/garden_test.gd

const Walker := preload("res://tools/authoring/tale_walker.gd")
const ID := "morel_garden"
const SCENE := "dream_garden"
const WISP := "wisp_lanterns_technical"
const SAVE := "user://garden-test.json"
const ART := "res://assets/tales/morel_dream/"
const PHASES := ["dormant", "emerging", "developing", "mature"]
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
	check(MoonTales.find(ID).is_empty() and MoonTales.find(WISP).is_empty() and MoonTales.scene_def(SCENE).is_empty(), "Neither draft is in the game")
	for draft in ["morel_garden_technical", "wisp_moonwater_technical"]:
		check(Walker.use_draft("res://tests/fixtures/%s.json" % draft).is_empty(), draft + " loads")
	check(not Walker.standing_in.any(func(line: String) -> bool: return line.begins_with("picture")), "Every picture is the real one: " + str(Walker.standing_in))
	art()
	validation()
	pictures()
	every_garden()
	living()
	refused_records()
	await on_screen()
	await lanterns()
	MoonTales.shared = live
	clean()
	print("GARDEN: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)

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
	check(sound.is_empty(), "Both drafts are valid: " + sound)
	for mistake in [
		["must grow to the very next phase", func(item: Dictionary, _scene: Dictionary) -> void: item.stages[1].grows = "developing"],
		["not full grown by the end", func(item: Dictionary, _scene: Dictionary) -> void: item.stages.remove_at(3)],
		["grows must name a later phase", func(item: Dictionary, _scene: Dictionary) -> void: item.stages[1].grows = "dormant"],
		["tend needs an action", func(item: Dictionary, _scene: Dictionary) -> void: item.stages[1].erase("action")],
		["arranged in an earlier part", func(item: Dictionary, _scene: Dictionary) -> void: item.stages.push_back(item.stages.pop_front())],
		["cannot have an if", func(item: Dictionary, _scene: Dictionary) -> void: item.stages[2]["if"] = {"home": "hex"}],
		["some arrangements would show nothing", func(_item: Dictionary, scene: Dictionary) -> void: scene.effects.pop_back()],
		["draws nothing", func(_item: Dictionary, scene: Dictionary) -> void: scene.growth[1].erase("layers")],
		["named twice", func(_item: Dictionary, scene: Dictionary) -> void: scene.growth[1].id = "dormant"],
		["redesign is", func(item: Dictionary, _scene: Dictionary) -> void: item.redesign["cost"] = 3]]:
		var found := errors_of(mistake[1])
		check(found.contains(mistake[0]), "Refused: %s; got: %s" % [mistake[0], found])

# --- Every garden, in every phase -------------------------------------------------

func gardens() -> Array:
	return Walker.arrangements(MoonTales.scene_def(SCENE))

func wanted(garden: Dictionary, phase: String) -> Array:
	var names: Array = ["tray"]
	if garden.foundation.option != "moss": names.append(garden.foundation.option)
	if garden.shelter.option != "open": names.append_array([garden.shelter.option + "-shadow", garden.shelter.option])
	names.append_array([garden.companion.option + "-shadow", garden.companion.option])
	if phase == "mature":
		var outcome: String = OUTCOMES[garden.shelter.option]
		names.append_array([outcome + "-shadow", outcome])
		if outcome == "moonbloom": names.append("moonbloom-ground-light")
	else:
		var sprout: String = {"dormant": "dormant", "emerging": "emerge", "developing": "develop"}[phase]
		names.append_array([sprout + "-shadow", sprout])
	names.sort_custom(func(a: String, b: String) -> bool: return PINS[a][2] < PINS[b][2])
	return names

func pictures() -> void:
	var tales := MoonTales.new(fresh(), catalog)
	var seen := {}
	for garden in gardens():
		for phase in PHASES:
			var drawn: Array = tales.scene_layers(ID, SCENE, garden, phase)
			var names: Array = drawn.map(func(layer: Dictionary) -> String: return str(layer.art).get_file().get_basename())
			check(names == wanted(garden, phase), "%s %s: %s" % [garden.values().map(func(part: Dictionary) -> String: return part.option), phase, names])
			check(drawn.all(func(layer: Dictionary) -> bool: return layer.at == PINS[str(layer.art).get_file().get_basename()][1]), "each piece at its registered place")
			seen[names] = true
	check(gardens().size() == 27 and seen.size() == 108, "27 gardens in 4 phases, all different: %d" % seen.size())

func fresh() -> MoonState:
	var state := MoonState.new()
	state.value.tutorial = 6
	state.value.familiars = ["morel", "wisp"]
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

func choose(tales: MoonTales, garden: Dictionary) -> void:
	for category in garden: check(tales.arrange(ID, category, garden[category].option).ok, "Chosen: " + garden[category].option)

# Told to the end with the game closed after every step.
func grow(garden: Dictionary, name: String) -> MoonTales:
	var tales := told(fresh())
	check(tales.start(ID).ok, "It begins")
	for category in garden:
		tales.arrange(ID, category, garden[category].option)
		tales = reopened(tales, "choosing the " + category)
	check(tales.grown_to(ID, SCENE) == "dormant", "Dormant while it is arranged")
	tales.advance(ID)
	for step in 3:
		tales = reopened(tales, PHASES[step])
		check(tales.grown_to(ID, SCENE) == PHASES[step] and tales.selection(ID, SCENE) == garden, "Back at %s, the garden as it was chosen" % PHASES[step])
		var result := tales.advance(ID)
		check(result.ok and result.grew == {"scene": SCENE, "from": PHASES[step], "to": PHASES[step + 1]}, "One action, one phase")
	tales = reopened(tales, "mature")
	check(tales.grown_to(ID, SCENE) == "mature" and str(tales.stage(ID).id) == "naming", "Mature before it is named")
	var end: Dictionary = tales.advance(ID, name) if not name.is_empty() else tales.pass_by(ID)
	check(end.ok and end.get("finished", false) and end.rewards.size() == 1, "It ends, with its reward")
	var outcome: String = OUTCOMES[garden.shelter.option].capitalize()
	var named: Array = end.lines.filter(func(line: String) -> bool: return line.contains("became"))
	check(named.size() == 1 and named[0].contains(outcome), "The ending names the one that grew: " + str(named))
	return reopened(tales, "the end")

func every_garden() -> void:
	var names := ["", "Suggestion one", "Ночной сад", "夢の庭", "Ж".repeat(24), "It's 3 o'clock & <b>we</b>"]
	for index in gardens().size():
		var garden: Dictionary = gardens()[index]
		var name: String = names[index % names.size()].left(24).strip_edges()
		var tales := grow(garden, name)
		check(tales.remembered_arrangement(ID) == garden and tales.current_arrangement(ID) == garden, "Kept as it was made")
		var entry: Dictionary = tales.record().done[ID]
		check(not entry.has("current") and entry.get("names", {}).get("naming", "") == name and entry.has("names") == (not name.is_empty()), "Named only if the player named it: " + JSON.stringify(entry.get("names", {})))
		var memory: String = " ".join(tales.memory(ID).lines)
		for category in garden:
			for option in MoonTales.scene_category(MoonTales.scene_def(SCENE), category).options:
				check(memory.contains(option.word) == (option.id == garden[category].option), "The memory speaks only of what was chosen: " + option.word)
		check(memory.contains("called") == (not name.is_empty()) and (name.is_empty() or memory.contains(name)), "and of a name only if there is one")
	var tales := told(fresh())
	tales.start(ID)
	for step in 4: tales.advance(ID)
	for bad in ["", "   ", "Ж".repeat(25), "two\nlines", "{scene:x}"]: check(not tales.advance(ID, bad).ok and str(tales.stage(ID).id) == "naming", "Not a name: " + JSON.stringify(bad))

# --- The garden afterwards --------------------------------------------------------

func all_that_is_said(tales: MoonTales) -> String:
	return JSON.stringify([tales.memory(ID), tales.afterwords("morel"), tales.kept_arrangement(ID, SCENE), tales.say(ID, MoonTales.find(ID).ending)])

func living() -> void:
	var first := {"foundation": {"option": "moss", "color": ""}, "shelter": {"option": "leaf", "color": ""}, "companion": {"option": "stones", "color": ""}}
	var tales := grow(first, "Ночной сад")
	var everything_else := tales.state.value.duplicate(true)
	everything_else.erase("tales")
	var memory := all_that_is_said(tales)
	var saved := JSON.stringify(tales.record())
	for garden in gardens():
		# An open draft is seen and remarked on, and changes nothing else.
		check(tales.begin_redesign(ID), "A redesign opens")
		for category in garden:
			var result := tales.arrange(ID, category, garden[category].option)
			check(result.ok, "Arranged")
		check(tales.selection(ID, SCENE) == garden, "The draft is what is being arranged")
		check(all_that_is_said(tales) == memory, "No word of the memory follows the draft")
		check(JSON.stringify(tales.record()) == saved, "Nothing of it is kept yet")
		# Closed in the middle.
		check(reopened(tales, "an open draft").current_arrangement(ID) == tales.current_arrangement(ID), "Closing the game leaves the last one kept")
		tales.cancel_redesign(ID)
		check(JSON.stringify(tales.record()) == saved, "Cancelled, all as it was")
		tales.begin_redesign(ID)
		choose(tales, garden)
		check(tales.confirm_redesign(ID).ok and tales.current_arrangement(ID) == garden, "Confirmed, it stands")
		tales = reopened(tales, "a confirmed redesign")
		check(tales.current_arrangement(ID) == garden and tales.remembered_arrangement(ID) == first and all_that_is_said(tales) == memory, "and the first one is remembered as it was")
		saved = JSON.stringify(tales.record())
	var now := tales.state.value.duplicate(true)
	now.erase("tales")
	check(JSON.stringify(now, "", true) == JSON.stringify(JSON.parse_string(JSON.stringify(everything_else)), "", true), "27 redesigns gave and took nothing")
	check(not tales.start(ID).ok and not tales.advance(ID).ok, "It cannot be finished twice")
	# Told again: for its own sake only.
	var telling := MoonTelling.new(tales, ID)
	for step in 4: telling.advance(ID)
	check(telling.pass_by(ID).get("finished", false), "It can be told again")
	check(not telling.replace_memory(tales).ok and JSON.stringify(tales.record()) == saved, "but never in place of the first garden, or of the living one")

func refused_records() -> void:
	var store := MoonSaveStore.new(catalog, SAVE)
	var old := fresh()
	check(store.valid(old.value), "A save from before gardens is as valid as it was")
	var tales := grow(gardens()[5], "")
	for damage in [
		["an unknown part", func(entry: Dictionary) -> void: entry.scenes[SCENE].shelter.option = "umbrella"],
		["a garden with no beginning", func(entry: Dictionary) -> void:
			entry["current"] = entry.scenes.duplicate(true)
			entry.erase("scenes")],
		["a name too long", func(entry: Dictionary) -> void: entry["names"] = {"naming": "x".repeat(25)}]]:
		var copy: Dictionary = tales.state.value.duplicate(true)
		damage[1].call(copy.tales.done[ID])
		check(not store.valid(copy), "Refused: " + damage[0])

# --- On the screen ----------------------------------------------------------------

func button(prefix: String) -> Button:
	var places: Array = [app.overlay] if is_instance_valid(app.overlay) else [app.content]
	for place in places:
		for node in place.find_children(prefix + "*", "Button", true, false):
			if node.is_visible_in_tree() and not node.disabled: return node
	return null

func press(prefix: String) -> void:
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

func on_disk() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(SAVE + ".ui"))

func find_tales(value: Variant) -> Dictionary:
	if value is Dictionary:
		if value.has("tales") and value.tales is Dictionary and value.tales.has("done"): return value.tales
		for key in value:
			var found := find_tales(value[key])
			if not found.is_empty(): return found
	return {}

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
	app.tales_view.open(ID)
	await settle()
	await press("TaleAccept_")
	await framed(1280.0 / 801.0, "The garden")
	await press("TaleSceneOption_foundation_lichen")
	await press("TaleSceneOption_shelter_bark")
	await press("TaleSceneOption_companion_amethyst")
	check(shown() == ["tray", "lichen", "bark-shadow", "bark", "dormant-shadow", "dormant", "amethyst-shadow", "amethyst"], "What is chosen is drawn at once: " + str(shown()))
	await press("TaleArrangeDone_")
	for step in 3:
		if step == 0: await press("TaleOnward_")
		var action := button("TaleTendDo_")
		check(action != null and action.text == ["Place the dew", "Clear the rim", "Open the gap"][step], "One plain action: " + str(action.text if action != null else "none"))
		await framed(1280.0 / 801.0, "Tending")
		# Three quick taps on the same button are one action.
		for tap in 3: action.pressed.emit()
		await settle(2)
		check(app.tales.grown_to(ID, SCENE) == PHASES[step + 1], "Quick taps grow it once: " + app.tales.grown_to(ID, SCENE))
		var before: Control = app.overlay.find_child("TaleGrewFrom", true, false)
		check(before != null and ("bark" in shown(before)) and (["dormant", "emerge", "develop"][step] in shown(before)), "The change is seen happening")
		check(find_tales(on_disk()).active[ID].stage == ["rim", "gap", "naming"][step], "and is already saved")
		# Closed with Back and picked up again from the journal.
		await back()
		app.show_page("Journal")
		await settle()
		app.tales_view.open(ID)
		await settle()
		check(["emerge", "develop", "crystalroot"][step] in shown() or step == 2, "Picked up where it was left")
	await press("TalePass_")
	check(app.tales.done(ID) and "crystalroot" in shown(), "It ends, unnamed, with what grew")
	var notes: int = app.state.value.wander.notes.size()
	app.state.value.settings.reduced_motion = true

	# The card: the memory, and the garden.
	app.close_overlay()
	app.journal_view.open_at(ID)
	await settle()
	check(button("TaleMemory_") != null, "Remember it")
	await press("TaleVisit_")
	await framed(1280.0 / 801.0, "The visit")
	check(button("TaleRedesignOriginal_") == null, "Nothing to return to yet")
	var kept := JSON.stringify(find_tales(on_disk()))

	# Arranged, then left by Cancel, by Back, and from the preview.
	for way in ["cancel", "back", "preview"]:
		await press("TaleRedesign_")
		check("crystalroot" in shown(), "It opens on the garden as it stands, full grown")
		await press("TaleSceneOption_shelter_open")
		check("moonbloom" in shown() and "moonbloom-ground-light" in shown(), "The draft shows what it would be")
		check(app.overlay.find_children("*", "Label", true, false).any(func(label: Label) -> bool: return label.name == "TaleReaction"), "and is remarked on")
		check(JSON.stringify(find_tales(on_disk())) == kept, "Nothing is saved by arranging")
		# Put away by Android and brought back: still not kept.
		app._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		check(JSON.stringify(find_tales(on_disk())) == kept, "nor by leaving the app")
		app._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
		match way:
			"cancel": app.tales_view.leave_redesign(ID)
			"back": await back()
			"preview":
				await press("TaleRedesignPreview_")
				await framed(1280.0 / 801.0, "The preview")
				await back()
				check(button("TaleSceneOption_shelter_open") != null and app.tales.redesigning(ID) and "moonbloom" in shown(), "Back from the preview keeps arranging")
				await press("TaleRedesignPreview_")
				await press("TaleRedesignKeepArranging")
				check("moonbloom" in shown() and app.tales.redesigning(ID), "So does Keep arranging")
				app.tales_view.leave_redesign(ID)
		await settle()
		check(not app.tales.redesigning(ID) and app.overlay.find_child("TaleVisit", true, false) != null and "crystalroot" in shown(), "Left by %s: back in the garden, unchanged" % way)
		check(JSON.stringify(find_tales(on_disk())) == kept, "and on disk")

	# Confirmed.
	await press("TaleRedesign_")
	await press("TaleSceneOption_shelter_open")
	await press("TaleRedesignPreview_")
	var confirm := button("TaleRedesignConfirm_")
	for tap in 3: confirm.pressed.emit()
	await settle()
	check("moonbloom" in shown() and find_tales(on_disk()).done[ID].current[SCENE].shelter.option == "open", "Confirmed, it stands and is saved")
	await press("TaleVisitMemory")
	check("crystalroot" in shown() and not "moonbloom" in shown(), "The memory shows the first garden")
	var remembered: Array = app.overlay.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
	check(remembered.any(func(line: String) -> bool: return line.contains("curved bark")) and not remembered.any(func(line: String) -> bool: return line.contains("open moonlight") or line.contains("Moonbloom")), "in its own words")
	await back()
	check("moonbloom" in shown(), "and leads back to the garden")

	# Home again to the first arrangement, by the same preview.
	await press("TaleRedesignOriginal_")
	check("crystalroot" in shown() and find_tales(on_disk()).done[ID].current[SCENE].shelter.option == "open", "The first arrangement is previewed, not imposed")
	await press("TaleRedesignConfirm_")
	check("crystalroot" in shown() and button("TaleRedesignOriginal_") == null, "Returned to the first arrangement")
	check(app.state.value.wander.notes.size() == notes, "No reward came twice")

	# From the memory, the garden is one step away. Told again, it is not replaced.
	app.close_overlay()
	app.tales_view.remember(ID)
	await settle()
	await press("MemoryToVisit")
	check(app.overlay.find_child("TaleVisit", true, false) != null, "The garden, from its memory")
	app.close_overlay()

# --- Wisp's lanterns: a tall painting ------------------------------------------------

func lanterns() -> void:
	var places: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/tales/wisp_lanterns/registration.json")).positions
	app.tales_view.open(WISP)
	await settle()
	await press("TaleAccept_")
	for place in ["left", "centre", "right", "left"]:
		await press("TaleSceneOption_position_" + place)
		check(shown() == ["moonwater", "reflection", "glow", "lantern"], "Moonwater, then reflection, glow and lantern: " + str(shown()))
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
