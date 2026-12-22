class_name MoonJournal
extends RefCounted

# The Moon Journal: optional creative projects. Each lists a few ideas and is
# ready once enough of them (any of them) are true at the same time. Ideas are
# read from the live sanctuary, never graded, and several projects can be in
# progress at once. Finishing one keeps its reward forever, even if the room
# is later rearranged.

static var shared: Dictionary = {}
var data: Dictionary = shared_data()
var state: MoonState
var catalog: MoonCatalog
var companions: MoonCompanions

const KINDS := ["placed", "keepers", "hung", "companions", "finds", "keeper_color", "designs", "guests", "content", "notes", "friends", "projects",
	# Aspirations: longer-term, still any-two-of-several, never one exact look.
	"light", "wearing", "story", "secrets", "looks", "collection_complete", "outfits", "treats", "explored", "lights", "placed_collections"]

static func shared_data() -> Dictionary:
	if shared.is_empty():
		shared = JSON.parse_string(FileAccess.get_file_as_string("res://content/projects.json"))
	return shared

static func empty_record() -> Dictionary:
	return {"done": []}

func _init(s: MoonState = null, c: MoonCatalog = null, bonds: MoonCompanions = null) -> void:
	state = s
	catalog = c
	companions = bonds

func project(id: String) -> Dictionary:
	for item in data.projects:
		if item.id == id: return item
	return {}

func record() -> Dictionary:
	if not state.value.has("journal"): state.value["journal"] = empty_record()
	return state.value.journal

func done(id: String) -> bool:
	return id in record().done

# Projects appear as friends arrive, so the journal never opens as a wall.
func visible(item: Dictionary) -> bool:
	return done(item.id) or state.value.familiars.size() >= int(item.get("friends", 0))

func visible_projects() -> Array:
	return data.projects.filter(visible)

# Colour families are broad on purpose: "a Keeper wearing violet" accepts any
# violet-ish hair, eye, clothing or accessory colour.
static func family_of(color: Color) -> PackedStringArray:
	var found := PackedStringArray()
	var h := color.h
	if color.v < 0.32 and color.s < 0.75: found.append("ink")
	if color.v > 0.78 and color.s < 0.22: found.append("pale")
	if color.s >= 0.18 and color.v >= 0.2:
		if h >= 0.70 and h < 0.93: found.append("violet")
		elif h >= 0.45 and h < 0.70: found.append("blue")
		elif h >= 0.18 and h < 0.45: found.append("green")
		elif h >= 0.06 and h < 0.18: found.append("gold")
		else: found.append("rose")
	return found

func keeper_wears(family: String) -> bool:
	for keeper in state.value.atelier.keeper_designs:
		var colors: Dictionary = keeper.appearance.get("colors", {})
		for channel in colors:
			# Skin is never a costume choice; every other colour counts.
			if channel == "skin": continue
			var rgba: Array = colors[channel]
			if family in family_of(Color(rgba[0], rgba[1], rgba[2], rgba[3])): return true
	return false

func placed_count(idea: Dictionary) -> int:
	var total := 0
	for slot in state.value.placements:
		var decor := catalog.find_entry("decorations", state.value.placements[slot])
		if idea.has("category") and decor.category != idea.category: continue
		if idea.has("collection") and decor.collection != idea.collection: continue
		total += 1
	return total

func finds_count(location: String) -> int:
	var total := 0
	for place in MoonWandering.shared_data().locations:
		if not location.is_empty() and place.id != location: continue
		for entry in place.points:
			if entry.id in state.value.wander.found: total += 1
	return total

