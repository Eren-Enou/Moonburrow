extends SceneTree

# Can everything be reached, whatever order it is done in? Two dozen players
# choose at random among what the game offers them at that moment, from a
# fresh save and from three real older ones, and stop only when nothing new
# is on offer. The Forage board is taken as given (ingredients are always
# obtainable); Moon Dust is NOT: only Dust the game hands out along the way
# is spent, so nothing here depends on harvesting for money.
#
# After every step: the save is valid, nothing earlier was taken away, and
# wherever the game points the player is somewhere they can go. At the end
# nothing is left unreached.

const SAVE := "user://progression-audit.json"
const PLAYERS := 24
var checks := 0
var failures := 0
var catalog := MoonCatalog.new()
var state: MoonState
var store: MoonSaveStore
var progression: MoonProgression
var wandering: MoonWandering
var companions: MoonCompanions
var journal: MoonJournal
var wardrobe: MoonWardrobe
var sanctuary: MoonSanctuary
var tales: MoonTales
var atelier: MoonAtelier
var rng := RandomNumberGenerator.new()
var wrong := {}

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		# One line per kind of problem, however many steps meet it.
		wrong[label] = int(wrong.get(label, 0)) + 1
		failures += 1
		if int(wrong[label]) == 1: printerr("FAIL: " + label)

func clean() -> void:
	for file in DirAccess.get_files_at("user://"):
		if file.begins_with(SAVE.get_file()): DirAccess.remove_absolute(ProjectSettings.globalize_path("user://" + file))

func _initialize() -> void:
	call_deferred("run")

func begin(fixture: String) -> void:
	clean()
	store = MoonSaveStore.new(catalog, SAVE)
	if not fixture.is_empty(): DirAccess.copy_absolute(ProjectSettings.globalize_path("res://tests/fixtures/" + fixture), ProjectSettings.globalize_path(SAVE))
	state = store.load_state()
	check(store.writable, "%s loads" % fixture)
	progression = MoonProgression.new(state, catalog)
	wandering = MoonWandering.new(state, catalog)
	companions = MoonCompanions.new(state, catalog)
	journal = MoonJournal.new(state, catalog, companions)
	wardrobe = MoonWardrobe.new(state, catalog)
	sanctuary = MoonSanctuary.new(state)
	tales = MoonTales.new(state, catalog, journal)
	atelier = MoonAtelier.new(state, store)

func gather(requirements: Dictionary) -> void:
	for id in requirements: state.value.inventory[id] = maxi(int(state.value.inventory.get(id, 0)), int(requirements[id]))

func brew(recipe_id: String) -> bool:
	var recipe := catalog.find_entry("recipes", recipe_id)
	if not progression.available(recipe): return false
	gather(recipe.requirements)
	return progression.craft(recipe_id).ok

func dressed() -> Dictionary:
	var looks: Array = wardrobe.data.looks.filter(func(item: Dictionary) -> bool: return wardrobe.available(item))
	var look: Dictionary = wardrobe.apply(atelier.keepers.default_appearance(), looks[rng.randi_range(0, looks.size() - 1)])
	var colours: Array = atelier.keepers.data.palettes.values().map(func(entry: Variant) -> Variant: return entry) + state.value.wander.palettes.map(func(id: String) -> Array: return wandering.data.palettes[id].rgba)
	look.colors.hair_primary = colours[rng.randi_range(0, colours.size() - 1)].duplicate()
	return look

# Everything the game would let the player do now that could matter.
func offered() -> Array:
	var value: Dictionary = state.value
	var acts: Array = []
	for familiar in catalog.section("familiars"):
		if familiar.id not in value.familiars and value.familiars.size() >= int(familiar.unlock): acts.append(["friend", familiar.id])
		if familiar.id in value.familiars:
			if not companions.treat_known(familiar.id) and progression.available(catalog.find_entry("recipes", familiar.offering)): acts.append(["treat", familiar.id])
			if companions.content(familiar.id) and not companions.note_known(familiar.id): acts.append(["visit", familiar.id])
	for place in wandering.data.locations:
		if not wandering.open(place.id): continue
		for entry in wandering.visible_points(place.id):
			if not wandering.found(entry.id): acts.append(["find", entry.id])
	for decor in catalog.section("decorations"):
		if decor.id not in value.owned_decor and int(value.dust) >= int(decor.price): acts.append(["buy", decor.id])
	for item in journal.visible_projects():
		if journal.progress(item).ready: acts.append(["finish", item.id])
	for item in tales.data.tales:
		if tales.available(item.id): acts.append(["begin", item.id])
		elif tales.active(item.id): acts.append(["tell", item.id])
	for id in ["moon_pendant"]:
		if not atelier.registry.owned(id, value.atelier.unlocked) and value.familiars.size() >= int(atelier.registry.entry("parts", id).unlock_familiars): acts.append(["keepsake", id])
	return acts

