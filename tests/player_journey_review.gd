extends SceneTree

# Fresh-save player journey, measured. A deterministic "reasonable player"
# drives the same handlers the on-screen buttons call (intro, trail choice,
# Forage +1, tile taps, Store, Harvest, page navigation, Brew, altar, Decor,
# Place) and counts every tap. It plays until every familiar is home, then
# keeps/places what Moon Dust allows, and prints a progression report.
# Measures structure and effort only; it says nothing about enjoyment.

var app: Control
var taps := 0
var log_lines: Array = []
var timeline: Array = []
var checks := 0
var failures := 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _initialize() -> void:
	call_deferred("run")

func tap(callable: Callable) -> void:
	taps += 1
	callable.call()
	note_marks()

# When each progression moment first happens (taps; minutes at ~2 s per tap
# plus reading and creative time are estimated in GAMEPLAY_ASSESSMENT.md).
var marks := {}
func mark(key: String, reached: bool) -> void:
	if reached and not marks.has(key): marks[key] = taps

func note_marks() -> void:
	if app == null or app.journal == null: return
	var value: Dictionary = app.state.value
	var points := 0
	for place in app.wandering.data.locations: points += place.points.size()
	var earned_looks: int = app.wardrobe.data.looks.filter(func(item: Dictionary) -> bool: return not item.source.has("starter") and app.wardrobe.available(item)).size()
	var earned_total: int = app.wardrobe.data.looks.filter(func(item: Dictionary) -> bool: return not item.source.has("starter")).size()
	mark("first Keeper", not value.atelier.keeper_designs.is_empty())
	mark("first friend", value.familiars.size() >= 1)
	mark("first find", value.wander.found.size() >= 1)
	mark("first treasure placed", not value.placements.is_empty())
	mark("first journal project", value.journal.done.size() >= 1)
	mark("first earned look", earned_looks >= 1)
	mark("four friends", value.familiars.size() >= 4)
	mark("all friends", value.familiars.size() == app.catalog.section("familiars").size())
	mark("all finds", value.wander.found.size() == points)
	mark("all projects", value.journal.done.size() == app.journal.data.projects.size())
	mark("all looks", earned_looks == earned_total)
	mark("first tale", value.tales.done.size() >= 1)
	mark("all tales", value.tales.done.size() == app.tales.data.tales.size())
	# Reward rhythm: every tap that brings something new (friend, find, note,
	# project, look, treasure), to measure the longest stretch without one.
	var score: int = value.familiars.size() + value.wander.found.size() + value.wander.notes.size() + value.journal.done.size() + earned_looks + value.owned_decor.size() + value.tales.done.size() + value.tales.active.size()
	if score > last_score:
		reward_taps.append(taps)
		last_score = score

var last_score := 0
var reward_taps: Array = []

func longest_gaps(count: int) -> Array:
	var gaps: Array = []
	for i in range(1, reward_taps.size()): gaps.append([int(reward_taps[i]) - int(reward_taps[i - 1]), int(reward_taps[i - 1])])
	gaps.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	return gaps.slice(0, count)

func navigate(page: String) -> void:
	if app.page != page: tap(app.show_page.bind(page))

func board() -> Array:
	return app.state.value.board

func ingredient(id: String) -> Dictionary:
	return app.catalog.ingredient(id)

func needed() -> Dictionary:
	var target: Dictionary = app.next_familiar()
	if target.is_empty(): return {}
	var recipe: Dictionary = app.catalog.find_entry("recipes", target.offering)
	var result := {}
	for id in recipe.requirements:
		var missing := int(recipe.requirements[id]) - int(app.state.value.inventory.get(id, 0))
		if missing > 0: result[id] = missing
	return result

func make_room(keep: Dictionary) -> bool:
	# Harvest the lowest-tier tile the current wish does not use.
	var best := -1
	for i in 30:
		var id: String = board()[i]
		if id.is_empty() or keep.has(id): continue
		if best < 0 or int(ingredient(id).tier) < int(ingredient(board()[best]).tier): best = i
	if best < 0: best = board().find(board().filter(func(x): return not x.is_empty())[0])
	tap(app.tile_pressed.bind(best))
	tap(app.collect_selected.bind(true))
	return true

