class_name MoonWardrobe
extends RefCounted

# Keeper looks and collections. A look is an authored combination of existing
# portrait pieces and colours, applied to the outfit only (and, for some, a
# suggested hair colour), never to a Keeper's face. Looks are earned through
# finds, friends, journal projects or the crafted keepsake; availability is
# read from those records, so nothing new is stored and nothing can be lost.
# Collections group looks, colours, decor and atmospheres by theme.

const MAX_OUTFITS := 12

static var shared: Dictionary = {}
var data: Dictionary = shared_data()
var state: MoonState
var catalog: MoonCatalog
var keepers := MoonKeeperCatalog.new()

static func shared_data() -> Dictionary:
	if shared.is_empty():
		shared = JSON.parse_string(FileAccess.get_file_as_string("res://content/wardrobe.json"))
	return shared

func _init(s: MoonState = null, c: MoonCatalog = null) -> void:
	state = s
	catalog = c

func look(id: String) -> Dictionary:
	for item in data.looks:
		if item.id == id: return item
	return {}

func collection(id: String) -> Dictionary:
	for item in data.collections:
		if item.id == id: return item
	return {}

func looks_in(collection_id: String) -> Array:
	return data.looks.filter(func(item: Dictionary) -> bool: return item.collection == collection_id)

func available(item: Dictionary) -> bool:
	var source: Dictionary = item.source
	if source.get("starter", false): return true
	if source.has("familiar"): return source.familiar in state.value.familiars
	if source.has("find"): return source.find in state.value.wander.found
	if source.has("project"): return source.project in state.value.get("journal", {}).get("done", [])
	if source.has("part"): return keepers.owned(keepers.entry("parts", source.part), state.value.atelier.unlocked)
	if source.has("tale"): return state.value.get("tales", {}).get("done", {}).has(source.tale)
	return false

static func project_name(id: String) -> String:
	for item in MoonJournal.shared_data().projects:
		if item.id == id: return item.name
	return id

static func find_text(point_id: String) -> String:
	for place in MoonWandering.shared_data().locations:
		for entry in place.points:
			if entry.id == point_id: return "Find %s at %s" % [str(entry.name).to_lower(), place.name]
	return "Wander the island"

# How to get something, in plain words. Never a price in anything but Dust.
func source_text(item: Dictionary) -> String:
	var source: Dictionary = item.source
	if source.get("starter", false): return "Yours from the start"
	if source.has("familiar"): return "When %s comes home" % catalog.find_entry("familiars", source.familiar).name
	if source.has("find"): return find_text(source.find)
	if source.has("project"): return "Finish “%s” in the Moon Journal" % project_name(source.project)
	if source.has("part"): return "Craft the %s in the Atelier" % keepers.entry("parts", source.part).name
	if source.has("tale"): return tale_text(source.tale)
	return ""

func tale_text(tale_id: String) -> String:
	var tale := MoonTales.find(tale_id)
	return "Finish the tale “%s” with %s" % [tale.name, catalog.find_entry("familiars", tale.familiar).name]

func palette_source(id: String) -> String:
	for place in MoonWandering.shared_data().locations:
		for entry in place.points:
			if entry.reward.get("palette", "") == id: return find_text(entry.id)
	for item in MoonJournal.shared_data().projects:
		if item.reward.get("palette", "") == id: return "Finish “%s” in the Moon Journal" % item.name
	var tale := MoonTales.source_of("palette", id)
	if not tale.is_empty(): return tale_text(tale.id)
	return ""

func color_value(id: String) -> Array:
	if keepers.data.palettes.has(id): return keepers.data.palettes[id].duplicate()
	return MoonWandering.shared_data().palettes[id].rgba.duplicate()

# The outfit slots are replaced as a set (optional extras not in the look are
# taken off); face, skin, eyes and hair shape are always kept.
func dress(appearance: Dictionary, parts: Dictionary, colors: Dictionary) -> Dictionary:
	var result := appearance.duplicate(true)
	for slot in data.outfit_slots:
		if not keepers.data.slots[slot].required: result.parts.erase(slot)
	for slot in parts:
		var part := keepers.entry("parts", parts[slot])
		if not part.is_empty() and result.base in part.compatible_bases: result.parts[slot] = part.id
	for channel in colors: result.colors[channel] = colors[channel].duplicate()
	return result

func apply(appearance: Dictionary, item: Dictionary, with_hair: bool = true) -> Dictionary:
	var colors := {}
	for channel in item.get("colors", {}): colors[channel] = color_value(item.colors[channel])
	var result := dress(appearance, item.parts, colors)
	if with_hair and item.has("hair"):
		for channel in ["hair_primary", "hair_secondary"]:
			if item.hair.has(channel): result.colors[channel] = color_value(item.hair[channel])
		if item.hair.has("hair_pattern"): result.hair_pattern = item.hair.hair_pattern
	return result

