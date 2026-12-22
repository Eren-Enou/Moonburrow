extends SceneTree

# The friends as one household: content that names only real things, exchanges
# between friends who are both here, what is noticed and when, treasures that
# answer a touch, places that change a little, and nothing saved or owed.

const SAVE := "user://household-test.json"
var checks := 0
var failures := 0
var app: Control

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _initialize() -> void:
	call_deferred("run")

func settle(frames: int = 4) -> void:
	for frame in frames: await process_frame

func run() -> void:
	domain_checks()
	await room_checks()
	print("HOUSEHOLD: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)

func everyone(catalog: MoonCatalog) -> Array:
	return catalog.section("familiars").map(func(entry: Dictionary) -> String: return str(entry.id))

func domain_checks() -> void:
	var catalog := MoonCatalog.new()
	var state := MoonState.new()
	var companions := MoonCompanions.new(state, catalog)
	var journal := MoonJournal.new(state, catalog, companions)
	var tales := MoonTales.new(state, catalog, journal)
	var household := MoonHousehold.new(state, catalog, companions, tales)
	var wandering := MoonWandering.new(state, catalog)
	household.rng.seed = 11
	check(household.validate(wandering).is_empty(), "Household content is valid: " + str(household.validate(wandering)))
	var all := everyone(catalog)
	# --- The words ---
	var voices := {}
	var forbidden := ["you must", "need you to", "forgot about", "neglect", "lonely", "hungry", "waiting for you", "where were you", "missed you", "!!"]
	var every: Array = []
	for id in household.data.everyday: every.append_array(household.data.everyday[id])
	for entry in household.data.notices: every.append(entry.text)
	for moment in household.data.moments:
		for line in moment.lines: every.append(line.text)
		every.append_array(moment.follow.values())
	for text in every:
		check(not voices.has(text), "No line is used twice: " + str(text).left(40))
		voices[text] = true
		check(not forbidden.any(func(word: String) -> bool: return str(text).to_lower().contains(word)), "No guilt or obligation: " + str(text).left(60))
		check(str(text).length() <= 190, "Short enough to read in a bubble: " + str(text).left(60))
	for id in all:
		check(household.everyday(id).size() >= 3, "More everyday lines for " + id)
		check(household.data.moments.any(func(moment: Dictionary) -> bool: return id in MoonHousehold.speakers(moment) and not moment.has("if")), id + " has an exchange from the first evening together")
	# --- Exchanges ---
	check(household.next_moment([]).is_empty() and household.next_moment(["button"]).is_empty(), "It takes two")
	var heard: Array = []
	while true:
		var moment := household.next_moment(["button", "cinder", "hex"])
		if moment.is_empty(): break
		heard.append(moment.id)
		check(MoonHousehold.speakers(moment).all(func(id: String) -> bool: return id in ["button", "cinder", "hex"]), "Only friends who are here speak")
		check(not moment.has("if"), "Nobody mentions what is not there")
	heard.sort()
	check(heard == ["cushion_count", "teaspoon"], "Each exchange once a session: " + str(heard))
	household.last_moment = {}
	check(household.follow("button").is_empty(), "Nothing to add when nothing was said")
	state.value.familiars = all.duplicate()
	state.value.placements = {"shelf": "crystal_ball"}
	check(household.met({"kind": "decor", "id": "crystal_ball"}) and not household.met({"kind": "decor", "id": "star_garland"}), "A treasure counts only while it is out")
	var found := {}
	while found.is_empty() or found.id != "future_figure":
		found = household.next_moment(all)
		if found.is_empty(): break
	check(not found.is_empty(), "A placed treasure gives them something to talk about")
	check(not household.follow("hex").is_empty() and household.follow("hex").is_empty(), "Turning to a speaker adds one thing, once")
	# --- What is noticed ---
	check(not household.notices("wisp").any(func(line: String) -> bool: return line.contains("You went through")), "Nothing is noticed before it happens")
	state.value.wander.found.append("water_otherside")
	check(household.notices("wisp").any(func(line: String) -> bool: return line.contains("You went through")), "A find is noticed afterwards")
	check(companions.context_lines("wisp").any(func(line: String) -> bool: return line.contains("You went through")), "and is among the things Wisp mentions once")
	# --- Treasures ---
	var answers: Array = []
	for turn in 2: answers.append(household.about_treasure("crystal_ball", all))
	check(answers[0].familiar == "hex" and answers[1].familiar == "" and str(answers[1].text).begins_with("Crystal Ball."), "A friend speaks about a treasure, then the treasure's own words")
	check(household.about_treasure("crystal_ball", []).familiar == "", "With nobody by, just its description")
	check(household.about_treasure("no_such_thing", all).is_empty(), "An unknown treasure says nothing")
	# --- Resting places ---
	state.value.placements = {"rug": "midnight_rug"}
	var own := {}
	for familiar in catalog.section("familiars"): own[familiar.id] = Vector2(familiar.sanctuary_position[0], familiar.sanctuary_position[1])
	var arrangements := {}
	var close := 0
	for visit in 60:
		var seats := household.seating(all)
		check(seats.size() == 8, "Everyone has a place") if seats.size() != 8 else null
		var taken: Array = []
		for id in seats:
			for seat in own:
				if own[seat].distance_to(seats[id]) < 8.0 and seat not in taken:
					taken.append(seat)
					break
		if taken.size() != 8: check(false, "Two friends in one place: " + str(seats))
		arrangements[JSON.stringify(taken)] = true
		if seats.nyx.distance_to(Vector2(270, 500)) < 70: close += 1
	check(arrangements.size() >= 3, "They do not always sit the same way: %d ways" % arrangements.size())
	check(close > 30, "Nyx is often on the midnight rug: %d of 60" % close)
	var back := MoonHousehold.standing(Vector2(270, 405))
	var front := MoonHousehold.standing(Vector2(270, 532))
	check(back.size.y < 118.0 and front.size.y > 118.0 and is_equal_approx(back.end.y, 405.0 + 59.0) and is_equal_approx(front.end.y, 532.0 + 59.0), "Nearer is larger, with their feet where they were")
	check(own.values().all(func(spot: Vector2) -> bool: return Rect2(0, 0, 540, 600).encloses(MoonHousehold.standing(spot + Vector2(5, 3))) and Rect2(0, 0, 540, 600).encloses(MoonHousehold.standing(spot - Vector2(5, 3)))), "and everyone within the room")
	var hosted := household.seating(all, ["hex"])
	check(hosted.hex == own.hex, "A guest the player placed stays where they were put")
	check(household.seating(["button"]).size() == 1, "One friend has the room to themselves")
	check(MoonHousehold.reading_time("Short.") >= 4.0 and MoonHousehold.reading_time("x".repeat(180)) > 8.0, "Longer lines stay up longer")
	var before := JSON.stringify(state.value)
	household.next_moment(all)
	household.about_treasure("midnight_rug", all)
	household.seating(all)
	check(JSON.stringify(state.value) == before, "None of it is written down")

func room_checks() -> void:
	for suffix in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE + suffix))
	root.size = Vector2i(540, 960)
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	root.add_child(app)
	await settle()
	app.close_overlay()
	app.state.value.familiars = everyone(app.catalog)
	app.state.value.tutorial = 6
	app.state.value.placements = {"shelf": "crystal_ball", "wall": "crescent_mirror"}
	app.state.value.decorations = ["crystal_ball", "crescent_mirror"]
	app.companions.welcomed = true
	app.show_page("Home")
	await settle()
	var room: Control = app.content.get_node("Room")
	var places := {}
	for id in app.state.value.familiars: places[id] = room.get_node("Familiar_" + id).get_meta("room_position")
	app.show_page("Craft")
	app.show_page("Home")
	await settle()
	room = app.content.get_node("Room")
	check(app.state.value.familiars.all(func(id: String) -> bool: return room.get_node("Familiar_" + id).get_meta("room_position") == places[id]), "Nobody moves when the player only looks at another page")
	var touch := room.get_node("Placed_crystal_ball/Touch_crystal_ball") as Button
	check(touch != null and touch.size.x >= 40, "A placed treasure can be touched")
	touch.pressed.emit()
	await settle()
	var bubble := room.get_node_or_null("SpeechBubble") as Label
	check(bubble != null and bubble.text.begins_with("Hex peers"), "and a friend answers")
	touch.pressed.emit()
	await settle()
	bubble = room.get_node_or_null("SpeechBubble") as Label
	check(bubble != null and bubble.text.begins_with("Crystal Ball.") and room.find_children("SpeechBubble*", "Label", false, false).size() == 1, "then the treasure's description, one bubble at a time")
	var mirror := room.get_node("Placed_crescent_mirror/Touch_crescent_mirror") as Button
	for turn in 4:
		mirror.pressed.emit()
		await settle()
		bubble = room.get_node_or_null("SpeechBubble") as Label
		check(bubble != null and Rect2(Vector2.ZERO, room.size).encloses(Rect2(bubble.position, bubble.size)), "Every bubble stays inside the room")
	# A bubble keeps clear of the other friends' faces where the room allows.
	var said_by := room.get_children().filter(func(node: Node) -> bool: return str(node.name).begins_with("Familiar_"))
	var hidden_before := 0.0
	var hidden_now := 0.0
	for speaker: Control in said_by:
		bubble = app.speech_bubble(speaker, "Button has set out eight cushions, and one more, just in case somebody else comes home.")
		var rest := speaker.get_meta("rest_position", speaker.position) as Vector2
		var old := Vector2(clampf(rest.x + speaker.size.x * 0.5 - bubble.size.x * 0.5, 8.0, maxf(8.0, room.size.x - bubble.size.x - 8.0)), rest.y - bubble.size.y - 4.0)
		if old.y < 4.0: old.y = maxf(4.0, minf(rest.y + speaker.size.y + 4.0, room.size.y - bubble.size.y - 4.0))
		for other: Control in said_by:
			if other == speaker: continue
			var face := Rect2(other.get_meta("rest_position", other.position), Vector2(other.size.x, other.size.y * 0.5))
			hidden_before += Rect2(old, bubble.size).intersection(face).get_area()
			hidden_now += Rect2(bubble.position, bubble.size).intersection(face).get_area()
		check(Rect2(Vector2.ZERO, room.size).encloses(Rect2(bubble.position, bubble.size)), "%s's bubble stays inside the room" % speaker.name)
	print("faces hidden by bubbles, %d friends: before %.0f px², now %.0f px²" % [said_by.size(), hidden_before, hidden_now])
	check(hidden_now <= hidden_before and (hidden_before == 0.0 or hidden_now < hidden_before * 0.5), "Bubbles hide less than half of what they hid: %.0f, was %.0f" % [hidden_now, hidden_before])
	# An exchange: the second line follows the first, and a tap ends it.
	var exchange: Dictionary = app.household.data.moments.filter(func(moment: Dictionary) -> bool: return moment.id == "truffle")[0]
	app.play_exchange(room, exchange, 0)
	await settle()
	bubble = room.get_node("SpeechBubble")
	check(bubble.text == exchange.lines[0].text, "The first friend speaks")
	var pause := bubble.find_children("*", "Timer", false, false)[0] as Timer
	pause.timeout.emit()
	await settle()
	bubble = room.get_node("SpeechBubble")
	check(bubble.text == exchange.lines[1].text, "and the other answers")
	app.household.last_moment = {"follow": exchange.follow.duplicate()}
	app.tales.record().done = {"button_table": {"picks": {}}, "hex_spell": {"picks": {}}, "velvet_masquerade": {"picks": {}}, "cinder_keeping": {"picks": {}}, "selene_moon_gallery": {"picks": {}}}
	app.interact("cinder", room.get_node("Familiar_cinder"))
	await settle()
	check((room.get_node("SpeechBubble") as Label).text == exchange.follow.cinder, "Tapping one of them carries on from what was said")
	app.play_exchange(room, exchange, 0)
	app.treasure_touched("crystal_ball")
	await settle()
	check(room.get_node("SpeechBubble").find_children("*", "Timer", false, false).is_empty(), "A tap ends an exchange, and nothing talks over it")
	var ticker := room.get_node("AmbientLife") as Timer
	check(ticker.time_left > app.AMBIENT_SECONDS - 2.0, "and the room stays quiet for a while afterwards")
	app.state.value.settings.reduced_motion = true
	app.show_page("Home")
	await settle()
	room = app.content.get_node("Room")
	app.play_exchange(room, exchange, 0)
	await create_timer(0.5).timeout
	check(absf(room.get_node("Familiar_morel").rotation) < 0.001 and is_equal_approx(room.get_node("Familiar_wisp").self_modulate.a, 1.0), "With reduced motion nobody sways, leans or fades")
	app.audio.stop_all()
	app.queue_free()
	await create_timer(0.4).timeout
	for suffix in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE + suffix))