func met(idea: Dictionary) -> bool:
	var count := int(idea.get("count", 1))
	var atelier: Dictionary = state.value.atelier
	match str(idea.kind):
		"placed": return placed_count(idea) >= count
		"keepers": return atelier.keeper_designs.size() >= count
		"hung": return atelier.portrait_displays.size() >= count
		"companions": return atelier.get("keeper_companions", {}).size() >= count
		"finds": return finds_count(idea.get("location", "")) >= count
		"keeper_color": return keeper_wears(idea.family)
		"designs": return atelier.designs.size() >= count
		"guests": return atelier.displays.size() >= count
		"content": return state.value.familiars.filter(func(id: String) -> bool: return companions.content(id)).size() >= count
		"notes": return state.value.wander.notes.size() >= count
		"friends": return state.value.familiars.size() >= count
		"projects": return record().done.size() >= count
		"light": return state.value.get("atmosphere", MoonSanctuary.shared_data().default) in idea.lights
		"wearing": return worn_collections(idea.get("collection", "")).size() >= count
		"story", "secrets": return special_finds("finale" if idea.kind == "story" else "secret") >= count
		"looks": return wardrobe().data.looks.filter(func(item: Dictionary) -> bool: return wardrobe().available(item)).size() >= count
		"collection_complete": return wardrobe().data.collections.filter(func(group: Dictionary) -> bool: return wardrobe().progress(group.id).x == wardrobe().progress(group.id).y).size() >= count
		"outfits": return atelier.get("keeper_outfits", []).size() >= count
		"treats": return catalog.section("familiars").filter(func(familiar: Dictionary) -> bool: return companions.treat_known(familiar.id)).size() >= count
		"explored": return MoonWandering.shared_data().locations.filter(func(place: Dictionary) -> bool: return companions.place_explored(place.id)).size() >= count
		"lights": return MoonSanctuary.shared_data().atmospheres.filter(func(item: Dictionary) -> bool: return MoonSanctuary.new(state).available(item.id)).size() >= count
		"placed_collections": return placed_collections().size() >= count
	return false

var _wardrobe: MoonWardrobe
func wardrobe() -> MoonWardrobe:
	if _wardrobe == null: _wardrobe = MoonWardrobe.new(state, catalog)
	return _wardrobe

# Collections whose looks a saved Keeper is wearing: every piece of a look
# in place, whatever colours the player chose for it.
func worn_collections(only: String = "") -> Array:
	var found: Array = []
	for keeper in state.value.atelier.keeper_designs:
		var parts: Dictionary = keeper.appearance.get("parts", {})
		for item in wardrobe().data.looks:
			if not only.is_empty() and item.collection != only: continue
			if item.collection in found: continue
			var pieces: Dictionary = item.get("parts", {})
			if pieces.is_empty(): continue
			if pieces.keys().all(func(slot: String) -> bool: return parts.get(slot, "") == pieces[slot]): found.append(item.collection)
	return found

func special_finds(flag: String) -> int:
	var total := 0
	for place in MoonWandering.shared_data().locations:
		for entry in place.points:
			if entry.get(flag, false) and entry.id in state.value.wander.found: total += 1
	return total

func placed_collections() -> Array:
	var found: Array = []
	for slot in state.value.placements:
		var decor := catalog.find_entry("decorations", state.value.placements[slot])
		if not decor.is_empty() and decor.collection not in found: found.append(decor.collection)
	return found

func progress(item: Dictionary) -> Dictionary:
	var hits := 0
	for idea in item.ideas:
		if met(idea): hits += 1
	return {"met": hits, "need": int(item.need), "ready": not done(item.id) and hits >= int(item.need)}

func ready_count() -> int:
	return visible_projects().filter(func(item: Dictionary) -> bool: return progress(item).ready).size()

# Applies the reward once. The caller saves.
func finish(id: String) -> Dictionary:
	var item := project(id)
	if item.is_empty() or not visible(item): return {"ok": false, "message": "That page of the journal is still blank."}
	if done(id): return {"ok": false, "message": "You finished this one already. It is yours to keep."}
	if not progress(item).ready: return {"ok": false, "message": "Not quite yet. Any %d of these ideas will do, in any way you like." % int(item.need)}
	record().done.append(id)
	var gained := PackedStringArray()
	var palette: String = item.reward.get("palette", "")
	if not palette.is_empty() and palette not in state.value.wander.palettes:
		state.value.wander.palettes.append(palette)
		gained.append("A new Keeper colour: " + MoonWandering.shared_data().palettes[palette].name)
	var light := MoonSanctuary.atmosphere_for(id)
	if not light.is_empty(): gained.append("A new atmosphere for the burrow: " + str(light.name))
	return {"ok": true, "message": item.name + " — finished.", "text": done_text(item), "rewards": gained}