# Things that never run out: rearranging, changing the light, drawing.
func play() -> void:
	match rng.randi_range(0, 4):
		0:
			var slots: Array = catalog.section("slots")
			var slot: Dictionary = slots[rng.randi_range(0, slots.size() - 1)]
			var fits: Array = state.value.owned_decor.filter(func(id: String) -> bool: return catalog.find_entry("decorations", id).category in slot.categories)
			if not fits.is_empty(): progression.place(slot.id, fits[rng.randi_range(0, fits.size() - 1)], true)
		1:
			var lights: Array = sanctuary.data.atmospheres.filter(func(item: Dictionary) -> bool: return sanctuary.available(item.id))
			state.value["atmosphere"] = lights[rng.randi_range(0, lights.size() - 1)].id
		2:
			var made: Array = state.value.atelier.keeper_designs
			if made.size() < 8: atelier.save_keeper("", "K%d" % made.size(), "", dressed())
			else:
				var record: Dictionary = made[rng.randi_range(0, made.size() - 1)]
				atelier.save_keeper(record.id, record.name, "", dressed())
		3:
			var made: Array = state.value.atelier.keeper_designs
			if made.is_empty(): return
			var id: String = made[rng.randi_range(0, made.size() - 1)].id
			atelier.hang_portrait(id, str(store.frames[0].id))
			if not state.value.familiars.is_empty(): atelier.set_companion(id, state.value.familiars[rng.randi_range(0, state.value.familiars.size() - 1)])
			if atelier.outfits().size() < 6: atelier.save_outfit("Outfit", atelier.keeper(id).appearance)
		4:
			if state.value.atelier.designs.size() < 4: atelier.save_design("", "D", atelier.registry.default_appearance())
			if not state.value.atelier.designs.is_empty() and not state.value.familiars.is_empty(): atelier.display(state.value.atelier.designs[0].id, state.value.familiars[0])

func act(choice: Array) -> void:
	var id := str(choice[1])
	var ok := true
	match str(choice[0]):
		"friend": ok = brew(catalog.find_entry("familiars", id).offering) and progression.summon(id).ok
		"treat": ok = brew(catalog.find_entry("familiars", id).offering) and companions.share(id).ok
		"visit":
			# As the room does when a friend is tapped.
			var said := companions.speak(id)
			if not said.note.is_empty() and said.note not in state.value.wander.notes: state.value.wander.notes.append(said.note)
		"find": ok = wandering.investigate(id).ok
		"buy": ok = progression.buy(id).ok
		"finish": ok = journal.finish(id).ok
		"begin": ok = tales.start(id).ok
		"keepsake":
			gather(atelier.registry.entry("parts", id).requirements)
			ok = atelier.craft(id).ok
		"tell":
			var stage := tales.stage(id)
			match str(stage.type):
				"choose":
					var options: Array = stage.options
					ok = tales.advance(id, str(options[rng.randi_range(0, options.size() - 1)].id)).ok
				"give":
					for offering in stage.offerings: brew(offering)
					# Every treat may still be locked this early; then it waits.
					if not tales.offerings_ready(id).is_empty(): ok = tales.advance(id, str(tales.offerings_ready(id).front())).ok
				"keeper":
					if not state.value.atelier.keeper_designs.is_empty(): ok = tales.advance(id, str(state.value.atelier.keeper_designs[0].id)).ok
				"stars":
					# A shape, every group woken in order, then look together.
					var options: Array = stage.options
					ok = tales.choose_sky(id, str(options[rng.randi_range(0, options.size() - 1)].id)).ok
					for group in MoonTales.sky_groups(stage, tales.sky_choice(id)): ok = ok and tales.wake_stars(id, group + 1).ok
					ok = ok and tales.advance(id, "").ok
				"conversation":
					for beat in stage.beats:
						if beat.has("options"): tales.answer(id, beat.id, beat.options[rng.randi_range(0, beat.options.size() - 1)].id, "Ours")
					ok = tales.advance(id, "").ok
				"name": ok = (tales.advance(id, str(stage.suggestions[0])) if rng.randi_range(0, 1) == 0 or not stage.get("optional", false) else tales.pass_by(id)).ok
				"experiment":
					var experiment := MoonExperiments.def(str(stage.experiment))
					var first := rng.randi_range(0, experiment.specimens.size() - 1)
					tales.set_beside(id, experiment.specimens[first].id)
					tales.set_beside(id, experiment.specimens[(first + rng.randi_range(1, experiment.specimens.size() - 1)) % experiment.specimens.size()].id)
					tales.encourage(id, experiment.methods[rng.randi_range(0, experiment.methods.size() - 1)].id)
					ok = tales.observe(id).ok and tales.keep_discovery(id).ok and tales.advance(id, "").ok
				_:
					if tales.ready(id): ok = tales.advance(id, "").ok
	check(ok, "%s %s was offered, and works" % choice)

