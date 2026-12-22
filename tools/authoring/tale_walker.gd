extends RefCounted

# Tells a tale in every possible way, without a window. The stages, words and
# tests are the game's own (MoonTelling); this only answers the questions and
# writes down what was said. Used by tale_preview.gd, tale_lint.gd and
# tests/tale_lint_test.gd; nothing here is part of the game.

const MAX_TELLINGS := 20000
const OWN_NAME := "Something of our own"  # written wherever a tale asks for a name
const KEEPER := "00000000000000000000000000000001"  # the one Keeper of every preview
const UNNAMED_KEEPER := "00000000000000000000000000000002"  # a Keeper never given a name

# Notes what is said, and any placeholder that came out empty.
class Listener extends MoonTelling:
	var heard := {}      # line as written -> times said
	var empty := {}      # line as written -> the placeholder with nothing in it
	var spoken: Array = []  # [speaker or kind, text] since last emptied

	func say(id: String, lines: Array) -> Array:
		for line in lines:
			if line is Dictionary and line.has("if") and not line_holds(id, line["if"]): continue
			note(id, line)
		return super(id, lines)

	func note(id: String, line: Variant) -> void:
		var key := key_of(line)
		heard[key] = int(heard.get(key, 0)) + 1
		for found in RegEx.create_from_string(MoonTales.PLACEHOLDER).search_all(MoonTales.line_text(line)):
			if format_line(id, found.get_string()).strip_edges().is_empty(): empty[key] = found.get_string()

	static func key_of(line: Variant) -> String:
		return JSON.stringify(line)

var catalog := MoonCatalog.new()

# A draft added to the game's tales for this run only: {"tales": [...],
# "scenes": [...]}. A tale or scene with a known id takes its place. Rewards
# and pictures that do not exist yet get a stand-in, so the story can be read
# before they do; `standing_in` says which.
const STAND_IN := "res://assets/tales/placeholder/hex_cauldron/cauldron.svg"
static var standing_in: Array = []

static func use_draft(path: String) -> String:
	var text := FileAccess.get_file_as_string(path)
	var draft: Variant = JSON.parse_string(text)
	if not draft is Dictionary or not draft.get("tales") is Array: return "%s is not a tale file: it needs a \"tales\" list." % path
	var whole: Dictionary = MoonTales.shared_data().duplicate(true)
	for kind in ["tales", "scenes"]:
		for item in draft.get(kind, []):
			whole[kind] = whole.get(kind, []).filter(func(entry: Dictionary) -> bool: return entry.get("id") != item.get("id"))
			whole[kind].append(pictured(item))
	for item in draft.tales: lend_reward(whole.tales.filter(func(entry: Dictionary) -> bool: return entry.get("id") == item.get("id"))[0])
	MoonTales.shared = whole
	return ""

# The same content with every missing picture replaced.
static func pictured(value: Variant) -> Variant:
	if value is Array: return value.map(pictured)
	if value is Dictionary:
		var result := {}
		for key in value: result[key] = pictured(value[key])
		return result
	if value is String and value.begins_with("res://") and not ResourceLoader.exists(value):
		standing_in.append("picture still to make: " + value)
		return STAND_IN
	return value

static func lend_reward(item: Dictionary) -> void:
	var reward: Dictionary = item.get("reward", {})
	var wandering := MoonWandering.shared_data()
	for kind in reward.keys():
		var id := str(reward[kind])
		var known := true
		match str(kind):
			"palette": known = wandering.palettes.has(id)
			"note": known = wandering.notes.any(func(note: Dictionary) -> bool: return note.id == id)
			"light": known = not MoonSanctuary.new().atmosphere(id).is_empty()
			"look": known = not MoonWardrobe.new().look(id).is_empty()
		if known: continue
		standing_in.append("reward still to make: %s %s" % [kind, id])
		reward.erase(kind)
	if reward.is_empty():
		wandering.notes.append({"id": "preview_" + str(item.id), "familiar": str(item.familiar), "text": "A story still to be written."})
		item["reward"] = {"note": "preview_" + str(item.id)}

