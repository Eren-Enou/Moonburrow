class_name MoonTales
extends RefCounted

# Familiar Tales: short authored stories, one familiar each, told in a few
# stages. Unlike Moon Journal projects (open-ended, any-two-of-several), a
# tale has an order and an ending. Its stages reuse what the player already
# does: finds, treasures, lights, Keepers, brewed treats. Nothing is timed,
# nothing is lost by waiting, a wrong guess costs nothing, and a tale's
# reward is given exactly once. Content: content/tales.json (TALE_AUTHORING.md).

static var shared: Dictionary = {}
var data: Dictionary = shared_data()
var state: MoonState
var catalog: MoonCatalog
var journal: MoonJournal

const STAGE_TYPES := ["talk", "gather", "give", "choose"]
# Conditions only tales use. Every Moon Journal idea kind works too.
const TALE_KINDS := ["familiar", "found", "keeper_changed", "tale"]
const DESTINATIONS := ["Home", "Wander", "Craft", "Decor", "Atelier", "Grimoire", "Journal", "Collections"]
const MAX_PICKS := 16

static func shared_data() -> Dictionary:
	if shared.is_empty():
		shared = JSON.parse_string(FileAccess.get_file_as_string("res://content/tales.json"))
	return shared

static func empty_record() -> Dictionary:
	return {"active": {}, "done": {}}

static func find(id: String) -> Dictionary:
	for item in shared_data().tales:
		if item.id == id: return item
	return {}

# The tale that gives a reward of this kind and id ({} if none).
static func source_of(kind: String, id: String) -> Dictionary:
	for item in shared_data().tales:
		if str(item.get("reward", {}).get(kind, "")) == id: return item
	return {}

func _init(s: MoonState = null, c: MoonCatalog = null, projects: MoonJournal = null) -> void:
	state = s
	catalog = c
	journal = projects if projects != null else MoonJournal.new(s, c, MoonCompanions.new(s, c))

func tale(id: String) -> Dictionary:
	return find(id)

func record() -> Dictionary:
	if not state.value.has("tales"): state.value["tales"] = empty_record()
	return state.value.tales

func done(id: String) -> bool:
	return record().done.has(id)

func active(id: String) -> bool:
	return record().active.has(id)

func requirements_met(item: Dictionary) -> bool:
	return item.get("requires", []).all(func(condition: Dictionary) -> bool: return met(condition))

# Offered: the familiar lives here, its requirements hold, and it has not
# been started or finished.
func available(id: String) -> bool:
	var item := tale(id)
	return not item.is_empty() and not done(id) and not active(id) and requirements_met(item)

func status(id: String) -> String:
	if done(id): return "done"
	if active(id): return "active"
	return "available" if available(id) else "waiting"

# Tales the journal shows: started, finished or ready to start.
func shown() -> Array:
	return data.tales.filter(func(item: Dictionary) -> bool: return status(item.id) != "waiting")

func waiting_count() -> int:
	return data.tales.size() - shown().size()

func stage(id: String) -> Dictionary:
	var item := tale(id)
	if item.is_empty() or not active(id): return {}
	var stage_id: String = record().active[id].stage
	for entry in item.stages:
		if entry.id == stage_id: return entry
	return {}

func stage_number(id: String) -> int:
	var current := stage(id)
	return tale(id).stages.find(current) + 1 if not current.is_empty() else 0

# --- Conditions ----------------------------------------------------------

func met(condition: Dictionary, progress: Dictionary = {}) -> bool:
	var count := int(condition.get("count", 1))
	match str(condition.kind):
		"familiar": return str(condition.id) in state.value.familiars
		"found": return condition.ids.filter(func(point: String) -> bool: return point in state.value.wander.found).size() >= count
		"tale": return done(str(condition.id))
		"keeper_changed": return keeper_changed(progress.get("seen", {}))
	return journal.met(condition)

# A Keeper saved since the stage began: a new one, or a new revision of one
# that already existed. Any change counts; nothing about it is judged.
func keeper_changed(seen: Dictionary) -> bool:
	for keeper in state.value.atelier.keeper_designs:
		if not seen.has(keeper.id) or int(keeper.revision) > int(seen[keeper.id]): return true
	return false

func keeper_revisions() -> Dictionary:
	var seen := {}
	for keeper in state.value.atelier.keeper_designs: seen[keeper.id] = int(keeper.revision)
	return seen

