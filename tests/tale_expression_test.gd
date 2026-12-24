extends SceneTree

# Expressive Familiar Tales, with Button's approved "A Place at the Table"
# (docs/tales/BUTTON_A_PLACE_AT_THE_TABLE.md) as the reference: every
# answer, treat and table reaching the same ending and reward; the treat
# actually shared remembered (not only the plan); resuming at every stage;
# the arrangement, memory and conditional afterwords; records from before
# the approved narrative (retired stages, questions, options and colours)
# still loading; and Button alone being enough. Framework features the
# approved tale does not use (colours, cameo lines) are checked on a
# fixture copy of the content.

var checks := 0
var failures := 0
const ID := "button_table"
const SCENE := "button_table_setting"
const TREATS := ["clover_biscuit", "dreamcap_tea", "ember_truffle", "midnight_macaron"]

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
	flow_checks()
	resume_checks()
	every_choice_checks()
	afterword_checks()
	memory_checks()
	compatibility_checks()
	fixture_checks()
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
	return MoonTales.find(ID)

func stage_index(item: Dictionary, stage_id: String) -> int:
	for index in item.stages.size():
		if item.stages[index].id == stage_id: return index
	return -1

# Plays to the table: an answer, a treat chosen, a treat shared.
func to_table(tales: MoonTales, state: MoonState, join: String = "love", planned: String = "clover_biscuit", shared: String = "") -> void:
	if shared.is_empty(): shared = planned
	tales.start(ID)
	tales.answer(ID, "join", join)
	tales.advance(ID)
	tales.advance(ID, planned)
	state.value.offerings[shared] = int(state.value.offerings.get(shared, 0)) + 1
	tales.advance(ID, shared)

func finish(tales: MoonTales, together: String = "quiet") -> Dictionary:
	tales.advance(ID)
	tales.answer(ID, "together", together)
	return tales.advance(ID)

func joined(lines: Array) -> String:
	return " ".join(lines)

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
	check(errors.is_empty(), "The shipped tales and scenes are valid: " + str(errors))
	var item := button()
	var conv := stage_index(item, "invitation")
	var treat := stage_index(item, "treat")
	var give := stage_index(item, "on_the_table")
	var arr := stage_index(item, "the_table")
	var cases := {
		"unknown scene": [func(d: Dictionary) -> void: d.tales[0].stages[arr].scene = "picnic", "unknown scene"],
		"missing layer art": [func(d: Dictionary) -> void: d.scenes[0].categories[0].options[0].layers[0].art = "res://assets/tales/none.svg", "missing layer art"],
		"a tinted layer without colours": [func(d: Dictionary) -> void: d.scenes[0].categories[0].options[0].layers[0]["tint"] = true, "has no colours"],
		"duplicate category ids": [func(d: Dictionary) -> void: d.scenes[0].categories[1].id = "cloth", "category ids must be unique"],
		"a category with one option": [func(d: Dictionary) -> void: d.scenes[0].categories[1].options.resize(1), "at least two options"],
		"an unknown default": [func(d: Dictionary) -> void: d.scenes[0].categories[1]["default"] = "samovar", "unknown default"],
		"an if with two tests": [func(d: Dictionary) -> void: d.tales[0].afterwards[2]["if"] = {"home": "hex", "away": "nyx"}, "exactly one of"],
		"an if naming an unknown familiar": [func(d: Dictionary) -> void: d.tales[0].afterwards[2]["if"] = {"home": "dragon"}, "unknown familiar"],
		"a choice test with an unknown answer": [func(d: Dictionary) -> void: d.tales[0].afterwards[2]["if"].is = "coffee", "has no option"],
		"a placeholder naming no choice": [func(d: Dictionary) -> void: d.tales[0].ending[0] = "You sit {choice:chairs}.", "names no choice"],
		"a placeholder naming no scene category": [func(d: Dictionary) -> void: d.tales[0].ending[0] = "The {scene:button_table_setting.spoons}.", "names no scene category"],
		"a hint naming no choice": [func(d: Dictionary) -> void: d.tales[0].stages[give].hint = "Make the {choice:pudding}.", "names no choice"],
		"an answer that does not move on": [func(d: Dictionary) -> void: d.tales[0].stages[conv].beats[0].options[0]["advance"] = false, "remove advance"],
		"a question without an id": [func(d: Dictionary) -> void: d.tales[0].stages[conv].beats[0].erase("id"), "a question needs an id"],
		"one choice id used twice": [func(d: Dictionary) -> void: d.tales[0].stages[conv].beats[0].id = "treat", "used twice"],
		"an empty prompt": [func(d: Dictionary) -> void: d.tales[0].stages[treat].prompt = [], "needs a prompt"],
		"chosen_by naming a question about something else": [func(d: Dictionary) -> void: d.tales[0].stages[give].chosen_by = "join", "chosen_by must name"],
		"an ending with only conditional lines": [func(d: Dictionary) -> void: d.tales[0].ending = [{"text": "Hex visits.", "if": {"home": "hex"}}], "without a condition"],
		"an afterword by an unknown familiar": [func(d: Dictionary) -> void: d.tales[0].afterwards.append({"by": "dragon", "text": "Hello."}), "unknown familiar"],
		"a missing picture": [func(d: Dictionary) -> void: d.tales[0].stages[conv].beats[1]["picture"] = "res://assets/tales/none.png", "missing picture"],
		"an unknown ending scene": [func(d: Dictionary) -> void: d.tales[0].ending_scene = "picnic", "unknown ending_scene"],
		"an unknown line key": [func(d: Dictionary) -> void: d.tales[0].afterwards[2]["when"] = "now", "unknown line key"],
		"a retired stage resuming nowhere": [func(d: Dictionary) -> void: d.tales[0].retired.stages.a_place = "porch", "resumes at an unknown stage"],
		"a retired stage that is still a stage": [func(d: Dictionary) -> void: d.tales[0].retired.stages["treat"] = "moment", "is still a stage"],
		"a retired question clashing with a live one": [func(d: Dictionary) -> void: d.tales[0].retired.questions[0].id = "join", "must be present and unused"],
		"a retired option clashing with a live one": [func(d: Dictionary) -> void: d.scenes[0].categories[0].retired_options[0].id = "rose_velvet", "retired option ids"],
		"a retired colour that is not opaque": [func(d: Dictionary) -> void: d.scenes[0].categories[0].retired_colors[0].rgba = [1, 1, 1, 0.5], "retired colour"],
	}
	for label in cases:
		var found := broken(cases[label][0])
		check(mentions(found, cases[label][1]), "Validation catches %s: %s" % [label, str(found)])

