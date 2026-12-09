class_name MoonKeeperCatalog
extends RefCounted

# Read-only content, parsed once per process and shared by every catalog
# (each portrait owns one, so a per-instance parse dominated Sketchbook builds).
# Never mutate `data`; copy entries before changing them.
static var shared: Dictionary = {}
var data: Dictionary = shared_data()

static func shared_data() -> Dictionary:
	if shared.is_empty():
		shared = JSON.parse_string(FileAccess.get_file_as_string("res://content/keeper_portraits.json"))
	return shared

func entry(section: String, id: String) -> Dictionary:
	for item in data.get(section, []):
		if item.id == id: return item
	return {}

func default_appearance() -> Dictionary:
	return data.default_appearance.duplicate(true)

func valid_color(value: Variant) -> bool:
	if not value is Array or value.size() != 4: return false
	for channel in value:
		if not (channel is float or channel is int) or not is_finite(float(channel)) or channel < 0 or channel > 1: return false
	return float(value[3]) == 1.0

func owned(part: Dictionary, entitlements: Array) -> bool:
	return part.starter or (part.entitlement != "" and part.entitlement in entitlements)

func valid_appearance(value: Variant, entitlements: Array, preview: bool = false) -> bool:
	if not value is Dictionary or not (value.get("version") is int or value.get("version") is float) or value.version != 1: return false
	if not value.get("base") is String or entry("bases", value.base).is_empty(): return false
	if not value.get("hair_pattern") is String or value.hair_pattern not in data.hair_patterns: return false
	if not value.get("colors") is Dictionary or value.colors.size() != data.default_appearance.colors.size(): return false
	for channel in data.default_appearance.colors:
		if not valid_color(value.colors.get(channel)): return false
	if not value.get("parts") is Dictionary or value.parts.size() > data.slots.size(): return false
	for slot in data.slots:
		if data.slots[slot].required and not value.parts.has(slot): return false
	var choices: Array = value.parts.values()
	for slot in value.parts:
		var id = value.parts[slot]
		if not id is String: return false
		var part := entry("parts", id)
		if part.is_empty() or part.slot != slot or value.base not in part.compatible_bases: return false
		if not preview and not owned(part, entitlements): return false
		for excluded in part.excludes:
			if excluded in choices: return false
	return true

func layers(appearance: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for contribution in entry("bases", appearance.base).layers: result.append(contribution.duplicate(true))
	for id in appearance.parts.values():
		for contribution in entry("parts", id).layers: result.append(contribution.duplicate(true))
	for contribution in result:
		# A future validated anatomy variant can override a contribution's
		# placement in the stack through data, without combination code.
		contribution.order = contribution.get("order_by_base", {}).get(appearance.base, contribution.order)
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.order < b.order)
	return result

# The one selection rule both renderers share: an authored dye mask is used
# only for a non-solid saved pattern that this hair layer provides a mask for.
# Otherwise (old packs, absent masks, solid) the UV pattern stays exactly as it was.
static func dye_mask_path(contribution: Dictionary, pattern: String) -> String:
	if not contribution.get("hair_pattern", false) or pattern == "solid": return ""
	var masks: Variant = contribution.get("dye_masks", {})
	if not masks is Dictionary: return ""
	return str(masks.get(pattern, ""))

func validate_dye_masks(owner: String, contribution: Dictionary) -> PackedStringArray:
	var errors := PackedStringArray()
	if not contribution.has("dye_masks"): return errors
	var masks: Variant = contribution.dye_masks
	if not masks is Dictionary or masks.is_empty(): return PackedStringArray(["Dye masks must name at least one pattern: " + owner])
	if not contribution.hair_pattern: errors.append("Dye masks belong only on hair-pattern layers: " + owner)
	for pattern in masks:
		if not pattern is String or pattern == "solid" or pattern not in data.hair_patterns: errors.append("Dye mask for an unknown or solid pattern (%s): %s" % [str(pattern), owner])
		var path: Variant = masks[pattern]
		if not path is String or str(path).get_extension().to_lower() not in ["png", "webp"]: errors.append("Dye mask must be a PNG or WebP path: " + owner)
		elif not FileAccess.file_exists(path): errors.append("Missing dye mask: " + str(path))
	return errors

func validate() -> PackedStringArray:
	var errors := PackedStringArray()
	for section in ["bases", "parts"]:
		var seen: Array = []
		for item in data[section]:
			if item.id in seen: errors.append("Duplicate Keeper definition: " + item.id)
			seen.append(item.id)
			for contribution in item.layers:
				# The portrait reads these on every layer; a pack without them
				# would validate and then fail while drawing.
				if not contribution.get("art") is String or not contribution.get("channel") is String or not contribution.get("hair_pattern") is bool:
					errors.append("Layer lacks art, channel or hair_pattern: " + item.id)
					continue
				if contribution.hair_pattern and contribution.channel == "": errors.append("A hair-pattern layer needs a colour channel: " + item.id)
				errors.append_array(validate_dye_masks(item.id, contribution))
				if not FileAccess.file_exists(contribution.art): errors.append("Missing Keeper layer: " + contribution.art)
				if not (contribution.order is int or contribution.order is float) or not is_finite(float(contribution.order)) or contribution.order < 0 or contribution.order > 1024: errors.append("Invalid portrait layer order: " + item.id)
				if contribution.channel != "" and not data.default_appearance.colors.has(contribution.channel): errors.append("Unknown color channel: " + item.id)
				var tint_mode = contribution.get("tint", "multiply")
				if tint_mode not in ["multiply", "ramp"] or (tint_mode == "ramp" and contribution.channel == ""): errors.append("Invalid layer tint mode: " + item.id)
	for base in data.bases:
		if base.frame_version != 1 or base.canvas.size() != 2 or base.canvas[0] != 512 or base.canvas[1] != 640: errors.append("Unsupported Keeper frame")
		for anchor in base.anchors:
			var point: Array = base.anchors[anchor]
			if point.size() != 2 or point[0] < 0 or point[0] > base.canvas[0] or point[1] < 0 or point[1] > base.canvas[1]: errors.append("Out-of-frame anchor: " + anchor)
	for part in data.parts:
		if not data.slots.has(part.slot): errors.append("Unknown Keeper slot: " + part.id)
		if not part.starter and part.entitlement == "": errors.append("Locked component has no acquisition entitlement: " + part.id)
		for base_id in part.compatible_bases:
			var base := entry("bases", base_id)
			if base.is_empty():
				errors.append("Missing compatible base: " + part.id)
				continue
			if part.frame_version != base.frame_version: errors.append("Incompatible portrait frame version: " + part.id)
			for anchor in part.requires_anchors:
				if not base.anchors.has(anchor): errors.append("Missing portrait attachment anchor: " + part.id + "/" + anchor)
		for excluded in part.excludes:
			if entry("parts", excluded).is_empty(): errors.append("Unknown excluded component: " + part.id)
	if not valid_appearance(default_appearance(), []): errors.append("Invalid free Keeper appearance")
	for look in data.review_looks:
		if not valid_appearance(look.appearance, [], true): errors.append("Invalid review composition: " + look.name)
	return errors
