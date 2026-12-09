extends SceneTree

# The household notices things: treasures, finds and friends, each said once
# per session; a welcome home once per session that recognises what the
# household has done; and unprompted lines while the player lingers. None of
# it is saved, owed or able to reveal a note.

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
	domain_checks()
	await ui_checks()
	print("LIVING SANCTUARY: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func domain_checks() -> void:
	var catalog := MoonCatalog.new()
	var state := MoonState.new()
	var wander := MoonWandering.new(state, catalog)
	var companions := MoonCompanions.new(state, catalog)
	check(companions.validate(catalog, wander).is_empty(), "Companion content is valid: " + str(companions.validate(catalog, wander)))
	# Every line belongs to one familiar: no shared, interchangeable lines.
	var seen := {}
	var duplicates := PackedStringArray()
	for id in companions.data.familiars:
		var entry: Dictionary = companions.data.familiars[id]
		var lines: Array = entry.idle.duplicate()
		for key in ["decor", "finds", "friends", "lights"]: lines.append_array(entry.get(key, {}).values())
		lines.append(entry.welcome)
		for line in lines:
			if seen.has(line): duplicates.append(str(line).left(40))
			seen[line] = id
	check(duplicates.is_empty(), "No line is shared between familiars: " + str(duplicates))
	for id in companions.data.familiars:
		var entry: Dictionary = companions.data.familiars[id]
		check(entry.decor.size() >= 2 and entry.finds.size() >= 2 and entry.friends.size() >= 1, "%s notices treasures, finds and friends" % id)
	# Treasures: said once per session while placed.
	state.value.familiars = ["velvet", "cinder"]
	check(companions.speak("velvet").text != companions.data.familiars.velvet.decor.velvet_cushion, "Nothing about the cushion before it is placed")
	companions.said.clear()
	companions.turns.clear()
	state.value.placements["cushion"] = "velvet_cushion"
	# The cushion is a Velvet favourite: its note is offered first until known.
	state.value.wander.notes.append(companions.data.familiars.velvet.note)
	var heard: Array = []
	for tap in 6: heard.append(companions.speak("velvet").text)
	check(heard.count(companions.data.familiars.velvet.decor.velvet_cushion) == 1, "Velvet remarks on the velvet cushion exactly once this session")
	check(heard.has(companions.data.familiars.velvet.friends.get("hex", "")) == false, "No friend line while that friend is not home")
	state.value.familiars.append("hex")
	var later: Array = []
	for tap in 4: later.append(companions.speak("velvet").text)
	check(later.has(companions.data.familiars.velvet.friends.hex), "A friend line once both live here")
	state.value.wander.found.append("star_comet")
	var after_find: Array = []
	for tap in 4: after_find.append(companions.speak("velvet").text)
	check(after_find.has(companions.data.familiars.velvet.finds.star_comet), "Velvet remarks on the comet once it is found")
	# A new session (a fresh companions object) may notice again.
	var next_session := MoonCompanions.new(state, catalog)
	var fresh: Array = []
	for tap in 6: fresh.append(next_session.speak("velvet").text)
	check(fresh.has(companions.data.familiars.velvet.decor.velvet_cushion), "A new session can notice the cushion again")
	# Welcome: once per session, from someone who lives here.
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var greeting := next_session.welcome(rng)
	check(not greeting.is_empty() and greeting.familiar in state.value.familiars, "A friend who lives here says welcome")
	check(next_session.welcome(rng).is_empty(), "…once per session")
	var empty := MoonCompanions.new(MoonState.new(), catalog)
	check(empty.welcome(rng).is_empty(), "No welcome before anyone lives here")
	# Accomplishments: the whole household home.
	var full := MoonState.new()
	full.value.familiars = catalog.section("familiars").map(func(entry: Dictionary) -> String: return entry.id)
	var household := MoonCompanions.new(full, catalog)
	check(household.accomplished("all_friends") and not household.accomplished("story_complete"), "All friends home; the story not yet complete")
	var greeted := household.welcome(rng)
	check(greeted.text == companions.data.welcomes.filter(func(item: Dictionary) -> bool: return item.when == "all_friends")[0].text, "The welcome recognises the whole household: " + str(greeted.get("text", "")))
	for place in wander.data.locations:
		for point in place.points:
			if point.get("finale", false): full.value.wander.found.append(point.id)
	check(MoonCompanions.new(full, catalog).accomplished("story_complete"), "All five story pages complete the story")
	# Ambient lines change nothing and reveal nothing.
	var before := ""
	var quiet := MoonCompanions.new(full, catalog)
	full.value.placements["cushion"] = "velvet_cushion"
	before = JSON.stringify(full.value)
	var silent := 0
	for tap in 12:
		for id in full.value.familiars:
			if quiet.ambient(id).is_empty(): silent += 1
	check(silent == 0, "Every familiar always has something to say while you linger")
	check(JSON.stringify(full.value) == before, "Ambient lines change nothing in the sanctuary state")
	check(full.value.wander.notes.is_empty(), "Ambient lines never reveal a note")

func ui_checks() -> void:
	var path := "user://test-living-sanctuary.json"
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
	app.state.value.familiars = ["button", "nyx", "cinder"]
	app.companions.welcomed = false
	check(app.store.save(app.state), "Save the household")
	var saved_before := FileAccess.get_file_as_string(path)
	app.show_page("Home", true)
	await settle()
	var room := app.content.find_child("Room", true, false) as Control
	check(room.get_node_or_null("Familiar_nyx") != null, "Original familiars are named in the room")
	check(room.get_node_or_null("AmbientLife") is Timer, "The room has a quiet ambient timer")
	await create_timer(0.9).timeout
	var bubble := room.get_node_or_null("SpeechBubble") as Label
	check(bubble != null, "A welcome appears in a speech bubble on coming home")
	if bubble != null:
		check(bubble.position.x >= 0.0 and bubble.position.x + bubble.size.x <= room.size.x + 1.0 and bubble.position.y >= 0.0, "The bubble sits inside the room")
		check(bubble.mouse_filter == Control.MOUSE_FILTER_IGNORE, "The bubble never takes a tap")
	app.show_page("Home", true)
	await settle()
	await create_timer(0.9).timeout
	room = app.content.find_child("Room", true, false) as Control
	check(room.get_node_or_null("SpeechBubble") == null, "Returning to Home in the same session is not welcomed again")
	var ticker := room.get_node("AmbientLife") as Timer
	ticker.timeout.emit()
	await settle()
	check(room.get_node_or_null("SpeechBubble") != null, "Lingering at Home: someone says something")
	for extra in 5:
		var previous := room.get_node_or_null("SpeechBubble")
		if previous != null:
			room.remove_child(previous)
			previous.free()
		ticker.timeout.emit()
	check(int(ticker.get_meta("remaining")) == 0, "At most three unprompted lines per visit")
	app.show_page("Wander", true)
	await settle()
	if is_instance_valid(ticker): ticker.timeout.emit()
	check(FileAccess.get_file_as_string(path) == saved_before, "Welcome and ambient lines never write the save")
	app.audio.stop_all()
	app.queue_free()
	await settle()
	for suffix in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(path + suffix)