# --- The tale, from beginning to end, with Button alone -----------------------

func flow_checks() -> void:
	var w := world(["button"])
	var tales: MoonTales = w.tales
	var state: MoonState = w.state
	check(tales.status(ID) == "available", "Button alone is enough: no other friend, treasure or project is asked for")
	var begun := tales.start(ID)
	check(begun.ok and joined(begun.lines).contains("neatly folded napkin") and tales.stage(ID).id == "invitation", "Act I opens with Button's napkin")
	check(tales.resume_beat(ID) == 0, "The invitation starts with Button's question")
	var reply := tales.answer(ID, "join", "occasion")
	check(reply.ok and joined(reply.lines).contains("I got out the napkins anyway"), "Each answer has Button's own reply")
	check(tales.answer(ID, "join", "sit_with_me").ok and tales.picks_of(ID).join == "sit_with_me", "An answer can be changed while the conversation lasts")
	check(not tales.answer(ID, "join", "no_thanks").ok and tales.picks_of(ID).join == "sit_with_me", "An unknown answer changes nothing")
	check(tales.resume_beat(ID) == 1, "After the answer, it resumes at the surprisingly long list")
	check(tales.advance(ID).ok and tales.stage(ID).id == "treat" and tales.talk_for("button") == ID, "Act II: choosing a treat is a conversation with Button")
	var before: Dictionary = state.value.offerings.duplicate()
	var planned := tales.advance(ID, "midnight_macaron")
	check(planned.ok and joined(planned.lines).contains("the little plates") and state.value.offerings == before, "Choosing the macaron spends nothing")
	check(tales.stage(ID).id == "on_the_table" and not tales.ready(ID), "With nothing made yet, Button waits")
	check(tales.hint(ID, tales.stage(ID)).contains("once 2 friends live here") and tales.hint(ID, tales.stage(ID)).contains("other treats will do"), "With Button alone, the macaron is not in Craft yet, and the hint says so kindly")
	state.value.familiars.append("hex")
	check(tales.hint(ID, tales.stage(ID)) == "Make the Midnight Macaron in Craft. If you change your mind, any of the four will do; one is shared when you give it.", "Once it can be made, the hint names it")
	state.value.offerings["dreamcap_tea"] = 1
	state.value.offerings["midnight_macaron"] = 2
	check(tales.offerings_ready(ID) == ["midnight_macaron", "dreamcap_tea"], "The treat chosen is offered first, and any other may be shared instead")
	var shared := tales.advance(ID, "dreamcap_tea")
	check(shared.ok and int(state.value.offerings.dreamcap_tea) == 0 and int(state.value.offerings.midnight_macaron) == 2, "Changing your mind spends exactly the one treat shared")
	check(tales.picks_of(ID).on_the_table == "dreamcap_tea" and tales.picks_of(ID).treat == "midnight_macaron", "The treat actually shared is what is remembered as shared")
	check(joined(shared.lines).contains("I was beginning to get hungry") and joined(shared.lines).contains("my favorite part"), "Upon returning, Button's lines")
	check(tales.stage(ID).id == "the_table" and tales.talk_for("button") == ID, "Act III: setting the table")
	var defaults := tales.selection(ID, SCENE)
	check(defaults == {"cloth": {"option": "rose_velvet", "color": ""}, "tea": {"option": "wildflower", "color": ""}, "centre": {"option": "lantern", "color": ""}}, "Each category starts at its first option: " + str(defaults))
	var sky := tales.arrange(ID, "cloth", "midnight_blue")
	check(sky.ok and str(sky.reaction).contains("piece of the sky"), "Button reacts to each choice")
	check(not tales.arrange(ID, "cloth", "lace").ok and not tales.arrange(ID, "spoons", "silver").ok and not tales.arrange(ID, "tea", "mismatched", "rose").ok, "Retired options, unknown categories and colours are not offered")
	tales.arrange(ID, "centre", "fallen_star")
	var arts: Array = tales.scene_layers(ID, SCENE).map(func(layer: Dictionary) -> String: return str(layer.art).get_file())
	check(arts == ["table_base.png", "cloth_midnight_blue.png", "tea_wildflower.png", "centre_fallen_star.png"], "The picture draws the painted table, cloth, tea set and centrepiece, in order: " + str(arts))
	var set := tales.advance(ID)
	check(set.ok and joined(set.lines).contains("I'm glad I asked you") and tales.stage(ID).id == "moment", "On confirmation, Button steps back; then Act IV")
	check(tales.record().active[ID].scenes[SCENE].centre.option == "fallen_star" and not tales.arrange(ID, "cloth", "moss_linen").ok, "The table is kept as set")
	check(tales.resume_beat(ID) == 0 and tales.answer(ID, "together", "cupboard").ok and tales.resume_beat(ID) == 3, "Act IV's moment is asked after Button sits down")
	var end := tales.advance(ID)
	check(end.get("finished", false) and joined(end.lines).contains("I liked setting the table with you.") and Array(end.lines).back() == "Button leaves the second cushion where it is.", "Act V ends the tale")
	check(tales.record().done[ID].picks == {"join": "sit_with_me", "treat": "midnight_macaron", "on_the_table": "dreamcap_tea", "together": "cupboard"}, "The record keeps every answer and the treat shared")
	check(tales.record().done[ID].scenes[SCENE].cloth == {"option": "midnight_blue", "color": ""}, "And the table")
	check(end.rewards.size() == 2 and "button_supper" in state.value.wander.notes and MoonSanctuary.new(state).available("supper_lamps"), "The existing rewards: Supper Lamps and Button's note")
	var notes: int = state.value.wander.notes.size()
	check(not tales.advance(ID).ok and not tales.start(ID).ok and state.value.wander.notes.size() == notes, "Nothing is given twice")

