class_name MoonLargeCatalogFixture
extends RefCounted

# A synthetic, in-memory Keeper catalogue for scale measurements only. It is
# never written to content/ and never shipped: every copy reuses the shipped
# layer files, so it measures what grows with the number of choices (parsing,
# validation, page building, lookups, scrolling), not painted texture memory.
# Texture memory follows the portraits on screen, measured separately.

# `factor` copies of every part (factor 1 = the shipped catalogue), and
# `palette_factor` copies of every non-skin palette.
static func build(factor: int, palette_factor: int = 1) -> Dictionary:
	var source: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/keeper_portraits.json"))
	var result: Dictionary = source.duplicate(true)
	for copy in range(1, factor):
		for part in source.parts:
			var twin: Dictionary = part.duplicate(true)
			twin.id = "%s_x%02d" % [part.id, copy]
			twin.name = "%s %d" % [part.name, copy + 1]
			# Copies are free so every one appears as a plain choice.
			twin.starter = true
			twin.entitlement = ""
			result.parts.append(twin)
	for copy in range(1, palette_factor):
		for key in source.palettes.keys():
			if key.ends_with("_skin"): continue
			var rgba: Array = source.palettes[key].duplicate()
			for i in 3: rgba[i] = clampf(rgba[i] * (1.0 - 0.04 * copy), 0.0, 1.0)
			result.palettes["%s_x%02d" % [key, copy]] = rgba
	return result

# The last copy of a slot's first part: a choice at the far end of the list.
static func far_choice(catalog: Dictionary, slot: String) -> String:
	var found := ""
	for part in catalog.parts:
		if part.slot == slot: found = part.id
	return found
