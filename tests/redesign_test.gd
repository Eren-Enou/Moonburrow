extends SceneTree

# Redesigning what a finished tale made (MoonTales `redesign`), the groundwork
# for Morel's garden: the memory keeps the arrangement as it was made, the
# current arrangement changes only when a redesign is confirmed, a cancelled
# one changes nothing, nothing is given, and older or damaged records are
# refused rather than guessed at. Morel's own content is not written yet, so
# this runs on a copy of Button's tale with `redesign` added.
#
#   Godot --headless --path . --script tests/redesign_test.gd

const ID := "button_table"
const SCENE := "button_table_setting"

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
	var saved := MoonTales.shared
	var copy: Dictionary = MoonTales.shared_data().duplicate(true)
	tale_in(copy)["redesign"] = {"scene": SCENE}
	MoonTales.shared = copy
	validation(copy)
	lifecycle()
	records()
	MoonTales.shared = saved
	check(MoonTales.find(ID).get("redesign", null) == null, "The game's own Button is untouched")
	print("REDESIGN: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)

func tale_in(data: Dictionary) -> Dictionary:
	return data.tales.filter(func(item: Dictionary) -> bool: return item.id == ID)[0]

func fresh() -> MoonTales:
	var state := MoonState.new()
	state.value.tutorial = 6
	state.value.familiars = ["button"]
	var tales := MoonTales.new(state, catalog)
	tales.data = MoonTales.shared
	return tales

func finished(tales: MoonTales) -> void:
	tales.record().done[ID] = {"picks": {}, "scenes": {SCENE: {"cloth": {"option": "moss_linen", "color": ""}, "tea": {"option": "celestial", "color": ""}, "centre": {"option": "lantern", "color": ""}}}}

func sound(tales: MoonTales) -> bool:
	return tales.valid_record(JSON.parse_string(JSON.stringify(tales.record())), func(appearance: Variant) -> bool: return appearance is Dictionary)

func validation(copy: Dictionary) -> void:
	var tales := fresh()
	check(tales.validate(catalog, MoonWandering.new()).is_empty(), "A tale may redesign its own arrangement: " + str(tales.validate(catalog, MoonWandering.new())))
	var cases := {
		"redesign is": [{"scene": "velvet_mask"}, {"scene": SCENE, "button": "Change it"}, "garden", {}],
	}
	for value in cases["redesign is"]:
		var data: Dictionary = copy.duplicate(true)
		tale_in(data).redesign = value
		var other := fresh()
		other.data = data
		check(" ".join(other.validate(catalog, MoonWandering.new())).contains("redesign is"), "Refused: redesign " + JSON.stringify(value))

func lifecycle() -> void:
	var tales := fresh()
	check(tales.redesign_scene(ID).is_empty() and not tales.begin_redesign(ID), "Nothing to redesign before the tale is finished")
	finished(tales)
	var made := tales.remembered_arrangement(ID)
	check(tales.current_arrangement(ID) == made, "At first, what stands is what was made")
	var before := JSON.stringify(tales.state.value)
	var others_before: Dictionary = tales.state.value.duplicate(true)
	others_before.erase("tales")

	# Cancelled: nothing changes, not even in memory.
	check(tales.begin_redesign(ID) and tales.redesigning(ID), "A redesign begins")
	check(tales.arranging(ID) == SCENE, "Its scene is the one being arranged")
	check(tales.arrange(ID, "cloth", "midnight_blue").ok and tales.selection(ID, SCENE).cloth.option == "midnight_blue", "The preview shows the change")
	check(JSON.stringify(tales.state.value) == before, "Choosing changes nothing saved")
	tales.cancel_redesign(ID)
	check(not tales.redesigning(ID) and tales.current_arrangement(ID) == made and JSON.stringify(tales.state.value) == before, "Cancelled: everything as it was")
	check(tales.selection(ID, SCENE) == made, "And the picture shows it again")

	# Confirming with nothing changed writes nothing.
	tales.begin_redesign(ID)
	tales.preview_redesign(ID)
	var same := tales.confirm_redesign(ID)
	check(same.ok and not same.changed and JSON.stringify(tales.state.value) == before, "Confirming no change saves nothing")

	# Confirmed: the current one changes, the memory does not.
	tales.begin_redesign(ID)
	tales.arrange(ID, "cloth", "midnight_blue")
	tales.arrange(ID, "centre", "fallen_star")
	check(not tales.confirm_redesign(ID).ok, "Nothing is kept before it is looked at")
	tales.preview_redesign(ID)
	var kept := tales.confirm_redesign(ID)
	check(kept.ok and kept.changed and not tales.redesigning(ID), "A redesign is kept")
	check(tales.current_arrangement(ID).cloth.option == "midnight_blue" and tales.current_arrangement(ID).centre.option == "fallen_star", "What stands now is the new one")
	check(tales.remembered_arrangement(ID) == made and tales.selection(ID, SCENE) == made, "The memory is still as it was made")
	var memory_art: Array = tales.scene_layers(ID, SCENE).map(func(layer: Dictionary) -> String: return str(layer.art).get_file())
	var now_art: Array = tales.scene_layers(ID, SCENE, tales.current_arrangement(ID)).map(func(layer: Dictionary) -> String: return str(layer.art).get_file())
	check(memory_art.has("cloth_moss_linen.png") and now_art.has("cloth_midnight_blue.png") and now_art.has("centre_fallen_star.png"), "Each is drawn as it is: %s / %s" % [memory_art, now_art])
	var others: Dictionary = tales.state.value.duplicate(true)
	others.erase("tales")
	check(JSON.stringify(others) == JSON.stringify(others_before), "Nothing is given or spent")
	check(sound(tales), "The record is sound")
	check(not tales.confirm_redesign(ID).ok, "Confirming twice keeps nothing more")

	# Again and again, each from what stands.
	var cloths := ["rose_velvet", "moss_linen", "midnight_blue"]
	for round in 12:
		tales.begin_redesign(ID)
		check(tales.selection(ID, SCENE) == tales.current_arrangement(ID), "Round %d starts from what stands" % round)
		tales.arrange(ID, "cloth", cloths[round % 3])
		tales.preview_redesign(ID)
		tales.confirm_redesign(ID)
	check(tales.current_arrangement(ID).cloth.option == cloths[11 % 3] and tales.remembered_arrangement(ID) == made, "Twelve redesigns later the memory is unchanged")
	check(tales.record().done[ID].keys().count("current") == 1 and tales.record().done[ID].current.size() == 1, "One current arrangement, never a history")

	# Closing in the middle: the draft is gone, what stands is kept.
	tales.begin_redesign(ID)
	tales.arrange(ID, "tea", "wildflower")
	var reopened := fresh()
	reopened.state.value.tales = JSON.parse_string(JSON.stringify(tales.record()))
	check(not reopened.redesigning(ID) and reopened.current_arrangement(ID).tea.option == "celestial", "Reopened mid-redesign: what was confirmed, not the draft")
	check(reopened.remembered_arrangement(ID) == made, "And the memory")

func records() -> void:
	var tales := fresh()
	finished(tales)
	tales.begin_redesign(ID)
	tales.arrange(ID, "cloth", "midnight_blue")
	tales.preview_redesign(ID)
	tales.confirm_redesign(ID)
	var good: Dictionary = JSON.parse_string(JSON.stringify(tales.record()))
	var damaged := {
		"a current arrangement of another scene": func(entry: Dictionary) -> void: entry.current = {"velvet_mask": entry.current[SCENE]},
		"two current arrangements": func(entry: Dictionary) -> void: entry.current["velvet_mask"] = {},
		"an unknown option": func(entry: Dictionary) -> void: entry.current[SCENE].cloth.option = "tartan",
		"a current arrangement with no memory beside it": func(entry: Dictionary) -> void: entry.erase("scenes"),
		"not a dictionary": func(entry: Dictionary) -> void: entry.current = "midnight",
	}
	for label in damaged:
		var copy: Dictionary = good.duplicate(true)
		damaged[label].call(copy.done[ID])
		check(not tales.valid_record(copy, func(appearance: Variant) -> bool: return appearance is Dictionary), "Refused: " + label)
	# A tale that does not redesign has no current arrangement.
	var velvet := good.duplicate(true)
	velvet.done["velvet_masquerade"] = {"picks": {}, "scenes": {"velvet_mask": {}}, "current": {"velvet_mask": {}}}
	check(not tales.valid_record(velvet, func(appearance: Variant) -> bool: return appearance is Dictionary), "Refused: a current arrangement where the tale has no redesign")
	# A record from before redesigning existed is sound, and stands as made.
	var older := fresh()
	finished(older)
	check(sound(older) and older.current_arrangement(ID) == older.remembered_arrangement(ID), "An older record: what stands is what was made, nothing invented")