# Leaving at every stage and coming back (a reload) carries on where it was.
func resume_checks() -> void:
	var catalog := MoonCatalog.new()
	var path := "user://test-tale-expression-resume.json"
	clean(path)
	var holder := {"state": MoonSaveStore.new(catalog, path).load_state()}
	holder.state.value.familiars = ["button"]
	var reload := func() -> MoonTales:
		MoonSaveStore.new(catalog, path).save(holder.state)
		holder.state = MoonSaveStore.new(catalog, path).load_state()
		return MoonTales.new(holder.state, catalog)
	var tales := MoonTales.new(holder.state, catalog)
	tales.start(ID)
	tales = reload.call()
	check(tales.stage(ID).id == "invitation" and tales.resume_beat(ID) == 0, "Resumes at the invitation")
	tales.answer(ID, "join", "love")
	tales = reload.call()
	check(tales.resume_beat(ID) == 1 and tales.picks_of(ID).join == "love", "Resumes after the answer")
	tales.advance(ID)
	tales = reload.call()
	check(tales.stage(ID).id == "treat", "Resumes at the treat")
	tales.advance(ID, "ember_truffle")
	tales = reload.call()
	check(tales.stage(ID).id == "on_the_table" and tales.planned_offering(ID) == "ember_truffle", "Resumes at sharing, remembering the plan")
	holder.state.value.offerings["ember_truffle"] = 1
	tales.advance(ID, "ember_truffle")
	tales.arrange(ID, "tea", "celestial")
	tales = reload.call()
	check(tales.stage(ID).id == "the_table" and tales.selection(ID, SCENE).tea.option == "celestial" and int(holder.state.value.offerings.ember_truffle) == 0, "Resumes mid-arrangement, with the treat spent once")
	tales.advance(ID)
	tales = reload.call()
	check(tales.stage(ID).id == "moment" and tales.resume_beat(ID) == 0, "Resumes at the moment together")
	tales.answer(ID, "together", "adventure")
	tales = reload.call()
	check(tales.resume_beat(ID) == 3 and tales.advance(ID).get("finished", false), "Resumes after the last answer, and finishes")
	clean(path)

