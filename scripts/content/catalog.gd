class_name MoonCatalog
extends RefCounted

var data: Dictionary = {}

func _init() -> void:
	var file := FileAccess.open("res://content/catalog.json", FileAccess.READ)
	if file:
		var parsed = JSON.parse_string(file.get_as_text())
		if parsed is Dictionary:
			data = parsed

func section(key: String) -> Array:
	return data.get(key, [])

func find_entry(section_name: String, id: String) -> Dictionary:
	for entry in section(section_name):
		if entry.id == id:
			return entry
	return {}

# "a Dreamcap Tea", "an Ember Truffle": a name as it reads in a sentence.
static func one(item_name: String) -> String:
	return ("an " if item_name.left(1).to_lower() in ["a", "e", "i", "o", "u"] else "a ") + item_name

func ingredient(id: String) -> Dictionary:
	return find_entry("ingredients", id)

func validate() -> PackedStringArray:
	var errors := PackedStringArray()
	var required := {"ingredients": ["id", "name", "family", "tier", "next", "harvest", "art"],
		"recipes": ["id", "name", "requirements", "unlock", "art", "description", "category"],
		"familiars": ["id", "name", "species", "offering", "unlock", "reward", "dialogue", "art", "portrait", "affinity", "rarity", "personality", "description"],
		"decorations": ["id", "name", "category", "price", "art", "collection", "description"],
		"slots": ["id", "name", "categories", "position", "scale", "z"],
		"milestones": ["id", "name", "count", "reward"]}
	for key in required:
		if not data.get(key) is Array or data[key].is_empty():
			errors.append("Missing content section: " + key)
			continue
		for entry in data[key]:
			if not entry is Dictionary:
				errors.append("Invalid content entry in " + key)
				continue
			for field in required[key]:
				if not entry.has(field):
					errors.append("Missing %s in %s" % [field, key])
				elif field in ["id", "name", "family", "next", "art", "species", "offering", "portrait", "category", "description", "affinity", "rarity", "personality", "collection"] and not entry[field] is String:
					errors.append("Invalid text field %s in %s" % [field, key])
				elif field in ["tier", "harvest", "unlock", "reward", "price", "count", "z"] and not nonnegative_whole(entry[field]):
					errors.append("Invalid numeric field %s in %s" % [field, key])
				elif field in ["dialogue", "categories", "position"] and not entry[field] is Array:
					errors.append("Invalid list field %s in %s" % [field, key])
			if entry.has("id") and (not entry.id is String or str(entry.id).is_empty()):
				errors.append("Empty/invalid identifier in " + key)
	if not errors.is_empty():
		return errors
	if not data.get("presentation") is Dictionary or not data.presentation.get("environment") is String:
		errors.append("Missing environment presentation configuration")
		return errors
	for key in ["forage_environment", "discovery_environment", "logo", "splash"]:
		if not data.presentation.get(key) is String or str(data.presentation.get(key, "")).is_empty():
			errors.append("Missing presentation path: " + key)
	for key in ["ingredients", "recipes", "familiars", "decorations", "slots", "milestones"]:
		var ids: Array = []
		for entry in section(key):
			if not entry is Dictionary or not entry.has("id"):
				errors.append("Missing identifier in " + key)
				continue
			if entry.id in ids:
				errors.append("Duplicate " + key + ": " + entry.id)
			ids.append(entry.id)
	for item in section("ingredients"):
		if not positive_whole(item.tier):
			errors.append("Invalid tier: " + item.id)
		if not positive_whole(item.harvest):
			errors.append("Invalid harvest reward: " + item.id)
		if item.get("next", "") != "" and ingredient(item.next).is_empty():
			errors.append("Missing next ingredient: " + item.id)
		elif item.get("next", "") != "":
			var next := ingredient(item.next)
			if next.family != item.family or int(next.tier) != int(item.tier) + 1:
				errors.append("Invalid ingredient chain: " + item.id)
	var ingredient_keys: Array = []
	var reachable_ingredients: Array = []
	for item in section("ingredients"):
		var key := "%s:%d" % [item.family, int(item.tier)]
		if key in ingredient_keys:
			errors.append("Duplicate family/tier: " + key)
		ingredient_keys.append(key)
		if int(item.tier) == 1:
			var current: Dictionary = item
			while not current.is_empty() and current.id not in reachable_ingredients:
				reachable_ingredients.append(current.id)
				current = ingredient(current.get("next", ""))
	for item in section("ingredients"):
		if item.id not in reachable_ingredients:
			errors.append("Unreachable ingredient: " + item.id)
	for recipe in section("recipes"):
		if not recipe.requirements is Dictionary or recipe.requirements.is_empty():
			errors.append("Empty recipe: " + recipe.id)
			continue
		if not nonnegative_whole(recipe.unlock) or recipe.unlock >= section("familiars").size():
			errors.append("Unreachable recipe: " + recipe.id)
		for id in recipe.requirements:
			if ingredient(id).is_empty() or not positive_whole(recipe.requirements[id]):
				errors.append("Invalid recipe requirement: " + recipe.id)
	var reachable: Array = []
	for pass_index in section("familiars").size():
		for familiar in section("familiars"):
			var recipe := find_entry("recipes", familiar.offering)
			if not recipe.is_empty() and familiar.id not in reachable and nonnegative_whole(familiar.unlock) and reachable.size() >= int(familiar.unlock) and reachable.size() >= int(recipe.unlock):
				reachable.append(familiar.id)
	for familiar in section("familiars"):
		if find_entry("recipes", familiar.offering).is_empty():
			errors.append("Missing offering: " + familiar.id)
		if familiar.id not in reachable:
			errors.append("Unreachable familiar: " + familiar.id)
		if not nonnegative_whole(familiar.reward) or not familiar.dialogue is Array or familiar.dialogue.is_empty():
			errors.append("Invalid familiar reward/dialogue: " + familiar.id)
		for line in familiar.dialogue:
			if not line is String:
				errors.append("Invalid dialogue text: " + familiar.id)
		if familiar.has("sanctuary_position") and not valid_position(familiar.sanctuary_position):
			errors.append("Invalid familiar position: " + familiar.id)
	for decor in section("decorations"):
		var placeable := false
		for slot in section("slots"):
			if decor.category in slot.categories:
				placeable = true
		if not placeable or not positive_whole(decor.price):
			errors.append("Unobtainable decoration: " + decor.id)
	for slot in section("slots"):
		if not valid_position(slot.position) or not slot.categories is Array or slot.categories.is_empty() or not (slot.scale is float or slot.scale is int) or not is_finite(float(slot.scale)) or slot.scale <= 0:
			errors.append("Invalid slot: " + slot.id)
		if slot.has("size"):
			if not valid_position(slot.size):
				errors.append("Invalid slot dimensions: " + slot.id)
			elif slot.size[0] <= 0 or slot.size[1] <= 0:
				errors.append("Nonpositive slot dimensions: " + slot.id)
	for milestone in section("milestones"):
		if not nonnegative_whole(milestone.count) or milestone.count > section("familiars").size() or not nonnegative_whole(milestone.reward):
			errors.append("Invalid milestone: " + milestone.id)
	return errors

func positive_whole(value: Variant) -> bool:
	return nonnegative_whole(value) and value > 0

func valid_position(value: Variant) -> bool:
	if not value is Array or value.size() != 2:
		return false
	for component in value:
		if not (component is int or component is float) or not is_finite(float(component)):
			return false
	return true

func nonnegative_whole(value: Variant) -> bool:
	return (value is float or value is int) and is_finite(float(value)) and value >= 0 and value <= 1000000000 and floor(float(value)) == float(value)