# Everything that is kept for good, as one comparable list.
func kept() -> Array:
	var value: Dictionary = state.value
	return value.familiars.map(func(id: String) -> String: return "friend " + id) + value.wander.found.map(func(id: String) -> String: return "find " + id) + value.wander.notes.map(func(id: String) -> String: return "story " + id) \
		+ value.wander.palettes.map(func(id: String) -> String: return "colour " + id) + value.owned_decor.map(func(id: String) -> String: return "treasure " + id) + value.journal.done.map(func(id: String) -> String: return "page " + id) \
		+ value.tales.done.keys().map(func(id: String) -> String: return "tale " + id) + value.milestones.map(func(id: String) -> String: return "milestone " + id) + value.atelier.unlocked.map(func(id: String) -> String: return "keepsake " + id) \
		+ wardrobe.data.looks.filter(func(item: Dictionary) -> bool: return wardrobe.available(item)).map(func(item: Dictionary) -> String: return "look " + item.id) \
		+ sanctuary.data.atmospheres.filter(func(item: Dictionary) -> bool: return sanctuary.available(item.id)).map(func(item: Dictionary) -> String: return "light " + item.id)

func everything() -> Array:
	var all: Array = catalog.section("familiars").map(func(item: Dictionary) -> String: return "friend " + item.id) + catalog.section("decorations").map(func(item: Dictionary) -> String: return "treasure " + item.id) + catalog.section("milestones").map(func(item: Dictionary) -> String: return "milestone " + item.id)
	for place in wandering.data.locations: all += place.points.map(func(item: Dictionary) -> String: return "find " + item.id)
	all += wandering.data.notes.map(func(item: Dictionary) -> String: return "story " + item.id) + wandering.data.palettes.keys().map(func(id: String) -> String: return "colour " + id)
	all += journal.data.projects.map(func(item: Dictionary) -> String: return "page " + item.id) + tales.data.tales.map(func(item: Dictionary) -> String: return "tale " + item.id)
	all += wardrobe.data.looks.map(func(item: Dictionary) -> String: return "look " + item.id) + sanctuary.data.atmospheres.map(func(item: Dictionary) -> String: return "light " + item.id)
	all.append("keepsake moon_pendant")
	return all

# Wherever the game says to go next is somewhere the player can go.
func directions() -> void:
	for group in wardrobe.data.collections:
		var step := wardrobe.next_step(group.id)
		if step.is_empty(): continue
		match str(step.go.page):
			"Place": check(wandering.open(step.go.target) and wandering.visible(step.go.point), "%s points to a find that can be found" % group.id)
			"Craft": check(progression.available(catalog.find_entry("recipes", step.go.target)), "%s points to an offering that can be brewed" % group.id)
			"Journal": check(tales.status(step.go.target) != "waiting" if step.go.has("tale") else journal.visible(journal.project(step.go.target)), "%s points to a page that is showing" % group.id)
	for item in tales.data.tales:
		if not tales.active(item.id): continue
		var stage := tales.stage(item.id)
		# A treat part must always be possible: some listed treat brewable.
		if stage.type == "give": check(stage.offerings.any(func(id: String) -> bool: return progression.available(catalog.find_entry("recipes", id))), "%s asks only for treats that can be brewed by then" % item.id)
	for place in wandering.data.locations:
		if not wandering.open(place.id): check(not wandering.unlock_hint(place.id).is_empty(), "%s says how it opens" % place.id)

