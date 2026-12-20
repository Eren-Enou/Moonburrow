class_name MoonHousehold
extends RefCounted

# The friends as one household: what they notice about the player's choices,
# small exchanges between two of them, what they say about a treasure, and
# where each is resting today. Everything here is for this visit only: nothing
# is saved, counted, scored or owed, and no line depends on having been away.
# The words are content (household.json), provisional and easy to replace.

const CONDITIONS := ["decor", "project", "tale", "found", "familiar"]
# How often a friend takes the place beside something they love.
const NEAR_TREASURE := 0.7

static var shared: Dictionary = {}
var data: Dictionary = shared_data()
var state: MoonState
var catalog: MoonCatalog
var companions: MoonCompanions
var tales: MoonTales
var rng := RandomNumberGenerator.new()
# This session only.
var played: Array = []
var last_moment: Dictionary = {}
var treasure_turns := {}
# Every Keeper's appearance when this visit began, and, for each friend who
# remarks on a new look, every appearance they have seen each Keeper in since.
var looks_then := {}
var looks_seen := {}
var look_turns := {}

static func shared_data() -> Dictionary:
	if shared.is_empty(): shared = JSON.parse_string(FileAccess.get_file_as_string("res://content/household.json"))
	return shared

func _init(s: MoonState, c: MoonCatalog, bonds: MoonCompanions, stories: MoonTales) -> void:
	state = s
	catalog = c
	companions = bonds
	tales = stories
	rng.randomize()
	# Called through, not held: the two never keep each other alive.
	companions.more_context = notices
	companions.more_everyday = everyday
	companions.more_now = noticed_look
	looks_then = keeper_looks()

# Whether something is true of the sanctuary now. Anything a journal idea or
# a tale can ask about may be asked here too.
func met(condition: Dictionary) -> bool:
	match str(condition.kind):
		"decor": return condition.id in state.value.placements.values()
		"project": return tales.journal.done(str(condition.id))
	return tales.met(condition)

func holds(entry: Dictionary) -> bool:
	return entry.get("if", []).all(met)

# What a friend says on any day: lines as text, or {"text", "if"} for lines
# that belong to a later time (after a tale, say).
func everyday(id: String) -> Array:
	return data.everyday.get(id, []).filter(func(line: Variant) -> bool: return line is String or holds(line)).map(func(line: Variant) -> String: return str(line.text) if line is Dictionary else str(line))

# --- A new look ------------------------------------------------------------
# A friend with `looks` lines notices when a Keeper has been changed since
# they last saw them: a new look, or one they have seen before this visit
# ("an old favourite"). Once for each change; a Keeper who is new, or
# unchanged, is not remarked on. Nothing is judged, saved or counted.

func keeper_looks() -> Dictionary:
	var result := {}
	for keeper in state.value.atelier.get("keeper_designs", []):
		result[str(keeper.id)] = JSON.stringify(keeper.appearance, "", true)
	return result

func noticed_look(id: String) -> String:
	var entry: Dictionary = data.get("looks", {}).get(id, {})
	if entry.is_empty() or not holds(entry): return ""
	if not looks_seen.has(id):
		looks_seen[id] = {}
		for keeper_id in looks_then: looks_seen[id][keeper_id] = [looks_then[keeper_id]]
	var seen: Dictionary = looks_seen[id]
	var line := ""
	var now := keeper_looks()
	for keeper_id in now:
		if not seen.has(keeper_id):
			seen[keeper_id] = [now[keeper_id]]
			continue
		var before: Array = seen[keeper_id]
		if now[keeper_id] == before.back(): continue
		var again: bool = now[keeper_id] in before
		before.erase(now[keeper_id])
		before.append(now[keeper_id])
		if not line.is_empty(): continue
		if again: line = str(entry.again)
		else:
			var turn := int(look_turns.get(id, 0))
			look_turns[id] = turn + 1
			line = str(entry.changed[turn % entry.changed.size()])
	return line

func notices(id: String) -> Array:
	return data.notices.filter(func(entry: Dictionary) -> bool: return entry.familiar == id and holds(entry)).map(func(entry: Dictionary) -> String: return str(entry.text))

# --- Exchanges ------------------------------------------------------------

static func speakers(moment: Dictionary) -> Array:
	var result: Array = []
	for line in moment.lines:
		if line.by not in result: result.append(line.by)
	return result

