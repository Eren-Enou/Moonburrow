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
# Practice arrangements (a finished tale's `practice` scene), by tale id.
# Never saved: practising changes nothing and gives nothing.
var practice := {}
# Named moments seen while practising, by tale id, for this session only.
var seen_effects := {}
var casts := {}
# The workbench as it stands when a finished tale's experiment is visited
# again, by tale id. Never saved either.
var visiting := {}
# What a familiar has said while a scene with `occasional` remarks is being
# arranged, by tale id, for this session only: so a remark comes now and
# then, never after every choice, and each at most once.
var chatter := {}
# A redesign under way (a finished tale's `redesign` scene), by tale id:
# {"scene", "chosen"}. Never saved: only confirming keeps it, and cancelling
# leaves everything as it was.
var drafts := {}
# The tale whose draft is being remarked on just now. Everything else that is
# said of a finished tale is about what it remembers, never about a draft.
var remarking := ""

const STAGE_TYPES := ["talk", "gather", "give", "choose", "conversation", "arrange", "keeper", "name", "experiment", "stars"]
# Stages that happen in conversation with the familiar, rather than in the world.
const TALK_TYPES := ["talk", "choose", "conversation", "arrange", "keeper", "name", "experiment", "stars"]
# Parts an `optional` stage may be: ones that ask something of the player.
const OPTIONAL_TYPES := ["gather", "give", "keeper", "name"]
# What a conditional line may test (TALE_AUTHORING.md, "Lines").
const LINE_TESTS := ["home", "away", "choice", "scene", "tale_done", "named", "brought", "keeper_named", "discovered", "all", "not"]
const PLACEHOLDER := "\\{(choice|scene|keeper|name|discovery):([a-z0-9_]+)(?:\\.([a-z0-9_]+))?(?:\\.(color))?\\}"
# Conditions only tales use. Every Moon Journal idea kind works too.
const TALE_KINDS := ["familiar", "found", "grown", "keeper_changed", "tale"]
const DESTINATIONS := ["Home", "Wander", "Craft", "Decor", "Atelier", "Grimoire", "Journal", "Collections"]
const MAX_PICKS := 16
# A name the player gives something in a tale: short enough for any line.
const MAX_GIVEN_NAME := 24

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

# The tale as this player knows it. One rewritten since they told it is still
# the story they told (its `editions`), so a memory keeps its own words and
# one left half-way can be finished. A new telling is always the newest.
func tale(id: String) -> Dictionary:
	var item := find(id)
	if state == null or not item.has("editions"): return item
	if active(id): return edition_for(item, record().active[id])
	return edition_for(item, record().done[id]) if done(id) else item

static func edition_for(item: Dictionary, entry: Variant) -> Dictionary:
	if not entry is Dictionary: return item
	for older in item.get("editions", []):
		# Under way: at one of its parts. Finished: without what every ending
		# of the newest telling keeps.
		if entry.has("stage"):
			if older.stages.any(func(part: Dictionary) -> bool: return part.id == entry.stage): return edition(item, older)
		elif not entry.has(str(older.unless)): return edition(item, older)
	return item

# An edition is a whole telling; only what outlives one is shared.
static func edition(item: Dictionary, older: Dictionary) -> Dictionary:
	var shared := {}
	for key in ["id", "familiar", "requires", "reward"]: shared[key] = item[key]
	return shared.merged(older)

# Every telling a save may hold a record of, newest first.
static func tellings(item: Dictionary) -> Array:
	return [item] + item.get("editions", []).map(func(older: Dictionary) -> Dictionary: return edition(item, older))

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
	return data.tales.filter(func(item: Dictionary) -> bool: return status(item.id) != "waiting").map(func(item: Dictionary) -> Dictionary: return tale(item.id))

# Not yet offered, though its friend lives here: a tale with a `locked` line
# says in the Journal what it still waits for. Without one it stays counted.
func locked(id: String) -> bool:
	var item := tale(id)
	return status(id) == "waiting" and item.has("locked") and str(item.familiar) in state.value.familiars

func locked_shown() -> Array:
	return data.tales.filter(func(item: Dictionary) -> bool: return locked(item.id)).map(func(item: Dictionary) -> Dictionary: return tale(item.id))

func waiting_count() -> int:
	return data.tales.size() - shown().size() - locked_shown().size()

func stage(id: String) -> Dictionary:
	var item := tale(id)
	if item.is_empty() or not active(id): return {}
	var stage_id: String = record().active[id].stage
	# A record saved at a stage that has since been retired resumes at the
	# stage the tale names for it (nothing is rewritten until it moves on).
	stage_id = str(item.get("retired", {}).get("stages", {}).get(stage_id, stage_id))
	for entry in item.stages:
		if entry.id == stage_id: return entry
	return {}

# The parts this telling goes through: every stage but those whose `if` does
# not hold. The current one always counts, however it was reached.
func path(id: String) -> Array:
	var current := stage(id)
	return tale(id).get("stages", []).filter(func(entry: Dictionary) -> bool: return entry == current or not entry.has("if") or line_holds(id, entry["if"]))

func stage_number(id: String) -> int:
	var current := stage(id)
	return path(id).find(current) + 1 if not current.is_empty() else 0

# --- Conditions ----------------------------------------------------------

func met(condition: Dictionary, progress: Dictionary = {}) -> bool:
	var count := int(condition.get("count", 1))
	match str(condition.kind):
		"familiar": return str(condition.id) in state.value.familiars
		"found": return condition.ids.filter(func(point: String) -> bool: return point in state.value.wander.found).size() >= count
		"tale": return done(str(condition.id)) and (not condition.has("edition") or tale(str(condition.id)).get("edition", "") == condition.edition)
		"keeper_changed": return keeper_changed(progress.get("seen", {}))
		"grown": return grown(str(condition.family), int(condition.get("tier", 1)))
	return journal.met(condition)

# Something of that family, of that tier or higher, is growing on the
# Forage board or kept in the basket now. Nothing is spent by asking.
func grown(family: String, tier: int) -> bool:
	var held: Array = state.value.board.duplicate()
	for ingredient_id in state.value.inventory:
		if int(state.value.inventory[ingredient_id]) > 0: held.append(ingredient_id)
	for ingredient_id in held:
		var ingredient: Dictionary = catalog.find_entry("ingredients", str(ingredient_id))
		if not ingredient.is_empty() and str(ingredient.family) == family and int(ingredient.tier) >= tier: return true
	return false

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

# The brewed treats the player could hand over now for a give stage, the
# one chosen earlier (chosen_by) first.
func offerings_ready(id: String) -> Array:
	var ready: Array = stage(id).get("offerings", []).filter(func(offering: String) -> bool: return int(state.value.offerings.get(offering, 0)) > 0)
	var planned := planned_offering(id)
	if planned in ready:
		ready.erase(planned)
		ready.push_front(planned)
	return ready

# The treat chosen in the question a give stage names in `chosen_by`.
func planned_offering(id: String) -> String:
	var current := stage(id)
	if not current.has("chosen_by"): return ""
	return str(picks_of(id).get(str(current.chosen_by), ""))

# A stage's hint, with placeholders. For a give stage whose chosen treat is
# not in Craft yet, says so; any other listed treat still does.
func hint(id: String, entry: Dictionary) -> String:
	if entry == stage(id) and entry.get("type") == "give":
		var planned := planned_offering(id)
		var recipe := catalog.find_entry("recipes", planned) if not planned.is_empty() else {}
		if not recipe.is_empty() and state.value.familiars.size() < int(recipe.get("unlock", 0)):
			return "Craft offers the %s once %d friends live here. Any of the other treats will do just as well, if you change your mind." % [recipe.name, int(recipe.unlock)]
	if entry == stage(id) and entry.get("type") == "stars" and not sky_choice(id).is_empty() and entry.has("waking_hint"): return format_line(id, str(entry.waking_hint))
	return format_line(id, str(entry.get("hint", "")))

# Whether the current stage can be continued right now.
func ready(id: String) -> bool:
	var current := stage(id)
	match str(current.get("type", "")):
		"talk": return true
		"gather": return met_count(id) >= int(current.need)
		"give": return not offerings_ready(id).is_empty()
		"choose", "conversation", "arrange", "name", "experiment", "stars": return true
		"keeper": return not state.value.atelier.get("keeper_designs", []).is_empty()
	return false

# --- Progress ------------------------------------------------------------

# Begins a tale the player chose to help with. The caller saves.
func start(id: String) -> Dictionary:
	if done(id): return {"ok": false, "message": "That tale is finished, and yours to keep."}
	if active(id): return {"ok": false, "message": "That tale is already under way."}
	if not available(id): return {"ok": false, "message": "That tale is not ready to begin."}
	var item := tale(id)
	record().active[id] = {"stage": "", "picks": {}}
	# The first part always applies (validated), so this is stages[0].
	enter(id, next_stage(id, -1))
	return {"ok": true, "message": item.name + " — begun.", "lines": say(id, item.opening)}

# The next part after `index` that this telling goes through; {} at the end.
func next_stage(id: String, index: int) -> Dictionary:
	var stages: Array = tale(id).stages
	for at in range(index + 1, stages.size()):
		if not stages[at].has("if") or line_holds(id, stages[at]["if"]): return stages[at]
	return {}

# Leaves an optional part for another telling. Nothing is spent or recorded,
# and what would have mentioned it simply is not said.
func pass_by(id: String) -> Dictionary:
	var current := stage(id)
	if current.is_empty() or not current.get("optional", false): return {"ok": false, "message": "This part is the story itself."}
	return move_on(id, current, say(id, current.get("skip_lines", [])))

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
			lines = say(id, current.get("lines", []))
		"give":
			var offering := choice if not choice.is_empty() else str(offerings_ready(id).front() if not offerings_ready(id).is_empty() else "")
			if offering not in current.offerings: return {"ok": false, "message": "That is not something this tale is waiting for."}
			if int(state.value.offerings.get(offering, 0)) < 1: return {"ok": false, "message": "Brew %s in Craft first." % MoonCatalog.one(catalog.find_entry("recipes", offering).name)}
			state.value.offerings[offering] = int(state.value.offerings[offering]) - 1
			# What was actually shared, so later lines name the right treat.
			if current.get("remembers", false): record().active[id].picks[current.id] = offering
			lines = say(id, current.get("lines", []))
		"choose":
			var option := option_of(current, choice)
			if option.is_empty(): return {"ok": false, "message": "Choose one of the ideas."}
			if not option.get("advance", true):
				lines = say(id, as_lines(option.reply))
				return {"ok": true, "changed": false, "advanced": false, "lines": lines, "message": " ".join(lines)}
			record().active[id].picks[current.id] = option.id
			lines = say(id, as_lines(option.reply))
		"talk", "conversation":
			# A conversation's beats and answers were shown (and saved) as they
			# happened; continuing only says its closing lines, if any.
			lines = say(id, current.get("lines", []))
		"arrange":
			# Whatever is chosen is right. Untouched categories keep their
			# defaults, which are saved now so the memory shows them.
			var chosen := selection(id, str(current.scene))
			record().active[id]["scenes"] = record().active[id].get("scenes", {})
			record().active[id].scenes[str(current.scene)] = chosen
			lines = say(id, current.get("lines", []))
		"tend":
			# One action, always the right one; what was arranged stays as it is
			# and grows to its next phase. Moving on is what is saved, so a phase
			# once reached is never lost.
			var grew := {"scene": str(current.scene), "from": grown_to(id, str(current.scene)), "to": str(current.grows)}
			lines = say(id, current.get("lines", []))
			return move_on(id, current, lines).merged({"grew": grew})
		"experiment":
			if discovery(id, str(current.experiment)).is_empty(): return {"ok": false, "message": "Choose one to remember first. Any of them."}
			lines = say(id, current.get("lines", []))
		"stars":
			if sky_choice(id).is_empty() or stars_awake(id) < sky_groups(current, sky_choice(id)): return {"ok": false, "message": "Not every star is awake yet."}
			record().active[id].erase("awake")
			lines = say(id, current.get("lines", []))
		"keeper":
			# Who the player brings. Kept as they are now (a snapshot), so the
			# ending and the memory show them as they came, whatever changes later.
			var keeper := keeper_record(choice)
			if keeper.is_empty(): return {"ok": false, "message": "Choose one of your Keepers, or make one in the Atelier."}
			record().active[id]["keepers"] = record().active[id].get("keepers", {})
			record().active[id].keepers[str(current.id)] = {"id": keeper.id, "name": str(keeper.name), "appearance": keeper.appearance.duplicate(true)}
			lines = say(id, current.get("lines", []))
		"name":
			var given := choice.strip_edges()
			if not valid_given_name(given): return {"ok": false, "message": "A name of one to %d letters, on one line." % MAX_GIVEN_NAME}
			record().active[id]["names"] = record().active[id].get("names", {})
			record().active[id].names[str(current.id)] = given
			lines = say(id, current.get("lines", []))
	return move_on(id, current, lines)

func move_on(id: String, current: Dictionary, lines: Array) -> Dictionary:
	var next := next_stage(id, tale(id).stages.find(current))
	if next.is_empty(): return finish(id, lines)
	enter(id, next)
	return {"ok": true, "changed": true, "advanced": true, "lines": lines, "message": str(next.title)}

# One line, a few letters, and no braces: a name is only ever shown, and must
# never be mistaken for a placeholder or run on past its line.
static func valid_given_name(value: Variant) -> bool:
	if not value is String or value != value.strip_edges() or value.is_empty() or value.length() > MAX_GIVEN_NAME: return false
	for at in value.length():
		if value.unicode_at(at) < 32 or value.unicode_at(at) in [127, 0x2028, 0x2029] or value[at] in ["{", "}"]: return false
	return true

# What the player named at a `name` stage ("" if nothing yet).
func given_name(id: String, stage_id: String) -> String:
	var entry: Dictionary = record().active.get(id, record().done.get(id, {}))
	return str(entry.get("names", {}).get(stage_id, ""))

static func name_entry(item: Dictionary, stage_id: String) -> Dictionary:
	for entry in item.get("stages", []) + item.get("retired", {}).get("names", []):
		if entry.get("id") == stage_id and (entry.get("type") == "name" or entry.has("unsaid") and not entry.has("type")): return entry
	return {}

