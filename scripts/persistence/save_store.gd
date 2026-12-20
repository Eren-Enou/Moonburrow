class_name MoonSaveStore
extends RefCounted

var base_path: String
var writable := true
# The last save did not reach the disk. The game goes on from memory, every
# later action tries again, and the pages in front of the player say so.
var unsaved := false
var notice := ""
var catalog: MoonCatalog
var atelier := MoonAtelierCatalog.new()
var keepers := MoonKeeperCatalog.new()
var wandering := MoonWandering.new()
var journal := MoonJournal.new()
var sanctuary := MoonSanctuary.new()
var wardrobe := MoonWardrobe.new()
var tales := MoonTales.new()
var sketchbook := MoonSketchbook.new()
var frames: Array = JSON.parse_string(FileAccess.get_file_as_string("res://content/sanctuary_frames.json")).frames
var migration_source := ""
# Source schema of migration_source; selects the immutable .vN-original backup.
var migration_version := 0
# What this store last put in place itself, already checked. While the file is
# still exactly this, it need not be judged again before being copied to .bak.
var placed := PackedByteArray()

const MAX_NAME := 40
const MAX_NOTES := 280
# Optional identity details on a Keeper (schema v5): a short title shown under
# the name, and pronouns. Each is one line; empty ones are not stored.
const IDENTITY_LIMITS := {"title": 40, "pronouns": 24}
const MAX_NOTE_LINES := 12
const MAX_KEEPERS := 64

func _init(c: MoonCatalog, path: String = "user://moonburrow.json") -> void:
	catalog = c
	base_path = path

func valid(data: Variant) -> bool:
	return valid_version(data, MoonState.VERSION)

# Validate a document under the exact rules of one schema version. Older
# sources are only ever read, migrated in memory and backed up byte-for-byte.
func valid_version(data: Variant, version: int) -> bool:
	if not valid_base(data, version): return false
	if version >= 4 and not wandering.valid_record(data.get("wander")): return false
	# The journal record is additive within v4; the earliest v4 builds lack it.
	if version >= 4 and data.has("journal") and not journal.valid_record(data.journal): return false
	if version >= 4 and data.has("atmosphere") and not sanctuary.valid_choice(data.atmosphere): return false
	# Kept room arrangements: additive and optional, like the light itself.
	if data.has("arrangements") and (version < 4 or not sanctuary.valid_arrangements(data.arrangements, catalog, data.owned_decor, frames.map(func(frame: Dictionary) -> String: return str(frame.id)), keeper_ids_of(data))): return false
	# Schema v5: Familiar Tales progress, required (migration adds it).
	if version >= 5 and not tales.valid_record(data.get("tales"), func(appearance: Variant) -> bool: return keepers.valid_appearance(appearance, unlocked_of(data))): return false
	if version < 5 and data.has("tales"): return false
	return version == 1 or valid_atelier(data.get("atelier"), version, data.get("familiars", []))

func valid_source(data: Variant) -> bool:
	for version in range(MoonState.VERSION, 0, -1):
		if valid_version(data, version): return true
	return false

func frame_entry(id: Variant) -> Dictionary:
	for frame in frames:
		if frame.id == id: return frame
	return {}

func valid_name(text: Variant) -> bool:
	return text is String and text.length() <= MAX_NAME and not text.contains("\n") and not text.contains("\r")

func valid_notes(text: Variant) -> bool:
	return text is String and text.length() <= MAX_NOTES and not text.contains("\r") and text.count("\n") < MAX_NOTE_LINES

# The Atelier parts this document has unlocked ([] if it has none or is malformed;
# the Atelier's own validation refuses a malformed list separately).
static func unlocked_of(data: Variant) -> Array:
	var atelier_value: Variant = data.get("atelier") if data is Dictionary else null
	var unlocked: Variant = atelier_value.get("unlocked") if atelier_value is Dictionary else null
	return unlocked if unlocked is Array else []

