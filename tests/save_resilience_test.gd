extends SceneTree

# The save, treated badly. Every file state that stopping the game at any
# point of a write can leave; thousands of damaged saves; the largest save
# the game can make; and the game itself closed in the middle of things.
# A damaged file is never overwritten without a copy, and nothing a player
# confirmed is lost. tools/save_kill_review.py does the same with a real
# process, really killed.

const SAVE := "user://save-resilience.json"
# Bytes to write over others. Godot logs an engine error of its own for
# broken UTF-8 and for absurd exponents; those are refused the same way.
const ODD_BYTES := [1, 10, 32, 34, 39, 44, 45, 48, 57, 58, 65, 91, 92, 93, 109, 123, 125, 127]
var checks := 0
var failures := 0
var catalog := MoonCatalog.new()
var rng := RandomNumberGenerator.new()

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		if failures < 40: printerr("FAIL: " + label)

func clean() -> void:
	for file in DirAccess.get_files_at("user://"):
		if file.begins_with(SAVE.get_file()): DirAccess.remove_absolute(ProjectSettings.globalize_path("user://" + file))

func put(suffix: String, bytes: PackedByteArray) -> void:
	var file := FileAccess.open(SAVE + suffix, FileAccess.WRITE)
	file.store_buffer(bytes)
	file.close()