# A finished project's words. One that speaks of a friend who has not come
# home yet says only its `away` words (the same line without that friend, or
# nothing), so nobody is met in the Journal before they arrive.
func done_text(item: Dictionary) -> String:
	var away: Dictionary = item.get("away", {})
	if not away.is_empty() and str(away.familiar) not in state.value.familiars: return str(away.text)
	return str(item.done_text)

func validate(cat: MoonCatalog, wandering: MoonWandering) -> PackedStringArray:
	var errors := PackedStringArray()
	var ids: Array = []
	var place_ids: Array = wandering.data.locations.map(func(place: Dictionary) -> String: return place.id)
	var collections: Array = []
	var categories: Array = []
	for decor in cat.section("decorations"):
		if decor.collection not in collections: collections.append(decor.collection)
		if decor.category not in categories: categories.append(decor.category)
	for item in data.projects:
		if item.id in ids: errors.append("Duplicate project: " + item.id)
		ids.append(item.id)
		if not ResourceLoader.exists(item.icon): errors.append("Missing project icon: " + item.id)
		if item.has("away") and (not item.away is Dictionary or cat.find_entry("familiars", str(item.away.get("familiar", ""))).is_empty() or not item.away.get("text") is String or not (str(item.away.text).is_empty() or str(item.done_text).contains(str(item.away.text)))):
			errors.append("Project %s: away names a familiar and the part of done_text said while they are not home" % item.id)
		if int(item.need) < 1 or int(item.need) > item.ideas.size(): errors.append("Need must be between 1 and the number of ideas: " + item.id)
		var palette: String = item.get("reward", {}).get("palette", "")
		if palette.is_empty() or not wandering.data.palettes.has(palette): errors.append("Project without a known colour reward: " + item.id)
		for idea in item.ideas:
			if idea.kind not in KINDS: errors.append("Unknown idea kind: " + item.id)
			if idea.has("collection") and idea.kind != "wearing" and idea.collection not in collections: errors.append("Unknown collection: " + item.id)
			if idea.has("category") and idea.category not in categories: errors.append("Unknown category: " + item.id)
			if idea.has("location") and idea.location not in place_ids: errors.append("Unknown place: " + item.id)
			if idea.kind == "keeper_color" and not data.families.has(idea.get("family", "")): errors.append("Unknown colour family: " + item.id)
			if idea.kind == "light":
				for light in idea.get("lights", []):
					if MoonSanctuary.new(MoonState.new()).atmosphere(light).is_empty(): errors.append("Unknown light: " + item.id)
			if idea.kind == "wearing" and idea.has("collection") and wardrobe().collection(idea.collection).is_empty(): errors.append("Unknown wardrobe collection: " + item.id)
	# A palette is earned in exactly one way: a find or a project.
	var sources: Array = []
	for place in wandering.data.locations:
		for entry in place.points:
			if entry.get("reward", {}).has("palette"): sources.append(entry.reward.palette)
	for item in data.projects: sources.append(item.get("reward", {}).get("palette", ""))
	for item in MoonTales.shared_data().tales: sources.append(str(item.get("reward", {}).get("palette", "")))
	for id in wandering.data.palettes:
		if sources.count(id) != 1: errors.append("Palette must have exactly one source: " + id)
	return errors

# Save validation for the v4 "journal" record (absent in early v4 documents).
# The collection the player chose to follow ("" or absent: none). Optional
# and additive within v4, like the journal itself.
func following() -> String:
	return str(record().get("follow", ""))

func follow(collection_id: String) -> void:
	record()["follow"] = collection_id

func valid_record(value: Variant) -> bool:
	if not value is Dictionary or not value.get("done") is Array: return false
	for key in value:
		if key not in ["done", "follow"]: return false
	if value.has("follow"):
		if not value.follow is String: return false
		if not str(value.follow).is_empty() and not MoonWardrobe.shared_data().collections.any(func(item: Dictionary) -> bool: return item.id == value.follow): return false
	var seen: Array = []
	for id in value.done:
		if not id is String or id in seen or project(id).is_empty(): return false
		seen.append(id)
	return true