func gather_step(want: Dictionary) -> void:
	var id: String = want.keys()[0]
	var item: Dictionary = ingredient(id)
	var at: int = board().find(id)
	if at >= 0:
		tap(app.tile_pressed.bind(at))
		tap(app.collect_selected.bind(false))
		return
	for tier in range(int(item.tier) - 1, 0, -1):
		var lower := "%s_%d" % [item.family, tier]
		var first: int = board().find(lower)
		if first >= 0:
			var second: int = board().find(lower, first + 1)
			if second >= 0:
				tap(app.tile_pressed.bind(first))
				tap(app.tile_pressed.bind(second))
				return
	if board().find("") < 0:
		make_room(want)
		return
	if app.trail != item.family: tap(app.choose_trail.bind(item.family))
	tap(app.do_forage)

# A curious player wanders whenever a glimmer is waiting somewhere open.
var finds := 0
func wander_if_new() -> void:
	if int(app.state.value.tutorial) < 6: return
	for place in app.wandering.data.locations:
		if not app.wandering.open(place.id): continue
		# A curious player follows a secret's clue about the burrow's light.
		for entry in place.points:
			if entry.has("after_light") and not app.wandering.found(entry.id) and app.wandering.requirements(entry).all(func(id: String) -> bool: return app.wandering.found(id)) and app.state.value.get("atmosphere", "") != entry.after_light:
				navigate("Decor")
				tap(app.choose_atmosphere.bind(entry.after_light))
		var waiting: Array = app.wandering.visible_points(place.id).filter(func(e): return not app.wandering.found(e.id))
		if waiting.is_empty(): continue
		navigate("Wander")
		tap(app.wander_view.visit.bind(place.id))
		for entry in waiting:
			if not app.wandering.visible(entry.id): continue
			tap(app.wander_view.look.bind(entry.id))
			tap(app.close_overlay)
			finds += 1
		events.append("%4d taps · wandered: %d finds in %s" % [taps, waiting.size(), place.name])
	# Points revealed by a find in the same place.
	for place in app.wandering.data.locations:
		if app.wandering.open(place.id) and app.wandering.visible_points(place.id).any(func(e): return not app.wandering.found(e.id)):
			wander_if_new()
			return

var events: Array = []

# Spend Moon Dust as it arrives, in catalogue order, and place each new
# treasure in a free nook that suits it.
func shop() -> void:
	for decor in app.catalog.section("decorations"):
		if decor.id in app.state.value.owned_decor or int(app.state.value.dust) < int(decor.price): continue
		navigate("Decor")
		tap(app.buy.bind(decor.id))
		for slot in app.catalog.section("slots"):
			if decor.category in slot.categories and not app.state.value.placements.has(slot.id):
				tap(app.place.bind(slot.id, decor.id))
				break

# A player glances at the journal when Home says something is ready.
func finish_ready() -> void:
	if app.journal.ready_count() == 0: return
	navigate("Journal")
	for item in app.journal.visible_projects():
		if app.journal.progress(item).ready:
			tap(app.journal_view.finish_project.bind(item.id))
			tap(app.close_overlay)
			events.append("%4d taps · journal: finished %s" % [taps, item.name])

