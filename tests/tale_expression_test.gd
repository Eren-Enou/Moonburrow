extends SceneTree

# Expressive Familiar Tales: conversations with answers, conditional lines
# (who lives here, what was chosen, how a scene was arranged), arrangement
# scenes, memories and afterwords. Button's "A Place at the Table" is the
# reference. Also: v5 saves from before these features, every expressive
# choice reaching the ending, and nothing given twice.

var checks := 0
var failures := 0
const ID := "button_table"
const SCENE := "button_table_setting"

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func clean(path: String) -> void:
	for suffix in ["", ".bak", ".tmp", ".v4-original", ".keeper-draft", ".animal-draft", ".atelier-draft"]:
		DirAccess.remove_absolute(path + suffix)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	validator_checks()
	conversation_checks()
	condition_checks()
	scene_checks()
	every_choice_checks()
	memory_checks()
	compatibility_checks()
	save_checks()
	await ui_checks()
	print("TALE EXPRESSION: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func world(familiars: Array) -> Dictionary:
	var catalog := MoonCatalog.new()
	var state := MoonState.new()
	state.value.familiars = familiars.duplicate()
	return {"catalog": catalog, "state": state, "tales": MoonTales.new(state, catalog)}

func button() -> Dictionary:
	for item in MoonTales.shared_data().tales:
		if item.id == ID: return item
	return {}

func stage_index(item: Dictionary, stage_id: String) -> int:
	for index in item.stages.size():
		if item.stages[index].id == stage_id: return index
	return -1

# Plays Button's tale to the arrangement, with the room already right.
func to_table(tales: MoonTales, state: MoonState, answer: String = "tea") -> void:
	tales.start(ID)
	tales.answer(ID, "table_for", answer)
	tales.advance(ID)
	state.value.owned_decor = ["patchwork_rug"]
	state.value.placements["rug"] = "patchwork_rug"
	tales.advance(ID)

func finish(tales: MoonTales, state: MoonState, seat: String = "lantern") -> Dictionary:
	tales.advance(ID)
	state.value.offerings["clover_biscuit"] = 1
	tales.advance(ID, "clover_biscuit")
	return tales.advance(ID, seat)

# --- Validation ------------------------------------------------------------

func broken(change: Callable) -> PackedStringArray:
	var w := world([])
	var tales: MoonTales = w.tales
	var copy: Dictionary = MoonTales.shared_data().duplicate(true)
	change.call(copy)
	var saved := MoonTales.shared
	MoonTales.shared = copy
	tales.data = copy
	var errors := tales.validate(w.catalog, MoonWandering.new())
	MoonTales.shared = saved
	return errors

func mentions(errors: PackedStringArray, text: String) -> bool:
	return Array(errors).any(func(line: String) -> bool: return line.contains(text))

func validator_checks() -> void:
	var w := world([])
	var errors: PackedStringArray = (w.tales as MoonTales).validate(w.catalog, MoonWandering.new())
	check(errors.is_empty(), "The shipped tales and scene are valid: " + str(errors))
	var item := button()
	var conv := stage_index(item, "invitation")
	var arr := stage_index(item, "the_table")
	var cases := {
		"unknown scene": [func(d: Dictionary) -> void: d.tales[0].stages[arr].scene = "picnic", "unknown scene"],
		"missing layer art": [func(d: Dictionary) -> void: d.scenes[0].categories[0].options[0].layers[0].art = "res://assets/tales/none.svg", "missing layer art"],
		"a tinted layer without colours": [func(d: Dictionary) -> void: d.scenes[0].categories[0].erase("colors"), "has no colours"],
		"duplicate category ids": [func(d: Dictionary) -> void: d.scenes[0].categories[1].id = "cloth", "category ids must be unique"],
		"a category with one option": [func(d: Dictionary) -> void: d.scenes[0].categories[1].options.resize(1), "at least two options"],
		"an unknown default": [func(d: Dictionary) -> void: d.scenes[0].categories[1]["default"] = "samovar", "unknown default"],
		"a translucent colour": [func(d: Dictionary) -> void: d.scenes[0].categories[0].colors[0].rgba = [1, 1, 1, 0.5], "opaque rgba"],
		"an if with two tests": [func(d: Dictionary) -> void: d.tales[0].ending[2]["if"] = {"home": "hex", "away": "nyx"}, "exactly one of"],
		"an if naming an unknown familiar": [func(d: Dictionary) -> void: d.tales[0].ending[2]["if"] = {"home": "dragon"}, "unknown familiar"],
		"a choice test with an unknown answer": [func(d: Dictionary) -> void: d.tales[0].ending[6]["if"].is = "coffee", "has no option"],
		"a placeholder naming no choice": [func(d: Dictionary) -> void: d.tales[0].ending[0] = "You sit {choice:chairs}.", "names no choice"],
		"a placeholder naming no scene category": [func(d: Dictionary) -> void: d.tales[0].ending[0] = "The {scene:button_table_setting.spoons}.", "names no scene category"],
		"an answer that does not move on": [func(d: Dictionary) -> void: d.tales[0].stages[conv].beats[1].options[0]["advance"] = false, "remove advance"],
		"a question without an id": [func(d: Dictionary) -> void: d.tales[0].stages[conv].beats[1].erase("id"), "a question needs an id"],
		"one choice id used twice": [func(d: Dictionary) -> void: d.tales[0].stages[conv].beats[1].id = "seats", "used twice"],
		"an ending with only conditional lines": [func(d: Dictionary) -> void: d.tales[0].ending = d.tales[0].ending.filter(func(line: Variant) -> bool: return line is Dictionary), "without a condition"],
		"an afterword by an unknown familiar": [func(d: Dictionary) -> void: d.tales[0].afterwards.append({"by": "dragon", "text": "Hello."}), "unknown familiar"],
		"a missing picture": [func(d: Dictionary) -> void: d.tales[0].stages[conv].beats[0]["picture"] = "res://assets/tales/none.png", "missing picture"],
		"an unknown ending scene": [func(d: Dictionary) -> void: d.tales[0].ending_scene = "picnic", "unknown ending_scene"],
		"an unknown line key": [func(d: Dictionary) -> void: d.tales[0].ending[2]["when"] = "now", "unknown line key"],
	}
	for label in cases:
		var found := broken(cases[label][0])
		check(mentions(found, cases[label][1]), "Validation catches %s: %s" % [label, str(found)])

# --- Conversations ---------------------------------------------------------

func conversation_checks() -> void:
	var replies: Array = []
	for answer in ["talking", "tea", "sitting"]:
		var w := world(["button"])
		var tales: MoonTales = w.tales
		tales.start(ID)
		check(tales.resume_beat(ID) == 0, "A new conversation starts at its first beat")
		var said := tales.answer(ID, "table_for", answer)
		check(said.ok and not said.lines.is_empty(), "Answer %s is heard" % answer)
		replies.append(" ".join(said.lines))
		check(tales.resume_beat(ID) == 2, "After an answer, the conversation resumes just after it")
		check(tales.answer(ID, "table_for", "talking").ok and tales.picks_of(ID).table_for == "talking", "An answer may be changed while the conversation lasts; it costs nothing")
		tales.answer(ID, "table_for", answer)
		check(not tales.answer(ID, "table_for", "coffee").ok and tales.picks_of(ID).table_for == answer, "An unknown answer changes nothing")
		check(tales.advance(ID).ok and tales.stage(ID).id == "a_place", "Answer %s moves the tale on" % answer)
		check(not tales.answer(ID, "table_for", "tea").ok, "Once the conversation is over, it cannot be answered again")
	check(replies[0] != replies[1] and replies[1] != replies[2] and replies[0] != replies[2], "Every answer has its own reply")

# --- Conditional lines -------------------------------------------------------

func last_beat(tales: MoonTales) -> String:
	var beats: Array = tales.stage(ID).beats
	return " ".join(tales.say(ID, beats[beats.size() - 1].lines))

func condition_checks() -> void:
	var alone := world(["button"])
	(alone.tales as MoonTales).start(ID)
	var crowd := world(["button", "hex", "cinder", "velvet", "wisp"])
	(crowd.tales as MoonTales).start(ID)
	check(not last_beat(alone.tales).contains("Hex") and not last_beat(alone.tales).contains("Cinder"), "With Button alone, nobody else is mentioned")
	check(last_beat(crowd.tales).contains("Hex") and last_beat(crowd.tales).contains("Cinder"), "Friends who live here appear in the conversation")
	check(last_beat(alone.tales).contains("First, somewhere soft"), "Unconditional lines are always said")
	var tales: MoonTales = crowd.tales
	var state: MoonState = crowd.state
	tales.answer(ID, "table_for", "sitting")
	tales.advance(ID)
	state.value.owned_decor = ["patchwork_rug"]
	state.value.placements["rug"] = "patchwork_rug"
	tales.advance(ID)
	var end := finish(tales, state, "anywhere")
	var text := " ".join(end.lines)
	check(text.contains("Hex arrives late") and text.contains("Velvet drifts in") and text.contains("Cinder is asleep") and text.contains("Wisp turns up"), "Residents make their cameos at the ending")
	check(not text.contains("Morel") and not text.contains("Selene"), "Absent friends never appear")
	check(text.contains("Button discovers that this is allowed") and not text.contains("remembers the spoon"), "The ending remembers the earlier answer, and only that one")
	check(text.contains("You sit right beside Button."), "{choice:seats} names the seat chosen")
	check(text.contains("the plain linen cloth, the moon-glazed tea things and three short candles"), "{scene:…} names the default arrangement when nothing was changed")
	check(tales.others_phrase("button") == "Hex, Cinder, Velvet and Wisp", "{others} names everyone but the tale's familiar")
	var solo := world(["button"])
	to_table(solo.tales, solo.state, "talking")
	var quiet := " ".join(finish(solo.tales, solo.state).lines)
	check(not quiet.contains("Hex") and quiet.contains("remembers the spoon") and quiet.contains("Everyone who matters is here"), "Alone with Button, the ending is still whole")

# --- Arrangement scenes ------------------------------------------------------

func scene_checks() -> void:
	var w := world(["button"])
	var tales: MoonTales = w.tales
	var state: MoonState = w.state
	tales.start(ID)
	check(not tales.arrange(ID, "cloth", "lace").ok, "Nothing can be arranged before the table is reached")
	tales.answer(ID, "table_for", "tea")
	tales.advance(ID)
	state.value.owned_decor = ["patchwork_rug"]
	state.value.placements["rug"] = "patchwork_rug"
	tales.advance(ID)
	check(tales.stage(ID).type == "arrange" and tales.talk_for("button") == ID, "Setting the table is something to do with Button")
	var defaults := tales.selection(ID, SCENE)
	check(defaults == {"cloth": {"option": "linen", "color": "oat"}, "tea": {"option": "moon", "color": ""}, "centre": {"option": "candles", "color": ""}}, "Every category starts with its first option and colour: " + str(defaults))
	var lace := tales.arrange(ID, "cloth", "lace")
	check(lace.ok and str(lace.reaction).contains("lace"), "Choosing an option brings Button's reaction to it")
	var rose := tales.arrange(ID, "cloth", "lace", "rose")
	check(rose.ok and str(rose.reaction).contains("colour"), "Changing a colour brings the colour reaction")
	check(tales.selection(ID, SCENE).cloth == {"option": "lace", "color": "rose"}, "The option keeps its colour")
	check(not tales.arrange(ID, "cloth", "velvet").ok and not tales.arrange(ID, "spoons", "silver").ok and not tales.arrange(ID, "cloth", "lace", "gold").ok, "Unknown options, categories and colours change nothing")
	check(not tales.arrange(ID, "tea", "moon", "rose").ok, "A category without colours takes none")
	tales.arrange(ID, "centre", "moss")
	var layers := tales.scene_layers(ID, SCENE)
	var arts: Array = layers.map(func(layer: Dictionary) -> String: return str(layer.art).get_file())
	check(arts == ["table.svg", "cloth_lace.svg", "tea_moon.svg", "centre_moss.svg"], "The picture draws base, cloth, tea and centrepiece in order: " + str(arts))
	check((layers[1].tint as Color).is_equal_approx(Color(0.9, 0.66, 0.72)) and layers[2].tint == Color.WHITE and layers[0].tint == Color.WHITE, "Only the tinted layer takes the chosen colour")
	var lines := tales.advance(ID)
	check(lines.ok and " ".join(lines.lines).contains("lace edge"), "Leaving the table, Button notices the lace")
	check(tales.record().active[ID].scenes[SCENE].centre.option == "moss", "The arrangement is kept when the tale moves on")
	check(not tales.arrange(ID, "cloth", "linen").ok, "Once the table is set, it stays as it is")
	var end := finish(tales, state)
	check(" ".join(end.lines).contains("lace-edged cloth") and " ".join(end.lines).contains("a bowl of glowing moss"), "The ending describes the table as arranged")
	check(tales.record().done[ID].scenes[SCENE].cloth == {"option": "lace", "color": "rose"}, "The finished record keeps the arrangement")

# Every expressive choice reaches the same ending and the same reward.
func every_choice_checks() -> void:
	var item := button()
	var arrange_options: Array = []
	for category in MoonTales.scene_def(SCENE).categories:
		for option in category.options: arrange_options.append([category.id, option.id])
	var answers: Array = MoonTales.choice_entry(item, "table_for").options.map(func(option: Dictionary) -> String: return option.id)
	var seats: Array = MoonTales.choice_entry(item, "seats").options.map(func(option: Dictionary) -> String: return option.id)
	var all_finish := true
	var same_rewards := true
	var endings := {}
	for index in maxi(maxi(answers.size(), seats.size()), arrange_options.size()):
		var w := world(["button"])
		var tales: MoonTales = w.tales
		var state: MoonState = w.state
		to_table(tales, state, answers[index % answers.size()])
		var part: Array = arrange_options[index % arrange_options.size()]
		tales.arrange(ID, part[0], part[1])
		var end := finish(tales, state, seats[index % seats.size()])
		if not (end.get("finished", false) and tales.done(ID)): all_finish = false
		if not ("button_supper" in state.value.wander.notes and MoonSanctuary.new(state).available("supper_lamps")): same_rewards = false
		endings[" ".join(end.lines)] = true
	check(all_finish, "Every answer, seat and table choice reaches the ending")
	check(same_rewards, "Every path earns the same story and light; nothing is exclusive")
	check(endings.size() > 3, "Different choices make different endings (%d distinct)" % endings.size())
	# Every option's word read in every line that uses it, with everyone home
	# (found on the phone: "move the a jar of wildflowers").
	var everyone: Array = MoonCatalog.new().section("familiars").map(func(familiar: Dictionary) -> String: return familiar.id)
	var clumsy: Array = []
	for index in arrange_options.size():
		var w := world(everyone)
		var tales: MoonTales = w.tales
		to_table(tales, w.state, answers[index % answers.size()])
		var part: Array = arrange_options[index]
		tales.arrange(ID, part[0], part[1])
		var said: Array = finish(tales, w.state, seats[index % seats.size()]).lines
		var memory := tales.memory(ID)
		said.append_array(memory.lines)
		said.append_array(memory.ending)
		for familiar_id in everyone: said.append_array(tales.afterwords(familiar_id))
		for line in said:
			var lower := str(line).to_lower()
			for slip in ["the a ", "the an ", "the the ", "a a ", "a the ", "  ", "{", "}"]:
				if lower.contains(slip): clumsy.append(line)
	check(clumsy.is_empty(), "Every option reads naturally in every line that names it: " + str(clumsy.slice(0, 2)))

# --- Memories and afterwords -------------------------------------------------

func memory_checks() -> void:
	var w := world(["button", "hex"])
	var tales: MoonTales = w.tales
	var state: MoonState = w.state
	check(tales.memory(ID).is_empty() and tales.afterwords("button").is_empty(), "No memory or afterword before the tale ends")
	to_table(tales, state, "sitting")
	tales.arrange(ID, "tea", "thimbles")
	finish(tales, state, "window")
	var before := JSON.stringify(state.value)
	var memory := tales.memory(ID)
	check(memory.scene == SCENE and Array(memory.lines).any(func(line: String) -> bool: return line.contains("learned how")), "The memory keeps the scene and the answer given")
	check(Array(memory.ending).any(func(line: String) -> bool: return line.contains("thimble-sized")), "The remembered ending describes the arranged table")
	check(JSON.stringify(state.value) == before, "Remembering changes nothing and gives nothing")
	var button_lines := tales.afterwords("button")
	check(button_lines.size() == 3 and Array(button_lines).any(func(line: String) -> bool: return line.contains("on purpose")) and not Array(button_lines).any(func(line: String) -> bool: return line.contains("Next time")), "Button's afterwords follow the answer given")
	check(not Array(button_lines).any(func(line: String) -> bool: return line.contains("{")) and Array(button_lines).any(func(line: String) -> bool: return line.contains("glowing moss") or line.contains("candles")), "Afterwords have their placeholders filled from the arrangement")
	check(tales.afterwords("hex").size() == 1 and tales.afterwords("velvet").is_empty(), "A friend's afterword comes only from a friend who lives here")

# --- v5 saves from before these features -------------------------------------

func compatibility_checks() -> void:
	var w := world(["button", "hex"])
	var tales: MoonTales = w.tales
	var state: MoonState = w.state
	var old_active := {"active": {ID: {"stage": "on_the_table", "picks": {}}}, "done": {}}
	var old_done := {"active": {}, "done": {ID: {"picks": {"seats": "lantern"}}}}
	check(tales.valid_record(old_active) and tales.valid_record(old_done), "Playtest 24 records (no answers, no scenes) stay valid")
	state.value.tales = old_active
	state.value.offerings["dreamcap_tea"] = 1
	check(tales.advance(ID, "dreamcap_tea").ok and tales.stage(ID).id == "seats", "A tale begun before the new parts carries on where it was")
	var end := tales.advance(ID, "lantern")
	check(end.finished and " ".join(end.lines).contains("plain linen") and not " ".join(end.lines).contains("Button discovers"), "Its ending uses the default table and skips lines about answers never given")
	check(tales.record().done[ID].scenes[SCENE].cloth.option == "linen", "Its memory keeps the default table")
	state.value.tales = old_done
	check(not tales.memory(ID).is_empty() and tales.memory(ID).scene == SCENE, "A tale finished before scenes existed can still be remembered")
	var bad := {
		"an unknown scene": {"picnic": {}},
		"an unknown category": {SCENE: {"spoons": {"option": "silver", "color": ""}}},
		"an unknown option": {SCENE: {"cloth": {"option": "velvet", "color": "oat"}}},
		"an unknown colour": {SCENE: {"cloth": {"option": "lace", "color": "gold"}}},
		"a colour where none exist": {SCENE: {"tea": {"option": "moon", "color": "oat"}}},
		"a missing colour key": {SCENE: {"cloth": {"option": "lace"}}},
		"an extra key": {SCENE: {"cloth": {"option": "lace", "color": "oat", "size": 2}}},
		"not an object": [],
	}
	for label in bad:
		check(not tales.valid_record({"active": {}, "done": {ID: {"picks": {}, "scenes": bad[label]}}}), "A saved arrangement with %s is refused" % label)
	check(not tales.valid_record({"active": {}, "done": {ID: {"picks": {"table_for": "coffee"}}}}), "An unknown answer is refused")
	check(not tales.valid_record({"active": {}, "done": {ID: {"picks": {}, "memory": true}}}), "Unknown record keys are refused")
	check(tales.valid_record({"active": {ID: {"stage": "the_table", "picks": {"table_for": "tea"}, "scenes": {SCENE: {"cloth": {"option": "gingham", "color": "moss"}}}}}, "done": {}}), "A partly arranged table is valid")

func save_checks() -> void:
	var catalog := MoonCatalog.new()
	var path := "user://test-tale-expression.json"
	clean(path)
	var store := MoonSaveStore.new(catalog, path)
	var state := store.load_state()
	state.value.familiars = ["button"]
	var tales := MoonTales.new(state, catalog)
	to_table(tales, state, "talking")
	tales.arrange(ID, "cloth", "gingham", "midnight")
	check(store.save(state), "A tale mid-arrangement saves")
	var loaded := MoonSaveStore.new(catalog, path).load_state()
	var again := MoonTales.new(loaded, catalog)
	check(again.stage(ID).id == "the_table" and again.selection(ID, SCENE).cloth == {"option": "gingham", "color": "midnight"} and again.picks_of(ID).table_for == "talking", "Leaving and coming back keeps the answer and the arrangement")
	clean(path)

# --- On screen ---------------------------------------------------------------

func settle() -> void:
	for frame in 4:
		await process_frame

func press(app: Control, node_name: String) -> bool:
	var target: Node = app.overlay.find_child(node_name, true, false) if is_instance_valid(app.overlay) else null
	if target == null: target = app.content.find_child(node_name, true, false)
	if not target is Button or target.disabled: return false
	target.pressed.emit()
	return true

func overlay_text(app: Control) -> String:
	if not is_instance_valid(app.overlay): return ""
	return " ".join(app.overlay.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text))