static func option_of(entry: Dictionary, option_id: String) -> Dictionary:
	for option in entry.get("options", []):
		if option.id == option_id: return option
	return {}

# The ending and the reward, applied once. Rewards that are already owned
# (a colour found some other way, say) are simply kept, never doubled.
func finish(id: String, lines: Array) -> Dictionary:
	var item := tale(id)
	var picks: Dictionary = record().active[id].picks.duplicate()
	var scenes: Dictionary = record().active[id].get("scenes", {}).duplicate(true)
	var guests: Dictionary = record().active[id].get("keepers", {}).duplicate(true)
	# A scene the ending shows but the player never arranged (a tale begun
	# before the scene existed) is kept with its defaults.
	var shown_scene := str(item.get("ending_scene", ""))
	if not shown_scene.is_empty() and not scenes.has(shown_scene): scenes[shown_scene] = selection(id, shown_scene)
	var given: Dictionary = record().active[id].get("names", {}).duplicate()
	var found: Dictionary = record().active[id].get("discoveries", {}).duplicate(true)
	# Whichever way the naming was passed by, what is kept has a name: a
	# finished record without one would be refused, and every save after it.
	for experiment_id in found:
		if not found[experiment_id].has("name"): found[experiment_id]["name"] = MoonExperiments.word(MoonExperiments.def(experiment_id), found[experiment_id], "phenomenon")
	record().active.erase(id)
	record().done[id] = {"picks": picks}
	if not found.is_empty(): record().done[id]["discoveries"] = found
	if not given.is_empty(): record().done[id]["names"] = given
	if not scenes.is_empty(): record().done[id]["scenes"] = scenes
	if not guests.is_empty(): record().done[id]["keepers"] = guests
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
	var ending := say(id, item.ending)
	return {"ok": true, "changed": true, "advanced": true, "finished": true, "lines": lines + ending, "rewards": gained, "message": item.name + " — finished.", "cue": str(item.get("ending_cue", "discovery"))}

func friends_phrase() -> String:
	var names: Array = state.value.familiars.map(func(familiar_id: String) -> String: return str(catalog.find_entry("familiars", familiar_id).name))
	if names.size() <= 1: return "".join(names)
	return ", ".join(names.slice(0, names.size() - 1)) + " and " + str(names.back())

func others_phrase(familiar_id: String) -> String:
	var names: Array = state.value.familiars.filter(func(other: String) -> bool: return other != familiar_id).map(func(other: String) -> String: return str(catalog.find_entry("familiars", other).name))
	if names.size() <= 1: return "".join(names)
	return ", ".join(names.slice(0, names.size() - 1)) + " and " + str(names.back())

# --- Lines ---------------------------------------------------------------
# A line is text, or {"text": ..., "if": test}. A conditional line is said
# only when its test holds, so a tale can mention who lives here, what the
# player chose earlier and how they arranged a scene, without branching.

static func as_lines(value: Variant) -> Array:
	return value if value is Array else [value]

static func line_text(line: Variant) -> String:
	return str(line.get("text", "")) if line is Dictionary else str(line)

# The choices made in this tale so far (begun or finished).
func picks_of(id: String) -> Dictionary:
	if active(id): return record().active[id].get("picks", {})
	if done(id): return record().done[id].get("picks", {})
	return {}

func line_holds(id: String, test: Dictionary) -> bool:
	if test.has("all"): return test.all.all(func(part: Dictionary) -> bool: return line_holds(id, part))
	if test.has("not"): return not line_holds(id, test["not"])
	var subject := str(test.get("tale", id))
	if test.has("home"): return str(test.home) in state.value.familiars
	if test.has("away"): return str(test.away) not in state.value.familiars
	if test.has("tale_done"): return done(str(test.tale_done))
	if test.has("named"): return not given_name(subject, str(test.named)).is_empty()
	if test.has("brought"): return not guest(subject, str(test.brought)).is_empty()
	# The Keeper brought there has a name of their own (Selene reads it out).
	if test.has("keeper_named"): return not str(guest(subject, str(test.keeper_named)).get("name", "")).strip_edges().is_empty()
	if test.has("discovered"):
		var found := discovery(subject, str(test.discovered))
		return not found.is_empty() and (not test.has("is") or found.phenomenon in as_lines(test.is))
	var wanted: Array = as_lines(test.get("is", []))
	if test.has("choice"): return str(picks_of(subject).get(str(test.choice), "")) in wanted
	if test.has("scene"):
		if not active(subject) and not done(subject): return false
		return str(spoken_selection(subject, str(test.scene)).get(str(test.get("category", "")), {}).get("option", "")) in wanted
	return false

# The lines that hold now, with their placeholders filled in.
func say(id: String, lines: Array) -> Array:
	var result: Array = []
	for line in lines:
		if line is Dictionary and line.has("if") and not line_holds(id, line["if"]): continue
		result.append(format_line(id, line_text(line)))
	return result

# {friends}: everyone who lives here; {others}: everyone but this tale's
# familiar; {choice:ID}: the word for what the player chose; {scene:ID.CAT}:
# the word for what they put in that part of a scene; {discovery:ID.name}: what
# they called what they found. What a player wrote is only ever put in, never
# read, so braces in it are just braces.
func format_line(id: String, text: String) -> String:
	var item := tale(id)
	text = text.replace("{friends}", friends_phrase()).replace("{others}", others_phrase(str(item.get("familiar", ""))))
	var pattern := RegEx.create_from_string(PLACEHOLDER)
	var whole := ""
	var from := 0
	for found in pattern.search_all(text):
		var word := ""
		if found.get_string(1) == "discovery":
			word = MoonExperiments.word(MoonExperiments.def(found.get_string(2)), discovery(id, found.get_string(2)), found.get_string(3))
		elif found.get_string(1) == "choice":
			var choice := choice_entry(item, found.get_string(2))
			var option := option_of(choice, str(picks_of(id).get(found.get_string(2), "")))
			# A tale begun before the question existed has no answer to name.
			word = str(option.get("word", option.get("text", choice.get("unsaid", ""))))
		elif found.get_string(1) == "keeper":
			word = guest_name(guest(id, found.get_string(2)))
		elif found.get_string(1) == "name":
			word = given_name(id, found.get_string(2))
			if word.is_empty(): word = str(name_entry(item, found.get_string(2)).get("unsaid", ""))
		else:
			var scene_id := found.get_string(2)
			var category := found.get_string(3)
			var pick: Dictionary = spoken_selection(id, scene_id).get(category, {})
			if found.get_string(4) == "color":
				# {scene:ID.CAT.color}: the colour chosen for that part.
				var colour := scene_color(scene_category(scene_def(scene_id), category), str(pick.get("color", "")))
				word = str(colour.get("word", str(colour.get("name", "")).to_lower()))
			else:
				var option := scene_option(scene_def(scene_id), category, str(pick.get("option", "")))
				word = str(option.get("word", str(option.get("name", "")).to_lower()))
		whole += text.substr(from, found.get_start() - from) + word
		from = found.get_end()
	return whole + text.substr(from)

# Where a choice lives: a choose stage, an asking beat of a conversation, a
# give stage that remembers what was given (its options are the offerings),
# or a retired question older records may still hold.
static func choice_entry(item: Dictionary, choice_id: String) -> Dictionary:
	for entry in item.get("stages", []):
		if entry.get("id") == choice_id and entry.get("type") in ["choose", "stars"]: return entry
		if entry.get("id") == choice_id and entry.get("type") == "give" and entry.get("remembers", false):
			return {"id": choice_id, "options": entry.get("offerings", []).map(func(offering: String) -> Dictionary: return {"id": offering})}
		for beat in entry.get("beats", []):
			if beat.get("id") == choice_id and beat.has("options"): return beat
	for question in item.get("retired", {}).get("questions", []):
		if question.get("id") == choice_id: return question
	return {}

static func choice_ids(item: Dictionary) -> Array:
	var result: Array = []
	for entry in item.get("stages", []):
		if entry.get("type") in ["choose", "stars"] or (entry.get("type") == "give" and entry.get("remembers", false)): result.append(entry.get("id"))
		for beat in entry.get("beats", []):
			if beat.has("options"): result.append(beat.get("id"))
	return result

static func retired_choice_ids(item: Dictionary) -> Array:
	return item.get("retired", {}).get("questions", []).map(func(question: Dictionary) -> String: return str(question.get("id", "")))

# --- A sky that wakes (Nyx) ------------------------------------------------
# A `stars` part: the player chooses one shape (an option, saved in picks
# like an answer, and remembered for good), then wakes its stars a group at a
# time, by touch or by button, in order, with no way to miss. Until the first
# group wakes the shape may be chosen again; after that it is this telling's.
# How many groups are awake is saved after each one, so leaving resumes there.
# The sky itself (painting, registered layers, touch points) is a JSON file
# made from Codex's manifests.

static var skies := {}

