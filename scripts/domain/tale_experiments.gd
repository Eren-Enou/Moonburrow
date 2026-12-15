class_name MoonExperiments
extends RefCounted

# An experiment a tale can hold (content/tales.json, "experiments"): a few
# specimens, two of them set beside something curious, and a way to encourage
# it. Every pair does something and no pair does better than another. Which
# side a specimen is on changes nothing but the picture. This file knows what
# an experiment is and what a kept discovery must look like; MoonTales keeps
# the player's own.

const MAX_NAME := 40
# How often somebody has looked is only ever used to choose a remark.
const MAX_TIMES := 99
const MANNERS := ["whisper", "hum", "call"]
# Pictures that go with a painted phenomenon rather than being one.
const PAINTED_EXTRAS := ["echo_reflection", "island_drop"]
const PARTS := ["name", "phenomenon", "specimens", "method"]
# Marks that would turn the writing after a name around, or hide in it.
const UNWELCOME := [0x7F, 0x2028, 0x2029, 0x202A, 0x202B, 0x202C, 0x202D, 0x202E, 0x2066, 0x2067, 0x2068, 0x2069, 0xFFFE, 0xFFFF]
const BLANK := [0x20, 0xA0, 0x1680, 0x2000, 0x2001, 0x2002, 0x2003, 0x2004, 0x2005, 0x2006, 0x2007, 0x2008, 0x2009, 0x200A, 0x200B, 0x200C, 0x200D, 0x200E, 0x200F, 0x202F, 0x205F, 0x2060, 0x3000, 0xFE0E, 0xFE0F, 0xFEFF]

static func def(id: String) -> Dictionary:
	return entry(MoonTales.shared_data().get("experiments", []), id)

static func entry(list: Array, id: String) -> Dictionary:
	for item in list:
		if item.get("id") == id: return item
	return {}

static func specimen(experiment: Dictionary, id: String) -> Dictionary:
	return entry(experiment.get("specimens", []), id)

static func method(experiment: Dictionary, id: String) -> Dictionary:
	return entry(experiment.get("methods", []), id)

static func phenomenon(experiment: Dictionary, id: String) -> Dictionary:
	return entry(experiment.get("phenomena", []), id)

# What two specimens do together, whichever way round they are.
static func together(experiment: Dictionary, beside: Array) -> Dictionary:
	if beside.size() != 2 or beside[0] == beside[1]: return {}
	for item in experiment.get("phenomena", []):
		if beside[0] in item.of and beside[1] in item.of: return item
	return {}

static func empty_bench() -> Dictionary:
	return {"beside": ["", ""], "next": 0, "method": "", "seen": false, "times": 0}

# --- Names -----------------------------------------------------------------

static func tidy_name(value: String) -> String:
	var from := 0
	var to := value.length()
	while from < to and (value.unicode_at(from) in BLANK or value.unicode_at(from) < 32): from += 1
	# A joiner or a colour mark at the end belongs to the letter before it.
	while to > from and (value.unicode_at(to - 1) < 32 or (value.unicode_at(to - 1) in BLANK and value.unicode_at(to - 1) not in [0x200D, 0xFE0E, 0xFE0F])): to -= 1
	return value.substr(from, to - from)

# Anything a person might write on one line, shown exactly as they wrote it.
static func valid_name(value: Variant) -> bool:
	if not value is String or value.is_empty() or value.length() > MAX_NAME or value != tidy_name(value): return false
	for at in value.length():
		if value.unicode_at(at) < 32 or value.unicode_at(at) in UNWELCOME: return false
	return true

# --- What a save may hold ---------------------------------------------------

