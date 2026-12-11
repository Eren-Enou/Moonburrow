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

# Independent makeup, optional and absent by default. A catalogue may define
# styles for these kinds; an appearance may wear at most one style of each,
# with its own colour and amount (0..1). Each style is one registered source
# tinted at runtime (ramp: mid-grey = the chosen colour), never a texture per
# opacity. Saves require schema v5 (MoonSaveStore).
const COSMETIC_KINDS := ["shadow", "blush", "liner", "lashes", "lipstick"]
const COSMETIC_KEYS := ["style", "color", "amount"]

func cosmetic_kinds() -> Array:
	var defined: Dictionary = data.get("cosmetics", {})
	return COSMETIC_KINDS.filter(func(kind: String) -> bool: return defined.has(kind) and not defined[kind].get("styles", []).is_empty())

func cosmetic_style(kind: String, id: String) -> Dictionary:
	for style in data.get("cosmetics", {}).get(kind, {}).get("styles", []):
		if style.id == id: return style
	return {}

# The art this style draws for this face, or "" when it has no fitting shape
# (a lipstick without a mask for the chosen mouth, or eyes it does not fit).
# The choice stays saved and returns when a fitting feature is chosen.
func cosmetic_art(kind: String, style: Dictionary, appearance: Dictionary) -> String:
	if style.is_empty(): return ""
	var parts: Dictionary = appearance.get("parts", {})
	var eyes := drawn(str(parts.get("eyes", "")))
	if style.has("masks"): return str(style.masks.get(drawn(str(parts.get("mouth", ""))), ""))
	if style.has("eyes") and eyes not in style.eyes: return ""
	return str(style.get("art_by_eyes", {}).get(eyes, style.get("art", "")))

func valid_cosmetics(value: Variant) -> bool:
	if not value is Dictionary or value.size() > COSMETIC_KINDS.size(): return false
	for kind in value:
		var entry_value: Variant = value[kind]
		if not kind is String or kind not in COSMETIC_KINDS or not entry_value is Dictionary or entry_value.size() != COSMETIC_KEYS.size(): return false
		if not entry_value.get("style") is String or cosmetic_style(kind, entry_value.style).is_empty(): return false
		if not valid_color(entry_value.get("color")): return false
		var amount: Variant = entry_value.get("amount")
		if not (amount is float or amount is int) or not is_finite(float(amount)) or amount < 0 or amount > 1: return false
	return true

func entry(section: String, id: String) -> Dictionary:
	for item in data.get(section, []):
		if item.id == id: return item
	return {}

# A retired piece keeps its ID, so every save that names it still loads, but
# it is no longer offered. `retired_to` says what is drawn instead: another
# piece of the same slot, or "" for nothing. Which pieces may be retired is the
# developer's decision (MoonKeeperPackCheck.APPROVED_RETIREMENTS).
func drawn(id: String) -> String:
	return str(entry("parts", id).get("retired_to", id))

func offered(part: Dictionary, base_id: String) -> bool:
	return not part.has("retired_to") and base_id in part.compatible_bases

func offered_parts(slot: String, base_id: String) -> Array:
	return data.parts.filter(func(part: Dictionary) -> bool: return part.slot == slot and offered(part, base_id))

# The same Keeper with another face shape. A piece the new shape cannot wear is
# taken off, or replaced by the first free one where a Keeper must have one.
func reshaped(appearance: Dictionary, base_id: String) -> Dictionary:
	var result: Dictionary = appearance.duplicate(true)
	if entry("bases", base_id).is_empty(): return result
	result.base = base_id
	for slot in appearance.parts:
		if base_id in entry("parts", appearance.parts[slot]).get("compatible_bases", []): continue
		result.parts.erase(slot)
		if not data.slots[slot].required: continue
		for part in offered_parts(slot, base_id):
			if part.starter:
				result.parts[slot] = part.id
				break
	return result

# Optional proportions: the same eyes, nose or mouth drawn at several sizes.
# A family lists one feature's sizes; a missing size uses the nearest smaller.
func resized(appearance: Dictionary, size_id: String) -> Dictionary:
	var result: Dictionary = appearance.duplicate(true)
	var ids: Array = data.get("proportions", {}).get("sizes", []).map(func(size: Dictionary) -> String: return size.id)
	for slot in appearance.parts:
		for family in data.get("proportions", {}).get("families", []):
			if drawn(appearance.parts[slot]) not in family.values(): continue
			for index in range(ids.find(size_id), -1, -1):
				if not family.has(ids[index]): continue
				if appearance.base in entry("parts", family[ids[index]]).compatible_bases: result.parts[slot] = family[ids[index]]
				break
	return result