func friends() -> Array:
	return catalog.section("familiars").map(func(entry: Dictionary) -> String: return str(entry.id))

# A sanctuary where these friends live, these tales are finished and one
# Keeper is in the sketchbook. Nothing else has happened.
func household(home: Array, finished: Array = []) -> MoonTales:
	var state := MoonState.new()
	state.value.tutorial = 6
	state.value.familiars = home.duplicate()
	var keepers := MoonKeeperCatalog.new()
	state.value.atelier.keeper_designs.append({"id": KEEPER, "name": "Ash", "notes": "", "revision": 1, "appearance": keepers.data.review_looks[0].appearance.duplicate(true)})
	# And one never given a name, for lines that read a name out.
	state.value.atelier.keeper_designs.append({"id": UNNAMED_KEEPER, "name": "", "notes": "", "revision": 1, "appearance": keepers.data.review_looks[1 % keepers.data.review_looks.size()].appearance.duplicate(true)})
	var tales := MoonTales.new(state, catalog)
	for id in finished:
		if not MoonTales.find(id).is_empty(): tales.record().done[id] = finished_record(MoonTales.find(id))
	return tales

# How a finished tale is remembered when nobody says otherwise: the first
# answer that moves on, every time.
static func finished_record(item: Dictionary) -> Dictionary:
	var picks := {}
	for choice_id in MoonTales.choice_ids(item):
		var options: Array = MoonTales.choice_entry(item, choice_id).options.filter(func(option: Dictionary) -> bool: return option.get("advance", true))
		if not options.is_empty(): picks[choice_id] = options[0].id
	var result := {"picks": picks}
	var scene_id := str(item.get("ending_scene", ""))
	if not scene_id.is_empty():
		var chosen := {}
		for category in MoonTales.scene_def(scene_id).get("categories", []): chosen[category.id] = MoonTales.default_selection(category)
		result["scenes"] = {scene_id: chosen}
	for stage in item.stages:
		if stage.type == "keeper":
			if not result.has("keepers"): result["keepers"] = {}
			result.keepers[stage.id] = {"id": KEEPER, "name": "Ash", "appearance": MoonKeeperCatalog.new().data.review_looks[0].appearance.duplicate(true)}
		if stage.type == "name":
			if not result.has("names"): result["names"] = {}
			result.names[stage.id] = str(stage.suggestions[0])
		if stage.type == "experiment":
			if not result.has("discoveries"): result["discoveries"] = {}
			result.discoveries[stage.experiment] = discovered(str(stage.experiment))
	return result

# What a tale keeps from an experiment when nobody says otherwise: the first
# two specimens and the first way, or the phenomenon and way asked for
# ("hearthbloom" or "hearthbloom/call").
static func discovered(experiment_id: String, asked: String = "", named: bool = true) -> Dictionary:
	var ways := experiments(experiment_id)
	for way in ways:
		if asked in [way.phenomenon, "%s/%s" % [way.phenomenon, way.method]]: return way.merged({"name": MoonExperiments.word(MoonExperiments.def(experiment_id), way, "phenomenon")}) if named else way
	return ways[0].merged({"name": MoonExperiments.word(MoonExperiments.def(experiment_id), ways[0], "phenomenon")}) if named else ways[0]

# Everything that can be found: [{beside, phenomenon, method}, ...].
static func experiments(experiment_id: String) -> Array:
	var experiment := MoonExperiments.def(experiment_id)
	var result: Array = []
	for found in experiment.phenomena:
		for method in experiment.methods: result.append({"beside": found.of.duplicate(), "phenomenon": str(found.id), "method": str(method.id)})
	return result

