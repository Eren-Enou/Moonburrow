extends SceneTree

# Each place ends with a finale glimmer that appears only once everything
# else there is found; the five finales tell the island's story. Map cards
# say which collections a place feeds; finds show where they were found.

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
	print("EXPLORATION DEPTH: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func domain_checks() -> void:
	var catalog := MoonCatalog.new()
	var state := MoonState.new()
	var wander := MoonWandering.new(state, catalog)
	check(wander.validate(catalog).is_empty(), "Wanderings content is valid: " + str(wander.validate(catalog)))
	check(wander.story_total() == wander.data.locations.size(), "One story page per place")
	state.value.familiars = ["button"]
	check(not wander.visible("meadow_story"), "The meadow's finale is hidden at first")
	for entry in wander.location("meadow").points:
		if entry.id == "meadow_story": continue
		check(wander.visible(entry.id) and wander.investigate(entry.id).ok, "Meadow find: " + entry.id)
		if entry.id != "meadow_hollow": check(not wander.visible("meadow_story"), "…the finale waits while anything else is unfound (" + entry.id + ")")
	check(wander.visible("meadow_story"), "With everything else found, the finale glimmers")
	var result := wander.investigate("meadow_story")
	check(result.ok and " ".join(result.rewards).contains("1 of 5"), "It is the first page of the island's story")
	check(wander.story_pages().size() == 1 and wander.story_pages()[0].id == "meadow_story", "The page is kept")

func settle() -> void:
	for frame in 4:
		await process_frame

func ui_checks() -> void:
	var path := "user://test-exploration.json"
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
	app.state.value.familiars = ["button", "morel", "cinder"]
	app.show_page("Wander", true)
	await settle()
	check(app.content.find_child("IslandStory", true, false) == null, "No story button before the first page")
	var feeds := app.content.find_child("Feeds_mosswild", true, false) as Label
	check(feeds != null and feeds.text.contains("Mosswild Grove"), "Mosswild says it holds Mosswild Grove colours and looks")
	app.wander_view.visit("meadow")
	await settle()
	app.wander_view.look("meadow_starglass")
	await settle()
	check(app.overlay.find_child("FindStage", true, false) != null and app.overlay.find_child("FindSwatch", true, false) != null, "A colour find shows the place behind it and the colour itself")
	app.close_overlay()
	for id in ["meadow_signpost", "meadow_sporering", "meadow_hollow"]:
		app.wander_view.look(id)
		app.close_overlay()
	app.show_page("Place", true)
	await settle()
	check(app.content.find_child("Point_meadow_story", true, false) != null, "The finale appears in the scene")
	app.wander_view.look("meadow_story")
	await settle()
	app.close_overlay()
	app.show_page("Wander", true)
	await settle()
	var story := app.content.find_child("IslandStory", true, false) as Button
	check(story != null and story.text.contains("1 of 5"), "The map offers the island's story")
	story.pressed.emit()
	await settle()
	check(app.overlay.find_children("StoryPage", "Label", true, false).size() == 1, "The story shows the pages found so far")
	app.close_overlay()
	check(MoonSaveStore.new(app.catalog, path).load_state().value.wander.found.has("meadow_story"), "The page is saved")
	app.audio.stop_all()
	app.queue_free()
	await settle()
	for suffix in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(path + suffix)
