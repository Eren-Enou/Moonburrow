extends SceneTree

# The provisional painted Atelier (content/keeper_portraits_painted.json,
# Playtest only), used the way a player uses it: every included piece is found
# as a button in the real editor, pressed, worn and drawn; nothing included is
# out of reach and nothing excluded is in it. Keepers made before it keep
# every byte. The game itself must not change.
#   ... -- --write   also writes docs/art-review/keeper-painted/access.json

const SAVE := "user://painted-atelier-test.json"
const CATALOGUE := "res://content/keeper_portraits_painted.json"
const REVIEW := "res://docs/art-review/keeper-painted/"
const EARLIER := "res://tests/fixtures/keepers_before_painted.json"
const TABS := {"rear_hair": "Hair", "front_hair": "Hair", "fringe": "Hair", "clothing": "Outfit", "background": "Backdrop",
	"head_feature": "Extras", "hair_clip": "Extras", "glasses": "Extras", "earrings": "Extras", "piercing": "Extras", "choker": "Extras", "necklace": "Extras"}

var checks := 0
var failures := 0
var app: Control
var view: MoonKeeperView
var catalogue: MoonKeeperCatalog
var access := {"heads": {}, "pieces": {}, "proportions": {}, "patterns": {}, "makeup": {}}

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _initialize() -> void:
	call_deferred("run")

func settle(frames: int = 2) -> void:
	for frame in frames: await process_frame

func clean() -> void:
	for file in DirAccess.get_files_at("user://"):
		if file.begins_with(SAVE.get_file()): DirAccess.remove_absolute(ProjectSettings.globalize_path("user://" + file))

func read(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(path))

func press(node_name: String) -> bool:
	var button := app.find_child(node_name, true, false) as Button
	if button == null or button.disabled or not button.is_visible_in_tree(): return false
	button.pressed.emit()
	await settle()
	return true

func open(seed: String = "") -> void:
	clean()
	if not seed.is_empty():
		var file := FileAccess.open(SAVE, FileAccess.WRITE)
		file.store_string(FileAccess.get_file_as_string(seed))
		file.close()
	await start()

func start() -> void:
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	root.add_child(app)
	await settle(4)
	app.close_overlay()
	view = app.atelier_view.keeper_view
	catalogue = app.atelier.keepers

func close() -> void:
	app.audio.stop_all()
	app.queue_free()
	await create_timer(0.4).timeout

func worn() -> Dictionary:
	return view.draft.value.appearance

# Drawn by the same portrait the player sees: no stand-in Keeper, every layer
# file there. Returns the layers.
func drawn(appearance: Dictionary) -> Array:
	var picture := MoonKeeperPortrait.new()
	picture.size = Vector2(400, 500)
	root.add_child(picture)
	picture.set_appearance(appearance)
	var layers: Array = picture.canvas.get_children().map(func(image: Node) -> Dictionary: return {"art": image.get_meta("source_art"), "mask": image.get_meta("dye_mask", ""), "order": image.get_meta("layer_order"), "amount": image.modulate.a, "there": image.texture != null and ResourceLoader.exists(image.get_meta("source_art"))})
	var good: bool = not picture.get_meta("fallback", true) and not layers.is_empty() and layers.all(func(layer: Dictionary) -> bool: return layer.there)
	picture.free()
	return layers if good else []

func reach(slot: String) -> void:
	if TABS.has(slot): await press("KeeperTab" + TABS[slot])
	else:
		await press("KeeperTabFace")
		await press("KeeperFeature_" + slot)

func run() -> void:
	root.size = Vector2i(540, 1200)
	# The vector catalogue that was live until Dec 24: the earlier Keepers wear it.
	var live := read("res://tests/fixtures/keeper_portraits_vector.json")
	var painted := read(CATALOGUE)
	var inventory := read(REVIEW + "inventory.json")
	check(JSON.stringify(MoonKeeperCatalog.shared_data(), "", true) == JSON.stringify(painted, "", true), "The game opens with the painted Atelier (Dec 24), the same as its working copy")
	for part in painted.parts:
		if not part.layers.is_empty(): check(str(part.name).trim_suffix(" (old art)").length() <= 22, "%s has a short name" % part.id)
	MoonKeeperCatalog.shared = painted
	await open()
	await pieces(inventory)
	await faces()
	await makeup()
	await dye()
	await evening()
	await close()
	await earlier(live)
	MoonKeeperCatalog.shared = {}
	clean()
	if "--write" in OS.get_cmdline_user_args() and failures == 0:
		var file := FileAccess.open(REVIEW + "access.json", FileAccess.WRITE)
		file.store_string(JSON.stringify(access, " ", false) + "\n")
		file.close()
	print("PAINTED ATELIER: %d checks; %d failures; %d pieces, %d heads, %d makeup styles reached" % [checks, failures, access.pieces.size(), access.heads.size(), access.makeup.size()])
	quit(1 if failures > 0 else 0)

