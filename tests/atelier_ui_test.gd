extends SceneTree

var failures := 0
var checks := 0
var app: Control

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + message)

func frame() -> void:
	await process_frame
	await process_frame

func capture(label: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await create_timer(0.2).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.tools/atelier-" + label + ".png")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	root.size = Vector2i(540, 960)
	var path := "user://test-atelier-ui.json"
	for suffix in ["", ".bak", ".tmp", ".v1-original", ".atelier-draft", ".atelier-draft.tmp"]: DirAccess.remove_absolute(path + suffix)
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = path
	root.add_child(app)
	app.close_overlay()
	await frame()
	check(app.find_child("OpenAtelier", true, false) != null, "Home has early Atelier entry")
	app.show_page("Atelier")
	app.atelier_view.open_design("")
	await frame()
	var view: MoonAtelierView = app.atelier_view
	var original: Dictionary = app.state.value.duplicate(true)
	view.draft.value.name = "Inkling"
	view.choose("base", "lop")
	view.choose("pattern", "split")
	view.choose_part("head", "star_clip")
	await frame()
	view.category("Accessories")
	view.choose_part("head", "star_clip")
	await frame()
	check(app.find_child("Part_moon_pendant", true, false) != null and app.find_child("CharacterName", true, false) != null, "Repeated refresh preserves stable control identities")
	await capture("editor")
	check(view.draft.dirty() and app.state.value == original, "Preview is independent of committed world")
	check(FileAccess.file_exists(view.draft.path), "Recovery draft written separately")
	var recovered := MoonAtelierDraft.new(app.atelier, view.draft.path)
	check(recovered.recover() and recovered.value.name == "Inkling" and recovered.value.appearance.base == "lop", "Draft recovers named/layered edits")
	view.undo()
	check(not view.draft.value.appearance.parts.has("head"), "Undo restores prior appearance")
	view.choose_part("neck", "moon_pendant")
	await frame()
	check(app.find_child("SaveCharacter", true, false).disabled, "Locked preview cannot commit")
	app.show_page("Home")
	check(app.page == "Atelier" and is_instance_valid(app.overlay), "Dirty navigation offers Save/Discard/Keep editing")
	app.close_overlay()
	view.choose_part("neck", "")
	view.save()
	await frame()
	check(app.state.value.atelier.designs.size() == 1 and not FileAccess.file_exists(view.draft.path), "Save commits and clears recovery")
	var first: String = app.state.value.atelier.designs[0].id
	view.duplicate_design(first)
	await frame()
	check(app.state.value.atelier.designs.size() == 2, "Library duplication creates independent character")
	await capture("library")
	view.set_display(first, "button")
	await frame()
	check(app.page == "Home" and app.find_child("CustomGuest_button", true, false) != null, "Linked custom character appears before authored discovery without granting discovery")
	app.find_child("CustomGuest_button", true, false).pressed.emit()
	check(is_instance_valid(app.overlay), "Custom guest opens its own sketchbook interaction")
	app.close_overlay()
	check(app.state.value.familiars.is_empty(), "Custom creation does not grant collection reward")
	app.toggle_resident()
	await frame()
	check(app.find_child("CuriousCat", true, false) != null, "Invited resident is present in connected room")
	await capture("room")
	view.open_design(first)
	view.choose("base", "upright")
	view.leave("Home")
	await frame()
	check(app.atelier.design(first).appearance.base == "lop", "Discard leaves saved/linked appearance intact")
	view.open_design(first)
	view.choose("base", "upright")
	view.save("Home")
	await frame()
	check(app.atelier.design(first).appearance.base == "upright", "Committed edit updates linked character")
	app.show_page("Atelier")
	view.confirm_delete(first)
	await frame()
	check(is_instance_valid(app.overlay) and app.state.value.atelier.designs.size() == 2, "Delete requires confirmation")
	view.delete_design(first)
	await frame()
	check(app.state.value.atelier.designs.size() == 1 and app.state.value.atelier.displays.is_empty(), "Confirmed delete safely clears room reference")
	check(app.store.valid(app.store.read_file(path)), "Connected actions persist a valid save")
	app.audio.stop_all()
	await create_timer(0.15).timeout
	app.queue_free()
	await frame()
	print("ATELIER UI: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)