static func valid_bench(experiment: Dictionary, value: Variant) -> bool:
	if experiment.is_empty() or not value is Dictionary or value.size() != 5: return false
	if not value.get("beside") is Array or value.beside.size() != 2 or not value.get("method") is String or not value.get("seen") is bool: return false
	for id in value.beside:
		if not id is String or (id != "" and specimen(experiment, id).is_empty()): return false
	if value.beside[0] != "" and value.beside[0] == value.beside[1]: return false
	if value.method != "" and method(experiment, value.method).is_empty(): return false
	if value.seen and (together(experiment, value.beside).is_empty() or value.method == ""): return false
	return whole(value.get("next"), 0, 1) and whole(value.get("times"), 0, MAX_TIMES)

static func valid_discovery(experiment: Dictionary, value: Variant, named: bool) -> bool:
	if experiment.is_empty() or not value is Dictionary: return false
	for key in value:
		if key not in ["beside", "phenomenon", "method", "name"]: return false
	if not value.get("beside") is Array or not value.beside.all(func(id: Variant) -> bool: return id is String): return false
	if not value.get("phenomenon") is String or together(experiment, value.beside).get("id", "") != value.phenomenon or value.phenomenon == "": return false
	if not value.get("method") is String or method(experiment, value.method).is_empty(): return false
	return valid_name(value.name) if value.has("name") else not named

# A whole number, as JSON may hand it back (3.0).
static func whole(value: Variant, low: int, high: int) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value) == floorf(float(value)) and value >= low and value <= high

# Every picture it needs.
static func pictures(experiment: Dictionary) -> Array:
	var bench: Dictionary = experiment.get("bench", {})
	var result: Array = ["art", "stone", "page"].map(func(key: String) -> String: return str(bench.get(key, "")))
	for key in bench.get("painted", {}):
		var value: Variant = bench.painted[key]
		result += (value as Array).map(func(path: Variant) -> String: return str(path)) if value is Array else [str(value)]
	return result + experiment.get("specimens", []).map(func(thing: Dictionary) -> String: return str(thing.get("art", "")))

# --- In words ---------------------------------------------------------------

static func word(experiment: Dictionary, discovery: Dictionary, part: String) -> String:
	if discovery.is_empty(): return ""
	match part:
		"name": return str(discovery.get("name", phenomenon(experiment, str(discovery.phenomenon)).get("name", "")))
		"phenomenon": return str(phenomenon(experiment, str(discovery.phenomenon)).get("name", ""))
		"specimens": return " and ".join(discovery.beside.map(func(id: String) -> String: return str(specimen(experiment, id).get("word", ""))))
		"method": return str(method(experiment, str(discovery.method)).get("told", ""))
	return ""

# --- Validation ---------------------------------------------------------------

