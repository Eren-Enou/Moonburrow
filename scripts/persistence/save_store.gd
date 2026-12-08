class_name MoonSaveStore
extends RefCounted

var base_path: String
var writable := true
var notice := ""
var catalog: MoonCatalog

func _init(c: MoonCatalog, path: String = "user://moonburrow.json") -> void:
	catalog = c
	base_path = path

func valid(data: Variant) -> bool:
	if not data is Dictionary:
		return false
	if not whole(data.get("version")) or int(data.version) != MoonState.VERSION:
		return false
	var defaults := MoonState.new().value
	for key in defaults:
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
	if valid(data):
		state.value = data
		add_audio_defaults(state)
		return state
	data = read_file(base_path + ".bak")
	if valid(data):
		state.value = data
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
	if FileAccess.file_exists(base_path) and valid(read_file(base_path)):
		if DirAccess.copy_absolute(base_path, base_path + ".bak") != OK:
			return false
	return DirAccess.rename_absolute(pending, base_path) == OK
