class_name MoonAtelierCatalog
extends RefCounted

var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/atelier.json"))

func entry(section: String, id: String) -> Dictionary:
	for item in data.get(section, []):
		if item.id == id: return item
	return {}

func default_appearance() -> Dictionary:
	return {"version": 1, "base": "upright", "pattern": "solid", "primary": data.palettes[0].rgba.duplicate(),
		"secondary": data.palettes[4].rgba.duplicate(), "eyes": "amber", "parts": {}}

func owned(id: String, unlocked: Array) -> bool:
	var part := entry("parts", id)
	return not part.is_empty() and (part.starter or id in unlocked)

func valid_color(value: Variant) -> bool:
	if not value is Array or value.size() != 4: return false
	for channel in value:
		if not (channel is float or channel is int) or not is_finite(float(channel)) or channel < 0 or channel > 1: return false
	return float(value[3]) == 1.0

func valid_appearance(value: Variant, unlocked: Array, preview: bool = false) -> bool:
	if not value is Dictionary or value.get("version") != 1: return false
	if not value.get("base") is String or entry("bases", value.base).is_empty(): return false
	if value.get("pattern") not in ["solid", "split"]: return false
	if not valid_color(value.get("primary")) or not valid_color(value.get("secondary")): return false
	if not value.get("eyes") is String or entry("eyes", value.eyes).is_empty(): return false
	if not value.get("parts") is Dictionary or value.parts.size() > 3: return false
	for slot in value.parts:
		var id = value.parts[slot]
		if not id is String: return false
		var part := entry("parts", id)
		if part.is_empty() or slot != part.slot or not part.art_by_base.has(value.base): return false
		if not preview and not owned(id, unlocked): return false
	return true

func validate(catalog: MoonCatalog) -> PackedStringArray:
	var errors := PackedStringArray()
	for section in ["bases", "parts", "eyes", "palettes"]:
		var seen: Array = []
		for item in data.get(section, []):
			if item.id in seen: errors.append("Duplicate Atelier ID: " + item.id)
			seen.append(item.id)
	for base in data.bases:
		if base.canvas.size() != 2 or base.canvas[0] != 512 or base.canvas[1] != 512 or base.frame_version != 1: errors.append("Unsupported frame: " + base.id)
		for path in [base.fur, base.ink]:
			if not FileAccess.file_exists(path): errors.append("Missing Atelier art: " + path)
	for eye in data.eyes:
		if not FileAccess.file_exists(eye.art): errors.append("Missing eyes: " + eye.id)
	for part in data.parts:
		for base in data.bases:
			if not base.anchors.has(part.anchor) or not part.art_by_base.has(base.id):
				errors.append("Missing compatibility: " + part.id + "/" + base.id)
			elif not FileAccess.file_exists(part.art_by_base[base.id]): errors.append("Missing part art: " + part.id)
		for id in part.requirements:
			if catalog.ingredient(id).is_empty() or not catalog.positive_whole(part.requirements[id]): errors.append("Invalid part recipe: " + part.id)
	return errors