static func sky_def(path: String) -> Dictionary:
	if not skies.has(path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
		skies[path] = parsed if parsed is Dictionary else {}
	return skies[path]

static func sky_route(entry: Dictionary, shape: String) -> Dictionary:
	return sky_def(str(entry.get("sky", ""))).get("routes", {}).get(shape, {})

static func sky_groups(entry: Dictionary, shape: String) -> int:
	return sky_route(entry, shape).get("groups", []).size()

# The stars part being told now, or {}.
func sky_stage(id: String) -> Dictionary:
	var current := stage(id)
	return current if str(current.get("type", "")) == "stars" else {}

func sky_choice(id: String) -> String:
	var current := sky_stage(id)
	return str(record().active[id].picks.get(current.id, "")) if not current.is_empty() else ""

func stars_awake(id: String) -> int:
	return int(record().active[id].get("awake", 0)) if not sky_stage(id).is_empty() else 0

# Choosing a shape, or choosing another while none of it is awake. The caller saves.
func choose_sky(id: String, option_id: String) -> Dictionary:
	var current := sky_stage(id)
	if current.is_empty(): return {"ok": false, "message": "That sky is not here now."}
	if stars_awake(id) > 0: return {"ok": false, "message": "These stars are already waking."}
	var option := option_of(current, option_id)
	if option.is_empty(): return {"ok": false, "message": "Choose one of the shapes."}
	record().active[id].picks[current.id] = option.id
	return {"ok": true, "changed": true, "lines": say(id, as_lines(option.get("reply", [])))}

func clear_sky(id: String) -> Dictionary:
	var current := sky_stage(id)
	if current.is_empty() or stars_awake(id) > 0 or sky_choice(id).is_empty(): return {"ok": false, "message": "Nothing to choose again."}
	record().active[id].picks.erase(current.id)
	return {"ok": true, "changed": true, "lines": []}

# Wakes the next group. `group` is the one the touch or button was for (from
# 1): a second tap meant for a group already awake wakes nothing more.
func wake_stars(id: String, group: int) -> Dictionary:
	var current := sky_stage(id)
	var shape := sky_choice(id)
	if current.is_empty() or shape.is_empty(): return {"ok": false, "message": "Choose a shape first."}
	var awake := stars_awake(id)
	if group != awake + 1 or awake >= sky_groups(current, shape): return {"ok": false, "message": "Those stars are awake."}
	record().active[id]["awake"] = awake + 1
	var said: Array = option_of(current, shape).get("wakes", [])
	return {"ok": true, "changed": true, "awake": awake + 1, "lines": say(id, as_lines(said[awake] if awake < said.size() else []))}

# Whether a point on the sky, in its own pixels, is near enough the stars
# that wake next: within reach of one of them, or of a line between two.
static func sky_hears(entry: Dictionary, shape: String, awake: int, point: Vector2) -> bool:
	var groups: Array = sky_route(entry, shape).get("groups", [])
	if awake < 0 or awake >= groups.size(): return false
	var reach := float(sky_def(str(entry.get("sky", ""))).get("reach", 84.0))
	var group: Dictionary = groups[awake]
	for node in group.nodes:
		if point.distance_to(Vector2(node[0], node[1])) <= reach: return true
	for segment in group.segments:
		var a := Vector2(segment[0][0], segment[0][1])
		var b := Vector2(segment[1][0], segment[1][1])
		if point.distance_to(Geometry2D.get_closest_point_to_segment(point, a, b)) <= reach: return true
	return false

# The layers of a sky as it stands: the painting, the awake groups' trails,
# then exactly one layer of stars. No shape: the painting alone.
static func sky_layers(entry: Dictionary, shape: String, awake: int) -> Array:
	var sky := sky_def(str(entry.get("sky", "")))
	var layers: Array = [{"art": str(sky.get("background", "")), "at": [0, 0]}]
	var route := sky_route(entry, shape)
	if route.is_empty(): return layers
	for index in mini(awake, route.trails.size()): layers.append({"art": str(route.trails[index][0]), "at": route.trails[index][1]})
	var stars: Array = route.stars
	layers.append({"art": str(stars[clampi(awake, 0, stars.size() - 1)][0]), "at": stars[clampi(awake, 0, stars.size() - 1)][1]})
	return layers

# A finished telling's sky, every star awake, for its later pages and memory.
func kept_sky(id: String, stage_id: String) -> Dictionary:
	for entry in tale(id).get("stages", []):
		if entry.get("id") == stage_id and entry.get("type") == "stars":
			var shape := str(picks_of(id).get(stage_id, ""))
			return {"entry": entry, "shape": shape, "awake": sky_groups(entry, shape)} if not shape.is_empty() else {}
	return {}

# --- Conversations -------------------------------------------------------
# A conversation stage is a few beats: lines, and sometimes a question with
# answers. Every answer moves the conversation on; answers only change what
# is said (now and later), never what the player can do or earn.

# Records an answer in the current conversation. The caller saves. Where the
# question is what to call a discovery, the answer names it too: `written` is
# the player's own, for the answer that asks for one.
func answer(id: String, beat_id: String, option_id: String, written: String = "") -> Dictionary:
	var current := stage(id)
	if str(current.get("type", "")) != "conversation": return {"ok": false, "message": "That conversation is over."}
	var beat: Dictionary = {}
	for candidate in current.beats:
		if candidate.get("id") == beat_id: beat = candidate
	var option := option_of(beat, option_id)
	if option.is_empty(): return {"ok": false, "message": "Choose one of the answers."}
	if beat.has("names"):
		var found := discovery(id, str(beat.names))
		if found.is_empty(): return {"ok": false, "message": "There is nothing to name yet."}
		var name := MoonExperiments.tidy_name(written if option.get("write", false) else format_line(id, str(option.get("called", ""))))
		if not MoonExperiments.valid_name(name): return {"ok": false, "message": "Anything from one to %d letters, on one line." % MoonExperiments.MAX_NAME}
		found["name"] = name
	record().active[id].picks[beat_id] = option_id
	return {"ok": true, "changed": true, "lines": say(id, as_lines(option.reply))}

# Where to pick a conversation up again: just after the last question
# answered, so nothing is asked twice and nothing is skipped.
func resume_beat(id: String) -> int:
	var current := stage(id)
	var start := 0
	var picks := picks_of(id)
	for index in current.get("beats", []).size():
		var beat: Dictionary = current.beats[index]
		if beat.has("options") and picks.has(str(beat.id)): start = index + 1
	return next_beat(id, start)

# The first beat from `index` on that is part of this telling (a beat may
# have an `if`); the number of beats when there is none left.
func next_beat(id: String, index: int) -> int:
	var beats: Array = stage(id).get("beats", [])
	while index < beats.size() and beats[index].has("if") and not line_holds(id, beats[index]["if"]): index += 1
	return index

# --- Arrangement scenes --------------------------------------------------
# A small picture the player arranges: a few categories (a tablecloth, a tea
# set...), each a choice of option and sometimes a colour. No option is
# better than another, nothing costs anything, and the result is kept.

static func scene_def(scene_id: String) -> Dictionary:
	for entry in shared_data().get("scenes", []):
		if entry.id == scene_id: return entry
	return {}

static func scene_category(scene: Dictionary, category_id: String) -> Dictionary:
	for category in scene.get("categories", []):
		if category.id == category_id: return category
	return {}

# Retired options (and colours) are kept so older arrangements still load
# and draw; they are never offered.
static func scene_option(scene: Dictionary, category_id: String, option_id: String) -> Dictionary:
	var category := scene_category(scene, category_id)
	for option in category.get("options", []) + category.get("retired_options", []):
		if option.id == option_id: return option
	return {}

# A colour offered in a category, or a retired one an older record kept.
static func scene_color(category: Dictionary, color_id: String) -> Dictionary:
	for entry in category.get("colors", []) + category.get("retired_colors", []):
		if entry.get("id") == color_id: return entry
	return {}

static func default_selection(category: Dictionary) -> Dictionary:
	var colors: Array = category.get("colors", [])
	return {"option": str(category.get("default", category.options[0].id)), "color": str(colors[0].id) if not colors.is_empty() else ""}

# This tale's arrangement of a scene, every category filled in.
func selection(id: String, scene_id: String) -> Dictionary:
	var saved: Dictionary = {}
	if active(id): saved = record().active[id].get("scenes", {}).get(scene_id, {})
	elif drafts.has(id) and scene_id == drafts[id].scene: saved = drafts[id].chosen
	elif scene_id == practice_scene(id): saved = practice.get(id, {})
	elif done(id): saved = record().done[id].get("scenes", {}).get(scene_id, {})
	return completed(scene_id, saved)

# The answer a scene's category was actually given in this tale's record, or
# "" if none was saved: never a default (the ending paintings, Treatment B).
func recorded_option(id: String, scene_id: String, category_id: String) -> String:
	var entry: Dictionary = record().active.get(id, record().done.get(id, {}))
	var saved: Variant = entry.get("scenes", {}).get(scene_id, {}).get(category_id, {})
	return str(saved.get("option", "")) if saved is Dictionary else ""

# What the tale itself holds: the arrangement under way, or the one its memory
# keeps. Never a draft and never a practice.
func kept_arrangement(id: String, scene_id: String) -> Dictionary:
	if done(id) and tale(id).has("redesign") and not has_original(id): return {}
	var entry: Dictionary = record().active.get(id, record().done.get(id, {}))
	return completed(scene_id, entry.get("scenes", {}).get(scene_id, {}))

# Whether a finished tale holds the whole of what it first made. If not, it
# is not guessed at: no picture, no line about it, and nothing to redesign.
func has_original(id: String) -> bool:
	var scene_id := str(tale(id).get("redesign", {}).get("scene", ""))
	var first: Dictionary = record().done.get(id, {}).get("scenes", {}).get(scene_id, {})
	return not first.is_empty() and scene_def(scene_id).get("categories", []).all(func(category: Dictionary) -> bool: return first.has(category.id))

# The arrangement words are about. An open redesign is only spoken of by the
# remarks made while arranging it (`remarking`): a memory, an afterword or
# another tale's line goes on describing what was made.
func spoken_selection(id: String, scene_id: String) -> Dictionary:
	if done(id) and tale(id).has("redesign") and remarking != id: return kept_arrangement(id, scene_id)
	return selection(id, scene_id)

# Every category of the scene, as saved or else at its default.
static func completed(scene_id: String, saved: Dictionary) -> Dictionary:
	var result := {}
	for category in scene_def(scene_id).get("categories", []):
		result[category.id] = saved.get(category.id, default_selection(category)).duplicate()
	return result

# Changes one part of the scene being arranged now. The caller saves.
func arrange(id: String, category_id: String, option_id: String, color_id: String = "") -> Dictionary:
	var scene := scene_def(arranging(id))
	if scene.is_empty(): return {"ok": false, "message": "There is nothing to arrange just now."}
	var category := scene_category(scene, category_id)
	var option := scene_option(scene, category_id, option_id)
	if option.is_empty() or option not in category.get("options", []): return {"ok": false, "message": "That is not one of the choices."}
	var chosen := selection(id, scene.id)
	var before: Dictionary = chosen[category_id]
	var offered_colors: Array = category.get("colors", [])
	if color_id.is_empty():
		color_id = before.color
		# Choosing anew never keeps a retired colour.
		if not offered_colors.any(func(entry: Dictionary) -> bool: return entry.id == color_id): color_id = str(offered_colors[0].id) if not offered_colors.is_empty() else ""
	if not category.get("colors", []).any(func(entry: Dictionary) -> bool: return entry.id == color_id) and not color_id.is_empty(): return {"ok": false, "message": "That is not one of the colours."}
	# What a combination brings about is only seen once everything has grown.
	var settled := full_grown(scene, grown_to(id, scene.id))
	var effects_before := effects(scene, selection(id, scene.id))
	chosen[category_id] = {"option": option_id, "color": color_id}
	if active(id):
		var progress: Dictionary = record().active[id]
		if not progress.has("scenes"): progress["scenes"] = {}
		progress.scenes[scene.id] = chosen
	elif drafts.has(id): drafts[id] = {"scene": scene.id, "chosen": chosen, "seen": false}
	else: practice[id] = chosen
	var reaction := ""
	if before.option != option_id: reaction = str(option.get("reaction", ""))
	elif before.color != color_id: reaction = str(category.get("color_reaction", ""))
	# A combination that has just come together says its own line instead.
	for effect in effects(scene, chosen):
		if settled and effect not in effects_before and effect.has("reaction"): reaction = str(effect.reaction)
	if scene.has("occasional"): reaction = now_and_then(id, scene, category_id, before, chosen[category_id], reaction)
	remarking = id
	var remark := format_line(id, reaction) if not reaction.is_empty() else ""
	remarking = ""
	return {"ok": true, "changed": true, "reaction": remark}

# A familiar who only remarks now and then (a scene's `occasional`): never on
# two choices running, each remark once a session, and something to say about
# coming back to an earlier idea, or about carrying on, as well as the choice
# itself. Nothing here is saved, and no choice is ever better for it.
func now_and_then(id: String, scene: Dictionary, category_id: String, before: Dictionary, after: Dictionary, reaction: String) -> String:
	if not chatter.has(id) or chatter[id].scene != scene.id: chatter[id] = {"scene": scene.id, "choices": 0, "said": [], "resting": false, "tried": {}}
	var talk: Dictionary = chatter[id]
	talk.choices += 1
	var tried: Array = talk.tried.get(category_id, [before])
	var returning: bool = after in tried and after != before
	if after not in tried: tried.append(after)
	talk.tried[category_id] = tried
	var remarks: Dictionary = scene.occasional
	# The choice's own line first; coming back to one already remarked on is
	# a change of mind.
	var candidates: Array = []
	if not reaction.is_empty(): candidates.append(reaction)
	if returning and remarks.has("changed_mind"): candidates.append(str(remarks.changed_mind))
	for later in remarks.get("later", []):
		if talk.choices >= int(later.after): candidates.append(str(later.line))
	if talk.resting:
		talk.resting = false
		return ""
	for line in candidates:
		if line in talk.said: continue
		talk.said.append(line)
		talk.resting = true
		return line
	return ""

# The layers to draw for this tale's arrangement, in order: the scene's own
# base, then each chosen option's layers, tinted by its category's colour
# where a layer asks for it, or the file painted in that colour (`by_color`).
# A layer may sit at a place in the scene's `canvas` (`at`, its top-left);
# otherwise it fills the frame.
#
# An arrangement that holds a retired choice was made for the older pictures:
# it is drawn whole in them (`legacy_base`, each option's `legacy_layers`),
# never as old pieces on new art.
#
# A scene with `growth` also draws the phase it has reached (or the `phase`
# asked for); its combination effects are what the last phase looks like.
func scene_layers(id: String, scene_id: String, arrangement: Dictionary = {}, phase: String = "") -> Array:
	var scene := scene_def(scene_id)
	if phase.is_empty(): phase = grown_to(id, scene_id)
	var chosen := completed(scene_id, arrangement) if not arrangement.is_empty() else selection(id, scene_id)
	var older := scene.has("legacy_base") and arranged_before(scene, chosen)
	var result: Array = []
	for layer in scene.get("legacy_base" if older else "base", []): result.append(drawn(layer, "", Color.WHITE))
	for category in scene.get("categories", []):
		var pick: Dictionary = chosen[category.id]
		var tint := Color.WHITE
		for entry in category.get("colors", []):
			if entry.id == pick.color: tint = Color(entry.rgba[0], entry.rgba[1], entry.rgba[2], 1.0)
		for entry in category.get("retired_colors", []):
			if entry.id == pick.color: tint = Color(entry.rgba[0], entry.rgba[1], entry.rgba[2], 1.0)
		var option := scene_option(scene, category.id, pick.option)
		for layer in option.get("legacy_layers" if older and option.has("legacy_layers") else "layers", []):
			result.append(drawn(layer, str(pick.color), tint if layer.get("tint", false) else Color.WHITE))
	for entry in scene.get("growth", []):
		if entry.id == phase:
			for layer in entry.get("layers", []): result.append(drawn(layer, "", Color.WHITE))
	if full_grown(scene, phase):
		for effect in effects(scene, chosen):
			for layer in effect.get("layers", []): result.append(drawn(layer, "", Color.WHITE))
	# A painted frame holds whoever was brought to that part, as they were
	# then. With nobody brought it stays the empty frame the painting shows.
	for layer in result:
		if layer.has("keeper"): layer.appearance = guest(id, layer.keeper).get("appearance", {})
	result = result.filter(func(layer: Dictionary) -> bool: return not layer.has("keeper") or not layer.appearance.is_empty())
	# A frame's rim belongs to the portrait in it: no portrait, the painting alone.
	result = result.filter(func(layer: Dictionary) -> bool: return not layer.has("with_keeper") or not guest(id, layer.with_keeper).is_empty())
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.order < b.order)
	return result

static func drawn(layer: Dictionary, color_id: String, tint: Color) -> Dictionary:
	if layer.has("keeper"): return {"art": "", "keeper": str(layer.keeper), "order": float(layer.get("order", 0)), "tint": Color.WHITE, "at": Vector2(layer.at[0], layer.at[1]), "size": Vector2(layer.size[0], layer.size[1]), "surface": layer.get("surface", {})}
	var art := str(layer.by_color.get(color_id, "")) if layer.has("by_color") else str(layer.art)
	var result := {"art": art, "order": float(layer.get("order", 0)), "tint": tint}
	if layer.has("at"): result.at = Vector2(layer.at[0], layer.at[1])
	if layer.has("with_keeper"): result.with_keeper = str(layer.with_keeper)
	return result

# --- Growing ---------------------------------------------------------------
#
# A scene with `growth` (a list of phases, in order) grows as the tale goes on:
# a part with `grown` ({"scene", "phase"}) is where that phase is reached. It
# is read from where the tale has got to, so nothing more is saved, nothing is
# timed, and a closed game comes back to exactly the phase it left. A finished
# tale is full grown.

static func full_grown(scene: Dictionary, phase: String) -> bool:
	var phases: Array = scene.get("growth", [])
	return phases.is_empty() or str(phases.back().id) == phase

# The phase this telling has reached ("" for a scene that does not grow).
func grown_to(id: String, scene_id: String) -> String:
	var phases: Array = scene_def(scene_id).get("growth", [])
	if phases.is_empty(): return ""
	if not active(id): return str(phases.back().id)
	var current := stage(id)
	var reached := str(phases[0].id)
	for entry in path(id):
		if str(entry.get("grown", {}).get("scene", "")) == scene_id: reached = str(entry.grown.phase)
		if entry == current: break
	return reached

# The phase before this one ("" for the first).
static func phase_before(scene_id: String, phase: String) -> String:
	var phases: Array = scene_def(scene_id).get("growth", []).map(func(entry: Dictionary) -> String: return str(entry.id))
	return str(phases[phases.find(phase) - 1]) if phases.find(phase) > 0 else ""

# Whether an arrangement holds something only the older pictures have.
static func arranged_before(scene: Dictionary, chosen: Dictionary) -> bool:
	for category in scene.get("categories", []):
		var pick: Dictionary = chosen.get(category.id, {})
		if category.get("retired_options", []).any(func(option: Dictionary) -> bool: return option.id == pick.get("option")): return true
		if category.get("retired_colors", []).any(func(entry: Dictionary) -> bool: return entry.id == pick.get("color")): return true
	return false

# The size a scene's pieces are placed in, or none when every layer fills it.
static func scene_canvas(scene_id: String) -> Vector2:
	var scene := scene_def(scene_id)
	return Vector2(scene.canvas[0], scene.canvas[1]) if scene.has("canvas") else Vector2.ZERO

