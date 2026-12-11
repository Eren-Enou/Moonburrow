extends SceneTree

# Writes tests/fixtures/keepers_before_painted.json: the original complete
# sanctuary, opened by the game with the live catalogue, with Keepers and
# outfits that between them wear every piece the live game ships. The painted
# Atelier must load and draw all of it (tests/painted_atelier_test.gd), and the
# playtest's painted sanctuary starts from a copy of it.
#   godot --headless --path . --script tools/make_earlier_keepers.gd

const SAVE := "user://make-earlier-keepers.json"
const OUT := "res://tests/fixtures/keepers_before_painted.json"

func _initialize() -> void:
	call_deferred("run")

func clean() -> void:
	for file in DirAccess.get_files_at("user://"):
		if file.begins_with(SAVE.get_file()): DirAccess.remove_absolute(ProjectSettings.globalize_path("user://" + file))

func run() -> void:
	clean()
	var seeded := FileAccess.open(SAVE, FileAccess.WRITE)
	seeded.store_string(FileAccess.get_file_as_string("res://tests/fixtures/android_complete_v1.json"))
	seeded.close()
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	root.add_child(app)
	await process_frame
	app.close_overlay()
	var catalogue: MoonKeeperCatalog = app.atelier.keepers
	var palettes: Array = catalogue.data.palettes.keys()
	var slots: Dictionary = {}
	var most := 0
	for slot in catalogue.data.slots:
		slots[slot] = catalogue.data.parts.filter(func(part: Dictionary) -> bool: return part.slot == slot)
		most = maxi(most, slots[slot].size())
	# The one piece that is earned: this player has made it.
	if "moon_pendant" not in app.state.value.atelier.unlocked: app.state.value.atelier.unlocked.append("moon_pendant")
	var first := ""
	for index in most:
		var look: Dictionary = catalogue.default_appearance()
		for slot in slots:
			if index < slots[slot].size(): look.parts[slot] = slots[slot][index].id
			elif slots[slot].size() > 1: look.parts[slot] = slots[slot][index % slots[slot].size()].id
		if index > 0:
			look.hair_pattern = catalogue.data.hair_patterns[index % catalogue.data.hair_patterns.size()]
			var offset := 0
			for channel in look.colors:
				if channel != "skin":
					look.colors[channel] = catalogue.data.palettes[palettes[(index * 5 + offset) % palettes.size()]].duplicate()
					offset += 3
		for id in look.parts.values():
			for other in catalogue.entry("parts", id).get("excludes", []):
				for slot in look.parts.keys():
					if look.parts[slot] == other: look.parts.erase(slot)
		var saved: Dictionary = app.atelier.save_keeper("", "Earlier %d" % (index + 1), "", look)
		if not saved.ok:
			printerr(saved.message)
			quit(1)
			return
		if first.is_empty(): first = saved.id
		if index < 3: app.atelier.save_outfit("Earlier outfit %d" % (index + 1), look)
	app.atelier.hang_portrait(first, app.store.frames[0].id)
	app.store.save(app.state)
	var file := FileAccess.open(OUT, FileAccess.WRITE)
	file.store_string(FileAccess.get_file_as_string(SAVE))
	file.close()
	print("EARLIER KEEPERS: %d Keepers, %d outfits" % [app.state.value.atelier.keeper_designs.size(), app.atelier.outfits().size()])
	app.audio.stop_all()
	app.queue_free()
	await process_frame
	clean()
	quit()