# Every saved Keeper's id ([] if there are none or the Atelier is malformed).
static func keeper_ids_of(data: Variant) -> Array:
	var atelier_value: Variant = data.get("atelier") if data is Dictionary else null
	var records: Variant = atelier_value.get("keeper_designs") if atelier_value is Dictionary else null
	if not records is Array: return []
	return records.filter(func(record: Variant) -> bool: return record is Dictionary).map(func(record: Dictionary) -> Variant: return record.get("id"))

func valid_record_id(id: Variant) -> bool:
	return id is String and id.length() == 32 and id.is_valid_hex_number(false)

func valid_identity(identity: Variant) -> bool:
	if not identity is Dictionary or identity.is_empty(): return false
	for key in identity:
		if not IDENTITY_LIMITS.has(key): return false
		var text: Variant = identity[key]
		if not text is String or text.is_empty() or text != text.strip_edges(): return false
		if text.length() > int(IDENTITY_LIMITS[key]) or text.contains("\n") or text.contains("\r"): return false
	return true

func valid_keeper(record: Variant, entitlements: Array, version: int = MoonState.VERSION) -> bool:
	if not record is Dictionary or not valid_record_id(record.get("id")): return false
	# Makeup arrived with schema v5; an older document never carries it.
	if version < 5 and record.get("appearance") is Dictionary and record.appearance.has("cosmetics"): return false
	if not valid_name(record.get("name")) or not valid_notes(record.get("notes")): return false
	# Identity details arrived with schema v5 too, and are optional.
	if record.has("identity") and (version < 5 or not valid_identity(record.identity)): return false
	if not whole(record.get("revision")) or record.revision < 1: return false
	return keepers.valid_appearance(record.get("appearance"), entitlements)

func valid_base(data: Variant, version: int) -> bool:
	if not data is Dictionary:
		return false
	if not whole(data.get("version")) or int(data.version) != version:
		return false
	var defaults := MoonState.new().value
	for key in defaults:
		# Records added by later schemas are validated by their own rules.
		if key in ["atelier", "wander", "journal", "atmosphere", "tales"]: continue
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

func valid_atelier(value: Variant, version: int = MoonState.VERSION, familiars: Array = []) -> bool:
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
	if version < 3: return true
	# Keeper portraits are a separate library: never reinterpret animal designs.
	if not value.get("keeper_designs") is Array or value.keeper_designs.size() > MAX_KEEPERS: return false
	var keeper_ids: Array = []
	for record in value.keeper_designs:
		if not valid_keeper(record, unlocked, version) or record.id in keeper_ids: return false
		keeper_ids.append(record.id)
	if not value.get("portrait_displays") is Dictionary or value.portrait_displays.size() > frames.size(): return false
	for frame in value.portrait_displays:
		if frame_entry(frame).is_empty() or not value.portrait_displays[frame] is String or value.portrait_displays[frame] not in keeper_ids: return false
	if version < 4: return true
	# Each Keeper may have one companion familiar who already lives here.
	# Absent in the earliest v4 documents; migration adds an empty record.
	if value.has("keeper_outfits") and not wardrobe.valid_outfits(value.keeper_outfits, unlocked): return false
	# Sketchbook pages and each Keeper's other looks: additive, optional, v5.
	if value.has("keeper_pages") and (version < 5 or not sketchbook.valid_pages(value.keeper_pages, keeper_ids)): return false
	if value.has("keeper_looks") and (version < 5 or not sketchbook.valid_looks(value.keeper_looks, keeper_ids, func(appearance: Variant) -> bool: return keepers.valid_appearance(appearance, unlocked))): return false
	var links: Variant = value.get("keeper_companions", {})
	if not links is Dictionary: return false
	for keeper_id in links:
		var familiar = links[keeper_id]
		if keeper_id not in keeper_ids or not familiar is String or catalog.find_entry("familiars", familiar).is_empty() or familiar not in familiars: return false
	return true