# Familiar Tales, played the way the cards suggest: begin one when it is
# offered, carry on when a part is ready, try answers in order (wrong ones
# count as taps), and brew a treat when one is asked for. With `help`, also
# act on a part's hint: keep and place a matching treasure, choose a light,
# or save a Keeper again.
var tale_started := {}
func play_tales(help: bool) -> void:
	var guard := 0
	var moved := true
	while moved and guard < 60:
		guard += 1
		moved = false
		for item in app.tales.data.tales:
			var id: String = item.id
			if app.tales.available(id):
				navigate("Journal")
				tale_started[id] = taps
				tap(app.tales_view.begin.bind(id))
				tap(app.close_overlay)
				moved = true
			if not app.tales.active(id): continue
			var stage: Dictionary = app.tales.stage(id)
			match str(stage.type):
				"gather":
					if not app.tales.ready(id) and help: help_gather(id, stage)
					if app.tales.ready(id):
						navigate("Journal")
						tap(app.tales_view.advance.bind(id, ""))
						tap(app.close_overlay)
						moved = true
				"give":
					if app.tales.offerings_ready(id).is_empty():
						var recipe: Dictionary = app.catalog.find_entry("recipes", stage.offerings[0])
						if not app.progression.available(recipe): continue
						var brew_guard := 0
						while not app.progression.can_craft(recipe) and brew_guard < 400:
							brew_guard += 1
							var short := {}
							for ingredient_id in recipe.requirements:
								var missing := int(recipe.requirements[ingredient_id]) - int(app.state.value.inventory.get(ingredient_id, 0))
								if missing > 0: short[ingredient_id] = missing
							navigate("Forage")
							gather_step(short)
						navigate("Craft")
						tap(app.craft.bind(recipe.id))
					navigate("Journal")
					tap(app.tales_view.advance.bind(id, str(app.tales.offerings_ready(id).front())))
					tap(app.close_overlay)
					moved = true
				"conversation":
					# Through the dialog's own buttons: each beat, the first answer.
					tap(app.tales_view.open.bind(id))
					var beat_guard := 0
					while app.tales.stage(id) == stage and beat_guard < 20:
						beat_guard += 1
						var index: int = app.tales.resume_beat(id)
						var beat: Dictionary = stage.beats[mini(index, stage.beats.size() - 1)]
						if index < stage.beats.size() and beat.has("options"): tap(app.tales_view.answer_beat.bind(id, index, str(beat.options[0].id)))
						else:
							# "Carry on", one beat at a time, to the next question or the end.
							while index < stage.beats.size() and not stage.beats[index].has("options"):
								index = app.tales.next_beat(id, index + 1)
								taps += 1
							if index < stage.beats.size(): tap(app.tales_view.answer_beat.bind(id, index, str(stage.beats[index].options[0].id)))
							else: tap(app.tales_view.converse.bind(id, index, []))
					tap(app.close_overlay)
					moved = true
				"arrange":
					# One change of mind, then done: a player who looks around.
					tap(app.tales_view.open.bind(id))
					var category: Dictionary = MoonTales.scene_def(str(stage.scene)).categories[0]
					tap(app.tales_view.choose_part.bind(id, str(category.id), str(category.options[1].id), ""))
					tap(app.tales_view.advance.bind(id, ""))
					tap(app.close_overlay)
					moved = true
				"experiment":
					# Two things, a way to ask, and one of them remembered, by
					# the workbench's own buttons.
					tap(app.tales_view.open.bind(id))
					var experiment := MoonExperiments.def(str(stage.experiment))
					for node in ["Specimen_" + str(experiment.specimens[0].id), "Specimen_" + str(experiment.specimens[1].id), "Method_" + str(experiment.methods[0].id), "ObserveStone", "RememberDiscovery", "OpenNotebook"]:
						var button := app.find_child(node, true, false) as Button
						if button != null and not button.disabled: tap(button.pressed.emit)
					tap(app.close_overlay)
					moved = true
				"keeper":
					# Brings the first Keeper in the sketchbook (an earlier stage
					# asked for one to be made or changed).
					var keepers: Array = app.state.value.atelier.keeper_designs
					if not keepers.is_empty():
						tap(app.tales_view.open.bind(id))
						tap(app.tales_view.advance.bind(id, str(keepers[0].id)))
						tap(app.close_overlay)
						moved = true
				"stars":
					# The first shape, each group woken by the button, then look together.
					tap(app.tales_view.open.bind(id))
					tap(app.tales_view.pick_sky.bind(id, str(stage.id), str(stage.options[0].id)))
					for group in MoonTales.sky_groups(stage, str(stage.options[0].id)): tap(app.tales_view.wake_sky.bind(id, str(stage.id), group + 1))
					tap(app.tales_view.advance.bind(id, "", str(stage.id)))
					tap(app.close_overlay)
					moved = true
				"name":
					# The first name suggested.
					tap(app.tales_view.open.bind(id))
					tap(app.tales_view.advance.bind(id, str(stage.suggestions[0])))
					tap(app.close_overlay)
					moved = true
				"choose", "talk":
					for option in stage.get("options", [{"id": ""}]):
						tap(app.tales_view.open.bind(id))
						if stage.type == "choose": tap(app.tales_view.pick.bind(id, str(option.id)))
						else: tap(app.tales_view.advance.bind(id, ""))
						if app.tales.stage(id) != stage or app.tales.done(id): break
					tap(app.close_overlay)
					moved = true
			if app.tales.done(id) and not tale_started.has(id + ":done"):
				tale_started[id + ":done"] = taps
				events.append("%4d taps · tale: finished %s (%d taps from beginning it)" % [taps, item.name, taps - int(tale_started.get(id, taps))])