func met_count(id: String) -> int:
	var current := stage(id)
	var progress: Dictionary = record().active.get(id, {})
	return current.get("conditions", []).filter(func(condition: Dictionary) -> bool: return met(condition, progress)).size()

# The brewed treats the player could hand over now for a give stage.
func offerings_ready(id: String) -> Array:
	return stage(id).get("offerings", []).filter(func(offering: String) -> bool: return int(state.value.offerings.get(offering, 0)) > 0)

# Whether the current stage can be continued right now.
func ready(id: String) -> bool:
	var current := stage(id)
	match str(current.get("type", "")):
		"talk": return true
		"gather": return met_count(id) >= int(current.need)
		"give": return not offerings_ready(id).is_empty()
		"choose": return true
	return false

# --- Progress ------------------------------------------------------------

# Begins a tale the player chose to help with. The caller saves.
func start(id: String) -> Dictionary:
	if done(id): return {"ok": false, "message": "That tale is finished, and yours to keep."}
	if active(id): return {"ok": false, "message": "That tale is already under way."}
	if not available(id): return {"ok": false, "message": "That tale is not ready to begin."}
	var item := tale(id)
	record().active[id] = {"stage": "", "picks": {}}
	enter(id, item.stages[0])
	return {"ok": true, "message": item.name + " — begun.", "lines": item.opening}

func enter(id: String, entry: Dictionary) -> void:
	var progress: Dictionary = record().active[id]
	progress.stage = entry.id
	progress.erase("seen")
	# A stage that asks for a changed Keeper remembers where every Keeper
	# was when it began, so only later saves count.
	if entry.get("conditions", []).any(func(condition: Dictionary) -> bool: return condition.kind == "keeper_changed"):
		progress["seen"] = keeper_revisions()

# Continues the current stage. `choice` is an option id for choose stages
# or an offering id for give stages. A choice that does not advance (a wrong
# guess) changes nothing and costs nothing. The caller saves when "changed".
func advance(id: String, choice: String = "") -> Dictionary:
	if done(id): return {"ok": false, "message": "That tale is finished, and yours to keep."}
	var current := stage(id)
	if current.is_empty(): return {"ok": false, "message": "That tale has not begun."}
	var item := tale(id)
	var lines: Array = []
	match str(current.type):
		"gather":
			if not ready(id): return {"ok": false, "message": "Not quite yet. Any %d of these will do." % int(current.need)}
			lines = current.get("lines", [])
		"give":
			var offering := choice if not choice.is_empty() else str(offerings_ready(id).front() if not offerings_ready(id).is_empty() else "")
			if offering not in current.offerings: return {"ok": false, "message": "That is not something this tale is waiting for."}
			if int(state.value.offerings.get(offering, 0)) < 1: return {"ok": false, "message": "Brew a %s in Craft first." % catalog.find_entry("recipes", offering).name}
			state.value.offerings[offering] = int(state.value.offerings[offering]) - 1
			lines = current.get("lines", [])
		"choose":
			var option := option_of(current, choice)
			if option.is_empty(): return {"ok": false, "message": "Choose one of the ideas."}
			lines = [option.reply]
			if not option.get("advance", true):
				return {"ok": true, "changed": false, "advanced": false, "lines": lines, "message": option.reply}
			record().active[id].picks[current.id] = option.id
		"talk":
			lines = current.get("lines", [])
	var index: int = item.stages.find(current)
	if index + 1 < item.stages.size():
		enter(id, item.stages[index + 1])
		return {"ok": true, "changed": true, "advanced": true, "lines": lines, "message": str(item.stages[index + 1].title)}
	return finish(id, lines)

static func option_of(entry: Dictionary, option_id: String) -> Dictionary:
	for option in entry.get("options", []):
		if option.id == option_id: return option
	return {}