func capture(appearance: Dictionary) -> Dictionary:
	var parts := {}
	var colors := {}
	for slot in data.outfit_slots:
		if appearance.parts.has(slot): parts[slot] = appearance.parts[slot]
	for channel in data.outfit_channels: colors[channel] = appearance.colors[channel].duplicate()
	return {"parts": parts, "colors": colors}

# Everything in a collection, with whether it is already yours and how to get
# it if not.
func members(collection_id: String) -> Array:
	var group := collection(collection_id)
	var result: Array = []
	for item in looks_in(collection_id):
		result.append({"kind": "look", "id": item.id, "name": item.name, "owned": available(item), "how": source_text(item), "go": source_route(item.source)})
	for id in group.palettes:
		result.append({"kind": "colour", "id": id, "name": MoonWandering.shared_data().palettes[id].name, "owned": id in state.value.wander.palettes, "how": palette_source(id), "go": palette_route(id)})
	if not str(group.decor).is_empty():
		for decor in catalog.section("decorations"):
			if decor.collection == group.decor:
				result.append({"kind": "treasure", "id": decor.id, "name": decor.name, "owned": decor.id in state.value.owned_decor, "how": "Keep for %d Moon Dust in Decor" % int(decor.price), "go": {"page": "Decor", "target": decor.id}})
	var sanctuary := MoonSanctuary.new(state)
	for id in group.atmospheres:
		var light := sanctuary.atmosphere(id)
		var how := "Yours from the start"
		var go := {}
		if light.has("project"):
			how = "Finish “%s” in the Moon Journal" % project_name(light.project)
			go = {"page": "Journal", "target": light.project}
		elif light.has("tale"):
			how = tale_text(light.tale)
			go = {"page": "Journal", "tale": light.tale, "target": light.tale}
		result.append({"kind": "light", "id": id, "name": light.name, "owned": sanctuary.available(id), "how": how, "go": go})
	return result

# Where to go for something not yet yours: {page, target}, or {} when there
# is nowhere to go (already yours from the start).
static func find_location(point_id: String) -> String:
	for place in MoonWandering.shared_data().locations:
		for entry in place.points:
			if entry.id == point_id: return place.id
	return ""

func source_route(source: Dictionary) -> Dictionary:
	if source.has("familiar"): return {"page": "Craft", "target": catalog.find_entry("familiars", source.familiar).offering}
	if source.has("find"): return {"page": "Place", "target": find_location(source.find), "point": source.find}
	if source.has("project"): return {"page": "Journal", "target": source.project}
	if source.has("part"): return {"page": "Atelier", "target": source.part}
	if source.has("tale"): return {"page": "Journal", "tale": source.tale, "target": source.tale}
	return {}

func palette_route(id: String) -> Dictionary:
	for place in MoonWandering.shared_data().locations:
		for entry in place.points:
			if entry.reward.get("palette", "") == id: return {"page": "Place", "target": place.id, "point": entry.id}
	for item in MoonJournal.shared_data().projects:
		if item.reward.get("palette", "") == id: return {"page": "Journal", "target": item.id}
	var tale := MoonTales.source_of("palette", id)
	if not tale.is_empty(): return {"page": "Journal", "tale": tale.id, "target": tale.id}
	return {}

# The first thing in a collection still to find whose route is open now:
# a place already reachable, a journal page already showing, a treasure,
# a friend's offering, or a crafted keepsake. {} when nothing is open yet.
func next_step(collection_id: String) -> Dictionary:
	var wandering := MoonWandering.new(state, catalog)
	var journal := MoonJournal.new(state, catalog)
	var tales := MoonTales.new(state, catalog, journal)
	for item in members(collection_id):
		if item.owned or item.go.is_empty(): continue
		if item.go.has("tale"):
			if tales.status(item.go.tale) == "waiting": continue
			return item
		match str(item.go.page):
			"Place": if not wandering.open(item.go.target) or not wandering.visible(item.go.point): continue
			# A friend's look is a next step once their offering can be brewed.
			"Craft": if state.value.familiars.size() < int(catalog.find_entry("recipes", item.go.target).get("unlock", 0)): continue
			"Journal": if not journal.visible(journal.project(item.go.target)): continue
		return item
	return {}

func progress(collection_id: String) -> Vector2i:
	var items := members(collection_id)
	return Vector2i(items.filter(func(item: Dictionary) -> bool: return item.owned).size(), items.size())