func help_gather(id: String, stage: Dictionary) -> void:
	for condition in stage.conditions:
		if app.tales.met(condition, app.tales.record().active[id]): continue
		match str(condition.kind):
			"placed":
				for decor in app.catalog.section("decorations"):
					if condition.has("category") and decor.category != condition.category: continue
					if condition.has("collection") and decor.collection != condition.collection: continue
					if decor.id not in app.state.value.owned_decor:
						if int(app.state.value.dust) < int(decor.price): continue
						navigate("Decor")
						tap(app.buy.bind(decor.id))
					for slot in app.catalog.section("slots"):
						if decor.category in slot.categories:
							navigate("Decor")
							tap(app.place.bind(slot.id, decor.id))
							break
					break
			"light":
				for light in condition.lights:
					if app.sanctuary.available(light):
						navigate("Decor")
						tap(app.choose_atmosphere.bind(light))
						break
			"keeper_changed":
				var keepers: Array = app.state.value.atelier.keeper_designs
				if keepers.is_empty(): continue
				var record: Dictionary = keepers[0]
				# Open the creator, change a colour, save: a handful of taps.
				var changed: Dictionary = record.appearance.duplicate(true)
				changed.colors.cloth_primary = [0.42, 0.1, 0.24, 1.0]
				app.atelier.save_keeper(record.id, record.name, record.notes, changed, int(record.revision))
				taps += 6
		if app.tales.ready(id): return

func visit_friends() -> int:
	navigate("Home")
	var revealed := 0
	for familiar in app.catalog.section("familiars"):
		var heart: Node = app.content.find_child("Content_" + familiar.id, true, false)
		if heart == null or app.companions.note_known(familiar.id): continue
		var before: int = app.state.value.wander.notes.size()
		tap(app.interact.bind(familiar.id, heart.get_parent()))
		if app.state.value.wander.notes.size() > before: revealed += 1
	return revealed

