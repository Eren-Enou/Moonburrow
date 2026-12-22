extends SceneTree

# "Tell it again": every finished tale, told from start to end through its own
# dialogs, without spending, giving, saving or changing anything, unless the
# player asks for the new telling to be the one remembered.

const SAVE := "user://tale-retelling.json"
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

func settle(frames: int = 3) -> void:
	for frame in frames: await process_frame

func buttons(prefix: String) -> Array:
	if not is_instance_valid(app.overlay): return []
	return app.overlay.find_children(prefix + "*", "BaseButton", true, false).filter(func(node: BaseButton) -> bool: return not node.disabled and node.is_visible_in_tree())

func press(prefix: String, which: int = 0) -> bool:
	var found := buttons(prefix)
	if found.is_empty(): return false
	# After something grows, a tap waits a moment.
	for telling in app.tales_view.tellings.values():
		while Time.get_ticks_msec() < telling.quiet_until: await process_frame
	found[mini(which, found.size() - 1)].pressed.emit()
	await settle()
	return true

# Presses on until the story ends. `which` option is taken at each question.
func tell(id: String, which: int) -> int:
	var steps := 0
	while steps < 80 and is_instance_valid(app.overlay):
		steps += 1
		if not buttons("TellingOnward_").is_empty(): check(app.overlay.find_child("TaleLine", true, false) != null, id + ": no page is left without a word")
		if not buttons("TellingKeep_").is_empty() or app.tales_view.tellings[id].ended: return steps
		var moved := false
		if app.overlay.find_child("Workbench", true, false) != null and buttons("ObserveStone").is_empty() and buttons("RememberDiscovery").is_empty() and buttons("OpenNotebook").is_empty():
			await press("Specimen_", which)
			await press("Specimen_", which + 1)
			await press("Method_", which)
			moved = true
		var field := app.overlay.find_child("DiscoveryNameField", true, false) as LineEdit
		if field != null: field.text = "Another one, {friends}"
		for prefix in ["TellingBegin_", "TellingPast_", "TellingOnward_", "TaleBeatNext_", "TaleListen_", "TaleArrangeDone_", "TellingGive_", "TaleCast_", "OpenNotebook", "RememberDiscovery", "ObserveStone", "DiscoveryNameDone", "TalePass_", "TaleSkyShape_", "TaleSkyWake_", "TaleSkyDone_", "TaleAnswer_", "TaleOption_"]:
			var turn := which
			# A wrong guess answers and asks again; then take another.
			if prefix == "TaleOption_" and app.overlay.find_child("TaleReply", true, false) != null: turn = which + steps
			if prefix in ["TaleOption_", "TaleSkyShape_"]: turn = turn % maxi(buttons(prefix).size(), 1)
			if await press(prefix, turn):
				moved = true
				break
		if not moved: return -1
	return -1

