extends SceneTree

# Hex: A Most Remarkable Accident (docs/tales/HEX_A_MOST_REMARKABLE_ACCIDENT.md).
# The approved words; every pair and way of asking, either way round; trying
# again and again; a name of the player's own; leaving at every moment and
# coming back; saves from before the story was rewritten; telling it again;
# and visiting the workbench afterwards. It cannot say whether any of it is
# a pleasure: only a person can.

const SAVE := "user://hex-stone.json"
const DOCUMENT := "res://docs/tales/HEX_A_MOST_REMARKABLE_ACCIDENT.md"
const PASS := "res://docs/tales/DIALOGUE_PASS_2.patch.json"
const ID := "hex_spell"
const X := "singing_stone"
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
	approved_words()
	every_combination()
	the_bench()
	names()
	never_nameless()
	choosing_again()
	same_for_everyone()
	older_saves()
	damaged_records()
	older_files()
	await at_the_bench()
	await every_moment_interrupted()
	await older_players()
	print("HEX AND THE STONE: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)

func fresh(home: Array = ["hex"]) -> MoonTales:
	var state := MoonState.new()
	state.value.tutorial = 6
	state.value.familiars = home.duplicate()
	return MoonTales.new(state, catalog)

func sound(tales: MoonTales) -> bool:
	return tales.valid_record(JSON.parse_string(JSON.stringify(tales.record())))

# Through a stage of conversation, answering `answers` or else the first.
func talk(tales: MoonTales, answers: Dictionary = {}, written: String = "") -> Dictionary:
	var said: Array = []
	for beat in tales.stage(ID).beats:
		said.append_array(tales.say(ID, beat.get("lines", [])))
		if not beat.has("options"): continue
		var result := tales.answer(ID, beat.id, str(answers.get(beat.id, beat.options[0].id)), written)
		check(result.ok, "%s can be answered: %s" % [beat.id, result.get("message", "")])
		said.append_array(result.get("lines", []))
	var onward := tales.advance(ID)
	check(onward.ok, "On from a conversation: " + str(onward.get("message", "")))
	return onward.merged({"said": said})

func to_the_bench(tales: MoonTales) -> void:
	check(tales.start(ID).ok, "Hex's tale begins")
	talk(tales)
	talk(tales)

func find(tales: MoonTales, first: String, second: String, method: String) -> Dictionary:
	for at in tales.bench(ID).beside:
		if at != "": tales.set_beside(ID, at)
	tales.set_beside(ID, first)
	tales.set_beside(ID, second)
	tales.encourage(ID, method)
	return tales.observe(ID)

# --- The words ---------------------------------------------------------------

func plain(text: String) -> String:
	for mark in [["“", "\""], ["”", "\""], ["’", "'"], ["\r", ""], ["\n", " "], ["*", ""]]: text = text.replace(mark[0], mark[1])
	return text

# The developer's second dialogue pass (December 23) replaced some of the
# document's lines; its replacements are approved words too.
func approved_pass() -> Array:
	var words: Array = []
	for op in JSON.parse_string(FileAccess.get_file_as_string(PASS)):
		if op.op == "replace": words.append(plain(str(op.value)))
	return words

func approved_words() -> void:
	var document := plain(FileAccess.get_file_as_string(DOCUMENT))
	check(document.length() > 5000, "The approved document is in the repository")
	var passed := approved_pass()
	check(passed.size() == 107, "The approved second pass is in the repository")
	var tale := MoonTales.find(ID)
	var experiment := MoonExperiments.def(X)
	var lines: Array = [tale.name]
	lines.append_array(tale.opening + tale.ending)
	for line in tale.afterwards: lines.append(MoonTales.line_text(line))
	for stage in tale.stages:
		for line in MoonTales.as_lines(stage.get("prompt", [])): lines.append(line)
		for beat in stage.get("beats", []):
			for line in beat.get("lines", []): lines.append(MoonTales.line_text(line))
			for option in beat.get("options", []):
				lines.append(option.text)
				for line in MoonTales.as_lines(option.reply): lines.append(line)
	for specimen in experiment.specimens: lines.append_array([specimen.name, specimen.about])
	for method in experiment.methods: lines.append(method.name)
	for found in experiment.phenomena: lines.append_array([found.name, found.description, found.reaction])
	lines.append_array(experiment.remarks.values() + [experiment.caption])
	for line in lines:
		var written := plain(str(line)).replace("{discovery:singing_stone.name}", "{name}")
		if written.begins_with("{discovery:"): continue
		check(document.contains(written) or passed.has(written), "As approved: " + str(line).left(80))
	check(tale.stages[1].title == "Investigate the unusual stone with Hex", "The journal's objective is the approved one")
	check(tale.requires == [{"kind": "familiar", "id": "hex"}], "Hex's arrival is all it waits for")
	check(not tale.stages.any(func(stage: Dictionary) -> bool: return stage.type in ["gather", "give", "arrange"]), "Nothing is fetched, brewed or given")
	check(tale.reward == {"palette": "spellspark", "light": "spellspark", "note": "hex_spell"}, "The keepsakes are the ones it always gave")

# --- Eighteen, both ways round ---------------------------------------------------

func every_combination() -> void:
	var experiment := MoonExperiments.def(X)
	var shapes := {}
	var sounds := {}
	var endings := {}
	var count := 0
	for found in experiment.phenomena:
		shapes[found.shape] = true
		sounds[found.sound] = true
		for method in experiment.methods:
			count += 1
			for turned in [false, true]:
				var pair: Array = found.of.duplicate()
				if turned: pair.reverse()
				var what := "%s, %s" % [" and ".join(pair), method.id]
				var tales := fresh()
				to_the_bench(tales)
				var before: Dictionary = tales.state.value.duplicate(true)
				var seen := find(tales, pair[0], pair[1], method.id)
				check(seen.ok and seen.phenomenon.id == found.id, what + ": does what that pair does")
				check(seen.remarks == {"before": experiment.remarks.first}, what + ": the first is a surprise")
				check(not tales.advance(ID).ok, what + ": nothing is chosen for the player")
				check(tales.keep_discovery(ID).remark == experiment.remarks.chosen and tales.is_kept(ID), what + ": can be remembered")
				before.tales = tales.state.value.tales
				check(before == tales.state.value, what + ": nothing is spent or given")
				check(sound(tales), what + ": a sound save")
				check(tales.advance(ID).ok, what + ": on to the notebook")
				talk(tales)
				var end := talk(tales)
				check(end.get("finished", false) and tales.done(ID), what + ": the tale ends")
				var kept := tales.discovery(ID, X)
				check(kept == {"beside": pair, "phenomenon": found.id, "method": method.id, "name": found.name}, what + ": all of it is remembered: " + str(kept))
				check(sound(tales), what + ": and is a sound memory")
				endings[JSON.stringify([end.rewards, tales.state.value.wander, tales.state.value.offerings, tales.state.value.dust, tales.state.value.inventory])] = true
				var again: Array = [tales.start(ID).ok, tales.advance(ID).ok]
				check(again == [false, false] and tales.state.value.wander.palettes.count("spellspark") == 1 and tales.state.value.wander.notes.count(ID) == 1, what + ": given once")
				# What Hex may say afterwards belongs to this one and no other.
				var after: Array = tales.afterwords("hex")
				var own: Array = MoonTales.find(ID).afterwards.filter(func(line: Variant) -> bool: return line is Dictionary and line["if"].get("is") == found.id).map(func(line: Dictionary) -> String: return line.text)
				check(after.size() == 4 and own.size() == 1 and own[0] in after, what + ": remembered in what Hex says")
	check(count == 18, "Eighteen ways: %d" % count)
	check(shapes.size() == 6 and sounds.size() == 6, "Six different pictures and six different sounds")
	check(endings.size() == 1, "No combination gives anything another does not: %d" % endings.size())

# --- The bench itself -------------------------------------------------------------

func the_bench() -> void:
	var tales := fresh()
	to_the_bench(tales)
	check(not tales.can_observe(ID) and not tales.observe(ID).ok and not tales.keep_discovery(ID).ok, "Nothing to see before anything is there")
	tales.set_beside(ID, "flame")
	tales.encourage(ID, "hum")
	check(not tales.can_observe(ID), "One thing is not two")
	check(not tales.set_beside(ID, "spoon").ok and not tales.encourage(ID, "shout").ok, "Only what Hex laid out")
	tales.set_beside(ID, "moss")
	check(tales.can_observe(ID) and tales.bench(ID).beside == ["flame", "moss"], "Two, side by side")
	tales.set_beside(ID, "crystal")
	check(tales.bench(ID).beside == ["crystal", "moss"], "A third takes the place of the first put there")
	tales.set_beside(ID, "flame")
	check(tales.bench(ID).beside == ["crystal", "flame"], "And the next, the other")
	tales.set_beside(ID, "crystal")
	check(tales.bench(ID).beside == ["", "flame"] and not tales.can_observe(ID), "Tapped again, it goes back")
	tales.set_beside(ID, "moonwater")
	# Again and again: the remarks come once each, nothing counts against anyone.
	var said: Array = []
	var always := true
	for times in 130:
		var seen := tales.observe(ID)
		always = always and seen.ok and seen.phenomenon.id == "rain_of_little_lanterns"
		said.append_array(seen.remarks.values())
		tales.try_again(ID)
		always = always and not tales.bench(ID).seen and tales.bench(ID).beside == ["moonwater", "flame"]
	check(always, "It happens every time, and trying again leaves everything where it is")
	check(said == [MoonExperiments.def(X).remarks.first, MoonExperiments.def(X).remarks.several], "Two remarks in a hundred and thirty tries: " + str(said))
	check(int(tales.bench(ID).times) == MoonExperiments.MAX_TIMES and sound(tales), "And the save stays small and sound")

# --- Names -------------------------------------------------------------------------

func chosen() -> MoonTales:
	var tales := fresh()
	to_the_bench(tales)
	find(tales, "flame", "crystal", "call")
	tales.keep_discovery(ID)
	tales.advance(ID)
	return tales

func names() -> void:
	for pair in [["Our Moss Friend", "Our Moss Friend"], ["  padded  ", "padded"], ["Très petit miracle ✨", "Très petit miracle ✨"], ["月の石", "月の石"], ["[b]Bold[/b] {friends} %s \\n", "[b]Bold[/b] {friends} %s \\n"],
			["{discovery:singing_stone.method}", "{discovery:singing_stone.method}"], ["a".repeat(40), "a".repeat(40)], ["<script>&amp;", "<script>&amp;"], ["{name}", "{name}"], ["💜", "💜"], ["1", "1"], ["“Quite” – 'so'!?", "“Quite” – 'so'!?"]]:
		var wanted: String = pair[1]
		var tales := chosen()
		var told := talk(tales, {"what_to_call_it": "own"}, pair[0])
		check(tales.discovery(ID, X).name == wanted, "“%s” is kept as it was written" % wanted)
		check("“%s. How lovely. That's what we'll call it, then.”" % wanted in told.said, "And Hex says it back exactly: " + str(told.said))
		var loaded: Variant = JSON.parse_string(JSON.stringify(tales.record()))
		check(tales.valid_record(loaded) and loaded.active[ID].discoveries[X].name == wanted, "And it survives being saved: " + wanted)
		talk(tales)
		check(tales.memory(ID).discovery.name == wanted and sound(tales), "And is remembered: " + wanted)
	for bad in ["", "   ", "\t", String.chr(0x200B), "a".repeat(41), "two\nlines", "turned" + String.chr(0x202E) + "round", String.chr(7) + "x" + String.chr(7) + "y"]:
		var tales := chosen()
		var before := JSON.stringify(tales.record())
		var refused := tales.answer(ID, "what_to_call_it", "own", bad)
		check(not refused.ok and not str(refused.message).is_empty() and JSON.stringify(tales.record()) == before, "Not a name, and nothing is changed: " + bad.c_escape())
		check(tales.answer(ID, "what_to_call_it", "our_wonder").ok and tales.discovery(ID, X).name == "Our Little Wonder", "The other names are still there after " + bad.c_escape())
	var asked := chosen()
	talk(asked, {"what_to_call_it": "intentional"})
	check(asked.discovery(ID, X).name == "The Extremely Intentional Accident", "The occasional joke")

# --- Another favourite ----------------------------------------------------------------

# However the naming is passed by, a finished story has a name and can be saved.
func never_nameless() -> void:
	var tales := fresh()
	to_the_bench(tales)
	check(find(tales, "flame", "moss", "hum").ok and tales.keep_discovery(ID).ok and tales.advance(ID).ok, "Something to write down")
	while tales.active(ID): check(tales.advance(ID).ok and sound(tales), "On, without answering")
	check(tales.done(ID) and sound(tales), "Finished, and a save may hold it")
	check(str(tales.discovery(ID, X).name) == str(MoonExperiments.phenomenon(MoonExperiments.def(X), "hearthbloom").name), "Called what it is")

func choosing_again() -> void:
	var tales := fresh()
	to_the_bench(tales)
	find(tales, "flame", "moss", "whisper")
	tales.keep_discovery(ID)
	var first := tales.discovery(ID, X).duplicate(true)
	find(tales, "crystal", "moss", "call")
	check(tales.discovery(ID, X) == first and not tales.is_kept(ID), "Seeing another changes nothing that was chosen")
	tales.encourage(ID, "hum")
	check(tales.discovery(ID, X) == first and not tales.keep_discovery(ID).ok, "Nor does setting one up, and it cannot be chosen unseen")
	tales.observe(ID)
	check(tales.keep_discovery(ID).ok and tales.discovery(ID, X) == {"beside": ["crystal", "moss"], "phenomenon": "singing_meadow", "method": "hum"}, "Only choosing it does")
	find(tales, "flame", "moss", "whisper")
	check(tales.advance(ID).ok and tales.discovery(ID, X).phenomenon == "singing_meadow", "The notebook gets what was chosen, not what is on the bench")

# --- Alone, or with everyone ------------------------------------------------------------

func same_for_everyone() -> void:
	var everyone: Array = catalog.section("familiars").map(func(entry: Dictionary) -> String: return str(entry.id))
	for home in [["hex"], ["button", "hex"], everyone, everyone.filter(func(id: String) -> bool: return id != "button")]:
		var tales := fresh(home)
		to_the_bench(tales)
		find(tales, "flame", "moss", "hum")
		tales.keep_discovery(ID)
		tales.advance(ID)
		var said: Array = talk(tales).said
		var button: bool = "button" in home
		check(("“It stayed there for nearly an entire evening. Button was very patient about it.”" in said) == button, "Button is remembered only by someone who knows Button")
		check(("“It stayed there for nearly an entire evening. I had to use a different spoon.”" in said) != button, "And otherwise it was another spoon")
		check(talk(tales).get("finished", false), "It ends with %d at home" % home.size())

# --- From before --------------------------------------------------------------------------

const OLD_DONE := {"picks": {"ingredient": "elixir", "cast": "sung"}}

func older_saves() -> void:
	# Finished in an earlier version: the same story, the same ending, the same
	# cauldron, and no experiment that never happened.
	for entry in [OLD_DONE, {"picks": {}}, {"picks": {"cast": "whisper"}}]:
		var tales := fresh(["button", "hex"])
		tales.record().done[ID] = entry.duplicate(true)
		var before := JSON.stringify(tales.state.value)
		check(sound(tales) and tales.tale(ID).name == "An Unfinished Spell", "An older memory is still that story: " + str(entry))
		check(not tales.memory(ID).ending.is_empty() and tales.memory(ID).discovery.is_empty() and tales.discovery(ID, X).is_empty(), "Nothing is made up for it")
		check(tales.practice_bench(ID).is_empty() and tales.begin_practice(ID), "The cauldron is still there")
		check(tales.afterwords("hex").all(func(line: String) -> bool: return not "stone" in line), "Nobody remembers a stone")
		check(JSON.stringify(tales.state.value) == before, "Reading it changes nothing")
		check(not tales.start(ID).ok, "And it cannot be begun for another reward")
	# Half-way through: the story they began, to its own end.
	for stage in ["clues", "ingredient", "brew", "cast"]:
		var tales := fresh()
		tales.record().active[ID] = {"stage": stage, "picks": {} if stage in ["clues", "ingredient"] else {"ingredient": "elixir"}}
		check(sound(tales) and tales.stage(ID).id == stage, "Still at " + stage)
		tales.state.value.wander.found = ["ruins_scorch", "ruins_crystals"]
		tales.state.value.offerings["ghostlight_elixir"] = 1
		for step in [["clues", ""], ["ingredient", "elixir"], ["brew", ""], ["cast", "sung"]]:
			if tales.active(ID) and tales.stage(ID).id == step[0]: check(tales.advance(ID, step[1]).ok, "%s: on from %s" % [stage, step[0]])
		check(tales.done(ID) and sound(tales) and tales.tale(ID).get("edition") == "an_unfinished_spell" and tales.record().done[ID].picks == OLD_DONE.picks, stage + ": ends as it would have")
		check(tales.state.value.wander.palettes.count("spellspark") == 1, stage + ": and gives what it always gave")
	# Offered but never begun: the new one.
	check(fresh().tale(ID).name == "A Most Remarkable Accident", "Anyone who has not begun hears the new story")

func damaged_records() -> void:
	var tales := fresh()
	var good := {"beside": ["flame", "moss"], "phenomenon": "hearthbloom", "method": "hum", "name": "Ours"}
	check(tales.valid_record({"active": {}, "done": {ID: {"picks": {}, "discoveries": {X: good}}}}), "A sound one is accepted")
	for change in [{"beside": ["flame", "flame"]}, {"beside": ["flame"]}, {"beside": ["flame", 3]}, {"beside": "flame"}, {"phenomenon": "singing_meadow"}, {"phenomenon": 4}, {"method": "shout"}, {"name": ""}, {"name": "a".repeat(41)}, {"name": 7}, {"name": "two\nlines"}, {"extra": 1}]:
		check(not tales.valid_record({"active": {}, "done": {ID: {"picks": {}, "discoveries": {X: good.merged(change, true)}}}}), "Refused: " + str(change))
	var unnamed := good.duplicate()
	unnamed.erase("name")
	check(not tales.valid_record({"active": {}, "done": {ID: {"picks": {}, "discoveries": {X: unnamed}}}}), "A finished one has a name")
	check(tales.valid_record({"active": {ID: {"stage": "the_notebook", "picks": {}, "discoveries": {X: unnamed}}}, "done": {}}), "One being written down may not yet")
	check(not tales.valid_record({"active": {ID: {"stage": "the_notebook", "picks": {}}}, "done": {}}), "The notebook needs something to write about")
	check(not tales.valid_record({"active": {}, "done": {"button_table": {"picks": {}, "discoveries": {X: good}}}}), "Button found no such thing")
	check(not tales.valid_record({"active": {}, "done": {ID: OLD_DONE.merged({"discoveries": {X: good}})}}), "Two stories are not mixed")
	var bench := {"beside": ["flame", "moss"], "next": 0.0, "method": "hum", "seen": true, "times": 4.0}
	check(tales.valid_record({"active": {ID: {"stage": "the_experiment", "picks": {}, "benches": {X: bench}}}, "done": {}}), "A bench as JSON hands it back")
	for change in [{"beside": ["", ""]}, {"method": ""}, {"method": "shout"}, {"next": 2}, {"next": 0.5}, {"times": -1}, {"times": INF}, {"times": 100}, {"seen": 1}, {"beside": ["moss", "moss"]}, {"extra": 1}]:
		check(not tales.valid_record({"active": {ID: {"stage": "the_experiment", "picks": {}, "benches": {X: bench.merged(change, true)}}}, "done": {}}), "Refused: " + str(change))

# A file written by an earlier version, byte for byte.
func older_files() -> void:
	for record in [{"active": {}, "done": {ID: OLD_DONE}}, {"active": {ID: {"stage": "brew", "picks": {"ingredient": "elixir"}}}, "done": {}}]:
		clean(SAVE)
		var value: Dictionary = MoonState.new().value
		value.tutorial = 6
		value.familiars = ["button", "hex"]
		value.wander.palettes = ["spellspark"] if record.active.is_empty() else []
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
		check(store.save(state), "It can go on being saved")
		var again := MoonSaveStore.new(catalog, SAVE).load_state()
		check(again.value.tales == state.value.tales and again.value.wander.palettes == value.wander.palettes, "And keeps every keepsake")
	clean(SAVE)

# --- In the game ---------------------------------------------------------------------------------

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

func on_show(node_name: String) -> bool:
	return here(node_name) != null and (here(node_name) as Control).is_visible_in_tree()

func press(node_name: String) -> void:
	var button := here(node_name) as BaseButton
	if button == null: button = app.content.find_child(node_name, true, false) as BaseButton
	check(button != null and not button.disabled and button.is_visible_in_tree(), "There is a working %s" % node_name)
	if button != null: button.pressed.emit()
	await settle()

func ways_on() -> Array:
	if not is_instance_valid(app.overlay) or app.overlay.is_queued_for_deletion(): return []
	return app.overlay.find_children("Tale*", "BaseButton", true, false)

func saved() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(SAVE))

