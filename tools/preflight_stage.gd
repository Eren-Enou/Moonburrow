extends SceneTree

# Run by tools/preflight.py inside a copied, imported project, just before it
# is exported: does this copy work? Writes only its own file in user://.

const SAVE := "user://preflight-stage.json"
var checks := 0
var failures := 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func clean() -> void:
	for file in DirAccess.get_files_at("user://"):
		if file.begins_with(SAVE.get_file()): DirAccess.remove_absolute(ProjectSettings.globalize_path("user://" + file))

func named(value: Variant, found: Dictionary) -> void:
	if value is Dictionary:
		for key in value: named(value[key], found)
	elif value is Array:
		for item in value: named(item, found)
	elif value is String and value.begins_with("res://"): found[value] = true

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var catalog := MoonCatalog.new()
	for error in catalog.validate(): check(false, "Content: " + str(error))
	var pictures := {}
	for file in DirAccess.get_files_at("res://content"):
		if not file.ends_with(".json") or file == "keeper_portraits_v2_pilot.json": continue
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://content/" + file))
		check(data != null, file + " can be read")
		named(data, pictures)
	for path in pictures: check(ResourceLoader.exists(path) and load(path) != null, "%s loads" % path)
	# A new game, then an old one, opened by the game itself on every page.
	for seed in ["", "res://tools/android_complete_v1.json"]:
		clean()
		if not seed.is_empty():
			var file := FileAccess.open(SAVE, FileAccess.WRITE)
			file.store_string(FileAccess.get_file_as_string(seed))
			file.close()
		var before := FileAccess.get_file_as_bytes(SAVE) if not seed.is_empty() else PackedByteArray()
		var app: Control = load("res://scenes/main.tscn").instantiate()
		app.save_path = SAVE
		root.add_child(app)
		await process_frame
		await process_frame
		var label := "An older sanctuary" if not seed.is_empty() else "A new sanctuary"
		check(app.get("store") != null and app.store.writable, label + " opens, and can be saved")
		if app.get("store") == null: continue
		app.close_overlay()
		for page in ["Home", "Forage", "Craft", "Grimoire", "Decor", "Atelier", "Wander", "Journal"]:
			app.show_page(page)
			await process_frame
			check(app.page == page and app.content.find_children("*", "Label", true, false).size() > 0, "%s shows %s" % [label, page])
		check(app.store.save(app.state), label + " is saved")
		if not seed.is_empty():
			check(app.state.value.familiars.size() == 8, "Everyone from the older sanctuary is home")
			check(FileAccess.get_file_as_bytes(SAVE + ".v1-original") == before, "Its original bytes are kept")
		app.audio.stop_all()
		app.queue_free()
		await create_timer(0.4).timeout
	clean()
	print("STAGE: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)