# Tries one of them at the bench as a player would, and chooses it.
static func try_out(tales: MoonTales, id: String, way: Dictionary) -> Array:
	var said: Array = []
	for at in tales.bench(id).beside:
		if at != "": tales.set_beside(id, at)
	for at in way.beside: tales.set_beside(id, at)
	tales.encourage(id, way.method)
	var seen := tales.observe(id)
	if not seen.ok: return []
	if seen.remarks.has("before"): said.append(seen.remarks.before)
	said.append_array([seen.phenomenon.name, seen.phenomenon.description, seen.phenomenon.reaction])
	said.append(tales.keep_discovery(id).remark)
	return said

# Every way to arrange a scene: [{category: {option, color}}, ...]. Colours
# are tried one by one, not multiplied, unless `colours` is true.
static func arrangements(scene: Dictionary, colours: bool = false) -> Array:
	var all: Array = [{}]
	for category in scene.get("categories", []):
		var grown: Array = []
		var tints: Array = category.get("colors", []) if not category.get("colors", []).is_empty() else [{"id": ""}]
		if not colours: tints = tints.slice(0, 1)
		for chosen in all:
			for option in category.options:
				for tint in tints: grown.append(chosen.merged({category.id: {"option": option.id, "color": str(tint.id)}}))
		all = grown
	return all

# What can be done at the current stage or beat: [[kind, value], ...].
func moves(telling: MoonTelling, id: String, beat: int) -> Array:
	var current := telling.stage(id)
	var skip: Array = [["pass", ""]] if current.get("optional", false) else []
	match str(current.get("type", "")):
		"talk", "gather": return [["advance", ""]] + skip
		"give": return current.offerings.map(func(offering: String) -> Array: return ["advance", offering]) + skip
		"choose": return current.options.map(func(option: Dictionary) -> Array: return ["advance" if option.get("advance", true) else "miss", option.id])
		"keeper": return telling.state.value.atelier.keeper_designs.slice(0, 2).map(func(keeper: Dictionary) -> Array: return ["advance", keeper.id]) + skip
		"name": return [["advance", str(current.suggestions[0])]] + skip
		"arrange":
			var ways := arrangements(MoonTales.scene_def(str(current.scene)))
			return ways.map(func(chosen: Dictionary) -> Array: return ["arrange", chosen])
		"experiment": return experiments(str(current.experiment)).map(func(way: Dictionary) -> Array: return ["experiment", way])
		"stars": return current.options.map(func(option: Dictionary) -> Array: return ["sky", option.id])
		"conversation":
			var at := telling.next_beat(id, beat)
			if at >= current.beats.size(): return [["advance", ""]]
			if not current.beats[at].has("options"): return [["beat", at]]
			return current.beats[at].options.map(func(option: Dictionary) -> Array: return ["answer", [at, option.id]])
	return []

# What of a telling so far anything in the tale could still notice. Two
# tellings that agree on it go on alike, so only one is walked further.
func matters(item: Dictionary, progress: Dictionary) -> String:
	var text := JSON.stringify(item)
	var kept := {"stage": progress.stage, "picks": {}, "scenes": {}, "others": [progress.get("names", {}).keys(), progress.get("keepers", {}).keys()]}
	for question in progress.get("picks", {}):
		if refers(text, question): kept.picks[question] = progress.picks[question]
	if text.contains("\"discovered\"") or text.contains("{discovery:"): kept["found"] = progress.get("discoveries", {})
	# Whether a Keeper brought has a name, where a line asks (Selene reads it out).
	if text.contains("\"keeper_named\""):
		var keepers: Dictionary = progress.get("keepers", {})
		kept["named"] = keepers.keys().map(func(stage_id: String) -> bool: return not str(keepers[stage_id].get("name", "")).is_empty())
	for scene_id in progress.get("scenes", {}):
		for category in progress.scenes[scene_id]:
			if text.contains("\"category\":\"%s\"" % category) or text.contains("{scene:%s.%s}" % [scene_id, category]) or text.contains("{scene:%s.%s.color}" % [scene_id, category]): kept.scenes[scene_id + "." + category] = progress.scenes[scene_id][category]
	return JSON.stringify(kept, "", true)