static func validate(experiments: Variant) -> PackedStringArray:
	var errors := PackedStringArray()
	if not experiments is Array: return PackedStringArray(["experiments must be a list"])
	var ids: Array = []
	for item in experiments:
		var id := str(item.get("id", ""))
		var where := "Experiment " + id
		if not id.is_valid_identifier() or id in ids: errors.append(where + ": ids must be unique letters, digits and underscores")
		ids.append(id)
		for part in ["specimens", "methods", "phenomena"]:
			var known: Array = []
			for thing in item.get(part, []):
				var thing_id := str(thing.get("id", ""))
				if not thing_id.is_valid_identifier() or thing_id in known: errors.append("%s: %s ids must be unique letters, digits and underscores" % [where, part])
				known.append(thing_id)
				if str(thing.get("name", "")).strip_edges().is_empty(): errors.append("%s: %s has no name" % [where, thing_id])
		var specimens: Array = item.get("specimens", [])
		if specimens.size() < 3: errors.append(where + ": needs at least three specimens")
		for thing in specimens:
			for key in ["short", "word", "about"]:
				if str(thing.get(key, "")).is_empty(): errors.append("%s: specimen %s has no %s" % [where, thing.get("id", ""), key])
			if not ResourceLoader.exists(str(thing.get("art", ""))): errors.append("%s: missing picture %s" % [where, thing.get("art", "")])
		if item.get("methods", []).size() < 2: errors.append(where + ": needs at least two methods")
		for thing in item.get("methods", []):
			if str(thing.get("manner", "")) not in MANNERS: errors.append("%s: method %s needs a manner the picture knows: %s" % [where, thing.get("id", ""), ", ".join(MANNERS)])
			if str(thing.get("told", "")).is_empty(): errors.append("%s: method %s has no told" % [where, thing.get("id", "")])
		# Every two specimens do exactly one thing.
		for first in specimens.size():
			for second in range(first + 1, specimens.size()):
				var pair := [str(specimens[first].get("id", "")), str(specimens[second].get("id", ""))]
				var found: Array = item.get("phenomena", []).filter(func(thing: Dictionary) -> bool: return pair[0] in thing.get("of", []) and pair[1] in thing.get("of", []))
				if found.size() != 1: errors.append("%s: %s and %s must do exactly one thing" % [where, pair[0], pair[1]])
		for thing in item.get("phenomena", []):
			var what := "%s: %s" % [where, thing.get("id", "")]
			if not thing.get("of") is Array or thing.of.size() != 2 or thing.of.any(func(id_of: Variant) -> bool: return specimen(item, str(id_of)).is_empty()): errors.append(what + " must be of two known specimens")
			for key in ["description", "reaction"]:
				if str(thing.get(key, "")).is_empty(): errors.append("%s has no %s" % [what, key])
			if not MoonAudio.known(str(thing.get("sound", ""))): errors.append("%s: unknown sound %s" % [what, thing.get("sound", "")])
			if str(thing.get("shape", "")) not in MoonWorkbenchPicture.SHAPES: errors.append("%s: unknown shape %s" % [what, thing.get("shape", "")])
			if not valid_name(thing.get("name")): errors.append(what + " has a name the notebook could not hold")
		for key in ["first", "again", "several", "chosen"]:
			if str(item.get("remarks", {}).get(key, "")).is_empty(): errors.append("%s: no remark for %s" % [where, key])
		errors.append_array(check_bench(item.get("bench", {}), where))
	return errors

# Where everything stands in the painted picture, in its own pixels.
static func check_bench(bench: Variant, where: String) -> PackedStringArray:
	var errors := PackedStringArray()
	if not bench is Dictionary: return PackedStringArray([where + ": no bench"])
	var pair := func(value: Variant) -> bool: return value is Array and value.size() == 2 and value.all(func(number: Variant) -> bool: return (number is int or number is float) and number >= 0 and number <= 4096)
	for key in ["canvas", "stone_at", "stone_size", "specimen_size"]:
		if not pair.call(bench.get(key)) or bench[key][0] < 1 or bench[key][1] < 1: errors.append("%s: the bench needs %s, two numbers" % [where, key])
	if not bench.get("places") is Array or bench.places.size() != 2 or not bench.places.all(pair): errors.append(where + ": the bench needs two places")
	for key in ["art", "stone", "page"]:
		if not ResourceLoader.exists(str(bench.get(key, ""))): errors.append("%s: missing picture %s" % [where, bench.get(key, "")])
	# Where a specimen's light leaves it, in its own frame (above a cork).
	if bench.has("mouths") and (not bench.mouths is Dictionary or not bench.mouths.values().all(pair)): errors.append(where + ": mouths are {specimen: [x, y]}")
	# Painted phenomena: three pictures each, drawn along the same paths as
	# the drawn ones. A phenomenon with none is drawn as before.
	if bench.has("painted"):
		if not bench.painted is Dictionary: errors.append(where + ": painted is {phenomenon: [three pictures]}")
		else:
			for key in bench.painted:
				var value: Variant = bench.painted[key]
				if str(key) in PAINTED_EXTRAS:
					if not value is String or not ResourceLoader.exists(value): errors.append("%s: missing picture %s" % [where, value])
				elif str(key) not in MoonWorkbenchPicture.SHAPES or not value is Array or value.size() != 3: errors.append("%s: painted %s needs three pictures" % [where, key])
				else:
					for path in value:
						if not path is String or not ResourceLoader.exists(path): errors.append("%s: missing picture %s" % [where, path])
	return errors