# Every answer, treat and table reaches the same ending and the same reward.
func every_choice_checks() -> void:
	var item := button()
	var joins: Array = MoonTales.choice_entry(item, "join").options.map(func(option: Dictionary) -> String: return option.id)
	var togethers: Array = MoonTales.choice_entry(item, "together").options.map(func(option: Dictionary) -> String: return option.id)
	var scene := MoonTales.scene_def(SCENE)
	var tables: Array = [[]]
	for category in scene.categories:
		var grown: Array = []
		for table in tables:
			for option in category.options: grown.append(table + [[category.id, option.id]])
		tables = grown
	check(tables.size() == 27, "27 tables can be set")
	var all_finish := true
	var same_rewards := true
	var drawn := true
	var everyone: Array = MoonCatalog.new().section("familiars").map(func(familiar: Dictionary) -> String: return familiar.id)
	var clumsy: Array = []
	for index in tables.size():
		var w := world(everyone if index % 2 == 0 else ["button"])
		var tales: MoonTales = w.tales
		to_table(tales, w.state, joins[index % joins.size()], TREATS[index % TREATS.size()], TREATS[(index + index / 4) % TREATS.size()])
		for pick in tables[index]: tales.arrange(ID, pick[0], pick[1])
		if tales.scene_layers(ID, SCENE).size() != 4: drawn = false
		var end := finish(tales, togethers[index % togethers.size()])
		if not (end.get("finished", false) and tales.done(ID)): all_finish = false
		if not ("button_supper" in w.state.value.wander.notes and MoonSanctuary.new(w.state).available("supper_lamps")): same_rewards = false
		var said: Array = end.lines.duplicate()
		said.append_array(tales.memory(ID).lines)
		for familiar_id in everyone: said.append_array(tales.afterwords(familiar_id))
		for line in said:
			var lower := str(line).to_lower()
			for slip in ["the a ", "the an ", "the the ", "a a ", "a the ", "  ", "{", "}"]:
				if lower.contains(slip): clumsy.append(line)
	check(all_finish, "Every answer, treat and table reaches the ending")
	check(drawn, "Every table draws exactly its four layers")
	check(same_rewards, "Every path earns the same story and light; nothing is exclusive")
	check(clumsy.is_empty(), "Every line reads naturally: " + str(clumsy.slice(0, 2)))

# --- Afterwords: only what really happened ---------------------------------

func finished_with(familiars: Array, shared: String, centre: String, together: String) -> MoonTales:
	var w := world(familiars)
	var tales: MoonTales = w.tales
	to_table(tales, w.state, "love", "clover_biscuit", shared)
	tales.arrange(ID, "centre", centre)
	finish(tales, together)
	return tales

