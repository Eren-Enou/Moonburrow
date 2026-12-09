extends SceneTree

# Longer dreams in the Moon Journal: optional, any two of several ideas,
# never one exact look, rewards permanent and given once. Collections carry
# an identity, their places and their familiar.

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
	print("ASPIRATIONS: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func domain_checks() -> void:
	var catalog := MoonCatalog.new()
	var state := MoonState.new()
	var wander := MoonWandering.new(state, catalog)
	var companions := MoonCompanions.new(state, catalog)
	var journal := MoonJournal.new(state, catalog, companions)
	var wardrobe := MoonWardrobe.new(state, catalog)
	check(journal.validate(catalog, wander).is_empty(), "Journal content is valid: " + str(journal.validate(catalog, wander)))
	check(wardrobe.validate().is_empty(), "Wardrobe content is valid: " + str(wardrobe.validate()))
	var dreams: Array = journal.data.projects.filter(func(item: Dictionary) -> bool: return item.get("aspiration", false))
	check(dreams.size() == 6, "Six longer dreams")
	for item in dreams:
		check(int(item.need) < item.ideas.size(), "%s offers a choice (%d of %d)" % [item.id, int(item.need), item.ideas.size()])
		check(int(item.friends) >= 5, "%s opens later in the game" % item.id)
		check(not journal.visible(item), "%s is hidden for a new player" % item.id)
	# A Celestial Sanctuary: light and a worn look, in any colours.
	state.value.familiars = catalog.section("familiars").map(func(entry: Dictionary) -> String: return entry.id)
	var celestial := journal.project("celestial_sanctuary")
	check(journal.visible(celestial) and not journal.progress(celestial).ready, "Visible once five friends are home; not ready yet")
	state.value["atmosphere"] = "deep_night"
	var keeper := {"id": "k1", "name": "Sky", "appearance": wardrobe.apply(MoonKeeperCatalog.new().default_appearance(), wardrobe.look("celestial"))}
	keeper.appearance.colors["cloth_primary"] = [0.9, 0.2, 0.2, 1.0]
	state.value.atelier.keeper_designs.append(keeper)
	check(journal.worn_collections() .has("astral_reverie"), "A Keeper in the Celestial pieces wears Astral Reverie, even in red")
	check(journal.progress(celestial).ready, "Deep night plus an Astral look: ready")
	var first := journal.finish("celestial_sanctuary")
	check(first.ok and "nebula" in state.value.wander.palettes, "Finishing gives Nebula")
	check(not journal.finish("celestial_sanctuary").ok and state.value.wander.palettes.count("nebula") == 1, "…once")
	# Keepers of Many Places: looks from three collections across Keepers.
	for look_id in ["hearthside", "moss_wanderer"]:
		state.value.atelier.keeper_designs.append({"id": look_id, "name": look_id, "appearance": wardrobe.apply(MoonKeeperCatalog.new().default_appearance(), wardrobe.look(look_id))})
	check(journal.worn_collections().size() >= 3, "Three Keepers wear three collections")
	check(journal.met({"kind": "keepers", "count": 4}) == false and journal.met({"kind": "wearing", "count": 3}), "Wearing three collections counts on its own")
	# The island's memory: story pages and secrets.
	for place in wander.data.locations:
		for point in place.points:
			if point.get("finale", false): state.value.wander.found.append(point.id)
	check(journal.met({"kind": "story", "count": 5}) and not journal.met({"kind": "secrets", "count": 1}), "Story pages count; secrets separately")
	# Rooms for every mood.
	check(journal.met({"kind": "lights", "count": 3}) and not journal.met({"kind": "lights", "count": 5}), "Three free lights; five need journal projects")
	state.value.placements = {"a": "star_lantern", "b": "moss_cushion", "c": "crystal_ball", "d": "cozy_lantern"}
	check(journal.met({"kind": "placed_collections", "count": 4}), "Treasures from four collections")
	# Wardrobe ideas.
	check(not journal.met({"kind": "collection_complete", "count": 1}) or wardrobe.data.collections.any(func(group: Dictionary) -> bool: return wardrobe.progress(group.id).x == wardrobe.progress(group.id).y), "A complete collection is counted only when complete")
	for group in wardrobe.data.collections:
		check(not str(group.get("about", "")).is_empty(), "%s has an identity" % group.id)
	# "Next" follows each collection's palette order, so the long-term
	# colours (longer dreams and secrets) come after the nearer ones.
	var far: Array = []
	for item in dreams: far.append(item.reward.palette)
	# Colours at the end of a Familiar Tale are a longer goal too.
	for tale in MoonTales.shared_data().tales:
		if tale.reward.has("palette"): far.append(tale.reward.palette)
	for place in wander.data.locations:
		for entry in place.points:
			if entry.get("secret", false) and entry.get("reward", {}).has("palette"): far.append(entry.reward.palette)
	for group in wardrobe.data.collections:
		var seen_far := false
		var ordered := true
		for id in group.palettes:
			if id in far: seen_far = true
			elif seen_far: ordered = false
		check(ordered, "%s lists its far colours last: %s" % [group.id, str(group.palettes)])

func ui_checks() -> void:
	var path := "user://test-aspirations.json"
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
	app.state.value.familiars = ["button", "morel"]
	app.show_page("Journal", true)
	await settle()
	check(app.content.find_child("LongerDreams", true, false) == null, "Two friends: no longer dreams yet")
	app.state.value.familiars = app.catalog.section("familiars").map(func(entry: Dictionary) -> String: return entry.id)
	app.show_page("Journal", true)
	await settle()
	check(app.content.find_child("LongerDreams", true, false) != null and app.content.find_child("Project_every_story", true, false) != null, "Everyone home: longer dreams, in their own section")
	app.show_page("Collections", true)
	await settle()
	var about := app.content.find_child("About_velvet_reverie", true, false) as Label
	check(about != null and about.text.contains("salon"), "Collections say what each one is")
	app.audio.stop_all()
	app.queue_free()
	await settle()
	for suffix in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(path + suffix)