func validate() -> PackedStringArray:
	var errors := PackedStringArray()
	var wander_data := MoonWandering.shared_data()
	var sanctuary := MoonSanctuary.new(MoonState.new())
	var collection_ids: Array = data.collections.map(func(item: Dictionary) -> String: return item.id)
	var palettes_seen: Array = []
	var lights_seen: Array = []
	for slot in data.outfit_slots:
		if not keepers.data.slots.has(slot): errors.append("Unknown outfit slot: " + slot)
	for channel in data.outfit_channels:
		if not keepers.data.default_appearance.colors.has(channel) or channel == "skin": errors.append("Bad outfit channel: " + channel)
	for group in data.collections:
		for id in group.palettes:
			if not wander_data.palettes.has(id) or id in palettes_seen: errors.append("Collection colour unknown or repeated: " + id)
			palettes_seen.append(id)
		for id in group.atmospheres:
			if sanctuary.atmosphere(id).is_empty() or id in lights_seen: errors.append("Collection light unknown or repeated: " + id)
			lights_seen.append(id)
		if not str(group.decor).is_empty() and catalog.section("decorations").filter(func(d: Dictionary) -> bool: return d.collection == group.decor).is_empty(): errors.append("No decor for collection: " + group.id)
		if looks_in(group.id).size() < 2: errors.append("A collection needs at least two looks: " + group.id)
		if str(group.get("about", "")).is_empty() or str(group.get("places", "")).is_empty(): errors.append("A collection needs its identity and places: " + group.id)
		if group.has("familiar") and catalog.find_entry("familiars", str(group.familiar)).is_empty(): errors.append("Unknown collection familiar: " + group.id)
	for id in wander_data.palettes:
		if id not in palettes_seen: errors.append("Colour in no collection: " + id)
	var ids: Array = []
	for item in data.looks:
		if item.id in ids: errors.append("Duplicate look: " + item.id)
		ids.append(item.id)
		if item.collection not in collection_ids: errors.append("Look in unknown collection: " + item.id)
		for slot in item.parts:
			var part := keepers.entry("parts", item.parts[slot])
			if slot not in data.outfit_slots or part.is_empty() or part.slot != slot: errors.append("Bad look piece: " + item.id)
		if not item.parts.has("clothing") or not item.parts.has("background"): errors.append("A look names an outfit and a backdrop: " + item.id)
		for channel in item.get("colors", {}):
			if channel not in data.outfit_channels: errors.append("Look colours only the outfit: " + item.id)
			if not keepers.data.palettes.has(item.colors[channel]) and not wander_data.palettes.has(item.colors[channel]): errors.append("Unknown look colour: " + item.id)
		for key in item.get("hair", {}):
			if key == "hair_pattern":
				if item.hair[key] not in keepers.data.hair_patterns: errors.append("Unknown hair pattern: " + item.id)
			elif key not in ["hair_primary", "hair_secondary"] or (not keepers.data.palettes.has(item.hair[key]) and not wander_data.palettes.has(item.hair[key])): errors.append("Bad hair suggestion: " + item.id)
		var source: Dictionary = item.source
		if source.size() != 1: errors.append("A look has exactly one source: " + item.id)
		if source.has("familiar") and catalog.find_entry("familiars", source.familiar).is_empty(): errors.append("Unknown familiar source: " + item.id)
		if source.has("find") and find_text(source.find) == "Wander the island": errors.append("Unknown find source: " + item.id)
		if source.has("project") and project_name(source.project) == source.project: errors.append("Unknown project source: " + item.id)
		if source.has("part") and keepers.entry("parts", source.part).is_empty(): errors.append("Unknown part source: " + item.id)
		if source.has("tale") and MoonTales.find(str(source.tale)).get("reward", {}).get("look", "") != item.id: errors.append("Tale source does not give this look: " + item.id)
		# Starter looks never use a locked piece; earned ones may only use the
		# keepsake when the keepsake itself is their source.
		for slot in item.parts:
			var part := keepers.entry("parts", item.parts[slot])
			if not part.is_empty() and not part.starter and source.get("part", "") != part.id: errors.append("Look uses a locked piece: " + item.id)
	return errors

# Save validation for the additive v4 atelier.keeper_outfits list.
func valid_outfits(value: Variant, entitlements: Array) -> bool:
	if not value is Array or value.size() > MAX_OUTFITS: return false
	var ids: Array = []
	for record in value:
		if not record is Dictionary or record.size() != 4: return false
		var id = record.get("id")
		if not id is String or id.length() != 32 or not id.is_valid_hex_number(false) or id in ids: return false
		ids.append(id)
		var title = record.get("name")
		if not title is String or title.strip_edges().is_empty() or title.length() > 40 or title.contains("\n") or title.contains("\r"): return false
		if not record.get("parts") is Dictionary or not record.get("colors") is Dictionary: return false
		for slot in record.parts:
			var part := keepers.entry("parts", str(record.parts[slot]))
			if slot not in data.outfit_slots or part.is_empty() or part.slot != slot or not keepers.owned(part, entitlements): return false
		for channel in record.colors:
			if channel not in data.outfit_channels or not keepers.valid_color(record.colors[channel]): return false
	return true