func afterword_checks() -> void:
	var lines_for := {
		"clover_biscuit": "another biscuit", "dreamcap_tea": "good teapot",
		"ember_truffle": "I ate the evidence", "midnight_macaron": "another little plate",
	}
	for treat in TREATS:
		var said := joined(finished_with(["button"], treat, "lantern", "cupboard").afterwords("button"))
		var others: Array = TREATS.filter(func(other: String) -> bool: return other != treat and said.contains(lines_for[other]))
		check(said.contains(lines_for[treat]) and others.is_empty(), "Sharing %s gives its afterword, and no other treat's" % treat)
	var plain := finished_with(["button"], "clover_biscuit", "lantern", "cupboard").afterwords("button")
	check(plain.size() == 3, "The two general lines and the treat's line; the cupboard and lantern add none: " + str(plain))
	check(joined(finished_with(["button"], "clover_biscuit", "flowers", "adventure").afterwords("button")).contains("which flowers"), "Wildflowers are remembered")
	check(joined(finished_with(["button"], "clover_biscuit", "fallen_star", "quiet").afterwords("button")).contains("a star of their own"), "The fallen star is remembered")
	check(joined(finished_with(["button"], "clover_biscuit", "lantern", "adventure").afterwords("button")).contains("traveling merchant"), "The imaginary adventure is remembered")
	check(joined(finished_with(["button"], "clover_biscuit", "lantern", "quiet").afterwords("button")).contains("needn't be doing anything"), "The quiet is remembered")
	var solo := finished_with(["button"], "clover_biscuit", "lantern", "quiet")
	var with_cinder := finished_with(["button", "cinder"], "clover_biscuit", "lantern", "quiet")
	check(solo.afterwords("cinder").is_empty() and joined(with_cinder.afterwords("cinder")).contains("Good cushions"), "Cinder's cameo only when Cinder lives here")
	check(with_cinder.afterwords("hex").is_empty(), "Nobody else speaks of it")

func memory_checks() -> void:
	var w := world(["button"])
	var tales: MoonTales = w.tales
	check(tales.memory(ID).is_empty() and tales.afterwords("button").is_empty(), "No memory or afterword before the tale ends")
	to_table(tales, w.state, "love", "ember_truffle", "dreamcap_tea")
	tales.arrange(ID, "tea", "mismatched")
	finish(tales, "adventure")
	var before := JSON.stringify(w.state.value)
	var memory := tales.memory(ID)
	check(memory.scene == SCENE and joined(memory.lines).contains("You shared a Dreamcap Tea with Button.") and not joined(memory.lines).contains("Ember"), "The memory keeps the table and the treat actually shared")
	check(joined(memory.lines).contains("traveling merchant") and Array(memory.ending).back() == "Button leaves the second cushion where it is.", "And the moment, and the ending")
	check(tales.selection(ID, SCENE).tea.option == "mismatched", "The remembered table is the one set")
	check(JSON.stringify(w.state.value) == before, "Remembering changes nothing and gives nothing")

# --- Records from before the approved narrative ------------------------------

