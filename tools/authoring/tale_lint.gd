extends RefCounted

# What a machine can notice about a tale: lines nobody can ever reach, answers
# without a reply, friends mentioned who may not live here, art that is
# missing or still a placeholder, parts that cannot be finished alone. It says
# nothing about whether a story is good, moving or in character: only a
# reader can. `errors` would break the story for a player; `warnings` are for
# the writer to look at and may well be right as they are; `notes` are facts.

const Walker := preload("res://tools/authoring/tale_walker.gd")
const LONG_LINE := 230          # letters: more than about six lines on a phone
const LONG_ANSWER := 64         # a button that wraps past two lines
const MANY_LINES := 5           # in one dialog, before anything can be tapped
const WORDS_PER_MINUTE := 200.0

var walker := Walker.new()
var wandering: MoonWandering

func _init() -> void:
	wandering = MoonWandering.new(MoonState.new(), walker.catalog)

func friend_name(id: String) -> String:
	return str(walker.catalog.find_entry("familiars", id).get("name", id))

# Every tale in the file, or one: {id: {errors, warnings, notes}}. Faults that
# belong to no single tale are under "".
func all(only: String = "") -> Dictionary:
	var result := {"": {"errors": [], "warnings": [], "notes": []}}
	var tales := MoonTales.new(MoonState.new(), walker.catalog)
	for fault in tales.validate(walker.catalog, wandering): result[""].errors.append(fault)
	result[""].errors.append_array(shared_rewards())
	# A file that does not validate cannot be walked safely.
	if not result[""].errors.is_empty(): return result
	for item in MoonTales.shared_data().tales:
		if only.is_empty() or item.id == only: result[item.id] = one(item)
	return result

# Two tales must not give the same thing: the second would give nothing.
func shared_rewards() -> Array:
	var seen := {}
	var faults: Array = []
	for item in MoonTales.shared_data().tales:
		for kind in item.get("reward", {}):
			var key := "%s %s" % [kind, item.reward[kind]]
			if seen.has(key): faults.append("%s and %s both give the %s" % [seen[key], item.id, key])
			seen[key] = item.id
	return faults

func one(item: Dictionary) -> Dictionary:
	var id := str(item.id)
	var found := {"errors": [], "warnings": [], "notes": []}
	var everyone := walker.friends()
	var others: Array = MoonTales.shared_data().tales.map(func(entry: Dictionary) -> String: return str(entry.id)).filter(func(other: String) -> bool: return other != id)
	# Alone, with everyone, with each friend away, and after the other tales:
	# between them every `home`, `away` and `tale_done` test goes both ways.
	var households: Array = [["alone", [item.familiar], []], ["everyone home", everyone, []], ["everyone home, other tales told", everyone, others]]
	for friend in everyone:
		if friend != item.familiar and JSON.stringify(item).contains("\":\"%s\"" % friend): households.append(["%s away" % friend_name(friend), everyone.filter(func(other: String) -> bool: return other != friend), others])
	var heard := {}
	var stages := {}
	var endings := {}
	for home in households:
		var walk: Dictionary = walker.walk(id, home[1], home[2])
		for fault in walk.stuck:
			var text := "%s (%s)" % [fault, home[0]]
			if text not in found.errors: found.errors.append(text)
		for key in walk.empty: add(found.errors, "“%s” says nothing for %s when that was never answered" % [line_of(key), walk.empty[key]])
		for key in walk.heard:
			heard[key] = true
			for friend in everyone:
				if friend in home[1] or friend == item.familiar: continue
				if names(line_of(key), friend_name(friend)): add(found.warnings, "“%s” mentions %s, and is said when %s does not live here" % [line_of(key).left(90), friend_name(friend), friend_name(friend)])
		stages.merge(walk.stages)
		if home[0] == "everyone home": endings = walk.endings
		if walk.capped: add(found.warnings, "more than %d tellings; only those were walked" % Walker.MAX_TELLINGS)
	for stage in item.stages:
		if not stages.has(stage.id): found.errors.append("part “%s” is never reached" % stage.id)
	for entry in written_lines(item):
		if not heard.has(Walker.Listener.key_of(entry[1])): found.errors.append("never said: “%s” (%s)" % [MoonTales.line_text(entry[1]).left(110), entry[0]])
	found.notes.append("%d ways to tell it, %d different endings with everyone home" % [walker.ways_to_tell(item), endings.size()])
	alone(item, found)
	answers(item, found)
	lengths(item, found)
	objectives(item, found)
	art(item, found)
	given_once(item, found)
	return found

static func add(list: Array, text: String) -> void:
	if text not in list: list.append(text)

static func line_of(key: String) -> String:
	return MoonTales.line_text(JSON.parse_string(key))

static func names(text: String, word: String) -> bool:
	return RegEx.create_from_string("\\b" + word + "\\b").search(text) != null