# The scene being arranged now: an arrange stage's, or a finished tale's
# practice scene. "" when there is none.
func arranging(id: String) -> String:
	if active(id):
		var current := stage(id)
		return str(current.scene) if str(current.get("type", "")) == "arrange" else ""
	if drafts.has(id): return str(drafts[id].scene)
	return practice_scene(id)

# --- Redesigning what a finished tale made ------------------------------------
#
# A tale with `"redesign": {"scene": "<id>"}` (one of its own arrange scenes)
# keeps two things once finished: the arrangement as it was made, which its
# memory shows for ever (`done[id].scenes`), and the arrangement as it stands
# now (`done[id].current`), which can be changed as often as the player likes.
# A redesign starts from what stands now, changes only a draft, and is kept
# only when confirmed; cancelling leaves everything as it was. Nothing is
# given, spent or counted, so a redesign can never give a reward twice.
# Morel's garden is the reason for it (docs/tales/MOREL_ARCHITECTURE.md).

func redesign_scene(id: String) -> String:
	return str(tale(id).get("redesign", {}).get("scene", "")) if done(id) and has_original(id) else ""

# Words a tale may give its redesign in place of these.
const REDESIGN_WORDS := {"visit": "Visit it", "current_title": "", "greeting": "", "redesign": "Redesign", "invite": "", "preview": "Preview",
	"preview_line": "Keep it this way? The memory of the first one stays as it was.", "edit": "Keep arranging", "cancel": "Cancel", "confirm": "Confirm",
	"changed": "", "unchanged": "", "restored": "", "remember": "Remember it", "close": "Close"}

func redesign_word(id: String, key: String) -> String:
	return str(tale(id).get("redesign", {}).get(key, REDESIGN_WORDS.get(key, "")))

# As it was made: what the memory shows, never changed by a redesign.
func remembered_arrangement(id: String) -> Dictionary:
	var scene_id := redesign_scene(id)
	if scene_id.is_empty(): return {}
	return completed(scene_id, record().done[id].get("scenes", {}).get(scene_id, {}))

# As it stands now: the last redesign confirmed, or else as it was made.
func current_arrangement(id: String) -> Dictionary:
	var scene_id := redesign_scene(id)
	if scene_id.is_empty(): return {}
	var entry: Dictionary = record().done[id]
	return completed(scene_id, entry.get("current", {}).get(scene_id, entry.get("scenes", {}).get(scene_id, {})))

func redesigning(id: String) -> bool:
	return drafts.has(id)

# Starts a redesign from what stands now. While it lasts, `arrange` changes
# the draft and `selection` shows it.
func begin_redesign(id: String) -> bool:
	var scene_id := redesign_scene(id)
	if scene_id.is_empty(): return false
	drafts[id] = {"scene": scene_id, "chosen": current_arrangement(id), "seen": false}
	chatter.erase(id)
	return true

# The draft is being looked at as it would be. Only what was looked at can be
# kept: any further choice has to be looked at again.
func preview_redesign(id: String) -> bool:
	if not drafts.has(id): return false
	drafts[id].seen = true
	return true

# Keeps the draft as what stands now. The caller saves. `kept` is how it
# compares: "unchanged", "restored" (the first arrangement, back again) or
# "changed".
func confirm_redesign(id: String) -> Dictionary:
	if not drafts.has(id) or redesign_scene(id).is_empty():
		drafts.erase(id)
		return {"ok": false, "message": "There is nothing being redesigned."}
	if not drafts[id].seen: return {"ok": false, "message": "Look it over first."}
	var draft: Dictionary = drafts[id]
	drafts.erase(id)
	if same_arrangement(draft.chosen, current_arrangement(id)): return {"ok": true, "changed": false, "kept": "unchanged"}
	record().done[id]["current"] = {draft.scene: draft.chosen.duplicate(true)}
	return {"ok": true, "changed": true, "kept": "restored" if same_arrangement(draft.chosen, remembered_arrangement(id)) else "changed"}

static func same_arrangement(one: Dictionary, other: Dictionary) -> bool:
	return JSON.stringify(one, "", true) == JSON.stringify(other, "", true)

# Leaves everything as it was.
func cancel_redesign(id: String) -> void:
	drafts.erase(id)

func practice_scene(id: String) -> String:
	return str(tale(id).get("practice", {}).get("scene", "")) if done(id) else ""

# Starts practising afresh: the scene's defaults, nothing kept from before.
func begin_practice(id: String) -> bool:
	if practice_scene(id).is_empty(): return false
	practice.erase(id)
	return true

# Every part chosen at random, different from what is there.
func surprise_practice(id: String, rng: RandomNumberGenerator = null) -> void:
	var scene := scene_def(practice_scene(id))
	if scene.is_empty() or active(id): return
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	var before := JSON.stringify(selection(id, scene.id))
	for attempt in 8:
		var chosen := {}
		for category in scene.categories:
			var colors: Array = category.get("colors", [])
			chosen[category.id] = {"option": category.options[rng.randi_range(0, category.options.size() - 1)].id, "color": colors[rng.randi_range(0, colors.size() - 1)].id if not colors.is_empty() else ""}
		practice[id] = chosen
		if JSON.stringify(chosen) != before: return

# What happens when the spell is cast as it stands: {"line", "names"}. The
# combination's own moments if it has any, otherwise one of the practice's
# ordinary lines. Named moments are noted for as long as the game is open.
func cast_practice(id: String) -> Dictionary:
	var scene := scene_def(practice_scene(id))
	if scene.is_empty() or active(id): return {"line": "", "names": []}
	var happening := effects(scene, selection(id, scene.id))
	var spoken: Array = happening.filter(func(effect: Dictionary) -> bool: return effect.has("reaction"))
	var ordinary: Array = tale(id).practice.get("cast", [])
	# Cast again, and it says something else if there is something else to say.
	var turn := int(casts.get(id, 0))
	casts[id] = turn + 1
	var line := ""
	if not spoken.is_empty(): line = str(spoken[turn % spoken.size()].reaction)
	elif not ordinary.is_empty(): line = str(ordinary[turn % ordinary.size()])
	var names: Array = []
	for effect in happening:
		if not effect.has("name"): continue
		names.append(str(effect.name))
		if not seen_effects.has(id): seen_effects[id] = []
		if str(effect.name) not in seen_effects[id]: seen_effects[id].append(str(effect.name))
	return {"line": format_line(id, line), "names": names}

# A scene's combination effects that hold for this arrangement. Every
# combination is a good one; these are just extra things that happen.
static func effects(scene: Dictionary, chosen: Dictionary) -> Array:
	var result: Array = []
	for effect in scene.get("effects", []):
		var holds := true
		for category_id in effect.when:
			var wanted: Variant = effect.when[category_id]
			var picked := str(chosen.get(category_id, {}).get("option", ""))
			if not (picked in wanted if wanted is Array else picked == str(wanted)): holds = false
		if holds: result.append(effect)
	return result

# --- Experiments ---------------------------------------------------------
# Two specimens beside something curious and a way to encourage it
# (MoonExperiments). The bench is saved as it stands; what the player chose to
# remember is kept apart from it, and only choosing again replaces it.

# What the player found and chose to remember ({} if nothing yet).
func discovery(id: String, experiment_id: String) -> Dictionary:
	var entry: Dictionary = record().active.get(id, record().done.get(id, {}))
	return entry.get("discoveries", {}).get(experiment_id, {})

# The experiment that can be tried now: the current part's, or the one a
# finished tale's practice leaves on the bench. "" when there is none.
func experimenting(id: String) -> String:
	if active(id):
		var current := stage(id)
		return str(current.experiment) if str(current.get("type", "")) == "experiment" else ""
	return practice_bench(id)

func practice_bench(id: String) -> String:
	return str(tale(id).get("practice", {}).get("experiment", "")) if done(id) else ""

# Back at the bench for its own sake, with what was remembered set out again.
func begin_visit(id: String) -> bool:
	var experiment_id := practice_bench(id)
	if experiment_id.is_empty(): return false
	visiting[id] = MoonExperiments.empty_bench()
	var kept := discovery(id, experiment_id)
	if not kept.is_empty(): visiting[id].merge({"beside": kept.beside.duplicate(), "method": str(kept.method)}, true)
	return true

func bench(id: String) -> Dictionary:
	var experiment_id := experimenting(id)
	if experiment_id.is_empty(): return MoonExperiments.empty_bench()
	if not active(id):
		if not visiting.has(id): visiting[id] = MoonExperiments.empty_bench()
		return visiting[id]
	return record().active[id].get("benches", {}).get(experiment_id, MoonExperiments.empty_bench())

func set_bench(id: String, value: Dictionary) -> Dictionary:
	if not active(id):
		visiting[id] = value
		return {"ok": true, "changed": false}
	var progress: Dictionary = record().active[id]
	if not progress.has("benches"): progress["benches"] = {}
	progress.benches[experimenting(id)] = value
	return {"ok": true, "changed": true}

# Sets a specimen beside the stone, or takes it away again. With both places
# taken, the one put there longest ago makes room.
func set_beside(id: String, specimen_id: String) -> Dictionary:
	var experiment := MoonExperiments.def(experimenting(id))
	if MoonExperiments.specimen(experiment, specimen_id).is_empty(): return {"ok": false, "message": "That is not one of the specimens."}
	var now := bench(id).duplicate(true)
	var at: int = now.beside.find(specimen_id)
	if at >= 0: now.beside[at] = ""
	else:
		at = now.beside.find("")
		if at < 0: at = int(now.next)
		now.beside[at] = specimen_id
		now.next = 1 - at
	now.seen = false
	return set_bench(id, now)

func encourage(id: String, method_id: String) -> Dictionary:
	if MoonExperiments.method(MoonExperiments.def(experimenting(id)), method_id).is_empty(): return {"ok": false, "message": "That is not one of the ways."}
	var now := bench(id).duplicate(true)
	now.method = method_id
	now.seen = false
	return set_bench(id, now)

func can_observe(id: String) -> bool:
	var now := bench(id)
	return not MoonExperiments.together(MoonExperiments.def(experimenting(id)), now.beside).is_empty() and now.method != ""

# Something happens, always. Looking costs nothing and can be done for ever.
func observe(id: String) -> Dictionary:
	var experiment := MoonExperiments.def(experimenting(id))
	if not can_observe(id): return {"ok": false, "message": "Two things beside it, and a way to ask."}
	var now := bench(id).duplicate(true)
	now.seen = true
	now.times = mini(int(now.times) + 1, MoonExperiments.MAX_TIMES)
	var remarks := {}
	if active(id) and int(now.times) == 1: remarks["before"] = str(experiment.remarks.first)
	if active(id) and int(now.times) == int(experiment.get("several_after", 3)): remarks["after"] = str(experiment.remarks.several)
	var result := set_bench(id, now)
	return result.merged({"phenomenon": MoonExperiments.together(experiment, now.beside), "remarks": remarks})

# Everything stays where it is; what happened fades.
func try_again(id: String) -> Dictionary:
	var now := bench(id).duplicate(true)
	now.seen = false
	return set_bench(id, now).merged({"remark": str(MoonExperiments.def(experimenting(id)).get("remarks", {}).get("again", ""))})

# Keeps what is on the bench now as the one to remember. Only in the tale
# itself: a visit afterwards changes no memory.
func keep_discovery(id: String) -> Dictionary:
	var experiment_id := experimenting(id)
	var now := bench(id)
	if not active(id) or experiment_id.is_empty() or not now.seen: return {"ok": false, "message": "Observe the stone first."}
	var experiment := MoonExperiments.def(experiment_id)
	var progress: Dictionary = record().active[id]
	if not progress.has("discoveries"): progress["discoveries"] = {}
	progress.discoveries[experiment_id] = {"beside": now.beside.duplicate(), "phenomenon": str(MoonExperiments.together(experiment, now.beside).id), "method": str(now.method)}
	return {"ok": true, "changed": true, "remark": str(experiment.remarks.chosen)}

# Whether what is on the bench is the very thing that will be remembered.
func is_kept(id: String) -> bool:
	var kept := discovery(id, experimenting(id))
	var now := bench(id)
	return not kept.is_empty() and kept.method == now.method and kept.phenomenon == MoonExperiments.together(MoonExperiments.def(experimenting(id)), now.beside).get("id", "")

# --- Memories and afterwords ---------------------------------------------

# A finished tale, remembered: its memory lines, what the player chose and
# the scene they arranged. Reading it again gives nothing and changes nothing.
func memory(id: String) -> Dictionary:
	var item := tale(id)
	if not done(id): return {}
	var lines := say(id, item.get("memory", []))
	var picks := picks_of(id)
	for choice_id in choice_ids(item) + retired_choice_ids(item):
		var option := option_of(choice_entry(item, choice_id), str(picks.get(choice_id, "")))
		if option.has("remember"): lines.append_array(say(id, as_lines(option.remember)))
	for entry in item.stages + item.get("retired", {}).get("names", []):
		if not given_name(id, str(entry.id)).is_empty() and entry.has("remember"): lines.append_array(say(id, as_lines(entry.remember)))
	var shown := guest(id, str(item.get("ending_keeper", "")))
	return {"lines": lines, "ending": say(id, item.ending), "scene": str(item.get("ending_scene", "")), "discovery": discovery(id, str(item.get("ending_discovery", ""))), "keeper": shown, "keeper_now": guest_now(shown)}

# --- Keepers in tales ----------------------------------------------------

func keeper_record(keeper_id: String) -> Dictionary:
	for keeper in state.value.atelier.get("keeper_designs", []):
		if keeper.id == keeper_id: return keeper
	return {}

# The Keeper chosen at a keeper stage, as they were then ({} if none yet).
func guest(id: String, stage_id: String) -> Dictionary:
	var entry: Dictionary = record().active.get(id, record().done.get(id, {}))
	return entry.get("keepers", {}).get(stage_id, {})

static func guest_name(snapshot: Dictionary) -> String:
	return str(snapshot.name) if not str(snapshot.get("name", "")).is_empty() else "your Keeper"

# How the remembered Keeper compares with the sketchbook now: "same",
# "changed" (edited since), "gone" (removed since) or "" (none remembered).
func guest_now(snapshot: Dictionary) -> String:
	if snapshot.is_empty(): return ""
	var now := keeper_record(str(snapshot.id))
	if now.is_empty(): return "gone"
	# Compared as saved (sorted JSON), so a number read back from the save
	# file as 1.0 still equals the 1 it was written as.
	return "same" if JSON.stringify(now.appearance) == JSON.stringify(snapshot.appearance) and str(now.name) == str(snapshot.name) else "changed"