func words() -> String:
	if not is_instance_valid(app.overlay): return ""
	return "\n".join(app.overlay.find_children("*", "Label", true, false).filter(func(label: Label) -> bool: return label.is_visible_in_tree()).map(func(label: Label) -> String: return label.text))

func at_the_bench() -> void:
	root.size = Vector2i(540, 960)
	await begin(["hex"])
	app.interact("hex", Control.new())
	await settle()
	check(words().contains("There's something I'd like you to hear."), "Tapping Hex begins it")
	await press("TaleAccept_" + ID)
	for tap in 40:
		if here("Workbench") != null: break
		var found := ways_on()
		check(not found.is_empty(), "There is always a way on")
		if found.is_empty(): return
		found[0].pressed.emit()
		await settle()
	check(here("Workbench") != null and words().contains("Choose whichever you find most interesting."), "The workbench opens")
	if here("Workbench") == null: return
	var picture := here("WorkbenchPicture") as MoonWorkbenchPicture
	check((here("ObserveStone") as Button).disabled, "Nothing to observe yet")
	await press("Specimen_flame")
	await press("Specimen_moss")
	check((here("ObserveStone") as Button).disabled and picture.beside == ["flame", "moss"], "Two specimens beside the stone")
	await press("Method_call")
	check(saved().tales.active[ID].benches[X].beside == ["flame", "moss"], "Saved as it is put down")
	await press("ObserveStone")
	check(words().contains("The Hearthbloom") and words().contains("Oh, I wasn't expecting that at all.") and words().contains("Imagine a whole garden of these."), "What happens, and what Hex makes of it")
	check(picture.shape == "bloom" and picture.manner == "call" and here("WorkbenchPicture") == picture, "The same picture, with something happening in it")
	check(not on_show("OpenNotebook"), "The notebook waits for a choice")
	var clock := picture.clock
	await settle(4)
	check(picture.clock > clock, "It moves")
	await press("TryAgain")
	check(picture.shape == "" and words().contains("Leave the notebook open."), "And can be tried again")
	await press("ObserveStone")
	await press("RememberDiscovery")
	check(words().contains("I'd quite like to remember it too.") and saved().tales.active[ID].discoveries[X].phenomenon == "hearthbloom", "Chosen, and saved")
	await press("Specimen_crystal")
	check(on_show("OpenNotebook") and words().contains("For the notebook: The Hearthbloom."), "The choice stays in sight while something else is tried")
	check(saved().tales.active[ID].discoveries[X].phenomenon == "hearthbloom", "And stays chosen")
	# As the painted bench is: four by three, never stretched to another shape.
	var bench: Dictionary = MoonExperiments.def(X).bench
	check(bench.canvas == [1280.0, 960.0] and absf(picture.size.x / picture.size.y - bench.canvas[0] / bench.canvas[1]) < 0.02, "Four by three, as painted: " + str(picture.size))
	for node in [here("Specimen_flame"), here("Method_whisper"), here("TryAgain"), here("ObserveStone"), here("OpenNotebook")]:
		check((node as Control).get_combined_minimum_size().y >= 56, "%s is big enough for a thumb" % node.name)
	await press("OpenNotebook")
	check(app.tales.stage(ID).id == "the_notebook", "The notebook opens")
	for tap in 4:
		if here("TaleBeatNext_" + ID) != null: await press("TaleBeatNext_" + ID)
	await press("TaleAnswer_%s_what_to_call_it_own" % ID)
	check(here("DiscoveryNameField") != null and words().contains("What did you have in mind?"), "Hex waits to hear it")
	await press("DiscoveryNameDone")
	check(on_show("DiscoveryNameRefused") and here("DiscoveryNameField") != null, "Nothing written: said kindly, and still here")
	await press("DiscoveryNameBack")
	check(here("TaleAnswer_%s_what_to_call_it_our_wonder" % ID) != null, "The other names are one tap back")
	await press("TaleAnswer_%s_what_to_call_it_own" % ID)
	(here("DiscoveryNameField") as LineEdit).text = " [i]Ember[/i] & {friends} "
	await press("DiscoveryNameDone")
	check(words().contains("“[i]Ember[/i] & {friends}. How lovely."), "Said back exactly as written: " + words().left(200))
	check(here("NotebookName") != null and (here("NotebookName") as Label).text == "[i]Ember[/i] & {friends}" and words().contains("Observed in the company of the Keeper.") and words().contains("We called to it."), "And written in the notebook")
	await settle(4)
	var page := here("NotebookPage") as Control
	for line in ["NotebookName", "NotebookCaption"]: check(page.size.y > 300 and page.get_global_rect().grow(1).encloses((here(line) as Control).get_global_rect()), "%s is on the page: %s in %s" % [line, (here(line) as Control).get_global_rect(), page.get_global_rect()])
	for tap in 20:
		if app.tales.done(ID) or ways_on().is_empty(): break
		ways_on()[0].pressed.emit()
		await settle()
	check(app.tales.done(ID) and here("TaleReward") != null and words().contains("Oh, now what?") and here("NotebookPage") != null, "The ending, with the page")
	check(saved().tales.done[ID].discoveries[X].name == "[i]Ember[/i] & {friends}", "Saved with its name")
	app.close_overlay()
	await settle()
	# Afterwards: the workbench is open to anybody who wants it.
	var before := JSON.stringify(app.state.value)
	var file := FileAccess.get_file_as_string(SAVE)
	app.tales_view.practise_with(ID)
	await settle()
	check(here("Workbench") != null and (here("WorkbenchPicture") as MoonWorkbenchPicture).beside == ["flame", "moss"], "Everything is where it was left")
	await press("ObserveStone")
	check(not words().contains("I wasn't expecting that"), "Nobody pretends it is the first time")
	for at in ["Specimen_crystal", "ObserveStone", "TryAgain", "Method_whisper", "ObserveStone", "Specimen_flame", "ObserveStone"]: await press(at)
	check(on_show("WorkbenchPhenomenon"), "It all still happens")
	check(here("RememberDiscovery") == null and not on_show("OpenNotebook"), "And nothing asks to be replaced")
	check(JSON.stringify(app.state.value) == before and FileAccess.get_file_as_string(SAVE) == file, "Nothing is spent, given, changed or saved")
	app.close_overlay()
	app.tales_view.remember(ID)
	await settle()
	check(words().contains("[i]Ember[/i] & {friends}") and words().contains("The Hearthbloom"), "The memory is the player's own page")
	# With motion reduced: everything there, and nothing moving.
	app.state.value.settings.reduced_motion = true
	app.tales_view.practise_with(ID)
	await settle()
	await press("ObserveStone")
	var quiet := here("WorkbenchPicture") as MoonWorkbenchPicture
	var held := quiet.clock
	await settle(5)
	check(quiet.still and quiet.clock == held and quiet.since() == MoonWorkbenchPicture.STILL_MOMENT and quiet.shape != "", "Reduced motion shows one still moment")
	app.close_overlay()