# Every line of a tale with where it is written: [[where, line], ...].
static func written_lines(item: Dictionary) -> Array:
	var result: Array = []
	var take := func(where: String, lines: Variant) -> void:
		for line in MoonTales.as_lines(lines): result.append([where, line])
	take.call("opening", item.get("opening", []))
	for stage in item.stages:
		for key in ["prompt", "lines", "skip_lines"]:
			if stage.has(key): take.call("%s, %s" % [stage.id, key], stage[key])
		for option in stage.get("options", []): take.call("%s, reply to %s" % [stage.id, option.id], option.reply)
		for beat in stage.get("beats", []):
			take.call("%s, %s" % [stage.id, beat.get("id", "a beat")], beat.get("lines", []))
			for option in beat.get("options", []): take.call("%s, reply to %s" % [beat.id, option.id], option.reply)
	take.call("ending", item.ending)
	take.call("memory", item.get("memory", []))
	for line in item.get("afterwards", []): result.append(["afterwards", line])
	return result

# A tale belongs to its familiar and the Keeper: it should begin, go on and
# end without anyone or anything else.
func alone(item: Dictionary, found: Dictionary) -> void:
	var arrival := int(walker.catalog.find_entry("familiars", item.familiar).get("unlock", 0)) + 1
	for condition in item.requires:
		if condition.kind == "familiar" and condition.id != item.familiar: found.warnings.append("needs %s as well as its own familiar" % friend_name(condition.id))
		if condition.kind == "tale": found.warnings.append("waits for another tale, %s" % condition.id)
	for stage in item.stages:
		if stage.type == "gather":
			var early: Array = stage.conditions.filter(func(condition: Dictionary) -> bool: return friends_for(condition) <= arrival)
			if early.size() < int(stage.need): found.warnings.append("part “%s” cannot be finished when %s has just arrived (%d friends home)" % [stage.id, friend_name(item.familiar), arrival])
		if stage.type == "give":
			var needed: int = stage.offerings.map(func(offering: String) -> int: return int(walker.catalog.find_entry("recipes", offering).get("unlock", 0))).min()
			if needed > arrival: found.warnings.append("part “%s” waits for a recipe that comes with %d friends; %s can arrive as number %d" % [stage.id, needed, friend_name(item.familiar), arrival])
		if stage.type == "keeper" and not stage.get("optional", false): found.notes.append("part “%s” needs one Keeper in the sketchbook" % stage.id)

# How many friends must live here before a condition can be met at all.
func friends_for(condition: Dictionary) -> int:
	if condition.kind == "found":
		var places: Array = []
		for place in wandering.data.locations:
			for point in place.points:
				if point.id in condition.ids: places.append(int(place.unlock_familiars))
		places.sort()
		return places[mini(int(condition.get("count", 1)), places.size()) - 1] if not places.is_empty() else 99
	if condition.kind == "familiar": return 1 if condition.id == "button" else int(walker.catalog.find_entry("familiars", condition.id).get("unlock", 0)) + 1
	return 0

func answers(item: Dictionary, found: Dictionary) -> void:
	for question_id in MoonTales.choice_ids(item):
		var question := MoonTales.choice_entry(item, question_id)
		if question.has("options") and question.options.any(func(option: Dictionary) -> bool: return not option.has("text")): continue
		var said := {}
		for option in question.options:
			var reply := JSON.stringify(MoonTales.as_lines(option.get("reply", "")))
			if MoonTales.as_lines(option.get("reply", "")).all(func(line: Variant) -> bool: return MoonTales.line_text(line).strip_edges().is_empty()): found.errors.append("“%s” has no reply" % option.text)
			elif MoonTales.as_lines(option.reply).all(func(line: Variant) -> bool: return line is Dictionary and line.has("if")): found.warnings.append("“%s” is answered only sometimes: every line of its reply has a condition" % option.text)
			if said.has(reply): found.warnings.append("“%s” and “%s” get the same reply" % [said[reply], option.text])
			said[reply] = option.text
			if str(option.text).length() > LONG_ANSWER: found.warnings.append("long answer button (%d letters): “%s”" % [str(option.text).length(), option.text])
		if question.options.all(func(option: Dictionary) -> bool: return option.get("advance", true)) and not Walker.refers(JSON.stringify(item), question_id) and not question.options.any(func(option: Dictionary) -> bool: return option.has("remember")):
			found.notes.append("the answer to “%s” is never mentioned again" % question_id)

func lengths(item: Dictionary, found: Dictionary) -> void:
	for entry in written_lines(item):
		var text := MoonTales.line_text(entry[1])
		if text.length() > LONG_LINE: found.warnings.append("long passage (%d letters, %s): “%s…”" % [text.length(), entry[0], text.left(60)])
	for stage in item.stages:
		for beat in stage.get("beats", []):
			if beat.get("lines", []).size() > MANY_LINES: found.warnings.append("%s: %d lines before anything can be tapped" % [beat.get("id", stage.id), beat.lines.size()])
	var words := 0
	for page in walker.read(item.id, walker.friends()): words += str(page[1]).split(" ", false).size()
	found.notes.append("about %d words in one telling, %.1f minutes of reading" % [words, words / WORDS_PER_MINUTE])