func compatibility_checks() -> void:
	var w := world(["button"])
	var tales: MoonTales = w.tales
	var state: MoonState = w.state
	# Saved at the retired "a place to sit" stage, having answered the
	# retired "what is a table for?" question.
	# A tale left at sharing by a build that never asked which treat (seen on the phone).
	state.value.tales = {"active": {ID: {"stage": "on_the_table", "picks": {"table_for": "tea"}}}, "done": {}}
	check(tales.hint(ID, tales.stage(ID)).begins_with("Make the treat in Craft."), "With no treat ever chosen, the hint has no gap: " + tales.hint(ID, tales.stage(ID)))
	state.value.tales = {"active": {ID: {"stage": "a_place", "picks": {"table_for": "tea"}}}, "done": {}}
	check(tales.valid_record(state.value.tales), "A record at a retired stage, with a retired answer, is valid")
	check(tales.stage(ID).id == "treat", "It resumes at the treat (nothing about the room is asked any more)")
	check(tales.advance(ID, "clover_biscuit").ok and state.value.tales.active[ID].stage == "on_the_table", "Moving on writes the current stage")
	# Saved at the retired seat choice, with a retired lace cloth in rose.
	state.value.tales = {"active": {ID: {"stage": "seats", "picks": {"table_for": "sitting"}, "scenes": {SCENE: {"cloth": {"option": "lace", "color": "rose"}, "tea": {"option": "thimbles", "color": ""}, "centre": {"option": "flowers", "color": ""}}}}}, "done": {}}
	check(tales.valid_record(state.value.tales) and tales.stage(ID).id == "moment", "A record at the retired seat choice resumes at the moment together")
	var lace: Array = tales.scene_layers(ID, SCENE).filter(func(layer: Dictionary) -> bool: return str(layer.art).ends_with("cloth_lace.svg"))
	check(lace.size() == 1 and (lace[0].tint as Color).is_equal_approx(Color(0.9, 0.66, 0.72)), "Its old table still draws as it was set, rose lace and all")
	tales.answer(ID, "together", "quiet")
	var end := tales.advance(ID)
	check(end.get("finished", false) and tales.record().done[ID].picks == {"table_for": "sitting", "together": "quiet"}, "It finishes, keeping the old answer as it was")
	var memory := tales.memory(ID)
	check(joined(memory.lines).contains("Button learned how") and not joined(memory.lines).contains("You shared"), "Its memory keeps the old answer and invents no treat")
	var after := joined(tales.afterwords("button"))
	check(not after.contains("biscuit") and not after.contains("teapot") and not after.contains("I ate the evidence") and not after.contains("little plate") and after.contains("which flowers"), "Afterwords speak only of what happened: the wildflowers, no treat")
	# Playtest 24: no answers, no scenes.
	state.value.tales = {"active": {}, "done": {ID: {"picks": {"seats": "lantern"}}}}
	check(tales.valid_record(state.value.tales) and not tales.memory(ID).is_empty(), "A tale finished before scenes existed can still be remembered")
	check(tales.afterwords("button").size() == 2, "…and only the two general afterwords are said")
	state.value.tales = {"active": {ID: {"stage": "on_the_table", "picks": {}}}, "done": {}}
	state.value.offerings["dreamcap_tea"] = 1
	check(tales.advance(ID, "dreamcap_tea").ok and tales.stage(ID).id == "the_table", "A Playtest 24 record at the treat carries on to the table")
	state.value.tales = {"active": {ID: {"stage": "the_table", "picks": {}, "scenes": {SCENE: {"cloth": {"option": "gingham", "color": "moss"}}}}}, "done": {}}
	check(tales.selection(ID, SCENE).cloth == {"option": "gingham", "color": "moss"}, "A partly set old table is shown as it was")
	check(tales.arrange(ID, "cloth", "moss_linen").ok and tales.selection(ID, SCENE).cloth == {"option": "moss_linen", "color": ""}, "Choosing a new cloth leaves the old colour behind")
	var bad := {
		"an unknown scene": {"picnic": {}},
		"an unknown category": {SCENE: {"spoons": {"option": "silver", "color": ""}}},
		"an unknown option": {SCENE: {"cloth": {"option": "velvet", "color": ""}}},
		"an unknown colour": {SCENE: {"cloth": {"option": "lace", "color": "gold"}}},
		"a colour where none exist": {SCENE: {"tea": {"option": "mismatched", "color": "oat"}}},
		"a missing colour key": {SCENE: {"cloth": {"option": "rose_velvet"}}},
		"an extra key": {SCENE: {"cloth": {"option": "rose_velvet", "color": "", "size": 2}}},
		"not an object": [],
	}
	for label in bad:
		check(not tales.valid_record({"active": {}, "done": {ID: {"picks": {}, "scenes": bad[label]}}}), "A saved arrangement with %s is refused" % label)
	check(not tales.valid_record({"active": {}, "done": {ID: {"picks": {"table_for": "coffee"}}}}), "An unknown answer to a retired question is refused")
	check(not tales.valid_record({"active": {}, "done": {ID: {"picks": {"on_the_table": "rose_curio"}}}}), "A shared treat the tale never asked for is refused")
	check(not tales.valid_record({"active": {ID: {"stage": "porch", "picks": {}}}, "done": {}}), "An unknown stage is refused")
	check(not tales.valid_record({"active": {}, "done": {ID: {"picks": {}, "memory": true}}}), "Unknown record keys are refused")

