class_name MoonWandering
extends RefCounted

# Wanderings: authored places around the island. Each place has points of
# interest that are investigated once, for free, at the player's pace. A find
# can give pantry ingredients, a little Moon Dust, a Keeper colour, a familiar
# note, or open another place. No timers, energy or repeat obligations.

static var shared: Dictionary = {}
var data: Dictionary = shared_data()
var state: MoonState
var catalog: MoonCatalog

static func shared_data() -> Dictionary:
	if shared.is_empty():
		shared = JSON.parse_string(FileAccess.get_file_as_string("res://content/wanderings.json"))
	return shared

func _init(s: MoonState = null, c: MoonCatalog = null) -> void:
	state = s
	catalog = c

static func empty_record() -> Dictionary:
	return {"found": [], "opened": [], "palettes": [], "notes": []}

func location(id: String) -> Dictionary:
	for item in data.locations:
		if item.id == id: return item
	return {}

func point(id: String) -> Dictionary:
	for item in data.locations:
		for entry in item.points:
			if entry.id == id: return entry
	return {}

func location_of(point_id: String) -> Dictionary:
	for item in data.locations:
		for entry in item.points:
			if entry.id == point_id: return item
	return {}

func note(id: String) -> Dictionary:
	for item in data.notes:
		if item.id == id: return item
	return {}

func record() -> Dictionary:
	return state.value.wander

func open(location_id: String) -> bool:
	var place := location(location_id)
	if place.is_empty(): return false
	return state.value.familiars.size() >= int(place.unlock_familiars) or location_id in record().opened

func unlock_hint(location_id: String) -> String:
	var place := location(location_id)
	var remaining: int = int(place.unlock_familiars) - state.value.familiars.size()
	for other in data.locations:
		for entry in other.points:
			if entry.get("reward", {}).get("opens", "") == location_id and open(other.id):
				return "Welcome %d more %s, or look for a sign of the way in %s." % [remaining, "friend" if remaining == 1 else "friends", other.name]
	return "Welcome %d more %s to find the way." % [remaining, "friend" if remaining == 1 else "friends"]

# A point can be seen once its place is open, its preceding point is found,
# and the familiar it concerns lives in the burrow.
func visible(point_id: String) -> bool:
	var entry := point(point_id)
	if entry.is_empty() or not open(location_of(point_id).id): return false
	# A find stays where it was found, whatever the light is now.
	if found(point_id): return true
	for before in requirements(entry):
		if before not in record().found: return false
	if entry.has("after_familiar") and entry.after_familiar not in state.value.familiars: return false
	# A secret may also wait for a particular light in the burrow.
	if entry.has("after_light") and state.value.get("atmosphere", "") != entry.after_light: return false
	# A place's finale waits until everything else there (but its optional
	# secret) has been found.
	if entry.get("finale", false):
		for other in location_of(point_id).points:
			if other.id != point_id and not other.get("secret", false) and other.id not in record().found: return false
	return true

# The finds that must come first: one id, or several (all of them).
func requirements(entry: Dictionary) -> Array:
	var before: Variant = entry.get("after", [])
	return [before] if before is String else before

# The clue for this place's secret while it is still hidden, so a secret can
# always be worked out from the world rather than stumbled on.
func secret_hint(location_id: String) -> String:
	for entry in location(location_id).points:
		if entry.get("secret", false) and not found(entry.id) and not visible(entry.id): return str(entry.get("hint", ""))
	return ""

# The island's story: one page per place, found as each place's finale.
func story_pages() -> Array:
	var pages: Array = []
	for place in data.locations:
		for entry in place.points:
			if entry.get("finale", false) and found(entry.id): pages.append(entry)
	return pages

func story_total() -> int:
	var total := 0
	for place in data.locations:
		for entry in place.points:
			if entry.get("finale", false): total += 1
	return total

func found(point_id: String) -> bool:
	return point_id in record().found

func visible_points(location_id: String) -> Array:
	return location(location_id).points.filter(func(entry: Dictionary) -> bool: return visible(entry.id))

func progress(location_id: String) -> Vector2i:
	var points: Array = location(location_id).points
	return Vector2i(points.filter(func(entry: Dictionary) -> bool: return found(entry.id)).size(), points.size())

func visitors(location_id: String) -> Array:
	return location(location_id).get("visitors", []).filter(func(entry: Dictionary) -> bool: return entry.familiar in state.value.familiars)

func investigate(point_id: String) -> Dictionary:
	if not visible(point_id): return {"ok": false, "message": "That path is not open yet."}
	if found(point_id): return {"ok": false, "message": "You remember this place fondly."}
	var entry := point(point_id)
	var reward: Dictionary = entry.get("reward", {})
	var lines := PackedStringArray()
	var wander := record()
	wander.found.append(point_id)
	if entry.get("finale", false): lines.append("A page of the island's story · %d of %d found" % [story_pages().size(), story_total()])
	for id in reward.get("ingredients", {}):
		var amount := int(reward.ingredients[id])
		state.value.inventory[id] = int(state.value.inventory.get(id, 0)) + amount
		lines.append("%s ×%d to your pantry" % [catalog.ingredient(id).name, amount])
	if int(reward.get("dust", 0)) > 0:
		state.value.dust += int(reward.dust)
		lines.append("+%d Moon Dust" % int(reward.dust))
	var palette: String = reward.get("palette", "")
	if palette != "" and palette not in wander.palettes:
		wander.palettes.append(palette)
		lines.append("A new colour for your Keepers: " + data.palettes[palette].name)
	var note_id: String = reward.get("note", "")
	if note_id != "" and note_id not in wander.notes:
		wander.notes.append(note_id)
		lines.append("Something new about %s, in the Grimoire" % catalog.find_entry("familiars", note(note_id).familiar).name)
	var opens: String = reward.get("opens", "")
	if opens != "" and opens not in wander.opened:
		var was_open := open(opens)
		wander.opened.append(opens)
		if not was_open: lines.append("A new path: " + location(opens).name)
	return {"ok": true, "message": entry.name + " · " + (" · ".join(lines) if not lines.is_empty() else "a quiet memory"), "point": point_id, "rewards": lines, "cue": "craft"}