# The ending and the reward, applied once. Rewards that are already owned
# (a colour found some other way, say) are simply kept, never doubled.
func finish(id: String, lines: Array) -> Dictionary:
	var item := tale(id)
	var picks: Dictionary = record().active[id].picks.duplicate()
	record().active.erase(id)
	record().done[id] = {"picks": picks}
	var gained := PackedStringArray()
	var reward: Dictionary = item.get("reward", {})
	var palette := str(reward.get("palette", ""))
	if not palette.is_empty() and palette not in state.value.wander.palettes:
		state.value.wander.palettes.append(palette)
		gained.append("A new Keeper colour: " + str(MoonWandering.shared_data().palettes[palette].name))
	var look := str(reward.get("look", ""))
	if not look.is_empty(): gained.append("A new look in your wardrobe: " + str(MoonWardrobe.new(state, catalog).look(look).name))
	var light := str(reward.get("light", ""))
	if not light.is_empty(): gained.append("A new atmosphere for the burrow: " + str(MoonSanctuary.new(state).atmosphere(light).name))
	var note := str(reward.get("note", ""))
	if not note.is_empty() and note not in state.value.wander.notes:
		state.value.wander.notes.append(note)
		gained.append("Something new about %s, in the Grimoire" % catalog.find_entry("familiars", item.familiar).name)
	var ending: Array = item.ending.map(func(line: String) -> String: return line.format({"friends": friends_phrase()}))
	return {"ok": true, "changed": true, "advanced": true, "finished": true, "lines": lines + ending, "rewards": gained, "message": item.name + " — finished.", "cue": "discovery"}

func friends_phrase() -> String:
	var names: Array = state.value.familiars.map(func(familiar_id: String) -> String: return str(catalog.find_entry("familiars", familiar_id).name))
	if names.size() <= 1: return "".join(names)
	return ", ".join(names.slice(0, names.size() - 1)) + " and " + str(names.back())

# --- Guidance ------------------------------------------------------------

# The tale this familiar would like to talk about right now: one ready to
# begin, or one whose current stage is a conversation or a choice.
func talk_for(familiar_id: String) -> String:
	for item in data.tales:
		if item.familiar != familiar_id: continue
		if available(item.id): return item.id
		if active(item.id) and str(stage(item.id).type) in ["talk", "choose"]: return item.id
	return ""

# A short line for the Home ideas card: the most useful next step, if any.
func suggestion() -> Dictionary:
	for item in data.tales:
		if active(item.id) and ready(item.id) and str(stage(item.id).type) != "choose":
			return {"text": "Ready to continue: %s" % item.name, "target": item.id}
	for item in data.tales:
		if active(item.id) and str(stage(item.id).type) == "choose":
			return {"text": "%s: %s" % [item.name, stage(item.id).title], "target": item.id}
	for item in data.tales:
		if available(item.id):
			return {"text": "%s · a Familiar Tale" % item.offer, "target": item.id}
	return {}

# --- Validation ----------------------------------------------------------