func ui_checks() -> void:
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.save_path = "user://test-tale-expression-ui.json"
	clean(app.save_path)
	root.add_child(app)
	await settle()
	app.close_overlay()
	app.state.value.settings.reduced_motion = true
	for key in ["music", "ambience", "sfx"]: app.state.value.settings[key] = 0.0
	app.audio.apply_settings(app.state.value.settings)
	app.audio.stop_all()
	app.state.value.tutorial = 6
	app.state.value.familiars = ["button", "hex"]
	app.state.value.wander.notes.append("button_cushions")
	app.store.save(app.state)
	app.show_page("Home", true)
	await settle()
	app.interact("button", Control.new())
	await settle()
	check(press(app, "TaleAccept_" + ID), "Tapping Button offers the tale, with Button alone at the table")
	await settle()
	check(press(app, "TaleOnward_" + ID), "The beginning can carry straight on into the conversation")
	await settle()
	check(app.overlay.find_child("TaleBeatNext_" + ID, true, false) != null, "Carrying on opens Button's conversation")
	app.close_overlay()
	app.show_page("Journal", true)
	await settle()
	check(press(app, "TaleTalk_" + ID), "The journal card opens Button's conversation")
	await settle()
	check(press(app, "TaleBeatNext_" + ID), "A beat of lines carries on")
	await settle()
	check(app.overlay.find_child("TaleAsk", true, false) != null, "Button asks the question")
	check(press(app, "TaleAnswer_%s_table_for_sitting" % ID), "An answer is a button")
	await settle()
	check(overlay_text(app).contains("alarming one") and overlay_text(app).contains("Hex is already asking"), "The reply shows, and Hex appears because Hex lives here")
	# Leave mid-conversation, and come back.
	app.close_overlay()
	app.interact("button", Control.new())
	await settle()
	check(app.overlay.find_child("TaleAsk", true, false) == null and overlay_text(app).contains("First, somewhere soft"), "Coming back, the conversation resumes after the answer, without asking again")
	check(press(app, "TaleBeatNext_" + ID), "Finish the conversation")
	await settle()
	check(app.tales.stage(ID).id == "a_place" and overlay_text(app).contains("Make a place to sit together"), "The next step is named")
	app.close_overlay()
	app.state.value.owned_decor = ["patchwork_rug"]
	app.state.value.placements["rug"] = "patchwork_rug"
	app.show_page("Journal", true)
	await settle()
	check(press(app, "TaleContinue_" + ID), "The room is ready")
	await settle()
	app.close_overlay()
	app.show_page("Journal", true)
	await settle()
	check(app.content.find_child("TaleScene_" + SCENE, true, false) != null, "The journal card shows the table as it stands")
	check(press(app, "TaleArrange_" + ID), "Open the table")
	await settle()
	var picture: Control = app.overlay.find_child("TaleScene_" + SCENE, true, false)
	check(picture != null and picture.get_child_count() == 4, "The arrangement shows the table in four layers")
	check(press(app, "TaleSceneOption_cloth_gingham"), "Choose gingham")
	await settle()
	var reaction: Label = app.overlay.find_child("TaleReaction", true, false)
	check(reaction != null and reaction.text.contains("squares"), "Button reacts to the gingham")
	check(press(app, "TaleSceneColour_cloth_moss"), "Choose a moss cloth")
	await settle()
	picture = app.overlay.find_child("TaleScene_" + SCENE, true, false)
	var cloth: Control = picture.get_children().filter(func(layer: Control) -> bool: return str(layer.get_meta("art", "")).ends_with("cloth_gingham.svg")).front()
	check(cloth != null and cloth.modulate.is_equal_approx(Color(0.62, 0.74, 0.56)), "The picture redraws with the moss gingham")
	check((app.overlay.find_child("TaleSceneOption_cloth_gingham", true, false) as Button).text.begins_with("✓"), "The chosen option is marked")
	var saved := MoonTales.new(MoonSaveStore.new(app.catalog, app.save_path).load_state(), app.catalog)
	check(saved.selection(ID, SCENE).cloth == {"option": "gingham", "color": "moss"}, "Each choice is saved as it is made")
	app.close_overlay()
	app.interact("button", Control.new())
	await settle()
	check((app.overlay.find_child("TaleSceneOption_cloth_gingham", true, false) as Button).text.begins_with("✓"), "Leaving and coming back, the table is as it was left")
	check(press(app, "TaleArrangeDone_" + ID), "That's it")
	await settle()
	app.close_overlay()
	app.state.value.offerings["clover_biscuit"] = 1
	app.show_page("Journal", true)
	await settle()
	check(press(app, "TaleGive_%s_clover_biscuit" % ID), "Give the biscuit")
	await settle()
	app.close_overlay()
	app.interact("button", Control.new())
	await settle()
	check(press(app, "TaleOption_%s_lantern" % ID), "Sit by the lantern")
	await settle()
	check(app.overlay.find_child("TaleScene_" + SCENE, true, false) != null and overlay_text(app).contains("gingham") and overlay_text(app).contains("Hex arrives late"), "The ending shows the table as set, with Hex's cameo")
	app.close_overlay()
	app.show_page("Journal", true)
	await settle()
	check(press(app, "TaleMemory_" + ID), "A finished tale can be remembered")
	await settle()
	check(app.overlay.find_child("TaleScene_" + SCENE, true, false) != null and overlay_text(app).contains("learned how"), "The memory shows the table and the answer given")
	var notes: int = app.state.value.wander.notes.size()
	app.close_overlay()
	# Afterwords: now and then, never instead of everything else.
	var heard: Array = []
	for tap in 6:
		app.interact("button", Control.new())
		heard.append(str(app.toast.text))
	check(heard.any(func(text: String) -> bool: return text.contains("table") or text.contains("Next time") or text.contains("on purpose")), "Button mentions the gathering now and then: " + str(heard))
	check(heard.filter(func(text: String) -> bool: return text.contains("sit at the table again") or text.contains("just as you left it") or text.contains("on purpose")).size() < 6, "Not every tap is about the tale")
	check(app.state.value.wander.notes.size() == notes, "Remembering and afterwords give nothing")
	app.audio.stop_all()
	app.queue_free()
	await settle()
	clean("user://test-tale-expression-ui.json")