# Content rules for every place, point and reward (run by tests and at load).
func validate(cat: MoonCatalog) -> PackedStringArray:
	var errors := PackedStringArray()
	var ids: Array = []
	var location_ids: Array = data.locations.map(func(item: Dictionary) -> String: return item.id)
	for item in data.locations:
		for key in ["art", "small"]:
			if not ResourceLoader.exists(str(item.get(key, ""))): errors.append("Missing location art: " + item.id)
		for visitor in item.get("visitors", []):
			if cat.find_entry("familiars", visitor.familiar).is_empty(): errors.append("Unknown visitor: " + item.id)
			# A visitor (104 px) must never cover a glimmer (88 px): on the phone
			# the visitor would take the tap. Keep their centres well apart.
			for entry in item.points:
				if Vector2(visitor.at[0], visitor.at[1]).distance_to(Vector2(entry.at[0], entry.at[1])) < 100.0: errors.append("Visitor covers a glimmer: %s/%s" % [visitor.familiar, entry.id])
		for entry in item.points:
			if entry.id in ids: errors.append("Duplicate point: " + entry.id)
			if entry.get("finale", false) and (entry.has("after") or entry.has("after_familiar") or item.points.filter(func(other: Dictionary) -> bool: return other.get("finale", false)).size() != 1): errors.append("A place has exactly one plain finale: " + entry.id)
			ids.append(entry.id)
			if not ResourceLoader.exists(entry.icon): errors.append("Missing point icon: " + entry.id)
			var reward: Dictionary = entry.get("reward", {})
			if reward.is_empty(): errors.append("Point without a find: " + entry.id)
			for ingredient in reward.get("ingredients", {}):
				if cat.ingredient(ingredient).is_empty(): errors.append("Unknown ingredient reward: " + entry.id)
			if reward.has("palette") and not data.palettes.has(reward.palette): errors.append("Unknown palette reward: " + entry.id)
			if reward.has("note") and note(reward.note).is_empty(): errors.append("Unknown note reward: " + entry.id)
			if reward.has("opens") and reward.opens not in location_ids: errors.append("Unknown opened place: " + entry.id)
			if entry.has("after_familiar") and cat.find_entry("familiars", entry.after_familiar).is_empty(): errors.append("Unknown familiar gate: " + entry.id)
			if entry.get("secret", false):
				if str(entry.get("hint", "")).is_empty(): errors.append("A secret needs a clue: " + entry.id)
				if entry.get("finale", false): errors.append("A finale cannot be a secret: " + entry.id)
				if item.points.filter(func(other: Dictionary) -> bool: return other.get("secret", false)).size() != 1: errors.append("A place has at most one secret: " + entry.id)
			if entry.has("after_light"):
				if not entry.get("secret", false): errors.append("Only secrets wait for a light: " + entry.id)
				if MoonSanctuary.new(MoonState.new()).atmosphere(str(entry.after_light)).has("project"): errors.append("A secret's light must be free to choose: " + entry.id)
				if MoonSanctuary.new(MoonState.new()).atmosphere(str(entry.after_light)).is_empty(): errors.append("Unknown light: " + entry.id)
			for other in item.points:
				if other.id != entry.id and Vector2(entry.at[0], entry.at[1]).distance_to(Vector2(other.at[0], other.at[1])) < 80.0: errors.append("Glimmers overlap: %s/%s" % [entry.id, other.id])
	for item in data.locations:
		for entry in item.points:
			for before in requirements(entry):
				# Only secrets may refer to finds in other places.
				if before not in ids or (location_of(before).id != item.id and not entry.get("secret", false)): errors.append("Bad sequence: " + entry.id)
	for item in data.notes:
		if cat.find_entry("familiars", item.familiar).is_empty(): errors.append("Note for unknown familiar: " + item.id)
	for id in data.palettes:
		var rgba: Array = data.palettes[id].rgba
		if rgba.size() != 4 or float(rgba[3]) != 1.0: errors.append("Bad palette: " + id)
	return errors

# Save validation for the v4 "wander" record.
func valid_record(value: Variant) -> bool:
	if not value is Dictionary or value.size() != 4: return false
	var points: Array = []
	for item in data.locations:
		for entry in item.points: points.append(entry.id)
	var rules := {
		"found": func(id: String) -> bool: return id in points,
		"opened": func(id: String) -> bool: return not location(id).is_empty(),
		"palettes": func(id: String) -> bool: return data.palettes.has(id),
		"notes": func(id: String) -> bool: return not note(id).is_empty()}
	for key in rules:
		if not value.get(key) is Array: return false
		var seen: Array = []
		for id in value[key]:
			if not id is String or id in seen or not rules[key].call(id): return false
			seen.append(id)
	return true