# The sizes that make a visible difference on this Keeper: [{id, name, parts}].
func sizes_for(appearance: Dictionary) -> Array:
	var found: Array = []
	for size in data.get("proportions", {}).get("sizes", []):
		var parts: Dictionary = resized(appearance, size.id).parts
		if not found.any(func(other: Dictionary) -> bool: return other.parts == parts): found.append({"id": size.id, "name": size.name, "parts": parts})
	return found if found.size() > 1 else []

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
	if value.has("cosmetics") and not valid_cosmetics(value.cosmetics): return false
	return true

func layers(appearance: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for contribution in entry("bases", appearance.base).layers: result.append(contribution.merged({"slot": "base"}))
	# In the catalogue's slot order, never the order the player chose in.
	for slot in data.slots:
		if not appearance.parts.has(slot): continue
		for contribution in entry("parts", drawn(appearance.parts[slot])).get("layers", []): result.append(contribution.merged({"slot": slot}))
	# Makeup sits above the feature it decorates (orders from the catalogue);
	# zero amount draws nothing, so the legacy face is exact.
	var worn: Dictionary = appearance.get("cosmetics", {})
	for kind in COSMETIC_KINDS:
		if not worn.has(kind): continue
		var definition: Dictionary = data.get("cosmetics", {}).get(kind, {})
		var art := cosmetic_art(kind, cosmetic_style(kind, worn[kind].style), appearance)
		if art.is_empty() or float(worn[kind].amount) <= 0.0: continue
		result.append({"art": art, "slot": "makeup", "order": definition.order, "channel": "", "hair_pattern": false, "cosmetic": kind, "color": worn[kind].color.duplicate(), "amount": float(worn[kind].amount), "tint": definition.get("tint", "ramp")})
	for index in result.size():
		var contribution: Dictionary = result[index]
		contribution.place = index
		# A future validated anatomy variant can override a contribution's
		# placement in the stack through data, without combination code.
		contribution.order = contribution.get("order_by_base", {}).get(appearance.base, contribution.order)
	# sort_custom may reorder equals, so equal orders fall back to `place`: the
	# same Keeper is always drawn the same way.
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.place < b.place if a.order == b.order else a.order < b.order)
	return result

func validate_cosmetics() -> PackedStringArray:
	var errors := PackedStringArray()
	var defined: Variant = data.get("cosmetics", {})
	if not defined is Dictionary: return PackedStringArray(["Cosmetics must be an object of kinds"])
	for kind in defined:
		var definition: Variant = defined[kind]
		if kind not in COSMETIC_KINDS:
			errors.append("Unknown cosmetic kind: " + str(kind))
			continue
		if not definition is Dictionary or str(definition.get("name", "")).is_empty():
			errors.append("Cosmetic kind needs a name: " + kind)
			continue
		var order: Variant = definition.get("order")
		if not (order is float or order is int) or order < 0 or order > 1024: errors.append("Cosmetic kind needs an order 0..1024: " + kind)
		if definition.get("tint", "ramp") not in ["ramp", "multiply"]: errors.append("Unknown cosmetic tint: " + kind)
		if not valid_color(definition.get("default_color")): errors.append("Cosmetic kind needs a default colour: " + kind)
		var ids: Array = []
		for style in definition.get("styles", []):
			var id := str(style.get("id", ""))
			if id.is_empty() or id in ids: errors.append("Cosmetic style ids must be unique and present: " + kind)
			ids.append(id)
			if str(style.get("name", "")).is_empty(): errors.append("Cosmetic style needs a name: " + id)
			var paths: Array = []
			if kind == "lipstick":
				if not style.get("masks") is Dictionary or style.masks.is_empty(): errors.append("Lipstick needs a mask for at least one mouth: " + id)
				for mouth in style.get("masks", {}):
					var part := entry("parts", str(mouth))
					if part.is_empty() or part.slot != "mouth": errors.append("Lipstick mask for an unknown mouth: %s/%s" % [id, str(mouth)])
					paths.append(style.masks[mouth])
			else:
				if not style.get("art") is String: errors.append("Cosmetic style needs art: " + id)
				else: paths.append(style.art)
				for eyes in style.get("eyes", []) + style.get("art_by_eyes", {}).keys():
					var part := entry("parts", str(eyes))
					if part.is_empty() or part.slot != "eyes": errors.append("Cosmetic fitted to unknown eyes: %s/%s" % [id, str(eyes)])
				paths.append_array(style.get("art_by_eyes", {}).values())
			for path in paths:
				if not path is String or not (str(path).begins_with("res://") or str(path).begins_with("synthetic://")): errors.append("Cosmetic art must be a res:// path: " + id)
				elif str(path).begins_with("res://") and not FileAccess.file_exists(path): errors.append("Missing cosmetic art: " + str(path))
	return errors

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