# An exchange between friends who are both here, not yet heard today. One that
# is about something in the sanctuary usually comes before one that is not.
func next_moment(present: Array) -> Dictionary:
	var ready: Array = data.moments.filter(func(moment: Dictionary) -> bool:
		return moment.id not in played and speakers(moment).all(func(id: String) -> bool: return id in present) and holds(moment))
	if ready.is_empty(): return {}
	var about: Array = ready.filter(func(moment: Dictionary) -> bool: return moment.has("if"))
	if not about.is_empty() and rng.randf() < 0.65: ready = about
	var chosen: Dictionary = ready[rng.randi_range(0, ready.size() - 1)]
	played.append(chosen.id)
	last_moment = {"follow": chosen.follow.duplicate()}
	return chosen

# What a friend adds if the player turns to them after an exchange, once.
func follow(id: String) -> String:
	var line := str(last_moment.get("follow", {}).get(id, ""))
	if not line.is_empty(): last_moment.follow.erase(id)
	return line

# How long a line stays up: long enough to read without hurrying.
static func reading_time(text: String) -> float:
	return clampf(2.4 + text.length() * 0.048, 4.0, 9.0)

# --- Treasures ------------------------------------------------------------

# What is said when a placed treasure is touched: each friend here with
# something to say about it, in turn, and then the treasure's own description.
func about_treasure(decor_id: String, present: Array) -> Dictionary:
	var decor := catalog.find_entry("decorations", decor_id)
	if decor.is_empty(): return {}
	var options: Array = []
	for id in present:
		var line := str(companions.profile(id).get("decor", {}).get(decor_id, ""))
		if not line.is_empty(): options.append({"familiar": id, "text": line})
	options.append({"familiar": "", "text": "%s. %s" % [decor.name, decor.description]})
	var turn := int(treasure_turns.get(decor_id, 0))
	treasure_turns[decor_id] = turn + 1
	return options[turn % options.size()]

# --- Resting places -------------------------------------------------------

# Where each friend rests this visit: the same places the sanctuary has
# always had, shared out a little differently each time. Someone who loves a
# treasure often sits by it. Guests the player placed keep their own place.
func seating(present: Array, guests: Array = []) -> Dictionary:
	var own := {}
	for familiar in catalog.section("familiars"):
		var spot: Array = familiar.get("sanctuary_position", [270, 470])
		own[familiar.id] = Vector2(float(spot[0]), float(spot[1]))
	var free: Array = own.keys()
	var result := {}
	for id in guests:
		result[id] = own[id]
		free.erase(id)
	var order: Array = present.filter(func(id: String) -> bool: return id not in guests)
	for index in range(order.size() - 1, 0, -1):
		var other := rng.randi_range(0, index)
		var kept: Variant = order[index]
		order[index] = order[other]
		order[other] = kept
	var waiting: Array = []
	for id in order:
		var treasure := beloved_spot(id)
		if treasure == Vector2.INF or rng.randf() > NEAR_TREASURE: waiting.append(id)
		else: take_nearest(id, treasure, own, free, result)
	for id in waiting: take_nearest(id, own[id], own, free, result)
	for id in order: result[id] += Vector2(rng.randf_range(-5, 5), rng.randf_range(-3, 3))
	return result

func take_nearest(id: String, spot: Vector2, own: Dictionary, free: Array, result: Dictionary) -> void:
	var best: String = free[0]
	for seat in free:
		if own[seat].distance_to(spot) < own[best].distance_to(spot): best = seat
	result[id] = own[best]
	free.erase(best)

# How much of the room a friend takes up at a place: a little less at the back
# and a little more at the front, with their feet where they were. All one
# size, whoever sat in front looked the smallest.
static func standing(spot: Vector2, scale: float = 1.0) -> Rect2:
	var size := Vector2(118, 118) * scale
	var feet := spot + Vector2(0, size.y * 0.5)
	size *= clampf(remap(spot.y, 405.0, 532.0, 0.94, 1.10), 0.92, 1.12)
	return Rect2(feet - Vector2(size.x * 0.5, size.y), size)

# Where something they love is placed, or INF.
func beloved_spot(id: String) -> Vector2:
	var profile := companions.profile(id)
	var liked := Vector2.INF
	for slot in catalog.section("slots"):
		if not state.value.placements.has(slot.id): continue
		var decor := catalog.find_entry("decorations", state.value.placements[slot.id])
		var spot := Vector2(float(slot.position[0]), float(slot.position[1]))
		if companions.matches(profile.get("favorite", {}), decor): return spot
		if profile.get("decor", {}).has(decor.get("id", "")): liked = spot
	return liked

func manner(id: String) -> Dictionary:
	return data.manners.get(id, {"breath": 1.8, "rise": 0.025})

# --- Validation -----------------------------------------------------------