# The whole tale, put away and opened again after every single tap.
func every_moment_interrupted() -> void:
	await begin(["button", "hex"])
	app.tales_view.open(ID)
	await settle()
	await press("TaleAccept_" + ID)
	var plan := ["Specimen_moonwater", "Specimen_crystal", "Method_hum", "ObserveStone", "RememberDiscovery", "OpenNotebook"]
	var taps := 0
	var hesitated := false
	while app.tales.active(ID) and taps < 60:
		taps += 1
		var before: Variant = JSON.parse_string(JSON.stringify(app.state.value))
		app.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		await open()
		check(JSON.parse_string(JSON.stringify(app.state.value)) == before, "Tap %d: everything is as it was left" % taps)
		app.tales_view.open(ID)
		await settle()
		# What is only read is read again, to the next thing that is asked.
		for page in 8:
			if here("TaleBeatNext_" + ID) == null: break
			await press("TaleBeatNext_" + ID)
		if here("Workbench") != null:
			if plan.is_empty(): break
			await press(plan.pop_front())
			continue
		var found := ways_on()
		check(not found.is_empty() or not app.tales.active(ID), "Tap %d: there is a way on" % taps)
		if found.is_empty(): break
		# Into the writing of a name once, and gone before it is written.
		var own: Array = found.filter(func(node: Node) -> bool: return str(node.name).ends_with("_own"))
		if not own.is_empty() and not hesitated:
			hesitated = true
			own[0].pressed.emit()
			await settle()
			check(here("DiscoveryNameField") != null, "Writing a name")
			continue
		found[0].pressed.emit()
		await settle()
	check(app.tales.done(ID) and app.tales.discovery(ID, X) == {"beside": ["moonwater", "crystal"], "phenomenon": "moons_echo", "method": "hum", "name": "The Moon's Echo"}, "Told to its end in %d sittings: %s" % [taps, str(app.tales.discovery(ID, X))])
	check(hesitated and app.state.value.wander.notes.count(ID) == 1, "And given once")