func validate(cat: MoonCatalog, wandering: MoonWandering) -> PackedStringArray:
	var errors := PackedStringArray()
	var ids: Array = []
	var wardrobe := MoonWardrobe.new(MoonState.new(), cat)
	var sanctuary := MoonSanctuary.new(MoonState.new())
	var rewards := {"palette": [], "look": [], "light": [], "note": []}
	for item in data.tales:
		var id := str(item.get("id", ""))
		if id.is_empty() or not id.is_valid_identifier() or id != id.to_lower(): errors.append("Tale id must be lowercase letters, digits and underscores: " + id)
		if id in ids: errors.append("Duplicate tale: " + id)
		ids.append(id)
		for key in ["name", "offer", "accept"]:
			if str(item.get(key, "")).is_empty(): errors.append("Tale %s has no %s" % [id, key])
		for key in ["opening", "ending"]:
			if not item.get(key) is Array or item[key].is_empty(): errors.append("Tale %s needs at least one %s line" % [id, key])
		if cat.find_entry("familiars", str(item.get("familiar", ""))).is_empty(): errors.append("Tale %s names an unknown familiar" % id)
		elif not item.get("requires", []).any(func(condition: Dictionary) -> bool: return condition.get("kind") == "familiar" and condition.get("id") == item.familiar):
			errors.append("Tale %s must require its own familiar to live here" % id)
		for condition in item.get("requires", []):
			errors.append_array(check_condition(condition, "Tale %s requirement" % id, cat, wandering, false))
			if condition.get("kind") == "keeper_changed": errors.append("Tale %s: keeper_changed only works inside a stage" % id)
		var stage_ids: Array = []
		if not item.get("stages") is Array or item.stages.is_empty(): errors.append("Tale %s has no stages" % id)
		for entry in item.get("stages", []):
			var where := "Tale %s stage %s" % [id, entry.get("id", "?")]
			var stage_id := str(entry.get("id", ""))
			if stage_id.is_empty() or not stage_id.is_valid_identifier(): errors.append(where + ": stage id must be letters, digits and underscores")
			if stage_id in stage_ids: errors.append(where + ": duplicate stage id")
			stage_ids.append(stage_id)
			if str(entry.get("title", "")).is_empty(): errors.append(where + ": no title")
			if entry.has("go") and str(entry.go) not in DESTINATIONS: errors.append(where + ": unknown go destination " + str(entry.go))
			match str(entry.get("type", "")):
				"talk":
					if not entry.get("lines") is Array or entry.lines.is_empty(): errors.append(where + ": a talk stage needs lines")
				"gather":
					var conditions: Array = entry.get("conditions", [])
					if conditions.is_empty(): errors.append(where + ": a gather stage needs conditions")
					if int(entry.get("need", 0)) < 1 or int(entry.get("need", 0)) > conditions.size(): errors.append(where + ": need must be between 1 and the number of conditions, or the stage can never finish")
					for condition in conditions:
						if str(condition.get("text", "")).is_empty(): errors.append(where + ": every condition needs text")
						errors.append_array(check_condition(condition, where, cat, wandering, true))
				"give":
					var offerings: Array = entry.get("offerings", [])
					if offerings.is_empty(): errors.append(where + ": a give stage needs offerings")
					for offering in offerings:
						if cat.find_entry("recipes", str(offering)).is_empty(): errors.append(where + ": unknown offering " + str(offering))
				"choose":
					var options: Array = entry.get("options", [])
					if options.size() < 2: errors.append(where + ": a choice needs at least two options")
					if not options.any(func(option: Dictionary) -> bool: return option.get("advance", true)): errors.append(where + ": no option moves the tale on, so it can never finish")
					var option_ids: Array = []
					for option in options:
						if str(option.get("id", "")) in option_ids or str(option.get("id", "")).is_empty(): errors.append(where + ": option ids must be unique and present")
						option_ids.append(str(option.get("id", "")))
						if str(option.get("text", "")).is_empty() or str(option.get("reply", "")).is_empty(): errors.append(where + ": every option needs text and a reply")
					if str(entry.get("prompt", "")).is_empty(): errors.append(where + ": a choice needs a prompt")
				_:
					errors.append(where + ": unknown stage type " + str(entry.get("type", "")))
		var reward: Dictionary = item.get("reward", {})
		if reward.is_empty(): errors.append("Tale %s has no reward" % id)
		for kind in reward:
			if kind not in rewards:
				errors.append("Tale %s: unknown reward kind %s" % [id, kind])
				continue
			var value := str(reward[kind])
			if value in rewards[kind]: errors.append("Tale %s: %s %s is already another tale's reward" % [id, kind, value])
			rewards[kind].append(value)
			match kind:
				"palette": if not wandering.data.palettes.has(value): errors.append("Tale %s: unknown palette %s" % [id, value])
				"look":
					var look := wardrobe.look(value)
					if look.is_empty() or look.get("source", {}).get("tale", "") != id: errors.append("Tale %s: look %s must exist with source {\"tale\": \"%s\"}" % [id, value, id])
				"light":
					var light := sanctuary.atmosphere(value)
					if light.is_empty() or light.get("tale", "") != id: errors.append("Tale %s: light %s must exist with \"tale\": \"%s\"" % [id, value, id])
				"note":
					var note := wandering.note(value)
					if note.is_empty() or note.familiar != item.familiar: errors.append("Tale %s: note %s must exist and belong to %s" % [id, value, item.familiar])
					elif wandering_gives_note(wandering, value) or MoonCompanions.shared_data().familiars.values().any(func(profile: Dictionary) -> bool: return profile.get("note") == value or profile.get("treat", {}).get("note") == value):
						errors.append("Tale %s: note %s already has another source" % [id, value])
	errors.append_array(cycles())
	return errors

static func wandering_gives_note(wandering: MoonWandering, note_id: String) -> bool:
	for place in wandering.data.locations:
		for entry in place.points:
			if entry.get("reward", {}).get("note", "") == note_id: return true
	return false

