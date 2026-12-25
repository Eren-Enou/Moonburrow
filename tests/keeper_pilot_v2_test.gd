extends SceneTree

# Painted pilot v2 review catalog (content/keeper_portraits_v2_pilot.json).
# Review-only: the live catalog stays v1 until the developer approves v2.
# Guards the swap contract: same base/frame, every shared part keeps its slot,
# every look validates with the real rules and every layer rasterizes.

var failures := 0
var checks := 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _initialize() -> void:
	var live := MoonKeeperCatalog.new()
	var pilot := MoonKeeperCatalog.new()
	var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://content/keeper_portraits_v2_pilot.json"))
	check(parsed is Dictionary, "Pilot v2 catalog parses")
	if not parsed is Dictionary:
		quit(1)
		return
	pilot.data = parsed
	# The rejected v2 pilot is compared with the vector catalogue it was drawn to
	# replace, live until the painted Atelier went live on Dec 24.
	live.data = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/keeper_portraits_vector.json"))
	check(MoonKeeperCatalog.new().data.provenance != pilot.data.provenance, "The rejected v2 pilot never became the live catalogue")
	check(live.data.provenance == "keeper-vector-pilot-v1", "Compared with the vector catalogue it was drawn for")
	check(pilot.data.provenance == "keeper-painted-pilot-v2", "Pilot catalog is v2")
	var live_base := live.entry("bases", "keeper_bust_v1")
	var pilot_base := pilot.entry("bases", "keeper_bust_v1")
	check(not pilot_base.is_empty() and pilot_base.canvas == live_base.canvas, "Same base ID and 512x640 frame as saved Keepers")
	check(pilot.data.hair_patterns == live.data.hair_patterns, "Same dye modes")
	check(pilot.data.default_appearance.colors.keys() == live.data.default_appearance.colors.keys(), "Same color channels")
	for slot in live.data.slots:
		if live.data.slots[slot].required: check(pilot.data.slots.has(slot) and pilot.data.slots[slot].required, "Required slot kept: " + slot)
	var missing: Array = []
	for part in live.data.parts:
		var redrawn := pilot.entry("parts", part.id)
		if redrawn.is_empty(): missing.append(part.id)
		else:
			check(redrawn.slot == part.slot, "Shared part keeps its slot: " + part.id)
			check(redrawn.starter == part.starter and redrawn.entitlement == part.entitlement, "Shared part keeps ownership: " + part.id)
	var ids := {}
	var rasterized := {}
	var holders: Array = pilot.data.bases.duplicate()
	for part in pilot.data.parts:
		check(not ids.has(part.id), "Unique pilot part " + part.id)
		ids[part.id] = true
		check(pilot.data.slots.has(part.slot), "Known slot for " + part.id)
		holders.append(part)
	for holder in holders:
		for contribution in holder.layers:
			var path: String = contribution.art
			check(path.begins_with("res://assets/keepers/pilot-v2/") and FileAccess.file_exists(path), "Layer file exists: " + path)
			if rasterized.has(path) or not FileAccess.file_exists(path): continue
			var image := Image.new()
			check(image.load_svg_from_string(FileAccess.get_file_as_string(path), 0.25) == OK and image.get_size() == Vector2i(128, 160), "Layer rasterizes on the frame: " + path)
			rasterized[path] = true
			check(contribution.channel == "" or contribution.channel in pilot.data.default_appearance.colors, "Known channel in " + path)
	for section in ["review_looks", "expression_looks"]:
		for look in pilot.data[section]:
			check(pilot.valid_appearance(look.appearance, [], true), "Look validates: " + look.name)
			check(pilot.valid_appearance(look.appearance, ["moon_pendant"], false), "Look is saveable once the keepsake is owned: " + look.name)
	print("KEEPER PILOT V2: %d checks; %d failures; %d parts, %d layers; v1 parts still to redraw before a swap (%d): %s" % [checks, failures, pilot.data.parts.size(), rasterized.size(), missing.size(), ", ".join(missing)])
	quit(1 if failures > 0 else 0)