func run() -> void:
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = "user://test-journey.json"
	for suffix in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(app.save_path + suffix)
	root.add_child(app)
	await process_frame
	app.state.value.settings.reduced_motion = true
	for key in ["music", "ambience", "sfx"]: app.state.value.settings[key] = 0.0
	app.audio.apply_settings(app.state.value.settings)
	app.audio.stop_all()
	# Intro, a first look for the Keeper, and the field guide: real buttons.
	tap(app.begin_tutorial)
	check(is_instance_valid(app.overlay) and app.overlay.find_child("FirstKeeper", true, false) != null, "Minute one offers a creative choice")
	tap(app.choose_first_keeper.bind("midnight_lace"))
	tap(app.follow_wish)
	var guard := 0
	while not app.next_familiar().is_empty() and guard < 5000:
		guard += 1
		wander_if_new()
		if app.next_familiar().is_empty(): break
		var want := needed()
		if want.is_empty():
			var target: Dictionary = app.next_familiar()
			navigate("Craft")
			if int(app.state.value.offerings.get(target.offering, 0)) < 1: tap(app.craft.bind(target.offering))
			var before := taps
			tap(app.summon.bind(target.id))
			tap(app.close_overlay)
			timeline.append({"familiar": target.name, "taps": taps, "dust": int(app.state.value.dust), "familiars": app.state.value.familiars.size()})
			finish_ready()
			shop()
			play_tales(false)
			navigate("Forage")
			continue
		navigate("Forage")
		gather_step(want)
	wander_if_new()
	check(app.state.value.familiars.size() == app.catalog.section("familiars").size(), "Every familiar reachable from a fresh save")
	var total_points := 0
	for place in app.wandering.data.locations: total_points += place.points.size()
	check(app.state.value.wander.found.size() == total_points, "Every Wanderings find reached through normal play")
	var familiar_taps := taps
	shop()
	var kept: int = app.state.value.owned_decor.size()
	var placed: int = app.state.value.placements.size()
	var unaffordable: int = app.catalog.section("decorations").size() - kept
	finish_ready()
	# Spend time at home: tap each contented friend, then rearrange to delight
	# the ones still wistful (a player following the Grimoire hints).
	var delighted := visit_friends()
	var rearranged := 0
	for familiar in app.catalog.section("familiars"):
		if app.companions.content(familiar.id): continue
		var favorite: Dictionary = app.companions.profile(familiar.id).favorite
		for decor_id in app.state.value.owned_decor:
			var decor: Dictionary = app.catalog.find_entry("decorations", decor_id)
			if not app.companions.matches(favorite, decor): continue
			for slot in app.catalog.section("slots"):
				if decor.category in slot.categories:
					navigate("Decor")
					tap(app.place.bind(slot.id, decor.id))
					rearranged += 1
					break
			break
		delighted += visit_friends()
	# After everyone is home, the board still has a purpose: brew each
	# friend's favourite once more and share it, for their story.
	var treat_taps := taps
	for familiar in app.catalog.section("familiars"):
		if app.companions.treat_known(familiar.id): continue
		var recipe: Dictionary = app.catalog.find_entry("recipes", familiar.offering)
		var brew_guard := 0
		while not app.progression.can_craft(recipe) and brew_guard < 400:
			brew_guard += 1
			var short := {}
			for ingredient_id in recipe.requirements:
				var missing := int(recipe.requirements[ingredient_id]) - int(app.state.value.inventory.get(ingredient_id, 0))
				if missing > 0: short[ingredient_id] = missing
			navigate("Forage")
			gather_step(short)
		navigate("Craft")
		tap(app.craft.bind(recipe.id))
		tap(app.share_treat.bind(familiar.id))
		app.close_overlay()
	check(app.catalog.section("familiars").all(func(f: Dictionary) -> bool: return app.companions.treat_known(f.id)), "Every friend's shared-treat story is reachable")
	events.append("%4d taps · shared each friend's favourite once (%d taps of gathering, brewing and sharing)" % [taps, taps - treat_taps])
	# Keeper wardrobe: what is locked, and the one keepsake craft.
	var keeper_parts: Array = app.atelier.keepers.data.parts
	var locked: Array = keeper_parts.filter(func(p): return not p.starter)
	play_tales(true)
	check(app.tales.record().done.size() == app.tales.data.tales.size(), "Every Familiar Tale can be finished through play: %d/%d" % [app.tales.record().done.size(), app.tales.data.tales.size()])
	check(app.state.value.wander.notes.size() == app.wandering.data.notes.size(), "Every familiar note reachable through play: %d/%d" % [app.state.value.wander.notes.size(), app.wandering.data.notes.size()])
	print("PLAYER JOURNEY — fresh save, greedy reasonable player (taps = button presses)")
	for entry in timeline:
		print("  %-8s home after %4d taps · %4d Dust · %d friends" % [entry.familiar, entry.taps, entry.dust, entry.familiars])
	print("  All familiars home after %d taps (~%d min at 2 s/tap)" % [familiar_taps, familiar_taps * 2 / 60])
	print("  Decor: kept %d/%d, placed %d in %d nooks; %d unaffordable; %d Dust left" % [kept, app.catalog.section("decorations").size(), placed, app.catalog.section("slots").size(), unaffordable, int(app.state.value.dust)])
	print("  Keeper wardrobe: %d parts, %d locked (%s)" % [keeper_parts.size(), locked.size(), ", ".join(locked.map(func(p): return p.id))])
	print("  Wanderings: %d/%d finds, %d/%d Keeper colours, %d/%d familiar notes" % [app.state.value.wander.found.size(), total_points, app.state.value.wander.palettes.size(), app.wandering.data.palettes.size(), app.state.value.wander.notes.size(), app.wandering.data.notes.size()])
	# Creative play: draw a Keeper, hang them, give them a companion, and
	# design a familiar look (each a handful of real taps in the Atelier).
	var look: Dictionary = app.atelier.keepers.default_appearance()
	look.colors.cloth_primary = [0.25, 0.55, 0.60, 1.0]
	var drawn: Dictionary = app.atelier.save_keeper("", "Juniper", "", look)
	taps += 12
	tap(app.atelier.hang_portrait.bind(drawn.id, app.store.frames[0].id))
	tap(app.atelier.set_companion.bind(drawn.id, "nyx"))
	var design: Dictionary = app.atelier.save_design("", "Moss Button", app.atelier.registry.default_appearance())
	taps += 10
	tap(app.atelier.display.bind(design.id, "button"))
	# Two more Keepers dressed for other places (a player who likes drawing
	# characters), one with a familiar companion.
	for entry in [["Fern", "moss_wanderer", "morel"], ["Vesper", "celestial", ""]]:
		var dressed: Dictionary = app.wardrobe.apply(app.atelier.keepers.default_appearance(), app.wardrobe.look(entry[1]))
		var saved: Dictionary = app.atelier.save_keeper("", entry[0], "", dressed)
		taps += 14
		if not str(entry[2]).is_empty(): tap(app.atelier.set_companion.bind(saved.id, entry[2]))
	app.show_page("Home", true)
	for round in 3: finish_ready()
	for item in app.journal.data.projects:
		if not app.journal.done(item.id): events.append("      journal: not finished: %s (%d of %d ideas)" % [item.name, app.journal.progress(item).met, int(item.need)])
	check(app.journal.record().done.size() == app.journal.data.projects.size(), "Every journal project can be finished through play")
	# The crescent keepsake: the one crafted wardrobe piece.
	var pendant: Dictionary = app.atelier.registry.entry("parts", "moon_pendant")
	var keepsake_taps := taps
	var gather_guard := 0
	while gather_guard < 400:
		gather_guard += 1
		var short := {}
		for ingredient_id in pendant.requirements:
			var missing := int(pendant.requirements[ingredient_id]) - int(app.state.value.inventory.get(ingredient_id, 0))
			if missing > 0: short[ingredient_id] = missing
		if short.is_empty(): break
		navigate("Forage")
		gather_step(short)
	var missing_for_keepsake := taps - keepsake_taps
	var crafted: Dictionary = app.atelier.craft("moon_pendant")
	taps += 3
	var looks_owned: Array = app.wardrobe.data.looks.filter(func(item: Dictionary) -> bool: return app.wardrobe.available(item))
	check(crafted.ok, "The keepsake can be crafted after gathering its ingredients (%d taps)" % missing_for_keepsake)
	events.append("%4d taps · gathered and crafted the crescent keepsake (%d taps)" % [taps, missing_for_keepsake])
	check(looks_owned.size() == app.wardrobe.data.looks.size(), "Every look is earned through play: %d/%d" % [looks_owned.size(), app.wardrobe.data.looks.size()])
	for line in events: print("  " + line)
	var shelf: Array = []
	for group in app.wardrobe.data.collections:
		var count: Vector2i = app.wardrobe.progress(group.id)
		shelf.append("%s %d/%d" % [group.name, count.x, count.y])
	var order: Array = marks.keys()
	order.sort_custom(func(a: String, b: String) -> bool: return marks[a] < marks[b])
	print("  Reward moments: %d; longest gaps without anything new (taps, starting at tap): %s" % [reward_taps.size(), str(longest_gaps(5))])
	print("  Moments (taps): " + ", ".join(order.map(func(key: String) -> String: return "%s %d" % [key, marks[key]])))
	print("  Wardrobe: %d/%d looks; collections: %s" % [looks_owned.size(), app.wardrobe.data.looks.size(), ", ".join(shelf)])
	print("  Journal: %d/%d projects finished" % [app.journal.record().done.size(), app.journal.data.projects.size()])
	print("  Familiar Tales: %d/%d finished" % [app.tales.record().done.size(), app.tales.data.tales.size()])
	print("  Home: %d friends revealed something by spending time with them; %d rearrangements to delight the rest" % [delighted, rearranged])
	print("  Total taps %d" % taps)
	print("PLAYER JOURNEY: %d checks; %d failures" % [checks, failures])
	var saved: String = app.save_path
	app.audio.stop_all()
	app.queue_free()
	for frame in 4: await process_frame
	for suffix in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(saved + suffix)
	quit(1 if failures > 0 else 0)
