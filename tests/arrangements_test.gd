extends SceneTree

# Arrangements kept for later, trying a treasure before keeping it, and Undo
# for everything the room can be: nothing is used up, given or lost, and a
# save that has none of it is exactly the save it was.

const SAVE := "user://arrangements-test.json"
var checks := 0
var failures := 0
var app: Control

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _initialize() -> void:
	call_deferred("run")

func settle(frames: int = 4) -> void:
	for frame in frames: await process_frame

func clean() -> void:
	for suffix in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE + suffix))

func press(node_name: String) -> void:
	var button := app.find_child(node_name, true, false) as Button
	check(button != null and not button.disabled, "There is a working %s button" % node_name)
	if button != null and not button.disabled: button.pressed.emit()
	await settle()

func saved() -> Dictionary:
	return MoonSaveStore.new(app.catalog, SAVE).load_state().value

func run() -> void:
	clean()
	root.size = Vector2i(540, 960)
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	root.add_child(app)
	await settle()
	app.close_overlay()
	var value: Dictionary = app.state.value
	value.familiars = ["button", "selene"]
	value.tutorial = 6
	value.dust = 20
	value.owned_decor = ["crescent_mirror", "star_lantern", "crystal_ball", "rabbit_plush"]
	value.placements = {"wall": "crescent_mirror", "shelf": "crystal_ball"}
	app.store.save(app.state)
	check(not JSON.stringify(saved()).contains("arrangements"), "A save without any has no trace of them")
	# --- Keeping, comparing, using ---
	app.sanctuary_view.open_section("room")
	await settle()
	await press("KeepArrangement")
	check(app.sanctuary.arrangements().size() == 1 and saved().arrangements.size() == 1, "Keeping the room saves it")
	check(str(value.arrangements[0].name).begins_with("Moonlit"), "It has a name to recognise it by: " + str(value.arrangements[0].name))
	check((app.find_child("KeepArrangement", true, false) as Button).disabled, "The same room is not kept twice")
	var dust := int(value.dust)
	app.arrange("floor", "rabbit_plush")
	app.choose_atmosphere("candlelit")
	await settle()
	await press("KeepArrangement")
	check(value.arrangements.size() == 2 and value.arrangements[1].atmosphere == "candlelit", "An arrangement keeps its light")
	var second: Dictionary = value.placements.duplicate()
	await press("Arrangement_0")
	check(app.overlay.find_child("CompareDialog", true, false) != null and value.placements == second, "Looking at one changes nothing")
	await press("CompareNow")
	check((app.overlay.find_child("UseArrangement", true, false) as Button).disabled, "The room now is one tap away, to compare")
	await press("CompareKept")
	await press("UseArrangement")
	check(value.placements == {"wall": "crescent_mirror", "shelf": "crystal_ball"} and value.atmosphere == "moonlit", "Using one puts the treasures and the light back")
	check(saved().placements.size() == 2 and int(value.dust) == dust and value.owned_decor.size() == 4, "and saves it, at no cost")
	await press("UndoPlacement")
	check(value.placements == second and value.atmosphere == "candlelit", "Undo brings back the room and its light")
	await press("UndoPlacement")
	check(value.placements == second and value.get("atmosphere", "moonlit") == "moonlit", "Undo covers a change of light alone")
	await press("UndoPlacement")
	check(value.placements.size() == 2, "and a treasure placed before that")
	check(app.find_child("UndoPlacement", true, false) == null, "until there is nothing left to undo")
	# --- Names ---
	await press("RenameArrangement_0")
	var field := app.overlay.find_child("AskNameField", true, false) as LineEdit
	field.text = "   "
	await press("AskNameSave")
	check(is_instance_valid(app.overlay) and value.arrangements[0].name != "", "A name cannot be empty")
	field.text = "  Quiet\nevening  "
	await press("AskNameSave")
	check(value.arrangements[0].name == "Quiet evening" and saved().arrangements[0].name == "Quiet evening", "A new name is tidied and saved: " + str(value.arrangements[0].name))
	# --- Letting go ---
	await press("RemoveArrangement_1")
	app.close_overlay()
	check(value.arrangements.size() == 2, "Letting one go asks first")
	await press("RemoveArrangement_1")
	await press("ConfirmRemoveArrangement")
	check(value.arrangements.size() == 1 and value.owned_decor.size() == 4, "Only the kept copy goes")
	while value.arrangements.size() < MoonSanctuary.MAX_ARRANGEMENTS:
		var item: Dictionary = value.arrangements[0].duplicate(true)
		item.atmosphere = "deep_night"
		item.placements = {"wall": "crescent_mirror"}
		value.arrangements.append(item)
	check(not app.sanctuary.keep_arrangement("One more").ok, "There is room for six")
	check(app.store.valid(value), "Six kept arrangements are a valid save")
	# --- What a save may hold ---
	var good: Array = value.arrangements.duplicate(true)
	for broken in [[], {"a": 1}, [1], [{"name": "x"}],
		[{"name": "", "placements": {"wall": "crescent_mirror"}, "atmosphere": "moonlit"}],
		[{"name": "x", "placements": {}, "atmosphere": "moonlit"}],
		[{"name": "x", "placements": {"wall": "star_garland"}, "atmosphere": "moonlit"}],
		[{"name": "x", "placements": {"rug": "crescent_mirror"}, "atmosphere": "moonlit"}],
		[{"name": "x", "placements": {"shelf": "crystal_ball", "sill_left": "crystal_ball"}, "atmosphere": "moonlit"}],
		[{"name": "x", "placements": {"nowhere": "crystal_ball"}, "atmosphere": "moonlit"}],
		[{"name": "x", "placements": {"wall": "crescent_mirror"}, "atmosphere": "noon"}],
		good + good]:
		value.arrangements = broken
		check(not app.store.valid(value), "Refused: " + JSON.stringify(broken).left(80))
	value.arrangements = good
	# A light that was kept, in a save where it is not: the default, quietly.
	value.arrangements[0].atmosphere = "aurora"
	check(app.store.valid(value) and app.sanctuary.kept_light(value.arrangements[0]).id == "moonlit", "A light not yet kept falls back to moonlight")
	app.sanctuary.use_arrangement(0)
	check(value.atmosphere == "moonlit", "and using it never gives the light away")
	value.erase("arrangements")
	# --- Trying before keeping ---
	value.placements = {"wall": "crescent_mirror"}
	app.sanctuary_view.open_section("treasures")
	await settle()
	var before := JSON.stringify(value)
	app.sanctuary_view.try_treasure("black_lace_curtain", "")
	await settle()
	check(app.overlay.find_child("Preview_black_lace_curtain", true, false) != null, "A treasure can be seen in the room before it is kept")
	check((app.overlay.find_child("TryNote", true, false) as Label).text.contains("curtain hook"), "in the first nook that is free")
	await press("TryAt_wall")
	check((app.overlay.find_child("TryNote", true, false) as Label).text.contains("Crescent Mirror would be put away"), "and says what would make room")
	check(JSON.stringify(value) == before, "Trying changes nothing")
	await press("BuyTried")
	check("black_lace_curtain" in value.owned_decor and int(value.dust) == 5 and not is_instance_valid(app.overlay), "Keeping it from there works, at its price")
	app.sanctuary_view.try_treasure("dreamcatcher", "")
	await settle()
	check((app.overlay.find_child("BuyTried", true, false) as Button).disabled, "One that costs more than there is can still be tried")
	app.close_overlay()
	for key in MoonSanctuaryView.SHOWING:
		await press("Show_" + key)
		var cards: Array = app.content.find_children("Decor_*", "", true, false)
		var expected: int = {"all": 18, "out": 1, "away": 4, "find": 13}[key]
		check(cards.size() == expected, "%s shows %d treasures, not %d" % [key, expected, cards.size()])
	app.audio.stop_all()
	app.queue_free()
	await create_timer(0.4).timeout
	clean()
	print("ARRANGEMENTS: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)
