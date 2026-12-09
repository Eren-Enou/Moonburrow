extends SceneTree

# Home ideas, collection routes and following a collection: every idea
# leads somewhere open now, nothing is a chore, and the followed collection
# is saved (optional, additive within schema v4).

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
	print("IDEAS: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func make() -> Dictionary:
	var state := MoonState.new()
	var catalog := MoonCatalog.new()
	var bonds := MoonCompanions.new(state, catalog)
	var places := MoonWandering.new(state, catalog)
	var journal := MoonJournal.new(state, catalog, bonds)
	var clothes := MoonWardrobe.new(state, catalog)
	return {"state": state, "places": places, "journal": journal, "clothes": clothes, "ideas": MoonIdeas.new(state, catalog, places, journal, clothes)}

func kinds(list: Array) -> Array:
	return list.map(func(idea: Dictionary) -> String: return idea.kind)

func domain_checks() -> void:
	var world := make()
	var state: MoonState = world.state
	var ideas: MoonIdeas = world.ideas
	var places: MoonWandering = world.places
	var clothes: MoonWardrobe = world.clothes
	var journal: MoonJournal = world.journal
	state.value.familiars = ["button"]
	state.value.dust = 25
	var list := ideas.suggestions(3)
	check(list.size() <= 3 and kinds(list).size() == list.size(), "At most three ideas, one of each kind")
	check("glimmer" in kinds(list) and list[kinds(list).find("glimmer")].target == "meadow", "A glimmer in the meadow is suggested once Button is home")
	check("treasure" in kinds(list), "Button's gift can keep a first treasure")
	for idea in ideas.suggestions(10):
		if idea.page == "Place": check(places.open(idea.target), "Every place an idea names is open: " + str(idea.target))
	# Following a collection: its next open step comes first.
	var step := clothes.next_step("astral_reverie")
	check(not step.is_empty() and step.go.page == "Place" and step.go.target == "meadow", "Astral Reverie's next open step is the starglass in the meadow")
	check(clothes.next_step("mosswild_grove").get("go", {}).get("page", "") != "Place", "Mosswild is not suggested before it opens")
	journal.follow("astral_reverie")
	list = ideas.suggestions(3)
	check(list[0].kind == "follow" and list[0].text.contains("Following Astral Reverie") and list[0].page == "Place", "The followed collection leads the ideas, with its next step")
	check("collection" not in kinds(list), "No other collection is pushed while one is followed")
	# Complete a collection: it says so and invites choosing another.
	for member in clothes.members("hearth"):
		match str(member.kind):
			"colour": state.value.wander.palettes.append(member.id)
			"treasure": state.value.owned_decor.append(member.id)
			"look":
				var friend: String = clothes.look(member.id).source.get("familiar", "")
				if not friend.is_empty() and friend not in state.value.familiars: state.value.familiars.append(friend)
	state.value.journal.done.append("lived_in")
	journal.follow("hearth")
	var hearth := clothes.progress("hearth")
	check(hearth.x == hearth.y and ideas.suggestions(1)[0].text.contains("complete"), "A completed collection says so: %d of %d" % [hearth.x, hearth.y])
	# Placing: an owned treasure with a free nook is suggested.
	state.value.owned_decor = ["crescent_mirror"]
	state.value.placements = {}
	journal.follow("")
	check("nook" in kinds(ideas.suggestions(10)), "An owned treasure with a free nook is suggested")
	# Validation of the optional follow field.
	check(journal.valid_record({"done": []}), "A journal without follow is valid")
	check(journal.valid_record({"done": [], "follow": "astral_reverie"}) and journal.valid_record({"done": [], "follow": ""}), "Following a real collection, or none, is valid")
	check(not journal.valid_record({"done": [], "follow": "nowhere"}) and not journal.valid_record({"done": [], "follow": 3}) and not journal.valid_record({"done": [], "extra": 1}), "Unknown collections, wrong types and unknown keys are refused")

func settle() -> void:
	for frame in 4:
		await process_frame

func ui_checks() -> void:
	var path := "user://test-ideas.json"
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
	app.show_page("Home", true)
	await settle()
	check(app.content.find_child("IdeasCard", true, false) == null, "No ideas before the first friend; the small wish leads")
	app.state.value.familiars = ["button"]
	app.state.value.dust = 25
	app.show_page("Home", true)
	await settle()
	var card: Node = app.content.find_child("IdeasCard", true, false)
	check(card != null and card.find_children("Idea*", "Button", true, false).size() in [1, 2, 3], "Home shows a few ideas once a friend is home")
	var glimmer := card.find_child("Idea*_glimmer", true, false) as Button
	check(glimmer != null, "One of them is the waiting glimmer")
	glimmer.pressed.emit()
	await settle()
	check(app.page == "Place", "The glimmer idea opens the place in one tap")
	app.show_page("Home", true)
	await settle()
	(app.content.find_child("HideIdeas", true, false) as Button).pressed.emit()
	await settle()
	check(app.content.find_child("IdeasCard", true, false) == null, "Not now hides the ideas")
	app.show_page("Decor", true)
	app.show_page("Home", true)
	await settle()
	check(app.content.find_child("IdeasCard", true, false) == null, "…and they stay hidden for the rest of the session")
	app.ideas_hidden = false
	app.show_page("Collections", true)
	await settle()
	(app.content.find_child("Follow_astral_reverie", true, false) as Button).pressed.emit()
	await settle()
	check(app.journal.following() == "astral_reverie" and (app.content.find_child("Follow_astral_reverie", true, false) as Button).text.begins_with("✓"), "Follow marks the collection")
	check(MoonSaveStore.new(app.catalog, path).load_state().value.journal.get("follow", "") == "astral_reverie", "The followed collection is saved")
	var next := app.content.find_child("CollectionNext_astral_reverie", true, false) as Button
	check(next != null and next.text.contains("Starglass"), "The card names its next step")
	next.pressed.emit()
	await settle()
	check(app.page == "Place", "Next goes straight to where it is found")
	app.show_page("Home", true)
	await settle()
	var first := app.content.find_child("Idea0_follow", true, false) as Button
	check(first != null and first.text.contains("Astral Reverie"), "Home leads with the followed collection")
	app.show_page("Collections", true)
	await settle()
	(app.content.find_child("Follow_astral_reverie", true, false) as Button).pressed.emit()
	await settle()
	check(app.journal.following().is_empty(), "Following can be stopped")
	app.audio.stop_all()
	app.queue_free()
	await settle()
	for suffix in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(path + suffix)