static func refers(text: String, question_id: String) -> bool:
	return text.contains("\"choice\":\"%s\"" % question_id) or text.contains("{choice:%s}" % question_id) or text.contains("\"chosen_by\":\"%s\"" % question_id)

# How many ways the tale can be told, counting every answer, treat and
# arrangement (not colours), whether or not anything comes of it.
func ways_to_tell(item: Dictionary) -> int:
	var total := 1
	for stage in item.stages:
		match str(stage.type):
			"choose": total *= stage.options.filter(func(option: Dictionary) -> bool: return option.get("advance", true)).size()
			"stars": total *= stage.options.size()
			"give": total *= stage.offerings.size()
			"arrange": total *= arrangements(MoonTales.scene_def(str(stage.scene))).size()
			"experiment": total *= experiments(str(stage.experiment)).size()
		for beat in stage.get("beats", []): total *= maxi(beat.get("options", []).size(), 1)
	return total

# Walks every telling that can differ in one household. Returns {tellings, capped, heard,
# empty, stages, misses, endings, stuck, records}.
func walk(id: String, home: Array, finished: Array = [], limit: int = MAX_TELLINGS) -> Dictionary:
	var found := {"tellings": 0, "capped": false, "heard": {}, "empty": {}, "stages": {}, "misses": 0, "endings": {}, "stuck": [], "records": [], "longest": 0}
	var root := Listener.new(household(home, finished), id)
	var item := root.tale(id)
	root.say(id, item.opening)
	var walked := {}
	var waiting: Array = [[root.record().active[id].duplicate(true), 0, 0]]
	while not waiting.is_empty():
		if found.tellings >= limit:
			found.capped = true
			break
		var at: Array = waiting.pop_back()
		if at[2] > 200:
			found.stuck.append("never ends: " + str(at[0].stage))
			continue
		restore(root, id, at[0])
		var stage_id := str(root.stage(id).get("id", at[0].stage))
		found.stages[stage_id] = true
		if at[1] == 0 and root.stage(id).has("prompt"): root.say(id, MoonTales.as_lines(root.stage(id).prompt))
		var ways := moves(root, id, at[1])
		if not ways.any(func(way: Array) -> bool: return way[0] != "miss"): found.stuck.append(stage_id)
		for way in ways:
			restore(root, id, at[0])
			var beat := 0
			var result := {}
			match str(way[0]):
				"advance", "miss": result = root.advance(id, str(way[1]))
				"pass": result = root.pass_by(id)
				"beat":
					root.say(id, root.stage(id).beats[way[1]].get("lines", []))
					beat = int(way[1]) + 1
				"answer":
					var asked: Dictionary = root.stage(id).beats[way[1][0]]
					root.say(id, asked.get("lines", []))
					root.say(id, [str(asked.ask)])
					result = root.answer(id, str(asked.id), str(way[1][1]), OWN_NAME)
					beat = int(way[1][0]) + 1
				"experiment":
					if try_out(root, id, way[1]).is_empty(): found.stuck.append("%s does nothing for %s" % [stage_id, str(way[1])])
					result = root.advance(id, "")
				"arrange":
					if not root.record().active[id].has("scenes"): root.record().active[id]["scenes"] = {}
					root.record().active[id].scenes[str(root.stage(id).scene)] = way[1].duplicate(true)
					result = root.advance(id, "")
				"sky":
					result = wake_all(root, id, str(way[1]))
			if not result.is_empty() and not result.get("ok", false):
				found.stuck.append("%s refuses %s: %s" % [stage_id, str(way), result.get("message", "")])
				continue
			if way[0] == "miss":
				found.misses += 1
				continue
			if result.get("finished", false):
				found.tellings += 1
				found.endings["\n".join(result.lines)] = true
				var record: Dictionary = root.remembered()
				if not root.valid_record({"active": {}, "done": {id: record}}, func(_appearance: Variant) -> bool: return true): found.stuck.append("ends in a memory the save would refuse: " + JSON.stringify(record.get("picks", {})))
				var memory := root.memory(id)
				root.say(id, item.get("memory", []))
				if memory.ending.is_empty(): found.stuck.append("a memory with no ending: " + JSON.stringify(record.get("picks", {})))
				for line in item.get("afterwards", []):
					if str(line.get("by", item.familiar) if line is Dictionary else item.familiar) in home: root.say(id, [line])
				if found.records.size() < 400: found.records.append(record)
				continue
			var key := "%s %d" % [matters(item, root.record().active[id]), beat]
			if walked.has(key): continue
			walked[key] = true
			waiting.append([root.record().active[id].duplicate(true), beat, int(at[2]) + 1])
	found.heard = root.heard
	found.empty = root.empty
	return found