# Things a familiar may mention after a tale is finished: its own familiar
# by default, or another ("by"), when that friend lives here.
func afterwords(familiar_id: String) -> Array:
	var result: Array = []
	for newest in data.tales:
		if not done(newest.id): continue
		var item := tale(newest.id)
		for line in item.get("afterwards", []):
			var speaker := str(line.get("by", item.familiar)) if line is Dictionary else str(item.familiar)
			if speaker != familiar_id or speaker not in state.value.familiars: continue
			result.append_array(say(item.id, [line]))
	return result

# --- Guidance ------------------------------------------------------------

# The tale this familiar would like to talk about right now: one ready to
# begin, or one whose current stage is a conversation or a choice.
func talk_for(familiar_id: String) -> String:
	for item in data.tales:
		if item.familiar != familiar_id: continue
		if available(item.id): return item.id
		if active(item.id) and str(stage(item.id).type) in TALK_TYPES: return item.id
	return ""

# A short line for the Home ideas card: the most useful next step, if any.
func suggestion() -> Dictionary:
	for item in data.tales:
		if active(item.id) and ready(item.id) and str(stage(item.id).type) in ["gather", "give"]:
			return {"text": "Ready to continue: %s" % tale(item.id).name, "target": item.id}
	for item in data.tales:
		if active(item.id) and str(stage(item.id).type) in TALK_TYPES:
			return {"text": "%s: %s" % [tale(item.id).name, stage(item.id).title], "target": item.id}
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
	var every: Array = data.tales.duplicate()
	for item in data.tales:
		errors.append_array(check_editions(item))
		every.append_array(tellings(item).slice(1))
	for item in every:
		var older: bool = item.has("edition")
		var id := str(item.get("id", ""))
		if id.is_empty() or not id.is_valid_identifier() or id != id.to_lower(): errors.append("Tale id must be lowercase letters, digits and underscores: " + id)
		if id in ids and not older: errors.append("Duplicate tale: " + id)
		ids.append(id)
		for key in ["name", "offer", "accept"]:
			if str(item.get(key, "")).is_empty(): errors.append("Tale %s has no %s" % [id, key])
		errors.append_array(check_plain(item, "Tale " + id, ["name", "offer", "accept", "decline", "locked"]))
		if item.has("locked") and (not item.locked is String or item.locked.strip_edges().is_empty() or item.get("requires", []).size() < 2): errors.append("Tale %s: locked is the Journal line for a tale whose friend is home but which waits on something more" % id)
		if item.has("decline") and (not item.decline is String or item.decline.strip_edges().is_empty()): errors.append("Tale %s: decline is the words for setting the offer aside" % id)
		for key in ["opening", "ending"]:
			if not item.get(key) is Array or item[key].is_empty(): errors.append("Tale %s needs at least one %s line" % [id, key])
			else:
				errors.append_array(check_lines(item, item[key], "Tale %s %s" % [id, key], cat))
				# At least one line must always be said, whatever happened.
				if not item[key].any(func(line: Variant) -> bool: return not (line is Dictionary and line.has("if"))): errors.append("Tale %s: its %s needs at least one line without a condition" % [id, key])
		for key in ["memory", "afterwards"]:
			if item.has(key): errors.append_array(check_lines(item, item[key], "Tale %s %s" % [id, key], cat))
		for line in item.get("afterwards", []):
			if line is Dictionary and line.has("by") and cat.find_entry("familiars", str(line.by)).is_empty(): errors.append("Tale %s: an afterword is by an unknown familiar" % id)
		if item.has("ending_scene") and scene_def(str(item.ending_scene)).is_empty(): errors.append("Tale %s: unknown ending_scene %s" % [id, item.ending_scene])
		if item.has("ending_picture"): errors.append_array(check_picture(item.ending_picture, "Tale %s ending" % id))
		if item.has("ending_sky") and not item.get("stages", []).any(func(part: Dictionary) -> bool: return part.get("type") == "stars" and part.get("id") == item.ending_sky): errors.append("Tale %s: ending_sky must name a sky part" % id)
		errors.append_array(check_keeper_layers(item, "Tale " + id))
		if item.has("retired"): errors.append_array(check_retired(item, "Tale " + id))
		if item.has("practice"):
			var practice_def: Variant = item.practice
			var at_bench: bool = practice_def is Dictionary and not MoonExperiments.def(str(practice_def.get("experiment", ""))).is_empty()
			if not practice_def is Dictionary or (scene_def(str(practice_def.get("scene", ""))).is_empty() and not at_bench) or str(practice_def.get("button", "")).is_empty() or str(practice_def.get("prompt", "")).is_empty():
				errors.append("Tale %s: practice needs a known scene or experiment, a button and a prompt" % id)
			elif at_bench:
				errors.append_array(check_plain(practice_def, "Tale %s practice" % id, ["button"]))
				errors.append_array(check_lines(item, [practice_def.prompt], "Tale %s practice prompt" % id, cat))
			elif str(practice_def.scene) == str(item.get("ending_scene", "")) or item.stages.any(func(entry: Dictionary) -> bool: return entry.get("type") == "arrange" and str(entry.get("scene", "")) == str(practice_def.scene)):
				errors.append("Tale %s: the practice scene must not be one the tale keeps" % id)
			else:
				errors.append_array(check_plain(practice_def, "Tale %s practice" % id, ["button"]))
				if practice_def.has("cast"): errors.append_array(check_lines(item, practice_def.cast, "Tale %s practice cast" % id, cat))
				errors.append_array(check_lines(item, [practice_def.prompt], "Tale %s practice prompt" % id, cat))
				if scene_def(str(practice_def.scene)).get("fixed", false): errors.append("Tale %s: a fixed scene cannot be practised" % id)
				errors.append_array(check_reactions(item, str(practice_def.scene), cat))
		if item.has("redesign"):
			var redesign_def: Variant = item.redesign
			if not redesign_def is Dictionary or not redesign_def.keys().all(func(key: Variant) -> bool: return key == "scene" or REDESIGN_WORDS.has(key)) or not item.stages.any(func(entry: Dictionary) -> bool: return entry.get("type") == "arrange" and str(entry.get("scene", "")) == str(redesign_def.get("scene", ""))):
				errors.append("Tale %s: redesign is {\"scene\": one of the scenes the tale arranges}, with any of the words in REDESIGN_WORDS" % id)
			elif str(item.get("practice", {}).get("scene", "")) == str(redesign_def.scene):
				errors.append("Tale %s: a scene is practised or redesigned, not both" % id)
			else:
				errors.append_array(check_plain(redesign_def, "Tale %s redesign" % id, REDESIGN_WORDS.keys()))
		if item.has("ending_discovery") and not str(item.ending_discovery) in experiments_of(item): errors.append("Tale %s: ending_discovery must name an experiment one of its parts holds" % id)
		if item.has("ending_cue") and not MoonAudio.known(str(item.ending_cue)): errors.append("Tale %s: unknown ending_cue" % id)
		# The familiar as the ending finds them (Cinder asleep), on the ending page.
		if item.has("ending_art"): errors.append_array(check_ending_art(item))
		if item.has("ending_pose") and (not item.ending_pose is String or not ResourceLoader.exists(item.ending_pose)): errors.append("Tale %s: ending_pose is a picture of the familiar that exists" % id)
		if item.has("ending_keeper") and not item.get("stages", []).any(func(entry: Dictionary) -> bool: return entry.get("type") == "keeper" and entry.get("id") == item.ending_keeper):
			errors.append("Tale %s: ending_keeper must name a keeper stage" % id)
		var all_choices := choice_ids(item)
		for choice_id in all_choices:
			if all_choices.count(choice_id) > 1: errors.append("Tale %s: choice id %s is used twice" % [id, choice_id])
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
			if entry.has("picture"): errors.append_array(check_picture(entry.picture, where))
			if entry.has("lines"): errors.append_array(check_lines(item, entry.lines, where, cat))
			if entry.has("hint"):
				if entry.hint is String: errors.append_array(check_lines(item, [entry.hint], where + " hint", cat))
				else: errors.append(where + ": a hint must be text")
			errors.append_array(check_plain(entry, where, ["title", "pass", "done", "wake", "again", "instruction"]))
			if entry.has("waking_hint") and (str(entry.get("type", "")) != "stars" or not entry.waking_hint is String): errors.append(where + ": waking_hint is a sky's hint once a shape is chosen")
			if entry.has("pose") and (not entry.pose is String or not ResourceLoader.exists(entry.pose)): errors.append(where + ": pose is a picture of the familiar that exists")
			if entry.has("done") and (str(entry.get("type", "")) not in ["arrange", "stars"] or not entry.done is String or entry.done.strip_edges().is_empty()): errors.append(where + ": done is the words for finishing an arrangement or a sky")
			if entry.has("if"):
				errors.append_array(check_test(item, entry["if"], where, cat))
				if stage_ids.size() == 1: errors.append(where + ": the first part cannot have an if")
			if entry.has("optional"):
				if not entry.optional is bool: errors.append(where + ": optional must be true or false")
				elif entry.optional and str(entry.get("type", "")) not in OPTIONAL_TYPES: errors.append(where + ": only %s parts can be optional" % ", ".join(OPTIONAL_TYPES))
			if entry.has("skip_lines"):
				if not entry.get("optional", false): errors.append(where + ": skip_lines are for an optional part")
				errors.append_array(check_lines(item, entry.skip_lines, where, cat))
			for part in entry.get("conditions", []) + entry.get("options", []):
				if part is Dictionary: errors.append_array(check_plain(part, where, ["text"]))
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
					if entry.has("remembers") and not entry.remembers is bool: errors.append(where + ": remembers must be true or false")
					if entry.has("chosen_by"):
						var question := choice_entry(item, str(entry.chosen_by))
						if question.is_empty() or not question.get("options", []).all(func(option: Dictionary) -> bool: return option.get("id") in offerings):
							errors.append(where + ": chosen_by must name a question whose answers are all offerings here")
				"choose":
					if entry.has("scene") and str(entry.scene) not in scenes_of(item): errors.append(where + ": scene must name a scene this tale shows")
					var options: Array = entry.get("options", [])
					if options.size() < 2: errors.append(where + ": a choice needs at least two options")
					if not options.any(func(option: Dictionary) -> bool: return option.get("advance", true)): errors.append(where + ": no option moves the tale on, so it can never finish")
					var option_ids: Array = []
					for option in options:
						if str(option.get("id", "")) in option_ids or str(option.get("id", "")).is_empty(): errors.append(where + ": option ids must be unique and present")
						option_ids.append(str(option.get("id", "")))
						if str(option.get("text", "")).is_empty() or as_lines(option.get("reply", [])).is_empty() or line_text(as_lines(option.get("reply", [""]))[0]).is_empty(): errors.append(where + ": every option needs text and a reply")
						else: errors.append_array(check_lines(item, as_lines(option.reply), where, cat))
						if option.has("remember"): errors.append_array(check_lines(item, as_lines(option.remember), where, cat))
					errors.append_array(check_prompt(item, entry, where, cat))
				"conversation":
					var beats: Array = entry.get("beats", [])
					if beats.is_empty(): errors.append(where + ": a conversation needs beats")
					for beat in beats:
						if beat.has("picture"): errors.append_array(check_picture(beat.picture, where))
						if beat.has("sky") and not item.stages.any(func(part: Dictionary) -> bool: return part.get("type") == "stars" and part.get("id") == beat.sky): errors.append(where + ": a beat's sky names a sky part of this tale")
						if beat.has("pose") and (not beat.pose is String or not ResourceLoader.exists(beat.pose)): errors.append(where + ": a beat's pose is a picture of the familiar that exists")
						errors.append_array(check_shown(item, beat, where))
						if beat.has("if"): errors.append_array(check_test(item, beat["if"], where, cat))
						errors.append_array(check_lines(item, beat.get("lines", []), where, cat))
						if beat.has("options"):
							var beat_id := str(beat.get("id", ""))
							if beat_id.is_empty() or not beat_id.is_valid_identifier(): errors.append(where + ": a question needs an id (letters, digits and underscores)")
							if str(beat.get("ask", "")).is_empty(): errors.append(where + ": a question needs ask text")
							else: errors.append_array(check_lines(item, [beat.ask], where + " question", cat))
							if beat.options.size() < 2: errors.append(where + ": a question needs at least two answers")
							var answer_ids: Array = []
							for option in beat.options:
								if str(option.get("id", "")) in answer_ids or str(option.get("id", "")).is_empty(): errors.append(where + ": answer ids must be unique and present")
								answer_ids.append(str(option.get("id", "")))
								if beat.has("names"): errors.append_array(check_naming(item, option, where, cat))
								else: errors.append_array(check_plain(option, where, ["text"]))
								if option.has("advance"): errors.append(where + ": every answer in a conversation moves it on; remove advance")
								if str(option.get("text", "")).is_empty() or as_lines(option.get("reply", [])).is_empty(): errors.append(where + ": every answer needs text and a reply")
								else: errors.append_array(check_lines(item, as_lines(option.reply), where, cat))
								if option.has("remember"): errors.append_array(check_lines(item, as_lines(option.remember), where, cat))
						elif beat.get("lines", []).is_empty(): errors.append(where + ": every beat needs lines or a question")
				"name":
					errors.append_array(check_prompt(item, entry, where, cat))
					if str(entry.get("unsaid", "")).strip_edges().is_empty(): errors.append(where + ": a name stage needs unsaid, for tales that never reached it")
					errors.append_array(check_plain(entry, where, ["unsaid"]))
					if entry.has("scene") and str(entry.scene) not in scenes_of(item): errors.append(where + ": scene must name a scene this tale arranges")
					var ideas: Variant = entry.get("suggestions", [])
					if not ideas is Array or ideas.size() < 2 or ideas.size() > 6 or not ideas.all(valid_given_name): errors.append(where + ": a name stage needs two to six suggestions, each a name the player could have typed")
					if entry.has("remember"): errors.append_array(check_lines(item, as_lines(entry.remember), where, cat))
				"experiment":
					if MoonExperiments.def(str(entry.get("experiment", ""))).is_empty(): errors.append(where + ": unknown experiment " + str(entry.get("experiment", "")))
					errors.append_array(check_prompt(item, entry, where, cat))
				"keeper":
					if not entry.has("prompt"): errors.append(where + ": a keeper stage needs a prompt")
					else: errors.append_array(check_prompt(item, entry, where, cat))
					if entry.has("shows") and str(entry.shows) not in scenes_of(item): errors.append(where + ": shows must name a scene this tale shows")
					if entry.has("atelier") and not entry.atelier is bool: errors.append(where + ": atelier is true or false")
				"stars":
					var sky := sky_def(str(entry.get("sky", "")))
					if sky.is_empty() or not ResourceLoader.exists(str(sky.get("background", ""))): errors.append(where + ": sky must be a sky file whose painting exists")
					if not entry.get("options") is Array or entry.options.size() < 2: errors.append(where + ": a sky offers at least two shapes")
					for key in ["wake", "again", "instruction"]:
						if not entry.get(key) is String or str(entry.get(key)).strip_edges().is_empty(): errors.append(where + ": a sky needs its %s words" % key)
					if entry.has("prompt"): errors.append_array(check_prompt(item, entry, where, cat))
					if not entry.get("ask") is String: errors.append(where + ": a sky asks which shape")
					for option in entry.get("options", []):
						var route := sky_route(entry, str(option.get("id", "")))
						if route.is_empty(): errors.append(where + ": no sky for the shape " + str(option.get("id", "")))
						elif not option.get("wakes") is Array or option.wakes.size() != route.groups.size(): errors.append(where + ": one line for each group of " + str(option.id))
						else:
							for art in route.trails.map(func(layer: Array) -> String: return str(layer[0])) + route.stars.map(func(layer: Array) -> String: return str(layer[0])):
								if not ResourceLoader.exists(art): errors.append(where + ": missing sky art " + art)
							if route.stars.size() != route.groups.size() + 1 or route.trails.size() != route.groups.size(): errors.append(where + ": a sky has one trail per group and one star layer per step")
							errors.append_array(check_lines(item, option.wakes.map(func(line: Variant) -> Variant: return line), where, cat))
						if option.has("reply"): errors.append_array(check_lines(item, as_lines(option.reply), where, cat))
						if option.has("remember"): errors.append_array(check_lines(item, as_lines(option.remember), where, cat))
				"arrange":
					var scene := scene_def(str(entry.get("scene", "")))
					if scene.is_empty(): errors.append(where + ": unknown scene " + str(entry.get("scene", "")))
					elif scene.get("fixed", false): errors.append(where + ": a fixed scene is shown, never arranged")
					else: errors.append_array(check_reactions(item, str(entry.scene), cat))
					errors.append_array(check_prompt(item, entry, where, cat))
				_:
					errors.append(where + ": unknown stage type " + str(entry.get("type", "")))
		errors.append_array(check_growing(item, "Tale " + id))
		if older: continue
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
	errors.append_array(validate_scenes())
	errors.append_array(MoonExperiments.validate(data.get("experiments", [])))
	return errors

