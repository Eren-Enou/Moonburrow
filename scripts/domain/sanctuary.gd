class_name MoonSanctuary
extends RefCounted

# Room atmospheres: a light tint and an optional soft glow over the painted
# burrow. A few are free from the start; the rest arrive with finished Moon
# Journal projects and are kept for good. Choosing one is instant and can be
# changed back at any time.

static var shared: Dictionary = {}
var data: Dictionary = shared_data()
var state: MoonState

static func shared_data() -> Dictionary:
	if shared.is_empty():
		shared = JSON.parse_string(FileAccess.get_file_as_string("res://content/sanctuary.json"))
	return shared

static func atmosphere_for(project_id: String) -> Dictionary:
	for item in shared_data().atmospheres:
		if item.get("project", "") == project_id: return item
	return {}

func _init(s: MoonState = null) -> void:
	state = s

func atmosphere(id: String) -> Dictionary:
	for item in data.atmospheres:
		if item.id == id: return item
	return {}

func available(id: String) -> bool:
	var item := atmosphere(id)
	if item.is_empty(): return false
	if item.has("tale"): return state.value.get("tales", {}).get("done", {}).has(item.tale)
	if not item.has("project"): return true
	return item.project in state.value.get("journal", {}).get("done", [])

# The chosen atmosphere, falling back to the default if it is not (yet) kept.
func current() -> Dictionary:
	var chosen: String = state.value.get("atmosphere", data.default)
	return atmosphere(chosen if available(chosen) else data.default)

func choose(id: String) -> Dictionary:
	if not available(id): return {"ok": false, "message": "That light is still waiting in the Moon Journal." if not atmosphere(id).has("tale") else "That light is still waiting at the end of a tale."}
	state.value["atmosphere"] = id
	return {"ok": true, "message": "The burrow settles into " + str(atmosphere(id).name).to_lower() + ".", "cue": "place"}

func validate(journal: MoonJournal) -> PackedStringArray:
	var errors := PackedStringArray()
	var ids: Array = []
	var projects: Array = []
	if atmosphere(data.default).has("project"): errors.append("The default atmosphere must be free")
	for item in data.atmospheres:
		if item.id in ids: errors.append("Duplicate atmosphere: " + item.id)
		ids.append(item.id)
		if not Color.html_is_valid(item.light): errors.append("Bad light: " + item.id)
		if item.has("glow") and (not Color.html_is_valid(item.glow.color) or float(item.glow.alpha) <= 0.0 or float(item.glow.alpha) > 0.3 or item.glow.shape not in ["low", "high"]): errors.append("Bad glow: " + item.id)
		if item.has("tale") and (item.has("project") or MoonTales.find(str(item.tale)).get("reward", {}).get("light", "") != item.id): errors.append("A tale light names its tale, and that tale gives it: " + item.id)
		if item.has("project"):
			if journal.project(item.project).is_empty(): errors.append("Unknown project for atmosphere: " + item.id)
			if item.project in projects: errors.append("A project gives at most one atmosphere: " + item.id)
			projects.append(item.project)
	return errors

# --- Kept arrangements ------------------------------------------------------
# The room as it once was: which treasure in which nook, and the light. An
# optional, additive list in the save. Treasures are never used up by it, and
# using one gives nothing: it only puts things where they were.

const MAX_ARRANGEMENTS := 12

func arrangements() -> Array:
	return state.value.get("arrangements", [])

# The kept light, or the default while that light is not (yet) kept.
func kept_light(item: Dictionary) -> Dictionary:
	return atmosphere(item.atmosphere if available(str(item.atmosphere)) else data.default)

# Which kept arrangement the room is in now, or -1. One that names the very
# portraits on the wall comes first; one kept without any says nothing about
# them, and still fits unless it has to fit `exactly`.
func matching_arrangement(exactly: bool = false) -> int:
	var kept := arrangements()
	var nearly := -1
	for index in kept.size():
		if kept[index].placements != state.value.placements or kept_light(kept[index]).id != current().id: continue
		if kept[index].get("portraits", {}) == hanging(): return index
		if nearly == -1 and not kept[index].has("portraits"): nearly = index
	return -1 if exactly else nearly

# Whose portraits hang where now. An arrangement remembers them too, so a
# room can be kept together with the person it was arranged for.
func hanging() -> Dictionary:
	return state.value.get("atelier", {}).get("portrait_displays", {})