# Whether the player is told what to do and where. Wording is for a reader.
func objectives(item: Dictionary, found: Dictionary) -> void:
	for stage in item.stages:
		var where := "part “%s”" % stage.id
		if stage.type in ["gather", "give"]:
			if str(stage.get("hint", "")).is_empty(): found.warnings.append(where + " sends the player off without a hint")
			if not stage.has("go"): found.warnings.append(where + " does not say where to go")
		if stage.type == "gather" and int(stage.need) >= stage.conditions.size() and stage.conditions.size() > 1: found.warnings.append(where + " needs every one of its conditions; there is no second way")
		if stage.type == "gather" and stage.conditions.size() == 1: found.notes.append(where + " has a single way through")
		if stage.type == "choose":
			var misses: Array = stage.options.filter(func(option: Dictionary) -> bool: return not option.get("advance", true))
			if not misses.is_empty() and str(stage.get("hint", "")).is_empty(): found.warnings.append(where + " can be guessed wrong, and has no hint")
		if str(stage.title).length() > 44: found.warnings.append("%s has a long title (%d letters)" % [where, str(stage.title).length()])

# Pictures this tale shows, and the state they are in.
func art(item: Dictionary, found: Dictionary) -> void:
	var sketches := 0
	var files := pictures(item)
	for path in files:
		if not FileAccess.file_exists(path) and not ResourceLoader.exists(path): found.errors.append("missing picture: " + path)
		elif path.contains("/placeholder/"): sketches += 1
	if files.is_empty(): found.notes.append("no illustrations of its own")
	elif sketches > 0: found.notes.append("%d of %d pictures are placeholders" % [sketches, files.size()])
	else: found.notes.append("%d pictures" % files.size())
	if not item.has("ending_scene") and not item.has("ending_picture") and not item.has("ending_discovery"): found.notes.append("no closing illustration")

static func pictures(item: Dictionary) -> Array:
	var result: Array = []
	var take := func(path: String) -> void:
		if not path.is_empty() and path not in result: result.append(path)
	take.call(str(item.get("ending_picture", "")))
	var scenes: Array = [item.get("ending_scene", ""), item.get("practice", {}).get("scene", "")]
	for stage in item.stages:
		take.call(str(stage.get("picture", "")))
		scenes.append(stage.get("scene", ""))
		for beat in stage.get("beats", []): take.call(str(beat.get("picture", "")))
		if stage.type == "experiment": for path in MoonExperiments.pictures(MoonExperiments.def(str(stage.experiment))): take.call(path)
	for stage in item.stages:
		take.call(str(stage.get("pose", "")))
		for beat in stage.get("beats", []): take.call(str(beat.get("pose", "")))
	# A layer is one file, or one for each colour (`by_color`).
	var layer_files := func(layer: Dictionary) -> void:
		if layer.has("by_color"):
			for color in layer.by_color: take.call(str(layer.by_color[color]))
		else: take.call(str(layer.get("art", "")))
	for scene_id in scenes:
		var scene := MoonTales.scene_def(str(scene_id))
		for layer in scene.get("base", []) + scene.get("legacy_base", []): layer_files.call(layer)
		for category in scene.get("categories", []):
			for option in category.options + category.get("retired_options", []):
				for layer in option.get("layers", []) + option.get("legacy_layers", []): layer_files.call(layer)
		for effect in scene.get("effects", []):
			for layer in effect.get("layers", []): layer_files.call(layer)
	return result

# Finishes the tale for real, twice over, and counts what was given.
func given_once(item: Dictionary, found: Dictionary) -> void:
	var tales := walker.household(walker.friends())
	var id := str(item.id)
	tales.record().active[id] = Walker.before(item, item.stages.back().id).merged({"stage": item.stages.back().id})
	var last: Dictionary = tales.stage(id)
	var options: Array = last.get("options", []).filter(func(option: Dictionary) -> bool: return option.get("advance", true))
	for recipe in last.get("offerings", []): tales.state.value.offerings[recipe] = 3
	var choice := str(options[0].id) if not options.is_empty() else (Walker.KEEPER if last.type == "keeper" else "Here")
	if last.type == "gather": tales.finish(id, [])
	else: tales.advance(id, choice if last.type in ["choose", "keeper", "name"] else "")
	if not tales.done(id):
		found.errors.append("its last part does not end it")
		return
	var after := JSON.stringify(tales.state.value)
	if tales.advance(id, choice).ok or tales.start(id).ok or tales.pass_by(id).ok or JSON.stringify(tales.state.value) != after: found.errors.append("a finished tale can be carried on, and would give again")
	for kind in {"palette": "palettes", "note": "notes"}:
		var list: Array = tales.state.value.wander[{"palette": "palettes", "note": "notes"}[kind]]
		if item.reward.has(kind) and list.count(item.reward[kind]) != 1: found.errors.append("gives its %s %d times" % [kind, list.count(item.reward[kind])])
