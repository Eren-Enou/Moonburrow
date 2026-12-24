extends SceneTree

# Velvet: An Occasion of Our Own (docs/tales/VELVET_AN_OCCASION_OF_OUR_OWN.md).
# The document's words; every mask (3 shapes x 6 fabrics x 4 ornaments) and
# every answer reaching the same ending; the preview drawing exactly what was
# chosen; Velvet remarking only now and then; leaving at every moment and
# coming back; the mask kept as it was through saving and reopening; nothing
# given twice; saves from the masquerade as it was first told; and Velvet's
# lines afterwards. It cannot say whether any of it is a pleasure: only a
# person can.

const SAVE := "user://velvet-occasion.json"
const DOCUMENT := "res://docs/tales/VELVET_AN_OCCASION_OF_OUR_OWN.md"
const PASS := "res://docs/tales/DIALOGUE_PASS_2.patch.json"
const ID := "velvet_masquerade"
const SCENE := "velvet_mask"
const SHAPES := ["moth", "rose", "crescent"]
const FABRICS := ["mulberry", "dusty_rose", "midnight_blue", "sage", "ivory", "charcoal"]
const ORNAMENTS := ["pearl", "amethyst", "rose", "none"]
const KEEPER := "0123456789abcdef0123456789abcdef"
var checks := 0
var failures := 0
var catalog := MoonCatalog.new()
var app: Control

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func clean(path: String) -> void:
	for file in DirAccess.get_files_at("user://"):
		if file.begins_with(path.get_file()): DirAccess.remove_absolute(ProjectSettings.globalize_path("user://" + file))

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	the_documents_words()
	mistakes_caught()
	offered()
	every_mask()
	every_answer()
	independent_and_accurate()
	now_and_then()
	interrupted()
	kept_through_saving()
	given_once()
	older_saves()
	damaged_records()
	older_files()
	afterwards()
	a_new_look()
	await on_the_phone()
	await every_moment_interrupted()
	await older_players()
	print("VELVET, AN OCCASION OF OUR OWN: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)

func fresh(home: Array = ["velvet"]) -> MoonTales:
	var state := MoonState.new()
	state.value.tutorial = 6
	state.value.familiars = home.duplicate()
	return MoonTales.new(state, catalog)

func sound(tales: MoonTales) -> bool:
	return tales.valid_record(JSON.parse_string(JSON.stringify(tales.record())), func(appearance: Variant) -> bool: return appearance is Dictionary)

# Through a conversation, answering `answers` or else the first answer.
func talk(tales: MoonTales, answers: Dictionary = {}) -> Dictionary:
	var said: Array = []
	for beat in tales.stage(ID).beats:
		said.append_array(tales.say(ID, beat.get("lines", [])))
		if not beat.has("options"): continue
		var result := tales.answer(ID, beat.id, str(answers.get(beat.id, beat.options[0].id)))
		check(result.ok, "%s can be answered: %s" % [beat.id, result.get("message", "")])
		said.append_array(result.get("lines", []))
	var onward := tales.advance(ID)
	check(onward.ok, "On from a conversation: " + str(onward.get("message", "")))
	return onward.merged({"said": said})

func make(tales: MoonTales, shape: String, fabric: String, ornament: String) -> void:
	check(tales.arrange(ID, "silhouette", shape, fabric).ok, "The %s mask in %s" % [shape, fabric])
	check(tales.arrange(ID, "ornament", ornament).ok, "Finished with " + ornament)

# The whole story, with one mask and one set of answers.
func tell(tales: MoonTales, mask: Array, answers: Dictionary = {}) -> Dictionary:
	check(tales.start(ID).ok, "Velvet's tale begins")
	talk(tales, answers)
	check(tales.stage(ID).id == "possibilities", "Then the worktable")
	make(tales, mask[0], mask[1], mask[2])
	check(tales.advance(ID).ok, "Finished whenever the Keeper is satisfied")
	talk(tales, answers)
	return talk(tales, answers)

func plain(text: String) -> String:
	for mark in [["“", "\""], ["”", "\""], ["’", "'"], ["\r", ""], ["\n", " "], ["*", ""]]: text = text.replace(mark[0], mark[1])
	return text

# --- The document's words ---------------------------------------------------------

# The developer's second dialogue pass (December 23) replaced some of the
# document's lines; its replacements are the developer's words too.
func approved_pass() -> Array:
	var words: Array = []
	for op in JSON.parse_string(FileAccess.get_file_as_string(PASS)):
		if op.op == "replace": words.append(plain(str(op.value)))
	return words

func the_documents_words() -> void:
	var document := plain(FileAccess.get_file_as_string(DOCUMENT))
	check(document.length() > 8000 and document.contains("Narrative production candidate"), "The developer's document is in the repository")
	var passed := approved_pass()
	check(passed.size() == 107, "The approved second pass is in the repository")
	var tale := MoonTales.find(ID)
	var scene := MoonTales.scene_def(SCENE)
	var lines: Array = [tale.name, tale.offer, tale.accept, tale.decline]
	lines.append_array(tale.opening + tale.ending + tale.afterwards)
	for stage in tale.stages:
		lines.append_array(MoonTales.as_lines(stage.get("prompt", [])))
		if stage.has("done"): lines.append(stage.done)
		for beat in stage.get("beats", []):
			lines.append_array(beat.get("lines", []))
			for key in ["ask", "next"]:
				if beat.has(key): lines.append(beat[key])
			for option in beat.get("options", []):
				lines.append(option.text)
				lines.append_array(MoonTales.as_lines(option.reply))
	for category in scene.categories:
		if category.has("color_reaction"): lines.append(category.color_reaction)
		for option in category.options:
			lines.append(option.name)
			if option.has("reaction"): lines.append(option.reaction)
		for colour in category.get("colors", []): lines.append(colour.name)
	lines.append(scene.categories[1].name)
	lines.append(scene.occasional.changed_mind)
	for later in scene.occasional.later: lines.append(later.line)
	var household: Dictionary = MoonHousehold.shared_data()
	for line in household.everyday.velvet:
		if line is Dictionary: lines.append(line.text)
	lines.append_array(household.looks.velvet.changed + [household.looks.velvet.again])
	for line in lines:
		check(document.contains(plain(str(line))) or passed.has(plain(str(line))), "As the document has it: " + str(line).left(80))
	check(tale.stages.map(func(stage: Dictionary) -> String: return stage.type) == ["conversation", "arrange", "conversation", "conversation"], "Four acts: a conversation, the maskmaking, the mirror, the masquerade")
	check(tale.requires == [{"kind": "familiar", "id": "velvet"}], "Welcoming Velvet is all it waits for")
	check(tale.reward == {"palette": "masquerade", "look": "masquerade", "note": "velvet_masquerade"}, "The keepsakes are the ones it always gave")
	check(tale.ending.back() == "Two guests. One mask.", "The closing caption is the last line, on the card too")
	check(not tale.stages.any(func(stage: Dictionary) -> bool: return stage.type in ["gather", "give", "keeper", "name"]), "Nothing is fetched, brewed, given or required")
	check(scene.categories.size() == 2 and scene.categories[0].options.size() == 3 and scene.categories[0].colors.size() == 6 and scene.categories[1].options.size() == 4, "Three shapes, six fabrics, four ornaments")
	# The prepared art: each shape painted in every fabric (gold embroidery kept
	# as painted, so nothing is tinted), placed on the table over its own shadow.
	var fabrics: Array = scene.categories[0].colors.map(func(entry: Dictionary) -> String: return entry.id)
	check(scene.canvas == [1280.0, 720.0] and scene.base == [{"art": "res://assets/tales/velvet_mask/worktable.png", "order": 0.0}], "The painted worktable, 1280 by 720")
	check(scene.categories[0].options.all(func(option: Dictionary) -> bool: return option.layers.size() == 2 and option.layers[0] == {"art": "res://assets/tales/velvet_mask/shadow_%s.png" % option.id, "order": 10.0} and option.layers[1].at == [320.0, 240.0] and option.layers[1].order == 20 and option.layers[1].by_color.keys() == fabrics and not option.layers.any(func(layer: Dictionary) -> bool: return layer.has("tint"))), "Each shape: its contact shadow, then the mask painted in each of the six fabrics, at one place")
	check(scene.categories[1].options.filter(func(option: Dictionary) -> bool: return not option.get("bare", false)).all(func(option: Dictionary) -> bool: return option.layers.size() == 2 and option.layers[0].order == 29 and option.layers[1].at == [560.0, 312.0] and option.layers[1].order == 30), "Each ornament: its own shadow, then the ornament on the one point every mask shares")
	check(scene.categories[1].options.filter(func(option: Dictionary) -> bool: return option.get("bare", false)).map(func(option: Dictionary) -> String: return option.id) == ["none"], "No ornament draws nothing, on purpose")

# What the new fields refuse, so a slip in writing them is caught before play.
func mistakes_caught() -> void:
	var tales := fresh([])
	check(tales.validate(catalog, MoonWandering.new()).is_empty(), "The tales as shipped are sound: " + str(tales.validate(catalog, MoonWandering.new())))
	var cases := {
		"unless must be discoveries or scenes": func(tale: Dictionary, scene: Dictionary) -> void: tale.editions[0].unless = "names",
		"unless scenes needs an ending_scene": func(tale: Dictionary, scene: Dictionary) -> void: tale.erase("ending_scene"),
		"is bare (true) only when it has no layers": func(tale: Dictionary, scene: Dictionary) -> void: scene.categories[1].options[0]["bare"] = true,
		"option none draws nothing": func(tale: Dictionary, scene: Dictionary) -> void: scene.categories[1].options[3].erase("bare"),
		"needs at least one option that draws something": func(tale: Dictionary, scene: Dictionary) -> void:
			for option in scene.categories[1].options:
				option.layers = []
				option["bare"] = true,
		"colors_name is the heading": func(tale: Dictionary, scene: Dictionary) -> void: scene.categories[1]["colors_name"] = "Shine",
		"unknown occasional key": func(tale: Dictionary, scene: Dictionary) -> void: scene.occasional["always"] = "x",
		"each later remark is": func(tale: Dictionary, scene: Dictionary) -> void: scene.occasional.later[0].after = 0,
		"next is the words on its button": func(tale: Dictionary, scene: Dictionary) -> void: tale.stages[0].beats[2].next = " ",
		"next is shown as written": func(tale: Dictionary, scene: Dictionary) -> void: tale.stages[0].beats[2].next = "Make {friends} something",
		"scene must name a scene this tale arranges": func(tale: Dictionary, scene: Dictionary) -> void: tale.stages[2].beats[0].scene = "button_table_setting",
		"decline is shown as written": func(tale: Dictionary, scene: Dictionary) -> void: tale.decline = "Later, {friends}",
		"done is the words for finishing an arrangement": func(tale: Dictionary, scene: Dictionary) -> void: tale.stages[0]["done"] = "Finished",
		"has no colours": func(tale: Dictionary, scene: Dictionary) -> void: tale.memory[0] = "A {scene:velvet_mask.ornament.color} ornament.",
		"only a scene's part has a colour": func(tale: Dictionary, scene: Dictionary) -> void: tale.memory[0] = "You said {keeper:guest.name.color}.",
	}
	for expected_error in cases:
		var broken: Dictionary = MoonTales.shared_data().duplicate(true)
		var tale: Dictionary = broken.tales.filter(func(entry: Dictionary) -> bool: return entry.id == ID)[0]
		var scene: Dictionary = broken.scenes.filter(func(entry: Dictionary) -> bool: return entry.id == SCENE)[0]
		cases[expected_error].call(tale, scene)
		var checker := fresh([])
		checker.data = broken
		var errors := " ".join(checker.validate(catalog, MoonWandering.new()))
		check(errors.contains(expected_error), "Caught: %s (%s)" % [expected_error, errors.left(160)])

func offered() -> void:
	var tales := fresh([])
	check(tales.status(ID) == "waiting", "Not before Velvet comes home")
	tales.state.value.familiars = ["velvet"]
	check(tales.status(ID) == "available" and tales.talk_for("velvet") == ID, "Offered once Velvet lives here, by Velvet alone")
	check(tales.tale(ID).name == "An Occasion of Our Own", "Anyone new hears the new story")

# --- Every mask, every answer --------------------------------------------------------

func every_mask() -> void:
	var told := 0
	for shape in SHAPES:
		for fabric in FABRICS:
			for ornament in ORNAMENTS:
				var tales := fresh()
				var end := tell(tales, [shape, fabric, ornament])
				if not end.get("finished", false): continue
				told += 1
				var kept: Dictionary = tales.record().done[ID].scenes[SCENE]
				check(kept == {"silhouette": {"option": shape, "color": fabric}, "ornament": {"option": ornament, "color": ""}}, "Kept as made: " + str(kept))
				check(sound(tales), "A sound record: %s %s %s" % [shape, fabric, ornament])
				var memory := tales.memory(ID)
				var colour: String = MoonTales.scene_color(MoonTales.scene_category(MoonTales.scene_def(SCENE), "silhouette"), fabric).name
				check(memory.scene == SCENE and memory.lines[0].contains(shape) and memory.lines[0].contains(colour.to_lower()), "The memory names it: " + str(memory.lines[0]))
				check(end.lines.has("Two guests. One mask."), "The same ending")
	check(told == 72, "All 72 masks reach the end: %d" % told)

func every_answer() -> void:
	var replies := {}
	for first in ["meant_for_us", "what_one_does", "no_invitation"]:
		for mirror in ["something_different", "would_wear", "enjoyed_making"]:
			for last in ["do_this_again", "made_together", "lovely_occasion"]:
				var tales := fresh()
				var end := tell(tales, ["moth", "mulberry", "none"], {"meant_for": first, "mirror": mirror, "another_time": last})
				check(end.get("finished", false) and sound(tales), "Answered %s, %s, %s: the same end" % [first, mirror, last])
				check(tales.state.value.wander.palettes.count("masquerade") == 1 and tales.state.value.wander.notes.count(ID) == 1, "And the same keepsakes")
				replies[first + mirror + last] = tales.memory(ID).lines.size()
	check(replies.size() == 27 and replies.values().all(func(count: int) -> bool: return count == 4), "Every one remembered: the mask and three answers")

# --- The preview -------------------------------------------------------------------

func drawn(tales: MoonTales) -> Array:
	return tales.scene_layers(ID, SCENE).map(func(layer: Dictionary) -> String: return "%s|%s%s" % [str(layer.art).get_file(), layer.tint.to_html(false), ("@%d,%d" % [layer.at.x, layer.at.y]) if layer.has("at") else ""])

# What should be drawn, in order. `placed` adds where each placed piece sits.
func expected(shape: String, fabric: String, ornament: String, placed: bool = true) -> Array:
	var result := ["worktable.png|ffffff", "shadow_%s.png|ffffff" % shape, "mask_%s_%s.png|ffffff%s" % [shape, fabric, "@320,240" if placed else ""]]
	if ornament != "none": result.append_array(["shadow_%s.png|ffffff" % {"pearl": "pearl", "amethyst": "amethyst", "rose": "rose_ornament"}[ornament], "ornament_%s.png|ffffff%s" % [ornament, "@560,312" if placed else ""]])
	return result

func at_the_table() -> MoonTales:
	var tales := fresh()
	tales.start(ID)
	talk(tales)
	return tales

func independent_and_accurate() -> void:
	var tales := at_the_table()
	check(drawn(tales) == expected("moth", "mulberry", "none"), "It begins as a plain moth mask in mulberry: " + str(drawn(tales)))
	tales.arrange(ID, "ornament", "pearl")
	tales.arrange(ID, "silhouette", "crescent")
	check(drawn(tales) == expected("crescent", "mulberry", "pearl"), "A new shape keeps the fabric and the pearl")
	tales.arrange(ID, "silhouette", "crescent", "sage")
	check(drawn(tales) == expected("crescent", "sage", "pearl"), "A new fabric keeps the shape and the pearl")
	tales.arrange(ID, "ornament", "rose")
	check(drawn(tales) == expected("crescent", "sage", "rose"), "A new ornament keeps the shape and the fabric")
	tales.arrange(ID, "ornament", "none")
	check(drawn(tales) == expected("crescent", "sage", "none"), "And it can be taken off again")
	check(tales.record().active[ID].scenes[SCENE] == {"silhouette": {"option": "crescent", "color": "sage"}, "ornament": {"option": "none", "color": ""}}, "Each change is in the record at once")
	check(not tales.arrange(ID, "silhouette", "stars").ok and not tales.arrange(ID, "silhouette", "moth", "gold").ok and not tales.arrange(ID, "ornament", "pearl", "sage").ok, "Only the offered choices")
	check(drawn(tales) == expected("crescent", "sage", "none"), "A refused choice changes nothing")
	# Every ornament sits on every shape: the same layer, on the same point.
	for shape in SHAPES:
		for ornament in ["pearl", "amethyst", "rose"]:
			tales.arrange(ID, "silhouette", shape)
			tales.arrange(ID, "ornament", ornament)
			check(drawn(tales).back() == "ornament_%s.png|ffffff@560,312" % ornament and drawn(tales)[2] == "mask_%s_sage.png|ffffff@320,240" % shape, "%s on the %s mask" % [ornament, shape])

# --- Velvet now and then --------------------------------------------------------------

func now_and_then() -> void:
	var tales := at_the_table()
	var said: Array = []
	var choices := [["silhouette", "rose", ""], ["silhouette", "rose", "sage"], ["ornament", "pearl", ""], ["ornament", "amethyst", ""],
		["silhouette", "crescent", ""], ["ornament", "none", ""], ["silhouette", "rose", ""], ["silhouette", "moth", "ivory"],
		["ornament", "rose", ""], ["silhouette", "moth", "charcoal"], ["ornament", "pearl", ""], ["silhouette", "crescent", ""],
		["silhouette", "moth", ""], ["ornament", "none", ""]]
	for choice in choices:
		var result := tales.arrange(ID, choice[0], choice[1], choice[2])
		check(result.ok, "Chosen: " + str(choice))
		said.append(str(result.reaction))
	var spoken: Array = said.filter(func(line: String) -> bool: return not line.is_empty())
	for at in said.size() - 1:
		check(said[at].is_empty() or said[at + 1].is_empty(), "Never a remark after every choice (%d)" % at)
	for line in spoken: check(spoken.count(line) == 1, "Each remark once: " + line)
	check(spoken.size() >= 4 and spoken.size() <= choices.size() / 2, "Now and then: %d of %d" % [spoken.size(), choices.size()])
	check(said[0].contains("beautifully understated or entirely excessive"), "The rose, on first sight")
	check(spoken.has("“Oh, you've changed your mind. Good. That's what all these things are here for.”"), "Going back to an earlier idea is welcome")
	check(spoken.has("“I keep thinking I’ve settled on a favourite.”") and spoken.has("“The first thing I made today looked entirely different. I couldn't tell you where that idea went.”"), "And carrying on is too: " + str(spoken))
	var document := plain(FileAccess.get_file_as_string(DOCUMENT))
	var passed := approved_pass()
	for line in spoken: check(document.contains(plain(line)) or passed.has(plain(line)), "Only the document's words")
	# Taking an ornament off, and a first colour: their own lines.
	var other := at_the_table()
	other.arrange(ID, "ornament", "pearl")
	other.arrange(ID, "silhouette", "moth", "ivory")
	check(str(other.arrange(ID, "ornament", "none").reaction) == "“Sometimes the shape says quite enough.”", "Removing the ornament")
	var colour := at_the_table()
	check(str(colour.arrange(ID, "silhouette", "moth", "sage").reaction) == "“Quite a different feeling now, isn't it?”", "Another colour")
	# Button's table still answers every choice: the pacing is Velvet's scene's.
	check(not MoonTales.scene_def("button_table_setting").has("occasional"), "Other scenes are as they were")

# --- Leaving and coming back ---------------------------------------------------------

func interrupted() -> void:
	var tales := at_the_table()
	make(tales, "rose", "midnight_blue", "amethyst")
	var record: Dictionary = JSON.parse_string(JSON.stringify(tales.record()))
	var again := fresh()
	again.state.value.tales = record
	check(sound(again) and again.stage(ID).id == "possibilities", "Left at the worktable, it is still there")
	check(drawn(again) == expected("rose", "midnight_blue", "amethyst"), "With the mask as it was left")
	check(again.advance(ID).ok and again.stage(ID).id == "the_mirror", "And can be finished from there")
	check(again.record().active[ID].scenes[SCENE].silhouette.option == "rose", "Kept on the way")
	# Half-way through a conversation: after the last answer given.
	var talking := fresh()
	talking.start(ID)
	talking.answer(ID, "meant_for", "no_invitation")
	check(talking.resume_beat(ID) == 2, "Picks up after the answer")

func kept_through_saving() -> void:
	clean(SAVE)
	var store := MoonSaveStore.new(catalog, SAVE)
	var state := store.load_state()
	state.value.tutorial = 6
	state.value.familiars = ["velvet"]
	var tales := MoonTales.new(state, catalog)
	tell(tales, ["crescent", "ivory", "rose"])
	var layers := drawn(tales)
	check(store.save(state), "Saved")
	var reopened := MoonTales.new(MoonSaveStore.new(catalog, SAVE).load_state(), catalog)
	check(reopened.done(ID) and drawn(reopened) == layers and layers == expected("crescent", "ivory", "rose"), "Reopened, the mask is drawn exactly as it was")
	check(reopened.memory(ID) == tales.memory(ID), "And remembered in the same words")
	clean(SAVE)

func given_once() -> void:
	var tales := fresh()
	var end := tell(tales, ["moth", "sage", "pearl"])
	check(end.rewards.size() == 3, "The colour, the look and the story: " + str(end.rewards))
	check(not tales.start(ID).ok and not tales.advance(ID).ok, "Finished, it cannot be begun again for more")
	var paper := MoonTelling.new(tales, ID)
	check(paper.tale(ID).name == "An Occasion of Our Own" and paper.stage(ID).id == "the_invitation", "Telling it again starts over, on paper")
	talk(paper)
	paper.arrange(ID, "silhouette", "rose", "charcoal")
	paper.advance(ID)
	talk(paper)
	var retold := talk(paper)
	check(retold.finished and retold.rewards.is_empty(), "Told again, it gives nothing")
	check(tales.record().done[ID].scenes[SCENE].silhouette.option == "moth", "And the memory stays the first mask")
	check(paper.replace_memory(tales).ok and tales.record().done[ID].scenes[SCENE].silhouette == {"option": "rose", "color": "charcoal"}, "Unless the new one is chosen")
	check(tales.state.value.wander.palettes.count("masquerade") == 1 and tales.state.value.wander.notes.count(ID) == 1, "Kept once, either way")

# --- The masquerade as first told ----------------------------------------------------

func older_saves() -> void:
	var look := MoonKeeperCatalog.new().default_appearance()
	for entry in [{"picks": {"mask": "rose"}}, {"picks": {}}]:
		var tales := fresh()
		tales.record().done[ID] = entry.duplicate(true)
		var before := JSON.stringify(tales.state.value)
		check(sound(tales) and tales.tale(ID).name == "The Forgotten Masquerade", "An older memory is still that story: " + str(entry))
		check(tales.memory(ID).scene == "" and not tales.memory(ID).ending.is_empty(), "No mask is made up for it")
		check(tales.afterwords("velvet").all(func(line: String) -> bool: return not line.contains("invitation")), "Nobody remembers an invitation")
		check(JSON.stringify(tales.state.value) == before, "Reading it changes nothing")
	# Half-way through: the story they began, to its own end.
	for stage in ["inspiration", "the_room", "costume", "guest", "mask"]:
		var tales := fresh()
		tales.state.value.atelier.keeper_designs = [{"id": KEEPER, "name": "Wren", "notes": "", "revision": 1, "appearance": look}]
		tales.record().active[ID] = {"stage": stage, "picks": {}}
		check(sound(tales) and tales.stage(ID).id == stage and tales.tale(ID).get("edition") == "the_forgotten_masquerade", "Still at " + stage)
		tales.state.value.wander.found = ["ruins_lace", "ruins_window"]
		tales.state.value["atmosphere"] = "candlelit"
		tales.state.value.owned_decor = ["skull_candle"]
		tales.state.value.placements["lighting"] = "skull_candle"
		for step in [["inspiration", ""], ["the_room", ""], ["costume", ""], ["guest", KEEPER], ["mask", "stars"]]:
			if tales.active(ID) and tales.stage(ID).id == step[0]:
				if step[0] == "costume": tales.state.value.atelier.keeper_designs[0].revision = 9
				check(tales.advance(ID, step[1]).ok, "%s: on from %s" % [stage, step[0]])
		check(tales.done(ID) and sound(tales) and tales.tale(ID).name == "The Forgotten Masquerade", stage + ": ends as it would have")
		check(tales.state.value.wander.palettes.count("masquerade") == 1 and tales.state.value.wander.notes.count(ID) == 1, stage + ": and gives what it always gave")

func damaged_records() -> void:
	var tales := fresh()
	var good := {"silhouette": {"option": "rose", "color": "sage"}, "ornament": {"option": "none", "color": ""}}
	check(tales.valid_record({"active": {}, "done": {ID: {"picks": {}, "scenes": {SCENE: good}}}}), "A sound one is accepted")
	for change in [{"silhouette": {"option": "stars", "color": "sage"}}, {"silhouette": {"option": "rose", "color": "gold"}}, {"silhouette": {"option": "rose", "color": ""}},
			{"ornament": {"option": "pearl", "color": "sage"}}, {"ornament": {"option": "ruby", "color": ""}}, {"ribbon": {"option": "long", "color": ""}}]:
		check(not tales.valid_record({"active": {}, "done": {ID: {"picks": {}, "scenes": {SCENE: good.merged(change, true)}}}}), "Refused: " + str(change))
	check(not tales.valid_record({"active": {ID: {"stage": "mask", "picks": {}, "scenes": {SCENE: good}}}, "done": {}}), "Two stories are not mixed")
	check(not tales.valid_record({"active": {}, "done": {ID: {"picks": {"meant_for": "maybe"}, "scenes": {SCENE: good}}}}), "Only the answers there are")

func older_files() -> void:
	for record in [{"active": {}, "done": {ID: {"picks": {"mask": "rose"}}}}, {"active": {ID: {"stage": "the_room", "picks": {}}}, "done": {}}]:
		clean(SAVE)
		var value: Dictionary = MoonState.new().value
		value.tutorial = 6
		value.familiars = ["velvet"]
		value.wander.palettes = ["masquerade"] if record.active.is_empty() else []
		value.wander.notes = [ID] if record.active.is_empty() else []
		value.tales = record.duplicate(true)
		var text := JSON.stringify(value)
		var file := FileAccess.open(SAVE, FileAccess.WRITE)
		file.store_string(text)
		file.close()
		var store := MoonSaveStore.new(catalog, SAVE)
		var state := store.load_state()
		check(store.writable and state.value.tales == JSON.parse_string(text).tales, "Opened, with the tale as it was: " + str(record))
		check(FileAccess.get_file_as_string(SAVE) == text, "Opening it writes nothing")
	clean(SAVE)

# --- Afterwards ------------------------------------------------------------------

func a_household(state: MoonState) -> MoonHousehold:
	var bonds := MoonCompanions.new(state, catalog)
	return MoonHousehold.new(state, catalog, bonds, MoonTales.new(state, catalog))

func afterwards() -> void:
	var tales := fresh()
	var before := a_household(tales.state)
	check(not before.everyday("velvet").any(func(line: String) -> bool: return line.contains("Tuesday")), "Before the tale, Velvet's everyday lines are as they were")
	check(tales.afterwords("velvet").is_empty(), "And nothing is remembered yet")
	tell(tales, ["rose", "dusty_rose", "rose"])
	var after := a_household(tales.state)
	var everyday: Array = after.everyday("velvet")
	check(everyday.any(func(line: String) -> bool: return line.contains("Tuesday")) and everyday.any(func(line: String) -> bool: return line.contains("the mirror belongs to you")), "Afterwards, the greetings and quieter observations join them")
	check(everyday.size() == 3 + 8, "Eight more, and the older three: %d" % everyday.size())
	check(tales.afterwords("velvet").size() == 3 and tales.afterwords("velvet")[0].contains("Our little masquerade"), "Velvet mentions the masquerade now and then")
	var companions := MoonCompanions.new(tales.state, catalog)
	check(not companions.profile("velvet").idle.any(func(line: String) -> bool: return line.contains("their") or line.contains("them")) and not str(companions.profile("velvet").loves).contains("them"), "Velvet is she everywhere")

func a_new_look() -> void:
	var tales := fresh()
	var state := tales.state
	var look := MoonKeeperCatalog.new().default_appearance()
	state.value.atelier.keeper_designs = [{"id": KEEPER, "name": "Wren", "notes": "", "revision": 1, "appearance": look.duplicate(true)}]
	var early := a_household(state)
	state.value.atelier.keeper_designs[0].appearance = look.merged({"hair_color": "ink"}, true)
	check(early.noticed_look("velvet").is_empty(), "Before her tale, Velvet keeps it to herself")
	tell(tales, ["moth", "mulberry", "none"])
	state.value.atelier.keeper_designs[0].appearance = look.duplicate(true)
	var household := a_household(state)
	check(household.noticed_look("velvet").is_empty(), "Nothing changed since the visit began: nothing said")
	var changed := look.duplicate(true)
	changed["hair_color"] = "ink" if str(look.get("hair_color", "")) != "ink" else "pale"
	state.value.atelier.keeper_designs[0].appearance = changed
	check(household.noticed_look("velvet") == "“Oh, something's different. Turn a little. Let me appreciate the development.”", "A new look is noticed")
	check(household.noticed_look("velvet").is_empty(), "Once")
	state.value.atelier.keeper_designs[0].appearance = look.duplicate(true)
	check(household.noticed_look("velvet") == "“Ah, an old favorite. I understand completely.”", "Going back to one seen before is an old favourite")
	var third := changed.duplicate(true)
	third["eye_color"] = "violet"
	state.value.atelier.keeper_designs[0].appearance = third
	check(household.noticed_look("velvet") == "“An entirely different direction today. How interesting.”", "Another new look, another line")
	state.value.atelier.keeper_designs.append({"id": "fedcba9876543210fedcba9876543210", "name": "Moth", "notes": "", "revision": 1, "appearance": look.duplicate(true)})
	check(household.noticed_look("velvet").is_empty(), "A new Keeper is welcome, not remarked on")
	check(household.noticed_look("button").is_empty(), "Only Velvet says these")
	state.value.atelier.keeper_designs[0].appearance = changed
	var spoken := household.companions.speak("velvet")
	check(str(spoken.text).begins_with("“") and spoken.text in MoonHousehold.shared_data().looks.velvet.changed + [MoonHousehold.shared_data().looks.velvet.again], "Tapping Velvet says it: " + str(spoken.text))

# --- On the phone's screen ----------------------------------------------------------

func settle(frames: int = 3) -> void:
	for frame in frames: await process_frame

func put_away() -> void:
	if not is_instance_valid(app): return
	app.audio.stop_all()
	await create_timer(0.12).timeout
	app.queue_free()
	await settle()

func open() -> void:
	await put_away()
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	root.add_child(app)
	await settle()
	app.close_overlay()

func begin(home: Array, tales: Dictionary = {}) -> void:
	await put_away()
	clean(SAVE)
	await open()
	app.state.value.tutorial = 6
	app.state.value.familiars = home
	if not tales.is_empty(): app.state.value.tales = tales.duplicate(true)
	check(app.store.save(app.state), "A sanctuary to begin with")

func here(node_name: String) -> Node:
	return app.overlay.find_child(node_name, true, false) if is_instance_valid(app.overlay) and not app.overlay.is_queued_for_deletion() else null

func press(node_name: String) -> void:
	var button := here(node_name) as BaseButton
	if button == null: button = app.content.find_child(node_name, true, false) as BaseButton
	check(button != null and not button.disabled and button.is_visible_in_tree(), "There is a working %s" % node_name)
	if button != null: button.pressed.emit()
	await settle()

func text_of(node_name: String) -> String:
	var button := here(node_name) as Button
	return button.text if button != null else ""

func words() -> String:
	if not is_instance_valid(app.overlay): return ""
	return "\n".join(app.overlay.find_children("*", "Label", true, false).filter(func(label: Label) -> bool: return label.is_visible_in_tree()).map(func(label: Label) -> String: return label.text))

func shown_layers(node: Node) -> Array:
	if node == null: return []
	return node.find_children("*", "TextureRect", true, false).filter(func(image: Node) -> bool: return image.has_meta("art")).map(func(image: Node) -> String: return "%s|%s" % [str(image.get_meta("art")).get_file(), (image as Control).modulate.to_html(false)])

func on_the_phone() -> void:
	root.size = Vector2i(720, 1600)
	await begin(["velvet"])
	app.interact("velvet", Control.new())
	await settle()
	check(words().contains("several rather important details missing") and text_of("TaleAccept_" + ID) == "See what Velvet found." and text_of("DialogAction") == "Perhaps later.", "Tapping Velvet offers it, with the document's words")
	await press("DialogAction")
	check(not app.tales.active(ID) and app.tales.status(ID) == "available", "Perhaps later changes nothing")
	app.tales_view.open(ID)
	await settle()
	await press("TaleAccept_" + ID)
	check(here("TaleScene_picture") != null and words().contains("A faded ribbon hangs from one corner."), "The invitation, and what Velvet makes of it")
	await press("TaleBeatNext_" + ID)
	check(words().contains("Really, the possibilities are extraordinary."), "Velvet's question")
	await press("TaleAnswer_%s_meant_for_no_invitation" % ID)
	check(words().contains("I was hoping you would say that") and text_of("TaleBeatNext_" + ID) == "Let's make something.", "Her reply, and on to the mask")
	await press("TaleBeatNext_" + ID)
	# The worktable.
	check(words().contains("Show me what you’d wear.") and words().contains("Fabric colour") and words().contains("Finishing ornament"), "The worktable, and the three things to choose")
	check(here("TaleSceneColours_silhouette").get_child_count() == 6 and here("TaleSceneOptions_ornament").get_child_count() == 4 and here("TaleSceneOptions_silhouette").get_child_count() == 3, "Every choice is there at once")
	check(text_of("TaleArrangeDone_" + ID) == "I think it's finished.", "Finished whenever the Keeper likes")
	await press("TaleSceneOption_silhouette_crescent")
	check(not words().contains("Show me what you’d wear."), "After a choice, the prompt is not said again")
	await press("TaleSceneColour_silhouette_midnight_blue")
	await press("TaleSceneOption_ornament_pearl")
	check(str(here("TalePortrait").get_meta("art")).ends_with("velvet_creative.png"), "At the worktable, Velvet in creative enthusiasm")
	check(shown_layers(here("TaleScene_" + SCENE)) == expected("crescent", "midnight_blue", "pearl", false), "The preview is what was chosen: " + str(shown_layers(here("TaleScene_" + SCENE))))
	check(JSON.parse_string(FileAccess.get_file_as_string(SAVE)).tales.active[ID].scenes[SCENE].ornament.option == "pearl", "Saved as it is chosen")
	var dialog := here("TaleDialog") as Control
	for button in dialog.find_children("TaleScene*_*", "Button", true, false):
		var face := button as Button
		check(face.get_global_rect().end.x <= root.size.x + 0.5 and face.get_global_rect().position.x >= -0.5, "On the screen: " + face.text)
		check(face.get_theme_font_size("font_size") >= 16, "Readable: " + face.text)
	await press("TaleArrangeDone_" + ID)
	check(here("TaleScene_" + SCENE) != null and words().contains("Turn it towards the light."), "The mirror shows the mask")
	check(str(here("TalePortrait").get_meta("art")).ends_with("velvet_admiring.png"), "At the mirror, admiring it")
	await press("TaleBeatNext_" + ID)
	await press("TaleAnswer_%s_mirror_enjoyed_making" % ID)
	check(text_of("TaleBeatNext_" + ID) == "Our little masquerade.", "On to the masquerade")
	await press("TaleBeatNext_" + ID)
	check(words().contains("Attendance: two.") and here("TaleScene_" + SCENE) != null, "Attendance: two")
	await press("TaleBeatNext_" + ID)
	await press("TaleAnswer_%s_another_time_made_together" % ID)
	check(text_of("TaleBeatNext_" + ID) == "Keep our memory." and words().contains("Shall we keep it?"), "The invitation is kept beside the mask")
	await press("TaleBeatNext_" + ID)
	check(app.tales.done(ID) and words().contains("Two guests. One mask.") and shown_layers(here("TaleScene_" + SCENE)) == expected("crescent", "midnight_blue", "pearl", false), "Finished, with the mask")
	# Closed and opened again: the Journal shows the same mask.
	await open()
	app.tales_view.remember(ID)
	await settle()
	check(shown_layers(here("TaleScene_" + SCENE)) == expected("crescent", "midnight_blue", "pearl", false), "Remembered after reopening, exactly as made")
	check(words().contains("A crescent mask in midnight blue, finished with a pearl.") and words().contains("Velvet slips the invitation under the mask so the ribbon sticks out."), "With its description: " + words().left(200))
	check(app.store.valid(JSON.parse_string(FileAccess.get_file_as_string(SAVE))), "All of it sound")
	root.size = Vector2i(540, 960)

# Closed after every tap, and opened again: nothing is lost, and it ends.
func every_moment_interrupted() -> void:
	await begin(["velvet"])
	app.tales_view.open(ID)
	await settle()
	await press("TaleAccept_" + ID)
	var plan := ["TaleSceneOption_silhouette_rose", "TaleSceneColour_silhouette_sage", "TaleSceneOption_ornament_amethyst", "TaleArrangeDone_" + ID]
	var taps := 0
	while app.tales.active(ID) and taps < 60:
		taps += 1
		var before: Variant = JSON.parse_string(JSON.stringify(app.state.value))
		app.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		await open()
		check(JSON.parse_string(JSON.stringify(app.state.value)) == before, "Tap %d: everything is as it was left" % taps)
		app.tales_view.open(ID)
		await settle()
		if here("TaleSceneOptions_silhouette") != null and not plan.is_empty():
			await press(plan.pop_front())
			continue
		# What is only read is read again, to the next thing that is asked.
		for page in 8:
			if here("TaleBeatNext_" + ID) == null: break
			await press("TaleBeatNext_" + ID)
		var found: Array = app.overlay.find_children("Tale*", "BaseButton", true, false) if is_instance_valid(app.overlay) and not app.overlay.is_queued_for_deletion() else []
		check(not found.is_empty() or not app.tales.active(ID), "Tap %d: there is a way on" % taps)
		if found.is_empty(): break
		found[0].pressed.emit()
		await settle()
	check(app.tales.done(ID) and app.tales.record().done[ID].scenes[SCENE] == {"silhouette": {"option": "rose", "color": "sage"}, "ornament": {"option": "amethyst", "color": ""}}, "Told to its end in %d sittings, the mask as made" % taps)
	check(app.state.value.wander.notes.count(ID) == 1 and app.state.value.wander.palettes.count("masquerade") == 1, "And given once")

# Somebody who finished the first telling, and hears the new one.
func older_players() -> void:
	await begin(["velvet"], {"active": {}, "done": {ID: {"picks": {"mask": "rose"}}}})
	app.state.value.wander.palettes = ["masquerade"]
	app.state.value.wander.notes = [ID]
	app.store.save(app.state)
	var before := JSON.stringify(app.state.value)
	app.tales_view.remember(ID)
	await settle()
	check(words().contains("The Forgotten Masquerade") and text_of("MemoryTellAgain") == "Hear the new story", "The old memory, and an invitation to the new story")
	await press("MemoryTellAgain")
	await press("TellingBegin_" + ID)
	var telling: MoonTellingView = app.tales_view.tellings[ID]
	check(telling.domain.tale(ID).name == "An Occasion of Our Own", "The new story")
	await press("DialogAction")
	check(JSON.stringify(app.state.value) == before, "Left half-way, nothing has changed")
	var paper: MoonTelling = telling.domain
	paper.begin_again()
	talk(paper)
	paper.arrange(ID, "silhouette", "moth", "charcoal")
	paper.advance(ID)
	talk(paper)
	talk(paper)
	check(paper.replace_memory(app.tales).ok and app.store.save(app.state), "Kept when asked")
	check(app.tales.tale(ID).name == "An Occasion of Our Own" and app.tales.record().done[ID].scenes[SCENE].silhouette == {"option": "moth", "color": "charcoal"}, "The memory is the new one")
	check(app.state.value.wander.palettes == ["masquerade"] and app.state.value.wander.notes == [ID], "And nothing is given a second time")
	await put_away()
	clean(SAVE)