# Colours, colour reactions and cameo lines: framework features the
# approved tale does not use, on a fixture copy of the content.
func fixture_checks() -> void:
	var copy: Dictionary = MoonTales.shared_data().duplicate(true)
	var scene: Dictionary = copy.scenes.filter(func(entry: Dictionary) -> bool: return entry.id == SCENE)[0]
	# Offered again, so no longer retired: a colour is one or the other.
	scene.categories[0]["colors"] = scene.categories[0].retired_colors
	scene.categories[0].erase("retired_colors")
	scene.categories[0]["color_reaction"] = "Button holds the colour up to the lantern."
	scene.categories[0].options[0].layers[0]["tint"] = true
	var item: Dictionary = copy.tales.filter(func(entry: Dictionary) -> bool: return entry.id == ID)[0]
	item.ending.append({"text": "Hex arrives late with a candle.", "if": {"home": "hex"}})
	var saved := MoonTales.shared
	MoonTales.shared = copy
	var w := world(["button", "hex"])
	var tales: MoonTales = w.tales
	tales.data = copy
	check(tales.validate(w.catalog, MoonWandering.new()).is_empty(), "The fixture is valid: " + str(tales.validate(w.catalog, MoonWandering.new())))
	to_table(tales, w.state)
	check(tales.selection(ID, SCENE).cloth == {"option": "rose_velvet", "color": "oat"}, "A coloured category starts at its first colour")
	var rose := tales.arrange(ID, "cloth", "rose_velvet", "rose")
	check(rose.ok and str(rose.reaction).contains("holds the colour up"), "Changing only the colour brings the colour reaction")
	check(tales.arrange(ID, "cloth", "moss_linen").ok and tales.selection(ID, SCENE).cloth.color == "rose", "Changing the option keeps the colour")
	tales.arrange(ID, "cloth", "rose_velvet")
	check((tales.scene_layers(ID, SCENE)[1].tint as Color).is_equal_approx(Color(0.9, 0.66, 0.72)) and tales.scene_layers(ID, SCENE)[2].tint == Color.WHITE, "Only the tinted layer takes the colour")
	check(joined(finish(tales).lines).contains("Hex arrives late"), "A cameo line is said when that friend lives here")
	var alone := world(["button"])
	(alone.tales as MoonTales).data = copy
	to_table(alone.tales, alone.state)
	check(not joined(finish(alone.tales).lines).contains("Hex"), "…and not otherwise")
	MoonTales.shared = saved