func bytes_of(suffix: String = "") -> PackedByteArray:
	return FileAccess.get_file_as_bytes(SAVE + suffix) if FileAccess.file_exists(SAVE + suffix) else PackedByteArray()

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	rng.seed = 12
	interrupted_writes()
	damaged_files()
	damaged_contents()
	largest()
	await closed_midway()
	clean()
	print("SAVE RESILIENCE: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)

func written(dust: int) -> PackedByteArray:
	var state := MoonState.new()
	state.value.dust = dust
	return JSON.stringify(state.value).to_utf8_buffer()

# save() writes .tmp, checks it, copies the live file to .bak, then renames
# .tmp over the live file. Stopped anywhere in that, the player has either
# the last thing they did or the one before; never less.
func interrupted_writes() -> void:
	var older := written(1)
	var last := written(2)
	var next := written(3)
	var cases: Array = [["before anything", last, older, PackedByteArray(), 2], ["as it starts over the older one", last, older, next, 2], ["after the rename", next, last, PackedByteArray(), 3],
		["with the live file gone and the new one whole", PackedByteArray(), last, next, 3], ["with the live file gone and the new one cut short", PackedByteArray(), last, next.slice(0, next.size() / 2), 2],
		["the very first save, not yet renamed", PackedByteArray(), PackedByteArray(), next, 3]]
	for part in 12: cases.append(["with .tmp cut at %d/12" % part, last, older, next.slice(0, next.size() * part / 12), 2])
	for part in 12: cases.append(["with .bak cut at %d/12" % part, last, last.slice(0, last.size() * part / 12), next, 2])
	for item in cases:
		clean()
		for pair in [["", item[1]], [".bak", item[2]], [".tmp", item[3]]]:
			if not pair[1].is_empty(): put(pair[0], pair[1])
		var store := MoonSaveStore.new(catalog, SAVE)
		var state := store.load_state()
		check(store.writable and int(state.value.dust) == item[4], "Stopped %s: %d, not %d" % [item[0], int(state.value.dust), item[4]])
		state.value.dust = 9
		check(store.save(state) and int(MoonSaveStore.new(catalog, SAVE).load_state().value.dust) == 9, "and the game goes on: " + item[0])
	# A file cut short to nothing at all, as a full disk or lost power leaves.
	clean()
	put("", PackedByteArray())
	FileAccess.open(SAVE, FileAccess.WRITE).close()
	put(".bak", last)
	var store := MoonSaveStore.new(catalog, SAVE)
	check(int(store.load_state().value.dust) == 2 and store.writable, "An empty live file falls back")
	# Damaged by something else between two saves: never copied over the good
	# copy, even by a game that has been saving all along.
	clean()
	var state := MoonState.new()
	for dust in [1, 2]:
		state.value.dust = dust
		check(store.save(state), "Saving along")
	put("", last.slice(0, 40))
	state.value.dust = 3
	check(store.save(state) and int(store.read_file(SAVE + ".bak").dust) == 1 and int(store.read_file(SAVE).dust) == 3, "A file damaged meanwhile does not reach the copy")

# A lived-in save to damage.
func rich() -> Dictionary:
	var state := MoonState.new()
	var value: Dictionary = state.value
	value.familiars = catalog.section("familiars").map(func(entry: Dictionary) -> String: return str(entry.id))
	value.owned_decor = ["crescent_mirror", "velvet_cushion", "moon_lamp"].filter(func(id: String) -> bool: return not catalog.find_entry("decorations", id).is_empty())
	value.placements = {"wall": "crescent_mirror"}
	value.inventory = {"botanical_1": 4}
	value.wander.found = ["meadow_signpost"]
	value.atelier.unlocked = ["moon_pendant"]
	value.wander.notes = ["button_supper"]
	value.journal.done = ["cosy_corner"]
	var looks: Array = MoonKeeperCatalog.new().data.review_looks
	for index in 3: value.atelier.keeper_designs.append({"id": "%032x" % (index + 1), "name": "Keeper %d" % index, "notes": "", "appearance": looks[index].appearance.duplicate(true), "revision": 1})
	value.atelier.keeper_companions = {"%032x" % 1: "hex"}
	value["arrangements"] = [{"name": "One", "placements": {"wall": "crescent_mirror"}, "atmosphere": "moonlit"}]
	value.tales.active = {"button_table": {"stage": "the_table", "picks": {"treat": "dreamcap_tea"}, "scenes": {"button_table_setting": MoonTales.new(state, catalog).selection("button_table", "button_table_setting")}}}
	value.tales.done = {"hex_spell": {"picks": {"cast": "sung"}}, "velvet_masquerade": {"picks": {}, "keepers": {"guest": {"id": "%032x" % 1, "name": "Keeper 0", "appearance": looks[0].appearance.duplicate(true)}}}}
	return value

func damaged_files() -> void:
	var whole := JSON.stringify(rich()).to_utf8_buffer()
	check(MoonSaveStore.new(catalog, SAVE).valid(JSON.parse_string(whole.get_string_from_utf8())), "The lived-in save is valid to begin with")
	var recovered := 0
	for turn in 160:
		var hurt := whole.duplicate()
		if turn < 40: hurt = hurt.slice(0, int(whole.size() * turn / 40.0))
		else:
			for flips in rng.randi_range(1, 4): hurt[rng.randi_range(0, hurt.size() - 1)] = ODD_BYTES[rng.randi_range(0, ODD_BYTES.size() - 1)]
		clean()
		put("", hurt)
		if turn % 2 == 0: put(".bak", whole)
		var store := MoonSaveStore.new(catalog, SAVE)
		var state := store.load_state()
		var still_good := store.valid_source(store.read_file(SAVE))
		check(bytes_of() == hurt, "Loading never rewrites the file")
		if turn % 2 == 0:
			check(store.writable and state.value.familiars.size() == 8, "The copy steps in")
			if not still_good and not hurt.is_empty():
				recovered += 1
				check(Array(DirAccess.get_files_at("user://")).any(func(name: String) -> bool: return name.begins_with(SAVE.get_file() + ".damaged-")), "and the damaged file is kept")
		elif not still_good:
			check(not store.writable and not store.save(MoonState.new()) and bytes_of() == hurt, "With no copy, nothing is written over it")
	print("  160 damaged files: %d recovered from the copy, none overwritten" % recovered)

# One value anywhere in the document replaced by something else entirely.
# It must be judged, never crash; and what is judged valid must save.
func damaged_contents() -> void:
	var oddities: Array = [null, true, -1, 0.5, 1e300, "", "moon", "{friends}", [], {}, ["moon"], {"id": 3}, NAN]
	var judged := {true: 0, false: 0}
	var store := MoonSaveStore.new(catalog, SAVE)
	for turn in 6000:
		var document: Variant = JSON.parse_string(JSON.stringify(rich())) if turn % 50 == 0 else null
		if document != null: fresh_copy = document
		var copy: Dictionary = fresh_copy.duplicate(true)
		var at: Variant = copy
		var key: Variant = null
		while true:
			var keys: Array = at.keys() if at is Dictionary else range(at.size())
			if keys.is_empty(): break
			key = keys[rng.randi_range(0, keys.size() - 1)]
			if not (at[key] is Dictionary or at[key] is Array) or at[key].is_empty() or rng.randf() < 0.15: break
			at = at[key]
		if key == null: continue
		match rng.randi_range(0, 3):
			0:
				if at is Dictionary: at.erase(key)
				else: at.remove_at(key)
			1 when at is Dictionary: at["moon"] = oddities[rng.randi_range(0, oddities.size() - 1)]
			_: at[key] = oddities[rng.randi_range(0, oddities.size() - 1)]
		judged[store.valid(copy)] += 1
	check(judged[true] + judged[false] > 5500 and judged[false] > judged[true], "Every oddity is judged: %s" % str(judged))
	print("  6000 altered documents judged without a fault: %s" % str(judged))

var fresh_copy: Dictionary = {}

func largest() -> void:
	clean()
	var value := rich()
	var looks: Array = MoonKeeperCatalog.new().data.review_looks
	value.atelier.keeper_designs = range(64).map(func(index: int) -> Dictionary: return {"id": "%032x" % (index + 1), "name": "N".repeat(40), "notes": "n".repeat(280), "appearance": looks[index % looks.size()].appearance.duplicate(true), "revision": 1, "identity": {"title": "t".repeat(40), "pronouns": "p".repeat(24)}})
	value.atelier.designs = range(64).map(func(index: int) -> Dictionary: return {"id": "%032x" % (index + 500), "name": "D", "appearance": MoonAtelierCatalog.new().default_appearance(), "revision": 1})
	value.atelier["keeper_outfits"] = range(MoonWardrobe.MAX_OUTFITS).map(func(index: int) -> Dictionary:
		var outfit := MoonWardrobe.new().capture(looks[index % looks.size()].appearance)
		outfit["id"] = "%032x" % (index + 900)
		outfit["name"] = "Outfit"
		return outfit)
	value["arrangements"] = range(6).map(func(index: int) -> Dictionary: return {"name": "Room %d" % index, "placements": {"wall": "crescent_mirror"}, "atmosphere": "moonlit"})
	var state := MoonState.new()
	state.value = value
	var store := MoonSaveStore.new(catalog, SAVE)
	for part in ["keeper_designs", "designs", "keeper_outfits"]:
		var alone := rich()
		alone.atelier[part] = value.atelier[part]
		check(store.valid(alone), "Full " + part)
	check(MoonSanctuary.new().valid_arrangements(value.arrangements, catalog, value.owned_decor), "Full arrangements")
	check(store.save(state), "The largest save there can be is saved")
	var first := bytes_of()
	var started := Time.get_ticks_msec()
	for round in 25:
		state = MoonSaveStore.new(catalog, SAVE).load_state()
		check(MoonSaveStore.new(catalog, SAVE).save(state), "Round %d" % round)
	var each := (Time.get_ticks_msec() - started) / 25.0
	check(JSON.stringify(JSON.parse_string(bytes_of().get_string_from_utf8()), "", true) == JSON.stringify(JSON.parse_string(first.get_string_from_utf8()), "", true), "Twenty-five times round, nothing has drifted")
	print("  largest save: %d KB; loading and saving it takes %.0f ms here (a phone is slower)" % [first.size() / 1024, each])

# The app, closed without warning in the middle of things, and opened again.
# Nothing is flushed on the way out: what counts is what was already written.
var app: Control

func settle(frames: int = 5) -> void:
	for frame in frames: await process_frame

func open_app() -> void:
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	root.add_child(app)
	await settle()

func lose_power() -> void:
	app.store.writable = false

	app.audio.stop_all()
	app.queue_free()
	await settle()

func closed_midway() -> void:
	clean()
	root.size = Vector2i(540, 960)
	await open_app()
	app.close_overlay()
	app.state.value.tutorial = 6
	app.state.value.familiars = ["button", "hex"]
	app.state.value.owned_decor = ["crescent_mirror"]
	app.store.save(app.state)
	# An offering, straight after it is brewed.
	var offering: String = app.catalog.find_entry("familiars", "morel").offering
	app.state.value.familiars = ["button", "hex", "cinder", "wisp", "selene", "velvet", "nyx"]
	app.state.value.inventory = app.catalog.find_entry("recipes", offering).requirements.duplicate()
	app.craft(offering)
	await lose_power()
	await open_app()
	check(int(app.state.value.offerings.get(offering, 0)) == 1 and app.state.value.inventory.values().all(func(count: Variant) -> bool: return int(count) == 0), "Brewed is brewed: one offering, and the ingredients spent once")
	# A friend, as the arrival is still being shown.
	var dust: int = int(app.state.value.dust)
	app.summon("morel")
	var after: int = int(app.state.value.dust)
	await lose_power()
	await open_app()
	check("morel" in app.state.value.familiars and int(app.state.value.offerings[offering]) == 0 and int(app.state.value.dust) == after and after > dust, "An arrival and its gift are one thing")
	check(not app.progression.summon("morel").ok, "and cannot be had again")
	# A treasure being placed.
	app.close_overlay()
	app.place("wall", "crescent_mirror")
	await lose_power()
	await open_app()
	check(app.state.value.placements.get("wall", "") == "crescent_mirror", "A placed treasure stays placed")
	# A conversation, between two answers.
	app.close_overlay()
	app.tales_view.begin("button_table")
	app.tales_view.open("button_table")
	var stage: Dictionary = app.tales.stage("button_table")
	var asked := 0
	for index in stage.beats.size():
		if stage.beats[index].has("options"):
			asked = index
			break
	app.tales_view.answer_beat("button_table", asked, str(stage.beats[asked].options[0].id))
	await lose_power()
	await open_app()
	check(app.tales.active("button_table") and app.tales.resume_beat("button_table") == asked + 1, "A conversation goes on after the last answer")
	# A sketch, unsaved.
	app.close_overlay()
	var view: MoonKeeperView = app.atelier_view.keeper_view
	view.open_keeper("")
	view.choose_color("hair_primary", app.atelier.keepers.data.palettes.teal)
	view.flush()

	await lose_power()
	await open_app()
	check(app.state.value.atelier.keeper_designs.is_empty() and app.atelier_view.keeper_view.sketch_waiting(), "An unsaved sketch is waiting, and not yet a Keeper")
	app.close_overlay()
	app.atelier_view.keeper_view.resume_sketch()
	check(JSON.stringify(app.atelier_view.keeper_view.draft.value.appearance.colors.hair_primary) == JSON.stringify(app.atelier.keepers.data.palettes.teal), "just as it was")
	# A reward, the moment it is given.
	app.atelier_view.keeper_view.leave("Home")
	app.close_overlay()
	var made: Dictionary = app.atelier.save_keeper("", "Juniper", "", app.atelier.keepers.default_appearance())
	app.atelier.hang_portrait(made.id, str(app.store.frames[0].id))
	var project := ""
	for item in app.journal.visible_projects():
		if app.journal.progress(item).ready: project = item.id
	if not project.is_empty():
		app.journal_view.finish_project(project)
		var colours: Array = app.state.value.wander.palettes.duplicate()
		await lose_power()
		await open_app()
		check(project in app.state.value.journal.done and app.state.value.wander.palettes == colours and not app.journal.finish(project).ok, "A finished page and its colour are kept together, once")
	else: check(false, "There is a page to finish")
	# Starting again: nothing half-told comes along, and the old sanctuary is
	# kept in a copy.
	app.close_overlay()
	app.state.value.tales.active.erase("button_table")
	app.state.value.tales.done["button_table"] = {"picks": {}}
	app.tales_view.tell_again("button_table", Callable())
	check(app.tales_view.half_told("button_table"), "A tale is being told again")
	app.tales_ready_seen = 3
	var copies := func() -> int: return Array(DirAccess.get_files_at("user://")).filter(func(name: String) -> bool: return name.begins_with(SAVE.get_file() + ".")).size()
	var copies_before: int = copies.call()
	app.close_overlay()
	app.reset_game()
	check(not app.tales_view.half_told("button_table") and app.tales_ready_seen == 0, "Starting again begins every tale afresh")
	check(app.state.value.familiars.is_empty() and copies.call() > copies_before, "and the old sanctuary is kept in a copy")
	check(MoonSaveStore.new(app.catalog, SAVE).load_state().value.familiars.is_empty(), "and the new one is saved")
	app.close_overlay()
	app.audio.stop_all()
	app.queue_free()
	await create_timer(0.4).timeout
