extends SceneTree

# Independent Keeper makeup (eyeliner, eyeshadow, lashes, blush, lipstick),
# per the art workstream's MAKEUP_INTERFACE.md. No painted makeup is
# approved, so synthetic stand-ins (the playtest rehearsal's) are used here.
# Covered: the live game shows nothing new; validation of catalogue and
# appearance; layer order and fit; amount and colour applied at runtime from
# one source; the CPU twin; saves, the v4 rule, outfits, duplicates, drafts;
# the Face tab. The GPU half is checked on the phone (playtest rehearsal).

const Entry := preload("res://tests/android_playtest_entry.gd")

var checks := 0
var failures := 0
var live: Dictionary
var synthetic: Dictionary
const STYLES := {"shadow": "soft_wash", "blush": "rosy", "liner": "wing", "lashes": "flutter", "lipstick": "satin"}

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func clean(path: String) -> void:
	for suffix in ["", ".bak", ".tmp", ".v1-original", ".v2-original", ".v3-original", ".v4-original", ".keeper-draft", ".animal-draft", ".atelier-draft"]:
		DirAccess.remove_absolute(path + suffix)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	# The makeup contract is proved on the vector catalogue that was live until
	# Dec 24 (no makeup of its own) with synthetic makeup; the painted
	# catalogue, live since, is checked at the end and worn style by style in
	# painted_atelier_test.
	live = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/keeper_portraits_vector.json"))
	MoonKeeperCatalog.shared = live
	synthetic = Entry.synthetic_makeup(live)
	live_checks()
	catalogue_checks()
	appearance_checks()
	layer_checks()
	math_checks()
	MoonKeeperCatalog.shared = synthetic
	MoonKeeperPortrait.synthetic_textures = Entry.synthetic_makeup_texture
	portrait_checks()
	save_checks()
	await ui_checks()
	MoonKeeperCatalog.shared = {}
	var painted := MoonKeeperCatalog.new()
	check(painted.cosmetic_kinds().size() == 5 and painted.validate().is_empty(), "The live painted catalogue's makeup library validates: " + str(painted.cosmetic_kinds()))
	check(not painted.default_appearance().has("cosmetics"), "The painted free Keeper wears no makeup")
	print("MAKEUP: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func registry(data: Dictionary) -> MoonKeeperCatalog:
	var result := MoonKeeperCatalog.new()
	result.data = data
	return result

func made_up(amount: float = 0.65, eyes: String = "eyes_soft", mouth: String = "mouth_smile") -> Dictionary:
	var appearance: Dictionary = registry(synthetic).default_appearance()
	appearance.parts.eyes = eyes
	appearance.parts.mouth = mouth
	appearance["cosmetics"] = {}
	for kind in STYLES: appearance.cosmetics[kind] = {"style": STYLES[kind], "color": [0.6, 0.2, 0.4, 1.0], "amount": amount}
	return appearance

func live_checks() -> void:
	var keepers := registry(live)
	check(keepers.cosmetic_kinds().is_empty(), "The live catalogue defines no makeup yet, so nothing new shows")
	check(not keepers.default_appearance().has("cosmetics"), "The free Keeper wears no makeup")
	check(keepers.validate().is_empty(), "The live catalogue stays valid: " + str(keepers.validate()))
	var wearing := made_up()
	check(not keepers.valid_appearance(wearing, []), "Makeup the catalogue does not define is refused")

func broken(change: Callable) -> PackedStringArray:
	var data: Dictionary = synthetic.duplicate(true)
	change.call(data)
	return registry(data).validate()

func catalogue_checks() -> void:
	var keepers := registry(synthetic)
	check(keepers.validate().is_empty(), "The synthetic makeup catalogue is valid: " + str(keepers.validate()))
	check(keepers.cosmetic_kinds() == ["shadow", "blush", "liner", "lashes", "lipstick"], "All five kinds are offered, in a fixed order")
	var cases := {
		"an unknown kind": func(d: Dictionary) -> void: d.cosmetics["glitter"] = d.cosmetics.blush.duplicate(true),
		"a kind without a name": func(d: Dictionary) -> void: d.cosmetics.blush.erase("name"),
		"an order out of range": func(d: Dictionary) -> void: d.cosmetics.blush.order = 2000,
		"an unknown tint": func(d: Dictionary) -> void: d.cosmetics.blush["tint"] = "screen",
		"a translucent default colour": func(d: Dictionary) -> void: d.cosmetics.blush.default_color = [1, 0, 0, 0.5],
		"duplicate style ids": func(d: Dictionary) -> void: d.cosmetics.blush.styles.append(d.cosmetics.blush.styles[0].duplicate()),
		"a style without art": func(d: Dictionary) -> void: d.cosmetics.blush.styles[0].erase("art"),
		"missing art": func(d: Dictionary) -> void: d.cosmetics.blush.styles[0].art = "res://assets/keepers/makeup/none.png",
		"art outside the game": func(d: Dictionary) -> void: d.cosmetics.blush.styles[0].art = "user://blush.png",
		"lipstick without masks": func(d: Dictionary) -> void: d.cosmetics.lipstick.styles[0].erase("masks"),
		"a mask for an unknown mouth": func(d: Dictionary) -> void: d.cosmetics.lipstick.styles[0].masks["mouth_beak"] = "synthetic://lips",
		"a mask for a part that is not a mouth": func(d: Dictionary) -> void: d.cosmetics.lipstick.styles[0].masks["eyes_soft"] = "synthetic://lips",
		"liner fitted to unknown eyes": func(d: Dictionary) -> void: d.cosmetics.liner.styles[0].eyes.append("eyes_cat"),
		"the free Keeper wearing makeup": func(d: Dictionary) -> void: d.default_appearance["cosmetics"] = {"blush": {"style": "rosy", "color": [1, 0, 0, 1], "amount": 0.5}},
	}
	for label in cases:
		check(not broken(cases[label]).is_empty(), "Validation catches " + label)

func appearance_checks() -> void:
	var keepers := registry(synthetic)
	check(keepers.valid_appearance(keepers.default_appearance(), []), "No makeup is valid")
	check(keepers.valid_appearance(made_up(), []), "All five kinds together are valid")
	var none := made_up()
	none.cosmetics = {}
	check(keepers.valid_appearance(none, []), "An empty makeup record is valid")
	var cases := {
		"not an object": func(a: Dictionary) -> void: a.cosmetics = [],
		"an unknown kind": func(a: Dictionary) -> void: a.cosmetics["glitter"] = a.cosmetics.blush.duplicate(),
		"an unknown style": func(a: Dictionary) -> void: a.cosmetics.blush.style = "sunburn",
		"a style of another kind": func(a: Dictionary) -> void: a.cosmetics.blush.style = "wing",
		"a colour of three numbers": func(a: Dictionary) -> void: a.cosmetics.blush.color = [1, 0, 0],
		"a translucent colour": func(a: Dictionary) -> void: a.cosmetics.blush.color = [1, 0, 0, 0.5],
		"a colour over one": func(a: Dictionary) -> void: a.cosmetics.blush.color = [2, 0, 0, 1],
		"a NaN colour": func(a: Dictionary) -> void: a.cosmetics.blush.color = [NAN, 0, 0, 1],
		"an amount over one": func(a: Dictionary) -> void: a.cosmetics.blush.amount = 1.5,
		"a negative amount": func(a: Dictionary) -> void: a.cosmetics.blush.amount = -0.1,
		"a NaN amount": func(a: Dictionary) -> void: a.cosmetics.blush.amount = NAN,
		"an infinite amount": func(a: Dictionary) -> void: a.cosmetics.blush.amount = INF,
		"an amount as text": func(a: Dictionary) -> void: a.cosmetics.blush.amount = "0.5",
		"a missing amount": func(a: Dictionary) -> void: a.cosmetics.blush.erase("amount"),
		"an extra key": func(a: Dictionary) -> void: a.cosmetics.blush["opacity"] = 1,
		"an entry that is not an object": func(a: Dictionary) -> void: a.cosmetics.blush = "rosy",
	}
	for label in cases:
		var appearance := made_up()
		cases[label].call(appearance)
		check(not keepers.valid_appearance(appearance, []), "Makeup with %s is refused" % label)
	var whole := made_up()
	whole.cosmetics.blush.amount = 1
	check(keepers.valid_appearance(whole, []), "A whole-number amount (as JSON may read it) is valid")

func layer_checks() -> void:
	var keepers := registry(synthetic)
	var plain: Dictionary = keepers.default_appearance()
	var legacy := registry(live).layers(plain)
	check(JSON.stringify(keepers.layers(plain)) == JSON.stringify(legacy), "Without makeup the layer stack is exactly the legacy one")
	check(JSON.stringify(keepers.layers(made_up(0.0))) == JSON.stringify(legacy), "Makeup at zero draws nothing: exactly the legacy stack")
	var stack := keepers.layers(made_up())
	var cosmetic := stack.filter(func(c: Dictionary) -> bool: return c.has("cosmetic"))
	check(cosmetic.size() == 5, "All five kinds draw one layer each")
	check(stack.size() == legacy.size() + 5, "Makeup only adds layers; no feature is removed")
	var orders := stack.map(func(c: Dictionary) -> float: return float(c.order))
	var sorted := orders.duplicate()
	sorted.sort()
	check(orders == sorted, "The stack stays in ascending order")
	var mouth_art: Array = keepers.entry("parts", "mouth_smile").layers.map(func(l: Dictionary) -> String: return l.art)
	var mouth_orders: Array = stack.filter(func(c: Dictionary) -> bool: return c.art in mouth_art).map(func(c: Dictionary) -> float: return float(c.order))
	var lips: Dictionary = cosmetic.filter(func(c: Dictionary) -> bool: return c.cosmetic == "lipstick")[0]
	check(lips.order > mouth_orders.min() and lips.order < mouth_orders.max(), "Lipstick sits over the lip colour and under the mouth's line art")
	check(lips.art == "synthetic://lips" and lips.channel == "" and not lips.hair_pattern, "A makeup layer uses no Keeper colour channel")
	var round_fangs := keepers.layers(made_up(1.0, "eyes_round", "mouth_fangs")).filter(func(c: Dictionary) -> bool: return c.has("cosmetic")).map(func(c: Dictionary) -> String: return c.cosmetic)
	check("liner" not in round_fangs and "lipstick" not in round_fangs, "Liner and lipstick without a fitting shape draw nothing")
	check("shadow" in round_fangs and "blush" in round_fangs and "lashes" in round_fangs, "Other kinds still draw on those features")
	check(keepers.valid_appearance(made_up(1.0, "eyes_round", "mouth_fangs"), []), "An unfitting choice stays valid and saved, to return with a fitting feature")
	var twice := keepers.layers(made_up())
	check(JSON.stringify(twice) == JSON.stringify(stack), "Building the stack again gives the same result (nothing accumulates)")

func math_checks() -> void:
	var image := Entry.synthetic_makeup_image("synthetic://blush")
	var faded := MoonPortraitTint.faded(image, 0.5)
	var centre := Vector2i(195, 326)
	check(image.get_pixel(centre.x, centre.y).a > 0.99 and absf(faded.get_pixel(centre.x, centre.y).a - 0.5) < 0.01, "Half an amount halves the layer's alpha")
	var zero := MoonPortraitTint.faded(image, 0.0)
	var any_visible := false
	for y in range(300, 350):
		for x in range(170, 220):
			if zero.get_pixel(x, y).a > 0.0: any_visible = true
	check(not any_visible, "Amount zero leaves nothing to blend")
	check(MoonPortraitTint.faded(image, 1.0).get_data() == image.get_data(), "Full amount leaves the source untouched")
	var chosen := Color(0.6, 0.2, 0.4)
	var tinted := MoonPortraitTint.tinted(image, chosen, Color.WHITE, 0, true)
	var pixel := tinted.get_pixel(centre.x, centre.y)
	check(absf(pixel.r - chosen.r) < 0.02 and absf(pixel.g - chosen.g) < 0.02 and absf(pixel.b - chosen.b) < 0.02, "Mid-grey makeup becomes exactly the chosen colour (ramp)")
	check(image.get_pixel(centre.x, centre.y) == Entry.synthetic_makeup_image("synthetic://blush").get_pixel(centre.x, centre.y), "Tinting never changes the registered source")

func portrait_checks() -> void:
	var view := MoonKeeperPortrait.new()
	view.size = Vector2(256, 320)
	view.set_appearance(made_up(0.4))
	var layers := view.canvas.get_children().filter(func(n: Node) -> bool: return n.has_meta("cosmetic"))
	check(layers.size() == 5, "The portrait draws five makeup layers")
	var all_right := true
	for layer: TextureRect in layers:
		var material := layer.material as ShaderMaterial
		var colour: Color = material.get_shader_parameter("primary_color")
		if absf(layer.modulate.a - 0.4) > 0.001 or material.get_shader_parameter("tint_mode") != 1 or not colour.is_equal_approx(Color(0.6, 0.2, 0.4, 1.0)) or layer.texture == null: all_right = false
	check(all_right, "Each makeup layer is tinted by its colour and faded by its amount at runtime")
	var count := view.canvas.get_child_count()
	view.set_appearance(made_up(0.4))
	view.set_appearance(made_up(0.9))
	var live_children := view.canvas.get_children().filter(func(n: Node) -> bool: return not n.is_queued_for_deletion())
	check(live_children.size() == count, "Redrawing replaces the layers; nothing accumulates")
	view.free()

func keeper_record(appearance: Dictionary) -> Dictionary:
	return {"id": "0123456789abcdef0123456789abcdef", "name": "Lumen", "notes": "", "revision": 1, "appearance": appearance}

func save_checks() -> void:
	var catalog := MoonCatalog.new()
	var path := "user://test-makeup.json"
	clean(path)
	var store := MoonSaveStore.new(catalog, path)
	var state := store.load_state()
	var atelier := MoonAtelier.new(state, store)
	var saved := atelier.save_keeper("", "Lumen", "", made_up(0.35))
	check(saved.ok, "A Keeper wearing makeup saves: " + str(saved.get("message", "")))
	var id: String = saved.get("id", "")
	var reloaded := MoonSaveStore.new(catalog, path).load_state()
	var record: Dictionary = {}
	for item in reloaded.value.atelier.keeper_designs:
		if item.id == id: record = item
	check(not record.is_empty() and JSON.stringify(record.appearance.cosmetics) == JSON.stringify(made_up(0.35).cosmetics), "Makeup survives closing and reopening the game exactly")
	var bad := made_up()
	bad.cosmetics.blush.amount = NAN
	check(not atelier.save_keeper("", "Bad", "", bad).ok, "A Keeper with invalid makeup is never saved")
	# Editing: change one kind's amount; the rest stay.
	var edited: Dictionary = record.appearance.duplicate(true)
	edited.cosmetics.lipstick.amount = 1.0
	edited.cosmetics.erase("lashes")
	check(atelier.save_keeper(id, "Lumen", "", edited, int(record.revision)).ok, "Editing one kind saves")
	var after := atelier.keeper(id)
	check(after.appearance.cosmetics.lipstick.amount == 1.0 and not after.appearance.cosmetics.has("lashes") and after.appearance.cosmetics.blush.amount == 0.35, "Each kind keeps its own amount; removing one leaves the others")
	var copy := atelier.duplicate_keeper(id)
	check(copy.ok and JSON.stringify(atelier.keeper(copy.id).appearance.cosmetics) == JSON.stringify(after.appearance.cosmetics), "A duplicate keeps the same makeup")
	# Outfits carry clothes and colours only; makeup stays the Keeper's own.
	var outfit := MoonWardrobe.new().capture(after.appearance)
	check(not outfit.has("cosmetics") and not JSON.stringify(outfit).contains("satin"), "An outfit never captures makeup")
	var dressed: Dictionary = after.appearance.duplicate(true)
	var worn: Dictionary = MoonWardrobe.new().dress(after.appearance, outfit.parts, outfit.colors)
	dressed.parts = worn.parts
	dressed.colors = worn.colors
	check(JSON.stringify(dressed.cosmetics) == JSON.stringify(after.appearance.cosmetics), "Wearing an outfit keeps the Keeper's makeup")
	# A v4 document never carries makeup; a v4 one without it migrates.
	var v4: Dictionary = reloaded.value.duplicate(true)
	v4.version = 4
	v4.erase("tales")
	check(not store.valid_version(v4, 4), "A v4 document carrying makeup is refused")
	for item in v4.atelier.keeper_designs: item.appearance.erase("cosmetics")
	check(store.valid_version(v4, 4), "The same document without makeup is a valid v4")
	clean(path)

func settle() -> void:
	for frame in 4:
		await process_frame

func press(app: Control, node_name: String) -> bool:
	var target: Node = app.find_child(node_name, true, false)
	if not target is Button or target.disabled: return false
	target.pressed.emit()
	return true

func ui_checks() -> void:
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.save_path = "user://test-makeup-ui.json"
	clean(app.save_path)
	root.add_child(app)
	await settle()
	app.close_overlay()
	app.state.value.settings.reduced_motion = true
	for key in ["music", "ambience", "sfx"]: app.state.value.settings[key] = 0.0
	app.audio.apply_settings(app.state.value.settings)
	app.audio.stop_all()
	app.state.value.tutorial = 6
	app.store.save(app.state)
	var keeper_view: MoonKeeperView = app.atelier_view.keeper_view
	app.show_page("Atelier", true)
	await settle()
	check(press(app, "CreateKeeper"), "Start a new Keeper")
	await settle()
	check(press(app, "KeeperTabFace"), "Open the Face tab")
	await settle()
	check(press(app, "KeeperFeature_makeup"), "The Face tab lists makeup among its features")
	await settle()
	check(app.content.find_child("KeeperMakeup", true, false) != null, "The Face tab offers makeup when the catalogue has styles")
	check(not keeper_view.draft.value.appearance.has("cosmetics"), "A new Keeper starts with none")
	check(press(app, "KeeperMakeupKind_blush"), "Choose blush")
	await settle()
	check(press(app, "KeeperMakeupStyle_blush_rosy"), "Choose a blush style")
	await settle()
	var worn: Dictionary = keeper_view.draft.value.appearance.get("cosmetics", {}).get("blush", {})
	check(worn.get("style", "") == "rosy" and worn.amount == 0.65, "Blush is on at a medium amount, in its default colour")
	check(press(app, "KeeperMakeupAmount_blush_Light"), "Choose a light amount")
	await settle()
	check(is_equal_approx(keeper_view.draft.value.appearance.cosmetics.blush.amount, 0.35), "The amount changes alone")
	var swatch: Array = app.content.find_children("KeeperMakeupColour_blush_*", "Button", true, false)
	check(not swatch.is_empty(), "Makeup colours are offered")
	if not swatch.is_empty():
		swatch[1].pressed.emit()
		await settle()
		check(keeper_view.draft.value.appearance.cosmetics.blush.amount == 0.35 and str(keeper_view.draft.value.appearance.cosmetics.blush.color) != str(synthetic.cosmetics.blush.default_color), "The colour changes alone")
	var preview: Array = app.find_children("*", "MoonKeeperPortrait", true, false)
	var shown := false
	for view: MoonKeeperPortrait in preview:
		if view.canvas.get_children().any(func(n: Node) -> bool: return n.get_meta("cosmetic", "") == "blush"): shown = true
	check(shown, "The live preview shows the blush")
	check(press(app, "KeeperMakeupKind_lipstick") and true, "Choose lipstick")
	await settle()
	keeper_view.edit(func(a: Dictionary) -> void: a.parts.mouth = "mouth_fangs")
	await settle()
	check(press(app, "KeeperMakeupStyle_lipstick_satin"), "Choose a lipstick style")
	await settle()
	check(app.content.find_child("KeeperMakeupUnfit", true, false) != null, "A style without a shape for this mouth says so, and stays chosen")
	keeper_view.undo()
	await settle()
	check(not keeper_view.draft.value.appearance.cosmetics.has("lipstick"), "Undo takes makeup back off")
	check(press(app, "KeeperMakeupKind_blush") and true, "Back to blush")
	await settle()
	check(press(app, "KeeperMakeupStyle_blush_none"), "Choose no blush")
	await settle()
	check(not keeper_view.draft.value.appearance.has("cosmetics"), "With every kind off, the recipe has no makeup at all (the legacy appearance)")
	# The live catalogue shows no makeup section.
	MoonKeeperCatalog.shared = live
	keeper_view.domain.keepers.data = live
	app.show_page("Atelier", true)
	await settle()
	check(app.content.find_child("KeeperMakeup", true, false) == null, "With no styles defined, the Face tab is unchanged")
	keeper_view.domain.keepers.data = synthetic
	keeper_view.draft.discard()
	app.audio.stop_all()
	app.queue_free()
	await settle()
	clean("user://test-makeup-ui.json")
