extends SceneTree

# The Moon Journal: optional projects with flexible ideas, several open at
# once, finished by choice, with permanent rewards and no grading.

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
	print("JOURNAL: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func keeper(colors: Dictionary) -> Dictionary:
	var appearance := MoonKeeperCatalog.new().default_appearance()
	# Neutral grey everywhere, so only the colours under test count.
	for channel in appearance.colors: appearance.colors[channel] = [0.5, 0.5, 0.5, 1.0]
	for channel in colors: appearance.colors[channel] = colors[channel]
	return appearance

func domain_checks() -> void:
	var catalog := MoonCatalog.new()
	var state := MoonState.new()
	var bonds := MoonCompanions.new(state, catalog)
	var journal := MoonJournal.new(state, catalog, bonds)
	var wander := MoonWandering.new(state, catalog)
	check(journal.validate(catalog, wander).is_empty(), "Journal content is valid: " + str(journal.validate(catalog, wander)))
	check(journal.data.projects.size() >= 8, "At least eight projects")
	for item in journal.data.projects:
		check(int(item.need) < item.ideas.size(), "%s can be finished in more than one way" % item.name)
	# A finished project never speaks of a friend who may not be home yet.
	var everyone: Array = catalog.section("familiars").map(func(entry: Dictionary) -> String: return str(entry.id))
	for item in journal.data.projects:
		for entry in catalog.section("familiars"):
			if int(item.get("friends", 0)) < everyone.size() and str(item.done_text).contains(str(entry.name)):
				check(str(item.get("away", {}).get("familiar", "")) == str(entry.id), "%s speaks of %s only once %s is home" % [item.name, entry.name, entry.name])
				state.value.familiars = everyone.filter(func(id: String) -> bool: return id != str(entry.id))
				check(not journal.done_text(item).contains(str(entry.name)) and (journal.done_text(item).is_empty() or str(item.done_text).contains(journal.done_text(item))), "%s without %s: the same words, less %s" % [item.name, entry.name, entry.name])
				state.value.familiars = everyone.duplicate()
				check(journal.done_text(item) == item.done_text, "%s with %s home: every word" % [item.name, entry.name])
	state.value.familiars = []
	check(journal.visible_projects().is_empty(), "No projects before the first friend")
	state.value.familiars = ["button"]
	var first := journal.visible_projects().map(func(item: Dictionary) -> String: return item.id)
	check(first.size() >= 2 and first.size() <= 3, "A few projects open with the first friend: " + str(first))
	check(MoonJournal.family_of(Color(0.56, 0.36, 0.74)).has("violet"), "Amethyst reads as violet")
	check(MoonJournal.family_of(Color(0.25, 0.55, 0.60)).has("blue"), "Tidepool reads as blue")
	check(MoonJournal.family_of(Color(0.13, 0.12, 0.24)).has("ink"), "Midnight ink reads as ink")
	check(MoonJournal.family_of(Color(0.82, 0.84, 0.92)).has("pale"), "Moonstone reads as pale")
	check(MoonJournal.family_of(Color(0.86, 0.55, 0.25)).has("gold"), "Hearth amber reads as gold")
	var cosy := journal.project("cosy_corner")
	check(not journal.progress(cosy).ready and not journal.finish("cosy_corner").ok, "An empty room has nothing finished yet, and saying so is gentle")
	state.value.owned_decor = ["cozy_lantern", "patchwork_rug", "moss_cushion"]
	state.value.placements["lighting"] = "cozy_lantern"
	check(journal.progress(cosy).met == 1 and not journal.progress(cosy).ready, "One idea of three is noted, not graded")
	state.value.placements["rug"] = "patchwork_rug"
	check(journal.progress(cosy).ready and journal.ready_count() == 1, "Any two ideas make it ready")
	var finished := journal.finish("cosy_corner")
	check(finished.ok and "hearth_amber" in state.value.wander.palettes and not finished.rewards.is_empty(), "Finishing earns its Keeper colour")
	check(not journal.finish("cosy_corner").ok and state.value.wander.palettes.count("hearth_amber") == 1, "A project finishes once")
	state.value.placements.clear()
	check(journal.done("cosy_corner") and "hearth_amber" in state.value.wander.palettes, "Rearranging afterwards takes nothing away")
	# Keeper colours: skin never counts; any other channel does.
	var violet := [0.56, 0.36, 0.74, 1.0]
	state.value.atelier.keeper_designs = [{"id": "0123456789abcdef0123456789abcdef", "name": "Iris", "notes": "", "revision": 1, "appearance": keeper({"skin": violet})}]
	check(not journal.keeper_wears("violet"), "Violet skin is not 'wearing violet'")
	state.value.atelier.keeper_designs[0].appearance = keeper({"cloth_primary": violet})
	check(journal.keeper_wears("violet"), "A violet dress is")
	state.value.familiars = ["button", "morel", "hex"]
	check(journal.met({"kind": "friends", "count": 3}) and not journal.met({"kind": "friends", "count": 4}), "Friend counts")
	check(journal.met({"kind": "keepers", "count": 1}) and not journal.met({"kind": "hung", "count": 1}), "Keeper and portrait counts")
	state.value.wander.found = ["moss_frogs", "moss_log", "meadow_signpost"]
	check(journal.met({"kind": "finds", "location": "mosswild", "count": 2}) and journal.met({"kind": "finds", "count": 3}), "Finds by place and overall")
	check(journal.met({"kind": "projects", "count": 1}), "Finished projects count toward the last page")

func save_checks() -> void:
	var catalog := MoonCatalog.new()
	var path := "user://test-journal.json"
	clean(path)
	var store := MoonSaveStore.new(catalog, path)
	var state := store.load_state()
	check(state.value.journal.done.is_empty(), "A new save has an empty journal")
	state.value.journal.done = ["cosy_corner"]
	check(store.valid(state.value) and store.save(state), "A journal with a finished project saves")
	check(MoonSaveStore.new(catalog, path).load_state().value.journal.done == ["cosy_corner"], "Finished projects reload")
	for bad in [{"done": ["made_up"]}, {"done": ["cosy_corner", "cosy_corner"]}, {"done": "cosy_corner"}, {"done": [], "extra": 1}, []]:
		var copy: Dictionary = state.value.duplicate(true)
		copy.journal = bad
		check(not store.valid(copy), "Invalid journal refused: " + str(bad))
	var early: Dictionary = state.value.duplicate(true)
	early.erase("journal")
	check(store.valid(early), "An early v4 document without a journal is valid")
	FileAccess.open(path, FileAccess.WRITE).store_string(JSON.stringify(early))
	var loaded := MoonSaveStore.new(catalog, path).load_state()
	check(loaded.value.journal.done.is_empty(), "Loading it adds an empty journal")
	clean(path)

func settle() -> void:
	for frame in 4:
		await process_frame

func labels(node: Node) -> Array:
	return node.find_children("*", "Label", true, false).map(func(item: Label) -> String: return item.text)

func ui_checks() -> void:
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.save_path = "user://test-journal-ui.json"
	clean(app.save_path)
	root.add_child(app)
	await settle()
	app.close_overlay()
	app.state.value.settings.reduced_motion = true
	for key in ["music", "ambience", "sfx"]: app.state.value.settings[key] = 0.0
	app.audio.apply_settings(app.state.value.settings)
	app.audio.stop_all()
	app.show_page("Home", true)
	await settle()
	check(app.content.find_child("OpenJournal", true, false) == null, "No journal before the first friend arrives")
	app.state.value.tutorial = 6
	app.state.value.familiars = ["button"]
	app.state.value.owned_decor = ["cozy_lantern", "patchwork_rug"]
	app.state.value.placements["lighting"] = "cozy_lantern"
	app.show_page("Home", true)
	await settle()
	var entry := app.content.find_child("OpenJournal", true, false) as Button
	check(entry != null and not entry.text.contains("ready"), "Home offers the Moon Journal once a friend lives here")
	# Placing the rug through the real Decor action makes the corner ready.
	app.show_page("Decor", true)
	app.place("rug", "patchwork_rug")
	await settle()
	check(app.status.contains("Moon Journal"), "Placing the piece that completes a project mentions it once")
	app.show_page("Home", true)
	await settle()
	entry = app.content.find_child("OpenJournal", true, false) as Button
	check(entry != null and entry.text.contains("1 ready"), "The Home entry says a project is ready")
	entry.pressed.emit()
	await settle()
	check(app.page == "Journal" and app.content.find_child("Project_cosy_corner", true, false) != null, "The journal lists the open projects")
	check(app.content.find_child("Project_lived_in", true, false) == null and labels(app.content).any(func(text: String) -> bool: return text.contains("more pages")), "Later pages wait for more friends")
	check(labels(app.content).has("✓ Something that glows") and labels(app.content).has("○ Something soft to sit on"), "Ideas show what is already true, without marking anything wrong")
	var finish := app.content.find_child("FinishProject_cosy_corner", true, false) as Button
	check(finish != null and app.content.find_child("FinishProject_keeper_of_your_own", true, false) == null, "Only ready projects offer Finish")
	finish.pressed.emit()
	await settle()
	check(is_instance_valid(app.overlay) and app.overlay.find_child("ProjectReward", true, false) != null, "Finishing shows a little moment and the reward")
	check(MoonSaveStore.new(app.catalog, app.save_path).load_state().value.journal.done == ["cosy_corner"], "The finished project is saved")
	check("hearth_amber" in app.atelier_view.keeper_view.swatch_ids("hair_primary"), "The earned colour joins the Keeper swatches")
	app.close_overlay()
	await settle()
	check(app.content.find_child("Project_cosy_corner", true, false) == null, "What is finished makes room for what is open")
	(app.content.find_child("JournalMemories", true, false) as Button).pressed.emit()
	await settle()
	check(app.content.find_child("ProjectKept_cosy_corner", true, false) != null, "The finished page remembers what it gave")
	app.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await settle()
	check(app.page == "Home", "Back from the journal returns home")
	var saved: String = app.save_path
	app.audio.stop_all()
	app.queue_free()
	await settle()
	clean(saved)
