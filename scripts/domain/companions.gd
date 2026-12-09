class_name MoonCompanions
extends RefCounted

# Familiars as inhabitants: authored favourites, contextual lines and
# discoverable notes. Nothing decays and nothing is owed: a familiar who never
# gets their favourite thing is simply a little wistful, never unhappy.

static var shared: Dictionary = {}
var data: Dictionary = shared_data()
var state: MoonState
var catalog: MoonCatalog
# Per-session conversation position, so taps cycle through lines in order
# rather than repeating at random. Not saved: nothing is tracked or owed.
var turns := {}

static func shared_data() -> Dictionary:
	if shared.is_empty():
		shared = JSON.parse_string(FileAccess.get_file_as_string("res://content/companions.json"))
	return shared

func _init(s: MoonState = null, c: MoonCatalog = null) -> void:
	state = s
	catalog = c

func profile(id: String) -> Dictionary:
	return data.familiars.get(id, {})

func matches(favorite: Dictionary, decor: Dictionary) -> bool:
	if favorite.has("collection"): return decor.collection == favorite.collection
	if favorite.has("category"): return decor.category == favorite.category
	return decor.id == favorite.get("decor", "")

# True while something they love is placed in the burrow.
func content(id: String) -> bool:
	var favorite: Dictionary = profile(id).get("favorite", {})
	for slot in state.value.placements:
		if matches(favorite, catalog.find_entry("decorations", state.value.placements[slot])): return true
	return false

func companion_of(id: String) -> Dictionary:
	var links: Dictionary = state.value.atelier.get("keeper_companions", {})
	for keeper_id in links:
		if links[keeper_id] == id:
			for record in state.value.atelier.keeper_designs:
				if record.id == keeper_id: return record
	return {}

func note_known(id: String) -> bool:
	return profile(id).get("note", "") in state.value.wander.notes

# The next thing this familiar says. The first time they are tapped while
# their favourite is placed, they reveal their note (saved by the caller).
func speak(id: String) -> Dictionary:
	var entry := profile(id)
	if entry.is_empty(): return {"text": "", "note": ""}
	if content(id) and not note_known(id):
		return {"text": entry.loves, "note": entry.note}
	var lines: Array = entry.idle.duplicate()
	lines.append(entry.loves if content(id) else entry.hint)
	var keeper := companion_of(id)
	if not keeper.is_empty(): lines.append(str(entry.companion).format({"keeper": keeper.name}))
	var turn := int(turns.get(id, 0))
	turns[id] = turn + 1
	return {"text": lines[turn % lines.size()], "note": ""}

func validate(cat: MoonCatalog, wandering: MoonWandering) -> PackedStringArray:
	var errors := PackedStringArray()
	var collections: Array = []
	var categories: Array = []
	for decor in cat.section("decorations"):
		if decor.collection not in collections: collections.append(decor.collection)
		if decor.category not in categories: categories.append(decor.category)
	for familiar in cat.section("familiars"):
		var entry := profile(familiar.id)
		if entry.is_empty():
			errors.append("Familiar without companionship: " + familiar.id)
			continue
		var favorite: Dictionary = entry.favorite
		if favorite.has("collection") and favorite.collection not in collections: errors.append("Unknown favourite collection: " + familiar.id)
		if favorite.has("category") and favorite.category not in categories: errors.append("Unknown favourite category: " + familiar.id)
		if favorite.has("decor") and cat.find_entry("decorations", favorite.decor).is_empty(): errors.append("Unknown favourite decor: " + familiar.id)
		if favorite.size() != 1: errors.append("Favourite must name one collection, category or decor: " + familiar.id)
		var note := wandering.note(entry.note)
		if note.is_empty() or note.familiar != familiar.id: errors.append("Favourite note missing or not theirs: " + familiar.id)
		if wandering.location(entry.place).is_empty(): errors.append("Unknown favourite place: " + familiar.id)
		for key in ["idle", "loves", "hint", "companion", "favorite_label"]:
			if not entry.has(key): errors.append("Missing %s line: %s" % [key, familiar.id])
		if not str(entry.get("companion", "")).contains("{keeper}"): errors.append("Companion line must name the Keeper: " + familiar.id)
	for id in data.familiars:
		if cat.find_entry("familiars", id).is_empty(): errors.append("Companionship for unknown familiar: " + id)
	return errors