# A sky: the shape chosen (its reply said), every group woken in order (each
# line said), then on. Returns what moving on returned, or the first refusal.
static func wake_all(telling: MoonTelling, id: String, shape: String) -> Dictionary:
	var chose := telling.choose_sky(id, shape)
	if not chose.ok: return chose
	var groups := MoonTales.sky_groups(telling.sky_stage(id), shape)
	for group in groups:
		var woke := telling.wake_stars(id, group + 1)
		if not woke.ok: return woke
	return telling.advance(id, "")

func restore(telling: MoonTelling, id: String, progress: Dictionary) -> void:
	telling.record().done.erase(id)
	telling.record().active[id] = progress.duplicate(true)

# One telling as a reader meets it: [[kind, text], ...]. `answers` maps a
# question (or give/keeper/name stage) to the answer; the rest take the first.
func read(id: String, home: Array, finished: Array = [], answers: Dictionary = {}, from_stage: String = "") -> Array:
	var telling := Listener.new(household(home, finished), id)
	var item := telling.tale(id)
	var pages: Array = [["title", item.name]]
	if not from_stage.is_empty():
		if not telling.begin_at(from_stage, before(item, from_stage, answers)): return []
	else:
		for line in telling.say(id, item.opening): pages.append(["line", line])
		pages.append(["you", item.accept])
	var beat := 0
	for step in 300:
		var current := telling.stage(id)
		if current.is_empty(): break
		if beat == 0: pages.append(["stage", "%s (%s)" % [current.title, current.id]])
		if current.has("prompt") and beat == 0:
			for line in telling.say(id, MoonTales.as_lines(current.prompt)): pages.append(["line", line])
		var ways := moves(telling, id, beat).filter(func(way: Array) -> bool: return way[0] != "miss")
		if ways.is_empty():
			pages.append(["stuck", "Nothing can be done here."])
			break
		var way: Array = ways[0]
		var question := str(current.id)
		if way[0] == "answer": question = str(current.beats[way[1][0]].id)
		# A treat agreed on earlier is the one that is shared.
		var planned := telling.planned_offering(id)
		for other in ways:
			if not planned.is_empty() and other[0] == "advance" and other[1] == planned: way = other
		if answers.has(question):
			for other in ways:
				var value: Variant = other[1][1] if other[0] == "answer" else other[1]
				if other[0] == "experiment":
					if str(answers[question]) in [value.phenomenon, "%s/%s" % [value.phenomenon, value.method]]: way = other
				elif other[0] != "arrange" and str(value) == str(answers[question]): way = other
		var result := {}
		match str(way[0]):
			"beat":
				for line in telling.say(id, current.beats[way[1]].get("lines", [])): pages.append(["line", line])
				beat = int(way[1]) + 1
				continue
			"answer":
				var asked: Dictionary = current.beats[way[1][0]]
				for line in telling.say(id, asked.get("lines", [])): pages.append(["line", line])
				pages.append(["ask", telling.format_line(id, str(asked.ask))])
				var said: Dictionary = MoonTales.option_of(asked, str(way[1][1]))
				pages.append(["you", (telling.format_line(id, str(said.text)) if asked.has("names") else str(said.text)) + (" (%s)" % OWN_NAME if said.get("write", false) else "")])
				result = telling.answer(id, str(asked.id), str(way[1][1]), OWN_NAME)
				for line in result.lines: pages.append(["line", line])
				beat = int(way[1][0]) + 1
				continue
			"pass": result = telling.pass_by(id)
			"experiment":
				pages.append(["you", "(%s beside it. %s)" % [MoonExperiments.word(MoonExperiments.def(str(current.experiment)), way[1], "specimens"), MoonExperiments.word(MoonExperiments.def(str(current.experiment)), way[1], "method")]])
				for line in try_out(telling, id, way[1]): pages.append(["line", line])
				result = telling.advance(id, "")
			"arrange":
				telling.record().active[id]["scenes"] = {str(current.scene): way[1].duplicate(true)}
				pages.append(["you", "(arranges it: %s)" % ", ".join(way[1].values().map(func(part: Dictionary) -> String: return str(part.option)))])
				result = telling.advance(id, "")
			"sky":
				pages.append(["ask", telling.format_line(id, str(current.ask))])
				pages.append(["you", str(MoonTales.option_of(current, str(way[1])).text)])
				for line in telling.say(id, MoonTales.as_lines(MoonTales.option_of(current, str(way[1])).get("reply", []))): pages.append(["line", line])
				pages.append(["you", "(wakes the stars)"])
				result = wake_all(telling, id, str(way[1]))
			_:
				if current.type == "choose": pages.append(["you", MoonTales.option_of(current, str(way[1])).text])
				elif current.type == "give": pages.append(["you", "(gives %s)" % MoonCatalog.one(catalog.find_entry("recipes", str(way[1])).name)])
				elif current.type == "keeper": pages.append(["you", "(brings Ash)"])
				elif current.type == "name": pages.append(["you", "(names it %s)" % way[1]])
				result = telling.advance(id, str(way[1]))
		beat = 0
		if not result.get("ok", false):
			pages.append(["stuck", str(result.get("message", ""))])
			break
		for line in result.lines: pages.append(["line", line])
		if result.get("finished", false):
			pages.append(["stage", "Remembered"])
			for line in telling.memory(id).lines: pages.append(["line", line])
			break
	return pages

