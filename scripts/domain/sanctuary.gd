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

# Save validation for the optional v4 "atmosphere" field.
func valid_choice(value: Variant) -> bool:
	return value is String and not atmosphere(value).is_empty()