# Pure in-memory transform from any validated source version. Direct v1->v4
# writes no intermediate schema; every legacy and animal field is retained.
func migrated(data: Dictionary) -> Dictionary:
	var candidate := data.duplicate(true)
	# A current-version document is returned as read (JSON numbers stay floats),
	# apart from the companion record that the first v4 builds did not write.
	if int(candidate.version) == MoonState.VERSION:
		if not candidate.atelier.has("keeper_companions"): candidate.atelier["keeper_companions"] = {}
		if not candidate.atelier.has("keeper_outfits"): candidate.atelier["keeper_outfits"] = []
		if not candidate.has("journal"): candidate["journal"] = MoonJournal.empty_record()
		if not candidate.has("atmosphere"): candidate["atmosphere"] = MoonSanctuary.shared_data().default
		if not candidate.has("tales"): candidate["tales"] = MoonTales.empty_record()
		return candidate
	var defaults: Dictionary = MoonState.new().value.atelier
	if int(candidate.version) == 1:
		candidate["atelier"] = defaults.duplicate(true)
	for key in ["keeper_designs", "portrait_displays", "keeper_companions", "keeper_outfits"]:
		if not candidate.atelier.has(key): candidate.atelier[key] = defaults[key].duplicate(true)
	if not candidate.has("wander"): candidate["wander"] = MoonWandering.empty_record()
	if not candidate.has("journal"): candidate["journal"] = MoonJournal.empty_record()
	if not candidate.has("atmosphere"): candidate["atmosphere"] = MoonSanctuary.shared_data().default
	# v5: no tale has been begun in any older save.
	candidate["tales"] = MoonTales.empty_record()
	candidate.version = MoonState.VERSION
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
	if not FileAccess.file_exists(base_path) and not FileAccess.file_exists(base_path + ".bak") and not FileAccess.file_exists(base_path + ".tmp"):
		return state
	var data = read_file(base_path)
	if data is Dictionary and whole(data.get("version", 0)) and data.get("version", 0) > MoonState.VERSION:
		writable = false
		notice = "This save belongs to a newer Moonburrow. Update the game to protect your progress. Saving is paused."
		return state
	if valid_source(data):
		migration_version = int(data.version)
		migration_source = base_path if migration_version < MoonState.VERSION else ""
		state.value = migrated(data)
		add_audio_defaults(state)
		return state
	# A finished .tmp beside a missing or damaged save is a save that was
	# stopped just before it took its place: newer than the copy in .bak.
	# Only ever read in this version; what it replaces keeps its own copy.
	data = read_file(base_path + ".tmp")
	if valid(data):
		state.value = migrated(data)
		add_audio_defaults(state)
		if FileAccess.file_exists(base_path):
			preserve_file(base_path)
			notice = "Your last safe save was recovered. The damaged file has been preserved."
		return state
	# The very first save, stopped before it was whole: nothing is lost.
	if not FileAccess.file_exists(base_path) and not FileAccess.file_exists(base_path + ".bak"):
		return state
	data = read_file(base_path + ".bak")
	if valid_source(data):
		migration_version = int(data.version)
		migration_source = base_path + ".bak" if migration_version < MoonState.VERSION else ""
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

func known_good() -> bool:
	if not placed.is_empty() and FileAccess.get_file_as_bytes(base_path) == placed: return true
	return valid_source(read_file(base_path))

func save(state: MoonState) -> bool:
	unsaved = not write(state)
	return not unsaved

func write(state: MoonState) -> bool:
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
	# Preserve exact source-version bytes independently of rolling backups
	# before any replace (.v1-original, .v2-original, ...).
	if not migration_source.is_empty():
		var original := base_path + ".v%d-original" % migration_version
		if not valid_version(read_file(migration_source), migration_version): return false
		if FileAccess.file_exists(original):
			if FileAccess.get_file_as_bytes(original) != FileAccess.get_file_as_bytes(migration_source): return false
		elif DirAccess.copy_absolute(migration_source, original) != OK: return false
		if FileAccess.get_file_as_bytes(original) != FileAccess.get_file_as_bytes(migration_source): return false
	if FileAccess.file_exists(base_path) and known_good():
		if DirAccess.copy_absolute(base_path, base_path + ".bak") != OK:
			return false
	var written := FileAccess.get_file_as_bytes(pending)
	if DirAccess.rename_absolute(pending, base_path) != OK: return false
	placed = written
	migration_source = ""
	return true