# What grows only ever grows, and is full grown by the end.
static func check_growing(item: Dictionary, where: String) -> PackedStringArray:
	var errors := PackedStringArray()
	for scene_id in scenes_of(item):
		var phases: Array = scene_def(scene_id).get("growth", []).map(func(phase: Dictionary) -> String: return str(phase.get("id", "")))
		if phases.is_empty(): continue
		var at := 0
		var arranged := false
		for entry in item.get("stages", []):
			if entry.get("type") == "arrange" and entry.get("scene") == scene_id and not entry.has("if"): arranged = true
			if not entry.has("grown") or entry.grown.get("scene") != scene_id: continue
			if entry.has("if"): errors.append("%s: part %s cannot have an if, or the growth could be missed" % [where, entry.get("id", "?")])
			if not arranged: errors.append("%s: what grows in part %s must be arranged in an earlier part" % [where, entry.get("id", "?")])
			var to: int = phases.find(str(entry.grown.get("phase", "")))
			if to != at + 1 and to != 0: errors.append("%s: part %s must grow to the very next phase" % [where, entry.get("id", "?")])
			at = maxi(at, to)
		if at != phases.size() - 1: errors.append("%s: %s is not full grown by the end" % [where, scene_id])
	for entry in item.get("stages", []):
		if entry.has("grown") and (not entry.grown is Dictionary or scene_def(str(entry.grown.get("scene", ""))).get("growth", []).is_empty() or str(entry.grown.scene) not in scenes_of(item)): errors.append("%s: part %s: grown needs a scene of this tale that grows, and its phase" % [where, entry.get("id", "?")])
	return errors

static func experiments_of(item: Dictionary) -> Array:
	return item.get("stages", []).filter(func(entry: Dictionary) -> bool: return entry.get("type") == "experiment").map(func(entry: Dictionary) -> String: return str(entry.get("experiment", "")))

# An older telling is whole, has a name of its own, and can be told apart
# from the newest by what a save holds.
static func check_editions(item: Dictionary) -> PackedStringArray:
	var errors := PackedStringArray()
	var ids: Array = []
	var current: Array = item.get("stages", []).map(func(entry: Dictionary) -> String: return str(entry.get("id", "")))
	for older in item.get("editions", []):
		var where := "Tale %s edition %s" % [item.get("id", ""), older.get("edition", "?")]
		if not str(older.get("edition", "")).is_valid_identifier() or older.edition in ids: errors.append(where + ": needs an id of its own")
		ids.append(older.get("edition", ""))
		if older.has("reward") or older.has("requires"): errors.append(where + ": the reward and requirements belong to the tale")
		# What every ending of the newest telling keeps and this one never did:
		# what was found at an experiment, or the arrangement its ending shows.
		match str(older.get("unless", "")):
			"discoveries":
				if experiments_of(item).is_empty() or not experiments_of(older).is_empty(): errors.append(where + ": unless discoveries needs an experiment in the newest telling and none in this one")
			"scenes":
				if not item.has("ending_scene") or older.has("ending_scene") or older.get("stages", []).any(func(entry: Dictionary) -> bool: return entry.get("type") == "arrange"): errors.append(where + ": unless scenes needs an ending_scene in the newest telling and no scene in this one")
			_: errors.append(where + ": unless must be discoveries or scenes, which the newest telling always keeps and this one never does")
		for entry in older.get("stages", []):
			if str(entry.get("id", "")) in current: errors.append(where + ": part %s is also a part of the newest telling" % entry.id)
	return errors

# What a beat shows or sounds besides its lines.
static func check_shown(item: Dictionary, beat: Dictionary, where: String) -> PackedStringArray:
	var errors := PackedStringArray()
	if beat.has("cue") and not MoonAudio.known(str(beat.cue)): errors.append(where + ": unknown cue " + str(beat.cue))
	for key in ["specimens", "page", "fading", "names"]:
		if beat.has(key) and str(beat[key]) not in experiments_of(item): errors.append("%s: %s must name an experiment one of this tale's parts holds" % [where, key])
	# The arrangement as it stands: only one this tale arranges or ends with.
	if beat.has("scene") and str(beat.scene) not in scenes_of(item): errors.append(where + ": scene must name a scene this tale arranges")
	errors.append_array(check_plain(beat, where, ["next"]))
	if beat.has("next") and (not beat.next is String or beat.next.strip_edges().is_empty()): errors.append(where + ": next is the words on its button")
	return errors

# The scenes a tale keeps: those it arranges, and the one its ending shows.
static func scenes_of(item: Dictionary) -> Array:
	var result: Array = item.get("stages", []).filter(func(entry: Dictionary) -> bool: return entry.get("type") == "arrange").map(func(entry: Dictionary) -> String: return str(entry.get("scene", "")))
	if item.has("ending_scene") and str(item.ending_scene) not in result: result.append(str(item.ending_scene))
	return result

# An answer that names a discovery: a name to take, or the player's own.
func check_naming(item: Dictionary, option: Dictionary, where: String, cat: MoonCatalog) -> PackedStringArray:
	var errors := check_lines(item, [option.get("text", "")], where, cat)
	if option.get("write", false):
		if str(option.get("prompt", "")).is_empty(): errors.append(where + ": an answer to write needs a prompt")
		else: errors.append_array(check_lines(item, [option.prompt], where, cat))
	else: errors.append_array(check_lines(item, [option.get("called", "")], where + " name", cat))
	return errors

func validate_scenes() -> PackedStringArray:
	var errors := PackedStringArray()
	var ids: Array = []
	for scene in data.get("scenes", []):
		var id := str(scene.get("id", ""))
		var where := "Scene " + id
		if id.is_empty() or not id.is_valid_identifier() or id in ids: errors.append(where + ": scene ids must be unique letters, digits and underscores")
		ids.append(id)
		if str(scene.get("name", "")).is_empty(): errors.append(where + ": no name")
		for layer in scene.get("base", []): errors.append_array(check_layer(layer, where, scene))
		if scene.has("canvas"):
			var canvas: Variant = scene.canvas
			if not canvas is Array or canvas.size() != 2 or not canvas.all(func(value: Variant) -> bool: return (value is int or value is float) and value > 0): errors.append(where + ": canvas is [width, height]")
		# The older pictures, for arrangements that hold a retired choice.
		if scene.has("legacy_base"):
			if not scene.legacy_base is Array or scene.legacy_base.is_empty(): errors.append(where + ": legacy_base is the older pictures' base layers")
			else:
				for layer in scene.legacy_base: errors.append_array(check_layer(layer, where, scene))
			if not scene.get("categories", []).any(func(category: Variant) -> bool: return category is Dictionary and not (category.get("retired_options", []) + category.get("retired_colors", [])).is_empty()): errors.append(where + ": legacy_base is only for scenes with retired choices")
		var categories: Array = scene.get("categories", [])
		# A fixed scene is shown, never arranged (Selene's gallery): no categories.
		if scene.get("fixed", false) != categories.is_empty(): errors.append(where + (": a fixed scene has no categories" if scene.get("fixed", false) else ": needs at least one category"))
		var category_ids: Array = []
		for category in categories:
			var category_id := str(category.get("id", ""))
			if category_id.is_empty() or not category_id.is_valid_identifier() or category_id in category_ids: errors.append(where + ": category ids must be unique letters, digits and underscores")
			category_ids.append(category_id)
			if str(category.get("name", "")).is_empty(): errors.append(where + ": category %s has no name" % category_id)
			var options: Array = category.get("options", [])
			if options.size() < 2: errors.append(where + ": category %s needs at least two options" % category_id)
			var option_ids: Array = []
			for option in options:
				var option_id := str(option.get("id", ""))
				if option_id.is_empty() or option_id in option_ids: errors.append(where + ": option ids in %s must be unique and present" % category_id)
				option_ids.append(option_id)
				if str(option.get("name", "")).is_empty(): errors.append(where + ": option %s has no name" % option_id)
				# "No ornament" is a choice too: an option may be bare on purpose.
				if option.has("bare") and (not option.bare is bool or not option.bare or not option.get("layers", []).is_empty()): errors.append(where + ": option %s is bare (true) only when it has no layers" % option_id)
				elif not option.get("layers") is Array or (option.layers.is_empty() and not option.get("bare", false)): errors.append(where + ": option %s draws nothing" % option_id)
				for layer in option.get("layers", []):
					errors.append_array(check_layer(layer, where, scene, category))
					if layer.get("tint", false) and category.get("colors", []).is_empty(): errors.append(where + ": %s has a tinted layer but %s has no colours" % [option_id, category_id])
				if option.has("legacy_layers"):
					if not scene.has("legacy_base") or not option.legacy_layers is Array or option.legacy_layers.is_empty(): errors.append(where + ": option %s's legacy_layers need the scene's legacy_base" % option_id)
					else:
						for layer in option.legacy_layers: errors.append_array(check_layer(layer, where, scene, category))
			if category.has("default") and str(category.default) not in option_ids: errors.append(where + ": unknown default in " + category_id)
			if options.all(func(option: Variant) -> bool: return option is Dictionary and option.get("bare", false)): errors.append(where + ": %s needs at least one option that draws something" % category_id)
			if category.has("colors_name"):
				if category.get("colors", []).is_empty() or not category.colors_name is String or category.colors_name.strip_edges().is_empty(): errors.append(where + ": colors_name is the heading over %s's colours" % category_id)
				errors.append_array(check_plain(category, where, ["colors_name"]))
			var color_ids: Array = []
			for entry in category.get("colors", []):
				if str(entry.get("id", "")).is_empty() or str(entry.get("id", "")) in color_ids: errors.append(where + ": colour ids in %s must be unique and present" % category_id)
				color_ids.append(str(entry.get("id", "")))
				if str(entry.get("name", "")).is_empty() or not MoonKeeperCatalog.new().valid_color(entry.get("rgba")): errors.append(where + ": colour %s needs a name and an opaque rgba" % str(entry.get("id", "")))
		for category in categories:
			var known: Array = category.get("options", []).map(func(option: Dictionary) -> String: return str(option.get("id", "")))
			for option in category.get("retired_options", []):
				var option_id := str(option.get("id", ""))
				if option_id.is_empty() or option_id in known: errors.append(where + ": retired option ids in %s must be present and unused" % str(category.get("id", "")))
				known.append(option_id)
				if not option.get("layers") is Array or option.layers.is_empty(): errors.append(where + ": retired option %s draws nothing" % option_id)
				for layer in option.get("layers", []): errors.append_array(check_layer(layer, where, scene, category))
			var offered: Array = category.get("colors", []).map(func(entry: Dictionary) -> String: return str(entry.get("id", "")))
			for entry in category.get("retired_colors", []):
				if str(entry.get("id", "")).is_empty() or not MoonKeeperCatalog.new().valid_color(entry.get("rgba")): errors.append(where + ": a retired colour needs an id and an opaque rgba")
				if str(entry.get("id", "")) in offered: errors.append(where + ": colour %s is both offered and retired" % str(entry.get("id", "")))
		if scene.has("occasional"):
			var remarks: Variant = scene.occasional
			if not remarks is Dictionary or remarks.is_empty(): errors.append(where + ": occasional needs changed_mind or later remarks")
			else:
				for key in remarks:
					if key not in ["changed_mind", "later"]: errors.append(where + ": unknown occasional key " + str(key))
				if remarks.has("changed_mind") and (not remarks.changed_mind is String or remarks.changed_mind.strip_edges().is_empty()): errors.append(where + ": changed_mind is a line")
				var later: Variant = remarks.get("later", [])
				if not later is Array or not later.all(func(entry: Variant) -> bool: return entry is Dictionary and (entry.get("after") is int or entry.get("after") is float) and int(entry.after) >= 1 and entry.get("line") is String and not entry.line.strip_edges().is_empty()):
					errors.append(where + ": each later remark is {\"after\": choices, \"line\"}")
		var effect_ids: Array = []
		for effect in scene.get("effects", []):
			var effect_id := str(effect.get("id", "")) if effect is Dictionary else ""
			if effect_id.is_empty() or effect_id in effect_ids: errors.append(where + ": effect ids must be unique and present")
			effect_ids.append(effect_id)
			if not effect is Dictionary: continue
			if not effect.get("when") is Dictionary or effect.when.is_empty(): errors.append(where + ": effect %s needs a when" % effect_id)
			else:
				for category_id in effect.when:
					var wanted: Variant = effect.when[category_id]
					for option_id in (wanted if wanted is Array else [wanted]):
						if scene_option(scene, str(category_id), str(option_id)).is_empty(): errors.append(where + ": effect %s names an unknown %s option %s" % [effect_id, category_id, option_id])
			if effect.get("layers", []).is_empty() and str(effect.get("reaction", "")).is_empty(): errors.append(where + ": effect %s does nothing" % effect_id)
			for layer in effect.get("layers", []): errors.append_array(check_layer(layer, where, scene))
		if scene.has("growth"): errors.append_array(check_phases(scene, where))
	return errors

