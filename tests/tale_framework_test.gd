extends SceneTree

# What the remaining tales can be built from, proved on a fixture that is
# never shipped: parts and beats that depend on earlier answers, parts that
# can be left out, something the player names, combined tests, and one tale
# remembering another. The fixture borrows Velvet's id (so its rewards are
# real); Velvet's own tale is not touched. Every path is played, and after
# every single step the save is written, read back and compared.

const ID := "velvet_masquerade"
const SAVE := "user://tale-framework-test.json"
var checks := 0
var failures := 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func clean() -> void:
	for suffix in ["", ".bak", ".tmp", ".keeper-draft", ".keeper-draft.tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE + suffix))

func _initialize() -> void:
	call_deferred("run")

func settle(frames: int = 5) -> void:
	for frame in frames: await process_frame

const STAGES := [
	{"id": "way", "type": "choose", "title": "Choose a way", "prompt": "The path forks.", "options": [
		{"id": "water", "text": "Along the water", "word": "the water", "reply": "Wet feet, then.", "remember": "You went by the water."},
		{"id": "wood", "text": "Through the wood", "word": "the wood", "reply": "Mind the roots."}]},
	{"id": "ferry", "type": "talk", "title": "The ferry", "if": {"choice": "way", "is": "water"}, "lines": ["The ferry is a teacup."]},
	{"id": "roots", "type": "conversation", "title": "The roots", "if": {"choice": "way", "is": "wood"}, "beats": [
		{"lines": ["The roots move over politely."]},
		{"id": "greet", "ask": "What do you say to them?", "options": [
			{"id": "thanks", "text": "Thank you", "reply": "They blush."}, {"id": "nothing", "text": "Nothing", "reply": "They quite understand."}]},
		{"if": {"choice": "greet", "is": "thanks"}, "lines": ["One of them waves."]},
		{"if": {"not": {"choice": "greet", "is": "thanks"}}, "lines": ["They go back to sleep."]}]},
	{"id": "guest", "type": "keeper", "title": "Someone comes along", "optional": true, "pass": "Go alone", "prompt": "Would anyone like to come?", "lines": ["{keeper:guest} comes too."], "skip_lines": ["You go alone, which is also company."]},
	{"id": "treat", "type": "give", "title": "Something to eat", "optional": true, "remembers": true, "offerings": ["clover_biscuit"], "lines": ["Crumbs."]},
	{"id": "island", "type": "name", "title": "Name the island", "prompt": "Nobody has named this island.", "unsaid": "the little island", "suggestions": ["Crumb", "Second Moon"], "lines": ["{name:island} it is."], "remember": "You named it {name:island}."},
	{"id": "boat", "type": "name", "title": "Name the boat", "optional": true, "pass": "It doesn’t mind", "prompt": "And the boat?", "unsaid": "the boat", "suggestions": ["Spoon", "Ladle"]}]
const ENDING := ["You come home by {choice:way} from {name:island}.",
	{"text": "The boat is called {name:boat} now.", "if": {"named": "boat"}},
	{"text": "{name:boat} never did get a name.", "if": {"not": {"named": "boat"}}},
	{"text": "{keeper:guest} is asleep before the door closes.", "if": {"brought": "guest"}},
	{"text": "Wet feet and good company.", "if": {"all": [{"choice": "way", "is": "water"}, {"brought": "guest"}]}},
	{"text": "Hex asks whether anybody sang.", "if": {"tale": "hex_spell", "choice": "cast", "is": "sung"}}]

func fixture() -> Dictionary:
	var copy: Dictionary = MoonTales.shared_data().duplicate(true)
	for item in copy.tales:
		if item.id != ID: continue
		item.stages = STAGES.duplicate(true)
		item.ending = ENDING.duplicate(true)
		# Only the fixture's own telling: none of Velvet's own.
		for key in ["editions", "ending_scene", "afterwards", "decline"]: item.erase(key)
		item["ending_keeper"] = "guest"
		item["memory"] = ["An island, once."]
	return copy

func run() -> void:
	clean()
	var live: Dictionary = MoonTales.shared_data()
	MoonTales.shared = fixture()
	validation()
	every_path()
	names_are_bounded()
	practice()
	await on_screen()
	MoonTales.shared = live
	check(MoonTales.find(ID).name == "An Occasion of Our Own" and MoonTales.find(ID).stages.size() == 4, "Velvet's own tale is as it was")
	clean()
	print("TALE FRAMEWORK: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)

func errors_of(change: Callable) -> String:
	var copy := fixture()
	var item: Dictionary = copy.tales.filter(func(entry: Dictionary) -> bool: return entry.id == ID)[0]
	change.call(item)
	var kept := MoonTales.shared
	MoonTales.shared = copy
	var catalog := MoonCatalog.new()
	var found := " | ".join(MoonTales.new(MoonState.new(), catalog).validate(catalog, MoonWandering.new()))
	MoonTales.shared = kept
	return found

func validation() -> void:
	check(errors_of(func(_item: Dictionary) -> void: pass).is_empty(), "The fixture is valid: " + errors_of(func(_item: Dictionary) -> void: pass))
	for mistake in [
		["the first part cannot have an if", func(item: Dictionary) -> void: item.stages[0]["if"] = {"home": "hex"}],
		["unknown choice nowhere", func(item: Dictionary) -> void: item.stages[1]["if"] = {"choice": "nowhere", "is": "x"}],
		["has no option sky", func(item: Dictionary) -> void: item.stages[2].beats[2]["if"] = {"choice": "greet", "is": "sky"}],
		["parts can be optional", func(item: Dictionary) -> void: item.stages[0]["optional"] = true],
		["skip_lines are for an optional part", func(item: Dictionary) -> void: item.stages[1]["skip_lines"] = ["Oh."]],
		["needs unsaid", func(item: Dictionary) -> void: item.stages[5].erase("unsaid")],
		["two to six suggestions", func(item: Dictionary) -> void: item.stages[5].suggestions = ["A name far too long to have been typed"]],
		["names no name stage", func(item: Dictionary) -> void: item.ending.append("{name:nobody}")],
		["all needs a list", func(item: Dictionary) -> void: item.ending.append({"text": "x", "if": {"all": [{"home": "hex"}]}})],
		["unknown keeper stage", func(item: Dictionary) -> void: item.ending.append({"text": "x", "if": {"brought": "way"}})]]:
		var found := errors_of(mistake[1])
		check(found.contains(mistake[0]), "Refused: %s; got: %s" % [mistake[0], found])

var catalog := MoonCatalog.new()

func fresh() -> MoonState:
	var state := MoonState.new()
	state.value.familiars = ["velvet", "hex"]
	state.value.offerings["clover_biscuit"] = 1
	state.value.tales.done["hex_spell"] = {"picks": {"ingredient": "elixir", "cast": "sung"}}
	var look: Dictionary = MoonKeeperCatalog.new().data.review_looks[0].appearance
	state.value.atelier.keeper_designs = [{"id": "%032x" % 7, "name": "Wren", "notes": "", "appearance": look.duplicate(true), "revision": 1}]
	return state

# Written, read back, and told on from there: as if the game were closed
# after every step.
func reopened(state: MoonState, where: String) -> MoonState:
	var store := MoonSaveStore.new(catalog, SAVE)
	check(store.valid(state.value) and store.save(state), "Saves at " + where)
	var loaded := MoonSaveStore.new(catalog, SAVE).load_state()
	check(JSON.stringify(loaded.value.tales, "", true) == JSON.stringify(JSON.parse_string(JSON.stringify(state.value.tales)), "", true), "Reads back the same at " + where)
	return loaded

func every_path() -> void:
	var tellings := 0
	for way in ["water", "wood"]:
		for greet in (["thanks", "nothing"] if way == "wood" else [""]):
			for extras in 8:
				var brings := extras & 1 > 0
				var shares := extras & 2 > 0
				var boat := extras & 4 > 0
				var state := fresh()
				var tales := MoonTales.new(state, catalog)
				tales.start(ID)
				var visited: Array = []
				var said: Array = []
				var parts := 0
				while tales.active(ID) and visited.size() < 12:
					var current := tales.stage(ID)
					visited.append(current.id)
					check(tales.stage_number(ID) == visited.size(), "Part %d is counted as such" % visited.size())
					parts = tales.path(ID).size()
					state = reopened(state, "%s/%s/%d at %s" % [way, greet, extras, current.id])
					tales = MoonTales.new(state, catalog)
					check(tales.stage(ID).id == current.id, "Resumes where it was")
					var result := {}
					match str(current.id):
						"way": result = tales.advance(ID, way)
						"roots":
							check(tales.resume_beat(ID) == 0, "A conversation starts at its start")
							tales.answer(ID, "greet", greet)
							state = reopened(state, "mid-conversation")
							tales = MoonTales.new(state, catalog)
							var beat := tales.resume_beat(ID)
							check(beat == (2 if greet == "thanks" else 3) and tales.next_beat(ID, beat + 1) == 4, "It picks up at the beat that answer leads to, and only that one")
							result = tales.advance(ID, "")
						"guest": result = tales.advance(ID, "%032x" % 7) if brings else tales.pass_by(ID)
						"treat": result = tales.advance(ID, "clover_biscuit") if shares else tales.pass_by(ID)
						"island":
							check(not tales.pass_by(ID).ok, "A part that is the story cannot be skipped")
							check(not tales.advance(ID, "").ok and tales.stage(ID).id == "island", "nor left without a name")
							result = tales.advance(ID, " Biscuit Rock ")
						"boat": result = tales.advance(ID, "Ladle") if boat else tales.pass_by(ID)
						_: result = tales.advance(ID, "")
					check(result.ok, "%s goes on" % current.id)
					said = result.lines
				tellings += 1
				check(visited.has("ferry") == (way == "water") and visited.has("roots") == (way == "wood") and parts == 6 and visited.size() == 6, "Only the parts of this way")
				state = reopened(state, "the end")
				tales = MoonTales.new(state, catalog)
				var told := "\n".join(said)
				check(told.contains("from Biscuit Rock") and told.contains("by the " + way), "The ending knows the name and the way")
				check(told.contains("is called Ladle") == boat and told.contains("the boat never did") != boat, "and the boat")
				check(told.contains("Wren is asleep") == brings and told.contains("good company") == (brings and way == "water"), "and who came")
				check(told.contains("anybody sang"), "and another tale's answer")
				check(int(state.value.offerings.clover_biscuit) == (0 if shares else 1), "Skipping spends nothing")
				var memory := tales.memory(ID)
				check("You named it Biscuit Rock." in memory.lines and ("You went by the water." in memory.lines) == (way == "water"), "Remembered as told")
				check(memory.keeper.is_empty() != brings, "The Keeper only if they came")
				check(not tales.start(ID).ok and not tales.pass_by(ID).ok and state.value.wander.palettes.count("masquerade") == 1, "Told once, given once")
	print("  %d tellings, closed and reopened after every step" % tellings)

func names_are_bounded() -> void:
	var state := fresh()
	var tales := MoonTales.new(state, catalog)
	tales.record().done[ID] = {"picks": {"way": "water"}, "names": {"island": "Crumb"}}
	var store := MoonSaveStore.new(catalog, SAVE)
	check(store.valid(state.value), "A name is part of a valid save")
	for bad in ["", " Crumb", "Crumb ", "a".repeat(25), "two\nlines", "{friends}", "tab\there", 7, null, ["Crumb"]]:
		state.value.tales.done[ID].names.island = bad
		check(not store.valid(state.value), "Refused as a name: " + JSON.stringify(bad))
	for good in ["Ω", "Señor Crumb-Crumb", "a".repeat(24), "小島", "🌙"]:
		state.value.tales.done[ID].names.island = good
		check(store.valid(state.value), "Welcome as a name: " + good)
	state.value.tales.done[ID].names = {"elsewhere": "Crumb"}
	check(not store.valid(state.value), "Only at a naming part")
	state.value.tales.done[ID].erase("names")
	check(tales.say(ID, ["{name:island}"]) == ["the little island"], "A record from before the naming existed still reads well")

func practice() -> void:
	var state := fresh()
	var tales := MoonTales.new(state, catalog)
	var before := JSON.stringify(state.value)
	check(tales.begin_practice("hex_spell"), "The cauldron is open")
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var lines := {}
	for turn in 300:
		var was := JSON.stringify(tales.selection("hex_spell", "hex_practice_cauldron"))
		tales.surprise_practice("hex_spell", rng)
		if turn < 20: check(JSON.stringify(tales.selection("hex_spell", "hex_practice_cauldron")) != was, "A surprise is always something else")
		var happened := tales.cast_practice("hex_spell")
		if str(happened.line).is_empty(): check(false, "Every spell does something")
		lines[happened.line] = true
	var effects: Array = MoonTales.scene_def("hex_practice_cauldron").effects
	check(tales.seen_effects.hex_spell.size() == effects.size() and effects.size() == 8, "All eight named moments turn up: " + str(tales.seen_effects.hex_spell))
	check(lines.size() == 12, "%d different things happen" % lines.size())
	check(JSON.stringify(state.value) == before, "and none of it costs, gives or saves anything")

func on_screen() -> void:
	root.size = Vector2i(540, 960)
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE + ".ui"
	root.add_child(app)
	await settle()
	app.close_overlay()
	app.state.value.tutorial = 6
	app.state.value.familiars = ["velvet", "hex"]
	app.state.value.tales.done["hex_spell"] = {"picks": {"ingredient": "elixir", "cast": "sung"}}
	var press := func(node_name: String) -> void:
		var button: Button = app.overlay.find_child(node_name, true, false) if is_instance_valid(app.overlay) else null
		if button == null: button = app.content.find_child(node_name, true, false)
		check(button != null and not button.disabled, "There is a working %s button" % node_name)
		if button != null: button.pressed.emit()
		await settle()
	app.show_page("Journal")
	await press.call("TaleBegin_" + ID)
	await press.call("TaleAccept_" + ID)
	await press.call("TaleOnward_" + ID)
	await press.call("TaleOption_%s_wood" % ID)
	await press.call("TaleOnward_" + ID)
	await press.call("TaleBeatNext_" + ID)
	await press.call("TaleAnswer_%s_greet_nothing" % ID)
	check(app.overlay.find_children("TaleLine", "Label", true, false).any(func(label: Label) -> bool: return label.text.contains("back to sleep")), "The beat for that answer, and not the other")
	await press.call("TaleBeatNext_" + ID)
	await press.call("TaleOnward_" + ID)
	await press.call("TalePass_" + ID)
	app.close_overlay()
	app.show_page("Journal", true)
	await settle()
	await press.call("TalePass_" + ID)
	await press.call("TaleOnward_" + ID)
	var field: LineEdit = app.overlay.find_child("TaleNameField", true, false)
	check(field != null and field.max_length == MoonTales.MAX_GIVEN_NAME, "Naming has a short field")
	await press.call("TaleNameDone_" + ID)
	check((app.overlay.find_child("TaleNameRefused", true, false) as Label).visible and app.tales.stage(ID).id == "island", "An empty name is asked about, not accepted")
	await press.call("TaleNameIdea_1")
	check(field.text == "Second Moon", "A suggestion is one tap")
	await press.call("TaleNameDone_" + ID)
	check(app.overlay.find_children("TaleLine", "Label", true, false).any(func(label: Label) -> bool: return label.text == "Second Moon it is."), "and is said back")
	await press.call("TaleOnward_" + ID)
	await press.call("TalePass_" + ID)
	check(app.tales.done(ID) and app.overlay.find_child("TaleReward", true, false) != null, "The tale ends")
	await press.call("DialogAction")
	check(app.journal_view.tab == "memories", "and leads to Memories")
	await press.call("TaleMemory_" + ID)
	check(app.overlay.find_children("*", "Label", true, false).any(func(label: Label) -> bool: return label.text == "You named it Second Moon."), "where the name is")
	app.close_overlay()
	app.tales_view.practise_with("hex_spell")
	await settle()
	await press.call("TaleSceneOption_ingredient_moth_dust")
	await press.call("TaleSceneOption_word_sung")
	var below := func() -> ScrollContainer: return app.overlay.find_children("*", "ScrollContainer", true, false)[0]
	below.call().scroll_vertical = 60
	await press.call("TaleSceneOption_stir_widdershins")
	check(below.call().scroll_vertical == 60, "Choosing does not jump back to the top: %d" % below.call().scroll_vertical)
	await press.call("TaleCastSpell")
	check((app.overlay.find_child("TaleReaction", true, false) as Label).text.contains("constellation") and app.overlay.find_child("TaleSpellsSeen", true, false) != null, "A spell can be cast, and what happened is noted")
	await press.call("TaleSpellSurprise")
	for node in app.overlay.find_children("*", "Button", true, false): check(node.size.y >= 56, "%s is large enough to tap" % node.name)
	app.close_overlay()
	app.audio.stop_all()
	app.queue_free()
	await create_timer(0.4).timeout
	for suffix in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE + ".ui" + suffix))
