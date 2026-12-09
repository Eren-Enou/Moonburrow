extends SceneTree

# Edge cases across familiar lines, finds, secrets, journal projects,
# collection following and saving: the places a long-lived save or an
# unusual order of play could go wrong.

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
	familiar_checks()
	find_checks()
	journal_checks()
	follow_checks()
	save_checks()
	print("EDGE CASES: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func familiar_checks() -> void:
	var catalog := MoonCatalog.new()
	var state := MoonState.new()
	var bonds := MoonCompanions.new(state, catalog)
	check(bonds.welcome().is_empty(), "With nobody home yet, nobody welcomes you")
	check(bonds.speak("nobody").text == "" and bonds.ambient("nobody") == "", "An unknown familiar says nothing rather than failing")
	state.value.familiars = ["button"]
	var first := bonds.welcome()
	check(first.get("familiar", "") == "button" and not str(first.get("text", "")).is_empty(), "One friend home: that friend welcomes you")
	check(bonds.welcome().is_empty(), "The welcome comes once per session")
	var seen := {}
	for turn in 40: seen[bonds.ambient("button")] = true
	check(not seen.has("") and seen.size() >= 2, "Lingering never runs out of lines or repeats one forever")
	for familiar in catalog.section("familiars"):
		check(bonds.profile(familiar.id).get("idle", []).size() >= 1, "Everyday lines exist for " + familiar.id)
	var empty := MoonCompanions.new(MoonState.new(), catalog)
	empty.data = empty.data.duplicate(true)
	empty.data.familiars.button.idle = []
	check(" ".join(empty.validate(catalog, MoonWandering.new(MoonState.new(), catalog))).contains("everyday line: button"), "Content with no everyday lines is refused")

func find_checks() -> void:
	var catalog := MoonCatalog.new()
	var state := MoonState.new()
	state.value.familiars = catalog.section("familiars").map(func(item: Dictionary) -> String: return item.id)
	var wander := MoonWandering.new(state, catalog)
	for place in wander.data.locations: wander.open(place.id)
	# Starfall's page found first: the count says how many are found, and the
	# book still reads in the island's order.
	for entry in wander.location("starfall").points:
		if not entry.get("finale", false) and not entry.get("secret", false): wander.investigate(entry.id)
	var page := wander.investigate("star_story")
	check(page.ok and " ".join(page.rewards).contains("1 of 5 found"), "A page found out of order says how many are found: " + " ".join(page.get("rewards", [])))
	var dust: int = state.value.dust
	var again := wander.investigate("star_story")
	check(not again.ok and state.value.dust == dust and state.value.wander.found.count("star_story") == 1, "Finding a page twice grants nothing twice")
	for entry in wander.location("meadow").points:
		if not entry.get("secret", false): wander.investigate(entry.id)
	var order: Array = wander.story_pages().map(func(item: Dictionary) -> String: return item.id)
	check(order == ["meadow_story", "star_story"], "The book keeps the island's order: " + str(order))
	# A light-gated secret: hidden in the wrong light, shown in the right one,
	# and kept once found whatever the light becomes.
	for entry in wander.location("mosswild").points:
		if entry.id == "moss_frogs": wander.investigate(entry.id)
	state.value.atmosphere = MoonSanctuary.shared_data().default
	check(not wander.visible("moss_choir") and wander.secret_hint("mosswild") != "", "The frog choir waits for its light, and its clue shows")
	state.value.atmosphere = "deep_night"
	check(wander.visible("moss_choir"), "In deep night the frog choir glimmers")
	var palettes: int = state.value.wander.palettes.size()
	check(wander.investigate("moss_choir").ok and state.value.wander.palettes.size() == palettes + 1, "The choir gives its colour once")
	state.value.atmosphere = MoonSanctuary.shared_data().default
	check(wander.visible("moss_choir") and wander.found("moss_choir") and wander.secret_hint("mosswild") == "", "Once found it stays found in any light, and the clue is gone")
	check(not wander.investigate("moss_choir").ok and state.value.wander.palettes.size() == palettes + 1, "…and never gives its colour twice")
	check(not wander.investigate("no_such_point").ok, "An unknown point is refused")

func journal_checks() -> void:
	var catalog := MoonCatalog.new()
	var state := MoonState.new()
	state.value.familiars = catalog.section("familiars").map(func(item: Dictionary) -> String: return item.id)
	var journal := MoonJournal.new(state, catalog)
	var item: Dictionary = journal.data.projects[0]
	state.value.journal = {"done": [item.id]}
	var palettes: Array = state.value.wander.palettes.duplicate()
	var result := journal.finish(item.id)
	check(not result.ok and state.value.journal.done.count(item.id) == 1 and state.value.wander.palettes == palettes, "A finished project cannot be finished again")
	check(not journal.finish("no_such_project").ok, "An unknown project is refused")
	var dream: Array = journal.data.projects.filter(func(entry: Dictionary) -> bool: return entry.get("aspiration", false))
	state.value.familiars = ["button"]
	check(not dream.is_empty() and not journal.visible(dream[0]) and not journal.finish(dream[0].id).ok, "A longer dream is not offered before enough friends are home")

func follow_checks() -> void:
	var catalog := MoonCatalog.new()
	var state := MoonState.new()
	var wander := MoonWandering.new(state, catalog)
	var journal := MoonJournal.new(state, catalog)
	var wardrobe := MoonWardrobe.new(state, catalog)
	var ideas := MoonIdeas.new(state, catalog, wander, journal, wardrobe)
	# Own everything in one collection, then follow it.
	var group: Dictionary = wardrobe.data.collections[0]
	for member in wardrobe.members(group.id):
		match str(member.kind):
			"colour": state.value.wander.palettes.append(member.id)
	journal.follow(group.id)
	var count := wardrobe.progress(group.id)
	var list := ideas.suggestions()
	var follow: Array = list.filter(func(entry: Dictionary) -> bool: return entry.kind == "follow")
	if count.x >= count.y:
		check(not follow.is_empty() and follow[0].text.contains("is complete") and follow[0].page == "Collections", "A completed followed collection suggests choosing another")
	else:
		check(not follow.is_empty() and follow[0].text.contains("Following"), "A followed collection always shows its progress, with or without a next step")
	journal.follow("")
	check(ideas.suggestions().filter(func(entry: Dictionary) -> bool: return entry.kind == "follow").is_empty() or journal.following() == "", "Unfollowing clears the followed line")

func save_checks() -> void:
	var catalog := MoonCatalog.new()
	var path := "user://edge-cases-save.json"
	for name in DirAccess.get_files_at("user://"):
		if name.begins_with("edge-cases-save.json"): DirAccess.remove_absolute("user://" + name)
	var state := MoonState.new()
	state.value.familiars = catalog.section("familiars").map(func(item: Dictionary) -> String: return item.id)
	var wander := MoonWandering.new(state, catalog)
	wander.open("mosswild")
	wander.investigate("moss_frogs")
	state.value.journal = {"done": ["cosy_corner"], "follow": "mosswild_grove"} if MoonJournal.new(state, catalog).project("cosy_corner").size() > 0 else {"done": [], "follow": "mosswild_grove"}
	state.value.atmosphere = "deep_night" if MoonSanctuary.new(state).available("deep_night") else MoonSanctuary.shared_data().default
	if state.value.atmosphere == "deep_night": wander.investigate("moss_choir")
	var store := MoonSaveStore.new(catalog, path)
	check(store.save(state), "A save with finds, a secret, a followed collection and a light writes")
	var back := MoonSaveStore.new(catalog, path).load_state()
	check(back.value.wander.found == state.value.wander.found and back.value.wander.palettes == state.value.wander.palettes, "Finds and colours come back exactly")
	check(back.value.journal == state.value.journal and back.value.atmosphere == state.value.atmosphere, "Journal, follow and light come back exactly")
	for name in DirAccess.get_files_at("user://"):
		if name.begins_with("edge-cases-save.json"): DirAccess.remove_absolute("user://" + name)