# Where a telling stands on reaching a stage: the first answer to everything
# asked before it, and the first thing found, unless told otherwise.
static func before(item: Dictionary, stage_id: String, answers: Dictionary = {}) -> Dictionary:
	var result := {"picks": answers_before(item, stage_id, answers)}
	for stage in item.stages:
		if stage.id == stage_id: break
		if stage.type == "experiment":
			var named: bool = item.stages.any(func(other: Dictionary) -> bool: return other.get("beats", []).any(func(beat: Dictionary) -> bool: return beat.get("names", "") == stage.experiment and result.picks.has(str(beat.id))))
			result["discoveries"] = result.get("discoveries", {}).merged({stage.experiment: discovered(str(stage.experiment), str(answers.get(stage.id, "")), named)})
	return result

static func answers_before(item: Dictionary, stage_id: String, answers: Dictionary = {}) -> Dictionary:
	var result := {}
	for stage in item.stages:
		if stage.id == stage_id: break
		var asked: Array = []
		if stage.type in ["choose", "stars"] or (stage.type == "give" and stage.get("remembers", false)): asked.append(str(stage.id))
		for beat in stage.get("beats", []):
			if beat.has("options"): asked.append(str(beat.id))
		for question in asked:
			var options: Array = MoonTales.choice_entry(item, question).options.filter(func(option: Dictionary) -> bool: return option.get("advance", true))
			result[question] = str(answers.get(question, options[0].id))
	return result