func validate(wandering: MoonWandering) -> PackedStringArray:
	var errors := PackedStringArray()
	var ids: Array = []
	for familiar in catalog.section("familiars"): ids.append(familiar.id)
	for id in data.everyday:
		if id not in ids: errors.append("Everyday lines for an unknown familiar: " + id)
		for line in data.everyday[id]:
			if line is String and not line.strip_edges().is_empty(): continue
			if not line is Dictionary or str(line.get("text", "")).strip_edges().is_empty() or not line.get("if") is Array or line.if.is_empty() or line.keys().any(func(key: String) -> bool: return key not in ["text", "if"]):
				errors.append("An everyday line is text, or {\"text\", \"if\"} with conditions: " + id)
			else: errors.append_array(check_conditions(line, wandering))
	for id in data.get("looks", {}):
		var entry: Variant = data.looks[id]
		if id not in ids: errors.append("Lines about a new look for an unknown familiar: " + id)
		if not entry is Dictionary or not entry.get("changed") is Array or entry.changed.is_empty() or not entry.changed.all(func(line: Variant) -> bool: return line is String and not line.strip_edges().is_empty()) or not entry.get("again") is String or entry.again.strip_edges().is_empty():
			errors.append("Lines about a new look need changed (a list) and again: " + id)
		elif entry.has("if"): errors.append_array(check_conditions(entry, wandering))
	for entry in data.notices:
		var about := str(entry.get("text", "")).left(40)
		if entry.get("familiar", "") not in ids or about.is_empty(): errors.append("A notice needs a familiar and a text: " + about)
		if entry.get("if", []).is_empty(): errors.append("A notice must be about something: " + about)
		errors.append_array(check_conditions(entry, wandering))
	var seen: Array = []
	for moment in data.moments:
		var id := str(moment.get("id", ""))
		if id.is_empty() or id in seen: errors.append("A moment needs an id of its own: " + id)
		seen.append(id)
		var who := speakers(moment)
		if who.size() != 2 or who.any(func(speaker: String) -> bool: return speaker not in ids): errors.append("A moment is between two known friends: " + id)
		if moment.lines.size() < 2 or moment.lines.size() > 3: errors.append("A moment is two or three lines: " + id)
		for line in moment.lines:
			if str(line.get("text", "")).is_empty() or str(line.text).length() > 140: errors.append("A line in a moment is one short thing: " + id)
		for speaker in moment.get("follow", {}):
			if speaker not in who: errors.append("Only someone in the moment can add to it: " + id)
		errors.append_array(check_conditions(moment, wandering))
	for id in data.manners:
		var way: Dictionary = data.manners[id]
		if id not in ids: errors.append("Manner for an unknown familiar: " + id)
		if float(way.get("breath", 0)) < 1.0 or float(way.get("rise", 1)) > 0.05 or absf(float(way.get("sway", 0))) > 2.0 or float(way.get("fade", 1)) < 0.7: errors.append("Manners are small and slow: " + id)
	return errors

func check_conditions(entry: Dictionary, wandering: MoonWandering) -> PackedStringArray:
	var errors := PackedStringArray()
	var about := str(entry.get("id", entry.get("text", ""))).left(40)
	for condition in entry.get("if", []):
		var kind := str(condition.get("kind", ""))
		if kind not in CONDITIONS and kind not in MoonJournal.KINDS:
			errors.append("Unknown condition %s: %s" % [kind, about])
			continue
		match kind:
			"decor":
				if catalog.find_entry("decorations", str(condition.id)).is_empty(): errors.append("Unknown treasure: " + about)
			"project":
				if tales.journal.project(str(condition.id)).is_empty(): errors.append("Unknown project: " + about)
			"tale":
				if tales.tale(str(condition.id)).is_empty(): errors.append("Unknown tale: " + about)
				elif condition.has("edition") and not MoonTales.tellings(MoonTales.find(str(condition.id))).any(func(telling: Dictionary) -> bool: return telling.get("edition", "") == condition.edition): errors.append("Unknown edition: " + about)
			"found":
				for point in condition.ids:
					if wandering.point(str(point)).is_empty(): errors.append("Unknown find: " + about)
			"light":
				for light in condition.lights:
					if MoonSanctuary.new(MoonState.new()).atmosphere(str(light)).is_empty(): errors.append("Unknown light: " + about)
		for key in ["collection", "category"]:
			if condition.has(key) and kind == "placed" and not catalog.section("decorations").any(func(decor: Dictionary) -> bool: return decor[key] == condition[key]): errors.append("Unknown %s: %s" % [key, about])
	return errors
