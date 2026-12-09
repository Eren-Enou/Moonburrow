extends SceneTree

# Familiars notice the sanctuary (the chosen light, a favourite place
# explored) once per session, and each has a story told only when you share
# their favourite offering. Sharing is optional: nothing fades, nothing is
# owed, and a second share is simply a nice moment.

var checks := 0
var failures := 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	domain_checks()
	await ui_checks()
	print("FAMILIAR DEPTH: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func domain_checks() -> void:
	var catalog := MoonCatalog.new()
	var state := MoonState.new()
	var bonds := MoonCompanions.new(state, catalog)
	var wander := MoonWandering.new(state, catalog)
	check(bonds.validate(catalog, wander).is_empty(), "Companionship content is valid: " + str(bonds.validate(catalog, wander)))
	var stories: Array = []
	for familiar in catalog.section("familiars"):
		var entry := bonds.profile(familiar.id)
		check(not entry.lights.is_empty() and not str(entry.explored).is_empty() and not str(entry.treat_again).is_empty(), "%s notices lights and places, and has a treat line" % familiar.name)
		check(entry.treat.note not in stories and entry.treat.note != entry.note, "%s has a story of their own" % familiar.name)
		stories.append(entry.treat.note)
	state.value.familiars = ["button"]
	# The light: said once this session, then back to everyday lines.
	state.value.atmosphere = "candlelit"
	var first := bonds.speak("button")
	check(first.text == bonds.profile("button").lights.candlelit, "Button notices the candlelight first")
	var later: Array = []
	for i in 6: later.append(bonds.speak("button").text)
	check(bonds.profile("button").lights.candlelit not in later, "…and does not repeat it every tap")
	# A favourite place explored to the last glimmer.
	for point in wander.location("meadow").points: state.value.wander.found.append(point.id)
	check(bonds.place_explored("meadow") and bonds.speak("button").text == bonds.profile("button").explored, "Button remarks on the fully explored meadow")
	var fresh := MoonCompanions.new(state, catalog)
	check(fresh.speak("button").text == bonds.profile("button").lights.candlelit, "A new session notices again (nothing is tracked or saved)")
	# Sharing a treat.
	check(not bonds.share("morel").ok, "Only friends who live here can share")
	var none := bonds.share("button")
	check(not none.ok and none.message.contains("Brew"), "With nothing prepared, sharing says where to brew one")
	state.value.offerings["clover_biscuit"] = 2
	var shared := bonds.share("button")
	check(shared.ok and shared.note == "button_biscuit" and "button_biscuit" in state.value.wander.notes and bonds.treat_known("button"), "The first share tells Button's story")
	check(int(state.value.offerings.clover_biscuit) == 1, "One offering is shared")
	var again := bonds.share("button")
	check(again.ok and again.note.is_empty() and again.text == bonds.profile("button").treat_again and state.value.wander.notes.count("button_biscuit") == 1, "A second share is just a nice moment")
	check(not bonds.share("button").ok, "Nothing left to share; nothing is owed")

func settle() -> void:
	for frame in 4:
		await process_frame

func ui_checks() -> void:
	var path := "user://test-familiar-depth.json"
	for suffix in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(path + suffix)
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.save_path = path
	root.add_child(app)
	await settle()
	for key in ["music", "ambience", "sfx"]: app.state.value.settings[key] = 0.0
	app.audio.apply_settings(app.state.value.settings)
	app.audio.stop_all()
	app.close_overlay()
	app.state.value.tutorial = 6
	app.state.value.familiars = ["button", "morel", "hex", "wisp", "selene", "cinder", "velvet", "nyx"]
	app.state.value.offerings = {}
	app.state.value.inventory = {}
	app.show_page("Craft", true)
	await settle()
	var biscuit: Node = app.content.find_child("Recipe_clover_biscuit", true, false)
	check(biscuit.find_child("GatherFor_clover_biscuit", true, false) != null and biscuit.find_child("Route_*", true, false) != null, "With Button's story untold, the biscuit still shows where to gather")
	app.state.value.offerings = {"clover_biscuit": 1}
	app.show_page("Home", true)
	await settle()
	var idea := app.content.find_child("Idea*_treat", true, false) as Button
	check(idea == null or idea.text.contains("Share"), "Home may suggest sharing what is prepared")
	app.show_page("Craft", true)
	await settle()
	var share := app.content.find_child("Share_button", true, false) as Button
	check(share != null and share.text.contains("Button"), "The prepared biscuit can be shared with Button")
	share.pressed.emit()
	await settle()
	check(is_instance_valid(app.overlay) and app.overlay.find_child("TreatStory", true, false) != null and app.overlay.find_child("TreatNote", true, false) != null, "The first share is a small story moment")
	check(MoonSaveStore.new(app.catalog, path).load_state().value.wander.notes.has("button_biscuit"), "The story is saved")
	app.close_overlay()
	app.show_profile("button")
	await settle()
	var notes: Array = app.overlay.find_children("FamiliarNote", "Label", true, false)
	check(notes.any(func(line: Node) -> bool: return (line as Label).text.contains("crumb")), "Button's Grimoire page keeps the story")
	app.close_overlay()
	app.state.value.offerings = {"dreamcap_tea": 1}
	app.show_profile("morel")
	await settle()
	var profile_share := app.overlay.find_child("ProfileShare", true, false) as Button
	check(profile_share != null, "A prepared favourite can be shared from the Grimoire too")
	app.close_overlay()
	app.audio.stop_all()
	app.queue_free()
	await settle()
	for suffix in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(path + suffix)