func check_condition(condition: Variant, where: String, cat: MoonCatalog, wandering: MoonWandering, in_stage: bool) -> PackedStringArray:
	var errors := PackedStringArray()
	if not condition is Dictionary: return PackedStringArray([where + ": a condition must be an object"])
	var kind := str(condition.get("kind", ""))
	if kind not in TALE_KINDS and kind not in MoonJournal.KINDS:
		return PackedStringArray([where + ": unknown condition kind " + kind])
	match kind:
		"familiar": if cat.find_entry("familiars", str(condition.get("id", ""))).is_empty(): errors.append(where + ": unknown familiar " + str(condition.get("id", "")))
		"found":
			var points: Array = condition.get("ids", [])
			if points.is_empty(): errors.append(where + ": found needs ids")
			if int(condition.get("count", 1)) > points.size(): errors.append(where + ": count is more than the finds listed")
			for point in points:
				if wandering.point(str(point)).is_empty(): errors.append(where + ": unknown find " + str(point))
		"tale": if not data.tales.any(func(item: Dictionary) -> bool: return item.get("id") == condition.get("id")): errors.append(where + ": unknown tale " + str(condition.get("id", "")))
		"placed":
			if condition.has("category") and not cat.section("decorations").any(func(decor: Dictionary) -> bool: return decor.category == condition.category): errors.append(where + ": unknown treasure category " + str(condition.category))
			if condition.has("collection") and not cat.section("decorations").any(func(decor: Dictionary) -> bool: return decor.collection == condition.collection): errors.append(where + ": unknown treasure collection " + str(condition.collection))
		"light":
			for light in condition.get("lights", []):
				if MoonSanctuary.new(MoonState.new()).atmosphere(str(light)).is_empty(): errors.append(where + ": unknown light " + str(light))
		"finds":
			if condition.has("location") and wandering.location(str(condition.location)).is_empty(): errors.append(where + ": unknown place " + str(condition.location))
		"keeper_color":
			if not MoonJournal.shared_data().families.has(str(condition.get("family", ""))): errors.append(where + ": unknown colour family")
		"wearing":
			if condition.has("collection") and MoonWardrobe.new(MoonState.new(), cat).collection(str(condition.collection)).is_empty(): errors.append(where + ": unknown wardrobe collection")
	return errors

# A tale may require another tale; requirements must never loop.
func cycles() -> PackedStringArray:
	var errors := PackedStringArray()
	var by_id := {}
	for item in data.tales: by_id[item.get("id", "")] = item
	for item in data.tales:
		var seen: Array = []
		var queue: Array = [item.id]
		while not queue.is_empty():
			var current: String = queue.pop_front()
			for condition in by_id.get(current, {}).get("requires", []):
				if condition.get("kind") != "tale": continue
				var next := str(condition.get("id", ""))
				if next == item.id:
					errors.append("Tale %s requires itself through other tales" % item.id)
					queue.clear()
					break
				if next not in seen:
					seen.append(next)
					queue.append(next)
	return errors

# --- Save validation (schema v5 "tales" record) ---------------------------

func valid_record(value: Variant) -> bool:
	if not value is Dictionary or value.size() != 2: return false
	if not value.get("active") is Dictionary or not value.get("done") is Dictionary: return false
	for id in value.done:
		var item := find(str(id))
		if item.is_empty() or value.active.has(id): return false
		var entry = value.done[id]
		if not entry is Dictionary or entry.keys() != ["picks"] or not valid_picks(item, entry.picks): return false
	for id in value.active:
		var item := find(str(id))
		if item.is_empty(): return false
		var entry = value.active[id]
		if not entry is Dictionary or not entry.get("stage") is String or not valid_picks(item, entry.get("picks")): return false
		if not item.stages.any(func(stage_entry: Dictionary) -> bool: return stage_entry.id == entry.stage): return false
		for key in entry:
			if key not in ["stage", "picks", "seen"]: return false
		if entry.has("seen"):
			if not entry.seen is Dictionary or entry.seen.size() > MoonSaveStore.MAX_KEEPERS: return false
			for keeper_id in entry.seen:
				var revision = entry.seen[keeper_id]
				if not keeper_id is String or keeper_id.length() != 32 or not keeper_id.is_valid_hex_number(false): return false
				if not (revision is int or revision is float) or not is_finite(float(revision)) or revision < 1 or floor(float(revision)) != float(revision): return false
	return true

static func valid_picks(item: Dictionary, picks: Variant) -> bool:
	if not picks is Dictionary or picks.size() > MAX_PICKS: return false
	for stage_id in picks:
		var entry: Dictionary = {}
		for candidate in item.stages:
			if candidate.id == stage_id: entry = candidate
		if entry.get("type", "") != "choose" or not picks[stage_id] is String: return false
		var option := option_of(entry, picks[stage_id])
		if option.is_empty() or not option.get("advance", true): return false
	return true