static func tidy_name(text: String) -> String:
	return text.replace("\n", " ").replace("\r", " ").strip_edges().left(MoonSaveStore.MAX_NAME).strip_edges()

func keep_arrangement(title: String) -> Dictionary:
	title = tidy_name(title)
	if title.is_empty(): return {"ok": false, "message": "It needs a name, even a small one."}
	if arrangements().size() >= MAX_ARRANGEMENTS: return {"ok": false, "message": "Let one go to make room for another."}
	if state.value.placements.is_empty(): return {"ok": false, "message": "Put something out first."}
	if matching_arrangement(true) != -1: return {"ok": false, "message": "The room is already kept just like this."}
	if not state.value.has("arrangements"): state.value["arrangements"] = []
	var item := {"name": title, "placements": state.value.placements.duplicate(), "atmosphere": str(current().id)}
	if not hanging().is_empty(): item["portraits"] = hanging().duplicate()
	state.value.arrangements.append(item)
	return {"ok": true, "message": "Kept as “%s”." % title, "cue": "place"}

func rename_arrangement(index: int, title: String) -> Dictionary:
	title = tidy_name(title)
	if index < 0 or index >= arrangements().size(): return {"ok": false, "message": "That arrangement is no longer kept."}
	if title.is_empty(): return {"ok": false, "message": "It needs a name, even a small one."}
	state.value.arrangements[index].name = title
	return {"ok": true, "message": "Now called “%s”." % title}

func remove_arrangement(index: int) -> Dictionary:
	if index < 0 or index >= arrangements().size(): return {"ok": false, "message": "That arrangement is no longer kept."}
	var title := str(state.value.arrangements[index].name)
	state.value.arrangements.remove_at(index)
	if state.value.arrangements.is_empty(): state.value.erase("arrangements")
	return {"ok": true, "message": "“%s” is no longer kept. Nothing in the room has changed." % title}

func use_arrangement(index: int) -> Dictionary:
	if index < 0 or index >= arrangements().size(): return {"ok": false, "message": "That arrangement is no longer kept."}
	var item: Dictionary = arrangements()[index]
	state.value.placements = item.placements.duplicate()
	state.value["atmosphere"] = str(kept_light(item).id)
	# One kept without portraits says nothing about them: the wall stays as it is.
	if item.has("portraits"): state.value.atelier.portrait_displays = item.portraits.duplicate()
	return {"ok": true, "message": "The room settles back into “%s”." % item.name, "cue": "place"}

# A Keeper who has left the sketchbook hangs in no kept room either.
static func forget_keeper(value: Dictionary, keeper_id: String) -> void:
	for item in value.get("arrangements", []):
		for frame in item.get("portraits", {}).keys():
			if item.portraits[frame] == keeper_id: item.portraits.erase(frame)
		if item.get("portraits", {"": ""}).is_empty(): item.erase("portraits")

# Save validation for the optional "arrangements" field. `portraits` may only
# name frames and Keepers that exist.
func valid_arrangements(value: Variant, catalog: MoonCatalog, owned: Array, frames: Array = [], keeper_ids: Array = []) -> bool:
	if not value is Array or value.is_empty() or value.size() > MAX_ARRANGEMENTS: return false
	for item in value:
		if not item is Dictionary or item.size() != (4 if item.has("portraits") else 3): return false
		if item.has("portraits"):
			if not item.portraits is Dictionary or item.portraits.is_empty(): return false
			for frame in item.portraits:
				if frame not in frames or not item.portraits[frame] is String or item.portraits[frame] not in keeper_ids: return false
		if not item.get("name") is String or item.name != tidy_name(item.name) or item.name.is_empty(): return false
		if not valid_choice(item.get("atmosphere")): return false
		if not item.get("placements") is Dictionary or item.placements.is_empty(): return false
		var used: Array = []
		for slot_id in item.placements:
			var slot := catalog.find_entry("slots", str(slot_id))
			var decor_id: Variant = item.placements[slot_id]
			if slot.is_empty() or not decor_id is String or decor_id in used or decor_id not in owned: return false
			if catalog.find_entry("decorations", decor_id).get("category", "") not in slot.categories: return false
			used.append(decor_id)
	return true

# Save validation for the optional v4 "atmosphere" field.
func valid_choice(value: Variant) -> bool:
	return value is String and not atmosphere(value).is_empty()