func live(fixture: String, number: int) -> int:
	begin(fixture)
	rng.seed = 1000 + number
	var all := everything()
	var had := kept()
	var first := had.duplicate()
	var steps := 0
	var quiet := 0
	var longest := 0
	while quiet < 900 and steps < 6000:
		steps += 1
		var choices := offered()
		# Some players fuss with the room; others do the next thing.
		if choices.is_empty() or rng.randf() < 0.35: play()
		else: act(choices[rng.randi_range(0, choices.size() - 1)])
		var now := kept()
		for thing in had: check(thing in now, "%s is never taken away" % thing)
		quiet = 0 if now.size() > had.size() else quiet + 1
		longest = maxi(longest, quiet)
		had = now
		if steps % 25 == 0:
			for thing in now: check(now.count(thing) == 1, "%s is had once" % thing)
			check(store.valid(state.value), "The save stays valid")
			directions()
		if now.size() == all.size(): break
	var missing := all.filter(func(thing: String) -> bool: return thing not in had)
	check(missing.is_empty(), "Player %d of %s reaches everything; missing: %s" % [number, fixture if not fixture.is_empty() else "a fresh save", str(missing)])
	for thing in first: check(thing in had, "%s was there from before and still is" % thing)
	# Asked again, nothing is given twice.
	var dust: int = int(state.value.dust)
	for familiar in catalog.section("familiars"):
		state.value.offerings[familiar.offering] = 1
		check(not progression.summon(familiar.id).ok, "A friend arrives once")
	for place in wandering.data.locations:
		for entry in place.points: wandering.investigate(entry.id)
	for item in journal.data.projects: check(not journal.finish(item.id).ok, "A page is finished once")
	for item in tales.data.tales: check(not tales.start(item.id).ok and not tales.advance(item.id, "").ok, "A tale is told once")
	for decor in catalog.section("decorations"): check(not progression.buy(decor.id).ok, "A treasure is bought once")
	progression.advance_milestones()
	check(int(state.value.dust) == dust and kept() == had, "Asking again gives nothing again")
	check(store.save(state) and MoonSaveStore.new(catalog, SAVE).load_state().value.familiars.size() == 8, "and the whole life saves and loads")
	# Loaded again, nothing in it is lost or changed, and saving that changes nothing.
	var written: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	var again := MoonSaveStore.new(catalog, SAVE)
	var reloaded := again.load_state()
	check(JSON.parse_string(JSON.stringify(reloaded.value)) == written, "The whole life loads back exactly as it was saved")
	check(again.save(reloaded) and JSON.parse_string(FileAccess.get_file_as_string(SAVE)) == written, "and saving it again writes the same life")
	return steps

func run() -> void:
	# What each treasure, colour and story costs in effort is set by content;
	# here: is there enough Dust without harvesting for it?
	begin("")
	var given := 0
	for familiar in catalog.section("familiars"): given += int(familiar.reward)
	for milestone in catalog.section("milestones"): given += int(milestone.reward)
	for place in wandering.data.locations:
		for entry in place.points: given += int(entry.get("reward", {}).get("dust", 0))
	var prices := 0
	for decor in catalog.section("decorations"): prices += int(decor.price)
	print("  Dust handed out along the way: %d. Every treasure together: %d" % [given + int(state.value.dust), prices])
	check(given + int(state.value.dust) >= prices, "Every treasure can be had without harvesting for Dust")
	var steps: Array = []
	for number in PLAYERS: steps.append(live("", number))
	steps.sort()
	print("  %d random players from a fresh save: everything reached after %d to %d choices (middle %d)" % [PLAYERS, steps.front(), steps.back(), steps[steps.size() / 2]])
	for fixture in ["android_complete_v1.json", "native_partial_v1.json", "native_animal_atelier_v2.json"]:
		var older: Array = []
		for number in 5: older.append(live(fixture, number))
		print("  from %s: after %s choices" % [fixture, str(older)])
	clean()
	for label in wrong:
		if int(wrong[label]) > 1: print("  (%d times) %s" % [wrong[label], label])
	print("PROGRESSION AUDIT: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)
