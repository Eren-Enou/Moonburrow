extends SceneTree

# Saving a Keeper's portrait as a picture: only when asked, never permanent
# state, read back before it is called saved, and kind when it cannot be done.
# Drawing itself needs a real renderer and is checked on the phone.

var checks := 0
var failures := 0
const ROOT := "user://portrait-export-test"
const SAVE := "user://portrait-export-test.json"

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _initialize() -> void:
	call_deferred("run")

# The line saying how it went is on screen, not below its edge, on a phone's
# tall screen and a shorter one, with the longest details a Keeper may have.
func spoken_checks(app: Control) -> void:
	var keeper: Dictionary = app.state.value.atelier.keeper_designs[0].duplicate(true)
	var atelier: MoonAtelier = app.atelier_view.keeper_view.domain
	var full: Dictionary = atelier.save_keeper(keeper.id, "W".repeat(40), "One line.
".repeat(9) + "Last.", keeper.appearance, int(keeper.revision), {"title": "T".repeat(40), "pronouns": "they/them"})
	check(full.ok, "A Keeper with every detail")
	for size in [Vector2i(720, 1600), Vector2i(720, 1280)]:
		root.size = size
		for frame in 4: await process_frame
		app.atelier_view.keeper_view.view(keeper.id)
		for frame in 4: await process_frame
		var offer: Button = app.overlay.find_child("KeeperViewPicture", true, false)
		offer.pressed.emit()
		for frame in 12: await process_frame
		var said: Label = app.overlay.find_child("KeeperViewSaved", true, false)
		var scroller := app.overlay.find_children("*", "ScrollContainer", true, false)[0] as ScrollContainer
		check(said.visible and scroller.get_global_rect().grow(1.0).encloses(said.get_global_rect()), "How it went can be read without scrolling, at %s" % str(size))
		app.close_overlay()
	check(atelier.save_keeper(keeper.id, "Rosalind", "", keeper.appearance, int(keeper.revision) + 1, {}).ok, "Put back as before")

func files() -> Array:
	return Array(DirAccess.get_files_at(ROOT)) if DirAccess.dir_exists_absolute(ROOT) else []

func clean() -> void:
	for name in files(): DirAccess.remove_absolute(ROOT.path_join(name))
	DirAccess.remove_absolute(ROOT)
	for suffix in ["", ".bak", ".tmp", ".keeper-draft", ".keeper-draft.tmp", ".animal-draft", ".atelier-draft"]: DirAccess.remove_absolute(SAVE + suffix)

func run() -> void:
	clean()
	DirAccess.make_dir_recursive_absolute(ROOT)
	var now := {"year": 2026, "month": 12, "day": 9, "hour": 7, "minute": 5, "second": 3}
	check(MoonPortraitExport.file_name("Rosalind", now) == "moonburrow-rosalind-20261209-070503.png", "The file is named for the Keeper and the moment")
	check(MoonPortraitExport.file_name("", now) == "moonburrow-keeper-20261209-070503.png", "An unnamed Keeper still gets a name")
	check(MoonPortraitExport.file_name("../\\:*? ☾", now) == "moonburrow-keeper-20261209-070503.png", "Nothing typed as a name can reach the path")
	check(MoonPortraitExport.file_name("  Miss  Ivy of the ".repeat(9), now).length() < 70, "A long name is shortened")

	var picture := Image.create(32, 40, false, Image.FORMAT_RGB8)
	picture.fill(Color("e7a3c0"))
	MoonPortraitExport.trial = [["", "Nowhere"], ["user://no-such-folder", "Missing"], [ROOT, "Pictures"]]
	var outcome := MoonPortraitExport.write(picture, "one.png")
	check(outcome.ok and outcome.message == "Saved to Pictures.", "A folder that refuses is passed over for the next")
	var back := Image.load_from_file(ROOT + "/one.png")
	check(back != null and back.get_size() == Vector2i(32, 40), "What was written is a readable picture")
	var before := FileAccess.get_file_as_bytes(ROOT + "/one.png")
	picture.fill(Color.BLACK)
	check(not MoonPortraitExport.write(picture, "one.png").ok and FileAccess.get_file_as_bytes(ROOT + "/one.png") == before, "An existing picture is never overwritten")
	MoonPortraitExport.trial = [["user://no-such-folder", "Missing"]]
	outcome = MoonPortraitExport.write(picture, "two.png")
	check(not outcome.ok and outcome.message.contains("safe here"), "When every folder refuses, the player is told kindly")
	check(not MoonPortraitExport.write(null, "three.png").ok and files().size() == 1, "Nothing drawn means nothing written")

	# In the viewer: offered, never automatic, and the save is untouched.
	MoonPortraitExport.trial = [[ROOT, "Pictures"]]
	var app = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	root.add_child(app)
	await process_frame
	var atelier: MoonAtelier = app.atelier_view.keeper_view.domain
	var made: Dictionary = atelier.save_keeper("", "Rosalind", "", MoonKeeperCatalog.new().default_appearance())
	check(made.get("ok", false), "A Keeper to save: " + str(made.get("message", "")))
	var state_before := JSON.stringify(app.state.value)
	app.atelier_view.keeper_view.view(app.state.value.atelier.keeper_designs[0].id)
	await process_frame
	var offer: Button = app.overlay.find_child("KeeperViewPicture", true, false)
	var said: Label = app.overlay.find_child("KeeperViewSaved", true, false)
	check(offer != null and said != null and not said.visible and files().size() == 1, "Offered in the viewer; nothing saved by looking")
	if offer != null:
		offer.pressed.emit()
		offer.pressed.emit()
		for frame in 8: await process_frame
		check(said.visible and not said.text.is_empty() and not offer.disabled, "The player is told how it went, and may try again")
		check(said.text.contains("could not be drawn") and files().size() == 1, "Headless draws nothing, so nothing is claimed or written")
		offer.pressed.emit()
		app.close_overlay()
		for frame in 8: await process_frame
		check(true, "Leaving while it saves is harmless")
	check(JSON.stringify(app.state.value) == state_before, "The sanctuary's save is untouched")
	await spoken_checks(app)
	check(FileAccess.get_file_as_string("res://export_presets.cfg").count("storage=true") == 0, "No storage permission is requested")
	# And so is closing the game at that very moment. A script error here
	# fails the whole suite.
	app.atelier_view.keeper_view.view(app.state.value.atelier.keeper_designs[0].id)
	await process_frame
	app.overlay.find_child("KeeperViewPicture", true, false).pressed.emit()
	app.audio.stop_all()
	app.queue_free()
	await create_timer(0.3).timeout
	MoonPortraitExport.trial = []
	clean()
	print("PORTRAIT EXPORT: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)
