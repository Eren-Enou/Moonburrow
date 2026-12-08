class_name MoonSaveStore
extends RefCounted

var base_path: String
var writable := true
var notice := ""
var catalog: MoonCatalog
var atelier := MoonAtelierCatalog.new()
var migration_source := ""

func _init(c: MoonCatalog, path: String = "user://moonburrow.json") -> void:
	catalog = c
	base_path = path

func valid(data: Variant) -> bool:
	return valid_base(data, MoonState.VERSION) and valid_atelier(data.get("atelier"))

func valid_source(data: Variant) -> bool:
	return valid(data) or valid_base(data, 1)

func valid_base(data: Variant, version: int) -> bool:
	if not data is Dictionary:
		return false
	if not whole(data.get("version")) or int(data.version) != version:
		return false
	var defaults := MoonState.new().value
	for key in defaults:
		if key == "atelier": continue
		if not data.has(key) or typeof(data[key]) != typeof(defaults[key]):
			# JSON stores all numbers as floats.
			if not data.has(key) or not (defaults[key] is int and (data[key] is float or data[key] is int)):
				return false
	if data.board.size() != 30 or not whole(data.dust) or not whole(data.tutorial) or data.tutorial > 6:
		return false
	for id in data.board:
		if not id is String or (id != "" and catalog.ingredient(id).is_empty()):
			return false
	for key in ["inventory", "offerings"]:
		for id in data[key]:
			if catalog.find_entry("ingredients" if key == "inventory" else "recipes", id).is_empty() or not whole(data[key][id]):
				return false
	for key in ["familiars", "new_familiars", "owned_decor", "milestones", "recipes"]:
		var seen: Array = []
		var section_name: String = {"new_familiars": "familiars", "owned_decor": "decorations"}.get(key, key)
		for id in data[key]:
			if not id is String or id in seen or catalog.find_entry(section_name, id).is_empty():
				return false
			seen.append(id)
	for id in data.new_familiars:
		if id not in data.familiars:
			return false
	var used: Array = []
	for slot_id in data.placements:
		var slot := catalog.find_entry("slots", slot_id)
		var id = data.placements[slot_id]
		if not id is String:
			return false
		var decor := catalog.find_entry("decorations", id)
		if slot.is_empty() or decor.is_empty() or id not in data.owned_decor or id in used or decor.category not in slot.categories:
			return false
		used.append(id)
	for key in ["music", "ambience", "sfx"]:
		# Ambience is an additive optional v1 setting. Missing is silent for
		# existing players; a malformed present value must still be rejected.
		var level = data.settings.get(key, 0.0 if key == "ambience" else null)
		if not (level is int or level is float) or not is_finite(float(level)) or level < 0 or level > 1:
			return false
	for key in ["reduced_motion", "haptics"]:
		if not data.settings.get(key) is bool:
			return false
	return true

func valid_atelier(value: Variant) -> bool:
	if not value is Dictionary: return false
	if not value.get("designs") is Array or value.designs.size() > 64: return false
	if not value.get("unlocked") is Array or value.unlocked.size() > atelier.data.parts.size(): return false
	var unlocked: Array = []
	for id in value.unlocked:
		if not id is String or id in unlocked: return false
		var part := atelier.entry("parts", id)
		if part.is_empty() or part.starter: return false
		unlocked.append(id)
	var ids: Array = []
	for design in value.designs:
		if not design is Dictionary or not design.get("id") is String: return false
		var id: String = design.id
		if id.length() != 32 or not id.is_valid_hex_number(false) or id in ids: return false
		if not design.get("name") is String or design.name.length() > 40 or design.name.contains("\n") or design.name.contains("\r"): return false
		if not whole(design.get("revision")) or design.revision < 1: return false
		if not atelier.valid_appearance(design.get("appearance"), unlocked): return false
		ids.append(id)
	if not value.get("displays") is Dictionary or value.displays.size() > catalog.section("familiars").size(): return false
	for anchor in value.displays:
		if catalog.find_entry("familiars", anchor).is_empty() or not value.displays[anchor] is String or value.displays[anchor] not in ids: return false
	if not value.get("project") is String or (value.project != "" and (atelier.entry("parts", value.project).is_empty() or atelier.owned(value.project, unlocked))): return false
	if not value.get("resident") is Dictionary: return false
	for key in ["visible", "sound"]:
		if not value.resident.get(key) is bool: return false
	return true

func migrated(data: Dictionary) -> Dictionary:
	var candidate := data.duplicate(true)
	if int(candidate.version) == 1:
		candidate.version = 2
		candidate["atelier"] = MoonState.new().value.atelier.duplicate(true)
	return candidate

func whole(number: Variant) -> bool:
	return (number is int or number is float) and is_finite(float(number)) and number >= 0 and number <= 1000000000 and floor(float(number)) == float(number)

func read_file(path: String) -> Variant:
	var file := FileAccess.open(path, FileAccess.READ)
	if not file:
		return null
	var parser := JSON.new()
	return parser.data if parser.parse(file.get_as_text()) == OK else null

func load_state() -> MoonState:
	var state := MoonState.new()
	if not FileAccess.file_exists(base_path) and not FileAccess.file_exists(base_path + ".bak"):
		return state
	var data = read_file(base_path)
	if data is Dictionary and whole(data.get("version", 0)) and data.get("version", 0) > MoonState.VERSION:
		writable = false
		notice = "This save belongs to a newer Moonburrow. Update the game to protect your progress. Saving is paused."
		return state
	if valid_source(data):
		migration_source = base_path if int(data.version) == 1 else ""
		state.value = migrated(data)
		add_audio_defaults(state)
		return state
	data = read_file(base_path + ".bak")
	if valid_source(data):
		migration_source = base_path + ".bak" if int(data.version) == 1 else ""
		state.value = migrated(data)
		add_audio_defaults(state)
		notice = "Your last safe save was recovered. The damaged file has been preserved."
		preserve_file(base_path)
		return state
	writable = false
	notice = "Your save could not be read. Your files are untouched. Saving is paused; see the save recovery guide."
	return state

func add_audio_defaults(state: MoonState) -> void:
	if not state.value.settings.has("ambience"):
		# Do not rewrite the original file on load or unexpectedly unmute it.
		state.value.settings["ambience"] = 0.0

func preserve_file(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.copy_absolute(path, path + ".damaged-" + str(Time.get_unix_time_from_system()))

func save(state: MoonState) -> bool:
	if not writable or not valid(state.value):
		return false
	var pending := base_path + ".tmp"
	var file := FileAccess.open(pending, FileAccess.WRITE)
	if not file:
		return false
	file.store_string(JSON.stringify(state.value))
	file.flush()
	file.close()
	if not valid(read_file(pending)):
		return false
	# Preserve exact v1 bytes independently of rolling backups before any replace.
	if not migration_source.is_empty():
		var original := base_path + ".v1-original"
		if not valid_base(read_file(migration_source), 1): return false
		if FileAccess.file_exists(original):
			if FileAccess.get_file_as_bytes(original) != FileAccess.get_file_as_bytes(migration_source): return false
		elif DirAccess.copy_absolute(migration_source, original) != OK: return false
		if FileAccess.get_file_as_bytes(original) != FileAccess.get_file_as_bytes(migration_source): return false
	if FileAccess.file_exists(base_path) and valid_source(read_file(base_path)):
		if DirAccess.copy_absolute(base_path, base_path + ".bak") != OK:
			return false
	if DirAccess.rename_absolute(pending, base_path) != OK: return false
	migration_source = ""
	return true