# Somebody who finished the first telling, and hears the new one.
func older_players() -> void:
	await begin(["button", "hex"], {"active": {}, "done": {ID: OLD_DONE}})
	app.state.value.wander.palettes = ["spellspark"]
	app.state.value.wander.notes = [ID]
	app.store.save(app.state)
	var before := JSON.stringify(app.state.value)
	app.tales_view.remember(ID)
	await settle()
	check(words().contains("An Unfinished Spell") and here("MemoryTellAgain") != null and (here("MemoryTellAgain") as Button).text == "Hear the new story", "The old memory, and an invitation")
	await press("MemoryTellAgain")
	check(words().contains("stays as it is unless you choose otherwise"), "It says what will happen to the memory")
	await press("TellingBegin_" + ID)
	var telling: MoonTellingView = app.tales_view.tellings[ID]
	check(telling.domain.tale(ID).name == "A Most Remarkable Accident", "The new story")
	await press("DialogAction")
	check(JSON.stringify(app.state.value) == before, "Left half-way, nothing has changed")
	# Told to the end, and not kept; then kept.
	for keep in [false, true]:
		var paper: MoonTelling = telling.domain
		paper.begin_again()
		for stage in 2: talk(paper)
		find(paper, "moonwater", "moss", "whisper")
		paper.keep_discovery(ID)
		paper.advance(ID)
		talk(paper)
		talk(paper)
		check(JSON.stringify(app.state.value) == before, "Told again on paper only")
		if keep: check(paper.replace_memory(app.tales).ok and app.store.save(app.state), "Kept when asked")
	check(app.tales.discovery(ID, X).phenomenon == "floating_garden" and app.tales.tale(ID).name == "A Most Remarkable Accident", "The memory is the new one")
	check(app.state.value.wander.palettes == ["spellspark"] and app.state.value.wander.notes == [ID], "And nothing is given a second time")
	check(app.store.valid(saved()), "All of it sound")
	await put_away()
	clean(SAVE)