func run() -> void:
	root.size = Vector2i(540, 1200)
	for file in DirAccess.get_files_at("user://"):
		if file.begins_with(SAVE.get_file()): DirAccess.remove_absolute(ProjectSettings.globalize_path("user://" + file))
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	root.add_child(app)
	await settle()
	app.close_overlay()
	var value: Dictionary = app.state.value
	value.tutorial = 6
	value.familiars = app.catalog.section("familiars").map(func(entry: Dictionary) -> String: return str(entry.id))
	var looks: Array = app.atelier.keepers.data.review_looks
	var keeper: String = app.atelier.save_keeper("", "Ash", "", looks[0].appearance).id
	# As if each had been told once, with nothing in the cupboard now.
	var done: Dictionary = app.tales.record().done
	done["button_table"] = {"picks": {}}
	done["hex_spell"] = {"picks": {"before_going": "more"}, "discoveries": {"singing_stone": {"beside": ["moss", "flame"], "phenomenon": "hearthbloom", "method": "hum", "name": "Our Little Wonder"}}}
	done["velvet_masquerade"] = {"picks": {}, "keepers": {"guest": {"id": keeper, "name": "Ash", "appearance": looks[0].appearance}}}
	done["morel_garden"] = {"picks": {}, "scenes": {"morel_dream_habitat": {"foundation": {"option": "soil", "color": ""}, "shelter": {"option": "open", "color": ""}, "companion": {"option": "flowers", "color": ""}}}}
	done["wisp_lanterns"] = {"picks": {"from_over_there": "two_lights", "did_you_see": "our_light"}, "scenes": {"wisp_moonwater": {"position": {"option": "right", "color": ""}}}}
	done["cinder_keeping"] = {"picks": {"cinder_notice": "mend", "cinder_shared_truffle": "ember_truffle", "cinder_company": "fetch"}, "scenes": {"cinder_resting_nook": {"quilt": {"option": "shadow_end", "color": ""}}}}
	done["nyx_stars"] = {"picks": {"nyx_first_look": "near", "nyx_starfall_trace": "ears", "nyx_departure": "stay"}}
	done["selene_moon_gallery"] = {"picks": {"second_frame": "down_low", "moon_favourite": "both"}}
	check(app.store.save(app.state), "The finished tales are a sound save")
	check(app.atelier.save_keeper("", "Birch", "", looks[1].appearance).ok and app.atelier.delete_keeper(keeper).ok, "One guest has since left")
	app.show_page("Home")
	for item in app.tales.data.tales:
		var id := str(item.id)
		var before := JSON.stringify(app.state.value)
		var file := FileAccess.get_file_as_string(SAVE)
		app.tales_view.remember(id)
		await settle()
		check(await press("MemoryTellAgain"), id + " can be told again")
		check(await press("TellingBegin_"), id + " begins")
		# Left half-way and taken up again in the same place.
		var current: String = app.tales_view.tellings[id].domain.stage(id).id
		await press("DialogAction")
		check(app.overlay != null and app.overlay.find_child("TaleMemory", true, false) != null, id + ": leaving returns to the memory")
		await press("MemoryTellAgain")
		check(app.tales_view.tellings[id].domain.stage(id).id == current, id + ": taken up where it was left")
		var steps := await tell(id, 0)
		check(steps > 0, id + " is told to its end")
		check(JSON.stringify(app.state.value) == before and FileAccess.get_file_as_string(SAVE) == file, id + ": nothing was spent, given or saved")
		check(app.overlay.find_children("TaleReward*", "", true, false).is_empty(), id + ": and no reward is announced")
		# Keeping the first telling.
		await press("DialogAction")
		check(JSON.stringify(app.state.value) == before, id + ": the first memory stays")
		# Another telling, kept.
		var rewards := [value.wander.palettes.duplicate(), value.wander.notes.duplicate(), value.offerings.duplicate(), int(value.dust)]
		await press("MemoryTellAgain")
		check(await tell(id, 1) > 0, id + " is told another way")
		# What goes on living keeps its one beginning.
		if item.has("redesign"):
			check(buttons("TellingKeep_").is_empty() and JSON.stringify(app.state.value) == before, id + ": the first telling is the one kept")
			app.close_overlay()
			continue
		check(await press("TellingKeep_"), id + ": this telling can be the one remembered")
		check(JSON.stringify(app.state.value) != before and app.tales.done(id) and app.store.valid(app.state.value), id + ": the memory is the new one, and sound")
		check(rewards == [value.wander.palettes, value.wander.notes, value.offerings, int(value.dust)], id + ": keeping it gives nothing")
		var expected: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SAVE)).tales.done[id]
		check(JSON.stringify(expected) == JSON.stringify(JSON.parse_string(JSON.stringify(app.tales.record().done[id]))), id + ": and saved")
		app.close_overlay()
	# Velvet's first masquerade had a guest; a telling of the new story kept
	# in its place has a mask instead, and no guest to know.
	var masquerade: Dictionary = app.tales.record().done.velvet_masquerade
	check(masquerade.has("scenes") and not masquerade.has("keepers") and app.tales.tale("velvet_masquerade").name == "An Occasion of Our Own", "Velvet's new story is remembered in place of the first")
	check(app.tales.record().active.is_empty(), "No tale was reopened")
	app.audio.stop_all()
	app.queue_free()
	await create_timer(0.4).timeout
	print("TALE RETELLING: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)