func validate_retired() -> PackedStringArray:
	var errors := PackedStringArray()
	for part in data.parts:
		if not part.has("retired_to"):
			if part.layers.is_empty(): errors.append("Keeper piece draws nothing: " + part.id)
			continue
		if not part.retired_to is String:
			errors.append("retired_to must be an ID or empty: " + part.id)
			continue
		if not part.layers.is_empty(): errors.append("A retired piece has no layers of its own: " + part.id)
		if part.id in data.default_appearance.parts.values(): errors.append("The free Keeper wears a retired piece: " + part.id)
		if part.retired_to == "":
			if data.slots.get(part.slot, {}).get("required", false): errors.append("A retired piece needs a replacement in a required slot: " + part.id)
			continue
		var other := entry("parts", part.retired_to)
		if other.is_empty() or other.slot != part.slot or other.has("retired_to"): errors.append("A retired piece needs a current one of its slot: %s/%s" % [part.id, part.retired_to])
		else:
			for base_id in part.compatible_bases:
				if base_id not in other.compatible_bases: errors.append("A retired piece's replacement does not fit %s: %s" % [base_id, part.id])
	return errors

func validate_proportions() -> PackedStringArray:
	var errors := PackedStringArray()
	var defined: Variant = data.get("proportions", {})
	if not defined is Dictionary: return PackedStringArray(["Proportions must be an object of sizes and families"])
	var ids: Array = []
	for size in defined.get("sizes", []):
		if str(size.get("id", "")).is_empty() or size.id in ids or str(size.get("name", "")).is_empty(): errors.append("Each proportion needs its own id and a name")
		ids.append(size.get("id", ""))
	var used: Array = []
	for family in defined.get("families", []):
		var slot := ""
		for size_id in family:
			var part := entry("parts", str(family[size_id]))
			if size_id not in ids: errors.append("Unknown proportion: " + str(size_id))
			if part.is_empty() or part.has("retired_to"):
				errors.append("Proportion of an unknown or retired piece: " + str(family[size_id]))
				continue
			if part.id in used: errors.append("A piece belongs to one proportion family: " + part.id)
			used.append(part.id)
			if not slot.is_empty() and part.slot != slot: errors.append("A proportion family mixes slots: " + part.id)
			slot = part.slot
	return errors

# Optional on a layer: where its picture is drawn, as [left, top, width,
# height] in the frame's units, when not exactly over the whole frame. It
# places a painting that is the right shape but in the wrong place or size
# without changing the painting itself.
static func valid_fit(value: Variant) -> bool:
	if not value is Array or value.size() != 4: return false
	for number in value:
		if not (number is float or number is int) or not is_finite(float(number)) or absf(number) > 4096: return false
	return value[2] > 0 and value[3] > 0

func validate() -> PackedStringArray:
	var errors := validate_retired()
	errors.append_array(validate_proportions())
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
				if contribution.has("fit") and not valid_fit(contribution.fit): errors.append("A layer's fit is [left, top, width, height], with a width and height: " + item.id)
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
	errors.append_array(validate_cosmetics())
	if not valid_appearance(default_appearance(), []): errors.append("Invalid free Keeper appearance")
	if default_appearance().has("cosmetics"): errors.append("The free Keeper wears no makeup by default")
	for look in data.review_looks:
		if not valid_appearance(look.appearance, [], true): errors.append("Invalid review composition: " + look.name)
	return errors
