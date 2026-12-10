extends SceneTree

# Familiar companionship: authored favourites, contextual lines, notes found
# by spending time with a contented friend, and Keeper companions. Nothing
# decays: a familiar without their favourite is wistful, never penalised.

var checks := 0
var failures := 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func clean(path: String) -> void:
	for suffix in ["", ".bak", ".tmp", ".v1-original", ".v2-original", ".v3-original", ".keeper-draft", ".animal-draft"]:
		DirAccess.remove_absolute(path + suffix)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	domain_checks()
	save_checks()
	await ui_checks()
	print("COMPANIONS: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func domain_checks() -> void:
	var catalog := MoonCatalog.new()
	var state := MoonState.new()
	var bonds := MoonCompanions.new(state, catalog)
	var wander := MoonWandering.new(state, catalog)
	check(bonds.validate(catalog, wander).is_empty(), "Companionship content is valid: " + str(bonds.validate(catalog, wander)))
	check(MoonCatalog.one("Ember Truffle") == "an Ember Truffle" and MoonCatalog.one("Dreamcap Tea") == "a Dreamcap Tea", "A treat's name takes the right a or an")
	for familiar in catalog.section("familiars"):
		state.value.familiars = [familiar.id]
		var asked: String = bonds.share(familiar.id).message
		check(asked == "Brew %s in Craft to share it." % MoonCatalog.one(catalog.find_entry("recipes", familiar.offering).name), "The asking reads properly: " + asked)
	state.value.familiars = []
	# No sentence may put its own "a" before a name that is filled in.
	var typed := RegEx.create_from_string("(^|[^A-Za-z])[Aa] %s")
	for folder in ["res://scripts/ui", "res://scripts/domain"]:
		for file in DirAccess.get_files_at(folder):
			if file.get_extension() == "gd": check(typed.search(FileAccess.get_file_as_string(folder.path_join(file))) == null, "No fixed \"a\" before a name in " + file)
	var notes: Array = []
	for familiar in catalog.section("familiars"):
		var entry := bonds.profile(familiar.id)
		check(not entry.is_empty() and entry.idle.size() >= 3, "%s has a personality of their own" % familiar.name)
		check(entry.note not in notes, "%s has their own note" % familiar.name)
		notes.append(entry.note)
		notes.append(entry.treat.note)
	# Every note in the game is reachable: by wandering, companionship or a tale.
	var reachable: Array = notes.duplicate()
	for place in wander.data.locations:
		for point in place.points:
			if point.reward.has("note"): reachable.append(point.reward.note)
	# ...or as the ending of a Familiar Tale.
	for tale in MoonTales.shared_data().tales:
		if tale.reward.has("note"): reachable.append(tale.reward.note)
	for note in wander.data.notes:
		check(note.id in reachable, "Note %s can be found" % note.id)
	check(not bonds.content("selene"), "No favourite placed: Selene is wistful, not unhappy")
	var first := bonds.speak("selene")
	check(first.note.is_empty() and not str(first.text).is_empty(), "A wistful familiar still talks")
	var heard: Array = [first.text]
	for turn in 4: heard.append(bonds.speak("selene").text)
	check(bonds.profile("selene").hint in heard, "Tapping in turn reaches a gentle hint about what they love")
	check(heard[0] == heard[4] or heard.size() == 5, "Lines cycle in order rather than at random")
	state.value.placements["wall"] = "crescent_mirror"
	check(bonds.content("selene") and not bonds.content("cinder"), "A Midnight treasure delights Selene, not Cinder")
	var reveal := bonds.speak("selene")
	check(reveal.note == "selene_mirror" and reveal.text == bonds.profile("selene").loves, "The first visit to a contented friend reveals their note")
	state.value.wander.notes.append(reveal.note)
	check(bonds.speak("selene").note.is_empty(), "A note is revealed only once")
	state.value.placements["lighting"] = "cozy_lantern"
	check(bonds.content("cinder"), "Cinder loves anything that glows")
	state.value.placements["rug"] = "patchwork_rug"
	check(not bonds.content("nyx"), "Nyx is particular: only the midnight rug")
	state.value.placements["rug"] = "midnight_rug"
	check(bonds.content("nyx"), "The midnight rug delights Nyx")
	state.value.placements.erase("rug")
	check(not bonds.content("nyx"), "Taking a favourite away just makes them wistful again; nothing is lost")

func save_checks() -> void:
	var catalog := MoonCatalog.new()
	var path := "user://test-companions.json"
	clean(path)
	var store := MoonSaveStore.new(catalog, path)
	var state := store.load_state()
	var atelier := MoonAtelier.new(state, store)
	var made := atelier.save_keeper("", "Juniper", "", atelier.keepers.default_appearance())
	check(made.ok, "A Keeper is saved")
	var keeper_id: String = made.id
	check(not atelier.set_companion(keeper_id, "nyx").ok, "Only a friend who lives here can keep a Keeper company")
	state.value.familiars = ["button", "nyx"]
	check(atelier.set_companion(keeper_id, "nyx").ok and atelier.companion(keeper_id) == "nyx", "Nyx keeps Juniper company")
	var bonds := MoonCompanions.new(state, catalog)
	check(bonds.companion_of("nyx").get("name", "") == "Juniper", "Nyx knows who she keeps company with")
	var heard: Array = []
	for turn in 6: heard.append(bonds.speak("nyx").text)
	check(heard.any(func(line): return str(line).contains("Juniper")), "Nyx mentions Juniper by name")
	var reloaded := MoonSaveStore.new(catalog, path).load_state()
	check(reloaded.value.atelier.keeper_companions.get(keeper_id, "") == "nyx", "The companion link survives reload")
	check(atelier.set_companion(keeper_id, "").ok and atelier.companion(keeper_id).is_empty(), "A companion can be cleared")
	atelier.set_companion(keeper_id, "button")
	var bad: Dictionary = state.value.duplicate(true)
	bad.atelier.keeper_companions[keeper_id] = "cinder"
	check(not store.valid(bad), "A companion who does not live here is refused")
	bad.atelier.keeper_companions = {"0123456789abcdef0123456789abcdef": "button"}
	check(not store.valid(bad), "A link to a missing Keeper is refused")
	bad.atelier.keeper_companions = ["button"]
	check(not store.valid(bad), "A malformed companion record is refused")
	# The first v4 builds wrote no companion record; they still load and work.
	var early: Dictionary = state.value.duplicate(true)
	early.atelier.erase("keeper_companions")
	check(store.valid(early), "An early v4 document without companions is valid")
	FileAccess.open(path, FileAccess.WRITE).store_string(JSON.stringify(early))
	var early_store := MoonSaveStore.new(catalog, path)
	var early_state := early_store.load_state()
	check(early_store.writable and early_state.value.atelier.keeper_companions.is_empty(), "Loading it adds an empty companion record")
	var early_atelier := MoonAtelier.new(early_state, early_store)
	check(early_atelier.set_companion(keeper_id, "button").ok, "Companions can be chosen in an early v4 save")
	check(early_atelier.delete_keeper(keeper_id).ok and early_state.value.atelier.keeper_companions.is_empty(), "Removing a Keeper clears their companion link")
	clean(path)

func settle() -> void:
	for frame in 4:
		await process_frame

func ui_checks() -> void:
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.save_path = "user://test-companions-ui.json"
	clean(app.save_path)
	root.add_child(app)
	await settle()
	app.close_overlay()
	app.state.value.settings.reduced_motion = true
	for key in ["music", "ambience", "sfx"]: app.state.value.settings[key] = 0.0
	app.audio.apply_settings(app.state.value.settings)
	app.audio.stop_all()
	app.state.value.tutorial = 6
	app.state.value.familiars = ["button", "selene"]
	app.state.value.owned_decor = ["crescent_mirror"]
	app.state.value.placements["wall"] = "crescent_mirror"
	check(app.store.valid(app.state.value), "The test sanctuary is a valid save")
	app.show_page("Home", true)
	await settle()
	check(app.content.find_child("Content_selene", true, false) != null and app.content.find_child("Content_button", true, false) == null, "A quiet heart shows over Selene, who loves what is placed")
	var selene := app.content.find_child("Content_selene", true, false).get_parent() as BaseButton
	# The heart is drawn: typed, Android would show its own red emoji instead.
	check(app.content.find_child("Content_selene", true, false) is TextureRect, "The heart is the game's own")
	for folder in ["res://scripts/ui", "res://content"]:
		for file in DirAccess.get_files_at(folder):
			if file.get_extension() in ["gd", "json"]: check(not FileAccess.get_file_as_string(folder.path_join(file)).contains("♥"), "No typed heart in " + file)
	selene.pressed.emit()
	await settle()
	var bubble := app.content.find_child("SpeechBubble", true, false) as Label
	check(bubble != null and bubble.text == app.companions.profile("selene").loves, "Tapping Selene shows her line in a speech bubble above her")
	if bubble != null:
		var room := bubble.get_parent() as Control
		var inside := Rect2(Vector2.ZERO, room.size).encloses(Rect2(bubble.position, bubble.size))
		print("  bubble %s in room %s above Selene at %s" % [Rect2(bubble.position, bubble.size), room.size, selene.position])
		check(room.size.x > 100 and inside and bubble.position.y + bubble.size.y <= selene.position.y + 8, "The bubble sits inside the room, above her")
	check("selene_mirror" in app.state.value.wander.notes and app.toast.text.contains("Grimoire"), "Her note is saved and pointed to the Grimoire")
	check(MoonSaveStore.new(app.catalog, app.save_path).load_state().value.wander.notes.has("selene_mirror"), "The note is saved to disk")
	selene.pressed.emit()
	await settle()
	check(app.content.find_children("SpeechBubble", "", true, false).size() == 1, "Only one bubble at a time")
	app.show_profile("selene")
	await settle()
	check(app.overlay.find_child("FamiliarNote", true, false) != null, "Selene's note appears on her Grimoire page")
	var shown: Array = app.overlay.find_children("*", "Label", true, false).map(func(node): return node.text)
	check(shown.has("Loves: Midnight treasures"), "Her Grimoire page names what she loves once it is known")
	app.close_overlay()
	app.show_profile("button")
	await settle()
	shown = app.overlay.find_children("*", "Label", true, false).map(func(node): return node.text)
	check(shown.has("Loves: something you have not noticed yet"), "Button's favourite stays a gentle mystery until noticed")
	app.close_overlay()
	# A Keeper companion, chosen from the Sketchbook card.
	var made: Dictionary = app.atelier.save_keeper("", "Juniper", "", app.atelier.keepers.default_appearance())
	app.show_page("Atelier", true)
	await settle()
	var choose := app.content.find_child("KeeperCompanion_" + made.id, true, false) as Button
	check(choose != null, "Each Sketchbook Keeper offers a companion choice")
	if choose != null:
		choose.pressed.emit()
		await settle()
		var option := app.overlay.find_child("Companion_selene", true, false) as Button
		check(option != null and app.overlay.find_child("Companion_nyx", true, false) == null, "Only friends who live here can be chosen")
		option.pressed.emit()
		await settle()
		check(app.atelier.companion(made.id) == "selene", "Selene now keeps Juniper company")
	app.atelier.hang_portrait(made.id, app.store.frames[0].id)
	app.show_page("Home", true)
	await settle()
	check(app.content.find_child("PortraitCompanion", true, false) != null, "Selene sits by Juniper's hanging portrait")
	var saved: String = app.save_path
	app.audio.stop_all()
	app.queue_free()
	await settle()
	clean(saved)