# Phases in order, each drawn. The last may leave its picture to the effects,
# which then have to cover every arrangement there is.
static func check_phases(scene: Dictionary, where: String) -> PackedStringArray:
	var phases: Variant = scene.growth
	if not phases is Array or phases.size() < 2 or not phases.all(func(phase: Variant) -> bool: return phase is Dictionary and str(phase.get("id", "")).is_valid_identifier()): return PackedStringArray([where + ": growth is two or more phases, each with an id"])
	var errors := PackedStringArray()
	var ids: Array = []
	for phase in phases:
		if phase.id in ids: errors.append(where + ": growth phase %s is named twice" % phase.id)
		ids.append(phase.id)
		for layer in phase.get("layers", []): errors.append_array(check_layer(layer, where, scene))
		if phase.get("layers", []).is_empty() and phase != phases.back(): errors.append(where + ": growth phase %s draws nothing" % phase.id)
	if not phases.back().get("layers", []).is_empty(): return errors
	var ways: Array = [{}]
	for category in scene.get("categories", []):
		var more: Array = []
		for way in ways:
			for option in category.get("options", []): more.append(way.merged({category.id: {"option": option.id}}))
		ways = more
	for way in ways:
		if not effects(scene, way).any(func(effect: Dictionary) -> bool: return not effect.get("layers", []).is_empty()):
			errors.append(where + ": full grown, some arrangements would show nothing")
			break
	return errors

# Every Keeper layer of a scene, wherever it is drawn.
static func keeper_layers(scene: Dictionary) -> Array:
	var layers: Array = scene.get("base", []).duplicate()
	for category in scene.get("categories", []):
		for option in category.get("options", []): layers.append_array(option.get("layers", []))
	for part in scene.get("growth", []) + scene.get("effects", []): layers.append_array(part.get("layers", []))
	return layers.filter(func(layer: Variant) -> bool: return layer is Dictionary and (layer.has("keeper") or layer.has("with_keeper")))

# The part a Keeper layer names has to be one of this tale's, and come before
# the scene is arranged, or the frame would always be empty.
static func check_keeper_layers(item: Dictionary, where: String) -> PackedStringArray:
	var errors := PackedStringArray()
	var stages: Array = item.get("stages", [])
	var shown: Array = []
	for index in stages.size():
		if stages[index].has("scene"): shown.append([str(stages[index].scene), index])
		# Shown on the page that closes the part, so its own Keeper is there.
		if stages[index].has("shows"): shown.append([str(stages[index].shows), index + 1])
		for beat in stages[index].get("beats", []):
			if beat.has("scene"): shown.append([str(beat.scene), index])
	if item.has("ending_scene"): shown.append([str(item.ending_scene), stages.size()])
	for place in shown:
		for layer in keeper_layers(scene_def(place[0])):
			var keeper := str(layer.get("keeper", layer.get("with_keeper", "")))
			if not stages.slice(0, place[1]).any(func(entry: Dictionary) -> bool: return entry.get("type") == "keeper" and str(entry.get("id")) == keeper):
				errors.append(where + ": scene %s shows the Keeper of %s, which is no earlier keeper stage" % [place[0], keeper])
	return errors

static func check_layer(layer: Variant, where: String, scene: Dictionary = {}, category: Dictionary = {}) -> PackedStringArray:
	if layer is Dictionary and layer.has("keeper"):
		var number := func(value: Variant) -> bool: return (value is int or value is float) and value >= 0
		var sound: bool = layer.keeper is String and layer.get("at") is Array and layer.at.size() == 2 and layer.at.all(number) and layer.get("size") is Array and layer.size.size() == 2 and layer.size.all(number) and number.call(layer.get("order", 0))
		if not sound or not scene.get("canvas") is Array or layer.has("art") or layer.has("tint") or layer.has("by_color"): return PackedStringArray([where + ": a keeper layer is {\"keeper\": a keeper stage, \"at\", \"size\", \"order\"} in a scene with a canvas"])
		if layer.size[0] < 1 or layer.size[1] < 1 or layer.at[0] + layer.size[0] > scene.canvas[0] or layer.at[1] + layer.size[1] > scene.canvas[1]: return PackedStringArray([where + ": a keeper layer's frame must lie inside the canvas"])
		if layer.has("surface"): return check_surface(layer.surface, where)
		return PackedStringArray()
	if layer is Dictionary and layer.has("by_color"):
		# One painting per colour, instead of tinting one.
		var errors := PackedStringArray()
		var colors: Array = category.get("colors", []).map(func(entry: Dictionary) -> String: return str(entry.get("id", "")))
		if colors.is_empty() or layer.has("art") or layer.has("tint") or not layer.by_color is Dictionary: errors.append(where + ": by_color is a picture for each of its category's colours, instead of art or tint")
		elif layer.by_color.size() != colors.size() or not colors.all(func(color: String) -> bool: return layer.by_color.has(color)): errors.append(where + ": by_color needs exactly one picture for each colour")
		else:
			for color in layer.by_color:
				if not layer.by_color[color] is String or not ResourceLoader.exists(layer.by_color[color]): errors.append(where + ": missing layer art " + str(layer.by_color[color]))
		errors.append_array(check_place(layer, where, scene))
		return errors
	if not layer is Dictionary or not layer.get("art") is String: return PackedStringArray([where + ": a layer needs art"])
	var errors := check_place(layer, where, scene)
	if not ResourceLoader.exists(layer.art): errors.append(where + ": missing layer art " + str(layer.art))
	var order: Variant = layer.get("order", 0)
	if not (order is int or order is float) or order < 0 or order > 1024: errors.append(where + ": layer order must be 0..1024")
	if layer.has("tint") and not layer.tint is bool: errors.append(where + ": tint must be true or false")
	if layer.has("with_keeper") and not layer.with_keeper is String: errors.append(where + ": with_keeper names a keeper stage")
	return errors

# How a saved Keeper sits in a painted wall: Codex's recipe, applied to what is
# shown only. wall and mask are the painting's size; the rest are numbers.
static func check_surface(surface: Variant, where: String) -> PackedStringArray:
	var errors := PackedStringArray()
	if not surface is Dictionary: return PackedStringArray([where + ": a surface is a dictionary"])
	for key in ["wall", "mask"]:
		if not surface.get(key) is String or not ResourceLoader.exists(str(surface.get(key))): errors.append(where + ": a surface needs its %s picture" % key)
	var portrait: Variant = surface.get("portrait", 1.0)
	if not (portrait is int or portrait is float) or portrait < 0.5 or portrait > 1.0: errors.append(where + ": a surface's portrait weight is 0.5..1")
	for key in ["warm", "cool"]:
		var shift: Variant = surface.get(key, [0, 0, 0])
		if not shift is Array or shift.size() != 3 or not shift.all(func(value: Variant) -> bool: return (value is int or value is float) and absf(value) <= 32): errors.append(where + ": a surface's %s is three small numbers" % key)
	var soften: Variant = surface.get("soften", 0)
	if not (soften is int or soften is float) or soften < 0 or soften > 8: errors.append(where + ": a surface's soften is 0..8 painting pixels")
	return errors

# A layer placed in the scene's canvas, rather than filling it.
static func check_place(layer: Dictionary, where: String, scene: Dictionary) -> PackedStringArray:
	if not layer.has("at"): return PackedStringArray()
	var at: Variant = layer.at
	if not scene.has("canvas") or not at is Array or at.size() != 2 or not at.all(func(value: Variant) -> bool: return (value is int or value is float) and value >= 0): return PackedStringArray([where + ": at is a place [x, y] in the scene's canvas"])
	return PackedStringArray()

# Titles, button labels and ideas are shown exactly as written, so a
# placeholder there would reach the player as {braces}.
static func check_plain(entry: Dictionary, where: String, keys: Array) -> PackedStringArray:
	var errors := PackedStringArray()
	for key in keys:
		if str(entry.get(key, "")).contains("{"): errors.append(where + ": %s is shown as written and cannot hold a placeholder" % key)
	return errors

# What a familiar says as a scene is arranged may use placeholders, so it is
# checked against every tale that arranges that scene.
func check_reactions(item: Dictionary, scene_id: String, cat: MoonCatalog) -> PackedStringArray:
	var errors := PackedStringArray()
	var scene := scene_def(scene_id)
	var spoken: Array = scene.get("effects", []).duplicate()
	for category in scene.get("categories", []):
		spoken.append_array(category.get("options", []))
		if category.has("color_reaction"): spoken.append({"reaction": category.color_reaction})
	var remarks: Variant = scene.get("occasional", {})
	if remarks is Dictionary:
		if remarks.has("changed_mind"): spoken.append({"reaction": remarks.changed_mind})
		for later in remarks.get("later", []):
			if later is Dictionary and later.has("line"): spoken.append({"reaction": later.line})
	for entry in spoken:
		if entry is Dictionary and entry.has("reaction"): errors.append_array(check_lines(item, [entry.reaction], "Scene %s reaction" % scene_id, cat))
	return errors

# A prompt is a line, or a few lines said before the question.
func check_prompt(item: Dictionary, entry: Dictionary, where: String, cat: MoonCatalog) -> PackedStringArray:
	var prompt: Variant = entry.get("prompt", "")
	if (prompt is String and prompt.strip_edges().is_empty()) or (prompt is Array and prompt.is_empty()) or not (prompt is String or prompt is Array):
		return PackedStringArray([where + ": needs a prompt"])
	return check_lines(item, as_lines(prompt), where + " prompt", cat)

# Retired ids: stages older records may be saved at (each resumes at a
# current stage) and questions older records may hold answers to. They are
# kept so those saves still load; nothing new is recorded against them.
func check_retired(item: Dictionary, where: String) -> PackedStringArray:
	var errors := PackedStringArray()
	var retired: Variant = item.retired
	if not retired is Dictionary: return PackedStringArray([where + ": retired must be an object"])
	for key in retired:
		if key not in ["stages", "questions", "names"]: errors.append(where + ": unknown retired key " + str(key))
	var current_ids: Array = item.stages.map(func(entry: Dictionary) -> String: return str(entry.get("id", "")))
	var stages: Variant = retired.get("stages", {})
	if not stages is Dictionary: errors.append(where + ": retired stages must map old ids to current ones")
	else:
		for old_id in stages:
			if old_id in current_ids: errors.append(where + ": retired stage %s is still a stage" % old_id)
			if str(stages[old_id]) not in current_ids: errors.append(where + ": retired stage %s resumes at an unknown stage" % old_id)
	for entry in retired.get("names", []):
		if not entry is Dictionary or str(entry.get("id", "")).is_empty() or str(entry.get("unsaid", "")).is_empty() or entry.has("type"): errors.append(where + ": a retired name needs an id and unsaid")
	var used := choice_ids(item)
	for question in retired.get("questions", []):
		var question_id := str(question.get("id", "")) if question is Dictionary else ""
		if question_id.is_empty() or question_id in used: errors.append(where + ": retired question ids must be present and unused")
		used.append(question_id)
		if not question is Dictionary: continue
		var options: Array = question.get("options", [])
		if options.is_empty() or not options.all(func(option: Variant) -> bool: return option is Dictionary and not str(option.get("id", "")).is_empty() and not str(option.get("text", "")).is_empty()):
			errors.append(where + ": retired question %s needs options with id and text" % question_id)
	return errors

# A painting of how the tale ended (Treatment B, December 24): one picture, or
# one for each answer a scene the tale arranges records. "from" names the
# conversation where it is first shown; otherwise it is the ending page's.
static func check_ending_art(item: Dictionary) -> PackedStringArray:
	var where := "Tale %s ending_art" % item.id
	var art: Variant = item.ending_art
	if not art is Dictionary or art.has("by") == art.has("picture"): return PackedStringArray([where + ": {\"picture\"} or {\"scene\", \"category\", \"by\"}"])
	var errors := PackedStringArray()
	var paths: Array = [art.get("picture")]
	if art.has("by"):
		var scene := scene_def(str(art.get("scene", "")))
		var arranged: bool = item.get("stages", []).any(func(entry: Dictionary) -> bool: return entry.get("type") == "arrange" and str(entry.get("scene", "")) == str(art.get("scene", "")))
		if not arranged or scene_category(scene, str(art.get("category", ""))).is_empty() or not art.by is Dictionary or art.by.is_empty(): return PackedStringArray([where + ": names a scene the tale arranges, one of its categories, and a picture for its options"])
		paths = art.by.values()
		for option in art.by:
			if scene_option(scene, str(art.category), str(option)).is_empty(): errors.append(where + ": no option " + str(option))
	if art.has("from") and not item.get("stages", []).any(func(entry: Dictionary) -> bool: return str(entry.get("id", "")) == str(art.from) and str(entry.get("type", "")) == "conversation"):
		errors.append(where + ": from names one of the tale's conversations")
	for path in paths: errors.append_array(check_picture(path, where))
	return errors

