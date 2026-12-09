extends SceneTree

# Progression by kind of player. The journey bot (player_journey_review.gd)
# measures the greedy completionist; this probe asks what the other routes
# can reach and what an established original-game player meets next. It
# prints a report and checks only invariants: every route has something to
# do at its start, and an established save has new goals without losing
# anything it had.

var checks := 0
var failures := 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _initialize() -> void:
	call_deferred("run")

func world(state: MoonState) -> Dictionary:
	var catalog := MoonCatalog.new()
	var companions := MoonCompanions.new(state, catalog)
	return {"catalog": catalog, "wander": MoonWandering.new(state, catalog), "journal": MoonJournal.new(state, catalog, companions), "wardrobe": MoonWardrobe.new(state, catalog), "companions": companions}

func run() -> void:
	print("ROUTES — what each kind of player can reach")
	# 1. Character creation first: a fresh save straight after the opening.
	var fresh := MoonState.new()
	var w := world(fresh)
	var looks: Array = w.wardrobe.data.looks.filter(func(item: Dictionary) -> bool: return w.wardrobe.available(item))
	var parts: Array = MoonKeeperCatalog.new().data.parts.filter(func(part: Dictionary) -> bool: return part.starter)
	print("  Creation first: %d looks, %d starter parts, %d earned colours; journal pages open after the first friend (about 12 taps)" % [looks.size(), parts.size(), fresh.value.wander.palettes.size()])
	check(looks.size() >= 4 and parts.size() >= 20, "A creation-first player has real choice at once")
	# 2. Exploration first: what is open with no friends, and with one.
	var open_now: Array = w.wander.data.locations.filter(func(place: Dictionary) -> bool: return w.wander.open(place.id)).map(func(place: Dictionary) -> String: return place.id)
	fresh.value.familiars = ["button"]
	var open_one: Array = w.wander.data.locations.filter(func(place: Dictionary) -> bool: return w.wander.open(place.id)).map(func(place: Dictionary) -> String: return place.id)
	print("  Exploration first: open at once %s; with one friend %s; Starfall needs five friends" % [str(open_now), str(open_one)])
	check(open_now.size() >= 1, "An explorer can wander from the start")
	# 3. Fashion first: where looks come from.
	var sources := {}
	for item in w.wardrobe.data.looks:
		var kind: String = item.source.keys()[0]
		sources[kind] = int(sources.get(kind, 0)) + 1
	print("  Fashion: %d looks by source %s; %d collections of 2+ looks; Neon Menagerie has no starter or familiar look" % [w.wardrobe.data.looks.size(), str(sources), w.wardrobe.data.collections.size()])
	# 4. Decorating: price of everything against Dust from finds.
	var prices := 0
	for decor in w.catalog.section("decorations"): prices += int(decor.get("cost", decor.get("price", 0)))
	var find_dust := 0
	for place in w.wander.data.locations:
		for entry in place.points: find_dust += int(entry.get("reward", {}).get("dust", 0))
	print("  Decorating: all treasures cost %d Dust; finds give %d Dust; the rest comes from the board and crafting" % [prices, find_dust])
	# 5. Established: the complete original-game save, migrated.
	var store := MoonSaveStore.new(w.catalog, "user://route-probe.json")
	for suffix in ["", ".bak", ".tmp"]: DirAccess.remove_absolute("user://route-probe.json" + suffix)
	DirAccess.copy_absolute(ProjectSettings.globalize_path("res://tests/fixtures/android_complete_v1.json"), ProjectSettings.globalize_path("user://route-probe.json"))
	var established := store.load_state()
	var e := world(established)
	var friends: int = established.value.familiars.size()
	var shown: Array = e.journal.visible_projects()
	var ready: Array = shown.filter(func(item: Dictionary) -> bool: return e.journal.progress(item).ready)
	var dreams: Array = shown.filter(func(item: Dictionary) -> bool: return item.get("aspiration", false))
	var dreams_ready: Array = dreams.filter(func(item: Dictionary) -> bool: return e.journal.progress(item).ready)
	var points := 0
	var waiting_secrets := 0
	for place in e.wander.data.locations:
		for entry in place.points:
			points += 1
			if entry.get("secret", false) and entry.id not in established.value.wander.found: waiting_secrets += 1
	print("  Established: %d friends, %d decor kept, %d/%d finds, %d/%d journal pages shown (%d ready at once), %d longer dreams (%d ready), %d secrets waiting" % [friends, established.value.owned_decor.size(), established.value.wander.found.size(), points, shown.size(), e.journal.data.projects.size(), ready.size(), dreams.size(), dreams_ready.size(), waiting_secrets])
	check(friends == 8, "The established save keeps all eight friends")
	check(dreams.size() == 6, "An established player sees every longer dream")
	check(ready.size() < shown.size(), "An established player still has journal pages to work toward")
	check(waiting_secrets == 5, "Every secret is new to an original-game player")
	for suffix in ["", ".bak", ".tmp"]: DirAccess.remove_absolute("user://route-probe.json" + suffix)
	print("ROUTE PROBE: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
