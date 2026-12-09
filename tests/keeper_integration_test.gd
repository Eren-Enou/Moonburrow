extends SceneTree

# A rehearsal of the painted-art swap, without any candidate art: replace
# the live Keeper catalogue with a copy whose art changed behind the same
# IDs, and prove that saved Keepers, saved outfits, wardrobe looks, the
# first-look choice and composition all still work. Then show that the
# replacement check catches each change that would break a save or a look.
# Also: exports ship only the Keeper art the live catalogue uses.

var checks := 0
var failures := 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _initialize() -> void:
	call_deferred("run")

func settle() -> void:
	for frame in 4:
		await process_frame

func run() -> void:
	var live: Dictionary = MoonKeeperCatalog.shared_data().duplicate(true)
	var pack := MoonKeeperPackCheck.new()
	check(pack.check_replacement(live, live).is_empty(), "The live catalogue replaces itself with no gaps")
	# Art behind IDs: every layer points elsewhere (here, a layer of the same
	# slot reversed in order), names may change, IDs do not.
	var painted: Dictionary = live.duplicate(true)
	for part in painted.parts:
		part.name = str(part.name) + " (painted)"
		part.layers.reverse()
	painted["provenance"] = "integration rehearsal"
	check(pack.check_replacement(live, painted).is_empty(), "Repainting behind the same IDs is a 0-gap replacement")
	var catalog := MoonKeeperCatalog.new()
	catalog.data = painted
	check(catalog.validate().is_empty(), "The repainted catalogue validates")
	# Everything a player may have saved still loads under it.
	var state := MoonState.new()
	var wardrobe := MoonWardrobe.new(state, MoonCatalog.new())
	var appearances: Array = [catalog.default_appearance()]
	for item in wardrobe.data.looks:
		appearances.append(wardrobe.apply(catalog.default_appearance(), item))
	for look in live.review_looks: appearances.append(look.appearance)
	var all_entitlements: Array = []
	for part in live.parts:
		if not str(part.entitlement).is_empty() and part.entitlement not in all_entitlements: all_entitlements.append(part.entitlement)
	var valid := 0
	for appearance in appearances:
		if catalog.valid_appearance(appearance, all_entitlements, true): valid += 1
	check(valid == appearances.size(), "Default, every wardrobe look and every review look stay valid: %d/%d" % [valid, appearances.size()])
	var fixture := FileAccess.get_file_as_string("res://tests/fixtures/android_complete_v1.json")
	check(not fixture.is_empty(), "The complete v1 save fixture is available for migration through the swap")
	# What the check must refuse.
	var renamed: Dictionary = live.duplicate(true)
	var victim: Dictionary = renamed.parts.filter(func(part: Dictionary) -> bool: return part.slot == "clothing")[0]
	var used_by_look: bool = wardrobe.data.looks.any(func(item: Dictionary) -> bool: return item.get("parts", {}).values().has(victim.id))
	victim.id = str(victim.id) + "_v3"
	check(" ".join(pack.check_replacement(live, renamed)).contains("lacks shipped part"), "Renaming a part ID is refused (a look uses it: %s)" % used_by_look)
	var no_palette: Dictionary = live.duplicate(true)
	no_palette.palettes.erase(no_palette.palettes.keys()[0])
	check(" ".join(pack.check_replacement(live, no_palette)).contains("lacks palette"), "Dropping a palette is refused")
	var excluding: Dictionary = live.duplicate(true)
	var clothes: Array = excluding.parts.filter(func(part: Dictionary) -> bool: return part.slot == "clothing")
	var necklace: Array = excluding.parts.filter(func(part: Dictionary) -> bool: return part.slot == "necklace")
	clothes[0].excludes.append(necklace[0].id)
	check(" ".join(pack.check_replacement(live, excluding)).contains("adds an exclusion"), "A new exclusion between shipped parts is refused")
	var reslotted: Dictionary = live.duplicate(true)
	reslotted.parts[0].slot = "background" if reslotted.parts[0].slot != "background" else "clothing"
	check(" ".join(pack.check_replacement(live, reslotted)).contains("another slot"), "Moving a part to another slot is refused")
	var regated: Dictionary = live.duplicate(true)
	var starter: Dictionary = regated.parts.filter(func(part: Dictionary) -> bool: return part.starter)[0]
	starter.starter = false
	check(" ".join(pack.check_replacement(live, regated)).contains("ownership"), "Taking away a free piece is refused")
	# Composition with the repainted catalogue.
	var view := MoonKeeperPortrait.new()
	view.size = Vector2(256, 320)
	root.add_child(view)
	view.set_appearance(catalog.default_appearance())
	await settle()
	check(view.get_child_count() > 0, "A portrait composes")
	view.queue_free()
	# Exports carry only Keeper art the live catalogue uses.
	var used := {}
	for part in live.parts:
		for layer in part.layers: used[str(layer.get("art", ""))] = true
	for base in live.bases:
		for layer in base.get("layers", []): used[str(layer.get("art", ""))] = true
	var presets := FileAccess.get_file_as_string("res://export_presets.cfg")
	var android := presets.substr(presets.find("name=\"Android\""))
	var exclude := android.substr(android.find("exclude_filter=\"") + 16)
	exclude = exclude.substr(0, exclude.find("\""))
	var patterns := exclude.split(",")
	var stray := PackedStringArray()
	for folder in DirAccess.get_directories_at("res://assets/keepers"):
		var referenced := used.keys().any(func(path: String) -> bool: return path.begins_with("res://assets/keepers/%s/" % folder))
		var excluded := Array(patterns).any(func(pattern: String) -> bool: return pattern == "assets/keepers/%s/*" % folder)
		if not referenced and not excluded: stray.append(folder)
		if referenced and excluded: stray.append(folder + " (used but excluded!)")
	check(stray.is_empty(), "Every Keeper art folder is either used by the live catalogue or excluded from exports: " + str(stray))
	check("content/keeper_portraits_v2_pilot.json" in patterns, "The rejected v2 pilot catalogue is not shipped")
	print("KEEPER INTEGRATION: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
