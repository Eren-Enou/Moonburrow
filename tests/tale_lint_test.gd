extends SceneTree

# The consistency checks for Familiar Tales (tools/authoring/tale_lint.gd):
# every tale in the game passes, and a tale written with one of each mistake
# is caught for each of them. This checks logic, references and pictures. It
# does not, and cannot, say that a story is any good.

const Walker := preload("res://tools/authoring/tale_walker.gd")
const Lint := preload("res://tools/authoring/tale_lint.gd")
var checks := 0
var failures := 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

# A small, sound tale to break in different ways.
func sound() -> Dictionary:
	return JSON.parse_string("""{
		"id": "test_tale", "familiar": "nyx", "name": "A Test", "offer": "Nyx has something.",
		"requires": [{"kind": "familiar", "id": "nyx"}], "opening": ["Nyx is here."], "accept": "Listen",
		"stages": [
			{"id": "ask", "type": "conversation", "title": "Talk", "beats": [
				{"lines": ["A line."]},
				{"id": "which", "ask": "Which one?", "options": [
					{"id": "near", "text": "The near one", "reply": "The near one, then."},
					{"id": "far", "text": "The far one", "reply": "The far one, then."}]}]},
			{"id": "last", "type": "conversation", "title": "Sit", "beats": [{"lines": [
				{"text": "It was the near one.", "if": {"choice": "which", "is": "near"}},
				{"text": "It was the far one.", "if": {"choice": "which", "is": "far"}}]}]}],
		"ending": ["That was that."], "memory": ["You chose {choice:which}."],
		"reward": {"palette": "test_colour"}}""")

# What the checks say of the sound tale with one thing changed.
func found(change: Callable, level: String) -> Array:
	var item := sound()
	change.call(item)
	MoonTales.shared = {}
	var whole: Dictionary = MoonTales.shared_data().duplicate(true)
	whole.tales.append(item)
	MoonTales.shared = whole
	MoonWandering.shared_data().palettes["test_colour"] = {"name": "Test", "rgba": [0.5, 0.5, 0.5, 1.0]}
	var lint: RefCounted = Lint.new()
	var all: Dictionary = lint.all("test_tale")
	MoonTales.shared = {}
	var heard: Array = all[""][level].duplicate()
	if all.has("test_tale"): heard.append_array(all.test_tale[level])
	return heard

func catches(label: String, level: String, words: String, change: Callable) -> void:
	var heard := found(change, level)
	check(heard.any(func(line: String) -> bool: return words in line), "%s is noticed: %s" % [label, str(heard).left(400)])