func pieces(inventory: Dictionary) -> void:
	view.open_keeper("")
	await settle()
	check(catalogue.sizes_for(worn()).any(func(size: Dictionary) -> bool: return size.id == "larger" and size.parts == worn().parts), "A new Keeper begins with the Larger proportions")
	check(not drawn(worn()).is_empty() and not worn().has("cosmetics"), "And without makeup")
	for slot in inventory.pieces:
		await reach(slot)
		for item in inventory.pieces[slot]:
			var button := app.find_child("KeeperPart_" + item.id, true, false) as Button
			if item.state == "retired":
				check(button == null, item.id + " is retired, and not offered")
				continue
			if not check_button(button, item): continue
			await press("KeeperPart_" + item.id)
			var wears: bool = worn().parts.get(slot, "") == item.id
			var shown := drawn(worn())
			var own: Array = catalogue.entry("parts", item.id).layers.map(func(layer: Dictionary) -> String: return layer.art)
			check(wears, "Pressing %s puts it on" % item.id)
			check(own.all(func(art: String) -> bool: return shown.any(func(layer: Dictionary) -> bool: return layer.art == art)), "%s is drawn whole" % item.id)
			access.pieces[item.id] = {"name": item.name, "where": TABS.get(slot, "Face › " + str(MoonKeeperView.FEATURES.get(slot, slot))), "state": item.state, "owned": item.owned}
		if not catalogue.data.slots[slot].required and not catalogue.offered_parts(slot, worn().base).is_empty(): check(await press("KeeperNone_" + slot) and not worn().parts.has(slot), "%s comes off again" % slot)

func check_button(button: Button, item: Dictionary) -> bool:
	check(button != null, "%s can be chosen in the editor" % item.id)
	if button == null: return false
	check(button.text.contains(item.name) and (item.state != "old art" or button.text.contains("old art")), "%s says its name, and that it is old art if it is" % item.id)
	check(button.text.contains("locked") == (item.owned != "free"), "%s is locked only if it is earned" % item.id)
	return true

func faces() -> void:
	await press("KeeperTabFace")
	await press("KeeperFeature_shape")
	for base in catalogue.data.bases:
		check(await press("KeeperBase_" + base.id) and worn().base == base.id, base.name + " can be chosen")
		check(not drawn(worn()).is_empty(), base.name + " is drawn")
		access.heads[base.id] = base.name
	# Every family of features, at every size, on every head.
	for base in catalogue.data.bases:
		for trio in [["eyes_almond", "nose_soft", "mouth_smile"], ["eyes_round", "nose_broad_b3", "mouth_calm"], ["eyes_dreamy", "nose_soft", "mouth_calm"]]:
			var start_look: Dictionary = catalogue.default_appearance()
			start_look.base = base.id
			start_look.parts.merge({"eyes": trio[0], "nose": trio[1], "mouth": trio[2]}, true)
			view.wear(start_look)
			await settle()
			for size in catalogue.sizes_for(worn()):
				if JSON.stringify(size.parts) != JSON.stringify(worn().parts): check(await press("KeeperSize_" + size.id), "%s can be chosen" % size.name)
				check(not drawn(worn()).is_empty(), "%s, %s: drawn" % [base.name, size.name])
				access.proportions[size.id] = size.name
	check(access.proportions.size() == 3, "Delicate, Balanced and Larger are all offered: " + str(access.proportions.values()))

func makeup() -> void:
	view.wear(catalogue.default_appearance())
	await settle()
	await press("KeeperFeature_makeup")
	var eyes: Array = catalogue.offered_parts("eyes", worn().base).map(func(part: Dictionary) -> String: return part.id)
	var mouths: Array = catalogue.offered_parts("mouth", worn().base).map(func(part: Dictionary) -> String: return part.id)
	for kind in catalogue.data.cosmetics:
		check(await press("KeeperMakeupKind_" + kind), kind + " can be opened")
		for style in catalogue.data.cosmetics[kind].styles:
			check(await press("KeeperMakeupStyle_%s_%s" % [kind, style.id]) and worn().cosmetics[kind].style == style.id, style.name + " can be worn")
			var before: Dictionary = worn().cosmetics.duplicate(true)
			for amount in MoonKeeperView.MAKEUP_AMOUNTS:
				check(await press("KeeperMakeupAmount_%s_%s" % [kind, amount[0]]) and is_equal_approx(worn().cosmetics[kind].amount, amount[1]), "%s, %s" % [style.name, amount[0]])
			check(await press("KeeperMakeupColour_%s_teal" % kind) and worn().cosmetics[kind].color == catalogue.data.palettes.teal, style.name + " can be recoloured")
			for other in before:
				if other != kind: check(JSON.stringify(worn().cosmetics[other]) == JSON.stringify(before[other]), "%s leaves %s alone" % [kind, other])
			# On every face it is meant for, between the right layers.
			for id in (mouths if kind == "lipstick" else eyes):
				var face_look: Dictionary = worn().duplicate(true)
				face_look.parts["mouth" if kind == "lipstick" else "eyes"] = id
				var order: float = catalogue.data.cosmetics[kind].order
				var count: int = drawn(face_look).filter(func(layer: Dictionary) -> bool: return is_equal_approx(layer.order, order)).size()
				check(count == 1, "%s on %s" % [style.name, id])
			access.makeup[style.id] = catalogue.data.cosmetics[kind].name + " · " + style.name
	check(worn().cosmetics.size() == 5, "All five kinds worn at once")
	for kind in catalogue.data.cosmetics:
		await press("KeeperMakeupKind_" + kind)
		await press("KeeperMakeupStyle_%s_none" % kind)
	check(not worn().has("cosmetics"), "And all taken off again")

