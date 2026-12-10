extends SceneTree

# A long evening in the Atelier with several Keepers: redo, two looks side by
# side, surprises to choose from, colours close to hand, a library at a
# glance, and saving a variation without touching the original.

const SAVE := "user://keeper-session-test.json"
var checks := 0
var failures := 0
var app: Control
var view: MoonKeeperView

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _initialize() -> void:
	call_deferred("run")

func settle(frames: int = 4) -> void:
	for frame in frames: await process_frame

func clean() -> void:
	for suffix in ["", ".bak", ".tmp", ".keeper-draft", ".keeper-draft.tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE + suffix))

func press(node_name: String) -> void:
	var button := app.find_child(node_name, true, false) as Button
	check(button != null and not button.disabled, "There is a working %s button" % node_name)
	if button != null and not button.disabled: button.pressed.emit()
	await settle()

func look() -> String:
	return JSON.stringify(view.draft.value.appearance, "", true)

func run() -> void:
	clean()
	root.size = Vector2i(540, 960)
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	root.add_child(app)
	await settle()
	app.close_overlay()
	view = app.atelier_view.keeper_view
	var palettes: Dictionary = app.atelier.keepers.data.palettes
	# --- A new Keeper, start to finish ---
	view.open_keeper("")
	await settle()
	var plain := look()
	check((app.find_child("KeeperRedo", true, false) as Button).disabled, "Nothing to redo at first")
	view.choose_color("hair_primary", palettes.rose)
	var rose := look()
	view.choose_color("cloth_primary", palettes.teal)
	var teal := look()
	await settle()
	await press("KeeperUndo")
	await press("KeeperUndo")
	check(look() == plain, "Undo goes back")
	await press("KeeperRedo")
	check(look() == rose, "Redo goes forward one step")
	await press("KeeperRedo")
	check(look() == teal, "and another")
	await press("KeeperUndo")
	view.choose_color("cloth_primary", palettes.moss)
	await settle()
	check((app.find_child("KeeperRedo", true, false) as Button).disabled, "Something new ends what could be redone")
	view.category("Colors")
	view.choose_channel("lip")
	await settle()
	var handy := app.find_child("KeeperHandyColours", true, false) as Control
	check(handy != null and handy.get_child_count() >= 3 and handy.get_child_count() <= 8, "Colours in use and chosen lately are close to hand")
	var wanted: String = JSON.stringify(palettes.moss)
	var before: int = view.draft.history.size()
	var offered := false
	for index in handy.get_child_count():
		if offered: break
		(app.find_child("KeeperHandy_%d" % index, true, false) as Button).pressed.emit()
		await settle()
		offered = JSON.stringify(view.draft.value.appearance.colors.lip) == wanted
	check(offered and view.draft.history.size() > before, "One tap uses them")
	view.draft.value.name = "Wren"
	view.save()
	await settle()
	var viewer: Node = app.overlay.find_child("KeeperViewer", true, false) if is_instance_valid(app.overlay) else null
	check(viewer != null and app.state.value.atelier.keeper_designs.size() == 1, "A first save opens the finished portrait")
	var wren := str(app.state.value.atelier.keeper_designs[0].id)
	for action in ["KeeperViewHang", "KeeperViewDuplicate", "KeeperViewRemove"]: check(app.overlay.find_child(action, true, false) != null, "%s is there too" % action)
	app.close_overlay()
	# --- Two looks ---
	var saved := JSON.stringify(app.atelier.keeper(wren).appearance, "", true)
	view.open_keeper(wren)
	view.choose_color("hair_primary", palettes.ink)
	view.compare()
	await settle()
	check(JSON.stringify(app.overlay.find_child("CompareOther", true, false).appearance, "", true) == saved, "Compare shows the Keeper as last saved")
	check(JSON.stringify(app.overlay.find_child("CompareSketch", true, false).appearance, "", true) == look(), "beside the sketch")
	var inky := look()
	await press("CompareAside")
	view.choose_color("hair_primary", palettes.lilac)
	var lilac := look()
	view.compare()
	await settle()
	check(JSON.stringify(app.overlay.find_child("CompareOther", true, false).appearance, "", true) == inky, "A look set aside is what it is compared with")
	await press("CompareBack")
	check(look() == inky and not is_instance_valid(app.overlay), "Going back wears it")
	view.undo()
	check(look() == lilac, "and Undo returns")
	check(JSON.stringify(app.atelier.keeper(wren).appearance, "", true) == saved, "Nothing is saved until Save")
	# --- Surprises ---
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var start: Dictionary = view.draft.value.appearance.duplicate(true)
	for scope in MoonKeeperView.SURPRISES:
		var rule: Dictionary = MoonKeeperView.SURPRISES[scope]
		var changed := 0
		for turn in 40:
			var offer := view.surprised(start, scope, rng)
			if not app.atelier.keeper_owned(offer): check(false, "A surprise is always a look that can be saved")
			if JSON.stringify(offer) != JSON.stringify(start): changed += 1
			if scope == "all": continue
			if offer.base != start.base or JSON.stringify(offer.colors.skin) != JSON.stringify(start.colors.skin): check(false, "%s leaves shape and skin alone" % scope)
			for slot in app.atelier.keepers.data.slots:
				if slot not in rule.slots and offer.parts.get(slot, "") != start.parts.get(slot, ""): check(false, "%s leaves %s alone" % [scope, slot])
			for key in MoonKeeperView.CHANNELS:
				if key not in rule.colors and JSON.stringify(offer.colors[key]) != JSON.stringify(start.colors[key]): check(false, "%s leaves %s alone" % [scope, key])
			if scope != "face" and JSON.stringify(offer.get("cosmetics", {})) != JSON.stringify(start.get("cosmetics", {})): check(false, "%s leaves makeup alone" % scope)
		check(changed >= 38, "%s is a surprise: %d of 40 differ" % [scope, changed])
	await press("KeeperSurprise")
	check(view.surprises.size() == 4 and look() == lilac, "Four looks to choose from, and nothing changed yet")
	await press("SurpriseScope_hair")
	check(view.surprise_scope == "hair" and app.overlay.find_child("SurprisePick_3", true, false) != null, "Only the hair, if that is all that should change")
	var second := JSON.stringify(view.surprises[1], "", true)
	await press("SurprisePick_1")
	check(look() == second and not is_instance_valid(app.overlay), "Tapping one wears it")
	view.undo()
	check(look() == lilac, "Undo takes it off")
	# --- A variation ---
	view.save_as_new()
	await settle()
	var records: Array = app.state.value.atelier.keeper_designs
	check(records.size() == 2 and JSON.stringify(app.atelier.keeper(wren).appearance, "", true) == saved and records[1].name == "Wren (new)", "A new Keeper beside an untouched original")
	app.close_overlay()
	while records.size() < MoonSaveStore.MAX_KEEPERS:
		var copy: Dictionary = records[1].duplicate(true)
		copy.id = "%032x" % (records.size() + 1000)
		copy.name = "Keeper %d" % records.size()
		records.append(copy)
	check(app.store.valid(app.state.value), "A full sketchbook is a valid save")
	view.open_keeper(wren)
	view.choose_color("hair_primary", palettes.cobalt)
	view.save_as_new()
	await settle()
	app.close_overlay()
	check(view.editing() and view.draft.value.id == wren and app.state.value.atelier.keeper_designs.size() == 64, "When the sketchbook is full the sketch stays open, still Wren's")
	view.leave("Atelier")
	await settle()
	# --- The library ---
	check(app.find_child("KeeperPictures", true, false) != null, "A large sketchbook opens as pictures")
	check(app.content.find_children("KeeperThumbOpen_*", "Button", true, false).size() == 64, "with everyone in it")
	await press("LibraryDetails")
	check(app.find_child("EditKeeper_" + wren, true, false) != null, "Details are one tap away")
	await press("LibraryPictures")
	await press("KeeperThumbOpen_" + wren)
	await press("KeeperViewRemove")
	check(app.overlay.find_child("KeeperLeaving", true, false) != null, "Removing shows who it is")
	await press("ConfirmDeleteKeeper")
	check(app.state.value.atelier.keeper_designs.size() == 63 and app.atelier.keeper(wren).is_empty(), "and removes only them")
	app.audio.stop_all()
	app.queue_free()
	await create_timer(0.4).timeout
	clean()
	print("KEEPER SESSION: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)