static func check_picture(path: Variant, where: String) -> PackedStringArray:
	if not path is String or not ResourceLoader.exists(path): return PackedStringArray([where + ": missing picture " + str(path)])
	return PackedStringArray()

# Lines: text or {"text", "if"}; tests name real familiars, tales, choices
# and scene options; placeholders name real choices and scene categories.
func check_lines(item: Dictionary, lines: Variant, where: String, cat: MoonCatalog) -> PackedStringArray:
	var errors := PackedStringArray()
	if not lines is Array: return PackedStringArray([where + ": lines must be a list"])
	var pattern := RegEx.create_from_string(PLACEHOLDER)
	for line in lines:
		if line is Dictionary:
			for key in line:
				if key not in ["text", "if", "by"]: errors.append(where + ": unknown line key " + str(key))
			if line.has("if"): errors.append_array(check_test(item, line["if"], where, cat))
		elif not line is String:
			errors.append(where + ": a line must be text or {\"text\", \"if\"}")
			continue
		var text := line_text(line)
		if text.strip_edges().is_empty(): errors.append(where + ": an empty line")
		for found in pattern.search_all(text):
			if not found.get_string(4).is_empty() and found.get_string(1) != "scene": errors.append(where + ": only a scene's part has a colour: " + found.get_string())
			elif not found.get_string(4).is_empty() and scene_category(scene_def(found.get_string(2)), found.get_string(3)).get("colors", []).is_empty(): errors.append(where + ": {scene:%s.%s} has no colours" % [found.get_string(2), found.get_string(3)])
			if found.get_string(1) == "choice":
				if choice_entry(item, found.get_string(2)).is_empty(): errors.append(where + ": {choice:%s} names no choice in this tale" % found.get_string(2))
			elif found.get_string(1) == "discovery":
				if found.get_string(2) not in experiments_of(item) or found.get_string(3) not in MoonExperiments.PARTS: errors.append(where + ": %s names no discovery of this tale" % found.get_string())
			elif found.get_string(1) == "keeper":
				if not item.get("stages", []).any(func(entry: Dictionary) -> bool: return entry.get("type") == "keeper" and entry.get("id") == found.get_string(2)): errors.append(where + ": {keeper:%s} names no keeper stage in this tale" % found.get_string(2))
			elif found.get_string(1) == "name":
				if name_entry(item, found.get_string(2)).is_empty(): errors.append(where + ": {name:%s} names no name stage in this tale" % found.get_string(2))
			elif scene_category(scene_def(found.get_string(2)), found.get_string(3)).is_empty(): errors.append(where + ": {scene:%s.%s} names no scene category" % [found.get_string(2), found.get_string(3)])
	return errors

func check_test(item: Dictionary, test: Variant, where: String, cat: MoonCatalog) -> PackedStringArray:
	if not test is Dictionary: return PackedStringArray([where + ": a line's if must be an object"])
	var errors := PackedStringArray()
	var kinds: Array = test.keys().filter(func(key: String) -> bool: return key in LINE_TESTS)
	if kinds.size() != 1: return PackedStringArray([where + ": a line's if needs exactly one of " + ", ".join(LINE_TESTS)])
	for key in test:
		if key not in LINE_TESTS and key not in ["is", "category", "tale"]: errors.append(where + ": unknown if key " + str(key))
	var subject := find(str(test.get("tale", item.get("id", "")))) if test.has("tale") else item
	if test.has("tale") and subject.is_empty(): errors.append(where + ": unknown tale " + str(test.tale))
	# Another tale may be remembered in an older telling: whichever has it.
	if test.has("tale") and test.has("choice"):
		for telling in tellings(subject):
			if not choice_entry(telling, str(test.choice)).is_empty():
				subject = telling
				break
	match str(kinds[0]):
		"all":
			if not test["all"] is Array or test["all"].size() < 2: errors.append(where + ": all needs a list of at least two tests")
			else:
				for part in test["all"]: errors.append_array(check_test(item, part, where, cat))
		"not": errors.append_array(check_test(item, test["not"], where, cat))
		"named":
			if name_entry(subject, str(test.named)).is_empty(): errors.append(where + ": unknown name stage " + str(test.named))
		"brought", "keeper_named":
			if not subject.get("stages", []).any(func(entry: Dictionary) -> bool: return entry.get("type") == "keeper" and entry.get("id") == test[kinds[0]]): errors.append(where + ": unknown keeper stage " + str(test[kinds[0]]))
		"discovered":
			if str(test.discovered) not in experiments_of(subject): errors.append(where + ": unknown experiment " + str(test.discovered))
			for wanted in as_lines(test.get("is", [])):
				if MoonExperiments.phenomenon(MoonExperiments.def(str(test.discovered)), str(wanted)).is_empty(): errors.append(where + ": %s has no phenomenon %s" % [test.discovered, wanted])
		"home", "away":
			if cat.find_entry("familiars", str(test[kinds[0]])).is_empty(): errors.append(where + ": unknown familiar " + str(test[kinds[0]]))
		"tale_done":
			if find(str(test.tale_done)).is_empty(): errors.append(where + ": unknown tale " + str(test.tale_done))
		"choice":
			var entry := choice_entry(subject, str(test.choice))
			if entry.is_empty(): errors.append(where + ": unknown choice " + str(test.choice))
			for wanted in as_lines(test.get("is", [])):
				if option_of(entry, str(wanted)).is_empty(): errors.append(where + ": choice %s has no option %s" % [test.choice, wanted])
			if as_lines(test.get("is", [])).is_empty(): errors.append(where + ": a choice test needs is")
		"scene":
			var scene := scene_def(str(test.scene))
			var category := str(test.get("category", ""))
			if scene_category(scene, category).is_empty(): errors.append(where + ": unknown scene category %s.%s" % [test.scene, category])
			for wanted in as_lines(test.get("is", [])):
				if scene_option(scene, category, str(wanted)).is_empty(): errors.append(where + ": scene %s.%s has no option %s" % [test.scene, category, wanted])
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
		"grown":
			var family := str(condition.get("family", ""))
			var tiers: Array = cat.section("ingredients").filter(func(ingredient: Dictionary) -> bool: return ingredient.family == family).map(func(ingredient: Dictionary) -> int: return int(ingredient.tier))
			if tiers.is_empty(): errors.append(where + ": unknown ingredient family " + family)
			elif int(condition.get("tier", 1)) < 1 or int(condition.get("tier", 1)) > tiers.max(): errors.append(where + ": no %s ingredient reaches tier %d" % [family, int(condition.get("tier", 1))])
		"tale":
			if not data.tales.any(func(item: Dictionary) -> bool: return item.get("id") == condition.get("id")): errors.append(where + ": unknown tale " + str(condition.get("id", "")))
			elif condition.has("edition") and not tellings(find(str(condition.id))).any(func(telling: Dictionary) -> bool: return telling.get("edition", "") == condition.edition): errors.append(where + ": unknown edition " + str(condition.edition))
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

# `appearance_ok` checks a remembered Keeper's appearance exactly as a
# Keeper's own is checked (the save store passes it); without it, a record
# that remembers a Keeper is refused rather than trusted.
func valid_record(value: Variant, appearance_ok: Callable = Callable()) -> bool:
	if not value is Dictionary or value.size() != 2: return false
	if not value.get("active") is Dictionary or not value.get("done") is Dictionary: return false
	for id in value.done:
		var item := find(str(id))
		if item.is_empty() or value.active.has(id): return false
		var entry = value.done[id]
		item = edition_for(item, entry)
		if not entry is Dictionary or not entry.has("picks") or not valid_picks(item, entry.picks): return false
		for key in entry:
			if key not in ["picks", "scenes", "keepers", "names", "discoveries", "current"]: return false
		if entry.has("discoveries") and not valid_discoveries(item, entry.discoveries, true): return false
		if entry.has("names") and not valid_names(item, entry.names): return false
		if entry.has("scenes") and not valid_scenes(item, entry.scenes): return false
		if entry.has("current"):
			# Only the tale's redesign scene, and only beside the arrangement it was made as.
			var redesigned := str(item.get("redesign", {}).get("scene", ""))
			if redesigned.is_empty() or not entry.current is Dictionary or entry.current.keys() != [redesigned] or not entry.get("scenes", {}).has(redesigned) or not valid_scenes(item, entry.current): return false
		if entry.has("keepers") and not valid_guests(item, entry.keepers, appearance_ok): return false
	for id in value.active:
		var item := find(str(id))
		if item.is_empty(): return false
		var entry = value.active[id]
		item = edition_for(item, entry)
		if not entry is Dictionary or not entry.get("stage") is String or not valid_picks(item, entry.get("picks")): return false
		if not item.stages.any(func(stage_entry: Dictionary) -> bool: return stage_entry.id == entry.stage) and not item.get("retired", {}).get("stages", {}).has(entry.stage): return false
		for key in entry:
			if key not in ["stage", "picks", "seen", "scenes", "keepers", "names", "benches", "discoveries", "awake"]: return false
		if entry.has("awake"):
			# Only at a sky, with its shape chosen, and no more groups than it has.
			var at_sky: Dictionary = {}
			for part in item.stages: if part.id == entry.stage: at_sky = part
			var awake = entry.awake
			if str(at_sky.get("type", "")) != "stars" or not (awake is int or awake is float) or floor(float(awake)) != float(awake): return false
			var shape := str(entry.picks.get(at_sky.id, ""))
			if shape.is_empty() or int(awake) < 1 or int(awake) > sky_groups(at_sky, shape): return false
		if entry.has("discoveries") and not valid_discoveries(item, entry.discoveries, false): return false
		# Past an experiment, there is always something that was remembered.
		for part in item.stages:
			if part.id == entry.get("stage"): break
			if part.type == "experiment" and entry.get("stage") != "" and not entry.get("discoveries", {}).has(part.experiment): return false
		if entry.has("benches"):
			if not entry.benches is Dictionary or entry.benches.is_empty(): return false
			for experiment_id in entry.benches:
				if str(experiment_id) not in experiments_of(item) or not MoonExperiments.valid_bench(MoonExperiments.def(str(experiment_id)), entry.benches[experiment_id]): return false
		if entry.has("names") and not valid_names(item, entry.names): return false
		if entry.has("scenes") and not valid_scenes(item, entry.scenes): return false
		if entry.has("keepers") and not valid_guests(item, entry.keepers, appearance_ok): return false
		if entry.has("seen"):
			if not entry.seen is Dictionary or entry.seen.size() > MoonSaveStore.MAX_KEEPERS: return false
			for keeper_id in entry.seen:
				var revision = entry.seen[keeper_id]
				if not keeper_id is String or keeper_id.length() != 32 or not keeper_id.is_valid_hex_number(false): return false
				if not (revision is int or revision is float) or not is_finite(float(revision)) or revision < 1 or floor(float(revision)) != float(revision): return false
	return true

# Names given in a tale: only at its own name stages, each a valid name.
static func valid_names(item: Dictionary, names: Variant) -> bool:
	if not names is Dictionary or names.is_empty(): return false
	for stage_id in names:
		if name_entry(item, str(stage_id)).is_empty() or not valid_given_name(names[stage_id]): return false
	return true

# What was found: only in this tale's own experiments. A finished one is
# always named; one still to be named may not be.
static func valid_discoveries(item: Dictionary, found: Variant, named: bool) -> bool:
	if not found is Dictionary or found.is_empty(): return false
	for experiment_id in found:
		if str(experiment_id) not in experiments_of(item) or not MoonExperiments.valid_discovery(MoonExperiments.def(str(experiment_id)), found[experiment_id], named): return false
	return true

static func valid_picks(item: Dictionary, picks: Variant) -> bool:
	if not picks is Dictionary or picks.size() > MAX_PICKS: return false
	for choice_id in picks:
		var entry := choice_entry(item, str(choice_id))
		if entry.is_empty() or not picks[choice_id] is String: return false
		var option := option_of(entry, picks[choice_id])
		if option.is_empty() or not option.get("advance", true): return false
	return true

# Remembered Keepers: one per keeper stage of this tale, each exactly an id,
# a name and an appearance as valid as a Keeper's own.
static func valid_guests(item: Dictionary, guests: Variant, appearance_ok: Callable) -> bool:
	if not guests is Dictionary or guests.is_empty() or not appearance_ok.is_valid(): return false
	for stage_id in guests:
		if not item.stages.any(func(entry: Dictionary) -> bool: return entry.get("type") == "keeper" and entry.id == stage_id): return false
		var snapshot: Variant = guests[stage_id]
		if not snapshot is Dictionary or snapshot.size() != 3: return false
		var keeper_id: Variant = snapshot.get("id")
		if not keeper_id is String or keeper_id.length() != 32 or not keeper_id.is_valid_hex_number(false): return false
		var name: Variant = snapshot.get("name")
		if not name is String or name.length() > MoonSaveStore.MAX_NAME or name.contains("\n") or name.contains("\r"): return false
		if not appearance_ok.call(snapshot.get("appearance")): return false
	return true

# Saved arrangements: only scenes this tale uses, real categories, options
# and colours. A scene saved without some category keeps its default.
static func valid_scenes(item: Dictionary, scenes: Variant) -> bool:
	if not scenes is Dictionary or scenes.size() > 4: return false
	var used: Array = [str(item.get("ending_scene", ""))]
	for entry in item.stages:
		if entry.get("type") == "arrange": used.append(str(entry.scene))
	for scene_id in scenes:
		if not scene_id is String or scene_id not in used or not scenes[scene_id] is Dictionary: return false
		var scene := scene_def(scene_id)
		for category_id in scenes[scene_id]:
			var category := scene_category(scene, str(category_id))
			var pick: Variant = scenes[scene_id][category_id]
			if category.is_empty() or not pick is Dictionary or pick.size() != 2 or not pick.get("option") is String or not pick.get("color") is String: return false
			if scene_option(scene, category_id, pick.option).is_empty(): return false
			# A category with colours needs one of them (or a retired one); a
			# category without takes "" (or a retired colour an older record kept).
			var colors: Array = category.get("colors", [])
			var known: Array = colors + category.get("retired_colors", [])
			if not (pick.color == "" and colors.is_empty()) and not known.any(func(entry: Dictionary) -> bool: return entry.id == pick.color): return false
	return true
