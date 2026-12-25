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
	var recoloured: Dictionary = live.duplicate(true)
	var tinted: Dictionary = recoloured.parts.filter(func(part: Dictionary) -> bool: return not MoonKeeperPackCheck.channels_of(part).is_empty() and part.slot == "clothing")[0]
	for layer in tinted.layers: layer.channel = ""
	check(" ".join(pack.check_replacement(live, recoloured)).contains("drops a colour channel"), "Losing a piece's recolour channel is refused")
	var unpatterned: Dictionary = live.duplicate(true)
	var hair: Dictionary = unpatterned.parts.filter(func(part: Dictionary) -> bool: return MoonKeeperPackCheck.patterned(part))[0]
	for layer in hair.layers: layer.hair_pattern = false
	check(" ".join(pack.check_replacement(live, unpatterned)).contains("hair-pattern"), "Losing a hair-pattern layer is refused")
	var reentitled: Dictionary = live.duplicate(true)
	var crafted: Dictionary = reentitled.parts.filter(func(part: Dictionary) -> bool: return not str(part.entitlement).is_empty())[0]
	crafted.entitlement = str(crafted.entitlement) + "_v3"
	check(" ".join(pack.check_replacement(live, reentitled)).contains("ownership"), "Renaming an entitlement is refused")
	# Saved Keepers and saved outfits, with independent recolours, survive
	# the repaint: every look worn in odd colours, captured to the rail.
	var odd := [0.12, 0.81, 0.33, 1.0]
	var outfits: Array = []
	var keepers_ok := 0
	for item in wardrobe.data.looks:
		var worn: Dictionary = wardrobe.apply(catalog.default_appearance(), item)
		for channel in wardrobe.data.outfit_channels: worn.colors[channel] = odd.duplicate()
		if catalog.valid_appearance(worn, all_entitlements, true): keepers_ok += 1
		var record: Dictionary = wardrobe.capture(worn)
		record["id"] = ("%032x" % outfits.size())
		record["name"] = str(item.name)
		outfits.append(record)
	check(keepers_ok == wardrobe.data.looks.size(), "Every look, recoloured, stays a valid saved Keeper after the repaint: %d/%d" % [keepers_ok, wardrobe.data.looks.size()])
	wardrobe.keepers.data = painted
	check(wardrobe.valid_outfits(outfits.slice(0, MoonWardrobe.MAX_OUTFITS), all_entitlements), "Saved outfits stay valid after the repaint")
	wardrobe.keepers.data = live
	# Composition with the repainted catalogue.
	var view := MoonKeeperPortrait.new()
	view.size = Vector2(256, 320)
	root.add_child(view)
	view.set_appearance(catalog.default_appearance())
	await settle()
	check(view.get_child_count() > 0, "A portrait composes")
	check(not view.get_meta("fallback", true), "A valid recipe is drawn as itself")
	# Errors stay visible but safe: an undrawable recipe shows the default
	# Keeper, marked; a missing layer file shows the fallback emblem.
	var broken: Dictionary = catalog.default_appearance()
	broken.parts["clothing"] = "no_such_piece"
	view.set_appearance(broken)
	await settle()
	check(view.get_meta("fallback", false) and view.canvas.get_child_count() > 0, "An undrawable recipe falls back to a visible default Keeper")
	var missing := MoonKeeperPortrait.new()
	missing.registry.data = live.duplicate(true)
	var first: Dictionary = missing.registry.data.parts.filter(func(part: Dictionary) -> bool: return part.slot == "clothing")[0]
	first.layers[0].art = "res://assets/keepers/does-not-exist.png"
	var wearing: Dictionary = missing.registry.default_appearance()
	wearing.parts["clothing"] = first.id
	missing.size = Vector2(256, 320)
	root.add_child(missing)
	missing.set_appearance(wearing)
	await settle()
	var emblem: Array = missing.canvas.get_children().filter(func(node: Node) -> bool: return node.get_meta("source_art", "") == "res://assets/keepers/does-not-exist.png")
	check(emblem.size() == 1 and (emblem[0] as TextureRect).texture != null, "A missing layer file draws a visible fallback emblem, not a crash or a hole")
	missing.queue_free()
	view.queue_free()
	# A pack must name every field the portrait reads, and fields this app
	# does not draw yet are reported rather than silently trusted.
	check(MoonKeeperPackCheck.unsupported_fields(live).is_empty(), "The live catalogue uses only fields this app draws")
	var masked: Dictionary = live.duplicate(true)
	masked.parts[0].layers[0]["makeup_level"] = 0.5
	check(" ".join(MoonKeeperPackCheck.unsupported_fields(masked)).contains("makeup_level (1 layers)"), "A field this app does not draw yet is reported, not trusted")
	var bare: Dictionary = live.duplicate(true)
	bare.parts[0].layers[0].erase("hair_pattern")
	var bare_catalog := MoonKeeperCatalog.new()
	bare_catalog.data = bare
	check(" ".join(bare_catalog.validate()).contains("lacks art, channel or hair_pattern"), "A layer without hair_pattern is refused at validation, not at draw time")
	var loose: Dictionary = live.duplicate(true)
	loose.parts[0].layers[0].channel = ""
	loose.parts[0].layers[0].hair_pattern = true
	bare_catalog.data = loose
	check(" ".join(bare_catalog.validate()).contains("needs a colour channel"), "A hair-pattern layer without a colour channel is refused")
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
	for line in presets.split("\n"):
		# Dec 24: the painted Atelier is the live game. The retired vector art and
		# the painted catalogue's working copy stay out of every export.
		if line.begins_with("exclude_filter="): check(line.contains(",assets/keepers/pilot-v1/*,") and line.contains("content/keeper_portraits_painted.json") and not line.contains("assets/keepers/pilot-v3/*"), "Every export carries the painted Atelier and neither the retired vector art nor the working copy")
	print("KEEPER INTEGRATION: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