func save_checks() -> void:
	var catalog := MoonCatalog.new()
	var path := "user://test-tale-expression.json"
	clean(path)
	var store := MoonSaveStore.new(catalog, path)
	var state := store.load_state()
	state.value.familiars = ["button"]
	var tales := MoonTales.new(state, catalog)
	to_table(tales, state, "occasion", "dreamcap_tea", "clover_biscuit")
	tales.arrange(ID, "cloth", "moss_linen")
	check(store.save(state), "A tale mid-arrangement saves")
	var again := MoonTales.new(MoonSaveStore.new(catalog, path).load_state(), catalog)
	check(again.stage(ID).id == "the_table" and again.selection(ID, SCENE).cloth.option == "moss_linen" and again.picks_of(ID) == {"join": "occasion", "treat": "dreamcap_tea", "on_the_table": "clover_biscuit"}, "Leaving and coming back keeps the answers, the treat shared and the table")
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
	app.state.value.familiars = ["button"]
	app.store.save(app.state)
	app.show_page("Home", true)
	await settle()
	app.interact("button", Control.new())
	await settle()
	check(overlay_text(app).contains("setting something aside") or overlay_text(app).contains("neatly folded napkin"), "Tapping Button offers the tale, with Button alone: " + overlay_text(app).left(200))
	check(press(app, "TaleAccept_" + ID), "Listening")
	await settle()
	check(app.overlay.find_child("TaleOnward_" + ID, true, false) == null, "Straight into the invitation, with no page between")
	check(app.overlay.find_child("TaleAsk", true, false) != null and overlay_text(app).contains("Just the two of us"), "Button asks")
	check(press(app, "TaleAnswer_%s_join_love" % ID), "An answer is a button")
	await settle()
	check(overlay_text(app).contains("unfold the other napkin"), "Button's reply shows")
	app.close_overlay()
	app.interact("button", Control.new())
	await settle()
	check(app.overlay.find_child("TaleAsk", true, false) == null and overlay_text(app).contains("surprisingly long list"), "Coming back, it resumes after the answer")
	check(press(app, "TaleBeatNext_" + ID), "The list")
	await settle()
	check(overlay_text(app).contains("old recipe page"), "The story goes straight on, with no page between")
	app.close_overlay()
	app.show_page("Journal", true)
	await settle()
	var objective := " ".join(app.content.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text))
	check(objective.contains("Prepare something to share with Button"), "The objective is named on the journal's card")
	app.show_page("Home", true)
	await settle()
	app.close_overlay()
	app.interact("button", Control.new())
	await settle()
	check(overlay_text(app).contains("floury pawprint") and overlay_text(app).contains("What shall we prepare?"), "The recipe page, then the question")
	check(press(app, "TaleOption_%s_ember_truffle" % ID), "Choosing the truffle")
	await settle()
	check(overlay_text(app).contains("I can never get the halves quite equal"), "Button's reply")
	app.close_overlay()
	app.show_page("Journal", true)
	await settle()
	var card := " ".join(app.content.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text))
	check(card.contains("Make the Ember Truffle in Craft"), "The card says what to make, and that changing your mind is fine")
	app.state.value.offerings["ember_truffle"] = 1
	app.show_page("Journal", true)
	await settle()
	check(press(app, "TaleGive_%s_ember_truffle" % ID), "Sharing the truffle")
	await settle()
	check(int(app.state.value.offerings.ember_truffle) == 0 and overlay_text(app).contains("I was beginning to get hungry"), "One truffle shared, and Button's lines")
	app.close_overlay()
	app.interact("button", Control.new())
	await settle()
	check(overlay_text(app).contains("little cupboard") and overlay_text(app).contains("Would you help me choose?"), "The cupboard, then the table")
	var picture: Control = app.overlay.find_child("TaleScene_" + SCENE, true, false)
	check(picture != null and picture.get_child_count() == 4 and app.overlay.find_children("TaleSceneColour_*", "", true, false).is_empty(), "Four layers; no colour buttons")
	check(press(app, "TaleSceneOption_cloth_moss_linen"), "Choosing moss linen")
	await settle()
	var reaction: Label = app.overlay.find_child("TaleReaction", true, false)
	check(reaction != null and reaction.text.contains("forgiving of crumbs"), "Button reacts")
	check((app.overlay.find_child("TaleSceneOption_cloth_moss_linen", true, false) as Button).text.begins_with("✓"), "The choice is marked and shown at once")
	var saved := MoonTales.new(MoonSaveStore.new(app.catalog, app.save_path).load_state(), app.catalog)
	check(saved.selection(ID, SCENE).cloth.option == "moss_linen", "Each choice is saved as it is made")
	check(press(app, "TaleArrangeDone_" + ID), "That's it")
	await settle()
	check(overlay_text(app).contains("I'm glad I asked you"), "Button steps back")
	app.close_overlay()
	app.interact("button", Control.new())
	await settle()
	check(press(app, "TaleBeatNext_" + ID), "Button brings over the treat")
	await settle()
	check(press(app, "TaleBeatNext_" + ID), "Sitting down")
	await settle()
	check(overlay_text(app).contains("looking forward to this") and press(app, "TaleAnswer_%s_together_adventure" % ID), "Sharing a little imaginary adventure")
	await settle()
	check(overlay_text(app).contains("trading teaspoons for stories") and app.tales.active(ID), "The whole adventure is told before the ending")
	check(press(app, "TaleBeatNext_" + ID), "Carry on")
	await settle()
	check(app.tales.done(ID) and app.overlay.find_child("TaleScene_" + SCENE, true, false) != null and overlay_text(app).contains("I liked setting the table with you."), "The ending shows the table as set")
	app.close_overlay()
	app.show_page("Journal", true)
	await settle()
	check(press(app, "JournalMemories"), "Memories are one tap away")
	await settle()
	check(press(app, "TaleMemory_" + ID), "A finished tale can be remembered")
	await settle()
	check(app.overlay.find_child("TaleScene_" + SCENE, true, false) != null and overlay_text(app).contains("You shared an Ember Truffle") and overlay_text(app).contains("traveling merchant"), "The memory shows the table, the treat and the moment")
	var notes: int = app.state.value.wander.notes.size()
	var offerings: Dictionary = app.state.value.offerings.duplicate()
	app.close_overlay()
	var heard: Array = []
	for tap in 9:
		app.interact("button", Control.new())
		heard.append(str(app.toast.text))
	check(heard.any(func(text: String) -> bool: return text.contains("I ate the evidence") or text.contains("cups") or text.contains("merchant")), "Button mentions the gathering now and then: " + str(heard))
	check(heard.filter(func(text: String) -> bool: return text.contains("I ate the evidence") or text.contains("cups") or text.contains("merchant")).size() < 9, "Not every tap is about the tale")
	check(app.state.value.wander.notes.size() == notes and app.state.value.offerings == offerings, "Remembering and afterwords give and spend nothing")
	app.audio.stop_all()
	app.queue_free()
	await settle()
	clean("user://test-tale-expression-ui.json")