func dye() -> void:
	for part in catalogue.data.parts.filter(func(item: Dictionary) -> bool: return item.slot in ["rear_hair", "front_hair", "fringe"] and not item.layers.is_empty()):
		var look: Dictionary = catalogue.default_appearance()
		look.parts.erase("rear_hair")
		look.parts[part.slot] = part.id
		view.wear(look)
		view.category("Colors")
		view.choose_channel("hair_primary")
		await settle()
		for pattern in catalogue.data.hair_patterns:
			check(await press("KeeperPattern_" + pattern) or worn().hair_pattern == pattern, "%s can be dyed %s" % [part.id, pattern])
			var layers := drawn(worn())
			var masks: Array = layers.filter(func(layer: Dictionary) -> bool: return not layer.mask.is_empty())
			check(not layers.is_empty() and masks.is_empty() == (pattern == "solid") and masks.all(func(layer: Dictionary) -> bool: return ResourceLoader.exists(layer.mask)), "%s, %s: painted dye mask" % [part.id, pattern])
			access.patterns[pattern] = MoonKeeperView.PATTERN_NAMES[pattern]

# Save, edit, duplicate, Undo and Cancel, and a sketch left open.
func evening() -> void:
	var look: Dictionary = catalogue.data.review_looks[2].appearance.duplicate(true)
	view.wear(look)
	await settle()
	check(await press("SaveKeeper"), "Saved")
	var records: Array = app.state.value.atelier.keeper_designs
	check(records.size() == 1 and JSON.stringify(records[0].appearance.parts) == JSON.stringify(look.parts), "As it was drawn")
	var id: String = records[0].id
	view.refresh()
	await settle()
	await press("DuplicateKeeper_" + id)
	check(app.state.value.atelier.keeper_designs.size() == 2, "Duplicated")
	await press("EditKeeper_" + id)
	view.category("Hair")
	await settle()
	await press("KeeperPart_hair_astral_cascade")
	await press("KeeperUndo")
	check(worn().parts.rear_hair == look.parts.rear_hair, "Undo")
	await press("KeeperRedo")
	check(worn().parts.rear_hair == "hair_astral_cascade", "Redo")
	view.flush()
	await close()
	await start()
	check(view.sketch_waiting(), "An unfinished sketch is found again")
	view.resume_sketch()
	await settle()
	check(worn().parts.rear_hair == "hair_astral_cascade", "Just as it was left")
	view.draft.discard()
	view.refresh()
	await settle()
	check(JSON.stringify(app.atelier.keeper(id).appearance.parts) == JSON.stringify(look.parts), "And the saved Keeper is untouched")
	check(app.atelier.save_outfit("Painted", look).ok and app.atelier.hang_portrait(id, app.store.frames[0].id).ok, "Outfit kept, portrait hung")

# Keepers drawn before the paintings: every piece of theirs loads, is drawn,
# and is still written as it was.
func earlier(live: Dictionary) -> void:
	var before := read(EARLIER)
	var used := {}
	for record in before.atelier.keeper_designs:
		for id in record.appearance.parts.values(): used[id] = true
	for part in live.parts: check(used.has(part.id), "The earlier Keepers wear " + part.id)
	await open(EARLIER)
	check(app.store.writable, "The earlier sanctuary opens")
	for record in app.state.value.atelier.keeper_designs: check(not drawn(record.appearance).is_empty(), record.name + " is drawn")
	var fresh: Dictionary = catalogue.default_appearance()
	for outfit in app.atelier.outfits():
		var dressed: Dictionary = app.wardrobe.dress(fresh, outfit.parts, outfit.colors)
		var look: Dictionary = fresh.duplicate(true)
		look.parts = dressed.parts
		look.colors = dressed.colors
		check(not drawn(look).is_empty(), outfit.name + " can be worn by a new Keeper")
	for look in app.wardrobe.data.looks: check(not drawn(app.wardrobe.apply(fresh, look)).is_empty(), str(look.name) + " can be worn")
	check(app.atelier.save_keeper("", "New", "", fresh).ok, "A new Keeper joins them")
	var after := read(SAVE)
	for key in ["keeper_designs", "keeper_outfits", "portrait_displays"]:
		var kept: Variant = after.atelier[key].slice(0, before.atelier[key].size()) if after.atelier[key] is Array else after.atelier[key]
		check(JSON.stringify(kept, "", true) == JSON.stringify(before.atelier[key], "", true), "Saving leaves the earlier %s exactly as written" % key)
	await close()