func _initialize() -> void:
	var lint: RefCounted = Lint.new()
	var all: Dictionary = lint.all()
	for id in all:
		check(all[id].errors.is_empty(), "%s has no faults: %s" % [id if not id.is_empty() else "The file", str(all[id].errors)])
	# Every tale walks to an end from every stage, as the preview starts it.
	var walker := Walker.new()
	for item in MoonTales.shared_data().tales:
		for stage in item.stages:
			var pages: Array = walker.read(item.id, [item.familiar], [], {}, stage.id)
			check(not pages.is_empty() and pages.back()[0] != "stuck" and pages.any(func(page: Array) -> bool: return page == ["stage", "Remembered"]), "%s can be read from %s" % [item.id, stage.id])
		check(Walker.arrangements({}).size() == 1, "No scene is one arrangement")
	# Every arrangement of every scene can be kept, remembered and drawn.
	var drawn := 0
	for item in MoonTales.shared_data().tales:
		var scenes: Array = item.stages.filter(func(stage: Dictionary) -> bool: return stage.has("scene")).map(func(stage: Dictionary) -> String: return str(stage.scene))
		for scene_id in scenes:
			var tales := walker.household([item.familiar], [item.id])
			for arrangement in Walker.arrangements(MoonTales.scene_def(scene_id), true):
				tales.record().done[item.id].scenes = {scene_id: arrangement}
				drawn += 1
				# The walker's Keepers wear its own review looks; the save store checks real ones.
				check(tales.valid_record(tales.record(), func(appearance: Variant) -> bool: return appearance is Dictionary and not appearance.is_empty()) and tales.scene_layers(item.id, scene_id).all(func(layer: Dictionary) -> bool: return layer.has("keeper") or ResourceLoader.exists(str(layer.art))) and not tales.memory(item.id).ending.is_empty(), "%s as %s" % [scene_id, str(arrangement)])
		# And everything that can be found at a workbench can be kept.
		for stage in item.stages.filter(func(entry: Dictionary) -> bool: return entry.type == "experiment"):
			for way in Walker.experiments(str(stage.experiment)):
				var kept := walker.household([item.familiar], [item.id])
				kept.record().done[item.id].discoveries = {stage.experiment: way.merged({"name": "Ours"})}
				check(kept.valid_record(kept.record()) and not kept.memory(item.id).ending.is_empty(), "%s by %s is remembered" % [way.phenomenon, way.method])
	check(drawn >= 27, "Every table was set")

	check(found(func(_item: Dictionary) -> void: pass, "errors").is_empty(), "The sound tale is sound: " + str(found(func(_item: Dictionary) -> void: pass, "errors")))
	catches("a line nobody can hear", "errors", "never said", func(item: Dictionary) -> void:
		item.stages[0].beats[0].lines.append({"text": "Too early.", "if": {"choice": "which", "is": "far"}}))
	catches("a part nobody reaches", "errors", "never reached", func(item: Dictionary) -> void:
		item.stages[1]["if"] = {"all": [{"choice": "which", "is": "near"}, {"choice": "which", "is": "far"}]})
	catches("a picture that is not there", "errors", "picture", func(item: Dictionary) -> void: item.stages[0].beats[0]["picture"] = "res://assets/tales/nowhere.png")
	catches("a question nobody asked", "errors", "test_tale", func(item: Dictionary) -> void: item.ending.append({"text": "Hm.", "if": {"choice": "when", "is": "now"}}))
	catches("a friend who does not exist", "errors", "test_tale", func(item: Dictionary) -> void: item.ending.append({"text": "Hm.", "if": {"home": "norbert"}}))
	catches("the same id twice", "errors", "duplicate", func(item: Dictionary) -> void: item.stages[1].id = "ask")
	catches("the same question twice", "errors", "twice", func(item: Dictionary) -> void: item.stages[1].beats[0].merge({"id": "which", "ask": "Again?", "options": item.stages[0].beats[1].options.duplicate(true)}))
	catches("a reward already given elsewhere", "errors", "both give", func(item: Dictionary) -> void: item.reward = {"note": "button_supper"})
	catches("a callback to an answer that may be missing", "errors", "says nothing for", func(item: Dictionary) -> void:
		item.stages[0].beats[1]["if"] = {"home": "morel"})
	catches("a friend who may be away", "warnings", "mentions Morel", func(item: Dictionary) -> void: item.ending.append("Morel waves."))
	check(not found(func(item: Dictionary) -> void: item.ending.append({"text": "Morel waves.", "if": {"home": "morel"}}), "warnings").any(func(line: String) -> bool: return "Morel" in line), "But not when the line waits for them")
	catches("a long passage", "warnings", "long passage", func(item: Dictionary) -> void: item.ending.append("A word and another word. ".repeat(12)))
	catches("two answers with one reply", "warnings", "same reply", func(item: Dictionary) -> void: item.stages[0].beats[1].options[1].reply = item.stages[0].beats[1].options[0].reply)
	catches("an answer that sometimes meets silence", "warnings", "only sometimes", func(item: Dictionary) -> void: item.stages[0].beats[1].options[1].reply = [{"text": "Morel nods.", "if": {"home": "morel"}}])
	catches("a tale that needs someone else", "warnings", "as well as", func(item: Dictionary) -> void: item.requires.append({"kind": "familiar", "id": "hex"}))
	catches("an errand without a hint", "warnings", "without a hint", func(item: Dictionary) -> void:
		item.stages.insert(1, {"id": "bring", "type": "give", "title": "Bring tea", "offerings": ["dreamcap_tea"], "lines": ["Thank you."]}))
	catches("an answer never mentioned again", "notes", "never mentioned", func(item: Dictionary) -> void:
		item.memory = ["It happened."]
		item.stages[1].beats[0].lines = ["And so."])
	print("TALE LINT: %d checks; %d failures; logic and references only, not literary quality" % [checks, failures])
	quit(1 if failures else 0)
